import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../features/daily/daily_card.dart';

const ink = Color(0xFF2B2140);

const coral = Color(0xFFD93A2B);

const night = Color(0xFF1D1841);

const energyAccents = {
  Energy.low: Color(0xFFB2B4F3),
  Energy.mid: Color(0xFF88D7B9),
  Energy.high: Color(0xFFF4C176),
};

class Mood extends ThemeExtension<Mood> {
  const Mood({
    required this.text,
    required this.sky,
    required this.low,
    required this.mid,
    required this.high,
    required this.hill,
    required this.panel,
    required this.button,
    required this.quiet,
    required this.onQuiet,
    required this.dust,
  });

  static const day = Mood(
    text: ink,
    sky: Color(0xFFAAD8F7),
    low: Color(0xFFCECCF4),
    mid: Color(0xFFB0E1D0),
    high: Color(0xFFF9CBB8),
    hill: Color(0x4DFFFFFF),
    panel: Colors.white,
    button: Colors.white,
    quiet: Color(0xFFE9E5F0),
    onQuiet: Color(0xFF6B6379),
    dust: 0,
  );

  static const dark = Mood(
    text: Color(0xFFEFECFA),
    sky: Color(0xFF1F294B),
    low: Color(0xFF2A2148),
    mid: Color(0xFF0A3438),
    high: Color(0xFF3E1F32),
    hill: Color(0x12FFFFFF),
    panel: Color(0xFF3B385B),
    button: Color(0xFF4B4870),
    quiet: Color(0x26FFFFFF),
    onQuiet: Color(0xFFDFDBEE),
    dust: 1,
  );

  static Mood of(BuildContext context) => Theme.of(context).extension<Mood>()!;

  final Color text;

  final Color sky;
  final Color low;
  final Color mid;
  final Color high;

  final Color hill;
  final Color panel;

  final Color button;

  final Color quiet;
  final Color onQuiet;

  final double dust;

  Color background(Energy? energy) => switch (energy) {
    null => sky,
    Energy.low => low,
    Energy.mid => mid,
    Energy.high => high,
  };

  Mood on(Energy? energy) {
    final back = background(energy);
    Color lit(Color plain, double light) => Color.lerp(
      plain,
      Color.alphaBlend(Colors.white.withValues(alpha: light), back),
      dust,
    )!;
    return copyWith(panel: lit(panel, 0.12), button: lit(button, 0.16));
  }

  @override
  Mood copyWith({Color? panel, Color? button}) => Mood(
    text: text,
    sky: sky,
    low: low,
    mid: mid,
    high: high,
    hill: hill,
    panel: panel ?? this.panel,
    button: button ?? this.button,
    quiet: quiet,
    onQuiet: onQuiet,
    dust: dust,
  );

  @override
  Mood lerp(Mood? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Mood(
      text: mix(text, other.text),
      sky: mix(sky, other.sky),
      low: mix(low, other.low),
      mid: mix(mid, other.mid),
      high: mix(high, other.high),
      hill: mix(hill, other.hill),
      panel: mix(panel, other.panel),
      button: mix(button, other.button),
      quiet: mix(quiet, other.quiet),
      onQuiet: mix(onQuiet, other.onQuiet),
      dust: dust + (other.dust - dust) * t,
    );
  }
}

ThemeData astroTheme(Brightness brightness, Mood mood) {
  final display = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w800,
    color: mood.text,
    height: 1.1,
  );
  final body = TextStyle(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.w700,
    color: mood.text,
    height: 1.35,
  );
  return ThemeData(
    fontFamily: 'Nunito',
    extensions: [mood],
    appBarTheme: const AppBarTheme(centerTitle: true),
    colorScheme: ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: Mood.day.sky,
      primary: mood.text,
      onSurface: mood.text,
      surface: mood.sky,
    ),
    textTheme: TextTheme(
      displaySmall: display.copyWith(fontSize: 38),
      headlineMedium: display.copyWith(fontSize: 30),
      headlineSmall: display.copyWith(fontSize: 25),
      titleLarge: display.copyWith(fontSize: 22),
      titleMedium: body.copyWith(fontSize: 19),
      bodyLarge: body.copyWith(fontSize: 17),
      bodyMedium: body.copyWith(fontSize: 17),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: mood.text),
    ),
    dialogTheme: DialogThemeData(backgroundColor: mood.panel),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: body.copyWith(
          fontSize: 17,
          decoration: TextDecoration.underline,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: mood.panel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

void paintDust(
  Canvas canvas,
  Size size, {
  required int seed,
  int count = 60,
  double unit = 1,
  double strength = 1,
}) {
  final random = math.Random(seed);
  final paint = Paint();
  for (var i = 0; i < count; i++) {
    paint.color = Colors.white.withValues(
      alpha: (0.12 + 0.3 * random.nextDouble()) * strength,
    );
    canvas.drawCircle(
      Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      ),
      (0.6 + random.nextDouble()) * unit,
      paint,
    );
  }
}

class DustPainter extends CustomPainter {
  const DustPainter(this.strength);

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength > 0) {
      paintDust(canvas, size, seed: 7, count: 70, strength: strength);
    }
  }

  @override
  bool shouldRepaint(DustPainter old) => old.strength != strength;
}
