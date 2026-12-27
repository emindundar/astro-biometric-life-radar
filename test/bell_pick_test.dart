import 'dart:convert';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/bell_pick.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    expect(prefs.getString(pickKey), '2026-12-28 low');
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
    expect(prefs.getString(pickKey), isNull);
  });

  test('after everything is deleted a left button does nothing', () async {
    final prefs = await phone(born: false);
    expect(await keepPick(prefs, Energy.low, now), isNull);
    expect(prefs.getString(pickKey), isNull);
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
