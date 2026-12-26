import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/modules/library/utils/rescan_local_library.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/manga_detail_main.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/services/library_removal.dart';

class MangaImageCardWidget extends ConsumerWidget {
  final Source source;
  final ItemType itemType;
  final bool isComfortableGrid;
  final MManga? getMangaDetail;
  final Manga? libraryManga;
  final bool autofocus;
  final TrackSearch? found;

  const MangaImageCardWidget({
    required this.source,
    super.key,
    required this.getMangaDetail,
    required this.isComfortableGrid,
    required this.itemType,
    this.libraryManga,
    this.autofocus = false,
    this.found,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasData = libraryManga != null;
    final image = hasData && libraryManga!.customCoverImage != null
        ? customCoverThumbnail(libraryManga!)
        : coverProvider(
            toImgUrl(
              hasData
                  ? libraryManga!.customCoverFromTracker ??
                        libraryManga!.imageUrl ??
                        ""
                  : getMangaDetail!.imageUrl ?? "",
            ),
            headers: ref.watch(
              headersProvider(
                source: source.name!,
                lang: source.lang!,
                sourceId: source.id,
              ),
            ),
            cacheMaxAge: const Duration(days: 7),
          );
    return CoverFlight(
      of: getMangaDetail!.link ?? getMangaDetail!.name,
      image: image,
      builder: (context, fly, leaving) => CoverViewWidget(
        fly: fly,
        autofocus: autofocus,
        bottomTextWidget: BottomTextWidget(
          maxLines: 1,
          text: getMangaDetail!.name!,
          isComfortableGrid: isComfortableGrid,
        ),
        isComfortableGrid: isComfortableGrid,
        image: image,
        onTap: () {
          leaving();
          _toMangaRdD(ref, context, false);
        },
        onLongPress: () => _toMangaRdD(ref, context, true),
        onSecondaryTap: () => _toMangaRdD(ref, context, true),
        children: [
          Container(
            color: hasData && libraryManga!.favorite! ? inLibraryVeil : null,
          ),
          if (hasData && libraryManga!.favorite!)
            const PositionedDirectional(
              top: ShioriSpace.s4,
              start: ShioriSpace.s4,
              child: InLibraryBadge(),
            ),
          if (!isComfortableGrid)
            BottomTextWidget(
              isTorrent: source.isTorrent,
              text: getMangaDetail!.name!,
            ),
        ],
      ),
    );
  }

  Future<void> _toMangaRdD(WidgetRef ref, BuildContext context, bool favorite) {
    return pushToMangaReaderDetail(
      ref: ref,
      context: context,
      getManga: getMangaDetail!,
      lang: source.lang!,
      source: source.name!,
      itemType: itemType,
      addToFavourite: favorite,
      sourceId: source.id,
      found: found,
    );
  }
}

class MangaImageCardListTileWidget extends ConsumerWidget {
  final Source source;
  final ItemType itemType;
  final MManga? getMangaDetail;
  final Manga? libraryManga;
  final TrackSearch? found;

