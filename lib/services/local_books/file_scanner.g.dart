// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LocalFoldersState)
final localFoldersStateProvider = LocalFoldersStateProvider._();

final class LocalFoldersStateProvider
    extends $NotifierProvider<LocalFoldersState, List<LocalFolder>> {
  LocalFoldersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localFoldersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localFoldersStateHash();

  @$internal
  @override
  LocalFoldersState create() => LocalFoldersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LocalFolder> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LocalFolder>>(value),
    );
  }
}

String _$localFoldersStateHash() => r'c59e031d1a67414853678aefca23143f3c3594a4';

abstract class _$LocalFoldersState extends $Notifier<List<LocalFolder>> {
  List<LocalFolder> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<LocalFolder>, List<LocalFolder>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<LocalFolder>, List<LocalFolder>>,
              List<LocalFolder>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The local folder new books are added to; the app's own by default.

@ProviderFor(BooksFolderNameState)
final booksFolderNameStateProvider = BooksFolderNameStateProvider._();

/// The local folder new books are added to; the app's own by default.
final class BooksFolderNameStateProvider
    extends $NotifierProvider<BooksFolderNameState, String> {
  /// The local folder new books are added to; the app's own by default.
  BooksFolderNameStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'booksFolderNameStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$booksFolderNameStateHash();

  @$internal
  @override
  BooksFolderNameState create() => BooksFolderNameState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$booksFolderNameStateHash() =>
    r'e13c38875ba82881eb829cef0e48a7a240cdce0d';

/// The local folder new books are added to; the app's own by default.

abstract class _$BooksFolderNameState extends $Notifier<String> {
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

/// Scans the local folders for manga, anime and books and saves them as
/// titles; a title joins the library only when the user adds it.
///
/// **Folder structure:**
/// ```
/// Mangayomi/local/MangaName/CustomCover.jpg (optional)
/// Mangayomi/local/MangaName/Chapter1/Page1.jpg
/// Mangayomi/local/MangaName/Chapter2.cbz
/// Mangayomi/local/AnimeName/Episode1.mp4
/// Mangayomi/local/NovelName/NovelName.epub
/// Mangayomi/local/Book.epub (a title on its own; also a CBZ or a video)
/// ```
/// A title whose files are gone from a reachable folder stays while it is in
/// the library; one outside it leaves after two scans in a row miss it.
/// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
/// ```
/// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
/// Imagetypes:   jpg, jpeg, png, webp
/// Archivetypes: cbz, zip, cbt, tar
/// Other types: epub
/// ```

@ProviderFor(scanLocalLibrary)
final scanLocalLibraryProvider = ScanLocalLibraryProvider._();

/// Scans the local folders for manga, anime and books and saves them as
/// titles; a title joins the library only when the user adds it.
///
/// **Folder structure:**
/// ```
/// Mangayomi/local/MangaName/CustomCover.jpg (optional)
/// Mangayomi/local/MangaName/Chapter1/Page1.jpg
/// Mangayomi/local/MangaName/Chapter2.cbz
/// Mangayomi/local/AnimeName/Episode1.mp4
/// Mangayomi/local/NovelName/NovelName.epub
/// Mangayomi/local/Book.epub (a title on its own; also a CBZ or a video)
/// ```
/// A title whose files are gone from a reachable folder stays while it is in
/// the library; one outside it leaves after two scans in a row miss it.
/// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
/// ```
/// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
/// Imagetypes:   jpg, jpeg, png, webp
/// Archivetypes: cbz, zip, cbt, tar
/// Other types: epub
/// ```

final class ScanLocalLibraryProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Scans the local folders for manga, anime and books and saves them as
  /// titles; a title joins the library only when the user adds it.
  ///
  /// **Folder structure:**
  /// ```
  /// Mangayomi/local/MangaName/CustomCover.jpg (optional)
  /// Mangayomi/local/MangaName/Chapter1/Page1.jpg
  /// Mangayomi/local/MangaName/Chapter2.cbz
  /// Mangayomi/local/AnimeName/Episode1.mp4
  /// Mangayomi/local/NovelName/NovelName.epub
  /// Mangayomi/local/Book.epub (a title on its own; also a CBZ or a video)
  /// ```
  /// A title whose files are gone from a reachable folder stays while it is in
  /// the library; one outside it leaves after two scans in a row miss it.
  /// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
  /// ```
  /// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
  /// Imagetypes:   jpg, jpeg, png, webp
  /// Archivetypes: cbz, zip, cbt, tar
  /// Other types: epub
  /// ```
  ScanLocalLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanLocalLibraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanLocalLibraryHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return scanLocalLibrary(ref);
  }
}

String _$scanLocalLibraryHash() => r'3e0d87f81daa32bae0ff00408972a8823d636fc2';

/// The same scan, when requested (pull to refresh): failures and books
/// still downloading from iCloud Drive are reported.

@ProviderFor(refreshLocalLibrary)
final refreshLocalLibraryProvider = RefreshLocalLibraryProvider._();

/// The same scan, when requested (pull to refresh): failures and books
/// still downloading from iCloud Drive are reported.

final class RefreshLocalLibraryProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// The same scan, when requested (pull to refresh): failures and books
  /// still downloading from iCloud Drive are reported.
  RefreshLocalLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshLocalLibraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshLocalLibraryHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return refreshLocalLibrary(ref);
  }
}

String _$refreshLocalLibraryHash() =>
    r'84aeb13a9a160ee891c3d2cb9658a86b81aa940b';

/// The scan's report, for the screens: replaced by each scan.

@ProviderFor(LocalScanReportState)
final localScanReportStateProvider = LocalScanReportStateProvider._();

/// The scan's report, for the screens: replaced by each scan.
final class LocalScanReportStateProvider
    extends $NotifierProvider<LocalScanReportState, LocalScanReport> {
  /// The scan's report, for the screens: replaced by each scan.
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

/// The scan's report, for the screens: replaced by each scan.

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

/// Downloads the iCloud Drive files of the local title at [link] that
/// aren't on the device, on any network, and imports them: used when
/// opening a book that arrived on cellular. It does not wait for a scan.

@ProviderFor(downloadLocalTitle)
final downloadLocalTitleProvider = DownloadLocalTitleFamily._();

/// Downloads the iCloud Drive files of the local title at [link] that
/// aren't on the device, on any network, and imports them: used when
/// opening a book that arrived on cellular. It does not wait for a scan.

final class DownloadLocalTitleProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Downloads the iCloud Drive files of the local title at [link] that
  /// aren't on the device, on any network, and imports them: used when
  /// opening a book that arrived on cellular. It does not wait for a scan.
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
    r'af9a7d36b4e1cd7d5e46709c3ee4cc0a5f6014bb';

/// Downloads the iCloud Drive files of the local title at [link] that
/// aren't on the device, on any network, and imports them: used when
/// opening a book that arrived on cellular. It does not wait for a scan.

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

  /// Downloads the iCloud Drive files of the local title at [link] that
  /// aren't on the device, on any network, and imports them: used when
  /// opening a book that arrived on cellular. It does not wait for a scan.

  DownloadLocalTitleProvider call(String link) =>
      DownloadLocalTitleProvider._(argument: link, from: this);

  @override
  String toString() => r'downloadLocalTitleProvider';
}
