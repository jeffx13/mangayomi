// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Scans the local folders, reporting what it could not do when `asked`. Its
/// Ref outlives every scan, so one asked for during another follows it.

@ProviderFor(localScan)
final localScanProvider = LocalScanProvider._();

/// Scans the local folders, reporting what it could not do when `asked`. Its
/// Ref outlives every scan, so one asked for during another follows it.

final class LocalScanProvider
    extends
        $FunctionalProvider<
          Future<List<String>> Function({bool asked}),
          Future<List<String>> Function({bool asked}),
          Future<List<String>> Function({bool asked})
        >
    with $Provider<Future<List<String>> Function({bool asked})> {
  /// Scans the local folders, reporting what it could not do when `asked`. Its
  /// Ref outlives every scan, so one asked for during another follows it.
  LocalScanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localScanProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localScanHash();

  @$internal
  @override
  $ProviderElement<Future<List<String>> Function({bool asked})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<List<String>> Function({bool asked}) create(Ref ref) {
    return localScan(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Future<List<String>> Function({bool asked}) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<List<String>> Function({bool asked})>(
            value,
          ),
    );
  }
}

String _$localScanHash() => r'06aaf2aeacc9ee805f40d5e9309ff3f43a89ebbb';

@ProviderFor(LocalScanReportState)
final localScanReportStateProvider = LocalScanReportStateProvider._();

final class LocalScanReportStateProvider
    extends $NotifierProvider<LocalScanReportState, LocalScanReport> {
  LocalScanReportStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localScanReportStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localScanReportStateHash();

  @$internal
  @override
  LocalScanReportState create() => LocalScanReportState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalScanReport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalScanReport>(value),
    );
  }
}

String _$localScanReportStateHash() =>
    r'058fae9003ce2dc480c5f9086bdfe6acc25c595a';

abstract class _$LocalScanReportState extends $Notifier<LocalScanReport> {
  LocalScanReport build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LocalScanReport, LocalScanReport>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LocalScanReport, LocalScanReport>,
              LocalScanReport,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// For a book that arrived on cellular: downloads on any network and imports,
/// without waiting for a scan.

@ProviderFor(downloadLocalTitle)
final downloadLocalTitleProvider = DownloadLocalTitleFamily._();

/// For a book that arrived on cellular: downloads on any network and imports,
/// without waiting for a scan.

final class DownloadLocalTitleProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// For a book that arrived on cellular: downloads on any network and imports,
  /// without waiting for a scan.
  DownloadLocalTitleProvider._({
    required DownloadLocalTitleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'downloadLocalTitleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadLocalTitleHash();

  @override
  String toString() {
    return r'downloadLocalTitleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as String;
    return downloadLocalTitle(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadLocalTitleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadLocalTitleHash() =>
    r'f96aca526478c06225fb8e3383478658724a55db';

/// For a book that arrived on cellular: downloads on any network and imports,
/// without waiting for a scan.

final class DownloadLocalTitleFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, String> {
  DownloadLocalTitleFamily._()
    : super(
        retry: null,
        name: r'downloadLocalTitleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// For a book that arrived on cellular: downloads on any network and imports,
  /// without waiting for a scan.

  DownloadLocalTitleProvider call(String link) =>
      DownloadLocalTitleProvider._(argument: link, from: this);

  @override
  String toString() => r'downloadLocalTitleProvider';
}
