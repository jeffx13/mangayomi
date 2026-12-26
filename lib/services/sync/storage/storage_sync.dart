// Sync through a storage that only keeps files, so each device is its own
// host: it takes the others' files into its own engine, syncs with that, and
// puts what it sent there into a file of its own. Each device writes only its
// own files, so nothing has to be locked.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

part 'storage_files.dart';
part 'storage_state.dart';

/// A device whose files lie in the storage.
class StorageDevice {
  const StorageDevice({
    required this.id,
    required this.name,
    required this.isThis,
    this.lastSync,
  });

  final String id;

  /// Empty until a file of it was read.
  final String name;
  final bool isThis;

  /// When its newest file was written, by the storage's clock.
  final DateTime? lastSync;
}

/// A file that could not be taken in, told once.
class DamagedFile {
  const DamagedFile(this.device, {required this.newer});

  /// The name of the device that wrote it, empty when nothing says it.
  final String device;

  /// Written by a newer app than this one.
  final bool newer;
}

class StorageSync implements SyncTransport {
  StorageSync({
    required this.storage,
    required SyncStore store,
    required this.deviceId,
    required this.deviceName,
    int Function()? clock,
    this.packAfter = 32,
    this.packBytes = 4 * 1024 * 1024,
  }) : _store = _Noting(store) {
    _engine = SyncEngine(_store, clock: clock);
    _local = LocalSyncTransport(_engine);
  }

  static const folder = 'sync';

  final SyncStorage storage;

  /// 16 hex digits, this device's in every storage.
  final String deviceId;
  final String deviceName;

  /// A device with this many files, or this many bytes of them, puts one in
  /// their place that holds all it knows.
  final int packAfter;
  final int packBytes;

  final _Noting _store;
  late final SyncEngine _engine;
  late final LocalSyncTransport _local;

  /// The folder as the last look found it.
  var _files = <_File>[];

  /// Whether the last [fetch] found files of other devices not read before.
  var tookNew = false;

  /// What the last [fetch] could not take in for the first time.
  final damaged = <DamagedFile>[];

  /// This device's own engine, noting what the request changes in it.
  @override
  Future<Map<String, dynamic>> postSync(Map<String, dynamic> body) {
    _store.noting = true;
    try {
      // Applies before its first pause, so only this request is noted.
      return _local.postSync(body);
    } finally {
      _store.noting = false;
    }
  }

  /// Takes the other devices' files that are new into this device's engine,
  /// each after those its writer had seen.
  Future<void> fetch({
    void Function(int files)? onFound,
    void Function()? onRead,
  }) async {
    damaged.clear();
    await _look();
    final state = _readState();
    final pending = state.pending(_files);
    final found = pending.values.fold(0, (sum, files) => sum + files.length);
    tookNew = found > 0;
    onFound?.call(found);
    final read = <_File, _Content?>{};
    for (final files in pending.values) {
      for (final file in files) {
        try {
          final bytes = await storage.read('$folder/${file.name}');
          read[file] = _Content.decode(bytes);
        } on StorageRefused catch (refused) {
          // Packed away since the look: what took its place comes next time.
          if (refused.problem != StorageProblem.notFound) rethrow;
          read[file] = null;
        }
        onRead?.call();
      }
    }
    while (pending.values.any((files) => files.isNotEmpty)) {
      final heads = [for (final files in pending.values) ?files.firstOrNull];
      final next =
          heads.where((head) {
            final seen = read[head]?.seen ?? const <String, int>{};
            return seen.entries.every(
              (e) =>
                  e.key == deviceId ||
                  e.key == head.device ||
                  state.high(e.key) >= e.value ||
                  (pending[e.key]?.isEmpty ?? true),
            );
          }).firstOrNull ??
          // Two that each name the other: the older one.
          heads.reduce((a, b) => a.isBefore(b) ? a : b);
      pending[next.device]!.removeAt(0);
      _take(state, next, read[next]);
    }
    _saveNow(state);
  }

  void _take(_State state, _File file, _Content? content) {
    if (content == null) return;
    final device = state.device(file.device);
    var stamp = 0;
    var taken = content.problem == null;
    if (taken) {
      final since = state.seenBy(file.device, content.seen);
      try {
        for (final request in content.requests) {
          final response = _engine.handle({
            ...request,
            'since': since,
            'cursors': _nothingBack,
          });
          stamp = response['syncedAt'] as int;
        }
      } on SyncRequestInvalid {
        taken = false;
      }
    }
    if (content.name.isNotEmpty) device.name = content.name;
    if (!taken) {
      // Read again the next time: it may only have come across broken.
      device.broken.add(file.number);
      if (state.reported.add(file.name)) {
        damaged.add(DamagedFile(device.name, newer: content.newer));
      }
    } else {
      device.broken.remove(file.number);
      state.reported.remove(file.name);
      if (stamp > 0) state.note(file.device, file.number, stamp);
    }
    device.high = max(device.high, file.number);
    _saveNow(state);
  }

  /// Puts what this device sent its engine into a file of its own, and every
  /// file still waiting into the storage.
  Future<void> push() async {
    var state = _readState();
    // The storage was emptied, or another device took this one's files off.
    final lost = state.uploaded > 0 && !_files.any((f) => f.device == deviceId);
    final rows = _Rows(_store);
    final noted = _store.noted();
    for (final (entity, id) in noted) {
      rows.add(entity, id);
    }
    final requests = rows.requests();
    if (requests.isNotEmpty) {
      _store.transaction(() {
        _queue(state, _changes, requests);
        _store.clear(noted);
        _save(state);
      });
    }
    await _upload(state);
    state = _readState();
    final mine = _files.where((f) => f.device == deviceId && !f.partial);
    if (lost) {
      await _pack(state, _kept);
    } else if (mine.length >= packAfter ||
        mine.fold(0, (sum, f) => sum + f.size) >=
            max(packBytes, 3 * state.packSize)) {
      await _pack(state, _all);
    }
  }

