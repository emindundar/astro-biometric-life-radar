import '../chart/cities.dart';
import '../chart/natal_chart.dart';
import 'two_texts.dart';

/// Someone close to the user, as the user wrote them down.
class Person {
  const Person(this.name, this.born, {this.minutes, this.city});

  final String name;

  /// Calendar date of birth.
  final DateTime born;

  /// Clock time as minutes after midnight, null when unknown.
  final int? minutes;

  /// Where they were born; null means Türkiye, where all clocks agree.
  final City? city;
}

enum Element { fire, earth, air, water }

Element elementOf(String sign) => Element.values[signs.indexOf(sign) % 4];

/// 0 begins things, 1 keeps them going, 2 turns with them.
int rhythmOf(String sign) => signs.indexOf(sign) % 3;

/// The signs of the sun and the moon at a birth. Without a time the whole day
/// counts, so there may be two signs: then it is not known which.
class Signs {
  Signs(BirthData birth) : this._(_moments(birth));

  Signs.of(Person person)
    : this(
        BirthData(
          date: person.born,
          minutes: person.minutes,
          city: person.city ?? cities.firstWhere((c) => c.name == 'Ankara'),
        ),
      );

  Signs._(List<DateTime> moments)
    : suns = {for (final t in moments) signOf(sunLongitude(t))},
      moons = {for (final t in moments) signOf(moonLongitude(t))};

  final Set<String> suns, moons;

  String? get sun => suns.length == 1 ? suns.single : null;
  String? get moon => moons.length == 1 ? moons.single : null;

  /// The first and the last minute it can have been.
  static List<DateTime> _moments(BirthData birth) => [
    for (final minutes
        in birth.minutes == null ? [0, 24 * 60 - 1] : [birth.minutes!])
      BirthData(date: birth.date, minutes: minutes, city: birth.city).utc,
  ];
}

/// One side of two people: alike or different, never good or bad.
/// [signs] are the user's and the other's.
typedef Trait = ({
  String about,
  String body,
  (String, String) signs,
  bool alike,
  String text,
});

/// What two charts have in common and what they do not, and the days they have
/// both been in the world.
class Two {
  Two(this.chartBirth, this.person)
    : mine = Signs(chartBirth),
      theirs = Signs.of(person);

  final BirthData chartBirth;
  final Person person;
  final Signs mine, theirs;

  /// Null while one of the suns is not known.
  ({String name, String line})? get title => switch ((mine.sun, theirs.sun)) {
    (final a?, final b?) => pairTitles[_pair(elementOf(a), elementOf(b))],
    _ => null,
  };

  List<Trait> get traits => [
    if ((mine.sun, theirs.sun) case (final a?, final b?))
      (
        about: 'Bir işe girişince',
        body: 'Güneş',
        signs: (a, b),
        alike: rhythmOf(a) == rhythmOf(b),
        text: rhythmTexts[_place(rhythmOf(a), rhythmOf(b), 3)],
      ),
    if ((mine.moon, theirs.moon) case (final a?, final b?))
      (
        about: 'Yorulunca',
        body: 'Ay',
        signs: (a, b),
        alike: elementOf(a) == elementOf(b),
        text: moonTexts[_pair(elementOf(a), elementOf(b))],
      ),
  ];

  DateTime get _later =>
      chartBirth.date.isAfter(person.born) ? chartBirth.date : person.born;

  /// Whole days since both were born; the birthday of the younger is day 1.
  int daysTogether(DateTime today) => daysBetween(_later, today) + 1;

  bool isRound(DateTime today) => daysTogether(today) % 1000 == 0;

  /// The next round day, and its date. Today counts when it is one.
  ({int day, DateTime date}) nextRound(DateTime today) {
    final day = (daysTogether(today) / 1000).ceil() * 1000;
    return (
      day: day,
      date: DateTime(_later.year, _later.month, _later.day + day - 1),
    );
  }

  /// Something small to do for the other today. The moon picks the topic from
  /// their houses, counted from their sun sign. Null when that is not known.
  ({int house, String text})? gesture(DateTime today) {
    final sun = theirs.sun;
    if (sun == null) return null;
    final moon = moonLongitude(
      DateTime(today.year, today.month, today.day, 12),
    );
    final house = (moon ~/ 30 - signs.indexOf(sun)) % 12 + 1;
    final texts = gestures[house - 1];
    // The extra step keeps three people, who take turns, from always meeting
    // the same variant.
    final n = daysBetween(DateTime(2026), today);
    return (house: house, text: texts[(n + n ~/ 3) % texts.length]);
  }
}

/// Whole days, whatever the clocks did meanwhile.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

int _pair(Element a, Element b) => _place(a.index, b.index, 4);

/// Where a pair stands in a list of all pairs of [count], whoever comes first:
/// 00 01 02 .. 11 12 ..
int _place(int a, int b, int count) {
  final (low, high) = a < b ? (a, b) : (b, a);
  return low * count - low * (low - 1) ~/ 2 + high - low;
}
