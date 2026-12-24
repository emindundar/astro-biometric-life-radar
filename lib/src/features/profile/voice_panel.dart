import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../../ui/voice.dart';

class VoicePanel extends ConsumerWidget {
  const VoicePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mood = Mood.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    'Pilo\'nun sesi',
                    style: Theme.of(context).textTheme.titleLarge,
                    textScaler: headingScaler(context),
                  ),
                ),
                Switch(
                  value: ref.watch(voiceProvider),
                  activeThumbColor: ink,
                  activeTrackColor: energyAccents.values.elementAt(1),
                  inactiveThumbColor: mood.text,
                  inactiveTrackColor: mood.quiet,
                  onChanged: (on) =>
                      ref.read(voiceProvider.notifier).turn(on: on),
                ),
              ],
            ),
          ),
          const Text(
            'Dokununca ses çıkarır. Telefonun sessizdeyse o da susar.',
          ),
        ],
      ),
    );
  }
}
