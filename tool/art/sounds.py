import sys
import wave
from pathlib import Path

import numpy as np

RATE = 22050
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/sounds")
NOISE = np.random.default_rng(7)

VOWELS = {
    "u": [(430, 1.0), (1000, 0.35), (3000, 0.05)],
    "o": [(620, 1.0), (1150, 0.5), (3200, 0.08)],
    "a": [(1000, 1.0), (1700, 0.7), (3500, 0.2)],
    "i": [(420, 0.9), (2900, 0.8), (3900, 0.4)],
    "m": [(330, 1.0), (1300, 0.08), (2600, 0.02)],
}


def clock(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def curve(points, t):
    at, values = zip(*points)
    return np.interp(t / t[-1], at, values)


def fade(sound, rise=0.008, fall=0.05):
    t = np.arange(len(sound)) / RATE
    return sound * np.clip(t / rise, 0, 1) * np.clip((t[-1] - t) / fall, 0, 1)


def loud(sound, peak):
    return sound / np.abs(sound).max() * peak


def smooth(sound, width):
    return np.convolve(sound, np.ones(width) / width, "same")


def voice(seconds, pitch, vowels, swell, wobble=0.012, breath=0.03):
    t = clock(seconds)
    f0 = curve(pitch, t) * (1 + wobble * np.sin(2 * np.pi * 7 * t))
    phase = 2 * np.pi * np.cumsum(f0) / RATE
    places = np.linspace(0, 1, len(vowels))
    weights = [
        np.interp(t / t[-1], places, np.eye(len(vowels))[i]) for i in range(len(vowels))
    ]
    out = np.zeros_like(t)
    for n in range(1, 16):
        f = f0 * n
        mouth = sum(
            w * sum(a * np.exp(-(((f - peak) / (0.22 * peak + 90)) ** 2)) for peak, a in VOWELS[v])
            for w, v in zip(weights, vowels)
        )
        out += np.where(f < RATE * 0.45, (mouth + 0.04) / n**0.6, 0) * np.sin(n * phase)
    out = loud(out, 1) + 0.5 * breath * smooth(NOISE.standard_normal(len(t)), 3)
    return fade(out * curve(swell, t), 0.015, 0.06)


def joined(*parts):
    total = max(int(at * RATE) + len(sound) for at, sound in parts)
    out = np.zeros(total)
    for at, sound in parts:
        start = int(at * RATE)
        out[start : start + len(sound)] += sound
    return out


def squeak(base):
    push = voice(0.13, [(0, base), (0.6, base * 1.55), (1, base * 1.45)], "ui", [(0, 0.5), (0.5, 1), (1, 0.7)], 0, 0.06)
    release = voice(0.11, [(0, base * 1.3), (1, base * 0.85)], "iu", [(0, 0.6), (1, 0.2)], 0, 0.08)
    return joined((0, push), (0.14, release))


def giggle():
    return joined(
        *[
            (i * 0.115, voice(0.1, [(0, f * 1.18), (1, f * 0.92)], "ia", [(0, 1), (1, 0.3)], 0, 0.08) * g)
            for i, (f, g) in enumerate([(760, 0.8), (860, 1), (800, 0.9), (720, 0.7)])
        ]
    )


def chime(notes, gap, ring=0.9):
    parts = []
    for i, f in enumerate(notes):
        t = clock(ring)
        tone = sum(
            a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * d)
            for m, a, d in [(1, 1, 5), (2, 0.28, 8), (3.01, 0.1, 13), (5.4, 0.05, 28)]
        )
        parts.append((i * gap, fade(tone, 0.004, 0.15)))
    return joined(*parts)


def thud():
    t = clock(0.22)
    drop = np.sin(2 * np.pi * np.cumsum(95 + 150 * np.exp(-t * 45)) / RATE) * np.exp(-t * 20)
    felt = smooth(NOISE.standard_normal(len(t)), 9) * np.exp(-t * 90)
    knock = 0.9 * np.sin(2 * np.pi * 420 * t) * np.exp(-t * 60)
    return fade(drop + 0.8 * felt + knock, 0.002, 0.05)


