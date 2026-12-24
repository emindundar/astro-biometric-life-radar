import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../../ui/voice.dart';
import 'daily_card.dart';

const energyLabels = {
  Energy.low: 'Düşük',
  Energy.mid: 'Orta',
  Energy.high: 'Yüksek',
};

class HoopPicker extends StatefulWidget {
  const HoopPicker({
    super.key,
    required this.value,
    required this.describe,
    required this.onChanged,
  });

  final Energy? value;

  final String Function(Energy) describe;
  final ValueChanged<Energy> onChanged;

  @override
  State<HoopPicker> createState() => _HoopPickerState();
}

class _HoopPickerState extends State<HoopPicker>
    with SingleTickerProviderStateMixin {
  late final _bead = AnimationController.unbounded(
    vsync: this,
    value: (widget.value?.index ?? 1).toDouble(),
  );
  double _width = 0;
  double _ticked = 1;

  Energy? _chosen;

  @override
  void initState() {
    super.initState();
    _chosen = widget.value;
  }

  @override
  void didUpdateWidget(HoopPicker old) {
    super.didUpdateWidget(old);
    final moved = widget.value != _chosen;
    _chosen = widget.value;
    if (widget.value == null && old.value != null) {
      _bead.value = 1;
    } else if (moved && widget.value != null) {
      _settle();
    }
  }

  @override
  void dispose() {
    _bead.dispose();
    super.dispose();
  }

  void _follow(double x) {
    _bead.value = _Hoop(_width).stopAt(x);
    final energy = Energy.values[_bead.value.round()];
    if (energy != _chosen) {
      _ticked = _bead.value;
      _choose(energy);
    } else if ((_bead.value - _ticked).abs() >= 1 / 6) {
      _ticked = _bead.value;
      HapticFeedback.selectionClick();
    }
  }

  void _choose(Energy energy) {
    if (energy == _chosen) return;
    _chosen = energy;
    HapticFeedback.lightImpact();
    widget.onChanged(energy);
  }

  void _letGo() {
    if (_chosen case final energy?) {
      say(switch (energy) {
        Energy.low => Sound.low,
        Energy.mid => Sound.mid,
        Energy.high => Sound.high,
      });
    }
    _settle();
  }

  void _settle() {
    final stop = (_chosen?.index ?? 1).toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _bead.value = stop;
    } else {
      _bead.animateTo(
        stop,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
      );
    }
  }

  void _tap(Energy energy) {
    if (energy == _chosen) widget.onChanged(energy);
    _choose(energy);
    _letGo();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _width = box.maxWidth;
      final hoop = _Hoop(_width);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) => _tap(
          Energy.values[_Hoop(_width).stopAt(d.localPosition.dx).round()],
        ),
        onHorizontalDragUpdate: (d) => _follow(d.localPosition.dx),
        onHorizontalDragEnd: (_) => _letGo(),
        onHorizontalDragCancel: _settle,
        child: SizedBox(
          height: 172,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _HoopPainter(_bead, asking: widget.value == null),
                ),
              ),
              for (final energy in Energy.values)
                Positioned.fromRect(
                  rect:
                      Rect.fromCenter(
                        center: hoop.at(energy.index.toDouble()),
                        width: 96,
                        height: 56,
                      ).expandToInclude(
                        Rect.fromCenter(
                          center:
                              hoop.at(energy.index.toDouble()) +
                              const Offset(0, 46),
                          width: 96,
                          height: 32,
                        ),
                      ),
                  child: Semantics(
                    button: true,
                    selected: energy == widget.value,
                    inMutuallyExclusiveGroup: true,
                    label:
                        '${energyLabels[energy]} enerji. '
                        '${widget.describe(energy)}',
                    onTap: () => _tap(energy),
                    child: ExcludeSemantics(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.4,
                          child: Text(
                            energyLabels[energy]!,
                            style: TextStyle(
                              fontWeight: energy == widget.value
                                  ? FontWeight.w900
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Hoop {
  _Hoop(this.width);

  final double width;
  Offset get center => Offset(width / 2, 22);
  double get rx => width / 2 - 18;
  static const ry = 72.0;

  static double _angle(double stop) => (150 - 60 * stop) * math.pi / 180;

  Offset at(double stop) {
    final a = _angle(stop);
    return center + Offset(rx * math.cos(a), ry * math.sin(a));
  }

  double stopAt(double x) {
    final a = math.acos(((x - center.dx) / rx).clamp(-1.0, 1.0));
    return ((150 - a * 180 / math.pi) / 60).clamp(0.0, 2.0);
  }
}

class _HoopPainter extends CustomPainter {
  _HoopPainter(this.bead, {required this.asking}) : super(repaint: bead);

  final Animation<double> bead;
  final bool asking;

  @override
  void paint(Canvas canvas, Size size) {
    final hoop = _Hoop(size.width);
    final oval = Rect.fromCenter(
      center: hoop.center,
      width: hoop.rx * 2,
      height: _Hoop.ry * 2,
    );
    void band(Color color, double width, double dy) => canvas.drawArc(
      oval.shift(Offset(0, dy)),
      0,
      math.pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width,
    );
    band(const Color(0x332B2140), 18, 8);
    band(const Color(0xFFB92F22), 18, 2);
    band(const Color(0xFFFF6A5E), 16, 0);
    band(const Color(0x66FFFFFF), 4, -4);

    for (final offset in const [-1.5, -0.5, 0.5, 1.5]) {
      final stop = bead.value + offset;
      if (stop < -0.45 || stop > 2.45) continue;
      canvas.drawCircle(hoop.at(stop), 6, Paint()..color = Colors.white);
    }

    final at = hoop.at(bead.value);
    canvas.drawCircle(
      at + const Offset(0, 5),
      22,
      Paint()..color = const Color(0x402B2140),
    );
    final color = asking ? Colors.white : const Color(0xFF19C2B0);
    canvas.drawCircle(
      at,
      22,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.1,
          colors: [
            Color.lerp(color, Colors.white, 0.45)!,
            color,
            Color.lerp(color, ink, 0.3)!,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: at, radius: 22)),
    );
    if (asking) {
      final stroke = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 3;
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(at.dx + side * 5, at.dy - 6)
            ..lineTo(at.dx + side * 11, at.dy)
            ..lineTo(at.dx + side * 5, at.dy + 6),
          stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HoopPainter old) => old.asking != asking;
}
