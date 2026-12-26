import 'package:isar_community/isar.dart';
import 'package:mangayomi/utils/constant.dart';
part 'settings.g.dart';
part 'settings_types.dart';

/// The color set of a new install: Tabiyomi's own, in the list of
/// flex_scheme_color_state_provider.dart.
const defaultSchemeIndex = 67;

/// Mangayomi fails on a color set it does not have, so the app's own go under
/// `colorSet` and `flexSchemeColorIndex` says its default.
int _olderColorSet(int index) => index < defaultSchemeIndex ? index : 2;

@collection
@Name("Settings")
class Settings {
  Id? id;

  int? updatedAt;

  @enumerated
  late DisplayType displayType;

  int? libraryFilterMangasDownloadType;

  int? libraryFilterMangasUnreadType;

  int? libraryFilterMangasStartedType;

  int? libraryFilterMangasBookMarkedType;

  List<String>? libraryFilterMangasSourceIds;

  List<String>? libraryFilterAnimeSourceIds;

  List<String>? libraryFilterNovelSourceIds;

  /// What each History tab is filtered to, as JSON (HistoryFilters).
  String? historyFilters;
  String? updatesFilters;

  bool? libraryShowCategoryTabs;

  bool? libraryDownloadedChapters;

  bool? libraryShowLanguage;

  bool? libraryShowNumbersOfItems;

  bool? libraryShowContinueReadingButton;

  bool? libraryLocalSource;

  SortLibraryManga? sortLibraryManga;

  List<SortChapter>? sortChapterList;

  /// The chapter order of each kind's titles that have none of their own.
  SortChapter? defaultMangaChapterSort;
  SortChapter? defaultNovelChapterSort;
  SortChapter? defaultAnimeChapterSort;

  List<ChapterFilterDownloaded>? chapterFilterDownloadedList;

  List<ChapterFilterUnread>? chapterFilterUnreadList;

  List<ChapterFilterBookmarked>? chapterFilterBookmarkedList;

  double? flexColorSchemeBlendLevel;
  double? appUiScale;

  String? dateFormat;

  int? relativeTimesTamps;

  int? flexSchemeColorIndex;

  /// The user's own color (ARGB), kept while a color set is in use.
  int? themeSeedColor;

  /// Whether [themeSeedColor] colors the app instead of a color set.
  bool? useThemeSeedColor;

  /// Whether a title's page takes its buttons and links from its cover.
  bool? accentFromCovers;

  bool? themeIsDark;

  bool? followSystemTheme;

  bool? incognitoMode;

  /// Null on an install older than the first-run screen, which counts as done.
  bool? onboardingCompleted;

  /// Installing the library's missing sources was put off: a line in the
  /// library says so until they are installed or it is closed.
  bool? missingSourcesPutOff;

  bool? showPagesNumber;

  String? userAgent;

  List<MCookie>? cookiesList;

  /// The last library update's failures, kept so they can be reviewed later.
  List<UpdateError>? updateErrorsList;

  /// How often the library refreshes itself, in hours. 0 (the default) means
  /// never: the library only updates when the user asks it to.
  int? autoLibraryUpdateInterval;

  /// When the last automatic refresh started, as epoch milliseconds. Compared
  /// against [autoLibraryUpdateInterval] to decide whether another one is due.
  int? lastAutoLibraryUpdate;

  /// When new chapters were last looked for, by the person or the app itself,
  /// for each kind by its index; a title's page that loads doesn't count.
  List<int>? libraryCheckedAt;

  /// The last entry an unfinished scheduled refresh got through, to continue
  /// after it. Not part of backups or sync.
  int? autoLibraryUpdateCursor;

  /// Defaults to on: an unattended refresh should not spend mobile data
  /// unasked.
  bool? autoLibraryUpdateWifiOnly;

  /// User's saved searches (per source; each entry carries its sourceId).
  List<SavedSearch>? savedSearchesList;

  /// What manga opened in before [defaultMangaReaderMode], which older apps
  /// still send.
  @enumerated
  late ReaderMode defaultReaderMode;

  /// What manga and long strips open in, null until one is picked.
  @Enumerated(EnumType.ordinal32)
  ReaderMode? defaultMangaReaderMode;

  @Enumerated(EnumType.ordinal32)
  ReaderMode? defaultStripReaderMode;

  List<PersonalReaderMode>? personalReaderModeList;

  bool? animatePageTransitions;

  int? doubleTapAnimationSpeed;

  /// Whether a double tap reads a page panel by panel instead of zooming.
  bool? doubleTapPanels;

  /// [SharpenPages] by its index.
  int? sharpenPages;

  bool? onlyIncludePinnedSources;

  /// What the last check of the sources found, as JSON.
  String? sourceCheckReport;

  bool? pureBlackDarkMode;

  bool? downloadOnlyOnWifi;

  /// What downloads queued by themselves stop at, in GB; 0 is no limit.
  int? downloadRoomGb;

  /// Whether those wait for the hours from and to, in minutes of the day.
  bool? downloadAtHoursOnly;
  int? downloadHoursFrom;
  int? downloadHoursTo;

  bool? saveAsCBZArchive;

  bool? deleteDownloadAfterReading;

  int? concurrentDownloads;
  bool? allowConcurrentDownloads;
  int? downloadDelaySeconds;
  List<int>? downloadQueueOrder;

  String? downloadLocation;

  List<FilterScanlator>? filterScanlatorList;

  bool? autoExtensionsUpdates;

  bool? cropBorders;

  L10nLocale? locale;

  L10nLocale? defaultSubtitleLang;

  @enumerated
  late DisplayType animeDisplayType;

  int? libraryFilterAnimeDownloadType;

  int? libraryFilterAnimeUnreadType;

  int? libraryFilterAnimeStartedType;

  int? libraryFilterAnimeBookMarkedType;

  bool? animeLibraryShowCategoryTabs;

  bool? animeLibraryDownloadedChapters;

  bool? animeLibraryShowLanguage;

  bool? animeLibraryShowNumbersOfItems;

  bool? animeLibraryShowContinueReadingButton;

  bool? animeLibraryLocalSource;

  late SortLibraryManga? sortLibraryAnime;

  int? pagePreloadAmount;

  bool? enableLogs;

  bool? checkForAppUpdates;

  bool? checkForExtensionUpdates;

  bool? developerMode;

  @enumerated
  late ScaleType scaleType;

  @enumerated
  late BackgroundColor backgroundColor;

  List<PersonalPageMode>? personalPageModeList;

  int? startDatebackup;

  int? backupFrequency;

  String? autoBackupLocation;

  bool? usePageTapZones;

  /// Whether the reader's lock has said how to unlock it.
  bool? readerLockExplained;

  List<AutoScrollPages>? autoScrollPages;

  int? markEpisodeAsSeenType;

  int? defaultSkipIntroLength;

  /// The player's fit (a [BoxFit] name), kept from one episode to the next.
  String? playerVideoFit;

  /// Whether a subtitle track is turned on when an episode starts.
  bool? subtitlesOnByDefault;

  int? defaultDoubleTapToSkipLength;

  double? defaultPlayBackSpeed;

  /// The steps and the ends of the slider for a speed.
  double? speedStep;
  double? speedSlowest;
  double? speedFastest;

  /// The time a sleep timer was last set to.
  int? sleepMinutes;

  bool? fullScreenPlayer;

  bool? forceLandscapePlayer;

  bool? updateProgressAfterReading;

  bool? enableAniSkip;

  bool? enableAutoSkip;

  int? aniSkipTimeoutLength;

  bool? webEpisodeInfo;

  bool? blurUnwatchedPictures;

  bool? doHEnabled;

  int? doHProviderId;

  String? customDohUrl;

  String? cfProxyUrl;

  /// A `.desktop` basename, empty for the system default. Device-local.
  String? externalBrowser;

  int? btServerPort;

  bool? fullScreenReader;

  late CustomColorFilter? customColorFilter;

  bool? enableCustomColorFilter;

  @enumerated
  late ColorFilterBlendMode colorFilterBlendMode;

  late PlayerSubtitleSettings? playerSubtitleSettings;

  @enumerated
  late DisplayType mangaHomeDisplayType;

  String? appFontFamily;

  int? mangaGridSize;

  int? animeGridSize;

  int? novelGridSize;

  List<Repo>? mangaExtensionsRepo;

  List<Repo>? animeExtensionsRepo;

  List<Repo>? novelExtensionsRepo;

  String? androidProxyServer;

  String? jrePath;

  String? extensionServerPath;

  bool? useLibass;

  String? hwdecMode;

  bool? enableHardwareAcceleration;

  int? libraryFilterNovelDownloadType;

  int? libraryFilterNovelUnreadType;

  int? libraryFilterNovelStartedType;

  int? libraryFilterNovelBookMarkedType;

  bool? novelLibraryShowCategoryTabs;

  bool? novelLibraryDownloadedChapters;

  bool? novelLibraryShowLanguage;

  bool? novelLibraryShowNumbersOfItems;

  bool? novelLibraryShowContinueReadingButton;

  bool? novelLibraryLocalSource;

  late SortLibraryManga? sortLibraryNovel;

  @enumerated
  late DisplayType novelDisplayType;

  /// Whether [novelDisplayType] was picked under Display.
  bool? novelDisplayChosen;

  int? novelFontSize;

  @enumerated
  late NovelTextAlign novelTextAlign;

  String? novelReaderTheme;

  String? novelReaderTextColor;

  int? novelReaderPadding;

  double? novelReaderLineHeight;

  String? novelFontFamily;

  bool? novelShowScrollPercentage;

  bool? novelRemoveExtraParagraphSpacing;

