import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  late BackupShelf shelf;
  final phone = 'A' * 64;
  final tablet = 'B' * 64;

  setUp(() {
    root = Directory.systemTemp.createTempSync('shelf');
    shelf = BackupShelf(root, maxBytes: 4 * BackupShelf.partBytes);
  });
  tearDown(() => root.deleteSync(recursive: true));

  Future<Map<String, Object?>> ask(String device, Map<String, Object?> what) =>
      shelf.handle(
        jsonDecode(jsonEncode(what)),
        device: device,
        deviceName: device == phone ? 'Phone' : 'Tablet',
      );

  List<int> bytes(int length, [int from = 0]) =>
      List.generate(length, (i) => (i + from) % 251);

  Map<String, Object?> offer(String name, List<int> file, int madeAt) => {
    'op': 'put',
    'name': name,
    'size': file.length,
    'sha256': sha256.convert(file).toString(),
    'madeAt': madeAt,
  };

  Map<String, Object?> part(
    Map<String, Object?> offer,
    List<int> file,
    int offset,
    int end,
  ) => {
    ...offer,
    'offset': offset,
    'data': base64Encode(file.sublist(offset, end)),
  };

  Future<void> send(String device, String name, List<int> file, int madeAt) =>
      ask(
        device,
        part(offer(name, file, madeAt), file, 0, file.length),
      ).then((answer) => expect(answer, {'done': true}));

  test('an upload goes on from where it broke off', () async {
    final file = bytes(3000);
    final offered = offer('a.backup', file, 1);
    expect(await ask(phone, offered), {'have': 0});
    expect(await ask(phone, part(offered, file, 0, 1000)), {'have': 1000});

    // Started again, as after a restart of either end.
    shelf = BackupShelf(root);
    expect(await ask(phone, offered), {'have': 1000});
    // A part sent twice, or out of place, is not taken again.
    expect(await ask(phone, part(offered, file, 0, 1000)), {'have': 1000});
    expect(await ask(phone, part(offered, file, 1000, 3000)), {'done': true});

    final kept = (await shelf.list()).single;
    expect((kept.deviceName, kept.size, kept.madeAt), ('Phone', 3000, 1));
    expect(await ask(phone, offered), {'done': true});
  });

  test('a file that is not what its hash says never counts', () async {
    final file = bytes(2000);
    final offered = offer('a.backup', file, 1);
    final other = bytes(2000, 7);

    expect(await ask(phone, part(offered, other, 0, 2000)), {
      'damaged': true,
      'have': 0,
    });
    expect(await shelf.list(), isEmpty);
    expect(await ask(phone, offered), {'have': 0});
  });

  test('each device keeps its newest five', () async {
    for (var i = 1; i <= 6; i++) {
      await send(phone, 'p$i.backup', bytes(100, i), i);
    }
    await send(tablet, 't1.backup', bytes(100), 1);

    final answer = await ask(tablet, {'op': 'list'});
    final files = (answer['files'] as List).cast<Map>();
    expect(
      [for (final f in files) f['name']],
      [
        'p6.backup',
        'p5.backup',
        'p4.backup',
        'p3.backup',
        'p2.backup',
        't1.backup',
      ],
    );
    expect(
      [
        for (final f in files)
          if (f['yours'] == true) f['name'],
      ],
      ['t1.backup'],
    );
    expect(File('${root.path}/$phone/p1.backup').existsSync(), isFalse);

    // From a device whose clock went back: the oldest of the others goes.
    await send(phone, 'p0.backup', bytes(100), 0);
    expect(
      [
        for (final kept in await shelf.list())
          if (kept.device == phone) kept.name,
      ],
      ['p6.backup', 'p5.backup', 'p4.backup', 'p3.backup', 'p0.backup'],
    );
  });

  test('a half-sent backup gives way to a newer one', () async {
    final old = bytes(3000);
    await ask(phone, part(offer('a.backup', old, 1), old, 0, 1000));
    await ask(phone, offer('b.backup', bytes(3000, 3), 2));

    expect(
      Directory('${root.path}/$phone').listSync().where(
        (f) => f.path.endsWith('.part') && File(f.path).lengthSync() > 0,
      ),
      isEmpty,
    );
  });

  test('what would fill the disk or leave its folder is turned down', () async {
    final big = offer('a.backup', bytes(10), 1)
      ..['size'] = 5 * BackupShelf.partBytes;
    expect(await ask(phone, big), {'tooLarge': 4 * BackupShelf.partBytes});

    for (final name in ['../a.backup', 'a/b.backup', r'a\b.backup', 'a.txt']) {
      expect(
        () => ask(phone, offer(name, bytes(10), 1)),
        throwsA(isA<SyncRequestInvalid>()),
        reason: name,
      );
    }
    expect(
      () => ask(phone, {
        'op': 'get',
        'device': '..',
        'name': 'a.backup',
        'offset': 0,
      }),
      throwsA(isA<SyncRequestInvalid>()),
    );
    // More than the file says it holds.
    final offered = offer('a.backup', bytes(10), 1);
    expect(await ask(phone, part(offered, bytes(20), 0, 20)), {'have': 0});
  });

  test('a kept backup is read back in parts, and can be deleted', () async {
    final file = bytes(BackupShelf.partBytes + 500);
    final offered = offer('a.backup', file, 1);
    await ask(phone, part(offered, file, 0, BackupShelf.partBytes));
    await ask(phone, part(offered, file, BackupShelf.partBytes, file.length));

    final read = <int>[];
    while (read.length < file.length) {
      final answer = await ask(tablet, {
        'op': 'get',
        'device': phone,
        'name': 'a.backup',
        'offset': read.length,
      });
      expect(answer['size'], file.length);
      read.addAll(base64Decode(answer['data'] as String));
    }
    expect(read, file);

    expect(await shelf.delete(phone, 'a.backup'), isTrue);
    expect(await shelf.list(), isEmpty);
    expect(Directory('${root.path}/$phone').existsSync(), isFalse);
    expect(
      await ask(tablet, {
        'op': 'get',
        'device': phone,
        'name': 'a.backup',
        'offset': 0,
      }),
      {'missing': true},
    );
  });
}
