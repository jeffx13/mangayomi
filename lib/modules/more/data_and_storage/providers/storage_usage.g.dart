// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_usage.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TotalChapterCacheSizeState)
final totalChapterCacheSizeStateProvider =
    TotalChapterCacheSizeStateProvider._();

final class TotalChapterCacheSizeStateProvider
    extends $NotifierProvider<TotalChapterCacheSizeState, String> {
  TotalChapterCacheSizeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalChapterCacheSizeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalChapterCacheSizeStateHash();

  @$internal
  @override
  TotalChapterCacheSizeState create() => TotalChapterCacheSizeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$totalChapterCacheSizeStateHash() =>
    r'6152149053518123c6a420693fac58d8d0981c5b';

abstract class _$TotalChapterCacheSizeState extends $Notifier<String> {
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

/// The space downloads take in the download folder, formatted.

@ProviderFor(downloadsSize)
final downloadsSizeProvider = DownloadsSizeProvider._();

/// The space downloads take in the download folder, formatted.

final class DownloadsSizeProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The space downloads take in the download folder, formatted.
  DownloadsSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadsSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadsSizeHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return downloadsSize(ref);
  }
}

String _$downloadsSizeHash() => r'e4780db28867f8ea0270f048653915a2e1364f6d';

@ProviderFor(ClearChapterCacheOnAppLaunchState)
final clearChapterCacheOnAppLaunchStateProvider =
    ClearChapterCacheOnAppLaunchStateProvider._();

final class ClearChapterCacheOnAppLaunchStateProvider
    extends $NotifierProvider<ClearChapterCacheOnAppLaunchState, bool> {
  ClearChapterCacheOnAppLaunchStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearChapterCacheOnAppLaunchStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$clearChapterCacheOnAppLaunchStateHash();

  @$internal
  @override
  ClearChapterCacheOnAppLaunchState create() =>
      ClearChapterCacheOnAppLaunchState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$clearChapterCacheOnAppLaunchStateHash() =>
    r'5afdfb0a33698f8fe9deb2df50cb979e1055282d';

abstract class _$ClearChapterCacheOnAppLaunchState extends $Notifier<bool> {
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
