import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../profile/birth_screen.dart';
import '../sky/birth_sky_screen.dart';
import '../sky/share_card.dart';
import '../time/planet_shelf.dart';
import '../time/time_wheel.dart';
import '../time/touch.dart';
import '../time/touch_texts.dart';
import 'birth_chart.dart';
import 'birth_chart_texts.dart';
import 'birth_wheel.dart';
import 'chart_table.dart';
import 'natal.dart';
import 'reading_texts.dart';
import 'nodes.dart';
import 'rise_screen.dart';
import 'three_card.dart';
import 'reading_view.dart';

final birthChartProvider = Provider<BirthChart?>(
  (ref) => switch (ref.watch(natalProvider)) {
    final natal? => BirthChart(natal.birth),
    null => null,
  },
);

String signText(Planet planet, String sign, {bool isTimed = true}) {
  final mine = signTexts[sign]!;
  final place = signArt.keys.toList().indexOf(sign);
  return switch (planet) {
    Planet.sun => mine.core,
    Planet.moon => mine.moon,
    Planet.mercury => mine.mercury,
    Planet.venus => mine.venus,
    Planet.mars => mine.mars,
    Planet.rising => mine.rising,
    Planet.jupiter => jupiterSigns[place],
    Planet.saturn => saturnSigns[place],
    _ =>
      '${planetNames[planet]} $sharedSigns'
          '${isTimed ? ', durduğu ev ve yaptığı açılar.' : ', yaptığı açılar.'}',
  };
}

class BirthChartView extends ConsumerStatefulWidget {
  const BirthChartView({super.key});

  @override
  ConsumerState<BirthChartView> createState() => _BirthChartViewState();
}

class _BirthChartViewState extends ConsumerState<BirthChartView> {
  final _wheel = GlobalKey();
  Planet _open = Planet.sun;

