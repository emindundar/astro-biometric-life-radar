import 'package:camera/camera.dart';
import 'package:astro/src/features/sky/eye.dart';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/where.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/sky/look_up.dart';
import 'package:astro/src/features/sky/look_up_screen.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:astro/src/features/sky/window_painter.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'heard.dart';

final istanbul = cities.firstWhere((c) => c.name == 'İstanbul');

List<double> feel(
  double azimuth,
  double altitude, {
  double pull = 48,
  double trust = 2,
}) {
  final hold = Hold.towards(azimuth, altitude);
  final north = Overhead(DateTime.utc(2026, 12, 23, 18), istanbul).compassError;
  final flat = hold.see(north, 0);
  Vec m = (
    x: flat.x * 0.53 - hold.up.x * 0.85,
    y: flat.y * 0.53 - hold.up.y * 0.85,
    z: flat.z * 0.53 - hold.up.z * 0.85,
  );
  return [
    hold.up.x,
    hold.up.y,
    hold.up.z,
    m.x * pull,
    m.y * pull,
    m.z * pull,
    trust,
  ];
}

class _Camera extends CameraController {
  _Camera()
    : super(
        const CameraDescription(
          name: 'back',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
        ),
        ResolutionPreset.low,
      ) {
    value = value.copyWith(previewSize: const Size(1280, 720));
  }

  bool isClosed = false;

  @override
  Future<void> dispose() async {
    isClosed = true;
    super.dispose().ignore();
  }
}

