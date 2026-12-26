"""Twelve clay toys, one per zodiac sign, all with Pilo's face.

python signs.py <out-dir> <name|all> [frame ...]
"""
import math
import sys

from props import CORAL, CREAM, INK, LEAF, PLUM, SKY, SUN, TEAL, WOOD, heart, soften, star
from scene import (arc, ball, box, clay, clear, empty, plate, render, ring, rod,
                   stage, tube)

FRAMES = 32
FLAT = (math.pi / 2, 0, 0)
WHITE, PINK, AMBER, HORN = 'FFFFFF', 'FF9EBB', 'FF9F1C', 'F2DDB8'
eyes = []


def face(o, at, size, gap=0.36, up=0.08, eye=0.13, cheeks=PINK, mouth=True):
    """Draws a face that follows the front of the ellipsoid at [at]."""
    sx, sy, sz = size if isinstance(size, tuple) else (size,) * 3
    r = min(sx, sz)

    def front(x, z, out=0.0):
        depth = math.sqrt(max(0, 1 - (x / sx) ** 2 - (z / sz) ** 2))
        return at[0] + x, at[1] - sy * depth - out, at[2] + z

    for s in (-1, 1):
        e = empty(front(s * gap * r, up * r, -0.02 * r), o)
        eyes.append(e)
        ball(clay(INK, rough=0.12, coat=1), scale=(eye * r, 0.07 * r, eye * 1.3 * r), parent=e)
        ball(clay(WHITE, glow=0.6), (-0.04 * r, -0.07 * r, 0.06 * r), 0.042 * r, e)
        ball(clay(cheeks), front(s * (gap + 0.24) * r, (up - 0.26) * r, -0.03 * r),
             (0.12 * r, 0.06 * r, 0.08 * r), o)
    if mouth:
        line = arc(0, (up - 0.13) * r, 0.13 * r, 205, 335)
        tube(clay(INK), [front(x, z, 0.01 * r) for x, _, z in line], 0.028 * r, o)


def feet(o, colour, z=-1.12, gap=0.36, r=0.22):
    for s in (-1, 1):
        ball(clay(colour), (s * gap, -0.12, z), (r, r * 1.25, r * 0.8), o)


def bend(mat, points, radius, o, n=24):
    """A tube that turns softly through three points and has round ends."""
    a, b, c = points
    line = [tuple((1 - k) ** 2 * p + 2 * k * (1 - k) * q + k * k * w for p, q, w in zip(a, b, c))
            for k in [i / n for i in range(n + 1)]]
    return capped(mat, line, radius, o)


def capped(mat, line, radius, o):
    tube(mat, line, radius, o)
    for end in (line[0], line[-1]):
        ball(mat, end, radius, o)


def spiral(cx, cz, s, turns=1.35, start=0.52, end=0.1, n=60):
    points = []
    for i in range(n + 1):
        k = i / n
        a, r = math.radians(100) + turns * 2 * math.pi * k, start + (end - start) * k
        points.append((cx - s * r * math.cos(a), -0.12 - 0.22 * k, cz + r * math.sin(a)))
    return points


def aries(o):
    wool = clay('FFF3DF')
    for i in range(12):
        a = i * math.pi / 6
        ball(wool, (0.78 * math.cos(a), 0.12, -0.18 + 0.78 * math.sin(a)), 0.36, o)
    ball(wool, (0, 0.2, -0.18), (0.95, 0.62, 0.95), o)
    for x, z in [(-0.26, 0.62), (0.04, 0.72), (0.3, 0.6)]:
        ball(wool, (x, -0.42, z), 0.25, o)
    head = (0.6, 0.5, 0.62)
    ball(clay('F6B98C'), (0, -0.4, -0.08), head, o)
    face(o, (0, -0.4, -0.08), head)
    for s in (-1, 1):
        capped(clay(AMBER), spiral(s * 0.84, 0.3, s), 0.17, o)
    feet(o, WOOD, z=-1.2)


