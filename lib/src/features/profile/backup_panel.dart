import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/backup.dart';
import '../../ui/toy.dart';

/// Takes everything out as one file, and brings it back.
class BackupPanel extends ConsumerWidget {
  const BackupPanel({super.key});

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    final day = dayKey(ref.read(clockProvider)());
    try {
      final sent = await ref.read(saveFileProvider)(
        ref.read(backupProvider).write(),
        'astro-yedek-$day.json',
        from,
      );
      if (sent) _say(messenger, 'Yedeğin alındı.');
    } on Exception {
      _say(messenger, 'Yedek alınamadı. Yeniden dene.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'Yıldızların kaybolmasın',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          Theme.of(context).platform == TargetPlatform.android
              ? 'Telefonunun Google yedeği açıksa ve ekran kilidin varsa '
                    'Astro\'yu yeniden kurunca bilgilerin döner. Kendi kopyanı '
                    'da alabilirsin.'
              : 'Astro\'yu silersen her şey gider. Arada bir kopyanı al.',
        ),
        PushButton.text('Yedek al', onPressed: () => _save(context, ref)),
        const Text(
          'Tek bir dosya olur, yerini sen seçersin. Dosyayı açan içindekileri '
          'okuyabilir.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15),
        ),
        TextButton(
          onPressed: () => restoreBackup(context, ref),
          child: const Text('Yedekten geri yükle'),
        ),
      ],
    ),
  );
}

/// Asks for the file, and before anything here is replaced.
Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  // Read now: a restored birth takes the first screen, and [ref], away.
  final backup = ref.read(backupProvider);
  final hasData = ref.read(appStateProvider).birth != null;
  try {
    final bytes = await ref.read(openFileProvider)();
    if (bytes == null || !context.mounted) return;
    if (hasData) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Yedek yüklensin mi?'),
          content: const Text(
            'Bu telefondaki yıldızların, işlerin ve İkiniz\'e eklediklerin '
            'silinir, yerine yedektekiler gelir. Geri alınamaz.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yükle'),
            ),
          ],
        ),
      );
      if (sure != true || !context.mounted) return;
    }
    await backup.restore(bytes);
    navigator.popUntil((route) => route.isFirst);
    _say(messenger, 'Hoş geldin! Her şey yerinde.');
  } on FormatException {
    _say(messenger, 'Bu dosya bir Astro yedeği değil ya da bozulmuş.');
  } on Exception {
    _say(messenger, 'Dosya açılamadı. Yeniden dene.');
  }
}

void _say(ScaffoldMessengerState messenger, String words) =>
    messenger.showSnackBar(SnackBar(content: Text(words)));
