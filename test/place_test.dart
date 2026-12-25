import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/where.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  late City here, there;
  late Future<Spot> Function() spot;
  late List<bool> asked;
  late SharedPreferences prefs;

  Spot at(City city) => (latitude: city.latitude, longitude: city.longitude);

  setUp(() async {
    now = DateTime(2026, 12, 25, 9);
    final near = cities.where((c) => cityOverhead(null, c, now) != null);
    here = near.first;
    there = near.last;
    asked = [];
    spot = () async => at(there);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer open() {
    final box = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        whereProvider.overrideWithValue(({bool quiet = false}) {
          asked.add(quiet);
          return spot();
        }),
      ],
    );
    addTearDown(box.dispose);
    return box;
  }

  test('who was found by location is found again in the next city', () async {
    final box = open();
    await box.read(placeProvider.notifier).follow(here);
    await box.read(placeProvider.notifier).lookAgain();
    expect(box.read(placeProvider), there);
    expect(asked, [true]);
    expect(open().read(placeProvider), there);
  });

  test('location is never read for who did not ask for it', () async {
    final box = open();
    await box.read(placeProvider.notifier).lookAgain();
    await box.read(placeProvider.notifier).choose(here);
    await box.read(placeProvider.notifier).lookAgain();
    expect(asked, isEmpty);
    expect(box.read(placeProvider), here);
  });

  test('a city picked from the list ends the following', () async {
    final box = open();
    await box.read(placeProvider.notifier).follow(there);
    await box.read(placeProvider.notifier).choose(here);
    await open().read(placeProvider.notifier).lookAgain();
    expect(asked, isEmpty);
    expect(open().read(placeProvider), here);
  });

  test('a lost, denied, faraway or foreign spot keeps the city', () async {
    final box = open();
    final place = box.read(placeProvider.notifier);
    await place.follow(here);
    final foreign = cities.firstWhere(
      (c) => cityOverhead(null, c, now) == null,
    );
    for (final answer in <Future<Spot> Function()>[
      () async => throw PlatformException(code: 'denied'),
      () async => throw MissingPluginException(),
      () async => (latitude: 0.0, longitude: -150.0),
      () async => at(foreign),
    ]) {
      spot = answer;
      await place.lookAgain();
      expect(box.read(placeProvider), here);
    }
    expect(asked, hasLength(4));
    spot = () async => at(there);
    await place.lookAgain();
    expect(box.read(placeProvider), there);
  });

  test('opening again and again does not look again and again', () async {
    final place = open().read(placeProvider.notifier);
    await place.follow(here);
    await place.lookAgain();
    now = now.add(const Duration(minutes: 10));
    await place.lookAgain();
    expect(asked, hasLength(1));
    now = now.add(const Duration(minutes: 30));
    await place.lookAgain();
    now = now.subtract(const Duration(days: 1));
    await place.lookAgain();
    expect(asked, hasLength(3));
  });

  test('an answer that comes too late undoes nothing', () async {
    for (final change in <Future<void> Function(PlaceNotifier)>[
      (place) => place.choose(here),
      (place) => place.forget(),
    ]) {
      final box = open();
      final place = box.read(placeProvider.notifier);
      await place.follow(here);
      late Future<void> changed;
      spot = () async {
        changed = change(place);
        return at(there);
      };
      await place.lookAgain();
      await changed;
      expect(box.read(placeProvider), isNot(there));
      expect(open().read(placeProvider), isNot(there));
    }
  });

  test('the followed city stays out of the backup and the cloud', () async {
    final box = open();
    await box.read(placeProvider.notifier).follow(there);
    expect(box.read(backupProvider).snapshot(), isEmpty);
    await box.read(appStateProvider.notifier).deleteEverything();
    expect(open().read(placeProvider), isNull);
  });
}
