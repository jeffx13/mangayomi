import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/mangaupdates_discovery.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/source_queries.dart';

void main() {
  setUp(ServiceAvailability.forget);

  const spice = {
    'series_id': 17690897220,
    'title': 'Ookami to Koushinryou (Novel)',
    'description': '**From** [Yen Press](https://x.test):<br>A wolf.',
    'image': {
      'url': {'original': 'https://cdn.test/i.jpg'},
    },
    'year': '2006',
    'bayesian_rating': 8.7,
    'genres': [
      {'genre': 'Fantasy'},
    ],
    'associated': [
      {'title': 'Spice & Wolf (Novel)'},
      {'title': 'Spice and Wolf (Novel)'},
      {'title': 'Ōkami to Kōshinryō (Novel)'},
      {'title': 'Волчица и пряности (Ранобэ)'},
      {'title': '狼と香辛料 (ライトノベル)'},
      {'title': '狼と香辛料 （小説）'},
      {'title': '狼与香辛料 （小说）'},
      {'title': '늑대와 향신료 (소설)'},
    ],
  };

  test(
    'a novel is read without its marker, with its names told apart',
    () async {
      final client = MockClient(
        (_) async => http.Response.bytes(utf8.encode(jsonEncode(spice)), 200),
      );
      final novel = await http.runWithClient(
        () => fetchNovel(17690897220),
        () => client,
      );
      expect(novel.searchTitle, 'Ookami to Koushinryou');
      expect((novel.english, novel.native), ('Spice and Wolf', '狼と香辛料'));
      expect(novel.description, 'From Yen Press: A wolf.');
      expect((novel.startYear, novel.averageScore), (2006, 87));
      expect(novel.genres, ['Fantasy']);
      expect(novel.catalogIds, isEmpty);
    },
  );

  test('an English title and a romaji one are not taken for each other', () {
    expect(englishName('Overlord', ['Over Lord']), isNull);
    expect(englishName('The Beginning After the End', ['TBATE']), isNull);
    expect(
      englishName('Mushoku Tensei: Isekai Ittara Honki Dasu', [
        'Mushoku Tensei',
        'Mushoku Tensei: Jobless Reincarnation',
      ]),
      'Mushoku Tensei: Jobless Reincarnation',
    );
    expect(
      englishName('Kusuriya no Hitorigoto', ['Les Carnets de l\'apothicaire']),
      isNull,
    );
  });

  test('a list leaves adult titles out unless they are shown', () async {
    final asked = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      asked.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response(
        jsonEncode({
          'results': [
            {
              'record': {'series_id': 1, 'title': 'Overlord (Novel)'},
            },
          ],
        }),
        200,
      );
    });
    final shelf = await http.runWithClient(() async {
      await fetchNovelShelf(NovelShelf.mostRead, adult: true);
      return fetchNovelShelf(NovelShelf.bestRated);
    }, () => client);
    expect(shelf.single.searchTitle, 'Overlord');
    expect(asked.map((a) => a['orderby']), ['list_reading', 'rating']);
    expect(asked.first.containsKey('exclude_genre'), isFalse);
    expect(asked.last['exclude_genre'], ['Adult', 'Hentai', 'Smut']);
  });

  test('a search waits for the names still being asked for', () async {
    final queries = SourceQueries(
      'Ookami to Koushinryou',
      TitleNames(
        later: Future.value(
          const TitleNames(english: 'Spice and Wolf', native: '狼と香辛料'),
        ),
      ),
      itemType: ItemType.novel,
    );
    expect(await queries.forLanguage('en'), 'Spice and Wolf');
    expect(await queries.forLanguage('ja'), '狼と香辛料');
    expect(await queries.forLanguage('fr'), 'Ookami to Koushinryou');
  });
}
