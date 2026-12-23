import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/sky/birth_sky.dart';
import 'package:astro/src/features/sky/birth_sky_screen.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;
import 'sky_now_test.dart' show istanbul;

BirthData born(int year, int month, int day, [int? hour]) => BirthData(
  date: DateTime(year, month, day),
  minutes: hour == null ? null : hour * 60,
  city: istanbul,
);

void main() {
  test('the sky is the one over the city at that very moment', () {
    final noon = BirthSky(born(1995, 6, 10, 13));
    expect(noon.at, DateTime.utc(1995, 6, 10, 10));
    expect(noon.sky.sun.altitude, greaterThan(70));
    expect(noon.title, 'Gündüz doğdun');
    expect(noon.words, contains('Güneş ışığının ardında'));

    final night = BirthSky(born(1995, 6, 10, 23));
    expect(night.title, 'Gece doğdun');
    expect(night.sky.bodies['jupiter']!.altitude, greaterThan(20));
    expect(night.planets, contains('Jüpiter'));
    expect(night.words, isNot(contains('Güneş ışığının ardında')));
  });

  test('an unknown hour is said, not made up', () {
    final sky = BirthSky(born(1995, 6, 10));
    expect(sky.at, DateTime.utc(1995, 6, 10, 19));
    expect(sky.title, 'O günün akşamı');
    expect(sky.words, startsWith('Doğum saatin yok, saat 22.00\'yi çizdim.'));
  });

  test('the words keep the rules in every month', () {
    for (var month = 1; month <= 12; month++) {
      for (final hour in [null, 0, 6, 12, 18]) {
        final sky = BirthSky(born(1920 + month * 8, month, 15, hour));
        expect(isBanned('${sky.title} ${sky.words} ${sky.planets}'), isFalse);
      }
    }
  });

  test('turning goes through the hours and comes back to the moment', () {
    final sky = BirthSky(born(1995, 6, 10, 13));
    expect(sky.turned(0), same(sky.sky));
    expect(sky.turned(-12).sun.altitude, isNegative);
  });

  test('the lit side of the Moon looks at the Sun, even below the horizon', () {
    double apart(
      ({double altitude, double azimuth}) a,
      ({double altitude, double azimuth}) b,
    ) {
      const degree = pi / 180;
      final (h, t) = (a.altitude * degree, b.altitude * degree);
      return acos(
            sin(h) * sin(t) +
                cos(h) * cos(t) * cos((a.azimuth - b.azimuth) * degree),
          ) /
          degree;
    }

    for (var month = 1; month <= 12; month++) {
      final sky = BirthSky(born(1994, month, 12, 22)).sky;
      final moon = sky.bodies['moon']!;
      final from = (altitude: moon.altitude, azimuth: moon.azimuth);
      final sun = (altitude: sky.sun.altitude, azimuth: sky.sun.azimuth);
      final next = stepTowards(moon, sky.sun);
      expect(apart(from, sun) - apart(next, sun), closeTo(0.05, 0.002));
    }
  });

  test('every light keeps a name that covers no other name', () {
    const words = Size(110, 41);
    for (var seed = 0; seed < 300; seed++) {
      final random = Random(seed);
      final middle = Offset(
        200 + random.nextDouble() * 600,
        200 + random.nextDouble() * 600,
      );
      final lights = [
        for (var i = 0; i < 5; i++)
          middle + Offset(random.nextDouble() * 160, random.nextDouble() * 160),
      ];
      final dots = [
        for (final at in lights) Rect.fromCircle(center: at, radius: 14),
      ];
      final taken = <Rect>[];
      for (final at in lights) {
        final spot = nameSpot(at, 14, words, dots, taken);
        expect(taken.any(spot.overlaps), isFalse, reason: 'seed $seed');
        taken.add(spot);
      }
    }
  });

  late List<Uint8List> shared;
  var fails = false;

  Future<void> open(WidgetTester tester, {double scale = 1}) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    shared = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          shareProvider.overrideWithValue((png, _) async {
            if (fails) throw Exception();
            shared.add(png);
          }),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(320, 640),
              textScaler: TextScaler.linear(scale),
            ),
            child: BirthSkyScreen(born(1995, 6, 10, 23)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  BirthSkyPainter painter(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<BirthSkyPainter>()
      .single;

  testWidgets('a finger turns the sky, letting go brings the moment back', (
    tester,
  ) async {
    await open(tester);
    final moment = painter(tester).sky;
    final map = find.bySemanticsLabel(RegExp('yıldız haritası'));
    final finger = await tester.startGesture(tester.getCenter(map));
    await finger.moveBy(const Offset(40, 0));
    await finger.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(painter(tester).sky, isNot(same(moment)));
    await finger.up();
    await tester.pumpAndSettle();
    expect(painter(tester).sky, same(moment));
  });

  testWidgets('a touch that turns nothing gives no shake', (tester) async {
    await open(tester);
    var shakes = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') shakes++;
        return null;
      },
    );
    await tester.tap(find.bySemanticsLabel(RegExp('yıldız haritası')));
    await tester.pumpAndSettle();
    expect(shakes, 0);
  });

  testWidgets('large text on a small phone fits', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picture is shared, and a failure is told', (tester) async {
    await open(tester);
    Future<void> press(String label) => tester.runAsync(() async {
      await tester.tap(find.text(label));
      await tester.pump();
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
        final button = tester.widget<PushButton>(find.byType(PushButton));
        if (button.onPressed != null) break;
      }
    });
    fails = true;
    await press('Resmini paylaş');
    expect(find.text('Paylaşılamadı.'), findsOneWidget);
    fails = false;
    await press('Yeniden dene');
    expect(shared, hasLength(1));
    expect(find.text('Paylaşılamadı.'), findsNothing);
  });

  testWidgets('the picture has story size', (tester) async {
    await tester.runAsync(() async {
      if (Platform.environment['SHARE_OUT'] != null) {
        for (final (family, file) in [
          ('Baloo2', 'Baloo2-ExtraBold'),
          ('Nunito', 'Nunito-Bold'),
        ]) {
          final loader = FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/$file.ttf'));
          await loader.load();
        }
      }
      for (final (name, birth) in [
        ('night', born(1995, 6, 10, 23)),
        ('day', born(1988, 11, 3, 10)),
        ('crowd', born(1999, 8, 11, 10)),
        ('unknown', born(1994, 11, 10)),
      ]) {
        final png = await drawBirthCard(BirthSky(birth));
        final codec = await ui.instantiateImageCodec(png);
        final image = (await codec.getNextFrame()).image;
        expect((image.width, image.height), (1080, 1920));
        if (Platform.environment['SHARE_OUT'] case final folder?) {
          File('$folder/birth-$name.png').writeAsBytesSync(png);
        }
      }
    });
  });
}
