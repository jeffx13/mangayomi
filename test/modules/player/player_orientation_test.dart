import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/phone_orientation.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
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
        final asked = (call.arguments as List).cast<String>();
        if (asked.isNotEmpty) {
          _refused = _allowed.isNotEmpty && !asked.any(_allowed.contains);
        }
        _allowed = asked;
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

  /// Lying flat: it can't say how it is held, and leaves the screen as it is.
  bool flat = false;

  /// The landscape side it is held to, and the one the screen stands in.
  String held = 'landscapeRight';
  String? side;
  List<String> _allowed = const [];

  /// Flutter asks for a side before it allows it. iOS refuses one that is not
  /// allowed yet; the screen turns all the same, but once free turns back.
  bool _refused = false;

  /// Each way the screen stood, true for landscape.
  final screens = [false];

  bool get landscape => screens.last;

  TestDefaultBinaryMessenger get _messenger =>
      tester.binding.defaultBinaryMessenger;

  String get _held => sideways ? held : 'portrait';

  void _report() {
    if (flat) return;
    unawaited(
      _messenger.handlePlatformMessage(
        _channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall('held', _held)),
        (_) {},
      ),
    );
  }

  /// The app hears of the turn when it is half done.
  void _turnScreen() => Timer(const Duration(milliseconds: 200), () {
    if (away) return;
    bool allows(bool landscape) =>
        _allowed.isEmpty ||
        _allowed.any((o) => o.contains('landscape') == landscape);
    final back = _refused && _allowed.isEmpty;
    final wanted = flat ? landscape != back : sideways && !lock;
    final stands = allows(wanted) ? wanted : !wanted;
    if (stands) {
      final sides = [
        for (final o in _allowed)
          if (o.contains('landscape')) o.split('.').last,
      ];
      // Allowed both, iOS follows the phone, but not under its lock.
      side = sides.length == 1
          ? sides.single
          : lock
          ? side ?? 'landscapeLeft'
          : held;
    }
    if (stands == landscape) return;
    screens.add(stands);
    tester.view.physicalSize = stands ? _upright.flipped : _upright;
  });

  Future<void> turn({required bool sideways, String? to}) async {
    this.sideways = sideways;
    held = to ?? held;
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
  const _Player({super.key, this.fullscreen = false, this.padlock});

  final bool fullscreen;

  /// The app's, where players share it.
  final ValueNotifier<bool>? padlock;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player>
    with AnimePlayerOrientationMixin {
  @override
  late final orientationLocked = widget.padlock ?? ValueNotifier(false);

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
    if (widget.padlock == null) orientationLocked.dispose();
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
      await tester.pump(const Duration(seconds: 2));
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
    PhoneOrientation.side = null;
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

  testWidgets('left sideways on a phone that lies flat, the app stands up and '
      'turns with the phone again', (tester) async {
    final phone = await start(tester)
      ..flat = true;
    await tester.tap(find.text('pill'));
    await phone.settle();
    expect(phone.landscape, isTrue);

    await tester.pumpWidget(const SizedBox());
    await phone.settle();
    expect(phone.landscape, isFalse);

    phone.flat = false;
    await phone.turn(sideways: true);
    expect(phone.landscape, isTrue);
  });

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

  _journey('the next episode keeps the padlock shut', (tester) async {
    final phone = await start(tester);
    final padlock = ValueNotifier(false);
    addTearDown(padlock.dispose);
    Future<void> episode(String name) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forceLandscapePlayerStateProvider.overrideWithBuild(
              (_, _) => false,
            ),
          ],
          child: MaterialApp(
            home: _Player(key: ValueKey(name), padlock: padlock),
          ),
        ),
      );
      await phone.settle();
    }

    await episode('first');
    await tap(phone, 'padlock');
    ReaderChapterNavigation.markNavigatingToChapter();
    addTearDown(ReaderChapterNavigation.reset);
    await episode('next');
    await phone.turn(sideways: true);
    expectShown(phone, fullscreen: false);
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

  _journey('the pill turns to the side the phone is held to, under the lock '
      'too, and turns over with it', (tester) async {
    final phone = await start(tester, lock: true);
    await phone.turn(sideways: true, to: 'landscapeRight');
    await tap(phone, 'pill');
    expectShown(phone, fullscreen: true);
    expect(phone.side, 'landscapeRight');

    await phone.turn(sideways: true, to: 'landscapeLeft');
    expect(phone.side, 'landscapeLeft');
    // Laid flat or stood up, the side last held stays.
    await phone.turn(sideways: false);
    expect(phone.side, 'landscapeLeft');
    await phone.turn(sideways: true, to: 'landscapeRight');
    expect(phone.side, 'landscapeRight');

    // Locked, it stays as it is.
    await tap(phone, 'padlock');
    await phone.turn(sideways: true, to: 'landscapeLeft');
    expect(phone.side, 'landscapeRight');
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
