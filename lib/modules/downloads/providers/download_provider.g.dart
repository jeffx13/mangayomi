// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Downloads [chapter] once the gate lets it: every way of starting a download
/// ends up here.

@ProviderFor(downloadChapter)
final downloadChapterProvider = DownloadChapterFamily._();

/// Downloads [chapter] once the gate lets it: every way of starting a download
/// ends up here.

final class DownloadChapterProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Downloads [chapter] once the gate lets it: every way of starting a download
  /// ends up here.
  DownloadChapterProvider._({
    required DownloadChapterFamily super.from,
    required ({Chapter chapter, bool? useWifi}) super.argument,
  }) : super(
         retry: null,
         name: r'downloadChapterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadChapterHash();

  @override
  String toString() {
    return r'downloadChapterProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as ({Chapter chapter, bool? useWifi});
    return downloadChapter(
      ref,
      chapter: argument.chapter,
      useWifi: argument.useWifi,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadChapterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadChapterHash() => r'6d6776022102267e24730f8b065090bd09e56f90';

/// Downloads [chapter] once the gate lets it: every way of starting a download
/// ends up here.

final class DownloadChapterFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          ({Chapter chapter, bool? useWifi})
        > {
  DownloadChapterFamily._()
    : super(
        retry: null,
        name: r'downloadChapterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Downloads [chapter] once the gate lets it: every way of starting a download
  /// ends up here.

  DownloadChapterProvider call({required Chapter chapter, bool? useWifi}) =>
      DownloadChapterProvider._(
        argument: (chapter: chapter, useWifi: useWifi),
        from: this,
      );

  @override
  String toString() => r'downloadChapterProvider';
}
