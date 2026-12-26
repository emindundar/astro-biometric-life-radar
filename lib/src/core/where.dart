import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/chart/cities.dart';

typedef Spot = ({double latitude, double longitude});

final whereProvider = Provider<Future<Spot> Function({bool quiet})>(
  (_) => ({bool quiet = false}) async {
    final spot = await const MethodChannel(
      'astro/where',
    ).invokeListMethod<double>(quiet ? 'quiet' : 'once');
    return (latitude: spot![0], longitude: spot[1]);
  },
);

const _districts = [
  City('İstanbul', 40.82, 29.30),
  City('İstanbul', 40.88, 29.23),
  City('İstanbul', 41.07, 28.25),
  City('İstanbul', 41.18, 29.61),
  City('Kocaeli', 40.80, 29.43),
  City('Antalya', 36.54, 32.00),
  City('Antalya', 36.79, 31.44),
  City('Muğla', 37.03, 27.43),
  City('Muğla', 36.62, 29.12),
  City('Balıkesir', 39.59, 27.02),
  City('Balıkesir', 39.32, 26.69),
  City('Balıkesir', 40.35, 27.97),
  City('Bursa', 40.08, 29.51),
  City('Edirne', 40.86, 26.63),
  City('Konya', 37.51, 34.05),
  City('Konya', 38.36, 31.41),
  City('Mersin', 36.08, 32.83),
  City('Şanlıurfa', 37.75, 39.32),
];

City? nearestCity(Spot spot, {City? known}) {
  double away(String name) => [
    ...cities,
    ..._districts,
  ].where((c) => c.name == name).map((c) => _degrees(spot, c)).reduce(min);
  final (distance, city) = cities
      .map((city) => (away(city.name), city))
      .reduce((a, b) => a.$1 <= b.$1 ? a : b);
  if (distance > 2) return null;
  const doubt = 0.1;
  return known != null && away(known.name) <= distance + doubt ? known : city;
}

double _degrees(Spot spot, City city) {
  const rad = pi / 180;
  final (a, b) = (spot.latitude * rad, city.latitude * rad);
  final turn = (spot.longitude - city.longitude) * rad;
  return acos((sin(a) * sin(b) + cos(a) * cos(b) * cos(turn)).clamp(-1, 1)) /
      rad;
}
