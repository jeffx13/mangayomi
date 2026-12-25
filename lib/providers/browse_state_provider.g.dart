// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'browse_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AndroidProxyServerState)
final androidProxyServerStateProvider = AndroidProxyServerStateProvider._();

final class AndroidProxyServerStateProvider
    extends $NotifierProvider<AndroidProxyServerState, String> {
  AndroidProxyServerStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'androidProxyServerStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$androidProxyServerStateHash();

  @$internal
  @override
  AndroidProxyServerState create() => AndroidProxyServerState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$androidProxyServerStateHash() =>
    r'4fc8e3565feb0e56f6a1f4fe758d7eced53b77b5';

abstract class _$AndroidProxyServerState extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(OnlyIncludePinnedSourceState)
final onlyIncludePinnedSourceStateProvider =
    OnlyIncludePinnedSourceStateProvider._();

final class OnlyIncludePinnedSourceStateProvider
    extends $NotifierProvider<OnlyIncludePinnedSourceState, bool> {
  OnlyIncludePinnedSourceStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlyIncludePinnedSourceStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlyIncludePinnedSourceStateHash();

  @$internal
  @override
  OnlyIncludePinnedSourceState create() => OnlyIncludePinnedSourceState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$onlyIncludePinnedSourceStateHash() =>
    r'235015f40fd36b3a8253fcaf3f4ceae6e80d0282';

abstract class _$OnlyIncludePinnedSourceState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShowNSFWState)
final showNSFWStateProvider = ShowNSFWStateProvider._();

final class ShowNSFWStateProvider
    extends $NotifierProvider<ShowNSFWState, bool> {
  ShowNSFWStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showNSFWStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showNSFWStateHash();

  @$internal
  @override
  ShowNSFWState create() => ShowNSFWState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showNSFWStateHash() => r'a6f208f7bc81a61bec0afdc4a053ff6b5045f249';

abstract class _$ShowNSFWState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ShowNavDoubleTapTooltipState)
final showNavDoubleTapTooltipStateProvider =
    ShowNavDoubleTapTooltipStateProvider._();

final class ShowNavDoubleTapTooltipStateProvider
    extends $NotifierProvider<ShowNavDoubleTapTooltipState, bool> {
  ShowNavDoubleTapTooltipStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showNavDoubleTapTooltipStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showNavDoubleTapTooltipStateHash();

  @$internal
  @override
  ShowNavDoubleTapTooltipState create() => ShowNavDoubleTapTooltipState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showNavDoubleTapTooltipStateHash() =>
    r'0d623f4886cd09ecadcaf2fc6fcf225c4eac4f1c';

abstract class _$ShowNavDoubleTapTooltipState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ExtensionsRepoState)
final extensionsRepoStateProvider = ExtensionsRepoStateFamily._();

final class ExtensionsRepoStateProvider
    extends $NotifierProvider<ExtensionsRepoState, List<Repo>> {
  ExtensionsRepoStateProvider._({
    required ExtensionsRepoStateFamily super.from,
    required ItemType super.argument,
  }) : super(
         retry: null,
         name: r'extensionsRepoStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$extensionsRepoStateHash();

  @override
  String toString() {
    return r'extensionsRepoStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ExtensionsRepoState create() => ExtensionsRepoState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Repo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Repo>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExtensionsRepoStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$extensionsRepoStateHash() =>
    r'fea49b34e2e82d5b817c2ffd58e2f01c555f8015';

final class ExtensionsRepoStateFamily extends $Family
    with
        $ClassFamilyOverride<
          ExtensionsRepoState,
          List<Repo>,
          List<Repo>,
          List<Repo>,
          ItemType
        > {
  ExtensionsRepoStateFamily._()
    : super(
        retry: null,
        name: r'extensionsRepoStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ExtensionsRepoStateProvider call(ItemType itemType) =>
      ExtensionsRepoStateProvider._(argument: itemType, from: this);

  @override
  String toString() => r'extensionsRepoStateProvider';
}

abstract class _$ExtensionsRepoState extends $Notifier<List<Repo>> {
  late final _$args = ref.$arg as ItemType;
  ItemType get itemType => _$args;

  List<Repo> build(ItemType itemType);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Repo>, List<Repo>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Repo>, List<Repo>>,
              List<Repo>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(AutoUpdateExtensionsState)
final autoUpdateExtensionsStateProvider = AutoUpdateExtensionsStateProvider._();

final class AutoUpdateExtensionsStateProvider
    extends $NotifierProvider<AutoUpdateExtensionsState, bool> {
  AutoUpdateExtensionsStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoUpdateExtensionsStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoUpdateExtensionsStateHash();

  @$internal
  @override
  AutoUpdateExtensionsState create() => AutoUpdateExtensionsState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoUpdateExtensionsStateHash() =>
    r'bb108ae0345e8dc9bc73bdc34b155f8d656bc37b';

abstract class _$AutoUpdateExtensionsState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(CheckForExtensionsUpdateState)
final checkForExtensionsUpdateStateProvider =
    CheckForExtensionsUpdateStateProvider._();

final class CheckForExtensionsUpdateStateProvider
    extends $NotifierProvider<CheckForExtensionsUpdateState, bool> {
  CheckForExtensionsUpdateStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkForExtensionsUpdateStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkForExtensionsUpdateStateHash();

  @$internal
  @override
  CheckForExtensionsUpdateState create() => CheckForExtensionsUpdateState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$checkForExtensionsUpdateStateHash() =>
    r'8b72ffd81b76632032b1709fa1249b2cc08f502e';

abstract class _$CheckForExtensionsUpdateState extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The repository at [jsonUrl], or null when it is no index with sources.
/// Throws when the address can't be reached.

@ProviderFor(getRepoInfos)
final getRepoInfosProvider = GetRepoInfosFamily._();

/// The repository at [jsonUrl], or null when it is no index with sources.
/// Throws when the address can't be reached.

final class GetRepoInfosProvider
    extends
        $FunctionalProvider<
          AsyncValue<RepoInfo?>,
          RepoInfo?,
          FutureOr<RepoInfo?>
        >
    with $FutureModifier<RepoInfo?>, $FutureProvider<RepoInfo?> {
  /// The repository at [jsonUrl], or null when it is no index with sources.
  /// Throws when the address can't be reached.
  GetRepoInfosProvider._({
    required GetRepoInfosFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'getRepoInfosProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$getRepoInfosHash();

  @override
  String toString() {
    return r'getRepoInfosProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<RepoInfo?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<RepoInfo?> create(Ref ref) {
    final argument = this.argument as String;
    return getRepoInfos(ref, jsonUrl: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GetRepoInfosProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$getRepoInfosHash() => r'10da6730adf840133f12639c2330e42956852999';

/// The repository at [jsonUrl], or null when it is no index with sources.
/// Throws when the address can't be reached.

final class GetRepoInfosFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<RepoInfo?>, String> {
  GetRepoInfosFamily._()
    : super(
        retry: null,
        name: r'getRepoInfosProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The repository at [jsonUrl], or null when it is no index with sources.
  /// Throws when the address can't be reached.

  GetRepoInfosProvider call({required String jsonUrl}) =>
      GetRepoInfosProvider._(argument: jsonUrl, from: this);

  @override
  String toString() => r'getRepoInfosProvider';
}
