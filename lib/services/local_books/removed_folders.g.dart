// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'removed_folders.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Names of local folders the user removed: their titles stay hidden until
/// a folder of that name is added again. Invalidated when the list changes.

@ProviderFor(removedLocalFolders)
final removedLocalFoldersProvider = RemovedLocalFoldersProvider._();

/// Names of local folders the user removed: their titles stay hidden until
/// a folder of that name is added again. Invalidated when the list changes.

final class RemovedLocalFoldersProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  /// Names of local folders the user removed: their titles stay hidden until
  /// a folder of that name is added again. Invalidated when the list changes.
  RemovedLocalFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'removedLocalFoldersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$removedLocalFoldersHash();

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    return removedLocalFolders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$removedLocalFoldersHash() =>
    r'92dc4f581c8217066ef9a7aba9b048c111f57728';
