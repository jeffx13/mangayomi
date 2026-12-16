import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/l10n/generated/app_localizations_fr.dart';
import 'package:mangayomi/modules/more/settings/settings_index.dart';
import 'package:mangayomi/modules/more/settings/settings_search.dart';

/// Rows that perform an action or show information rather than change a
/// setting, so there's nothing to search for.
const _notIndexed = {
  'reset',
  'installed_version',
  'latest_version',
  'last_sync',
  'get_sync_server',
  'sync_button_sync',
  'sync_button_upload',
  'sync_button_download',
  'device_sync_add_device',
  'device_sync_host',
  'device_sync_leave',
  'device_sync_no_paired',
  'device_sync_paste',
  'device_sync_scan',
  'speed',
  'start_server_on_launch',
  'display',
};

void main() {
  final en = AppLocalizationsEn();

  // A row left out of the index cannot be found by search (#search-2).
  test('every settings row is in the index', () {
    final indexed = RegExp(r'\((?:AppLocalizations )?l\)\s*=>\s*l\.(\w+)')
        .allMatches(
          File('lib/modules/more/settings/settings_index.dart')
              .readAsStringSync(),
        )
        .map((m) => m.group(1)!)
        .toSet();
    final files = [
      ...Directory('lib/modules/more/settings')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
          ),
      File('lib/modules/novel/widgets/novel_reader_settings_sheet.dart'),
      File('lib/modules/novel/widgets/novel_general_settings_tab.dart'),
      File('lib/modules/novel/tts/tts_settings_tab.dart'),
    ];
    final row = RegExp(
      r'Shiori(Switch|Setting|Value|Slider)Row|NovelSwitchSetting|NovelSettingSection',
    );
    final title = RegExp(r'^\s*title:\s*(?:context\.)?l10n!?\.(\w+)[,(]');
    final missing = <String>{};
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final key = title.firstMatch(lines[i])?.group(1);
        if (key == null || indexed.contains(key) || _notIndexed.contains(key)) {
          continue;
        }
        if (lines.sublist(i < 4 ? 0 : i - 4, i).any(row.hasMatch)) {
          missing.add('$key (${file.path})');
        }
      }
    }
    final switches = File(
      'lib/modules/more/settings/reader/reader_switches.dart',
    ).readAsStringSync();
    for (final m in RegExp(
      r'^\s*\w+ => l10n\.(\w+),',
      multiLine: true,
    ).allMatches(switches)) {
      final key = m.group(1)!;
      if (!indexed.contains(key) && !_notIndexed.contains(key)) {
        missing.add('$key (reader_switches.dart)');
      }
    }
    expect(
      missing,
      isEmpty,
      reason: 'add them to settingsIndex, or to _notIndexed if they only act',
    );
  });

  // An entry whose row was removed sends the user to a screen without it.
  test('every indexed title is still on a settings screen', () {
    final screens = [
      for (final dir in [
        'lib/modules/more/settings',
        'lib/modules/more/data_and_storage',
      ])
        ...Directory(dir)
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.endsWith('.dart') &&
                  !f.path.endsWith('.g.dart') &&
                  !f.path.endsWith('settings_index.dart'),
            ),
      File('lib/modules/reader_common/utils/reader_orientation.dart'),
      File('lib/modules/more/categories/categories_screen.dart'),
      File('lib/modules/more/vocabulary/vocabulary_screen.dart'),
      File('lib/modules/novel/widgets/novel_reader_settings_sheet.dart'),
      File('lib/modules/novel/widgets/novel_general_settings_tab.dart'),
      File('lib/modules/novel/tts/tts_settings_tab.dart'),
      File('lib/modules/novel/book_reader/book_options_sheet.dart'),
      File('lib/modules/lookup/book_lookup_settings.dart'),
    ].map((f) => f.readAsStringSync()).join('\n');
    final stale = RegExp(r'\((?:AppLocalizations )?l\)\s*=>\s*l\.(\w+)')
        .allMatches(
          File('lib/modules/more/settings/settings_index.dart')
              .readAsStringSync(),
        )
        .map((m) => m.group(1)!)
        .where((key) => !RegExp('\\.$key\\b').hasMatch(screens))
        .toSet();
    expect(stale, isEmpty);
  });

  test('every indexed route exists in the router', () {
    final router = File('lib/router/router.dart').readAsStringSync();
    final routes = RegExp(r'name:\s*"(\w+)"')
        .allMatches(router)
        .map((m) => '/${m.group(1)}')
        .toSet();
    final missing = settingsIndex
        .map((e) => e.route)
        .where((r) => !routes.contains(r))
        .toSet();
    expect(missing, isEmpty);
  });

  test('every entry has a title in English', () {
    for (final entry in settingsIndex) {
      expect(entry.title(en).trim(), isNotEmpty);
      expect(entry.section(en).trim(), isNotEmpty);
    }
  });

  test('accents and case do not matter', () {
    expect(foldForSearch('Thème Écran'), 'theme ecran');
    expect(foldForSearch('Wi-Fi'), 'wifi');
  });

  test('finds a setting by its name, wherever it lives', () {
    final hits = searchSettings('wifi', en);
    expect(hits, isNotEmpty);
    expect(
      hits.every(
        (e) => '${e.title(en)} ${e.subtitle?.call(en) ?? ''}'
            .toLowerCase()
            .contains('wi'),
      ),
      isTrue,
    );
  });

  test('every word must match; a title match ranks first', () {
    final hits = searchSettings('pure black', en);
    expect(hits, isNotEmpty);
    expect(hits.first.title(en).toLowerCase(), contains('pure black'));
  });

  test('works in French, without the accents', () {
    final fr = AppLocalizationsFr();
    expect(searchSettings('apparence', fr), isNotEmpty);
  });

  test('finds the backup settings in Data and storage', () {
    final hits = searchSettings('backup', en);
    expect(hits.map((e) => e.route), contains('/dataAndStorage'));
    expect(searchSettings('clear library', en).first.route, '/dataAndStorage');
  });

  test('an empty query finds nothing', () {
    expect(searchSettings('   ', en), isEmpty);
  });

  test('the app font can be found in Appearance', () {
    final hits = searchSettings('font', en);

    expect(hits.any((e) => e.route == '/appearance'), isTrue);
  });
}
