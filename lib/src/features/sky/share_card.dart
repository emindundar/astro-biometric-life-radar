import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../ui/film.dart';
import '../../ui/toy.dart';
import 'sky.dart';
import 'sky_painter.dart';
import 'stamp.dart';

final shareProvider = Provider<Future<void> Function(Uint8List png, Rect from)>(
  (_) =>
      (png, from) => SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(png, mimeType: 'image/png', name: 'astro.png'),
          ],
          fileNameOverrides: const ['astro.png'],
          sharePositionOrigin: from,
        ),
      ),
);

Future<Uint8List> drawShareCard(SkyPage page) => drawStory((canvas) async {
  final pilo = await loadArt('gaze');
  paintStamp(
    canvas,
    middle: const Offset(540, 690),
    size: const Size(840, 960),
    ink: nightInk,
    turn: -.035,
    inside: (field) {
      canvas
        ..drawRect(field, Paint()..color = const Color(0xCC1B1440))
        ..save()
        ..translate(field.left + 50, field.top + 90);
      SkyPainter(
        page,
        arrival: const AlwaysStoppedAnimation(1),
        plain: const Color(0xFFFFD98A),
      ).paint(canvas, Size.square(field.width - 100));
      canvas.restore();
    },
    isStruck: false,
  );
  paintToy(canvas, pilo, const Rect.fromLTWH(640, 880, 420, 420));
  final below = writeLine(
    canvas,
    '${page.figure.name}!',
    top: 1240,
    size: 124,
    title: true,
    fit: true,
    align: TextAlign.left,
  );
  writeLine(
    canvas,
    'Yedi günde gökyüzümde bu belirdi.',
    top: below,
    size: 46,
    align: TextAlign.left,
  );
  paintFooter(canvas, 'Seninki ne çizecek?', nightInk);
  return [pilo];
});

void paintToy(Canvas canvas, ui.Image toy, Rect place) => paintImage(
  canvas: canvas,
  rect: place,
  image: toy,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.high,
);

Future<ui.Image> loadArt(String name) async {
  final reel = await FilmReel.open(name);
  final recorder = ui.PictureRecorder();
  reel.paint(Canvas(recorder), const Rect.fromLTWH(0, 0, 900, 900));
  final picture = recorder.endRecording();
  final image = await picture.toImage(900, 900);
  picture.dispose();
  reel.dispose();
  return image;
}

Future<Uint8List> drawStory(
  Future<List<ui.Image>> Function(Canvas canvas) scene, {
  StampInk ink = nightInk,
}) async {
  const size = Size(1080, 1920);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final all = Offset.zero & size;
  canvas.drawRect(
    all,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(540, 760), 1350, [
        ink.dusk,
        ink.deep,
      ]),
  );
  paintDust(canvas, size, seed: 3, count: 130, unit: 2.2);
  final loaded = await scene(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  for (final used in [...loaded, image]) {
    used.dispose();
  }
  picture.dispose();
  return png!.buffer.asUint8List();
}

double writeLine(
  Canvas canvas,
  String text, {
  required double top,
  required double size,
  bool title = false,
  bool fit = false,
  double left = 80,
  double width = 920,
  TextAlign align = TextAlign.center,
  Color? color,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: title ? 'Baloo2' : 'Nunito',
        fontWeight: title ? FontWeight.w800 : FontWeight.w700,
        fontSize: size,
        height: 1.15,
        color: color ?? paper,
      ),
    ),
    textAlign: align,
    textDirection: TextDirection.ltr,
  );
  if (fit) {
    painter.layout();
    if (painter.width > width) {
      painter.textScaler = TextScaler.linear((width - 1) / painter.width);
    }
  }
  painter.layout(minWidth: width, maxWidth: width);
  painter.paint(canvas, Offset(left, top));
  final bottom = top + painter.height;
  painter.dispose();
  return bottom;
}

class ShareButton extends ConsumerStatefulWidget {
  const ShareButton(
    this.label, {
    super.key,
    this.quiet = false,
    required this.draw,
  });

  final String label;
  final bool quiet;
  final Future<Uint8List> Function() draw;

  @override
  ConsumerState<ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends ConsumerState<ShareButton> {
  bool _busy = false;

  Future<void> _share() async {
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final picture = await widget.draw();
      if (!mounted) return;
      await ref.read(shareProvider)(picture, from);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Paylaşılamadı. Yeniden dene.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.quiet
      ? TextButton(onPressed: _busy ? null : _share, child: Text(widget.label))
      : PushButton.text(widget.label, onPressed: _busy ? null : _share);
}
