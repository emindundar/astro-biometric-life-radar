import 'dart:convert';
import 'dart:io';

import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:flutter_test/flutter_test.dart';

/// Smallest angle between two longitudes, in degrees.
double gap(double a, double b) => ((a - b + 540) % 360 - 180).abs();

City city(String name) => cities.firstWhere((c) => c.name == name);

void main() {
  test('matches Swiss Ephemeris within 0.02 degrees', () {
    // Generated with swisseph 0.5.17 for 120 random moments, 1945-2035.
    final rows =
        jsonDecode(File('test/fixtures/chart_fixtures.json').readAsStringSync())
            as List;
    expect(rows, hasLength(120));
    for (final row in rows) {
      final utc = DateTime.parse(row['utc'] as String);
      final cusps = houseCusps(utc, row['lat'] as num, row['lng'] as num);
      expect(
        gap(sunLongitude(utc), row['sun']),
        lessThan(0.02),
        reason: '$row',
      );
      expect(
        gap(moonLongitude(utc), row['moon']),
        lessThan(0.02),
        reason: '$row',
      );
      for (var i = 0; i < 12; i++) {
        expect(gap(cusps[i], row['cusps'][i]), lessThan(0.02), reason: '$row');
      }
    }
  });

  test('uses the clock rules that were in force at birth', () {
    DateTime utc(int year, int month) => BirthData(
      date: DateTime(year, month, 15),
      minutes: 12 * 60,
      city: city('İstanbul'),
    ).utc;
    expect(utc(1990, 1).hour, 10); // winter, UTC+2
    expect(utc(1990, 7).hour, 9); // summer time, UTC+3
    expect(utc(2020, 1).hour, 9); // permanent UTC+3 since 2016
  });

  test('gives sun, moon and rising signs', () {
    final chart = NatalChart(
      BirthData(
        date: DateTime(1990, 1, 15),
        minutes: 12 * 60 + 30,
        city: city('İstanbul'),
      ),
    );
    expect(chart.sunSign, 'Oğlak');
    expect(chart.moonSign, 'Başak');
    expect(chart.risingSign, 'Boğa');
  });

  test('without a birth time there is no rising sign and houses start at the '
      'sun sign', () {
    final chart = NatalChart(
      BirthData(date: DateTime(1990, 1, 15), city: city('İstanbul')),
    );
    expect(chart.risingSign, isNull);
    expect(chart.houseOf(271), 1); // Capricorn
    expect(chart.houseOf(269), 12); // Sagittarius
  });

  test('every city is unique and has a known time zone', () {
    expect(cities.map((c) => c.name).toSet(), hasLength(cities.length));
    expect(
      cities.where((c) => c.zone == 'Europe/Istanbul').length,
      greaterThanOrEqualTo(81),
    );
    for (final c in cities) {
      expect(BirthData(date: DateTime(1990, 6, 1), city: c).utc.isUtc, isTrue);
    }
  });

  test('birth data survives saving and loading', () {
    final birth = BirthData(
      date: DateTime(1990, 1, 15),
      minutes: 750,
      city: city('Hatay'),
    );
    final copy = BirthData.fromJson(
      jsonDecode(jsonEncode(birth.toJson())) as Map<String, dynamic>,
    );
    expect(copy.utc, birth.utc);
    expect(copy.city.name, 'Hatay');
  });
}
