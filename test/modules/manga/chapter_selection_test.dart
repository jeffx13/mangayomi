import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';

// a new copy each time, as the page gets once the title is written
Chapter _c(int id) => Chapter(mangaId: 1, name: 'Chapter $id')..id = id;

void main() {
  late ProviderContainer container;
  late ChaptersListState selection;

  setUp(() {
    container = ProviderContainer();
    container.listen(chaptersListStateProvider, (_, _) {});
    container.listen(isLongPressedStateProvider, (_, _) {});
    selection = container.read(chaptersListStateProvider.notifier);
  });
  tearDown(() => container.dispose());

  List<int?> ids() => [
    for (final c in container.read(chaptersListStateProvider)) c.id,
  ];

  test('a chapter stays selected across copies, and toggles off by id', () {
    selection.update(_c(1));
    expect(selection.isSelected(_c(1)), isTrue);
    selection.update(_c(1));
    expect(ids(), isEmpty);
  });

  test('select many adds each chapter once', () {
    selection.update(_c(2));
    selection.selectMany([_c(1), _c(2), _c(3)]);
    expect(ids()..sort(), [1, 2, 3]);
  });

  test('invert selects the others, and nothing left ends the selection', () {
    final all = [_c(1), _c(2), _c(3)];
    selection.update(_c(2));
    selection.invert(all);
    expect(ids(), [1, 3]);
    container.read(isLongPressedStateProvider.notifier).update(true);
    selection.selectMany(all);
    selection.invert(all);
    expect(ids(), isEmpty);
    expect(container.read(isLongPressedStateProvider), isFalse);
  });

  test('a range runs from the last selected to the one clicked', () {
    final all = [_c(1), _c(2), _c(3), _c(4)];
    selection.update(_c(1));
    selection.selectRange(_c(3), all);
    expect(ids()..sort(), [1, 2, 3]);
  });
}
