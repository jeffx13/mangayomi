// With SHOTS=<dir> the frames are saved as PNGs.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_speech.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/widgets/speed_panel.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:shiori/shiori.dart';

import '../../support/shots.dart';
import '../../support/read_aloud_settings.dart';
import '../../support/test_app.dart';

Widget _scope(Widget child) =>
    ProviderScope(overrides: readAloudSettings(), child: child);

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
  Sleep? sleep,
  bool away,
});

const _white = 0, _paper = 1, _quiet = 4, _night = 5;
const _bars = <_Bar>[
  (
    name: 'white',
    theme: _white,
    width: 393,
    scale: 1,
    sleep: null,
    away: false,
  ),
  (
    name: 'paper-timer',
    theme: _paper,
    width: 393,
    scale: 1,
    sleep: Sleep.after(Duration(minutes: 45)),
    away: false,
  ),
  (
    name: 'quiet-chapter',
    theme: _quiet,
    width: 393,
    scale: 1,
    sleep: Sleep.at(SleepEnd.chapter),
    away: true,
  ),
  (
    name: 'night',
    theme: _night,
    width: 393,
    scale: 1,
    sleep: null,
    away: false,
  ),
  (
    name: 'small-phone',
    theme: _white,
    width: 320,
    scale: 1,
    sleep: Sleep.after(Duration(minutes: 60)),
    away: false,
  ),
  (
    name: 'large-text',
    theme: _white,
    width: 393,
    scale: 2,
    sleep: Sleep.after(Duration(minutes: 60)),
    away: false,
  ),
  (
    name: 'large-text-away',
    theme: _paper,
    width: 320,
    scale: 2,
    sleep: null,
    away: true,
  ),
  (
    name: 'landscape',
    theme: _night,
    width: 852,
    scale: 1,
    sleep: Sleep.after(Duration(minutes: 5)),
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
        Consumer(
          builder: (context, ref, _) {
            ref.read(readAloudProvider.notifier).sleeper.set(b.sleep);
            return ReadAloudBar(
              colors: bookThemes[b.theme],
              away: b.away,
              onFollow: () {},
              language: 'en',
            );
          },
        ),
      ),
    ),
  ),
);

/// Azure's list of voices, for any request.
class _VoiceList extends HttpOverrides {
  _VoiceList(this.voices);
  final List<(String name, String local, String display)> voices;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(
    utf8.encode(
      jsonEncode([
        for (final (name, local, display) in voices)
          {
            'ShortName': name,
            'LocalName': local,
            'DisplayName': display,
            'Locale': name
                .split('-')
                .sublist(0, name.split('-').length - 1)
                .join('-'),
            'VoiceType': 'Neural',
          },
      ]),
    ),
  );
}

