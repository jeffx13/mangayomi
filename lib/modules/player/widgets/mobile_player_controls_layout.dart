import 'dart:math' as math;

import 'package:mangayomi/modules/player/widgets/player_lock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const double mobilePlayerPortraitControlIconSize = 24;
const double mobilePlayerBottomControlsBottomPadding = 30;

bool usesCompactPortraitPlayerControls({
  required Orientation orientation,
  required double width,
}) => orientation == Orientation.portrait && width < 600;

class MobilePlayerTopSafeArea extends StatelessWidget {
  const MobilePlayerTopSafeArea({
    super.key,
    required this.isDesktop,
    required this.child,
  });

  final bool isDesktop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('mobile-player-top-safe-area'),
      padding: EdgeInsets.only(
        top: isDesktop ? 0 : MediaQuery.viewPaddingOf(context).top,
      ),
      child: child,
    );
  }
}

class MobilePlayerTopControlsLayout extends StatelessWidget {
  const MobilePlayerTopControlsLayout({
    super.key,
    required this.compactPortrait,
    required this.backButton,
    required this.title,
    required this.wideActions,
    required this.portraitActions,
  });

  final bool compactPortrait;
  final Widget backButton;
  final Widget title;
  final Widget wideActions;
  final Widget portraitActions;

  @override
  Widget build(BuildContext context) {
    if (!compactPortrait) {
      return Row(
        key: const ValueKey('mobile-player-top-controls-wide'),
        children: [
          backButton,
          Expanded(child: title),
          wideActions,
        ],
      );
    }

    return Row(
      key: const ValueKey('mobile-player-top-controls-portrait'),
      mainAxisSize: MainAxisSize.min,
      children: [
        backButton,
        Expanded(child: title),
        portraitActions,
      ],
    );
  }
}

class MobilePlayerPortraitActionTheme extends StatelessWidget {
  const MobilePlayerPortraitActionTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          iconSize: mobilePlayerPortraitControlIconSize,
          minimumSize: const Size.square(48),
          maximumSize: const Size.square(48),
          padding: EdgeInsets.zero,
        ),
      ),
      child: child,
    );
  }
}

/// The padlock stands at the right edge sideways and under the picture
/// upright; locked and sideways, at the middle of either side.
class MobilePlayerControlsOverlayLayout extends StatelessWidget {
  const MobilePlayerControlsOverlayLayout({
    super.key,
    required this.compactPortrait,
    required this.safeInsets,
    required this.topControls,
    required this.primaryControls,
    required this.bottomControls,
    required this.motion,
    required this.locked,
    required this.onLock,
    required this.pictureHeight,
    this.covered = false,
  });

  final bool compactPortrait;
  final EdgeInsets safeInsets;
  final Widget topControls;
  final Widget primaryControls;
  final Widget bottomControls;
  final PlayerLockMotion motion;
  final bool locked;

  /// Locks or opens.
  final VoidCallback onLock;

  /// How much of the screen the video takes, in the middle of it.
  final double pictureHeight;

  /// Whether something stands where the padlock would: a panel, whose glass it
  /// would shine through, or the card of a video that did not load.
  final bool covered;

