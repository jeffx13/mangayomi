import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/player_shortcuts.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/modules/player/widgets/desktop_volume_button.dart';
import 'package:mangayomi/modules/player/widgets/indicator_builder.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';

/// The volume as the wheel and the keys change it, shown in a card for a
/// moment.
class DesktopVolume {
  DesktopVolume(this._player);

  final Player _player;
  final _value = ValueNotifier(0.0);
  final _shown = ValueNotifier(false);
  Timer? _timer;

  void change(double delta) {
    final volume = (_player.state.volume + delta).clamp(0.0, 100.0);
    _player.setVolume(volume);
    _show(volume);
  }

  void mute() => _show(toggleMute(_player));

  void _show(double volume) {
    _value.value = (volume / 100.0).clamp(0.0, 1.0);
    _shown.value = true;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      _shown.value = false;
    });
  }

  Widget indicator(Duration fade) => IgnorePointer(
    child: ValueListenableBuilder<bool>(
      valueListenable: _shown,
      builder: (context, shown, child) => AnimatedOpacity(
        curve: Curves.easeInOut,
        opacity: shown ? 1.0 : 0.0,
        duration: fade,
        child: MediaIndicatorBuilder(value: _value, isVolumeIndicator: true),
      ),
    ),
  );

  void dispose() {
    _timer?.cancel();
    _value.dispose();
    _shown.dispose();
  }
}

/// The viewer's shortcuts, and the fixed media, frame, list and shader keys.
class DesktopPlayerKeys {
  DesktopPlayerKeys(
    this._player, {
    required this.volume,
    required this.skipIntroLength,
    required this.previousEpisode,
    required this.nextEpisode,
    required this.chapters,
    required this.fullScreen,
  });

  final Player _player;
  final DesktopVolume volume;

  /// The length the skip-intro key skips, read when it is pressed.
  final int Function() skipIntroLength;
  final VoidCallback previousEpisode;
  final VoidCallback nextEpisode;

  /// Those of a sound-only file, for the media keys.
  final ChapterSteps? Function() chapters;

  /// Turns the full screen over, or sets it to [value].
  final void Function({bool? value}) fullScreen;

  /// Ctrl and a digit, from 0 on.
  static const _shaders = [
    'clear_anime',
    'set_anime_a',
    'set_anime_b',
    'set_anime_c',
    'set_anime_aa',
    'set_anime_bb',
    'set_anime_ca',
  ];
  static const _digits = [
    LogicalKeyboardKey.digit0,
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
  ];

  // Presses close together add up in one label ("+15 s"), as on YouTube.
  int _seekTotal = 0;
  Timer? _seekTimer;

  /// Seeks [seconds] from the keyboard, and says so over the video: the
  /// controls stay hidden, so the label is the only sign of it.
  void _seek(BuildContext context, int seconds) {
    final duration = _player.state.duration;
    final target = clampedSeekTarget(
      _player.state.position,
      Duration(seconds: seconds),
      duration,
    );
    _player.seek(target);

    _seekTotal += seconds;
    _seekTimer?.cancel();
    _seekTimer = Timer(const Duration(seconds: 1), () => _seekTotal = 0);
    final total = _seekTotal;
    final label =
        '${total < 0 ? '−' : '+'}${context.l10n.seconds_short(total.abs())}'
        '  ·  ${target.label(reference: duration)}';
    BotToast.showCustomText(
      onlyOne: true,
      align: const Alignment(0, 0.6),
      duration: const Duration(seconds: 1),
      toastBuilder: (_) => ShioriOverlayLabel(label),
    );
  }

  /// One frame on or back; mpv pauses on it.
  void _frameStep({required bool forward}) {
    final platform = _player.platform;
    if (platform is! NativePlayer) return;
    platform.command([forward ? 'frame-step' : 'frame-back-step']);
  }

  /// [shaders] is whether the mpv config, which their keys need, is on.
  Map<ShortcutActivator, VoidCallback> bindings(
    BuildContext context, {
    required KeyBindings keys,
    required bool shaders,
    ValueChanged<int>? stepLine,
  }) {
    // A sound-only file's chapters come before its files, on every key.
    void nextStep() {
      if (!(chapters()?.go(next: true) ?? false)) nextEpisode();
    }

    void previousStep() {
      if (!(chapters()?.go(next: false) ?? false)) previousEpisode();
    }

    final actions = <PlayerShortcut, VoidCallback>{
      PlayerShortcut.playPause: _player.playOrPause,
      PlayerShortcut.seekBackShort: () =>
          _seek(context, -playerShortSeekSeconds),
      PlayerShortcut.seekForwardShort: () =>
          _seek(context, playerShortSeekSeconds),
      PlayerShortcut.seekBackLong: () => _seek(context, -playerLongSeekSeconds),
      PlayerShortcut.seekForwardLong: () =>
          _seek(context, playerLongSeekSeconds),
      PlayerShortcut.skipIntro: () => _seek(context, skipIntroLength()),
      PlayerShortcut.volumeUp: () => volume.change(5.0),
      PlayerShortcut.volumeDown: () => volume.change(-5.0),
      PlayerShortcut.mute: volume.mute,
      PlayerShortcut.previousEpisode: previousStep,
      PlayerShortcut.nextEpisode: nextStep,
      PlayerShortcut.fullScreen: fullScreen,
      PlayerShortcut.exitFullScreen: () => fullScreen(value: false),
      if (stepLine != null) ...{
        PlayerShortcut.lineBack: () => stepLine(-1),
        PlayerShortcut.lineAgain: () => stepLine(0),
        PlayerShortcut.lineNext: () => stepLine(1),
      },
    };
    void showShortcuts() => showPlayerShortcuts(
      context,
      skipIntroSeconds: skipIntroLength(),
      shaders: shaders,
      lines: stepLine != null,
      sound: chapters()?.soundOnly() ?? false,
      bindings: keys,
    );
    return {
      const SingleActivator(LogicalKeyboardKey.mediaPlay): _player.play,
      const SingleActivator(LogicalKeyboardKey.mediaPause): _player.pause,
      const SingleActivator(LogicalKeyboardKey.mediaPlayPause):
          _player.playOrPause,
      const SingleActivator(LogicalKeyboardKey.mediaTrackNext): nextStep,
      const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious):
          previousStep,
      for (final MapEntry(key: shortcut, value: action) in actions.entries)
        for (final combo in keys[shortcut]!) combo.activator: action,
      // By character rather than by key, so they hold on any layout (the
      // question mark is Shift+, on AZERTY).
      const CharacterActivator(','): () => _frameStep(forward: false),
      const CharacterActivator('.'): () => _frameStep(forward: true),
      const CharacterActivator('?'): showShortcuts,
      const SingleActivator(LogicalKeyboardKey.f1): showShortcuts,
      for (final (digit, shader) in _shaders.indexed)
        SingleActivator(_digits[digit], control: true): () {
          (_player.platform as NativePlayer).command([
            'script-message',
            shader,
          ]);
        },
    };
  }

  void dispose() => _seekTimer?.cancel();
}
