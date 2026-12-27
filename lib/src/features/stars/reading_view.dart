import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/explain.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../moon/moon_screen.dart';
import '../sky/place_step.dart';
import '../sky/share_card.dart';
import '../sky/sky_light.dart';
import '../sky/sky_now.dart';
import '../weather/weather.dart';
import '../year/year_screen.dart';
import 'know_screen.dart';
import 'reading.dart';
import 'reading_card.dart';
import 'reading_texts.dart';
import 'riddle.dart';
import 'terms.dart';
import 'week.dart';
import 'wheel.dart';

class SignToy extends StatelessWidget {
  const SignToy(this.sign, {super.key, required this.size});

  final String sign;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Pilo(signArt[sign]!, happy: signArt[sign]!, size: size);
}

const skyArt = {
  Sky.clear: 'sun',
  Sky.cloudy: 'cloud',
  Sky.fog: 'fog',
  Sky.rain: 'rain',
  Sky.snow: 'snow',
  Sky.storm: 'storm',
  Sky.hot: 'sun',
  Sky.cold: 'mug',
};

class ReadingView extends ConsumerStatefulWidget {
  const ReadingView(this.natal, {super.key, required this.now});

  final Natal natal;
  final DateTime now;

  @override
  ConsumerState<ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends ConsumerState<ReadingView> {
  static const _art = ['h07', 'h06', 'bolt'];

  int _area = 0;

  @override
  Widget build(BuildContext context) {
    final now = widget.now;
    final reading = Reading(widget.natal, now);
    final energy = ref.watch(appStateProvider).days[dayKey(now)]?.energy;
    final text = Theme.of(context).textTheme;
    final sign = widget.natal.sun;
    final weather = ref.watch(weatherProvider).value;
    final place = ref.watch(placeProvider);
    final born = ref.watch(appStateProvider).birth?.city;
    final city = place ?? born;
    final isAway = cityOverhead(place, born, now) == null;
    final forEnergy = energy == null ? null : reading.forEnergy(energy);
    final areas = reading.areas;
    final area = areas[_area];
    final sky = SkyNow(now, born ?? widget.natal.birth.city);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Wheel(reading),
              if (sign != null) SignToy(sign, size: 92),
            ],
          ),
        ),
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
        Ask(
          reading.why,
          reading.meeting == null
              ? houseTold(
                  widget.natal.birth,
                  title: 'Ay\'ın bugünkü evi',
                  yours: '${reading.why} ${wheelLegend(reading)}',
                )
              : Term.touch.told(
                  yours: '${reading.why} ${wheelLegend(reading)}',
                ),
          isHeader: false,
          isCentered: true,
          style: text.bodySmall,
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              ToyPicker(
                [
                  for (final (i, area) in areas.indexed)
                    (art: _art[i], name: area.title),
                ],
                open: _area,
                onOpen: (i) => setState(() => _area = i),
              ),
              Semantics(
                liveRegion: true,
                child: Column(
                  spacing: 8,
                  children: [
                    Text(
                      area.today,
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                    Text('Bu ara: ${area.text}', textAlign: TextAlign.center),
                    Ask(
                      area.why,
                      houseTold(widget.natal.birth),
                      isHeader: false,
                      isCentered: true,
                      style: text.bodySmall,
                    ),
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
        WeekPanel(
          widget.natal,
          key: ValueKey((widget.natal, DateUtils.dateOnly(now))),
          today: now,
        ),
        if (energy != null && forEnergy != null)
          SideNote(
            energy.name,
            '$sign burcu ve bugünkü enerjin',
            forEnergy,
            picture: Pilo(energy.name, size: 84),
          ),
        if (weather != null || isAway)
          SideNote(
            weather == null ? 'cloud' : skyArt[weather.sky]!,
            sign == null || weather == null
                ? 'Bugün hava'
                : '$sign burcu ve bugünkü hava',
            weather == null
                ? 'Telefonunun saati ${city?.name} saatinden farklı. '
                      'Neredeysen söyle, oranın havasını anlatayım.'
                : [
                    weather.words,
                    ?weather.forSign(sign),
                    ?placeDoubt(
                      place,
                      lost: ref.watch(placeLostProvider),
                      now: now,
                    ),
                  ].join(' '),
            action: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openPlace(context),
              child: const Text('Konumu güncelle'),
            ),
          ),
        SideNote(
          'moon',
          'Ay bugün nerede?',
          reading.moon,
          ask: Term.moonSign.meaning,
          picture: CustomPaint(
            size: const Size.square(72),
            painter: MoonPainter(lit: sky.moonLit, litOnRight: sky.moonGrows),
          ),
          action: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => openMoon(context),
            child: const Text('Ay takvimini aç'),
          ),
        ),
        for (final MapEntry(key: mover, value: until) in reading.retros.entries)
          SideNote(
            mover.name,
            '${moverNames[mover]} retrosu',
            '${MaterialLocalizations.of(context).formatShortMonthDay(until)} '
                'tarihine kadar sürüyor. ${retroTexts[mover]}',
            ask: Term.retro.meaning,
          ),
        if (now.month == 12 || now.month == 1) YearNote(now),
        RiddlePanel(Riddle(now), key: ValueKey(DateUtils.dateOnly(now))),
        Text(
          'Gezegenlerin yeri gerçek, anlamları astroloji geleneğinden. '
          'Eğlenmek ve kendine bakmak için.'
          '${weather == null ? '' : ' Hava bilgisi: MET Norway.'}',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
        const KnowButton(),
      ],
    );
  }
}
