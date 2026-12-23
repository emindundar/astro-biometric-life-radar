import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/cloud.dart';
import 'package:astro/src/core/sync.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show Sky;

void main() {
  const birth = '{"date":[1990,1,15],"minutes":750,"city":"İstanbul"}';
  late Sky sky;

  setUp(() => sky = Sky());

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
          accountProvider.overrideWithValue(sky),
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
    await tester.tap(find.byTooltip('Haritam'));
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
    expect(find.byTooltip('Haritam'), findsOneWidget);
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
    expect(find.textContaining('ulaşamadım'), findsOneWidget);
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

  testWidgets('deleting everything empties the cloud, or asks', (tester) async {
    final prefs = await open(tester, {'birth': birth});
    await profile(tester);
    await tap(tester, 'Google ile devam et');
    sky.weather = CloudAway();
    await tap(tester, 'Bütün bilgilerimi sil');
    await tap(tester, 'Sil');
    await tap(tester, 'Sonra denerim');
    expect(prefs.getString('birth'), isNotNull);
    sky.weather = null;
    await tap(tester, 'Bütün bilgilerimi sil');
    await tap(tester, 'Sil');
    expect(prefs.getKeys(), isEmpty);
    expect(sky.files.single, isNot(contains('1990')));
    expect(find.text('Merhaba, ben Pilo!'), findsOneWidget);
  });
}
