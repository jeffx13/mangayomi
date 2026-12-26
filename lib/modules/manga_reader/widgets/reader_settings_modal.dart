import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/settings/reader/reader_groups.dart';
import 'package:mangayomi/modules/settings/reader/reader_switches.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_gestures.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_picker.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/providers/color_filter_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The manga reader's settings sheet.
class ReaderSettingsModal {
  static Future<void> show({
    required BuildContext context,
    required ValueListenable<ReaderMode> mode,
    required ValueNotifier<bool> autoScrollPage,
    required ValueNotifier<bool> autoScroll,
    required ValueNotifier<double> pageOffset,
    required ValueChanged<ReaderMode> onReaderModeChanged,
    required ValueChanged<ReaderMode> onSetDefaultMode,
    required VoidCallback onUseDefaultMode,
    required void Function(bool enabled, double offset) onAutoScrollSave,
    required VoidCallback onAutoPageScroll,
    required Manga manga,
    required VoidCallback onAllSettings,
  }) async {
    // Pause auto-scroll while settings are open
    final autoScrollWasRunning = autoScroll.value;
    if (autoScrollWasRunning) {
      autoScroll.value = false;
    }

    final l10n = l10nLocalizations(context)!;
    // On while the custom filter is, so the sheet lets the page show through
    // on that tab and the filter can be set by eye.
    final filterOn = ValueNotifier(false);

    await showTabbedSheet(
      context,
      of: SheetOf.mangaReader,
      tabs: [
        Tab(text: l10n.reading_mode),
        Tab(text: l10n.general),
        Tab(text: l10n.custom_filter),
      ],
      children: [
        ListenableBuilder(
          listenable: mode,
          builder: (_, _) => _ReadingModeTab(
            manga: manga,
            mode: mode,
            autoScrollPage: autoScrollPage,
            pageOffset: pageOffset,
            onReaderModeChanged: onReaderModeChanged,
            onSetDefaultMode: onSetDefaultMode,
            onUseDefaultMode: onUseDefaultMode,
            onAutoScrollSave: onAutoScrollSave,
            onAutoScroll: (val) {
              autoScroll.value = val;
            },
          ),
        ),

        ListenableBuilder(
          listenable: mode,
          builder: (_, _) =>
              _GeneralTab(onAllSettings: onAllSettings, mode: mode),
        ),

        _CustomFilterTab(filterOn: filterOn),
      ],
      fullWidth: true,
      // The page stays in sight: every setting here changes it.
      besideWhenWide: true,
      dimBehind: false,
      seeThroughTab: 2,
      seeThrough: filterOn,
    );

    // Resume auto-scroll if it was running
    if (autoScrollWasRunning || autoScroll.value) {
      if (autoScrollPage.value) {
        onAutoPageScroll();
        autoScroll.value = true;
      }
    }
  }
}

class _ReadingModeTab extends ConsumerStatefulWidget {
  final ValueListenable<ReaderMode> mode;
  final ValueNotifier<bool> autoScrollPage;
  final ValueNotifier<double> pageOffset;
  final ValueChanged<ReaderMode> onReaderModeChanged;
  final ValueChanged<ReaderMode> onSetDefaultMode;
  final VoidCallback onUseDefaultMode;
  final void Function(bool enabled, double offset) onAutoScrollSave;
  final void Function(bool val) onAutoScroll;
  final Manga manga;

  const _ReadingModeTab({
    required this.manga,
    required this.mode,
    required this.autoScrollPage,
    required this.pageOffset,
    required this.onReaderModeChanged,
    required this.onSetDefaultMode,
    required this.onUseDefaultMode,
    required this.onAutoScrollSave,
    required this.onAutoScroll,
  });

  @override
  ConsumerState<_ReadingModeTab> createState() => _ReadingModeTabState();
}

