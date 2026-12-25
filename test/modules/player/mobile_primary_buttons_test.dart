import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/widgets/mobile_primary_button_bar.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('the episode buttons that lead nowhere are off, and nothing '
      'moves', (tester) async {
    final semantics = tester.ensureSemantics();
    const names = [
      'Previous episode',
      'Back 15 s',
      'Play',
      'Forward 15 s',
      'Next episode',
    ];
    final player = _Player();
    final turns = SkipTurns();
    addTearDown(turns.dispose);
    // Their tooltips are left out of the semantics, which byTooltip reads.
    Finder button(String name) =>
        find.byWidgetPredicate((w) => w is Tooltip && w.message == name);
    Future<List<Offset>> show({
      required bool previous,
      required bool next,
      bool buffering = false,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: Directionality(
              textDirection: direction,
              child: MobilePrimaryButtons(
                videoStatekey: GlobalKey<VideoState>(),
                streamController: _Episodes(previous, next),
                controller: _Controller(player),
                openEpisode: (_) {},
                skip: 15,
                turns: turns,
                buffering: buffering,
              ),
            ),
          ),
        ),
      );
      return [for (final n in names) tester.getCenter(button(n))];
    }

    bool enabled(String name) => tester
        .getSemantics(find.bySemanticsLabel(name))
        .flagsCollection
        .isEnabled
        .toBoolOrNull()!;

    final first = await show(previous: false, next: true);
    expect([
      for (final at in first) at.dx,
    ], orderedEquals([for (final at in first) at.dx]..sort()));
    expect((enabled(names.first), enabled(names.last)), (false, true));
    await tester.tap(button(names.first));

    final last = await show(previous: true, next: false);
    expect(last, first);
    expect((enabled(names.first), enabled(names.last)), (true, false));

    expect(
      await show(previous: true, next: false, direction: TextDirection.rtl),
      last,
    );
    expect(await show(previous: true, next: false, buffering: true), last);
    expect(
      tester.getCenter(find.byType(PlayerBuffering)),
      last[names.indexOf('Play')],
    );

    await tester.tap(button('Forward 15 s'));
    await tester.tap(button('Back 15 s'));
    expect(player.seeks, const [Duration(seconds: 75), Duration(seconds: 45)]);
    expect((turns.forward.value, turns.back.value), (1, 1));
    // The arrow goes round and stands as before.
    double angle(String name) => tester
        .widget<RotationTransition>(
          find.descendant(
            of: button(name),
            matching: find.byType(RotationTransition),
          ),
        )
        .turns
        .value;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(angle('Forward 15 s'), inExclusiveRange(0, 1));
    expect(angle('Back 15 s'), inExclusiveRange(-1, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(angle('Forward 15 s') % 1, 0);
    semantics.dispose();
  });

  testWidgets('in a sound-only file with chapters the outer buttons go by them '
      'first, then by file', (tester) async {
    final player = _Player();
    final opened = <String?>[];
    final current = ValueNotifier<int?>(0);
    final turns = SkipTurns();
    addTearDown(turns.dispose);
    final steps = ChapterSteps(
      marks: ValueNotifier(const [('One', 0), ('Two', 90000)]),
      current: current,
      soundOnly: () => true,
      player: player,
    );
    Finder button(String name) =>
        find.byWidgetPredicate((w) => w is Tooltip && w.message == name);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: MobilePrimaryButtons(
            videoStatekey: GlobalKey<VideoState>(),
            streamController: _Episodes(false, true),
            controller: _Controller(player),
            openEpisode: (episode) => opened.add(episode.name),
            skip: 15,
            turns: turns,
            chapters: steps,
          ),
        ),
      ),
    );

    // A minute in: on to the second chapter, at 1:30.
    await tester.tap(button('Next chapter'));
    // Back to the start of this one: there is no episode before.
    await tester.tap(button('Previous chapter'));
    expect(player.seeks, const [Duration(seconds: 90), Duration.zero]);
    expect(opened, isEmpty);

    player.position = const Duration(minutes: 2);
    current.value = 1;
    await tester.pump();
    await tester.tap(button('Next file'));
    expect(opened, ['next']);
  });
}

class _Episodes extends Fake implements AnimeStreamController {
  _Episodes(this.hasPreviousEpisode, this.hasNextEpisode);

  @override
  final bool hasPreviousEpisode;
  @override
  final bool hasNextEpisode;
  @override
  Chapter getNextEpisode() => Chapter(mangaId: 1, name: 'next');
  @override
  Chapter getPrevEpisode() => Chapter(mangaId: 1, name: 'previous');
}

class _Controller extends Fake implements VideoController {
  _Controller(this.player);

  @override
  final _Player player;
}

class _Player extends Fake implements Player {
  final seeks = <Duration>[];

  Duration position = const Duration(minutes: 1);

  @override
  PlayerState get state =>
      PlayerState(position: position, duration: const Duration(minutes: 20));

  @override
  final PlayerStream stream = _Stream();

  @override
  Future<void> seek(Duration duration) async => seeks.add(duration);

  @override
  Future<void> playOrPause() async {}
}

class _Stream extends Fake implements PlayerStream {
  @override
  final Stream<bool> playing = const Stream.empty();
  @override
  final Stream<Duration> position = const Stream.empty();
}
