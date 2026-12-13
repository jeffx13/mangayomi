import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/modules/more/settings/reader/reader_switches.dart';

void main() {
  test('no two switches share a name', () {
    final en = AppLocalizationsEn();
    final titles = ReaderSwitch.values.map((o) => o.title(en)).toList();
    expect(titles.toSet().length, titles.length);
  });
}
