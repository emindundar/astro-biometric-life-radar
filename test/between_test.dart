import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/two/between.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;
import 'two_test.dart' show me;

double apart(Planet a, DateTime at, Planet b, DateTime then) =>
    (180 -
            ((LifeSky.placeOf(a, at) - LifeSky.placeOf(b, then)) % 360 - 180)
                .abs())
        .abs();

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  Two two(int i, [int? minutes]) => Two(
    me,
    Person(
      'Ece',
      DateTime(1985, 1, 1 + i * 11),
      minutes: minutes,
      city: istanbul,
    ),
  );

  test('every bond is a real angle between the two births', () {
    for (var i = 0; i < 300; i++) {
      final pair = two(i, 600);
      for (final bond in bondsOf(pair)) {
        final far = apart(
          bond.mine,
          me.utc,
          bond.theirs,
          pair.person.birth.utc,
        );
        expect((far - bond.angle).abs(), lessThanOrEqualTo(5.01));
      }
    }
  });

  test('without an hour only what holds all day is told', () {
    for (var i = 0; i < 150; i++) {
      final open = {
        for (final b in bondsOf(two(i))) (b.mine, b.theirs, b.angle),
      };
      for (final minutes in [0, 500, 1000, 1439]) {
        final then = {
          for (final b in bondsOf(two(i, minutes))) (b.mine, b.theirs, b.angle),
        };
        expect(then.containsAll(open), isTrue, reason: '$i $minutes');
      }
    }
  });

  test('the signs told above are not told again', () {
    for (var i = 0; i < 300; i++) {
      for (final bond in bondsOf(two(i, 600))) {
        expect(['sun/sun', 'moon/moon'], isNot(contains(bondKey(bond))));
      }
    }
  });

  test('most pairs have something to read, never the same words twice', () {
    var empty = 0;
    for (var i = 0; i < 300; i++) {
      final told = toldBonds(bondsOf(two(i)));
      if (told.isEmpty) empty++;
      expect(told.map(bondText).toSet(), hasLength(told.length));
    }
    expect(empty, lessThan(30));
  });

  test('every pair has two texts, and they follow the rules', () {
    expect(bondTexts, hasLength(13));
    final all = [for (final texts in bondTexts.values) ...texts];
    expect(all.toSet(), hasLength(26));
    for (final text in all) {
      expect(isBanned(text), isFalse, reason: text);
      expect(text, isNot(matches(RegExp('uyumsuz|uyumlu|puan|yüzde'))));
    }
  });
}
