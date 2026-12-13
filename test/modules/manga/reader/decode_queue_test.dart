import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/src/ffi_image_decoder.dart';

/// A page just turned to is shown once its size is known, so size probes go
/// ahead of the tile decodes already waiting.
void main() {
  test('the highest priority goes first', () {
    expect(highestPriorityIndex([1, 4, 1000, 2]), 2);
  });

  test('equal priorities go in the order they were queued', () {
    expect(highestPriorityIndex([2, 8, 8, 1]), 1);
  });

  test('a lone job goes', () {
    expect(highestPriorityIndex([1]), 0);
  });
}
