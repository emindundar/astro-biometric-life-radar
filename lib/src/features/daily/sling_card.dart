import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';

/// The day's card, face down on an elastic band. Pull it down and let go, or
/// tap it, and it flies off to open.
class SlingCard extends StatefulWidget {
  const SlingCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<SlingCard> createState() => SlingCardState();
}

class SlingCardState extends State<SlingCard>
    with SingleTickerProviderStateMixin {
  static const _enough = 44.0;
  static const _reach = 96.0;

  /// How far the card is below its rest, in pixels.
  late final _pull = AnimationController.unbounded(vsync: this);
  double _finger = 0;
  bool _launched = false;

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    if (_launched) return;
    final before = _pull.value;
    _finger = (_finger + d.delta.dy).clamp(0, 1000);
    // The further it goes, the harder it pulls back.
    _pull.value = _reach * _finger / (_finger + _reach);
    if (before < _enough && _pull.value >= _enough) {
      HapticFeedback.selectionClick();
    }
  }

  void _release() {
    if (_launched) return;
    _finger = 0;
    if (_pull.value >= _enough) {
      _fly();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pull.value = 0;
    } else {
      _pull.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 420, damping: 11),
          _pull.value,
          0,
          0,
        ),
      );
    }
  }

  /// For a tap, and for the button below: pulls by itself, then flies.
  Future<void> launch() async {
    if (_launched) return;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _launched = true;
      await _pull
          .animateTo(
            _reach * 0.7,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          )
          .orCancel
          .catchError((_) {});
      if (!mounted) return;
    }
    await _fly();
  }

  Future<void> _fly() async {
    _launched = true;
    HapticFeedback.mediumImpact();
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _pull
          .animateTo(
            -700,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeIn,
          )
          .orCancel
          .catchError((_) {});
    }
    if (mounted) widget.onOpen();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // The button below does the same and is what VoiceOver finds.
    child: SizedBox(
      height: 224,
      width: 280,
      child: AnimatedBuilder(
        animation: _pull,
        builder: (context, card) => CustomPaint(
          painter: _BandPainter(_pull.value),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 4 + _pull.value,
                child: Transform.rotate(
                  angle: _pull.value < 0 ? _pull.value / 260 : 0,
                  child: card,
                ),
              ),
            ],
          ),
        ),
        child: GestureDetector(
          onTap: launch,
          onVerticalDragUpdate: _drag,
          onVerticalDragEnd: (_) => _release(),
          onVerticalDragCancel: _release,
          child: Container(
            width: 100,
            height: 124,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8E6BE0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white, width: 6),
              boxShadow: const [
                BoxShadow(color: Color(0x402B2140), offset: Offset(0, 6)),
              ],
            ),
            child: const Art('star', size: 64),
          ),
        ),
      ),
    ),
  );
}

/// Two posts and the band between them, bent by the card's lower edge.
class _BandPainter extends CustomPainter {
  _BandPainter(this.pull);

  final double pull;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 104.0;
    final left = Offset(20, top), right = Offset(size.width - 20, top);
    final low = 128 + pull.clamp(-20.0, 200.0);
    // Side, face and shine, like the hoop.
    for (final (color, width, shift) in const [
      (Color(0xFF5B3FA3), 20.0, Offset(0, 4)),
      (Color(0xFF8E6BE0), 18.0, Offset.zero),
      (Color(0x59FFFFFF), 4.0, Offset(-4, 0)),
    ]) {
      final post = Paint()
        ..color = color
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;
      for (final p in [left, right]) {
        canvas.drawLine(p + shift, p + const Offset(0, 104) + shift, post);
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy + 6)
        ..lineTo(size.width / 2 - 46, low)
        ..lineTo(size.width / 2 + 46, low)
        ..lineTo(right.dx, right.dy + 6),
      Paint()
        ..color = coral
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        // A stretched band gets thinner.
        ..strokeWidth = 9 - pull.clamp(0, 96) / 24,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.pull != pull;
}
