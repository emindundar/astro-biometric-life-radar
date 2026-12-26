import 'dart:async';
import 'dart:convert';

import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/cloud.dart';
import 'package:astro/src/core/sync.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show Sky;

void main() {
  const birth = '{"date":[1990,1,15],"minutes":750,"city":"İstanbul"}';
  late Sky sky;

  Uint8List? file;
  var noAccount = false;

  setUp(() {
    sky = Sky();
    noAccount = false;
  });

  Future<SharedPreferences> open(
    WidgetTester tester,
    Map<String, Object> values,
  ) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 23, 9)),
          accountProvider.overrideWithValue(noAccount ? null : sky),
          openFileProvider.overrideWithValue(() async => file),
        ],
        child: const AstroApp(),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  Future<void> tap(WidgetTester tester, String words) async {
    final target = find.text(words);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  Future<void> profile(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
  }

  testWidgets('connected on one phone, there on the next', (tester) async {
    await open(tester, {'birth': birth});
    await profile(tester);
    await tap(tester, 'Google ile devam et');
    expect(find.textContaining('güvende'), findsOneWidget);
    expect(find.text('Google ile devam et'), findsNothing);

    await open(tester, {});
    await tap(tester, 'Daha önce kullandım');
    await tap(tester, 'Google Drive\'da');
    expect(find.byTooltip('Ayarlar'), findsOneWidget);
  });

  testWidgets('a cloud without Astro says so and the start goes on', (
    tester,
  ) async {
    await open(tester, {});
    await tester.tap(find.text('Daha önce kullandım'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google Drive\'da'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kaydı yok'), findsOneWidget);
    expect(find.text('Merhaba, ben Pilo!'), findsOneWidget);
  });

  testWidgets('trouble is told, and what to do about it', (tester) async {
    await open(tester, {'birth': birth});
    await profile(tester);
    sky.weather = CloudAway();
    await tap(tester, 'Google ile devam et');
    expect(find.textContaining('bağlanamadım'), findsOneWidget);
    sky.weather = null;
    await tap(tester, 'Google ile devam et');
    sky.weather = CloudDenied();
    await tap(tester, 'Eşitlemeyi durdur');
    await tap(tester, 'Vazgeç');
    expect(find.textContaining('güvende'), findsOneWidget);
    await tap(tester, 'Eşitlemeyi durdur');
    await tap(tester, 'Durdur');
    expect(find.text('Google ile devam et'), findsOneWidget);
  });

  testWidgets('a full Drive promises a retry only when there is one', (
    tester,
  ) async {
    await open(tester, {'birth': birth});
    await profile(tester);
    sky.full = true;
    await tap(tester, 'Google ile devam et');
    expect(find.textContaining('yeniden bağlan'), findsOneWidget);
    sky.full = false;
    await tap(tester, 'Google ile devam et');
    expect(find.textContaining('güvende'), findsOneWidget);
  });

  testWidgets('a file loaded on one phone leaves the cloud alone', (
    tester,
  ) async {
    file = utf8.encode(
      '{"app":"astro","version":1,"birth":${jsonEncode(birth)}}',
    );
    final prefs = await open(tester, {
      'birth': birth,
      'days': '{"2026-12-01":{"energy":"mid","matched":true}}',
    });
    await profile(tester);
    await tap(tester, 'Google ile devam et');
    await tap(tester, 'Dosyadan yükle');
    expect(find.textContaining('eşitlemesi de durur'), findsOneWidget);
    await tap(tester, 'Yükle');
    expect(prefs.getString('days'), isNull);
    expect(sky.files.single, contains('2026-12-01'));
  });

  testWidgets('without Google set up only the file is offered', (tester) async {
    noAccount = true;
    await open(tester, {'birth': birth});
    await profile(tester);
    expect(find.text('Google ile devam et'), findsNothing);
    expect(find.text('Dosyaya kaydet'), findsOneWidget);
  });

  testWidgets('deleting everything empties the cloud, or asks', (tester) async {
    final prefs = await open(tester, {'birth': birth});
    await profile(tester);
    await tap(tester, 'Google ile devam et');
    sky.weather = CloudAway();
    await tap(tester, 'Bütün bilgilerimi sil');
    await tap(tester, 'Sil');
    await tap(tester, 'Sonra denerim');
    expect(prefs.getString('birth'), isNotNull);
    expect(find.text('Siliniyor...'), findsNothing);
    sky.weather = null;
    await tap(tester, 'Bütün bilgilerimi sil');
    await tap(tester, 'Sil');
    expect(prefs.getKeys(), isEmpty);
    expect(sky.files.single, isNot(contains('1990')));
    expect(find.text('Merhaba, ben Pilo!'), findsOneWidget);
  });

  testWidgets('deleting shows that it is under way, and only once', (
    tester,
  ) async {
    await open(tester, {'birth': birth});
    await profile(tester);
    await tap(tester, 'Google ile devam et');
    sky.gate = Completer();
    await tap(tester, 'Bütün bilgilerimi sil');
    await tap(tester, 'Sil');
    final button = find.widgetWithText(TextButton, 'Siliniyor...');
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    sky.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, ben Pilo!'), findsOneWidget);
  });

  testWidgets('waiting for Google shows, giving up takes it away', (
    tester,
  ) async {
    await open(tester, {});
    final google = sky.asking = Completer();
    sky.willing = false;
    await tester.tap(find.text('Daha önce kullandım'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google Drive\'da'));
    await tester.pumpAndSettle();
    expect(find.text('Drive\'ına bakıyorum...'), findsOneWidget);
    google.complete();
    await tester.pumpAndSettle();
    expect(find.text('Daha önce kullandım'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}
