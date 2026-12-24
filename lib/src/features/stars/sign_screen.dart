import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'reading.dart';
import 'reading_texts.dart';
import 'stars_screen.dart';

void openSign(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const SignScreen()),
);

class SignScreen extends ConsumerWidget {
  const SignScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final sign = natal.sun;
    final mine = signTexts[sign];
    return StarsPage(
      title: 'Burcun',
      children: [
        if (sign == null || mine == null)
          const PiloSays(
            'İki burcun sınırındasın',
            pose: 'gaze',
            detail:
                'Doğduğun gün Güneş burç değiştirmiş. Hangisinde olduğunu '
                'bilmek için doğum saatin gerekiyor.',
          )
        else ...[
          Center(child: Pop(child: SignToy(sign, size: 220))),
          Semantics(
            header: true,
            child: Text(
              '$sign burcusun',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
              textScaler: headingScaler(context),
            ),
          ),
          Text(mine.core, textAlign: TextAlign.center, style: text.titleMedium),
          _Trait('En güzel yanın', mine.gift),
          _Trait('Seni zorlayan', mine.knot),
        ],
        for (final trait in traitsOf(natal))
          _Trait(trait.title, trait.text, sign: trait.sign),
        Text(
          'Aynı burçtan iki kişi bu yüzden farklıdır: her gezegen başka bir '
          'yanını anlatır.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _Trait extends StatelessWidget {
  const _Trait(this.title, this.words, {this.sign});

  final String title, words;
  final String? sign;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(title, style: sign == null ? text.titleLarge : null),
            if (sign != null)
              Row(
                spacing: 8,
                children: [
                  Art(signArt[sign]!, size: 64),
                  Flexible(
                    child: Text(
                      sign!,
                      style: text.headlineSmall,
                      textScaler: headingScaler(context),
                    ),
                  ),
                ],
              ),
            Text(words),
          ],
        ),
      ),
    );
  }
}
