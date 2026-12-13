// The lookup card in the states a reader meets, laid out on phone-sized
// frames over a page. Run alone it checks that every state builds without
// an overflow or error. With SHOTS=<dir> it also saves each frame and a
// contact sheet of all of them as PNGs, in the app's fonts; LIVE=1 asks
// the real services instead of the canned answers.
//
//   flutter test test/modules/novel/book_lookup_card_test.dart
//   SHOTS=shots LIVE=1 flutter test test/modules/novel/book_lookup_card_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/novel/book_reader/book_lookup_card.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:shiori/shiori.dart';

import 'dictionary_fixtures.dart';

const phone = Size(393, 852);
const safe = EdgeInsets.only(top: 59, bottom: 34);
final shots = Platform.environment['SHOTS'];
final live = Platform.environment['LIVE'] == '1';

/// What each frame shows: [text] looked up in [sentence], which starts on
/// the page's [line]; [more] taps More.
typedef Shot = ({
  String name,
  String text,
  String sentence,
  int line,
  BookTheme theme,
  bool more,
});

const _night = 5, _white = 0, _paper = 1;
const _coaches = 'The coaches rattled along the road to the inn.';

final cases = <Shot>[
  (
    name: 'coaches',
    text: 'coaches',
    sentence: _coaches,
    line: 2,
    theme: bookThemes[_white],
    more: false,
  ),
  (
    name: 'coaches-more',
    text: 'coaches',
    sentence: _coaches,
    line: 2,
    theme: bookThemes[_white],
    more: true,
  ),
  (
    name: 'cyclers-low',
    text: 'cyclers',
    sentence: 'The cyclers raced past the inn before dawn.',
    line: 19,
    theme: bookThemes[_night],
    more: false,
  ),
  (
    name: 'took-off',
    text: 'took off',
    sentence: 'The plane took off an hour late.',
    line: 3,
    theme: bookThemes[_night],
    more: false,
  ),
  (
    name: 'perceived',
    text: 'perceived',
    sentence: 'She perceived a change in his voice.',
    line: 4,
    theme: bookThemes[_paper],
    more: false,
  ),
  (
    name: 'passage',
    text: '$_coaches And by noon they had reached the river.',
    sentence: '$_coaches And by noon they had reached the river.',
    line: 2,
    theme: bookThemes[_white],
    more: false,
  ),
  (
    name: 'unreachable',
    text: 'xyzzy',
    sentence: 'He said xyzzy and nothing happened.',
    line: 2,
    theme: bookThemes[_paper],
    more: false,
  ),
];

/// Google's translations of the sentences.
const _translations = {
  _coaches: '四轮大马车沿着通往客栈的路颠簸而行。',
  'The cyclers raced past the inn before dawn.': '骑车的人在黎明前飞驰经过客栈。',
  'The plane took off an hour late.': '飞机晚了一个小时起飞。',
  'She perceived a change in his voice.': '她注意到他的声音有了变化。',
  '$_coaches And by noon they had reached the river.':
      '四轮大马车沿着通往客栈的路颠簸而行。到中午时，他们已经到了河边。',
  'He said xyzzy and nothing happened.': '他说了 xyzzy，什么也没发生。',
};

final _youdao = {
  'coaches': coaches,
  'cyclers': cyclers,
  'took off': tookOff,
  'perceived': perceived,
};

class _Words extends VocabularyRepository {
  @override
  VocabularyWord? find(String word, String sentence) => null;
  @override
  Future<void> save(VocabularyWord word) async {}
  @override
  Future<void> delete(List<VocabularyWord> words) async {}
}

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() => BookReaderOptions()..translateTo = 'zh-Hans';
  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

