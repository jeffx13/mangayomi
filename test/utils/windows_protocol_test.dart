import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/url_protocol/windows_protocol.dart';

void main() {
  test('the registry key names the scheme', () {
    expect(protocolRegistryKey('mangayomi'), r'SOFTWARE\Classes\mangayomi');
  });

  test('the command quotes the executable and its arguments', () {
    expect(
      protocolCommand(r'C:\Program Files\Tabiyomi\app.exe', ['%s']),
      r'"C:\Program Files\Tabiyomi\app.exe" "%1"',
    );
  });

  test("a scheme is taken only when it is nobody else's", () {
    bool free(String? command, {bool there = true}) =>
        schemeIsFree(command, r'D:\Apps\tabiyomi.exe', exists: (_) => there);
    expect(free(null), isTrue);
    expect(free('"C:\\Old\\Tabiyomi.exe" "%1"'), isTrue);
    expect(free(r'"C:\Apps\mangayomi.exe" "%1"'), isFalse);
    expect(free(r'"C:\Apps\mangayomi.exe" "%1"', there: false), isTrue);
    expect(free(r'C:\Program Files\other.exe %1', there: false), isFalse);
  });

  test('arguments without a %s placeholder are refused', () {
    expect(() => protocolArguments(['x']), throwsArgumentError);
    expect(protocolArguments(['a', '%s']), ['a', '%s']);
  });
}
