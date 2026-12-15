// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_video_list.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getVideoList)
final getVideoListProvider = GetVideoListFamily._();

final class GetVideoListProvider
    extends
        $FunctionalProvider<
          AsyncValue<(List<Video>, bool, List<String>, Directory?)>,
          (List<Video>, bool, List<String>, Directory?),
          FutureOr<(List<Video>, bool, List<String>, Directory?)>
        >
    with
        $FutureModifier<(List<Video>, bool, List<String>, Directory?)>,
        $FutureProvider<(List<Video>, bool, List<String>, Directory?)> {
  GetVideoListProvider._({
    required GetVideoListFamily super.from,
    required Chapter super.argument,
  }) : super(
         retry: null,
         name: r'getVideoListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getVideoListHash();

  @override
  String toString() {
    return r'getVideoListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<(List<Video>, bool, List<String>, Directory?)>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<(List<Video>, bool, List<String>, Directory?)> create(Ref ref) {
    final argument = this.argument as Chapter;
    return getVideoList(ref, episode: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetVideoListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getVideoListHash() => r'340fb100eba2f77f2754cb5201d554f813305bf0';

final class GetVideoListFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<(List<Video>, bool, List<String>, Directory?)>,
          Chapter
        > {
  GetVideoListFamily._()
    : super(
        retry: null,
        name: r'getVideoListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GetVideoListProvider call({required Chapter episode}) =>
      GetVideoListProvider._(argument: episode, from: this);

  @override
  String toString() => r'getVideoListProvider';
}

/// The episode's bullet comments: its downloaded copy, else the source's.
/// A failed fetch is an error here, which the 弹 pill offers to retry, but
/// not for a download, which is often watched without a network.

@ProviderFor(getDanmaku)
final getDanmakuProvider = GetDanmakuFamily._();

/// The episode's bullet comments: its downloaded copy, else the source's.
/// A failed fetch is an error here, which the 弹 pill offers to retry, but
/// not for a download, which is often watched without a network.

final class GetDanmakuProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Danmaku>>,
          List<Danmaku>,
          FutureOr<List<Danmaku>>
        >
    with $FutureModifier<List<Danmaku>>, $FutureProvider<List<Danmaku>> {
  /// The episode's bullet comments: its downloaded copy, else the source's.
  /// A failed fetch is an error here, which the 弹 pill offers to retry, but
  /// not for a download, which is often watched without a network.
  GetDanmakuProvider._({
    required GetDanmakuFamily super.from,
    required Chapter super.argument,
  }) : super(
         retry: null,
         name: r'getDanmakuProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getDanmakuHash();

  @override
  String toString() {
    return r'getDanmakuProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Danmaku>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Danmaku>> create(Ref ref) {
    final argument = this.argument as Chapter;
    return getDanmaku(ref, episode: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetDanmakuProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getDanmakuHash() => r'58b27810d51c818dff44925529fab3572ed038f9';

/// The episode's bullet comments: its downloaded copy, else the source's.
/// A failed fetch is an error here, which the 弹 pill offers to retry, but
/// not for a download, which is often watched without a network.

final class GetDanmakuFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Danmaku>>, Chapter> {
  GetDanmakuFamily._()
    : super(
        retry: null,
        name: r'getDanmakuProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The episode's bullet comments: its downloaded copy, else the source's.
  /// A failed fetch is an error here, which the 弹 pill offers to retry, but
  /// not for a download, which is often watched without a network.

  GetDanmakuProvider call({required Chapter episode}) =>
      GetDanmakuProvider._(argument: episode, from: this);

  @override
  String toString() => r'getDanmakuProvider';
}
