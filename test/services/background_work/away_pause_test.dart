import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/background_work/away_pause.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/platform_utils.dart';

void main() {
  testWidgets('what plays keeps the rest going while the app is away', (
    tester,
  ) async {
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.now_playing'),
      (_) async => null,
    );
    final player = Object();
    NowPlaying.claim(player, (_, _) {});
    void play(double rate) => NowPlaying.update(
      player,
      title: '',
      position: Duration.zero,
      rate: rate,
      commands: const {},
    );
    var running = true;
    final away = AwayPause(
      pause: () => running = false,
      resume: () => running = true,
    );
    addTearDown(away.dispose);
    Future<void> wait(int seconds) => tester.pump(Duration(seconds: seconds));

    // With nothing playing: paused after 20 seconds, on again on return.
    away.leave();
    await wait(19);
    expect(running, isTrue);
    await wait(1);
    expect(running, isFalse);
    away.comeBack();
    expect(running, isTrue);

    // Back in time, nothing happens.
    away.leave();
    await wait(10);
    away.comeBack();
    await wait(60);
    expect(running, isTrue);

    // A video plays on: paused once it stops, on again with the next one.
    play(1);
    away.leave();
    await wait(3600);
    expect(running, isTrue);
    play(0);
    await wait(10);
    play(1.5);
    await wait(3600);
    expect(running, isTrue);
    play(0);
    await wait(20);
    expect(running, isFalse);
    play(1);
    expect(running, isTrue);
    // Its player closed counts as stopped.
    NowPlaying.release(player);
    await wait(20);
    expect(running, isFalse);
    away.comeBack();
    expect(running, isTrue);
  });

  testWidgets('counts again when what kept the work going ends', (
    tester,
  ) async {
    var covered = true;
    var running = true;
    final away = AwayPause(
      pause: () {
        if (!covered) running = false;
      },
      resume: () => running = true,
    );
    addTearDown(away.dispose);
    Future<void> wait(int seconds) => tester.pump(Duration(seconds: seconds));

    // Nothing to do while the app is here.
    away.recheck();
    await wait(60);
    away.leave();
    await wait(60);
    expect(running, isTrue);

    covered = false;
    away.recheck();
    await wait(19);
    expect(running, isTrue);
    await wait(1);
    expect(running, isFalse);
    away.comeBack();
    expect(running, isTrue);
  });
}
