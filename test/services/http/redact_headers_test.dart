import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/source_answers.dart';

void main() {
  test('credentials are redacted whatever their casing', () {
    final redacted = redactHeaders({
      'Authorization': 'Bearer abc',
      'cookie': 'session=1',
      'Set-Cookie': 'session=2',
      'simkl-api-key': 'key',
    });

    expect(redacted.values, everyElement('<redacted>'));
    expect(redacted.keys, contains('Authorization'));
  });

  test('other headers are logged as they are', () {
    final headers = {'User-Agent': 'Tabiyomi', 'Referer': 'https://a.b/'};

    expect(redactHeaders(headers), headers);
  });
}
