import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/danmaku.dart';

void main() {
  test('an extension comment reads with its defaults and round-trips', () {
    final d = Danmaku.fromJson({'time': 12, 'text': 'hi'});
    expect(
      (d.time, d.mode, d.color, d.weight, d.colorful),
      (12.0, 1, 0xFFFFFF, null, false),
    );
    expect(
      Danmaku.fromJson({'time': 1, 'text': 'x', 'weight': 0}).weight,
      isNull,
      reason: 'a weight of 0 is no rating, which Hide spam keeps',
    );
    final colourful = Danmaku.fromJson({
      'time': 1.5,
      'text': 'x',
      'mode': 5,
      'color': 0x12FF0000,
      'weight': 7,
      'colorful': true,
    });
    expect(colourful.color, 0xFF0000, reason: 'only RGB is kept');
    final again = Danmaku.fromJson(colourful.toJson());
    expect(
      (again.time, again.mode, again.color, again.weight, again.colorful),
      (1.5, 5, 0xFF0000, 7, true),
    );
  });

  test('hidden types, bad text, low weights and repeats are left out', () {
    final o = DanmakuOptions()
      ..blockTop = true
      ..minWeight = 3;
    final shown = filterDanmaku([
      const Danmaku(9, 'late'),
      const Danmaku(1, 'top', mode: 5),
      const Danmaku(2, 'positioned', mode: 7),
      const Danmaku(3, '  \n '),
      Danmaku(4, 'x' * 101),
      const Danmaku(5, 'spam', weight: 2),
      const Danmaku(6, 'unrated stays'),
      const Danmaku(7, 'a\tb\u0001c'),
      const Danmaku(8, 'same'),
      const Danmaku(10, 'same'),
      const Danmaku(13.5, 'same'),
    ], o);
    expect(shown.map((d) => d.text), [
      'unrated stays',
      'a bc',
      'same',
      'late',
      'same',
    ], reason: 'sorted by time; a repeat inside 5 s goes');
  });

  test('comments of the same second keep the order they came in', () {
    final shown = filterDanmaku([
      for (var i = 0; i < 40; i++) Danmaku(10, 'c$i'),
    ], DanmakuOptions());
    expect(shown.map((d) => d.text), [for (var i = 0; i < 40; i++) 'c$i']);
  });

  test('Colour off whitens every comment', () {
    final shown = filterDanmaku([
      const Danmaku(1, 'red', color: 0xFF0000, colorful: true),
    ], DanmakuOptions()..blockColour = true);
    expect((shown.single.color, shown.single.colorful), (0xFFFFFF, false));
  });

  test('past 10000 the lowest weights go, spread over the episode', () {
    final all = [
      for (var i = 0; i < 12000; i++)
        Danmaku(i.toDouble(), 'c$i', weight: i.isEven ? 9 : 4),
    ];
    final shown = filterDanmaku(all, DanmakuOptions()..blockRepeat = false);
    expect(shown.length, 10000);
    expect(shown.where((d) => d.weight == 9).length, 6000);
    final low = shown.where((d) => d.weight == 4).toList();
    expect(low.first.time < 100 && low.last.time > 11800, isTrue);
  });

  group('DanmakuPlacer', () {
    const width = 800.0;

    /// Each comment's width is its text's, 20 a character.
    List<PlacedDanmaku> place(
      List<Danmaku> shown, {
      int lanes = 6,
      int most = 0,
    }) => (DanmakuPlacer(
      width: width,
      lanes: lanes,
      scrollSecs: 10,
      most: most,
      widthOf: (d) => d.text.length * 20,
    )..add(shown)).placed;

    test('comments in a lane never touch, however long each is', () {
      final random = Random(3);
      final placed = place([
        for (var t = 0.0; t < 120; t += .1)
          Danmaku(
            t,
            'x' * (1 + random.nextInt(50)),
            mode: const [1, 1, 1, 1, 4, 5][random.nextInt(6)],
          ),
      ]);
      expect(placed.where((p) => p.scrolls).length, greaterThan(100));
      expect(placed.where((p) => !p.scrolls).length, greaterThan(50));
      for (var now = 0.0; now < 130; now += .05) {
        final scrolling = <int, List<(double, double)>>{};
        final standing = <(bool, int)>{};
        for (final p in placed) {
          final passed = now - p.comment.time;
          if (passed < 0 || passed >= (p.scrolls ? 10 : danmakuStandSecs)) {
            continue;
          }
          if (!p.scrolls) {
            expect(
              standing.add((p.atBottom, p.lane)),
              isTrue,
              reason: 'two stand in lane ${p.lane} at $now',
            );
            continue;
          }
          final own = p.comment.text.length * 20.0;
          final left = width - passed / 10 * (width + own);
          (scrolling[p.lane] ??= []).add((left, left + own));
        }
        for (final MapEntry(key: lane, value: spans) in scrolling.entries) {
          spans.sort((a, b) => a.$1.compareTo(b.$1));
          for (var i = 1; i < spans.length; i++) {
            expect(
              spans[i].$1,
              greaterThanOrEqualTo(spans[i - 1].$2 - 1e-6),
              reason: 'two meet in lane $lane at $now',
            );
          }
        }
      }
    });

    test('a comment takes the highest free lane, or none at all', () {
      final placed = place([
        for (var i = 0; i < 4; i++) Danmaku(1, 'scroll $i'),
        for (var i = 0; i < 4; i++) Danmaku(1, 'top $i', mode: 5),
        for (var i = 0; i < 4; i++) Danmaku(1, 'bottom $i', mode: 4),
        const Danmaku(5.9, 'late', mode: 5),
        const Danmaku(6, 'after', mode: 5),
      ], lanes: 3);
      expect(
        [for (final p in placed) (p.comment.text, p.lane)],
        [
          for (var i = 0; i < 3; i++) ('scroll $i', i),
          for (var i = 0; i < 3; i++) ('top $i', i),
          ('bottom 0', 2),
          ('after', 0),
        ],
        reason: 'the two lowest lanes are for the subtitles',
      );
    });

    test('one that would pass the limit on screen is left out', () {
      final placed = place([
        const Danmaku(1, 'a'),
        const Danmaku(2, 'b', mode: 5),
        const Danmaku(3, 'c'),
        const Danmaku(7, 'd'),
        const Danmaku(8, 'e'),
        const Danmaku(11, 'f'),
      ], most: 2);
      expect(
        [for (final p in placed) p.comment.text],
        ['a', 'b', 'd', 'f'],
        reason: 'b goes at 7, a at 11',
      );
    });

    test('one at the top too wide to stand there scrolls', () {
      final placed = place([
        Danmaku(1, 'x' * 40, mode: 5),
        Danmaku(1, 'x' * 41, mode: 5),
      ]);
      expect([for (final p in placed) p.scrolls], [false, true]);
    });
  });

  group('VideoClock', () {
    test('keeps in step with the player without a jump to be seen', () {
      final clock = VideoClock()..hear(60);
      clock.step(0);
      var video = 60.0, worst = 0.0;
      for (var frame = 1; frame <= 1200; frame++) {
        final before = clock.now;
        video += 1 / 60;
        // A picture every 24th of a second, told of a moment later.
        if (frame % 5 < 2) clock.hear(video - .03);
        // The screen's frames run a little fast.
        clock.step(1 / 59.5);
        worst = max(worst, (clock.now - before - 1 / 60).abs());
      }
      expect(clock.now, closeTo(video, .06));
      expect(worst, lessThan(.004));
    });

    test('goes where a seek went, playing or not', () {
      final clock = VideoClock()..hear(60);
      clock.step(1 / 60);
      expect(clock.now, 60);
      clock
        ..hear(50)
        ..step(1 / 60);
      expect(clock.now, 50);
      clock
        ..hear(50.5)
        ..step(0);
      expect(clock.now, 50.5);
    });

    test('a pause leaves the comments where they are', () {
      final clock = VideoClock()..hear(60);
      clock
        ..step(0)
        ..hear(60.04)
        ..step(0);
      expect(clock.now, 60);
    });
  });
}
