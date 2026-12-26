import 'package:material_ui/material_ui.dart' hide Element;

import '../../ui/explain.dart';
import '../stars/terms.dart';
import '../../ui/toy.dart';
import '../stars/birth_chart_texts.dart' show elementNames;
import '../two/two.dart';
import 'month_view.dart' show energyMarks;
import 'moon_and_you.dart';

const _places = {
  Element.fire: 'ateş',
  Element.earth: 'toprak',
  Element.air: 'hava',
  Element.water: 'su',
};

String moonAndYouWords(MoonAndYou you) => switch (you.liveliest) {
  final element? =>
    'Ay ${_places[element]} burçlarındayken daha sık enerjiktin. Bunu senin '
        'kayıtların söylüyor; tesadüf ya da kendi ritmin de olabilir.',
  null when you.hasEnough =>
    'Hiçbir elementte belirgin biçimde daha sık enerjik değildin. Bu da bir '
        'cevap.',
  null =>
    'Ay dört elementi sırayla dolaşıyor. Her birinde '
        '${MoonAndYou.fewest} günün birikince enerjinle bir bağı var mı, '
        'söylerim.',
};

class MoonPanel extends StatelessWidget {
  const MoonPanel(this.you, {super.key});

  final MoonAndYou you;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Ask(
            'Ay ve enerjin',
            Term.element.told(
              yours:
                  'Ay aşağı yukarı iki buçuk günde bir burç değiştirir, '
                  'böylece dört elementi sırayla gezer. Burada, o günlerde '
                  'seçtiğin enerjiyi görüyorsun.',
            ),
          ),
          Text(moonAndYouWords(you)),
          for (final element in Element.values) _row(context, element),
          Text('Buluştuğumuz bütün günler sayılır.', style: text.bodySmall),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Element element) {
    final counts = you.days[element]!;
    final total = you.total(element);
    return Semantics(
      label:
          'Ay ${_places[element]} burçlarındayken '
          '${total == 0 ? 'kayıt yok' : [for (final MapEntry(:key, :value) in counts.entries)
                  if (value > 0) '$value gün ${energyMarks[key]!.$2.toLowerCase()}'].join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                elementNames[element]!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text('$total gün'),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              height: 18,
              child: total == 0
                  ? ColoredBox(color: Mood.of(context).quiet)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final MapEntry(:key, :value) in counts.entries)
                          if (value > 0)
                            Expanded(
                              flex: value,
                              child: ColoredBox(
                                color: energyAccents[key]!,
                                child: Icon(
                                  energyMarks[key]!.$1,
                                  size: 14,
                                  color: ink,
                                ),
                              ),
                            ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
