import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;

import '../chart/natal_chart.dart';
import '../daily/daily_card.dart';
import 'reading_texts.dart';

enum Mover { moon, sun, mercury, venus, mars, jupiter, saturn }

enum Point { sun, moon, mercury, venus, mars, rising }

enum Flow { easy, tense }

typedef Meeting = ({Mover mover, Point point, Flow flow, int angle});

typedef Area = ({String title, String why, String text});

const _bodies = {
  Mover.moon: eph.Body.moon,
  Mover.sun: eph.Body.sun,
  Mover.mercury: eph.Body.mercury,
  Mover.venus: eph.Body.venus,
  Mover.mars: eph.Body.mars,
  Mover.jupiter: eph.Body.jupiter,
  Mover.saturn: eph.Body.saturn,
};

const _slow = {Mover.jupiter, Mover.saturn};

eph.BodyPosition _spot(Mover mover, DateTime utc) =>
    eph.position(_bodies[mover]!, eph.julianDayUt(utc));

double _place(Mover mover, DateTime utc) => _spot(mover, utc).longitude;

class Natal {
  Natal(this.birth) : chart = NatalChart(birth);

  final BirthData birth;
  final NatalChart chart;

  bool get isTimed => birth.minutes != null;

  late final Map<Point, double> points = {
    Point.sun: _place(Mover.sun, birth.utc),
    if (isTimed) Point.moon: _place(Mover.moon, birth.utc),
    Point.mercury: _place(Mover.mercury, birth.utc),
    Point.venus: _place(Mover.venus, birth.utc),
    Point.mars: _place(Mover.mars, birth.utc),
    if (isTimed)
      Point.rising: houseCusps(
        birth.utc,
        birth.city.latitude,
        birth.city.longitude,
      ).first,
  };

  String? signAt(Point point) {
    if (isTimed) return signOf(points[point]!);
    final mover = Mover.values.asNameMap()[point.name];
    if (mover == null) return null;
    final signs = {
      for (final minutes in [0, 24 * 60 - 1])
        signOf(
          _place(
            mover,
            BirthData(date: birth.date, minutes: minutes, city: birth.city).utc,
          ),
        ),
    };
    return signs.length == 1 ? signs.single : null;
  }

  late final String? sun = signAt(Point.sun);
}

class Reading {
  Reading(this.natal, DateTime day)
    : day = DateTime(day.year, day.month, day.day);

  final Natal natal;
  final DateTime day;

  DateTime get _noon => DateTime(day.year, day.month, day.day, 12).toUtc();

  int get _number =>
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  late final Map<Mover, double> now = {
    for (final mover in Mover.values) mover: _place(mover, _noon),
  };

  late final Meeting? meeting = _meeting();

  Meeting? _meeting() {
    Meeting? best;
    var strength = 0.0;
    for (final mover in Mover.values) {
      if (!natal.isTimed && _slow.contains(mover)) continue;
      final halfDay = _spot(mover, _noon).speedLongitude.abs() / 2;
      for (final MapEntry(key: point, value: place) in natal.points.entries) {
        final apart = 180 - ((now[mover]! - place) % 360 - 180).abs();
        for (final angle in const [0, 60, 90, 120, 180]) {
          final near = 1 - (apart - angle).abs() / halfDay;
          if (near <= 0) continue;
          final worth = mover == Mover.moon ? near : 1 + near;
          if (worth <= strength) continue;
          strength = worth;
          best = (
            mover: mover,
            point: point,
            flow: switch (angle) {
              60 || 120 => Flow.easy,
              90 || 180 => Flow.tense,
              _ when mover == Mover.mars || mover == Mover.saturn => Flow.tense,
              _ => Flow.easy,
            },
            angle: angle,
          );
        }
      }
    }
    return best;
  }

  T _turn<T>(List<T> choices) => choices[_number % choices.length];

  late final int _moonHouse = natal.chart.houseOf(now[Mover.moon]!);