/// Canned answers: Youdao's for the words (none can reach it for xyzzy),
/// Google's for the sentences.
http.Response _canned(http.Request r) {
  final q = r.url.queryParameters['q'] ?? '';
  const json = {'content-type': 'application/json; charset=utf-8'};
  if (r.url.host == 'dict.youdao.com') {
    final answer = _youdao[q];
    if (answer == null) return http.Response('', 500);
    return http.Response(jsonEncode(answer), 200, headers: json);
  }
  if (r.url.host.contains('googleapis')) {
    return http.Response(
      jsonEncode({
        'sentences': [
          {'trans': _translations[q] ?? '[$q]', 'orig': q},
        ],
        'src': 'en',
      }),
      200,
      headers: json,
    );
  }
  return http.Response('', 404);
}

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
  // Chinese, which iOS draws in PingFang, and a serif for the page.
  Future<void> family(String name, List<List<String>> choices) async {
    for (final files in choices) {
      if (!files.every((f) => File(f).existsSync())) continue;
      final loader = FontLoader(name);
      for (final f in files) {
        loader.addFont(
          Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
        );
      }
      return loader.load();
    }
  }

  await family('CJK', [
    [r'C:\Windows\Fonts\msyh.ttc', r'C:\Windows\Fonts\msyhbd.ttc'],
    [r'C:\Windows\Fonts\NotoSansSC-VF.ttf'],
    ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'],
  ]);
  // IPA, which the app's font lacks and iOS falls back for.
  await family('Symbols', [
    [r'C:\Windows\Fonts\segoeui.ttf'],
    ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'],
  ]);
  await family('Serif', [
    [r'C:\Windows\Fonts\georgia.ttf', r'C:\Windows\Fonts\georgiab.ttf'],
  ]);
}

/// [theme] with Chinese glyphs wherever its own font has none: the test
/// has no system fallback, which iOS has.
ThemeData _withChinese(ThemeData theme) {
  const cjk = ['CJK', 'Symbols'];
  TextStyle? add(TextStyle? s) => s?.copyWith(fontFamilyFallback: cjk);
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: cjk),
    primaryTextTheme: theme.primaryTextTheme.apply(fontFamilyFallback: cjk),
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: add(theme.chipTheme.labelStyle),
      secondaryLabelStyle: add(theme.chipTheme.secondaryLabelStyle),
    ),
  );
}

const _fontSize = 19.0, _lineHeight = 1.55;
const _line = _fontSize * _lineHeight;
const _textTop = 59.0 + 30;

/// Where [s]'s words are on the page.
({double top, double bottom}) _wordAt(Shot s) {
  final top = _textTop + s.line * _line;
  return (top: top, bottom: top + _line);
}

/// A page of the book with [s]'s sentence starting on its line and the
/// words marked.
Widget _page(BookTheme t, Shot s) {
  final style = TextStyle(
    color: t.fg,
    fontFamily: 'Serif',
    fontSize: _fontSize,
    height: _lineHeight,
    fontFamilyFallback: const ['CJK', 'Symbols'],
  );
  final at = s.sentence.indexOf(s.text);
  const filler =
      'Mr. Pickwick had been up since dawn, and the morning was one of '
      'those that make a man glad to be out of doors. ';
  return ColoredBox(
    color: t.bg,
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, _textTop, 24, 0),
      children: [
        if (s.line > 0)
          Text(
            filler * 12,
            style: style,
            maxLines: s.line,
            overflow: TextOverflow.clip,
          ),
        Text.rich(
          TextSpan(
            style: style,
            children: [
              TextSpan(text: s.sentence.substring(0, at)),
              TextSpan(
                text: s.text,
                style: style.copyWith(
                  backgroundColor: t.link.withValues(alpha: 0.25),
                ),
              ),
              TextSpan(
                text:
                    '${s.sentence.substring(at + s.text.length)} '
                    '${filler * 8}',
              ),
            ],
          ),
          overflow: TextOverflow.clip,
        ),
      ],
    ),
  );
}

