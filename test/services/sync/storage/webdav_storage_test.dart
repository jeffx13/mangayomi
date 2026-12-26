// The WebDAV client against a real server on this device.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/storage/webdav_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';

import 'webdav_server.dart';

WebDavStorage _client(
  String address, {
  String user = 'jo',
  String password = 'secret',
}) => WebDavStorage(
  address: WebDavStorage.parseAddress(address)!,
  user: user,
  password: password,
  client: IOClient(HttpClient()),
);

Matcher _refused(StorageProblem problem) =>
    throwsA(isA<StorageRefused>().having((e) => e.problem, 'problem', problem));

void main() {
  late WebDavServer server;

  setUp(() async => server = await WebDavServer.start());
  tearDown(() => server.close());

  test(
    'sends and fetches a file, lists folders below, and can be called off',
    () async {
      server
        ..signIn = ('jo', 'secret')
        ..digest = true;
      final dir = Directory.systemTemp.createTempSync('webdav');
      addTearDown(() => dir.deleteSync(recursive: true));
      final from = File('${dir.path}/from')
        ..writeAsBytesSync(List.filled(9000, 7));
      final storage = _client(server.address);
      await storage.prepare('sync');
      await storage.upload('Books/三体 全集/第一部.epub', from);
      await storage.upload('Books/loose.txt', from);
      expect(
        {for (final f in await storage.listAll('Books')) f.name: f.size},
        {'三体 全集/第一部.epub': 9000, 'loose.txt': 9000},
      );
      expect(await storage.listAll('nothing'), isEmpty);

      final to = File('${dir.path}/to');
      var last = 0;
      await storage.download(
        'Books/三体 全集/第一部.epub',
        to,
        onProgress: (got, total) => last = got,
      );
      expect((last, to.lengthSync()), (9000, 9000));
      await expectLater(
        storage.download('Books/loose.txt', to, cancel: Future.value()),
        throwsA(isA<StorageCancelled>()),
      );
      await expectLater(
        storage.download('Books/gone.txt', to),
        _refused(StorageProblem.notFound),
      );
    },
  );

  for (final (kind, digest, full) in [
    ('basic, paths as hrefs', false, false),
    ('digest, full addresses as hrefs', true, true),
  ]) {
    test('keeps files: $kind', () async {
      server
        ..signIn = ('jo', 'secret')
        ..digest = digest
        ..fullHrefs = full;
      final storage = _client(server.address);
      await storage.prepare('sync');
      expect(await storage.list('sync'), isEmpty);
      const name = 'a book 本.json';
      final bytes = utf8.encode('hello');
      await storage.write('sync/$name.part', bytes);
      await storage.move('sync/$name.part', 'sync/$name');
      // Folders on the way are made.
      await storage.write('Books/书 架/x', bytes);
      final listed = await storage.list('sync');
      expect(
        [for (final f in listed) (f.name, f.size, f.modified?.year)],
        [(name, 5, 2026)],
      );
      expect(await storage.read('sync/$name'), bytes);
      await storage.delete('sync/$name');
      await storage.delete('sync/$name');
      expect(await storage.list('sync'), isEmpty);
      expect(server.files.keys, contains('Tabiyomi/Books/书 架/x'));
      // Asked who it is once, then told with each request.
      expect(server.challenged, 1);
    });
  }

  test('says what is wrong', () async {
    server.signIn = ('jo', 'secret');
    await expectLater(
      _client(server.address, password: 'no').prepare('sync'),
      _refused(StorageProblem.signIn),
    );
    server.signIn = null;
    final storage = _client(server.address);
    await storage.prepare('sync');
    for (final (method, status, problem, act) in [
      ('PROPFIND', 403, StorageProblem.forbidden, () => storage.list('sync')),
      ('PROPFIND', 405, StorageProblem.notStorage, () => storage.list('sync')),
      ('PROPFIND', 200, StorageProblem.notStorage, () => storage.list('sync')),
      (
        'PUT',
        409,
        StorageProblem.conflict,
        () => storage.write('a', Uint8List(1)),
      ),
      (
        'PUT',
        423,
        StorageProblem.locked,
        () => storage.write('a', Uint8List(1)),
      ),
      ('PUT', 507, StorageProblem.full, () => storage.write('a', Uint8List(1))),
      ('GET', 500, StorageProblem.other, () => storage.read('sync/a')),
    ]) {
      server.faults
        ..clear()
        ..[method] = status;
      await expectLater(act(), _refused(problem), reason: '$method $status');
    }
    server.faults.clear();
    await expectLater(
      _client('${server.address}/nothing/here').prepare('sync'),
      _refused(StorageProblem.notFound),
    );
  });

  test('a certificate that is not trusted is said so', () async {
    final secure = await WebDavServer.start(secure: true);
    addTearDown(secure.close);
    await expectLater(
      _client(secure.address).prepare('sync'),
      _refused(StorageProblem.certificate),
    );
  });

  test('a server that is not there is unreachable', () async {
    final address = server.address;
    await server.close();
    await expectLater(
      _client(address).list('sync'),
      throwsA(isA<SyncHostUnreachable>()),
    );
  });

  test('an address without a scheme is https', () {
    expect(
      '${WebDavStorage.parseAddress(' cloud.example.org/remote dav/ ')}',
      'https://cloud.example.org/remote%20dav',
    );
    expect(WebDavStorage.parseAddress('ftp://x'), isNull);
    expect(WebDavStorage.parseAddress('not an address'), isNull);
  });
}
