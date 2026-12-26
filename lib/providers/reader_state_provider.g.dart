// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What manga opens in when no mode was picked for the title.

@ProviderFor(DefaultReadingModeState)
final defaultReadingModeStateProvider = DefaultReadingModeStateProvider._();

/// What manga opens in when no mode was picked for the title.
final class DefaultReadingModeStateProvider
    extends $NotifierProvider<DefaultReadingModeState, ReaderMode> {
  /// What manga opens in when no mode was picked for the title.
  DefaultReadingModeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultReadingModeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultReadingModeStateHash();

  @$internal
  @override
  DefaultReadingModeState create() => DefaultReadingModeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderMode>(value),
    );
  }
}

String _$defaultReadingModeStateHash() =>
    r'7be8a41ef8b014f881e90386076b20ae7cebedd5';

/// What manga opens in when no mode was picked for the title.

abstract class _$DefaultReadingModeState extends $Notifier<ReaderMode> {
  ReaderMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReaderMode, ReaderMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReaderMode, ReaderMode>,
              ReaderMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What long strips open in when no mode was picked for the title.

@ProviderFor(StripReadingModeState)
final stripReadingModeStateProvider = StripReadingModeStateProvider._();

/// What long strips open in when no mode was picked for the title.
final class StripReadingModeStateProvider
    extends $NotifierProvider<StripReadingModeState, ReaderMode> {
  /// What long strips open in when no mode was picked for the title.
  StripReadingModeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stripReadingModeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stripReadingModeStateHash();

  @$internal
  @override
  StripReadingModeState create() => StripReadingModeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderMode>(value),
    );
  }
}

String _$stripReadingModeStateHash() =>
    r'eff8003663886eae4866c17a17ff66baec73b9f4';

/// What long strips open in when no mode was picked for the title.

abstract class _$StripReadingModeState extends $Notifier<ReaderMode> {
  ReaderMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReaderMode, ReaderMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReaderMode, ReaderMode>,
              ReaderMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AnimatePageTransitionsState)
final animatePageTransitionsStateProvider =
    AnimatePageTransitionsStateProvider._();

final class AnimatePageTransitionsStateProvider
    extends $NotifierProvider<AnimatePageTransitionsState, bool> {
  AnimatePageTransitionsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'animatePageTransitionsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$animatePageTransitionsStateHash();

  @$internal
  @override
  AnimatePageTransitionsState create() => AnimatePageTransitionsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$animatePageTransitionsStateHash() =>
    r'405986cd675ed56e2b87aca856daa52348494a8c';

abstract class _$AnimatePageTransitionsState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether a double tap on a page reads it panel by panel instead of zooming.

@ProviderFor(DoubleTapPanelsState)
final doubleTapPanelsStateProvider = DoubleTapPanelsStateProvider._();

/// Whether a double tap on a page reads it panel by panel instead of zooming.
final class DoubleTapPanelsStateProvider
    extends $NotifierProvider<DoubleTapPanelsState, bool> {
  /// Whether a double tap on a page reads it panel by panel instead of zooming.
  DoubleTapPanelsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doubleTapPanelsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doubleTapPanelsStateHash();

  @$internal
  @override
  DoubleTapPanelsState create() => DoubleTapPanelsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$doubleTapPanelsStateHash() =>
    r'156424e02187769592ec2be3d3bdef4c283bf584';

/// Whether a double tap on a page reads it panel by panel instead of zooming.

abstract class _$DoubleTapPanelsState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// When soft pages are drawn sharper.

@ProviderFor(SharpenPagesState)
final sharpenPagesStateProvider = SharpenPagesStateProvider._();

/// When soft pages are drawn sharper.
final class SharpenPagesStateProvider
    extends $NotifierProvider<SharpenPagesState, SharpenPages> {
  /// When soft pages are drawn sharper.
  SharpenPagesStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharpenPagesStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharpenPagesStateHash();

  @$internal
  @override
  SharpenPagesState create() => SharpenPagesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharpenPages value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharpenPages>(value),
    );
  }
}

String _$sharpenPagesStateHash() => r'6688d60026da8ab4d2ad2d19661c3be1e1a25679';

/// When soft pages are drawn sharper.

abstract class _$SharpenPagesState extends $Notifier<SharpenPages> {
  SharpenPages build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SharpenPages, SharpenPages>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SharpenPages, SharpenPages>,
              SharpenPages,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DoubleTapAnimationSpeedState)
final doubleTapAnimationSpeedStateProvider =
    DoubleTapAnimationSpeedStateProvider._();

final class DoubleTapAnimationSpeedStateProvider
    extends $NotifierProvider<DoubleTapAnimationSpeedState, int> {
  DoubleTapAnimationSpeedStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doubleTapAnimationSpeedStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doubleTapAnimationSpeedStateHash();

  @$internal
  @override
  DoubleTapAnimationSpeedState create() => DoubleTapAnimationSpeedState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$doubleTapAnimationSpeedStateHash() =>
    r'ea0708691a98792f4551295d8731d66fb0f03842';

abstract class _$DoubleTapAnimationSpeedState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(CropBordersState)
final cropBordersStateProvider = CropBordersStateProvider._();

final class CropBordersStateProvider
    extends $NotifierProvider<CropBordersState, bool> {
  CropBordersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cropBordersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cropBordersStateHash();

  @$internal
  @override
  CropBordersState create() => CropBordersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$cropBordersStateHash() => r'fab4adb893bdfcf4574f6a52ad18d9b9353c3aa8';

abstract class _$CropBordersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ScaleTypeState)
final scaleTypeStateProvider = ScaleTypeStateProvider._();

final class ScaleTypeStateProvider
    extends $NotifierProvider<ScaleTypeState, ScaleType> {
  ScaleTypeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scaleTypeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scaleTypeStateHash();

  @$internal
  @override
  ScaleTypeState create() => ScaleTypeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScaleType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScaleType>(value),
    );
  }
}

