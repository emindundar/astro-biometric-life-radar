import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/chart/cities.dart';
import '../features/chart/natal_chart.dart';
import '../features/daily/daily_card.dart';
import '../features/mail/letter.dart';
import '../features/pocket/pocket.dart';
import '../features/sky/sky_now.dart';
import '../features/sleep/bedtime.dart';
import '../features/sky/wanted.dart';
import '../features/time/traces.dart';
import '../features/two/people.dart';
import '../features/watch/night.dart';
import '../ui/voice.dart';
import 'picks.dart';
import 'sweep.dart';
import 'where.dart';
import 'wrist.dart';

final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme';

  @override
  ThemeMode build() {
    final saved = ref.watch(prefsProvider).getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> choose(ThemeMode mode) async {
    state = mode;
    await ref.read(prefsProvider).setString(_key, mode.name);
  }

  Future<void> forget() async {
    state = ThemeMode.system;
    await ref.read(prefsProvider).remove(_key);
  }
}

final placeProvider = NotifierProvider<PlaceNotifier, City?>(PlaceNotifier.new);

class PlaceLostNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool lost) => state = lost;
}

final placeLostProvider = NotifierProvider<PlaceLostNotifier, bool>(
  PlaceLostNotifier.new,
);

class PlaceNotifier extends Notifier<City?> {
  static const _key = 'place';
  static const _hereKey = 'here';
  static const _rest = Duration(minutes: 30);

  DateTime? _looked;
  bool _looking = false;

  @override
  City? build() {
    final prefs = ref.watch(prefsProvider);
    return _named(prefs.getString(_hereKey)) ?? _named(prefs.getString(_key));
  }

  static City? _named(String? name) =>
      cities.where((city) => city.name == name).firstOrNull;

  void _isLost(bool lost) => ref.read(placeLostProvider.notifier).set(lost);

  Future<void> choose(City city) async {
    state = city;
    _isLost(false);
    final prefs = ref.read(prefsProvider);
    await Future.wait([
      prefs.remove(_hereKey),
      prefs.setString(_key, city.name),
    ]);
  }

  Future<void> follow(City city) async {
    state = city;
    _isLost(false);
    await ref.read(prefsProvider).setString(_hereKey, city.name);
  }

  Future<void> lookAgain() async {
    final prefs = ref.read(prefsProvider);
    final before = prefs.getString(_hereKey);
    final now = ref.read(clockProvider)();
    final looked = _looked;
    if (_looking ||
        before == null ||
        looked != null && now.difference(looked).abs() < _rest) {
      return;
    }
    _looking = true;
    final City? city;
    try {
      city = nearestCity(
        await ref.read(whereProvider)(quiet: true),
        known: _named(before),
      );
    } on Exception catch (error) {
      if (ref.mounted &&
          prefs.getString(_hereKey) == before &&
          error is PlatformException &&
          error.code == 'denied') {
        _isLost(true);
      }
      return;
    } finally {
      _looking = false;
    }
    if (!ref.mounted || prefs.getString(_hereKey) != before) return;
    if (city == null || cityOverhead(city, null, now) == null) return;
    _looked = now;
    _isLost(false);
    if (city.name != before) await follow(city);
  }

  Future<void> forget() async {
    state = null;
    _isLost(false);
    final prefs = ref.read(prefsProvider);
    await Future.wait([prefs.remove(_hereKey), prefs.remove(_key)]);
  }
}

class DayEntry {
  const DayEntry(this.energy, [this.matched, this.advice]);

  final Energy energy;

  final bool? matched;

  final String? advice;
}

class AppState {
  AppState({this.birth, this.days = const {}})
    : chart = birth == null ? null : NatalChart(birth);

  final BirthData? birth;
  final NatalChart? chart;

  final Map<String, DayEntry> days;
}

String dayKey(DateTime day) => day.toIso8601String().substring(0, 10);

class AppStateNotifier extends Notifier<AppState> {
  static const _birthKey = 'birth';
  static const _daysKey = 'days';
  static const _touchedKey = 'touched';

  @override
  AppState build() {
    return stored(ref.watch(prefsProvider));
  }

  static AppState stored(SharedPreferences prefs) =>
      read(prefs.getString(_birthKey), prefs.getString(_daysKey));

