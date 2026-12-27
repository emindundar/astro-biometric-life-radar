"""Pilo, the mascot: a small moon whose ring shows how much energy it has.

python pilo.py <asset-dir> <beads,hello,low,mid,high,give,cheer,gaze,party,doze,sleep,pet,dizzy,yawn,umbrella,duo>
"""
import math
import os
import sys

import bpy
from mathutils import Vector
from PIL import Image

from film import film
from scene import arc, ball, box, clay, clear, empty, finish, plate, render, ring, rod, stage, tube

FRAMES = 40
SKIN, SKIN_DARK, INK = 'FFD27A', 'F2B94B', '2B2140'
CORAL, TEAL, BLUSH = 'FF5A4E', '19C2B0', 'FF9E8C'
FRIEND, FRIEND_DARK = 'B9A6F5', '9A84E0'


class Pilo:
    def __init__(self, skin=SKIN, dark=SKIN_DARK, feet=CORAL):
        skin = clay(skin)
        ink = clay(INK, rough=0.12, coat=1)
        self.root = empty()
        self.body = empty((0, 0, 1.25), self.root)

        moon = ball(skin, scale=(1.08, 1.0, 1.0), parent=self.body)
        for x, y, z, r, depth in [(0.62, -0.42, 0.68, 0.24, 0.07),
                                  (0.30, -0.35, 0.90, 0.13, 0.05),
                                  (-0.80, -0.35, 0.52, 0.17, 0.06),
                                  (0.86, -0.42, 0.22, 0.11, 0.04)]:
            c = Vector((x, y, z)).normalized()
            for v in moon.data.vertices:
                d = (v.co.normalized() - c).length / r
                if d < 1.35:
                    dent = math.cos(min(d, 1) * math.pi / 2) ** 0.6 if d < 1 else 0
                    rim = max(0, 1 - abs(d - 1.05) / 0.3) * 0.25
                    v.co *= 1 - depth * (dent - rim)
        sub = moon.modifiers.new('s', 'SUBSURF')
        sub.render_levels = 2

        self.eyes, self.lids, self.happy, self.shut, self.swirls = [], [], [], [], []
        for side in (-1, 1):
            x = side * 0.36
            eye = empty((x, -0.93, 0.16), self.body)
            ball(ink, scale=(0.135, 0.07, 0.185), parent=eye)
            ball(clay('FFFFFF', glow=1.5), (-0.045, -0.065, 0.075), 0.042, eye)
            ball(clay('FFFFFF', glow=1.0), (0.04, -0.066, -0.06), 0.02, eye)
            self.eyes.append(eye)
            lid = ball(clay(dark), (x, -0.925, 0.16), (0.165, 0.1, 0.215), self.body)
            cut = lid.modifiers.new('c', 'BOOLEAN')
            bpy.ops.mesh.primitive_cube_add(size=2.6, location=(0, 0, -1.3))
            knife = bpy.context.object
            knife.parent, knife.hide_render = lid, True
            cut.object, cut.operation = knife, 'DIFFERENCE'
            self.lids.append(lid)
            self.happy.append(tube(ink, arc(x, 0.10, 0.15, 20, 160, y=-1.0), 0.038, self.body))
            self.shut.append(tube(ink, arc(x, 0.20, 0.15, 205, 335, y=-1.0), 0.036, self.body))
            coil = [(x + side * r * math.cos(a), -1.0 + 0.1 * r, 0.16 + r * math.sin(a))
                    for r, a in [(0.02 + 0.17 * k / 60, 4.4 * math.pi * k / 60) for k in range(61)]]
            self.swirls.append(tube(ink, coil, 0.026, self.body))
            ball(clay(BLUSH), (side * 0.63, -0.80, -0.10), (0.13, 0.045, 0.085), self.body)

        self.smile = tube(ink, arc(0, 0.06, 0.13, 205, 335, y=-1.03), 0.028, self.body)
        self.flat = tube(ink, arc(0, 0.10, 0.18, 245, 295, y=-1.03), 0.026, self.body)
        self.open = empty((0, -0.985, -0.08), self.body)
        ball(ink, scale=(0.17, 0.06, 0.15), parent=self.open)
        ball(clay('FF7A73'), (0, -0.03, -0.075), (0.10, 0.045, 0.06), self.open)

        self.stars = empty((0, 0, 1.06), self.body)
        for i in range(3):
            a = math.radians(120 * i)
            ball(clay('FFC93C', rough=0.3, coat=0.6, glow=0.2),
                 (0.78 * math.cos(a), 0.78 * math.sin(a), 0), 0.13, self.stars)

        self.arms = []
        for side in (-1, 1):
            shoulder = empty((side * 0.98, -0.12, 0.02), self.body)
            ball(skin, (side * 0.20, 0, 0), (0.33, 0.17, 0.17), shoulder)
            self.arms.append(shoulder)
        self.feet = [ball(clay(feet), (s * 0.42, -0.18, 0.17), (0.27, 0.36, 0.18), self.root)
                     for s in (-1, 1)]

        self.card = empty((1.36, -0.62, 0.40), self.body)
        box(clay('FFFFFF'), (0, 0, 0), (0.80, 0.09, 1.02), self.card, bevel=0.045)
        box(clay('8E6BE0'), (0, -0.03, 0), (0.67, 0.09, 0.89), self.card, bevel=0.04)
        points = [(r * math.sin(math.radians(36 * i)), r * math.cos(math.radians(36 * i)))
                  for i in range(10) for r in [0.24 if i % 2 == 0 else 0.13]]
        plate(clay('FFC93C', rough=0.3, coat=0.6), points, 0.05, self.card, (0, -0.12, 0), bevel=0.03)

        self.brolly = empty((0.98, -0.3, 0.1), self.body)
        self.brolly.rotation_euler = (math.radians(4), math.radians(-14), 0)
        rod(clay('FFFFFF'), (0, 0, 0.72), 0.045, 1.75, self.brolly)
        tube(clay(CORAL), arc(0.13, -0.16, 0.13, 180, 360), 0.05, self.brolly)
        dome = empty((0, 0, 1.12), self.brolly)
        for i in range(8):
            a = math.radians(45 * i)
            verts, faces, steps = [(0, 0, 0.62)], [], 8
            for r in range(1, steps + 1):
                k = r / steps
                for s in range(7):
                    b = a + math.radians(45 * s / 6)
                    scallop = 0.09 * k ** 4 * math.sin(math.pi * s / 6)
                    verts.append((1.22 * math.sin(k * 1.45) * math.cos(b), 1.22 * math.sin(k * 1.45) * math.sin(b),
                                  0.62 * math.cos(k * 1.45) + scallop))
            for s in range(6):
                faces.append((0, 1 + s, 2 + s))
                for r in range(steps - 1):
                    q = 1 + r * 7 + s
                    faces.append((q, q + 7, q + 8, q + 1))
            mesh = bpy.data.meshes.new('dome')
            mesh.from_pydata(verts, [], faces)
            part = bpy.data.objects.new('dome', mesh)
            bpy.context.collection.objects.link(part)
            thick = part.modifiers.new('t', 'SOLIDIFY')
            thick.thickness = 0.05
            finish(part, clay(TEAL if i % 2 else 'FFF6E3'), dome)
        ball(clay(CORAL), (0, 0, 0.68), 0.085, dome)

        self.hoop = empty((0, 0, 0.95), self.root)
        self.belt = ring(clay(CORAL, rough=0.3, coat=0.6), (0, 0, 0), 1.42, 0.095, self.hoop)
        self.spin = empty(parent=self.hoop)
        self.beads = [ball(clay(TEAL, rough=0.25, coat=0.8), (0, -1.42, 0), 0.2, self.spin)]
        for a in (140, 235):
            self.beads.append(ball(
                clay('FFFFFF', rough=0.3),
                (1.42 * math.sin(math.radians(a)), -1.42 * math.cos(math.radians(a)), 0),
                0.125, self.spin))

        self.hat = empty((0.30, -0.12, 0.93), self.body)
        self.hat.rotation_euler = (math.radians(6), math.radians(19), 0)
        rod(clay(TEAL), (0, 0, 0.34), 0.40, 0.80, self.hat, top=0.03)
        ball(clay('FFFFFF'), (0, 0, 0.78), 0.12, self.hat)
        ring(clay('FFFFFF'), (0, 0, -0.05), 0.40, 0.055, self.hat)
        for angle, z in [(-105, 0.12), (-60, 0.30), (-125, 0.42), (-20, 0.10), (-80, 0.56)]:
            r = 0.40 - 0.37 * (z + 0.06) / 0.80
            a = math.radians(angle)
            ball(clay(CORAL), (r * math.cos(a), r * math.sin(a), z), 0.055, self.hat)

    def pose(self, *, squash=1.0, lift=0.0, sway=0.0, turn=0.0, blink=0.0, lids=0.0,
             happy=False, mouth='smile', arms=(20, 20), spin=0.0, hoop=0.95,
             tilt=16.0, roll=0.0, card=None, back=0.0,
             hat=False, shut=False, front=0.0, dizzy=None, gape=1.0,
             brolly=False):
        """Angles in degrees. [squash] > 1 stretches; volume is kept."""
        self.root.location.z = lift
        wide = 1 / math.sqrt(squash)
        self.body.scale = (wide, wide, squash)
        self.body.location.z = 0.22 + 1.03 * squash
        self.body.rotation_euler = (math.radians(-back), math.radians(sway), math.radians(turn))
        for swirl in self.swirls:
            swirl.hide_render = dizzy is None
        for part in self.stars.children:
            part.hide_render = dizzy is None
        self.stars.rotation_euler = (math.radians(10), 0, math.radians(dizzy or 0))
        self.open.scale = (0.7 + 0.3 * gape, 1, gape)
        for eye, lid, curve, line in zip(self.eyes, self.lids, self.happy, self.shut):
            eye.scale.z = max(0.08, 1 - blink)
            for part in [eye, *eye.children]:
                part.hide_render = happy or shut or dizzy is not None
            lid.hide_render = happy or shut or dizzy is not None or lids <= 0
            lid.location.z = 0.16 + 0.17 * (1 - lids)
            curve.hide_render = not happy
            line.hide_render = not shut
        self.smile.hide_render = mouth != 'smile'
        self.flat.hide_render = mouth != 'flat'
        for part in self.open.children:
            part.hide_render = mouth != 'open'
        for side, arm, angle in zip((-1, 1), self.arms, arms):
            arm.rotation_euler = (0, math.radians(-side * angle), 0)
        for part in self.card.children:
            part.hide_render = card is None
        self.card.rotation_euler = (math.radians(-8), math.radians(card or 0), math.radians(-10))
        for part in self.hat.children:
            part.hide_render = not hat
        for part in self.brolly.children_recursive:
            part.hide_render = not brolly
        self.hoop.location.z = hoop
        self.hoop.location.y = front
        self.hoop.rotation_euler = (math.radians(tilt), math.radians(roll), 0)
        self.spin.rotation_euler.z = math.radians(spin)


