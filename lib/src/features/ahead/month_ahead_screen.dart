import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../../ui/toy.dart';
import '../moon/moon_days.dart' show growsAt, litAt;
import '../moon/moon_screen.dart' show turnWords;
import '../sky/sky_light.dart' show MoonPainter;
import '../stars/birth_chart_texts.dart';
import '../stars/know_screen.dart';
import '../stars/natal.dart';
import '../stars/reading.dart';
import '../stars/terms.dart';
import '../stars/week.dart';
import '../time/time_wheel.dart' show planetArt;
import '../time/touch.dart';
import '../time/touch_texts.dart';
import '../year/sky_year.dart' show SkyYear, Stay;
import 'month_ahead.dart';
import 'month_ahead_texts.dart';

void openMonthAhead(BuildContext context, Natal natal, DateTime today) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Consumer(
          builder: (_, ref, _) {
            final current = ref.watch(natalProvider) ?? natal;
            return MonthAheadScreen(
              current,
              today,
              key: ValueKey(current.birth),
            );
          },
        ),
      ),
    );

class MonthAheadScreen extends StatefulWidget {
  const MonthAheadScreen(this.natal, this.today, {super.key});

  final Natal natal;
  final DateTime today;

  @override
  State<MonthAheadScreen> createState() => _MonthAheadScreenState();
}

class _MonthAheadScreenState extends State<MonthAheadScreen> {
  late final _month = MonthAhead(widget.natal, widget.today);
  late DateTime _open = _month.marks.firstOrNull?.day ?? _month.first;

  Meaning _meaningOf(Mark mark) => switch (mark) {
    (touch: final touch?, day: _, turn: _, retro: _) => Term.touch.told(
      title: touchTitle(touch),
      yours: touchText(touch),
    ),
    (turn: final turn?, day: _, touch: _, retro: _) => Term.phase.told(
      title: turn.phase.title,
      yours: turnWords(widget.natal, turn),
    ),
    _ => Term.retro.meaning,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final natal = widget.natal;
    final theme = monthThemes[_month.theme - 1];
    String day(DateTime at) => words.formatShortMonthDay(at);
    String moves(Planet planet, List<Stay> stays) => [
      '${planetNames[planet]} şimdi ${stays.first.house}. evde: '
          '${houseTopics[stays.first.house - 1]}.',
      for (final stay in stays.skip(1))
        '${day(stay.from)}: ${stay.house}. eve geçiyor, konusu '
            '${houseTopics[stay.house - 1]}.',
      if (stays.length > 1)
        'En uzun ${SkyYear.mainHouse(stays)}. evde duruyor.',
    ].join(' ');
    Widget heading(String title) => Semantics(
      header: true,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: text.titleLarge,
        textScaler: headingScaler(context),
      ),
    );
    return StepScreen(
      step: 'month',
      title: 'Önündeki otuz gün',
      onBack: () => Navigator.pop(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const Center(child: Pop(child: Art('sun', size: 150))),
          Ask(
            theme.title,
            houseTold(
              natal.birth,
              title: theme.title,
              yours:
                  'Güneş, astrolojide neyin aydınlandığını anlatır. Bu otuz '
                  'günde haritanda en uzun durduğu ev, ayın konusunu verir.',
            ),
            isCentered: true,
            style: text.headlineMedium,
          ),
          Text(
            theme.text,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          Text(
            moves(Planet.sun, _month.sun),
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          Panel(
            sides: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                _Days(
                  _month,
                  open: _open,
                  onOpen: (day) {
                    HapticFeedback.selectionClick();
                    setState(() => _open = day);
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      DayWords(
                        _month.days.firstWhere((d) => d.reading.day == _open),
                        isMarked: _month
                            .marksOn(_open)
                            .any((mark) => mark.touch != null),
                      ),
                      for (final mark in _month.marksOn(_open))
                        if (mark.turn == null)
                          Ask(
                            markTitle(mark),
                            _meaningOf(mark),
                            isCentered: true,
                            isHeader: false,
                            style: text.titleMedium,
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          heading('Öne çıkan günler'),
          Text(
            'Haritana en seyrek dokunan gezegenler, yeni ay, dolunay ve '
            'retrolar. Öteki günler boş değil, dokununca açılır.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          for (final mark in _month.marks)
            Row(
              spacing: 12,
              children: [
                _MarkToy(mark, size: 36),
                Expanded(
                  child: Ask(
                    '${day(mark.day)}: ${markTitle(mark)}',
                    _meaningOf(mark),
                    isHeader: false,
                  ),
                ),
              ],
            ),
          heading('Aşk, iş ve enerji'),
          for (final topic in _month.topics)
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Art('tab_${planetArt[topic.planet]}', size: 36),
                      Expanded(
                        child: Text(topic.title, style: text.titleLarge),
                      ),
                    ],
                  ),
                  Text(topic.text),
                  Text(moves(topic.planet, topic.stays), style: text.bodySmall),
                ],
              ),
            ),
          if (!natal.isTimed)
            const Text(
              'Doğum saatin olmadığı için yavaş gezegenler burada yok, günler '
              'de biraz kayabilir.',
              textAlign: TextAlign.center,
            ),
          const KnowButton(),
          Text(
            'Bu sayfa deneme boyunca herkese açık.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Days extends StatelessWidget {
  const _Days(this.month, {required this.open, required this.onOpen});

  final MonthAhead month;
  final DateTime open;
  final ValueChanged<DateTime> onOpen;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final words = MaterialLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final height = 36 + scaler.scale(24);
    Widget cell(DateTime day) {
      final marks = month.marksOn(day);
      final isOpen = day == open;
      final color = isOpen ? mood.panel : mood.text;
      return Semantics(
        button: true,
        selected: isOpen,
        label: [
          words.formatFullDate(day),
          for (final mark in marks) markTitle(mark),
        ].join(', '),
        excludeSemantics: true,
        onTap: () => onOpen(day),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onOpen(day),
          child: Container(
            height: height,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: isOpen ? mood.text : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (marks.isNotEmpty) _MarkToy(marks.first, size: 28),
                Text(
                  '${day.day}',
                  maxLines: 1,
                  softWrap: false,
                  textScaler: scaler,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: marks.isEmpty
                        ? FontWeight.w600
                        : FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final cells = [
      for (var i = 1; i < month.first.weekday; i++) SizedBox(height: height),
      for (final ahead in month.days) cell(ahead.reading.day),
    ];
    while (cells.length % 7 != 0) {
      cells.add(SizedBox(height: height));
    }
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final name in weekdayNames)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    textScaler: scaler,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: mood.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (var row = 0; row < cells.length; row += 7)
          Row(
            children: [
              for (final cell in cells.sublist(row, row + 7))
                Expanded(child: cell),
            ],
          ),
      ],
    );
  }
}

class _MarkToy extends StatelessWidget {
  const _MarkToy(this.mark, {required this.size});

  final Mark mark;
  final double size;

  @override
  Widget build(BuildContext context) => switch (mark.turn) {
    final turn? => DecoratedBox(
      decoration: const ShapeDecoration(color: night, shape: CircleBorder()),
      child: CustomPaint(
        size: Size.square(size),
        painter: MoonPainter(lit: litAt(turn.at), litOnRight: growsAt(turn.at)),
      ),
    ),
    null => Art(
      'tab_${planetArt[mark.touch?.mover ?? mark.retro!.planet]}',
      size: size,
    ),
  };
}
