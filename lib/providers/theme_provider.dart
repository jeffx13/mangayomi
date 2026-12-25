import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mangayomi/providers/app_font_family.dart';

import 'package:mangayomi/providers/blend_level_state_provider.dart';
import 'package:mangayomi/providers/color_sets.dart';
import 'package:mangayomi/providers/flex_scheme_color_state_provider.dart';
import 'package:mangayomi/providers/pure_black_dark_mode_state_provider.dart';
import 'package:mangayomi/providers/tint_surfaces_state_provider.dart';

import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The default focus highlight is nearly invisible across a room.
ThemeData _tvFocus(ThemeData theme) {
  if (!isTv) return theme;
  // The focus overlay is invisible on a filled button, so focus draws a ring.
  final ring = WidgetStateProperty.resolveWith<BorderSide?>(
    (states) => states.contains(WidgetState.focused)
        ? BorderSide(color: theme.colorScheme.onSurface, width: 2.5)
        : null,
  );
  ButtonStyle withRing(ButtonStyle? base) =>
      (base ?? const ButtonStyle()).copyWith(side: ring);
  return theme.copyWith(
    focusColor: theme.colorScheme.primary.withValues(alpha: Alphas.tvFocus),
    textButtonTheme: TextButtonThemeData(
      style: withRing(theme.textButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: withRing(theme.elevatedButtonTheme.style),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: withRing(theme.filledButtonTheme.style),
    ),
  );
}

/// The density the interface is laid out for on this device.
ShioriDensity get _density => isTv
    ? ShioriDensity.tv
    : isDesktop
    ? ShioriDensity.desktop
    : ShioriDensity.phone;

/// With [accent], buttons, links and selections take it instead.
ThemeData _appTheme(Ref ref, Brightness brightness, {Color? accent}) {
  final scheme = ThemeAA.of(ref.watch(flexSchemeColorStateProvider));
  final light = brightness == Brightness.light;
  final own = accent == null ? null : ownColorScheme(accent);
  return _tvFocus(
    buildShioriTheme(
      brightness: brightness,
      colors: light ? scheme.light : scheme.dark,
      accent: light ? own?.light : own?.dark,
      tintSurfaces: ref.watch(tintSurfacesStateProvider),
      blendLevel: ref.watch(blendLevelStateProvider).toInt(),
      density: _density,
      pureBlack: !light && ref.watch(pureBlackDarkModeStateProvider),
      fontFamily: ref.watch(appFontFamilyProvider.select((t) => t.$2)),
    ),
  );
}

final lightThemeProvider = Provider<ThemeData>(
  (ref) => _appTheme(ref, Brightness.light),
);

final darkThemeProvider = Provider<ThemeData>(
  (ref) => _appTheme(ref, Brightness.dark),
);

/// A page in a color of its own, such as a title's in its cover's.
final accentThemeProvider = Provider.autoDispose
    .family<ThemeData, (Brightness, Color)>(
      (ref, key) => _appTheme(ref, key.$1, accent: key.$2),
    );
