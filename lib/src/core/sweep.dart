import 'dart:io';

import 'package:path_provider/path_provider.dart';

const _notificationButtons = 'flutter_callback_cache.json';

Future<void> sweepCopies([Directory? folder]) async {
  final copy = RegExp(
    r'\.(jpe?g|png|hei[cf]|webp|gif|bmp|json)$',
    caseSensitive: false,
  );
  Future<void> sweep(Directory folder, {required bool deeper}) async {
    await for (final found in folder.list(followLinks: false)) {
      if (found is File &&
          copy.hasMatch(found.path) &&
          !found.path.endsWith(_notificationButtons)) {
        await found.delete();
      }
      if (found is Directory && deeper) await sweep(found, deeper: false);
    }
  }

  try {
    await sweep(folder ?? await getTemporaryDirectory(), deeper: true);
  } on Object catch (_) {}
}
