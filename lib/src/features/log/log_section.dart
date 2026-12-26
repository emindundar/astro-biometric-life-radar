import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import '../month/month_view.dart';
import '../month/moon_and_you.dart';
import '../month/moon_panel.dart';
import '../pocket/pocket.dart';
import '../pocket/pocket_panel.dart';
import '../profile/profile_screen.dart';
import '../sky/sky_screen.dart';
import '../sleep/bedtime.dart';

class LogPageNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void turn(int page) => state = page;
}

final logPageProvider = NotifierProvider.autoDispose<LogPageNotifier, int>(
  LogPageNotifier.new,
);

class LogSection extends ConsumerWidget {
  const LogSection({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(logPageProvider);
    final days = ref.watch(appStateProvider).days;
    return StepScreen(
      step: page,
      energy: Energy.high,
      title: 'Günlüğüm',
      trailing: const SettingsButton(),
      bar: const SectionBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Segments(
            const ['İşlerim', 'Günlerim'],
            open: page,
            onOpen: ref.read(logPageProvider.notifier).turn,
          ),
          if (page == 0)
            _Jobs(key: ValueKey(dayKey(now)), now: now)
          else ...[
            MonthView(now: now),
            if (days.isNotEmpty) ...[
              MoonPanel(ref.watch(moonAndYouProvider)),
              SkyPanel(days: days),
            ],
          ],
        ],
      ),
    );
  }
}

class _Jobs extends ConsumerStatefulWidget {
  const _Jobs({super.key, required this.now});

  final DateTime now;

  @override
  ConsumerState<_Jobs> createState() => _JobsState();
}

class _JobsState extends ConsumerState<_Jobs> {
  bool _finished = false;
  late final _lifecycle = AppLifecycleListener(onResume: _calm);

  void _calm() => setState(() => _finished = false);

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sectionProvider, (_, _) => _calm());
    final asleep =
        ref.watch(sleptProvider) != null &&
        ref.read(sleptProvider.notifier).isAsleep(widget.now);
    final state = ref.watch(appStateProvider);
    final chart = state.chart;
    if (chart == null) return const SizedBox.shrink();
    final entry = state.days[dayKey(widget.now)];
    final energy = entry?.matched == null ? null : entry!.energy;
    final jobs = ref.watch(pocketProvider);
    final waiting = jobs.where((job) => job.done == null).length;
    final doneToday = jobs.any((job) => job.done == dayKey(widget.now));
    final glad = _finished && doneToday;
    final fits = energy != null && jobsFor(jobs, energy).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Center(
          child: Pilo(
            asleep
                ? 'sleep'
                : glad
                ? 'cheer'
                : fits && !doneToday
                ? 'give'
                : 'hello',
            size: 200,
          ),
        ),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            glad
                ? 'Bir iş eksildi!'
                : waiting == 0
                ? 'Cebim boş'
                : 'Cebimde $waiting iş duruyor',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
            textScaler: headingScaler(context),
          ),
        ),
        PocketPanel(
          today: widget.now,
          energy: energy,
          house: energy == null
              ? null
              : DailyCard.forDay(chart, widget.now, energy).house,
          onFinished: () => setState(() => _finished = true),
        ),
      ],
    );
  }
}
