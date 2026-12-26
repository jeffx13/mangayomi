// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/device_sync_screen.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_app.dart';
import '../../../support/test_db.dart';

class _Controller extends SyncHostController {
  @override
  SyncHostState build() => const SyncHostState();

  @override
  Future<void> start() async =>
      state = const SyncHostState(running: true, port: 53319);

  @override
  Future<void> loadDevices() async {}
}

class _Synching extends Synching {
  final prefs = SyncPreference(syncId: 1);

  @override
  SyncPreference build({required int? syncId}) => prefs;

  @override
  Future<void> setHostEnabled(bool value) async => prefs.hostEnabled = value;

  @override
  Future<void> useThisDeviceAsHost() async =>
      prefs.server = SyncPreference.thisDeviceHost;

  @override
  Future<void> setSyncOn(bool value) async => prefs.syncOn = value;
}

class _Server extends SyncServer {
  /// The host each sync went to.
  static final synced = <String?>[];

  @override
  void build({required int syncId}) => ref.keepAlive();

  @override
  Future<bool> startSync(
    AppLocalizations? l10n,
    bool silent, {
    bool upload = false,
    bool download = false,
    bool bypassRestoreGuard = false,
  }) async {
    final provider = synchingProvider(syncId: syncId);
    synced.add(ref.read(provider).server);
    if (ref.read(provider.notifier) is! _Synching) {
      await ref.read(provider.notifier).setSynced(since: 1, lastSync: 1);
    }
    return true;
  }
}

class _Saver extends FilePickerPlatform {
  Uint8List? saved;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = bytes;
    return Uri.file(fileName);
  }
}

Future<void> _openScreen(
  WidgetTester tester, {
  List<KeptBackup> kept = const [],
  BackupShelf? shelf,
  Synching Function() synching = _Synching.new,
}) async {
  useScreen(tester, const Size(600, 2000));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncHostControllerProvider.overrideWith(_Controller.new),
        synchingProvider(syncId: 1).overrideWith(synching),
        syncServerProvider(syncId: 1).overrideWith(_Server.new),
        keptBackupsProvider.overrideWith((ref) async => kept),
        if (shelf != null)
          syncBackupShelfProvider.overrideWith((ref) async => shelf),
      ],
      child: testApp(const DeviceSyncScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await openTestDb();
  });

  testWidgets('a backup the host keeps can be saved as a file', (tester) async {
    final root = Directory.systemTemp.createTempSync('kept');
    addTearDown(() => root.deleteSync(recursive: true));
    final kept = KeptBackup(
      device: 'A' * 64,
      deviceName: 'Phone',
      name: 'a.backup',
      size: 3,
      sha256: '',
      madeAt: 1,
    );
    final shelf = BackupShelf(root);
    shelf.fileOf(kept)
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    final saver = _Saver();
    FilePickerPlatform.instance = saver;

    await _openScreen(tester, kept: [kept], shelf: shelf);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Restore here'), findsOneWidget);
    await tester.tap(find.text('Save as'));
    await pumpUntil(tester, () => saver.saved != null);

    expect(saver.saved, [1, 2, 3]);
  });

  testWidgets('a device that starts to host puts its library there', (
    tester,
  ) async {
    _Server.synced.clear();
    await _openScreen(tester);
    await tester.tap(find.text('Host sync on this device'));
    await tester.pumpAndSettle();
    expect(_Server.synced, [SyncPreference.thisDeviceHost]);
  });

  testWidgets('sync stays on once the first one is through', (tester) async {
    await _openScreen(tester, synching: Synching.new);
    await tester.tap(find.text('Host sync on this device'));
    SyncPreference? stored() => isar.syncPreferences.getSync(1);
    await pumpUntil(tester, () => stored()?.lastSync != null);
    expect(stored()!.syncOn, isTrue);
  });

  testWidgets('a host that fails to pair elsewhere goes on hosting', (
    tester,
  ) async {
    final synching = _Synching()..prefs.hostEnabled = true;
    Future<bool>? joined;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncHostControllerProvider.overrideWith(_Controller.new),
          synchingProvider(syncId: 1).overrideWith(() => synching),
        ],
        child: testApp(
          Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () => joined = joinHost(
                  context,
                  ref,
                  const PairingInvite(
                    addresses: ['https://127.0.0.1:1'],
                    fingerprint: 'AB',
                    code: 'K7Q2-M9XD-4TPA',
                  ),
                ),
                child: const Text('join'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop hosting'));
    var done = false;
    unawaited(joined!.then((_) => done = true));
    await pumpUntil(tester, () => done);

    expect(await joined, isFalse);
    expect(synching.prefs.hostEnabled, isTrue);
    // The toast that says why goes by itself.
    await tester.pump(const Duration(seconds: 30));
  });
}
