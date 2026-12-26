import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import '../profile/birth_screen.dart';
import '../profile/profile_screen.dart';
import '../sky/birth_sky_screen.dart';
import '../time/time_view.dart';
import '../time/traces.dart';
import '../two/two_view.dart';
import 'natal.dart';
import 'reading.dart';
import 'reading_texts.dart';
import 'reading_view.dart';

const timePage = 2;

class SignPageNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void turn(int page) => state = page;
}

final signPageProvider = NotifierProvider.autoDispose<SignPageNotifier, int>(
  SignPageNotifier.new,
);

class SignSection extends ConsumerWidget {
  const SignSection({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final page = ref.watch(signPageProvider);
    return StepScreen(
      step: page,
      energy: Energy.low,
      title: 'Burcum',
      trailing: const SettingsButton(),
      bar: const SectionBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Segments(
            const ['Yorumum', 'Haritam', 'Zaman', 'İkiniz'],
            open: page,
            news: ref.watch(echoProvider(dayKey(now))) == null
                ? null
                : timePage,
            onOpen: ref.read(signPageProvider.notifier).turn,
          ),
          switch (page) {
            0 => ReadingView(natal, now: now),
            1 => _Chart(natal),
            timePage => TimeView(now: now),
            _ => TwoView(today: now),
          },
        ],
      ),
    );
  }
}

class _Chart extends StatefulWidget {
  const _Chart(this.natal);

  final Natal natal;

  @override
  State<_Chart> createState() => _ChartState();
}

class _ChartState extends State<_Chart> {
  static const _names = ['Ay', 'Yükselen', 'Merkür', 'Venüs', 'Mars'];
  static const _unknown = ['moon', 'rising', 'star', 'h07', 'bolt'];

  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final natal = widget.natal;
    final sign = natal.sun;
    final mine = signTexts[sign];
    final traits = traitsOf(natal);
    final trait = traits[_open];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (sign == null || mine == null)
          const PiloSays(
            'İki burcun sınırındasın',
            pose: 'gaze',
            detail:
                'Doğduğun gün Güneş burç değiştirmiş. Hangisinde olduğunu '
                'bilmek için doğum saatin gerekiyor.',
          )
        else ...[
          Center(child: Pop(child: SignToy(sign, size: 210))),
          Semantics(
            header: true,
            child: Text(
              '$sign burcusun',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
              textScaler: headingScaler(context),
            ),
          ),
          Text(mine.core, textAlign: TextAlign.center, style: text.titleMedium),
          SideNote('star', 'En güzel yanın', mine.gift),
          SideNote('h10', 'Seni zorlayan', mine.knot),
        ],
        const SizedBox(height: 4),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                'Haritandaki öteki yüzlerin',
                textAlign: TextAlign.center,
                style: text.titleLarge,
                textScaler: headingScaler(context),
              ),
              ToyPicker(
                [
                  for (final (i, trait) in traits.indexed)
                    (art: signArt[trait.sign] ?? _unknown[i], name: _names[i]),
                ],
                open: _open,
                onOpen: (i) => setState(() => _open = i),
              ),
              Semantics(
                liveRegion: true,
                child: Column(
                  key: ValueKey(_open),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Text(trait.title),
                    if (trait.sign case final sign?)
                      Text(
                        sign,
                        style: text.headlineSmall,
                        textScaler: headingScaler(context),
                      ),
                    Text(trait.text),
                  ],
                ),
              ),
            ],
          ),
        ),
        BirthSkyPanel(natal.birth),
        TextButton(
          onPressed: () => openBirth(context),
          child: Text(
            natal.isTimed ? 'Doğum bilgimi düzelt' : 'Doğum saatimi ekle',
          ),
        ),
      ],
    );
  }
}
