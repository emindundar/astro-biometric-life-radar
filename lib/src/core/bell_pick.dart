import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/daily/daily_card.dart';
import '../features/weather/weather.dart';
import 'app_state.dart';
import 'picks.dart';
import 'reminder.dart';

typedef BellReply = ({String title, String text});

@pragma('vm:entry-point')
Future<void> pickedOnBell(NotificationResponse tap) async {
  final energy = Energy.values.asNameMap()[tap.actionId];
  if (energy == null) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final reply = await keepPick(prefs, energy, DateTime.now());
  if (reply == null) return;
  await PhoneBell().reply(reply);
  if (Platform.isAndroid) await planAhead(prefs, PhoneBell());
}

Future<void> planAhead(SharedPreferences prefs, PhoneBell bell) async {
  final box = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      bellProvider.overrideWithValue(bell),
    ],
  );
  try {
    await box.read(forecastProvider.future);
    await box.read(reminderProvider.notifier).plan();
  } finally {
    box.dispose();
  }
}

Future<BellReply?> keepPick(
  SharedPreferences prefs,
  Energy energy,
  DateTime now,
) async {
  await prefs.reload();
  final state = AppStateNotifier.stored(prefs);
  final chart = state.chart;
  if (chart == null) return null;
  final today = state.days[dayKey(now)];
  final answered = today?.matched != null;
  if (!answered) {
    await Picks().put(dayKey(now), energy, now);
  }
  final card = DailyCard.forDay(chart, now, answered ? today!.energy : energy);
  return (title: card.headline, text: today?.advice ?? card.advice);
}
