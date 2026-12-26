import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../sky/sky_events.dart' show clockOf;
import '../sky/sky_light.dart';
import '../stars/birth_chart_texts.dart';
import '../stars/natal.dart';
import '../stars/reading.dart';
import '../stars/reading_texts.dart';
import '../stars/reading_view.dart';
import 'moon_days.dart';
import 'moon_texts.dart';

void openMoon(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const MoonScreen()),
);

String houseWords(Natal natal, DateTime at) {
  final house = natal.chart.houseOf(moonAt(at));
  final name = natal.houseName(house);
  return '${name[0].toUpperCase()}${name.substring(1)}: '
      '${houseTopics[house - 1]}.';
}

String turnWords(Natal natal, Turn turn) {
  final house = natal.chart.houseOf(moonAt(turn.at));
  return switch (turn.phase) {
    Phase.fresh => '$freshWords ${freshHouses[house - 1]}',
    Phase.full => '$fullWords ${fullHouses[house - 1]}',
    _ => quarterWords,
  };
}

class MoonScreen extends ConsumerStatefulWidget {
  const MoonScreen({super.key});

  @override
  ConsumerState<MoonScreen> createState() => _MoonScreenState();
}

class _MoonScreenState extends ConsumerState<MoonScreen> {
  DateTime get _today => DateUtils.dateOnly(ref.read(clockProvider)());
  late DateTime _day = _today;
  late DateTime _month = DateTime(_day.year, _day.month);
  late MoonDay _moon = MoonDay(_day);
  late List<Turn> _turns = _turnsOf(_month);
  late final List<Turn> _next = [
    for (final turn in turnsBetween(_day, _day.add(const Duration(days: 60))))
      if (turn.phase.isBig) turn,
  ];
  final _window = GlobalKey();
  double _pulled = 0;

  static List<Turn> _turnsOf(DateTime month) =>
      turnsBetween(month, DateTime(month.year, month.month + 1));

