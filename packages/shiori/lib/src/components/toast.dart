import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../tokens.dart';
import 'loading.dart';

/// What a toast is telling the reader. Sets its icon and its tint.
enum ShioriToastTone { info, success, warning, error }

/// An action of a toast: "Undo", "View", "Solve".
@immutable
class ShioriToastAction {
  const ShioriToastAction(this.label, this.onPressed, {this.semanticLabel});

  final String label;
  final VoidCallback onPressed;

  /// What a screen reader says, when [label] alone is too terse out of
  /// context ("Solve" is "Solve the Cloudflare challenge").
  final String? semanticLabel;
}

/// Follows something under way: what it is, how far it is, and its way out.
/// Not read out as it changes: a screen reader would never stop.
class ShioriProgressToast extends StatelessWidget {
  const ShioriProgressToast({
    super.key,
    required this.title,
    required this.message,
    required this.value,
    required this.stop,
  });

  final String title;
  final String message;

  /// From 0 to 1, or null before the first step is done.
  final double? value;
  final ShioriToastAction stop;

  @override
  Widget build(BuildContext context) => _Standing(
    title: title,
    message: message,
    below: Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s8),
      child: ShioriProgressBar(
        value: value,
        height: ShioriSpace.s4,
        raised: true,
      ),
    ),
    buttons: [_ToastButton(stop)],
  );
}

/// Asks for something only a person can do, and stands until it is done or
/// turned down.
class ShioriAskToast extends StatelessWidget {
  const ShioriAskToast({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    required this.action,
    required this.onClose,
    required this.closeLabel,
  });

  final IconData icon;
  final String title;
  final String? message;
  final ShioriToastAction action;
  final VoidCallback onClose;
  final String closeLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    explicitChildNodes: true,
    child: _Standing(
      icon: icon,
      title: title,
      message: message,
      buttons: [
        _ToastButton(action),
        // No tooltip: the messages lie above the overlay that would hold it.
        IconButton(
          icon: Icon(
            Symbols.close_rounded,
            size: context.shiori.scaled(20),
            color: context.shiori.color.fgMuted,
            semanticLabel: closeLabel,
          ),
          onPressed: onClose,
        ),
      ],
    ),
  );
}

class _Standing extends StatelessWidget {
  const _Standing({
    this.icon,
    required this.title,
    required this.message,
    this.below,
    required this.buttons,
  });

  final IconData? icon;
  final String title;
  final String? message;
  final Widget? below;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    // Large text leaves no room beside it.
    final under = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final words = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon and words where a passing message has them.
        if (icon case final icon?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s12),
            child: Icon(icon, size: tokens.scaled(20), color: c.fg),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: tokens.text.row.copyWith(color: c.fg)),
              if (message case final message?)
                Text(
                  message,
                  // The line keeps still while it counts.
                  style: tokens.text.meta.copyWith(
                    color: c.fgMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ?below,
            ],
          ),
        ),
      ],
    );
    return _Surface(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ShioriSpace.s16,
          ShioriSpace.s12,
          ShioriSpace.s8,
          ShioriSpace.s12,
        ),
        child: under
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  words,
                  Row(mainAxisSize: MainAxisSize.min, children: buttons),
                ],
              )
            : Row(
                spacing: ShioriSpace.s8,
                children: [
                  Expanded(child: words),
                  ...buttons,
                ],
              ),
      ),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Material(
        color: c.ink3,
        elevation: 6,
        shadowColor: ShioriScrim.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          side: BorderSide(color: c.hairline),
        ),
        child: child,
      ),
    );
  }
}

class _ToastButton extends StatelessWidget {
  const _ToastButton(this.action);

  final ShioriToastAction action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    // A label of its own replaces the visible one for screen readers, on a
    // node that can still be activated.
    return Semantics(
      container: true,
      button: true,
      label: action.semanticLabel,
      onTap: action.onPressed,
      excludeSemantics: action.semanticLabel != null,
      child: TextButton(
        onPressed: action.onPressed,
        style: TextButton.styleFrom(
          foregroundColor: tokens.color.fg,
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
          // A full target: the toast is often tapped in passing, and may be
          // gone in seconds.
          minimumSize: Size(0, tokens.density.minTarget),
          textStyle: tokens.text.meta.copyWith(fontWeight: FontWeight.w700),
        ),
        child: Text(action.label),
      ),
    );
  }
}

