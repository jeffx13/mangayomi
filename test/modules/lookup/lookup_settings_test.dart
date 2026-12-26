// The lookup settings and Ask AI's: the rows of the Look up page, the sheets
// they open, and Ask AI's pages over a book and in Settings.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/lookup/translator_sheet.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/model_ratings.dart';
import 'package:mangayomi/modules/lookup/model_ratings_file.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:shiori/shiori.dart';

import '../../support/platform.dart';
import '../../support/contrast.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';
import 'card_frames.dart' show advance;

const _phone = Size(393, 852);

class _Options extends BookReaderOptionsNotifier {
  _Options(this.first);
  final BookReaderOptions first;

  @override
  BookReaderOptions build() => first;

  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

/// The device's model, as `askAvailability` reports it.
var _device = 'available';

/// The requests made, as sent.
final _sent = <http.Request>[];

/// What Google offers, and what each model says to a question.
const _gemini = {
  'gemini-3.5-flash-lite': '',
  'gemini-3.8-flash': '',
  'gemini-3.1-pro-preview': '{"error":{"code":429,"message":"Quota exceeded for metric: free_tier_requests, limit: 0, model: gemini-3.1-pro"}}',
  'gemini-4-neon': '{"error":{"code":429,"message":"Quota exceeded for metric: free_tier_requests, limit: 5","details":[{"retryDelay":"41s"}]}}',
  'gemini-4-hydrogen': '{"error":{"code":403,"message":"Your project does not have access to this model."}}',
  'gemma-4-31b-it': '',
  'gemini-nano-banana-3': '',
};

/// The answers held back until it completes, to see a check under way.
Completer<void>? _hold;

var _listAsks = 0;
var _list = http.Response('', 500);

/// Arena's rows, given out a hundred at a time.
var _votes = const <(String, num)>[];

/// Groq and OVHcloud answer, Google by [_gemini], and OpenAI refuses its key.
Future<http.Response> _answer(http.Request r) async {
  // The list of how good models are, which needs no key.
  if (r.url.path == '/api/v1/models' && r.url.host == 'openrouter.ai') {
    expect(r.headers.keys, isNot(contains('authorization')));
    _listAsks++;
    return _list;
  }
  if (r.url.host == 'datasets-server.huggingface.co') {
    if (_votes.isEmpty) return http.Response('', 500);
    final from = int.parse(r.url.queryParameters['offset']!);
    return http.Response(
      jsonEncode({
        'rows': [
          for (final (name, rating) in _votes.skip(from).take(100))
            {
              'row': {'model_name': name, 'rating': rating, 'vote_count': 9},
            },
        ],
        'num_rows_total': _votes.length,
      }),
      200,
    );
  }
  _sent.add(r);
  if (r.url.host == 'generativelanguage.googleapis.com') {
    if (r.url.path.endsWith('/models')) {
      return http.Response(
        jsonEncode({
          'models': [
            for (final id in _gemini.keys)
              {
                'name': 'models/$id',
                'supportedGenerationMethods': ['generateContent'],
              },
          ],
        }),
        200,
      );
    }
    final model = (jsonDecode(r.body) as Map)['model'] as String;
    if (model != 'gemini-3.8-flash') await _hold?.future;
    final refusal = _gemini[model]!;
    if (refusal.isNotEmpty) {
      return http.Response(refusal, refusal.contains('403') ? 403 : 429);
    }
  }
  if (r.url.path.endsWith('/models')) {
    return http.Response('{"data":[{"id":"small"},{"id":"large"}]}', 200);
  }
  if (r.url.host == 'api.openai.com') {
    return http.Response('{"error":{"message":"Incorrect API key"}}', 401);
  }
  return http.Response.bytes(
    utf8.encode(
      'data: ${jsonEncode({
        'choices': [
          {
            'delta': {'content': 'OK'},
            'finish_reason': 'stop',
          },
        ],
      })}\n\ndata: [DONE]\n\n',
    ),
    200,
    headers: {'content-type': 'text/event-stream'},
  );
}