  void _go(DateTime day, {bool goUp = false}) {
    if (day != _day) HapticFeedback.selectionClick();
    setState(() {
      if (day != _day) _moon = MoonDay(day);
      _day = day;
      _show(DateTime(day.year, day.month));
    });
    if (!goUp) return;
    Scrollable.ensureVisible(
      _window.currentContext!,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _show(DateTime month) {
    if (month == _month) return;
    _month = month;
    _turns = _turnsOf(month);
  }

  void _pull(double by) {
    _pulled += by;
    const step = 22.0;
    if (_pulled.abs() < step) return;
    final days = (_pulled / step).truncate();
    _pulled -= days * step;
    _go(DateUtils.addDaysToDate(_day, -days));
  }

  @override
  Widget build(BuildContext context) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final today = _today;
    final turn = _moon.turn;
    final tonight = _moon.fullTonight;
    final evening = _day == today ? 'Bu' : 'O';
    final pause = _moon.pause;
    return StepScreen(
      step: 'moon',
      title: 'Ay takvimi',
      onBack: () => Navigator.pop(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _Window(
            key: _window,
            moon: _moon,
            label: _day == today
                ? 'Bugün, ${words.formatMediumDate(_day)}'
                : words.formatMediumDate(_day),
            onGrab: () => _pulled = 0,
            onPull: _pull,
            onStep: (by) => _go(DateUtils.addDaysToDate(_day, by)),
          ),
          Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (turn != null) ...[
                  Text(
                    '${turn.phase.title}, ${clockOf(turn.at)}',
                    style: text.titleLarge,
                    textScaler: headingScaler(context),
                  ),
                  Text(turnWords(natal, turn)),
                  if (turn.eclipse case final eclipse?)
                    Text(eclipseWords[eclipse]!),
                ],
                if (tonight != null)
                  Text(
                    DateUtils.isSameDay(tonight.at, _day)
                        ? '$evening akşam gökyüzünde dolunay var.'
                        : '$evening akşam gökyüzünde dolunay var. Tam olduğu an gece '
                              'yarısından sonra, saat ${clockOf(tonight.at)}.',
                    style: text.titleMedium,
                  ),
                Text(switch (_moon.move) {
                  final move? =>
                    'Ay ${_moon.sign} burcundan ${move.sign} burcuna '
                        'geçiyor, saat ${clockOf(move.at)}.',
                  null => 'Ay gün boyu ${_moon.sign} burcunda.',
                }, style: text.titleMedium),
                Text(moonDays[_moon.shownSign]!),
                Text(houseWords(natal, _moon.moment)),
                if (pause != null) ...[
                  Text(
                    'Boşluktaki Ay: ${_span(words, pause)}',
                    style: text.titleMedium,
                  ),
                  const Text(pauseWords),
                ],
              ],
            ),
          ),
          _Month(
            _month,
            open: _day,
            today: today,
            turns: _turns,
            onOpen: (day) => _go(day, goUp: true),
            onMonth: (by) =>
                setState(() => _show(DateTime(_month.year, _month.month + by))),
          ),
          Semantics(
            header: true,
            child: Text(
              'Sıradaki yeni ay ve dolunaylar',
              style: text.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
          for (final turn in _next)
            _TurnRow(
              turn,
              words: houseWords(natal, turn.at),
              onTap: () => _go(DateUtils.dateOnly(turn.at), goUp: true),
            ),
          Text(
            'Saatler telefonunun saatine göre. Ay\'ın yeri hesaplanır, anlamı '
            'astroloji geleneğinden.',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _span(MaterialLocalizations words, Pause pause) {
    String when(DateTime at) => DateUtils.isSameDay(at, _day)
        ? clockOf(at)
        : '${words.formatShortMonthDay(at)} ${clockOf(at)}';
    return '${when(pause.from)} - ${when(pause.to)}';
  }
}

class _Window extends StatelessWidget {
  const _Window({
    super.key,
    required this.moon,
    required this.label,
    required this.onGrab,
    required this.onPull,
    required this.onStep,
  });

  final MoonDay moon;
  final String label;
  final VoidCallback onGrab;
  final ValueChanged<double> onPull;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [night, Color(0xFF3A3372)],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: CustomPaint(
          painter: const DustPainter(0.9),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            child: Column(
              children: [
                Semantics(
                  image: true,
                  label:
                      '$label. Ay ${signPlaces[moon.shownSign]}, yüzde '
                      '${(litAt(moon.moment) * 100).round()} aydınlık.',
                  child: ExcludeSemantics(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: (_) => onGrab(),
                      onHorizontalDragUpdate: (drag) => onPull(drag.delta.dx),
                      child: SizedBox(
                        height: 230,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size.square(230),
                              painter: MoonPainter(
                                lit: litAt(moon.moment),
                                litOnRight: growsAt(moon.moment),
                              ),
                            ),
                            Align(
                              alignment: const Alignment(0.8, 0.95),
                              child: SignToy(moon.shownSign, size: 84),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Önceki gün',
                      color: Colors.white,
                      icon: const Icon(Icons.chevron_left_rounded, size: 32),
                      onPressed: () => onStep(-1),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: text.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                            textScaler: headingScaler(context),
                          ),
                          const Text(
                            'Ay\'ı kaydır, günler aksın.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sonraki gün',
                      color: Colors.white,
                      icon: const Icon(Icons.chevron_right_rounded, size: 32),
                      onPressed: () => onStep(1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(
    this.month, {
    required this.open,
    required this.today,
    required this.turns,
    required this.onOpen,
    required this.onMonth,
  });

  final DateTime month, open, today;
  final List<Turn> turns;
  final ValueChanged<DateTime> onOpen;
  final ValueChanged<int> onMonth;

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    final mood = Mood.of(context);
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    final cells = [
      for (var i = 1; i < month.weekday; i++) null,
      for (var i = 0; i < count; i++) DateTime(month.year, month.month, i + 1),
    ];
    return Panel(
      child: Column(
        spacing: 8,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Önceki ay',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onMonth(-1),
              ),
              Expanded(
                child: Text(
                  words.formatMonthYear(month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                  textScaler: headingScaler(context),
                ),
              ),
              IconButton(
                tooltip: 'Sonraki ay',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => onMonth(1),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final name in const [
                  'Pt',
                  'Sa',
                  'Ça',
                  'Pe',
                  'Cu',
                  'Ct',
                  'Pz',
                ])
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.5),
                    ),
                  ),
              ],
            ),
          ),
          for (var week = 0; week < cells.length; week += 7)
            Row(
              children: [
                for (var i = week; i < week + 7; i++)
                  Expanded(
                    child: switch (i < cells.length ? cells[i] : null) {
                      null => const SizedBox.shrink(),
                      final day => _cell(context, words, mood, day),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    MaterialLocalizations words,
    Mood mood,
    DateTime day,
  ) {
    final turn = turns
        .where((turn) => DateUtils.isSameDay(turn.at, day))
        .firstOrNull;
    final noon = DateTime(day.year, day.month, day.day, 12);
    final isOpen = day == open;
    return Semantics(
      button: true,
      selected: isOpen,
      label:
          '${words.formatMediumDate(day)}${day == today ? ', bugün' : ''}'
          '${turn == null ? '' : ', ${turn.phase.title}'}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onOpen(day),
        child: Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isOpen ? mood.text : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: 2,
              color: day == today ? mood.text : mood.text.withValues(alpha: 0),
            ),
          ),
          child: Column(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: night,
                  shape: BoxShape.circle,
                ),
                child: CustomPaint(
                  size: const Size.square(34),
                  painter: MoonPainter(
                    lit: litAt(noon),
                    litOnRight: growsAt(noon),
                  ),
                ),
              ),
              Text(
                '${day.day}',
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.5),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: turn?.phase.isBig ?? false
                      ? FontWeight.w900
                      : FontWeight.w600,
                  color: isOpen ? mood.sky : mood.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TurnRow extends StatelessWidget {
  const _TurnRow(this.turn, {required this.words, required this.onTap});

  final Turn turn;
  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${MaterialLocalizations.of(context).formatShortMonthDay(turn.at)}: '
              '${signPlaces[turn.sign]} '
              '${turn.phase == Phase.fresh ? 'yeni ay' : 'dolunay'}'
              '${turn.eclipse == null ? '' : ' ve tutulma'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(words),
          ],
        ),
      ),
    ),
  );
}
