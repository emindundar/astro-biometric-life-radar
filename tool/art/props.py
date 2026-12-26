"""Clay objects: one per astrological house, the big three, and an app icon.

python props.py <out-dir> <name|all> [frame ...]
"""
import math
import sys

import bpy

from scene import (arc, ball, box, clay, clear, empty, plate, render, ring, rod,
                   stage, tube)

FRAMES = 32
CREAM, INK = 'FFF6E3', '3B2F5C'
CORAL, TEAL, SUN, SKY = 'FF5A4E', '19C2B0', 'FFC53D', '4DA8F5'
PLUM, LEAF, WOOD = '9B6BE8', '4CC27A', 'E0935A'
FLAT = (math.pi / 2, 0, 0)


def star(outer, inner, points=5):
    return [((outer if i % 2 == 0 else inner) * math.sin(math.pi * i / points),
             (outer if i % 2 == 0 else inner) * math.cos(math.pi * i / points))
            for i in range(points * 2)]


def soften(outline, passes=10, n=160):
    """Rounds sharp corners, which the plate's bevel would turn into spikes."""
    edges = list(zip(outline, outline[1:] + outline[:1]))
    lengths = [math.dist(a, b) for a, b in edges]
    points, step = [], sum(lengths) / n
    for i in range(n):
        d, j = i * step, 0
        while d > lengths[j] and j < len(edges) - 1:
            d, j = d - lengths[j], j + 1
        (ax, az), (bx, bz) = edges[j]
        k = d / lengths[j] if lengths[j] else 0
        points.append((ax + (bx - ax) * k, az + (bz - az) * k))
    for _ in range(passes):
        points = [tuple((points[i - 1][c] + 2 * points[i][c] + points[(i + 1) % n][c]) / 4
                        for c in (0, 1)) for i in range(n)]
    return points


def heart(k):
    return soften([(k * 16 * math.sin(a) ** 3 / 16,
             k * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a)
                  - math.cos(4 * a)) / 16)
            for a in [2 * math.pi * i / 80 for i in range(80)]], passes=24)


def crescent(r):
    d, q = 0.42 * r, 0.74 * r
    x = (r * r - q * q + d * d) / (2 * d)
    a = math.degrees(math.acos(x / r))
    b = math.degrees(math.atan2(math.sqrt(r * r - x * x), x - d))
    outer = [(px, pz) for px, _, pz in arc(0, 0, r, a, 360 - a, n=60)]
    inner = [(px, pz) for px, _, pz in arc(d, 0, q, 360 - b, b, n=60)]
    return soften(outer + inner[1:-1], passes=30)


def h01(o):
    ring(clay(CORAL), (0, 0, 0.45), 0.78, 0.14, o, FLAT)
    rod(clay('CDEBFF', rough=0.08, coat=1), (0, 0, 0.45), 0.76, 0.1, o, FLAT)
    rod(clay(CORAL), (0, 0, -0.85), 0.14, 0.9, o)
    ball(clay(SUN), (0, 0, -1.32), 0.2, o)
    tube(clay('FFFFFF', glow=0.6), arc(0, 0.45, 0.5, 110, 160, y=-0.08), 0.045, o)


def h02(o):
    gem = clay(PLUM, rough=0.12, coat=1)
    rod(gem, (0, 0, -0.42), 0.1, 1.25, o, top=1.1, bevel=0.03, sides=8)
    rod(gem, (0, 0, 0.44), 1.1, 0.45, o, top=0.66, bevel=0.03, sides=8)
    for x, z, r in [(-1.05, 0.95, 0.24), (1.1, -0.6, 0.18)]:
        plate(clay(SUN), star(r, r * 0.42, points=4), 0.06, o, (x, -0.2, z), bevel=0.03)


def h03(o):
    box(clay(CREAM), (0, 0, 0), (2.1, 0.3, 1.45), o, bevel=0.12)
    tube(clay(SKY), [(-0.95, -0.17, 0.62), (0, -0.2, -0.12), (0.95, -0.17, 0.62)], 0.05, o)
    plate(clay(CORAL), heart(0.3), 0.08, o, (0, -0.24, -0.08), bevel=0.04)


