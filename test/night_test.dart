import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/watch/night.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final today = DateTime(2026, 12, 24);

  Span span(
    int day,
    int hour,
    int minute,
    int length, {
    String source = 'saat',
  }) {
    final from = DateTime(2026, 12, day, hour, minute);
    return (
      from: from,
      to: from.add(Duration(minutes: length)),
      source: source,
    );
  }

  List<Span> usual(int nights, {int minutes = 420}) => [
    for (var i = 1; i <= nights; i++) span(23 - i, 23, 30, minutes),
  ];

  test('a night broken in pieces is counted whole', () {
    final night = nightBefore([
      span(23, 23, 0, 240),
      span(24, 5, 0, 180),
      ...usual(14),
    ], today)!;
    expect(night.slept, const Duration(hours: 7));
    expect(night.hint, Energy.mid);
  });

  test('two sources that disagree are not added together', () {
    final spans = [
      span(23, 23, 30, 160),
      span(24, 3, 30, 180),
      span(23, 22, 45, 555, source: 'telefon'),
      ...usual(14),
    ];
    expect(nightBefore(spans, today)!.slept.inMinutes, 340);
    expect(
      nightBefore([
        span(23, 23, 0, 400, source: 'yeni saat'),
        ...usual(14),
      ], today)!.slept.inMinutes,
      400,
    );
  });

  test('watch and phone writing the same sleep count once', () {
    expect(
      sleptBefore([
        span(23, 23, 0, 180),
        span(23, 23, 30, 240),
        span(24, 4, 0, 120),
      ], today),
      const Duration(minutes: 270 + 120),
    );
  });

  test(
    'waking up in the night is not sleep, an afternoon nap is not night',
    () {
      expect(
        sleptBefore([
          span(23, 15, 0, 150),
          span(23, 23, 0, 200),
          span(24, 3, 0, 160),
          span(24, 13, 0, 300),
        ], today),
        const Duration(minutes: 360),
      );
    },
  );

  test('sleep that began late in the morning still belongs to the day', () {
    expect(sleptBefore([span(24, 8, 0, 400)], today)!.inMinutes, 400);
  });

  test('a record too short or too long to be a night is not believed', () {
    expect(sleptBefore([span(24, 1, 0, 60)], today), isNull);
    expect(sleptBefore([span(23, 19, 0, 1000)], today), isNull);
    expect(sleptBefore([span(24, 3, 0, -60)], today), isNull);
    expect(sleptBefore(const [], today), isNull);
    expect(nightBefore(usual(14), today), isNull);
  });

  test('the bead is measured by the person, never by a rule for all', () {
    Energy? hint(int minutes, List<Span> others) =>
        nightBefore([span(23, 23, 0, minutes), ...others], today)!.hint;
    expect(hint(360, usual(14)), Energy.low);
    expect(hint(420, usual(14)), Energy.mid);
    expect(hint(480, usual(14)), Energy.high);
    expect(hint(360, usual(14, minutes: 350)), Energy.mid);
    expect(hint(300, usual(4)), isNull);
  });

  test('the words say the length and leave the last word to the user', () {
    final night = nightBefore([span(23, 23, 0, 370), ...usual(9)], today)!;
    expect(
      night.words,
      contains('6 saat 10 dakika uyudun, her zamankinden kısa'),
    );
    expect(night.words, contains('son söz senin'));
    expect(
      const Night(Duration(hours: 7), null).words,
      contains('7 saat uyudun'),
    );
    for (final slept in [5, 7, 9]) {
      final words = Night(
        Duration(hours: slept),
        const Duration(hours: 7),
      ).words;
      expect(isBanned(words), isFalse, reason: words);
    }
  });

  test('mood outweighs sleep, and sleep alone decides nothing', () {
    Energy? bead(Energy? mood, Energy? slept) =>
        beadFor(mood: mood, slept: slept);
    for (final slept in [null, ...Energy.values]) {
      expect(bead(null, slept), isNull);
      expect(bead(Energy.mid, slept), Energy.mid);
    }
    for (final mood in Energy.values) {
      expect(bead(mood, null), mood);
      expect(bead(mood, Energy.mid), mood);
    }
    expect(bead(Energy.low, Energy.high), Energy.mid);
    expect(bead(Energy.high, Energy.low), Energy.mid);
    for (final words in [...moodWords.values, ...sleptWords.values]) {
      expect(isBanned(words), isFalse, reason: words);
    }
  });

  test('eighteen begins on the birthday', () {
    final born = DateTime(2008, 12, 24);
    expect(isAdult(born, DateTime(2026, 12, 23, 23)), isFalse);
    expect(isAdult(born, DateTime(2026, 12, 24)), isTrue);
  });

  group('the phone', () {
    const channel = MethodChannel('astro/sleep');
    final calls = <String>[];
    var allowed = true;
    late ProviderContainer box;

    Future<void> start({int born = 1995, bool on = false}) async {
      calls.clear();
      SharedPreferences.setMockInitialValues({
        'birth': '{"date":[$born,6,10],"minutes":600,"city":"İstanbul"}',
        if (on) 'readsSleep': true,
      });
      final prefs = await SharedPreferences.getInstance();
      box = ProviderContainer(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 24, 8)),
        ],
      );
      addTearDown(box.dispose);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'available' => true,
              'ask' => allowed,
              'allowed' => allowed,
              _ => [
                for (final s in [span(23, 23, 0, 300), ...usual(8)])
                  [
                    s.from.millisecondsSinceEpoch,
                    s.to.millisecondsSinceEpoch,
                    s.source,
                  ],
              ],
            };
          });
    }

    Future<Night?> read() {
      box.listen(nightProvider('2026-12-24'), (_, _) {});
      return box.read(nightProvider('2026-12-24').future);
    }

    test('nothing is read until the user turns it on', () async {
      await start();
      expect(await read(), isNull);
      expect(calls, isNot(contains('read')));
      expect(await box.read(readsSleepProvider.notifier).turnOn(), isTrue);
      expect((await read())!.hint, Energy.low);
    });

    test('a refusal keeps it off', () async {
      await start();
      allowed = false;
      addTearDown(() => allowed = true);
      expect(await box.read(readsSleepProvider.notifier).turnOn(), isFalse);
      expect(box.read(readsSleepProvider), isFalse);
    });

    test('a switch copied to a phone without permission is off', () async {
      await start(on: true);
      allowed = false;
      addTearDown(() => allowed = true);
      expect(await read(), isNull);
      expect(calls, isNot(contains('read')));
    });

    test('nobody under eighteen has their sleep read', () async {
      await start(born: 2010, on: true);
      expect(await read(), isNull);
      expect(calls, isEmpty);
    });

    test('the hours are never written down', () async {
      await start(on: true);
      expect(await read(), isNotNull);
      final prefs = box.read(prefsProvider);
      expect(prefs.getKeys(), {'birth', 'readsSleep'});
      await box.read(appStateProvider.notifier).deleteEverything();
      expect(prefs.getBool('readsSleep'), isNull);
    });

    test('a phone without the store stays quiet', () async {
      await start(on: true);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      expect(await read(), isNull);
    });
  });
}
