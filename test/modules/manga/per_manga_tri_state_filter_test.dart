import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/detail/providers/per_manga_tri_state_filter.dart';

class _Filter with PerMangaTriStateFilter<(int, int)> {
  _Filter(this.mangaId, this.records);
  @override
  final int mangaId;
  List<(int, int)> records;
  @override
  int state = 0;
  @override
  List<(int, int)> currentList() => records;
  @override
  int mangaIdOf((int, int) e) => e.$1;
  @override
  int typeOf((int, int) e) => e.$2;
  @override
  (int, int) create(int mangaId, int type) => (mangaId, type);
  @override
  void persist(List<(int, int)> updated) => records = updated;
}

void main() {
  test('turning a filter off drops its record', () {
    final f = _Filter(1, [(2, 1)])..setType(2);
    expect(f.records, [(2, 1), (1, 2)]);
    f.setType(0);
    expect(f.records, [(2, 1)]);
    expect(f.getType(), 0);
  });
}