def h04(o):
    box(clay(CREAM), (0, 0, -0.45), (1.6, 1.3, 1.25), o, bevel=0.1)
    plate(clay(CORAL), [(-1.12, 0), (1.12, 0), (0, 0.95)], 1.4, o, (0, 0, 0.18), bevel=0.1).data.splines[0].use_smooth = False
    box(clay(CORAL), (0.55, 0.1, 0.85), (0.28, 0.28, 0.6), o, bevel=0.05)
    box(clay(WOOD), (-0.3, -0.66, -0.68), (0.46, 0.12, 0.78), o, bevel=0.05)
    ball(clay(SUN), (-0.16, -0.75, -0.68), 0.05, o)
    box(clay(SKY, glow=0.2), (0.4, -0.66, -0.4), (0.42, 0.1, 0.42), o, bevel=0.05)


def h05(o):
    rod(clay(CREAM), (0, 0.15, -0.65), 0.07, 1.7, o)
    fan = empty((0, 0, 0.35), o)
    for i, colour in enumerate((CORAL, SUN, TEAL, PLUM)):
        blade = empty(parent=fan)
        blade.rotation_euler = (0, math.pi / 2 * i, 0)
        plate(clay(colour), [(0, 0), (0.95, 0.1), (0.72, 0.72), (0.1, 0.6)], 0.1,
              blade, (0, -0.02 * i, 0), bevel=0.06)
    ball(clay(CREAM), (0, -0.16, 0), 0.15, fan)
    return fan


def h06(o):
    box(clay(WOOD), (0, 0.05, 0), (1.6, 0.18, 2.1), o, bevel=0.1)
    box(clay(CREAM), (0, -0.08, -0.08), (1.32, 0.1, 1.7), o, bevel=0.04)
    box(clay(INK), (0, -0.12, 0.98), (0.7, 0.2, 0.26), o, bevel=0.08)
    for i, colour in enumerate((LEAF, LEAF, 'D9CFE8')):
        z = 0.48 - i * 0.5
        rod(clay(colour), (-0.4, -0.16, z), 0.17, 0.08, o, FLAT, bevel=0.03)
        if i < 2:
            tube(clay('FFFFFF'), [(-0.48, -0.23, z), (-0.42, -0.23, z - 0.07),
                                  (-0.31, -0.23, z + 0.08)], 0.026, o)
        box(clay('D9CFE8'), (0.2, -0.14, z), (0.68, 0.06, 0.13), o, bevel=0.05)


def h07(o):
    plate(clay(CORAL), heart(0.82), 0.3, o, (-0.32, 0.12, 0.18), (0, 0.2, 0), bevel=0.12)
    plate(clay('FFB3C7'), heart(0.58), 0.28, o, (0.62, -0.32, -0.45), (0, -0.25, 0), bevel=0.12)


def h08(o):
    gold = clay(SUN, rough=0.28)
    k = empty(parent=o)
    k.rotation_euler = (0, 0.6, 0)
    ring(gold, (0, 0, 0.72), 0.45, 0.16, k, FLAT)
    ball(clay(PLUM, rough=0.15, coat=1), (0, 0, 0.72), (0.24, 0.16, 0.24), k)
    rod(gold, (0, 0, -0.45), 0.14, 1.5, k)
    box(gold, (0.26, 0, -0.98), (0.45, 0.2, 0.2), k, bevel=0.06)
    box(gold, (0.2, 0, -0.6), (0.33, 0.2, 0.2), k, bevel=0.06)


def h09(o):
    for i in range(8):
        a = i * math.pi / 4
        s = ball(clay(CORAL if i % 2 else CREAM), (0.16 * math.cos(a), 0.16 * math.sin(a), 0.42),
                 (0.78, 0.40, 0.88), o)
        s.rotation_euler.z = a
    for x in (-0.24, 0.24):
        rod(clay(INK), (x, -0.1, -0.68), 0.025, 0.6, o)
    box(clay(WOOD), (0, 0, -1.1), (0.62, 0.55, 0.42), o, bevel=0.1)


