import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'sync_providers.g.dart';

@riverpod
class Synching extends _$Synching {
  @override
  SyncPreference build({required int? syncId}) {
    ref.keepAlive();
    return syncPreferenceRepository.getById(syncId!) ??
        SyncPreference(syncId: 1);
  }

  /// Starts over, as a new host has nothing from here; the same host again only
  /// gets everything once more, in case it was installed anew.
  Future<void> useHost(
    String server,
    String fingerprint, {
    List<String> addresses = const [],
  }) async {
    if (state.hostFingerprint != fingerprint) _startOver();
    state
      ..uploadedFrom = 0
      ..wordsSince = null
      ..copiedBackup = null;
    await syncPreferenceRepository.save(
      state
        ..server = server
        ..hostFingerprint = fingerprint
        ..hostAddresses = addresses.isEmpty ? null : addresses,
    );
    ref.invalidateSelf();
  }

  /// The next sync sends every row again; the host keeps those it has newer.
  Future<void> sendAllNext() async {
    await syncPreferenceRepository.save(
      state
        ..uploadedFrom = 0
        ..wordsSince = null,
    );
    ref.invalidateSelf();
  }

  /// Syncs from now on with the host this device runs, from the start.
  Future<void> useThisDeviceAsHost() async {
    _startOver();
    await syncPreferenceRepository.save(
      state
        ..server = SyncPreference.thisDeviceHost
        ..hostFingerprint = null
        ..hostAddresses = null,
    );
    ref.invalidateSelf();
  }

  Future<void> setHostEnabled(bool value) async {
    await syncPreferenceRepository.save(state..hostEnabled = value);
    ref.invalidateSelf();
  }

  /// Stops syncing with a host, this device's or another's; the next sync
  /// starts over.
  Future<void> leaveHost() async {
    _startOver();
    await syncPreferenceRepository.save(
      state
        ..server = null
        ..hostFingerprint = null
        ..hostAddresses = null,
    );
    ref.invalidateSelf();
  }

  /// The host answered at [address], one of its others: tried first from
  /// now on. Nothing else changes, it is the same host.
  Future<void> rememberHostAddress(String address) async {
    if (state.server == address || state.hostFingerprint == null) return;
    await syncPreferenceRepository.save(state..server = address);
    ref.invalidateSelf();
  }

  /// The next sync sends everything and takes everything.
  void _startOver() {
    state
      ..since = 0
      ..uploadedFrom = null
      ..wordsSince = null
      ..lastSync = null
      ..failingSince = null
      ..copiedBackup = null
      ..backupCopiedAt = null
      ..backupCopiedSize = null
      ..backupLimit = null
      ..hostKeepsNoBackups = null;
  }

  /// `since` (the server's watermark) and `lastSync` in one write: a second
  /// save of a row read back before the first lands would undo `since`.
  Future<void> setSynced({
    required int since,
    required int lastSync,
    int? uploadedFrom,
    int? wordsSince,
  }) async {
    // After a sync that sent nothing, the rows still to send are those since
    // the last one that did, not since this one.
    final sentFrom = uploadedFrom ?? state.uploadedFrom ?? state.since ?? 0;
    await syncPreferenceRepository.save(
      state
        ..since = since
        ..uploadedFrom = sentFrom
        ..wordsSince = wordsSince ?? state.wordsSince
        ..lastSync = lastSync
        ..failingSince = null,
    );
    ref.invalidateSelf();
  }

  /// A sync did not go through.
  Future<void> setFailing() async {
    await syncPreferenceRepository.update(
      syncId!,
      (row) => row.failingSince ??= DateTime.now().millisecondsSinceEpoch,
    );
    if (ref.mounted) ref.invalidateSelf();
  }

  void setSyncOn(bool value) {
    syncPreferenceRepository.save(state..syncOn = value);
    ref.invalidateSelf();
  }

  /// Kept at [size] bytes, refused as over [limit], or, with neither, the host
  /// knows nothing of backups.
  Future<void> offeredBackup(String name, {int? size, int? limit}) async {
    await syncPreferenceRepository.update(syncId!, (row) {
      row
        ..copiedBackup = name
        ..backupLimit = limit
        ..hostKeepsNoBackups = size == null && limit == null;
      if (size != null) {
        row
          ..backupCopiedAt = DateTime.now().millisecondsSinceEpoch
          ..backupCopiedSize = size;
      }
    });
    ref.invalidateSelf();
  }

  void setCopyBackups(bool value) {
    syncPreferenceRepository.save(state..copyBackups = value);
    ref.invalidateSelf();
  }

  void setAutoSyncFrequency(int value) {
    syncPreferenceRepository.save(state..autoSyncFrequency = value);
    ref.invalidateSelf();
  }
}

/// True while a restore and its upload run: no sync may race them.
@riverpod
class RestoreSyncGuard extends _$RestoreSyncGuard {
  @override
  bool build() {
    ref.keepAlive();
    return false;
  }

  void start() => state = true;
  void finish() => state = false;
}
