import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

/// Which of the library's titles a catalog's entry is. Read once per kind, so
/// one is made anew for each look at what may have changed.
class LibraryTitles {
  final _byName = <ItemType, Map<ShowKey, int>>{};

  /// The id of the title linked to one of [ids] on its tracker, else of the one
  /// whose name is one of [names] as shows are compared; null when not held.
  int? find(
    ItemType itemType, {
    Iterable<CatalogId> ids = const [],
    Iterable<String?> names = const [],
  }) {
    final byName = _byName.putIfAbsent(itemType, () => _read(itemType));
    for (final (syncId, mediaId) in ids) {
      for (final track in trackRepository.getByMedia(syncId, mediaId)) {
        final manga = track.mangaId == null
            ? null
            : mangaRepository.findById(track.mangaId!);
        if (manga != null &&
            manga.itemType == itemType &&
            (manga.favorite ?? false)) {
          return manga.id;
        }
      }
    }
    for (final name in names) {
      if (name == null) continue;
      final key = showKey(name);
      if (key.name.isNotEmpty) {
        if (byName[key] case final id?) return id;
      }
    }
    return null;
  }

  Map<ShowKey, int> _read(ItemType itemType) => {
    for (final (id, name) in mangaRepository.favoriteNames(itemType))
      showKey(name ?? ''): id,
  };
}
