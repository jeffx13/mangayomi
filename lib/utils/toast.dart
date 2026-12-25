import 'dart:async';
import 'dart:math' as math;

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/once_built.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/tv_keys.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The tab bar's height as last drawn, 0 with the tabs at the side; messages keep
/// clear of it.
double? tabBarFoot;

/// The cards that stand until they are done with, from below, and their heights;
/// other messages stand above them.
final _standing = ValueNotifier<Map<Object, double>>(const {});

/// The small bars in sight, each with its height and whether it is the lowest
/// of its page, with no tab bar below.
final _small = ValueNotifier<Map<Object, ({double height, bool lowest})>>(
  const {},
);

/// Keeps the messages above a small bar, its [child], as long as its page is in
/// sight.
class MessagesAbove extends StatefulWidget {
  const MessagesAbove({super.key, required this.lowest, required this.child});

  final bool lowest;
  final Widget child;

  @override
  State<MessagesAbove> createState() => _MessagesAboveState();
}

class _MessagesAboveState extends State<MessagesAbove> {
  double _height = 0;
  bool _shown = false;

  void _tell() => onceBuilt(() {
    final now = mounted && _shown && _height > 0
        ? (height: _height, lowest: widget.lowest)
        : null;
    if (_small.value[this] == now) return;
    _small.value = {
      for (final MapEntry(:key, :value) in _small.value.entries)
        if (key != this) key: value,
      this: ?now,
    };
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shown = TickerMode.valuesOf(context).enabled;
    _tell();
  }

  @override
  void didUpdateWidget(MessagesAbove oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tell();
  }

  @override
  void dispose() {
    _tell();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Measured(
    onHeight: (height) {
      _height = height;
      _tell();
    },
    child: widget.child,
  );
}

/// A brief message as a Shiori toast, hosted by BotToast; returns its dismisser.
/// With [progress] it is a [standingCard] that follows it.
void Function() botToast(
  String title, {
  int second = 10,
  double alignX = 0,
  double alignY = 0.99,
  int animationDuration = 200,
  List<DismissDirection> dismissDirections = const [
    DismissDirection.horizontal,
    DismissDirection.down,
  ],
  bool onlyOne = true,
  bool showIcon = true,
  int maxLines = 6,
  VoidCallback? onDetails,
  String? detailsLabel,
  ShioriToastTone? tone,
  List<ShioriToastAction> actions = const [],
  ValueListenable<(String, double?)>? progress,
}) {
  // No widget tree yet (before runApp, or in a test without one): nothing can
  // host a toast, and BotToast would throw into the caller.
  if (WidgetsBinding.instance.rootElement == null) return () {};
  if (progress != null) {
    return standingCard(
      (close) => ValueListenableBuilder(
        valueListenable: progress,
        builder: (_, at, _) => ShioriProgressToast(
          title: title,
          message: at.$1,
          value: at.$2,
          stop: ShioriToastAction(actions.single.label, () {
            close();
            actions.single.onPressed();
          }),
        ),
      ),
    );
  }
  // A screen reader needs longer than the moment to reach a button.
  final kept =
      (actions.isNotEmpty || onDetails != null) &&
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .accessibleNavigation;
  if (kept) keptMessages.value++;
  final takesFocus = isTv && tvOkJustPressed;
  return _show(
    alignX: alignX,
    alignY: alignY,
    onlyOne: onlyOne,
    dismissDirections: dismissDirections,
    duration: kept ? null : Duration(seconds: second),
    // Told as the card is taken down, when nothing may be written.
    onClose: kept ? () => scheduleMicrotask(() => keptMessages.value--) : null,
    animation: Duration(milliseconds: animationDuration),
    card: (cancel) => ShioriToastCard(
      message: title,
      maxLines: maxLines,
      showIcon: showIcon,
      tone: tone ?? ShioriToastTone.info,
      takesFocus: takesFocus,
      actions: [
        if (onDetails != null)
          ShioriToastAction(
            detailsLabel ?? localizedMessage((l10n) => l10n.details),
            () {
              cancel();
              onDetails();
            },
          ),
        for (final action in actions)
          ShioriToastAction(action.label, () {
            cancel();
            action.onPressed();
          }, semanticLabel: action.semanticLabel),
        if (kept)
          ShioriToastAction(localizedMessage((l10n) => l10n.close), cancel),
      ],
    ),
  );
}

/// A card that stands until its dismisser is called, which [card] gets too. It
/// is out of sight while a chapter is read or a video watched.
void Function() standingCard(Widget Function(void Function() close) card) {
  if (WidgetsBinding.instance.rootElement == null) return () {};
  final who = Object();
  late final void Function() close;
  final dismiss = _show(
    dismissDirections: const [DismissDirection.none],
    card: (_) => _Measured(
      onHeight: (height) {
        if (!_standing.value.containsKey(who)) return;
        _standing.value = {..._standing.value, who: height};
      },
      // Out of sight it has no height.
      child: _OffReading(child: card(() => close())),
    ),
  );
  // Out of the group a new message clears.
  BotToast.cacheCancelFunc[BotToast.notificationKey]?.remove(dismiss);
  _standing.value = {..._standing.value, who: 0};
  return close = () {
    // At once, not when it has faded: what is told next takes its place.
    _standing.value = {..._standing.value}..remove(who);
    dismiss();
  };
}

/// Tells [onHeight] how high its child is, whenever that changes.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onHeight);
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);

