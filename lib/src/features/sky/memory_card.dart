import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'share_card.dart';

Future<Uint8List> drawMemoryCard(Uint8List photo, String caption) =>
    drawStory((canvas) async {
      final codec = await ui.instantiateImageCodec(photo);
      final picture = (await codec.getNextFrame()).image;
      codec.dispose();
      final pilo = await loadArt('gaze');

      const frame = Rect.fromLTWH(-440, -600, 880, 1200);
      canvas
        ..save()
        ..translate(540, 800)
        ..rotate(-0.035)
        ..drawRRect(
          RRect.fromRectAndRadius(
            frame.shift(const Offset(0, 18)),
            const Radius.circular(28),
          ),
          Paint()
            ..color = const Color(0x66000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(frame, const Radius.circular(28)),
          Paint()..color = const Color(0xFFFFF8EC),
        );
      paintImage(
        canvas: canvas,
        rect: const Rect.fromLTWH(-400, -560, 800, 940),
        image: picture,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      );
      writeLine(
        canvas,
        caption,
        left: -400,
        width: 800,
        top: 440,
        size: 64,
        title: true,
        fit: true,
        color: const Color(0xFF3A2A4D),
      );
      canvas.restore();

      paintImage(
        canvas: canvas,
        rect: const Rect.fromLTWH(660, 1290, 380, 380),
        image: pilo,
        filterQuality: FilterQuality.high,
      );
      writeLine(
        canvas,
        'Aynı gökyüzüne\nsen de bak.',
        left: 80,
        width: 600,
        top: 1480,
        size: 60,
        title: true,
      );
      writeLine(canvas, 'Astro', left: 80, width: 600, top: 1640, size: 40);
      return [picture, pilo];
    });
