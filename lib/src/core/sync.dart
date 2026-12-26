import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/pocket/pocket.dart';
import '../features/mail/letter.dart';
import '../features/time/traces.dart';
import '../features/two/people.dart';
import 'app_state.dart';
import 'backup.dart';
import 'cloud.dart';
import 'merge.dart';

abstract interface class Account {
  Future<Cloud?> connect();

  Future<Cloud?> resume();

  Future<void> leave();
}

final accountProvider = Provider<Account?>((ref) => null);

enum SyncState {
  off,
  working,
  done,
  away,
  denied,
  full,
  unreadable,
  erasing,
  erased,
  changed,
}

final syncProvider = NotifierProvider<Sync, SyncState>(Sync.new);

class Sync extends Notifier<SyncState> {
  static const _connectedKey = 'connected';
  static const _seenKey = 'seen';

  Cloud? _cloud;
  Timer? _soon;
  Future<void> _last = Future.value();
  Future<void>? _run;

  bool get isConnected =>
      ref.read(prefsProvider).getBool(_connectedKey) ?? false;

  @override
  SyncState build() {
    ref
      ..listen(appStateProvider, (_, _) => _plan())
      ..listen(pocketProvider, (_, _) => _plan())
      ..listen(peopleProvider, (_, _) => _plan())
      ..listen(lettersProvider, (_, _) => _plan())
      ..listen(tracesProvider, (_, _) => _plan())
      ..listen(placeProvider, (_, _) => _plan());
    final lifecycle = AppLifecycleListener(onResume: run, onPause: run);
    ref.onDispose(() {
      _soon?.cancel();
      lifecycle.dispose();
    });
    if (!isConnected) return SyncState.off;
    scheduleMicrotask(run);
    return SyncState.done;
  }

  void _plan() {
    if (!isConnected) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 3), run);
  }

  Future<T> _alone<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> run() => _run ??= _alone(() async {
    if (isConnected) await _trip();
  }).whenComplete(() => _run = null);

  Future<bool> connect({required Future<bool> Function() mayMerge}) async {
    final Cloud? cloud;
    final before = state;
    state = SyncState.working;
    try {
      cloud = await ref.read(accountProvider)!.connect();
    } on CloudDenied {
      state = SyncState.denied;
      return false;
    } on CloudAway {
      state = SyncState.away;
      return false;
    }
    if (cloud == null) {
      state = before;
      return false;
    }
    return _alone(() async {
      _cloud = cloud;
      await _trip(mayMerge: mayMerge);
      return isConnected;
    });
  }

  Future<void> leave() {
    _soon?.cancel();
    return _alone(() => _stop(SyncState.off));
  }

  Future<void> forget() => _alone(() async {
    if (isConnected) await _stop(SyncState.off);
    await ref.read(prefsProvider).remove(_seenKey);
  });

  Future<void> erase() {
    _soon?.cancel();
    return _alone(() async {
      if (isConnected) {
        final before = state;
        state = SyncState.erasing;
        try {
          await _eraseCloud();
        } on Object {
          state = before;
          rethrow;
        }
        await _stop(SyncState.off);
      }
      await ref.read(prefsProvider).remove(_seenKey);
    });
  }

  Future<void> _eraseCloud() async {
    final cloud = _cloud ?? await ref.read(accountProvider)?.resume();
    if (cloud == null) throw CloudDenied();
    final there = await cloud.read();
    final seen = _seen;
    final ours = there
        .where((text) => text.isNotEmpty && !isErased(text))
        .every((text) => decodeCopy(text).id == seen?.id);
    if (!ours) throw CloudDenied();
    try {
      await cloud.write(encodeErased());
    } on CloudFull {
      await cloud.clear();
    }
  }

  Copy? get _seen => switch (ref.read(prefsProvider).getString(_seenKey)) {
    final text? => decodeCopy(text),
    null => null,
  };

  Future<void> _stop(SyncState next) async {
    _cloud = null;
    state = next;
    await ref.read(prefsProvider).remove(_connectedKey);
    await ref.read(accountProvider)?.leave();
  }

  Future<void> _trip({Future<bool> Function()? mayMerge}) async {
    state = SyncState.working;
    try {
      final cloud = _cloud ??= await ref.read(accountProvider)?.resume();
      if (cloud == null) throw CloudDenied();
      final backup = ref.read(backupProvider);
      final prefs = ref.read(prefsProvider);

      final texts = [
        for (final text in await cloud.read())
          if (text.isNotEmpty) text,
      ];
      final erased = texts.any(isErased);
      if (erased && mayMerge == null) return await _stop(SyncState.erased);
      final copies = [
        for (final text in texts)
          if (!isErased(text)) decodeCopy(text),
      ];
      final there = copies
          .map((copy) => copy.items)
          .fold(<String, Item>{}, merge);
      final ids = [for (final copy in copies) copy.id]..sort();

      final last = _seen;
      final known = last != null && ids.contains(last.id);
      if (!known) {
        if (mayMerge == null) return await _stop(SyncState.changed);
        final both =
            there.values.any((item) => item.text != null) &&
            backup.snapshot().isNotEmpty;
        if (both && !await mayMerge()) return await _stop(SyncState.off);
      }

      final here = backup.snapshot();
      final now = ref.read(clockProvider)().millisecondsSinceEpoch;
      final all = merge(
        stamp(known ? last.items : null, here, now, there),
        there,
      );
      final saved = join(all, here);
      if (saved.isNotEmpty && !mapEquals(saved, here)) await backup.put(saved);
      final text = encodeCopy((id: ids.firstOrNull ?? newId(), items: all));
      if (texts.length != 1 || erased || !mapEquals(all, there)) {
        await cloud.write(text);
      }
      await prefs.setString(_seenKey, text);
      await prefs.setBool(_connectedKey, true);
      state = SyncState.done;
    } on CloudDenied {
      _cloud = null;
      state = SyncState.denied;
    } on CloudFull {
      state = SyncState.full;
    } on FormatException {
      state = SyncState.unreadable;
    } on Object {
      state = SyncState.away;
    }
  }
}
