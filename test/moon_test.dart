import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/daily/occasion.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/moon/moon_texts.dart';
import 'package:astro/src/features/sky/sky_events.dart';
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
    expect(big.map((t) => t.eclipse), [null, null, Eclipse.sun, Eclipse.faint]);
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

  test('only a solar eclipse warns about the Sun', () {
    for (final MapEntry(key: kind, value: words) in eclipseWords.entries) {
      expect(words.contains('Güneş'), kind == Eclipse.sun);
    }
  });

  test('the sky calendar has no eclipse the Moon calendar leaves out', () {
    final city = cities.firstWhere((c) => c.name == 'İstanbul');
    for (var y = 2027; y < 2031; y++) {
      final marked = {
        for (final turn in turnsBetween(DateTime(y), DateTime(y + 1)))
          if (turn.eclipse case Eclipse.sun || Eclipse.moon) turn.at,
      };
      final seen = skyEvents(DateTime(y), city).where(
        (e) =>
            e.kind == SkyEventKind.sunEclipse ||
            e.kind == SkyEventKind.moonEclipse,
      );
      for (final event in seen) {
        expect(
          marked.any((at) => at.difference(event.at).inHours.abs() < 48),
          isTrue,
          reason: '${event.at}',
        );
      }
    }
  });

  test('the evening the reminder calls full is called full here too', () {
    for (var i = 0; i < 730; i++) {
      final noon = DateTime(2027, 1, 1 + i, 12);
      expect(
        MoonDay(noon).fullTonight != null,
        isFullMoon(noon),
        reason: '$noon',
      );
    }
  });

  test('a turn day shows the sign of the turn itself', () {
    for (final turn in turnsBetween(DateTime(2027), DateTime(2029))) {
      expect(MoonDay(turn.at).shownSign, turn.sign, reason: '${turn.at}');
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
      ...eclipseWords.values,
      pauseWords,
    ]) {
      expect(isBanned(text), isFalse, reason: text);
    }
  });
}
