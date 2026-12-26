import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../daily/daily_card.dart';
import '../profile/profile_screen.dart';
import '../time/time_view.dart';
import '../time/traces.dart';
import '../two/two_view.dart';
import 'birth_chart_view.dart';
import 'natal.dart';
import 'reading_view.dart';

const timePage = 2;

class SignPageNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void turn(int page) => state = page;
}

final signPageProvider = NotifierProvider.autoDispose<SignPageNotifier, int>(
  SignPageNotifier.new,
);

class SignSection extends ConsumerWidget {
  const SignSection({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final natal = ref.watch(natalProvider);
    if (natal == null) return const SizedBox.shrink();
    final page = ref.watch(signPageProvider);
    return StepScreen(
      step: page,
      energy: Energy.low,
      title: 'Burcum',
      trailing: const SettingsButton(),
      bar: const SectionBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Segments(
            const ['Yorumum', 'Haritam', 'Zaman', 'İkiniz'],
            open: page,
            news: ref.watch(echoProvider(dayKey(now))) == null
                ? null
                : timePage,
            onOpen: ref.read(signPageProvider.notifier).turn,
          ),
          switch (page) {
            0 => ReadingView(natal, now: now),
            1 => const BirthChartView(),
            timePage => TimeView(now: now),
            _ => TwoView(today: now),
          },
        ],
      ),
    );
  }
}
