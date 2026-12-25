import 'dart:convert';

import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/media_catalog_resolver.dart';
import 'package:mangayomi/services/discovery/media_lookup_context.dart';
import 'package:mangayomi/services/discovery/related_titles.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';
import 'package:mangayomi/services/discovery/western_watch_order.dart';
import 'package:mangayomi/services/discovery/western_watch_order_plan.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/log/logger.dart';

const _sequelData =
    "&types%5B%5D=1&types%5B%5D=3&types%5B%5D=2&types%5B%5D=4&types%5B%5D=9&score=0&date_from=false&date_to=false&include_ptw=1&exclude_h=1&exclude_planned=1&exclude_dropped=0&exclude_not_aired=0&exclude_short=1&exclude_short_value=3";

/// The link sequels are looked for by among [tracks], MyAnimeList's first since
/// they are named by its ids; none while neither account is signed in.
Track? sequelTrack(List<Track> tracks) {
  const lists = [TrackerProviders.myAnimeList, TrackerProviders.anilist];
  if (!lists.any(
    (t) => trackRepository.findPreferenceBySyncId(t.syncId) != null,
  )) {
    return null;
  }
  return [
    for (final list in lists)
      ...tracks.where((t) => t.syncId == list.syncId && (t.mediaId ?? 0) > 0),
  ].firstOrNull;
}

/// [plan] and, where its catalog knows nothing that comes after the title, what
/// the list of [track] knows to.
Future<WatchOrderPlan> withListedSequels(
  WatchOrderPlan plan,
  Track track,
) async {
  if (plan.items.any((item) => item.role == WatchOrderRole.next)) return plan;
  final List<SequelItem> sequels;
  try {
    sequels = await fetchSequelsOf(track);
  } catch (error) {
    // Also an answer of another shape: the order itself stays.
    AppLogger.log('[sequels] $error', logLevel: LogLevel.warning);
    return plan.copyWith(partial: true);
  }
  final held = {for (final item in plan.items) ...item.ids};
  final added = <WatchOrderItem>[];
  for (final sequel in sequels) {
    final ids = <CatalogId>[
      if (int.tryParse(sequel.id) case final mal?)
        (TrackerProviders.myAnimeList.syncId, mal),
      if (int.tryParse(sequel.anilistId ?? '') case final anilist?)
        (TrackerProviders.anilist.syncId, anilist),
    ];
    if (ids.any(held.contains)) continue;
    added.add(
      WatchOrderItem(
        key: 'sequel:${sequel.id}',
        kind: WatchOrderItemKind.entry,
        image: sequel.image,
        name: sequel.title,
        nameEnglish: null,
        format: sequel.type.toUpperCase(),
        episodeCount: int.tryParse(sequel.episodes),
        searchTarget: SearchTarget(
          query: sequel.title,
          itemType: ItemType.anime,
        ),
        role: WatchOrderRole.next,
        ids: ids,
      ),
    );
  }
  return plan.copyWith(items: [...plan.items, ...added]);
}

/// The sequels, among what [track]'s list holds, to the title it is a link to.
Future<List<SequelItem>> fetchSequelsOf(Track track) async {
  final mediaId = track.mediaId;
  if (mediaId == null || mediaId <= 0) return const [];
  Future<TrackPreference?> account(TrackerProviders tracker) =>
      trackRepository.findPreferenceBySyncIdAsync(tracker.syncId);
  final mal = await account(TrackerProviders.myAnimeList);
  final anilist = await account(TrackerProviders.anilist);
  final fromAnilist = track.syncId == TrackerProviders.anilist.syncId;
  // chiaki.site names what a title goes on from by its MyAnimeList id.
  final malId = fromAnilist ? await fetchMalId(mediaId) : mediaId;
  if (malId == null) return const [];
  // It looks the account up by handle, which AniList's numeric id isn't.
  final data = await fetchSequels(
    fromAnilist && anilist?.displayName != null ? null : mal?.username,
    anilist?.displayName,
  );
  return [
    for (final sequel in data)
      if (sequel.reason.any((r) => r.id == '$malId')) sequel,
  ];
}

