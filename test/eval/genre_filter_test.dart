import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/filter.dart';

CheckBoxFilter _checkBox(String name) => CheckBoxFilter(null, name, name, null);
TriStateFilter _triState(String name) => TriStateFilter(null, name, name, null);
SelectFilterOption _option(String name) => SelectFilterOption(name, name, null);

void main() {
  group('selectGenreFilter', () {
    test('ticks, includes or picks the genre, whatever its case', () {
      final box = _checkBox('Action');
      final other = _checkBox('Drama');
      final tri = _triState('Action');
      final list = SelectFilter(null, 'Genre', 0, [
        _option('All'),
        _option('Action'),
      ], null);
      for (final (what, filter, chosen) in <(String, dynamic, bool Function())>[
        (
          'checkbox',
          GroupFilter(null, 'Genres', [other, box], null),
          () => box.state && !other.state,
        ),
        (
          'tri-state',
          GroupFilter(null, 'Genres', [tri], null),
          () => tri.state == 1,
        ),
        ('list', list, () => list.state == 1),
      ]) {
        expect(selectGenreFilter([filter], ' action '), isTrue, reason: what);
        expect(chosen(), isTrue, reason: what);
      }
    });

    test('stops at the first filter with that name', () {
      final first = _checkBox('Action');
      final second = _checkBox('Action');
      final filters = [
        GroupFilter(null, 'Include', [first], null),
        GroupFilter(null, 'Also', [second], null),
      ];

      expect(selectGenreFilter(filters, 'Action'), isTrue);
      expect(first.state, isTrue);
      expect(second.state, isFalse);
    });

    test('changes nothing when no filter has that name', () {
      final drama = _checkBox('Drama');
      final list = SelectFilter(null, 'Genre', 0, [_option('All')], null);
      final filters = [
        GroupFilter(null, 'Genres', [drama], null),
        list,
      ];

      expect(selectGenreFilter(filters, 'Action'), isFalse);
      expect(drama.state, isFalse);
      expect(list.state, 0);
    });

    test('matches nothing it should not', () {
      final adult = _checkBox('Adult');
      expect(selectGenreFilter([adult], 'Adult'), isFalse);
      expect(adult.state, isFalse, reason: 'a checkbox outside a group');
      expect(selectGenreFilter([], 'Action'), isFalse);
      final blank = GroupFilter(null, 'Genres', [_checkBox('')], null);
      expect(selectGenreFilter([blank], '  '), isFalse);
    });
  });
}
