// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'downloads_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OnlyOnWifiState)
final onlyOnWifiStateProvider = OnlyOnWifiStateProvider._();

final class OnlyOnWifiStateProvider
    extends $NotifierProvider<OnlyOnWifiState, bool> {
  OnlyOnWifiStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlyOnWifiStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlyOnWifiStateHash();

  @$internal
  @override
  OnlyOnWifiState create() => OnlyOnWifiState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$onlyOnWifiStateHash() => r'bbef106b7ea72aba2d76160ae4a3fc19b473d712';

abstract class _$OnlyOnWifiState extends $Notifier<bool> {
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

/// 0 is no limit.

@ProviderFor(DownloadRoomState)
final downloadRoomStateProvider = DownloadRoomStateProvider._();

/// 0 is no limit.
final class DownloadRoomStateProvider
    extends $NotifierProvider<DownloadRoomState, int> {
  /// 0 is no limit.
  DownloadRoomStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadRoomStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadRoomStateHash();

  @$internal
  @override
  DownloadRoomState create() => DownloadRoomState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadRoomStateHash() => r'0bb46f54be1ab379a3553da15ab75566d40b8474';

/// 0 is no limit.

abstract class _$DownloadRoomState extends $Notifier<int> {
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

/// Whether downloads that start by themselves wait for their hours, and the
/// minutes of the day those are from and to.

@ProviderFor(DownloadHoursState)
final downloadHoursStateProvider = DownloadHoursStateProvider._();

/// Whether downloads that start by themselves wait for their hours, and the
/// minutes of the day those are from and to.
final class DownloadHoursStateProvider
    extends
        $NotifierProvider<DownloadHoursState, ({int from, bool only, int to})> {
  /// Whether downloads that start by themselves wait for their hours, and the
  /// minutes of the day those are from and to.
  DownloadHoursStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadHoursStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadHoursStateHash();

  @$internal
  @override
  DownloadHoursState create() => DownloadHoursState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int from, bool only, int to}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int from, bool only, int to})>(
        value,
      ),
    );
  }
}

String _$downloadHoursStateHash() =>
    r'a0d27a88e1f7ba6b43ec2061682e7742de1efabd';

/// Whether downloads that start by themselves wait for their hours, and the
/// minutes of the day those are from and to.

abstract class _$DownloadHoursState
    extends $Notifier<({int from, bool only, int to})> {
  ({int from, bool only, int to}) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({int from, bool only, int to}),
              ({int from, bool only, int to})
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({int from, bool only, int to}),
                ({int from, bool only, int to})
              >,
              ({int from, bool only, int to}),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SaveAsCBZArchiveState)
final saveAsCBZArchiveStateProvider = SaveAsCBZArchiveStateProvider._();

