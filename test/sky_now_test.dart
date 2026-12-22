import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'daily_card_test.dart' show isBanned;

final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
const turkey = Duration(hours: 3);

SkyNow at(int year, int month, int day, int hour, [int minute = 0]) => SkyNow(
  DateTime.utc(year, month, day, hour - 3, minute),
  istanbul,
  offset: turkey,
);

void main() {
  // Published times for İstanbul, to within a few minutes.
  test('the sun rises and sets when the almanac says', () {
    void check(SkyNow sky, (int, int) rise, (int, int) set) {
      for (final (at, (hour, minute)) in [
        (sky.sunrise!, rise),
        (sky.sunset!, set),
      ]) {
        final local = at.add(turkey);
        final off = local.hour * 60 + local.minute - hour * 60 - minute;
        expect(off.abs(), lessThan(5), reason: '$local');
      }
    }

    check(at(2026, 12, 21, 12), (8, 25), (17, 38));
    check(at(2026, 6, 21, 12), (5, 32), (20, 40));
  });

  test('the sun is where it should be', () {
    final noon = at(2026, 6, 21, 13, 10).place('sun')!;
    expect(noon.altitude, closeTo(72.4, 1)); // 90 - 41 + 23.4
    expect(noon.azimuth, closeTo(180, 8));
    expect(at(2026, 6, 21, 1).place('sun')!.altitude, isNegative);
  });

  test('the moon shows its real face', () {
    expect(at(2026, 12, 24, 4).moonLit, greaterThan(0.99)); // full
    expect(at(2026, 12, 9, 4).moonLit, lessThan(0.01)); // new
    expect(at(2026, 12, 17, 9).moonLit, closeTo(0.5, 0.07)); // first quarter
    expect(at(2026, 12, 17, 9).moonGrows, isTrue);
    expect(at(2026, 12, 30, 9).moonGrows, isFalse);
  });

  test('each part of the day has its own greeting and its own fact', () {
    final before = at(2026, 12, 22, 7, 45);
    expect(before.greeting, 'Günaydın!');
    expect(before.words, 'İstanbul ufkunda güneşin doğmasına 40 dakika var.');
    expect(
      at(2026, 12, 22, 10, 25).words,
      'İstanbul ufkunda güneş 2 saat önce doğdu.',
    );
    expect(at(2026, 12, 22, 13).words, contains('en yüksek yerinde'));
    expect(
      at(2026, 12, 22, 16, 38).words,
      'İstanbul ufkunda güneşin batmasına 1 saat var.',
    );
    final evening = at(2026, 12, 22, 18, 10);
    expect(evening.greeting, 'İyi akşamlar!');
    expect(evening.words, 'İstanbul ufkunda güneş 30 dakika önce battı.');
  });

  test('times are close enough to act on', () {
    // Sunset at 17:38.
    expect(at(2026, 12, 21, 16, 22).words, contains('1 saat 15 dakika var'));
    expect(at(2026, 12, 21, 17, 37).words, contains('birazdan batacak'));
    expect(at(2026, 12, 21, 17, 41).words, contains('önce battı'));
    expect(at(2026, 12, 21, 11, 20).words, contains('yaklaşık 3 saat önce'));
  });

  test('morning starts with the sun', () {
    final igdir = cities.firstWhere((c) => c.name == 'Iğdır');
    final sky = SkyNow(DateTime.utc(2027, 7, 2, 1, 57), igdir, offset: turkey);
    expect(sky.isDay, isTrue);
    expect(sky.greeting, 'Günaydın!');
  });

  test('Jupiter is not named with Venus beside it', () {
    final izmir = cities.firstWhere((c) => c.name == 'İzmir');
    for (var day = 5; day < 25; day++) {
      final sky = SkyNow(
        DateTime.utc(2028, 11, day, 3, 7),
        izmir,
        offset: turkey,
      );
      expect(sky.words, isNot(contains('Jüpiter')));
    }
  });

  test('it is evening once the sun is down', () {
    expect(at(2026, 12, 16, 17, 10).greeting, 'İyi günler!');
    expect(at(2026, 12, 16, 17, 50).greeting, 'İyi akşamlar!');
    expect(at(2026, 6, 16, 18, 10).greeting, 'İyi akşamlar!');
    expect(at(2026, 6, 16, 0, 30).greeting, 'Merhaba gece kuşu!');
  });

  test('at night it names only what is above the horizon', () {
    for (var day = 0; day < 365; day++) {
      for (final hour in [22, 24]) {
        final sky = at(2026, 1, 1 + day, hour);
        for (final (name, body) in [
          ('Jüpiter', 'jupiter'),
          ('Venüs', 'venus'),
        ]) {
          if (sky.words.contains(name)) {
            expect(sky.place(body)!.altitude, greaterThan(9));
          }
        }
        if (sky.words.contains('Ay var')) {
          expect(sky.place('moon')!.altitude, greaterThan(7));
        }
        if (sky.words.contains('ufkunun altında')) {
          expect(sky.place('moon')!.altitude, isNegative);
        }
      }
    }
  });

  test('days are said to grow only while they do', () {
    var said = 0;
    for (var day = 0; day < 365; day++) {
      final words = at(2027, 1, 1 + day, 14, 30).words;
      if (words.contains('uzadı')) expect(day, inInclusiveRange(1, 172));
      if (words.contains('kısaldı')) expect(day, inInclusiveRange(170, 356));
      if (words.contains('düne göre')) said++;
    }
    expect(said, greaterThan(50));
  });

  test('away from the time zone of the city, no city is named', () {
    final sky = SkyNow(
      DateTime.utc(2026, 12, 22, 18),
      istanbul,
      offset: const Duration(hours: -5),
    );
    expect(sky.sunrise, isNull);
    expect(sky.place('moon'), isNull);
    expect(sky.words, isNot(contains('İstanbul')));
    expect(sky.words, contains('Ay'));
  });

  testWidgets('every sentence fits on two lines of a small phone', (
    tester,
  ) async {
    final nunito = FontLoader('Nunito')
      ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'));
    await tester.runAsync(nunito.load);
    const style = TextStyle(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w700,
      fontSize: 17,
    );
    for (final city in cities) {
      for (var i = 0; i < 60; i++) {
        final utc = DateTime.utc(2027, 1, 1 + i * 6, i * 5 % 24);
        final sky = SkyNow(utc, city, offset: SkyNow.offsetOf(city, utc));
        final text = TextPainter(
          text: TextSpan(text: sky.words, style: style),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 375 - 80);
        expect(
          text.computeLineMetrics().length,
          lessThan(3),
          reason: sky.words,
        );
      }
    }
  });

  test('every city has something true and short to say, at any hour', () {
    for (final city in cities) {
      for (var hour = 0; hour < 24; hour++) {
        for (final month in [1, 6]) {
          final utc = DateTime.utc(2027, month, 15, hour);
          final sky = SkyNow(utc, city, offset: SkyNow.offsetOf(city, utc));
          expect(sky.words, isNotEmpty);
          expect(isBanned(sky.words), isFalse, reason: sky.words);
          expect(sky.words.length, lessThan(100));
        }
      }
    }
  });
}
