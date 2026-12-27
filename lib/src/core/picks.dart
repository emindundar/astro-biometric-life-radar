import 'package:shared_preferences/shared_preferences.dart';

import '../features/daily/daily_card.dart';

class Picks {
  static const _key = 'picks';
  final _store = SharedPreferencesAsync();

  Future<Map<String, Energy>> read() async => {
    for (final pick in await _store.getStringList(_key) ?? const <String>[])
      if (pick.split(' ') case [final day, final name])
        day: ?Energy.values.asNameMap()[name],
  };

  Future<void> _write(Map<String, Energy> picks) => picks.isEmpty
      ? forget()
      : _store.setStringList(_key, [
          for (final MapEntry(:key, :value) in picks.entries)
            '$key ${value.name}',
        ]);

  Future<void> put(String day, Energy energy) async =>
      _write({...await read(), day: energy});

  Future<void> drop(String day) async {
    final picks = await read();
    if (picks.remove(day) != null) await _write(picks);
  }

  Future<void> forget() => _store.remove(_key);
}
