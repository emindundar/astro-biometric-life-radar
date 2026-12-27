import 'dart:convert';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/picks.dart';
import 'package:astro/src/core/wrist.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/reading_texts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Wrist implements Wrist {
  final sent = <Packet?>[];
  List<Object?> waiting = [];
  void Function() came = () {};
  bool there = true;

  @override
  Future<bool> isThere() async => there;

  @override
  Future<void> send(Packet? packet) async => sent.add(packet);

  @override
  Future<List<Object?>> replies() async => [...waiting];

  @override
  Future<void> done(int count) async => waiting = waiting.sublist(count);

  @override
  void onChange(void Function() changed) => came = changed;
}

void main() {
  final birth = BirthData(
    date: DateTime(1990, 1, 15),
    minutes: 750,
    city: cities.first,
  );
  final chart = NatalChart(birth);
  late DateTime now;
  late _Wrist wrist;
  late SharedPreferences prefs;

  setUp(() {
    now = DateTime(2026, 12, 28, 9);
    wrist = _Wrist();
  });

  Future<ProviderContainer> phone({
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      'birth': jsonEncode(birth.toJson()),
      ...saved,
    });
    prefs = await SharedPreferences.getInstance();
    final box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        wristProvider.overrideWithValue(wrist),
      ],
    );
    addTearDown(box.dispose);
    box.listen(wristSyncProvider, (_, _) {});
    await pumpEventQueue();
    return box;
  }

  Map<String, Object?> reply(
    String energy, {
    String day = '2026-12-28',
    bool? matched,
    String? advice,
    DateTime? at,
    String? owner,
  }) => {
    'owner': owner ?? prefs.getString(wristKey),
    'day': day,
    'energy': energy,
    'matched': ?matched,
    'advice': ?advice,
    'at': (at ?? now).millisecondsSinceEpoch,
  };

  Future<DayEntry?> hear(
    ProviderContainer box,
    List<Object?> replies, {
    String day = '2026-12-28',
  }) async {
    wrist.waiting = replies;
    wrist.came();
    await pumpEventQueue();
    expect(wrist.waiting, isEmpty);
    return box.read(appStateProvider).days[day];
  }

  test('fourteen days carry what the phone itself would say', () async {
    await phone();
    final packet = wrist.sent.last!;
    final days = packet['days']! as List<Object?>;
    expect(days, hasLength(14));
    for (final (i, one) in days.indexed) {
      final day = DateTime(2026, 12, 28 + i);
      final told = one! as Map<String, Object>;
      expect(told['day'], dayKey(day));
      expect(told['title'], Reading(Natal(birth), day).title);
      expect(told['moon'], 'Ay ${signPlaces[MoonDay(day).shownSign]}');
      expect(told['lit'], inInclusiveRange(0, 1));
      expect(told['advices'], [
        for (final energy in Energy.values)
          DailyCard.forDay(chart, day, energy).advice,
      ]);
    }
  });

  test('without a watch nothing is prepared until one appears', () async {
    wrist.there = false;
    await phone();
    expect(wrist.sent, isEmpty);
    expect(prefs.getString(wristKey), isNull);
    wrist.there = true;
    wrist.came();
    await pumpEventQueue();
    expect(wrist.sent, hasLength(1));
  });

  test('nothing about the birth, the sign or the place leaves', () async {
    await phone();
    final packet = wrist.sent.last!;
    expect(packet.keys, unorderedEquals(['owner', 'headlines', 'days']));
    for (final day in packet['days']! as List<Object?>) {
      expect(
        (day! as Map<String, Object>).keys,
        unorderedEquals([
          'day',
          'title',
          'moon',
          'lit',
          'grows',
          'topic',
          'advices',
        ]),
      );
    }
    final text = jsonEncode(packet);
    expect(text, isNot(contains('1990')));
    expect(text, isNot(contains(birth.city.name)));
  });

  test('an answer from the wrist is kept with its advice', () async {
    final box = await phone();
    final entry = await hear(box, [
      reply('low', matched: true, advice: 'Saatte okunan'),
    ]);
    expect(entry?.energy, Energy.low);
    expect(entry?.matched, isTrue);
    expect(entry?.advice, 'Saatte okunan');
    final today =
        (wrist.sent.last!['days']! as List<Object?>).first!
            as Map<String, Object>;
    expect(today['matched'], isTrue);
    expect((today['advices']! as List<Object?>).first, 'Saatte okunan');
  });

  test('a late answer is written on its own day', () async {
    final box = await phone();
    now = DateTime(2026, 12, 30, 9);
    final entry = await hear(box, [
      reply('high', matched: false, at: DateTime(2026, 12, 28, 22)),
    ]);
    expect(entry?.matched, isFalse);
    expect(box.read(appStateProvider).days.keys, ['2026-12-28']);
  });

  test('an answered day never loses to a half card', () async {
    final box = await phone();
    await box
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.low, true, 'Telefondaki'));
    final entry = await hear(box, [
      reply('high', at: now.add(const Duration(hours: 1))),
    ]);
    expect(entry?.energy, Energy.low);
    expect(entry?.advice, 'Telefondaki');
  });

  test('of two answers the later one stays', () async {
    for (final (minutes, stays) in [(-5, Energy.low), (5, Energy.high)]) {
      final box = await phone();
      await box
          .read(appStateProvider.notifier)
          .saveDay(now, const DayEntry(Energy.low, true, 'Telefondaki'));
      final entry = await hear(box, [
        reply('high', matched: true, at: now.add(Duration(minutes: minutes))),
      ]);
      expect(entry?.energy, stays, reason: '$minutes');
    }
  });

  test('an answer older than the phone knows does not replace it', () async {
    final box = await phone(
      saved: {
        'days': jsonEncode({
          '2026-12-28': {'energy': 'low', 'matched': true},
        }),
      },
    );
    final entry = await hear(box, [reply('high', matched: true)]);
    expect(entry?.energy, Energy.low);
  });

  test('replies that arrive twice change nothing the second time', () async {
    final box = await phone();
    final one = reply('low', matched: true, advice: 'Bir');
    await hear(box, [one, one]);
    final entry = await hear(box, [one]);
    expect(entry?.advice, 'Bir');
  });

  test('after deleting everything the wrist is emptied and ignored', () async {
    final box = await phone();
    final old = reply('low', matched: true);
    await box.read(appStateProvider.notifier).deleteEverything();
    await pumpEventQueue();
    expect(wrist.sent.last, isNull);
    expect(prefs.getString(wristKey), isNull);
    expect(await hear(box, [old]), isNull);

    await box.read(appStateProvider.notifier).saveBirth(birth);
    await pumpEventQueue();
    expect(wrist.sent.last!['owner'], isNot(old['owner']));
    expect(await hear(box, [old]), isNull);
  });

  test('a day that has not come is not written', () async {
    final box = await phone();
    final day = '2026-12-30';
    expect(await hear(box, [reply('low', day: day)], day: day), isNull);
  });

  test('an answer from a time zone ahead is kept', () async {
    final box = await phone();
    const day = '2026-12-29';
    final entry = await hear(box, [
      reply('low', day: day, matched: true),
    ], day: day);
    expect(entry?.matched, isTrue);
  });

  test('an answer that came from the other phone is not replaced', () async {
    final box = await phone();
    await box
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.low));
    await box.read(backupProvider).put({
      'birth': jsonEncode(birth.toJson()),
      'days': jsonEncode({
        '2026-12-28': {'energy': 'mid', 'matched': true},
      }),
    });
    final entry = await hear(box, [
      reply('high', matched: true, at: now.add(const Duration(minutes: 30))),
    ]);
    expect(entry?.energy, Energy.mid);
  });

  test('a day the other phone did not change keeps its time', () async {
    final box = await phone();
    await box
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.low, true));
    final backup = box.read(backupProvider);
    await backup.put(backup.snapshot());
    final entry = await hear(box, [
      reply('high', matched: true, at: now.add(const Duration(minutes: 30))),
    ]);
    expect(entry?.energy, Energy.high);
  });

  test('of a wrist pick and a notification pick the later one stays', () async {
    for (final (wristAt, bellAt, stays) in [
      (0, 30, Energy.mid),
      (30, 0, Energy.high),
    ]) {
      for (final bellFirst in [true, false]) {
        final box = await phone();
        final notifier = box.read(appStateProvider.notifier);
        await Picks().put(
          '2026-12-28',
          Energy.mid,
          now.add(Duration(minutes: bellAt)),
        );
        if (bellFirst) await notifier.takePick();
        await hear(box, [
          reply('high', at: now.add(Duration(minutes: wristAt))),
        ]);
        await notifier.takePick();
        expect(
          box.read(appStateProvider).days['2026-12-28']?.energy,
          stays,
          reason: '$wristAt $bellAt $bellFirst',
        );
        expect(await Picks().read(), isEmpty);
      }
    }
  });

  test('a broken reply is reported and does not block the next', () async {
    final box = await phone();
    final errors = <Object>[];
    final before = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exception);
    addTearDown(() => FlutterError.onError = before);
    final entry = await hear(box, [
      {'day': '2026-13-45'},
      reply('mid', matched: true),
    ]);
    FlutterError.onError = before;
    expect(errors, [isFormatException]);
    expect(entry?.energy, Energy.mid);
  });

  test('replies that waited while the app was closed are taken', () async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    wrist.waiting = [
      {
        'owner': 'known',
        'day': '2026-12-28',
        'energy': 'low',
        'matched': true,
        'at': now.millisecondsSinceEpoch,
      },
    ];
    final box = await phone(saved: {wristKey: 'known'});
    expect(box.read(appStateProvider).days['2026-12-28']?.energy, Energy.low);
    expect(wrist.waiting, isEmpty);
  });
}
