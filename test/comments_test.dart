import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the code that ships carries no comments', () {
    final comment = RegExp(
      r'^\s*(//(?! ignore)|/\*|<!--)|[;,{}()\[\]] +//(?! ignore)',
      multiLine: true,
    );
    for (final folder in [
      'lib',
      'test',
      'ios/Runner',
      'ios/PiloWidget',
      'android/app/src',
    ]) {
      for (final file in Directory(folder).listSync(recursive: true)) {
        if (file is! File ||
            file.path.contains('Generated') ||
            !RegExp(r'\.(dart|swift|kt|xml|storyboard)$').hasMatch(file.path)) {
          continue;
        }
        final found = comment.firstMatch(file.readAsStringSync());
        expect(found?[0], isNull, reason: file.path);
      }
    }
  });
}
