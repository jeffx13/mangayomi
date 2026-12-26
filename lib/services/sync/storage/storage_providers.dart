// What a sync through a storage is made of, and connecting to one.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Client;
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/services/sync/storage/drive_storage.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/sync/storage/storage_sign_in.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/storage/webdav_storage.dart';
import 'package:mangayomi/services/sync_host/host_row.dart';
import 'package:mangayomi/services/sync_host/isar_sync_store.dart';
import 'package:mangayomi/services/sync_host/peer_pairing.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

/// The engine's rows for the storage synced through, in a database of their
/// own, emptied when the storage changes.
final syncStorageStoreProvider =
    FutureProvider<({SyncStore store, Future<void> Function() clear})>((
      ref,
    ) async {
      ref.keepAlive();
      final dir = await StorageProvider().getDatabaseDirectory();
      final db = await Isar.open(
        [HostRowSchema],
        directory: dir!.path,
        name: 'tabiyomiSyncStorage',
        inspector: false,
      );
      ref.onDispose(db.close);
      return (
        store: IsarSyncStore(db) as SyncStore,
        clear: () => db.writeTxn(() => db.hostRows.clear()),
      );
    });

WebDavStorage webDavStorage(WebDavSignIn signIn) => WebDavStorage(
  address: WebDavStorage.parseAddress(signIn.address)!,
  user: signIn.user,
  password: signIn.password,
  basic: signIn.basic,
  client: storageHttpClient(),
);

/// For a storage: the native client sends none of WebDAV's own methods.
Client storageHttpClient() => MClient.httpClient(
  reqcopyWith: {
    'useDartHttpClient': true,
    'timeout': 300,
    'connectTimeout': 15,
  },
  dnsSettings: MClient.dnsOf(MClient.dohProvider),
);

/// Google's client for this platform; null hides Google Drive.
final googleClientProvider = Provider<GoogleClient?>(
  (ref) => GoogleClient.of(isIos: isIOS),
);

/// The storage synced through, kept for the app's run: a digest sign-in goes
/// on with the same challenge.
final syncStorageProvider = FutureProvider<SyncStorage>((ref) async {
  ref.keepAlive();
  final kind = ref.watch(
    synchingProvider(syncId: 1).select((p) => (p.storage, p.server)),
  );
  if (kind.$1 == SyncPreference.googleDrive) {
    final client = ref.read(googleClientProvider);
    final signIn = await DriveSignIn.load();
    if (client == null || signIn == null) throw signInAgain;
    final http = storageHttpClient();
    return DriveStorage(DriveTokens(client, signIn.refreshToken, http), http);
  }
  final signIn = await WebDavSignIn.load();
  if (signIn == null) throw const StorageRefused(StorageProblem.signIn);
  return webDavStorage(signIn);
});

final syncStorageDeviceProvider = FutureProvider<({String id, String name})>((
  ref,
) async {
  ref.keepAlive();
  return (id: await storageDeviceId(), name: await thisDeviceName());
});

/// This device's name and those of the others it has read from.
final storageNamesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  // A sync may have read of a device that is new.
  ref.watch(synchingProvider(syncId: 1).select((p) => p.lastSync));
  final store = await ref.watch(syncStorageStoreProvider.future);
  final device = await ref.watch(syncStorageDeviceProvider.future);
  return {device.name, ...StorageSync.namesIn(store.store)}.toList();
});

/// The devices whose files lie in the storage, as it says now.
final storageDevicesProvider = FutureProvider.autoDispose<List<StorageDevice>>(
  (ref) async => (await openStorageSync(ref)).devices(),
  // Said on the sheet, with a button to try again.
  retry: (_, _) => null,
);

/// [problem], a [StorageProblem]'s name, in words.
String storageProblemText(AppLocalizations l10n, String problem) =>
    switch (StorageProblem.values.asNameMap()[problem]) {
      StorageProblem.certificate => l10n.storage_certificate,
      StorageProblem.signIn => l10n.storage_sign_in,
      StorageProblem.forbidden => l10n.storage_forbidden,
      StorageProblem.notFound => l10n.storage_not_found,
      StorageProblem.notStorage => l10n.storage_not_webdav,
      StorageProblem.conflict => l10n.storage_conflict,
      StorageProblem.locked => l10n.storage_locked,
      StorageProblem.full => l10n.storage_full,
      StorageProblem.expired => l10n.drive_signed_out,
      StorageProblem.notSignedIn => l10n.drive_not_signed_in,
      StorageProblem.busy => l10n.drive_busy,
      StorageProblem.other || null => l10n.storage_other,
    };

/// A sync through [syncStorageProvider], for one run.
Future<StorageSync> openStorageSync(Ref ref) async {
  final storage = await ref.read(syncStorageProvider.future);
  final device = await ref.read(syncStorageDeviceProvider.future);
  final store = await ref.read(syncStorageStoreProvider.future);
  return StorageSync(
    storage: storage,
    store: store.store,
    deviceId: device.id,
    deviceName: device.name,
  );
}
