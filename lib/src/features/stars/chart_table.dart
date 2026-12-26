import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../time/touch.dart';
import '../time/touch_texts.dart';
import 'birth_chart.dart';
import 'birth_chart_view.dart';
import 'nodes.dart';

typedef Place = ({String name, String where, String detail});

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
      ),
    (name: 'Tepe noktası', where: placeWords(chart.cusps![9]), detail: ''),
    _extra('Şiron', chironAt(chart.birth.utc)),
    _extra('Kuzey düğümü', _node),
    _extra('Güney düğümü', (_node + 180) % 360),
  ];

  late final double _node = Nodes.placeOf(chart.birth.utc);

  Place _extra(String name, double at) => (
    name: name,
    where: placeWords(at),
    detail: '${NatalChart(chart.birth).houseOf(at)}. ev',
  );

  late final List<Place> houses = [
    for (final (i, cusp) in chart.cusps!.indexed)
      (name: '${i + 1}. ev', where: placeWords(cusp), detail: ''),
  ];

  late final List<Place> links = [
    for (final link in chart.links)
      (
        name: '${planetNames[link.a]} ve ${planetNames[link.b]}',
        where: angleNames[link.angle]!,
        detail: 'pay ${degreesOf(link.miss)}',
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
              'Haritanın bütün sayıları, uğraşanlar için.',
              textAlign: TextAlign.center,
            ),
            _Rows('Yerler', table.places),
            _Rows('Ev başlangıçları', table.houses),
            _Rows('Açılar', table.links),
            Text(
              'Ev sistemi Placidus, burçlar tropikal, düğüm gerçek düğüm. '
              'Açı payı: Güneş ve Ay\'da ${linkReach(Planet.sun, Planet.moon, 90).round()}, '
              'ötekilerde ${linkReach(Planet.mars, Planet.venus, 90).round()}, '
              'altmışlıkta ${linkReach(Planet.sun, Planet.moon, 60).round()} '
              'dereceye kadar.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.title, this.rows);

  final String title;
  final List<Place> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: Mood.of(context).quiet),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: MergeSemantics(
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
          ],
        ],
      ),
    );
  }
}