def h10(o):
    rod(clay(PLUM), (0, 0, -0.55), 1.1, 1.5, o, top=0.12, bevel=0.1, sides=7)
    rod(clay(CREAM), (0, 0, -0.02), 0.42, 0.55, o, top=0.10, bevel=0.06, sides=7)
    rod(clay(INK), (0, 0, 0.7), 0.045, 1.1, o)
    plate(clay(CORAL), [(0, 0.28), (0.85, 0), (0, -0.28)], 0.1, o, (0.04, 0, 0.93), bevel=0.05)


def h11(o):
    for x, y, z, r, colour in [(-0.68, 0.1, -0.3, 0.6, TEAL), (0.68, 0.1, -0.3, 0.6, CORAL),
                               (0, -0.3, 0.38, 0.66, SUN)]:
        g = empty((x, y, z), o)
        ball(clay(colour), scale=r, parent=g)
        for s in (-1, 1):
            ball(clay(INK, rough=0.12, coat=1), (s * r * 0.33, -r * 0.93, r * 0.12),
                 (r * 0.1, r * 0.06, r * 0.14), g)
        tube(clay(INK), [(px, -r * 0.985, pz) for px, _, pz in
                         arc(0, r * 0.02, r * 0.14, 205, 335)], r * 0.035, g)


def h12(o):
    plate(clay(SUN), crescent(0.72), 0.3, o, (0.1, 0.15, 0.42), (0, 0.35, 0), bevel=0.12)
    for x, z, r in [(-0.75, -0.62, 0.42), (-0.2, -0.45, 0.56), (0.45, -0.55, 0.48), (0.9, -0.72, 0.32)]:
        ball(clay('F4F7FF'), (x, -0.2, z), r, o)


def sun(o):
    ball(clay(SUN, glow=0.15), scale=0.72, parent=o)
    rays = empty(parent=o)
    for i in range(10):
        a = i * math.pi / 5
        rod(clay('FF9F1C'), (1.08 * math.sin(a), 0, 1.08 * math.cos(a)), 0.17, 0.42, rays,
            (0, a, 0), top=0.05, bevel=0.04)
    return rays


def moon(o):
    plate(clay('E8ECFF'), crescent(1.0), 0.36, o, (0.15, 0, 0), (0, 0.35, 0), bevel=0.16)
    for x, z, r in [(0.55, 0.12, 0.15), (0.92, -0.22, 0.09)]:
        ball(clay(SUN), (x, -0.2, z), r, o)


def rising(o):
    box(clay(TEAL), (0, 0, -0.75), (2.3, 1.0, 0.5), o, bevel=0.2)
    ball(clay(SUN, glow=0.15), (0, 0.1, -0.32), 0.72, o)
    plate(clay(CORAL), [(-0.42, 0), (-0.17, 0), (-0.17, -0.35), (0.17, -0.35), (0.17, 0),
                        (0.42, 0), (0, 0.45)], 0.12, o, (0, -0.1, 0.92), bevel=0.05)


def cloud(o):
    for x, z, r in [(-0.85, -0.15, 0.45), (-0.25, 0.15, 0.62), (0.45, 0.05, 0.52), (0.98, -0.2, 0.36)]:
        ball(clay('F4F7FF'), (x, 0, z), r, o)


def star_(o):
    plate(clay(SUN), soften(star(1.05, 0.55), passes=8), 0.36, o, bevel=0.16)


def scope(o):
    for x, y in [(-0.75, -0.3), (0.75, -0.3), (0, 0.6)]:
        tube(clay(WOOD), [(0, 0, -0.1), (x, y, -1.3)], 0.08, o)
    ball(clay(SUN), (0, 0, -0.05), 0.2, o)
    g = empty((0, 0, 0.2), o)
    g.rotation_euler = (0, math.radians(52), 0)
    rod(clay(PLUM), (0, 0, 0.35), 0.4, 1.25, g, bevel=0.06)
    rod(clay(CORAL), (0, 0, -0.55), 0.3, 0.6, g, bevel=0.05)
    rod(clay(INK), (0, 0, -0.98), 0.17, 0.35, g, bevel=0.04)
    rod(clay(SUN), (0, 0, 0.95), 0.5, 0.24, g, bevel=0.08)
    rod(clay('CDEBFF', rough=0.08, coat=1), (0, 0, 1.05), 0.38, 0.1, g, bevel=0.03)


