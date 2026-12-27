import 'dart:math';

import '../moon/moon_days.dart';
import '../moon/moon_texts.dart' show eclipseNames;
import '../stars/reading.dart';
import '../stars/reading_texts.dart';
import '../stars/week.dart';
import '../time/touch.dart';
import '../time/touch_texts.dart';
import '../year/sky_year.dart';

const monthLength = 30;

const _loudest = 5;

const _rank = [
  Planet.pluto,
  Planet.neptune,
  Planet.uranus,
  Planet.saturn,
  Planet.jupiter,
  Planet.mars,
  Planet.sun,
];

typedef Mark = ({DateTime day, Touch? touch, Turn? turn, Retro? retro});

typedef Topic = ({String title, Planet planet, String text, List<Stay> stays});

class MonthAhead {
  MonthAhead(this.natal, DateTime today)
    : days = [
        for (var ahead = 1; ahead <= monthLength; ahead++)
          DayAhead(natal, DateTime(today.year, today.month, today.day + ahead)),
      ],
      _sky = LifeSky(natal.birth);

  final Natal natal;
  final List<DayAhead> days;
  final LifeSky _sky;

  DateTime get first => days.first.reading.day;
  DateTime get last => DateTime(first.year, first.month, first.day + 30);

  List<Stay> _stays(Planet planet) => staysBetween(natal, planet, first, last);

  late final List<Stay> sun = _stays(Planet.sun);
  late final int theme = SkyYear.mainHouse(sun);

  late final List<Topic> topics = [
    for (final (title, planet, texts) in const [
      ('Aşk', Planet.venus, loveTexts),
      ('İş', Planet.mercury, workTexts),
      ('Enerji', Planet.mars, driveTexts),
    ])
      if (_stays(planet) case final stays)
        (
          title: title,
          planet: planet,
          text: texts[SkyYear.mainHouse(stays) - 1],
          stays: stays,
        ),
  ];

  late final List<Mark> marks = [
    ..._touches,
    for (final day in days)
      if (day.moon.turn case final turn?
          when turn.phase == Phase.fresh || turn.phase == Phase.full)
        (day: day.reading.day, touch: null, turn: turn, retro: null),
    for (final planet in const [Planet.mercury, Planet.venus, Planet.mars])
      for (final retro in retrosBetween(natal, planet, first, last))
        for (final day in [retro.from, retro.to])
          if (!day.isBefore(first) && day.isBefore(last))
            (day: day, touch: null, turn: null, retro: retro),
  ]..sort((a, b) => a.day.compareTo(b.day));

  Mark? get _starred {
    final week = Week.of(days.take(7).toList());
    if (week.standout case final at?) {
      final reading = week.days[at].reading;
      final (day, meeting) = (reading.day, reading.meeting!);
      final names = Planet.values.asNameMap();
      return (
        day: day,
        touch: Touch(
          names[meeting.mover.name]!,
          names[meeting.point.name]!,
          meeting.angle,
        ),
        turn: null,
        retro: null,
      );
    }
    return null;
  }

  Iterable<Mark> get _touches {
    final starred = _starred;
    final found = [
      for (final mover in _rank)
        if (_sky.movers.contains(mover))
          for (final point in _sky.points.keys)
            if (!point.isSlow || point == mover)
              for (final angle in angles)
                if (Touch(mover, point, angle) case final touch
                    when !point.isSlow || touch.isReturn || isMilestone(touch))
                  for (final day in _sky.datesOf(touch, first, last))
                    if (day.isBefore(last) && touch != starred?.touch)
                      (day: day, touch: touch, turn: null, retro: null),
    ];
    final kept = [...found.where((mark) => mark.touch.isReturn), ?starred];
    return [
      ...kept,
      ...found
          .where((mark) => !mark.touch.isReturn)
          .take(max(0, _loudest - kept.length)),
    ];
  }

  List<Mark> marksOn(DateTime day) => [
    for (final mark in marks)
      if (mark.day == day) mark,
  ];
}

String markTitle(Mark mark) => switch (mark) {
  (touch: final touch?, day: _, turn: _, retro: _) => touchTitle(touch),
  (turn: final turn?, day: _, touch: _, retro: _) => [
    turn.phase.title,
    ?eclipseNames[turn.eclipse],
  ].join(', '),
  (retro: final retro?, :final day, touch: _, turn: _) =>
    '${planetNames[retro.planet]} retrosu '
        '${day == retro.from ? 'başlıyor' : 'bitiyor'}',
  _ => throw StateError('empty mark'),
};
