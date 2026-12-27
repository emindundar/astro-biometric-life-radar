import 'dart:math';

import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chart/cities.dart';
import '../chart/natal_chart.dart';
import 'sky_now.dart';
import 'star_data.dart';

const _rad = pi / 180;

typedef Vec = ({double x, double y, double z});

Vec _cross(Vec a, Vec b) => (
  x: a.y * b.z - a.z * b.y,
  y: a.z * b.x - a.x * b.z,
  z: a.x * b.y - a.y * b.x,
);
double _dot(Vec a, Vec b) => a.x * b.x + a.y * b.y + a.z * b.z;
double _length(Vec a) => sqrt(_dot(a, a));
Vec _mix(Vec a, double s, Vec b, double t) =>
    (x: a.x * s + b.x * t, y: a.y * s + b.y * t, z: a.z * s + b.z * t);
Vec _unit(Vec a) => _mix(a, 1 / _length(a), a, 0);

class Hold {
  const Hold(this.east, this.north, this.up);

  static Hold? felt(Vec up, Vec magnet, double error) {
    if (_length(up) == 0 || _length(magnet) == 0) return null;
    final u = _unit(up);
    final side = _cross(_unit(magnet), u);
    if (_length(side) < 0.1) return null;
    final e = _unit(side);
    final n = _cross(u, e);
    final (c, s) = (cos(error * _rad), sin(error * _rad));
    return Hold(_mix(e, c, n, s), _mix(n, c, e, -s), u);
  }

  factory Hold.towards(double azimuth, double altitude) {
    final (ca, sa) = (cos(azimuth * _rad), sin(azimuth * _rad));
    final (ch, sh) = (cos(altitude * _rad), sin(altitude * _rad));
    return Hold(
      (x: ca, y: -sa * sh, z: -sa * ch),
      (x: -sa, y: -ca * sh, z: -ca * ch),
      (x: 0, y: ch, z: -sh),
    );
  }

  final Vec east, north, up;

  Vec see(double azimuth, double altitude) {
    final (ca, sa) = (cos(azimuth * _rad), sin(azimuth * _rad));
    final (ch, sh) = (cos(altitude * _rad), sin(altitude * _rad));
    return _mix(_mix(east, sa * ch, north, ca * ch), 1, up, sh);
  }

  double get azimuth => atan2(-east.z, -north.z) / _rad % 360;
  double get altitude => asin((-up.z).clamp(-1, 1)) / _rad;

  double offFrom(Place at) =>
      acos((-see(at.azimuth, at.altitude).z).clamp(-1, 1)) / _rad;
}

const ownSun = 'Senin Güneş\'in';

const _meanings = {
  'sun': 'özünü',
  'moon': 'duygularını',
  'venus': 'sevgiyi',
  'mars': 'harekete geçişini',
  'jupiter': 'büyüdüğün yeri',
  'saturn': 'sabrını ve emeğini',
};

class Sight {
  const Sight(this.name, this.fact, this.place, {this.body});

  final String name;

  final String fact;
  final Place place;

  final String? body;
}

const _wanted = [
  ('Ay', 'moon', 'Işığı sana bir saniyeden biraz uzun sürede ulaşır.'),
  (
    'Venüs',
    'venus',
    'Ay\'dan sonra gecenin en parlak ışığı. Çoban Yıldızı da denir.',
  ),
  ('Jüpiter', 'jupiter', 'Öteki bütün gezegenlerin toplamından daha ağır.'),
  (
    'Satürn',
    'saturn',
    'Halkaları buz ve kayadan. Görmek için küçük bir teleskop yeter.',
  ),
  ('Mars', 'mars', 'Rengi pastan gelir: toprağında demir var.'),
  ('Orion', 'Alnilam', 'Avcı da denir. Yan yana üç yıldız onun kemeridir.'),
  (
    'Sirius',
    'Sirius',
    'Gecenin en parlak yıldızı. Işığı yola yaklaşık dokuz yıl önce çıktı.',
  ),
  (
    'Büyük Ayı',
    'Megrez',
    'Yedi yıldızı kepçeye benzer. Ucundaki ikisi Kutup Yıldızı\'nı gösterir.',
  ),
  (
    'Kutup Yıldızı',
    'Polaris',
    'Hep kuzeyde durur. Yönünü bulmak için ona bakılır.',
  ),
  ('Ülker', 'Alcyone', 'Küçük bir yıldız kümesi. Çoğu göz altısını sayabilir.'),
  ('Vega', 'Vega', 'Işığı yola yaklaşık 25 yıl önce çıktı.'),
  (
    'Arkturus',
    'Arcturus',
    'Turuncu bir dev. Işığı yola yaklaşık 37 yıl önce çıktı.',
  ),
  ('Kapella', 'Capella', 'Tek görünür ama aslında dört yıldızdır.'),
  ('Kasiyopeya', 'Navi', 'Beş yıldızı gökyüzüne bir W çizer.'),
];

