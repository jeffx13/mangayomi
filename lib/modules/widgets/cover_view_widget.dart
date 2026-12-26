import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/tv_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/retry_when_online.dart';
import 'package:mangayomi/utils/connectivity.dart';

class CoverViewWidget extends StatefulWidget {
  final List<Widget> children;
  final bool? isLongPressed;
  final ImageProvider? image;
  final bool isComfortableGrid;
  final Widget? bottomTextWidget;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  // On TV, the first cover autofocuses so the grid becomes the content scope's
  // focus target (otherwise d-pad focus never reaches it).
  final bool autofocus;
  // The TV home scrolls the focused card into view.
  final ValueChanged<bool>? onFocusChange;
  // 0..1 watch/read progress; when > 0 draws a thin bar along the cover bottom.
  final double progress;

  /// Flies the cover to its title's page; see CoverFlight.
  final Widget Function(Widget cover)? fly;

  /// Names the cover for a screen reader where [children] show no title.
  final String? label;

  /// Fills its cell, with the focus ring outside it: the grid keeps the gaps.
  final bool tight;

  /// Drawn as the cover in place of [image], at 2:3 of the card's width, for a
  /// row that gives the card no height.
  final Widget? picture;
  const CoverViewWidget({
    super.key,
    required this.children,
    this.isComfortableGrid = false,
    this.bottomTextWidget,
    required this.onTap,
    this.image,
    this.onLongPress,
    this.isLongPressed,
    this.onSecondaryTap,
    this.autofocus = false,
    this.onFocusChange,
    this.progress = 0,
    this.fly,
    this.label,
    this.tight = false,
    this.picture,
  });

  @override
  State<CoverViewWidget> createState() => _CoverViewWidgetState();
}

class _CoverViewWidgetState extends State<CoverViewWidget> {
  // Held-OK tracking for the TV long-press (see the Focus wrapper in build).
  bool _held = false;
  // True between this card's Select down and up: the up of a press that closed
  // another screen would otherwise open it again.
  bool _pressed = false;

  // Only for keys or a d-pad, never for touch.
  bool _focused = false;

  // A cover that failed for want of a network is asked for again.
  VoidCallback? _callOff;
  int _again = 0;

  @override
  void initState() {
    super.initState();
    // The ring goes as soon as touch takes over.
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetch();
  }

  @override
  void didUpdateWidget(CoverViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) {
      _callOff?.call();
      _fetch();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    _callOff?.call();
    super.dispose();
  }

  /// Ink asks for its picture only as it is painted: a page or a row coming
  /// into sight would come with empty covers.
  void _fetch() {
    final image = widget.image;
    if (image == null || !TickerMode.valuesOf(context).enabled) return;
    unawaited(
      precacheImage(
        image,
        context,
        onError: (_, _) {
          if (!mounted || widget.image != image) return;
          _callOff?.call();
          _callOff = retryWhenOnline(() => unawaited(_askAgain(image)));
        },
      ),
    );
  }

  Future<void> _askAgain(ImageProvider image) async {
    await askImageAgain(image);
    if (!mounted) return;
    setState(() => _again++);
    _fetch();
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    // On TV the ring must persist regardless of highlight mode (input is d-pad
    // only); elsewhere drop it the moment input switches away from keyboard.
    if (!isTv && mode != FocusHighlightMode.traditional && _focused) {
      setState(() => _focused = false);
    }
  }

