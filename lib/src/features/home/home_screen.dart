import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/reminder.dart';
import '../../ui/sections.dart';
import '../daily/today_screen.dart';
import '../log/log_section.dart';
import '../sky/sky_section.dart';
import '../stars/sign_section.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final DateTime _now = ref.read(clockProvider)();
  final _visited = {Section.today};
  late final Timer _minute = Timer.periodic(
    const Duration(minutes: 1),
    (_) => _look(),
  );
  late final _lifecycle = AppLifecycleListener(onResume: _look);

  late final _seen = {for (final section in Section.values) section: _now};

  void _look() {
    ref.read(appStateProvider.notifier).takePick();
    setState(
      () => _seen[ref.read(sectionProvider)] = ref.read(clockProvider)(),
    );
  }

  @override
  void initState() {
    super.initState();
    _minute;
    _lifecycle;
    scheduleMicrotask(ref.read(appStateProvider.notifier).takePick);
    ref.read(bellProvider).onTap = (about) {
      if (!mounted) return;
      final isEcho = about == echoPayload;
      if (isEcho) ref.read(signPageProvider.notifier).turn(timePage);
      ref.read(sectionProvider.notifier).go(switch (about) {
        echoPayload => Section.sign,
        skyPayload => Section.sky,
        _ => Section.today,
      });
    };
  }

  @override
  void dispose() {
    _minute.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Widget _page(Section section) => switch (section) {
    Section.today => const TodayScreen(),
    Section.sign => SignSection(now: _seen[section]!),
    Section.sky => SkySection(now: _seen[section]!),
    Section.log => LogSection(now: _seen[section]!),
  };

  @override
  Widget build(BuildContext context) {
    final open = ref.watch(sectionProvider);
    ref.listen(sectionProvider, (_, _) => _look());
    ref.listen(signPageProvider, (_, _) {});
    ref.listen(logPageProvider, (_, _) {});
    _visited.add(open);
    return PopScope(
      canPop: open == Section.today,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) ref.read(sectionProvider.notifier).go(Section.today);
      },
      child: IndexedStack(
        index: open.index,
        children: [
          for (final section in Section.values)
            TickerMode(
              enabled: section == open,
              child: _visited.contains(section)
                  ? _page(section)
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
