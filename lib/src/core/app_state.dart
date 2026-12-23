import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/chart/cities.dart';
import '../features/chart/natal_chart.dart';
import '../features/daily/daily_card.dart';
import '../features/pocket/pocket.dart';
import '../features/two/people.dart';

/// Overridden in main() and in tests.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

/// Overridden in tests to fix the day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);

/// Day, night, or whatever the phone uses.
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

/// The city the user says they are in; null until they say so.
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

/// What the user told us on one day.
class DayEntry {
  const DayEntry(this.energy, [this.matched, this.advice]);

  final Energy energy;

  /// Whether the card felt right; null until answered.
  final bool? matched;

  /// The advice, when it felt right. Kept word for word: the texts and the
  /// birth data may change later. Null on days from before it was kept.
  final String? advice;
}

class AppState {
  AppState({this.birth, this.days = const {}})
    : chart = birth == null ? null : NatalChart(birth);

  final BirthData? birth;
  final NatalChart? chart;

  /// Keyed by [dayKey].
  final Map<String, DayEntry> days;
}

String dayKey(DateTime day) => day.toIso8601String().substring(0, 10);

/// Everything stays on the phone. A copy leaves it only when the user makes one
/// (backup.dart) or through the phone's own encrypted backup.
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
    await ref.read(themeModeProvider.notifier).forget();
  }
}
