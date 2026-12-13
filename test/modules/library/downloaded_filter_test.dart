import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';

void main() {
  test('a title counts as downloaded by its chapters', () {
    expect(
      isDownloadedTitle(
        isLocal: false,
        chapterIds: [null, 7],
        downloadedIds: {7},
      ),
      isTrue,
    );
    expect(
      isDownloadedTitle(
        isLocal: false,
        chapterIds: [null, 7],
        downloadedIds: {8},
      ),
      isFalse,
    );
  });

  test('a local title counts as downloaded without download rows', () {
    expect(
      isDownloadedTitle(isLocal: true, chapterIds: [7], downloadedIds: {}),
      isTrue,
    );
  });
}
