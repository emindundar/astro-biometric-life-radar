import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sync.dart';
import '../../ui/toy.dart';
import 'backup_panel.dart';

class SyncPanel extends ConsumerWidget {
  const SyncPanel({super.key});

  static Future<bool> mayMerge(BuildContext context) async =>
      context.mounted &&
      await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('İkisi birleşsin mi?'),
              content: const Text(
                'Bu Google hesabında başka bir Astro kaydı var. Hesap senin '
                'değilse vazgeç. Birleştirirsen ikisi de kalır, çakışanlarda '
                'Drive\'daki geçerli olur.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Vazgeç'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Birleştir'),
                ),
              ],
            ),
          ) ==
          true;

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eşitleme dursun mu?'),
        content: const Text(
          'Bu telefondaki bilgiler ve Google Drive\'ındaki kopya yerinde kalır. '
          'Yeni cevapların artık oraya gitmez. Kopyayı da silmek istersen '
          'durdurma, "Bütün bilgilerimi sil"e dokun.',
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
    final canConnect = ref.watch(accountProvider) != null;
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
            ? 'Şu an ulaşamadım. Astro\'yu yeniden açınca denerim.'
            : 'Google\'a bağlanamadım. İstersen yeniden dene.',
      SyncState.denied =>
        'Google Drive izni yok. Yeniden bağlanıp kutuyu işaretle.',
      SyncState.full =>
        connected
            ? 'Google Drive\'ında yer kalmamış. Yer açınca denerim.'
            : 'Google Drive\'ında yer kalmamış. Yer açıp yeniden bağlan.',
      SyncState.unreadable =>
        'Drive\'daki kopyayı okuyamadım. Astro\'yu güncelle, sonra yeniden dene.',
      SyncState.erasing => 'Google Drive\'daki kopya siliniyor...',
      SyncState.erased =>
        'Başka telefonunda her şeyi sildin, eşitleme durdu. Bu telefondakiler '
            'duruyor.',
      SyncState.changed =>
        'Drive\'daki kopya bu telefonunki değil, eşitleme durdu. Başka bir '
            'hesap seçilmiş ya da kopya silinmiş olabilir.',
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
          if (canConnect) Semantics(liveRegion: true, child: Text(words)),
          if (canConnect && ask)
            PushButton.text(
              'Google ile devam et',
              onPressed: state == SyncState.working
                  ? null
                  : () => ref
                        .read(syncProvider.notifier)
                        .connect(mayMerge: () => mayMerge(context)),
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