class Overhead {
  Overhead(DateTime now, this.city, {this.bornSun})
    : _utc = now.toUtc(),
      now = SkyNow(now, city);

  final DateTime _utc;
  final City city;
  final double? bornSun;

  final SkyNow now;

  double get compassError => compassErrors[city.name]!;

  late final Map<String, Place> bodies = {
    for (final body in const [
      'sun',
      'moon',
      'mercury',
      'venus',
      'mars',
      'jupiter',
      'saturn',
    ])
      body: bodyPlace(body, _utc, city),
  };

  Place get sun => bodies['sun']!;

  bool get isDark => sun.altitude < -6;

  Place onPath(double longitude) {
    final (l, tilt) = (
      longitude * _rad,
      eph.trueObliquity(eph.julianDayUt(_utc)) * _rad,
    );
    return starPlace(
      atan2(sin(l) * cos(tilt), cos(l)) / _rad,
      asin(sin(l) * sin(tilt)) / _rad,
      _utc,
      city,
    );
  }

  late final List<Place> path = [
    for (var i = 0; i < 360; i++) onPath(i.toDouble()),
  ];

  late final Place? bornAt = switch (bornSun) {
    null => null,
    final longitude => onPath(longitude),
  };

  late final double rising = houseCusps(
    _utc,
    city.latitude,
    city.longitude,
  ).first;

  late final Place risingAt = onPath(rising);

  late final Map<String, Place> zodiac = {
    for (final (i, sign) in signs.indexed) sign: onPath(i * 30 + 15),
  };

  String signNow(String body) => signOf(
    eph.position(eph.Body.values.byName(body), eph.julianDayUt(_utc)).longitude,
  );

  String meaningOf(String body) =>
      'Şimdi ${signNow(body)} burcunda. Astrolojide ${_meanings[body]} anlatır.';

  late final List<Sight> beneath = [
    for (final (name, id, _) in [('Güneş', 'sun', ''), ..._wanted])
      if (bodies[id] case final at? when at.altitude < -8)
        Sight(
          name,
          '${at.altitude < -45 ? 'Şu an ayağının altında, Dünya\'nın öbür yanında.' : 'Şu an ufkun altında, Dünya onu örtüyor.'} ${meaningOf(id)}',
          at,
          body: id,
        ),
  ];

  late final List<Sight> own = [
    if (bornSun case final longitude?)
      for (final sight in [
        Sight(
          ownSun,
          'Sen doğduğun gün Güneş, burçların yolunda tam bu noktadaydı. '
          'Her yıl doğum gününde buraya döner.',
          bornAt!,
        ),
        if (figures[signOf(longitude)] case final figure?)
          Sight(
            '${signOf(longitude)} yıldızları',
            'Burcun adını bu yıldızlardan alır. Burçlar mevsimle sayıldığı '
                'için ikisi gökyüzünde artık aynı yerde durmaz.',
            starPlaces[figure.first[figure.first.length ~/ 2]]!,
          ),
      ])
        if (sight.place.altitude < -8 ||
            sun.altitude < -11 && sight.place.altitude > 8)
          sight,
  ];

  List<Sight> get all => [...visible, ...own, ...beneath];

  late final Map<String, Place> starPlaces = {
    for (final MapEntry(:key, value: (ascension, declination, _))
        in stars.entries)
      key: starPlace(ascension, declination, _utc, city),
  };

  late final List<Place> faint = [
    for (final (ascension, declination, _) in faintStars)
      starPlace(ascension, declination, _utc, city),
  ];

  late final List<Sight> sights = [
    for (final (name, id, fact) in _wanted)
      if (stars.containsKey(id))
        Sight(name, fact, starPlaces[id]!)
      else
        Sight(name, fact, bodies[id]!, body: id),
  ].where((s) => s.place.altitude > 8 && apart(s.place, sun) > 20).toList();

  List<Sight> get visible => [
    for (final sight in sights)
      if (sun.altitude < -11 ||
          isDark && (sight.body != null || _bright.contains(sight.name)) ||
          sight.body == 'moon' && apart(sight.place, sun) > 45)
        sight,
  ];

  static const _bright = {'Sirius', 'Vega', 'Arkturus', 'Kapella'};
}

