import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../features/daily/occasion.dart';
import '../features/mail/letter.dart';
import '../features/sky/sky_events.dart';
import '../features/sky/sky_now.dart';
import '../features/sky/wanted.dart';
import '../features/stars/reading.dart';
import '../features/time/traces.dart';
import '../features/weather/weather.dart';
import 'app_state.dart';

const mailReminder = 'Ay\'dan bir mektubun var.';

typedef Morning = ({DateTime at, String text, String? about});

const reminderTexts = [
  'Bugünün kartı hazır.',
  'Bugün enerjin nasıl? 20 saniyede seç.',
  'Günün kartı sapanda. Çek ve bırak!',
  'Gökyüzünde bir yıldızlık yer var.',
  'Pilo çemberini çeviriyor. Bugünün kartı onda.',
  'Çayın ya da kahven hazırsa kartın da hazır.',
  'Küçük bir öğüt, sonra gün senin.',
];

const echoPayload = 'echo', skyPayload = 'sky';

const echoReminder =
    'Gökyüzündeki bir dokunuş geri döndü. İzine bakmak ister misin?';

List<Morning> morningsFrom(
  DateTime now, {
  required int minutes,
  required bool answeredToday,
  required DateTime bornOn,
  List<SkyEvent> events = const [],
  Set<String> mail = const {},
  bool Function(DateTime day)? echoes,
  Natal? natal,
  Forecast? forecast,
}) {
  final today = DateTime(now.year, now.month, now.day, 0, minutes);
  final first = answeredToday || !today.isAfter(now) ? 1 : 0;
  final letters = {
    for (final day in mail)
      if (DateTime.parse(day) case final opens)
        DateTime(opens.year, opens.month, opens.day, 0, minutes),
  };
  final end = DateTime(now.year, now.month, now.day + first + 14);
  return [
    for (var i = first; i < first + 14; i++)
      if (DateTime(now.year, now.month, now.day + i, 0, minutes) case final at)
        _morning(
          at,
          switch (occasionOf(at, bornOn)) {
                _ when letters.contains(at) => mailReminder,
                final occasion? when occasion.isParty => occasion.reminder,
                final occasion => _news(events, at) ?? occasion?.reminder,
              } ??
              (echoes?.call(at) ?? false ? echoReminder : null) ??
              _starNews(natal, at, forecast?.at(at)?.warning) ??
              reminderTexts[DateTime.utc(
                    at.year,
                    at.month,
                    at.day,
                  ).millisecondsSinceEpoch ~/
                  Duration.millisecondsPerDay %
                  reminderTexts.length],
        ),
    for (final at in letters)
      if (at.isAfter(end)) _morning(at, mailReminder),
  ];
}

Morning _morning(DateTime at, String text) => (
  at: at,
  text: text,
  about: switch (text) {
    echoReminder => echoPayload,
    mailReminder => skyPayload,
    _ => null,
  },
);

String? _starNews(Natal? natal, DateTime at, String? weather) {
  if (natal == null) return null;
  final title = Reading(natal, at).title;
  return '${at.hour < 12 ? 'Günaydın! ' : ''}$title'
      '${title.endsWith('?') ? '' : '.'} ${weather ?? 'Yorumun hazır.'}';
}

String? _news(List<SkyEvent> events, DateTime at) => events
    .where(
      (e) => e.at.isAfter(at) && e.at.isBefore(at.add(const Duration(days: 1))),
    )
    .firstOrNull
    ?.news(at);

class PhoneBell {
  void Function(String? about)? onTap;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (tap) => onTap?.call(tap.payload),
    );
    _isOpen = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onTap?.call(launch!.notificationResponse?.payload);
    }
  }

  Future<bool> ask() async {
    await _open();
    final granted =
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> mayRing() async {
    await _open();
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return ios?.isEnabled ??
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.areNotificationsEnabled() ??
        false;
  }

  Future<void> plan(List<Morning> mornings) async {
    await _open();
    await _plugin.cancelAll();
    for (final (id, (:at, :text, :about)) in mornings.indexed) {
      if (!at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
        id: id,
        title: 'Pilo',
        body: text,
        payload: about,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('morning', 'Günlük hatırlatma'),
          iOS: DarwinNotificationDetails(),
        ),
      );
    }
  }
}

