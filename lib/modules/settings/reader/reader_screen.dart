import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/settings/reader/reader_groups.dart';
import 'package:mangayomi/modules/settings/reader/reader_switches.dart';
import 'package:mangayomi/modules/manga_reader/widgets/default_reading_mode_rows.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

class MangaDisplaySettings extends ConsumerWidget {
  const MangaDisplaySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      children: [
        ShioriSettingsGroup(
          children: [
            const DefaultReadingModeRows(),
            ShioriValueRow<ScaleType>(
              title: l10n.scale_type,
              value: ref.watch(scaleTypeStateProvider),
              options: [
                for (final (i, name) in getScaleTypeNames(context).indexed)
                  ShioriChoice(ScaleType.values[i], name),
              ],
              onChanged: (v) =>
                  ref.read(scaleTypeStateProvider.notifier).set(v),
            ),
            ShioriValueRow<BackgroundColor>(
              title: l10n.background_color,
              value: ref.watch(backgroundColorStateProvider),
              options: [
                for (final color in BackgroundColor.values)
                  ShioriChoice(color, getBackgroundColorName(color, context)),
              ],
              description:
                  ref.watch(backgroundColorStateProvider) ==
                      BackgroundColor.automatic
                  ? l10n.background_from_page_hint
                  : null,
              onChanged: (v) =>
                  ref.read(backgroundColorStateProvider.notifier).set(v),
            ),
            const ReaderSwitchRow(ReaderSwitch.fullScreen),
            const ReaderOrientationRow(),
            const ReaderScreenBrightnessRow(),
            const ReaderSwitchRow(ReaderSwitch.showPageNumber),
            const ReaderSwitchRow(ReaderSwitch.keepScreenOn),
            const ReaderSwitchRow(ReaderSwitch.animatePageTransitions),
            const DoubleTapRow(),
            ShioriValueRow<int>(
              title: l10n.double_tap_animation_speed,
              value: ref.watch(doubleTapAnimationSpeedStateProvider),
              options: numberedChoices([
                for (var i = 0; i < 3; i++) getAnimationSpeedName(i, context),
              ]),
              onChanged: (v) => ref
                  .read(doubleTapAnimationSpeedStateProvider.notifier)
                  .set(v),
            ),
          ],
        ),
        const FlashGroup(),
      ],
    );
  }
}

class MangaPagesSettings extends ConsumerWidget {
  const MangaPagesSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pagePreloadAmount = ref.watch(pagePreloadAmountStateProvider);
    return Column(
      children: [
        ShioriSettingsGroup(
          children: [
            const ReaderSwitchRow(ReaderSwitch.cropBorders),
            const SharpenPagesRow(),
            const ReaderSwitchRow(ReaderSwitch.navigateToPan),
            ShioriSliderRow(
              title: l10n.page_preload_amount,
              saveOnEnd: true,
              subtitle: l10n.page_preload_amount_subtitle,
              value: pagePreloadAmount.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              defaultValue: 6,
              onReset: () =>
                  ref.read(pagePreloadAmountStateProvider.notifier).set(6),
              resetTooltip: l10n.reset,
              onChanged: (v) => ref
                  .read(pagePreloadAmountStateProvider.notifier)
                  .set(v.round(), end: false),
              onChangeEnd: (v) => ref
                  .read(pagePreloadAmountStateProvider.notifier)
                  .set(v.round()),
            ),
          ],
        ),
        const PageLayoutGroup(),
        const WebtoonGroup(saveOnEnd: true),
      ],
    );
  }
}

class MangaControlsSettings extends StatelessWidget {
  const MangaControlsSettings({super.key});

  @override
  Widget build(BuildContext context) => const ShioriSettingsGroup(
    children: [ReaderSwitchRow(ReaderSwitch.usePageTapZones), TapZoneRows()],
  );
}

class MangaChapterSettings extends ConsumerWidget {
  const MangaChapterSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      children: [
        ShioriSettingsGroup(
          title: l10n.group_reading,
          children: const [
            ReaderSwitchRow(ReaderSwitch.skipReadChapters),
            ReaderSwitchRow(ReaderSwitch.skipFilteredChapters),
            ReaderSwitchRow(ReaderSwitch.skipDuplicateChapters),
            ReaderSwitchRow(ReaderSwitch.markDuplicateChaptersRead),
            ReaderSwitchRow(ReaderSwitch.warnMissingChapters),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.chapter_swipe_actions,
          children: [
            ShioriValueRow<ChapterSwipeAction>(
              title: l10n.chapter_swipe_start,
              value: ref.watch(chapterSwipeStartActionStateProvider),
              options: _chapterSwipeChoices(context),
              onChanged: (v) => ref
                  .read(chapterSwipeStartActionStateProvider.notifier)
                  .set(v),
            ),
            ShioriValueRow<ChapterSwipeAction>(
              title: l10n.chapter_swipe_end,
              value: ref.watch(chapterSwipeEndActionStateProvider),
              options: _chapterSwipeChoices(context),
              onChanged: (v) =>
                  ref.read(chapterSwipeEndActionStateProvider.notifier).set(v),
            ),
          ],
        ),
      ],
    );
  }
}

