import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../time/time_wheel.dart';
import '../time/touch.dart';
import 'birth_chart.dart';
import 'wheel.dart';

Map<Planet, double> spread(Map<Planet, double> places, double room) {
  final order = places.keys.toList()
    ..sort((a, b) => places[a]!.compareTo(places[b]!));
  final at = {...places};
  if (order.length < 2) return at;
  for (var round = 0; round < 200; round++) {
    var moved = false;
    for (final (i, planet) in order.indexed) {
      final next = order[(i + 1) % order.length];
      final gap = at[next]! - at[planet]! + (i == order.length - 1 ? 360 : 0);
      if (gap >= room - 0.01) continue;
      at[planet] = at[planet]! - (room - gap) / 2;
      at[next] = at[next]! + (room - gap) / 2;
      moved = true;
    }
    if (!moved) break;
  }
  return at;
}

typedef Spot = ({double at, bool isInner});

const _room = 16.0;

Map<Planet, Spot> seatsOnWheel(Map<Planet, double> places) {
  final at = spread(places, _room);
  final order = at.keys.toList()..sort((a, b) => at[a]!.compareTo(at[b]!));
  double before(int i) =>
      (at[order[i]]! - at[order[(i - 1) % order.length]]!) % 360;
  var first = 0;
  for (var i = 1; i < order.length; i++) {
    if (before(i) > before(first)) first = i;
  }
  final spots = <Planet, Spot>{};
  var isInner = false;
  for (var i = first; i < first + order.length; i++) {
    final planet = order[i % order.length];
    isInner = i != first && before(i % order.length) < 22 && !isInner;
    spots[planet] = (at: at[planet]!, isInner: isInner);
  }
  return spots;
}

class BirthWheel extends StatelessWidget {
  const BirthWheel(
    this.chart, {
    super.key,
    required this.open,
    required this.onOpen,
  });

  final BirthChart chart;
  final Planet open;
  final ValueChanged<Planet> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = min(
        box.maxWidth,
        max(MediaQuery.sizeOf(context).height * 0.46, 280.0),
      );
      final face = _Face(chart, side);
      final still = MediaQuery.disableAnimationsOf(context);
      return Center(
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapUp: (tap) {
            if (face.toyAt(tap.localPosition) case final toy?) onOpen(toy);
          },
          child: SizedBox.square(
            dimension: side,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder(
                    key: ValueKey(open),
                    tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                    duration: Duration(milliseconds: still ? 0 : 520),
                    curve: Curves.easeOutCubic,
                    builder: (_, drawn, _) => CustomPaint(
                      painter: _BirthPainter(
                        face,
                        open,
                        drawn,
                        Mood.of(context),
                        Theme.of(context).textTheme.labelMedium!,
                      ),
                    ),
                  ),
                ),
                for (final MapEntry(key: planet, value: spot)
                    in face.spots.entries)
                  Positioned(
                    left: spot.dx - side * 0.075,
                    top: spot.dy - side * 0.075,
                    child: AnimatedScale(
                      scale: planet == open ? 1 : 0.68,
                      duration: Duration(milliseconds: still ? 0 : 320),
                      curve: Curves.easeOutBack,
                      child: Art('tab_${planetArt[planet]}', size: side * 0.15),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Face {
  _Face(this.chart, this.side);

  final BirthChart chart;
  final double side;

  late final Offset centre = Offset(side / 2, side / 2);
  late final double r = side / 2;

  double turn(double longitude) => switch (chart.cusps) {
    final cusps? => pi - (longitude - cusps.first) * pi / 180,
    null =>
      -pi / 2 -
          (longitude -
                  (chart.seats[Planet.sun] ?? chart.seats.values.first).at) *
              pi /
              180,
  };

  Offset place(double longitude, double far) =>
      centre + Offset.fromDirection(turn(longitude), r * far);

  late final Map<Planet, Offset> spots = {
    for (final MapEntry(key: planet, value: (:at, :isInner)) in seatsOnWheel({
      for (final MapEntry(key: planet, value: seat) in chart.seats.entries)
        planet: seat.at,
    }).entries)
      planet: place(at, isInner ? 0.31 : 0.53),
  };

  Planet? toyAt(Offset at) {
    final nearest = spots.entries.reduce(
      (a, b) => (a.value - at).distance <= (b.value - at).distance ? a : b,
    );
    return (nearest.value - at).distance < 30 ? nearest.key : null;
  }
}

class _BirthPainter extends CustomPainter {
  _BirthPainter(this.face, this.open, this.drawn, this.mood, this.style);

  final _Face face;
  final Planet open;
  final double drawn;
  final Mood mood;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final (c, r, chart) = (face.centre, face.r, face.chart);
    final seat = chart.seats[open]!;
    paintSigns(canvas, c, r, face.turn, seat.sign, mood, style);
    canvas.drawCircle(
      c,
      r * 0.77,
      Paint()..color = mood.panel.withValues(alpha: 0.4),
    );
    if (chart.cusps case final cusps?) _houses(canvas, cusps, seat.house);
    for (final MapEntry(key: planet, value: (:at, sign: _, house: _, isBack: _))
        in chart.seats.entries) {
      final spot = face.place(at, chart.isTimed ? 0.66 : 0.76);
      canvas.drawCircle(
        spot,
        planet == open ? 5 : 3.5,
        Paint()..color = mood.text,
      );
      canvas.drawLine(
        spot,
        face.spots[planet]!,
        Paint()
          ..color = mood.text.withValues(alpha: planet == open ? 0.9 : 0.35)
          ..strokeWidth = 1.5,
      );
    }
    for (final link in chart.links) {
      final isOpen = link.a == open || link.b == open;
      final from = face.spots[link.a == open ? link.a : link.b]!;
      final to = face.spots[link.a == open ? link.b : link.a]!;
      canvas.drawLine(
        from,
        Offset.lerp(from, to, isOpen ? drawn : 1)!,
        Paint()
          ..color = mood.text.withValues(alpha: isOpen ? 0.9 : 0.12)
          ..strokeWidth = isOpen ? 3 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _houses(Canvas canvas, List<double> cusps, int? lit) {
    final (c, r) = (face.centre, face.r);
    for (final (i, cusp) in cusps.indexed) {
      final wide = (cusps[(i + 1) % 12] - cusp) % 360;
      final isLit = i + 1 == lit;
      if (isLit) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 0.715),
          face.turn(cusp),
          -wide * pi / 180,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.1
            ..color = mood.text,
        );
      }
      canvas.drawLine(
        face.place(cusp, 0.66),
        face.place(cusp, 0.77),
        Paint()
          ..color = mood.text.withValues(alpha: i % 3 == 0 ? 0.9 : 0.35)
          ..strokeWidth = i % 3 == 0 ? 3 : 1.5,
      );
      final label = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: style.copyWith(
            color: isLit ? mood.sky : mood.text,
            fontSize: r * 0.075,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        face.place(cusp + wide / 2, 0.715) -
            Offset(label.width / 2, label.height / 2),
      );
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_BirthPainter old) =>
      old.drawn != drawn ||
      old.open != open ||
      old.mood != mood ||
      old.face.side != face.side ||
      old.face.chart != face.chart;
}
