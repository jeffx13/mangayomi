import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/torrent_server.dart';

void main() {
  const hash = '0123456789abcdef0123456789abcdef01234567';

  test('a 200 reply with a hex infohash is accepted', () {
    expect(parseInfohash(200, '$hash\n'), hash);
  });

  test('an error reply surfaces its message instead of becoming the hash', () {
    expect(
      () => parseInfohash(400, '{"error":"Invalid torrent file"}'),
      throwsA(predicate((e) => '$e'.contains('Invalid torrent file'))),
    );
  });

  test('a 200 reply that is not a hash is refused', () {
    expect(() => parseInfohash(200, 'nope'), throwsException);
  });

  test('a failed reply throws its first line, not its body', () {
    expect(requireOkReply(200, '#EXTM3U'), '#EXTM3U');
    expect(
      () => requireOkReply(500, 'metadata failed\nstack'),
      throwsA(predicate((e) => '$e'.contains('metadata failed'))),
    );
    expect(
      () => requireOkReply(404, '<html>Not Found</html>'),
      throwsA(predicate((e) => '$e'.contains('(404)'))),
    );
  });

  test('only the torrent server\'s own greeting counts as running', () {
    expect(
      isTorrentServerGreeting(200, 'Torrent server is running - Optimized'),
      isTrue,
    );
    expect(isTorrentServerGreeting(200, '<html>dev server</html>'), isFalse);
    expect(isTorrentServerGreeting(404, 'Torrent server is running'), isFalse);
  });
}
