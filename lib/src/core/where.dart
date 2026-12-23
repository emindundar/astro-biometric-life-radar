import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/chart/cities.dart';

typedef Spot = ({double latitude, double longitude});

/// Asks the phone once, roughly, where it is. The phone asks the user first.
/// Throws a [PlatformException]: `denied` without permission, else `unknown`.
final whereProvider = Provider<Future<Spot> Function()>(
  (_) => () async {
    final spot = await const MethodChannel(
      'astro/where',
    ).invokeListMethod<double>('once');
    return (latitude: spot![0], longitude: spot[1]);
  },
);

/// The known city closest to [spot], or null when none is near enough for its
/// sky to be the same to the eye: two degrees.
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
