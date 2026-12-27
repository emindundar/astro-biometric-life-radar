import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'share_card.dart';
import 'stamp.dart';

Future<Uint8List> drawMemoryCard(Uint8List photo, String caption) =>
    drawStory((canvas) async {
      final codec = await ui.instantiateImageCodec(photo);
      final picture = (await codec.getNextFrame()).image;
      codec.dispose();
      final pilo = await loadArt('gaze');

      paintStamp(
        canvas,
        middle: const Offset(540, 740),
        size: const Size(880, 1060),
        ink: nightInk,
        turn: -.035,
        inside: (field) => paintImage(
          canvas: canvas,
          rect: field,
          image: picture,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
        isStruck: false,
      );
      paintToy(canvas, pilo, const Rect.fromLTWH(660, 1000, 400, 400));
      writeLine(
        canvas,
        caption,
        top: 1330,
        size: 84,
        title: true,
        align: TextAlign.left,
      );
      paintFooter(canvas, 'Aynı gökyüzüne sen de bak', nightInk);
      return [picture, pilo];
    });
