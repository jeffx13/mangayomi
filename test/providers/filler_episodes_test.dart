import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:path/path.dart' as p;

import '../support/pump_until.dart';
import '../support/test_db.dart';
import '../support/test_paths.dart';
import '../support/titles.dart';

void main() {
  test('a title gets the filler of what is kept', () async {
    final db = await openTestDb();
    final folders = useTestFolders();
    final title = testManga(id: 1, name: 'A Show', itemType: ItemType.anime);
    db.writeTxnSync(() {
      db.mangas.putSync(title);
      for (var n = 1; n <= 4; n++) {
        final chapter = Chapter(mangaId: 1, name: 'Episode $n')
          ..manga.value = title;
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
    });
    // Kept and fresh, so that nothing is asked of the site.
    final asked = DateTime.now().millisecondsSinceEpoch;
    void keep(String name, Object value) =>
        File(p.join(folders.path, 'cache', 'filler', '$name.json'))
          ..createSync(recursive: true)
          ..writeAsStringSync(jsonEncode({'asked': asked, 'value': value}));
    keep('shows', [
      ['a-show', 'A Show'],
    ]);
    keep('a-show', {
      'filler': [3],
      'mixed': [2],
      'count': 4,
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final filler = container.listen(fillerEpisodesProvider(1), (_, _) {});
    await waitUntil(() => filler.read().isNotEmpty, what: 'the filler');
    expect(filler.read(), {3});
  });
}
