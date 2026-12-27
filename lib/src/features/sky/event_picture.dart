import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'sky_events.dart';

class EventPicture extends StatelessWidget {
  const EventPicture(
    this.event, {
    super.key,
    this.size = 76,
    this.plays = true,
  });

  final SkyEvent event;
  final double size;
  final bool plays;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: plays ? 0.0 : 1.0, end: 1.0),
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 1600,
    ),
    curve: Curves.easeInOutCubic,
    builder: (_, time, _) => CustomPaint(
      size: Size.square(size),
      painter: EventPainter(event.kind, event.amount, time),
    ),
  );
}

class EventPainter extends CustomPainter {
  const EventPainter(this.kind, this.amount, this.time);

  final SkyEventKind kind;
  final double amount;
  final double time;

  static const _cream = Color(0xFFFFE9B8), _gold = Color(0xFFFFC857);
  static const _copper = Color(0xFFB4532F);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 100;
    canvas
      ..save()
      ..scale(unit)
      ..clipPath(Path()..addOval(Rect.fromCircle(center: _middle, radius: 50)))
      ..drawRect(const Rect.fromLTWH(0, 0, 100, 100), Paint()..color = night);
    paintDust(canvas, const Size.square(100), seed: 7, count: 16, unit: 0.9);
    switch (kind) {
      case SkyEventKind.moonEclipse:
        _moonEclipse(canvas);
      case SkyEventKind.sunEclipse:
        _sunEclipse(canvas);
      case SkyEventKind.meteors:
        _meteors(canvas);
      case SkyEventKind.meeting:
        _meeting(canvas);
    }
    canvas.restore();
  }

  static const _middle = Offset(50, 50);

  void _light(Canvas canvas, Offset at, double radius, Color color) => canvas
    ..drawCircle(
      at,
      radius * 1.9,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.45), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: radius * 1.9)),
    )
    ..drawCircle(at, radius, Paint()..color = color);

  void _moonEclipse(Canvas canvas) {
    const radius = 25.0;
    _light(canvas, _middle, radius, _cream);
    canvas
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: _middle, radius: radius)),
      )
      ..drawCircle(
        Offset(50 - 100 + time * (amount < 1 ? 62 : 100), 50),
        44,
        Paint()..color = _copper.withValues(alpha: 0.92),
      )
      ..restore();
  }

  void _sunEclipse(Canvas canvas) {
    const radius = 24.0;
    _light(canvas, _middle, radius, _gold);
    final gap = 2 * radius * (1 - amount * time);
    canvas.drawCircle(
      _middle + Offset(gap * 0.8, -gap * 0.6),
      radius * 1.01,
      Paint()..color = night,
    );
  }

  void _meteors(Canvas canvas) {
    const paths = [
      (Offset(72, 14), 0.0),
      (Offset(52, 24), 0.25),
      (Offset(88, 34), 0.45),
    ];
    for (final (from, delay) in paths) {
      final part = ((time - delay) / 0.55).clamp(0.0, 1.0);
      if (part == 0) continue;
      final head = from + const Offset(-34, 42) * part;
      final tail = from + const Offset(-34, 42) * math.max(0, part - 0.75);
      canvas
        ..drawLine(
          tail,
          head,
          Paint()
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_cream.withValues(alpha: 0), _cream],
            ).createShader(Rect.fromPoints(tail, head)),
        )
        ..drawCircle(head, 2.4, Paint()..color = Colors.white);
    }
  }

  void _meeting(Canvas canvas) {
    final gap = 13 + amount * 2 + (1 - time) * 22;
    _light(canvas, _middle - Offset(gap, -6), 10, _cream);
    _light(canvas, _middle + Offset(gap, -6), 6, _gold);
  }

  @override
  bool shouldRepaint(EventPainter old) =>
      old.time != time || old.kind != kind || old.amount != amount;
}
