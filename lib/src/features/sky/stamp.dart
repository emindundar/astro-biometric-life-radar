import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../chart/natal_chart.dart';
import 'look_up.dart' show figures;
import 'share_card.dart';
import 'star_data.dart';

typedef StampInk = ({Color deep, Color dusk, Color light, Color field});

const nightInk = (
  deep: Color(0xFF17102F),
  dusk: Color(0xFF45308A),
  light: Color(0xFFC3B3FF),
  field: Color(0xFF7A63D6),
);

const _inks = [
  (
    deep: Color(0xFF2B0E26),
    dusk: Color(0xFF8A2A3C),
    light: Color(0xFFFFC98F),
    field: Color(0xFFFF7A5C),
  ),
  (
    deep: Color(0xFF0B2526),
    dusk: Color(0xFF22614A),
    light: Color(0xFFDDEB9A),
    field: Color(0xFF5DB277),
  ),
  (
    deep: Color(0xFF141A4A),
    dusk: Color(0xFF3B55B8),
    light: Color(0xFFD5EDFF),
    field: Color(0xFF79A5F7),
  ),
  (
    deep: Color(0xFF07203A),
    dusk: Color(0xFF14667F),
    light: Color(0xFFB4F5E4),
    field: Color(0xFF34AFC0),
  ),
];

const paper = Color(0xFFFFF8EC);

StampInk inkOf(String? sign) =>
    sign == null ? nightInk : _inks[signs.indexOf(sign) % 4];

String inCapitals(String words) =>
    words.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

Path stampEdge(Rect stamp, {double tooth = 40}) {
  var edge = Path()..addRect(stamp);
  final holes = Path();
  final (across, down) = (
    (stamp.width / tooth).round(),
    (stamp.height / tooth).round(),
  );
  for (var i = 0; i <= across; i++) {
    final x = stamp.left + stamp.width * i / across;
    for (final y in [stamp.top, stamp.bottom]) {
      holes.addOval(Rect.fromCircle(center: Offset(x, y), radius: tooth * .3));
    }
  }
  for (var i = 1; i < down; i++) {
    final y = stamp.top + stamp.height * i / down;
    for (final x in [stamp.left, stamp.right]) {
      holes.addOval(Rect.fromCircle(center: Offset(x, y), radius: tooth * .3));
    }
  }
  return edge = Path.combine(PathOperation.difference, edge, holes);
}

void paintStamp(
  Canvas canvas, {
  required Offset middle,
  required Size size,
  required StampInk ink,
  required void Function(Rect field) inside,
  double turn = 0,
  double tooth = 40,
  String? value,
  bool isStruck = true,
}) {
  final stamp = Rect.fromCenter(
    center: Offset.zero,
    width: size.width,
    height: size.height,
  );
  final edge = stampEdge(stamp, tooth: tooth);
  final field = stamp.deflate(tooth * 1.15);
  canvas
    ..save()
    ..translate(middle.dx, middle.dy)
    ..rotate(turn)
    ..drawPath(
      edge.shift(Offset(0, tooth * .7)),
      Paint()
        ..color = const Color(0x73000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, tooth * .8),
    )
    ..drawPath(edge, Paint()..color = paper)
    ..save()
    ..clipRect(field)
    ..drawRect(
      field,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(0, field.bottom - field.height * .32),
          field.height * .85,
          [ink.light, ink.field],
        ),
    );
  _rays(canvas, Offset(0, field.bottom - field.height * .32), field.height);
  inside(field);
  canvas.restore();
  if (value != null) {
    writeLine(
      canvas,
      value,
      top: field.top + tooth * .5,
      left: field.left + tooth * .6,
      width: field.width - tooth * 1.2,
      size: size.width * .055,
      title: true,
      align: TextAlign.right,
      color: ink.deep,
    );
  }
  if (isStruck) {
    canvas
      ..save()
      ..clipPath(edge);
    _postmark(
      canvas,
      Offset(field.right - size.width * .13, field.top + size.width * .24),
      size.width * .13,
      ink.deep.withValues(alpha: .6),
    );
    canvas.restore();
  }
  canvas.restore();
}

void _rays(Canvas canvas, Offset from, double reach) {
  final brush = Paint()..color = const Color(0x1FFFFFFF);
  const count = 18;
  for (var i = 0; i < count; i++) {
    final angle = 2 * pi * i / count;
    canvas.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(
          from.dx + cos(angle) * reach * 1.5,
          from.dy + sin(angle) * reach * 1.5,
        )
        ..lineTo(
          from.dx + cos(angle + pi / count) * reach * 1.5,
          from.dy + sin(angle + pi / count) * reach * 1.5,
        )
        ..close(),
      brush,
    );
  }
}

