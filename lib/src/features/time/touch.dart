import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;

import '../chart/natal_chart.dart';
import '../two/two.dart';

enum Planet {
  sun(eph.Body.sun, 365.2422),
  moon(eph.Body.moon, 27.32158),
  mercury(eph.Body.mercury, 365.2422),
  venus(eph.Body.venus, 365.2422),
  mars(eph.Body.mars, 686.98),
  jupiter(eph.Body.jupiter, 4332.59),
  saturn(eph.Body.saturn, 10759.22),
  uranus(eph.Body.uranus, 30688.5),
  neptune(eph.Body.neptune, 60182),
  pluto(eph.Body.pluto, 90560),
  rising(null, 1);

  const Planet(this.body, this.round);

  final eph.Body? body;

  final double round;

  bool get isSlow => index >= jupiter.index && this != rising;
}

const angles = [0, 60, 90, 120, 180];

double daysFor(Planet planet, double degrees) => degrees / 360 * planet.round;

double reachOf(Planet mover) => switch (mover) {
  Planet.moon => 8,
  _ when mover.isSlow => 1.5,
  _ => 1.2,
};

class Touch {
  const Touch(this.mover, this.point, this.angle);

  factory Touch.read(String key) {
    final parts = key.split('/');
    final names = Planet.values.asNameMap();
    if (parts case [final mover, final point, final angle]) {
      final (a, b, c) = (names[mover], names[point], int.tryParse(angle));
      if (a?.body != null && b != null && angles.contains(c)) {
        return Touch(a!, b, c!);
      }
    }
    throw FormatException(key);
  }

  final Planet mover, point;
  final int angle;

  String get key => '${mover.name}/${point.name}/$angle';

  bool get isReturn => mover == point && angle == 0;

  @override
  bool operator ==(Object other) => other is Touch && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

typedef Felt = ({Touch touch, double miss});

class LifeSky {
  LifeSky(this.birth);

  final BirthData birth;

  bool get isTimed => birth.minutes != null;

  static double placeOf(Planet planet, DateTime at) =>
      eph.position(planet.body!, eph.julianDayUt(at.toUtc())).longitude;

  late final Map<Planet, double> points = {
    for (final planet in Planet.values)
      if (planet == Planet.rising) ...{
        if (isTimed)
          planet: houseCusps(
            birth.utc,
            birth.city.latitude,
            birth.city.longitude,
          ).first,
      } else if (isTimed || planet != Planet.moon && !planet.isSlow)
        planet: placeOf(planet, birth.utc),
  };

  Iterable<Planet> get movers => Planet.values.where(
    (planet) => planet != Planet.rising && (isTimed || !planet.isSlow),
  );

  late final String? sign = Signs(birth).sun;

  double missOf(Touch touch, DateTime at) =>
      _miss(placeOf(touch.mover, at), points[touch.point]!, touch.angle);

  (DateTime, DateTime) get span => (
    DateTime(birth.date.year, birth.date.month, birth.date.day),
    DateTime(birth.date.year + 100, birth.date.month, birth.date.day),
  );

  Touch? crossedOnTheWay(Planet mover, DateTime from, DateTime to) {
    final (before, after) = (placeOf(mover, from), placeOf(mover, to));
    for (final MapEntry(key: point, value: home) in points.entries) {
      for (final angle in angles) {
        if (crossed(_miss(before, home, angle), _miss(after, home, angle))) {
          return Touch(mover, point, angle);
        }
      }
    }
    return null;
  }

  Felt? nearest(Planet mover, DateTime day) =>
      touchesOn(day).where((felt) => felt.touch.mover == mover).firstOrNull;

