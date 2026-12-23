import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../mail/mail_panel.dart';
import 'calendar_screen.dart';
import 'look_up.dart';
import 'look_up_screen.dart';
import 'sky_now.dart';

class LookUpPanel extends ConsumerWidget {
  const LookUpPanel({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = cityOverhead(
      ref.watch(placeProvider),
      ref.watch(appStateProvider).birth?.city,
      now,
    );
    final names = [
      if (city != null)
        ...Overhead(now, city).visible.take(3).map((s) => s.name),
    ];
    return Material(
      color: night,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Mood.of(context).quiet),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const LookUpScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    Text(
                      'Telefonunu gökyüzüne tut',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge!.copyWith(color: Colors.white),
                      textScaler: headingScaler(context),
                    ),
                    Text(
                      city == null
                          ? 'Şu an hangi şehirdesin? Gökyüzünü birlikte bulalım.'
                          : names.isEmpty
                          ? 'Hava kararınca hangi ışık ne, birlikte bulalım.'
                          : 'Şu an ${city.name} gökyüzünde: ${names.join(', ')}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(
            height: 1,
            color: Colors.white24,
            indent: 20,
            endIndent: 20,
          ),
          NextEvent(now: now, city: city),
          const Divider(
            height: 1,
            color: Colors.white24,
            indent: 20,
            endIndent: 20,
          ),
          MailRow(now: now),
        ],
      ),
    );
  }
}
