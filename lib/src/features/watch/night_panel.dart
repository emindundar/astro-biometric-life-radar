import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import 'night.dart';

class NightPanel extends ConsumerStatefulWidget {
  const NightPanel({super.key});

  @override
  ConsumerState<NightPanel> createState() => _NightPanelState();
}

class _NightPanelState extends ConsumerState<NightPanel> {
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref
      ..invalidate(sleepAllowedProvider)
      ..invalidate(nightProvider),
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

  String get _store => Theme.of(context).platform == TargetPlatform.iOS
      ? 'Apple Sağlık'
      : 'Health Connect';

  Future<void> _turnOn() async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Uykunu okuyayım mı?'),
        content: Text(
          'Saatin uyku saatlerini $_store uygulamasına yazar, ben de oradan '
          'okurum. Sabah sen moralini söyleyince '
          'boncuğu ikisine bakıp yerine koyarım.\n\n'
          'Uykun kaydedilmez, telefonundan çıkmaz, reklamda kullanılmaz. '
          'İstediğin an buradan kapatırsın.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kabul ediyorum'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (await ref.read(readsSleepProvider.notifier).turnOn()) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Uykunu okumama izin çıkmadı. İzni $_store ayarlarından '
          'açabilirsin.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(mayReadSleepProvider).value != true) {
      return const SizedBox.shrink();
    }
    final on =
        ref.watch(readsSleepProvider) &&
        ref.watch(sleepAllowedProvider).value != false;
    final night = on
        ? ref.watch(nightProvider(dayKey(ref.read(clockProvider)())))
        : null;
    final mood = Mood.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      'Sağlık verilerime eriş',
                      style: Theme.of(context).textTheme.titleLarge,
                      textScaler: headingScaler(context),
                    ),
                  ),
                  Switch(
                    value: on,
                    activeThumbColor: ink,
                    activeTrackColor: energyAccents.values.elementAt(1),
                    inactiveThumbColor: mood.text,
                    inactiveTrackColor: mood.quiet,
                    onChanged: (on) => on
                        ? _turnOn()
                        : ref.read(readsSleepProvider.notifier).turnOff(),
                  ),
                ],
              ),
            ),
            Text(switch (night) {
              null =>
                'Akıllı saatin varsa uykunu $_store uygulamasından okurum. '
                    'Başka hiçbir veriye bakmam.',
              AsyncValue(isLoading: true) => 'Uykuna bakıyorum...',
              AsyncValue(value: final night?) =>
                night.hint == null
                    ? 'Son uykun: ${night.length}. Seni tanımam için birkaç '
                          'gece daha gerek.'
                    : 'Son uykun: ${night.length}.',
              _ =>
                'Dün gece için yeterli uyku kaydı göremiyorum. Saatin uykunu '
                    '$_store içine yazmıyor olabilir ya da izin kapalıdır.',
            }),
          ],
        ),
      ),
    );
  }
}
