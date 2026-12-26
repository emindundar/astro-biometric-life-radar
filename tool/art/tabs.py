"""Still, small pictures for the section bar, cut from the finished art.

python tabs.py <asset-dir>
"""
import sys

from PIL import Image

NAMES = ['sun', 'moon', 'rising', 'scope', 'book', 'star', 'aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo',
         'libra', 'scorpio', 'sagittarius', 'capricorn', 'aquarius', 'pisces', 'mercury', 'venus', 'mars',
         'jupiter', 'saturn', 'uranus', 'neptune', 'pluto']

art = sys.argv[1]
for name in NAMES:
    picture = Image.open(f'{art}/{name}.webp').convert('RGBA')
    picture = picture.crop(picture.getchannel('A').point(lambda a: 255 * (a > 20)).getbbox())
    side = max(picture.size)
    square = Image.new('RGBA', (side, side))
    square.paste(picture, ((side - picture.width) // 2, (side - picture.height) // 2))
    square.resize((120, 120), Image.LANCZOS).save(f'{art}/tab_{name}.webp', quality=88)
