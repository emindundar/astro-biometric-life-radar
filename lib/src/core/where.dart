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

City? nearestCity(Spot spot) {
  final (distance, city) = cities
      .map((city) => (_degrees(spot, city), city))
      .reduce((a, b) => a.$1 <= b.$1 ? a : b);
  return distance <= 2 ? city : null;
}

double _degrees(Spot spot, City city) {
  const rad = pi / 180;
  final (a, b) = (spot.latitude * rad, city.latitude * rad);
  final turn = (spot.longitude - city.longitude) * rad;
  return acos((sin(a) * sin(b) + cos(a) * cos(b) * cos(turn)).clamp(-1, 1)) /
      rad;
}
