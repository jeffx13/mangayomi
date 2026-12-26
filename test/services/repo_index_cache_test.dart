import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';

void main() {
  test('each repository index is fetched once however many ask', () async {
    final fetched = <String>[];
    final cache = RepoIndexCache(({required repo, required itemType}) async {
      fetched.add('${itemType.name} ${repo.jsonUrl}');
      return [Source(id: 1)];
    });
    final a = Repo(jsonUrl: 'https://a.test/index.json');
    final b = Repo(jsonUrl: 'https://b.test/index.json');

    for (var i = 0; i < 3; i++) {
      await cache(repo: a, itemType: ItemType.manga);
    }
    await cache(repo: b, itemType: ItemType.manga);
    await cache(repo: a, itemType: ItemType.anime);

    expect(fetched, [
      'manga https://a.test/index.json',
      'manga https://b.test/index.json',
      'anime https://a.test/index.json',
    ]);
  });
}
