import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/l10n/generated/app_localizations_fr.dart';
import 'package:mangayomi/modules/settings/settings_index.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/settings/settings_search.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Titles beside a row that act or inform rather than set something, so there
/// is nothing to search for: dialogs, buttons, the lines of a status.
const _notIndexed = {
  'reset',
  'book_own_look',
  // Opens the rest of a panel in the player.
  'more',
  // Opens the other sites' comments in the player.
  'danmaku_other_sites',
  'installed_version',
  'latest_version',
  'last_sync',
  'last_backup',
  'get_sync_server',
  'sync_button_sync',
  'sync_button_upload',
  'sync_button_download',
  'sync_once',
  // Links to the settings changed, under their own names.
  'settings_changed_lately',
  'device_sync_add_device',
  'device_sync_host',
  'device_sync_leave',
  'device_sync_no_paired',
  'device_sync_paste',
  'device_sync_scan',
  'device_sync_host_section',
  'device_sync_paired_devices',
  'device_sync_backups_section',
  'device_sync_backup_delete_title',
  'sync_backups_loading',
  'sync_backups_unreachable',
  'sync_backups_none',
  'device_sync_join_section',
  'device_sync_forget_title',
  'device_sync_stop_host_title',
  // Headings over the ways to sync, which are rows of their own.
  'sync_between_devices',
  'sync_through_storage',
  'delete_source_pick_title',
  'delete_source_confirm_title',
  'delete_source_also_remove_extension',
  'delete_source_keep_history',
  'delete_source_keep_downloads',
  'merge_manga_pick_title',
  'merge_manga_choose_primary_title',
  'merge_preview_title',
  'also_delete_downloads',
  'remove_entries_confirm',
  'remove_local_folder',
  'no_tracker_connected',
  'roll_back',
  'backup_use_saved_password',
  'rename',
  'login_into',
  // Headings of the reader's sheets alone.
  'auto_scroll',
  'book_lookup',
  'book_lookup_on_device',
  'book_lookup_recent',
  'book_lookup_all',
  // Headings of the page that adds a service, and the model's on a service's.
  'ask_group_free_all',
  'ask_group_paid',
  'book_translator_url',
  'book_translator_model',
  'ask_key_optional',
  'ask_answers',
  'ask_choose_model',
  'ask_this_iphone',
  'ask_group_own',
  // The extension server's state.
  'status',
  // Kept per series: the player's sheet has it, Settings doesn't.
  'danmaku_delay',
};

