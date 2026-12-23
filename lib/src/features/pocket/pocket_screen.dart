import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import 'load.dart';
import 'pocket.dart';
import 'pocket_panel.dart';

const _weights = {Energy.low: 'Hafif', Energy.mid: 'Orta', Energy.high: 'Ağır'};

/// Where the user hands jobs to Pilo. Saying how heavy a job is throws it into
/// the pocket: one touch, and nothing chosen for the user.
class PocketScreen extends ConsumerStatefulWidget {
  const PocketScreen({super.key, this.did});

  /// The day to write finished work on, or null for the pocket itself. The day
  /// of the card, also when midnight passes meanwhile.
  final DateTime? did;

  static const route = 'pocket';

  @override
  ConsumerState<PocketScreen> createState() => _PocketScreenState();
}

class _PocketScreenState extends ConsumerState<PocketScreen>
    with SingleTickerProviderStateMixin {
  final _words = TextEditingController();
  final _stage = GlobalKey();
  final _pilo = GlobalKey();
  final _field = GlobalKey();
  late final _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  )..addStatusListener(_land);

  /// Left open overnight, the page would write new work on yesterday. What is
  /// being typed stays, and the words then name the day.
  late final _lifecycle = AppLifecycleListener(
    onResume: () {
      if (_isPast && _words.text.trim().isEmpty) {
        Navigator.pop(context);
      } else {
        setState(() {});
      }
    },
  );

  bool get _isPast => switch (widget.did) {
    final day? => dayKey(day) != dayKey(ref.read(clockProvider)()),
    null => false,
  };

  @override
  void initState() {
    super.initState();
    _lifecycle; // starts listening
  }

  late final bool _startsEmpty =
      widget.did != null ||
      ref.read(pocketProvider).every((job) => job.done != null);

  /// The words in the air, and their way.
  String _flying = '';
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  bool _caught = false;
  int _catches = 0;

  void _land(AnimationStatus status) {
    if (status == AnimationStatus.completed) _catch();
  }

  void _catch() {
    HapticFeedback.mediumImpact();
    setState(() {
      _caught = true;
      _catches++;
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _words.dispose();
    _flight.dispose();
    super.dispose();
  }

  void _throw(Energy needs) {
    final text = _words.text.trim();
    if (text.isEmpty) return; // two weights touched together
    // Saved at once: leaving during the flight must not lose it.
    ref.read(pocketProvider.notifier).add(text, needs, did: widget.did);
    final stage = _stage.currentContext!.findRenderObject()! as RenderBox;
    Offset middle(GlobalKey key) {
      final box = key.currentContext!.findRenderObject()! as RenderBox;
      return box.localToGlobal(box.size.center(Offset.zero), ancestor: stage);
    }

    setState(() {
      _flying = text;
      _from = middle(_field);
      _to = middle(_pilo);
      _caught = false;
      _words.clear();
    });
    MediaQuery.disableAnimationsOf(context)
        ? _catch()
        : _flight.forward(from: 0);
  }

  /// The job just taken out, to put back: its row among the open jobs and its
  /// place in the pocket. Forgotten when the page is left.
  ({Job job, int row, int place})? _removed;

  void _remove(Job job, int row) {
    final place = ref.read(pocketProvider).indexOf(job);
    ref.read(pocketProvider.notifier).remove(job);
    setState(() {
      _removed = (job: job, row: row, place: place);
      _caught = false; // nothing to cheer about
    });
  }

  void _undo() {
    final (:job, row: _, :place) = _removed!;
    ref.read(pocketProvider.notifier).putBack(job, place);
    setState(() => _removed = null);
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(pocketProvider);
    final open = jobs.where((job) => job.done == null).toList();
    final done = jobs.reversed.where((job) => job.done != null).toList();
    final day = widget.did;
    final did = day != null;
    final doneToday = [
      if (day != null) ...done.where((job) => job.done == dayKey(day)),
    ];
    // The list this page is about.
    final own = did ? doneToday : open;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    return StepScreen(
      step: 'pocket',
      title: _isPast
          ? '${MaterialLocalizations.of(context).formatShortMonthDay(day!)}: yaptıkların'
          : did
          ? 'Bugün yaptıkların'
          : 'Pilo\'nun cebi',
      onBack: () => Navigator.pop(context),
      // Its own list stays at the top: nothing moves while the slip flies.
      scrolls: false,
      body: Stack(
        key: _stage,
        clipBehavior: Clip.none,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: 12 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                KeyedSubtree(
                  key: _pilo,
                  child: Semantics(
                    liveRegion: true, // tells VoiceOver that it was caught
                    child: Bounce(
                      key: ValueKey(_catches),
                      child: PiloSays(
                        switch ((did, _caught)) {
                          (true, true) => 'Eline sağlık!',
                          (true, false) =>
                            _isPast ? 'O gün ne yaptın?' : 'Bugün ne yaptın?',
                          (false, true) => 'Cebime girdi!',
                          (false, false) => 'Aklındaki işi bana ver',
                        },
                        detail: switch ((did, _caught)) {
                          (true, true) =>
                            'Günün yükü ${pointsOf(doneToday)} puan oldu.',
                          (true, false) =>
                            'Yaz, ne kadar yorduğuna dokun: 1, 2 ya da 3 puan.',
                          (false, true) => 'Uygun bir gün sana uzatırım.',
                          (false, false) =>
                            'Enerjinin yettiği gün cebimden çıkarırım.',
                        },
                        pose: _caught ? 'cheer' : 'hello',
                      ),
                    ),
                  ),
                ),
                // The hint is gone once something is typed.
                MergeSemantics(
                  key: _field,
                  child: Semantics(
                    label: did ? 'Yaptığın iş' : 'Yapılacak iş',
                    child: TextField(
                      controller: _words,
                      autofocus: _startsEmpty,
                      // At normal text size the weights show above the keyboard.
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      decoration: InputDecoration(
                        hintText: did ? 'Örn. spor yaptım' : 'Örn. su faturası',
                      ),
                    ),
                  ),
                ),
                Text(
                  did ? 'Ne kadar yordu?' : 'Ne kadar güç ister?',
                  textAlign: TextAlign.center,
                ),
                ValueListenableBuilder(
                  valueListenable: _words,
                  builder: (_, words, _) {
                    final ready = words.text.trim().isNotEmpty;
                    final buttons = [
                      for (final MapEntry(key: needs, value: name)
                          in _weights.entries)
                        PushButton.text(
                          name,
                          second: true,
                          onPressed: ready ? () => _throw(needs) : null,
                        ),
                    ];
                    return large
                        ? Column(spacing: 8, children: buttons)
                        : Row(
                            spacing: 8,
                            children: [
                              for (final button in buttons)
                                Expanded(child: button),
                            ],
                          );
                  },
                ),
                if (own.isNotEmpty)
                  _heading(
                    did
                        ? 'Günün yükü: ${pointsOf(own)} puan'
                        : 'Cebimde ${own.length} iş var',
                  ),
                for (final (row, job) in own.indexed) ...[
                  if (_removed?.row == row) _undoRow(),
                  _row(
                    job,
                    _weights[job.needs]!,
                    Icons.close_rounded,
                    did ? 'Sil: ${job.text}' : 'Cepten çıkar: ${job.text}',
                    () => _remove(job, row),
                  ),
                ],
                if (_removed case final removed? when removed.row >= own.length)
                  _undoRow(),
                if (!did && done.isNotEmpty) _heading('Bitirdiklerin'),
                if (!did)
                  for (final job in done.take(20))
                    _row(
                      job,
                      MaterialLocalizations.of(
                        context,
                      ).formatShortMonthDay(DateTime.parse(job.done!)),
                      Icons.undo_rounded,
                      'Cebe geri koy: ${job.text}',
                      () => ref.read(pocketProvider.notifier).reopen(job),
                    ),
              ],
            ),
          ),
          Positioned.fill(child: IgnorePointer(child: _paper())),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge,
        textScaler: headingScaler(context),
      ),
    ),
  );

  Widget _row(
    Job job,
    String detail,
    IconData icon,
    String tooltip,
    VoidCallback onPressed,
  ) => Panel(
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.text, style: Theme.of(context).textTheme.titleMedium),
                Text(detail, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ),
        IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onPressed),
      ],
    ),
  );

  Widget _undoRow() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 8,
    children: [
      Flexible(child: Text(widget.did == null ? 'Cepten çıktı.' : 'Sildim.')),
      TextButton(onPressed: _undo, child: const Text('Geri al')),
    ],
  );

  /// The slip on its way: up in an arc, turning, smaller and smaller.
  Widget _paper() => AnimatedBuilder(
    animation: _flight,
    builder: (context, _) {
      if (!_flight.isAnimating) return const SizedBox.shrink();
      final t = Curves.easeInOut.transform(_flight.value);
      final place =
          Offset.lerp(_from, _to, t)! - Offset(0, 90 * 4 * t * (1 - t));
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: place.dx - 120,
            top: place.dy - 45,
            width: 240,
            child: ExcludeSemantics(
              child: Transform.rotate(
                angle: -7 * t,
                child: Transform.scale(
                  scale: 1 - 0.85 * t,
                  child: Note(_flying),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
