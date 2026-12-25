// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync/host_backups.dart';
import 'package:mangayomi/services/sync_host/peer_pairing.dart';
import 'package:mangayomi/services/sync_host/sync_host_service.dart';
import 'package:mangayomi/services/sync_host/sync_secrets.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../support/pump_until.dart';
import '../support/test_db.dart';
import '../support/test_paths.dart';

class _MemoryStore implements SecretStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

/// Needs the crate built for this machine (`cargo build --lib` in rust/);
/// skipped without it.
void main() {
  final library = File(switch (Platform.operatingSystem) {
    'macos' => 'rust/target/debug/librust_lib_mangayomi.dylib',
    'linux' => 'rust/target/debug/librust_lib_mangayomi.so',
    _ => 'rust/target/debug/rust_lib_mangayomi.dll',
  });
  final skip = library.existsSync()
      ? null
      : 'Build the Rust crate first: cargo build --lib in rust/';

  setUpAll(() async {
    if (skip != null) return;
    TestWidgetsFlutterBinding.ensureInitialized();
    await RustLib.init(
      externalLibrary: ExternalLibrary.open(library.absolute.path),
    );
  });

  test('a sync with a paired host copies the newest backup to it', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final dir = testFolder();
    addTearDown(() => dir.deleteSync(recursive: true));
    PathProviderPlatform.instance = _Paths(dir.path);

    final shelf = BackupShelf(Directory('${dir.path}/host'));
    final kept = Completer<void>();
    final host = await SyncHostService.start(
      engine: SyncEngine(MemorySyncStore()),
      // Port 0: any free one, never the real default.
      secrets: SyncSecrets(_MemoryStore()..values['sync_host_port'] = '0'),
      approve: (_) async => true,
      backups: shelf,
      onBackupsChanged: kept.complete,
    );
    addTearDown(host.stop);

    final db = await openTestDb();
    addTearDown(() => db.close(deleteFromDisk: true));
    final folder = Directory('${dir.path}/backups')..createSync();
    final backup = File(
      '${folder.path}/tabiyomi_auto_2026-01-01_10_00_00.000.backup',
    )..writeAsBytesSync(List.generate(3 << 20, (i) => i % 251));
    isar = db;
    db.writeTxnSync(
      () => db.settings.putSync(Settings()..autoBackupLocation = folder.path),
    );

    final invite = await host.openPairing();
    final loopback = PairingInvite(
      addresses: ['https://127.0.0.1:${host.port}'],
      fingerprint: invite.fingerprint,
      code: invite.code,
    );
    final paired = await pairWithHost(loopback, deviceName: 'Phone');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final prefs = container.read(synchingProvider(syncId: 1).notifier);
    await prefs.useHost(paired.server!, invite.fingerprint);
    prefs.setSyncOn(true);
    await pumpEventQueue();

    final sync = container.read(syncServerProvider(syncId: 1).notifier);
    expect(await sync.startSync(null, true), isTrue);
    await kept.future;

    final copy = (await shelf.list()).single;
    expect(copy.deviceName, 'Phone');
    expect(
      File('${shelf.root.path}/${copy.device}/${copy.name}').readAsBytesSync(),
      backup.readAsBytesSync(),
    );
    await waitUntil(
      () => db.syncPreferences.getSync(1)!.copiedBackup != null,
      what: 'the copy to be noted',
    );

    final post = (await hostTransport(
      db.syncPreferences.getSync(1)!,
      timeoutSeconds: 10,
    )).postSync;
    final (backup: listed, :yours) = (await listHostBackups(post))!.single;
    expect(yours, isTrue);
    final fetched = await downloadHostBackup(
      post,
      listed,
      Directory('${dir.path}/fetched'),
    );
    expect(fetched!.readAsBytesSync(), backup.readAsBytesSync());
  }, skip: skip);
}
