// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_archive.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// False when the books folder cannot be reached and nothing was added.

@ProviderFor(importArchivesFromFile)
final importArchivesFromFileProvider = ImportArchivesFromFileFamily._();

/// False when the books folder cannot be reached and nothing was added.

final class ImportArchivesFromFileProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// False when the books folder cannot be reached and nothing was added.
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
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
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
    r'a05a76de0990ffd24621957f533ae01cdbf2bcbe';

/// False when the books folder cannot be reached and nothing was added.

final class ImportArchivesFromFileFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<bool>,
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

  /// False when the books folder cannot be reached and nothing was added.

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

/// Imports a file opened in Mangayomi from Files or another app into the
/// books folder. [path] is the copy iOS made in its own folder in tmp
/// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.

@ProviderFor(openedFile)
final openedFileProvider = OpenedFileFamily._();

/// Imports a file opened in Mangayomi from Files or another app into the
/// books folder. [path] is the copy iOS made in its own folder in tmp
/// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.

final class OpenedFileProvider
    extends $FunctionalProvider<AsyncValue<Manga?>, Manga?, FutureOr<Manga?>>
    with $FutureModifier<Manga?>, $FutureProvider<Manga?> {
  /// Imports a file opened in Mangayomi from Files or another app into the
  /// books folder. [path] is the copy iOS made in its own folder in tmp
  /// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.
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

/// Imports a file opened in Mangayomi from Files or another app into the
/// books folder. [path] is the copy iOS made in its own folder in tmp
/// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.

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

  /// Imports a file opened in Mangayomi from Files or another app into the
  /// books folder. [path] is the copy iOS made in its own folder in tmp
  /// (ios/Runner/AppDelegate.swift, OpenedFiles); it is removed afterwards.

  OpenedFileProvider call(String path) =>
      OpenedFileProvider._(argument: path, from: this);

  @override
  String toString() => r'openedFileProvider';
}
