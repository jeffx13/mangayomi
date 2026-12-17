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
  String get open_random_entry => 'Open random entry';

  @override
  String get import => 'Import';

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
  String last_entry_delete_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
    Object mediaType,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You are deleting all $count $entryTypePlural of this $mediaType from the library.',
      one:
          'You are deleting the only $entryType of this $mediaType from the library.',
    );
    return '$_temp0\nThis will also remove the whole $mediaType from your library.\n\nNote: The files themselves will not be deleted.';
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
  String get local_source => 'Local source';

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
  String get migrate => 'Migrate';

  @override
  String get mass_migration_title => 'Mass migration';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'Preview items';

  @override
  String get mass_migration_destination_source => 'Destination source';

  @override
  String get mass_migration_no_library_items =>
      'No library items are available for mass migration.';

  @override
  String get mass_migration_no_destination_sources =>
      'No installed destination sources are available.';

  @override
  String get mass_migration_installed => 'Installed';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Select destination source';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Finding matches in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Processing item $current of $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Waiting 2 seconds before the next item...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Waiting 2 seconds before the next migration...';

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
    return 'Selected to migrate: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finish review';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Migrate selected items ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Migrating selected items to $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'No items selected for migration.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migrating item $current of $total';
  }

  @override
  String get mass_migration_complete => 'Mass migration complete';

  @override
  String get mass_migration_complete_success_message =>
      'All selected items were processed successfully.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migration finished with a few items that still need manual attention.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processed';

  @override
  String get mass_migration_matched => 'Matched';

  @override
  String get mass_migration_migrated => 'Migrated';

  @override
  String get mass_migration_skipped => 'Skipped';

  @override
  String get mass_migration_failed => 'Failed';

  @override
  String get mass_migration_failed_items => 'Failed items';

  @override
  String get mass_migration_exit => 'Exit mass migration';

  @override
  String get mass_migration_no_destination_match =>
      'No destination match found';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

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
  String get mass_migration_source_chapters => 'Source chapters';

  @override
  String get mass_migration_destination_chapters => 'Destination chapters';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count source chapters',
      one: '1 source chapter',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destination chapters',
      one: '1 destination chapter',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'No chapters found.';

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
  String get mass_migration_unknown_chapter => 'Unknown chapter';

  @override
  String get migrate_confirm => 'Migrate to another source';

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
      'This will remove all items that are not added to the library!';

  @override
  String get incognito_mode => 'Incognito mode';

  @override
  String get incognito_mode_description => 'Pauses reading history';

  @override
  String get downloaded_only => 'Downloaded only';

  @override
  String get downloaded_only_description =>
      'Only show downloaded entries in your library';

  @override
  String get download_queue => 'Download queue';

  @override
  String get categories => 'Categories';

  @override
  String get statistics => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get open_source_licenses => 'Open source licenses';

  @override
  String get open_source_licenses_subtitle =>
      'The packages Mangayomi is built with, and their licenses';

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
  String get follow_system_theme => 'Follow system theme';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get pure_black_dark_mode => 'Pure black dark mode';

  @override
  String get tint_surfaces_with_palette => 'Tint surfaces with the palette';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colors backgrounds, cards and bars with the chosen palette, as before. Off, they stay neutral and the palette only colors the accent.';

  @override
  String get timestamp => 'Timestamp';

  @override
  String get relative_timestamp => 'Relative timestamp';

  @override
  String get relative_timestamp_short => 'Short (Today, Yesterday)';

  @override
  String get relative_timestamp_long => 'Long (Short+, n days ago)';

  @override
  String get date_format => 'Date format';

  @override
  String get reader => 'Reader';

  @override
  String get refresh => 'Refresh';

  @override
  String get reader_subtitle => 'Reading mode, display, navigation';

  @override
  String get default_reading_mode => 'Default reading mode';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'Left to Right';

  @override
  String get reading_mode_right_to_left => 'Right to Left';

  @override
  String get reading_mode_vertical_continuous => 'Vertical continuous';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed => 'Double tap animation speed';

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
      'After a library update, queue the new unread chapters of series already in the library.';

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
      'While reading a downloaded chapter of a series in the library, download the next unread ones.';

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
      'While watching a downloaded episode of a series in the library, download the next unwatched ones.';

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
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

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
  String get by_chapter_number => 'By chapter number';

  @override
  String get by_episode_number => 'By episode number';

  @override
  String get by_upload_date => 'By upload date';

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
  String page(Object page) {
    return 'Page $page';
  }

  @override
  String get global_search => 'Global search';

  @override
  String get color_blend_level => 'Color blend level';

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
  String get no_result => 'No result';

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
    return 'Backup restored, but not sent to your sync server ($reason). The server keeps the old data until the next sync succeeds.';
  }

  @override
  String get sync_sign_in_failed => 'Could not sign in';

  @override
  String sync_sign_in_failed_reason(String reason) {
    return 'Could not sign in: $reason';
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
  String get import_local_file => 'Import Local file';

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
  String get sync_logged => 'Signed in';

  @override
  String get syncing_subtitle =>
      'Sync your progress across your devices through a self-hosted server.';

  @override
  String get last_sync => 'Last sync';

  @override
  String get sync_login_browser => 'Log in with browser';

  @override
  String get sync_server => 'Sync server address';

  @override
  String get sync_starting => 'Starting sync...';

  @override
  String get sync_finished => 'Sync finished';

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
  String get sync_button_sync => 'Sync progress';

  @override
  String get sync_button_upload => 'Upload only';

  @override
  String get sync_button_upload_info =>
      'This device\'s data will overwrite the server\'s for anything it also has. Nothing on the server gets deleted.';

  @override
  String get sync_button_download => 'Download only';

  @override
  String get sync_button_download_info =>
      'Pulls in everything from the server. Nothing on this device gets deleted.';

  @override
  String get sync_status_not_configured => 'Not connected';

  @override
  String get sync_status_checking => 'Checking connection...';

  @override
  String get sync_status_connected => 'Connected';

  @override
  String get sync_status_unauthorized => 'Session expired, please log in again';

  @override
  String get sync_status_unreachable => 'Can\'t reach server';

  @override
  String get sync_section_general => 'General';

  @override
  String get sync_on => 'Enable sync';

  @override
  String get sync_auto => 'Auto sync';

  @override
  String get sync_auto_warning =>
      'Auto Sync is currently an experimental feature!';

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
  String get dialog_confirm => 'Confirm';

  @override
  String get description => 'Description';

  @override
  String get reorder_navigation => 'Customize navigation';

  @override
  String get reorder_navigation_description =>
      'Reorder and toggle each navigation to your needs.';

  @override
  String get floating_navigation_bar => 'Floating navigation bar';

  @override
  String get floating_navigation_bar_description =>
      'Use a floating capsule instead of the standard attached navigation bar.';

  @override
  String get show_updates_badge => 'Show badge on Updates icon';

  @override
  String get show_updates_badge_description =>
      'Count the chapters found since you last opened Updates.';

  @override
  String get full_screen_player => 'Use fullscreen';

  @override
  String get full_screen_player_info =>
      'Automatically use fullscreen when playing a video.';

  @override
  String episode_progress(Object n) {
    return 'Progress: $n';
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
      'Show a tooltip on the Manga/Anime/Novel nav destinations explaining that double-tapping opens Global Search.';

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
  String get scale_type_stretch => 'Stretch';

  @override
  String get scale_type_fit_width => 'Fit width';

  @override
  String get scale_type_fit_height => 'Fit height';

  @override
  String get scale_type_original_size => 'Original size';

  @override
  String get scale_type_smart_fit => 'Smart fit';

  @override
  String get page_preload_amount => 'Page preload amount';

  @override
  String get page_preload_amount_subtitle =>
      'The amount of pages to preload when reading. Higher values will result in a smoother reading experience, at the cost of higher cache and network usage.';

  @override
  String get image_loading_error => 'This image couldn\'t be loaded';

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
  String get auto_extensions_updates_subtitle =>
      'Will automatically update the extension when a new version is available.';

  @override
  String get check_for_app_updates => 'Check for app updates on startup';

  @override
  String get reading_mode => 'Reading mode';

  @override
  String get custom_filter => 'Custom filter';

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
  String get cancel_all_for_this_series => 'Cancel all for this series';

  @override
  String get move_to_top => 'Move to top';

  @override
  String get move_series_to_top => 'Move series to top';

  @override
  String get move_to_bottom => 'Move to bottom';

  @override
  String get move_series_to_bottom => 'Move series to bottom';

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
    return 'Log out from $tracker?';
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
  String get library_entries => 'Library entries';

  @override
  String get chapters_and_episode => 'Chapters and episodes';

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
  String get restore_backup_warning_title =>
      'Restoring a backup will overwrite all existing data.\n\nContinue restoring?';

  @override
  String get restore_sync_question_title => 'Sync this restore?';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Yes, sync';

  @override
  String get restore_sync_disabled_question_title =>
      'Sync is currently disabled';

  @override
  String get restore_sync_disabled_question_message =>
      'Sync is turned off. Turn it back on and upload this restored data to your server?';

  @override
  String get restore_sync_question_reenable => 'Yes, re-enable and sync';

  @override
  String get restore_sync_question_keep_disabled => 'Keep it disabled';

  @override
  String get restore_sync_uploading => 'Syncing restored data to server…';

  @override
  String get restore_sync_upload_success => 'Restored data synced to server';

  @override
  String get services => 'Services';

  @override
  String get tracking_warning_info =>
      'One-way sync to update the chapter progress in tracking services. Set up tracking for individual entries from their tracking button.';

  @override
  String get use_page_tap_zones => 'Use page tap zones';

  @override
  String get manage_trackers => 'Manage trackers';

  @override
  String get restore => 'Restore';

  @override
  String get backups => 'Backups';

  @override
  String get by_scanlator => 'By scanlator';

  @override
  String get by_name => 'By name';

  @override
  String get installed => 'Installed';

  @override
  String get auto_scroll => 'Auto scroll';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'Audio';

  @override
  String get video_audio_info =>
      'Preferred languages, pitch correction, audio channels';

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
  String get default_skip_intro_length => 'Default skip-intro length';

  @override
  String get default_playback_speed_length => 'Default playback speed';

  @override
  String get updateProgressAfterReading => 'Update progress after reading';

  @override
  String get no_sources_installed => 'No sources installed!';

  @override
  String get show_extensions => 'Show extensions';

  @override
  String get default_skip_forward_skip_length => 'Double-tap skip length';

  @override
  String get enable_auto_skip => 'Skip automatically';

  @override
  String get aniskip_button_timeout => 'Button timeout';

  @override
  String get skip_opening => 'Skip opening';

  @override
  String get skip_ending => 'Skip ending';

  @override
  String get skip_recap => 'Skip recap';

  @override
  String get openings_endings => 'Openings and endings';

  @override
  String get enable_auto_skip_info => 'Off shows a Skip button instead.';

  @override
  String get aniskip_info =>
      'AniSkip has the times of many anime, marked by viewers and found by the show\'s title. Where it has none, the show\'s own times are used: set them while watching, in the player\'s settings.';

  @override
  String get aniskip_about => 'Times marked by viewers, for many anime.';

  @override
  String get aniskip_searching => 'Looking for this episode…';

  @override
  String get aniskip_no_times => 'No times for this episode';

  @override
  String get aniskip_no_show => 'Show not found';

  @override
  String get aniskip_failed => 'AniSkip couldn\'t be reached';

  @override
  String get aniskip_show => 'Show';

  @override
  String get own_skip_times => 'This show\'s own times';

  @override
  String get own_skip_times_info => 'Used where AniSkip has none.';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Recap';

  @override
  String get skip_starts_at => 'Starts at';

  @override
  String skip_starts_here(String time) {
    return 'Starts here ($time)';
  }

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
      'Under Wayland, not applied on opening: switching the window to fullscreen can freeze the app (a Flutter bug).';

  @override
  String get update_library => 'Update library';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed failed',
      zero: '',
    );
    return 'Updating $cur / $max$_temp0';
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
  String get tv_all => 'All';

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
      'Off, episodes start without subtitles until you pick a track.';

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
  String get advanced_info => 'mpv config';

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
  String library_last_updated(Object lastUpdated) {
    return 'Library last updated: $lastUpdated';
  }

  @override
  String get data_and_storage => 'Data and storage';

  @override
  String get download_location_info => 'Used for chapter downloads';

  @override
  String get storage => 'Storage';

  @override
  String get clear_chapter_and_episode_cache => 'Clear cache';

  @override
  String get cache_cleared => 'Cache cleared';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Clear chapter/episode cache on app launch';

  @override
  String get app_settings => 'App settings';

  @override
  String get sources_settings => 'Source settings';

  @override
  String get include_sensitive_settings =>
      'Include sensitive settings (e.g., tracker login tokens)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'Create';

  @override
  String get downloads_are_limited_to_wifi =>
      'Downloads are limited to Wi-Fi only';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get manga_extensions_repo => 'Manga extensions repo';

  @override
  String get anime_extensions_repo => 'Anime extensions repo';

  @override
  String get novel_extensions_repo => 'Novel extensions repo';

  @override
  String get android_proxy_server =>
      'Android Proxy Server (M-Extension-Server)';

  @override
  String get get_sync_server => 'Get Sync Server here';

  @override
  String get undefined => 'undefined';

  @override
  String get empty_extensions_repo => 'You don\'t have any repositories yet';

  @override
  String get add_extensions_repo => 'Add repo URL';

  @override
  String get remove_extensions_repo => 'Remove repo URL';

  @override
  String get manage_manga_repo_urls => 'Manage manga repo URLs';

  @override
  String get manage_anime_repo_urls => 'Manage anime repo URLs';

  @override
  String get manage_novel_repo_urls => 'Manage novel repo URLs';

  @override
  String get url_cannot_be_empty => 'URL cannot be empty';

  @override
  String get repo_url => 'Repo URL';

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
      'Removes every source, installed extensions included.';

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
  String get source_not_added => 'Source is not installed!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Load your own subtitles...';

  @override
  String get search_subtitles => 'Search subtitles online...';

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
  String get hwdec => 'Hardware decoder';

  @override
  String get enable_hardware_accel => 'Hardware acceleration';

  @override
  String get enable_hardware_accel_info =>
      'Switch it if videos stutter, show glitches or crash';

  @override
  String get track_library_navigate => 'Go to existing local entry';

  @override
  String get track_library_add => 'Add to local library';

  @override
  String get track_library_add_confirm => 'Add tracked item to local library';

  @override
  String get track_library_not_logged =>
      'Log in to this tracker to see its library';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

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
  String get mpv_redownload => 'Redownload mpv config files';

  @override
  String get mpv_redownload_info =>
      'Replaces the old config files with new ones';

  @override
  String get mpv_download => 'MPV config files are required!\nDownload now?';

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
  String get decoder => 'Decoder';

  @override
  String get decoder_info => 'Hardware decoding, pixel format, debanding';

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
  String get audio_preferred_languages_info =>
      'Audio languages to select by default for a video with several audio streams. Two- or three-letter language codes work (for example en, de, fr). Separate several with commas.';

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
  String get internal_player => 'Internal player';

  @override
  String get internal_player_info => 'Progress, controls, orientation';

  @override
  String get subtitle_delay_text => 'Subtitle delay';

  @override
  String get subtitle_delay => 'Delay (ms)';

  @override
  String get audio_delay => 'Audio delay (ms)';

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
  String get calendar => 'Calendar';

  @override
  String get calendar_no_data => 'No data yet.';

  @override
  String get calendar_info =>
      'The calendar is only able to predict the next chapter upload based on the older uploads. Some data might not be 100% accurate!';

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
  String get watch_order => 'Watch order';

  @override
  String get watch_order_role_current => 'Current';

  @override
  String get watch_order_role_previous => 'Previous';

  @override
  String get watch_order_role_next => 'Next';

  @override
  String get watch_order_source_release_order => 'Release order';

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
  String watch_order_season(int number) {
    return 'Season $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episode $number';
  }

  @override
  String get sequels => 'Sequels';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Rating $rating';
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
      'Remove local folder and archive entries from the library.';

  @override
  String get clear_local_library_msg =>
      'This removes local folder and archive entries from your library. Folder titles keep their reading progress and are not added back by the next scan. Files on disk are not deleted.';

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
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker Token expired';
  }

  @override
  String get video_list_empty => 'Video list is empty';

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
  String get forceLandscapeModeSubtitle =>
      'Force the player to use landscape orientation.';

  @override
  String get remember_player_volume => 'Remember volume';

  @override
  String get picture_in_picture => 'Picture-in-picture';

  @override
  String get pip_on_leave => 'Picture-in-picture on leaving the app';

  @override
  String get pip_on_leave_info =>
      'Going to the home screen keeps the video playing in a small window. Off, the video pauses until you come back.';

  @override
  String get keep_audio_in_background => 'Keep playing audio in the background';

  @override
  String get keep_audio_in_background_info =>
      'When you lock the phone or leave the app without picture-in-picture, the sound goes on and the lock screen controls it. Off, the video pauses until you come back.';

  @override
  String get remember_player_volume_subtitle =>
      'Start each episode at the volume the last one ended with.';

  @override
  String get remember_player_brightness => 'Remember brightness';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS Provider';

  @override
  String get tracked => 'Tracked';

  @override
  String get auth_unlock_msg => 'Authenticate to unlock Mangayomi';

  @override
  String get app_locked => 'Mangayomi is locked';

  @override
  String get authenticating => 'Authenticating...';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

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
  String get secure_screen_subtitle =>
      'Hide the app from the app switcher, and on Android from screenshots and screen recordings.';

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
  String get background_updating_library => 'Updating library';

  @override
  String get background_restoring => 'Restoring backup';

  @override
  String get background_syncing => 'Syncing';

  @override
  String get background_cancel_downloads => 'Cancel downloads';

  @override
  String get background_stop_update => 'Stop update';

  @override
  String get hide_notification_content => 'Hide notification content';

  @override
  String get hide_notification_content_subtitle =>
      'Notifications say what the app is doing without naming series or chapters.';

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
  String get mean_per_title => 'Mean per title';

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
  String get read_percentage => 'Read percentage';

  @override
  String get entries => 'Entries';

  @override
  String get android_proxy_server_mihon => 'Android Proxy Server (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Download and configure the proxy server required to use Mihon extensions.';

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
  String get no_extension_server_bundle_available_for_this_platform =>
      'No extension server bundle is available for this platform.';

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
  String get start_server_on_launch => 'Start server on launch';

  @override
  String get runtime_status => 'Runtime status';

  @override
  String get running => 'Running';

  @override
  String get stopped => 'Stopped';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get webview => 'Webview';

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
  String image_not_loaded(String name) {
    return 'Image not loaded: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Webtoon disable zoom out';

  @override
  String get webtoon_double_tap_zoom_enabled => 'Webtoon double tap zoom';

  @override
  String get navigate_to_pan => 'Navigate to pan';

  @override
  String get navigate_to_pan_subtitle =>
      'Move zoomed image before turning page';

  @override
  String get split_wide_pages => 'Split wide pages';

  @override
  String get split_tall_images => 'Split tall images';

  @override
  String get split_tall_images_subtitle =>
      'Webtoon: show very tall images in slices, decoded one at a time, to use less memory. Not with Crop borders.';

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
  String flash_interval(String n) {
    return 'Flash Interval: $n pages';
  }

  @override
  String flash_duration(String n) {
    return 'Flash Duration: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Show navigation overlay on startup';

  @override
  String get reader_hide_threshold => 'Reader hide threshold';

  @override
  String get reader_hide_threshold_highest => 'Highest (5 px)';

  @override
  String get reader_hide_threshold_high => 'High (13 px)';

  @override
  String get reader_hide_threshold_low => 'Low (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Lowest (47 px)';

  @override
  String get error_no_pages_available => 'Error: no pages available';

  @override
  String get app_ui_scale => 'Interface scale';

  @override
  String get app_ui_scale_subtitle =>
      'Make the interface larger or smaller to suit your screen and viewing distance.';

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
  String get startup_failed => 'Mangayomi could not finish starting up';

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
  String get import_mode_title => 'How should this be imported?';

  @override
  String get import_mode_message =>
      'Choose whether to merge this backup into your current library, or replace your entire library with it.';

  @override
  String get import_mode_keep_existing => 'Merge';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Adds new series and updates matching ones. Nothing in your current library is removed, and your settings and extensions stay as they are.';

  @override
  String get import_mode_replace => 'Replace';

  @override
  String get import_mode_replace_subtitle =>
      'Deletes your entire current library and replaces it with this backup.';

  @override
  String get replace_summary_title => 'Ready to replace your library';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'This deletes your entire current library ($currentCount series) and replaces it with $backupCount series from this backup. This can only be undone by rolling back.';
  }

  @override
  String get replace_summary_confirm => 'Replace';

  @override
  String replace_result_message(Object count) {
    return 'Replaced your library with $count series from this backup.';
  }

  @override
  String get category_conflict_title => 'Existing categories found';

  @override
  String get category_conflict_message =>
      'The backup has categories that already exist in your library. Keep to fold incoming series into the existing category, or delete to leave those series uncategorized instead.';

  @override
  String get source_conflict_title => 'Sources not found';

  @override
  String get source_conflict_message =>
      'These backup sources don\'t match an installed extension. Keep the original name (imported without a working source), or migrate to an installed extension so these series can be updated.';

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
    return '$newSeries new series, $updatedSeries existing series will be updated, and $_temp0 will be added. Nothing already in your library will be removed.';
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
    return 'Imported $newSeries new series, updated $updatedSeries existing, added $_temp0.';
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
    return 'Snapshot from $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count recent changes available to roll back to';
  }

  @override
  String get delete_source_title => 'Delete a source & its manga';

  @override
  String get delete_source_subtitle =>
      'Pick a source and remove every manga it has in your library, along with their chapters, downloads, history and tracking.';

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
    return 'This permanently deletes $mangaCount manga, $_temp0, $_temp1 and $_temp2. Tracking links are kept. This cannot be undone except by rolling back.';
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
    return 'Deleted $mangaCount manga from $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Merge duplicate manga';

  @override
  String get merge_manga_subtitle =>
      'Finds manga with matching titles under the same source (e.g. after merging duplicate sources) and folds them into one, without deleting anything you\'d want kept.';

  @override
  String get merge_manga_none_found => 'No likely duplicate manga found.';

  @override
  String get merge_manga_pick_title => 'Possible duplicate manga';

  @override
  String get merge_manga_choose_primary_title =>
      'Which one should the others merge into?';

  @override
  String get merge_manga_choose_primary_message =>
      'Chapters, history and tracking from the other entries will be folded into whichever one you pick — nothing is deleted.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Merge';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'Merged $count duplicate manga into $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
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
  String get error_reports_empty =>
      'Nothing has gone wrong. Errors the app catches are kept here so you can report them.';

  @override
  String get error_reports_likely_cause => 'Likely cause';

  @override
  String get error_reports_report => 'Report on GitHub';

  @override
  String get error_reports_banner_action => 'See it';

  @override
  String get error_reports_copy => 'Copy';

  @override
  String get error_reports_copied => 'Copied to the clipboard';

  @override
  String get error_reports_clear => 'Clear';

  @override
  String get error_reports_extension_failure =>
      'This came from an extension, not from Mangayomi. Extensions are written and maintained by whoever runs the repository you installed this source from, so a fix has to go there. The source name and what you were opening are the useful details to give them.';

  @override
  String get error_reports_already_reported => 'Already reported';

  @override
  String get error_reports_expected_failure =>
      'This one is usually the source or the network rather than the app: a link that expired, a server that was down, or a connection that dropped. Worth reporting only if it keeps happening on a source that works elsewhere.';

  @override
  String get share_unavailable_copied =>
      'Sharing isn\'t available on this platform, so it was copied to the clipboard instead.';

  @override
  String get onboarding_title => 'Welcome to Mangayomi';

  @override
  String get onboarding_language_title => 'Choose your language';

  @override
  String get onboarding_language_body =>
      'Mangayomi is shown in this language. You can change it later under Appearance.';

  @override
  String get onboarding_nav_grouped_body =>
      'Keep a tab for each library, or group them behind one Library tab, with Updates and History behind one Activity tab.';

  @override
  String get onboarding_nav_grouped => 'Grouped tabs';

  @override
  String get onboarding_nav_grouped_inside =>
      'Each grouped tab switches from the top of its screen';

  @override
  String get onboarding_libraries_body =>
      'Pick what you read and watch. The ones you leave out stay out of the navigation bar, and you can change this later under Appearance.';

  @override
  String get onboarding_nav_title => 'Your libraries';

  @override
  String get onboarding_nav_split => 'A tab each';

  @override
  String get onboarding_next => 'Next';

  @override
  String get onboarding_restore => 'Restore a backup';

  @override
  String get onboarding_or_local => 'Or use files you already have';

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
      'Mangayomi comes with no sources of its own. Add a repository and the extensions it holds become available to install and browse.';

  @override
  String get onboarding_add => 'Add repository';

  @override
  String get onboarding_skip => 'Skip for now';

  @override
  String get onboarding_continue => 'Continue';

  @override
  String get onboarding_later =>
      'You can add one later in Settings, under Browse.';

  @override
  String get onboarding_replay => 'Show the welcome screen';

  @override
  String get onboarding_replay_subtitle =>
      'Opens the first-run screen again, the one a new install starts on.';

  @override
  String get missing_source_check_title => 'Check for missing sources';

  @override
  String get missing_source_check_subtitle =>
      'Find library entries whose extension isn\'t installed - restoring a backup can leave entries pointing at a source you never installed on this device.';

  @override
  String get missing_source_check_none_found =>
      'Every library entry\'s source is installed.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources missing',
      one: '1 source missing',
    );
    return '$_temp0';
  }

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
      'Pin one, or turn off \"Only include pinned sources\" in Browse settings.';

  @override
  String get global_search_all_nsfw =>
      'Every source you have for this is marked NSFW, and those are hidden.';

  @override
  String get global_search_all_nsfw_hint =>
      'Turn on NSFW sources in Browse settings to search them.';

  @override
  String get missing_source_check_result_message =>
      'These library entries point at a source that isn\'t installed on this device. Tap one to migrate it to an installed source, install the matching extension, or use \"Delete a source & its manga\" to remove them.';

  @override
  String get related_titles => 'Related';

  @override
  String get related_none => 'Nothing related was found for this title.';

  @override
  String get relation_adaptation => 'Adaptation';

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
      'Skip the scheduled update while on mobile data.';

  @override
  String get library_update_restrictions => 'Skip when updating';

  @override
  String get library_update_skip_completed => 'Completed series';

  @override
  String get library_update_skip_unread => 'Series with unread chapters';

  @override
  String get library_update_skip_not_started => 'Series not started';

  @override
  String get library_update_restrictions_subtitle =>
      'Applies to every library update. Categories set to skip updates are also left out when the whole library is updated.';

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
  String get share_backup_file => 'Share Mangayomi backup file';

  @override
  String get close => 'Close';

  @override
  String get migrate_source => 'Migrate source';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare bypass proxy';

  @override
  String get custom_doh_url => 'Custom DoH URL';

  @override
  String get custom_doh_url_helper => 'Must be an https DoH (JSON) endpoint';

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
  String delete_downloads_question(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete these $count downloads?',
      one: 'Delete this download?',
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
  String get set_as_default => 'Set as default';

  @override
  String get change_display_mode => 'Change display mode';

  @override
  String get back_to_results => 'Back to results';

  @override
  String get activity => 'Activity';

  @override
  String get group_nav_destinations => 'Group the navigation';

  @override
  String get group_nav_destinations_subtitle =>
      'One Library tab with a switcher for manga, anime and novels, and one Activity tab for updates and history';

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
  String get search_settings_hint =>
      'Type a setting\'s name, or a word from its description';

  @override
  String reading_mode_for(String name) {
    return 'Reading mode for $name';
  }

  @override
  String default_is(String name) {
    return 'Default: $name';
  }

  @override
  String get use_default => 'Use the default';

  @override
  String get is_the_default => 'This is your default reading mode';

  @override
  String get page_layout => 'Page layout and zoom';

  @override
  String get reader_section_mode_summary =>
      'Default mode, scale, background, preloading, fullscreen';

  @override
  String get reader_section_layout_summary =>
      'Wide pages, double pages, landscape zoom';

  @override
  String get reader_section_navigation_summary =>
      'Tap zones, layout, hiding the menu, page flash';

  @override
  String get reader_section_swipe_summary =>
      'What swiping a chapter does in a list';

  @override
  String get all_reader_settings => 'All reader settings';

  @override
  String get undo => 'Undo';

  @override
  String get removed_from_history => 'Removed from history';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new chapters',
      one: '1 new chapter',
    );
    return '$_temp0';
  }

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
      'Find a series in Browse and add it to your library.';

  @override
  String get more_filters => 'More filters';

  @override
  String get resume_all_downloads => 'Resume all downloads';

  @override
  String get download_failed => 'Failed';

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
  String n_selected(int count) {
    return '$count selected';
  }

  @override
  String get settings_general_summary => 'Library updates, network';

  @override
  String get settings_appearance_summary => 'Theme, palette, navigation, type';

  @override
  String get settings_novel_reader_summary => 'Font, page color, read aloud';

  @override
  String get settings_player_summary => 'Playback, subtitles, audio, decoder';

  @override
  String get settings_downloads_summary =>
      'Location, Wi-Fi only, simultaneous downloads';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu and more';

  @override
  String get settings_syncing_summary =>
      'Keep your progress in step on your own server';

  @override
  String get settings_browse_summary => 'Extensions, repositories, sources';

  @override
  String get settings_security_summary => 'App lock, secure screen';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary => 'Version, updates, error reports';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min left';
  }

  @override
  String get group_playback => 'Playback';

  @override
  String get group_subtitles => 'Subtitles';

  @override
  String get group_screen => 'Screen';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Unknown language code: $codes';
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
      other: 'Remove $n entries and their history? This can\'t be undone.',
      one: 'Remove 1 entry and its history? This can\'t be undone.',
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
  String get update_later => 'Later';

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
      other: '$count entries couldn\'t be updated',
      one: '1 entry couldn\'t be updated',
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
      other: '$count entries tracked',
      one: '1 entry tracked',
      zero: 'Nothing tracked yet',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'No tracker connected';

  @override
  String get no_tracker_connected_message =>
      'Log in to a service in Settings › Tracking to see its lists here.';

  @override
  String get edit_metadata => 'Edit metadata';

  @override
  String get group_modes => 'Modes';

  @override
  String get group_app => 'App';

  @override
  String get group_sources_services => 'Sources and services';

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
  String get group_explore => 'Explore';

  @override
  String get explore_recommendations_subtitle => 'Titles like this one';

  @override
  String get explore_related_subtitle =>
      'Its adaptations, spin-offs and other versions';

  @override
  String get explore_watch_order_subtitle =>
      'The order to watch the whole story in';

  @override
  String get explore_sequels_subtitle => 'What comes after, from your tracker';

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
  String get obsolete => 'Obsolete';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'No estimate';

  @override
  String get group_reading => 'Reading';

  @override
  String get group_reading_watching => 'Reading and watching';

  @override
  String get novel_reader => 'Novel reader';

  @override
  String get all_languages => 'All languages';

  @override
  String get calendar_format_month => 'Month';

  @override
  String get calendar_format_two_weeks => '2 weeks';

  @override
  String get calendar_format_week => 'Week';

  @override
  String get read_count => 'Read';

  @override
  String get watched_count => 'Watched';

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
      'Keep status, progress, score and dates for each series here, without an account. Nothing is sent anywhere. Turning it off keeps what it holds.';

  @override
  String get track_add_one => 'One more';

  @override
  String get track_change_match => 'Change match';

  @override
  String get track_remove => 'Stop tracking';

  @override
  String get track_remove_local_msg =>
      'Its status, progress, score and dates are deleted from this device.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'The entry stays on $tracker: only its link to this series is removed here.';
  }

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
  String get device_sync_summary =>
      'No server needed: one of your devices hosts, the others pair with it';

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
      'Pair with the device that hosts sync. Its QR code is under Add a device on that device.';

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
  String get device_sync_unreachable =>
      'Couldn\'t reach the host. Both devices need to be on the same network.';

  @override
  String get device_sync_invite_info =>
      'On the other device, open Settings → Sync → Sync between your devices and scan this code, or paste the link. It works once, for 5 minutes.';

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
  String get device_sync_stop_host_title => 'Stop hosting?';

  @override
  String get device_sync_stop_host_message =>
      'Your other devices can\'t sync until it\'s back on. What the host stored stays on this device.';

  @override
  String get device_sync_scan_hint =>
      'Point the camera at the QR code on the host';

  @override
  String sync_refused(String what) {
    return 'The sync was refused because of $what. Update Mangayomi and the sync server, then try again.';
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
      'Bullet comments, where the source has them';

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
    return '“$folder” can\'t be reached, so nothing was added. Pick the folder again under Settings, Downloads.';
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
  String adding_book(String name) {
    return 'Adding $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name could not be opened: $reason';
  }

  @override
  String get pick_folder_hint =>
      'In the picker, go into the folder you want, then tap Open.';

  @override
  String get folders_unavailable => 'Folders can\'t be picked on this install';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Your signing service signed Mangayomi as $signed, while the app\'s own ID is $bundle. iOS only lets an app open folders and files in place when the two match, so here folders can\'t be picked and opening a book from Files with Mangayomi fails. Put your books in Mangayomi\'s own folder instead (Files › On My iPhone › Mangayomi › local), which it reads by itself, or add them with Import.';
  }

  @override
  String get show_in_files => 'Show in Files';

  @override
  String get remove_from_library => 'Remove from library';

  @override
  String get delete_file_everywhere => 'Delete file everywhere';

  @override
  String get delete_files => 'Delete files';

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
      'Mangayomi may not add to Photos. Allow it in Settings > Privacy & Security > Photos.';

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
  String get download_deleted => 'Download deleted';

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
  String get sync_server_unreachable =>
      'Could not reach the sync server, or it is not a Mangayomi sync server. Check its address and the connection.';

  @override
  String get sync_sign_in_again =>
      'The sync session has ended. Sign in again in Settings > Sync.';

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
  String get mihon_runtime => 'Mihon extension runtime';

  @override
  String get mihon_runtime_ios_description =>
      'Runs Mihon (Java) extensions on this device. It is incomplete in this build, so Mihon extensions may not work. Other extensions don\'t need it.';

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
  String get needs_page_tap_zones => 'Turn on page tap zones to use this.';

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
      'Books are read from EPUB files: one on its own, or a folder per title. MOBI, AZW3 and FB2 are not supported.';

  @override
  String get local_formats_manga =>
      'Each title is a folder of chapters: image folders, or CBZ, ZIP, CBT and TAR files. Images are JPG, PNG and WebP.';

  @override
  String get local_formats_anime =>
      'Each title is a folder of video files: MP4, MKV, MOV, AVI, FLV, WMV or MPEG.';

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
  String get resolve_challenge => 'Resolve challenge';

  @override
  String get resolve_cloudflare_challenge => 'Resolve the Cloudflare challenge';

  @override
  String get details => 'Details';

  @override
  String get sync_server_unsupported =>
      'The sync server answered, but not as a server this version of the app can sync with. Check its address, or update the server.';

  @override
  String get sync_pair_again =>
      'The host no longer knows this device. Pair this device with the host again in Settings > Sync.';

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
  String book_cannot_open(String message) {
    return 'This book can\'t be opened: $message';
  }

  @override
  String get book_cannot_open_now => 'This book can\'t be opened right now.';

  @override
  String get book_format_not_supported =>
      'This device\'s reader can only open EPUB books. Convert this book to EPUB to read it here.';

  @override
  String get book_back => 'Back';

  @override
  String book_back_to_page(String page) {
    return 'Back to page $page';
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
  String get vocabulary_no_match => 'No saved words match.';

  @override
  String get vocabulary_deleted => 'Word deleted';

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
  String book_lookup_instead(String chosen, String used) {
    return '$chosen couldn\'t be reached, so this is from $used.';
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
  String get book_dictionaries_bilingual => 'English–Chinese';

  @override
  String get book_dictionaries_english => 'English';

  @override
  String get book_dictionaries_note =>
      'When the dictionary can\'t be reached, the card uses the offline dictionary if it is downloaded, and on iPhone the iOS dictionaries.';

  @override
  String get book_dictionary_about_youdao =>
      'Chinese senses with Collins\' English definitions';

  @override
  String get book_dictionary_about_bing =>
      'Chinese senses with English definitions and examples';

  @override
  String get book_dictionary_about_cambridge_zh =>
      'Cambridge\'s learner\'s senses, each with its Chinese';

  @override
  String get book_dictionary_about_offline =>
      'ECDICT on this device: works without a connection';

  @override
  String get book_dictionary_about_cambridge =>
      'Learner\'s definitions with guidewords and CEFR levels';

  @override
  String get book_dictionary_about_oxford =>
      'Oxford Advanced Learner\'s Dictionary';

  @override
  String get book_dictionary_about_longman =>
      'Longman Dictionary of Contemporary English';

  @override
  String get book_dictionary_about_google =>
      'Oxford Languages\' short definitions, with synonyms';

  @override
  String get book_dictionary_about_vocabulary =>
      'A friendly paragraph about the word, then its senses';

  @override
  String get book_dictionary_en => 'Dictionary for English';

  @override
  String get book_dictionary_zh => 'Dictionary for Chinese';

  @override
  String get book_dictionaries_note_zh =>
      'A word the dictionary doesn\'t have is looked up in the others, from the top.';

  @override
  String get book_dictionary_about_apple =>
      'The dictionaries turned on in this iPhone\'s Settings, under General, Dictionary';

  @override
  String get book_dictionary_about_guifan =>
      'Definitions in Chinese with examples, and the English';

  @override
  String get book_dictionary_about_moedict =>
      'Taiwan\'s Ministry of Education: older words too, with quotations';

  @override
  String get book_dictionary_about_hanying =>
      'Chinese words in English, with examples';

  @override
  String get book_dictionary_about_cedict =>
      'Chinese to English without a connection: CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike =>
      'Baidu\'s encyclopedia: people, places and events';

  @override
  String get book_dictionary_about_wiktionary => 'Definitions in English';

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
      'On this iPhone: the text stays on it';

  @override
  String get book_translator_about_deepl =>
      'Your DeepL API key; the free plan gives 500,000 characters a month';

  @override
  String get book_translator_about_azure =>
      'Your Azure Translator key; the free tier gives 2 million characters a month';

  @override
  String get book_translator_about_ai =>
      'Any OpenAI-compatible model: its address, model and key; it also says what the word means here';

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
      'Keys stay in this device\'s secure storage: they are not synced or backed up.';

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
  String get book_lookup_apple_model => 'Apple Intelligence';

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
  String get book_search_all_chapters => 'Search all chapters';

  @override
  String get book_search_opened_only =>
      'Only chapters opened so far were searched; the rest are fetched from the source.';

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
  String vocabulary_delete_words(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete these $count words?',
      one: 'Delete this word?',
    );
    return '$_temp0';
  }

  @override
  String get anki_add => 'Add to Anki';

  @override
  String get anki_export => 'Export for Anki';

  @override
  String get anki_added => 'Added to Anki';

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
  String get book_as_book => 'Book\'s';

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
  String get book_sleep_off => 'Off';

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
      'Leave Mangayomi and open iOS\'s own Settings (the gray gear), then Accessibility › Read & Speak › Voices. Choose the language and download a voice marked Enhanced or Premium. It then shows here.';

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
  String last_backup(String when) {
    return 'Last backup: $when';
  }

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
      'Downloads on iPhone stop soon after the screen locks.';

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
    return 'This deletes your $_temp0 ($currentCount series) and replaces them with $backupCount series from this backup. Everything else stays as it is, local books included. This can only be undone by rolling back.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga and anime',
    });
    return 'Replaced your $_temp0 with $count series from the backup.';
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
}
