import 'package:astro/src/features/ahead/month_ahead.dart';
import 'package:astro/src/features/ahead/month_ahead_screen.dart';
import 'package:astro/src/features/ahead/month_ahead_texts.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/week.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/year/sky_year.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  final timed = Natal(
    BirthData(date: DateTime(1995, 6, 10), minutes: 600, city: istanbul),
  );
  final untimed = Natal(BirthData(date: DateTime(1995, 6, 10), city: istanbul));

  test('the month begins with the same seven days as the week', () {
    final today = DateTime(2026, 12, 28, 23, 30);
    final week = Week(timed, today).days;
    final month = MonthAhead(timed, today).days;
    expect(month, hasLength(30));
    for (final (i, day) in week.indexed) {
      expect(month[i].reading.day, day.reading.day);
      expect(month[i].plan, day.plan);
    }
  });

  test('every marked day is inside the month and told by the year too', () {
    for (final natal in [timed, untimed]) {
      final year = SkyYear(natal.birth, 2027);
      for (var start = 0; start < 10; start++) {
        final month = MonthAhead(natal, DateTime(2027, 1, 1 + start * 30));
        final days = {for (final day in month.days) day.reading.day};
        for (final mark in month.marks) {
          expect(days, contains(mark.day));
          expect(markTitle(mark), isNotEmpty);
          if (mark.touch case final touch? when touch.mover.isSlow) {
            final told = year.touches.firstWhere((t) => t.touch == touch);
            expect(told.days, contains(mark.day));
          }
        }
        expect(
          month.marks.where((mark) => mark.turn != null),
          hasLength(greaterThanOrEqualTo(1)),
        );
        expect(month.sun.first.from, month.first);
        expect(month.sun.last.to, month.last);
      }
    }
  });

  test('the return of the Sun and the starred day are never hidden', () {
    for (var year = 1950; year < 2010; year += 4) {
      final natal = Natal(
        BirthData(
          date: DateTime(year, 1 + year % 12, 3 + year % 23),
          minutes: year % 24 * 60,
          city: istanbul,
        ),
      );
      final sky = LifeSky(natal.birth);
      for (var start = 0; start < 12; start++) {
        final today = DateTime(2027, 1, 1 + start * 30);
        final month = MonthAhead(natal, today);
        const back = Touch(Planet.sun, Planet.sun, 0);
        final touches = {for (final mark in month.marks) ?mark.touch};
        expect(
          touches.contains(back),
          sky
              .datesOf(back, month.first, month.last)
              .any((day) => day.isBefore(month.last)),
        );
        final week = Week(natal, today);
        if (week.standout case final at?) {
          expect(
            month.marksOn(week.days[at].reading.day).map((m) => m.touch),
            contains(isNotNull),
          );
        }
      }
    }
  });

  test('what changes on the first and the last day is still told', () {
    final all = retrosBetween(
      timed,
      Planet.mercury,
      DateTime(2027),
      DateTime(2028),
    );
    final end = all.first.to;
    final sameDay = retrosBetween(
      timed,
      Planet.mercury,
      end,
      DateTime(end.year, end.month, end.day + 30),
    );
    expect(sameDay.first.to, end);

    final year = SkyYear(timed.birth, 2027).staysOf(Planet.sun);
    final entry = year[1].from;
    final stays = staysBetween(
      timed,
      Planet.sun,
      DateTime(entry.year, entry.month, entry.day - 10),
      DateTime(entry.year, entry.month, entry.day + 1),
    );
    expect(stays.last.from, entry);
    expect(stays.last.house, year[1].house);
  });

  test('an eclipse is named', () {
    final month = MonthAhead(timed, DateTime(2027, 1, 20));
    final titles = [for (final mark in month.marks) markTitle(mark)];
    expect(titles, contains('Yeni ay, Güneş tutulması'));
  });

  test('without the birth hour no slow planet is promised', () {
    for (var start = 0; start < 12; start++) {
      final month = MonthAhead(untimed, DateTime(2027, 1, 1 + start * 30));
      for (final mark in month.marks) {
        expect(mark.touch?.mover.isSlow ?? false, isFalse);
        expect(mark.touch?.point, isNot(Planet.moon));
        expect(mark.touch?.point, isNot(Planet.rising));
      }
    }
  });

  test('retrograde ends in the month even if it began before', () {
    final all = retrosBetween(
      timed,
      Planet.mercury,
      DateTime(2027),
      DateTime(2028),
    );
    final retro = all.first;
    final month = MonthAhead(
      timed,
      DateTime(retro.to.year, retro.to.month, retro.to.day - 5),
    );
    final marks = month.marks.where((mark) => mark.retro != null).toList();
    expect(marks.map((mark) => mark.day), contains(retro.to));
    expect(
      markTitle(marks.firstWhere((mark) => mark.day == retro.to)),
      'Merkür retrosu bitiyor',
    );
  });

  test('the new and full moon stand on the day the Moon calendar says', () {
    final month = MonthAhead(timed, DateTime(2027, 1, 31));
    for (final mark in month.marks) {
      if (mark.turn case final turn?) {
        expect(turn.phase, anyOf(Phase.fresh, Phase.full));
        expect(MoonDay(mark.day).turn?.at, turn.at);
      }
    }
  });

  test('no theme promises or frightens', () {
    for (final (:title, :text) in monthThemes) {
      expect(isBanned('$title $text'), isFalse, reason: title);
    }
  });

  for (final (width, scale) in [(320.0, 2.0), (390.0, 1.0)]) {
    testWidgets('every day of the month opens, $width at $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(width, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final today = DateTime(2026, 12, 28);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData(extensions: const [Mood.day]),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: MonthAheadScreen(timed, today),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cells = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.selected != null,
      );
      expect(cells, findsNWidgets(30));
      final month = MonthAhead(timed, today);
      for (final i in [0, 9, 29]) {
        await tester.ensureVisible(cells.at(i));
        await tester.pumpAndSettle();
        await tester.tap(cells.at(i));
        await tester.pumpAndSettle();
        expect(find.text(month.days[i].plan), findsOneWidget);
      }
      final mark = month.marks.firstWhere((mark) => mark.touch != null);
      final i = month.days.indexWhere((d) => d.reading.day == mark.day);
      await tester.ensureVisible(cells.at(i));
      await tester.pumpAndSettle();
      await tester.tap(cells.at(i));
      await tester.pumpAndSettle();
      expect(find.text(markTitle(mark)), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
