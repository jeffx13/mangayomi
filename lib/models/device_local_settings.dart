import 'package:collection/collection.dart';
import 'package:mangayomi/models/settings.dart';

// What describes this device: not uploaded, pulled or restored (but for
// [newInstallKeys]). Reading and playback preferences follow the reader.
const deviceLocalSettingsKeys = {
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
  'userAgent',
  'externalBrowser',
  'enableDiscordRpc',
  // The lock guards this device; another one must not switch it off or on.
  'appLockEnabled',
  'appLockDelayMinutes',
  'secureScreen',
  'hideNotificationContent',
  // This device asked for them, and has the permission.
  'notifyNewChapters',
  'newChapterNotificationsOffered',
  // The password is in this device's secure storage, and the schedule runs
  // here.
  'backupEncryptionEnabled',
  'startDatebackup',
  'backupFrequency',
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
  'playerVolume',
  'playerBrightness',
  'playerVideoFit',
  'playerVideoFilters',
  // Window fullscreen on a computer; on a phone, landscape for the player and
  // the status bar for the reader.
  'fullScreenPlayer',
  'fullScreenReader',
  // A phone and a computer read with different settings; what was set up for
  // the lookup and read aloud travels as lookupOptions.
  'bookReaderOptions',
  // Which buttons fit a screen.
  'barButtons',
  'barNames',
  'appUiScale',
  'tabBarStyle',
  'downloadQueuePaused',
  'keepScreenOnWhileDownloading',
  'incognitoMode',
  'skippedAppVersion',
  'skippedAppVersionAt',
  'checkForAppUpdates',
  'onboardingCompleted',
  'missingSourcesPutOff',
  'readerLockExplained',
  'updatesLastSeenAt',
  'sheetTabs',
  'changedSettings',
  'backupSignIns',
  'sourceCheckReport',
  // Each device runs its own schedule.
  'lastAutoLibraryUpdate',
  'libraryCheckedAt',
  'autoLibraryUpdateCursor',
};

// Those of them a person chooses. A restore brings each that nobody has set
// here yet, as after a new install.
const newInstallKeys = {
  'androidProxyServer',
  'enableDiscordRpc',
  'appLockDelayMinutes',
  'secureScreen',
  'hideNotificationContent',
  'backupEncryptionEnabled',
  'startDatebackup',
  'backupFrequency',
  'pipOnLeave',
  'keepAudioInBackground',
  'readerOrientation',
  'volumeKeysPaging',
  'volumeKeysInverted',
  'forceLandscapePlayer',
  'playerVideoFit',
  'playerVideoFilters',
  'fullScreenPlayer',
  'fullScreenReader',
  'bookReaderOptions',
  'barButtons',
  'barNames',
  'appUiScale',
  'tabBarStyle',
  'keepScreenOnWhileDownloading',
  'checkForAppUpdates',
  'readerLockExplained',
  'updatesLastSeenAt',
};

/// The [newInstallKeys] that nobody has set in [settings] yet.
Set<String> notYetSet(Settings settings) {
  final now = settings.toJson(), first = Settings().toJson();
  const same = DeepCollectionEquality();
  return {
    for (final key in newInstallKeys)
      if (now[key] == null || same.equals(now[key], first[key])) key,
  };
}

// Lists keyed by this device's own title, chapter or category ids. A restore
// brings its own titles with these ids, so only sync keeps them local.
const titleKeyedSettingsKeys = {
  ...categoryKeyedSettingsKeys,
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
  'longStripTitles',
  'mutedNotificationTitles',
};

const categoryKeyedSettingsKeys = {
  'libraryLastCategoryIdMangas',
  'libraryLastCategoryIdAnime',
  'libraryLastCategoryIdNovel',
  'defaultMangaCategory',
  'defaultAnimeCategory',
  'defaultNovelCategory',
  'downloadNewChaptersCategories',
  'downloadNewChaptersExcludedCategories',
};

// This device's connection, and what it loads over it. A restore brings these
// back, so that only sync keeps them local too.
const connectionSettingsKeys = {
  'downloadedOnlyMode',
  'downloadOnlyOnWifi',
  'downloadRoomGb',
  'downloadAtHoursOnly',
  'downloadHoursFrom',
  'downloadHoursTo',
  'autoLibraryUpdateInterval',
  'autoLibraryUpdateWifiOnly',
  'allowConcurrentDownloads',
  'concurrentDownloads',
  'downloadDelaySeconds',
  'btServerPort',
  'scrubPictures',
  'mobileDataHeight',
  'cfProxyUrl',
  'doHEnabled',
  'doHProviderId',
  'customDohUrl',
};

const syncLocalSettingsKeys = {
  ...deviceLocalSettingsKeys,
  ...titleKeyedSettingsKeys,
  ...connectionSettingsKeys,
  // Says which tab bar a device starts with: a restore brings it back.
  'useFloatingNavigationBar',
};

/// What other devices get of [settings]: none of this device's own values,
/// nor its session cookies.
Map<String, dynamic> sharedSettings(Settings settings) {
  final json = settings.toJson()..['cookiesList'] = [];
  syncLocalSettingsKeys.forEach(json.remove);
  // Never set up here: sent as null it would erase what another device set up.
  for (final key in ['lookupOptions', 'learningOptions']) {
    if (json[key] == null) json.remove(key);
  }
  return json;
}

/// With those an older app takes from here and would reset if missing, which
/// would allow its downloads over cellular.
Map<String, dynamic> settingsToSend(Settings settings) {
  final json = settings.toJson();
  return {
    ...sharedSettings(settings),
    for (final key in {
      ...connectionSettingsKeys,
      'fullScreenReader',
      'useFloatingNavigationBar',
    })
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
