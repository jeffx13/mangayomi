import 'dart:async';

import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'isar_providers.g.dart';

@riverpod
Stream<List<History>> getAllHistoryStream(
  Ref ref, {
  required ItemType itemType,
  String search = "",
}) async* {
  yield* historyRepository.watchByItemTypeAndSearch(itemType, search);
}

@Riverpod(keepAlive: true)
class ActiveHistoryItemTypeState extends _$ActiveHistoryItemTypeState {
  @override
  ItemType build() => ItemType.manga;

  void set(ItemType type) => state = type;
}

/// The updates of the library's titles.
@riverpod
Stream<List<Update>> getAllUpdateStream(
  Ref ref, {
  required ItemType itemType,
  String search = "",
}) {
  // Filtering via .chapter((q) => q.manga(...)) makes Isar walk and fully
  // deserialize the linked Chapter+Manga for every Update row on every watch
  // re-evaluation. Resolving matching manga ids up front (indexed) and
  // filtering Updates by mangaId (also indexed) avoids that link traversal.
  // Each new list of titles replaces the watch on the one before, so a title
  // just added shows its updates; a chapter read or unread reads the rows
  // again, which show it.
  final controller = StreamController<List<Update>>();
  StreamSubscription<List<Update>>? rows;
  StreamSubscription<void>? reads;
  final titles = mangaRepository
      .watchLibraryIdsByItemTypeAndSearch(itemType, search)
      .listen((mangaIds) {
        rows?.cancel();
        reads?.cancel();
        rows = updateRepository
            .watchByMangaIds(mangaIds)
            .listen(controller.add, onError: controller.addError);
        reads = chapterRepository
            .watchReadChangesOf(mangaIds)
            .listen(
              (_) => controller.add(updateRepository.getByMangaIds(mangaIds)),
            );
      }, onError: controller.addError);
  ref.onDispose(() {
    titles.cancel();
    rows?.cancel();
    reads?.cancel();
    controller.close();
  });
  return controller.stream;
}