  Future<void> takePick() async {
    for (final MapEntry(key: day, value: pick)
        in (await Picks().read()).entries) {
      if (!ref.mounted) return;
      await takeFromAfar(DateTime.parse(day), DayEntry(pick.energy), pick.at);
      await Picks().drop(day);
    }
  }

  static AppState read(String? birth, String? days) {
    return AppState(
      birth: birth == null
          ? null
          : BirthData.fromJson(jsonDecode(birth) as Map<String, dynamic>),
      days: {
        if (days != null)
          for (final MapEntry(:key, :value)
              in (jsonDecode(days) as Map<String, dynamic>).entries)
            key: DayEntry(
              Energy.values.byName(value['energy'] as String),
              value['matched'] as bool?,
              value['advice'] as String?,
            ),
      },
    );
  }

  Future<void> saveBirth(BirthData birth) async {
    state = AppState(birth: birth, days: state.days);
    await ref
        .read(prefsProvider)
        .setString(_birthKey, jsonEncode(birth.toJson()));
  }

  static Map<String, int> _touched(SharedPreferences prefs) =>
      switch (prefs.getString(_touchedKey)) {
        final saved? => (jsonDecode(saved) as Map<String, dynamic>).cast(),
        null => const {},
      };

  Future<void> _touch(DateTime day, DateTime at) async {
    final all = {
      ..._touched(ref.read(prefsProvider)),
      dayKey(day): at.millisecondsSinceEpoch,
    };
    final kept = (all.keys.toList()..sort()).reversed.take(wristDays);
    await ref
        .read(prefsProvider)
        .setString(_touchedKey, jsonEncode({for (final k in kept) k: all[k]}));
  }

  static Future<void> forgetTimes(SharedPreferences prefs, String? days) async {
    Map<String, dynamic> read(String? days) =>
        days == null ? const {} : jsonDecode(days) as Map<String, dynamic>;
    final (before, after) = (read(prefs.getString(_daysKey)), read(days));
    await prefs.setString(
      _touchedKey,
      jsonEncode({
        for (final MapEntry(:key, :value) in _touched(prefs).entries)
          if (jsonEncode(before[key]) == jsonEncode(after[key])) key: value,
      }),
    );
  }

  Future<void> takeFromAfar(DateTime day, DayEntry entry, DateTime at) async {
    if (state.birth == null) return;
    final key = dayKey(day);
    if (state.days[key] case final mine?) {
      final (here, there) = (mine.matched != null, entry.matched != null);
      final touched = _touched(ref.read(prefsProvider))[key];
      final isLater = touched == null
          ? !here
          : at.millisecondsSinceEpoch >= touched;
      if (here && !there || here == there && !isLater) return;
    }
    await saveDay(day, entry, at: at);
  }

  Future<void> saveDay(DateTime day, DayEntry entry, {DateTime? at}) async {
    final prefs = ref.read(prefsProvider);
    state = AppState(
      birth: state.birth,
      days: {...state.days, dayKey(day): entry},
    );
    await prefs.setString(
      _daysKey,
      jsonEncode({
        for (final MapEntry(:key, :value) in state.days.entries)
          key: {
            'energy': value.energy.name,
            'matched': value.matched,
            'advice': ?value.advice,
          },
      }),
    );
    await _touch(day, at ?? ref.read(clockProvider)());
    await Picks().drop(dayKey(day));
  }

  Future<void> deleteEverything() async {
    state = AppState();
    final prefs = ref.read(prefsProvider);
    await prefs.remove(_birthKey);
    await prefs.remove(_daysKey);
    await prefs.remove(_touchedKey);
    await prefs.remove(wristKey);
    await Picks().forget();
    await prefs.remove('weather');
    await ref.read(pocketProvider.notifier).forget();
    await ref.read(placeProvider.notifier).forget();
    await ref.read(peopleProvider.notifier).forget();
    await ref.read(lettersProvider.notifier).forget();
    await ref.read(wantedProvider.notifier).forget();
    await ref.read(tracesProvider.notifier).forget();
    await ref.read(sleptProvider.notifier).forget();
    await ref.read(readsSleepProvider.notifier).turnOff();
    await ref.read(themeModeProvider.notifier).forget();
    await ref.read(voiceProvider.notifier).forget();
    unawaited(sweepCopies());
  }
}
