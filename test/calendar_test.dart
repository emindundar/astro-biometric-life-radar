import 'dart:io';
import 'dart:ui' as ui;

import 'package:astro/src/features/sky/event_picture.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/core/sweep.dart';
import 'package:astro/src/features/sky/calendar_screen.dart';
import 'package:astro/src/features/sky/memory_card.dart';
import 'package:astro/src/features/sky/memory_screen.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/features/sky/sky_events.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'sky_now_test.dart' show istanbul;

void main() {
  tzdata.initializeTimeZones();
  final home = tz.getLocation('Europe/Istanbul');
  late DateTime now;
  late Future<Uint8List?> Function({required bool camera}) take;
  late List<Uint8List> shared;

  setUp(() {
    now = tz.TZDateTime(home, 2027, 8, 12, 21);
    take = ({required camera}) async => null;
    shared = [];
    SharedPreferences.setMockInitialValues({'place': 'İstanbul'});
  });

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    double width = 375,
  }) async {
    tester.view
      ..physicalSize = Size(width, 812)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          photoProvider.overrideWithValue(
            ({required camera}) => take(camera: camera),
          ),
          shareProvider.overrideWithValue((png, _) async => shared.add(png)),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: const CalendarScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<Uint8List> photo() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 90, 160),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 160), const [
          Color(0xFF1B2A5C),
          Color(0xFFE58A5B),
        ]),
    );
    final image = await recorder.endRecording().toImage(90, 160);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(label));
      for (var i = 0; i < 60; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets('the next event comes first and touching another tells it', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Bu gece yukarı bak!'), findsOneWidget);
    expect(find.textContaining('sabaha karşı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Orionid gök taşı yağmuru'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Orionid gök taşı yağmuru'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ay ışığı sönükleri gizler'), findsOneWidget);
  });

  testWidgets('everything fits when the text is doubled', (tester) async {
    SharedPreferences.setMockInitialValues({'place': 'Kahramanmaraş'});
    await open(tester, textScale: 2, width: 320);
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(find.byType(PiloSays)).dy, lessThan(200));
  });

  testWidgets('no photo is suggested while the sun is being covered', (
    tester,
  ) async {
    now = tz.TZDateTime(home, 2027, 8, 2, 11);
    await open(tester);
    expect(find.text('Bugün Güneş tutuluyor'), findsOneWidget);
    expect(find.text('Güneş tutulması'), findsOneWidget);
    expect(find.textContaining('gözlüğü'), findsOneWidget);
    expect(find.textContaining('yukarı bak'), findsNothing);
    expect(find.text('Gökyüzü anısı yap'), findsNothing);
  });

  testWidgets('a photo taken tonight becomes a card and is shared', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Gökyüzü anısı yap'));
    await tester.pumpAndSettle();
    final picture = await tester.runAsync(photo);
    take = ({required camera}) async => picture;
    await press(tester, 'Fotoğraf çek');
    expect(
      find.bySemanticsLabel('Hatıra kartın: Perseid gök taşı yağmuru'),
      findsOneWidget,
    );
    await press(tester, 'Yazıyı değiştir');
    expect(
      find.bySemanticsLabel(RegExp(r'Hatıra kartın: Ay %\d+ aydınlık')),
      findsOneWidget,
    );
    await press(tester, 'Paylaş');
    expect(shared, hasLength(1));
  });

  testWidgets('a chosen photo is not said to be from tonight', (tester) async {
    await open(tester);
    await tester.tap(find.text('Gökyüzü anısı yap'));
    await tester.pumpAndSettle();
    final picture = await tester.runAsync(photo);
    take = ({required camera}) async => picture;
    await press(tester, 'Fotoğraflarından seç');
    expect(
      find.bySemanticsLabel('Hatıra kartın: Gökyüzünden bir an'),
      findsOneWidget,
    );
    for (var i = 0; i < 4; i++) {
      await press(tester, 'Yazıyı değiştir');
      expect(find.bySemanticsLabel(RegExp('Perseid|Ay %')), findsNothing);
    }
  });

  testWidgets('going back while the words change does not bring it back', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Gökyüzü anısı yap'));
    await tester.pumpAndSettle();
    final picture = await tester.runAsync(photo);
    take = ({required camera}) async => picture;
    await press(tester, 'Fotoğraf çek');
    await tester.tap(find.text('Yazıyı değiştir'));
    await tester.pump();
    await tester.tap(find.byTooltip('Geri'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fotoğraf çek'), findsOneWidget);
  });

  testWidgets('a passed event is not the next one', (tester) async {
    now = tz.TZDateTime(home, 2027, 8, 2, 15);
    await open(tester);
    expect(find.text('10 gün sonra yukarı bak!'), findsOneWidget);
    expect(find.textContaining('gözlüğü'), findsNothing);
  });

  test('an event names a photo only while it can be seen', () {
    final meeting = skyEvents(
      DateTime.utc(2027, 1, 20),
      istanbul,
      days: 10,
    ).firstWhere((e) => e.kind == SkyEventKind.meeting);
    expect(meeting.isOn(meeting.at), isTrue);
    expect(
      meeting.isOn(meeting.at.subtract(const Duration(hours: 9))),
      isFalse,
    );
  });

  test('no copy of a photo or a backup is left behind', () async {
    final folder = Directory.systemTemp.createTempSync('photos');
    addTearDown(() => folder.deleteSync(recursive: true));
    final original = File('${folder.path}/1/IMG.HEIC')
      ..createSync(recursive: true);
    final small = File('${folder.path}/scaled_IMG.jpg')..createSync();
    final backup = File('${folder.path}/1/astro-yedek.json')..createSync();
    final other = File('${folder.path}/1/notes.db')..createSync();
    final buttons = File('${folder.path}/flutter_callback_cache.json')
      ..createSync();
    await sweepCopies(folder);
    expect(original.existsSync(), isFalse);
    expect(small.existsSync(), isFalse);
    expect(backup.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    expect(buttons.existsSync(), isTrue);
  });

  testWidgets('giving up is silent, a closed camera is told', (tester) async {
    await open(tester);
    await tester.tap(find.text('Gökyüzü anısı yap'));
    await tester.pumpAndSettle();
    await press(tester, 'Fotoğraf çek');
    expect(find.text('Perseid gök taşı yağmuru'), findsOneWidget);
    take = ({required camera}) =>
        throw PlatformException(code: 'camera_access_denied');
    await press(tester, 'Fotoğraf çek');
    expect(find.textContaining('Kamera açılamadı'), findsOneWidget);
    take = ({required camera}) async => Uint8List.fromList([1, 2, 3]);
    await press(tester, 'Fotoğraflarından seç');
    expect(find.textContaining('Bu fotoğraf açılamadı'), findsOneWidget);
  });

  test('the morning reminder tells what the sky does that day', () {
    Map<String, String> texts(DateTime from, {int minutes = 510}) => {
      for (final m in morningsFrom(
        from,
        minutes: minutes,
        answeredToday: false,
        bornOn: DateTime(1990, 1, 15),
        events: skyEvents(from, istanbul, days: 16),
      ))
        '${m.at.month}/${m.at.day}': m.text,
    };
    final august = texts(DateTime(2027, 8, 2));
    const sun = 'Bugün Güneş tutulması var. Güneş\'e gözlüksüz bakma.';
    expect(august['8/2'], sun);
    expect(texts(DateTime(2027, 8, 2), minutes: 330)['8/2'], sun);
    expect(
      august['8/12'],
      'Bu gece Perseid gök taşı yağmuru var. Kartın da hazır.',
    );
    expect(august['8/13'], isIn(reminderTexts));
    expect(
      texts(DateTime(2027, 2, 18))['2/19'],
      'Yarın sabah Ay ile Jüpiter yan yana. Kartın da hazır.',
    );
    expect(
      texts(DateTime(2028, 12, 30))['12/31'],
      'Bu akşam Tam Ay tutulması var. Kartın da hazır.',
    );
  });

  testWidgets('the card keeps story size', (tester) async {
    await tester.runAsync(() async {
      final real = Platform.environment['PHOTO'];
      final picture = real == null
          ? await photo()
          : File(real).readAsBytesSync();
      final png = await drawMemoryCard(picture, 'Eta Akuarid gök taşı yağmuru');
      final codec = await ui.instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (1080, 1920));
      if (Platform.environment['SHARE_OUT'] case final folder?) {
        File('$folder/memory.png').writeAsBytesSync(png);
      }
    });
  });

  test('users read gökyüzü, not gök', () {
    final short = RegExp(r"(?<![a-zçğıöşü])(göğ|gök(?!yüz| taş))");
    for (final path in [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file.path.endsWith('.dart')) file.path,
      'assets/gizlilik.txt',
      'ios/Runner/Info.plist',
    ]) {
      final text = File(path).readAsStringSync().replaceAll('G', 'g');
      expect(short.firstMatch(text), isNull, reason: path);
    }
  });

  testWidgets('only the event that opens plays its picture', (tester) async {
    await open(tester);
    List<bool> playing() => [
      for (final picture in tester.widgetList<EventPicture>(
        find.byType(EventPicture),
      ))
        picture.plays,
    ];
    expect(playing().where((plays) => plays), hasLength(1));
    expect(playing().first, isTrue);
    await tester.scrollUntilVisible(
      find.text('Orionid gök taşı yağmuru'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Orionid gök taşı yağmuru'));
    await tester.pumpAndSettle();
    expect(playing().where((plays) => plays), hasLength(1));
    expect(playing().first, isFalse);
  });
}
