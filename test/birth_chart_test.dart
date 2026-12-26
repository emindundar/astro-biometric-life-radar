import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/stars/birth_chart.dart';
import 'package:astro/src/features/stars/birth_chart_texts.dart';
import 'package:astro/src/features/stars/birth_chart_view.dart';
import 'package:astro/src/features/stars/birth_wheel.dart';
import 'package:astro/src/features/stars/know_screen.dart';
import 'package:astro/src/features/stars/three_card.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

BirthChart born(DateTime date, [int? minutes]) => BirthChart(
  BirthData(
    date: date,
    minutes: minutes,
    city: cities.firstWhere((c) => c.name == 'İstanbul'),
  ),
);

void main() {
  final timed = born(DateTime(1995, 6, 10), 600);
  final untimed = born(DateTime(1995, 6, 10));

  test('every body has a sign, and all but the rising a house', () {
    expect(timed.seats.keys, Planet.values);
    expect(timed.seats[Planet.sun]!.sign, 'İkizler');
    expect(timed.seats[Planet.rising]!.house, isNull);
    for (final MapEntry(key: planet, value: seat) in timed.seats.entries) {
      if (planet == Planet.rising) continue;
      expect(seat.house, inInclusiveRange(1, 12), reason: '$planet');
    }
    expect(timed.seats[Planet.rising]!.at, closeTo(timed.cusps!.first, 1e-9));
  });

  test('the Sun sits opposite the Moon on a night of full moon', () {
    final chart = born(DateTime(1995, 6, 13), 420);
    expect(
      chart.linksOf(Planet.sun).map((l) => (l.b, l.angle)),
      contains((Planet.moon, 180)),
    );
  });

  test('links are close, and none is named twice', () {
    final names = [for (final l in timed.links) (l.a, l.b)];
    expect(names.toSet(), hasLength(names.length));
    for (final (:a, :b, :angle, :miss) in timed.links) {
      expect(miss, lessThanOrEqualTo(linkReach(a, b, angle)));
    }
  });

  test('without the hour nothing is claimed that the day leaves open', () {
    expect(untimed.cusps, isNull);
    expect(untimed.strongest, isNull);
    expect(untimed.seats, isNot(contains(Planet.rising)));
    for (var day = 0; day < 60; day++) {
      final date = DateTime(1990, 1, 1 + day * 97);
      final open = born(date);
      for (final minutes in [0, 500, 1000, 1439]) {
        final known = born(date, minutes);
        for (final MapEntry(key: planet, value: seat) in open.seats.entries) {
          expect(seat.house, isNull);
          expect(known.seats[planet]!.sign, seat.sign, reason: '$date $planet');
        }
        for (final link in open.links) {
          final (a, b) = (known.seats[link.a]!.at, known.seats[link.b]!.at);
          final apart = 180 - ((a - b) % 360 - 180).abs();
          expect(
            (apart - link.angle).abs(),
            lessThanOrEqualTo(linkReach(link.a, link.b, link.angle) + 0.1),
          );
        }
      }
    }
  });

  test('a toy stays near its true place on the wheel', () {
    for (var i = 0; i < 1500; i++) {
      final chart = born(DateTime(1950, 1, 1 + i * 17), (i * 37) % 1440);
      final true_ = {
        for (final MapEntry(:key, :value) in chart.seats.entries) key: value.at,
      };
      final spots = seatsOnWheel(true_);
      for (final MapEntry(key: planet, value: spot) in spots.entries) {
        final pushed = ((spot.at - true_[planet]! + 180) % 360 - 180).abs();
        expect(pushed, lessThan(55), reason: '$planet $i');
      }
      final order = spots.values.toList();
      for (final a in order) {
        for (final b in order) {
          if (identical(a, b) || a.isInner != b.isInner) continue;
          final gap = ((a.at - b.at + 180) % 360 - 180).abs();
          if (gap > 0) expect(gap, greaterThan(21), reason: '$i');
        }
      }
    }
  });

  test(
    'the shared three are the signs of the chart, unknown ones left out',
    () {
      expect(threeOf(timed).map((t) => t.title), ['Güneş', 'Ay', 'Yükselen']);
      expect(threeOf(timed).first.sign, 'İkizler');
      for (var i = 0; i < 120; i++) {
        final open = born(DateTime(1995, 1, 1 + i));
        final titles = threeOf(open).map((t) => t.title);
        expect(titles, isNot(contains('Yükselen')));
        expect(titles.contains('Ay'), open.seats.containsKey(Planet.moon));
        expect(titles.contains('Güneş'), open.seats.containsKey(Planet.sun));
      }
    },
  );

  test('toys that sit together are spread, and keep their order', () {
    final far = spread({
      Planet.sun: 359,
      Planet.mercury: 1,
      Planet.venus: 3,
      Planet.mars: 180,
      Planet.pluto: 0,
    }, 23);
    final order = far.values.map((at) => at % 360).toList()..sort();
    for (var i = 0; i < order.length; i++) {
      final gap = (order[(i + 1) % order.length] - order[i]) % 360;
      expect(gap, greaterThan(22.5));
    }
    expect((far[Planet.venus]! - far[Planet.mercury]!) % 360, lessThan(90));
  });

  test('every pair that can meet has words, and all follow the rules', () {
    for (final a in Planet.values) {
      for (final b in Planet.values) {
        if (a.index >= b.index) continue;
        final bothFar = a.isSlow && b.isSlow;
        expect(
          linkTexts.containsKey('${a.name}/${b.name}'),
          !bothFar,
          reason: '$a $b',
        );
      }
    }
    final texts = [
      ...jupiterSigns,
      ...saturnSigns,
      for (final houses in houseTexts.values) ...houses,
      for (final pair in linkTexts.values) ...pair,
      ...elementTexts.values,
      for (final known in knownWords) known.title,
      ...houseTopics,
      for (final planet in Planet.values)
        for (final sign in signs) signText(planet, sign),
    ];
    for (final text in texts) {
      expect(isBanned(text), isFalse, reason: text);
      expect(text.length, lessThanOrEqualTo(170), reason: text);
    }
    for (final houses in houseTexts.values) {
      expect(houses.toSet(), hasLength(12));
    }
    expect(jupiterSigns, hasLength(12));
    expect(saturnSigns, hasLength(12));
    expect(houseTopics, hasLength(12));
    expect(houseTexts, hasLength(10));
  });

  test('every body lands in one element', () {
    final all = [for (final planets in timed.elements.values) ...planets];
    expect(all.toSet(), Planet.values.toSet());
    expect(all, hasLength(Planet.values.length));
    expect(timed.elements[Element.air], contains(Planet.sun));
  });
}
