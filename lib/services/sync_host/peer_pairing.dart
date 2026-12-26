// Pairing: sends the invite's code, over a connection that only goes through
// when the host shows the certificate the invite names.
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi/services/sync_host/sync_secrets.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/src/rust/api/sync_host.dart';
import 'package:mangayomi/utils/error_toast.dart';

enum PeerPairingOutcome {
  paired,

  /// The host took the code as wrong: mistyped, or from an older invite.
  wrongCode,

  /// The invite ran out, was used, or the host's user said no.
  refused,

  /// The host answered and takes no new devices: a new code is needed.
  closed,

  /// No address in the invite answered as the host it names.
  unreachable,
}

/// How long the host's user has to accept the device, plus the way there.
const _pairingTimeout = Duration(minutes: 2, seconds: 15);

typedef PeerPairing = ({
  PeerPairingOutcome outcome,
  String? server,
  String? name,
});

/// Pairs with the host [invite] names. On [PeerPairingOutcome.paired], the
/// address that answered is in `server`, and what the host calls itself, where
/// it says, in `name`.
Future<PeerPairing> pairWithHost(
  PairingInvite invite, {
  SyncSecrets? secrets,
  String? deviceName,
}) async {
  final identity = await (secrets ?? SyncSecrets()).identity();
  deviceName ??= await thisDeviceName();
  for (final address in invite.addresses) {
    final SyncPeerResponse response;
    try {
      response = await SyncPeerClient(
        identity: identity,
        baseUrl: address,
        hostFingerprint: invite.fingerprint,
        timeoutSeconds: _pairingTimeout.inSeconds,
      ).pair(code: invite.code, deviceName: deviceName);
    } catch (error, stack) {
      // The host turns a new device away as it connects while no code is out.
      if ('$error'.contains('AccessDenied')) {
        return (outcome: PeerPairingOutcome.closed, server: null, name: null);
      }
      // Unreachable from here, or not the host the invite names: the next
      // address may be the one.
      recordError(error, stack: stack, source: 'sync_pairing');
      continue;
    }
    final outcome = switch (response.status) {
      200 => PeerPairingOutcome.paired,
      401 => PeerPairingOutcome.wrongCode,
      _ => PeerPairingOutcome.refused,
    };
    final paired = outcome == PeerPairingOutcome.paired;
    return (
      outcome: outcome,
      server: paired ? address : null,
      name: paired ? _hostName(response.body) : null,
    );
  }
  return (outcome: PeerPairingOutcome.unreachable, server: null, name: null);
}

/// A host from before it told its name answers with nothing.
String? _hostName(List<int> body) {
  try {
    final json = jsonDecode(utf8.decode(body));
    final name = json is Map ? json[syncHostNameKey] : null;
    return name is String ? fitDeviceName(name) : null;
  } on FormatException {
    return null;
  }
}

/// What the host's user sees when this device asks to pair, in a form the
/// host takes: never blank, never over its length limit.
Future<String> thisDeviceName() async {
  String? name;
  try {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await info.androidInfo;
      name = '${android.manufacturer} ${android.model}';
    } else if (Platform.isIOS) {
      name = (await info.iosInfo).name;
    } else if (Platform.isMacOS) {
      name = (await info.macOsInfo).computerName;
    } else if (Platform.isWindows) {
      name = (await info.windowsInfo).computerName;
    } else if (Platform.isLinux) {
      name = (await info.linuxInfo).prettyName;
    }
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'sync_pairing');
  }
  return fitDeviceName(name ?? '') ??
      fitDeviceName(Platform.localHostname) ??
      appName;
}
