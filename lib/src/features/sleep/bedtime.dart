import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';

bool isBedtime(DateTime now) => now.hour >= 20 || now.hour < 5;

String nightOf(DateTime now) =>
    dayKey(DateTime(now.year, now.month, now.day, now.hour - 12));

final sleptProvider = NotifierProvider<SleptNotifier, String?>(
  SleptNotifier.new,
);

class SleptNotifier extends Notifier<String?> {
  static const _key = 'slept';

  @override
  String? build() => ref.watch(prefsProvider).getString(_key);

  bool isAsleep(DateTime now) => isBedtime(now) && state == nightOf(now);

  bool sleptLastNight(DateTime now) =>
      now.hour >= 5 && now.hour < 12 && state == nightOf(now);

  Future<void> sleep(DateTime now) async {
    state = nightOf(now);
    await ref.read(prefsProvider).setString(_key, nightOf(now));
  }

  Future<void> forget() async {
    state = null;
    await ref.read(prefsProvider).remove(_key);
  }
}
