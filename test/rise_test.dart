import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/chart/rise.dart';
import 'package:astro/src/features/sky/sky_now.dart';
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

  test('an hour the clocks jumped over is not listed as a second sky', () {
    var changed = 0;
    for (var year = 1986; year < 2011; year++) {
      for (var i = 0; i < 366; i++) {
        final date = DateTime(year, 1, 1 + i);
        if (date.weekday != DateTime.sunday ||
            ![3, 4, 10].contains(date.month)) {
          continue;
        }
        final day = RiseDay(BirthData(date: date, city: city('İstanbul')));
        final order = [for (final rise in day.rises) signs.indexOf(rise.sign)];
        for (var j = 1; j < order.length; j++) {
          expect((order[j] - order[j - 1]) % 12, 1, reason: '$date $order');
        }
        if (day.skipped case final lost?) {
          changed++;
          expect(lost.to - lost.from, 60, reason: '$date');
        }
      }
    }
    expect(changed, greaterThan(20));
    final autumn = RiseDay(
      BirthData(date: DateTime(1996, 10, 27), city: city('İstanbul')),
    );
    expect(autumn.hasRepeat, isTrue);
    expect(autumn.skipped, isNull);
    final plain = RiseDay(
      BirthData(date: DateTime(1995, 6, 10), city: city('İstanbul')),
    );
    expect(plain.hasRepeat, isFalse);
    expect(plain.skipped, isNull);
  });

  test('the Sun rises on the birth day itself, before 1970 too', () {
    for (final year in [1935, 1965, 1969, 1970, 1995]) {
      final day = RiseDay(
        BirthData(date: DateTime(year, 6, 10), city: city('İstanbul')),
      );
      final noon = day.at(720).utc;
      final sky = SkyNow(
        noon,
        day.birth.city,
        offset: SkyNow.offsetOf(day.birth.city, noon),
      );
      expect(sky.isDay, isTrue, reason: '$year');
      expect(noon.difference(sky.sunrise!).inHours, inInclusiveRange(5, 8));
    }
  });

  test('midnight is written as 00:00', () {
    expect(clockAt(dayMinutes), '00:00');
    expect(clockAt(65), '01:05');
  });
}
