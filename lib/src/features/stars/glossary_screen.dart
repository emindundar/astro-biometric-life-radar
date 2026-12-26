import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../../ui/toy.dart';
import 'terms.dart';

class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key});

  @override
  Widget build(BuildContext context) => StepScreen(
    step: 'glossary',
    title: 'Astroloji sözlüğü',
    onBack: () => Navigator.pop(context),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const PiloSays(
          'Bu ne demek?',
          pose: 'give',
          detail: 'Bir kelimeye dokun, kısaca anlatayım.',
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final term in Term.values) ...[
                if (term.index > 0)
                  Divider(height: 1, color: Mood.of(context).quiet),
                Ask(
                  term.title,
                  term.meaning,
                  isHeader: false,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class GlossaryButton extends StatelessWidget {
  const GlossaryButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const GlossaryScreen()),
    ),
    child: const Text('Astroloji sözlüğü'),
  );
}
