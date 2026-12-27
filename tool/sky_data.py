"""Writes lib/src/features/sky/star_data.dart. Run from the project folder:
pip install ephem==4.2.1 pygeomag, then python tool/sky_data.py"""
import math
import re

import ephem
import ephem.stars as S
from pygeomag import GeoMag
# J2000 degrees and brightness, from the d3-celestial star list (Hipparcos)
FAINT = {
    'bet Ari': (28.66, 20.808, 2.64),
    'gam Ari': (28.3826, 19.2939, 3.88),
    '41 Ari': (42.496, 27.2605, 3.61),
    'tet Tau': (67.1656, 15.8709, 3.4),
    'gam Tau': (64.9483, 15.6276, 3.65),
    'del Tau': (65.7337, 17.5425, 3.77),
    'eps Tau': (67.1542, 19.1804, 3.53),
    'zet Tau': (84.4112, 21.1425, 2.97),
    'eps Gem': (100.983, 25.1311, 3.06),
    'mu Gem': (95.7401, 22.5136, 2.87),
    'del Gem': (110.0307, 21.9823, 3.5),
    'zet Gem': (106.0272, 20.5703, 4.01),
    'alf Cnc': (134.6218, 11.8577, 4.26),
    'del Cnc': (131.1712, 18.1543, 3.94),
    'gam Cnc': (130.8214, 21.4685, 4.66),
    'iot Cnc': (131.6743, 28.7599, 4.03),
    'bet Cnc': (124.1288, 9.1855, 3.53),
    'eta Leo': (151.8331, 16.7627, 3.48),
    'zet Leo': (154.1726, 23.4173, 3.43),
    'mu Leo': (148.1909, 26.007, 3.88),
    'eps Leo': (146.4628, 23.7743, 2.97),
    'del Leo': (168.5271, 20.5237, 2.56),
    'tet Leo': (168.56, 15.4296, 3.33),
    'gam Vir': (190.4152, -1.4494, 2.74),
    'del Vir': (193.9009, 3.3975, 3.39),
    'bet Vir': (177.6738, 1.7647, 3.59),
    'eta Vir': (184.9765, -0.6668, 3.89),
    'zet Vir': (203.6733, -0.5958, 3.38),
    'bet Lib': (229.2517, -9.3829, 2.61),
    'gam Lib': (233.8816, -14.7895, 3.91),
    'sig Lib': (226.0176, -25.282, 3.25),
    'del Sco': (240.0834, -22.6217, 2.29),
    'bet Sco': (241.3593, -19.8055, 2.56),
    'pi Sco': (239.713, -26.1141, 2.89),
    'sig Sco': (245.2972, -25.5928, 2.9),
    'tau Sco': (248.9706, -28.216, 2.82),
    'eps Sco': (252.5409, -34.2932, 2.29),
    'mu Sco': (252.9676, -38.0474, 3),
    'zet Sco': (253.6459, -42.3613, 3.62),
    'eta Sco': (258.0383, -43.2392, 3.32),
    'tet Sco': (264.3297, -42.9978, 1.86),
    'iot Sco': (266.8962, -40.127, 2.99),
    'kap Sco': (265.622, -39.03, 2.39),
    'gam Sgr': (271.452, -30.4241, 2.98),
    'del Sgr': (275.2485, -29.8281, 2.72),
    'lam Sgr': (276.9927, -25.4217, 2.82),
    'phi Sgr': (281.4141, -26.9908, 3.17),
    'tau Sgr': (286.735, -27.6704, 3.32),
    'zet Sgr': (285.653, -29.8801, 2.6),
    'alf Cap': (304.5136, -12.5449, 3.58),
    'bet Cap': (305.2528, -14.7814, 3.05),
    'psi Cap': (311.5239, -25.2709, 4.13),
    'ome Cap': (312.9554, -26.9191, 4.12),
    'zet Cap': (321.6668, -22.4113, 3.77),
    'del Cap': (326.7602, -16.1273, 2.85),
    'gam Cap': (325.0227, -16.6623, 3.69),
    'tet Cap': (316.4868, -17.2329, 4.08),
    'bet Aqr': (322.8897, -5.5712, 2.9),
    'gam Aqr': (335.4141, -1.3873, 3.86),
    'zet Aqr': (337.208, -0.02, 3.65),
    'eta Aqr': (338.8391, -0.1175, 4.04),
    'lam Aqr': (343.1536, -7.5796, 3.73),
    'del Aqr': (343.6626, -15.8208, 3.27),
    'iot Psc': (354.9877, 5.6263, 4.13),
    'tet Psc': (351.9921, 6.379, 4.27),
    'gam Psc': (349.2914, 3.2823, 3.7),
    'kap Psc': (351.7331, 1.2556, 4.95),
    'lam Psc': (355.5117, 1.78, 4.49),
    'ome Psc': (359.8279, 6.8633, 4.03),
    'del Psc': (12.1706, 7.5851, 4.44),
    'eps Psc': (15.7359, 7.8901, 4.27),
    'alf Psc': (30.5118, 2.7638, 3.82),
    'eta Psc': (22.8709, 15.3458, 3.62),
    'omi Psc': (26.3485, 9.1577, 4.26),
    'eps Cyg': (311.5528, 33.9703, 2.48),
    'del Cyg': (296.2437, 45.1308, 2.86),
    'del UMi': (263.0542, 86.5865, 4.35),
    'eps UMi': (251.4927, 82.0373, 4.21),
    'zet UMi': (236.0147, 77.7945, 4.29),
    'gam UMi': (230.1821, 71.834, 3),
    'eta UMi': (244.3762, 75.7553, 4.95),
}
when=ephem.Date('2027/1/1')
names={}
seen={}
for n in S.stars:
    if n == 'Alcaid': continue
    s=S.star(n); s.compute(when,epoch=when)
    k=(round(math.degrees(s.a_ra),2),round(math.degrees(s.a_dec),2))
    if k in seen: continue
    seen[k]=n
    if math.degrees(s.a_dec)>-55 and s.mag<4.3: names[n]=(math.degrees(s.a_ra),math.degrees(s.a_dec),s.mag)