void _postmark(Canvas canvas, Offset at, double radius, Color ink) {
  final brush = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = radius * .045;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(-.22)
    ..drawCircle(Offset.zero, radius, brush)
    ..drawCircle(Offset.zero, radius * .6, brush);
  final moon = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius * .34)),
    Path()..addOval(
      Rect.fromCircle(
        center: Offset(radius * .17, -radius * .08),
        radius: radius * .29,
      ),
    ),
  );
  canvas.drawPath(moon, Paint()..color = ink);
  const words = 'GÖKYÜZÜ POSTASI · ASTRO · ';
  for (var i = 0; i < words.length; i++) {
    final letter = TextPainter(
      text: TextSpan(
        text: words[i],
        style: TextStyle(
          fontFamily: 'Baloo2',
          fontWeight: FontWeight.w800,
          fontSize: radius * .27,
          height: 1,
          color: ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..rotate(2 * pi * i / words.length);
    letter
      ..paint(
        canvas,
        Offset(-letter.width / 2, -radius * .8 - letter.height / 2),
      )
      ..dispose();
    canvas.restore();
  }
  for (var row = -2; row <= 2; row++) {
    final y = row * radius * .36;
    final from = -sqrt(max(0, radius * radius - y * y)) - radius * .08;
    final wave = Path()..moveTo(from, y);
    for (var i = 0; i < 40; i++) {
      final x = from - (i + 1) * radius * .1;
      wave.lineTo(x, y + sin((i + 1) * .62) * radius * .07);
    }
    canvas.drawPath(wave, brush);
  }
  canvas.restore();
}

void paintFigure(Canvas canvas, String sign, Rect box, {double alpha = 1}) {
  final lines = figures[sign]!;
  final names = {for (final line in lines) ...line};
  final first = stars[names.first]!;
  final spots = {
    for (final name in names)
      name: Offset(
        -((stars[name]!.$1 - first.$1 + 180) % 360 - 180) *
            cos(stars[name]!.$2 * pi / 180),
        -stars[name]!.$2,
      ),
  };
  final (xs, ys) = (
    spots.values.map((spot) => spot.dx),
    spots.values.map((spot) => spot.dy),
  );
  final bounds = Rect.fromLTRB(
    xs.reduce(min),
    ys.reduce(min),
    xs.reduce(max),
    ys.reduce(max),
  );
  final scale = min(
    box.width / max(bounds.width, .1),
    box.height / max(bounds.height, .1),
  );
  Offset on(String name) => box.center + (spots[name]! - bounds.center) * scale;
  final unit = box.shortestSide / 100;
  final brush = Paint()
    ..color = Colors.white.withValues(alpha: alpha * .7)
    ..strokeWidth = unit * .9;
  for (final line in lines) {
    for (var i = 1; i < line.length; i++) {
      canvas.drawLine(on(line[i - 1]), on(line[i]), brush);
    }
  }
  for (final name in names) {
    final radius = unit * (4.4 - stars[name]!.$3 * .6).clamp(1.8, 4.4);
    canvas
      ..drawCircle(
        on(name),
        radius * 2.4,
        Paint()..color = Colors.white.withValues(alpha: alpha * .25),
      )
      ..drawCircle(
        on(name),
        radius,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
  }
}

void paintFooter(
  Canvas canvas,
  String question,
  StampInk ink, {
  double top = 1560,
}) {
  final dots = Paint()..color = const Color(0x59FFFFFF);
  for (var x = 84.0; x < 1000; x += 26) {
    canvas.drawCircle(Offset(x, top), 5, dots);
  }
  writeLine(
    canvas,
    question,
    top: top + 28,
    left: 80,
    width: 690,
    size: 60,
    title: true,
    fit: true,
    align: TextAlign.left,
  );
  final moon = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: Offset(830, top + 66), radius: 24)),
    Path()..addOval(Rect.fromCircle(center: Offset(842, top + 60), radius: 20)),
  );
  canvas.drawPath(moon, Paint()..color = ink.light);
  writeLine(
    canvas,
    'Astro',
    top: top + 34,
    left: 850,
    width: 150,
    size: 50,
    title: true,
    align: TextAlign.right,
  );
}
