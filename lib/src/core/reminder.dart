import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../features/daily/occasion.dart';
import 'app_state.dart';

typedef Morning = ({DateTime at, String text});

/// They fit any hour. No guilt, no "you missed a day": see docs/content-rules.md.
const reminderTexts = [
  'Bugünün kartı hazır.',
  'Bugün enerjin nasıl? 20 saniyede seç.',
  'Günün kartı sapanda. Çek ve bırak!',
  'Gökyüzünde bir yıldızlık yer var.',
  'Pilo çemberini çeviriyor. Bugünün kartı onda.',
  'Çayın ya da kahven hazırsa kartın da hazır.',
  'Küçük bir öğüt, sonra gün senin.',
];

/// Two weeks of mornings. Every opening of the app plans them anew, so a user
/// who has left is not called for ever.
List<Morning> morningsFrom(
  DateTime now, {
  required int minutes,
  required bool answeredToday,
  required DateTime bornOn,
}) {
  final today = DateTime(now.year, now.month, now.day, 0, minutes);
  final first = answeredToday || !today.isAfter(now) ? 1 : 0;
  return [
    for (var i = first; i < first + 14; i++)
      if (DateTime(now.year, now.month, now.day + i, 0, minutes) case final at)
        (
          at: at,
          text:
              occasionOf(at, bornOn)?.reminder ??
              reminderTexts[DateTime.utc(
                    at.year,
                    at.month,
                    at.day,
                  ).millisecondsSinceEpoch ~/
                  Duration.millisecondsPerDay %
                  reminderTexts.length],
        ),
  ];
}

/// The phone's own notifications; nothing comes from a server.
class PhoneBell {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Permission is asked when the user wants the reminder, not before.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _isOpen = true;
  }

  /// True when the user lets us ring.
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

  /// Whether we may ring now, without asking.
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

  /// Replaces everything planned before.
  Future<void> plan(List<Morning> mornings) async {
    await _open();
    await _plugin.cancelAll();
    for (final (id, (:at, :text)) in mornings.indexed) {
      if (!at.isAfter(DateTime.now())) continue; // the phone slept meanwhile
      await _plugin.zonedSchedule(
        id: id,
        title: 'Pilo',
        body: text,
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

/// The user can take the permission back in the phone's settings.
final mayRingProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(bellProvider).mayRing(),
);

/// Minutes after midnight, or null while the reminder is off.
final reminderProvider = NotifierProvider<ReminderNotifier, int?>(
  ReminderNotifier.new,
);

class ReminderNotifier extends Notifier<int?> {
  static const _key = 'reminder';
  static const _offeredKey = 'reminderOffered';
  static const usual = 8 * 60 + 30;

  Future<void> _last = Future.value();

  @override
  int? build() {
    ref.listen(
      appStateProvider,
      // Without birth data there is no card: everything was deleted.
      (_, now) => now.birth == null ? forget() : plan(),
    );
    return ref.watch(prefsProvider).getInt(_key);
  }

  /// Whether the app has already offered it once.
  bool get offered => ref.read(prefsProvider).getBool(_offeredKey) ?? false;

  Future<void> markOffered() =>
      ref.read(prefsProvider).setBool(_offeredKey, true);

  /// False when the phone does not allow notifications.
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
    await ref.read(prefsProvider).remove(_key);
    await _run(const []);
  }

  Future<void> forget() async {
    if (state != null) await turnOff();
    await ref.read(prefsProvider).remove(_offeredKey);
  }

  /// Called whenever the app opens and whenever an answer changes.
  Future<void> plan() async {
    final minutes = state;
    // Silence is planned too, in case turning it off failed.
    final birth = ref.read(appStateProvider).birth;
    if (minutes == null || birth == null) return _run(const []);
    final now = ref.read(clockProvider)();
    final today = ref.read(appStateProvider).days[dayKey(now)];
    await _run(
      morningsFrom(
        now,
        minutes: minutes,
        answeredToday: today?.matched != null,
        bornOn: birth.date,
      ),
    );
  }

  /// One after the other, or two plans would mix.
  Future<void> _run(List<Morning> mornings) => _last = _last.then((_) async {
    try {
      await ref.read(bellProvider).plan(mornings);
    } catch (_) {
      // The card works without the reminder; the next opening tries again. An
      // error that got out would block every later plan.
    }
  });
}
