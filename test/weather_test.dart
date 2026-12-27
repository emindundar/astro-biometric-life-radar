import 'dart:convert';
import 'dart:io';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/weather/weather.dart';
import 'package:astro/src/features/weather/weather_texts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  final now = DateTime(2026, 12, 24, 9);

  Map<String, dynamic> file(
    String kinds, [
    int degrees = 12,
    String city = 'İstanbul',
  ]) => {
    'from': now.toUtc().toIso8601String(),
    'cities': {
      city: [kinds.padRight(36, 'c'), List.filled(36, degrees)],
    },
  };

  Sky? skyOf(String kinds, [int degrees = 12, DateTime? at]) =>
      Weather.of(file(kinds, degrees), istanbul, at ?? now)?.sky;

  test('rain later today is told in the morning, rain at night is not', () {
    expect(skyOf('ccccccr'), Sky.rain);
    expect(skyOf('ccccccccccccccr'), Sky.clear);
    expect(skyOf('ooooooooooooo'), Sky.cloudy);
    expect(skyOf('rrst'), Sky.storm);
    expect(skyOf('c', 35), Sky.hot);
    expect(skyOf('c', 1), Sky.cold);
  });

  test('an old, future, foreign or broken file says nothing', () {
    expect(skyOf('c', 12, now.add(const Duration(hours: 36))), isNull);
    expect(skyOf('c', 12, now.subtract(const Duration(minutes: 1))), isNull);
    expect(skyOf('??'), isNull);
    final paris = cities.firstWhere((c) => c.name != 'İstanbul');
    expect(Weather.of(file('c'), paris, now), isNull);
  });

  test('the morning notice warns only as far as the forecast reaches', () {
    List<String> plan(String kinds, [int degrees = 12]) => [
      for (final morning in morningsFrom(
        DateTime(2026, 12, 24, 20),
        minutes: 510,
        answeredToday: true,
        bornOn: DateTime(1995, 4, 10),
        natal: Natal(BirthData(date: DateTime(1995, 4, 10), city: istanbul)),
        forecast: Forecast.of(file(kinds, degrees), istanbul),
      ))
        morning.text,
    ];
    final wet = plan('r' * 36);
    expect(
      wet.first,
      endsWith(
        'İstanbul: bugün yağmur görünüyor, şemsiyeni unutma. Enerjin nasıl?',
      ),
    );
    expect(wet.skip(1).any((text) => text.contains('yağmur')), isFalse);
    expect(plan('r' * 12).first, endsWith('. Enerjin nasıl?'));
    expect(plan('c' * 36).first, endsWith('. Enerjin nasıl?'));
    expect(plan('?' * 36).first, endsWith('. Enerjin nasıl?'));
  });

  test('who opens at breakfast hears of the rain of tomorrow evening', () {
    const cronGap = Duration(hours: 9);
    final hours = int.parse(
      RegExp(
        r'HOURS = (\d+)',
      ).firstMatch(File('tool/weather.py').readAsStringSync())![1]!,
    );
    final opened = DateTime(2026, 12, 24, 8, 35);
    final forecast = Forecast('İstanbul', opened.toUtc().subtract(cronGap), [
      for (var i = 0; i < hours; i++) i == 44 ? Sky.rain : Sky.clear,
    ], List.filled(hours, 12));
    final tomorrow = morningsFrom(
      opened,
      minutes: 510,
      answeredToday: true,
      bornOn: DateTime(1995, 4, 10),
      natal: Natal(BirthData(date: DateTime(1995, 4, 10), city: istanbul)),
      forecast: forecast,
    ).first;
    expect(tomorrow.at.day, 25);
    expect(tomorrow.text, contains('yağmur'));
  });

  test('the widget gets the forecast hour by hour, never past its end', () {
    final forecast = Forecast.of(file('crst??'), istanbul)!;
    Sky? inHours(int hours) =>
        forecast.fallingAt(now.add(Duration(hours: hours)));
    expect(inHours(-1), isNull);
    expect(inHours(0), isNull);
    expect(inHours(1), Sky.rain);
    expect(inHours(2), Sky.snow);
    expect(inHours(3), Sky.storm);
    expect(inHours(4), isNull);
    expect(inHours(36), isNull);
    final start = now.millisecondsSinceEpoch ~/ 1000;
    expect(forecast.falls, '$start:-rst${'-' * 32}');
  });

  test('every sign has a word for every kind sky, storms get no jokes', () {
    expect(weatherTexts.keys, signs);
    for (final texts in weatherTexts.values) {
      expect(texts.keys.toSet(), {
        Sky.clear,
        Sky.cloudy,
        Sky.rain,
        Sky.snow,
        Sky.hot,
        Sky.cold,
      });
    }
    expect(skyWords.keys.toSet(), Sky.values.toSet());
    for (final s in [
      ...skyWords.values,
      for (final texts in weatherTexts.values) ...texts.values,
    ]) {
      expect(isBanned(s), isFalse, reason: s);
    }
    expect(Weather.of(file('t'), istanbul, now)!.forSign('Koç'), isNull);
  });

  test('one download serves four hours, a lost line keeps the old', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final here = cities.firstWhere(
      (city) => cityOverhead(null, city, now) != null,
    );
    var time = now;
    var asked = 0;
    var online = true;
    ProviderContainer open() {
      final box = ProviderContainer(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => time),
          downloadProvider.overrideWithValue(() async {
            asked++;
            if (!online) throw Exception('offline');
            return jsonEncode(file('r', 12, here.name));
          }),
        ],
      );
      addTearDown(box.dispose);
      return box;
    }

    final first = open();
    expect(await first.read(weatherProvider.future), isNull);
    expect(asked, 0);
    await first
        .read(appStateProvider.notifier)
        .saveBirth(BirthData(date: DateTime(1995, 4, 10), city: here));
    expect((await first.read(weatherProvider.future))!.sky, Sky.rain);
    await open().read(weatherProvider.future);
    expect(asked, 1);
    time = now.add(const Duration(hours: 5));
    online = false;
    expect(await open().read(weatherProvider.future), isNotNull);
    expect(asked, 2);
    time = now.add(const Duration(hours: 40));
    expect(await open().read(weatherProvider.future), isNull);
  });
}
