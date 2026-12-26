import 'dart:typed_data';
import 'dart:ui';

import '../sky/share_card.dart';
import 'sky_year.dart';
import 'year_texts.dart';

Future<Uint8List> drawYearCard(SkyYear year) => drawStory((canvas) async {
  final (jupiter, saturn) = (await loadArt('jupiter'), await loadArt('saturn'));
  writeLine(
    canvas,
    '${year.year} gökyüzüm',
    top: 210,
    size: 104,
    title: true,
    fit: true,
  );
  for (final (toy, top, title, house) in [
    (jupiter, 400.0, 'Büyüdüğüm yer', SkyYear.mainHouse(year.jupiter)),
    (saturn, 950.0, 'Emek verdiğim yer', SkyYear.mainHouse(year.saturn)),
  ]) {
    const side = 300.0;
    canvas.drawImageRect(
      toy,
      Rect.fromLTWH(0, 0, toy.width.toDouble(), toy.height.toDouble()),
      Rect.fromLTWH(540 - side / 2, top, side, side),
      Paint()..filterQuality = FilterQuality.high,
    );
    final below = writeLine(canvas, title, top: top + 310, size: 48);
    writeLine(
      canvas,
      myHouses[house - 1],
      top: below + 4,
      size: 62,
      title: true,
    );
  }
  writeLine(canvas, 'Senin yılın ne anlatıyor?', top: 1540, size: 54);
  writeLine(canvas, 'Astro', top: 1640, size: 40);
  return [jupiter, saturn];
});
