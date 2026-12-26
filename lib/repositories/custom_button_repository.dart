import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class CustomButtonRepository {
  List<CustomButton> getAllSortedByPos() =>
      isar.customButtons.where().sortByPos().findAllSync();

  Stream<List<CustomButton>> watchAllSortedByPos() =>
      isar.customButtons.filter().idIsNotNull().sortByPos().live();

  List<CustomButton> getAll() =>
      isar.customButtons.filter().idIsNotNull().findAllSync();

  Future<int> count() => isar.customButtons.count();

  /// A deleted button leaves a gap, so the count would collide.
  Future<int> nextPos() async {
    final last = await isar.customButtons.where().sortByPosDesc().findFirst();
    return last == null ? 0 : (last.pos ?? 0) + 1;
  }

  Future<CustomButton?> findById(int? id) =>
      isar.customButtons.filter().idEqualTo(id).findFirst();

  Future<void> save(CustomButton button) => dbWriteQueue.run(
    () => isar.writeTxn(() => isar.customButtons.put(button)),
  );

  Future<void> putAll(List<CustomButton> buttons) => dbWriteQueue.run(
    () => isar.writeTxn(() => isar.customButtons.putAll(buttons)),
  );

  Future<void> delete(int id) => dbWriteQueue.run(
    () => isar.writeTxn(() => isar.customButtons.delete(id)),
  );

  // For callers already inside a write transaction: these don't queue.
  void putAllSync(List<CustomButton> buttons) =>
      isar.customButtons.putAllSync(buttons);

  void clearSync() => isar.customButtons.clearSync();
}

final customButtonRepository = CustomButtonRepository();
