import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'letter.dart';
import 'mail_screen.dart';

void openMail(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    settings: const RouteSettings(name: MailScreen.route),
    builder: (_) => const MailScreen(),
  ),
);

class MailRow extends ConsumerWidget {
  const MailRow({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letters = ref.watch(lettersProvider);
    final away = letters.away(now);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => openMail(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            spacing: 4,
            children: [
              Text(
                'Ay\'a mektup',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(color: Colors.white),
                textScaler: headingScaler(context),
              ),
              Text(
                letters.arrived(now) != null
                    ? 'Mektubun geri geldi.'
                    : away != null
                    ? 'Mektubun Ay\'da. ${daysLeft(now, away)}'
                    : 'Kendine yaz, dolunayda geri gelsin.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MailPanel extends StatelessWidget {
  const MailPanel({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Mood.of(context).panel,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openMail(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Art('h03', size: 110)),
              Text(
                'Ay\'dan mektubun var!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
                textScaler: headingScaler(context),
              ),
              const Text('Açmak için dokun.', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}
