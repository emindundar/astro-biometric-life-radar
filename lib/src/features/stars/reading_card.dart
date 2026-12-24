import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../sky/share_card.dart';
import 'reading.dart';
import 'reading_texts.dart';

Future<Uint8List> drawReadingCard(Reading reading) => drawStory((canvas) async {
  final sign = reading.shownSign;
  final toy = await loadArt(signArt[sign] ?? 'star');
  writeLine(
    canvas,
    sign == null ? 'Bugünkü yorumum' : '$sign, bugün',
    top: 230,
    size: 60,
  );
  const seat = Rect.fromLTWH(220, 330, 640, 640);
  canvas.drawRect(
    seat.inflate(200),
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x47FFE3A0), Color(0x00FFE3A0)],
      ).createShader(seat.inflate(200)),
  );
  paintImage(
    canvas: canvas,
    rect: seat,
    image: toy,
    fit: BoxFit.contain,
    filterQuality: ui.FilterQuality.high,
  );
  final below = writeLine(
    canvas,
    reading.title,
    top: 1010,
    size: 92,
    title: true,
  );
  writeLine(canvas, reading.text, top: below + 20, size: 48);
  writeLine(canvas, 'Sana ne çıktı?', top: 1540, size: 60, title: true);
  writeLine(canvas, 'Astro', top: 1640, size: 40);
  return [toy];
});
