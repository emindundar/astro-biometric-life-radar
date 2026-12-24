import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/sign_screen.dart';
import 'package:astro/src/features/stars/stars_screen.dart';
import 'package:astro/src/ui/mood.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');
  final koc = BirthData(
    date: DateTime(1995, 4, 10),
    minutes: 14 * 60,
    city: istanbul,
  );
  late DateTime now;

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

  setUp(() => now = DateTime(2027, 2, 15, 9));

  testWidgets('the reading tells what, why, the retrograde and the areas', (
    tester,
  ) async {
    await show(tester, const StarsScreen(), energy: Energy.high);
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
  });

  testWidgets('before the energy is chosen nothing is said about it', (
    tester,
  ) async {
    await show(tester, const StarsScreen());
    expect(find.textContaining('bugünkü enerjin'), findsNothing);
  });

  testWidgets('without a birth hour the missing parts say so', (tester) async {
    await show(
      tester,
      const SignScreen(),
      birth: BirthData(date: DateTime(1995, 4, 20), city: istanbul),
    );
    expect(find.text('İki burcun sınırındasın'), findsOneWidget);
    expect(
      find.text('Yükselenin için doğum saatin gerekiyor.'),
      findsOneWidget,
    );
  });

  for (final screen in const [StarsScreen(), SignScreen()]) {
    testWidgets('large text fits a small phone: $screen', (tester) async {
      await show(tester, screen, energy: Energy.low, scale: 2);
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
}