  /// [child] on its way out by [out] of its own size while the player locks.
  Widget _leaving(Offset out, Widget child) => IgnorePointer(
    ignoring: locked,
    child: FadeTransition(
      opacity: motion.controls,
      child: SlideTransition(
        position: motion.controls.drive(Tween(begin: out, end: Offset.zero)),
        child: child,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sides = EdgeInsets.only(
      left: safeInsets.left,
      right: safeInsets.right,
    );
    final upright = MediaQuery.orientationOf(context) == Orientation.portrait;
    Widget padlock(String name, Animation<double> opacity, Offset from) =>
        FadeTransition(
          opacity: opacity,
          child: _Arriving(
            // Brought up by a tap on the locked picture.
            from: motion.locked ? from : Offset.zero,
            child: PlayerLockButton(
              key: ValueKey('player-$name'),
              motion: motion,
              locked: locked,
              onPressed: onLock,
            ),
          ),
        );
    return CustomMultiChildLayout(
      key: ValueKey(
        'mobile-player-controls-overlay-'
        '${compactPortrait ? 'portrait' : 'wide'}',
      ),
      delegate: _ControlsPlaces(
        place: motion.place,
        overPicture: compactPortrait,
        edges: mobilePlayerPadlockEdges(context),
        lowest: upright
            ? MediaQuery.viewPaddingOf(context).bottom + PlayerOffers.room
            : null,
        pictureHeight: pictureHeight,
      ),
      children: [
        if (!motion.locked) ...[
          LayoutId(
            id: _Place.top,
            child: _leaving(
              const Offset(0, -0.25),
              Padding(padding: sides, child: topControls),
            ),
          ),
          LayoutId(
            id: _Place.buttons,
            child: _leaving(Offset.zero, primaryControls),
          ),
          LayoutId(
            id: _Place.bottom,
            child: _leaving(
              const Offset(0, 0.25),
              Padding(
                padding: sides.copyWith(bottom: safeInsets.bottom),
                child: bottomControls,
              ),
            ),
          ),
        ],
        if (!upright && (motion.locked || !locked && !motion.open))
          LayoutId(
            id: _Place.secondLock,
            // The same button for the other thumb: once is enough to hear.
            child: ExcludeSemantics(
              child: padlock(
                'lock-left',
                motion.place,
                const Offset(-ShioriSpace.s16, 0),
              ),
            ),
          ),
        LayoutId(
          id: _Place.lock,
          child: IgnorePointer(
            ignoring: locked && !motion.locked,
            child: AnimatedOpacity(
              opacity: covered ? 0 : 1,
              duration: ShioriMotion.of(context, ShioriMotion.standard),
              child: padlock(
                'lock',
                locked && !motion.locked
                    ? motion.last
                    : kAlwaysCompleteAnimation,
                upright
                    ? const Offset(0, ShioriSpace.s8)
                    : const Offset(ShioriSpace.s16, 0),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slides [child] in [from] beside its place as it comes up.
class _Arriving extends StatelessWidget {
  const _Arriving({required this.from, required this.child});

  final Offset from;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: from, end: Offset.zero),
    duration: ShioriMotion.of(context, ShioriMotion.standard),
    curve: ShioriMotion.enterCurve,
    builder: (context, at, child) =>
        Transform.translate(offset: at, child: child),
    child: child,
  );
}

enum _Place { top, buttons, bottom, lock, secondLock }

class _ControlsPlaces extends MultiChildLayoutDelegate {
  _ControlsPlaces({
    required this.place,
    required this.overPicture,
    required this.edges,
    required this.lowest,
    required this.pictureHeight,
  }) : super(relayout: place);

  /// From the padlock's place among the controls to that of the locked player.
  final Animation<double> place;

  /// Whether the buttons stand at the middle of the picture rather than of
  /// the room between the rows.
  final bool overPicture;
  final EdgeInsets edges;

  /// How far off the screen's lower edge the padlock under the picture stays
  /// at least; null where it stands at the side.
  final double? lowest;
  final double pictureHeight;

  @override
  void performLayout(Size size) {
    final Size(:width, :height) = size;
    double row(_Place place) => hasChild(place)
        ? layoutChild(place, BoxConstraints.tightFor(width: width)).height
        : 0;
    final top = row(_Place.top), bottom = row(_Place.bottom);
    if (hasChild(_Place.top)) positionChild(_Place.top, Offset.zero);
    if (hasChild(_Place.bottom)) {
      positionChild(_Place.bottom, Offset(0, height - bottom));
    }
    final between = overPicture
        ? Offset.zero & size
        : Rect.fromLTRB(0, top, width, math.max(top, height - bottom));
    if (hasChild(_Place.buttons)) {
      layoutChild(_Place.buttons, BoxConstraints.tight(between.size));
      positionChild(_Place.buttons, between.topLeft);
    }

    final lock = layoutChild(_Place.lock, const BoxConstraints());
    if (lowest case final lowest?) {
      final foot = (height + pictureHeight) / 2;
      final free = height - lowest - ShioriSpace.s8 - lock.height;
      // Beside the offers, which stand at the right.
      final aside = foot + ShioriSpace.s8;
      final least = free + PlayerOffers.room - PlayerOffers._abovePanel;
      positionChild(
        _Place.lock,
        // Never on the picture's lower edge, where its subtitles are.
        foot > free && aside <= least
            ? Offset(edges.left, aside)
            : Offset(
                (width - lock.width) / 2,
                math.min(foot + ShioriSpace.s24, free),
              ),
      );
      return;
    }
    final middle = (height - lock.height) / 2;
    final beside = between.center.dy - lock.height / 2;
    positionChild(
      _Place.lock,
      Offset(
        width - edges.right - lock.width,
        beside + (middle - beside) * place.value,
      ),
    );
    if (!hasChild(_Place.secondLock)) return;
    layoutChild(_Place.secondLock, const BoxConstraints());
    positionChild(_Place.secondLock, Offset(edges.left, middle));
  }

  @override
  bool shouldRelayout(_ControlsPlaces old) =>
      old.place != place ||
      old.overPicture != overPicture ||
      old.edges != edges ||
      old.lowest != lowest ||
      old.pictureHeight != pictureHeight;
}

/// The bottom only: the controls run under a notch as the video does.
EdgeInsets mobilePlayerControlInsets(BuildContext context) =>
    EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom);

/// How far off either edge a padlock stands: clear of the cutout, which sits
/// at the middle of one of them.
EdgeInsets mobilePlayerPadlockEdges(BuildContext context) {
  final padding = MediaQuery.paddingOf(context);
  return EdgeInsets.only(
    left: math.max(padding.left, ShioriSpace.s16),
    right: math.max(padding.right, ShioriSpace.s16),
  );
}

/// How far off the sides what else is there stays in landscape, to be clear of
/// the padlocks.
EdgeInsets mobilePlayerPadlockClearance(BuildContext context) =>
    mobilePlayerPadlockEdges(context) +
    const EdgeInsets.symmetric(
      horizontal: PlayerLockButton.side + ShioriSpace.s12,
    );

/// Sideways side by side [besidePadlock], as stacked they would cover the
/// middle buttons; [atTop] over a file of sound, whose controls are below.
class PlayerOffers extends StatelessWidget {
  const PlayerOffers({
    super.key,
    required this.besidePadlock,
    required this.skip,
    this.upNext,
    this.atTop = false,
  });

  final bool atTop;

  final bool besidePadlock;
  final Widget skip;
  final Widget? upNext;

  /// The timeline, a row of pills and the panel's margins.
  static const double _abovePanel = 128;

  /// How far up from the screen's safe edge the panel and the lower offer
  /// reach.
  static const double room = _abovePanel + ShioriSpace.s48 + ShioriSpace.s32;

  /// Smaller rather than off the screen, in large text or a long language.
  static Widget _whole(Widget offer) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerRight,
    child: offer,
  );

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final clearance =
        besidePadlock &&
            !atTop &&
            MediaQuery.orientationOf(context) == Orientation.landscape
        ? mobilePlayerPadlockClearance(context)
        : null;
    // Under the buttons at the top, or else over the panel.
    final top = atTop ? insets.top + kToolbarHeight : null;
    final bottom = atTop ? null : insets.bottom + _abovePanel;
    return Stack(
      children: [
        if (clearance != null)
          Positioned(
            // The pill has a margin of its own, which stays when it is gone.
            right: clearance.right - ShioriSpace.s32,
            // Low enough that the next card stays under the play button.
            bottom: bottom! - ShioriSpace.s16,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ?upNext,
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: ShioriSpace.s32),
                  child: skip,
                ),
              ],
            ),
          )
        else
          Positioned(
            // Clear of a lock beside them on a small phone.
            left:
                insets.left +
                (atTop ? ShioriSpace.s8 : ShioriSpace.s48 + ShioriSpace.s12),
            right: insets.right + ShioriSpace.s8,
            top: top,
            bottom: bottom,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              verticalDirection: atTop
                  ? VerticalDirection.down
                  : VerticalDirection.up,
              spacing: ShioriSpace.s4,
              children: [
                _whole(skip),
                if (upNext case final upNext?)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s8,
                    ),
                    child: _whole(upNext),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The seconds a custom button's title names when it names only that, as
/// the skip button's "+85 s" does; null for any other title.
int? titleSeconds(String title) => int.tryParse(
  RegExp(r'^\+?\s*(\d{1,3})\s*s?$').firstMatch(title.trim())?.group(1) ?? '',
);
