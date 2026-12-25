// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_aloud.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Read aloud from the reader that starts it: with that closed or the phone
/// locked, this keeps the place, history and time in its stead.

@ProviderFor(ReadAloud)
final readAloudProvider = ReadAloudProvider._();

/// Read aloud from the reader that starts it: with that closed or the phone
/// locked, this keeps the place, history and time in its stead.
final class ReadAloudProvider extends $NotifierProvider<ReadAloud, Spoken?> {
  /// Read aloud from the reader that starts it: with that closed or the phone
  /// locked, this keeps the place, history and time in its stead.
  ReadAloudProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readAloudProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readAloudHash();

  @$internal
  @override
  ReadAloud create() => ReadAloud();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Spoken? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Spoken?>(value),
    );
  }
}

String _$readAloudHash() => r'02f100f40ad2300ec39911f281ffea15027d4886';

/// Read aloud from the reader that starts it: with that closed or the phone
/// locked, this keeps the place, history and time in its stead.

abstract class _$ReadAloud extends $Notifier<Spoken?> {
  Spoken? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Spoken?, Spoken?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Spoken?, Spoken?>,
              Spoken?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
