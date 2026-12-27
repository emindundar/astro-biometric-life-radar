import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/daily/daily_card.dart';
import '../features/moon/moon_days.dart';
import '../features/stars/reading.dart';
import '../features/stars/reading_texts.dart';
import 'app_state.dart';

const wristDays = 14;

const wristKey = 'wrist';

typedef Packet = Map<String, Object>;

Packet? wristPacket(AppState state, String owner, DateTime now) {
  final (birth, chart) = (state.birth, state.chart);
  if (birth == null || chart == null) return null;
  final natal = Natal(birth);
  return {
    'owner': owner,
    'headlines': [for (final energy in Energy.values) energy.headline],
    'days': [
      for (var ahead = 0; ahead < wristDays; ahead++)
        _day(natal, DateTime(now.year, now.month, now.day + ahead), state.days),
    ],
  };
}

Packet _day(Natal natal, DateTime day, Map<String, DayEntry> entries) {
  final moon = MoonDay(day);
  final cards = [
    for (final energy in Energy.values)
      DailyCard.forDay(natal.chart, day, energy),
  ];
  final entry = entries[dayKey(day)];
  return {
    'day': dayKey(day),
    'title': Reading(natal, day).title,
    'moon': 'Ay ${signPlaces[moon.shownSign]}',
    'lit': litAt(moon.moment),
    'grows': growsAt(moon.moment),
    'topic': cards.first.topic,
    'advices': [
      for (final card in cards)
        entry?.energy == Energy.values[cards.indexOf(card)]
            ? entry?.advice ?? card.advice
            : card.advice,
    ],
    if (entry != null) ...{
      'energy': entry.energy.name,
      'matched': ?entry.matched,
    },
  };
}

class WristReply {
  const WristReply({
    required this.owner,
    required this.day,
    required this.entry,
    required this.at,
  });

  factory WristReply.read(Map<Object?, Object?> reply) {
    if (reply case {
      'owner': final String owner,
      'day': final String day,
      'energy': final String name,
      'at': final int at,
    }) {
      final energy = Energy.values.asNameMap()[name];
      final date = DateTime.tryParse(day);
      final (matched, advice) = (reply['matched'], reply['advice']);
      if (energy != null &&
          date != null &&
          dayKey(date) == day &&
          matched is bool? &&
          advice is String?) {
        return WristReply(
          owner: owner,
          day: date,
          entry: DayEntry(energy, matched, matched == true ? advice : null),
          at: DateTime.fromMillisecondsSinceEpoch(at),
        );
      }
    }
    throw FormatException('wrist reply', reply.keys.toList());
  }

  final String owner;
  final DateTime day;
  final DayEntry entry;
  final DateTime at;
}

abstract class Wrist {
  Future<bool> isThere();
  Future<void> send(Packet? packet);
  Future<List<Object?>> replies();
  Future<void> done(int count);
  void onChange(void Function() changed);
}

class PhoneWrist implements Wrist {
  static const _channel = MethodChannel('astro/wrist');

  static bool get _exists => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<bool> isThere() async =>
      _exists && (await _channel.invokeMethod<bool>('isThere') ?? false);

  @override
  Future<void> send(Packet? packet) async {
    if (_exists) await _channel.invokeMethod<void>('send', packet);
  }

  @override
  Future<List<Object?>> replies() async => _exists
      ? await _channel.invokeListMethod<Object?>('replies') ?? const []
      : const [];

  @override
  Future<void> done(int count) async {
    if (_exists) await _channel.invokeMethod<void>('done', count);
  }

  @override
  void onChange(void Function() changed) {
    if (_exists) _channel.setMethodCallHandler((_) async => changed());
  }
}

final wristProvider = Provider<Wrist>((_) => PhoneWrist());

final wristSyncProvider = NotifierProvider<WristSync, void>(WristSync.new);

class WristSync extends Notifier<void> {
  Future<void> _last = Future.value();

  @override
  void build() {
    ref.watch(wristProvider).onChange(meet);
    ref.listen(appStateProvider, (_, _) => _send());
    meet();
  }

  Future<void> meet() async {
    await collect();
    if (ref.mounted) await _send();
  }

  Future<void> _send() => _guard(() async {
    final wrist = ref.read(wristProvider);
    if (!await wrist.isThere() || !ref.mounted) return;
    final state = ref.read(appStateProvider);
    final packet = state.birth == null
        ? null
        : wristPacket(
            state,
            await _owner(ref.read(prefsProvider)),
            ref.read(clockProvider)(),
          );
    await wrist.send(packet);
  });

  static Future<String> _owner(SharedPreferences prefs) async {
    if (prefs.getString(wristKey) case final known?) return known;
    final random = Random.secure();
    final made = [
      for (var i = 0; i < 4; i++) random.nextInt(1 << 32).toRadixString(36),
    ].join('-');
    await prefs.setString(wristKey, made);
    return made;
  }

  Future<void> collect() => _last = _last.then((_) => _guard(_collect));

  Future<void> _collect() async {
    final wrist = ref.read(wristProvider);
    final replies = await wrist.replies();
    if (replies.isEmpty || !ref.mounted) return;
    await ref.read(appStateProvider.notifier).takePick();
    for (final reply in replies) {
      if (!ref.mounted) return;
      await _guard(() async {
        await _keep(WristReply.read(reply as Map<Object?, Object?>));
      });
    }
    await wrist.done(replies.length);
  }

  Future<void> _keep(WristReply reply) async {
    final prefs = ref.read(prefsProvider);
    final now = ref.read(clockProvider)();
    if (reply.owner != prefs.getString(wristKey) ||
        reply.day.isAfter(now.add(const Duration(days: 1)))) {
      return;
    }
    await ref
        .read(appStateProvider.notifier)
        .takeFromAfar(reply.day, reply.entry, reply.at);
  }

  Future<void> _guard(Future<void> Function() work) async {
    try {
      await work();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'wrist'),
      );
    }
  }
}
