import 'natal_chart.dart';

const dayMinutes = 24 * 60;

typedef Rise = ({int from, int to, String sign});

class RiseDay {
  RiseDay(this.birth);

  final BirthData birth;

  BirthData at(int minutes) =>
      BirthData(date: birth.date, city: birth.city, minutes: minutes);

  late final List<double> east = [
    for (var i = 0; i < dayMinutes; i++)
      houseCusps(at(i).utc, birth.city.latitude, birth.city.longitude).first,
  ];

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
