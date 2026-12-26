import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../chart/natal_chart.dart';
import '../chart/rise.dart';
import '../profile/birth_screen.dart';
import '../sky/sky_now.dart';
import 'natal.dart';
import 'reading_texts.dart';

void openRise(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const RiseScreen()),
);

const _parts = [
  (name: 'Bilmiyorum', from: 0, to: dayMinutes),
  (name: 'Gece', from: 0, to: 6 * 60),
  (name: 'Sabah', from: 6 * 60, to: 12 * 60),
  (name: 'Öğleden sonra', from: 12 * 60, to: 18 * 60),
  (name: 'Akşam', from: 18 * 60, to: dayMinutes),
];

class RiseScreen extends ConsumerStatefulWidget {
  const RiseScreen({super.key});

  @override
  ConsumerState<RiseScreen> createState() => _RiseScreenState();
}

class _RiseScreenState extends ConsumerState<RiseScreen> {
  RiseDay? _day;
  late double _sun;
  late int? _dawn, _dusk;
  final _window = GlobalKey();
  double _at = 12 * 60;
  var _part = _parts.first;

  void _read(BirthData birth) {
    if (_day?.birth == birth) return;
    final day = _day = RiseDay(birth);
    final noon = day.at(12 * 60).utc;
    _sun = sunLongitude(noon);
    final sky = SkyNow(
      noon,
      birth.city,
      offset: SkyNow.offsetOf(birth.city, noon),
    );
    int? minuteOf(DateTime? at) =>
        at == null ? null : 12 * 60 + at.difference(noon).inMinutes;
    _dawn = minuteOf(sky.sunrise);
    _dusk = minuteOf(sky.sunset);
  }

  void _go(double at) {
    final day = _day!;
    final before = day.signAt(_at.floor());
    final next = at.clamp(0.0, dayMinutes - 1.0);
    if (day.signAt(next.floor()) != before) HapticFeedback.selectionClick();
    setState(() => _at = next);
  }

  void _open(Rise rise) {
    _go((rise.from + rise.to) / 2);
    Scrollable.ensureVisible(
      _window.currentContext!,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final birth = ref.watch(natalProvider)?.birth;
    if (birth == null) return const SizedBox.shrink();
    _read(birth);
    final day = _day!;
    final text = Theme.of(context).textTheme;
    final minute = _at.floor();
    final sign = day.signAt(minute);
    final left = day.within(_part.from, _part.to);
    final count = {for (final rise in left) rise.sign}.length;
    final (dawn, dusk) = (_dawn, _dusk);
    return StepScreen(
      step: 'rise',
      title: 'Yükselenini ara',
      onBack: () => Navigator.pop(context),
      actions: [
        PushButton(
          child: const Text('Saatimi öğrendim'),
          onPressed: () => openBirth(context),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Yükselenin, sen doğarken doğu ufkundan çıkan burçtur. Saati '
            'kaydır, o gün hangi burç ne zaman çıkmış gör.',
            textAlign: TextAlign.center,
          ),
          Semantics(
            key: _window,
            image: true,
            label:
                'Saat ${clockAt(minute)}, ${birth.city.name} doğu ufkundan '
                '$sign çıkıyor.',
            child: ExcludeSemantics(
              child: GestureDetector(
                onHorizontalDragUpdate: (drag) => _go(_at + drag.delta.dx * 2),
                child: _Horizon(
                  east: day.east[minute],
                  sun: _sun,
                  light: dawn == null || dusk == null
                      ? 0
                      : _lightAt(_at, dawn, dusk),
                  clock: clockAt(minute),
                ),
              ),
            ),
          ),
          Slider(
            value: _at,
            max: dayMinutes - 1,
            onChanged: _go,
            semanticFormatterCallback: (at) =>
                '${clockAt(at.floor())}, ${day.signAt(at.floor())}',
          ),
          Semantics(
            liveRegion: true,
            child: Column(
              spacing: 4,
              children: [
                Text(
                  'Bu saatte doğduysan yükselenin $sign',
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                  textScaler: headingScaler(context),
                ),
                Text(signTexts[sign]!.rising, textAlign: TextAlign.center),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  'Günün hangi vaktiydi?',
                  style: text.titleLarge,
                  textScaler: headingScaler(context),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final part in _parts)
                      ChoiceChip(
                        label: Text(part.name),
                        selected: part == _part,
                        onSelected: (_) => setState(() => _part = part),
                      ),
                  ],
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _part == _parts.first
                        ? 'O gün on iki burcun hepsi sırayla çıkmış.'
                        : 'On iki burçtan $count tanesi kaldı.',
                    style: text.titleMedium,
                  ),
                ),
                for (final rise in left)
                  _RiseRow(
                    rise,
                    isOpen: minute >= rise.from && minute < rise.to,
                    onTap: () => _open(rise),
                  ),
              ],
            ),
          ),
          if (dawn != null && dusk != null)
            SideNote(
              'sun',
              'Güneş ne zaman doğmuş?',
              'O gün ${birth.city.name} gökyüzünde Güneş ${clockAt(dawn)} '
                  'sularında doğmuş, ${clockAt(dusk)} sularında batmış. Güneş '
                  'doğarken doğanların yükseleni çoğunlukla Güneş burcuyla '
                  'aynıdır.',
            ),
          const SideNote(
            'h04',
            'Saatini nasıl öğrenirsin?',
            'Doğduğun hastanenin kaydında yazıyor olabilir. Ailene "hava '
                'aydınlık mıydı, yemekten önce miydi?" diye sormak da işe yarar.',
          ),
          Text(
            'Burçların çıkış saatleri hesaptır. Hangisinin sana benzediğine '
            'bakarak doğum saati bulunmaz; bu yüzden senin yerine saat seçmem.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  static double _lightAt(double at, int dawn, int dusk) {
    final past = at - dawn;
    final ahead = dusk - at;
    return (((past < ahead ? past : ahead) + 50) / 100).clamp(0.0, 1.0);
  }
}

