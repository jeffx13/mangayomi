// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [scheduled] for the automatic backup: named as one, and older ones are
/// pruned once it's written (see [autoBackupsToPrune]). Whether it was written.

@ProviderFor(doBackUp)
final doBackUpProvider = DoBackUpFamily._();

/// [scheduled] for the automatic backup: named as one, and older ones are
/// pruned once it's written (see [autoBackupsToPrune]). Whether it was written.

final class DoBackUpProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// [scheduled] for the automatic backup: named as one, and older ones are
  /// pruned once it's written (see [autoBackupsToPrune]). Whether it was written.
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
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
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

String _$doBackUpHash() => r'b053cac06a2109b8d73472f10ef6f313d1d9180a';

/// [scheduled] for the automatic backup: named as one, and older ones are
/// pruned once it's written (see [autoBackupsToPrune]). Whether it was written.

final class DoBackUpFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<bool>,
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

  /// [scheduled] for the automatic backup: named as one, and older ones are
  /// pruned once it's written (see [autoBackupsToPrune]). Whether it was written.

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
