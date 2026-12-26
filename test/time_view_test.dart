import 'dart:math';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/time/time_screens.dart';
import 'package:astro/src/features/time/time_view.dart';
import 'package:astro/src/features/time/time_wheel.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/time/traces.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 12, 26, 9);
  late ProviderContainer box;

  Future<void> open(
    WidgetTester tester, {
    int? minutes = 750,
    double scale = 1,
    Size size = const Size(390, 844),
    List<Trace> traces = const [],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(box.dispose);
    await box
        .read(appStateProvider.notifier)
        .saveBirth(
          BirthData(
            date: DateTime(1990, 1, 15),
            minutes: minutes,
            city: cities.first,
          ),
        );
    for (final trace in traces) {
      await box.read(tracesProvider.notifier).leave(trace.text, trace.date);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: const [Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: astroTheme(Brightness.light, Mood.day),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: StepScreen(
              step: 0,
              energy: Energy.low,
              body: TimeView(now: now),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  TimeWheel wheel(WidgetTester tester) =>
      tester.widget<TimeWheel>(find.byType(TimeWheel));

  Offset onRing(WidgetTester tester, double dx, double dy) {
    final centre = tester.getCenter(find.byType(TimeWheel));
    return centre + Offset(dx, dy);
  }

  Future<void> hold(WidgetTester tester, String planet) async {
    await tester.ensureVisible(find.text(planet));
    await tester.tap(find.text(planet));
    await tester.pumpAndSettle();
  }

  testWidgets('turning the wheel turns time, further with a slower planet', (
    tester,
  ) async {
    await open(tester);
    Future<int> turned(String planet) async {
      await hold(tester, planet);
      final before = wheel(tester).at;
      final centre = tester.getCenter(find.byType(TimeWheel));
      wheel(tester).onTurn(40);
      await tester.pump();
      expect(centre, tester.getCenter(find.byType(TimeWheel)));
      return wheel(tester).at.difference(before).inDays;
    }

    expect(await turned('Güneş'), closeTo(40, 1));
    expect(await turned('Satürn'), closeTo(1195, 5));
  });

  testWidgets('a finger on the ring moves time and lands on a real touch', (
    tester,
  ) async {
    await open(tester);
    final finger = await tester.startGesture(onRing(tester, 0, -150));
    for (var i = 1; i <= 10; i++) {
      await finger.moveTo(onRing(tester, -12.0 * i, -150 + 4.0 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(wheel(tester).at.isAfter(now), isTrue);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('Bugüne dön'), findsOneWidget);
    await tester.ensureVisible(find.text('Bugüne dön'));
    await tester.tap(find.text('Bugüne dön'));
    await tester.pumpAndSettle();
    expect(dayKey(wheel(tester).at), '2026-12-26');
  });

  testWidgets('time turns exactly as far as the finger does', (tester) async {
    await open(tester);
    await tester.startGesture(onRing(tester, 150, 0)).then((finger) async {
      for (var i = 1; i <= 18; i++) {
        await finger.moveTo(
          tester.getCenter(find.byType(TimeWheel)) +
              Offset.fromDirection(-i * 5 * pi / 180, 150),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      final degrees =
          wheel(tester).at.difference(now).inDays /
          wheel(tester).held.round *
          360;
      expect(degrees, closeTo(90, 2));
      await finger.up();
    });
    await tester.pumpAndSettle();
  });

  testWidgets('the arrows find the touches one by one, both ways', (
    tester,
  ) async {
    await open(tester);
    await hold(tester, 'Mars');
    final sky = box.read(lifeSkyProvider)!;
    final next = find.byTooltip('Sonraki Mars dokunuşu');
    for (var i = 0; i < 3; i++) {
      final before = wheel(tester).at;
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      final day = wheel(tester).at;
      expect(day.isAfter(before), isTrue);
      expect(sky.nearest(Planet.mars, day)!.miss.abs(), lessThan(1));
    }
    final there = wheel(tester).at;
    await tester.tap(find.byTooltip('Önceki Mars dokunuşu'));
    await tester.pumpAndSettle();
    expect(wheel(tester).at.isBefore(there), isTrue);
  });

  testWidgets('time stops at birth and at a hundred', (tester) async {
    await open(tester);
    await hold(tester, 'Plüton');
    wheel(tester).onTurn(-300);
    await tester.pump();
    expect(wheel(tester).at, DateTime(1990, 1, 15, 12));
    wheel(tester).onTurn(350);
    wheel(tester).onTurn(350);
    await tester.pump();
    expect(wheel(tester).at, DateTime(2090, 1, 15, 12));
  });

  testWidgets('a touch opens its days and a day turns the wheel there', (
    tester,
  ) async {
    await open(tester);
    final touch = wheel(tester).touches.first.touch;
    final row = find.byIcon(Icons.chevron_right_rounded).at(1);
    await tester.ensureVisible(row);
    await tester.tapAt(tester.getCenter(row) - const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.byType(TouchScreen), findsOneWidget);
    expect(tester.widget<TouchScreen>(find.byType(TouchScreen)).touch, touch);
    final day = find.descendant(
      of: find.byType(Panel),
      matching: find.byType(TextButton),
    );
    await tester.ensureVisible(day.first);
    await tester.tap(day.first);
    await tester.pumpAndSettle();
    expect(find.byType(TouchScreen), findsNothing);
    expect(wheel(tester).held, touch.mover);
    expect(dayKey(wheel(tester).at), isNot('2026-12-26'));
  });

  testWidgets('a trace is left, found again, removed and put back', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(find.text('Bugüne iz bırak'));
    await tester.tap(find.text('Bugüne iz bırak'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Denize girdim  ');
    await tester.pump();
    await tester.tap(find.text('İzi bırak'));
    await tester.pumpAndSettle();
    expect(find.text('Denize girdim'), findsOneWidget);
    expect(box.read(tracesProvider).single.day, '2026-12-26');
    final remove = find.byTooltip('İzi sil: Denize girdim');
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(box.read(tracesProvider), isEmpty);
    await tester.ensureVisible(find.text('Geri al'));
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(find.text('Denize girdim'), findsOneWidget);
  });

  testWidgets('a day ahead says what nobody can compute', (tester) async {
    await open(tester);
    expect(find.textContaining('Bu gün daha gelmedi'), findsNothing);
    await tester.tap(find.byTooltip('Sonraki Güneş dokunuşu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bu gün daha gelmedi'), findsOneWidget);
  });

  testWidgets('losing the hour lets go of a planet that is gone', (
    tester,
  ) async {
    await open(tester);
    await hold(tester, 'Satürn');
    await box
        .read(appStateProvider.notifier)
        .saveBirth(BirthData(date: DateTime(2000, 5, 2), city: cities.first));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(wheel(tester).held, Planet.sun);
  });

  testWidgets('touching a planet picks it and leaves time alone', (
    tester,
  ) async {
    await open(tester);
    final before = wheel(tester).at;
    for (final planet in ['neptune', 'pluto', 'uranus']) {
      final toy = find.descendant(
        of: find.byType(TimeWheel),
        matching: find.byWidgetPredicate(
          (w) => w is Art && w.name == 'tab_$planet' && w.size > 25,
        ),
      );
      await tester.tapAt(tester.getCenter(toy));
      await tester.pumpAndSettle();
      expect(wheel(tester).held.name, planet);
      expect(wheel(tester).at, before);
    }
  });

  testWidgets('two quick taps on the arrow pass two touches', (tester) async {
    await open(tester);
    final sky = box.read(lifeSkyProvider)!;
    final one = sky.nextFrom(Planet.sun, now)!;
    final two = sky.nextFrom(Planet.sun, one)!;
    final next = find.byTooltip('Sonraki Güneş dokunuşu');
    await tester.tap(next);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(dayKey(wheel(tester).at), dayKey(two));
  });

  testWidgets('a trace far down brings the wheel back into view', (
    tester,
  ) async {
    await open(
      tester,
      size: const Size(360, 640),
      traces: const [Trace('Yeni ev', '2019-03-12')],
    );
    await tester.ensureVisible(find.text('Yeni ev'));
    await tester.tap(find.text('Yeni ev'));
    await tester.pumpAndSettle();
    expect(dayKey(wheel(tester).at), '2019-03-12');
    expect(find.byType(TimeWheel).hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.byType(TimeWheel)).dy, greaterThan(0));
  });

  testWidgets('no trace can be left on a day that has not come', (
    tester,
  ) async {
    await open(tester);
    wheel(tester).onTurn(60);
    await tester.pumpAndSettle();
    expect(find.textContaining('iz bırak'), findsNWidgets(1));
    expect(find.text('Bu güne iz bırak'), findsNothing);
  });

  testWidgets('without the hour it says what is missing and why', (
    tester,
  ) async {
    await open(tester, minutes: null);
    expect(find.text('Satürn'), findsNothing);
    expect(find.text('Doğum saatimi ekle'), findsOneWidget);
    expect(wheel(tester).sky.points.keys, isNot(contains(Planet.rising)));
  });

  testWidgets('the chosen day opens from the date', (tester) async {
    await open(tester);
    await tester.tap(find.textContaining('26 Ara 2026'));
    await tester.pumpAndSettle();
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2012, 9, 3));
    await tester.pump();
    await tester.tap(find.textContaining(', git'));
    await tester.pumpAndSettle();
    expect(dayKey(wheel(tester).at), '2012-09-03');
  });

  testWidgets('it holds on small phones and with large text', (tester) async {
    for (final size in const [Size(320, 568), Size(390, 844)]) {
      for (final scale in [1.0, 2.0]) {
        await open(
          tester,
          size: size,
          scale: scale,
          traces: const [
            Trace(
              'Çok uzun bir cümleyle anlatılmış bir günün izi burada',
              '2019-03-12',
            ),
          ],
        );
        expect(tester.takeException(), isNull, reason: '$size $scale');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
