import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/audiobook/book_text_view.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/player_page.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';

void main() {
  setUpAll(initPlayerPageTests);
  setUp(() => BookVoice.instance.directory = null);

  testWidgets("the book's text follows the voice and leads it, and a place "
      'asked for is where the sound starts', (tester) async {
    useScreen(tester, const Size(393, 852));
    await tester.runAsync(loadShotFonts);
    pendingPlace = (
      chapterId: 1,
      place: placeOfTime(const Duration(minutes: 1)),
    );
    final page = await PlayerPage.open(
      tester,
      picture: false,
      videos: (episode) => [
        Video('https://v.test/${episode.id}.mp3', '1080p', ''),
      ],
      seed: () => BookVoice.instance.keepText(isar.chapters.getSync(1)!, (
        source: 'a.srt',
        sentences: [
          for (var i = 0; i < 40; i++)
            (
              start: i * 10000,
              end: i * 10000 + 9000,
              text: 'Sentence $i.',
              paragraph: 0,
            ),
        ],
      )),
    );
    expect(page.mpv.starts.single, const Duration(minutes: 1));
    page.mpv.has(soundTracks);
    page.mpv.plays(const Duration(seconds: 62));
    await page.settle();

    await tester.tap(find.text('Text'));
    await page.settle();
    expect(find.byType(BookTextArea), findsOneWidget);
    expect(find.text('Sentence 6.'), findsOneWidget);

    page.mpv.plays(const Duration(seconds: 201));
    await page.settle();
    expect(find.text('Sentence 20.'), findsOneWidget);

    await tester.drag(find.byType(BookTextArea), const Offset(0, 300));
    await page.settle();
    expect(find.text('Back to the voice'), findsOneWidget);
    page.mpv.plays(const Duration(seconds: 301));
    await page.settle();
    expect(find.text('Sentence 30.'), findsNothing);
    await tester.tap(find.text('Back to the voice'));
    await page.settle();
    expect(find.text('Sentence 30.'), findsOneWidget);

    await tester.tap(find.text('Sentence 31.'));
    await page.settle();
    expect(page.mpv.seeks.last, const Duration(seconds: 310));

    // A word held is looked up, while the voice waits.
    await tester.longPressAt(
      tester.getTopLeft(find.text('Sentence 31.')) + const Offset(20, 12),
    );
    await page.settle();
    expect(find.byType(BookLookupCard), findsOneWidget);
    expect(page.mpv.state.playing, isFalse);
    await tester.binding.handlePopRoute();
    await page.settle();
    expect(find.byType(BookLookupCard), findsNothing);
    expect(page.mpv.state.playing, isTrue);

    await tester.tap(find.byTooltip('Show the cover'));
    await page.settle();
    expect(find.byType(BookTextArea), findsNothing);
    await page.close();
  });
}
