import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../../ui/voice.dart';
import 'bedtime.dart';
import 'swing.dart';

class SleepScreen extends ConsumerStatefulWidget {
  const SleepScreen({super.key});

  static const route = 'sleep';

  @override
  ConsumerState<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends ConsumerState<SleepScreen>
    with SingleTickerProviderStateMixin {
  static const _pivot = 24.0;

  final _swing = Swing();
  final _angle = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _finger = 0;
  bool _touched = false;
  bool _hasty = false;
  Timer? _dimming;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (var i = 0; i < 8; i++) {
      precacheImage(AssetImage('assets/art/doze$i.webp'), context);
    }
    precacheImage(const AssetImage('assets/art/sleep.webp'), context);
    if (!_touched && !_still && _swing.isAtRest) {
      _swing.push(0.45);
      _start();
    }
  }

  @override
  void dispose() {
    _dimming?.cancel();
    _ticker.dispose();
    _angle.dispose();
    super.dispose();
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final rock = _swing.tick((now - _last).inMicroseconds / 1e6);
    _last = now;
    _angle.value = _swing.angle;
    if (_swing.isAtRest) _ticker.stop();
    if (rock == null) return;
    if (!_touched) {
      _swing.drowsy = 0;
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _hasty = rock == Rock.hasty);
    if (!_hasty && !_swing.isAsleep) _sing();
    _settle();
  }

  void _sing() => say(Sound.lullaby[_swing.drowsy - 1]);

  void _settle() {
    if (!_swing.isAsleep) return;
    _dimming = Timer(const Duration(milliseconds: 1500), () {});
    HapticFeedback.mediumImpact();
    say(Sound.asleep);
    ref.read(sleptProvider.notifier).sleep(ref.read(clockProvider)());
  }

  void _hold(double reach) {
    _touched = true;
    _finger = -_swing.angle * reach;
    _swing.hold(_swing.angle);
    _start();
  }

  void _drag(double by, double reach) {
    _finger += by;
    _swing.hold(-_finger / reach);
  }

  void _rock() {
    _touched = true;
    if (_still) {
      setState(_swing.soothe);
      if (!_swing.isAsleep) _sing();
      _settle();
    } else {
      _swing.push();
      _start();
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: astroTheme(Brightness.dark, Mood.dark.on(null)),
    child: Builder(builder: _screen),
  );

  Widget _screen(BuildContext context) {
    final asleep = _swing.isAsleep;
    final (title, detail) = asleep
        ? ('Pilo uyudu', 'İyi geceler! Sabah görüşürüz.')
        : _hasty
        ? ('Yavaş, yavaş!', 'Gözleri açıldı.')
        : _swing.drowsy >= Swing.asleep / 2
        ? ('Gözleri kapanıyor...', 'Böyle devam et.')
        : (
            'Pilo\'nun uykusu geldi',
            _still ? 'Düğmeyle yavaşça salla.' : 'Parmağınla yavaşça salla.',
          );
    return Stack(
      children: [
        StepScreen(
          step: 'sleep',
          title: 'İyi geceler',
          onBack: () => Navigator.pop(context),
          body: Column(
            spacing: 16,
            children: [
              _cradle(context, asleep),
              Semantics(
                liveRegion: true,
                child: Column(
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textScaler: headingScaler(context),
                    ),
                    Text(detail, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            asleep
                ? PushButton.text(
                    'İyi geceler',
                    second: true,
                    onPressed: () {
                      if (_dimming?.isActive ?? false) return;
                      Navigator.pop(context);
                    },
                  )
                : PushButton.text('Salla', onPressed: _rock),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: Duration(milliseconds: _still ? 0 : 1600),
              color: Colors.black.withValues(alpha: asleep ? 0.4 : 0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cradle(BuildContext context, bool asleep) {
    final largeText = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final height = min(
      MediaQuery.sizeOf(context).height * (largeText ? 0.36 : 0.52),
      460.0,
    );
    final side = height * 0.68;
    final reach = height - side / 2 - _pivot;
    final frame = (_swing.drowsy * 7 / Swing.asleep).floor();
    return GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _still ? null : (_) => _hold(reach),
      onHorizontalDragUpdate: _still ? null : (d) => _drag(d.delta.dx, reach),
      onHorizontalDragEnd: (_) => _swing.letGo(),
      onHorizontalDragCancel: _swing.letGo,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _swing.drowsy.toDouble()),
                duration: Duration(milliseconds: _still ? 0 : 700),
                builder: (_, lit, _) => CustomPaint(painter: _NightLights(lit)),
              ),
            ),
            Positioned.fill(
              child: ValueListenableBuilder(
                valueListenable: _angle,
                builder: (_, angle, child) => Transform.rotate(
                  angle: angle,
                  alignment: Alignment(0, 2 * _pivot / height - 1),
                  child: child,
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      top: _pivot,
                      height: height - _pivot - side * 0.82,
                      width: 5,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFFF4C176),
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                        ),
                      ),
                    ),
                    Art(asleep ? 'sleep' : 'doze$frame', size: side),
                  ],
                ),
              ),
            ),
            const Art('star', size: _pivot * 2.4),
          ],
        ),
      ),
    );
  }
}

class _NightLights extends CustomPainter {
  const _NightLights(this.lit);

  final double lit;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(11);
    for (var i = 0; i < Swing.asleep; i++) {
      final left = i.isEven;
      final x = 0.02 + 0.3 * random.nextDouble();
      final at = Offset(
        size.width * (left ? x : 1 - x),
        size.height * (0.02 + 0.9 * (i + random.nextDouble()) / Swing.asleep),
      );
      final radius = 2.5 + 2.5 * random.nextDouble();
      final shine = (lit - i).clamp(0.0, 1.0);
      if (shine == 0) continue;
      final pop = radius * (1 + sin(shine * pi));
      canvas
        ..drawCircle(
          at,
          pop * 3.2,
          Paint()
            ..color = const Color(0xFFFFE3A0).withValues(alpha: 0.22 * shine)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        )
        ..drawCircle(
          at,
          pop,
          Paint()..color = const Color(0xFFFFF3D0).withValues(alpha: shine),
        );
    }
  }

  @override
  bool shouldRepaint(_NightLights old) => old.lit != lit;
}
