import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../chart/natal_chart.dart';
import 'look_up.dart';
import 'share_card.dart';
import 'sky_light.dart';
import 'sky_now.dart';
import 'star_data.dart';
import 'window_painter.dart' show planetLooks, starColors;

class BirthSky {
  BirthSky(this.birth) : at = _moment(birth);

  static DateTime _moment(BirthData birth) => BirthData(
    date: birth.date,
    minutes: birth.minutes ?? 22 * 60,
    city: birth.city,
  ).utc;

  final BirthData birth;

  final DateTime at;

  late final Overhead sky = Overhead(at, birth.city);

  Overhead turned(double hours) => hours == 0
      ? sky
      : Overhead(at.add(Duration(seconds: (hours * 3600).round())), birth.city);

  String get title => birth.minutes == null
      ? 'O günün gecesi'
      : sky.sun.altitude > -0.8
      ? 'Gündüz doğdun'
      : sky.isDark
      ? 'Gece doğdun'
      : 'Alacakaranlıkta doğdun';

  String get words {
    final up = [
      for (final MapEntry(:key, value: (name, _, _)) in planetLooks.entries)
        if (sky.bodies[key]!.altitude > 0) name,
    ];
    final moon = sky.bodies['moon']!.altitude > 0
        ? '${birth.city.name} gökyüzünde Ay vardı, yüzü %${(sky.now.moonLit * 100).round()} aydınlıktı.'
        : 'Ay o sırada ${birth.city.name} ufkunun altındaydı.';
    return [
      if (birth.minutes == null)
        'Doğum saatin yok, saat 22.00\'yi çizdim.'
      else if (sky.sun.altitude > -0.8)
        'Güneş ışığı yıldızları örtüyordu ama hepsi oradaydı.',
      moon,
      if (up.isNotEmpty) 'Ufkun üstündeki gezegenler: ${_listed(up)}.',
    ].join(' ');
  }
}

String _listed(List<String> names) => names.length == 1
    ? names.single
    : '${names.sublist(0, names.length - 1).join(', ')} ve ${names.last}';

const _shapes = [
  ['Vega', 'Deneb', 'Altair', 'Vega'],
  ['Deneb', 'Sadr', 'Albereo'],
  ['Scheat', 'Markab', 'Algenib', 'Alpheratz', 'Scheat'],
  ['Alpheratz', 'Mirach', 'Almach'],
  ['Castor', 'Pollux'],
  ['Regulus', 'Algieba', 'Denebola', 'Regulus'],
  ['Sirius', 'Procyon', 'Betelgeuse', 'Sirius'],
];

class BirthSkyPainter extends CustomPainter {
  const BirthSkyPainter(this.sky, {this.labels = true});

