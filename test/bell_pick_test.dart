import 'dart:convert';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/bell_pick.dart';
import 'package:astro/src/core/picks.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Bell extends PhoneBell {
  List<Morning> planned = const [];

  @override
  Future<void> plan(List<Morning> mornings) async => planned = mornings;
}

void main() {
  final birth = BirthData(date: DateTime(1990, 1, 15), city: cities.first);
  final now = DateTime(2026, 12, 28, 8, 31);

  Future<SharedPreferences> phone({
    bool born = true,
    Map<String, Object?>? today,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (born) 'birth': jsonEncode(birth.toJson()),
      if (today != null) 'days': jsonEncode({dayKey(now): today}),
    });
    return SharedPreferences.getInstance();
  }

  test('the answer is the card the app itself would show', () async {
    final prefs = await phone();
    final reply = await keepPick(prefs, Energy.low, now);
    final card = DailyCard.forDay(NatalChart(birth), now, Energy.low);
    expect(reply, (title: card.headline, text: card.advice));
    expect(await Picks().read(), {'2026-12-28': (energy: Energy.low, at: now)});
    expect(prefs.getString('days'), isNull);
  });

  test('an answered day keeps its energy and its advice', () async {
    final prefs = await phone(
      today: {'energy': 'high', 'matched': true, 'advice': 'Saklanan öğüt'},
    );
    expect(await keepPick(prefs, Energy.low, now), (
      title: Energy.high.headline,
      text: 'Saklanan öğüt',
    ));
    expect(await Picks().read(), isEmpty);
  });

  test('after everything is deleted a left button does nothing', () async {
    final prefs = await phone(born: false);
    expect(await keepPick(prefs, Energy.low, now), isNull);
    expect(await Picks().read(), isEmpty);
  });

  test('two mornings answered without opening the app are both kept', () async {
    final prefs = await phone();
    final next = now.add(const Duration(days: 1));
    await keepPick(prefs, Energy.low, now);
    await keepPick(prefs, Energy.high, next);
    final box = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(box.dispose);
    await box.read(appStateProvider.notifier).takePick();
    final days = box.read(appStateProvider).days;
    expect(days[dayKey(now)]?.energy, Energy.low);
    expect(days[dayKey(next)]?.energy, Energy.high);
    expect(await Picks().read(), isEmpty);
  });

  test('answering today leaves the choice of yesterday waiting', () async {
    final prefs = await phone();
    await keepPick(prefs, Energy.low, now);
    final box = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(box.dispose);
    await box
        .read(appStateProvider.notifier)
        .saveDay(now.add(const Duration(days: 1)), const DayEntry(Energy.mid));
    expect(await Picks().read(), {dayKey(now): (energy: Energy.low, at: now)});
  });

  test('a button plans the next two weeks again', () async {
    final prefs = await phone();
    await prefs.setInt('reminder', 510);
    final bell = _Bell();
    await planAhead(prefs, bell);
    expect(
      bell.planned.last.at.difference(DateTime.now()).inDays,
      greaterThanOrEqualTo(12),
    );
  });

  test('only a morning that asks for energy has the buttons', () {
    final all = morningsFrom(
      DateTime(2026, 12, 25, 20),
      minutes: 510,
      answeredToday: true,
      bornOn: DateTime(1990, 1, 3),
      natal: Natal(birth),
      mail: {'2026-12-29'},
      echoes: (day) => day.day == 30,
    );
    for (final (:at, :text, :about) in all) {
      expect(about == askPayload, text.endsWith('Enerjin nasıl?'));
      if ({'12-29', '12-30', '1-1', '1-3'}.contains('${at.month}-${at.day}')) {
        expect(about, isNot(askPayload), reason: '$at');
      }
    }
    expect(all.where((m) => m.about == askPayload), hasLength(greaterThan(7)));
  });
}
