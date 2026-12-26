import 'dart:async';

import 'package:collection/collection.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/platform_utils.dart';

bool sourceRunsHere(Source source) =>
    source.sourceCodeLanguage != SourceCodeLanguage.mihon ||
    mihonRuntimeAvailable;

class SourceRepository {
  Source? getById(int id) => isar.sources.getSync(id);

  List<Source> getAdded() =>
      isar.sources.filter().isAddedEqualTo(true).findAllSync();

  List<Source> getAddedByLanguage(SourceCodeLanguage language) => isar.sources
      .filter()
      .sourceCodeLanguageEqualTo(language)
      .isAddedEqualTo(true)
      .findAllSync();

  /// The source of [id] that has its code, or else one of [name] and [lang]: a
  /// reinstall from another repository changes the id. Reading every row to
  /// find it would read every source's code.
  Source? findWithCode(
    String lang,
    String name,
    int? id, {
    bool installedOnly = false,
  }) {
    final byId = id == null ? null : getById(id);
    if (byId?.sourceCode != null &&
        (!installedOnly || (byId?.isAdded ?? false))) {
      return byId;
    }
    return isar.sources
        .filter()
        .nameEqualTo(name, caseSensitive: false)
        .langEqualTo(lang)
        .sourceCodeIsNotNull()
        .optional(installedOnly, (q) => q.isAddedEqualTo(true))
        .findFirstSync();
  }

  List<Source> getAll() => isar.sources.filter().idIsNotNull().findAllSync();

  Future<Source?> findByIdAsync(int id) => isar.sources.get(id);

  Future<List<Source>> getNonLocalByItemType(ItemType itemType) => isar.sources
      .filter()
      .idIsNotNull()
      .itemTypeEqualTo(itemType)
      .and()
      .isLocalEqualTo(false)
      .findAll();

  Source? findByNameAndLang(String? name, String? lang) =>
      isar.sources.filter().nameEqualTo(name).langEqualTo(lang).findFirstSync();

  // The index narrows by type and added; the rest filters that small set.
  Stream<List<Source>> watchAddedAndActiveByItemType(ItemType itemType) => isar
      .sources
      .where()
      .itemTypeIsAddedEqualTo(itemType, true)
      .filter()
      .isActiveEqualTo(true)
      .live();

  Stream<List<Source>> watchWithCodeByItemType(ItemType itemType) => isar
      .sources
      .filter()
      .sourceCodeIsNotEmpty()
      .and()
      .itemTypeEqualTo(itemType)
      .live();

  /// By id, or else by name and language: a reinstall gives a new id.
  QueryBuilder<Source, Source, QAfterFilterCondition> _sourceOf(Manga manga) =>
      isar.sources
          .where()
          .itemTypeIsAddedEqualTo(manga.itemType, true)
          .filter()
          .group(
            (q) => q
                .idEqualTo(manga.sourceId)
                .or()
                .group(
                  (q) => q
                      .nameEqualTo(manga.source, caseSensitive: false)
                      .langEqualTo(manga.lang),
                ),
          );

  bool hasSourceOf(Manga manga) => _sourceOf(manga).isNotEmptySync();

  Stream<bool> watchHasSourceOf(Manga manga) =>
      _sourceOf(manga).live().map((found) => found.isNotEmpty);

  Stream<List<Source>> watchInstalled() =>
      isar.sources.filter().isAddedEqualTo(true).live();

  Stream<void> watchLazy() => dbWriteQueue.heard(isar.sources.watchLazy());

  Stream<bool> watchAnyMihon() => isar.sources
      .filter()
      .sourceCodeLanguageEqualTo(SourceCodeLanguage.mihon)
      .limit(1)
      .live()
      .map((found) => found.isNotEmpty);

