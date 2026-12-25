import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';

/// null where the tracker is not further than what is read.
ShioriToastAction? markReadOffer(
  ProviderContainer container,
  Manga manga,
  Track link,
) {
  final progress = link.lastChapterRead ?? 0;
  if (progress <= 0) return null;
  final behind = <int>[];
  final numbers = <double>[];
  var read = 0.0;
  final seasons = TitleSeasons.of(manga);
  for (final chapter in seasons.chapters) {
    final number = seasons.numberOn(link, chapter);
    if (number == null) continue;
    if (chapter.isRead ?? false) {
      if (number > read) read = number;
    } else if (number <= progress) {
      behind.add(chapter.id!);
      numbers.add(number);
    }
  }
  if (progress <= read || behind.isEmpty) return null;
  numbers.sort();
  String text(double n) => n == n.truncate() ? '${n.truncate()}' : '$n';
  final from = text(numbers.first), to = text(numbers.last);
  final range = from == to ? to : '$from–$to';
  return ShioriToastAction(
    localizedMessage(
      (l10n) => manga.itemType == ItemType.anime
          ? l10n.mark_range_as_watched(range)
          : l10n.mark_range_as_read(range),
    ),
    () => markWithUndo(
      container,
      chapterRepository.getAllByIds(behind).nonNulls,
      read: true,
      said: (l10n) => manga.itemType.markedAs(l10n, read: true),
    ),
  );
}

void offerMarkingRead(ProviderContainer container, Manga manga, Track link) {
  final offer = markReadOffer(container, manga, link);
  if (offer == null) return;
  botToast(
    localizedMessage(
      (l10n) => l10n.tracker_linked(trackInfos(link.syncId!).$2),
    ),
    tone: ShioriToastTone.success,
    actions: [offer],
  );
}
