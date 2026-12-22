import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../profile/profile_screen.dart';
import 'daily_card.dart';

/// The whole screen takes the colour of the day's energy.
const _colors = {
  Energy.low: Color(0xFFB9C7DB),
  Energy.mid: Color(0xFFC9D8B6),
  Energy.high: Color(0xFFF6C177),
};

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late DateTime _today = ref.read(clockProvider)();

  // Left open overnight, the app must greet the new day.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => setState(() => _today = ref.read(clockProvider)()),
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
    final background = _colors[entry?.energy];
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(MaterialLocalizations.of(context).formatMediumDate(_today)),
        actions: [
          IconButton(
            tooltip: 'Haritam',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: entry == null
              ? _question(context)
              : _card(
                  context,
                  DailyCard.forDay(chart, _today, entry.energy),
                  entry,
                ),
        ),
      ),
    );
  }

  List<Widget> _question(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return [
      Text(
        'Bugün hangisi sana yakın?',
        style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Text(
        'Seçimin enerjini anlatır, kartın ona göre hazırlanır.',
        style: text.bodyLarge,
      ),
      const SizedBox(height: 24),
      for (final archetype in archetypesFor(_today))
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Material(
            color: _colors[archetype.energy],
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              title: Text(
                archetype.name,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(archetype.meaning, style: text.bodyLarge),
              onTap: () => _save(DayEntry(archetype.energy)),
            ),
          ),
        ),
    ];
  }

  List<Widget> _card(BuildContext context, DailyCard card, DayEntry entry) {
    final text = Theme.of(context).textTheme;
    return [
      const SizedBox(height: 24),
      Text(
        card.headline,
        style: text.displayMedium?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
      const SizedBox(height: 32),
      Text(card.advice, style: text.headlineSmall),
      const SizedBox(height: 24),
      Text(card.sky, style: text.bodyLarge),
      const SizedBox(height: 40),
      if (entry.matched == null)
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _save(DayEntry(entry.energy, true)),
                child: const Text('Aynen öyle'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _save(DayEntry(entry.energy, false)),
                child: const Text('Yok ya'),
              ),
            ),
          ],
        )
      else
        Text(
          entry.matched!
              ? 'Not aldım. Yarın görüşürüz.'
              : 'Not aldım, bugün tutturamadım. Yarın görüşürüz.',
          style: text.titleMedium,
        ),
      const SizedBox(height: 16),
      Center(
        child: TextButton(
          onPressed: () => setState(() => _changing = true),
          child: const Text('Seçimimi değiştir'),
        ),
      ),
    ];
  }
}
