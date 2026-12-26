import 'package:collection/collection.dart';
import 'package:mangayomi/services/discovery/anilist_client.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';

const _fields = '''
    fragment entry on Media {
      id
      idMal
      title { romaji english native }
      synonyms
      coverImage { large }
      format
      status
      episodes
      startDate { year month day }
      relations {
        edges { relationType node { id type title { romaji native } } }
      }
    }''';

/// Every entry of the show that the anime [id] is one of, the oldest first:
/// its sequels and prequels, and theirs. [mal]: [id] is MyAnimeList's.
Future<List<DiscoveryMedia>> fetchSeasonChain(
  int id, {
  bool mal = false,
}) async {
  final known = <int, Map<String, dynamic>>{};
  void take(Object? page) {
    for (final media in (page as Map?)?['media'] as List? ?? const []) {
      known[media['id'] as int] ??= media as Map<String, dynamic>;
    }
  }

  final first = (await anilistQuery(
    '''
    query(\$id: Int) {
      Media(${mal ? 'idMal' : 'id'}: \$id, type: ANIME) { ...entry }
    }
$_fields''',
    {'id': id},
  ))?['Media'];
  if (first == null) return const [];
  known[first['id'] as int] = first;

  final chain = <int>{};
  // Each answer reaches one entry further both ways, and the search most of
  // them at once.
  for (var round = 0; round < _rounds; round++) {
    chain
      ..clear()
      ..add(first['id'] as int);
    final next = [...chain];
    while (next.isNotEmpty) {
      for (final neighbour in _neighbours(known[next.removeLast()])) {
        final id = neighbour['id'] as int;
        if (chain.add(id)) next.add(id);
      }
    }
    final missing = chain.where((id) => !known.containsKey(id)).toList();
    if (missing.isEmpty) break;
    final name = round > 0 ? null : _nameInCommon(first);
    final data = await anilistQuery(
      '''
      query(\$ids: [Int]${name == null ? '' : r', $name: String'}) {
        Page(perPage: 50) { media(id_in: \$ids) { ...entry } }
        ${name == null ? '' : r'''named: Page(perPage: 50) {
          media(type: ANIME, search: $name) { ...entry }
        }'''}
      }
$_fields''',
      {'ids': missing, 'name': ?name},
    );
    take(data?['Page']);
    take(data?['named']);
    // One that is gone from the site.
    chain.removeAll(missing.whereNot(known.containsKey));
  }
  return [
    for (final id in chain)
      if (known[id] case final media?) DiscoveryMedia.fromJson(media),
  ].sortedBy<num>((media) => media.startSortKey);
}

const _rounds = 12;

Iterable<Map> _neighbours(Map<String, dynamic>? media) => [
  for (final edge in media?['relations']?['edges'] as List? ?? const [])
    if (const {'SEQUEL', 'PREQUEL'}.contains(edge['relationType']) &&
        edge['node']?['type'] == 'ANIME')
      edge['node'] as Map,
];

/// What [media] and its neighbours begin with is the show's own name.
String? _nameInCommon(Map<String, dynamic> media) {
  String nameOf(Map media) =>
      '${media['title']?['native'] ?? media['title']?['romaji'] ?? ''}';
  final name = nameOf(media);
  var common = name;
  for (final neighbour in _neighbours(media)) {
    final other = nameOf(neighbour);
    var length = 0;
    while (length < common.length &&
        length < other.length &&
        common[length] == other[length]) {
      length++;
    }
    if (length >= 2) common = common.substring(0, length);
  }
  final trimmed = common.replaceFirst(_loose, '').trim();
  return trimmed.isNotEmpty
      ? trimmed
      : name.isEmpty
      ? null
      : name;
}

/// What a name cut short ends in.
final _loose = RegExp(r'(?:[^\p{L}\p{N}]|之|第)+$', unicode: true);