def taurus(o):
    hide = clay('C9774F')
    ball(hide, (0, 0.1, -0.55), (0.88, 0.7, 0.72), o)
    head = (0.88, 0.7, 0.74)
    ball(hide, (0, -0.12, 0.22), head, o)
    face(o, (0, -0.12, 0.22), head, gap=0.46, up=0.2, mouth=False)
    ball(clay('FFD3BF'), (0, -0.66, -0.06), (0.46, 0.32, 0.3), o)
    for s in (-1, 1):
        ball(clay(INK), (s * 0.16, -0.95, 0.02), (0.05, 0.04, 0.07), o)
        capped(clay(HORN), arc(s * 0.62, 1.05, 0.36, -90 - s * 20, -90 + s * 95), 0.13, o)
        ear = ball(hide, (s * 0.98, -0.05, 0.42), (0.3, 0.12, 0.17), o)
        ear.rotation_euler = (0, s * 0.3, 0)
    ring(clay(SUN, rough=0.25), (0, -0.98, -0.18), 0.15, 0.04, o, FLAT)
    feet(o, '8E4B32', gap=0.42, r=0.26)


def gemini(o):
    kids = []
    for s, colour, dark in ((-1, SKY, '2F86D6'), (1, SUN, AMBER)):
        g = empty((s * 0.68, 0.0, -0.15), o)
        ball(clay(colour), scale=0.68, parent=g)
        face(g, (0, 0, 0), 0.68)
        tube(clay(dark), arc(s * 0.3, 0.6, 0.3, 180 if s > 0 else 0, 90, y=0), 0.05, g)
        plate(clay(CORAL if s < 0 else TEAL), soften(star(0.24, 0.13), passes=5), 0.08, g,
              (s * 0.34, 0, 0.98), bevel=0.05)
        feet(g, dark, z=-0.66, gap=0.24, r=0.17)
        kids.append(g)

    def move(t):
        for g, phase in zip(kids, (0, math.pi)):
            g.location.z = -0.1 + 0.13 * math.sin(4 * math.pi * t + phase)
    return move


def cancer(o):
    shell = clay(CORAL)
    size = (1.0, 0.7, 0.72)
    ball(shell, (0, 0, -0.3), size, o)
    face(o, (0, 0, -0.3), size, gap=0.42, up=0.14)
    arms = []
    for s in (-1, 1):
        for i in range(3):
            x = 0.42 + 0.2 * i
            bend(clay('D93F3A'), [(s * x, -0.1, -0.72 + 0.07 * i), (s * (x + 0.34), -0.12, -0.78 + 0.1 * i),
                                  (s * (x + 0.26), -0.14, -1.15 + 0.1 * i)], 0.075, o)
        g = empty((s * 0.86, -0.05, -0.05), o)
        tube(shell, [(0, 0, 0), (s * 0.24, 0, 0.22), (s * 0.18, 0, 0.5)], 0.11, g)
        claw = [(px, pz) for px, _, pz in arc(0, 0, 0.42, 90 + 32, 450 - 32, n=40)]
        plate(shell, soften(claw + [(0, 0.05)], passes=4), 0.2, g, (s * 0.16, -0.05, 0.8),
              (0, -s * 0.2, 0), bevel=0.1)
        arms.append((g, s))

    def move(t):
        for g, s in arms:
            g.rotation_euler = (0, s * 0.16 * math.sin(4 * math.pi * t), 0)
    return move


def leo(o):
    mane = empty((0, 0.12, 0.15), o)
    for i in range(14):
        a = 2 * math.pi * i / 14
        p = ball(clay('E8622C' if i % 2 else AMBER),
                 (0.88 * math.sin(a), 0.1 * (i % 2), 0.88 * math.cos(a)), (0.26, 0.24, 0.42), mane)
        p.rotation_euler = (0, a, 0)
    ball(clay(SUN), (0, 0.2, -0.75), (0.58, 0.5, 0.52), o)
    size = (0.86, 0.7, 0.8)
    ball(clay(SUN), (0, -0.05, 0.15), size, o)
    face(o, (0, -0.05, 0.15), size, up=0.14, mouth=False)
    for s in (-1, 1):
        ball(clay('FFF1CC'), (s * 0.13, -0.74, -0.06), (0.18, 0.12, 0.14), o)
        ball(clay(SUN), (s * 0.6, -0.25, 0.82), 0.22, o)
        ball(clay('FFB59B'), (s * 0.6, -0.42, 0.82), 0.12, o)
    ball(clay('B5473A'), (0, -0.85, 0.06), (0.11, 0.07, 0.08), o)
    feet(o, AMBER, z=-1.18, gap=0.34, r=0.24)

    def move(t):
        mane.rotation_euler = (0, 0.1 * math.sin(2 * math.pi * t), 0)
    return move


