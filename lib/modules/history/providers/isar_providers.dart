import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart'
    show libraryListDelay;
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
import 'package:mangayomi/utils/stream_throttle.dart';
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

@riverpod
Stream<List<Update>> getAllUpdateStream(
  Ref ref, {
  required ItemType itemType,
  String search = "",
}) {
  // Ids up front: a filter through the chapter link loads it for every row.
  ref.watch(updatesRuleProvider);
  final controller = StreamController<List<Update>>();
  StreamSubscription<List<Update>>? rows;
  StreamSubscription<void>? reads;
  final titles = mangaRepository
      .watchLibraryIdsByItemTypeAndSearch(
        itemType,
        search,
        removedFolders: ref.watch(removedLocalFoldersProvider),
      )
      // A library update saves every title, which leaves the ids as they were.
      .distinct(const ListEquality<int>().equals)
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
  // A library update also saves updates one title at a time.
  return throttleLatest(
    controller.stream,
    libraryListDelay,
  ).map((all) => _newestFirst(listedUpdates(all)));
}

List<Update> _newestFirst(List<Update> all) {
  int date(Update u) => int.tryParse(u.date ?? '') ?? 0;
  return all.sorted((a, b) => date(b).compareTo(date(a)));
}
