import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';

void main() {
  test('the total timeout reaches the native settings', () {
    final rust = const ClientSettings(
      timeout: Duration(seconds: 5),
      timeoutSettings: TimeoutSettings(connectTimeout: Duration(seconds: 2)),
    ).toRustType();
    expect(rust.timeoutSettings?.timeout, const Duration(seconds: 5));
    expect(rust.timeoutSettings?.connectTimeout, const Duration(seconds: 2));
  });

  test('a timeout already in the timeout settings wins', () {
    final rust = const ClientSettings(
      timeout: Duration(seconds: 5),
      timeoutSettings: TimeoutSettings(timeout: Duration(seconds: 9)),
    ).toRustType();
    expect(rust.timeoutSettings?.timeout, const Duration(seconds: 9));
  });
}
