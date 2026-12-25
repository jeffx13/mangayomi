/// A row as a device uploaded it, with what paging and duplicates need.
class StoredRow {
  StoredRow({
    required this.entity,
    required this.clientId,
    required this.receivedAt,
    required this.updatedAt,
    this.deleted = false,
    this.naturalKey,
    this.parentClientId,
    this.data,
  });

  /// The wire entity, such as `manga` or `chapters`; also the engine's own
  /// bookkeeping entities.
  final String entity;
  final int clientId;

  /// When the store took this version, on the host's clock, never twice the
  /// same value: what devices page through.
  int receivedAt;

  /// The uploading device's clock: decides which of two versions wins.
  int updatedAt;
  bool deleted;

  /// What makes two rows the same title or chapter whatever their clientIds.
  String? naturalKey;

  /// The manga a chapter, track, history or update belongs to; for an alias,
  /// the clientId it stands for.
  int? parentClientId;

  /// The row as JSON, absent once deleted.
  String? data;

  StoredRow copy() => StoredRow(
    entity: entity,
    clientId: clientId,
    receivedAt: receivedAt,
    updatedAt: updatedAt,
    deleted: deleted,
    naturalKey: naturalKey,
    parentClientId: parentClientId,
    data: data,
  );
}

/// Synchronous, so a request applies in one transaction. Unique by (entity,
/// clientId). Only synced entities are deleted: deleted rows are tombstones.
abstract interface class SyncStore {
  /// Runs [body] atomically: when it throws, nothing it wrote is kept.
  T transaction<T>(T Function() body);

  StoredRow? get(String entity, int clientId);

  /// Inserts [row], or replaces the row with its entity and clientId.
  void put(StoredRow row);

  /// The rows of [entity] that are not deleted and have [naturalKey]: titles
  /// in two languages share one.
  List<StoredRow> liveByNaturalKey(String entity, String naturalKey);

  /// The rows of [entity] that are not deleted and belong to [parent].
  List<StoredRow> liveChildren(String entity, int parent);

  /// Rows of [entity], or of any entity when null, deleted or not as
  /// [deleted] says, stored after [after]: oldest first, at most [limit].
  List<StoredRow> changes({
    String? entity,
    required bool deleted,
    required int after,
    required int limit,
  });

  /// How many rows [changes] would list without a limit.
  int countChanges({String? entity, required bool deleted, required int after});
}
