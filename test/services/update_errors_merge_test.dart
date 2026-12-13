import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/update_errors_provider.dart';

void main() {
  UpdateError error(int id, [String text = 'x']) =>
      UpdateError(mangaId: id, name: 'm$id', error: text);

  test('a run replaces the failures of the entries it tried', () {
    final merged = mergeUpdateErrors(
      [error(1, 'old'), error(2), error(3)],
      [1, 2],
      [error(1, 'new')],
    );
    expect(merged.map((e) => (e.mangaId, e.error)), [(3, 'x'), (1, 'new')]);
  });

  test('entries outside the run keep their failures', () {
    final merged = mergeUpdateErrors([error(5), error(6)], const [], const []);
    expect(merged.map((e) => e.mangaId), [5, 6]);
  });
}
