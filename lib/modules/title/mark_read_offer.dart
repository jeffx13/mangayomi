import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';

/// null where the tracker is not further than what is read. A show it lists in
/// several entries is offered whole, in the numbers it has here.
ShioriToastAction? markReadOffer(
  ProviderContainer container,
  Manga manga,
  Track link,
) {
  final seasons = TitleSeasons.of(manga);
  final whole = seasons.listedFor(link) != null;
  final links = whole
      ? trackRepository.getBySyncIdAndMangaId(link.syncId, manga.id)
      : [link];
  final behind = <int>[];
  final numbers = <double>[];
  var read = 0.0, listed = 0.0;
  for (final chapter in seasons.chapters) {
    for (final entry in links) {
      final on = seasons.numberOn(entry, chapter);
      if (on == null) continue;
      final number = whole ? seasons.through(chapter)! : on;
      final has = on <= (entry.lastChapterRead ?? 0);
      if (has) listed = max(listed, number);
      if (chapter.isRead ?? false) {
        read = max(read, number);
      } else if (has) {
        behind.add(chapter.id!);
        numbers.add(number);
      }
    }
  }
  if (listed <= read || behind.isEmpty) return null;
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
