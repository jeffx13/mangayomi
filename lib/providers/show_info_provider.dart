import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/filler/filler_store.dart';
import 'package:mangayomi/services/discovery/bangumi_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';
import 'package:mangayomi/services/show_info.dart';

/// What is kept of a title's show from the web; null while the setting is off.
class ShowInfoNotifier extends Notifier<ShowInfo?> {
  ShowInfoNotifier(this.mangaId);

  final int mangaId;

  @override
  ShowInfo? build() {
    if (!ref.watch(webEpisodeInfoStateProvider)) return null;
    final manga = mangaRepository.findById(mangaId);
    if (manga == null || !hasWebShow(manga)) return null;
    unawaited(_take(showInfoStore.load(manga)));
    return showInfoStore.peek(manga);
  }

  /// Asks the web where what is kept is too old.
  Future<void> refresh() async {
    final manga = mangaRepository.findById(mangaId);
    if (manga == null ||
        !hasWebShow(manga) ||
        !ref.read(webEpisodeInfoStateProvider)) {
      return;
    }
    // Kept for a show the viewer has since replaced.
    if (state != null && showInfoStore.peek(manga) == null) state = null;
    unawaited(bangumiStore.refresh([manga], first: true));
    await _take(showInfoStore.refresh(manga));
  }

  Future<void> _take(Future<ShowInfo?> answer) async {
    final info = await answer;
    if (ref.mounted && info != null) state = info;
  }
}

final showInfoProvider = NotifierProvider.autoDispose
    .family<ShowInfoNotifier, ShowInfo?, int>(ShowInfoNotifier.new);

/// Counts the changes of the airing times and Bangumi's days kept.
class _Releases extends Notifier<int> {
  @override
  int build() {
    void changed() => state++;
    final kept = Listenable.merge([airingStore, bangumiStore]);
    kept.addListener(changed);
    ref.onDispose(() => kept.removeListener(changed));
    unawaited(airingStore.load());
    unawaited(bangumiStore.load());
    return 0;
  }
}

final _releasesProvider = NotifierProvider<_Releases, int>(_Releases.new);

final _episodeNamesProvider = StreamProvider.autoDispose
    .family<List<String?>, int>(
      (ref, mangaId) => chapterRepository.watchNamesByMangaId(mangaId),
    );

/// Which of the show's episodes each of a title's is.
final episodeMatchProvider = Provider.autoDispose.family<EpisodeMatch?, int>((
  ref,
  mangaId,
) {
  final info = ref.watch(showInfoProvider(mangaId));
  if (info == null) return null;
  ref.listen(_episodeNamesProvider(mangaId), (before, _) {
    if (before?.hasValue ?? false) ref.invalidateSelf();
  });
  return matchEpisodes(
    mangaRepository.findById(mangaId)?.name ?? '',
    chapterRepository.getAllByMangaId(mangaId),
    info,
    now: DateTime.now(),
  );
});

/// The numbers of a title's episodes that are filler through and through, as
/// [countedEpisode] counts them; empty while unknown or the setting is off.
class FillerEpisodesNotifier extends Notifier<Set<int>> {
  FillerEpisodesNotifier(this.mangaId);

  final int mangaId;

  @override
  Set<int> build() {
    if (!ref.watch(webEpisodeInfoStateProvider)) return const {};
    final manga = mangaRepository.findById(mangaId);
    if (manga == null || !hasWebShow(manga)) return const {};
    final info = ref.watch(showInfoProvider(mangaId));
    ref.watch(_releasesProvider.select((_) => airingStore.peek(manga)));
    ref.listen(_episodeNamesProvider(mangaId), (before, _) {
      if (before?.hasValue ?? false) ref.invalidateSelf();
    });
    unawaited(
      _take(ref, manga, [
        ?info?.showTitle,
        ...?info?.names,
        ?airingStore.peek(manga)?.show?.title,
      ]),
    );
    return fillerStore.peek(manga);
  }

