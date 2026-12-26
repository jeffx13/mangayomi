// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bangumi_tracker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
/// an anime's progress is the episodes marked watched, a book's two counts.

@ProviderFor(BangumiTracker)
final bangumiTrackerProvider = BangumiTrackerFamily._();

/// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
/// an anime's progress is the episodes marked watched, a book's two counts.
final class BangumiTrackerProvider
    extends $NotifierProvider<BangumiTracker, void> {
  /// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
  /// an anime's progress is the episodes marked watched, a book's two counts.
  BangumiTrackerProvider._({
    required BangumiTrackerFamily super.from,
    required ({int syncId, ItemType? itemType, dynamic widgetRef})
    super.argument,
  }) : super(
         retry: null,
         name: r'bangumiTrackerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bangumiTrackerHash();

  @override
  String toString() {
    return r'bangumiTrackerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  BangumiTracker create() => BangumiTracker();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BangumiTrackerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bangumiTrackerHash() => r'792eb2b94d773e343d078f4259507977d2a50a81';

/// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
/// an anime's progress is the episodes marked watched, a book's two counts.

final class BangumiTrackerFamily extends $Family
    with
        $ClassFamilyOverride<
          BangumiTracker,
          void,
          void,
          void,
          ({int syncId, ItemType? itemType, dynamic widgetRef})
        > {
  BangumiTrackerFamily._()
    : super(
        retry: null,
        name: r'bangumiTrackerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
  /// an anime's progress is the episodes marked watched, a book's two counts.

  BangumiTrackerProvider call({
    required int syncId,
    ItemType? itemType,
    required dynamic widgetRef,
  }) => BangumiTrackerProvider._(
    argument: (syncId: syncId, itemType: itemType, widgetRef: widgetRef),
    from: this,
  );

  @override
  String toString() => r'bangumiTrackerProvider';
}

/// Bangumi (bgm.tv). Its statuses are wish, done, doing, on hold and dropped;
/// an anime's progress is the episodes marked watched, a book's two counts.

abstract class _$BangumiTracker extends $Notifier<void> {
  late final _$args =
      ref.$arg as ({int syncId, ItemType? itemType, dynamic widgetRef});
  int get syncId => _$args.syncId;
  ItemType? get itemType => _$args.itemType;
  dynamic get widgetRef => _$args.widgetRef;

  void build({
    required int syncId,
    ItemType? itemType,
    required dynamic widgetRef,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        syncId: _$args.syncId,
        itemType: _$args.itemType,
        widgetRef: _$args.widgetRef,
      ),
    );
  }
}
