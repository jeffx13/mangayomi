import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/hls_ads.dart';

final _at = Uri.parse('https://film.example/a/index.m3u8');

String _playlist(List<String> blocks, {String head = ''}) =>
    '#EXTM3U\n#EXT-X-TARGETDURATION:10\n#EXT-X-MEDIA-SEQUENCE:0\n$head'
    '${blocks.join('#EXT-X-DISCONTINUITY\n')}#EXT-X-ENDLIST\n';

String _block(String folder, int segments, {String key = ''}) => [
  if (key.isNotEmpty) key,
  for (var i = 0; i < segments; i++) '#EXTINF:10,\n$folder$i.ts',
  '',
].join('\n');

/// A segment whose first packet holds the video timestamp [seconds].
List<int> _segment(double seconds) {
  final pts = (seconds * 90000).round();
  final packet = [
    0x47, 0x41, 0x00, 0x10, // payload starts here
    0, 0, 1, 0xE0, 0, 0, 0x80, 0x80, 5,
    0x21 | ((pts >> 29) & 0x0E),
    (pts >> 22) & 0xFF,
    ((pts >> 14) & 0xFE) | 1,
    (pts >> 7) & 0xFF,
    ((pts << 1) & 0xFE) | 1,
  ];
  packet.addAll(List.filled(188 - packet.length, 0xFF));
  return [for (var i = 0; i < 3; i++) ...packet];
}

Future<String> _clean(String playlist, {Map<String, double>? times}) =>
    withoutHlsAds(
      playlist,
      _at,
      head: times == null
          ? null
          : (uri) async => _segment(times[uri.pathSegments.last]!),
    );

void main() {
  test('a short block from another host goes, the film stays', () async {
    final out = await _clean(
      _playlist([
        _block('f', 30),
        _block('https://ads.example/x/', 2),
        _block('g', 30),
      ]),
    );
    expect(out, isNot(contains('ads.example')));
    expect(out, contains('f29.ts'));
    expect(out, contains('g29.ts'));
    expect('#EXT-X-DISCONTINUITY'.allMatches(out).length, 1);
  });

  test('a film cut into chapters stays whole', () async {
    final chapters = _playlist([
      _block('one/', 30),
      _block('two/', 30),
      _block('three/', 4),
    ]);
    expect(await _clean(chapters), chapters);
    // A short last chapter in the same place restarts its clock.
    final short = _playlist([_block('a', 30), _block('b', 3), _block('c', 30)]);
    expect(
      await _clean(short, times: {'a0.ts': 0, 'b0.ts': 0, 'c0.ts': 0}),
      short,
    );
  });

  test('timestamps tell a block spliced into the film', () async {
    final playlist = _playlist([
      _block('a', 30),
      _block('b', 2),
      _block('c', 30),
    ]);
    final out = await _clean(
      playlist,
      times: {'a0.ts': 10, 'b0.ts': 0, 'c0.ts': 310},
    );
    expect(out, isNot(contains('b0.ts')));
    // The same files on the film's own clock are the film.
    final own = {'a0.ts': 10.0, 'b0.ts': 310.0, 'c0.ts': 330.0};
    expect(await _clean(playlist, times: own), playlist);
  });

  test('what takes too much of the playlist is not left out', () async {
    final playlist = _playlist([
      _block('a', 8),
      _block('https://ads.example/x/', 5),
    ]);
    expect(await _clean(playlist), playlist);
  });

  test('an encrypted film keeps what opens its segments', () async {
    const key = '#EXT-X-KEY:METHOD=AES-128,URI="k"';
    final out = await _clean(
      _playlist([
        _block('a', 30, key: key),
        _block('z', 2, key: '#EXT-X-KEY:METHOD=NONE'),
        _block('c', 30, key: key),
      ]),
    );
    expect(out, isNot(contains('z0.ts')));
    // c0 was the 33rd of the playlist, and is opened by that number.
    expect(out, contains('IV=0x${'20'.padLeft(32, '0')}\n#EXTINF:10,\nc0.ts'));
  });

  test('a live playlist is left alone', () async {
    final live = _playlist([_block('a', 30), _block('https://ads.example/', 2)])
        .replaceFirst('#EXT-X-ENDLIST\n', '');
    expect(await _clean(live), live);
  });
}
