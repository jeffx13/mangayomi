import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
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

/// Updates for the titles in the library, newest first.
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
  // Each new list of titles replaces the watch on the previous one, so a newly
  // added title shows its updates; marking a chapter read or unread reloads
  // the rows that show it.
  final controller = StreamController<List<Update>>();
  StreamSubscription<List<Update>>? rows;
  StreamSubscription<void>? reads;
  final titles = mangaRepository
      .watchLibraryIdsByItemTypeAndSearch(
        itemType,
        search,
        removedFolders: ref.watch(removedLocalFoldersProvider),
      )
      .listen((mangaIds) {
        rows?.cancel();
        reads?.cancel();
        rows = updateRepository
            .watchByMangaIds(mangaIds)
            .listen(
              (all) => controller.add(_newestFirst(all)),
              onError: controller.addError,
            );
        reads = chapterRepository
            .watchReadChangesOf(mangaIds)
            .listen(
              (_) => controller.add(
                _newestFirst(updateRepository.getByMangaIds(mangaIds)),
              ),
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

List<Update> _newestFirst(List<Update> all) {
  int date(Update u) => int.tryParse(u.date ?? '') ?? 0;
  return all.sorted((a, b) => date(b).compareTo(date(a)));
}
