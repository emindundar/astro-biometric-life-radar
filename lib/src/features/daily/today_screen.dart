import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/reminder.dart';
import '../../core/wrist.dart';
import '../../ui/confetti.dart';
import '../../ui/sections.dart';
import '../../ui/explain.dart';
import '../../ui/toy.dart';
import '../../ui/voice.dart';
import '../chart/natal_chart.dart';
import '../mail/letter.dart';
import '../mail/mail_panel.dart';
import '../mail/mail_screen.dart';
import '../log/log_section.dart';
import '../month/month.dart';
import '../pocket/pocket.dart';
import '../pocket/pocket_screen.dart';
import '../profile/birth_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/reminder_panel.dart';
import '../sleep/bedtime.dart';
import '../sleep/sleep_panel.dart';
import '../sleep/sleep_screen.dart';
import '../stars/natal.dart';
import '../stars/reading.dart';
import '../stars/reading_view.dart';
import '../stars/sign_section.dart';
import '../stars/terms.dart';
import '../two/two_screen.dart';
import '../watch/night.dart';
import '../weather/weather.dart';
import '../sky/sky_light.dart';
import '../sky/sky_now.dart';
import '../sky/sky_screen.dart';
import 'daily_card.dart';
import 'hoop_picker.dart';
import 'occasion.dart';
import 'sling_card.dart';
import 'stamp.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late DateTime _today = ref.read(clockProvider)();

  late final _lifecycle = AppLifecycleListener(
    onHide: () => _left = ref.read(clockProvider)(),
    onResume: () {
      final now = ref.read(clockProvider)();
      final sameNight = isBedtime(now) && nightOf(now) == nightOf(_today);
      if (!sameNight) {
        Navigator.of(
          context,
        ).popUntil((route) => route.settings.name != SleepScreen.route);
      }
      if (_dayChanged) {
        Navigator.of(context).popUntil(
          (route) =>
              route.isFirst ||
              (route is PopupRoute && route.settings.name != meaningRoute) ||
              route.settings.name == BirthScreen.route ||
              route.settings.name == PocketScreen.route ||
              route.settings.name == TwoScreen.route ||
              route.settings.name == MailScreen.route ||
              route.settings.name == SleepScreen.route,
        );
        ref.read(sectionProvider.notifier).go(Section.today);
        _startDay();
      } else {
        final left = _left;
        _left = null;
        setState(() {
          _today = now;
          if (left != null && now.difference(left).inMinutes >= 60) {
            _dropChange();
          }
        });
      }
      _awaitMidnight();
      ref.read(appStateProvider.notifier).takePick();
      ref.invalidate(nightProvider);
      ref.read(placeProvider.notifier).lookAgain();
      refreshWeather(ref);
      ref.read(wristSyncProvider.notifier).meet();
      ref.read(reminderProvider.notifier).plan();
    },
  );

  DateTime? _left;

  void _dropChange() {
    final answered =
        ref.read(appStateProvider).days[dayKey(_today)]?.matched != null;
    if (!answered || !_changing && _repicked == null) return;
    _changing = false;
    _repicked = null;
    _picked = null;
    _step = 0;
  }

  bool get _untouched =>
      !_changing &&
      _repicked == null &&
      _picked == null &&
      _mood == null &&
      _step == 0;

  late final Timer _minute = Timer.periodic(const Duration(minutes: 1), (_) {
    if (_untouched) ref.read(appStateProvider.notifier).takePick();
  });

  Timer? _midnight;

  void _awaitMidnight() {
    final now = ref.read(clockProvider)();
    _midnight?.cancel();
    _midnight = Timer(
      _dayChanged
          ? const Duration(minutes: 1)
          : DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        final read = ref.read(appStateProvider).days[dayKey(_today)];
        final isIdle =
            !_changing &&
            _repicked == null &&
            (_untouched || read?.matched != null) &&
            (ModalRoute.of(context)?.isCurrent ?? false);
        if (_dayChanged && isIdle) _startDay();
        _awaitMidnight();
      },
    );
  }

  bool get _falls {
    final now = ref.read(clockProvider)();
    final sky = ref.watch(forecastProvider).value?.fallingAt(now);
    return sky == Sky.rain || sky == Sky.snow;
  }

  bool get _dayChanged => dayKey(ref.read(clockProvider)()) != dayKey(_today);

  void _startDay() => setState(() {
    _today = ref.read(clockProvider)();
    _changing = false;
    _picked = null;
    _mood = null;
    _slept = null;
    _repicked = null;
    _answeredAt = null;
    _step = 0;
  });

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _awaitMidnight();
    _minute;
    ref.read(appStateProvider.notifier).takePick();
    ref.read(placeProvider.notifier).lookAgain();
    ref.read(reminderProvider.notifier).plan();
  }

  @override
  void dispose() {
    _minute.cancel();
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  bool _changing = false;

  Energy? _repicked;

  Energy? _picked;

  Energy? _mood;

  Energy? _slept;

  int _step = 0;

  DateTime? _answeredAt;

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
      _changing = true;
    });
  }

  void _confirm(Energy picked) {
    if (_dayChanged && _picked == null) return _startDay();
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
    ref.watch(sleptProvider);
    ref.listen(
      appStateProvider.select((state) => state.days[dayKey(_today)]?.energy),
      (_, _) => _step = 0,
    );
    final chart = state.chart;
    if (chart == null) return const SizedBox.shrink();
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

  static const _thanks = 'Dün gece beni ne güzel uyuttun!';

  bool get _asleep =>
      ref.watch(sleptProvider) != null &&
      ref.read(sleptProvider.notifier).isAsleep(_today);

  bool get _thankful =>
      ref.watch(sleptProvider) != null &&
      ref.read(sleptProvider.notifier).sleptLastNight(_today);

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

  bool get _hasMet => ref
      .read(appStateProvider)
      .days
      .entries
      .any((day) => day.value.matched != null || day.key != dayKey(_today));

  Widget _question(BuildContext context, bool answered) {
    final text = Theme.of(context).textTheme;
    final special = _occasion;
    final looked = answered || _changing || special != null || _today.hour < 5
        ? null
        : ref.watch(nightProvider(dayKey(_today)));
    final night = looked?.value;
    final asksMood =
        !answered &&
        !_changing &&
        special == null &&
        _today.hour >= 5 &&
        _today.hour < 12 &&
        (!ref.watch(readsSleepProvider) || looked?.isLoading == false) &&
        ref.read(appStateProvider).days.isNotEmpty;
    final mood = asksMood ? _mood : null;
    final slept = night == null ? _slept : night.hint;
    final asksNight = mood != null && night == null;
    final picked = _picked ?? beadFor(mood: mood, slept: slept);
    final today = {for (final a in archetypesFor(_today)) a.energy: a};
    final sky = _sky;
    final greeted = ref.read(appStateProvider).days.isEmpty ? null : sky;
    final asleep = _asleep;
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
    final title =
        (bigText ? null : special?.title) ??
        (greeted != null && asleep ? 'Pilo uyuyor' : null) ??
        greeted?.greeting ??
        'Çemberi sen çevir';
    final lines = [
      line(
        title,
        special?.words ??
            (night == null
                ? null
                : '${_thankful ? '$_thanks ' : ''}${night.words}') ??
            (greeted != null && _thankful ? _thanks : null) ??
            (greeted != null && asleep
                ? 'Boncuğu kaydır, kartın sessizce gelsin.'
                : null) ??
            greeted?.words ??
            'Boncuğu kaydır, kartın ona göre gelsin.',
      ),
      for (final energy in Energy.values)
        line(today[energy]!.name, today[energy]!.meaning),
      if (asksMood)
        for (final words in [...moodWords.values, ...sleptWords.values])
          line(title, words),
    ];
    final shown = switch ((_picked, mood, asksNight ? _slept : null)) {
      (final chosen?, _, _) => chosen.index + 1,
      (_, _?, final night?) => 2 * Energy.values.length + night.index + 1,
      (_, final mood?, _) => Energy.values.length + mood.index + 1,
      _ => 0,
    };
    final words = Semantics(
      liveRegion: true,
      child: bigText
          ? lines[shown]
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
      trailing: const SettingsButton(),
      bar: answered || !_hasMet ? null : const SectionBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              bigText && _picked == null && special != null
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
                beat: picked,
                child: Pilo(
                  picked?.name ?? special?.pose ?? (asleep ? 'sleep' : 'hello'),
                  size: _sceneSize * (asksMood ? 0.56 : 1),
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
          if (asksMood) ...[
            const SizedBox(height: 12),
            Text(
              asksNight ? 'Nasıl uyudun?' : 'Moralin nasıl?',
              textAlign: TextAlign.center,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final MapEntry(key: energy, value: label)
                    in (asksNight ? sleptLabels : moodLabels).entries)
                  ChoiceChip(
                    label: Text(label),
                    selected: (asksNight ? _slept : mood) == energy,
                    showCheckmark: false,
                    backgroundColor: Mood.of(context).panel,
                    selectedColor: Mood.of(context).text,
                    labelStyle: TextStyle(
                      color: (asksNight ? _slept : mood) == energy
                          ? Mood.of(context).panel
                          : Mood.of(context).text,
                    ),
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() {
                      if (asksNight) {
                        _slept = energy;
                      } else {
                        _mood = energy;
                      }
                      _picked = null;
                    }),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        PushButton.text(
          picked == null ? 'Enerjini seç' : 'Kartımı hazırla',
          onPressed: picked == null ? null : () => _confirm(picked),
        ),
        if (ref.watch(lettersProvider).arrived(_today) != null)
          TextButton(
            onPressed: () => openMail(context),
            child: const Text('Ay\'dan mektubun var!'),
          ),
      ],
    );
  }

  double get _sceneSize =>
      (MediaQuery.sizeOf(context).height * 0.27 / _textScale).clamp(110, 240);

  double get _textScale => MediaQuery.textScalerOf(context).scale(10) / 10;

  Widget _cardStep(BuildContext context, DailyCard card, Energy energy) {
    final text = Theme.of(context).textTheme;
    Widget scene(String art, String title, String detail, BirthData birth) =>
        Column(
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
            Ask(
              detail,
              houseTold(birth),
              isHeader: false,
              isCentered: true,
              style: text.titleMedium,
            ),
          ],
        );
    void answer(bool matched) {
      if (!_dayChanged) _today = ref.read(clockProvider)();
      _answeredAt = _today;
      say(matched ? Sound.yes : Sound.hmm);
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
        scene(
          houseArt(card.house),
          'Günün konusu: ${card.topic}',
          card.sky,
          ref.read(appStateProvider).birth!,
        ),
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
    final jobs = ref.watch(pocketProvider);
    final doneToday = jobs.any((job) => job.done == dayKey(_today));
    final asleep = _asleep;
    final job = doneToday ? null : jobsFor(jobs, entry.energy).firstOrNull;
    final natal = ref.watch(natalProvider);
    final hasMail = ref.watch(lettersProvider).arrived(_today) != null;
    final large = _textScale >= 1.3;
    return StepScreen(
      step: 'summary',
      energy: entry.energy,
      title: _date,
      trailing: const SettingsButton(),
      bar: const SectionBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (sky != null) Positioned.fill(child: SkyLight(sky)),
              Pilo(
                asleep
                    ? 'sleep'
                    : _justAnswered
                    ? (_occasion?.isParty ?? false)
                          ? 'party'
                          : 'cheer'
                    : job != null
                    ? 'give'
                    : _falls
                    ? 'umbrella'
                    : entry.energy.name,
                size: _sceneSize,
              ),
            ],
          ),
          Semantics(
            header: true,
            child: Text(
              asleep
                  ? 'Pilo uyuyor'
                  : _justAnswered || sky == null
                  ? 'Yarın görüşürüz!'
                  : sky.greeting,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
              textScaler: headingScaler(context),
            ),
          ),
          Text(
            asleep
                ? 'İyi geceler! Sabah görüşürüz.'
                : !_justAnswered && sky != null
                ? _thankful
                      ? _thanks
                      : sky.words
                : [
                    'Cevabını not aldım.',
                    if (natal != null &&
                        !_dayChanged &&
                        ref.read(clockProvider)().hour >= 5)
                      Reading(
                        natal,
                        DateUtils.addDaysToDate(_today, 1),
                      ).onTheEve,
                  ].join(' '),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (hasMail) ...[
            const Pop(order: 1, child: MailPanel()),
            const SizedBox(height: 12),
          ] else if (isBedtime(_today) && !asleep) ...[
            const Pop(order: 1, child: SleepPanel()),
            const SizedBox(height: 12),
          ],
          if (natal != null)
            Pop(
              order: 1,
              child: _ReadingTeaser(Reading(natal, _today), large: large),
            ),
          const SizedBox(height: 16),
          _advice(card, entry, large),
          if (job != null)
            SideNote(
              'h06',
              'Cebimde sana uyan bir iş var',
              job.text,
              action: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => _openLog(0),
                child: const Text('İşlerime bak'),
              ),
            ),
          const SizedBox(height: 8),
          _Week(
            today: _today,
            days: days,
            stamp: _justAnswered,
            onTap: () => _openLog(1),
          ),
          if (_justAnswered) ...[
            const SizedBox(height: 16),
            Pop(order: 2, child: SkyPanel(days: days, isNew: true)),
          ],
          if (days.length > 1) const ReminderOffer(),
        ],
      ),
    );
  }

  void _openLog(int page) {
    ref.read(logPageProvider.notifier).turn(page);
    ref.read(sectionProvider.notifier).go(Section.log);
  }

  Widget _advice(DailyCard card, DayEntry entry, bool large) {
    final text = Theme.of(context).textTheme;
    return SideNote(
      houseArt(card.house),
      card.headline,
      entry.advice ?? card.advice,
      picture: Art(houseArt(card.house), size: large ? 110 : 96),
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Ask(
            card.sky,
            houseTold(ref.read(appStateProvider).birth!),
            isHeader: false,
            style: text.bodySmall,
          ),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => _pickAgain(entry.energy),
            child: const Text('Seçimimi değiştir'),
          ),
        ],
      ),
    );
  }
}

