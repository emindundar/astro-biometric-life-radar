import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import 'look_up.dart';
import 'sky_light.dart';
import 'sky_now.dart';
import 'star_data.dart';

const windowAngle = 62.0, cameraAngle = 67.0;

const compassNames = [
  'Kuzey',
  'Kuzeydoğu',
  'Doğu',
  'Güneydoğu',
  'Güney',
  'Güneybatı',
  'Batı',
  'Kuzeybatı',
];

const pathColor = Color(0xFFFFCF7A);

const planetLooks = {
  'mercury': ('Merkür', Color(0xFFD9CDBF), 4.0),
  'venus': ('Venüs', Color(0xFFFFF6D8), 8.0),
  'mars': ('Mars', Color(0xFFFF9A6B), 5.5),
  'jupiter': ('Jüpiter', Color(0xFFFFE3B8), 7.0),
  'saturn': ('Satürn', Color(0xFFF2D68B), 5.5),
};

const starColors = {
  'Betelgeuse': Color(0xFFFFB98A),
  'Aldebaran': Color(0xFFFFC08F),
  'Antares': Color(0xFFFFA98A),
  'Arcturus': Color(0xFFFFCB94),
  'Pollux': Color(0xFFFFDDB0),
  'Capella': Color(0xFFFFEBC4),
  'Rigel': Color(0xFFCFDDFF),
  'Sirius': Color(0xFFDCE6FF),
  'Vega': Color(0xFFD6E2FF),
  'Spica': Color(0xFFC9D9FF),
};

class WindowPainter extends CustomPainter {
  WindowPainter(
    this.sky,
    this.hold, {
    required this.target,
    required this.found,
    required this.textScaler,
    this.seesThrough = false,
  }) : super(repaint: hold);

  final Overhead sky;
  final ValueListenable<Hold> hold;
  final Sight? target;
  final bool found;
  final TextScaler textScaler;
  final bool seesThrough;

