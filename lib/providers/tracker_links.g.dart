// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracker_links.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(trackerLinks)
final trackerLinksProvider = TrackerLinksProvider._();

final class TrackerLinksProvider
    extends $FunctionalProvider<TrackerLinks, TrackerLinks, TrackerLinks>
    with $Provider<TrackerLinks> {
  TrackerLinksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackerLinksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackerLinksHash();

  @$internal
  @override
  $ProviderElement<TrackerLinks> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TrackerLinks create(Ref ref) {
    return trackerLinks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrackerLinks value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrackerLinks>(value),
    );
  }
}

String _$trackerLinksHash() => r'51e73db91d05d9aaff78f059488f64d5f0a56e82';
