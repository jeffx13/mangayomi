import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/title_score.dart';
import 'package:mangayomi/services/trackers/myanimelist.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

final _linkProvider = StreamProvider.autoDispose.family<String, int>(
  (ref, mangaId) => trackRepository.watchByMangaId(mangaId).map((tracks) {
    final link = scoredLink(tracks);
    return '${link?.syncId}:${link?.mediaId}';
  }),
);

/// A title's score, asked for again only when the link it came by changes.
final titleScoreProvider = FutureProvider.autoDispose.family<double?, int>((
  ref,
  mangaId,
) {
  ref.listen(_linkProvider(mangaId), (before, after) {
    if (before?.hasValue ?? false) ref.invalidateSelf();
  });
  final manga = mangaRepository.findById(mangaId);
  if (manga == null) return null;
  final tracks = trackRepository.getAllByMangaId(mangaId);
  // A file's name says too little to be looked up by.
  final byName =
      ref.watch(webEpisodeInfoStateProvider) &&
      !(manga.isLocalArchive ?? false);
  if (!byName && scoredLink(tracks) == null) return null;
  // At once where it is known, so that no room is kept for a score there
  // isn't.
  if (titleScores.kept(manga, tracks) case final known?) return known.score;
  return titleScores.scoreOf(
    manga,
    tracks,
    byName: byName,
    meanOfMal: (id) {
      final isManga = manga.itemType != ItemType.anime;
      return ref
          .read(
            myAnimeListProvider(
              syncId: TrackerProviders.myAnimeList.syncId,
              itemType: manga.itemType,
              widgetRef: ref,
            ).notifier,
          )
          .meanOf(id, isManga);
    },
  );
});

/// "Ongoing · Source (EN) · ★ 8.4", and that a source is not installed.
class TitleStateLine extends ConsumerWidget {
  const TitleStateLine({
    super.key,
    required this.manga,
    required this.isLocalArchive,
    required this.sourceExist,
  });

  final Manga manga;
  final bool isLocalArchive;
  final bool sourceExist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    final meta = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
    final asked = manga.id == null
        ? const AsyncData<double?>(null)
        : ref.watch(titleScoreProvider(manga.id!));
    final score = asked.value;
    final missing = !isLocalArchive && !sourceExist;
    final state = [
      if (manga.status != Status.unknown)
        getMangaStatusName(manga.status, context),
      if (!isLocalArchive) '${manga.source!} (${manga.lang!.toUpperCase()})',
    ].join(' · ');
    if (state.isEmpty && score == null) return const SizedBox.shrink();
    final line = Text.rich(
      TextSpan(
        text: missing ? '$state · ${l10n.not_installed}' : state,
        children: [
          // Its room stands while it is asked for, so that nothing moves as it
          // comes.
          if (score != null || asked.isLoading)
            TextSpan(
              // Unbroken: the star stays with its number.
              text:
                  '${state.isEmpty ? '' : ' · '}'
                  '${starScore(score ?? 0).replaceFirst(' ', '\u00a0')}',
              style: score == null
                  ? const TextStyle(color: Colors.transparent)
                  : null,
              semanticsLabel: score == null ? '' : null,
            ),
        ],
      ),
      style: meta,
    );
    if (!missing) return line;
    return InkWell(
      borderRadius: BorderRadius.circular(ShioriShape.badge),
      // What is in the library moves; anything else is searched by its name.
      onTap: () => manga.favorite ?? false
          ? context.push('/migrate', extra: manga)
          : context.push(
              '/globalSearch',
              extra: (withoutDub(manga.name ?? ''), manga.itemType),
            ),
      child: line,
    );
  }
}
