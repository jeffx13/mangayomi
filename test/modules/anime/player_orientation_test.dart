import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/anime/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/rotation_lock.dart';
import 'package:material_ui/material_ui.dart';

/// An iPhone as far as turning goes: how it is held, its rotation lock, and
/// the way iOS then stands the screen within what the app allows.
class _IPhone {
  _IPhone(this.tester) {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = _upright;
    addTearDown(tester.view.reset);
    _messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        _allowed = (call.arguments as List).cast<String>();
        _turnScreen();
      }
      return null;
    });
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'start') _report();
      return call.method == 'held' ? _held : null;
    });
  }

  static const _upright = Size(1179, 2556);
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.device_orientation',
  );

  final WidgetTester tester;
  bool sideways = false, lock = false, away = false;
  List<String> _allowed = const [];

  /// Each way the screen stood, true for landscape.
  final screens = [false];

  bool get landscape => screens.last;

  TestDefaultBinaryMessenger get _messenger =>
      tester.binding.defaultBinaryMessenger;

  String get _held => sideways ? 'landscape' : 'portrait';

  void _report() => unawaited(
    _messenger.handlePlatformMessage(
      _channel.name,
      const StandardMethodCodec().encodeMethodCall(MethodCall('held', _held)),
      (_) {},
    ),
  );

  /// The app hears of the turn when it is half done.
  void _turnScreen() => Timer(const Duration(milliseconds: 200), () {
    if (away) return;
    bool allows(bool landscape) =>
        _allowed.isEmpty ||
        _allowed.any((o) => o.contains('landscape') == landscape);
    final wanted = sideways && !lock;
    final stands = allows(wanted) ? wanted : !wanted;
    if (stands == landscape) return;
    screens.add(stands);
    tester.view.physicalSize = stands ? _upright.flipped : _upright;
  });

  Future<void> turn({required bool sideways}) async {
    this.sideways = sideways;
    if (!away) {
      _report();
      _turnScreen();
    }
    await settle();
  }

  Future<void> controlCenter({bool? lock}) async {
    _app(AppLifecycleState.inactive);
    this.lock = lock ?? this.lock;
    await _back();
  }

  Future<void> leaveApp() async {
    away = true;
    _app(AppLifecycleState.inactive);
    _app(AppLifecycleState.hidden);
    _app(AppLifecycleState.paused);
    await settle();
  }

  Future<void> openApp() async {
    away = false;
    _app(AppLifecycleState.hidden);
    _app(AppLifecycleState.inactive);
    await _back();
  }

  Future<void> _back() async {
    _report();
    _app(AppLifecycleState.resumed);
    _turnScreen();
    await settle();
  }

  void _app(AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  Future<void> settle() async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  }
}

class _Player extends ConsumerStatefulWidget {
  const _Player({super.key, this.fullscreen = false});

  final bool fullscreen;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player>
    with AnimePlayerOrientationMixin {
  @override
  final orientationLocked = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    startOrientation(widget.fullscreen);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(fullscreenProvider.notifier).state = widget.fullscreen,
    );
  }

  @override
  void dispose() {
    stopOrientation();
    orientationLocked.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fullscreen = ref.watch(fullscreenProvider);
    return Column(
      children: [
        TextButton(
          onPressed: () => toggleFullscreenOnPhone(fullscreen),
          child: const Text('pill'),
        ),
        TextButton(
          onPressed: () => orientationLocked.value = !orientationLocked.value,
          child: const Text('padlock'),
        ),
        Text(fullscreen ? 'fullscreen' : 'page'),
      ],
    );
  }
}

