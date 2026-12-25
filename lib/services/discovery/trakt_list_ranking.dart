import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/discovery/trakt_json.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';

/// The list in [row] as a candidate for a viewing order of [root], found by
/// [phrase]; null where nothing says it is one.
TraktListCandidate? traktListCandidate(
  Map<String, dynamic> row,
  TraktRootMedia root,
  String phrase,
) {
  final json = traktObject(row['list']) ?? row;
  final name = traktString(json['name']);
  final ids = traktObject(json['ids']);
  final id = traktString(ids?['trakt']) ?? traktString(ids?['slug']);
  if (name == null || id == null) return null;

  final user = traktObject(json['user']);
  final userIds = traktObject(user?['ids']);
  final owner = traktString(userIds?['slug']) ?? traktString(user?['username']);
  final official = json['official'] == true || json['type'] == 'official';
  if (!official && owner == null) return null;

  final likes = traktInt(json['likes']) ?? 0;
  final itemCount = traktInt(json['item_count']) ?? 0;
  final author = traktString(user?['name']) ?? traktString(user?['username']);
  final searchText = normalizeTitle(
    '$name ${traktString(json['description']) ?? ''}',
  );
  final normalizedTitle = normalizeTitle(root.title);
  final normalizedPhrase = normalizeTitle(phrase);
  final isVip = user?['vip'] == true || user?['vip_ep'] == true;
  final hasRootReference = searchText.contains(normalizedTitle);
  final hasTitleMatch = titleSimilarity(root.title, name) >= 0.5;
  final hasStrongOrderIntent = const [
    'watch order',
    'viewing order',
    'release order',
    'chronolog',
    'timeline',
  ].any(searchText.contains);
  final hasFranchiseScope =
      hasRootReference ||
      hasTitleMatch ||
      const ['franchise', 'universe', 'saga'].any(searchText.contains);
  final hasCredibleCollectionIntent =
      searchText.contains('collection') &&
      (hasRootReference || hasTitleMatch) &&
      (official || isVip || likes >= 10);
  final hasCredibleOrderIntent = hasStrongOrderIntent && hasFranchiseScope;

  // Holding the title is not enough: a list must say it is an order, and name
  // the title or a credible owner.
  if (!hasCredibleOrderIntent && !hasCredibleCollectionIntent) return null;

  var score = traktDouble(row['score']) ?? 0;
  if (official) score += 100;
  if (isVip) score += 20;
  if (hasRootReference) score += 35;
  if (searchText.contains(normalizedPhrase)) score += 25;
  if (searchText.contains('watch order')) score += 20;
  if (searchText.contains('chronolog')) score += 18;
  if (searchText.contains('franchise')) score += 12;
  if (itemCount >= 2 && itemCount <= 250) score += 10;
  if (itemCount > 500) score -= 25;
  score += likes.clamp(0, 1000) / 100;

  return TraktListCandidate(
    listId: id,
    name: name,
    ownerSlug: owner,
    author: author ?? (official ? 'Trakt' : null),
    description: traktString(json['description']),
    sourceUrl:
        traktString(json['share_link']) ??
        (official
            ? 'https://trakt.tv/lists/$id'
            : 'https://trakt.tv/users/$owner/lists/${traktString(ids?['slug']) ?? id}'),
    isOfficial: official,
    likes: likes,
    itemCount: itemCount,
    score: score,
  );
}
