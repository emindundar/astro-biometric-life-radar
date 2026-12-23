import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import 'look_up.dart';
import 'look_up_screen.dart';
import 'sky_now.dart';

/// Names what stands overhead now and opens the window to it.
class LookUpPanel extends ConsumerWidget {
  const LookUpPanel({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city =
        ref.watch(placeProvider) ?? ref.watch(appStateProvider).birth?.city;
    if (city == null) return const SizedBox.shrink();
    // In another time zone the city is certainly not the one overhead.
    final near = SkyNow.offsetOf(city, now) == now.timeZoneOffset;
    final names = near
        ? Overhead(now, city).visible.take(3).map((s) => s.name).toList()
        : const <String>[];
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
            MaterialPageRoute<void>(builder: (_) => const LookUpScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(
                  'Telefonunu göğe tut',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge!.copyWith(color: Colors.white),
                  textScaler: headingScaler(context),
                ),
                Text(
                  names.isEmpty
                      ? 'Hava kararınca hangi ışık ne, birlikte bulalım.'
                      : 'Şu an ${city.name} göğünde: ${names.join(', ')}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
