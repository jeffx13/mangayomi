// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get library => 'Library';

  @override
  String get updates => 'Updates';

  @override
  String get history => 'History';

  @override
  String get browse => 'Browse';

  @override
  String get more => 'More';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'Open random title';

  @override
  String get import => 'Import';

  @override
  String get open_video_files => 'Open video files';

  @override
  String get filter => 'Filter';

  @override
  String get ignore_filters => 'Ignore filters';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get unread => 'Unread';

  @override
  String get unwatched => 'Unwatched';

  @override
  String get started => 'Started';

  @override
  String get bookmarked => 'Bookmarked';

  @override
  String get sort => 'Sort';

  @override
  String get alphabetically => 'Alphabetically';

  @override
  String get last_read => 'Last read';

  @override
  String get last_watched => 'Last watched';

  @override
  String get last_update_check => 'Last update check';

  @override
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You are deleting all $count $entryTypePlural of this title from the library.',
      one:
          'You are deleting the only $entryType of this title from the library.',
    );
    return '$_temp0\nThis will also remove the title from your library.\n\nNote: The files themselves will not be deleted.';
  }

  @override
  String get chapter => 'chapter';

  @override
  String get episode => 'episode';

  @override
  String get unread_count => 'Unread count';

  @override
  String get unwatched_count => 'Unwatched count';

  @override
  String get latest_chapter => 'Latest chapter';

  @override
  String get latest_episode => 'Latest episode';

  @override
  String get date_added => 'Date added';

  @override
  String get display => 'Display';

  @override
  String get display_mode => 'Display mode';

  @override
  String get compact_grid => 'Compact grid';

  @override
  String get compression_level => 'Compression level';

  @override
  String compression_info(Object level) {
    return 'The higher the compression, the less space the backup file takes, but it uses more CPU. Default: $level';
  }

  @override
  String get comfortable_grid => 'Comfortable grid';

  @override
  String get cover_only_grid => 'Cover-only grid';

  @override
  String get list => 'List';

  @override
  String get badges => 'Badges';

  @override
  String get downloaded_chapters => 'Downloaded chapters';

  @override
  String get downloaded_episodes => 'Downloaded episodes';

  @override
  String get language => 'Language';

  @override
  String get tabs => 'Tabs';

  @override
  String get show_category_tabs => 'Show category tabs';

  @override
  String get show_numbers_of_items => 'Show numbers of items';

  @override
  String get other => 'Other';

  @override
  String get show_continue_reading_buttons => 'Show continue reading buttons';

  @override
  String get show_continue_watching_buttons => 'Show continue watching buttons';

  @override
  String get empty_library => 'Empty library';

  @override
  String get search => 'Search';

  @override
  String get no_recent_updates => 'No recent updates';

  @override
  String get remove_everything => 'Remove everything';

  @override
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'Remove the history of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get last_used => 'Last used';

  @override
  String get pinned => 'Pinned';

  @override
  String get sources => 'Sources';

  @override
  String get install => 'Install';

  @override
  String get update => 'Update';

  @override
  String update_named(String name) {
    return 'Update $name';
  }

  @override
  String get latest => 'Latest';

  @override
  String get extensions => 'Extensions';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'Change source';

  @override
  String get mass_migration_title => 'Change source for all';

  @override
  String get mass_migration_leave_title => 'Stop changing sources?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already changed stay changed; the rest stay as they are.';

  @override
  String get mass_migration_preview_items => 'Choose titles';

  @override
  String get mass_migration_destination_source => 'New source';

  @override
  String get mass_migration_no_library_items => 'No titles in your library';

  @override
  String get mass_migration_no_destination_sources =>
      'No other sources are installed.';

  @override
  String get mass_migration_installed => 'Installed';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Choose the new source';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Finding matches in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Title $current of $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Matched so far: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'No match: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Review matches for $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Found matches: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'No matches: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Selected to change: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finish review';

  @override
  String mass_migration_migrate_selected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return 'Change the source of $_temp0';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Changing to $source';
  }

  @override
  String get mass_migration_no_items_selected => 'No titles selected.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Changing title $current of $total';
  }

  @override
  String get mass_migration_complete => 'Sources changed';

  @override
  String get mass_migration_complete_success_message =>
      'All selected titles have their new source.';

  @override
  String get mass_migration_complete_partial_message =>
      'Done, but a few titles still need a look.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processed';

  @override
  String get mass_migration_matched => 'Matched';

  @override
  String get mass_migration_migrated => 'Changed';

  @override
  String get mass_migration_skipped => 'Skipped';

  @override
  String get mass_migration_failed => 'Failed';

  @override
  String get mass_migration_failed_items => 'Failed titles';

  @override
  String get mass_migration_exit => 'Done';

  @override
  String get mass_migration_no_destination_match =>
      'No destination match found';

  @override
  String get mass_migration_no_destination_chapters =>
      'The new source lists no chapters, so this title\'s source can\'t be changed.';

  @override
  String get mass_migration_no_destination_episodes =>
      'The new source lists no episodes, so this title\'s source can\'t be changed.';

  @override
  String mass_migration_query(Object query) {
    return 'Query: $query';
  }

  @override
  String get mass_migration_skip => 'Skip';

  @override
  String get mass_migration_loading => 'Loading...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'Choose another result';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'And $count more...';
  }

  @override
  String get mass_migration_unknown_title => 'Unknown title';

  @override
  String get mass_migration_unknown_match => 'Unknown match';

  @override
  String get mass_migration_unknown_source => 'Unknown source';

  @override
  String get migrate_confirm => 'Change source?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, newest $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Yours: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Yours: $count, read to $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Changing the source deletes the old titles\' downloads.',
      one: 'Changing the source deletes the old title\'s downloads.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Bookmarks, highlights and notes of $chapters not listed there will be lost.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episodes $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Chapters $first–$last';
  }

  @override
  String get clean_database => 'Clean database';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entries',
      one: '1 entry',
    );
    return 'Database cleaned! $_temp0 removed';
  }

  @override
  String get clean_database_desc =>
      'Removes titles that are not in the library, with their history. Local files stay.';

  @override
  String get incognito_mode => 'Incognito mode';

  @override
  String get incognito_mode_description => 'Pauses reading history';

  @override
  String mode_turned_off(String mode) {
    return '$mode turned off';
  }

  @override
  String get downloaded_only => 'Downloaded only';

  @override
  String get downloaded_only_description =>
      'Only show downloaded titles in your library';

  @override
  String get download_queue => 'Download queue';

  @override
  String get categories => 'Categories';

  @override
  String get statistics => 'Statistics';

  @override
  String get stats_days => 'Days';

  @override
  String get stats_week => 'Week';

  @override
  String get stats_month => 'Month';

  @override
  String get stats_year => 'Year';

  @override
  String get stats_this_week => 'This week';

  @override
  String get stats_week_figure => 'this week';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'This month';

  @override
  String get stats_this_year => 'This year';

  @override
  String get stats_in_a_row => 'in a row';

  @override
  String get stats_words_saved => 'words saved';

  @override
  String get stats_minutes_a_day => 'Minutes a day';

  @override
  String get stats_hours_a_month => 'Hours a month';

  @override
  String stats_counted_since(String date) {
    return 'Counted since $date. Nothing from before is known.';
  }

  @override
  String get stats_nothing => 'Nothing read or watched';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString characters',
      one: '1 character',
    );
    return '$_temp0';
  }

  @override
  String stats_words(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiobook';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get open_source_licenses => 'Open source licenses';

  @override
  String get open_source_licenses_subtitle =>
      'The packages Tabiyomi is built with, and their licenses';

  @override
  String get open_source_licenses_empty =>
      'No license information is available.';

  @override
  String get help => 'Help';

  @override
  String get no_downloads => 'No downloads';

  @override
  String get edit_categories => 'Edit categories';

  @override
  String get add => 'Add';

  @override
  String get add_category => 'Add category';

  @override
  String get update_these_titles => 'Update these titles';

  @override
  String get show_in_the_library => 'Show in the library';

  @override
  String get all_categories => 'All categories';

  @override
  String get all_categories_hint => 'Order, add, delete';

  @override
  String category_hidden(String name) {
    return 'Hid “$name”';
  }

  @override
  String get name => 'Name';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      'A category with this name already exist!';

  @override
  String get delete_category => 'Delete category';

  @override
  String delete_category_msg(Object name) {
    return 'Do you wish to delete the category $name?';
  }

  @override
  String get rename_category => 'Rename category';

  @override
  String get general => 'General';

  @override
  String get app_language => 'App language';

  @override
  String get default_subtitle_language => 'Default subtitle language';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get dark_mode => 'Dark mode';

  @override
  String get follow_system_theme => 'Follow the device';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get pure_black_dark_mode => 'Pure black';

  @override
  String get tint_surfaces_with_palette => 'Tint backgrounds';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colors backgrounds, cards and bars too, not only buttons';

  @override
  String get timestamp => 'Dates';

  @override
  String get relative_timestamp => 'Relative dates';

  @override
  String get relative_timestamp_short => 'Short (Today, Yesterday)';

  @override
  String get relative_timestamp_long => 'Long (3 days ago)';

  @override
  String get date_format => 'Date format';

  @override
  String get reader => 'Reader';

  @override
  String get refresh => 'Refresh';

  @override
  String get reader_subtitle => 'Display, pages, controls, chapters';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'Left to right';

  @override
  String get reading_mode_right_to_left => 'Right to left';

  @override
  String get reading_mode_vertical_continuous => 'Vertical continuous';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed => 'Double tap animation speed';

  @override
  String get double_tap => 'Double tap';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Panel by panel';

  @override
  String get sharpen_pages => 'Sharpen soft pages';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Fast';

  @override
  String get no_animation => 'No animation';

  @override
  String get animate_page_transitions => 'Animate page transitions';

  @override
  String get crop_borders => 'Crop borders';

  @override
  String get downloads => 'Downloads';

  @override
  String get download_location => 'Download location';

  @override
  String get custom_location => 'Custom location';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'On My iPad',
      'other': 'On My iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Only on Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Save as CBZ archive';

  @override
  String get delete_download_after_reading =>
      'Delete download after reading or watching';

  @override
  String get delete_after_reading_slot => 'Delete which chapter or episode';

  @override
  String get delete_after_reading_last => 'The one just read or watched';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapters or episodes back',
      one: '1 chapter or episode back',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Keeping a few finished chapters or episodes lets you go back to them offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Also delete bookmarked chapters and episodes';

  @override
  String get auto_download => 'Auto download';

  @override
  String get download_new_chapters => 'Download new chapters';

  @override
  String get download_new_chapters_subtitle =>
      'After a library update, queue the new unread chapters of titles already in the library';

  @override
  String get download_new_chapters_included => 'Only these categories';

  @override
  String get download_new_chapters_excluded => 'Except these categories';

  @override
  String get download_new_chapters_all_categories => 'All categories';

  @override
  String get download_ahead => 'Download ahead while reading';

  @override
  String get download_ahead_subtitle =>
      'While reading a downloaded chapter of a title in the library, download the next unread ones.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Next $n chapters',
      one: 'Next chapter',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Download ahead while watching';

  @override
  String get download_ahead_watching_subtitle =>
      'While watching a downloaded episode of a title in the library, download the next unwatched ones.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Next $n episodes',
      one: 'Next episode',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Concurrent downloads';

  @override
  String get only_include_pinned_sources => 'Only include pinned sources';

  @override
  String get nsfw_sources => 'NSFW (18+) sources';

  @override
  String get nsfw_sources_show => 'Show in sources and extensions lists';

  @override
  String get nsfw_sources_info =>
      'This does not prevent unofficial or potentially incorrectly flagged extensions from surfacing NSFW (18+) content within the app';

  @override
  String get version => 'Version';

  @override
  String get check_for_update => 'Check for update';

  @override
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'Enable logging';

  @override
  String get share_app_logs => 'Share app logs';

  @override
  String get no_app_logs => 'No logs.txt available!';

  @override
  String get failed => 'Failed!';

  @override
  String n_days_ago(Object days) {
    return '$days days ago';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get a_week_ago => 'A week ago';

  @override
  String get next_week => 'Next week';

  @override
  String get add_to_library => 'Add to library';

  @override
  String get completed => 'Completed';

  @override
  String get ongoing => 'Ongoing';

  @override
  String get on_hiatus => 'On hiatus';

  @override
  String get canceled => 'Canceled';

  @override
  String get publishing_finished => 'Publishing finished';

  @override
  String get unknown => 'Unknown';

  @override
  String get error => 'Error';

  @override
  String error_with_message(Object error) {
    return 'Error: $error';
  }

  @override
  String get no_pages_available => 'Error: no pages available';

  @override
  String get set_categories => 'Set categories';

  @override
  String get edit => 'Edit';

  @override
  String get in_library => 'In library';

  @override
  String get filter_scanlator_groups => 'Filter scanlator groups';

  @override
  String get reset => 'Reset';

  @override
  String get source_title => 'Source title';

  @override
  String get create_extension => 'Create extension';

  @override
  String get developer_mode => 'Developer mode';

  @override
  String get developer_mode_subtitle =>
      'Show extension developer tools (create extension, edit code)';

  @override
  String get choose_extension_language => 'Choose extension language';

  @override
  String get lang => 'Language';

  @override
  String get base_url => 'Base URL';

  @override
  String get api_url_optional => 'API URL (optional)';

  @override
  String get icon_url => 'Icon URL';

  @override
  String get source_icon_url => 'Source icon URL';

  @override
  String get notes => 'Notes';

  @override
  String get extension_name_example => 'ex: myAnime';

  @override
  String get language_code_example => 'ex: en';

  @override
  String get base_url_example => 'ex: https://example.com';

  @override
  String get api_url_example => 'ex: https://api.example.com';

  @override
  String get extension_notes_example => 'ex: this extension requires login';

  @override
  String get type => 'Type';

  @override
  String get target => 'Target';

  @override
  String get source_type_single => 'Single';

  @override
  String get source_type_multi => 'Multi';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader compiled JS';

  @override
  String get source_created_successfully => 'Source created successfully';

  @override
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'Source already exists';

  @override
  String get error_when_creating_source => 'Error when creating source';

  @override
  String get error_when_updating_source => 'Error when updating source';

  @override
  String get cookies_deleted => 'Cookies deleted!';

  @override
  String get delete_all_cookies => 'Delete all cookies';

  @override
  String get chapter_number => 'Chapter number';

  @override
  String get episode_number => 'Episode number';

  @override
  String get share => 'Share';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missing $count chapters',
      one: 'Missing 1 chapter',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'No description';

  @override
  String get resume => 'Resume';

  @override
  String get read => 'Read';

  @override
  String get watch => 'Watch';

  @override
  String get popular => 'Popular';

  @override
  String get open_in_browser => 'Open in browser';

  @override
  String get clear_cookie => 'Clear cookie';

  @override
  String get show_page_number => 'Show page number';

  @override
  String get from_library => 'From library';

  @override
  String get downloaded_chapter => 'Downloaded chapter';

  @override
  String get all_pages => 'All pages';

  @override
  String page(Object page) {
    return 'Page $page';
  }

  @override
  String get global_search => 'Search all sources';

  @override
  String get color_blend_level => 'Tint strength';

  @override
  String get accent_from_covers => 'Colors from covers';

  @override
  String get accent_from_covers_subtitle =>
      'A title\'s buttons and links take the color of its cover';

  @override
  String get own_color => 'Own color';

  @override
  String get own_color_hue => 'Hue';

  @override
  String get own_color_lightness => 'Lightness';

  @override
  String get own_color_hex => 'Hex code';

  @override
  String get own_color_hex_help => 'Six characters, 0-9 and A-F.';

  @override
  String get own_color_use => 'Use color';

  @override
  String get app_icon => 'Icon';

  @override
  String get app_icon_failed => 'The icon couldn\'t be changed';

  @override
  String get color_persimmon => 'Persimmon';

  @override
  String get color_pine => 'Pine';

  @override
  String current(Object char) {
    return 'Current $char';
  }

  @override
  String finished(Object char) {
    return 'Finished $char';
  }

  @override
  String next(Object char) {
    return 'Next $char';
  }

  @override
  String previous(Object char) {
    return 'Previous $char';
  }

  @override
  String get no_result => 'No results';

  @override
  String settings_search_none(String query) {
    return 'No setting found for “$query”';
  }

  @override
  String get send => 'Send';

  @override
  String get delete => 'Delete';

  @override
  String get start_downloading => 'Start downloading now';

  @override
  String get retry => 'Retry';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'Could not download $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done downloaded, $failed failed';
  }

  @override
  String get waiting_for_wifi => 'Waiting for Wi-Fi';

  @override
  String get waiting_for_network => 'Waiting for network';

  @override
  String get downloads_wait_for_network =>
      'No connection. Downloads continue when it returns.';

  @override
  String get download_no_video => 'The source returned no downloadable video';

  @override
  String get download_source_timeout => 'The source didn\'t answer in time';

  @override
  String get cancel_all_downloads => 'Cancel all downloads';

  @override
  String get cancel_all_downloads_msg =>
      'Cancel every download in the queue? What they saved so far is deleted.';

  @override
  String get clear_failed_downloads => 'Clear failed';

  @override
  String get clear_failed_downloads_msg =>
      'Remove the failed downloads from the queue?';

  @override
  String update_check_failed(String reason) {
    return 'Could not check for updates: $reason';
  }

  @override
  String get retry_failed => 'Retry failed';

  @override
  String get backup_created => 'Backup created';

  @override
  String backup_failed(String reason) {
    return 'Backup failed: $reason';
  }

  @override
  String get backup_unrecognized =>
      'This file is not a backup the app can restore.';

  @override
  String restore_failed(String reason) {
    return 'Could not restore: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Backup restored, but not synced yet: $reason\nThe next sync sends it.';
  }

  @override
  String get add_chapters => 'Add chapters';

  @override
  String get delete_chapters => 'Delete from the library?';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'Default';

  @override
  String get total_chapters => 'Total chapters';

  @override
  String get total_episodes => 'Total episodes';

  @override
  String get import_files => 'Files';

  @override
  String get split_epub_chapters => 'Split into chapters';

  @override
  String get split_epub_chapters_description =>
      'Import each EPUB chapter as a separate entry';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'Nothing read recently';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

  @override
  String get status => 'Status';

  @override
  String get not_started => 'Not started';

  @override
  String get score => 'Score';

  @override
  String get start_date => 'Start date';

  @override
  String get finish_date => 'Finish date';

  @override
  String get reading => 'Reading';

  @override
  String get on_hold => 'On hold';

  @override
  String get dropped => 'Dropped';

  @override
  String get plan_to_read => 'Plan to read';

  @override
  String get re_reading => 'Rereading';

  @override
  String get chapters => 'Chapters';

  @override
  String get add_tracker => 'Add tracking';

  @override
  String get one_tracker => '1 tracker';

  @override
  String n_tracker(Object n) {
    return '$n trackers';
  }

  @override
  String get tracking => 'Tracking';

  @override
  String get syncing => 'Sync';

  @override
  String get sync_starting => 'Starting sync...';

  @override
  String get sync_finished => 'Sync finished';

  @override
  String get sync_pair_anew => 'Pair again';

  @override
  String get sync_unpaired => 'No longer paired';

  @override
  String get sync_away_help => 'Keep both on the same network or Tailscale.';

  @override
  String get sync_away => 'Host not reachable';

  @override
  String get sync_with_this_device => 'With this device\'s host';

  @override
  String sync_with_host(String server) {
    return 'With the host at $server';
  }

  @override
  String get sync_never => 'Not synced yet';

  @override
  String sync_last(String when) {
    return 'Last sync: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Synced at $time';
  }

  @override
  String get sync_failed => 'Sync failed';

  @override
  String get sync_restore_in_progress => 'Sync skipped — restore in progress';

  @override
  String sync_progress_percent(Object percent) {
    return 'Syncing… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Syncing…';

  @override
  String get sync_button_sync => 'Sync now';

  @override
  String get sync_button_upload => 'Upload only';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'The host takes over this $_temp0\'s library';
  }

  @override
  String get sync_button_upload_info =>
      'This device\'s data will overwrite the host\'s for anything it also has. Nothing on the host gets deleted.';

  @override
  String get sync_button_download => 'Download only';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'This $_temp0 gets everything from the host';
  }

  @override
  String get sync_button_download_info =>
      'Pulls in everything from the host. Nothing on this device gets deleted.';

  @override
  String get sync_status_unauthorized => 'Pair with the host again.';

  @override
  String get sync_on => 'Sync automatically';

  @override
  String get sync_auto => 'Also while the app is open';

  @override
  String get sync_once => 'Once, in one direction';

  @override
  String get sync_devices => 'Devices';

  @override
  String get sync_when_info => 'As you open, leave and come back to the app';

  @override
  String get sync_auto_off => 'Off';

  @override
  String get sync_auto_5_minutes => 'Every 5 minutes';

  @override
  String get sync_auto_10_minutes => 'Every 10 minutes';

  @override
  String get sync_auto_30_minutes => 'Every 30 minutes';

  @override
  String get sync_auto_1_hour => 'Every 1 hour';

  @override
  String get sync_auto_3_hours => 'Every 3 hours';

  @override
  String get sync_auto_6_hours => 'Every 6 hours';

  @override
  String get sync_auto_12_hours => 'Every 12 hours';

  @override
  String get description => 'Description';

  @override
  String get reorder_navigation => 'Customize navigation';

  @override
  String get reorder_navigation_description =>
      'Reorder the tabs and switch them on or off';

  @override
  String get nav_always_shown => 'Always shown';

  @override
  String get nav_not_shown => 'Not in the bar';

  @override
  String nav_shown_as(String name) {
    return 'In the bar as $name';
  }

  @override
  String get nav_order_help =>
      'Drag to change the order. Library and Activity take a part\'s name when it is the only one on.';

  @override
  String get tab_bar => 'Tab bar';

  @override
  String get tab_bar_glass => 'Glass';

  @override
  String get tab_bar_plain => 'Plain';

  @override
  String get tab_bar_small => 'Small';

  @override
  String get show_updates_badge => 'Show badge for new chapters';

  @override
  String get show_updates_badge_description =>
      'Count the chapters found since you last opened Updates';

  @override
  String get full_screen_player => 'Use fullscreen';

  @override
  String episode_progress(Object n) {
    return '$n in';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missing $count episodes',
      one: 'Missing 1 episode',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Manga sources';

  @override
  String get anime_sources => 'Anime sources';

  @override
  String get novel_sources => 'Novel sources';

  @override
  String get anime_extensions => 'Anime extensions';

  @override
  String get manga_extensions => 'Manga extensions';

  @override
  String get novel_extensions => 'Novel extensions';

  @override
  String get extension_settings => 'Extension settings';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'You don\'t have any categories yet';

  @override
  String get watching => 'Watching';

  @override
  String get plan_to_watch => 'Plan to watch';

  @override
  String get re_watching => 'Rewatching';

  @override
  String get episodes => 'Episodes';

  @override
  String get download => 'Download';

  @override
  String get upload => 'Upload';

  @override
  String get new_update_available => 'New update available';

  @override
  String get searching_for_updates => 'Searching for updates...';

  @override
  String get no_new_updates_available => 'No new updates available';

  @override
  String get uninstall => 'Uninstall';

  @override
  String uninstall_extension(Object ext) {
    return 'Uninstall $ext extension?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Double-tap to search all $type';
  }

  @override
  String get show_nav_double_tap_tooltip => 'Show double-tap search hint';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Show a tooltip on the Library tab explaining that double-tapping opens Global Search';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" is already in your library via $source.';
  }

  @override
  String get add_anyway => 'Add anyway';

  @override
  String get extension_detail => 'Extension details';

  @override
  String get scale_type => 'Scale type';

  @override
  String get scale_type_fit_screen => 'Fit screen';

  @override
  String get scale_type_stretch => 'Fill';

  @override
  String get scale_type_fit_width => 'Fit width';

  @override
  String get scale_type_fit_height => 'Fit height';

  @override
  String get scale_type_original_size => 'Original size';

  @override
  String get page_preload_amount => 'Pages loaded ahead';

  @override
  String get page_preload_amount_subtitle =>
      'How many pages to load ahead while reading. More make reading smoother but use more storage and data.';

  @override
  String get image_loading_error => 'This image couldn\'t be loaded';

  @override
  String get page_error_no_connection => 'No connection';

  @override
  String get page_error_busy => 'The server is busy';

  @override
  String get page_error_not_found => 'Page not found';

  @override
  String get add_episodes => 'Add episodes';

  @override
  String get video_quality => 'Quality';

  @override
  String get video_subtitle => 'Subtitle';

  @override
  String get check_for_extension_updates => 'Check for extension updates';

  @override
  String get auto_extensions_updates => 'Auto extension updates';

  @override
  String get check_for_app_updates => 'Check for app updates on startup';

  @override
  String get reading_mode => 'Reading mode';

  @override
  String get custom_filter => 'Custom filter';

  @override
  String get background_from_page => 'From the page';

  @override
  String get background_from_page_hint =>
      'Pages take the color of their own edges; strips stay black';

  @override
  String get background_color => 'Background color';

  @override
  String get white => 'White';

  @override
  String get black => 'Black';

  @override
  String get grey => 'Gray';

  @override
  String get automaic => 'Automatic';

  @override
  String get load_more => 'Load more';

  @override
  String get cancel_all_for_this_series => 'Cancel all for this title';

  @override
  String get move_to_top => 'Move to top';

  @override
  String get move_series_to_top => 'Move title to top';

  @override
  String get move_to_bottom => 'Move to bottom';

  @override
  String get move_series_to_bottom => 'Move title to bottom';

  @override
  String get login => 'Log in';

  @override
  String login_into(Object tracker) {
    return 'Log in to $tracker';
  }

  @override
  String get email_adress => 'Email address';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

  @override
  String get password => 'Password';

  @override
  String log_out_from(Object tracker) {
    return 'Log out of $tracker?';
  }

  @override
  String get log_out => 'Log out';

  @override
  String get update_pending => 'Update pending';

  @override
  String get update_all => 'Update all';

  @override
  String get backup_and_restore => 'Backup and restore';

  @override
  String get create_backup => 'Create backup';

  @override
  String get backup_now_without_keys => 'Everything but keys and sign-ins';

  @override
  String get backup_now_all => 'Everything, with keys and sign-ins';

  @override
  String get back_up_now => 'Back up now';

  @override
  String get restore_backup => 'Restore backup';

  @override
  String get encrypt_backups => 'Encrypt backups';

  @override
  String get encrypt_backups_info =>
      'Password-protect backup files using AES encryption';

  @override
  String get no_secure_storage => 'No secure storage found';

  @override
  String get no_keyring_warning =>
      'This system doesn\'t have a keyring service available (e.g. gnome-keyring or kwallet on Linux), so the password can\'t be stored securely.\n\nStore it unencrypted in the local app database instead? Anyone with access to this device\'s app data would be able to read it.';

  @override
  String get backup_store_unencrypted => 'Store unencrypted';

  @override
  String get enter_backup_password => 'Enter backup password';

  @override
  String get incorrect_password_try_again => 'Incorrect password, try again.';

  @override
  String get set_backup_password => 'Set backup password';

  @override
  String get confirm_password => 'Confirm password';

  @override
  String get passwords_do_not_match => 'Passwords do not match';

  @override
  String get password_required_to_restore =>
      'A password is required to restore this backup.';

  @override
  String get backup_frequency => 'Backup frequency';

  @override
  String get backup_location => 'Backup location';

  @override
  String get backup_and_restore_warning_info =>
      'You should keep copies of backups in other places as well';

  @override
  String get every_6_hours => 'Every 6 hours';

  @override
  String get every_12_hours => 'Every 12 hours';

  @override
  String get daily => 'Daily';

  @override
  String get every_2_days => 'Every 2 days';

  @override
  String get weekly => 'Weekly';

  @override
  String get restore_sync_question_title => 'Sync this restore?';

  @override
  String get restore_sync_question_message_replace =>
      'This device syncs with your other devices. Upload the restored library now? What the backup holds replaces what they have; titles it lacks stay there. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device syncs with your other devices. Sync what this restore changed now? Newer data on them is kept. If not, it goes up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Yes, sync';

  @override
  String get restore_sync_disabled_question_title =>
      'Sync is currently disabled';

  @override
  String get restore_sync_disabled_question_message =>
      'Sync is turned off. Turn it back on and upload the restored data?';

  @override
  String get restore_sync_question_reenable => 'Yes, re-enable and sync';

  @override
  String get restore_sync_question_keep_disabled => 'Keep it disabled';

  @override
  String get restore_sync_uploading => 'Syncing the restored data…';

  @override
  String get restore_sync_upload_success => 'Restored data synced';

  @override
  String get services => 'Services';

  @override
  String get tracking_warning_info =>
      'What you read or watch is sent to these sites. Link a title with Tracking on its page.';

  @override
  String get use_page_tap_zones => 'Tap the sides to turn pages';

  @override
  String get manage_trackers => 'Manage trackers';

  @override
  String get restore => 'Restore';

  @override
  String get restore_here => 'Restore here';

  @override
  String get save_as => 'Save as';

  @override
  String get backups => 'Backups';

  @override
  String get by_name => 'By name';

  @override
  String get chapter_order => 'Chapter order';

  @override
  String get sort_in_order => 'In order';

  @override
  String get sort_by_date => 'By date';

  @override
  String get sort_by_group => 'By group';

  @override
  String get sort_first_to_last => 'First to last';

  @override
  String get sort_last_to_first => 'Last to first';

  @override
  String get sort_oldest_first => 'Oldest first';

  @override
  String get sort_newest_first => 'Newest first';

  @override
  String get sort_a_to_z => 'A to Z';

  @override
  String get sort_z_to_a => 'Z to A';

  @override
  String get use_for_all_manga => 'Use for all manga';

  @override
  String get use_for_all_novels => 'Use for all novels';

  @override
  String get use_for_all_anime => 'Use for all anime';

  @override
  String get default_order_changed => 'Default order changed';

  @override
  String get installed => 'Installed';

  @override
  String get auto_scroll => 'Auto scroll';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get video_audio => 'Audio';

  @override
  String get player => 'Player';

  @override
  String get markEpisodeAsSeenSetting =>
      'At what point to mark the episode as seen';

  @override
  String get mark_duplicate_chapters_read =>
      'Mark duplicate chapter numbers as read';

  @override
  String get skip_read_chapters => 'Skip read chapters';

  @override
  String get skip_read_chapters_subtitle =>
      'Next and previous chapter go past the ones already read.';

  @override
  String get skip_filtered_chapters => 'Skip filtered chapters';

  @override
  String get skip_duplicate_chapters => 'Skip duplicate chapters';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Read one copy of each chapter number, from the same scanlator when there is one.';

  @override
  String get default_playback_speed_length => 'Default playback speed';

  @override
  String get updateProgressAfterReading => 'Update progress after reading';

  @override
  String get no_sources_installed => 'No sources installed!';

  @override
  String get show_extensions => 'Show extensions';

  @override
  String get skip_back_forward_by => 'Skip back and forward by';

  @override
  String get skip_back_forward_by_info =>
      'In the player, on the lock screen and in read aloud';

  @override
  String get enable_auto_skip => 'Skip automatically';

  @override
  String get aniskip_button_timeout => 'Skip button stays for';

  @override
  String get skip_opening => 'Skip opening';

  @override
  String get skip_ending => 'Skip ending';

  @override
  String get skip_recap => 'Skip recap';

  @override
  String get openings_endings => 'Openings and endings';

  @override
  String get enable_auto_skip_info => 'Off shows a Skip button instead';

  @override
  String get aniskip_about =>
      'From AniSkip for anime, from TheIntroDB and IntroDB for other series and films';

  @override
  String get aniskip_searching => 'Looking for this episode…';

  @override
  String get aniskip_no_times => 'No times for this episode';

  @override
  String get aniskip_no_show => 'Show not found';

  @override
  String get aniskip_failed => 'The times couldn\'t be loaded';

  @override
  String get aniskip_show => 'Show';

  @override
  String get own_skip_times => 'This show\'s own times';

  @override
  String get own_skip_times_info => 'Used where viewers marked none.';

  @override
  String get skip_button_jumps => 'Skip button jumps';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Recap';

  @override
  String get skip_starts_at => 'Starts at';

  @override
  String get skip_ending_too_long =>
      'Not skipped: an ending has to be shorter than half the episode';

  @override
  String get skip_ending_too_long_file =>
      'Not skipped: an ending has to be shorter than half the file';

  @override
  String get opening_skipped => 'Opening skipped';

  @override
  String get ending_skipped => 'Ending skipped';

  @override
  String get recap_skipped => 'Recap skipped';

  @override
  String get fullscreen => 'Fullscreen';

  @override
  String get fullscreen_wayland_info =>
      'Under Wayland, not applied on opening: switching the window to fullscreen can freeze the app (a Flutter bug)';

  @override
  String get update_library => 'Update library';

  @override
  String get update_category => 'Update category';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed failed',
      zero: '',
    );
    return '$cur of $max$_temp0';
  }

  @override
  String get library_update_running => 'A library update is already running';

  @override
  String get next_chapter => 'Next chapter';

  @override
  String get next_5_chapters => 'Next 5 chapters';

  @override
  String get next_10_chapters => 'Next 10 chapters';

  @override
  String get next_25_chapters => 'Next 25 chapters';

  @override
  String get all_chapters => 'All chapters';

  @override
  String get next_episode => 'Next episode';

  @override
  String get next_5_episodes => 'Next 5 episodes';

  @override
  String get next_10_episodes => 'Next 10 episodes';

  @override
  String get next_25_episodes => 'Next 25 episodes';

  @override
  String get all_episodes => 'All episodes';

  @override
  String get cover_saved => 'Cover saved';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'Set as cover';

  @override
  String get use_this_as_cover_art => 'Use this as cover art?';

  @override
  String get save => 'Save';

  @override
  String get picture_saved => 'Picture saved';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'Cover updated';

  @override
  String get cover_removed => 'Cover removed';

  @override
  String cover_too_large(String size) {
    return 'The cover image is larger than 5 MB ($size MB), so it was skipped.';
  }

  @override
  String get all => 'All';

  @override
  String tv_category_hidden(Object name) {
    return 'Hid “$name” · hold OK on “All” to unhide';
  }

  @override
  String get tv_no_hidden_categories => 'No hidden categories';

  @override
  String get include_subtitles => 'Include subtitles';

  @override
  String get blend_mode_default => 'Default';

  @override
  String get blend_mode_multiply => 'Multiply';

  @override
  String get blend_mode_screen => 'Screen';

  @override
  String get blend_mode_overlay => 'Overlay';

  @override
  String get blend_mode_colorDodge => 'ColorDodge';

  @override
  String get blend_mode_lighten => 'Lighten';

  @override
  String get blend_mode_colorBurn => 'ColorBurn';

  @override
  String get blend_mode_darken => 'Darken';

  @override
  String get blend_mode_difference => 'Difference';

  @override
  String get blend_mode_saturation => 'Saturation';

  @override
  String get blend_mode_softLight => 'SoftLight';

  @override
  String get blend_mode_plus => 'Plus';

  @override
  String get blend_mode_exclusion => 'Exclusion';

  @override
  String get custom_color_filter => 'Custom color filter';

  @override
  String get color_filter_blend_mode => 'Color filter blend mode';

  @override
  String get enable_all => 'Enable all';

  @override
  String get disable_all => 'Disable all';

  @override
  String get font => 'Font';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'Color';

  @override
  String get font_size => 'Font size';

  @override
  String get text => 'Text';

  @override
  String get border => 'Border';

  @override
  String get background => 'Background';

  @override
  String get no_subtite_warning_message =>
      'Has no effect because there aren\'t any subtitle tracks in this video';

  @override
  String get grid_size => 'Grid size';

  @override
  String n_per_row(Object n) {
    return '$n per row';
  }

  @override
  String get horizontal_continious => 'Horizontal continuous';

  @override
  String get edit_code => 'Edit code';

  @override
  String get subtitles_on_by_default => 'Turn subtitles on';

  @override
  String get subtitles_on_by_default_info =>
      'Off, episodes start without subtitles until you pick a track';

  @override
  String get use_libass => 'Styled subtitles (ASS)';

  @override
  String get use_libass_info =>
      'Draws subtitles with their own fonts, colors and places. Off, all are plain text in your style.';

  @override
  String get override_ass_subtitles => 'Use my subtitle style';

  @override
  String get override_ass_subtitles_info =>
      'Applies your size and colors to every subtitle, ASS included. When off, subtitles use their default style';

  @override
  String get torrent_stream => 'Torrent stream';

  @override
  String get add_torrent => 'Add torrent';

  @override
  String get enter_torrent_hint_text => 'Enter magnet or torrent file URL';

  @override
  String get torrent_url => 'Torrent URL';

  @override
  String get or => 'OR';

  @override
  String get advanced => 'Advanced';

  @override
  String n_hour_ago(Object hour) {
    return '$hour hour ago';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours hours ago';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute minute ago';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes minutes ago';
  }

  @override
  String n_day_ago(Object day) {
    return '$day day ago';
  }

  @override
  String get now => 'now';

  @override
  String get storage => 'Storage';

  @override
  String get cache_cleared => 'Cache cleared';

  @override
  String get clear_cache => 'Clear cache';

  @override
  String get backup_source_accounts_info =>
      'Accounts typed into a source\'s settings are saved only when the backup has a password';

  @override
  String get backup_keys_and_sign_ins => 'Keys and sign-ins';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Trackers, cookies, and translator, AI and speech keys';

  @override
  String get backup_keys_locked_note =>
      'The file is locked with a password. Nobody can open it without that password.';

  @override
  String get backup_lock_title => 'Lock this backup';

  @override
  String get backup_lock_info =>
      'Nobody can open the file without this password, not even to get your library back. Keep it somewhere safe.';

  @override
  String get backup_use_saved_password => 'Use my backup password';

  @override
  String get backup_creating => 'Creating the backup…';

  @override
  String get backup_opening => 'Opening the backup…';

  @override
  String get backup_locked_keys_info =>
      'This backup holds keys and sign-ins. Enter the password it was locked with.';

  @override
  String get backup_damaged => 'This backup file is damaged or incomplete.';

  @override
  String get backup_holds => 'This backup holds:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sign-ins',
      one: '1 sign-in',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keys',
      one: '1 key',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookies for $count sites',
      one: 'Cookies for 1 site',
    );
    return '$_temp0';
  }

  @override
  String backup_list_line(String what, String names) {
    return '$what: $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the cookies of $count sites',
      one: 'the cookies of 1 site',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'This device has its own for: $names.';
  }

  @override
  String get backup_keep_device => 'Keep this device\'s';

  @override
  String get backup_use_file => 'Use the backup\'s';

  @override
  String get backup_came_along => 'Restored:';

  @override
  String get backup_nothing_came => 'No sign-ins or keys were changed.';

  @override
  String get backup_by_hand =>
      'Still to do by hand: pair for sync again if you use it; download or import your chapters, episodes and books again; and set up the book reader, whose settings each device keeps for itself.';

  @override
  String get backup_keys_not_saved =>
      'Some keys or sign-ins could not be saved on this device. Enter them again in Settings.';

  @override
  String get backup_password_missing =>
      'the password is missing on this device. Set it again in Backup and sync.';

  @override
  String get create => 'Create';

  @override
  String get downloads_are_limited_to_wifi =>
      'Downloads are limited to Wi-Fi only';

  @override
  String get android_proxy_server =>
      'Android Proxy Server (M-Extension-Server)';

  @override
  String get get_sync_server => 'Get Sync Server here';

  @override
  String get undefined => 'undefined';

  @override
  String get remove_extensions_repo => 'Remove repo URL';

  @override
  String get url_cannot_be_empty => 'URL cannot be empty';

  @override
  String get repo_url => 'Repository address';

  @override
  String get invalid_url_format => 'Invalid URL format';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'Clear all sources';

  @override
  String get clear_all_sources_msg =>
      'Removes every source, installed extensions included';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

  @override
  String get sources_cleared => 'Sources cleared!';

  @override
  String get repo_added => 'Source repository added!';

  @override
  String get repo_already_exists => 'Repository already exists!';

  @override
  String get add_repo => 'Add Repository?';

  @override
  String get add_repo_sources_to_add => 'Extension lists that will be added:';

  @override
  String get add_repo_warning =>
      'Extensions from these repositories run inside the app. Only add repositories you trust.';

  @override
  String get genre_search_library => 'Search genre in library';

  @override
  String get genre_search_source => 'Browse in source';

  @override
  String get source_not_added => 'Source is not installed';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Load your own subtitles...';

  @override
  String get search_subtitles => 'Search subtitles online...';

  @override
  String get find_subtitles => 'Find subtitles';

  @override
  String get subtitle_fits => 'Fits this video';

  @override
  String get subtitle_hearing => 'for the hard of hearing';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'First line';

  @override
  String get subtitle_second_line => 'Second line';

  @override
  String get subtitle_by_itself =>
      'Find the next episode\'s subtitles automatically';

  @override
  String get subtitle_word_timeout => 'no answer';

  @override
  String get subtitle_word_limit => 'limit';

  @override
  String get subtitle_word_refused => 'refused';

  @override
  String get subtitle_word_unreachable => 'offline';

  @override
  String get subtitle_word_key => 'key refused';

  @override
  String get subtitle_switch_off => 'Switch off';

  @override
  String get subtitle_switch_on => 'Switch on';

  @override
  String get subtitle_add_key => 'Add key';

  @override
  String get subtitle_change_key => 'Change key';

  @override
  String get subtitle_keys => 'Keys for subtitle sources';

  @override
  String get subtitle_key_added => 'Added';

  @override
  String get subtitle_key_missing => 'Not added';

  @override
  String get subtitle_key_unchecked => 'Saved, but it couldn\'t be checked now';

  @override
  String get subtitle_key => 'Key';

  @override
  String get subtitle_second_delay => 'Second line delay';

  @override
  String get learning_line_back => 'Line back';

  @override
  String get learning_line_again => 'Again';

  @override
  String get learning_line_next => 'Next line';

  @override
  String get learning_hold_to_see => 'Hold to see the line';

  @override
  String get learning_all_lines => 'All lines';

  @override
  String get learning_search_lines => 'Search the lines';

  @override
  String get learning_timing => 'Timing';

  @override
  String get learning_tap_heard => 'Tap the line you hear';

  @override
  String get learning_tap_heard_info =>
      'The video plays on. The subtitles are moved so that this line comes now.';

  @override
  String learning_later(String seconds) {
    return 'Now $seconds s later than the file says';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Now $seconds s earlier than the file says';
  }

  @override
  String get learning_lines_so_far =>
      'This subtitle is inside the video file, so its lines are listed as they play';

  @override
  String get learning_lines_pictures =>
      'These subtitles are pictures, so they can\'t be listed';

  @override
  String get learning_lines_none => 'No subtitle is on';

  @override
  String get learning_no_words => 'No words found there';

  @override
  String get learning_read_failed => 'The picture couldn\'t be read';

  @override
  String extension_notes(Object notes) {
    return 'Notes: $notes';
  }

  @override
  String get unsupported_repo =>
      'This repository is not a supported extension index.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'End of chapter';

  @override
  String get chapter_completed => 'Chapter completed';

  @override
  String get continue_to_next_chapter => 'Keep going to read the next chapter';

  @override
  String get no_next_chapter => 'No next chapter';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'You have finished reading';

  @override
  String get return_to_the_list_of_chapters => 'Return to the list of chapters';

  @override
  String get read_next => 'Read next';

  @override
  String get watch_next => 'Watch next';

  @override
  String count_left(int count) {
    return '$count left';
  }

  @override
  String percent_left(int percent) {
    return '$percent% left';
  }

  @override
  String n_downloaded(int count) {
    return '$count downloaded';
  }

  @override
  String n_unread(int count) {
    return '$count unread';
  }

  @override
  String n_unwatched(int count) {
    return '$count unwatched';
  }

  @override
  String get hwdec => 'Hardware decoder';

  @override
  String get enable_hardware_accel => 'Hardware acceleration';

  @override
  String get enable_hardware_accel_info =>
      'Change this if videos stutter, glitch or crash';

  @override
  String get track_library_navigate => 'Show in library';

  @override
  String get track_library_add_confirm => 'Add this title to your library?';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String tracker_linked(String tracker) {
    return 'Linked to $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Mark $range as read';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Mark $range as watched';
  }

  @override
  String get tracker_unlink => 'Unlink';

  @override
  String get tracker_not_on_list => 'Not on your list';

  @override
  String get tracker_checking => 'Checking your list…';

  @override
  String get tracker_check_failed => 'Could not check your list';

  @override
  String tracker_add_as(String tracker) {
    return 'Add to $tracker as';
  }

  @override
  String tracker_at_episode(int number) {
    return 'You are at episode $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'You are at chapter $number';
  }

  @override
  String get tracker_is_this_it => 'Is this it?';

  @override
  String get tracker_link_it => 'Yes, link it';

  @override
  String get tracker_search_another => 'Search for another';

  @override
  String get tracker_finished => 'Finished';

  @override
  String get format_ona => 'Web series';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'TV series';

  @override
  String get format_special => 'Special';

  @override
  String get format_music => 'Music video';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Light novel';

  @override
  String get tracker_airing => 'Airing';

  @override
  String get tracker_not_out => 'Not out yet';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired of $count episodes';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Open on $tracker';
  }

  @override
  String get tracker_stop_info => 'Your list on the site stays as it is';

  @override
  String get tracker_remove_from_list => 'Remove from my list';

  @override
  String get tracker_remove_info => 'Deletes status, score and dates there';

  @override
  String tracker_removed(String tracker) {
    return 'Removed from your $tracker list';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Could not remove it from your $tracker list';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Stopped tracking on $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'Season $number is an entry of its own on $tracker';
  }

  @override
  String get tracker_link => 'Link';

  @override
  String tracker_link_season(int number) {
    return 'Link season $number';
  }

  @override
  String get tracker_link_all => 'Yes, link them all';

  @override
  String get tracker_link_all_seasons => 'Link all seasons';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'The seasons on $tracker do not add up to the episodes here';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'The seasons on $tracker didn\'t load';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entries',
      one: '1 entry',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episodes',
      one: '1 episode',
    );
    return '$tracker · $_temp0, $_temp1';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'Your episode $here is episode $number of $season',
      'other': 'Your chapter $here is chapter $number of $season',
    });
    return '$_temp0';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'Your episode $here is episode $number there',
      'other': 'Your chapter $here is chapter $number there',
    });
    return '$_temp0';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark the $count before it as completed',
      one: 'Mark the one before it as completed',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'You have watched up to $number here';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other seasons',
      one: '1 other season',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first to $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Begins at episode $number';
  }

  @override
  String get tracker_begins_title => 'Begins at episode';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count later seasons',
      one: '1 later season',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier seasons',
      one: '1 earlier season',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Series and movies';

  @override
  String get track_library_switch => 'Switch to another tracker';

  @override
  String get go_back => 'Go back';

  @override
  String get enable_discord_rpc => 'Enable Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Hide Discord RPC while in Incognito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Show current chapter in Discord (requires a restart)';

  @override
  String get rpc_show_title => 'Show current title in Discord';

  @override
  String get rpc_show_cover_image => 'Show current cover image in Discord';

  @override
  String get enable_mpv => 'Enable mpv shaders / scripts';

  @override
  String get custom_buttons_need_mpv =>
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'Supports .js scripts under mpv/scripts/';

  @override
  String get mpv_redownload => 'Restore mpv files';

  @override
  String get mpv_redownload_info =>
      'Replaces the old config files with new ones';

  @override
  String get mpv_download => 'mpv needs its settings files. Add them now?';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'Custom buttons';

  @override
  String get custom_buttons_info =>
      'Execute Lua code with custom buttons. Only add code you trust';

  @override
  String get custom_buttons_edit => 'Edit custom buttons';

  @override
  String get custom_buttons_add => 'Add custom button';

  @override
  String get custom_buttons_added => 'Custom button added!';

  @override
  String get custom_buttons_delete => 'Delete custom button';

  @override
  String get custom_buttons_text => 'Button text';

  @override
  String get custom_buttons_text_req => 'Button text required';

  @override
  String get custom_buttons_js_code => 'Lua code';

  @override
  String get custom_buttons_js_code_req => 'Lua code required';

  @override
  String get custom_buttons_js_code_long => 'Lua code (on long press)';

  @override
  String get custom_buttons_startup => 'Lua code (on startup)';

  @override
  String get custom_buttons_add_warning =>
      'This button runs the Lua code below in the video player, which can access your files and run programs. Only add it if you trust where this link came from.';

  @override
  String get enable_gpu_next => 'Enable gpu-next (Android only)';

  @override
  String get enable_gpu_next_info => 'A new video rendering backend';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'Use YUV420P pixel format';

  @override
  String get use_yuv420p_info =>
      'May fix black screens on some video codecs, can also improve performance at the cost of quality';

  @override
  String get audio_preferred_languages => 'Preferred languages';

  @override
  String get audio_languages_help =>
      'A video with several audio tracks starts with the first of these languages it has.';

  @override
  String get enable_audio_pitch_correction => 'Enable audio pitch correction';

  @override
  String get enable_audio_pitch_correction_info =>
      'Prevents the audio from becoming high-pitched at faster speeds and low-pitched at slower speeds';

  @override
  String get audio_channels => 'Audio channels';

  @override
  String get audio_channels_auto => 'Auto';

  @override
  String get audio_channels_auto_safe => 'Auto (safe)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stereo';

  @override
  String get audio_channels_reverse_stereo => 'Reverse stereo';

  @override
  String get volume_boost_cap => 'Volume boost cap';

  @override
  String get subtitle_delay => 'Delay';

  @override
  String get subtitle_timing => 'Subtitle timing';

  @override
  String get timing => 'Timing';

  @override
  String get audio_delay => 'Audio delay';

  @override
  String get audio_delay_subtitle =>
      'Plays the sound later (positive) or earlier (negative) than the picture. Kept from one episode to the next.';

  @override
  String get subtitle_speed => 'Speed';

  @override
  String get tracks => 'Tracks';

  @override
  String get playback_speed => 'Playback speed';

  @override
  String get shaders => 'Shaders';

  @override
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'Fit';

  @override
  String get calendar_info =>
      'Dates come from the source, Bangumi or AniList. Where they give none, the date is a guess from earlier releases.';

  @override
  String in_n_day(Object days) {
    return 'in $days day';
  }

  @override
  String in_n_days(Object days) {
    return 'in $days days';
  }

  @override
  String get clear_library => 'Clear library';

  @override
  String get clear_library_desc =>
      'Choose to clear all manga, anime and/or novel entries';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name by $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Official Trakt collection: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt collection: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Seasons for $title';
  }

  @override
  String get watch_order_select_source => 'Order source';

  @override
  String get watch_order_incomplete => 'Some titles may be missing';

  @override
  String watch_order_season(int number) {
    return 'Season $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episode $number';
  }

  @override
  String get local_folder_structure => 'Structure of a local folder';

  @override
  String get local_folder => 'Local folders';

  @override
  String get add_local_folder => 'Add local folder';

  @override
  String get rescan_local_folder => 'Rescan all local folders now';

  @override
  String get clear_local_library => 'Clear local library';

  @override
  String get clear_local_library_desc =>
      'Remove local folder and archive entries from the library';

  @override
  String get clear_local_library_msg =>
      'This removes local folder and archive entries from your library. Folder titles keep their reading progress and are not added back by the next scan. Imported titles are removed along with the app\'s copies of their files; files in your folders stay.';

  @override
  String get custom => 'Custom';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Failed to create CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Error reading cover image: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Error reading metadata: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Error reading chapter cover image: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Error reading archive cover image: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Error getting local library: $error';
  }

  @override
  String get export_metadata => 'Export metadata';

  @override
  String get exported => 'Exported';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Failed to export metadata: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Couldn\'t start Cloudflare Resolution Webview Server.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare check. Add a bypass URL in Settings > Sources.';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker Token expired';
  }

  @override
  String get video_list_empty => 'Video list is empty';

  @override
  String get video_ended_early => 'The video ended early';

  @override
  String get show_controls => 'Show controls';

  @override
  String get hide_controls => 'Hide controls';

  @override
  String could_not_launch_url(Object url) {
    return 'Could not launch $url';
  }

  @override
  String get text_align => 'Text align';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

  @override
  String get line_height => 'Line height';

  @override
  String get show_scroll_percentage => 'Show scroll percentage';

  @override
  String get remove_extra_paragraph_spacing => 'Remove extra paragraph spacing';

  @override
  String select_label_color(Object label) {
    return 'Select $label Color';
  }

  @override
  String get default_user_agent => 'Default user agent';

  @override
  String get forceLandscapeMode => 'Force landscape mode';

  @override
  String get remember_player_volume => 'Remember volume';

  @override
  String get picture_in_picture => 'Picture-in-picture';

  @override
  String get pip_on_leave => 'Picture-in-picture on leaving the app';

  @override
  String get pip_on_leave_info =>
      'Going to the home screen keeps the video playing in a small window';

  @override
  String get keep_audio_in_background => 'Keep playing audio in the background';

  @override
  String get keep_audio_in_background_info =>
      'When you lock the phone or leave the app without picture-in-picture, the sound goes on and the lock screen controls it. Off, the video pauses until you come back.';

  @override
  String get remember_player_volume_subtitle =>
      'Start each episode at the volume the last one ended with';

  @override
  String get remember_player_brightness => 'Remember brightness';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS Provider';

  @override
  String get tracked => 'Tracked';

  @override
  String get auth_unlock_msg => 'Authenticate to unlock Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi is locked';

  @override
  String get authenticating => 'Authenticating...';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

  @override
  String get reader_locked_hint =>
      'Screen locked. Touch and hold, then tap the padlock to unlock.';

  @override
  String get security => 'Security';

  @override
  String get auth_to_change_security_setting =>
      'Authenticate to change security settings';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

  @override
  String get app_lock => 'App lock';

  @override
  String get app_lock_delay => 'Lock after';

  @override
  String get app_lock_delay_immediately => 'Leaving the app';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min away';
  }

  @override
  String get app_lock_delay_launch_only => 'Only when the app starts';

  @override
  String get secure_screen => 'Secure screen';

  @override
  String get secure_screen_subtitle => 'Hide the app from the app switcher.';

  @override
  String get secure_screen_subtitle_android =>
      'Hide the app from the app switcher, screenshots and screen recordings.';

  @override
  String get secure_screen_never => 'Never';

  @override
  String get secure_screen_incognito => 'In incognito mode';

  @override
  String get secure_screen_always => 'Always';

  @override
  String get background_work => 'Background work';

  @override
  String get background_work_in_progress => 'Working…';

  @override
  String get background_downloading => 'Downloading';

  @override
  String get background_updating_library => 'Updating the library';

  @override
  String get background_restoring => 'Restoring backup';

  @override
  String get background_syncing => 'Syncing';

  @override
  String get background_casting => 'Casting to a TV';

  @override
  String get background_cancel_downloads => 'Cancel downloads';

  @override
  String get background_stop_update => 'Stop update';

  @override
  String get hide_notification_content => 'Hide notification content';

  @override
  String get hide_notification_content_subtitle =>
      'Notifications say what the app is doing without naming titles or chapters';

  @override
  String get require_biometric_or_device_credential =>
      'Require biometric or device credential to open the app';

  @override
  String get biometric_or_device_credential_not_available =>
      'Biometric authentication not available on this device';

  @override
  String get app_lock_description =>
      'Asks you to unlock when you open the app, and when you return to it after the delay you set.';

  @override
  String get keep_screen_on => 'Keep screen on';

  @override
  String get webtoon_side_padding => 'Webtoon side padding';

  @override
  String get show_page_gaps => 'Show page gaps';

  @override
  String get invert_colors => 'Invert colors';

  @override
  String get grayscale => 'Grayscale';

  @override
  String get brightness => 'Brightness';

  @override
  String get video_filters => 'Video filters';

  @override
  String get video_filter_contrast => 'Contrast';

  @override
  String get video_filter_saturation => 'Saturation';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Hue';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Contrast';

  @override
  String get saturation => 'Saturation';

  @override
  String get navigation_layout => 'Navigation layout';

  @override
  String get nav_layout_default => 'Default';

  @override
  String get nav_layout_l_shaped => 'L-shaped';

  @override
  String get nav_layout_kindle => 'Kindle-ish';

  @override
  String get nav_layout_edge => 'Edge';

  @override
  String get nav_layout_right_and_left => 'Right and left';

  @override
  String get nav_layout_disabled => 'Disabled';

  @override
  String get color_enhancements => 'Color enhancements';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Average per title';

  @override
  String get completion_rate => 'Completion rate';

  @override
  String get watching_time => 'Watch time';

  @override
  String get reading_time => 'Reading time';

  @override
  String duration_days(int count) {
    return '$count d';
  }

  @override
  String duration_hours(int count) {
    return '$count h';
  }

  @override
  String duration_minutes(int count) {
    return '$count min';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get read_percentage => 'Percentage read';

  @override
  String get watched_percentage => 'Percentage watched';

  @override
  String get entries => 'Titles';

  @override
  String get android_proxy_server_mihon => 'Android Proxy Server (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Download and configure the proxy server required to use Mihon extensions';

  @override
  String get mihon_proxy_server => 'Mihon proxy server';

  @override
  String get extension_server_intro_with_jre =>
      'Download the proxy server bundle before using Mihon extensions. The bundle includes the JRE and extension server JAR.';

  @override
  String get checking_files => 'Checking files';

  @override
  String get files_installed => 'Files installed';

  @override
  String get files_missing => 'Files missing';

  @override
  String get update_files => 'Update files';

  @override
  String get up_to_date => 'Up to date';

  @override
  String get detect_files_in_selected_folder =>
      'Detect files in selected folder';

  @override
  String get preparing_download => 'Preparing download...';

  @override
  String get install_location => 'Install location';

  @override
  String get jre_executable => 'JRE executable';

  @override
  String get extension_server_jar => 'Extension server JAR';

  @override
  String get installed_version => 'Installed version';

  @override
  String get latest_version => 'Latest version';

  @override
  String get set_proxy_address => 'Set proxy address';

  @override
  String get no_newer_proxy_server_release_available =>
      'No newer proxy server release is available.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Could not check for proxy server updates.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'The downloaded bundle does not contain the expected files.';

  @override
  String get extension_server_files_ready =>
      'Extension server files are ready.';

  @override
  String get select_extension_server_folder => 'Select extension server folder';

  @override
  String get selected_folder_does_not_exist =>
      'The selected folder does not exist.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'No extension server files were found in the selected folder.';

  @override
  String get extension_server_files_linked =>
      'Extension server files were linked.';

  @override
  String get extension_server_action_failed =>
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'Server IP (e.g., 10.0.0.5 or https://example.com)';

  @override
  String get not_configured => 'Not configured';

  @override
  String get stop => 'Stop';

  @override
  String get webview => 'Web view';

  @override
  String get website => 'Website';

  @override
  String get sort_and_display => 'Sort and display';

  @override
  String get groups => 'Groups';

  @override
  String go_to_number(String number) {
    return 'Go to $number';
  }

  @override
  String get go_to_chapter => 'Go to chapter';

  @override
  String get go_to_episode => 'Go to episode';

  @override
  String get number_word => 'Number';

  @override
  String get go => 'Go';

  @override
  String get not_installed => 'not installed';

  @override
  String get read_more => 'More';

  @override
  String get read_less => 'Less';

  @override
  String get tts => 'Text-to-Speech';

  @override
  String get tts_speed => 'Speed';

  @override
  String get tts_pitch => 'Pitch';

  @override
  String get tts_read_on => 'Read on into the next chapter';

  @override
  String get tts_language => 'Language';

  @override
  String get tts_stop => 'Stop';

  @override
  String get tts_play => 'Play';

  @override
  String get tts_pause => 'Pause';

  @override
  String get tts_previous => 'Previous sentence';

  @override
  String get tts_next => 'Next sentence';

  @override
  String tts_error(String message) {
    return 'Read aloud failed: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Download the dictionary for word meanings ($size)';
  }

  @override
  String get story_so_far => 'The story so far';

  @override
  String get bar_story => 'Story';

  @override
  String get story_who => 'Who is this?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Up to chapter $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'first seen in chapter $chapter';
  }

  @override
  String get story_up_to_page => 'Up to this page';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Last read $weeks weeks ago',
      one: 'Last read 1 week ago',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'All places';

  @override
  String get story_ask_more => 'Ask more';

  @override
  String get story_longer => 'Longer';

  @override
  String get story_nothing => 'There is no text to go by up to this page';

  @override
  String story_sent(String service) {
    return '$service receives parts of the book up to this page, its title and author, and your questions.';
  }

  @override
  String get story_sent_free =>
      'Google may use what free keys send to improve its products.';

  @override
  String get tts_dialogue_voice => 'Voice for dialogue';

  @override
  String get tts_dialogue_voice_info =>
      'A different voice for text in quotation marks';

  @override
  String get tts_dialogue_voice_off => 'One voice reads everything';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragraph $current of $total';
  }

  @override
  String get tts_default => 'Default';

  @override
  String get tts_azure => 'Azure voices';

  @override
  String get tts_azure_about =>
      'Natural voices, such as Ava, Andrew, 晓晓 and 云希, with a free key of your own';

  @override
  String get tts_azure_key => 'Speech key';

  @override
  String get tts_azure_region => 'Region';

  @override
  String get tts_azure_check => 'Check';

  @override
  String tts_azure_ok(int count) {
    return 'The key works: $count voices are available.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'This month: $used of 500,000 free characters';
  }

  @override
  String get tts_azure_help =>
      'Create a Speech resource in the Azure portal; its free F0 tier covers 500,000 characters a month.';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure\'s voice is unavailable, so the system\'s reads on: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech refused the key. Check the key and the region.';

  @override
  String get azure_fail_refused =>
      'Azure Speech refused the request: the key, the region or the month\'s free characters.';

  @override
  String get azure_fail_limit => 'Azure Speech quota or rate limit reached.';

  @override
  String get azure_fail_voice =>
      'Azure Speech did not accept the request; check that the voice exists in this region.';

  @override
  String get azure_fail_timeout => 'Azure Speech timed out.';

  @override
  String get azure_fail_network =>
      'Could not reach Azure Speech. Check the connection and the region.';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech failed: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech sent an unreadable list.';

  @override
  String get azure_fail_no_audio => 'Azure Speech sent no audio.';

  @override
  String get azure_fail_key_removed => 'The Azure Speech key was removed.';

  @override
  String get tts_fail_refused => 'The system did not take the text.';

  @override
  String get tts_fail_no_voice => 'No voice is installed on this device.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Could not keep the audio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'The audio could not be read.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Could not play the audio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'No images found in folder: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'No images found in archive: $path';
  }

  @override
  String get book_not_a_book => 'Not a book file';

  @override
  String get book_no_package => 'No package document';

  @override
  String book_part_unreadable(String part) {
    return 'Unreadable $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Image not loaded: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'No zooming out in long strips';

  @override
  String get webtoon_double_tap_zoom_enabled => 'Webtoon double tap zoom';

  @override
  String get navigate_to_pan => 'Pan zoomed pages before turning';

  @override
  String get navigate_to_pan_subtitle =>
      'A page turn first moves across the zoomed page';

  @override
  String get split_wide_pages => 'Split wide pages';

  @override
  String get dual_page_invert => 'Invert cut half pages';

  @override
  String get dual_page_rotate_to_fit => 'Rotate to fit';

  @override
  String get dual_page_rotate_to_fit_invert => 'Invert rotation direction';

  @override
  String get double_page_single_first_page => 'Single first page';

  @override
  String get double_page_single_first_page_subtitle =>
      'Display the first page alone in double page mode';

  @override
  String get double_page_auto => 'Automatic double page';

  @override
  String get double_page_auto_subtitle =>
      'Switch to double page mode automatically in landscape';

  @override
  String get landscape_zoom => 'Automatic landscape zoom';

  @override
  String get zoom_start_position => 'Zoom start position';

  @override
  String get zoom_start_left => 'Left';

  @override
  String get zoom_start_right => 'Right';

  @override
  String get zoom_start_center => 'Center';

  @override
  String get tapping_inversion => 'Tapping inversion';

  @override
  String get tapping_inversion_none => 'None';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertical';

  @override
  String get tapping_inversion_both => 'Both';

  @override
  String get flash_on_page_change => 'Flash on page change';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED anti-retention helper';

  @override
  String get flash_color => 'Flash color';

  @override
  String get flash_color_black => 'Black';

  @override
  String get flash_color_white => 'White';

  @override
  String get flash_color_white_black => 'White & Black';

  @override
  String get show_navigation_overlay_on_start =>
      'Show navigation overlay on startup';

  @override
  String get reader_hide_threshold => 'Scrolling that hides the controls';

  @override
  String get reader_hide_threshold_highest => 'Shortest (5 px)';

  @override
  String get reader_hide_threshold_high => 'Short (13 px)';

  @override
  String get reader_hide_threshold_low => 'Long (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Longest (47 px)';

  @override
  String get error_no_pages_available => 'Error: no pages available';

  @override
  String get app_ui_scale => 'Text size';

  @override
  String get app_ui_scale_subtitle =>
      'Makes text, buttons and icons larger or smaller';

  @override
  String get allow_concurrent_downloads => 'Allow concurrent downloads';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Download from several sources at once. Each source still gets one chapter at a time.';

  @override
  String get download_delay => 'Download delay';

  @override
  String get download_delay_subtitle =>
      'Off. Add a wait with random jitter between chapters to be gentler on sources.';

  @override
  String get save_search => 'Save search';

  @override
  String get saved_searches => 'Saved searches';

  @override
  String get enter_search_to_save_first => 'Enter a search to save first';

  @override
  String get no_saved_searches =>
      'No saved searches for this source yet.\nRun a search, then pick \"Save search\".';

  @override
  String get source => 'Source';

  @override
  String get something_went_wrong => 'Something went wrong';

  @override
  String get failed_offline => 'No internet connection';

  @override
  String get failed_offline_advice =>
      'This loads as soon as you\'re connected again.';

  @override
  String failed_not_answering(String name) {
    return '$name isn\'t answering';
  }

  @override
  String get failed_not_answering_advice =>
      'It may be down for a moment. Nothing is wrong on this device.';

  @override
  String get startup_failed => 'Tabiyomi couldn\'t start';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources with no results',
      one: '1 source with no results',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources didn\'t load',
      one: '1 source didn\'t load',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done of $total answered';
  }

  @override
  String get no_titles_match => 'No titles match';

  @override
  String get search_by_hand => 'Search by hand';

  @override
  String get change_try_another_name => 'Try another name';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources found other titles',
      one: '1 source found other titles',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name and $count more still searching';
  }

  @override
  String change_searching_one(String name) {
    return '$name still searching';
  }

  @override
  String change_newest(String date) {
    return 'newest $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list and $last';
  }

  @override
  String change_only(String ranges) {
    return 'Only $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'No episode $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'No chapter $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Has your episode $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Has your chapter $number';
  }

  @override
  String change_at_episode(String number) {
    return 'You are at episode $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'You are at chapter $number';
  }

  @override
  String get import_mode_title => 'How should this be imported?';

  @override
  String get import_mode_message =>
      'Choose whether to merge this backup into your current library, or replace your entire library with it.';

  @override
  String get import_mode_keep_existing => 'Merge';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Adds new titles and updates matching ones. Nothing in your current library is removed, and your settings and extensions stay as they are.';

  @override
  String get import_mode_replace => 'Replace';

  @override
  String get import_mode_replace_subtitle =>
      'Deletes your entire current library and replaces it with this backup';

  @override
  String get replace_summary_title => 'Ready to replace your library';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'This deletes your entire current library ($currentCount titles) and replaces it with $backupCount titles from this backup. This can only be undone by rolling back.';
  }

  @override
  String get replace_summary_confirm => 'Replace';

  @override
  String replace_result_message(Object count) {
    return 'Replaced your library with $count titles from this backup.';
  }

  @override
  String get category_conflict_title => 'Existing categories found';

  @override
  String get category_conflict_message =>
      'The backup has categories you already have. Ticked ones take in its titles; titles of the others come in without a category.';

  @override
  String get source_conflict_title => 'Sources not found';

  @override
  String get source_conflict_message =>
      'These backup sources don\'t match an installed extension. Keep the original name (imported without a working source), or migrate to an installed extension so these titles can be updated.';

  @override
  String get source_conflict_keep => 'Keep original name (no live source)';

  @override
  String get import_summary_title => 'Ready to import';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters new chapters',
      one: '1 new chapter',
    );
    return '$newSeries new titles, $updatedSeries existing titles will be updated, and $_temp0 will be added. Nothing already in your library will be removed.';
  }

  @override
  String get import_summary_confirm => 'Import';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '1 novel',
    );
    return '$manga manga, $anime anime, $_temp0 in this backup.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count local books',
      one: '1 local book',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count local books',
      one: '1 local book',
    );
    return '$_temp0; folders not set up here: $folders.';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters new chapters',
      one: '1 new chapter',
    );
    return 'Imported $newSeries new titles, updated $updatedSeries existing, added $_temp0.';
  }

  @override
  String get roll_back => 'Roll back';

  @override
  String get roll_back_confirm_message =>
      'This restores your library to the safety snapshot taken right before this change, undoing everything it just did.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'Rolled back to the pre-change snapshot.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'Restoring your library…';

  @override
  String get roll_back_last_change => 'Roll back last change';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Snapshot: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Recent changes to roll back to: $count';
  }

  @override
  String get delete_source_title => 'Delete a source and its titles';

  @override
  String get delete_source_subtitle =>
      'Pick a source and remove every title it has in your library, along with their chapters, downloads, history and tracking';

  @override
  String get delete_source_pick_title => 'Pick a source to delete';

  @override
  String get delete_source_empty => 'No sources found in your library.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Delete $sourceName?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount chapters',
      one: '1 chapter',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount history entries',
      one: '1 history entry',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount update entries',
      one: '1 update entry',
    );
    return 'This permanently deletes $mangaCount titles, $_temp0, $_temp1 and $_temp2. Tracking links are kept. This cannot be undone except by rolling back.';
  }

  @override
  String delete_source_confirm_message_episodes(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount episodes',
      one: '1 episode',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount history entries',
      one: '1 history entry',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount update entries',
      one: '1 update entry',
    );
    return 'This permanently deletes $mangaCount titles, $_temp0, $_temp1 and $_temp2. Tracking links are kept. This cannot be undone except by rolling back.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Also remove the installed extension';

  @override
  String get delete_source_keep_history => 'Keep reading history';

  @override
  String get delete_source_keep_downloads => 'Keep download records';

  @override
  String get delete_source_button => 'Delete';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Deleted $mangaCount titles from $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Merge duplicate titles';

  @override
  String get merge_manga_subtitle =>
      'Finds titles with the same name under one source, as after merging two sources, and folds them into one';

  @override
  String get merge_manga_none_found => 'No likely duplicate titles found.';

  @override
  String get merge_manga_pick_title => 'Possible duplicate titles';

  @override
  String get merge_manga_choose_primary_title =>
      'Which one should the others merge into?';

  @override
  String get merge_manga_choose_primary_message =>
      'The others are folded into the one you pick.';

  @override
  String get merge_manga_button => 'Merge';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merged $count duplicate titles into $mangaName.',
      one: 'Merged $count duplicate title into $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the titles: $reason';
  }

  @override
  String get merge_preview_title => 'Confirm merge';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters chapters found across the other entries. $duplicateChapters are duplicates and will be dropped (keeping whichever copy has reading progress); $keptChapters will be added. $duplicateTracks duplicate tracking link(s) will also be dropped.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episodes found across the other entries. $duplicateChapters are duplicates and will be dropped (keeping whichever copy has watch progress); $keptChapters will be added. $duplicateTracks duplicate tracking link(s) will also be dropped.';
  }

  @override
  String get memory_overlay => 'Show memory usage';

  @override
  String get memory_overlay_subtitle =>
      'A live readout of what the app is holding. For measuring on the device rather than guessing: watch it while scrolling the library or reading a chapter.';

  @override
  String get error_reports => 'Error reports';

  @override
  String get error_reports_subtitle =>
      'Errors the app caught, and a way to report them';

  @override
  String get error_reports_empty => 'Nothing has gone wrong';

  @override
  String get error_reports_empty_hint =>
      'Errors the app catches are kept here so you can report them.';

  @override
  String get error_reports_likely_cause => 'Likely cause';

  @override
  String get error_cause_browser_check =>
      'The source is behind Cloudflare and the check did not pass. Opening the source in the built-in browser once usually clears it.';

  @override
  String get error_cause_network =>
      'The app could not reach the network or the source was unreachable.';

  @override
  String get error_cause_timeout => 'A request took too long to answer.';

  @override
  String get error_cause_certificate =>
      'The secure connection to the source could not be established.';

  @override
  String get error_cause_nested_write =>
      'A database write ran inside another one. This is an app bug, not something you did.';

  @override
  String get error_cause_database => 'The database rejected an operation.';

  @override
  String get error_cause_file =>
      'A file could not be read or written, often a storage permission.';

  @override
  String get error_cause_image =>
      'An image could not be loaded. The source may need headers the extension is not sending, or the link may have expired.';

  @override
  String get error_cause_unsupported =>
      'Something the app asked for is not implemented on this platform.';

  @override
  String get error_cause_assumption =>
      'The app assumed something was there and it was not. This is an app bug.';

  @override
  String get error_reports_report => 'Report on GitHub';

  @override
  String get error_reports_copy => 'Copy';

  @override
  String get error_reports_copied => 'Copied to the clipboard';

  @override
  String get clear => 'Clear';

  @override
  String get error_reports_extension_failure =>
      'This came from an extension, not from Tabiyomi. Extensions are written and maintained by whoever runs the repository you installed this source from, so a fix has to go there. The source name and what you were opening are the useful details to give them.';

  @override
  String get error_reports_already_reported => 'Already reported';

  @override
  String get error_reports_expected_failure =>
      'This one is usually the source or the network rather than the app: a link that expired, a server that was down, or a connection that dropped. Worth reporting only if it keeps happening on a source that works elsewhere.';

  @override
  String get share_unavailable_copied =>
      'Sharing isn\'t available on this platform, so it was copied to the clipboard instead.';

  @override
  String get onboarding_title => 'Welcome to Tabiyomi';

  @override
  String get onboarding_language_title => 'Choose your language';

  @override
  String get onboarding_language_body =>
      'Tabiyomi is shown in this language. You can change it later under Appearance.';

  @override
  String get onboarding_libraries_body =>
      'Pick what you read and watch. The rest stays hidden, and you can change this later under Appearance.';

  @override
  String get onboarding_next => 'Next';

  @override
  String get onboarding_restore => 'Restore a backup';

  @override
  String get onboarding_pair => 'Pair with another device';

  @override
  String get onboarding_coming_from =>
      'Already using Tabiyomi, Mangayomi or Mihon?';

  @override
  String get onboarding_open_files => 'Open files';

  @override
  String get onboarding_local_folder => 'Add a folder';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders already set up',
      one: '1 folder already set up',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime and novels all work. Each title goes to the right library based on what is inside it.';

  @override
  String get onboarding_local_scanning => 'Scanning the folder';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles found',
      one: '1 title found',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Remove that folder';

  @override
  String get onboarding_local_in_downloads =>
      'That is the app\'s downloads folder. Adding it makes a second, local copy of a library the app already manages.';

  @override
  String get onboarding_local_empty =>
      'Nothing found. Pick the folder that holds your manga folders, not one manga.';

  @override
  String get onboarding_repo_failed =>
      'Couldn\'t read that repository. Check the address and your connection.';

  @override
  String get onboarding_repo_title => 'Add a source';

  @override
  String get onboarding_body =>
      'Tabiyomi has no sources of its own. Add a repository by its address, or open files you have.';

  @override
  String get onboarding_add => 'Add repository';

  @override
  String get onboarding_skip => 'Skip for now';

  @override
  String get onboarding_continue => 'Continue';

  @override
  String get onboarding_later =>
      'You can add one later in Settings, under Sources.';

  @override
  String get onboarding_replay => 'Show the welcome screen';

  @override
  String get onboarding_replay_subtitle =>
      'Opens the first-run screen again, the one a new install starts on';

  @override
  String global_search_no_sources(String itemType) {
    return 'No $itemType sources are installed.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Add a repository under Browse, then install an extension for it.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return 'You have $_temp0 for this, but only pinned ones are searched.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Pin one, or turn off \"Only include pinned sources\" in Settings > Sources.';

  @override
  String get global_search_all_nsfw =>
      'Every source you have for this is marked NSFW, and those are hidden.';

  @override
  String get global_search_all_nsfw_hint =>
      'Turn on NSFW sources in Settings > Sources to search them.';

  @override
  String get related_titles => 'Related';

  @override
  String get related_none => 'Nothing related was found for this title.';

  @override
  String get related_in_order => 'In order';

  @override
  String get related_same_story => 'The same story';

  @override
  String get related_if_you_like => 'If you like this';

  @override
  String get related_you_are_here => 'You are here';

  @override
  String get related_in_your_library => 'in your library';

  @override
  String get related_seen => 'seen';

  @override
  String get related_read => 'read';

  @override
  String related_n_seen(int count) {
    return '$count seen';
  }

  @override
  String related_n_read(int count) {
    return '$count read';
  }

  @override
  String get relation_sequel => 'Sequel';

  @override
  String get relation_prequel => 'Prequel';

  @override
  String get relation_parent => 'Parent story';

  @override
  String get relation_side_story => 'Side story';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Alternative version';

  @override
  String get auto_library_update => 'Automatic library updates';

  @override
  String get auto_library_update_never => 'Never';

  @override
  String get auto_library_update_12_hours => 'Every 12 hours';

  @override
  String get auto_library_update_daily => 'Daily';

  @override
  String get auto_library_update_2_days => 'Every 2 days';

  @override
  String get auto_library_update_weekly => 'Weekly';

  @override
  String get auto_library_update_wifi_only => 'Only on Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Automatic updates and background checks wait for Wi-Fi';

  @override
  String get library_update_restrictions => 'Skip when updating';

  @override
  String get library_update_skip_ended =>
      'Titles that have ended and are complete here';

  @override
  String get library_update_skip_unread => 'Titles with unread chapters';

  @override
  String get library_update_skip_not_started => 'Titles not started';

  @override
  String get library_update_restrictions_subtitle =>
      'Applies to every library update. Categories set to skip updates are also left out when the whole library is updated. A title that has ended is still looked at once a month.';

  @override
  String get library_update_restrictions_none => 'None';

  @override
  String get padding => 'Padding';

  @override
  String get page_mode => 'Page mode';

  @override
  String get single_page => 'Single page';

  @override
  String get double_page => 'Double page';

  @override
  String get speed => 'Speed';

  @override
  String get speed_slider => 'Speed slider';

  @override
  String get speed_step => 'Step';

  @override
  String get speed_slowest => 'Slowest';

  @override
  String get speed_fastest => 'Fastest';

  @override
  String get player_sleep => 'Sleep';

  @override
  String sound_chapter_of(int current, int total) {
    return 'chapter $current of $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$left left of $total';
  }

  @override
  String get sound_text_add => 'Add its text';

  @override
  String get sound_text_none => 'No text yet';

  @override
  String get sound_text_none_hint =>
      'A subtitle file beside the sound, with the same name, is picked up automatically.';

  @override
  String get sound_text_back => 'Back to the voice';

  @override
  String get sound_text_bad => 'No text found in that file';

  @override
  String get sound_text_show => 'Show the text';

  @override
  String get sound_text_cover => 'Show the cover';

  @override
  String get sound_text_replace => 'Replace its text';

  @override
  String get sound_text_remove => 'Remove its text';

  @override
  String get sound_from_files => 'From Files';

  @override
  String get sound_listen_elsewhere =>
      'An iPhone or a Mac with version 26 or later can listen to an EPUB or TXT of the book.';

  @override
  String get sound_listen_download =>
      'Download the audio first to listen to it';

  @override
  String get sound_listening_this => 'Listening to this chapter';

  @override
  String sound_listening(int percent) {
    return 'Listening · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Getting the language ready · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% listened';
  }

  @override
  String get sound_listen_go_on => 'Go on listening';

  @override
  String get sound_listen_stop => 'Stop listening';

  @override
  String get sound_listen_no_match =>
      'The book\'s words weren\'t found in this sound';

  @override
  String get sound_listen_system => 'This device can\'t listen';

  @override
  String get sound_listen_language =>
      'This device can\'t listen in the book\'s language';

  @override
  String get sound_listen_model_failed => 'The language couldn\'t be fetched';

  @override
  String get sound_listen_sound => 'This file\'s sound couldn\'t be read';

  @override
  String get sound_listen_book_bad => 'That book couldn\'t be read';

  @override
  String get sound_listen_no_books =>
      'No EPUB or TXT book in the library or the local folder';

  @override
  String get background_listening => 'Listening to a book';

  @override
  String get sound_position => 'Position';

  @override
  String sound_left_in_book(String time) {
    return '$time left in the book';
  }

  @override
  String sound_left_in_file(String time) {
    return '$time left in this file';
  }

  @override
  String get more_settings => 'More settings';

  @override
  String get player_skip => 'Skip';

  @override
  String get player_full => 'Full';

  @override
  String get theme_dark => 'Dark';

  @override
  String get theme_light => 'Light';

  @override
  String get theme_black => 'Black';

  @override
  String get theme_sepia => 'Sepia';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get chapter_swipe_actions => 'Chapter swipe actions';

  @override
  String get chapter_swipe_start => 'Swipe right';

  @override
  String get chapter_swipe_end => 'Swipe left';

  @override
  String get chapter_swipe_toggle_bookmark => 'Toggle bookmark';

  @override
  String get chapter_swipe_toggle_read => 'Toggle read';

  @override
  String get chapter_swipe_download => 'Download';

  @override
  String get chapter_swipe_disabled => 'Disabled';

  @override
  String get update_errors => 'Update errors';

  @override
  String get no_update_errors => 'No update errors';

  @override
  String get clear_all => 'Clear all';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get previous_episode => 'Previous episode';

  @override
  String get clear_logs => 'Clear logs';

  @override
  String get bold => 'Bold';

  @override
  String get italic => 'Italic';

  @override
  String get color_yellow => 'Yellow';

  @override
  String get color_cyan => 'Cyan';

  @override
  String get color_green => 'Green';

  @override
  String get color_orange => 'Orange';

  @override
  String get continue_watching => 'Continue watching';

  @override
  String get search_your_anime => 'Search your anime';

  @override
  String get category => 'Category';

  @override
  String get hidden_categories => 'Hidden categories';

  @override
  String get new_category => 'New category';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Rows';

  @override
  String get genre_rows => 'Genre rows';

  @override
  String get share_backup_file => 'Share Tabiyomi backup file';

  @override
  String get close => 'Close';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare bypass proxy';

  @override
  String get custom_doh_url => 'Custom DoH URL';

  @override
  String get custom_doh_url_helper =>
      'An https address of a DNS-over-HTTPS server, such as https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Anime-only TV layout';

  @override
  String get anime_only_beta => 'Anime only (beta)';

  @override
  String get tv_home_beta => 'TV home (beta)';

  @override
  String get tv_player_beta => 'TV player (beta)';

  @override
  String get mark_as_read => 'Mark as read';

  @override
  String get mark_as_unread => 'Mark as unread';

  @override
  String get mark_as_seen => 'Mark as watched';

  @override
  String get mark_as_unseen => 'Mark as unwatched';

  @override
  String get mark_previous_as_seen => 'Mark previous as watched';

  @override
  String get mark_all_as_seen => 'Mark all as watched';

  @override
  String get marked_as_unread => 'Marked as unread';

  @override
  String get marked_as_seen => 'Marked as watched';

  @override
  String get marked_as_unseen => 'Marked as unwatched';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles marked as watched',
      one: '1 title marked as watched',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles marked as unwatched',
      one: '1 title marked as unwatched',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Bookmark';

  @override
  String get remove_bookmark => 'Remove bookmark';

  @override
  String get previous_chapter => 'Previous chapter';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get go_forward => 'Go forward';

  @override
  String get invert_selection => 'Invert selection';

  @override
  String get select_between => 'Select between';

  @override
  String get show_password => 'Show password';

  @override
  String get hide_password => 'Hide password';

  @override
  String get always_on_top => 'Always on top';

  @override
  String get mute => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get exit_fullscreen => 'Exit fullscreen';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get switch_tracker => 'Switch tracker';

  @override
  String get rename => 'Rename';

  @override
  String get show_category => 'Show category';

  @override
  String get hide_category => 'Hide category';

  @override
  String get skip_updates => 'Skip when updating the library';

  @override
  String get show_repository => 'Show repository';

  @override
  String get hide_repository => 'Hide repository';

  @override
  String get repository_not_answering => 'not answering';

  @override
  String get repositories_note =>
      'One address is enough: whatever it has for manga, anime and novels appears in Browse';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates',
      one: '1 update',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Show';

  @override
  String get set_as_default => 'Set as default';

  @override
  String get change_display_mode => 'Change display mode';

  @override
  String get activity => 'Activity';

  @override
  String get continue_reading => 'Continue';

  @override
  String get show_continue_shelf => 'Show the Continue row';

  @override
  String get show_active_filters => 'Show active filters';

  @override
  String get excluded => 'Excluded';

  @override
  String get remove_filter => 'Remove filter';

  @override
  String get current_chapter => 'Current chapter';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'Series';

  @override
  String get chapters_read => 'Chapters read';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'Search settings';

  @override
  String get settings_changed_lately => 'Changed lately';

  @override
  String reading_mode_for(String name) {
    return 'Reading mode for $name';
  }

  @override
  String get use_default => 'Use the default';

  @override
  String default_manga_is(String name) {
    return 'Default for manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Default for long strips: $name';
  }

  @override
  String get set_default_manga => 'Set as default for manga';

  @override
  String get set_default_strip => 'Set as default for long strips';

  @override
  String get is_default_manga => 'This is the default for manga';

  @override
  String get is_default_strip => 'This is the default for long strips';

  @override
  String get reading_mode_manga => 'Reading mode for manga';

  @override
  String get reading_mode_strips => 'Reading mode for long strips';

  @override
  String get reading_mode_strips_info =>
      'For webtoons, manhwa and others with very tall pages';

  @override
  String get page_options => 'Page options';

  @override
  String get page_layout => 'Page layout and zoom';

  @override
  String get all_reader_settings => 'All reader settings';

  @override
  String get undo => 'Undo';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removed from history',
      one: 'Removed from history',
    );
    return '$_temp0';
  }

  @override
  String get view => 'View';

  @override
  String get page_color_white => 'White';

  @override
  String get page_color_black => 'Black';

  @override
  String get page_color_night => 'Night';

  @override
  String get page_color_sepia => 'Sepia';

  @override
  String get page_color_coffee => 'Coffee';

  @override
  String get page_color_silver => 'Silver';

  @override
  String get page_color_graphite => 'Graphite';

  @override
  String get page_color_mist => 'Mist';

  @override
  String get page_color_paper => 'Paper';

  @override
  String get page_color_sky => 'Sky';

  @override
  String get page_color_mint => 'Mint';

  @override
  String get page_color_honey => 'Honey';

  @override
  String next_episode_in(int seconds) {
    return 'Next episode in $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Stay on this episode';

  @override
  String get got_it => 'Got it';

  @override
  String get gesture_brightness =>
      'Slide up or down on the left for brightness';

  @override
  String get gesture_volume => 'Slide up or down on the right for volume';

  @override
  String get gesture_double_tap_skip =>
      'Double-tap a side to skip back or ahead';

  @override
  String get gesture_drag_seek => 'Drag sideways to move through the video';

  @override
  String get gesture_long_press_speed => 'Press and hold to speed up';

  @override
  String get tap_to_continue => 'Tap anywhere to continue';

  @override
  String get empty_library_hint =>
      'Find a title in Browse and add it to your library.';

  @override
  String get resume_all_downloads => 'Resume all downloads';

  @override
  String get download_failed => 'Failed';

  @override
  String get download_subtitles_missing => 'Subtitles not fetched';

  @override
  String get download_danmaku_missing => 'Danmaku not fetched';

  @override
  String get download_extras_missing => 'Subtitles and danmaku not fetched';

  @override
  String get download_all => 'Download all';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters queued',
      one: '1 chapter queued',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes queued',
      one: '1 episode queued',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titles',
      one: '1 title',
    );
    return '$chapters of $_temp0 queued';
  }

  @override
  String n_selected(int count) {
    return '$count selected';
  }

  @override
  String get settings_appearance_summary => 'Theme, palette, navigation, type';

  @override
  String get settings_novel_reader_summary =>
      'Font, controls, read aloud, look up';

  @override
  String get learning => 'Learning';

  @override
  String get settings_learning_summary => 'Words in videos, manga and books';

  @override
  String get learning_videos => 'Videos';

  @override
  String get learning_tap_word => 'Tap a word';

  @override
  String get learning_tap_word_info =>
      'In subtitles; the video pauses meanwhile';

  @override
  String get learning_line_buttons => 'Line buttons';

  @override
  String get learning_line_buttons_info =>
      'Line back, again and next line, in the bar';

  @override
  String get learning_hidden_line => 'Hidden line';

  @override
  String get learning_hidden_line_info => 'Covered until you hold it';

  @override
  String get learning_second_subtitle => 'Second subtitle';

  @override
  String get learning_plain_subtitles => 'Leave out names and [sounds]';

  @override
  String get learning_hold_bubble => 'Hold a bubble';

  @override
  String get learning_hold_bubble_info => 'Reads its words and opens the card';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens reads its words, so the page is sent there';

  @override
  String get learning_picture_reader => 'Words are read by';

  @override
  String get learning_picture_reader_info =>
      'With Google Lens, the picture is sent to Google';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'This $_temp0';
  }

  @override
  String get learning_books => 'Books';

  @override
  String get learning_hard_words => 'Meaning above hard words';

  @override
  String get learning_hard_words_info =>
      'For English words rarer than the ones you know';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Beyond the $countString most common words';
  }

  @override
  String get learning_story => 'Who is this? and The story so far';

  @override
  String get learning_story_info => 'Asks your AI, only up to your page';

  @override
  String get learning_words => 'Words';

  @override
  String get settings_player_summary => 'Playback, subtitles, audio, danmaku';

  @override
  String get settings_downloads_summary => 'Location, local folders, storage';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu and more';

  @override
  String get settings_browse_summary => 'Extensions, repositories, network';

  @override
  String get settings_security_summary => 'App lock, secure screen';

  @override
  String get settings_about_summary => 'Version, updates, error reports';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min left';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Not loaded yet: $names. Open a title to load it.';
  }

  @override
  String get group_playback => 'Playback';

  @override
  String get group_subtitles => 'Subtitles';

  @override
  String get group_screen => 'Screen';

  @override
  String get aniskip => 'Times marked by viewers';

  @override
  String seconds_short(num n) {
    return '$n s';
  }

  @override
  String get group_network => 'Network';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Enter a URL starting with $scheme';
  }

  @override
  String get group_cleanup => 'Clean up';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Remove $n titles and their history? This can\'t be undone.',
      one: 'Remove 1 title and its history? This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Library maintenance';

  @override
  String get group_diagnostics => 'Diagnostics';

  @override
  String get update_no_notes => 'No release notes.';

  @override
  String update_download_failed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get update_network_error => 'Network error while downloading.';

  @override
  String get update_write_failed => 'Couldn\'t write the APK file.';

  @override
  String get update_installed_version => 'Installed';

  @override
  String get update_new_version => 'New version';

  @override
  String update_published(String date) {
    return 'Published on $date';
  }

  @override
  String get update_pre_release => 'Pre-release';

  @override
  String get update_notes_features => 'New';

  @override
  String get update_notes_fixes => 'Fixes';

  @override
  String get update_notes_other => 'Improvements';

  @override
  String get update_hint_install =>
      'The app downloads the update, then Android asks you to confirm the installation. Your library stays as it is.';

  @override
  String get update_hint_browser =>
      'The release page opens in your browser: download the file for your system from there, then install it.';

  @override
  String get update_hint_ios =>
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

  @override
  String get update_downloading => 'Downloading…';

  @override
  String get update_installing => 'Opening the installer…';

  @override
  String get update_install_failed => 'Couldn\'t open the installer.';

  @override
  String get update_browser_failed => 'Couldn\'t open the browser.';

  @override
  String get deselect_all => 'Deselect all';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles couldn\'t be updated',
      one: '1 title couldn\'t be updated',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Ascending';

  @override
  String get sort_descending => 'Descending';

  @override
  String get not_downloaded => 'Not downloaded';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles tracked',
      one: '1 title tracked',
      zero: 'Nothing tracked yet',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'No tracker connected';

  @override
  String get no_tracker_connected_message =>
      'See your AniList, MyAnimeList or Kitsu lists here.';

  @override
  String get edit_metadata => 'Edit metadata';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
      zero: 'No sources',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'On: the player made for the TV remote. Off: the original player.';

  @override
  String get anime_only_beta_subtitle =>
      'Hide manga and novels across the app. Turn off to show everything.';

  @override
  String download_queue_start_failed(String error) {
    return 'Could not start the download queue: $error';
  }

  @override
  String get group_interface => 'Interface';

  @override
  String get group_navigation => 'Navigation';

  @override
  String get tv_home_beta_subtitle =>
      'An anime home in rows (continue, new episodes, categories) instead of the flat grid';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Optional FlareSolverr or Byparr address';

  @override
  String get cloudflare_bypass_proxy_message =>
      'A FlareSolverr or Byparr endpoint. Leave empty to turn it off.';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Previous';

  @override
  String get tap_zone_next => 'Next';

  @override
  String get back_to_series => 'Back to the series';

  @override
  String get keyboard_shortcuts => 'Keyboard shortcuts';

  @override
  String get shortcut_previous_page => 'Previous page';

  @override
  String get shortcut_next_page => 'Next page';

  @override
  String get shortcut_toggle_bars => 'Show or hide the bars';

  @override
  String get shortcut_zoom_in => 'Zoom in';

  @override
  String get shortcut_zoom_out => 'Zoom out';

  @override
  String get shortcut_zoom_reset => 'Fit the page';

  @override
  String get shortcut_wheel_zoom => 'Zoom with the mouse';

  @override
  String get mouse_wheel => 'Wheel';

  @override
  String get shortcut_leave => 'Leave the reader';

  @override
  String get shortcut_show => 'Show these shortcuts';

  @override
  String get color_red => 'Red';

  @override
  String get color_blue => 'Blue';

  @override
  String get color_opacity => 'Opacity';

  @override
  String get volume_keys_paging => 'Turn pages with the volume buttons';

  @override
  String get volume_keys_paging_ios =>
      'The volume is held at half while reading, so both buttons work, and comes back as it was when you leave.';

  @override
  String get volume_keys_inverted => 'Invert the volume buttons';

  @override
  String get reader_orientation => 'Screen orientation';

  @override
  String get orientation_free => 'Follow the device';

  @override
  String get orientation_portrait => 'Portrait';

  @override
  String get orientation_landscape => 'Landscape';

  @override
  String get screen_brightness => 'Screen brightness';

  @override
  String get screen_brightness_system => 'Follows the system';

  @override
  String get shortcut_play_pause => 'Play or pause';

  @override
  String shortcut_seek_back(int n) {
    return 'Back $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Forward $n s';
  }

  @override
  String get shortcut_volume_up => 'Volume up';

  @override
  String get shortcut_volume_down => 'Volume down';

  @override
  String get shortcut_mute => 'Mute or unmute';

  @override
  String shortcut_skip_intro(int n) {
    return 'Skip the intro ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Previous frame';

  @override
  String get shortcut_next_frame => 'Next frame';

  @override
  String get shortcut_shaders => 'Anime4K shaders';

  @override
  String get shortcut_shaders_off => 'Shaders off';

  @override
  String get autoplay_next => 'Autoplay next episode';

  @override
  String get autoplay_next_file => 'Play the next file automatically';

  @override
  String get autoplay_next_file_info => 'In audiobooks';

  @override
  String get next_file => 'Next file';

  @override
  String get previous_file => 'Previous file';

  @override
  String next_file_in(int seconds) {
    return 'Next file in $seconds s';
  }

  @override
  String get stay_on_this_file => 'Stay on this file';

  @override
  String get sleep_file_end => 'End of file';

  @override
  String get file_ended_early => 'The file ended early';

  @override
  String get audio_track => 'Audio track';

  @override
  String track_number(int number) {
    return 'Track $number';
  }

  @override
  String skip_time(String time) {
    return 'Skip $time';
  }

  @override
  String get back_and_forward => 'Back and forward';

  @override
  String cast_unplayable_file(String device) {
    return '$device couldn\'t play this file';
  }

  @override
  String cast_play_on(String device) {
    return 'Play on $device';
  }

  @override
  String get subtitle_preview_sample => 'The journey goes on.';

  @override
  String get text_style => 'Style';

  @override
  String get code_editor => 'Code editor';

  @override
  String get code_view_code => 'Code';

  @override
  String get code_view_test => 'Test';

  @override
  String get code_view_console => 'Console';

  @override
  String get code_function => 'Function';

  @override
  String get code_page => 'Page';

  @override
  String get code_query => 'Query';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Run';

  @override
  String get code_executing => 'Running…';

  @override
  String get code_no_result => 'No result yet';

  @override
  String get code_no_result_message => 'Run a function to see what it returns.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'No logs yet';

  @override
  String get tv_empty_anime_library => 'Your anime library is empty';

  @override
  String get tv_empty_anime_library_hint =>
      'Add anime from Browse to fill your home';

  @override
  String get browse_anime => 'Browse anime';

  @override
  String get no_episodes_yet => 'No episodes yet';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Obsolete';

  @override
  String get group_reading => 'Reading';

  @override
  String get group_reading_watching => 'Reading and watching';

  @override
  String get novel_reader => 'Novel reader';

  @override
  String get all_languages => 'All languages';

  @override
  String get read_count => 'Read';

  @override
  String get watched_count => 'Watched';

  @override
  String get heard_count => 'Heard';

  @override
  String get unheard => 'Unheard';

  @override
  String get source_code_error_title => 'This source\'s code did not run';

  @override
  String source_code_error_failed(String what) {
    return '$what failed: the screen fell back so readers can go on';
  }

  @override
  String get copy_error => 'Copy';

  @override
  String get error_copied => 'Error copied';

  @override
  String get no_categories_yet => 'No categories yet';

  @override
  String get no_categories_yet_message =>
      'Group your library into categories you name and order yourself.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Rebind the reader and player keys';

  @override
  String get shortcut_reset_all => 'Reset all shortcuts';

  @override
  String get shortcut_press_key => 'Press a key to replace the current ones…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Already used by: $action';
  }

  @override
  String get external_browser => 'Open external links with';

  @override
  String get system_default => 'System default';

  @override
  String get no_browsers_detected => 'No browsers detected';

  @override
  String get on_this_device => 'On this device';

  @override
  String get local_tracking => 'Track on this device';

  @override
  String get local_tracking_desc =>
      'Keep status, progress, score and dates for each title here, without an account. Nothing is sent anywhere. Turning it off keeps what it holds.';

  @override
  String get track_add_one => 'One more';

  @override
  String get track_change_match => 'Link another entry';

  @override
  String get track_remove => 'Stop tracking here';

  @override
  String get track_remove_local_msg =>
      'Its status, progress, score and dates are deleted from this device';

  @override
  String update_from_repo(String repo) {
    return 'From $repo';
  }

  @override
  String get update_from_other_repo => 'Update from another repository?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name was installed from $origin. Version $version comes from $other: once it is installed, $name takes its updates from $other. Only go ahead if you trust that repository.';
  }

  @override
  String get update_all_foreign => 'Some updates come from another repository';

  @override
  String get update_all_foreign_msg =>
      'Once updated, these extensions take their updates from the new repository. Only include them if you trust it.';

  @override
  String get update_all_skip_foreign => 'Only from their own repository';

  @override
  String get device_sync => 'Sync between your devices';

  @override
  String get device_sync_host_section => 'This device as host';

  @override
  String get device_sync_host => 'Host sync on this device';

  @override
  String get device_sync_host_info =>
      'Your other devices sync with this one over your local network or Tailscale, encrypted, and only once paired. Keep the app open on this device so they can sync.';

  @override
  String device_sync_host_running(String port) {
    return 'Listening on port $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'Port $taken is in use, so the host listens on $port for now. Paired devices find it again once it is back on $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Couldn\'t start the host: $error';
  }

  @override
  String get device_sync_add_device => 'Add a device';

  @override
  String get device_sync_paired_devices => 'Paired devices';

  @override
  String get device_sync_no_paired => 'No device paired yet';

  @override
  String device_sync_paired_on(String date) {
    return 'Paired on $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Remove $name?';
  }

  @override
  String get device_sync_forget_message =>
      'This device stops accepting it at once. It can pair again later with a new QR code.';

  @override
  String get device_sync_join_section => 'Join a host';

  @override
  String get device_sync_join_info =>
      'Pair with the device that hosts sync, or with a sync server of your own. A device shows its QR code under Add a device.';

  @override
  String get device_sync_scan => 'Scan the host\'s QR code';

  @override
  String get device_sync_paste => 'Paste a pairing link';

  @override
  String get device_sync_link => 'Pairing link';

  @override
  String get device_sync_link_invalid => 'This isn\'t a pairing link';

  @override
  String get device_sync_pair => 'Pair';

  @override
  String get device_sync_link_title => 'Pair with this device?';

  @override
  String device_sync_link_message(String host) {
    return 'Your library, history and settings will be shared with $host. Pair only with a device of yours.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'Sync hasn\'t worked since $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, page $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, page $page of $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, read';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, watched';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, next: $next';
  }

  @override
  String n_new(int count) {
    return '$count new';
  }

  @override
  String next_named(String name) {
    return 'next: $name';
  }

  @override
  String get upcoming => 'Upcoming';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get upcoming_episode => 'New episode';

  @override
  String get upcoming_chapter => 'New chapter';

  @override
  String release_out_not_at(String source) {
    return 'Out, not at $source yet';
  }

  @override
  String get release_looking => 'Looking…';

  @override
  String get release_not_there => 'Not available yet';

  @override
  String get release_there => 'Available';

  @override
  String get release_other_sources => 'Other sources';

  @override
  String get release_no_other_source => 'No other source has it';

  @override
  String get nothing_upcoming => 'Nothing expected yet';

  @override
  String get nothing_that_day => 'Nothing on this day';

  @override
  String get show_all_days => 'Show all days';

  @override
  String get no_fixed_day => 'No fixed day';

  @override
  String get no_dates_known => 'No dates known yet';

  @override
  String get around_this_day => 'around this day';

  @override
  String last_on(String date) {
    return 'last on $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first and $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'New about every $n days',
      one: 'New about every day',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'About every $n weeks',
      one: 'About every week',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'About every $n months',
      one: 'About every month',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'When new episodes come';

  @override
  String get when_new_chapters => 'When new chapters come';

  @override
  String get release_worked_out => 'Worked out by the app';

  @override
  String release_weekly(String day) {
    return '${day}s';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days at $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, from $source.';
  }

  @override
  String release_from_only(String source) {
    return 'From $source.';
  }

  @override
  String release_calendar(String name) {
    return '$name\'s calendar';
  }

  @override
  String release_next(String list) {
    return 'Next: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number on $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '$count episode',
    );
    return '$when, guessed from its last $_temp0. $kept of them came on the day';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '$count chapter',
    );
    return '$when, guessed from its last $_temp0. $kept of them came on the day';
  }

  @override
  String get release_chosen => 'On days I choose';

  @override
  String get release_none => 'Nothing more to come';

  @override
  String get release_none_info => 'Removed from Upcoming and no longer checked';

  @override
  String get release_time => 'Time';

  @override
  String get release_any_time => 'Any time';

  @override
  String get release_how_often => 'How often';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Every $n weeks on $day';
  }

  @override
  String release_every_month(int n) {
    return 'Every month on day $n';
  }

  @override
  String release_about(String time) {
    return 'about $time';
  }

  @override
  String get release_seems_over => 'Nothing more expected';

  @override
  String get device_sync_pairing => 'Pairing… accept this device on the host';

  @override
  String get device_sync_paired => 'Paired with the host';

  @override
  String get device_sync_wrong_code =>
      'Wrong code. Show a new QR code on the host and try again.';

  @override
  String get device_sync_refused =>
      'The host turned this device down, or the code expired.';

  @override
  String get device_sync_closed =>
      'The host isn\'t taking new devices now. Show a new QR code on the host and try again.';

  @override
  String get device_sync_closed_by_codes =>
      'Pairing was closed after five wrong codes.';

  @override
  String get device_sync_code_expired => 'This code has expired.';

  @override
  String get device_sync_new_code => 'New code';

  @override
  String get device_sync_unreachable =>
      'Couldn\'t reach the host. Both devices need to be on the same network.';

  @override
  String get device_sync_invite_info =>
      'On the other device, open Settings → Backup and sync → Sync → Pair with a device or server and scan this code, or paste the link. It works once, for 5 minutes.';

  @override
  String get device_sync_copy_link => 'Copy link';

  @override
  String get device_sync_link_copied => 'Link copied';

  @override
  String get device_sync_no_network =>
      'This device isn\'t on a local network, so no other device can reach it.';

  @override
  String get device_sync_allow_title => 'Allow this device?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\" wants to sync with this device. Allow it only if it\'s yours.';
  }

  @override
  String get device_sync_allow => 'Allow';

  @override
  String get device_sync_deny => 'Deny';

  @override
  String get device_sync_switch_title => 'Change what this device syncs with?';

  @override
  String device_sync_switch_message(String server) {
    return 'This device stops syncing with $server. Nothing is deleted, here or there.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Synced with the host at $server';
  }

  @override
  String get device_sync_with_this_device => 'Synced with this device\'s host';

  @override
  String get device_sync_leave => 'Stop syncing with the host';

  @override
  String get stop_syncing => 'Stop syncing';

  @override
  String get device_sync_stop_host_title => 'Stop hosting?';

  @override
  String get stop_hosting => 'Stop hosting';

  @override
  String get device_sync_stop_host_message =>
      'Your other devices can\'t sync until it\'s back on. What the host stored stays on this device.';

  @override
  String get device_sync_scan_hint =>
      'Point the camera at the QR code on the host';

  @override
  String get device_sync_no_camera => 'The camera can\'t be used here';

  @override
  String get device_sync_camera_off => 'Camera access is off';

  @override
  String sync_refused(String what) {
    return 'The sync was refused because of $what. Update Tabiyomi and the sync server, then try again.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'These items are too long to sync and were left out: $items';
  }

  @override
  String get missing_chapters_title => 'Missing chapters';

  @override
  String get missing_episodes_title => 'Missing episodes';

  @override
  String get missing_chapters_info =>
      'No chapter of this series carries these numbers. The source may not have them, or may have numbered them differently.';

  @override
  String get missing_episodes_info =>
      'No episode of this series carries these numbers. The source may not have them, or may have numbered them differently.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chapters $numbers are missing',
      one: 'Chapter $numbers is missing',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'The next chapter is $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Warn about missing chapters';

  @override
  String get warn_missing_chapters_subtitle =>
      'Before going to the next chapter, say which chapter numbers it skips.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed => 'Comments failed to load. Tap to try again.';

  @override
  String get show_danmaku => 'Show danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Bullet comments, from the source or other sites';

  @override
  String get danmaku_outline => 'Outline';

  @override
  String get danmaku_outline_none => 'None';

  @override
  String get danmaku_size => 'Size';

  @override
  String get danmaku_area => 'Area';

  @override
  String get danmaku_density => 'Density';

  @override
  String get danmaku_hide_spam => 'Hide spam';

  @override
  String get danmaku_hide_types => 'Hide comment types';

  @override
  String get danmaku_scrolling => 'Scrolling';

  @override
  String get danmaku_top => 'Top';

  @override
  String get danmaku_bottom => 'Bottom';

  @override
  String get danmaku_repeats => 'Repeats';

  @override
  String get include_danmaku => 'Include danmaku';

  @override
  String get downloading_file => 'Downloading the file…';

  @override
  String get file_not_downloaded =>
      'The file could not be downloaded. Check the connection and try again.';

  @override
  String book_file_missing(String folder) {
    return 'The file is not in “$folder”: it was moved, renamed or deleted.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Its files are not in “$folder”: they were moved, renamed or deleted. Your progress is kept.';
  }

  @override
  String get local_missing_badge => 'Missing';

  @override
  String get add_new_books_to => 'Add new books to';

  @override
  String get keep_books_downloaded_tip =>
      'Books in iCloud Drive may be removed from this device to save space and download again when opened. To keep them here, in Files touch and hold the folder and choose Keep Downloaded.';

  @override
  String book_not_added(String folder) {
    return '“$folder” can\'t be reached, so nothing was added. Pick the folder again under Settings, Downloads and storage.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Not on this device: the folder “$folder” isn\'t set up here. Add the folder this is in, and it opens.';
  }

  @override
  String get book_still_downloading =>
      'iCloud is still downloading the file. Try again in a moment.';

  @override
  String get local_icloud_download_failed =>
      'iCloud couldn\'t download this book. Check the connection and try again.';

  @override
  String book_downloading(String name, String size) {
    return 'Downloading $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Downloading $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format books aren\'t supported: $message';
  }

  @override
  String get set_up_folders => 'Set up folders';

  @override
  String get repick_folder => 'Re-pick folder';

  @override
  String book_already_there(String names) {
    return 'Already in your books folder: $names';
  }

  @override
  String get import_volumes_title => 'Volumes of one title?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'These $count files look like volumes of “$name”. Add them as one title, or keep them as separate books.';
  }

  @override
  String get import_volumes_one => 'One title';

  @override
  String get import_volumes_separate => 'Separate books';

  @override
  String delete_local_files_msg(String files) {
    return '$files is deleted from its folder. It is gone on every device that shares the folder, and this can\'t be undone.';
  }

  @override
  String get added_to_library => 'Added to the library';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count books',
      one: 'Added 1 book',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Adding $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name could not be opened: $reason';
  }

  @override
  String get pick_folder_hint =>
      'In the picker, go into the folder you want, then tap Open';

  @override
  String get folders_unavailable => 'Folders can\'t be picked on this install';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Your signing service signed Tabiyomi as $signed, while the app\'s own ID is $bundle. iOS only lets an app open folders and files in place when the two match, so here folders can\'t be picked and opening a book from Files with Tabiyomi fails. Put your books in Tabiyomi\'s own folder instead (Files › On My iPhone › Tabiyomi › local), which it reads by itself, or add them with Import.';
  }

  @override
  String get show_in_files => 'Show in Files';

  @override
  String get remove_from_library => 'Remove from library';

  @override
  String get delete_file_everywhere => 'Delete file everywhere';

  @override
  String local_files_not_deleted(String titles) {
    return 'Some files could not be deleted, so these stay in the library: $titles';
  }

  @override
  String get keep_on_this_device => 'Keep on this device';

  @override
  String get also_delete_downloads => 'Also delete their downloaded files';

  @override
  String get backup_restored => 'Backup restored';

  @override
  String get app_lock_turned_off_no_passcode =>
      'App lock is off: this device no longer has a passcode or biometrics to unlock it with.';

  @override
  String get photos_access_denied =>
      'Tabiyomi may not add to Photos. Allow it in Settings > Privacy & Security > Photos.';

  @override
  String get picture_not_saved => 'The picture could not be saved';

  @override
  String get picture_not_available => 'The picture has not loaded yet';

  @override
  String get downloads_stay_where_they_are =>
      'Downloads made so far stay in the folder they are in. The app still finds and deletes them there while the folder exists. New downloads go to the new folder.';

  @override
  String get mark_previous_as_read => 'Mark previous as read';

  @override
  String get already_downloaded_or_queued =>
      'Already downloaded or in the queue';

  @override
  String get no_unread_to_download => 'Nothing unread to download';

  @override
  String get no_unwatched_to_download => 'Nothing unwatched to download';

  @override
  String get no_chapters => 'No chapters';

  @override
  String get no_episodes => 'No episodes';

  @override
  String get no_chapters_match_filters => 'Nothing matches the filters';

  @override
  String get clear_filters => 'Clear filters';

  @override
  String get pull_to_refresh_chapters => 'Pull down to ask the source again.';

  @override
  String get device_sync_invite_failed =>
      'Could not open pairing. Make sure this device is the host, then try again.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Could not update $tracker. It is sent again when the app opens or the network returns.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progress not sent yet: sent again when the app opens or the network returns';

  @override
  String tracker_login_failed(String tracker) {
    return 'Could not sign in to $tracker. Try again.';
  }

  @override
  String get shelf_search_results => 'Search results';

  @override
  String get shelf_continue_watching_series => 'Continue watching series';

  @override
  String get shelf_continue_watching_movies => 'Continue watching movies';

  @override
  String get shelf_watchlist_series => 'Watchlist series';

  @override
  String get shelf_watchlist_movies => 'Watchlist movies';

  @override
  String get shelf_trending_series => 'Trending series';

  @override
  String get shelf_trending_movies => 'Trending movies';

  @override
  String get shelf_popular_series => 'Popular series';

  @override
  String get shelf_popular_movies => 'Popular movies';

  @override
  String get shelf_top_series => 'Top series of all time';

  @override
  String get shelf_top_movies => 'Top movies of all time';

  @override
  String get shelf_airing_series => 'Airing series';

  @override
  String get shelf_airing_anime => 'Airing anime';

  @override
  String get shelf_popular_anime => 'Popular anime';

  @override
  String get shelf_upcoming_anime => 'Upcoming anime';

  @override
  String get shelf_latest_anime => 'Latest anime';

  @override
  String get shelf_best_rated_anime => 'Best rated anime';

  @override
  String get shelf_trending_anime => 'Trending anime';

  @override
  String get shelf_continue_reading => 'Continue reading';

  @override
  String get shelf_popular_manga => 'Popular manga';

  @override
  String get shelf_top_manga => 'Top manga';

  @override
  String get shelf_top_manhwa => 'Top manhwa';

  @override
  String get shelf_top_manhua => 'Top manhua';

  @override
  String get shelf_upcoming_manga => 'Upcoming manga';

  @override
  String get shelf_trending_manga => 'Trending manga';

  @override
  String get shelf_latest_manga => 'Latest manga';

  @override
  String get shelf_best_rated_manga => 'Best rated manga';

  @override
  String get shelf_trending_novels => 'Trending novels';

  @override
  String get shelf_popular_novels => 'Popular novels';

  @override
  String get shelf_best_rated => 'Best rated';

  @override
  String get shelf_most_read => 'Most read';

  @override
  String repositories_not_read(String names) {
    return 'Could not read: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Updated extensions: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Could not update: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Pull down to read the repositories again.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Reads the repositories when the app opens. Pull down on the Extensions tab to read them now.';

  @override
  String get android_proxy_description =>
      'Optional: the address of a device running M-Extension-Server, to run Mihon extensions there.';

  @override
  String get delete_cookies_message =>
      'This signs you out of this source\'s website in the app.';

  @override
  String get uninstall_extension_detail =>
      'Its settings and sign-ins are removed. Titles in your library stay.';

  @override
  String get needs_page_tap_zones =>
      'Turn on “Tap the sides to turn pages” to use this.';

  @override
  String get auto_library_update_when =>
      'Checks your library for new chapters when the app opens or comes back, once this much time has passed. It never runs while the app is closed.';

  @override
  String get user_agent_reset_hint =>
      'Leave it empty to go back to the default.';

  @override
  String get paused => 'Paused';

  @override
  String get queued => 'Queued';

  @override
  String get download_empty_chapter => 'The source sent an empty chapter';

  @override
  String get drag_to_reorder => 'Drag to reorder';

  @override
  String get bar_mark_read => 'Mark read';

  @override
  String get bar_mark_unread => 'Mark unread';

  @override
  String get bar_mark_seen => 'Mark watched';

  @override
  String get bar_mark_unseen => 'Mark unwatched';

  @override
  String get bar_mark_previous => 'Mark previous';

  @override
  String get bar_unbookmark => 'Unbookmark';

  @override
  String get bar_buttons_title => 'Buttons in the bar';

  @override
  String get bar_buttons_help =>
      'Drag to change the order. Buttons you switch off stay in ⋮ at the top.';

  @override
  String get bar_buttons_help_player =>
      'Drag to change the order. Buttons you switch off stay in Settings.';

  @override
  String get bar_buttons_help_remote =>
      'Use the arrows to change the order. Buttons you switch off stay in ⋮ at the top.';

  @override
  String get bar_names => 'Names under the buttons';

  @override
  String get bar_names_info => 'In the readers and the player';

  @override
  String get bar_always_there => 'always there';

  @override
  String get bar_pages => 'Pages';

  @override
  String get bar_mode => 'Mode';

  @override
  String get bar_crop => 'Crop';

  @override
  String get bar_double => 'Double';

  @override
  String get bar_save_page => 'Save the page';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Read from $group';
  }

  @override
  String get reader_read_copy => 'Read the other copy';

  @override
  String get delete_all_downloads => 'Delete all downloads';

  @override
  String get delete_all_downloads_message =>
      'Every downloaded chapter and episode is deleted from this device, and the download queue is emptied. Titles stay in your library.';

  @override
  String get downloads_deleted => 'Downloads deleted';

  @override
  String get local_folders_read => 'Local folders read again';

  @override
  String local_folder_overlap(String name) {
    return 'This overlaps $name, which is already added.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Access to $name restored.';
  }

  @override
  String get local_folder_cant_reach => 'Can\'t reach';

  @override
  String get local_folder_access_lost => 'Access lost';

  @override
  String get local_folder_repick => 'Re-pick';

  @override
  String get local_folder_change_location => 'Change location';

  @override
  String get remove_local_folder => 'Remove folder';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles are',
      one: '1 title is',
      zero: 'No titles are',
    );
    return 'Your files stay where they are. $_temp0 hidden until the folder is added again.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'All';

  @override
  String get local_empty_no_folder => 'No folders yet';

  @override
  String get local_empty_no_folder_msg =>
      'Add a folder that holds your books, manga or anime, or open a file from Files.';

  @override
  String get local_empty_no_titles => 'Nothing found in your folders';

  @override
  String get local_formats_novel =>
      'Books are read from EPUB, MOBI, AZW3, FB2 and TXT files: one on its own, or a folder per title.';

  @override
  String get local_formats_novel_no_web =>
      'Books are read from EPUB and TXT files: one on its own, or a folder per title. MOBI, AZW3 and FB2 are not supported.';

  @override
  String get local_formats_manga =>
      'Each title is a folder of chapters: image folders, or CBZ, ZIP, CBT and TAR files. Images are JPG, PNG and WebP.';

  @override
  String get local_formats_anime =>
      'Each title is a folder of video files (MP4, MKV, MOV, AVI, FLV, WMV or MPEG) or of audio files. An audiobook in one file (M4B, MP3, M4A, AAC, OGG, Opus or FLAC) can also stand on its own.';

  @override
  String get local_book_in_icloud =>
      'This book is still in iCloud and is not on this device yet.';

  @override
  String get local_book_in_icloud_short => 'In iCloud';

  @override
  String get local_book_cant_read => 'Can\'t be read';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Couldn\'t read $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titles',
      one: '1 title',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders folders',
      one: '1 folder',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get local_source_empty => 'Nothing found yet';

  @override
  String get local_title_gone => 'That title is no longer in your folders.';

  @override
  String local_folder_name_used(String name) {
    return 'A folder is already named $name.';
  }

  @override
  String get local_folder_name_invalid => 'A name can\'t contain / or \\';

  @override
  String get details => 'Details';

  @override
  String get sync_pair_again =>
      'The host no longer knows this device. Pair this device with the host again in Settings > Backup and sync.';

  @override
  String get book_copy => 'Copy';

  @override
  String get book_highlight => 'Highlight';

  @override
  String get book_note => 'Note';

  @override
  String get book_go_to_note => 'Go to note';

  @override
  String get book_copied => 'Copied';

  @override
  String get book_lookup_copy_text => 'Copy the selected text';

  @override
  String book_cannot_open(String message) {
    return 'This book can\'t be opened: $message';
  }

  @override
  String get book_cannot_open_now => 'This book can\'t be opened right now.';

  @override
  String get book_format_not_supported =>
      'This device\'s reader can only open EPUB and TXT books. Convert this book to EPUB to read it here.';

  @override
  String get book_back => 'Back';

  @override
  String book_back_to_page(String page) {
    return 'Back to page $page';
  }

  @override
  String get book_back_to_timer => 'Back to where the timer started';

  @override
  String get bar_listen => 'Listen';

  @override
  String get bar_rotate => 'Rotate';

  @override
  String get bar_scroll => 'Scroll';

  @override
  String book_page(String page) {
    return 'Page $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Ch. $number';
  }

  @override
  String get book_contents => 'Contents';

  @override
  String get book_bookmarks => 'Bookmarks';

  @override
  String get book_highlights => 'Highlights';

  @override
  String get book_look => 'Themes & Settings';

  @override
  String book_page_of(String current, String total) {
    return '$current of $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Chapter $current of $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count min left in chapter';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages left in chapter',
      one: '1 page left in chapter',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time left in book';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Show other progress';

  @override
  String get book_highlight_deleted => 'Highlight deleted';

  @override
  String get book_bookmark_removed => 'Bookmark removed';

  @override
  String get book_incognito_not_saved =>
      'Incognito: highlights and notes aren\'t saved.';

  @override
  String get book_underline => 'Underline';

  @override
  String get book_color_yellow => 'Yellow';

  @override
  String get book_color_green => 'Green';

  @override
  String get book_color_blue => 'Blue';

  @override
  String get book_color_pink => 'Pink';

  @override
  String get book_color_purple => 'Purple';

  @override
  String get book_search_previous => 'Previous result';

  @override
  String get book_search_next => 'Next result';

  @override
  String book_search_position(int current, int total) {
    return '$current of $total';
  }

  @override
  String get book_settings_reset => 'Settings reset';

  @override
  String get vocabulary_no_match => 'No saved words match';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words deleted',
      one: 'Word deleted',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Export';

  @override
  String get book_no_bookmarks =>
      'No bookmarks yet. Tap the bookmark at the top to mark a page.';

  @override
  String get book_no_highlights =>
      'No highlights yet. Select text to highlight it or add a note.';

  @override
  String get book_search_hint => 'Search this book';

  @override
  String book_go_to_page(String page) {
    return 'Go to page $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Go to chapter $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'iOS Dictionary';

  @override
  String get book_translate_into => 'Translate into';

  @override
  String get book_second_language => 'Second language';

  @override
  String book_second_language_for(String language) {
    return 'For text already in $language';
  }

  @override
  String get book_lookup => 'Look up';

  @override
  String get book_device_language => 'Device language';

  @override
  String get book_lookup_speak => 'Say it';

  @override
  String get book_lookup_save => 'Save to Vocabulary';

  @override
  String get book_lookup_saved => 'Saved to Vocabulary';

  @override
  String get book_lookup_known => 'Already saved';

  @override
  String get book_lookup_saved_empty => 'Saved without a meaning';

  @override
  String get book_lookup_removed => 'Removed from Vocabulary';

  @override
  String get book_lookup_try_part => 'Look up part of it:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Translating $languages needs a one-time download, then works offline.';
  }

  @override
  String get book_lookup_download => 'Download';

  @override
  String book_lookup_downloading(String languages) {
    return 'Getting $languages ready to translate on this device';
  }

  @override
  String book_lookup_same(String language) {
    return 'This is already in $language. Choose a second language to translate it into.';
  }

  @override
  String get book_lookup_search_languages => 'Search languages';

  @override
  String get book_lookup_on_device => 'On this device';

  @override
  String get book_lookup_recent => 'Recent';

  @override
  String get book_lookup_all => 'All languages';

  @override
  String get book_chapter_slow => 'This chapter is taking too long to load.';

  @override
  String get book_lookup_instant => 'Open a long-pressed word\'s card at once';

  @override
  String get book_lookup_edge => 'Card position';

  @override
  String get book_lookup_auto => 'Auto';

  @override
  String get book_lookup_top => 'Top';

  @override
  String get book_lookup_bottom => 'Bottom';

  @override
  String get book_lookup_to_top => 'Move the card to the top';

  @override
  String get book_lookup_to_bottom => 'Move the card to the bottom';

  @override
  String get book_lookup_in_sentence => 'In this sentence';

  @override
  String get book_lookup_ask_meaning => 'Ask AI what it means here';

  @override
  String get book_lookup_find => 'Find in this book';

  @override
  String get book_lookup_remove => 'Remove from Vocabulary';

  @override
  String get book_translate => 'Translate';

  @override
  String get book_dictionary => 'Dictionary';

  @override
  String get book_translator => 'Translator';

  @override
  String get book_lookup_translation => 'Translation';

  @override
  String get book_lookup_back => 'Back';

  @override
  String get book_pronunciation => 'Pronunciation';

  @override
  String book_lookup_similar(String words) {
    return 'Similar: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'None of the dictionaries has “$word”.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'No entry for “$word” in $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary couldn\'t be reached. Check your connection.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary refused the request.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary answered, but its reply couldn\'t be read.';
  }

  @override
  String get book_offline_missing =>
      'The offline dictionary isn\'t on this device yet.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Look up $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name needs your key: add it under Translator in the lookup settings.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name refused the key$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: too many requests, or the quota is used up$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name couldn\'t be reached.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name didn\'t answer in time.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name can\'t translate $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name couldn\'t translate this$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Try $name';
  }

  @override
  String get book_lookup_not_saved => 'Could not save the word.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge English–Chinese';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingual';

  @override
  String get book_dictionary_about_bing => 'Bilingual, with examples';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingual, for learners';

  @override
  String get book_dictionary_about_offline => 'Offline, bilingual';

  @override
  String get book_dictionary_about_cambridge => 'For learners, with levels';

  @override
  String get book_dictionary_about_oxford => 'For learners';

  @override
  String get book_dictionary_about_longman => 'For learners';

  @override
  String get book_dictionary_about_google => 'Short definitions and synonyms';

  @override
  String get book_dictionary_about_vocabulary => 'Explained in plain words';

  @override
  String get book_dictionary_en => 'Dictionary for English';

  @override
  String get book_dictionary_zh => 'Dictionary for Chinese';

  @override
  String get book_dictionaries => 'Dictionaries';

  @override
  String get book_dictionary_other => 'Dictionary for other languages';

  @override
  String get book_dictionaries_order_note =>
      'The first one switched on answers. When it has no entry or can\'t be reached, the others stand in, in this order.';

  @override
  String get book_offline_state_missing => 'Not downloaded';

  @override
  String get book_lookup_card_settings => 'The card';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Not in $dictionary. From $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why From $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'No answer from $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Every dictionary for this word is switched off.';

  @override
  String get book_lookup_did_you_mean => 'Did you mean:';

  @override
  String get book_dictionary_about_apple =>
      'Apple\'s, turned on in iOS Settings';

  @override
  String get book_dictionary_about_guifan => 'Standard Chinese, with English';

  @override
  String get book_dictionary_about_moedict => 'Taiwan\'s, older words too';

  @override
  String get book_dictionary_about_hanying => 'Bilingual';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, bilingual · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Encyclopedia';

  @override
  String get book_dictionary_about_wiktionary => 'Free, many languages';

  @override
  String get book_lookup_google => 'Search on Google';

  @override
  String get book_translator_apple => 'Apple Translate';

  @override
  String get book_translator_ai => 'AI model';

  @override
  String get book_translator_about_google => 'Free, no key needed';

  @override
  String get book_translator_about_apple =>
      'On this iPhone; the text never leaves it';

  @override
  String get book_translator_about_deepl =>
      'Your DeepL API key; the free plan gives 500,000 characters a month';

  @override
  String get book_translator_about_azure =>
      'Your Azure Translator key; the free tier gives 2 million characters a month';

  @override
  String get book_translator_about_ai =>
      'The service Ask AI uses; it also says what the word means here';

  @override
  String get book_translator_key => 'Key';

  @override
  String get book_translator_region => 'Region';

  @override
  String get book_translator_url => 'API address';

  @override
  String get book_translator_model => 'Model';

  @override
  String get book_translator_keys_stay =>
      'Keys stay in this device\'s secure storage. They are not synced, and only a backup locked with a password can carry them.';

  @override
  String get book_translator_show_key => 'Show key';

  @override
  String get book_translator_hide_key => 'Hide key';

  @override
  String get book_translator_key_failed =>
      'Couldn\'t store the key on this device. It works until the app closes.';

  @override
  String get book_form_possessive => 'possessive';

  @override
  String get book_form_plural => 'plural';

  @override
  String get book_form_past => 'past tense';

  @override
  String get book_form_past_participle => 'past participle';

  @override
  String get book_form_ing => 'present participle';

  @override
  String get book_form_third => 'third person singular';

  @override
  String get book_form_comparative => 'comparative';

  @override
  String get book_form_superlative => 'superlative';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds of $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'A form of $base';
  }

  @override
  String get book_lookup_more => 'More';

  @override
  String get book_lookup_less => 'Less';

  @override
  String get book_offline_dictionary => 'Offline dictionary';

  @override
  String book_offline_delete_msg(String size) {
    return 'Delete the offline dictionary? It must be downloaded again to use it ($size).';
  }

  @override
  String get book_offline_delete_failed => 'Couldn\'t delete the dictionary.';

  @override
  String book_offline_download(String size) {
    return 'Download ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get book_offline_failed => 'Couldn\'t download the dictionary.';

  @override
  String get book_auto_slower => 'Slower';

  @override
  String get book_auto_faster => 'Faster';

  @override
  String book_auto_wpm(int words) {
    return '$words wpm';
  }

  @override
  String get book_translate_paragraphs => 'Translation under paragraphs';

  @override
  String get book_translate_paragraphs_about =>
      'With the translator chosen for looking words up';

  @override
  String get book_search_all_chapters => 'Search all chapters';

  @override
  String get book_search_opened_only =>
      'Only downloaded and opened chapters were searched; the rest are fetched from the source';

  @override
  String get book_pictures => 'Pictures';

  @override
  String book_picture_number(int number) {
    return 'Picture $number';
  }

  @override
  String get book_no_pictures => 'No pictures in this book.';

  @override
  String get book_no_pictures_opened =>
      'No pictures in the chapters opened so far.';

  @override
  String get book_pictures_all_chapters => 'Look in all chapters';

  @override
  String get book_pictures_opened_only =>
      'Only chapters opened so far were looked through; the rest are fetched from the source';

  @override
  String get book_show_in_book => 'Show in book';

  @override
  String get vocabulary => 'Vocabulary';

  @override
  String get vocabulary_empty =>
      'Words you save from a book\'s lookup card show up here.';

  @override
  String get vocabulary_go_to_place => 'Go to place';

  @override
  String get vocabulary_book_gone =>
      'That book isn\'t in your library anymore.';

  @override
  String get vocabulary_all_books => 'All books';

  @override
  String get vocabulary_review => 'Review';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words today',
      one: '1 word today',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nothing due';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nothing due · next $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Next $when';
  }

  @override
  String get vocabulary_when_later => 'later today';

  @override
  String get vocabulary_when_tomorrow => 'tomorrow';

  @override
  String vocabulary_when_day(String day) {
    return 'on $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left today',
      one: '1 left today',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Show the answer';

  @override
  String get review_again => 'Again';

  @override
  String get review_hard => 'Hard';

  @override
  String get review_good => 'Good';

  @override
  String get review_easy => 'Easy';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Done for today';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words reviewed',
      one: '1 word reviewed',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Ten more';

  @override
  String get anki_add => 'Add to Anki';

  @override
  String get anki_export => 'Export for Anki';

  @override
  String get anki_added => 'Added to Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count new words',
      one: 'Send 1 new word',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words sent to Anki',
      one: '1 word sent to Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Updated in Anki';

  @override
  String get anki_connect_missing =>
      'Open Anki with the AnkiConnect add-on to add cards.';

  @override
  String get anki_mobile_missing => 'Install AnkiMobile to add cards.';

  @override
  String anki_failed(String error) {
    return 'Anki didn\'t take the card: $error';
  }

  @override
  String get anki_settings => 'Anki cards';

  @override
  String get anki_button => 'One-tap card';

  @override
  String get anki_button_info =>
      'A button on the word card adds it to Anki at once';

  @override
  String get anki_word_audio => 'Word audio';

  @override
  String get anki_picture => 'Picture';

  @override
  String get anki_deck => 'Deck';

  @override
  String get anki_note_type => 'Note type';

  @override
  String get anki_front_field => 'Front field';

  @override
  String get anki_back_field => 'Back field';

  @override
  String get anki_profile => 'AnkiMobile profile (optional)';

  @override
  String local_scan_failed(String error) {
    return 'Couldn\'t read your books folder: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Couldn\'t save your library: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count books are still in iCloud: their chapters come in on Wi-Fi, or when you open them',
      one: '1 book is still in iCloud: its chapters come in on Wi-Fi, or when you open it',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Couldn\'t read $names: damaged, or locked with DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Couldn\'t open $names: the folder may have moved, or its drive or iCloud access is gone';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Can\'t open $names: the folder is no longer accessible. Pick it again.';
  }

  @override
  String get book_note_hint => 'Add a note';

  @override
  String get book_finished => 'You\'ve reached the end';

  @override
  String book_next(String name) {
    return 'Next: $name';
  }

  @override
  String get book_theme_auto => 'Auto';

  @override
  String get book_theme_white => 'White';

  @override
  String get book_theme_paper => 'Paper';

  @override
  String get book_theme_calm => 'Calm';

  @override
  String get book_theme_focus => 'Focus';

  @override
  String get book_theme_quiet => 'Quiet';

  @override
  String get book_theme_night => 'Night';

  @override
  String get book_theme_custom => 'Custom';

  @override
  String get book_font => 'Font';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Font for Chinese books';

  @override
  String book_font_delete_msg(String size) {
    return 'Delete this font? It must be downloaded again to use it ($size).';
  }

  @override
  String get book_font_failed => 'Couldn\'t download the font.';

  @override
  String get book_view => 'View';

  @override
  String get book_view_books => 'View of books';

  @override
  String get book_view_web => 'View of web novels';

  @override
  String get book_view_pages => 'Pages';

  @override
  String get book_view_scroll => 'Scroll';

  @override
  String get book_stop_at_chapter_ends => 'Stop at chapter ends';

  @override
  String get book_page_turn => 'Page turn';

  @override
  String get book_turn_slide => 'Slide';

  @override
  String get book_turn_curl => 'Curl';

  @override
  String get book_turn_fade => 'Fade';

  @override
  String get book_turn_none => 'None';

  @override
  String get book_two_pages => 'Two pages side by side when wide';

  @override
  String get book_taps => 'Taps';

  @override
  String get book_taps_margins => 'Margins turn';

  @override
  String get book_taps_forward => 'Both forward';

  @override
  String get book_taps_none => 'Controls only';

  @override
  String get book_layout => 'Layout';

  @override
  String get book_line_spacing => 'Line spacing';

  @override
  String get book_as_book => 'Original';

  @override
  String get book_margins => 'Margins';

  @override
  String get book_line_length => 'Line length';

  @override
  String get book_character_spacing => 'Character spacing';

  @override
  String get book_word_spacing => 'Word spacing';

  @override
  String get book_paragraphs => 'Paragraphs';

  @override
  String get book_paragraphs_indent => 'Indented';

  @override
  String get book_paragraphs_spaced => 'Spaced';

  @override
  String get book_justify => 'Justify text';

  @override
  String get book_hyphenate => 'Hyphenation';

  @override
  String get book_bold => 'Bold text';

  @override
  String get book_publisher_styles => 'Book\'s design';

  @override
  String get book_horizontal_text => 'Horizontal text';

  @override
  String get book_vertical_text => 'Vertical writing';

  @override
  String get book_marks => 'Marks';

  @override
  String get book_no_marks =>
      'Nothing marked yet. Tap the bookmark at the top, or select text to highlight it.';

  @override
  String get book_no_notes => 'No notes yet. Select text to add one.';

  @override
  String book_note_line(String note) {
    return 'Note: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'page $page of $total';
  }

  @override
  String get book_other_buttons => 'Other buttons';

  @override
  String get book_jump_title => 'Go to';

  @override
  String get book_jump_page => 'Page';

  @override
  String get book_jump_chapter => 'Chapter';

  @override
  String get book_jump_percent => 'Percent';

  @override
  String get book_line_guide => 'Line guide';

  @override
  String get book_status_line => 'Status line';

  @override
  String get book_show_page => 'Page number';

  @override
  String get book_show_place => 'Page or chapter number';

  @override
  String get book_show_pages_left => 'Pages left in chapter';

  @override
  String get book_show_time_left => 'Time left in chapter';

  @override
  String get book_show_percent => 'Percentage of book';

  @override
  String get book_read_aloud => 'Read aloud';

  @override
  String get book_nothing_to_read => 'Nothing to read aloud here';

  @override
  String get book_sleep_timer => 'Sleep timer';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'End of chapter';

  @override
  String get sleep_episode_end => 'End of episode';

  @override
  String get sleep_timer_paused => 'Paused by the sleep timer';

  @override
  String sleep_timer_again(String length) {
    return 'Sleep timer set again: $length';
  }

  @override
  String get sleep_time_left => 'Time left';

  @override
  String get sleep_set_for => 'Set for';

  @override
  String get sleep_stops_at => 'Stops at';

  @override
  String sleep_stops_at_time(String time) {
    return 'Stops at $time';
  }

  @override
  String get sleep_or_at_end => 'Or stop at the end of';

  @override
  String get sleep_this_chapter => 'this chapter';

  @override
  String get sleep_this_file => 'this file';

  @override
  String get sleep_this_episode => 'this episode';

  @override
  String get sleep_the_book => 'the book';

  @override
  String get sleep_whole_book => 'the whole book';

  @override
  String sleep_in(String time) {
    return 'in $time';
  }

  @override
  String get tts_back_to_voice => 'Back to the spoken text';

  @override
  String get tts_voice_automatic => 'Automatic';

  @override
  String get tts_voice_system => 'The system’s voice';

  @override
  String get book_voice => 'Voice';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Enhanced';

  @override
  String get book_voice_download => 'Get a better Apple voice';

  @override
  String get book_voice_download_how =>
      'Leave Tabiyomi and open iOS\'s own Settings (the gray gear), then Accessibility › Read & Speak › Voices. Choose the language and download a voice marked Enhanced or Premium. It then shows here.';

  @override
  String get speech_rules => 'Pronunciation rules';

  @override
  String get speech_rules_empty =>
      'A rule replaces a name, word or reading with how it should sound, before any voice reads it.';

  @override
  String get speech_rule_add => 'Add rule';

  @override
  String get speech_rule_edit => 'Edit rule';

  @override
  String get speech_rule_find => 'Find';

  @override
  String get speech_rule_replace => 'Say instead';

  @override
  String get speech_rule_regex => 'Regular expression';

  @override
  String get speech_rule_sample => 'Sample sentence';

  @override
  String get speech_rule_silent => 'Not spoken';

  @override
  String speech_rule_sounds(String text) {
    return 'Spoken as: $text';
  }

  @override
  String get speech_rule_deleted => 'Rule deleted';

  @override
  String get removed_from_library => 'Removed from library';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles removed from library',
      one: '1 title removed from library',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Removed from library, imported files too';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles marked as read',
      one: '1 title marked as read',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles marked as unread',
      one: '1 title marked as unread',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Nothing in this category yet';

  @override
  String get empty_category_hint =>
      'Hold a title in the library to select it, then set its categories.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titles',
      one: '1 title',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters new chapters in $_temp0',
      one: '1 new chapter',
      zero: 'No new chapters',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titles',
      one: '1 title',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters new episodes in $_temp0',
      one: '1 new episode',
      zero: 'No new episodes',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles skipped by your update settings',
      one: '1 title skipped by your update settings',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Update errors cleared';

  @override
  String get scale_type_fill_screen => 'Fill screen';

  @override
  String get scale_type_shrink => 'Shrink only';

  @override
  String get danmaku_outline_thin => 'Thin';

  @override
  String get danmaku_outline_thick => 'Thick';

  @override
  String get danmaku_no_outline => 'No outline';

  @override
  String get player_finding_video => 'Finding the video';

  @override
  String get player_other_servers => 'Try another server';

  @override
  String get player_release_to_cancel => 'Release to cancel';

  @override
  String get player_video_failed => 'This video did not load';

  @override
  String player_video_failed_from(String source) {
    return 'The video from $source did not load';
  }

  @override
  String get danmaku_no_limit => 'No limit';

  @override
  String get danmaku_white => 'All in white';

  @override
  String get reload_chapter => 'Reload chapter';

  @override
  String get downloads_disk_full => 'Not enough storage. Downloads are paused.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters queued. Downloads are paused.',
      one: '1 chapter queued. Downloads are paused.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes queued. Downloads are paused.',
      one: '1 episode queued. Downloads are paused.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Last backup';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '1 novel',
    );
    return '$manga manga, $anime anime, $_temp0 in your library now.';
  }

  @override
  String get device_sync_leave_message =>
      'Nothing is deleted, here or there. What you delete here in the meantime comes back if this device joins again.';

  @override
  String get sync_between_devices => 'Between your devices';

  @override
  String get sync_through_storage => 'Through a storage of yours';

  @override
  String get sync_pair_with => 'Pair with a device or server';

  @override
  String get sync_pair_with_summary => 'Scan its code or paste its link';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'Let others pair with this $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'It holds the library while the app is open';

  @override
  String get webdav_summary => 'Nextcloud, a NAS, your own server';

  @override
  String get webdav_address => 'Address';

  @override
  String get webdav_address_invalid => 'This isn\'t an address';

  @override
  String get webdav_change => 'Change the address';

  @override
  String get webdav_connect => 'Connect';

  @override
  String sync_with_name(String name) {
    return 'With $name';
  }

  @override
  String get sync_other_way => 'Sync another way';

  @override
  String get sync_stop_storage_message =>
      'Nothing is deleted, here or in the storage.';

  @override
  String get storage_away => 'Storage not reachable';

  @override
  String get storage_away_help => 'Check the connection and the address.';

  @override
  String get storage_certificate =>
      'Its certificate isn\'t trusted on this device.';

  @override
  String get storage_sign_in => 'Wrong name or password.';

  @override
  String get storage_forbidden => 'This sign-in may not keep files there.';

  @override
  String get storage_not_found => 'There is nothing at this address.';

  @override
  String get storage_not_webdav => 'This address doesn\'t answer as WebDAV.';

  @override
  String get storage_conflict =>
      'The storage couldn\'t put the file there. Check the address.';

  @override
  String get storage_locked =>
      'A file in the storage is locked. Try again later.';

  @override
  String get storage_full => 'The storage is full.';

  @override
  String get storage_other => 'The storage answered with an error.';

  @override
  String storage_file_damaged(String device) {
    return 'A file from $device in the storage is damaged and was left out.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device has a newer Tabiyomi. Update this one to take what it sends.';
  }

  @override
  String get storage_device_unnamed => 'Another device';

  @override
  String get storage_devices_none => 'No device has synced here yet';

  @override
  String get storage_forget_message =>
      'Its files are removed from the storage. What it synced stays on your devices.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'Your other devices take over this $_temp0\'s library';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'This $_temp0 gets everything from your other devices';
  }

  @override
  String get sync_upload_storage_info =>
      'This device\'s data will overwrite your other devices\' for anything they also have. Nothing gets deleted there.';

  @override
  String get sync_download_storage_info =>
      'Pulls in everything from the storage. Nothing on this device gets deleted.';

  @override
  String get storage_forget_unnamed => 'Remove the other device?';

  @override
  String get download_video_quality => 'Video quality';

  @override
  String get download_video_quality_subtitle =>
      'Which video an episode download takes when the source offers several.';

  @override
  String get download_video_first => 'The source\'s first';

  @override
  String get download_video_best => 'Best';

  @override
  String get download_video_smallest => 'Smallest';

  @override
  String get keep_screen_on_while_downloading =>
      'Keep screen on while downloading';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'From iOS 26, downloads you start go on with the screen locked; others stop soon after';

  @override
  String get default_category => 'Default category';

  @override
  String get default_category_description =>
      'Where a title goes when you add it to the library';

  @override
  String get default_category_ask => 'Always ask';

  @override
  String get default_category_none => 'No category';

  @override
  String added_to_category(String name) {
    return 'Added to $name';
  }

  @override
  String get change => 'Change';

  @override
  String get mark_all_as_read => 'Mark all as read';

  @override
  String get marked_as_read => 'Marked as read';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'Merge this backup into your library, or replace your $_temp0 with it.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'Deletes your $_temp0 and puts this backup\'s in their place. Everything else stays as it is.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'Ready to replace your $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'This deletes your $_temp0 ($currentCount titles) and replaces them with $backupCount titles from this backup. Everything else stays as it is, local books included. This can only be undone by rolling back.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'Replaced your $_temp0 with $count titles from the backup.';
  }

  @override
  String get skip_intro_length => 'Skip length';

  @override
  String get danmaku_delay => 'Comment delay';

  @override
  String get danmaku_delay_hint =>
      'For comments that come too early (+) or too late (-). Kept for this series.';

  @override
  String get fullscreen_phone_info =>
      'Hides the clock and battery while reading.';

  @override
  String get restore_kotatsu_warning =>
      'This replaces your manga and their categories with those in the backup. Anime, novels and local books stay. Chapters and reading progress are not carried over.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources are not installed: $names',
      one: '1 source is not installed: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Ask AI';

  @override
  String get ask_grammar => 'Grammar';

  @override
  String get ask_simpler => 'Simpler';

  @override
  String get ask_background => 'Background';

  @override
  String get ask_field_hint => 'Ask your own question';

  @override
  String get ask_send => 'Send';

  @override
  String get ask_stop => 'Stop';

  @override
  String get ask_thinking => 'Thinking…';

  @override
  String ask_asking(String service) {
    return 'Asking $service…';
  }

  @override
  String get ask_this_iphone => 'This iPhone';

  @override
  String get ask_my_computer => 'My computer';

  @override
  String get ask_other_address => 'Another address';

  @override
  String ask_stood_in(String problem) {
    return '$problem This iPhone answered instead.';
  }

  @override
  String get ask_settings => 'Ask AI settings';

  @override
  String ask_fail_no_key(String service) {
    return '$service has no key yet.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service needs an address and a model.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service did not accept the key.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'The $service account is out of credit.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service has reached its limit.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count tokens a minute',
      'tokens_day': '$count tokens a day',
      'requests_day': '$count requests a day',
      'other': '$count requests a minute',
    });
    return '$service allows this model $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Continues in $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Try again in $time.';
  }

  @override
  String get ask_limit_try_later => 'Try again later.';

  @override
  String get ask_other_model => 'Other model';

  @override
  String get ask_other_translator => 'Other translator';

  @override
  String ask_fail_network(String service) {
    return '$service can\'t be reached. Check the connection.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service took too long to answer.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service blocked this question.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service can\'t answer with $model. Choose another model.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model needs a paid $service account. Choose another model.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Your $service key may not use $model. Choose another model.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'This is too long for $service. Try a shorter selection.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service has a problem of its own. Try again later.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service sent no answer.';
  }

  @override
  String get ask_fail_cut => 'The answer was cut short at its length limit.';

  @override
  String get ask_stopped => 'Stopped.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service could not answer: $detail';
  }

  @override
  String get ask_device_off =>
      'Turn on Apple Intelligence in the iPhone\'s Settings to use its model.';

  @override
  String get ask_device_downloading =>
      'The iPhone is still downloading its model.';

  @override
  String get ask_device_ineligible => 'This iPhone can\'t run Apple\'s model.';

  @override
  String get ask_device_old => 'Apple\'s model needs iOS 26.';

  @override
  String get ask_device_language =>
      'This iPhone\'s model does not speak this language.';

  @override
  String get ask_device_about => 'Free and offline; nothing leaves the iPhone';

  @override
  String get ask_keyless_note => 'Free without a key: 2 questions a minute.';

  @override
  String ask_sent(String service) {
    return '$service receives the selection, its sentence and paragraph, the book\'s title and author, and your questions.';
  }

  @override
  String get ask_sent_device => 'Everything stays on this iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google receives the selection, its sentence and paragraph, the book\'s title and author, and your questions, and may use what free keys send to improve its products.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter passes the selection, its sentence and paragraph, the book\'s title and author, and your questions to the company running the model.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud receives the selection, its sentence and paragraph, the book\'s title and author, and your questions. It says it stores none of them.';

  @override
  String get ask_sent_own =>
      'The selection, its sentence and paragraph, the book\'s title and author, and your questions go to the address you typed.';

  @override
  String get ask_none => 'None set up';

  @override
  String get ask_group_paid => 'Paid';

  @override
  String get ask_group_own => 'Your own';

  @override
  String get ask_key_optional => 'Key (if it asks for one)';

  @override
  String get ask_get_key => 'Get a key';

  @override
  String get ask_choose_model => 'Choose from the service\'s list';

  @override
  String get ask_no_models => 'No models listed.';

  @override
  String get ask_models_works => 'Works';

  @override
  String get ask_models_untried => 'Not checked yet';

  @override
  String get ask_models_fail => 'Doesn\'t work';

  @override
  String get ask_models_check => 'Check';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check all $count',
      one: 'Check',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Checking, $done of $total';
  }

  @override
  String get ask_models_patience => 'Time limit for an answer';

  @override
  String get ask_models_patience_about =>
      'Slower models go under “Doesn\'t work”.';

  @override
  String get ask_models_check_about =>
      'A check asks each model one short question.';

  @override
  String get ask_model_credit => 'Needs credit';

  @override
  String get ask_model_access => 'Not open to your key';

  @override
  String get ask_model_unfit => 'Doesn\'t answer questions';

  @override
  String get ask_model_free => 'Free';

  @override
  String ask_model_slow(int seconds) {
    return 'Took longer than $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'over $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score of 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score of 100';
  }

  @override
  String get ask_sort_both => 'Best';

  @override
  String get ask_sort_fast => 'Fastest';

  @override
  String get ask_sort_smart => 'Smartest';

  @override
  String get ask_scores_from =>
      'Smartest: of 100 models, how many it beats in Arena\'s blind votes. ≈ worked out from its age and price.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model has been thinking for $seconds s.';
  }

  @override
  String get ask_testing => 'Testing…';

  @override
  String get ask_answer_in => 'Answer in';

  @override
  String get ask_save_note => 'Save as the word\'s note';

  @override
  String get ask_note_saved => 'Saved to the word\'s note';

  @override
  String book_lookup_all_senses(int count) {
    return 'Show all $count senses';
  }

  @override
  String get book_lookup_examples => 'Examples';

  @override
  String get book_lookup_has_none => 'no entry';

  @override
  String get book_lookup_no_reply => 'no answer';

  @override
  String get book_lookup_arrange => 'Arrange dictionaries…';

  @override
  String get book_lookup_wants_key => 'needs a key';

  @override
  String get book_lookup_keys_languages => 'Keys and languages…';

  @override
  String get ask_meaning => 'Meaning here';

  @override
  String get ask_examples => 'Examples';

  @override
  String ask_about(String text) {
    return 'Ask about “$text”';
  }

  @override
  String get ask_again => 'Ask again';

  @override
  String get ask_listen => 'Listen';

  @override
  String get ask_device_stand_in =>
      'Use this iPhone when the service doesn\'t answer';

  @override
  String get ask_who => 'Who should answer?';

  @override
  String get ask_own_key => 'With your own key';

  @override
  String get ask_own_key_about =>
      'Gemini and Groq are free, or ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Add or change…';

  @override
  String get ask_who_answers => 'Who answers';

  @override
  String get ask_ready => 'Ready';

  @override
  String get ask_not_ready => 'Needs a key';

  @override
  String get ask_add_service => 'Add a service';

  @override
  String get ask_add_service_about => 'Free ones, paid ones, your own computer';

  @override
  String get ask_answers => 'Answers';

  @override
  String get ask_language => 'Language';

  @override
  String get ask_language_app => 'App\'s';

  @override
  String get ask_language_book => 'Book\'s';

  @override
  String get ask_length => 'Length';

  @override
  String get ask_length_short => 'Short';

  @override
  String get ask_length_long => 'Longer';

  @override
  String get ask_at_once => 'Ask what it means at once';

  @override
  String get ask_at_once_about => 'As soon as Ask AI opens';

  @override
  String get ask_questions_on_card => 'Questions on the card';

  @override
  String get ask_own_question => 'Your own question';

  @override
  String get ask_own_question_hint => 'Where does this word come from?';

  @override
  String ask_use_service(String service) {
    return 'Use $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Remove $service';
  }

  @override
  String get ask_suggested => 'Suggested';

  @override
  String ask_works(String service, String seconds) {
    return 'Works. $service answered in $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Get a free key';

  @override
  String get ask_with_free_key => 'With a free key';

  @override
  String get ask_no_key_about => 'No key, 2 questions a minute';

  @override
  String get ask_group_free_all => 'Free';

  @override
  String get ask_translator_needs => 'Choose a service to translate with it';

  @override
  String ask_removed(String service) {
    return '$service removed';
  }

  @override
  String get manga_reader => 'Manga reader';

  @override
  String get downloads_and_storage => 'Downloads and storage';

  @override
  String get backup_and_sync => 'Backup and sync';

  @override
  String get group_files_sources => 'Files and sources';

  @override
  String get settings_tab_backup => 'Backup';

  @override
  String get settings_tab_pages => 'Pages';

  @override
  String get settings_tab_controls => 'Controls';

  @override
  String get settings_tab_page => 'Page';

  @override
  String get settings_tab_controls_screen => 'Controls and screen';

  @override
  String get settings_library_summary => 'Updates, categories';

  @override
  String get settings_backup_summary => 'Backups, sync between devices';

  @override
  String get settings_voice_per_language => 'Chosen for each language';

  @override
  String settings_needs_on(String name) {
    return 'Shown when “$name” is on';
  }

  @override
  String settings_needs_off(String name) {
    return 'Shown when “$name” is off';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Shown when “$name” is “$value”';
  }

  @override
  String get settings_needs_dark => 'Shown in a dark theme';

  @override
  String get settings_needs_categories => 'Shown once there are categories';

  @override
  String get discard_changes => 'Discard changes?';

  @override
  String get discard => 'Discard';

  @override
  String get settings_needs_change =>
      'Shown after a library change it can undo';

  @override
  String get flash_frequency => 'Flash frequency';

  @override
  String get flash_length => 'Flash length';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n pages',
      one: 'Every page',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Video decoding';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Subtitle appearance';

  @override
  String chapter_numbered(int number) {
    return 'Chapter $number';
  }

  @override
  String get add_files => 'Add files';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time left';
  }

  @override
  String get downloads_by_title_info =>
      'See what each title takes, and delete chapters or episodes';

  @override
  String get free_space => 'Free space';

  @override
  String get delete_read_downloads => 'Delete what is read and watched';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '1 download',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads deleted',
      one: 'Download deleted',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Largest first';

  @override
  String page_of(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get unfinished => 'Unfinished';

  @override
  String get source_check_title => 'Check my sources';

  @override
  String get source_check_subtitle =>
      'Ask each installed source for its first page';

  @override
  String get source_check_start => 'Check again';

  @override
  String get source_check_stop => 'Stop';

  @override
  String source_check_progress(int done, int total) {
    return 'Checking: $done of $total answered';
  }

  @override
  String source_check_last(String when) {
    return 'Last checked: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources need attention',
      one: '1 source needs attention',
      zero: 'Every source that answered works',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Waiting';

  @override
  String get source_check_asking => 'Checking';

  @override
  String get source_check_unchecked => 'Not checked';

  @override
  String get source_check_works => 'Works';

  @override
  String source_check_slow(int seconds) {
    return 'Works, but slowly ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Answered with no titles';

  @override
  String get source_problem_browser => 'Needs a check in the browser';

  @override
  String get source_problem_refused => 'The site refused the request';

  @override
  String get source_problem_busy => 'Asked too often: wait a while';

  @override
  String get source_problem_page_missing =>
      'Page not found: the site may have moved';

  @override
  String get source_problem_site_not_found =>
      'The site\'s address was not found';

  @override
  String get source_problem_no_connection => 'Couldn\'t connect';

  @override
  String get source_problem_site_down => 'The site is having trouble';

  @override
  String get source_problem_timed_out => 'No answer in time';

  @override
  String get source_problem_extension => 'Error in the extension';

  @override
  String get source_check_open_web => 'Open in web view';

  @override
  String get source_check_hide => 'Hide source';

  @override
  String source_hidden(String name) {
    return '$name is hidden. Browse\'s filter shows it again.';
  }

  @override
  String get sourceless_title => 'Titles without a source';

  @override
  String get sourceless_none => 'Every title in your library has its source';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Install it';

  @override
  String get sourceless_installing => 'Installing';

  @override
  String get missing_sources_title => 'Your library is back';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga',
      one: '1 manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
      one: '1 anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novels',
      one: '1 novel',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They need $count sources to open:',
      one: 'They need one source to open:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Install $count sources',
      one: 'Install 1 source',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Installing $index of $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources installed',
      one: '1 source installed',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Install $name';
  }

  @override
  String extension_installed(String name) {
    return '$name installed';
  }

  @override
  String get open => 'Open';

  @override
  String get later => 'Later';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titles have a source that none of your repositories offers. They are under “Titles without a source”.',
      one: '1 title has a source that none of your repositories offers. It is under “Titles without a source”.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first and $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second and $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titles need their sources. Add the repositories they come from.',
      one: '1 title needs its source. Add the repository it comes from.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources are missing.',
      one: '1 source is missing.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles don\'t open yet.',
      one: '1 title doesn\'t open yet.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Search all sources';

  @override
  String get discover => 'Discover';

  @override
  String get filter_languages => 'Filter languages';

  @override
  String get own_files => 'Own files';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'On this $_temp0';
  }

  @override
  String get shelf_this_season => 'This season';

  @override
  String get source_advice_browser =>
      'Open it in the web view, pass the check, then try again.';

  @override
  String site_check_title(String site) {
    return '$site wants to know you\'re human';
  }

  @override
  String get site_check_advice =>
      'Pass its check once, then this page loads automatically.';

  @override
  String get site_check_open => 'Open the check';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles wait for it',
      one: '1 title waits for it',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Open it in the web view: it may want a check or a sign-in.';

  @override
  String get source_advice_busy => 'Wait a few minutes, then try again.';

  @override
  String get source_advice_page_missing =>
      'Check the source\'s address in its settings, or update the extension.';

  @override
  String get source_advice_site_not_found =>
      'Check your connection, and the source\'s address in its settings.';

  @override
  String get source_advice_no_connection =>
      'Check your connection, then try again.';

  @override
  String get source_advice_site_down => 'Try again later.';

  @override
  String get source_advice_timed_out =>
      'Try again, or open it in the web view to see whether the site is up.';

  @override
  String get source_advice_extension => 'Look for an update of the extension.';

  @override
  String source_scrambles_pages(String name) {
    return '$name scrambles its page images and needs a step this app does not run';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'image data',
      'zip': 'ZIP entry',
      'other': 'text',
    });
    return '$name returns pages this app cannot show yet ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'The extension server answered HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'The extension server sent nothing (HTTP $status). Check that it is running, under Settings > Browse > Extension server.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'The extension server\'s answer could not be read (HTTP $status)';
  }

  @override
  String get episode_details => 'Episode details';

  @override
  String get web_episode_info => 'Episode titles and pictures from the web';

  @override
  String get web_episode_info_info =>
      'Also release days, filler marks and scores. Sends the title\'s name to AniList and AniZip, and a Chinese one to Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Episode $number airs $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Episode $number airs today, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Episode $number airs tomorrow, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'New chapter expected around $day';
  }

  @override
  String get chapter_expected_today => 'New chapter expected today';

  @override
  String get chapter_expected_tomorrow => 'New chapter expected tomorrow';

  @override
  String next_release(String day) {
    return 'Next release: $day';
  }

  @override
  String get next_release_today => 'Next release: today';

  @override
  String get next_release_tomorrow => 'Next release: tomorrow';

  @override
  String episode_expected(String day) {
    return 'New episode expected around $day';
  }

  @override
  String get episode_expected_today => 'New episode expected today';

  @override
  String get episode_expected_tomorrow => 'New episode expected tomorrow';

  @override
  String get blur_unwatched_pictures => 'Blur pictures of unwatched episodes';

  @override
  String get blur_unwatched_pictures_info => 'The next one stays clear';

  @override
  String get stall_title => 'This is taking a while';

  @override
  String get no_internet => 'No internet';

  @override
  String get lock_stream_ended => 'The stream ended';

  @override
  String get lock_file_gone => 'The file is gone';

  @override
  String get lock_sound_taken => 'Another app took the sound';

  @override
  String try_server(String server) {
    return 'Try $server';
  }

  @override
  String get keep_waiting => 'Keep waiting';

  @override
  String get load_again => 'Load again';

  @override
  String get reader_translate_page => 'Translate the page';

  @override
  String get reader_show_original => 'Show the original';

  @override
  String get reader_translating => 'Translating…';

  @override
  String get reader_reading_page => 'Reading the page';

  @override
  String reader_words_unread(String name) {
    return '$name couldn\'t read the page.';
  }

  @override
  String get reader_load_page_again => 'Load this page again';

  @override
  String get reader_load_again_failed => 'Couldn\'t load this page again.';

  @override
  String get reader_go_to_page => 'Go to page';

  @override
  String get torrent_waiting => 'Waiting for the torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peers',
      one: '1 peer',
      zero: 'No peers yet',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% downloaded';
  }

  @override
  String get torrent_no_peers => 'No peers answered for this torrent';

  @override
  String get scrub_pictures => 'Pictures while scrubbing';

  @override
  String get scrub_pictures_info =>
      'Shows the frame you drag to on the timeline; loads a little more of a stream';

  @override
  String get skip_stream_ads => 'Skip ads in streams';

  @override
  String get skip_stream_ads_info =>
      'Leaves out ads spliced into a video, when playing and downloading';

  @override
  String subtitle_key_refused(String source) {
    return '$source: key refused';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: limit reached';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: no answer';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: can\'t be reached';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: refused';
  }

  @override
  String get subtitle_broken => 'Could not open';

  @override
  String get subtitle_fragment => 'Only a few lines';

  @override
  String get subtitle_other_language => 'In another language';

  @override
  String subtitle_loaded(String source) {
    return 'Subtitle loaded: $source';
  }

  @override
  String get cast => 'Cast to a TV';

  @override
  String get cast_searching => 'Looking for TVs…';

  @override
  String get cast_none_found =>
      'No Chromecast or Google TV found. The TV has to be on the same Wi-Fi network.';

  @override
  String get cast_local_network =>
      'Tabiyomi also needs Local Network to be on, in Settings.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Choose an Apple TV or AirPlay TV';

  @override
  String cast_airplay_play(String device) {
    return 'Play the video on $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Connecting to $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Reconnecting to $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Loading on $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Playing on $device';
  }

  @override
  String get cast_stop => 'Stop casting';

  @override
  String get cast_volume => 'TV volume';

  @override
  String get cast_torrent => 'Torrents can\'t play on a TV.';

  @override
  String get cast_separate_audio =>
      'This sound is a separate file, which a TV can\'t play along. Choose the video\'s own sound to cast.';

  @override
  String cast_format(String device, String format) {
    return '$device can\'t play $format video.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device can\'t play $format sound.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Couldn\'t connect to $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device couldn\'t play this video';
  }

  @override
  String cast_lost(String device) {
    return 'Lost the connection to $device. It may still be playing.';
  }

  @override
  String cast_ended(String device) {
    return 'Casting to $device ended';
  }

  @override
  String cast_sound_only(String device) {
    return '$device only plays sound';
  }

  @override
  String get cast_no_network => 'Connect to a Wi-Fi network to cast';

  @override
  String get backup_copy_to_sync =>
      'Copy automatic backups to the sync computer';

  @override
  String get backup_copy_never => 'No backup copied yet';

  @override
  String backup_copy_last(String when, String size) {
    return 'Last copy: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'The last backup was too large for the sync computer (limit $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Update the sync computer to keep backups there';

  @override
  String get backup_copy_needs_auto => 'Automatic backups are off';

  @override
  String get settings_needs_sync_computer =>
      'Shown when paired with a sync computer';

  @override
  String get settings_needs_paired => 'Shown once this device is paired';

  @override
  String get sync_backups_title => 'On your sync computer';

  @override
  String get sync_backups_loading => 'Looking for backups…';

  @override
  String get sync_backups_none => 'No backups there yet';

  @override
  String get sync_backups_unreachable => 'Couldn\'t reach the sync computer';

  @override
  String sync_backups_this_device(String name) {
    return '$name (this device)';
  }

  @override
  String get sync_backups_downloading => 'Downloading the backup';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done of $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Couldn\'t download the backup: $error';
  }

  @override
  String get sync_backups_gone =>
      'That backup is no longer on the sync computer';

  @override
  String get device_sync_backups_section => 'Backups kept here';

  @override
  String get device_sync_backups_info =>
      'Paired devices copy their newest automatic backup here. The last five of each device are kept.';

  @override
  String get device_sync_backup_delete_title => 'Delete this backup?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'device',
    });
    return 'The copy of $name\'s backup ($when) is removed from this $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Notify about new chapters';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Checks a few times a day, when $system allows, and sends one quiet notification for new chapters and episodes.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Notifications are off for Tabiyomi. Allow them in $system Settings, under Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'Background App Refresh is off in iOS Settings, so nothing is looked for while the app is closed.';

  @override
  String get notify_new_chapters_restricted =>
      'Android limits Tabiyomi\'s battery use, so nothing is looked for while the app is closed.';

  @override
  String get open_settings => 'Open Settings';

  @override
  String get turn_on => 'Turn on';

  @override
  String get not_now => 'Not now';

  @override
  String get new_chapters_title => 'New chapters';

  @override
  String get new_episodes_title => 'New episodes';

  @override
  String get new_chapters_and_episodes_title => 'New chapters and episodes';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count titles',
      one: 'In 1 title',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications =>
      'Turn off notifications for this title';

  @override
  String get unmute_title_notifications =>
      'Turn on notifications for this title';

  @override
  String tv_hidden_categories(String all) {
    return 'Every title sits in a hidden category.\nHold OK on “$all” to unhide one.';
  }

  @override
  String get tv_no_match => 'No matching anime';

  @override
  String tv_no_match_in(String category) {
    return 'No matching anime in “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'No anime matches the current filters.\nChange them from the button beside search.';

  @override
  String get recently_added => 'Recently added';

  @override
  String get tv_category_empty =>
      'No anime in this category yet.\nAdd titles to it from a title’s detail page.';

  @override
  String tv_resume_at(String time) {
    return 'at $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count new';
  }

  @override
  String get decoder_auto_hardware => 'Auto (hardware)';

  @override
  String get decoder_software => 'Software (no hardware)';

  @override
  String source_has_episode(String number) {
    return 'Has episode $number';
  }

  @override
  String get source_not_there => 'Not found';

  @override
  String get source_no_answer => 'Didn\'t answer';

  @override
  String get source_playing_now => 'Playing now';

  @override
  String back_to_source(String source) {
    return 'Back to $source';
  }

  @override
  String get no_other_source_installed => 'No other source is installed';

  @override
  String get auto_server => 'Switch servers automatically';

  @override
  String get auto_server_info =>
      'After a failure or 20 seconds without a picture';

  @override
  String player_trying_server(String server) {
    return 'Trying $server';
  }

  @override
  String get stream_stats => 'Stream info';

  @override
  String get stream_stats_info =>
      'Size, codec, speed and dropped frames over the video';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s ahead';
  }

  @override
  String stats_dropped(int count) {
    return '$count dropped';
  }

  @override
  String get mobile_data_quality => 'Highest quality on mobile data';

  @override
  String get mobile_data_as_given => 'Same as the source';

  @override
  String get frame_back => 'Previous frame';

  @override
  String get frame_forward => 'Next frame';

  @override
  String get skip_mark_start => 'Starts here';

  @override
  String get skip_mark_end => 'Ends here';

  @override
  String skip_mark_at(String time) {
    return 'Now at $time';
  }

  @override
  String get skip_left_after => 'Video left after the ending';

  @override
  String get frame => 'Frame';

  @override
  String get unread_only => 'Unread only';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removed from Updates',
      one: 'Removed from Updates',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Not checked yet';

  @override
  String get checked_just_now => 'Checked just now';

  @override
  String checked_when(String when) {
    return 'Checked $when';
  }

  @override
  String get checked_yesterday => 'Checked yesterday';

  @override
  String n_failed(int count) {
    return '$count failed';
  }

  @override
  String get check_now => 'Check now';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episodes',
      'other': 'chapters',
    });
    return 'Get notified about new $_temp0';
  }

  @override
  String get install_the_source => 'Install the source';

  @override
  String get change_source => 'Change source';

  @override
  String get source_not_installed => 'The source isn\'t installed';

  @override
  String get show_original => 'Show original';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown of $count';
  }

  @override
  String get description_not_loaded => 'Could not load the description';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retry $count sources',
      one: 'Retry 1 source',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source isn\'t installed';
  }

  @override
  String get no_downloads_hint =>
      'What you download to read or watch offline shows up here.';

  @override
  String get delete_watched_downloads => 'Delete what is watched';

  @override
  String get delete_read_only_downloads => 'Delete what is read';

  @override
  String done_of_total(String done, String total) {
    return '$done of $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Not set up';

  @override
  String get not_synced_yet => 'Not synced yet';

  @override
  String synced_with(String time, String host) {
    return '$time with $host';
  }

  @override
  String n_left(int count) {
    return '$count left';
  }

  @override
  String n_today(int count) {
    return '$count today';
  }

  @override
  String get titles_tile => 'Titles';

  @override
  String get remove_from_continue => 'Remove from Continue';

  @override
  String get removed_from_continue => 'Removed from Continue';

  @override
  String get title_page => 'Title page';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count titles',
      one: 'Remove 1 title',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Search all sources · $kind';
  }

  @override
  String get search_extensions => 'Search extensions';

  @override
  String get reset_filters => 'Reset filters';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages left',
      one: '1 page left',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilingual';

  @override
  String get speech_rules_none => 'No rules yet';

  @override
  String get not_on_this_device => 'Not on this device';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'The folder “$folder” isn\'t set up here. Add the folder this is in, and it opens.';
  }

  @override
  String get cannot_open_title => 'Can\'t open this';

  @override
  String get book_cannot_open_title => 'This book can\'t be opened';

  @override
  String get book_tab_look => 'Look';

  @override
  String get book_tab_words => 'Words';

  @override
  String get book_by_day => 'By day';

  @override
  String get book_at_night => 'At night';

  @override
  String get book_all_books => 'All books';

  @override
  String get book_this_book => 'This book';

  @override
  String get book_own_look => 'This book has its own look';

  @override
  String get book_use_all_books => 'Use the look of all books';

  @override
  String get book_font_add => 'Add a font';

  @override
  String get book_font_not_one => 'That file isn\'t a font';

  @override
  String get book_font_remove_msg =>
      'Remove this font from the app? The file you added it from stays.';

  @override
  String get book_is_finished => 'Finished';

  @override
  String get books_finished => 'Books finished';

  @override
  String get book_mark_finished => 'Mark as finished';

  @override
  String get book_mark_not_finished => 'Mark as not finished';

  @override
  String get book_marked_finished => 'Marked as finished';

  @override
  String get book_marked_not_finished => 'Marked as not finished';

  @override
  String get book_search_again => 'Search again';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters aren\'t downloaded',
      one: '1 chapter isn\'t downloaded',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters didn\'t load',
      one: '1 chapter didn\'t load',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Books too';

  @override
  String get books_wifi_only => 'Books only on Wi-Fi';

  @override
  String get books_too_summary =>
      'The files of your local books (EPUB and text)';

  @override
  String books_in_storage(int count, String size) {
    return '$count files · $size; other devices fetch one when it is opened';
  }

  @override
  String get books_title => 'Books in your storage';

  @override
  String get books_none => 'No books in your storage';

  @override
  String books_fetch_all(int count) {
    return 'Fetch all ($count)';
  }

  @override
  String get books_fetch => 'Fetch';

  @override
  String books_fetching(int done, int total) {
    return 'Fetching $done of $total';
  }

  @override
  String get books_remove => 'Remove from storage';

  @override
  String get books_remove_message =>
      'It is removed from your storage. Files on your devices stay.';

  @override
  String get books_keep_title => 'Also in your storage';

  @override
  String books_keep_message(String name) {
    return '“$name” stays in your storage. Remove it there too?';
  }

  @override
  String get books_keep => 'Keep it there';

  @override
  String get books_not_in_library => 'Not in your library';

  @override
  String get book_in_storage_badge => 'In your storage';

  @override
  String get book_in_storage =>
      'Not on this device. Opening it fetches it from your storage.';

  @override
  String get drive_summary => 'Sign in with Google';

  @override
  String get drive_sign_in_again => 'Sign in again';

  @override
  String get drive_signed_out =>
      'Google no longer accepts this sign-in. Sign in again.';

  @override
  String get drive_busy => 'Google asks to slow down. Try again in a while.';

  @override
  String get drive_not_signed_in => 'The sign-in did not finish';

  @override
  String get drive_waiting =>
      'Finish signing in in your browser, then come back.';

  @override
  String get drive_done_page => 'Signed in. You can close this page.';

  @override
  String place_on_device(String place, String device) {
    return '$place on your $device';
  }

  @override
  String place_on_other(String place) {
    return '$place on your other device';
  }

  @override
  String get place_go => 'Go there';

  @override
  String place_back(String place) {
    return 'Back to $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count files · $size';
  }

  @override
  String get book_dictionary_ja => 'Dictionary for Japanese';

  @override
  String get dictionary_other_languages => 'Others';

  @override
  String dictionary_own_about(String size) {
    return 'Your own · offline · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Your own · how common words are · $size';
  }

  @override
  String get dictionary_add => 'Add a dictionary';

  @override
  String get dictionary_add_about => 'A Yomitan file (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Adding… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return 'Added $name';
  }

  @override
  String dictionary_removed(String name) {
    return 'Removed $name';
  }

  @override
  String get dictionary_not_zip => 'That isn\'t a .zip file.';

  @override
  String get dictionary_no_index =>
      'Not a Yomitan dictionary: it has no index.json.';

  @override
  String get dictionary_format => 'This Yomitan format isn\'t supported.';

  @override
  String get dictionary_empty => 'This dictionary has no words or frequencies.';

  @override
  String get dictionary_broken => 'The file is damaged.';

  @override
  String get dictionary_not_added => 'Couldn\'t add the dictionary.';

  @override
  String get dictionary_anki_deck => 'Anki deck';

  @override
  String get dictionary_ranks => 'How common a word is';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Look up a word';

  @override
  String get dictionary_recent => 'Looked up lately';

  @override
  String get dictionary_recent_none => 'Words you look up show here';

  @override
  String get dictionary_cleared => 'List cleared';

  @override
  String get download_limits => 'Limits';

  @override
  String get download_room => 'Room for downloads';

  @override
  String get download_room_desc => 'Automatic downloads stop at this size';

  @override
  String get download_hours_only => 'Only at certain hours';

  @override
  String get download_hours_only_desc =>
      'Automatic downloads wait for these hours; what you start yourself begins at once';

  @override
  String get download_hours_from => 'From';

  @override
  String get download_hours_to => 'To';

  @override
  String get waiting_for_room => 'Waiting for room';

  @override
  String waiting_until(String time) {
    return 'Waiting until $time';
  }

  @override
  String get download_room_full => 'Downloads are at their limit';

  @override
  String download_room_full_ask(String size) {
    return 'They take $size or more. Download all the same?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are waiting',
      one: '1 is waiting',
    );
    return 'Downloads have reached $size. $_temp0 for room.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are waiting',
      one: '1 is waiting',
    );
    return 'Automatic downloads run from $from to $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Raise the limit';

  @override
  String get download_now => 'Download now';

  @override
  String get tracker_volumes => 'Volumes';

  @override
  String get bangumi_token => 'Access token';

  @override
  String get bangumi_token_how =>
      'Make an access token on Bangumi\'s page, copy it and paste it here. It expires after a year at most.';

  @override
  String get bangumi_token_open => 'Open Bangumi\'s token page';

  @override
  String get bangumi_token_refused => 'Bangumi didn\'t accept this token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your Bangumi token expires in $days days',
      one: 'Your Bangumi token expires in 1 day',
      zero: 'Your Bangumi token expires today',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'New token';

  @override
  String tracker_dropped_at(int number) {
    return 'Dropped at $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episode $number counted';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Chapter $number counted';
  }

  @override
  String get tracker_nothing_to_count => 'Already counted to the end';

  @override
  String get danmaku_find => 'Find danmaku';

  @override
  String get danmaku_other_sites => 'Other sites';

  @override
  String danmaku_comments_count(String count) {
    return '$count comments';
  }

  @override
  String get danmaku_from_source => 'From the source';

  @override
  String get danmaku_from_other_sites => 'Danmaku from other sites';

  @override
  String get danmaku_searching => 'Searching';

  @override
  String get danmaku_not_there => 'Not found';

  @override
  String get danmaku_choose => 'Choose';

  @override
  String get danmaku_use_it => 'Use it';

  @override
  String danmaku_no_answer(String site) {
    return '$site did not answer';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return '$theirs long, this video is $ours';
  }

  @override
  String get danmaku_unsure_season => 'Not sure: may be another season';

  @override
  String danmaku_unsure_name(String name) {
    return 'Not sure: found as $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show is there, but not this episode';
  }

  @override
  String danmaku_video_length(String length) {
    return 'This video is $length long';
  }

  @override
  String get danmaku_choose_show => 'choose the show';

  @override
  String get danmaku_choose_episode => 'choose the episode';

  @override
  String get danmaku_choice_stays =>
      'Your choice is kept for this show and used for the next episodes.';

  @override
  String get danmaku_search_again => 'Search automatically again';

  @override
  String next_in(int seconds) {
    return 'Next in $seconds s';
  }
}
