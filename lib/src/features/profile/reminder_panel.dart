import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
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
  final allowed = await ref.read(reminderProvider.notifier).turnOn(minutes);
  if (context.mounted) ref.invalidate(mayRingProvider);
  if (allowed) return;
  messenger.showSnackBar(const SnackBar(content: Text(_blocked)));
}

const _blocked =
    'Telefonun bildirime izin vermiyor. '
    'Ayarlar\'da Astro için bildirimleri açabilirsin.';

String _clock(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      alwaysUse24HourFormat: true,
    );

/// The setting: on or off, and when.
class ReminderPanel extends ConsumerStatefulWidget {
  const ReminderPanel({super.key});

  @override
  ConsumerState<ReminderPanel> createState() => _ReminderPanelState();
}

class _ReminderPanelState extends ConsumerState<ReminderPanel> {
  // The user may come back from the phone's settings.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(mayRingProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int minutes) async {
    var picked = minutes;
    final done = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Mood.of(context).panel,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 200,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  initialDateTime: DateTime(2000, 1, 1, 0, minutes),
                  onDateTimeChanged: (at) => picked = at.hour * 60 + at.minute,
                ),
              ),
              PushButton.text(
                'Tamam',
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (done != true || !mounted) return;
    await turnReminderOn(context, ref, picked);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = ref.watch(reminderProvider);
    final silenced =
        minutes != null && ref.watch(mayRingProvider).value == false;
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
                    'Hatırlatma',
                    style: Theme.of(context).textTheme.titleLarge,
                    textScaler: headingScaler(context),
                  ),
                ),
                Switch(
                  value: minutes != null && !silenced,
                  activeThumbColor: ink,
                  activeTrackColor: energyAccents.values.elementAt(1),
                  inactiveThumbColor: mood.text,
                  inactiveTrackColor: mood.quiet,
                  onChanged: (on) => on
                      ? turnReminderOn(
                          context,
                          ref,
                          minutes ?? ReminderNotifier.usual,
                        )
                      : ref.read(reminderProvider.notifier).turnOff(),
                ),
              ],
            ),
          ),
          if (silenced)
            const Text(_blocked)
          else if (minutes == null)
            const Text('Kartın hazır olunca Pilo haber verir.')
          else ...[
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => _pickTime(minutes),
              child: Text('Her gün ${_clock(context, minutes)}'),
            ),
            // Ringing on the minute takes a permission meant for alarm clocks.
            if (Theme.of(context).platform == TargetPlatform.android)
              const Text('Android bunu bir saate kadar geciktirebilir.'),
          ],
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
    if (!_open || ref.watch(reminderProvider) != null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Panel(
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Yarın sabah haber vereyim mi?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              'Her gün ${_clock(context, ReminderNotifier.usual)}. '
              'Saati "Haritam"da değişir.',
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
      ),
    );
  }
}
