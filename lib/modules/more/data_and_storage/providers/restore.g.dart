// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restore.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A caller that previewed the backup passes it decoded, with its [secrets]
/// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.

@ProviderFor(doRestore)
final doRestoreProvider = DoRestoreFamily._();

/// A caller that previewed the backup passes it decoded, with its [secrets]
/// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.

final class DoRestoreProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// A caller that previewed the backup passes it decoded, with its [secrets]
  /// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.
  DoRestoreProvider._({
    required DoRestoreFamily super.from,
    required ({
      String path,
      BuildContext context,
      bool merge,
      Map<String, bool> categoryDecisions,
      Map<String, int> sourceDecisions,
      Map<String, dynamic>? decodedMangayomiBackup,
      BackupSecrets? secrets,
      bool? syncAfterRestore,
      String? safetyCopy,
      bool rollsBack,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'doRestoreProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$doRestoreHash();

  @override
  String toString() {
    return r'doRestoreProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument =
        this.argument
            as ({
              String path,
              BuildContext context,
              bool merge,
              Map<String, bool> categoryDecisions,
              Map<String, int> sourceDecisions,
              Map<String, dynamic>? decodedMangayomiBackup,
              BackupSecrets? secrets,
              bool? syncAfterRestore,
              String? safetyCopy,
              bool rollsBack,
            });
    return doRestore(
      ref,
      path: argument.path,
      context: argument.context,
      merge: argument.merge,
      categoryDecisions: argument.categoryDecisions,
      sourceDecisions: argument.sourceDecisions,
      decodedMangayomiBackup: argument.decodedMangayomiBackup,
      secrets: argument.secrets,
      syncAfterRestore: argument.syncAfterRestore,
      safetyCopy: argument.safetyCopy,
      rollsBack: argument.rollsBack,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DoRestoreProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$doRestoreHash() => r'8ff95c0d4aab7b8c871b6a75732252961c200b27';

/// A caller that previewed the backup passes it decoded, with its [secrets]
/// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.

final class DoRestoreFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          ({
            String path,
            BuildContext context,
            bool merge,
            Map<String, bool> categoryDecisions,
            Map<String, int> sourceDecisions,
            Map<String, dynamic>? decodedMangayomiBackup,
            BackupSecrets? secrets,
            bool? syncAfterRestore,
            String? safetyCopy,
            bool rollsBack,
          })
        > {
  DoRestoreFamily._()
    : super(
        retry: null,
        name: r'doRestoreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A caller that previewed the backup passes it decoded, with its [secrets]
  /// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.

  DoRestoreProvider call({
    required String path,
    required BuildContext context,
    bool merge = false,
    Map<String, bool> categoryDecisions = const {},
    Map<String, int> sourceDecisions = const {},
    Map<String, dynamic>? decodedMangayomiBackup,
    BackupSecrets? secrets,
    bool? syncAfterRestore,
    String? safetyCopy,
    bool rollsBack = false,
  }) => DoRestoreProvider._(
    argument: (
      path: path,
      context: context,
      merge: merge,
      categoryDecisions: categoryDecisions,
      sourceDecisions: sourceDecisions,
      decodedMangayomiBackup: decodedMangayomiBackup,
      secrets: secrets,
      syncAfterRestore: syncAfterRestore,
      safetyCopy: safetyCopy,
      rollsBack: rollsBack,
    ),
    from: this,
  );

  @override
  String toString() => r'doRestoreProvider';
}
