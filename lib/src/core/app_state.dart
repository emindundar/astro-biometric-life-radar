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
import 'sweep.dart';
import 'where.dart';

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

const pickKey = 'pick';

String dayKey(DateTime day) => day.toIso8601String().substring(0, 10);

class AppStateNotifier extends Notifier<AppState> {
  static const _birthKey = 'birth';
  static const _daysKey = 'days';

  @override
  AppState build() {
    return stored(ref.watch(prefsProvider));
  }

  static AppState stored(SharedPreferences prefs) =>
      read(prefs.getString(_birthKey), prefs.getString(_daysKey));

  Future<void> takePick() async {
    final prefs = ref.read(prefsProvider);
    await prefs.reload();
    if (!ref.mounted) return;
    final pick = prefs.getString(pickKey)?.split(' ');
    if (pick == null) return;
    final [day, name] = pick;
    final energy = Energy.values.byName(name);
    final entry = state.days[day];
    if (state.birth == null || entry?.matched != null) {
      await prefs.remove(pickKey);
    } else {
      await saveDay(DateTime.parse(day), DayEntry(energy));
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

  Future<void> saveDay(DateTime day, DayEntry entry) async {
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
    await prefs.remove(pickKey);
  }

  Future<void> deleteEverything() async {
    state = AppState();
    final prefs = ref.read(prefsProvider);
    await prefs.remove(_birthKey);
    await prefs.remove(_daysKey);
    await prefs.remove(pickKey);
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
