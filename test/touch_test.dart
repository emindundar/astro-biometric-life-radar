import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/time/touch_texts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  final sky = LifeSky(
    BirthData(date: DateTime(1990, 1, 15), minutes: 750, city: istanbul),
  );
  final untimed = LifeSky(
    BirthData(date: DateTime(1990, 1, 15), city: istanbul),
  );

  test('the Sun comes back to its place on every birthday', () {
    const back = Touch(Planet.sun, Planet.sun, 0);
    final days = sky.datesOf(back, DateTime(1991), DateTime(2031));
    expect(days, hasLength(40));
    for (final (i, day) in days.indexed) {
      expect(day.year, 1991 + i);
      expect(
        day.difference(DateTime(day.year, 1, 15)).inDays.abs() <= 1,
        isTrue,
      );
    }
  });

  test('Saturn returns when the sky says, forward, back and forward', () {
    const back = Touch(Planet.saturn, Planet.saturn, 0);
    final days = sky.datesOf(back, DateTime(1995), DateTime(2060));
    final first = days.where((d) => d.year < 2030).toList();
    expect(first, isNotEmpty);
    expect(first.every((d) => d.year == 2019), isTrue, reason: '$first');
    expect(first.length.isOdd, isTrue);
    expect(
      days.where((d) => d.year > 2040).first.year,
      inInclusiveRange(2048, 2050),
    );
  });

  test('a found day is the day the touch is tightest', () {
    for (final planet in [
      Planet.venus,
      Planet.mars,
      Planet.jupiter,
      Planet.pluto,
    ]) {
      final touch = Touch(planet, Planet.sun, planet == Planet.pluto ? 60 : 90);
      final days = sky.datesOf(touch, DateTime(1990), DateTime(2030));
      expect(days, isNotEmpty, reason: planet.name);
      for (final day in days.take(10)) {
        double miss(int shift) => sky
            .missOf(touch, DateTime(day.year, day.month, day.day + shift, 12))
            .abs();
        expect(miss(0), lessThan(1.4), reason: '$planet $day');
        expect(miss(0) <= miss(-2) || miss(0) <= miss(2), isTrue);
      }
    }
  });

  test('every touch of a day is one that the search finds near that day', () {
    for (final day in [
      DateTime(2001, 5, 3),
      DateTime(2019, 3, 20),
      DateTime(2027, 8, 2),
    ]) {
      final touches = sky.touchesOn(day);
      expect(touches, isNotEmpty);
      for (final (:touch, :miss) in touches) {
        expect(miss.abs(), lessThanOrEqualTo(reachOf(touch.mover)));
        expect(
          miss,
          closeTo(
            sky.missOf(touch, DateTime(day.year, day.month, day.day, 12)),
            1e-9,
          ),
        );
      }
      final misses = [for (final t in touches) t.miss.abs()];
      expect(misses, [...misses]..sort());
    }
  });

  test('without the hour nothing is said that needs it', () {
    final touches = [
      for (var i = 0; i < 400; i += 7)
        ...untimed.touchesOn(DateTime(2026, 1, 1 + i)),
    ];
    expect(touches, isNotEmpty);
    expect(touches.every((t) => !t.touch.mover.isSlow), isTrue);
    expect(
      touches.every(
        (t) => t.touch.point != Planet.moon && t.touch.point != Planet.rising,
      ),
      isTrue,
    );
  });

  test('the arrows never stick and always stop on an exact day', () {
    for (final mover in sky.movers) {
      var day = DateTime(1995, 6);
      for (var i = 0; i < (mover.isSlow ? 25 : 80); i++) {
        final next = sky.nextFrom(mover, day);
        if (next == null) break;
        expect(next.isAfter(day), isTrue, reason: '$mover $day');
        expect(
          sky.crossedOnTheWay(
            mover,
            next,
            DateTime(next.year, next.month, next.day + 1),
          ),
          isNotNull,
          reason: '$mover $next',
        );
        expect(
          sky.touchesOn(next).any((felt) => felt.touch.mover == mover),
          isTrue,
          reason: '$mover $next',
        );
        final back = sky.nextFrom(mover, next, back: true);
        expect(back!.isBefore(next), isTrue, reason: '$mover $next');
        day = next;
      }
    }
  });

  test('birth itself is not counted as a return', () {
    const back = Touch(Planet.saturn, Planet.saturn, 0);
    final past = sky
        .datesAround(back, DateTime(2026, 12, 26))
        .where((day) => day.year < 2027);
    expect(past.map((day) => day.year), everyElement(2019));
    expect(past, hasLength(3));
  });

  test('on the edge of two signs without the hour no sign is claimed', () {
    LifeSky born(int? minutes) => LifeSky(
      BirthData(date: DateTime(1990, 3, 20), minutes: minutes, city: istanbul),
    );
    expect(born(null).sign, isNull);
    expect(born(60).sign, 'Balık');
  });

  test('turning a planet once turns its own round of time', () {
    expect(daysFor(Planet.moon, 360), closeTo(27.3, 0.1));
    expect(daysFor(Planet.sun, 360), closeTo(365.2, 0.1));
    expect(daysFor(Planet.jupiter, 360) / 365.25, closeTo(11.86, 0.05));
  });

  test('the same touch is the same however it was made', () {
    expect(
      Touch.read(const Touch(Planet.mars, Planet.rising, 120).key),
      const Touch(Planet.mars, Planet.rising, 120),
    );
    expect(() => Touch.read('mars/rising/17'), throwsFormatException);
    expect(() => Touch.read('rising/sun/0'), throwsFormatException);
  });

  test('a whole life is searched before a finger is lifted', () {
    final watch = Stopwatch()..start();
    for (final planet in Planet.values.where((p) => p != Planet.rising)) {
      sky.datesOf(Touch(planet, Planet.sun, 0), DateTime(1990), DateTime(2080));
    }
    expect(watch.elapsed, lessThan(const Duration(seconds: 6)));
  });

  test('every touch has words, and none of them promises or scares', () {
    for (final mover in Planet.values.where((p) => p != Planet.rising)) {
      for (final point in Planet.values) {
        for (final angle in angles) {
          final touch = Touch(mover, point, angle);
          for (final words in [touchTitle(touch), touchText(touch)]) {
            expect(isBanned(words), isFalse, reason: words);
            expect(words, isNot(contains(RegExp('acak|ecek'))), reason: words);
          }
          expect(touchText(touch).length, lessThan(230));
        }
      }
    }
  });
}
