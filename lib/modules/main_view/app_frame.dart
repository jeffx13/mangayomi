import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/core/app_layers.dart';
import 'package:mangayomi/modules/onboarding/onboarding_screen.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/modules/player/anime_player_view.dart';
import 'package:mangayomi/modules/settings/general/providers/memory_probe_provider.dart';
import 'package:mangayomi/modules/settings/security/app_lock_screen.dart';
import 'package:mangayomi/modules/widgets/app_glass.dart';
import 'package:mangayomi/modules/widgets/app_ui_scale.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/memory_overlay.dart';
import 'package:mangayomi/providers/app_ui_scale_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/utils/legacy_material.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// What stands around every page: the first run, the theme's ground, a
/// television's keys and scale, the toasts, and what covers the app.
class AppFrame extends ConsumerWidget {
  const AppFrame({
    super.key,
    required this.router,
    required this.obscured,
    required this.onUnlocked,
    required this.child,
  });

  final GoRouter router;

  /// Whether the app is off screen or on its way, on iOS, where a secure
  /// screen or an app lock is covered.
  final bool obscured;

  final VoidCallback onUnlocked;

  /// The router's page, null before it has one.
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget content = child ?? const SizedBox.shrink();
    // Gated here, not in the router, so the TV keys, UI scale and toasts wrap
    // the first run too.
    final onboarding = !ref.watch(onboardingCompletedStateProvider);
    content = AnimatedSwitcher(
      // shiori: the first run's hand-off, slower than any motion token
      duration: const Duration(milliseconds: 380),
      // The app fades up while the first run holds: crossed evenly, the middle
      // flickers.
      switchInCurve: const Interval(0.35, 1, curve: Curves.easeOut),
      switchOutCurve: const Interval(0, 0.5, curve: Curves.easeIn),
      child: onboarding
          ? const OnboardingScreen()
          : KeyedSubtree(key: const ValueKey('app'), child: content),
    );
    // A page transition fades the old page: without a ground the window's black
    // shows through on a light theme.
    content = ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: content,
    );
    // A text field on TV keeps Up and Down for its cursor, trapping the remote.
    if (isTv) {
      content = Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
            TraversalDirection.down,
          ),
          SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
            TraversalDirection.up,
          ),
        },
        child: content,
      );
    }
    // Normalize the TV UI to a fixed reference width so it looks consistent
    // across TVs regardless of the density the device reports. No-op off-TV.
    final scaledChild = AppUiScale(
      scale: ref.watch(appUiScaleStateProvider),
      child: content,
    );
    // bot_toast draws its toasts on the old built-in Material library,
    // as do a few other packages under it.
    final base = LegacyMaterialBridge(
      child: BotToastInit()(context, scaledChild),
    );
    final withBackHandler = !isMobile
        ? DesktopKeys(router: router, child: base)
        : base;

    final locked = ref.watch(appLockedProvider);
    final layers = AppLayers(
      app: withBackHandler,
      outOfSight: const KeptPlayer(),
      appInert: locked,
      covers: [
        if (locked)
          AppLockScreen(
            key: const ValueKey(AppLockScreen),
            onUnlocked: onUnlocked,
          ),
        // Above the lock screen, because a measurement is not worth
        // taking if navigating away ends it.
        if (ref.watch(memoryOverlayVisibleProvider))
          MemoryOverlay(
            key: const ValueKey(MemoryOverlay),
            probe: ref.read(memoryProbeProvider),
            onClose: () =>
                ref.read(memoryOverlayVisibleProvider.notifier).set(false),
          ),
        // Over everything, so the app switcher shows none of it.
        if (obscured &&
            (ref.watch(secureScreenOnProvider) ||
                ref.watch(appLockEnabledStateProvider)))
          ColoredBox(
            key: const ValueKey('secure screen cover'),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
      ],
    );
    return AppGlass(child: layers);
  }
}
