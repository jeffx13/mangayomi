// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_archive.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(importArchivesFromFile)
final importArchivesFromFileProvider = ImportArchivesFromFileFamily._();

final class ImportArchivesFromFileProvider
    extends $FunctionalProvider<AsyncValue<dynamic>, dynamic, FutureOr<dynamic>>
    with $FutureModifier<dynamic>, $FutureProvider<dynamic> {
  ImportArchivesFromFileProvider._({
    required ImportArchivesFromFileFamily super.from,
    required (Manga?, {ItemType itemType, bool init, bool splitChapters})
    super.argument,
  }) : super(
         retry: null,
         name: r'importArchivesFromFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$importArchivesFromFileHash();

  @override
  String toString() {
    return r'importArchivesFromFileProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<dynamic> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<dynamic> create(Ref ref) {
    final argument =
        this.argument
            as (Manga?, {ItemType itemType, bool init, bool splitChapters});
    return importArchivesFromFile(
      ref,
      argument.$1,
      itemType: argument.itemType,
      init: argument.init,
      splitChapters: argument.splitChapters,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ImportArchivesFromFileProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$importArchivesFromFileHash() =>
    r'e59233db24f27a34c5c1be08226f9e0e405aa13a';

final class ImportArchivesFromFileFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<dynamic>,
          (Manga?, {ItemType itemType, bool init, bool splitChapters})
        > {
  ImportArchivesFromFileFamily._()
    : super(
        retry: null,
        name: r'importArchivesFromFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ImportArchivesFromFileProvider call(
    Manga? mManga, {
    required ItemType itemType,
    required bool init,
    bool splitChapters = true,
  }) => ImportArchivesFromFileProvider._(
    argument: (
      mManga,
      itemType: itemType,
      init: init,
      splitChapters: splitChapters,
    ),
    from: this,
  );

  @override
  String toString() => r'importArchivesFromFileProvider';
}

/// A file opened in Mangayomi from Files or another app, taken into the
/// books folder. [path] is the copy iOS's handover made in a folder of its
/// own in tmp (ios/Runner/AppDelegate.swift, OpenedFiles), removed after.

@ProviderFor(openedFile)
final openedFileProvider = OpenedFileFamily._();

/// A file opened in Mangayomi from Files or another app, taken into the
/// books folder. [path] is the copy iOS's handover made in a folder of its
/// own in tmp (ios/Runner/AppDelegate.swift, OpenedFiles), removed after.

final class OpenedFileProvider
    extends $FunctionalProvider<AsyncValue<Manga?>, Manga?, FutureOr<Manga?>>
    with $FutureModifier<Manga?>, $FutureProvider<Manga?> {
  /// A file opened in Mangayomi from Files or another app, taken into the
  /// books folder. [path] is the copy iOS's handover made in a folder of its
  /// own in tmp (ios/Runner/AppDelegate.swift, OpenedFiles), removed after.
  OpenedFileProvider._({
    required OpenedFileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'openedFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openedFileHash();

  @override
  String toString() {
    return r'openedFileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Manga?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Manga?> create(Ref ref) {
    final argument = this.argument as String;
    return openedFile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OpenedFileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openedFileHash() => r'5d533e197b0162b5d3b88d1d68fc06eec265e9bc';

/// A file opened in Mangayomi from Files or another app, taken into the
/// books folder. [path] is the copy iOS's handover made in a folder of its
/// own in tmp (ios/Runner/AppDelegate.swift, OpenedFiles), removed after.

final class OpenedFileFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Manga?>, String> {
  OpenedFileFamily._()
    : super(
        retry: null,
        name: r'openedFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A file opened in Mangayomi from Files or another app, taken into the
  /// books folder. [path] is the copy iOS's handover made in a folder of its
  /// own in tmp (ios/Runner/AppDelegate.swift, OpenedFiles), removed after.

  OpenedFileProvider call(String path) =>
      OpenedFileProvider._(argument: path, from: this);

  @override
  String toString() => r'openedFileProvider';
}
