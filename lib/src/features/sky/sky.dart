import '../../core/app_state.dart';
import '../daily/daily_card.dart';
import 'figures.dart';

typedef SkyStar = ({DateTime day, Energy energy});

/// One picture and the stars it has so far.
class SkyPage {
  const SkyPage(this.figure, this.stars);

  final SkyFigure figure;
  final List<SkyStar> stars;

  int get missing => starsPerFigure - stars.length;
  bool get isComplete => missing == 0;
}

/// Every answered day is one star. Days without an answer leave no gap, so
/// nothing is ever lost. The last page is the one that grows.
List<SkyPage> skyOf(Map<String, DayEntry> days) {
  final stars = [
    for (final key in days.keys.toList()..sort())
      if (days[key]!.matched != null)
        (day: DateTime.parse(key), energy: days[key]!.energy),
  ];
  return [
    for (var i = 0; i == 0 || i < stars.length; i += starsPerFigure)
      SkyPage(
        figures[i ~/ starsPerFigure % figures.length],
        stars.skip(i).take(starsPerFigure).toList(),
      ),
  ];
}
