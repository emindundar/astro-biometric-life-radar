import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../../ui/voice.dart';
import '../sky/sky_light.dart';

enum Trip { going, there, back }

class MailFlight extends StatefulWidget {
  const MailFlight({
    super.key,
    required this.trip,
    required this.lit,
    required this.litOnRight,
    required this.height,
    this.onTap,
  });

  final Trip trip;
  final double lit;
  final bool litOnRight;
  final double height;
  final VoidCallback? onTap;

  @override
  State<MailFlight> createState() => _MailFlightState();
}

class _MailFlightState extends State<MailFlight>
    with SingleTickerProviderStateMixin {
  late final _way = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  final _began = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_way.isAnimating || _way.isCompleted) return;
    if (widget.trip == Trip.there || MediaQuery.disableAnimationsOf(context)) {
      _way.value = 1;
    } else {
      _way.forward().whenCompleteOrCancel(() {
        if (!mounted || !_way.isCompleted) return;
        HapticFeedback.mediumImpact();
        if (widget.trip == Trip.going) sayOnLanding(Sound.star, _began);
      });
    }
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final moonSize = size.height * 0.62;
        final moon = Offset(size.width * 0.64, moonSize * 0.5);
        final ground = Offset(size.width * 0.38, size.height * 0.74);
        final bend = Offset(size.width * 0.06, size.height * 0.1);
        final isBack = widget.trip == Trip.back;
        Offset at(double t) =>
            ground * pow(1 - t, 2).toDouble() +
            bend * (2 * t * (1 - t)) +
            moon * (t * t);
        return AnimatedBuilder(
          animation: _way,
          builder: (_, _) {
            final eased = isBack
                ? 1 - Curves.easeOutCubic.transform(_way.value)
                : Curves.easeInOutCubic.transform(_way.value);
            final place = at(eased);
            final side = size.height * (0.5 - 0.36 * eased);
            final landed = Curves.elasticOut.transform(
              ((_way.value - 0.8) / 0.2).clamp(0, 1),
            );
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: moon.dx - moonSize / 2,
                  top: 0,
                  child: Transform.scale(
                    scale: isBack ? 1 : 0.94 + 0.06 * landed,
                    child: CustomPaint(
                      size: Size.square(moonSize),
                      painter: MoonPainter(
                        lit: widget.lit,
                        litOnRight: widget.litOnRight,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _Trail([
                      for (var i = 1; i <= 12; i++)
                        at((eased + (isBack ? i : -i) * 0.035).clamp(0, 1)),
                    ], sin(_way.value * pi)),
                  ),
                ),
                Positioned(
                  left: place.dx - side / 2,
                  top: place.dy - side / 2,
                  child: Transform.rotate(
                    angle: sin(eased * pi) * -0.5,
                    child: GestureDetector(
                      excludeFromSemantics: true,
                      onTap: widget.onTap,
                      child: Art('h03', size: side),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}

class _Trail extends CustomPainter {
  const _Trail(this.points, this.strength);

  final List<Offset> points;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, point) in points.indexed) {
      final fade = 1 - i / points.length;
      canvas.drawCircle(
        point + Offset(sin(i * 2.4) * 7, cos(i * 1.7) * 7),
        1.5 + 3.5 * fade,
        Paint()
          ..color = const Color(
            0xFFFFC53D,
          ).withValues(alpha: 0.9 * fade * strength),
      );
    }
  }

  @override
  bool shouldRepaint(_Trail old) =>
      old.strength != strength || old.points != points;
}
