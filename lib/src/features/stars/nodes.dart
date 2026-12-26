import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import 'birth_chart.dart';
import 'birth_chart_texts.dart';
import 'reading_view.dart';

const nodeRound = 6798.38;

class Nodes {
  Nodes(this.birth);

  final BirthData birth;

  static double placeOf(DateTime utc) =>
      eph.position(eph.Body.trueNode, eph.julianDayUt(utc)).longitude;

  late final String? north = _north();

  String? get south => switch (north) {
    final sign? => signs[(signs.indexOf(sign) + 6) % 12],
    null => null,
  };

  String? _north() {
    final found = {
      for (final minutes
          in birth.minutes == null ? [0, 24 * 60 - 1] : [birth.minutes!])
        signOf(
          placeOf(
            BirthData(date: birth.date, minutes: minutes, city: birth.city).utc,
          ),
        ),
    };
    return found.length == 1 ? found.single : null;
  }

  int? get house => birth.minutes == null
      ? null
      : NatalChart(birth).houseOf(placeOf(birth.utc));

  ({DateTime? last, DateTime next}) returnsAround(DateTime now) {
    final done = now.difference(birth.utc).inHours ~/ (nodeRound * 24);
    final all = [
      for (var round = done < 2 ? 1 : done - 1; round <= done + 2; round++)
        _returnNear(
          birth.utc.add(Duration(hours: (round * nodeRound * 24).round())),
        ),
    ];
    return (
      last: all.where((at) => !at.isAfter(now)).lastOrNull,
      next: all.firstWhere((at) => at.isAfter(now)),
    );
  }

  DateTime _returnNear(DateTime guess) {
    final home = placeOf(birth.utc);
    double miss(int days) =>
        (placeOf(guess.add(Duration(days: days))) - home + 540) % 360 - 180;
    final found = <int>[];
    var before = miss(-90);
    for (var day = -89; day <= 90; day++) {
      final after = miss(day);
      if ((before <= 0) != (after <= 0)) {
        found.add(before.abs() < after.abs() ? day - 1 : day);
      }
      before = after;
    }
    return guess.add(
      Duration(days: found.reduce((a, b) => a.abs() <= b.abs() ? a : b)),
    );
  }
}

const northTexts = {
  'Koç':
      'Başkalarını düşünmek sana kolay gelir. Alıştıkça büyüdüğün şey, kendi isteğini önce söylemek.',
  'Boğa':
      'Derine dalmak sana kolay gelir. Alıştıkça büyüdüğün şey, sade olanın tadını çıkarmak ve kendine güvenmek.',
  'İkizler':
      'Büyük fikirler sana kolay gelir. Alıştıkça büyüdüğün şey, soru sormak ve yakınındakini dinlemek.',
  'Yengeç':
      'Güçlü durmak sana kolay gelir. Alıştıkça büyüdüğün şey, duygunu göstermek ve bir yuva kurmak.',
  'Aslan':
      'Kalabalığın parçası olmak sana kolay gelir. Alıştıkça büyüdüğün şey, öne çıkıp içindekini göstermek.',
  'Başak':
      'Hayal kurmak sana kolay gelir. Alıştıkça büyüdüğün şey, hayali küçük adımlara ve düzene çevirmek.',
  'Terazi':
      'Tek başına yola çıkmak sana kolay gelir. Alıştıkça büyüdüğün şey, birlikte karar vermek.',
  'Akrep':
      'Elindekini korumak sana kolay gelir. Alıştıkça büyüdüğün şey, paylaşmak ve değişime yer açmak.',
  'Yay':
      'Ayrıntı toplamak sana kolay gelir. Alıştıkça büyüdüğün şey, uzağa bakmak ve kendi yolunu seçmek.',
  'Oğlak':
      'Yakınlarına bakmak sana kolay gelir. Alıştıkça büyüdüğün şey, kendi hedefini kurup ona emek vermek.',
  'Kova':
      'Sahnede olmak sana kolay gelir. Alıştıkça büyüdüğün şey, ışığı paylaşmak ve birlikte bir şey yapmak.',
  'Balık':
      'Her şeyi düzene koymak sana kolay gelir. Alıştıkça büyüdüğün şey, akışa bırakmak ve sezgine güvenmek.',
};

class NodesPanel extends ConsumerWidget {
  const NodesPanel(this.chart, {super.key});

  final BirthChart chart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodes = Nodes(chart.birth);
    final (north, south) = (nodes.north, nodes.south);
    if (north == null || south == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final (:last, :next) = nodes.returnsAround(ref.read(clockProvider)());
    final house = nodes.house;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    Widget end(String sign, String label, double size) {
      final column = Column(
        children: [
          SignToy(sign, size: size),
          Text(sign, style: text.titleMedium, textAlign: TextAlign.center),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      );
      return large ? column : Expanded(child: column);
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Ay düğümlerin',
              style: text.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
          Flex(
            direction: large ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: large
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.end,
            children: [
              end(south, 'Güney düğümün: kolayına gelen', 84),
              ExcludeSemantics(
                child: Icon(
                  large
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_forward_rounded,
                  size: 32,
                ),
              ),
              end(north, 'Kuzey düğümün: büyüdüğün yön', 112),
            ],
          ),
          Text(northTexts[north]!, style: text.titleMedium),
          if (house != null)
            Text(
              'Kuzey düğümün haritanın $house. evinde. Bu yön en çok şurada görünür: '
              '${houseTopics[house - 1]}.',
            ),
          Text(
            'Düğümler gezegen değil, Ay\'ın yolunun Güneş\'in yolunu kestiği '
            'iki noktadır; tutulmalar onların yakınında olur. Doğduğun '
            'andaki yerlerine yaklaşık 18 yıl 7 ayda bir dönerler. '
            '${last == null ? '' : 'En son ${words.formatMonthYear(last)}, '}'
            '${last == null ? 'İlk dönüş' : 'sıradaki'} '
            '${words.formatMonthYear(next)} sularında.',
          ),
        ],
      ),
    );
  }
}
