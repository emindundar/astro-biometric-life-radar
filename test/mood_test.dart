import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/ui/mood.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  for (final (name, mood) in [('day', Mood.day), ('night', Mood.dark)]) {
    final screens = [
      for (final e in [null, ...Energy.values]) mood.background(e),
    ];

    test('$name: every text can be read', () {
      for (final e in [null, ...Energy.values]) {
        final on = mood.on(e);
        final back = mood.background(e);
        // The hill lies over the background and carries text as well.
        final hill = Color.alphaBlend(mood.hill, back);
        for (final under in [back, hill, on.panel, on.button]) {
          expect(contrast(on.text, under), greaterThan(7), reason: '$e $under');
        }
        for (final under in [hill, on.panel]) {
          final quiet = Color.alphaBlend(on.quiet, under);
          expect(contrast(on.onQuiet, quiet), greaterThan(4.5), reason: '$e');
        }
      }
    });

    test('$name: no screen is much lighter than another', () {
      final light = screens.map((c) => contrast(c, Colors.black)).toList()
        ..sort();
      expect(light.last / light.first, lessThan(1.15));
    });
  }

  test('at night a panel takes the hue of its screen', () {
    double hue(Color c) => HSVColor.fromColor(c).hue;
    for (final e in Energy.values) {
      final apart = (hue(Mood.dark.on(e).panel) - hue(Mood.dark.background(e)))
          .abs();
      expect(apart, lessThan(4), reason: '$e');
    }
  });

  test('marks carry dark ink, the main button white', () {
    for (final accent in energyAccents.values) {
      expect(contrast(ink, accent), greaterThan(7));
      expect(contrast(accent, night), greaterThan(7));
    }
    expect(contrast(Colors.white, coral), greaterThan(4.5));
  });
}
