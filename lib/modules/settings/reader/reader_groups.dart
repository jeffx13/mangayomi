import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/settings/reader/reader_switches.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

// The rows the reader's own sheet and Settings › Reader both show.

/// [names] as choices numbered in their order, as the reader stores them.
List<ShioriChoice<int>> numberedChoices(List<String> names) => [
  for (final (i, name) in names.indexed) ShioriChoice(i, name),
];

/// What a double tap on a page does.
class DoubleTapRow extends ConsumerWidget {
  const DoubleTapRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ShioriValueRow<bool>(
      title: l10n.double_tap,
      value: ref.watch(doubleTapPanelsStateProvider),
      options: [
        ShioriChoice(false, l10n.zoom),
        ShioriChoice(true, l10n.panel_by_panel),
      ],
      onChanged: (v) => ref.read(doubleTapPanelsStateProvider.notifier).set(v),
    );
  }
}

class SharpenPagesRow extends ConsumerWidget {
  const SharpenPagesRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ShioriValueRow<SharpenPages>(
      title: l10n.sharpen_pages,
      value: ref.watch(sharpenPagesStateProvider),
      options: [
        ShioriChoice(SharpenPages.off, l10n.off),
        ShioriChoice(SharpenPages.automatic, l10n.automaic),
        ShioriChoice(SharpenPages.on, l10n.on),
      ],
      onChanged: (v) => ref.read(sharpenPagesStateProvider.notifier).set(v),
    );
  }
}

class FlashGroup extends ConsumerWidget {
  const FlashGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final interval = ref.watch(flashIntervalStateProvider);
    final duration = ref.watch(flashDurationStateProvider);
    return ShioriSettingsGroup(
      title: l10n.flash_on_page_change,
      children: [
        const ReaderSwitchRow(ReaderSwitch.flashOnPageChange),
        if (ref.watch(flashOnPageChangeStateProvider)) ...[
          ShioriValueRow<int>(
            title: l10n.flash_color,
            value: ref.watch(flashColorStateProvider),
            options: numberedChoices([
              l10n.flash_color_black,
              l10n.flash_color_white,
              l10n.flash_color_white_black,
            ]),
            onChanged: (v) => ref.read(flashColorStateProvider.notifier).set(v),
          ),
          ShioriSliderRow(
            title: l10n.flash_frequency,
            value: interval.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            valueLabel: (v) => l10n.every_n_pages(v.round()),
            defaultValue: 1,
            onReset: () => ref.read(flashIntervalStateProvider.notifier).set(1),
            resetTooltip: l10n.reset,
            onChanged: (v) => ref
                .read(flashIntervalStateProvider.notifier)
                .set(v.round(), persist: false),
            onChangeEnd: (v) =>
                ref.read(flashIntervalStateProvider.notifier).set(v.round()),
          ),
          ShioriSliderRow(
            title: l10n.flash_length,
            value: duration.toDouble(),
            min: 50,
            max: 500,
            divisions: 9,
            valueLabel: (v) => l10n.n_milliseconds(v.round()),
            defaultValue: 100,
            onReset: () =>
                ref.read(flashDurationStateProvider.notifier).set(100),
            resetTooltip: l10n.reset,
            onChanged: (v) => ref
                .read(flashDurationStateProvider.notifier)
                .set(v.round(), persist: false),
            onChangeEnd: (v) =>
                ref.read(flashDurationStateProvider.notifier).set(v.round()),
          ),
        ],
      ],
    );
  }
}

class PageLayoutGroup extends ConsumerWidget {
  const PageLayoutGroup({super.key, this.paged = true});

  /// Whether what only turned pages do is offered.
  final bool paged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final landscapeZoom = ref.watch(landscapeZoomStateProvider);
    return ShioriSettingsGroup(
      title: l10n.page_layout,
      children: [
        const ReaderSwitchRow(ReaderSwitch.splitWidePages),
        if (ref.watch(splitWidePagesStateProvider))
          const ReaderSwitchRow(ReaderSwitch.dualPageInvert),
        const ReaderSwitchRow(ReaderSwitch.dualPageRotateToFit),
        if (ref.watch(dualPageRotateToFitStateProvider))
          const ReaderSwitchRow(ReaderSwitch.dualPageRotateToFitInvert),
        const ReaderSwitchRow(ReaderSwitch.doublePageSingleFirstPage),
        const ReaderSwitchRow(ReaderSwitch.doublePageAuto),
        if (paged) const ReaderSwitchRow(ReaderSwitch.landscapeZoom),
        if (paged && landscapeZoom)
          ShioriValueRow<int>(
            title: l10n.zoom_start_position,
            value: ref.watch(zoomStartPositionStateProvider),
            options: numberedChoices([
              l10n.zoom_start_left,
              l10n.zoom_start_right,
              l10n.zoom_start_center,
            ]),
            onChanged: (v) =>
                ref.read(zoomStartPositionStateProvider.notifier).set(v),
          ),
      ],
    );
  }
}

