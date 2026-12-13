import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';

void main() {
  const unread = <String, int>{'read': 0, 'one': 1, 'three': 3, 'two': 2};

  test('ascending unread sort keeps zero-unread entries last', () {
    expect(
      sortByUnreadCount(unread.keys, unreadCountOf: (key) => unread[key]!),
      ['one', 'two', 'three', 'read'],
    );
  });

  test('descending unread sort also keeps zero-unread entries last', () {
    expect(
      sortByUnreadCount(
        unread.keys,
        unreadCountOf: (key) => unread[key]!,
        descending: true,
      ),
      ['three', 'two', 'one', 'read'],
    );
  });

  test('titles with equal unread counts keep their order in long lists', () {
    final ids = List.generate(200, (i) => i);
    int unreadOf(int id) => id % 3 == 0 ? 0 : 1 + id % 2;
    for (final descending in [false, true]) {
      final sorted = sortByUnreadCount(
        ids,
        unreadCountOf: unreadOf,
        descending: descending,
      );
      for (var i = 1; i < sorted.length; i++) {
        if (unreadOf(sorted[i - 1]) == unreadOf(sorted[i])) {
          expect(sorted[i - 1], lessThan(sorted[i]));
        }
      }
    }
  });
}
