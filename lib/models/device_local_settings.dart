import 'package:mangayomi/models/settings.dart';

// Settings that describe this device (its folders, hardware, screen and
// engines) and so are neither uploaded, nor replaced by a pulled blob, nor
// replaced by a restore. Reading and playback preferences are not here: they
// describe the reader and follow them across devices.
const deviceLocalSettingsKeys = {
  // Folders and paths.
  'localFolders',
  'namedLocalFolders',
  'removedLocalFolders',
  'downloadLocation',
  'earlierDownloadLocations',
  'autoBackupLocation',
  'booksFolderName',
  'lastTrackerLibraryLocation',
  'extensionServerPath',
  // Engines, and the browser identity that Cloudflare cookies are tied to.
  'androidProxyServer',
  'jrePath',
  'autoStartExtensionServerOnLaunch',
  'userAgent',
  'externalBrowser',
  'enableDiscordRpc',
  // The lock guards this device; another one must not switch it off or on.
  'appLockEnabled',
  'appLockDelayMinutes',
  'secureScreen',
  'hideNotificationContent',
  // The password is in this device's secure storage, and the schedule runs
  // here.
  'backupEncryptionEnabled',
  'startDatebackup',
  'backupFrequency',
  // Decoder, hardware and screen.
  'hwdecMode',
  'enableHardwareAcceleration',
  'enableGpuNext',
  'useYUV420P',
  'useMpvConfig',
  'pipOnLeave',
  'keepAudioInBackground',
  'readerOrientation',
  'readerScreenBrightness',
  'volumeKeysPaging',
  'volumeKeysInverted',
  'forceLandscapePlayer',
  // What the player last used here.
  'playerVolume',
  'playerBrightness',
  'playerVideoFit',
  'playerVideoFilters',
  // Window fullscreen on a computer; on a phone, landscape for the player and
  // the status bar for the reader.
  'fullScreenPlayer',
  'fullScreenReader',
  // A phone and a computer read with different settings.
  'bookReaderOptions',
  // Each device indexes its own book files.
  'booksLibraryVersion',
  // Device state.
  'appUiScale',
  'downloadQueuePaused',
  'keepScreenOnWhileDownloading',
  'incognitoMode',
  'skippedAppVersion',
  'checkForAppUpdates',
  'onboardingCompleted',
  'updatesLastSeenAt',
  // Each device runs its own schedule.
  'lastAutoLibraryUpdate',
  'autoLibraryUpdateCursor',
};

// Lists keyed by this device's own title, chapter or category ids. A restore
// brings its own titles with these ids, so only sync keeps them local.
const titleKeyedSettingsKeys = {
  'libraryLastCategoryIdMangas',
  'libraryLastCategoryIdAnime',
  'libraryLastCategoryIdNovel',
  'defaultMangaCategory',
  'defaultAnimeCategory',
  'defaultNovelCategory',
  'sortChapterList',
  'chapterFilterDownloadedList',
  'chapterFilterUnreadList',
  'chapterFilterBookmarkedList',
  'updateErrorsList',
  'personalReaderModeList',
  'downloadQueueOrder',
  'filterScanlatorList',
  'personalPageModeList',
  'autoScrollPages',
  'chapterNumberDisplayMangaIds',
  'downloadNewChaptersCategories',
  'downloadNewChaptersExcludedCategories',
};

// This device's connection, and what it loads over it. A restore brings these
// back, so that only sync keeps them local too.
const connectionSettingsKeys = {
  'downloadedOnlyMode',
  'downloadOnlyOnWifi',
  'autoLibraryUpdateInterval',
  'autoLibraryUpdateWifiOnly',
  'allowConcurrentDownloads',
  'concurrentDownloads',
  'downloadDelaySeconds',
  'btServerPort',
  'cfProxyUrl',
  'doHEnabled',
  'doHProviderId',
  'customDohUrl',
};

const syncLocalSettingsKeys = {
  ...deviceLocalSettingsKeys,
  ...titleKeyedSettingsKeys,
  ...connectionSettingsKeys,
};

/// What other devices get of [settings]: none of this device's own values,
/// nor its session cookies.
Map<String, dynamic> sharedSettings(Settings settings) {
  final json = settings.toJson()..['cookiesList'] = [];
  syncLocalSettingsKeys.forEach(json.remove);
  return json;
}

/// What is sent of [settings]: [sharedSettings], and those that an older app
/// takes from here and would reset if they were missing, which would allow
/// its downloads over cellular.
Map<String, dynamic> settingsToSend(Settings settings) {
  final json = settings.toJson();
  return {
    ...sharedSettings(settings),
    for (final key in {...connectionSettingsKeys, 'fullScreenReader'})
      key: json[key],
  };
}

/// [incoming] with this device's values for [keys] and its row id kept.
Settings keepLocalSettings(
  Settings incoming,
  Settings current,
  Set<String> keys,
) {
  final merged = incoming.toJson();
  final local = current.toJson();
  for (final key in keys) {
    merged[key] = local[key];
  }
  return Settings.fromJson(merged)..id = current.id;
}
