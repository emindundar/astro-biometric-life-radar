import 'dart:convert';
import 'heard.dart';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/merge.dart';
import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/daily/occasion.dart';
import 'package:astro/src/features/mail/letter.dart';
import 'package:astro/src/features/mail/mail_panel.dart';
import 'package:astro/src/features/mail/mail_screen.dart';
import 'package:astro/src/ui/toy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'daily_card_test.dart' show isBanned;

void main() {
  const birth = '{"date":[1995,6,10],"minutes":600,"city":"İstanbul"}';
  late DateTime now;
  late ProviderContainer box;

  Future<void> start([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues({'birth': birth, ...saved});
    final prefs = await SharedPreferences.getInstance();
    box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(box.dispose);
  }

  setUp(() => now = DateTime(2026, 12, 24, 10));

  test('a letter comes back on a real full moon, never within a week', () {
    for (var i = 0; i < 400; i++) {
      final day = DateTime(2026, 12, 1 + i, 22);
      final back = returnNight(day);
      expect(isFullMoon(back), isTrue);
      expect(back.difference(day).inDays, inInclusiveRange(6, 37));
    }
    expect(dayKey(returnNight(now)), '2027-01-22');
  });

  test(
    'a letter is away until its night, then arrives, then is kept',
    () async {
      await start();
      final mail = box.read(lettersProvider.notifier);
      await mail.send('Merhaba', now);
      List<Letter> letters() => box.read(lettersProvider);
      expect(letters().away(now)!.text, 'Merhaba');
      expect(letters().arrived(now), isNull);

      final night = DateTime(2027, 1, 22, 8);
      expect(letters().away(night), isNull);
      await mail.open(letters().arrived(night)!);
      expect(letters().arrived(night), isNull);
      expect(letters().kept.single.text, 'Merhaba');

      box.invalidate(lettersProvider);
      expect(letters().kept.single.written, '2026-12-24');
      await box.read(lettersProvider.notifier).remove(letters().single);
      expect(letters(), isEmpty);
    },
  );

  test('letters travel in the backup and between two phones', () async {
    await start();
    await box.read(lettersProvider.notifier).send('Selam', now);
    final backup = box.read(backupProvider);
    final saved = backup.snapshot();
    final items = stamp(null, saved, 1, const {});
    expect(join(items, const {})['letters'], saved['letters']);

    final bytes = backup.write();
    await start();
    await box.read(backupProvider).restore(bytes);
    expect(box.read(lettersProvider).single.text, 'Selam');
    expect(
      () => backup.check(
        utf8.encode(
          jsonEncode({
            'app': 'astro',
            'version': 1,
            'birth': birth,
            'letters':
                '[{"text":"a","written":"2026-12-24","opens":"yarın","read":false}]',
          }),
        ),
      ),
      throwsFormatException,
    );
  });

  test('erasing everything erases letters and the unfinished one', () async {
    await start();
    final mail = box.read(lettersProvider.notifier);
    await mail.send('Selam', now);
    await mail.keepDraft('Yarım');
    await box.read(appStateProvider.notifier).deleteEverything();
    expect(box.read(lettersProvider), isEmpty);
    expect(mail.draft, isEmpty);
  });

  test('the reminder tells that a letter came, and nothing of its words', () {
    final mornings = morningsFrom(
      DateTime(2027, 1, 20, 7),
      minutes: 510,
      answeredToday: false,
      bornOn: DateTime(1995, 6, 10),
      mail: {'2027-01-22'},
    );
    expect(mornings[2].text, mailReminder);
    expect(mornings.where((m) => m.text == mailReminder), hasLength(1));
  });

  test('a letter far away is announced even if the app stays closed', () {
    List<Morning> plan(DateTime bornOn, Set<String> mail) => morningsFrom(
      DateTime(2026, 12, 24, 10),
      minutes: 510,
      answeredToday: true,
      bornOn: bornOn,
      mail: mail,
    );
    final far = plan(DateTime(1995, 6, 10), {'2027-01-22'});
    expect(far, hasLength(15));
    expect(far.last.at, DateTime(2027, 1, 22, 8, 30));
    expect(far.last.text, mailReminder);
    final birthday = plan(DateTime(1995, 1, 5), {'2027-01-05'});
    expect(birthday, hasLength(14));
    expect(birthday.map((m) => m.text), contains(mailReminder));
    expect(plan(DateTime(1995, 6, 10), {'2026-11-24'}), hasLength(14));
  });

  test('the words keep the rules', () {
    for (final text in [...openings, mailReminder]) {
      expect(isBanned(text), isFalse, reason: text);
    }
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    double scale = 1,
    bool still = false,
  }) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: MaterialApp(
          theme: ThemeData(extensions: const [Mood.day]),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: still,
            ),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('write, send, and read it on the night it comes back', (
    tester,
  ) async {
    await start();
    await show(tester, const MailScreen());
    expect(
      tester.widget<PushButton>(find.byType(PushButton)).onPressed,
      isNull,
    );
    await press(tester, 'Bugün beni güldüren şey...');
    expect(tester.testTextInput.isVisible, isTrue);
    expect(
      tester.widget<PushButton>(find.byType(PushButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), 'Kedi masaya çıktı.');
    await tester.pump();
    await press(tester, 'Ay\'a gönder');
    expect(find.text('Mektubun yolda!'), findsOneWidget);
    expect(find.textContaining('Kedi'), findsNothing);

    now = DateTime(2027, 1, 22, 9);
    await tester.pumpWidget(const SizedBox());
    await show(tester, const MailScreen());
    expect(find.text('Ay\'dan mektubun var!'), findsOneWidget);
    expect(find.textContaining('Kedi'), findsNothing);
    await press(tester, 'Mektubu aç');
    expect(find.text('Kedi masaya çıktı.'), findsOneWidget);
    await press(tester, 'Yeni mektup yaz');
    await press(tester, 'Eski mektupların (1)');
    expect(find.byType(PushButton), findsOneWidget);
  });

  testWidgets('a quick second tap neither sends twice nor closes the screen', (
    tester,
  ) async {
    await start();
    await show(tester, const MailScreen());
    await tester.enterText(find.byType(TextField), 'Merhaba');
    await tester.pump();
    await tester.ensureVisible(find.text('Ay\'a gönder'));
    await tester.tap(find.text('Ay\'a gönder'));
    await tester.tap(find.text('Ay\'a gönder'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    tester
        .widget<PushButton>(find.widgetWithText(PushButton, 'Tamam').last)
        .onPressed!();
    await tester.pumpAndSettle();
    expect(find.text('Mektubun yolda!'), findsOneWidget);
    expect(box.read(lettersProvider).single.text, 'Merhaba');
  });

  testWidgets('the letter just sent is the one shown and deleted', (
    tester,
  ) async {
    await start();
    now = DateTime(2027, 1, 18, 10);
    await show(tester, const MailScreen());
    await tester.enterText(find.byType(TextField), 'Yeni');
    await tester.pump();
    final mail = box.read(lettersProvider.notifier);
    await mail.send('Öteki', DateTime(2026, 12, 24));
    await press(tester, 'Ay\'a gönder');
    expect(find.textContaining('February 20, 2027'), findsOneWidget);
    await press(tester, 'Mektubu sil');
    await press(tester, 'Sil');
    expect(box.read(lettersProvider).single.text, 'Öteki');
  });

  test('of two letters away, the one that comes first is shown', () async {
    await start();
    final mail = box.read(lettersProvider.notifier);
    await mail.send('Geç', DateTime(2027, 1, 20));
    await mail.send('Erken', now);
    expect(box.read(lettersProvider).away(now)!.text, 'Erken');
  });

  testWidgets('back from an old letter returns to the old letters', (
    tester,
  ) async {
    await start();
    final mail = box.read(lettersProvider.notifier);
    await mail.open(await mail.send('Selam', DateTime(2026, 11, 1)));
    await show(tester, const MailScreen());
    await press(tester, 'Eski mektupların (1)');
    await tester.tap(find.byType(PushButton));
    await tester.pumpAndSettle();
    expect(find.text('Selam'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('Eski mektupların'), findsOneWidget);
  });

  testWidgets('a letter deleted on the other phone leaves no blank screen', (
    tester,
  ) async {
    await start();
    final mail = box.read(lettersProvider.notifier);
    final letter = await mail.send('Selam', now);
    await show(tester, const MailScreen());
    await mail.remove(letter);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('the Moon rings for a letter just sent, not for one that came '
      'back', (tester) async {
    final heard = listen(tester);
    await start();
    final mail = box.read(lettersProvider.notifier);
    await mail.open(await mail.send('Eski', DateTime(2026, 11, 1)));
    await show(tester, const MailScreen());
    await tester.enterText(find.byType(TextField), 'Merhaba');
    await tester.pump();
    await press(tester, 'Ay\'a gönder');
    expect(heard, ['star']);
    await press(tester, 'Eski mektupların (1)');
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(heard, ['star']);
    now = DateTime(2027, 1, 22, 9);
    await tester.pumpWidget(const SizedBox());
    await show(tester, const MailScreen());
    expect(find.text('Ay\'dan mektubun var!'), findsOneWidget);
    expect(heard, ['star']);
  });

  testWidgets('a letter that is too long says so', (tester) async {
    await start();
    await show(tester, const MailScreen());
    await tester.enterText(find.byType(TextField), 'a' * 1950);
    await tester.pump();
    expect(find.text('50 harflik yer kaldı.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'a' * 2500);
    await tester.pump();
    expect(find.text('Mektubun doldu, daha uzunu sığmıyor.'), findsOneWidget);
  });

  testWidgets('an unfinished letter waits', (tester) async {
    await start();
    await show(tester, const MailScreen());
    await tester.enterText(find.byType(TextField), 'Yarım kaldı');
    await tester.pumpWidget(const SizedBox());
    await show(tester, const MailScreen());
    expect(find.text('Yarım kaldı'), findsOneWidget);
  });

  testWidgets('a letter on its way can be deleted, after asking', (
    tester,
  ) async {
    await start();
    await box.read(lettersProvider.notifier).send('Selam', now);
    await show(tester, const MailScreen());
    await press(tester, 'Mektubu sil');
    await press(tester, 'Vazgeç');
    expect(box.read(lettersProvider), hasLength(1));
    await press(tester, 'Mektubu sil');
    await press(tester, 'Sil');
    expect(box.read(lettersProvider), isEmpty);
    expect(find.byType(TextField), findsOneWidget);
  });

  for (final still in [false, true]) {
    testWidgets('large text on a small phone fits, still: $still', (
      tester,
    ) async {
      await start();
      await show(tester, const MailScreen(), scale: 2, still: still);
      await box.read(lettersProvider.notifier).send('Selam', now);
      for (final day in [now, DateTime(2027, 1, 22)]) {
        now = day;
        await tester.pumpWidget(const SizedBox());
        await show(tester, const MailScreen(), scale: 2, still: still);
        expect(tester.takeException(), isNull);
      }
      await press(tester, 'Mektubu aç');
      expect(find.text('Selam'), findsOneWidget);
    });
  }

  testWidgets('the row tells where the letter is', (tester) async {
    await start();
    Future<void> row() async {
      await tester.pumpWidget(const SizedBox());
      await show(tester, Material(child: MailRow(now: now)));
    }

    await row();
    expect(find.textContaining('dolunayda geri gelsin'), findsOneWidget);
    await box.read(lettersProvider.notifier).send('Selam', now);
    await row();
    expect(find.text('Mektubun Ay\'da. 29 gün sonra dönüyor.'), findsOneWidget);
    now = DateTime(2027, 1, 21, 23);
    await row();
    expect(find.text('Mektubun Ay\'da. Yarın dönüyor.'), findsOneWidget);
    now = DateTime(2027, 1, 22);
    await row();
    expect(find.text('Mektubun geri geldi.'), findsOneWidget);
  });
}