Widget _frame(Shot s, Key key) {
  final word = _wordAt(s);
  final lookup = BookLookup.fromPage(
    {
      'text': s.text,
      'lang': 'en',
      'context': s.sentence,
      'lower': (word.top + word.bottom) / 2 > phone.height / 2,
      'top': word.top,
      'bottom': word.bottom,
    },
    manga: Manga(
      source: 'local',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '',
      name: 'The Pickwick Papers',
      status: Status.completed,
      description: '',
      sourceId: null,
    ),
    row: Chapter(mangaId: 1, name: 'Chapter 1'),
  );
  return RepaintBoundary(
    key: key,
    child: SizedBox.fromSize(
      size: phone,
      child: ClipRect(
        child: MediaQuery(
          data: const MediaQueryData(
            size: phone,
            padding: safe,
            viewPadding: safe,
            devicePixelRatio: 3,
          ),
          child: Stack(
            children: [
              Positioned.fill(child: _page(s.theme, s)),
              BookLookupCard(lookup: lookup, colors: s.theme, onClose: () {}),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Fetches what the cards will ask for, outside the fake clock, so the
/// cards find it cached.
Future<void> _warm(List<Shot> shots) async {
  void ignore(Object _) {}
  await Future.wait([
    for (final s in shots) ...[
      lookUpEntry(
        lookupTerm(s.text),
        'en',
        'zh-Hans',
      ).then((_) {}, onError: ignore),
      translateText(s.sentence, 'en', 'zh-Hans').then((_) {}, onError: ignore),
    ],
  ]);
}

Future<void> _save(WidgetTester tester, Key key, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    vocabularyRepository = _Words();
    if (!live) {
      // Read first inside the zone, so the shared client is the fake.
      http.runWithClient(
        () => lookupClient,
        () => MockClient((r) async {
          return _canned(r);
        }),
      );
    }
    if (shots != null) await _loadFonts();
  });

  testWidgets('every state of the card builds on a phone', (tester) async {
    const columns = 3;
    final rows = (cases.length / columns).ceil();
    const gap = 24.0, label = 28.0;
    tester.view.physicalSize = Size(
      columns * (phone.width + gap) + gap,
      rows * (phone.height + label + gap) + gap,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (live) {
      HttpOverrides.global = null;
      await tester.runAsync(() => _warm(cases));
    }
    final keys = [for (final s in cases) ValueKey(s.name)];
    const sheet = ValueKey('sheet');
    final theme = buildShioriTheme(
      brightness: Brightness.light,
      colors: FlexColor.schemesList[2].light,
      tintSurfaces: false,
      blendLevel: 10,
      density: ShioriDensity.phone,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bookReaderOptionsProvider.overrideWith(_Options.new)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _withChinese(theme),
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: sheet,
            child: Material(
              color: const Color(0xFF8E8E93),
              child: Padding(
                padding: const EdgeInsets.all(gap / 2),
                child: Wrap(
                  children: [
                    for (final (i, s) in cases.indexed)
                      Padding(
                        padding: const EdgeInsets.all(gap / 2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: label,
                              child: Text(
                                s.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            _frame(s, keys[i]),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Let the cards slide in and their answers arrive.
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BookLookupCard), findsNWidgets(cases.length));
    Finder inFrame(String name, Finder f) =>
        find.descendant(of: find.byKey(ValueKey(name)), matching: f);
    for (final s in cases.where((s) => s.more)) {
      await tester.tap(inFrame(s.name, find.text('More')));
    }
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (!live) {
      Rect rect(String name, Finder f) => tester.getRect(inFrame(name, f));
      // The sense the sentence uses comes first.
      expect(
        rect('coaches', find.textContaining('n. 四轮大马车')).top,
        lessThan(rect('coaches', find.textContaining('n. 长途大巴')).top),
      );
      // Each card keeps to the half away from its words.
      final card = find.byType(BookLookupCard);
      expect(
        rect('coaches', card).bottom,
        tester.getRect(find.byKey(const ValueKey('coaches'))).bottom,
      );
      expect(
        rect('cyclers-low', card).top,
        tester.getRect(find.byKey(const ValueKey('cyclers-low'))).top,
      );
      // At most 40% of the screen until More, which stays in reach.
      final coaches = find
          .descendant(
            of: inFrame('coaches', card),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(
        tester.getRect(coaches).height,
        lessThanOrEqualTo(phone.height * 0.4),
      );
      expect(inFrame('coaches-more', find.text('Less')), findsOneWidget);
      expect(inFrame('passage', find.textContaining('河边')), findsOneWidget);
      expect(
        inFrame('unreachable', find.textContaining("couldn't be reached")),
        findsOneWidget,
      );
    }
    if (shots case final dir?) {
      for (final (i, s) in cases.indexed) {
        await _save(tester, keys[i], '$dir/${s.name}.png');
      }
      await _save(tester, sheet, '$dir/sheet.png');
    }
    // Live answers leave keep-alive connections, whose timers outlive the
    // test.
    if (live) lookupClient.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