  bool? novelTapToScroll;

  List<String>? navigationOrder;

  List<String>? hideItems;

  /// Keys the user rebound, as `player.mute=keyId`; see `resolveKeyBindings`.
  List<String>? keyboardShortcuts;

  bool? clearChapterCacheOnAppLaunch;

  String? lastTrackerLibraryLocation;

  bool? showNavDoubleTapTooltip;

  /// The floating switch from before [tabBarStyle]: still says Glass.
  bool? useFloatingNavigationBar;

  /// The [TabBarStyle] picked on this device, by name; null takes the device's.
  String? tabBarStyle;

  /// Shows how many chapters were found since Updates was last opened as a
  /// badge on its navigation icon. On by default.
  bool? showUpdatesBadge;

  /// Epoch milliseconds; the badge counts what was found after it. This device
  /// only.
  int? updatesLastSeenAt;

  /// Category ids, null for the first tab. This device only.
  int? libraryLastCategoryIdMangas;

  /// Where a title added to the library goes: null asks, 0 is no category,
  /// else a category's id.
  int? defaultMangaCategory;

  int? defaultAnimeCategory;

  int? defaultNovelCategory;
  int? libraryLastCategoryIdAnime;
  int? libraryLastCategoryIdNovel;

  /// Whether the palette colors the surfaces too, not only the accent.
  bool? tintSurfacesWithPalette;

  /// Whether a library opens on a row of the series in progress. Null, for a
  /// library saved before the option existed, means on.
  bool? showContinueShelf;

  /// Whether a library lists the filters that are on as chips above its
  /// grid. Null, for a library saved before the option existed, means on.
  bool? showActiveFilterChips;

  /// Whether the video player's gesture guide has been shown once already.
  bool? playerGestureHintSeen;

  /// The series whose chapters are listed by their number ("Chapter 12")
  /// instead of the title the source gives them.
  List<int>? chapterNumberDisplayMangaIds;

  /// The titles whose pages showed them to be long strips where their source
  /// doesn't say so.
  List<int>? longStripTitles;

  /// The tab each sheet of `SheetOf` was last closed on.
  List<int>? sheetTabs;

  /// The settings changed last on this device, the latest first.
  List<String>? changedSettings;

  /// Whether a backup made by hand takes the keys and sign-ins; null, never
  /// chosen, goes by whether backups have a password.
  bool? backupSignIns;

  /// Whether the volume buttons turn the reader's pages (Android, iOS).
  bool? volumeKeysPaging;

  /// Whether volume up turns forward rather than back.
  bool? volumeKeysInverted;

  /// How the readers hold the screen: 0 follows the device, 1 portrait,
  /// 2 landscape.
  int? readerOrientation;

  /// The screen's brightness while a reader is open, from 1 to 100; -1
  /// leaves it to the system.
  int? readerScreenBrightness;

  bool? enableDiscordRpc;

  bool? hideDiscordRpcInIncognito;

  bool? rpcShowReadingWatchingProgress;

  bool? rpcShowTitle;

  bool? rpcShowCoverImage;

  bool? useMpvConfig;

  @enumerated
  late DebandingType debandingType;

  bool? enableGpuNext;

  bool? useYUV420P;

  String? audioPreferredLanguages;

  bool? enableAudioPitchCorrection;

  @enumerated
  late AudioChannel audioChannels;

  int? volumeBoostCap;

  bool? downloadedOnlyMode;

  List<LocalFolder>? namedLocalFolders;

  /// Names of folders the user removed: the titles under them stay hidden
  /// until a folder of that name is added again. Device-local.
  List<String>? removedLocalFolders;

  bool? appLockEnabled;

  int? libraryFilterMangasCompletedType;

  int? libraryFilterAnimeCompletedType;

  int? libraryFilterNovelCompletedType;

  int? libraryFilterMangasTrackingType;

  int? libraryFilterAnimeTrackingType;

  int? libraryFilterNovelTrackingType;

  int? libraryFilterNovelFinishedType;

  bool? keepScreenOnReader;

  int? webtoonSidePadding;

  bool? showPageGaps;

  /// What [markCopiesRead] says, as older apps know it.
  bool? autoReadDuplicateChapters;

  /// Whether a chapter read or marked read marks its copies from other groups
  /// too; null means on, which no stored value of the older field can say.
  bool? markCopiesRead;

  bool? invertColors;

  bool? grayscale;

  double? readerBrightness;

  double? readerContrast;

  double? readerSaturation;

  int? readerNavigationLayout;

  int? backupCompressionLevel;

  bool? backupEncryptionEnabled;

  bool? showNSFW;

  /// Show a small source badge on library covers. Off by default.
  bool? showSourceBadge;

  double? ttsSpeechRate;

  double? ttsPitch;

  /// Whether read-aloud continues into the next chapter; null means on.
  bool? ttsReadOn;

  /// Whether the download queue is paused; it stays paused after a restart.
  bool? downloadQueuePaused;

  /// The app version put off with Later, and when (ms since the epoch).
  String? skippedAppVersion;
  int? skippedAppVersionAt;

  String? ttsLanguage;

  bool? splitWidePages;

  bool? dualPageInvert;
  bool? dualPageRotateToFit;
  bool? dualPageRotateToFitInvert;
  bool? landscapeZoom;
  int? zoomStartPosition;
  bool? navigateToPan;
  int? tappingInversion;
  bool? flashOnPageChange;
  int? flashDuration;
  int? flashInterval;
  int? flashColor;
  bool? showNavigationOverlayOnStart;
  bool? webtoonDisableZoomOut;
  bool? webtoonDoubleTapZoomEnabled;
  int? readerHideThreshold;
  int? chapterSwipeStartAction;
  int? chapterSwipeEndAction;

  // Android TV preferences (null = follow the default).
  bool? autoPlayNextEpisode;

  bool? autoPlayNextFile;
  bool? tvAnimeOnlyOverride;
  bool? tvPlayerStyle;
  bool? tvHomeStyle;
  bool? tvHomeGenreRows;

  bool? doublePageSingleFirstPage;
  bool? doublePageAuto;

  /// The novel reader's own double page auto; unset follows [doublePageAuto].
  bool? novelDoublePageAuto;

  /// Whether a novel without its own reading mode opens paged.
  bool? novelPagedByDefault;

  bool? rememberPlayerVolume;

  /// Whether to enter picture-in-picture when the app leaves the screen
  /// during a video; null means on.
  bool? pipOnLeave;

  /// Whether audio keeps playing, without video, when the app leaves the
  /// screen without picture-in-picture; null means off.
  bool? keepAudioInBackground;

  /// Whether a picture of the place shows while the player's timeline is
  /// dragged; null means on. Device-local: it loads more of a stream.
  bool? scrubPictures;

  /// Leaves the advertising spliced into a stream out of playing and saving it.
  bool? skipStreamAds;

  /// The languages and switched-off sources of the subtitle search, as JSON.
  String? subtitleSearch;

  /// Whether the next server starts by itself where one fails or hangs; null
  /// means off.
  bool? autoServer;

  /// Whether the facts of the stream stand over the video; null means off.
  bool? streamStats;

  /// The highest picture taken over mobile data, in lines; null or 0 for what
  /// the source gives.
  int? mobileDataHeight;

  /// The local folder new books are added to (Add new books to); null means
  /// the app's own.
  String? booksFolderName;

  bool? rememberPlayerBrightness;

  double? playerVolume;

  double? playerBrightness;

  List<int>? playerVideoFilters;

  int? audioDelayMs;

  int? secureScreen;

  int? appLockDelayMinutes;

  /// Unused: strips always slice tall pages. Old backups and apps still have it.
  bool? splitTallImages;

  bool? skipReadChapters;

  bool? skipFilteredChapters;

  bool? skipDuplicateChapters;

  /// Whether going to the next chapter first says which chapter numbers it
  /// skips.
  bool? warnMissingChapters;

  int? deleteAfterReadingSlot;

  bool? deleteBookmarkedAfterReading;

  int? downloadAheadWhileReading;

  int? downloadAheadWhileWatching;

  bool? downloadNewChapters;

  List<int>? downloadNewChaptersCategories;

  List<int>? downloadNewChaptersExcludedCategories;

  bool? libraryUpdateSkipEnded;

  bool? libraryUpdateSkipUnread;

  bool? libraryUpdateSkipNotStarted;
  bool? hideNotificationContent;

  /// Whether new chapters found in the background are announced.
  bool? notifyNewChapters;

  /// Whether the Updates page has offered [notifyNewChapters].
  bool? newChapterNotificationsOffered;

  /// Titles whose new chapters are not announced.
  List<int>? mutedNotificationTitles;

  /// DanmakuOptions as JSON; null until the viewer changes one.
  String? danmakuOptions;

  /// Which buttons the bars of the readers and the player hold, as JSON
  /// (BarButtons); null until one is changed. Device-local.
  String? barButtons;

  /// Whether those buttons stand with their names. Device-local.
  bool? barNames;

  /// The book reader's options (BookReaderOptions) as JSON; null until one
  /// is changed. Device-local: sync doesn't change it.
  String? bookReaderOptions;

  /// What of [bookReaderOptions] a person set up and so travels in backups and
  /// sync (lookupOptionKeys), as JSON; it has the last word over those.
  String? lookupOptions;

  /// LearningOptions as JSON; null until one is changed.
  String? learningOptions;

  /// Which video a download takes from an episode's list: 0 the source's
  /// first, 1 the best, 2 the smallest.
  int? downloadVideoQuality;

  /// Whether the screen stays on while downloads run. Device-local.
  bool? keepScreenOnWhileDownloading;