  void _show(Planet planet, {bool goUp = false}) {
    if (planet == _open) return;
    HapticFeedback.selectionClick();
    setState(() => _open = planet);
    if (!goUp) return;
    Scrollable.ensureVisible(
      _wheel.currentContext!,
      alignment: 0.15,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chart = ref.watch(birthChartProvider);
    if (chart == null) return const SizedBox.shrink();
    final seats = chart.seats;
    if (!seats.containsKey(_open)) _open = seats.keys.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (!seats.containsKey(Planet.sun))
          const PiloSays(
            'İki burcun sınırındasın',
            pose: 'gaze',
            detail:
                'Doğduğun gün Güneş burç değiştirmiş. Hangisinde olduğunu '
                'bilmek için doğum saatin gerekiyor.',
          ),
        const Text(
          'Bir gezegene dokun, haritandaki yerini anlatsın.',
          textAlign: TextAlign.center,
        ),
        Semantics(
          key: _wheel,
          image: true,
          label:
              'Doğum haritan. Açık olan: ${planetNames[_open]}. Gezegenleri '
              'alttaki düğmelerle de seçebilirsin.',
          child: ExcludeSemantics(
            child: BirthWheel(chart, open: _open, onOpen: _show),
          ),
        ),
        PlanetShelf(seats.keys.toList(), held: _open, onHold: _show),
        _Seat(chart, _open, onOpen: (planet) => _show(planet, goUp: true)),
        if (!chart.isTimed) ...[
          const Text(
            'Doğum saatin olmadığı için yükselenin ve evler burada yok. O gün '
            'burç değiştiren gezegenleri de yazmadık.',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: () => openRise(context),
            child: const Text('Yükselenini ara'),
          ),
        ],
        _Elements(chart),
        NodesPanel(chart),
        if (chart.isTimed)
          TextButton(
            onPressed: () => openChartTable(context),
            child: const Text('Bütün sayıları gör'),
          ),
        if (threeOf(chart).isNotEmpty) ...[
          ShareButton(
            threeOf(chart).length == 3 ? 'Üçlümü paylaş' : 'Burcumu paylaş',
            draw: () => drawThreeCard(chart),
          ),
          const Text(
            'Resimde yalnızca burçların yazar. Doğum günün, saatin ve yerin '
            'yazmaz.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
        ],
        BirthSkyPanel(chart.birth),
        TextButton(
          onPressed: () => openBirth(context),
          child: Text(
            chart.isTimed ? 'Doğum bilgimi düzelt' : 'Doğum saatimi ekle',
          ),
        ),
      ],
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat(this.chart, this.planet, {required this.onOpen});

  final BirthChart chart;
  final Planet planet;
  final ValueChanged<Planet> onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (:at, :sign, :house, :isBack) = chart.seats[planet]!;
    final links = chart.linksOf(planet);
    Widget heading(String words) => Semantics(
      header: true,
      child: Text(
        words,
        style: text.titleLarge,
        textScaler: headingScaler(context),
      ),
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Center(
            child: Pop(key: ValueKey(planet), child: SignToy(sign, size: 150)),
          ),
          Semantics(
            liveRegion: true,
            child: Column(
              spacing: 2,
              children: [
                Text(
                  planet == Planet.sun
                      ? '$sign burcusun'
                      : '${planetNames[planet]} ${signPlaces[sign]}',
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                  textScaler: headingScaler(context),
                ),
                if (chart.isTimed)
                  Text(
                    [
                      '${(at % 30).floor()} derece',
                      if (house != null) '$house. ev',
                    ].join(', '),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                Text(
                  'Haritanda ${planetTopics[planet]}',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Text(
            signText(planet, sign, isTimed: chart.isTimed),
            style: text.titleMedium,
          ),
          if (planet == Planet.sun) ...[
            Text('En güzel yanın: ${signTexts[sign]!.gift}'),
            Text('Seni zorlayan: ${signTexts[sign]!.knot}'),
          ],
          if (isBack)
            const Text(
              'Doğduğunda geri gidiyor gibi görünüyordu. Astrolojide bu, onu '
              'önce içinden yaşadığını anlatır.',
            ),
          if (house != null) ...[
            heading('$house. evde'),
            Text(
              'Bu ev ${houseTopics[house - 1]} demek. '
              '${houseTexts[planet]![house - 1]}',
            ),
          ],
          if (links.isNotEmpty) ...[
            heading('Konuştuğu gezegenler'),
            for (final link in links)
              _LinkRow(
                link,
                link.a == planet ? link.b : link.a,
                onOpen: onOpen,
              ),
          ],
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow(this.link, this.other, {required this.onOpen});

  final Link link;
  final Planet other;
  final ValueChanged<Planet> onOpen;

  @override
  Widget build(BuildContext context) {
    final toy = Art('tab_${planetArt[other]}', size: 44);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${planetNames[other]}, ${angleNames[link.angle]}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(linkText(link)),
      ],
    );
    return MergeSemantics(
      child: InkWell(
        onTap: () => onOpen(other),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: MediaQuery.textScalerOf(context).scale(10) >= 13
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [toy, words],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    toy,
                    Expanded(child: words),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Elements extends StatelessWidget {
  const _Elements(this.chart);

  final BirthChart chart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Dört elementin',
            style: text.titleLarge,
            textScaler: headingScaler(context),
          ),
        ),
        if (chart.strongest case final strongest?)
          Text(elementTexts[strongest]!),
        for (final MapEntry(key: element, value: planets)
            in chart.elements.entries)
          Semantics(
            label:
                '${elementNames[element]}: '
                '${planets.isEmpty ? 'yok' : planets.map((p) => planetNames[p]).join(', ')}',
            excludeSemantics: true,
            child: Row(
              children: [
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(84),
                  child: Text(elementNames[element]!, style: text.titleMedium),
                ),
                Expanded(
                  child: Wrap(
                    children: [
                      for (final planet in planets)
                        Art('tab_${planetArt[planet]}', size: 34),
                      if (planets.isEmpty) const Text('yok'),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
