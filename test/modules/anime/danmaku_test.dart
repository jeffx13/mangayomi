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
}
