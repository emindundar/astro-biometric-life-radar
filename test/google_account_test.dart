import 'package:astro/src/core/google_account.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a start that failed once is tried again', () async {
    var tries = 0;
    final account = GoogleAccount(() async {
      tries++;
      throw PlatformException(code: 'no');
    });
    await account.leave();
    await account.leave();
    expect(tries, 2);
  });
}
