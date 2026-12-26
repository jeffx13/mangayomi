// The Rust host checks who connects; each request let through is answered here.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'database.dart';
import 'log.dart';
import 'native/api/host.dart';

/// A device that sent the right pairing code, waiting to be let in.
class PendingPairing {
  PendingPairing._(this.id, this.deviceName, this.fingerprint, this.address);

  final String id;
  final String deviceName;
  final String fingerprint;
  final String address;
  final _answer = Completer<bool>();

  Map<String, Object?> toJson() => {
    'id': id,
    'deviceName': deviceName,
    'fingerprint': fingerprint,
    'address': address,
  };
}

sealed class ServerEvent {
  const ServerEvent();
}

class PairingRequested extends ServerEvent {
  const PairingRequested(this.pairing);
  final PendingPairing pairing;
}

class DevicePaired extends ServerEvent {
  const DevicePaired(this.device);
  final PairedDevice device;
}

class PairingRefused extends ServerEvent {
  const PairingRefused(this.pairing);
  final PendingPairing pairing;
}

class DeviceSynced extends ServerEvent {
  const DeviceSynced(this.fingerprint, this.at);
  final String fingerprint;
  final int at;
}

class SyncServer {
  SyncServer._(
    this._host,
    this._database,
    this._engine,
    this.identity,
    this._advertise,
    this._log,
    this._clock,
    this.backups,
  );

  static const defaultPort = 53319;

  /// How long a pairing code works.
  static const pairingWindow = Duration(minutes: 5);

  /// How long a device waits for an answer, a pairing included.
  static const responseTimeout = Duration(minutes: 2);

  /// Largest request accepted, as on a device that hosts.
  static const maxBodyBytes = 25 * 1024 * 1024;

  final ServerHost _host;
  final ServerDatabase _database;
  final SyncEngine _engine;
  final ServerIdentity identity;
  final List<String> _advertise;
  final Log _log;
  final int Function() _clock;

  /// Where devices' backups are kept; a server without one keeps none.
  final BackupShelf? backups;
  final _events = StreamController<ServerEvent>.broadcast();
  final _pending = <String, PendingPairing>{};

  /// What a device was paired as before it asked to pair again, until the
  /// host's answer is known to have reached it.
  final _replaced = <String, PairedDevice>{};
  final _stopped = Completer<void>();
  var _nextPairing = 0;
  PairingInvite? _invite;
  DateTime? _inviteExpires;

  /// [advertise] are addresses to put first in invites. Public networks are
  /// turned away unless [allowPublicNetworks].
  static Future<SyncServer> start({
    required ServerDatabase database,
    required ServerIdentity identity,
    String address = '0.0.0.0',
    int port = defaultPort,
    List<String> advertise = const [],
    bool allowPublicNetworks = false,
    Log log = const Log.silent(),
    int Function()? clock,
    BackupShelf? backups,
  }) async {
    final now = clock ?? () => DateTime.now().millisecondsSinceEpoch;
    final host = await ServerHost.start(
      options: HostOptions(
        identity: identity,
        address: address,
        port: port,
        paired: [for (final device in database.devices()) device.fingerprint],
        allowPublicNetworks: allowPublicNetworks,
        maxBodyBytes: maxBodyBytes,
        responseTimeoutSeconds: responseTimeout.inSeconds,
      ),
    );
    final server = SyncServer._(
      host,
      database,
      SyncEngine(database.store, clock: now),
      identity,
      advertise,
      log,
      now,
      backups,
    );
    // Not cancelled: stopping the host ends the stream from the Rust side.
    host.requests().listen(
      server._onRequest,
      onError: (Object error, StackTrace stack) =>
          log.error('Request stream failed', error, stack),
      onDone: server._stopped.complete,
    );
    log.info(
      'Listening on $address:${host.port()} '
      '(fingerprint ${identity.fingerprint})',
    );
    return server;
  }

  int get port => _host.port();

  Stream<ServerEvent> get events => _events.stream;

  List<PendingPairing> get pending => List.unmodifiable(_pending.values);

  /// Shown when an invite carries no address a device could use.
  static const noAddressWarning =
      'No address devices can reach: start the server with '
      '--advertise https://host:port';

  /// The invite while pairing is open.
  PairingInvite? get invite {
    final expires = _inviteExpires;
    if (expires != null && DateTime.now().isAfter(expires)) {
      _invite = _inviteExpires = null;
    }
    return _invite;
  }

  DateTime? get inviteExpires => invite == null ? null : _inviteExpires;

  /// Lets one new device pair for [lasting], with the invite to show it. A
  /// new invite replaces the previous one.
  Future<PairingInvite> openPairing({Duration lasting = pairingWindow}) async {
    // Awaited first, so opening the window and setting the invite are one
    // step and overlapping calls cannot leave a code the host does not hold.
    final local = [
      for (final address in await localAddresses()) 'https://$address:$port',
    ];
    final code = newPairingCode();
    _host.openPairing(code: code, lastingSeconds: lasting.inSeconds);
    _invite = PairingInvite(
      addresses: [
        ..._advertise,
        for (final address in local)
          if (!_advertise.contains(address)) address,
      ],
      fingerprint: identity.fingerprint,
      code: code,
    );
    _inviteExpires = DateTime.now().add(lasting);
    _log.info('Pairing open for ${lasting.inMinutes} min');
    if (_invite!.addresses.isEmpty) _log.info(noAddressWarning);
    return _invite!;
  }

  void closePairing() {
    _host.closePairing();
    _invite = _inviteExpires = null;
    for (final pairing in _pending.values.toList()) {
      answer(pairing.id, accept: false);
    }
  }

