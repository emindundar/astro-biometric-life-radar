import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'sky.dart';

/// Draws one figure and what it has of its seven stars.
class SkyPainter extends CustomPainter {
  SkyPainter(this.page, {required this.arrival, this.selected, this.plain})
    : super(repaint: arrival);

  /// When the newest star touches down, and when its lines are drawn.
  static const lands = 0.45;
  static const drawn = 0.85;

  final SkyPage page;
  final Animation<double> arrival;
  final int? selected;

  /// One colour for all stars, when their energies are nobody's business.
  final Color? plain;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    // Smaller in the summary's preview, never thinner than visible.
    final unit = math.max(size.width / 360, 0.4);

    paintDust(canvas, size, seed: page.figure.name.length, unit: unit);

    final last = page.stars.length - 1;
    final fall = Curves.easeIn.transform((arrival.value / lands).clamp(0, 1));
    final draw = Curves.easeInOut.transform(
      ((arrival.value - lands) / (drawn - lands)).clamp(0, 1),
    );

    final line = Paint()
      ..color = Colors.white.withValues(alpha: page.isComplete ? 0.85 : 0.45)
      ..strokeWidth = (page.isComplete ? 3.5 : 2.5) * unit
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in page.figure.edges) {
      if (a > last || b > last) continue;
      final fresh = a == last || b == last;
      // The new star reaches out to its neighbours.
      final from = page.figure.points[a == last ? a : b] * scale;
      final to = page.figure.points[a == last ? b : a] * scale;
      final part = fresh ? draw : 1.0;
      if (part > 0) {
        canvas.drawLine(from, Offset.lerp(from, to, part)!, line);
      }
    }

    for (final (i, star) in page.stars.indexed) {
      final home = page.figure.points[i] * scale;
      final color = plain ?? energyAccents[star.energy]!;
      if (i == last && fall < 1) {
        // A shooting star from the upper left, with its tail.
        final start = Offset(-0.15 * size.width, -0.25 * size.width);
        final at = Offset.lerp(start, home, fall)!;
        final tail = Offset.lerp(start, home, math.max(0, fall - 0.3))!;
        canvas.drawLine(
          tail,
          at,
          Paint()
            ..strokeWidth = 6 * unit
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              colors: [color.withValues(alpha: 0), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(Rect.fromPoints(tail, at)),
        );
        _star(canvas, at, 11 * unit, color);
        continue;
      }
      // It swells for a moment where it lands.
      final settle = i == last ? math.sin(math.pi * draw) * 0.6 : 0.0;
      final size_ = (i == selected ? 17 : 12) * unit * (1 + settle);
      _star(canvas, home, size_, color);
    }
  }

  void _star(Canvas canvas, Offset at, double r, Color color) {
    canvas.drawCircle(
      at,
      r * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: r * 2.4)),
    );
    // Five soft points, like the toy star of the daily card.
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = math.pi * (i / 5 - 0.5);
      final p =
          at + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * .55);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    final light = Color.lerp(color, Colors.white, 0.45)!;
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = light
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = r * 0.35,
      )
      ..drawPath(path, Paint()..color = light);
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.page != page || old.selected != selected;
}