/// The files whose rows the search finds.
final _rowFiles =
    [
      ...Directory('lib/modules/settings')
          .listSync(recursive: true)
          .whereType<File>(),
      ...Directory('lib/modules/more/data_and_storage/widgets')
          .listSync()
          .whereType<File>(),
      File('lib/modules/more/data_and_storage/data_and_storage.dart'),
      File('lib/modules/more/about/about_screen.dart'),
      File('lib/modules/novel_reader/widgets/novel_reader_settings_sheet.dart'),
      File('lib/modules/novel_reader/widgets/novel_general_settings_tab.dart'),
      File('lib/modules/read_aloud/tts_settings_tab.dart'),
      File('lib/modules/book_reader/book_font_picker.dart'),
      File('lib/modules/book_reader/book_options_sheet.dart'),
      File('lib/modules/lookup/book_lookup_settings.dart'),
      File('lib/modules/lookup/ask_settings.dart'),
      File('lib/modules/player/widgets/danmaku_layer.dart'),
      File('lib/modules/player/widgets/player_settings_sections.dart'),
      File('lib/modules/reader_common/utils/reader_orientation.dart'),
    ].where((f) {
      final path = f.path.replaceAll(r'\', '/');
      return path.endsWith('.dart') &&
          !path.endsWith('.g.dart') &&
          !path.endsWith('settings_index.dart') &&
          !path.endsWith('settings_search.dart') &&
          // The shortcuts page lists and searches its own.
          !path.contains('keyboard_shortcuts');
    });

void main() {
  final en = AppLocalizationsEn();
  final indexed = RegExp(r'\bl\.(\w+)')
      .allMatches(
        File('lib/modules/settings/settings_index.dart').readAsStringSync(),
      )
      .map((m) => m.group(1)!)
      .toSet();

  // A row left out of the index cannot be found by search.
  test('every settings row is in the index', () {
    final row = RegExp(
      r'Shiori(Switch|Setting|Value|Slider)Row|ShioriSettingsGroup|'
      r'ListTile\w*\(|NovelSettingSection',
    );
    final title = RegExp(
      r'^\s*title:\s*(?:const )?(?:Text\()?(?:context\.)?l10n!?\.(\w+)',
    );
    // Rows built by a helper of their own.
    final built = RegExp(
      r'(?:toggle|slider|heading)\(\s*(?:context\.)?l10n\.(\w+)',
    );
    final missing = <String>{};
    for (final file in _rowFiles) {
      final lines = file.readAsLinesSync();
      final keys = [
        for (final (i, line) in lines.indexed)
          if (title.firstMatch(line)?.group(1) case final key?
              when lines.sublist(i < 4 ? 0 : i - 4, i + 1).any(row.hasMatch))
            key,
        for (final m in built.allMatches(lines.join('\n'))) m.group(1)!,
      ];
      for (final key in keys) {
        if (!indexed.contains(key) && !_notIndexed.contains(key)) {
          missing.add('$key (${file.path})');
        }
      }
    }
    final switches = File('lib/modules/settings/reader/reader_switches.dart')
        .readAsStringSync();
    final titles = switches.substring(
      switches.indexOf('String title('),
      switches.indexOf('String? subtitle('),
    );
    for (final m in RegExp(r'=> l10n\.(\w+),').allMatches(titles)) {
      if (!indexed.contains(m.group(1))) {
        missing.add('${m.group(1)} (reader_switches.dart)');
      }
    }
    expect(
      missing,
      isEmpty,
      reason:
          'add them to settings_index.dart, or to _notIndexed if they only act',
    );
  });

  test('every entry opens a route there is', () {
    final router = File('lib/router/router.dart').readAsStringSync();
    final routes = {
      for (final page in SettingsPage.values) page.route,
      for (final m in RegExp(
        r'_settingsSubpage\(\s*"(\w+)"',
      ).allMatches(router))
        '/${m.group(1)}',
    };
    expect(
      settingsEntries()
          .map((e) => e.route ?? e.page.route)
          .where((r) => !routes.contains(r)),
      isEmpty,
    );
  });

  test('accents, hyphens and case do not matter', () {
    expect(foldForSearch('Thème Écran'), 'theme ecran');
    expect(foldForSearch('Wi-Fi'), 'wifi');
  });

  test('finds by name, by other words and by page, names first', () {
    expect(
      searchSettings('pure black', en).first.title(en),
      en.pure_black_dark_mode,
    );
    expect(searchSettings('cellular', en).map((e) => e.page).toSet(), {
      SettingsPage.library,
      SettingsPage.downloads,
    });
    expect(
      searchSettings('弹幕', en).map((e) => e.page),
      contains(SettingsPage.player),
    );
    expect(
      searchSettings('clear library', en).first.page,
      SettingsPage.downloads,
    );
  });

  test('finds a page by the words people use for it', () {
    const words = {
      'cellular': SettingsPage.downloads,
      'oled': SettingsPage.appearance,
      'night': SettingsPage.appearance,
      'caption': SettingsPage.player,
      '字幕': SettingsPage.player,
      'comments': SettingsPage.player,
      'export': SettingsPage.backup,
      'import': SettingsPage.backup,
      'face id': SettingsPage.security,
      'password': SettingsPage.security,
      'space': SettingsPage.downloads,
      'refresh': SettingsPage.library,
      'proxy': SettingsPage.sources,
      'cloudflare': SettingsPage.sources,
      '语言': SettingsPage.appearance,
      'rotate': SettingsPage.mangaReader,
      'landscape': SettingsPage.player,
      'anime extensions repo': SettingsPage.sources,
      '小说扩展仓库': SettingsPage.sources,
    };
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    for (final MapEntry(:key, :value) in words.entries) {
      expect(
        searchSettings(key, en).map((e) => e.page),
        contains(value),
        reason: key,
      );
    }
  });

  test('lists a setting once', () {
    for (final query in ['flash', 'subtitle', 'download', 'e']) {
      final names = [
        for (final e in searchSettings(query, en))
          '${e.page.name} ${e.tab?.name} ${e.title(en)}',
      ];
      expect(names.toSet().length, names.length, reason: query);
    }
  });

  test('works in French, without the accents', () {
    expect(searchSettings('apparence', AppLocalizationsFr()), isNotEmpty);
  });

  test('an empty query finds nothing', () {
    expect(searchSettings('   ', en), isEmpty);
  });
}
