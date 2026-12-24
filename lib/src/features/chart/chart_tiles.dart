import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'natal_chart.dart';

class ChartTiles extends StatelessWidget {
  const ChartTiles(this.chart, {super.key});

  final NatalChart chart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rising = chart.risingSign;
    return Column(
      spacing: 12,
      children: [
        for (final (i, (art, label, value)) in [
          (
            'sun',
            'Güneş',
            chart.sunIsSure ? chart.sunSign : 'Doğum saati gerekli',
          ),
          (
            'moon',
            'Ay',
            rising == null ? '${chart.moonSign} (yaklaşık)' : chart.moonSign,
          ),
          ('rising', 'Yükselen', rising ?? 'Doğum saati gerekli'),
        ].indexed)
          Pop(
            order: i + 1,
            child: MergeSemantics(
              child: Panel(
                child: Row(
                  spacing: 16,
                  children: [
                    Art(art, size: 76),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label),
                          Text(
                            value,
                            textScaler: headingScaler(context),
                            style: value == 'Doğum saati gerekli'
                                ? text.titleMedium
                                : text.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
