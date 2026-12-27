import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../chart/cities.dart';
import '../mail/letter.dart';
import '../mail/mail_panel.dart';
import '../profile/profile_screen.dart';
import 'birth_sky.dart';
import 'calendar_screen.dart';
import 'look_up.dart';
import 'look_up_screen.dart';
import 'memory_screen.dart';
import 'place_step.dart';
import 'sky_events.dart';
import 'sky_now.dart';

class SkySection extends ConsumerWidget {
  const SkySection({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = cityOverhead(
      ref.watch(placeProvider),
      ref.watch(appStateProvider).birth?.city,
      now,
    );
    final lost = ref.watch(placeLostProvider);
    final isHere = cityOverhead(ref.watch(placeProvider), null, now) != null;
    final events = city == null
        ? const <SkyEvent>[]
        : ref.watch(
            skyEventsProvider((day: eventsFrom(now), city: city, days: 45)),
          );
    final next = events.where((e) => e.isAhead(now)).firstOrNull;
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    final things = [
      _Thing(
        'scope',
        'Gökyüzüne tut',
        'Telefonu kaldır, hangi ışık ne, birlikte bulalım.',
        () => open(const LookUpScreen()),
      ),
      _Thing(
        'almanac',
        'Gökyüzü takvimi',
        next == null
            ? 'Tutulmalar, gök taşı yağmurları, yan yana gelen gezegenler.'
            : '${next.when(now)}: ${next.title}.'
                  '${next.kind == SkyEventKind.sunEclipse ? ' Güneş\'e gözlüksüz bakma.' : ''}',
        () => open(const CalendarScreen()),
      ),
      _Thing(
        'mailbox',
        'Ay\'a mektup',
        mailNews(ref.watch(lettersProvider), now),
        () => openMail(context),
      ),
      if (city != null && !isSunEclipseNow(events, now))
        _Thing(
          'camera',
          'Gökyüzü anısı',
          'Çektiğin gökyüzü bir hatıra kartı olsun.',
          () => open(MemoryScreen(events: events)),
        ),
    ];
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    return Theme(
      data: astroTheme(Brightness.dark, Mood.dark.on(null)),
      child: StepScreen(
        step: 'sky',
        title: 'Gökyüzü',
        trailing: const SettingsButton(),
        bar: const SectionBar(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (city == null)
              Column(
                spacing: 12,
                children: [
                  const PiloSays(
                    'Şu an hangi şehirdesin?',
                    pose: 'gaze',
                    detail: 'Söyle, üstündeki gökyüzünü göstereyim.',
                  ),
                  PushButton.text(
                    'Şehrimi seç',
                    onPressed: () => openPlace(context),
                  ),
                ],
              )
            else
              Column(
                children: [
                  SkyDome(city, now, isHere: isHere),
                  Text(
                    isHere
                        ? lost
                              ? 'Konum iznin kapalı. En son ${city.name} biliyordum.'
                              : 'Sırtüstü yatmış yukarı bakıyorsun: doğu bu yüzden '
                                    'solda. Çevir, saat ilerlesin.'
                        : 'Bu, doğduğun şehrin gökyüzü. Başka yerdeysen söyle.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () => openPlace(context),
                    child: const Text('Konumu güncelle'),
                  ),
                ],
              ),
            const SizedBox(height: 4),
            if (large)
              ...things
            else
              for (var i = 0; i < things.length; i += 2)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    for (final thing in things.skip(i).take(2))
                      Expanded(child: thing),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

class _Thing extends StatelessWidget {
  const _Thing(this.art, this.name, this.words, this.onTap);

  final String art, name, words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Art(art, size: 112)),
            const SizedBox(height: 4),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
              textScaler: headingScaler(context),
            ),
            Text(
              words,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    ),
  );
}

class SkyDome extends StatefulWidget {
  const SkyDome(this.city, this.now, {super.key, required this.isHere});

  final City city;
  final DateTime now;
  final bool isHere;

  @override
  State<SkyDome> createState() => _SkyDomeState();
}

class _SkyDomeState extends State<SkyDome> with SingleTickerProviderStateMixin {
  late final _hours = AnimationController.unbounded(vsync: this, value: -6);
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    _return(const Duration(milliseconds: 1800));
  }

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  void _return(Duration duration) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _hours.value = 0;
      return;
    }
    _hours.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final side = min(min(media.width - 24, media.height * 0.36), 520.0);
    final text = Theme.of(context).textTheme;
    final sky = Overhead(widget.now, widget.city);
    final up = [
      for (final (name, body) in const [
        ('Güneş', 'sun'),
        ('Ay', 'moon'),
        ('Merkür', 'mercury'),
        ('Venüs', 'venus'),
        ('Mars', 'mars'),
        ('Jüpiter', 'jupiter'),
        ('Satürn', 'saturn'),
      ])
        if (sky.bodies[body]!.altitude > 0) name,
    ];
    return AnimatedBuilder(
      animation: _hours,
      builder: (context, _) {
        final at = widget.now.add(
          Duration(seconds: (_hours.value * 3600).round()),
        );
        final turned = Overhead(at, widget.city);
        final isNow = _hours.value.abs() < 0.05;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              image: true,
              label:
                  '${widget.city.name} gökyüzü, şu an. '
                  'Ufkun üstünde: ${up.isEmpty ? 'gezegen yok' : up.join(', ')}.',
              child: GestureDetector(
                excludeFromSemantics: true,
                onHorizontalDragStart: (_) => _hours.stop(),
                onHorizontalDragUpdate: (drag) => _hours.value =
                    (_hours.value + drag.delta.dx / side * 14).clamp(-24, 24),
                onHorizontalDragEnd: (_) {
                  HapticFeedback.lightImpact();
                  _return(const Duration(milliseconds: 1200));
                },
                child: Center(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size.square(side),
                      painter: BirthSkyPainter(
                        turned,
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
            Semantics(
              header: true,
              child: Text(
                isNow
                    ? widget.isHere
                          ? 'Şu an ${widget.city.name}'
                          : '${widget.city.name} gökyüzü'
                    : '${widget.city.name}, ${clockOf(at)}',
                textAlign: TextAlign.center,
                style: text.headlineSmall,
                textScaler: headingScaler(context),
              ),
            ),
            Text(
              sky.isDark ? sky.now.words : 'Yıldızlar şimdi ışığın ardında.',
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
