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
    r'f35b623f6760b8ba6881e3c51063598ffebcdae1';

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

/// The space downloads take in the download folder and the earlier ones,
/// formatted.

@ProviderFor(downloadsSize)
final downloadsSizeProvider = DownloadsSizeProvider._();

/// The space downloads take in the download folder and the earlier ones,
/// formatted.

final class DownloadsSizeProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The space downloads take in the download folder and the earlier ones,
  /// formatted.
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

String _$downloadsSizeHash() => r'1e07ce51a172004bf4d58a4a39d2a6ef5e0d78b8';
