import 'dart:math';

import '../../core/app_state.dart';
import '../daily/daily_card.dart';
import '../moon/moon_days.dart';
import '../two/two.dart';

class MoonAndYou {
  MoonAndYou(Map<String, DayEntry> entries) {
    for (final MapEntry(:key, :value) in entries.entries) {
      final day = DateTime.parse(key);
      final noon = DateTime(day.year, day.month, day.day, 12);
      final counts = days[elementOf(moonSignAt(noon))]!;
      counts[value.energy] = counts[value.energy]! + 1;
    }
  }

  static const fewest = 5;
  static const _surprise = 2.6;

  final Map<Element, Map<Energy, int>> days = {
    for (final element in Element.values)
      element: {for (final energy in Energy.values) energy: 0},
  };

  int total(Element element) => days[element]!.values.reduce((a, b) => a + b);

  bool get hasEnough => Element.values.every((e) => total(e) >= fewest);

  Element? get liveliest {
    if (!hasEnough) return null;
    final all = Element.values.map(total).reduce((a, b) => a + b);
    int lively(Element element) => days[element]![Energy.high]!;
    final high = Element.values.map(lively).reduce((a, b) => a + b);
    if (high == 0 || high == all) return null;
    double surprise(Element element) {
      final here = total(element), rest = all - here;
      final gap = lively(element) / here - (high - lively(element)) / rest;
      final share = high / all;
      return gap / sqrt(share * (1 - share) * (1 / here + 1 / rest));
    }

    final top = Element.values.reduce(
      (a, b) => surprise(a) >= surprise(b) ? a : b,
    );
    return surprise(top) > _surprise ? top : null;
  }
}
