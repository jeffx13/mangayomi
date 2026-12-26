import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/providers/learning_provider.dart';

import 'reader_harness.dart';

void main() {
  useReader();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  journey('who a name is goes to the model with the text up to the page', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    const lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');
    const ask = EventChannel('com.kodjodevf.mangayomi.lookup.ask');
    final sent = <Map>[];
    messenger.setMockMethodCallHandler(
      lookup,
      (call) async => call.method == 'askAvailability' ? 'available' : null,
    );
    messenger.setMockStreamHandler(
      ask,
      MockStreamHandler.inline(
        onListen: (asked, events) {
          sent.add(asked as Map);
          events.success('A girl of the harbor.');
        },
      ),
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(lookup, null);
      messenger.setMockStreamHandler(ask, null);
    });

    final page = await open(tester, 1, options: '{"askService":"device"}');
    ProviderScope.containerOf(reader(tester).context)
        .read(learningProvider.notifier)
        .set((o) => o.askStory = true);
    page.send('ready');
    await settle(tester);
    page
      ..story = {
        'index': 0,
        'cfi': 'epubcfi(/6/2!/4/2:5)',
        'sections': [
          [0, 'The harbor was dark. Ann came down the steps.', 90],
        ],
      }
      ..send('opened', opened)
      ..show(0, 0, 'navigation');
    await settle(tester);

    page.send('chrome');
    await settle(tester);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('The story so far'));
    await settle(tester);

    expect(find.text('Up to this page'), findsOneWidget);
    expect(find.textContaining('A girl of the harbor.'), findsOneWidget);
    expect(sent.single['full'], contains('Ann came down the steps.'));
    // Away, or the reader closes under it.
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
  });
}
