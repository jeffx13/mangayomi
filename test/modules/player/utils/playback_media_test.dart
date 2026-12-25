import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/playback_media.dart';

void main() {
  test('a local path becomes the address mpv opens', () {
    for (final (path, windows, uri) in const [
      // A UNC host, named or an IP, stays the address's authority.
      (
        r'\\NAS\media\Anime\Show\ep 01.mkv',
        true,
        'file://nas/media/Anime/Show/ep%2001.mkv',
      ),
      (
        r'\\192.168.1.10\anime\ep01.mkv',
        true,
        'file://192.168.1.10/anime/ep01.mkv',
      ),
      (r'C:\folder.d\video', true, 'file:///C:/folder.d/video'),
      (
        '/Volumes/Anime/Show/ep 01.mkv',
        false,
        'file:///Volumes/Anime/Show/ep%2001.mkv',
      ),
      // Already an address.
      ('file://NAS/media/episode.mkv', true, 'file://nas/media/episode.mkv'),
    ]) {
      expect(localFileUri(path, windows: windows), uri, reason: path);
    }
  });

  test('local media bypasses dependency URI normalization', () {
    final media = playbackMedia(
      r'\\NAS\media\Anime\Show\ep01.mkv',
      isLocal: true,
      windows: true,
    );

    expect(media.uri, 'file://nas/media/Anime/Show/ep01.mkv');
  });

  test('remote media retains normal media_kit handling', () {
    final media = playbackMedia(
      'https://example.com/episode.m3u8',
      isLocal: false,
      windows: true,
    );

    expect(media.uri, 'https://example.com/episode.m3u8');
  });
}
