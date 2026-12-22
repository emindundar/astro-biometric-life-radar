import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'toy.dart';

/// A shower of paper over [child] whenever [burst] grows past the last one, so
/// the same reason never drops it twice. Nothing falls when the phone asks for less motion.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.burst, required this.child});

  final int burst;
  final Widget child;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fall();
  }

  @override
  void didUpdateWidget(Confetti old) {
    super.didUpdateWidget(old);
    _fall();
  }

  int _last = 0;

  void _fall() {
    if (widget.burst <= _last || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _last = widget.burst;
    _time.forward(from: 0);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      IgnorePointer(child: CustomPaint(painter: _Paper(_time))),
    ],
  );
}

class _Paper extends CustomPainter {
  _Paper(this.time) : super(repaint: time);

  final Animation<double> time;

  static final _colors = [...energyAccents.values, coral, Colors.white];

  @override
  void paint(Canvas canvas, Size size) {
    if (time.value == 0 || time.value == 1) return;
    final random = Random(7); // the same shower on every frame
    for (var i = 0; i < 70; i++) {
      final x = random.nextDouble();
      final start = random.nextDouble() * 0.35;
      final speed = 0.8 + random.nextDouble() * 0.6;
      final sway = random.nextDouble() * 2 * pi;
      final t = (time.value - start) / (1 - 0.35);
      if (t < 0) continue;
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(
          alpha: ((1 - t) * 4).clamp(0, 1),
        );
      canvas
        ..save()
        ..translate(
          x * size.width + 22 * sin(sway + t * 9),
          -20 + t * speed * size.height,
        )
        ..rotate(sway + t * 7)
        // Turning over in the air makes it thin, then wide.
        ..scale(1, cos(sway + t * 16));
      i.isEven
          ? canvas.drawRRect(
              RRect.fromRectAndRadius(
                const Rect.fromLTWH(-5, -7, 10, 14),
                const Radius.circular(3),
              ),
              paint,
            )
          : canvas.drawCircle(Offset.zero, 5, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Paper old) => false;
}
