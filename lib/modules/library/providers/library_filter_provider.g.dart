// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One query for all, not one per chapter.

@ProviderFor(downloadedChapterIds)
final downloadedChapterIdsProvider = DownloadedChapterIdsProvider._();

/// One query for all, not one per chapter.

final class DownloadedChapterIdsProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  /// One query for all, not one per chapter.
  DownloadedChapterIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadedChapterIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadedChapterIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    return downloadedChapterIds(ref);
  }
}

String _$downloadedChapterIdsHash() =>
    r'65a652cb30e42b989e2e67eb9dae24992afe26f1';

/// One watch serves every chapter row: there are few unfinished downloads.

@ProviderFor(pendingDownloads)
final pendingDownloadsProvider = PendingDownloadsProvider._();

/// One watch serves every chapter row: there are few unfinished downloads.

final class PendingDownloadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<int, Download>>,
          Map<int, Download>,
          Stream<Map<int, Download>>
        >
    with
        $FutureModifier<Map<int, Download>>,
        $StreamProvider<Map<int, Download>> {
  /// One watch serves every chapter row: there are few unfinished downloads.
  PendingDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingDownloadsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingDownloadsHash();

  @$internal
  @override
  $StreamProviderElement<Map<int, Download>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<int, Download>> create(Ref ref) {
    return pendingDownloads(ref);
  }
}

String _$pendingDownloadsHash() => r'b6c4e53a2a2d06ddf3c085809bb432f031d35474';

@ProviderFor(trackedMangaIds)
final trackedMangaIdsProvider = TrackedMangaIdsProvider._();

final class TrackedMangaIdsProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  TrackedMangaIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackedMangaIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackedMangaIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    return trackedMangaIds(ref);
  }
}

String _$trackedMangaIdsHash() => r'e064ac70d937ca18fd1a4adc27849f149dbfa1fb';

@ProviderFor(filteredLibraryManga)
final filteredLibraryMangaProvider = FilteredLibraryMangaFamily._();

final class FilteredLibraryMangaProvider
    extends $FunctionalProvider<List<Manga>, List<Manga>, List<Manga>>
    with $Provider<List<Manga>> {
  FilteredLibraryMangaProvider._({
    required FilteredLibraryMangaFamily super.from,
    required ({
      List<Manga> data,
      int downloadFilterType,
      int unreadFilterType,
      int startedFilterType,
      int bookmarkedFilterType,
      int completedFilterType,
      int trackingFilterType,
      int finishedFilterType,
      int sortType,
      bool reverse,
      bool downloadedOnly,
      String searchQuery,
      bool ignoreFiltersOnSearch,
      List<String> sourceIds,
      Settings settings,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'filteredLibraryMangaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filteredLibraryMangaHash();

  @override
  String toString() {
    return r'filteredLibraryMangaProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<Manga>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Manga> create(Ref ref) {
    final argument =
        this.argument
            as ({
              List<Manga> data,
              int downloadFilterType,
              int unreadFilterType,
              int startedFilterType,
              int bookmarkedFilterType,
              int completedFilterType,
              int trackingFilterType,
              int finishedFilterType,
              int sortType,
              bool reverse,
              bool downloadedOnly,
              String searchQuery,
              bool ignoreFiltersOnSearch,
              List<String> sourceIds,
              Settings settings,
            });
    return filteredLibraryManga(
      ref,
      data: argument.data,
      downloadFilterType: argument.downloadFilterType,
      unreadFilterType: argument.unreadFilterType,
      startedFilterType: argument.startedFilterType,
      bookmarkedFilterType: argument.bookmarkedFilterType,
      completedFilterType: argument.completedFilterType,
      trackingFilterType: argument.trackingFilterType,
      finishedFilterType: argument.finishedFilterType,
      sortType: argument.sortType,
      reverse: argument.reverse,
      downloadedOnly: argument.downloadedOnly,
      searchQuery: argument.searchQuery,
      ignoreFiltersOnSearch: argument.ignoreFiltersOnSearch,
      sourceIds: argument.sourceIds,
      settings: argument.settings,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Manga> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Manga>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FilteredLibraryMangaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filteredLibraryMangaHash() =>
    r'1c8e8cd7179745050b84271ba88cff2a9e623e00';

final class FilteredLibraryMangaFamily extends $Family
    with
        $FunctionalFamilyOverride<
          List<Manga>,
          ({
            List<Manga> data,
            int downloadFilterType,
            int unreadFilterType,
            int startedFilterType,
            int bookmarkedFilterType,
            int completedFilterType,
            int trackingFilterType,
            int finishedFilterType,
            int sortType,
            bool reverse,
            bool downloadedOnly,
            String searchQuery,
            bool ignoreFiltersOnSearch,
            List<String> sourceIds,
            Settings settings,
          })
        > {
  FilteredLibraryMangaFamily._()
    : super(
        retry: null,
        name: r'filteredLibraryMangaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FilteredLibraryMangaProvider call({
    required List<Manga> data,
    required int downloadFilterType,
    required int unreadFilterType,
    required int startedFilterType,
    required int bookmarkedFilterType,
    required int completedFilterType,
    required int trackingFilterType,
    int finishedFilterType = 0,
    required int sortType,
    required bool reverse,
    required bool downloadedOnly,
    required String searchQuery,
    required bool ignoreFiltersOnSearch,
    required List<String> sourceIds,
    required Settings settings,
  }) => FilteredLibraryMangaProvider._(
    argument: (
      data: data,
      downloadFilterType: downloadFilterType,
      unreadFilterType: unreadFilterType,
      startedFilterType: startedFilterType,
      bookmarkedFilterType: bookmarkedFilterType,
      completedFilterType: completedFilterType,
      trackingFilterType: trackingFilterType,
      finishedFilterType: finishedFilterType,
      sortType: sortType,
      reverse: reverse,
      downloadedOnly: downloadedOnly,
      searchQuery: searchQuery,
      ignoreFiltersOnSearch: ignoreFiltersOnSearch,
      sourceIds: sourceIds,
      settings: settings,
    ),
    from: this,
  );

  @override
  String toString() => r'filteredLibraryMangaProvider';
}
