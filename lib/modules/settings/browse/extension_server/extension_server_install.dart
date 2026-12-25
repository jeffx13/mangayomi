import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_release.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_release_service.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_utils.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/m_extension_server.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:path/path.dart' as path;

/// The Mihon server's files on this computer: where they are and which
/// version, and fetching or linking them. A download goes on after [dispose].
class ExtensionServerInstall extends ChangeNotifier {
  ExtensionServerInstall(this._server);

  final MExtensionServerPlatform _server;

  bool isChecking = true;
  bool isDownloading = false;
  String jrePath = '';
  bool jreExists = false;
  String serverPath = '';
  bool serverExists = false;
  String installedVersion = '';
  String latestVersion = '';
  String releaseCheckMessage = '';
  int totalBytes = 0;
  int receivedBytes = 0;

  /// The folder chosen to install into, or to look for the files in.
  String directory = '';
  ExtensionServerRelease? _latest;
  bool _disposed = false;

  bool get isInstalled => serverExists && jreExists;

  bool get hasUpdate =>
      isInstalled &&
      _latest != null &&
      compareVersions(installedVersion, _latest!.version) < 0;

  bool get canDownloadOrUpdate =>
      !isDownloading && _latest != null && (!isInstalled || hasUpdate);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  /// Looks at the files the settings name and asks for the latest release.
  Future<void> refresh(AppLocalizations l10n) async {
    isChecking = true;
    _changed();
    try {
      final settings = settingsRepository.currentOrNull;
      final jre = settings?.jrePath ?? '';
      final jar = settings?.extensionServerPath ?? '';
      final hasJre = jre.isNotEmpty && await File(jre).exists();
      final hasJar = jar.isNotEmpty && await File(jar).exists();
      final installed = hasJre && hasJar
          ? resolveInstalledExtensionServerVersion(jar)
          : '';
      ExtensionServerRelease? release;
      var message = '';
      try {
        release = await ExtensionServerReleaseService.fetchLatestRelease();
        if (hasJre &&
            hasJar &&
            release != null &&
            compareVersions(installed, release.version) >= 0) {
          message = l10n.no_newer_proxy_server_release_available;
        }
      } catch (_) {
        message = l10n.could_not_check_proxy_server_updates;
      }
      if (_disposed) return;
      directory =
          extensionServerDirectoryFromPaths(
            jrePath: jre,
            extensionServerPath: jar,
          ) ??
          '';
      jrePath = jre;
      serverPath = jar;
      jreExists = hasJre;
      serverExists = hasJar;
      installedVersion = installed;
      _latest = release;
      latestVersion = release?.version ?? '';
      releaseCheckMessage = message;
    } catch (error, stack) {
      if (error is! FileSystemException) {
        CrashReports.record(
          source: 'ExtensionServerStatus',
          error: error,
          stack: stack,
        );
      }
      releaseCheckMessage = l10n.could_not_check_proxy_server_updates;
    }
    isChecking = false;
    _changed();
  }

  Future<void> downloadOrUpdate(AppLocalizations l10n) async {
    final release = _latest;
    if (release == null) return;
    isDownloading = true;
    receivedBytes = 0;
    totalBytes = 0;
    _changed();
    final wasInstalled = isInstalled;
    Directory? tempDir;
    try {
      tempDir = await Directory.systemTemp.createTemp('extension-server-');
      final bundleZip = File(path.join(tempDir.path, release.assetName));
      await ExtensionServerReleaseService.downloadBundle(
        release: release,
        destinationZip: bundleZip,
        onProgress: (received, total) {
          receivedBytes = received;
          totalBytes = total;
          _changed();
        },
      );
      final installDir = directory.isNotEmpty
          ? Directory(directory)
          : await _defaultDirectory();
      await _server.stopServer();
      await _install(bundleZip, installDir, l10n);
      await _startServerAndRefresh(l10n);
      botToast(l10n.extension_server_files_ready);
    } catch (error, stack) {
      CrashReports.record(
        source: 'ExtensionServerScreen',
        error: error,
        stack: stack,
      );
      if (!_disposed) {
        botToast(l10n.extension_server_action_failed, second: 5);
      }
      if (wasInstalled) {
        await _startServerAndRefresh(l10n);
      } else {
        await refresh(l10n);
      }
    } finally {
      if (tempDir != null && await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
      isDownloading = false;
      _changed();
    }
  }

  Future<void> chooseDirectory(AppLocalizations l10n) async {
    final initialDirectory = directory.isNotEmpty
        ? directory
        : (await _defaultDirectory()).path;
    final selected = await FilePicker.getDirectoryPath(
      dialogTitle: l10n.select_extension_server_folder,
      initialDirectory: initialDirectory,
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    if (_disposed || selected == null || selected.isEmpty) return;
    directory = selected;
    _changed();
  }

  /// Takes into use the files already in [directory].
  Future<void> useExisting(AppLocalizations l10n) async {
    final installDir = directory.isEmpty ? null : Directory(directory);
    if (installDir == null || !await installDir.exists()) {
      botToast(l10n.selected_folder_does_not_exist, second: 5);
      return;
    }
    final found = await _find(installDir);
    if (found == null) {
      botToast(
        l10n.no_extension_server_files_found_in_selected_folder,
        second: 5,
      );
      return;
    }
    await _keep(found, installDir.path);
    await _server.stopServer();
    await _startServerAndRefresh(l10n);
    botToast(l10n.extension_server_files_linked);
  }

  Future<Directory> _defaultDirectory() =>
      StorageProvider().getExtensionServerDirectory();

  Future<void> _install(
    File bundleZip,
    Directory installDir,
    AppLocalizations l10n,
  ) async {
    final target = await ExtensionServerReleaseService.replaceInstall(
      installDir,
      (staging) async {
        await ExtensionServerReleaseService.extractArchive(bundleZip, staging);
        if (await _find(staging) == null) {
          throw Exception(l10n.downloaded_bundle_missing_expected_files);
        }
      },
    );
    await _keep((await _find(target))!, target.path);
  }

  /// The Java to run and the server's jar in [root], when it holds both.
  Future<({String jre, String jar})?> _find(Directory root) async {
    final jre = await findExtensionServerJavaExecutable(root);
    final jar = await findExtensionServerJar(root);
    return jre == null || jar == null ? null : (jre: jre, jar: jar);
  }

  Future<void> _keep(
    ({String jre, String jar}) files,
    String installDirectory,
  ) async {
    if (!Platform.isWindows) {
      await Process.run('chmod', ['+x', files.jre]);
    }
    settingsRepository.update(
      (s) => s
        ..jrePath = files.jre
        ..extensionServerPath = files.jar,
    );
    directory = installDirectory;
    _changed();
  }

  Future<void> _startServerAndRefresh(AppLocalizations l10n) async {
    await _server.startServer();
    await refresh(l10n);
  }
}
