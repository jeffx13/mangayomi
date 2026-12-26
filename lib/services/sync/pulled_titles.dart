import 'dart:math';

import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

/// The categories and titles of one page of a sync response, applied inside
/// its transaction: categories first, which the titles' links reference.
class PulledTitles {
  PulledTitles({required this.takeIds});

  /// Take the id the host knows a row by even where ours stays.
  final bool takeIds;

  // Maps an id a category has at the host to the one it has here: a title that
  // references either keeps the category.
  final _aliases = <int, int>{};

  void applyCategory(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final name = wire['name'] as String;
    final forItemType = itemTypeFromWire(wire['forItemType'] as String);
    // A category of that name made here before the first sync is the same one.
    final existing =
        categoryRepository.getByClientId(clientId) ??
        categoryRepository
            .getByItemType(forItemType)
            .where((c) => c.name == name)
            .firstOrNull;
    // A host may hold it twice, once from each device. All settle on the
    // lower id: taking each other's, two devices would swap them for good.
    final previous = existing?.clientId;
    final id = previous == null || takeIds ? clientId : min(previous, clientId);
    if (previous != null && previous != clientId) {
      _aliases[id == previous ? clientId : previous] = id;
    }
    final newer = existing == null || (existing.updatedAt ?? 0) < incoming;
    if (!newer && id == previous) return;
    final category =
        existing ?? Category(name: '', forItemType: ItemType.manga);
    if (newer) {
      category
        ..name = name
        ..forItemType = forItemType
        ..pos = wire['pos'] as int?
        ..hide = wire['hide'] as bool?
        ..shouldUpdate = wire['shouldUpdate'] as bool?;
    }
    categoryRepository.putSync(
      category
        ..clientId = id
        // What the host lacks under this id goes up again.
        ..updatedAt = newer && id == clientId
            ? incoming
            : DateTime.now().millisecondsSinceEpoch,
    );
  }

  void applyTitle(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    var existing = mangaRepository.getByClientId(clientId);
    final link = wire['link'] as String? ?? '';
    final itemType = itemTypeFromWire(wire['itemType'] as String);
    final isLocal = wire['isLocalArchive'] == true && wire['source'] == 'local';
    if (isLocal) {
      // A local title is matched by its path inside the folder, whatever the
      // folder is called here, unless this device has two of that path.
      if (existing == null) {
        final rows = mangaRepository.getLocalByItemType(itemType);
        final match = wire['localKey'] == ''
            ? link
            : matchLocalTitle(link, [for (final m in rows) m.link ?? '']);
        existing = rows.where((m) => m.link == match).firstOrNull;
      }
      // Nothing of a title outside the library is worth a row of its own.
      if (existing == null && wire['favorite'] != true) return;
    } else if (existing == null && link.isNotEmpty) {
      // Maybe added here before any sync: adopt that row. Sources share link
      // paths, so the source counts too.
      existing = mangaRepository.findBySourceLinkAndItemType(
        wire['source'] as String?,
        wire['lang'] as String?,
        link,
        itemType,
      );
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final older = existing != null && (existing.updatedAt ?? 0) >= incoming;
    // Both devices added the title before they met: it is in the categories of
    // both.
    final met = existing != null && existing.clientId != clientId;
    final theirs = {
      for (final id in (wire['categoryClientIds'] as List? ?? []).cast<int>())
        ?_categoryByClientId(id)?.id,
    };
    final categories = {...theirs, if (met) ...?existing.categories};
    if (existing != null) {
      final ours = existing.favorite == true;
      // The one in a library wins: opening it on the other does not take it
      // out.
      final rescued = met && ours != (wire['favorite'] == true);
      if (rescued ? ours : older) {
        final ids = joinTrackerIds(
          existing.trackerIds,
          wire['trackerIds'] as String?,
        );
        final learned = ids != existing.trackerIds;
        if (!met && !learned) return;
        if (learned ||
            rescued ||
            categories.length > (existing.categories?.length ?? 0)) {
          existing.updatedAt = now;
        }
        existing.trackerIds = ids;
        if (met) {
          if (takeIds) existing.clientId = clientId;
          existing.categories = [...categories];
        }
        mangaRepository.putSync(existing);
        return;
      }
    }

    final manga =
        existing ??
        Manga(
          source: null,
          author: null,
          artist: null,
          genre: null,
          imageUrl: null,
          lang: null,
          link: null,
          name: null,
          status: Status.unknown,
          description: null,
          sourceId: null,
        );
    // A row without a language keeps the one known here.
    final sent = wire['lang'] as String?;
    final lang = (sent ?? '').isEmpty ? manga.lang ?? sent : sent;
    // No sourceId on the wire (ids differ per device): bound by name and lang.
    // The next release date was the old source's.
    if (manga.source != wire['source'] || manga.lang != lang) {
      manga
        ..sourceId = null
        ..nextUpdate = null;
    }
    // A missing field takes the model's default, since screens read some of
    // them without checks (another app may send only the fields it knows).
    manga
      ..clientId = clientId
      ..source = wire['source'] as String?
      // A local title keeps the path it has on this device.
      ..link = isLocal && existing != null && isLocalTitle(existing)
          ? existing.link
          : wire['link'] as String?
      ..itemType = itemType
      ..name = wire['name'] as String?
      ..imageUrl = wire['imageUrl'] as String?
      ..description = wire['description'] as String?
      ..author = wire['author'] as String?
      ..artist = wire['artist'] as String?
      ..status = statusFromWire(wire['status'] as String?)
      ..genre = (wire['genre'] as List?)?.cast<String>() ?? []
      ..lang = lang
      ..lastUpdate = wire['lastUpdate'] as int?
      ..favorite = wire['favorite'] as bool? ?? false
      ..dateAdded = wire['dateAdded'] as int?
      ..lastRead = max(manga.lastRead ?? 0, wire['lastRead'] as int? ?? 0)
      ..isLocalArchive = wire['isLocalArchive'] as bool? ?? false
      ..customCoverFromTracker = wire['customCoverFromTracker'] as String?
      // More than theirs: newer than both, so it's uploaded again.
      ..updatedAt = older || categories.length > theirs.length ? now : incoming;
    if (wire['categoryClientIds'] != null) manga.categories = [...categories];
    // Not in the row of an older app, host or server.
    if (wire.containsKey('releasePlan')) {
      manga.releasePlan = wire['releasePlan'] as String?;
    }
    // Never cleared: a row without them has not learned them.
    manga.seasons = wire['seasons'] as String? ?? manga.seasons;
    if (wire.containsKey('trackerIds')) {
      final ids = wire['trackerIds'] as String?;
      manga.trackerIds = joinTrackerIds(ids, manga.trackerIds);
      // More than theirs here, too.
      if (manga.trackerIds != ids) manga.updatedAt = now;
    }
    mangaRepository.putSync(manga);
  }

  Category? _categoryByClientId(int clientId) {
    var id = clientId;
    for (var hops = 0; hops <= _aliases.length; hops++) {
      final category = categoryRepository.getByClientId(id);
      if (category != null) return category;
      final next = _aliases[id];
      if (next == null) return null;
      id = next;
    }
    return null;
  }
}
