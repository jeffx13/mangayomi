import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_reader_view.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import 'reader_harness.dart';

void main() {
  useReader();

  journey('the voice stopped with the app away, the page goes there and its '
      'old place is not written back', (tester) async {
    final engine = voice(tester);
    final page = await openAndShow(tester, 2);
    page.send('readFrom', {'index': 1, 'before': '', 'after': 'First'});
    await settle(tester);
    final app = tester.binding;
    Future<void> stoppedAway() async {
      app
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      engine.end(); // the first paragraph
      await settle(tester);
      unawaited(NovelTtsService.instance.stop());
      await settle(tester);
      app
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
    }

    await stoppedAway();
    final (_, args) = page.calls.singleWhere((c) => c.$1 == 'showPlace');
    expect((args.single as Map)['after'], 'Second paragraph.');
    // The page got there, and the voice does it all again.
    page.show(1, 0.5, 'anchor');
    await settle(tester);
    page.send('readFrom', {'index': 1, 'before': '', 'after': 'First'});
    await settle(tester);
    await stoppedAway();
    expect(page.calls.where((c) => c.$1 == 'showPlace').length, 2);
    // Left before the page is there.
    await close(tester);
    expect(
      (jsonDecode(stored(2).position!) as Map)['after'],
      'Second paragraph.',
    );
    expect(history(), 2);
  });

  journey('opened by the bar it reads on, and Read aloud starts at the '
      'sentence until the page is turned', (tester) async {
    final engine = voice(tester);
    await openAndShow(tester, 1);
    await close(tester);
    final heard = (
      chapterId: 2,
      place: <String, dynamic>{
        'section': '',
        'at': 0.5,
        'before': 'First paragraph. ',
        'after': 'Second paragraph.',
      },
    );
    pendingReadAloud = (heard: heard, play: true);
    platform.page = null;
    unawaited(router.push('/novelReaderView', extra: 2));
    await pumpUntil(tester, () => platform.page != null);
    final page = platform.page!;
    page.send('ready');
    await settle(tester);
    expect(
      ((page.calls.single.$2.single as Map)['position'] as Map)['after'],
      'Second paragraph.',
    );
    page
      ..send('opened', opened)
      ..show(1, 0.5, 'navigation');
    await settle(tester);
    expect(engine.spoken.last.text, 'Second paragraph.');
    unawaited(NovelTtsService.instance.stop());
    await settle(tester);
    // The reader's own save carries the sentence.
    Map kept() => jsonDecode(stored(2).position!) as Map;
    expect((kept()['spoken'] as Map)['after'], 'Second paragraph.');

    engine.spoken.clear();
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.byTooltip('Read aloud'));
    await settle(tester);
    expect(engine.spoken.last.text, 'Second paragraph.');
    unawaited(NovelTtsService.instance.stop());
    await settle(tester);
    page.show(1, 0.6, 'page');
    await settle(tester);
    expect(kept()['spoken'], isNull);
  });

  journey('after a sleep timer ran out, a way back to where it was set', (
    tester,
  ) async {
    final page = await openAndShow(tester, 2);
    final memory = ProviderScope.containerOf(
      tester.element(find.byType(BookReaderView)),
    ).read(listeningMemoryProvider.notifier);
    final slept = (
      chapterId: 1,
      place: {'section': '', 'at': 0.25, 'after': 'First paragraph.'},
    );
    memory.keepSlept(slept);
    await settle(tester);
    // A timer set again takes the way back to the earlier one with it.
    memory.keepSlept(null);
    await settle(tester);
    expect(find.text('Back to where the timer started'), findsNothing);
    memory.keepSlept(slept);
    await settle(tester);
    await tester.tap(find.text('Back to where the timer started'));
    await settle(tester);
    final (name, args) = page.calls.last;
    expect(name, 'showPlace');
    expect(
      ((args.single as Map)['section'], (args.single as Map)['after']),
      ('0', 'First paragraph.'),
    );
    expect(find.text('Back to where the timer started'), findsNothing);
  });

  journey("under the title's page the voice leaves the volume buttons to "
      'what is over the book', (tester) async {
    const channel = MethodChannel('com.kodjodevf.mangayomi.volume_keys');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
    VolumeKeys.debugSupported = true;
    addTearDown(() {
      VolumeKeys.debugSupported = null;
      messenger.setMockMethodCallHandler(channel, null);
    });
    voice(tester);
    final page = await openAndShow(tester, 1);
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.text('Novel'));
    await settle(tester);
    // As a manga reader opened from that page takes them.
    await VolumeKeys.enable((_) {});
    calls.clear();
    unawaited(NovelTtsService.instance.speak('<p>One.</p>'));
    await settle(tester);
    unawaited(NovelTtsService.instance.stop());
    await settle(tester);
    expect(calls, isEmpty);
    await VolumeKeys.disable();
  });
}
