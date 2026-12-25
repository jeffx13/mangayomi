import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/reorder.dart';

void main() {
  test('moving down lands where the list was told to drop it', () {
    expect(moveItem(['a', 'b', 'c', 'd'], 0, 1), ['b', 'a', 'c', 'd']);
    expect(moveItem(['a', 'b', 'c', 'd'], 0, 2), ['b', 'c', 'a', 'd']);
    expect(moveItem(['a', 'b', 'c', 'd'], 1, 3), ['a', 'c', 'd', 'b']);
  });

  test('moving up and staying put', () {
    expect(moveItem(['a', 'b', 'c', 'd'], 3, 1), ['a', 'd', 'b', 'c']);
    expect(moveItem(['a', 'b', 'c'], 1, 1), ['a', 'b', 'c']);
  });
}
