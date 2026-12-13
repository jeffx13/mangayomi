import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/repositories/download_repository.dart';

Download _d(bool done, bool started) => Download(
  succeeded: 0,
  failed: 0,
  total: 0,
  isDownload: done,
  isStartDownload: started,
);

void main() {
  test('only a finished or started download is not queued again', () {
    expect(needsDownload(null), isTrue);
    expect(
      needsDownload(_d(false, false)),
      isTrue,
      reason: 'a failed record is retried',
    );
    expect(needsDownload(_d(false, true)), isFalse);
    expect(needsDownload(_d(true, false)), isFalse);
  });
}
