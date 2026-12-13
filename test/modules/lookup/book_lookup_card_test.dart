// The lookup card in the states a reader meets, laid out on phone-sized
// frames over a page: both sides, each kind of dictionary, a phrase, a
// lookup inside the card, failures, a passage, landscape and large text;
// then the lookup settings with each of their pickers open.
// Run alone it checks that every state builds without an overflow or
// error. With SHOTS=<dir> it also saves each frame and a contact sheet of
// all of them as PNGs, in the app's fonts; LIVE=1 asks the real services
// instead of the canned answers.
//
//   flutter test test/modules/novel/book_lookup_card_test.dart
//   SHOTS=shots LIVE=1 flutter test test/modules/novel/book_lookup_card_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bot_toast/bot_toast.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/lookup_dictionary_view.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:shiori/shiori.dart';

import 'dictionary_fixtures.dart';

const phone = Size(393, 852);
const landscape = Size(852, 393);
final shots = Platform.environment['SHOTS'];
final live = Platform.environment['LIVE'] == '1';

const _night = 5, _white = 0, _paper = 1;
const _coaches = 'The coaches rattled along the road to the inn.';
const _plane = 'The plane took off an hour late.';
const _perceived = 'She perceived a change in his voice.';
const _passage = '$_coaches And by noon they had reached the river.';

/// What a frame shows: [text] looked up in [sentence], which starts on the
/// page's [line], on the [side] the page asks for, from [dictionary] and
/// [translator]; then [action]: More, the phrase chip, or a word in a
/// definition.
class Shot {
  const Shot(
    this.name,
    this.text,
    this.sentence, {
    this.line = 2,
    this.theme = _white,
    this.side = 'dictionary',
    this.dictionary = 'youdao',
    this.translator = 'google',
    this.action = '',
    this.size = phone,
    this.scale = 1,
  });

  final String name, text, sentence;
  final int line, theme;
  final String? side;
  final String dictionary, translator, action;
  final Size size;
  final double scale;

  EdgeInsets get safe => size.width > size.height
      ? const EdgeInsets.only(left: 59, right: 59, bottom: 21)
      : const EdgeInsets.only(top: 59, bottom: 34);
}

const cases = [
  Shot('youdao', 'coaches', _coaches),
  Shot('youdao-more', 'coaches', _coaches, action: 'more'),
  Shot('translate', 'coaches', _coaches, side: 'translate'),
  Shot(
    'translate-low',
    'cyclers',
    'The cyclers raced past the inn before dawn.',
    line: 19,
    theme: _night,
    side: 'translate',
  ),
  Shot('phrase', 'took', _plane, theme: _night),
  Shot('phrase-opened', 'took', _plane, theme: _night, action: 'chip'),
  Shot('collins', 'perceived', _perceived, theme: _paper),
  Shot('bing', 'perceived', _perceived, dictionary: 'bing'),
  Shot('cambridge', 'coaches', _coaches, dictionary: 'cambridge'),
  Shot(
    'cambridge-zh',
    'perceived',
    _perceived,
    theme: _paper,
    dictionary: 'cambridge-zh',
  ),
  Shot('longman', 'coaches', _coaches, theme: _night, dictionary: 'longman'),
  Shot('vocabulary', 'perceived', _perceived, dictionary: 'vocabulary'),
  Shot(
    'vocabulary-word',
    'perceived',
    _perceived,
    dictionary: 'vocabulary',
    action: 'word',
  ),
  Shot(
    'ios-dictionary',
    'perceived',
    _perceived,
    theme: _night,
    dictionary: 'apple',
  ),
  Shot('passage', _passage, _passage, side: null),
  Shot(
    'deepl-no-key',
    'coaches',
    _coaches,
    theme: _paper,
    side: 'translate',
    translator: 'deepl',
  ),
  Shot(
    'apple-download',
    'cyclers',
    'The cyclers raced past the inn before dawn.',
    side: 'translate',
    translator: 'apple',
  ),
  Shot('unreachable', 'xyzzy', 'He said xyzzy and nothing happened.'),
  Shot('large-text', 'perceived', _perceived, theme: _paper, scale: 1.35),
  Shot('landscape', 'coaches', _coaches, line: 1, size: landscape),
];