SWING = dict(hoop=1.36, tilt=90, spin=128, front=0.15)


def blink_at(t, *moments):
    return max([max(0, 1 - abs(t - m) / 0.035) for m in moments])


def frame_pose(name, t):
    """Pose at [t] in 0..1; every loop ends where it starts."""
    wave = math.sin(2 * math.pi * t)
    if name == 'hello':
        return dict(squash=1 + 0.02 * math.sin(4 * math.pi * t), sway=4 * wave, turn=5 * wave,
                    blink=blink_at(t, 0.62), mouth='open',
                    arms=(-25, 48 + 24 * math.sin(6 * math.pi * t)),
                    spin=360 * t, roll=5 * wave, lift=0.05 + 0.04 * wave)
    if name == 'low':
        return dict(squash=0.88 + 0.035 * wave, sway=3 * math.sin(2 * math.pi * t - 0.8),
                    lids=0.56 + 0.34 * max(0, math.sin(2 * math.pi * t - 0.5)),
                    mouth='flat', arms=(-52, -52), hoop=0.11, tilt=0, spin=28)
    if name == 'mid':
        return dict(squash=1 + 0.015 * wave, lift=0.12 + 0.10 * wave,
                    turn=9 * math.sin(2 * math.pi * t + 0.6),
                    blink=blink_at(t, 0.3, 0.78),
                    arms=(-14 + 8 * wave, -14 + 8 * wave), spin=360 * t, roll=4 * wave)
    if name == 'give':
        nod = math.sin(4 * math.pi * t)
        return dict(squash=1 + 0.025 * nod, sway=5 + 3 * wave, turn=-4 + 4 * wave,
                    blink=blink_at(t, 0.45), mouth='open', card=10 + 5 * wave,
                    arms=(-12 + 10 * wave, 14 + 5 * wave), spin=360 * t, roll=3 * wave,
                    lift=0.05 + 0.04 * nod, hoop=0.72)
    if name == 'cheer':
        hop = abs(math.sin(2 * math.pi * t))
        return dict(squash=0.94 + 0.10 * hop, lift=0.15 * hop, sway=6 * wave, happy=True,
                    mouth='open', arms=(62 + 8 * wave, 62 - 8 * wave), spin=720 * t,
                    hoop=2.42 + 0.06 * hop, tilt=9, roll=6 * math.sin(2 * math.pi * t + 1))
    if name == 'party':
        step = abs(wave)
        return dict(squash=0.95 + 0.08 * step, lift=0.10 * step, sway=9 * wave, happy=True,
                    mouth='open', arms=(30 + 34 * wave, 30 - 34 * wave), spin=720 * t,
                    roll=7 * wave, hat=True)
    if name == 'gaze':
        return dict(squash=0.93 + 0.02 * wave, back=29 + 2 * wave, turn=7 * wave,
                    sway=2.5 * wave, blink=blink_at(t, 0.35, 0.42), arms=(-42, -42),
                    hoop=0.11, tilt=0, spin=28)
    if name == 'pet':
        return dict(squash=0.95 + 0.03 * math.sin(4 * math.pi * t), sway=9 * wave, turn=-6 * wave,
                    happy=True, arms=(-34 + 6 * wave, -34 - 6 * wave), spin=360 * t, roll=-5 * wave)
    if name == 'dizzy':
        round_ = math.cos(2 * math.pi * t)
        return dict(squash=0.96, sway=13 * wave, back=7 * round_, dizzy=-360 * t, mouth='flat',
                    arms=(22 + 26 * wave, 22 - 26 * wave), spin=-720 * t, hoop=0.8,
                    tilt=16 + 8 * round_, roll=14 * math.sin(2 * math.pi * t + 1))
    if name == 'yawn':
        k = max(0, math.sin(math.pi * min(1, max(0, (t - 0.12) / 0.7)))) ** 0.7
        return dict(squash=1 + 0.07 * k, back=12 * k, sway=3 * wave, shut=k > 0.35, blink=min(1, k * 2.5),
                    mouth='open' if k > 0.2 else 'smile', gape=0.3 + 1.3 * k,
                    arms=(-14 + 78 * k, -14 + 62 * k), spin=360 * t)
    if name == 'umbrella':
        return dict(squash=1 + 0.018 * math.sin(4 * math.pi * t), sway=-3 + 3 * wave, turn=5 * wave,
                    blink=blink_at(t, 0.55), arms=(-20 + 8 * wave, 26), spin=360 * t,
                    roll=3 * wave, hoop=0.8, brolly=True)
    if name == 'doze':
        lids = [0, 0.30, 0.45, 0.58, 0.70, 0.82, 0.94, 1][round(t * FRAMES)]
        k = min(1, lids)
        return dict(SWING, squash=1 - 0.05 * k, sway=11 * k * k, lids=lids, shut=lids == 1,
                    mouth='open' if lids < 0.3 else 'smile', arms=(48 - 74 * k, 48 - 74 * k))
    if name == 'sleep':
        breath = 0.5 - 0.5 * math.cos(2 * math.pi * t)
        return dict(SWING, squash=0.95 + 0.045 * breath, sway=11 - 1.5 * breath, shut=True,
                    mouth='smile', arms=(-26 + 5 * breath, -26 + 5 * breath))
    u = (2 * t) % 1
    if u < 0.24:
        k = math.sin(math.pi * u / 0.24)
        squash, lift = 1 - 0.17 * k, 0.0
    else:
        k = (u - 0.24) / 0.76
        lift, squash = 3.0 * k * (1 - k), 1 + 0.10 * abs(1 - 2 * k)
    raised = 30 + 34 * min(1, lift)
    return dict(squash=squash, lift=lift, sway=5 * math.sin(2 * math.pi * t), happy=True,
                mouth='open', arms=(raised, raised), spin=1080 * t,
                hoop=0.98, roll=9 * math.sin(4 * math.pi * t))


