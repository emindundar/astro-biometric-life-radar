import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/sky/figures.dart';
import 'package:astro/src/features/sky/sky.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

Map<String, DayEntry> answered(int count, {int every = 1}) => {
  for (var i = 0; i < count; i++)
    dayKey(DateTime(2027, 1, 1 + i * every)): const DayEntry(Energy.mid, true),
};

void main() {
  test('an empty sky has a picture to start', () {
    expect(skyOf({}).single.stars, isEmpty);
  });

  test('seven answers complete a picture, the eighth starts the next', () {
    expect(skyOf(answered(6)).single.missing, 1);
    expect(skyOf(answered(7)).single.isComplete, isTrue);
    final pages = skyOf(answered(8));
    expect(pages, hasLength(2));
    expect(pages.last.stars, hasLength(1));
    expect(pages.last.figure, isNot(pages.first.figure));
  });

  test('missed days cost nothing', () {
    expect(skyOf(answered(7, every: 9)).single.isComplete, isTrue);
  });

  test('a card without an answer is not a star yet', () {
    final days = {...answered(2), '2027-02-01': const DayEntry(Energy.low)};
    expect(skyOf(days).single.stars, hasLength(2));
  });

  test('stars follow the calendar, not the order they were saved', () {
    final days = {
      '2027-01-02': const DayEntry(Energy.low, true),
      '2027-01-01': const DayEntry(Energy.high, false),
    };
    expect(skyOf(days).single.stars.map((s) => s.energy), [
      Energy.high,
      Energy.low,
    ]);
  });

  test('after the last picture the first one comes back', () {
    final pages = skyOf(answered(figures.length * starsPerFigure + 1));
    expect(pages.last.figure, figures.first);
  });

  test('every picture is drawable and every text allowed', () {
    expect(figures.map((f) => f.name).toSet(), hasLength(figures.length));
    for (final f in figures) {
      expect(f.points, hasLength(starsPerFigure), reason: f.name);
      for (final (a, b) in f.edges) {
        expect(a, isNot(b), reason: f.name);
        expect([a, b].every((i) => i >= 0 && i < starsPerFigure), isTrue);
      }
      for (final p in f.points) {
        expect(p.dx >= 5 && p.dx <= 95 && p.dy >= 5 && p.dy <= 95, isTrue);
      }
      for (var i = 0; i < starsPerFigure; i++) {
        for (var j = 0; j < i; j++) {
          // Two stars must be far enough apart to touch one of them.
          expect(
            (f.points[i] - f.points[j]).distance,
            greaterThan(12),
            reason: '${f.name} $i $j',
          );
        }
      }
      expect(isBanned(f.name) || isBanned(f.line), isFalse, reason: f.line);
      expect(f.line.length, lessThanOrEqualTo(60));
    }
  });
}
