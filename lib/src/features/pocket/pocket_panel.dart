import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import '../daily/stamp.dart';
import 'load_ring.dart';
import 'pocket.dart';
import 'pocket_screen.dart';

/// The one job of the day: what the user wants done, on a day that can carry it.
class PocketPanel extends ConsumerStatefulWidget {
  const PocketPanel({
    super.key,
    required this.today,
    required this.energy,
    required this.house,
    required this.onFinished,
  });

  final DateTime today;
  final Energy energy;

  /// Where the moon is in the user's chart today.
  final int house;
  final VoidCallback onFinished;

  @override
  ConsumerState<PocketPanel> createState() => _PocketPanelState();
}

class _PocketPanelState extends ConsumerState<PocketPanel> {
  /// How many jobs the user has put aside today.
  int _skipped = 0;

  /// After a finished job the next one waits until it is asked for.
  bool _wantsMore = false;

  /// The stamp falls once, not when the app reopens.
  bool _fresh = false;

  void _finish(Job job) {
    setState(() {
      _fresh = true;
      _wantsMore = false;
      _skipped = 0;
    });
    ref.read(pocketProvider.notifier).finish(job, widget.today);
    widget.onFinished();
  }

  void _openPocket({DateTime? did}) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: PocketScreen.route),
      builder: (_) => PocketScreen(did: did),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(pocketProvider);
    final fitting = jobsFor(jobs, widget.energy);
    final done = [
      for (final job in jobs)
        if (job.done == dayKey(widget.today)) job,
    ];
    final (title, children) = done.isNotEmpty && !_wantsMore
        ? (
            done.length == 1
                ? 'Bugün bir iş bitirdin'
                : 'Bugün ${done.length} iş bitirdin',
            [
              Note(
                done.last.text,
                key: ValueKey('done ${done.length}'),
                mark: _fresh
                    ? const Stamp(child: _DoneMark())
                    : const _DoneMark(),
              ),
              if (fitting.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() => _wantsMore = true),
                  child: const Text('Bir iş daha çıkar'),
                ),
            ],
          )
        : fitting.isNotEmpty
        ? _offer(fitting)
        : jobs.any((job) => job.done == null)
        ? (
            'Cebimdekiler bugüne ağır',
            const [
              Text(
                'Bende dursunlar. Enerjin yükselince çıkarırım.',
                textAlign: TextAlign.center,
              ),
            ],
          )
        : (
            'Aklında bir iş mi var?',
            const [
              Text(
                'Bana ver, cebimde dursun. Enerjinin yettiği gün çıkarırım.',
                textAlign: TextAlign.center,
              ),
            ],
          );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
          ...children,
          if (done.isNotEmpty)
            LoadRing(
              done: done,
              energy: widget.energy,
              house: widget.house,
              today: widget.today,
            ),
          // The first job is the invitation; later the day's job comes first.
          if (jobs.isEmpty)
            PushButton.text('Cebe iş at', onPressed: _openPocket),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              if (jobs.isNotEmpty)
                TextButton(
                  onPressed: _openPocket,
                  child: const Text('Cebe iş at'),
                ),
              TextButton(
                onPressed: () => _openPocket(did: widget.today),
                child: const Text('Bugün yaptığımı yaz'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (String, List<Widget>) _offer(List<Job> fitting) {
    final turn = _skipped % fitting.length;
    final job = fitting[turn];
    return (
      'Cebimden bugün bu çıktı',
      [
        Pop(key: ValueKey((_skipped, job.text)), child: Note(job.text)),
        PushButton.text('Bitti', onPressed: () => _finish(job)),
        if (fitting.length > 1)
          TextButton(
            onPressed: () => setState(() => _skipped++),
            child: const Text('Başka bir iş çıkar'),
          ),
      ],
    );
  }
}

/// A slip of paper with the user's own words. Paper stays paper at night.
class Note extends StatelessWidget {
  const Note(this.text, {super.key, this.mark});

  final String text;
  final Widget? mark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: -0.025,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3CF),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(28), // a turned corner
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall!.copyWith(color: ink),
              textScaler: headingScaler(context),
            ),
          ),
        ),
        if (mark case final mark?)
          Positioned(right: -4, bottom: -12, child: mark),
      ],
    ),
  );
}

class _DoneMark extends StatelessWidget {
  const _DoneMark();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bitti',
    child: Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: energyAccents[Energy.mid],
        border: Border.all(color: ink, width: 3),
      ),
      child: const Icon(Icons.check_rounded, size: 34, color: ink),
    ),
  );
}
