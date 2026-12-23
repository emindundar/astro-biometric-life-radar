import 'dart:math';

import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chart/cities.dart';
import 'sky_now.dart';
import 'window_painter.dart' show compassNames;

enum SkyEventKind { moonEclipse, sunEclipse, meteors, meeting }

class SkyEvent {
  const SkyEvent(
    this.kind,
    this.at,
    this.offset,
    this.title,
    this.words, {
    this.amount = 1,
  });

  final SkyEventKind kind;

  final DateTime at;
  final Duration offset;
  final String title;
  final String words;

  final double amount;

  DateTime get local => at.add(offset);

  bool get _isNight => local.hour < 6;

  bool isAhead(DateTime now) => at
      .add(Duration(hours: kind == SkyEventKind.meeting ? 0 : 2))
      .isAfter(now);

  bool isOn(DateTime now) {
    final past = now.difference(at);
    return switch (kind) {
      SkyEventKind.meteors =>
        past >= const Duration(hours: -6) && past.inHours < 2,
      _ => past.abs() < const Duration(hours: 2),
    };
  }

  String get date {
    final last = '${local.day} ${_months[local.month - 1]}';
    if (!_isNight) return '$last, ${clockOf(local)}';
    final eve = DateTime.utc(local.year, local.month, local.day - 1);
    final nights = eve.month == local.month
        ? '${eve.day}-$last gecesi'
        : '${eve.day} ${_months[eve.month - 1]} - $last gecesi';
    return kind == SkyEventKind.meteors ? nights : '$nights, ${clockOf(local)}';
  }

  String when(DateTime now) {
    final here = now.toUtc().add(offset);
    var days = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(here.year, here.month, here.day)).inDays;
    if (_isNight && days > 0 && here.hour >= 5) days--;
    final isMorning = !_isNight && local.hour < 11;
    if (days <= 0) {
      return _isNight || local.hour >= 21
          ? 'Bu gece'
          : local.hour >= 17
          ? 'Bu akşam'
          : isMorning
          ? 'Bu sabah'
          : 'Bugün';
    }
    if (days == 1) return isMorning ? 'Yarın sabah' : 'Yarın';
    return '$days gün sonra';
  }

  String news(DateTime now) => switch (kind) {
    SkyEventKind.sunEclipse =>
      '${when(now)} $title var. Güneş\'e gözlüksüz bakma.',
    SkyEventKind.meeting => '${when(now)} $title. Kartın da hazır.',
    _ => '${when(now)} $title var. Kartın da hazır.',
  };
}

String clockOf(DateTime at) =>
    '${at.hour.toString().padLeft(2, '0')}.${at.minute.toString().padLeft(2, '0')}';

const _months = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

typedef Span = ({DateTime day, City city, int days});

final skyEventsProvider = Provider.autoDispose.family<List<SkyEvent>, Span>(
  (_, span) => skyEvents(span.day, span.city, days: span.days),
);

