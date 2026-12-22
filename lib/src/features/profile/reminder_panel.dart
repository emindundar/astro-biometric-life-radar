import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/reminder.dart';
import '../../ui/toy.dart';

/// Turns the reminder on, and says so when the phone does not allow it.
Future<void> turnReminderOn(
  BuildContext context,
  WidgetRef ref, [
  int minutes = ReminderNotifier.usual,
]) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await ref.read(reminderProvider.notifier).turnOn(minutes)) return;
  messenger.showSnackBar(
    const SnackBar(
      content: Text(
        'Telefonun bildirime izin vermiyor. '
        'Ayarlar\'da Astro için bildirimleri açabilirsin.',
      ),
    ),
  );
}

/// The setting: on or off, and when.
class ReminderPanel extends ConsumerWidget {
  const ReminderPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minutes = ref.watch(reminderProvider);
    final mood = Mood.of(context);
    final time = minutes == null
        ? null
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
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
                    'Sabah hatırlatması',
                    style: Theme.of(context).textTheme.titleLarge,
                    textScaler: headingScaler(context),
                  ),
                ),
                Switch(
                  value: minutes != null,
                  activeThumbColor: ink,
                  activeTrackColor: energyAccents.values.elementAt(1),
                  inactiveThumbColor: mood.text,
                  inactiveTrackColor: mood.quiet,
                  onChanged: (on) => on
                      ? turnReminderOn(context, ref)
                      : ref.read(reminderProvider.notifier).turnOff(),
                ),
              ],
            ),
          ),
          if (time == null)
            const Text('Kartın hazır olunca Pilo haber verir.')
          else
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (picked == null || !context.mounted) return;
                await turnReminderOn(
                  context,
                  ref,
                  picked.hour * 60 + picked.minute,
                );
              },
              child: Text(
                'Her gün ${MaterialLocalizations.of(context).formatTimeOfDay(time, alwaysUse24HourFormat: true)}',
              ),
            ),
        ],
      ),
    );
  }
}

/// Offered once, when the user has come back for a second day.
class ReminderOffer extends ConsumerStatefulWidget {
  const ReminderOffer({super.key});

  @override
  ConsumerState<ReminderOffer> createState() => _ReminderOfferState();
}

class _ReminderOfferState extends ConsumerState<ReminderOffer> {
  late bool _open = !ref.read(reminderProvider.notifier).offered;

  @override
  Widget build(BuildContext context) {
    if (!_open) return const SizedBox.shrink();
    return Panel(
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Yarın sabah haber vereyim mi?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text(
            'Her gün 08.30. Saati "Haritam"dan değiştirebilirsin.',
            textAlign: TextAlign.center,
          ),
          PushButton.text(
            'Haber ver',
            onPressed: () {
              setState(() => _open = false);
              turnReminderOn(context, ref);
            },
          ),
          TextButton(
            onPressed: () {
              setState(() => _open = false);
              ref.read(reminderProvider.notifier).markOffered();
            },
            child: const Text('Gerek yok'),
          ),
        ],
      ),
    );
  }
}