def duo(pilo, friend, t):
    """Two moons hand in hand inside one hoop, swaying towards each other."""
    wave = math.sin(2 * math.pi * t)
    for one, side in ((pilo, -1), (friend, 1)):
        hop = abs(math.sin(2 * math.pi * t + (0 if side < 0 else math.pi / 2)))
        outer, inner = 34 + 14 * wave * side, -18
        one.pose(squash=0.96 + 0.06 * hop, lift=0.10 * hop, sway=-side * (4 + 4 * wave),
                 turn=-side * 12, blink=blink_at(t, 0.3 if side < 0 else 0.55),
                 mouth='open' if side < 0 else 'smile',
                 arms=(outer, inner) if side < 0 else (inner, outer),
                 spin=360 * t, hoop=0.85, tilt=11, roll=4 * wave)
        one.root.location.x = side * 1.12
    for part in [*friend.hoop.children_recursive]:
        part.hide_render = True
    pilo.hoop.location.x = 1.12
    pilo.hoop.scale = (1.78, 1.45, 1.45)


KEYS = {'high': 64}
MILLIS = {'high': 31, 'low': 80, 'sleep': 100, 'yawn': 80, 'pet': 60}
RESTS = ('low', 'gaze', 'sleep')


def bead_pictures(out):
    """The two beads on their own, lit like the ones on the hoop."""
    for name, colour, rough, coat in (('bead', TEAL, 0.25, 0.8), ('pearl', 'FFFFFF', 0.3, 0.25)):
        clear()
        stage(160, 2.04, look=(0, 0, 1.2), samples=64, shadow=False)
        ball(clay(colour, rough=rough, coat=coat), (0, 0, 1.2), 1)
        render(f'{out}/{name}.png')
        Image.open(f'{out}/{name}.png').save(f'{out}/{name}.webp', quality=92)
        os.remove(f'{out}/{name}.png')


if __name__ == '__main__':
    out, names = sys.argv[1:]
    for name in names.split(','):
        if name == 'beads':
            bead_pictures(out)
            continue
        clear()
        two = name == 'duo'
        ortho = 6.0 if two else 4.15
        shadow = name not in ('doze', 'sleep')
        stage(800, ortho, look=(0, 0, 1.15 if two else 1.52), shadow=shadow)
        pilo = Pilo()
        if two:
            friend = Pilo(FRIEND, FRIEND_DARK, TEAL)
        if name == 'doze':
            for i in range(8):
                pilo.pose(**frame_pose(name, i / FRAMES))
                render(f'{out}/{name}{i}.png')
                Image.open(f'{out}/{name}{i}.png').save(f'{out}/{name}{i}.webp', quality=85, method=6)
                os.remove(f'{out}/{name}{i}.png')
            continue
        film(name, KEYS.get(name, FRAMES),
             (lambda t: duo(pilo, friend, t)) if two else (lambda t: pilo.pose(**frame_pose(name, t))),
             out, millis=MILLIS.get(name, 50), ortho=ortho, shadow=shadow,
             beads=() if name in RESTS else pilo.beads, belt=pilo.belt)
