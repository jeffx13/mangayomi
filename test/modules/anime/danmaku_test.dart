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

  group('DanmakuCursor', () {
    Danmaku at(double t) => Danmaku(t, '$t');

    (DanmakuCursor, List<String>, int Function(double, {int cap, int onScreen}))
    rig(List<double> times) {
      final cursor = DanmakuCursor()..setShown([for (final t in times) at(t)]);
      final added = <String>[];
      int run(double now, {int cap = 0, int onScreen = 0}) {
        var cleared = 0;
        cursor.advance(
          now,
          cap: cap,
          onScreen: () => onScreen,
          clear: () => cleared++,
          add: (d) => added.add(d.text),
        );
        return cleared;
      }

      return (cursor, added, run);
    }

    test('hands over each comment once as the clock passes it', () {
      final (_, added, run) = rig([1, 2, 3]);
      run(0);
      run(0.5);
      run(1.5);
      run(1.8);
      run(2.5);
      expect(added, ['1.0', '2.0']);
    });

    test('a seek back or a long gap resyncs from the new time', () {
      final (_, added, run) = rig([1, 2, 10, 11]);
      run(0);
      run(1.5);
      expect(run(0.5), 1, reason: 'backwards');
      run(1.5);
      expect(added, ['1.0', '1.0'], reason: 'the one at 1 shows again');
      expect(run(10.5), 1, reason: 'forward past 2 s');
      expect(added.length, 2, reason: 'the skipped ones are not replayed');
      run(11.2);
      expect(added.last, '11.0');
    });

    test('a comment due while the screen is full is dropped, not delayed', () {
      final (_, added, run) = rig([1, 2]);
      run(0);
      run(1.5, cap: 1, onScreen: 1);
      run(2.5, cap: 1, onScreen: 0);
      expect(added, ['2.0']);
    });

    test('unsync makes the next event a resync', () {
      final (cursor, added, run) = rig([1, 2]);
      run(0);
      cursor.unsync();
      expect(run(1.5), 1);
      expect(added, isEmpty);
    });

    test('a new list keeps the clock\'s place', () {
      final (cursor, added, run) = rig([1, 2]);
      run(0);
      run(1.5);
      cursor.setShown([at(1), at(1.2), at(1.8)]);
      run(1.9);
      expect(added, ['1.0', '1.8']);
    });
  });
}
