// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LibraryDisplayTypeState)
final libraryDisplayTypeStateProvider = LibraryDisplayTypeStateFamily._();

final class LibraryDisplayTypeStateProvider
    extends $NotifierProvider<LibraryDisplayTypeState, DisplayType> {
  LibraryDisplayTypeStateProvider._({
    required LibraryDisplayTypeStateFamily super.from,
    required ({ItemType itemType, Settings settings}) super.argument,
  }) : super(
         retry: null,
         name: r'libraryDisplayTypeStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryDisplayTypeStateHash();

  @override
  String toString() {
    return r'libraryDisplayTypeStateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  LibraryDisplayTypeState create() => LibraryDisplayTypeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DisplayType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DisplayType>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryDisplayTypeStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryDisplayTypeStateHash() =>
    r'e2e427075b5b5f4de8cd138ed159b48fc00926e8';

final class LibraryDisplayTypeStateFamily extends $Family
    with
        $ClassFamilyOverride<
          LibraryDisplayTypeState,
          DisplayType,
          DisplayType,
          DisplayType,
          ({ItemType itemType, Settings settings})
        > {
  LibraryDisplayTypeStateFamily._()
    : super(
        retry: null,
        name: r'libraryDisplayTypeStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryDisplayTypeStateProvider call({
    required ItemType itemType,
    required Settings settings,
  }) => LibraryDisplayTypeStateProvider._(
    argument: (itemType: itemType, settings: settings),
    from: this,
  );

  @override
  String toString() => r'libraryDisplayTypeStateProvider';
}

abstract class _$LibraryDisplayTypeState extends $Notifier<DisplayType> {
  late final _$args = ref.$arg as ({ItemType itemType, Settings settings});
  ItemType get itemType => _$args.itemType;
  Settings get settings => _$args.settings;

  DisplayType build({required ItemType itemType, required Settings settings});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DisplayType, DisplayType>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DisplayType, DisplayType>,
              DisplayType,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(itemType: _$args.itemType, settings: _$args.settings),
    );
  }
}

@ProviderFor(LibraryGridSizeState)
final libraryGridSizeStateProvider = LibraryGridSizeStateFamily._();

