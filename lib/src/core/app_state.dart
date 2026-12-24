import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/chart/cities.dart';
import '../features/chart/natal_chart.dart';
import '../features/daily/daily_card.dart';
import '../features/mail/letter.dart';
import '../features/pocket/pocket.dart';
import '../features/sleep/bedtime.dart';
import '../features/two/people.dart';
import '../features/watch/night.dart';
import '../ui/voice.dart';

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

class PlaceNotifier extends Notifier<City?> {
  static const _key = 'place';

  @override
  City? build() {
    final saved = ref.watch(prefsProvider).getString(_key);
    return cities.where((city) => city.name == saved).firstOrNull;
  }

  Future<void> choose(City city) async {
    state = city;
    await ref.read(prefsProvider).setString(_key, city.name);
  }

  Future<void> forget() async {
    state = null;
    await ref.read(prefsProvider).remove(_key);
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

  @override
  AppState build() {
    final prefs = ref.watch(prefsProvider);
    return read(prefs.getString(_birthKey), prefs.getString(_daysKey));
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
    state = AppState(
      birth: state.birth,
      days: {...state.days, dayKey(day): entry},
    );
    await ref
        .read(prefsProvider)
        .setString(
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
  }

  Future<void> deleteEverything() async {
    state = AppState();
    final prefs = ref.read(prefsProvider);
    await prefs.remove(_birthKey);
    await prefs.remove(_daysKey);
    await ref.read(pocketProvider.notifier).forget();
    await ref.read(placeProvider.notifier).forget();
    await ref.read(peopleProvider.notifier).forget();
    await ref.read(lettersProvider.notifier).forget();
    await ref.read(sleptProvider.notifier).forget();
    await ref.read(readsSleepProvider.notifier).turnOff();
    await ref.read(themeModeProvider.notifier).forget();
    await ref.read(voiceProvider.notifier).forget();
  }
}
