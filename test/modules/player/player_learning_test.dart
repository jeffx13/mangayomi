import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';

import '../../support/player_page.dart';

/// mpv with one text track, its file at [file] where it has one.
class _Mpv implements LinesMpv {
  _Mpv([this.file]);
  final String? file;
  final commands = <List<String>>[];

  @override
  Future<String> get(String property) async => switch (property) {
    'track-list' => jsonEncode([
      {
        'type': 'sub',
        'id': 1,
        'lang': 'eng',
        'external': file != null,
        'external-filename': ?file,
      },
    ]),
    'current-tracks/sub/id' => '1',
    _ => '',
  };

  @override
  Future<void> set(String property, String value) async {}

  @override
  Future<void> command(List<String> command) async => commands.add(command);
}

void main() {
  setUpAll(initPlayerPageTests);

  List<vid.Video> videos(Chapter episode) => [
    vid.Video('https://v.test/${episode.id}', '1080p', ''),
  ];

  Future<PlayerPage> open(
    WidgetTester tester,
    _Mpv mpv,
    String learning, {
    List<Override> more = const [],
  }) async {
    final page = await PlayerPage.open(
      tester,
      videos: videos,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..learningOptions = learning,
      overrides: [
        linesMpvProvider.overrideWithValue((_) => mpv),
        deviceReadsPicturesProvider.overrideWith((_) => true),
        ...more,
      ],
    );
    page.mpv.plays(const Duration(minutes: 2));
    await page.settle();
    return page;
  }

  testWidgets('the line buttons step by the first subtitle, and are not there '
      'without the switch', (tester) async {
    final mpv = _Mpv();
    final page = await open(tester, mpv, '{"lineButtons":true}');
    for (final button in ['Line back', 'Again', 'Next line']) {
      await tester.tap(find.byTooltip(button).first);
      await page.settle();
    }
    expect(mpv.commands, [
      ['sub-seek', '-1'],
      ['sub-seek', '0'],
      ['sub-seek', '1'],
    ]);
    await page.close();
  });

  testWidgets('a hidden line shows while held', (tester) async {
    final page = await open(tester, _Mpv(), '{"hiddenLine":true}');
    page.mpv.reads('harbor lights');
    await page.settle();
    final line = find.text('harbor lights', findRichText: true);
    final plate = find.text('Hold to see the line');
    expect(line, findsNothing);

    final finger = await tester.startGesture(tester.getCenter(plate));
    await tester.pump(const Duration(milliseconds: 300));
    expect(line, findsOneWidget);
    expect(page.mpv.state.playing, isTrue);
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(line, findsNothing);
    await page.close();
  });

  testWidgets('with words to tap, holding a hidden line makes the video wait '
      'until it is played again', (tester) async {
    final page = await open(
      tester,
      _Mpv(),
      '{"hiddenLine":true,"tapSubtitle":true}',
    );
    page.mpv.reads('harbor lights');
    await page.settle();
    await tester.longPress(find.text('Hold to see the line'));
    await page.settle();
    final line = find.text('harbor lights', findRichText: true);
    expect(line, findsOneWidget);
    expect(page.mpv.state.playing, isFalse);

    final box = tester.getRect(line);
    await tester.tapAt(Offset(box.left + box.width * 0.2, box.center.dy));
    await page.settle();
    expect(find.byType(BookLookupCard), findsOneWidget);
    // It ran before the line was held.
    await tester.tap(find.byTooltip('Close').last);
    await tester.pump(const Duration(seconds: 1));
    await page.settle();
    expect(page.mpv.state.playing, isTrue);
    expect(line, findsNothing);
    await page.close();
  });

  testWidgets('all lines: a tap goes there, and in Timing moves the subtitles '
      'to now', (tester) async {
    final directory = Directory.systemTemp.createTempSync('lines');
    final file = File('${directory.path}/a.srt')
      ..writeAsStringSync(
        '1\n00:01:00,000 --> 00:01:02,000\nFirst one.\n\n'
        '2\n00:03:00,000 --> 00:03:02,000\n[music]\n\n'
        '3\n00:04:00,000 --> 00:04:02,000\nThe last one.\n',
      );
    addTearDown(() => directory.deleteSync(recursive: true));
    final page = await open(tester, _Mpv(file.path), '{"plainSubtitles":true}');
    await tester.tap(find.byTooltip('Settings').first);
    await page.settle();
    await tester.ensureVisible(find.text('Learning'));
    await tester.tap(find.text('Learning'));
    await page.settle();
    await tester.ensureVisible(find.text('All lines'));
    await tester.tap(find.text('All lines'));
    await page.settle();
    expect(find.text('[music]'), findsNothing);
    await tester.tap(find.text('The last one.'));
    await page.settle();
    expect(page.mpv.seeks.last, const Duration(minutes: 4));

    await tester.tap(find.text('Timing'));
    await page.settle();
    page.mpv.plays(const Duration(minutes: 1, milliseconds: 1400));
    await page.settle();
    await tester.tap(find.text('First one.'));
    await page.settle();
    expect(find.text('Now 1.4 s later than the file says'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await page.settle();
    expect(find.textContaining('than the file says'), findsNothing);
    await page.close();
  });

  testWidgets('a word held in a paused picture opens its card, and holding a '
      'running video stays the speed', (tester) async {
    var reads = 0;
    final page = await open(
      tester,
      _Mpv(),
      '{"tapSubtitle":true}',
      more: [
        pictureReadProvider.overrideWithValue((
          Uint8List picture, {
          required by,
          required language,
          at,
        }) async {
          reads++;
          final point = Offset(at!.dx * 1000, at.dy * 1000);
          return (
            size: const Size(1000, 1000),
            bubbles: [
              PictureBubble([
                PictureLine(
                  'tide',
                  Rect.fromCenter(center: point, width: 80, height: 20),
                  [
                    for (var i = 0; i < 4; i++)
                      Rect.fromCenter(center: point, width: 80, height: 20),
                  ],
                  vertical: false,
                ),
              ]),
            ],
          );
        }),
      ],
    );
    // Beside the buttons of the middle, which show while it is paused.
    const middle = Offset(400, 160);
    final running = await tester.startGesture(middle);
    await tester.pump(const Duration(seconds: 1));
    expect(page.mpv.state.rate, greaterThan(1));
    await running.up();
    expect(reads, 0);

    await page.mpv.pause();
    await page.settle();
    final held = await tester.startGesture(middle);
    await tester.pump(const Duration(seconds: 1));
    await held.up();
    await page.settle();
    expect(reads, 1);
    expect(find.byType(BookLookupCard), findsOneWidget);
    expect(find.text('tide'), findsWidgets);
    await page.close();
  });
}
