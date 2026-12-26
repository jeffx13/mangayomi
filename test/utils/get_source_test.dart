import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/utils.dart';

import '../support/test_db.dart';

void main() {
  test('a source is found by id, else by name and language', () async {
    await openTestDb();
    await sourceRepository.putAll([
      Source(id: 1, name: 'One', lang: 'en', sourceCode: 'a', isAdded: false),
      Source(id: 2, name: 'Two', lang: 'en', sourceCode: 'b', isAdded: true),
      Source(id: 3, name: 'Two', lang: 'ja', sourceCode: 'c', isAdded: true),
    ]);
    int? found(String name, int? id, {bool installedOnly = false}) =>
        getSource('en', name, id, installedOnly: installedOnly)?.id;

    expect(found('Two', 1), 1);
    expect(found('two', 9), 2);
    expect(found('Two', null), 2);
    expect(found('One', 1, installedOnly: true), isNull);
    expect(found('Two', 1, installedOnly: true), 2);
    expect(found('Gone', 9), isNull);
  });
}