  Future<void> _take(Ref ref, Manga manga, List<String> names) async {
    final chapters = chapterRepository.getAllByMangaId(mangaId);
    // What is kept first: the site may be many seconds away.
    for (final look in [fillerStore.load, fillerStore.refresh]) {
      final filler = await look(manga, names, chapters);
      // A later build has taken over.
      if (!ref.mounted) return;
      state = filler;
    }
  }

  @override
  bool updateShouldNotify(Set<int> previous, Set<int> next) =>
      !setEquals(previous, next);
}

final fillerEpisodesProvider = NotifierProvider.autoDispose
    .family<FillerEpisodesNotifier, Set<int>, int>(FillerEpisodesNotifier.new);

/// The [fetchedDates] of a title.
final _fetchedDatesProvider = Provider.autoDispose.family<Set<String>, int>((
  ref,
  mangaId,
) {
  ref.listen(_episodeNamesProvider(mangaId), (before, _) {
    if (before?.hasValue ?? false) ref.invalidateSelf();
  });
  return fetchedDates(chapterRepository.datesOf(mangaId));
});

/// What a list of episodes shows beyond each one's own row, by chapter id:
/// Bangumi's word on it, and whether it is filler.
typedef ChapterFacts = ({Map<int, BangumiDay> bangumi, Set<int> filler});

final chapterFactsProvider = Provider.autoDispose.family<ChapterFacts, int>((
  ref,
  mangaId,
) {
  final manga = mangaRepository.findById(mangaId);
  final web =
      manga != null &&
      hasWebShow(manga) &&
      ref.watch(webEpisodeInfoStateProvider);
  // A title's chapters may arrive after its page, with nothing asked yet.
  void ask() {
    if (web) unawaited(bangumiStore.refresh([manga], first: true));
  }

  ref.listen(_episodeNamesProvider(mangaId), (before, _) {
    if (!(before?.hasValue ?? false)) return;
    ask();
    ref.invalidateSelf();
  });
  final bangumi = <int, BangumiDay>{};
  final filler = <int>{};
  if (web) {
    final kept = ref.watch(
      _releasesProvider.select((_) => bangumiStore.peek(manga)),
    );
    ask();
    final days = kept ?? const {};
    final numbers = ref.watch(fillerEpisodesProvider(mangaId));
    if (days.isNotEmpty || numbers.isNotEmpty) {
      for (final MapEntry(key: id, value: number) in episodeNumbers(
        manga.name!,
        chapterRepository.getAllByMangaId(mangaId),
      ).entries) {
        if (days[number] case final day?) bangumi[id] = day;
        if (numbers.contains(number)) filler.add(id);
      }
    }
  }
  return (bangumi: bangumi, filler: filler);
});

extension EpisodeDetailsRef on WidgetRef {
  /// What the web has for [chapter] of [manga].
  EpisodeDetail? episodeDetail(Manga manga, Chapter chapter) =>
      manga.itemType == ItemType.anime && manga.id != null
      ? watch(
          episodeMatchProvider(manga.id!)
              .select((match) => match?.byChapter[chapter.id]),
        )
      : null;

  /// When [chapter] of [manga] came out ([releasedAt]).
  int? released(Manga manga, Chapter chapter) => releasedAt(
    chapter,
    fetched:
        mayBeFetched(chapter.dateUpload) &&
        watch(_fetchedDatesProvider(manga.id!)).contains(chapter.dateUpload),
    now: DateTime.now(),
    bangumiDay: watch(
      chapterFactsProvider(manga.id!)
          .select((facts) => facts.bangumi[chapter.id]?.day),
    ),
    airedAt: episodeDetail(manga, chapter)?.web.airedAt,
  );

  /// What the device knows of [manga]'s releases to come.
  ReleaseOutlook outlook(Manga manga) {
    final web =
        manga.itemType == ItemType.anime && watch(webEpisodeInfoStateProvider);
    if (web) watch(_releasesProvider);
    return outlookOfTitle(manga, web: web);
  }
}
