import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/rhttp/src/model/response.dart';

void main() {
  test('repeated headers are joined instead of the last one winning', () {
    final headers = joinHeaders([
      ('set-cookie', 'a=1; Path=/'),
      ('content-type', 'text/html'),
      ('set-cookie', 'b=2; Path=/'),
      ('vary', 'accept'),
      ('vary', 'origin'),
    ]);
    expect(headers['set-cookie'], 'a=1; Path=/,b=2; Path=/');
    expect(headers['vary'], 'accept, origin');
    expect(headers['content-type'], 'text/html');
  });
}
