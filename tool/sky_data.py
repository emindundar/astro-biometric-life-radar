"""Writes lib/src/features/sky/star_data.dart. Run from the project folder:
pip install ephem==4.2.1 pygeomag, then python tool/sky_data.py"""
import math
import re

import ephem
import ephem.stars as S
from pygeomag import GeoMag
when=ephem.Date('2027/1/1')
names={}
seen={}
for n in S.stars:
    if n == 'Alcaid': continue  # an older spelling of Alkaid
    s=S.star(n); s.compute(when,epoch=when)
    k=(round(math.degrees(s.a_ra),2),round(math.degrees(s.a_dec),2))
    if k in seen: continue
    seen[k]=n
    if math.degrees(s.a_dec)>-55 and s.mag<4.3: names[n]=(math.degrees(s.a_ra),math.degrees(s.a_dec),s.mag)
for n,ra,dec,mag in [('Navi','0:56:42.53','60:43:00.3',2.15),('Ruchbah','1:25:48.95','60:14:07.0',2.66),('Segin','1:54:23.73','63:40:12.4',3.35)]:
    s=ephem.FixedBody(); s._ra=ra; s._dec=dec; s._epoch=ephem.J2000; s.compute(when,epoch=when)
    names[n]=(math.degrees(s.a_ra),math.degrees(s.a_dec),mag)
need='Dubhe Merak Phecda Megrez Alioth Mizar Alkaid Betelgeuse Bellatrix Mintaka Alnilam Alnitak Saiph Rigel Schedar Caph Navi Ruchbah Segin Alcyone Polaris Sirius Vega Arcturus Capella Altair Deneb Castor Pollux'.split()
for n in need:
    if n not in names: raise SystemExit('missing '+n)
out=["/// Real stars: name, right ascension, declination (degrees, for 2027) and\n/// magnitude, where smaller is brighter. Written by `tool/sky_data.py`.\nconst stars = <String, (double, double, double)>{\n"]
for n,(a,d,m) in sorted(names.items(),key=lambda x:x[1][2]): out.append(f"  '{n}': ({a:.2f}, {d:.2f}, {m:.1f}),\n")
out.append("};\n\n/// How far east of true north a compass points, in degrees, for 2027 (World\n/// Magnetic Model 2025). By city.\nconst compassErrors = <String, double>{\n")
g=GeoMag(coefficients_file='wmm/WMM_2025.COF')
src=open('lib/src/features/chart/cities.dart').read()
for n,la,lo in re.findall(r"City\(\s*'((?:[^'\\]|\\.)*)',\s*(-?[\d.]+),\s*(-?[\d.]+)",src):
    out.append(f"  '{n}': {g.calculate(glat=float(la),glon=float(lo),alt=0,time=2027.0).d:.1f},\n")
out.append("};\n")
open('lib/src/features/sky/star_data.dart','w').write(''.join(out)); print(len(names))
