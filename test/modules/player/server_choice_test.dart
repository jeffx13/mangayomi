import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';

List<Video> _videos(List<String> names) => [
  for (final name in names) Video(name, name, ''),
];

void main() {
  test("another server, in the same height and language, from here on", () {
    final videos = _videos([
      'Kwik · 1080p Sub',
      'Kwik · 720p Sub',
      'Vid · 1080p Dub',
      'Vid · 720p Sub',
      'Vid · 1080p Sub',
      'Mega 1080p Sub',
    ]);
    String? other(String current, {Set<String> stalled = const {}}) =>
        otherServer(videos, current, stalled: stalled)?.quality;

    expect(other('Kwik · 1080p Sub'), 'Vid · 1080p Sub');
    expect(other('Vid · 1080p Sub'), 'Mega 1080p Sub');
    expect(other('Mega 1080p Sub'), 'Kwik · 1080p Sub', reason: 'round again');
    expect(other('Kwik · 1080p Sub', stalled: {'vid'}), 'Mega 1080p Sub');
    expect(other('Kwik · 1080p Sub', stalled: {'vid', 'mega'}), isNull);
    expect(
      otherServer(
        videos,
        'Kwik · 720p Sub',
        failed: {'Vid · 720p Sub'},
      )?.quality,
      'Vid · 1080p Sub',
      reason: 'another height where that one failed',
    );
  });

  test('qualities of one server are no other server', () {
    for (final names in [
      ['1080p', '720p', '480p'],
      ['Kwik 1080p', 'Kwik 360p'],
      ['1080P 高清 · AVC · 2.1 Mbps', '1080P 高清 · HEVC · 1.2 Mbps'],
    ]) {
      expect(
        otherServer(_videos(names), names.first),
        isNull,
        reason: '$names',
      );
    }
  });

  test('pictures come from the smallest video of the same server', () {
    final videos = _videos([
      'Kwik 1080p',
      'Vid 360p',
      'Kwik 720p',
      'Kwik 480p',
    ]);
    expect(smallestOfServer(videos, 'Kwik 1080p')?.quality, 'Kwik 480p');
    expect(smallestOfServer(videos, 'Kwik 480p'), isNull);
    expect(smallestOfServer(videos, 'Vid 360p'), isNull);
  });
}
