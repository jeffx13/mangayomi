import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';

import '../../support/player_page.dart';

class _Mpv implements LinesMpv {
  @override
  Future<String> get(String property) async => property == 'track-list'
      ? jsonEncode([
          {'type': 'sub', 'id': 1, 'lang': 'eng'},
        ])
      : property == 'current-tracks/sub/id'
      ? '1'
      : '';

  @override
  Future<void> set(String property, String value) async {}

  @override
  Future<void> command(List<String> command) async {}
}

void main() {
  setUpAll(initPlayerPageTests);

  List<vid.Video> videos(Chapter episode) => [
    vid.Video('https://v.test/${episode.id}', '1080p', ''),
  ];

  testWidgets('a tapped word opens its card and the video waits, the buttons '
      'as they were', (tester) async {
    final page = await PlayerPage.open(
      tester,
      videos: videos,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..learningOptions = '{"tapSubtitle":true}',
      overrides: [linesMpvProvider.overrideWithValue((_) => _Mpv())],
    );
    page.mpv.plays(const Duration(minutes: 2));
    await page.settle();
    page.mpv.reads('harbor lights');
    await page.settle();
    // The controls hide by themselves.
    await tester.pump(const Duration(seconds: 10));
    await page.settle();
    expect(find.byTooltip('Pause'), findsNothing);

    final line = find.text('harbor lights', findRichText: true);
    final box = tester.getRect(line);

    // Locked, a tap on the word is no tap on the word.
    playerLocked.value = true;
    await page.settle();
    await tester.tapAt(Offset(box.left + box.width * 0.2, box.center.dy));
    await page.settle();
    expect(find.byType(BookLookupCard), findsNothing);
    playerLocked.value = false;
    await tester.pump(const Duration(seconds: 10));
    await page.settle();

    await tester.tapAt(Offset(box.left + box.width * 0.2, box.center.dy));
    await page.settle();
    expect(find.byType(BookLookupCard), findsOneWidget);
    expect(find.text('harbor'), findsWidgets);
    expect(page.mpv.state.playing, isFalse);
    expect(find.byTooltip('Pause'), findsNothing);

    await tester.tap(find.byTooltip('Close').last);
    await tester.pump(const Duration(seconds: 1));
    await page.settle();
    expect(find.byType(BookLookupCard), findsNothing);
    expect(page.mpv.state.playing, isTrue);
    await page.close();
  });

  testWidgets("a saved word's place opens paused there, and where one was "
      'is kept', (tester) async {
    pendingPlace = (
      chapterId: 1,
      place: placeOfTime(const Duration(minutes: 3)),
    );
    final page = await PlayerPage.open(
      tester,
      videos: videos,
      settings: Settings()..playerGestureHintSeen = true,
    );
    expect(page.mpv.starts.single, const Duration(minutes: 3));
    expect(page.mpv.state.playing, isFalse);
    page.mpv.plays(const Duration(minutes: 3, seconds: 10));
    await page.settle();
    await page.leave();
    expect(page.saved(1).lastPageRead, anyOf(isNull, ''));
    await page.close();
  });
}