def whoosh():
    t = clock(0.34)
    noise = NOISE.standard_normal(len(t))
    air = smooth(noise, 5) - smooth(noise, 21)
    whistle = np.sin(2 * np.pi * np.cumsum(500 + 1300 * (t / t[-1]) ** 1.6) / RATE)
    twang = np.sin(2 * np.pi * np.cumsum(170 + 14 * np.sin(2 * np.pi * 28 * t)) / RATE) * np.exp(-t * 16)
    swell = np.sin(np.pi * np.clip(t / t[-1], 0, 1) ** 0.7)
    return fade((air * 1.4 + whistle * 0.22) * swell + 0.6 * twang, 0.004, 0.08)


def gulp():
    t = clock(0.13)
    pop = np.sin(2 * np.pi * np.cumsum(300 + 620 * (t / t[-1]) ** 2) / RATE) * np.exp(-t * 14)
    yum = voice(0.2, [(0, 560), (0.5, 700), (1, 640)], "mm", [(0, 0.6), (0.5, 1), (1, 0.4)])
    return joined((0, fade(pop, 0.003, 0.03)), (0.15, yum * 0.7))


def purr():
    t = clock(0.9)
    hum = voice(0.9, [(0, 430), (0.4, 520), (1, 450)], "mmm", [(0, 0.3), (0.35, 1), (1, 0.1)], 0.006, 0.06)
    return fade(hum * (0.62 + 0.38 * np.sin(2 * np.pi * 21 * t)), 0.05, 0.2)


C5, D5, E5, G5, A5, C6 = 523.25, 587.33, 659.25, 783.99, 880.0, 1046.5

SOUNDS = {
    "squeak0": (squeak(620), 0.4),
    "squeak1": (squeak(700), 0.4),
    "squeak2": (squeak(560), 0.4),
    "giggle": (giggle(), 0.42),
    "low": (voice(0.62, [(0, 520), (0.25, 600), (1, 330)], "aou", [(0, 0.4), (0.3, 1), (1, 0.15)], 0.008, 0.1), 0.28),
    "mid": (voice(0.26, [(0, 520), (0.5, 600), (1, 560)], "mu", [(0, 0.7), (0.5, 1), (1, 0.4)]), 0.23),
    "high": (voice(0.42, [(0, 560), (0.35, 760), (0.7, 1010), (1, 960)], "uii", [(0, 0.5), (0.6, 1), (1, 0.6)], 0.02), 0.3),
    "yes": (
        joined(
            (0, voice(0.14, [(0, 640), (1, 760)], "ia", [(0, 0.8), (1, 0.5)])),
            (0.16, voice(0.26, [(0, 860), (0.4, 1000), (1, 900)], "ii", [(0, 0.8), (0.3, 1), (1, 0.3)], 0.02)),
        ),
        0.3,
    ),
    "hmm": (voice(0.4, [(0, 500), (0.45, 460), (1, 660)], "mm", [(0, 0.7), (0.5, 0.8), (1, 0.5)]), 0.21),
    "thud": (thud(), 0.55),
    "whoosh": (whoosh(), 0.32),
    "gulp": (gulp(), 0.4),
    "star": (chime([E5 * 2, A5 * 2], 0.09), 0.26),
    "shape": (chime([C5, E5, G5, C6, E5 * 2], 0.1, 1.1), 0.32),
    "asleep": (chime([G5, E5, C5], 0.34, 1.4), 0.2),
    **{f"note{i}": (chime([f], 0, 1.0), 0.2) for i, f in enumerate([C5, D5, E5, G5, A5])},
    "purr": (purr(), 0.3),
    "dizzy": (voice(0.95, [(0, 820), (0.2, 560), (0.4, 760), (0.6, 480), (0.8, 640), (1, 380)], "uououo", [(0, 0.8), (0.5, 1), (1, 0.15)], 0.03), 0.27),
}

OUT.mkdir(parents=True, exist_ok=True)
for name, (sound, peak) in SOUNDS.items():
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", ""))
        file.writeframes((loud(sound, peak) * 32767).astype("<i2").tobytes())