class WebtoonGroup extends ConsumerWidget {
  const WebtoonGroup({
    super.key,
    this.saveOnEnd = false,
    this.children = const [],
  });

  /// Whether the padding waits for the drag to end: in Settings there is no
  /// page to watch it on.
  final bool saveOnEnd;

  /// Rows of the caller's own, after the shared ones.
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sidePadding = ref.watch(webtoonSidePaddingStateProvider);
    return ShioriSettingsGroup(
      title: l10n.reading_mode_webtoon,
      children: [
        const ReaderSwitchRow(ReaderSwitch.webtoonDisableZoomOut),
        const ReaderSwitchRow(ReaderSwitch.webtoonDoubleTapZoom),
        const ReaderSwitchRow(ReaderSwitch.showPageGaps),
        ShioriSliderRow(
          title: l10n.webtoon_side_padding,
          saveOnEnd: saveOnEnd,
          value: sidePadding.toDouble(),
          min: 0,
          max: 50,
          divisions: 50,
          valueLabel: (v) => '${v.round()}%',
          defaultValue: 0,
          onReset: () =>
              ref.read(webtoonSidePaddingStateProvider.notifier).set(0),
          resetTooltip: l10n.reset,
          onChanged: (v) => ref
              .read(webtoonSidePaddingStateProvider.notifier)
              .set(v.round(), persist: false),
          onChangeEnd: (v) =>
              ref.read(webtoonSidePaddingStateProvider.notifier).set(v.round()),
        ),
        ...children,
      ],
    );
  }
}

class TapZoneRows extends ConsumerWidget {
  const TapZoneRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tapZones = ref.watch(usePageTapZonesStateProvider);
    final needsTapZones = tapZones ? null : l10n.needs_page_tap_zones;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriValueRow<int>(
          title: l10n.navigation_layout,
          value: ref.watch(readerNavigationLayoutStateProvider),
          options: numberedChoices([
            l10n.nav_layout_default,
            l10n.nav_layout_l_shaped,
            l10n.nav_layout_kindle,
            l10n.nav_layout_edge,
            l10n.nav_layout_right_and_left,
            l10n.nav_layout_disabled,
          ]),
          description: needsTapZones,
          onChanged: tapZones
              ? (v) => ref
                    .read(readerNavigationLayoutStateProvider.notifier)
                    .set(v)
              : null,
        ),
        ShioriValueRow<int>(
          title: l10n.tapping_inversion,
          value: ref.watch(tappingInversionStateProvider),
          options: numberedChoices([
            l10n.tapping_inversion_none,
            l10n.tapping_inversion_horizontal,
            l10n.tapping_inversion_vertical,
            l10n.tapping_inversion_both,
          ]),
          description: needsTapZones,
          onChanged: tapZones
              ? (v) => ref.read(tappingInversionStateProvider.notifier).set(v)
              : null,
        ),
        ShioriValueRow<int>(
          title: l10n.reader_hide_threshold,
          value: ref.watch(readerHideThresholdStateProvider),
          options: numberedChoices([
            l10n.reader_hide_threshold_highest,
            l10n.reader_hide_threshold_high,
            l10n.reader_hide_threshold_low,
            l10n.reader_hide_threshold_lowest,
          ]),
          onChanged: (v) =>
              ref.read(readerHideThresholdStateProvider.notifier).set(v),
        ),
        const ReaderSwitchRow(ReaderSwitch.showNavigationOverlayOnStart),
        if (VolumeKeys.isSupported) ...[
          const ReaderSwitchRow(ReaderSwitch.volumeKeysPaging),
          if (ref.watch(volumeKeysPagingStateProvider))
            const ReaderSwitchRow(ReaderSwitch.volumeKeysInverted),
        ],
      ],
    );
  }
}
