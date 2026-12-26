import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/backup.dart';
import '../../core/sync.dart';

class BackupLinks extends ConsumerWidget {
  const BackupLinks({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      const Text(
        'İstersen dosya olarak da saklayabilirsin. Dosyayı açan içindekileri '
        'okuyabilir.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          TextButton(
            onPressed: () => _save(context, ref),
            child: const Text('Dosyaya kaydet'),
          ),
          TextButton(
            onPressed: () => restoreBackup(context, ref),
            child: const Text('Dosyadan yükle'),
          ),
        ],
      ),
    ],
  );
}

Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final backup = ref.read(backupProvider);
  final sync = ref.read(syncProvider.notifier);
  final hasData = ref.read(appStateProvider).birth != null;
  try {
    final bytes = await ref.read(openFileProvider)();
    if (bytes == null || !context.mounted) return;
    if (hasData) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Yedek yüklensin mi?'),
          content: Text(
            'Bu telefondaki yıldızların, işlerin, mektupların, izlerin ve '
            'İkiniz\'e eklediklerin silinir, yerine yedektekiler gelir. Geri alınamaz.'
            '${sync.isConnected ? ' Google Drive eşitlemesi de durur; oradaki kopya değişmez.' : ''}',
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
    backup.check(bytes);
    await sync.forget();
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
