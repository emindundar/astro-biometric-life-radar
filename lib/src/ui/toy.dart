import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/daily/daily_card.dart';
import '../core/shake.dart';
import 'film.dart';
import 'mood.dart';
import 'voice.dart';

export 'mood.dart';

TextScaler headingScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);

String houseArt(int house) => 'h${house.toString().padLeft(2, '0')}';

class Art extends StatelessWidget {
  const Art(this.name, {super.key, required this.size, this.tint});

  final String name;
  final double size;

  final Color? tint;

  static bool isStill(String name) =>
      name.startsWith('tab_') || name.startsWith('doze');

  @override
  Widget build(BuildContext context) => isStill(name)
      ? Image.asset(
          'assets/art/$name.webp',
          width: size,
          height: size,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        )
      : Film(name, size: size, tint: tint);
}

class Pilo extends StatefulWidget {
  const Pilo(this.pose, {super.key, required this.size, this.happy = 'cheer'});

  final String pose, happy;
  final double size;

  @override
  State<Pilo> createState() => _PiloState();
}

class _PiloState extends State<Pilo> {
  Timer? _calm, _idle, _purr;
  String? _mood;
  int _touches = 0;
  int _row = 0;

  bool get _isPilo => widget.happy == 'cheer';

  @override
  void initState() {
    super.initState();
    if (!_isPilo) return;
    shakes.addListener(_spin);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_touched);
    _wait();
  }

  @override
  void didUpdateWidget(Pilo old) {
    super.didUpdateWidget(old);
    if (old.pose == widget.pose) return;
    _calm?.cancel();
    _mood = null;
    _wait();
  }

  void _touched(PointerEvent event) {
    if (event is PointerDownEvent && _mood == null) _wait();
  }

  @override
  void dispose() {
    if (_isPilo) {
      shakes.removeListener(_spin);
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_touched);
    }
    _purr?.cancel();
    _calm?.cancel();
    _idle?.cancel();
    super.dispose();
  }

  void _wait() {
    _idle?.cancel();
    if (_isPilo) _idle = Timer(const Duration(seconds: 25), _yawn);
  }

  void _feel(String mood, {int? millis}) {
    _calm?.cancel();
    _idle?.cancel();
    setState(() => _mood = mood);
    if (millis != null) _calmIn(millis);
  }

  void _calmIn(int millis) {
    _calm?.cancel();
    _calm = Timer(Duration(milliseconds: millis), () {
      if (_mood != 'yawn') _wait();
      setState(() => _mood = null);
    });
  }

  bool get _isSeen {
    if (!TickerMode.valuesOf(context).enabled ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    final box = context.findRenderObject()! as RenderBox;
    final middle = box.localToGlobal(box.size.center(Offset.zero));
    return (Offset.zero & MediaQuery.sizeOf(context)).contains(middle);
  }

  void _yawn() {
    if (MediaQuery.disableAnimationsOf(context) ||
        !const {'hello', 'mid'}.contains(widget.pose)) {
      return;
    }
    _feel('yawn', millis: 3200);
  }

  void _spin() {
    if (_mood == 'dizzy') return;
    if (!_isSeen) return;
    HapticFeedback.mediumImpact();
    say(Sound.dizzy);
    _feel('dizzy', millis: 3000);
  }

  void _pet(DragUpdateDetails _) {
    if (!(_purr?.isActive ?? false)) {
      _purr = Timer(const Duration(milliseconds: 900), () {});
      HapticFeedback.selectionClick();
      say(Sound.purr);
    }
    if (_mood != 'pet') _feel('pet');
  }

  void _cheer() {
    if (!_isPilo) {
      HapticFeedback.selectionClick();
      setState(() => _touches++);
      return;
    }
    _row = _mood == widget.happy ? _row + 1 : 1;
    if (_row % 4 == 0) {
      HapticFeedback.mediumImpact();
      say(Sound.giggle);
    } else {
      HapticFeedback.lightImpact();
      say(Sound.squeaks[_touches % Sound.squeaks.length]);
    }
    _touches++;
    _feel(widget.happy, millis: 2000);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onTap: _cheer,
    onHorizontalDragUpdate: _isPilo ? _pet : null,
    onHorizontalDragEnd: _isPilo ? (_) => _calmIn(1200) : null,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            const Color(
              0xFFFFE3A0,
            ).withValues(alpha: 0.28 * Mood.of(context).dust),
            const Color(0x00FFE3A0),
          ],
        ),
      ),
      child: Bounce(
        beat: _touches,
        child: Art(_mood ?? widget.pose, size: widget.size),
      ),
    ),
  );
}

