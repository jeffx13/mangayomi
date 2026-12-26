import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'reader_state_provider.g.dart';

/// What manga opens in when no mode was picked for the title.
@riverpod
class DefaultReadingModeState extends _$DefaultReadingModeState {
  @override
  ReaderMode build() {
    ref.watch(settingsRowProvider);
    final settings = settingsRepository.current;
    // Else the one default of before, unless it was never changed.
    return settings.defaultMangaReaderMode ??
        (settings.defaultReaderMode == ReaderMode.vertical
            ? ReaderMode.rtl
            : settings.defaultReaderMode);
  }

  void set(ReaderMode value) {
    state = value;
    settingsRepository.update((s) {
      s.defaultMangaReaderMode = value;
      s.defaultReaderMode = value;
    });
  }
}

/// What long strips open in when no mode was picked for the title.
@riverpod
class StripReadingModeState extends _$StripReadingModeState {
  @override
  ReaderMode build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.defaultStripReaderMode ??
        ReaderMode.webtoon;
  }

  void set(ReaderMode value) {
    state = value;
    settingsRepository.update((s) => s.defaultStripReaderMode = value);
  }
}

@riverpod
class AnimatePageTransitionsState extends _$AnimatePageTransitionsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.animatePageTransitions ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.animatePageTransitions = value);
  }
}

/// Whether a double tap on a page reads it panel by panel instead of zooming.
@riverpod
class DoubleTapPanelsState extends _$DoubleTapPanelsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.doubleTapPanels ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.doubleTapPanels = value);
  }
}

/// When soft pages are drawn sharper.
@riverpod
class SharpenPagesState extends _$SharpenPagesState {
  @override
  SharpenPages build() {
    ref.watch(settingsRowProvider);
    final saved = settingsRepository.current.sharpenPages ?? 0;
    return SharpenPages.values.elementAtOrNull(saved) ?? SharpenPages.off;
  }

  void set(SharpenPages value) {
    state = value;
    settingsRepository.update((s) => s.sharpenPages = value.index);
  }
}

@riverpod
class DoubleTapAnimationSpeedState extends _$DoubleTapAnimationSpeedState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.doubleTapAnimationSpeed ?? 1;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.doubleTapAnimationSpeed = value);
  }
}

@riverpod
class CropBordersState extends _$CropBordersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.cropBorders ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.cropBorders = value);
  }
}

@riverpod
class ScaleTypeState extends _$ScaleTypeState {
  @override
  ScaleType build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.scaleType;
  }

  void set(ScaleType value) {
    state = value;
    settingsRepository.update((s) => s.scaleType = value);
  }
}

@riverpod
class PagePreloadAmountState extends _$PagePreloadAmountState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.pagePreloadAmount ?? 6;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) settingsRepository.update((s) => s.pagePreloadAmount = value);
  }
}

@riverpod
class BackgroundColorState extends _$BackgroundColorState {
  @override
  BackgroundColor build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.backgroundColor;
  }

  void set(BackgroundColor value) {
    state = value;
    settingsRepository.update((s) => s.backgroundColor = value);
  }
}

/// The screen's brightness while a reader is open, 1 to 100, or -1 to
/// leave it to the system.
@riverpod
class ReaderScreenBrightnessState extends _$ReaderScreenBrightnessState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerScreenBrightness ?? -1;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) {
      settingsRepository.update((s) => s.readerScreenBrightness = value);
    }
  }
}

/// How the readers hold the screen: 0 follows the device, 1 portrait,
/// 2 landscape.
@riverpod
class ReaderOrientationState extends _$ReaderOrientationState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerOrientation ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.readerOrientation = value);
  }
}

/// Whether the volume buttons turn the reader's pages.
@riverpod
class VolumeKeysPagingState extends _$VolumeKeysPagingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.volumeKeysPaging ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.volumeKeysPaging = value);
  }
}

/// Whether volume up turns forward rather than back.
@riverpod
class VolumeKeysInvertedState extends _$VolumeKeysInvertedState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.volumeKeysInverted ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.volumeKeysInverted = value);
  }
}

