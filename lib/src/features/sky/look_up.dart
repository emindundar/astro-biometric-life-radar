import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chart/cities.dart';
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

/// How the phone is held: true east, true north and up, each seen from the
/// phone (x to the right of the screen, y to its top, z out of it).
class Hold {
  const Hold(this.east, this.north, this.up);

  /// From what the phone feels: the way up and the pull of the magnet, which
  /// also points into the ground. [error] is how far east of true north the
  /// compass points. Null where the two are in one line, or one is missing.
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

  /// Held upright, its back towards this point of the sky.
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

  /// The point of the sky as the phone sees it; ahead of its back z is -1.
  Vec see(double azimuth, double altitude) {
    final (ca, sa) = (cos(azimuth * _rad), sin(azimuth * _rad));
    final (ch, sh) = (cos(altitude * _rad), sin(altitude * _rad));
    return _mix(_mix(east, sa * ch, north, ca * ch), 1, up, sh);
  }

  /// Where the back of the phone points.
  double get azimuth => atan2(-east.z, -north.z) / _rad % 360;
  double get altitude => asin((-up.z).clamp(-1, 1)) / _rad;

  /// Degrees between the back of the phone and a point of the sky.
  double offFrom(Place at) =>
      acos((-see(at.azimuth, at.altitude).z).clamp(-1, 1)) / _rad;
}

/// Something the phone can point at.
class Sight {
  const Sight(this.name, this.fact, this.place, {this.body});

  final String name;

  /// One thing that is always true about it.
  final String fact;
  final Place place;

  /// Its name in the ephemeris; null for stars.
  final String? body;
}

/// What is worth finding, the easiest first. Facts hold on any day.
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
  ('Kasiyopeya', 'Navi', 'Beş yıldızı göğe bir W çizer.'),
];

/// The sky over a city at one moment.
class Overhead {
  Overhead(DateTime now, this.city)
    : _utc = now.toUtc(),
      now = SkyNow(now, city);

  final DateTime _utc;
  final City city;

  /// For the face of the moon.
  final SkyNow now;

  /// How far east of true north a compass points here.
  double get compassError => compassErrors[city.name]!;

  late final Map<String, Place> bodies = {
    for (final body in const [
      'sun', 'moon', 'mercury', 'venus', 'mars', 'jupiter', 'saturn', //
    ])
      body: bodyPlace(body, _utc, city),
  };

  Place get sun => bodies['sun']!;

  /// Stars show themselves once the sun is well below the horizon.
  bool get isDark => sun.altitude < -6;

  late final Map<String, Place> starPlaces = {
    for (final MapEntry(:key, value: (ascension, declination, _))
        in stars.entries)
      key: starPlace(ascension, declination, _utc, city),
  };

  /// High enough to see over roofs, and far enough from the sun: nobody should
  /// search next to it, and nothing could be seen there.
  late final List<Sight> sights = [
    for (final (name, id, fact) in _wanted)
      if (stars.containsKey(id))
        Sight(name, fact, starPlaces[id]!)
      else
        Sight(name, fact, bodies[id]!, body: id),
  ].where((s) => s.place.altitude > 8 && apart(s.place, sun) > 20).toList();

  /// What the eye can find now. By day only the moon, and only when it is wide
  /// enough to see and far from the sun; at dusk the bright ones come first.
  List<Sight> get visible => [
    for (final sight in sights)
      if (sun.altitude < -11 ||
          isDark && (sight.body != null || _bright.contains(sight.name)) ||
          sight.body == 'moon' && apart(sight.place, sun) > 45)
        sight,
  ];

  static const _bright = {'Sirius', 'Vega', 'Arkturus', 'Kapella'};
}

/// Degrees between two points of the sky.
double apart(Place a, Place b) =>
    Hold.towards(a.azimuth, a.altitude).offFrom(b);

/// Lines between stars, as people have long drawn them.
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
};

/// What the phone feels, several times a second: up x, y, z, then the magnet
/// x, y, z in microtesla, then how far the magnet is to be trusted (0 not at
/// all, 1 a little, 2 well). An error means it has no compass.
///
/// One stream for all: a page that closes late must not silence the next one.
final compassProvider = Provider<Stream<List<double>>>(
  (_) => const EventChannel('astro/compass').receiveBroadcastStream().map(
    (event) => [for (final n in event as List) (n as num).toDouble()],
  ),
);
