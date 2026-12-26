import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'alphas.dart';
import 'components/tab_bar.dart';
import 'page_transitions.dart';
import 'tokens.dart';

/// Every Material surface takes Shiori's radii from these.
const _subThemes = FlexSubThemesData(
  blendOnLevel: 10,
  thinBorderWidth: 2.0,
  inputDecoratorRadius: ShioriShape.card,
  // Material chips are filters and choices, which Shiori draws as pills.
  chipRadius: ShioriShape.pill,
  cardRadius: ShioriShape.card,
  // Surfaces are told apart by their color; a shadow is for what floats.
  cardElevation: 0,
  popupMenuRadius: ShioriShape.card,
  menuRadius: ShioriShape.card,
  tooltipRadius: ShioriShape.badge,
  snackBarRadius: ShioriShape.card,
  dialogRadius: ShioriShape.sheet,
  datePickerDialogRadius: ShioriShape.sheet,
  timePickerDialogRadius: ShioriShape.sheet,
  bottomSheetRadius: ShioriShape.sheet,
);

/// Without [tintSurfaces] the palette drives only the accent, and [blendLevel]
/// is ignored. [accent] recolors the accent roles alone.
ThemeData buildShioriTheme({
  required Brightness brightness,
  required FlexSchemeColor colors,
  required bool tintSurfaces,
  required int blendLevel,
  required ShioriDensity density,
  bool pureBlack = false,
  String? fontFamily,
  FlexSchemeColor? accent,
}) {
  final resolvedFontFamily = fontFamily ?? shioriFontFamily;
  final light = brightness == Brightness.light;
  final pure = !light && pureBlack;

  if (accent != null) {
    final base = buildShioriTheme(
      brightness: brightness,
      colors: colors,
      tintSurfaces: tintSurfaces,
      blendLevel: blendLevel,
      density: density,
      pureBlack: pureBlack,
      fontFamily: fontFamily,
    );
    return _fromScheme(
      _withAccent(base.colorScheme, _schemeOf(brightness, accent)),
      base.scaffoldBackgroundColor,
      density,
      resolvedFontFamily,
    );
  }

  if (tintSurfaces) {
    final theme = light
        ? FlexThemeData.light(
            colors: colors,
            onPrimary: ShioriColors.onFill(colors.primary),
            surfaceMode: FlexSurfaceMode.highScaffoldLevelSurface,
            blendLevel: blendLevel,
            appBarOpacity: 0.00,
            subThemesData: _subThemes,
            useMaterial3ErrorColors: true,
            visualDensity: FlexColorScheme.comfortablePlatformDensity,
            useMaterial3: true,
            fontFamily: resolvedFontFamily,
          )
        : FlexThemeData.dark(
            colors: colors,
            onPrimary: ShioriColors.onFill(colors.primary),
            surfaceMode: FlexSurfaceMode.level,
            // A blend would tint pure black; the stored level stays for when it
            // is off.
            blendLevel: pure ? 0 : blendLevel,
            appBarOpacity: 0.00,
            darkIsTrueBlack: pure,
            subThemesData: _subThemes,
            useMaterial3ErrorColors: true,
            visualDensity: FlexColorScheme.comfortablePlatformDensity,
            useMaterial3: true,
            fontFamily: resolvedFontFamily,
          );
    // Once more from its finished colors, for the ground of what is chosen.
    return _fromScheme(
      theme.colorScheme,
      theme.scaffoldBackgroundColor,
      density,
      resolvedFontFamily,
    );
  }

  final neutrals = ShioriNeutrals.of(brightness, pureBlack: pure);
  // The palette's full scheme, with only the surface roles swapped.
  return _fromScheme(
    neutrals.applyTo(_schemeOf(brightness, colors)),
    neutrals.ground,
    density,
    resolvedFontFamily,
  );
}

/// For what lies over a page with its own colors, such as a book's.
ThemeData buildShioriPageTheme({
  required Color ground,
  required Color ink,
  required Color accent,
  required ShioriDensity density,
  String? fontFamily,
}) {
  final neutrals = ShioriNeutrals.on(ground, ink);
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: ink.computeLuminance() > ground.computeLuminance()
        ? Brightness.dark
        : Brightness.light,
  ).copyWith(primary: accent, onPrimary: ShioriColors.onFill(accent));
  return _fromScheme(
    neutrals.applyTo(scheme),
    neutrals.ground,
    density,
    fontFamily ?? shioriFontFamily,
  );
}

ColorScheme _schemeOf(Brightness brightness, FlexSchemeColor colors) {
  final scheme = brightness == Brightness.light
      ? FlexColorScheme.light(
          colors: colors,
          useMaterial3: true,
          useMaterial3ErrorColors: true,
        ).toScheme
      : FlexColorScheme.dark(
          colors: colors,
          useMaterial3: true,
          useMaterial3ErrorColors: true,
        ).toScheme;
  // The package's own puts white on mid tones.
  return scheme.copyWith(onPrimary: ShioriColors.onFill(scheme.primary));
}