class Pop extends StatelessWidget {
  const Pop({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final total = 420 + order * 110;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(order * 110 / total, 1, curve: Curves.easeOutBack),
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
      child: child,
    );
  }
}

class Bounce extends StatefulWidget {
  const Bounce({super.key, required this.beat, required this.child});

  final Object? beat;
  final Widget child;

  @override
  State<Bounce> createState() => _BounceState();
}

class _BounceState extends State<Bounce> with SingleTickerProviderStateMixin {
  late final _spring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final _scale = _spring
      .drive(CurveTween(curve: Curves.elasticOut))
      .drive(Tween<double>(begin: 0.86, end: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_spring.value == 0) _jump();
  }

  @override
  void didUpdateWidget(Bounce old) {
    super.didUpdateWidget(old);
    if (old.beat != widget.beat) _jump();
  }

  void _jump() => MediaQuery.disableAnimationsOf(context)
      ? _spring.value = 1
      : _spring.forward(from: 0);

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    alignment: Alignment.bottomCenter,
    child: widget.child,
  );
}

class PushButton extends StatefulWidget {
  const PushButton({
    super.key,
    required this.onPressed,
    this.second = false,
    required this.child,
  });

  PushButton.text(
    String label, {
    super.key,
    required this.onPressed,
    this.second = false,
  }) : child = Text(label, textAlign: TextAlign.center);

  final VoidCallback? onPressed;

  final bool second;
  final Widget child;

  @override
  State<PushButton> createState() => _PushButtonState();
}

class _PushButtonState extends State<PushButton> {
  static const _depth = 6.0;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final mood = Mood.of(context);
    final (color, textColor) = !enabled
        ? (mood.quiet, mood.onQuiet)
        : widget.second
        ? (mood.button, mood.text)
        : (coral, Colors.white);
    final radius = BorderRadius.circular(20);
    final sunk = _down || !enabled;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          margin: EdgeInsets.only(top: sunk ? _depth : 0),
          padding: EdgeInsets.only(bottom: sunk ? 0 : _depth),
          decoration: BoxDecoration(
            color: enabled ? Color.lerp(color, ink, 0.28) : null,
            borderRadius: radius,
          ),
          child: Material(
            color: color,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled
                  ? () {
                      HapticFeedback.lightImpact();
                      widget.onPressed!();
                    }
                  : null,
              onHighlightChanged: (down) => setState(() => _down = down),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: textColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, this.sides = 20, required this.child});

  final double sides;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Mood.of(context).panel,
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: sides, vertical: 20),
      child: child,
    ),
  );
}

class PiloSays extends StatelessWidget {
  const PiloSays(this.title, {super.key, this.detail, this.pose = 'mid'});

  final String title;
  final String? detail;
  final String pose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    return Flex(
      direction: large ? Axis.vertical : Axis.horizontal,
      mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Pilo(pose, size: MediaQuery.sizeOf(context).width < 350 ? 84 : 116),
        Flexible(
          flex: large ? 0 : 1,
          fit: large ? FlexFit.loose : FlexFit.tight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: large ? 0 : -7,
                right: large ? 0 : null,
                top: large ? -7 : 0,
                bottom: large ? null : 0,
                child: Center(
                  child: Transform.rotate(
                    angle: 0.785,
                    child: SizedBox.square(
                      dimension: 18,
                      child: ColoredBox(color: Mood.of(context).panel),
                    ),
                  ),
                ),
              ),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: text.titleLarge,
                        textScaler: headingScaler(context),
                      ),
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      Text(detail!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BackSwipe extends StatefulWidget {
  const BackSwipe(this.onBack, {super.key});

  final VoidCallback onBack;

  @override
  State<BackSwipe> createState() => _BackSwipeState();
}

class _BackSwipeState extends State<BackSwipe> {
  double _way = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onHorizontalDragStart: (_) => _way = 0,
    onHorizontalDragUpdate: (d) => _way += d.primaryDelta!,
    onHorizontalDragEnd: (d) {
      if (_way > 80 || d.primaryVelocity! > 700) widget.onBack();
    },
  );
}

class StepScreen extends StatelessWidget {
  const StepScreen({
    super.key,
    required this.step,
    this.energy,
    this.progress,
    this.onBack,
    this.title,
    this.trailing,
    this.scrolls = true,
    this.decor = false,
    this.bar,
    required this.body,
    this.actions = const [],
  });

