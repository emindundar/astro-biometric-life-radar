import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../profile/profile_screen.dart';
import 'daily_card.dart';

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
      final now = ref.read(clockProvider)();
      if (dayKey(now) == dayKey(_today)) return;
      setState(() {
        _today = now;
        _changing = false;
        _step = 0;
      });
    },
  );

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

  /// The user wants to pick again; the old answer stays until they do.
  bool _changing = false;

  /// Which part of the card is open: energy, sky, advice.
  int _step = 0;

  void _save(DayEntry entry) {
    _changing = false;
    ref.read(appStateProvider.notifier).saveDay(_today, entry);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final chart = state.chart;
    if (chart == null) return const SizedBox.shrink();
    final entry = _changing ? null : state.days[dayKey(_today)];
    if (entry == null) {
      final answered = state.days[dayKey(_today)]?.matched != null;
      return _question(context, answered);
    }
    final card = DailyCard.forDay(chart, _today, entry.energy);
    return entry.matched == null
        ? _cardStep(context, card, entry.energy)
        : _summary(context, card, entry, state.days);
  }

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
    return StepScreen(
      step: 'question',
      color: skyBlue,
      title: _date,
      onBack: answered ? () => setState(() => _changing = false) : null,
      trailing: _profileButton,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Bugün hangisi sana yakın?',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
          const Text(
            'Seçimin enerjini anlatır, kartın ona göre hazırlanır.',
            textAlign: TextAlign.center,
          ),
          for (final (i, archetype) in archetypesFor(_today).indexed)
            Pop(
              order: i + 1,
              child: PushButton(
                color: energyColors[archetype.energy]!,
                onPressed: () {
                  _today = ref.read(
                    clockProvider,
                  )(); // midnight may have passed
                  _step = 0;
                  _save(DayEntry(archetype.energy));
                },
                child: Row(
                  spacing: 8,
                  children: [
                    Art(archetype.energy.name, size: 112),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(archetype.name, style: text.titleLarge),
                          Text(archetype.meaning, style: text.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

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
    void answer(bool matched) => _save(DayEntry(energy, matched));

    final (body, actions) = switch (_step) {
      0 => (
        scene(
          energy.name,
          card.headline,
          'Bugünün temposu belli. Sırada günün konusu var.',
        ),
        [
          PushButton.text(
            'Günün konusunu aç',
            onPressed: () => setState(() => _step = 1),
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
            Pop(child: Art(energy.name, size: 225)),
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
          PushButton.text(
            'Uygun',
            color: Colors.white,
            onPressed: () => answer(true),
          ),
          PushButton.text(
            'Bana göre değil',
            color: Colors.white,
            onPressed: () => answer(false),
          ),
        ],
      ),
    };
    return StepScreen(
      step: _step,
      color: energyColors[energy]!,
      progress: (_step + 1) / 4,
      decor: _step < 2,
      onBack: () => setState(() => _step == 0 ? _changing = true : _step--),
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
    return StepScreen(
      step: 'summary',
      color: energyColors[entry.energy]!,
      title: _date,
      trailing: _profileButton,
      body: Column(
        spacing: 12,
        children: [
          PiloSays(
            'Yarın görüşürüz!',
            pose: entry.energy.name,
            detail: entry.matched!
                ? 'Cevabını not aldım.'
                : 'Not aldım. Yarın yeni bir kart var.',
          ),
          Pop(
            order: 1,
            child: _Week(today: _today, days: days),
          ),
          Pop(
            order: 2,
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
            onPressed: () => setState(() => _changing = true),
            child: const Text('Seçimimi değiştir'),
          ),
        ],
      ),
    );
  }
}

/// The days of this week that have a card. Missed days are never pointed out.
class _Week extends StatelessWidget {
  const _Week({required this.today, required this.days});

  final DateTime today;
  final Map<String, DayEntry> days;

  @override
  Widget build(BuildContext context) {
    final week = [
      for (var i = 1; i <= 7; i++)
        DateTime(today.year, today.month, today.day - today.weekday + i),
    ];
    final met = week.where((d) => days.containsKey(dayKey(d))).length;
    return Panel(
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
                          child: Text(
                            const ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'][i],
                          ),
                        ),
                        _dot(days[dayKey(day)]?.energy, i + 1 == today.weekday),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(Energy? energy, bool isToday) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: energyColors[energy] ?? const Color(0xFFEFEBF4),
      border: isToday ? Border.all(color: ink, width: 3) : null,
    ),
    child: energy == null
        ? null
        : const Icon(Icons.check_rounded, size: 22, color: ink),
  );
}
