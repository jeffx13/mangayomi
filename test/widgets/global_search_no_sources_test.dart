import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/browse/global_search/no_sources_reason.dart';

void main() {
  test('says why there is nothing to search', () {
    for (final (installed, pinnedOnly, reason) in [
      (0, false, NoSourcesReason.noneInstalled),
      // Not "pin one" to someone with no sources.
      (0, true, NoSourcesReason.noneInstalled),
      (12, true, NoSourcesReason.nonePinned),
      // With the pinned filter off, only NSFW can have removed every source.
      (3, false, NoSourcesReason.allNsfw),
    ]) {
      expect(
        noSourcesReason(installed: installed, pinnedOnly: pinnedOnly),
        reason,
        reason: '$installed installed, pinned only: $pinnedOnly',
      );
    }
  });
}
