import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../stars/wheel.dart';
import 'touch.dart';

const planetArt = {
  Planet.sun: 'sun',
  Planet.moon: 'moon',
  Planet.mercury: 'mercury',
  Planet.venus: 'venus',
  Planet.mars: 'mars',
  Planet.jupiter: 'jupiter',
  Planet.saturn: 'saturn',
  Planet.uranus: 'uranus',
  Planet.neptune: 'neptune',
  Planet.pluto: 'pluto',
  Planet.rising: 'rising',
};

class TimeWheel extends StatefulWidget {
  const TimeWheel({
    super.key,
    required this.sky,
    required this.at,
    required this.held,
    required this.touches,
    required this.onHold,
    required this.onTurn,
    required this.onLetGo,
  });

  final LifeSky sky;
  final DateTime at;
  final Planet held;
  final List<Felt> touches;
  final ValueChanged<Planet> onHold;
  final ValueChanged<double> onTurn;
  final VoidCallback onLetGo;

  @override
  State<TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<TimeWheel> {
  double _last = 0;
  bool _moved = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = min(
        box.maxWidth,
        max(MediaQuery.sizeOf(context).height * 0.44, 280.0),
      );
      final TimeWheel(:held, :touches, :onHold, :onTurn, :onLetGo) = widget;
      final face = _Face(widget.sky, widget.at, held, side);
      return Center(
        child: RawGestureDetector(
          excludeFromSemantics: true,
          gestures: {
            _Grab: GestureRecognizerFactoryWithHandlers<_Grab>(
              () => _Grab(debugOwner: this),
              (grab) => grab
                ..isOnRing = face.isOnRing
                ..onStart = (drag) {
                  _moved = false;
                  if (face.toyAt(drag.localPosition) case final toy?) {
                    onHold(toy);
                  }
                  _last = (drag.localPosition - face.centre).direction;
                }
                ..onUpdate = (drag) {
                  final now = (drag.localPosition - face.centre).direction;
                  final moved = (_last - now + 3 * pi) % (2 * pi) - pi;
                  _last = now;
                  if (moved != 0) _moved = true;
                  onTurn(moved * 180 / pi);
                }
                ..onEnd = (_) {
                  if (_moved) onLetGo();
                },
            ),
          },
          child: SizedBox.square(
            dimension: side,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _TimePainter(
                        face,
                        touches,
                        Mood.of(context),
                        Theme.of(context).textTheme.labelMedium!,
                      ),
                    ),
                  ),
                ),
                for (final MapEntry(key: point, value: spot)
                    in face.homes.entries)
                  _toy(point, spot, side * 0.062, 0.85),
                for (final MapEntry(key: planet, value: spot)
                    in face.spots.entries)
                  if (planet != held) _toy(planet, spot, side * 0.095, 1),
                _toy(held, face.spots[held]!, side * 0.15, 1),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _toy(Planet planet, Offset spot, double size, double opacity) =>
      Positioned(
        left: spot.dx - size / 2,
        top: spot.dy - size / 2,
        child: Opacity(
          opacity: opacity,
          child: Art('tab_${planetArt[planet]}', size: size),
        ),
      );
}

class _Grab extends PanGestureRecognizer {
  _Grab({super.debugOwner});

  bool Function(Offset at) isOnRing = (_) => true;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      super.isPointerAllowed(event) && isOnRing(event.localPosition);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _Face {
  _Face(this.sky, this.at, this.held, this.side);

  final LifeSky sky;
  final DateTime at;
  final Planet held;
  final double side;

  late final Offset centre = Offset(side / 2, side / 2);
  late final double r = side / 2;
  late final double _start =
      signs.indexOf(signOf(sky.points[Planet.sun]!)) * 30 + 15;

  double turn(double longitude) => -pi / 2 - (longitude - _start) * pi / 180;

  Offset place(double longitude, double far) =>
      centre + Offset.fromDirection(turn(longitude), r * far);

  late final Map<Planet, Offset> homes = _spread(sky.points, 0.36, 0.13, 13);

  late final Map<Planet, Offset> spots = _spread(
    {for (final planet in sky.movers) planet: LifeSky.placeOf(planet, at)},
    0.67,
    0.15,
    17,
  );

  Map<Planet, Offset> _spread(
    Map<Planet, double> places,
    double far,
    double step,
    double room,
  ) {
    final order = places.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final spots = <Planet, Offset>{};
    var lane = 0;
    double? before;
    for (final MapEntry(key: planet, value: longitude) in order) {
      lane = before != null && longitude - before < room ? 1 - lane : 0;
      before = longitude;
      spots[planet] = place(longitude, far - lane * step);
    }
    return spots;
  }

  bool isOnRing(Offset at) {
    final far = (at - centre).distance / r;
    return far > 0.42 && far < 1.05;
  }

  Planet? toyAt(Offset at) {
    final nearest = spots.entries.reduce(
      (a, b) => (a.value - at).distance <= (b.value - at).distance ? a : b,
    );
    return (nearest.value - at).distance < 28 ? nearest.key : null;
  }
}

class _TimePainter extends CustomPainter {
  _TimePainter(this.face, this.touches, this.mood, this.style);

  final _Face face;
  final List<Felt> touches;
  final Mood mood;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final (c, r) = (face.centre, face.r);
    paintSigns(canvas, c, r, face.turn, face.sky.sign, mood, style);
    canvas.drawCircle(
      c,
      r * 0.77,
      Paint()..color = mood.panel.withValues(alpha: 0.4),
    );
    canvas.drawCircle(
      c,
      r * 0.44,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = mood.text.withValues(alpha: 0.18),
    );
    for (final (:touch, :miss) in touches) {
      if (touch.mover != face.held) continue;
      final near = 1 - miss.abs() / reachOf(touch.mover);
      canvas.drawLine(
        face.spots[touch.mover]!,
        face.homes[touch.point]!,
        Paint()
          ..color = mood.text.withValues(alpha: 0.25 + 0.75 * near)
          ..strokeWidth = 1.5 + 3 * near
          ..strokeCap = StrokeCap.round,
      );
    }
    final year = TextPainter(
      text: TextSpan(
        text: '${face.at.year}',
        style: style.copyWith(
          color: mood.text,
          fontSize: r * 0.13,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    year.paint(canvas, c - Offset(year.width / 2, year.height / 2));
    year.dispose();
  }

  @override
  bool shouldRepaint(_TimePainter old) =>
      old.face.at != face.at ||
      old.face.held != face.held ||
      old.face.side != face.side ||
      old.face.sky != face.sky ||
      old.mood != mood;
}
