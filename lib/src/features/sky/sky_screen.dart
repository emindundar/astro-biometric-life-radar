import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import 'sky.dart';

const night = Color(0xFF2A2358);

/// The pictures the user's days have drawn, one per page. The newest star
/// falls into place when the screen opens.
class SkyScreen extends ConsumerStatefulWidget {
  const SkyScreen({super.key});

  @override
  ConsumerState<SkyScreen> createState() => _SkyScreenState();
}

class _SkyScreenState extends ConsumerState<SkyScreen>
    with SingleTickerProviderStateMixin {
  late final List<SkyPage> _pages = skyOf(ref.read(appStateProvider).days);
  late int _page = _pages.length - 1;
  late final _controller = PageController(initialPage: _page);
  late final _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..addListener(_thud);
  bool _landed = false;

  /// The star the user touched, on this page.
  int? _selected;

  void _thud() {
    if (_landed || _arrival.value < _SkyPainter.lands) return;
    _landed = true;
    HapticFeedback.mediumImpact();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrival.isDismissed) {
      MediaQuery.disableAnimationsOf(context)
          ? _arrival.value = 1
          : _arrival.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _arrival.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _select(int star) {
    HapticFeedback.selectionClick();
    setState(() => _selected = star);
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    final media = MediaQuery.of(context);
    final side = math.min(media.size.width - 24, media.size.height * 0.5);
    return Scaffold(
      backgroundColor: night,
      appBar: AppBar(
        backgroundColor: night,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        scrolledUnderElevation: 0,
        title: const Text('Gökyüzün', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          tooltip: 'Geri',
          color: Colors.white,
          icon: const Icon(Icons.arrow_back_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + media.padding.bottom),
          children: [
            SizedBox(
              height: side,
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() {
                  _page = page;
                  _selected = null;
                }),
                children: [
                  for (final (i, page) in _pages.indexed)
                    Center(
                      child: SizedBox.square(
                        dimension: side,
                        child: _picture(page, i),
                      ),
                    ),
                ],
              ),
            ),
            if (_pages.length > 1) _turner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: AnimatedBuilder(
                animation: _arrival,
                builder: (_, _) => _words(page),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _turner() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        tooltip: 'Önceki şekil',
        color: Colors.white,
        disabledColor: Colors.white24,
        icon: const Icon(Icons.chevron_left_rounded, size: 32),
        onPressed: _page == 0 ? null : () => _go(_page - 1),
      ),
      Text(
        '${_page + 1} / ${_pages.length}',
        style: const TextStyle(color: Colors.white),
      ),
      IconButton(
        tooltip: 'Sonraki şekil',
        color: Colors.white,
        disabledColor: Colors.white24,
        icon: const Icon(Icons.chevron_right_rounded, size: 32),
        onPressed: _page == _pages.length - 1 ? null : () => _go(_page + 1),
      ),
    ],
  );

  Widget _words(SkyPage page) {
    final selected = _selected;
    if (selected != null) {
      final star = page.stars[selected];
      return PiloSays(
        MaterialLocalizations.of(context).formatMediumDate(star.day),
        detail: _about(star),
        pose: 'gaze',
      );
    }
    // The name waits until the picture is drawn.
    final drawing =
        _page == _pages.length - 1 && _arrival.value < _SkyPainter.drawn;
    if (page.isComplete && !drawing) {
      return PiloSays(
        '${page.figure.name}!',
        detail: page.figure.line,
        pose: 'cheer',
      );
    }
    return PiloSays(
      'Sence bu ne olacak?',
      detail: page.isComplete
          ? 'Bakalım...'
          : 'Şeklin ortaya çıkmasına ${page.missing} yıldız var. '
                'Cevapladığın her kart bir yıldız.',
      pose: 'gaze',
    );
  }

  /// Only what is sure for a past day: what the user chose and the topic.
  String _about(SkyStar star) {
    final chart = ref.read(appStateProvider).chart!;
    final card = DailyCard.forDay(chart, star.day, star.energy);
    return '${card.headline}. Günün konusu: ${card.topic}';
  }

  Widget _picture(SkyPage page, int index) => LayoutBuilder(
    builder: (context, box) {
      final scale = box.maxWidth / 100;
      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SkyPainter(
                page,
                arrival: index == _pages.length - 1
                    ? _arrival
                    : const AlwaysStoppedAnimation(1),
                selected: index == _page ? _selected : null,
              ),
            ),
          ),
          for (final (i, star) in page.stars.indexed)
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: page.figure.points[i] * scale,
                width: 48,
                height: 48,
              ),
              child: Semantics(
                container: true, // or a lone star melts into the page
                button: true,
                selected: index == _page && _selected == i,
                label:
                    '${MaterialLocalizations.of(context).formatMediumDate(star.day)}. '
                    '${_about(star)}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _select(i),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// The way in from the day's summary: a small piece of the same sky.
class SkyPanel extends StatelessWidget {
  const SkyPanel({super.key, required this.days});

  final Map<String, DayEntry> days;

  @override
  Widget build(BuildContext context) {
    final page = skyOf(days).last;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: night,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SkyScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            // Large text gets the full width, as in PiloSays.
            child: Flex(
              direction: large ? Axis.vertical : Axis.horizontal,
              mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
              spacing: 12,
              children: [
                SizedBox.square(
                  dimension: 84,
                  child: CustomPaint(
                    painter: _SkyPainter(
                      page,
                      arrival: const AlwaysStoppedAnimation(1),
                    ),
                  ),
                ),
                Flexible(
                  flex: large ? 0 : 1,
                  fit: large ? FlexFit.loose : FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        page.isComplete
                            ? 'Bir şekil tamamlandı!'
                            : 'Gökyüzüne bir yıldız eklendi',
                        style: text.titleLarge!.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Bakmak için dokun',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.page, {required this.arrival, this.selected})
    : super(repaint: arrival);

  /// When the newest star touches down, and when its lines are drawn.
  static const lands = 0.45;
  static const drawn = 0.85;

  final SkyPage page;
  final Animation<double> arrival;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    // Smaller in the summary's preview, never thinner than visible.
    final unit = math.max(size.width / 360, 0.4);

    final random = math.Random(page.figure.name.length);
    final dust = Paint();
    for (var i = 0; i < 60; i++) {
      dust.color = Colors.white.withValues(
        alpha: 0.12 + 0.3 * random.nextDouble(),
      );
      canvas.drawCircle(
        Offset(random.nextDouble(), random.nextDouble()) * size.width,
        (0.6 + random.nextDouble()) * unit,
        dust,
      );
    }

    final last = page.stars.length - 1;
    final fall = Curves.easeIn.transform((arrival.value / lands).clamp(0, 1));
    final draw = Curves.easeInOut.transform(
      ((arrival.value - lands) / (drawn - lands)).clamp(0, 1),
    );

    final line = Paint()
      ..color = Colors.white.withValues(alpha: page.isComplete ? 0.85 : 0.45)
      ..strokeWidth = (page.isComplete ? 3.5 : 2.5) * unit
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in page.figure.edges) {
      if (a > last || b > last) continue;
      final fresh = a == last || b == last;
      // The new star reaches out to its neighbours.
      final from = page.figure.points[a == last ? a : b] * scale;
      final to = page.figure.points[a == last ? b : a] * scale;
      final part = fresh ? draw : 1.0;
      if (part > 0) {
        canvas.drawLine(from, Offset.lerp(from, to, part)!, line);
      }
    }

    for (final (i, star) in page.stars.indexed) {
      final home = page.figure.points[i] * scale;
      final color = energyColors[star.energy]!;
      if (i == last && fall < 1) {
        // A shooting star from the upper left, with its tail.
        final start = Offset(-0.15 * size.width, -0.25 * size.width);
        final at = Offset.lerp(start, home, fall)!;
        final tail = Offset.lerp(start, home, math.max(0, fall - 0.3))!;
        canvas.drawLine(
          tail,
          at,
          Paint()
            ..strokeWidth = 6 * unit
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              colors: [color.withValues(alpha: 0), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(Rect.fromPoints(tail, at)),
        );
        _star(canvas, at, 11 * unit, color);
        continue;
      }
      // It swells for a moment where it lands.
      final settle = i == last ? math.sin(math.pi * draw) * 0.6 : 0.0;
      final size_ = (i == selected ? 17 : 12) * unit * (1 + settle);
      _star(canvas, home, size_, color);
    }
  }

  void _star(Canvas canvas, Offset at, double r, Color color) {
    canvas.drawCircle(
      at,
      r * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: r * 2.4)),
    );
    // Five soft points, like the toy star of the daily card.
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = math.pi * (i / 5 - 0.5);
      final p =
          at + Offset(math.cos(a), math.sin(a)) * (i.isEven ? r : r * .55);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    final light = Color.lerp(color, Colors.white, 0.45)!;
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = light
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = r * 0.35,
      )
      ..drawPath(path, Paint()..color = light);
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.page != page || old.selected != selected;
}
