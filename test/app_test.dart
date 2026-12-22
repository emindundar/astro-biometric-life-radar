import 'dart:io';

import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:astro/src/ui/toy.dart';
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

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> spin(WidgetTester tester, DateTime value) async {
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(value);
    await tester.pumpAndSettle();
  }

  /// From the question to the end of the day's card.
  Future<void> readCard(WidgetTester tester, Energy energy) async {
    final pick = archetypesFor(now).firstWhere((a) => a.energy == energy);
    await tap(tester, find.text(pick.name));
    await tap(tester, find.text('Günün konusunu aç'));
    await tap(tester, find.text('Öğüdümü göster'));
  }

  setUp(() {
    now = DateTime(2026, 12, 22, 8);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('a new user is led step by step to the first card', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1990, 1, 15));
    await tap(tester, find.text('15.01.1990, devam'));
    await spin(tester, DateTime(2000, 1, 1, 12, 30));
    await tap(tester, find.text('12:30, devam'));
    await tester.enterText(find.byType(TextField), 'istanbul');
    await tester.pumpAndSettle();
    await tap(tester, find.text('İstanbul'));
    expect(find.text('Oğlak'), findsOneWidget); // sun sign
    await tap(tester, find.text('İlk kartıma geç'));
    expect(find.text('Bugün hangisi sana yakın?'), findsOneWidget);
  });

  testWidgets('an unknown birth time is never replaced by a made-up one', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await tap(tester, find.text('Tarihi seç')); // nothing chosen yet
    expect(find.text('Ne zaman doğdun?'), findsOneWidget);
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await tap(tester, find.text('Saati seç'));
    expect(find.text('Saat kaçta?'), findsOneWidget);
    await tap(tester, find.text('Saatimi bilmiyorum'));
    await tap(tester, find.text(cities.first.name));
    expect(find.text('Doğum saati gerekli'), findsOneWidget);
    await tap(tester, find.text('İlk kartıma geç'));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(appStateProvider).birth!.minutes, isNull);

    // Correcting the data later must not invent one either.
    await tap(tester, find.byTooltip('Haritam'));
    await tap(tester, find.text('Doğum bilgimi düzelt'));
    await tap(tester, find.text('02.03.1995, devam'));
    expect(find.text('Saati seç'), findsOneWidget);
  });

  testWidgets('16 is old enough, one day younger is not', (tester) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(2010, 12, 23));
    expect(find.text('Astro 16 yaş ve üzeri içindir.'), findsOneWidget);
    await tap(tester, find.text('23.12.2010, devam'));
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.text('Saatimi bilmiyorum'), findsNothing);

    await spin(tester, DateTime(2010, 12, 22));
    await tap(tester, find.text('22.12.2010, devam'));
    expect(find.text('Saatimi bilmiyorum'), findsOneWidget);
  });

  testWidgets('back returns to the previous step with its answer', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1990, 1, 15));
    await tap(tester, find.text('15.01.1990, devam'));
    await tester.binding.handlePopRoute(); // Android's back button
    await tester.pumpAndSettle();
    expect(find.text('15.01.1990, devam'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Başlayalım'), findsOneWidget);
  });

  testWidgets('correcting birth data keeps the days', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.byTooltip('Haritam'));
    await tap(tester, find.text('Doğum bilgimi düzelt'));
    await spin(tester, DateTime(1991, 7, 1));
    await tap(tester, find.text('01.07.1991, devam'));
    await tap(tester, find.text('12:30, devam'));
    await tap(tester, find.text(cities[1].name));
    await tap(tester, find.text('Kaydet'));
    await tester.scrollUntilVisible(
      find.text('Yengeç'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Dengede kal'), findsOneWidget);
  });

  testWidgets('today\'s answer is remembered, tomorrow asks again', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Bana göre değil'));

    await open(tester);
    expect(find.text('Yavaş başla'), findsOneWidget);
    expect(find.textContaining('yeni bir kart'), findsOneWidget);
    expect(find.text('Bu hafta 1 gün buluştuk'), findsOneWidget);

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
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await readCard(tester, Energy.high);
    // The old answer was about another card.
    await tap(tester, find.text('Bana göre değil'));
    expect(find.text('Harekete geç'), findsOneWidget);
    expect(find.textContaining('yeni bir kart'), findsOneWidget);
  });

  testWidgets('changing the pick can be called off', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Yarın görüşürüz!'), findsOneWidget);
  });

  testWidgets('a pick after midnight belongs to the new day', (tester) async {
    await openWithBirth(tester);
    final pick = archetypesFor(now).first.name;
    now = DateTime(2026, 12, 23, 0, 5);
    await tap(tester, find.text(pick));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(appStateProvider).days.keys, ['2026-12-23']);
  });

  testWidgets('the city search still matches its list after going back', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await tap(tester, find.text('Saatimi bilmiyorum'));
    expect(find.text('İstanbul'), findsOneWidget); // no search needed
    await tester.enterText(find.byType(TextField), 'izm');
    await tester.pumpAndSettle();
    await tap(tester, find.text('İzmir'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.widgetWithText(TextField, 'izm'), findsOneWidget);
  });

  testWidgets('deleting removes everything from the phone', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Haritam'));
    await tap(tester, find.text('Bütün bilgilerimi sil'));
    await tap(tester, find.text('Sil'));
    expect(find.text('Başlayalım'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  test('every picture a screen can ask for is in the app', () {
    for (final name in [
      'hello',
      for (final e in Energy.values) e.name,
      for (var house = 1; house <= 12; house++) houseArt(house),
      'sun',
      'moon',
      'rising',
      'cloud',
      'star',
    ]) {
      expect(File('assets/art/$name.webp').existsSync(), isTrue, reason: name);
    }
  });

  testWidgets('every step holds up at twice the text size and the '
      'tap-target and contrast rules', (tester) async {
    tester.view.physicalSize = const Size(375 * 3, 667 * 3); // iPhone SE
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();
    Future<void> check() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await open(tester);
    await check();
    await tap(tester, find.text('Başlayalım'));
    await check();
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await check();
    await tap(tester, find.text('Saatimi bilmiyorum'));
    await check();
    await tap(tester, find.text('İstanbul'));
    await check();
    await tap(tester, find.text('İlk kartıma geç'));
    await check();
    for (final energy in Energy.values) {
      final pick = archetypesFor(now).firstWhere((a) => a.energy == energy);
      await tap(tester, find.text(pick.name));
      await check();
      await tap(tester, find.text('Günün konusunu aç'));
      await check();
      await tap(tester, find.text('Öğüdümü göster'));
      await check();
      await tap(tester, find.text('Uygun'));
      await check();
      await tap(tester, find.text('Seçimimi değiştir'));
    }
    await tap(tester, find.byTooltip('Haritam'));
    await check();
    semantics.dispose();
  });
}