  final ValueChanged<double> onHeight;
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _told) return;
    _told = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

void Function() _show({
  required Widget Function(void Function() cancel) card,
  required List<DismissDirection> dismissDirections,
  double alignX = 0,
  double alignY = 0.99,
  bool onlyOne = true,
  Duration? duration,
  VoidCallback? onClose,
  Duration animation = const Duration(milliseconds: 200),
}) {
  final under = alignY <= 0 ? const <Object>[] : [..._standing.value.keys];
  return BotToast.showCustomNotification(
    onlyOne: onlyOne,
    dismissDirections: dismissDirections,
    align: Alignment(alignX, alignY),
    duration: duration,
    onClose: onClose,
    animationDuration: animation,
    animationReverseDuration: animation,
    // From its own edge of the screen: BotToast's comes from above.
    wrapToastAnimation: (controller, _, child) {
      final shown = controller.drive(
        CurveTween(curve: ShioriMotion.standardCurve),
      );
      return FadeTransition(
        opacity: shown,
        child: SlideTransition(
          position: shown.drive(
            Tween(begin: Offset(0, alignY.sign / 2), end: Offset.zero),
          ),
          child: child,
        ),
      );
    },
    wrapAnimation: (_, _, child) => ListenableBuilder(
      listenable: Listenable.merge([_standing, _small]),
      builder: (context, _) {
        final standing = _standing.value;
        final media = MediaQuery.of(context);
        final tabs =
            tabBarFoot ??
            (wantsNavRail(media.size) ? 0.0 : media.padding.bottom + 80);
        // Above the bars a phone has along the bottom; an open keyboard already
        // is.
        final foot = media.viewInsets.bottom > 0
            ? 0.0
            : switch (_small.value.values.lastOrNull) {
                null => tabs,
                (:final height, lowest: true) => math.max(tabs, height),
                (:final height, lowest: false) => tabs + height,
              };
        // As far from the edge as at the sides, where the device keeps less
        // free.
        double off(double free) => math.max(0, ShioriSpace.s16 - free);
        return Padding(
          padding: alignY <= 0
              ? EdgeInsets.only(top: off(media.padding.top))
              : EdgeInsets.only(
                  bottom: foot > 0
                      ? math.max(
                          0,
                          foot + ShioriSpace.s8 - media.padding.bottom,
                        )
                      : off(media.padding.bottom),
                ),
          child: AnimatedPadding(
            duration: ShioriMotion.of(context, ShioriMotion.standard),
            curve: ShioriMotion.standardCurve,
            padding: EdgeInsets.only(
              bottom: [
                for (final who in under)
                  if (standing[who] case final height? when height > 0)
                    height + ShioriSpace.s8,
              ].fold(0, (sum, height) => sum + height),
            ),
            child: child,
          ),
        );
      },
    ),
    toastBuilder: (cancel) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: card(cancel),
    ),
  );
}

/// Takes [child] out of sight, and out of the way, in a reader and the player.
class _OffReading extends StatelessWidget {
  const _OffReading({required this.child});

  final Widget child;

  static const _pages = {
    '/mangaReaderView',
    '/novelReaderView',
    '/animePlayerView',
  };

  @override
  Widget build(BuildContext context) {
    final page = navigatorKey.currentContext;
    final router = page == null ? null : GoRouter.maybeOf(page);
    if (router == null) return child;
    final pages = router.routerDelegate;
    return ListenableBuilder(
      listenable: pages,
      builder: (_, child) => Offstage(
        offstage: _pages.contains(
          pages.currentConfiguration.lastOrNull?.matchedLocation,
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// A message with Undo. [act] is done once it is gone, or as the app is left,
/// which takes the message along; unless [undo] is asked for or what this
/// returns is called first.
void Function() toastWithUndo(
  String message, {
  required VoidCallback act,
  required VoidCallback undo,
}) {
  void Function() close = () {};
  final stop = afterUndo(() {
    close();
    act();
  });
  close = botToast(
    message,
    tone: ShioriToastTone.success,
    actions: [
      ShioriToastAction(localizedMessage((l10n) => l10n.undo), () {
        stop();
        undo();
      }),
    ],
  );
  return () {
    stop();
    close();
  };
}