/// Google's translations of the sentences and words.
const _translations = {
  _coaches: '四轮大马车沿着通往客栈的路颠簸而行。',
  'The cyclers raced past the inn before dawn.': '骑车的人在黎明前飞驰经过客栈。',
  _plane: '飞机晚了一个小时起飞。',
  _perceived: '她注意到他的声音有了变化。',
  _passage: '四轮大马车沿着通往客栈的路颠簸而行。到中午时，他们已经到了河边。',
  'He said xyzzy and nothing happened.': '他说了 xyzzy，什么也没发生。',
  'coaches': '教练',
  'cyclers': '骑自行车的人',
  'aware': '意识到的',
};

/// Google's dictionary for the words.
const _googleWords = {
  'coaches': [
    {
      'pos': 'noun',
      'base_form': 'coach',
      'entry': [
        {
          'word': '教练',
          'reverse_translation': ['coach', 'trainer', 'instructor'],
        },
        {
          'word': '长途汽车',
          'reverse_translation': ['coach', 'bus'],
        },
        {
          'word': '马车',
          'reverse_translation': ['carriage', 'coach', 'wagon'],
        },
        {
          'word': '车厢',
          'reverse_translation': ['carriage', 'coach', 'car'],
        },
      ],
    },
    {
      'pos': 'verb',
      'entry': [
        {
          'word': '执教',
          'reverse_translation': ['coach'],
        },
        {
          'word': '辅导',
          'reverse_translation': ['tutor', 'coach', 'counsel'],
        },
      ],
    },
  ],
};

final _youdao = {
  'coaches': coaches,
  'cyclers': cyclers,
  'took': {
    'ec': ec(['v. 拿，取；带走（take 的过去式）'], lemma: 'take', uk: 'tʊk'),
  },
  'took off': tookOff,
  'perceived': perceived,
};

/// Real pages, cut down: test/modules/novel/fixtures.
const _pages = {
  'www.vocabulary.com/dictionary/perceived': 'vocabulary-perceive.html',
  'cn.bing.com/dict/search': 'bing-perceive.html',
  'dictionary.cambridge.org/dictionary/english/coach': 'cambridge-coaches.html',
  'dictionary.cambridge.org/dictionary/english-chinese-simplified/perceive':
      'cambridge-zh-perceive.html',
  'www.ldoceonline.com/dictionary/coach': 'longman-coach.html',
};

/// Where the sites send an inflection: Cambridge to the base word's page,
/// Longman to a search.
const _redirects = {
  'dictionary.cambridge.org/dictionary/english/coaches':
      '/dictionary/english/coach?q=coaches',
  'dictionary.cambridge.org/dictionary/english-chinese-simplified/perceived':
      '/dictionary/english-chinese-simplified/perceive?q=perceived',
  'www.ldoceonline.com/dictionary/coaches':
      '/spellcheck/english/?q=coaches&entrySet=C',
};

/// The iOS dictionaries' entries, as AppDelegate.swift sends them.
const _apple = {
  'perceived': [
    {
      'name': 'English',
      'runs': [
        {'t': 'perceive', 'b': true, 's': 1.3},
        {'t': ' | pəˈsiːv |\n'},
        {'t': 'verb', 'i': true},
        {'t': '\n1 ', 'b': true},
        {'t': 'notice or become aware of something: '},
        {'t': 'she perceived a faint light ahead', 'i': true},
        {'t': '\n2 ', 'b': true},
        {'t': 'think of someone or something in a particular way: '},
        {'t': 'he was perceived as a threat', 'i': true},
      ],
    },
    {
      'name': 'Thesaurus',
      'runs': [
        {'t': 'perceive', 'b': true},
        {'t': '\nnotice, observe, discern, detect, recognize, sense'},
      ],
    },
  ],
};

