import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/merge.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/time/traces.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  late SharedPreferences prefs;
  final birth = BirthData(
    date: DateTime(1990, 1, 15),
    minutes: 750,
    city: cities.first,
  );
  final sky = LifeSky(birth);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer open([SharedPreferences? other]) {
    final box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(other ?? prefs),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 26, 9)),
      ],
    );
    addTearDown(box.dispose);
    return box;
  }

  test('a trace stays, is taken away and comes back to its place', () async {
    final box = open();
    final traces = box.read(tracesProvider.notifier);
    await traces.leave('Yeni ev', DateTime(2019, 3, 12));
    await traces.leave('İlk iş', DateTime(2012, 9, 3));
    expect(open().read(tracesProvider).map((t) => t.text), [
      'Yeni ev',
      'İlk iş',
    ]);
    final gone = box.read(tracesProvider).first;
    final place = await traces.remove(gone);
    expect(box.read(tracesProvider), hasLength(1));
    await traces.putBack(gone, place);
    expect(open().read(tracesProvider).first.text, 'Yeni ev');
  });

  test('the backup carries the traces, deleting takes them too', () async {
    final box = open();
    await box.read(appStateProvider.notifier).saveBirth(birth);
    await box
        .read(tracesProvider.notifier)
        .leave('Yeni ev', DateTime(2019, 3, 12));
    final file = box.read(backupProvider).write();
    await box.read(appStateProvider.notifier).deleteEverything();
    expect(box.read(tracesProvider), isEmpty);
    expect(prefs.getKeys(), isEmpty);
    await box.read(backupProvider).restore(file);
    expect(box.read(tracesProvider).single.day, '2019-03-12');
  });

  test('an older backup without traces still opens', () async {
    final box = open();
    await box.read(appStateProvider.notifier).saveBirth(birth);
    final file = box.read(backupProvider).write();
    await box
        .read(tracesProvider.notifier)
        .leave('Yeni ev', DateTime(2019, 3, 12));
    await box.read(backupProvider).restore(file);
    expect(box.read(tracesProvider), isEmpty);
  });

  test('a broken trace refuses the whole file', () async {
    final box = open();
    await box.read(appStateProvider.notifier).saveBirth(birth);
    final saved = box.read(backupProvider).snapshot();
    for (final bad in [
      '[{"text":"A","day":"2019-3-12"}]',
      '[{"day":"2019-03-12"}]',
      '{}x',
    ]) {
      expect(
        () => box.read(backupProvider).put({...saved, 'traces': bad}),
        throwsFormatException,
        reason: bad,
      );
    }
  });

  test('two phones keep the traces of both', () {
    const one = '[{"text":"A","day":"2019-03-12"}]';
    const two = '[{"text":"B","day":"2020-03-12"}]';
    final cloud = stamp(null, {'traces': one}, 1, const {});
    final both = merge(cloud, stamp(null, {'traces': two}, 2, cloud));
    expect(
      join(both, const {})['traces'],
      allOf(contains('"A"'), contains('"B"')),
    );
  });

  test('an echo comes only on a day the same touch is exact again', () {
    final day = DateTime(2019, 3, 12);
    final traces = remember(sky, [const Trace('Yeni ev', '2019-03-12')]);
    final echoes = [
      for (var i = 0; i < 365 * 3; i++)
        if (echoOn(sky, traces, DateTime(2024, 1, 1 + i)) case final echo?)
          (DateTime(2024, 1, 1 + i), echo.touch),
    ];
    expect(echoes, isNotEmpty);
    expect(echoes.length, lessThan(120));
    final then = sky.touchesOn(day).map((t) => t.touch).toSet();
    for (final (at, touch) in echoes) {
      expect(then, contains(touch));
      expect(
        sky.missOf(touch, at.add(const Duration(hours: 12))).abs(),
        lessThan(1.5),
      );
    }
    expect(echoOn(sky, traces, day), isNull);
    expect(echoOn(sky, traces, DateTime(2019, 3, 20)), isNull);
    expect(echoOn(sky, const [], DateTime(2024, 1, 1)), isNull);
  });

  test('the reminder of a day with an echo says so', () async {
    final box = open();
    await box.read(appStateProvider.notifier).saveBirth(birth);
    await box.read(tracesProvider.notifier).leave('A', DateTime(2019, 3, 12));
    final days = [
      for (var i = 0; i < 400; i++)
        if (box.read(echoProvider(dayKey(DateTime(2026, 12, 26 + i))))
            case final echo?)
          echo,
    ];
    expect(days, isNotEmpty);
    expect(days.every((echo) => echo.trace.text == 'A'), isTrue);
  });

  test('the notice of an echo carries nothing the user wrote', () {
    final mornings = morningsFrom(
      DateTime(2026, 12, 1, 9),
      minutes: 510,
      answeredToday: true,
      bornOn: birth.date,
      echoes: (day) => day.day == 5,
    );
    expect(mornings.where((m) => m.text == echoReminder).single.at.day, 5);
    expect(isBanned(echoReminder), isFalse);
  });
}