  DateTime? nextFrom(Planet mover, DateTime day, {bool back = false}) {
    final (first, last) = span;
    final step = stepOf(mover);
    var at = back
        ? DateTime(day.year, day.month, day.day)
        : DateTime(day.year, day.month, day.day + 1);
    while (back ? at.isAfter(first) : at.isBefore(last)) {
      final next = back ? at.subtract(step) : at.add(step);
      final (from, to) = back ? (next, at) : (at, next);
      if (crossedOnTheWay(mover, from, to) != null) {
        final days = [
          for (final point in points.keys)
            for (final angle in angles)
              ...datesOf(Touch(mover, point, angle), from, to),
        ]..sort();
        final found = back ? days.lastOrNull : days.firstOrNull;
        if (found != null) {
          return found.isBefore(first) || found.isAfter(last) ? null : found;
        }
      }
      at = next;
    }
    return null;
  }

  List<DateTime> datesAround(Touch touch, DateTime day) {
    final (first, last) = span;
    final reach = touch.mover.isSlow
        ? null
        : Duration(days: touch.mover == Planet.moon ? 170 : 12 * 365);
    DateTime within(DateTime at) => at.isBefore(first)
        ? first
        : at.isAfter(last)
        ? last
        : at;
    final all = datesOf(
      touch,
      reach == null ? first : within(day.subtract(reach)),
      reach == null ? last : within(day.add(reach)),
    );
    if (touch.isReturn) {
      all.removeWhere((at) => at.difference(first).inDays < 2);
    }
    if (reach == null) return all;
    final split = all.indexWhere((at) => !at.isBefore(day));
    final middle = split < 0 ? all.length : split;
    return all.sublist(
      middle < 5 ? 0 : middle - 5,
      middle + 6 > all.length ? all.length : middle + 6,
    );
  }

  static Duration stepOf(Planet mover) => Duration(
    hours: mover == Planet.moon
        ? 24
        : mover.isSlow
        ? 96
        : 48,
  );

  bool crosses(Touch touch, DateTime from, DateTime to) =>
      crossed(missOf(touch, from), missOf(touch, to));

  static bool crossed(double before, double after) =>
      (before <= 0) != (after <= 0) && (before - after).abs() < 90;

  static double _miss(double mover, double point, int angle) {
    final ahead = _short(mover - point);
    return ahead < 0 && angle != 0 && angle != 180
        ? -(ahead + angle)
        : _short(ahead - angle);
  }

  static double _short(double degrees) => (degrees + 180) % 360 - 180;

  List<Felt> touchesOn(DateTime day) {
    final noon = DateTime(day.year, day.month, day.day, 12);
    return [
      for (final mover in movers)
        if (placeOf(mover, noon) case final place)
          for (final MapEntry(key: point, value: home) in points.entries)
            for (final angle in angles)
              if (_miss(place, home, angle) case final miss
                  when miss.abs() <= reachOf(mover))
                (touch: Touch(mover, point, angle), miss: miss),
    ]..sort((a, b) => a.miss.abs().compareTo(b.miss.abs()));
  }

  List<DateTime> datesOf(Touch touch, DateTime from, DateTime to) {
    final home = points[touch.point];
    if (home == null) return const [];
    final step = stepOf(touch.mover);
    final sides = {touch.angle, (360 - touch.angle) % 360};
    double ahead(DateTime at) => placeOf(touch.mover, at) - home;
    final found = <DateTime>[];
    var (before, was) = (from, ahead(from));
    while (before.isBefore(to)) {
      final after = before.add(step);
      final now = ahead(after);
      for (final side in sides) {
        if (!crossed(_short(was - side), _short(now - side))) continue;
        var (low, high) = (before, after);
        while (high.difference(low).inSeconds > 1) {
          final middle = low.add(high.difference(low) ~/ 2);
          (_short(ahead(middle) - side) <= 0) == (_short(was - side) <= 0)
              ? low = middle
              : high = middle;
        }
        if (high.isAfter(to)) continue;
        final local = high.toLocal();
        found.add(DateTime(local.year, local.month, local.day));
      }
      (before, was) = (after, now);
    }
    return found..sort();
  }
}
