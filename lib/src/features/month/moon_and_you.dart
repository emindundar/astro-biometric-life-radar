import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  static const _surprise = 3.5;
  static const _lead = 1.6;

  final Map<Element, Map<Energy, int>> days = {
    for (final element in Element.values)
      element: {for (final energy in Energy.values) energy: 0},
  };

  int total(Element element) => days[element]!.values.reduce((a, b) => a + b);

  bool get hasEnough => Element.values.every((e) => total(e) >= fewest);

  int _lively(Element element) => days[element]![Energy.high]!;

  Element? get liveliest {
    if (!hasEnough) return null;
    double share(Element e) => _lively(e) / total(e);
    final [top, next, ...] = [...Element.values]
      ..sort((a, b) => share(b).compareTo(share(a)));
    final all = Element.values.map(total).reduce((a, b) => a + b);
    final high = Element.values.map(_lively).reduce((a, b) => a + b);
    if (min(high, all - high) < fewest) return null;
    final here = (_lively(top), total(top));
    final stands =
        _gap(here, (high - here.$1, all - here.$2)) > _surprise &&
        _gap(here, (_lively(next), total(next))) > _lead;
    return stands ? top : null;
  }

  static double _gap((int, int) a, (int, int) b) {
    final share = (a.$1 + b.$1) / (a.$2 + b.$2);
    final spread = sqrt(share * (1 - share) * (1 / a.$2 + 1 / b.$2));
    return spread == 0 ? 0 : (a.$1 / a.$2 - b.$1 / b.$2) / spread;
  }
}

final moonAndYouProvider = Provider<MoonAndYou>(
  (ref) => MoonAndYou(ref.watch(appStateProvider.select((s) => s.days))),
);
