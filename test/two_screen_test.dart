import 'dart:io';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/sky/share_card.dart';
import 'package:astro/src/features/two/between.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:astro/src/features/two/two_card.dart';
import 'package:astro/src/features/two/two_screen.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'two_test.dart' show me;

void main() {
  const birth = '{"date":[1990,1,15],"minutes":750,"city":"İstanbul"}';
  var now = DateTime(2026, 12, 23, 9);
  final shared = <int>[];

  setUp(() {
    now = DateTime(2026, 12, 23, 9);
    shared.clear();
    SharedPreferences.setMockInitialValues({'birth': birth});
  });

  Future<void> open(
    WidgetTester tester, {
    Person? person,
    double textScale = 1,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          shareProvider.overrideWithValue((png, _) async {
            shared.add(png.length);
          }),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: const [Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(extensions: const [Mood.day]),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: TwoScreen(person: person),
        ),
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

  Future<void> write(WidgetTester tester, String name, DateTime born) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Devam'));
    await tap(tester, find.text('Tarihi seç'));
    expect(find.text('$name ne zaman doğdu?'), findsOneWidget);
    await spin(tester, born);
    await tap(tester, find.textContaining(', devam'));
  }

  testWidgets('a name and a birthday are enough where the sky is clear', (
    tester,
  ) async {
    await open(tester);
    final born = [
      for (var i = 0; i < 9; i++) DateTime(1995, 6, 5 + i),
    ].firstWhere((d) => Signs.of(Person('', d)).moon != null);
    await write(tester, 'Annem', born);
    expect(find.text('Ben ve Annem'), findsOneWidget);
    expect(find.text('Rüzgâr gülü'), findsNothing);
    expect(find.text('Uçurtma'), findsOneWidget);
    expect(find.text('Bugün Annem için'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('people'), contains('Annem'));
  });

  testWidgets('the two charts meet on the screen', (tester) async {
    final person = Person('Ece', DateTime(1992, 6, 3), city: me.city);
    final told = toldBonds(bondsOf(Two(me, person)));
    expect(told, isNotEmpty);
    await open(tester, person: person, textScale: 2);
    expect(find.text('Haritalarınız buluşuyor'), findsOneWidget);
    for (final bond in told) {
      expect(find.text(bondText(bond)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the time is asked only where it matters, and may stay unknown', (
    tester,
  ) async {
    await open(tester);
    await write(tester, 'Ece', DateTime(1995, 3, 21));
    expect(find.textContaining('Güneş burç değiştirdi'), findsOneWidget);
    await tap(tester, find.text('Saati seç'));
    await tap(tester, find.text('Saatini bilmiyorum'));
    expect(find.textContaining('Balık ya da Koç'), findsOneWidget);
    expect(find.text('Resmini paylaş'), findsNothing);
    await tap(tester, find.text('Saatini ekle'));
    await spin(tester, DateTime(2000, 1, 1, 10));
    await tap(tester, find.text('10:00, devam'));
    expect(find.text('Güneş: sen Oğlak, Ece Koç'), findsOneWidget);
    expect(find.textContaining('Balık ya da Koç'), findsNothing);
    expect(find.text('Resmini paylaş'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect('Ece'.allMatches(prefs.getString('people')!), hasLength(1));
  });

  testWidgets('a mistake can be corrected, and a stale time is not kept', (
    tester,
  ) async {
    await open(tester);
    await write(tester, 'Ece', DateTime(1995, 3, 21));
    await spin(tester, DateTime(2000, 1, 1, 10));
    await tap(tester, find.byTooltip('Geri'));
    await spin(tester, DateTime(1995, 3, 14));
    await tap(tester, find.textContaining(', devam'));
    if (find.text('Saatini bilmiyorum').evaluate().isNotEmpty) {
      expect(find.text('Saati seç'), findsOneWidget);
      await tap(tester, find.text('Saatini bilmiyorum'));
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('people'), isNot(contains('minutes')));

    await tap(tester, find.text('Bilgisini düzelt'));
    await tester.enterText(find.byType(TextField), 'Ecem');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Devam'));
    await tap(tester, find.textContaining('Değilse değiştir'));
    await tester.enterText(find.byType(TextField), 'new');
    await tester.pumpAndSettle();
    await tap(tester, find.text('New York'));
    expect(find.text('Doğduğu yer: New York. Değiştir'), findsOneWidget);
    await tap(tester, find.textContaining(', devam'));
    if (find.text('Saatini bilmiyorum').evaluate().isNotEmpty) {
      await tap(tester, find.text('Saatini bilmiyorum'));
    }
    expect(find.text('Ben ve Ecem'), findsOneWidget);
    expect(prefs.getString('people'), contains('New York'));
    expect('born'.allMatches(prefs.getString('people')!), hasLength(1));
  });

  testWidgets('someone can be removed again', (tester) async {
    await open(tester);
    await write(tester, 'Ece', DateTime(1995, 6, 10));
    if (find.text('Saatini bilmiyorum').evaluate().isNotEmpty) {
      await tap(tester, find.text('Saatini bilmiyorum'));
    }
    await tap(tester, find.text('Ece silinsin'));
    await tap(tester, find.text('Vazgeç'));
    expect(find.text('Ben ve Ece'), findsOneWidget);
    await tap(tester, find.text('Ece silinsin'));
    await tap(tester, find.text('Sil'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('people'), '[]');
  });

  testWidgets('large text fits and every button is large enough', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375 * 3, 3000 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await open(
      tester,
      person: Person('Yirmi Harflik İsim X', DateTime(1995, 3, 21)),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('the picture is drawn at story size', (tester) async {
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
    final png = (await tester.runAsync(
      () => drawTwoCard(
        Two(
          me,
          Person('Anneannem Müzeyyen H', DateTime(1962, 7, 9), minutes: 600),
        ),
      ),
    ))!;
    expect(ByteData.sublistView(png).getUint32(16), 1080);
    expect(ByteData.sublistView(png).getUint32(20), 1920);
    if (Platform.environment['SHARE_OUT'] case final out?) {
      File('$out/two.png').writeAsBytesSync(png);
    }
  });
}
