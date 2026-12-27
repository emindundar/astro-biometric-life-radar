import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../features/chart/cities.dart';
import '../features/mail/letter.dart';
import '../features/pocket/pocket.dart';
import '../features/time/traces.dart';
import '../features/two/people.dart';
import 'app_state.dart';
import 'sweep.dart';

final saveFileProvider =
    Provider<Future<bool> Function(Uint8List bytes, String name, Rect from)>(
      (_) => (bytes, name, from) async {
        if (defaultTargetPlatform == TargetPlatform.android) {
          return await const MethodChannel(
                'astro/keep',
              ).invokeMethod<bool>('file', {'bytes': bytes, 'name': name}) ??
              false;
        }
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

final openFileProvider = Provider<Future<Uint8List?> Function()>(
  (_) => () async {
    final file = await openFile();
    if (file == null) return null;
    try {
      if (await file.length() > 5 * 1024 * 1024) throw const FormatException();
      return await file.readAsBytes();
    } finally {
      await sweepCopies(File(file.path).parent);
      await sweepCopies();
    }
  },
);

const _kept = ['birth', 'days', 'jobs', 'people', 'letters', 'traces', 'place'];

typedef Saved = Map<String, String>;

final backupProvider = Provider((ref) => Backup(ref));

class Backup {
  Backup(this._ref);

  final Ref _ref;

  Saved snapshot() {
    final prefs = _ref.read(prefsProvider);
    return {for (final key in _kept) key: ?prefs.getString(key)};
  }

  Uint8List write() =>
      utf8.encode(jsonEncode({'app': 'astro', 'version': 1, ...snapshot()}));

  Future<void> restore(Uint8List bytes) async => _put(check(bytes));

  Saved check(Uint8List bytes) {
    final Saved saved;
    try {
      final file = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (file['app'] != 'astro' || file['version'] != 1) {
        throw const FormatException();
      }
      saved = {for (final key in _kept) key: ?file[key] as String?};
      _check(saved);
    } on Object catch (error) {
      throw FormatException('$error');
    }
    return saved;
  }

  Future<void> put(Saved saved) {
    try {
      _check(saved);
    } on Object catch (error) {
      throw FormatException('$error');
    }
    return _put(saved);
  }

  Future<void> _put(Saved saved) async {
    final prefs = _ref.read(prefsProvider);
    final written = [
      AppStateNotifier.forgetTimes(prefs, saved['days']),
      for (final key in _kept)
        switch (saved[key]) {
          null => prefs.remove(key),
          final value => prefs.setString(key, value),
        },
    ];
    _ref
      ..invalidate(pocketProvider)
      ..invalidate(peopleProvider)
      ..invalidate(lettersProvider)
      ..invalidate(tracesProvider)
      ..invalidate(placeProvider)
      ..invalidate(appStateProvider);
    await Future.wait(written);
  }

  void _check(Saved saved) {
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
    for (final letter in LettersNotifier.read(saved['letters'])) {
      needDay(letter.written);
      needDay(letter.opens);
    }
    for (final trace in TracesNotifier.read(saved['traces'])) {
      needDay(trace.day);
    }
    final place = saved['place'];
    need(place == null || cities.any((city) => city.name == place));
  }
}
