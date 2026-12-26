import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/explain.dart';
import '../profile/birth_screen.dart';
import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../time/touch.dart';
import '../time/touch_texts.dart';
import 'birth_chart.dart';
import 'birth_chart_texts.dart';
import 'birth_chart_view.dart';
import 'glossary_screen.dart';
import 'nodes.dart';
import 'reading_texts.dart' show signPlaces;
import 'terms.dart';

typedef Place = ({String name, String where, String detail, Meaning meaning});

Meaning houseMeaning(int house, BirthChart chart) {
  final sign = signOf(chart.cusps![house - 1]);
  return (
    title: '$house. ev',
    what: '${Term.house.what} Konusu: ${houseTopics[house - 1]}.',
    why: Term.house.why,
    yours:
        'Bu evin $sign burcunda başlıyor: bu konulara ${manners[sign]} '
        'yaklaştığını anlatır.',
  );
}

String degreesOf(double at) {
  final minutes = (at * 60 + 1e-6).floor();
  return '${minutes ~/ 60}° ${(minutes % 60).toString().padLeft(2, '0')}\'';
}

String placeWords(double at) => '${signOf(at)} ${degreesOf(at % 30)}';

double chironAt(DateTime utc) =>
    eph.position(eph.Body.chiron, eph.julianDayUt(utc)).longitude;

class ChartTable {
  ChartTable(this.chart) : assert(chart.isTimed);

  final BirthChart chart;

  late final List<Place> places = [
    for (final MapEntry(key: planet, value: seat) in chart.seats.entries)
      (
        name: planetNames[planet]!,
        where: placeWords(seat.at),
        detail: [
          if (seat.house case final house?) '$house. ev',
          if (seat.isBack) 'geri',
        ].join(', '),
        meaning: _planet(planet, seat),
      ),
    (
      name: 'Tepe noktası',
      where: placeWords(chart.cusps![9]),
      detail: '',
      meaning: Term.top.told(
        yours:
            'Tepe noktan ${signPlaces[_top]}: iş hayatında '
            '${manners[_top]} ilerlediğini anlatır.',
      ),
    ),
    _extra(
      'Şiron',
      _chiron,
      Term.chiron.told(
        yours:
            'Şiron ${signPlaces[signOf(_chiron)]} ve ${_houseOf(_chiron)}. '
            'evde. En çok şurada görünür: '
            '${houseTopics[_houseOf(_chiron) - 1]}.',
      ),
    ),
    _extra('Kuzey düğümü', _node, _nodes('Kuzey düğümü', _node)),
    _extra('Güney düğümü', _south, _nodes('Güney düğümü', _south)),
  ];

  late final double _node = Nodes.placeOf(chart.birth.utc);
  late final double _south = (_node + 180) % 360;
  late final double _chiron = chironAt(chart.birth.utc);
  late final String _top = signOf(chart.cusps![9]);

  int _houseOf(double at) => NatalChart(chart.birth).houseOf(at);

  Meaning _nodes(String title, double at) {
    final house = _houseOf(at);
    final isNorth = at == _node;
    return Term.node.told(
      title: title,
      yours: [
        '$title ${signPlaces[signOf(at)]} ve $house. evde. '
            '${isNorth ? 'Büyüdüğün yön' : 'Kolayına gelen'} en çok şurada '
            'görünür: ${houseTopics[house - 1]}.',
        if (isNorth) northTexts[signOf(at)]!,
      ].join('\n\n'),
    );
  }

  Meaning _planet(Planet planet, Seat seat) {
    final text = signText(planet, seat.sign);
    if (planet == Planet.rising) return Term.rising.told(yours: text);
    final house = seat.house!;
    return (
      title: '${planetNames[planet]} ${signPlaces[seat.sign]}',
      what:
          'Haritanda ${planetNames[planet]}, ${planetTopics[planet]} demek. '
          'Her burç 30 derecedir. ${placeWords(seat.at)} yazısı, sen doğarken '
          'burcun neresinde durduğunu söyler.',
      why: Term.planet.why,
      yours: [
        text,
        '$house. evde (${houseTopics[house - 1]}): '
            '${houseTexts[planet]![house - 1]}',
        if (seat.isBack) bornBack,
      ].join('\n\n'),
    );
  }

  Place _extra(String name, double at, Meaning meaning) => (
    name: name,
    where: placeWords(at),
    detail: '${_houseOf(at)}. ev',
    meaning: meaning,
  );

  late final List<Place> houses = [
    for (final (i, cusp) in chart.cusps!.indexed)
      (
        name: '${i + 1}. ev',
        where: placeWords(cusp),
        detail: '',
        meaning: houseMeaning(i + 1, chart),
      ),
  ];

  late final List<Place> links = [
    for (final link in chart.links)
      (
        name: '${planetNames[link.a]} ve ${planetNames[link.b]}',
        where: angleNames[link.angle]!,
        detail: 'pay ${degreesOf(link.miss)}',
        meaning: (
          title:
              '${planetNames[link.a]} ve ${planetNames[link.b]}, '
              '${angleNames[link.angle]}',
          what:
              '${angleTexts[link.angle]} Bu açı ${link.angle} derecedir; '
              'seninki tam açıdan ${degreesOf(link.miss)} uzakta.',
          why: '${Term.angle.why} ${Term.orb.why}',
          yours: linkText(link),
        ),
      ),
  ];
}

void openChartTable(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const ChartTableScreen()),
);

class ChartTableScreen extends ConsumerWidget {
  const ChartTableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(birthChartProvider);
    final table = chart == null || !chart.isTimed ? null : ChartTable(chart);
    return StepScreen(
      step: 'table',
      title: 'Harita tablon',
      onBack: () => Navigator.pop(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (table != null) ...[
            const Text(
              'Haritanın bütün sayıları. Bir satıra dokun, ne demek olduğunu ve '
              'sende ne anlattığını söyleyeyim.',
              textAlign: TextAlign.center,
            ),
            _Rows('Yerler', Term.planet, table.places),
            _Rows('Ev başlangıçları', Term.houseStart, table.houses),
            _Rows('Açılar', Term.angle, table.links),
            const GlossaryButton(),
            Ask(
              Term.method.title,
              Term.method.told(
                yours:
                    'Açı saymak için tam açıya uzaklık en çok: Güneş ve Ay\'da '
                    '${linkReach(Planet.sun, Planet.moon, 90).round()}, '
                    'ötekilerde '
                    '${linkReach(Planet.mars, Planet.venus, 90).round()}, '
                    'altmışlıkta '
                    '${linkReach(Planet.sun, Planet.moon, 60).round()} derece.',
              ),
              isHeader: false,
              isCentered: true,
            ),
          ] else ...[
            const Text(
              'Bu tablo için doğum saatin gerekiyor.',
              textAlign: TextAlign.center,
            ),
            PushButton.text(
              'Doğum saatimi ekle',
              onPressed: () => openBirth(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.title, this.term, this.rows);

  final String title;
  final Term term;
  final List<Place> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Ask(title, term.meaning),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: Mood.of(context).quiet),
            MergeSemantics(
              child: Semantics(
                button: true,
                hint: askHint,
                child: InkWell(
                  onTap: () => showMeaning(context, row.meaning),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      children: [
                        Text(row.name, style: text.titleMedium),
                        Text(
                          [
                            row.where,
                            if (row.detail.isNotEmpty) row.detail,
                          ].join(', '),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
