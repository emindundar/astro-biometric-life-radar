import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import 'birth_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bütün bilgilerin silinsin mi?'),
        content: const Text(
          'Doğum bilgin ve günlük cevapların bu telefondan silinir. '
          'Geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
    await ref.read(appStateProvider.notifier).deleteEverything();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(appStateProvider.select((s) => s.chart));
    if (chart == null) return const SizedBox.shrink();
    final rising = chart.risingSign;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Haritam')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            for (final (label, value) in [
              ('Güneş', chart.sunSign),
              (
                'Ay',
                rising == null
                    ? '${chart.moonSign} (yaklaşık)'
                    : chart.moonSign,
              ),
              ('Yükselen', rising ?? 'Doğum saati gerekli'),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label),
                trailing: Text(value, style: text.titleMedium),
              ),
            const Divider(height: 32),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Doğum bilgimi düzelt'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const BirthScreen()),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_outline),
              title: const Text('Bütün bilgilerimi sil'),
              onTap: () => _delete(context, ref),
            ),
            const Divider(height: 32),
            Text('Bilmen gerekenler', style: text.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Astro eğlence ve kendine zaman ayırman içindir. Astroloji '
              'bilimsel bir yöntem değildir; kartlar tıbbi, psikolojik, hukuki '
              'ya da finansal tavsiye yerine geçmez.\n\n'
              'Zor bir dönemden geçiyorsan güvendiğin biriyle ya da bir '
              'uzmanla konuş. Acil durumda 112\'yi ara.\n\n'
              'Kartları yapay zekâ anlık yazmaz; hepsi önceden hazırlanmıştır. '
              'Bilgilerin telefonundan çıkmaz.',
            ),
          ],
        ),
      ),
    );
  }
}
