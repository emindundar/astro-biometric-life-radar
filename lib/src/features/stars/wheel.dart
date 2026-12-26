import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import 'reading.dart';
import 'reading_texts.dart';

const moverColors = {
  Mover.moon: Color(0xFFF6E7B4),
  Mover.sun: Color(0xFFFFB627),
  Mover.mercury: Color(0xFF7CC6FE),
  Mover.venus: Color(0xFFFF9EBB),
  Mover.mars: Color(0xFFFF6B4A),
  Mover.jupiter: Color(0xFFE0A875),
  Mover.saturn: Color(0xFFB9A7E8),
};

const _elements = [
  Color(0xFFFF9B71),
  Color(0xFF9CCB86),
  Color(0xFF8ED1E6),
  Color(0xFF9AA5F0),
];

void paintSigns(
  Canvas canvas,
  Offset c,
  double r,
  double Function(double longitude) turn,
  String? mine,
  Mood mood,
  TextStyle style,
) {
  for (final (i, sign) in signs.indexed) {
    final isMine = sign == mine;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.89),
      turn(i * 30 + 29.2),
      28.4 * pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * (isMine ? 0.21 : 0.17)
        ..color = _elements[i % 4].withValues(alpha: isMine ? 1 : 0.55),
    );
    final label = TextPainter(
      text: TextSpan(
        text: sign,
        style: style.copyWith(
          color: isMine ? ink : mood.text,
          fontSize: r * 0.085,
          fontWeight: isMine ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final way = turn(i * 30 + 15);
    final flip = sin(way) > 0.01;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(way + (flip ? -pi / 2 : pi / 2))
      ..translate(0, r * (flip ? 0.89 : -0.89));
    label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
    canvas.restore();
    label.dispose();
  }
}

class Wheel extends StatelessWidget {
  const Wheel(this.reading, {super.key});

  final Reading reading;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      image: true,
      label: 'Bugünün gökyüzü çemberi. ${reading.why}',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: AspectRatio(
            aspectRatio: 1,
            child: TweenAnimationBuilder(
              tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
              duration: Duration(milliseconds: still ? 0 : 1600),
              curve: Curves.easeOutCubic,
              builder: (_, t, _) => CustomPaint(
                painter: WheelPainter(
                  reading,
                  t,
                  Mood.of(context),
                  Theme.of(context).textTheme.labelMedium!,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WheelPainter extends CustomPainter {
  WheelPainter(this.reading, this.t, this.mood, this.style);

  final Reading reading;
  final double t;
  final Mood mood;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final mine = reading.natal.sun;
    final start = signs.indexOf(mine ?? signs.first) * 30 + 15;
    double turn(double longitude) =>
        -pi / 2 - (longitude - start) * pi / 180 - (1 - t) * 2.2;
    Offset at(double longitude, double far) =>
        c + Offset.fromDirection(turn(longitude), r * far);

    paintSigns(canvas, c, r, turn, mine, mood, style);
    canvas.drawCircle(
      c,
      r * 0.76,
      Paint()..color = mood.panel.withValues(alpha: 0.35),
    );
    final meeting = reading.meeting;
    for (final lit in [false, true]) {
      for (final MapEntry(key: point, value: place)
          in reading.natal.points.entries) {
        if (lit != (meeting == null || meeting.point == point)) continue;
        _ball(
          canvas,
          at(place, 0.42),
          r * (meeting?.point == point ? 0.06 : 0.032),
          moverColors[Mover.values.asNameMap()[point.name]] ?? _elements.first,
          lit,
        );
      }
      for (final MapEntry(key: mover, value: place) in reading.now.entries) {
        if (lit != (meeting == null || meeting.mover == mover)) continue;
        _ball(
          canvas,
          at(place, 0.67),
          r * (meeting?.mover == mover ? 0.075 : 0.04),
          moverColors[mover]!,
          lit,
        );
      }
    }
    if (meeting != null) {
      final from = at(reading.now[meeting.mover]!, 0.67);
      final to = at(reading.natal.points[meeting.point]!, 0.42);
      final way = to - from;
      final drawn = ((t - 0.5) * 2).clamp(0.0, 1.0);
      final skip = way / max(way.distance, 1) * r * 0.09;
      if (way.distance > r * 0.2) {
        canvas.drawLine(
          from + skip,
          from + skip + (way - skip * 1.8) * drawn,
          Paint()
            ..color = mood.text
            ..strokeWidth = r * 0.018
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _ball(Canvas canvas, Offset at, double size, Color color, bool lit) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        colors: [
          Color.lerp(color, Colors.white, 0.6)!,
          color,
          Color.lerp(color, night, 0.35)!,
        ],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: at, radius: size));
    if (!lit) paint.color = Colors.black.withValues(alpha: 0.55);
    canvas.drawCircle(at, size, paint);
  }

  @override
  bool shouldRepaint(WheelPainter old) =>
      old.t != t || old.mood != mood || old.reading != reading;
}

String wheelLegend(Reading reading) => switch (reading.meeting) {
  final m? =>
    'Dıştaki toplar bugünün gökyüzü, içtekiler doğduğun an. '
        'Çizgi, ${moverNames[m.mover]} ile sende ona cevap veren yeri bağlıyor.',
  null => 'Dıştaki toplar bugünün gökyüzü, içtekiler doğduğun an.',
};
