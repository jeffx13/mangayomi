import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';

Duration _s(int seconds) => Duration(seconds: seconds);

void main() {
  (Duration, Duration) mark(
    int at, {
    required bool isStart,
    int? markedStart,
  }) => markedSpan(
    start: _s(0),
    end: _s(85),
    at: _s(at),
    length: _s(1440),
    isStart: isStart,
    markedStart: markedStart == null ? null : _s(markedStart),
  );

  test('a mark moves a start, and an end before its start puts them right', () {
    expect(mark(60, isStart: true), (_s(60), _s(145)));
    expect(mark(150, isStart: false, markedStart: 60), (_s(60), _s(150)));
    expect(mark(30, isStart: false, markedStart: 60), (_s(30), _s(60)));
  });

  test(
    'an end marked alone, before where the part begins, is still its end',
    () {
      final ending = markedSpan(
        start: _s(1350),
        end: _s(1440),
        at: _s(1300),
        length: _s(1440),
        isStart: false,
      );
      expect(ending, (_s(1210), _s(1300)));
    },
  );

  test('mobile data takes the best picture within the limit', () {
    final videos = [
      for (final name in ['Kwik 1080p', 'Vid 720p', 'Kwik 480p'])
        Video(name, name, name),
    ];
    String within(int height, [int chosen = 0]) =>
        videoWithin(videos, videos[chosen], height).quality;
    expect(within(720), 'Kwik 480p', reason: 'its own server first');
    expect(within(1080), 'Kwik 1080p');
    expect(within(0), 'Kwik 1080p');
    expect(within(360), 'Kwik 1080p', reason: 'none is within');
  });
}
