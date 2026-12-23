import 'dart:math';

import 'package:astro_ephemeris/astro_ephemeris.dart' as eph;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../chart/cities.dart';

typedef Place = ({double altitude, double azimuth, double hourAngle});

/// The real sky at one moment, and what Pilo says about it. Everything here is
/// computed; where the phone cannot know, it is null and nothing is said.
/// The city whose sky is overhead: the one the user [said], else the one they
/// were [born] in. Null when the phone keeps the time of neither.
City? cityOverhead(City? said, City? born, DateTime now) => [
  ?said,
  ?born,
].where((c) => SkyNow.offsetOf(c, now) == now.timeZoneOffset).firstOrNull;

class SkyNow {
  SkyNow(DateTime now, City city, {Duration? offset})
    : _utc = now.toUtc(),
      _offset = offset ?? now.timeZoneOffset,
      _city = offsetOf(city, now) == (offset ?? now.timeZoneOffset)
          ? city
          : null {
    _sunDay();
  }

  /// The clock of [city] at that moment.
  static Duration offsetOf(City city, DateTime at) {
    if (tz.timeZoneDatabase.locations.isEmpty) tzdata.initializeTimeZones();
    return tz.TZDateTime.from(at, tz.getLocation(city.zone)).timeZoneOffset;
  }

  final DateTime _utc;
  final Duration _offset;

  /// The city of birth, or null when the phone is not in its time zone: then
  /// the user is certainly somewhere else.
  final City? _city;

  DateTime? sunrise, sunset;
  DateTime? _noon;
  Duration? _yesterday;

  int get _day =>
      _utc.add(_offset).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  String get greeting {
    final hour = _utc.add(_offset).hour;
    final set = sunset;
    if (hour < 11 && (hour >= 5 || isDay)) return 'Günaydın!';
    if (hour >= 11 && hour < 18 && (set == null || _utc.isBefore(set))) {
      return 'İyi günler!';
    }
    // "İyi geceler" would be a goodbye.
    return hour >= 11 && hour < 23 ? 'İyi akşamlar!' : 'Merhaba gece kuşu!';
  }

  bool get isDay {
    final (rise, set) = (sunrise, sunset);
    return rise != null &&
        set != null &&
        _utc.isAfter(rise) &&
        _utc.isBefore(set);
  }

  /// How much of the moon's face is lit, 0 to 1.
  double get moonLit => (1 - cos(_elongation * _rad)) / 2;
  bool get moonGrows => _elongation < 180;

  double get _elongation {
    final jd = eph.julianDayUt(_utc);
    return (eph.position(eph.Body.moon, jd).longitude -
            eph.position(eph.Body.sun, jd).longitude) %
        360;
  }

  /// Where a body stands over the city: height above the horizon, and the
  /// direction counted from north over east. The hour angle is 0 where it stands
  /// highest, negative before.
  Place? place(String body) {
    final city = _city;
    if (city == null) return null;
    return bodyPlace(body, _utc, city);
  }

  /// One true thing about this moment. Always with the city: the user may be
  /// far from it, and Türkiye alone is an hour of sky wide.
  String get words {
    final percent = (moonLit * 100).round();
    final city = _city?.name;
    final (rise, set, noon) = (sunrise, sunset, _noon);
    if (city == null || rise == null || set == null || noon == null) {
      return 'Ay\'ın yüzü şu an %$percent aydınlık.';
    }
    final toRise = rise.difference(_utc);
    final toSet = set.difference(_utc);
    if (isDay) {
      if (noon.difference(_utc).abs() <= const Duration(minutes: 40)) {
        return 'Güneş şu sıralar $city göğünde en yüksek yerinde.';
      }
      if (_utc.isBefore(noon)) return _ago(city, -toRise, 'doğdu');
      final growth = (set.difference(rise) - _yesterday!).inSeconds / 60;
      if (toSet > const Duration(hours: 2) &&
          _day.isEven &&
          growth.abs() >= 1) {
        return '$city göğünde gündüz düne göre '
            '${growth.abs().round()} dakika ${growth > 0 ? 'uzadı' : 'kısaldı'}.';
      }
      return _until(city, toSet, 'batmasına', 'batacak');
    }
    const soon = Duration(minutes: 100);
    if (toRise > Duration.zero && toRise < soon) {
      return _until(city, toRise, 'doğmasına', 'doğacak');
    }
    if (toSet <= Duration.zero && -toSet < soon) {
      return _ago(city, -toSet, 'battı');
    }
    final moon = place('moon')!.altitude;
    final venus = place('venus')!;
    final jupiter = place('jupiter')!;
    // Two bright points side by side: the reader could not tell which is which.
    final close =
        venus.altitude > 0 &&
        (venus.altitude - jupiter.altitude).abs() < 25 &&
        ((venus.azimuth - jupiter.azimuth + 180) % 360 - 180).abs() < 35;
    final sights = [
      if (moon > 8) '$city göğünde Ay var, %$percent aydınlık.',
      if (venus.altitude > 10) _planet(city, 'Venüs', venus),
      if (jupiter.altitude > 10 && !close) _planet(city, 'Jüpiter', jupiter),
      if (moon < -2) 'Ay $city ufkunun altında. Sahne yıldızların.',
    ];
    return sights.isEmpty
        ? 'Ay\'ın yüzü şu an %$percent aydınlık.'
        : sights[_day % sights.length];
  }

