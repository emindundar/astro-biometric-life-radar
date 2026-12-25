import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../sky/place_step.dart';
import '../sky/sky_now.dart';
import '../sky/share_card.dart';
import '../weather/weather.dart';
import 'reading.dart';
import 'reading_card.dart';
import 'reading_texts.dart';
import 'sign_screen.dart';
import 'wheel.dart';

final natalProvider = Provider<Natal?>(
  (ref) => switch (ref.watch(appStateProvider.select((s) => s.birth))) {
    final birth? => Natal(birth),
    null => null,
  },
);

void openStars(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const StarsScreen()),
);

class StarsPage extends StatelessWidget {
  const StarsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Mood.of(context).sky,
    appBar: AppBar(
      backgroundColor: Mood.of(context).sky,
      scrolledUnderElevation: 0,
      title: Text(title),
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
          spacing: 12,
          children: children,
        ),
      ),
    ),
  );
}

class StarsScreen extends ConsumerWidget {
  const StarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final now = ref.read(clockProvider)();
    final reading = Reading(natal, now);
    final energy = ref.watch(appStateProvider).days[dayKey(now)]?.energy;
    final text = Theme.of(context).textTheme;
    final sign = natal.sun;
    final retro = reading.retroUntil;
    final weather = ref.watch(weatherProvider).value;
    final place = ref.watch(placeProvider);
    final born = ref.watch(appStateProvider).birth?.city;
    final city = place ?? born;
    final isAway = cityOverhead(place, born, now) == null;
    final forEnergy = energy == null ? null : reading.forEnergy(energy);
    return StarsPage(
      title: 'Bugünkü yorumun',
      children: [
        Center(child: Wheel(reading)),
        Semantics(
          header: true,
          child: Text(
            reading.title,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
            textScaler: headingScaler(context),
          ),
        ),
        Text(
          reading.text,
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
        _Words('Neden böyle?', '${reading.why} ${wheelLegend(reading)}'),
        if (forEnergy != null)
          _Words('$sign burcu ve bugünkü enerjin', forEnergy),
        if (weather != null || isAway)
          _Words(
            sign == null || weather == null
                ? 'Bugün hava'
                : '$sign burcu ve bugünkü hava',
            weather == null
                ? 'Telefonunun saati ${city?.name} saatinden farklı. '
                      'Neredeysen söyle, oranın havasını anlatayım.'
                : [
                    weather.words,
                    ?weather.forSign(sign),
                    if (place == null)
                      'Şehir seçmediğin için doğduğun şehre baktım.',
                  ].join(' '),
            action: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => PlaceStep(
                    onBack: () => Navigator.pop(context),
                    onChosen: () => Navigator.pop(context),
                  ),
                ),
              ),
              child: const Text('Konumu güncelle'),
            ),
          ),
        _Words('Ay bugün nerede?', reading.moon),
        if (retro != null)
          _Words(
            'Merkür retrosu',
            '${MaterialLocalizations.of(context).formatShortMonthDay(retro)} '
                'tarihine kadar sürüyor. $retroText',
          ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text(
                'Bu aralar',
                style: text.titleLarge,
                textScaler: headingScaler(context),
              ),
              for (final area in reading.areas)
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(area.title, style: text.titleMedium),
                      Text(area.text),
                      Text(area.why, style: text.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
        ShareButton('Yorumumu paylaş', draw: () => drawReadingCard(reading)),
        Text(
          reading.pointsAtBirthday
              ? 'Bugünkü yorum doğum gününe bağlı. Tarihi kolay bulunmasın '
                    'diye resim burcunu yazmıyor.'
              : 'Resimde ${reading.shownSign == null ? '' : 'burcun ve '}'
                    'bugünkü yorumun yazar, doğum günün yazmaz.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
        PushButton.text(
          'Burcumu yakından tanı',
          second: true,
          onPressed: () => openSign(context),
        ),
        Text(
          'Gezegenlerin yeri gerçek, anlamları astroloji geleneğinden. '
          'Eğlenmek ve kendine bakmak için.'
          '${weather == null ? '' : ' Hava bilgisi: MET Norway.'}',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.title, this.words, {this.action});

  final String title, words;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textScaler: headingScaler(context),
        ),
        Text(words),
        ?action,
      ],
    ),
  );
}

class SignToy extends StatelessWidget {
  const SignToy(this.sign, {super.key, required this.size});

  final String sign;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Pilo(signArt[sign]!, happy: signArt[sign]!, size: size);
}

class StarsPanel extends ConsumerWidget {
  const StarsPanel({super.key, required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final reading = Reading(natal, today);
    final text = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (natal.sun case final sign?)
            Center(child: SignToy(sign, size: 112)),
          Text(
            natal.sun == null ? 'Bugünkü yorumun' : '${natal.sun}, bugün',
            textAlign: TextAlign.center,
          ),
          Semantics(
            header: true,
            child: Text(
              reading.title,
              textAlign: TextAlign.center,
              style: text.headlineSmall,
              textScaler: headingScaler(context),
            ),
          ),
          Text(reading.text, textAlign: TextAlign.center),
          if (ref.watch(weatherProvider).value case final weather?)
            Text(weather.words, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          PushButton.text(
            'Burç yorumumu oku',
            onPressed: () => openStars(context),
          ),
        ],
      ),
    );
  }
}
