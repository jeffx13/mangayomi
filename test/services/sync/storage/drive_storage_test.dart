// Google Drive against an invented one: the files of a sync and of books, the
// faults Google documents, and signing in.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/sync/storage/book_shelf.dart';
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/services/sync/storage/drive_storage.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'fake_drive.dart';

const _client = GoogleClient('123-abc.apps.googleusercontent.com', secret: 's');

Matcher _refused(StorageProblem problem) =>
    throwsA(isA<StorageRefused>().having((e) => e.problem, 'problem', problem));

void main() {
  late FakeDrive drive;
  late List<Duration> waited;
  late Directory dir;

  setUp(() {
    drive = FakeDrive();
    waited = [];
    dir = Directory.systemTemp.createTempSync('drive');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  DriveStorage storage() => DriveStorage(
    DriveTokens(_client, 'refresh', drive),
    drive,
    wait: (pause) async => waited.add(pause),
  );

  (StorageSync, MemorySyncStore) device(int number) {
    final store = MemorySyncStore();
    return (
      StorageSync(
        storage: storage(),
        store: store,
        deviceId: '$number' * 16,
        deviceName: 'device $number',
      ),
      store,
    );
  }

  Future<void> run(StorageSync sync, [Map<String, dynamic>? request]) async {
    await sync.fetch();
    await sync.postSync({'since': 0, ...?request});
    await sync.push();
  }

  Map<String, dynamic> add(String link) => {
    'manga': [
      {
        'clientId': 1,
        'source': 'Demo',
        'link': link,
        'lang': 'en',
        'itemType': 'MANGA',
        'name': link,
        'favorite': true,
        'updatedAt': 100,
      },
    ],
  };

  test('two devices sync through it, and a sync with nothing new is one '
      'request a page', () async {
    final (phone, _) = device(1);
    final (tablet, held) = device(2);
    await run(phone, add('/a'));
    await run(tablet);
    expect(
      held.changes(entity: 'manga', deleted: false, after: 0, limit: 9),
      hasLength(1),
    );
    expect(drive.paths.single, startsWith('Tabiyomi/sync/1111111111111111-'));
    drive.asked.clear();
    await run(phone);
    expect(drive.asked, ['GET /drive/v3/files']);
  });

  test('keeps files by path: pages, two folders of one name, replacing and '
      'deleting', () async {
    drive.pageSize = 2;
    final one = storage();
    await one.write('sync/a', utf8.encode('first'));
    // Another device made the folder at the same moment.
    final other = drive.add('Tabiyomi', null, folder: true);
    final sync = drive.add('sync', other.id, folder: true);
    drive.add('b', sync.id).bytes = utf8.encode('second');
    final two = storage();
    expect([for (final f in await two.list('sync')) f.name]..sort(), [
      'a',
      'b',
    ]);
    await two.write('sync/a', utf8.encode('changed'));
    await two.write('sync/c.part', utf8.encode('moved'));
    await two.move('sync/c.part', 'sync/b');
    expect(utf8.decode(await two.read('sync/b')), 'moved');
    expect(utf8.decode(await storage().read('sync/a')), 'changed');
    await two.delete('sync/b');
    await two.delete('sync/b');
    expect(drive.paths, ['Tabiyomi/sync/a']);
    await expectLater(two.read('sync/b'), _refused(StorageProblem.notFound));
  });

  test('books go up in one piece that is taken up where the line dropped, '
      'and come down', () async {
    final file = File('${dir.path}/book')..writeAsStringSync('0123456789');
    final shelf = BookShelf(storage(), MemorySyncStore());
    drive.dropAfter = 4;
    await shelf.putUp({'Dune/三体.epub': file});
    expect(drive.paths, ['Tabiyomi/Books/Dune/三体.epub']);
    final to = File('${dir.path}/there/三体.epub');
    final other = BookShelf(storage(), MemorySyncStore());
    await other.look();
    await other.fetch('Dune/三体.epub', to);
    expect(to.readAsStringSync(), '0123456789');

    file.writeAsStringSync('changed');
    await shelf.putUp({'Dune/三体.epub': file});
    expect(drive.paths, ['Tabiyomi/Books/Dune/三体.epub']);
    expect((await storage().listAll('Books')).single.size, 7);
  });

  test('signs in again when its token runs out, waits when asked to and '
      'says what is wrong', () async {
    final one = storage();
    await one.write('sync/a', utf8.encode('x'));
    drive.access = 'access-2';
    expect(await one.list('sync'), hasLength(1));

    drive.faults.addAll([(429, ''), (403, 'userRateLimitExceeded')]);
    expect(await one.list('sync'), hasLength(1));
    expect(waited, const [Duration(seconds: 1), Duration(seconds: 2)]);

    drive.faults.addAll(List.filled(4, (403, 'rateLimitExceeded')));
    await expectLater(one.list('sync'), _refused(StorageProblem.busy));
    drive.faults.add((403, 'storageQuotaExceeded'));
    await expectLater(one.list('sync'), _refused(StorageProblem.full));
    drive
      ..revoked = true
      ..access = 'access-3';
    await expectLater(one.list('sync'), _refused(StorageProblem.expired));
  });

  test('signing in comes back to this device with a code that only its own '
      'proof redeems', () async {
    Future<DriveTokens> sign({String? state}) => signInToGoogle(
      _client,
      httpClient: drive,
      bySheet: (_, _) async => null,
      open: (url) async {
        final asked = url.queryParameters;
        expect(asked['scope'], driveScope);
        expect(asked['code_challenge_method'], 'S256');
        drive.challenge = asked['code_challenge'];
        final back = Uri.parse(asked['redirect_uri']!).replace(
          queryParameters: {'code': 'c', 'state': state ?? asked['state']},
        );
        final client = HttpClient();
        unawaited(
          client.getUrl(back).then((r) => r.close()).whenComplete(client.close),
        );
        return true;
      },
      donePage: 'done',
    );
    final tokens = await sign();
    expect(tokens.refreshToken, 'refresh');
    expect(await DriveStorage(tokens, drive).account(), '42');
    await expectLater(
      sign(state: 'another'),
      _refused(StorageProblem.notSignedIn),
    );
    // An iOS client comes back by its reversed id.
    expect(
      const GoogleClient('123-abc.apps.googleusercontent.com').scheme,
      'com.googleusercontent.apps.123-abc',
    );
  });
}
