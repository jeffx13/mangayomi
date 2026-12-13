import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class CategoryRepository {
  Category? findById(int id) => isar.categorys.getSync(id);

  Stream<List<Category>> watchAll() =>
      isar.categorys.where().watch(fireImmediately: true);

  List<Category> getAll() =>
      isar.categorys.filter().idIsNotNull().findAllSync();

  List<Category> getChangedSince(int since) => isar.categorys
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Category? getByClientId(int clientId) =>
      isar.categorys.where().clientIdEqualTo(clientId).findFirstSync();

  bool isNotEmptyByItemType(ItemType itemType) => isar.categorys
      .filter()
      .idIsNotNull()
      .and()
      .forItemTypeEqualTo(itemType)
      .isNotEmptySync();

  List<Category> getByItemType(ItemType itemType) =>
      isar.categorys.filter().forItemTypeEqualTo(itemType).findAllSync();

  Stream<List<Category>> watchByItemTypeSimple(ItemType itemType) => isar
      .categorys
      .filter()
      .forItemTypeEqualTo(itemType)
      .watch(fireImmediately: true);

  Stream<List<Category>> watchByItemType(ItemType itemType) => isar.categorys
      .filter()
      .idIsNotNull()
      .and()
      .forItemTypeEqualTo(itemType)
      .watch(fireImmediately: true);

  Future<void> setHidden(Category category, bool hidden) =>
      save(category..hide = hidden);

  // Stamps updatedAt for callers that just want to persist a mutated Category
  // they already hold, without setting the timestamp themselves.
  Future<void> save(Category category) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      category.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.categorys.putSync(category);
    });
  });

  Future<void> putAll(List<Category> categories) => dbWriteQueue.run(
    () => isar.writeTxn(() => isar.categorys.putAll(categories)),
  );

  // Uncategorizes every manga that had this category and deletes it, with
  // the record for sync, in one transaction. The manga are stamped so other
  // devices receive the corrected category list.
  Future<void> remove(Category category) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      unassignSync(
        category.id!,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      isar.categorys.deleteSync(category.id!);
      changedPartRepository.recordIfConnected(
        ActionType.removeCategory,
        category.id,
        '{}',
        false,
        clientId: category.clientId,
      );
    }),
  );

  // Takes the category id off every manga that carries it; for callers inside
  // a write transaction. A null updatedAt leaves the manga's stamp alone.
  void unassignSync(int categoryId, {int? updatedAt}) {
    final items = isar.mangas
        .filter()
        .categoriesElementEqualTo(categoryId)
        .findAllSync();
    for (final manga in items) {
      manga.categories = [...?manga.categories]..remove(categoryId);
      if (updatedAt != null) manga.updatedAt = updatedAt;
    }
    isar.mangas.putAllSync(items);
  }

  Future<void> create(Category category) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      // The id is only assigned by the first put.
      isar.categorys.putSync(category);
      isar.categorys.putSync(category..pos = category.id);
      // Rows an earlier version stored with no position, or the unassigned
      // id as one, which sorts first.
      final unplaced = isar.categorys
          .filter()
          .posIsNull()
          .or()
          .posEqualTo(Isar.autoIncrement)
          .findAllSync();
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final c in unplaced) {
        c
          ..pos = c.id
          ..updatedAt = now;
      }
      if (unplaced.isNotEmpty) {
        isar.categorys.putAllSync(unplaced);
      }
    });
  });

  // Sync primitives below are for callers already inside a write
  // transaction opened by transaction()/writeTransaction() — they don't
  // queue on their own.
  int putSync(Category category) => isar.categorys.putSync(category);

  void deleteSync(int id) => isar.categorys.deleteSync(id);

  void putAllSync(List<Category> categories) =>
      isar.categorys.putAllSync(categories);

  void clearSync() => isar.categorys.clearSync();

  // Escape hatch for category-rooted transactions too specific to name.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final categoryRepository = CategoryRepository();
