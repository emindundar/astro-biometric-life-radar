import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../../ui/voice.dart';

class Stamp extends StatefulWidget {
  const Stamp({super.key, required this.child});

  final Widget child;

  @override
  State<Stamp> createState() => _StampState();
}

class _StampState extends State<Stamp> with SingleTickerProviderStateMixin {
  static const _lands = 0.62;

  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..addListener(_thud);
  final _began = DateTime.now();
  bool _landed = false;

  void _thud() {
    if (_landed || _time.value < _lands) return;
    _landed = true;
    HapticFeedback.heavyImpact();
    if (!MediaQuery.disableAnimationsOf(context)) {
      sayOnLanding(Sound.thud, _began);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_time.isDismissed) {
      MediaQuery.disableAnimationsOf(context)
          ? _time.value = 1
          : _time.forward();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    builder: (context, child) {
      final fall = const Interval(
        0.4,
        _lands,
        curve: Curves.easeInCubic,
      ).transform(_time.value);
      final wave = const Interval(
        _lands,
        1,
        curve: Curves.easeOut,
      ).transform(_time.value);
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (wave > 0 && wave < 1)
            Positioned.fill(
              child: Transform.scale(
                scale: 1 + wave,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Mood.of(
                        context,
                      ).text.withValues(alpha: 0.5 * (1 - wave)),
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
          Opacity(
            opacity: (fall * 3).clamp(0, 1),
            child: Transform.rotate(
              angle: -0.6 * (1 - fall),
              child: Transform.scale(scale: 4 - 3 * fall, child: child),
            ),
          ),
        ],
      );
    },
    child: widget.child,
  );
}
