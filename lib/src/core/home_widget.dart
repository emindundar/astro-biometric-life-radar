import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/daily/daily_card.dart';
import '../features/stars/reading.dart';
import 'app_state.dart';

const widgetDays = 14;

Map<String, String>? widgetCard(AppState state, DateTime now) {
  final birth = state.birth;
  final chart = state.chart;
  if (birth == null || chart == null) return null;
  final entry = state.days[dayKey(now)];
  final natal = Natal(birth);
  return {
    if (entry?.matched != null) ...{
      'day': dayKey(now),
      'energy': entry!.energy.name,
      'advice': DailyCard.forDay(chart, now, entry.energy).advice,
    },
    for (var i = 0; i < widgetDays; i++)
      if (Reading(natal, DateTime(now.year, now.month, now.day + i))
          case final reading) ...{
        'title ${dayKey(reading.day)}': reading.title,
        'text ${dayKey(reading.day)}': reading.text,
      },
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
  show(widgetCard(state, ref.read(clockProvider)())).catchError((Object _) {});
});
