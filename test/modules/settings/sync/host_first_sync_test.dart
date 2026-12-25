// ignore_for_file: depend_on_referenced_packages
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/device_sync_screen.dart';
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
  void setSyncOn(bool value) => prefs.syncOn = value;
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
    synced.add(ref.read(synchingProvider(syncId: syncId)).server);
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
}) async {
  useScreen(tester, const Size(600, 2000));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        syncHostControllerProvider.overrideWith(_Controller.new),
        synchingProvider(syncId: 1).overrideWith(_Synching.new),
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
    await _openScreen(tester);
    await tester.tap(find.text('Host sync on this device'));
    await tester.pumpAndSettle();
    expect(_Server.synced, [SyncPreference.thisDeviceHost]);
  });
}
