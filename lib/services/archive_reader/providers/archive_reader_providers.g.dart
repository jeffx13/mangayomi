// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'archive_reader_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getArchivesDataFromFile)
final getArchivesDataFromFileProvider = GetArchivesDataFromFileFamily._();

final class GetArchivesDataFromFileProvider
    extends
        $FunctionalProvider<
          AsyncValue<(String, LocalExtensionType, Uint8List, String)>,
          (String, LocalExtensionType, Uint8List, String),
          FutureOr<(String, LocalExtensionType, Uint8List, String)>
        >
    with
        $FutureModifier<(String, LocalExtensionType, Uint8List, String)>,
        $FutureProvider<(String, LocalExtensionType, Uint8List, String)> {
  GetArchivesDataFromFileProvider._({
    required GetArchivesDataFromFileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'getArchivesDataFromFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getArchivesDataFromFileHash();

  @override
  String toString() {
    return r'getArchivesDataFromFileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<(String, LocalExtensionType, Uint8List, String)>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<(String, LocalExtensionType, Uint8List, String)> create(Ref ref) {
    final argument = this.argument as String;
    return getArchivesDataFromFile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetArchivesDataFromFileProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getArchivesDataFromFileHash() =>
    r'e039e57cf9dc6e15d7261b2adeaef5b769a0b649';

final class GetArchivesDataFromFileFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<(String, LocalExtensionType, Uint8List, String)>,
          String
        > {
  GetArchivesDataFromFileFamily._()
    : super(
        retry: null,
        name: r'getArchivesDataFromFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GetArchivesDataFromFileProvider call(String path) =>
      GetArchivesDataFromFileProvider._(argument: path, from: this);

  @override
  String toString() => r'getArchivesDataFromFileProvider';
}
