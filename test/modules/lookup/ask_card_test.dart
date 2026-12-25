// With SHOTS=<dir> each state is saved as a PNG.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

import '../../support/platform.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';
import 'card_frames.dart';

void main() {
  useCards();

  const sentence = plane;
  Shot ask(
    String service, {
    String text = 'took off',
    int theme = white,
    double scale = 1,
    Size size = phone,
    String lang = 'en',
    String side = 'ask',
    double keyboard = 0,
    bool atOnce = true,
    bool inBook = false,
  }) => Shot(
    '',
    text,
    sentence,
    side: side,
    service: service,
    theme: theme,
    scale: scale,
    size: size,
    lang: lang,
    line: 1,
    keyboard: keyboard,
    atOnce: atOnce,
    inBook: inBook,
  );

  setUp(() {
    asked.clear();
    deviceModel = 'available';
    reply = null;
    forgetTurns();
    words.saved.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.lookup'),
      answerAsIphone,
    );
    // Not setMockStreamHandler, whose stream ends for good after one.
    const device = MethodChannel('com.kodjodevf.mangayomi.lookup.ask');
    messenger.setMockMethodCallHandler(device, (call) async {
      if (call.method == 'listen') {
        Future<void>(() async {
          for (final data in [
            const StandardMethodCodec().encodeSuccessEnvelope(
              'The plane left the ground.',
            ),
            null,
          ]) {
            await messenger.handlePlatformMessage(device.name, data, null);
          }
        });
      }
      return null;
    });
  });

  /// The frames on show.
  late Key sheet;

  /// Shows [frames] side by side, each about words of its own: what was asked
  /// about the same ones is kept.
  Future<List<Key>> show(
    WidgetTester tester,
    String name,
    List<Shot> frames, {
    Locale locale = const Locale('en'),
  }) async {
    final wide = frames.fold<double>(0, (w, s) => w + s.size.width + shotGap);
    final tall = frames.map((s) => s.size.height).reduce(math.max);
    useScreen(tester, Size(wide + shotGap, tall + shotLabel + 2 * shotGap));
    final keys = [for (var i = 0; i < frames.length; i++) ValueKey('$name$i')];
    await tester.pumpWidget(
      shotApp(
        shotGrid(sheet = ValueKey(name), [
          for (final (i, s) in frames.indexed)
            (s.service, cardFrame(s, keys[i])),
        ]),
        locale: locale,
      ),
    );
    await advance(tester, times: 8);
    return keys;
  }

  Future<void> save(WidgetTester tester, String name) async {
    if (shots case final dir?) {
      await saveShot(tester, sheet, '$dir/$name.png');
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 70));
  }

  Finder rich(String text) => find.textContaining(text, findRichText: true);

  BookReaderOptions options(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(BookLookupCard).last),
  ).read(bookReaderOptionsProvider);

  /// Taps [what] once it is in sight.
  Future<void> tap(WidgetTester tester, Finder what, {int times = 4}) async {
    await tester.ensureVisible(what);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(what);
    await advance(tester, times: times);
  }

  /// What was sent last, but for the instructions.
  List<String> sent() => [
    for (final m in (asked.last['messages'] as List).skip(1))
      (m as Map)['content'] as String,
  ];

  testWidgets('asks at once, and goes on asking on the card', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await show(tester, 'ask-answered', [ask('groq')]);
    expect(rich('the plane left the ground.'), findsOneWidget);
    expect(rich('*'), findsNothing);
    // The service on the pill, its model under the answer.
    expect(find.widgetWithText(LookupPill, 'Groq'), findsOneWidget);
    expect(find.text('gpt-oss-120b'), findsOneWidget);
    expect(find.textContaining('Groq receives the selection'), findsOneWidget);
    await save(tester, 'ask-answered');
    await tap(tester, find.byTooltip('Copy'), times: 1);
    expect(copied, startsWith('Here took off means'));
    // A note of the reader's own stays above the answer.
    await tap(tester, find.byTooltip('Save to Vocabulary'));
    words.saved.single.note = 'By hand.';
    await tap(tester, find.byTooltip("Save as the word's note"));
    expect(words.saved.single.note, startsWith('By hand.\n\n'));
    expect(words.saved.single.note, contains('• It is the usual verb'));
    // The Dictionary side names the note kept on this very sentence.
    await tap(tester, find.text('Dictionary'));
    expect(find.text('Already saved'), findsOneWidget);
    await tap(tester, find.text('Ask AI').last);
    await tap(tester, find.widgetWithText(LookupChip, 'Grammar'));
    // Asked, it stays, marked, and asks again where its answer stands.
    final again = find.bySemanticsLabel('Grammar, Ask again');
    expect(again, findsOneWidget);
    await tap(tester, find.widgetWithText(LookupChip, 'Grammar'));
    expect(asked, hasLength(3));
    expect(rich('Answer 2'), findsOneWidget);
    expect(find.byTooltip('Ask again'), findsNWidgets(2));
    await tap(tester, find.widgetWithText(LookupChip, 'Examples'));
    expect(sent(), hasLength(5));
    await tester.enterText(find.byType(TextField), 'And in the past?');
    await tester.tap(find.byTooltip('Send'));
    await advance(tester, times: 6);
    expect(rich('Answer 4'), findsOneWidget);
    expect(sent().last, 'And in the past?');
    // The first one, asked again, is answered in its place.
    reply = 'It flew off.';
    await tap(tester, find.byTooltip('Ask again').first, times: 6);
    expect(sent(), hasLength(1));
    expect(
      tester.getTopLeft(rich('It flew off.')).dy,
      lessThan(tester.getTopLeft(rich('Answer 4')).dy),
    );
    // What the service receives was said once.
    expect(find.textContaining('Groq receives the selection'), findsOneWidget);
    await save(tester, 'ask-followup');
    await close(tester);
  }, variant: onIPhone);

  testWidgets('another service answers the same question under it', (
    tester,
  ) async {
    await show(tester, 'ask-compare', [ask('groq')]);
    await tap(tester, find.byType(LookupPill));
    await save(tester, 'ask-services');
    expect(find.text('This iPhone'), findsOneWidget);
    await tap(tester, find.text('This iPhone').last, times: 6);
    expect(find.widgetWithText(LookupPill, 'This iPhone'), findsOneWidget);
    // Both answers stand, the second under its question.
    expect(rich('means the plane left the ground.'), findsOneWidget);
    expect(rich('The plane left the ground.'), findsOneWidget);
    expect(find.text('Meaning here'), findsNWidgets(2));
    // The newest is in sight as a whole, with what can be done with it.
    expect(
      tester.getRect(find.byTooltip('Listen').last).bottom,
      lessThan(tester.getRect(find.byType(TextField)).top),
    );
    await save(tester, 'ask-compare');
    // Asked in turn, the model is told each question once.
    await tap(tester, find.byType(LookupPill));
    await tap(tester, find.text('Groq').last, times: 6);
    await tap(tester, find.widgetWithText(LookupChip, 'Grammar'));
    expect(sent(), hasLength(3));
    await close(tester);
  }, variant: onIPhone);

  testWidgets('asks again, and keeps what it had when that fails', (
    tester,
  ) async {
    await show(tester, 'ask-again', [ask('groq')]);
    reply = 'Or: **it flew off**.';
    await tap(tester, find.byTooltip('Ask again'));
    expect(rich('Or: it flew off.'), findsOneWidget);
    expect(rich('the plane left the ground.'), findsNothing);
    deviceModel = 'off';
    reply = '';
    await tap(tester, find.byTooltip('Ask again'));
    expect(rich('Or: it flew off.'), findsOneWidget);
    expect(find.textContaining('Groq sent no answer'), findsOneWidget);
    await close(tester);
  }, variant: onIPhone);

  testWidgets('the same words show their answers again', (tester) async {
    await show(tester, 'ask-kept', [ask('groq')]);
    await tap(tester, find.widgetWithText(LookupChip, 'Grammar'));
    final before = asked.length;
    await close(tester);
    await show(tester, 'ask-kept-again', [ask('groq')]);
    expect(rich('the plane left the ground.'), findsOneWidget);
    expect(rich('Answer 2'), findsOneWidget);
    expect(asked, hasLength(before));
    await close(tester);
  }, variant: onIPhone);

  testWidgets('Clear empties the conversation, and what is kept of it', (
    tester,
  ) async {
    await show(tester, 'ask-clear', [ask('groq')]);
    await tap(tester, find.widgetWithText(LookupChip, 'Grammar'));
    await save(tester, 'ask-clear');
    await tap(tester, find.text('Clear'));
    expect(rich('the plane left the ground.'), findsNothing);
    expect(find.text('Clear'), findsNothing);
    expect(find.widgetWithText(LookupChip, 'Meaning here'), findsOneWidget);
    expect(find.bySemanticsLabel('Grammar, Ask again'), findsNothing);
    expect(asked, hasLength(2));
    await save(tester, 'ask-cleared');
    // Opened again, the same words are asked about anew.
    await close(tester);
    await show(tester, 'ask-clear-again', [ask('groq')]);
    expect(asked, hasLength(3));
    await close(tester);
  }, variant: onIPhone);

  testWidgets('counts a limit down and asks again, three times', (
    tester,
  ) async {
    deviceModel = 'off';
    await show(tester, 'ask-limit', [ask('deepseek')]);
    expect(find.text('DeepSeek has reached its limit.'), findsOneWidget);
    expect(find.text('Goes on by itself in 42 s.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Other model'), findsOneWidget);
    await save(tester, 'ask-limit');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Goes on by itself in 40 s.'), findsOneWidget);
    // A look at the dictionary asks nothing before its time.
    await tap(tester, find.text('Dictionary'));
    await tap(tester, find.text('Ask AI').last);
    expect(asked, hasLength(1));
    for (var i = 2; i <= 4; i++) {
      await tester.pump(const Duration(seconds: 43));
      await advance(tester, times: 4);
      expect(asked, hasLength(i));
    }
    expect(find.text('Try again in 42 s.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 60));
    expect(asked, hasLength(4));
    // Retry starts the count over.
    await tap(tester, find.text('Retry'));
    expect(find.textContaining('Goes on by itself in'), findsOneWidget);
    // A closed card asks no more.
    await close(tester);
    expect(asked, hasLength(5));
  }, variant: onIPhone);

  testWidgets('a look at the dictionary loses neither draft nor place', (
    tester,
  ) async {
    await show(tester, 'ask-aside', [ask('groq', size: const Size(320, 568))]);
    for (final question in ['Grammar', 'Background', 'Examples']) {
      await tap(tester, find.widgetWithText(LookupChip, question));
    }
    await tester.enterText(find.byType(TextField), 'And in the');
    FocusManager.instance.primaryFocus?.unfocus();
    await advance(tester, times: 8);
    double place() => tester
        .state<ScrollableState>(
          find
              .ancestor(of: rich('Answer 4'), matching: find.byType(Scrollable))
              .first,
        )
        .position
        .pixels;
    final before = place();
    expect(before, greaterThan(50));
    await tap(tester, find.text('Dictionary'));
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.text('Ask AI').last);
    expect(find.text('And in the'), findsOneWidget);
    expect(place(), moreOrLessEquals(before, epsilon: 1));
    expect(asked, hasLength(4));
    await close(tester);
  }, variant: onIPhone);

  testWidgets('a service without a key stays on the list', (tester) async {
    await show(tester, 'ask-keyless', [ask('ovh')]);
    await tap(tester, find.byType(LookupPill));
    await tap(tester, find.text('Groq').last, times: 6);
    expect(options(tester).askService, 'groq');
    expect(options(tester).askAdded, ['ovh']);
    await close(tester);
  }, variant: onIPhone);

  testWidgets('an answer being said ends with its word', (tester) async {
    final calls = voiceCalls(tester);
    await show(tester, 'ask-said', [ask('groq')]);
    await tap(tester, find.byTooltip('Listen'));
    expect(calls.last, 'speak');
    expect(find.byTooltip('Stop'), findsOneWidget);
    await show(tester, 'ask-said', [ask('groq', text: 'plane')]);
    expect(calls.last, 'stop');
    await close(tester);
  }, variant: onIPhone);

  testWidgets('an English answer reads from the left in an Arabic app', (
    tester,
  ) async {
    TextDirection of(Finder text) => Directionality.of(tester.element(text));
    await show(tester, 'ask-arabic', [ask('groq')], locale: const Locale('ar'));
    expect(of(rich('the plane left the ground.')), TextDirection.ltr);
    expect(of(rich('It is the usual verb')), TextDirection.ltr);
    // What the app says itself keeps its own.
    expect(of(find.text('Groq')), TextDirection.rtl);
    final title = tester.widget<Text>(find.text('took off'));
    expect(title.textDirection, TextDirection.ltr);
    await save(tester, 'ask-arabic');
    await close(tester);
  }, variant: onIPhone);

  testWidgets('waits for a question where the reader likes it so', (
    tester,
  ) async {
    await show(tester, 'ask-waits', [ask('groq', atOnce: false)]);
    expect(asked, isEmpty);
    await save(tester, 'ask-waits');
    await tap(tester, find.widgetWithText(LookupChip, 'Meaning here'));
    expect(rich('the plane left the ground.'), findsOneWidget);
    expect(find.widgetWithText(LookupChip, 'Meaning here'), findsNothing);
    await close(tester);
  }, variant: onIPhone);

  testWidgets('waits, fails over to the device and switches sides', (
    tester,
  ) async {
    await show(tester, 'ask-states', [
      ask('zai'),
      ask('deepseek', text: 'plane', theme: night),
      ask('groq', text: 'late', side: 'dictionary'),
    ]);
    expect(find.text('Asking Z.ai…'), findsOneWidget);
    expect(find.byTooltip('Stop'), findsOneWidget);
    expect(
      find.textContaining(
        'DeepSeek has reached its limit. Try again in 42 s. '
        'This iPhone answered instead.',
      ),
      findsOneWidget,
    );
    expect(rich('The plane left the ground.'), findsOneWidget);
    await save(tester, 'ask-states');
    // Kept waiting, it counts the seconds and does nothing else.
    final sentSoFar = asked.length;
    await tester.pump(const Duration(seconds: 6));
    expect(
      find.textContaining('glm-4.7-flash has been thinking for'),
      findsOneWidget,
    );
    expect(asked.length, sentSoFar);
    await save(tester, 'ask-waiting');
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    expect(find.text('Stopped.'), findsOneWidget);
    // Nothing was asked of Groq until its side was opened.
    expect(find.text('Here '), findsNothing);
    final before = asked.length;
    await tester.tap(find.text('Ask AI').last);
    await advance(tester, times: 4);
    expect(asked.length, before + 1);
    // The next word opens on its dictionary, and sends nothing.
    expect(options(tester).lookupSide, 'dictionary');
    await close(tester);
  }, variant: onIPhone);

  testWidgets('answers in the book\'s language when switched', (tester) async {
    await show(tester, 'ask-language', [ask('groq', lang: 'fr')]);
    String system() =>
        ((asked.last['messages'] as List).first as Map)['content'] as String;
    expect(system(), contains('English'));
    await tap(tester, find.byTooltip('Show menu'));
    await save(tester, 'ask-language');
    await tap(tester, find.textContaining('Answer in: Fran'));
    expect(system(), contains('French'));
    expect(options(tester).askInBookFor, {'fr': true});
    // Both answers are kept for the language they are in now.
    final before = asked.length;
    await close(tester);
    await show(tester, 'ask-language-again', [
      ask('groq', lang: 'fr', inBook: true),
    ]);
    expect(rich('the plane left the ground.'), findsWidgets);
    expect(asked, hasLength(before));
    await close(tester);
  }, variant: onIPhone);

  testWidgets('with nothing set up, says who could answer', (tester) async {
    deviceModel = 'off';
    await show(tester, 'ask-setup', [
      ask(''),
      ask('openai', text: 'plane', theme: paper, scale: 1.35),
    ]);
    expect(find.text('Who should answer?'), findsOneWidget);
    expect(find.textContaining('Turn on Apple Intelligence'), findsOneWidget);
    expect(find.text('With your own key'), findsOneWidget);
    // A refused key, with nothing to stand in.
    expect(find.text('OpenAI did not accept the key.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(asked, hasLength(1));
    await save(tester, 'ask-setup');
    await tap(tester, find.text('OVHcloud'), times: 6);
    expect(rich('the plane left the ground.'), findsOneWidget);
    await close(tester);
  }, variant: onIPhone);

  testWidgets('stands on the keyboard, upright and on its side', (
    tester,
  ) async {
    final frames = [
      ask('groq', keyboard: 336),
      ask('groq', text: 'plane', size: landscape, keyboard: 209),
      ask('groq', text: 'late', size: landscape),
      ask('groq', text: 'hour', scale: 2, theme: night),
    ];
    final keys = await show(tester, 'ask-keyboard', frames);
    Finder inFrame(int i, Type type) =>
        find.descendant(of: find.byKey(keys[i]), matching: find.byType(type));
    for (var i = 0; i < 2; i++) {
      final frame = tester.getRect(find.byKey(keys[i]));
      expect(
        tester.getRect(inFrame(i, TextField)).bottom,
        lessThanOrEqualTo(frame.bottom - frames[i].keyboard),
      );
      // Its sides make room for the answers.
      expect(inFrame(i, LookupSides), findsNothing);
    }
    expect(inFrame(2, LookupSides), findsOneWidget);
    await save(tester, 'ask-keyboard');
    expect(tester.takeException(), isNull);
    await close(tester);
  }, variant: onIPhone);

  testWidgets('the menu\'s own button opens it', (tester) async {
    await show(tester, 'ask-button', [
      const Shot('', 'took off', sentence, service: 'groq', ask: true),
      const Shot('', passage, passage, service: 'groq', ask: true),
    ]);
    expect(rich('the plane left the ground.'), findsNWidgets(2));
    expect(options(tester).lookupSide, 'dictionary');
    // A passage keeps its start on top, and its dictionary off.
    expect(find.byTooltip("Save as the word's note"), findsOneWidget);
    await tester.tap(find.text('Dictionary').last);
    await advance(tester, times: 2);
    expect(rich('the plane left the ground.'), findsNWidgets(2));
    await save(tester, 'ask-button');
    await close(tester);
  }, variant: onIPhone);
}
