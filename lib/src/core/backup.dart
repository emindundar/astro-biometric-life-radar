import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../features/chart/cities.dart';
import '../features/pocket/pocket.dart';
import '../features/two/people.dart';
import 'app_state.dart';

/// Hands the file to the phone's share sheet; the user picks where it goes.
/// False when the user closed the sheet.
final saveFileProvider =
    Provider<Future<bool> Function(Uint8List bytes, String name, Rect from)>(
      (_) => (bytes, name, from) async {
        final result = await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(bytes, mimeType: 'application/json', name: name),
            ],
            fileNameOverrides: [name],
            sharePositionOrigin: from,
          ),
        );
        return result.status != ShareResultStatus.dismissed;
      },
    );

/// The file the user picks, or null. Larger files than any backup are not read.
final openFileProvider = Provider<Future<Uint8List?> Function()>(
  (_) => () async {
    // Every file is offered: phones do not agree on what a JSON file is, and
    // [Backup.restore] checks what is inside.
    final file = await openFile();
    if (file == null) return null;
    if (await file.length() > 5 * 1024 * 1024) throw const FormatException();
    return file.readAsBytes();
  },
);

/// What a backup holds: what the user wrote and answered. How this phone looks
/// and when it rings is chosen anew.
const _kept = ['birth', 'days', 'jobs', 'people', 'place'];

final backupProvider = Provider((ref) => Backup(ref));

class Backup {
  Backup(this._ref);

  final Ref _ref;

  Uint8List write() {
    final prefs = _ref.read(prefsProvider);
    return utf8.encode(
      jsonEncode({
        'app': 'astro',
        'version': 1,
        for (final key in _kept) key: ?prefs.getString(key),
      }),
    );
  }

  /// Puts the backup in place of everything here. Throws a [FormatException],
  /// and changes nothing, unless all of it can be read.
  Future<void> restore(Uint8List bytes) async {
    final Map<String, String?> saved;
    try {
      final file = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (file['app'] != 'astro' || file['version'] != 1) {
        throw const FormatException();
      }
      saved = {for (final key in _kept) key: file[key] as String?};
      _check(saved);
    } on Object catch (error) {
      // Somebody else's file can go wrong in any way.
      throw FormatException('$error');
    }
    final prefs = _ref.read(prefsProvider);
    for (final MapEntry(:key, :value) in saved.entries) {
      value == null
          ? await prefs.remove(key)
          : await prefs.setString(key, value);
    }
    _ref
      ..invalidate(pocketProvider)
      ..invalidate(peopleProvider)
      ..invalidate(placeProvider)
      ..invalidate(appStateProvider);
  }

  void _check(Map<String, String?> saved) {
    final now = _ref.read(clockProvider)();
    void need(bool ok) => ok ? null : throw const FormatException();
    void needBirth(DateTime day, int? minutes) => need(
      day.year >= 1920 &&
          !day.isAfter(now) &&
          (minutes == null || minutes >= 0 && minutes < 24 * 60),
    );
    void needDay(String day) => need(dayKey(DateTime.parse(day)) == day);

    final state = AppStateNotifier.read(saved['birth'], saved['days']);
    needBirth(state.birth!.date, state.birth!.minutes);
    state.days.keys.forEach(needDay);
    for (final job in PocketNotifier.read(saved['jobs'])) {
      if (job.done case final day?) needDay(day);
    }
    for (final person in PeopleNotifier.read(saved['people'])) {
      needBirth(person.born, person.minutes);
    }
    final place = saved['place'];
    need(place == null || cities.any((city) => city.name == place));
  }
}
