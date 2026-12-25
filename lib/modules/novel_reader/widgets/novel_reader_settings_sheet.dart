import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/providers/app_font_family.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_reader_fonts.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_settings_controls.dart';

class ReaderSettingsTab extends ConsumerStatefulWidget {
  final NovelReaderController? readerController;
  final ReaderMode? currentReaderMode;
  final ValueChanged<ReaderMode>? onReaderModeChanged;
  final PageMode? currentPageMode;
  final ValueChanged<PageMode>? onPageModeChanged;

  const ReaderSettingsTab({
    super.key,
    this.readerController,
    this.currentReaderMode,
    this.onReaderModeChanged,
    this.currentPageMode,
    this.onPageModeChanged,
  });

  @override
  ConsumerState<ReaderSettingsTab> createState() => _ReaderSettingsTabState();
}

class _ReaderSettingsTabState extends ConsumerState<ReaderSettingsTab> {
  late ReaderMode _readerMode;
  late PageMode? _pageMode;

  // Held while a slider is dragged; the setting is saved when it lets go.
  double? _dragFontSize;
  double? _dragPadding;
  double? _dragLineHeight;

  @override
  void initState() {
    super.initState();
    _readerMode = widget.currentReaderMode ?? _defaultReaderMode();
    _pageMode = widget.currentPageMode;
  }

  /// Without a title: the mode a novel opens in until it gets its own.
  ReaderMode _defaultReaderMode() => ref.read(novelPagedByDefaultStateProvider)
      ? ReaderMode.ltr
      : ReaderMode.verticalContinuous;

  void _chooseReaderMode(ReaderMode mode) {
    setState(() => _readerMode = mode);
    final controller = widget.readerController;
    if (controller == null) {
      ref
          .read(novelPagedByDefaultStateProvider.notifier)
          .set(!mode.isContinuous);
      return;
    }
    controller.setReaderMode(mode);
    widget.onReaderModeChanged?.call(mode);
  }

  void _choosePageMode(PageMode mode) {
    setState(() => _pageMode = mode);
    ref.read(novelDoublePageAutoStateProvider.notifier).set(false);
    widget.readerController?.setPageMode(mode);
    widget.onPageModeChanged?.call(mode);
  }

