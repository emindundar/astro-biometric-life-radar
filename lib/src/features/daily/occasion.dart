import '../chart/natal_chart.dart';

/// A day that is not like the others. Found on the phone, from the calendar and
/// the real sky.
enum Occasion {
  birthday(
    pose: 'party',
    title: 'İyi ki doğdun!',
    words: 'Boncuğu kaydır, doğum günü kartın gelsin.',
    // The lock screen is seen by others, so it does not tell why.
    reminder: 'Pilo bugün şapkasını taktı. Kartın hazır.',
  ),
  newYear(
    pose: 'party',
    title: 'Mutlu yıllar!',
    words: 'Boncuğu kaydır, yılın ilk kartı gelsin.',
    reminder: 'Mutlu yıllar! Yılın ilk kartı hazır.',
  ),
  fullMoon(
    pose: 'gaze',
    title: 'Bu gece dolunay',
    words: 'Boncuğu kaydır, gece göğe de bak.',
    reminder: 'Bu gece dolunay. Günün kartı da hazır.',
  );

  const Occasion({
    required this.pose,
    required this.title,
    required this.words,
    required this.reminder,
  });

  final String pose;
  final String title;
  final String words;
  final String reminder;

  bool get isParty => pose == 'party';
}

Occasion? occasionOf(DateTime day, DateTime bornOn) {
  final leapDay = bornOn.month == 2 && bornOn.day == 29;
  final hasLeapDay = DateTime(day.year, 2, 29).month == 2;
  final birthday = leapDay && !hasLeapDay ? 28 : bornOn.day;
  if (day.month == bornOn.month && day.day == birthday) {
    return Occasion.birthday;
  }
  if (day.month == 1 && day.day == 1) return Occasion.newYear;
  // From noon to noon, so that it names the night and not the date; before
  // dawn it is still the night of yesterday.
  final evening = day.hour < 5 ? day.day - 1 : day.day;
  final noon = DateTime(day.year, day.month, evening, 12);
  final next = DateTime(day.year, day.month, evening + 1, 12);
  return _pastFull(noon) > 180 && _pastFull(next) < 180
      ? Occasion.fullMoon
      : null;
}

/// How far the moon is past the point opposite the sun, 0 to 360.
double _pastFull(DateTime at) {
  final utc = at.toUtc();
  return (moonLongitude(utc) - sunLongitude(utc) - 180) % 360;
}
