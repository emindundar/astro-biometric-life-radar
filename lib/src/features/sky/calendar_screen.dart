import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/cities.dart';
import 'event_picture.dart';
import 'memory_screen.dart';
import 'place_step.dart';
import 'sky_events.dart';
import 'sky_now.dart';

DateTime _start(DateTime now) =>
    DateTime(now.year, now.month, now.day, now.hour - 3);

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late final DateTime _now = ref.read(clockProvider)();
  int? _open;
  bool _choosing = false;

  void _toggle(int index) {
    HapticFeedback.selectionClick();
    setState(() => _open = index);
  }

  @override
  Widget build(BuildContext context) {
    final city = cityOverhead(
      ref.watch(placeProvider),
      ref.watch(appStateProvider).birth?.city,
      _now,
    );
    if (city == null || _choosing) {
      return PlaceStep(
        onBack: () => _choosing
            ? setState(() => _choosing = false)
            : Navigator.pop(context),
        onChosen: () => setState(() {
          _choosing = false;
          _open = null;
        }),
      );
    }
    final events = ref.watch(
      skyEventsProvider((day: _start(_now), city: city, days: 365)),
    );
    final first = events.indexWhere((e) => e.isAhead(_now));
    final next = events[first];
    final sunToday = events.any(
      (e) =>
          e.kind == SkyEventKind.sunEclipse &&
          e.at.difference(_now).abs() < const Duration(hours: 4),
    );
    return StepScreen(
      step: 'calendar',
      title: 'Gökyüzü takvimi',
      onBack: () => Navigator.pop(context),
      actions: [
        if (!sunToday)
          PushButton.text(
            'Gökyüzü anısı yap',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MemoryScreen(events: events),
              ),
            ),
          ),
      ],
      body: Column(
        spacing: 12,
        children: [
          PiloSays(
            next.kind == SkyEventKind.sunEclipse
                ? '${next.when(_now)} Güneş tutuluyor'
                : '${next.when(_now)} yukarı bak!',
            detail:
                '${city.name} gökyüzünde bir yıl boyunca görülecekleri topladım.',
            pose: 'gaze',
          ),
          TextButton(
            onPressed: () => setState(() => _choosing = true),
            child: const Text('Şehri değiştir'),
          ),
          for (final (index, event) in events.indexed)
            _EventCard(
              event,
              when: event.when(_now),
              isOpen: index == (_open ?? first),
              onTap: () => _toggle(index),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard(
    this.event, {
    required this.when,
    required this.isOpen,
    required this.onTap,
  });

  final SkyEvent event;
  final String when;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final still = MediaQuery.disableAnimationsOf(context);
    final words = isOpen
        ? Text(event.words)
        : const SizedBox(width: double.infinity);
    return Semantics(
      button: true,
      expanded: isOpen,
      child: Material(
        color: Mood.of(context).panel,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Flex(
              direction: large ? Axis.vertical : Axis.horizontal,
              mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
              spacing: 14,
              children: [
                EventPicture(key: ValueKey(isOpen), event),
                Flexible(
                  flex: large ? 0 : 1,
                  fit: large ? FlexFit.loose : FlexFit.tight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 2,
                    children: [
                      Text('$when · ${event.date}', style: text.bodySmall),
                      Text(
                        event.title,
                        style: text.titleLarge,
                        textScaler: headingScaler(context),
                      ),
                      if (still)
                        words
                      else
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: words,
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

class NextEvent extends ConsumerWidget {
  const NextEvent({super.key, required this.now, required this.city});

  final DateTime now;
  final City? city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = switch (city) {
      final city? =>
        ref
            .watch(skyEventsProvider((day: _start(now), city: city, days: 45)))
            .where((e) => e.isAhead(now))
            .firstOrNull,
      null => null,
    };
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const CalendarScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            spacing: 4,
            children: [
              Text(
                'Gökyüzü takvimi',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(color: Colors.white),
                textScaler: headingScaler(context),
              ),
              Text(
                next == null
                    ? 'Tutulmalar, gök taşı yağmurları, yan yana gelen gezegenler.'
                    : '${next.when(now)}: ${next.title}.'
                          '${next.kind == SkyEventKind.sunEclipse ? ' Güneş\'e gözlüksüz bakma.' : ''}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
