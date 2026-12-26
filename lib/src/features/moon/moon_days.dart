import 'dart:math';

import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;

import '../chart/natal_chart.dart';
import '../daily/occasion.dart';
import '../time/touch.dart';

enum Phase {
  fresh('Yeni ay'),
  growing('İlk dördün'),
  full('Dolunay'),
  shrinking('Son dördün');

  const Phase(this.title);

  final String title;

  bool get isBig => this == fresh || this == full;
}

enum Eclipse { sun, moon, faint }

typedef Turn = ({Phase phase, DateTime at, String sign, Eclipse? eclipse});

typedef Pause = ({DateTime from, DateTime to});

double _elongation(DateTime at) =>
    (moonLongitude(at.toUtc()) - sunLongitude(at.toUtc())) % 360;

double litAt(DateTime at) => (1 - cos(_elongation(at) * pi / 180)) / 2;

bool growsAt(DateTime at) => _elongation(at) < 180;

double moonAt(DateTime at) => moonLongitude(at.toUtc());

String moonSignAt(DateTime at) => signOf(moonAt(at));

DateTime _between(DateTime low, DateTime high, bool Function(DateTime) isPast) {
  while (high.difference(low).inSeconds > 20) {
    final middle = low.add(high.difference(low) ~/ 2);
    isPast(middle) ? high = middle : low = middle;
  }
  return high.toLocal();
}

List<Turn> turnsBetween(DateTime from, DateTime to) {
  const step = Duration(days: 1);
  final found = <Turn>[];
  for (var at = from; at.isBefore(to); at = at.add(step)) {
    final quarter = _elongation(at) ~/ 90;
    if (_elongation(at.add(step)) ~/ 90 == quarter) continue;
    final moment = _between(
      at,
      at.add(step),
      (t) => _elongation(t) ~/ 90 != quarter,
    );
    if (!moment.isBefore(to)) continue;
    final phase = Phase.values[(quarter + 1) % 4];
    found.add((
      phase: phase,
      at: moment,
      sign: moonSignAt(moment),
      eclipse: _eclipse(phase, moment),
    ));
  }
  return found;
}

Eclipse? _eclipse(Phase phase, DateTime at) {
  if (!phase.isBig) return null;
  final utc = at.toUtc();
  const near = Duration(days: 1);
  final (from, to) = (utc.subtract(near), utc.add(near));
  if (phase == Phase.fresh) {
    return eph.solarEclipsesBetween(from, to).isEmpty ? null : Eclipse.sun;
  }
  return switch (eph.lunarEclipsesBetween(from, to).firstOrNull?.kind) {
    null => null,
    eph.EclipseCategory.penumbral => Eclipse.faint,
    _ => Eclipse.moon,
  };
}

DateTime nextSignFrom(DateTime at) {
  final sign = moonSignAt(at);
  var high = at;
  while (moonSignAt(high) == sign) {
    high = high.add(const Duration(hours: 6));
  }
  return _between(
    high.subtract(const Duration(hours: 6)),
    high,
    (t) => moonSignAt(t) != sign,
  );
}

final _others = [
  for (final planet in Planet.values)
    if (planet.body != null && planet != Planet.moon) planet,
];

const _sides = [0, 60, 90, 120, 180, 240, 270, 300];

double _miss(double moon, double place, int side) =>
    (moon - place - side + 180) % 360 - 180;

List<double> _misses(DateTime at) {
  final moon = LifeSky.placeOf(Planet.moon, at);
  return [
    for (final planet in _others)
      if (LifeSky.placeOf(planet, at) case final place)
        for (final side in _sides) _miss(moon, place, side),
  ];
}

DateTime _exact(DateTime from, DateTime to, Planet planet, int side) =>
    _between(
      from,
      to,
      (t) =>
          _miss(
            LifeSky.placeOf(Planet.moon, t),
            LifeSky.placeOf(planet, t),
            side,
          ) >
          0,
    );

Pause pauseBefore(DateTime ingress) {
  var late = ingress.subtract(const Duration(minutes: 1));
  final sign = moonSignAt(late);
  var after = _misses(late);
  while (true) {
    final early = late.subtract(const Duration(hours: 2));
    final before = _misses(early);
    DateTime? last;
    for (var i = 0; i < before.length; i++) {
      if (!LifeSky.crossed(before[i], after[i])) continue;
      final exact = _exact(
        early,
        late,
        _others[i ~/ _sides.length],
        _sides[i % _sides.length],
      );
      if (last == null || exact.isAfter(last)) last = exact;
    }
    if (last != null && moonSignAt(last) == sign) {
      return (from: last, to: ingress);
    }
    if (moonSignAt(early) != sign) {
      return (
        from: _between(early, late, (t) => moonSignAt(t) == sign),
        to: ingress,
      );
    }
    (late, after) = (early, before);
  }
}

class MoonDay {
  MoonDay(DateTime day) : day = DateTime(day.year, day.month, day.day);

  final DateTime day;

  DateTime get noon => DateTime(day.year, day.month, day.day, 12);
  DateTime get _end => DateTime(day.year, day.month, day.day + 1);

  late final String sign = moonSignAt(day);

  late final ({DateTime at, String sign})? move = _move();

  ({DateTime at, String sign})? _move() {
    if (moonSignAt(_end) == sign) return null;
    final at = nextSignFrom(day);
    return (at: at, sign: moonSignAt(at.add(const Duration(minutes: 1))));
  }

  DateTime get moment => turn?.at ?? noon;

  String get shownSign => moonSignAt(moment);

  late final Turn? fullTonight = isFullMoon(noon)
      ? turnsBetween(
          noon,
          DateTime(day.year, day.month, day.day + 1, 12),
        ).where((turn) => turn.phase == Phase.full).firstOrNull
      : null;

  late final Turn? turn = turnsBetween(day, _end).firstOrNull;

  late final Pause? pause = _pause();

  Pause? _pause() {
    final pause = pauseBefore(nextSignFrom(day));
    return pause.from.isBefore(_end) && pause.to.isAfter(day) ? pause : null;
  }
}
