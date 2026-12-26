// The files of a storage: what goes into them, packing, faults. The rows are
// sync requests made by hand.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'memory_storage.dart';

/// A device with an engine and no library: it holds what its engine does.
class _Device {
  _Device(this.storage, int number, {int packAfter = 32}) {
    sync = StorageSync(
      storage: storage,
      store: store,
      deviceId: '$number' * 16,
      deviceName: 'device $number',
      packAfter: packAfter,
    );
  }

  final MemoryStorage storage;
  final store = MemorySyncStore();
  late final StorageSync sync;
  var _since = 0;

  /// Looks, sends [request] to the own engine, and puts it into the storage:
  /// what the engine then answers.
  Future<Map<String, dynamic>> run([Map<String, dynamic>? request]) async {
    await sync.fetch();
    final response = await sync.postSync({'since': _since, ...?request});
    await sync.push();
    _since = response['syncedAt'] as int;
    return response;
  }

  /// The live titles of this device's engine, by link.
  Map<String, bool> titles() => {
    for (final row in store.changes(
      entity: 'manga',
      deleted: false,
      after: 0,
      limit: 100,
    ))
      (jsonDecode(row.data!) as Map)['link'] as String:
          (jsonDecode(row.data!) as Map)['favorite'] == true,
  };
}

Map<String, dynamic> _title(int id, String link, {int at = 100}) => {
  'clientId': id,
  'source': 'Demo',
  'link': link,
  'lang': 'en',
  'itemType': 'MANGA',
  'name': link,
  'favorite': true,
  'updatedAt': at,
};

Map<String, dynamic> _add(int id, String link, {int at = 100}) => {
  'manga': [_title(id, link, at: at)],
};

void main() {
  late MemoryStorage storage;

  setUp(() => storage = MemoryStorage());

  test('a sync with nothing new costs one request', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    await phone.run(_add(1, '/a'));
    await tablet.run();
    await phone.run();
    for (final device in [phone, tablet]) {
      storage.asked.clear();
      // Sent again, as a device does with what it changed lately.
      await device.run(device == phone ? _add(1, '/a') : null);
      expect(storage.asked, ['list sync']);
    }
  });

  test('a device set up anew after it was forgotten is read again', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    final laptop = _Device(storage, 3);
    for (var i = 1; i <= 3; i++) {
      await laptop.run(_add(i, '/$i'));
    }
    await phone.run();
    await tablet.run();
    await phone.sync.forget('3' * 16);
    // It kept nothing and the storage has nothing of it: it counts from one.
    await _Device(storage, 3).run(_add(9, '/new'));
    await tablet.run();
    expect(tablet.titles().keys, contains('/new'));
  });

  test('an announcement makes the others look again, once', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    await phone.run(_add(1, '/a'));
    await tablet.run();
    await tablet.run();
    expect(tablet.sync.tookNew, isFalse);
    await phone.sync.announce();
    await tablet.run();
    expect(tablet.sync.tookNew, isTrue);
    await tablet.run();
    expect(tablet.sync.tookNew, isFalse);
    expect(tablet.titles().keys, ['/a']);
  });

  test('a half file is never read, and a failed upload goes with the next '
      'sync', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    storage.full = true;
    await expectLater(phone.run(_add(1, '/a')), throwsA(isA<StorageRefused>()));
    expect(storage.names, isEmpty);
    storage.files['sync/${'1' * 16}-00000009-changes.json.gz.part'] =
        Uint8List.fromList([1, 2, 3]);
    await tablet.run();
    expect(tablet.titles(), isEmpty);

    storage.full = false;
    await phone.run();
    await tablet.run();
    expect(tablet.titles().keys, ['/a']);
    // Written under another name, then moved.
    expect(storage.asked.where((a) => a.startsWith('move')), hasLength(1));
  });

  test('a damaged file is told once, holds up nothing and is read once it is '
      'whole', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    final pc = _Device(storage, 3);
    await phone.run(_add(1, '/a'));
    final path = storage.files.keys.single;
    final whole = storage.files[path]!;
    storage.files[path] = Uint8List.fromList(whole.sublist(0, 20));
    await pc.run(_add(3, '/c'));
    expect(pc.sync.damaged.map((d) => d.device), ['']);
    await phone.run(_add(2, '/b'));

    await tablet.run();
    expect(tablet.titles().keys, unorderedEquals(['/b', '/c']));
    expect(tablet.sync.damaged, hasLength(1));
    await tablet.run();
    expect(tablet.sync.damaged, isEmpty);

    storage.files[path] = whole;
    await tablet.run();
    expect(tablet.titles().keys, unorderedEquals(['/a', '/b', '/c']));
  });

  test('a file of a newer app is told as such', () async {
    storage.files['sync/${'1' * 16}-00000001-changes.json.gz'] =
        Uint8List.fromList(
          gzip.encode(utf8.encode('{"version": 2, "device": "PC"}')),
        );
    final tablet = _Device(storage, 2);
    await tablet.run();
    expect(
      [for (final d in tablet.sync.damaged) (d.device, d.newer)],
      [('PC', true)],
    );
  });

  test(
    'many files become one, which a device that missed them reads',
    () async {
      final phone = _Device(storage, 1, packAfter: 4);
      final tablet = _Device(storage, 2);
      final other = _Device(storage, 3);
      await other.run(_add(9, '/theirs'));
      await phone.run(_add(1, '/a'));
      await tablet.run();
      await phone.run(_add(2, '/b'));
      await phone.run({
        'deleted': {
          'manga': [1],
        },
      });
      await phone.run(_add(3, '/c'));
      final mine = storage.names.where((n) => n.startsWith('1' * 16));
      expect(mine, [endsWith('-all.json.gz')]);

      // Read the first file only: the rest comes from the one that holds all.
      await tablet.run();
      expect(tablet.titles().keys, unorderedEquals(['/b', '/c', '/theirs']));

      final fresh = _Device(storage, 4);
      await fresh.run();
      expect(fresh.titles().keys, unorderedEquals(['/b', '/c', '/theirs']));
    },
  );

  test('a title deleted and restored with its id is back everywhere', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    await phone.run(_add(1, '/a'));
    await tablet.run();
    await phone.run({
      'deleted': {
        'manga': [1],
      },
    });
    await tablet.run();
    expect(tablet.titles(), isEmpty);
    // Restored from a backup, with the date it had.
    await phone.run(_add(1, '/a'));
    await tablet.run();
    expect(tablet.titles().keys, ['/a']);
  });

  test('forgetting a device removes its files and keeps what they '
      'brought', () async {
    final phone = _Device(storage, 1);
    final tablet = _Device(storage, 2);
    await phone.run(_add(1, '/a'));
    await tablet.run();
    expect((await tablet.sync.devices()).map((d) => d.name), ['device 1']);
    await tablet.sync.forget('1' * 16);
    expect(storage.names.where((n) => n.startsWith('1' * 16)), isEmpty);
    final fresh = _Device(storage, 3);
    await fresh.run();
    expect(fresh.titles().keys, ['/a']);

    // The forgotten one finds its files gone and puts all it knows back.
    await phone.run();
    expect(storage.names.where((n) => n.startsWith('1' * 16)), isNotEmpty);
  });
}
