import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import 'birth_sky.dart';
import 'share_card.dart';

class BirthSkyScreen extends ConsumerStatefulWidget {
  const BirthSkyScreen(this.birth, {super.key});

  final BirthData birth;

  @override
  ConsumerState<BirthSkyScreen> createState() => _BirthSkyScreenState();
}

class _BirthSkyScreenState extends ConsumerState<BirthSkyScreen>
    with SingleTickerProviderStateMixin {
  late final _birth = BirthSky(widget.birth);
  late final _hours = AnimationController.unbounded(vsync: this, value: -18);
  bool _sharing = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hours.value == -18) {
      _return(const Duration(milliseconds: 3200), Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  void _return(Duration duration, Curve curve) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _hours.value = 0;
      return;
    }
    _hours.animateTo(0, duration: duration, curve: curve).whenCompleteOrCancel(
      () {
        if (mounted && _hours.value == 0) HapticFeedback.mediumImpact();
      },
    );
  }

  Future<void> _share() async {
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    setState(() {
      _sharing = true;
      _failed = false;
    });
    try {
      final picture = await drawBirthCard(_birth);
      if (!mounted) return;
      await ref.read(shareProvider)(picture, from);
    } on Object {
      _failed = true;
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final side = min(min(media.width - 24, media.height * 0.5), 520.0);
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final note = Column(
      children: [
        if (_failed)
          Semantics(liveRegion: true, child: const Text('Paylaşılamadı.')),
        const Text(
          'Gökyüzünü iyi bilen biri bu resimden doğum tarihini, saatini ve yaklaşık yerini hesaplayabilir.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15),
        ),
      ],
    );
    return StepScreen(
      step: 'birth-sky',
      title: _birth.name,
      onBack: () => Navigator.pop(context),
      actions: [
        PushButton.text(
          _failed ? 'Yeniden dene' : 'Resmini paylaş',
          onPressed: _sharing ? null : _share,
        ),
        if (!large) note,
      ],
      body: Column(
        spacing: 12,
        children: [
          Semantics(
            image: true,
            label: '${_birth.name}, yıldız haritası. ${_birth.planets}',
            child: GestureDetector(
              excludeFromSemantics: true,
              onHorizontalDragStart: (_) => _hours.stop(),
              onHorizontalDragUpdate: (drag) =>
                  _hours.value += drag.delta.dx / side * 12,
              onHorizontalDragEnd: (_) => _return(
                const Duration(milliseconds: 1100),
                Curves.elasticOut,
              ),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _hours,
                  builder: (_, _) => CustomPaint(
                    size: Size.square(side),
                    painter: BirthSkyPainter(
                      _birth.turned(_hours.value),
                      scale: min(
                        MediaQuery.textScalerOf(context).scale(10) / 10,
                        1.5,
                      ),
                      compass: Mood.of(context).text,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const ExcludeSemantics(
            child: Text(
              'Sırtüstü yatıp yukarı bakar gibi: doğu solda, batı sağda. '
              'Parmağınla çevir, gökyüzü döner.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
          ),
          PiloSays(_birth.title, detail: _birth.words, pose: 'gaze'),
          if (large) note,
        ],
      ),
    );
  }
}

class BirthSkyPanel extends StatelessWidget {
  const BirthSkyPanel(this.birth, {super.key});

  final BirthData birth;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    return Semantics(
      button: true,
      child: Material(
        color: night,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Mood.of(context).quiet),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => BirthSkyScreen(birth)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Flex(
              direction: large ? Axis.vertical : Axis.horizontal,
              mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
              spacing: 14,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    size: const Size.square(104),
                    painter: BirthSkyPainter(
                      BirthSky(birth).sky,
                      labels: false,
                    ),
                  ),
                ),
                Flexible(
                  flex: large ? 0 : 1,
                  fit: large ? FlexFit.loose : FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        BirthSky(birth).name,
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge!.copyWith(color: Colors.white),
                        textScaler: headingScaler(context),
                      ),
                      const Text(
                        'Gerçek yıldızlar, gerçek yerleri. Bakmak için dokun.',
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