@riverpod
class UsePageTapZonesState extends _$UsePageTapZonesState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.usePageTapZones ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.usePageTapZones = value);
  }
}

@riverpod
class FullScreenReaderState extends _$FullScreenReaderState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.fullScreenReader ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.fullScreenReader = value);
  }
}

@riverpod
class NavigationOrderState extends _$NavigationOrderState {
  final items = [
    '/MangaLibrary',
    '/AnimeLibrary',
    '/NovelLibrary',
    '/updates',
    '/history',
    '/browse',
    '/more',
    '/trackerLibrary',
  ];

  @override
  List<String> build() {
    ref.watch(settingsRowProvider);
    return _checkMissingItems(
      settingsRepository.current.navigationOrder?.toList() ?? [],
    );
  }

  List<String> _checkMissingItems(List<String> navigationOrder) {
    navigationOrder.addAll(
      items.where((e) => !navigationOrder.contains(e)).toList(),
    );
    return navigationOrder;
  }

  void set(List<String> values) {
    state = values;
    settingsRepository.update((s) => s.navigationOrder = values);
  }
}

@riverpod
class HideItemsState extends _$HideItemsState {
  @override
  List<String> build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.hideItems ?? ['/trackerLibrary'];
  }

  void set(List<String> values) {
    state = values;
    settingsRepository.update((s) => s.hideItems = values);
  }
}

@riverpod
class NovelFontSizeState extends _$NovelFontSizeState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelFontSize ?? 14;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.novelFontSize = value);
  }
}

@riverpod
class NovelTextAlignState extends _$NovelTextAlignState {
  @override
  NovelTextAlign build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelTextAlign;
  }

  void set(NovelTextAlign value) {
    state = value;
    settingsRepository.update((s) => s.novelTextAlign = value);
  }
}

@riverpod
class NovelReaderThemeState extends _$NovelReaderThemeState {
  @override
  String build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelReaderTheme ?? '#292832';
  }

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.novelReaderTheme = value);
  }
}

@riverpod
class NovelReaderTextColorState extends _$NovelReaderTextColorState {
  @override
  String build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelReaderTextColor ?? '#CCCCCC';
  }

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.novelReaderTextColor = value);
  }
}

@riverpod
class NovelReaderPaddingState extends _$NovelReaderPaddingState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelReaderPadding ?? 16;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.novelReaderPadding = value);
  }
}

@riverpod
class NovelReaderLineHeightState extends _$NovelReaderLineHeightState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelReaderLineHeight ?? 1.5;
  }

  void set(double value) {
    state = value;
    settingsRepository.update((s) => s.novelReaderLineHeight = value);
  }
}

@riverpod
class NovelFontFamilyState extends _$NovelFontFamilyState {
  @override
  String? build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelFontFamily;
  }

  void set(String? value) {
    state = value;
    settingsRepository.update((s) => s.novelFontFamily = value);
  }
}

@riverpod
class NovelShowScrollPercentageState extends _$NovelShowScrollPercentageState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelShowScrollPercentage ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.novelShowScrollPercentage = value);
  }
}

@riverpod
class NovelRemoveExtraParagraphSpacingState
    extends _$NovelRemoveExtraParagraphSpacingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelRemoveExtraParagraphSpacing ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update(
      (s) => s.novelRemoveExtraParagraphSpacing = value,
    );
  }
}

@riverpod
class NovelTapToScrollState extends _$NovelTapToScrollState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelTapToScroll ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.novelTapToScroll = value);
  }
}

@riverpod
class ShowPagesNumberState extends _$ShowPagesNumberState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showPagesNumber ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showPagesNumber = value);
  }
}

@riverpod
class KeepScreenOnReaderState extends _$KeepScreenOnReaderState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.keepScreenOnReader ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.keepScreenOnReader = value);
  }
}

@riverpod
class WebtoonSidePaddingState extends _$WebtoonSidePaddingState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.webtoonSidePadding ?? 0;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(int value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.webtoonSidePadding = value);
  }
}

