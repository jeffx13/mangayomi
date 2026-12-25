import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi_sync_server/src/database.dart';
import 'package:mangayomi_sync_server/src/native/api/host.dart';
import 'package:mangayomi_sync_server/src/native_library.dart';
import 'package:mangayomi_sync_server/src/sync_server.dart';
import 'package:test/test.dart';

import 'support/peer.dart';
import 'support/wait.dart';

/// The status, or -1 when the server would not even complete the handshake.
Future<int> statusOrRefused(Future<(int, String)> request) async {
  try {
    return (await request).$1;
  } on IOException {
    return -1;
  }
}

void main() {
  late ServerDatabase database;
  late SyncServer server;
  final peers = <TestPeer>[];
  late Directory backupsDir;

  setUpAll(() => loadNativeLibrary(packageRoot: Directory.current.path));

  setUp(() async {
    database = ServerDatabase.open(':memory:');
    backupsDir = Directory.systemTemp.createTempSync('server-backups-');
    server = await SyncServer.start(
      database: database,
      identity: await generateIdentity(),
      address: '127.0.0.1',
      port: 0,
      backups: BackupShelf(backupsDir),
    );
  });

  tearDown(() async {
    for (final peer in peers) {
      peer.close();
    }
    peers.clear();
    await server.stop();
    database.close();
    backupsDir.deleteSync(recursive: true);
  });

  Future<PairingRequested> requested() async =>
      await server.events.firstWhere((e) => e is PairingRequested)
          as PairingRequested;

  Future<TestPeer> peer() async {
    final peer = await TestPeer.create(
      server.port,
      server.identity.fingerprint,
    );
    peers.add(peer);
    return peer;
  }

  /// Accepts [id] and returns once the server has taken the device down.
  Future<void> acceptLate(String id) async {
    final taken = server.events.firstWhere((e) => e is DevicePaired);
    server.answer(id, accept: true);
    await taken.timeout(const Duration(seconds: 10));
  }

  /// Pairs a new device, accepting it as soon as it asks.
  Future<TestPeer> paired(String name) async {
    final invite = await server.openPairing();
    final device = await peer();
    final accepted = requested().then(
      (event) => server.answer(event.pairing.id, accept: true),
    );
    final (status, _) = await device.pair(invite.code, name);
    expect(status, 200);
    expect(await accepted, isTrue);
    return device;
  }

  Map<String, Object?> category(int id, String name, int updatedAt) => {
    'clientId': id,
    'name': name,
    'forItemType': 'MANGA',
    'updatedAt': updatedAt,
  };

  test('a device that is not paired cannot sync', () async {
    final stranger = await peer();
    await expectLater(stranger.sync({'since': 0}), throwsA(anything));
  });

  test('a paired device syncs, and another sees its changes', () async {
    final phone = await paired('Phone');
    final tablet = await paired('Tablet');
    expect([for (final d in server.devices()) d.name], ['Phone', 'Tablet']);

    final (status, _) = await phone.sync({
      'categories': [category(1, 'Reading', 10)],
    });
    expect(status, 200);

    final (_, body) = await tablet.sync({'since': 0});
    final response = jsonDecode(body) as Map<String, dynamic>;
    expect((response['categories'] as List).single['name'], 'Reading');
    expect(database.devices().first.lastSyncAt, isNotNull);
  });

  test('a status check does not count as a sync', () async {
    final phone = await paired('Phone');
    final (status, body) = await phone.sync({'since': 0, 'probe': true});
    expect((status, body), (200, '{}'));
    expect(database.devices().single.lastSyncAt, isNull);
  });

  test("a paired device's backup is kept under its name", () async {
    final phone = await paired('Phone');
    final file = utf8.encode('a backup');
    final (status, body) = await phone.sync(
      backupRequest({
        'op': 'put',
        'name': 'a.backup',
        'size': file.length,
        'sha256': sha256.convert(file).toString(),
        'madeAt': 1,
        'offset': 0,
        'data': base64Encode(file),
      }),
    );
    expect(status, 200);
    expect(jsonDecode(body), {
      'backup': {'done': true},
    });
    final kept = (await server.backups!.list()).single;
    expect(kept.deviceName, 'Phone');
    expect(kept.device, phone.identity.fingerprint);
  });

  test('a refused pairing leaves the device out', () async {
    final invite = await server.openPairing();
    final device = await peer();
    unawaited(
      requested().then(
        (event) => server.answer(event.pairing.id, accept: false),
      ),
    );
    final (status, _) = await device.pair(invite.code, 'Unknown');
    expect(status, 403);
    expect(server.devices(), isEmpty);
  });

  test('a device that hung up before the answer is not kept', () async {
    final invite = await server.openPairing();
    final device = await peer();
    final asked = requested();
    unawaited(statusOrRefused(device.pair(invite.code, 'Gone')));
    final pairing = (await asked).pairing;
    device.close();
    // Nothing here tells when the host has seen the socket close.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await acceptLate(pairing.id);
    await waitUntil(() => server.devices().isEmpty, 'the device to go');
  });

  test(
    'a paired device that hangs up while pairing again stays paired',
    () async {
      final phone = await paired('Phone');
      final before = server.devices().single;
      final invite = await server.openPairing();
      final again = TestPeer(
        phone.identity,
        server.port,
        phone.serverFingerprint,
      );
      peers.add(again);
      final asked = requested();
      unawaited(statusOrRefused(again.pair(invite.code, 'Renamed')));
      final pairing = (await asked).pairing;
      again.close();
      // Nothing here tells when the host has seen the socket close.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await acceptLate(pairing.id);
      await waitUntil(
        () => server.devices().single.name == 'Phone',
        'the earlier pairing to be back',
      );
      expect(server.devices().single.pairedAt, before.pairedAt);
    },
  );

  test('a wrong code does not pair', () async {
    await server.openPairing();
    final device = await peer();
    final (status, _) = await device.pair('AAAA-AAAA-AAAA', 'Guess');
    expect(status, 401);
    expect(server.pending, isEmpty);
  });

  test('five wrong codes close pairing, and the invite goes too', () async {
    final invite = await server.openPairing();
    final device = await peer();
    for (var i = 0; i < 5; i++) {
      expect((await device.pair('AAAA-AAAA-AAAA', 'Guess')).$1, 401);
    }
    await waitUntil(() => server.invite == null, 'the invite to go');
    // The host's own word of it is no device asking.
    expect(server.pending, isEmpty);
    expect(
      await statusOrRefused(device.pair(invite.code, 'Guess')),
      isNot(200),
    );
  });

  test('a code pairs one device only', () async {
    final invite = await server.openPairing();
    final first = await peer();
    unawaited(
      requested().then(
        (event) => server.answer(event.pairing.id, accept: true),
      ),
    );
    expect((await first.pair(invite.code, 'First')).$1, 200);
    final second = await peer();
    // Turned away at the handshake or with a status: either way, out.
    expect(
      await statusOrRefused(second.pair(invite.code, 'Second')),
      isNot(200),
    );
    expect(server.devices().single.name, 'First');
  });

  test('the invite is gone while a request waits for an answer', () async {
    final invite = await server.openPairing();
    final device = await peer();
    final asked = requested();
    final pairing = device.pair(invite.code, 'Phone');
    final event = await asked;
    expect(server.invite, isNull);
    server.answer(event.pairing.id, accept: false);
    expect((await pairing).$1, 403);
  });

  test('a forgotten device is cut off at once', () async {
    final phone = await paired('Phone');
    expect((await phone.sync({'since': 0})).$1, 200);
    expect(server.forget(phone.identity.fingerprint), isTrue);
    expect(await statusOrRefused(phone.sync({'since': 0})), anyOf(403, -1));
  });

  test(
    'a device removed from the database by another process is refused',
    () async {
      final phone = await paired('Phone');
      database.removeDevice(phone.identity.fingerprint);
      expect((await phone.sync({'since': 0})).$1, 403);
    },
  );

  test('an invalid request is refused with the reason', () async {
    final phone = await paired('Phone');
    final (status, body) = await phone.sync({
      'categories': [category(0, 'Bad', 1)],
    });
    expect(status, 400);
    expect(jsonDecode(body)['error'], isA<String>());
  });

  test('devices paired before a restart still sync', () async {
    final dir = Directory.systemTemp.createTempSync('mangayomi-server-');
    await server.stop();
    database.close();

    final identity = await generateIdentity();
    try {
      database = ServerDatabase.open('${dir.path}/sync.db');
      server = await SyncServer.start(
        database: database,
        identity: identity,
        address: '127.0.0.1',
        port: 0,
      );
      final phone = await paired('Phone');
      await server.stop();
      database.close();

      database = ServerDatabase.open('${dir.path}/sync.db');
      server = await SyncServer.start(
        database: database,
        identity: identity,
        address: '127.0.0.1',
        port: 0,
      );
      final again = TestPeer(phone.identity, server.port, identity.fingerprint);
      peers.add(again);
      expect((await again.sync({'since': 0})).$1, 200);
    } finally {
      // Windows won't delete an open database: close it, and leave tearDown
      // another.
      for (final peer in peers) {
        peer.close();
      }
      peers.clear();
      await server.stop();
      database.close();
      dir.deleteSync(recursive: true);
      database = ServerDatabase.open(':memory:');
      server = await SyncServer.start(
        database: database,
        identity: identity,
        address: '127.0.0.1',
        port: 0,
      );
    }
  });
}
