import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sync.dart';
import '../../ui/toy.dart';
import 'backup_panel.dart';

class SyncPanel extends ConsumerWidget {
  const SyncPanel({super.key});

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eşitleme dursun mu?'),
        content: const Text(
          'Bu telefondaki bilgiler ve Google Drive\'ındaki kopya yerinde kalır. '
          'Yeni cevapların artık oraya gitmez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Durdur'),
          ),
        ],
      ),
    );
    if (sure == true) await ref.read(syncProvider.notifier).leave();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncProvider);
    final connected = ref.read(syncProvider.notifier).isConnected;
    final words = switch (state) {
      SyncState.off =>
        'Google Drive\'ına bağlan: telefonun değişse de yıldızların gelir. '
            'Kopya senin hesabında durur, biz göremeyiz.',
      SyncState.working => 'Eşitleniyor...',
      SyncState.done => 'Yıldızların Google Drive\'ında güvende.',
      SyncState.away =>
        connected
            ? 'Şu an ulaşamadım. Bağlantı gelince kendim denerim.'
            : 'Google\'a ulaşamadım. Biraz sonra yeniden dene.',
      SyncState.denied =>
        'Google Drive izni yok. Yeniden bağlanıp kutuyu işaretle.',
      SyncState.full => 'Google Drive\'ında yer kalmamış. Yer açınca denerim.',
      SyncState.unreadable =>
        'Drive\'daki kopyayı okuyamadım. Astro\'yu güncelle, sonra yeniden dene.',
      SyncState.erased =>
        'Başka telefonunda her şeyi sildin, eşitleme durdu. Bu telefondakiler '
            'duruyor.',
    };
    final ask = !connected || state == SyncState.denied;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Yıldızların kaybolmasın',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Semantics(liveRegion: true, child: Text(words)),
          if (ask)
            PushButton.text(
              'Google ile devam et',
              onPressed: state == SyncState.working
                  ? null
                  : () => ref.read(syncProvider.notifier).connect(),
            ),
          if (connected)
            TextButton(
              onPressed: () => _leave(context, ref),
              child: const Text('Eşitlemeyi durdur'),
            ),
          const BackupLinks(),
        ],
      ),
    );
  }
}