def virgo(o):
    """Başak also means an ear of wheat."""
    gold, pale = clay(SUN), clay('FFDD85')
    size = (0.62, 0.55, 0.66)
    ball(gold, (0, -0.05, -0.32), size, o)
    face(o, (0, -0.05, -0.32), size, gap=0.38)
    top = empty((0, 0, 0.1), o)
    for row in range(4):
        for s in (-1, 1):
            grain = ball(gold if row % 2 else pale, (s * (0.36 - 0.05 * row), 0.02, 0.12 + 0.28 * row),
                         (0.18, 0.18, 0.33), top)
            grain.rotation_euler = (0, s * 0.55, 0)
            tube(pale, [(s * (0.5 - 0.05 * row), 0.02, 0.32 + 0.28 * row),
                        (s * (0.74 - 0.08 * row), 0.02, 0.66 + 0.26 * row)], 0.022, top)
    tube(clay(AMBER), [(0, 0.08, 0), (0, 0.08, 1.2)], 0.13, top)
    ball(pale, (0, 0, 1.22), (0.17, 0.17, 0.3), top)
    tube(clay(LEAF), [(0, 0.1, -0.85), (0, 0.1, -1.4)], 0.09, o)
    for s in (-1, 1):
        leaf = ball(clay(LEAF), (s * 0.42, 0, -1.12), (0.42, 0.1, 0.15), o)
        leaf.rotation_euler = (0, -s * 0.5, 0)
        bow = ball(clay(CORAL), (s * 0.2, -0.32, -0.98), (0.21, 0.1, 0.14), o)
        bow.rotation_euler = (0, s * 0.35, 0)
    ball(clay(CORAL), (0, -0.4, -0.98), 0.1, o)

    def move(t):
        top.rotation_euler = (0, 0.09 * math.sin(2 * math.pi * t), 0)
    return move


def libra(o):
    gold = clay(SUN, rough=0.28)
    ball(clay(PLUM), (0, 0, -0.62), (0.68, 0.58, 0.6), o)
    face(o, (0, 0, -0.62), (0.68, 0.58, 0.6))
    feet(o, '7647C4', z=-1.18, gap=0.3, r=0.2)
    rod(gold, (0, 0, 0.35), 0.08, 1.0, o)
    ball(gold, (0, 0, 0.95), 0.17, o)
    beam = empty((0, 0, 0.8), o)
    tube(gold, [(-1.08, 0, 0), (0, 0, 0.08), (1.08, 0, 0)], 0.07, beam)
    pans = []
    for s in (-1, 1):
        p = empty((s * 1.08, 0, 0), beam)
        for x in (-0.34, 0.34):
            tube(gold, [(0, 0, 0), (x, 0, -0.62)], 0.022, p)
        rod(gold, (0, 0, -0.68), 0.24, 0.16, p, top=0.42)
        if s < 0:
            plate(clay(CORAL), heart(0.22), 0.12, p, (0, -0.05, -0.38), bevel=0.06)
        else:
            plate(clay(TEAL), soften(star(0.26, 0.14), passes=5), 0.12, p, (0, -0.05, -0.36), bevel=0.05)
        pans.append(p)

    def move(t):
        tilt = 0.16 * math.sin(2 * math.pi * t)
        beam.rotation_euler = (0, tilt, 0)
        for p in pans:
            p.rotation_euler = (0, -tilt, 0)
    return move


