// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accent_from_covers_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a title's page takes its buttons and links from its cover.

@ProviderFor(AccentFromCoversState)
final accentFromCoversStateProvider = AccentFromCoversStateProvider._();

/// Whether a title's page takes its buttons and links from its cover.
final class AccentFromCoversStateProvider
    extends $NotifierProvider<AccentFromCoversState, bool> {
  /// Whether a title's page takes its buttons and links from its cover.
  AccentFromCoversStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accentFromCoversStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accentFromCoversStateHash();

  @$internal
  @override
  AccentFromCoversState create() => AccentFromCoversState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$accentFromCoversStateHash() =>
    r'ab6994b368a59902ba2566ced64190ff0e802197';

/// Whether a title's page takes its buttons and links from its cover.

abstract class _$AccentFromCoversState extends $Notifier<bool> {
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