String _$scaleTypeStateHash() => r'6cca87af49cde64de9e87c8b388fbbd78695de76';

abstract class _$ScaleTypeState extends $Notifier<ScaleType> {
  ScaleType build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ScaleType, ScaleType>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ScaleType, ScaleType>,
              ScaleType,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PagePreloadAmountState)
final pagePreloadAmountStateProvider = PagePreloadAmountStateProvider._();

final class PagePreloadAmountStateProvider
    extends $NotifierProvider<PagePreloadAmountState, int> {
  PagePreloadAmountStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pagePreloadAmountStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pagePreloadAmountStateHash();

  @$internal
  @override
  PagePreloadAmountState create() => PagePreloadAmountState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$pagePreloadAmountStateHash() =>
    r'd9d1e35f19df36eef9e4be124623a663ec56c827';

abstract class _$PagePreloadAmountState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(BackgroundColorState)
final backgroundColorStateProvider = BackgroundColorStateProvider._();

final class BackgroundColorStateProvider
    extends $NotifierProvider<BackgroundColorState, BackgroundColor> {
  BackgroundColorStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backgroundColorStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundColorStateHash();

  @$internal
  @override
  BackgroundColorState create() => BackgroundColorState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackgroundColor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackgroundColor>(value),
    );
  }
}

String _$backgroundColorStateHash() =>
    r'55dbb0686966437ed99d8d7c1e20c967000bac1b';

