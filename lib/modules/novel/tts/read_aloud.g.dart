// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_aloud.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Read aloud, from the reader that starts it to the end of the book. With the
/// reader closed or the phone locked the voice reads on, and this keeps the
/// place, the history and the time that the reader otherwise would.

@ProviderFor(ReadAloud)
final readAloudProvider = ReadAloudProvider._();

/// Read aloud, from the reader that starts it to the end of the book. With the
/// reader closed or the phone locked the voice reads on, and this keeps the
/// place, the history and the time that the reader otherwise would.
final class ReadAloudProvider extends $NotifierProvider<ReadAloud, Spoken?> {
  /// Read aloud, from the reader that starts it to the end of the book. With the
  /// reader closed or the phone locked the voice reads on, and this keeps the
  /// place, the history and the time that the reader otherwise would.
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

String _$readAloudHash() => r'c3b300c237230d2560c23a9577d816fd1c52e377';

/// Read aloud, from the reader that starts it to the end of the book. With the
/// reader closed or the phone locked the voice reads on, and this keeps the
/// place, the history and the time that the reader otherwise would.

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
