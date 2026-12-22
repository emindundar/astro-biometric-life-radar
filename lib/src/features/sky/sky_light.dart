import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'sky_now.dart';

/// The sun or the moon where it stands now: east on the left, highest in the
/// middle, west on the right. At night without a moon there is nothing.
class SkyLight extends StatelessWidget {
  const SkyLight(this.sky, {super.key});

  final SkyNow sky;

  static const _size = 60.0;

  @override
  Widget build(BuildContext context) {
    final at = sky.place(sky.isDay ? 'sun' : 'moon');
    if (at == null || at.altitude < 0) return const SizedBox.shrink();
    // Up one side, across the top and down the other: an arc with square
    // shoulders goes around the words and Pilo.
    final turn = (at.hourAngle + 90).clamp(4, 176) * pi / 180;
    final along = -cos(turn).sign * pow(cos(turn).abs(), 0.2);
    final up = pow(sin(turn), 0.2);
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => TweenAnimationBuilder<double>(
          // It comes up from behind the hill to its place.
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: still ? 0 : 900),
          curve: Curves.easeOutBack,
          builder: (_, risen, child) => Stack(
            children: [
              Positioned(
                left:
                    box.maxWidth *
                        (0.5 + 0.415 * along * (sky.isSouthern ? -1 : 1)) -
                    _size / 2,
                top: box.maxHeight * (0.5 - 0.36 * up * risen) - _size / 2,
                child: child!,
              ),
            ],
          ),
          child: sky.isDay
              ? const Art('sun', size: _size)
              : CustomPaint(
                  size: const Size.square(_size),
                  painter: MoonPainter(
                    lit: sky.moonLit,
                    litOnRight: sky.moonGrows != sky.isSouthern,
                  ),
                ),
        ),
      ),
    );
  }
}

/// The moon with its real face.
class MoonPainter extends CustomPainter {
  const MoonPainter({required this.lit, required this.litOnRight});

  final double lit;
  final bool litOnRight;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.36;
    canvas.translate(size.width / 2, size.height / 2);
    if (!litOnRight) canvas.scale(-1, 1);
    final disc = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas
      ..drawCircle(
        Offset.zero,
        r * 1.2,
        Paint()
          ..color = const Color(0xFFFFE9B8).withValues(alpha: 0.45 * lit)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.4),
      )
      ..drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF6B6A9C));
    // The bright half, then the edge of the shadow: half an ellipse that
    // bulges into the light before the half moon and out of it after.
    final edge = Rect.fromCenter(
      center: Offset.zero,
      width: 2 * r * (1 - 2 * lit).abs(),
      height: 2 * r,
    );
    final light = Path()
      ..arcTo(disc, -pi / 2, pi, true)
      ..arcTo(edge, pi / 2, lit < 0.5 ? -pi : pi, false)
      ..close();
    canvas
      ..drawPath(light, Paint()..color = const Color(0xFFFFF1CF))
      ..clipPath(light);
    final crater = Paint()..color = const Color(0xFFEBD6A4);
    for (final (x, y, size) in const [
      (0.35, -0.35, 0.2),
      (-0.3, 0.1, 0.26),
      (0.3, 0.45, 0.14),
      (-0.2, -0.6, 0.12),
    ]) {
      canvas.drawCircle(Offset(x * r, y * r), size * r, crater);
    }
  }

  @override
  bool shouldRepaint(MoonPainter old) =>
      old.lit != lit || old.litOnRight != litOnRight;
}
