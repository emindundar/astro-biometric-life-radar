import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/moon/moon_texts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  Matcher near(DateTime utc) => predicate<DateTime>(
    (at) => at.toUtc().difference(utc).inMinutes.abs() <= 3,
    'is within three minutes of $utc',
  );

  test('new and full moons fall on their published minutes', () {
    final turns = turnsBetween(DateTime(2027), DateTime(2027, 3));
    final big = [
      for (final turn in turns)
        if (turn.phase.isBig) turn,
    ];
    expect(big.map((t) => t.phase), [
      Phase.fresh,
      Phase.full,
      Phase.fresh,
      Phase.full,
    ]);
    expect(big[0].at, near(DateTime.utc(2027, 1, 7, 20, 24)));
    expect(big[1].at, near(DateTime.utc(2027, 1, 22, 12, 17)));
    expect(big[2].at, near(DateTime.utc(2027, 2, 6, 15, 56)));
    expect(big[3].at, near(DateTime.utc(2027, 2, 20, 23, 23)));
    expect(big.map((t) => t.isEclipse), [false, false, true, true]);
    expect(big.map((t) => t.sign), ['Oğlak', 'Aslan', 'Kova', 'Başak']);
  });

  test('phases follow each other, whatever hour the month starts at', () {
    final turns = turnsBetween(DateTime(2026, 12, 3, 7), DateTime(2028));
    for (var i = 1; i < turns.length; i++) {
      expect(turns[i].phase.index, (turns[i - 1].phase.index + 1) % 4);
      final gap = turns[i].at.difference(turns[i - 1].at).inHours;
      expect(gap, inInclusiveRange(6 * 24, 9 * 24));
    }
  });

  test('a day knows its sign, its move and its pause', () {
    for (var i = 0; i < 120; i++) {
      final day = DateTime(2027, 1, 1 + i);
      final moon = MoonDay(day);
      final next = DateTime(2027, 1, 2 + i);
      expect(moonSignAt(next), moon.move?.sign ?? moon.sign);
      if (moon.move case final move?) {
        expect(moon.pause!.to, move.at);
      }
      if (moon.pause case final pause?) {
        expect(pause.from.isBefore(pause.to), isTrue);
        expect(pause.from.isBefore(next), isTrue);
        expect(moonSignAt(pause.from), moon.sign);
      }
    }
  });

  test('the words follow the rules, twelve for each house', () {
    for (final texts in [freshHouses, fullHouses]) {
      expect(texts.toSet(), hasLength(12));
    }
    for (final text in [
      ...freshHouses,
      ...fullHouses,
      freshWords,
      fullWords,
      quarterWords,
      eclipseWords,
      pauseWords,
    ]) {
      expect(isBanned(text), isFalse, reason: text);
    }
  });
}
