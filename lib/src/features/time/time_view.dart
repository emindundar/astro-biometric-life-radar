import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../../ui/voice.dart';
import '../profile/birth_screen.dart';
import 'time_screens.dart';
import 'time_wheel.dart';
import 'touch.dart';
import 'touch_texts.dart';
import 'traces.dart';

DateTime _noon(DateTime day) => DateTime(day.year, day.month, day.day, 12);

class TimeView extends ConsumerStatefulWidget {
  const TimeView({super.key, required this.now});

  final DateTime now;

  @override
  ConsumerState<TimeView> createState() => _TimeViewState();
}

class _TimeViewState extends ConsumerState<TimeView>
    with SingleTickerProviderStateMixin {
  late DateTime _at = _noon(widget.now);
  Planet _held = Planet.sun;
  ({Trace trace, int place})? _removed;
  bool _isLast = false;
  final _wheel = GlobalKey();

  late DateTime _from = _at, _to = _at;
  late final AnimationController _flight =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..addListener(() {
        final way = _to.difference(_from);
        final t = Curves.easeInOutCubic.transform(_flight.value);
        setState(() => _at = _flight.isCompleted ? _to : _from.add(way * t));
      });

  bool get _isToday => dayKey(_at) == dayKey(widget.now);

  @override
  void didUpdateWidget(TimeView old) {
    super.didUpdateWidget(old);
    final wasToday = dayKey(_at) == dayKey(old.now);
    if (wasToday && !_isToday && !_flight.isAnimating) _at = _noon(widget.now);
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  DateTime _within(LifeSky sky, DateTime at) {
    final (first, last) = sky.span;
    if (at.isBefore(first)) return _noon(first);
    return at.isAfter(last) ? _noon(last) : at;
  }

  void _fly(LifeSky sky, DateTime day, {bool show = false}) {
    if (show) {
      Scrollable.ensureVisible(
        _wheel.currentContext!,
        alignment: 0.2,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
    _isLast = false;
    _from = _at;
    _to = _within(sky, _noon(day));
    if (MediaQuery.disableAnimationsOf(context)) {
      _flight.stop();
      setState(() => _at = _to);
    } else {
      _flight.forward(from: 0);
    }
  }

  void _turn(LifeSky sky, double degrees) {
    _flight.stop();
    final to = _within(
      sky,
      _at.add(
        Duration(
          seconds: (daysFor(_held, degrees) * Duration.secondsPerDay).round(),
        ),
      ),
    );
    final (early, late) = to.isBefore(_at) ? (to, _at) : (_at, to);
    if (sky.crossedOnTheWay(_held, early, late) != null) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _isLast = false;
      _at = to;
    });
  }

  void _letGo(LifeSky sky) {
    final near = sky.nearest(_held, _at)?.touch;
    if (near == null) return;
    final reach = Duration(days: 2 + daysFor(_held, 3).round());
    final days = sky.datesOf(near, _at.subtract(reach), _at.add(reach));
    if (days.isEmpty) return;
    int far(DateTime day) => _noon(day).difference(_at).inMinutes.abs();
    HapticFeedback.mediumImpact();
    say(Sound.star);
    _fly(sky, days.reduce((a, b) => far(b) < far(a) ? b : a));
  }

  void _step(LifeSky sky, {required bool back}) {
    final day = sky.nextFrom(
      _held,
      _flight.isAnimating ? _to : _at,
      back: back,
    );
    if (day == null) return setState(() => _isLast = true);
    HapticFeedback.selectionClick();
    _fly(sky, day);
  }

  Future<void> _open(LifeSky sky, Widget page, {Planet? hold}) async {
    final day = await Navigator.push(
      context,
      MaterialPageRoute<DateTime>(builder: (_) => page),
    );
    if (day == null || !mounted) return;
    if (hold != null) setState(() => _held = hold);
    _fly(sky, day, show: true);
  }

  Future<void> _remove(Trace trace) async {
    final place = await ref.read(tracesProvider.notifier).remove(trace);
    if (mounted && place >= 0) {
      setState(() => _removed = (trace: trace, place: place));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sky = ref.watch(lifeSkyProvider);
    if (sky == null) return const SizedBox.shrink();
    if (!sky.movers.contains(_held)) _held = Planet.sun;
    _at = _within(sky, _at);
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final traces = ref.watch(tracesProvider);
    final day = DateUtils.dateOnly(_at);
    final next = DateUtils.addDaysToDate(day, 1);
    final all = sky.touchesOn(_at);
    final exact = {
      for (final (:touch, miss: _) in all)
        if (sky.crosses(touch, day, next)) touch,
    };
    final touches = [
      ...all.where((felt) => exact.contains(felt.touch)),
      ...all.where((felt) => !exact.contains(felt.touch)),
    ];
    final held = touches
        .where((felt) => felt.touch.mover == _held)
        .firstOrNull
        ?.touch;
    final echo = ref.watch(echoProvider(dayKey(widget.now)));
    final date = words.formatShortDate(_at);
    final today = DateUtils.dateOnly(widget.now);
    final isAhead = DateUtils.dateOnly(_at).isAfter(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (echo != null)
          SideNote(
            planetArt[echo.touch.mover]!,
            'Bir dokunuş geri döndü',
            '${touchTitle(echo.touch)}. ${words.formatShortDate(echo.trace.date)} '
                'için bunu yazmıştın: '
                '"${echo.trace.text}"',
            action: TextButton(
              onPressed: () {
                setState(() => _held = echo.touch.mover);
                _fly(sky, echo.trace.date, show: true);
              },
              child: const Text('O güne git'),
            ),
          ),
        const Text('Gezegeni tut, zamanı çevir.', textAlign: TextAlign.center),
        Semantics(
          image: true,
          label:
              'Zaman çarkı, $date. Elindeki gezegen: ${planetNames[_held]}. '
              'Gezegeni ve günü alttaki düğmelerle de değiştirebilirsin.',
          child: ExcludeSemantics(
            child: TimeWheel(
              key: _wheel,
              sky: sky,
              at: _at,
              held: _held,
              touches: touches,
              onHold: (planet) {
                if (planet == _held) return;
                HapticFeedback.selectionClick();
                setState(() => _held = planet);
              },
              onTurn: (degrees) => _turn(sky, degrees),
              onLetGo: () => _letGo(sky),
            ),
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki ${planetNames[_held]} dokunuşu',
              icon: const Icon(Icons.chevron_left_rounded, size: 32),
              onPressed: () => _step(sky, back: true),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => _open(sky, DayScreen(sky, _at)),
                child: Text(
                  date,
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Sonraki ${planetNames[_held]} dokunuşu',
              icon: const Icon(Icons.chevron_right_rounded, size: 32),
              onPressed: () => _step(sky, back: false),
            ),
          ],
        ),
        Semantics(
          liveRegion: true,
          label: date,
          child: Text(
            _isLast
                ? 'Bu yönde başka dokunuş yok.'
                : held == null
                ? '${planetNames[_held]} şimdi dokunmuyor, çevir.'
                : touchTitle(held),
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
        ),
        _Planets(
          sky.movers.toList(),
          held: _held,
          onHold: (planet) => setState(() => _held = planet),
        ),
        if (!_isToday)
          TextButton(
            onPressed: () => _fly(sky, widget.now),
            child: const Text('Bugüne dön'),
          ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  _isToday ? 'Bugün haritana dokunanlar' : 'O gün dokunanlar',
                  style: text.titleLarge,
                  textScaler: headingScaler(context),
                ),
              ),
              if (touches.isEmpty)
                const Text('Bu gün tam bir açı yok. Çevirmeye devam et.'),
              for (final (:touch, :miss) in touches)
                _TouchRow(
                  touch,
                  isExact: exact.contains(touch),
                  miss: miss,
                  onTap: () => _open(
                    sky,
                    TouchScreen(sky, touch, _at),
                    hold: touch.mover,
                  ),
                ),
              if (!sky.isTimed) ...[
                const Text(
                  'Doğum saatin olmadığı için doğduğun andaki Ay, yükselenin '
                  've Jüpiter\'den Plüton\'a yavaş gezegenler burada yok: '
                  'günlerini bilemeyiz. Öteki günler de bir gün kadar, bazen '
                  'daha çok kayabilir.',
                  style: TextStyle(fontSize: 15),
                ),
                TextButton(
                  onPressed: () => openBirth(context),
                  child: const Text('Doğum saatimi ekle'),
                ),
              ],
            ],
          ),
        ),
        SideNote(
          'book',
          traces.isEmpty ? 'Gökyüzüne iz bırak' : 'Gökyüzündeki izlerin',
          traces.isEmpty
              ? 'Hayatındaki bir günü işaretle. Aynı dokunuş geri gelince '
                    'yazdığını sana gösteririm.'
              : 'Bir ize dokun, çark o güne uçsun.',
          action: isAhead
              ? null
              : TextButton(
                  onPressed: () => _open(sky, TraceScreen(_at)),
                  child: Text(
                    _isToday ? 'Bugüne iz bırak' : 'Bu güne iz bırak',
                  ),
                ),
        ),
        for (final trace in [...traces]..sort((a, b) => b.day.compareTo(a.day)))
          Row(
            children: [
              Expanded(
                child: _Line(
                  trace.text,
                  words.formatFullDate(trace.date),
                  onTap: () => _fly(sky, trace.date, show: true),
                ),
              ),
              IconButton(
                tooltip: 'İzi sil: ${trace.text}',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => _remove(trace),
              ),
            ],
          ),
        if (_removed case final removed?)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              const Flexible(child: Text('İzi sildim.')),
              TextButton(
                onPressed: () {
                  ref
                      .read(tracesProvider.notifier)
                      .putBack(removed.trace, removed.place);
                  setState(() => _removed = null);
                },
                child: const Text('Geri al'),
              ),
            ],
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.title, this.detail, {required this.onTap});

  final String title, detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(detail, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    ),
  );
}

