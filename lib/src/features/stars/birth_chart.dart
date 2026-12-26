import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;

import '../chart/natal_chart.dart';
import '../time/touch.dart';
import '../two/two.dart';

typedef Seat = ({double at, String sign, int? house, bool isBack});

typedef Link = ({Planet a, Planet b, int angle, double miss});

double linkReach(Planet a, Planet b, int angle) => angle == 60
    ? 4
    : {a, b}.any((p) => p == Planet.sun || p == Planet.moon)
    ? 8
    : 6;

class BirthChart {
  BirthChart(this.birth);

  final BirthData birth;

  bool get isTimed => birth.minutes != null;

  late final List<DateTime> _moments = [
    for (final minutes in isTimed ? [birth.minutes!] : [0, 24 * 60 - 1])
      BirthData(date: birth.date, minutes: minutes, city: birth.city).utc,
  ];

  late final Map<Planet, List<({double at, bool isBack})>> _seen = {
    for (final planet in Planet.values)
      if (planet.body case final body?)
        planet: [
          for (final moment in _moments)
            if (eph.position(body, eph.julianDayUt(moment)) case final spot)
              (at: spot.longitude, isBack: spot.isRetrograde),
        ]
      else if (isTimed)
        planet: [(at: cusps!.first, isBack: false)],
  };

  late final Map<Planet, Seat> seats = {
    for (final MapEntry(key: planet, value: seen) in _seen.entries)
      if ({for (final spot in seen) signOf(spot.at)}.length == 1)
        planet: (
          at:
              seen.first.at +
              ((seen.last.at - seen.first.at + 540) % 360 - 180) / 2,
          sign: signOf(seen.first.at),
          house: isTimed && planet != Planet.rising
              ? NatalChart(birth).houseOf(seen.first.at)
              : null,
          isBack: seen.every((spot) => spot.isBack),
        ),
  };

  late final List<Link> links = [
    for (final a in seats.keys)
      for (final b in seats.keys)
        if (a.index < b.index)
          for (final angle in angles)
            if (_misses(a, b, angle) case final misses
                when misses.every((m) => m <= linkReach(a, b, angle)))
              (a: a, b: b, angle: angle, miss: misses.first),
  ]..sort((x, y) => x.miss.compareTo(y.miss));

  List<double> _misses(Planet a, Planet b, int angle) => [
    for (final (i, spot) in _seen[a]!.indexed)
      _miss(spot.at, _seen[b]![i].at, angle),
  ];

  List<double> missesWith(BirthChart other, Planet a, Planet b, int angle) => [
    for (final spot in _seen[a]!)
      for (final theirs in other._seen[b]!) _miss(spot.at, theirs.at, angle),
  ];

  static double _miss(double a, double b, int angle) =>
      (180 - ((a - b) % 360 - 180).abs() - angle).abs();

  List<Link> linksOf(Planet planet) => [
    for (final link in links)
      if (link.a == planet || link.b == planet) link,
  ];

  late final List<double>? cusps = isTimed
      ? houseCusps(birth.utc, birth.city.latitude, birth.city.longitude)
      : null;

  late final Map<Element, List<Planet>> elements = {
    for (final element in Element.values)
      element: [
        for (final MapEntry(key: planet, value: seat) in seats.entries)
          if (elementOf(seat.sign) == element) planet,
      ],
  };

  Element? get strongest {
    if (!isTimed) return null;
    final most = elements.values
        .map((e) => e.length)
        .reduce((a, b) => a > b ? a : b);
    final tops = elements.keys.where((e) => elements[e]!.length == most);
    return tops.length == 1 ? tops.single : null;
  }
}
