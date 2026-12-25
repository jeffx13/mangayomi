import 'dart:convert';
import 'dart:io';

import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi_sync_server/src/admin.dart';
import 'package:mangayomi_sync_server/src/admin_client.dart';
import 'package:mangayomi_sync_server/src/data_dir.dart';
import 'package:mangayomi_sync_server/src/database.dart';
import 'package:mangayomi_sync_server/src/native/api/host.dart';
import 'package:mangayomi_sync_server/src/native_library.dart';
import 'package:mangayomi_sync_server/src/sync_server.dart';
import 'package:test/test.dart';

import 'support/peer.dart';
import 'support/wait.dart';

void main() {
  late ServerDatabase database;
  late SyncServer server;
  late AdminServer admin;
  late AdminClient client;
  late Directory backups;

  setUpAll(() => loadNativeLibrary(packageRoot: Directory.current.path));

  setUp(() async {
    database = ServerDatabase.open(':memory:');
    backups = Directory.systemTemp.createTempSync('admin-backups-');
    server = await SyncServer.start(
      database: database,
      identity: await generateIdentity(),
      address: '127.0.0.1',
      port: 0,
      backups: BackupShelf(backups),
    );
    admin = await AdminServer.start(
      server: server,
      database: database,
      port: 0,
    );
    client = AdminClient(admin.access);
  });

  tearDown(() async {
    client.close();
    await admin.close();
    await server.stop();
    database.close();
    backups.deleteSync(recursive: true);
  });

  Future<int> raw(String path, {String? token, String? host}) async {
    final http = HttpClient();
    try {
      final request = await http.getUrl(admin.access.base.replace(path: path));
      if (token != null) request.headers.set('authorization', 'Bearer $token');
      if (host != null) request.headers.host = host;
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    } finally {
      http.close(force: true);
    }
  }

  test('the API wants the token', () async {
    expect(await raw('/api/status'), 401);
    expect(await raw('/api/status', token: 'nope'), 401);
    expect(await raw('/api/status', token: admin.access.token), 200);
  });

  test('another Host is turned away, against DNS rebinding', () async {
    expect(
      await raw('/api/status', token: admin.access.token, host: 'evil.example'),
      421,
    );
    expect(await raw('/', host: 'evil.example'), 421);
    expect(await raw('/'), 200);
  });

  test('pairing stays open as long as asked', () async {
    // As `pair --minutes` sends it: in the query, not in the path.
    final opened = await client.post(
      '/pairing',
      query: {'minutes': '7'},
    ) as Map<String, dynamic>;
    final left = DateTime.fromMillisecondsSinceEpoch(opened['expiresAt'] as int)
        .difference(DateTime.now());
    expect(left, greaterThan(const Duration(minutes: 6)));
    expect(left, lessThanOrEqualTo(const Duration(minutes: 7)));
  });

  test('a path with a query is refused before it is sent', () {
    expect(
      () => client.post('/pairing?minutes=7'),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('a device pairs through the API, then can be forgotten', () async {
    final opened = await client.post('/pairing') as Map<String, dynamic>;
    expect(opened['code'], matches(RegExp(r'^\w{4}-\w{4}-\w{4}$')));
    expect(await raw('/api/pairing/qr.svg', token: admin.access.token), 200);

    final phone = await TestPeer.create(
      server.port,
      server.identity.fingerprint,
    );
    addTearDown(phone.close);
    final pairing = phone.pair(opened['code'] as String, 'Phone');

    late Map<String, dynamic> status;
    await waitUntil(() async {
      status = await client.get('/status') as Map<String, dynamic>;
      return (status['pending'] as List).isNotEmpty;
    }, 'the phone to ask');
    final request = (status['pending'] as List).single as Map;
    expect(request['deviceName'], 'Phone');
    await client.post('/pairing/${request['id']}/accept');
    expect((await pairing).$1, 200);

    status = await client.get('/status') as Map<String, dynamic>;
    expect(status['pairing'], isNull, reason: 'the code was used');
    final device = (status['devices'] as List).single as Map;
    expect(device['name'], 'Phone');

    await client.delete('/devices/${device['fingerprint']}');
    expect(await client.get('/devices'), isEmpty);
    await expectLater(
      client.delete('/devices/${device['fingerprint']}'),
      throwsA(isA<AdminError>().having((e) => e.status, 'status', 404)),
    );
  });

  test('closing pairing refuses who is waiting', () async {
    final opened = await client.post('/pairing') as Map<String, dynamic>;
    final phone = await TestPeer.create(
      server.port,
      server.identity.fingerprint,
    );
    addTearDown(phone.close);
    final pairing = phone.pair(opened['code'] as String, 'Phone');
    await waitUntil(() => server.pending.isNotEmpty, 'the phone to ask');
    await client.delete('/pairing');
    expect((await pairing).$1, 403);
    expect(server.devices(), isEmpty);
  });

  test('backups are listed, and can be deleted', () async {
    final device = 'A' * 64;
    await server.backups!.handle(
      {
        'op': 'put',
        'name': 'a.backup',
        'size': 1,
        'sha256':
            'ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb',
        'madeAt': 1,
        'offset': 0,
        'data': 'YQ==',
      },
      device: device,
      deviceName: 'Phone',
    );
    final status = await client.get('/status') as Map<String, dynamic>;
    expect((status['backups'] as List).single['deviceName'], 'Phone');

    await client.delete('/backups/$device/a.backup');
    expect(await server.backups!.list(), isEmpty);
    expect(
      () => client.delete('/backups/$device/a.backup'),
      throwsA(isA<AdminError>()),
    );
  });

  test('the access file is readable by its owner only', () {
    final dir = Directory.systemTemp.createTempSync('mangayomi-server-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final dataDir = DataDir(dir.path);
    admin.access.write(dataDir);
    final read = AdminAccess.read(dataDir)!;
    expect(read.token, admin.access.token);
    if (!Platform.isWindows) {
      expect(File(dataDir.adminPath).statSync().modeString(), 'rw-------');
    }
    expect(jsonDecode(File(dataDir.adminPath).readAsStringSync()), isA<Map>());
  });
}
