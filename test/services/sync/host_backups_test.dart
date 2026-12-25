// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync/host_backups.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

/// Devices with automatic backups of their own that copy them to one host.
void main() {
  late Directory directory;
  late BackupShelf shelf;
  late List<_Device> devices;
  var connection = 'wifi';

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (_) async => [connection],
        );
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('host_backups');
    PathProviderPlatform.instance = _Paths(directory.path);
    shelf = BackupShelf(Directory(p.join(directory.path, 'host')));
    devices = [];
    connection = 'wifi';
  });

  tearDown(() async {
    for (final device in devices) {
      device.container.dispose();
      await device.db.close(deleteFromDisk: true);
    }
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Future<_Device> device(String name) async {
    final db = await Isar.open(
      [SettingsSchema, SyncPreferenceSchema],
      directory: directory.path,
      name: 'device_${directory.path.hashCode}_${devices.length}',
    );
    final folder = Directory(p.join(directory.path, name))..createSync();
    db.writeTxnSync(() {
      db.settings.putSync(Settings()..autoBackupLocation = folder.path);
      db.syncPreferences.putSync(
        SyncPreference(syncId: 1, server: 'https://10.0.0.2:53319')
          ..hostFingerprint = 'F' * 64,
      );
    });
    final added = _Device(
      name,
      '${devices.length + 1}' * 64,
      db,
      ProviderContainer(),
      folder,
    );
    devices.add(added);
    return added;
  }

  test('each device keeps its newest automatic backup on the host', () async {
    final phone = await device('Phone');
    phone.backup('tabiyomi_auto_2026-01-01_10_00_00.000', 10);
    final newest = phone.backup('tabiyomi_auto_2026-01-02_10_00_00.000', 20);
    // Made by hand: not one to send.
    phone.backup('tabiyomi_2026-01-03_10_00_00.000', 30);
    final tablet = await device('Tablet');
    tablet.backup('mangayomi_auto_2025-12-30_10_00_00.000', 40);
    final host = _Host(shelf);

    await phone.copy(host);
    await tablet.copy(host);

    expect(
      [for (final kept in await shelf.list()) (kept.deviceName, kept.name)]
        ..sort((a, b) => a.$1.compareTo(b.$1)),
      [
        ('Phone', p.basename(newest.path)),
        ('Tablet', 'mangayomi_auto_2025-12-30_10_00_00.000.backup'),
      ],
    );
    expect(phone.prefs.backupCopiedSize, 20);
    expect(phone.prefs.backupCopiedAt, isNotNull);

    final asked = host.requests;
    await phone.copy(host);
    expect(host.requests, asked);
  });

  test('a broken transfer is carried on by the next sync', () async {
    final phone = await device('Phone');
    final file = phone.backup(
      'tabiyomi_auto_2026-01-01_10_00_00.000',
      2 * BackupShelf.partBytes + 100,
    );
    final host = _Host(shelf, breaksAt: 3);

    await phone.copy(host);
    expect(await shelf.list(), isEmpty);
    expect(phone.prefs.copiedBackup, isNull);

    host.offsets.clear();
    await phone.copy(host);

    expect(host.offsets, [BackupShelf.partBytes, 2 * BackupShelf.partBytes]);
    final kept = (await shelf.list()).single;
    expect(
      File(p.join(shelf.root.path, phone.fingerprint, kept.name))
          .readAsBytesSync(),
      file.readAsBytesSync(),
    );
    expect(phone.prefs.copiedBackup, kept.name);
  });

  test('a host too old for backups is asked again for the next one', () async {
    final phone = await device('Phone');
    phone.backup('tabiyomi_auto_2026-01-01_10_00_00.000', 10);
    // What a host from before backups does with the request: it syncs it.
    final old = _Host.old();

    await phone.copy(old);
    expect(phone.prefs.hostKeepsNoBackups, isTrue);
    expect(phone.prefs.backupCopiedAt, isNull);
    await phone.copy(old);
    expect(old.requests, 1);

    phone.backup('tabiyomi_auto_2026-01-02_10_00_00.000', 10);
    final updated = _Host(shelf);
    await phone.copy(updated);
    expect(phone.prefs.hostKeepsNoBackups, isFalse);
    expect(await shelf.list(), hasLength(1));
  });

  test('a backup too large for the host is offered once', () async {
    final phone = await device('Phone');
    phone.backup('tabiyomi_auto_2026-01-01_10_00_00.000', 200);
    final host = _Host(BackupShelf(shelf.root, maxBytes: 100));

    await phone.copy(host);
    expect(phone.prefs.backupLimit, 100);
    final asked = host.requests;
    await phone.copy(host);
    expect(host.requests, asked);
  });

  test('a new device fetches another one\'s backup, through a break', () async {
    final phone = await device('Phone');
    final file = phone.backup(
      'tabiyomi_auto_2026-01-01_10_00_00.000',
      2 * BackupShelf.partBytes + 100,
    );
    await phone.copy(_Host(shelf));
    final tablet = await device('Tablet');
    final host = _Host(shelf)..device = tablet;

    final (:backup, :yours) = (await listHostBackups(host.post))!.single;
    expect(
      (backup.deviceName, backup.size, yours),
      ('Phone', file.lengthSync(), false),
    );

    final into = Directory(p.join(directory.path, 'fetched'));
    host.breaksAt = host.requests + 3;
    await expectLater(
      downloadHostBackup(host.post, backup, into),
      throwsA(isA<SocketException>()),
    );

    host.offsets.clear();
    final fetched = await downloadHostBackup(host.post, backup, into);
    expect(host.offsets, [2 * BackupShelf.partBytes]);
    expect(fetched!.readAsBytesSync(), file.readAsBytesSync());
    expect(into.listSync().map((f) => p.basename(f.path)), [backup.name]);
  });

  test('a download that does not add up is thrown away', () async {
    final phone = await device('Phone');
    phone.backup('tabiyomi_auto_2026-01-01_10_00_00.000', 100);
    final host = _Host(shelf);
    await phone.copy(host);
    final backup = (await shelf.list()).single;
    File(p.join(shelf.root.path, phone.fingerprint, backup.name))
        .writeAsBytesSync(List.filled(100, 1));
    final into = Directory(p.join(directory.path, 'fetched'));

    await expectLater(
      downloadHostBackup(host.post, backup, into),
      throwsA(isA<FormatException>()),
    );
    expect(into.listSync(), isEmpty);

    await shelf.delete(phone.fingerprint, backup.name);
    await expectLater(
      downloadHostBackup(host.post, backup, into),
      throwsA(isA<BackupGone>()),
    );
  });

  test('held back on cellular and when switched off', () async {
    final phone = await device('Phone');
    phone.backup('tabiyomi_auto_2026-01-01_10_00_00.000', 10);
    phone.db.writeTxnSync(
      () => phone.db.settings.putSync(
        phone.db.settings.getSync(227)!..downloadOnlyOnWifi = true,
      ),
    );
    final host = _Host(shelf);

    connection = 'mobile';
    await phone.copy(host);
    expect(host.requests, 0);

    connection = 'wifi';
    phone.notifier.setCopyBackups(false);
    await pumpEventQueue();
    await phone.copy(host);
    expect(host.requests, 0);

    phone.notifier.setCopyBackups(true);
    await pumpEventQueue();
    await phone.copy(host);
    expect(await shelf.list(), hasLength(1));
  });
}

/// A host as the sync transport reaches it: the request and its answer pass
/// through JSON, and the connection may break.
class _Host {
  _Host(this.shelf, {this.breaksAt}) : engine = null;
  _Host.old()
    : shelf = null,
      breaksAt = null,
      engine = SyncEngine(MemorySyncStore());

  final BackupShelf? shelf;
  final SyncEngine? engine;

  /// The request that does not get through, counted from 1, once.
  int? breaksAt;
  int requests = 0;

  /// Where each part that arrived started.
  final offsets = <int>[];

  _Device? device;

  Future<Map<String, dynamic>> post(Map<String, dynamic> body) async {
    requests++;
    if (requests == breaksAt) {
      breaksAt = null;
      throw const SocketException('gone');
    }
    final shelf = this.shelf;
    if (shelf == null) return LocalSyncTransport(engine!).postSync(body);
    final request = jsonDecode(jsonEncode(body))['backup'] as Map;
    if (request['offset'] case final int offset) offsets.add(offset);
    return jsonDecode(
      jsonEncode({
        'backup': await shelf.handle(
          request,
          device: device!.fingerprint,
          deviceName: device!.name,
        ),
      }),
    ) as Map<String, dynamic>;
  }
}

/// Reads the ref a copy takes.
final _copy = FutureProvider.family<void, _Host>(
  (ref, host) => copyBackupToHost(ref, host.post),
);

class _Device {
  _Device(this.name, this.fingerprint, this.db, this.container, this.folder);

  final String name;
  final String fingerprint;
  final Isar db;
  final ProviderContainer container;
  final Directory folder;

  File backup(String stem, int size) =>
      File(p.join(folder.path, '$stem.backup'))
        ..writeAsBytesSync(List.generate(size, (i) => (i + size) % 251));

  Future<void> copy(_Host host) {
    isar = db;
    host.device = this;
    container.invalidate(_copy(host));
    return container.read(_copy(host).future);
  }

  Synching get notifier {
    isar = db;
    return container.read(synchingProvider(syncId: 1).notifier);
  }

  SyncPreference get prefs => db.syncPreferences.getSync(1)!;
}
