import 'dart:io';

import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/reading_texts.dart';
import 'package:astro/src/features/stars/week.dart';
import 'package:astro/src/features/stars/week_texts.dart';
import 'package:astro/src/features/stars/today_texts.dart';
import 'package:astro/src/features/year/sky_year.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');

Natal born(int year, int month, int day, [int? minutes]) => Natal(
  BirthData(date: DateTime(year, month, day), minutes: minutes, city: istanbul),
);

void main() {
  final timed = born(1995, 4, 10, 14 * 60);
  final untimed = born(1995, 4, 10);

  final sentences = [
    for (final day in quietDays) ...[day.title, day.text],
    ...retroTexts.values,
    for (final flows in titles.values)
      for (final titles in flows) ...titles,
    for (final flows in moonTitles.values)
      for (final titles in flows) ...titles,
    for (final flows in moonMeetings.values)
      for (final texts in flows) ...texts,
    for (final points in meetings.values)
      for (final flows in points) ...flows,
    for (final days in moonDays.values) ...days,
    for (final flows in dayPlans.values)
      for (final plans in flows) ...plans,
    for (final plans in housePlans) ...plans,
    ...loveTexts,
    ...workTexts,
    ...driveTexts,
    for (final t in signTexts.values) ...[
      t.core,
      t.gift,
      t.knot,
      ...t.energy,
      t.moon,
      t.rising,
      t.mercury,
      t.venus,
      t.mars,
    ],
  ];

  test('every sign, planet and meeting has its words, none repeated', () {
    expect(quietDays, hasLength(24));
    expect(signTexts.keys, signs);
    expect(moonDays.keys, signs);
    expect(moonDays.values.map((days) => days.length), everyElement(4));
    for (final texts in [loveTexts, workTexts, driveTexts]) {
      expect(texts, hasLength(12));
    }
    expect(signTexts.values.map((t) => t.energy.length), everyElement(3));
    expect(moonMeetings.keys, Point.values);
    expect({Mover.moon, ...titles.keys}, Mover.values.toSet());
    for (final point in Point.values) {
      for (final flow in Flow.values) {
        expect(moonTitles[point]![flow.index], hasLength(4));
        expect(moonMeetings[point]![flow.index], hasLength(4));
      }
    }
    for (final points in meetings.values) {
      expect(points, hasLength(Point.values.length));
      expect(points.map((flows) => flows.length), everyElement(2));
    }
    expect(sentences.toSet(), hasLength(sentences.length));
  });

  test('no word breaks the content rules', () {
    for (final s in sentences) {
      expect(isBanned(s), isFalse, reason: s);
      expect(s.contains('olacak'), isFalse, reason: s);
      expect(s.length, lessThanOrEqualTo(230), reason: s);
    }
  });

  test('the Sun comes home on the birthday', () {
    final meeting = Reading(timed, DateTime(2027, 4, 10)).meeting!;
    expect(
      (meeting.mover, meeting.point, meeting.angle),
      (Mover.sun, Point.sun, 0),
    );
  });

  test('Mercury runs backwards on the published days', () {
    expect(Reading(timed, DateTime(2027, 2, 8)).retros[Mover.mercury], isNull);
    expect(
      Reading(timed, DateTime(2027, 2, 15)).retros[Mover.mercury],
      DateTime(2027, 3, 3),
    );
    expect(
      Reading(timed, DateTime(2027, 6, 20)).retros[Mover.mercury],
      DateTime(2027, 7, 4),
    );
  });

  test('the week ahead shows the same touch each morning will tell', () {
    for (final natal in [timed, untimed]) {
      for (var i = 0; i < 120; i++) {
        final today = DateTime(2026, 12, 28 + i, 23, 30);
        final week = Week(natal, today);
        expect(week.days, hasLength(7));
        final next = Week(natal, DateTime(2026, 12, 29 + i));
        for (var j = 1; j < 7; j++) {
          expect(week.days[j].plan, next.days[j - 1].plan, reason: '$today');
          expect(week.days[j].plan, isNot(week.days[j - 1].plan));
        }
        for (final (j, day) in week.days.indexed) {
          final morning = DateTime(today.year, today.month, today.day + 1 + j);
          expect(day.reading.day, morning);
          expect(day.reading.meeting, Reading(natal, morning).meeting);
          expect(File('assets/art/tab_${day.art}.webp').existsSync(), isTrue);
        }
        if (week.standout case final best?) {
          final rank = week.days[best].reading.meeting!.mover.index;
          expect(rank, greaterThan(Mover.moon.index));
        }
      }
    }
  });

  test('the new moon stands on its own day in the week', () {
    final week = Week(timed, DateTime(2027, 1, 4));
    final turns = [
      for (final day in week.days)
        if (day.moon.turn case final turn?) (day.reading.day.day, turn.phase),
    ];
    expect(turns, [(7, Phase.fresh)]);
    final late = Week(timed, DateTime(2027, 2, 18));
    for (final day in late.days) {
      final moon = MoonDay(day.reading.day);
      expect(day.moon.fullTonight, moon.fullTonight);
      expect(day.moon.shownSign, moon.shownSign);
    }
  });

  test('the words of the day are not the words of the day before', () {
    for (final natal in [timed, untimed, born(1988, 11, 23, 400)]) {
      String moonWords(Reading reading) =>
          reading.moon.split('. ').skip(1).join('. ');
      for (var i = 0; i < 400; i++) {
        final now = Reading(natal, DateTime(2027, 1, 1 + i));
        final next = Reading(natal, DateTime(2027, 1, 2 + i));
        expect(moonWords(now), isNot(moonWords(next)), reason: '${now.day}');
        expect(now.title, isNot(next.title), reason: '${now.day}');
        expect(now.text, isNot(next.text), reason: '${now.day}');
      }
    }
  });

  test('love, work and energy have a new word every day', () {
    for (final natal in [timed, untimed]) {
      final seen = [<String>{}, <String>{}, <String>{}];
      for (var i = 0; i < 400; i++) {
        final now = Reading(natal, DateTime(2027, 1, 1 + i)).areas;
        final next = Reading(natal, DateTime(2027, 1, 2 + i)).areas;
        for (var a = 0; a < 3; a++) {
          expect(now[a].today, isNot(next[a].today), reason: '$i');
          if (i < 27) seen[a].add(now[a].today);
        }
      }
      for (final words in seen) {
        expect(words.length, greaterThan(20));
      }
    }
  });

  test('the words do not come back with the next round of the Moon', () {
    var same = 0;
    for (var i = 0; i < 365; i++) {
      final now = Reading(timed, DateTime(2027, 1, 1 + i)).areas.first;
      final then = Reading(timed, DateTime(2027, 1, 28 + i)).areas.first;
      if (now.today == then.today) same++;
    }
    expect(same, lessThan(40));
  });

  test('the eve names the very meeting the next day tells', () {
    for (final natal in [timed, untimed]) {
      for (var i = 0; i < 400; i++) {
        final next = Reading(natal, DateTime(2027, 1, 1 + i));
        final meeting = next.meeting;
        expect(next.onTheEve, startsWith('Yarın '));
        expect(isBanned(next.onTheEve), isFalse);
        expect(
          next.onTheEve.contains('kayabilir'),
          meeting != null && !natal.isTimed,
        );
        expect(
          next.onTheEve,
          contains(
            meeting == null
                ? next.moonSign
                : '${moverNames[meeting.mover]}, doğduğun andaki '
                      '${pointNames[meeting.point]}',
          ),
        );
      }
    }
  });

  test('the words of the day follow the rules', () {
    for (final texts in [loveToday, workToday, driveToday]) {
      expect(texts, hasLength(12));
      expect(texts.map((t) => t.length).toSet(), {3});
      final all = [for (final pair in texts) ...pair];
      expect(all.toSet(), hasLength(36));
      for (final text in all) {
        expect(isBanned(text), isFalse, reason: text);
      }
    }
  });

  test('Venus and Mars are told too, on the days of the year page', () {
    final mars = Reading(timed, DateTime(2027, 1, 20)).retros;
    expect(mars.keys, [Mover.mars]);
    expect(Reading(timed, DateTime(2026, 11, 1)).retros, contains(Mover.venus));
    final year = SkyYear(timed.birth, 2027);
    for (final retro in year.retros) {
      final mover = Mover.values.byName(retro.planet.name);
      bool on(DateTime day) => Reading(timed, day).retros.containsKey(mover);
      expect(on(retro.from), isTrue, reason: '$retro');
      expect(on(DateUtils.addDaysToDate(retro.from, -1)), isFalse);
      expect(on(DateUtils.addDaysToDate(retro.to, -1)), isTrue);
      expect(on(DateUtils.addDaysToDate(retro.to, 1)), isFalse);
      expect(Reading(timed, retro.from).retros[mover], retro.to);
    }
  });

  test('without a birth hour the Moon and rising sign stay out', () {
    expect(untimed.points.keys, isNot(contains(Point.moon)));
    expect(untimed.points.keys, isNot(contains(Point.rising)));
    expect(untimed.signAt(Point.rising), isNull);
    expect(untimed.sun, 'Koç');
    expect(born(1995, 4, 20).sun, isNull);
  });

  test('without a birth hour slow planets and houses are not overstated', () {
    for (var i = 0; i < 365; i++) {
      final reading = Reading(untimed, DateTime(2027, 1, 1 + i));
      expect(reading.meeting?.mover, isNot(Mover.saturn));
      expect(reading.meeting?.mover, isNot(Mover.jupiter));
      expect(reading.why, isNot(contains('haritanın')));
    }
    expect(born(1995, 4, 20).chart.sunIsSure, isFalse);
    expect(untimed.chart.sunIsSure, isTrue);
  });

  test('a Moon on the move is told as moving', () {
    final words = [
      for (var i = 0; i < 28; i++)
        Reading(timed, DateTime(2027, 1, 1 + i)).moon,
    ];
    expect(
      words.where((w) => w.contains('burcuna geçiyor')).length,
      inInclusiveRange(10, 14),
    );
  });

  test('two people of the same sign rarely read the same words', () {
    final other = born(1994, 4, 3, 7 * 60 + 20);
    expect(other.sun, timed.sun);
    var same = 0;
    for (var i = 0; i < 200; i++) {
      final day = DateTime(2027, 1, 1 + i);
      if (Reading(timed, day).text == Reading(other, day).text) same++;
    }
    expect(same, lessThan(30));
  });

  test('the words change from day to day all year', () {
    for (final natal in [timed, untimed]) {
      var stuck = 0;
      final seen = <String>{};
      for (var i = 0; i < 365; i++) {
        final today = Reading(natal, DateTime(2027, 1, 1 + i));
        final next = Reading(natal, DateTime(2027, 1, 2 + i));
        if (today.text == next.text) stuck++;
        seen.add(today.text);
      }
      printOnFailure('stuck $stuck seen ${seen.length}');
      expect(stuck, lessThan(15));
      expect(seen.length, greaterThan(50));
    }
  });

  test('energy speaks in the voice of the sign', () {
    final reading = Reading(timed, DateTime(2027, 1, 5));
    expect(reading.forEnergy(Energy.low), signTexts['Koç']!.energy[0]);
  });
}
