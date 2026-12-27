import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../../ui/toy.dart';
import '../ahead/month_ahead_screen.dart';
import '../moon/moon_days.dart';
import '../moon/moon_screen.dart' show turnWords;
import '../moon/moon_texts.dart';
import '../sky/sky_events.dart' show clockOf;
import 'birth_chart_texts.dart';
import 'reading.dart';
import 'reading_texts.dart';
import 'terms.dart';
import 'week_texts.dart';

const _rarest = [
  Mover.saturn,
  Mover.jupiter,
  Mover.mars,
  Mover.sun,
  Mover.venus,
  Mover.mercury,
];

class DayAhead {
  DayAhead(Natal natal, DateTime day)
    : reading = Reading(natal, day),
      moon = MoonDay(day);

  final Reading reading;
  final MoonDay moon;

  late final int moonHouse = reading.natal.chart.houseOf(moonAt(moon.moment));

  String get plan {
    final number = DateTime.utc(
      reading.day.year,
      reading.day.month,
      reading.day.day,
    ).difference(DateTime.utc(2000)).inDays;
    final own = switch (reading.meeting) {
      final m? => dayPlans[m.mover]?[m.flow.index],
      null => null,
    };
    final plans = own ?? housePlans[moonHouse - 1];
    return plans[(number + number ~/ 27) % plans.length];
  }

  bool get _isMoons => (reading.meeting?.mover ?? Mover.moon) == Mover.moon;

  String get art =>
      _isMoons ? signArt[moon.shownSign]! : reading.meeting!.mover.name;

  String get name => [
    _isMoons
        ? 'Ay ${moon.shownSign} burcunda'
        : moverNames[reading.meeting!.mover]!,
    if (moon.turn case final turn?)
      turn.phase.title
    else if (moon.fullTonight != null)
      'Akşam dolunay',
  ].join(', ');
}

class Week {
  Week.of(this.days);

  Week(Natal natal, DateTime today)
    : days = [
        for (var ahead = 1; ahead <= 7; ahead++)
          DayAhead(natal, DateTime(today.year, today.month, today.day + ahead)),
      ];

  final List<DayAhead> days;

  late final int? standout = _standout();

  int? _standout() {
    for (final mover in _rarest) {
      final found = days.indexWhere((d) => d.reading.meeting?.mover == mover);
      if (found >= 0) return found;
    }
    return null;
  }
}

String touchWords(Reading reading) => switch (reading.meeting) {
  final m? =>
    '${moverNames[m.mover]}, doğduğun andaki ${pointNames[m.point]} '
        '${eveWords[m.angle]}.',
  null => 'Öne çıkan bir açı yok, söz Ay\'da.',
};

class WeekPanel extends StatefulWidget {
  const WeekPanel(this.natal, {super.key, required this.today});

  final Natal natal;
  final DateTime today;

  @override
  State<WeekPanel> createState() => _WeekPanelState();
}

class _WeekPanelState extends State<WeekPanel> {
  late final _week = Week(widget.natal, widget.today);
  late int _open = _week.standout ?? 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final ahead = _week.days[_open];
    final natal = widget.natal;
    final column = max(44, 12 + MediaQuery.textScalerOf(context).scale(32));
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: child,
    );
    return Panel(
      sides: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          inset(
            Ask(
              'Önündeki yedi gün',
              Term.touch.told(
                yours:
                    'Her günün üstünde, o gün haritana en belirgin dokunan '
                    'gezegen durur; o Ay ise Ay\'ın o günkü burcu. Yıldızlı gün, haftanın en seyrek '
                    'dokunuşudur; iyi ya da kötü demek değildir.',
              ),
              isCentered: true,
            ),
          ),
          LayoutBuilder(
            builder: (_, room) => Wrap(
              alignment: WrapAlignment.center,
              runSpacing: 8,
              children: [
                for (final (i, day) in _week.days.indexed)
                  SizedBox(
                    width: room.maxWidth / (room.maxWidth / 7 < column ? 4 : 7),
                    child: _DayToy(
                      day,
                      label: words.formatFullDate(day.reading.day),
                      open: i == _open,
                      stands: i == _week.standout,
                      onOpen: () {
                        HapticFeedback.selectionClick();
                        setState(() => _open = i);
                      },
                    ),
                  ),
              ],
            ),
          ),
          inset(DayWords(ahead)),
          inset(
            Text(
              '${natal.isTimed ? '' : 'Doğum saatin olmadığı için günler biraz kayabilir. '}'
              'Her günün sözünü o sabah söylerim.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ),
          TextButton(
            onPressed: () => openMonthAhead(context, natal, widget.today),
            child: const Text('Önündeki otuz günü aç'),
          ),
        ],
      ),
    );
  }
}

class DayWords extends StatelessWidget {
  const DayWords(this.ahead, {super.key, this.isMarked = false});

  final DayAhead ahead;
  final bool isMarked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final (reading, moon, turn) = (ahead.reading, ahead.moon, ahead.moon.turn);
    final natal = reading.natal;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            words.formatFullDate(reading.day),
            textAlign: TextAlign.center,
            style: text.titleLarge,
            textScaler: headingScaler(context),
          ),
          Text(
            ahead.plan,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          if (turn != null)
            Text(
              '${turn.phase.title}, saat ${clockOf(turn.at)}. '
              '${turnWords(natal, turn)}',
              textAlign: TextAlign.center,
            ),
          if (turn?.eclipse case final eclipse?)
            Text(eclipseWords[eclipse]!, textAlign: TextAlign.center),
          if (moon.fullTonight != null)
            const Text(
              'O akşam gökyüzünde dolunay var.',
              textAlign: TextAlign.center,
            ),
          Text(
            '${isMarked && reading.meeting == null ? '' : '${touchWords(reading)} '}'
            'Ay ${turn == null ? 'öğlen' : 'o saatte'} '
            '${moon.shownSign} burcunda, '
            '${natal.houseName(ahead.moonHouse)}: '
            '${houseTopics[ahead.moonHouse - 1]}.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

const weekdayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

class _DayToy extends StatelessWidget {
  const _DayToy(
    this.day, {
    required this.label,
    required this.open,
    required this.stands,
    required this.onOpen,
  });

  final DayAhead day;
  final String label;
  final bool open;
  final bool stands;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: open,
      label: '$label, ${day.name}${stands ? ', öne çıkan gün' : ''}',
      excludeSemantics: true,
      onTap: onOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Column(
          spacing: 4,
          children: [
            SizedBox(
              height: 16,
              child: stands ? const Art('tab_star', size: 16) : null,
            ),
            AnimatedScale(
              scale: open ? 1 : 0.76,
              duration: Duration(milliseconds: still ? 0 : 420),
              curve: Curves.easeOutBack,
              child: Art('tab_${day.art}', size: 40),
            ),
            AnimatedContainer(
              duration: Duration(milliseconds: still ? 0 : 200),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: ShapeDecoration(
                color: open ? mood.text : mood.text.withValues(alpha: 0),
                shape: const StadiumBorder(),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  weekdayNames[day.reading.day.weekday - 1],
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: open ? mood.panel : mood.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
