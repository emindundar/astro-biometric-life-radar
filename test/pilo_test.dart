import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:astro/src/ui/film.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'heard.dart';

void main() {
  testWidgets('a tap bounces Pilo without starting the film again', (
    tester,
  ) async {
    Widget toy(int beat) => MaterialApp(
      home: Bounce(beat: beat, child: const Film('hello', size: 100)),
    );
    await tester.pumpWidget(toy(0));
    final film = tester.state(find.byType(Film));
    await tester.pumpWidget(toy(1));
    expect(tester.state(find.byType(Film)), same(film));
    await tester.pumpAndSettle();
  });

  Finder art(String name) =>
      find.byWidgetPredicate((w) => w is Art && w.name == name);

  Future<void> show(
    WidgetTester tester, {
    Widget pilo = const Pilo('mid', size: 200),
    bool still = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [Mood.day]),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(child: Center(child: pilo)),
      ),
    ),
  );

  Future<void> shakePhone(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'astro/shake',
      const StandardMethodCodec().encodeMethodCall(const MethodCall('shook')),
      (_) {},
    );
    await tester.pump();
  }

  testWidgets('stroked Pilo purrs, squints, then calms down', (tester) async {
    final heard = listen(tester);
    await show(tester);
    final hand = await tester.startGesture(tester.getCenter(art('mid')));
    for (var i = 0; i < 12; i++) {
      await hand.moveBy(Offset(i % 6 < 3 ? 15 : -15, 0));
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(art('pet'), findsOneWidget);
    expect(heard, contains('purr'));
    await tester.pump(const Duration(seconds: 5));
    expect(art('pet'), findsOneWidget);
    await hand.up();
    await tester.pump(const Duration(seconds: 2));
    expect(art('mid'), findsOneWidget);
  });

  testWidgets('a short stroke is quiet about repeating itself', (tester) async {
    final heard = listen(tester);
    await show(tester);
    await tester.drag(art('mid'), const Offset(60, 0));
    await tester.pump();
    expect(heard, ['purr']);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a shaken phone makes Pilo dizzy', (tester) async {
    final heard = listen(tester);
    await show(tester);
    await shakePhone(tester);
    expect(art('dizzy'), findsOneWidget);
    expect(heard, ['dizzy']);
    await tester.pump(const Duration(seconds: 4));
    expect(art('mid'), findsOneWidget);
  });

  testWidgets('a Pilo under another page does not answer a shake', (
    tester,
  ) async {
    final heard = listen(tester);
    await show(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await tester.pumpAndSettle();
    await shakePhone(tester);
    expect(heard, isEmpty);
  });

  testWidgets('left alone, Pilo yawns once without a sound', (tester) async {
    final heard = listen(tester);
    await show(tester);
    await tester.pump(const Duration(seconds: 26));
    expect(art('yawn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(art('mid'), findsOneWidget);
    await tester.pump(const Duration(seconds: 60));
    expect(art('yawn'), findsNothing);
    expect(heard, isEmpty);
  });

  testWidgets('a touch anywhere puts the yawn off', (tester) async {
    await show(tester);
    await tester.pump(const Duration(seconds: 20));
    await tester.tapAt(const Offset(5, 500));
    await tester.pump(const Duration(seconds: 10));
    expect(art('yawn'), findsNothing);
    await tester.pump(const Duration(seconds: 16));
    expect(art('yawn'), findsOneWidget);
  });

  testWidgets('a new pose ends the mood and can yawn later', (tester) async {
    listen(tester);
    await show(tester, pilo: const Pilo('gaze', size: 200));
    await tester.pump(const Duration(seconds: 26));
    await shakePhone(tester);
    await show(tester);
    expect(art('mid'), findsOneWidget);
    await tester.pump(const Duration(seconds: 26));
    expect(art('yawn'), findsOneWidget);
  });

  testWidgets('long shaking and fast rubbing do not stack sounds', (
    tester,
  ) async {
    final heard = listen(tester);
    await show(tester);
    for (var i = 0; i < 5; i++) {
      await shakePhone(tester);
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(heard, ['dizzy']);
    await tester.pump(const Duration(seconds: 4));
    heard.clear();
    final hand = await tester.startGesture(tester.getCenter(art('mid')));
    for (var i = 0; i < 50; i++) {
      await hand.moveBy(Offset(i.isEven ? 60 : -60, 0));
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(heard, ['purr', 'purr']);
    await hand.up();
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a touch puts the yawn off', (tester) async {
    listen(tester);
    await show(tester);
    await tester.pump(const Duration(seconds: 20));
    await tester.tap(art('mid'));
    await tester.pump(const Duration(seconds: 10));
    expect(art('yawn'), findsNothing);
  });

  testWidgets('no yawn with reduced motion or in a lively pose', (
    tester,
  ) async {
    await show(tester, still: true);
    await tester.pump(const Duration(seconds: 26));
    expect(art('yawn'), findsNothing);
    await show(tester, pilo: const Pilo('high', key: Key('b'), size: 200));
    await tester.pump(const Duration(seconds: 26));
    expect(art('yawn'), findsNothing);
  });

  testWidgets('a sign toy neither purrs nor gets dizzy', (tester) async {
    final heard = listen(tester);
    await show(tester, pilo: const Pilo('leo', happy: 'leo', size: 200));
    await tester.drag(art('leo'), const Offset(60, 0));
    await shakePhone(tester);
    expect(art('leo'), findsOneWidget);
    expect(heard, isEmpty);
  });

  testWidgets('a sign toy hops without a sound', (tester) async {
    final heard = listen(tester);
    await show(tester, pilo: const Pilo('leo', happy: 'leo', size: 200));
    await tester.tap(art('leo'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(heard, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('a Pilo scrolled out of sight stays quiet when shaken', (
    tester,
  ) async {
    final heard = listen(tester);
    await show(
      tester,
      pilo: const Column(
        children: [SizedBox(height: 2000), Pilo('mid', size: 100)],
      ),
    );
    await shakePhone(tester);
    expect(heard, isEmpty);
    expect(art('dizzy'), findsNothing);
  });

  testWidgets('every film is whole: motion fits, no hole where a bead was', (
    tester,
  ) async {
    await tester.runAsync(() async {
      Future<ui.Image> first(String file) async {
        final codec = await ui.instantiateImageCodec(
          await File('assets/art/$file.webp').readAsBytes(),
        );
        final image = (await codec.getNextFrame()).image;
        codec.dispose();
        return image;
      }

      final told = jsonDecode(File('assets/art/films.json').readAsStringSync());
      for (final name in (told as Map<String, dynamic>).keys) {
        final picture = await first(name), move = await first('$name.move');
        expect(
          (move.width, move.height),
          (picture.width ~/ 5, picture.width ~/ 5 * 2),
          reason: name,
        );
        final bytes = (await picture.toByteData())!.buffer.asUint8List();
        var holes = 0;
        for (var i = 0; i < bytes.length; i += 4) {
          if (bytes[i + 3] > 250 &&
              bytes[i] < 6 &&
              bytes[i + 1] < 6 &&
              bytes[i + 2] < 6) {
            holes++;
          }
        }
        expect(holes, lessThan(150), reason: name);
        picture.dispose();
        move.dispose();
      }
    });
  });
}
