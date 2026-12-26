import 'dart:io';
import 'dart:ui' as ui;

import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/sky/figures.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/features/sky/sky.dart';
import 'package:astro/src/features/stars/reading.dart';
import 'package:astro/src/features/stars/reading_card.dart';
import 'package:astro/src/features/stars/riddle.dart';
import 'package:astro/src/features/stars/reading_texts.dart';
import 'package:astro/src/features/stars/birth_chart.dart';
import 'package:astro/src/features/stars/three_card.dart';
import 'package:astro/src/features/year/sky_year.dart';
import 'package:astro/src/features/year/year_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

SkyPage page(SkyFigure figure, Energy energy, DateTime first) =>
    SkyPage(figure, [
      for (var i = 0; i < starsPerFigure; i++)
        (day: first.add(Duration(days: i)), energy: energy),
    ]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Uint8List> draw(
    WidgetTester tester,
    SkyFigure figure, [
    Energy energy = Energy.mid,
    int month = 1,
  ]) async => (await tester.runAsync(
    () => drawShareCard(page(figure, energy, DateTime(2026, month))),
  ))!;

  testWidgets('the shared picture is a story-sized PNG', (tester) async {
    final png = await draw(tester, figures.first);
    final image = (await tester.runAsync(
      () async =>
          (await (await ui.instantiateImageCodec(png)).getNextFrame()).image,
    ))!;
    expect((image.width, image.height), (1080, 1920));
  });

  testWidgets('it tells neither energies nor dates', (tester) async {
    final one = await draw(tester, figures[1], Energy.low, 1);
    final other = await draw(tester, figures[1], Energy.high, 6);
    expect(one, other);
  });

  final out = Platform.environment['SHARE_OUT'];
  testWidgets('pictures for the eye', skip: out == null, (tester) async {
    for (final (family, file) in [
      ('Baloo2', 'Baloo2-ExtraBold'),
      ('Nunito', 'Nunito-Bold'),
    ]) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/$file.ttf'));
      await tester.runAsync(loader.load);
    }
    final riddles = [
      for (var i = 0; i < 36; i++) Riddle(DateTime(2027, 1, 1 + i)),
    ];
    final wordyRiddle = riddles.reduce(
      (a, b) => a.words.length > b.words.length ? a : b,
    );
    final asked = await tester.runAsync(() => drawRiddleCard(wordyRiddle));
    File('$out/bilmece.png').writeAsBytesSync(asked!);
    final year = SkyYear(
      BirthData(
        date: DateTime(1995, 6, 10),
        minutes: 600,
        city: cities.firstWhere((c) => c.name == 'İstanbul'),
      ),
      2027,
    );
    for (final minutes in [600, null]) {
      final chart = BirthChart(
        BirthData(
          date: DateTime(1995, 6, 10),
          minutes: minutes,
          city: year.birth.city,
        ),
      );
      File(
        '$out/uclu$minutes.png',
      ).writeAsBytesSync((await tester.runAsync(() => drawThreeCard(chart)))!);
    }
    File(
      '$out/yil.png',
    ).writeAsBytesSync((await tester.runAsync(() => drawYearCard(year)))!);
    for (final (i, figure) in figures.indexed) {
      File('$out/$i.png').writeAsBytesSync(await draw(tester, figure));
    }
    for (final (i, sign) in signTexts.keys.indexed) {
      final natal = Natal(
        BirthData(date: DateTime(1995, 4 + i, 5), city: cities.first),
      );
      expect(natal.sun, sign);
      final wordy = [
        for (var day = 0; day < 400; day++)
          Reading(natal, DateTime(2027, 1, 1 + day)),
      ].reduce((a, b) => a.text.length > b.text.length ? a : b);
      final png = await tester.runAsync(() => drawReadingCard(wordy));
      File('$out/burc$i.png').writeAsBytesSync(png!);
    }
  });
}
