import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:shiori/shiori.dart';

bool _done(Track row) {
  final total = row.totalChapter ?? 0;
  return row.status == TrackStatus.completed ||
      total > 0 && (row.lastChapterRead ?? 0) >= total;
}

/// Of [tracks], the entry of each signed-in tracker that counts next: the
/// season one is in, or the one after it once that is finished.
List<Track> countedEntries(Manga manga, List<Track> tracks) {
  if (tracks.isEmpty) return const [];
  final seasons = TitleSeasons.of(manga);
  int placeOf(Track row) => switch (seasons.listedFor(row)) {
    final season? => seasons.listed.indexOf(season),
    null => row.season ?? 0,
  };
  return [
    for (final account in trackRepository.getAllPreferences())
      if (tracksKind(account.syncId!, manga.itemType))
        if (tracks
                .where((row) => row.syncId == account.syncId)
                .sortedBy<num>(placeOf)
            case final own when own.isNotEmpty)
          () {
            // By what was watched here, or by the list where that is further on.
            final counted = own.lastWhereOrNull(
              (row) => (row.lastChapterRead ?? 0) > 0,
            );
            final from = max(
              own.any((row) => seasons.listedFor(row) != null)
                  ? seasons.placeNow
                  : 0,
              counted == null ? 0 : placeOf(counted),
            );
            final ahead = own.where((row) => placeOf(row) >= from).toList();
            return ahead.firstWhereOrNull((row) => !_done(row)) ??
                ahead.firstOrNull ??
                own.last;
          }(),
  ];
}

/// What the tracking button shows of [entries]: "41/60", "41" where nobody
/// knows how many there are; null where nothing is counted yet.
String? countedFigure(List<Track> entries) {
  final row = entries.firstWhereOrNull((row) => (row.lastChapterRead ?? 0) > 0);
  if (row == null) return null;
  final total = row.totalChapter ?? 0;
  return total > 0 ? '${row.lastChapterRead}/$total' : '${row.lastChapterRead}';
}

/// [row] as the tracker's list has it, where the app linked it by itself and
/// never asked; as it is where the tracker does not answer.
Future<Track> _asListed(TrackerSync sync, Track row) async {
  if (row.unlisted != true) return row;
  try {
    await sync.look(row, row.itemType).timeout(const Duration(seconds: 5));
  } catch (_) {
    // Counted from what is known here, and sent once it is within reach.
  }
  return trackRepository.getById(row.id!) ?? row;
}

/// Adds one chapter or episode at the trackers of [entries], with an Undo.
Future<void> countOneMore(
  ProviderContainer container,
  ItemType itemType,
  List<Track> entries,
) async {
  final sync = container.read(trackerSyncProvider.notifier);
  final open = [
    for (final row in await Future.wait(
      entries.map((row) => _asListed(sync, row)),
    ))
      if (!_done(row)) row,
  ];
  if (open.isEmpty) {
    botToast(localizedMessage((l10n) => l10n.tracker_nothing_to_count));
    return;
  }
  final number = (open.first.lastChapterRead ?? 0) + 1;
  final undo = await sync.countOne(open, itemType);
  botToast(
    localizedMessage(
      (l10n) => itemType == ItemType.anime
          ? l10n.tracker_counted_episode(number)
          : l10n.tracker_counted_chapter(number),
    ),
    tone: ShioriToastTone.success,
    actions: [ShioriToastAction(localizedMessage((l10n) => l10n.undo), undo)],
  );
}
