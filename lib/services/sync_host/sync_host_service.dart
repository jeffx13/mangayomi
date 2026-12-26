// This device as a sync host: Rust takes the connections and checks who
// connects, [SyncEngine] answers, as on the sync server.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi/services/sync_host/sync_secrets.dart';
import 'package:mangayomi/src/rust/api/sync_host.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// A device that sent the right pairing code, waiting for the user to let
/// it in.
class PairingRequest {
  const PairingRequest({
    required this.deviceName,
    required this.fingerprint,
    required this.address,
  });

  final String deviceName;
  final String fingerprint;
  final String address;
}

class SyncHostService {
  SyncHostService._(
    this._host,
    this._engine,
    this._secrets,
    this._approve,
    this.identity,
    this._usualPort, {
    this.name,
    this.onPaired,
    this.onPairingClosed,
    this.onSynced,
    this.onServed,
    this.backups,
    this.onBackupsChanged,
  });

  /// The port tried first, unless the host listened on another before.
  static const defaultPort = 53319;

  /// How long a pairing code works.
  static const pairingWindow = Duration(minutes: 5);

  /// How long a device waits for an answer: for a pairing, the user has
  /// to accept it on the host in that time.
  static const responseTimeout = Duration(minutes: 2);

  /// Largest request accepted, as on the sync server.
  static const maxBodyBytes = 25 * 1024 * 1024;

  final SyncHost _host;
  final SyncEngine _engine;
  final SyncSecrets _secrets;
  final Future<bool> Function(PairingRequest request) _approve;
  final SyncIdentity identity;

  /// What this host calls itself to the devices.
  final String? name;

  /// The port paired devices know the host by.
  final int _usualPort;

  /// Called once a device is paired and saved.
  final void Function(PairedDevice device)? onPaired;

  /// Called when too many wrong codes closed pairing.
  final void Function()? onPairingClosed;

  /// Called after a device's sync request was applied.
  final void Function()? onSynced;

  /// Called for each request that syncs or moves a backup, as it arrives.
  final void Function()? onServed;

  /// Where devices' backups are kept; a host without one keeps none.
  final BackupShelf? backups;

  /// Called once a device's backup is kept.
  final void Function()? onBackupsChanged;
  final _stopped = Completer<void>();

  /// Starts listening on every network of this device. [approve] decides
  /// whether a device that sent the right pairing code may sync from now on.
  static Future<SyncHostService> start({
    required SyncEngine engine,
    required SyncSecrets secrets,
    required Future<bool> Function(PairingRequest request) approve,
    String? name,
    void Function(PairedDevice device)? onPaired,
    void Function()? onPairingClosed,
    void Function()? onSynced,
    void Function()? onServed,
    BackupShelf? backups,
    void Function()? onBackupsChanged,
  }) async {
    final identity = await secrets.identity();
    final paired = [
      for (final device in await secrets.pairedDevices()) device.fingerprint,
    ];
    final saved = await secrets.hostPort();
    final preferred = saved ?? defaultPort;

    Future<SyncHost> listen(int port) => SyncHost.start(
      config: SyncHostConfig(
        identity: identity,
        address: '0.0.0.0',
        port: port,
        paired: paired,
        allowPublicNetworks: false,
        maxBodyBytes: maxBodyBytes,
        responseTimeoutSeconds: responseTimeout.inSeconds,
      ),
    );

    SyncHost host;
    try {
      host = await listen(preferred);
    } catch (error, stack) {
      // Taken by something else: any free port will do for now.
      recordError(error, stack: stack, source: 'sync_host');
      host = await listen(0);
    }
    // The first one only: paired devices keep looking for it there.
    if (saved == null) await secrets.saveHostPort(host.port());

    final service = SyncHostService._(
      host,
      engine,
      secrets,
      approve,
      identity,
      saved ?? host.port(),
      name: name,
      onPaired: onPaired,
      onPairingClosed: onPairingClosed,
      onSynced: onSynced,
      onServed: onServed,
      backups: backups,
      onBackupsChanged: onBackupsChanged,
    );
    // Not cancelled: stopping the host ends the stream from the Rust side,
    // and cancelling it from here first would wait on that end for good.
    host.requests().listen(
      service._onRequest,
      onError: (Object error, StackTrace stack) =>
          recordError(error, stack: stack, source: 'sync_host'),
      onDone: service._stopped.complete,
    );
    return service;
  }

  int get port => _host.port();

  /// The port something else took, while the host listens on another; 0 asks
  /// for any.
  int? get takenPort =>
      _usualPort != 0 && port != _usualPort ? _usualPort : null;

