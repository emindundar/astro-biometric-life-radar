import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/month/month.dart';
import 'package:flutter_test/flutter_test.dart';

Month december(Map<int, Energy> days) => Month(DateTime(2026, 12), {
  for (final MapEntry(:key, :value) in days.entries)
    dayKey(DateTime(2026, 12, key)): DayEntry(value, true),
});

void main() {
  const low = Energy.low, mid = Energy.mid, high = Energy.high;

  test('it says nothing about the user from two days', () {
    final month = december({1: high, 2: high});
    expect(month.mostly, isNull);
    expect(month.hasEnough, isFalse);
  });

  test('a tie is not called a winner', () {
    final month = december({1: low, 2: low, 3: high, 4: high});
    expect(month.hasEnough, isTrue);
    expect(month.mostly, isNull);
    expect(december({1: low, 2: mid, 3: mid}).mostly, mid);
  });

  test('a lively weekday needs two of them and no rival', () {
    // 4 and 11 December 2026 are Fridays, 5 and 12 are Saturdays.
    expect(december({4: high, 5: mid, 6: low}).livelyWeekday, isNull);
    expect(december({4: high, 11: high, 5: high}).livelyWeekday, 5);
    expect(
      december({4: high, 11: high, 5: high, 12: high}).livelyWeekday,
      isNull,
    );
  });

  test('opening the app every Friday does not make Fridays lively', () {
    // Fridays high, high, low, low; the one Saturday is too little to compare.
    final days = {4: high, 11: high, 18: low, 25: low, 5: high};
    expect(december(days).livelyWeekday, isNull);
  });

  test('other months do not count, a picked card does', () {
    final month = Month(DateTime(2026, 12), {
      '2026-11-30': const DayEntry(high, true),
      '2027-01-01': const DayEntry(high, true),
      '2026-12-05': const DayEntry(low),
      '2026-12-06': const DayEntry(mid, true, 'Dinlen.'),
    });
    expect(month.count(high), 0);
    expect(month.count(low), 1);
    expect(month.count(mid), 1);
    expect(month.liked.single.advice, 'Dinlen.');
  });

  test('a month knows its length and first weekday', () {
    final month = Month(DateTime(2027, 2), const {});
    expect(month.length, 28);
    expect(month.first.weekday, DateTime.monday);
  });
}