class _Client extends Fake implements HttpClient {
  _Client(this.body);
  final List<int> body;
  @override
  set connectionTimeout(Duration? value) {}
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(body);
  @override
  void close({bool force = false}) {}
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.body);
  final List<int> body;
  @override
  final headers = _Headers();
  @override
  Future<HttpClientResponse> close() async => _Response(body);
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _Response extends StreamView<List<int>> implements HttpClientResponse {
  _Response(List<int> body) : super(Stream.value(body));
  @override
  int get statusCode => 200;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
    useScreen(tester, const Size(1300, 640));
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

  testWidgets('the bar sets the speed and the timer', (tester) async {
    useScreen(tester, const Size(393, 852));
    await reading(tester);
    var follows = 0;
    await tester.pumpWidget(
      _scope(
        shotApp(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ReadAloudBar(
                colors: bookThemes.first,
                away: true,
                onFollow: () => follows++,
                language: 'en',
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String name) async {
      await tester.tap(find.byTooltip(name));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> closePanel() async {
      await tester.tapAt(const Offset(200, 20));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    final bar = tester.getRect(find.byType(BookGlass));
    await tap('Speed: 1×');
    final slider = tester.widget<Slider>(find.byType(Slider));
    // As far as a voice goes, though the player's slider goes on.
    expect((slider.min, slider.max), (0.5, 3));
    expect(tester.getRect(find.byType(SpeedPanel)).bottom, lessThan(bar.top));
    await tap('Increase');
    expect(find.byTooltip('Speed: 1.1×'), findsOneWidget);
    await closePanel();
    expect(find.byType(SpeedPanel), findsNothing);
    // Called back by its label, by a skip and by play, but not by a pause.
    await tester.tap(find.textContaining('Back to the spoken text'));
    await tester.tap(find.byTooltip('Next sentence'));
    await tester.pump(const Duration(seconds: 1));
    expect(follows, 2);
    // Ten seconds are more than all that went before: back at the start.
    await tester.tap(find.byTooltip('Back 10 s'));
    await tester.pump(const Duration(seconds: 1));
    expect((follows, tts.currentIndex), (3, 0));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(follows, 3);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump(const Duration(seconds: 1));
    expect(follows, 4);
    // The moon starts the time it had last, and the panel changes it.
    final voice = ProviderScope.containerOf(
      tester.element(find.byType(ReadAloudBar)),
    ).read(readAloudProvider.notifier);
    await tap('Sleep timer');
    expect(voice.sleeper.value?.minutes, 30);
    expect(find.text('Set for'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(seconds: 1));
    expect(voice.sleeper.value, isNull);
    await closePanel();
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump(const Duration(seconds: 1));
    expect(tts.state, TtsState.stopped);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  const screen = ValueKey('screen');

  /// Opens the voice sheet for [language] on an iPhone.
  Future<void> open(WidgetTester tester, String language) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
    addTearDown(tester.view.reset);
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
  }

  /// The titles of the sheet's voices and what is among them.
  Iterable<String> rows(WidgetTester tester) => tester
      .widgetList<ShioriSettingRow>(find.byType(ShioriSettingRow))
      .map((r) => r.title)
      .skipWhile((t) => t != 'Automatic');

  Future<void> choose(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(
      find.text(title),
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  bool chosen(WidgetTester tester, String title) => find
      .descendant(
        of: find.widgetWithText(ShioriSettingRow, title).last,
        matching: find.byIcon(Symbols.check_rounded),
      )
      .evaluate()
      .isNotEmpty;

  for (final (language, voices, name, ours) in [
    (
      'en',
      _better,
      'voices-en',
      // Neither the compact Samantha nor the sound effect Bells.
      ['Ava', 'Daniel'],
    ),
    // Cantonese, which can read any Chinese text, last.
    ('zh-Hans', _better, 'voices-zh', ['Meijia', 'Sinji']),
    ('zh', _compact, 'voices-compact', <String>[]),
  ]) {
    testWidgets('the voice sheet for $name', (tester) async {
      _installed = voices;
      addTearDown(() => _installed = _better);
      await open(tester, language);
      if (shots case final dir?) {
        await saveShot(tester, screen, '$dir/$name.png');
      }
      // Only iOS's Settings can download a better voice than these.
      final hint = find.textContaining('Enhanced or Premium');
      expect(hint, voices == _compact ? findsOneWidget : findsNothing);
      expect(rows(tester), [
        'Automatic',
        ...ours,
        'Azure voices',
        if (voices == _compact) 'Get a better Apple voice',
      ]);
      if (language == 'en') {
        await choose(tester, 'Daniel');
        expect(chosen(tester, 'Daniel'), isTrue);
        expect(chosen(tester, 'Automatic'), isFalse);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('a voice downloaded in Settings shows on the way back', (
    tester,
  ) async {
    _installed = _compact;
    addTearDown(() => _installed = _better);
    await open(tester, 'en');
    expect(rows(tester), [
      'Automatic',
      'Azure voices',
      'Get a better Apple voice',
    ]);
    _installed = _better;
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(rows(tester), ['Automatic', 'Ava', 'Daniel', 'Azure voices']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("Azure's voices, with a key", (tester) async {
    final dir = Directory.systemTemp.createTempSync('voices');
    addTearDown(() => dir.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    FlutterSecureStorage.setMockInitialValues({});
    await AzureSpeechSettings.save(
      const AzureSpeechSettings(key: 'key', region: 'eastus'),
    );
    addTearDown(AzureSpeechSettings.clear);
    final before = HttpOverrides.current;
    addTearDown(() => HttpOverrides.global = before);
    HttpOverrides.global = _VoiceList([
      ('zh-CN-sichuan-YunxiNeural', '云希', 'Yunxi'),
      ('yue-CN-XiaoMinNeural', '晓敏', 'XiaoMin'),
      ('zh-CN-YunyangNeural', '云扬', 'Yunyang'),
      ('zh-CN-YunxiNeural', '云希', 'Yunxi'),
      ('zh-CN-YunjianNeural', '云健', 'Yunjian'),
      ('zh-CN-XiaochenNeural', '晓辰', 'Xiaochen'),
      ('zh-CN-XiaoxiaoNeural', '晓晓', 'Xiaoxiao'),
      ('zh-CN-Xiaochen:DragonHDLatestNeural', '晓辰 HD', 'Xiaochen HD'),
      ('en-US-AvaMultilingualNeural', 'Ava Multilingual', 'Ava Multilingual'),
    ]);
    const first = [
      'Automatic',
      '晓晓 · Xiaoxiao',
      '云希 · Yunxi',
      '晓辰 · Xiaochen',
      '云健 · Yunjian',
    ];
    const installed = ['Meijia', 'Sinji'];
    await open(tester, 'zh');
    // The count comes from a file, which is read outside the test's clock.
    for (var i = 0; i < 50 && find.text('Show more').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
    expect(rows(tester), [...first, 'Show more', ...installed, 'Azure voices']);
    if (shots case final dir?) {
      await saveShot(tester, screen, '$dir/voices-azure.png');
    }
    expect(find.text('This month: 0 of 500,000 free characters'), findsOne);
    expect(find.textContaining('晓晓 · Xiaoxiao · Azure'), findsOne);
    await choose(tester, '云希 · Yunxi');
    expect(chosen(tester, '云希 · Yunxi'), isTrue);
    expect(chosen(tester, 'Automatic'), isFalse);
    await choose(tester, 'Show more');
    // The dialects and Cantonese last, and no HD voice.
    expect(find.text('Azure · 中文 (简体) · sichuan'), findsOne);
    expect(rows(tester), [
      ...first,
      '云扬 · Yunyang',
      '云希 · Yunxi',
      '晓敏 · XiaoMin',
      ...installed,
      'Azure voices',
    ]);

    await choose(tester, 'Azure voices');
    if (shots case final dir?) {
      await saveShot(tester, screen, '$dir/azure-setup.png');
    }
    // As the portal writes it.
    await tester.enterText(
      find.widgetWithText(TextField, 'Region'),
      'West US 2',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await AzureSpeechSettings.load()).region, 'westus2');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