class _TouchRow extends StatelessWidget {
  const _TouchRow(
    this.touch, {
    required this.isExact,
    required this.miss,
    required this.onTap,
  });

  final Touch touch;
  final bool isExact;
  final double miss;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Art('tab_${planetArt[touch.mover]}', size: 40),
      Expanded(
        child: _Line(
          touchTitle(touch),
          isExact
              ? 'Tam açıda'
              : '${miss.abs().toStringAsFixed(1).replaceAll('.', ',')} derece '
                    'uzağında',
          onTap: onTap,
        ),
      ),
      const Icon(Icons.chevron_right_rounded),
    ],
  );
}

class _Planets extends StatefulWidget {
  const _Planets(this.planets, {required this.held, required this.onHold});

  final List<Planet> planets;
  final Planet held;
  final ValueChanged<Planet> onHold;

  @override
  State<_Planets> createState() => _PlanetsState();
}

class _PlanetsState extends State<_Planets> {
  final _shelf = ScrollController();

  @override
  void didUpdateWidget(_Planets old) {
    super.didUpdateWidget(old);
    if (old.held == widget.held || !_shelf.hasClients) return;
    final whole = _shelf.position.maxScrollExtent;
    final to =
        whole *
        widget.planets.indexOf(widget.held) /
        (widget.planets.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _shelf.jumpTo(to);
    } else {
      _shelf.animateTo(
        to,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _shelf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final _Planets(:planets, :held, :onHold) = widget;
    return SingleChildScrollView(
      controller: _shelf,
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 4,
        children: [
          for (final planet in planets)
            Semantics(
              button: true,
              selected: planet == held,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onHold(planet);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 72),
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                  decoration: BoxDecoration(
                    color: planet == held
                        ? mood.panel
                        : mood.panel.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    spacing: 2,
                    children: [
                      Art('tab_${planetArt[planet]}', size: 44),
                      Text(
                        planetNames[planet]!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
