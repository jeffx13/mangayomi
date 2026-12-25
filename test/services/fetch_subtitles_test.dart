import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/fetch_subtitles.dart';

void main() {
  test('episodes are read from the answer', () {
    final eps = parseImdbEpisodes(
      '{"episodes":[{"id":"tt1","title":"Pilot","season":"1","episodeNumber":1}]}',
    );
    expect(eps?.single.id, 'tt1');
    expect(eps?.single.episode, '1');
  });

  test('an answer that is not a JSON object has no episodes', () {
    expect(parseImdbEpisodes('<html>Bad gateway</html>'), isNull);
    expect(parseImdbEpisodes('[1,2]'), isNull);
    expect(parseImdbEpisodes('{"message":"not found"}'), isNull);
  });
}
