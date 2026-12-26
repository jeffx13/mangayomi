// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bar_buttons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which buttons a bar holds, and in which order.

@ProviderFor(BarButtonsNotifier)
final barButtonsProvider = BarButtonsNotifierFamily._();

/// Which buttons a bar holds, and in which order.
final class BarButtonsNotifierProvider
    extends $NotifierProvider<BarButtonsNotifier, BarButtons> {
  /// Which buttons a bar holds, and in which order.
  BarButtonsNotifierProvider._({
    required BarButtonsNotifierFamily super.from,
    required BarOf super.argument,
  }) : super(
         retry: null,
         name: r'barButtonsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$barButtonsNotifierHash();

  @override
  String toString() {
    return r'barButtonsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BarButtonsNotifier create() => BarButtonsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BarButtons value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BarButtons>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BarButtonsNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$barButtonsNotifierHash() =>
    r'd6aeef687c14cde02caaa7d32852e850c630509e';

/// Which buttons a bar holds, and in which order.

final class BarButtonsNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          BarButtonsNotifier,
          BarButtons,
          BarButtons,
          BarButtons,
          BarOf
        > {
  BarButtonsNotifierFamily._()
    : super(
        retry: null,
        name: r'barButtonsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Which buttons a bar holds, and in which order.

  BarButtonsNotifierProvider call(BarOf bar) =>
      BarButtonsNotifierProvider._(argument: bar, from: this);

  @override
  String toString() => r'barButtonsProvider';
}

/// Which buttons a bar holds, and in which order.

abstract class _$BarButtonsNotifier extends $Notifier<BarButtons> {
  late final _$args = ref.$arg as BarOf;
  BarOf get bar => _$args;

  BarButtons build(BarOf bar);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BarButtons, BarButtons>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BarButtons, BarButtons>,
              BarButtons,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Whether the buttons of all three bars stand with their names.

@ProviderFor(BarNamesNotifier)
final barNamesProvider = BarNamesNotifierProvider._();

/// Whether the buttons of all three bars stand with their names.
final class BarNamesNotifierProvider
    extends $NotifierProvider<BarNamesNotifier, bool> {
  /// Whether the buttons of all three bars stand with their names.
  BarNamesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'barNamesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$barNamesNotifierHash();

  @$internal
  @override
  BarNamesNotifier create() => BarNamesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$barNamesNotifierHash() => r'158a5e4a10682782fde07833028811fc5641efc0';

/// Whether the buttons of all three bars stand with their names.

abstract class _$BarNamesNotifier extends $Notifier<bool> {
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
