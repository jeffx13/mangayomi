import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/language_codes.dart';

void main() {
  test('two and three letter codes are accepted, anything else is listed', () {
    expect(malformedLanguageCodes('en, jpn,,fra '), isEmpty);
    expect(malformedLanguageCodes(''), isEmpty);
    expect(malformedLanguageCodes('en, j, english, a1'), [
      'j',
      'english',
      'a1',
    ]);
  });
}
