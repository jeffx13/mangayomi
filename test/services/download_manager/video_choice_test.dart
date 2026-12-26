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

  test('a playlist with a token after its name is one', () {
    final signed = video('720p', 'https://cdn/a.m3u8?token=1');
    final proxied = video('720p', 'https://proxy/p.m3u8?url=x&ref=y');
    expect(chooseVideoToDownload([signed], VideoDownloadChoice.first), signed);
    expect(chooseVideoToDownload([proxied], VideoDownloadChoice.best), proxied);
    final wrapped = video('720p', 'https://proxy/?url=https://cdn/a.m3u8');
    expect(chooseVideoToDownload([wrapped], VideoDownloadChoice.best), wrapped);
  });

  test('nothing downloadable gives null', () {
    expect(chooseVideoToDownload([page], VideoDownloadChoice.best), isNull);
    expect(chooseVideoToDownload([], VideoDownloadChoice.first), isNull);
  });

  test('a download keeps to the dub or sub being watched', () {
    final videos = [
      for (final name in [
        'Kwik · 1080p Sub',
        'Kwik · 720p Dub',
        'Vid · 1080p Dub',
        'Vid · 360p HardSub',
      ])
        video(name, 'https://cdn/a.mp4'),
    ];
    List<String> like(String? picked) => [
      for (final video in videosInLanguageOf(videos, picked)) video.quality,
    ];

    expect(like('Mega 480p Dub'), ['Kwik · 720p Dub', 'Vid · 1080p Dub']);
    expect(like('Kwik · 1080p Sub'), [
      'Kwik · 1080p Sub',
      'Vid · 360p HardSub',
    ]);
    expect(like('1080p'), hasLength(4));
    expect(like(null), hasLength(4));
    expect(
      videosInLanguageOf([video('1080p Sub', '')], 'Kwik Dub'),
      hasLength(1),
    );
  });

  test('the dub or sub watched is known in other words too', () {
    List<String> like(String picked, List<String> offered) => [
      for (final video in videosInLanguageOf([
        for (final name in offered) video(name, 'https://cdn/a.mp4'),
      ], picked))
        video.quality,
    ];

    expect(like('高清 国语', ['蓝光 日语', '蓝光 中配', '蓝光 粤语']), ['蓝光 中配']);
    expect(like('原声版', ['中配版', '1080p Sub']), ['1080p Sub']);
    expect(like('English Dub', ['A Spanish Dub', 'B English', 'C Dub']), [
      'B English',
      'C Dub',
    ]);
    expect(like('Dub - Subtitles', ['A Sub', 'B Dub']), ['B Dub']);
    // Named before "sub", a language is the subtitles'.
    expect(like('720p English Sub', ['English', 'Japanese', 'Sub', 'Dub']), [
      'Sub',
    ]);
  });
}
