import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../chart/cities.dart';
import 'sky_events.dart';

typedef Wanted = ({String id, DateTime rings, String text, bool visible});

extension Ringing on SkyEvent {
  String get id => '$title ${dayKey(local)}';

  DateTime get rings {
    final spot = switch (local.hour) {
      < 9 => DateTime.utc(local.year, local.month, local.day - 1, 21, 30),
      _ => local.subtract(const Duration(minutes: 90)),
    };
    return spot.subtract(offset);
  }

  Wanted get wanted => (
    id: id,
    rings: rings,
    text: '${when(rings)}: $title. $words',
    visible: true,
  );
}

final wantedProvider = NotifierProvider<WantedNotifier, List<Wanted>>(
  WantedNotifier.new,
);

class WantedNotifier extends Notifier<List<Wanted>> {
  static const _key = 'wanted';

  @override
  List<Wanted> build() {
    ref.listen(placeProvider, (_, city) {
      if (city != null && state.isNotEmpty) _move(city);
    });
    return [
      if (ref.watch(prefsProvider).getString(_key) case final saved?)
        for (final one in jsonDecode(saved) as List<dynamic>)
          (
            id: one['id'] as String,
            rings: DateTime.parse(one['rings'] as String),
            text: one['text'] as String,
            visible: one['visible'] as bool? ?? true,
          ),
    ];
  }

  Future<void> _move(City city) => _keep([
    for (final one in state)
      _over(city, one) ??
          (id: one.id, rings: one.rings, text: one.text, visible: false),
  ]);

  Wanted? _over(City city, Wanted one) {
    Duration gap(SkyEvent event) => event.rings.difference(one.rings).abs();
    final same = skyEvents(
      one.rings.subtract(const Duration(days: 2)),
      city,
      days: 5,
    ).where((event) => one.id.startsWith('${event.title} ')).toList();
    if (same.isEmpty) return null;
    return same.reduce((a, b) => gap(b) < gap(a) ? b : a).wanted;
  }

  bool has(SkyEvent event) => state.any((one) => one.id == event.id);

  Future<void> want(SkyEvent event) => _keep([
    for (final one in state)
      if (one.id != event.id && one.rings.isAfter(ref.read(clockProvider)()))
        one,
    event.wanted,
  ]);

  Future<void> drop(SkyEvent event) => _keep([
    for (final one in state)
      if (one.id != event.id) one,
  ]);

  Future<void> _keep(List<Wanted> wanted) async {
    state = wanted;
    await ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode([
            for (final one in wanted)
              {
                'id': one.id,
                'rings': one.rings.toUtc().toIso8601String(),
                'text': one.text,
                'visible': one.visible,
              },
          ]),
        );
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
  }
}
