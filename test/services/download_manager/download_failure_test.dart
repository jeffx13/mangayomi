import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';

void main() {
  test('the reason is the innermost failure, not the wrappers', () {
    final error = MDownloaderException(
      'Download failed',
      DownloadPoolException(
        'Error downloading 001',
        DownloadPoolException(
          'Failed to process file: /a/b/001',
          DownloadPoolException('Failed to download file: 001 (status 403)'),
        ),
      ),
    );
    expect(
      downloadFailureReason(error),
      'Failed to download file: 001 (status 403)',
    );
  });

  test('a wrapped plain error is named by its own text', () {
    final error = M3u8DownloaderException(
      'Download failed',
      const FormatException('bad playlist'),
    );
    expect(downloadFailureReason(error), contains('bad playlist'));
    expect(downloadFailureReason('No video'), 'No video');
  });
}
