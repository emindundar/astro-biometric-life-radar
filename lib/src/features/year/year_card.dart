import 'package:flutter/services.dart';

import '../sky/share_card.dart';
import '../sky/stamp.dart';
import 'sky_year.dart';
import 'year_texts.dart';

Future<Uint8List> drawYearCard(SkyYear year) => drawStory((canvas) async {
  final toys = [await loadArt('jupiter'), await loadArt('saturn')];
  writeLine(
    canvas,
    '${year.year} gökyüzüm',
    top: 190,
    size: 112,
    title: true,
    fit: true,
    align: TextAlign.left,
  );
  for (final (i, (middle, turn, ink, title, house)) in [
    (
      const Offset(540, 620),
      -.025,
      inkOf('Koç'),
      'Büyüdüğüm yer',
      SkyYear.mainHouse(year.jupiter),
    ),
    (
      const Offset(540, 1200),
      .025,
      inkOf('İkizler'),
      'Emek verdiğim yer',
      SkyYear.mainHouse(year.saturn),
    ),
  ].indexed) {
    paintStamp(
      canvas,
      middle: middle,
      size: const Size(900, 540),
      ink: ink,
      turn: turn,
      isStruck: i == 0,
      inside: (field) {
        final below = writeLine(
          canvas,
          title,
          top: field.top + 34,
          left: field.left + 40,
          width: 480,
          size: 38,
          align: TextAlign.left,
          color: ink.deep,
        );
        writeLine(
          canvas,
          myHouses[house - 1],
          top: below + 6,
          left: field.left + 40,
          width: 400,
          size: 66,
          title: true,
          align: TextAlign.left,
          color: ink.deep,
        );
      },
    );
    paintToy(
      canvas,
      toys[i],
      Rect.fromCenter(
        center: middle + const Offset(230, 70),
        width: 440,
        height: 440,
      ),
    );
  }
  paintFooter(canvas, 'Senin yılın ne anlatıyor?', nightInk, top: 1580);
  return toys;
});
