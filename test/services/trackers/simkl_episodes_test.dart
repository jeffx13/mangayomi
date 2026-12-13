import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/trackers/simkl.dart';

void main() {
  test('no progress sends no episodes', () {
    expect(simklEpisodes(null), isEmpty);
    expect(simklEpisodes(0), isEmpty);
  });

  test('progress sends episodes 1 through it', () {
    expect(simklEpisodes(2), {
      'episodes': [
        {'number': 1},
        {'number': 2},
      ],
    });
  });
}