  @override
  void paint(Canvas canvas, Size size) {
    final now = hold.value;
    final focus =
        size.height /
        2 /
        tan((seesThrough ? cameraAngle : windowAngle) / 2 * pi / 180);
    final middle = Offset(
      size.width / 2,
      size.height * (seesThrough ? 0.5 : 0.4),
    );
    canvas.clipRect(Offset.zero & size);

    Offset? spot(double azimuth, double altitude) {
      final seen = now.see(azimuth, altitude);
      if (seen.z > -0.1) return null;
      return middle + Offset(seen.x, -seen.y) * (focus / -seen.z);
    }

    Offset? place(Place at) => spot(at.azimuth, at.altitude);
    bool shows(Offset? at) =>
        at != null && (Offset.zero & size).inflate(60).contains(at);

    if (!seesThrough) _glow(canvas, size, now, middle, focus);
    _ground(canvas, size, now, middle, focus);
    _floor(canvas, spot, shows);
    _path(canvas, place, shows);

    final line = Paint()
      ..color = seesThrough ? const Color(0xCCBFD4FF) : Colors.white30
      ..strokeWidth = seesThrough ? 2 : 1.5;
    for (final figure in figures.values.expand((lines) => lines)) {
      for (var i = 1; i < figure.length; i++) {
        final a = place(sky.starPlaces[figure[i - 1]]!);
        final b = place(sky.starPlaces[figure[i]]!);
        if (a != null && b != null && (shows(a) || shows(b))) {
          canvas.drawLine(a, b, line);
        }
      }
    }
    for (final (i, star) in sky.faint.indexed) {
      final at = place(star);
      if (!shows(at)) continue;
      canvas.drawCircle(
        at!,
        (2.6 - faintStars[i].$3 * 0.38).clamp(0.7, 1.7),
        Paint()
          ..color = Color.fromRGBO(
            255,
            255,
            255,
            star.altitude < 0 ? 0.3 : 0.7,
          ),
      );
    }
    for (final MapEntry(:key, value: (_, _, magnitude)) in stars.entries) {
      final at = place(sky.starPlaces[key]!);
      if (!shows(at)) continue;
      final radius = (3.6 - magnitude * 0.7).clamp(1.0, 4.6);
      final color = (starColors[key] ?? Colors.white).withValues(
        alpha: sky.starPlaces[key]!.altitude < 0 ? 0.45 : 1,
      );
      if (radius > 2.4) {
        canvas.drawCircle(
          at!,
          radius * 3,
          Paint()
            ..color = color.withValues(alpha: color.a * 0.3)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.2),
        );
      }
      canvas.drawCircle(at!, radius, Paint()..color = color);
    }
    for (final MapEntry(:key, value: (name, color, radius))
        in planetLooks.entries) {
      final at = place(sky.bodies[key]!);
      if (!shows(at)) continue;
      canvas
        ..drawCircle(
          at!,
          radius * 2.6,
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius),
        )
        ..drawCircle(at, radius, Paint()..color = color);
      if (key == 'saturn') {
        canvas.drawOval(
          Rect.fromCenter(center: at, width: radius * 4, height: radius * 1.2),
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      _label(canvas, name, at + Offset(0, radius + 6));
    }
    for (final sign in signs) {
      final figure = figures[sign]!.first;
      final at = place(sky.starPlaces[figure[figure.length ~/ 2]]!);
      if (shows(at)) {
        _label(
          canvas,
          '$sign yıldızları',
          at! + const Offset(0, 10),
          color: const Color(0xFFBFD4FF),
        );
      }
    }
    if (sky.bornAt case final born?) {
      final at = place(born);
      if (shows(at)) {
        canvas
          ..drawCircle(
            at!,
            13,
            Paint()
              ..color = pathColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          )
          ..drawCircle(at, 4, Paint()..color = pathColor);
        _label(canvas, ownSun, at + const Offset(0, 18), color: pathColor);
      }
    }
    for (final sight in sky.sights) {
      if (sight.body != null) continue;
      var at = place(sight.place);
      if (!shows(at)) continue;
      for (final star in {...?figures[sight.name]?.expand((l) => l)}) {
        final other = place(sky.starPlaces[star]!);
        if (other != null && other.dy > at!.dy) at = Offset(at.dx, other.dy);
      }
      _label(canvas, sight.name, at! + const Offset(0, 8));
    }
    final sun = place(sky.sun);
    if (shows(sun)) {
      canvas
        ..drawCircle(
          sun!,
          44,
          Paint()
            ..color = const Color(0x66FFD36B)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
        )
        ..drawCircle(sun, 24, Paint()..color = const Color(0xFFFFD36B));
      _label(canvas, 'Güneş', sun + const Offset(0, 28));
    }
    final moon = place(sky.bodies['moon']!);
    if (shows(moon)) {
      canvas
        ..save()
        ..translate(moon!.dx, moon.dy)
        ..rotate(_towardsSun(now))
        ..translate(-40, -40);
      MoonPainter(
        lit: sky.now.moonLit,
        litOnRight: true,
      ).paint(canvas, const Size.square(80));
      canvas.restore();
      _label(canvas, 'Ay', moon + const Offset(0, 52));
    }
    for (final (i, name) in compassNames.indexed) {
      final at = spot(i * 45, 0);
      if (shows(at)) _label(canvas, name, at! + const Offset(0, 6), big: true);
    }
    _guide(canvas, size, now, middle, place);
  }

  double _towardsSun(Hold now) {
    final (moon, sun) = (sky.bodies['moon']!, sky.sun);
    final m = now.see(moon.azimuth, moon.altitude);
    final s = now.see(sun.azimuth, sun.altitude);
    final (x, y, z) = (m.x + s.x / 100, m.y + s.y / 100, m.z + s.z / 100);
    return atan2(-(y / -z - m.y / -m.z), x / -z - m.x / -m.z);
  }

