// What each reader offers for a place pulled from another device.
import 'dart:convert';

import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/other_place_offer.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:material_ui/material_ui.dart';

/// Another chapter of the title, opened in place of this one, where it was
/// left.
PlaceOffer? otherChapterOffer(
  BuildContext context,
  PulledPlace place, {
  void Function()? open,
}) {
  final chapter = chapterRepository.findByIdSync(place.chapterId);
  if (chapter == null) return null;
  return (
    place: chapter.name ?? '',
    go:
        open ??
        () {
          ReaderChapterNavigation.markNavigatingToChapter();
          pushReplacementMangaReaderView(context: context, chapter: chapter);
        },
    back: null,
    backTo: null,
  );
}

/// The manga reader, on page [shown] (from 0) of chapter [chapterId].
PlaceOffer? mangaPlaceOffer(
  BuildContext context,
  PulledPlace place, {
  required int? chapterId,
  required int shown,
  required void Function(int page) jumpTo,
}) {
  if (place.chapterId != chapterId) return otherChapterOffer(context, place);
  final page = resumePageIndex(place.lastPageRead);
  // A finished chapter keeps its start, which is no place to go to.
  if (page == shown || place.isRead && page == 0) return null;
  return (
    place: context.l10n.page(page + 1),
    go: () => jumpTo(page),
    back: null,
    backTo: null,
  );
}

/// The book reader: a section of the file that is open is jumped to in it,
/// with its way back.
PlaceOffer? bookPlaceOffer(
  BuildContext context,
  PulledPlace place, {
  required bool open,
  required int? chapterId,
  required String? cfi,
  required void Function(String cfi) jumpTo,
}) {
  Map<String, dynamic>? position;
  try {
    position = jsonDecode(place.position ?? '') as Map<String, dynamic>;
  } on FormatException {
    position = null;
  }
  final there = position?['cfi'];
  if (!open || there is! String || there.isEmpty) {
    return place.chapterId == chapterId
        ? null
        : otherChapterOffer(context, place);
  }
  if (there == cfi) return null;
  final part = (position!['f'] as num?)?.toDouble();
  return (
    place: switch (position['page']) {
      final printed? => context.l10n.book_page('$printed'),
      null when part != null => '${(part * 100).round()}%',
      null => chapterRepository.findByIdSync(place.chapterId)?.name ?? '',
    },
    go: () => jumpTo(there),
    back: null,
    backTo: null,
  );
}

/// The player, standing at [at] of episode or file [chapterId]; a playing one
/// is offered nothing.
PlaceOffer? videoPlaceOffer(
  BuildContext context,
  PulledPlace place, {
  required int? chapterId,
  required bool playing,
  required Duration at,
  required void Function(Duration to) seek,
  required void Function() open,
}) {
  if (playing) return null;
  if (place.chapterId != chapterId) {
    return otherChapterOffer(context, place, open: open);
  }
  final to = Duration(
    milliseconds: int.tryParse(place.lastPageRead ?? '') ?? 0,
  );
  if (to <= Duration.zero || (to - at).abs() < const Duration(seconds: 5)) {
    return null;
  }
  return (
    place: clockTime(to),
    go: () => seek(to),
    back: () => seek(at),
    backTo: clockTime(at),
  );
}