  bool get pointsAtBirthday => switch (meeting) {
    final m? => m.mover == Mover.sun && m.point == Point.sun,
    null => false,
  };

  String? get shownSign => pointsAtBirthday ? null : natal.sun;

  ({String title, String text}) get _quiet => quietDays[_moonHouse - 1];

  String get moonSign => signOf(now[Mover.moon]!);

  String get title => switch (meeting) {
    final m? when m.mover == Mover.moon => _turn(
      moonTitles[m.point]![m.flow.index],
    ),
    final m? => _turn(titles[m.mover]![m.flow.index]),
    null => _quiet.title,
  };

  String get why => switch (meeting) {
    final m? =>
      '${moverNames[m.mover]} bugün, doğduğun andaki ${pointNames[m.point]} '
          '${angleWords[m.angle]}.'
          '${natal.isTimed ? '' : ' Doğum saatin olmadığı için gün biraz '
                    'kayabilir.'}',
    null =>
      'Bugün öne çıkan bir açı yok. Söz, ${_house(_moonHouse)} duran Ay\'da.',
  };

  String _house(int house) => natal.isTimed
      ? 'haritanın $house. evinde'
      : 'Güneş burcundan sayınca $house. evde';

  String get text => switch (meeting) {
    final m? when m.mover == Mover.moon => _turn(
      moonMeetings[m.point]![m.flow.index],
    ),
    final m? => meetings[m.mover]![m.point.index][m.flow.index],
    null => _quiet.text,
  };

  String get moon {
    String signIn(int hours) => signOf(
      _place(Mover.moon, DateTime(day.year, day.month, day.day, hours).toUtc()),
    );
    final (from, to) = (signIn(0), signIn(24));
    return '${from == to ? 'Ay bugün $from burcunda.' : 'Ay bugün $from burcundan $to burcuna geçiyor.'} '
        '${moonDays[moonSign]!}';
  }

  List<Area> get areas => [
    for (final (title, mover, texts) in const [
      ('Aşk', Mover.venus, loveTexts),
      ('İş', Mover.mercury, workTexts),
      ('Enerji', Mover.mars, driveTexts),
    ])
      if (natal.chart.houseOf(now[mover]!) case final house)
        (
          title: title,
          why: '${moverNames[mover]}, ${_house(house)}',
          text: texts[house - 1],
        ),
  ];

  String? forEnergy(Energy energy) => switch (natal.sun) {
    final sign? => signTexts[sign]!.energy[energy.index],
    null => null,
  };

  late final DateTime? retroUntil = _retroUntil();

  DateTime? _retroUntil() {
    bool backwards(int days) => eph
        .position(
          eph.Body.mercury,
          eph.julianDayUt(
            DateTime(day.year, day.month, day.day + days + 1).toUtc(),
          ),
        )
        .isRetrograde;
    if (!backwards(0)) return null;
    var days = 1;
    while (backwards(days)) {
      days++;
    }
    return DateTime(day.year, day.month, day.day + days);
  }
}

typedef Trait = ({String title, String? sign, String text});

List<Trait> traitsOf(Natal natal) => [
  for (final (title, point, text)
      in <(String, Point, String Function(SignTexts))>[
        ('Ay\'ın: ne hissedersin', Point.moon, (t) => t.moon),
        ('Yükselenin: nasıl görünürsün', Point.rising, (t) => t.rising),
        ('Merkür\'ün: nasıl düşünürsün', Point.mercury, (t) => t.mercury),
        ('Venüs\'ün: nasıl seversin', Point.venus, (t) => t.venus),
        ('Mars\'ın: nasıl harekete geçersin', Point.mars, (t) => t.mars),
      ])
    if (natal.signAt(point) case final sign?)
      (title: title, sign: sign, text: text(signTexts[sign]!))
    else
      (
        title: title,
        sign: null,
        text: point == Point.rising
            ? 'Yükselenin için doğum saatin gerekiyor.'
            : 'O gün burç değiştirmiş. Hangisinde olduğunu bilmek için doğum '
                  'saatin gerekiyor.',
      ),
];