def mailbox(o):
    rod(clay(WOOD), (0, 0.15, -0.95), 0.13, 0.95, o)
    arch = [(-0.72, -0.5), (0.72, -0.5)] + [(x, z) for x, _, z in arc(0, 0.2, 0.72, 0, 180, n=24)]
    plate(clay(CORAL), arch, 1.2, o, (0, 0.1, 0.1), bevel=0.08)
    plate(clay(CREAM), [(x * 0.82, z * 0.82) for x, z in arch], 0.1, o, (0, -0.56, 0.1), bevel=0.04)
    plate(clay(SUN), soften(star(0.34, 0.18), passes=5), 0.1, o, (0, -0.68, 0.18), bevel=0.05)
    flag = empty((0.82, -0.1, 0.1), o)
    rod(clay(INK), (0, 0, 0.42), 0.05, 0.95, flag)
    box(clay(SUN), (0.2, 0, 0.72), (0.42, 0.1, 0.3), flag, bevel=0.05)


def camera(o):
    box(clay(CREAM), (0, 0.05, -0.2), (1.9, 0.6, 1.3), o, bevel=0.18)
    box(clay(TEAL), (0, 0.03, -0.32), (1.94, 0.62, 0.62), o, bevel=0.1)
    rod(clay(INK), (0, -0.4, -0.22), 0.5, 0.3, o, FLAT, bevel=0.06)
    rod(clay(SKY, rough=0.08, coat=1), (0, -0.55, -0.22), 0.34, 0.12, o, FLAT, bevel=0.05)
    ball(clay('FFFFFF', glow=0.6), (-0.12, -0.63, -0.08), 0.07, o)
    box(clay(SUN, glow=0.2), (0.62, -0.28, 0.24), (0.36, 0.12, 0.22), o, bevel=0.05)
    rod(clay(CORAL), (-0.62, 0, 0.5), 0.17, 0.2, o, bevel=0.05)
    photo = empty((0.2, 0.05, 0.75), o)
    box(clay('FFFFFF'), (0, 0, 0), (0.95, 0.07, 0.85), photo, bevel=0.03)
    box(clay(INK), (0, -0.04, 0.05), (0.75, 0.05, 0.6), photo, bevel=0.02)
    plate(clay(SUN), soften(star(0.2, 0.1), passes=4), 0.05, photo, (0, -0.09, 0.08), bevel=0.02)


def almanac(o):
    box(clay(CREAM), (0, 0, -0.1), (1.9, 0.3, 1.9), o, bevel=0.14)
    box(clay(CORAL), (0, -0.02, 0.68), (1.94, 0.34, 0.5), o, bevel=0.12)
    for x in (-0.5, 0.5):
        ring(clay(INK), (x, -0.08, 0.95), 0.17, 0.05, o, (0, math.pi / 2, 0))
    plate(clay(SUN), soften(star(0.56, 0.3), passes=6), 0.16, o, (0, -0.24, -0.32), bevel=0.07)


def bolt(o):
    plate(clay(SUN), soften([(0.25, 1.2), (-0.75, -0.15), (-0.1, -0.15), (-0.3, -1.2),
                             (0.75, 0.3), (0.1, 0.3)], passes=6), 0.4, o, bevel=0.14)


def book(o):
    box(clay(PLUM), (0, 0, 0), (1.6, 0.42, 2.05), o, bevel=0.12)
    box(clay(CREAM), (0.1, 0, 0), (1.56, 0.3, 1.88), o, bevel=0.04)
    box(clay(PLUM), (0, -0.2, 0), (1.6, 0.12, 2.05), o, bevel=0.06)
    for z in (-0.65, 0, 0.65):
        ring(clay(SUN, rough=0.28), (-0.78, -0.05, z), 0.2, 0.05, o)
    plate(clay(CORAL), heart(0.42), 0.12, o, (0.1, -0.3, 0.1), bevel=0.06)


def puff(o, colour='F4F7FF', z=0.45):
    for x, dz, r in [(-0.72, -0.1, 0.42), (-0.18, 0.16, 0.6), (0.45, 0.04, 0.5), (0.9, -0.16, 0.34)]:
        ball(clay(colour), (x, 0, z + dz), r, o)


