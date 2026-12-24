import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'sleep_screen.dart';

class SleepPanel extends StatelessWidget {
  const SleepPanel({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Mood.of(context).panel,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: SleepScreen.route),
            builder: (_) => const SleepScreen(),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Art('doze4', size: 130)),
              Text(
                'Pilo\'nun uykusu geldi',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
                textScaler: headingScaler(context),
              ),
              const Text('Uyutmak için dokun.', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}