class _ReadingTeaser extends ConsumerWidget {
  const _ReadingTeaser(this.reading, {required this.large});

  final Reading reading;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final sign = reading.natal.sun;
    final weather = ref.watch(weatherProvider).value;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(sign == null ? 'Bugünkü yorumun' : '$sign, bugün'),
        Semantics(
          header: true,
          child: Text(
            reading.title,
            style: text.headlineSmall,
            textScaler: headingScaler(context),
          ),
        ),
      ],
    );
    final toy = sign == null
        ? const Art('star', size: 84)
        : SignToy(sign, size: 84);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (large) ...[
            Center(child: toy),
            words,
          ] else
            Row(
              spacing: 12,
              children: [
                toy,
                Expanded(child: words),
              ],
            ),
          Text(reading.text),
          if (weather != null)
            Row(
              spacing: 8,
              children: [
                Art(skyArt[weather.sky]!, size: 40),
                Expanded(child: Text(weather.words, style: text.bodySmall)),
              ],
            ),
          const SizedBox(height: 2),
          PushButton.text(
            'Yorumumun tamamı',
            onPressed: () {
              ref.read(signPageProvider.notifier).turn(0);
              ref.read(sectionProvider.notifier).go(Section.sign);
            },
          ),
        ],
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({
    required this.today,
    required this.days,
    required this.stamp,
    required this.onTap,
  });

  final DateTime today;
  final Map<String, DayEntry> days;

  final bool stamp;
  final VoidCallback onTap;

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
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          spacing: 10,
          children: [
            Text(
              'Bu hafta $met gün buluştuk',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
              textScaler: headingScaler(context),
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final (i, day) in week.indexed)
                    Expanded(
                      child: Column(
                        spacing: 4,
                        children: [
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
