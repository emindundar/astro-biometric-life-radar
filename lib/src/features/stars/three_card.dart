import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../sky/share_card.dart';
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
  final toys = [
    for (final (:sign, title: _, mine: _) in three)
      await loadArt(signArt[sign]!),
  ];
  writeLine(
    canvas,
    three.length == 3 ? 'Benim üçlüm' : 'Benim gökyüzüm',
    top: 190,
    size: 104,
    title: true,
    fit: true,
  );
  const step = 390.0;
  final start = 370 + (3 - three.length) * step / 2;
  for (final (i, (:title, :mine, :sign)) in three.indexed) {
    final top = start + i * step;
    final onLeft = i.isEven;
    final seat = Rect.fromLTWH(onLeft ? 80 : 640, top, 360, 360);
    canvas.drawRect(
      seat.inflate(80),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x47FFE3A0), Color(0x00FFE3A0)],
        ).createShader(seat.inflate(80)),
    );
    paintImage(
      canvas: canvas,
      rect: seat,
      image: toys[i],
      fit: BoxFit.contain,
      filterQuality: ui.FilterQuality.high,
    );
    final left = onLeft ? 460.0 : 80.0;
    writeLine(canvas, title, top: top + 60, size: 46, left: left, width: 540);
    final below = writeLine(
      canvas,
      sign,
      top: top + 112,
      size: 100,
      title: true,
      fit: true,
      left: left,
      width: 540,
    );
    writeLine(canvas, mine, top: below, size: 42, left: left, width: 540);
  }
  writeLine(canvas, 'Seninki ne?', top: 1560, size: 60, title: true);
  writeLine(canvas, 'Astro', top: 1650, size: 40);
  return toys;
});
