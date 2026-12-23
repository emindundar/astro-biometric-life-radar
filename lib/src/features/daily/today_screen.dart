import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/reminder.dart';
import '../../ui/confetti.dart';
import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../month/month.dart';
import '../month/month_screen.dart';
import '../pocket/pocket.dart';
import '../pocket/pocket_panel.dart';
import '../pocket/pocket_screen.dart';
import '../profile/birth_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/reminder_panel.dart';
import '../two/two_panel.dart';
import '../two/two_screen.dart';
import '../sky/look_up_panel.dart';
import '../sky/sky_light.dart';
import '../sky/sky_now.dart';
import '../sky/sky_screen.dart';
import 'daily_card.dart';
import 'hoop_picker.dart';
import 'occasion.dart';
import 'sling_card.dart';
import 'stamp.dart';

/// Asks how the body feels, opens the card in three steps, then rests on a
/// summary until tomorrow.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late DateTime _today = ref.read(clockProvider)();

  // Left open overnight, the app must greet the new day.
  late final _lifecycle = AppLifecycleListener(
    onResume: () {
      if (_dayChanged) {
        // A page left open last night must not hide the new card, but what the
        // user is typing or choosing stays.
        Navigator.of(context).popUntil(
          (route) =>
              route.isFirst ||
              route is PopupRoute ||
              route.settings.name == BirthScreen.route ||
              route.settings.name == PocketScreen.route ||
              route.settings.name == TwoScreen.route,
        );
        _startDay();
      } else {
        // The sky and the full moon go by the hour.
        setState(() {
          _today = ref.read(clockProvider)();
          _finishedJob = false;
        });
      }
      ref.read(reminderProvider.notifier).plan();
    },
  );

  bool get _dayChanged => dayKey(ref.read(clockProvider)()) != dayKey(_today);

  void _startDay() => setState(() {
    _today = ref.read(clockProvider)();
    _changing = false;
    _picked = null;
    _repicked = null;
    _answeredAt = null;
    _finishedJob = false;
    _step = 0;
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pilo must not blink out while a new pose loads.
    for (final pose in [
      'hello',
      'low',
      'mid',
      'high',
      'give',
      'cheer',
      'gaze',
      if (_occasion?.isParty ?? false) 'party',
    ]) {
      precacheImage(AssetImage('assets/art/$pose.webp'), context);
    }
  }

  @override
  void initState() {
    super.initState();
    _lifecycle;
    ref.read(reminderProvider.notifier).plan();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The user wants to pick again.
  bool _changing = false;

  /// The new pick on a day that has an answer. The old one and its star stay
  /// saved until this one is answered too.
  Energy? _repicked;

  /// Where the bead stands; null until the user moves it.
  Energy? _picked;

  /// Which part of the card is open: energy, sky, advice.
  int _step = 0;

  DateTime? _answeredAt;

  /// Pilo is glad about a job that was just finished.
  bool _finishedJob = false;

  /// The stamp falls once, right after the answer; not when the app reopens.
  /// An hour later the goodbye is over too.
  bool get _justAnswered => switch (_answeredAt) {
    final at? => _today.difference(at).inMinutes < 60,
    null => false,
  };

  final _sling = GlobalKey<SlingCardState>();

  void _pickAgain(Energy energy) {
    if (_dayChanged) return _startDay();
    setState(() {
      _today = ref.read(clockProvider)();
      _picked = energy;
      _answeredAt = null;
      _finishedJob = false;
      _changing = true;
    });
  }

  void _confirm(Energy picked) {
    // Midnight may have passed. A fresh pick counts for the new day; one left
    // over from yesterday's card does not.
    final old = ref.read(appStateProvider).days[dayKey(_today)];
    if (_dayChanged && picked == (_repicked ?? old?.energy)) {
      return _startDay();
    }
    final answered = !_dayChanged && old?.matched != null;
    _today = ref.read(clockProvider)();
    _step = 0;
    if (answered) {
      setState(() {
        _changing = false;
        _repicked = picked;
      });
    } else {
      _save(DayEntry(picked));
    }
  }

  void _save(DayEntry entry) {
    _changing = false;
    _repicked = null;
    ref.read(appStateProvider.notifier).saveDay(_today, entry);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final chart = state.chart;
    if (chart == null) return const SizedBox.shrink();
    // Paper falls when a special day opens and once more when it is done.
    final day = _today.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final burst = !(_occasion?.isParty ?? false)
        ? 0
        : _justAnswered
        ? day * 2 + 1
        : state.days[dayKey(_today)]?.matched == null
        ? day * 2
        : 0;
    return Confetti(burst: burst, child: _screen(state, chart));
  }

  Widget _screen(AppState state, NatalChart chart) {
    final repicked = _repicked;
    final entry = _changing
        ? null
        : repicked != null
        ? DayEntry(repicked)
        : state.days[dayKey(_today)];
    if (entry == null) {
      final answered = state.days[dayKey(_today)]?.matched != null;
      return _question(context, answered);
    }
    final card = DailyCard.forDay(chart, _today, entry.energy);
    return entry.matched == null
        ? _cardStep(context, card, entry.energy)
        : _summary(context, card, entry, state.days);
  }

  Occasion? get _occasion => switch (ref.read(appStateProvider).birth) {
    final birth? => occasionOf(_today, birth.date),
    null => null,
  };

  SkyNow? get _sky => switch (ref.read(appStateProvider).birth) {
    final birth? => SkyNow(
      _today,
      cityOverhead(ref.watch(placeProvider), birth.city, _today) ?? birth.city,
    ),
    null => null,
  };

  String get _date => MaterialLocalizations.of(context).formatFullDate(_today);

  Widget get _profileButton => IconButton(
    tooltip: 'Haritam',
    icon: const Icon(Icons.person_rounded, size: 28),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
    ),
  );

  Widget _question(BuildContext context, bool answered) {
    final text = Theme.of(context).textTheme;
    final picked = _picked;
    final today = {for (final a in archetypesFor(_today)) a.energy: a};
    final special = _occasion;
    // The first card must explain the hoop; later Pilo looks outside.
    final sky = _sky;
    final greeted = ref.read(appStateProvider).days.isEmpty ? null : sky;
    // With big text the hoop comes first: it must be seen without scrolling.
    final bigText = _textScale >= 1.3;
    Widget line(String title, String detail) => Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: text.headlineSmall,
          textScaler: headingScaler(context),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(detail, textAlign: TextAlign.center),
        ),
      ],
    );
    final lines = [
      line(
        (bigText ? null : special?.title) ??
            greeted?.greeting ??
            'Çemberi sen çevir',
        special?.words ??
            greeted?.words ??
            'Boncuğu kaydır, kartın ona göre gelsin.',
      ),
      for (final energy in Energy.values)
        line(today[energy]!.name, today[energy]!.meaning),
    ];
    final shown = picked == null ? 0 : picked.index + 1;
    final words = Semantics(
      liveRegion: true,
      child: bigText
          ? lines[shown]
          // All of them take their room, one is seen: the hoop below stays
          // under the finger while the words change.
          : IndexedStack(
              alignment: Alignment.topCenter,
              index: shown,
              children: lines,
            ),
    );
    return StepScreen(
      step: 'question',
      energy: picked,
      title: _date,
      onBack: answered
          ? () => setState(() {
              _changing = false;
              _repicked = null;
            })
          : null,
      trailing: _profileButton,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              // Down by the hoop, big text would push it off the screen.
              bigText && picked == null && special != null
                  ? special.title
                  : 'Bugün enerjin nasıl?',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
              textScaler: headingScaler(context),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              if (sky != null) Positioned.fill(child: SkyLight(sky)),
              Bounce(
                key: ValueKey(picked),
                child: Pilo(
                  picked?.name ?? special?.pose ?? 'hello',
                  size: _sceneSize,
                ),
              ),
            ],
          ),
          if (!bigText) ...[words, const SizedBox(height: 8)],
          HoopPicker(
            value: picked,
            describe: (energy) =>
                '${today[energy]!.name}: ${today[energy]!.meaning}',
            onChanged: (energy) => setState(() => _picked = energy),
          ),
          if (bigText) words,
        ],
      ),
      actions: [
        PushButton.text(
          picked == null ? 'Enerjini seç' : 'Kartımı hazırla',
          onPressed: picked == null ? null : () => _confirm(picked),
        ),
      ],
    );
  }

  /// Pilo shares the screen with something to touch, so it gives way on
  /// small phones and to large text.
  double get _sceneSize =>
      (MediaQuery.sizeOf(context).height * 0.27 / _textScale).clamp(110, 240);

  double get _textScale => MediaQuery.textScalerOf(context).scale(10) / 10;

  Widget _cardStep(BuildContext context, DailyCard card, Energy energy) {
    final text = Theme.of(context).textTheme;
    Widget scene(String art, String title, String detail) => Column(
      children: [
        Pop(child: Art(art, size: 320)),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.displaySmall,
            textScaler: headingScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(detail, textAlign: TextAlign.center, style: text.titleMedium),
      ],
    );
    void answer(bool matched) {
      // A card answered after midnight still belongs to its own day.
      if (!_dayChanged) _today = ref.read(clockProvider)();
      _answeredAt = _today;
      _save(DayEntry(energy, matched, matched ? card.advice : null));
    }

    final (body, actions) = switch (_step) {
      0 => (
        Column(
          children: [
            Pilo(energy.name, size: _sceneSize),
            Semantics(
              header: true,
              child: Text(
                card.headline,
                textAlign: TextAlign.center,
                style: text.displaySmall,
                textScaler: headingScaler(context),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Günün kartı sapanda. Çek ve bırak!',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SlingCard(key: _sling, onOpen: () => setState(() => _step = 1)),
          ],
        ),
        [
          PushButton.text(
            'Günün konusunu aç',
            onPressed: () => _sling.currentState!.launch(),
          ),
        ],
      ),
      1 => (
        scene(houseArt(card.house), 'Günün konusu: ${card.topic}', card.sky),
        [
          PushButton.text(
            'Öğüdümü göster',
            onPressed: () => setState(() => _step = 2),
          ),
        ],
      ),
      _ => (
        Column(
          spacing: 16,
          children: [
            const Pop(child: Pilo('give', size: 225)),
            Pop(
              order: 1,
              child: Panel(
                child: Column(
                  spacing: 16,
                  children: [
                    Text(
                      card.advice,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                      textScaler: headingScaler(context),
                    ),
                    const Text(
                      'Bu öğüt bugün sana uygun mu?\n'
                      'Cevabın telefonunda kalır, kartını değiştirmez.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        [
          PushButton.text('Uygun', second: true, onPressed: () => answer(true)),
          PushButton.text(
            'Bana göre değil',
            second: true,
            onPressed: () => answer(false),
          ),
        ],
      ),
    };
    return StepScreen(
      step: _step,
      energy: energy,
      progress: (_step + 1) / 4,
      decor: _step < 2,
      onBack: () => _step == 0 ? _pickAgain(energy) : setState(() => _step--),
      body: body,
      actions: actions,
    );
  }

  Widget _summary(
    BuildContext context,
    DailyCard card,
    DayEntry entry,
    Map<String, DayEntry> days,
  ) {
    final text = Theme.of(context).textTheme;
    final sky = _sky;
    // Not when the job went back into the pocket.
    final jobs = ref.watch(pocketProvider);
    final doneToday = jobs.any((job) => job.done == dayKey(_today));
    final glad = _finishedJob && doneToday;
    final hands = !doneToday && jobsFor(jobs, entry.energy).isNotEmpty;
    return StepScreen(
      step: 'summary',
      energy: entry.energy,
      title: _date,
      trailing: _profileButton,
      body: Column(
        spacing: 12,
        children: [
          PiloSays(
            glad
                ? 'Bir iş eksildi!'
                : _justAnswered || sky == null
                ? 'Yarın görüşürüz!'
                : sky.greeting,
            pose: glad
                ? 'cheer'
                : _justAnswered
                ? (_occasion?.isParty ?? false)
                      ? 'party'
                      : 'cheer'
                : hands
                ? 'give'
                : entry.energy.name,
            detail: glad
                ? 'Cebim hafifledi.'
                : !_justAnswered && sky != null
                ? sky.words
                : entry.matched!
                ? 'Cevabını not aldım.'
                : 'Not aldım. Yarın yeni bir kart var.',
          ),
          Pop(
            order: 1,
            child: PocketPanel(
              key: ValueKey(dayKey(_today)),
              today: _today,
              energy: entry.energy,
              house: card.house,
              onFinished: () => setState(() => _finishedJob = true),
            ),
          ),
          Pop(order: 2, child: TwoPanel(today: _today)),
          Pop(order: 2, child: LookUpPanel(now: _today)),
          Pop(
            order: 2,
            child: _Week(today: _today, days: days, stamp: _justAnswered),
          ),
          // The offer brings its own space, so none is left when it goes.
          Column(
            children: [
              Pop(order: 3, child: SkyPanel(days: days)),
              if (days.length > 1) const ReminderOffer(),
            ],
          ),
          Pop(
            order: 4,
            child: Panel(
              child: Column(
                spacing: 8,
                children: [
                  Art(houseArt(card.house), size: 130),
                  Text(card.headline, style: text.headlineSmall),
                  Text(
                    card.advice,
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  Text(card.sky, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () => _pickAgain(entry.energy),
            child: const Text('Seçimimi değiştir'),
          ),
        ],
      ),
    );
  }
}

/// The days of this week that have a card. Missed days are never pointed out.
class _Week extends StatelessWidget {
  const _Week({required this.today, required this.days, required this.stamp});

  final DateTime today;
  final Map<String, DayEntry> days;

  /// Whether today's mark falls into place now.
  final bool stamp;

  @override
  Widget build(BuildContext context) {
    final week = [
      for (var i = 1; i <= 7; i++)
        DateTime(today.year, today.month, today.day - today.weekday + i),
    ];
    final met = week.where((d) => days.containsKey(dayKey(d))).length;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const MonthScreen()),
        ),
        child: Panel(
          child: Column(
            spacing: 12,
            children: [
              Text(
                'Bu hafta $met gün buluştuk',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (final (i, day) in week.indexed)
                      Expanded(
                        child: Column(
                          spacing: 4,
                          children: [
                            // Seven letters in a row have no room to grow more.
                            MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.4,
                              child: Text(weekdayLetters[i]),
                            ),
                            _dot(
                              context,
                              days[dayKey(day)]?.energy,
                              i + 1 == today.weekday,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Text(
                'Bu ayın özeti',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(BuildContext context, Energy? energy, bool isToday) {
    final mood = Mood.of(context);
    final ring = isToday ? mood.text : null;
    final mark = _circle(
      energyAccents[energy] ?? mood.quiet,
      ring: ring,
      child: energy == null
          ? null
          : const Icon(Icons.check_rounded, size: 22, color: ink),
    );
    if (!isToday || !stamp) return mark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _circle(mood.quiet, ring: ring),
        Stamp(child: mark),
      ],
    );
  }

  Widget _circle(Color color, {Color? ring, Widget? child}) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: ring == null ? null : Border.all(color: ring, width: 3),
    ),
    child: child,
  );
}
