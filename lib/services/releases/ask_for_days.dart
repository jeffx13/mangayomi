import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/awaited_release.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';
import 'package:mangayomi/utils/frame_gaps.dart';

/// Asks AniList, then Bangumi, when the episodes of [titles] come out, each
/// title as often as the store finds it due. Bangumi takes seconds for each:
/// the stores tell of every answer as it comes.
Future<void> askForDays(List<Manga> titles) async {
  await airingStore.load();
  await bangumiStore.load();
  final coming = <(Manga, int)>[];
  final again = <Manga>[];
  final gaps = FrameGaps();
  for (final manga in titles) {
    final outlook = outlookOfTitle(manga, web: true);
    if (!outlook.over || awaitedRelease(manga, web: true) != null) {
      coming.add((manga, outlook.history.days.lastOrNull ?? 0));
    } else if (!manga.getsNothingMore &&
        (bangumiStore.peek(manga)?.isNotEmpty ?? false)) {
      // "Over" by Bangumi's days alone ends with its next episode.
      again.add(manga);
    }
    await gaps.leave();
  }
  // Those that came out last are the likeliest to go on.
  coming.sort((a, b) => b.$2.compareTo(a.$2));
  final asked = [for (final (manga, _) in coming) manga];
  await airingStore.refresh(asked);
  await bangumiStore.refresh([...asked, ...again]);
}
