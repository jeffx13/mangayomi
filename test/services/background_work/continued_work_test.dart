import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/background_work/continued_work.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../support/test_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<String> asked;
  late List<Map<Object?, Object?>> sent;
  late List<(BackgroundWorkKind, bool)> ended;
  var accepts = true;
  const download = BackgroundWorkKind.download;

  setUp(() async {
    await openTestDb();
    // Before the database goes: ending work reads the settings.
    addTearDown(() => BackgroundWork.end(download));
    debugPlatformOverride = TargetPlatform.iOS;
    asked = [];
    sent = [];
    ended = [];
    accepts = true;
    ContinuedWork.onEnded = (kind, {required byPerson}) =>
        ended.add((kind, byPerson));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ContinuedWork.channel, (call) async {
          asked.add(call.method);
          sent.add(call.arguments as Map<Object?, Object?>);
          return call.method == 'start' ? accepts : null;
        });
  });
  tearDown(() {
    ContinuedWork.stalledAfter = const Duration(seconds: 30);
    debugPlatformOverride = null;
  });

  void report(int done, double current) => BackgroundWork.report(
    download,
    BackgroundWorkProgress(
      done: done,
      total: 4,
      current: current,
      detail: 'Chapter 7',
    ),
  );

  /// iOS ends the task: its card's Stop button, or iOS itself.
  Future<void> iosEnds() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .handlePlatformMessage(
        ContinuedWork.channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('ended', download.name),
        ),
        (_) {},
      );

  test(
    'asks iOS only for what the person started, and keeps it told',
    () async {
      BackgroundWork.begin(download);
      report(1, 0.5);
      expect(asked, isEmpty);

      BackgroundWork.startedByPerson(download);
      await pumpEventQueue();
      expect(asked, ['start']);
      expect(ContinuedWork.covers(download), isTrue);

      report(2, 0.25);
      await pumpEventQueue();
      expect(asked.last, 'update');
      expect(sent.last, containsPair('done', 2250));
      expect(sent.last, containsPair('total', 4000));
      expect(sent.last, containsPair('title', 'Downloading'));
      expect(sent.last, containsPair('subtitle', '2 / 4 · 25% · Chapter 7'));

      BackgroundWork.end(download);
      await pumpEventQueue();
      expect(asked.last, 'end');
      expect(ContinuedWork.covers(download), isFalse);

      // The next work is not theirs again.
      BackgroundWork.begin(download);
      await pumpEventQueue();
      expect(asked.where((method) => method == 'start'), hasLength(1));
    },
  );

  test('covers nothing iOS refuses', () async {
    accepts = false;
    BackgroundWork.startedByPerson(download);
    BackgroundWork.begin(download);
    await pumpEventQueue();
    expect(asked, ['start']);
    expect(ContinuedWork.covers(download), isFalse);
    report(1, 0.5);
    await pumpEventQueue();
    expect(asked, ['start']);
  });

  test('takes an end with progress moving for the Stop button', () async {
    BackgroundWork.startedByPerson(download);
    BackgroundWork.begin(download);
    await pumpEventQueue();
    await iosEnds();
    expect(ended, [(download, true)]);
    expect(ContinuedWork.covers(download), isFalse);
  });

  test('takes an end with progress standing still for iOS\'s own', () async {
    ContinuedWork.stalledAfter = Duration.zero;
    BackgroundWork.startedByPerson(download);
    BackgroundWork.begin(download);
    await pumpEventQueue();
    await iosEnds();
    expect(ended, [(download, false)]);
  });
}
