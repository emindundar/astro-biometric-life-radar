import 'package:shared_preferences/shared_preferences.dart';

import '../features/daily/daily_card.dart';

typedef Pick = ({Energy energy, DateTime at});

class Picks {
  static const _key = 'picks';
  final _store = SharedPreferencesAsync();

  Future<Map<String, Pick>> read() async => {
    for (final pick in await _store.getStringList(_key) ?? const <String>[])
      if (pick.split(' ') case [final day, final name, final at])
        if ((Energy.values.asNameMap()[name], int.tryParse(at)) case (
          final energy?,
          final at?,
        ))
          day: (energy: energy, at: DateTime.fromMillisecondsSinceEpoch(at)),
  };

  Future<void> _write(Map<String, Pick> picks) => picks.isEmpty
      ? forget()
      : _store.setStringList(_key, [
          for (final MapEntry(:key, :value) in picks.entries)
            '$key ${value.energy.name} ${value.at.millisecondsSinceEpoch}',
        ]);

  Future<void> put(String day, Energy energy, DateTime at) async =>
      _write({...await read(), day: (energy: energy, at: at)});

  Future<void> drop(String day) async {
    final picks = await read();
    if (picks.remove(day) != null) await _write(picks);
  }

  Future<void> forget() => _store.remove(_key);
}
