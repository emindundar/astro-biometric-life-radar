import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/stars/reading.dart';
import '../features/stars/reading_texts.dart';
import '../features/weather/weather.dart';
import 'app_state.dart';

const widgetDays = 14;

Map<String, String>? widgetCard(
  AppState state,
  DateTime now, [
  Forecast? forecast,
]) {
  final birth = state.birth;
  if (birth == null) return null;
  final entry = state.days[dayKey(now)];
  final natal = Natal(birth);
  return {
    if (entry?.matched != null) ...{
      'day': dayKey(now),
      'energy': entry!.energy.name,
    },
    for (var i = 0; i < widgetDays; i++)
      if (Reading(natal, DateTime(now.year, now.month, now.day + i))
          case final reading) ...{
        'title ${dayKey(reading.day)}': reading.title,
        'text ${dayKey(reading.day)}': reading.text,
        'moon ${dayKey(reading.day)}': 'Ay ${signPlaces[reading.moonSign]}',
        'sky ${dayKey(reading.day)}': [
          for (final place in reading.now.values) place.round(),
        ].join(','),
      },
    if (forecast != null) ...{'city': forecast.city, 'falls': forecast.falls},
  };
}

final widgetProvider = Provider<Future<void> Function(Map<String, String>?)>((
  _,
) {
  const channel = MethodChannel('astro/widget');
  return (card) => channel.invokeMethod<void>('show', card);
});

final widgetSyncProvider = Provider<void>((ref) {
  final state = ref.watch(appStateProvider);
  final show = ref.watch(widgetProvider);
  final forecast = ref.watch(forecastProvider.select((f) => f.value));
  show(
    widgetCard(state, ref.read(clockProvider)(), forecast),
  ).catchError((Object _) {});
});