Future<List<SequelItem>> fetchSequels(
  String? malUsername,
  String? anilistUsername,
) async {
  if (malUsername == null && anilistUsername == null) {
    return [];
  }
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final res = await http.post(
    Uri.parse("https://chiaki.site/?/tools/sequel_locator_fetch"),
    headers: {
      "content-type": "application/x-www-form-urlencoded; charset=UTF-8",
      "priority": "u=1, i",
      "Referer": "https://chiaki.site/?/tools/watch_order",
      "User-Agent": metadataApiUserAgent,
    },
    body:
        "user=${malUsername ?? anilistUsername}&list_source=${malUsername != null ? "mal" : "anilist"}$_sequelData",
  );
  if (res.statusCode != 200) {
    throw Exception('chiaki.site: HTTP ${res.statusCode}');
  }
  final data = (jsonDecode(res.body) as Map<String, dynamic>)["data"];
  if (data is! List) throw Exception('chiaki.site: unexpected answer');
  return [for (final e in data) SequelItem.fromJson(e)];
}

/// Only the title's own medium, ordered by release: AniList's relations have
/// no order of their own.
Future<WatchOrderPlan> fetchWatchOrder(
  String id, {
  DiscoveryService source = DiscoveryService.anilist,
  ItemType itemType = ItemType.anime,
}) async {
  final rootId = int.tryParse(id);
  final provenance = WatchOrderSource(
    kind: WatchOrderSourceKind.animeReleaseOrder,
    service: source.label,
  );
  if (rootId == null) {
    return WatchOrderPlan(source: provenance, items: const []);
  }

  // A relation is one hop: walk the story line, take side works without
  // walking on from them, and cap it.
  const chain = {"PREQUEL", "SEQUEL", "PARENT"};
  const extra = {
    "SIDE_STORY",
    "SPIN_OFF",
    "ALTERNATIVE",
    "SUMMARY",
    "COMPILATION",
  };
  final collected = <int, DiscoveryMedia>{};
  var partial = false;
  final queue = <int>[rootId];
  final visited = <int>{};
  var queries = 0;
  while (queue.isNotEmpty && queries < 20) {
    final current = queue.removeAt(0);
    if (!visited.add(current)) continue;
    queries++;
    final DiscoveryMedia? self;
    final List<DiscoveryRelation> relations;
    try {
      (self, relations) = await fetchMediaWithRelations(
        current,
        source: source,
        itemType: itemType,
      );
    } on Exception {
      // A late failure keeps what was already found.
      if (collected.isEmpty) rethrow;
      partial = true;
      break;
    }
    if (self != null && relatedItemType(self) == itemType) {
      collected[self.id] = self;
    }
    for (final r in relations) {
      if (relatedItemType(r.media) != itemType) continue;
      if (chain.contains(r.relationType)) {
        collected[r.media.id] = r.media;
        if (!visited.contains(r.media.id)) queue.add(r.media.id);
      } else if (extra.contains(r.relationType)) {
        collected[r.media.id] = r.media;
      }
    }
  }

  // Order by release date; undated entries sink last.
  final unique = collected.values.toList()
    ..sort((a, b) => a.startSortKey.compareTo(b.startSortKey));

  // The queried title is the anchor: entries before it are "previous", it is
  // "current", entries after are "next".
  final currentIndex = unique.indexWhere((m) => m.id == rootId);
  final items = <WatchOrderItem>[];
  for (var i = 0; i < unique.length; i++) {
    final m = unique[i];
    final role = currentIndex < 0
        ? WatchOrderRole.next
        : i < currentIndex
        ? WatchOrderRole.previous
        : i == currentIndex
        ? WatchOrderRole.current
        : WatchOrderRole.next;
    items.add(
      WatchOrderItem(
        key: '${m.source.name}:${m.id}',
        kind: WatchOrderItemKind.entry,
        image: m.coverImage ?? "",
        name: m.romaji ?? m.title,
        nameEnglish: m.english,
        nameNative: m.native,
        format: m.format,
        year: m.startYear,
        month: m.startMonth,
        episodeCount: itemType == ItemType.anime ? m.episodes : m.chapters,
        searchTarget: SearchTarget(
          query: m.english ?? m.romaji ?? m.native ?? m.title,
          itemType: itemType,
        ),
        role: role,
        ids: m.catalogIds,
      ),
    );
  }
  return WatchOrderPlan(
    source: provenance,
    items: List.unmodifiable(items),
    partial: partial,
  );
}

