import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_release.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_utils.dart';
import 'package:mangayomi/utils/save_download.dart';
import 'package:path/path.dart' as path;

class ExtensionServerReleaseService {
  const ExtensionServerReleaseService._();

  /// The latest release's bundle for this system; null when none fits.
  static Future<ExtensionServerRelease?> fetchLatestRelease() async {
    final assetName = extensionServerAssetNameForCurrentPlatform();
    if (assetName == null) return null;
    final client = http.Client();
    try {
      final response = await client.get(
        Uri.parse(extensionServerReleaseApiUrl),
        headers: const {'Accept': 'application/vnd.github+json'},
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Failed to check extension server releases (${response.statusCode}).',
        );
      }
      final releases = jsonDecode(response.body) as List;
      for (final item in releases) {
        final release = item as Map<String, dynamic>;
        final isDraftOrPrerelease =
            (release['draft'] as bool? ?? false) ||
            (release['prerelease'] as bool? ?? false);
        if (isDraftOrPrerelease) continue;
        final assets = (release['assets'] as List?) ?? const [];
        for (final assetItem in assets) {
          final asset = assetItem as Map<String, dynamic>;
          if (asset['name'] == assetName) {
            return ExtensionServerRelease(
              version: resolveExtensionServerReleaseVersion(release),
              assetName: assetName,
              downloadUrl: asset['browser_download_url'].toString(),
            );
          }
        }
      }
      return null;
    } finally {
      client.close();
    }
  }

  static Future<void> downloadBundle({
    required ExtensionServerRelease release,
    required File destinationZip,
    required void Function(int receivedBytes, int totalBytes) onProgress,
  }) async {
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(release.downloadUrl));
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Failed to download bundle (${response.statusCode})',
        );
      }
      final total = response.contentLength ?? 0;
      onProgress(0, total);
      await saveDownload(
        response.stream,
        destinationZip,
        onReceived: (received) => onProgress(received, total),
      );
    } finally {
      client.close();
    }
  }

  /// Refuses entries that would land outside [installDir] (Zip Slip).
  static Future<void> extractArchive(
    File archiveFile,
    Directory installDir,
  ) async {
    final archivePath = archiveFile.path;
    final installPath = installDir.path;
    await Isolate.run(() async {
      final bytes = await File(archivePath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      for (final file in archive.files) {
        final outputPath = path.normalize(path.join(installPath, file.name));
        if (!path.isWithin(installPath, outputPath) &&
            outputPath != installPath) {
          continue;
        }
        if (file.isFile) {
          final extractedFile = File(outputPath);
          await extractedFile.parent.create(recursive: true);
          await extractedFile.writeAsBytes(file.content as List<int>);
        } else {
          await Directory(outputPath).create(recursive: true);
        }
      }
    });
  }

  /// Fills a staging folder with [populate], then swaps it in inside [chosen]; a
  /// failure leaves the old install untouched. Returns the install folder.
  static Future<Directory> replaceInstall(
    Directory chosen,
    Future<void> Function(Directory staging) populate,
  ) async {
    final target = extensionServerInstallDirectory(chosen);
    final staging = Directory('${target.path}.new');
    try {
      if (await staging.exists()) await deleteDirectoryWithRetry(staging);
      await staging.create(recursive: true);
      await populate(staging);
      if (await target.exists()) await deleteDirectoryWithRetry(target);
      await staging.rename(target.path);
    } catch (_) {
      if (await staging.exists()) await deleteDirectoryWithRetry(staging);
      rethrow;
    }
    return target;
  }

  /// Retries on Windows, where a file just closed can still be locked.
  static Future<void> deleteDirectoryWithRetry(Directory directory) async {
    const retryCount = 5;
    for (var attempt = 0; attempt < retryCount; attempt++) {
      try {
        await directory.delete(recursive: true);
        break;
      } catch (e) {
        if (!Platform.isWindows || attempt == retryCount - 1) {
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }
  }
}
