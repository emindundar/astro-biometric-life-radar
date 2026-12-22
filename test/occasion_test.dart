import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/daily/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final born = DateTime(1995, 6, 10);
  Occasion? on(int year, int month, int day, [DateTime? birth]) =>
      occasionOf(DateTime(year, month, day, 9), birth ?? born);

  test('the birthday comes first, then the new year', () {
    expect(on(2027, 6, 10), Occasion.birthday);
    expect(on(2027, 6, 11), isNull);
    expect(on(2027, 1, 1), Occasion.newYear);
    expect(on(2027, 1, 1, DateTime(1990)), Occasion.birthday);
  });

  test('born on 29 February, celebrated every year', () {
    final leap = DateTime(1996, 2, 29);
    expect(on(2027, 2, 28, leap), Occasion.birthday);
    expect(on(2028, 2, 28, leap), isNull);
    expect(on(2028, 2, 29, leap), Occasion.birthday);
  });

  test('the full moon is the real one, on one night only', () {
    // 24 December 2026, 01:28 UTC: the night that starts on the 23rd.
    expect(on(2026, 12, 22), isNull);
    expect(on(2026, 12, 23), Occasion.fullMoon);
    expect(on(2026, 12, 24), isNull);
    final nights = [
      for (var i = 0; i < 365; i++)
        if (on(2027, 1, 1 + i, DateTime(1995, 1, 1)) == Occasion.fullMoon) i,
    ];
    expect(nights.length, inInclusiveRange(12, 13));
    for (var i = 1; i < nights.length; i++) {
      expect(nights[i] - nights[i - 1], inInclusiveRange(29, 30));
    }
  });

  test('after midnight it is still the same night', () {
    Occasion? at(int day, int hour) =>
        occasionOf(DateTime(2026, 12, day, hour, 30), born);
    expect(at(23, 0), isNull);
    expect(at(24, 0), Occasion.fullMoon);
    expect(at(24, 3), Occasion.fullMoon);
    expect(at(24, 6), isNull);
  });

  test('the lock screen does not tell whose birthday it is', () {
    expect(Occasion.birthday.reminder, isNot(contains('doğ')));
  });

  test('the reminder knows the day it rings on', () {
    final mornings = morningsFrom(
      DateTime(2027, 6, 5, 7),
      minutes: 510,
      answeredToday: false,
      bornOn: born,
    );
    final day = mornings.singleWhere((m) => m.at.day == 10 && m.at.month == 6);
    expect(day.text, Occasion.birthday.reminder);
    expect(mornings.where((m) => m.text == day.text), hasLength(1));
  });
}
