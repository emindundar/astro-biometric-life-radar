import 'package:astro/src/features/daily/content.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/pocket/load.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  const low = Energy.low, mid = Energy.mid, high = Energy.high;

  test('sport is heavy, a bill is light: four points', () {
    expect(
      pointsOf(const [Job('Spor yaptım', high), Job('Fatura ödedim', low)]),
      4,
    );
    expect(pointsOf(const []), 0);
  });

  test('the same work weighs more on a tired day', () {
    expect(loadOf(4, low), Load.heavy);
    expect(loadOf(4, mid), Load.full);
    expect(loadOf(3, high), Load.full); // one heavy job is never "light"
  });

  test('one light job never makes a big day, a lot of work always does', () {
    for (final energy in Energy.values) {
      expect(loadOf(1, energy), Load.light);
      expect(loadOf(7, energy), Load.heavy);
      for (var points = 1; points < 12; points++) {
        expect(
          loadOf(points + 1, energy).index,
          greaterThanOrEqualTo(loadOf(points, energy).index),
        );
      }
    }
  });

  test('every house has its own words for every day, short and allowed', () {
    expect(restTexts, hasLength(12));
    final all = <String>[];
    for (final house in restTexts) {
      expect(house, hasLength(Load.values.length));
      for (final pair in house) {
        expect(pair, hasLength(2));
        all.addAll(pair);
      }
    }
    expect(all.toSet(), hasLength(all.length));
    expect(
      all.toSet().intersection(
        adviceTexts.expand((h) => h).expand((e) => e).toSet(),
      ),
      isEmpty,
    );
    for (final text in all) {
      expect(isBanned(text), isFalse, reason: text);
      expect(text.length, lessThanOrEqualTo(100), reason: text);
    }
  });

  test('two days in the same house do not say the same', () {
    expect(
      restFor(4, Load.heavy, DateTime(2026, 12, 23)),
      isNot(restFor(4, Load.heavy, DateTime(2026, 12, 24))),
    );
  });
}
