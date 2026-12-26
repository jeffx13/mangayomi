import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mangayomi/providers/app_font_family.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/blend_level_state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/providers/tint_surfaces_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_updates_badge_state_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/providers/pure_black_dark_mode_state_provider.dart';
import 'package:mangayomi/modules/settings/appearance/widgets/theme_selector.dart';
import 'package:mangayomi/modules/settings/appearance/widgets/app_icon_picker.dart';
import 'package:mangayomi/providers/accent_from_covers_state_provider.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/providers/app_ui_scale_state_provider.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pureBlackDarkMode = ref.watch(pureBlackDarkModeStateProvider);
    // As the app is drawn: also dark when following a dark system theme.
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final followSystemTheme = ref.watch(followSystemThemeStateProvider);
    final tintSurfaces = ref.watch(tintSurfacesStateProvider);
    final scale = ref.watch(appUiScaleStateProvider).clamp(0.85, 1.25);
    final locale = ref.watch(l10nLocaleStateProvider);
    final rawFontFamily = ref.watch(appFontFamilyProvider.select((t) => t.$1));
    final relativeTimestamps = ref.watch(relativeTimesTampsStateProvider);
    final dateFormatState = ref.watch(dateFormatStateProvider);
    String sampleDate(String format) => dateFormat(
      context: context,
      DateTime.now().millisecondsSinceEpoch.toString(),
      useRelativeTimesTamps: false,
      dateFormat: format,
      ref: ref,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearance)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          ShioriSettingsGroup(
            title: l10n.theme,
            children: [
              ShioriSwitchRow(
                title: l10n.follow_system_theme,
                value: followSystemTheme,
                onChanged: (v) =>
                    ref.read(followSystemThemeStateProvider.notifier).set(v),
              ),
              if (!followSystemTheme)
                ShioriSwitchRow(
                  title: l10n.dark_mode,
                  value: ref.watch(themeModeStateProvider),
                  onChanged: (dark) {
                    final mode = ref.read(themeModeStateProvider.notifier);
                    dark ? mode.setDarkTheme() : mode.setLightTheme();
                  },
                ),
              const ThemeSelector(),
              if (isDarkTheme)
                ShioriSwitchRow(
                  title: l10n.pure_black_dark_mode,
                  value: pureBlackDarkMode,
                  onChanged: (v) =>
                      ref.read(pureBlackDarkModeStateProvider.notifier).set(v),
                ),
              ShioriSwitchRow(
                title: l10n.tint_surfaces_with_palette,
                subtitle: l10n.tint_surfaces_with_palette_subtitle,
                value: tintSurfaces,
                onChanged: (v) =>
                    ref.read(tintSurfacesStateProvider.notifier).set(v),
              ),
              // The blend tints surfaces, so neutral or pure black ones have none.
              if (tintSurfaces && (!pureBlackDarkMode || !isDarkTheme))
                ShioriSliderRow(
                  title: l10n.color_blend_level,
                  value: ref.watch(blendLevelStateProvider),
                  min: 0,
                  max: 40,
                  divisions: 40,
                  onChanged: (v) => ref
                      .read(blendLevelStateProvider.notifier)
                      .setBlendLevel(v),
                  onChangeEnd: (v) => ref
                      .read(blendLevelStateProvider.notifier)
                      .setBlendLevel(v, end: true),
                ),
              ShioriSwitchRow(
                title: l10n.accent_from_covers,
                subtitle: l10n.accent_from_covers_subtitle,
                value: ref.watch(accentFromCoversStateProvider),
                onChanged: (v) =>
                    ref.read(accentFromCoversStateProvider.notifier).set(v),
              ),
            ],
          ),
          // Where the home screen's icon can be changed; a TV shows the banner.
          if (isMobile && !isTv)
            ShioriSettingsGroup(
              title: l10n.app_icon,
              children: const [AppIconPicker()],
            ),
          ShioriSettingsGroup(
            title: l10n.group_interface,
            children: [
              ShioriValueRow<Locale>(
                icon: Symbols.translate_rounded,
                title: l10n.app_language,
                searchHint: l10n.search,
                noMatchesLabel: l10n.no_result,
                value: locale,
                options: [
                  for (final locale in AppLocalizations.supportedLocales)
                    ShioriChoice(
                      locale,
                      languageName(context, locale.toLanguageTag()),
                    ),
                ],
                onChanged: (v) =>
                    ref.read(l10nLocaleStateProvider.notifier).setLocale(v),
              ),
              ShioriSliderRow(
                icon: Symbols.aspect_ratio_rounded,
                title: l10n.app_ui_scale,
                subtitle: l10n.app_ui_scale_subtitle,
                value: scale.toDouble(),
                min: 0.85,
                max: 1.25,
                divisions: 8,
                valueLabel: (v) => '${(v * 100).round()}%',
                defaultValue: 1,
                onReset: () => ref
                    .read(appUiScaleStateProvider.notifier)
                    .set(1, end: true),
                resetTooltip: l10n.reset,
                onChanged: (v) =>
                    ref.read(appUiScaleStateProvider.notifier).set(v),
                onChangeEnd: (v) => ref
                    .read(appUiScaleStateProvider.notifier)
                    .set(v, end: true),
              ),
              ShioriSettingRow(
                icon: Symbols.font_download_rounded,
                title: l10n.font,
                value: rawFontFamily ?? l10n.default0,
                onTap: () => _pickFont(context, ref, rawFontFamily),
              ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.group_navigation,
            children: [
              if (!isTv) const _TabBarRow(),
              ShioriSwitchRow(
                icon: Symbols.title_rounded,
                title: l10n.bar_names,
                subtitle: l10n.bar_names_info,
                value: ref.watch(barNamesProvider),
                onChanged: (v) => ref.read(barNamesProvider.notifier).set(v),
              ),
              ShioriSwitchRow(
                icon: Symbols.new_releases_rounded,
                title: l10n.show_updates_badge,
                subtitle: l10n.show_updates_badge_description,
                value: ref.watch(showUpdatesBadgeStateProvider),
                onChanged: (v) =>
                    ref.read(showUpdatesBadgeStateProvider.notifier).set(v),
              ),
              ShioriSettingRow(
                icon: Symbols.reorder_rounded,
                title: l10n.reorder_navigation,
                subtitle: l10n.reorder_navigation_description,
                arrow: true,
                onTap: () => context.push("/customNavigationSettings"),
              ),
              ShioriSwitchRow(
                icon: Symbols.touch_app_rounded,
                title: l10n.show_nav_double_tap_tooltip,
                subtitle: l10n.show_nav_double_tap_tooltip_subtitle,
                value: ref.watch(showNavDoubleTapTooltipStateProvider),
                onChanged: (v) => ref
                    .read(showNavDoubleTapTooltipStateProvider.notifier)
                    .set(v),
              ),
              if (isTv)
                ShioriSwitchRow(
                  icon: Symbols.grid_view_rounded,
                  title: l10n.tv_home_beta,
                  subtitle: l10n.tv_home_beta_subtitle,
                  value: ref.watch(tvHomeStyleProvider),
                  onChanged: (v) =>
                      ref.read(tvHomeStyleProvider.notifier).set(v),
                ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.timestamp,
            children: [
              ShioriValueRow<int>(
                title: l10n.relative_timestamp,
                value: relativeTimestamps,
                options: [
                  for (final (i, name) in relativeTimestampsList(
                    context,
                  ).indexed)
                    ShioriChoice(i, name),
                ],
                onChanged: (v) =>
                    ref.read(relativeTimesTampsStateProvider.notifier).set(v),
              ),
              ShioriValueRow<String>(
                title: l10n.date_format,
                value: dateFormatState,
                options: [
                  for (final format in dateFormatsList)
                    ShioriChoice(
                      format,
                      format == defaultDateFormat ? l10n.default0 : format,
                      subtitle: sampleDate(format),
                    ),
                ],
                onChanged: (v) =>
                    ref.read(dateFormatStateProvider.notifier).set(v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickFont(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    // The sheet answers null when dismissed, so the default needs a value.
    const defaultFont = '';
    final l10n = context.l10n;
    final picked = await showShioriChoice<String>(
      context,
      title: context.l10n.font,
      searchHint: context.l10n.search,
      noMatchesLabel: context.l10n.no_result,
      selected: current ?? defaultFont,
      options: [
        ShioriChoice(defaultFont, context.l10n.default0),
        for (final name in GoogleFonts.asMap().keys) ShioriChoice(name, name),
      ],
    );
    if (picked == null) return;
    if (picked != defaultFont) {
      try {
        await GoogleFonts.pendingFonts([GoogleFonts.getFont(picked)]);
      } catch (_) {
        botToast(l10n.font_download_failed(picked));
        return;
      }
    }
    ref
        .read(appFontFamilyProvider.notifier)
        .set(picked == defaultFont ? null : picked);
  }
}

class _TabBarRow extends ConsumerWidget {
  const _TabBarRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final choice = ref.watch(tabBarChoiceProvider);
    // A wide window shows the plain bar as tabs at its side.
    final railed =
        choice == null && sizeWantsNavRail(MediaQuery.sizeOf(context));
    return ShioriValueRow<TabBarStyle>(
      icon: Symbols.call_to_action_rounded,
      title: l10n.tab_bar,
      value: railed ? TabBarStyle.plain : ref.watch(tabBarStyleProvider),
      options: [
        ShioriChoice(TabBarStyle.glass, l10n.tab_bar_glass),
        ShioriChoice(TabBarStyle.plain, l10n.tab_bar_plain),
        ShioriChoice(TabBarStyle.small, l10n.tab_bar_small),
      ],
      onChanged: (v) => ref.read(tabBarChoiceProvider.notifier).set(v),
    );
  }
}
