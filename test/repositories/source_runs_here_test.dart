import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

void main() {
  tearDown(() => debugPlatformOverride = null);

  test('a Mihon source does not run on iOS, any other does', () {
    final mihon = Source(itemType: ItemType.manga)
      ..sourceCodeLanguage = SourceCodeLanguage.mihon;
    final js = Source(itemType: ItemType.manga)
      ..sourceCodeLanguage = SourceCodeLanguage.javascript;

    debugPlatformOverride = TargetPlatform.iOS;
    expect(sourceRunsHere(mihon), isFalse);
    expect(sourceRunsHere(js), isTrue);

    debugPlatformOverride = TargetPlatform.windows;
    expect(sourceRunsHere(mihon), isTrue);
  });
}