  final Object step;

  final Energy? energy;
  final double? progress;
  final VoidCallback? onBack;
  final String? title;
  final Widget? trailing;

  final bool scrolls;

  final bool decor;

  final Widget? bar;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final mood = Mood.of(context).on(energy);
    final color = mood.background(energy);
    final isNight = theme.brightness == Brightness.dark;
    final cloud = Color.lerp(Colors.white, const Color(0xFF7C80B8), mood.dust);
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onBack?.call();
      },
      child: AnnotatedRegion(
        value: isNight ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Theme(
          data: theme.copyWith(extensions: [mood]),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: bar,
            body: AnimatedContainer(
              duration: Duration(milliseconds: still ? 0 : 450),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Color.lerp(color, night, isNight ? 0.45 : 0.06)!,
                    color,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    bottom: media.size.height * 0.45,
                    child: RepaintBoundary(
                      child: CustomPaint(painter: DustPainter(mood.dust)),
                    ),
                  ),
                  Positioned(
                    top: media.size.height * 0.52,
                    left: -media.size.width * 0.35,
                    right: -media.size.width * 0.35,
                    height: media.size.height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: mood.hill,
                        borderRadius: const BorderRadius.all(
                          Radius.elliptical(500, 160),
                        ),
                      ),
                    ),
                  ),
                  if (decor) ...[
                    Positioned(
                      top: media.size.height * 0.10,
                      right: -40,
                      child: Art('cloud', size: 150, tint: cloud),
                    ),
                    Positioned(
                      top: media.size.height * 0.30,
                      left: -58,
                      child: Art('cloud', size: 120, tint: cloud),
                    ),
                    Positioned(
                      top: media.size.height * 0.13,
                      left: 30,
                      child: const Art('star', size: 48),
                    ),
                  ],
                  SafeArea(
                    bottom: false,
                    minimum: EdgeInsets.only(bottom: media.viewInsets.bottom),
                    child: Column(
                      children: [
                        _bar(context, still),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: Duration(milliseconds: still ? 0 : 350),
                            reverseDuration: Duration.zero,
                            switchInCurve: Curves.easeOutCubic,
                            transitionBuilder: (child, animation) =>
                                SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0.25, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                ),
                            child: KeyedSubtree(
                              key: ValueKey(step),
                              child: _content(
                                bar == null ? media.padding.bottom : 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onBack != null && theme.platform == TargetPlatform.iOS)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 20,
                      child: BackSwipe(onBack!),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, bool still) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              tooltip: 'Geri',
              icon: const Icon(Icons.arrow_back_rounded, size: 28),
              onPressed: onBack,
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: progress == null
                ? Text(
                    title ?? '',
                    style: bar == null || actions.isNotEmpty
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.headlineSmall,
                    textScaler: headingScaler(context),
                  )
                : ExcludeSemantics(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: progress),
                      duration: Duration(milliseconds: still ? 0 : 500),
                      curve: Curves.easeOutCubic,
                      builder: (_, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 14,
                        borderRadius: BorderRadius.circular(7),
                        color: coral,
                        backgroundColor: Mood.of(context).button,
                      ),
                    ),
                  ),
          ),
          trailing ?? const SizedBox(width: 12),
        ],
      ),
    ),
  );

  Widget _content(double bottom) => Column(
    children: [
      Expanded(
        child: scrolls
            ? LayoutBuilder(
                builder: (_, box) => SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    actions.isEmpty ? bottom : 0,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: box.maxHeight - (actions.isEmpty ? bottom : 0),
                      minWidth: double.infinity,
                    ),
                    child: Align(
                      alignment: bar == null || actions.isNotEmpty
                          ? Alignment.center
                          : Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: body,
                      ),
                    ),
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: body,
              ),
      ),
      if (actions.isNotEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            bar == null ? 16 + bottom : 12,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(spacing: 12, children: actions),
          ),
        ),
    ],
  );
}
