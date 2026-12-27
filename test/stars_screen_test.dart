import 'package:astro/src/features/stars/chart_table.dart';
import 'package:astro/src/ui/explain.dart';
import 'package:astro/src/features/stars/natal.dart';
import 'package:astro/src/features/stars/rise_screen.dart';
import 'package:astro/src/features/chart/rise.dart';
import 'dart:convert';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/features/moon/moon_days.dart';
import 'package:astro/src/features/moon/moon_screen.dart';
import 'package:astro/src/features/moon/moon_texts.dart';
import 'package:astro/src/features/stars/birth_chart.dart';
import 'package:astro/src/features/stars/birth_wheel.dart';
import 'package:astro/src/features/time/touch.dart';
import 'package:astro/src/features/time/touch_texts.dart';
import 'package:astro/src/features/stars/know_screen.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/reading_card.dart';
import 'package:astro/src/features/stars/reading_texts.dart';
import 'package:astro/src/features/stars/sign_section.dart';
import 'package:astro/src/features/stars/week.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:astro/src/features/weather/weather.dart';
import 'package:astro/src/features/year/sky_year.dart';
import 'package:astro/src/features/year/year_screen.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  final koc = BirthData(
    date: DateTime(1995, 4, 10),
    minutes: 14 * 60,
    city: istanbul,
  );
  late DateTime now;
  final shared = <int>[];
  Future<String> Function()? download;

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    BirthData? birth,
    Energy? energy,
    double scale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        downloadProvider.overrideWithValue(
          () => download?.call() ?? Future.error('offline'),
        ),
        yearMakerProvider.overrideWithValue(
          (birth, year) async => SkyYear(birth, year),
        ),
        shareProvider.overrideWithValue((png, _) async {
          shared.add(png.length);
        }),
      ],
    );
    addTearDown(box.dispose);
    final state = box.read(appStateProvider.notifier);
    await state.saveBirth(birth ?? koc);
    if (energy != null) await state.saveDay(now, DayEntry(energy, true));
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget page(int page) => ProviderScope(
    overrides: [signPageProvider.overrideWithBuild((_, _) => page)],
    child: SignSection(now: now),
  );

  setUp(() => now = DateTime(2027, 2, 15, 9));

  testWidgets('the city of the weather changes where the weather is read', (
    tester,
  ) async {
    final start = now.toUtc().toIso8601String();
    final near = [
      for (final city in cities)
        if (cityOverhead(null, city, now) != null) city,
    ];
    if (near.length < 2) {
      markTestSkipped('needs two cities on the clock of this computer');
      return;
    }
    final [here, there, ...] = near;
    download = () async => jsonEncode({
      'from': start,
      'cities': {
        for (final (name, degrees) in [(here.name, 11), (there.name, 3)])
          name: ['o' * 36, List.filled(36, degrees)],
      },
    });
    addTearDown(() => download = null);
    await show(
      tester,
      page(0),
      birth: BirthData(date: koc.date, minutes: koc.minutes, city: here),
    );
    expect(
      find.textContaining('${here.name}: şu an 11 derece.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Konumu güncelle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konumu güncelle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), there.name);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(there.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(there.name).last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('${there.name}: şu an 3 derece.'),
      findsOneWidget,
    );
  });

  testWidgets('who flew to another clock can still say where they are', (
    tester,
  ) async {
    final foreign = cities.firstWhere(
      (city) => cityOverhead(null, city, now) == null,
    );
    await show(
      tester,
      page(0),
      birth: BirthData(date: koc.date, minutes: koc.minutes, city: foreign),
    );
    expect(find.textContaining('${foreign.name} saatinden'), findsOneWidget);
    await tester.ensureVisible(find.text('Konumu güncelle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konumu güncelle'));
    await tester.pumpAndSettle();
    expect(find.text('Konumumdan bul'), findsOneWidget);
  });

  testWidgets('the reading tells what, why, the retrograde and the areas', (
    tester,
  ) async {
    await show(tester, page(0), energy: Energy.high);
    final reading = Reading(Natal(koc), now);
    for (final words in [
      reading.title,
      reading.text,
      reading.moon,
      reading.forEnergy(Energy.high)!,
      'Merkür retrosu',
      'Aşk',
      'İş',
      'Enerji',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
    expect(find.textContaining(reading.why), findsOneWidget);
    expect(find.textContaining('Dıştaki toplar'), findsNothing);
    final ask = find.text(reading.why);
    final data = tester.getSemantics(ask).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    await tester.ensureVisible(ask);
    await tester.tap(ask);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nedir?'), findsOneWidget);
    expect(find.textContaining('Dıştaki toplar'), findsOneWidget);
  });

  testWidgets('before the energy is chosen nothing is said about it', (
    tester,
  ) async {
    await show(tester, page(0));
    expect(find.textContaining('bugünkü enerjin'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a day of the week ahead is opened by touch, $scale', (
      tester,
    ) async {
      await show(tester, page(0), scale: scale);
      final toys = find.descendant(
        of: find.byType(WeekPanel),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.selected != null,
        ),
      );
      final week = Week(Natal(koc), now);
      expect(toys, findsNWidgets(7));
      for (final (i, day) in week.days.indexed) {
        await tester.ensureVisible(toys.at(i));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(toys.at(i));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(day.plan), findsOneWidget);
      }
    });
  }

  testWidgets('the reading is shared as a picture', (tester) async {
    shared.clear();
    await show(tester, page(0));
    final button = find.text('Yorumumu paylaş');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(button);
      for (var i = 0; i < 100 && shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    expect(shared, hasLength(1));
  });

  testWidgets('the picture does not change with the birth year', (
    tester,
  ) async {
    Future<List<int>> draw(int year) async => (await tester.runAsync(
      () => drawReadingCard(
        _Fixed(
          Natal(BirthData(date: DateTime(year, 4, 10), city: istanbul)),
          now,
        ),
      ),
    ))!;
    expect(await draw(1995), await draw(1988));
  });

  test('a day that points at the birthday hides the sign in the picture', () {
    final natal = Natal(koc);
    final days = [
      for (var i = 0; i < 365; i++) Reading(natal, DateTime(2027, 1, 1 + i)),
    ];
    final telling = days.where((r) => r.pointsAtBirthday);
    expect(telling.length, inInclusiveRange(1, 12));
    expect(telling.every((r) => r.shownSign == null), isTrue);
    expect(
      telling.any((r) => r.day.month == 4 && (r.day.day - 10).abs() <= 1),
      isTrue,
    );
    expect(
      days.where((r) => !r.pointsAtBirthday).every((r) => r.shownSign == 'Koç'),
      isTrue,
    );
  });

  testWidgets('on such a day the screen says why the sign is missing', (
    tester,
  ) async {
    final natal = Natal(koc);
    now = [
      for (var i = 0; i < 365; i++) DateTime(2027, 1, 1 + i, 9),
    ].firstWhere((day) => Reading(natal, day).pointsAtBirthday);
    await show(tester, page(0));
    expect(find.textContaining('burcunu yazmıyor'), findsOneWidget);
    expect(find.textContaining('Resimde burcun'), findsNothing);
  });

  testWidgets('another reading makes another picture', (tester) async {
    final natal = Natal(koc);
    final pictures = [
      for (final day in [DateTime(2027, 2, 15), DateTime(2027, 2, 17)])
        (await tester.runAsync(() => drawReadingCard(Reading(natal, day))))!,
    ];
    expect(pictures.first, isNot(pictures.last));
  });

  test('every sign has its own toy', () {
    expect(signArt.keys, signTexts.keys);
    expect(signArt.values.toSet(), hasLength(12));
  });

  testWidgets('a tapped sign toy stays itself', (tester) async {
    await show(tester, page(1));
    final toy = find.byWidgetPredicate((w) => w is Art && w.name == 'aries');
    final before = toy.evaluate().length;
    await tester.ensureVisible(toy.first);
    await tester.pumpAndSettle();
    await tester.tap(toy.first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(toy.evaluate(), hasLength(before));
    expect(
      find.byWidgetPredicate((w) => w is Art && w.name == 'cheer'),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 3));
  });

  for (final open in [0, 1, 2]) {
    testWidgets('large text fits a small phone: page $open', (tester) async {
      await show(tester, page(open), energy: Energy.low, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  test('the morning notice carries the headline of that very day', () {
    final natal = Natal(koc);
    final mornings = morningsFrom(
      now,
      minutes: 510,
      answeredToday: true,
      bornOn: koc.date,
      natal: natal,
    );
    final first = mornings.first;
    expect(first.text, contains(Reading(natal, first.at).title));
    expect(mornings.map((m) => m.text).toSet().length, greaterThan(9));
    expect(first.text, startsWith('Günaydın!'));
    final evenings = [
      for (var i = 0; i < 365; i += 14)
        ...morningsFrom(
          DateTime(2027, 1, 1 + i),
          minutes: 21 * 60,
          answeredToday: false,
          bornOn: koc.date,
          natal: natal,
        ),
    ];
    for (final evening in evenings) {
      expect(evening.text, isNot(contains('?.')));
      expect(evening.text, isNot(contains('Günaydın')));
    }
  });

  testWidgets('the birth chart is walked from planet to planet', (
    tester,
  ) async {
    await show(tester, page(1));
    expect(find.text('Koç burcusun'), findsOneWidget);
    final chart = BirthChart(koc);
    final wheel = find.byType(BirthWheel);
    BirthWheel shown() => tester.widget(wheel);
    final toy = find.descendant(
      of: wheel,
      matching: find.byWidgetPredicate(
        (w) => w is Art && w.name == 'tab_venus',
      ),
    );
    await tester.ensureVisible(wheel);
    await tester.tapAt(tester.getCenter(toy));
    await tester.pumpAndSettle();
    expect(shown().open, Planet.venus);
    final sign = chart.seats[Planet.venus]!.sign;
    expect(find.text('Venüs ${signPlaces[sign]}'), findsOneWidget);
    final link = chart.linksOf(Planet.venus).first;
    final other = link.a == Planet.venus ? link.b : link.a;
    final row = find.textContaining(
      '${planetNames[other]}, ${angleNames[link.angle]}',
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(shown().open, other);
    expect(wheel.hitTestable(), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the Moon calendar follows the finger, size $scale', (
      tester,
    ) async {
      now = DateTime(2027, 1, 20, 9);
      await show(tester, const MoonScreen(), scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Bugün, '), findsOneWidget);
      final label = find.bySemanticsLabel(RegExp('^Bugün, .*Ay .*aydınlık'));
      expect(label, findsOneWidget);
      await tester.drag(label, const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bugün, '), findsNothing);
      while (find.textContaining('Dolunay, ').evaluate().isEmpty) {
        await tester.tap(find.byTooltip('Sonraki gün'));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining(fullWords), findsOneWidget);
      final other = find.byTooltip('Sonraki ay');
      await tester.ensureVisible(other);
      await tester.pumpAndSettle();
      await tester.tap(other);
      await tester.pumpAndSettle();
      final fresh = find.textContaining('yeni ay ve tutulma');
      await tester.ensureVisible(fresh);
      await tester.pumpAndSettle();
      await tester.tap(fresh);
      await tester.pumpAndSettle();
      expect(find.textContaining(eclipseWords[Eclipse.sun]!), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final minutes in [14 * 60, null]) {
    testWidgets('a year is walked page by page, hour $minutes', (tester) async {
      now = DateTime(2026, 12, 27, 9);
      await show(
        tester,
        page(0),
        scale: minutes == null ? 1 : 2,
        birth: BirthData(date: koc.date, minutes: minutes, city: istanbul),
      );
      final link = find.text('2027 yılımı aç');
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('Büyüdüğün yer'), findsOneWidget);
      expect(tester.takeException(), isNull);
      while (find.text('Devam').evaluate().isNotEmpty) {
        await tester.tap(find.text('Devam'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.text('Ay ay göster'));
      await tester.pumpAndSettle();
      expect(find.text('Yılın ay ay'), findsOneWidget);
      final entry = find.byType(Ask).first;
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Neden bakılır?'), findsOneWidget);
      await tester.ensureVisible(find.text('Anladım'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Anladım'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('August 2027'), findsOneWidget);
      expect(
        find.textContaining('Doğum saatin olmadığı için'),
        minutes == null ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 9; i++) {
        if (find.byTooltip('Geri').evaluate().isEmpty) break;
        await tester.tap(find.byTooltip('Geri'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(YearScreen), findsNothing);
    });
  }

  testWidgets('the three signs are shared from the chart', (tester) async {
    shared.clear();
    await show(tester, page(1));
    final share = find.text('Üçlümü paylaş');
    await tester.ensureVisible(share);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(share);
      for (var i = 0; i < 50 && shared.isEmpty; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
    });
    expect(shared, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a year survives hasty taps and a birth that changes', (
    tester,
  ) async {
    now = DateTime(2026, 12, 27, 9);
    await show(tester, const YearScreen(2027));
    void press(String label) => tester
        .widget<PushButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(PushButton),
          ),
        )
        .onPressed!();
    while (find.text('Devam').evaluate().isNotEmpty) {
      press('Devam');
      press('Devam');
      await tester.pumpAndSettle();
    }
    press('Ay ay göster');
    press('Ay ay göster');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Yılın ay ay'), findsOneWidget);
    final box = ProviderScope.containerOf(
      tester.element(find.byType(YearScreen)),
    );
    await box
        .read(appStateProvider.notifier)
        .saveBirth(BirthData(date: koc.date, city: istanbul));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Yılın ay ay'), findsOneWidget);
    await box.read(appStateProvider.notifier).deleteEverything();
    await tester.pumpAndSettle();
    expect(find.text('Yılına bakıyorum...'), findsNothing);
  });

  testWidgets('the last page of the year closes with one tap', (tester) async {
    now = DateTime(2026, 12, 27, 9);
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => openYear(context, 2027),
          child: const Text('aç'),
        ),
      ),
    );
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    while (find.text('Devam').evaluate().isNotEmpty) {
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Ay ay göster'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bitir'));
    await tester.pumpAndSettle();
    expect(find.text('aç'), findsOneWidget);
  });

  testWidgets('another day never says this evening', (tester) async {
    now = DateTime(2027, 1, 1, 9);
    await show(tester, const MoonScreen());
    while (find.textContaining('gökyüzünde dolunay var').evaluate().isEmpty) {
      await tester.tap(find.byTooltip('Sonraki gün'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('O akşam'), findsOneWidget);
  });

  testWidgets('midnight passes while the Moon calendar is open', (
    tester,
  ) async {
    now = DateTime(2027, 1, 20, 23, 58);
    await show(tester, const MoonScreen());
    now = DateTime(2027, 1, 21, 0, 5);
    await tester.tap(find.byTooltip('Sonraki gün'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bugün, '), findsOneWidget);
    await tester.tap(find.byTooltip('Önceki gün'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bugün, '), findsNothing);
  });

  testWidgets('an unsure Sun sign is never counted from as if sure', (
    tester,
  ) async {
    now = DateTime(2027, 1, 20, 9);
    await show(
      tester,
      const MoonScreen(),
      birth: BirthData(date: DateTime(1995, 4, 20), city: istanbul),
    );
    expect(find.textContaining('Güneş burcundan sayınca'), findsNothing);
    expect(find.textContaining(RegExp('Güneş burcun .* ise')), findsWidgets);
  });

  testWidgets('the reading leads to the Moon calendar', (tester) async {
    await show(tester, page(0));
    final link = find.text('Ay takvimini aç');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(MoonScreen), findsOneWidget);
  });

  testWidgets('the reading tells what is computed and what is belief', (
    tester,
  ) async {
    await show(tester, page(0), scale: 2);
    final button = find.text('Nereden biliyoruz?');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final known in knownWords) {
      expect(find.text(known.title), findsOneWidget);
      expect(isBanned(known.text), isFalse);
    }
  });

  testWidgets('the whole table is one tap away, only with the hour', (
    tester,
  ) async {
    await show(tester, page(1));
    final link = find.text('Bütün sayıları gör');
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    for (final words in ['Yerler', 'Ev başlangıçları', 'Açılar', 'Şiron']) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
    for (final (row, told) in [
      ('Şiron', 'Hassas olduğun'),
      ('7. ev', 'ikili ilişkiler'),
      ('Açılar', 'kavuşum 0'),
    ]) {
      final line = find.text(row).last;
      await tester.ensureVisible(line);
      await tester.tap(line);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Neden bakılır?'), findsOneWidget, reason: row);
      expect(find.textContaining(told), findsWidgets, reason: row);
      await tester.ensureVisible(find.text('Anladım'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Anladım'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Nedir?'), findsNothing);
    }
  });

  testWidgets('the table and its answers fit a small screen and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.75;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(tester, const ChartTableScreen());
    for (final row in ['Güneş', 'Şiron', '12. ev']) {
      await tester.ensureVisible(find.text(row).first);
      await tester.tap(find.text(row).first);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(find.text('Anladım'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Anladım'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('without the hour there is no table', (tester) async {
    await show(
      tester,
      page(1),
      birth: BirthData(date: DateTime(1995, 6, 10), city: istanbul),
    );
    expect(find.text('Bütün sayıları gör'), findsNothing);
  });

  testWidgets('without the hour the chart says what is missing', (
    tester,
  ) async {
    await show(
      tester,
      page(1),
      birth: BirthData(date: DateTime(1995, 4, 20), city: istanbul),
    );
    expect(find.text('İki burcun sınırındasın'), findsOneWidget);
    expect(
      find.textContaining('yükselenin ve evler burada yok'),
      findsOneWidget,
    );
    expect(find.textContaining('. ev'), findsNothing);
    expect(find.text('Doğum saatimi ekle'), findsOneWidget);
    expect(find.text('Yükselenini ara'), findsOneWidget);
  });

  testWidgets('the hour can be searched, and is never chosen for the user', (
    tester,
  ) async {
    final birth = BirthData(date: DateTime(1995, 6, 10), city: istanbul);
    await show(tester, const RiseScreen(), birth: birth);
    final day = RiseDay(birth);
    String? told() => tester
        .widgetList<Text>(find.textContaining('Bu saatte doğduysan'))
        .single
        .data;
    expect(told(), endsWith(day.signAt(12 * 60)));

    for (final rise in day.rises) {
      for (final minute in [rise.from, rise.to - 1]) {
        final next = signs[(signs.indexOf(rise.sign) + 1) % 12];
        tester.widget<Slider>(find.byType(Slider)).onChanged!(
          minute.toDouble(),
        );
        await tester.pump();
        expect(told(), endsWith(rise.sign));
        expect(find.byKey(ValueKey(next)), findsNothing, reason: rise.sign);
        if (day.east[minute] % 30 < 4) continue;
        final toy = tester.getRect(find.byKey(ValueKey(rise.sign)).first);
        final clock = tester.getRect(find.text(clockAt(minute)).first);
        expect(toy.top, lessThan(clock.top - 70), reason: rise.sign);
      }
    }

    await tester.ensureVisible(find.text('Sabah'));
    await tester.tap(find.text('Sabah'));
    await tester.pump();
    final left = {for (final r in day.within(300, 720)) r.sign}.length;
    expect(find.textContaining('on iki burçtan $left tanesi'), findsOneWidget);
    await tester.ensureVisible(find.text('Gece'));
    await tester.tap(find.text('Gece'));
    await tester.pump();
    expect(find.text('Oğlak'), findsOneWidget);
    expect(told(), endsWith(day.signAt(180)));
    await tester.ensureVisible(find.text('Sabah'));
    await tester.tap(find.text('Sabah'));
    await tester.pump();
    final early = find.text('İkizler');
    await tester.ensureVisible(early);
    await tester.tap(early);
    await tester.pump(const Duration(seconds: 1));
    final at = tester.widget<Slider>(find.byType(Slider)).value;
    expect(at, greaterThanOrEqualTo(300));
    final row = find.text('Yengeç');
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pump(const Duration(seconds: 1));
    expect(told(), endsWith('Yengeç'));

    final box = ProviderScope.containerOf(
      tester.element(find.byType(RiseScreen)),
    );
    expect(box.read(natalProvider)!.birth.minutes, isNull);
  });

  testWidgets('the reading page has one red button, near the reading', (
    tester,
  ) async {
    await show(tester, page(0));
    final red = tester
        .widgetList<PushButton>(find.byType(PushButton))
        .where((button) => !button.second);
    expect(red, hasLength(1));
    expect(
      tester.getTopLeft(find.text('Yorumumu paylaş')).dy,
      lessThan(tester.getTopLeft(find.text('Ay bugün nerede?')).dy),
    );
  });

  testWidgets('once the hour is known the search closes itself', (
    tester,
  ) async {
    final birth = BirthData(date: DateTime(1995, 6, 10), city: istanbul);
    await show(tester, page(1), birth: birth);
    await tester.ensureVisible(find.text('Yükselenini ara'));
    await tester.tap(find.text('Yükselenini ara'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final box = ProviderScope.containerOf(
      tester.element(find.byType(RiseScreen)),
    );
    await tester.tap(find.text('Saatimi öğrendim'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await box
        .read(appStateProvider.notifier)
        .saveBirth(BirthData(date: birth.date, city: istanbul, minutes: 480));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(RiseScreen), findsNothing);
  });
}

class _Fixed extends Reading {
  _Fixed(super.natal, super.day);

  @override
  String get title => 'Bugün bir el uzat';

  @override
  String get text => 'Birine el uzat.';
}
