import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../stars/reading_texts.dart' show signArt;
import '../two/two.dart' show Signs;
import 'natal_chart.dart';

class ChartTiles extends StatelessWidget {
  const ChartTiles(this.birth, {super.key});

  final BirthData birth;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final signs = Signs(birth);
    final rising = NatalChart(birth).risingSign;
    return Column(
      spacing: 12,
      children: [
        for (final (i, (art, label, names)) in [
          ('sun', 'Güneş burcun', signs.suns),
          ('moon', 'Ay burcun', signs.moons),
          ('rising', 'Yükselenin', {?rising}),
        ].indexed)
          Pop(
            order: i + 1,
            child: MergeSemantics(
              child: Panel(
                child: Row(
                  spacing: 16,
                  children: [
                    Art(
                      names.length == 1 ? signArt[names.single]! : art,
                      size: 88,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label),
                          Text(
                            names.isEmpty
                                ? 'Doğum saati gerekli'
                                : names.join(' ya da '),
                            textScaler: headingScaler(context),
                            style: names.length == 1
                                ? text.headlineSmall
                                : text.titleMedium,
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