/// Resolve a name to its AniList id and build its order directly, with no
/// manual pick step. The resolved title becomes the "current" anchor.
Future<WatchOrderPlan> fetchWatchOrderByName(
  String name, {
  ItemType itemType = ItemType.anime,
}) async {
  // searchMediaRef falls back to Kitsu when AniList will not answer, and says
  // which of them resolved the name so the walk below asks the same service.
  final ref = await searchMediaRef(itemType, name);
  if (ref == null) {
    return const WatchOrderPlan(
      source: WatchOrderSource(
        kind: WatchOrderSourceKind.animeReleaseOrder,
        service: 'AniList',
      ),
      items: [],
    );
  }
  final (source, mediaId) = ref;
  return fetchWatchOrder(
    mediaId.toString(),
    source: source,
    itemType: itemType,
  );
}

/// Shows without a credible public list fall back to their seasons; films get
/// null, as similar titles are no viewing order.
Future<WatchOrderPlan?> fetchWesternWatchOrder(
  MediaLookupContext media, {
  String? selectedSourceKey,
  WesternWatchOrderPlanner? planner,
  TraktRootMedia? resolvedRoot,
}) async {
  final western = await (planner ?? WesternWatchOrderPlanner()).build(
    media,
    selectedCandidateKey: selectedSourceKey,
    resolvedRoot: resolvedRoot,
  );
  if (western == null) return null;

  final source = switch (western.source.kind) {
    WesternWatchOrderSourceKind.showSeasons => WatchOrderSource(
      kind: WatchOrderSourceKind.traktSeasons,
      service: 'Trakt',
      name: western.source.name,
    ),
    WesternWatchOrderSourceKind.publicList => WatchOrderSource(
      kind: western.source.isOfficial
          ? WatchOrderSourceKind.traktOfficialList
          : WatchOrderSourceKind.traktCommunityList,
      service: 'Trakt',
      name: western.source.name,
      author: western.source.author,
      url: western.source.url,
    ),
  };

  return WatchOrderPlan(
    source: source,
    items: List.unmodifiable(
      western.items.map(
        (item) => WatchOrderItem(
          key: item.key,
          kind: switch (item.kind) {
            WesternWatchOrderItemKind.movie => WatchOrderItemKind.movie,
            WesternWatchOrderItemKind.show => WatchOrderItemKind.show,
            WesternWatchOrderItemKind.season => WatchOrderItemKind.season,
            WesternWatchOrderItemKind.episode => WatchOrderItemKind.episode,
          },
          image: item.image ?? '',
          name: item.title,
          nameEnglish: null,
          depth: item.depth.clamp(0, 2),
          role: switch (item.role) {
            WesternWatchOrderItemRole.previous => WatchOrderRole.previous,
            WesternWatchOrderItemRole.current => WatchOrderRole.current,
            WesternWatchOrderItemRole.next => WatchOrderRole.next,
            WesternWatchOrderItemRole.neutral => WatchOrderRole.neutral,
          },
          searchTarget: item.searchTarget,
          ids: [
            // A season or an episode is no title of its own.
            if (item.depth == 0)
              if (item.ids.trakt case final trakt?)
                (TrackerProviders.trakt.syncId, trakt),
          ],
          rank: item.sourceRank,
          year: item.year,
          seasonNumber: item.seasonNumber,
          episodeNumber: item.episodeNumber,
          episodeCount: item.episodeCount,
        ),
      ),
    ),
    options: List.unmodifiable(
      western.options.map(
        (option) => WatchOrderOption(
          key: option.key,
          name: option.name,
          author: option.author,
          url: option.url,
          isOfficial: option.isOfficial,
        ),
      ),
    ),
    selectedOptionKey: western.selectedCandidateKey,
  );
}

/// Choose AniList or Trakt once, then build the matching watch-order plan.
Future<WatchOrderPlan?> fetchWatchOrderForMedia(
  MediaLookupContext media, {
  String? selectedSourceKey,
  WesternWatchOrderPlanner? planner,
  MediaCatalogResolver? catalogResolver,
}) async {
  final resolved = await (catalogResolver ?? MediaCatalogResolver()).resolve(
    media,
  );
  if (resolved.catalog == DiscoveryCatalog.anilist) {
    final id = resolved.anilistId;
    return id == null
        ? fetchWatchOrderByName(media.title, itemType: media.itemType)
        : fetchWatchOrder(id.toString(), itemType: media.itemType);
  }
  return fetchWesternWatchOrder(
    media,
    selectedSourceKey: selectedSourceKey,
    planner: planner,
    resolvedRoot: resolved.traktRoot,
  );
}

