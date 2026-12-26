"""Eight clay planets, Pilo's cousins.

python planets.py <out-dir> <name|all> [frame ...]
"""
import math

from props import CORAL, heart, soften
from scene import ball, clay, plate, ring, tube
from signs import face, feet, main


def body(o, colour, dark, r=0.95):
    ball(clay(colour), scale=r, parent=o)
    face(o, (0, 0, 0), r)
    feet(o, dark, z=-r - 0.08)


def belt(o, colour, z, r=0.95, width=0.09, out=0.93):
    ring(clay(colour), (0, 0, z), math.sqrt(r * r - z * z) * out, width, o)


def mercury(o):
    body(o, '9CC9F2', '4C86C6', 0.8)
    for s in (-1, 1):
        for i in range(3):
            wing = ball(clay('FFFFFF'), (s * (0.92 + 0.12 * i), 0.1, 0.2 + 0.17 * i), (0.3, 0.1, 0.12), o)
            wing.rotation_euler = (0, -s * (0.35 + 0.2 * i), 0)


def venus(o):
    body(o, 'FFA8C5', 'E0608D')
    plate(clay(CORAL), soften(heart(0.3), passes=2), 0.16, o, (0.42, -0.35, 0.92), (0, 0.4, 0), bevel=0.06)


def mars(o):
    body(o, 'FF7B57', 'B83F2B', 0.88)
    for x, z, r in ((-0.38, 0.6, 0.16), (0.15, 0.74, 0.1), (0.52, 0.5, 0.12)):
        depth = math.sqrt(max(0, 0.88 ** 2 - x * x - z * z))
        ball(clay('D9553A'), (x, -depth + 0.02, z), (r, 0.06, r * 0.8), o)


def jupiter(o):
    body(o, 'F3C79A', 'A8683E', 1.02)
    belt(o, 'D99A68', 0.5, 1.02)
    belt(o, 'FFE3C2', 0.72, 1.02, 0.07)
    belt(o, 'D99A68', -0.56, 1.02, 0.1)
    ball(clay('E2694C'), (0.42, -0.72, -0.5), (0.2, 0.12, 0.13), o)


def saturn(o):
    body(o, 'F6D77F', 'B98A2E', 0.82)
    for r, w, colour in ((1.22, 0.085, 'C6B3F2'), (1.42, 0.06, '9B84DB')):
        ring(clay(colour), (0, 0, -0.3), r, w, o, (0.3, 0.16, 0))


def uranus(o):
    body(o, '8FE3DC', '3FA79F', 0.86)
    ring(clay('E9FFFC'), (0, 0, 0), 1.2, 0.05, o, (1.2, 0.35, 0))


def neptune(o):
    body(o, '5B8DEF', '2F55B5', 0.92)
    for z, a in ((0.52, 0.25), (0.66, 0.5), (-0.5, 0.1)):
        r = math.sqrt(0.92 ** 2 - z * z) + 0.005
        tube(clay('CFE0FF'), [(r * math.sin(a + k / 12), -r * math.cos(a + k / 12), z + 0.03 * math.sin(k / 2))
                              for k in range(-7, 8)], 0.045, o)


def pluto(o):
    body(o, 'E9D3BE', '9C7B62', 0.72)
    plate(clay('FFF6EA'), soften(heart(0.26), passes=2), 0.1, o, (0.22, -0.52, 0.5), (-0.5, 0.25, 0), bevel=0.04)


PLANETS = {f.__name__: f for f in (mercury, venus, mars, jupiter, saturn, uranus, neptune, pluto)}

if __name__ == '__main__':
    main(PLANETS)
