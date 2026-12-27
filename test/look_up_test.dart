import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart' show signs;
import 'package:astro/src/features/sky/look_up.dart';
import 'package:astro/src/features/sky/sky_now.dart';
import 'package:astro/src/features/sky/star_data.dart';
import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;

City city(String name) => cities.firstWhere((c) => c.name == name);

void main() {
  test('planets and stars stand where another program puts them', () {
    final file = File('test/fixtures/sky_places.json').readAsStringSync();
    for (final row in jsonDecode(file) as List) {
      final utc = DateTime.parse('${_iso(row['utc'] as String)}Z');
      final where = city(row['city'] as String);
      (row['places'] as Map).forEach((name, value) {
        final star = stars[name];
        final Place mine = star == null
            ? bodyPlace(name as String, utc, where)
            : starPlace(star.$1, star.$2, utc, where);
        final other = (
          altitude: (value[0] as num).toDouble(),
          azimuth: (value[1] as num).toDouble(),
          hourAngle: 0.0,
        );
        expect(
          apart(mine, other),
          lessThan(name == 'moon' ? 1.1 : 0.2),
          reason: '$name ${row['city']} $utc',
        );
      });
    }
  });

  test('every city knows how far its compass is off', () {
    expect(compassErrors.keys, unorderedEquals(cities.map((c) => c.name)));
  });

  test('every line runs between known stars', () {
    expect(
      figures.values
          .expand((f) => f)
          .expand((l) => l)
          .where((s) => !stars.containsKey(s)),
      [],
    );
  });

  const dip = 58 * pi / 180;

  test('a phone lying on the table, its top to the north, sees the ground', () {
    final hold = Hold.felt(
      (x: 0, y: 0, z: 1),
      (x: 0, y: 45 * cos(dip), z: -45 * sin(dip)),
      0,
    )!;
    expect(hold.altitude, closeTo(-90, 0.1));
    expect(hold.east.x, closeTo(1, 1e-9));
    expect(hold.north.y, closeTo(1, 1e-9));
  });

  test('held upright it looks where its back points', () {
    final north = Hold.felt(
      (x: 0, y: 1, z: 0),
      (x: 0, y: -45 * sin(dip), z: -45 * cos(dip)),
      0,
    )!;
    expect(sin(north.azimuth * pi / 180), closeTo(0, 1e-9));
    expect(cos(north.azimuth * pi / 180), closeTo(1, 1e-9));
    expect(north.altitude, closeTo(0, 1e-9));
    final east = Hold.felt(
      (x: 0, y: 1, z: 0),
      (x: -45 * cos(dip), y: -45 * sin(dip), z: 0),
      0,
    )!;
    expect(east.azimuth, closeTo(90, 1e-6));
  });

  test('a compass that points 6 degrees too far east is put right', () {
    final hold = Hold.felt(
      (x: 0, y: 1, z: 0),
      (x: 0, y: -45 * sin(dip), z: -45 * cos(dip)),
      6,
    )!;
    expect(hold.azimuth, closeTo(6, 1e-6));
  });

  test('towards and see agree, and right on the screen is right', () {
    final hold = Hold.towards(130, 35);
    expect(hold.azimuth, closeTo(130, 1e-6));
    expect(hold.altitude, closeTo(35, 1e-6));
    expect(hold.see(130, 35).z, closeTo(-1, 1e-9));
    expect(hold.see(140, 35).x, greaterThan(0));
    expect(hold.see(130, 45).y, greaterThan(0));
    final up = hold.up;
    final (n, d) = (45 * cos(dip), -45 * sin(dip));
    final back = Hold.felt(up, (
      x: hold.north.x * n + up.x * d,
      y: hold.north.y * n + up.y * d,
      z: hold.north.z * n + up.z * d,
    ), 0)!;
    expect(back.azimuth, closeTo(130, 1e-6));
    expect(back.altitude, closeTo(35, 1e-6));
  });

  test('without a magnet there is no direction, not a made-up one', () {
    expect(Hold.felt((x: 0, y: 0, z: 1), (x: 0, y: 0, z: 0), 0), isNull);
    expect(Hold.felt((x: 0, y: 0, z: 1), (x: 0, y: 0, z: -40), 0), isNull);
  });

  test('the path of the signs passes where the sun and the planets stand', () {
    for (var day = 0; day < 365; day += 9) {
      final at = DateTime.utc(2027, 1, 1 + day, day % 24);
      final sky = Overhead(at, city('İzmir'));
      final jd = eph.julianDayUt(at);
      final sun = eph.position(eph.Body.sun, jd).longitude;
      expect(apart(sky.onPath(sun), sky.sun), lessThan(0.05));
      final venus = eph.position(eph.Body.venus, jd).longitude;
      expect(apart(sky.onPath(venus), sky.bodies['venus']!), lessThan(9));
    }
  });

  test('the rising sign stands on the eastern horizon', () {
    for (var hour = 0; hour < 24 * 30; hour += 5) {
      final sky = Overhead(
        DateTime.utc(2027, 3).add(Duration(hours: hour)),
        city('Ankara'),
      );
      expect(sky.risingAt.altitude, closeTo(0, 0.1));
      expect(sky.risingAt.azimuth, inInclusiveRange(50, 130));
    }
  });

  test('what is under our feet is offered too, and told to be there', () {
    final sky = Overhead(
      DateTime.utc(2026, 12, 23, 21),
      city('İstanbul'),
      bornSun: 5,
    );
    final sun = sky.beneath.firstWhere((s) => s.body == 'sun');
    expect(sun.place.altitude, lessThan(-20));
    expect(sun.fact, contains('ayağının altında'));
    expect(sun.fact, contains('Oğlak burcunda'));
    for (final sight in [...sky.beneath, ...sky.own]) {
      expect(isBanned(sight.fact), isFalse, reason: sight.fact);
    }
    expect({...sky.all.map((s) => s.name)}, hasLength(sky.all.length));
  });

  test('nobody is led to the sun, even by their own sign', () {
    for (var hour = 0; hour < 24 * 365; hour += 7) {
      final sky = Overhead(
        DateTime.utc(2027).add(Duration(hours: hour)),
        city('İstanbul'),
        bornSun: 100,
      );
      if (sky.sun.altitude < -1) continue;
      for (final sight in sky.all.where((s) => s.place.altitude > -8)) {
        expect(
          apart(sight.place, sky.sun),
          greaterThan(18),
          reason: sight.name,
        );
      }
    }
  });

  test('every sign has its stars drawn in the sky', () {
    for (final sign in signs) {
      final middle = figures[sign]!.expand((l) => l).toSet();
      expect(middle.length, greaterThan(3), reason: sign);
    }
  });

  test('nothing is offered low down or next to the sun, whatever the hour', () {
    for (var hour = 0; hour < 24 * 400; hour += 7) {
      final sky = Overhead(
        DateTime.utc(2027).add(Duration(hours: hour)),
        city('İstanbul'),
      );
      for (final sight in sky.sights) {
        expect(sight.place.altitude, greaterThan(8));
        expect(apart(sight.place, sky.sun), greaterThan(20));
        expect(isBanned(sight.fact), isFalse, reason: sight.fact);
      }
      if (!sky.isDark) {
        expect(sky.visible.where((s) => s.body != 'moon'), isEmpty);
      } else {
        expect(sky.visible, isNotEmpty);
      }
    }
  });
}

String _iso(String text) {
  final [day, time] = text.split(' ');
  String two(String n) => n.padLeft(2, '0');
  final [y, m, d] = day.split('-');
  final [h, min] = time.split(':');
  return '$y-${two(m)}-${two(d)}T${two(h)}:${two(min)}:00';

  test('only what is deep under the ground is called under our feet', () {
    final city = cities.firstWhere((c) => c.name == 'İstanbul');
    final said = <bool>{};
    for (var hour = 0; hour < 24; hour++) {
      final sky = Overhead(DateTime(2026, 12, 27, hour), city);
      for (final sight in sky.beneath) {
        final isDeep = sight.fact.contains('ayağının altında');
        expect(isDeep, sight.place.altitude < -45);
        said.add(isDeep);
      }
    }
    expect(said, {true, false});
  });
}
