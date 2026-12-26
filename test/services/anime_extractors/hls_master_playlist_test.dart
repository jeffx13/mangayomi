import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/anime_extractors/hls_master_playlist.dart';

void main() {
  final base = Uri.parse('https://cdn.example/a/master.m3u8');
  List<(String, String)> parse(String body) => [
    for (final v in parseMasterPlaylist(body, base)) (v.url, v.quality),
  ];

  test('resolves relative and absolute variants and labels them', () {
    expect(
      parse(
        '#EXTM3U\n'
        '#EXT-X-STREAM-INF:BANDWIDTH=2800000,RESOLUTION=1280x720\n720/index.m3u8\n'
        '#EXT-X-STREAM-INF:BANDWIDTH=1400000,RESOLUTION=854x480\n'
        'https://other.example/480.m3u8\n'
        '#EXT-X-STREAM-INF:AVERAGE-BANDWIDTH=900000,BANDWIDTH=1000000\n/low.m3u8\n'
        '#EXT-X-STREAM-INF:CODECS="x"\nauto.m3u8\n',
      ),
      [
        ('https://cdn.example/a/720/index.m3u8', '720p'),
        ('https://other.example/480.m3u8', '480p'),
        ('https://cdn.example/low.m3u8', '1000kbps'),
        ('https://cdn.example/a/auto.m3u8', 'Auto'),
      ],
    );
  });

  test('CRLF playlists keep no carriage return in the URL', () {
    expect(
      parse('#EXTM3U\r\n#EXT-X-STREAM-INF:RESOLUTION=1x1080\r\nhd.m3u8\r\n'),
      [('https://cdn.example/a/hd.m3u8', '1080p')],
    );
  });

  test('a media playlist is the one variant, other bodies give none', () {
    expect(parse('#EXTM3U\n#EXT-X-TARGETDURATION:6\n#EXTINF:6,\nseg.ts\n'), [
      ('https://cdn.example/a/master.m3u8', 'Auto'),
    ]);
    expect(parse('<html><body>Forbidden</body></html>'), isEmpty);
    expect(parse(''), isEmpty);
  });
}
