import 'dart:convert';
import 'dart:io';

import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/stars/birth_chart.dart';
import 'package:astro/src/features/stars/chart_table.dart';
import 'package:astro/src/features/stars/terms.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/ui/explain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

ChartTable tableOf(DateTime date, int minutes) => ChartTable(
  BirthChart(
    BirthData(
      date: date,
      minutes: minutes,
      city: cities.firstWhere((c) => c.name == 'İstanbul'),
    ),
  ),
);

void main() {
  test('degrees and minutes are cut, never rounded into the next sign', () {
    expect(degreesOf(12.5), "12° 30'");
    expect(degreesOf(0.05), "0° 03'");
    expect(placeWords(29.9999), "Koç 29° 59'");
    expect(placeWords(30), "Boğa 0° 00'");
    expect(placeWords(359.999), "Balık 29° 59'");
  });

  test('Chiron enters Aries on its published day', () {
    expect(signOf(chironAt(DateTime.utc(2018, 4, 16))), 'Balık');
    expect(signOf(chironAt(DateTime.utc(2018, 4, 18))), 'Koç');
  });

  test('the first and tenth houses match the reference charts', () {
    final fixtures =
        jsonDecode(File('test/fixtures/chart_fixtures.json').readAsStringSync())
            as List;
    for (final chart in fixtures.cast<Map<String, dynamic>>()) {
      final cusps = houseCusps(
        DateTime.parse(chart['utc'] as String),
        chart['lat'] as num,
        chart['lng'] as num,
      );
      final told = (chart['cusps'] as List).cast<num>();
      for (final i in [0, 9]) {
        expect((cusps[i] - told[i] + 180) % 360 - 180, closeTo(0, 0.02));
      }
    }
  });

  test('the table tells every place, house and angle of the chart', () {
    for (final year in [1935, 1969, 1995, 2008]) {
      final table = tableOf(DateTime(year, 6, 10), 600);
      final chart = table.chart;
      expect(table.places, hasLength(Planet.values.length + 4));
      expect(table.houses, hasLength(12));
      expect(table.links, hasLength(chart.links.length));
      final rising = table.places.singleWhere((p) => p.name == 'Yükselen');
      expect(rising.where, table.houses.first.where);
      final top = table.places.singleWhere((p) => p.name == 'Tepe noktası');
      expect(top.where, table.houses[9].where);
    }
  });

  test('every row and every word can be asked about', () {
    expect(manners.keys, signs);
    final told = <Meaning>[for (final term in Term.values) term.meaning];
    for (var i = 0; i < 60; i++) {
      final table = tableOf(DateTime(1950, 1, 1 + i * 401), (i * 97) % 1440);
      for (final row in [...table.places, ...table.houses, ...table.links]) {
        expect(row.meaning.yours, isNotEmpty, reason: row.name);
        told.add(row.meaning);
      }
    }
    for (final meaning in told) {
      for (final words in [
        meaning.title,
        meaning.what,
        meaning.why,
        meaning.yours ?? 'yok',
      ]) {
        expect(words, isNot(contains('null')));
        expect(isBanned(words), isFalse, reason: words);
      }
    }
  });

  test('without the hour the house is told as counted from the Sun', () {
    final date = DateTime(1994, 6, 10);
    final city = cities.first;
    final timed = houseTold(BirthData(date: date, minutes: 600, city: city));
    final untimed = houseTold(BirthData(date: date, city: city));
    expect(timed.what, contains('saatine ve şehrine göre'));
    expect(untimed.what, contains('Saatin olmadığı için'));
    expect(isBanned(untimed.what), isFalse);
  });
}