  /// Sunrise, noon and sunset of the local day; null where the sun does not
  /// rise or set.
  void _sunDay() {
    final city = _city;
    if (city == null) return;
    final midday = DateTime.fromMillisecondsSinceEpoch(
      _day * Duration.millisecondsPerDay,
      isUtc: true,
    ).add(const Duration(hours: 12) - _offset);
    final today = _sunTimes(midday, city);
    final before = _sunTimes(midday.subtract(const Duration(days: 1)), city);
    if (today == null || before == null) return;
    sunrise = today.$1;
    _noon = today.$2;
    sunset = today.$3;
    _yesterday = before.$3.difference(before.$1);
  }
}

const _rad = pi / 180;

/// Where the sun, the moon or a planet stands over [city].
Place bodyPlace(String body, DateTime utc, City city) {
  final (hourAngle, declination) = _equatorial(
    eph.Body.values.byName(body),
    utc,
    city,
  );
  return _over(city, hourAngle, declination);
}

/// The same for a star, from its right ascension and declination in degrees.
Place starPlace(double ascension, double declination, DateTime utc, City city) {
  final turn = eph.gastHours(eph.julianDayUt(utc)) * 15 + city.longitude;
  return _over(city, (turn - ascension) * _rad, declination * _rad);
}

Place _over(City city, double hourAngle, double declination) {
  final lat = city.latitude * _rad;
  final altitude = asin(
    sin(lat) * sin(declination) + cos(lat) * cos(declination) * cos(hourAngle),
  );
  final azimuth = atan2(
    -sin(hourAngle),
    tan(declination) * cos(lat) - sin(lat) * cos(hourAngle),
  );
  return (
    altitude: altitude / _rad,
    azimuth: azimuth / _rad % 360,
    hourAngle: hourAngle / _rad,
  );
}

/// Hour angle and declination, in radians.
(double, double) _equatorial(eph.Body body, DateTime utc, City city) {
  final jd = eph.julianDayUt(utc);
  final at = eph.position(body, jd);
  final tilt = eph.trueObliquity(jd) * _rad;
  final (lon, lat) = (at.longitude * _rad, at.latitude * _rad);
  final ascension = atan2(
    sin(lon) * cos(tilt) - tan(lat) * sin(tilt),
    cos(lon),
  );
  final declination = asin(
    sin(lat) * cos(tilt) + cos(lat) * sin(tilt) * sin(lon),
  );
  final angle = (eph.gastHours(jd) * 15 + city.longitude) * _rad - ascension;
  return (atan2(sin(angle), cos(angle)), declination);
}

(DateTime, DateTime, DateTime)? _sunTimes(DateTime midday, City city) {
  DateTime shift(DateTime at, double radians) =>
      at.add(Duration(seconds: (radians / _rad * 240).round()));
  var noon = midday;
  for (var i = 0; i < 2; i++) {
    noon = shift(noon, -_equatorial(eph.Body.sun, noon, city).$1);
  }
  final lat = city.latitude * _rad;
  DateTime? crossing(int side) {
    var at = noon;
    for (var i = 0; i < 3; i++) {
      final (hourAngle, declination) = _equatorial(eph.Body.sun, at, city);
      // The upper edge of the sun, lifted by the air: 0.833 degrees.
      final reach =
          (sin(-0.833 * _rad) - sin(lat) * sin(declination)) /
          (cos(lat) * cos(declination));
      if (reach.abs() > 1) return null;
      at = shift(at, side * acos(reach) - hourAngle);
    }
    return at;
  }

  final (rise, set) = (crossing(-1), crossing(1));
  return rise == null || set == null ? null : (rise, noon, set);
}

String _until(String city, Duration time, String noun, String verb) =>
    time.inMinutes < 3
    ? '$city ufkunda güneş birazdan $verb.'
    : '$city ufkunda güneşin $noun ${_lasting(time)} var.';

String _ago(String city, Duration time, String verb) =>
    '$city ufkunda güneş '
    '${time.inMinutes < 3 ? 'az' : _lasting(time)} önce $verb.';

/// To five minutes, since a horizon with hills is never exact; far off, to
/// half an hour, and then it says so.
String _lasting(Duration time) {
  final minutes = (time.inSeconds / 300).round() * 5;
  if (minutes < 60) return '$minutes dakika';
  if (minutes < 150) {
    final rest = minutes % 60;
    return '${minutes ~/ 60} saat${rest == 0 ? '' : ' $rest dakika'}';
  }
  final half = (time.inMinutes / 30).round();
  return 'yaklaşık ${half ~/ 2}${half.isOdd ? ',5' : ''} saat';
}

String _planet(String city, String name, Place at) => at.altitude > 60
    ? '$name şu an $city göğünün tepesinde.'
    : '$name şu an $city göğünün ${_direction(at.azimuth)}.';

String _direction(double azimuth) => const [
  'kuzeyinde',
  'kuzeydoğusunda',
  'doğusunda',
  'güneydoğusunda',
  'güneyinde',
  'güneybatısında',
  'batısında',
  'kuzeybatısında',
][(azimuth / 45).round() % 8];
