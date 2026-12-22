import '../chart/natal_chart.dart';
import 'content.dart';

/// How much energy the body has today. The order is the index into
/// [adviceTexts].
enum Energy {
  low('Yavaş başla'),
  mid('Dengede kal'),
  high('Harekete geç');

  const Energy(this.headline);

  final String headline;
}

/// The core rule of the app: the body decides, the sky explains.
class DailyCard {
  const DailyCard._(this.headline, this.sky, this.advice);

  factory DailyCard.forDay(NatalChart chart, DateTime day, Energy energy) {
    // Local noon, so the card is the same all day.
    final noon = DateTime(day.year, day.month, day.day, 12).toUtc();
    final house = chart.houseOf(moonLongitude(noon));
    final variant = _dayNumber(day) % 2;
    return DailyCard._(
      energy.headline,
      'Ay bugün $house. evinde. ${skyTexts[house - 1][variant]}',
      adviceTexts[house - 1][energy.index][variant],
    );
  }

  final String headline;
  final String sky;
  final String advice;
}

/// One archetype per energy level, alternating by day.
List<Archetype> archetypesFor(DateTime day) => [
  for (final energy in Energy.values)
    archetypes.where((a) => a.energy == energy).elementAt(_dayNumber(day) % 2),
];

int _dayNumber(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
