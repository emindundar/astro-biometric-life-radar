import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';

const signs = [
  'Koç',
  'Boğa',
  'İkizler',
  'Yengeç',
  'Aslan',
  'Başak',
  'Terazi',
  'Akrep',
  'Yay',
  'Oğlak',
  'Kova',
  'Balık',
];

String signOf(double longitude) => signs[longitude ~/ 30 % 12];

double sunLongitude(DateTime utc) =>
    eph.position(eph.Body.sun, eph.julianDayUt(utc)).longitude;

double moonLongitude(DateTime utc) =>
    eph.position(eph.Body.moon, eph.julianDayUt(utc)).longitude;

List<double> houseCusps(DateTime utc, num latitude, num longitude) => eph
    .houses(
      eph.julianDayUt(utc),
      latitude.toDouble(),
      longitude.toDouble(),
      eph.HouseSystem.placidus,
    )
    .cusps;

class BirthData {
  const BirthData({required this.date, required this.city, this.minutes});

  final DateTime date;

  final int? minutes;
  final City city;

  DateTime get utc {
    if (tz.timeZoneDatabase.locations.isEmpty) tzdata.initializeTimeZones();
    final m = minutes ?? 12 * 60;
    final local = tz.TZDateTime(
      tz.getLocation(city.zone),
      date.year,
      date.month,
      date.day,
      m ~/ 60,
      m % 60,
    );
    return DateTime.fromMillisecondsSinceEpoch(
      local.millisecondsSinceEpoch,
      isUtc: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': [date.year, date.month, date.day],
    'minutes': minutes,
    'city': city.name,
  };

  factory BirthData.fromJson(Map<String, dynamic> json) {
    final date = (json['date'] as List).cast<int>();
    return BirthData(
      date: DateTime(date[0], date[1], date[2]),
      minutes: json['minutes'] as int?,
      city: cities.firstWhere((c) => c.name == json['city']),
    );
  }
}

class NatalChart {
  NatalChart(BirthData birth)
    : _sun = sunLongitude(birth.utc),
      _moon = moonLongitude(birth.utc),
      sunIsSure = birth.minutes != null || _sameSunAllDay(birth),
      _cusps = birth.minutes == null
          ? null
          : houseCusps(birth.utc, birth.city.latitude, birth.city.longitude);

  final double _sun;
  final double _moon;
  final List<double>? _cusps;

  final bool sunIsSure;

  static bool _sameSunAllDay(BirthData birth) =>
      {
        for (final minutes in [0, 24 * 60 - 1])
          signOf(
            sunLongitude(
              BirthData(
                date: birth.date,
                minutes: minutes,
                city: birth.city,
              ).utc,
            ),
          ),
      }.length ==
      1;

  String get sunSign => signOf(_sun);
  String get moonSign => signOf(_moon);

  String? get risingSign => _cusps == null ? null : signOf(_cusps[0]);

  String houseName(int house) => _cusps != null
      ? 'haritanın $house. evinde'
      : sunIsSure
      ? 'Güneş burcundan sayınca $house. evde'
      : 'Güneş burcun $sunSign ise $house. evde';

  int houseOf(double longitude) {
    final cusps = _cusps;
    if (cusps == null) return (longitude ~/ 30 - _sun ~/ 30) % 12 + 1;
    for (var i = 0; i < 12; i++) {
      final size = (cusps[(i + 1) % 12] - cusps[i]) % 360;
      if ((longitude - cusps[i]) % 360 < size) return i + 1;
    }
    throw StateError('No house for $longitude in $cusps');
  }
}
