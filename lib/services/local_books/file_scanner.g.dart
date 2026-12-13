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

String _$localFoldersStateHash() => r'4003b77da41abced5a2187a5dd291e52c6a209e8';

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

/// Where new books go: the name of a local folder, the app's own by default.

@ProviderFor(BooksFolderNameState)
final booksFolderNameStateProvider = BooksFolderNameStateProvider._();

/// Where new books go: the name of a local folder, the app's own by default.
final class BooksFolderNameStateProvider
    extends $NotifierProvider<BooksFolderNameState, String> {
  /// Where new books go: the name of a local folder, the app's own by default.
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

/// Where new books go: the name of a local folder, the app's own by default.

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

@ProviderFor(DownloadLocalFolderNameState)
final downloadLocalFolderNameStateProvider =
    DownloadLocalFolderNameStateProvider._();

final class DownloadLocalFolderNameStateProvider
    extends $NotifierProvider<DownloadLocalFolderNameState, String?> {
  DownloadLocalFolderNameStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadLocalFolderNameStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadLocalFolderNameStateHash();

  @$internal
  @override
  DownloadLocalFolderNameState create() => DownloadLocalFolderNameState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$downloadLocalFolderNameStateHash() =>
    r'7b0b53217a77ef741221bd74cd1903789512e98e';

abstract class _$DownloadLocalFolderNameState extends $Notifier<String?> {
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

/// Scans `Mangayomi/local` folder (if exists) for Mangas/Animes and imports in library.
///
/// **Folder structure:**
/// ```
/// Mangayomi/local/MangaName/CustomCover.jpg (optional)
/// Mangayomi/local/MangaName/Chapter1/Page1.jpg
/// Mangayomi/local/MangaName/Chapter2.cbz
/// Mangayomi/local/AnimeName/Episode1.mp4
/// Mangayomi/local/NovelName/NovelName.epub
/// Mangayomi/local/Book.epub (a title of its own, as a CBZ or video there)
/// ```
/// A new EPUB book goes into the library; one removed from it stays out. A
/// missing file is never removed: opening it says so.
/// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
/// ```
/// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
/// Imagetypes:   jpg, jpeg, png, webp
/// Archivetypes: cbz, zip, cbt, tar
/// Other types: epub
/// ```

@ProviderFor(scanLocalLibrary)
final scanLocalLibraryProvider = ScanLocalLibraryProvider._();

/// Scans `Mangayomi/local` folder (if exists) for Mangas/Animes and imports in library.
///
/// **Folder structure:**
/// ```
/// Mangayomi/local/MangaName/CustomCover.jpg (optional)
/// Mangayomi/local/MangaName/Chapter1/Page1.jpg
/// Mangayomi/local/MangaName/Chapter2.cbz
/// Mangayomi/local/AnimeName/Episode1.mp4
/// Mangayomi/local/NovelName/NovelName.epub
/// Mangayomi/local/Book.epub (a title of its own, as a CBZ or video there)
/// ```
/// A new EPUB book goes into the library; one removed from it stays out. A
/// missing file is never removed: opening it says so.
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
  /// Scans `Mangayomi/local` folder (if exists) for Mangas/Animes and imports in library.
  ///
  /// **Folder structure:**
  /// ```
  /// Mangayomi/local/MangaName/CustomCover.jpg (optional)
  /// Mangayomi/local/MangaName/Chapter1/Page1.jpg
  /// Mangayomi/local/MangaName/Chapter2.cbz
  /// Mangayomi/local/AnimeName/Episode1.mp4
  /// Mangayomi/local/NovelName/NovelName.epub
  /// Mangayomi/local/Book.epub (a title of its own, as a CBZ or video there)
  /// ```
  /// A new EPUB book goes into the library; one removed from it stays out. A
  /// missing file is never removed: opening it says so.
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

/// The same, asked for (a pull to refresh): a failure, and books still
/// coming down from iCloud Drive, are said.

@ProviderFor(refreshLocalLibrary)
final refreshLocalLibraryProvider = RefreshLocalLibraryProvider._();

/// The same, asked for (a pull to refresh): a failure, and books still
/// coming down from iCloud Drive, are said.

final class RefreshLocalLibraryProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// The same, asked for (a pull to refresh): a failure, and books still
  /// coming down from iCloud Drive, are said.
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

/// Downloads the files of the local title at [link] that iCloud Drive keeps
/// off the device, on any network, and reads them in: opening a book that
/// came in on cellular.

@ProviderFor(downloadLocalTitle)
final downloadLocalTitleProvider = DownloadLocalTitleFamily._();

/// Downloads the files of the local title at [link] that iCloud Drive keeps
/// off the device, on any network, and reads them in: opening a book that
/// came in on cellular.

final class DownloadLocalTitleProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Downloads the files of the local title at [link] that iCloud Drive keeps
  /// off the device, on any network, and reads them in: opening a book that
  /// came in on cellular.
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
    r'f3bf9b572da15bc0c0af4380bb5f30fbeef1b835';

/// Downloads the files of the local title at [link] that iCloud Drive keeps
/// off the device, on any network, and reads them in: opening a book that
/// came in on cellular.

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

  /// Downloads the files of the local title at [link] that iCloud Drive keeps
  /// off the device, on any network, and reads them in: opening a book that
  /// came in on cellular.

  DownloadLocalTitleProvider call(String link) =>
      DownloadLocalTitleProvider._(argument: link, from: this);

  @override
  String toString() => r'downloadLocalTitleProvider';
}
