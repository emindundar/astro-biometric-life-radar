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

String mailNews(List<Letter> letters, DateTime now) {
  final away = letters.away(now);
  return letters.arrived(now) != null
      ? 'Mektubun geri geldi.'
      : away != null
      ? 'Mektubun Ay\'da. ${daysLeft(now, away)}'
      : 'Kendine yaz, dolunayda geri gelsin.';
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