abstract class _$BackgroundColorState extends $Notifier<BackgroundColor> {
  BackgroundColor build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BackgroundColor, BackgroundColor>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BackgroundColor, BackgroundColor>,
              BackgroundColor,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The screen's brightness while a reader is open, 1 to 100, or -1 to
/// leave it to the system.

@ProviderFor(ReaderScreenBrightnessState)
final readerScreenBrightnessStateProvider =
    ReaderScreenBrightnessStateProvider._();

/// The screen's brightness while a reader is open, 1 to 100, or -1 to
/// leave it to the system.
final class ReaderScreenBrightnessStateProvider
    extends $NotifierProvider<ReaderScreenBrightnessState, int> {
  /// The screen's brightness while a reader is open, 1 to 100, or -1 to
  /// leave it to the system.
  ReaderScreenBrightnessStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerScreenBrightnessStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerScreenBrightnessStateHash();

  @$internal
  @override
  ReaderScreenBrightnessState create() => ReaderScreenBrightnessState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$readerScreenBrightnessStateHash() =>
    r'd38853bc1e9f4fc19e8ab313895763f9ce26836b';

/// The screen's brightness while a reader is open, 1 to 100, or -1 to
/// leave it to the system.

abstract class _$ReaderScreenBrightnessState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How the readers hold the screen: 0 follows the device, 1 portrait,
/// 2 landscape.

@ProviderFor(ReaderOrientationState)
final readerOrientationStateProvider = ReaderOrientationStateProvider._();

/// How the readers hold the screen: 0 follows the device, 1 portrait,
/// 2 landscape.
final class ReaderOrientationStateProvider
    extends $NotifierProvider<ReaderOrientationState, int> {
  /// How the readers hold the screen: 0 follows the device, 1 portrait,
  /// 2 landscape.
  ReaderOrientationStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerOrientationStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerOrientationStateHash();

  @$internal
  @override
  ReaderOrientationState create() => ReaderOrientationState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$readerOrientationStateHash() =>
    r'64f8ecf8a442fb7d390643113e71969829d776e5';

/// How the readers hold the screen: 0 follows the device, 1 portrait,
/// 2 landscape.

abstract class _$ReaderOrientationState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the volume buttons turn the reader's pages.

@ProviderFor(VolumeKeysPagingState)
final volumeKeysPagingStateProvider = VolumeKeysPagingStateProvider._();

/// Whether the volume buttons turn the reader's pages.
final class VolumeKeysPagingStateProvider
    extends $NotifierProvider<VolumeKeysPagingState, bool> {
  /// Whether the volume buttons turn the reader's pages.
  VolumeKeysPagingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'volumeKeysPagingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$volumeKeysPagingStateHash();

  @$internal
  @override
  VolumeKeysPagingState create() => VolumeKeysPagingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$volumeKeysPagingStateHash() =>
    r'18bb663430fca0750a7718b69b06df1702fe801e';

/// Whether the volume buttons turn the reader's pages.

abstract class _$VolumeKeysPagingState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether volume up turns forward rather than back.

@ProviderFor(VolumeKeysInvertedState)
final volumeKeysInvertedStateProvider = VolumeKeysInvertedStateProvider._();

/// Whether volume up turns forward rather than back.
final class VolumeKeysInvertedStateProvider
    extends $NotifierProvider<VolumeKeysInvertedState, bool> {
  /// Whether volume up turns forward rather than back.
  VolumeKeysInvertedStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'volumeKeysInvertedStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$volumeKeysInvertedStateHash();

  @$internal
  @override
  VolumeKeysInvertedState create() => VolumeKeysInvertedState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$volumeKeysInvertedStateHash() =>
    r'23f6dbb069a62d7dfcb27b90e729587540602a0f';

/// Whether volume up turns forward rather than back.

abstract class _$VolumeKeysInvertedState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(UsePageTapZonesState)
final usePageTapZonesStateProvider = UsePageTapZonesStateProvider._();

final class UsePageTapZonesStateProvider
    extends $NotifierProvider<UsePageTapZonesState, bool> {
  UsePageTapZonesStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usePageTapZonesStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usePageTapZonesStateHash();

  @$internal
  @override
  UsePageTapZonesState create() => UsePageTapZonesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$usePageTapZonesStateHash() =>
    r'da3f3d1494663a64cc8f9ac0e072f826e47f003b';

abstract class _$UsePageTapZonesState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FullScreenReaderState)
final fullScreenReaderStateProvider = FullScreenReaderStateProvider._();

final class FullScreenReaderStateProvider
    extends $NotifierProvider<FullScreenReaderState, bool> {
  FullScreenReaderStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fullScreenReaderStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fullScreenReaderStateHash();

  @$internal
  @override
  FullScreenReaderState create() => FullScreenReaderState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$fullScreenReaderStateHash() =>
    r'cb44f9d966529b69fa59571ae3dffaf9473c8e37';

abstract class _$FullScreenReaderState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NavigationOrderState)
final navigationOrderStateProvider = NavigationOrderStateProvider._();

final class NavigationOrderStateProvider
    extends $NotifierProvider<NavigationOrderState, List<String>> {
  NavigationOrderStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'navigationOrderStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$navigationOrderStateHash();

  @$internal
  @override
  NavigationOrderState create() => NavigationOrderState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$navigationOrderStateHash() =>
    r'7ea2abe32fd285ad8e2cff8866e2007f1b583906';

abstract class _$NavigationOrderState extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(HideItemsState)
final hideItemsStateProvider = HideItemsStateProvider._();

final class HideItemsStateProvider
    extends $NotifierProvider<HideItemsState, List<String>> {
  HideItemsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hideItemsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hideItemsStateHash();

  @$internal
  @override
  HideItemsState create() => HideItemsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$hideItemsStateHash() => r'38b325efa52a0267affc872ff4e534e7ae119e3d';

abstract class _$HideItemsState extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelFontSizeState)
final novelFontSizeStateProvider = NovelFontSizeStateProvider._();

final class NovelFontSizeStateProvider
    extends $NotifierProvider<NovelFontSizeState, int> {
  NovelFontSizeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelFontSizeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelFontSizeStateHash();

  @$internal
  @override
  NovelFontSizeState create() => NovelFontSizeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$novelFontSizeStateHash() =>
    r'c22c07c128e4b5d301098a624bad8ee8fae54fb5';

abstract class _$NovelFontSizeState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelTextAlignState)
final novelTextAlignStateProvider = NovelTextAlignStateProvider._();

final class NovelTextAlignStateProvider
    extends $NotifierProvider<NovelTextAlignState, NovelTextAlign> {
  NovelTextAlignStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelTextAlignStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelTextAlignStateHash();

  @$internal
  @override
  NovelTextAlignState create() => NovelTextAlignState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NovelTextAlign value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NovelTextAlign>(value),
    );
  }
}

String _$novelTextAlignStateHash() =>
    r'897e0d03d23cad66d070ebfc59ec4af0c673f3b2';

abstract class _$NovelTextAlignState extends $Notifier<NovelTextAlign> {
  NovelTextAlign build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NovelTextAlign, NovelTextAlign>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NovelTextAlign, NovelTextAlign>,
              NovelTextAlign,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelReaderThemeState)
final novelReaderThemeStateProvider = NovelReaderThemeStateProvider._();

final class NovelReaderThemeStateProvider
    extends $NotifierProvider<NovelReaderThemeState, String> {
  NovelReaderThemeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelReaderThemeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelReaderThemeStateHash();

  @$internal
  @override
  NovelReaderThemeState create() => NovelReaderThemeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$novelReaderThemeStateHash() =>
    r'5ea0c790e98f99252b99c21b87e7fbb0dbca0dea';

abstract class _$NovelReaderThemeState extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelReaderTextColorState)
final novelReaderTextColorStateProvider = NovelReaderTextColorStateProvider._();

final class NovelReaderTextColorStateProvider
    extends $NotifierProvider<NovelReaderTextColorState, String> {
  NovelReaderTextColorStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelReaderTextColorStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelReaderTextColorStateHash();

  @$internal
  @override
  NovelReaderTextColorState create() => NovelReaderTextColorState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$novelReaderTextColorStateHash() =>
    r'a31341bdea87e61d81ebbb194129efd5e43f4518';

abstract class _$NovelReaderTextColorState extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelReaderPaddingState)
final novelReaderPaddingStateProvider = NovelReaderPaddingStateProvider._();

final class NovelReaderPaddingStateProvider
    extends $NotifierProvider<NovelReaderPaddingState, int> {
  NovelReaderPaddingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelReaderPaddingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelReaderPaddingStateHash();

  @$internal
  @override
  NovelReaderPaddingState create() => NovelReaderPaddingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$novelReaderPaddingStateHash() =>
    r'7d61cc5359b6b466041e8f1d3a839251e63bb11f';

abstract class _$NovelReaderPaddingState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelReaderLineHeightState)
final novelReaderLineHeightStateProvider =
    NovelReaderLineHeightStateProvider._();

final class NovelReaderLineHeightStateProvider
    extends $NotifierProvider<NovelReaderLineHeightState, double> {
  NovelReaderLineHeightStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelReaderLineHeightStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelReaderLineHeightStateHash();

  @$internal
  @override
  NovelReaderLineHeightState create() => NovelReaderLineHeightState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$novelReaderLineHeightStateHash() =>
    r'8b406ab2b893d4fb6e14b45963a692834f56c2e4';

abstract class _$NovelReaderLineHeightState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelFontFamilyState)
final novelFontFamilyStateProvider = NovelFontFamilyStateProvider._();

final class NovelFontFamilyStateProvider
    extends $NotifierProvider<NovelFontFamilyState, String?> {
  NovelFontFamilyStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelFontFamilyStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelFontFamilyStateHash();

  @$internal
  @override
  NovelFontFamilyState create() => NovelFontFamilyState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$novelFontFamilyStateHash() =>
    r'2a87ff980dc62ddeb0639fb4752faf71d7af7d1e';

abstract class _$NovelFontFamilyState extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelShowScrollPercentageState)
final novelShowScrollPercentageStateProvider =
    NovelShowScrollPercentageStateProvider._();

final class NovelShowScrollPercentageStateProvider
    extends $NotifierProvider<NovelShowScrollPercentageState, bool> {
  NovelShowScrollPercentageStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelShowScrollPercentageStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelShowScrollPercentageStateHash();

  @$internal
  @override
  NovelShowScrollPercentageState create() => NovelShowScrollPercentageState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$novelShowScrollPercentageStateHash() =>
    r'0bd1191fc51e428b67012fb92455ae01826de116';

abstract class _$NovelShowScrollPercentageState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelRemoveExtraParagraphSpacingState)
final novelRemoveExtraParagraphSpacingStateProvider =
    NovelRemoveExtraParagraphSpacingStateProvider._();

final class NovelRemoveExtraParagraphSpacingStateProvider
    extends $NotifierProvider<NovelRemoveExtraParagraphSpacingState, bool> {
  NovelRemoveExtraParagraphSpacingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelRemoveExtraParagraphSpacingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$novelRemoveExtraParagraphSpacingStateHash();

  @$internal
  @override
  NovelRemoveExtraParagraphSpacingState create() =>
      NovelRemoveExtraParagraphSpacingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$novelRemoveExtraParagraphSpacingStateHash() =>
    r'1b0996cd264cfcaf401be29a6e2852bfe28bde79';

abstract class _$NovelRemoveExtraParagraphSpacingState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelTapToScrollState)
final novelTapToScrollStateProvider = NovelTapToScrollStateProvider._();

final class NovelTapToScrollStateProvider
    extends $NotifierProvider<NovelTapToScrollState, bool> {
  NovelTapToScrollStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelTapToScrollStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelTapToScrollStateHash();

  @$internal
  @override
  NovelTapToScrollState create() => NovelTapToScrollState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$novelTapToScrollStateHash() =>
    r'2b08476f6dc2d6a68c921de566b5072ec4b06ea2';

abstract class _$NovelTapToScrollState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShowPagesNumberState)
final showPagesNumberStateProvider = ShowPagesNumberStateProvider._();

final class ShowPagesNumberStateProvider
    extends $NotifierProvider<ShowPagesNumberState, bool> {
  ShowPagesNumberStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showPagesNumberStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showPagesNumberStateHash();

  @$internal
  @override
  ShowPagesNumberState create() => ShowPagesNumberState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showPagesNumberStateHash() =>
    r'ccba397fcb4901479974ff95b886ee66f1ec4d3a';

abstract class _$ShowPagesNumberState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(KeepScreenOnReaderState)
final keepScreenOnReaderStateProvider = KeepScreenOnReaderStateProvider._();

final class KeepScreenOnReaderStateProvider
    extends $NotifierProvider<KeepScreenOnReaderState, bool> {
  KeepScreenOnReaderStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keepScreenOnReaderStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keepScreenOnReaderStateHash();

  @$internal
  @override
  KeepScreenOnReaderState create() => KeepScreenOnReaderState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$keepScreenOnReaderStateHash() =>
    r'ab811a44e162b8f765ba00b8871bbf60f7d7b345';

abstract class _$KeepScreenOnReaderState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(WebtoonSidePaddingState)
final webtoonSidePaddingStateProvider = WebtoonSidePaddingStateProvider._();

final class WebtoonSidePaddingStateProvider
    extends $NotifierProvider<WebtoonSidePaddingState, int> {
  WebtoonSidePaddingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webtoonSidePaddingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webtoonSidePaddingStateHash();

  @$internal
  @override
  WebtoonSidePaddingState create() => WebtoonSidePaddingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$webtoonSidePaddingStateHash() =>
    r'58adadf33a178cb55ce95b0fd65fc4bfbedacfe3';

abstract class _$WebtoonSidePaddingState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShowPageGapsState)
final showPageGapsStateProvider = ShowPageGapsStateProvider._();

final class ShowPageGapsStateProvider
    extends $NotifierProvider<ShowPageGapsState, bool> {
  ShowPageGapsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showPageGapsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showPageGapsStateHash();

  @$internal
  @override
  ShowPageGapsState create() => ShowPageGapsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showPageGapsStateHash() => r'68fc000596020aeee26269e3ee0bea7efd66eb69';

abstract class _$ShowPageGapsState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AutoReadDuplicateChaptersState)
final autoReadDuplicateChaptersStateProvider =
    AutoReadDuplicateChaptersStateProvider._();

final class AutoReadDuplicateChaptersStateProvider
    extends $NotifierProvider<AutoReadDuplicateChaptersState, bool> {
  AutoReadDuplicateChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoReadDuplicateChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoReadDuplicateChaptersStateHash();

  @$internal
  @override
  AutoReadDuplicateChaptersState create() => AutoReadDuplicateChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoReadDuplicateChaptersStateHash() =>
    r'3b807900b8db42dd166629bb8852135d3d2ac079';

abstract class _$AutoReadDuplicateChaptersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(InvertColorsState)
final invertColorsStateProvider = InvertColorsStateProvider._();

final class InvertColorsStateProvider
    extends $NotifierProvider<InvertColorsState, bool> {
  InvertColorsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'invertColorsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$invertColorsStateHash();

  @$internal
  @override
  InvertColorsState create() => InvertColorsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$invertColorsStateHash() => r'1cda4f3a07dd363f2dfe5999a899a6df092d4ff4';

abstract class _$InvertColorsState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(GrayscaleState)
final grayscaleStateProvider = GrayscaleStateProvider._();

final class GrayscaleStateProvider
    extends $NotifierProvider<GrayscaleState, bool> {
  GrayscaleStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'grayscaleStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$grayscaleStateHash();

  @$internal
  @override
  GrayscaleState create() => GrayscaleState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$grayscaleStateHash() => r'7955e53fc09b9ae1ac1f1d786a7c68c8466c61b0';

abstract class _$GrayscaleState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderBrightnessState)
final readerBrightnessStateProvider = ReaderBrightnessStateProvider._();

final class ReaderBrightnessStateProvider
    extends $NotifierProvider<ReaderBrightnessState, double> {
  ReaderBrightnessStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerBrightnessStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerBrightnessStateHash();

  @$internal
  @override
  ReaderBrightnessState create() => ReaderBrightnessState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$readerBrightnessStateHash() =>
    r'f8b4d8ce9611c882602dc61afd2bc7f930106a66';

abstract class _$ReaderBrightnessState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderContrastState)
final readerContrastStateProvider = ReaderContrastStateProvider._();

final class ReaderContrastStateProvider
    extends $NotifierProvider<ReaderContrastState, double> {
  ReaderContrastStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerContrastStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerContrastStateHash();

  @$internal
  @override
  ReaderContrastState create() => ReaderContrastState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$readerContrastStateHash() =>
    r'b7ead7c892785d99c52d0ec66948b9bc3508f95e';

abstract class _$ReaderContrastState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderSaturationState)
final readerSaturationStateProvider = ReaderSaturationStateProvider._();

final class ReaderSaturationStateProvider
    extends $NotifierProvider<ReaderSaturationState, double> {
  ReaderSaturationStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerSaturationStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerSaturationStateHash();

  @$internal
  @override
  ReaderSaturationState create() => ReaderSaturationState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$readerSaturationStateHash() =>
    r'ca3d3840e6bb267c150b6bbcd216d002c086a8b3';

abstract class _$ReaderSaturationState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderNavigationLayoutState)
final readerNavigationLayoutStateProvider =
    ReaderNavigationLayoutStateProvider._();

final class ReaderNavigationLayoutStateProvider
    extends $NotifierProvider<ReaderNavigationLayoutState, int> {
  ReaderNavigationLayoutStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerNavigationLayoutStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerNavigationLayoutStateHash();

  @$internal
  @override
  ReaderNavigationLayoutState create() => ReaderNavigationLayoutState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$readerNavigationLayoutStateHash() =>
    r'04f535aba6101ae6afb924a3ab6f798780676e6d';

abstract class _$ReaderNavigationLayoutState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Read aloud's speed, in times a voice's normal pace, 0.5 to 3. Stored as
/// flutter_tts counts it, with 0.5 as normal.

@ProviderFor(TtsSpeechRateState)
final ttsSpeechRateStateProvider = TtsSpeechRateStateProvider._();

/// Read aloud's speed, in times a voice's normal pace, 0.5 to 3. Stored as
/// flutter_tts counts it, with 0.5 as normal.
final class TtsSpeechRateStateProvider
    extends $NotifierProvider<TtsSpeechRateState, double> {
  /// Read aloud's speed, in times a voice's normal pace, 0.5 to 3. Stored as
  /// flutter_tts counts it, with 0.5 as normal.
  TtsSpeechRateStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ttsSpeechRateStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ttsSpeechRateStateHash();

  @$internal
  @override
  TtsSpeechRateState create() => TtsSpeechRateState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$ttsSpeechRateStateHash() =>
    r'b3ed83ed64d619db9ff40afe404a1d2270e092aa';

/// Read aloud's speed, in times a voice's normal pace, 0.5 to 3. Stored as
/// flutter_tts counts it, with 0.5 as normal.

abstract class _$TtsSpeechRateState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TtsReadOnState)
final ttsReadOnStateProvider = TtsReadOnStateProvider._();

final class TtsReadOnStateProvider
    extends $NotifierProvider<TtsReadOnState, bool> {
  TtsReadOnStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ttsReadOnStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ttsReadOnStateHash();

  @$internal
  @override
  TtsReadOnState create() => TtsReadOnState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$ttsReadOnStateHash() => r'e9b816063871868ed85f5b4efb472638d5736cf0';

abstract class _$TtsReadOnState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TtsPitchState)
final ttsPitchStateProvider = TtsPitchStateProvider._();

final class TtsPitchStateProvider
    extends $NotifierProvider<TtsPitchState, double> {
  TtsPitchStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ttsPitchStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ttsPitchStateHash();

  @$internal
  @override
  TtsPitchState create() => TtsPitchState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$ttsPitchStateHash() => r'64318775e73a306ae432e3dcadb1deaa367b3086';

abstract class _$TtsPitchState extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TtsLanguageState)
final ttsLanguageStateProvider = TtsLanguageStateProvider._();

final class TtsLanguageStateProvider
    extends $NotifierProvider<TtsLanguageState, String?> {
  TtsLanguageStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ttsLanguageStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ttsLanguageStateHash();

  @$internal
  @override
  TtsLanguageState create() => TtsLanguageState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$ttsLanguageStateHash() => r'df39363313eaada47fc0045f388c47b9e464da6e';

abstract class _$TtsLanguageState extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SplitWidePagesState)
final splitWidePagesStateProvider = SplitWidePagesStateProvider._();

final class SplitWidePagesStateProvider
    extends $NotifierProvider<SplitWidePagesState, bool> {
  SplitWidePagesStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splitWidePagesStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splitWidePagesStateHash();

  @$internal
  @override
  SplitWidePagesState create() => SplitWidePagesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$splitWidePagesStateHash() =>
    r'f8ada82ebc1796d1ea63b12e0e870c2c865d28ba';

abstract class _$SplitWidePagesState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DualPageInvertState)
final dualPageInvertStateProvider = DualPageInvertStateProvider._();

final class DualPageInvertStateProvider
    extends $NotifierProvider<DualPageInvertState, bool> {
  DualPageInvertStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dualPageInvertStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dualPageInvertStateHash();

  @$internal
  @override
  DualPageInvertState create() => DualPageInvertState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$dualPageInvertStateHash() =>
    r'076b086d3b65b4568624040ec80e33208a673b47';

abstract class _$DualPageInvertState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DualPageRotateToFitState)
final dualPageRotateToFitStateProvider = DualPageRotateToFitStateProvider._();

final class DualPageRotateToFitStateProvider
    extends $NotifierProvider<DualPageRotateToFitState, bool> {
  DualPageRotateToFitStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dualPageRotateToFitStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dualPageRotateToFitStateHash();

  @$internal
  @override
  DualPageRotateToFitState create() => DualPageRotateToFitState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$dualPageRotateToFitStateHash() =>
    r'd304e3b4a256f12132617e32698a21c43d0ae0b4';

abstract class _$DualPageRotateToFitState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DualPageRotateToFitInvertState)
final dualPageRotateToFitInvertStateProvider =
    DualPageRotateToFitInvertStateProvider._();

final class DualPageRotateToFitInvertStateProvider
    extends $NotifierProvider<DualPageRotateToFitInvertState, bool> {
  DualPageRotateToFitInvertStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dualPageRotateToFitInvertStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dualPageRotateToFitInvertStateHash();

  @$internal
  @override
  DualPageRotateToFitInvertState create() => DualPageRotateToFitInvertState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$dualPageRotateToFitInvertStateHash() =>
    r'c7f3d522c27ed0c19870ad8f3d41985af3818e4b';

abstract class _$DualPageRotateToFitInvertState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DoublePageSingleFirstPageState)
final doublePageSingleFirstPageStateProvider =
    DoublePageSingleFirstPageStateProvider._();

final class DoublePageSingleFirstPageStateProvider
    extends $NotifierProvider<DoublePageSingleFirstPageState, bool> {
  DoublePageSingleFirstPageStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doublePageSingleFirstPageStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doublePageSingleFirstPageStateHash();

  @$internal
  @override
  DoublePageSingleFirstPageState create() => DoublePageSingleFirstPageState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$doublePageSingleFirstPageStateHash() =>
    r'86feef00ac1353a1a73ce015c6c131d40bd4fb81';

abstract class _$DoublePageSingleFirstPageState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DoublePageAutoState)
final doublePageAutoStateProvider = DoublePageAutoStateProvider._();

final class DoublePageAutoStateProvider
    extends $NotifierProvider<DoublePageAutoState, bool> {
  DoublePageAutoStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'doublePageAutoStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$doublePageAutoStateHash();

  @$internal
  @override
  DoublePageAutoState create() => DoublePageAutoState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$doublePageAutoStateHash() =>
    r'832a4fa19a5493c4f2ef8e0116a1d0aed94498bd';

abstract class _$DoublePageAutoState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelDoublePageAutoState)
final novelDoublePageAutoStateProvider = NovelDoublePageAutoStateProvider._();

final class NovelDoublePageAutoStateProvider
    extends $NotifierProvider<NovelDoublePageAutoState, bool> {
  NovelDoublePageAutoStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelDoublePageAutoStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelDoublePageAutoStateHash();

  @$internal
  @override
  NovelDoublePageAutoState create() => NovelDoublePageAutoState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$novelDoublePageAutoStateHash() =>
    r'74f08ca568c92e07e9eb6fb5680a10d9a8523d69';

abstract class _$NovelDoublePageAutoState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NovelPagedByDefaultState)
final novelPagedByDefaultStateProvider = NovelPagedByDefaultStateProvider._();

final class NovelPagedByDefaultStateProvider
    extends $NotifierProvider<NovelPagedByDefaultState, bool> {
  NovelPagedByDefaultStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'novelPagedByDefaultStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$novelPagedByDefaultStateHash();

  @$internal
  @override
  NovelPagedByDefaultState create() => NovelPagedByDefaultState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$novelPagedByDefaultStateHash() =>
    r'1047797b228bbae1e5835034c0cbc03093cf9c99';

abstract class _$NovelPagedByDefaultState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(LandscapeZoomState)
final landscapeZoomStateProvider = LandscapeZoomStateProvider._();

final class LandscapeZoomStateProvider
    extends $NotifierProvider<LandscapeZoomState, bool> {
  LandscapeZoomStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'landscapeZoomStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$landscapeZoomStateHash();

  @$internal
  @override
  LandscapeZoomState create() => LandscapeZoomState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$landscapeZoomStateHash() =>
    r'e663f56d03d63cec8af48b2a17407ce8bee315ea';

abstract class _$LandscapeZoomState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ZoomStartPositionState)
final zoomStartPositionStateProvider = ZoomStartPositionStateProvider._();

final class ZoomStartPositionStateProvider
    extends $NotifierProvider<ZoomStartPositionState, int> {
  ZoomStartPositionStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'zoomStartPositionStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$zoomStartPositionStateHash();

  @$internal
  @override
  ZoomStartPositionState create() => ZoomStartPositionState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$zoomStartPositionStateHash() =>
    r'973d064370e5c6d3016f2c33326f141d82bd36cf';

abstract class _$ZoomStartPositionState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NavigateToPanState)
final navigateToPanStateProvider = NavigateToPanStateProvider._();

final class NavigateToPanStateProvider
    extends $NotifierProvider<NavigateToPanState, bool> {
  NavigateToPanStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'navigateToPanStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$navigateToPanStateHash();

  @$internal
  @override
  NavigateToPanState create() => NavigateToPanState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$navigateToPanStateHash() =>
    r'82a9788c70f5cd0def009a4bc7113129c28e11c4';

abstract class _$NavigateToPanState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TappingInversionState)
final tappingInversionStateProvider = TappingInversionStateProvider._();

final class TappingInversionStateProvider
    extends $NotifierProvider<TappingInversionState, int> {
  TappingInversionStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tappingInversionStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tappingInversionStateHash();

  @$internal
  @override
  TappingInversionState create() => TappingInversionState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$tappingInversionStateHash() =>
    r'c14efcc8b08729a75e29e1bdff03ce6ba137faf3';

abstract class _$TappingInversionState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FlashOnPageChangeState)
final flashOnPageChangeStateProvider = FlashOnPageChangeStateProvider._();

final class FlashOnPageChangeStateProvider
    extends $NotifierProvider<FlashOnPageChangeState, bool> {
  FlashOnPageChangeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flashOnPageChangeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flashOnPageChangeStateHash();

  @$internal
  @override
  FlashOnPageChangeState create() => FlashOnPageChangeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$flashOnPageChangeStateHash() =>
    r'e1b7fbcfba6d46a94f3f275b40e1ec6653ed3e85';

abstract class _$FlashOnPageChangeState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FlashDurationState)
final flashDurationStateProvider = FlashDurationStateProvider._();

final class FlashDurationStateProvider
    extends $NotifierProvider<FlashDurationState, int> {
  FlashDurationStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flashDurationStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flashDurationStateHash();

  @$internal
  @override
  FlashDurationState create() => FlashDurationState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$flashDurationStateHash() =>
    r'8251d9c46e6de4ea1b6b07405f6960626a44a5f6';

abstract class _$FlashDurationState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FlashIntervalState)
final flashIntervalStateProvider = FlashIntervalStateProvider._();

final class FlashIntervalStateProvider
    extends $NotifierProvider<FlashIntervalState, int> {
  FlashIntervalStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flashIntervalStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flashIntervalStateHash();

  @$internal
  @override
  FlashIntervalState create() => FlashIntervalState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$flashIntervalStateHash() =>
    r'488733f3145c08fb1186c8429d82aa1322009517';

abstract class _$FlashIntervalState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FlashColorState)
final flashColorStateProvider = FlashColorStateProvider._();

final class FlashColorStateProvider
    extends $NotifierProvider<FlashColorState, int> {
  FlashColorStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flashColorStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flashColorStateHash();

  @$internal
  @override
  FlashColorState create() => FlashColorState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$flashColorStateHash() => r'c5928ee3d4521e8af0ad63edd0e8c640b8fb66c6';

abstract class _$FlashColorState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShowNavigationOverlayOnStartState)
final showNavigationOverlayOnStartStateProvider =
    ShowNavigationOverlayOnStartStateProvider._();

final class ShowNavigationOverlayOnStartStateProvider
    extends $NotifierProvider<ShowNavigationOverlayOnStartState, bool> {
  ShowNavigationOverlayOnStartStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showNavigationOverlayOnStartStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$showNavigationOverlayOnStartStateHash();

  @$internal
  @override
  ShowNavigationOverlayOnStartState create() =>
      ShowNavigationOverlayOnStartState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showNavigationOverlayOnStartStateHash() =>
    r'c07ef7fadd73fcef668f04e4cf7daf5d50407d47';

abstract class _$ShowNavigationOverlayOnStartState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(WebtoonDisableZoomOutState)
final webtoonDisableZoomOutStateProvider =
    WebtoonDisableZoomOutStateProvider._();

final class WebtoonDisableZoomOutStateProvider
    extends $NotifierProvider<WebtoonDisableZoomOutState, bool> {
  WebtoonDisableZoomOutStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webtoonDisableZoomOutStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webtoonDisableZoomOutStateHash();

  @$internal
  @override
  WebtoonDisableZoomOutState create() => WebtoonDisableZoomOutState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$webtoonDisableZoomOutStateHash() =>
    r'd283e4305e41e5678e0640c4406dcb890df40474';

abstract class _$WebtoonDisableZoomOutState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(WebtoonDoubleTapZoomEnabledState)
final webtoonDoubleTapZoomEnabledStateProvider =
    WebtoonDoubleTapZoomEnabledStateProvider._();

final class WebtoonDoubleTapZoomEnabledStateProvider
    extends $NotifierProvider<WebtoonDoubleTapZoomEnabledState, bool> {
  WebtoonDoubleTapZoomEnabledStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webtoonDoubleTapZoomEnabledStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webtoonDoubleTapZoomEnabledStateHash();

  @$internal
  @override
  WebtoonDoubleTapZoomEnabledState create() =>
      WebtoonDoubleTapZoomEnabledState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$webtoonDoubleTapZoomEnabledStateHash() =>
    r'937f2cd0d56b5b3da1b01016f16fd2376afdaffa';

abstract class _$WebtoonDoubleTapZoomEnabledState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderHideThresholdState)
final readerHideThresholdStateProvider = ReaderHideThresholdStateProvider._();

final class ReaderHideThresholdStateProvider
    extends $NotifierProvider<ReaderHideThresholdState, int> {
  ReaderHideThresholdStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerHideThresholdStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerHideThresholdStateHash();

  @$internal
  @override
  ReaderHideThresholdState create() => ReaderHideThresholdState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$readerHideThresholdStateHash() =>
    r'5b0d2fe01f37d57f8302ea3af71b957da1ecf051';

abstract class _$ReaderHideThresholdState extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ChapterSwipeStartActionState)
final chapterSwipeStartActionStateProvider =
    ChapterSwipeStartActionStateProvider._();

final class ChapterSwipeStartActionStateProvider
    extends
        $NotifierProvider<ChapterSwipeStartActionState, ChapterSwipeAction> {
  ChapterSwipeStartActionStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterSwipeStartActionStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterSwipeStartActionStateHash();

  @$internal
  @override
  ChapterSwipeStartActionState create() => ChapterSwipeStartActionState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterSwipeAction value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterSwipeAction>(value),
    );
  }
}

String _$chapterSwipeStartActionStateHash() =>
    r'51b98921640e95f66ae3e654d6ad5fcd13e50491';

abstract class _$ChapterSwipeStartActionState
    extends $Notifier<ChapterSwipeAction> {
  ChapterSwipeAction build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChapterSwipeAction, ChapterSwipeAction>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChapterSwipeAction, ChapterSwipeAction>,
              ChapterSwipeAction,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ChapterSwipeEndActionState)
final chapterSwipeEndActionStateProvider =
    ChapterSwipeEndActionStateProvider._();

final class ChapterSwipeEndActionStateProvider
    extends $NotifierProvider<ChapterSwipeEndActionState, ChapterSwipeAction> {
  ChapterSwipeEndActionStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterSwipeEndActionStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterSwipeEndActionStateHash();

  @$internal
  @override
  ChapterSwipeEndActionState create() => ChapterSwipeEndActionState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterSwipeAction value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterSwipeAction>(value),
    );
  }
}

String _$chapterSwipeEndActionStateHash() =>
    r'0a7db7a6004718bd865f0bd498e234df735fab43';

abstract class _$ChapterSwipeEndActionState
    extends $Notifier<ChapterSwipeAction> {
  ChapterSwipeAction build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChapterSwipeAction, ChapterSwipeAction>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChapterSwipeAction, ChapterSwipeAction>,
              ChapterSwipeAction,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SkipReadChaptersState)
final skipReadChaptersStateProvider = SkipReadChaptersStateProvider._();

final class SkipReadChaptersStateProvider
    extends $NotifierProvider<SkipReadChaptersState, bool> {
  SkipReadChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'skipReadChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skipReadChaptersStateHash();

  @$internal
  @override
  SkipReadChaptersState create() => SkipReadChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$skipReadChaptersStateHash() =>
    r'03952260cda1573101d7d7302b3ae57425feb3e8';

abstract class _$SkipReadChaptersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SkipFilteredChaptersState)
final skipFilteredChaptersStateProvider = SkipFilteredChaptersStateProvider._();

final class SkipFilteredChaptersStateProvider
    extends $NotifierProvider<SkipFilteredChaptersState, bool> {
  SkipFilteredChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'skipFilteredChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skipFilteredChaptersStateHash();

  @$internal
  @override
  SkipFilteredChaptersState create() => SkipFilteredChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$skipFilteredChaptersStateHash() =>
    r'282e90027d3caa5ffe0ce632734e136d01e7b268';

abstract class _$SkipFilteredChaptersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SkipDuplicateChaptersState)
final skipDuplicateChaptersStateProvider =
    SkipDuplicateChaptersStateProvider._();

final class SkipDuplicateChaptersStateProvider
    extends $NotifierProvider<SkipDuplicateChaptersState, bool> {
  SkipDuplicateChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'skipDuplicateChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skipDuplicateChaptersStateHash();

  @$internal
  @override
  SkipDuplicateChaptersState create() => SkipDuplicateChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$skipDuplicateChaptersStateHash() =>
    r'081c2725b70f50c66082e635175e1c4e669f464d';

abstract class _$SkipDuplicateChaptersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(WarnMissingChaptersState)
final warnMissingChaptersStateProvider = WarnMissingChaptersStateProvider._();

final class WarnMissingChaptersStateProvider
    extends $NotifierProvider<WarnMissingChaptersState, bool> {
  WarnMissingChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'warnMissingChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$warnMissingChaptersStateHash();

  @$internal
  @override
  WarnMissingChaptersState create() => WarnMissingChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$warnMissingChaptersStateHash() =>
    r'cd2a78865854f848eb9b1b89aa7266f17fbc7c2c';

abstract class _$WarnMissingChaptersState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
