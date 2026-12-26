import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import 'reading.dart';

final natalProvider = Provider<Natal?>(
  (ref) => switch (ref.watch(appStateProvider.select((s) => s.birth))) {
    final birth? => Natal(birth),
    null => null,
  },
);
