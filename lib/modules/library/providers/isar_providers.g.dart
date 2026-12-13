// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'isar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getAllMangaStream)
final getAllMangaStreamProvider = GetAllMangaStreamFamily._();

final class GetAllMangaStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Manga>>,
          List<Manga>,
          Stream<List<Manga>>
        >
    with $FutureModifier<List<Manga>>, $StreamProvider<List<Manga>> {
  GetAllMangaStreamProvider._({
    required GetAllMangaStreamFamily super.from,
    required ({int? categoryId, ItemType itemType}) super.argument,
  }) : super(
         retry: null,
         name: r'getAllMangaStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getAllMangaStreamHash();

  @override
  String toString() {
    return r'getAllMangaStreamProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Manga>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Manga>> create(Ref ref) {
    final argument = this.argument as ({int? categoryId, ItemType itemType});
    return getAllMangaStream(
      ref,
      categoryId: argument.categoryId,
      itemType: argument.itemType,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GetAllMangaStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getAllMangaStreamHash() => r'386f7b3434e48aa96b592a7260f8edc26331ee8d';

final class GetAllMangaStreamFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Manga>>,
          ({int? categoryId, ItemType itemType})
        > {
  GetAllMangaStreamFamily._()
    : super(
        retry: null,
        name: r'getAllMangaStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GetAllMangaStreamProvider call({
    required int? categoryId,
    required ItemType itemType,
  }) => GetAllMangaStreamProvider._(
    argument: (categoryId: categoryId, itemType: itemType),
    from: this,
  );

  @override
  String toString() => r'getAllMangaStreamProvider';
}

/// The library titles in [categoryId], or without a category when
/// [withoutCategories], filtered from the one list of all titles. That list
/// stays the same until the library changes, so the filtered result is
/// cached too; building a new list on every build refiltered the library.

@ProviderFor(libraryCategoryManga)
final libraryCategoryMangaProvider = LibraryCategoryMangaFamily._();

/// The library titles in [categoryId], or without a category when
/// [withoutCategories], filtered from the one list of all titles. That list
/// stays the same until the library changes, so the filtered result is
/// cached too; building a new list on every build refiltered the library.

final class LibraryCategoryMangaProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Manga>>,
          AsyncValue<List<Manga>>,
          AsyncValue<List<Manga>>
        >
    with $Provider<AsyncValue<List<Manga>>> {
  /// The library titles in [categoryId], or without a category when
  /// [withoutCategories], filtered from the one list of all titles. That list
  /// stays the same until the library changes, so the filtered result is
  /// cached too; building a new list on every build refiltered the library.
  LibraryCategoryMangaProvider._({
    required LibraryCategoryMangaFamily super.from,
    required ({ItemType itemType, int? categoryId, bool withoutCategories})
    super.argument,
  }) : super(
         retry: null,
         name: r'libraryCategoryMangaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryCategoryMangaHash();

  @override
  String toString() {
    return r'libraryCategoryMangaProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Manga>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Manga>> create(Ref ref) {
    final argument =
        this.argument
            as ({ItemType itemType, int? categoryId, bool withoutCategories});
    return libraryCategoryManga(
      ref,
      itemType: argument.itemType,
      categoryId: argument.categoryId,
      withoutCategories: argument.withoutCategories,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Manga>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Manga>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryCategoryMangaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryCategoryMangaHash() =>
    r'2fb37bd8c6ea986961024443f615da34c56c6894';

/// The library titles in [categoryId], or without a category when
/// [withoutCategories], filtered from the one list of all titles. That list
/// stays the same until the library changes, so the filtered result is
/// cached too; building a new list on every build refiltered the library.

final class LibraryCategoryMangaFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<Manga>>,
          ({ItemType itemType, int? categoryId, bool withoutCategories})
        > {
  LibraryCategoryMangaFamily._()
    : super(
        retry: null,
        name: r'libraryCategoryMangaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The library titles in [categoryId], or without a category when
  /// [withoutCategories], filtered from the one list of all titles. That list
  /// stays the same until the library changes, so the filtered result is
  /// cached too; building a new list on every build refiltered the library.

  LibraryCategoryMangaProvider call({
    required ItemType itemType,
    required int? categoryId,
    required bool withoutCategories,
  }) => LibraryCategoryMangaProvider._(
    argument: (
      itemType: itemType,
      categoryId: categoryId,
      withoutCategories: withoutCategories,
    ),
    from: this,
  );

  @override
  String toString() => r'libraryCategoryMangaProvider';
}

@ProviderFor(getAllMangaWithoutCategoriesStream)
final getAllMangaWithoutCategoriesStreamProvider =
    GetAllMangaWithoutCategoriesStreamFamily._();

final class GetAllMangaWithoutCategoriesStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Manga>>,
          List<Manga>,
          Stream<List<Manga>>
        >
    with $FutureModifier<List<Manga>>, $StreamProvider<List<Manga>> {
  GetAllMangaWithoutCategoriesStreamProvider._({
    required GetAllMangaWithoutCategoriesStreamFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'getAllMangaWithoutCategoriesStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() =>
      _$getAllMangaWithoutCategoriesStreamHash();

  @override
  String toString() {
    return r'getAllMangaWithoutCategoriesStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Manga>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Manga>> create(Ref ref) {
    final argument = this.argument as ItemType;
    return getAllMangaWithoutCategoriesStream(ref, itemType: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetAllMangaWithoutCategoriesStreamProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getAllMangaWithoutCategoriesStreamHash() =>
    r'7e22e4f7c5ebe653eb6b40e85d1bf7fedc86e2cb';

final class GetAllMangaWithoutCategoriesStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Manga>>, ItemType> {
  GetAllMangaWithoutCategoriesStreamFamily._()
    : super(
        retry: null,
        name: r'getAllMangaWithoutCategoriesStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GetAllMangaWithoutCategoriesStreamProvider call({
    required ItemType itemType,
  }) => GetAllMangaWithoutCategoriesStreamProvider._(
    argument: itemType,
    from: this,
  );

  @override
  String toString() => r'getAllMangaWithoutCategoriesStreamProvider';
}

@ProviderFor(getSettingsStream)
final getSettingsStreamProvider = GetSettingsStreamProvider._();

final class GetSettingsStreamProvider
    extends
        $FunctionalProvider<AsyncValue<Settings>, Settings, Stream<Settings>>
    with $FutureModifier<Settings>, $StreamProvider<Settings> {
  GetSettingsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getSettingsStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getSettingsStreamHash();

  @$internal
  @override
  $StreamProviderElement<Settings> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Settings> create(Ref ref) {
    return getSettingsStream(ref);
  }
}

String _$getSettingsStreamHash() => r'bbd743d60324ae71865df45d563399f8189de8f1';
