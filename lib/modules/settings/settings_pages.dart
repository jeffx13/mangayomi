import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/more/about/about_screen.dart';
import 'package:mangayomi/modules/more/data_and_storage/data_and_storage.dart';
import 'package:mangayomi/modules/settings/appearance/appearance_screen.dart';
import 'package:mangayomi/modules/settings/browse/browse_settings_screen.dart';
import 'package:mangayomi/modules/settings/changed_lately.dart';
import 'package:mangayomi/modules/settings/downloads/downloads_screen.dart';
import 'package:mangayomi/modules/settings/downloads/local_folder_settings.dart';
import 'package:mangayomi/modules/settings/keyboard_shortcuts/keyboard_shortcuts_screen.dart';
import 'package:mangayomi/modules/settings/learning/learning_screen.dart';
import 'package:mangayomi/modules/settings/library/library_settings_screen.dart';
import 'package:mangayomi/modules/settings/player/player_advanced_screen.dart';
import 'package:mangayomi/modules/settings/player/player_audio_screen.dart';
import 'package:mangayomi/modules/settings/player/player_screen.dart';
import 'package:mangayomi/modules/settings/reader/novel_reader_screen.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/modules/settings/security/security_screen.dart';
import 'package:mangayomi/modules/settings/settings_highlight.dart';
import 'package:mangayomi/modules/settings/sync/sync.dart';
import 'package:mangayomi/modules/settings/track/track.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_general_settings_tab.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/platform_utils.dart';

enum SettingsTab {
  display,
  pages,
  controls,
  chapters,
  bookPage,
  bookControls,
  readAloud,
  lookUp,
  playback,
  subtitles,
  audio,
  screen,
  comments,
  advanced,
  downloads,
  localFolders,
  storage,
  backup,
  sync;

  String title(AppLocalizations l10n) => switch (this) {
    display => l10n.display,
    pages => l10n.settings_tab_pages,
    controls => l10n.settings_tab_controls,
    chapters => l10n.chapters,
    bookPage => l10n.settings_tab_page,
    bookControls => l10n.settings_tab_controls_screen,
    readAloud => l10n.book_read_aloud,
    lookUp => l10n.book_lookup,
    playback => l10n.group_playback,
    subtitles => l10n.group_subtitles,
    audio => l10n.video_audio,
    screen => l10n.group_screen,
    comments => l10n.danmaku,
    advanced => l10n.advanced,
    downloads => l10n.downloads,
    localFolders => l10n.local_folder,
    storage => l10n.storage,
    backup => l10n.settings_tab_backup,
    sync => l10n.syncing,
  };

  Widget get body => switch (this) {
    display => const MangaDisplaySettings(),
    pages => const MangaPagesSettings(),
    controls => const MangaControlsSettings(),
    chapters => const MangaChapterSettings(),
    bookPage => const NovelPageSettings(),
    bookControls => const GeneralSettingsTab(),
    readAloud => const NovelReadAloudSettings(),
    lookUp => const NovelLookUpSettings(),
    playback => const PlayerPlaybackSettings(),
    subtitles => const PlayerSubtitleSettingsTab(),
    audio => const PlayerAudioSettings(),
    screen => const PlayerScreenSettings(),
    comments => const PlayerCommentSettings(),
    advanced => const PlayerAdvancedSettings(),
    downloads => const DownloadSettings(),
    localFolders => const LocalFolderSettings(),
    storage => const StorageSettings(),
    backup => const BackupSettings(),
    sync => const SyncSettings(),
  };

  /// Whether [body] scrolls by itself; the others are columns.
  bool get scrolls => this == bookPage && hasWebView;
}

/// Every page of Settings: the hub lists them, the router builds them and the
/// search names them.
enum SettingsPage {
  appearance('appearance', Symbols.palette_rounded),
  library('library', Symbols.collections_bookmark_rounded),
  mangaReader('readerMode', Symbols.chrome_reader_mode_rounded),
  novelReader('novelReaderMode', Symbols.menu_book_rounded),
  player('playerMode', Symbols.play_circle_rounded),
  learning('learning', Symbols.school_rounded),
  keyboard('keyboardShortcuts', Symbols.keyboard_rounded),
  downloads('downloads', Symbols.download_rounded),
  backup('sync', Symbols.cloud_sync_rounded),
  sources('browseS', Symbols.explore_rounded),
  tracking('track', Symbols.sync_rounded),
  security('security', Symbols.security_rounded),
  about('about', Symbols.info_rounded);

