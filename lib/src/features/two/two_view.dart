import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import 'people.dart';
import 'two.dart';
import 'two_screen.dart';

class TwoView extends ConsumerWidget {
  const TwoView({super.key, required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birth = ref.watch(appStateProvider).birth;
    if (birth == null) return const SizedBox.shrink();
    final all = [
      for (final person in ref.watch(peopleProvider)) Two(birth, person),
    ];
    final two = all.isEmpty
        ? null
        : all.where((two) => two.isRound(today)).firstOrNull ??
              all[daysBetween(DateTime(2026), today) % all.length];
    final (title, words) = switch (two) {
      null => (
        'Yan yana iki harita',
        'Sevdiğin birinin doğum gününü ekle, haritalarınız yan yana gelsin.',
      ),
      _ when two.isRound(today) => (
        'Bugün sizin gününüz!',
        '${two.person.name} ile dünyadaki '
            '${countOf(context, two.daysTogether(today))}. ortak gününüz.',
      ),
      _ => (
        'Bugün ${two.person.name} için',
        two.gesture(today)?.text ?? 'Haritalarınıza birlikte bakın.',
      ),
    };
    void open(Person? person) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: TwoScreen.route),
        builder: (_) => TwoScreen(person: person),
      ),
    );
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const Center(child: Pop(child: Art('duo', size: 260))),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
            textScaler: headingScaler(context),
          ),
        ),
        Text(words, textAlign: TextAlign.center, style: text.titleMedium),
        const SizedBox(height: 4),
        for (final two in all)
          PushButton(
            second: true,
            onPressed: () => open(two.person),
            child: Text(switch (two.title) {
              final title? => '${two.person.name}: ${title.name}',
              null => two.person.name,
            }, textAlign: TextAlign.center),
          ),
        PushButton.text('Birini ekle', onPressed: () => open(null)),
      ],
    );
  }
}

String countOf(BuildContext context, int count) =>
    MaterialLocalizations.of(context).formatDecimal(count);
