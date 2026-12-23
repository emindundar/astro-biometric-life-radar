import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../daily/content.dart';
import '../daily/daily_card.dart';
import 'load.dart';
import 'pocket.dart';

/// The points of the day on Pilo's hoop, one piece for each job, and what
/// Pilo makes of it.
class LoadRing extends StatelessWidget {
  const LoadRing({
    super.key,
    required this.done,
    required this.energy,
    required this.house,
    required this.today,
  });

  final List<Job> done;
  final Energy energy;
  final int house;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final points = pointsOf(done);
    final load = loadOf(points, energy);
    final ring = Semantics(
      label: 'Günün yükü $points puan',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(points),
        tween: Tween(begin: 0, end: 1),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 1000,
        ),
        curve: Curves.easeOutCubic,
        builder: (context, grown, child) => CustomPaint(
          size: const Size.square(92),
          painter: _Hoop(
            [for (final job in done) job.needs],
            grown,
            Mood.of(context).quiet,
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: 92,
          child: Center(
            // It has to stay inside the hoop.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Text('$points', style: text.headlineMedium),
            ),
          ),
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: large
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          load.title,
          style: text.titleLarge,
          textScaler: headingScaler(context),
        ),
        Text(
          restFor(house, load, today),
          textAlign: large ? TextAlign.center : TextAlign.start,
        ),
      ],
    );
    return Column(
      spacing: 10,
      children: [
        large
            ? Column(spacing: 12, children: [ring, words])
            : Row(
                spacing: 16,
                children: [
                  ring,
                  Expanded(child: words),
                ],
              ),
        Text(
          'Konuyu Ay seçti: $house. ev, ${topics[house - 1]}.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
      ],
    );
  }
}

class _Hoop extends CustomPainter {
  const _Hoop(this.jobs, this.grown, this.track);

  final List<Energy> jobs;
  final double grown;
  final Color track;

  /// The hoop closes at a very big day; more jobs share it.
  static const _round = 10;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 12.0;
    final box = (Offset.zero & size).deflate(width / 2);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawArc(box, 0, 2 * pi, false, brush..color = track);
    final points = jobs.fold(0, (sum, needs) => sum + needs.index + 1);
    final step = 2 * pi / max(_round, points);
    var from = 0.0;
    for (final needs in jobs) {
      final sweep = step * (needs.index + 1);
      final shown = (points * step * grown - from).clamp(0.0, sweep);
      // A thin gap tells the jobs apart.
      if (shown > 0.06) {
        // The ink edge makes the pale colours stand out from the track.
        canvas
          ..drawArc(box, from - pi / 2, shown - 0.06, false, brush..color = ink)
          ..drawArc(
            box,
            from - pi / 2 + 0.04,
            max(0, shown - 0.14),
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width - 4
              ..color = energyAccents[needs]!,
          );
      }
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_Hoop old) =>
      old.grown != grown || old.track != track || old.jobs != jobs;
}
