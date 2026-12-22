"""Draws the app icon and writes every size iOS and Android already list.

python icon.py <repo-root>
"""
import glob
import os
import sys
import tempfile

from PIL import Image

from pilo import Pilo
from scene import clear, render, stage

root = sys.argv[1]
clear()
stage(1024, 3.15, look=(0, 0, 1.12), samples=48, shadow=False)
Pilo().pose(mouth='smile', arms=(-14, 40), spin=30, tilt=16, roll=-6)
with tempfile.TemporaryDirectory() as tmp:
    render(f'{tmp}/icon.png')
    art = Image.open(f'{tmp}/icon.png').convert('RGBA')
icon = Image.new('RGBA', art.size, '#7CC8FB')
icon.alpha_composite(art)
icon = icon.convert('RGB')  # Apple refuses transparent icons
for path in (glob.glob(f'{root}/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png')
             + glob.glob(f'{root}/android/app/src/main/res/mipmap-*/ic_launcher.png')):
    size = Image.open(path).size
    icon.resize(size, Image.LANCZOS).save(path)
    print(os.path.relpath(path, root), size)
