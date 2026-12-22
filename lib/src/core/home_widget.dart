import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/daily/daily_card.dart';
import 'app_state.dart';

/// What the home screen may show: the finished card of one day, and only until
/// that day is over. No birth data and no answer leave the app.
Map<String, String>? widgetCard(AppState state, DateTime now) {
  final entry = state.days[dayKey(now)];
  final chart = state.chart;
  if (chart == null || entry?.matched == null) return null;
  final card = DailyCard.forDay(chart, now, entry!.energy);
  return {
    'day': dayKey(now),
    'energy': entry.energy.name,
    'title': card.headline,
    'text': card.advice,
  };
}

/// Hands the card to the widget on the home screen. It stays on the phone.
final widgetProvider = Provider<Future<void> Function(Map<String, String>?)>((
  _,
) {
  const channel = MethodChannel('astro/widget');
  return (card) => channel.invokeMethod<void>('show', card);
});

/// Keeps the widget in step with the card; watched once by the app.
final widgetSyncProvider = Provider<void>((ref) {
  final state = ref.watch(appStateProvider);
  final show = ref.watch(widgetProvider);
  show(widgetCard(state, ref.read(clockProvider)())).catchError((Object _) {
    // The app works without the widget; the next answer tries again.
  });
});