final class LibraryGridSizeStateProvider
    extends $NotifierProvider<LibraryGridSizeState, int?> {
  LibraryGridSizeStateProvider._({
    required LibraryGridSizeStateFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'libraryGridSizeStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryGridSizeStateHash();

  @override
  String toString() {
    return r'libraryGridSizeStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LibraryGridSizeState create() => LibraryGridSizeState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryGridSizeStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryGridSizeStateHash() =>
    r'798490fcdaf76462d7b014d508a66fb85962b970';

final class LibraryGridSizeStateFamily extends $Family
    with
        $ClassFamilyOverride<LibraryGridSizeState, int?, int?, int?, ItemType> {
  LibraryGridSizeStateFamily._()
    : super(
        retry: null,
        name: r'libraryGridSizeStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryGridSizeStateProvider call({required ItemType itemType}) =>
      LibraryGridSizeStateProvider._(argument: itemType, from: this);

  @override
  String toString() => r'libraryGridSizeStateProvider';
}

abstract class _$LibraryGridSizeState extends $Notifier<int?> {
  late final _$args = ref.$arg as ItemType;
  ItemType get itemType => _$args;

  int? build({required ItemType itemType});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(itemType: _$args));
  }
}

/// 0 off, 1 only what matches, 2 only what does not.

@ProviderFor(LibraryFilterState)
final libraryFilterStateProvider = LibraryFilterStateFamily._();

/// 0 off, 1 only what matches, 2 only what does not.
final class LibraryFilterStateProvider
    extends $NotifierProvider<LibraryFilterState, int> {
  /// 0 off, 1 only what matches, 2 only what does not.
  LibraryFilterStateProvider._({
    required LibraryFilterStateFamily super.from,
    required ({ItemType itemType, LibraryFilter filter}) super.argument,
  }) : super(
         retry: null,
         name: r'libraryFilterStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryFilterStateHash();

  @override
  String toString() {
    return r'libraryFilterStateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  LibraryFilterState create() => LibraryFilterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryFilterStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryFilterStateHash() =>
    r'71fbe6647cea0cafa613f688ebea586d77147d7d';

/// 0 off, 1 only what matches, 2 only what does not.

final class LibraryFilterStateFamily extends $Family
    with
        $ClassFamilyOverride<
          LibraryFilterState,
          int,
          int,
          int,
          ({ItemType itemType, LibraryFilter filter})
        > {
  LibraryFilterStateFamily._()
    : super(
        retry: null,
        name: r'libraryFilterStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 0 off, 1 only what matches, 2 only what does not.

  LibraryFilterStateProvider call({
    required ItemType itemType,
    required LibraryFilter filter,
  }) => LibraryFilterStateProvider._(
    argument: (itemType: itemType, filter: filter),
    from: this,
  );

  @override
  String toString() => r'libraryFilterStateProvider';
}

/// 0 off, 1 only what matches, 2 only what does not.

abstract class _$LibraryFilterState extends $Notifier<int> {
  late final _$args = ref.$arg as ({ItemType itemType, LibraryFilter filter});
  ItemType get itemType => _$args.itemType;
  LibraryFilter get filter => _$args.filter;

  int build({required ItemType itemType, required LibraryFilter filter});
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
    return element.handleCreate(
      ref,
      () => build(itemType: _$args.itemType, filter: _$args.filter),
    );
  }
}

@ProviderFor(LibraryPickedSourcesState)
final libraryPickedSourcesStateProvider = LibraryPickedSourcesStateFamily._();

final class LibraryPickedSourcesStateProvider
    extends $NotifierProvider<LibraryPickedSourcesState, List<String>> {
  LibraryPickedSourcesStateProvider._({
    required LibraryPickedSourcesStateFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'libraryPickedSourcesStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryPickedSourcesStateHash();

  @override
  String toString() {
    return r'libraryPickedSourcesStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LibraryPickedSourcesState create() => LibraryPickedSourcesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryPickedSourcesStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryPickedSourcesStateHash() =>
    r'8335d09c5830fa8ce91b752c8cc87bd44176d811';

final class LibraryPickedSourcesStateFamily extends $Family
    with
        $ClassFamilyOverride<
          LibraryPickedSourcesState,
          List<String>,
          List<String>,
          List<String>,
          ItemType
        > {
  LibraryPickedSourcesStateFamily._()
    : super(
        retry: null,
        name: r'libraryPickedSourcesStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryPickedSourcesStateProvider call({required ItemType itemType}) =>
      LibraryPickedSourcesStateProvider._(argument: itemType, from: this);

  @override
  String toString() => r'libraryPickedSourcesStateProvider';
}

abstract class _$LibraryPickedSourcesState extends $Notifier<List<String>> {
  late final _$args = ref.$arg as ItemType;
  ItemType get itemType => _$args;

  List<String> build({required ItemType itemType});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(itemType: _$args));
  }
}

/// The same list until it changes: the filtered titles are kept under it.

@ProviderFor(librarySourceIds)
final librarySourceIdsProvider = LibrarySourceIdsFamily._();

/// The same list until it changes: the filtered titles are kept under it.

final class LibrarySourceIdsProvider
    extends $FunctionalProvider<List<String>, List<String>, List<String>>
    with $Provider<List<String>> {
  /// The same list until it changes: the filtered titles are kept under it.
  LibrarySourceIdsProvider._({
    required LibrarySourceIdsFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'librarySourceIdsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$librarySourceIdsHash();

  @override
  String toString() {
    return r'librarySourceIdsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    final argument = this.argument as ItemType;
    return librarySourceIds(ref, itemType: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibrarySourceIdsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$librarySourceIdsHash() => r'ac381552ec84e20848ecba95e2ee3f4efc1d923e';

/// The same list until it changes: the filtered titles are kept under it.

final class LibrarySourceIdsFamily extends $Family
    with $FunctionalFamilyOverride<List<String>, ItemType> {
  LibrarySourceIdsFamily._()
    : super(
        retry: null,
        name: r'librarySourceIdsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The same list until it changes: the filtered titles are kept under it.

  LibrarySourceIdsProvider call({required ItemType itemType}) =>
      LibrarySourceIdsProvider._(argument: itemType, from: this);

  @override
  String toString() => r'librarySourceIdsProvider';
}

@ProviderFor(libraryUnfiltered)
final libraryUnfilteredProvider = LibraryUnfilteredFamily._();

final class LibraryUnfilteredProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  LibraryUnfilteredProvider._({
    required LibraryUnfilteredFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'libraryUnfilteredProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryUnfilteredHash();

  @override
  String toString() {
    return r'libraryUnfilteredProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as ItemType;
    return libraryUnfiltered(ref, itemType: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryUnfilteredProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryUnfilteredHash() => r'9fc91163e5f2907abb6c5501a765d7223ccc0d36';

final class LibraryUnfilteredFamily extends $Family
    with $FunctionalFamilyOverride<bool, ItemType> {
  LibraryUnfilteredFamily._()
    : super(
        retry: null,
        name: r'libraryUnfilteredProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryUnfilteredProvider call({required ItemType itemType}) =>
      LibraryUnfilteredProvider._(argument: itemType, from: this);

  @override
  String toString() => r'libraryUnfilteredProvider';
}

@ProviderFor(LibrarySwitchState)
final librarySwitchStateProvider = LibrarySwitchStateFamily._();

final class LibrarySwitchStateProvider
    extends $NotifierProvider<LibrarySwitchState, bool> {
  LibrarySwitchStateProvider._({
    required LibrarySwitchStateFamily super.from,
    required ({ItemType itemType, Settings settings, LibrarySwitch which})
    super.argument,
  }) : super(
         retry: null,
         name: r'librarySwitchStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$librarySwitchStateHash();

  @override
  String toString() {
    return r'librarySwitchStateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  LibrarySwitchState create() => LibrarySwitchState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibrarySwitchStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$librarySwitchStateHash() =>
    r'14fe19e464e21b0262650daa953f6fb12cf573c2';

final class LibrarySwitchStateFamily extends $Family
    with
        $ClassFamilyOverride<
          LibrarySwitchState,
          bool,
          bool,
          bool,
          ({ItemType itemType, Settings settings, LibrarySwitch which})
        > {
  LibrarySwitchStateFamily._()
    : super(
        retry: null,
        name: r'librarySwitchStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibrarySwitchStateProvider call({
    required ItemType itemType,
    required Settings settings,
    required LibrarySwitch which,
  }) => LibrarySwitchStateProvider._(
    argument: (itemType: itemType, settings: settings, which: which),
    from: this,
  );

  @override
  String toString() => r'librarySwitchStateProvider';
}

abstract class _$LibrarySwitchState extends $Notifier<bool> {
  late final _$args =
      ref.$arg as ({ItemType itemType, Settings settings, LibrarySwitch which});
  ItemType get itemType => _$args.itemType;
  Settings get settings => _$args.settings;
  LibrarySwitch get which => _$args.which;

  bool build({
    required ItemType itemType,
    required Settings settings,
    required LibrarySwitch which,
  });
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
    return element.handleCreate(
      ref,
      () => build(
        itemType: _$args.itemType,
        settings: _$args.settings,
        which: _$args.which,
      ),
    );
  }
}

@ProviderFor(SortLibraryMangaState)
final sortLibraryMangaStateProvider = SortLibraryMangaStateFamily._();

final class SortLibraryMangaStateProvider
    extends $NotifierProvider<SortLibraryMangaState, SortLibraryManga> {
  SortLibraryMangaStateProvider._({
    required SortLibraryMangaStateFamily super.from,
    required ({ItemType itemType, Settings settings}) super.argument,
  }) : super(
         retry: null,
         name: r'sortLibraryMangaStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sortLibraryMangaStateHash();

  @override
  String toString() {
    return r'sortLibraryMangaStateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  SortLibraryMangaState create() => SortLibraryMangaState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SortLibraryManga value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SortLibraryManga>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SortLibraryMangaStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sortLibraryMangaStateHash() =>
    r'3f9ad71c0f673156484e1c8afdea9654d275ace6';

final class SortLibraryMangaStateFamily extends $Family
    with
        $ClassFamilyOverride<
          SortLibraryMangaState,
          SortLibraryManga,
          SortLibraryManga,
          SortLibraryManga,
          ({ItemType itemType, Settings settings})
        > {
  SortLibraryMangaStateFamily._()
    : super(
        retry: null,
        name: r'sortLibraryMangaStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SortLibraryMangaStateProvider call({
    required ItemType itemType,
    required Settings settings,
  }) => SortLibraryMangaStateProvider._(
    argument: (itemType: itemType, settings: settings),
    from: this,
  );

  @override
  String toString() => r'sortLibraryMangaStateProvider';
}

abstract class _$SortLibraryMangaState extends $Notifier<SortLibraryManga> {
  late final _$args = ref.$arg as ({ItemType itemType, Settings settings});
  ItemType get itemType => _$args.itemType;
  Settings get settings => _$args.settings;

  SortLibraryManga build({
    required ItemType itemType,
    required Settings settings,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SortLibraryManga, SortLibraryManga>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SortLibraryManga, SortLibraryManga>,
              SortLibraryManga,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(itemType: _$args.itemType, settings: _$args.settings),
    );
  }
}

@ProviderFor(MangasListState)
final mangasListStateProvider = MangasListStateProvider._();

final class MangasListStateProvider
    extends $NotifierProvider<MangasListState, Set<int>> {
  MangasListStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mangasListStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mangasListStateHash();

  @$internal
  @override
  MangasListState create() => MangasListState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$mangasListStateHash() => r'61c6477ea43c6113caa89ef13984cd4370d303ee';

abstract class _$MangasListState extends $Notifier<Set<int>> {
  Set<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