/// Presentation only: the host shows, queues and dismisses it.
class ShioriToastCard extends StatelessWidget {
  const ShioriToastCard({
    super.key,
    required this.message,
    this.tone = ShioriToastTone.info,
    this.actions = const [],
    this.maxLines = 6,
    this.showIcon = true,
    this.takesFocus = false,
  });

  final String message;
  final ShioriToastTone tone;

  /// Beside the message where one line holds both, else under it, so a long
  /// label never squeezes the text.
  final List<ShioriToastAction> actions;
  final int maxLines;

  /// Off for a plain line of text with no icon at all.
  final bool showIcon;

  /// Whether the first of [actions] takes the focus, which a remote could not
  /// bring there from the page: an arrow past them gives it back and moves on.
  final bool takesFocus;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final (IconData icon, Color tint) = switch (tone) {
      ShioriToastTone.info => (Symbols.info_rounded, c.accentInk),
      ShioriToastTone.success => (
        Symbols.check_circle_rounded,
        c.completed.foreground,
      ),
      ShioriToastTone.warning => (
        Symbols.warning_rounded,
        c.offline.foreground,
      ),
      ShioriToastTone.error => (Symbols.error_rounded, c.error.foreground),
    };

    final body = tokens.text.row.copyWith(color: c.fg, height: 1.35);
    final buttons = Wrap(
      spacing: ShioriSpace.s8,
      children: [for (final action in actions) _ToastButton(action)],
    );

    return Semantics(
      liveRegion: true,
      container: true,
      child: _Surface(
        child: Padding(
          // The message is inset by as much as the actions are inside their
          // buttons, so the labels line up with it.
          padding: EdgeInsetsDirectional.only(
            start: showIcon ? ShioriSpace.s16 : ShioriSpace.s8,
            end: actions.isEmpty ? ShioriSpace.s16 : ShioriSpace.s8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ShioriSpace.s4,
            children: [
              if (showIcon)
                Padding(
                  // The first line's middle.
                  padding: const EdgeInsets.only(top: ShioriSpace.s12 + 1),
                  child: Icon(icon, size: tokens.scaled(20), color: tint),
                ),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  // Both have room of their own above and below.
                  runSpacing: -ShioriSpace.s8,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        ShioriSpace.s8,
                        ShioriSpace.s12,
                        actions.isEmpty ? 0 : ShioriSpace.s8,
                        ShioriSpace.s12,
                      ),
                      child: Text(
                        message,
                        style: body,
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (actions.isNotEmpty)
                      takesFocus ? _TakesFocus(child: buttons) : buttons,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageScope extends FocusScopeNode {
  _MessageScope() : super(debugLabel: 'message');
}

/// Whether a message's button has the focus, where a page that would claim it
/// leaves it.
bool messageHasFocus() =>
    FocusManager.instance.primaryFocus?.nearestScope is _MessageScope;

class _TakesFocus extends StatefulWidget {
  const _TakesFocus({required this.child});
  final Widget child;

  @override
  State<_TakesFocus> createState() => _TakesFocusState();
}

class _TakesFocusState extends State<_TakesFocus> {
  final _buttons = _MessageScope();

  /// Where the focus was, and the page around it should that be gone.
  final _before = FocusManager.instance.primaryFocus;
  late final _page = _before?.nearestScope;

  @override
  void initState() {
    super.initState();
    _page;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _buttons.nextFocus();
    });
  }

  @override
  void dispose() {
    if (_buttons.hasFocus) _giveBack();
    _buttons.dispose();
    super.dispose();
  }

  FocusNode? _giveBack() {
    final to = [_before, _page].where((n) => n?.parent != null).firstOrNull;
    return to?..requestFocus();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    final way = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => TraversalDirection.up,
      LogicalKeyboardKey.arrowDown => TraversalDirection.down,
      LogicalKeyboardKey.arrowLeft => TraversalDirection.left,
      LogicalKeyboardKey.arrowRight => TraversalDirection.right,
      _ => null,
    };
    if (way == null || event is KeyUpEvent) return KeyEventResult.ignored;
    if (_buttons.focusedChild?.focusInDirection(way) ?? false) {
      return KeyEventResult.handled;
    }
    final to = _giveBack();
    if (to == null) return KeyEventResult.ignored;
    FocusManager.instance.applyFocusChangesIfNeeded();
    FocusManager.instance.primaryFocus?.focusInDirection(way);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) =>
      FocusScope(node: _buttons, onKeyEvent: _onKey, child: widget.child);
}
