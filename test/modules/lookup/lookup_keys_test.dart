import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';

void main() {
  test('keys that cannot be read are empty', () async {
    // No keychain plugin answers in a test, as on a device without one.
    await LookupKeys.load();
    expect(LookupKeys.get(LookupKeys.deepl), '');
  });
}
