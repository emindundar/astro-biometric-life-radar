import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'app_state.dart';

typedef Morning = ({DateTime at, String text});

/// No guilt, no "you missed a day": see docs/content-rules.md.
const reminderTexts = [
  'Bugünün kartı hazır.',
  'Bugün enerjin nasıl? 20 saniyede seç.',
  'Günün kartı sapanda. Çek ve bırak!',
  'Gökyüzünde bir yıldızlık yer var.',
  'Pilo uyandı, çemberini çeviriyor.',
  'Kahven hazırsa kartın da hazır.',
  'Küçük bir öğüt, sonra gün senin.',
];

/// Two weeks of mornings. Every opening of the app plans them anew, so a user
/// who has left is not called for ever.
List<Morning> morningsFrom(
  DateTime now, {
  required int minutes,
  required bool answeredToday,
}) {
  final today = DateTime(now.year, now.month, now.day, 0, minutes);
  final first = answeredToday || !today.isAfter(now) ? 1 : 0;
  return [
    for (var i = first; i < first + 14; i++)
      if (DateTime(now.year, now.month, now.day + i, 0, minutes) case final at)
        (
          at: at,
          text:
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
  late final _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Permission is asked when the user wants the reminder, not before.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    ),
  );

  /// True when the user lets us ring.
  Future<bool> ask() async {
    await _ready;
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

  /// Replaces everything planned before.
  Future<void> plan(List<Morning> mornings) async {
    await _ready;
    await _plugin.cancelAll();
    for (final (id, (:at, :text)) in mornings.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: 'Günaydın!',
        body: text,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('morning', 'Sabah hatırlatması'),
          iOS: DarwinNotificationDetails(),
        ),
      );
    }
  }
}

final bellProvider = Provider((_) => PhoneBell());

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
    if (minutes == null) return;
    final now = ref.read(clockProvider)();
    final today = ref.read(appStateProvider).days[dayKey(now)];
    await _run(
      morningsFrom(now, minutes: minutes, answeredToday: today != null),
    );
  }

  /// One after the other, or two plans would mix.
  Future<void> _run(List<Morning> mornings) => _last = _last.then((_) async {
    try {
      await ref.read(bellProvider).plan(mornings);
    } on PlatformException {
      // The card works without the reminder; the next opening tries again.
    }
  });
}