  const MangaImageCardListTileWidget({
    required this.source,
    super.key,
    required this.itemType,
    required this.getMangaDetail,
    this.libraryManga,
    this.found,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasData = libraryManga != null;
    final image = hasData && libraryManga!.customCoverImage != null
        ? customCoverThumbnail(libraryManga!)
        : coverProvider(
            toImgUrl(
              hasData
                  ? libraryManga!.customCoverFromTracker ??
                        libraryManga!.imageUrl ??
                        ""
                  : getMangaDetail!.imageUrl ?? "",
            ),
            headers: ref.watch(
              headersProvider(
                source: source.name!,
                lang: source.lang!,
                sourceId: source.id,
              ),
            ),
          );
    return CoverFlight(
      of: getMangaDetail!.link ?? getMangaDetail!.name,
      image: image,
      builder: (context, fly, leaving) => Padding(
        padding: const EdgeInsets.all(ShioriSpace.s8),
        child: Material(
          borderRadius: BorderRadius.circular(ShioriShape.cover),
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              leaving();
              pushToMangaReaderDetail(
                ref: ref,
                context: context,
                getManga: getMangaDetail!,
                lang: source.lang!,
                source: source.name!,
                itemType: itemType,
                sourceId: source.id,
                found: found,
              );
            },
            onLongPress: () => pushToMangaReaderDetail(
              ref: ref,
              context: context,
              getManga: getMangaDetail!,
              lang: source.lang!,
              source: source.name!,
              itemType: itemType,
              addToFavourite: true,
              sourceId: source.id,
              found: found,
            ),
            onSecondaryTap: () => pushToMangaReaderDetail(
              ref: ref,
              context: context,
              getManga: getMangaDetail!,
              lang: source.lang!,
              source: source.name!,
              itemType: itemType,
              addToFavourite: true,
              sourceId: source.id,
              found: found,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpace.s12,
                  ),
                  child: Stack(
                    children: [
                      Material(
                        borderRadius: BorderRadius.circular(ShioriShape.cover),
                        color: Colors.transparent,
                        clipBehavior: Clip.antiAlias,
                        child: fly(
                          Image(
                            height: 55,
                            width: 40,
                            fit: BoxFit.cover,
                            image: image,
                          ),
                        ),
                      ),
                      Container(
                        height: 55,
                        width: 40,
                        color: hasData && libraryManga!.favorite!
                            ? inLibraryVeil
                            : null,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Text(
                    getMangaDetail!.name!,
                    maxLines: 2,
                    style: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      color: context.textColor,
                    ),
                  ),
                ),
                if (hasData && libraryManga!.favorite!)
                  const Padding(
                    padding: EdgeInsets.all(ShioriSpace.s8),
                    child: InLibraryBadge(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> pushToMangaReaderDetail({
  MManga? getManga,
  required WidgetRef ref,
  required String lang,
  required BuildContext context,
  required String source,
  required int? sourceId,
  int? archiveId,
  Manga? mangaM,
  ItemType? itemType,
  bool useMaterialRoute = false,
  bool addToFavourite = false,
  TrackSearch? found,
}) async {
  int? mangaId = archiveId ?? mangaM?.id;
  // A local title whose row is gone is never made anew.
  if (source == "local" &&
      (mangaId == null ||
          await mangaRepository.findByIdAsync(mangaId) == null)) {
    botToast(localizedMessage((l) => l.local_title_gone));
    unawaited(rescanLocalLibrary(ref));
    return;
  }

  if (mangaId == null) {
    final manga =
        mangaM ??
        Manga(
          imageUrl: getManga!.imageUrl,
          name: getManga.name!.trim(),
          genre: getManga.genre?.map((e) => e.toString()).toList() ?? [],
          author: getManga.author ?? "",
          status: getManga.status ?? Status.unknown,
          description: getManga.description ?? "",
          link: getManga.link,
          source: source,
          lang: lang,
          lastUpdate: 0,
          itemType: itemType ?? ItemType.manga,
          artist: getManga.artist ?? '',
          sourceId: sourceId,
        );
    final matchedManga = await mangaRepository.findOrCreate(manga, lang: lang);
    mangaId = matchedManga.id!;
  }
  if (found != null) {
    ref.read(trackerLinksProvider).found(mangaId, found);
  }

  final mang = await mangaRepository.findByIdAsync(mangaId);
  if (mang!.sourceId == null && !(mang.isLocalArchive ?? false)) {
    await mangaRepository.save(mang..sourceId = sourceId);
  }
  if (!addToFavourite) {
    aimCoverFlight(mangaId);
    if (context.mounted) {
      if (useMaterialRoute) {
        await Navigator.push(
          context,
          createRoute(
            page: MangaReaderDetail(mangaId: mangaId),
            fullWidth: true,
          ),
        );
      } else {
        await context.push('/manga-reader/detail', extra: mangaId);
      }
    }
  } else {
    // As on the title's page: categories and a duplicate check, or Undo.
    final manga = await mangaRepository.findByIdAsync(mangaId);
    if (manga == null || !context.mounted) return;
    if (manga.favorite ?? false) {
      await removeTitles([manga]);
    } else {
      await addToLibraryFlow(context, ref, manga);
    }
  }
}
