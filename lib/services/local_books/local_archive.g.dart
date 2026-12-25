// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_archive.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What an import of books made of the files: those [picked], or else ones
/// asked for now.

@ProviderFor(importArchivesFromFile)
final importArchivesFromFileProvider = ImportArchivesFromFileFamily._();

/// What an import of books made of the files: those [picked], or else ones
/// asked for now.

final class ImportArchivesFromFileProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImportResult>,
          ImportResult,
          FutureOr<ImportResult>
        >
    with $FutureModifier<ImportResult>, $FutureProvider<ImportResult> {
  /// What an import of books made of the files: those [picked], or else ones
  /// asked for now.
  ImportArchivesFromFileProvider._({
    required ImportArchivesFromFileFamily super.from,
    required (
      Manga?, {
      ItemType itemType,
      bool splitChapters,
      List<PlatformFile>? picked,
    })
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
  $FutureProviderElement<ImportResult> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ImportResult> create(Ref ref) {
    final argument =
        this.argument
            as (
              Manga?, {
              ItemType itemType,
              bool splitChapters,
              List<PlatformFile>? picked,
            });
    return importArchivesFromFile(
      ref,
      argument.$1,
      itemType: argument.itemType,
      splitChapters: argument.splitChapters,
      picked: argument.picked,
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
    r'32c8d434d5af7b6d22683cf79e3ad8861aa50477';

/// What an import of books made of the files: those [picked], or else ones
/// asked for now.

final class ImportArchivesFromFileFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ImportResult>,
          (
            Manga?, {
            ItemType itemType,
            bool splitChapters,
            List<PlatformFile>? picked,
          })
        > {
  ImportArchivesFromFileFamily._()
    : super(
        retry: null,
        name: r'importArchivesFromFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What an import of books made of the files: those [picked], or else ones
  /// asked for now.

  ImportArchivesFromFileProvider call(
    Manga? mManga, {
    required ItemType itemType,
    bool splitChapters = true,
    List<PlatformFile>? picked,
  }) => ImportArchivesFromFileProvider._(
    argument: (
      mManga,
      itemType: itemType,
      splitChapters: splitChapters,
      picked: picked,
    ),
    from: this,
  );

  @override
  String toString() => r'importArchivesFromFileProvider';
}

/// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
/// removed after the import.

@ProviderFor(openedFiles)
final openedFilesProvider = OpenedFilesFamily._();

/// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
/// removed after the import.

final class OpenedFilesProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImportResult>,
          ImportResult,
          FutureOr<ImportResult>
        >
    with $FutureModifier<ImportResult>, $FutureProvider<ImportResult> {
  /// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
  /// removed after the import.
  OpenedFilesProvider._({
    required OpenedFilesFamily super.from,
    required (List<String>, {String? series}) super.argument,
  }) : super(
         retry: null,
         name: r'openedFilesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openedFilesHash();

  @override
  String toString() {
    return r'openedFilesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ImportResult> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ImportResult> create(Ref ref) {
    final argument = this.argument as (List<String>, {String? series});
    return openedFiles(ref, argument.$1, series: argument.series);
  }

  @override
  bool operator ==(Object other) {
    return other is OpenedFilesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openedFilesHash() => r'2228f43cc3877b89e953feaea5372498afa31bd9';

/// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
/// removed after the import.

final class OpenedFilesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ImportResult>,
          (List<String>, {String? series})
        > {
  OpenedFilesFamily._()
    : super(
        retry: null,
        name: r'openedFilesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Each of [paths] is a copy under Opened (OpenedFiles.swift, OpenedFiles.kt),
  /// removed after the import.

  OpenedFilesProvider call(List<String> paths, {String? series}) =>
      OpenedFilesProvider._(argument: (paths, series: series), from: this);

  @override
  String toString() => r'openedFilesProvider';
}
