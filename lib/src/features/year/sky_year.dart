import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;

import '../chart/natal_chart.dart';
import '../moon/moon_days.dart';
import '../stars/reading.dart';
import '../time/touch.dart';

typedef Stay = ({int house, DateTime from, DateTime to});

typedef Retro = ({
  Planet planet,
  DateTime from,
  DateTime to,
  int house,
  bool isOneHouse,
});

typedef YearTouch = ({Touch touch, List<DateTime> days});

typedef Rare = ({YearTouch found, DateTime? before});

int yearShownOn(DateTime now) => now.month == 12 ? now.year + 1 : now.year;

const _milestones = [
  Touch(Planet.saturn, Planet.saturn, 0),
  Touch(Planet.uranus, Planet.uranus, 180),
  Touch(Planet.jupiter, Planet.jupiter, 0),
];

bool isMilestone(Touch touch) => _milestones.contains(touch);

const _weight = {0: 5, 180: 4, 90: 3, 120: 2, 60: 1};

int _houseAt(Natal natal, Planet planet, DateTime at) =>
    natal.chart.houseOf(LifeSky.placeOf(planet, at));

List<Stay> staysBetween(
  Natal natal,
  Planet planet,
  DateTime first,
  DateTime last,
) {
  final stays = <Stay>[];
  for (
    var day = first;
    day.isBefore(last);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    final house = _houseAt(natal, planet, day);
    final next = DateTime(day.year, day.month, day.day + 1);
    if (stays.lastOrNull case final open? when open.house == house) {
      stays.last = (house: house, from: open.from, to: next);
    } else {
      final entered = stays.isEmpty
          ? day
          : DateTime(day.year, day.month, day.day - 1);
      if (stays.lastOrNull case final open?) {
        stays.last = (house: open.house, from: open.from, to: entered);
      }
      stays.add((house: house, from: entered, to: next));
    }
  }
  return stays;
}

List<Retro> retrosBetween(
  Natal natal,
  Planet planet,
  DateTime first,
  DateTime last,
) {
  bool isBack(DateTime day) =>
      eph.position(planet.body!, eph.julianDayUt(day.toUtc())).isRetrograde;
  final found = <Retro>[];
  for (
    var day = first;
    day.isBefore(last);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (!isBack(DateTime(day.year, day.month, day.day + 1))) continue;
    var from = day;
    while (isBack(from)) {
      from = DateTime(from.year, from.month, from.day - 1);
    }
    var to = DateTime(day.year, day.month, day.day + 1);
    while (isBack(DateTime(to.year, to.month, to.day + 1))) {
      to = DateTime(to.year, to.month, to.day + 1);
    }
    found.add((
      planet: planet,
      from: from,
      to: to,
      house: _houseAt(natal, planet, from),
      isOneHouse: _houseAt(natal, planet, from) == _houseAt(natal, planet, to),
    ));
    day = to;
  }
  return found;
}

class SkyYear {
  SkyYear(this.birth, this.year) : natal = Natal(birth), _sky = LifeSky(birth);

  final BirthData birth;
  final int year;
  final Natal natal;
  final LifeSky _sky;

  bool get isTimed => birth.minutes != null;

  DateTime get _first => DateTime(year);
  DateTime get _last => DateTime(year + 1);

  List<Stay> staysOf(Planet planet) =>
      staysBetween(natal, planet, _first, _last);

  static int mainHouse(List<Stay> stays) {
    final days = <int, int>{};
    for (final (:house, :from, :to) in stays) {
      days[house] = (days[house] ?? 0) + to.difference(from).inDays;
    }
    return days.keys.reduce((a, b) => days[a]! >= days[b]! ? a : b);
  }

  late final List<Stay> jupiter = staysOf(Planet.jupiter);
  late final List<Stay> saturn = staysOf(Planet.saturn);

  late final List<Turn> eclipses = [
    for (final turn in turnsBetween(_first, _last))
      if (turn.eclipse != null) turn,
  ];

  int houseOfTurn(Turn turn) => _houseAt(natal, Planet.moon, turn.at);

  late final List<Retro> retros = [
    for (final planet in const [Planet.mercury, Planet.venus, Planet.mars])
      ...retrosBetween(natal, planet, _first, _last),
  ]..sort((a, b) => a.from.compareTo(b.from));

  late final List<YearTouch> touches = _touches();

  List<YearTouch> _touches() {
    final found = <Touch, List<DateTime>>{};
    for (final mover in _sky.movers) {
      if (!mover.isSlow) continue;
      final step = LifeSky.stepOf(mover);
      for (var at = _first; at.isBefore(_last); at = at.add(step)) {
        final end = at.add(step).isAfter(_last) ? _last : at.add(step);
        if (_sky.crossedOnTheWay(mover, at, end) == null) continue;
        for (final point in _sky.points.keys) {
          for (final angle in angles) {
            final touch = Touch(mover, point, angle);
            if (!_sky.crosses(touch, at, end)) continue;
            final days = _sky.datesOf(touch, at, end);
            if (days.isNotEmpty) (found[touch] ??= []).addAll(days);
          }
        }
      }
    }
    return [
      for (final MapEntry(key: touch, value: days) in found.entries)
        (touch: touch, days: days.toSet().toList()..sort()),
    ]..sort((a, b) => a.days.first.compareTo(b.days.first));
  }

  late final Rare? rare = _rare();

  Rare? _rare() {
    int worth(YearTouch found) =>
        (found.touch.point.isSlow ? 0 : 10) +
        _weight[found.touch.angle]! +
        found.touch.mover.index;
    final milestone = _milestones
        .expand((mark) => touches.where((found) => found.touch == mark))
        .take(1);
    final best = [...touches]..sort((a, b) => worth(b).compareTo(worth(a)));
    Rare? rarest;
    for (final found in milestone.isEmpty ? best.take(5) : milestone) {
      final before = _sky.datesOf(found.touch, _sky.span.$1, _first);
      if (found.touch.isReturn) {
        before.removeWhere((day) => day.difference(_sky.span.$1).inDays < 2);
      }
      final last = before.lastOrNull;
      if (rarest == null ||
          (last?.millisecondsSinceEpoch ?? -1 << 60) <
              (rarest.before?.millisecondsSinceEpoch ?? -1 << 60)) {
        rarest = (found: found, before: last);
      }
    }
    return rarest;
  }

  late final DateTime? sunBack = _sunBack();

  DateTime? _sunBack() {
    if (!isTimed) return null;
    final born = sunLongitude(birth.utc);
    double miss(DateTime at) =>
        (sunLongitude(at.toUtc()) - born + 180) % 360 - 180;
    var low = _first;
    while (low.isBefore(_last)) {
      final next = DateTime(low.year, low.month, low.day + 1);
      if (LifeSky.crossed(miss(low), miss(next))) break;
      low = next;
    }
    if (!low.isBefore(_last)) return null;
    var high = DateTime(low.year, low.month, low.day + 1);
    while (high.difference(low).inSeconds > 1) {
      final middle = low.add(high.difference(low) ~/ 2);
      miss(middle) > 0 ? high = middle : low = middle;
    }
    return high;
  }

  SkyYear ready() {
    jupiter;
    saturn;
    eclipses;
    retros;
    touches;
    rare;
    sunBack;
    return this;
  }
}
