// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'color_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CustomColorFilterState)
final customColorFilterStateProvider = CustomColorFilterStateProvider._();

final class CustomColorFilterStateProvider
    extends $NotifierProvider<CustomColorFilterState, CustomColorFilter?> {
  CustomColorFilterStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customColorFilterStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customColorFilterStateHash();

  @$internal
  @override
  CustomColorFilterState create() => CustomColorFilterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CustomColorFilter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CustomColorFilter?>(value),
    );
  }
}

String _$customColorFilterStateHash() =>
    r'c859304e1bb1a97f3db92328742109898e67669b';

abstract class _$CustomColorFilterState extends $Notifier<CustomColorFilter?> {
  CustomColorFilter? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CustomColorFilter?, CustomColorFilter?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CustomColorFilter?, CustomColorFilter?>,
              CustomColorFilter?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(EnableCustomColorFilterState)
final enableCustomColorFilterStateProvider =
    EnableCustomColorFilterStateProvider._();

final class EnableCustomColorFilterStateProvider
    extends $NotifierProvider<EnableCustomColorFilterState, bool> {
  EnableCustomColorFilterStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'enableCustomColorFilterStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$enableCustomColorFilterStateHash();

  @$internal
  @override
  EnableCustomColorFilterState create() => EnableCustomColorFilterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$enableCustomColorFilterStateHash() =>
    r'6668fb4bd5804c62a993fd7fb4c84e82c34d06a4';

abstract class _$EnableCustomColorFilterState extends $Notifier<bool> {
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

@ProviderFor(ColorFilterBlendModeState)
final colorFilterBlendModeStateProvider = ColorFilterBlendModeStateProvider._();

final class ColorFilterBlendModeStateProvider
    extends $NotifierProvider<ColorFilterBlendModeState, ColorFilterBlendMode> {
  ColorFilterBlendModeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'colorFilterBlendModeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$colorFilterBlendModeStateHash();

  @$internal
  @override
  ColorFilterBlendModeState create() => ColorFilterBlendModeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ColorFilterBlendMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ColorFilterBlendMode>(value),
    );
  }
}

String _$colorFilterBlendModeStateHash() =>
    r'97f580daf990fd7f827d1c102c8f6b97549c4a75';

abstract class _$ColorFilterBlendModeState
    extends $Notifier<ColorFilterBlendMode> {
  ColorFilterBlendMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ColorFilterBlendMode, ColorFilterBlendMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ColorFilterBlendMode, ColorFilterBlendMode>,
              ColorFilterBlendMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
