// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_backup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BackupFrequencyState)
final backupFrequencyStateProvider = BackupFrequencyStateProvider._();

final class BackupFrequencyStateProvider
    extends $NotifierProvider<BackupFrequencyState, int> {
  BackupFrequencyStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFrequencyStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupFrequencyStateHash();

  @$internal
  @override
  BackupFrequencyState create() => BackupFrequencyState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$backupFrequencyStateHash() =>
    r'1279e4d30c8e275bbf4bd1dc4746ebc08c1a29fb';

abstract class _$BackupFrequencyState extends $Notifier<int> {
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

@ProviderFor(AutoBackupLocationState)
final autoBackupLocationStateProvider = AutoBackupLocationStateProvider._();

final class AutoBackupLocationStateProvider
    extends $NotifierProvider<AutoBackupLocationState, (String, String)> {
  AutoBackupLocationStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoBackupLocationStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoBackupLocationStateHash();

  @$internal
  @override
  AutoBackupLocationState create() => AutoBackupLocationState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((String, String) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(String, String)>(value),
    );
  }
}

String _$autoBackupLocationStateHash() =>
    r'15ea8c749e5c58d070d94a7e2e15e202097df072';

abstract class _$AutoBackupLocationState extends $Notifier<(String, String)> {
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

@ProviderFor(checkAndBackup)
final checkAndBackupProvider = CheckAndBackupProvider._();

final class CheckAndBackupProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  CheckAndBackupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkAndBackupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkAndBackupHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return checkAndBackup(ref);
  }
}

String _$checkAndBackupHash() => r'1c7a0781b9a0e88b339bba7468253194d3797824';

/// The newest backup in the backup folder, so the reader can see the schedule
/// works and take it elsewhere; null without one.

@ProviderFor(lastBackup)
final lastBackupProvider = LastBackupProvider._();

/// The newest backup in the backup folder, so the reader can see the schedule
/// works and take it elsewhere; null without one.

final class LastBackupProvider
    extends
        $FunctionalProvider<
          AsyncValue<({String path, int size, DateTime written})?>,
          ({String path, int size, DateTime written})?,
          FutureOr<({String path, int size, DateTime written})?>
        >
    with
        $FutureModifier<({String path, int size, DateTime written})?>,
        $FutureProvider<({String path, int size, DateTime written})?> {
  /// The newest backup in the backup folder, so the reader can see the schedule
  /// works and take it elsewhere; null without one.
  LastBackupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastBackupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastBackupHash();

  @$internal
  @override
  $FutureProviderElement<({String path, int size, DateTime written})?>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<({String path, int size, DateTime written})?> create(Ref ref) {
    return lastBackup(ref);
  }
}

String _$lastBackupHash() => r'12b7aceccc36b12324b7b3cdfc94da1969b483e0';