String getReaderModeName(ReaderMode readerMode, BuildContext context) {
  return switch (readerMode) {
    ReaderMode.vertical => context.l10n.reading_mode_vertical,
    ReaderMode.verticalContinuous =>
      context.l10n.reading_mode_vertical_continuous,
    ReaderMode.ltr => context.l10n.reading_mode_left_to_right,
    ReaderMode.rtl => context.l10n.reading_mode_right_to_left,
    ReaderMode.horizontalContinuous => context.l10n.horizontal_continious,
    ReaderMode.horizontalContinuousRTL =>
      "${context.l10n.horizontal_continious} (RTL)",
    _ => context.l10n.reading_mode_webtoon,
  };
}

String getBackgroundColorName(
  BackgroundColor backgroundColor,
  BuildContext context,
) {
  return switch (backgroundColor) {
    BackgroundColor.white => context.l10n.white,
    BackgroundColor.grey => context.l10n.grey,
    BackgroundColor.black => context.l10n.black,
    BackgroundColor.automatic => context.l10n.background_from_page,
  };
}

/// For the one taken from the page, what shows where no page gives it.
Color getBackgroundColor(BackgroundColor backgroundColor) {
  return switch (backgroundColor) {
    BackgroundColor.white => Colors.white,
    // shiori: a page background the reader picks
    BackgroundColor.grey => Colors.grey,
    BackgroundColor.black || BackgroundColor.automatic => Colors.black,
  };
}

String getColorFilterBlendModeName(
  ColorFilterBlendMode backgroundColor,
  BuildContext context,
) {
  return switch (backgroundColor) {
    ColorFilterBlendMode.none => context.l10n.blend_mode_default,
    ColorFilterBlendMode.multiply => context.l10n.blend_mode_multiply,
    ColorFilterBlendMode.screen => context.l10n.blend_mode_screen,
    ColorFilterBlendMode.overlay => context.l10n.blend_mode_overlay,
    ColorFilterBlendMode.colorDodge => context.l10n.blend_mode_colorDodge,
    ColorFilterBlendMode.lighten => context.l10n.blend_mode_lighten,
    ColorFilterBlendMode.colorBurn => context.l10n.blend_mode_colorBurn,
    ColorFilterBlendMode.difference => context.l10n.blend_mode_difference,
    ColorFilterBlendMode.saturation => context.l10n.blend_mode_saturation,
    ColorFilterBlendMode.softLight => context.l10n.blend_mode_softLight,
    ColorFilterBlendMode.plus => context.l10n.blend_mode_plus,
    ColorFilterBlendMode.exclusion => context.l10n.blend_mode_exclusion,
    _ => context.l10n.blend_mode_darken,
  };
}

BlendMode getColorFilterBlendMode(
  ColorFilterBlendMode backgroundColor,
  BuildContext context,
) {
  return switch (backgroundColor) {
    ColorFilterBlendMode.none => BlendMode.srcOver,
    ColorFilterBlendMode.multiply => BlendMode.multiply,
    ColorFilterBlendMode.screen => BlendMode.screen,
    ColorFilterBlendMode.overlay => BlendMode.overlay,
    ColorFilterBlendMode.colorDodge => BlendMode.colorDodge,
    ColorFilterBlendMode.lighten => BlendMode.lighten,
    ColorFilterBlendMode.colorBurn => BlendMode.colorBurn,
    ColorFilterBlendMode.difference => BlendMode.difference,
    ColorFilterBlendMode.saturation => BlendMode.saturation,
    ColorFilterBlendMode.softLight => BlendMode.softLight,
    ColorFilterBlendMode.plus => BlendMode.plus,
    ColorFilterBlendMode.exclusion => BlendMode.exclusion,
    _ => BlendMode.darken,
  };
}

String getAnimationSpeedName(int type, BuildContext context) {
  return switch (type) {
    0 => context.l10n.no_animation,
    1 => context.l10n.normal,
    _ => context.l10n.fast,
  };
}

List<String> getScaleTypeNames(BuildContext context) {
  return [
    context.l10n.scale_type_fit_screen,
    context.l10n.scale_type_stretch,
    context.l10n.scale_type_fit_width,
    context.l10n.scale_type_fit_height,
  ];
}

List<ShioriChoice<ChapterSwipeAction>> _chapterSwipeChoices(
  BuildContext context,
) => [
  for (final action in ChapterSwipeAction.values)
    ShioriChoice(action, _chapterSwipeActionName(action, context)),
];

String _chapterSwipeActionName(
  ChapterSwipeAction action,
  BuildContext context,
) {
  return switch (action) {
    ChapterSwipeAction.toggleBookmark =>
      context.l10n.chapter_swipe_toggle_bookmark,
    ChapterSwipeAction.toggleRead => context.l10n.chapter_swipe_toggle_read,
    ChapterSwipeAction.download => context.l10n.chapter_swipe_download,
    ChapterSwipeAction.disabled => context.l10n.chapter_swipe_disabled,
  };
}
