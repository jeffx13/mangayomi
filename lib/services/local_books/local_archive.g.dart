// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_archive.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What an import of books made of the files.

@ProviderFor(importArchivesFromFile)
final importArchivesFromFileProvider = ImportArchivesFromFileFamily._();

/// What an import of books made of the files.

final class ImportArchivesFromFileProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImportResult>,
          ImportResult,
          FutureOr<ImportResult>
        >
    with $FutureModifier<ImportResult>, $FutureProvider<ImportResult> {
  /// What an import of books made of the files.
  ImportArchivesFromFileProvider._({
    required ImportArchivesFromFileFamily super.from,
    required (Manga?, {ItemType itemType, bool splitChapters}) super.argument,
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
        this.argument as (Manga?, {ItemType itemType, bool splitChapters});
    return importArchivesFromFile(
      ref,
      argument.$1,
      itemType: argument.itemType,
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
    r'b0e53011f5c4ed2ef18d0e932282811466ed183e';

/// What an import of books made of the files.

final class ImportArchivesFromFileFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ImportResult>,
          (Manga?, {ItemType itemType, bool splitChapters})
        > {
  ImportArchivesFromFileFamily._()
    : super(
        retry: null,
        name: r'importArchivesFromFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What an import of books made of the files.

  ImportArchivesFromFileProvider call(
    Manga? mManga, {
    required ItemType itemType,
    bool splitChapters = true,
  }) => ImportArchivesFromFileProvider._(
    argument: (mManga, itemType: itemType, splitChapters: splitChapters),
    from: this,
  );

  @override
  String toString() => r'importArchivesFromFileProvider';
}

/// Imports files opened in Mangayomi from Files or another app into the
/// books folder. Each of [paths] is the copy iOS made in its own folder in
/// tmp (ios/Runner/AppDelegate.swift, OpenedFiles); they are removed
/// afterwards. See [importIntoBooksFolder] for [series].

@ProviderFor(openedFiles)
final openedFilesProvider = OpenedFilesFamily._();

/// Imports files opened in Mangayomi from Files or another app into the
/// books folder. Each of [paths] is the copy iOS made in its own folder in
/// tmp (ios/Runner/AppDelegate.swift, OpenedFiles); they are removed
/// afterwards. See [importIntoBooksFolder] for [series].

final class OpenedFilesProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImportResult>,
          ImportResult,
          FutureOr<ImportResult>
        >
    with $FutureModifier<ImportResult>, $FutureProvider<ImportResult> {
  /// Imports files opened in Mangayomi from Files or another app into the
  /// books folder. Each of [paths] is the copy iOS made in its own folder in
  /// tmp (ios/Runner/AppDelegate.swift, OpenedFiles); they are removed
  /// afterwards. See [importIntoBooksFolder] for [series].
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

/// Imports files opened in Mangayomi from Files or another app into the
/// books folder. Each of [paths] is the copy iOS made in its own folder in
/// tmp (ios/Runner/AppDelegate.swift, OpenedFiles); they are removed
/// afterwards. See [importIntoBooksFolder] for [series].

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

  /// Imports files opened in Mangayomi from Files or another app into the
  /// books folder. Each of [paths] is the copy iOS made in its own folder in
  /// tmp (ios/Runner/AppDelegate.swift, OpenedFiles); they are removed
  /// afterwards. See [importIntoBooksFolder] for [series].

  OpenedFilesProvider call(List<String> paths, {String? series}) =>
      OpenedFilesProvider._(argument: (paths, series: series), from: this);

  @override
  String toString() => r'openedFilesProvider';
}
