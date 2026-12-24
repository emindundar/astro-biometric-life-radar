import sys

from fontTools.ttLib import TTFont

font = TTFont("assets/fonts/Baloo2-ExtraBold.ttf")
print(font["name"].getDebugName(0), "|", font["name"].getDebugName(13))
em = font["head"].unitsPerEm
up, down = round(em * 0.82), round(em * 0.26)
font["hhea"].ascent, font["hhea"].descent, font["hhea"].lineGap = up, -down, 0
os2 = font["OS/2"]
os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap = up, -down, 0
os2.usWinAscent, os2.usWinDescent = up, down
for record in font["name"].names:
    if record.nameID in (1, 3, 4, 6, 16):
        record.string = "PiloTitle"
font.save(sys.argv[1])