class _Horizon extends StatelessWidget {
  const _Horizon({
    required this.east,
    required this.sun,
    required this.light,
    required this.clock,
  });

  final double east, sun, light;
  final String clock;

  static const _height = 250.0, _ground = 74.0, _step = 4.2;

  static double _above(double from, double to) => (from - to + 180) % 360 - 180;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: LayoutBuilder(
      builder: (context, box) {
        Widget rising(double above, double size, Widget child) => Positioned(
          left: box.maxWidth * 0.42 - size / 2 + above * 2.6,
          top: _height - _ground - size / 2 - above * _step,
          child: child,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(night, const Color(0xFF6DB3E8), light)!,
                Color.lerp(
                  const Color(0xFF3A3372),
                  const Color(0xFFFFE0B8),
                  light,
                )!,
              ],
            ),
          ),
          child: SizedBox(
            height: _height,
            width: double.infinity,
            child: CustomPaint(
              painter: DustPainter(0.9 * (1 - light)),
              child: Stack(
                children: [
                  if (_above(east, sun) case final above
                      when above > -30 && above < 60)
                    rising(above, 60, const Art('sun', size: 60)),
                  for (final (i, sign) in signs.indexed)
                    if (_above(east, i * 30 + 2) case final above
                        when above > -40 && above < 60)
                      rising(
                        above,
                        104,
                        Art(signArt[sign]!, key: ValueKey(sign), size: 104),
                      ),
                  Positioned(
                    left: -40,
                    right: -40,
                    bottom: -90,
                    height: 90 + _ground,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          const Color(0xFF1C2A4A),
                          const Color(0xFF5FA777),
                          light,
                        ),
                        borderRadius: const BorderRadius.all(
                          Radius.elliptical(400, 70),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 10,
                    child: Text(
                      clock,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                      textScaler: headingScaler(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _RiseRow extends StatelessWidget {
  const _RiseRow(this.rise, {required this.isOpen, required this.onTap});

  final Rise rise;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    return Semantics(
      button: true,
      selected: isOpen,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isOpen ? mood.text.withValues(alpha: 0.12) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              spacing: 12,
              children: [
                Art(signArt[rise.sign]!, size: 44),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rise.sign,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('${clockAt(rise.from)} - ${clockAt(rise.to)}'),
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