  /// Answers a pending pairing; false when there is none with [id].
  bool answer(String id, {required bool accept}) {
    final pairing = _pending.remove(id);
    if (pairing == null || pairing._answer.isCompleted) return false;
    pairing._answer.complete(accept);
    return true;
  }

  List<PairedDevice> devices() => _database.devices();

  /// Stops [fingerprint] from syncing, on the spot. False when no such
  /// device was paired.
  bool forget(String fingerprint) {
    _host.revokePeer(fingerprint: fingerprint);
    final removed = _database.removeDevice(fingerprint);
    if (removed) _log.info('Forgot device $fingerprint');
    return removed;
  }

  Future<void> stop() async {
    closePairing();
    await _host.stop();
    await _stopped.future;
    await _events.close();
  }

  Future<void> _onRequest(IncomingRequest request) async {
    Answer response;
    try {
      final deviceName = request.pairingDeviceName;
      if (deviceName == '') {
        // The host's own word, under a name no device can have.
        _log.info('Pairing closed after too many wrong codes');
        closePairing();
        response = _plain(403);
      } else {
        response = deviceName != null
            ? await _pair(request, deviceName)
            : await _sync(request);
      }
    } catch (error, stack) {
      _log.error('Request from ${request.peerAddress} failed', error, stack);
      response = _plain(500);
    }
    final delivered = _host.respond(id: request.id, answer: response);
    final replaced = response.approvePeer
        ? _replaced.remove(request.peerFingerprint)
        : null;
    if (!delivered && response.approvePeer) {
      // The device hung up before it heard yes, so it never finished pairing:
      // it is back to what it was, paired as before or not at all.
      if (replaced != null) {
        _database.addDevice(replaced);
      } else {
        _database.removeDevice(request.peerFingerprint);
      }
      _log.info(
        'Dropped the pairing from ${request.peerAddress}: it left before '
        'hearing the answer',
      );
    }
  }

  Future<Answer> _sync(IncomingRequest request) async {
    final fingerprint = request.peerFingerprint;
    // Forgotten by another process, such as `forget` while this one runs:
    // the database is what says who may sync.
    if (!_database.hasDevice(fingerprint)) {
      _host.revokePeer(fingerprint: fingerprint);
      return _plain(403);
    }
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(request.body));
    } on FormatException {
      return _plain(400);
    }
    try {
      final backups = this.backups;
      if (backups != null && json is Map && json['backup'] != null) {
        final answer = await backups.handle(
          json['backup'],
          device: fingerprint,
          deviceName: _database
              .devices()
              .firstWhere((d) => d.fingerprint == fingerprint)
              .name,
        );
        return _json(200, {'backup': answer});
      }
      // After a backup, whose request says it is a probe too, for hosts that
      // keep none.
      if (isStatusProbe(json)) return _json(200, const <String, Object>{});
      final response = {..._engine.handle(json), syncHostNameKey: hostName};
      final at = _clock();
      _database.deviceSynced(fingerprint, at);
      _events.add(DeviceSynced(fingerprint, at));
      _log.fine('Synced ${request.peerAddress} ($fingerprint)');
      return _json(200, response);
    } on SyncRequestInvalid catch (invalid) {
      _log.info(
        'Refused a sync from ${request.peerAddress}: ${invalid.message}',
      );
      return _json(400, {'error': invalid.message});
    }
  }

  Future<Answer> _pair(IncomingRequest request, String deviceName) async {
    final pairing = PendingPairing._(
      '${++_nextPairing}',
      deviceName.trim(),
      request.peerFingerprint,
      request.peerAddress,
    );
    _pending[pairing.id] = pairing;
    // The host used the code up when it let this request through.
    _invite = _inviteExpires = null;
    _log.info(
      'Pairing request from "${pairing.deviceName}" at ${pairing.address}',
    );
    _events.add(PairingRequested(pairing));

    final accepted = await pairing._answer.future
        // Answered before the device stops waiting, so it hears the refusal.
        .timeout(
          responseTimeout - const Duration(seconds: 5),
          onTimeout: () {
            _pending.remove(pairing.id);
            return false;
          },
        );
    if (!accepted) {
      _log.info('Pairing with "${pairing.deviceName}" refused');
      _events.add(PairingRefused(pairing));
      return _plain(403);
    }
    // Saved before the host lets it in, so a device it lets in is one it
    // still knows after a restart.
    final device = PairedDevice(
      fingerprint: pairing.fingerprint,
      name: pairing.deviceName,
      pairedAt: _clock(),
    );
    final earlier = _database
        .devices()
        .where((d) => d.fingerprint == device.fingerprint)
        .firstOrNull;
    if (earlier != null) _replaced[device.fingerprint] = earlier;
    _database.addDevice(device);
    // Unless the admin has opened a newer window meanwhile, which is not ours
    // to close.
    if (_invite == null) _host.closePairing();
    _log.info('Paired "${device.name}" (${device.fingerprint})');
    _events.add(DevicePaired(device));
    return Answer(
      status: 200,
      body: utf8.encode(jsonEncode({syncHostNameKey: hostName})),
      approvePeer: true,
    );
  }

  /// What the devices call this host.
  static const hostName = 'sync server';

  static final _empty = Uint8List(0);

  static Answer _json(int status, Object body) => Answer(
    status: status,
    body: utf8.encode(jsonEncode(body)),
    approvePeer: false,
  );

  static Answer _plain(int status) =>
      Answer(status: status, body: _empty, approvePeer: false);
}
