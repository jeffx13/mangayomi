import 'package:isar_community/isar.dart';
part 'sync_preference.g.dart';

@collection
@Name("Sync Preference")
class SyncPreference {
  Id? syncId;

  int? since;

  /// Set while [since] is held back for the deletions that "Upload only" or
  /// "Download only" passed over: the other rows are here up to this.
  int? rowsSince;

  /// This device's clock when the last uploading sync started; [since] is the
  /// host's, which may differ.
  int? uploadedFrom;

  /// [uploadedFrom] of the last sync whose host accepted words. Older hosts
  /// drop them, so they are sent again until one does.
  int? wordsSince;

  /// The same of the choices made for titles.
  int? picksSince;

  /// As [wordsSince], for the reading of each day.
  int? daysSince;

  /// When a restore replaced the rows here, until they are at the other end:
  /// the next upload puts all of them over what it has from before.
  int? restoredAt;

  /// `https://ip:port` of a host on another device or of the sync server,
  /// [thisDeviceHost], or the address of [storage].
  String? server;

  /// The storage synced through, `webdav` or `drive`, or null with a host.
  String? storage;

  /// What the host calls itself, where it says.
  String? hostName;

  /// Whether the files of local books go into the storage too.
  bool? booksToo;

  /// Whether they wait for Wi-Fi to go there: unless turned off.
  bool? booksWifiOnly;

  /// The SHA-256 of the host's certificate when [server] is a host on
  /// another device: the only certificate this device accepts from it.
  String? hostFingerprint;

  /// Every address of the host's invite, tried in turn when [server] does not
  /// answer, such as a home address away from home.
  List<String>? hostAddresses;

  /// Whether this device hosts sync for the others, from app launch on.
  bool hostEnabled = false;

  bool syncOn = false;

  int autoSyncFrequency = 0;

  int? lastSync;

  /// When the first sync since the last good one did not go through.
  int? failingSince;

  /// What the last sync met, when it did not go through: [failureAway],
  /// [failureUnpaired], [failureRefused] with the row named, or words.
  String? failure;

  static const failureAway = 'away';
  static const failureUnpaired = 'unpaired';
  static const failureRefused = 'refused:';
  static const failureStorage = 'storage:';

  /// Whether automatic backups are copied to the host: on unless turned off.
  bool? copyBackups;

  /// The automatic backup last offered to the host, which it kept or turned
  /// down, so that it is offered once.
  String? copiedBackup;

  /// When a backup was last kept by the host, and its size.
  int? backupCopiedAt;
  int? backupCopiedSize;

  /// The host's size limit, when the backup offered last was over it.
  int? backupLimit;

  /// The host is from before it could keep backups.
  bool? hostKeepsNoBackups;

  SyncPreference({
    this.syncId,
    this.since,
    this.server,
    this.storage,
    this.hostName,
    this.hostFingerprint,
    this.hostAddresses,
    this.hostEnabled = false,
    this.syncOn = false,
    this.autoSyncFrequency = 0,
    this.lastSync,
    this.copyBackups,
  });

  SyncPreference.fromJson(Map<String, dynamic> json) {
    syncId = json['syncId'];
    since = json['since'];
    rowsSince = json['rowsSince'];
    server = json['server'];
    storage = json['storage'];
    hostName = json['hostName'];
    booksToo = json['booksToo'];
    booksWifiOnly = json['booksWifiOnly'];
    hostFingerprint = json['hostFingerprint'];
    hostAddresses = (json['hostAddresses'] as List?)?.cast<String>();
    hostEnabled = json['hostEnabled'] ?? false;
    syncOn = json['syncOn'] ?? false;
    autoSyncFrequency = json['autoSyncFrequency'] ?? 0;
    lastSync = json['lastSync'];
    failingSince = json['failingSince'];
    failure = json['failure'];
    picksSince = json['picksSince'];
    copyBackups = json['copyBackups'];
    copiedBackup = json['copiedBackup'];
    backupCopiedAt = json['backupCopiedAt'];
    backupCopiedSize = json['backupCopiedSize'];
    backupLimit = json['backupLimit'];
    hostKeepsNoBackups = json['hostKeepsNoBackups'];
  }

  Map<String, dynamic> toJson() => {
    'syncId': syncId,
    'since': since,
    'rowsSince': rowsSince,
    'server': server,
    'storage': storage,
    'hostName': hostName,
    'booksToo': booksToo,
    'booksWifiOnly': booksWifiOnly,
    'hostFingerprint': hostFingerprint,
    'hostAddresses': hostAddresses,
    'hostEnabled': hostEnabled,
    'syncOn': syncOn,
    'autoSyncFrequency': autoSyncFrequency,
    'lastSync': lastSync,
    'failingSince': failingSince,
    'failure': failure,
    'picksSince': picksSince,
    'copyBackups': copyBackups,
    'copiedBackup': copiedBackup,
    'backupCopiedAt': backupCopiedAt,
    'backupCopiedSize': backupCopiedSize,
    'backupLimit': backupLimit,
    'hostKeepsNoBackups': hostKeepsNoBackups,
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

  static const webDav = 'webdav';
  static const googleDrive = 'drive';

  /// Whether this device has something to sync with: a host, its own or one
  /// it paired with, or a storage.
  @ignore
  bool get isConnected =>
      (server?.isNotEmpty ?? false) &&
      (hostFingerprint != null || server == thisDeviceHost || storage != null);

  /// Whether sync is on and has not gone through for about a day by [now].
  bool stuck(DateTime now) =>
      syncOn &&
      isConnected &&
      failingSince != null &&
      now.millisecondsSinceEpoch - failingSince! >= Duration.millisecondsPerDay;
}