List<SkyEvent> skyEvents(DateTime from, City city, {int days = 365}) {
  final start = from.toUtc();
  final end = start.add(Duration(days: days));
  return [
    ..._moonEclipses(start, end, city),
    ..._sunEclipses(start, end, city),
    ..._meteors(start, end, city),
    ..._meetings(start, days, city),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

const _minute = Duration(minutes: 1);
const _rad = pi / 180;
const _au = 149597870.7;

typedef Look = ({double altitude, double azimuth, double km});

Look lookAt(eph.Body body, DateTime utc, City city) {
  final jd = eph.julianDayUt(utc);
  final at = eph.position(body, jd);
  final tilt = eph.trueObliquity(jd) * _rad;
  final (lon, lat) = (at.longitude * _rad, at.latitude * _rad);
  final x = cos(lat) * cos(lon);
  final y = cos(lat) * sin(lon) * cos(tilt) - sin(lat) * sin(tilt);
  final z = cos(lat) * sin(lon) * sin(tilt) + sin(lat) * cos(tilt);

  const flat = 1 / 298.257;
  final phi = city.latitude * _rad;
  final turn = (eph.gastHours(jd) * 15 + city.longitude) * _rad;
  final bulge =
      6378.137 / sqrt(1 - (2 * flat - flat * flat) * pow(sin(phi), 2));
  final km = at.distance * _au;
  final dx = x * km - bulge * cos(phi) * cos(turn);
  final dy = y * km - bulge * cos(phi) * sin(turn);
  final dz = z * km - bulge * (1 - flat) * (1 - flat) * sin(phi);

  final outward = dx * cos(turn) + dy * sin(turn);
  final east = -dx * sin(turn) + dy * cos(turn);
  final north = dz * cos(phi) - outward * sin(phi);
  final up = dz * sin(phi) + outward * cos(phi);
  final far = sqrt(dx * dx + dy * dy + dz * dz);
  return (
    altitude: asin(up / far) / _rad,
    azimuth: atan2(east, north) / _rad % 360,
    km: far,
  );
}

double apart(Look a, Look b) {
  final (p, q) = (a.altitude * _rad, b.altitude * _rad);
  final turn = (a.azimuth - b.azimuth) * _rad;
  final chord =
      pow(sin((p - q) / 2), 2) + cos(p) * cos(q) * pow(sin(turn / 2), 2);
  return 2 * asin(sqrt(chord.clamp(0, 1))) / _rad;
}

Iterable<SkyEvent> _moonEclipses(
  DateTime start,
  DateTime end,
  City city,
) sync* {
  for (final eclipse in eph.lunarEclipsesBetween(start, end)) {
    if (eclipse.kind == eph.EclipseCategory.penumbral) continue;
    final half = eclipse.info.sdPartial.round();
    final seen = [
      for (var m = -half; m <= half; m += 5)
        if (lookAt(
              eph.Body.moon,
              eclipse.peakUtc.add(_minute * m),
              city,
            ).altitude >
            2)
          m,
    ];
    if (seen.isEmpty) continue;
    final best = seen.reduce((a, b) => a.abs() <= b.abs() ? a : b);
    final whole =
        eclipse.kind == eph.EclipseCategory.total &&
        best.abs() <= eclipse.info.sdTotal;
    final at = eclipse.peakUtc.add(_minute * best);
    yield SkyEvent(
      SkyEventKind.moonEclipse,
      at,
      SkyNow.offsetOf(city, at),
      whole ? 'Tam Ay tutulması' : 'Parçalı Ay tutulması',
      whole
          ? 'Ay, Dünya\'nın gölgesine girer ve bakır rengine döner. Çıplak gözle izlenir.'
          : 'Dünya\'nın gölgesi Ay\'ın bir kısmını örter. Çıplak gözle izlenir.',
      amount: whole ? 1 : 0.5,
    );
  }
}

Iterable<SkyEvent> _sunEclipses(DateTime start, DateTime end, City city) sync* {
  for (final eclipse in eph.solarEclipsesBetween(start, end)) {
    var most = 0.0;
    var whole = false;
    var best = eclipse.peakUtc;
    for (var m = -210; m <= 210; m++) {
      final at = eclipse.peakUtc.add(_minute * m);
      final sun = lookAt(eph.Body.sun, at, city);
      if (sun.altitude < 1) continue;
      final moon = lookAt(eph.Body.moon, at, city);
      final sunSize = asin(695700 / sun.km) / _rad;
      final moonSize = asin(1737.4 / moon.km) / _rad;
      final gap = apart(sun, moon);
      final covered = (sunSize + moonSize - gap) / (2 * sunSize);
      if (covered <= most) continue;
      most = covered;
      best = at;
      whole = gap < moonSize - sunSize;
    }
    if (most < 0.03) continue;
    const care = 'Güneş\'e yalnızca özel tutulma gözlüğüyle bakılır.';
    yield SkyEvent(
      SkyEventKind.sunEclipse,
      best,
      SkyNow.offsetOf(city, best),
      whole ? 'Tam Güneş tutulması' : 'Güneş tutulması',
      whole
          ? 'Ay, Güneş\'i bütünüyle örter ve gündüz kararır. $care'
          : '${city.name} gökyüzünde Ay, Güneş\'in çapının %${(most * 100).round().clamp(1, 99)} kadarını örter. $care',
      amount: most.clamp(0, 1).toDouble(),
    );
  }
}

const _showers = [
  ('Quadrantid', 283.15, 49),
  ('Lirid', 32.32, 34),
  ('Eta Akuarid', 45.5, -1),
  ('Perseid', 140.0, 58),
  ('Orionid', 208.0, 16),
  ('Leonid', 235.27, 22),
  ('Geminid', 262.2, 33),
];

Iterable<SkyEvent> _meteors(DateTime start, DateTime end, City city) sync* {
  final from = start.subtract(const Duration(days: 1));
  for (final (name, longitude, declination) in _showers) {
    if (90 - (city.latitude - declination).abs() < 25) continue;
    var peak = from;
    var step = (longitude - _sun(peak)) % 360;
    for (var i = 0; i < 6; i++) {
      peak = peak.add(_minute * (step / 0.98565 * 1440).round());
      step = (longitude - _sun(peak) + 180) % 360 - 180;
    }
    final offset = SkyNow.offsetOf(city, peak);
    final local = peak.add(offset);
    final day = local.hour < 14 ? local.day : local.day + 1;
    final at = DateTime.utc(local.year, local.month, day, 3).subtract(offset);
    if (at.isBefore(start) || !at.isBefore(end)) continue;
    final moon = lookAt(eph.Body.moon, at, city).altitude;
    final bright = moon > 0 && SkyNow(at, city, offset: offset).moonLit > 0.4;
    yield SkyEvent(
      SkyEventKind.meteors,
      at,
      offset,
      '$name gök taşı yağmuru',
      bright
          ? 'Ay ışığı sönükleri gizler, parlak olanlar yine görünür. Sabaha karşı Ay\'ı arkana al.'
          : 'Gökyüzü karanlık, en iyi vakti sabaha karşı. Şehir ışığından uzakta yukarı bak ve acele etme.',
    );
  }
}

double _sun(DateTime utc) {
  final jd = eph.julianDayUt(utc);
  final yearsSince2000 = (jd - 2451545) / 365.25;
  return eph.position(eph.Body.sun, jd).longitude - yearsSince2000 * 0.01397;
}

const _pairs = [
  (eph.Body.moon, eph.Body.venus, 5.0),
  (eph.Body.moon, eph.Body.jupiter, 5.0),
  (eph.Body.venus, eph.Body.jupiter, 2.0),
  (eph.Body.venus, eph.Body.mars, 2.0),
  (eph.Body.venus, eph.Body.saturn, 2.0),
  (eph.Body.mars, eph.Body.jupiter, 2.0),
  (eph.Body.mars, eph.Body.saturn, 2.0),
  (eph.Body.jupiter, eph.Body.saturn, 2.0),
];

const _names = {
  eph.Body.moon: 'Ay',
  eph.Body.venus: 'Venüs',
  eph.Body.mars: 'Mars',
  eph.Body.jupiter: 'Jüpiter',
  eph.Body.saturn: 'Satürn',
};

typedef _Meeting = ({double gap, double score, DateTime at, double azimuth});

Iterable<SkyEvent> _meetings(DateTime start, int days, City city) sync* {
  final nearest = <(eph.Body, eph.Body), (int, _Meeting)>{};
  SkyEvent event((eph.Body, eph.Body) pair, _Meeting found) {
    final (one, other) = (_names[pair.$1]!, _names[pair.$2]!);
    final offset = SkyNow.offsetOf(city, found.at);
    final side = compassNames[(found.azimuth / 45).round() % 8].toLowerCase();
    return SkyEvent(
      SkyEventKind.meeting,
      found.at,
      offset,
      '$one ile $other yan yana',
      '${pair.$1 == eph.Body.moon ? 'Ay\'ın yakınındaki parlak ışık $other' : 'İki ışık birbirine sokulur'}. '
          'Saat ${clockOf(found.at.add(offset))} sularında $side yönüne bak.',
      amount: found.gap,
    );
  }

  for (var day = 0; day <= days; day++) {
    final middle = start.add(Duration(days: day));
    final jd = eph.julianDayUt(middle);
    final at = {
      for (final body in _names.keys) body: eph.position(body, jd).longitude,
    };
    for (final (a, b, limit) in _pairs) {
      final pair = (a, b);
      final off = ((at[a]! - at[b]! + 180) % 360 - 180).abs();
      final found = off < (a == eph.Body.moon ? 14 : 5)
          ? _closest(pair, limit, middle, start, city)
          : null;
      final known = nearest[pair];
      if (found != null && (known == null || found.score < known.$2.score)) {
        nearest[pair] = (day, found);
      } else if (known != null && day - known.$1 > 6) {
        yield event(pair, known.$2);
        nearest.remove(pair);
      }
    }
  }
  for (final MapEntry(:key, :value) in nearest.entries) {
    yield event(key, value.$2);
  }
}

_Meeting? _closest(
  (eph.Body, eph.Body) pair,
  double limit,
  DateTime middle,
  DateTime start,
  City city,
) {
  _Meeting? best;
  final offset = SkyNow.offsetOf(city, middle);
  for (var m = -720; m < 720; m += 20) {
    final at = middle.add(_minute * m);
    if (at.isBefore(start)) continue;
    if (lookAt(eph.Body.sun, at, city).altitude > -6) continue;
    final (one, other) = (lookAt(pair.$1, at, city), lookAt(pair.$2, at, city));
    if (min(one.altitude, other.altitude) < 8) continue;
    final gap = apart(one, other);
    if (gap >= limit) continue;
    final score = gap + (at.add(offset).hour >= 16 ? 0 : limit / 4);
    if (best == null || score < best.score) {
      best = (gap: gap, score: score, at: at, azimuth: other.azimuth);
    }
  }
  return best;
}
