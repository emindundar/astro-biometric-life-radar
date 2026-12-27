"""Films a looping toy: sharp key pictures plus the exact motion between them.

The phone bends each key picture along that motion (`shaders/film.frag`), so a few
pictures play as smoothly as the screen can draw. Beads run too fast for that; they
leave the picture and only their path is written down.
"""
import glob
import json
import math
import os
import sys
import tempfile

import bpy
import numpy as np
import OpenEXR
from mathutils import Vector
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, minimum_filter

SMALL = 5
STEPS = 4


def _paths(frames, pose, beads, belt, size, ortho):
    """Where each bead is at every quarter of a key picture, and whether something hides it."""
    s = bpy.context.scene
    cam = s.camera
    paths = [[] for _ in beads]
    for i in range(frames * STEPS):
        pose(i / frames / STEPS)
        bpy.context.view_layer.update()
        graph = bpy.context.evaluated_depsgraph_get()
        look = cam.matrix_world.to_quaternion() @ Vector((0, 0, -1))
        for path, bead in zip(paths, beads):
            at = bead.matrix_world.translation
            flat = cam.matrix_world.inverted() @ at
            eye = at - look * 20
            hidden = False
            while True:
                hit, spot, _, _, ob, _ = s.ray_cast(graph, eye, look)
                if not hit or (spot - eye).dot(look) >= (at - eye).dot(look):
                    break
                if not ob.hide_render and ob not in (*beads, belt):
                    hidden = True
                    break
                eye = spot + look * 0.001
            wide = sum(bead.matrix_world.to_scale()) / 3
            path.append([round(0.5 + flat.x / ortho, 4), round(0.5 - flat.y / ortho, 4),
                         round(2 * wide / ortho, 4), int(hidden)])
    return paths


def _key(frame):
    for ob in bpy.context.scene.objects:
        for path in ('location', 'rotation_euler', 'scale', 'hide_render'):
            ob.keyframe_insert(path, frame=frame)


def _read(path):
    parts = {p.name(): p.channels for p in OpenEXR.File(path, separate_channels=True).parts}

    def take(layer, names):
        return np.stack([parts[layer][f'{layer}.{c}'].pixels.astype(np.float32) for c in names], -1)

    light, motion = take('ViewLayer.Combined', 'RGBA'), take('ViewLayer.Vector', 'XYZW')
    alpha = np.clip(light[..., 3], 0, 1)
    rgb = np.clip(light[..., :3] / np.maximum(alpha, 1e-4)[..., None], 0, 1)
    rgb = np.where(rgb <= 0.0031308, rgb * 12.92, 1.055 * np.maximum(rgb, 1e-9) ** (1 / 2.4) - 0.055)
    return rgb, alpha, motion


def _spread(motion, alpha, shadow):
    """Motion carried past the outline, so edges travel with the thing they belong to."""
    solid = (minimum_filter(alpha, SMALL) > 0.95 if shadow
             else (alpha > 0.95) | (np.abs(motion).sum(-1) > 0.05))
    if not solid.any():
        return np.zeros_like(motion)
    away, (j, i) = distance_transform_edt(~solid, return_indices=True)
    return motion[j, i] * np.clip((90 - away) / 40, 0, 1)[..., None]


def _clean(alpha, shadow):
    if shadow:
        pad = round(len(alpha) * 0.07)
        mask = np.zeros_like(alpha)
        mask[:-pad, pad:-pad] = 1
        alpha = np.where(alpha > 0.8, alpha, alpha * gaussian_filter(mask, pad / 2.2))
    return np.maximum(0, alpha - 8 / 255) / (1 - 8 / 255)


def film(name, frames, pose, out, *, millis, ortho, shadow, beads=(), belt=None, quality=80):
    s = bpy.context.scene
    size = s.render.resolution_x
    paths = _paths(frames, pose, beads, belt, size, ortho)
    for bead in beads:
        bead.hide_render = True
    for i in range(-1, frames + 1):
        pose(i / frames)
        _key(i + 1)
    s.frame_start, s.frame_end = 1, frames
    bpy.context.view_layer.use_pass_vector = True
    image = s.render.image_settings
    image.media_type = 'MULTI_LAYER_IMAGE'
    image.file_format, image.color_depth, image.exr_codec = 'OPEN_EXR_MULTILAYER', '16', 'ZIP'
    prefs = bpy.context.preferences.addons['cycles'].preferences
    prefs.compute_device_type = 'METAL'
    prefs.refresh_devices()
    s.cycles.device = 'GPU'
    with tempfile.TemporaryDirectory() as room:
        s.render.filepath = f'{room}/'
        bpy.ops.render.render(animation=True)
        pictures, onward, back = [], [], []
        for path in sorted(glob.glob(f'{room}/*.exr')):
            rgb, alpha, motion = _read(path)
            alpha = np.where(alpha > 0.997, 1, alpha)
            onward.append(_spread(motion[..., 2:] * (-1, 1), alpha, shadow)[SMALL // 2::SMALL, SMALL // 2::SMALL])
            back.append(_spread(motion[..., :2] * (1, -1), alpha, shadow)[SMALL // 2::SMALL, SMALL // 2::SMALL])
            alpha = _clean(alpha, shadow)
            pictures.append(Image.fromarray(
                (np.concatenate([rgb, alpha[..., None]], -1) * 255).round().astype(np.uint8)))
    most = max(np.abs(onward).max(), np.abs(back).max(), 1e-3)
    moves = []
    for i in range(frames):
        pair = np.concatenate([onward[i], back[(i + 1) % frames]]) / most
        flat = np.full((*pair.shape[:2], 3), 128, np.uint8)
        flat[..., :2] = (128 + pair * 127).round()
        moves.append(Image.fromarray(flat))
    pictures[0].save(f'{out}/{name}.webp', save_all=True, append_images=pictures[1:],
                     duration=millis, loop=0, quality=quality, method=4)
    moves[0].save(f'{out}/{name}.move.webp', save_all=True, append_images=moves[1:],
                  duration=millis, loop=0, lossless=True, quality=60, method=4)
    book = f'{out}/films.json'
    told = json.load(open(book)) if os.path.exists(book) else {}
    told[name] = {'keys': frames, 'millis': millis, 'reach': round(float(most) / size, 5),
                  **({'beads': paths} if beads else {})}
    json.dump(dict(sorted(told.items())), open(book, 'w'), separators=(',', ':'))
    print(name, *(os.path.getsize(f'{out}/{name}{k}.webp') // 1024 for k in ('', '.move')), 'KB',
          file=sys.stderr)
