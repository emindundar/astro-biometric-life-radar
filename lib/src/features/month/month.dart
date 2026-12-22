import '../../core/app_state.dart';
import '../daily/daily_card.dart';

const weekdayLetters = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

/// What the answers of one month add up to. Says only what the answers show;
/// where they do not, it is null.
class Month {
  Month(this.first, Map<String, DayEntry> days)
    : days = {
        for (final MapEntry(:key, :value) in days.entries)
          if (key.startsWith(dayKey(first).substring(0, 8)))
            DateTime.parse(key): value,
      };

  /// The first day of the month.
  final DateTime first;
  final Map<DateTime, DayEntry> days;

  int get length => DateTime(first.year, first.month + 1, 0).day;

  bool get hasEnough => days.length >= 3;

  int count(Energy energy) =>
      days.values.where((day) => day.energy == energy).length;

  /// The energy chosen most often, if one stands out.
  Energy? get mostly =>
      hasEnough ? _top({for (final e in Energy.values) e: count(e)}) : null;

  /// The weekday, 1 to 7, that was high most of the time. Counted against its
  /// own days, or the weekday the app is opened most would always win.
  int? get livelyWeekday {
    final share = <int, double>{};
    for (var weekday = 1; weekday <= 7; weekday++) {
      final met = [
        for (final MapEntry(key: day, value: entry) in days.entries)
          if (day.weekday == weekday) entry.energy,
      ];
      if (met.length < 2) continue;
      share[weekday] = met.where((e) => e == Energy.high).length / met.length;
    }
    final top = _top(share);
    return top != null && share[top]! > 0.5 ? top : null;
  }

  /// The advice the user called right, newest first.
  List<({DateTime day, String advice})> get liked => [
    for (final day in days.keys.toList()..sort((a, b) => b.compareTo(a)))
      if (days[day]!.advice case final advice?) (day: day, advice: advice),
  ];
}

/// The key with the highest count, or null when two share it.
K? _top<K, N extends num>(Map<K, N> counts) {
  if (counts.isEmpty) return null;
  final most = counts.values.reduce((a, b) => a > b ? a : b);
  final winners = counts.keys.where((key) => counts[key] == most);
  return winners.length == 1 ? winners.single : null;
}
