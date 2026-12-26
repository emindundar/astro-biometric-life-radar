import 'dart:math';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/month/moon_and_you.dart';
import 'package:astro/src/features/month/moon_panel.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

Element moonOn(DateTime day) =>
    elementOf(moonSignAt(DateTime(day.year, day.month, day.day, 12)));

MoonAndYou lived(int length, Energy Function(DateTime day) feel) => MoonAndYou({
  for (var i = 0; i < length; i++)
    dayKey(DateTime(2026, 3, 1 + i)): DayEntry(
      feel(DateTime(2026, 3, 1 + i)),
      true,
    ),
});

void main() {
  test('the words claim no more than the records show', () {
    final few = moonAndYouWords(lived(3, (_) => Energy.high));
    final none = moonAndYouWords(lived(120, (_) => Energy.mid));
    final bond = moonAndYouWords(
      lived(
        90,
        (day) => moonOn(day) == Element.water ? Energy.high : Energy.low,
      ),
    );
    expect(few, contains('birikince'));
    expect(none, contains('belirgin bir bağ yok'));
    expect(bond, allOf(contains('su burçlarındayken'), contains('tesadüf')));
    for (final words in [few, none, bond]) {
      expect(isBanned(words), isFalse, reason: words);
    }
  });

  test('every day is counted once, under the Moon it had at noon', () {
    final you = lived(60, (_) => Energy.mid);
    expect(
      you.days.values.expand((counts) => counts.values).reduce((a, b) => a + b),
      60,
    );
    for (final element in Element.values) {
      final expected = [
        for (var i = 0; i < 60; i++) moonOn(DateTime(2026, 3, 1 + i)),
      ].where((e) => e == element).length;
      expect(you.total(element), expected);
    }
  });

  test('a real bond is found', () {
    final you = lived(
      90,
      (day) => moonOn(day) == Element.fire ? Energy.high : Energy.mid,
    );
    expect(you.hasEnough, isTrue);
    expect(you.liveliest, Element.fire);
  });

  test('a few days say nothing, however clear they look', () {
    final you = lived(
      12,
      (day) => moonOn(day) == Element.fire ? Energy.high : Energy.low,
    );
    expect(you.hasEnough, isFalse);
    expect(you.liveliest, isNull);
  });

  test('the same energy every day is not a bond', () {
    for (final energy in Energy.values) {
      expect(lived(120, (_) => energy).liveliest, isNull);
    }
  });

  test('chance is seldom taken for a bond', () {
    final random = Random(7);
    var found = 0;
    for (var i = 0; i < 400; i++) {
      final you = lived(120, (_) => Energy.values[random.nextInt(3)]);
      if (you.liveliest != null) found++;
    }
    expect(found, lessThan(20));
  });
}
