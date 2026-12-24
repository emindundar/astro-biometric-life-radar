import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_state.dart';

enum Sound {
  squeak0,
  squeak1,
  squeak2,
  giggle,
  low,
  mid,
  high,
  yes,
  hmm,
  thud,
  whoosh,
  gulp,
  star,
  shape,
  note0,
  note1,
  note2,
  note3,
  note4,
  asleep,
  purr,
  dizzy;

  static const squeaks = [squeak0, squeak1, squeak2];

  static const lullaby = [
    note4,
    note3,
    note2,
    note3,
    note4,
    note3,
    note2,
    note3,
    note2,
    note1,
    note2,
    note1,
    note1,
  ];
}

bool _on = true;

void say(Sound sound) {
  if (!_on) return;
  const MethodChannel(
    'astro/voice',
  ).invokeMethod<void>('play', sound.name).ignore();
}

void sayOnLanding(Sound sound, DateTime began) {
  if (DateTime.now().difference(began) < const Duration(seconds: 4)) say(sound);
}

final voiceProvider = NotifierProvider<VoiceNotifier, bool>(VoiceNotifier.new);

class VoiceNotifier extends Notifier<bool> {
  static const _key = 'voice';

  @override
  bool build() => _on = ref.watch(prefsProvider).getBool(_key) ?? true;

  Future<void> forget() async {
    state = _on = true;
    await ref.read(prefsProvider).remove(_key);
  }

  Future<void> turn({required bool on}) async {
    state = _on = on;
    if (on) say(Sound.giggle);
    await ref.read(prefsProvider).setBool(_key, on);
  }
}