  void _glow(Canvas canvas, Size size, Hold now, Offset middle, double focus) {
    final up = now.up;
    final flat = sqrt(up.x * up.x + up.y * up.y);
    if (flat < 0.02) return;
    final distance = up.z * focus / flat;
    final far = size.longestSide * 3;
    final band = Rect.fromLTRB(-far, -distance - focus * 0.6, far, -distance);
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(atan2(up.x, up.y))
      ..drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x006D5BB8), Color(0xAA6D5BB8)],
          ).createShader(band),
      )
      ..restore();
  }

  void _ground(
    Canvas canvas,
    Size size,
    Hold now,
    Offset middle,
    double focus,
  ) {
    final up = now.up;
    final flat = sqrt(up.x * up.x + up.y * up.y);
    if (flat < 0.02) {
      if (up.z > 0 && !seesThrough) {
        canvas.drawColor(const Color(0xFF1C2440), BlendMode.src);
      }
      return;
    }
    final distance = up.z * focus / flat;
    final far = size.longestSide * 3;
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(atan2(up.x, up.y))
      ..drawRect(
        Rect.fromLTRB(-far, -distance, far, far * 2),
        Paint()
          ..color = seesThrough
              ? const Color(0x66141A33)
              : const Color(0xFF1C2440),
      )
      ..drawLine(
        Offset(-far, -distance),
        Offset(far, -distance),
        Paint()
          ..color = Colors.white30
          ..strokeWidth = 2,
      )
      ..restore();
  }

  void _floor(
    Canvas canvas,
    Offset? Function(double, double) spot,
    bool Function(Offset?) shows,
  ) {
    final brush = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..strokeWidth = 1;
    void line(Offset? a, Offset? b) {
      if (a != null && b != null && (shows(a) || shows(b))) {
        canvas.drawLine(a, b, brush);
      }
    }

    for (var azimuth = 0.0; azimuth < 360; azimuth += 10) {
      for (final altitude in const [-15.0, -30.0, -45.0, -60.0, -75.0]) {
        final here = spot(azimuth, altitude);
        line(here, spot(azimuth + 10, altitude));
        if (azimuth % 30 == 0) line(here, spot(azimuth, altitude + 15));
      }
    }
  }

  void _path(
    Canvas canvas,
    Offset? Function(Place) place,
    bool Function(Offset?) shows,
  ) {
    final brush = Paint()
      ..color = pathColor.withValues(alpha: 0.7)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 180; i++) {
      final a = place(sky.path[i * 2]);
      final b = place(sky.path[i * 2 + 1]);
      if (a == null || b == null || !shows(a) && !shows(b)) continue;
      canvas.drawLine(a, b, brush);
      if (i % 15 == 0) canvas.drawCircle(a, 5, Paint()..color = pathColor);
    }
    for (final MapEntry(key: sign, value: at) in sky.zodiac.entries) {
      final spot = place(at);
      if (shows(spot)) {
        _label(
          canvas,
          '$sign burcu',
          spot! - const Offset(0, 24),
          color: pathColor,
        );
      }
    }
    final rise = place(sky.risingAt);
    if (shows(rise)) {
      canvas.drawCircle(rise!, 7, Paint()..color = Colors.white);
      _label(
        canvas,
        'Şimdi yükselen: ${signOf(sky.rising)}',
        rise + const Offset(0, 30),
      );
    }
  }

  void _guide(
    Canvas canvas,
    Size size,
    Hold now,
    Offset middle,
    Offset? Function(Place) place,
  ) {
    final sight = target;
    if (sight == null) return;
    final color = found ? energyAccents.values.elementAt(1) : Colors.white;
    final brush = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = found ? 5 : 2.5;
    if (found) {
      canvas.drawCircle(place(sight.place) ?? middle, 46, brush);
      return;
    }
    canvas.drawCircle(middle, 46, brush);
    final seen = now.see(sight.place.azimuth, sight.place.altitude);
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(atan2(seen.x, seen.y))
      ..drawPath(
        Path()
          ..moveTo(0, -78)
          ..lineTo(13, -58)
          ..lineTo(-13, -58)
          ..close(),
        Paint()..color = energyAccents.values.last,
      )
      ..restore();
  }

  void _label(
    Canvas canvas,
    String text,
    Offset at, {
    bool big = false,
    Color color = Colors.white,
  }) {
    final words = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: big ? 'Baloo2' : 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: big ? 20 : 14,
          color: big ? Colors.white70 : color,
          shadows: seesThrough
              ? const [Shadow(color: Color(0xCC000000), blurRadius: 6)]
              : null,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    words.paint(canvas, at - Offset(words.width / 2, 0));
    words.dispose();
  }

  @override
  bool shouldRepaint(WindowPainter old) =>
      old.sky != sky ||
      old.seesThrough != seesThrough ||
      old.target?.name != target?.name ||
      old.found != found ||
      old.textScaler != textScaler;
}
