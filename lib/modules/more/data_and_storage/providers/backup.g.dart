// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [scheduled] for the automatic backup: named as one, older ones are pruned
/// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
/// the schedule to tell.

@ProviderFor(doBackUp)
final doBackUpProvider = DoBackUpFamily._();

/// [scheduled] for the automatic backup: named as one, older ones are pruned
/// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
/// the schedule to tell.

final class DoBackUpProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// [scheduled] for the automatic backup: named as one, older ones are pruned
  /// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
  /// the schedule to tell.
  DoBackUpProvider._({
    required DoBackUpFamily super.from,
    required ({
      List<int> list,
      String path,
      BuildContext? context,
      bool scheduled,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'doBackUpProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$doBackUpHash();

  @override
  String toString() {
    return r'doBackUpProvider'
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
              List<int> list,
              String path,
              BuildContext? context,
              bool scheduled,
            });
    return doBackUp(
      ref,
      list: argument.list,
      path: argument.path,
      context: argument.context,
      scheduled: argument.scheduled,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DoBackUpProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$doBackUpHash() => r'aedbedfe58b26fb8f49e78e64b045e261457dffd';

/// [scheduled] for the automatic backup: named as one, older ones are pruned
/// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
/// the schedule to tell.

final class DoBackUpFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          ({List<int> list, String path, BuildContext? context, bool scheduled})
        > {
  DoBackUpFamily._()
    : super(
        retry: null,
        name: r'doBackUpProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [scheduled] for the automatic backup: named as one, older ones are pruned
  /// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
  /// the schedule to tell.

  DoBackUpProvider call({
    required List<int> list,
    required String path,
    required BuildContext? context,
    bool scheduled = false,
  }) => DoBackUpProvider._(
    argument: (list: list, path: path, context: context, scheduled: scheduled),
    from: this,
  );

  @override
  String toString() => r'doBackUpProvider';
}
