import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi/services/sync_host/host_row.dart';
import 'package:mangayomi/services/sync_host/isar_sync_store.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi/services/sync_host/peer_pairing.dart';
import 'package:mangayomi/services/sync_host/sync_host_service.dart';
import 'package:mangayomi/services/sync_host/sync_secrets.dart';
import 'package:mangayomi/src/rust/api/sync_host.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';

class _MemoryStore implements SecretStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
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

  late Directory dir;
  late Isar db;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (skip != null) return;
    await RustLib.init(
      externalLibrary: ExternalLibrary.open(library.absolute.path),
    );
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mangayomi-sync-service-');
    db = await Isar.open([HostRowSchema], directory: dir.path, name: 'host');
  });

  tearDown(() async {
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<(SyncHostService, SyncSecrets)> startHost(
    Future<bool> Function(PairingRequest) approve,
  ) async {
    // Port 0: any free one, never the real default.
    final secrets = SyncSecrets(_MemoryStore()..values['sync_host_port'] = '0');
    final service = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: secrets,
      approve: approve,
    );
    return (service, secrets);
  }

  PairingInvite onLoopback(SyncHostService host, PairingInvite invite) =>
      PairingInvite(
        addresses: ['https://127.0.0.1:${host.port}'],
        fingerprint: invite.fingerprint,
        code: invite.code,
      );

  test('a status probe does not count as a sync on the host', () async {
    var synced = 0;
    final secrets = SyncSecrets(_MemoryStore()..values['sync_host_port'] = '0');
    final host = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: secrets,
      approve: (_) async => true,
      name: 'PC',
      onSynced: () => synced++,
    );
    addTearDown(host.stop);

    final deviceSecrets = SyncSecrets(_MemoryStore());
    final invite = onLoopback(host, await host.openPairing());
    final paired = await pairWithHost(invite, secrets: deviceSecrets);
    expect(paired.name, 'PC');
    final transport = PeerSyncTransport(
      SyncPeerClient(
        identity: await deviceSecrets.identity(),
        baseUrl: paired.server!,
        hostFingerprint: invite.fingerprint,
        timeoutSeconds: 10,
      ),
    );

    await transport.postSync({'since': 9007199254740991, 'probe': true});
    expect(synced, 0);
    final answer = await transport.postSync({'since': 0});
    expect(answer[syncHostNameKey], 'PC');
    expect(synced, 1);
  }, skip: skip);

  test('a device pairs from the invite, syncs, then is forgotten', () async {
    PairingRequest? asked;
    final (host, hostSecrets) = await startHost((request) async {
      asked = request;
      return true;
    });
    addTearDown(host.stop);

    final deviceSecrets = SyncSecrets(_MemoryStore());
    // Not paired, and no window open: turned away at the handshake.
    await expectLater(
      SyncPeerClient(
        identity: await deviceSecrets.identity(),
        baseUrl: 'https://127.0.0.1:${host.port}',
        hostFingerprint: host.identity.fingerprint,
        timeoutSeconds: 10,
      ).sendSync(body: utf8.encode('{}')),
      throwsA(anything),
    );

    final invite = onLoopback(host, await host.openPairing());
    expect(invite.fingerprint, host.identity.fingerprint);

    final paired = await pairWithHost(
      invite,
      secrets: deviceSecrets,
      deviceName: 'Test phone',
    );
    expect(paired.outcome, PeerPairingOutcome.paired);
    expect(paired.server, invite.addresses.single);

    final deviceIdentity = await deviceSecrets.identity();
    expect(asked?.deviceName, 'Test phone');
    expect(asked?.fingerprint, deviceIdentity.fingerprint);
    expect(
      [for (final d in await hostSecrets.pairedDevices()) d.fingerprint],
      [deviceIdentity.fingerprint],
    );

    final transport = PeerSyncTransport(
      SyncPeerClient(
        identity: deviceIdentity,
        baseUrl: paired.server!,
        hostFingerprint: invite.fingerprint,
        timeoutSeconds: 10,
      ),
    );
    await transport.postSync({
      'since': 0,
      'manga': [
        {
          'clientId': 1,
          'source': 'Demo',
          'link': '/t',
          'itemType': 'MANGA',
          'name': 'Title',
          'updatedAt': 1,
        },
      ],
    });
    // The host device itself, syncing with its own host.
    final local = await LocalSyncTransport(SyncEngine(IsarSyncStore(db)))
        .postSync({});
    expect((local['manga'] as List).single['name'], 'Title');

    // An invalid request is refused, not a crash of the host, and the
    // device hears what was wrong with it.
    await expectLater(
      transport.postSync({'manga': 'x'}),
      throwsA(
        isA<SyncRefused>()
            .having((e) => e.status, 'status', 400)
            .having((e) => e.reason, 'reason', 'manga'),
      ),
    );

    // Refused at once, on the connection already open as on a new one.
    await host.forget(deviceIdentity.fingerprint);
    await expectLater(transport.postSync({}), throwsA(isA<SyncRefused>()));
    await expectLater(
      PeerSyncTransport(
        SyncPeerClient(
          identity: deviceIdentity,
          baseUrl: paired.server!,
          hostFingerprint: invite.fingerprint,
          timeoutSeconds: 10,
        ),
      ).postSync({}),
      throwsA(anything),
    );
    expect(await hostSecrets.pairedDevices(), isEmpty);
  }, skip: skip);

  test('a device the host user turns down is not let in', () async {
    final (host, hostSecrets) = await startHost((_) async => false);
    addTearDown(host.stop);
    final invite = onLoopback(host, await host.openPairing());

    final result = await pairWithHost(
      invite,
      secrets: SyncSecrets(_MemoryStore()),
      deviceName: 'Stranger',
    );
    expect(result.outcome, PeerPairingOutcome.refused);
    expect(await hostSecrets.pairedDevices(), isEmpty);
  }, skip: skip);

  test('a wrong code, or a host that is not the invited one', () async {
    final (host, _) = await startHost((_) async => true);
    addTearDown(host.stop);
    final invite = onLoopback(host, await host.openPairing());
    final device = SyncSecrets(_MemoryStore());

    final wrongCode = await pairWithHost(
      PairingInvite(
        addresses: invite.addresses,
        fingerprint: invite.fingerprint,
        code: 'WRONG-CODE',
      ),
      secrets: device,
      deviceName: 'Phone',
    );
    expect(wrongCode.outcome, PeerPairingOutcome.wrongCode);

    final impostor = await pairWithHost(
      PairingInvite(
        addresses: invite.addresses,
        fingerprint: 'AB' * 32,
        code: invite.code,
      ),
      secrets: device,
      deviceName: 'Phone',
    );
    expect(impostor.outcome, PeerPairingOutcome.unreachable);

    // The code was never sent to the wrong host, so it still works.
    final paired = await pairWithHost(
      invite,
      secrets: device,
      deviceName: 'Phone',
    );
    expect(paired.outcome, PeerPairingOutcome.paired);
  }, skip: skip);

  test('five wrong codes close pairing, and both sides hear it', () async {
    final closed = Completer<void>();
    var asked = 0;
    final host = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: SyncSecrets(_MemoryStore()..values['sync_host_port'] = '0'),
      approve: (_) async {
        asked++;
        return true;
      },
      onPairingClosed: closed.complete,
    );
    addTearDown(host.stop);
    final invite = onLoopback(host, await host.openPairing());
    final device = SyncSecrets(_MemoryStore());
    Future<PeerPairingOutcome> pair(String code) async => (await pairWithHost(
      PairingInvite(
        addresses: invite.addresses,
        fingerprint: invite.fingerprint,
        code: code,
      ),
      secrets: device,
      deviceName: 'Phone',
    )).outcome;

    for (var i = 0; i < 5; i++) {
      expect(await pair('WRONG-CODE'), PeerPairingOutcome.wrongCode);
    }
    await closed.future.timeout(const Duration(seconds: 5));
    // Even the right code is too late.
    expect(await pair(invite.code), PeerPairingOutcome.closed);
    expect(asked, 0);
  }, skip: skip);

  test('a taken port moves the host for this run only', () async {
    final other = await ServerSocket.bind('0.0.0.0', 0);
    addTearDown(other.close);
    final store = _MemoryStore()..values['sync_host_port'] = '${other.port}';
    final host = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: SyncSecrets(store),
      approve: (_) async => true,
    );
    addTearDown(host.stop);

    expect(host.port, isNot(other.port));
    expect(host.takenPort, other.port);
    expect(store.values['sync_host_port'], '${other.port}');
    // A device paired now finds it on either.
    final invite = await host.openPairing();
    expect(
      {for (final a in invite.addresses) Uri.parse(a).port},
      {host.port, other.port},
    );
  }, skip: skip);

  test('a host restarted keeps its identity and its paired devices', () async {
    final store = _MemoryStore()..values['sync_host_port'] = '0';
    final secrets = SyncSecrets(store);
    final first = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: secrets,
      approve: (_) async => true,
    );
    final invite = onLoopback(first, await first.openPairing());
    final device = SyncSecrets(_MemoryStore());
    await pairWithHost(invite, secrets: device, deviceName: 'Phone');
    await first.stop();

    final second = await SyncHostService.start(
      engine: SyncEngine(IsarSyncStore(db)),
      secrets: secrets,
      approve: (_) async => false,
    );
    addTearDown(second.stop);
    expect(second.identity.fingerprint, first.identity.fingerprint);

    final response = await PeerSyncTransport(
      SyncPeerClient(
        identity: await device.identity(),
        baseUrl: 'https://127.0.0.1:${second.port}',
        hostFingerprint: second.identity.fingerprint,
        timeoutSeconds: 10,
      ),
    ).postSync({});
    expect(response['hasMore'], isFalse);
  }, skip: skip);

  /// The app's controller of a host on a free port of its own.
  Future<(ProviderContainer, SyncHostController, int)> controller() async {
    final probe = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
    final port = probe.port;
    await probe.close();
    FlutterSecureStorage.setMockInitialValues({'sync_host_port': '$port'});
    final container = ProviderContainer(
      overrides: [
        syncHostEngineProvider.overrideWith(
          (ref) async => SyncEngine(IsarSyncStore(db)),
        ),
        syncBackupShelfProvider.overrideWith(
          (ref) async => BackupShelf(Directory('${dir.path}/backups')),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncHostControllerProvider, (_, _) {});
    final notifier = container.read(syncHostControllerProvider.notifier);
    return (container, notifier, port);
  }

  test('a host that listens again keeps its port and the invite', () async {
    final (container, host, port) = await controller();
    SyncHostState state() => container.read(syncHostControllerProvider);
    await host.start();
    final invite = (await host.openPairing())!;

    await host.listenAgain();
    expect(
      (state().running, state().port, state().invite?.code),
      (true, port, invite.code),
    );

    // The code on screen still pairs.
    final pairing = pairWithHost(
      PairingInvite(
        addresses: ['https://127.0.0.1:$port'],
        fingerprint: invite.fingerprint,
        code: invite.code,
      ),
      secrets: SyncSecrets(_MemoryStore()),
      deviceName: 'Phone',
    );
    while (state().pending == null) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    state().pending!.answer(true);
    expect((await pairing).outcome, PeerPairingOutcome.paired);
    await host.stop();
  }, skip: skip);

  testWidgets('the invite on screen runs out with its code', (tester) async {
    final (container, host, _) = (await tester.runAsync(controller))!;
    await tester.runAsync(host.start);
    var opened = false;
    unawaited(host.openPairing().then((_) => opened = true));
    while (!opened) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(container.read(syncHostControllerProvider).inviteExpired, isFalse);
    await tester.pump(SyncHostService.pairingWindow);
    expect(container.read(syncHostControllerProvider).inviteExpired, isTrue);
    await tester.runAsync(host.stop);
  }, skip: skip != null);
}