/// A test that ends with the player closed, when the screen is the app's
/// again.
void _journey(String name, Future<void> Function(WidgetTester tester) run) =>
    testWidgets(name, (tester) async {
      await run(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

void main() {
  Future<_IPhone> start(
    WidgetTester tester, {
    bool lock = false,
    bool sideways = false,
    bool fullscreen = false,
  }) async {
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    final phone = _IPhone(tester)
      ..lock = lock
      ..sideways = sideways;
    RotationLock.start();
    addTearDown(RotationLock.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forceLandscapePlayerStateProvider.overrideWithBuild((_, _) => false),
        ],
        child: MaterialApp(home: _Player(fullscreen: fullscreen)),
      ),
    );
    await phone.settle();
    return phone;
  }

  Future<void> tap(_IPhone phone, String button) async {
    await phone.tester.tap(find.text(button));
    await phone.settle();
  }

  void expectShown(_IPhone phone, {required bool fullscreen}) {
    expect(
      find.text(fullscreen ? 'fullscreen' : 'page'),
      findsOneWidget,
      reason: 'the screen stood: ${phone.screens}',
    );
    expect(phone.landscape, fullscreen);
  }

  group('with the rotation lock off, the video turns with the phone', () {
    _journey('by itself', (tester) async {
      final phone = await start(tester);
      await phone.turn(sideways: true);
      expectShown(phone, fullscreen: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
      expect(phone.screens, [false, true, false]);
    });

    _journey('after the fullscreen pill', (tester) async {
      final phone = await start(tester);
      await tap(phone, 'pill');
      expectShown(phone, fullscreen: true);
      await phone.turn(sideways: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
      expect(phone.screens, [false, true, false]);
    });

    _journey('when it opened in fullscreen', (tester) async {
      final phone = await start(tester, fullscreen: true);
      await phone.turn(sideways: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
    });

    _journey('after a look at Control Center', (tester) async {
      final phone = await start(tester);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      await phone.controlCenter();
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
    });

    _journey('after time in another app', (tester) async {
      final phone = await start(tester);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      await phone.leaveApp();
      await phone.openApp();
      expectShown(phone, fullscreen: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
    });

    _journey('while it was in another app', (tester) async {
      final phone = await start(tester);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      await phone.leaveApp();
      await phone.turn(sideways: false);
      await phone.openApp();
      expectShown(phone, fullscreen: false);
    });

    _journey('in a player opened from the last one', (tester) async {
      final phone = await start(tester);
      await phone.turn(sideways: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forceLandscapePlayerStateProvider.overrideWithBuild(
              (_, _) => false,
            ),
          ],
          child: const MaterialApp(
            home: _Player(key: ValueKey('next'), fullscreen: true),
          ),
        ),
      );
      await phone.settle();
      expectShown(phone, fullscreen: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
    });

    _journey('once it is switched off in Control Center', (tester) async {
      final phone = await start(tester, lock: true);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      await phone.controlCenter(lock: false);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: false);
    });
  });

  group('with the rotation lock on, fullscreen stays', () {
    _journey('when lying down', (tester) async {
      final phone = await start(tester, lock: true);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      expectShown(phone, fullscreen: true);
      final shown = phone.screens.length;
      for (final sideways in [false, true, false]) {
        await phone.turn(sideways: sideways);
        expectShown(phone, fullscreen: true);
      }
      expect(phone.screens, hasLength(shown), reason: 'the lock is known');
    });

    _journey('when it was locked there', (tester) async {
      final phone = await start(tester);
      await tap(phone, 'pill');
      await phone.turn(sideways: true);
      await phone.controlCenter(lock: true);
      expectShown(phone, fullscreen: true);
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: true);
    });

    _journey('without a flicker when the phone lay sideways before', (
      tester,
    ) async {
      final phone = await start(tester, lock: true, sideways: true);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1100)),
      );
      await tap(phone, 'pill');
      await phone.turn(sideways: false);
      expectShown(phone, fullscreen: true);
      expect(phone.screens, [false, true]);
    });
  });

  _journey('fullscreen taken back after a turn ended it stays', (tester) async {
    final phone = await start(tester);
    await phone.turn(sideways: true);
    // Locked where nothing shows it, on the way down.
    phone.lock = true;
    await phone.turn(sideways: false);
    await tap(phone, 'pill');
    expectShown(phone, fullscreen: true);
    await phone.turn(sideways: true);
    await phone.turn(sideways: false);
    expectShown(phone, fullscreen: true);
    expect(phone.screens, [false, true, false, true]);
  });

  _journey('the pill stands the video up until the next turn', (tester) async {
    final phone = await start(tester);
    await phone.turn(sideways: true);
    await tap(phone, 'pill');
    expectShown(phone, fullscreen: false);
    await phone.turn(sideways: false);
    await phone.turn(sideways: true);
    expectShown(phone, fullscreen: true);
  });

  _journey('the padlock keeps the screen, then follows the phone', (
    tester,
  ) async {
    final phone = await start(tester);
    await phone.turn(sideways: true);
    await tap(phone, 'padlock');
    await phone.turn(sideways: false);
    expectShown(phone, fullscreen: true);
    await tap(phone, 'padlock');
    expectShown(phone, fullscreen: false);
  });
}