def scorpio(o):
    skin, dark = clay(PLUM), clay('7647C4')
    size = (0.82, 0.68, 0.64)
    ball(skin, (-0.1, 0, -0.55), size, o)
    face(o, (-0.1, 0, -0.55), size, gap=0.4, up=0.12)
    tail = empty((0.45, 0.25, -0.45), o)
    for i in range(7):
        a = math.radians(-60 + 34 * i)
        ball(skin if i % 2 else dark, (0.1 + 0.62 * math.cos(a), 0.05, 0.62 + 0.72 * math.sin(a)),
             0.27 - 0.018 * i, tail)
    rod(clay(SUN), (-0.62, 0.0, 0.98), 0.15, 0.42, tail, (0, math.radians(215), 0), top=0.02, bevel=0.02)
    for s in (-1, 1):
        for i in range(3):
            x = -0.1 + s * (0.5 + 0.14 * i)
            bend(dark, [(x, -0.05, -0.85), (x + s * 0.26, -0.1, -0.86), (x + s * 0.2, -0.14, -1.2)], 0.065, o)
        claw = [(px, pz) for px, _, pz in arc(0, 0, 0.28, 90 + 34, 450 - 34, n=40)]
        x = -0.1 + s * 0.95
        tube(skin, [(-0.1 + s * 0.65, -0.3, -0.55), (x, -0.42, -0.45)], 0.09, o)
        plate(skin, soften(claw + [(0, 0.03)], passes=4), 0.16, o, (x, -0.45, -0.2),
              (0, -s * 0.15, 0), bevel=0.08)

    def move(t):
        tail.rotation_euler = (0, 0.1 * math.sin(4 * math.pi * t), 0)
    return move


def sagittarius(o):
    size = (0.78, 0.68, 0.76)
    ball(clay(TEAL), (-0.25, 0.1, -0.3), size, o)
    face(o, (-0.25, 0.1, -0.3), size)
    feet(empty((-0.25, 0, 0), o), '0E9385', z=-1.08, gap=0.32)
    hat = empty((-0.25, 0.1, 0.32), o)
    hat.rotation_euler = (0, -0.18, 0)
    rod(clay(LEAF), (0, 0, 0.02), 0.72, 0.14, hat, top=0.62, bevel=0.06)
    rod(clay(LEAF), (0, 0, 0.36), 0.5, 0.6, hat, top=0.1, bevel=0.08)
    feather = ball(clay(CORAL), (0.42, -0.25, 0.42), (0.1, 0.06, 0.42), hat)
    feather.rotation_euler = (0, 0.5, 0)
    g = empty((0.55, -0.7, -0.25), o)
    bow = arc(-0.35, 0, 0.92, -68, 68)
    capped(clay(WOOD), bow, 0.085, g)
    tube(clay(CREAM), [bow[0], (-0.28, 0, 0), bow[-1]], 0.022, g)
    arrow = empty(parent=g)
    tube(clay(CREAM), [(-0.28, 0, 0), (0.72, 0, 0)], 0.045, arrow)
    plate(clay(SUN), soften(star(0.26, 0.14), passes=5), 0.1, arrow, (0.8, 0, 0), bevel=0.05)

    def move(t):
        g.rotation_euler = (0, -0.35 + 0.1 * math.sin(2 * math.pi * t), 0)
    move(0)
    return move


def capricorn(o):
    fur = clay('DDE3F2')
    ball(fur, (0, 0.15, -0.65), (0.72, 0.6, 0.62), o)
    size = (0.72, 0.62, 0.76)
    ball(fur, (0, -0.08, 0.1), size, o)
    face(o, (0, -0.08, 0.1), size, gap=0.42, up=0.18, mouth=False)
    ball(clay('F7F9FF'), (0, -0.55, -0.22), (0.36, 0.28, 0.27), o)
    ball(clay(INK), (0, -0.83, -0.12), (0.1, 0.05, 0.07), o)
    rod(clay('F7F9FF'), (0, -0.5, -0.62), 0.04, 0.45, o, top=0.2, bevel=0.03)
    for s in (-1, 1):
        horn = [(s * (0.26 + 0.5 * k * k), 0.1 + 0.25 * k, 0.72 + 0.72 * math.sin(k * 2.0)) for k in
                [i / 20 for i in range(21)]]
        for i, p in enumerate(horn[::3]):
            ball(clay(WOOD if i % 2 else 'C67A46'), p, 0.19 - 0.014 * i, o)
        ear = ball(fur, (s * 0.84, 0, 0.3), (0.32, 0.1, 0.15), o)
        ear.rotation_euler = (0, s * 0.35, 0)
    feet(o, '5D6A94', z=-1.18)


