import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/cities.dart';
import '../chart/city_list.dart';
import 'sky_now.dart';

void openPlace(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (context) => PlaceStep(
      onBack: () => Navigator.pop(context),
      onChosen: () => Navigator.pop(context),
    ),
  ),
);

class PlaceStep extends ConsumerWidget {
  const PlaceStep({super.key, required this.onBack, required this.onChosen});

  final VoidCallback onBack;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(clockProvider);
    final born = ref.read(appStateProvider).birth?.city;
    final place = ref.read(placeProvider.notifier);
    void take(City city, Future<void> Function(City) keep) {
      if (cityOverhead(city, null, now()) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Telefonunun saati bu şehrin saatinden farklı.'),
          ),
        );
        return;
      }
      keep(city);
      onChosen();
    }

    return StepScreen(
      step: 'place',
      scrolls: false,
      onBack: onBack,
      body: CityList(
        question: 'Şu an neredesin?',
        detail: 'Hava ve gökyüzü için. Haritan doğduğun yerle çizilir.',
        first: cityOverhead(ref.read(placeProvider), born, now()) ?? born,
        onLocated: (city) => take(city, place.follow),
        onChosen: (city) => take(city, place.choose),
      ),
    );
  }
}
