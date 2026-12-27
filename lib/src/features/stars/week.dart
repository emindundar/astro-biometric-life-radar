import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../../ui/toy.dart';
import '../moon/moon_days.dart';
import '../moon/moon_screen.dart' show turnWords;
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

typedef DayAhead = ({Reading reading, String plan, Turn? turn});

class Week {
  Week(Natal natal, DateTime today) {
    DateTime on(int ahead) =>
        DateTime(today.year, today.month, today.day + ahead);
    final turns = turnsBetween(on(1), on(8));
    final said = <String>{};
    for (var ahead = 1; ahead <= 7; ahead++) {
      final reading = Reading(natal, on(ahead));
      final own = switch (reading.meeting) {
        final m? => dayPlans[m.mover]?[m.flow.index],
        null => null,
      };
      final plans = [?own, housePlans[reading.moonHouse - 1], ...housePlans];
      final plan = plans.firstWhere(said.add);
      days.add((
        reading: reading,
        plan: plan,
        turn: turns
            .where((turn) => DateUtils.isSameDay(turn.at, reading.day))
            .firstOrNull,
      ));
    }
  }

  final days = <DayAhead>[];

  late final int? standout = _standout();

  int? _standout() {
    for (final mover in _rarest) {
      final found = days.indexWhere((d) => d.reading.meeting?.mover == mover);
      if (found >= 0) return found;
    }
    return null;
  }
}

bool _isMoonDay(Reading reading) =>
    (reading.meeting?.mover ?? Mover.moon) == Mover.moon;

String dayArt(Reading reading) => _isMoonDay(reading)
    ? signArt[reading.moonSign]!
    : reading.meeting!.mover.name;

String dayName(Reading reading) => _isMoonDay(reading)
    ? 'Ay ${reading.moonSign} burcunda'
    : moverNames[reading.meeting!.mover]!;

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
    final (:reading, :plan, :turn) = _week.days[_open];
    final natal = widget.natal;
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
                    width: room.maxWidth / (room.maxWidth < 7 * 44 ? 4 : 7),
                    child: _DayToy(
                      day.reading,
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
          inset(
            Semantics(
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
                    plan,
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  if (turn != null)
                    Text(
                      '${turn.phase.title}. ${turnWords(natal, turn)}',
                      textAlign: TextAlign.center,
                    ),
                  Text(
                    '${touchWords(reading)} '
                    'Ay ${reading.moonSign} burcunda, '
                    '${natal.houseName(reading.moonHouse)}: '
                    '${houseTopics[reading.moonHouse - 1]}.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          inset(
            Text(
              '${natal.isTimed ? '' : 'Doğum saatin olmadığı için günler biraz kayabilir. '}'
              'Sözlerini her sabah ayrıca söylerim.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

const _short = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

class _DayToy extends StatelessWidget {
  const _DayToy(
    this.reading, {
    required this.label,
    required this.open,
    required this.stands,
    required this.onOpen,
  });

  final Reading reading;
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
      label: '$label, ${dayName(reading)}${stands ? ', öne çıkan gün' : ''}',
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
              child: Art('tab_${dayArt(reading)}', size: 40),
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
                  _short[reading.day.weekday - 1],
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