class _ReadingModeTabState extends ConsumerState<_ReadingModeTab> {
  @override
  Widget build(BuildContext context) {
    final _ReadingModeTab(
      :manga,
      :mode,
      :autoScrollPage,
      :pageOffset,
      :onReaderModeChanged,
      :onSetDefaultMode,
      :onUseDefaultMode,
      :onAutoScrollSave,
      :onAutoScroll,
    ) = widget;
    final l10n = context.l10n;
    final readerMode = mode.value;
    final continuous = readerMode.isContinuous;

    // The sheet scrolls; a tab is a column, not a list of its own.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SeriesReaderModePicker(
            manga: manga,
            mode: readerMode,
            onChanged: onReaderModeChanged,
            // Built anew though the mode may stay: the title has none of
            // its own now.
            onUseDefault: () => setState(onUseDefaultMode),
            onSetDefault: () => setState(() => onSetDefaultMode(readerMode)),
          ),
          const SizedBox(height: ShioriSpace.s8),
          // Grouped as in Settings › Reader, so a switch is found in the
          // same place in both.
          ShioriSettingsGroup(
            title: l10n.group_reading,
            children: [
              const ReaderSwitchRow(ReaderSwitch.cropBorders),
              const SharpenPagesRow(),
              if (!continuous) ...[
                const DoubleTapRow(),
                const ReaderSwitchRow(ReaderSwitch.navigateToPan),
              ],
              const ReaderSwitchRow(ReaderSwitch.usePageTapZones),
              const ReaderSwitchRow(ReaderSwitch.keepScreenOn),
            ],
          ),
          if (continuous)
            WebtoonGroup(
              children: [
                if (readerMode.isVerticalContinuous)
                  ValueListenableBuilder(
                    valueListenable: autoScrollPage,
                    builder: (context, enabled, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShioriSwitchRow(
                          icon: Symbols.timer_rounded,
                          title: l10n.auto_scroll,
                          value: enabled,
                          onChanged: (val) {
                            onAutoScrollSave(val, pageOffset.value);
                            autoScrollPage.value = val;
                            onAutoScroll(val);
                          },
                        ),
                        if (enabled)
                          ValueListenableBuilder(
                            valueListenable: pageOffset,
                            builder: (context, speed, _) => ShioriSliderRow(
                              title: l10n.speed,
                              value: speed.clamp(2.0, 30.0),
                              min: 2,
                              max: 30,
                              divisions: 28,
                              onChanged: (val) => pageOffset.value = val,
                              onChangeEnd: (val) =>
                                  onAutoScrollSave(enabled, val),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          PageLayoutGroup(paged: !continuous),
        ],
      ),
    );
  }
}

/// What is changed while reading; the rest lives in Settings.
class _GeneralTab extends ConsumerWidget {
  const _GeneralTab({required this.onAllSettings, required this.mode});

  final VoidCallback onAllSettings;
  final ValueListenable<ReaderMode> mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final continuous = mode.value.isContinuous;
    final scaleType = ref.watch(scaleTypeStateProvider);
    final backgroundColor = ref.watch(backgroundColorStateProvider);
    final scaleNames = getScaleTypeNames(context);

    // The sheet scrolls; a tab is a column, not a list of its own.
    return Padding(
      padding: const EdgeInsets.only(
        top: ShioriSpace.s8,
        bottom: ShioriSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // This sheet holds what is changed while reading; the rest lives in
          // Settings, one tap away rather than out of sight.
          ShioriSettingsGroup(
            children: [
              ShioriSettingRow(
                icon: Symbols.settings_rounded,
                title: l10n.all_reader_settings,
                trailing: const ShioriRowArrow(),
                onTap: onAllSettings,
              ),
              // Where a keyboard can be found, what it does here.
              if (isDesktop)
                ShioriSettingRow(
                  icon: Symbols.keyboard_rounded,
                  title: l10n.keyboard_shortcuts,
                  trailing: const ShioriRowArrow(),
                  onTap: () => showReaderShortcuts(
                    context,
                    bindings: ref.read(keyBindingsStateProvider),
                  ),
                ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.display,
            children: [
              ShioriValueRow<BackgroundColor>(
                title: l10n.background_color,
                value: backgroundColor,
                options: [
                  for (final color in BackgroundColor.values)
                    ShioriChoice(color, getBackgroundColorName(color, context)),
                ],
                description: backgroundColor == BackgroundColor.automatic
                    ? l10n.background_from_page_hint
                    : null,
                onChanged: (v) =>
                    ref.read(backgroundColorStateProvider.notifier).set(v),
              ),
              // A strip's pages are as wide as the strip: nothing to scale.
              if (!continuous)
                ShioriValueRow<ScaleType>(
                  title: l10n.scale_type,
                  value: scaleType,
                  options: [
                    for (final (i, name) in scaleNames.indexed)
                      ShioriChoice(ScaleType.values[i], name),
                  ],
                  onChanged: (v) =>
                      ref.read(scaleTypeStateProvider.notifier).set(v),
                ),
              const ReaderSwitchRow(ReaderSwitch.fullScreen),
              const ReaderOrientationRow(),
              const ReaderScreenBrightnessRow(),
              const ReaderSwitchRow(ReaderSwitch.showPageNumber),
              const ReaderSwitchRow(ReaderSwitch.animatePageTransitions),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.settings_tab_controls,
            children: const [TapZoneRows()],
          ),
          const FlashGroup(),
        ],
      ),
    );
  }
}

/// The page's colours: quick enhancements, then a custom RGBA filter.
class _CustomFilterTab extends ConsumerWidget {
  const _CustomFilterTab({required this.filterOn});

  final ValueNotifier<bool> filterOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final customColorFilter = ref.watch(customColorFilterStateProvider);
    final enableCustomColorFilter = ref.watch(
      enableCustomColorFilterStateProvider,
    );
    // Told after the frame, as the sheet around this tab listens to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) filterOn.value = enableCustomColorFilter;
    });
    final colorFilterBlendMode = ref.watch(colorFilterBlendModeStateProvider);
    final invertColors = ref.watch(invertColorsStateProvider);
    final grayscale = ref.watch(grayscaleStateProvider);
    final brightness = ref.watch(readerBrightnessStateProvider);
    final contrast = ref.watch(readerContrastStateProvider);
    final saturation = ref.watch(readerSaturationStateProvider);

    int r = customColorFilter?.r ?? 0;
    int g = customColorFilter?.g ?? 0;
    int b = customColorFilter?.b ?? 0;
    int a = customColorFilter?.a ?? 0;
    final filter = ref.read(customColorFilterStateProvider.notifier);

    ShioriSliderRow enhancement(
      String label,
      double value,
      double min,
      double max,
      double defaultValue,
      void Function(double value, {bool persist}) set,
    ) => ShioriSliderRow(
      title: label,
      value: value,
      min: min,
      max: max,
      valueLabel: (v) => v.toStringAsFixed(1),
      defaultValue: defaultValue,
      onReset: () => set(defaultValue),
      resetTooltip: l10n.reset,
      onChanged: (v) => set(v, persist: false),
      onChangeEnd: set,
    );

    // The sheet scrolls; a tab is a column, not a list of its own.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ShioriSettingsGroup(
            title: l10n.color_enhancements,
            children: [
              ShioriSwitchRow(
                title: l10n.invert_colors,
                value: invertColors,
                onChanged: (v) =>
                    ref.read(invertColorsStateProvider.notifier).set(v),
              ),
              ShioriSwitchRow(
                title: l10n.grayscale,
                value: grayscale,
                onChanged: (v) =>
                    ref.read(grayscaleStateProvider.notifier).set(v),
              ),
              enhancement(
                l10n.brightness,
                brightness,
                -1,
                1,
                0,
                ref.read(readerBrightnessStateProvider.notifier).set,
              ),
              enhancement(
                l10n.contrast,
                contrast,
                0,
                2,
                1,
                ref.read(readerContrastStateProvider.notifier).set,
              ),
              enhancement(
                l10n.saturation,
                saturation,
                0,
                2,
                1,
                ref.read(readerSaturationStateProvider.notifier).set,
              ),
            ],
          ),
          ShioriSettingsGroup(
            children: [
              ShioriSwitchRow(
                title: l10n.custom_color_filter,
                value: enableCustomColorFilter,
                onChanged: (v) => ref
                    .read(enableCustomColorFilterStateProvider.notifier)
                    .set(v),
              ),
              if (enableCustomColorFilter) ...[
                _FilterSwatch(a: a, r: r, g: g, b: b),
                for (final (label, value, apply)
                    in <(String, int, void Function(int, bool))>[
                      (
                        l10n.color_red,
                        r,
                        (v, end) => filter.set(a, v, g, b, end),
                      ),
                      (
                        l10n.color_green,
                        g,
                        (v, end) => filter.set(a, r, v, b, end),
                      ),
                      (
                        l10n.color_blue,
                        b,
                        (v, end) => filter.set(a, r, g, v, end),
                      ),
                    ])
                  ShioriSliderRow(
                    title: label,
                    value: value.toDouble(),
                    min: 0,
                    max: 255,
                    divisions: 255,
                    valueLabel: (v) => '${v.round()}',
                    onChanged: (v) => apply(v.round(), false),
                    onChangeEnd: (v) => apply(v.round(), true),
                  ),
                ShioriSliderRow(
                  title: l10n.color_opacity,
                  value: a.toDouble(),
                  min: 0,
                  max: 255,
                  divisions: 255,
                  valueLabel: (v) => '${(v / 255 * 100).round()}%',
                  onChanged: (v) => filter.set(v.round(), r, g, b, false),
                  onChangeEnd: (v) => filter.set(v.round(), r, g, b, true),
                ),
                ShioriValueRow<ColorFilterBlendMode>(
                  title: l10n.color_filter_blend_mode,
                  value: colorFilterBlendMode,
                  options: [
                    for (final mode in ColorFilterBlendMode.values)
                      ShioriChoice(
                        mode,
                        getColorFilterBlendModeName(mode, context),
                      ),
                  ],
                  onChanged: (v) => ref
                      .read(colorFilterBlendModeStateProvider.notifier)
                      .set(v),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The custom filter's colour as it will lie over the page, with its code.
class _FilterSwatch extends StatelessWidget {
  const _FilterSwatch({
    required this.a,
    required this.r,
    required this.g,
    required this.b,
  });

  final int a, r, g, b;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    String hex(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s8,
      ),
      child: Row(
        spacing: ShioriSpace.s12,
        children: [
          // On a light ground, so a faint filter still shows.
          Container(
            width: tokens.scaled(40),
            height: tokens.scaled(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(ShioriShape.card),
              border: Border.all(color: tokens.color.hairline),
            ),
            foregroundDecoration: BoxDecoration(
              color: Color.fromARGB(a, r, g, b),
              borderRadius: BorderRadius.circular(ShioriShape.card),
            ),
          ),
          Text(
            '#${hex(a)}${hex(r)}${hex(g)}${hex(b)}',
            style: tokens.text.row.copyWith(
              color: tokens.color.fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
