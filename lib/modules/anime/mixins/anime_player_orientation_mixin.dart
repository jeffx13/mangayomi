import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/utils/phone_orientation.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_state_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';

/// Which way the player's screen turns on a phone. Fullscreen there is
/// landscape only, which iOS's portrait lock cannot undo; on iOS the player
/// follows the phone itself into fullscreen and back, and the padlock holds
/// the screen the way it is.
mixin AnimePlayerOrientationMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  /// The player's padlock.
  ValueNotifier<bool> get orientationLocked;

  static const _landscapeOnly = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const _anyOrientation = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// The last way iOS said the phone is held, true for sideways; null until
  /// it says, so a first report that only describes how the phone already
  /// was never takes the player out of landscape.
  bool? _heldSideways;

  /// How the phone was held as the controls were locked.
  bool? _sidewaysWhenLocked;

  /// After the fullscreen pill leaves landscape on iOS, the screen stays
  /// upright until the phone is next turned, though it may be sideways.
  bool _holdingPortrait = false;

  bool get screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    return size != null && size.width > size.height;
  }

  /// Starts in landscape or not, then follows the phone (on iOS) and the
  /// padlock.
  void startOrientation(bool landscape) {
    _setOrientation(landscape);
    if (Platform.isIOS) PhoneOrientation.listen(this, _onPhoneTurned);
    orientationLocked.addListener(_pinOrientationWhileLocked);
  }

  /// Replaced by another episode's player, which owns the orientation by
  /// now, this one leaves it; left for good, the app turns freely again.
  void stopOrientation() {
    PhoneOrientation.cancel(this);
    if (!ReaderChapterNavigation.isNavigatingToChapter) {
      SystemChrome.setPreferredOrientations(_anyOrientation);
    }
  }

  /// The fullscreen pill. On iOS leaving fullscreen turns the screen upright
  /// even with the phone held sideways, until the phone is next turned.
  void toggleFullscreenOnPhone(bool isFullscreen) {
    _holdingPortrait = isFullscreen && Platform.isIOS;
    _setFullscreenOnPhone(!isFullscreen);
  }

  void _setOrientation(bool landscape) {
    SystemChrome.setPreferredOrientations(
      landscape
          ? _landscapeOnly
          : _holdingPortrait
          ? const [DeviceOrientation.portraitUp]
          : _anyOrientation,
    );
  }

  void _setFullscreenOnPhone(bool fullscreen) {
    ref.read(fullscreenProvider.notifier).state = fullscreen;
    _setOrientation(fullscreen);
  }

  /// Turned sideways, the player goes into landscape-only fullscreen;
  /// turned upright again, it comes out. Not while the controls are locked
  /// or Force landscape holds it.
  void _onPhoneTurned(bool sideways) {
    final wasSideways = _heldSideways;
    _heldSideways = sideways;
    if (!mounted ||
        orientationLocked.value ||
        ref.read(forceLandscapePlayerStateProvider)) {
      return;
    }
    final fullscreen = ref.read(fullscreenProvider);
    if (sideways) {
      _holdingPortrait = false;
      if (!fullscreen) _setFullscreenOnPhone(true);
    } else if (_holdingPortrait || (fullscreen && wasSideways == true)) {
      _holdingPortrait = false;
      _setFullscreenOnPhone(false);
    }
  }

  /// The padlock holds the screen the way it is: neither turning the phone
  /// nor the system rotates it while the controls are locked.
  void _pinOrientationWhileLocked() {
    if (!mounted) return;
    if (orientationLocked.value) {
      _sidewaysWhenLocked = _heldSideways;
      SystemChrome.setPreferredOrientations(
        screenIsLandscape
            ? _landscapeOnly
            : const [DeviceOrientation.portraitUp],
      );
      return;
    }
    // Turned while locked: unlocked, the player does as the turn would have,
    // rather than let the screen rotate under controls of the other mode.
    final sideways = _heldSideways;
    final force = ref.read(forceLandscapePlayerStateProvider);
    if (!force && sideways == true && _sidewaysWhenLocked != true) {
      _holdingPortrait = false;
      _setFullscreenOnPhone(true);
    } else if (!force && sideways == false && _sidewaysWhenLocked == true) {
      _holdingPortrait = false;
      _setFullscreenOnPhone(false);
    } else {
      _setOrientation(ref.read(fullscreenProvider));
    }
  }
}