final bellProvider = Provider((_) => PhoneBell());

final mayRingProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(bellProvider).mayRing(),
);

final reminderProvider = NotifierProvider<ReminderNotifier, int?>(
  ReminderNotifier.new,
);

class ReminderNotifier extends Notifier<int?> {
  static const _key = 'reminder';
  static const _offeredKey = 'reminderOffered';
  static const _mailKey = 'mailRings';
  static const usual = 8 * 60 + 30;

  Future<void> _last = Future.value();

  @override
  int? build() {
    ref.listen(
      appStateProvider,
      (_, now) => now.birth == null ? forget() : plan(),
    );
    ref
      ..listen(placeProvider, (_, _) => plan())
      ..listen(forecastProvider, (_, now) {
        if (now.hasValue && !now.isLoading) plan();
      })
      ..listen(lettersProvider, (_, _) => plan())
      ..listen(tracesProvider, (_, _) => plan())
      ..listen(wantedProvider, (_, _) => plan());
    return ref.watch(prefsProvider).getInt(_key);
  }

  bool get offered => ref.read(prefsProvider).getBool(_offeredKey) ?? false;

  Future<void> markOffered() =>
      ref.read(prefsProvider).setBool(_offeredKey, true);

  Future<bool> turnOn([int minutes = usual]) async {
    await markOffered();
    if (!await ref.read(bellProvider).ask()) return false;
    state = minutes;
    await ref.read(prefsProvider).setInt(_key, minutes);
    await plan();
    return true;
  }

  Future<void> turnOff() async {
    await markOffered();
    state = null;
    final prefs = ref.read(prefsProvider);
    if (ref.read(lettersProvider).any((letter) => !letter.read)) {
      await prefs.setBool(_mailKey, true);
    }
    await prefs.remove(_key);
    await plan();
  }

  bool get ringsForMail =>
      state != null || (ref.read(prefsProvider).getBool(_mailKey) ?? false);

  Future<bool> ringForMail() async {
    if (!await ref.read(bellProvider).ask()) return false;
    await ref.read(prefsProvider).setBool(_mailKey, true);
    await plan();
    return true;
  }

  Future<void> forget() async {
    state = null;
    final prefs = ref.read(prefsProvider);
    for (final key in const [_key, _mailKey, _offeredKey]) {
      await prefs.remove(key);
    }
    await _run(const []);
  }

  Future<void> plan() async {
    final minutes = state;
    final birth = ref.read(appStateProvider).birth;
    if (birth == null) return _run(const []);
    final now = ref.read(clockProvider)();
    final letters = {
      if (ringsForMail)
        for (final letter in ref.read(lettersProvider))
          if (!letter.read) letter.opens,
    };
    final asked = [
      for (final (id: _, :rings, :text) in ref.read(wantedProvider))
        if (rings.isAfter(now)) (at: rings, text: text, about: skyPayload),
    ];
    if (minutes == null) {
      return _run([
        for (final day in letters)
          if (DateTime.parse(day).add(const Duration(minutes: usual))
              case final at when at.isAfter(now))
            _morning(at, mailReminder),
        ...asked,
      ]);
    }
    final today = ref.read(appStateProvider).days[dayKey(now)];
    await _run([
      ...morningsFrom(
        now,
        minutes: minutes,
        answeredToday: today?.matched != null,
        bornOn: birth.date,
        natal: Natal(birth),
        forecast: ref.read(forecastProvider).value,
        echoes: (day) =>
            ref.read(echoProvider(dayKey(day)))?.touch.mover.isSlow ?? false,
        mail: letters,
        events: switch (cityOverhead(
          ref.read(placeProvider),
          birth.city,
          now,
        )) {
          final city? => skyEvents(now, city, days: 16),
          null => const [],
        },
      ),
      ...asked,
    ]);
  }

  Future<void> _run(List<Morning> mornings) => _last = _last.then((_) async {
    try {
      if (ref.mounted) await ref.read(bellProvider).plan(mornings);
    } catch (_) {}
  });
}
