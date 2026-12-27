import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/ui/voice.dart';
import 'src/core/app_state.dart';
import 'src/core/google_account.dart';
import 'src/core/home_widget.dart';
import 'src/core/reminder.dart';
import 'src/core/sweep.dart';
import 'src/core/sync.dart';
import 'src/core/wrist.dart';
import 'src/features/home/home_screen.dart';
import 'src/features/profile/birth_screen.dart';
import 'src/ui/film.dart';
import 'src/ui/toy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Baloo 2',
      'Nunito',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  unawaited(warmFilms());
  unawaited(sweepCopies());
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        accountProvider.overrideWithValue(
          GoogleAccount.isSetUp ? GoogleAccount() : null,
        ),
      ],
      child: const AstroApp(),
    ),
  );
}

class AstroApp extends ConsumerWidget {
  const AstroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasBirth = ref.watch(
      appStateProvider.select((state) => state.birth != null),
    );
    ref.watch(reminderProvider.notifier);
    ref.watch(widgetSyncProvider);
    ref.watch(wristSyncProvider);
    ref.watch(voiceProvider);
    ref.watch(syncProvider.notifier);
    return MaterialApp(
      title: 'Astro',
      debugShowCheckedModeBanner: false,
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: astroTheme(Brightness.light, Mood.day),
      darkTheme: astroTheme(Brightness.dark, Mood.dark.on(null)),
      themeMode: ref.watch(themeModeProvider),
      themeAnimationDuration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 500,
      ),
      builder: (_, child) =>
          MediaQuery.withClampedTextScaling(maxScaleFactor: 2, child: child!),
      home: hasBirth ? const HomeScreen() : const BirthScreen(),
    );
  }
}
