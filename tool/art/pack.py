"""Turns rendered frames into looping, transparent WebP files.

python pack.py <frame-dir> <asset-dir>
"""
import glob
import os
import sys

from PIL import Image, ImageChops, ImageFilter

src, dst = sys.argv[1:]
names = sorted({os.path.basename(f)[:-8] for f in glob.glob(f'{src}/*_*.png')})
for name in names:
    frames = [Image.open(f).convert('RGBA') for f in sorted(glob.glob(f'{src}/{name}_*.png'))]
    w, h = frames[0].size
    if w == 480:
        pad = 34
        mask = Image.new('L', (w, h), 0)
        mask.paste(255, (pad, 0, w - pad, h - pad))
        mask = mask.filter(ImageFilter.GaussianBlur(pad / 2.2))
        for f in frames:
            r, g, b, a = f.split()
            solid = a.point(lambda v: 255 if v > 200 else 0).filter(ImageFilter.MaxFilter(3))
            a = ImageChops.multiply(a, ImageChops.lighter(mask, solid))
            f.putalpha(a.point(lambda v: max(0, v - 8) * 255 // 247))
    if name == 'doze':
        for i, f in enumerate(frames):
            f.save(f'{dst}/doze{i}.webp', quality=85, method=6)
        continue
    ms = {'low': 80, 'sleep': 100, 'yawn': 80, 'pet': 60}.get(name, 50)
    frames[0].save(f'{dst}/{name}.webp', save_all=True, append_images=frames[1:],
                   duration=ms, loop=0, quality=80, method=4, minimize_size=False)
    print(name, len(frames), os.path.getsize(f'{dst}/{name}.webp') // 1024, 'KB')