  /// A file with no changes in it: the others look again, at the books too.
  Future<void> announce() async {
    await _look();
    _store.transaction(() {
      final state = _readState();
      _queue(state, _changes, const []);
      _save(state);
    });
    await _upload(_readState());
  }

  /// The names of the other devices whose files were read here, from [store]
  /// alone.
  static List<String> namesIn(SyncStore store) => [
    for (final device in _State.from(
      store.get(_stateRow, 0)?.data,
    ).devices.values)
      if (device.name.isNotEmpty) device.name,
  ];

  /// The devices whose files lie there.
  Future<List<StorageDevice>> devices() async {
    await _look();
    final state = _readState();
    final found = <String, DateTime?>{};
    for (final file in _files) {
      if (file.partial) continue;
      final at = found[file.device];
      final written = file.modified;
      found[file.device] =
          written != null && (at == null || written.isAfter(at)) ? written : at;
    }
    return [
      for (final MapEntry(key: id, value: at) in found.entries)
        StorageDevice(
          id: id,
          name: id == deviceId ? deviceName : state.devices[id]?.name ?? '',
          isThis: id == deviceId,
          lastSync: at,
        ),
    ]..sort(
      (a, b) =>
          a.isThis == b.isThis ? a.name.compareTo(b.name) : (a.isThis ? -1 : 1),
    );
  }

  /// Removes another device's files. What only they held stays: this device
  /// puts all it knows there first.
  Future<void> forget(String id) async {
    await fetch();
    await push();
    await _pack(_readState(), _kept);
    for (final file in _files.where((f) => f.device == id).toList()) {
      await storage.delete('$folder/${file.name}');
      _files.remove(file);
    }
    _saveNow(_readState()..devices.remove(id));
  }

  Future<void> _look() async {
    _files = [for (final file in await storage.list(folder)) ?_File.of(file)];
  }

  void _queue(_State state, String kind, List<Map<String, dynamic>> requests) {
    final listed = _files
        .where((f) => f.device == deviceId)
        .fold(0, (most, f) => max(most, f.number));
    final number = max(state.next, listed + 1);
    state.next = number + 1;
    final stamp = _store.get('meta', 0)?.receivedAt ?? 0;
    if (stamp > 0) state.note(deviceId, number, stamp);
    final bytes = _Content.encode(deviceName, {
      for (final MapEntry(:key, :value) in state.devices.entries)
        if (key != deviceId) key: value.high,
    }, requests);
    _store.put(
      StoredRow(
        entity: _queued,
        clientId: number,
        receivedAt: number,
        updatedAt: 0,
        naturalKey: kind,
        data: base64Encode(bytes),
      ),
    );
  }

  List<StoredRow> _waiting() =>
      _store.changes(entity: _queued, deleted: false, after: 0, limit: 1000);

  Future<void> _upload(_State state) async {
    for (final row in _waiting()) {
      final number = row.clientId;
      final name = _File.nameOf(deviceId, number, row.naturalKey!);
      final bytes = base64Decode(row.data!);
      // Under another name first, so no half of a file is ever read.
      await storage.write('$folder/$name.part', bytes);
      await storage.move('$folder/$name.part', '$folder/$name');
      _files.add(
        _File(name, deviceId, number, size: bytes.length, partial: false),
      );
      _store.transaction(() {
        _dequeue(number);
        state.uploaded = max(state.uploaded, number);
        state.device(deviceId).high = max(state.high(deviceId), number);
        _save(state);
      });
    }
  }

  void _dequeue(int number) => _store.put(
    StoredRow(entity: _queued, clientId: number, receivedAt: 0, updatedAt: 0),
  );

  /// One file with all this device knows, in place of its older ones.
  Future<void> _pack(_State state, String kind) async {
    final rows = _Rows(_store);
    var cursors = <String, String?>{};
    while (true) {
      final response = _engine.handle({'since': 0, 'cursors': cursors});
      rows.addResponse(response);
      if (response['hasMore'] != true) break;
      cursors = (response['cursors'] as Map).cast<String, String?>();
    }
    final requests = rows.requests();
    if (requests.isEmpty) return;
    late int number;
    _store.transaction(() {
      // What still waits is part of it.
      for (final row in _waiting()) {
        _dequeue(row.clientId);
      }
      _queue(state, kind, requests);
      number = state.next - 1;
      state.packSize = base64Decode(_store.get(_queued, number)!.data!).length;
      _save(state);
    });
    await _upload(state);
    final older = _files
        .where((f) => f.device == deviceId && f.number < number)
        .toList();
    for (final file in older) {
      await storage.delete('$folder/${file.name}');
      _files.remove(file);
    }
  }

  _State _readState() => _State.from(_store.get(_stateRow, 0)?.data);

  void _saveNow(_State state) => _store.transaction(() => _save(state));

  /// Inside a transaction.
  void _save(_State state) => _store.put(
    StoredRow(
      entity: _stateRow,
      clientId: 0,
      receivedAt: 0,
      updatedAt: 0,
      data: jsonEncode(state.toJson()),
    ),
  );

  /// Cursors past every change: a file is only taken in, nothing comes back.
  static final _nothingBack = {
    for (final entity in [...syncEntities, 'tombstones'])
      entity: '9007199254740991',
  };
}