/// [base] with the accent roles of [accent].
ColorScheme _withAccent(ColorScheme base, ColorScheme accent) => base.copyWith(
  primary: accent.primary,
  onPrimary: accent.onPrimary,
  primaryContainer: accent.primaryContainer,
  onPrimaryContainer: accent.onPrimaryContainer,
  primaryFixed: accent.primaryFixed,
  primaryFixedDim: accent.primaryFixedDim,
  onPrimaryFixed: accent.onPrimaryFixed,
  onPrimaryFixedVariant: accent.onPrimaryFixedVariant,
  secondary: accent.secondary,
  onSecondary: accent.onSecondary,
  secondaryContainer: accent.secondaryContainer,
  onSecondaryContainer: accent.onSecondaryContainer,
  tertiary: accent.tertiary,
  onTertiary: accent.onTertiary,
  tertiaryContainer: accent.tertiaryContainer,
  onTertiaryContainer: accent.onTertiaryContainer,
  inversePrimary: accent.inversePrimary,
);

ThemeData _fromScheme(
  ColorScheme scheme,
  Color ground,
  ShioriDensity density,
  String fontFamily,
) {
  // Material marks what is chosen (tabs, segments, chips) with the palette's
  // second color, which can be the page's own or another hue than the accent.
  scheme = scheme.copyWith(
    secondaryContainer: ShioriColors.fromScheme(scheme, ground: ground).chosen,
    onSecondaryContainer: scheme.onSurface,
    // Muted words stand on the strong ground of the focused row there, too.
    onSurfaceVariant: density == ShioriDensity.tv
        ? ShioriColors.legibleOn(
            scheme.onSurfaceVariant,
            Color.alphaBlend(
              scheme.primary.withValues(alpha: Alphas.tvFocus),
              ground,
            ),
          )
        : null,
  );
  final theme = scheme.brightness == Brightness.light
      ? FlexThemeData.light(
          colorScheme: scheme,
          blendLevel: 0,
          scaffoldBackground: ground,
          appBarOpacity: 0.00,
          subThemesData: _subThemes,
          useMaterial3ErrorColors: true,
          visualDensity: FlexColorScheme.comfortablePlatformDensity,
          useMaterial3: true,
          fontFamily: fontFamily,
        )
      : FlexThemeData.dark(
          colorScheme: scheme,
          blendLevel: 0,
          scaffoldBackground: ground,
          appBarOpacity: 0.00,
          subThemesData: _subThemes,
          useMaterial3ErrorColors: true,
          visualDensity: FlexColorScheme.comfortablePlatformDensity,
          useMaterial3: true,
          fontFamily: fontFamily,
        );
  return _withTokens(theme, density, fontFamily);
}

