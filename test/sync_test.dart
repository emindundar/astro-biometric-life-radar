import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/cloud.dart';
import 'package:astro/src/features/time/traces.dart';
import 'package:astro/src/core/merge.dart';
import 'package:astro/src/core/sync.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:astro/src/features/two/people.dart';
import 'package:astro/src/features/two/two.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sky implements Cloud, Account {
  List<String> files = [];
  Exception? weather;
  bool full = false;
  bool willing = true;
  Completer<void>? gate, asking;
  int writes = 0;

  void Function()? meanwhile;

  @override
  Future<List<String>> read() async {
    if (weather case final e?) throw e;
    final found = [...files];
    await gate?.future;
    await Future<void>.delayed(Duration.zero);
    meanwhile?.call();
    return found;
  }

  @override
  Future<void> write(String text) async {
    if (weather case final e?) throw e;
    if (full) throw CloudFull();
    writes++;
    files = [text];
  }

  @override
  Future<void> clear() async => files = [];

  @override
  Future<Cloud?> connect() async {
    await asking?.future;
    return willing ? this : null;
  }

  @override
  Future<Cloud?> resume() async => willing ? this : null;
  @override
  Future<void> leave() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const birth = '{"date":[1990,1,15],"minutes":750,"city":"İstanbul"}';
  late Sky sky;
  late DateTime now;

  setUp(() {
    sky = Sky();
    now = DateTime(2026, 12, 23, 9);
  });

  Future<ProviderContainer> phone(Map<String, Object> values) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(values);
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        clockProvider.overrideWithValue(() => now),
        accountProvider.overrideWithValue(sky),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncProvider, (_, _) {});
    await container.pump();
    return container;
  }

  Sync of(ProviderContainer phone) => phone.read(syncProvider.notifier);

  Future<bool> join(ProviderContainer phone, {bool merge = true}) =>
      of(phone).connect(mayMerge: () async => merge);

  test('nothing is sent before the user connects', () async {
    final a = await phone({'birth': birth});
    await a
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.mid));
    await of(a).run();
    expect(sky.writes, 0);
    sky.willing = false;
    expect(await join(a), isFalse);
    expect(a.read(syncProvider), SyncState.off);
  });

  test('a new phone gets everything, and both go on together', () async {
    final a = await phone({'birth': birth, 'place': 'İzmir'});
    await a.read(pocketProvider.notifier).add('Çamaşır', Energy.low);
    expect(await join(a), isTrue);
    final b = await phone({});
    expect(await join(b), isTrue);
    expect(b.read(appStateProvider).birth!.minutes, 750);
    expect(b.read(placeProvider)!.name, 'İzmir');

    now = now.add(const Duration(hours: 1));
    final jobs = b.read(pocketProvider.notifier);
    await jobs.finish(b.read(pocketProvider).single, now);
    await of(b).run();
    await of(a).run();
    expect(a.read(pocketProvider).single.done, '2026-12-23');

    final writes = sky.writes;
    await of(a).run();
    await of(b).run();
    expect(sky.writes, writes);
  });

  test('an answer given during the trip is not lost', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.meanwhile = () => a
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.high));
    await of(a).run();
    sky.meanwhile = null;
    expect(a.read(appStateProvider).days, hasLength(1));
    await of(a).run();
    expect(sky.files.single, contains('high'));
  });

  test('a new trace goes up by itself', () async {
    final a = await phone({'birth': birth});
    await join(a);
    await a.read(tracesProvider.notifier).leave('Yeni ev', DateTime(2019, 3));
    await Future<void>.delayed(const Duration(milliseconds: 3200));
    expect(sky.files.single, contains('Yeni ev'));
  });

  test('without a connection nothing breaks, and it is made good', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.weather = CloudAway();
    await a.read(pocketProvider.notifier).add('Su iç', Energy.low);
    await of(a).run();
    expect(a.read(syncProvider), SyncState.away);
    expect(a.read(pocketProvider), hasLength(1));
    sky.weather = null;
    await of(a).run();
    expect(a.read(syncProvider), SyncState.done);
    expect(sky.files.single, contains('Su iç'));
    sky.weather = CloudFull();
    await of(a).run();
    expect(a.read(syncProvider), SyncState.full);
  });

  test('a file of a newer Astro is never written over', () async {
    sky.files = ['{"app":"astro","version":3,"items":{}}'];
    final a = await phone({'birth': birth});
    expect(await join(a), isFalse);
    expect(a.read(syncProvider), SyncState.unreadable);
    expect(sky.writes, 0);
    expect(a.read(appStateProvider).birth, isNotNull);
  });

  test('a file cut off at birth, or made twice, is put right', () async {
    final a = await phone({'birth': birth});
    sky.files = [
      '',
      encodeCopy((id: 'b', items: const {})),
      encodeCopy((id: 'a', items: const {})),
    ];
    expect(await join(a), isTrue);
    expect(sky.files, hasLength(1));
    expect(sky.files.single, contains('1990'));
  });

  test(
    'what is deleted on one phone does not come back from another',
    () async {
      final a = await phone({'birth': birth});
      await join(a);
      final b = await phone({});
      await join(b);
      await of(a).erase();
      expect(sky.files.single, isNot(contains('1990')));
      expect(of(a).isConnected, isFalse);

      await of(b).run();
      expect(b.read(syncProvider), SyncState.erased);
      expect(b.read(appStateProvider).birth, isNotNull);
      expect(sky.files.single, isNot(contains('1990')));
      expect(await join(b), isTrue);
      expect(sky.files.single, contains('1990'));
    },
  );

  test('deleting says so when the cloud cannot be reached', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.weather = CloudAway();
    await expectLater(of(a).erase(), throwsA(isA<CloudAway>()));
    expect(of(a).isConnected, isTrue);
  });

  test('a full cloud can still be emptied, and stays empty', () async {
    final a = await phone({'birth': birth});
    await join(a);
    final b = await phone({});
    await join(b);
    sky.full = true;
    await of(a).erase();
    expect(sky.files, isEmpty);
    expect(of(a).isConnected, isFalse);
    sky.full = false;
    await of(b).run();
    expect(b.read(syncProvider), SyncState.changed);
    expect(sky.files, isEmpty);
  });

  test('leaving keeps both copies and sends nothing more', () async {
    final a = await phone({'birth': birth});
    await join(a);
    await of(a).leave();
    await a.read(pocketProvider.notifier).add('Sonra', Energy.low);
    await of(a).run();
    expect(a.read(syncProvider), SyncState.off);
    expect(sky.files.single, isNot(contains('Sonra')));
  });

  test('the copy of another account is not touched without asking', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.files = [
      encodeCopy((
        id: 'other',
        items: {'birth': (time: 5, text: birth.replaceAll('1990', '1985'))},
      )),
    ];
    await of(a).run();
    expect(a.read(syncProvider), SyncState.changed);
    expect(of(a).isConnected, isFalse);
    expect(await join(a, merge: false), isFalse);
    expect(sky.files.single, isNot(contains('1990')));
    expect(a.read(appStateProvider).birth!.date.year, 1990);
  });

  test('a copy that is gone is not quietly made again', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.files = [];
    await of(a).run();
    expect(a.read(syncProvider), SyncState.changed);
    expect(sky.files, isEmpty);
  });

  test('leaving the app does not undo the deletion', () async {
    final a = await phone({'birth': birth});
    await join(a);
    sky.gate = Completer();
    final erased = of(a).erase();
    final run = of(a).run();
    sky.gate!.complete();
    await erased;
    await run;
    expect(sky.files.single, encodeErased());
  });

  test('deleting during the first trip deletes what it brought', () async {
    final a = await phone({'birth': birth});
    sky.gate = Completer();
    final joined = join(a);
    await a.pump();
    final erased = of(a).erase();
    sky.gate!.complete();
    await joined;
    await erased;
    expect(sky.files.single, encodeErased());
    expect(of(a).isConnected, isFalse);
  });

  test('an old phone does not bring the past into a fresh start', () async {
    final a = await phone({'birth': birth});
    await a.read(pocketProvider.notifier).add('Eski', Energy.low);
    await join(a);
    final old = await phone({});
    await join(old);
    await of(a).erase();
    await a.read(pocketProvider.notifier).forget();
    await join(a);
    await of(old).run();
    expect(old.read(syncProvider), SyncState.changed);
    expect(sky.files.single, isNot(contains('Eski')));
  });

  test('changes made while sync was off count when it is back', () async {
    final a = await phone({'birth': birth});
    await a.read(pocketProvider.notifier).add('Silinecek', Energy.low);
    await join(a);
    await of(a).leave();
    await a.read(pocketProvider.notifier).remove(a.read(pocketProvider).single);
    await join(a, merge: false);
    expect(a.read(pocketProvider), isEmpty);
    expect(sky.files.single, isNot(contains('Silinecek')));
  });

  test('something unexpected never leaves it working for ever', () async {
    final a = await phone({'birth': birth});
    sky.weather = Exception('?');
    expect(await join(a), isFalse);
    expect(a.read(syncProvider), SyncState.away);
  });

  test('what a screen holds is still found after a trip', () async {
    final a = await phone({'birth': birth});
    final jobs = a.read(pocketProvider.notifier);
    await jobs.add('Su iç', Energy.low);
    await jobs.add('Su iç', Energy.low);
    final people = a.read(peopleProvider.notifier);
    await people.save(Person('Ayse', DateTime(1991)));
    final job = a.read(pocketProvider).first;
    final person = a.read(peopleProvider).single;
    a
      ..invalidate(pocketProvider)
      ..invalidate(peopleProvider);
    await a.read(pocketProvider.notifier).finish(job, now);
    expect(a.read(pocketProvider).map((j) => j.done), [null, '2026-12-23']);
    await a
        .read(peopleProvider.notifier)
        .save(Person('Ayşe', DateTime(1991)), old: person);
    expect(a.read(peopleProvider).single.name, 'Ayşe');
    await a
        .read(peopleProvider.notifier)
        .remove(Person('Ayşe', DateTime(1991)));
    expect(a.read(peopleProvider), isEmpty);
  });

  group('Google Drive', () {
    late List<String> asked;
    DriveCloud drive(http.Response Function(http.Request) answer) {
      asked = [];
      return DriveCloud(
        MockClient((request) async {
          asked.add('${request.method} ${request.url.path}');
          expect(request.headers['authorization'], 'Bearer x');
          return answer(request);
        }),
        ({bool renew = false}) async => {'authorization': 'Bearer x'},
      );
    }

    http.Response json(Object body, [int status = 200]) => http.Response.bytes(
      utf8.encode(body is String ? body : jsonEncode(body)),
      status,
    );

    test('the first write makes the file, in the hidden folder', () async {
      String? sent;
      final cloud = drive((r) {
        if (r.method == 'GET') {
          expect(r.url.queryParameters['spaces'], 'appDataFolder');
          return json({'files': <Object>[]});
        }
        if (r.method == 'POST') {
          expect(jsonDecode(r.body)['parents'], ['appDataFolder']);
          return json({'id': '1'});
        }
        sent = r.body;
        return json(<String, Object>{});
      });
      expect(await cloud.read(), isEmpty);
      await cloud.write('Çiğdem');
      await cloud.write('Çiğdem 2');
      expect(sent, 'Çiğdem 2');
      expect(asked.where((a) => a.startsWith('POST')), hasLength(1));
    });

    test('a pass that ran out is renewed once', () async {
      final renewed = <bool>[];
      final cloud = DriveCloud(
        MockClient(
          (r) async => r.headers['authorization'] == 'new'
              ? json({'files': <Object>[]})
              : json('', 401),
        ),
        ({bool renew = false}) async {
          renewed.add(renew);
          return {'authorization': renew ? 'new' : 'old'};
        },
      );
      expect(await cloud.read(), isEmpty);
      expect(renewed, [false, true]);
    });

    test('two files become one, after the write', () async {
      final cloud = drive(
        (r) => switch (r.url.path) {
          '/drive/v3/files' => json({
            'files': [
              {'id': '1'},
              {'id': '2'},
            ],
          }),
          _ => json('ş${r.url.pathSegments.last}'),
        },
      );
      expect(await cloud.read(), ['ş1', 'ş2']);
      asked.clear();
      await cloud.write('x');
      expect(asked, [
        'PATCH /upload/drive/v3/files/1',
        'DELETE /drive/v3/files/2',
      ]);
    });

    test('emptying deletes every file', () async {
      final cloud = drive(
        (r) => r.method == 'DELETE'
            ? json('', 204)
            : r.url.path == '/drive/v3/files'
            ? json({
                'files': [
                  {'id': '1'},
                  {'id': '2'},
                ],
              })
            : json(''),
      );
      await cloud.read();
      asked.clear();
      await cloud.clear();
      expect(asked, ['DELETE /drive/v3/files/2', 'DELETE /drive/v3/files/1']);
    });

    test('what goes wrong is told apart', () async {
      for (final (status, body, error) in [
        (401, '', isA<CloudDenied>()),
        (403, '{"reason":"insufficientPermissions"}', isA<CloudDenied>()),
        (403, '{"reason":"storageQuotaExceeded"}', isA<CloudFull>()),
        (403, '{"reason":"userRateLimitExceeded"}', isA<CloudAway>()),
        (500, '', isA<CloudAway>()),
      ]) {
        await expectLater(
          drive((_) => json(body, status)).read(),
          throwsA(error),
          reason: '$status $body',
        );
      }
      final offline = DriveCloud(
        MockClient((_) => throw http.ClientException('offline')),
        ({bool renew = false}) async => {},
      );
      await expectLater(offline.read(), throwsA(isA<CloudAway>()));
    });
  });

  test('the iPhone comes back to Astro after the Google sign-in', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final id = RegExp(
      r'<key>GIDClientID</key>\s*<string>([\w-]+)\.apps\.googleusercontent\.com<',
    ).firstMatch(plist)?[1];
    expect(id, isNotNull);
    expect(plist, contains('<string>com.googleusercontent.apps.$id</string>'));
  });
}
