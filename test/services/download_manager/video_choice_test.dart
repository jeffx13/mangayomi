import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';

void main() {
  test('reads the height a quality label names', () {
    expect(qualityHeight('1080p'), 1080);
    expect(qualityHeight('Server A - 720P'), 720);
    expect(qualityHeight('1920x1080'), 1080);
    expect(qualityHeight('4K'), 2160);
    expect(qualityHeight('蓝光'), 1080);
    expect(qualityHeight('超清')! > qualityHeight('高清')!, isTrue);
    expect(qualityHeight('高清')! > qualityHeight('标清')!, isTrue);
    expect(qualityHeight('标清')! > qualityHeight('流畅')!, isTrue);
    expect(qualityHeight('Server 1'), isNull);
    expect(qualityHeight('Auto'), isNull);
  });

  Video video(String quality, String url) => Video(url, quality, url);

  final low = video('360p', 'https://cdn/low.m3u8');
  final mid = video('Server A - 720P', 'https://cdn/mid.mp4?token=1');
  final high = video('1080p', 'https://cdn/high.m3u8');
  final unnamed = video('Mirror', 'https://cdn/mirror.mp4');
  final page = video('1080p', 'https://site/embed');
  final all = [unnamed, low, page, high, mid];

  test('the default keeps the source order, a direct file first', () {
    expect(chooseVideoToDownload(all, VideoDownloadChoice.first), unnamed);
    expect(chooseVideoToDownload([low, high], VideoDownloadChoice.first), low);
  });

  test('best and smallest go by height, unnamed labels last', () {
    expect(chooseVideoToDownload(all, VideoDownloadChoice.best), high);
    expect(chooseVideoToDownload(all, VideoDownloadChoice.smallest), low);
    expect(
      chooseVideoToDownload([unnamed, mid], VideoDownloadChoice.smallest),
      mid,
    );
    expect(
      chooseVideoToDownload([
        video('A', 'a.m3u8'),
        unnamed,
      ], VideoDownloadChoice.best),
      unnamed,
    );
  });

  test('at equal height a direct file beats a playlist', () {
    final hls = video('720p', 'https://cdn/a.m3u8');
    final file = video('720p', 'https://cdn/a.mp4');
    expect(chooseVideoToDownload([hls, file], VideoDownloadChoice.best), file);
    expect(
      chooseVideoToDownload([file, hls], VideoDownloadChoice.smallest),
      file,
    );
  });

  test('nothing downloadable gives null', () {
    expect(chooseVideoToDownload([page], VideoDownloadChoice.best), isNull);
    expect(chooseVideoToDownload([], VideoDownloadChoice.first), isNull);
  });
}
