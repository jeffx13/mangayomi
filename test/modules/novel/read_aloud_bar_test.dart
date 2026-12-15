// Read aloud's bar and voice sheet as a phone shows them: they build without
// an overflow at every width and text size, and their buttons do what they
// say. With SHOTS=<dir> the frames are saved as PNGs.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_speech.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/read_aloud.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

import '../../support/shots.dart';

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() => BookReaderOptions();
  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

class _Speed extends TtsSpeechRateState {
  @override
  double build() => 1;
  @override
  void set(double value) => state = value;
}

class _Pitch extends TtsPitchState {
  @override
  double build() => 1;
  @override
  void set(double value) => state = value;
}

class _ReadOn extends TtsReadOnState {
  @override
  bool build() => true;
  @override
  void set(bool value) => state = value;
}

class _Language extends TtsLanguageState {
  @override
  String? build() => null;
}

Widget _scope(Widget child) => ProviderScope(
  overrides: [
    bookReaderOptionsProvider.overrideWith(_Options.new),
    ttsSpeechRateStateProvider.overrideWith(_Speed.new),
    ttsPitchStateProvider.overrideWith(_Pitch.new),
    ttsReadOnStateProvider.overrideWith(_ReadOn.new),
    ttsLanguageStateProvider.overrideWith(_Language.new),
  ],
  child: child,
);

Map<String, String> _voice(String name, String locale, [String? quality]) => {
  'name': name,
  'locale': locale,
  'quality': quality ?? 'default',
  'identifier': quality == null
      ? 'com.apple.speech.synthesis.voice.$name'
      : 'com.apple.voice.$quality.$locale.$name',
};

var _installed = _better;
final _better = [
  _voice('Samantha', 'en-US', 'compact'),
  _voice('Bells', 'en-US'),
  _voice('Daniel', 'en-GB', 'enhanced'),
  _voice('Ava', 'en-US', 'premium'),
  _voice('Tingting', 'zh-CN', 'compact'),
  _voice('Meijia', 'zh-TW', 'enhanced'),
  _voice('Sinji', 'zh-HK', 'premium'),
];
final _compact = [
  for (final v in _better)
    if (v['quality'] == 'compact') v,
];

/// A frame of a bar: the book's theme, the width, the text size, the sleep
/// timer and whether the page is turned away from the voice.
typedef _Bar = ({
  String name,
  int theme,
  double width,
  double scale,
  int sleep,
  bool away,
});

const _white = 0, _paper = 1, _quiet = 4, _night = 5;
const _bars = <_Bar>[
  (name: 'white', theme: _white, width: 393, scale: 1, sleep: 0, away: false),
  (
    name: 'paper-timer',
    theme: _paper,
    width: 393,
    scale: 1,
    sleep: 45,
    away: false,
  ),
  (
    name: 'quiet-chapter',
    theme: _quiet,
    width: 393,
    scale: 1,
    sleep: sleepAtChapterEnd,
    away: true,
  ),
  (name: 'night', theme: _night, width: 393, scale: 1, sleep: 0, away: false),
  (
    name: 'small-phone',
    theme: _white,
    width: 320,
    scale: 1,
    sleep: 60,
    away: false,
  ),
  (
    name: 'large-text',
    theme: _white,
    width: 393,
    scale: 2,
    sleep: 60,
    away: false,
  ),
  (
    name: 'large-text-away',
    theme: _paper,
    width: 320,
    scale: 2,
    sleep: 0,
    away: true,
  ),
  (
    name: 'landscape',
    theme: _night,
    width: 852,
    scale: 1,
    sleep: 5,
    away: false,
  ),
];

Widget _barFrame(_Bar b) => RepaintBoundary(
  key: ValueKey(b.name),
  child: MediaQuery(
    data: MediaQueryData(
      size: Size(b.width, 200),
      devicePixelRatio: 3,
      textScaler: TextScaler.linear(b.scale),
    ),
    child: Container(
      width: b.width,
      color: bookThemes[b.theme].bg,
      padding: const EdgeInsets.only(top: 24, bottom: 24),
      child: _scope(
        ReadAloudBar(
          colors: bookThemes[b.theme],
          away: b.away,
          onFollow: () {},
          sleep: b.sleep,
          onSleep: (_) {},
          language: 'en',
        ),
      ),
    ),
  ),
);

