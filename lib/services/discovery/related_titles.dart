import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/kitsu_discovery.dart';
import 'package:mangayomi/services/discovery/search_target.dart';

/// A title related to the one at hand, across media.
class RelatedTitle {
  const RelatedTitle({
    required this.title,
    required this.relation,
    required this.itemType,
    this.coverImage,
    this.format,
    this.names = const TitleNames(),
    this.ids = const [],
  });

  final String title;

  /// ADAPTATION, SEQUEL, PREQUEL, SIDE_STORY, SPIN_OFF, ALTERNATIVE and the
  /// rest, upper-cased. Kitsu and AniList disagree on case and agree on names.
  final String relation;

  /// Which library this belongs in, and so which sources to search when it is
  /// opened.
  final ItemType itemType;

  final String? coverImage;

  /// TV, MOVIE, MANGA, NOVEL and so on. Shown beside the title because
  /// "adaptation" alone does not say whether it is a series or a film.
  final String? format;

  final TitleNames names;

  /// The ids the trackers know it by.
  final List<CatalogId> ids;

  /// True when this is in a different medium from the title it hangs off.
  bool crossesMedium(ItemType from) => _isVideo(itemType) != _isVideo(from);
}

bool _isVideo(ItemType type) => type == ItemType.anime;

/// Kitsu has no novel type: a novel is a manga of that subtype.
ItemType relatedItemType(DiscoveryMedia media) {
  if ((media.type ?? '').toUpperCase() == 'ANIME') return ItemType.anime;
  final format = (media.format ?? '').toUpperCase();
  if (format == 'NOVEL' || format == 'LIGHT_NOVEL') return ItemType.novel;
  return ItemType.manga;
}

/// Other media first, then story order; entries without a title are dropped.
List<RelatedTitle> orderRelations(
  List<DiscoveryRelation> relations,
  ItemType from,
) {
  final out = <RelatedTitle>[];
  final seen = <String>{};

  for (final relation in relations) {
    final media = relation.media;
    final title = media.english ?? media.romaji ?? media.native;
    if (title == null || title.isEmpty) continue;

    final itemType = relatedItemType(media);
    // The same work is listed under more than one relation by both services,
    // and a title repeated in one medium is a duplicate, not two entries.
    if (!seen.add('${itemType.name}:${title.toLowerCase()}')) continue;

    out.add(
      RelatedTitle(
        title: title,
        relation: relation.relationType.toUpperCase(),
        itemType: itemType,
        coverImage: media.coverImage,
        format: media.format,
        names: TitleNames(english: media.english, native: media.native),
        ids: media.catalogIds,
      ),
    );
  }

  out.sort((a, b) => _rank(a, from).compareTo(_rank(b, from)));
  return out;
}

/// Lower sorts first.
int _rank(RelatedTitle title, ItemType from) {
  if (title.relation == 'ADAPTATION') return title.crossesMedium(from) ? 0 : 1;
  return switch (title.relation) {
    'SEQUEL' => 2,
    'PREQUEL' => 3,
    'PARENT' => 4,
    'SIDE_STORY' => 5,
    'SPIN_OFF' => 6,
    'ALTERNATIVE' || 'ALTERNATIVE_SETTING' || 'ALTERNATIVE_VERSION' => 7,
    _ => 8,
  };
}

/// Asks Kitsu, which needs no key.
Future<List<RelatedTitle>> fetchRelatedTitles(
  String name,
  ItemType itemType,
) async {
  // Kitsu knows anime and manga. A novel is looked up among manga, which is
  // where Kitsu keeps it.
  final lookupType = itemType == ItemType.anime
      ? ItemType.anime
      : ItemType.manga;

  final mediaId = await kitsuSearchMediaId(lookupType, name);
  if (mediaId == null) return const [];

  final (_, relations) = await kitsuMediaWithRelations(lookupType, mediaId);
  return orderRelations(relations, itemType);
}
