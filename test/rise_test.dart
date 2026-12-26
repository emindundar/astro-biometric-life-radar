import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/chart/rise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  City city(String name) => cities.firstWhere((c) => c.name == name);

  test('the spans fill the day and agree with the chart', () {
    for (final (date, name) in [
      (DateTime(1995, 6, 10), 'İstanbul'),
      (DateTime(1988, 12, 21), 'Van'),
      (DateTime(1994, 3, 20), 'Ankara'),
      (DateTime(1996, 10, 27), 'İzmir'),
    ]) {
      final day = RiseDay(BirthData(date: date, city: city(name)));
      expect(day.rises.first.from, 0);
      expect(day.rises.last.to, dayMinutes);
      for (var i = 1; i < day.rises.length; i++) {
        expect(day.rises[i].from, day.rises[i - 1].to);
      }
      for (final rise in day.rises) {
        for (final minute in [rise.from, rise.to - 1]) {
          expect(NatalChart(day.at(minute)).risingSign, rise.sign);
        }
      }
      expect({for (final rise in day.rises) rise.sign}, hasLength(12));
    }
  });

  test('a part of the day keeps every sign that touches it', () {
    final day = RiseDay(
      BirthData(date: DateTime(1995, 6, 10), city: city('İstanbul')),
    );
    final morning = day.within(6 * 60, 12 * 60);
    expect(
      {for (var i = 6 * 60; i < 12 * 60; i++) day.signAt(i)},
      {for (final rise in morning) rise.sign},
    );
    expect(morning.length, lessThan(6));
  });

  test('around sunrise the rising sign is the Sun\'s own', () {
    final day = RiseDay(
      BirthData(date: DateTime(1995, 6, 10), city: city('İstanbul')),
    );
    expect(day.signAt(5 * 60 + 32), 'İkizler');
  });

  test('midnight is written as 00:00', () {
    expect(clockAt(dayMinutes), '00:00');
    expect(clockAt(65), '01:05');
  });
}
