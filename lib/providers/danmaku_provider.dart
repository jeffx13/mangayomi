import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/get_video_list.dart';

/// Builds an episode's search of the other sites; tests give one without sites.
final danmakuSearchFactoryProvider = Provider<DanmakuSearch Function(Chapter)>(
  (ref) =>
      (episode) => DanmakuSearch(query: () => episodeQueryOf(episode)),
);

/// The search of the other sites for [episode]: listen to it for its rows,
/// call `start()` to search by hand.
final danmakuSearchProvider = Provider.autoDispose
    .family<DanmakuSearch, Chapter>((ref, episode) {
      final search = ref.watch(danmakuSearchFactoryProvider)(episode);
      ref.onDispose(search.dispose);
      return search;
    });

/// How many of the episode's comments came from other sites.
final danmakuElsewhereProvider = Provider.autoDispose.family<int, Chapter>((
  ref,
  episode,
) {
  final search = ref.watch(danmakuSearchProvider(episode));
  search.addListener(ref.invalidateSelf);
  ref.onDispose(() => search.removeListener(ref.invalidateSelf));
  return search.comments.length;
});

/// The comments the episode shows: the source's or the download's own first,
/// and what the search of other sites has found.
final episodeDanmakuProvider = Provider.autoDispose
    .family<AsyncValue<List<Danmaku>>, Chapter>((ref, episode) {
      final own = ref.watch(getDanmakuProvider(episode: episode));
      final search = ref.watch(danmakuSearchProvider(episode));
      search.addListener(ref.invalidateSelf);
      ref.onDispose(() => search.removeListener(ref.invalidateSelf));
      final found = search.comments;
      final ownShown = search.ownOn ? own.value : const <Danmaku>[];
      if (found.isEmpty) {
        return ownShown == null || search.ownOn
            ? own
            : const AsyncData(<Danmaku>[]);
      }
      return AsyncData([...?ownShown, ...found]);
    });
