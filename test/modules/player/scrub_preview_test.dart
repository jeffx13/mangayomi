import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/widgets/custom_seekbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import '../../support/test_app.dart';

/// Answers each place asked for only when told to.
class _Camera implements ScrubCamera {
  _Camera(this.media);

  final Media media;
  final asked = <Duration>[];
  Completer<Uint8List?>? _shot;
  bool closed = false;

  @override
  Future<Uint8List?> shot(Duration at) {
    asked.add(at);
    return (_shot = Completer()).future;
  }

  void answer() => _shot!.complete(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
      'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
    ),
  );

  @override
  Future<void> close() async => closed = true;
}

class _Player extends Fake implements Player {
  @override
  final state = const PlayerState(duration: Duration(minutes: 20));

  @override
  final PlayerStream stream = _Stream();
}

class _Stream extends Fake implements PlayerStream {
  @override
  final Stream<Duration> position = const Stream.empty();

  @override
  final Stream<Duration> duration = const Stream.empty();

  @override
  final Stream<Duration> buffer = const Stream.empty();
}

void main() {
  late List<_Camera> cameras;
  late String video;
  late ScrubPreview preview;

  setUp(() {
    cameras = [];
    video = 'https://host/one.m3u8';
    preview = ScrubPreview(
      () => (Media(video), 16 / 9),
      camera: (media, _) {
        final camera = _Camera(media);
        cameras.add(camera);
        return camera;
      },
    );
  });

  Duration at(int seconds) => Duration(seconds: seconds);
  const moment = Duration(milliseconds: 300);

  test('a picture keeps the video'
      's shape, upright or sideways', () {
    String size(double aspect) => MpvScrubCamera.smallPicture(aspect);
    expect(size(16 / 9), 'format=w=320:h=180:dw=320:dh=180:convert=yes');
    expect(size(4 / 3), startsWith('format=w=320:h=240:'));
    expect(size(9 / 16), startsWith('format=w=180:h=320:'));
  });

  testWidgets('a tap on the bar makes no camera', (tester) async {
    preview.show(at(10));
    await tester.pump(const Duration(milliseconds: 80));
    preview.end();
    await tester.pump(const Duration(seconds: 6));
    expect(cameras, isEmpty);
    preview.dispose();
  });

  testWidgets('takes the newest place asked for, and closes later', (
    tester,
  ) async {
    preview.show(at(10));
    await tester.pump(moment);
    expect(cameras.single.asked, [at(10)]);

    // Moved on twice while the first is on its way.
    preview.show(at(20));
    preview.show(at(30));
    cameras.single.answer();
    await tester.pump(moment);
    expect(preview.picture.value, isNotNull);
    expect(cameras.single.asked, [at(10), at(30)]);

    preview.end();
    expect(preview.picture.value, isNull);
    // What was still on its way is not shown.
    cameras.single.answer();
    await tester.pump(moment);
    expect(preview.picture.value, isNull);

    await tester.pump(const Duration(seconds: 2));
    expect(cameras.single.closed, isFalse);
    await tester.pump(const Duration(seconds: 4));
    expect(cameras.single.closed, isTrue);
    preview.dispose();
  });

  testWidgets('another video gets a camera of its own', (tester) async {
    preview.show(at(10));
    await tester.pump(moment);
    cameras.single.answer();
    await tester.pump(moment);
    video = 'https://host/two.m3u8';
    preview.show(at(12));
    await tester.pump(moment);
    expect(cameras.first.closed, isTrue);
    expect(cameras.last.media.uri, video);
    cameras.last.answer();
    preview.end();
    preview.dispose();
    await tester.pump(const Duration(seconds: 1));
    expect(cameras.last.closed, isTrue);
  });

  testWidgets('a swipe over the video that ends takes the picture along', (
    tester,
  ) async {
    final player = _Player();
    final marks = ValueNotifier(const <(String, int)>[]);
    addTearDown(marks.dispose);
    Duration? swipedTo = at(10);
    late StateSetter swipe;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: preview.picture,
                builder: (_, picture, _) =>
                    Text(picture == null ? 'nothing' : 'a picture'),
              ),
              StatefulBuilder(
                builder: (_, setState) {
                  swipe = setState;
                  return CustomSeekBar(
                    player: player,
                    chapterMarks: marks,
                    preview: preview,
                    delta: swipedTo,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(moment);
    cameras.single.answer();
    await tester.pump(moment);
    expect(find.text('a picture'), findsOneWidget);

    swipe(() => swipedTo = null);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(find.text('nothing'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    preview.dispose();
  });
}