class SequelItem {
  final String id;
  final String? anilistId;
  final String image;
  final String episodes;
  final String title;
  final String group;
  final String groupId;
  final String period;
  final String score;
  final String scoreUsers;
  final String type;
  final List<SequelReason> reason;

  SequelItem({
    required this.id,
    required this.anilistId,
    required this.image,
    required this.episodes,
    required this.title,
    required this.group,
    required this.groupId,
    required this.period,
    required this.score,
    required this.scoreUsers,
    required this.type,
    required this.reason,
  });

  factory SequelItem.fromJson(Map<String, dynamic> json) {
    return SequelItem(
      id: json["id"],
      anilistId: json["anilist_id"],
      image: "https://chiaki.site/${json["image_url"]}",
      episodes: json["episodes"],
      title: json["title"],
      group: json["group"],
      groupId: json["group_id"],
      period: json["period"],
      score: json["score"],
      scoreUsers: json["score_users"],
      type: json["type"],
      reason:
          (json["reason"] as List?)
              ?.map((e) => SequelReason.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class SequelReason {
  final String id;
  final String image;
  final String title;

  SequelReason({required this.id, required this.image, required this.title});

  factory SequelReason.fromJson(Map<String, dynamic> json) {
    return SequelReason(
      id: json["id"],
      image: "https://chiaki.site/${json["image_url"]}",
      title: json["title"],
    );
  }
}

enum WatchOrderSourceKind {
  animeReleaseOrder,
  traktOfficialList,
  traktCommunityList,
  traktSeasons,
}

class WatchOrderSource {
  const WatchOrderSource({
    required this.kind,
    required this.service,
    this.name,
    this.author,
    this.url,
  });

  final WatchOrderSourceKind kind;
  final String service;
  final String? name;
  final String? author;
  final String? url;
}

class WatchOrderOption {
  const WatchOrderOption({
    required this.key,
    required this.name,
    required this.isOfficial,
    this.author,
    this.url,
  });

  final String key;
  final String name;
  final bool isOfficial;
  final String? author;
  final String? url;
}

class WatchOrderPlan {
  const WatchOrderPlan({
    required this.source,
    required this.items,
    this.options = const [],
    this.selectedOptionKey,
    this.partial = false,
  });

  /// Whether a request failed on the way, so titles may be missing.
  final bool partial;

  final WatchOrderSource source;
  final List<WatchOrderItem> items;
  final List<WatchOrderOption> options;
  final String? selectedOptionKey;

  WatchOrderPlan copyWith({List<WatchOrderItem>? items, bool? partial}) =>
      WatchOrderPlan(
        source: source,
        items: items ?? this.items,
        options: options,
        selectedOptionKey: selectedOptionKey,
        partial: partial ?? this.partial,
      );
}

enum WatchOrderItemKind { entry, movie, show, season, episode }

/// Where an entry sits relative to the title that opened watch order.
enum WatchOrderRole { previous, current, next, neutral }

class WatchOrderItem {
  const WatchOrderItem({
    required this.key,
    required this.kind,
    required this.image,
    required this.name,
    required this.nameEnglish,
    required this.searchTarget,
    this.depth = 0,
    this.role = WatchOrderRole.neutral,
    this.format,
    this.rank,
    this.year,
    this.seasonNumber,
    this.episodeNumber,
    this.episodeCount,
    this.nameNative,
    this.month,
    this.ids = const [],
  });

  final String key;
  final WatchOrderItemKind kind;
  final String image;
  final String name;
  final String? nameEnglish;
  final SearchTarget? searchTarget;
  final int depth;
  final WatchOrderRole role;
  final String? format;
  final int? rank;
  final int? year;
  final int? seasonNumber;
  final int? episodeNumber;

  /// Episodes, or a book's chapters.
  final int? episodeCount;
  final String? nameNative;
  final int? month;

  /// The ids the trackers know it by.
  final List<CatalogId> ids;
}
