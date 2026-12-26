import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/episode_end.dart';

void main() {
  test('what follows an episode that ran out', () {
    EpisodeEnd of({
      bool ended = true,
      bool hasNext = true,
      bool goesOn = true,
      bool completed = true,
      bool tv = false,
    }) => episodeEnd(
      ended: ended,
      hasNext: hasNext,
      goesOn: goesOn,
      completed: completed,
      tv: tv,
    );

    expect(of(), EpisodeEnd.next);
    expect(of(ended: false), EpisodeEnd.brokeOff);
    expect(of(goesOn: false), EpisodeEnd.stays);
    expect(of(hasNext: false), EpisodeEnd.seriesOver);
    expect(of(hasNext: false, goesOn: false), EpisodeEnd.seriesOver);
    expect(of(hasNext: false, completed: false), EpisodeEnd.stays);
    expect(of(hasNext: false, tv: true), EpisodeEnd.stays);
  });
}
