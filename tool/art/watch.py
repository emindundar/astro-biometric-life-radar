"""Small films of Pilo for the watch, beads drawn in. Usage: watch.py (from the project root, on a Mac).

watchOS cannot read WebP, so `heics.swift` turns each film into an HEIC sequence.
"""
import json
import os
import subprocess
import tempfile

from PIL import Image

SIDE = 240
ART = 'assets/art'
told = json.load(open(f'{ART}/films.json'))
beads = [Image.open(f'{ART}/{name}.webp').convert('RGBA') for name in ('bead', 'pearl')]

for name, skip in (('hello', 1), ('low', 1), ('mid', 1), ('high', 2), ('cheer', 1)):
    film, book, frames = Image.open(f'{ART}/{name}.webp'), told[name], []
    for key in range(0, book['keys'], skip):
        film.seek(key)
        toy = film.convert('RGBA')
        page = Image.new('RGBA', toy.size)
        for hidden in (1, 0):
            for index, path in enumerate(book.get('beads', [])):
                x, y, wide, hides = path[key * len(path) // book['keys']]
                if hides == hidden:
                    size = round(wide * toy.width * 1.02)
                    bead = beads[index > 0].resize((size, size), Image.LANCZOS)
                    layer = Image.new('RGBA', toy.size)
                    layer.paste(bead, (round(x * toy.width - size / 2), round(y * toy.width - size / 2)))
                    page = Image.alpha_composite(page, layer)
            if hidden:
                page = Image.alpha_composite(page, toy)
        frames.append(page.resize((SIDE, SIDE), Image.LANCZOS))
    with tempfile.TemporaryDirectory() as room:
        path = os.path.join(room, 'film.webp')
        frames[0].save(path, save_all=True, append_images=frames[1:],
                       duration=book['millis'] * skip, loop=0, lossless=True, method=0)
        subprocess.run(['swift', 'tool/art/heics.swift', path, f'ios/PiloWatch/Films/{name}.heics'], check=True)