void main() {
  tzdata.initializeTimeZones();
  final home = tz.getLocation('Europe/Istanbul');
  late DateTime now;
  late StreamController<List<double>> compass;
  late Future<Spot> Function() where;

  setUp(() {
    now = tz.TZDateTime(home, 2026, 12, 23, 21);
    SharedPreferences.setMockInitialValues({'place': 'İstanbul'});
    compass = StreamController<List<double>>.broadcast(sync: true);
  });
  tearDown(() => compass.close());

  Future<CameraController?> Function() eye = () async => null;

  Future<void> open(
    WidgetTester tester, {
    bool hasCompass = true,
    double textScale = 1,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          whereProvider.overrideWithValue(({bool quiet = false}) => where()),
          eyeProvider.overrideWithValue(() => eye()),
          compassProvider.overrideWithValue(
            hasCompass
                ? compass.stream
                : Stream.error(PlatformException(code: 'no-compass')),
          ),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(375, 667),
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: const LookUpScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> point(WidgetTester tester, List<double> felt) async {
    for (var i = 0; i < 60; i++) {
      compass.add(felt);
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  Overhead sky() => Overhead(now, istanbul);
  Finder words(String text) => find.textContaining(text);

  testWidgets('pointing the phone at a light finds it, turning away loses it', (
    tester,
  ) async {
    await open(tester);
    final first = sky().visible.first;
    final at = first.place;
    await point(tester, feel(at.azimuth + 60, at.altitude));
    expect(words('Aradığımız: ${first.name}'), findsOneWidget);
    expect(words('Daha solda'), findsOneWidget);
    await point(tester, feel(at.azimuth, at.altitude));
    expect(words('İşte ${first.name}!'), findsOneWidget);
    expect(words(first.fact), findsOneWidget);
    await point(tester, feel(at.azimuth + 9, at.altitude));
    expect(words('İşte ${first.name}!'), findsOneWidget);
    await point(tester, feel(at.azimuth + 180, 10));
    expect(words('Arkanda'), findsOneWidget);
  });

  testWidgets('a found light rings once, however the compass wobbles', (
    tester,
  ) async {
    final heard = listen(tester);
    await open(tester);
    final at = sky().visible.first.place;
    await point(tester, feel(at.azimuth, at.altitude));
    for (var i = 0; i < 6; i++) {
      await point(
        tester,
        feel(at.azimuth, at.altitude, trust: i.isEven ? 0 : 2),
      );
    }
    expect(heard, ['star']);
  });

  testWidgets('without a compass the finger turns the sky', (tester) async {
    await open(tester, hasCompass: false);
    expect(words('parmağınla kaydır'), findsOneWidget);
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<WindowPainter>()
        .single;
    final before = painter.hold.value;
    await tester.dragFrom(const Offset(180, 200), const Offset(-100, 60));
    await tester.pump(const Duration(milliseconds: 100));
    expect(painter.hold.value.azimuth, greaterThan(before.azimuth));
    expect(painter.hold.value.altitude, greaterThan(before.altitude));
  });

  testWidgets('metal nearby is told, not hidden', (tester) async {
    await open(tester);
    final at = sky().visible.first.place;
    await point(tester, feel(at.azimuth + 60, at.altitude, pull: 200));
    expect(words('mıknatıs'), findsOneWidget);
    await point(tester, feel(at.azimuth, at.altitude, pull: 200));
    expect(words('İşte'), findsNothing);
  });

  testWidgets('an uncalibrated compass never says "here it is"', (
    tester,
  ) async {
    await open(tester);
    final at = sky().visible.first.place;
    await point(tester, feel(at.azimuth, at.altitude, trust: 0));
    expect(words('sekiz çizer'), findsOneWidget);
    expect(words('İşte'), findsNothing);
    await point(tester, feel(at.azimuth, at.altitude));
    expect(words('İşte'), findsOneWidget);
  });

  testWidgets('without a reading of the magnet the finger still works', (
    tester,
  ) async {
    await open(tester);
    await point(tester, [0, 1, 0, 0, 0, 0, 0]);
    expect(words('parmağınla kaydır'), findsOneWidget);
  });

  testWidgets('a phone held as for reading is raised, not turned around', (
    tester,
  ) async {
    await open(tester);
    final at = sky().visible.first.place;
    await point(tester, feel(at.azimuth, -60));
    expect(words('yukarı kaldır'), findsOneWidget);
    expect(words('Arkanda'), findsNothing);
  });

  testWidgets('the screen always says where the phone looks', (tester) async {
    await open(tester);
    for (final (azimuth, altitude, text) in [
      (135.0, 30.0, 'Güneydoğu, gökyüzü'),
      (270.0, 0.0, 'Batı, ufuk çizgisi'),
      (45.0, -50.0, 'Kuzeydoğu, ufkun altı'),
      (10.0, -85.0, 'Ayağının altına bakıyorsun'),
      (10.0, 85.0, 'Tam tepene bakıyorsun'),
    ]) {
      await point(tester, feel(azimuth, altitude));
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('by day a lowered phone is still told to be raised', (
    tester,
  ) async {
    now = tz.TZDateTime(home, 2026, 12, 23, 12);
    await open(tester);
    await point(tester, feel(180, -70));
    expect(words('Telefonunu yukarı kaldır'), findsOneWidget);
  });

  testWidgets('the sun under our feet can be found', (tester) async {
    await open(tester);
    final chip = find.text('Güneş');
    await tester.scrollUntilVisible(
      chip,
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 100));
    await point(tester, feel(sky().sun.azimuth, sky().sun.altitude));
    expect(words('yukarı kaldır'), findsNothing);
    expect(words('İşte Güneş!'), findsOneWidget);
    expect(words('ufkun altında'), findsOneWidget);
  });

  testWidgets('a camera that will not open says so and changes nothing', (
    tester,
  ) async {
    await open(tester);
    await point(tester, feel(180, 30));
    await tester.tap(find.byTooltip('Kamerayı aç'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(words('Kamerayı açamadım'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    expect(words('Kamerayı açamadım'), findsNothing);
    expect(find.byTooltip('Kamerayı aç'), findsOneWidget);
  });

  testWidgets('one camera at a time, and none behind a hidden app', (
    tester,
  ) async {
    final cameras = <_Camera>[];
    final gate = Completer<void>();
    eye = () async {
      final camera = _Camera();
      cameras.add(camera);
      await gate.future;
      return camera;
    };
    addTearDown(() => eye = () async => null);
    await open(tester);
    await point(tester, feel(180, 30));
    await tester.tap(find.byTooltip('Kamerayı aç'));
    await tester.pump();
    void move(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    move([AppLifecycleState.inactive, AppLifecycleState.hidden]);
    move([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump();
    expect(cameras, hasLength(1));
    move([AppLifecycleState.inactive, AppLifecycleState.hidden]);
    gate.complete();
    await tester.pump();
    expect(cameras.single.isClosed, isTrue);
    move([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump();
    expect(cameras, hasLength(2));
    await tester.pump();
    await tester.tap(find.text('İstanbul gökyüzü'));
    await tester.pump();
    expect(cameras.last.isClosed, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(cameras.every((camera) => camera.isClosed), isTrue);
  });

  testWidgets('a city with another clock is not kept', (tester) async {
    await open(tester);
    await tester.tap(find.text('İstanbul gökyüzü'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'berlin');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Berlin'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(words('saatinden farklı'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('place'), 'İstanbul');
  });

  test('the city overhead is the one whose clock the phone keeps', () {
    final berlin = cities.firstWhere((c) => c.name == 'Berlin');
    expect(cityOverhead(berlin, istanbul, now), istanbul);
    expect(cityOverhead(istanbul, berlin, now), istanbul);
    expect(cityOverhead(berlin, null, now), isNull);
  });

  test('by day the moon is far from the sun, at dusk faint stars wait', () {
    for (var hour = 0; hour < 24 * 60; hour++) {
      final sky = Overhead(DateTime.utc(2027, 1, 1, hour), istanbul);
      for (final sight in sky.visible) {
        if (!sky.isDark) {
          expect(sight.body, 'moon');
          expect(apart(sight.place, sky.sun), greaterThan(45));
        } else if (sky.sun.altitude > -11) {
          expect(sight.name, isNot(anyOf('Ülker', 'Büyük Ayı', 'Kasiyopeya')));
        }
      }
    }
  });

  testWidgets('by day nobody is sent to the sun', (tester) async {
    now = tz.TZDateTime(home, 2026, 12, 23, 12);
    await open(tester);
    expect(sky().visible.where((s) => s.body != 'moon'), isEmpty);
    await point(tester, feel(sky().sun.azimuth, sky().sun.altitude));
    expect(words('çıplak gözle bakma'), findsOneWidget);
  });

  testWidgets('the phone may tell the city, and only its name is kept', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    where = () async => (latitude: 40.98, longitude: 29.12);
    await open(tester);
    await tester.tap(find.text('Konumumdan bul'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('İstanbul gökyüzü'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'here'});
    expect(prefs.getString('here'), 'İstanbul');
  });

  testWidgets('without permission or place the list is still there', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester);
    for (final (answer, text) in [
      (() => throw PlatformException(code: 'denied'), 'Konum izni yok'),
      (() => throw PlatformException(code: 'unknown'), 'bulamadım'),
      (() async => (latitude: -33.9, longitude: 18.4), 'yakınında bir şehir'),
    ]) {
      where = answer;
      await tester.tap(find.text('Konumumdan bul'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(words(text), findsOneWidget);
      expect(find.text('Ankara'), findsOneWidget);
    }
  });

  test('every city is the nearest to itself, the open sea has none', () {
    for (final city in cities) {
      expect(
        nearestCity((latitude: city.latitude, longitude: city.longitude)),
        city,
      );
    }
    expect(nearestCity((latitude: 0, longitude: -30)), isNull);
  });

  testWidgets('the city is asked, never guessed, and kept', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester);
    expect(find.text('Şu an neredesin?'), findsOneWidget);
    await tester.ensureVisible(find.text('İstanbul'));
    await tester.tap(find.text('İstanbul'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('İstanbul gökyüzü'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('place'), 'İstanbul');
  });

  testWidgets('in another time zone the old city is asked again', (
    tester,
  ) async {
    now = tz.TZDateTime(tz.getLocation('Europe/Berlin'), 2026, 12, 23, 21);
    await open(tester);
    expect(find.text('Şu an neredesin?'), findsOneWidget);
  });

  testWidgets('the city question fits a small phone at large text', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Ankara'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Ankara'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ankara gökyüzü'), findsOneWidget);
  });

  testWidgets('large text fits, and buttons are large enough', (tester) async {
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  test('what has set is seen through the ground', () async {
    final sky = Overhead(DateTime.utc(2026, 12, 23, 21), istanbul);
    expect(sky.sun.altitude, lessThan(-20));
    Future<int> colorAt(double azimuth, double altitude) async {
      final recorder = ui.PictureRecorder();
      WindowPainter(
        sky,
        ValueNotifier(Hold.towards(azimuth, altitude)),
        target: null,
        found: false,
        textScaler: TextScaler.noScaling,
      ).paint(Canvas(recorder), const Size(100, 200));
      final image = await recorder.endRecording().toImage(100, 200);
      final bytes = (await image.toByteData())!;
      return bytes.getUint32((80 * 100 + 50) * 4);
    }

    expect(await colorAt(sky.sun.azimuth, sky.sun.altitude), 0xFFD36BFF);
    expect(await colorAt(sky.sun.azimuth + 24, -37), 0x1C2440FF);
  });
}