  void _onFocusChange(bool hasFocus) {
    widget.onFocusChange?.call(hasFocus);
    // A TV always shows where the focus is.
    final show =
        hasFocus &&
        (isTv ||
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional);
    if (mounted && show != _focused) {
      setState(() => _focused = show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showOverlay = widget.isLongPressed != null && widget.isLongPressed!;
    // Comfortable grid renders the label below the card, so it must not also be
    // placed inside the card. Render it once, and only when provided.
    final showBottomText =
        widget.isComfortableGrid && widget.bottomTextWidget != null;
    // Matrix4.scale is deprecated in favour of the explicit per-axis form.
    final pop = _focused ? 1.06 : 1.0;
    // An InkWell's keys only ever tap, so a remote could never long-press:
    // resolve tap or hold on release, as TvPill does.
    final tokens = context.shiori;
    final c = tokens.color;
    final motion = ShioriMotion.of(context, ShioriMotion.fast);
    // Multi-selection: the accent veils the picture alone, so what is chosen
    // can still be read.
    final veil = showOverlay
        ? Positioned.fill(
            child: ColoredBox(
              color: c.accent.withValues(alpha: Alphas.secondary),
            ),
          )
        : null;
    final check = showOverlay
        ? Positioned.fill(
            child: Center(
              child: Icon(
                Symbols.check_circle_rounded,
                fill: 1,
                color: c.onAccent,
                size: tokens.scaled(32),
              ),
            ),
          )
        : null;
    // The ring sits outside the clip, its radius grown by its width so the
    // corners stay concentric with the cover.
    final ring = BoxDecoration(
      borderRadius: BorderRadius.circular(ShioriShape.cover + 3),
      border: Border.all(
        color: _focused ? c.accent : Colors.transparent,
        width: 3,
        strokeAlign: widget.tight
            ? BorderSide.strokeAlignOutside
            : BorderSide.strokeAlignInside,
      ),
    );
    final picture = widget.picture;
    Widget ink(Widget? child, {Color? focusColor}) => InkWell(
      autofocus: widget.autofocus,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onSecondaryTap: widget.onSecondaryTap,
      onFocusChange: _onFocusChange,
      focusColor: focusColor,
      child: child,
    );
    final cover = AnimatedContainer(
      duration: motion,
      curve: ShioriMotion.standardCurve,
      // Focus "pop" — the focused cover lifts slightly, TV-style.
      transform: Matrix4.identity()..scaleByDouble(pop, pop, pop, 1),
      transformAlignment: Alignment.center,
      decoration: widget.tight ? null : ring,
      foregroundDecoration: widget.tight ? ring : null,
      child: (widget.fly ?? (cover) => cover)(
        Material(
          borderRadius: BorderRadius.circular(ShioriShape.cover),
          color: widget.image == null && picture == null
              ? Colors.transparent
              : c.ink2,
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            label: widget.label,
            selected: widget.isLongPressed,
            child: picture != null
                // The ink lies over the picture, which would hide it.
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      picture,
                      Material(
                        type: MaterialType.transparency,
                        child: ink(null, focusColor: Colors.transparent),
                      ),
                    ],
                  )
                : ink(
                    widget.image == null
                        ? Stack(
                            children: [
                              ?veil,
                              widget.isComfortableGrid
                                  ? Column(children: widget.children)
                                  : Stack(children: widget.children),
                              ?check,
                            ],
                          )
                        : Ink.image(
                            key: ValueKey(_again),
                            fit: BoxFit.cover,
                            image: widget.image!,
                            child: Stack(
                              children: [
                                ?veil,
                                ...widget.children,
                                if (widget.progress > 0)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: _ProgressBar(
                                      value: widget.progress,
                                      color: c.accent,
                                    ),
                                  ),
                                ?check,
                              ],
                            ),
                          ),
                  ),
          ),
        ),
      ),
    );
    Widget card = Padding(
      padding: widget.tight
          ? EdgeInsets.zero
          : const EdgeInsets.all(ShioriSpace.s4),
      child: Column(
        mainAxisSize: picture == null ? MainAxisSize.max : MainAxisSize.min,
        children: [
          picture == null
              ? Expanded(child: cover)
              : AspectRatio(aspectRatio: coverAspect, child: cover),
          // A small gap so the focused card's 3px ring (and its slight scale)
          // clears the title below instead of bleeding onto it.
          if (showBottomText) const SizedBox(height: ShioriSpace.s4),
          // The title under the cover is part of the card.
          if (showBottomText)
            // The cover has the name already where it was given one.
            ExcludeSemantics(
              excluding: widget.label != null,
              child: InkWell(
                canRequestFocus: false,
                borderRadius: BorderRadius.circular(ShioriShape.cover),
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                onSecondaryTap: widget.onSecondaryTap,
                child: widget.bottomTextWidget,
              ),
            ),
        ],
      ),
    );
    final longPress = widget.onLongPress;
    if (isTv && longPress != null) {
      card = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, event) {
          if (!tvIsSelectKey(event.logicalKey)) return KeyEventResult.ignored;
          if (event is KeyDownEvent) {
            _held = false;
            _pressed = true;
            return KeyEventResult.handled;
          }
          if (event is KeyRepeatEvent) {
            if (_pressed) _held = true;
            return KeyEventResult.handled;
          }
          if (event is KeyUpEvent) {
            // A release without its press leaked from another screen.
            if (!_pressed) return KeyEventResult.ignored;
            if (_held) {
              longPress();
            } else {
              widget.onTap();
            }
            _held = false;
            _pressed = false;
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: card,
      );
    }
    return card;
  }
}

/// A cover's picture, breathing while it loads, and a glyph where there is
/// none.
class CoverPicture extends StatefulWidget {
  const CoverPicture({super.key, required this.image});

  final ImageProvider? image;

  @override
  State<CoverPicture> createState() => _CoverPictureState();
}

class _CoverPictureState extends State<CoverPicture> {
  int _again = 0;

  Future<void> _askAgain(ImageProvider image) async {
    await askImageAgain(image);
    if (mounted) setState(() => _again++);
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.image;
    return ExcludeSemantics(
      child: image == null
          ? const MissingCover()
          : Image(
              key: ValueKey(_again),
              image: image,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              frameBuilder: (context, child, frame, sync) =>
                  sync || frame != null ? child : const ShioriSkeleton.cover(),
              errorBuilder: (_, _, _) => RetryWhenOnline(
                onRetry: () => unawaited(_askAgain(image)),
                child: const MissingCover(),
              ),
            ),
    );
  }
}

/// A cover in a row of titles, with its name and a muted line under it, which
/// do what the cover does.
class CoverTile extends StatelessWidget {
  const CoverTile({
    super.key,
    required this.width,
    required this.image,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.autofocus = false,
  });

  final double width;
  final ImageProvider? image;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        child: CoverViewWidget(
          picture: CoverPicture(image: image),
          tight: true,
          isComfortableGrid: true,
          label: title,
          autofocus: autofocus,
          onTap: onTap,
          bottomTextWidget: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WholeText.name(
                  title,
                  width: width,
                  maxLines: 2,
                  style: tokens.text.card.copyWith(
                    fontSize: BottomTextWidget.nameSize,
                    color: tokens.color.fg,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.meta.copyWith(
                      color: tokens.color.fgMuted,
                    ),
                  ),
              ],
            ),
          ),
          children: const [],
        ),
      ),
    );
  }
}

/// A thin reading-progress track along the bottom of a cover.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: ShioriScrim.onImage),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value.clamp(0.0, 1.0),
            child: ColoredBox(color: color),
          ),
        ],
      ),
    );
  }
}
