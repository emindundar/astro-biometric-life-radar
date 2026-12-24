import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final shakes = _listen();

ValueNotifier<int> _listen() {
  final count = ValueNotifier(0);
  const MethodChannel('astro/shake').setMethodCallHandler((call) async {
    if (call.method == 'shook') count.value++;
  });
  return count;
}
