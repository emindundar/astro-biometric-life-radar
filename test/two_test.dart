import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:astro/src/features/two/two_texts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

final me = BirthData(
  date: DateTime(1990, 1, 15),
  minutes: 750,
  city: cities.firstWhere((c) => c.name == 'İstanbul'),
);

void main() {
  test('a birth without a time names two signs where the sky changed', () {
    // The sun entered Aries on 21 March 1995 at 04:14 in Türkiye.
    final day = Signs.of(Person('A', DateTime(1995, 3, 21)));
    expect(day.suns, {'Balık', 'Koç'});
    expect(day.sun, isNull);
    Signs at(int minutes) =>
        Signs.of(Person('A', DateTime(1995, 3, 21), minutes: minutes));
    expect(at(3 * 60).sun, 'Balık');
    expect(at(6 * 60).sun, 'Koç');
  });

  test('nothing is told about a sign that is not known', () {
    for (var i = 0; i < 400; i++) {
      final person = Person('A', DateTime(1995, 1, 1 + i));
      final two = Two(me, person);
      expect(two.title == null, two.theirs.suns.length == 2);
      expect(two.gesture(DateTime(2026, 12, 23)) == null, two.title == null);
      expect(
        two.traits,
        hasLength(
          (two.theirs.sun == null ? 0 : 1) + (two.theirs.moon == null ? 0 : 1),
        ),
      );
    }
  });

  test('it is the same for both, whoever holds the phone', () {
    for (var i = 0; i < 366; i += 5) {
      final other = DateTime(1992, 1, 1 + i);
      final mine = Two(me, Person('A', other, minutes: 600));
      final theirs = Two(
        BirthData(date: other, minutes: 600, city: me.city),
        Person('B', me.date, minutes: me.minutes),
      );
      expect(mine.title, theirs.title);
      expect(mine.traits.map((t) => t.text), theirs.traits.map((t) => t.text));
    }
  });

  test('every pair has its own words', () {
    final titles = <String>{}, rhythms = <String>{}, moons = <String>{};
    for (var i = 0; i < 366; i++) {
      for (final month in [1, 2, 3, 4, 5, 6, 7, 8, 9]) {
        final two = Two(
          BirthData(
            date: DateTime(1990, month, 3 * month),
            minutes: 0,
            city: me.city,
          ),
          Person('A', DateTime(1992, 1, 1 + i), minutes: 600),
        );
        titles.add(two.title!.name);
        rhythms.add(two.traits[0].text);
        moons.add(two.traits[1].text);
        expect(two.traits[0].alike, two.traits[0].text.contains('ikiniz de'));
        expect(two.traits[1].alike, two.traits[1].text.contains('burçlarınız'));
      }
    }
    expect(titles, hasLength(10));
    expect(moons, hasLength(10));
    expect(rhythms, hasLength(6));
  });

  test('days are counted from the younger one, and the round day is right', () {
    final two = Two(me, Person('A', DateTime(1995, 6, 10)));
    expect(two.daysTogether(DateTime(1995, 6, 10)), 1);
    expect(two.daysTogether(DateTime(1995, 6, 11)), 2);
    final next = two.nextRound(DateTime(2026, 12, 23));
    expect(next.day, 12000);
    expect(two.daysTogether(next.date), next.day);
    expect(two.nextRound(next.date), next); // on the day itself, still today
  });

  test('three days in one house, three different gestures', () {
    for (final house in gestures) {
      expect(house.toSet(), hasLength(3));
    }
    final two = Two(me, Person('A', DateTime(1995, 6, 10), minutes: 0));
    for (var i = 0; i < 60; i++) {
      expect(
        two.gesture(DateTime(2027, 1, 1 + i))!.text,
        isNot(two.gesture(DateTime(2027, 1, 2 + i))!.text),
      );
    }
  });

  test('three people taking turns still meet every variant', () {
    final two = Two(me, Person('A', DateTime(1995, 6, 10), minutes: 0));
    final seen = {
      for (var i = 0; i < 3 * 365; i += 3)
        two.gesture(DateTime(2027, 1, 1 + i))!.text,
    };
    expect(seen, hasLength(36));
  });

  test('a birth abroad is read by the clocks there', () {
    final city = cities.firstWhere((c) => c.zone == 'America/New_York');
    // 04:14 in Türkiye was the evening before in New York.
    Signs on(int day) =>
        Signs.of(Person('A', DateTime(1995, 3, day), city: city));
    expect(on(20).sun, isNull);
    expect(on(21).sun, 'Koç');
  });

  test('the words keep the rules and judge nobody', () {
    final all = [
      for (final (:name, :line) in pairTitles) ...[name, line],
      ...rhythmTexts,
      ...moonTexts,
      ...gestures.expand((g) => g),
    ];
    expect(gestures, hasLength(12));
    for (final text in all) {
      expect(isBanned(text), isFalse, reason: text);
      expect(
        text.toLowerCase(),
        isNot(matches('uyumsuz|uyumlu|zıt|anlaşamaz|kavga|sorun|yanlış')),
        reason: text,
      );
      expect(text.length, lessThanOrEqualTo(110), reason: text);
    }
  });
}
