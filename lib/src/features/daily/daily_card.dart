import '../chart/natal_chart.dart';
import 'content.dart';

enum Energy {
  low('Yavaş başla'),
  mid('Dengede kal'),
  high('Harekete geç');

  const Energy(this.headline);

  final String headline;
}

class DailyCard {
  const DailyCard._(
    this.house,
    this.headline,
    this.topic,
    this.sky,
    this.advice,
  );

  factory DailyCard.forDay(NatalChart chart, DateTime day, Energy energy) {
    final noon = DateTime(day.year, day.month, day.day, 12).toUtc();
    final house = chart.houseOf(moonLongitude(noon));
    final number = _dayNumber(day);
    final skies = skyTexts[house - 1];
    final advices = adviceTexts[house - 1][energy.index];
    return DailyCard._(
      house,
      energy.headline,
      topics[house - 1],
      'Ay bugün ${chart.houseName(house)}. ${skies[number % skies.length]}',
      advices[number % advices.length],
    );
  }

  final int house;
  final String headline;
  final String topic;
  final String sky;
  final String advice;
}

List<Archetype> archetypesFor(DateTime day) => [
  for (final energy in Energy.values)
    archetypes.where((a) => a.energy == energy).elementAt(_dayNumber(day) % 2),
];

int _dayNumber(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