  /// Lets one new device pair for [pairingWindow], with the invite to show
  /// it. A new invite replaces the previous one. [code] carries one over from
  /// an earlier listener.
  Future<PairingInvite> openPairing({String? code}) async {
    code ??= newPairingCode();
    _host.openPairing(code: code, lastingSeconds: pairingWindow.inSeconds);
    final local = await localAddresses();
    return PairingInvite(
      addresses: [
        // The usual port too, for the next start to be found on.
        for (final listens in [port, ?takenPort])
          for (final address in local) 'https://$address:$listens',
      ],
      fingerprint: identity.fingerprint,
      code: code,
    );
  }

  void closePairing() => _host.closePairing();

  /// Stops [fingerprint] from syncing, on the spot.
  Future<void> forget(String fingerprint) async {
    _host.revokePeer(fingerprint: fingerprint);
    await _secrets.removePairedDevice(fingerprint);
  }

  Future<void> stop() async {
    await _host.stop();
    await _stopped.future;
  }

  Future<void> _onRequest(SyncHostRequest request) async {
    SyncHostResponse response;
    try {
      response = switch (request.kind) {
        SyncHostRequestKind_Sync() => await _sync(request),
        // No device can ask without a name: the host says it closed pairing.
        SyncHostRequestKind_Pair(deviceName: '') => _pairingClosed(),
        SyncHostRequestKind_Pair(:final deviceName) => await _pair(
          request,
          deviceName,
        ),
      };
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'sync_host');
      response = _plain(500);
    }
    // False when the device gave up waiting: nothing left to do.
    _host.respond(id: request.id, response: response);
  }

  Future<SyncHostResponse> _sync(SyncHostRequest request) async {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(request.body));
    } on FormatException {
      return _plain(400);
    }
    final probe = isStatusProbe(json);
    if (!probe) onServed?.call();
    final backups = this.backups;
    if (backups != null && json is Map && json['backup'] != null) {
      return _backup(backups, json['backup'], request.peerFingerprint);
    }
    if (probe) {
      return SyncHostResponse(
        status: 200,
        body: utf8.encode('{}'),
        approvePeer: false,
      );
    }
    try {
      final response = _engine.handle(json);
      onSynced?.call();
      return SyncHostResponse(
        status: 200,
        body: utf8.encode(jsonEncode({...response, syncHostNameKey: ?name})),
        approvePeer: false,
      );
    } on SyncRequestInvalid catch (invalid) {
      return _refused(invalid);
    }
  }

  Future<SyncHostResponse> _backup(
    BackupShelf backups,
    Object request,
    String fingerprint,
  ) async {
    final device = (await _secrets.pairedDevices())
        .where((d) => d.fingerprint == fingerprint)
        .firstOrNull;
    try {
      final answer = await backups.handle(
        request,
        device: fingerprint,
        deviceName: device?.name ?? '',
      );
      // Kept: a list on screen is out of date.
      if (request is Map && request['op'] == 'put' && answer['done'] == true) {
        onBackupsChanged?.call();
      }
      return SyncHostResponse(
        status: 200,
        body: utf8.encode(jsonEncode({'backup': answer})),
        approvePeer: false,
      );
    } on SyncRequestInvalid catch (invalid) {
      return _refused(invalid);
    }
  }

  Future<SyncHostResponse> _pair(
    SyncHostRequest request,
    String deviceName,
  ) async {
    final accepted = await _approve(
      PairingRequest(
        deviceName: deviceName,
        fingerprint: request.peerFingerprint,
        address: request.peerAddress,
      ),
    );
    if (!accepted) return _plain(403);
    // Saved before the host lets it in, so a device it lets in is one it
    // still knows after a restart.
    final device = PairedDevice(
      fingerprint: request.peerFingerprint,
      name: deviceName,
      pairedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _secrets.addPairedDevice(device);
    onPaired?.call(device);
    return SyncHostResponse(
      status: 200,
      body: name == null
          ? Uint8List(0)
          : utf8.encode(jsonEncode({syncHostNameKey: name})),
      approvePeer: true,
    );
  }

  SyncHostResponse _pairingClosed() {
    onPairingClosed?.call();
    return _plain(403);
  }

  static SyncHostResponse _refused(SyncRequestInvalid invalid) =>
      SyncHostResponse(
        status: 400,
        body: utf8.encode(jsonEncode({'error': invalid.message})),
        approvePeer: false,
      );

  static SyncHostResponse _plain(int status) =>
      SyncHostResponse(status: status, body: Uint8List(0), approvePeer: false);
}
