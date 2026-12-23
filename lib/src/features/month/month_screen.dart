import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import '../pocket/pocket.dart';
import 'month.dart';

const _weekdays = [
  'pazartesi',
  'salı',
  'çarşamba',
  'perşembe',
  'cuma',
  'cumartesi',
  'pazar',
];

/// Colour alone would not tell them apart for everyone.
const _marks = {
  Energy.low: (Icons.bedtime_rounded, 'Düşük'),
  Energy.mid: (Icons.remove_rounded, 'Orta'),
  Energy.high: (Icons.bolt_rounded, 'Yüksek'),
};

/// The month in colours, and the advice that felt right.
class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  late final _days = ref.read(appStateProvider).days;
  late final DateTime _now = ref.read(clockProvider)();

  /// This month and those with a card. An empty one would only show what was
  /// missed.
  late final List<DateTime> _months = {
    DateTime(_now.year, _now.month),
    for (final day in _days.keys.map(DateTime.parse))
      DateTime(day.year, day.month),
  }.toList()..sort();
  late int _index = _months.indexOf(DateTime(_now.year, _now.month));

  DateTime get _first => _months[_index];

  /// The jobs finished in the month on show, newest first.
  List<({DateTime day, String text})> get _finished => [
    for (final job in ref.read(pocketProvider))
      if (job.done case final done?
          when done.startsWith(dayKey(_first).substring(0, 8)))
        (day: DateTime.parse(done), text: job.text),
  ]..sort((a, b) => b.day.compareTo(a.day));

  void _go(int by) => setState(() => _index += by);

  @override
  Widget build(BuildContext context) {
    final month = Month(_first, _days);
    final mood = Mood.of(context).on(month.mostly);
    final theme = Theme.of(context);
    final words = MaterialLocalizations.of(context);
    final color = mood.background(month.mostly);
    return Theme(
      data: theme.copyWith(extensions: [mood]),
      child: Scaffold(
        backgroundColor: color,
        appBar: AppBar(
          backgroundColor: color,
          scrolledUnderElevation: 0,
          title: const Text('Ay özeti'),
          leading: IconButton(
            tooltip: 'Geri',
            icon: const Icon(Icons.arrow_back_rounded, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              PiloSays(
                _title(month),
                detail: _detail(month),
                pose: month.mostly?.name ?? 'hello',
              ),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  spacing: 16,
                  children: [
                    _turner(words.formatMonthYear(_first)),
                    _Grid(month, _now),
                    _Counts(month),
                  ],
                ),
              ),
              for (final (title, entries) in [
                ('Bitirdiğin işler', _finished),
                ('Sana uyan öğütler', month.liked),
              ])
                if (entries.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: theme.textTheme.headlineSmall,
                      textScaler: headingScaler(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final (:day, :text) in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MergeSemantics(
                        child: Panel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 4,
                            children: [
                              Text(
                                words.formatMediumDate(day),
                                style: const TextStyle(fontSize: 15),
                              ),
                              Text(text, style: theme.textTheme.titleMedium),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
            ],
          ),
        ),
      ),
    );
  }

  String _title(Month month) => switch (month.mostly) {
    Energy.low => 'En sık sakindin.',
    Energy.mid => 'En sık dengedeydin.',
    Energy.high => 'En sık enerjiktin.',
    null when month.hasEnough => 'Renkler başa baş.',
    null when _index == _months.length - 1 => 'Bu ayın renkleri birikiyor.',
    null => 'O aydan kalan renkler.',
  };

  String _detail(Month month) {
    final lively = month.livelyWeekday;
    if (month.hasEnough && lively != null) {
      return 'Enerjin en sık ${_weekdays[lively - 1]} günleri yüksekti.';
    }
    return month.days.isEmpty
        ? 'Her kart bir renk bırakır.'
        : '${month.days.length} gün buluştuk.';
  }

  Widget _turner(String name) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Önceki ay',
          icon: const Icon(Icons.chevron_left_rounded, size: 32),
          onPressed: _index > 0 ? () => _go(-1) : null,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true, // says which month the arrows brought
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sonraki ay',
          icon: const Icon(Icons.chevron_right_rounded, size: 32),
          onPressed: _index < _months.length - 1 ? () => _go(1) : null,
        ),
      ],
    );
  }
}

/// A calendar of colours that washes in from the first day to the last.
class _Grid extends StatelessWidget {
  const _Grid(this.month, this.now);

  final Month month;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final before = month.first.weekday - 1;
    final weeks = ((before + month.length) / 7).ceil();
    return TweenAnimationBuilder<double>(
      key: ValueKey(month.first),
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: Duration(milliseconds: still ? 0 : 1100),
      builder: (context, time, _) => Column(
        spacing: 6,
        children: [
          // Seven letters in a row have no room to grow more.
          ExcludeSemantics(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Row(
                children: [
                  for (final letters in weekdayLetters)
                    Expanded(child: Text(letters, textAlign: TextAlign.center)),
                ],
              ),
            ),
          ),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: _day(context, week * 7 + i - before + 1, time),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int number, double time) {
    const size = 32.0;
    if (number < 1 || number > month.length) {
      return const SizedBox.square(dimension: size);
    }
    final mood = Mood.of(context);
    final day = DateTime(month.first.year, month.first.month, number);
    final energy = month.days[day]?.energy;
    final start = 0.6 * number / month.length;
    final grown = energy == null
        ? 1.0
        : Curves.easeOutBack.transform(((time - start) / 0.4).clamp(0, 1));
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: energy == null ? mood.quiet : null,
        border: DateUtils.isSameDay(day, now)
            ? Border.all(color: mood.text, width: 3)
            : null,
      ),
      child: energy == null
          ? null
          : Transform.scale(
              scale: grown,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: energyAccents[energy],
                ),
                child: SizedBox.expand(
                  child: Icon(_marks[energy]!.$1, size: 18, color: ink),
                ),
              ),
            ),
    );
    if (energy == null) return circle;
    final date = MaterialLocalizations.of(context).formatShortMonthDay(day);
    return Semantics(
      container: true,
      label: '$date, ${_marks[energy]!.$2.toLowerCase()} enerji',
      child: circle,
    );
  }
}

/// The key to the colours, with how often each came.
class _Counts extends StatelessWidget {
  const _Counts(this.month);

  final Month month;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 18,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: energy, value: (icon, name)) in _marks.entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: energyAccents[energy],
              ),
              child: SizedBox.square(
                dimension: 22,
                child: Icon(icon, size: 15, color: ink),
              ),
            ),
            Text('$name ${month.count(energy)}'),
          ],
        ),
    ],
  );
}
