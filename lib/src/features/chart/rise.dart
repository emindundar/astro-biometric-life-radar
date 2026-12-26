import 'package:timezone/timezone.dart' as tz;

import 'natal_chart.dart';

const dayMinutes = 24 * 60;

typedef Rise = ({int from, int to, String sign});

class RiseDay {
  RiseDay(this.birth);

  final BirthData birth;

  BirthData at(int minutes) =>
      BirthData(date: birth.date, city: birth.city, minutes: minutes);

  late final List<double> east = _east();

  List<double> _east() {
    final all = List.filled(dayMinutes, 0.0);
    for (var i = dayMinutes - 1; i >= 0; i--) {
      all[i] = _happened(i) || i == dayMinutes - 1
          ? houseCusps(
              at(i).utc,
              birth.city.latitude,
              birth.city.longitude,
            ).first
          : all[i + 1];
    }
    return all;
  }

  bool _happened(int minutes) {
    final local = tz.TZDateTime.from(
      at(minutes).utc,
      tz.getLocation(birth.city.zone),
    );
    return local.hour * 60 + local.minute == minutes;
  }

  late final ({int from, int to})? skipped = _skipped();

  ({int from, int to})? _skipped() {
    final lost = [
      for (var i = 0; i < dayMinutes; i++)
        if (!_happened(i)) i,
    ];
    return lost.isEmpty ? null : (from: lost.first, to: lost.last + 1);
  }

  bool get hasRepeat =>
      at(dayMinutes - 1).utc.difference(at(0).utc).inMinutes >= dayMinutes;

  String signAt(int minutes) => signOf(east[minutes]);

  late final List<Rise> rises = _rises();

  List<Rise> _rises() {
    final all = <Rise>[];
    var from = 0;
    for (var i = 1; i <= dayMinutes; i++) {
      if (i < dayMinutes && signAt(i) == signAt(from)) continue;
      all.add((from: from, to: i, sign: signAt(from)));
      from = i;
    }
    return all;
  }

  List<Rise> within(int from, int to) => [
    for (final rise in rises)
      if (rise.from < to && rise.to > from) rise,
  ];
}

String clockAt(int minutes) =>
    '${'${minutes ~/ 60 % 24}'.padLeft(2, '0')}:'
    '${'${minutes % 60}'.padLeft(2, '0')}';
