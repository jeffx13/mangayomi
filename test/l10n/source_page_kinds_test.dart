import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the kind of page a source returned is named in the app\'s words', () {
    final zh = lookupAppLocalizations(const Locale('zh'));
    for (final (kind, word) in [
      ('image', '图片数据'),
      ('zip', 'ZIP 内的文件'),
      ('text', '文本'),
    ]) {
      expect(zh.source_pages_not_pictures('X', kind), endsWith('（$word）'));
    }
  });
}
