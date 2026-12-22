import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/daily/daily_card.dart';

/// The look of the app: Pilo's clay world. See docs/design.md.
const ink = Color(0xFF2B2140);
const coral = Color(0xFFD93A2B);
const cream = Color(0xFFFFF8EA);
const skyBlue = Color(0xFF7CC8FB);

const energyColors = {
  Energy.low: Color(0xFFA9B4F5),
  Energy.mid: Color(0xFF6FD8A8),
  Energy.high: Color(0xFFFFB84D),
};

/// Headings start big, so they grow less: a long word must fit on one line.
TextScaler headingScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);

String houseArt(int house) => 'h${house.toString().padLeft(2, '0')}';

/// A rendered 3D loop. Stands still when the phone asks for less motion.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/art/$name.webp',
    width: size,
    height: size,
    gaplessPlayback: true,
    excludeFromSemantics: true,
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
    child: Bounce(
      key: ValueKey(_touches),
      child: Art(_calm == null ? widget.pose : 'cheer', size: widget.size),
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
    this.color = coral,
    required this.child,
  });

  PushButton.text(
    String label, {
    super.key,
    required this.onPressed,
    this.color = coral,
  }) : child = Text(label, textAlign: TextAlign.center);

  final VoidCallback? onPressed;
  final Color color;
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
    final color = enabled ? widget.color : const Color(0xFFE4DFEA);
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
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
            color: Color.lerp(color, ink, 0.28),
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
                    color: !enabled
                        ? const Color(0xFF6B6379)
                        : dark
                        ? Colors.white
                        : ink,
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

/// White, rounded, holds text on a coloured screen.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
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
        Pilo(pose, size: 116),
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
                    child: const SizedBox.square(
                      dimension: 18,
                      child: ColoredBox(color: Colors.white),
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
                      child: Text(title, style: text.titleLarge),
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

/// One screen, one job: progress on top, the answer at the thumb.
class StepScreen extends StatelessWidget {
  const StepScreen({
    super.key,
    required this.step,
    required this.color,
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
  final Color color;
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
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onBack!();
      },
      child: Scaffold(
        // The keyboard has round corners: the scene must show behind them.
        resizeToAvoidBottomInset: false,
        body: AnimatedContainer(
          duration: Duration(milliseconds: still ? 0 : 450),
          curve: Curves.easeOutCubic,
          color: color,
          child: Stack(
            children: [
              // The hill everyone stands on.
              Positioned(
                top: media.size.height * 0.52,
                left: -media.size.width * 0.35,
                right: -media.size.width * 0.35,
                height: media.size.height,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0x40FFFFFF),
                    borderRadius: BorderRadius.all(Radius.elliptical(500, 160)),
                  ),
                ),
              ),
              if (decor) ...[
                Positioned(
                  top: media.size.height * 0.10,
                  right: -40,
                  child: const Art('cloud', size: 150),
                ),
                Positioned(
                  top: media.size.height * 0.30,
                  left: -58,
                  child: const Art('cloud', size: 120),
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
            ],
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
                        backgroundColor: Colors.white70,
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
