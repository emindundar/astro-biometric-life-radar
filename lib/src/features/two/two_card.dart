import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../sky/share_card.dart';
import 'two.dart';

/// Two people as a tall picture for stories: the name the user wrote and what
/// the pair is called. No birthday, no sign and no count of days, which would
/// tell the birthday.
Future<Uint8List> drawTwoCard(Two two) => drawStory((canvas) async {
  final duo = await loadArt('duo');
  writeLine(canvas, 'Ben ve ${two.person.name}', top: 250, size: 64);
  writeLine(canvas, two.title!.name, top: 340, size: 118, title: true);
  const seat = Rect.fromLTWH(-90, 280, 1260, 1260);
  canvas.drawRect(
    seat,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x47FFE3A0), Color(0x00FFE3A0)],
      ).createShader(seat),
  );
  paintImage(
    canvas: canvas,
    rect: seat,
    image: duo,
    fit: BoxFit.contain,
    filterQuality: ui.FilterQuality.high,
  );
  writeLine(canvas, two.title!.line, top: 1230, size: 44);
  writeLine(canvas, 'Peki siz nesiniz?', top: 1540, size: 60, title: true);
  writeLine(canvas, 'Astro', top: 1640, size: 40);
  return [duo];
});
