// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The chapters selected on a title's page, told apart by id: the page's
/// chapters are new copies each time the title is written, as marking one
/// read does, and the selection outlives them.

@ProviderFor(ChaptersListState)
final chaptersListStateProvider = ChaptersListStateProvider._();

/// The chapters selected on a title's page, told apart by id: the page's
/// chapters are new copies each time the title is written, as marking one
/// read does, and the selection outlives them.
final class ChaptersListStateProvider
    extends $NotifierProvider<ChaptersListState, List<Chapter>> {
  /// The chapters selected on a title's page, told apart by id: the page's
  /// chapters are new copies each time the title is written, as marking one
  /// read does, and the selection outlives them.
  ChaptersListStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chaptersListStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chaptersListStateHash();

  @$internal
  @override
  ChaptersListState create() => ChaptersListState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Chapter> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Chapter>>(value),
    );
  }
}

String _$chaptersListStateHash() => r'dde0f746e54761ea866b125810e07aab8b8694a5';

/// The chapters selected on a title's page, told apart by id: the page's
/// chapters are new copies each time the title is written, as marking one
/// read does, and the selection outlives them.

abstract class _$ChaptersListState extends $Notifier<List<Chapter>> {
  List<Chapter> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Chapter>, List<Chapter>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Chapter>, List<Chapter>>,
              List<Chapter>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(IsLongPressedState)
final isLongPressedStateProvider = IsLongPressedStateProvider._();

final class IsLongPressedStateProvider
    extends $NotifierProvider<IsLongPressedState, bool> {
  IsLongPressedStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isLongPressedStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isLongPressedStateHash();

  @$internal
  @override
  IsLongPressedState create() => IsLongPressedState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isLongPressedStateHash() =>
    r'26fe435e8381046a30e3f6c4495303946aa3aaa7';

abstract class _$IsLongPressedState extends $Notifier<bool> {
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

@ProviderFor(SortChapterState)
final sortChapterStateProvider = SortChapterStateFamily._();

final class SortChapterStateProvider
    extends $NotifierProvider<SortChapterState, SortChapter> {
  SortChapterStateProvider._({
    required SortChapterStateFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'sortChapterStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sortChapterStateHash();

  @override
  String toString() {
    return r'sortChapterStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SortChapterState create() => SortChapterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SortChapter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SortChapter>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SortChapterStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sortChapterStateHash() => r'4710b20195f1953405c7a6a34ab11f32910dc801';

final class SortChapterStateFamily extends $Family
    with
        $ClassFamilyOverride<
          SortChapterState,
          SortChapter,
          SortChapter,
          SortChapter,
          int
        > {
  SortChapterStateFamily._()
    : super(
        retry: null,
        name: r'sortChapterStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SortChapterStateProvider call({required int mangaId}) =>
      SortChapterStateProvider._(argument: mangaId, from: this);

  @override
  String toString() => r'sortChapterStateProvider';
}

abstract class _$SortChapterState extends $Notifier<SortChapter> {
  late final _$args = ref.$arg as int;
  int get mangaId => _$args;

  SortChapter build({required int mangaId});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SortChapter, SortChapter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SortChapter, SortChapter>,
              SortChapter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(mangaId: _$args));
  }
}

@ProviderFor(ChapterFilterDownloadedState)
final chapterFilterDownloadedStateProvider =
    ChapterFilterDownloadedStateFamily._();

final class ChapterFilterDownloadedStateProvider
    extends $NotifierProvider<ChapterFilterDownloadedState, int> {
  ChapterFilterDownloadedStateProvider._({
    required ChapterFilterDownloadedStateFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'chapterFilterDownloadedStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterFilterDownloadedStateHash();

  @override
  String toString() {
    return r'chapterFilterDownloadedStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChapterFilterDownloadedState create() => ChapterFilterDownloadedState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterFilterDownloadedStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterFilterDownloadedStateHash() =>
    r'43e6381f896ed2af70da6eea1d8b9081af12073b';

final class ChapterFilterDownloadedStateFamily extends $Family
    with
        $ClassFamilyOverride<ChapterFilterDownloadedState, int, int, int, int> {
  ChapterFilterDownloadedStateFamily._()
    : super(
        retry: null,
        name: r'chapterFilterDownloadedStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChapterFilterDownloadedStateProvider call({required int mangaId}) =>
      ChapterFilterDownloadedStateProvider._(argument: mangaId, from: this);

  @override
  String toString() => r'chapterFilterDownloadedStateProvider';
}

abstract class _$ChapterFilterDownloadedState extends $Notifier<int> {
  late final _$args = ref.$arg as int;
  int get mangaId => _$args;

  int build({required int mangaId});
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
    return element.handleCreate(ref, () => build(mangaId: _$args));
  }
}

@ProviderFor(ChapterFilterUnreadState)
final chapterFilterUnreadStateProvider = ChapterFilterUnreadStateFamily._();

final class ChapterFilterUnreadStateProvider
    extends $NotifierProvider<ChapterFilterUnreadState, int> {
  ChapterFilterUnreadStateProvider._({
    required ChapterFilterUnreadStateFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'chapterFilterUnreadStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterFilterUnreadStateHash();

  @override
  String toString() {
    return r'chapterFilterUnreadStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChapterFilterUnreadState create() => ChapterFilterUnreadState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterFilterUnreadStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterFilterUnreadStateHash() =>
    r'757be3a687541fd7a07aec0cae37d2d94cabe7c7';

final class ChapterFilterUnreadStateFamily extends $Family
    with $ClassFamilyOverride<ChapterFilterUnreadState, int, int, int, int> {
  ChapterFilterUnreadStateFamily._()
    : super(
        retry: null,
        name: r'chapterFilterUnreadStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChapterFilterUnreadStateProvider call({required int mangaId}) =>
      ChapterFilterUnreadStateProvider._(argument: mangaId, from: this);

  @override
  String toString() => r'chapterFilterUnreadStateProvider';
}

abstract class _$ChapterFilterUnreadState extends $Notifier<int> {
  late final _$args = ref.$arg as int;
  int get mangaId => _$args;

  int build({required int mangaId});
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
    return element.handleCreate(ref, () => build(mangaId: _$args));
  }
}

@ProviderFor(ChapterFilterBookmarkedState)
final chapterFilterBookmarkedStateProvider =
    ChapterFilterBookmarkedStateFamily._();

final class ChapterFilterBookmarkedStateProvider
    extends $NotifierProvider<ChapterFilterBookmarkedState, int> {
  ChapterFilterBookmarkedStateProvider._({
    required ChapterFilterBookmarkedStateFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'chapterFilterBookmarkedStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterFilterBookmarkedStateHash();

  @override
  String toString() {
    return r'chapterFilterBookmarkedStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChapterFilterBookmarkedState create() => ChapterFilterBookmarkedState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterFilterBookmarkedStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterFilterBookmarkedStateHash() =>
    r'727ae579b1cb33520515312833a328f48bb5695a';

final class ChapterFilterBookmarkedStateFamily extends $Family
    with
        $ClassFamilyOverride<ChapterFilterBookmarkedState, int, int, int, int> {
  ChapterFilterBookmarkedStateFamily._()
    : super(
        retry: null,
        name: r'chapterFilterBookmarkedStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChapterFilterBookmarkedStateProvider call({required int mangaId}) =>
      ChapterFilterBookmarkedStateProvider._(argument: mangaId, from: this);

  @override
  String toString() => r'chapterFilterBookmarkedStateProvider';
}

abstract class _$ChapterFilterBookmarkedState extends $Notifier<int> {
  late final _$args = ref.$arg as int;
  int get mangaId => _$args;

  int build({required int mangaId});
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
    return element.handleCreate(ref, () => build(mangaId: _$args));
  }
}

@ProviderFor(ChapterFilterResultState)
final chapterFilterResultStateProvider = ChapterFilterResultStateFamily._();

final class ChapterFilterResultStateProvider
    extends $NotifierProvider<ChapterFilterResultState, bool> {
  ChapterFilterResultStateProvider._({
    required ChapterFilterResultStateFamily super.from,
    required Manga super.argument,
  }) : super(
         retry: null,
         name: r'chapterFilterResultStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapterFilterResultStateHash();

  @override
  String toString() {
    return r'chapterFilterResultStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChapterFilterResultState create() => ChapterFilterResultState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterFilterResultStateProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapterFilterResultStateHash() =>
    r'ed7adcf7a9d34c3614547735b48789bb004f49cd';

final class ChapterFilterResultStateFamily extends $Family
    with
        $ClassFamilyOverride<
          ChapterFilterResultState,
          bool,
          bool,
          bool,
          Manga
        > {
  ChapterFilterResultStateFamily._()
    : super(
        retry: null,
        name: r'chapterFilterResultStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChapterFilterResultStateProvider call({required Manga manga}) =>
      ChapterFilterResultStateProvider._(argument: manga, from: this);

  @override
  String toString() => r'chapterFilterResultStateProvider';
}

abstract class _$ChapterFilterResultState extends $Notifier<bool> {
  late final _$args = ref.$arg as Manga;
  Manga get manga => _$args;

  bool build({required Manga manga});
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
    return element.handleCreate(ref, () => build(manga: _$args));
  }
}

@ProviderFor(ChaptersListttState)
final chaptersListttStateProvider = ChaptersListttStateProvider._();

final class ChaptersListttStateProvider
    extends $NotifierProvider<ChaptersListttState, List<Chapter>> {
  ChaptersListttStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chaptersListttStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chaptersListttStateHash();

  @$internal
  @override
  ChaptersListttState create() => ChaptersListttState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Chapter> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Chapter>>(value),
    );
  }
}

String _$chaptersListttStateHash() =>
    r'fe080a63ed17eb2926023c5fd9a881540f28d944';

abstract class _$ChaptersListttState extends $Notifier<List<Chapter>> {
  List<Chapter> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Chapter>, List<Chapter>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Chapter>, List<Chapter>>,
              List<Chapter>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ScanlatorsFilterState)
final scanlatorsFilterStateProvider = ScanlatorsFilterStateFamily._();

final class ScanlatorsFilterStateProvider
    extends
        $NotifierProvider<
          ScanlatorsFilterState,
          (List<String>, List<String>, List<String>)
        > {
  ScanlatorsFilterStateProvider._({
    required ScanlatorsFilterStateFamily super.from,
    required Manga super.argument,
  }) : super(
         retry: null,
         name: r'scanlatorsFilterStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$scanlatorsFilterStateHash();

  @override
  String toString() {
    return r'scanlatorsFilterStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ScanlatorsFilterState create() => ScanlatorsFilterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((List<String>, List<String>, List<String>) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<(List<String>, List<String>, List<String>)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ScanlatorsFilterStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$scanlatorsFilterStateHash() =>
    r'20b35359bd751fdb9eeddf4f81ca34198cf58000';

final class ScanlatorsFilterStateFamily extends $Family
    with
        $ClassFamilyOverride<
          ScanlatorsFilterState,
          (List<String>, List<String>, List<String>),
          (List<String>, List<String>, List<String>),
          (List<String>, List<String>, List<String>),
          Manga
        > {
  ScanlatorsFilterStateFamily._()
    : super(
        retry: null,
        name: r'scanlatorsFilterStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ScanlatorsFilterStateProvider call(Manga manga) =>
      ScanlatorsFilterStateProvider._(argument: manga, from: this);

  @override
  String toString() => r'scanlatorsFilterStateProvider';
}

abstract class _$ScanlatorsFilterState
    extends $Notifier<(List<String>, List<String>, List<String>)> {
  late final _$args = ref.$arg as Manga;
  Manga get manga => _$args;

  (List<String>, List<String>, List<String>) build(Manga manga);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              (List<String>, List<String>, List<String>),
              (List<String>, List<String>, List<String>)
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                (List<String>, List<String>, List<String>),
                (List<String>, List<String>, List<String>)
              >,
              (List<String>, List<String>, List<String>),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
