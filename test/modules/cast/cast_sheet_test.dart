import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';
import 'package:mangayomi/modules/cast/cast_sheet.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/chromecast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

class _Player implements CastHost {
  CastSource video = const CastSource(url: 'https://cdn.example/a.m3u8');

  var asked = 0;

  @override
  Future<CastSource> castSource() async {
    asked++;
    return video;
  }

  @override
  Duration get castFrom => Duration.zero;
  @override
  bool get castWasPlaying => true;
  @override
  double get castSpeed => 1;
  @override
  Future<void> castPauseHere() async {}
  @override
  void castAt(CastStatus status) {}
  @override
  void castFinished() {}
  @override
  void castSubtitlePicked(int? index) {}
  @override
  void castReturned(Duration at, {required bool play}) {}
  @override
  void castProblem(CastProblem problem) {}
}

void main() {
  const tv = CastDevice(id: '1', name: 'Living room', host: '192.0.2.1');
  late _Player player;
  late CastController cast;

  setUp(() {
    player = _Player();
    // A TV that never answers: nothing goes over the network.
    cast = CastController(
      player,
      connect: (device, {rejoin}) => Completer<ChromecastTarget>().future,
    );
  });
  tearDown(() => cast.dispose());

  Future<void> open(
    WidgetTester tester, {
    List<CastDevice> found = const [tv],
  }) async {
    await tester.pumpWidget(
      testApp(
        const Text('library'),
        theme: testTheme(brightness: Brightness.dark),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('player')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(
      showCastSheet(
        tester.element(find.text('player')),
        cast,
        find: () => Stream.value(found),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('choosing a TV closes the sheet and nothing else', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Living room'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(cast.phase, CastPhase.connecting);
    expect(find.byType(CastSheet), findsNothing);
    expect(find.text('player'), findsOneWidget);
  });

  testWidgets('a running cast keeps the subtitles it was given', (
    tester,
  ) async {
    unawaited(cast.start(tv));
    await open(tester);
    expect(player.asked, 1);
  });

  testWidgets('what no TV can play is said instead of the TVs', (tester) async {
    player.video = const CastSource(url: 'x', isTorrent: true);
    await open(tester);
    expect(find.text('Living room'), findsNothing);
    expect(find.textContaining('Torrents'), findsOneWidget);
  });

  testWidgets('an iPhone that finds no TV names Local Network', (tester) async {
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    await open(tester, found: const []);
    await tester.pump(const Duration(seconds: 6));
    expect(find.textContaining('Local Network'), findsOneWidget);
  });
}
