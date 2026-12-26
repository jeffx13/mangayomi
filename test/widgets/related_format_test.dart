import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/modules/title/widgets/related_format.dart';

void main() {
  test('a format reads in words, however a database shouts it', () {
    for (final (format, shown) in [
      ('ONA', 'Web series'),
      ('TV', 'TV series'),
      ('OVA', 'OVA'),
      ('MOVIE', 'Film'),
      ('tv special', 'Special'),
      ('ONE_SHOT', 'One-shot'),
      ('LIGHT_NOVEL', 'Light novel'),
      ('TV_SHORT', 'TV short'),
      ('doujinshi', 'Doujinshi'),
      ('', ''),
      ('_', '_'),
    ]) {
      expect(
        formatInWords(AppLocalizationsEn(), format),
        shown,
        reason: format,
      );
    }
  });
}
