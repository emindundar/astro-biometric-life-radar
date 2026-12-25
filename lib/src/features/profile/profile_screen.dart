import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../../core/sync.dart';
import '../../ui/toy.dart';
import '../chart/chart_tiles.dart';
import '../sky/birth_sky_screen.dart';
import '../stars/sign_screen.dart';
import '../watch/night_panel.dart';
import 'birth_screen.dart';
import 'look_picker.dart';
import 'privacy_screen.dart';
import 'reminder_panel.dart';
import 'sync_panel.dart';
import 'voice_panel.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bütün bilgilerin silinsin mi?'),
        content: const Text(
          'Doğum bilgin, günlük cevapların, Pilo\'nun cebindeki işler, mektupların ve İkiniz\'e eklediklerin bu telefondan ve eşitleme açıksa Google Drive\'ından silinir. '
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
    if (!await _emptyCloud(context, ref) || !context.mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
    await ref.read(appStateProvider.notifier).deleteEverything();
  }

  Future<bool> _emptyCloud(BuildContext context, WidgetRef ref) async {
    final sync = ref.read(syncProvider.notifier);
    try {
      await sync.erase();
      return true;
    } on Exception catch (_) {}
    if (!context.mounted) return false;
    final anyway = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Drive\'daki kopya silinemedi'),
        content: const Text(
          'Google Drive\'daki kopyana ulaşamadım. Biraz sonra yeniden dene ya da '
          'yalnızca bu telefondakileri sil; o zaman Drive\'daki kopya kalır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Sonra denerim'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yalnızca telefondan sil'),
          ),
        ],
      ),
    );
    if (anyway != true) return false;
    await sync.forget();
    return true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(appStateProvider.select((s) => s.chart));
    if (chart == null) return const SizedBox.shrink();
    final erasing = ref.watch(syncProvider) == SyncState.erasing;
    return Scaffold(
      backgroundColor: Mood.of(context).sky,
      appBar: AppBar(
        backgroundColor: Mood.of(context).sky,
        scrolledUnderElevation: 0,
        title: const Text('Haritam'),
        leading: IconButton(
          tooltip: 'Geri',
          icon: const Icon(Icons.arrow_back_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BirthSkyPanel(ref.read(appStateProvider).birth!),
              const SizedBox(height: 12),
              ChartTiles(chart),
              const SizedBox(height: 12),
              PushButton.text(
                'Burcumu yakından tanı',
                second: true,
                onPressed: () => openSign(context),
              ),
              const SizedBox(height: 24),
              const ReminderPanel(),
              const SizedBox(height: 12),
              const NightPanel(),
              const VoicePanel(),
              const SizedBox(height: 12),
              const LookPicker(),
              const SizedBox(height: 12),
              const SyncPanel(),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      'Pilo ana ekranda',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Burç yorumun uygulamayı açmadan da görünsün. Ana ekranda '
                      'boş bir yere basılı tut, '
                      '${Theme.of(context).platform == TargetPlatform.iOS ? 'araç takımı ekle' : 'widget\'lara gir'}, '
                      'Astro\'yu seç.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PushButton.text(
                'Doğum bilgimi düzelt',
                second: true,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: BirthScreen.route),
                    builder: (_) => const BirthScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: erasing ? null : () => _delete(context, ref),
                child: Text(erasing ? 'Siliniyor...' : 'Bütün bilgilerimi sil'),
              ),
              const SizedBox(height: 32),
              Text(
                'Bilmen gerekenler',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Astro eğlence ve kendine zaman ayırman içindir. Astroloji '
                'bilimsel bir yöntem değildir; kartlar tıbbi, psikolojik, hukuki '
                'ya da finansal tavsiye yerine geçmez.\n\n'
                'Zor bir dönemden geçiyorsan güvendiğin biriyle ya da bir '
                'uzmanla konuş. Acil durumda 112\'yi ara.\n\n'
                'Kartları yapay zekâ anlık yazmaz; hepsi önceden hazırlanmıştır. '
                'Bilgilerin bize gönderilmez.',
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyScreen(),
                    ),
                  ),
                  child: const Text('Gizlilik'),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => showLicensePage(context: context),
                  child: const Text('Lisanslar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
