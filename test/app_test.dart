import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Tristate;

import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/bell_pick.dart';
import 'package:astro/src/core/home_widget.dart';
import 'package:astro/src/core/picks.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/core/wrist.dart';
import 'package:astro/src/core/where.dart';
import 'package:astro/src/features/daily/today_screen.dart';
import 'package:astro/src/features/chart/chart_tiles.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/daily/hoop_picker.dart';
import 'package:astro/src/features/daily/sling_card.dart';
import 'package:astro/src/features/daily/stamp.dart';
import 'package:astro/src/features/two/people.dart';
import 'package:astro/src/features/two/two.dart' show Person, Signs;
import 'package:astro/src/features/two/two_screen.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/features/log/log_section.dart';
import 'package:astro/src/features/sky/sky_events.dart'
    show SkyEventKind, skyEvents, skyEventsProvider;
import 'package:astro/src/features/sky/sky_light.dart';
import 'package:astro/src/features/sky/wanted.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:astro/src/features/mail/letter.dart';
import 'package:astro/src/features/mail/mail_screen.dart';
import 'package:astro/src/features/pocket/load_ring.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:astro/src/features/profile/birth_screen.dart';
import 'package:astro/src/features/sleep/bedtime.dart';
import 'package:astro/src/features/sleep/swing.dart';
import 'package:astro/src/features/watch/night.dart';
import 'package:astro/src/features/stars/reading_texts.dart';
import 'package:astro/src/features/stars/reading_view.dart';
import 'package:astro/src/features/time/time_wheel.dart';
import 'package:astro/src/features/time/planet_shelf.dart';
import 'package:astro/src/features/stars/chart_table.dart';
import 'package:astro/src/features/stars/terms.dart';
import 'package:astro/src/ui/explain.dart';
import 'package:astro/src/features/time/touch_texts.dart';
import 'package:astro/src/features/time/traces.dart';
import 'package:astro/src/features/weather/weather.dart';
import 'package:astro/src/ui/confetti.dart';
import 'package:astro/src/ui/sections.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:astro/src/ui/voice.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'heard.dart';

class FakeBell implements PhoneBell {
  @override
  void Function(String? about)? onTap;
  bool allowed = true;
  Object? breaks;
  List<Morning> planned = const [];

  @override
  Future<bool> ask() async => allowed;

  @override
  Future<bool> mayRing() async => allowed;

  @override
  Future<void> reply(BellReply reply) async {}

  @override
  Future<void> plan(List<Morning> mornings) async {
    if (breaks case final error?) throw error;
    planned = mornings;
  }
}

class FakeHealth extends Health {
  List<Span> nights = [];

  @override
  Future<bool> isThere() async => nights.isNotEmpty;

  @override
  Future<bool> ask() async => true;

  @override
  Future<bool> isAllowed() async => true;

  @override
  Future<List<Span>> asleepSince(DateTime from) async => nights;
}

class FakeWrist implements Wrist {
  final sent = <Packet?>[];

  @override
  Future<bool> isThere() async => true;

  @override
  Future<void> send(Packet? packet) async => sent.add(packet);

  @override
  Future<List<Object?>> replies() async => const [];

  @override
  Future<void> done(int count) async {}

  @override
  void onChange(void Function() changed) {}
}

