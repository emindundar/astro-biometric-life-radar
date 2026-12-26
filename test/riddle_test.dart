import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/stars/riddle.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final days = [
    for (var i = 0; i < 400; i++) Riddle(DateTime(2026, 12, 26 + i)),
  ];

  test('every riddle has one right answer among three elements', () {
    for (final riddle in days) {
      expect(riddle.choices, hasLength(3));
      expect(riddle.choices, contains(riddle.answer));
      expect({
        for (final sign in riddle.choices) signs.indexOf(sign) % 4,
      }, hasLength(3));
    }
  });

  test('the words never give the sign away', () {
    for (final riddle in days) {
      for (final sign in signs) {
        expect(
          riddle.words.toLowerCase(),
          isNot(contains(RegExp('(^| )${sign.toLowerCase()}'))),
        );
      }
    }
  });

  test('a riddle returns after 36 days, never on the next', () {
    expect({for (final r in days.take(36)) r.words}, hasLength(36));
    for (var i = 1; i < days.length; i++) {
      expect(days[i].answer, isNot(days[i - 1].answer));
    }
    for (var place = 0; place < 3; place++) {
      final there = days.where((r) => r.choices[place] == r.answer).length;
      expect(there, inInclusiveRange(100, 170));
    }
  });

  test('the place of a sign tells nothing about the answer', () {
    for (final sign in signs) {
      final places = {
        for (final riddle in days)
          if (riddle.answer == sign) riddle.choices.indexOf(sign),
      };
      expect(places, {0, 1, 2}, reason: sign);
    }
  });

  test('the same day asks the same thing at any hour', () {
    final early = Riddle(DateTime(2026, 12, 26, 0, 5));
    final late = Riddle(DateTime(2026, 12, 26, 23, 55));
    expect(late.words, early.words);
    expect(late.choices, early.choices);
  });

  testWidgets('a wrong guess may be tried again, the right one is told', (
    tester,
  ) async {
    final sounds = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('astro/voice'),
      (call) async {
        if (call.method == 'play') sounds.add(call.arguments);
        return null;
      },
    );
    final riddle = days.first;
    final wrong = riddle.choices.firstWhere((s) => s != riddle.answer);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [Mood.day]),
        home: Scaffold(body: SingleChildScrollView(child: RiddlePanel(riddle))),
      ),
    );
    expect(find.text(riddle.words), findsOneWidget);
    await tester.tap(find.text(wrong));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('$wrong değil. Bir daha bak.'), findsOneWidget);
    expect(find.text('Arkadaşına sor'), findsOneWidget);
    await tester.tap(find.text(riddle.answer));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Bildin, ${riddle.answer}!'), findsOneWidget);
    expect(sounds, ['hmm', 'yes']);
    await tester.tap(find.text(wrong));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Bildin, ${riddle.answer}!'), findsOneWidget);
    expect(sounds, hasLength(2));
  });
}
