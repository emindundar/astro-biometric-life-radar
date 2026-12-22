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
  const DailyCard._(
    this.house,
    this.headline,
    this.topic,
    this.sky,
    this.advice,
  );

  factory DailyCard.forDay(NatalChart chart, DateTime day, Energy energy) {
    // Local noon, so the card is the same all day.
    final noon = DateTime(day.year, day.month, day.day, 12).toUtc();
    final house = chart.houseOf(moonLongitude(noon));
    // The moon is back in a house after 27 or 28 days. Counting days through six
    // advices then lands on the other half: most return after two months.
    final number = _dayNumber(day);
    final skies = skyTexts[house - 1];
    final advices = adviceTexts[house - 1][energy.index];
    return DailyCard._(
      house,
      energy.headline,
      topics[house - 1],
      'Ay bugün haritanın $house. evinde. ${skies[number % skies.length]}',
      advices[number % advices.length],
    );
  }

  /// Where the moon is in the user's chart, 1 to 12.
  final int house;
  final String headline;
  final String topic;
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
