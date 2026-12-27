import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../chart/natal_chart.dart';
import '../sky/share_card.dart';
import '../sky/stamp.dart';
import 'reading.dart';
import 'reading_texts.dart';

Future<Uint8List> drawReadingCard(Reading reading) {
  final sign = reading.shownSign;
  final ink = inkOf(sign);
  return drawStory(ink: ink, (canvas) async {
    final toy = await loadArt(signArt[sign] ?? 'star');
    paintStamp(
      canvas,
      middle: const Offset(540, 640),
      size: const Size(780, 900),
      ink: ink,
      turn: -.035,
      inside: (field) => _name(canvas, field, sign, ink),
    );
    paintToy(canvas, toy, const Rect.fromLTWH(235, 440, 720, 720));
    final below = writeLine(
      canvas,
      reading.title,
      top: 1130,
      size: 80,
      title: true,
      align: TextAlign.left,
    );
    writeLine(
      canvas,
      reading.text,
      top: below + 12,
      size: 42,
      align: TextAlign.left,
    );
    paintFooter(canvas, 'Sana ne çıktı?', ink, top: 1610);
    return [toy];
  });
}

void _name(Canvas canvas, Rect field, String? sign, StampInk ink) {
  if (sign != null) {
    paintFigure(
      canvas,
      sign,
      Rect.fromLTWH(field.left + 60, field.top + 190, field.width - 120, 260),
      alpha: .75,
    );
  }
  final below = writeLine(
    canvas,
    inCapitals(sign ?? 'Bugün'),
    top: field.top + 22,
    left: field.left + 36,
    width: field.width * .62,
    size: 118,
    title: true,
    fit: true,
    align: TextAlign.left,
    color: ink.deep,
  );
  writeLine(
    canvas,
    sign == null
        ? 'gökyüzünden bana'
        : 'burçların ${signs.indexOf(sign) + 1}. pulu',
    top: below - 16,
    left: field.left + 38,
    width: field.width * .62,
    size: 32,
    align: TextAlign.left,
    color: ink.deep,
  );
}
