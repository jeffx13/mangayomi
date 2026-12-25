import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_layer.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:media_kit/media_kit.dart';

const _width = 800, _height = 450;

void main() {
  late _Player player;
  late SeriesPicks picks;
  final canvas = GlobalKey();

  Future<void> show(WidgetTester tester, List<Danmaku> comments) async {
    tester.view
      ..physicalSize = Size(_width.toDouble(), _height.toDouble())
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    player = _Player();
    picks = SeriesPicks();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getDanmakuProvider.overrideWith((ref, _) async => comments),
          danmakuOptionsStateProvider.overrideWith(_Options.new),
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: canvas,
            child: DanmakuLayer(
              player: player,
              episode: Chapter(mangaId: 1, name: 'Episode 1'),
              fit: BoxFit.contain,
              picks: picks,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Plays from [from] to [to] seconds at [rate], a frame every 50 ms.
  Future<void> play(
    WidgetTester tester,
    double from,
    double to, {
    double rate = 1,
  }) async {
    player.say(playing: true, rate: rate);
    final frames = ((to - from) / (.05 * rate)).round();
    for (var i = 0; i <= frames; i++) {
      player.say(at: from + i * .05 * rate);
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<Uint8List> look(WidgetTester tester) async {
    final bytes = await tester.runAsync(() async {
      final image =
          await (canvas.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    });
    return bytes!;
  }

  /// Where the drawn comments begin and end from the left; null for none.
  (int, int)? across(Uint8List pixels) {
    int? left, right;
    for (var i = 3; i < pixels.length; i += 4) {
      if (pixels[i] == 0) continue;
      final x = (i ~/ 4) % _width;
      left = min(left ?? x, x);
      right = max(right ?? x, x);
    }
    return left == null ? null : (left, right!);
  }

  testWidgets('a moment gone back to looks as it did the first time', (
    tester,
  ) async {
    final random = Random(7);
    await show(tester, [
      for (var t = 0.0; t < 60; t += .12)
        Danmaku(
          t,
          '${t.toStringAsFixed(2)}${'x' * random.nextInt(12)}',
          mode: switch (random.nextInt(20)) {
            0 => 5,
            1 => 4,
            _ => 1,
          },
        ),
    ]);
    await play(tester, 0, 30);
    player.say(playing: false);
    await tester.pump();
    final first = await look(tester);
    expect(across(first), isNotNull);

    await play(tester, 30, 37);
    expect(await look(tester), isNot(equals(first)), reason: 'it went on');

    player.say(at: 30, playing: false);
    await tester.pump();
    await tester.pump();
    final again = await look(tester);
    var differing = 0;
    for (var i = 0; i < first.length; i++) {
      if ((first[i] - again[i]).abs() > 8) differing++;
    }
    expect(differing / first.length, lessThan(.002));
    await tester.pumpWidget(const SizedBox());
  });

  /// How far a comment four characters long is on its way across, from 0 as
  /// it comes in to 1 as it leaves; null with none on screen.
  Future<double?> way(WidgetTester tester) async {
    await tester.pump();
    final seen = across(await look(tester));
    // A character is as wide as it is high in the test's font, here 20.
    return seen == null ? null : (_width - seen.$1) / (_width + 80);
  }

  testWidgets('where a comment is follows the video\'s time alone', (
    tester,
  ) async {
    const halfway = 15.0;
    final there = closeTo(.5, .01);
    await show(tester, const [Danmaku(10, 'four')]);

    await play(tester, 8, halfway);
    expect(await way(tester), there, reason: 'played there');

    player.say(playing: false);
    await tester.pump(const Duration(seconds: 3));
    expect(await way(tester), there, reason: 'paused');

    player.say(at: 12.5);
    expect(await way(tester), closeTo(.25, .01), reason: 'back while paused');
    player.say(at: 9);
    expect(await way(tester), isNull, reason: 'before it came');
    player.say(at: halfway);
    expect(await way(tester), there, reason: 'on again');

    player.say(at: 40);
    expect(await way(tester), isNull, reason: 'after it left');
    player.say(at: halfway, playing: true, buffering: true);
    await tester.pump(const Duration(seconds: 3));
    expect(await way(tester), there, reason: 'waiting for the video');

    player.say(buffering: false);
    await play(tester, 8, halfway, rate: 2);
    player.say(playing: false);
    expect(await way(tester), there, reason: 'twice as fast');

    picks.commentDelaySecs = 2.5;
    expect(await way(tester), closeTo(.25, .01), reason: 'shown later');
    picks.commentDelaySecs = 0;
    expect(await way(tester), there);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a changed setting shows at once, also while paused', (
    tester,
  ) async {
    await show(tester, const [Danmaku(10, 'four')]);
    player.say(at: 15, playing: false);
    expect(await way(tester), closeTo(.5, .01));
    final options = ProviderScope.containerOf(
      tester.element(find.byType(DanmakuLayer)),
    ).read(danmakuOptionsStateProvider.notifier) as _Options;

    options.change((o) => o.speedPct = 50);
    expect(await way(tester), closeTo(.25, .01));
    options.change((o) => o.enabled = false);
    expect(await way(tester), isNull);
    options.change((o) => o.enabled = true);
    expect(await way(tester), closeTo(.25, .01));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('frames are asked for only with comments on their way', (
    tester,
  ) async {
    await show(tester, const [Danmaku(10, 'four')]);
    await play(tester, 0, 8);
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'none yet');
    await play(tester, 8, 12);
    expect(tester.binding.hasScheduledFrame, isTrue);
    player.say(playing: false);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'paused');
    await play(tester, 12, 25);
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'it left');
    await tester.pumpWidget(const SizedBox());
  });
}

class _Options extends DanmakuOptionsState {
  @override
  DanmakuOptions build() => DanmakuOptions()..opacityPct = 100;

  void change(void Function(DanmakuOptions options) set) {
    final next = DanmakuOptions.fromJson(state.toJson());
    set(next);
    state = next;
  }
}

/// A player that is where the test [say]s.
class _Player extends Fake implements Player {
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _buffering = StreamController<bool>.broadcast(sync: true);
  final _rate = StreamController<double>.broadcast(sync: true);

  void say({double? at, bool? playing, bool? buffering, double? rate}) {
    final position = at == null
        ? null
        : Duration(microseconds: (at * 1e6).round());
    state = state.copyWith(
      position: position,
      playing: playing,
      buffering: buffering,
      rate: rate,
    );
    if (playing != null) _playing.add(playing);
    if (buffering != null) _buffering.add(buffering);
    if (rate != null) _rate.add(rate);
    if (position != null) _position.add(position);
  }

  @override
  PlayerState state = const PlayerState(
    playing: true,
    width: 1920,
    height: 1080,
  );

  @override
  late final PlayerStream stream = _Stream(
    position: _position.stream,
    playing: _playing.stream,
    buffering: _buffering.stream,
    rate: _rate.stream,
  );
}

class _Stream extends Fake implements PlayerStream {
  _Stream({
    required this.position,
    required this.playing,
    required this.buffering,
    required this.rate,
  });

  @override
  final Stream<Duration> position;
  @override
  final Stream<bool> playing;
  @override
  final Stream<bool> buffering;
  @override
  final Stream<double> rate;
  @override
  final Stream<int?> width = const Stream.empty();
  @override
  final Stream<int?> height = const Stream.empty();
}
