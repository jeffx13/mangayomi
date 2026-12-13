import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:shiori/shiori.dart';

/// Whether [source] is the one [manga] came from: its id, or, when the id is
/// gone (a reinstall gives the same source another), its exact name and
/// language.
bool isSourceOf(Source source, Manga manga) =>
    (manga.sourceId != null && source.id == manga.sourceId) ||
    (source.name?.toLowerCase() == manga.source?.toLowerCase() &&
        source.lang == manga.lang);

Future<void> pushMangaReaderView({
  required BuildContext context,
  required Chapter chapter,
}) async {
  final manga = chapter.manga.value!;
  // A local title's file is its own source, and a downloaded chapter reads
  // from disk.
  final opens =
      (manga.isLocalArchive ?? false) ||
      downloadRepository.getByChapterId(chapter.id)?.isDownload == true ||
      sourceRepository
          .getActiveByItemTypeLangName(
            manga.itemType,
            manga.lang!,
            manga.source!,
          )
          .any((source) => isSourceOf(source, manga));
  if (opens) {
    switch (manga.itemType) {
      case ItemType.manga:
        await context.push('/mangaReaderView', extra: chapter.id!);
        break;
      case ItemType.anime:
        await context.push('/animePlayerView', extra: chapter.id!);
        break;
      case ItemType.novel:
        await context.push('/novelReaderView', extra: chapter.id!);
        break;
    }
  } else {
    // A tap that opened nothing used to say nothing: the series' source is
    // not installed. Say so, and offer to move the series to one that is.
    botToast(
      context.l10n.source_not_added,
      second: 6,
      tone: ShioriToastTone.warning,
      actions: [
        ShioriToastAction(
          context.l10n.migrate,
          () => context.push('/migrate', extra: manga),
        ),
      ],
    );
  }
}

void pushReplacementMangaReaderView({
  required BuildContext context,
  required Chapter chapter,
}) {
  switch (chapter.manga.value!.itemType) {
    case ItemType.manga:
      context.pushReplacement('/mangaReaderView', extra: chapter.id!);
      break;
    case ItemType.anime:
      context.pushReplacement('/animePlayerView', extra: chapter.id!);
      break;
    case ItemType.novel:
      context.pushReplacement('/novelReaderView', extra: chapter.id!);
      break;
  }
}
