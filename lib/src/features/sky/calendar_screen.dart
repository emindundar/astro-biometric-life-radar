import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/reminder.dart';
import '../../ui/toy.dart';
import '../profile/reminder_panel.dart' show bellBlocked;
import 'event_picture.dart';
import 'memory_screen.dart';
import 'place_step.dart';
import 'sky_events.dart';
import 'sky_now.dart';
import 'wanted.dart';

DateTime eventsFrom(DateTime now) =>
    DateTime(now.year, now.month, now.day, now.hour - 3);

bool isSunEclipseNow(List<SkyEvent> events, DateTime now) => events.any(
  (e) =>
      e.kind == SkyEventKind.sunEclipse &&
      e.at.difference(now).abs() < const Duration(hours: 4),
);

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

  Future<void> _ring(SkyEvent event) async {
    HapticFeedback.selectionClick();
    final wanted = ref.read(wantedProvider.notifier);
    if (wanted.has(event) && ref.read(mayRingProvider).value != false) {
      return wanted.drop(event);
    }
    final messenger = ScaffoldMessenger.of(context);
    final may = await ref.read(bellProvider).ask();
    ref.invalidate(mayRingProvider);
    if (may) return wanted.want(event);
    messenger.showSnackBar(const SnackBar(content: Text(bellBlocked)));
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
      skyEventsProvider((day: eventsFrom(_now), city: city, days: 365)),
    );
    final first = events.indexWhere((e) => e.isAhead(_now));
    final next = events[first];
    final sunToday = isSunEclipseNow(events, _now);
    final wanted = ref.watch(mayRingProvider).value == false
        ? const <Wanted>[]
        : ref.watch(wantedProvider);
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
              onRing: event.rings.isAfter(_now) ? () => _ring(event) : null,
              rings: wanted.any((one) => one.id == event.id),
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
    required this.onRing,
    required this.rings,
  });

  final SkyEvent event;
  final String when;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback? onRing;
  final bool rings;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final still = MediaQuery.disableAnimationsOf(context);
    final words = isOpen
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.words),
              if (onRing != null)
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: onRing,
                  icon: Icon(
                    rings
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                  ),
                  label: Text(rings ? 'Haber vereceğim' : 'Haber ver'),
                ),
            ],
          )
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
                EventPicture(key: ValueKey(isOpen), event, plays: isOpen),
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
