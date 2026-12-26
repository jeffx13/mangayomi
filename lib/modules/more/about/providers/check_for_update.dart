import 'dart:convert';
import 'dart:io' show HttpException;

import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/device_description.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'check_for_update.g.dart';

@riverpod
class CheckForAppUpdates extends _$CheckForAppUpdates {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.checkForAppUpdates ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.checkForAppUpdates = value);
  }
}

/// A file of a release, and its size in bytes.
class UpdateAsset {
  final String url;
  final int size;

  const UpdateAsset(this.url, {this.size = 0});
}

/// A release newer than the running version.
class UpdateInfo {
  final String version;
  final String notes;
  final String pageUrl;
  final List<UpdateAsset> assets;
  final DateTime? publishedAt;

  const UpdateInfo({
    required this.version,
    required this.notes,
    required this.pageUrl,
    this.assets = const [],
    this.publishedAt,
  });

  bool get isPreRelease => version.contains('-');
}

/// The APK for the first of [abis] it comes in, or any APK when none names
/// one of them.
UpdateAsset? pickApk(List<UpdateAsset> assets, List<String> abis) {
  final apks = assets
      .where((asset) => asset.url.toLowerCase().endsWith('.apk'))
      .toList();
  for (final abi in abis) {
    for (final apk in apks) {
      if (apk.url.toLowerCase().contains(abi.toLowerCase())) return apk;
    }
  }
  return apks.firstOrNull;
}

/// How long Later keeps a version from being offered at launch.
const laterLasts = Duration(days: 3);

/// Whether [version] was put off with Later not long before [now].
bool putOffLately(Settings settings, String version, DateTime now) {
  final at = settings.skippedAppVersionAt;
  return version == settings.skippedAppVersion &&
      at != null &&
      now.difference(DateTime.fromMillisecondsSinceEpoch(at)) < laterLasts;
}

/// The update to offer at launch: none while checking is off, for a version
/// just put off with Later, or before the release has this device's file.
@riverpod
Future<UpdateInfo?> checkForUpdate(Ref ref) async {
  if (!ref.read(checkForAppUpdatesProvider)) return null;
  // Quiet at launch: a failed check waits for the next one.
  final UpdateInfo? update;
  try {
    update = await _getUpdateIfAvailable();
  } catch (_) {
    return null;
  }
  if (update != null &&
      putOffLately(
        settingsRepository.current,
        update.version,
        DateTime.now(),
      )) {
    return null;
  }
  return update;
}

/// The latest release where it is newer than the running one;
/// [requireAssets] also asks for this device's file.
Future<UpdateInfo?> _getUpdateIfAvailable({bool requireAssets = true}) async {
  final info = await PackageInfo.fromPlatform();
  final latest = await _fetchLatestRelease();
  if (latest == null) {
    return null;
  }
  if (compareVersions(appVersion(info), latest.version) >= 0) {
    return null;
  }
  if (requireAssets && !_hasPlatformAssets(latest.assets)) {
    return null;
  }
  return latest;
}

/// A release's files are attached one by one while CI still builds.
bool _hasPlatformAssets(List<UpdateAsset> assets) {
  if (assets.isEmpty) return false;

  final assetUrls = assets.map((asset) => asset.url.toLowerCase()).toList();

  if (isAndroid) {
    return assetUrls.any((url) => url.endsWith('.apk'));
  } else if (isIOS) {
    return assetUrls.any((url) => url.endsWith('.ipa'));
  } else if (isMacOS) {
    return assetUrls.any((url) => url.endsWith('.dmg') || url.endsWith('.pkg'));
  } else if (isWindows) {
    return assetUrls.any(
      (url) =>
          url.endsWith('.exe') ||
          url.endsWith('.msix') ||
          (url.endsWith('.zip') && url.contains('windows')),
    );
  } else if (isLinux) {
    return assetUrls.any(
      (url) =>
          url.endsWith('.appimage') ||
          url.endsWith('.deb') ||
          url.endsWith('.rpm') ||
          (url.endsWith('.zip') && url.contains('linux')),
    );
  }
  return true;
}

/// The check asked for in About: a skipped version counts, and so does a
/// release without this device's file yet, for its page. Throws on failure.
Future<UpdateInfo?> performManualUpdateCheck() =>
    _getUpdateIfAvailable(requireAssets: false);

/// Null when there is no release yet, test builds aside, or it has no version.
/// Throws when GitHub can't be asked.
Future<UpdateInfo?> _fetchLatestRelease() async {
  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
  final res = await http.get(
    Uri.parse('https://api.github.com/repos/$appRepository/releases/latest'),
    headers: {'Accept': 'application/vnd.github.v3+json'},
  );
  if (res.statusCode == 404) return null;
  if (res.statusCode != 200) {
    throw HttpException('GitHub answered ${res.statusCode}');
  }
  final release = jsonDecode(res.body) as Map<String, dynamic>;
  final tagName =
      (release['tag_name'] as String?) ?? (release['name'] as String?) ?? '';
  final cleanVersion = tagName
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split('+')
      .first;
  if (cleanVersion.isEmpty) return null;

  final body = (release['body'] as String?) ?? '';
  final htmlUrl = (release['html_url'] as String?) ?? '';
  final rawAssets = release['assets'] as List<dynamic>? ?? [];
  final assets = <UpdateAsset>[
    for (final asset in rawAssets.cast<Map<String, dynamic>>())
      if (asset['browser_download_url'] case final Object url)
        UpdateAsset('$url', size: (asset['size'] as num?)?.toInt() ?? 0),
  ];

  return UpdateInfo(
    version: cleanVersion,
    notes: body,
    pageUrl: htmlUrl,
    assets: assets,
    publishedAt: DateTime.tryParse((release['published_at'] as String?) ?? '')
        ?.toLocal(),
  );
}
