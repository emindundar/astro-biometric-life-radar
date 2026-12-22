import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/daily/daily_card.dart';
import 'mood.dart';

export 'mood.dart';

/// Headings start big, so they grow less: a long word must fit on one line.
TextScaler headingScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);

String houseArt(int house) => 'h${house.toString().padLeft(2, '0')}';

/// A rendered 3D loop. Stands still when the phone asks for less motion.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, required this.size, this.tint});

  final String name;
  final double size;

  /// Multiplied with the picture, to dim it.
  final Color? tint;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/art/$name.webp',
    width: size,
    height: size,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    color: tint,
    colorBlendMode: BlendMode.modulate,
  );
}

/// The mascot. Touch it and it cheers for a moment.
class Pilo extends StatefulWidget {
  const Pilo(this.pose, {super.key, required this.size});

  final String pose;
  final double size;

  @override
  State<Pilo> createState() => _PiloState();
}

class _PiloState extends State<Pilo> {
  Timer? _calm;
  int _touches = 0;

  void _cheer() {
    HapticFeedback.lightImpact();
    _calm?.cancel();
    setState(() {
      _touches++;
      _calm = Timer(
        const Duration(seconds: 2),
        () => setState(() => _calm = null),
      );
    });
  }

  @override
  void dispose() {
    _calm?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true, // play, nothing to miss
    onTap: _cheer,
    // A moon gives light: at night it glows.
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
        key: ValueKey(_touches),
        child: Art(_calm == null ? widget.pose : 'cheer', size: widget.size),
      ),
    ),
  );
}

/// Grows into place. [order] staggers neighbours.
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

/// A short wobble when it first appears. Give it a new key to wobble again.
class Bounce extends StatelessWidget {
  const Bounce({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.86, end: 1),
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 600,
    ),
    curve: Curves.elasticOut,
    builder: (_, t, child) => Transform.scale(
      scale: t,
      alignment: Alignment.bottomCenter,
      child: child,
    ),
    child: child,
  );
}

/// A thick button that sinks when pressed.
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

  /// A second choice, or one of several equal ones: not coral.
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

/// Rounded, holds text on a coloured screen.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Mood.of(context).panel,
    borderRadius: BorderRadius.circular(24),
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

/// Pilo on the left, what it says on the right. Large text gets the full width
/// below Pilo, or long words would be cut in two.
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
        // On a 320 wide phone the words need the room more.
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

/// The iPhone's swipe from the left edge, for going back one step.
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
    excludeFromSemantics: true, // the back arrow is there for VoiceOver
    onHorizontalDragStart: (_) => _way = 0,
    onHorizontalDragUpdate: (d) => _way += d.primaryDelta!,
    onHorizontalDragEnd: (d) {
      if (_way > 80 || d.primaryVelocity! > 700) widget.onBack();
    },
  );
}

/// One screen, one job: progress on top, the answer at the thumb.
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
    required this.body,
    this.actions = const [],
  });

  /// Changing it slides the new content in.
  final Object step;

  /// Colours the screen; null while nothing is chosen.
  final Energy? energy;
  final double? progress;
  final VoidCallback? onBack;
  final String? title;
  final Widget? trailing;

  /// False when [body] brings its own scrolling.
  final bool scrolls;

  /// Clouds and a star, for scenes with nothing they could cover.
  final bool decor;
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
        if (!popped) onBack!();
      },
      child: AnnotatedRegion(
        value: isNight ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Theme(
          data: theme.copyWith(extensions: [mood]),
          child: Scaffold(
            // The keyboard has round corners: the scene must show behind them.
            resizeToAvoidBottomInset: false,
            body: AnimatedContainer(
              duration: Duration(milliseconds: still ? 0 : 450),
              curve: Curves.easeOutCubic,
              // Deeper overhead, lighter where it meets the hill.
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
                  // The hill everyone stands on.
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
                              child: _content(media.padding.bottom),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // A step is not a page, so the iPhone's own swipe is off.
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
                    style: Theme.of(context).textTheme.titleMedium,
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

  /// [bottom] is the home indicator: lists run under it, buttons do not.
  Widget _content(double bottom) => Column(
    children: [
      Expanded(
        child: scrolls
            ? LayoutBuilder(
                builder: (_, box) => SingleChildScrollView(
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
                    child: Center(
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
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(spacing: 12, children: actions),
          ),
        ),
    ],
  );
}
