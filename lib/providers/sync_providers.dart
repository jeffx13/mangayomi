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
    String? name,
  }) async {
    if (state.hostFingerprint != fingerprint) _startOver();
    state
      ..rowsSince = null
      ..uploadedFrom = 0
      ..wordsSince = null
      ..picksSince = null
      ..daysSince = null
      ..copiedBackup = null;
    await syncPreferenceRepository.save(
      state
        ..server = server
        ..storage = null
        ..hostName = name
        ..hostFingerprint = fingerprint
        ..hostAddresses = addresses.isEmpty ? null : addresses,
    );
    ref.invalidateSelf();
  }

  /// Syncs from now on through the storage at [address], from the start.
  Future<void> useStorage(String storage, String address) async {
    _startOver();
    await syncPreferenceRepository.save(
      state
        ..server = address
        ..storage = storage
        ..hostName = null
        ..hostFingerprint = null
        ..hostAddresses = null
        ..syncOn = true,
    );
    ref.invalidateSelf();
  }

  /// The next sync sends every row again; the host keeps those it has newer,
  /// but none from before [restoredAt].
  Future<void> sendAllNext({int? restoredAt}) async {
    await syncPreferenceRepository.save(
      state
        ..restoredAt = restoredAt
        ..uploadedFrom = 0
        ..wordsSince = null
        ..picksSince = null
        ..daysSince = null,
    );
    ref.invalidateSelf();
  }

  /// Syncs from now on with the host this device runs, from the start.
  Future<void> useThisDeviceAsHost() async {
    _startOver();
    await syncPreferenceRepository.save(
      state
        ..server = SyncPreference.thisDeviceHost
        ..storage = null
        ..hostName = null
        ..hostFingerprint = null
        ..hostAddresses = null,
    );
    ref.invalidateSelf();
  }

  Future<void> setHostEnabled(bool value) async {
    await syncPreferenceRepository.save(state..hostEnabled = value);
    ref.invalidateSelf();
  }

  /// Stops syncing, with a host or a storage; the next sync starts over.
  Future<void> leaveHost() async {
    _startOver();
    await syncPreferenceRepository.save(
      state
        ..server = null
        ..storage = null
        ..hostName = null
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

  /// The host says it is called [name].
  Future<void> rememberHostName(String name) async {
    if (state.hostName == name || state.hostFingerprint == null) return;
    await syncPreferenceRepository.save(state..hostName = name);
    ref.invalidateSelf();
  }

  /// The next sync sends everything and takes everything.
  void _startOver() {
    state
      ..since = 0
      ..rowsSince = null
      ..restoredAt = null
      ..uploadedFrom = null
      ..wordsSince = null
      ..picksSince = null
      ..daysSince = null
      ..lastSync = null
      ..failingSince = null
      ..failure = null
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
    int? picksSince,
    int? daysSince,
    int? rowsSince,
  }) async {
    // After a sync that sent nothing, the rows still to send are those since
    // the last one that did, not since this one.
    final sentFrom = uploadedFrom ?? state.uploadedFrom ?? state.since ?? 0;
    await syncPreferenceRepository.save(
      state
        ..since = since
        ..rowsSince = rowsSince
        ..restoredAt = null
        ..uploadedFrom = sentFrom
        ..wordsSince = wordsSince ?? state.wordsSince
        ..picksSince = picksSince ?? state.picksSince
        ..daysSince = daysSince ?? state.daysSince
        ..lastSync = lastSync
        ..failingSince = null
        ..failure = null,
    );
    ref.invalidateSelf();
  }

  /// A sync did not go through, for [failure] (see [SyncPreference.failure]).
  Future<void> setFailing(String failure) async {
    await syncPreferenceRepository.update(
      syncId!,
      (row) => row
        ..failingSince ??= DateTime.now().millisecondsSinceEpoch
        ..failure = failure,
    );
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> setSyncOn(bool value) => _choose(state..syncOn = value);

  Future<void> setBooksToo(bool value) => _choose(state..booksToo = value);

  Future<void> setBooksWifiOnly(bool value) =>
      _choose(state..booksWifiOnly = value);

  /// Read back only once it is written: a sync begun before keeps the old row
  /// and writes it over this one at its end.
  Future<void> _choose(SyncPreference chosen) async {
    await syncPreferenceRepository.save(chosen);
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

  Future<void> setCopyBackups(bool value) =>
      _choose(state..copyBackups = value);

  Future<void> setAutoSyncFrequency(int value) =>
      _choose(state..autoSyncFrequency = value);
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