  const SettingsPage(this.routeName, this.icon);

  final String routeName;
  final IconData icon;

  String get route => '/$routeName';

  String title(AppLocalizations l10n) => switch (this) {
    appearance => l10n.appearance,
    library => l10n.library,
    mangaReader => l10n.manga_reader,
    novelReader => l10n.novel_reader,
    player => l10n.player,
    learning => l10n.learning,
    keyboard => l10n.keyboard_shortcuts,
    downloads => l10n.downloads_and_storage,
    backup => l10n.backup_and_sync,
    sources => l10n.sources,
    tracking => l10n.tracking,
    security => l10n.security,
    about => l10n.about,
  };

  /// What the page holds, under its name in the list.
  String summary(AppLocalizations l10n) => switch (this) {
    appearance => l10n.settings_appearance_summary,
    library => l10n.settings_library_summary,
    mangaReader => l10n.reader_subtitle,
    novelReader => l10n.settings_novel_reader_summary,
    player => l10n.settings_player_summary,
    learning => l10n.settings_learning_summary,
    keyboard => l10n.settings_keyboard_shortcuts_summary,
    downloads => l10n.settings_downloads_summary,
    backup => l10n.settings_backup_summary,
    sources => l10n.settings_browse_summary,
    tracking => l10n.settings_tracking_summary,
    security => l10n.settings_security_summary,
    about => l10n.settings_about_summary,
  };

  List<SettingsTab> get tabs => switch (this) {
    mangaReader => const [
      SettingsTab.display,
      SettingsTab.pages,
      SettingsTab.controls,
      SettingsTab.chapters,
    ],
    novelReader => [
      SettingsTab.bookPage,
      SettingsTab.bookControls,
      if (NovelTtsService.instance.isSupported) SettingsTab.readAloud,
      SettingsTab.lookUp,
    ],
    player => const [
      SettingsTab.playback,
      SettingsTab.subtitles,
      SettingsTab.audio,
      SettingsTab.screen,
      SettingsTab.comments,
      SettingsTab.advanced,
    ],
    downloads => const [
      SettingsTab.downloads,
      SettingsTab.localFolders,
      SettingsTab.storage,
    ],
    backup => const [SettingsTab.backup, SettingsTab.sync],
    _ => const [],
  };

  /// The page itself, for those without tabs.
  Widget get screen => switch (this) {
    appearance => const AppearanceScreen(),
    library => const LibrarySettingsScreen(),
    learning => const LearningScreen(),
    keyboard => const KeyboardShortcutsScreen(),
    sources => const SourcesSettingsScreen(),
    tracking => const TrackScreen(),
    security => const SecurityScreen(),
    about => const AboutScreen(),
    _ => throw StateError('$this has tabs'),
  };
}

/// Where a link into a settings page lands: a tab, and a row to show.
class SettingsTarget {
  const SettingsTarget({this.tab, this.row, this.group});

  final SettingsTab? tab;
  final String? row;
  final String? group;
}

class SettingsPageView extends StatelessWidget {
  const SettingsPageView(this.page, {super.key, this.target});

  final SettingsPage page;
  final SettingsTarget? target;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = page.tabs;
    if (tabs.isEmpty) {
      return SettingsHighlight(
        row: target?.row,
        group: target?.group,
        child: NoteSettingChanges(route: page.route, child: page.screen),
      );
    }
    final opened = target?.tab == null ? 0 : tabs.indexOf(target!.tab!);
    return DefaultTabController(
      length: tabs.length,
      initialIndex: opened < 0 ? 0 : opened,
      // Under the controller, which says which tab a row was changed on.
      child: Builder(
        builder: (context) => NoteSettingChanges(
          route: page.route,
          tabs: tabs,
          child: Scaffold(
            appBar: AppBar(
              title: WholeText(page.title(l10n)),
              bottom: ShioriTabBar(
                tabs: [for (final tab in tabs) Tab(text: tab.title(l10n))],
              ),
            ),
            body: SettingsHighlight(
              row: target?.row,
              group: target?.group,
              child: TabBarView(
                children: [
                  for (final tab in tabs)
                    if (tab.scrolls)
                      tab.body
                    else
                      SingleChildScrollView(
                        padding: pageInsets(context),
                        child: tab.body,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
