import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import 'share_card.dart';
import 'sky.dart';
import 'sky_painter.dart';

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
  bool _sharing = false;

  /// The star the user touched, on this page.
  int? _selected;

  void _thud() {
    if (_landed || _arrival.value < SkyPainter.lands) return;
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
    final theme = Theme.of(context);
    final dark = Mood.dark.on(null);
    // It is always night up here, whatever the look of the app.
    return Theme(
      data: theme.copyWith(
        extensions: [dark],
        textTheme: theme.textTheme.apply(
          bodyColor: dark.text,
          displayColor: dark.text,
        ),
      ),
      child: Scaffold(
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
                  builder: (_, _) => Column(
                    spacing: 20,
                    children: [
                      // VoiceOver must hear the name appear.
                      Semantics(liveRegion: true, child: _words(page)),
                      // Only once the picture has shown itself.
                      if (page.isComplete && !_drawing)
                        Pop(
                          child: PushButton.text(
                            'Şekli paylaş',
                            onPressed: _sharing ? null : _share,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

  /// The name waits until the picture is drawn.
  bool get _drawing =>
      _page == _pages.length - 1 && _arrival.value < SkyPainter.drawn;

  Future<void> _share() async {
    // Anchors the share sheet on an iPad.
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final picture = await drawShareCard(_pages[_page]);
      if (!mounted) return;
      await ref.read(shareProvider)(picture, from);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Paylaşılamadı. Yeniden dene.')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Widget _words(SkyPage page) {
    final selected = _selected;
    if (selected != null) {
      final star = page.stars[selected];
      return PiloSays(
        MaterialLocalizations.of(context).formatFullDate(star.day),
        detail: _about(star),
        pose: 'gaze',
      );
    }
    if (page.isComplete && !_drawing) {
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
              painter: SkyPainter(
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
                    '${MaterialLocalizations.of(context).formatFullDate(star.day)}. '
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          // Keeps its edge when the screen is night too.
          side: BorderSide(color: Mood.of(context).quiet),
        ),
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
                    painter: SkyPainter(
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