class _Words extends VocabularyRepository {
  final saved = <VocabularyWord>[];

  @override
  VocabularyWord? find(String word, String sentence) => null;
  @override
  Future<void> save(VocabularyWord word) async => saved.add(word);
  @override
  Future<void> delete(List<VocabularyWord> words) async {}
}

class _Options extends BookReaderOptionsNotifier {
  _Options(this.shot);
  final Shot shot;

  @override
  BookReaderOptions build() => BookReaderOptions()
    ..translateTo = 'zh-Hans'
    ..dictionary = shot.dictionary
    ..translator = shot.translator;

  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

/// Canned answers: Youdao's for the words (none for xyzzy, as if it can't
/// be reached), Google's translations, and the dictionaries' pages.
http.Response _canned(http.Request r) {
  final u = r.url;
  const json = {'content-type': 'application/json; charset=utf-8'};
  final q = u.queryParameters['q'] ?? '';
  if (u.host == 'dict.youdao.com') {
    final answer = _youdao[q];
    if (answer == null) return http.Response('', 500);
    return http.Response(jsonEncode(answer), 200, headers: json);
  }
  if (u.host.contains('googleapis')) {
    return http.Response(
      jsonEncode({
        'sentences': [
          {'trans': _translations[q] ?? '[$q]', 'orig': q},
        ],
        'src': 'en',
        'dict': ?_googleWords[q],
      }),
      200,
      headers: json,
    );
  }
  if (_redirects['${u.host}${u.path}'] case final to?) {
    return http.Response('', 302, headers: {'location': to}, isRedirect: true);
  }
  final page = _pages['${u.host}${u.path}'];
  return http.Response.bytes(
    page == null
        ? utf8.encode('<html><body></body></html>')
        : File('test/modules/novel/fixtures/$page').readAsBytesSync(),
    200,
    headers: {'content-type': 'text/html; charset=utf-8'},
  );
}

/// Apple's side, as an iPhone with the dictionaries, Apple Intelligence and
/// no English-Chinese translation downloaded answers.
Future<Object?> _ios(MethodCall call) async => switch (call.method) {
  'canDefine' || 'hasDefinition' => true,
  'definitions' => _apple[call.arguments] ?? const <Object>[],
  'translate' => {'status': 'download', 'source': 'en'},
  'explain' =>
    (call.arguments as Map)['word'] == 'coaches' ? '这里指旧时载客的四轮马车，不是教练。' : null,
  _ => null,
};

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
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: add(theme.listTileTheme.titleTextStyle),
      subtitleTextStyle: add(theme.listTileTheme.subtitleTextStyle),
      leadingAndTrailingTextStyle: add(
        theme.listTileTheme.leadingAndTrailingTextStyle,
      ),
    ),
  );
}

const _fontSize = 19.0, _lineHeight = 1.55;
const _line = _fontSize * _lineHeight;

