import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/core/app_state.dart';
import 'src/core/google_account.dart';
import 'src/core/home_widget.dart';
import 'src/core/reminder.dart';
import 'src/core/sync.dart';
import 'src/features/daily/today_screen.dart';
import 'src/features/profile/birth_screen.dart';
import 'src/features/sky/memory_screen.dart';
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
  unawaited(sweepPhotos());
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
    ref.watch(syncProvider.notifier);
    return MaterialApp(
      title: 'Astro',
      debugShowCheckedModeBanner: false,
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light, Mood.day),
      darkTheme: _theme(Brightness.dark, Mood.dark.on(null)),
      themeMode: ref.watch(themeModeProvider),
      themeAnimationDuration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 500,
      ),
      builder: (_, child) =>
          MediaQuery.withClampedTextScaling(maxScaleFactor: 2, child: child!),
      home: hasBirth ? const TodayScreen() : const BirthScreen(),
    );
  }
}

ThemeData _theme(Brightness brightness, Mood mood) {
  final display = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w800,
    color: mood.text,
    height: 1.1,
  );
  final body = TextStyle(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.w700,
    color: mood.text,
    height: 1.35,
  );
  return ThemeData(
    fontFamily: 'Nunito',
    extensions: [mood],
    appBarTheme: const AppBarTheme(centerTitle: true),
    colorScheme: ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: Mood.day.sky,
      primary: mood.text,
      onSurface: mood.text,
      surface: mood.sky,
    ),
    textTheme: TextTheme(
      displaySmall: display.copyWith(fontSize: 38),
      headlineMedium: display.copyWith(fontSize: 30),
      headlineSmall: display.copyWith(fontSize: 25),
      titleLarge: display.copyWith(fontSize: 22),
      titleMedium: body.copyWith(fontSize: 19),
      bodyLarge: body.copyWith(fontSize: 17),
      bodyMedium: body.copyWith(fontSize: 17),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: mood.text),
    ),
    dialogTheme: DialogThemeData(backgroundColor: mood.panel),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: body.copyWith(
          fontSize: 17,
          decoration: TextDecoration.underline,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: mood.panel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