def aquarius(o):
    pail = clay(SKY)
    rod(pail, (0, 0, -0.42), 0.68, 1.35, o, top=0.95, bevel=0.1)
    ring(clay('2F86D6'), (0, 0, 0.26), 0.95, 0.09, o)
    size = (0.83, 0.83, 1.6)
    face(o, (0, 0, -0.42), size, gap=0.34, up=0.0, eye=0.13)
    water = empty((0, 0, 0.3), o)
    sea = clay('A6E6FF', rough=0.08, coat=1)
    ball(sea, (0, 0, 0), (0.86, 0.86, 0.22), water)
    for x, z, r in [(-0.4, 0.14, 0.3), (0.05, 0.24, 0.38), (0.46, 0.12, 0.28)]:
        ball(sea, (x, -0.1, z), r, water)
    drops = []
    for x, z, r, phase in [(-0.62, 0.78, 0.13, 0.0), (0.1, 1.0, 0.17, 0.35), (0.68, 0.74, 0.11, 0.7)]:
        d = ball(sea, (x, -0.1, z), (r, r, r * 1.3), o)
        drops.append((d, z, phase))
    for s in (-1, 1):
        ball(clay('2F86D6'), (s * 0.98, 0, 0.1), (0.1, 0.12, 0.14), o)

    def move(t):
        water.rotation_euler = (0, 0.1 * math.sin(2 * math.pi * t), 0)
        for d, z, phase in drops:
            d.location.z = z + 0.13 * math.sin(2 * math.pi * (t + phase))
    return move


def fish(o, colour, fin, at, way):
    g = empty(at, o)
    size = (0.72, 0.5, 0.52)
    ball(clay(colour), scale=size, parent=g)
    face(g, (0, 0, 0), size, gap=0.36, up=0.12, eye=0.15)
    tail = empty((-way * 0.62, 0, 0), g)
    plate(clay(fin), soften([(0, 0), (-way * 0.5, 0.42), (-way * 0.36, 0), (-way * 0.5, -0.42)], passes=6),
          0.1, tail, bevel=0.06)
    plate(clay(fin), soften([(-0.28, 0), (0.24, 0), (-way * 0.2, 0.34)], passes=5), 0.1, g,
          (0, 0, 0.45), bevel=0.05)
    side = ball(clay(fin), (way * 0.1, -0.5, -0.3), (0.17, 0.06, 0.1), g)
    side.rotation_euler = (0, way * 0.5, 0)
    return g, tail


def pisces(o):
    one = fish(o, CORAL, SUN, (0.18, 0, 0.55), 1)
    two = fish(o, '6FA8FF', 'B9A7FF', (-0.18, -0.1, -0.6), -1)
    bubbles = [(ball(clay('CDEBFF', rough=0.05, coat=1), (x, -0.2, z), r, o), z, p)
               for x, z, r, p in [(1.12, 0.95, 0.1, 0), (1.2, -0.1, 0.14, 0.4), (-1.22, 0.05, 0.1, 0.7)]]

    def move(t):
        for (g, tail), way, phase in ((one, 1, 0), (two, -1, math.pi)):
            wave = 2 * math.pi * t + phase
            g.location.x = way * 0.18 + 0.1 * math.sin(wave)
            tail.rotation_euler = (0, 0, 0.5 * math.sin(2 * wave))
        for b, z, p in bubbles:
            b.location.z = z + 0.1 * math.sin(2 * math.pi * (t + p))
    return move


SIGNS = {f.__name__: f for f in (aries, taurus, gemini, cancer, leo, virgo, libra, scorpio,
                                 sagittarius, capricorn, aquarius, pisces)}

def main(toys):
    out, name, *only = sys.argv[1:]
    for key in toys if name == 'all' else name.split(','):
        clear()
        eyes.clear()
        stage(320, 3.4, shadow=False)
        root = empty()
        root.scale = (0.92 if key in ('cancer', 'capricorn', 'sagittarius') else 1,) * 3
        move = toys[key](root)
        for i in map(int, only) if only else range(FRAMES):
            t = i / FRAMES
            root.rotation_euler = (0, 0, math.radians(14) * math.sin(2 * math.pi * t))
            root.location.z = 0.05 * math.sin(4 * math.pi * t)
            if move:
                move(t)
            for e in eyes:
                e.scale.z = {20: 0.45, 21: 0.12, 22: 0.45}.get(i, 1)
            render(f'{out}/{key}_{i:03}.png')


if __name__ == '__main__':
    main(SIGNS)