/// Where [s]'s words are on the page.
({double top, double bottom}) _wordAt(Shot s) {
  final top = s.safe.top + 30 + s.line * _line;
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
      padding: EdgeInsets.fromLTRB(
        24 + s.safe.left,
        s.safe.top + 30,
        24 + s.safe.right,
        0,
      ),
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
      'side': s.side,
      'lower': (word.top + word.bottom) / 2 > s.size.height / 2,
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
  final theme = bookThemes[s.theme];
  return RepaintBoundary(
    key: key,
    child: SizedBox.fromSize(
      size: s.size,
      child: ClipRect(
        child: MediaQuery(
          data: MediaQueryData(
            size: s.size,
            padding: s.safe,
            viewPadding: s.safe,
            devicePixelRatio: 3,
            textScaler: TextScaler.linear(s.scale),
          ),
          child: ProviderScope(
            overrides: [
              bookReaderOptionsProvider.overrideWith(() => _Options(s)),
            ],
            child: Stack(
              children: [
                Positioned.fill(child: _page(theme, s)),
                BookLookupCard(lookup: lookup, colors: theme, onClose: () {}),
              ],
            ),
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
        BookReaderOptions()..dictionary = s.dictionary,
      ).then((_) {}, onError: ignore),
      translateWith(
        s.translator,
        s.sentence,
        lang: 'en',
        target: 'zh-Hans',
        o: BookReaderOptions(),
        focus: lookupTerm(s.text),
      ).then((_) {}, onError: ignore),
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

/// Taps [word] where it is drawn in the first [TappableText] that has it.
Future<void> _tapWord(WidgetTester tester, Finder within, String word) async {
  final text = find
      .descendant(of: within, matching: find.byType(TappableText))
      .evaluate()
      .map((e) => e.widget as TappableText)
      .where((t) => t.text.contains(' $word '))
      .firstOrNull;
  // A live answer may not have the word; the canned one does.
  if (text == null && live) return;
  if (text == null) throw StateError('no "$word" to tap');
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.byWidget(text), matching: find.byType(RichText)),
  );
  final at = text.text.indexOf(' $word ') + 1;
  final box = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + word.length),
      )
      .first;
  await tester.tapAt(paragraph.localToGlobal(box.toRect().center));
}

Future<void> _settle(WidgetTester tester, {int times = 12}) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The app around [child], in its theme with Chinese glyphs.
Widget _app(Widget child, {ShioriDensity density = ShioriDensity.phone}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _withChinese(
        buildShioriTheme(
          brightness: Brightness.light,
          colors: FlexColor.schemesList[2].light,
          tintSurfaces: false,
          blendLevel: 10,
          density: density,
        ),
      ),
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: BotToastInit(),
      home: child,
    );

/// [frames] side by side, each under its name, on grey.
Widget _grid(Key key, List<(String, Widget)> frames) => RepaintBoundary(
  key: key,
  child: Material(
    color: const Color(0xFF8E8E93),
    child: Padding(
      padding: const EdgeInsets.all(_gap / 2),
      child: Wrap(
        children: [
          for (final (name, frame) in frames)
            Padding(
              padding: const EdgeInsets.all(_gap / 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _label,
                    child: Text(
                      name,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  frame,
                ],
              ),
            ),
        ],
      ),
    ),
  ),
);

const _gap = 24.0, _label = 28.0;

/// The lookup settings as the Aa panel shows them, with [open] tapped: a
/// picker opens over them, inside the frame.
Widget _settingsFrame(Key key, Shot s, String open) => RepaintBoundary(
  key: key,
  child: SizedBox.fromSize(
    size: phone,
    child: ClipRect(
      child: MediaQuery(
        data: MediaQueryData(
          size: phone,
          padding: s.safe,
          viewPadding: s.safe,
          devicePixelRatio: 3,
        ),
        child: ProviderScope(
          overrides: [
            bookReaderOptionsProvider.overrideWith(() => _Options(s)),
          ],
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: SafeArea(
                  child: ListView(children: const [LookupSettings()]),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

final words = _Words();

void main() {
  setUpAll(() async {
    vocabularyRepository = words;
    // No keys saved, and no offline dictionary downloaded.
    FlutterSecureStorage.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.createTempSync('lookup').path,
        );
    if (!live) {
      // Read first inside the zone, so the shared client is the fake.
      http.runWithClient(
        () => lookupClient,
        () => MockClient((r) async => _canned(r)),
      );
    }
    if (shots != null) await _loadFonts();
  });

  testWidgets('every state of the card builds on a phone', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.kodjodevf.mangayomi.lookup'),
          _ios,
        );
    const columns = 6;
    final portrait = cases.where((s) => s.size == phone).length;
    tester.view.physicalSize = Size(
      columns * (phone.width + _gap) + _gap,
      (portrait / columns).ceil() * (phone.height + _label + _gap) +
          landscape.height +
          _label +
          3 * _gap,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (live) {
      HttpOverrides.global = null;
      await tester.runAsync(() => _warm(cases));
    }
    final keys = [for (final s in cases) ValueKey(s.name)];
    const sheet = ValueKey('sheet');
    await tester.pumpWidget(
      _app(
        _grid(sheet, [
          for (final (i, s) in cases.indexed) (s.name, _frame(s, keys[i])),
        ]),
      ),
    );
    // Let the cards slide in and their answers arrive.
    await _settle(tester);
    expect(find.byType(BookLookupCard), findsNWidgets(cases.length));
    Finder inFrame(String name, Finder f) =>
        find.descendant(of: find.byKey(ValueKey(name)), matching: f);
    for (final s in cases) {
      switch (s.action) {
        case 'more':
          await tester.tap(inFrame(s.name, find.text('More')));
        case 'chip':
          await tester.tap(inFrame(s.name, find.text('take off')));
        case 'word':
          await _tapWord(tester, find.byKey(ValueKey(s.name)), 'aware');
      }
    }
    await _settle(tester, times: 6);
    // The frames first, so a failure below can be looked at.
    if (shots case final dir?) {
      for (final (i, s) in cases.indexed) {
        await _save(tester, keys[i], '$dir/${s.name}.png');
      }
      await _save(tester, sheet, '$dir/sheet.png');
    }
    if (!live) {
      Rect rect(String name, Finder f) => tester.getRect(inFrame(name, f));
      // The sense the sentence uses is checked where it is, not moved.
      expect(
        rect('youdao', find.textContaining('n. 长途大巴')).top,
        lessThan(rect('youdao', find.textContaining('n. 四轮大马车')).top),
      );
      expect(
        inFrame('youdao', find.byIcon(Symbols.check_rounded)),
        findsOneWidget,
      );
      // Each card keeps to the half away from its words.
      final card = find.byType(BookLookupCard);
      expect(
        rect('youdao', card).bottom,
        tester.getRect(find.byKey(const ValueKey('youdao'))).bottom,
      );
      expect(
        rect('translate-low', card).top,
        tester.getRect(find.byKey(const ValueKey('translate-low'))).top,
      );
      // At most 40% of the screen until More, which stays in reach.
      final youdao = find
          .descendant(
            of: inFrame('youdao', card),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(
        tester.getRect(youdao).height,
        lessThanOrEqualTo(phone.height * 0.4),
      );
      expect(inFrame('youdao-more', find.text('Less')), findsOneWidget);
      // The translation side: the word as its sentence uses it, then the
      // sentence, then what it means there.
      expect(inFrame('translate', find.text('马车')), findsOneWidget);
      expect(
        inFrame('translate', find.text('In this sentence')),
        findsOneWidget,
      );
      expect(inFrame('translate', find.textContaining('不是教练')), findsOneWidget);
      // "took" in "took off": the phrasal verb is offered first.
      expect(inFrame('phrase', find.text('take off')), findsOneWidget);
      // A phrase from the book can be saved; a word from a definition
      // can't, and both go Back.
      for (final name in ['phrase-opened', 'vocabulary-word']) {
        expect(inFrame(name, find.byTooltip('Back')), findsOneWidget);
      }
      expect(
        inFrame('phrase-opened', find.byTooltip('Save to Vocabulary')),
        findsOneWidget,
      );
      expect(
        inFrame('vocabulary-word', find.byTooltip('Save to Vocabulary')),
        findsNothing,
      );
      expect(
        inFrame('passage', find.byTooltip('Save to Vocabulary')),
        findsNothing,
      );
      expect(inFrame('ios-dictionary', find.text('Thesaurus')), findsOneWidget);
      // Cambridge follows its redirect from the inflection to the base word,
      // Longman, sent to a search instead, looks the base word up itself.
      for (final (name, base) in [
        ('cambridge', 'coach'),
        ('cambridge-zh', 'perceive'),
        ('longman', 'coach'),
      ]) {
        expect(inFrame(name, find.text('A form of $base')), findsOneWidget);
      }
      expect(inFrame('cambridge', find.text('B1')), findsOneWidget);
      expect(
        inFrame('cambridge-zh', find.textContaining('认为')),
        findsOneWidget,
      );
      expect(inFrame('longman', find.text('HELP FOR EXAM')), findsOneWidget);
      expect(inFrame('passage', find.textContaining('河边')), findsOneWidget);
      expect(
        inFrame('deepl-no-key', find.textContaining('DeepL needs your key')),
        findsOneWidget,
      );
      // Said once, though the sentence failed too.
      expect(
        inFrame('deepl-no-key', find.text('Try Google Translate')),
        findsOneWidget,
      );
      expect(inFrame('apple-download', find.text('Download')), findsOneWidget);
      expect(
        inFrame('unreachable', find.textContaining("couldn't be reached")),
        findsOneWidget,
      );
      // Saving a word the dictionary can't answer keeps its translation.
      await tester.tap(
        inFrame('unreachable', find.byTooltip('Save to Vocabulary')),
      );
      await _settle(tester, times: 6);
      await tester.pump(const Duration(seconds: 5));
      expect(words.saved.map((w) => (w.word, w.meaning)), [
        ('xyzzy', '[xyzzy]'),
      ]);
    }
    // Live answers leave keep-alive connections, whose timers outlive the
    // test.
    if (live) lookupClient.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the card builds at desktop density', (tester) async {
    tester.view.physicalSize = phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = ValueKey('desktop');
    await tester.pumpWidget(
      _app(_frame(cases.first, key), density: ShioriDensity.desktop),
    );
    await _settle(tester, times: 4);
    expect(tester.takeException(), isNull);
    expect(find.byType(BookLookupCard), findsOneWidget);
  });

  testWidgets('the lookup settings and their pickers build on a phone', (
    tester,
  ) async {
    final frames = [
      ('settings', const Shot('', '', ''), ''),
      ('dictionaries', const Shot('', '', ''), 'Dictionary'),
      ('translators', const Shot('', '', '', translator: 'ai'), 'Translator'),
    ];
    tester.view.physicalSize = Size(
      frames.length * (phone.width + _gap) + _gap,
      phone.height + _label + 2 * _gap,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final keys = [for (final f in frames) ValueKey('settings-${f.$1}')];
    const sheet = ValueKey('settings-sheet');
    await tester.pumpWidget(
      _app(
        _grid(sheet, [
          for (final (i, f) in frames.indexed)
            (f.$1, _settingsFrame(keys[i], f.$2, f.$3)),
        ]),
      ),
    );
    await _settle(tester, times: 2);
    for (final (i, f) in frames.indexed) {
      if (f.$3.isEmpty) continue;
      await tester.tap(
        find.descendant(of: find.byKey(keys[i]), matching: find.text(f.$3)),
      );
    }
    await _settle(tester, times: 6);
    Finder inFrame(int i, Finder f) =>
        find.descendant(of: find.byKey(keys[i]), matching: f);
    if (shots case final dir?) {
      for (final (i, f) in frames.indexed) {
        await _save(tester, keys[i], '$dir/settings-${f.$1}.png');
      }
      await _save(tester, sheet, '$dir/settings.png');
    }
    // Both groups of dictionaries, and the model's fields under it.
    expect(inFrame(1, find.text('English–Chinese')), findsOneWidget);
    expect(inFrame(1, find.text('Vocabulary.com')), findsOneWidget);
    for (final name in ['Cambridge English–Chinese', 'Cambridge', 'Longman']) {
      expect(inFrame(1, find.text(name)), findsOneWidget);
    }
    expect(inFrame(1, find.text("Oxford Learner's")), findsNothing);
    expect(inFrame(2, find.text('API address')), findsOneWidget);
    expect(inFrame(2, find.text('Key')), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