  /// Download folders used before the current one ("" is the default
  /// folder), still searched for downloads. Device-local.
  List<String>? earlierDownloadLocations;

  Settings({
    this.id = 227,
    this.updatedAt = 0,
    this.displayType = DisplayType.compactGrid,
    this.libraryFilterMangasDownloadType = 0,
    this.libraryFilterMangasUnreadType = 0,
    this.libraryFilterMangasStartedType = 0,
    this.libraryFilterMangasBookMarkedType = 0,
    this.libraryFilterMangasSourceIds,
    this.libraryFilterAnimeSourceIds,
    this.libraryFilterNovelSourceIds,
    this.historyFilters,
    this.updatesFilters,
    this.libraryShowCategoryTabs = false,
    this.libraryDownloadedChapters = false,
    this.libraryShowLanguage = false,
    this.libraryShowNumbersOfItems = false,
    this.libraryShowContinueReadingButton = false,
    this.sortLibraryManga,
    this.sortChapterList,
    this.defaultMangaChapterSort,
    this.defaultNovelChapterSort,
    this.defaultAnimeChapterSort,
    this.chapterFilterDownloadedList,
    this.flexColorSchemeBlendLevel = 10.0,
    this.appUiScale = 1.0,
    this.dateFormat = "M/d/y",
    this.relativeTimesTamps = 2,
    this.flexSchemeColorIndex = defaultSchemeIndex,
    this.themeSeedColor,
    this.useThemeSeedColor = false,
    this.accentFromCovers = true,
    this.themeIsDark = false,
    this.followSystemTheme = true,
    this.incognitoMode = false,
    this.onboardingCompleted,
    this.missingSourcesPutOff,
    this.showPagesNumber = true,
    this.userAgent = defaultUserAgent,
    this.cookiesList,
    this.updateErrorsList,
    this.savedSearchesList,
    this.defaultReaderMode = ReaderMode.vertical,
    this.defaultMangaReaderMode,
    this.defaultStripReaderMode,
    this.personalReaderModeList,
    this.animatePageTransitions = true,
    this.doubleTapAnimationSpeed = 1,
    this.onlyIncludePinnedSources = false,
    this.sourceCheckReport,
    this.pureBlackDarkMode = false,
    this.downloadOnlyOnWifi = false,
    this.downloadRoomGb = 0,
    this.downloadAtHoursOnly = false,
    this.downloadHoursFrom,
    this.downloadHoursTo,
    this.saveAsCBZArchive = false,
    this.deleteDownloadAfterReading = false,
    this.concurrentDownloads = 2,
    this.allowConcurrentDownloads = true,
    this.downloadDelaySeconds = 0,
    this.downloadQueueOrder,
    this.downloadLocation = "",
    this.cropBorders = false,
    this.libraryLocalSource,
    this.autoExtensionsUpdates = false,
    this.autoLibraryUpdateInterval = 0,
    this.lastAutoLibraryUpdate,
    this.libraryCheckedAt,
    this.autoLibraryUpdateCursor,
    this.autoLibraryUpdateWifiOnly = true,
    this.animeDisplayType = DisplayType.compactGrid,
    this.libraryFilterAnimeDownloadType = 0,
    this.libraryFilterAnimeUnreadType = 0,
    this.libraryFilterAnimeStartedType = 0,
    this.libraryFilterAnimeBookMarkedType = 0,
    this.animeLibraryShowCategoryTabs = false,
    this.animeLibraryDownloadedChapters = false,
    this.animeLibraryShowLanguage = false,
    this.animeLibraryShowNumbersOfItems = false,
    this.animeLibraryShowContinueReadingButton = false,
    this.animeLibraryLocalSource,
    this.sortLibraryAnime,
    this.pagePreloadAmount = 6,
    this.scaleType = ScaleType.fitScreen,
    this.enableLogs = false,
    this.checkForAppUpdates = true,
    this.checkForExtensionUpdates = true,
    this.backgroundColor = BackgroundColor.automatic,
    this.personalPageModeList,
    this.backupFrequency,
    this.autoBackupLocation,
    this.startDatebackup,
    this.usePageTapZones = true,
    this.readerLockExplained,
    this.autoScrollPages,
    this.markEpisodeAsSeenType = 85,
    this.defaultSkipIntroLength = 85,
    this.playerVideoFit,
    this.subtitlesOnByDefault = true,
    this.defaultDoubleTapToSkipLength = 10,
    this.defaultPlayBackSpeed = 1.0,
    this.speedStep,
    this.speedSlowest,
    this.speedFastest,
    this.sleepMinutes,
    this.fullScreenPlayer = false,
    this.forceLandscapePlayer = false,
    this.updateProgressAfterReading = true,
    this.enableAniSkip,
    this.enableAutoSkip,
    this.aniSkipTimeoutLength,
    this.webEpisodeInfo,
    this.blurUnwatchedPictures,
    this.doHEnabled = false,
    this.doHProviderId = 0,
    this.customDohUrl = "",
    this.cfProxyUrl = "",
    this.externalBrowser = "",
    this.btServerPort,
    this.fullScreenReader = true,
    this.enableCustomColorFilter = false,
    this.customColorFilter,
    this.colorFilterBlendMode = ColorFilterBlendMode.none,
    this.playerSubtitleSettings,
    this.mangaHomeDisplayType = DisplayType.comfortableGrid,
    this.appFontFamily,
    this.mangaGridSize,
    this.animeGridSize,
    this.novelGridSize,
    this.useLibass = true,
    this.hwdecMode = "auto",
    this.enableHardwareAcceleration,
    this.libraryFilterNovelDownloadType = 0,
    this.libraryFilterNovelUnreadType = 0,
    this.libraryFilterNovelStartedType = 0,
    this.libraryFilterNovelBookMarkedType = 0,
    this.novelLibraryShowCategoryTabs = false,
    this.novelLibraryDownloadedChapters = false,
    this.novelLibraryShowLanguage = false,
    this.novelLibraryShowNumbersOfItems = false,
    this.novelLibraryShowContinueReadingButton = false,
    this.novelLibraryLocalSource,
    this.sortLibraryNovel,
    this.novelDisplayType = DisplayType.compactGrid,
    this.novelDisplayChosen,
    this.novelFontSize = 14,
    this.novelTextAlign = NovelTextAlign.left,
    this.novelReaderTheme = '#292832',
    this.novelReaderTextColor = '#CCCCCC',
    this.novelReaderPadding = 16,
    this.novelReaderLineHeight = 1.5,
    this.novelFontFamily,
    this.novelShowScrollPercentage = true,
    this.novelRemoveExtraParagraphSpacing = false,
    this.novelTapToScroll = false,
    this.navigationOrder,
    this.hideItems,
    this.keyboardShortcuts,
    this.clearChapterCacheOnAppLaunch = false,
    this.mangaExtensionsRepo,
    this.animeExtensionsRepo,
    this.novelExtensionsRepo,
    this.androidProxyServer,
    this.jrePath = "",
    this.extensionServerPath = "",
    this.lastTrackerLibraryLocation,
    this.showNavDoubleTapTooltip = true,
    this.useFloatingNavigationBar = false,
    this.tabBarStyle,
    this.showUpdatesBadge = true,
    this.updatesLastSeenAt,
    this.libraryLastCategoryIdMangas,
    this.defaultMangaCategory,
    this.defaultAnimeCategory,
    this.defaultNovelCategory,
    this.libraryLastCategoryIdAnime,
    this.libraryLastCategoryIdNovel,
    this.tintSurfacesWithPalette = false,
    this.showContinueShelf = true,
    this.showActiveFilterChips = true,
    this.playerGestureHintSeen = false,
    this.chapterNumberDisplayMangaIds = const [],
    this.longStripTitles,
    this.sheetTabs,
    this.changedSettings,
    this.backupSignIns,
    this.volumeKeysPaging = false,
    this.volumeKeysInverted = false,
    this.readerOrientation = 0,
    this.readerScreenBrightness = -1,
    this.enableDiscordRpc = true,
    this.hideDiscordRpcInIncognito = true,
    this.rpcShowReadingWatchingProgress = true,
    this.rpcShowTitle = true,
    this.rpcShowCoverImage = true,
    this.useMpvConfig = false,
    this.debandingType = DebandingType.none,
    this.enableGpuNext = false,
    this.useYUV420P = false,
    this.audioPreferredLanguages,
    this.enableAudioPitchCorrection,
    this.audioChannels = AudioChannel.autoSafe,
    this.volumeBoostCap,
    this.downloadedOnlyMode = false,
    this.namedLocalFolders,
    this.removedLocalFolders,
    this.downloadVideoQuality = 0,
    this.keepScreenOnWhileDownloading = false,
    this.earlierDownloadLocations,
    this.appLockEnabled = false,
    this.libraryFilterMangasCompletedType = 0,
    this.libraryFilterAnimeCompletedType = 0,
    this.libraryFilterNovelCompletedType = 0,
    this.libraryFilterMangasTrackingType = 0,
    this.libraryFilterAnimeTrackingType = 0,
    this.libraryFilterNovelTrackingType = 0,
    this.libraryFilterNovelFinishedType = 0,
    this.keepScreenOnReader = true,
    this.webtoonSidePadding = 0,
    this.showPageGaps = true,
    this.autoReadDuplicateChapters = false,
    this.invertColors = false,
    this.grayscale = false,
    this.readerBrightness = 0.0,
    this.readerContrast = 1.0,
    this.readerSaturation = 1.0,
    this.readerNavigationLayout = 0,
    this.backupCompressionLevel,
    this.backupEncryptionEnabled = false,
    this.showNSFW = false,
    this.showSourceBadge = false,
    this.ttsSpeechRate = 0.5,
    this.ttsPitch = 1.0,
    this.ttsReadOn = true,
    this.ttsLanguage,
    this.splitWidePages = false,
    this.dualPageInvert = false,
    this.dualPageRotateToFit = false,
    this.dualPageRotateToFitInvert = false,
    this.landscapeZoom = false,
    this.zoomStartPosition = 1,
    this.navigateToPan = true,
    this.tappingInversion = 0,
    this.flashOnPageChange = false,
    this.flashDuration = 100,
    this.flashInterval = 1,
    this.flashColor = 0,
    this.showNavigationOverlayOnStart = false,
    this.webtoonDisableZoomOut = false,
    this.webtoonDoubleTapZoomEnabled = true,
    this.readerHideThreshold = 1,
    this.chapterSwipeStartAction = 0,
    this.chapterSwipeEndAction = 1,
    this.autoPlayNextEpisode,
    this.autoPlayNextFile,
    this.tvAnimeOnlyOverride,
    this.tvPlayerStyle,
    this.tvHomeStyle,
    this.tvHomeGenreRows,
    this.doublePageSingleFirstPage = false,
    this.doublePageAuto = false,
    this.novelDoublePageAuto,
    this.novelPagedByDefault,
    this.rememberPlayerVolume = false,
    this.pipOnLeave = true,
    this.keepAudioInBackground = true,
    this.scrubPictures = true,
    this.skipStreamAds = true,
    this.subtitleSearch,
    this.autoServer,
    this.streamStats,
    this.mobileDataHeight,
    this.rememberPlayerBrightness = false,
    this.playerVolume,
    this.playerBrightness,
    this.playerVideoFilters,
    this.audioDelayMs = 0,
    this.secureScreen = 0,
    this.appLockDelayMinutes = 0,
    this.splitTallImages = false,
    this.skipReadChapters = false,
    this.skipFilteredChapters = true,
    this.skipDuplicateChapters = true,
    this.warnMissingChapters = true,
    this.deleteAfterReadingSlot = 0,
    this.deleteBookmarkedAfterReading = false,
    this.downloadAheadWhileReading = 0,
    this.downloadAheadWhileWatching = 0,
    this.downloadNewChapters = false,
    this.downloadNewChaptersCategories,
    this.downloadNewChaptersExcludedCategories,
    this.libraryUpdateSkipEnded,
    this.libraryUpdateSkipUnread = false,
    this.libraryUpdateSkipNotStarted = false,
    this.hideNotificationContent = false,
    this.notifyNewChapters = false,
    this.newChapterNotificationsOffered = false,
    this.mutedNotificationTitles,
    this.developerMode = false,
  });

