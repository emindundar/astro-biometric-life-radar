import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/daily/daily_card.dart';
import 'app_state.dart';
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
  if (reply != null) await PhoneBell().reply(reply);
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
    await prefs.setString(pickKey, '${dayKey(now)} ${energy.name}');
  }
  final card = DailyCard.forDay(chart, now, answered ? today!.energy : energy);
  return (title: card.headline, text: today?.advice ?? card.advice);
}