for n,ra,dec,mag in [('Navi','0:56:42.53','60:43:00.3',2.15),('Ruchbah','1:25:48.95','60:14:07.0',2.66),('Segin','1:54:23.73','63:40:12.4',3.35)]:
    s=ephem.FixedBody(); s._ra=ra; s._dec=dec; s._epoch=ephem.J2000; s.compute(when,epoch=when)
    names[n]=(math.degrees(s.a_ra),math.degrees(s.a_dec),mag)
for n,(ra,dec,mag) in FAINT.items():
    s=ephem.FixedBody(); s._ra=math.radians(ra); s._dec=math.radians(dec); s._epoch=ephem.J2000; s.compute(when,epoch=when)
    names[n]=(math.degrees(s.a_ra),math.degrees(s.a_dec),mag)
need='Dubhe Merak Phecda Megrez Alioth Mizar Alkaid Betelgeuse Bellatrix Mintaka Alnilam Alnitak Saiph Rigel Schedar Caph Navi Ruchbah Segin Alcyone Polaris Sirius Vega Arcturus Capella Altair Deneb Castor Pollux'.split()
for n in need:
    if n not in names: raise SystemExit('missing '+n)
out=["const stars = <String, (double, double, double)>{\n"]
for n,(a,d,m) in sorted(names.items(),key=lambda x:x[1][2]): out.append(f"  '{n}': ({a:.2f}, {d:.2f}, {m:.1f}),\n")
out.append("};\n\nconst compassErrors = <String, double>{\n")
g=GeoMag(coefficients_file='wmm/WMM_2025.COF')
src=open('lib/src/features/chart/cities.dart').read()
for n,la,lo in re.findall(r"City\(\s*'((?:[^'\\]|\\.)*)',\s*(-?[\d.]+),\s*(-?[\d.]+)",src):
    out.append(f"  '{n}': {g.calculate(glat=float(la),glon=float(lo),alt=0,time=2027.0).d:.1f},\n")
out.append("};\n")
open('lib/src/features/sky/star_data.dart','w').write(''.join(out)); print(len(names))
# faintStars (every other star brighter than 4.75) comes from the same d3-celestial stars.6.json, moved to 2027 the same way.
