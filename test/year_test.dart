import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/year/sky_year.dart';
import 'package:astro/src/features/year/year_card.dart';
import 'package:astro/src/features/year/year_texts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final birth = BirthData(
    date: DateTime(1995, 6, 10),
    minutes: 600,
    city: cities.firstWhere((c) => c.name == 'İstanbul'),
  );
  final year = SkyYear(birth, 2027);

  test('December already shows the coming year', () {
    expect(yearShownOn(DateTime(2026, 11, 30)), 2026);
    expect(yearShownOn(DateTime(2026, 12)), 2027);
    expect(yearShownOn(DateTime(2027)), 2027);
  });

  test('stays fill the year without a gap', () {
    for (final stays in [year.jupiter, year.saturn]) {
      expect(stays.first.from, DateTime(2027));
      expect(stays.last.to, DateTime(2028));
      for (var i = 1; i < stays.length; i++) {
        expect(stays[i].from, stays[i - 1].to);
        expect(stays[i].house, isNot(stays[i - 1].house));
      }
    }
  });

  test('a house is entered on the day its cusp is touched', () {
    final early = BirthData(
      date: DateTime(1979, 10, 12),
      minutes: 216,
      city: birth.city,
    );
    final first = SkyYear(early, 2027).jupiter.firstWhere((s) => s.house == 1);
    final touched = LifeSky(early).datesOf(
      const Touch(Planet.jupiter, Planet.rising, 0),
      DateTime(2027),
      DateTime(2028),
    );
    expect(touched, contains(first.from));
  });

  test('the famous returns come before any other touch', () {
    for (final mark in const [
      Touch(Planet.saturn, Planet.saturn, 0),
      Touch(Planet.uranus, Planet.uranus, 180),
      Touch(Planet.jupiter, Planet.jupiter, 0),
    ]) {
      final sky = LifeSky(birth);
      final day = sky.datesOf(mark, DateTime(2000), DateTime(2060)).first;
      final rare = SkyYear(birth, day.year).rare!;
      expect(isMilestone(rare.found.touch), isTrue);
      if (mark.mover == Planet.saturn) expect(rare.found.touch, mark);
    }
  });

  test('eclipses and retrogrades fall on their published days', () {
    expect(
      [for (final turn in year.eclipses) dayKey(turn.at.toUtc())],
      ['2027-02-06', '2027-02-20', '2027-07-18', '2027-08-02', '2027-08-17'],
    );
    final mercury = [
      for (final retro in year.retros)
        if (retro.planet == Planet.mercury) (retro.from, retro.to),
    ];
    final published = [
      (DateTime(2027, 2, 9), DateTime(2027, 3, 3)),
      (DateTime(2027, 6, 10), DateTime(2027, 7, 4)),
      (DateTime(2027, 10, 7), DateTime(2027, 10, 28)),
    ];
    expect(mercury, hasLength(3));
    for (final (i, (from, to)) in published.indexed) {
      expect(mercury[i].$1.difference(from).inDays.abs(), lessThan(2));
      expect(mercury[i].$2.difference(to).inDays.abs(), lessThan(2));
    }
    expect(year.retros.map((r) => r.planet), isNot(contains(Planet.venus)));
  });

  test('a retrograde over new year is told whole', () {
    for (var y = 2020; y < 2035; y++) {
      for (final (:planet, :from, :to, house: _, isOneHouse: _) in SkyYear(
        birth,
        y,
      ).retros) {
        expect(
          to.difference(from).inDays,
          inInclusiveRange(18, 85),
          reason: '$planet $y',
        );
      }
    }
  });

  test('the slow touches of the year are all there', () {
    final sky = LifeSky(birth);
    final found = {for (final (:touch, :days) in year.touches) touch: days};
    for (final mover in sky.movers.where((p) => p.isSlow)) {
      for (final point in sky.points.keys) {
        for (final angle in angles) {
          final touch = Touch(mover, point, angle);
          expect(
            found[touch] ?? const <DateTime>[],
            sky.datesOf(touch, DateTime(2027), DateTime(2028)),
            reason: touch.key,
          );
        }
      }
    }
    expect(found, isNotEmpty);
  });

  test('the rare touch says truly when it was last exact', () {
    final sky = LifeSky(birth);
    for (var y = 2026; y < 2032; y++) {
      final rare = SkyYear(birth, y).rare!;
      final past = sky.datesOf(rare.found.touch, sky.span.$1, DateTime(y));
      if (!rare.found.touch.isReturn) expect(rare.before, past.lastOrNull);
      expect(rare.found.days.every((day) => day.year == y), isTrue);
    }
  });

  test(
    'the Sun comes back to its birth place within a day of the birthday',
    () {
      for (var y = 2020; y < 2035; y++) {
        final back = SkyYear(birth, y).sunBack!;
        final away = back.difference(DateTime(y, 6, 10, 10)).inHours.abs();
        expect(away, lessThan(30), reason: '$back');
        final miss = sunLongitude(back.toUtc()) - sunLongitude(birth.utc);
        expect(miss.abs(), lessThan(0.0001));
      }
      final ahead = SkyYear(birth, 2027).sunBack!;
      final then = SkyYear(birth, 2026).sunBack!;
      expect(ahead.difference(then).inMinutes / 1440, closeTo(365.242, 0.02));
    },
  );

  test('without the hour no slow touch is claimed', () {
    final open = SkyYear(BirthData(date: birth.date, city: birth.city), 2027);
    expect(open.touches, isEmpty);
    expect(open.rare, isNull);
    expect(open.sunBack, isNull);
    expect(open.jupiter, isNotEmpty);
  });

  test('the words follow the rules', () {
    for (final texts in [growTexts, effortTexts]) {
      expect(texts.toSet(), hasLength(12));
      for (final text in texts) {
        expect(isBanned(text), isFalse, reason: text);
      }
    }
  });

  test('the shared picture speaks in the first person', () {
    expect(myHouses.toSet(), hasLength(12));
    for (final text in myHouses) {
      expect(isBanned(text), isFalse, reason: text);
      expect(text, isNot(matches(RegExp('(din|rin|lerin|ların|dün)( |\$)'))));
    }
  });

  testWidgets('the picture of the year is drawn', (tester) async {
    final png = (await tester.runAsync(() => drawYearCard(year)))!;
    expect(png.length, greaterThan(50000));
  });
}