  final Overhead sky;
  final bool labels;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 1000);
    const middle = Offset(500, 500);
    const radius = 440.0;
    final day = ((sky.sun.altitude + 12) / 18).clamp(0.0, 1.0);
    final disc = Rect.fromCircle(center: middle, radius: radius);
    canvas
      ..drawCircle(
        middle,
        radius + 6,
        Paint()
          ..color = const Color(0x59FFE3A0)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
      )
      ..drawOval(
        disc,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.lerp(
                const Color(0xFF14102E),
                const Color(0xFF3F6DB5),
                day,
              )!,
              Color.lerp(
                const Color(0xFF3A2F78),
                const Color(0xFF7FA9E0),
                day,
              )!,
            ],
            stops: const [0.45, 1],
          ).createShader(disc),
      );

    Offset spot(Place at) {
      final reach = radius * (90 - at.altitude) / 90;
      final angle = at.azimuth * pi / 180;
      return middle + Offset(-sin(angle) * reach, -cos(angle) * reach);
    }

    canvas
      ..save()
      ..clipPath(Path()..addOval(disc));
    final line = Paint()
      ..color = Colors.white30
      ..strokeWidth = 2.5;
    for (final shape in [..._shapes, ...figures.values.expand((s) => s)]) {
      for (var i = 1; i < shape.length; i++) {
        final (a, b) = (
          sky.starPlaces[shape[i - 1]]!,
          sky.starPlaces[shape[i]]!,
        );
        if (a.altitude > -5 && b.altitude > -5) {
          canvas.drawLine(spot(a), spot(b), line);
        }
      }
    }
    for (final MapEntry(:key, value: (_, _, magnitude)) in stars.entries) {
      final place = sky.starPlaces[key]!;
      if (place.altitude > 0) {
        _light(
          canvas,
          spot(place),
          (10 - magnitude * 2).clamp(2.6, 12.5),
          starColors[key] ?? Colors.white,
        );
      }
    }
    for (final MapEntry(:key, value: (_, color, size)) in planetLooks.entries) {
      final place = sky.bodies[key]!;
      if (place.altitude > 0) _light(canvas, spot(place), size * 1.9, color);
    }
    if (sky.sun.altitude > 0) {
      _light(canvas, spot(sky.sun), 34, const Color(0xFFFFD36B));
    }
    final moon = sky.bodies['moon']!;
    if (moon.altitude > 0) {
      final at = spot(moon);
      final towards = spot(sky.sun) - at;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(towards.direction)
        ..translate(-55, -55);
      MoonPainter(
        lit: sky.now.moonLit,
        litOnRight: true,
      ).paint(canvas, const Size.square(110));
      canvas.restore();
    }
    canvas.restore();

    if (labels) {
      final taken = <Rect>[];
      void name(String text, Place place, double below) {
        if (place.altitude > 0) {
          _write(canvas, text, spot(place) + Offset(0, below), 30, taken);
        }
      }

      name('Ay', moon, 44);
      name('Güneş', sky.sun, 40);
      for (final MapEntry(:key, value: (text, _, size))
          in planetLooks.entries) {
        name(text, sky.bodies[key]!, size * 1.9 + 4);
      }
    }
    canvas.drawCircle(
      middle,
      radius,
      Paint()
        ..color = const Color(0xFFFFE3A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    for (final (letter, at) in const [
      ('K', Offset(500, 22)),
      ('G', Offset(500, 978)),
      ('D', Offset(26, 500)),
      ('B', Offset(974, 500)),
    ]) {
      _write(canvas, letter, at - const Offset(0, 20), 34, null);
    }
    canvas.restore();
  }

  void _light(Canvas canvas, Offset at, double radius, Color color) {
    if (radius > 5) {
      canvas.drawCircle(
        at,
        radius * 2.6,
        Paint()
          ..shader = ui.Gradient.radial(at, radius * 2.6, [
            color.withValues(alpha: 0.4),
            color.withValues(alpha: 0),
          ]),
      );
    }
    canvas.drawCircle(at, radius, Paint()..color = color);
  }

  void _write(
    Canvas canvas,
    String text,
    Offset top,
    double size,
    List<Rect>? taken,
  ) {
    final words = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Baloo2',
          fontWeight: FontWeight.w800,
          fontSize: size,
          height: 1.15,
          color: Colors.white,
          shadows: const [Shadow(color: Color(0xCC14102E), blurRadius: 8)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final place = (top - Offset(words.width / 2, 0)) & words.size;
    if (taken == null || !taken.any(place.overlaps)) {
      words.paint(canvas, place.topLeft);
      taken?.add(place);
    }
    words.dispose();
  }

  @override
  bool shouldRepaint(BirthSkyPainter old) => old.sky != sky;
}

Future<Uint8List> drawBirthCard(BirthSky birth) => drawStory((canvas) async {
  final pilo = await loadArt('gaze');
  writeLine(canvas, 'Ben doğduğumda', top: 170, size: 62);
  writeLine(
    canvas,
    'gökyüzü böyleydi',
    top: 246,
    size: 104,
    title: true,
    fit: true,
  );
  canvas
    ..save()
    ..translate(40, 400);
  BirthSkyPainter(birth.sky).paint(canvas, const Size.square(1000));
  canvas.restore();
  paintImage(
    canvas: canvas,
    rect: const Rect.fromLTWH(660, 1370, 340, 340),
    image: pilo,
    filterQuality: FilterQuality.high,
  );
  writeLine(
    canvas,
    'Seninki\nnasıldı?',
    left: 80,
    width: 580,
    top: 1460,
    size: 72,
    title: true,
  );
  writeLine(canvas, 'Astro', left: 80, width: 580, top: 1650, size: 40);
  return [pilo];
});