  static final _defaults = Settings().toJson();

  Settings.fromJson(Map<String, dynamic> incoming) {
    // A key that is missing or null reads as on a new install.
    final json = {
      ..._defaults,
      for (final MapEntry(:key, :value) in incoming.entries) key: ?value,
    };
    updatedAt = json["updatedAt"];
    animatePageTransitions = json['animatePageTransitions'];
    animeDisplayType = DisplayType.values[json['animeDisplayType']];
    animeLibraryDownloadedChapters = json['animeLibraryDownloadedChapters'];
    animeLibraryLocalSource = json['animeLibraryLocalSource'];
    animeLibraryShowCategoryTabs = json['animeLibraryShowCategoryTabs'];
    animeLibraryShowContinueReadingButton =
        json['animeLibraryShowContinueReadingButton'];
    animeLibraryShowLanguage = json['animeLibraryShowLanguage'];
    animeLibraryShowNumbersOfItems = json['animeLibraryShowNumbersOfItems'];
    autoExtensionsUpdates = json['autoExtensionsUpdates'];
    autoLibraryUpdateInterval = json['autoLibraryUpdateInterval'];
    lastAutoLibraryUpdate = json['lastAutoLibraryUpdate'];
    libraryCheckedAt = (json['libraryCheckedAt'] as List?)?.cast<int>();
    autoLibraryUpdateCursor = json['autoLibraryUpdateCursor'];
    autoLibraryUpdateWifiOnly = json['autoLibraryUpdateWifiOnly'];
    backgroundColor = BackgroundColor.values[json['backgroundColor']];
    if (json['chapterFilterBookmarkedList'] != null) {
      chapterFilterBookmarkedList =
          (json['chapterFilterBookmarkedList'] as List)
              .map((e) => ChapterFilterBookmarked.fromJson(e))
              .toList();
    }
    if (json['chapterFilterDownloadedList'] != null) {
      chapterFilterDownloadedList =
          (json['chapterFilterDownloadedList'] as List)
              .map((e) => ChapterFilterDownloaded.fromJson(e))
              .toList();
    }
    if (json['chapterFilterUnreadList'] != null) {
      chapterFilterUnreadList = (json['chapterFilterUnreadList'] as List)
          .map((e) => ChapterFilterUnread.fromJson(e))
          .toList();
    }
    enableLogs = json['enableLogs'];
    checkForAppUpdates = json['checkForAppUpdates'];
    checkForExtensionUpdates = json['checkForExtensionUpdates'];
    developerMode = json['developerMode'];
    if (json['cookiesList'] != null) {
      cookiesList = (json['cookiesList'] as List)
          .map((e) => MCookie.fromJson(e))
          .toList();
    }
    if (json['updateErrorsList'] != null) {
      updateErrorsList = (json['updateErrorsList'] as List)
          .map((e) => UpdateError.fromJson(e))
          .toList();
    }
    if (json['savedSearchesList'] != null) {
      savedSearchesList = (json['savedSearchesList'] as List)
          .map((e) => SavedSearch.fromJson(e))
          .toList();
    }
    cropBorders = json['cropBorders'];
    dateFormat = json['dateFormat'];
    defaultReaderMode = ReaderMode.values[json['defaultReaderMode']];
    defaultMangaReaderMode = json['defaultMangaReaderMode'] == null
        ? null
        : ReaderMode.values[json['defaultMangaReaderMode']];
    defaultStripReaderMode = json['defaultStripReaderMode'] == null
        ? null
        : ReaderMode.values[json['defaultStripReaderMode']];
    displayType = DisplayType.values[json['displayType']];
    doubleTapAnimationSpeed = json['doubleTapAnimationSpeed'];
    doubleTapPanels = json['doubleTapPanels'];
    sharpenPages = json['sharpenPages'];
    downloadLocation = json['downloadLocation'];
    downloadOnlyOnWifi = json['downloadOnlyOnWifi'];
    downloadRoomGb = json['downloadRoomGb'];
    downloadAtHoursOnly = json['downloadAtHoursOnly'];
    downloadHoursFrom = json['downloadHoursFrom'];
    downloadHoursTo = json['downloadHoursTo'];
    concurrentDownloads = json['concurrentDownloads'];
    allowConcurrentDownloads = json['allowConcurrentDownloads'];
    downloadDelaySeconds = json['downloadDelaySeconds'];
    downloadQueueOrder = json['downloadQueueOrder']?.cast<int>();
    filterScanlatorList = (json['filterScanlatorList'] as List?)
        ?.map((e) => FilterScanlator.fromJson(e))
        .toList();
    // A row saved before a field existed exports null.
    flexColorSchemeBlendLevel = (json['flexColorSchemeBlendLevel'] as num?)
        ?.toDouble();
    appUiScale = (json['appUiScale'] as num?)?.toDouble();
    flexSchemeColorIndex = switch ((
      incoming['colorSet'] as int?,
      incoming['flexSchemeColorIndex'] as int?,
    )) {
      // Mangayomi's, whose default is no pick.
      (null, null || 2) => defaultSchemeIndex,
      (final set?, final older)
          when older == null || older == _olderColorSet(set) =>
        set,
      (_, final older) => older,
    };
    themeSeedColor = json['themeSeedColor'];
    useThemeSeedColor = json['useThemeSeedColor'];
    accentFromCovers = json['accentFromCovers'];
    id = json['id'];
    incognitoMode = json['incognitoMode'];
    onboardingCompleted = json['onboardingCompleted'];
    missingSourcesPutOff = json['missingSourcesPutOff'];
    libraryDownloadedChapters = json['libraryDownloadedChapters'];
    libraryFilterAnimeBookMarkedType = json['libraryFilterAnimeBookMarkedType'];
    libraryFilterAnimeDownloadType = json['libraryFilterAnimeDownloadType'];
    libraryFilterAnimeStartedType = json['libraryFilterAnimeStartedType'];
    libraryFilterAnimeUnreadType = json['libraryFilterAnimeUnreadType'];
    libraryFilterMangasBookMarkedType =
        json['libraryFilterMangasBookMarkedType'];
    libraryFilterMangasSourceIds =
        (json['libraryFilterMangasSourceIds'] as List?)?.cast<String>();
    libraryFilterAnimeSourceIds = (json['libraryFilterAnimeSourceIds'] as List?)
        ?.cast<String>();
    libraryFilterNovelSourceIds = (json['libraryFilterNovelSourceIds'] as List?)
        ?.cast<String>();
    historyFilters = json['historyFilters'];
    updatesFilters = json['updatesFilters'];
    libraryFilterMangasDownloadType = json['libraryFilterMangasDownloadType'];
    libraryFilterMangasStartedType = json['libraryFilterMangasStartedType'];
    libraryFilterMangasUnreadType = json['libraryFilterMangasUnreadType'];
    libraryLocalSource = json['libraryLocalSource'];
    libraryShowCategoryTabs = json['libraryShowCategoryTabs'];
    libraryShowContinueReadingButton = json['libraryShowContinueReadingButton'];
    libraryShowLanguage = json['libraryShowLanguage'];
    libraryShowNumbersOfItems = json['libraryShowNumbersOfItems'];
    locale = json['locale'] != null
        ? L10nLocale.fromJson(json['locale'])
        : null;
    defaultSubtitleLang = json['defaultSubtitleLang'] != null
        ? L10nLocale.fromJson(json['defaultSubtitleLang'])
        : null;
    onlyIncludePinnedSources = json['onlyIncludePinnedSources'];
    sourceCheckReport = json['sourceCheckReport'];
    pagePreloadAmount = json['pagePreloadAmount'];
    if (json['personalPageModeList'] != null) {
      personalPageModeList = (json['personalPageModeList'] as List)
          .map((e) => PersonalPageMode.fromJson(e))
          .toList();
    }
    if (json['personalReaderModeList'] != null) {
      personalReaderModeList = (json['personalReaderModeList'] as List)
          .map((e) => PersonalReaderMode.fromJson(e))
          .toList();
    }
    pureBlackDarkMode = json['pureBlackDarkMode'];
    relativeTimesTamps = json['relativeTimesTamps'];
    saveAsCBZArchive = json['saveAsCBZArchive'];
    deleteDownloadAfterReading = json['deleteDownloadAfterReading'];
    scaleType = ScaleType.values[json['scaleType']];
    showPagesNumber = json['showPagesNumber'];
    if (json['sortChapterList'] != null) {
      sortChapterList = (json['sortChapterList'] as List)
          .map((e) => SortChapter.fromJson(e))
          .toList();
    }
    SortChapter? sortChapter(Object? entry) => entry == null
        ? null
        : SortChapter.fromJson(entry as Map<String, dynamic>);
    defaultMangaChapterSort = sortChapter(json['defaultMangaChapterSort']);
    defaultNovelChapterSort = sortChapter(json['defaultNovelChapterSort']);
    defaultAnimeChapterSort = sortChapter(json['defaultAnimeChapterSort']);
    sortLibraryAnime = json['sortLibraryAnime'] != null
        ? SortLibraryManga.fromJson(json['sortLibraryAnime'])
        : null;
    sortLibraryManga = json['sortLibraryManga'] != null
        ? SortLibraryManga.fromJson(json['sortLibraryManga'])
        : null;
    if (json['autoScrollPages'] != null) {
      autoScrollPages = (json['autoScrollPages'] as List)
          .map((e) => AutoScrollPages.fromJson(e))
          .toList();
    }
    themeIsDark = json['themeIsDark'];
    followSystemTheme = json['followSystemTheme'];
    userAgent = json['userAgent'];
    backupFrequency = json['backupFrequency'];
    autoBackupLocation = json['autoBackupLocation'];
    startDatebackup = json['startDatebackup'];
    usePageTapZones = json['usePageTapZones'];
    readerLockExplained = json['readerLockExplained'];
    markEpisodeAsSeenType = json['markEpisodeAsSeenType'];
    defaultSkipIntroLength = json['defaultSkipIntroLength'];
    playerVideoFit = json['playerVideoFit'];
    subtitlesOnByDefault = json['subtitlesOnByDefault'];
    defaultDoubleTapToSkipLength = json['defaultDoubleTapToSkipLength'];
    defaultPlayBackSpeed = (json['defaultPlayBackSpeed'] as num?)?.toDouble();
    speedStep = (json['speedStep'] as num?)?.toDouble();
    speedSlowest = (json['speedSlowest'] as num?)?.toDouble();
    speedFastest = (json['speedFastest'] as num?)?.toDouble();
    sleepMinutes = json['sleepMinutes'];
    fullScreenPlayer = json['fullScreenPlayer'];
    fullScreenReader = json['fullScreenReader'];
    forceLandscapePlayer = json['forceLandscapePlayer'];
    updateProgressAfterReading = json['updateProgressAfterReading'];
    enableAniSkip = json['enableAniSkip'];
    enableAutoSkip = json['enableAutoSkip'];
    aniSkipTimeoutLength = json['aniSkipTimeoutLength'];
    webEpisodeInfo = json['webEpisodeInfo'];
    blurUnwatchedPictures = json['blurUnwatchedPictures'];
    doHEnabled = json['doHEnabled'];
    doHProviderId = json['doHProviderId'];
    customDohUrl = json['customDohUrl'];
    cfProxyUrl = json['cfProxyUrl'];
    externalBrowser = json['externalBrowser'];
    btServerPort = json['btServerPort'];
    customColorFilter = json['customColorFilter'] != null
        ? CustomColorFilter.fromJson(json['customColorFilter'])
        : null;
    enableCustomColorFilter = json['enableCustomColorFilter'];
    colorFilterBlendMode =
        ColorFilterBlendMode.values[json['colorFilterBlendMode']];
    playerSubtitleSettings = json['playerSubtitleSettings'] != null
        ? PlayerSubtitleSettings.fromJson(json['playerSubtitleSettings'])
        : null;
    mangaHomeDisplayType = DisplayType.values[json['mangaHomeDisplayType']];
    appFontFamily = json['appFontFamily'];
    mangaGridSize = json['mangaGridSize'];
    animeGridSize = json['animeGridSize'];
    novelGridSize = json['novelGridSize'];
    useLibass = json['useLibass'];
    hwdecMode = json['hwdecMode'];
    enableHardwareAcceleration = json['enableHardwareAcceleration'];
    libraryFilterNovelBookMarkedType = json['libraryFilterNovelBookMarkedType'];
    libraryFilterNovelDownloadType = json['libraryFilterNovelDownloadType'];
    libraryFilterNovelStartedType = json['libraryFilterNovelStartedType'];
    libraryFilterNovelUnreadType = json['libraryFilterNovelUnreadType'];
    novelLibraryShowCategoryTabs = json['novelLibraryShowCategoryTabs'];
    novelLibraryDownloadedChapters = json['novelLibraryDownloadedChapters'];
    novelLibraryShowLanguage = json['novelLibraryShowLanguage'];
    novelLibraryShowNumbersOfItems = json['novelLibraryShowNumbersOfItems'];
    novelLibraryShowContinueReadingButton =
        json['novelLibraryShowContinueReadingButton'];
    novelLibraryLocalSource = json['novelLibraryLocalSource'];
    sortLibraryNovel = json['sortLibraryNovel'] != null
        ? SortLibraryManga.fromJson(json['sortLibraryNovel'])
        : null;
    novelDisplayType = DisplayType.values[json['novelDisplayType']];
    novelDisplayChosen = json['novelDisplayChosen'];
    if (json['novelFontSize'] != null) {
      novelFontSize = json['novelFontSize'];
    }
    novelTextAlign = NovelTextAlign.values[json['novelTextAlign']];
    if (json['novelReaderTheme'] != null) {
      novelReaderTheme = json['novelReaderTheme'];
    }
    if (json['novelReaderTextColor'] != null) {
      novelReaderTextColor = json['novelReaderTextColor'];
    }
    if (json['novelReaderPadding'] != null) {
      novelReaderPadding = json['novelReaderPadding'];
    }
    if (json['novelReaderLineHeight'] != null) {
      novelReaderLineHeight = (json['novelReaderLineHeight'] as num).toDouble();
    }
    if (json['novelFontFamily'] != null) {
      novelFontFamily = json['novelFontFamily'];
    }
    novelShowScrollPercentage = json['novelShowScrollPercentage'];
    novelRemoveExtraParagraphSpacing = json['novelRemoveExtraParagraphSpacing'];
    novelTapToScroll = json['novelTapToScroll'];
    if (json['navigationOrder'] != null) {
      navigationOrder = (json['navigationOrder'] as List).cast<String>();
    }
    if (json['hideItems'] != null) {
      hideItems = (json['hideItems'] as List).cast<String>();
    }
    if (json['keyboardShortcuts'] != null) {
      keyboardShortcuts = (json['keyboardShortcuts'] as List).cast<String>();
    }
    clearChapterCacheOnAppLaunch = json['clearChapterCacheOnAppLaunch'];
    if (json['mangaExtensionsRepo'] != null) {
      mangaExtensionsRepo = json['mangaExtensionsRepo'] is String
          ? [Repo(jsonUrl: json['mangaExtensionsRepo'])]
          : (json['mangaExtensionsRepo'] as List)
                .map((e) => Repo.fromJson(e))
                .toList();
    }
    if (json['animeExtensionsRepo'] != null) {
      animeExtensionsRepo = json['animeExtensionsRepo'] is String
          ? [Repo(jsonUrl: json['animeExtensionsRepo'])]
          : (json['animeExtensionsRepo'] as List)
                .map((e) => Repo.fromJson(e))
                .toList();
    }
    if (json['novelExtensionsRepo'] != null) {
      novelExtensionsRepo = json['novelExtensionsRepo'] is String
          ? [Repo(jsonUrl: json['novelExtensionsRepo'])]
          : (json['novelExtensionsRepo'] as List)
                .map((e) => Repo.fromJson(e))
                .toList();
    }
    androidProxyServer = json['androidProxyServer'];
    jrePath = json['jrePath'];
    extensionServerPath = json['extensionServerPath'];
    lastTrackerLibraryLocation = json['lastTrackerLibraryLocation'];
    showNavDoubleTapTooltip = json['showNavDoubleTapTooltip'];
    useFloatingNavigationBar = json['useFloatingNavigationBar'];
    tabBarStyle = json['tabBarStyle'];
    showUpdatesBadge = json['showUpdatesBadge'];
    updatesLastSeenAt = json['updatesLastSeenAt'];
    libraryLastCategoryIdMangas = json['libraryLastCategoryIdMangas'];
    defaultMangaCategory = json['defaultMangaCategory'];
    defaultAnimeCategory = json['defaultAnimeCategory'];
    defaultNovelCategory = json['defaultNovelCategory'];
    libraryLastCategoryIdAnime = json['libraryLastCategoryIdAnime'];
    libraryLastCategoryIdNovel = json['libraryLastCategoryIdNovel'];
    tintSurfacesWithPalette = json['tintSurfacesWithPalette'];
    showContinueShelf = json['showContinueShelf'];
    showActiveFilterChips = json['showActiveFilterChips'];
    playerGestureHintSeen = json['playerGestureHintSeen'];
    chapterNumberDisplayMangaIds =
        (json['chapterNumberDisplayMangaIds'] as List?)?.cast<int>().toList();
    longStripTitles = (json['longStripTitles'] as List?)?.cast<int>();
    sheetTabs = (json['sheetTabs'] as List?)?.cast<int>();
    changedSettings = (json['changedSettings'] as List?)?.cast<String>();
    backupSignIns = json['backupSignIns'];
    volumeKeysPaging = json['volumeKeysPaging'];
    volumeKeysInverted = json['volumeKeysInverted'];
    readerOrientation = json['readerOrientation'];
    readerScreenBrightness = json['readerScreenBrightness'];
    enableDiscordRpc = json['enableDiscordRpc'];
    hideDiscordRpcInIncognito = json['hideDiscordRpcInIncognito'];
    rpcShowReadingWatchingProgress = json['rpcShowReadingWatchingProgress'];
    rpcShowTitle = json['rpcShowTitle'];
    rpcShowCoverImage = json['rpcShowCoverImage'];
    useMpvConfig = json['useMpvConfig'];
    debandingType = DebandingType.values[json['debandingType']];
    enableGpuNext = json['enableGpuNext'];
    useYUV420P = json['useYUV420P'];
    audioPreferredLanguages = json['audioPreferredLanguages'];
    enableAudioPitchCorrection = json['enableAudioPitchCorrection'];
    audioChannels = AudioChannel.values[json['audioChannels']];
    volumeBoostCap = json['volumeBoostCap'];
    downloadedOnlyMode = json['downloadedOnlyMode'];
    namedLocalFolders = (json['namedLocalFolders'] as List?)
        ?.map((e) => LocalFolder.fromJson(e))
        .toList();
    removedLocalFolders = (json['removedLocalFolders'] as List?)
        ?.whereType<String>()
        .toList();
    appLockEnabled = json['appLockEnabled'];
    libraryFilterMangasCompletedType = json['libraryFilterMangasCompletedType'];
    libraryFilterAnimeCompletedType = json['libraryFilterAnimeCompletedType'];
    libraryFilterNovelCompletedType = json['libraryFilterNovelCompletedType'];
    libraryFilterMangasTrackingType = json['libraryFilterMangasTrackingType'];
    libraryFilterAnimeTrackingType = json['libraryFilterAnimeTrackingType'];
    libraryFilterNovelTrackingType = json['libraryFilterNovelTrackingType'];
    libraryFilterNovelFinishedType = json['libraryFilterNovelFinishedType'];
    keepScreenOnReader = json['keepScreenOnReader'];
    webtoonSidePadding = json['webtoonSidePadding'];
    showPageGaps = json['showPageGaps'];
    autoReadDuplicateChapters = json['autoReadDuplicateChapters'];
    markCopiesRead = json['markCopiesRead'];
    invertColors = json['invertColors'];
    grayscale = json['grayscale'];
    readerBrightness = json['readerBrightness']?.toDouble();
    readerContrast = json['readerContrast']?.toDouble();
    readerSaturation = json['readerSaturation']?.toDouble();
    readerNavigationLayout = json['readerNavigationLayout'];
    backupCompressionLevel = json['backupCompressionLevel'];
    backupEncryptionEnabled = json['backupEncryptionEnabled'];
    showNSFW = json['showNSFW'];
    showSourceBadge = json['showSourceBadge'];
    ttsSpeechRate = json['ttsSpeechRate']?.toDouble();
    ttsPitch = json['ttsPitch']?.toDouble();
    ttsReadOn = json['ttsReadOn'];
    downloadQueuePaused = json['downloadQueuePaused'];
    skippedAppVersion = json['skippedAppVersion'];
    skippedAppVersionAt = json['skippedAppVersionAt'];
    ttsLanguage = json['ttsLanguage'];
    splitWidePages = json['splitWidePages'];
    dualPageInvert = json['dualPageInvert'];
    dualPageRotateToFit = json['dualPageRotateToFit'];
    dualPageRotateToFitInvert = json['dualPageRotateToFitInvert'];
    landscapeZoom = json['landscapeZoom'];
    zoomStartPosition = json['zoomStartPosition'];
    navigateToPan = json['navigateToPan'];
    tappingInversion = json['tappingInversion'];
    flashOnPageChange = json['flashOnPageChange'];
    flashDuration = json['flashDuration'];
    flashInterval = json['flashInterval'];
    flashColor = json['flashColor'];
    showNavigationOverlayOnStart = json['showNavigationOverlayOnStart'];
    webtoonDisableZoomOut = json['webtoonDisableZoomOut'];
    webtoonDoubleTapZoomEnabled = json['webtoonDoubleTapZoomEnabled'];
    readerHideThreshold = json['readerHideThreshold'];
    chapterSwipeStartAction = json['chapterSwipeStartAction'];
    chapterSwipeEndAction = json['chapterSwipeEndAction'];
    autoPlayNextEpisode = json['autoPlayNextEpisode'];
    autoPlayNextFile = json['autoPlayNextFile'];
    tvAnimeOnlyOverride = json['tvAnimeOnlyOverride'];
    tvPlayerStyle = json['tvPlayerStyle'];
    tvHomeStyle = json['tvHomeStyle'];
    tvHomeGenreRows = json['tvHomeGenreRows'];
    doublePageSingleFirstPage = json['doublePageSingleFirstPage'];
    doublePageAuto = json['doublePageAuto'];
    novelDoublePageAuto = json['novelDoublePageAuto'];
    novelPagedByDefault = json['novelPagedByDefault'];
    rememberPlayerVolume = json['rememberPlayerVolume'];
    pipOnLeave = json['pipOnLeave'];
    keepAudioInBackground = json['keepAudioInBackground'];
    scrubPictures = json['scrubPictures'];
    skipStreamAds = json['skipStreamAds'];
    subtitleSearch = json['subtitleSearch'];
    autoServer = json['autoServer'];
    streamStats = json['streamStats'];
    mobileDataHeight = json['mobileDataHeight'];
    booksFolderName = json['booksFolderName'];
    rememberPlayerBrightness = json['rememberPlayerBrightness'];
    playerVolume = (json['playerVolume'] as num?)?.toDouble();
    playerBrightness = (json['playerBrightness'] as num?)?.toDouble();
    playerVideoFilters = (json['playerVideoFilters'] as List?)?.cast<int>();
    audioDelayMs = json['audioDelayMs'];
    secureScreen = json['secureScreen'];
    appLockDelayMinutes = json['appLockDelayMinutes'];
    splitTallImages = json['splitTallImages'];
    skipReadChapters = json['skipReadChapters'];
    skipFilteredChapters = json['skipFilteredChapters'];
    skipDuplicateChapters = json['skipDuplicateChapters'];
    warnMissingChapters = json['warnMissingChapters'];
    deleteAfterReadingSlot = json['deleteAfterReadingSlot'];
    deleteBookmarkedAfterReading = json['deleteBookmarkedAfterReading'];
    downloadAheadWhileReading = json['downloadAheadWhileReading'];
    downloadAheadWhileWatching = json['downloadAheadWhileWatching'];
    downloadNewChapters = json['downloadNewChapters'];
    downloadNewChaptersCategories =
        (json['downloadNewChaptersCategories'] as List?)?.cast<int>();
    downloadNewChaptersExcludedCategories =
        (json['downloadNewChaptersExcludedCategories'] as List?)?.cast<int>();
    libraryUpdateSkipEnded = json['libraryUpdateSkipEnded'];
    libraryUpdateSkipUnread = json['libraryUpdateSkipUnread'];
    libraryUpdateSkipNotStarted = json['libraryUpdateSkipNotStarted'];
    hideNotificationContent = json['hideNotificationContent'];
    notifyNewChapters = json['notifyNewChapters'];
    newChapterNotificationsOffered = json['newChapterNotificationsOffered'];
    mutedNotificationTitles = (json['mutedNotificationTitles'] as List?)
        ?.cast<int>();
    danmakuOptions = json['danmakuOptions'];
    barButtons = json['barButtons'];
    barNames = json['barNames'];
    bookReaderOptions = json['bookReaderOptions'];
    lookupOptions = json['lookupOptions'];
    learningOptions = json['learningOptions'];
    downloadVideoQuality = json['downloadVideoQuality'];
    keepScreenOnWhileDownloading = json['keepScreenOnWhileDownloading'];
    earlierDownloadLocations = (json['earlierDownloadLocations'] as List?)
        ?.whereType<String>()
        .toList();
  }

