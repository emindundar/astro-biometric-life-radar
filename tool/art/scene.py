"""Shared Blender helpers: clay materials, primitives, light and camera."""
import math

import bpy
from mathutils import Vector


def rgb(hex_):
    """sRGB hex to the linear colour Blender expects."""
    channels = [int(hex_[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
            for c in channels] + [1]


_materials = {}


def clay(hex_, rough=0.45, glow=0.0, coat=0.25):
    key = (hex_, rough, glow, coat)
    if key not in _materials:
        m = bpy.data.materials.new(hex_)
        m.use_nodes = True
        n = m.node_tree.nodes['Principled BSDF'].inputs
        n['Base Color'].default_value = rgb(hex_)
        n['Roughness'].default_value = rough
        n['Coat Weight'].default_value = coat
        if glow:
            n['Emission Color'].default_value = rgb(hex_)
            n['Emission Strength'].default_value = glow
        _materials[key] = m
    return _materials[key]


def finish(ob, mat, parent=None, bevel=0.0, smooth=True):
    ob.data.materials.append(mat)
    ob.parent = parent
    if bevel:
        b = ob.modifiers.new('b', 'BEVEL')
        b.width, b.segments = bevel, 6
    if smooth:
        for p in ob.data.polygons:
            p.use_smooth = True
    return ob


def ball(mat, loc=(0, 0, 0), scale=(1, 1, 1), parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, location=loc)
    ob = bpy.context.object
    ob.scale = scale if isinstance(scale, tuple) else (scale,) * 3
    return finish(ob, mat, parent)


def box(mat, loc, size, parent=None, bevel=0.08, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(ob, mat, parent, bevel)


def rod(mat, loc, radius, depth, parent=None, rot=(0, 0, 0), bevel=0.04, top=None, sides=64):
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius,
                                    radius2=radius if top is None else top,
                                    depth=depth, location=loc, rotation=rot)
    return finish(bpy.context.object, mat, parent, bevel, smooth=sides > 8)


def ring(mat, loc, major, minor, parent=None, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
                                     major_segments=96, minor_segments=24,
                                     location=loc, rotation=rot)
    return finish(bpy.context.object, mat, parent)


def tube(mat, points, radius, parent=None, cyclic=False):
    """A round line through [points]."""
    c = bpy.data.curves.new('tube', 'CURVE')
    c.dimensions, c.bevel_depth, c.bevel_resolution = '3D', radius, 8
    c.use_fill_caps = True
    s = c.splines.new('POLY')
    s.points.add(len(points) - 1)
    for p, xyz in zip(s.points, points):
        p.co = (*xyz, 1)
    s.use_cyclic_u, s.use_smooth = cyclic, True
    ob = bpy.data.objects.new('tube', c)
    bpy.context.collection.objects.link(ob)
    c.materials.append(mat)
    ob.parent = parent
    return ob


def plate(mat, outline, depth, parent=None, loc=(0, 0, 0), rot=(0, 0, 0), bevel=0.06):
    """A flat shape in the XZ plane, facing the camera, [depth] thick."""
    c = bpy.data.curves.new('plate', 'CURVE')
    c.dimensions, c.fill_mode = '2D', 'BOTH'
    c.extrude, c.bevel_depth, c.bevel_resolution = depth / 2, bevel, 6
    s = c.splines.new('POLY')
    s.points.add(len(outline) - 1)
    for p, (x, z) in zip(s.points, outline):
        p.co = (x, z, 0, 1)
    s.use_cyclic_u = True
    ob = bpy.data.objects.new('plate', c)
    bpy.context.collection.objects.link(ob)
    c.materials.append(mat)
    ob.location = loc
    ob.rotation_euler = (math.pi / 2 + rot[0], rot[1], rot[2])
    ob.parent = parent
    return ob


def empty(loc=(0, 0, 0), parent=None):
    ob = bpy.data.objects.new('empty', None)
    bpy.context.collection.objects.link(ob)
    ob.location, ob.parent = loc, parent
    return ob


def arc(cx, cz, r, start, end, y=0.0, n=24):
    return [(cx + r * math.cos(math.radians(start + (end - start) * i / n)), y,
             cz + r * math.sin(math.radians(start + (end - start) * i / n)))
            for i in range(n + 1)]


def stage(size, ortho, look=(0, 0, 0), samples=20, shadow=True):
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    s.cycles.samples, s.cycles.use_denoising = samples, True
    s.render.resolution_x = s.render.resolution_y = size
    s.render.film_transparent = True
    s.cycles.max_bounces, s.cycles.caustics_reflective = 4, False
    s.cycles.caustics_refractive = False
    s.render.use_persistent_data = True
    s.render.image_settings.color_mode = 'RGBA'
    s.view_settings.view_transform = 'Standard'
    s.world = bpy.data.worlds.new('w')
    s.world.use_nodes = True
    bg = s.world.node_tree.nodes['Background'].inputs
    bg[0].default_value, bg[1].default_value = rgb('CFE0FF'), 0.55

    def area(loc, power, width, hex_):
        light = bpy.data.lights.new('a', 'AREA')
        light.energy, light.size, light.color = power, width, rgb(hex_)[:3]
        ob = bpy.data.objects.new('a', light)
        bpy.context.collection.objects.link(ob)
        ob.location = loc
        ob.rotation_euler = (Vector(look) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()

    area((-2.2, -3.5, 8), 520, 4, 'FFF3E0')  # key
    area((3, -8, 3), 260, 6, 'E8EEFF')  # fill
    area((2.5, 3.5, 7), 300, 3, 'FFE3C2')  # rim

    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c'))
    bpy.context.collection.objects.link(cam)
    cam.data.type, cam.data.ortho_scale = 'ORTHO', ortho
    cam.location = Vector(look) + Vector((0, -12, 2.6))
    cam.rotation_euler = (Vector(look) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    s.camera = cam
    if shadow:
        bpy.ops.mesh.primitive_plane_add(size=40)
        floor = bpy.context.object
        floor.is_shadow_catcher = True
        return floor


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _materials.clear()


def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
