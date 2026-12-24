import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> listen(WidgetTester tester) {
  final heard = <String>[];
  const channel = MethodChannel('astro/voice');
  final phone = tester.binding.defaultBinaryMessenger;
  phone.setMockMethodCallHandler(channel, (call) async {
    heard.add(call.arguments as String);
    return null;
  });
  addTearDown(() => phone.setMockMethodCallHandler(channel, null));
  return heard;
}
