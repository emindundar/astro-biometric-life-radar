import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import 'people.dart';
import 'two.dart';
import 'two_screen.dart';

/// Something small for someone close, a different person each day.
class TwoPanel extends ConsumerWidget {
  const TwoPanel({super.key, required this.today});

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
        'İkiniz',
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
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: TwoScreen.route),
            builder: (_) => TwoScreen(person: two?.person),
          ),
        ),
        child: Panel(
          child: Flex(
            direction: large ? Axis.vertical : Axis.horizontal,
            spacing: 12,
            children: [
              const Art('duo', size: 104),
              Flexible(
                flex: large ? 0 : 1,
                fit: large ? FlexFit.loose : FlexFit.tight,
                child: Column(
                  crossAxisAlignment: large
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      textAlign: large ? TextAlign.center : null,
                      style: Theme.of(context).textTheme.titleLarge,
                      textScaler: headingScaler(context),
                    ),
                    Text(words, textAlign: large ? TextAlign.center : null),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 12000 as 12.000.
String countOf(BuildContext context, int count) =>
    MaterialLocalizations.of(context).formatDecimal(count);
