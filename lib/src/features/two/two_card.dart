import 'package:flutter/services.dart';

import '../sky/share_card.dart';
import '../sky/stamp.dart';
import 'two.dart';

const _ink = (
  deep: Color(0xFF260B33),
  dusk: Color(0xFF7A2F7E),
  light: Color(0xFFFFDCC8),
  field: Color(0xFFF291B5),
);

Future<Uint8List> drawTwoCard(Two two) => drawStory(ink: _ink, (canvas) async {
  final duo = await loadArt('duo');
  paintStamp(
    canvas,
    middle: const Offset(540, 650),
    size: const Size(880, 880),
    ink: _ink,
    turn: -.03,
    inside: (field) {
      final below = writeLine(
        canvas,
        'Ben ve ${two.person.name}',
        top: field.top + 28,
        left: field.left + 36,
        width: field.width * .6,
        size: 72,
        title: true,
        fit: true,
        align: TextAlign.left,
        color: _ink.deep,
      );
      writeLine(
        canvas,
        'ikimizin pulu',
        top: below - 8,
        left: field.left + 38,
        width: field.width * .6,
        size: 32,
        align: TextAlign.left,
        color: _ink.deep,
      );
    },
  );
  paintToy(canvas, duo, const Rect.fromLTWH(120, 330, 860, 860));
  final below = writeLine(
    canvas,
    two.title!.name,
    top: 1140,
    size: 116,
    title: true,
    fit: true,
    align: TextAlign.left,
  );
  writeLine(
    canvas,
    two.title!.line,
    top: below,
    size: 46,
    align: TextAlign.left,
  );
  paintFooter(canvas, 'Sizinki ne çıkacak?', _ink);
  return [duo];
});
