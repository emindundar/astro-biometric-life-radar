import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/sleep/bedtime.dart';
import 'package:astro/src/features/sleep/sleep_screen.dart';
import 'package:astro/src/features/sleep/swing.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:astro/src/ui/voice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'heard.dart';

void main() {
  const frame = 1 / 60;

  List<Rock> run(Swing swing, double seconds) => [
    for (var t = 0.0; t < seconds; t += frame) ?swing.tick(frame),
  ];

  test('a few gentle pushes send Pilo to sleep in under a minute', () {
    final swing = Swing();
    var pushes = 0;
    while (!swing.isAsleep) {
      swing.push();
      pushes++;
      expect(run(swing, 4), isNot(contains(Rock.hasty)));
      expect(pushes, lessThan(15));
    }
    expect(pushes, greaterThan(2));
  });

  test('left alone the swing comes to rest and nobody falls asleep', () {
    final swing = Swing()..push();
    run(swing, 40);
    expect(swing.isAtRest, isTrue);
    expect(swing.isAsleep, isFalse);
  });

  test('shaking opens the eyes instead of closing them', () {
    final swing = Swing()..drowsy = 8;
    var right = true;
    final rocks = <Rock>[];
    for (var i = 0; i < 10; i++) {
      for (var step = 0; step < 6; step++) {
        final way = right ? 1 : -1;
        swing.hold(way * (-0.4 + 0.8 * step / 5));
        if (swing.tick(frame) case final rock?) rocks.add(rock);
      }
      right = !right;
    }
    expect(rocks, contains(Rock.hasty));
    expect(swing.drowsy, lessThan(8));
  });

  test('a slow hand is gentle even when the screen reports it in jumps', () {
    final swing = Swing();
    final rocks = <Rock>[];
    for (final at in [
      for (var i = 0; i < 4; i++) ...[0.1, 0.2, 0.3, 0.2, 0.1, 0.0, -0.1],
      for (var i = 0; i < 4; i++) ...[-0.2, -0.3, -0.2, -0.1, 0.0, 0.1, 0.2],
    ]) {
      swing.hold(at);
      rocks.addAll(run(swing, 0.2));
    }
    expect(rocks, isNotEmpty);
    expect(rocks, isNot(contains(Rock.hasty)));
  });

  test('the hand cannot turn the swing over', () {
    final swing = Swing()..hold(9);
    run(swing, 1);
    expect(swing.angle, closeTo(Swing.widest, 0.01));
    swing.letGo();
    for (var i = 0; i < 600; i++) {
      swing.tick(frame);
      expect(swing.angle.abs(), lessThan(0.5));
    }
  });

  test('mashing the button never throws Pilo over the star', () {
    for (final every in [0.05, 0.144, 0.176, 0.24, 0.3]) {
      final swing = Swing();
      for (var i = 0; i < 40; i++) {
        swing.push();
        for (var t = 0.0; t < every; t += frame) {
          expect(swing.tick(frame), isNot(Rock.hasty));
          expect(swing.angle.abs(), lessThan(0.7), reason: '$every');
        }
      }
      run(swing, 40);
      expect(swing.isAtRest, isTrue);
      expect(swing.angle, 0);
    }
  });

  test('any calm rhythm on the button works', () {
    for (final every in [0.5, 0.8, 1.0, 1.3, 1.6, 2.0, 2.6, 4.0]) {
      final swing = Swing();
      var seconds = 0.0;
      while (!swing.isAsleep && seconds < 60) {
        swing.push();
        run(swing, every);
        seconds += every;
      }
      expect(seconds, inInclusiveRange(10, 45), reason: '$every');
    }
  });

  test('a phone that stalls for a second does not throw Pilo off', () {
    final swing = Swing()..push();
    swing.tick(5);
    expect(swing.angle.abs(), lessThan(0.1));
  });

  test('the night belongs to the evening it began in', () {
    expect(nightOf(DateTime(2026, 12, 24, 23)), '2026-12-24');
    expect(nightOf(DateTime(2026, 12, 25, 2)), '2026-12-24');
    expect(nightOf(DateTime(2027, 1, 1, 9)), '2026-12-31');
    expect(isBedtime(DateTime(2026, 12, 24, 19, 59)), isFalse);
    expect(isBedtime(DateTime(2026, 12, 24, 20)), isTrue);
    expect(isBedtime(DateTime(2026, 12, 25, 5)), isFalse);
  });

  var now = DateTime(2026, 12, 24, 22);
  late ProviderContainer box;

  Future<void> show(
    WidgetTester tester, {
    bool still = false,
    double scale = 1,
  }) async {
    now = DateTime(2026, 12, 24, 22);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(box.dispose);
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: still,
            ),
            child: child!,
          ),
          home: const SleepScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the button alone puts Pilo to sleep, and the night is kept', (
    tester,
  ) async {
    await show(tester);
    expect(box.read(sleptProvider), isNull);
    for (var i = 0; i < 15 && box.read(sleptProvider) == null; i++) {
      await tester.tap(find.text('Salla'));
      await tester.pump();
      for (var j = 0; j < 100; j++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
    await tester.pumpAndSettle();
    expect(find.text('Pilo uyudu'), findsOneWidget);
    final slept = box.read(sleptProvider.notifier);
    expect(slept.isAsleep(DateTime(2026, 12, 25, 1)), isTrue);
    expect(slept.isAsleep(DateTime(2026, 12, 25, 21)), isFalse);
    expect(slept.sleptLastNight(DateTime(2026, 12, 25, 8)), isTrue);
    expect(slept.sleptLastNight(DateTime(2026, 12, 26, 8)), isFalse);
    await slept.forget();
    expect(box.read(prefsProvider).getString('slept'), isNull);
  });

  testWidgets('the swing follows the finger to the same side', (tester) async {
    await show(tester);
    final pilo = find.byWidgetPredicate(
      (w) => w is Art && w.name.startsWith('doze'),
    );
    final before = tester.getCenter(pilo).dx;
    final hand = await tester.startGesture(tester.getCenter(pilo));
    await hand.moveBy(const Offset(30, 0));
    await hand.moveBy(const Offset(30, 0));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.getCenter(pilo).dx, greaterThan(before + 10));
    await hand.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(pilo).dx, closeTo(before, 1));
  });

  testWidgets('a rocking finger plays the lullaby note by note', (
    tester,
  ) async {
    final heard = listen(tester);
    await show(tester);
    final pilo = find.byWidgetPredicate(
      (w) => w is Art && w.name.startsWith('doze'),
    );
    final hand = await tester.startGesture(tester.getCenter(pilo));
    await hand.moveBy(const Offset(30, 0));
    for (var rock = 0; rock < 6; rock++) {
      for (var i = 0; i < 60; i++) {
        await hand.moveBy(Offset(rock.isEven ? -1 : 1, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
    expect(heard, isNotEmpty);
    expect(heard, [
      for (final note in Sound.lullaby.take(heard.length)) note.name,
    ]);
    await hand.up();
    await tester.pumpAndSettle();
  });

  testWidgets('without motion the lullaby still plays', (tester) async {
    final heard = listen(tester);
    await show(tester, still: true);
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Salla'));
      await tester.pumpAndSettle();
    }
    expect(heard, hasLength(7));
    expect(heard.last, 'asleep');
  });

  testWidgets('a tap that comes just after sleep does not close the screen', (
    tester,
  ) async {
    await show(tester, still: true);
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Salla'));
      await tester.pump();
    }
    await tester.tap(find.byType(PushButton));
    await tester.pumpAndSettle();
    expect(find.text('Pilo uyudu'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('without motion a finger does not start the swing', (
    tester,
  ) async {
    await show(tester, still: true);
    final pilo = find.byWidgetPredicate((w) => w is Art && w.name != 'star');
    final before = tester.getCenter(pilo).dx;
    await tester.drag(pilo, const Offset(80, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(pilo).dx, before);
    expect(find.textContaining('Parmağınla'), findsNothing);
  });

  testWidgets('without motion every tap closes the eyes a little', (
    tester,
  ) async {
    await show(tester, still: true, scale: 2);
    expect(tester.takeException(), isNull);
    final pilo = find.byWidgetPredicate((w) => w is Art && w.name != 'star');
    final before = tester.getCenter(pilo).dx;
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Salla'));
      await tester.pump();
      expect(tester.getCenter(pilo).dx, before);
    }
    await tester.pumpAndSettle();
    expect(find.text('Pilo uyudu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
