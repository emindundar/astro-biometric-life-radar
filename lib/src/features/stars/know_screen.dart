import 'package:material_ui/material_ui.dart';

import '../../ui/sections.dart';
import '../../ui/toy.dart';
import 'glossary_screen.dart';

const knownWords = [
  (
    art: 'scope',
    title: 'Bunu hesaplıyoruz',
    text:
        'Gezegenlerin yerini, açıların gününü, dolunayı, retroyu ve tutulmayı. '
        'Bu astronomi: geçmiş için de gelecek için de aynı hesap. Tarihler bazen '
        'bir gün kayabilir.',
  ),
  (
    art: 'book',
    title: 'Bu bir gelenek',
    text:
        '"Venüs sevgiyi anlatır" gibi sözler astrolojinin binlerce yıllık dili. '
        'Bilim, gezegenlerin insanın hayatını etkilediğini göstermedi. Bu dil '
        'kendine bakmak ve eğlenmek için.',
  ),
  (
    art: 'cloud',
    title: 'Bunu kimse bilemez',
    text:
        'Yarın ne yaşayacağını. O yüzden ileri bir güne gittiğinde sana olacak '
        'olanı değil, gökyüzünün nerede duracağını gösteririz.',
  ),
];

class KnowScreen extends StatelessWidget {
  const KnowScreen({super.key});

  @override
  Widget build(BuildContext context) => StepScreen(
    step: 'know',
    title: 'Nereden biliyoruz?',
    onBack: () => Navigator.pop(context),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const PiloSays('Açık konuşalım', pose: 'give'),
        for (final (:art, :title, :text) in knownWords)
          SideNote(art, title, text),
        const GlossaryButton(),
      ],
    ),
  );
}

class KnowButton extends StatelessWidget {
  const KnowButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const KnowScreen()),
    ),
    child: const Text('Nereden biliyoruz?'),
  );
}
