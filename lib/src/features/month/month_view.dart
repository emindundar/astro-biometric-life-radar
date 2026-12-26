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

const energyMarks = {
  Energy.low: (Icons.bedtime_rounded, 'Düşük'),
  Energy.mid: (Icons.remove_rounded, 'Orta'),
  Energy.high: (Icons.bolt_rounded, 'Yüksek'),
};

class MonthView extends ConsumerStatefulWidget {
  const MonthView({super.key, required this.now});

  final DateTime now;

  @override
  ConsumerState<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends ConsumerState<MonthView> {
  DateTime? _chosen;

  DateTime get _thisMonth => DateTime(widget.now.year, widget.now.month);

  @override
  Widget build(BuildContext context) {
    final days = ref.watch(appStateProvider).days;
    final first = _chosen ?? _thisMonth;
    final months = {
      _thisMonth,
      first,
      for (final day in days.keys.map(DateTime.parse))
        DateTime(day.year, day.month),
    }.toList()..sort();
    final finished = [
      for (final job in ref.watch(pocketProvider))
        if (job.done case final done?
            when done.startsWith(dayKey(first).substring(0, 8)))
          (day: DateTime.parse(done), text: job.text),
    ]..sort((a, b) => b.day.compareTo(a.day));
    final month = Month(first, days);
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              _turner(words.formatMonthYear(first), months, first),
              _Grid(month, widget.now),
              _Counts(month),
            ],
          ),
        ),
        for (final (title, art, entries) in [
          ('Bitirdiğin işler', 'h06', finished),
          ('Sana uyan öğütler', 'h07', month.liked),
        ])
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 28),
            Row(
              spacing: 10,
              children: [
                Art(art, size: 52),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: text.headlineSmall,
                      textScaler: headingScaler(context),
                    ),
                  ),
                ),
              ],
            ),
            for (final (i, (:day, :text)) in entries.indexed) ...[
              if (i > 0) Divider(height: 1, color: Mood.of(context).quiet),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 2,
                    children: [
                      Text(
                        words.formatMediumDate(day),
                        style: const TextStyle(fontSize: 15),
                      ),
                      Text(
                        text,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
      ],
    );
  }

  String _title(Month month) => switch (month.mostly) {
    Energy.low => 'En sık sakindin.',
    Energy.mid => 'En sık dengedeydin.',
    Energy.high => 'En sık enerjiktin.',
    null when month.hasEnough => 'Renkler başa baş.',
    null when month.first == _thisMonth => 'Bu ayın renkleri birikiyor.',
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

  Widget _turner(String name, List<DateTime> months, DateTime first) {
    final index = months.indexOf(first);
    void go(int by) => setState(() => _chosen = months[index + by]);
    return Row(
      children: [
        IconButton(
          tooltip: 'Önceki ay',
          icon: const Icon(Icons.chevron_left_rounded, size: 32),
          onPressed: index > 0 ? () => go(-1) : null,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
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
          onPressed: index < months.length - 1 ? () => go(1) : null,
        ),
      ],
    );
  }
}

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
                  child: Icon(energyMarks[energy]!.$1, size: 18, color: ink),
                ),
              ),
            ),
    );
    if (energy == null) return circle;
    final date = MaterialLocalizations.of(context).formatShortMonthDay(day);
    return Semantics(
      container: true,
      label: '$date, ${energyMarks[energy]!.$2.toLowerCase()} enerji',
      child: circle,
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts(this.month);

  final Month month;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 18,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: energy, value: (icon, name))
          in energyMarks.entries)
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
            Flexible(child: Text('$name ${month.count(energy)}')),
          ],
        ),
    ],
  );
}
