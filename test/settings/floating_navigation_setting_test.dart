import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';

void main() {
  test('an older settings backup without the preference keeps it disabled', () {
    final json = Settings().toJson()..remove('useFloatingNavigationBar');
    expect(Settings.fromJson(json).useFloatingNavigationBar, isFalse);
  });
}