Widget _app(
  Widget home, {
  BookReaderOptions? options,
  ShioriDensity density = ShioriDensity.phone,
}) => ProviderScope(
  overrides: [
    bookReaderOptionsProvider.overrideWith(
      () => _Options(options ?? BookReaderOptions()),
    ),
  ],
  child: shotApp(home, density: density),
);

/// A page to open sheets over, in [page]'s colors where it is a book's.
Widget _under(void Function(BuildContext) open, {BookTheme? page}) {
  final button = Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => open(context),
          child: const Text('open'),
        ),
      ),
    ),
  );
  if (page == null) return button;
  return Builder(
    builder: (context) =>
        Theme(data: bookPageTheme(context, page), child: button),
  );
}

BookReaderOptions _options(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
        .read(bookReaderOptionsProvider);

const _shot = ValueKey('shot');

/// With SHOTS=<dir>, saves what is on screen as [name].
Future<void> _save(WidgetTester tester, String name) async {
  if (shots case final dir?) await saveShot(tester, _shot, '$dir/$name.png');
}

Future<void> _show(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(RepaintBoundary(key: _shot, child: app));
  await advance(tester, times: 3);
  if (find.text('open').evaluate().isNotEmpty) {
    await tester.tap(find.text('open'));
    await advance(tester, times: 4);
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await advance(tester, times: 4);
  await tester.pumpAndSettle();
}

/// Lets toasts and timers run out.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 70));
}

void _view(WidgetTester tester, [Size size = _phone]) {
  useScreen(tester, size);
}

/// Scrolls the last list to its end, so that all of it gets painted.
Future<void> _toEnd(WidgetTester tester) async {
  final list = find.byWidgetPredicate(
    (w) => w is ListView && w.scrollDirection == Axis.vertical,
  );
  for (var i = 0; i < 12 && list.evaluate().isNotEmpty; i++) {
    await tester.drag(list.last, const Offset(0, -400), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
}

Finder _who(String id) => find.byKey(ValueKey('who-$id'));

void main() {
  var clipboard = '';

  final folder = Directory.systemTemp.createTempSync('lookup');
  tearDownAll(() => folder.deleteSync(recursive: true));
  setUpAll(() async {
    FlutterSecureStorage.setMockInitialValues({});
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );
    // An answer kept from one test's clock never comes in another's.
    await OfflineDictionaryFiles.english.dictionary;
    await OfflineDictionaryFiles.chinese.dictionary;
    // Read first inside the zone, so the shared client is the fake.
    http.runWithClient(() => lookupClient, () => MockClient(_answer));
  });

  testWidgets('the lists of how good models are are asked once a week', (
    tester,
  ) async {
    final files = [
      for (final name in ['openrouter_models', 'arena_votes'])
        File('${folder.path}/$name.json'),
    ];
    void forget() {
      for (final file in files) {
        if (file.existsSync()) file.deleteSync();
      }
    }

    forget();
    _listAsks = 0;
    _list = http.Response(
      jsonEncode({
        'data': [
          {'id': 'google/x'},
        ],
      }),
      200,
    );
    _votes = [('X', 5000), for (var i = 0; i < 199; i++) ('m$i', i)];
    addTearDown(() {
      _list = http.Response('', 500);
      _votes = const [];
      modelRatings = ModelRatings();
      forget();
    });
    Future<void> open() =>
        tester.runAsync(() => loadModelRatings(refresh: true));
    await open();
    await open();
    expect(_listAsks, 1);
    // Kept for when there is no network, both pages of the votes.
    modelRatings = ModelRatings();
    await tester.runAsync(loadModelRatings);
    expect(modelRatings.rate('x')!.score, 100);
    expect(modelRatings.rate('m198')!.score, 99);
    for (final file in files) {
      file.setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 8)),
      );
    }
    // One that can't be had keeps what there is.
    _votes = const [];
    await open();
    expect(_listAsks, 2);
    expect(modelRatings.rate('m198')!.score, 99);
  });

  setUp(() async {
    _sent.clear();
    _device = 'available';
    clipboard = '';
    await LookupKeys.load();
    for (final key in LookupKeys.all) {
      await LookupKeys.set(key, '');
    }
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.lookup'),
      (call) async => call.method == 'askAvailability' ? _device : null,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return switch (call.method) {
        'Clipboard.getData' => {'text': clipboard},
        'Clipboard.hasStrings' => {'value': clipboard.isNotEmpty},
        _ => null,
      };
    });
  });

  testWidgets('the Look up page names what is set and opens the dictionaries', (
    tester,
  ) async {
    _view(tester, const Size(393, 1800));
    await _show(
      tester,
      _app(
        Scaffold(body: ListView(children: const [LookupSettings()])),
        options: BookReaderOptions()..translator = 'ai',
      ),
    );
    for (final name in [
      'Dictionary for English',
      'Dictionary for Chinese',
      'Dictionary for Japanese',
      'Dictionary for other languages',
      'Choose a service to translate with it',
    ]) {
      if (name.startsWith('Choose')) {
        await _tap(tester, find.text('Translator'));
      }
      expect(find.text(name), findsOneWidget);
    }
    // The model's translator has no address or key of its own.
    expect(find.text('API address'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Dictionary for English'));
    expect(find.text('Cambridge English–Chinese'), findsOneWidget);
    expect(find.text("Oxford Learner's"), findsNothing);
    expect(find.text('Not downloaded'), findsOneWidget);
    final youdao = find.byKey(const ValueKey('en:youdao'));
    await tester.tap(
      find.descendant(of: youdao, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    expect(_options(tester).dictionariesOff, ['en:youdao']);
    final bing = find.byKey(const ValueKey('en:bing'));
    Future<void> drag(double by) async {
      final finger = await tester.startGesture(
        tester.getCenter(
          find.descendant(
            of: bing,
            matching: find.byIcon(Symbols.drag_handle_rounded),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(Offset(0, by / 10));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await finger.up();
      await tester.pumpAndSettle();
    }

    await drag(-100);
    expect(dictionaryList(_options(tester), 'en').take(2), ['bing', 'youdao']);
    expect(dictionariesOn(_options(tester), 'en').first, 'bing');
    // And back down, under the third.
    final third = dictionaryList(_options(tester), 'en')[2];
    await drag(
      tester.getCenter(find.byKey(ValueKey('en:$third'))).dy -
          tester.getCenter(bing).dy +
          8,
    );
    expect(dictionaryList(_options(tester), 'en').take(3), [
      'youdao',
      third,
      'bing',
    ]);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('a tap switches who answers, and each service has its page', (
    tester,
  ) async {
    _view(tester);
    await tester.runAsync(() async {
      await LookupKeys.set(LookupKeys.ask('groq'), 'groq-key');
      await LookupKeys.set(LookupKeys.ask('gemini'), 'gemini-key');
    });
    await _show(
      tester,
      _app(
        _under(showAskSettings),
        options: BookReaderOptions()..askService = 'groq',
      ),
    );
    expect(tester.widget<ShioriChoiceRow>(_who('groq')).selected, isTrue);
    expect(find.text('Ready · openai/gpt-oss-120b'), findsOneWidget);
    expect(_who(deviceService), findsOneWidget);
    await _tap(tester, _who('gemini'));
    expect(_options(tester).askService, 'gemini');
    expect(tester.widget<ShioriChoiceRow>(_who('gemini')).selected, isTrue);
    // The device's model has no page.
    expect(
      find.descendant(
        of: _who(deviceService),
        matching: find.byType(IconButton),
      ),
      findsNothing,
    );
    await _tap(
      tester,
      find.descendant(of: _who('groq'), matching: find.byType(IconButton)),
    );
    expect(find.text('Use Groq'), findsOneWidget);
    expect(find.text('Get a free key'), findsOneWidget);
    expect(find.text('API address'), findsNothing);
    await _tap(tester, find.text('Use Groq'));
    expect(_options(tester).askService, 'groq');
    expect(find.text('Use Groq'), findsNothing);
    expect(_sent, isEmpty);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('only a phone with a model offers it as the stand-in', (
    tester,
  ) async {
    _view(tester);
    const title = "Use this iPhone when the service doesn't answer";
    await _show(tester, _app(_under(showAskSettings)));
    await _tap(tester, find.text(title));
    expect(_options(tester).askDeviceStandIn, isFalse);
    await _save(tester, 'stand-in-off');
    await _close(tester);
    _device = 'device';
    await _show(tester, _app(_under(showAskSettings)));
    expect(find.text(title), findsNothing);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('a key pasted is stored and tested by itself', (tester) async {
    _view(tester);
    await tester.runAsync(loadShotFonts);
    _device = 'off';
    clipboard = ' gsk_abcdefgh4f2a ';
    await _show(
      tester,
      _app(_under((c) => showAskSettings(c, service: 'groq'))),
    );
    await _tap(tester, find.text('Paste'));
    expect(LookupKeys.get(LookupKeys.ask('groq')), 'gsk_abcdefgh4f2a');
    expect(_sent.single.headers['authorization'], contains('4f2a'));
    expect(
      find.textContaining(RegExp(r'^Works\. Groq answered in \d+\.\d s\.$')),
      findsOneWidget,
    );
    final masked = find.text('${'•' * 10}4f2a');
    expect(tester.widget<Text>(masked).semanticsLabel, 'Key 4f2a');
    expect(find.textContaining('gsk_'), findsNothing);
    await _save(tester, 'tested');
    // With nothing in use, one that works is taken.
    expect(_options(tester).askService, 'groq');
    // The eye shows it.
    await _tap(tester, find.byTooltip('Show key'));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'gsk_abcdefgh4f2a',
    );
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('a failed test says why, and a typed model is taken as it is', (
    tester,
  ) async {
    _view(tester);
    await _show(
      tester,
      _app(_under((c) => showAskSettings(c, service: 'openai'))),
    );
    await tester.enterText(find.byType(TextField), 'wrong-key');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await advance(tester, times: 4);
    expect(find.text('OpenAI did not accept the key.'), findsOneWidget);
    expect(find.textContaining('Incorrect API key'), findsOneWidget);
    await _save(tester, 'refused');
    expect(_options(tester).askService, '');
    final asked = _sent.length;
    await _tap(tester, find.text('gpt-6-luna'));
    expect(find.text('small'), findsOneWidget);
    await _save(tester, 'models');
    await tester.enterText(find.byType(TextField).last, 'my-own-model');
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ShioriChoiceRow, 'my-own-model'));
    expect(_options(tester).askModels, {'openai': 'my-own-model'});
    // The list, then the test of the new model.
    expect(_sent.length, asked + 2);
    expect(_sent.last.body, contains('my-own-model'));
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('models are told apart by a check, and stay so', (tester) async {
    _view(tester);
    // Votes of its own, so that the order does not hang on the clock.
    modelRatings = ModelRatings(const [], [
      for (final (i, id) in [
        'gemini-3.5-flash-lite',
        'gemini-3.8-flash',
        'gemma-4-31b-it',
        ...[for (var i = 0; i < 7; i++) 'other $i'],
      ].indexed)
        [id, 1000 - i, 9],
    ]);
    addTearDown(() => modelRatings = ModelRatings());
    await tester.runAsync(() async {
      if (shots != null) await loadShotFonts();
      await LookupKeys.set(LookupKeys.ask('gemini'), 'key-of-one');
    });
    await _show(
      tester,
      _app(_under((c) => showAskSettings(c, service: 'gemini'))),
    );

    /// The headings and models listed, from the top.
    List<String> listed() {
      final found = [
        for (final e in [
          ...find.byType(ShioriSectionHeader).hitTestable().evaluate(),
          ...find.byType(ShioriChoiceRow).hitTestable().evaluate(),
        ])
          (
            tester.getTopLeft(find.byWidget(e.widget)).dy,
            switch (e.widget) {
              ShioriSectionHeader(:final title, :final count) =>
                '$title $count',
              ShioriChoiceRow(:final title, :final subtitle) =>
                subtitle == null ? title : '$title: $subtitle',
              _ => '',
            },
          ),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      return [for (final (_, text) in found) text];
    }

    Finder heading(String group) => find.byWidgetPredicate(
      (w) => w is ShioriSectionHeader && w.title == group,
    );
    Finder check(String group) =>
        find.descendant(of: heading(group), matching: find.text('Check'));

    await _tap(tester, find.text('gemini-3.5-flash-lite'));
    const all = [
      'Not checked yet 6',
      'gemini-3.5-flash-lite: Suggested',
      'gemini-3.8-flash',
      'gemma-4-31b-it',
      'gemini-3.1-pro-preview',
      'gemini-4-hydrogen',
      'gemini-4-neon',
    ];
    expect(listed(), all);
    expect(find.text('90 of 100'), findsOneWidget);
    // Only the list was asked for.
    expect(_sent.single.url.path, endsWith('/models'));
    await _save(tester, 'models');

    _hold = Completer();
    addTearDown(() => _hold = null);
    await tester.tap(find.text('Check all 6'));
    await advance(tester, times: 4);
    expect(find.text('Checking, 1 of 6'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Check'), findsNothing);
    // What answered stands where it belongs at once.
    expect(listed().take(4), [
      'Works 1',
      'gemini-3.8-flash',
      'Not checked yet 5',
      'gemini-3.5-flash-lite: Suggested',
    ]);
    await _save(tester, 'models-checking');
    _hold!.complete();
    await advance(tester, times: 4);
    const told = [
      'Works 3',
      'gemini-3.5-flash-lite: Suggested',
      'gemini-3.8-flash',
      'gemma-4-31b-it',
      'Not checked yet 1',
      'gemini-4-neon: Google Gemini allows this model 5 requests a minute. Try again in 41 s.',
      "Doesn't work 2",
    ];
    const failing = [
      'gemini-3.1-pro-preview: Needs credit',
      'gemini-4-hydrogen: Not open to your key',
    ];
    expect(listed(), told);
    await _save(tester, 'models-checked');
    final line = heading("Doesn't work");
    Future<void> toTop() async {
      Scrollable.of(tester.element(find.byType(ShioriChoiceRow).last)).position
          .jumpTo(0);
      await tester.pumpAndSettle();
    }

    await _tap(tester, line);
    expect(listed(), containsAllInOrder(failing));
    await _save(tester, 'models-failing');
    await _tap(tester, line);
    await toTop();
    expect(listed(), told);

    // Each group is checked by itself, folded away or not.
    int asked() => _sent.where((r) => r.method == 'POST').length;
    var before = asked();
    await _tap(tester, check("Doesn't work"));
    expect(asked(), before + 2);
    await toTop();
    expect(listed().sublist(0, 4), told.sublist(0, 4));
    before = asked();
    await _tap(tester, check('Works'));
    expect(asked(), before + 3);

    // What was learned stands there the next time, without a question.
    await _tap(tester, find.text('gemma-4-31b-it'));
    expect(_options(tester).askModels, {'gemini': 'gemma-4-31b-it'});
    before = _sent.length;
    await _tap(tester, find.text('gemma-4-31b-it'));
    expect(_sent.length, before + 1);
    expect(listed(), [...told]..[5] = 'gemini-4-neon');

    // Stopped, the ones being asked are given up and teach nothing.
    _hold = Completer();
    await tester.tap(check('Works'));
    await advance(tester, times: 4);
    await tester.tap(find.text('Stop'));
    await advance(tester, times: 4);
    expect(find.text('Stop'), findsNothing);
    expect(listed().take(3), [
      'Works 3',
      'gemini-3.5-flash-lite: Suggested',
      'gemini-3.8-flash',
    ]);

    // Those that need longer than they are given don't work.
    await _tap(tester, find.byTooltip('Time limit for an answer'));
    await _tap(tester, find.text('5 s'));
    expect(_options(tester).askPatience, 5);
    await tester.tap(check('Works'));
    await advance(tester, times: 4);
    await tester.pump(const Duration(seconds: 6));
    await advance(tester, times: 4);
    await toTop();
    // The one in use is among them, so they are not folded away.
    expect(listed().take(6), [
      'Works 1',
      'gemini-3.8-flash',
      'Not checked yet 1',
      'gemini-4-neon',
      "Doesn't work 4",
      'gemini-3.5-flash-lite: Suggested · Took longer than 5 s · Today',
    ]);
    await _save(tester, 'models-slow');
    await _tap(tester, find.byTooltip('Time limit for an answer'));
    await _save(tester, 'models-time');
    _hold!.complete();
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('a key goes to no server but its own', (tester) async {
    _view(tester);
    final key = LookupKeys.ask('custom');
    await tester.runAsync(() => LookupKeys.set(key, 'key-of-one'));
    await _show(
      tester,
      _app(
        _under((c) => showAskSettings(c, service: 'custom')),
        options: BookReaderOptions()
          ..aiUrl = 'https://one.test/v1'
          ..aiModel = 'm',
      ),
    );
    Future<void> type(Finder field, String text) async {
      await tester.enterText(field, text);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await advance(tester, times: 4);
    }

    Future<void> address(String url) => type(find.byType(TextField).first, url);
    (String, String?) sent() =>
        (_sent.last.url.host, _sent.last.headers['Authorization']);
    await address('https://one.test/api/v1');
    expect(sent(), ('one.test', 'Bearer key-of-one'));
    await address('two.test/v1');
    expect(sent(), ('two.test', null));
    expect(LookupKeys.get(key), '');
    // One that has yet to work goes on to the address put right, and is that
    // one's from then on.
    await address('api.openai.com/v1');
    await type(find.byType(TextField).last, 'key-of-three');
    expect(sent(), ('api.openai.com', 'Bearer key-of-three'));
    await address('three.test/v1');
    expect(sent(), ('three.test', 'Bearer key-of-three'));
    await address('four.test/v1');
    expect(sent(), ('four.test', null));
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('what was typed is kept when the page is left', (tester) async {
    _view(tester);
    _device = 'off';
    await _show(tester, _app(_under((c) => showAskSettings(c, add: true))));
    for (final (page, typed) in [
      ('Groq', 'typed-key'),
      ('My computer', '10.0.0.2:11434'),
    ]) {
      await _tap(tester, find.text(page));
      await tester.enterText(find.byType(TextField).first, typed);
      await _tap(tester, find.byTooltip('Back').last);
      expect(tester.takeException(), isNull);
    }
    expect(LookupKeys.get(LookupKeys.ask('groq')), 'typed-key');
    expect(_options(tester).askComputerUrl, '10.0.0.2:11434');
    // With nothing in use, the one that answered was taken.
    expect(_options(tester).askService, 'groq');
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('the keyboard never covers the field typed in', (tester) async {
    _view(tester);
    addTearDown(tester.view.resetViewInsets);
    for (final (service, field) in [('computer', 1), ('custom', 1)]) {
      await _show(
        tester,
        _app(_under((c) => showAskSettings(c, service: service))),
      );
      await tester.tap(find.byType(TextField).at(field));
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(TextField).at(field)).bottom,
        lessThanOrEqualTo(_phone.height - 336),
      );
      tester.view.resetViewInsets();
      await _close(tester);
    }
  }, variant: onIPhone);

  testWidgets('Remove takes the service away, and Undo brings it back', (
    tester,
  ) async {
    _view(tester);
    await tester.runAsync(
      () => LookupKeys.set(LookupKeys.ask('groq'), 'groq-key-1234'),
    );
    await _show(
      tester,
      _app(
        _under((c) => showAskSettings(c, service: 'groq')),
        options: BookReaderOptions()
          ..askService = 'groq'
          ..askModels = {'groq': 'other'},
      ),
    );
    await _tap(tester, find.text('Remove Groq'));
    expect(LookupKeys.get(LookupKeys.ask('groq')), '');
    expect(_options(tester).askService, '');
    expect(_options(tester).askModels, isEmpty);
    expect(find.text('Remove Groq'), findsNothing);
    expect(find.text('Groq removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await advance(tester, times: 4);
    expect(LookupKeys.get(LookupKeys.ask('groq')), 'groq-key-1234');
    expect(_options(tester).askService, 'groq');
    expect(_options(tester).askModels, {'groq': 'other'});
    expect(find.text('${'•' * 10}1234'), findsOneWidget);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('OVHcloud counts once it is used', (tester) async {
    _view(tester);
    await _show(tester, _app(_under((c) => showAskSettings(c, add: true))));
    await _tap(tester, find.text('OVHcloud'));
    await _tap(tester, find.text('Use OVHcloud'));
    expect(_options(tester).askService, 'ovh');
    expect(_options(tester).askAdded, ['ovh']);
    await _tap(tester, find.text('Remove OVHcloud'));
    expect(_options(tester).askService, '');
    expect(_options(tester).askAdded, isEmpty);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('own questions are added, moved, switched off and deleted', (
    tester,
  ) async {
    _view(tester, const Size(393, 1200));
    await _show(tester, _app(_under(showAskSettings)));
    await _tap(tester, find.text('Your own question'));
    await tester.enterText(find.byType(TextField), ' Where is it from? ');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Add'));
    const own = 'own:Where is it from?';
    expect(_options(tester).askQuestions.last, own);
    await _save(tester, 'own-question');
    expect(find.text('Where is it from?'), findsOneWidget);

    final row = find.byKey(const ValueKey(own));
    final finger = await tester.startGesture(
      tester.getCenter(
        find.descendant(
          of: row,
          matching: find.byIcon(Symbols.drag_handle_rounded),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 20));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(_options(tester).askQuestions.first, own);
    expect(_options(tester).askQuestions, hasLength(5));

    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(_options(tester).askQuestionsOff, [own]);
    // Edited, it keeps its place and stays off.
    await _tap(tester, find.text('Where is it from?'));
    await tester.enterText(find.byType(TextField), 'Who says this?');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Save'));
    expect(_options(tester).askQuestions.first, 'own:Who says this?');
    expect(_options(tester).askQuestionsOff, ['own:Who says this?']);
    await _tap(tester, find.byTooltip('Delete'));
    expect(_options(tester).askQuestions, hasLength(4));
    expect(_options(tester).askQuestionsOff, isEmpty);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('Back leads to the overview, then closes the sheet', (
    tester,
  ) async {
    _view(tester);
    for (final add in [false, true]) {
      await _show(
        tester,
        _app(
          _under(
            (c) => showAskSettings(c, service: add ? null : 'groq', add: add),
          ),
        ),
      );
      expect(find.text('Who answers'), findsNothing);
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('Who answers'.toUpperCase()), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);
      await _tap(tester, find.text('Add a service'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Who answers'.toUpperCase()), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await _close(tester);
    }
    // With nobody to answer there is no page but the overview.
    await _show(tester, _app(_under((c) => showAskSettings(c, service: ''))));
    expect(tester.takeException(), isNull);
    expect(find.text('Who answers'.toUpperCase()), findsOneWidget);
    await _close(tester);
  }, variant: onIPhone);

  testWidgets('in Settings the pages are pushed', (tester) async {
    _view(tester);
    await _show(
      tester,
      _app(Scaffold(body: ListView(children: const [LookupSettings()]))),
    );
    await _tap(tester, find.text('Who answers'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.widgetWithText(AppBar, 'Ask AI'), findsOneWidget);
    await _tap(tester, find.text('Add a service'));
    await _tap(tester, find.text('My computer'));
    expect(find.widgetWithText(AppBar, 'My computer'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    await _close(tester);
  }, variant: onIPhone);

  for (final (name, size, scale, density, platform) in [
    ('phone', _phone, 1.0, ShioriDensity.phone, TargetPlatform.iOS),
    (
      'narrow, large text',
      const Size(320, 693),
      2.0,
      ShioriDensity.phone,
      TargetPlatform.iOS,
    ),
    (
      'desktop',
      const Size(900, 700),
      1.0,
      ShioriDensity.desktop,
      TargetPlatform.windows,
    ),
  ]) {
    testWidgets('lays out without overflow: $name', (tester) async {
      _view(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(loadShotFonts);
      await tester.runAsync(() async {
        await LookupKeys.set(LookupKeys.ask('groq'), 'groq-key-1234');
        await LookupKeys.set(LookupKeys.deepl, 'deepl-key-1234');
        await LookupKeys.set(LookupKeys.azure, 'azure-key-1234');
      });
      BookReaderOptions options() => BookReaderOptions()
        ..askService = 'groq'
        ..askQuestions = ['own:Where does this word come from, and when?'];
      Future<void> check(
        void Function(BuildContext) open, {
        BookReaderOptions? o,
      }) async {
        await _show(
          tester,
          _app(_under(open), options: o ?? options(), density: density),
        );
        await _toEnd(tester);
        expect(tester.takeException(), isNull);
        await _close(tester);
      }

      await check(showAskSettings);
      await check((c) => showAskSettings(c, add: true));
      for (final id in ['groq', 'computer', 'custom', 'ovh']) {
        await check((c) => showAskSettings(c, service: id));
      }
      await check((c) => openDictionaries(c, 'en'));
      await check(
        (c) => showModalBottomSheet<void>(
          context: c,
          isScrollControlled: true,
          builder: (_) => const BookOptions(),
        ),
      );
      for (final by in ['deepl', 'azure', 'ai']) {
        await check(
          (c) => showModalBottomSheet<void>(
            context: c,
            isScrollControlled: true,
            builder: (_) => Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => pickTranslator(context, ref),
                child: const Text('translators'),
              ),
            ),
          ),
          o: options()..translator = by,
        );
      }
      // The translator and language sheets, from their rows.
      for (final (row, then) in [
        ('Translator', 'Google Translate'),
        ('Translate into', 'ALL LANGUAGES'),
      ]) {
        await _show(
          tester,
          _app(
            Scaffold(body: ListView(children: const [LookupSettings()])),
            options: options()..translator = 'deepl',
            density: density,
          ),
        );
        await tester.scrollUntilVisible(find.text(row), 100);
        await _tap(tester, find.text(row));
        expect(find.text(then), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _save(tester, row);
        await _close(tester);
      }

      await _show(
        tester,
        _app(
          Scaffold(body: ListView(children: const [LookupSettings()])),
          options: options(),
          density: density,
        ),
      );
      await _toEnd(tester);
      expect(tester.takeException(), isNull);
      await _close(tester);
    }, variant: AppPlatformVariant(platform));
  }

  testWidgets('every word can be read over a dark page in a light app', (
    tester,
  ) async {
    _view(tester, const Size(393, 1400));
    await tester.runAsync(loadShotFonts);
    // With keys, so that no button is a disabled one.
    await tester.runAsync(() async {
      await LookupKeys.set(LookupKeys.ask('groq'), 'groq-key-1234');
      await LookupKeys.set(LookupKeys.ask('gemini'), 'gemini-key-1234');
    });
    final night = bookThemes.singleWhere((t) => t.id == 'night');
    Future<void> check(String name, void Function(BuildContext) open) async {
      await _show(
        tester,
        _app(
          _under(open, page: night),
          options: BookReaderOptions()
            ..askService = 'groq'
            ..translator = 'deepl',
        ),
      );
      await _save(tester, 'dark-$name');
      expect(unreadable(find.byType(BottomSheet).last), isEmpty, reason: name);
      await _close(tester);
    }

    await check('overview', showAskSettings);
    await check('add', (c) => showAskSettings(c, add: true));
    await check('groq', (c) => showAskSettings(c, service: 'groq'));
    await check('gemini', (c) => showAskSettings(c, service: 'gemini'));
    await _show(tester, _app(_under((c) => openDictionaries(c), page: night)));
    await _save(tester, 'dark-dictionaries');
    expect(unreadable(find.byType(DictionariesScreen)), isEmpty);
    await _close(tester);
  }, variant: onIPhone);
}
