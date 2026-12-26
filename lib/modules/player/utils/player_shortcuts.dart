import 'package:flutter/widgets.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/widgets/keyboard_shortcuts_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The seconds the arrow keys seek; J and L seek [playerLongSeekSeconds].
const playerShortSeekSeconds = 5;
const playerLongSeekSeconds = 10;

/// The desktop's shortcuts in the order listed; the Anime4K keys only with
/// the mpv config on ([shaders]), those of a line only with Learning's line
/// buttons on ([lines]).
List<(PlayerShortcut, List<String>)> playerShortcutKeys({
  bool shaders = false,
  bool lines = true,
  KeyBindings bindings = defaultKeyBindings,
}) => [
  for (final shortcut in PlayerShortcut.values)
    if (!lines && _lineShortcuts.contains(shortcut))
      ...[]
    else if (_fixedKeys[shortcut] case final keys?) ...[
      if (shaders || !_shaderShortcuts.contains(shortcut)) (shortcut, keys),
    ] else
      (shortcut, keyLabels(bindings[shortcut]!)),
];

const _fixedKeys = {
  PlayerShortcut.previousFrame: [','],
  PlayerShortcut.nextFrame: ['.'],
  PlayerShortcut.shaders: ['Ctrl 1–6'],
  PlayerShortcut.shadersOff: ['Ctrl 0'],
  PlayerShortcut.showShortcuts: ['?', 'F1'],
};

const _lineShortcuts = {
  PlayerShortcut.lineBack,
  PlayerShortcut.lineAgain,
  PlayerShortcut.lineNext,
};

const _shaderShortcuts = {PlayerShortcut.shaders, PlayerShortcut.shadersOff};

String playerShortcutLabel(
  PlayerShortcut shortcut,
  AppLocalizations l10n, {
  required int skipIntroSeconds,
  bool sound = false,
}) => switch (shortcut) {
  PlayerShortcut.playPause => l10n.shortcut_play_pause,
  PlayerShortcut.seekBackShort => l10n.shortcut_seek_back(
    playerShortSeekSeconds,
  ),
  PlayerShortcut.seekForwardShort => l10n.shortcut_seek_forward(
    playerShortSeekSeconds,
  ),
  PlayerShortcut.seekBackLong => l10n.shortcut_seek_back(playerLongSeekSeconds),
  PlayerShortcut.seekForwardLong => l10n.shortcut_seek_forward(
    playerLongSeekSeconds,
  ),
  PlayerShortcut.skipIntro => l10n.shortcut_skip_intro(skipIntroSeconds),
  PlayerShortcut.previousFrame => l10n.shortcut_previous_frame,
  PlayerShortcut.nextFrame => l10n.shortcut_next_frame,
  PlayerShortcut.lineBack => l10n.learning_line_back,
  PlayerShortcut.lineAgain => l10n.learning_line_again,
  PlayerShortcut.lineNext => l10n.learning_line_next,
  PlayerShortcut.volumeUp => l10n.shortcut_volume_up,
  PlayerShortcut.volumeDown => l10n.shortcut_volume_down,
  PlayerShortcut.mute => l10n.shortcut_mute,
  PlayerShortcut.previousEpisode =>
    sound ? l10n.previous_file : l10n.previous_episode,
  PlayerShortcut.nextEpisode => sound ? l10n.next_file : l10n.next_episode,
  PlayerShortcut.fullScreen => l10n.fullscreen,
  PlayerShortcut.exitFullScreen => l10n.exit_fullscreen,
  PlayerShortcut.shaders => l10n.shortcut_shaders,
  PlayerShortcut.shadersOff => l10n.shortcut_shaders_off,
  PlayerShortcut.showShortcuts => l10n.shortcut_show,
};

/// Lists the desktop player's keyboard shortcuts in a dialog.
Future<void> showPlayerShortcuts(
  BuildContext context, {
  required int skipIntroSeconds,
  bool shaders = false,
  bool sound = false,
  bool lines = false,
  KeyBindings bindings = defaultKeyBindings,
}) {
  final l10n = context.l10n;
  return showKeyboardShortcuts(context, [
    for (final (shortcut, keys) in playerShortcutKeys(
      shaders: shaders,
      lines: lines,
      bindings: bindings,
    ))
      (
        playerShortcutLabel(
          shortcut,
          l10n,
          skipIntroSeconds: skipIntroSeconds,
          sound: sound,
        ),
        keys,
      ),
  ]);
}