@riverpod
class ShowPageGapsState extends _$ShowPageGapsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showPageGaps ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showPageGaps = value);
  }
}

@riverpod
class AutoReadDuplicateChaptersState extends _$AutoReadDuplicateChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.markCopiesRead ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update(
      (s) => s
        ..markCopiesRead = value
        ..autoReadDuplicateChapters = value,
    );
  }
}

@riverpod
class InvertColorsState extends _$InvertColorsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.invertColors ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.invertColors = value);
  }
}

@riverpod
class GrayscaleState extends _$GrayscaleState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.grayscale ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.grayscale = value);
  }
}

@riverpod
class ReaderBrightnessState extends _$ReaderBrightnessState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerBrightness ?? 0.0;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(double value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.readerBrightness = value);
  }
}

@riverpod
class ReaderContrastState extends _$ReaderContrastState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerContrast ?? 1.0;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(double value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.readerContrast = value);
  }
}

@riverpod
class ReaderSaturationState extends _$ReaderSaturationState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerSaturation ?? 1.0;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(double value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.readerSaturation = value);
  }
}

@riverpod
class ReaderNavigationLayoutState extends _$ReaderNavigationLayoutState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerNavigationLayout ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.readerNavigationLayout = value);
  }
}

/// Read aloud's speed, in times a voice's normal pace, 0.5 to 3. Stored as
/// flutter_tts counts it, with 0.5 as normal.
@riverpod
class TtsSpeechRateState extends _$TtsSpeechRateState {
  /// The slowest and the fastest a voice reads.
  static const within = (0.5, 3.0);

  @override
  double build() {
    ref.watch(settingsRowProvider);
    final rate = settingsRepository.current.ttsSpeechRate ?? 0.5;
    return (rate * 2).clamp(within.$1, within.$2);
  }

  void set(double value) {
    state = value;
    settingsRepository.update((s) => s.ttsSpeechRate = value / 2);
  }
}

@riverpod
class TtsReadOnState extends _$TtsReadOnState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.ttsReadOn ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.ttsReadOn = value);
  }
}

@riverpod
class TtsPitchState extends _$TtsPitchState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.ttsPitch ?? 1.0;
  }

  void set(double value) {
    state = value;
    settingsRepository.update((s) => s.ttsPitch = value);
  }
}

@riverpod
class TtsLanguageState extends _$TtsLanguageState {
  @override
  String? build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.ttsLanguage;
  }

  void set(String? value) {
    state = value;
    settingsRepository.update((s) => s.ttsLanguage = value);
  }
}

@riverpod
class SplitWidePagesState extends _$SplitWidePagesState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.splitWidePages ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.splitWidePages = value);
  }
}

@riverpod
class DualPageInvertState extends _$DualPageInvertState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.dualPageInvert ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.dualPageInvert = value);
  }
}

@riverpod
class DualPageRotateToFitState extends _$DualPageRotateToFitState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.dualPageRotateToFit ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.dualPageRotateToFit = value);
  }
}

@riverpod
class DualPageRotateToFitInvertState extends _$DualPageRotateToFitInvertState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.dualPageRotateToFitInvert ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.dualPageRotateToFitInvert = value);
  }
}

@riverpod
class DoublePageSingleFirstPageState extends _$DoublePageSingleFirstPageState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.doublePageSingleFirstPage ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.doublePageSingleFirstPage = value);
  }
}

@riverpod
class DoublePageAutoState extends _$DoublePageAutoState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.doublePageAuto ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.doublePageAuto = value);
  }
}

@riverpod
class NovelDoublePageAutoState extends _$NovelDoublePageAutoState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    final s = settingsRepository.current;
    return s.novelDoublePageAuto ?? s.doublePageAuto ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.novelDoublePageAuto = value);
  }
}

@riverpod
class NovelPagedByDefaultState extends _$NovelPagedByDefaultState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.novelPagedByDefault ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.novelPagedByDefault = value);
  }
}