ThemeData _withTokens(
  ThemeData theme,
  ShioriDensity density,
  String fontFamily,
) {
  final colors = ShioriColors.fromScheme(
    theme.colorScheme,
    ground: theme.scaffoldBackgroundColor,
  );
  final text = ShioriType.scaled(density.typeScale, fontFamily: fontFamily);
  return theme.copyWith(
    textTheme: _materialTextTheme(theme.textTheme, text),
    // A rule between rows is a hairline, as everywhere Shiori draws one;
    // Material's default is a full-strength outline.
    dividerColor: colors.hairline,
    dividerTheme: DividerThemeData(color: colors.hairline, thickness: 0.5),
    // In line with the rest of the page: Material insets a card by 4 points.
    cardTheme: theme.cardTheme.copyWith(margin: EdgeInsets.zero),
    // A sheet opened without showShioriSheet looks like one opened with it.
    bottomSheetTheme: theme.bottomSheetTheme.copyWith(
      backgroundColor: colors.ink1,
      modalBackgroundColor: colors.ink1,
      dragHandleColor: colors.fg.withValues(alpha: Alphas.hairline * 2),
      dragHandleSize: const Size(36, ShioriSpace.s4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ShioriShape.sheet),
        ),
      ),
    ),
    // App bars title a screen in the section size: the screen's own large
    // title, where it has one, is set in the content.
    appBarTheme: theme.appBarTheme.copyWith(
      // A page one goes into has its title in the middle however many actions
      // stand beside it; a tab's large words ask for the start themselves.
      centerTitle: true,
      titleTextStyle: text.section.copyWith(color: colors.fg),
    ),
    // Pages move on Material's shared axis, as Mihon's do, everywhere but
    // Apple, which keeps Cupertino's and its edge swipe back.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ShioriPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ShioriPageTransitionsBuilder(),
        TargetPlatform.linux: ShioriPageTransitionsBuilder(),
        TargetPlatform.windows: ShioriPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    // The accent like any primary button, not Material's darker container.
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.accent,
      foregroundColor: colors.onAccent,
      extendedTextStyle: text.row.copyWith(fontWeight: FontWeight.w700),
      shape: const StadiumBorder(),
    ),
    // Words are the page's own, a button's too: its weight says it can be
    // tapped.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: colors.fg)
          .merge(theme.textButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(foregroundColor: colors.fg)
          .merge(theme.outlinedButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(foregroundColor: colors.fg)
          .merge(theme.elevatedButtonTheme.style),
    ),
    // What is chosen shows by its ground, with its words in full strength.
    chipTheme: theme.chipTheme.copyWith(
      showCheckmark: false,
      labelStyle: theme.chipTheme.labelStyle?.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.fg
              : colors.fgMuted,
        ),
      ),
    ),
    // A focused field's border takes the accent; its floating label is a word.
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error)
              ? theme.colorScheme.error
              : states.contains(WidgetState.focused)
              ? colors.fg
              : colors.fgMuted,
        ),
      ),
    ),
    // Tabs: words, the one shown in bold with a line under it. A tap needs no
    // splash, since the line comes at once; the pointer and the remote do.
    tabBarTheme: TabBarThemeData(
      labelColor: colors.fg,
      unselectedLabelColor: colors.fgMuted,
      labelStyle: text.row.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: text.row.copyWith(fontWeight: FontWeight.w500),
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? colors.fg.withValues(alpha: Alphas.accentTint)
            : states.contains(WidgetState.hovered)
            ? colors.fg.withValues(alpha: Alphas.tint)
            : Colors.transparent,
      ),
      splashBorderRadius: BorderRadius.circular(ShioriShape.cover),
      indicator: ShioriTabLine(color: colors.accent),
    ),
    // Rows, the bulk of every settings screen: a title in the body size, a
    // muted caption under it, icons that step back from the text.
    listTileTheme: ListTileThemeData(
      titleTextStyle: text.body.copyWith(
        color: colors.fg,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      subtitleTextStyle: text.meta.copyWith(color: colors.fgMuted),
      leadingAndTrailingTextStyle: text.meta.copyWith(color: colors.fgMuted),
      iconColor: colors.fgMuted,
      selectedColor: colors.fg,
      minTileHeight: density.rowHeight,
      contentPadding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
    ),
    navigationBarTheme: theme.navigationBarTheme.copyWith(
      indicatorColor: colors.chosen,
    ),
    // Material's own messages look like ShioriToastCard.
    snackBarTheme: theme.snackBarTheme.copyWith(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.ink3,
      contentTextStyle: text.row.copyWith(color: colors.fg, height: 1.35),
      actionTextColor: colors.fg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ShioriShape.card),
        side: BorderSide(color: colors.hairline),
      ),
    ),
    // Today has its ring; Material writes it in the accent too.
    datePickerTheme: theme.datePickerTheme.copyWith(
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.onAccent
            : states.contains(WidgetState.disabled)
            ? colors.fg.withValues(alpha: Alphas.disabled)
            : colors.fg,
      ),
    ),
    extensions: [
      ...theme.extensions.values,
      ShioriTokens(color: colors, density: density, fontFamily: fontFamily),
    ],
  );
}

/// Sizes and weights only; colors stay the theme's.
TextTheme _materialTextTheme(TextTheme base, ShioriType t) {
  TextStyle? onto(TextStyle? style, TextStyle role, {FontWeight? weight}) =>
      style?.copyWith(
        fontSize: role.fontSize,
        fontWeight: weight ?? role.fontWeight,
        height: role.height,
        letterSpacing: role.letterSpacing,
      );
  return base.copyWith(
    headlineLarge: onto(base.headlineLarge, t.screenTitle),
    headlineMedium: onto(base.headlineMedium, t.screenTitle),
    headlineSmall: onto(base.headlineSmall, t.seriesTitle),
    titleLarge: onto(base.titleLarge, t.seriesTitle, weight: FontWeight.w700),
    titleMedium: onto(base.titleMedium, t.section, weight: FontWeight.w600),
    titleSmall: onto(base.titleSmall, t.row),
    bodyLarge: onto(base.bodyLarge, t.body),
    bodyMedium: onto(base.bodyMedium, t.row, weight: FontWeight.w400),
    bodySmall: onto(base.bodySmall, t.meta, weight: FontWeight.w400),
    labelLarge: onto(base.labelLarge, t.row, weight: FontWeight.w600),
    labelMedium: onto(base.labelMedium, t.meta),
    labelSmall: onto(base.labelSmall, t.badge, weight: FontWeight.w600),
  );
}
