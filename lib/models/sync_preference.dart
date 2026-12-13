import 'package:isar_community/isar.dart';
part 'sync_preference.g.dart';

@collection
@Name("Sync Preference")
class SyncPreference {
  Id? syncId;

  String? email;

  /// Whether this device is signed in to the account server. The token
  /// itself is in secure storage (`SyncSecrets.accountToken`).
  bool signedIn = false;

  int? since;

  /// This device's clock when the last sync that uploaded started: rows it
  /// changed since then are the ones to send. [since] is the host's clock,
  /// which may differ from this device's.
  int? uploadedFrom;

  /// [uploadedFrom] of the last sync whose host accepted words. Hosts before
  /// 0.9.108 drop them, so they are sent again until a host accepts them.
  int? wordsSince;

  /// `https://ip:port` of a host on another device, the sync server's URL,
  /// or [thisDeviceHost].
  String? server;

  /// The SHA-256 of the host's certificate when [server] is a host on
  /// another device: the only certificate this device accepts from it.
  String? hostFingerprint;

  /// Every address the host's invite gave, [server] among them: tried in
  /// turn when [server] does not answer, such as a home network address
  /// away from home.
  List<String>? hostAddresses;

  /// Whether this device hosts sync for the others, from app launch on.
  bool hostEnabled = false;

  bool syncOn = false;

  int autoSyncFrequency = 0;

  int? lastSync;

  SyncPreference({
    this.syncId,
    this.email,
    this.signedIn = false,
    this.since,
    this.server,
    this.hostFingerprint,
    this.hostAddresses,
    this.hostEnabled = false,
    this.syncOn = false,
    this.autoSyncFrequency = 0,
    this.lastSync,
  });

  SyncPreference.fromJson(Map<String, dynamic> json) {
    syncId = json['syncId'];
    email = json['email'];
    signedIn = json['signedIn'] ?? false;
    since = json['since'];
    server = json['server'];
    hostFingerprint = json['hostFingerprint'];
    hostAddresses = (json['hostAddresses'] as List?)?.cast<String>();
    hostEnabled = json['hostEnabled'] ?? false;
    syncOn = json['syncOn'] ?? false;
    autoSyncFrequency = json['autoSyncFrequency'] ?? 0;
    lastSync = json['lastSync'];
  }

  Map<String, dynamic> toJson() => {
    'syncId': syncId,
    'email': email,
    'signedIn': signedIn,
    'since': since,
    'server': server,
    'hostFingerprint': hostFingerprint,
    'hostAddresses': hostAddresses,
    'hostEnabled': hostEnabled,
    'syncOn': syncOn,
    'autoSyncFrequency': autoSyncFrequency,
    'lastSync': lastSync,
  };

  /// [server] when this device syncs with the host it runs itself.
  static const thisDeviceHost = 'mangayomi-sync://this-device';

  /// The addresses to try for the host, the one that last answered first.
  @ignore
  List<String> get peerAddresses => [
    ?server,
    for (final address in hostAddresses ?? const <String>[])
      if (address != server) address,
  ];

  /// Whether this device has something to sync with: the sync server it
  /// logged into, or a host, its own or one it paired with.
  @ignore
  bool get isConnected =>
      (server?.isNotEmpty ?? false) &&
      (signedIn || hostFingerprint != null || server == thisDeviceHost);
}
