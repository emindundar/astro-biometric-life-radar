import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../daily/daily_card.dart';

typedef Span = ({DateTime from, DateTime to, String source});

class Health {
  const Health();

  static const _channel = MethodChannel('astro/sleep');

  Future<bool> isThere() async {
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } on Exception {
      return false;
    }
  }

  Future<bool> ask() async {
    try {
      return await _channel.invokeMethod<bool>('ask') ?? false;
    } on Exception {
      return false;
    }
  }

  Future<bool> isAllowed() async {
    try {
      return await _channel.invokeMethod<bool>('allowed') ?? false;
    } on Exception {
      return false;
    }
  }

  Future<List<Span>> asleepSince(DateTime from) async {
    try {
      final spans = await _channel.invokeListMethod<List<dynamic>>(
        'read',
        from.millisecondsSinceEpoch,
      );
      return [
        for (final span in spans ?? const <List<dynamic>>[])
          (
            from: _time(span[0] as int),
            to: _time(span[1] as int),
            source: span[2] as String,
          ),
      ];
    } on Exception {
      return const [];
    }
  }

  static DateTime _time(int at) => DateTime.fromMillisecondsSinceEpoch(at);
}

class Night {
  const Night(this.slept, this.usual);

  final Duration slept;
  final Duration? usual;

  static const _same = Duration(minutes: 45);

  Energy? get hint => switch (usual) {
    null => null,
    final usual when slept <= usual - _same => Energy.low,
    final usual when slept >= usual + _same => Energy.high,
    _ => Energy.mid,
  };

  String get length {
    final hours = slept.inHours;
    final minutes = slept.inMinutes % 60;
    return minutes == 0 ? '$hours saat' : '$hours saat $minutes dakika';
  }

  String get words => switch (hint) {
    null => '$length uyudun.',
    final hint =>
      '$length uyudun, ${switch (hint) {
        Energy.low => 'her zamankinden kısa',
        Energy.mid => 'her zamanki gibi',
        Energy.high => 'her zamankinden uzun',
      }}. Ama son söz senin.',
  };
}

const sleptLabels = {
  Energy.low: 'Az',
  Energy.mid: 'Her zamanki gibi',
  Energy.high: 'Uzun',
};

const sleptWords = {
  Energy.low: 'Az uyudun. Boncuk hazır, son söz senin.',
  Energy.mid: 'Her zamanki gibi uyudun. Boncuk hazır, son söz senin.',
  Energy.high: 'Uzun uyudun. Boncuk hazır, son söz senin.',
};

const moodLabels = {
  Energy.low: 'Keyifsiz',
  Energy.mid: 'İdare eder',
  Energy.high: 'Yerinde',
};

const moodWords = {
  Energy.low: 'Olur böyle günler. Boncuk hazır, son söz senin.',
  Energy.mid: 'Sakin bir başlangıç. Boncuk hazır, son söz senin.',
  Energy.high: 'Ne güzel! Boncuk hazır, son söz senin.',
};

Energy? beadFor({required Energy? mood, required Energy? slept}) => mood == null
    ? null
    : Energy.values[((mood.index * 2 + (slept ?? mood).index) / 3).round()];

const _pause = Duration(minutes: 90);
const _shortest = Duration(hours: 2);
const _longest = Duration(hours: 16);
const _nights = 14;
const _enough = 5;

Duration? sleptBefore(List<Span> asleep, DateTime day) {
  final begins = DateTime(day.year, day.month, day.day - 1, 18);
  final ends = DateTime(day.year, day.month, day.day, 12);
  Duration? total;
  for (final sleep in _sleeps(asleep)) {
    if (sleep.from.isBefore(begins) || !sleep.from.isBefore(ends)) continue;
    total = (total ?? Duration.zero) + sleep.slept;
  }
  return total == null || total < _shortest || total > _longest ? null : total;
}

List<({DateTime from, Duration slept})> _sleeps(List<Span> asleep) {
  final spans = [
    for (final span in asleep)
      if (span.to.isAfter(span.from)) span,
  ]..sort((a, b) => a.from.compareTo(b.from));
  final sleeps = <({DateTime from, Duration slept})>[];
  DateTime? end;
  for (final (:from, :to, source: _) in spans) {
    if (end == null || from.difference(end) > _pause) {
      sleeps.add((from: from, slept: to.difference(from)));
      end = to;
    } else if (to.isAfter(end)) {
      final last = sleeps.removeLast();
      final fresh = to.difference(from.isAfter(end) ? from : end);
      sleeps.add((from: last.from, slept: last.slept + fresh));
      end = to;
    }
  }
  return sleeps;
}

Night? nightBefore(List<Span> asleep, DateTime day) {
  Night? best;
  var known = -1;
  for (final source in {for (final span in asleep) span.source}) {
    final own = [
      for (final span in asleep)
        if (span.source == source) span,
    ];
    final slept = sleptBefore(own, day);
    if (slept == null) continue;
    final others = [
      for (var i = 1; i <= _nights; i++)
        ?sleptBefore(own, DateTime(day.year, day.month, day.day - i)),
    ]..sort();
    if (others.length <= known) continue;
    known = others.length;
    best = Night(slept, known < _enough ? null : others[known ~/ 2]);
  }
  return best;
}

bool isAdult(DateTime born, DateTime now) =>
    !DateTime(born.year + 18, born.month, born.day).isAfter(now);

final healthProvider = Provider((_) => const Health());

final mayReadSleepProvider = FutureProvider.autoDispose<bool>((ref) async {
  final born = ref.watch(appStateProvider.select((s) => s.birth?.date));
  return born != null &&
      isAdult(born, ref.read(clockProvider)()) &&
      await ref.read(healthProvider).isThere();
});

final sleepAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(healthProvider).isAllowed(),
);

final readsSleepProvider = NotifierProvider<ReadsSleepNotifier, bool>(
  ReadsSleepNotifier.new,
);

class ReadsSleepNotifier extends Notifier<bool> {
  static const _key = 'readsSleep';

  @override
  bool build() => ref.watch(prefsProvider).getBool(_key) ?? false;

  Future<bool> turnOn() async {
    if (!await ref.read(healthProvider).ask()) return false;
    ref.invalidate(sleepAllowedProvider);
    state = true;
    await ref.read(prefsProvider).setBool(_key, true);
    return true;
  }

  Future<void> turnOff() async {
    state = false;
    await ref.read(prefsProvider).remove(_key);
  }
}

final nightProvider = FutureProvider.autoDispose.family<Night?, String>((
  ref,
  day,
) async {
  if (!ref.watch(readsSleepProvider)) return null;
  if (!await ref.watch(mayReadSleepProvider.future)) return null;
  if (!await ref.watch(sleepAllowedProvider.future)) return null;
  final date = DateTime.parse(day);
  final asleep = await ref
      .read(healthProvider)
      .asleepSince(DateTime(date.year, date.month, date.day - _nights - 2));
  return nightBefore(asleep, date);
});
