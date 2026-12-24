import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/app_state.dart';
import '../chart/cities.dart';
import '../sky/sky_now.dart';
import 'weather_texts.dart';

enum Sky { clear, cloudy, fog, rain, snow, storm, hot, cold }

const _letters = {
  'c': Sky.clear,
  'o': Sky.cloudy,
  'f': Sky.fog,
  'r': Sky.rain,
  's': Sky.snow,
  't': Sky.storm,
};

const _fallLetters = {Sky.rain: 'r', Sky.snow: 's', Sky.storm: 't'};

class Forecast {
  const Forecast(this.city, this.from, this.kinds, this.degrees);

  static Forecast? of(Map<String, dynamic> file, City city) {
    final hours = (file['cities'] as Map<String, dynamic>)[city.name] as List?;
    if (hours == null) return null;
    return Forecast(city.name, DateTime.parse(file['from'] as String), [
      for (final kind in (hours[0] as String).split('')) _letters[kind],
    ], List<int>.from(hours[1] as List));
  }

  static const _bedtime = 22;

  final String city;
  final DateTime from;
  final List<Sky?> kinds;
  final List<int> degrees;

  int? _hourAt(DateTime time) {
    final hour = time.toUtc().difference(from).inHours;
    return time.toUtc().isBefore(from) || hour >= kinds.length ? null : hour;
  }

  Weather? at(DateTime now) {
    final first = _hourAt(now);
    if (first == null) return null;
    final left = now.hour < _bedtime ? _bedtime - now.hour : 1;
    final last = first + left > kinds.length ? kinds.length : first + left;
    final ahead = kinds.sublist(first, last).nonNulls.toList();
    if (ahead.length < last - first) return null;
    final warmest = degrees
        .sublist(first, last)
        .reduce((a, b) => a > b ? a : b);
    final sky =
        [Sky.storm, Sky.snow, Sky.rain].where(ahead.contains).firstOrNull ??
        (warmest >= 32
            ? Sky.hot
            : warmest <= 4
            ? Sky.cold
            : ahead.first == Sky.fog
            ? Sky.fog
            : ahead.where((sky) => sky == Sky.clear).length * 2 > ahead.length
            ? Sky.clear
            : Sky.cloudy);
    return Weather(city, sky, degrees[first]);
  }

  Sky? fallingAt(DateTime time) {
    final hour = _hourAt(time);
    return hour == null ? null : _falling(kinds[hour]);
  }

  String get falls =>
      '${from.millisecondsSinceEpoch ~/ 1000}:'
      '${[for (final kind in kinds) _fallLetters[_falling(kind)] ?? '-'].join()}';

  static Sky? _falling(Sky? kind) => switch (kind) {
    Sky.rain || Sky.snow || Sky.storm => kind,
    _ => null,
  };
}

class Weather {
  const Weather(this.city, this.sky, this.degrees);

  final String city;
  final Sky sky;
  final int degrees;

  static Weather? of(Map<String, dynamic> file, City city, DateTime now) =>
      Forecast.of(file, city)?.at(now);

  String get words => '$city: şu an $degrees derece. ${skyWords[sky]!}';

  String? get warning => switch (sky) {
    Sky.rain ||
    Sky.snow ||
    Sky.storm ||
    Sky.hot => '$city: ${skyWords[sky]!.replaceFirst('Bugün', 'bugün')}',
    _ => null,
  };

  String? forSign(String? sign) => switch (sky) {
    Sky.storm || Sky.fog => null,
    _ => weatherTexts[sign]?[sky],
  };
}

typedef Download = Future<String> Function();

const _url =
    'https://raw.githubusercontent.com/emindundar/'
    'astro-biometric-life-radar/hava/hava.json';

final downloadProvider = Provider<Download>(
  (_) => () async {
    final answer = await http
        .get(Uri.parse(_url))
        .timeout(const Duration(seconds: 8));
    if (answer.statusCode != 200) throw http.ClientException('no weather');
    return utf8.decode(answer.bodyBytes);
  },
);

final forecastProvider = FutureProvider<Forecast?>((ref) async {
  final birth = ref.watch(appStateProvider.select((s) => s.birth));
  if (birth == null) return null;
  final place = ref.watch(placeProvider);
  final city = cityOverhead(place, birth.city, ref.read(clockProvider)());
  if (city == null) return null;
  try {
    final file = jsonDecode(await ref.watch(_fileProvider.future));
    return Forecast.of(file as Map<String, dynamic>, city);
  } catch (_) {
    return null;
  }
}, retry: (_, _) => null);

final weatherProvider = FutureProvider<Weather?>(
  (ref) async =>
      (await ref.watch(forecastProvider.future))?.at(ref.read(clockProvider)()),
  retry: (_, _) => null,
);

final _fileProvider = FutureProvider<String>((ref) async {
  const key = 'weather';
  final prefs = ref.read(prefsProvider);
  final now = ref.read(clockProvider)();
  final saved = prefs.getString(key);
  if (saved != null && _isFresh(saved, now)) return saved;
  try {
    final file = await ref.read(downloadProvider)();
    jsonDecode(file);
    await prefs.setString(key, file);
    return file;
  } catch (_) {
    if (saved != null) return saved;
    rethrow;
  }
}, retry: (_, _) => null);

bool _isFresh(String file, DateTime now) {
  try {
    final from = DateTime.parse((jsonDecode(file) as Map)['from'] as String);
    final age = now.toUtc().difference(from);
    return !age.isNegative && age < const Duration(hours: 4);
  } catch (_) {
    return false;
  }
}

void refreshWeather(WidgetRef ref) => ref
  ..invalidate(_fileProvider)
  ..invalidate(forecastProvider)
  ..invalidate(weatherProvider);
