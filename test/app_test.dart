import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var now = DateTime(2026, 12, 22, 8);

  Future<void> open(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(), // a new key restarts the app
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const AstroApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openWithBirth(WidgetTester tester) async {
    await open(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(appStateProvider.notifier)
        .saveBirth(
          BirthData(
            date: DateTime(1990, 1, 15),
            minutes: 750,
            city: cities.first,
          ),
        );
    await tester.pumpAndSettle();
  }

  setUp(() {
    now = DateTime(2026, 12, 22, 8);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('a new user enters birth data and gets a card', (tester) async {
    await open(tester);
    final start = find.widgetWithText(FilledButton, 'Haritamı çıkar');
    expect(tester.widget<FilledButton>(start).onPressed, isNull);

    await tester.tap(find.text('Doğum tarihi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '15.01.1990');
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saatimi bilmiyorum'));
    await tester.tap(find.text('Doğduğun şehir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'istanbul');
    await tester.pumpAndSettle();
    await tester.tap(find.text('İstanbul'));
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();

    expect(find.text('Bugün hangisi sana yakın?'), findsOneWidget);
  });

  testWidgets('16 is old enough, one day younger is not', (tester) async {
    await open(tester);
    for (final (birthday, allowed) in [
      ('23.12.2010', false),
      ('22.12.2010', true),
    ]) {
      await tester.tap(find.text('Doğum tarihi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), birthday);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(
        find.text('Astro 16 yaş ve üzeri içindir'),
        allowed ? findsNothing : findsOneWidget,
      );
      if (!allowed) {
        await tester.tap(find.text('İptal'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('22.12.2010'), findsOneWidget);
  });

  testWidgets('today\'s answer is remembered, tomorrow asks again', (
    tester,
  ) async {
    await openWithBirth(tester);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Yavaş başla'), findsOneWidget);
    await tester.tap(find.text('Yok ya'));
    await tester.pumpAndSettle();

    await open(tester);
    expect(find.text('Yavaş başla'), findsOneWidget);
    expect(find.textContaining('tutturamadım'), findsOneWidget);

    // Same running app, next morning.
    now = DateTime(2026, 12, 23, 8);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(find.text('Bugün hangisi sana yakın?'), findsOneWidget);
  });

  testWidgets('a wrong pick can be changed the same day', (tester) async {
    await openWithBirth(tester);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aynen öyle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seçimimi değiştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).last);
    await tester.pumpAndSettle();
    expect(find.text('Harekete geç'), findsOneWidget);
    // The old answer was about another card.
    expect(find.text('Aynen öyle'), findsOneWidget);
  });

  testWidgets('deleting removes everything from the phone', (tester) async {
    await openWithBirth(tester);
    await tester.tap(find.byTooltip('Haritam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bütün bilgilerimi sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba.'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('screens hold up at twice the text size and tap-target rules', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375 * 3, 667 * 3); // iPhone SE
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();

    await openWithBirth(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    final tired = find.text(archetypesFor(now).first.name);
    await tester.scrollUntilVisible(tired, 100);
    await tester.tap(tired);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
