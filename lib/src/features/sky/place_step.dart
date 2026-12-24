import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/city_list.dart';
import 'sky_now.dart';

class PlaceStep extends ConsumerWidget {
  const PlaceStep({super.key, required this.onBack, required this.onChosen});

  final VoidCallback onBack;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(clockProvider);
    final born = ref.read(appStateProvider).birth?.city;
    return StepScreen(
      step: 'place',
      scrolls: false,
      onBack: onBack,
      body: CityList(
        question: 'Şu an neredesin?',
        detail: 'Gökyüzü ve hava ona göre gelir.',
        first: cityOverhead(ref.read(placeProvider), born, now()) ?? born,
        locates: true,
        onChosen: (city) {
          if (cityOverhead(city, null, now()) == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Telefonunun saati bu şehrin saatinden farklı.'),
              ),
            );
            return;
          }
          ref.read(placeProvider.notifier).choose(city);
          onChosen();
        },
      ),
    );
  }
}
