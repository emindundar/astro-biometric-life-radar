import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../stars/natal.dart';
import 'touch.dart';

class Trace {
  const Trace(this.text, this.day);

  final String text;

  final String day;

  DateTime get date => DateTime.parse(day);
}

final lifeSkyProvider = Provider<LifeSky?>(
  (ref) => switch (ref.watch(natalProvider)) {
    final natal? => LifeSky(natal.birth),
    null => null,
  },
);

final tracesProvider = NotifierProvider<TracesNotifier, List<Trace>>(
  TracesNotifier.new,
);

class TracesNotifier extends Notifier<List<Trace>> {
  static const _key = 'traces';

  @override
  List<Trace> build() => read(ref.watch(prefsProvider).getString(_key));

  static List<Trace> read(String? saved) => [
    if (saved != null)
      for (final trace in jsonDecode(saved) as List<dynamic>)
        Trace(trace['text'] as String, trace['day'] as String),
  ];

  Future<void> leave(String text, DateTime day) =>
      _keep([...state, Trace(text, dayKey(day))]);

  Future<void> putBack(Trace trace, int place) =>
      _keep([...state]..insert(place.clamp(0, state.length), trace));

  Future<int> remove(Trace trace) async {
    final place = state.indexWhere(
      (other) => other.day == trace.day && other.text == trace.text,
    );
    if (place >= 0) await _keep([...state]..removeAt(place));
    return place;
  }

  Future<void> _keep(List<Trace> traces) async {
    state = traces;
    await ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode([
            for (final trace in traces) {'text': trace.text, 'day': trace.day},
          ]),
        );
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
  }
}

typedef Echo = ({Trace trace, Touch touch});

typedef Memory = List<({Trace trace, List<Touch> touches})>;

Memory remember(LifeSky sky, List<Trace> traces) => [
  for (final trace in traces)
    (
      trace: trace,
      touches: [
        for (final (:touch, miss: _) in sky.touchesOn(trace.date))
          if (touch.mover != Planet.moon) touch,
      ],
    ),
];

Echo? echoOn(LifeSky sky, Memory memory, DateTime day) {
  final start = DateTime(day.year, day.month, day.day);
  final end = DateTime(day.year, day.month, day.day + 1);
  final found = [
    for (final (:trace, :touches) in memory)
      if (start.difference(trace.date).inDays > 30)
        for (final touch in touches)
          if (sky.crosses(touch, start, end)) (trace: trace, touch: touch),
  ];
  if (found.isEmpty) return null;
  return found.reduce(
    (a, b) => b.touch.mover.round > a.touch.mover.round ? b : a,
  );
}

final memoryProvider = Provider<Memory>(
  (ref) => switch (ref.watch(lifeSkyProvider)) {
    final sky? => remember(sky, ref.watch(tracesProvider)),
    null => const [],
  },
);

final echoProvider = Provider.autoDispose.family<Echo?, String>(
  (ref, day) => switch (ref.watch(lifeSkyProvider)) {
    final sky? => echoOn(sky, ref.watch(memoryProvider), DateTime.parse(day)),
    null => null,
  },
);
