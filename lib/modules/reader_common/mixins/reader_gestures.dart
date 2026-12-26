import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/widgets/keyboard_shortcuts_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The keys as the list of shortcuts shows them; without [zoom] for novels.
List<(ReaderShortcut, List<String>)> readerShortcutKeys({
  bool isReverseHorizontal = false,
  bool zoom = true,
  KeyBindings bindings = defaultKeyBindings,
}) {
  List<String> keys(ReaderShortcut shortcut) => [
    for (final label in keyLabels(bindings[shortcut]!))
      isReverseHorizontal ? _swapArrows(label) : label,
  ];
  return [
    for (final shortcut in ReaderShortcut.values)
      if (shortcut == ReaderShortcut.showShortcuts)
        (shortcut, ['?', 'F1'])
      else if (zoom || !_zoomShortcuts.contains(shortcut))
        (shortcut, keys(shortcut)),
  ];
}

const _zoomShortcuts = {
  ReaderShortcut.zoomIn,
  ReaderShortcut.zoomOut,
  ReaderShortcut.zoomReset,
};

String _swapArrows(String label) => switch (label) {
  '←' => '→',
  '→' => '←',
  _ => label,
};

String readerShortcutLabel(ReaderShortcut shortcut, AppLocalizations l10n) =>
    switch (shortcut) {
      ReaderShortcut.previousPage => l10n.shortcut_previous_page,
      ReaderShortcut.nextPage => l10n.shortcut_next_page,
      ReaderShortcut.previousChapter => l10n.previous_chapter,
      ReaderShortcut.nextChapter => l10n.next_chapter,
      ReaderShortcut.toggleBars => l10n.shortcut_toggle_bars,
      ReaderShortcut.fullScreen => l10n.fullscreen,
      ReaderShortcut.zoomIn => l10n.shortcut_zoom_in,
      ReaderShortcut.zoomOut => l10n.shortcut_zoom_out,
      ReaderShortcut.zoomReset => l10n.shortcut_zoom_reset,
      ReaderShortcut.leave => l10n.shortcut_leave,
      ReaderShortcut.showShortcuts => l10n.shortcut_show,
    };

/// The keyboard shortcuts of the readers.
class ReaderKeyboardHandler {
  final VoidCallback? onEscape;
  final VoidCallback? onFullScreen;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final VoidCallback? onNextChapter;
  final VoidCallback? onPreviousChapter;
  final VoidCallback? onToggleUI;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onZoomReset;
  final VoidCallback? onShowShortcuts;
  final KeyBindings bindings;

  const ReaderKeyboardHandler({
    this.onEscape,
    this.onFullScreen,
    this.onPreviousPage,
    this.onNextPage,
    this.onNextChapter,
    this.onPreviousChapter,
    this.onToggleUI,
    this.onZoomIn,
    this.onZoomOut,
    this.onZoomReset,
    this.onShowShortcuts,
    this.bindings = defaultKeyBindings,
    this.barsShown = false,
  });

  /// Whether the bars are up, for a remote to move about in.
  final bool barsShown;

  /// Runs [action] when it is set; the key counts as handled only then.
  bool _run(VoidCallback? action) {
    if (action == null) return false;
    action();
    return true;
  }

  bool handleKeyEvent(KeyEvent event, {bool isReverseHorizontal = false}) {
    if (event is! KeyDownEvent) return false;
    var key = event.logicalKey;
    if (key == LogicalKeyboardKey.question ||
        key == LogicalKeyboardKey.slash ||
        key == LogicalKeyboardKey.f1) {
      return _run(onShowShortcuts);
    }
    // Right to left, the horizontal arrows turn the other way.
    if (isReverseHorizontal) {
      key = switch (key) {
        LogicalKeyboardKey.arrowLeft => LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight => LogicalKeyboardKey.arrowLeft,
        _ => key,
      };
    }
    // As held first, then the key alone, so a stray modifier still works; not Alt.
    final pressed = KeyCombo.pressed(key);
    final shortcut =
        shortcutFor(bindings, pressed, sameKindAs: ReaderShortcut.leave) ??
        (pressed.alt
            ? null
            : shortcutFor(
                bindings,
                KeyCombo(key),
                sameKindAs: ReaderShortcut.leave,
              ));
    return _run(switch (shortcut) {
      ReaderShortcut.previousPage => onPreviousPage,
      ReaderShortcut.nextPage => onNextPage,
      ReaderShortcut.previousChapter => onPreviousChapter,
      ReaderShortcut.nextChapter => onNextChapter,
      ReaderShortcut.toggleBars => onToggleUI,
      ReaderShortcut.fullScreen => onFullScreen,
      ReaderShortcut.zoomIn => onZoomIn,
      ReaderShortcut.zoomOut => onZoomOut,
      ReaderShortcut.zoomReset => onZoomReset,
      ReaderShortcut.leave => onEscape,
      _ => null,
    });
  }

  static final _ok = {
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.gameButtonA,
    LogicalKeyboardKey.contextMenu,
  };

  /// A TV remote: OK on the page brings the bars and moves onto them, and
  /// while something there is picked its keys are its own. Null leaves the key
  /// to the shortcuts.
  KeyEventResult? _remote(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final back =
        key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.goBack;
    if (!node.hasPrimaryFocus) {
      return barsShown && !back ? KeyEventResult.ignored : null;
    }
    if (!_ok.contains(key)) return null;
    if (event is KeyDownEvent) {
      onToggleUI!();
      if (!barsShown) {
        _ontoBars(node, frames: 3);
      }
    }
    return KeyEventResult.handled;
  }

  /// Picks the first control of the bars once they are built.
  static void _ontoBars(FocusNode node, {required int frames}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final first = node.traversalDescendants.firstOrNull;
      if (first != null) return first.requestFocus();
      if (frames > 1 && node.hasPrimaryFocus) {
        _ontoBars(node, frames: frames - 1);
        WidgetsBinding.instance.scheduleFrame();
      }
    });
  }

  Widget wrapWithKeyboardListener({
    required Widget child,
    bool isReverseHorizontal = false,
    FocusNode? focusNode,
  }) {
    return Focus(
      autofocus: true,
      focusNode: focusNode,
      // Or an arrow from a bar's button lands back on the page under it.
      skipTraversal: isTv,
      // Used Esc and Alt+Left stop here; the rest go on, as a TV's arrows must.
      onKeyEvent: (node, event) {
        if (isTv && onToggleUI != null) {
          if (_remote(node, event) case final result?) return result;
        }
        final back =
            event.logicalKey == LogicalKeyboardKey.escape ||
            event.logicalKey == LogicalKeyboardKey.arrowLeft &&
                HardwareKeyboard.instance.isAltPressed;
        final used = handleKeyEvent(
          event,
          isReverseHorizontal: isReverseHorizontal,
        );
        return used && back ? KeyEventResult.handled : KeyEventResult.ignored;
      },
      child: child,
    );
  }
}

Future<void> showReaderShortcuts(
  BuildContext context, {
  bool isReverseHorizontal = false,
  bool zoom = true,
  KeyBindings bindings = defaultKeyBindings,
}) {
  final l10n = context.l10n;
  return showKeyboardShortcuts(context, [
    for (final (shortcut, keys) in readerShortcutKeys(
      isReverseHorizontal: isReverseHorizontal,
      zoom: zoom,
      bindings: bindings,
    ))
      (readerShortcutLabel(shortcut, l10n), keys),
    if (zoom)
      (l10n.shortcut_wheel_zoom, [isMacOS ? '⌘' : 'Ctrl', l10n.mouse_wheel]),
  ]);
}
