import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/repositories/track_repository.dart';

/// The page of the entry [mediaId] on the tracker [syncId].
String entryUrl(int syncId, int mediaId, ItemType itemType) {
  final kind = itemType == ItemType.anime ? 'anime' : 'manga';
  return switch (TrackerProviders.values.firstWhere(
    (t) => t.syncId == syncId,
  )) {
    TrackerProviders.myAnimeList => 'https://myanimelist.net/$kind/$mediaId',
    TrackerProviders.anilist => 'https://anilist.co/$kind/$mediaId',
    TrackerProviders.kitsu => 'https://kitsu.app/$kind/$mediaId',
    TrackerProviders.simkl => 'https://simkl.com/$kind/$mediaId',
    _ => '',
  };
}

/// Trakt and Simkl know shows and films only: a chapter sent to them would be
/// filed as a film.
bool tracksKind(int syncId, ItemType itemType) =>
    itemType == ItemType.anime ||
    (syncId != TrackerProviders.trakt.syncId &&
        syncId != TrackerProviders.simkl.syncId);

/// Writes rows only; whether a list holds one is asked later.
Future<void> linkBySourceIds(Iterable<Manga> mangas) async {
  final named = [
    for (final manga in mangas)
      if ((manga.favorite ?? false) && manga.idsOnTrackers.isNotEmpty) manga,
  ];
  if (named.isEmpty) return;
  await trackRepository.writeTransaction(() {
    final signedIn = {
      for (final account in trackRepository.getAllPreferences()) account.syncId,
    };
    for (final manga in named) {
      final off = trackersTakenOff(manga.trackerIds);
      for (final MapEntry(key: syncId, value: mediaId)
          in manga.idsOnTrackers.entries) {
        if (!signedIn.contains(syncId) ||
            off.contains(syncId) ||
            !tracksKind(syncId, manga.itemType) ||
            trackRepository
                .getBySyncIdAndMangaId(syncId, manga.id)
                .isNotEmpty) {
          continue;
        }
        trackRepository.putSync(
          Track(
            mangaId: manga.id,
            syncId: syncId,
            mediaId: mediaId,
            title: manga.name,
            trackingUrl: entryUrl(syncId, mediaId, manga.itemType),
            lastChapterRead: 0,
            totalChapter: 0,
            score: 0,
            startedReadingDate: 0,
            finishedReadingDate: 0,
            status: manga.itemType == ItemType.anime
                ? TrackStatus.planToWatch
                : TrackStatus.planToRead,
            itemType: manga.itemType,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
            unlisted: true,
          ),
        );
      }
    }
  });
}
