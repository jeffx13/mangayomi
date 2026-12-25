// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_font_family.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `raw` is the stored name, `resolved` the family Flutter uses for it.

@ProviderFor(AppFontFamily)
final appFontFamilyProvider = AppFontFamilyProvider._();

/// `raw` is the stored name, `resolved` the family Flutter uses for it.
final class AppFontFamilyProvider
    extends $NotifierProvider<AppFontFamily, (String?, String?)> {
  /// `raw` is the stored name, `resolved` the family Flutter uses for it.
  AppFontFamilyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appFontFamilyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appFontFamilyHash();

  @$internal
  @override
  AppFontFamily create() => AppFontFamily();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((String?, String?) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(String?, String?)>(value),
    );
  }
}

String _$appFontFamilyHash() => r'58b2aae056ee344915e236deda51369b0ca5f26b';

/// `raw` is the stored name, `resolved` the family Flutter uses for it.

abstract class _$AppFontFamily extends $Notifier<(String?, String?)> {
  (String?, String?) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<(String?, String?), (String?, String?)>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<(String?, String?), (String?, String?)>,
              (String?, String?),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