@riverpod
class LandscapeZoomState extends _$LandscapeZoomState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.landscapeZoom ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.landscapeZoom = value);
  }
}

@riverpod
class ZoomStartPositionState extends _$ZoomStartPositionState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.zoomStartPosition ?? 1;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.zoomStartPosition = value);
  }
}

@riverpod
class NavigateToPanState extends _$NavigateToPanState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.navigateToPan ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.navigateToPan = value);
  }
}

@riverpod
class TappingInversionState extends _$TappingInversionState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.tappingInversion ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.tappingInversion = value);
  }
}

@riverpod
class FlashOnPageChangeState extends _$FlashOnPageChangeState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.flashOnPageChange ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.flashOnPageChange = value);
  }
}

@riverpod
class FlashDurationState extends _$FlashDurationState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.flashDuration ?? 100;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(int value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.flashDuration = value);
  }
}

@riverpod
class FlashIntervalState extends _$FlashIntervalState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.flashInterval ?? 1;
  }

  /// A slider being dragged passes `persist: false` and saves once let go.
  void set(int value, {bool persist = true}) {
    state = value;
    if (persist) settingsRepository.update((s) => s.flashInterval = value);
  }
}

@riverpod
class FlashColorState extends _$FlashColorState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.flashColor ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.flashColor = value);
  }
}

@riverpod
class ShowNavigationOverlayOnStartState
    extends _$ShowNavigationOverlayOnStartState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showNavigationOverlayOnStart ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showNavigationOverlayOnStart = value);
  }
}

@riverpod
class WebtoonDisableZoomOutState extends _$WebtoonDisableZoomOutState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.webtoonDisableZoomOut ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.webtoonDisableZoomOut = value);
  }
}

@riverpod
class WebtoonDoubleTapZoomEnabledState
    extends _$WebtoonDoubleTapZoomEnabledState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.webtoonDoubleTapZoomEnabled ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.webtoonDoubleTapZoomEnabled = value);
  }
}

@riverpod
class ReaderHideThresholdState extends _$ReaderHideThresholdState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.readerHideThreshold ?? 1;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.readerHideThreshold = value);
  }
}

@riverpod
class ChapterSwipeStartActionState extends _$ChapterSwipeStartActionState {
  @override
  ChapterSwipeAction build() {
    ref.watch(settingsRowProvider);
    final idx = settingsRepository.current.chapterSwipeStartAction ?? 0;
    if (idx >= 0 && idx < ChapterSwipeAction.values.length) {
      return ChapterSwipeAction.values[idx];
    }
    return ChapterSwipeAction.toggleBookmark;
  }

  void set(ChapterSwipeAction value) {
    state = value;
    settingsRepository.update((s) => s.chapterSwipeStartAction = value.index);
  }
}

@riverpod
class ChapterSwipeEndActionState extends _$ChapterSwipeEndActionState {
  @override
  ChapterSwipeAction build() {
    ref.watch(settingsRowProvider);
    final idx = settingsRepository.current.chapterSwipeEndAction ?? 1;
    if (idx >= 0 && idx < ChapterSwipeAction.values.length) {
      return ChapterSwipeAction.values[idx];
    }
    return ChapterSwipeAction.toggleRead;
  }

  void set(ChapterSwipeAction value) {
    state = value;
    settingsRepository.update((s) => s.chapterSwipeEndAction = value.index);
  }
}

@riverpod
class SkipReadChaptersState extends _$SkipReadChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.skipReadChapters ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.skipReadChapters = value);
  }
}

@riverpod
class SkipFilteredChaptersState extends _$SkipFilteredChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.skipFilteredChapters ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.skipFilteredChapters = value);
  }
}

@riverpod
class SkipDuplicateChaptersState extends _$SkipDuplicateChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.skipDuplicateChapters ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.skipDuplicateChapters = value);
  }
}

@riverpod
class WarnMissingChaptersState extends _$WarnMissingChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.warnMissingChapters ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.warnMissingChapters = value);
  }
}
