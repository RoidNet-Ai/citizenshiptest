import 'dart:ui' show TextDirection;

import 'package:citizenship_test/core/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('directionOf follows the first strong-directional character', () {
    expect(directionOf('What is the supreme law of the land?'),
        TextDirection.ltr);
    expect(directionOf('One hundred (100)'), TextDirection.ltr);
    expect(directionOf(''), TextDirection.ltr);
    expect(directionOf('•  '), TextDirection.ltr);
    expect(directionOf('ما هو القانون الأعلى في البلاد؟'), TextDirection.rtl);
    expect(directionOf('•  مايو'), TextDirection.rtl);
  });
}