  Map<String, dynamic> toJson() => {
    'updatedAt': updatedAt,
    'animatePageTransitions': animatePageTransitions,
    'animeDisplayType': animeDisplayType.index,
    'animeLibraryDownloadedChapters': animeLibraryDownloadedChapters,
    'animeLibraryLocalSource': animeLibraryLocalSource,
    'animeLibraryShowCategoryTabs': animeLibraryShowCategoryTabs,
    'animeLibraryShowContinueReadingButton':
        animeLibraryShowContinueReadingButton,
    'animeLibraryShowLanguage': animeLibraryShowLanguage,
    'animeLibraryShowNumbersOfItems': animeLibraryShowNumbersOfItems,
    'autoExtensionsUpdates': autoExtensionsUpdates,
    'developerMode': developerMode,
    'autoLibraryUpdateInterval': autoLibraryUpdateInterval,
    'lastAutoLibraryUpdate': lastAutoLibraryUpdate,
    'libraryCheckedAt': libraryCheckedAt,
    'autoLibraryUpdateCursor': autoLibraryUpdateCursor,
    'autoLibraryUpdateWifiOnly': autoLibraryUpdateWifiOnly,
    'backgroundColor': backgroundColor.index,
    'chapterFilterBookmarkedList': chapterFilterBookmarkedList
        ?.map((v) => v.toJson())
        .toList(),
    'chapterFilterDownloadedList': chapterFilterDownloadedList
        ?.map((v) => v.toJson())
        .toList(),
    'chapterFilterUnreadList': chapterFilterUnreadList
        ?.map((v) => v.toJson())
        .toList(),
    'enableLogs': enableLogs,
    'checkForAppUpdates': checkForAppUpdates,
    'checkForExtensionUpdates': checkForExtensionUpdates,
    'cookiesList': cookiesList?.map((v) => v.toJson()).toList(),
    'updateErrorsList': updateErrorsList?.map((v) => v.toJson()).toList(),
    'savedSearchesList': savedSearchesList?.map((v) => v.toJson()).toList(),
    'cropBorders': cropBorders,
    'dateFormat': dateFormat,
    'defaultReaderMode': defaultReaderMode.index,
    'defaultMangaReaderMode': defaultMangaReaderMode?.index,
    'defaultStripReaderMode': defaultStripReaderMode?.index,
    'displayType': displayType.index,
    'doubleTapAnimationSpeed': doubleTapAnimationSpeed,
    'doubleTapPanels': doubleTapPanels,
    'sharpenPages': sharpenPages,
    'downloadLocation': downloadLocation,
    'downloadOnlyOnWifi': downloadOnlyOnWifi,
    'downloadRoomGb': downloadRoomGb,
    'downloadAtHoursOnly': downloadAtHoursOnly,
    'downloadHoursFrom': downloadHoursFrom,
    'downloadHoursTo': downloadHoursTo,
    'concurrentDownloads': concurrentDownloads,
    'allowConcurrentDownloads': allowConcurrentDownloads,
    'downloadDelaySeconds': downloadDelaySeconds,
    'downloadQueueOrder': downloadQueueOrder,
    'filterScanlatorList': filterScanlatorList?.map((v) => v.toJson()).toList(),
    'flexColorSchemeBlendLevel': flexColorSchemeBlendLevel,
    'appUiScale': appUiScale,
    'flexSchemeColorIndex': _olderColorSet(
      flexSchemeColorIndex ?? defaultSchemeIndex,
    ),
    'colorSet': flexSchemeColorIndex ?? defaultSchemeIndex,
    'themeSeedColor': themeSeedColor,
    'useThemeSeedColor': useThemeSeedColor,
    'accentFromCovers': accentFromCovers,
    'id': id,
    'incognitoMode': incognitoMode,
    'onboardingCompleted': onboardingCompleted,
    'missingSourcesPutOff': missingSourcesPutOff,
    'libraryDownloadedChapters': libraryDownloadedChapters,
    'libraryFilterAnimeBookMarkedType': libraryFilterAnimeBookMarkedType,
    'libraryFilterAnimeDownloadType': libraryFilterAnimeDownloadType,
    'libraryFilterAnimeStartedType': libraryFilterAnimeStartedType,
    'libraryFilterAnimeUnreadType': libraryFilterAnimeUnreadType,
    'libraryFilterMangasBookMarkedType': libraryFilterMangasBookMarkedType,
    'libraryFilterMangasSourceIds': libraryFilterMangasSourceIds,
    'libraryFilterAnimeSourceIds': libraryFilterAnimeSourceIds,
    'libraryFilterNovelSourceIds': libraryFilterNovelSourceIds,
    'historyFilters': historyFilters,
    'updatesFilters': updatesFilters,
    'libraryFilterMangasDownloadType': libraryFilterMangasDownloadType,
    'libraryFilterMangasStartedType': libraryFilterMangasStartedType,
    'libraryFilterMangasUnreadType': libraryFilterMangasUnreadType,
    'libraryLocalSource': libraryLocalSource,
    'libraryShowCategoryTabs': libraryShowCategoryTabs,
    'libraryShowContinueReadingButton': libraryShowContinueReadingButton,
    'libraryShowLanguage': libraryShowLanguage,
    'libraryShowNumbersOfItems': libraryShowNumbersOfItems,
    'locale': locale?.toJson(),
    'defaultSubtitleLang': defaultSubtitleLang?.toJson(),
    'onlyIncludePinnedSources': onlyIncludePinnedSources,
    'sourceCheckReport': sourceCheckReport,
    'pagePreloadAmount': pagePreloadAmount,
    'personalPageModeList': personalPageModeList
        ?.map((v) => v.toJson())
        .toList(),
    'personalReaderModeList': personalReaderModeList
        ?.map((v) => v.toJson())
        .toList(),
    'pureBlackDarkMode': pureBlackDarkMode,
    'relativeTimesTamps': relativeTimesTamps,
    'saveAsCBZArchive': saveAsCBZArchive,
    'deleteDownloadAfterReading': deleteDownloadAfterReading,
    'scaleType': scaleType.index,
    'showPagesNumber': showPagesNumber,
    'sortChapterList': sortChapterList?.map((v) => v.toJson()).toList(),
    'defaultMangaChapterSort': defaultMangaChapterSort?.toJson(),
    'defaultNovelChapterSort': defaultNovelChapterSort?.toJson(),
    'defaultAnimeChapterSort': defaultAnimeChapterSort?.toJson(),
    'autoScrollPages': autoScrollPages?.map((v) => v.toJson()).toList(),
    'sortLibraryAnime': sortLibraryAnime?.toJson(),
    'sortLibraryManga': sortLibraryManga?.toJson(),
    'themeIsDark': themeIsDark,
    'followSystemTheme': followSystemTheme,
    'userAgent': userAgent,
    'backupFrequency': backupFrequency,
    'autoBackupLocation': autoBackupLocation,
    'startDatebackup': startDatebackup,
    'usePageTapZones': usePageTapZones,
    'readerLockExplained': readerLockExplained,
    'markEpisodeAsSeenType': markEpisodeAsSeenType,
    'defaultSkipIntroLength': defaultSkipIntroLength,
    'playerVideoFit': playerVideoFit,
    'subtitlesOnByDefault': subtitlesOnByDefault,
    'defaultDoubleTapToSkipLength': defaultDoubleTapToSkipLength,
    'defaultPlayBackSpeed': defaultPlayBackSpeed,
    'speedStep': speedStep,
    'speedSlowest': speedSlowest,
    'speedFastest': speedFastest,
    'sleepMinutes': sleepMinutes,
    'fullScreenPlayer': fullScreenPlayer,
    'forceLandscapePlayer': forceLandscapePlayer,
    'updateProgressAfterReading': updateProgressAfterReading,
    'enableAniSkip': enableAniSkip,
    'enableAutoSkip': enableAutoSkip,
    'aniSkipTimeoutLength': aniSkipTimeoutLength,
    'webEpisodeInfo': webEpisodeInfo,
    'blurUnwatchedPictures': blurUnwatchedPictures,
    'doHEnabled': doHEnabled,
    'doHProviderId': doHProviderId,
    'customDohUrl': customDohUrl,
    'cfProxyUrl': cfProxyUrl,
    'externalBrowser': externalBrowser,
    'btServerPort': btServerPort,
    'fullScreenReader': fullScreenReader,
    if (customColorFilter != null)
      'customColorFilter': customColorFilter!.toJson(),
    'enableCustomColorFilter': enableCustomColorFilter,
    'colorFilterBlendMode': colorFilterBlendMode.index,
    if (playerSubtitleSettings != null)
      'playerSubtitleSettings': playerSubtitleSettings!.toJson(),
    'mangaHomeDisplayType': mangaHomeDisplayType.index,
    'appFontFamily': appFontFamily,
    'mangaGridSize': mangaGridSize,
    'animeGridSize': animeGridSize,
    'novelGridSize': novelGridSize,
    'useLibass': useLibass,
    'hwdecMode': hwdecMode,
    'enableHardwareAcceleration': enableHardwareAcceleration,
    'libraryFilterNovelBookMarkedType': libraryFilterNovelBookMarkedType,
    'libraryFilterNovelDownloadType': libraryFilterNovelDownloadType,
    'libraryFilterNovelStartedType': libraryFilterNovelStartedType,
    'libraryFilterNovelUnreadType': libraryFilterNovelUnreadType,
    'novelLibraryShowCategoryTabs': novelLibraryShowCategoryTabs,
    'novelLibraryDownloadedChapters': novelLibraryDownloadedChapters,
    'novelLibraryShowLanguage': novelLibraryShowLanguage,
    'novelLibraryShowNumbersOfItems': novelLibraryShowNumbersOfItems,
    'novelLibraryShowContinueReadingButton':
        novelLibraryShowContinueReadingButton,
    'novelLibraryLocalSource': novelLibraryLocalSource,
    'sortLibraryNovel': sortLibraryNovel?.toJson(),
    'novelDisplayType': novelDisplayType.index,
    'novelDisplayChosen': novelDisplayChosen,
    'novelFontSize': novelFontSize,
    'novelTextAlign': novelTextAlign.index,
    'novelReaderTheme': novelReaderTheme,
    'novelReaderTextColor': novelReaderTextColor,
    'novelReaderPadding': novelReaderPadding,
    'novelReaderLineHeight': novelReaderLineHeight,
    'novelFontFamily': novelFontFamily,
    'novelShowScrollPercentage': novelShowScrollPercentage,
    'novelRemoveExtraParagraphSpacing': novelRemoveExtraParagraphSpacing,
    'novelTapToScroll': novelTapToScroll,
    'navigationOrder': navigationOrder,
    'hideItems': hideItems,
    'keyboardShortcuts': keyboardShortcuts,
    'clearChapterCacheOnAppLaunch': clearChapterCacheOnAppLaunch,
    'mangaExtensionsRepo': mangaExtensionsRepo?.map((e) => e.toJson()).toList(),
    'animeExtensionsRepo': animeExtensionsRepo?.map((e) => e.toJson()).toList(),
    'novelExtensionsRepo': novelExtensionsRepo?.map((e) => e.toJson()).toList(),
    'androidProxyServer': androidProxyServer,
    'jrePath': jrePath,
    'extensionServerPath': extensionServerPath,
    'lastTrackerLibraryLocation': lastTrackerLibraryLocation,
    'showNavDoubleTapTooltip': showNavDoubleTapTooltip,
    'useFloatingNavigationBar': useFloatingNavigationBar,
    'tabBarStyle': tabBarStyle,
    'showUpdatesBadge': showUpdatesBadge,
    'updatesLastSeenAt': updatesLastSeenAt,
    'libraryLastCategoryIdMangas': libraryLastCategoryIdMangas,
    'defaultMangaCategory': defaultMangaCategory,
    'defaultAnimeCategory': defaultAnimeCategory,
    'defaultNovelCategory': defaultNovelCategory,
    'libraryLastCategoryIdAnime': libraryLastCategoryIdAnime,
    'libraryLastCategoryIdNovel': libraryLastCategoryIdNovel,
    'tintSurfacesWithPalette': tintSurfacesWithPalette,
    'showContinueShelf': showContinueShelf,
    'showActiveFilterChips': showActiveFilterChips,
    'playerGestureHintSeen': playerGestureHintSeen,
    'chapterNumberDisplayMangaIds': chapterNumberDisplayMangaIds,
    'longStripTitles': longStripTitles,
    'sheetTabs': sheetTabs,
    'changedSettings': changedSettings,
    'backupSignIns': backupSignIns,
    'volumeKeysPaging': volumeKeysPaging,
    'volumeKeysInverted': volumeKeysInverted,
    'readerOrientation': readerOrientation,
    'readerScreenBrightness': readerScreenBrightness,
    'enableDiscordRpc': enableDiscordRpc,
    'hideDiscordRpcInIncognito': hideDiscordRpcInIncognito,
    'rpcShowReadingWatchingProgress': rpcShowReadingWatchingProgress,
    'rpcShowTitle': rpcShowTitle,
    'rpcShowCoverImage': rpcShowCoverImage,
    'useMpvConfig': useMpvConfig,
    'debandingType': debandingType.index,
    'enableGpuNext': enableGpuNext,
    'useYUV420P': useYUV420P,
    'audioPreferredLanguages': audioPreferredLanguages,
    'enableAudioPitchCorrection': enableAudioPitchCorrection,
    'audioChannels': audioChannels.index,
    'volumeBoostCap': volumeBoostCap,
    'downloadedOnlyMode': downloadedOnlyMode,
    'namedLocalFolders': namedLocalFolders?.map((e) => e.toJson()).toList(),
    'removedLocalFolders': removedLocalFolders,
    'appLockEnabled': appLockEnabled,
    'libraryFilterMangasCompletedType': libraryFilterMangasCompletedType,
    'libraryFilterAnimeCompletedType': libraryFilterAnimeCompletedType,
    'libraryFilterNovelCompletedType': libraryFilterNovelCompletedType,
    'libraryFilterMangasTrackingType': libraryFilterMangasTrackingType,
    'libraryFilterAnimeTrackingType': libraryFilterAnimeTrackingType,
    'libraryFilterNovelTrackingType': libraryFilterNovelTrackingType,
    'libraryFilterNovelFinishedType': libraryFilterNovelFinishedType,
    'keepScreenOnReader': keepScreenOnReader,
    'webtoonSidePadding': webtoonSidePadding,
    'showPageGaps': showPageGaps,
    'autoReadDuplicateChapters': autoReadDuplicateChapters,
    'markCopiesRead': markCopiesRead,
    'invertColors': invertColors,
    'grayscale': grayscale,
    'readerBrightness': readerBrightness,
    'readerContrast': readerContrast,
    'readerSaturation': readerSaturation,
    'readerNavigationLayout': readerNavigationLayout,
    'backupCompressionLevel': backupCompressionLevel,
    'backupEncryptionEnabled': backupEncryptionEnabled,
    'showNSFW': showNSFW,
    'showSourceBadge': showSourceBadge,
    'ttsSpeechRate': ttsSpeechRate,
    'ttsPitch': ttsPitch,
    'ttsReadOn': ttsReadOn,
    'downloadQueuePaused': downloadQueuePaused,
    'skippedAppVersion': skippedAppVersion,
    'skippedAppVersionAt': skippedAppVersionAt,
    'ttsLanguage': ttsLanguage,
    'splitWidePages': splitWidePages,
    'dualPageInvert': dualPageInvert,
    'dualPageRotateToFit': dualPageRotateToFit,
    'dualPageRotateToFitInvert': dualPageRotateToFitInvert,
    'landscapeZoom': landscapeZoom,
    'zoomStartPosition': zoomStartPosition,
    'navigateToPan': navigateToPan,
    'tappingInversion': tappingInversion,
    'flashOnPageChange': flashOnPageChange,
    'flashDuration': flashDuration,
    'flashInterval': flashInterval,
    'flashColor': flashColor,
    'showNavigationOverlayOnStart': showNavigationOverlayOnStart,
    'webtoonDisableZoomOut': webtoonDisableZoomOut,
    'webtoonDoubleTapZoomEnabled': webtoonDoubleTapZoomEnabled,
    'readerHideThreshold': readerHideThreshold,
    'chapterSwipeStartAction': chapterSwipeStartAction,
    'chapterSwipeEndAction': chapterSwipeEndAction,
    'autoPlayNextEpisode': autoPlayNextEpisode,
    'autoPlayNextFile': autoPlayNextFile,
    'tvAnimeOnlyOverride': tvAnimeOnlyOverride,
    'tvPlayerStyle': tvPlayerStyle,
    'tvHomeStyle': tvHomeStyle,
    'tvHomeGenreRows': tvHomeGenreRows,
    'doublePageSingleFirstPage': doublePageSingleFirstPage,
    'doublePageAuto': doublePageAuto,
    'novelDoublePageAuto': novelDoublePageAuto,
    'novelPagedByDefault': novelPagedByDefault,
    'rememberPlayerVolume': rememberPlayerVolume,
    'pipOnLeave': pipOnLeave,
    'keepAudioInBackground': keepAudioInBackground,
    'scrubPictures': scrubPictures,
    'skipStreamAds': skipStreamAds,
    'subtitleSearch': subtitleSearch,
    'autoServer': autoServer,
    'streamStats': streamStats,
    'mobileDataHeight': mobileDataHeight,
    'booksFolderName': booksFolderName,
    'rememberPlayerBrightness': rememberPlayerBrightness,
    'playerVolume': playerVolume,
    'playerBrightness': playerBrightness,
    'playerVideoFilters': playerVideoFilters,
    'audioDelayMs': audioDelayMs,
    'secureScreen': secureScreen,
    'appLockDelayMinutes': appLockDelayMinutes,
    'splitTallImages': splitTallImages,
    'skipReadChapters': skipReadChapters,
    'skipFilteredChapters': skipFilteredChapters,
    'skipDuplicateChapters': skipDuplicateChapters,
    'warnMissingChapters': warnMissingChapters,
    'deleteAfterReadingSlot': deleteAfterReadingSlot,
    'deleteBookmarkedAfterReading': deleteBookmarkedAfterReading,
    'downloadAheadWhileReading': downloadAheadWhileReading,
    'downloadAheadWhileWatching': downloadAheadWhileWatching,
    'downloadNewChapters': downloadNewChapters,
    'downloadNewChaptersCategories': downloadNewChaptersCategories,
    'downloadNewChaptersExcludedCategories':
        downloadNewChaptersExcludedCategories,
    'libraryUpdateSkipEnded': libraryUpdateSkipEnded,
    'libraryUpdateSkipUnread': libraryUpdateSkipUnread,
    'libraryUpdateSkipNotStarted': libraryUpdateSkipNotStarted,
    'hideNotificationContent': hideNotificationContent,
    'notifyNewChapters': notifyNewChapters,
    'newChapterNotificationsOffered': newChapterNotificationsOffered,
    'mutedNotificationTitles': mutedNotificationTitles,
    'danmakuOptions': danmakuOptions,
    'barButtons': barButtons,
    'barNames': barNames,
    'bookReaderOptions': bookReaderOptions,
    'lookupOptions': lookupOptions,
    'learningOptions': learningOptions,
    'downloadVideoQuality': downloadVideoQuality,
    'keepScreenOnWhileDownloading': keepScreenOnWhileDownloading,
    'earlierDownloadLocations': earlierDownloadLocations,
  };
}
