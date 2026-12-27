import 'dart:async';

import 'package:astro/src/ui/film.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await warmFilms();
  await testMain();
}