double apart(Place a, Place b) =>
    Hold.towards(a.azimuth, a.altitude).offFrom(b);

const figures = {
  'Büyük Ayı': [
    [
      'Alkaid',
      'Mizar',
      'Alioth',
      'Megrez',
      'Phecda',
      'Merak',
      'Dubhe',
      'Megrez',
    ],
  ],
  'Orion': [
    ['Betelgeuse', 'Bellatrix', 'Mintaka', 'Alnilam', 'Alnitak', 'Betelgeuse'],
    ['Mintaka', 'Rigel', 'Saiph', 'Alnitak'],
  ],
  'Kasiyopeya': [
    ['Caph', 'Schedar', 'Navi', 'Ruchbah', 'Segin'],
  ],
  'Koç': [
    ['41 Ari', 'Hamal', 'bet Ari', 'gam Ari'],
  ],
  'Boğa': [
    [
      'Elnath',
      'eps Tau',
      'del Tau',
      'gam Tau',
      'tet Tau',
      'Aldebaran',
      'zet Tau',
    ],
  ],
  'İkizler': [
    ['Castor', 'eps Gem', 'mu Gem'],
    ['Pollux', 'del Gem', 'zet Gem', 'Alhena'],
    ['Castor', 'Pollux'],
  ],
  'Yengeç': [
    ['iot Cnc', 'gam Cnc', 'del Cnc', 'alf Cnc'],
    ['del Cnc', 'bet Cnc'],
  ],
  'Aslan': [
    [
      'eps Leo',
      'mu Leo',
      'zet Leo',
      'Algieba',
      'eta Leo',
      'Regulus',
      'tet Leo',
      'Denebola',
      'del Leo',
      'Algieba',
    ],
    ['del Leo', 'tet Leo'],
  ],
  'Başak': [
    ['bet Vir', 'eta Vir', 'gam Vir', 'Spica'],
    ['gam Vir', 'del Vir', 'Vindemiatrix'],
    ['del Vir', 'zet Vir', 'Spica'],
  ],
  'Terazi': [
    ['sig Lib', 'Zubenelgenubi', 'bet Lib', 'gam Lib'],
    ['Zubenelgenubi', 'gam Lib'],
  ],
  'Akrep': [
    ['bet Sco', 'del Sco', 'pi Sco'],
    [
      'del Sco',
      'sig Sco',
      'Antares',
      'tau Sco',
      'eps Sco',
      'mu Sco',
      'zet Sco',
      'eta Sco',
      'tet Sco',
      'iot Sco',
      'kap Sco',
      'Shaula',
    ],
  ],
  'Yay': [
    ['gam Sgr', 'del Sgr', 'Kaus Australis', 'gam Sgr'],
    ['del Sgr', 'lam Sgr', 'phi Sgr', 'Nunki', 'tau Sgr', 'zet Sgr', 'phi Sgr'],
    ['Kaus Australis', 'zet Sgr'],
  ],
  'Oğlak': [
    [
      'alf Cap',
      'bet Cap',
      'psi Cap',
      'ome Cap',
      'zet Cap',
      'del Cap',
      'gam Cap',
      'tet Cap',
      'alf Cap',
    ],
  ],
  'Kova': [
    [
      'bet Aqr',
      'Sadalmelik',
      'gam Aqr',
      'zet Aqr',
      'eta Aqr',
      'lam Aqr',
      'del Aqr',
    ],
  ],
  'Balık': [
    ['gam Psc', 'kap Psc', 'lam Psc', 'iot Psc', 'tet Psc', 'gam Psc'],
    [
      'iot Psc',
      'ome Psc',
      'del Psc',
      'eps Psc',
      'alf Psc',
      'omi Psc',
      'eta Psc',
    ],
  ],
  'Kuğu': [
    ['Deneb', 'Sadr', 'Albereo'],
    ['eps Cyg', 'Sadr', 'del Cyg'],
  ],
  'Küçük Ayı': [
    [
      'Polaris',
      'del UMi',
      'eps UMi',
      'zet UMi',
      'Kochab',
      'gam UMi',
      'eta UMi',
      'zet UMi',
    ],
  ],
  'Kanatlı At': [
    ['Scheat', 'Markab', 'Algenib', 'Alpheratz', 'Scheat'],
  ],
  'Andromeda': [
    ['Alpheratz', 'Mirach', 'Almach'],
  ],
};

final compassProvider = Provider<Stream<List<double>>>(
  (_) => const EventChannel('astro/compass').receiveBroadcastStream().map(
    (event) => [for (final n in event as List) (n as num).toDouble()],
  ),
);
