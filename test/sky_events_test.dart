import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/sky/sky_events.dart';
import 'package:flutter_test/flutter_test.dart';

import 'daily_card_test.dart' show isBanned;
import 'sky_now_test.dart' show istanbul;

void main() {
  final years = skyEvents(DateTime.utc(2026, 12, 24), istanbul, days: 1100);
  List<SkyEvent> of(SkyEventKind kind) => [
    for (final e in years)
      if (e.kind == kind) e,
  ];

  test('the eclipses are the ones İstanbul will really see', () {
    expect(
      [for (final e in of(SkyEventKind.sunEclipse)) e.date],
      ['2 Ağustos, 12.39'],
    );
    expect(of(SkyEventKind.sunEclipse).single.amount, closeTo(0.665, 0.005));
    expect(of(SkyEventKind.sunEclipse).single.words, contains('gözlüğü'));
    expect(
      [for (final e in of(SkyEventKind.moonEclipse)) '${e.date} ${e.title}'],
      [
        '12 Ocak, 07.14 Parçalı Ay tutulması',
        '6 Temmuz, 21.18 Parçalı Ay tutulması',
        '31 Aralık, 19.52 Tam Ay tutulması',
        '25-26 Haziran gecesi, 05.12 Parçalı Ay tutulması',
        '20-21 Aralık gecesi, 01.40 Tam Ay tutulması',
      ],
    );
  });

  test('an eclipse below the horizon is left out', () {
    final newYork = cities.firstWhere((c) => c.name == 'New York');
    expect(
      skyEvents(
        DateTime.utc(2027, 7, 20),
        newYork,
        days: 30,
      ).where((e) => e.kind == SkyEventKind.sunEclipse),
      isEmpty,
    );
  });

  test('meteor nights fall on the published peaks', () {
    expect(
      [
        for (final e in of(SkyEventKind.meteors).take(7))
          '${e.title.split(' gök').first} ${e.date}',
      ],
      [
        'Quadrantid 3-4 Ocak gecesi',
        'Lirid 22-23 Nisan gecesi',
        'Eta Akuarid 6-7 Mayıs gecesi',
        'Perseid 12-13 Ağustos gecesi',
        'Orionid 21-22 Ekim gecesi',
        'Leonid 17-18 Kasım gecesi',
        'Geminid 14-15 Aralık gecesi',
      ],
    );
  });

  test('a meeting is close, dark and above the horizon', () {
    final meetings = of(SkyEventKind.meeting);
    expect(meetings.length, greaterThan(8));
    expect(
      meetings.any(
        (e) =>
            e.title == 'Venüs ile Jüpiter yan yana' &&
            e.at.difference(DateTime.utc(2028, 11, 10, 3)).inDays.abs() < 2,
      ),
      isTrue,
    );
    for (final e in meetings) {
      expect(e.amount, lessThan(e.title.startsWith('Ay') ? 5 : 2));
    }
  });

  test('a night that crosses midnight is named after both days', () {
    SkyEvent at(DateTime local) => SkyEvent(
      SkyEventKind.meteors,
      local.subtract(const Duration(hours: 3)),
      const Duration(hours: 3),
      '',
      '',
    );
    final late = at(DateTime.utc(2027, 9, 1, 3));
    expect(late.date, '31 Ağustos - 1 Eylül gecesi');
    DateTime now(int day, int hour) => DateTime.utc(2027, 8, day, hour - 3);
    expect(late.when(now(31, 9)), 'Bu gece');
    expect(late.when(now(32, 2)), 'Bu gece');
    expect(late.when(now(30, 9)), 'Yarın');
    expect(late.when(now(21, 9)), '10 gün sonra');
    expect(at(DateTime.utc(2027, 8, 2, 12)).when(now(2, 9)), 'Bugün');
    expect(at(DateTime.utc(2027, 8, 2, 19)).when(now(2, 9)), 'Bu akşam');
    final dawn = at(DateTime.utc(2027, 8, 3, 6, 20));
    expect(dawn.when(now(3, 4)), 'Bu sabah');
    expect(dawn.when(now(2, 9)), 'Yarın sabah');
    expect(late.when(now(31, 2)), 'Yarın');
  });

  test('events only say what the sky does', () {
    for (final e in years) {
      expect(isBanned('${e.title} ${e.words}'), isFalse, reason: e.words);
      expect(e.words, isNotEmpty);
    }
    expect([
      for (final e in years) e.at,
    ], orderedEquals([...years.map((e) => e.at)]..sort()));
  });
}