def falling(o, make, top=-0.05, deep=1.25):
    """Things that fall from the puff in a seamless loop."""
    drops = []
    for i, x in enumerate((-0.75, -0.3, 0.12, 0.52, 0.88)):
        d = empty((x, -0.05, 0), o)
        make(d)
        drops.append((d, (i * 0.37) % 1))

    def move(t):
        for d, phase in drops:
            k = (2 * t + phase) % 1
            d.location.z = top - deep * k
            d.scale = (max(0.01, min(1, 5 * k, 4 * (1 - k))),) * 3
    return move


def rain(o):
    puff(o, 'B9C6E6')
    return falling(o, lambda d: ball(clay(SKY, rough=0.1, coat=1), scale=(0.085, 0.085, 0.17), parent=d))


def snow(o):
    puff(o)
    return falling(o, lambda d: ball(clay('FFFFFF', glow=0.25), scale=0.12, parent=d))


def storm(o):
    puff(o, '8D97C4')
    flash = plate(clay(SUN, glow=0.4), soften([(0.2, 0.7), (-0.42, -0.1), (-0.05, -0.1), (-0.18, -0.75),
                                             (0.42, 0.18), (0.06, 0.18)], passes=5), 0.24, o,
                  (0, -0.2, -0.65), bevel=0.08)

    def move(t):
        flash.scale = (1 + 0.12 * math.sin(4 * math.pi * t),) * 3
    return move


def fog(o):
    puff(o)
    bars = [ball(clay('DCE3F4'), (0, -0.1, z), (w, 0.16, 0.12), o)
            for z, w in ((-0.35, 1.0), (-0.72, 0.8), (-1.08, 0.95))]

    def move(t):
        for i, bar in enumerate(bars):
            bar.location.x = 0.2 * math.sin(2 * math.pi * t + i * 2.1)
    return move


def mug(o):
    rod(clay(TEAL), (0, 0, -0.45), 0.66, 1.1, o, bevel=0.1)
    ring(clay(TEAL), (0.72, 0, -0.45), 0.32, 0.1, o, FLAT)
    rod(clay('8A5236'), (0, 0, 0.09), 0.55, 0.06, o, bevel=0.02)
    plate(clay(CREAM), heart(0.28), 0.1, o, (0, -0.68, -0.45), bevel=0.04)
    steam = []
    for x, phase in ((-0.25, 0), (0.05, 0.33), (0.32, 0.66)):
        g = empty((x, 0, 0.3), o)
        tube(clay('FFFFFF', glow=0.3), [(0.08 * math.sin(k * 5), 0, k * 0.55) for k in
                                        [i / 12 for i in range(13)]], 0.05, g)
        steam.append((g, phase))

    def move(t):
        for g, phase in steam:
            k = (t + phase) % 1
            g.location.z = 0.2 + 0.4 * k
            g.scale = (max(0.01, min(1, 4 * k, 3 * (1 - k))),) * 3
    return move


PROPS = {f.__name__.strip('_'): f for f in (h01, h02, h03, h04, h05, h06, h07, h08, h09, h10, h11,
                                h12, sun, moon, rising, cloud, star_,
                                scope, mailbox, camera, almanac, bolt, book,
                                rain, snow, storm, fog, mug)}

if __name__ == '__main__':
    out, name, *only = sys.argv[1:]
    for key in PROPS if name == 'all' else name.split(','):
        clear()
        stage(320, 3.3, shadow=False)
        root = empty()
        spinner = PROPS[key](root)
        for i in map(int, only) if only else range(FRAMES):
            t = i / FRAMES
            root.rotation_euler = (0, 0, math.radians(24) * math.sin(2 * math.pi * t))
            root.location.z = 0.07 * math.sin(4 * math.pi * t)
            if callable(spinner):
                spinner(t)
            elif spinner:
                step = math.pi / 2 if key == 'h05' else math.pi / 5
                spinner.rotation_euler = (0, step * 2 * t, 0)
            render(f'{out}/{key}_{i:03}.png')
