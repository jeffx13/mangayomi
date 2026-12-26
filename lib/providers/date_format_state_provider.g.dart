// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'date_format_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Settings is one large row: watched here once, not read by every field.

@ProviderFor(settingsStream)
final settingsStreamProvider = SettingsStreamProvider._();

/// Settings is one large row: watched here once, not read by every field.

final class SettingsStreamProvider
    extends
        $FunctionalProvider<AsyncValue<Settings>, Settings, Stream<Settings>>
    with $FutureModifier<Settings>, $StreamProvider<Settings> {
  /// Settings is one large row: watched here once, not read by every field.
  SettingsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsStreamProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsStreamHash();

  @$internal
  @override
  $StreamProviderElement<Settings> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Settings> create(Ref ref) {
    return settingsStream(ref);
  }
}

String _$settingsStreamHash() => r'cb522d3257093a056504498dc33dd2dcd9f83fc8';

@ProviderFor(DateFormatState)
final dateFormatStateProvider = DateFormatStateProvider._();

final class DateFormatStateProvider
    extends $NotifierProvider<DateFormatState, String> {
  DateFormatStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dateFormatStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dateFormatStateHash();

  @$internal
  @override
  DateFormatState create() => DateFormatState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$dateFormatStateHash() => r'c15b4ec6fdd6da7ffb822a03b8e308dd4fca774e';

abstract class _$DateFormatState extends $Notifier<String> {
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

@ProviderFor(RelativeTimesTampsState)
final relativeTimesTampsStateProvider = RelativeTimesTampsStateProvider._();

final class RelativeTimesTampsStateProvider
    extends $NotifierProvider<RelativeTimesTampsState, int> {
  RelativeTimesTampsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'relativeTimesTampsStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$relativeTimesTampsStateHash();

  @$internal
  @override
  RelativeTimesTampsState create() => RelativeTimesTampsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$relativeTimesTampsStateHash() =>
    r'd1548b6ab414ac9eeea569c581f9379dd35c505d';

abstract class _$RelativeTimesTampsState extends $Notifier<int> {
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