final class SaveAsCBZArchiveStateProvider
    extends $NotifierProvider<SaveAsCBZArchiveState, bool> {
  SaveAsCBZArchiveStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveAsCBZArchiveStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveAsCBZArchiveStateHash();

  @$internal
  @override
  SaveAsCBZArchiveState create() => SaveAsCBZArchiveState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$saveAsCBZArchiveStateHash() =>
    r'1b167bc81b71380e76377764c7dae1f6e9970384';

abstract class _$SaveAsCBZArchiveState extends $Notifier<bool> {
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

@ProviderFor(DeleteDownloadAfterReadingState)
final deleteDownloadAfterReadingStateProvider =
    DeleteDownloadAfterReadingStateProvider._();

final class DeleteDownloadAfterReadingStateProvider
    extends $NotifierProvider<DeleteDownloadAfterReadingState, bool> {
  DeleteDownloadAfterReadingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteDownloadAfterReadingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteDownloadAfterReadingStateHash();

  @$internal
  @override
  DeleteDownloadAfterReadingState create() => DeleteDownloadAfterReadingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$deleteDownloadAfterReadingStateHash() =>
    r'3514658267819da22d079222ce4c237ceec02e62';

abstract class _$DeleteDownloadAfterReadingState extends $Notifier<bool> {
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

@ProviderFor(DownloadLocationState)
final downloadLocationStateProvider = DownloadLocationStateProvider._();

final class DownloadLocationStateProvider
    extends $NotifierProvider<DownloadLocationState, (String, String)> {
  DownloadLocationStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadLocationStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadLocationStateHash();

  @$internal
  @override
  DownloadLocationState create() => DownloadLocationState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((String, String) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(String, String)>(value),
    );
  }
}

String _$downloadLocationStateHash() =>
    r'e0e035b9d905da4ec440e5b9f4f774359c8c6c1c';

abstract class _$DownloadLocationState extends $Notifier<(String, String)> {
  (String, String) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<(String, String), (String, String)>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<(String, String), (String, String)>,
              (String, String),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ConcurrentDownloadsState)
final concurrentDownloadsStateProvider = ConcurrentDownloadsStateProvider._();

final class ConcurrentDownloadsStateProvider
    extends $NotifierProvider<ConcurrentDownloadsState, int> {
  ConcurrentDownloadsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'concurrentDownloadsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$concurrentDownloadsStateHash();

  @$internal
  @override
  ConcurrentDownloadsState create() => ConcurrentDownloadsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$concurrentDownloadsStateHash() =>
    r'1f67e39e8c251e9f650e04ba4def45c618111fa8';

abstract class _$ConcurrentDownloadsState extends $Notifier<int> {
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

@ProviderFor(AllowConcurrentDownloadsState)
final allowConcurrentDownloadsStateProvider =
    AllowConcurrentDownloadsStateProvider._();

final class AllowConcurrentDownloadsStateProvider
    extends $NotifierProvider<AllowConcurrentDownloadsState, bool> {
  AllowConcurrentDownloadsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allowConcurrentDownloadsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allowConcurrentDownloadsStateHash();

  @$internal
  @override
  AllowConcurrentDownloadsState create() => AllowConcurrentDownloadsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$allowConcurrentDownloadsStateHash() =>
    r'78a4a23f4123ff9c4efb3b7499395f3221e3ce3c';

abstract class _$AllowConcurrentDownloadsState extends $Notifier<bool> {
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

@ProviderFor(DownloadDelaySecondsState)
final downloadDelaySecondsStateProvider = DownloadDelaySecondsStateProvider._();

final class DownloadDelaySecondsStateProvider
    extends $NotifierProvider<DownloadDelaySecondsState, int> {
  DownloadDelaySecondsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadDelaySecondsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadDelaySecondsStateHash();

  @$internal
  @override
  DownloadDelaySecondsState create() => DownloadDelaySecondsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadDelaySecondsStateHash() =>
    r'8d7d85f3b37fe025360e7cd152d3a7170c9050bd';

abstract class _$DownloadDelaySecondsState extends $Notifier<int> {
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

@ProviderFor(DownloadNewChaptersState)
final downloadNewChaptersStateProvider = DownloadNewChaptersStateProvider._();

final class DownloadNewChaptersStateProvider
    extends $NotifierProvider<DownloadNewChaptersState, bool> {
  DownloadNewChaptersStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadNewChaptersStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadNewChaptersStateHash();

  @$internal
  @override
  DownloadNewChaptersState create() => DownloadNewChaptersState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$downloadNewChaptersStateHash() =>
    r'20cd0cdeacee5eaab37ee2ed980e17b9c484862e';

abstract class _$DownloadNewChaptersState extends $Notifier<bool> {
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

@ProviderFor(DownloadNewChaptersCategoriesState)
final downloadNewChaptersCategoriesStateProvider =
    DownloadNewChaptersCategoriesStateProvider._();

final class DownloadNewChaptersCategoriesStateProvider
    extends $NotifierProvider<DownloadNewChaptersCategoriesState, List<int>> {
  DownloadNewChaptersCategoriesStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadNewChaptersCategoriesStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$downloadNewChaptersCategoriesStateHash();

  @$internal
  @override
  DownloadNewChaptersCategoriesState create() =>
      DownloadNewChaptersCategoriesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<int>>(value),
    );
  }
}

String _$downloadNewChaptersCategoriesStateHash() =>
    r'e28d04534bd9d77111575e9c6e0cd850699a86b1';

abstract class _$DownloadNewChaptersCategoriesState
    extends $Notifier<List<int>> {
  List<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<int>, List<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<int>, List<int>>,
              List<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DownloadNewChaptersExcludedCategoriesState)
final downloadNewChaptersExcludedCategoriesStateProvider =
    DownloadNewChaptersExcludedCategoriesStateProvider._();

final class DownloadNewChaptersExcludedCategoriesStateProvider
    extends
        $NotifierProvider<
          DownloadNewChaptersExcludedCategoriesState,
          List<int>
        > {
  DownloadNewChaptersExcludedCategoriesStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadNewChaptersExcludedCategoriesStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$downloadNewChaptersExcludedCategoriesStateHash();

  @$internal
  @override
  DownloadNewChaptersExcludedCategoriesState create() =>
      DownloadNewChaptersExcludedCategoriesState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<int>>(value),
    );
  }
}

String _$downloadNewChaptersExcludedCategoriesStateHash() =>
    r'c89244316120b4e6faa433a5c66be53ecb576c0d';

abstract class _$DownloadNewChaptersExcludedCategoriesState
    extends $Notifier<List<int>> {
  List<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<int>, List<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<int>, List<int>>,
              List<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DownloadAheadWhileReadingState)
final downloadAheadWhileReadingStateProvider =
    DownloadAheadWhileReadingStateProvider._();

final class DownloadAheadWhileReadingStateProvider
    extends $NotifierProvider<DownloadAheadWhileReadingState, int> {
  DownloadAheadWhileReadingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadAheadWhileReadingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadAheadWhileReadingStateHash();

  @$internal
  @override
  DownloadAheadWhileReadingState create() => DownloadAheadWhileReadingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadAheadWhileReadingStateHash() =>
    r'4212a943dd2c10428e38bf792b10db3df7ad87ec';

abstract class _$DownloadAheadWhileReadingState extends $Notifier<int> {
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

@ProviderFor(DownloadAheadWhileWatchingState)
final downloadAheadWhileWatchingStateProvider =
    DownloadAheadWhileWatchingStateProvider._();

final class DownloadAheadWhileWatchingStateProvider
    extends $NotifierProvider<DownloadAheadWhileWatchingState, int> {
  DownloadAheadWhileWatchingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadAheadWhileWatchingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadAheadWhileWatchingStateHash();

  @$internal
  @override
  DownloadAheadWhileWatchingState create() => DownloadAheadWhileWatchingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadAheadWhileWatchingStateHash() =>
    r'31d13e7c300a69298b4c946879a9817ab9a32bbd';

abstract class _$DownloadAheadWhileWatchingState extends $Notifier<int> {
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

@ProviderFor(DeleteAfterReadingSlotState)
final deleteAfterReadingSlotStateProvider =
    DeleteAfterReadingSlotStateProvider._();

final class DeleteAfterReadingSlotStateProvider
    extends $NotifierProvider<DeleteAfterReadingSlotState, int> {
  DeleteAfterReadingSlotStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteAfterReadingSlotStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteAfterReadingSlotStateHash();

  @$internal
  @override
  DeleteAfterReadingSlotState create() => DeleteAfterReadingSlotState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$deleteAfterReadingSlotStateHash() =>
    r'1ca8e0583f0eabec83bf125eb1b6e7f2bd2c2631';

abstract class _$DeleteAfterReadingSlotState extends $Notifier<int> {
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

@ProviderFor(DeleteBookmarkedAfterReadingState)
final deleteBookmarkedAfterReadingStateProvider =
    DeleteBookmarkedAfterReadingStateProvider._();

final class DeleteBookmarkedAfterReadingStateProvider
    extends $NotifierProvider<DeleteBookmarkedAfterReadingState, bool> {
  DeleteBookmarkedAfterReadingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteBookmarkedAfterReadingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$deleteBookmarkedAfterReadingStateHash();

  @$internal
  @override
  DeleteBookmarkedAfterReadingState create() =>
      DeleteBookmarkedAfterReadingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$deleteBookmarkedAfterReadingStateHash() =>
    r'0707363a107d2e55ea40de0438162c4b6722710b';

abstract class _$DeleteBookmarkedAfterReadingState extends $Notifier<bool> {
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

@ProviderFor(DownloadVideoQualityState)
final downloadVideoQualityStateProvider = DownloadVideoQualityStateProvider._();

final class DownloadVideoQualityStateProvider
    extends $NotifierProvider<DownloadVideoQualityState, int> {
  DownloadVideoQualityStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadVideoQualityStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadVideoQualityStateHash();

  @$internal
  @override
  DownloadVideoQualityState create() => DownloadVideoQualityState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadVideoQualityStateHash() =>
    r'10e17ef84ebab19ee23ed2b849ece27bed870b18';

abstract class _$DownloadVideoQualityState extends $Notifier<int> {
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

@ProviderFor(KeepScreenOnWhileDownloadingState)
final keepScreenOnWhileDownloadingStateProvider =
    KeepScreenOnWhileDownloadingStateProvider._();

final class KeepScreenOnWhileDownloadingStateProvider
    extends $NotifierProvider<KeepScreenOnWhileDownloadingState, bool> {
  KeepScreenOnWhileDownloadingStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keepScreenOnWhileDownloadingStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$keepScreenOnWhileDownloadingStateHash();

  @$internal
  @override
  KeepScreenOnWhileDownloadingState create() =>
      KeepScreenOnWhileDownloadingState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$keepScreenOnWhileDownloadingStateHash() =>
    r'e1f0d60e033d6899438f5c64d096295afe01ea05';

abstract class _$KeepScreenOnWhileDownloadingState extends $Notifier<bool> {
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
