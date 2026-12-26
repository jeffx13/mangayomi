// The files of local books in a storage, under `Books` by their paths inside
// the local folder, and what this device last saw of them.
import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/services/local_books/local_identity.dart'
    show fileStamp;
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

class BookShelf {
  BookShelf(this.storage, this.store);

  static const folder = 'Books';

  /// What the storage is asked for a book: the files of local books that are
  /// read as text.
  static bool holds(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.epub') || lower.endsWith('.txt');
  }

  /// Whether [path], as a storage or another device names a book, stays inside
  /// the folder it is put into.
  static bool isInside(String path) => path
      .split('/')
      .every((part) => part.isNotEmpty && part != '..' && !part.contains(r'\'));

  static const _row = 'storage:books';

  final SyncStorage storage;
  final SyncStore store;

  /// Path and size of every book there, as last seen.
  static Map<String, int> lyingIn(SyncStore store) => _Ledger.of(store).lying;

  Map<String, int> get lying => lyingIn(store);

  /// Whether the storage was asked what books it has since [outdate].
  bool get looked => _Ledger.of(store).looked;

  void _edit(void Function(_Ledger ledger) change) => store.transaction(() {
    final ledger = _Ledger.of(store);
    change(ledger);
    store.put(
      StoredRow(
        entity: _row,
        clientId: 0,
        receivedAt: 0,
        updatedAt: 0,
        data: jsonEncode(ledger.toJson()),
      ),
    );
  });

  /// Something new came that may tell of books: they are asked for again, also
  /// by a later sync when this one fails before it does.
  void outdate() => _edit((ledger) => ledger.looked = false);

  Future<void> look() async {
    final found = await storage.listAll(folder);
    _edit((ledger) {
      ledger
        ..looked = true
        ..lying = {
          for (final file in found)
            if (holds(file.name) && isInside(file.name)) file.name: file.size,
        };
    });
  }

  /// Puts up the files of [here] that are new or changed since this device
  /// last put or fetched them. A sync with none of those asks nothing. True
  /// when one went up. [onRefused] is told of each the storage turns down for
  /// itself, as for its size, which keeps none of the others back.
  Future<bool> putUp(
    Map<String, File> here, {
    void Function(int files)? onFound,
    void Function()? onSent,
    void Function(StorageRefused refused)? onRefused,
  }) async {
    final had = _Ledger.of(store).had;
    final changed = <(String, File, String)>[];
    for (final MapEntry(key: path, value: file) in here.entries) {
      final stamp = await _stamp(file);
      if (stamp != null && had[path] != stamp) changed.add((path, file, stamp));
    }
    if (changed.isEmpty) return false;
    // What another device put there needs no sending.
    await look();
    final there = lying;
    changed.removeWhere((entry) {
      final (path, file, stamp) = entry;
      final same = had[path] == null && there[path] == file.lengthSync();
      if (same) _edit((ledger) => ledger.had[path] = stamp);
      return same;
    });
    onFound?.call(changed.length);
    var sent = false;
    for (final (path, file, stamp) in changed) {
      final size = await file.length();
      try {
        await storage.upload('$folder/$path', file);
        sent = true;
        _edit((ledger) {
          ledger.had[path] = stamp;
          ledger.lying[path] = size;
        });
      } on StorageRefused catch (refused) {
        if (!_refusesOne(refused)) rethrow;
        onRefused?.call(refused);
      }
      onSent?.call();
    }
    return sent;
  }

  static bool _refusesOne(StorageRefused refused) => switch (refused.problem) {
    StorageProblem.forbidden ||
    StorageProblem.notFound ||
    StorageProblem.conflict ||
    StorageProblem.locked ||
    StorageProblem.other => (refused.status ?? 500) < 500,
    _ => false,
  };

  /// Fetches the book at [path] into [to], by another name until it is whole.
  Future<void> fetch(
    String path,
    File to, {
    void Function(int got, int? total)? onProgress,
    Future<void>? cancel,
  }) async {
    await to.parent.create(recursive: true);
    final part = File(
      '${to.parent.path}${Platform.pathSeparator}'
      '.${to.uri.pathSegments.last}.part',
    );
    try {
      await storage.download(
        '$folder/$path',
        part,
        onProgress: onProgress,
        cancel: cancel,
      );
      await part.rename(to.path);
    } finally {
      if (await part.exists()) await part.delete();
    }
    final stamp = await _stamp(to);
    if (stamp != null) _edit((ledger) => ledger.had[path] = stamp);
  }

  /// Takes the book out of the storage. This device keeps what it had of it,
  /// so it does not put the same file back.
  Future<void> remove(String path) async {
    await storage.delete('$folder/$path');
    _edit((ledger) => ledger.lying.remove(path));
  }

  static Future<String?> _stamp(File file) async {
    final stat = await file.stat();
    return stat.type == FileSystemEntityType.file
        ? fileStamp(stat.size, stat.modified.millisecondsSinceEpoch)
        : null;
  }
}

class _Ledger {
  _Ledger();

  factory _Ledger.of(SyncStore store) {
    final data = store.get(BookShelf._row, 0)?.data;
    if (data == null) return _Ledger();
    final json = jsonDecode(data) as Map<String, dynamic>;
    return _Ledger()
      ..looked = json['looked'] as bool
      ..lying = (json['lying'] as Map).cast<String, int>()
      ..had = (json['had'] as Map).cast<String, String>();
  }

  var looked = false;
  var lying = <String, int>{};

  /// The stamp of each file as this device put or fetched it.
  var had = <String, String>{};

  Map<String, dynamic> toJson() => {
    'looked': looked,
    'lying': lying,
    'had': had,
  };
}
