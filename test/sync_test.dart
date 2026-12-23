import 'dart:convert';

import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/cloud.dart';
import 'package:astro/src/core/merge.dart';
import 'package:astro/src/core/sync.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sky implements Cloud, Account {
  List<String> files = [];
  Exception? weather;
  bool willing = true;
  int writes = 0;

  void Function()? meanwhile;

  @override
  Future<List<String>> read() async {
    if (weather case final e?) throw e;
    final found = [...files];
    await Future<void>.delayed(Duration.zero);
    meanwhile?.call();
    return found;
  }

  @override
  Future<void> write(String text) async {
    if (weather case final e?) throw e;
    writes++;
    files = [text];
  }

  @override
  Future<Cloud?> connect() async => willing ? this : null;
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

  test('nothing is sent before the user connects', () async {
    final a = await phone({'birth': birth});
    await a
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.mid));
    await of(a).run();
    expect(sky.writes, 0);
    sky.willing = false;
    expect(await of(a).connect(), isFalse);
    expect(a.read(syncProvider), SyncState.off);
  });

  test('a new phone gets everything, and both go on together', () async {
    final a = await phone({'birth': birth, 'place': 'İzmir'});
    await a.read(pocketProvider.notifier).add('Çamaşır', Energy.low);
    expect(await of(a).connect(), isTrue);
    final b = await phone({});
    expect(await of(b).connect(), isTrue);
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
    await of(a).connect();
    sky.meanwhile = () => a
        .read(appStateProvider.notifier)
        .saveDay(now, const DayEntry(Energy.high));
    await of(a).run();
    sky.meanwhile = null;
    expect(a.read(appStateProvider).days, hasLength(1));
    await of(a).run();
    expect(sky.files.single, contains('high'));
  });

  test('without a connection nothing breaks, and it is made good', () async {
    final a = await phone({'birth': birth});
    await of(a).connect();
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
    sky.files = ['{"app":"astro","version":2,"items":{}}'];
    final a = await phone({'birth': birth});
    expect(await of(a).connect(), isFalse);
    expect(a.read(syncProvider), SyncState.unreadable);
    expect(sky.writes, 0);
    expect(a.read(appStateProvider).birth, isNotNull);
  });

  test('a file cut off at birth, or made twice, is put right', () async {
    final a = await phone({'birth': birth});
    sky.files = ['', encodeItems(const {})];
    expect(await of(a).connect(), isTrue);
    expect(sky.files, hasLength(1));
    expect(sky.files.single, contains('1990'));
  });

  test(
    'what is deleted on one phone does not come back from another',
    () async {
      final a = await phone({'birth': birth});
      await of(a).connect();
      final b = await phone({});
      await of(b).connect();
      await of(a).erase();
      expect(sky.files.single, isNot(contains('1990')));
      expect(of(a).isConnected, isFalse);

      await of(b).run();
      expect(b.read(syncProvider), SyncState.erased);
      expect(b.read(appStateProvider).birth, isNotNull);
      expect(sky.files.single, isNot(contains('1990')));
      expect(await of(b).connect(), isTrue);
      expect(sky.files.single, contains('1990'));
    },
  );

  test('deleting says so when the cloud cannot be reached', () async {
    final a = await phone({'birth': birth});
    await of(a).connect();
    sky.weather = CloudAway();
    await expectLater(of(a).erase(), throwsA(isA<CloudAway>()));
    expect(of(a).isConnected, isTrue);
  });

  test('leaving keeps both copies and sends nothing more', () async {
    final a = await phone({'birth': birth});
    await of(a).connect();
    await of(a).leave();
    await a.read(pocketProvider.notifier).add('Sonra', Energy.low);
    await of(a).run();
    expect(a.read(syncProvider), SyncState.off);
    expect(sky.files.single, isNot(contains('Sonra')));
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
}
