import 'package:astro/src/core/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Morning> plan(DateTime now, {bool answered = false}) => morningsFrom(
    now,
    minutes: 510,
    answeredToday: answered,
    bornOn: DateTime(1995, 6, 10),
  );

  test('today counts only before the hour and without an answer', () {
    expect(plan(DateTime(2026, 12, 22, 7)).first.at.day, 22);
    expect(plan(DateTime(2026, 12, 22, 7), answered: true).first.at.day, 23);
    expect(plan(DateTime(2026, 12, 22, 8, 30)).first.at.day, 23);
  });

  test('two weeks, one a day, over the end of the year, never twice alike', () {
    final all = plan(DateTime(2026, 12, 25, 20));
    expect(all, hasLength(14));
    expect(all.last.at, DateTime(2027, 1, 8, 8, 30));
    for (var i = 1; i < all.length; i++) {
      expect(all[i].at.difference(all[i - 1].at), const Duration(days: 1));
      expect(all[i].text, isNot(all[i - 1].text));
    }
  });
}
