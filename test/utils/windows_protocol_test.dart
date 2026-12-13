import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/url_protocol/windows_protocol.dart';

void main() {
  test('the registry key names the scheme', () {
    expect(protocolRegistryKey('mangayomi'), r'SOFTWARE\Classes\mangayomi');
  });

  test('the command quotes the executable and its arguments', () {
    expect(
      protocolCommand(r'C:\Program Files\Mangayomi\app.exe', ['%s']),
      r'"C:\Program Files\Mangayomi\app.exe" "%1"',
    );
  });

  test('arguments without a %s placeholder are refused', () {
    expect(
      () => WindowsProtocolHandler().getArguments(['x']),
      throwsArgumentError,
    );
    expect(WindowsProtocolHandler().getArguments(['a', '%s']), ['a', '%s']);
  });
}
