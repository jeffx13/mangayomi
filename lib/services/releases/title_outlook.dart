import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';

/// Asks nothing. Without [web] neither Bangumi nor AniList has a say, without
/// [byHand] no days.
ReleaseOutlook outlookOfTitle(
  Manga manga, {
  required bool web,
  bool byHand = true,
  DateTime? from,
}) {
  final now = DateTime.now();
  return outlookOf(
    manga,
    history: _historyOf(manga, now),
    from: from ?? now,
    plan: byHand ? manga.ownReleases : null,
    bangumi: web ? bangumiStore.peek(manga) : null,
    undated: web && bangumiStore.undated(manga),
    airing: web ? airingStore.peekCounted(manga) : null,
  );
}

/// Kept by what it was read from: reading chapter names is most of the work.
final _histories = <int, (Object, ReleaseHistory)>{};

/// More tell no more of a rhythm.
const _chapters = 150;

ReleaseHistory _historyOf(Manga manga, DateTime now) {
  final id = manga.id;
  if (id == null) return const ReleaseHistory();
  final (count, last) = chapterRepository.sizeOf(id);
  final from = (count, last, manga.lastUpdate, manga.name, dayNumber(now));
  if (_histories[id] case (final was, final history) when was == from) {
    return history;
  }
  final history = releaseHistoryOf(
    manga.name ?? '',
    chapterRepository.datedLast(id, _chapters),
    now: now,
    last: chapterRepository.lastCountedOf(id),
  );
  _histories[id] = (from, history);
  return history;
}
