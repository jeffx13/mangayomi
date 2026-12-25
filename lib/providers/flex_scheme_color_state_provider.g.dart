// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flex_scheme_color_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FlexSchemeColorState)
final flexSchemeColorStateProvider = FlexSchemeColorStateProvider._();

final class FlexSchemeColorStateProvider
    extends $NotifierProvider<FlexSchemeColorState, ColorChoice> {
  FlexSchemeColorStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flexSchemeColorStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flexSchemeColorStateHash();

  @$internal
  @override
  FlexSchemeColorState create() => FlexSchemeColorState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ColorChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ColorChoice>(value),
    );
  }
}

String _$flexSchemeColorStateHash() =>
    r'ef82bc75e3985b65ff6a0832b3fda083b9ac3e10';

abstract class _$FlexSchemeColorState extends $Notifier<ColorChoice> {
  ColorChoice build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ColorChoice, ColorChoice>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ColorChoice, ColorChoice>,
              ColorChoice,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