  @override
  void didUpdateWidget(covariant ReaderSettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentReaderMode != oldWidget.currentReaderMode) {
      _readerMode = widget.currentReaderMode ?? _defaultReaderMode();
    }
    if (widget.currentPageMode != oldWidget.currentPageMode) {
      _pageMode = widget.currentPageMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = ref.watch(novelReaderPaddingStateProvider);
    final lineHeight = ref.watch(novelReaderLineHeightStateProvider);
    final textAlign = ref.watch(novelTextAlignStateProvider);
    final backgroundColor = ref.watch(novelReaderThemeStateProvider);
    final textColor = ref.watch(novelReaderTextColorStateProvider);
    final fontFamilyKey = ref.watch(novelFontFamilyStateProvider);
    final fontSize = ref.watch(novelFontSizeStateProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: ShioriSpace.s16),
      child: Column(
        children: [
          NovelSettingSection(
            title: context.l10n.theme,
            child: Column(
              children: [
                Row(
                  spacing: ShioriSpace.s8,
                  children: [
                    for (final (label, page, text) in [
                      (context.l10n.theme_dark, '#292832', '#CCCCCC'),
                      (context.l10n.theme_light, '#FFFFFF', '#000000'),
                      (context.l10n.theme_black, '#000000', '#FFFFFF'),
                      (context.l10n.theme_sepia, '#F5E6D3', '#5F4B32'),
                    ])
                      Expanded(
                        child: NovelThemeButton(
                          backgroundColor: page,
                          textColor: text,
                          label: label,
                          isSelected: backgroundColor == page,
                          onTap: () {
                            ref
                                .read(novelReaderThemeStateProvider.notifier)
                                .set(page);
                            ref
                                .read(
                                  novelReaderTextColorStateProvider.notifier,
                                )
                                .set(text);
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: ShioriSpace.s12),
                Row(
                  children: [
                    Expanded(
                      child: NovelColorPicker(
                        label: context.l10n.background,
                        color: backgroundColor,
                        onColorChanged: (color) {
                          ref
                              .read(novelReaderThemeStateProvider.notifier)
                              .set(color);
                        },
                      ),
                    ),
                    const SizedBox(width: ShioriSpace.s8),
                    Expanded(
                      child: NovelColorPicker(
                        label: context.l10n.text,
                        color: textColor,
                        onColorChanged: (color) {
                          ref
                              .read(novelReaderTextColorStateProvider.notifier)
                              .set(color);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          NovelSettingSection(
            title: context.l10n.text_align,
            child: Row(
              spacing: ShioriSpace.s8,
              children: [
                for (final (align, icon, label) in [
                  (
                    NovelTextAlign.left,
                    Symbols.format_align_left_rounded,
                    context.l10n.text_align_left,
                  ),
                  (
                    NovelTextAlign.center,
                    Symbols.format_align_center_rounded,
                    context.l10n.text_align_center,
                  ),
                  (
                    NovelTextAlign.right,
                    Symbols.format_align_right_rounded,
                    context.l10n.text_align_right,
                  ),
                  (
                    NovelTextAlign.block,
                    Symbols.format_align_justify_rounded,
                    context.l10n.text_align_justify,
                  ),
                ])
                  Expanded(
                    child: NovelAlignButton(
                      icon: icon,
                      label: label,
                      isSelected: textAlign == align,
                      onTap: () => ref
                          .read(novelTextAlignStateProvider.notifier)
                          .set(align),
                    ),
                  ),
              ],
            ),
          ),
          NovelSettingSection(
            title: context.l10n.display,
            inset: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShioriSliderRow(
                  icon: Symbols.format_size_rounded,
                  title: context.l10n.font_size,
                  value: (_dragFontSize ?? fontSize.toDouble()).clamp(8, 40),
                  min: 8,
                  max: 40,
                  divisions: 32,
                  valueLabel: (v) => '${v.round()} px',
                  stepTooltips: (context.l10n.decrease, context.l10n.increase),
                  defaultValue: 14,
                  onReset: () =>
                      ref.read(novelFontSizeStateProvider.notifier).set(14),
                  resetTooltip: context.l10n.reset,
                  onChanged: (v) => setState(() => _dragFontSize = v),
                  onChangeEnd: (v) {
                    _dragFontSize = null;
                    ref
                        .read(novelFontSizeStateProvider.notifier)
                        .set(v.round());
                  },
                ),
                ShioriSliderRow(
                  icon: Symbols.space_bar_rounded,
                  title: context.l10n.padding,
                  value: _dragPadding ?? padding.toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 50,
                  valueLabel: (v) => '${v.round()} px',
                  defaultValue: 16,
                  onReset: () => ref
                      .read(novelReaderPaddingStateProvider.notifier)
                      .set(16),
                  resetTooltip: context.l10n.reset,
                  onChanged: (v) => setState(() => _dragPadding = v),
                  onChangeEnd: (v) {
                    _dragPadding = null;
                    ref
                        .read(novelReaderPaddingStateProvider.notifier)
                        .set(v.round());
                  },
                ),
                ShioriSliderRow(
                  icon: Symbols.height_rounded,
                  title: context.l10n.line_height,
                  value: _dragLineHeight ?? lineHeight,
                  min: 1,
                  max: 3,
                  divisions: 20,
                  valueLabel: (v) => v.toStringAsFixed(1),
                  defaultValue: 1.5,
                  onReset: () => ref
                      .read(novelReaderLineHeightStateProvider.notifier)
                      .set(1.5),
                  resetTooltip: context.l10n.reset,
                  onChanged: (v) => setState(() => _dragLineHeight = v),
                  onChangeEnd: (v) {
                    _dragLineHeight = null;
                    ref
                        .read(novelReaderLineHeightStateProvider.notifier)
                        .set(v);
                  },
                ),
              ],
            ),
          ),
          NovelSettingSection(
            title: context.l10n.font,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final option in novelReaderFontOptions)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s8,
                      vertical: 2,
                    ),
                    labelStyle: context.shiori.text.meta,
                    label: Text(
                      option.key == null
                          ? ref.watch(
                                  appFontFamilyProvider.select((t) => t.$1),
                                ) ??
                                context.l10n.default0
                          : option.label,
                    ),
                    selected: fontFamilyKey == option.key,
                    onSelected: (_) {
                      ref
                          .read(novelFontFamilyStateProvider.notifier)
                          .set(option.key);
                    },
                  ),
              ],
            ),
          ),
          NovelSettingSection(
            title: context.l10n.reading_mode,
            child: Row(
              children: [
                Expanded(
                  child: NovelModeChipButton(
                    icon: Symbols.swap_vert_rounded,
                    label: context.l10n.reading_mode_vertical_continuous,
                    isSelected: _readerMode.isContinuous,
                    onTap: () =>
                        _chooseReaderMode(ReaderMode.verticalContinuous),
                  ),
                ),
                const SizedBox(width: ShioriSpace.s8),
                Expanded(
                  child: NovelModeChipButton(
                    icon: Symbols.auto_stories_rounded,
                    label: context.l10n.reading_mode_left_to_right,
                    isSelected: !_readerMode.isContinuous,
                    onTap: () => _chooseReaderMode(ReaderMode.ltr),
                  ),
                ),
              ],
            ),
          ),

          if (!_readerMode.isContinuous) ...[
            Builder(
              builder: (context) {
                final doublePageAuto = ref.watch(
                  novelDoublePageAutoStateProvider,
                );
                final orientation = MediaQuery.orientationOf(context);
                final effectivePageMode = doublePageAuto
                    ? (orientation == Orientation.landscape
                          ? PageMode.doublePage
                          : PageMode.onePage)
                    : (_pageMode ?? PageMode.onePage);

                return NovelSettingSection(
                  title: context.l10n.page_mode,
                  inset: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.readerController != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            ShioriSpace.s16,
                            0,
                            ShioriSpace.s16,
                            ShioriSpace.s8,
                          ),
                          child: Row(
                            spacing: ShioriSpace.s8,
                            children: [
                              for (final (mode, icon, label) in [
                                (
                                  PageMode.onePage,
                                  Symbols.article_rounded,
                                  context.l10n.single_page,
                                ),
                                (
                                  PageMode.doublePage,
                                  Symbols.auto_stories_rounded,
                                  context.l10n.double_page,
                                ),
                              ])
                                Expanded(
                                  child: NovelModeChipButton(
                                    icon: icon,
                                    label: label,
                                    isSelected: effectivePageMode == mode,
                                    onTap: () => _choosePageMode(mode),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ShioriSwitchRow(
                        title: context.l10n.double_page_auto,
                        icon: Symbols.screen_rotation_rounded,
                        value: doublePageAuto,
                        onChanged: (value) {
                          ref
                              .read(novelDoublePageAutoStateProvider.notifier)
                              .set(value);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