void main() {
  final health = FakeHealth();
  var now = DateTime(2026, 12, 22, 8);
  final shared = <int>[];
  var shareFails = false;
  final bell = FakeBell();
  final wrist = FakeWrist();
  final spans = <int>[];
  Forecast? forecast;
  Future<Spot> Function() spot = () => throw PlatformException(code: 'denied');
  Map<String, String>? onHomeScreen;

  Future<void> open(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          forecastProvider.overrideWith((_) async => forecast),
          whereProvider.overrideWithValue(
            ({bool quiet = false}) async => spot(),
          ),
          bellProvider.overrideWithValue(bell),
          skyEventsProvider.overrideWith((_, span) {
            spans.add(span.days);
            return skyEvents(span.day, span.city, days: span.days);
          }),
          healthProvider.overrideWithValue(health),
          wristProvider.overrideWithValue(wrist),
          widgetProvider.overrideWithValue((card) async => onHomeScreen = card),
          shareProvider.overrideWithValue((png, _) async {
            if (shareFails) throw PlatformException(code: 'no');
            shared.add(png.length);
          }),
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

  Finder switchOf(String title) => find.descendant(
    of: find.ancestor(
      of: find.text(title),
      matching: find.byType(MergeSemantics),
    ),
    matching: find.byType(Switch),
  );

  Future<void> loadFonts(WidgetTester tester) async {
    for (final (family, files) in [
      ('Baloo2', ['Baloo2-ExtraBold']),
      ('Nunito', ['Nunito-Bold', 'Nunito-Black']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
      }
      await tester.runAsync(loader.load);
    }
  }

  AppStateNotifier stateNotifier(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(appStateProvider.notifier);

  AppState stateOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(appStateProvider);

  PocketNotifier pocketOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(pocketProvider.notifier);

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, Section section) async {
    await tester.tap(
      find.descendant(
        of: find.byType(SectionBar),
        matching: find.text(section.label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> spin(WidgetTester tester, DateTime value) async {
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(value);
    await tester.pumpAndSettle();
  }

  Future<void> readCard(WidgetTester tester, Energy energy) async {
    await tap(tester, find.text(energyLabels[energy]!));
    await tap(tester, find.text('Kartımı hazırla'));
    await tap(tester, find.text('Günün konusunu aç'));
    await tap(tester, find.text('Öğüdümü göster'));
  }

  void comeBack(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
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
    expect(find.text('Oğlak'), findsOneWidget);
    await tap(tester, find.text('İlk kartıma geç'));
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets('an unknown birth time is never replaced by a made-up one', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await tap(tester, find.text('Tarihi seç'));
    expect(find.text('Ne zaman doğdun?'), findsOneWidget);
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await tap(tester, find.text('Saati seç'));
    expect(find.text('Saat kaçta?'), findsOneWidget);
    await tap(tester, find.text('Saatimi bilmiyorum'));
    await tap(tester, find.text(cities.first.name));
    expect(find.text('Doğum saati gerekli'), findsOneWidget);
    expect(find.text('Balık'), findsWidgets);
    expect(
      find.byWidgetPredicate((w) => w is Art && w.name == 'pisces'),
      findsWidgets,
    );
    expect(find.textContaining('yaklaşık'), findsNothing);
    await tap(tester, find.text('İlk kartıma geç'));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(appStateProvider).birth!.minutes, isNull);

    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Doğum bilgimi düzelt'));
    await tap(tester, find.text('02.03.1995, devam'));
    expect(find.text('Saati seç'), findsOneWidget);
  });

  testWidgets('a day the Moon changed sign shows both, not a guess', (
    tester,
  ) async {
    BirthData day(int i) =>
        BirthData(date: DateTime(1995, 6, i), city: cities.first);
    final birth = [
      for (var i = 1; i < 10; i++) day(i),
    ].firstWhere((b) => Signs(b).moons.length == 2);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [Mood.day]),
        home: Scaffold(body: ChartTiles(birth)),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(Signs(birth).moons.join(' ya da ')), findsOneWidget);
  });

  testWidgets('the first words tell of the birth sky', (tester) async {
    await open(tester);
    expect(find.textContaining('burç yorumunu'), findsOneWidget);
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

  testWidgets(
    'a swipe from the left edge goes one step back on iPhone',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Başlayalım'));
      await tester.dragFrom(const Offset(5, 400), const Offset(30, 0));
      await tester.pumpAndSettle();
      expect(find.text('Ne zaman doğdun?'), findsOneWidget);
      await tester.dragFrom(const Offset(5, 400), const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(
        find.text('Başlayalım'),
        defaultTargetPlatform == TargetPlatform.iOS
            ? findsOneWidget
            : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('back returns to the previous step with its answer', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1990, 1, 15));
    await tap(tester, find.text('15.01.1990, devam'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('15.01.1990, devam'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Başlayalım'), findsOneWidget);
  });

  testWidgets('correcting birth data keeps the days', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Doğum bilgimi düzelt'));
    await spin(tester, DateTime(1991, 7, 1));
    await tap(tester, find.text('01.07.1991, devam'));
    await tap(tester, find.text('12:30, devam'));
    await tap(tester, find.text(cities[1].name));
    await tap(tester, find.text('Kaydet'));
    await tap(tester, find.byTooltip('Geri'));
    await go(tester, Section.sign);
    await tap(tester, find.text('Haritam'));
    expect(find.text('Yengeç burcusun'), findsOneWidget);
    await go(tester, Section.today);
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
    expect(stateOf(tester).days.values.single.matched, isFalse);
    expect(find.text('Bu hafta 1 gün buluştuk'), findsOneWidget);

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
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
    expect(find.text('Enerjini seç'), findsOneWidget);
  });

  testWidgets('after midnight nothing is promised for the morning', (
    tester,
  ) async {
    now = DateTime(2026, 12, 23, 1);
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    expect(find.textContaining('Cevabını not aldım.'), findsOneWidget);
    expect(find.textContaining('sabah söylerim'), findsNothing);
  });

  testWidgets('a wrong pick can be changed the same day', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Bana göre değil'));
    expect(find.text('Harekete geç'), findsOneWidget);
    expect(find.textContaining('Cevabını not aldım. Yarın'), findsOneWidget);
    expect(stateOf(tester).days['2026-12-22']!.matched, isFalse);
  });

  testWidgets('changing the pick can be called off', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Seçimimi değiştir'), findsOneWidget);
  });

  for (final confirmed in [false, true]) {
    testWidgets('a change left half way does not ask again hours later, '
        'confirmed: $confirmed', (tester) async {
      await openWithBirth(tester);
      await readCard(tester, Energy.low);
      await tap(tester, find.text('Uygun'));
      await tap(tester, find.text('Seçimimi değiştir'));
      if (confirmed) {
        await tap(tester, find.text('Yüksek'));
        await tap(tester, find.text('Kartımı hazırla'));
      }
      now = now.add(const Duration(minutes: 5));
      comeBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('Seçimimi değiştir'), findsNothing);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = now.add(const Duration(hours: 2));
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Seçimimi değiştir'), findsOneWidget);
      expect(stateOf(tester).days['2026-12-22']!.energy, Energy.low);
    });
  }

  testWidgets('one day opened again and again stays the same', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    String said() => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .where((text) => text != null && !text.contains(':'))
        .toList()
        .sublist(3)
        .join('|');
    now = DateTime(2026, 12, 22, 13);
    await open(tester);
    final first = said();
    for (final minute in [5, 20, 40]) {
      now = DateTime(2026, 12, 22, 13, minute);
      if (minute == 20) {
        await open(tester);
      } else {
        comeBack(tester);
        await tester.pumpAndSettle();
      }
      expect(find.text('Seçimimi değiştir'), findsOneWidget);
      expect(said(), first);
    }
  });

  testWidgets('the birth city is never called where you are', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.sky);
    if (cityOverhead(null, cities.first, now) == null) return;
    expect(find.textContaining('doğduğun şehrin gökyüzü'), findsOneWidget);
    await ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(placeProvider.notifier).choose(cities[6]);
    await tester.pumpAndSettle();
    expect(find.textContaining('doğduğun şehrin gökyüzü'), findsNothing);
    expect(find.text('Şu an ${cities[6].name}'), findsOneWidget);
  });

  testWidgets('changing the pick after midnight asks about the new day', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    now = DateTime(2026, 12, 23, 0, 5);
    await tap(tester, find.text('Seçimimi değiştir'));
    expect(find.text('Enerjini seç'), findsOneWidget);
  });

  testWidgets('an untouched old pick does not carry over midnight', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    now = DateTime(2026, 12, 23, 0, 5);
    await tap(tester, find.text('Kartımı hazırla'));
    expect(find.text('Enerjini seç'), findsOneWidget);
    expect(stateOf(tester).days.keys, ['2026-12-22']);
  });

  testWidgets('a pick after midnight belongs to the new day', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.text('Düşük'));
    now = DateTime(2026, 12, 23, 0, 5);
    await tap(tester, find.text('Kartımı hazırla'));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(appStateProvider).days.keys, ['2026-12-23']);
  });

  testWidgets('the city search and its list start over after going back', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await tap(tester, find.text('Saatimi bilmiyorum'));
    expect(find.text('İstanbul'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'izm');
    await tester.pumpAndSettle();
    await tap(tester, find.text('İzmir'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.widgetWithText(TextField, 'izm'), findsNothing);
    expect(
      tester.getTopLeft(find.text('İzmir')).dy,
      lessThan(tester.getTopLeft(find.text('Adana')).dy),
    );
  });

  testWidgets('deleting removes everything from the phone', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Gece'));
    await tester.ensureVisible(switchOf('Pilo\'nun sesi'));
    await tap(tester, switchOf('Pilo\'nun sesi'));
    await pocketOf(tester).add('Faturayı öde', Energy.mid);
    await tap(tester, find.text('Bütün bilgilerimi sil'));
    await tap(tester, find.text('Sil'));
    expect(find.text('Başlayalım'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('a job thrown into the pocket comes out on a day that fits', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Cebe iş at'));
    await tap(tester, find.text('Ağır'));
    expect(find.text('Aklındaki işi bana ver'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Dolabı boşalt ');
    await tester.pump();
    await tap(tester, find.text('Ağır'));
    expect(find.text('Cebime girdi!'), findsOneWidget);
    expect(find.text('Cebimde 1 iş var'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));

    expect(find.text('Cebimdekiler bugüne ağır'), findsOneWidget);
    expect(find.text('Dolabı boşalt'), findsNothing);

    now = DateTime(2026, 12, 23, 8);
    await open(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    expect(find.text('Dolabı boşalt'), findsOneWidget);
    await tap(tester, find.text('Bitti'));
    expect(find.text('Bugün bir iş bitirdin'), findsOneWidget);
    expect(find.text('Bir iş eksildi!'), findsOneWidget);

    await open(tester);
    await go(tester, Section.log);
    expect(find.text('Bugün bir iş bitirdin'), findsOneWidget);
    expect(find.text('Bir iş eksildi!'), findsNothing);
    await tap(tester, find.text('Günlerim'));
    await tester.scrollUntilVisible(find.text('Dolabı boşalt'), 200);
    expect(find.text('Bitirdiğin işler'), findsOneWidget);
  });

  testWidgets('one job at a time, another only when asked', (tester) async {
    await openWithBirth(tester);
    await pocketOf(tester).add('Çiçekleri sula', Energy.low);
    await pocketOf(tester).add('Faturayı öde', Energy.mid);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    expect(find.text('Faturayı öde'), findsOneWidget);
    expect(find.text('Çiçekleri sula'), findsNothing);
    await tap(tester, find.text('Başka bir iş çıkar'));
    expect(find.text('Çiçekleri sula'), findsOneWidget);
    await tap(tester, find.text('Bitti'));
    expect(find.text('Faturayı öde'), findsNothing);
    await tap(tester, find.text('Bir iş daha çıkar'));
    expect(find.text('Faturayı öde'), findsOneWidget);
  });

  testWidgets('a wrong touch in the pocket can be undone', (tester) async {
    await openWithBirth(tester);
    await pocketOf(tester).add('Çiçekleri sula', Energy.low);
    await pocketOf(tester).add('Faturayı öde', Energy.low);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Bitti'));
    await tap(tester, find.text('Cebe iş at'));
    await tap(tester, find.byTooltip('Cebe geri koy: Çiçekleri sula'));
    expect(find.text('Cebimde 2 iş var'), findsOneWidget);
    await tap(tester, find.byTooltip('Cepten çıkar: Çiçekleri sula'));
    expect(find.text('Çiçekleri sula'), findsNothing);
    await tap(tester, find.text('Geri al'));
    expect(find.text('Çiçekleri sula'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Bir iş eksildi!'), findsNothing);
  });

  testWidgets('undo brings back one job and touches nothing else', (
    tester,
  ) async {
    await openWithBirth(tester);
    await pocketOf(tester).add('Eski iş', Energy.low);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Cebe iş at'));
    await tap(tester, find.byTooltip('Cepten çıkar: Eski iş'));
    await tester.enterText(find.byType(TextField), 'Yeni iş');
    await tester.pump();
    await tap(tester, find.text('Hafif'));
    await tap(tester, find.text('Geri al'));
    expect(find.text('Eski iş'), findsOneWidget);
    expect(find.text('Yeni iş'), findsOneWidget);
    await tap(tester, find.byTooltip('Cepten çıkar: Eski iş'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Geri al'), findsNothing);
  });

  testWidgets('every throw is confirmed with less motion too', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Cebe iş at'));
    for (final job in ['Bir', 'İki']) {
      await tester.enterText(find.byType(TextField), job);
      await tester.pump();
      await tap(tester, find.widgetWithText(PushButton, 'Hafif'));
      expect(find.text('Cebime girdi!'), findsOneWidget, reason: job);
    }
  });

  testWidgets('two weights touched together throw one job', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Cebe iş at'));
    await tester.enterText(find.byType(TextField), 'Bir');
    await tester.pump();
    final one = await tester.startGesture(
      tester.getCenter(find.text('Hafif')),
      pointer: 11,
    );
    final two = await tester.startGesture(
      tester.getCenter(find.text('Ağır')),
      pointer: 12,
    );
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
    expect(find.text('Cebimde 1 iş var'), findsOneWidget);
  });

  testWidgets('the stamp lands on the job finished last', (tester) async {
    await openWithBirth(tester);
    await pocketOf(tester).add('Çiçekleri sula', Energy.low);
    await pocketOf(tester).add('Faturayı öde', Energy.mid);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Bitti'));
    await tap(tester, find.text('Bir iş daha çıkar'));
    await tap(tester, find.text('Bitti'));
    expect(find.text('Bugün 2 iş bitirdin'), findsOneWidget);
    expect(find.text('Çiçekleri sula'), findsOneWidget);
    await go(tester, Section.today);
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.text('Kartımı hazırla'));
    await tap(tester, find.text('Günün konusunu aç'));
    await tap(tester, find.text('Öğüdümü göster'));
    await tap(tester, find.text('Bana göre değil'));
    expect(find.byType(SectionBar), findsOneWidget);
    await go(tester, Section.log);
    expect(find.text('Bir iş eksildi!'), findsNothing);
  });

  testWidgets('what was done today adds up and Pilo answers to it', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    expect(find.textContaining('puan'), findsNothing);
    await tap(tester, find.text('Bugün yaptığımı yaz'));
    for (final (text, weight) in [
      ('Fatura ödedim', 'Hafif'),
      ('Spor', 'Ağır'),
    ]) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      await tap(tester, find.widgetWithText(PushButton, weight));
    }
    expect(find.text('Günün yükü: 4 puan'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Bugün 2 iş bitirdin'), findsOneWidget);
    expect(find.text('Dolu bir gün'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tap(tester, find.text('Bugün yaptığımı yaz'));
    await tap(tester, find.byTooltip('Sil: Spor'));
    expect(find.text('Günün yükü: 1 puan'), findsOneWidget);
    expect(find.text('Eline sağlık!'), findsNothing);
    await tap(tester, find.text('Geri al'));
    expect(find.text('Günün yükü: 4 puan'), findsOneWidget);

    now = DateTime(2026, 12, 23, 8);
    await open(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    expect(find.textContaining('Günün yükü'), findsNothing);
    expect(find.text('Dolu bir gün'), findsNothing);
  });

  testWidgets('the day\'s points stay while another job is offered', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tester.runAsync(() async {
      await pocketOf(tester).add('Bekleyen', Energy.low);
      await pocketOf(tester).add('Spor', Energy.high, did: now);
    });
    await tester.pumpAndSettle();
    await tap(tester, find.text('Bir iş daha çıkar'));
    expect(find.text('Bekleyen'), findsOneWidget);
    expect(find.text('Dolu bir gün'), findsOneWidget);
  });

  testWidgets('new work is never written on yesterday unnoticed', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Bugün yaptığımı yaz'));
    await tester.enterText(find.byType(TextField), 'Spor');
    now = DateTime(2026, 12, 23, 8);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('O gün ne yaptın?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets(
    'midnight keeps a name being typed, but no finished page of two',
    (tester) async {
      await openWithBirth(tester);
      await readCard(tester, Energy.low);
      await tap(tester, find.text('Uygun'));
      await go(tester, Section.sign);
      await tap(tester, find.text('İkiniz'));
      await tap(tester, find.text('Birini ekle'));
      await tester.enterText(find.byType(TextField), 'Ece');
      now = now.add(const Duration(days: 1));
      comeBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('Ece'), findsOneWidget);
      await tap(tester, find.text('Devam'));
      await spin(tester, DateTime(1995, 6, 10));
      await tap(tester, find.textContaining(', devam'));
      if (find.text('Saatini bilmiyorum').evaluate().isNotEmpty) {
        await tap(tester, find.text('Saatini bilmiyorum'));
      }
      expect(find.text('Ben ve Ece'), findsOneWidget);
      now = now.add(const Duration(days: 1));
      comeBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('Ben ve Ece'), findsNothing);
    },
  );

  testWidgets('leaving a person goes straight back to the people of Burcum', (
    tester,
  ) async {
    await openWithBirth(tester);
    final people = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    ).read(peopleProvider.notifier);
    await people.save(Person('Ece', DateTime(1995, 6, 10)));
    await people.save(Person('Deniz', DateTime(1990, 1, 3)));
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.sign);
    await tap(tester, find.text('İkiniz'));
    await tap(tester, find.textContaining('Ece:'));
    expect(find.text('Ben ve Ece'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.byType(TwoScreen), findsNothing);
    expect(find.text('Birini ekle'), findsOneWidget);
  });

  testWidgets('a letter rings on its night even without the morning reminder', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 20);
    await openWithBirth(tester);
    final box = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    Navigator.push(
      tester.element(find.byType(TodayScreen)),
      MaterialPageRoute<void>(builder: (_) => const MailScreen()),
    ).ignore();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sevgili ben, gül.');
    await tester.pump();
    await tap(tester, find.text('Ay\'a gönder'));
    expect(bell.planned, isEmpty);
    await tap(tester, find.text('Dönünce haber ver'));
    final letter = box.read(lettersProvider).single;
    expect(bell.planned.single.text, mailReminder);
    expect(bell.planned.single.about, skyPayload);
    expect(dayKey(bell.planned.single.at), letter.opens);
    expect(find.textContaining('haber veririm'), findsOneWidget);
    expect(box.read(reminderProvider), isNull);
    await box.read(reminderProvider.notifier).turnOn();
    await box.read(reminderProvider.notifier).turnOff();
    expect(bell.planned.single.text, mailReminder);
    await box.read(lettersProvider.notifier).remove(letter);
    await tester.pumpAndSettle();
    expect(bell.planned, isEmpty);
  });

  testWidgets('an event that was asked for rings, and only that one', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 20);
    await openWithBirth(tester);
    final box = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    final events = skyEvents(now, cities.first, days: 60);
    final showers = events.firstWhere((e) => e.kind == SkyEventKind.meteors);
    await box.read(wantedProvider.notifier).want(showers);
    await tester.pumpAndSettle();
    final ring = bell.planned.single;
    expect(ring.about, skyPayload);
    expect(ring.text, contains(showers.title));
    expect(ring.at.isBefore(showers.at), isTrue);
    expect(ring.at.add(showers.offset).hour, 21);
    final away = cities.firstWhere((c) => c.name == 'İzmir');
    await box.read(placeProvider.notifier).choose(away);
    await tester.pumpAndSettle();
    expect(box.read(wantedProvider).single.id, startsWith(showers.title));
    final eclipse = skyEvents(
      DateTime(2027, 7, 20),
      cities.first,
      days: 30,
    ).firstWhere((e) => e.kind == SkyEventKind.sunEclipse);
    await box.read(wantedProvider.notifier).want(eclipse);
    final before = box.read(wantedProvider).last;
    await box
        .read(placeProvider.notifier)
        .choose(cities.firstWhere((c) => c.name == 'Trabzon'));
    await tester.pumpAndSettle();
    expect(box.read(wantedProvider).last.id, before.id);
    expect(box.read(wantedProvider).last.text, isNot(before.text));
    await box.read(wantedProvider.notifier).drop(eclipse);
    final asked = box.read(wantedProvider).single;
    await box
        .read(placeProvider.notifier)
        .choose(cities.firstWhere((c) => c.name == 'New York'));
    await tester.pumpAndSettle();
    expect(box.read(wantedProvider), hasLength(1));
    await box.read(placeProvider.notifier).choose(away);
    await tester.pumpAndSettle();
    expect(box.read(wantedProvider).single, asked);
    await box.read(wantedProvider.notifier).drop(showers);
    await tester.pumpAndSettle();
    expect(bell.planned, isEmpty);
    await box.read(wantedProvider.notifier).want(showers);
    await box.read(appStateProvider.notifier).deleteEverything();
    await tester.pumpAndSettle();
    expect(bell.planned, isEmpty);
    expect(box.read(wantedProvider), isEmpty);
  });

  testWidgets('midnight does not throw away a letter being written', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 23, 50);
    await openWithBirth(tester);
    Navigator.push(
      tester.element(find.byType(TodayScreen)),
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: MailScreen.route),
        builder: (_) => const MailScreen(),
      ),
    ).ignore();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sevgili ben');
    now = DateTime(2026, 12, 23, 0, 5);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Sevgili ben'), findsOneWidget);
  });

  testWidgets('a letter that came back is seen before the card is picked', (
    tester,
  ) async {
    now = DateTime(2026, 12, 1, 9);
    await openWithBirth(tester);
    await ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(lettersProvider.notifier).send('Selam', now);
    now = DateTime(2026, 12, 24, 9);
    await open(tester);
    await tap(tester, find.text('Ay\'dan mektubun var!'));
    expect(find.text('Mektubu aç'), findsOneWidget);
  });

  testWidgets('in the evening Pilo asks for sleep, and remembers it', (
    tester,
  ) async {
    now = DateTime(2026, 12, 15, 21);
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    expect(find.text('Uyutmak için dokun.'), findsOneWidget);
    await ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sleptProvider.notifier).sleep(now);
    await tester.pumpAndSettle();
    expect(find.text('Uyutmak için dokun.'), findsNothing);
    expect(find.text('Pilo uyuyor'), findsOneWidget);

    now = DateTime(2026, 12, 16, 8);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Dün gece beni ne güzel uyuttun!'), findsOneWidget);
    now = DateTime(2026, 12, 16, 13);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Dün gece beni ne güzel uyuttun!'), findsNothing);
  });

  Future<SleptNotifier> eveningWithCard(WidgetTester tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    return ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sleptProvider.notifier);
  }

  testWidgets('Pilo stays asleep after midnight and over a finished job', (
    tester,
  ) async {
    now = DateTime(2026, 12, 15, 21);
    final slept = await eveningWithCard(tester);
    await pocketOf(tester).add('Çöpü çıkar', Energy.low);
    await tester.pumpAndSettle();
    await go(tester, Section.log);
    await tap(tester, find.text('Bitti'));
    expect(find.text('Bir iş eksildi!'), findsOneWidget);
    await go(tester, Section.today);
    await slept.sleep(now);
    await tester.pumpAndSettle();
    expect(find.text('Pilo uyuyor'), findsOneWidget);

    now = DateTime(2026, 12, 16, 0, 30);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
    expect(find.text('Pilo uyuyor'), findsOneWidget);
  });

  testWidgets('a card answered after midnight still gets the morning thanks', (
    tester,
  ) async {
    now = DateTime(2026, 12, 16, 0, 30);
    final slept = await eveningWithCard(tester);
    await slept.sleep(now);
    now = DateTime(2026, 12, 16, 8);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Dün gece beni ne güzel uyuttun!'), findsOneWidget);
  });

  testWidgets('the swing outlives midnight but not the night', (tester) async {
    now = DateTime(2026, 12, 15, 23, 58);
    await eveningWithCard(tester);
    await tap(tester, find.text('Uyutmak için dokun.'));
    now = DateTime(2026, 12, 16, 0, 1);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Salla'), findsOneWidget);
    now = DateTime(2026, 12, 16, 13);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Salla'), findsNothing);
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets('midnight brings the new card to an app left open', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 23, 50);
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    expect(find.text('Seçimimi değiştir'), findsOneWidget);
    now = DateTime(2026, 12, 23);
    await tester.pump(const Duration(minutes: 11));
    await tester.pumpAndSettle();
    expect(find.text('Seçimimi değiştir'), findsNothing);
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets('midnight under an open page still closes it on return', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 23, 50);
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.byTooltip('Ayarlar'));
    now = DateTime(2026, 12, 23);
    await tester.pump(const Duration(minutes: 11));
    await tester.pumpAndSettle();
    expect(find.text('Ayarlar'), findsOneWidget);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ayarlar'), findsNothing);
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets('midnight waits for the page on top and for a card in hand', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 23, 50);
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.byTooltip('Ayarlar'));
    now = DateTime(2026, 12, 23);
    await tester.pump(const Duration(minutes: 11));
    await tap(tester, find.byTooltip('Geri'));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);

    now = DateTime(2026, 12, 23, 23, 50);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.text('Yüksek'));
    await tap(tester, find.text('Kartımı hazırla'));
    expect(find.text('Günün konusunu aç'), findsOneWidget);
    now = DateTime(2026, 12, 24);
    await tester.pump(const Duration(hours: 25));
    await tester.pumpAndSettle();
    expect(find.text('Günün konusunu aç'), findsOneWidget);
  });

  testWidgets('corrected birth data does not change the advice once kept', (
    tester,
  ) async {
    await openWithBirth(tester);
    await stateNotifier(
      tester,
    ).saveDay(now, const DayEntry(Energy.mid, true, 'Saklanan öğüt.'));
    await tester.pumpAndSettle();
    expect(find.text('Saklanan öğüt.'), findsOneWidget);
  });

  testWidgets('a watch with no record leaves the question to the user', (
    tester,
  ) async {
    await openWithBirth(tester);
    await stateNotifier(
      tester,
    ).saveDay(DateTime(2026, 12, 20), const DayEntry(Energy.mid, true));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('readsSleep', true);
    await open(tester);
    await tap(tester, find.text('İdare eder'));
    expect(find.text('Nasıl uyudun?'), findsOneWidget);
  });

  testWidgets('coming back in another city moves the app there', (
    tester,
  ) async {
    now = DateTime(2026, 12, 22, 8);
    final near = cities.where((c) => cityOverhead(null, c, now) != null);
    final (home, away) = (near.first, near.last);
    SharedPreferences.setMockInitialValues({'here': home.name});
    addTearDown(() => spot = () => throw PlatformException(code: 'denied'));
    await openWithBirth(tester);
    City? place() => ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(placeProvider);
    expect(place(), home);
    spot = () async => (latitude: away.latitude, longitude: away.longitude);
    now = now.add(const Duration(hours: 2));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(place(), away);
  });

  testWidgets('midnight does not throw away a job being typed', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Cebe iş at'));
    await tester.enterText(find.byType(TextField), 'Annemi ara');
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
    expect(find.text('Annemi ara'), findsOneWidget);
  });

  testWidgets('each section opens from the bar and Android back comes home', (
    tester,
  ) async {
    await openWithBirth(tester);
    expect(find.byType(SectionBar), findsNothing);
    await readCard(tester, Energy.mid);
    expect(find.byType(SectionBar), findsNothing);
    await tap(tester, find.text('Uygun'));
    for (final (section, sign) in [
      (Section.sign, 'Yorumum'),
      (Section.sky, 'Gökyüzüne tut'),
      (Section.log, 'İşlerim'),
    ]) {
      await go(tester, section);
      expect(find.text(sign), findsOneWidget, reason: section.label);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Seçimimi değiştir'), findsOneWidget);
    }
  });

  testWidgets('a section left keeps its page, a new day starts on the card', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.sign);
    await tap(tester, find.text('Haritam'));
    await go(tester, Section.log);
    await go(tester, Section.sign);
    expect(find.text('Oğlak burcusun'), findsOneWidget);
    now = DateTime(2026, 12, 23, 8);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
    expect(find.byType(SectionBar), findsOneWidget);
  });

  testWidgets('the sky section says a letter is waiting', (tester) async {
    now = DateTime(2026, 12, 1, 9);
    await openWithBirth(tester);
    await ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(lettersProvider.notifier).send('Selam', now);
    now = DateTime(2026, 12, 24, 9);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    final semantics = tester.ensureSemantics();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Gökyüzü, mektubun var'), findsOneWidget);
    semantics.dispose();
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
      'pet',
      'dizzy',
      'yawn',
      'umbrella',
      for (final art in ['scope', 'almanac', 'mailbox', 'camera']) art,
      for (final art in ['bolt', 'h06', 'h07']) art,
      ...skyArt.values,
      for (final section in Section.values) 'tab_${section.art}',
      for (final sign in signArt.values) 'tab_$sign',
      ...signArt.values,
    ]) {
      expect(File('assets/art/$name.webp').existsSync(), isTrue, reason: name);
    }
  });

  for (final light in Brightness.values) {
    testWidgets('every step holds up at twice the text size and the '
        'tap-target and contrast rules, ${light.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = light;
      tester.view.physicalSize = const Size(375 * 3, 667 * 3);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      Future<void> checkAll() async {
        tester.view.physicalSize = const Size(375 * 3, 6000 * 3);
        await tester.pumpAndSettle();
        await check();
        tester.view.physicalSize = const Size(375 * 3, 667 * 3);
        await tester.pumpAndSettle();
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
        await tap(tester, find.text(energyLabels[energy]!));
        await check();
        await tap(tester, find.text('Kartımı hazırla'));
        await check();
        await tap(tester, find.text('Günün konusunu aç'));
        await check();
        await tap(tester, find.text('Öğüdümü göster'));
        await check();
        await tap(tester, find.text('Uygun'));
        await check();
        await go(tester, Section.log);
        await tap(tester, find.text('Cebe iş at'));
        await tester.ensureVisible(find.byType(TextField));
        await tester.pumpAndSettle();
        await check();
        await tester.enterText(find.byType(TextField), 'Faturayı öde');
        await tester.pump();
        await tap(tester, find.text('Hafif'));
        await tester.ensureVisible(find.byType(TextField));
        await tester.pumpAndSettle();
        await check();
        await tap(tester, find.byTooltip('Geri'));
        await checkAll();
        if (energy != Energy.low) {
          await tap(tester, find.text('Bir iş daha çıkar'));
        }
        await tap(tester, find.text('Bitti'));
        await checkAll();
        await go(tester, Section.today);
        await checkAll();
        await tap(tester, find.text('Seçimimi değiştir'));
      }
      await tap(tester, find.byTooltip('Geri'));
      for (final (section, pages) in [
        (Section.sign, ['Haritam', 'İkiniz']),
        (Section.sky, <String>[]),
        (Section.log, ['Günlerim']),
      ]) {
        await go(tester, section);
        await checkAll();
        for (final page in pages) {
          await tap(tester, find.text(page));
          await checkAll();
        }
      }
      await tap(tester, find.byTooltip('Ayarlar'));
      await check();
      semantics.dispose();
    });
  }

  double beadOf(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(HoopPicker),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    return ((paint.painter as dynamic).bead as Animation<double>).value;
  }

  Future<void> sleepFor(WidgetTester tester, int hours) async {
    addTearDown(() => health.nights = []);
    health.nights = [
      for (var i = 0; i < 9; i++)
        (
          from: DateTime(2026, 12, 21 - i, 23),
          to: DateTime(2026, 12, 21 - i, 23 + (i == 0 ? hours : 7)),
          source: 'saat',
        ),
    ];
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Sağlık verilerime eriş'));
    await tap(tester, switchOf('Sağlık verilerime eriş'));
    await tap(tester, find.text('Kabul ediyorum'));
    expect(find.textContaining('Son uykun: $hours saat'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    if (now.day != 22) return;
    await stateNotifier(
      tester,
    ).saveDay(DateTime(2026, 12, 20), const DayEntry(Energy.mid, true));
    await tester.pumpAndSettle();
  }

  testWidgets('sleep alone never places the bead, mood does', (tester) async {
    await sleepFor(tester, 5);
    expect(find.textContaining('her zamankinden kısa'), findsOneWidget);
    expect(find.text('Enerjini seç'), findsOneWidget);
    expect(find.text('Nasıl uyudun?'), findsNothing);
    await tap(tester, find.text('Yerinde'));
    expect(beadOf(tester), 1);
    await tap(tester, find.text('Keyifsiz'));
    expect(beadOf(tester), 0);
    expect(find.text('Nasıl uyudun?'), findsNothing);
    expect(stateOf(tester).days, hasLength(1));
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days['2026-12-22']!.energy, Energy.low);
  });

  testWidgets('a long night does not hide a low mood', (tester) async {
    await sleepFor(tester, 9);
    await tap(tester, find.text('Keyifsiz'));
    expect(beadOf(tester), 1);
  });

  testWidgets('the length of the night is told on every later morning', (
    tester,
  ) async {
    await sleepFor(tester, 5);
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.textContaining('her zamankinden kısa'), findsOneWidget);
    expect(find.text('Moralin nasıl?'), findsOneWidget);
  });

  testWidgets('tapping the suggested energy is a choice', (tester) async {
    await sleepFor(tester, 5);
    await tap(tester, find.text('Keyifsiz'));
    await tap(tester, find.text('Düşük'));
    expect(find.textContaining('her zamankinden kısa'), findsNothing);
    health.nights = [
      for (final night in health.nights)
        (
          from: night.from,
          to: night.to.add(Duration(hours: night.from.day == 21 ? 4 : 0)),
          source: night.source,
        ),
    ];
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days['2026-12-22']!.energy, Energy.low);
  });

  Future<void> openLater(WidgetTester tester) async {
    await openWithBirth(tester);
    await ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(appStateProvider.notifier)
        .saveDay(DateTime(2026, 12, 20), const DayEntry(Energy.mid, true));
    await tester.pumpAndSettle();
  }

  testWidgets('without a watch mood comes first, then the night', (
    tester,
  ) async {
    await openLater(tester);
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(ChoiceChip).last).bottom,
      lessThan(tester.getRect(find.byType(PushButton)).top),
    );
    Offset hoop() =>
        tester.getTopLeft(find.byType(HoopPicker)) -
        tester.getTopLeft(find.text('Bugün enerjin nasıl?'));
    final before = hoop();
    expect(find.text('Nasıl uyudun?'), findsNothing);
    await tap(tester, find.text('İdare eder'));
    expect(beadOf(tester), 1);
    expect(hoop(), before);
    await tap(tester, find.text('Az'));
    expect(find.textContaining('Az uyudun'), findsOneWidget);
    expect(beadOf(tester), 1);
    expect(hoop(), before);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where((k) => k.contains('leep')), isEmpty);
    await tap(tester, find.text('Uzun'));
    expect(beadOf(tester), 1);
    await tap(tester, find.text('Düşük'));
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days['2026-12-22']!.energy, Energy.low);
  });

  testWidgets('the night is asked only in the morning', (tester) async {
    now = DateTime(2026, 12, 22, 14);
    await openLater(tester);
    expect(find.text('Moralin nasıl?'), findsNothing);
  });

  testWidgets('before five the night is not over yet', (tester) async {
    now = DateTime(2026, 12, 22, 4, 30);
    await sleepFor(tester, 5);
    expect(find.textContaining('uyudun'), findsNothing);
    expect(find.text('Enerjini seç'), findsOneWidget);
  });

  testWidgets('a special day keeps its own words and bead', (tester) async {
    await sleepFor(tester, 5);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(appStateProvider.notifier)
        .saveBirth(
          BirthData(
            date: DateTime(1990, 12, 22),
            minutes: 750,
            city: cities.first,
          ),
        );
    await tester.pumpAndSettle();
    expect(find.textContaining('uyudun'), findsNothing);
    expect(tester.widget<Pilo>(find.byType(Pilo)).pose, 'party');
  });

  testWidgets('Pilo still says thanks when the watch speaks', (tester) async {
    SharedPreferences.setMockInitialValues({'slept': '2026-12-21'});
    await sleepFor(tester, 5);
    expect(find.textContaining('ne güzel uyuttun'), findsOneWidget);
    expect(find.textContaining('her zamankinden kısa'), findsOneWidget);
  });

  testWidgets('the hand has the last word over the watch', (tester) async {
    await sleepFor(tester, 5);
    await tap(tester, find.text('Keyifsiz'));
    await tap(tester, find.text('Yüksek'));
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days['2026-12-22']!.energy, Energy.high);
  });

  testWidgets('last night\'s sleep is not used for the next day', (
    tester,
  ) async {
    await sleepFor(tester, 5);
    await tap(tester, find.text('Keyifsiz'));
    now = DateTime(2026, 12, 23, 0, 5);
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days, hasLength(1));
    expect(find.text('Enerjini seç'), findsOneWidget);
  });

  testWidgets('Pilo speaks when touched, never by itself', (tester) async {
    final heard = listen(tester);
    await openWithBirth(tester);
    expect(heard, isEmpty);
    final hoop = tester.getRect(find.byType(HoopPicker));
    final finger = await tester.startGesture(hoop.center);
    await finger.moveBy(const Offset(30, 0));
    await finger.moveTo(hoop.centerRight - const Offset(10, 0));
    await tester.pump();
    expect(heard, isEmpty);
    await finger.up();
    await tester.pumpAndSettle();
    expect(heard, ['high']);
    await tap(tester, find.text('Kartımı hazırla'));
    expect(heard, ['high']);
  });

  testWidgets('the bead ticks under the finger all along the hoop', (
    tester,
  ) async {
    await openWithBirth(tester);
    final ticks = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') ticks.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final hoop = tester.getRect(find.byType(HoopPicker));
    final finger = await tester.startGesture(hoop.center);
    for (var i = 0; i < 60; i++) {
      await finger.moveBy(Offset(hoop.width / 130, 0));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(ticks.length, inInclusiveRange(5, 12));
  });

  testWidgets('a trembling finger does not make the bead buzz', (tester) async {
    await openWithBirth(tester);
    final buzzes = <Object?>[];
    final phone = tester.binding.defaultBinaryMessenger;
    phone.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') buzzes.add(call.arguments);
      return null;
    });
    addTearDown(
      () => phone.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final hoop = tester.getRect(find.byType(HoopPicker));
    final finger = await tester.startGesture(hoop.center);
    await finger.moveBy(const Offset(30, 0));
    await finger.moveTo(hoop.center);
    buzzes.clear();
    for (var i = 0; i < 60; i++) {
      await finger.moveBy(Offset(i.isEven ? 1 : -1, 0));
    }
    expect(buzzes.length, lessThan(2));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a job written later brings no second stamp', (tester) async {
    final heard = listen(tester);
    await openWithBirth(tester);
    await pocketOf(tester).add('Faturayı öde', Energy.mid);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.log);
    await tap(tester, find.text('Bitti'));
    expect(heard.last, 'thud');
    heard.clear();
    await pocketOf(tester).add('Çiçekleri sula', Energy.low, did: now);
    await tester.pumpAndSettle();
    expect(find.text('Bugün 2 iş bitirdin'), findsOneWidget);
    expect(heard, isEmpty);
  });

  testWidgets('Pilo opens an umbrella only while rain is forecast', (
    tester,
  ) async {
    now = DateTime(now.year, now.month, now.day, 14);
    forecast = Forecast(
      'İstanbul',
      now.toUtc(),
      const [Sky.clear, Sky.clear, Sky.rain],
      const [9, 9, 9],
    );
    addTearDown(() => forecast = null);
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    now = now.add(const Duration(hours: 2));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(tester.widget<Pilo>(find.byType(Pilo).first).pose, 'umbrella');
    now = now.add(const Duration(hours: 2));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(tester.widget<Pilo>(find.byType(Pilo).first).pose, 'mid');
  });

  testWidgets('a wet forecast reaches the morning notice and the widget', (
    tester,
  ) async {
    forecast = Forecast(
      'İstanbul',
      now.toUtc(),
      List.filled(36, Sky.rain),
      List.filled(36, 9),
    );
    addTearDown(() => forecast = null);
    await openWithBirth(tester);
    await ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(reminderProvider.notifier).turnOn();
    await tester.pumpAndSettle();
    expect(bell.planned.first.text, contains('İstanbul: bugün yağmur'));
    expect(onHomeScreen!['falls'], endsWith('r' * 36));
    expect(onHomeScreen!['city'], 'İstanbul');
  });

  testWidgets('a fourth touch in a row tickles Pilo', (tester) async {
    final heard = listen(tester);
    await openWithBirth(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byType(Pilo));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(heard.toSet(), {'squeak0', 'squeak1', 'squeak2', 'giggle'});
    expect(heard.last, 'giggle');
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byType(Pilo));
    expect(heard.last, isNot('giggle'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('a voice turned off stays off', (tester) async {
    final heard = listen(tester);
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Pilo\'nun sesi'));
    await tap(tester, switchOf('Pilo\'nun sesi'));
    await open(tester);
    await tester.tap(find.byType(Pilo));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(heard, isEmpty);
  });

  test('every sound is in the package', () {
    for (final sound in Sound.values) {
      final file = File('assets/sounds/${sound.name}.wav');
      expect(file.existsSync(), isTrue, reason: sound.name);
    }
    expect(Sound.lullaby, hasLength(Swing.asleep - 1));
  });

  testWidgets('no energy is chosen until the bead moves', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.text('Enerjini seç'));
    expect(stateOf(tester).days, isEmpty);
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('iPhone 17, largest text', const Size(402, 874), 2.75),
    ('iPhone SE', const Size(375, 667), 1.0),
    ('iPhone SE, largest text', const Size(375, 667), 2.75),
  ]) {
    testWidgets('hoop and card show without scrolling: $name', (tester) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await loadFonts(tester);
      await openWithBirth(tester);
      expect(
        tester.getRect(find.byType(HoopPicker)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(PushButton)).top),
      );
      await tap(tester, find.text('Düşük'));
      await tap(tester, find.text('Kartımı hazırla'));
      final card = find.descendant(
        of: find.byType(SlingCard),
        matching: find.byType(GestureDetector),
      );
      expect(
        tester.getRect(card).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(PushButton)).top),
      );
    });
  }

  testWidgets('sliding the bead picks what it passes, and only the button '
      'saves it', (tester) async {
    await openWithBirth(tester);
    final hoop = tester.getRect(find.byType(HoopPicker));
    final finger = await tester.startGesture(hoop.center);
    await finger.moveBy(const Offset(30, 0));
    await finger.moveTo(hoop.centerRight - const Offset(10, 0));
    await tester.pump();
    final offered = {for (final a in archetypesFor(now)) a.energy: a.name};
    expect(find.text(offered[Energy.high]!), findsOneWidget);
    await finger.moveTo(hoop.centerLeft + const Offset(10, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text(offered[Energy.low]!), findsOneWidget);
    expect(stateOf(tester).days, isEmpty);
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days.values.single.energy, Energy.low);
  });

  testWidgets('crossing a border and back within a frame keeps the pick', (
    tester,
  ) async {
    await openWithBirth(tester);
    await tap(tester, find.text('Düşük'));
    final hoop = tester.getRect(find.byType(HoopPicker));
    final finger = await tester.startGesture(
      hoop.centerLeft + const Offset(20, 0),
    );
    await finger.moveBy(const Offset(30, 0));
    await tester.pump();
    await finger.moveTo(hoop.center);
    await finger.moveTo(hoop.centerLeft + const Offset(20, 0));
    await finger.up();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days.values.single.energy, Energy.low);
  });

  testWidgets('Pilo cheers when touched, then calms down', (tester) async {
    await openWithBirth(tester);
    Finder art(String name) =>
        find.byWidgetPredicate((w) => w is Art && w.name == name);
    await tester.tap(art('hello'));
    await tester.pump();
    expect(art('cheer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(art('hello'), findsOneWidget);
    expect(stateOf(tester).days, isEmpty);
  });

  testWidgets('VoiceOver can pick an energy without sliding', (tester) async {
    final semantics = tester.ensureSemantics();
    await openWithBirth(tester);
    final high = find.semantics.byLabel(RegExp('^Yüksek enerji'));
    tester.semantics.tap(high);
    await tester.pumpAndSettle();
    expect(high.evaluate().single.flagsCollection.isSelected, Tristate.isTrue);
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days.values.single.energy, Energy.high);
    semantics.dispose();
  });

  testWidgets('changing the pick starts from the old one', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.text('Kartımı hazırla'));
    expect(stateOf(tester).days.values.single.energy, Energy.high);
  });

  testWidgets('the old answer and its star stay until the new one is given', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.text('Düşük'));
    await tap(tester, find.text('Kartımı hazırla'));
    DayEntry saved() => stateOf(tester).days.values.single;
    expect((saved().energy, saved().matched), (Energy.high, true));
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Seçimimi değiştir'), findsOneWidget);
    expect(find.text('Harekete geç'), findsOneWidget);

    await tap(tester, find.text('Seçimimi değiştir'));
    await tap(tester, find.text('Düşük'));
    await tap(tester, find.text('Kartımı hazırla'));
    await tap(tester, find.text('Günün konusunu aç'));
    await tap(tester, find.text('Öğüdümü göster'));
    await tap(tester, find.text('Bana göre değil'));
    expect((saved().energy, saved().matched), (Energy.low, false));
  });

  testWidgets('the names of the looks fit a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await loadFonts(tester);
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    for (final name in ['Otomatik', 'Gündüz', 'Gece']) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(name), matching: find.byType(RichText)),
      );
      expect(text.size.width, text.getMaxIntrinsicWidth(double.infinity));
    }
  });

  testWidgets('the card flies only when pulled far enough', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.text('Orta'));
    await tap(tester, find.text('Kartımı hazırla'));
    final card = find.descendant(
      of: find.byType(SlingCard),
      matching: find.byType(GestureDetector),
    );
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.drag(card, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byType(SlingCard), findsOneWidget);
    await tester.drag(card, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(find.textContaining('Günün konusu:'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    await tap(tester, card);
    expect(find.textContaining('Günün konusu:'), findsOneWidget);
  });

  testWidgets('the stamp falls after the answer, not when the app reopens', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    expect(find.byType(Stamp), findsOneWidget);
    final mark = find.descendant(
      of: find.byType(Stamp),
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(mark).opacity, 1);
    await open(tester);
    expect(find.text('Seçimimi değiştir'), findsOneWidget);
    expect(find.byType(Stamp), findsNothing);
  });

  testWidgets('with less motion nothing moves and everything works', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openWithBirth(tester);
    await tap(tester, find.text('Yüksek'));
    await tap(tester, find.text('Kartımı hazırla'));
    await tester.tap(find.text('Günün konusunu aç'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Günün konusu:'), findsOneWidget);
    await tap(tester, find.text('Öğüdümü göster'));
    await tester.tap(find.text('Uygun'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Stamp), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  Future<void> meet(WidgetTester tester, int days) async {
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(appStateProvider.notifier);
    for (var i = 1; i <= days; i++) {
      await notifier.saveDay(
        DateTime(now.year, now.month, now.day - i),
        const DayEntry(Energy.mid, true),
      );
    }
  }

  testWidgets(
    'an answer puts a star in the sky and touching it tells its day',
    (tester) async {
      await openWithBirth(tester);
      await readCard(tester, Energy.high);
      await tap(tester, find.text('Uygun'));
      await tap(tester, find.text('Bakmak için dokun'));
      expect(find.textContaining('6 yıldız var'), findsOneWidget);
      expect(find.textContaining('Çay bardağı'), findsNothing);
      await tap(tester, find.bySemanticsLabel(RegExp('22 Ara.*Harekete geç')));
      expect(
        find.textContaining('Harekete geç. Günün konusu:'),
        findsOneWidget,
      );
    },
  );

  testWidgets('the seventh star names the picture, older ones can be seen', (
    tester,
  ) async {
    await openWithBirth(tester);
    await meet(tester, 13);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Bana göre değil'));
    expect(find.text('Bir şekil tamamlandı!'), findsOneWidget);
    await tester.ensureVisible(find.text('Bakmak için dokun'));
    await tester.tap(find.text('Bakmak için dokun'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Kedi!'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Kedi!'), findsOneWidget);
    await tap(tester, find.byTooltip('Önceki şekil'));
    expect(find.text('Çay bardağı!'), findsOneWidget);
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Yarın görüşürüz!'), findsOneWidget);
    expect(find.textContaining('Ne dediğini sabah söylerim.'), findsOneWidget);
  });

  testWidgets('only a finished picture can be shared, and a failure is told', (
    tester,
  ) async {
    await openWithBirth(tester);
    await meet(tester, 8);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Bakmak için dokun'));
    expect(find.text('Şekli paylaş'), findsNothing);
    await tap(tester, find.byTooltip('Önceki şekil'));

    Future<void> share() async {
      await tester.ensureVisible(find.text('Şekli paylaş'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Şekli paylaş'));
        await tester.pump();
        final button = find.widgetWithText(PushButton, 'Şekli paylaş');
        for (var i = 0; i < 100; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pump();
          if (tester.widget<PushButton>(button).onPressed != null) break;
        }
      });
      await tester.pump();
    }

    await share();
    expect(shared.single, greaterThan(10000));
    expect(find.textContaining('Paylaşılamadı'), findsNothing);
    shareFails = true;
    await share();
    expect(find.textContaining('Paylaşılamadı'), findsOneWidget);
  });

  testWidgets('the reminder is offered once and rings from tomorrow', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    expect(find.text('Haber ver'), findsNothing);
    await meet(tester, 1);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Haber ver'));
    expect(find.text('Haber ver'), findsNothing);
    expect(bell.planned, hasLength(14));
    expect(bell.planned.first.at, DateTime(2026, 12, 23, 8, 30));
    await open(tester);
    expect(find.text('Haber ver'), findsNothing);

    await tap(tester, find.byTooltip('Ayarlar'));
    expect(find.text('Her gün 08:30'), findsOneWidget);
    await tap(tester, switchOf('Hatırlatma'));
    expect(bell.planned, isEmpty);
    expect(find.text('Her gün 08:30'), findsNothing);
  });

  testWidgets('turning the morning off leaves the letter ringing', (
    tester,
  ) async {
    await openWithBirth(tester);
    final box = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    await box.read(reminderProvider.notifier).turnOn();
    await box.read(lettersProvider.notifier).send('Selam', now);
    await box.read(reminderProvider.notifier).turnOff();
    await tester.pumpAndSettle();
    expect(bell.planned.single.text, mailReminder);
  });

  testWidgets('once answered, today does not ring any more', (tester) async {
    now = DateTime(2026, 12, 22, 7);
    addTearDown(() => now = DateTime(2026, 12, 22, 8));
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, switchOf('Hatırlatma'));
    expect(bell.planned.first.at.day, 22);
    await tap(tester, find.byTooltip('Geri'));
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    expect(bell.planned.first.at.day, 23);
  });

  testWidgets('a reminder set by hand is not offered or reset', (tester) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await meet(tester, 1);
    await tester.pumpAndSettle();
    expect(find.text('Haber ver'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    await container.read(reminderProvider.notifier).turnOn(7 * 60);
    await tester.pumpAndSettle();
    expect(find.text('Haber ver'), findsNothing);
    expect(container.read(reminderProvider), 7 * 60);
  });

  testWidgets('a reminder the phone has silenced does not look on', (
    tester,
  ) async {
    await openWithBirth(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    await container.read(reminderProvider.notifier).turnOn();
    bell.allowed = false;
    addTearDown(() => bell.allowed = true);
    await tap(tester, find.byTooltip('Ayarlar'));
    expect(tester.widget<Switch>(switchOf('Hatırlatma')).value, isFalse);
    expect(find.textContaining('izin vermiyor'), findsOneWidget);
  });

  testWidgets('a broken bell is tried again, also after turning it off', (
    tester,
  ) async {
    await openWithBirth(tester);
    ReminderNotifier reminder() => ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    ).read(reminderProvider.notifier);
    await reminder().turnOn();
    expect(bell.planned, isNotEmpty);
    bell.breaks = ArgumentError('past');
    addTearDown(() => bell.breaks = null);
    await reminder().turnOff();
    expect(bell.planned, isNotEmpty);
    bell.breaks = null;
    await reminder().plan();
    expect(bell.planned, isEmpty);
  });

  testWidgets('a picked card nobody read still rings', (tester) async {
    now = DateTime(2026, 12, 22, 7);
    addTearDown(() => now = DateTime(2026, 12, 22, 8));
    await openWithBirth(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    await container.read(reminderProvider.notifier).turnOn();
    await container
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.low));
    await tester.pumpAndSettle();
    expect(bell.planned.first.at.day, 22);
  });

  testWidgets('without permission the reminder stays off and says why', (
    tester,
  ) async {
    bell.allowed = false;
    addTearDown(() => bell.allowed = true);
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, switchOf('Hatırlatma'));
    expect(tester.widget<Switch>(switchOf('Hatırlatma')).value, isFalse);
    expect(find.textContaining('izin vermiyor'), findsOneWidget);
  });

  testWidgets('deleting everything also silences the reminder', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, switchOf('Hatırlatma'));
    expect(bell.planned, isNotEmpty);
    await tap(tester, find.text('Bütün bilgilerimi sil'));
    await tap(tester, find.text('Sil'));
    expect(bell.planned, isEmpty);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('the month keeps the advice that felt right', (tester) async {
    await openWithBirth(tester);
    await meet(tester, 3);
    await tester.pumpAndSettle();
    await readCard(tester, Energy.high);
    final card = DailyCard.forDay(stateOf(tester).chart!, now, Energy.high);
    final advice = card.advice;
    await tap(tester, find.text('Uygun'));
    await open(tester);
    await tap(tester, find.text('Bu ayın özeti'));
    expect(find.text('En sık dengedeydin.'), findsOneWidget);
    expect(find.text('Yüksek 1'), findsOneWidget);
    final next = find.widgetWithIcon(IconButton, Icons.chevron_right_rounded);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    await tester.scrollUntilVisible(find.text(advice), 200);
    expect(find.text(advice), findsOneWidget);
  });

  testWidgets('on the birthday Pilo wears a hat, before and after', (
    tester,
  ) async {
    now = DateTime(2027, 6, 10, 8);
    await openWithBirth(tester);
    final birth = stateOf(tester).birth!;
    now = DateTime(2027, birth.date.month, birth.date.day, 8);
    await open(tester);
    Finder pose(String name) =>
        find.byWidgetPredicate((w) => w is Pilo && w.pose == name);
    expect(find.text('İyi ki doğdun!'), findsOneWidget);
    expect(pose('party'), findsOneWidget);
    await readCard(tester, Energy.high);
    await tap(tester, find.text('Uygun'));
    expect(pose('party'), findsOneWidget);
    await open(tester);
    expect(pose('party'), findsNothing);
  });

  group('the hour of opening', () {
    DateTime istanbul(int day, int hour, [int minute = 0]) {
      tzdata.initializeTimeZones();
      final zone = tz.getLocation('Europe/Istanbul');
      return tz.TZDateTime(zone, 2026, 12, day, hour, minute);
    }

    SkyLight light(WidgetTester tester) => tester.widget(find.byType(SkyLight));

    testWidgets('the first card explains itself, the next one looks outside', (
      tester,
    ) async {
      now = istanbul(21, 10);
      await openWithBirth(tester);
      expect(find.text('Çemberi sen çevir'), findsOneWidget);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      now = istanbul(22, 10, 25);
      await open(tester);
      expect(find.text('Günaydın!'), findsOneWidget);
      expect(find.text(light(tester).sky.words), findsOneWidget);
      expect(light(tester).sky.isDay, isTrue);
    });

    testWidgets('opened again in the evening, Pilo speaks of the evening', (
      tester,
    ) async {
      now = istanbul(22, 8, 45);
      await openWithBirth(tester);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      expect(find.text('Yarın görüşürüz!'), findsOneWidget);
      now = istanbul(22, 18, 10);
      comeBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('İyi akşamlar!'), findsOneWidget);
      expect(find.textContaining('önce battı'), findsOneWidget);
    });

    testWidgets('a special day keeps its own words', (tester) async {
      now = istanbul(22, 10);
      await openWithBirth(tester);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      now = istanbul(32, 10);
      await open(tester);
      expect(find.text('Mutlu yıllar!'), findsOneWidget);
      expect(find.text('Günaydın!'), findsNothing);
    });

    const screens = [
      Size(320, 568),
      Size(375, 667),
      Size(375, 812),
      Size(430, 932),
    ];

    for (final size in screens) {
      for (final scale in [1.0, 1.29, 2.0]) {
        testWidgets('the sun keeps off the words, $size, $scale', (
          tester,
        ) async {
          await loadFonts(tester);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          now = istanbul(21, 10);
          await openWithBirth(tester);
          for (final hour in [9, 11, 13, 15, 17]) {
            now = istanbul(21, hour);
            await open(tester);
            final sun = tester.getRect(
              find.descendant(
                of: find.byType(SkyLight),
                matching: find.byType(Art),
              ),
            );
            final title = tester.getRect(find.text('Bugün enerjin nasıl?'));
            expect(sun.top, greaterThanOrEqualTo(title.bottom));
            expect(sun.left, greaterThanOrEqualTo(0));
            expect(sun.right, lessThanOrEqualTo(size.width));
          }
        });
      }

      testWidgets('the hoop stays under the finger, $size', (tester) async {
        await loadFonts(tester);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.29;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        now = istanbul(21, 10);
        await openWithBirth(tester);
        final before = tester.getTopLeft(find.byType(HoopPicker));
        for (final energy in Energy.values) {
          tester.widget<HoopPicker>(find.byType(HoopPicker)).onChanged(energy);
          await tester.pumpAndSettle();
          final moved = tester.getTopLeft(find.byType(HoopPicker)) - before;
          expect(moved.distance, lessThan(1));
        }
      });
    }

    testWidgets('the goodbye ends an hour after the answer', (tester) async {
      now = istanbul(22, 8, 30);
      await openWithBirth(tester);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      for (final minute in [50, 100]) {
        now = istanbul(22, 8, 30 + minute);
        comeBack(tester);
        await tester.pumpAndSettle();
      }
      expect(find.text('Yarın görüşürüz!'), findsNothing);
    });

    testWidgets('picking again reads the clock again', (tester) async {
      now = istanbul(22, 9);
      await openWithBirth(tester);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      now = istanbul(22, 18, 10);
      await tap(tester, find.text('Seçimimi değiştir'));
      await tap(tester, find.byTooltip('Geri'));
      expect(find.text('İyi akşamlar!'), findsOneWidget);
    });

    testWidgets('the hoop does not move while the words change', (
      tester,
    ) async {
      await loadFonts(tester);
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      now = istanbul(22, 10);
      await openWithBirth(tester);
      await readCard(tester, Energy.mid);
      await tap(tester, find.text('Uygun'));
      now = istanbul(27, 10);
      await open(tester);
      final before = tester.getTopLeft(find.byType(HoopPicker));
      for (final energy in Energy.values) {
        tester.widget<HoopPicker>(find.byType(HoopPicker)).onChanged(energy);
        await tester.pumpAndSettle();
        final moved = tester.getTopLeft(find.byType(HoopPicker)) - before;
        expect(moved.distance, lessThan(1));
      }
    });
  });

  testWidgets('the home screen shows the card once it is answered', (
    tester,
  ) async {
    await openWithBirth(tester);
    expect(onHomeScreen, contains('title 2026-12-22'));
    expect(onHomeScreen, isNot(contains('energy')));
    await readCard(tester, Energy.high);
    expect(onHomeScreen, isNot(contains('energy')));
    await tap(tester, find.text('Uygun'));
    expect(onHomeScreen, containsPair('day', '2026-12-22'));
    expect(onHomeScreen, containsPair('energy', 'high'));
    expect(onHomeScreen!['moon 2026-12-22'], startsWith('Ay '));
    expect(onHomeScreen!['sky 2026-12-22']!.split(','), hasLength(7));
    expect(onHomeScreen, contains('text 2027-01-04'));
    now = DateTime(2026, 12, 23, 8);
    await open(tester);
    expect(onHomeScreen, isNot(contains('energy')));
    expect(onHomeScreen, contains('title 2026-12-23'));
  });

  testWidgets(
    'the map tells how to put Pilo on the home screen',
    (tester) async {
      await openWithBirth(tester);
      await tap(tester, find.byTooltip('Ayarlar'));
      expect(find.text('Pilo ana ekranda'), findsOneWidget);
      expect(
        find.textContaining(
          debugDefaultTargetPlatformOverride == TargetPlatform.iOS
              ? 'araç takımı ekle'
              : 'widget',
        ),
        findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('deleting everything clears the home screen too', (tester) async {
    SharedPreferences.setMockInitialValues({
      'place': 'Ankara',
      'people': '[{"name":"Ece","born":"1995-06-10"}]',
    });
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Bana göre değil'));
    expect(onHomeScreen, isNotNull);
    await tester.runAsync(stateNotifier(tester).deleteEverything);
    await tester.pumpAndSettle();
    expect(onHomeScreen, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  testWidgets('midnight does not throw away what the user is typing', (
    tester,
  ) async {
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, switchOf('Hatırlatma'));
    await tap(tester, find.textContaining('Her gün'));
    now = DateTime(2026, 12, 23, 0, 2);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Doğum bilgimi düzelt'));
    now = DateTime(2026, 12, 24, 0, 2);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(BirthScreen), findsOneWidget);
  });

  testWidgets('with big text a special day is named without scrolling', (
    tester,
  ) async {
    await openWithBirth(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    now = DateTime(2027, 1, 1, 8);
    await open(tester);
    expect(
      tester.getBottomLeft(find.text('Mutlu yıllar!')).dy,
      lessThan(tester.getTopLeft(find.byType(PushButton)).dy),
    );
  });

  testWidgets('paper falls once for each reason', (tester) async {
    Future<bool> falls(int burst) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Confetti(burst: burst, child: const SizedBox()),
        ),
      );
      await tester.pump();
      final falling = tester.hasRunningAnimations;
      await tester.pumpAndSettle();
      return falling;
    }

    expect(await falls(1), isTrue);
    expect(await falls(2), isTrue);
    expect(await falls(0), isFalse);
    expect(await falls(2), isFalse);
    expect(await falls(3), isTrue);
  });

  testWidgets('a new day opens on its card, not on a page left open', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Bu ayın özeti'));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Günlerim'), findsOneWidget);
    now = DateTime(2026, 12, 23, 8);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets(
    'only Android warns that the reminder may be late',
    (tester) async {
      await openWithBirth(tester);
      await tap(tester, find.byTooltip('Ayarlar'));
      await tap(tester, switchOf('Hatırlatma'));
      final note = find.textContaining('bir saate kadar geciktirebilir');
      expect(
        note,
        debugDefaultTargetPlatformOverride == TargetPlatform.android
            ? findsOneWidget
            : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('the month skips empty months and names every day', (
    tester,
  ) async {
    await openWithBirth(tester);
    await stateNotifier(
      tester,
    ).saveDay(DateTime(2026, 9, 3), const DayEntry(Energy.high, true));
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Bu ayın özeti'));
    expect(find.bySemanticsLabel('22 Ara, düşük enerji'), findsOneWidget);
    await tap(tester, find.byTooltip('Önceki ay'));
    expect(find.text('Eylül 2026'), findsOneWidget);
    expect(find.text('O aydan kalan renkler.'), findsOneWidget);
    expect(find.bySemanticsLabel('3 Eyl, yüksek enerji'), findsOneWidget);
  });

  for (final light in Brightness.values) {
    testWidgets('the month holds up with large text, ${light.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await loadFonts(tester);
      await openWithBirth(tester);
      await readCard(tester, Energy.low);
      await tap(tester, find.text('Uygun'));
      await tap(tester, find.text('Bu ayın özeti'));
      final semantics = tester.ensureSemantics();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('the privacy text can be read in the app', (tester) async {
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Gizlilik'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Gizlilik'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('Bize hiçbir şey gelmez'), findsOneWidget);
    expect(find.text('Kime gönderilir?'), findsOneWidget);
  });

  test('Astro talks only to the user\'s own Drive and to one weather file', () {
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || file.path.endsWith('.DS_Store')) continue;
      final code = file.readAsStringSync();
      if (file.path.endsWith('weather/weather.dart')) {
        expect(
          code,
          contains(
            "'https://raw.githubusercontent.com/emindundar/'\n"
            "    'astro-biometric-life-radar/hava/hava.json';",
          ),
        );
        expect('Uri.'.allMatches(code), hasLength(1));
        expect(code, contains('.get(Uri.parse(_url))'));
        continue;
      }
      if (!file.path.endsWith('core/cloud.dart') &&
          !file.path.endsWith('core/google_account.dart')) {
        expect(code, isNot(contains('package:http')), reason: file.path);
        expect(code, isNot(contains('googleapis')), reason: file.path);
      }
      for (final word in ['HttpClient(', 'Socket', '.network(']) {
        expect(code, isNot(contains(word)), reason: file.path);
      }
    }
    final cloud = File('lib/src/core/cloud.dart').readAsStringSync();
    expect(
      RegExp(r"Uri\.\w+\(\s*'([^']+)'").allMatches(cloud).map((m) => m[1]),
      everyElement('www.googleapis.com'),
    );
    expect(RegExp(r'https?://[^\s\x27"]+').allMatches(cloud).map((m) => m[0]), [
      'https://www.googleapis.com/auth/drive.appdata',
    ]);
  });

  testWidgets('with less motion the sky stands still at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openWithBirth(tester);
    await meet(tester, 6);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Bakmak için dokun'));
    expect(find.text('Çay bardağı!'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the sky fits a small phone with the largest text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await loadFonts(tester);
    await openWithBirth(tester);
    await meet(tester, 13);
    await readCard(tester, Energy.low);
    await tap(tester, find.text('Uygun'));
    await tap(tester, find.text('Bakmak için dokun'));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Kedi!'));
  });

  testWidgets('the look follows the phone until the user picks one', (
    tester,
  ) async {
    final phone = tester.platformDispatcher;
    phone.platformBrightnessTestValue = Brightness.dark;
    addTearDown(phone.clearAllTestValues);
    Brightness shown() =>
        Theme.of(tester.element(find.byType(StepScreen).first)).brightness;
    await openWithBirth(tester);
    expect(shown(), Brightness.dark);

    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Gündüz'));
    await tap(tester, find.byTooltip('Geri'));
    expect(shown(), Brightness.light);

    await open(tester);
    expect(shown(), Brightness.light);

    await tap(tester, find.byTooltip('Ayarlar'));
    await tap(tester, find.text('Otomatik'));
    await tap(tester, find.byTooltip('Geri'));
    expect(shown(), Brightness.dark);
  });

  testWidgets('a button that is off is one layer of paint', (tester) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    final box = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.widgetWithText(PushButton, 'Tarihi seç'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((box.decoration! as BoxDecoration).color, isNull);
  });

  testWidgets('VoiceOver can tell which look is on', (tester) async {
    final semantics = tester.ensureSemantics();
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Gece'));
    await tester.pumpAndSettle();
    final dark = find.semantics.byLabel(RegExp('^Gece'));
    tester.semantics.tap(dark);
    await tester.pumpAndSettle();
    expect(dark.evaluate().single.flagsCollection.isSelected, Tristate.isTrue);
    semantics.dispose();
  });

  Future<void> openCities(WidgetTester tester) async {
    await open(tester);
    await tap(tester, find.text('Başlayalım'));
    await spin(tester, DateTime(1995, 3, 2));
    await tap(tester, find.text('02.03.1995, devam'));
    await tap(tester, find.text('Saatimi bilmiyorum'));
  }

  void iPhone17(WidgetTester tester) {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);
  }

  testWidgets('the biggest city leads and typing is not "corrected"', (
    tester,
  ) async {
    await openCities(tester);
    double top(String city) => tester.getTopLeft(find.text(city)).dy;
    expect(top('İstanbul'), lessThan(top('Ankara')));
    expect(top('Ankara'), lessThan(top('İzmir')));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
  });

  testWidgets('the scene goes on behind the rounded keyboard, the list '
      'stays above it', (tester) async {
    iPhone17(tester);
    await openCities(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    tester.view.padding = const FakeViewPadding(top: 62 * 3);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer).first).height, 874);
    expect(tester.getRect(find.byType(CustomScrollView)).bottom, 874 - 336);
  });

  testWidgets('lists scroll under the home indicator but can end above it', (
    tester,
  ) async {
    iPhone17(tester);
    await openCities(tester);
    expect(tester.getRect(find.byType(CustomScrollView)).bottom, 874);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -20000));
    await tester.pumpAndSettle();
    final lastCity = find.widgetWithText(PushButton, cities.last.name);
    expect(tester.getRect(lastCity).bottom, lessThanOrEqualTo(874 - 34));
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    final last = find.widgetWithText(PushButton, 'Bana göre değil');
    expect(tester.getRect(last).bottom, lessThanOrEqualTo(874 - 34));
    await tap(tester, find.text('Uygun'));
    final scroll = find.byType(SingleChildScrollView);
    final bar = tester.getRect(find.byType(SectionBar));
    expect(bar.bottom, 874);
    expect(tester.getRect(scroll).bottom, bar.top);
    await tester.drag(scroll, const Offset(0, -2000));
    await tester.pumpAndSettle();
    final link = find.widgetWithText(TextButton, 'Seçimimi değiştir');
    expect(tester.getRect(link).bottom, lessThanOrEqualTo(bar.top));

    await tap(tester, find.byTooltip('Ayarlar'));
    expect(tester.getRect(find.byType(SingleChildScrollView)).bottom, 874);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -4000),
    );
    await tester.pumpAndSettle();
    final licenses = find.widgetWithText(TextButton, 'Lisanslar');
    expect(tester.getRect(licenses).bottom, lessThanOrEqualTo(874 - 34));
  });

  testWidgets('the licence list is ours and opens each licence', (
    tester,
  ) async {
    LicenseRegistry.addLicense(
      () => Stream.value(
        const LicenseEntryWithLineBreaks(['aa_deneme'], 'Serbestçe kullan.'),
      ),
    );
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Lisanslar'));
    await tap(tester, find.text('Lisanslar'));
    await tester.runAsync(() => Future<void>.delayed(Durations.long1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Powered by'), findsNothing);
    await tap(tester, find.text('aa_deneme'));
    expect(find.text('Serbestçe kullan.'), findsOneWidget);
  });

  testWidgets('VoiceOver reads the chart one tile at a time and the header '
      'keeps its colour', (tester) async {
    final semantics = tester.ensureSemantics();
    await openWithBirth(tester);
    await tap(tester, find.byTooltip('Ayarlar'));
    await tester.drag(find.byType(Scrollable), const Offset(0, -200));
    await tester.pumpAndSettle();
    final bar = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(Material),
    );
    final material = tester.widget<Material>(bar.first);
    expect(material.color, Mood.day.sky);
    expect(material.elevation, 0);
    await tap(tester, find.byTooltip('Geri'));
    final icon = tester.widget<RichText>(
      find.descendant(
        of: find.byIcon(Icons.settings_rounded),
        matching: find.byType(RichText),
      ),
    );
    expect(icon.text.style!.color, ink);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    await go(tester, Section.sign);
    await tap(tester, find.text('Haritam'));
    expect(find.bySemanticsLabel('Yükselen'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Bugün\$')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Pilo leaves no faint box around itself', (tester) async {
    await tester.runAsync(() async {
      for (final name in ['hello', for (final e in Energy.values) e.name]) {
        final codec = await ui.instantiateImageCodec(
          File('assets/art/$name.webp').readAsBytesSync(),
        );
        for (var i = 0; i < codec.frameCount; i++) {
          final image = (await codec.getNextFrame()).image;
          final bytes = (await image.toByteData())!;
          final w = image.width, h = image.height;
          int alpha(int x, int y) => bytes.getUint8((y * w + x) * 4 + 3);
          final edge = [
            for (var x = 0; x < w; x++) ...[alpha(x, 0), alpha(x, h - 1)],
            for (var y = 0; y < h; y++) ...[alpha(0, y), alpha(w - 1, y)],
          ];
          expect(edge.every((a) => a == 0), isTrue, reason: '$name frame $i');
          image.dispose();
        }
      }
    });
  });

  Future<void> yesterday(WidgetTester tester, DayEntry entry) async {
    await openWithBirth(tester);
    await stateNotifier(
      tester,
    ).saveDay(DateTime(now.year, now.month, now.day - 1), entry);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the sky page looks ahead weeks, not a year, and only when open',
    (tester) async {
      spans.clear();
      await yesterday(tester, const DayEntry(Energy.mid, true));
      await go(tester, Section.sky);
      expect(spans, isNotEmpty);
      expect(spans.every((days) => days <= 45), isTrue);
      await go(tester, Section.sign);
      spans.clear();
      now = now.add(const Duration(hours: 2));
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(spans, isEmpty);
    },
  );

  testWidgets('no sky photo is offered where the eclipse cannot be checked', (
    tester,
  ) async {
    final abroad = cities.firstWhere((c) => cityOverhead(null, c, now) == null);
    await open(tester);
    await stateNotifier(tester).saveBirth(
      BirthData(date: DateTime(1990, 1, 15), minutes: 750, city: abroad),
    );
    await stateNotifier(tester).saveDay(
      DateTime(now.year, now.month, now.day - 1),
      const DayEntry(Energy.mid, true),
    );
    await tester.pumpAndSettle();
    await go(tester, Section.sky);
    expect(find.text('Gökyüzü takvimi'), findsOneWidget);
    expect(find.text('Gökyüzü anısı'), findsNothing);
  });

  testWidgets('a change of mind in progress survives a glance away', (
    tester,
  ) async {
    await openWithBirth(tester);
    await readCard(tester, Energy.mid);
    await tap(tester, find.text('Uygun'));
    comeBack(tester);
    await tester.pumpAndSettle();
    now = now.add(const Duration(minutes: 65));
    await tap(tester, find.text('Seçimimi değiştir'));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
  });

  testWidgets('whoever left the first card half way can still read the stars', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid));
    expect(find.text('Bugün enerjin nasıl?'), findsOneWidget);
    await go(tester, Section.sign);
    expect(find.byType(ReadingView), findsOneWidget);
  });

  testWidgets('a question nobody touched moves on at midnight', (tester) async {
    now = DateTime(2026, 12, 22, 23, 50);
    await yesterday(tester, const DayEntry(Energy.mid, true));
    comeBack(tester);
    await tester.pumpAndSettle();
    await go(tester, Section.sign);
    now = DateTime(2026, 12, 23, 0, 5);
    await tester.pump(const Duration(minutes: 11));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    await go(tester, Section.today);
    expect(find.textContaining('23 Aralık'), findsOneWidget);
  });

  testWidgets('an explanation left open does not cover the new day', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    await go(tester, Section.sign);
    final context = tester.element(find.byType(Scaffold).first);
    openChartTable(context);
    await tester.pumpAndSettle();
    showMeaning(context, Term.chiron.meaning);
    await tester.pumpAndSettle();
    expect(find.text('Nedir?'), findsOneWidget);
    now = now.add(const Duration(days: 1));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Nedir?'), findsNothing);
    expect(find.byType(ChartTableScreen), findsNothing);
    expect(find.text('Bugün enerjin nasıl?').hitTestable(), findsOneWidget);
  });

  testWidgets('coming back renews what the wrist holds', (tester) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    final before = wrist.sent.length;
    now = now.add(const Duration(days: 16));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(wrist.sent.length, greaterThan(before));
    final days = wrist.sent.last!['days']! as List<Object?>;
    expect((days.first! as Map)['day'], dayKey(now));
  });

  Future<void> press(WidgetTester tester, Energy energy) async {
    await Picks().put(dayKey(now), energy, now);
  }

  testWidgets('an energy chosen on the notification waits as the card', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    await press(tester, Energy.low);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text(Energy.low.headline), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(await Picks().read(), isEmpty);
    expect(prefs.getString('days'), contains('low'));
  });

  testWidgets('a choice on the notification never undoes an answer', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(appStateProvider.notifier);
    await notifier.saveDay(now, const DayEntry(Energy.high, true, 'Öğüt'));
    await press(tester, Energy.low);
    comeBack(tester);
    await tester.pumpAndSettle();
    final day = notifier.state.days[dayKey(now)]!;
    expect((day.energy, day.matched), (Energy.high, true));
    expect(await Picks().read(), isEmpty);
  });

  testWidgets('a later choice in the app beats the notification', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(appStateProvider.notifier);
    await press(tester, Energy.low);
    await notifier.saveDay(now, const DayEntry(Energy.high));
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(notifier.state.days[dayKey(now)]!.energy, Energy.high);
  });

  testWidgets('a late choice does not replace the card being read', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(appStateProvider.notifier);
    await notifier.saveDay(now, const DayEntry(Energy.high));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Günün konusunu aç'));
    await press(tester, Energy.low);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(notifier.state.days[dayKey(now)]!.energy, Energy.high);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text(Energy.low.headline), findsOneWidget);
    expect(find.text('Günün konusunu aç'), findsOneWidget);
  });

  testWidgets('a choice that was never opened gives way to the new day', (
    tester,
  ) async {
    now = DateTime(2026, 12, 21, 23, 58);
    await yesterday(tester, const DayEntry(Energy.mid, true));
    await press(tester, Energy.low);
    comeBack(tester);
    await tester.pumpAndSettle();
    now = DateTime(2026, 12, 22, 0, 1);
    await tester.pump(const Duration(minutes: 3));
    await tester.pumpAndSettle();
    expect(find.text(Energy.low.headline), findsNothing);
  });

  testWidgets('touching the reminder opens the question', (tester) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    await go(tester, Section.log);
    bell.onTap!(null);
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?').hitTestable(), findsOneWidget);
    bell.onTap!(echoPayload);
    await tester.pumpAndSettle();
    expect(find.byType(TimeWheel).hitTestable(), findsOneWidget);
    await tap(tester, find.text('Bugüne iz bırak'));
    await tester.enterText(find.byType(TextField), 'Yarım kalan');
    bell.onTap!(null);
    await tester.pumpAndSettle();
    expect(find.text('Yarım kalan'), findsOneWidget);
  });

  testWidgets(
    'the joy over a finished job is short and Pilo sleeps everywhere',
    (tester) async {
      now = DateTime(2026, 12, 15, 21);
      final slept = await eveningWithCard(tester);
      await pocketOf(tester).add('Çöpü çıkar', Energy.low);
      await pocketOf(tester).add('Dolabı düzenle', Energy.low);
      await tester.pumpAndSettle();
      await go(tester, Section.log);
      await tap(tester, find.text('Bitti').first);
      expect(find.text('Bir iş eksildi!'), findsOneWidget);
      await go(tester, Section.today);
      await go(tester, Section.log);
      expect(find.text('Cebimde 1 iş duruyor'), findsOneWidget);
      await slept.sleep(now);
      await tester.pumpAndSettle();
      final pilo = find.descendant(
        of: find.byType(LogSection),
        matching: find.byType(Pilo),
      );
      expect(tester.widget<Pilo>(pilo.first).pose, 'sleep');
    },
  );

  testWidgets('back on another page does not also step the hidden card back', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    await go(tester, Section.sign);
    await stateNotifier(tester).saveDay(now, const DayEntry(Energy.mid));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bugün enerjin nasıl?'), findsNothing);
    expect(find.byType(SlingCard), findsOneWidget);
  });

  testWidgets('a trace that echoes today puts a dot on the sign tab', (
    tester,
  ) async {
    await yesterday(tester, const DayEntry(Energy.mid, true));
    final box = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await box
        .read(tracesProvider.notifier)
        .leave('Yeni ev', DateTime(2019, 3, 12));
    var day = now;
    while (box.read(echoProvider(dayKey(day))) == null) {
      day = DateTime(day.year, day.month, day.day + 1, 8);
    }
    now = day;
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Burcum, bıraktığın bir iz geri döndü'),
      findsOneWidget,
    );
    await go(tester, Section.sign);
    await tap(tester, find.text('Zaman'));
    expect(find.text('Bir dokunuş geri döndü'), findsOneWidget);
    expect(find.textContaining('"Yeni ev"'), findsOneWidget);
  });

  testWidgets('names under the toys are never shrunk to fit', (tester) async {
    await loadFonts(tester);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 3;
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        tester.view.physicalSize = Size(width * 3, 800 * 3);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await yesterday(tester, const DayEntry(Energy.mid, true));
        await go(tester, Section.sign);
        for (final name in ['Aşk', 'Enerji']) {
          final label = find.descendant(
            of: find.byType(ToyPicker),
            matching: find.text(name),
          );
          expect(
            tester.getRect(label).height,
            closeTo(tester.getSize(label).height, 0.1),
            reason: '$name $width $scale',
          );
        }
      }
    }
  });

  testWidgets('page names stay one size when the text grows', (tester) async {
    await loadFonts(tester);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 3;
    await yesterday(tester, const DayEntry(Energy.mid, true));
    for (final (width, scale) in [(405.0, 1.0), (405.0, 1.5), (320.0, 2.0)]) {
      tester.view.physicalSize = Size(width * 3, 900 * 3);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      await go(tester, Section.sign);
      double heightOf(String name) => tester
          .getRect(
            find.descendant(
              of: find.byType(Segments),
              matching: find.text(name),
            ),
          )
          .height;
      final first = heightOf('Yorumum');
      for (final name in ['Haritam', 'Zaman', 'İkiniz']) {
        expect(heightOf(name), closeTo(first, 0.1), reason: '$name $scale');
      }
    }
  });

  testWidgets('no word is cut in two at a large accessibility text size', (
    tester,
  ) async {
    await loadFonts(tester);
    await tester.pump();
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.75;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    void check() {
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        final text = paragraph.text.toPlainText();
        for (final word in RegExp(r'\S+').allMatches(text)) {
          final lines = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: word.start, extentOffset: word.end),
              )
              .map((box) => box.top)
              .toSet();
          expect(lines, hasLength(1), reason: '${word[0]} in "$text"');
        }
      }
    }

    await openCities(tester);
    check();
    await tap(tester, find.text('İstanbul'));
    check();
    await tap(tester, find.text('İlk kartıma geç'));
    for (var day = 0; day < 56; day++) {
      now = DateTime(2026, 12, 22 + day, 8);
      final energy = Energy.values[day % 3];
      await open(tester);
      check();
      await tap(tester, find.text(energyLabels[energy]!));
      check();
      await tap(tester, find.text('Kartımı hazırla'));
      check();
      await tap(tester, find.text('Günün konusunu aç'));
      check();
      await tap(tester, find.text('Öğüdümü göster'));
      check();
      await tap(tester, find.text('Uygun'));
      check();
    }
    await go(tester, Section.sign);
    check();
    for (final page in ['Haritam', 'İkiniz']) {
      await tap(tester, find.text(page));
      check();
      if (page != 'Haritam') continue;
      final shelf = tester.widget<PlanetShelf>(find.byType(PlanetShelf));
      for (final planet in shelf.planets) {
        await tap(
          tester,
          find.descendant(
            of: find.byType(PlanetShelf),
            matching: find.text(planetNames[planet]!),
          ),
        );
        check();
      }
      await tap(tester, find.text('Astroloji sözlüğü'));
      check();
      for (final term in Term.values) {
        await tap(tester, find.text(term.title));
        check();
        await tap(tester, find.text('Anladım'));
      }
      await tap(tester, find.byTooltip('Geri'));
    }
    await go(tester, Section.sky);
    check();
    await go(tester, Section.log);
    check();
    await tap(tester, find.text('Cebe iş at'));
    check();
    await tester.enterText(find.byType(TextField), 'Faturayı öde');
    await tester.pump();
    await tap(tester, find.text('Orta'));
    check();
    await tap(tester, find.byTooltip('Geri'));
    check();
    for (var house = 1; house <= 12; house++) {
      for (final load in [1, 4, 7]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              fontFamily: 'Nunito',
              textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 17)),
              extensions: const [Mood.day],
            ),
            home: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Panel(
                    child: LoadRing(
                      done: [
                        for (var i = 0; i < load; i++)
                          const Job('x', Energy.low),
                      ],
                      energy: Energy.mid,
                      house: house,
                      today: DateTime(2026, 12, 23),
                      birth: BirthData(
                        date: DateTime(1994, 6, 10),
                        city: cities.first,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        check();
        expect(tester.takeException(), isNull);
      }
    }

    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    for (final scale in [1.25, 1.5]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await open(tester);
      check();
    }

    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await open(tester);
      await tester.ensureVisible(find.text('Bu ayın özeti'));
      await tester.tap(find.text('Bu ayın özeti'));
      await tester.pumpAndSettle();
      check();
      await tap(tester, find.byTooltip('Önceki ay'));
      check();
    }
    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    await open(tester);

    double left(String day) => tester.getRect(find.text(day)).left;
    double right(String day) => tester.getRect(find.text(day)).right;
    expect(left('Sa') - right('Pt'), greaterThan(4));
    expect(left('Ça') - right('Sa'), greaterThan(4));
  });
}