  /// Pinned first, then the last used, then by name.
  List<Source> getUsableByItemType(
    ItemType itemType, {
    bool pinnedOnly = false,
  }) => getAddedByItemType(itemType)
      .where(
        (s) =>
            (s.isActive ?? true) &&
            (!pinnedOnly || (s.isPinned ?? false)) &&
            sourceRunsHere(s),
      )
      .sortedBy(
        (s) =>
            '${s.isPinned ?? false
                ? 0
                : s.lastUsed ?? false
                ? 1
                : 2}${s.name?.toLowerCase()}',
      );

  List<Source> getAddedByItemType(ItemType itemType) =>
      isar.sources.where().itemTypeIsAddedEqualTo(itemType, true).findAllSync();

  List<Source> getByItemType(ItemType itemType) =>
      isar.sources.filter().itemTypeEqualTo(itemType).findAllSync();

  Stream<List<Source>> watchByItemType(ItemType itemType) =>
      isar.sources.filter().itemTypeEqualTo(itemType).live();

  /// Offers of a hidden repository are the tab's to leave out.
  Stream<List<Source>> watchListedByItemType(ItemType itemType) => isar.sources
      .filter()
      .itemTypeEqualTo(itemType)
      .group((q) => q.isActiveEqualTo(true).or().isAddedEqualTo(true))
      .live();

  // Stamps updatedAt.
  Future<void> save(Source source) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      source.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.sources.putSync(source);
    });
  });

  /// Not a change of the person's, so `updatedAt` stays.
  Future<void> saveHeaders(int id, String headers) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final source = await isar.sources.get(id);
      if (source != null) await isar.sources.put(source..headers = headers);
    }),
  );

  /// Learned from the source too.
  Future<void> saveFilterList(int id, String filters) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final source = await isar.sources.get(id);
      if (source != null) {
        await isar.sources.put(source..filterList = filters);
      }
    }),
  );

  /// Learned from the source's code, so `updatedAt` stays too.
  Future<void> saveSupportLatest(int id, bool? supported) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final source = await isar.sources.get(id);
      if (source != null) {
        await isar.sources.put(source..supportLatest = supported);
      }
    }),
  );

  Future<void> clearAll() =>
      dbWriteQueue.run(() => isar.writeTxnSync(() => isar.sources.clearSync()));

  // For callers already inside a write transaction: this does not queue.
  void putAllSync(List<Source> sources) => isar.sources.putAllSync(sources);

  void clearSync() => isar.sources.clearSync();

  // Only one source of a type carries the flag.
  Future<void> markLastUsed(ItemType itemType, int? sourceId) =>
      dbWriteQueue.run(
        () => isar.writeTxn(() async {
          final now = DateTime.now().millisecondsSinceEpoch;
          final changed = await isar.sources
              .filter()
              .itemTypeEqualTo(itemType)
              .lastUsedEqualTo(true)
              .findAll();
          for (final src in changed) {
            src
              ..lastUsed = false
              ..updatedAt = now;
          }
          final target = sourceId == null
              ? null
              : changed.where((s) => s.id == sourceId).firstOrNull ??
                    await isar.sources.get(sourceId);
          if (target != null) {
            target
              ..lastUsed = true
              ..updatedAt = now;
            if (!changed.contains(target)) changed.add(target);
          }
          await isar.sources.putAll(changed);
        }),
      );

  Future<void> putAll(List<Source> sources) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.sources.putAllSync(sources)),
  );

  Future<void> deleteAll(List<int> ids) =>
      dbWriteQueue.run(() => isar.writeTxn(() => isar.sources.deleteAll(ids)));

  // An obsolete or local source is deleted, having nothing to reinstall from.
  Future<void> uninstall(Source source) => dbWriteQueue.run(() {
    final sourcePrefsIds = isar.sourcePreferences
        .filter()
        .sourceIdEqualTo(source.id!)
        .idProperty()
        .findAllSync();
    final sourcePrefsStringIds = isar.sourcePreferenceStringValues
        .filter()
        .sourceIdEqualTo(source.id!)
        .idProperty()
        .findAllSync();
    isar.writeTxnSync(() {
      if ((source.isObsolete ?? false) || (source.isLocal ?? false)) {
        isar.sources.deleteSync(source.id!);
      } else {
        isar.sources.putSync(
          source
            ..sourceCode = ""
            ..isAdded = false
            ..isPinned = false
            ..versionLast = source.version
            ..updatedAt = DateTime.now().millisecondsSinceEpoch,
        );
      }
      isar.sourcePreferences.deleteAllSync(sourcePrefsIds);
      isar.sourcePreferenceStringValues.deleteAllSync(sourcePrefsStringIds);
    });
  });
}

final sourceRepository = SourceRepository();
