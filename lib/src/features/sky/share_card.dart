import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../ui/toy.dart';
import 'sky.dart';
import 'sky_painter.dart';

/// Hands a PNG to the phone's own share sheet; the user picks where it goes.
final shareProvider = Provider<Future<void> Function(Uint8List png, Rect from)>(
  (_) =>
      (png, from) => SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(png, mimeType: 'image/png', name: 'gokyuzum.png'),
          ],
          fileNameOverrides: const ['gokyuzum.png'],
          sharePositionOrigin: from,
        ),
      ),
);

/// A finished figure as a tall picture for stories. Carries the figure and
/// nothing about the user: no birth data, no dates, and all stars in one
/// colour, because their colours would tell the energies.
Future<Uint8List> drawShareCard(SkyPage page) async {
  const size = Size(1080, 1920);
  final bytes = await rootBundle.load('assets/art/gaze.webp');
  final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
  final pilo = (await codec.getNextFrame()).image;
  codec.dispose();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final all = Offset.zero & size;
  canvas.drawRect(
    all,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [night, Mood.dark.low, Mood.dark.high],
      ).createShader(all),
  );
  paintDust(canvas, const Size(1080, 1400), seed: 3, count: 150, unit: 2.4);

  // Story apps cover the top 250 and the bottom 250 with their own buttons.
  _write(canvas, '${page.figure.name}!', top: 250, size: 118, title: true);
  _write(canvas, 'Gökyüzümde bu belirdi.', top: 396, size: 44);

  canvas
    ..save()
    ..translate(160, 470);
  SkyPainter(
    page,
    arrival: const AlwaysStoppedAnimation(1),
    plain: const Color(0xFFFFD98A),
  ).paint(canvas, const Size.square(760));
  canvas.restore();

  // The hill, and Pilo on it looking up.
  canvas.drawOval(
    const Rect.fromLTWH(-360, 1370, 1800, 1200),
    Paint()..color = const Color(0xFF5B3A55),
  );
  const seat = Rect.fromLTWH(350, 1130, 380, 380);
  canvas.drawRect(
    seat.inflate(160),
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x47FFE3A0), Color(0x00FFE3A0)],
      ).createShader(seat.inflate(160)),
  );
  paintImage(
    canvas: canvas,
    rect: seat,
    image: pilo,
    filterQuality: FilterQuality.high,
  );
  _write(canvas, 'Her güne bir yıldız.', top: 1500, size: 44);
  _write(canvas, 'Seninki ne çizecek?', top: 1552, size: 60, title: true);
  _write(canvas, 'Astro', top: 1640, size: 40);

  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  for (final used in [pilo, image]) {
    used.dispose();
  }
  picture.dispose();
  return png!.buffer.asUint8List();
}

void _write(
  Canvas canvas,
  String text, {
  required double top,
  required double size,
  bool title = false,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: title ? 'Baloo2' : 'Nunito',
        fontWeight: title ? FontWeight.w800 : FontWeight.w700,
        fontSize: size,
        height: 1.15,
        color: Mood.dark.text,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(minWidth: 920, maxWidth: 920);
  painter
    ..paint(canvas, Offset(80, top))
    ..dispose();
}
