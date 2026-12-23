import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/pocket/pocket.dart';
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

final accountProvider = Provider<Account>((ref) => throw UnimplementedError());

enum SyncState { off, working, done, away, denied, full, unreadable, erased }

final syncProvider = NotifierProvider<Sync, SyncState>(Sync.new);

class Sync extends Notifier<SyncState> {
  static const _key = 'seen';

  Cloud? _cloud;
  Timer? _soon;
  Future<void>? _running;

  bool get isConnected => ref.read(prefsProvider).getString(_key) != null;

  @override
  SyncState build() {
    ref
      ..listen(appStateProvider, (_, _) => _plan())
      ..listen(pocketProvider, (_, _) => _plan())
      ..listen(peopleProvider, (_, _) => _plan())
      ..listen(placeProvider, (_, _) => _plan());
    final lifecycle = AppLifecycleListener(onResume: run, onPause: run);
    ref.onDispose(() {
      _soon?.cancel();
      lifecycle.dispose();
    });
    if (ref.read(prefsProvider).getString(_key) == null) return SyncState.off;
    scheduleMicrotask(run);
    return SyncState.done;
  }

  void _plan() {
    if (!isConnected) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 3), run);
  }

  Future<bool> connect() async {
    final Cloud? cloud;
    try {
      cloud = await ref.read(accountProvider).connect();
    } on CloudDenied {
      state = SyncState.denied;
      return false;
    } on CloudAway {
      state = SyncState.away;
      return false;
    }
    if (cloud == null) return false;
    _cloud = cloud;
    await _running;
    await _start(joining: !isConnected);
    return isConnected;
  }

  Future<void> leave() async {
    _soon?.cancel();
    await _running;
    await _forget(SyncState.off);
    await ref.read(accountProvider).leave();
  }

  Future<void> erase() async {
    if (!isConnected) return;
    _soon?.cancel();
    await _running;
    final cloud = _cloud ?? await ref.read(accountProvider).resume();
    if (cloud == null) throw CloudDenied();
    await cloud.read();
    await cloud.write(encodeErased());
    await _forget(SyncState.off);
    await ref.read(accountProvider).leave();
  }

  Future<void> run() async {
    if (!isConnected) return;
    await (_running ?? _start());
  }

  Future<void> _start({bool joining = false}) =>
      _running = _once(joining: joining).whenComplete(() => _running = null);

  Future<void> _forget(SyncState next) async {
    _cloud = null;
    state = next;
    await ref.read(prefsProvider).remove(_key);
  }

  Future<void> _once({required bool joining}) async {
    state = SyncState.working;
    try {
      final cloud = _cloud ??= await ref.read(accountProvider).resume();
      if (cloud == null) throw CloudDenied();
      final backup = ref.read(backupProvider);
      final prefs = ref.read(prefsProvider);
      int now() => ref.read(clockProvider)().millisecondsSinceEpoch;

      final texts = [
        for (final text in await cloud.read())
          if (text.isNotEmpty) text,
      ];
      final erased = texts.any(isErased);
      if (erased && !joining) {
        await _forget(SyncState.erased);
        await ref.read(accountProvider).leave();
        return;
      }
      final there = texts
          .where((text) => !isErased(text))
          .map(decodeItems)
          .fold(<String, Item>{}, merge);

      final seen = switch (prefs.getString(_key)) {
        final text? => decodeItems(text),
        null => null,
      };
      final here = backup.snapshot();
      final all = merge(stamp(seen, here, now(), there), there);
      final saved = join(all, here);
      if (saved.isNotEmpty && !mapEquals(saved, here)) await backup.put(saved);
      final text = encodeItems(all);
      await prefs.setString(_key, text);
      if (texts.length != 1 || erased || !mapEquals(all, there)) {
        await cloud.write(text);
      }
      state = SyncState.done;
    } on CloudAway {
      state = SyncState.away;
    } on CloudDenied {
      _cloud = null;
      state = SyncState.denied;
    } on CloudFull {
      state = SyncState.full;
    } on FormatException {
      state = SyncState.unreadable;
    }
  }
}
