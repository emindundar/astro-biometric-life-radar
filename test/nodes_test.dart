import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/stars/nodes.dart';
import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

Nodes born(DateTime date, [int? minutes]) =>
    Nodes(BirthData(date: date, minutes: minutes, city: cities.first));

double _apart(double a, double b) => ((a - b + 540) % 360 - 180).abs();

double _mean(DateTime utc) =>
    eph.position(eph.Body.meanNode, eph.julianDayUt(utc)).longitude;

void main() {
  test('the mean node matches the published formula', () {
    final centuries =
        DateTime.utc(
          1995,
          6,
          10,
          12,
        ).difference(DateTime.utc(2000, 1, 1, 12)).inHours /
        24 /
        36525;
    final published = (125.0445479 - 1934.1362891 * centuries) % 360;
    final mean = _mean(DateTime.utc(1995, 6, 10, 12));
    expect(_apart(mean, published), lessThan(0.02));
    expect(
      _apart(Nodes.placeOf(DateTime.utc(1995, 6, 10, 12)), mean),
      lessThan(2),
    );
  });

  test('eclipses happen near the nodes', () {
    for (final eclipse in [
      DateTime.utc(1999, 8, 11, 11),
      DateTime.utc(2006, 3, 29, 10),
      DateTime.utc(2027, 8, 2, 10),
    ]) {
      final apart = (sunLongitude(eclipse) - Nodes.placeOf(eclipse)) % 180;
      expect(apart < 19 || apart > 161, isTrue, reason: '$eclipse $apart');
    }
  });

  test('north and south face each other', () {
    final nodes = born(DateTime(1995, 6, 10), 600);
    expect((signs.indexOf(nodes.north!) - signs.indexOf(nodes.south!)) % 12, 6);
    expect(nodes.house, inInclusiveRange(1, 12));
  });

  test('a day the node changed sign is left open without the hour', () {
    final open = [
      for (var i = 0; i < 1200; i++) born(DateTime(1990, 1, 1 + i)),
    ].firstWhere((nodes) => nodes.north == null);
    expect(open.south, isNull);
    expect(open.house, isNull);
    expect(
      Nodes(
        BirthData(date: open.birth.date, minutes: 720, city: open.birth.city),
      ).north,
      isNotNull,
    );
  });

  test('the return brings the node back to the birth place', () {
    for (final now in [
      DateTime(2000),
      DateTime(2026, 12, 26),
      DateTime(2060),
    ]) {
      final nodes = born(DateTime(1995, 6, 10), 600);
      final (:last, :next) = nodes.returnsAround(now);
      expect(next.isAfter(now), isTrue);
      expect(last == null || last.isBefore(now), isTrue);
      expect(last == null, now.year == 2000);
      expect(_apart(_mean(next), _mean(nodes.birth.utc)), lessThan(0.1));
    }
  });

  test('every sign has a kind word', () {
    expect(northTexts.keys, signs);
    for (final words in northTexts.values) {
      expect(isBanned(words), isFalse, reason: words);
    }
  });
}