void main() {
  final tts = NovelTtsService.instance;
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUpAll(() async {
    if (shots != null) await loadShotFonts();
  });
  setUp(() {
    debugPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => call.method == 'getVoices' ? _installed : 1,
    );
  });
  tearDown(() => debugPlatformOverride = null);

  Future<void> reading(WidgetTester tester) async {
    unawaited(
      tts.start(
        SpeechPart([for (var i = 0; i < 40; i++) 'Text $i.'], index: 12),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the bar fits every phone and text size', (tester) async {
    tester.view.physicalSize = const Size(1300, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await reading(tester);
    const sheet = ValueKey('sheet');
    await tester.pumpWidget(
      shotApp(shotGrid(sheet, [for (final b in _bars) (b.name, _barFrame(b))])),
    );
    await tester.pump();
    if (shots case final dir?) await saveShot(tester, sheet, '$dir/bars.png');
    for (final b in _bars) {
      Finder inBar(Finder f) =>
          find.descendant(of: find.byKey(ValueKey(b.name)), matching: f);
      expect(
        inBar(
          b.away
              ? find.textContaining('Back to the spoken text')
              : find.text('Paragraph 13 of 40'),
        ),
        findsOneWidget,
        reason: b.name,
      );
      for (final button in inBar(find.byType(IconButton)).evaluate()) {
        final size = button.size!;
        expect(size.height, greaterThanOrEqualTo(48), reason: b.name);
        expect(size.width, greaterThanOrEqualTo(40), reason: b.name);
      }
    }
    unawaited(tts.stop());
    await tester.pump(const Duration(seconds: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the bar steps the speed and sets the timer', (tester) async {
    await reading(tester);
    final sleeps = <int>[];
    var follows = 0;
    await tester.pumpWidget(
      shotApp(
        Scaffold(
          body: _scope(
            ReadAloudBar(
              colors: bookThemes.first,
              away: true,
              onFollow: () => follows++,
              sleep: 0,
              onSleep: sleeps.add,
              language: 'en',
            ),
          ),
        ),
      ),
    );
    for (final next in [
      '1.25×',
      '1.5×',
      '1.75×',
      '2×',
      '2.5×',
      '3×',
      '0.75×',
    ]) {
      await tester.tap(find.textContaining('×'));
      await tester.pump();
      expect(find.text(next), findsOneWidget);
    }
    // Called back by its label, by a skip and by play, but not by a pause.
    await tester.tap(find.textContaining('Back to the spoken text'));
    await tester.tap(find.byTooltip('Next sentence'));
    await tester.pump(const Duration(seconds: 1));
    expect(follows, 2);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(follows, 2);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump(const Duration(seconds: 1));
    expect(follows, 3);
    await tester.tap(find.byTooltip('Sleep timer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 min'));
    await tester.pumpAndSettle();
    expect(sleeps, [30]);
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump(const Duration(seconds: 1));
    expect(tts.state, TtsState.stopped);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final (language, voices, name, first) in [
    ('en', _better, 'voices-en', 'Ava'),
    ('zh-Hans', _better, 'voices-zh', 'Meijia'),
    ('zh', _compact, 'voices-compact', 'Tingting'),
  ]) {
    testWidgets('the voice sheet for $name', (tester) async {
      _installed = voices;
      addTearDown(() => _installed = _better);
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
      addTearDown(tester.view.reset);
      const screen = ValueKey('screen');
      await tester.pumpWidget(
        RepaintBoundary(
          key: screen,
          child: _scope(
            shotApp(
              Scaffold(
                body: Center(
                  child: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => showVoicePicker(context, language),
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      if (shots case final dir?) {
        await saveShot(tester, screen, '$dir/$name.png');
      }
      final rows = tester
          .widgetList<ShioriSettingRow>(find.byType(ShioriSettingRow))
          .map((r) => r.title)
          .toList();
      final automatic = rows.indexOf('Automatic');
      // Only iOS's Settings can download a better voice than these.
      final hint = find.textContaining('Enhanced or Premium');
      expect(hint, voices == _compact ? findsOneWidget : findsNothing);
      expect(rows[automatic + (voices == _compact ? 2 : 1)], first);
      if (language == 'en') {
        // Every English voice, the sound effects last.
        expect(rows.skip(automatic + 1), [
          'Ava',
          'Daniel',
          'Samantha',
          'Bells',
        ]);
        await tester.scrollUntilVisible(
          find.text('Daniel'),
          80,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Daniel'));
        await tester.pumpAndSettle();
        ShioriSettingRow row(String title) =>
            tester.widget(find.widgetWithText(ShioriSettingRow, title).last);
        expect(row('Daniel').trailing, isNotNull);
        expect(row('Automatic').trailing, isNull);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
