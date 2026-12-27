import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../sky/share_card.dart';
import '../sky/stamp.dart';
import '../time/touch.dart';
import 'birth_chart.dart';
import 'reading_texts.dart';

const _mine = {
  Planet.sun: ('Güneş', 'özüm'),
  Planet.moon: ('Ay', 'kalbim'),
  Planet.rising: ('Yükselen', 'ilk izlenimim'),
};

List<({String title, String mine, String sign})> threeOf(BirthChart chart) => [
  for (final MapEntry(key: planet, value: (title, mine)) in _mine.entries)
    if (chart.seats[planet]?.sign case final sign?)
      (title: title, mine: mine, sign: sign),
];

Future<Uint8List> drawThreeCard(BirthChart chart) => drawStory((canvas) async {
  final three = threeOf(chart);
  final pilo = await loadArt('gaze');
  final toys = [
    for (final (:sign, title: _, mine: _) in three)
      await loadArt(signArt[sign]!),
  ];
  writeLine(
    canvas,
    three.length == 3 ? 'Benim üçlüm' : 'Benim gökyüzüm',
    top: 190,
    size: 124,
    title: true,
    fit: true,
    align: TextAlign.left,
  );
  final places = switch (three.length) {
    1 => const [(Offset(540, 900), 0.0)],
    2 => const [(Offset(330, 700), -.07), (Offset(750, 1110), .06)],
    _ => const [
      (Offset(300, 610), -.08),
      (Offset(780, 800), .06),
      (Offset(400, 1230), -.03),
    ],
  };
  for (final (i, (:title, :mine, :sign)) in three.indexed) {
    final (middle, turn) = places[i];
    final ink = inkOf(sign);
    paintStamp(
      canvas,
      middle: middle,
      size: const Size(500, 580),
      ink: ink,
      turn: turn,
      tooth: 32,
      isStruck: i == 1,
      inside: (field) {
        paintFigure(
          canvas,
          sign,
          Rect.fromLTWH(field.left + 60, field.top + 140, 310, 150),
          alpha: .7,
        );
        final below = writeLine(
          canvas,
          inCapitals(sign),
          top: field.top + 14,
          left: field.left + 24,
          width: field.width * .68,
          size: 72,
          title: true,
          fit: true,
          align: TextAlign.left,
          color: ink.deep,
        );
        writeLine(
          canvas,
          '$title: $mine',
          top: below - 10,
          left: field.left + 25,
          width: field.width * .72,
          size: 27,
          fit: true,
          align: TextAlign.left,
          color: ink.deep,
        );
      },
    );
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(turn);
    paintToy(canvas, toys[i], const Rect.fromLTWH(-175, -70, 370, 370));
    canvas.restore();
  }
  paintToy(canvas, pilo, const Rect.fromLTWH(690, 1170, 340, 340));
  paintFooter(canvas, 'Seninki ne?', nightInk, top: 1580);
  return [...toys, pilo];
});
