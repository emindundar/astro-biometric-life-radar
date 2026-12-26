import 'dart:convert';

import 'package:astro/main.dart';
import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:astro/src/features/two/people.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const full = {
    'birth': '{"date":[1990,1,15],"minutes":750,"city":"İstanbul"}',
    'days': '{"2026-12-20":{"energy":"mid","matched":true,"advice":"Yürü."}}',
    'jobs': '[{"text":"Çamaşır","needs":"low","done":"2026-12-20"}]',
    'people': '[{"name":"Annem","born":"1962-07-09","city":"Berlin"}]',
    'place': 'İzmir',
  };
  const other = {
    'birth': '{"date":[1985,5,5],"minutes":null,"city":"Ankara"}',
    'jobs': '[{"text":"Eski","needs":"high"}]',
    'theme': 'dark',
  };

  Future<ProviderContainer> phone(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 23, 9)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Uint8List file(Map<String, Object?> changes) => utf8.encode(
    jsonEncode({'app': 'astro', 'version': 1, ...full, ...changes}),
  );

  test(
    'everything comes back on another phone, and replaces what was there',
    () async {
      final bytes = (await phone(full)).read(backupProvider).write();
      final phone2 = await phone(other);
      expect(phone2.read(pocketProvider).single.text, 'Eski');
      await phone2.read(backupProvider).restore(bytes);

      final state = phone2.read(appStateProvider);
      expect(state.birth!.minutes, 750);
      expect(state.days['2026-12-20']!.advice, 'Yürü.');
      expect(phone2.read(pocketProvider).single.text, 'Çamaşır');
      expect(phone2.read(peopleProvider).single.city!.name, 'Berlin');
      expect(phone2.read(placeProvider)!.name, 'İzmir');
      expect(phone2.read(themeModeProvider), ThemeMode.dark);
    },
  );

  test('what the backup does not have does not stay behind', () async {
    final container = await phone(full);
    await container
        .read(backupProvider)
        .restore(file({'jobs': null, 'people': null, 'place': null}));
    expect(container.read(pocketProvider), isEmpty);
    expect(container.read(peopleProvider), isEmpty);
    expect(container.read(placeProvider), isNull);
  });

  test('a file that cannot be read in full changes nothing', () async {
    final container = await phone(other);
    final prefs = container.read(prefsProvider);
    final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
    for (final bytes in [
      utf8.encode('merhaba'),
      utf8.encode('[]'),
      Uint8List.fromList([255, 254, 0]),
      file({'app': 'başka'}),
      file({'version': 2}),
      file({'birth': null}),
      file({'birth': '{"date":[1990,1,15],"minutes":750,"city":"Yok"}'}),
      file({'birth': '{"date":[2990,1,15],"minutes":750,"city":"Ankara"}'}),
      file({'birth': '{"date":[1990,1,15],"minutes":9999,"city":"Ankara"}'}),
      file({'days': '{"dün":{"energy":"mid"}}'}),
      file({'days': '{"2026-12-20":{"energy":"çok"}}'}),
      file({'jobs': '[{"text":5,"needs":"low"}]'}),
      file({'people': '[{"name":"A","born":"3000-01-01"}]'}),
      file({'place': 'Atlantis'}),
    ]) {
      await expectLater(
        container.read(backupProvider).restore(bytes),
        throwsFormatException,
        reason: utf8.decode(bytes, allowMalformed: true),
      );
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
    }
  });

  group('on the screens', () {
    late List<(String, Uint8List)> saved;
    late Future<Uint8List?> Function() pick;

    Future<SharedPreferences> open(
      WidgetTester tester,
      Map<String, Object> values,
    ) async {
      saved = [];
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 23, 9)),
            saveFileProvider.overrideWithValue((bytes, name, _) async {
              saved.add((name, bytes));
              return true;
            }),
            openFileProvider.overrideWithValue(() => pick()),
          ],
          child: const AstroApp(),
        ),
      );
      await tester.pumpAndSettle();
      return prefs;
    }

    Future<void> tap(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    testWidgets('a new phone starts from the backup', (tester) async {
      await open(tester, {});
      pick = () async => null;
      await tap(tester, find.text('Daha önce kullandım'));
      expect(find.text('Merhaba, ben Pilo!'), findsOneWidget);
      pick = () async => utf8.encode('{}');
      await tap(tester, find.text('Daha önce kullandım'));
      expect(find.textContaining('Astro yedeği değil'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      pick = () async => file({});
      await tap(tester, find.text('Daha önce kullandım'));
      expect(find.text('Merhaba, ben Pilo!'), findsNothing);
      expect(find.byTooltip('Ayarlar'), findsOneWidget);
    });

    testWidgets('a copy is taken, and nothing is replaced without a yes', (
      tester,
    ) async {
      final prefs = await open(tester, full);
      await tap(tester, find.byTooltip('Ayarlar'));
      await tap(tester, find.text('Dosyaya kaydet'));
      expect(saved.single.$1, 'astro-yedek-2026-12-23.json');
      await prefs.setString('place', 'Bursa');
      pick = () async => saved.single.$2;
      await tap(tester, find.text('Dosyadan yükle'));
      await tap(tester, find.text('Vazgeç'));
      expect(prefs.getString('place'), 'Bursa');
      await tap(tester, find.text('Dosyadan yükle'));
      await tap(tester, find.text('Yükle'));
      expect(prefs.getString('place'), 'İzmir');
      expect(find.text('Dosyaya kaydet'), findsNothing);
    });
  });

  testWidgets('Android saves through its own save window', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    const channel = MethodChannel('astro/keep');
    Object? asked;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      asked = (call.arguments as Map)['name'];
      return false;
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final kept = await container.read(saveFileProvider)(
      Uint8List(1),
      'astro.json',
      Rect.zero,
    );
    debugDefaultTargetPlatformOverride = null;
    expect((asked, kept), ('astro.json', false));
  });
}
