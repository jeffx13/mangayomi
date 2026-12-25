// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracker_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sends progress to the trackers on a Ref that outlives the reader and player.
/// Stored first (Track.pendingSync): an unreachable tracker gets it later.

@ProviderFor(TrackerSync)
final trackerSyncProvider = TrackerSyncProvider._();

/// Sends progress to the trackers on a Ref that outlives the reader and player.
/// Stored first (Track.pendingSync): an unreachable tracker gets it later.
final class TrackerSyncProvider
    extends $NotifierProvider<TrackerSync, Set<int>> {
  /// Sends progress to the trackers on a Ref that outlives the reader and player.
  /// Stored first (Track.pendingSync): an unreachable tracker gets it later.
  TrackerSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackerSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackerSyncHash();

  @$internal
  @override
  TrackerSync create() => TrackerSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$trackerSyncHash() => r'396603d5a8bddbb8ff4e907161b560fd7d2c29ba';

/// Sends progress to the trackers on a Ref that outlives the reader and player.
/// Stored first (Track.pendingSync): an unreachable tracker gets it later.

abstract class _$TrackerSync extends $Notifier<Set<int>> {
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
