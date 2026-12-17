import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_as.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('as'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
    Locale('fa'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @show_more.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get show_more;

  /// No description provided for @show_less.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get show_less;

  /// No description provided for @open_random_entry.
  ///
  /// In en, this message translates to:
  /// **'Open random entry'**
  String get open_random_entry;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @ignore_filters.
  ///
  /// In en, this message translates to:
  /// **'Ignore filters'**
  String get ignore_filters;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @unwatched.
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get unwatched;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @bookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarked;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @alphabetically.
  ///
  /// In en, this message translates to:
  /// **'Alphabetically'**
  String get alphabetically;

  /// No description provided for @last_read.
  ///
  /// In en, this message translates to:
  /// **'Last read'**
  String get last_read;

  /// No description provided for @last_watched.
  ///
  /// In en, this message translates to:
  /// **'Last watched'**
  String get last_watched;

  /// No description provided for @last_update_check.
  ///
  /// In en, this message translates to:
  /// **'Last update check'**
  String get last_update_check;

  /// Warning when deleting all entries (chapters/episodes) of a manga/anime.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You are deleting the only {entryType} of this {mediaType} from the library.} other{You are deleting all {count} {entryTypePlural} of this {mediaType} from the library.}}\nThis will also remove the whole {mediaType} from your library.\n\nNote: The files themselves will not be deleted.'**
  String last_entry_delete_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
    Object mediaType,
  );

  /// No description provided for @chapter.
  ///
  /// In en, this message translates to:
  /// **'chapter'**
  String get chapter;

  /// No description provided for @episode.
  ///
  /// In en, this message translates to:
  /// **'episode'**
  String get episode;

  /// No description provided for @unread_count.
  ///
  /// In en, this message translates to:
  /// **'Unread count'**
  String get unread_count;

  /// No description provided for @unwatched_count.
  ///
  /// In en, this message translates to:
  /// **'Unwatched count'**
  String get unwatched_count;

  /// No description provided for @latest_chapter.
  ///
  /// In en, this message translates to:
  /// **'Latest chapter'**
  String get latest_chapter;

  /// No description provided for @latest_episode.
  ///
  /// In en, this message translates to:
  /// **'Latest episode'**
  String get latest_episode;

  /// No description provided for @date_added.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get date_added;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @display_mode.
  ///
  /// In en, this message translates to:
  /// **'Display mode'**
  String get display_mode;

  /// No description provided for @compact_grid.
  ///
  /// In en, this message translates to:
  /// **'Compact grid'**
  String get compact_grid;

  /// No description provided for @compression_level.
  ///
  /// In en, this message translates to:
  /// **'Compression level'**
  String get compression_level;

  /// No description provided for @compression_info.
  ///
  /// In en, this message translates to:
  /// **'The higher the compression, the less space the backup file takes, but it uses more CPU. Default: {level}'**
  String compression_info(Object level);

  /// No description provided for @comfortable_grid.
  ///
  /// In en, this message translates to:
  /// **'Comfortable grid'**
  String get comfortable_grid;

  /// No description provided for @cover_only_grid.
  ///
  /// In en, this message translates to:
  /// **'Cover-only grid'**
  String get cover_only_grid;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @downloaded_chapters.
  ///
  /// In en, this message translates to:
  /// **'Downloaded chapters'**
  String get downloaded_chapters;

  /// No description provided for @downloaded_episodes.
  ///
  /// In en, this message translates to:
  /// **'Downloaded episodes'**
  String get downloaded_episodes;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @local_source.
  ///
  /// In en, this message translates to:
  /// **'Local source'**
  String get local_source;

  /// No description provided for @tabs.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabs;

  /// No description provided for @show_category_tabs.
  ///
  /// In en, this message translates to:
  /// **'Show category tabs'**
  String get show_category_tabs;

  /// No description provided for @show_numbers_of_items.
  ///
  /// In en, this message translates to:
  /// **'Show numbers of items'**
  String get show_numbers_of_items;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @show_continue_reading_buttons.
  ///
  /// In en, this message translates to:
  /// **'Show continue reading buttons'**
  String get show_continue_reading_buttons;

  /// No description provided for @show_continue_watching_buttons.
  ///
  /// In en, this message translates to:
  /// **'Show continue watching buttons'**
  String get show_continue_watching_buttons;

  /// No description provided for @empty_library.
  ///
  /// In en, this message translates to:
  /// **'Empty library'**
  String get empty_library;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @no_recent_updates.
  ///
  /// In en, this message translates to:
  /// **'No recent updates'**
  String get no_recent_updates;

  /// No description provided for @remove_everything.
  ///
  /// In en, this message translates to:
  /// **'Remove everything'**
  String get remove_everything;

  /// No description provided for @read_again.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get read_again;

  /// No description provided for @watch_again.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get watch_again;

  /// No description provided for @remove_history_msg.
  ///
  /// In en, this message translates to:
  /// **'Remove the history of the {tab} tab? The other tabs keep theirs.'**
  String remove_history_msg(String tab);

  /// No description provided for @remove_updates_msg.
  ///
  /// In en, this message translates to:
  /// **'Remove the updates of the {tab} tab? The other tabs keep theirs.'**
  String remove_updates_msg(String tab);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @last_used.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get last_used;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @extensions.
  ///
  /// In en, this message translates to:
  /// **'Extensions'**
  String get extensions;

  /// No description provided for @no_extension_repositories.
  ///
  /// In en, this message translates to:
  /// **'No extension repository yet'**
  String get no_extension_repositories;

  /// No description provided for @add_repository.
  ///
  /// In en, this message translates to:
  /// **'Add repository'**
  String get add_repository;

  /// No description provided for @no_extensions_listed.
  ///
  /// In en, this message translates to:
  /// **'No extension to show'**
  String get no_extensions_listed;

  /// No description provided for @manage_repositories.
  ///
  /// In en, this message translates to:
  /// **'Repositories'**
  String get manage_repositories;

  /// No description provided for @migrate.
  ///
  /// In en, this message translates to:
  /// **'Migrate'**
  String get migrate;

  /// No description provided for @mass_migration_title.
  ///
  /// In en, this message translates to:
  /// **'Mass migration'**
  String get mass_migration_title;

  /// No description provided for @mass_migration_leave_title.
  ///
  /// In en, this message translates to:
  /// **'Stop the migration?'**
  String get mass_migration_leave_title;

  /// No description provided for @mass_migration_leave_msg.
  ///
  /// In en, this message translates to:
  /// **'Titles already migrated stay migrated; the rest stay where they are.'**
  String get mass_migration_leave_msg;

  /// No description provided for @mass_migration_preview_items.
  ///
  /// In en, this message translates to:
  /// **'Preview items'**
  String get mass_migration_preview_items;

  /// No description provided for @mass_migration_destination_source.
  ///
  /// In en, this message translates to:
  /// **'Destination source'**
  String get mass_migration_destination_source;

  /// No description provided for @mass_migration_no_library_items.
  ///
  /// In en, this message translates to:
  /// **'No library items are available for mass migration.'**
  String get mass_migration_no_library_items;

  /// No description provided for @mass_migration_no_destination_sources.
  ///
  /// In en, this message translates to:
  /// **'No installed destination sources are available.'**
  String get mass_migration_no_destination_sources;

  /// No description provided for @mass_migration_installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get mass_migration_installed;

  /// No description provided for @mass_migration_item_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String mass_migration_item_count(int count);

  /// No description provided for @mass_migration_select_destination_source.
  ///
  /// In en, this message translates to:
  /// **'Select destination source'**
  String get mass_migration_select_destination_source;

  /// No description provided for @mass_migration_finding_matches.
  ///
  /// In en, this message translates to:
  /// **'Finding matches in {source} · {language}'**
  String mass_migration_finding_matches(Object source, Object language);

  /// No description provided for @mass_migration_processing_item.
  ///
  /// In en, this message translates to:
  /// **'Processing item {current} of {total}'**
  String mass_migration_processing_item(int current, int total);

  /// No description provided for @mass_migration_waiting_next_item.
  ///
  /// In en, this message translates to:
  /// **'Waiting 2 seconds before the next item...'**
  String get mass_migration_waiting_next_item;

  /// No description provided for @mass_migration_waiting_next_migration.
  ///
  /// In en, this message translates to:
  /// **'Waiting 2 seconds before the next migration...'**
  String get mass_migration_waiting_next_migration;

  /// No description provided for @mass_migration_matched_so_far.
  ///
  /// In en, this message translates to:
  /// **'Matched so far: {count}'**
  String mass_migration_matched_so_far(int count);

  /// No description provided for @mass_migration_no_match_count.
  ///
  /// In en, this message translates to:
  /// **'No match: {count}'**
  String mass_migration_no_match_count(int count);

  /// No description provided for @mass_migration_review_matches.
  ///
  /// In en, this message translates to:
  /// **'Review matches for {source}'**
  String mass_migration_review_matches(Object source);

  /// No description provided for @mass_migration_found_matches.
  ///
  /// In en, this message translates to:
  /// **'Found matches: {count}'**
  String mass_migration_found_matches(int count);

  /// No description provided for @mass_migration_no_matches.
  ///
  /// In en, this message translates to:
  /// **'No matches: {count}'**
  String mass_migration_no_matches(int count);

  /// No description provided for @mass_migration_selected_to_migrate.
  ///
  /// In en, this message translates to:
  /// **'Selected to migrate: {count}'**
  String mass_migration_selected_to_migrate(int count);

  /// No description provided for @mass_migration_finish_review.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get mass_migration_finish_review;

  /// No description provided for @mass_migration_migrate_selected.
  ///
  /// In en, this message translates to:
  /// **'Migrate selected items ({count})'**
  String mass_migration_migrate_selected(int count);

  /// No description provided for @mass_migration_migrating_selected.
  ///
  /// In en, this message translates to:
  /// **'Migrating selected items to {source}'**
  String mass_migration_migrating_selected(Object source);

  /// No description provided for @mass_migration_no_items_selected.
  ///
  /// In en, this message translates to:
  /// **'No items selected for migration.'**
  String get mass_migration_no_items_selected;

  /// No description provided for @mass_migration_migrating_item.
  ///
  /// In en, this message translates to:
  /// **'Migrating item {current} of {total}'**
  String mass_migration_migrating_item(int current, int total);

  /// No description provided for @mass_migration_complete.
  ///
  /// In en, this message translates to:
  /// **'Mass migration complete'**
  String get mass_migration_complete;

  /// No description provided for @mass_migration_complete_success_message.
  ///
  /// In en, this message translates to:
  /// **'All selected items were processed successfully.'**
  String get mass_migration_complete_success_message;

  /// No description provided for @mass_migration_complete_partial_message.
  ///
  /// In en, this message translates to:
  /// **'Migration finished with a few items that still need manual attention.'**
  String get mass_migration_complete_partial_message;

  /// No description provided for @mass_migration_route_summary.
  ///
  /// In en, this message translates to:
  /// **'{source} → {destination}'**
  String mass_migration_route_summary(Object source, Object destination);

  /// No description provided for @mass_migration_processed.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get mass_migration_processed;

  /// No description provided for @mass_migration_matched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get mass_migration_matched;

  /// No description provided for @mass_migration_migrated.
  ///
  /// In en, this message translates to:
  /// **'Migrated'**
  String get mass_migration_migrated;

  /// No description provided for @mass_migration_skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get mass_migration_skipped;

  /// No description provided for @mass_migration_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get mass_migration_failed;

  /// No description provided for @mass_migration_failed_items.
  ///
  /// In en, this message translates to:
  /// **'Failed items'**
  String get mass_migration_failed_items;

  /// No description provided for @mass_migration_exit.
  ///
  /// In en, this message translates to:
  /// **'Exit mass migration'**
  String get mass_migration_exit;

  /// No description provided for @mass_migration_no_destination_match.
  ///
  /// In en, this message translates to:
  /// **'No destination match found'**
  String get mass_migration_no_destination_match;

  /// No description provided for @mass_migration_no_destination_chapters.
  ///
  /// In en, this message translates to:
  /// **'The destination lists no chapters, so this title can\'t be migrated.'**
  String get mass_migration_no_destination_chapters;

  /// No description provided for @mass_migration_query.
  ///
  /// In en, this message translates to:
  /// **'Query: {query}'**
  String mass_migration_query(Object query);

  /// No description provided for @mass_migration_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get mass_migration_skip;

  /// No description provided for @mass_migration_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get mass_migration_loading;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @mass_migration_choose_another_result.
  ///
  /// In en, this message translates to:
  /// **'Choose another result'**
  String get mass_migration_choose_another_result;

  /// No description provided for @mass_migration_source_chapters.
  ///
  /// In en, this message translates to:
  /// **'Source chapters'**
  String get mass_migration_source_chapters;

  /// No description provided for @mass_migration_destination_chapters.
  ///
  /// In en, this message translates to:
  /// **'Destination chapters'**
  String get mass_migration_destination_chapters;

  /// No description provided for @mass_migration_chapter_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}}'**
  String mass_migration_chapter_count(int count);

  /// No description provided for @mass_migration_source_chapter_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source chapter} other{{count} source chapters}}'**
  String mass_migration_source_chapter_count(int count);

  /// No description provided for @mass_migration_destination_chapter_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 destination chapter} other{{count} destination chapters}}'**
  String mass_migration_destination_chapter_count(int count);

  /// No description provided for @mass_migration_no_chapters_found.
  ///
  /// In en, this message translates to:
  /// **'No chapters found.'**
  String get mass_migration_no_chapters_found;

  /// No description provided for @mass_migration_and_more_chapters.
  ///
  /// In en, this message translates to:
  /// **'And {count} more...'**
  String mass_migration_and_more_chapters(int count);

  /// No description provided for @mass_migration_unknown_title.
  ///
  /// In en, this message translates to:
  /// **'Unknown title'**
  String get mass_migration_unknown_title;

  /// No description provided for @mass_migration_unknown_match.
  ///
  /// In en, this message translates to:
  /// **'Unknown match'**
  String get mass_migration_unknown_match;

  /// No description provided for @mass_migration_unknown_source.
  ///
  /// In en, this message translates to:
  /// **'Unknown source'**
  String get mass_migration_unknown_source;

  /// No description provided for @mass_migration_unknown_chapter.
  ///
  /// In en, this message translates to:
  /// **'Unknown chapter'**
  String get mass_migration_unknown_chapter;

  /// No description provided for @migrate_confirm.
  ///
  /// In en, this message translates to:
  /// **'Migrate to another source'**
  String get migrate_confirm;

  /// No description provided for @clean_database.
  ///
  /// In en, this message translates to:
  /// **'Clean database'**
  String get clean_database;

  /// No description provided for @cleaned_database.
  ///
  /// In en, this message translates to:
  /// **'Database cleaned! {x, plural, =1{1 entry} other{{x} entries}} removed'**
  String cleaned_database(num x);

  /// No description provided for @clean_database_desc.
  ///
  /// In en, this message translates to:
  /// **'This will remove all items that are not added to the library!'**
  String get clean_database_desc;

  /// No description provided for @incognito_mode.
  ///
  /// In en, this message translates to:
  /// **'Incognito mode'**
  String get incognito_mode;

  /// No description provided for @incognito_mode_description.
  ///
  /// In en, this message translates to:
  /// **'Pauses reading history'**
  String get incognito_mode_description;

  /// No description provided for @downloaded_only.
  ///
  /// In en, this message translates to:
  /// **'Downloaded only'**
  String get downloaded_only;

  /// No description provided for @downloaded_only_description.
  ///
  /// In en, this message translates to:
  /// **'Only show downloaded entries in your library'**
  String get downloaded_only_description;

  /// No description provided for @download_queue.
  ///
  /// In en, this message translates to:
  /// **'Download queue'**
  String get download_queue;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @open_source_licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get open_source_licenses;

  /// No description provided for @open_source_licenses_subtitle.
  ///
  /// In en, this message translates to:
  /// **'The packages Mangayomi is built with, and their licenses'**
  String get open_source_licenses_subtitle;

  /// No description provided for @open_source_licenses_empty.
  ///
  /// In en, this message translates to:
  /// **'No license information is available.'**
  String get open_source_licenses_empty;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @no_downloads.
  ///
  /// In en, this message translates to:
  /// **'No downloads'**
  String get no_downloads;

  /// No description provided for @edit_categories.
  ///
  /// In en, this message translates to:
  /// **'Edit categories'**
  String get edit_categories;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @add_category.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get add_category;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @label_value.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String label_value(Object label, Object value);

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @add_category_error_exist.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exist!'**
  String get add_category_error_exist;

  /// No description provided for @delete_category.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get delete_category;

  /// No description provided for @delete_category_msg.
  ///
  /// In en, this message translates to:
  /// **'Do you wish to delete the category {name}?'**
  String delete_category_msg(Object name);

  /// No description provided for @rename_category.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get rename_category;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @app_language.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get app_language;

  /// No description provided for @default_subtitle_language.
  ///
  /// In en, this message translates to:
  /// **'Default subtitle language'**
  String get default_subtitle_language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @dark_mode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get dark_mode;

  /// No description provided for @follow_system_theme.
  ///
  /// In en, this message translates to:
  /// **'Follow system theme'**
  String get follow_system_theme;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @pure_black_dark_mode.
  ///
  /// In en, this message translates to:
  /// **'Pure black dark mode'**
  String get pure_black_dark_mode;

  /// No description provided for @tint_surfaces_with_palette.
  ///
  /// In en, this message translates to:
  /// **'Tint surfaces with the palette'**
  String get tint_surfaces_with_palette;

  /// No description provided for @tint_surfaces_with_palette_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Colors backgrounds, cards and bars with the chosen palette, as before. Off, they stay neutral and the palette only colors the accent.'**
  String get tint_surfaces_with_palette_subtitle;

  /// No description provided for @timestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get timestamp;

  /// No description provided for @relative_timestamp.
  ///
  /// In en, this message translates to:
  /// **'Relative timestamp'**
  String get relative_timestamp;

  /// No description provided for @relative_timestamp_short.
  ///
  /// In en, this message translates to:
  /// **'Short (Today, Yesterday)'**
  String get relative_timestamp_short;

  /// No description provided for @relative_timestamp_long.
  ///
  /// In en, this message translates to:
  /// **'Long (Short+, n days ago)'**
  String get relative_timestamp_long;

  /// No description provided for @date_format.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get date_format;

  /// No description provided for @reader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get reader;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @reader_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reading mode, display, navigation'**
  String get reader_subtitle;

  /// No description provided for @default_reading_mode.
  ///
  /// In en, this message translates to:
  /// **'Default reading mode'**
  String get default_reading_mode;

  /// No description provided for @reading_mode_vertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get reading_mode_vertical;

  /// No description provided for @reading_mode_left_to_right.
  ///
  /// In en, this message translates to:
  /// **'Left to Right'**
  String get reading_mode_left_to_right;

  /// No description provided for @reading_mode_right_to_left.
  ///
  /// In en, this message translates to:
  /// **'Right to Left'**
  String get reading_mode_right_to_left;

  /// No description provided for @reading_mode_vertical_continuous.
  ///
  /// In en, this message translates to:
  /// **'Vertical continuous'**
  String get reading_mode_vertical_continuous;

  /// No description provided for @reading_mode_webtoon.
  ///
  /// In en, this message translates to:
  /// **'Webtoon'**
  String get reading_mode_webtoon;

  /// No description provided for @double_tap_animation_speed.
  ///
  /// In en, this message translates to:
  /// **'Double tap animation speed'**
  String get double_tap_animation_speed;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @fast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get fast;

  /// No description provided for @no_animation.
  ///
  /// In en, this message translates to:
  /// **'No animation'**
  String get no_animation;

  /// No description provided for @animate_page_transitions.
  ///
  /// In en, this message translates to:
  /// **'Animate page transitions'**
  String get animate_page_transitions;

  /// No description provided for @crop_borders.
  ///
  /// In en, this message translates to:
  /// **'Crop borders'**
  String get crop_borders;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @download_location.
  ///
  /// In en, this message translates to:
  /// **'Download location'**
  String get download_location;

  /// No description provided for @custom_location.
  ///
  /// In en, this message translates to:
  /// **'Custom location'**
  String get custom_location;

  /// No description provided for @only_on_wifi.
  ///
  /// In en, this message translates to:
  /// **'Only on Wi-Fi'**
  String get only_on_wifi;

  /// No description provided for @save_as_cbz_archive.
  ///
  /// In en, this message translates to:
  /// **'Save as CBZ archive'**
  String get save_as_cbz_archive;

  /// No description provided for @delete_download_after_reading.
  ///
  /// In en, this message translates to:
  /// **'Delete download after reading or watching'**
  String get delete_download_after_reading;

  /// No description provided for @delete_after_reading_slot.
  ///
  /// In en, this message translates to:
  /// **'Delete which chapter or episode'**
  String get delete_after_reading_slot;

  /// No description provided for @delete_after_reading_last.
  ///
  /// In en, this message translates to:
  /// **'The one just read or watched'**
  String get delete_after_reading_last;

  /// No description provided for @delete_after_reading_nth.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 chapter or episode back} other{{n} chapters or episodes back}}'**
  String delete_after_reading_nth(int n);

  /// No description provided for @delete_after_reading_slot_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Keeping a few finished chapters or episodes lets you go back to them offline.'**
  String get delete_after_reading_slot_subtitle;

  /// No description provided for @delete_bookmarked_after_reading.
  ///
  /// In en, this message translates to:
  /// **'Also delete bookmarked chapters and episodes'**
  String get delete_bookmarked_after_reading;

  /// No description provided for @auto_download.
  ///
  /// In en, this message translates to:
  /// **'Auto download'**
  String get auto_download;

  /// No description provided for @download_new_chapters.
  ///
  /// In en, this message translates to:
  /// **'Download new chapters'**
  String get download_new_chapters;

  /// No description provided for @download_new_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'After a library update, queue the new unread chapters of series already in the library.'**
  String get download_new_chapters_subtitle;

  /// No description provided for @download_new_chapters_included.
  ///
  /// In en, this message translates to:
  /// **'Only these categories'**
  String get download_new_chapters_included;

  /// No description provided for @download_new_chapters_excluded.
  ///
  /// In en, this message translates to:
  /// **'Except these categories'**
  String get download_new_chapters_excluded;

  /// No description provided for @download_new_chapters_all_categories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get download_new_chapters_all_categories;

  /// No description provided for @download_ahead.
  ///
  /// In en, this message translates to:
  /// **'Download ahead while reading'**
  String get download_ahead;

  /// No description provided for @download_ahead_subtitle.
  ///
  /// In en, this message translates to:
  /// **'While reading a downloaded chapter of a series in the library, download the next unread ones.'**
  String get download_ahead_subtitle;

  /// No description provided for @download_ahead_count.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Next chapter} other{Next {n} chapters}}'**
  String download_ahead_count(int n);

  /// No description provided for @download_ahead_watching.
  ///
  /// In en, this message translates to:
  /// **'Download ahead while watching'**
  String get download_ahead_watching;

  /// No description provided for @download_ahead_watching_subtitle.
  ///
  /// In en, this message translates to:
  /// **'While watching a downloaded episode of a series in the library, download the next unwatched ones.'**
  String get download_ahead_watching_subtitle;

  /// No description provided for @download_ahead_episodes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Next episode} other{Next {n} episodes}}'**
  String download_ahead_episodes(int n);

  /// No description provided for @concurrent_downloads.
  ///
  /// In en, this message translates to:
  /// **'Concurrent downloads'**
  String get concurrent_downloads;

  /// No description provided for @only_include_pinned_sources.
  ///
  /// In en, this message translates to:
  /// **'Only include pinned sources'**
  String get only_include_pinned_sources;

  /// No description provided for @nsfw_sources.
  ///
  /// In en, this message translates to:
  /// **'NSFW (18+) sources'**
  String get nsfw_sources;

  /// No description provided for @nsfw_sources_show.
  ///
  /// In en, this message translates to:
  /// **'Show in sources and extensions lists'**
  String get nsfw_sources_show;

  /// No description provided for @nsfw_sources_info.
  ///
  /// In en, this message translates to:
  /// **'This does not prevent unofficial or potentially incorrectly flagged extensions from surfacing NSFW (18+) content within the app'**
  String get nsfw_sources_info;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @check_for_update.
  ///
  /// In en, this message translates to:
  /// **'Check for update'**
  String get check_for_update;

  /// No description provided for @release_notes.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get release_notes;

  /// No description provided for @logs_on.
  ///
  /// In en, this message translates to:
  /// **'Enable logging'**
  String get logs_on;

  /// No description provided for @share_app_logs.
  ///
  /// In en, this message translates to:
  /// **'Share app logs'**
  String get share_app_logs;

  /// No description provided for @no_app_logs.
  ///
  /// In en, this message translates to:
  /// **'No logs.txt available!'**
  String get no_app_logs;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed!'**
  String get failed;

  /// No description provided for @n_days_ago.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String n_days_ago(Object days);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @a_week_ago.
  ///
  /// In en, this message translates to:
  /// **'A week ago'**
  String get a_week_ago;

  /// No description provided for @next_week.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get next_week;

  /// No description provided for @add_to_library.
  ///
  /// In en, this message translates to:
  /// **'Add to library'**
  String get add_to_library;

  /// No description provided for @remove_from_library_msg.
  ///
  /// In en, this message translates to:
  /// **'Take it out of the library? What you read and downloaded stays.'**
  String get remove_from_library_msg;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @ongoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get ongoing;

  /// No description provided for @on_hiatus.
  ///
  /// In en, this message translates to:
  /// **'On hiatus'**
  String get on_hiatus;

  /// No description provided for @canceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get canceled;

  /// No description provided for @publishing_finished.
  ///
  /// In en, this message translates to:
  /// **'Publishing finished'**
  String get publishing_finished;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @error_with_message.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error_with_message(Object error);

  /// No description provided for @no_pages_available.
  ///
  /// In en, this message translates to:
  /// **'Error: no pages available'**
  String get no_pages_available;

  /// No description provided for @set_categories.
  ///
  /// In en, this message translates to:
  /// **'Set categories'**
  String get set_categories;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @in_library.
  ///
  /// In en, this message translates to:
  /// **'In library'**
  String get in_library;

  /// No description provided for @filter_scanlator_groups.
  ///
  /// In en, this message translates to:
  /// **'Filter scanlator groups'**
  String get filter_scanlator_groups;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @by_chapter_number.
  ///
  /// In en, this message translates to:
  /// **'By chapter number'**
  String get by_chapter_number;

  /// No description provided for @by_episode_number.
  ///
  /// In en, this message translates to:
  /// **'By episode number'**
  String get by_episode_number;

  /// No description provided for @by_upload_date.
  ///
  /// In en, this message translates to:
  /// **'By upload date'**
  String get by_upload_date;

  /// No description provided for @source_title.
  ///
  /// In en, this message translates to:
  /// **'Source title'**
  String get source_title;

  /// No description provided for @create_extension.
  ///
  /// In en, this message translates to:
  /// **'Create extension'**
  String get create_extension;

  /// No description provided for @developer_mode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get developer_mode;

  /// No description provided for @developer_mode_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show extension developer tools (create extension, edit code)'**
  String get developer_mode_subtitle;

  /// No description provided for @choose_extension_language.
  ///
  /// In en, this message translates to:
  /// **'Choose extension language'**
  String get choose_extension_language;

  /// No description provided for @lang.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get lang;

  /// No description provided for @base_url.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get base_url;

  /// No description provided for @api_url_optional.
  ///
  /// In en, this message translates to:
  /// **'API URL (optional)'**
  String get api_url_optional;

  /// No description provided for @icon_url.
  ///
  /// In en, this message translates to:
  /// **'Icon URL'**
  String get icon_url;

  /// No description provided for @source_icon_url.
  ///
  /// In en, this message translates to:
  /// **'Source icon URL'**
  String get source_icon_url;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @extension_name_example.
  ///
  /// In en, this message translates to:
  /// **'ex: myAnime'**
  String get extension_name_example;

  /// No description provided for @language_code_example.
  ///
  /// In en, this message translates to:
  /// **'ex: en'**
  String get language_code_example;

  /// No description provided for @base_url_example.
  ///
  /// In en, this message translates to:
  /// **'ex: https://example.com'**
  String get base_url_example;

  /// No description provided for @api_url_example.
  ///
  /// In en, this message translates to:
  /// **'ex: https://api.example.com'**
  String get api_url_example;

  /// No description provided for @extension_notes_example.
  ///
  /// In en, this message translates to:
  /// **'ex: this extension requires login'**
  String get extension_notes_example;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @source_type_single.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get source_type_single;

  /// No description provided for @source_type_multi.
  ///
  /// In en, this message translates to:
  /// **'Multi'**
  String get source_type_multi;

  /// No description provided for @source_type_torrent.
  ///
  /// In en, this message translates to:
  /// **'Torrent'**
  String get source_type_torrent;

  /// No description provided for @source_language_dart.
  ///
  /// In en, this message translates to:
  /// **'Dart'**
  String get source_language_dart;

  /// No description provided for @source_language_javascript.
  ///
  /// In en, this message translates to:
  /// **'JavaScript'**
  String get source_language_javascript;

  /// No description provided for @source_language_lnreader_compiled_js.
  ///
  /// In en, this message translates to:
  /// **'LNReader compiled JS'**
  String get source_language_lnreader_compiled_js;

  /// No description provided for @source_created_successfully.
  ///
  /// In en, this message translates to:
  /// **'Source created successfully'**
  String get source_created_successfully;

  /// No description provided for @source_updated_successfully.
  ///
  /// In en, this message translates to:
  /// **'Source updated successfully'**
  String get source_updated_successfully;

  /// No description provided for @source_already_exists.
  ///
  /// In en, this message translates to:
  /// **'Source already exists'**
  String get source_already_exists;

  /// No description provided for @error_when_creating_source.
  ///
  /// In en, this message translates to:
  /// **'Error when creating source'**
  String get error_when_creating_source;

  /// No description provided for @error_when_updating_source.
  ///
  /// In en, this message translates to:
  /// **'Error when updating source'**
  String get error_when_updating_source;

  /// No description provided for @cookies_deleted.
  ///
  /// In en, this message translates to:
  /// **'Cookies deleted!'**
  String get cookies_deleted;

  /// No description provided for @delete_all_cookies.
  ///
  /// In en, this message translates to:
  /// **'Delete all cookies'**
  String get delete_all_cookies;

  /// No description provided for @chapter_number.
  ///
  /// In en, this message translates to:
  /// **'Chapter number'**
  String get chapter_number;

  /// No description provided for @episode_number.
  ///
  /// In en, this message translates to:
  /// **'Episode number'**
  String get episode_number;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @n_chapters.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 chapter} other{{n} chapters}}'**
  String n_chapters(num n);

  /// No description provided for @missing_chapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Missing 1 chapter} other{Missing {count} chapters}}'**
  String missing_chapters(num count);

  /// No description provided for @no_description.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get no_description;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @watch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watch;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @open_in_browser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get open_in_browser;

  /// No description provided for @clear_cookie.
  ///
  /// In en, this message translates to:
  /// **'Clear cookie'**
  String get clear_cookie;

  /// No description provided for @show_page_number.
  ///
  /// In en, this message translates to:
  /// **'Show page number'**
  String get show_page_number;

  /// No description provided for @from_library.
  ///
  /// In en, this message translates to:
  /// **'From library'**
  String get from_library;

  /// No description provided for @downloaded_chapter.
  ///
  /// In en, this message translates to:
  /// **'Downloaded chapter'**
  String get downloaded_chapter;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String page(Object page);

  /// No description provided for @global_search.
  ///
  /// In en, this message translates to:
  /// **'Global search'**
  String get global_search;

  /// No description provided for @color_blend_level.
  ///
  /// In en, this message translates to:
  /// **'Color blend level'**
  String get color_blend_level;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current {char}'**
  String current(Object char);

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished {char}'**
  String finished(Object char);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next {char}'**
  String next(Object char);

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous {char}'**
  String previous(Object char);

  /// No description provided for @no_result.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get no_result;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @start_downloading.
  ///
  /// In en, this message translates to:
  /// **'Start downloading now'**
  String get start_downloading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @download_failed_for.
  ///
  /// In en, this message translates to:
  /// **'Could not download {chapter}: {reason}'**
  String download_failed_for(String chapter, String reason);

  /// No description provided for @waiting_for_wifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi'**
  String get waiting_for_wifi;

  /// No description provided for @waiting_for_network.
  ///
  /// In en, this message translates to:
  /// **'Waiting for network'**
  String get waiting_for_network;

  /// No description provided for @downloads_wait_for_network.
  ///
  /// In en, this message translates to:
  /// **'No connection. Downloads continue when it returns.'**
  String get downloads_wait_for_network;

  /// No description provided for @download_no_video.
  ///
  /// In en, this message translates to:
  /// **'The source returned no downloadable video'**
  String get download_no_video;

  /// No description provided for @download_source_timeout.
  ///
  /// In en, this message translates to:
  /// **'The source didn\'t answer in time'**
  String get download_source_timeout;

  /// No description provided for @cancel_all_downloads.
  ///
  /// In en, this message translates to:
  /// **'Cancel all downloads'**
  String get cancel_all_downloads;

  /// No description provided for @cancel_all_downloads_msg.
  ///
  /// In en, this message translates to:
  /// **'Cancel every download in the queue? What they saved so far is deleted.'**
  String get cancel_all_downloads_msg;

  /// No description provided for @clear_failed_downloads.
  ///
  /// In en, this message translates to:
  /// **'Clear failed'**
  String get clear_failed_downloads;

  /// No description provided for @clear_failed_downloads_msg.
  ///
  /// In en, this message translates to:
  /// **'Remove the failed downloads from the queue?'**
  String get clear_failed_downloads_msg;

  /// No description provided for @update_check_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates: {reason}'**
  String update_check_failed(String reason);

  /// No description provided for @retry_failed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed'**
  String get retry_failed;

  /// No description provided for @backup_created.
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get backup_created;

  /// No description provided for @backup_failed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {reason}'**
  String backup_failed(String reason);

  /// No description provided for @backup_unrecognized.
  ///
  /// In en, this message translates to:
  /// **'This file is not a backup the app can restore.'**
  String get backup_unrecognized;

  /// No description provided for @restore_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore: {reason}'**
  String restore_failed(String reason);

  /// No description provided for @restore_sync_push_failed.
  ///
  /// In en, this message translates to:
  /// **'Backup restored, but not sent to your sync server ({reason}). The server keeps the old data until the next sync succeeds.'**
  String restore_sync_push_failed(String reason);

  /// No description provided for @sync_sign_in_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in'**
  String get sync_sign_in_failed;

  /// No description provided for @sync_sign_in_failed_reason.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in: {reason}'**
  String sync_sign_in_failed_reason(String reason);

  /// No description provided for @add_chapters.
  ///
  /// In en, this message translates to:
  /// **'Add chapters'**
  String get add_chapters;

  /// No description provided for @delete_chapters.
  ///
  /// In en, this message translates to:
  /// **'Delete from the library?'**
  String get delete_chapters;

  /// No description provided for @local_chapters_files_stay.
  ///
  /// In en, this message translates to:
  /// **'The files themselves will not be deleted, so a rescan can bring them back.'**
  String get local_chapters_files_stay;

  /// No description provided for @default0.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get default0;

  /// No description provided for @total_chapters.
  ///
  /// In en, this message translates to:
  /// **'Total chapters'**
  String get total_chapters;

  /// No description provided for @total_episodes.
  ///
  /// In en, this message translates to:
  /// **'Total episodes'**
  String get total_episodes;

  /// No description provided for @import_local_file.
  ///
  /// In en, this message translates to:
  /// **'Import Local file'**
  String get import_local_file;

  /// No description provided for @import_files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get import_files;

  /// No description provided for @split_epub_chapters.
  ///
  /// In en, this message translates to:
  /// **'Split into chapters'**
  String get split_epub_chapters;

  /// No description provided for @split_epub_chapters_description.
  ///
  /// In en, this message translates to:
  /// **'Import each EPUB chapter as a separate entry'**
  String get split_epub_chapters_description;

  /// No description provided for @dont_split_epub_chapters.
  ///
  /// In en, this message translates to:
  /// **'Don\'t split'**
  String get dont_split_epub_chapters;

  /// No description provided for @nothing_read_recently.
  ///
  /// In en, this message translates to:
  /// **'Nothing read recently'**
  String get nothing_read_recently;

  /// No description provided for @nothing_watched_recently.
  ///
  /// In en, this message translates to:
  /// **'Nothing watched recently'**
  String get nothing_watched_recently;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @not_started.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get not_started;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @start_date.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get start_date;

  /// No description provided for @finish_date.
  ///
  /// In en, this message translates to:
  /// **'Finish date'**
  String get finish_date;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @on_hold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get on_hold;

  /// No description provided for @dropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get dropped;

  /// No description provided for @plan_to_read.
  ///
  /// In en, this message translates to:
  /// **'Plan to read'**
  String get plan_to_read;

  /// No description provided for @re_reading.
  ///
  /// In en, this message translates to:
  /// **'Rereading'**
  String get re_reading;

  /// No description provided for @chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chapters;

  /// No description provided for @add_tracker.
  ///
  /// In en, this message translates to:
  /// **'Add tracking'**
  String get add_tracker;

  /// No description provided for @one_tracker.
  ///
  /// In en, this message translates to:
  /// **'1 tracker'**
  String get one_tracker;

  /// No description provided for @n_tracker.
  ///
  /// In en, this message translates to:
  /// **'{n} trackers'**
  String n_tracker(Object n);

  /// No description provided for @tracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get tracking;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncing;

  /// No description provided for @sync_logged.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get sync_logged;

  /// No description provided for @syncing_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your progress across your devices through a self-hosted server.'**
  String get syncing_subtitle;

  /// No description provided for @last_sync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get last_sync;

  /// No description provided for @sync_login_browser.
  ///
  /// In en, this message translates to:
  /// **'Log in with browser'**
  String get sync_login_browser;

  /// No description provided for @sync_server.
  ///
  /// In en, this message translates to:
  /// **'Sync server address'**
  String get sync_server;

  /// No description provided for @sync_starting.
  ///
  /// In en, this message translates to:
  /// **'Starting sync...'**
  String get sync_starting;

  /// No description provided for @sync_finished.
  ///
  /// In en, this message translates to:
  /// **'Sync finished'**
  String get sync_finished;

  /// No description provided for @sync_failed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get sync_failed;

  /// No description provided for @sync_restore_in_progress.
  ///
  /// In en, this message translates to:
  /// **'Sync skipped — restore in progress'**
  String get sync_restore_in_progress;

  /// No description provided for @sync_progress_percent.
  ///
  /// In en, this message translates to:
  /// **'Syncing… {percent}%'**
  String sync_progress_percent(Object percent);

  /// No description provided for @sync_progress_indeterminate.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get sync_progress_indeterminate;

  /// No description provided for @sync_button_sync.
  ///
  /// In en, this message translates to:
  /// **'Sync progress'**
  String get sync_button_sync;

  /// No description provided for @sync_button_upload.
  ///
  /// In en, this message translates to:
  /// **'Upload only'**
  String get sync_button_upload;

  /// No description provided for @sync_button_upload_info.
  ///
  /// In en, this message translates to:
  /// **'This device\'s data will overwrite the server\'s for anything it also has. Nothing on the server gets deleted.'**
  String get sync_button_upload_info;

  /// No description provided for @sync_button_download.
  ///
  /// In en, this message translates to:
  /// **'Download only'**
  String get sync_button_download;

  /// No description provided for @sync_button_download_info.
  ///
  /// In en, this message translates to:
  /// **'Pulls in everything from the server. Nothing on this device gets deleted.'**
  String get sync_button_download_info;

  /// No description provided for @sync_status_not_configured.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get sync_status_not_configured;

  /// No description provided for @sync_status_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking connection...'**
  String get sync_status_checking;

  /// No description provided for @sync_status_connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get sync_status_connected;

  /// No description provided for @sync_status_unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired, please log in again'**
  String get sync_status_unauthorized;

  /// No description provided for @sync_status_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach server'**
  String get sync_status_unreachable;

  /// No description provided for @sync_section_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sync_section_general;

  /// No description provided for @sync_on.
  ///
  /// In en, this message translates to:
  /// **'Enable sync'**
  String get sync_on;

  /// No description provided for @sync_auto.
  ///
  /// In en, this message translates to:
  /// **'Auto sync'**
  String get sync_auto;

  /// No description provided for @sync_auto_warning.
  ///
  /// In en, this message translates to:
  /// **'Auto Sync is currently an experimental feature!'**
  String get sync_auto_warning;

  /// No description provided for @sync_auto_off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sync_auto_off;

  /// No description provided for @sync_auto_5_minutes.
  ///
  /// In en, this message translates to:
  /// **'Every 5 minutes'**
  String get sync_auto_5_minutes;

  /// No description provided for @sync_auto_10_minutes.
  ///
  /// In en, this message translates to:
  /// **'Every 10 minutes'**
  String get sync_auto_10_minutes;

  /// No description provided for @sync_auto_30_minutes.
  ///
  /// In en, this message translates to:
  /// **'Every 30 minutes'**
  String get sync_auto_30_minutes;

  /// No description provided for @sync_auto_1_hour.
  ///
  /// In en, this message translates to:
  /// **'Every 1 hour'**
  String get sync_auto_1_hour;

  /// No description provided for @sync_auto_3_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 3 hours'**
  String get sync_auto_3_hours;

  /// No description provided for @sync_auto_6_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 6 hours'**
  String get sync_auto_6_hours;

  /// No description provided for @sync_auto_12_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 12 hours'**
  String get sync_auto_12_hours;

  /// No description provided for @dialog_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get dialog_confirm;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @reorder_navigation.
  ///
  /// In en, this message translates to:
  /// **'Customize navigation'**
  String get reorder_navigation;

  /// No description provided for @reorder_navigation_description.
  ///
  /// In en, this message translates to:
  /// **'Reorder and toggle each navigation to your needs.'**
  String get reorder_navigation_description;

  /// No description provided for @floating_navigation_bar.
  ///
  /// In en, this message translates to:
  /// **'Floating navigation bar'**
  String get floating_navigation_bar;

  /// No description provided for @floating_navigation_bar_description.
  ///
  /// In en, this message translates to:
  /// **'Use a floating capsule instead of the standard attached navigation bar.'**
  String get floating_navigation_bar_description;

  /// No description provided for @show_updates_badge.
  ///
  /// In en, this message translates to:
  /// **'Show badge on Updates icon'**
  String get show_updates_badge;

  /// No description provided for @show_updates_badge_description.
  ///
  /// In en, this message translates to:
  /// **'Count the chapters found since you last opened Updates.'**
  String get show_updates_badge_description;

  /// No description provided for @full_screen_player.
  ///
  /// In en, this message translates to:
  /// **'Use fullscreen'**
  String get full_screen_player;

  /// No description provided for @full_screen_player_info.
  ///
  /// In en, this message translates to:
  /// **'Automatically use fullscreen when playing a video.'**
  String get full_screen_player_info;

  /// No description provided for @episode_progress.
  ///
  /// In en, this message translates to:
  /// **'Progress: {n}'**
  String episode_progress(Object n);

  /// No description provided for @n_episodes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1 {1 episode} other {{n} episodes}}'**
  String n_episodes(int n);

  /// No description provided for @missing_episodes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Missing 1 episode} other{Missing {count} episodes}}'**
  String missing_episodes(num count);

  /// No description provided for @manga_sources.
  ///
  /// In en, this message translates to:
  /// **'Manga sources'**
  String get manga_sources;

  /// No description provided for @anime_sources.
  ///
  /// In en, this message translates to:
  /// **'Anime sources'**
  String get anime_sources;

  /// No description provided for @novel_sources.
  ///
  /// In en, this message translates to:
  /// **'Novel sources'**
  String get novel_sources;

  /// No description provided for @anime_extensions.
  ///
  /// In en, this message translates to:
  /// **'Anime extensions'**
  String get anime_extensions;

  /// No description provided for @manga_extensions.
  ///
  /// In en, this message translates to:
  /// **'Manga extensions'**
  String get manga_extensions;

  /// No description provided for @novel_extensions.
  ///
  /// In en, this message translates to:
  /// **'Novel extensions'**
  String get novel_extensions;

  /// No description provided for @extension_settings.
  ///
  /// In en, this message translates to:
  /// **'Extension settings'**
  String get extension_settings;

  /// No description provided for @anime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get anime;

  /// No description provided for @manga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get manga;

  /// No description provided for @novel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get novel;

  /// No description provided for @library_no_category_exist.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any categories yet'**
  String get library_no_category_exist;

  /// No description provided for @watching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get watching;

  /// No description provided for @plan_to_watch.
  ///
  /// In en, this message translates to:
  /// **'Plan to watch'**
  String get plan_to_watch;

  /// No description provided for @re_watching.
  ///
  /// In en, this message translates to:
  /// **'Rewatching'**
  String get re_watching;

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @new_update_available.
  ///
  /// In en, this message translates to:
  /// **'New update available'**
  String get new_update_available;

  /// No description provided for @searching_for_updates.
  ///
  /// In en, this message translates to:
  /// **'Searching for updates...'**
  String get searching_for_updates;

  /// No description provided for @no_new_updates_available.
  ///
  /// In en, this message translates to:
  /// **'No new updates available'**
  String get no_new_updates_available;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @uninstall_extension.
  ///
  /// In en, this message translates to:
  /// **'Uninstall {ext} extension?'**
  String uninstall_extension(Object ext);

  /// No description provided for @double_tap_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to search all {type}'**
  String double_tap_search_hint(Object type);

  /// No description provided for @show_nav_double_tap_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Show double-tap search hint'**
  String get show_nav_double_tap_tooltip;

  /// No description provided for @show_nav_double_tap_tooltip_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show a tooltip on the Manga/Anime/Novel nav destinations explaining that double-tapping opens Global Search.'**
  String get show_nav_double_tap_tooltip_subtitle;

  /// No description provided for @already_in_library.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is already in your library via {source}.'**
  String already_in_library(Object source, Object title);

  /// No description provided for @add_anyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get add_anyway;

  /// No description provided for @extension_detail.
  ///
  /// In en, this message translates to:
  /// **'Extension details'**
  String get extension_detail;

  /// No description provided for @scale_type.
  ///
  /// In en, this message translates to:
  /// **'Scale type'**
  String get scale_type;

  /// No description provided for @scale_type_fit_screen.
  ///
  /// In en, this message translates to:
  /// **'Fit screen'**
  String get scale_type_fit_screen;

  /// No description provided for @scale_type_stretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get scale_type_stretch;

  /// No description provided for @scale_type_fit_width.
  ///
  /// In en, this message translates to:
  /// **'Fit width'**
  String get scale_type_fit_width;

  /// No description provided for @scale_type_fit_height.
  ///
  /// In en, this message translates to:
  /// **'Fit height'**
  String get scale_type_fit_height;

  /// No description provided for @scale_type_original_size.
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get scale_type_original_size;

  /// No description provided for @scale_type_smart_fit.
  ///
  /// In en, this message translates to:
  /// **'Smart fit'**
  String get scale_type_smart_fit;

  /// No description provided for @page_preload_amount.
  ///
  /// In en, this message translates to:
  /// **'Page preload amount'**
  String get page_preload_amount;

  /// No description provided for @page_preload_amount_subtitle.
  ///
  /// In en, this message translates to:
  /// **'The amount of pages to preload when reading. Higher values will result in a smoother reading experience, at the cost of higher cache and network usage.'**
  String get page_preload_amount_subtitle;

  /// No description provided for @image_loading_error.
  ///
  /// In en, this message translates to:
  /// **'This image couldn\'t be loaded'**
  String get image_loading_error;

  /// No description provided for @add_episodes.
  ///
  /// In en, this message translates to:
  /// **'Add episodes'**
  String get add_episodes;

  /// No description provided for @video_quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get video_quality;

  /// No description provided for @video_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get video_subtitle;

  /// No description provided for @check_for_extension_updates.
  ///
  /// In en, this message translates to:
  /// **'Check for extension updates'**
  String get check_for_extension_updates;

  /// No description provided for @auto_extensions_updates.
  ///
  /// In en, this message translates to:
  /// **'Auto extension updates'**
  String get auto_extensions_updates;

  /// No description provided for @auto_extensions_updates_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Will automatically update the extension when a new version is available.'**
  String get auto_extensions_updates_subtitle;

  /// No description provided for @check_for_app_updates.
  ///
  /// In en, this message translates to:
  /// **'Check for app updates on startup'**
  String get check_for_app_updates;

  /// No description provided for @reading_mode.
  ///
  /// In en, this message translates to:
  /// **'Reading mode'**
  String get reading_mode;

  /// No description provided for @custom_filter.
  ///
  /// In en, this message translates to:
  /// **'Custom filter'**
  String get custom_filter;

  /// No description provided for @background_color.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get background_color;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @grey.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get grey;

  /// No description provided for @automaic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automaic;

  /// No description provided for @load_more.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get load_more;

  /// No description provided for @cancel_all_for_this_series.
  ///
  /// In en, this message translates to:
  /// **'Cancel all for this series'**
  String get cancel_all_for_this_series;

  /// No description provided for @move_to_top.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get move_to_top;

  /// No description provided for @move_series_to_top.
  ///
  /// In en, this message translates to:
  /// **'Move series to top'**
  String get move_series_to_top;

  /// No description provided for @move_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Move to bottom'**
  String get move_to_bottom;

  /// No description provided for @move_series_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Move series to bottom'**
  String get move_series_to_bottom;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @login_into.
  ///
  /// In en, this message translates to:
  /// **'Log in to {tracker}'**
  String login_into(Object tracker);

  /// No description provided for @email_adress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get email_adress;

  /// No description provided for @wrong_email_or_password.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get wrong_email_or_password;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @log_out_from.
  ///
  /// In en, this message translates to:
  /// **'Log out from {tracker}?'**
  String log_out_from(Object tracker);

  /// No description provided for @log_out.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get log_out;

  /// No description provided for @update_pending.
  ///
  /// In en, this message translates to:
  /// **'Update pending'**
  String get update_pending;

  /// No description provided for @update_all.
  ///
  /// In en, this message translates to:
  /// **'Update all'**
  String get update_all;

  /// No description provided for @backup_and_restore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backup_and_restore;

  /// No description provided for @create_backup.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get create_backup;

  /// No description provided for @restore_backup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restore_backup;

  /// No description provided for @encrypt_backups.
  ///
  /// In en, this message translates to:
  /// **'Encrypt backups'**
  String get encrypt_backups;

  /// No description provided for @encrypt_backups_info.
  ///
  /// In en, this message translates to:
  /// **'Password-protect backup files using AES encryption'**
  String get encrypt_backups_info;

  /// No description provided for @no_secure_storage.
  ///
  /// In en, this message translates to:
  /// **'No secure storage found'**
  String get no_secure_storage;

  /// No description provided for @no_keyring_warning.
  ///
  /// In en, this message translates to:
  /// **'This system doesn\'t have a keyring service available (e.g. gnome-keyring or kwallet on Linux), so the password can\'t be stored securely.\n\nStore it unencrypted in the local app database instead? Anyone with access to this device\'s app data would be able to read it.'**
  String get no_keyring_warning;

  /// No description provided for @enter_backup_password.
  ///
  /// In en, this message translates to:
  /// **'Enter backup password'**
  String get enter_backup_password;

  /// No description provided for @incorrect_password_try_again.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password, try again.'**
  String get incorrect_password_try_again;

  /// No description provided for @set_backup_password.
  ///
  /// In en, this message translates to:
  /// **'Set backup password'**
  String get set_backup_password;

  /// No description provided for @confirm_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirm_password;

  /// No description provided for @passwords_do_not_match.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwords_do_not_match;

  /// No description provided for @password_required_to_restore.
  ///
  /// In en, this message translates to:
  /// **'A password is required to restore this backup.'**
  String get password_required_to_restore;

  /// No description provided for @backup_frequency.
  ///
  /// In en, this message translates to:
  /// **'Backup frequency'**
  String get backup_frequency;

  /// No description provided for @backup_location.
  ///
  /// In en, this message translates to:
  /// **'Backup location'**
  String get backup_location;

  /// No description provided for @backup_and_restore_warning_info.
  ///
  /// In en, this message translates to:
  /// **'You should keep copies of backups in other places as well'**
  String get backup_and_restore_warning_info;

  /// No description provided for @library_entries.
  ///
  /// In en, this message translates to:
  /// **'Library entries'**
  String get library_entries;

  /// No description provided for @chapters_and_episode.
  ///
  /// In en, this message translates to:
  /// **'Chapters and episodes'**
  String get chapters_and_episode;

  /// No description provided for @every_6_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 6 hours'**
  String get every_6_hours;

  /// No description provided for @every_12_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 12 hours'**
  String get every_12_hours;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @every_2_days.
  ///
  /// In en, this message translates to:
  /// **'Every 2 days'**
  String get every_2_days;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @restore_backup_warning_title.
  ///
  /// In en, this message translates to:
  /// **'Restoring a backup will overwrite all existing data.\n\nContinue restoring?'**
  String get restore_backup_warning_title;

  /// No description provided for @restore_sync_question_title.
  ///
  /// In en, this message translates to:
  /// **'Sync this restore?'**
  String get restore_sync_question_title;

  /// No description provided for @restore_sync_question_message_replace.
  ///
  /// In en, this message translates to:
  /// **'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.'**
  String get restore_sync_question_message_replace;

  /// No description provided for @restore_sync_question_message_merge.
  ///
  /// In en, this message translates to:
  /// **'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.'**
  String get restore_sync_question_message_merge;

  /// No description provided for @restore_sync_question_skip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get restore_sync_question_skip;

  /// No description provided for @restore_sync_question_confirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, sync'**
  String get restore_sync_question_confirm;

  /// No description provided for @restore_sync_disabled_question_title.
  ///
  /// In en, this message translates to:
  /// **'Sync is currently disabled'**
  String get restore_sync_disabled_question_title;

  /// No description provided for @restore_sync_disabled_question_message.
  ///
  /// In en, this message translates to:
  /// **'Sync is turned off. Turn it back on and upload this restored data to your server?'**
  String get restore_sync_disabled_question_message;

  /// No description provided for @restore_sync_question_reenable.
  ///
  /// In en, this message translates to:
  /// **'Yes, re-enable and sync'**
  String get restore_sync_question_reenable;

  /// No description provided for @restore_sync_question_keep_disabled.
  ///
  /// In en, this message translates to:
  /// **'Keep it disabled'**
  String get restore_sync_question_keep_disabled;

  /// No description provided for @restore_sync_uploading.
  ///
  /// In en, this message translates to:
  /// **'Syncing restored data to server…'**
  String get restore_sync_uploading;

  /// No description provided for @restore_sync_upload_success.
  ///
  /// In en, this message translates to:
  /// **'Restored data synced to server'**
  String get restore_sync_upload_success;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @tracking_warning_info.
  ///
  /// In en, this message translates to:
  /// **'One-way sync to update the chapter progress in tracking services. Set up tracking for individual entries from their tracking button.'**
  String get tracking_warning_info;

  /// No description provided for @use_page_tap_zones.
  ///
  /// In en, this message translates to:
  /// **'Use page tap zones'**
  String get use_page_tap_zones;

  /// No description provided for @manage_trackers.
  ///
  /// In en, this message translates to:
  /// **'Manage trackers'**
  String get manage_trackers;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @backups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backups;

  /// No description provided for @by_scanlator.
  ///
  /// In en, this message translates to:
  /// **'By scanlator'**
  String get by_scanlator;

  /// No description provided for @by_name.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get by_name;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installed;

  /// No description provided for @auto_scroll.
  ///
  /// In en, this message translates to:
  /// **'Auto scroll'**
  String get auto_scroll;

  /// No description provided for @auto_scroll_continuous_only.
  ///
  /// In en, this message translates to:
  /// **'Only while reading in continuous mode'**
  String get auto_scroll_continuous_only;

  /// No description provided for @chapter_load_offline_hint.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the source. Downloaded chapters can be read offline.'**
  String get chapter_load_offline_hint;

  /// No description provided for @video_audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get video_audio;

  /// No description provided for @video_audio_info.
  ///
  /// In en, this message translates to:
  /// **'Preferred languages, pitch correction, audio channels'**
  String get video_audio_info;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @markEpisodeAsSeenSetting.
  ///
  /// In en, this message translates to:
  /// **'At what point to mark the episode as seen'**
  String get markEpisodeAsSeenSetting;

  /// No description provided for @mark_duplicate_chapters_read.
  ///
  /// In en, this message translates to:
  /// **'Mark duplicate chapter numbers as read'**
  String get mark_duplicate_chapters_read;

  /// No description provided for @skip_read_chapters.
  ///
  /// In en, this message translates to:
  /// **'Skip read chapters'**
  String get skip_read_chapters;

  /// No description provided for @skip_read_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Next and previous chapter go past the ones already read.'**
  String get skip_read_chapters_subtitle;

  /// No description provided for @skip_filtered_chapters.
  ///
  /// In en, this message translates to:
  /// **'Skip filtered chapters'**
  String get skip_filtered_chapters;

  /// No description provided for @skip_duplicate_chapters.
  ///
  /// In en, this message translates to:
  /// **'Skip duplicate chapters'**
  String get skip_duplicate_chapters;

  /// No description provided for @skip_duplicate_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Read one copy of each chapter number, from the same scanlator when there is one.'**
  String get skip_duplicate_chapters_subtitle;

  /// No description provided for @default_skip_intro_length.
  ///
  /// In en, this message translates to:
  /// **'Default skip-intro length'**
  String get default_skip_intro_length;

  /// No description provided for @default_playback_speed_length.
  ///
  /// In en, this message translates to:
  /// **'Default playback speed'**
  String get default_playback_speed_length;

  /// No description provided for @updateProgressAfterReading.
  ///
  /// In en, this message translates to:
  /// **'Update progress after reading'**
  String get updateProgressAfterReading;

  /// No description provided for @no_sources_installed.
  ///
  /// In en, this message translates to:
  /// **'No sources installed!'**
  String get no_sources_installed;

  /// No description provided for @show_extensions.
  ///
  /// In en, this message translates to:
  /// **'Show extensions'**
  String get show_extensions;

  /// No description provided for @default_skip_forward_skip_length.
  ///
  /// In en, this message translates to:
  /// **'Double-tap skip length'**
  String get default_skip_forward_skip_length;

  /// No description provided for @enable_auto_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip automatically'**
  String get enable_auto_skip;

  /// No description provided for @aniskip_button_timeout.
  ///
  /// In en, this message translates to:
  /// **'Button timeout'**
  String get aniskip_button_timeout;

  /// No description provided for @skip_opening.
  ///
  /// In en, this message translates to:
  /// **'Skip opening'**
  String get skip_opening;

  /// No description provided for @skip_ending.
  ///
  /// In en, this message translates to:
  /// **'Skip ending'**
  String get skip_ending;

  /// No description provided for @skip_recap.
  ///
  /// In en, this message translates to:
  /// **'Skip recap'**
  String get skip_recap;

  /// No description provided for @openings_endings.
  ///
  /// In en, this message translates to:
  /// **'Openings and endings'**
  String get openings_endings;

  /// No description provided for @enable_auto_skip_info.
  ///
  /// In en, this message translates to:
  /// **'Off shows a Skip button instead.'**
  String get enable_auto_skip_info;

  /// No description provided for @aniskip_info.
  ///
  /// In en, this message translates to:
  /// **'AniSkip has the times of many anime, marked by viewers and found by the show\'s title. Where it has none, the show\'s own times are used: set them while watching, in the player\'s settings.'**
  String get aniskip_info;

  /// No description provided for @aniskip_about.
  ///
  /// In en, this message translates to:
  /// **'Times marked by viewers, for many anime.'**
  String get aniskip_about;

  /// No description provided for @aniskip_searching.
  ///
  /// In en, this message translates to:
  /// **'Looking for this episode…'**
  String get aniskip_searching;

  /// No description provided for @aniskip_no_times.
  ///
  /// In en, this message translates to:
  /// **'No times for this episode'**
  String get aniskip_no_times;

  /// No description provided for @aniskip_no_show.
  ///
  /// In en, this message translates to:
  /// **'Show not found'**
  String get aniskip_no_show;

  /// No description provided for @aniskip_failed.
  ///
  /// In en, this message translates to:
  /// **'AniSkip couldn\'t be reached'**
  String get aniskip_failed;

  /// No description provided for @aniskip_show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get aniskip_show;

  /// No description provided for @own_skip_times.
  ///
  /// In en, this message translates to:
  /// **'This show\'s own times'**
  String get own_skip_times;

  /// No description provided for @own_skip_times_info.
  ///
  /// In en, this message translates to:
  /// **'Used where AniSkip has none.'**
  String get own_skip_times_info;

  /// No description provided for @skip_part_opening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get skip_part_opening;

  /// No description provided for @skip_part_ending.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get skip_part_ending;

  /// No description provided for @skip_part_recap.
  ///
  /// In en, this message translates to:
  /// **'Recap'**
  String get skip_part_recap;

  /// No description provided for @skip_starts_at.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get skip_starts_at;

  /// No description provided for @skip_starts_here.
  ///
  /// In en, this message translates to:
  /// **'Starts here ({time})'**
  String skip_starts_here(String time);

  /// No description provided for @opening_skipped.
  ///
  /// In en, this message translates to:
  /// **'Opening skipped'**
  String get opening_skipped;

  /// No description provided for @ending_skipped.
  ///
  /// In en, this message translates to:
  /// **'Ending skipped'**
  String get ending_skipped;

  /// No description provided for @recap_skipped.
  ///
  /// In en, this message translates to:
  /// **'Recap skipped'**
  String get recap_skipped;

  /// No description provided for @fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get fullscreen;

  /// No description provided for @fullscreen_wayland_info.
  ///
  /// In en, this message translates to:
  /// **'Under Wayland, not applied on opening: switching the window to fullscreen can freeze the app (a Flutter bug).'**
  String get fullscreen_wayland_info;

  /// No description provided for @update_library.
  ///
  /// In en, this message translates to:
  /// **'Update library'**
  String get update_library;

  /// No description provided for @update_category.
  ///
  /// In en, this message translates to:
  /// **'Update category'**
  String get update_category;

  /// No description provided for @updating_library.
  ///
  /// In en, this message translates to:
  /// **'Updating {cur} / {max}{failed, plural, =0{} other{ · {failed} failed}}'**
  String updating_library(Object cur, num failed, Object max);

  /// No description provided for @library_update_running.
  ///
  /// In en, this message translates to:
  /// **'A library update is already running'**
  String get library_update_running;

  /// No description provided for @next_chapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get next_chapter;

  /// No description provided for @next_5_chapters.
  ///
  /// In en, this message translates to:
  /// **'Next 5 chapters'**
  String get next_5_chapters;

  /// No description provided for @next_10_chapters.
  ///
  /// In en, this message translates to:
  /// **'Next 10 chapters'**
  String get next_10_chapters;

  /// No description provided for @next_25_chapters.
  ///
  /// In en, this message translates to:
  /// **'Next 25 chapters'**
  String get next_25_chapters;

  /// No description provided for @all_chapters.
  ///
  /// In en, this message translates to:
  /// **'All chapters'**
  String get all_chapters;

  /// No description provided for @next_episode.
  ///
  /// In en, this message translates to:
  /// **'Next episode'**
  String get next_episode;

  /// No description provided for @next_5_episodes.
  ///
  /// In en, this message translates to:
  /// **'Next 5 episodes'**
  String get next_5_episodes;

  /// No description provided for @next_10_episodes.
  ///
  /// In en, this message translates to:
  /// **'Next 10 episodes'**
  String get next_10_episodes;

  /// No description provided for @next_25_episodes.
  ///
  /// In en, this message translates to:
  /// **'Next 25 episodes'**
  String get next_25_episodes;

  /// No description provided for @all_episodes.
  ///
  /// In en, this message translates to:
  /// **'All episodes'**
  String get all_episodes;

  /// No description provided for @cover_saved.
  ///
  /// In en, this message translates to:
  /// **'Cover saved'**
  String get cover_saved;

  /// No description provided for @cover_save_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the cover'**
  String get cover_save_failed;

  /// No description provided for @cover_share_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the cover'**
  String get cover_share_failed;

  /// No description provided for @set_as_cover.
  ///
  /// In en, this message translates to:
  /// **'Set as cover'**
  String get set_as_cover;

  /// No description provided for @use_this_as_cover_art.
  ///
  /// In en, this message translates to:
  /// **'Use this as cover art?'**
  String get use_this_as_cover_art;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @picture_saved.
  ///
  /// In en, this message translates to:
  /// **'Picture saved'**
  String get picture_saved;

  /// No description provided for @picture_saved_to_photos.
  ///
  /// In en, this message translates to:
  /// **'Picture saved to Photos'**
  String get picture_saved_to_photos;

  /// No description provided for @cover_updated.
  ///
  /// In en, this message translates to:
  /// **'Cover updated'**
  String get cover_updated;

  /// No description provided for @cover_removed.
  ///
  /// In en, this message translates to:
  /// **'Cover removed'**
  String get cover_removed;

  /// No description provided for @cover_too_large.
  ///
  /// In en, this message translates to:
  /// **'The cover image is larger than 5 MB ({size} MB), so it was skipped.'**
  String cover_too_large(String size);

  /// No description provided for @tv_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tv_all;

  /// No description provided for @tv_category_hidden.
  ///
  /// In en, this message translates to:
  /// **'Hid “{name}” · hold OK on “All” to unhide'**
  String tv_category_hidden(Object name);

  /// No description provided for @tv_no_hidden_categories.
  ///
  /// In en, this message translates to:
  /// **'No hidden categories'**
  String get tv_no_hidden_categories;

  /// No description provided for @include_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Include subtitles'**
  String get include_subtitles;

  /// No description provided for @blend_mode_default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get blend_mode_default;

  /// No description provided for @blend_mode_multiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get blend_mode_multiply;

  /// No description provided for @blend_mode_screen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get blend_mode_screen;

  /// No description provided for @blend_mode_overlay.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get blend_mode_overlay;

  /// No description provided for @blend_mode_colorDodge.
  ///
  /// In en, this message translates to:
  /// **'ColorDodge'**
  String get blend_mode_colorDodge;

  /// No description provided for @blend_mode_lighten.
  ///
  /// In en, this message translates to:
  /// **'Lighten'**
  String get blend_mode_lighten;

  /// No description provided for @blend_mode_colorBurn.
  ///
  /// In en, this message translates to:
  /// **'ColorBurn'**
  String get blend_mode_colorBurn;

  /// No description provided for @blend_mode_darken.
  ///
  /// In en, this message translates to:
  /// **'Darken'**
  String get blend_mode_darken;

  /// No description provided for @blend_mode_difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get blend_mode_difference;

  /// No description provided for @blend_mode_saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get blend_mode_saturation;

  /// No description provided for @blend_mode_softLight.
  ///
  /// In en, this message translates to:
  /// **'SoftLight'**
  String get blend_mode_softLight;

  /// No description provided for @blend_mode_plus.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get blend_mode_plus;

  /// No description provided for @blend_mode_exclusion.
  ///
  /// In en, this message translates to:
  /// **'Exclusion'**
  String get blend_mode_exclusion;

  /// No description provided for @custom_color_filter.
  ///
  /// In en, this message translates to:
  /// **'Custom color filter'**
  String get custom_color_filter;

  /// No description provided for @color_filter_blend_mode.
  ///
  /// In en, this message translates to:
  /// **'Color filter blend mode'**
  String get color_filter_blend_mode;

  /// No description provided for @enable_all.
  ///
  /// In en, this message translates to:
  /// **'Enable all'**
  String get enable_all;

  /// No description provided for @disable_all.
  ///
  /// In en, this message translates to:
  /// **'Disable all'**
  String get disable_all;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @font_download_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the font {name}'**
  String font_download_failed(String name);

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @font_size.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get font_size;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @border.
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get border;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @no_subtite_warning_message.
  ///
  /// In en, this message translates to:
  /// **'Has no effect because there aren\'t any subtitle tracks in this video'**
  String get no_subtite_warning_message;

  /// No description provided for @grid_size.
  ///
  /// In en, this message translates to:
  /// **'Grid size'**
  String get grid_size;

  /// No description provided for @n_per_row.
  ///
  /// In en, this message translates to:
  /// **'{n} per row'**
  String n_per_row(Object n);

  /// No description provided for @horizontal_continious.
  ///
  /// In en, this message translates to:
  /// **'Horizontal continuous'**
  String get horizontal_continious;

  /// No description provided for @edit_code.
  ///
  /// In en, this message translates to:
  /// **'Edit code'**
  String get edit_code;

  /// No description provided for @subtitles_on_by_default.
  ///
  /// In en, this message translates to:
  /// **'Turn subtitles on'**
  String get subtitles_on_by_default;

  /// No description provided for @subtitles_on_by_default_info.
  ///
  /// In en, this message translates to:
  /// **'Off, episodes start without subtitles until you pick a track.'**
  String get subtitles_on_by_default_info;

  /// No description provided for @use_libass.
  ///
  /// In en, this message translates to:
  /// **'Styled subtitles (ASS)'**
  String get use_libass;

  /// No description provided for @use_libass_info.
  ///
  /// In en, this message translates to:
  /// **'Draws subtitles with their own fonts, colors and places. Off, all are plain text in your style.'**
  String get use_libass_info;

  /// No description provided for @override_ass_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Use my subtitle style'**
  String get override_ass_subtitles;

  /// No description provided for @override_ass_subtitles_info.
  ///
  /// In en, this message translates to:
  /// **'Applies your size and colors to every subtitle, ASS included. When off, subtitles use their default style'**
  String get override_ass_subtitles_info;

  /// No description provided for @torrent_stream.
  ///
  /// In en, this message translates to:
  /// **'Torrent stream'**
  String get torrent_stream;

  /// No description provided for @add_torrent.
  ///
  /// In en, this message translates to:
  /// **'Add torrent'**
  String get add_torrent;

  /// No description provided for @enter_torrent_hint_text.
  ///
  /// In en, this message translates to:
  /// **'Enter magnet or torrent file URL'**
  String get enter_torrent_hint_text;

  /// No description provided for @torrent_url.
  ///
  /// In en, this message translates to:
  /// **'Torrent URL'**
  String get torrent_url;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @advanced_info.
  ///
  /// In en, this message translates to:
  /// **'mpv config'**
  String get advanced_info;

  /// No description provided for @n_hour_ago.
  ///
  /// In en, this message translates to:
  /// **'{hour} hour ago'**
  String n_hour_ago(Object hour);

  /// No description provided for @n_hours_ago.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String n_hours_ago(Object hours);

  /// No description provided for @n_minute_ago.
  ///
  /// In en, this message translates to:
  /// **'{minute} minute ago'**
  String n_minute_ago(Object minute);

  /// No description provided for @n_minutes_ago.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes ago'**
  String n_minutes_ago(Object minutes);

  /// No description provided for @n_day_ago.
  ///
  /// In en, this message translates to:
  /// **'{day} day ago'**
  String n_day_ago(Object day);

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @library_last_updated.
  ///
  /// In en, this message translates to:
  /// **'Library last updated: {lastUpdated}'**
  String library_last_updated(Object lastUpdated);

  /// No description provided for @data_and_storage.
  ///
  /// In en, this message translates to:
  /// **'Data and storage'**
  String get data_and_storage;

  /// No description provided for @download_location_info.
  ///
  /// In en, this message translates to:
  /// **'Used for chapter downloads'**
  String get download_location_info;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @clear_chapter_and_episode_cache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clear_chapter_and_episode_cache;

  /// No description provided for @cache_cleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cache_cleared;

  /// No description provided for @clear_chapter_or_episode_cache_on_app_launch.
  ///
  /// In en, this message translates to:
  /// **'Clear chapter/episode cache on app launch'**
  String get clear_chapter_or_episode_cache_on_app_launch;

  /// No description provided for @app_settings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get app_settings;

  /// No description provided for @sources_settings.
  ///
  /// In en, this message translates to:
  /// **'Source settings'**
  String get sources_settings;

  /// No description provided for @include_sensitive_settings.
  ///
  /// In en, this message translates to:
  /// **'Include sensitive settings (e.g., tracker login tokens)'**
  String get include_sensitive_settings;

  /// No description provided for @backup_tokens_unencrypted_note.
  ///
  /// In en, this message translates to:
  /// **'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.'**
  String get backup_tokens_unencrypted_note;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @downloads_are_limited_to_wifi.
  ///
  /// In en, this message translates to:
  /// **'Downloads are limited to Wi-Fi only'**
  String get downloads_are_limited_to_wifi;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @manga_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Manga extensions repo'**
  String get manga_extensions_repo;

  /// No description provided for @anime_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Anime extensions repo'**
  String get anime_extensions_repo;

  /// No description provided for @novel_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Novel extensions repo'**
  String get novel_extensions_repo;

  /// No description provided for @android_proxy_server.
  ///
  /// In en, this message translates to:
  /// **'Android Proxy Server (M-Extension-Server)'**
  String get android_proxy_server;

  /// No description provided for @get_sync_server.
  ///
  /// In en, this message translates to:
  /// **'Get Sync Server here'**
  String get get_sync_server;

  /// No description provided for @undefined.
  ///
  /// In en, this message translates to:
  /// **'undefined'**
  String get undefined;

  /// No description provided for @empty_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any repositories yet'**
  String get empty_extensions_repo;

  /// No description provided for @add_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Add repo URL'**
  String get add_extensions_repo;

  /// No description provided for @remove_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Remove repo URL'**
  String get remove_extensions_repo;

  /// No description provided for @manage_manga_repo_urls.
  ///
  /// In en, this message translates to:
  /// **'Manage manga repo URLs'**
  String get manage_manga_repo_urls;

  /// No description provided for @manage_anime_repo_urls.
  ///
  /// In en, this message translates to:
  /// **'Manage anime repo URLs'**
  String get manage_anime_repo_urls;

  /// No description provided for @manage_novel_repo_urls.
  ///
  /// In en, this message translates to:
  /// **'Manage novel repo URLs'**
  String get manage_novel_repo_urls;

  /// No description provided for @url_cannot_be_empty.
  ///
  /// In en, this message translates to:
  /// **'URL cannot be empty'**
  String get url_cannot_be_empty;

  /// No description provided for @repo_url.
  ///
  /// In en, this message translates to:
  /// **'Repo URL'**
  String get repo_url;

  /// No description provided for @invalid_url_format.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL format'**
  String get invalid_url_format;

  /// No description provided for @repo_url_hint.
  ///
  /// In en, this message translates to:
  /// **'A repository index or its site address'**
  String get repo_url_hint;

  /// No description provided for @invalid_repo_source.
  ///
  /// In en, this message translates to:
  /// **'Invalid source - remove it'**
  String get invalid_repo_source;

  /// No description provided for @clear_all_sources.
  ///
  /// In en, this message translates to:
  /// **'Clear all sources'**
  String get clear_all_sources;

  /// No description provided for @clear_all_sources_msg.
  ///
  /// In en, this message translates to:
  /// **'Removes every source, installed extensions included.'**
  String get clear_all_sources_msg;

  /// No description provided for @clear_all_sources_confirm.
  ///
  /// In en, this message translates to:
  /// **'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?'**
  String get clear_all_sources_confirm;

  /// No description provided for @sources_cleared.
  ///
  /// In en, this message translates to:
  /// **'Sources cleared!'**
  String get sources_cleared;

  /// No description provided for @repo_added.
  ///
  /// In en, this message translates to:
  /// **'Source repository added!'**
  String get repo_added;

  /// No description provided for @repo_already_exists.
  ///
  /// In en, this message translates to:
  /// **'Repository already exists!'**
  String get repo_already_exists;

  /// No description provided for @add_repo.
  ///
  /// In en, this message translates to:
  /// **'Add Repository?'**
  String get add_repo;

  /// No description provided for @add_repo_sources_to_add.
  ///
  /// In en, this message translates to:
  /// **'Extension lists that will be added:'**
  String get add_repo_sources_to_add;

  /// No description provided for @add_repo_warning.
  ///
  /// In en, this message translates to:
  /// **'Extensions from these repositories run inside the app. Only add repositories you trust.'**
  String get add_repo_warning;

  /// No description provided for @genre_search_library.
  ///
  /// In en, this message translates to:
  /// **'Search genre in library'**
  String get genre_search_library;

  /// No description provided for @genre_search_source.
  ///
  /// In en, this message translates to:
  /// **'Browse in source'**
  String get genre_search_source;

  /// No description provided for @source_not_added.
  ///
  /// In en, this message translates to:
  /// **'Source is not installed!'**
  String get source_not_added;

  /// No description provided for @chapter_has_no_text.
  ///
  /// In en, this message translates to:
  /// **'This chapter has no text.'**
  String get chapter_has_no_text;

  /// No description provided for @load_own_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Load your own subtitles...'**
  String get load_own_subtitles;

  /// No description provided for @search_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Search subtitles online...'**
  String get search_subtitles;

  /// No description provided for @extension_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes: {notes}'**
  String extension_notes(Object notes);

  /// No description provided for @unsupported_repo.
  ///
  /// In en, this message translates to:
  /// **'This repository is not a supported extension index.'**
  String get unsupported_repo;

  /// No description provided for @adding_repo.
  ///
  /// In en, this message translates to:
  /// **'Adding the repository...'**
  String get adding_repo;

  /// No description provided for @repo_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the repository. Check your connection.'**
  String get repo_unreachable;

  /// No description provided for @end_of_chapter.
  ///
  /// In en, this message translates to:
  /// **'End of chapter'**
  String get end_of_chapter;

  /// No description provided for @chapter_completed.
  ///
  /// In en, this message translates to:
  /// **'Chapter completed'**
  String get chapter_completed;

  /// No description provided for @continue_to_next_chapter.
  ///
  /// In en, this message translates to:
  /// **'Keep going to read the next chapter'**
  String get continue_to_next_chapter;

  /// No description provided for @no_next_chapter.
  ///
  /// In en, this message translates to:
  /// **'No next chapter'**
  String get no_next_chapter;

  /// No description provided for @nothing_to_resume.
  ///
  /// In en, this message translates to:
  /// **'Nothing to resume yet'**
  String get nothing_to_resume;

  /// No description provided for @you_have_finished_reading.
  ///
  /// In en, this message translates to:
  /// **'You have finished reading'**
  String get you_have_finished_reading;

  /// No description provided for @return_to_the_list_of_chapters.
  ///
  /// In en, this message translates to:
  /// **'Return to the list of chapters'**
  String get return_to_the_list_of_chapters;

  /// No description provided for @hwdec.
  ///
  /// In en, this message translates to:
  /// **'Hardware decoder'**
  String get hwdec;

  /// No description provided for @enable_hardware_accel.
  ///
  /// In en, this message translates to:
  /// **'Hardware acceleration'**
  String get enable_hardware_accel;

  /// No description provided for @enable_hardware_accel_info.
  ///
  /// In en, this message translates to:
  /// **'Switch it if videos stutter, show glitches or crash'**
  String get enable_hardware_accel_info;

  /// No description provided for @track_library_navigate.
  ///
  /// In en, this message translates to:
  /// **'Go to existing local entry'**
  String get track_library_navigate;

  /// No description provided for @track_library_add.
  ///
  /// In en, this message translates to:
  /// **'Add to local library'**
  String get track_library_add;

  /// No description provided for @track_library_add_confirm.
  ///
  /// In en, this message translates to:
  /// **'Add tracked item to local library'**
  String get track_library_add_confirm;

  /// No description provided for @track_library_not_logged.
  ///
  /// In en, this message translates to:
  /// **'Log in to this tracker to see its library'**
  String get track_library_not_logged;

  /// No description provided for @tracker_not_signed_in.
  ///
  /// In en, this message translates to:
  /// **'Not signed in. Sign in under Settings > Tracking.'**
  String get tracker_not_signed_in;

  /// No description provided for @tracker_tab_series_movies.
  ///
  /// In en, this message translates to:
  /// **'Series and movies'**
  String get tracker_tab_series_movies;

  /// No description provided for @track_library_switch.
  ///
  /// In en, this message translates to:
  /// **'Switch to another tracker'**
  String get track_library_switch;

  /// No description provided for @go_back.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get go_back;

  /// No description provided for @enable_discord_rpc.
  ///
  /// In en, this message translates to:
  /// **'Enable Discord RPC'**
  String get enable_discord_rpc;

  /// No description provided for @hide_discord_rpc_incognito.
  ///
  /// In en, this message translates to:
  /// **'Hide Discord RPC while in Incognito'**
  String get hide_discord_rpc_incognito;

  /// No description provided for @rpc_show_reading_watching_progress.
  ///
  /// In en, this message translates to:
  /// **'Show current chapter in Discord (requires a restart)'**
  String get rpc_show_reading_watching_progress;

  /// No description provided for @rpc_show_title.
  ///
  /// In en, this message translates to:
  /// **'Show current title in Discord'**
  String get rpc_show_title;

  /// No description provided for @rpc_show_cover_image.
  ///
  /// In en, this message translates to:
  /// **'Show current cover image in Discord'**
  String get rpc_show_cover_image;

  /// No description provided for @enable_mpv.
  ///
  /// In en, this message translates to:
  /// **'Enable mpv shaders / scripts'**
  String get enable_mpv;

  /// No description provided for @custom_buttons_need_mpv.
  ///
  /// In en, this message translates to:
  /// **'Custom buttons run only while this is on. Tap to open Advanced.'**
  String get custom_buttons_need_mpv;

  /// No description provided for @mpv_info.
  ///
  /// In en, this message translates to:
  /// **'Supports .js scripts under mpv/scripts/'**
  String get mpv_info;

  /// No description provided for @mpv_redownload.
  ///
  /// In en, this message translates to:
  /// **'Redownload mpv config files'**
  String get mpv_redownload;

  /// No description provided for @mpv_redownload_info.
  ///
  /// In en, this message translates to:
  /// **'Replaces the old config files with new ones'**
  String get mpv_redownload_info;

  /// No description provided for @mpv_download.
  ///
  /// In en, this message translates to:
  /// **'MPV config files are required!\nDownload now?'**
  String get mpv_download;

  /// No description provided for @mpv_reset_message.
  ///
  /// In en, this message translates to:
  /// **'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.'**
  String get mpv_reset_message;

  /// No description provided for @mpv_config_ready.
  ///
  /// In en, this message translates to:
  /// **'MPV config files are ready'**
  String get mpv_config_ready;

  /// No description provided for @mpv_config_folder_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the mpv folder. Check that the app may use storage.'**
  String get mpv_config_folder_failed;

  /// No description provided for @custom_buttons.
  ///
  /// In en, this message translates to:
  /// **'Custom buttons'**
  String get custom_buttons;

  /// No description provided for @custom_buttons_info.
  ///
  /// In en, this message translates to:
  /// **'Execute Lua code with custom buttons. Only add code you trust'**
  String get custom_buttons_info;

  /// No description provided for @custom_buttons_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit custom buttons'**
  String get custom_buttons_edit;

  /// No description provided for @custom_buttons_add.
  ///
  /// In en, this message translates to:
  /// **'Add custom button'**
  String get custom_buttons_add;

  /// No description provided for @custom_buttons_added.
  ///
  /// In en, this message translates to:
  /// **'Custom button added!'**
  String get custom_buttons_added;

  /// No description provided for @custom_buttons_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete custom button'**
  String get custom_buttons_delete;

  /// No description provided for @custom_buttons_text.
  ///
  /// In en, this message translates to:
  /// **'Button text'**
  String get custom_buttons_text;

  /// No description provided for @custom_buttons_text_req.
  ///
  /// In en, this message translates to:
  /// **'Button text required'**
  String get custom_buttons_text_req;

  /// No description provided for @custom_buttons_js_code.
  ///
  /// In en, this message translates to:
  /// **'Lua code'**
  String get custom_buttons_js_code;

  /// No description provided for @custom_buttons_js_code_req.
  ///
  /// In en, this message translates to:
  /// **'Lua code required'**
  String get custom_buttons_js_code_req;

  /// No description provided for @custom_buttons_js_code_long.
  ///
  /// In en, this message translates to:
  /// **'Lua code (on long press)'**
  String get custom_buttons_js_code_long;

  /// No description provided for @custom_buttons_startup.
  ///
  /// In en, this message translates to:
  /// **'Lua code (on startup)'**
  String get custom_buttons_startup;

  /// No description provided for @custom_buttons_add_warning.
  ///
  /// In en, this message translates to:
  /// **'This button runs the Lua code below in the video player, which can access your files and run programs. Only add it if you trust where this link came from.'**
  String get custom_buttons_add_warning;

  /// No description provided for @decoder.
  ///
  /// In en, this message translates to:
  /// **'Decoder'**
  String get decoder;

  /// No description provided for @decoder_info.
  ///
  /// In en, this message translates to:
  /// **'Hardware decoding, pixel format, debanding'**
  String get decoder_info;

  /// No description provided for @enable_gpu_next.
  ///
  /// In en, this message translates to:
  /// **'Enable gpu-next (Android only)'**
  String get enable_gpu_next;

  /// No description provided for @enable_gpu_next_info.
  ///
  /// In en, this message translates to:
  /// **'A new video rendering backend'**
  String get enable_gpu_next_info;

  /// No description provided for @debanding.
  ///
  /// In en, this message translates to:
  /// **'Debanding'**
  String get debanding;

  /// No description provided for @debanding_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get debanding_none;

  /// No description provided for @use_yuv420p.
  ///
  /// In en, this message translates to:
  /// **'Use YUV420P pixel format'**
  String get use_yuv420p;

  /// No description provided for @use_yuv420p_info.
  ///
  /// In en, this message translates to:
  /// **'May fix black screens on some video codecs, can also improve performance at the cost of quality'**
  String get use_yuv420p_info;

  /// No description provided for @audio_preferred_languages.
  ///
  /// In en, this message translates to:
  /// **'Preferred languages'**
  String get audio_preferred_languages;

  /// No description provided for @audio_preferred_languages_info.
  ///
  /// In en, this message translates to:
  /// **'Audio languages to select by default for a video with several audio streams. Two- or three-letter language codes work (for example en, de, fr). Separate several with commas.'**
  String get audio_preferred_languages_info;

  /// No description provided for @enable_audio_pitch_correction.
  ///
  /// In en, this message translates to:
  /// **'Enable audio pitch correction'**
  String get enable_audio_pitch_correction;

  /// No description provided for @enable_audio_pitch_correction_info.
  ///
  /// In en, this message translates to:
  /// **'Prevents the audio from becoming high-pitched at faster speeds and low-pitched at slower speeds'**
  String get enable_audio_pitch_correction_info;

  /// No description provided for @audio_channels.
  ///
  /// In en, this message translates to:
  /// **'Audio channels'**
  String get audio_channels;

  /// No description provided for @audio_channels_auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get audio_channels_auto;

  /// No description provided for @audio_channels_auto_safe.
  ///
  /// In en, this message translates to:
  /// **'Auto (safe)'**
  String get audio_channels_auto_safe;

  /// No description provided for @audio_channels_mono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get audio_channels_mono;

  /// No description provided for @audio_channels_stereo.
  ///
  /// In en, this message translates to:
  /// **'Stereo'**
  String get audio_channels_stereo;

  /// No description provided for @audio_channels_reverse_stereo.
  ///
  /// In en, this message translates to:
  /// **'Reverse stereo'**
  String get audio_channels_reverse_stereo;

  /// No description provided for @volume_boost_cap.
  ///
  /// In en, this message translates to:
  /// **'Volume boost cap'**
  String get volume_boost_cap;

  /// No description provided for @internal_player.
  ///
  /// In en, this message translates to:
  /// **'Internal player'**
  String get internal_player;

  /// No description provided for @internal_player_info.
  ///
  /// In en, this message translates to:
  /// **'Progress, controls, orientation'**
  String get internal_player_info;

  /// No description provided for @subtitle_delay_text.
  ///
  /// In en, this message translates to:
  /// **'Subtitle delay'**
  String get subtitle_delay_text;

  /// No description provided for @subtitle_delay.
  ///
  /// In en, this message translates to:
  /// **'Delay (ms)'**
  String get subtitle_delay;

  /// No description provided for @audio_delay.
  ///
  /// In en, this message translates to:
  /// **'Audio delay (ms)'**
  String get audio_delay;

  /// No description provided for @audio_delay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Plays the sound later (positive) or earlier (negative) than the picture. Kept from one episode to the next.'**
  String get audio_delay_subtitle;

  /// No description provided for @subtitle_speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get subtitle_speed;

  /// No description provided for @tracks.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get tracks;

  /// No description provided for @playback_speed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playback_speed;

  /// No description provided for @shaders.
  ///
  /// In en, this message translates to:
  /// **'Shaders'**
  String get shaders;

  /// No description provided for @stats_toggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle statistics'**
  String get stats_toggle;

  /// No description provided for @stats_page.
  ///
  /// In en, this message translates to:
  /// **'Statistics page {page}'**
  String stats_page(int page);

  /// No description provided for @clear_shaders.
  ///
  /// In en, this message translates to:
  /// **'Clear shaders'**
  String get clear_shaders;

  /// No description provided for @video_fit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get video_fit;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendar_no_data.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get calendar_no_data;

  /// No description provided for @calendar_info.
  ///
  /// In en, this message translates to:
  /// **'The calendar is only able to predict the next chapter upload based on the older uploads. Some data might not be 100% accurate!'**
  String get calendar_info;

  /// No description provided for @in_n_day.
  ///
  /// In en, this message translates to:
  /// **'in {days} day'**
  String in_n_day(Object days);

  /// No description provided for @in_n_days.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String in_n_days(Object days);

  /// No description provided for @clear_library.
  ///
  /// In en, this message translates to:
  /// **'Clear library'**
  String get clear_library;

  /// No description provided for @clear_library_desc.
  ///
  /// In en, this message translates to:
  /// **'Choose to clear all manga, anime and/or novel entries'**
  String get clear_library_desc;

  /// No description provided for @watch_order.
  ///
  /// In en, this message translates to:
  /// **'Watch order'**
  String get watch_order;

  /// Role label for the title currently being viewed in a watch order.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get watch_order_role_current;

  /// Role label for an earlier title in a watch order.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get watch_order_role_previous;

  /// Role label for a later title in a watch order.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get watch_order_role_next;

  /// Source label for a watch order based on release dates.
  ///
  /// In en, this message translates to:
  /// **'Release order'**
  String get watch_order_source_release_order;

  /// Source label for a community-created Trakt list.
  ///
  /// In en, this message translates to:
  /// **'{name} by {author}'**
  String watch_order_source_community_list(String name, String author);

  /// Source label for an official Trakt collection.
  ///
  /// In en, this message translates to:
  /// **'Official Trakt collection: {name}'**
  String watch_order_source_official_collection(String name);

  /// Source label for a Trakt collection when it is not marked as official.
  ///
  /// In en, this message translates to:
  /// **'Trakt collection: {name}'**
  String watch_order_source_trakt_collection(String name);

  /// Fallback source label when the watch order contains a show's seasons.
  ///
  /// In en, this message translates to:
  /// **'Seasons for {title}'**
  String watch_order_source_seasons(String title);

  /// Label for choosing among available watch-order sources.
  ///
  /// In en, this message translates to:
  /// **'Order source'**
  String get watch_order_select_source;

  /// Season metadata shown in a watch order.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String watch_order_season(int number);

  /// Episode metadata shown in a watch order.
  ///
  /// In en, this message translates to:
  /// **'Episode {number}'**
  String watch_order_episode(int number);

  /// No description provided for @sequels.
  ///
  /// In en, this message translates to:
  /// **'Sequels'**
  String get sequels;

  /// Accessible label for a recommendation rating in the provider's display format.
  ///
  /// In en, this message translates to:
  /// **'Rating {rating}'**
  String recommendation_rating_accessibility(String rating);

  /// No description provided for @local_folder_structure.
  ///
  /// In en, this message translates to:
  /// **'Structure of a local folder'**
  String get local_folder_structure;

  /// No description provided for @local_folder.
  ///
  /// In en, this message translates to:
  /// **'Local folders'**
  String get local_folder;

  /// No description provided for @add_local_folder.
  ///
  /// In en, this message translates to:
  /// **'Add local folder'**
  String get add_local_folder;

  /// No description provided for @rescan_local_folder.
  ///
  /// In en, this message translates to:
  /// **'Rescan all local folders now'**
  String get rescan_local_folder;

  /// No description provided for @clear_local_library.
  ///
  /// In en, this message translates to:
  /// **'Clear local library'**
  String get clear_local_library;

  /// No description provided for @clear_local_library_desc.
  ///
  /// In en, this message translates to:
  /// **'Remove local folder and archive entries from the library.'**
  String get clear_local_library_desc;

  /// No description provided for @clear_local_library_msg.
  ///
  /// In en, this message translates to:
  /// **'This removes local folder and archive entries from your library. Folder titles keep their reading progress and are not added back by the next scan. Files on disk are not deleted.'**
  String get clear_local_library_msg;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @failed_to_create_cbz.
  ///
  /// In en, this message translates to:
  /// **'Failed to create CBZ: {error}'**
  String failed_to_create_cbz(Object error);

  /// No description provided for @error_reading_cover_image.
  ///
  /// In en, this message translates to:
  /// **'Error reading cover image: {error}'**
  String error_reading_cover_image(Object error);

  /// No description provided for @error_reading_metadata.
  ///
  /// In en, this message translates to:
  /// **'Error reading metadata: {error}'**
  String error_reading_metadata(Object error);

  /// No description provided for @error_reading_chapter_cover_image.
  ///
  /// In en, this message translates to:
  /// **'Error reading chapter cover image: {error}'**
  String error_reading_chapter_cover_image(Object error);

  /// No description provided for @error_reading_archive_cover_image.
  ///
  /// In en, this message translates to:
  /// **'Error reading archive cover image: {error}'**
  String error_reading_archive_cover_image(Object error);

  /// No description provided for @error_getting_local_library.
  ///
  /// In en, this message translates to:
  /// **'Error getting local library: {error}'**
  String error_getting_local_library(Object error);

  /// No description provided for @export_metadata.
  ///
  /// In en, this message translates to:
  /// **'Export metadata'**
  String get export_metadata;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get exported;

  /// No description provided for @failed_to_export_metadata.
  ///
  /// In en, this message translates to:
  /// **'Failed to export metadata: {error}'**
  String failed_to_export_metadata(Object error);

  /// No description provided for @cloudflare_resolution_webview_server_start_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start Cloudflare Resolution Webview Server.'**
  String get cloudflare_resolution_webview_server_start_failed;

  /// No description provided for @cloudflare_add_bypass_url.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare check. Add a bypass URL in Settings > General.'**
  String get cloudflare_add_bypass_url;

  /// No description provided for @cloudflare_verification_required.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare verification required (HTTP {code})'**
  String cloudflare_verification_required(int code);

  /// No description provided for @tracker_token_expired.
  ///
  /// In en, this message translates to:
  /// **'{tracker} Token expired'**
  String tracker_token_expired(Object tracker);

  /// No description provided for @video_list_empty.
  ///
  /// In en, this message translates to:
  /// **'Video list is empty'**
  String get video_list_empty;

  /// No description provided for @could_not_launch_url.
  ///
  /// In en, this message translates to:
  /// **'Could not launch {url}'**
  String could_not_launch_url(Object url);

  /// No description provided for @text_align.
  ///
  /// In en, this message translates to:
  /// **'Text align'**
  String get text_align;

  /// No description provided for @text_align_left.
  ///
  /// In en, this message translates to:
  /// **'Align left'**
  String get text_align_left;

  /// No description provided for @text_align_center.
  ///
  /// In en, this message translates to:
  /// **'Align center'**
  String get text_align_center;

  /// No description provided for @text_align_right.
  ///
  /// In en, this message translates to:
  /// **'Align right'**
  String get text_align_right;

  /// No description provided for @text_align_justify.
  ///
  /// In en, this message translates to:
  /// **'Justify'**
  String get text_align_justify;

  /// No description provided for @line_height.
  ///
  /// In en, this message translates to:
  /// **'Line height'**
  String get line_height;

  /// No description provided for @show_scroll_percentage.
  ///
  /// In en, this message translates to:
  /// **'Show scroll percentage'**
  String get show_scroll_percentage;

  /// No description provided for @remove_extra_paragraph_spacing.
  ///
  /// In en, this message translates to:
  /// **'Remove extra paragraph spacing'**
  String get remove_extra_paragraph_spacing;

  /// No description provided for @select_label_color.
  ///
  /// In en, this message translates to:
  /// **'Select {label} Color'**
  String select_label_color(Object label);

  /// No description provided for @default_user_agent.
  ///
  /// In en, this message translates to:
  /// **'Default user agent'**
  String get default_user_agent;

  /// No description provided for @forceLandscapeMode.
  ///
  /// In en, this message translates to:
  /// **'Force landscape mode'**
  String get forceLandscapeMode;

  /// No description provided for @forceLandscapeModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Force the player to use landscape orientation.'**
  String get forceLandscapeModeSubtitle;

  /// No description provided for @remember_player_volume.
  ///
  /// In en, this message translates to:
  /// **'Remember volume'**
  String get remember_player_volume;

  /// No description provided for @picture_in_picture.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture'**
  String get picture_in_picture;

  /// No description provided for @pip_on_leave.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture on leaving the app'**
  String get pip_on_leave;

  /// No description provided for @pip_on_leave_info.
  ///
  /// In en, this message translates to:
  /// **'Going to the home screen keeps the video playing in a small window. Off, the video pauses until you come back.'**
  String get pip_on_leave_info;

  /// No description provided for @keep_audio_in_background.
  ///
  /// In en, this message translates to:
  /// **'Keep playing audio in the background'**
  String get keep_audio_in_background;

  /// No description provided for @keep_audio_in_background_info.
  ///
  /// In en, this message translates to:
  /// **'When you lock the phone or leave the app without picture-in-picture, the sound goes on and the lock screen controls it. Off, the video pauses until you come back.'**
  String get keep_audio_in_background_info;

  /// No description provided for @remember_player_volume_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Start each episode at the volume the last one ended with.'**
  String get remember_player_volume_subtitle;

  /// No description provided for @remember_player_brightness.
  ///
  /// In en, this message translates to:
  /// **'Remember brightness'**
  String get remember_player_brightness;

  /// No description provided for @dns_over_https.
  ///
  /// In en, this message translates to:
  /// **'DNS-over-HTTPS (DoH)'**
  String get dns_over_https;

  /// No description provided for @dns_provider.
  ///
  /// In en, this message translates to:
  /// **'DNS Provider'**
  String get dns_provider;

  /// No description provided for @tracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked'**
  String get tracked;

  /// No description provided for @auth_unlock_msg.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock Mangayomi'**
  String get auth_unlock_msg;

  /// No description provided for @app_locked.
  ///
  /// In en, this message translates to:
  /// **'Mangayomi is locked'**
  String get app_locked;

  /// No description provided for @authenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating...'**
  String get authenticating;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @auth_to_change_security_setting.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to change security settings'**
  String get auth_to_change_security_setting;

  /// No description provided for @auth_locked_out.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment, or unlock your device with its passcode first.'**
  String get auth_locked_out;

  /// No description provided for @auth_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify it\'s you. Try again.'**
  String get auth_failed;

  /// No description provided for @app_lock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get app_lock;

  /// No description provided for @app_lock_delay.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get app_lock_delay;

  /// No description provided for @app_lock_delay_immediately.
  ///
  /// In en, this message translates to:
  /// **'Leaving the app'**
  String get app_lock_delay_immediately;

  /// No description provided for @app_lock_delay_minutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min away'**
  String app_lock_delay_minutes(int n);

  /// No description provided for @app_lock_delay_launch_only.
  ///
  /// In en, this message translates to:
  /// **'Only when the app starts'**
  String get app_lock_delay_launch_only;

  /// No description provided for @secure_screen.
  ///
  /// In en, this message translates to:
  /// **'Secure screen'**
  String get secure_screen;

  /// No description provided for @secure_screen_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide the app from the app switcher, and on Android from screenshots and screen recordings.'**
  String get secure_screen_subtitle;

  /// No description provided for @secure_screen_never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get secure_screen_never;

  /// No description provided for @secure_screen_incognito.
  ///
  /// In en, this message translates to:
  /// **'In incognito mode'**
  String get secure_screen_incognito;

  /// No description provided for @secure_screen_always.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get secure_screen_always;

  /// No description provided for @background_work.
  ///
  /// In en, this message translates to:
  /// **'Background work'**
  String get background_work;

  /// No description provided for @background_work_in_progress.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get background_work_in_progress;

  /// No description provided for @background_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get background_downloading;

  /// No description provided for @background_updating_library.
  ///
  /// In en, this message translates to:
  /// **'Updating library'**
  String get background_updating_library;

  /// No description provided for @background_restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup'**
  String get background_restoring;

  /// No description provided for @background_syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get background_syncing;

  /// No description provided for @background_cancel_downloads.
  ///
  /// In en, this message translates to:
  /// **'Cancel downloads'**
  String get background_cancel_downloads;

  /// No description provided for @background_stop_update.
  ///
  /// In en, this message translates to:
  /// **'Stop update'**
  String get background_stop_update;

  /// No description provided for @hide_notification_content.
  ///
  /// In en, this message translates to:
  /// **'Hide notification content'**
  String get hide_notification_content;

  /// No description provided for @hide_notification_content_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications say what the app is doing without naming series or chapters.'**
  String get hide_notification_content_subtitle;

  /// No description provided for @require_biometric_or_device_credential.
  ///
  /// In en, this message translates to:
  /// **'Require biometric or device credential to open the app'**
  String get require_biometric_or_device_credential;

  /// No description provided for @biometric_or_device_credential_not_available.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication not available on this device'**
  String get biometric_or_device_credential_not_available;

  /// No description provided for @app_lock_description.
  ///
  /// In en, this message translates to:
  /// **'Asks you to unlock when you open the app, and when you return to it after the delay you set.'**
  String get app_lock_description;

  /// No description provided for @keep_screen_on.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on'**
  String get keep_screen_on;

  /// No description provided for @webtoon_side_padding.
  ///
  /// In en, this message translates to:
  /// **'Webtoon side padding'**
  String get webtoon_side_padding;

  /// No description provided for @show_page_gaps.
  ///
  /// In en, this message translates to:
  /// **'Show page gaps'**
  String get show_page_gaps;

  /// No description provided for @invert_colors.
  ///
  /// In en, this message translates to:
  /// **'Invert colors'**
  String get invert_colors;

  /// No description provided for @grayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get grayscale;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @video_filters.
  ///
  /// In en, this message translates to:
  /// **'Video filters'**
  String get video_filters;

  /// No description provided for @video_filter_contrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get video_filter_contrast;

  /// No description provided for @video_filter_saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get video_filter_saturation;

  /// No description provided for @video_filter_gamma.
  ///
  /// In en, this message translates to:
  /// **'Gamma'**
  String get video_filter_gamma;

  /// No description provided for @video_filter_hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get video_filter_hue;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @contrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrast;

  /// No description provided for @saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get saturation;

  /// No description provided for @navigation_layout.
  ///
  /// In en, this message translates to:
  /// **'Navigation layout'**
  String get navigation_layout;

  /// No description provided for @nav_layout_default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get nav_layout_default;

  /// No description provided for @nav_layout_l_shaped.
  ///
  /// In en, this message translates to:
  /// **'L-shaped'**
  String get nav_layout_l_shaped;

  /// No description provided for @nav_layout_kindle.
  ///
  /// In en, this message translates to:
  /// **'Kindle-ish'**
  String get nav_layout_kindle;

  /// No description provided for @nav_layout_edge.
  ///
  /// In en, this message translates to:
  /// **'Edge'**
  String get nav_layout_edge;

  /// No description provided for @nav_layout_right_and_left.
  ///
  /// In en, this message translates to:
  /// **'Right and left'**
  String get nav_layout_right_and_left;

  /// No description provided for @nav_layout_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get nav_layout_disabled;

  /// No description provided for @color_enhancements.
  ///
  /// In en, this message translates to:
  /// **'Color enhancements'**
  String get color_enhancements;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @mean_per_title.
  ///
  /// In en, this message translates to:
  /// **'Mean per title'**
  String get mean_per_title;

  /// No description provided for @completion_rate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completion_rate;

  /// No description provided for @watching_time.
  ///
  /// In en, this message translates to:
  /// **'Watch time'**
  String get watching_time;

  /// No description provided for @reading_time.
  ///
  /// In en, this message translates to:
  /// **'Reading time'**
  String get reading_time;

  /// No description provided for @duration_days.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String duration_days(int count);

  /// No description provided for @duration_hours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String duration_hours(int count);

  /// No description provided for @duration_minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String duration_minutes(int count);

  /// No description provided for @read_percentage.
  ///
  /// In en, this message translates to:
  /// **'Read percentage'**
  String get read_percentage;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entries;

  /// No description provided for @android_proxy_server_mihon.
  ///
  /// In en, this message translates to:
  /// **'Android Proxy Server (Mihon)'**
  String get android_proxy_server_mihon;

  /// No description provided for @android_proxy_server_mihon_description.
  ///
  /// In en, this message translates to:
  /// **'Download and configure the proxy server required to use Mihon extensions.'**
  String get android_proxy_server_mihon_description;

  /// No description provided for @mihon_proxy_server.
  ///
  /// In en, this message translates to:
  /// **'Mihon proxy server'**
  String get mihon_proxy_server;

  /// No description provided for @extension_server_intro_with_jre.
  ///
  /// In en, this message translates to:
  /// **'Download the proxy server bundle before using Mihon extensions. The bundle includes the JRE and extension server JAR.'**
  String get extension_server_intro_with_jre;

  /// No description provided for @checking_files.
  ///
  /// In en, this message translates to:
  /// **'Checking files'**
  String get checking_files;

  /// No description provided for @files_installed.
  ///
  /// In en, this message translates to:
  /// **'Files installed'**
  String get files_installed;

  /// No description provided for @files_missing.
  ///
  /// In en, this message translates to:
  /// **'Files missing'**
  String get files_missing;

  /// No description provided for @update_files.
  ///
  /// In en, this message translates to:
  /// **'Update files'**
  String get update_files;

  /// No description provided for @up_to_date.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get up_to_date;

  /// No description provided for @detect_files_in_selected_folder.
  ///
  /// In en, this message translates to:
  /// **'Detect files in selected folder'**
  String get detect_files_in_selected_folder;

  /// No description provided for @preparing_download.
  ///
  /// In en, this message translates to:
  /// **'Preparing download...'**
  String get preparing_download;

  /// No description provided for @install_location.
  ///
  /// In en, this message translates to:
  /// **'Install location'**
  String get install_location;

  /// No description provided for @jre_executable.
  ///
  /// In en, this message translates to:
  /// **'JRE executable'**
  String get jre_executable;

  /// No description provided for @extension_server_jar.
  ///
  /// In en, this message translates to:
  /// **'Extension server JAR'**
  String get extension_server_jar;

  /// No description provided for @installed_version.
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get installed_version;

  /// No description provided for @latest_version.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get latest_version;

  /// No description provided for @set_proxy_address.
  ///
  /// In en, this message translates to:
  /// **'Set proxy address'**
  String get set_proxy_address;

  /// No description provided for @no_newer_proxy_server_release_available.
  ///
  /// In en, this message translates to:
  /// **'No newer proxy server release is available.'**
  String get no_newer_proxy_server_release_available;

  /// No description provided for @could_not_check_proxy_server_updates.
  ///
  /// In en, this message translates to:
  /// **'Could not check for proxy server updates.'**
  String get could_not_check_proxy_server_updates;

  /// No description provided for @no_extension_server_bundle_available_for_this_platform.
  ///
  /// In en, this message translates to:
  /// **'No extension server bundle is available for this platform.'**
  String get no_extension_server_bundle_available_for_this_platform;

  /// No description provided for @downloaded_bundle_missing_expected_files.
  ///
  /// In en, this message translates to:
  /// **'The downloaded bundle does not contain the expected files.'**
  String get downloaded_bundle_missing_expected_files;

  /// No description provided for @extension_server_files_ready.
  ///
  /// In en, this message translates to:
  /// **'Extension server files are ready.'**
  String get extension_server_files_ready;

  /// No description provided for @select_extension_server_folder.
  ///
  /// In en, this message translates to:
  /// **'Select extension server folder'**
  String get select_extension_server_folder;

  /// No description provided for @selected_folder_does_not_exist.
  ///
  /// In en, this message translates to:
  /// **'The selected folder does not exist.'**
  String get selected_folder_does_not_exist;

  /// No description provided for @no_extension_server_files_found_in_selected_folder.
  ///
  /// In en, this message translates to:
  /// **'No extension server files were found in the selected folder.'**
  String get no_extension_server_files_found_in_selected_folder;

  /// No description provided for @extension_server_files_linked.
  ///
  /// In en, this message translates to:
  /// **'Extension server files were linked.'**
  String get extension_server_files_linked;

  /// No description provided for @extension_server_action_failed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and that the folder is writable, then try again.'**
  String get extension_server_action_failed;

  /// No description provided for @proxy_server_ip_hint.
  ///
  /// In en, this message translates to:
  /// **'Server IP (e.g., 10.0.0.5 or https://example.com)'**
  String get proxy_server_ip_hint;

  /// No description provided for @not_configured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get not_configured;

  /// No description provided for @start_server_on_launch.
  ///
  /// In en, this message translates to:
  /// **'Start server on launch'**
  String get start_server_on_launch;

  /// No description provided for @runtime_status.
  ///
  /// In en, this message translates to:
  /// **'Runtime status'**
  String get runtime_status;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @webview.
  ///
  /// In en, this message translates to:
  /// **'Webview'**
  String get webview;

  /// No description provided for @tts.
  ///
  /// In en, this message translates to:
  /// **'Text-to-Speech'**
  String get tts;

  /// No description provided for @tts_speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get tts_speed;

  /// No description provided for @tts_pitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get tts_pitch;

  /// No description provided for @tts_read_on.
  ///
  /// In en, this message translates to:
  /// **'Read on into the next chapter'**
  String get tts_read_on;

  /// No description provided for @tts_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get tts_language;

  /// No description provided for @tts_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get tts_stop;

  /// No description provided for @tts_play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get tts_play;

  /// No description provided for @tts_pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get tts_pause;

  /// No description provided for @tts_previous.
  ///
  /// In en, this message translates to:
  /// **'Previous sentence'**
  String get tts_previous;

  /// No description provided for @tts_next.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get tts_next;

  /// No description provided for @tts_error.
  ///
  /// In en, this message translates to:
  /// **'Read aloud failed: {message}'**
  String tts_error(String message);

  /// No description provided for @tts_paragraph_progress.
  ///
  /// In en, this message translates to:
  /// **'Paragraph {current} of {total}'**
  String tts_paragraph_progress(Object current, Object total);

  /// No description provided for @tts_default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get tts_default;

  /// No description provided for @tts_azure.
  ///
  /// In en, this message translates to:
  /// **'Azure voices'**
  String get tts_azure;

  /// No description provided for @tts_azure_about.
  ///
  /// In en, this message translates to:
  /// **'Natural voices, such as Ava, Andrew, 晓晓 and 云希, with a free key of your own'**
  String get tts_azure_about;

  /// No description provided for @tts_azure_key.
  ///
  /// In en, this message translates to:
  /// **'Speech key'**
  String get tts_azure_key;

  /// No description provided for @tts_azure_region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get tts_azure_region;

  /// No description provided for @tts_azure_check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get tts_azure_check;

  /// No description provided for @tts_azure_ok.
  ///
  /// In en, this message translates to:
  /// **'The key works: {count} voices are available.'**
  String tts_azure_ok(int count);

  /// No description provided for @tts_azure_usage.
  ///
  /// In en, this message translates to:
  /// **'This month: {used} of 500,000 free characters'**
  String tts_azure_usage(String used);

  /// No description provided for @tts_azure_help.
  ///
  /// In en, this message translates to:
  /// **'Create a Speech resource in the Azure portal; its free F0 tier covers 500,000 characters a month.'**
  String get tts_azure_help;

  /// No description provided for @tts_azure_fallback.
  ///
  /// In en, this message translates to:
  /// **'Azure\'s voice is unavailable, so the system\'s reads on: {message}'**
  String tts_azure_fallback(String message);

  /// No description provided for @image_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'Image not loaded: {name}'**
  String image_not_loaded(String name);

  /// No description provided for @webtoon_disable_zoom_out.
  ///
  /// In en, this message translates to:
  /// **'Webtoon disable zoom out'**
  String get webtoon_disable_zoom_out;

  /// No description provided for @webtoon_double_tap_zoom_enabled.
  ///
  /// In en, this message translates to:
  /// **'Webtoon double tap zoom'**
  String get webtoon_double_tap_zoom_enabled;

  /// No description provided for @navigate_to_pan.
  ///
  /// In en, this message translates to:
  /// **'Navigate to pan'**
  String get navigate_to_pan;

  /// No description provided for @navigate_to_pan_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Move zoomed image before turning page'**
  String get navigate_to_pan_subtitle;

  /// No description provided for @split_wide_pages.
  ///
  /// In en, this message translates to:
  /// **'Split wide pages'**
  String get split_wide_pages;

  /// No description provided for @split_tall_images.
  ///
  /// In en, this message translates to:
  /// **'Split tall images'**
  String get split_tall_images;

  /// No description provided for @split_tall_images_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Webtoon: show very tall images in slices, decoded one at a time, to use less memory. Not with Crop borders.'**
  String get split_tall_images_subtitle;

  /// No description provided for @dual_page_invert.
  ///
  /// In en, this message translates to:
  /// **'Invert cut half pages'**
  String get dual_page_invert;

  /// No description provided for @dual_page_rotate_to_fit.
  ///
  /// In en, this message translates to:
  /// **'Rotate to fit'**
  String get dual_page_rotate_to_fit;

  /// No description provided for @dual_page_rotate_to_fit_invert.
  ///
  /// In en, this message translates to:
  /// **'Invert rotation direction'**
  String get dual_page_rotate_to_fit_invert;

  /// No description provided for @double_page_single_first_page.
  ///
  /// In en, this message translates to:
  /// **'Single first page'**
  String get double_page_single_first_page;

  /// No description provided for @double_page_single_first_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display the first page alone in double page mode'**
  String get double_page_single_first_page_subtitle;

  /// No description provided for @double_page_auto.
  ///
  /// In en, this message translates to:
  /// **'Automatic double page'**
  String get double_page_auto;

  /// No description provided for @double_page_auto_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to double page mode automatically in landscape'**
  String get double_page_auto_subtitle;

  /// No description provided for @landscape_zoom.
  ///
  /// In en, this message translates to:
  /// **'Automatic landscape zoom'**
  String get landscape_zoom;

  /// No description provided for @zoom_start_position.
  ///
  /// In en, this message translates to:
  /// **'Zoom start position'**
  String get zoom_start_position;

  /// No description provided for @zoom_start_left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get zoom_start_left;

  /// No description provided for @zoom_start_right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get zoom_start_right;

  /// No description provided for @zoom_start_center.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get zoom_start_center;

  /// No description provided for @tapping_inversion.
  ///
  /// In en, this message translates to:
  /// **'Tapping inversion'**
  String get tapping_inversion;

  /// No description provided for @tapping_inversion_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get tapping_inversion_none;

  /// No description provided for @tapping_inversion_horizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get tapping_inversion_horizontal;

  /// No description provided for @tapping_inversion_vertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get tapping_inversion_vertical;

  /// No description provided for @tapping_inversion_both.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get tapping_inversion_both;

  /// No description provided for @flash_on_page_change.
  ///
  /// In en, this message translates to:
  /// **'Flash on page change'**
  String get flash_on_page_change;

  /// No description provided for @flash_on_page_change_subtitle.
  ///
  /// In en, this message translates to:
  /// **'AMOLED anti-retention helper'**
  String get flash_on_page_change_subtitle;

  /// No description provided for @flash_color.
  ///
  /// In en, this message translates to:
  /// **'Flash color'**
  String get flash_color;

  /// No description provided for @flash_color_black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get flash_color_black;

  /// No description provided for @flash_color_white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get flash_color_white;

  /// No description provided for @flash_color_white_black.
  ///
  /// In en, this message translates to:
  /// **'White & Black'**
  String get flash_color_white_black;

  /// No description provided for @flash_interval.
  ///
  /// In en, this message translates to:
  /// **'Flash Interval: {n} pages'**
  String flash_interval(String n);

  /// No description provided for @flash_duration.
  ///
  /// In en, this message translates to:
  /// **'Flash Duration: {n} ms'**
  String flash_duration(String n);

  /// No description provided for @show_navigation_overlay_on_start.
  ///
  /// In en, this message translates to:
  /// **'Show navigation overlay on startup'**
  String get show_navigation_overlay_on_start;

  /// No description provided for @reader_hide_threshold.
  ///
  /// In en, this message translates to:
  /// **'Reader hide threshold'**
  String get reader_hide_threshold;

  /// No description provided for @reader_hide_threshold_highest.
  ///
  /// In en, this message translates to:
  /// **'Highest (5 px)'**
  String get reader_hide_threshold_highest;

  /// No description provided for @reader_hide_threshold_high.
  ///
  /// In en, this message translates to:
  /// **'High (13 px)'**
  String get reader_hide_threshold_high;

  /// No description provided for @reader_hide_threshold_low.
  ///
  /// In en, this message translates to:
  /// **'Low (31 px)'**
  String get reader_hide_threshold_low;

  /// No description provided for @reader_hide_threshold_lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest (47 px)'**
  String get reader_hide_threshold_lowest;

  /// No description provided for @error_no_pages_available.
  ///
  /// In en, this message translates to:
  /// **'Error: no pages available'**
  String get error_no_pages_available;

  /// No description provided for @app_ui_scale.
  ///
  /// In en, this message translates to:
  /// **'Interface scale'**
  String get app_ui_scale;

  /// No description provided for @app_ui_scale_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Make the interface larger or smaller to suit your screen and viewing distance.'**
  String get app_ui_scale_subtitle;

  /// No description provided for @allow_concurrent_downloads.
  ///
  /// In en, this message translates to:
  /// **'Allow concurrent downloads'**
  String get allow_concurrent_downloads;

  /// No description provided for @allow_concurrent_downloads_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Download from several sources at once. Each source still gets one chapter at a time.'**
  String get allow_concurrent_downloads_subtitle;

  /// No description provided for @download_delay.
  ///
  /// In en, this message translates to:
  /// **'Download delay'**
  String get download_delay;

  /// No description provided for @download_delay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Off. Add a wait with random jitter between chapters to be gentler on sources.'**
  String get download_delay_subtitle;

  /// No description provided for @save_search.
  ///
  /// In en, this message translates to:
  /// **'Save search'**
  String get save_search;

  /// No description provided for @saved_searches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get saved_searches;

  /// No description provided for @enter_search_to_save_first.
  ///
  /// In en, this message translates to:
  /// **'Enter a search to save first'**
  String get enter_search_to_save_first;

  /// No description provided for @no_saved_searches.
  ///
  /// In en, this message translates to:
  /// **'No saved searches for this source yet.\nRun a search, then pick \"Save search\".'**
  String get no_saved_searches;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @something_went_wrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get something_went_wrong;

  /// No description provided for @startup_failed.
  ///
  /// In en, this message translates to:
  /// **'Mangayomi could not finish starting up'**
  String get startup_failed;

  /// Header of the collapsed group in global search holding every source that failed or found nothing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source with no results} other{{count} sources with no results}}'**
  String sources_with_no_results(int count);

  /// No description provided for @import_mode_title.
  ///
  /// In en, this message translates to:
  /// **'How should this be imported?'**
  String get import_mode_title;

  /// No description provided for @import_mode_message.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to merge this backup into your current library, or replace your entire library with it.'**
  String get import_mode_message;

  /// No description provided for @import_mode_keep_existing.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get import_mode_keep_existing;

  /// No description provided for @import_mode_keep_existing_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds new series and updates matching ones. Nothing in your current library is removed, and your settings and extensions stay as they are.'**
  String get import_mode_keep_existing_subtitle;

  /// No description provided for @import_mode_replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get import_mode_replace;

  /// No description provided for @import_mode_replace_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes your entire current library and replaces it with this backup.'**
  String get import_mode_replace_subtitle;

  /// No description provided for @replace_summary_title.
  ///
  /// In en, this message translates to:
  /// **'Ready to replace your library'**
  String get replace_summary_title;

  /// No description provided for @replace_summary_message.
  ///
  /// In en, this message translates to:
  /// **'This deletes your entire current library ({currentCount} series) and replaces it with {backupCount} series from this backup. This can only be undone by rolling back.'**
  String replace_summary_message(Object currentCount, Object backupCount);

  /// No description provided for @replace_summary_confirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace_summary_confirm;

  /// No description provided for @replace_result_message.
  ///
  /// In en, this message translates to:
  /// **'Replaced your library with {count} series from this backup.'**
  String replace_result_message(Object count);

  /// No description provided for @category_conflict_title.
  ///
  /// In en, this message translates to:
  /// **'Existing categories found'**
  String get category_conflict_title;

  /// No description provided for @category_conflict_message.
  ///
  /// In en, this message translates to:
  /// **'The backup has categories that already exist in your library. Keep to fold incoming series into the existing category, or delete to leave those series uncategorized instead.'**
  String get category_conflict_message;

  /// No description provided for @source_conflict_title.
  ///
  /// In en, this message translates to:
  /// **'Sources not found'**
  String get source_conflict_title;

  /// No description provided for @source_conflict_message.
  ///
  /// In en, this message translates to:
  /// **'These backup sources don\'t match an installed extension. Keep the original name (imported without a working source), or migrate to an installed extension so these series can be updated.'**
  String get source_conflict_message;

  /// No description provided for @source_conflict_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep original name (no live source)'**
  String get source_conflict_keep;

  /// No description provided for @import_summary_title.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get import_summary_title;

  /// No description provided for @import_summary_message.
  ///
  /// In en, this message translates to:
  /// **'{newSeries} new series, {updatedSeries} existing series will be updated, and {newChapters, plural, =1{1 new chapter} other{{newChapters} new chapters}} will be added. Nothing already in your library will be removed.'**
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  );

  /// No description provided for @import_summary_confirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import_summary_confirm;

  /// No description provided for @restore_preview_kinds.
  ///
  /// In en, this message translates to:
  /// **'{manga} manga, {anime} anime, {novels, plural, =1{1 novel} other{{novels} novels}} in this backup.'**
  String restore_preview_kinds(Object manga, Object anime, num novels);

  /// No description provided for @restore_preview_local_books.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 local book} other{{count} local books}}.'**
  String restore_preview_local_books(num count);

  /// No description provided for @restore_preview_local_folders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 local book} other{{count} local books}}; folders not set up here: {folders}.'**
  String restore_preview_local_folders(num count, Object folders);

  /// No description provided for @import_result_message.
  ///
  /// In en, this message translates to:
  /// **'Imported {newSeries} new series, updated {updatedSeries} existing, added {newChapters, plural, =1{1 new chapter} other{{newChapters} new chapters}}.'**
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  );

  /// No description provided for @roll_back.
  ///
  /// In en, this message translates to:
  /// **'Roll back'**
  String get roll_back;

  /// No description provided for @roll_back_confirm_message.
  ///
  /// In en, this message translates to:
  /// **'This restores your library to the safety snapshot taken right before this change, undoing everything it just did.'**
  String get roll_back_confirm_message;

  /// No description provided for @restore_without_safety_copy_title.
  ///
  /// In en, this message translates to:
  /// **'No safety copy'**
  String get restore_without_safety_copy_title;

  /// No description provided for @restore_without_safety_copy_message.
  ///
  /// In en, this message translates to:
  /// **'Your current library couldn\'t be saved ({reason}), so this restore can\'t be rolled back. Restore anyway?'**
  String restore_without_safety_copy_message(String reason);

  /// No description provided for @restore_without_safety_copy_confirm.
  ///
  /// In en, this message translates to:
  /// **'Restore anyway'**
  String get restore_without_safety_copy_confirm;

  /// No description provided for @roll_back_done.
  ///
  /// In en, this message translates to:
  /// **'Rolled back to the pre-change snapshot.'**
  String get roll_back_done;

  /// No description provided for @roll_back_undo_description.
  ///
  /// In en, this message translates to:
  /// **'Before rolling back'**
  String get roll_back_undo_description;

  /// No description provided for @restoring_backup.
  ///
  /// In en, this message translates to:
  /// **'Restoring your library…'**
  String get restoring_backup;

  /// No description provided for @roll_back_last_change.
  ///
  /// In en, this message translates to:
  /// **'Roll back last change'**
  String get roll_back_last_change;

  /// No description provided for @roll_back_last_change_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Snapshot from {date} — {description}'**
  String roll_back_last_change_subtitle(Object date, Object description);

  /// No description provided for @roll_back_available_count.
  ///
  /// In en, this message translates to:
  /// **'{count} recent changes available to roll back to'**
  String roll_back_available_count(Object count);

  /// No description provided for @delete_source_title.
  ///
  /// In en, this message translates to:
  /// **'Delete a source & its manga'**
  String get delete_source_title;

  /// No description provided for @delete_source_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a source and remove every manga it has in your library, along with their chapters, downloads, history and tracking.'**
  String get delete_source_subtitle;

  /// No description provided for @delete_source_pick_title.
  ///
  /// In en, this message translates to:
  /// **'Pick a source to delete'**
  String get delete_source_pick_title;

  /// No description provided for @delete_source_empty.
  ///
  /// In en, this message translates to:
  /// **'No sources found in your library.'**
  String get delete_source_empty;

  /// No description provided for @delete_source_confirm_title.
  ///
  /// In en, this message translates to:
  /// **'Delete {sourceName}?'**
  String delete_source_confirm_title(Object sourceName);

  /// No description provided for @delete_source_confirm_message.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes {mangaCount} manga, {chapterCount, plural, =1{1 chapter} other{{chapterCount} chapters}}, {historyCount, plural, =1{1 history entry} other{{historyCount} history entries}} and {updateCount, plural, =1{1 update entry} other{{updateCount} update entries}}. Tracking links are kept. This cannot be undone except by rolling back.'**
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  );

  /// No description provided for @delete_source_also_remove_extension.
  ///
  /// In en, this message translates to:
  /// **'Also remove the installed extension'**
  String get delete_source_also_remove_extension;

  /// No description provided for @delete_source_keep_history.
  ///
  /// In en, this message translates to:
  /// **'Keep reading history'**
  String get delete_source_keep_history;

  /// No description provided for @delete_source_keep_downloads.
  ///
  /// In en, this message translates to:
  /// **'Keep download records'**
  String get delete_source_keep_downloads;

  /// No description provided for @delete_source_button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete_source_button;

  /// No description provided for @delete_source_result_message.
  ///
  /// In en, this message translates to:
  /// **'Deleted {mangaCount} manga from {sourceName}.'**
  String delete_source_result_message(Object mangaCount, Object sourceName);

  /// No description provided for @delete_source_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the source: {reason}'**
  String delete_source_failed(String reason);

  /// No description provided for @merge_manga_title.
  ///
  /// In en, this message translates to:
  /// **'Merge duplicate manga'**
  String get merge_manga_title;

  /// No description provided for @merge_manga_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Finds manga with matching titles under the same source (e.g. after merging duplicate sources) and folds them into one, without deleting anything you\'d want kept.'**
  String get merge_manga_subtitle;

  /// No description provided for @merge_manga_none_found.
  ///
  /// In en, this message translates to:
  /// **'No likely duplicate manga found.'**
  String get merge_manga_none_found;

  /// No description provided for @merge_manga_pick_title.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate manga'**
  String get merge_manga_pick_title;

  /// No description provided for @merge_manga_choose_primary_title.
  ///
  /// In en, this message translates to:
  /// **'Which one should the others merge into?'**
  String get merge_manga_choose_primary_title;

  /// No description provided for @merge_manga_choose_primary_message.
  ///
  /// In en, this message translates to:
  /// **'Chapters, history and tracking from the other entries will be folded into whichever one you pick — nothing is deleted.'**
  String get merge_manga_choose_primary_message;

  /// No description provided for @merge_manga_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}}'**
  String merge_manga_chapters_subtitle(int count);

  /// No description provided for @merge_manga_button.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge_manga_button;

  /// No description provided for @merge_manga_result_message.
  ///
  /// In en, this message translates to:
  /// **'Merged {count} duplicate manga into {mangaName}.'**
  String merge_manga_result_message(Object count, Object mangaName);

  /// No description provided for @merge_manga_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t merge the manga: {reason}'**
  String merge_manga_failed(String reason);

  /// No description provided for @merge_preview_title.
  ///
  /// In en, this message translates to:
  /// **'Confirm merge'**
  String get merge_preview_title;

  /// No description provided for @merge_manga_preview_message.
  ///
  /// In en, this message translates to:
  /// **'{totalChapters} chapters found across the other entries. {duplicateChapters} are duplicates and will be dropped (keeping whichever copy has reading progress); {keptChapters} will be added. {duplicateTracks} duplicate tracking link(s) will also be dropped.'**
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  );

  /// No description provided for @memory_overlay.
  ///
  /// In en, this message translates to:
  /// **'Show memory usage'**
  String get memory_overlay;

  /// No description provided for @memory_overlay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A live readout of what the app is holding. For measuring on the device rather than guessing: watch it while scrolling the library or reading a chapter.'**
  String get memory_overlay_subtitle;

  /// No description provided for @error_reports.
  ///
  /// In en, this message translates to:
  /// **'Error reports'**
  String get error_reports;

  /// No description provided for @error_reports_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Errors the app caught, and a way to report them'**
  String get error_reports_subtitle;

  /// No description provided for @error_reports_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has gone wrong. Errors the app catches are kept here so you can report them.'**
  String get error_reports_empty;

  /// No description provided for @error_reports_likely_cause.
  ///
  /// In en, this message translates to:
  /// **'Likely cause'**
  String get error_reports_likely_cause;

  /// No description provided for @error_reports_report.
  ///
  /// In en, this message translates to:
  /// **'Report on GitHub'**
  String get error_reports_report;

  /// No description provided for @error_reports_banner_action.
  ///
  /// In en, this message translates to:
  /// **'See it'**
  String get error_reports_banner_action;

  /// No description provided for @error_reports_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get error_reports_copy;

  /// No description provided for @error_reports_copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to the clipboard'**
  String get error_reports_copied;

  /// No description provided for @error_reports_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get error_reports_clear;

  /// No description provided for @error_reports_extension_failure.
  ///
  /// In en, this message translates to:
  /// **'This came from an extension, not from Mangayomi. Extensions are written and maintained by whoever runs the repository you installed this source from, so a fix has to go there. The source name and what you were opening are the useful details to give them.'**
  String get error_reports_extension_failure;

  /// No description provided for @error_reports_already_reported.
  ///
  /// In en, this message translates to:
  /// **'Already reported'**
  String get error_reports_already_reported;

  /// No description provided for @error_reports_expected_failure.
  ///
  /// In en, this message translates to:
  /// **'This one is usually the source or the network rather than the app: a link that expired, a server that was down, or a connection that dropped. Worth reporting only if it keeps happening on a source that works elsewhere.'**
  String get error_reports_expected_failure;

  /// No description provided for @share_unavailable_copied.
  ///
  /// In en, this message translates to:
  /// **'Sharing isn\'t available on this platform, so it was copied to the clipboard instead.'**
  String get share_unavailable_copied;

  /// No description provided for @onboarding_title.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Mangayomi'**
  String get onboarding_title;

  /// No description provided for @onboarding_language_title.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboarding_language_title;

  /// No description provided for @onboarding_language_body.
  ///
  /// In en, this message translates to:
  /// **'Mangayomi is shown in this language. You can change it later under Appearance.'**
  String get onboarding_language_body;

  /// No description provided for @onboarding_nav_grouped_body.
  ///
  /// In en, this message translates to:
  /// **'Keep a tab for each library, or group them behind one Library tab, with Updates and History behind one Activity tab.'**
  String get onboarding_nav_grouped_body;

  /// No description provided for @onboarding_nav_grouped.
  ///
  /// In en, this message translates to:
  /// **'Grouped tabs'**
  String get onboarding_nav_grouped;

  /// No description provided for @onboarding_nav_grouped_inside.
  ///
  /// In en, this message translates to:
  /// **'Each grouped tab switches from the top of its screen'**
  String get onboarding_nav_grouped_inside;

  /// No description provided for @onboarding_libraries_body.
  ///
  /// In en, this message translates to:
  /// **'Pick what you read and watch. The ones you leave out stay out of the navigation bar, and you can change this later under Appearance.'**
  String get onboarding_libraries_body;

  /// No description provided for @onboarding_nav_title.
  ///
  /// In en, this message translates to:
  /// **'Your libraries'**
  String get onboarding_nav_title;

  /// No description provided for @onboarding_nav_split.
  ///
  /// In en, this message translates to:
  /// **'A tab each'**
  String get onboarding_nav_split;

  /// No description provided for @onboarding_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboarding_next;

  /// No description provided for @onboarding_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get onboarding_restore;

  /// No description provided for @onboarding_or_local.
  ///
  /// In en, this message translates to:
  /// **'Or use files you already have'**
  String get onboarding_or_local;

  /// No description provided for @onboarding_local_folder.
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get onboarding_local_folder;

  /// No description provided for @onboarding_local_existing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder already set up} other{{count} folders already set up}}'**
  String onboarding_local_existing(num count);

  /// No description provided for @onboarding_local_any_type.
  ///
  /// In en, this message translates to:
  /// **'Manga, anime and novels all work. Each title goes to the right library based on what is inside it.'**
  String get onboarding_local_any_type;

  /// No description provided for @onboarding_local_scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning the folder'**
  String get onboarding_local_scanning;

  /// No description provided for @onboarding_local_found.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title found} other{{count} titles found}}'**
  String onboarding_local_found(num count);

  /// No description provided for @onboarding_local_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove that folder'**
  String get onboarding_local_remove;

  /// No description provided for @onboarding_local_in_downloads.
  ///
  /// In en, this message translates to:
  /// **'That is the app\'s downloads folder. Adding it makes a second, local copy of a library the app already manages.'**
  String get onboarding_local_in_downloads;

  /// No description provided for @onboarding_local_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Pick the folder that holds your manga folders, not one manga.'**
  String get onboarding_local_empty;

  /// No description provided for @onboarding_repo_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that repository. Check the address and your connection.'**
  String get onboarding_repo_failed;

  /// No description provided for @onboarding_repo_title.
  ///
  /// In en, this message translates to:
  /// **'Add a source'**
  String get onboarding_repo_title;

  /// No description provided for @onboarding_body.
  ///
  /// In en, this message translates to:
  /// **'Mangayomi comes with no sources of its own. Add a repository and the extensions it holds become available to install and browse.'**
  String get onboarding_body;

  /// No description provided for @onboarding_add.
  ///
  /// In en, this message translates to:
  /// **'Add repository'**
  String get onboarding_add;

  /// No description provided for @onboarding_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboarding_skip;

  /// No description provided for @onboarding_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_continue;

  /// No description provided for @onboarding_later.
  ///
  /// In en, this message translates to:
  /// **'You can add one later in Settings, under Browse.'**
  String get onboarding_later;

  /// No description provided for @onboarding_replay.
  ///
  /// In en, this message translates to:
  /// **'Show the welcome screen'**
  String get onboarding_replay;

  /// No description provided for @onboarding_replay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens the first-run screen again, the one a new install starts on.'**
  String get onboarding_replay_subtitle;

  /// No description provided for @missing_source_check_title.
  ///
  /// In en, this message translates to:
  /// **'Check for missing sources'**
  String get missing_source_check_title;

  /// No description provided for @missing_source_check_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Find library entries whose extension isn\'t installed - restoring a backup can leave entries pointing at a source you never installed on this device.'**
  String get missing_source_check_subtitle;

  /// No description provided for @missing_source_check_none_found.
  ///
  /// In en, this message translates to:
  /// **'Every library entry\'s source is installed.'**
  String get missing_source_check_none_found;

  /// No description provided for @missing_source_check_result_title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source missing} other{{count} sources missing}}'**
  String missing_source_check_result_title(int count);

  /// No description provided for @global_search_no_sources.
  ///
  /// In en, this message translates to:
  /// **'No {itemType} sources are installed.'**
  String global_search_no_sources(String itemType);

  /// No description provided for @global_search_no_sources_hint.
  ///
  /// In en, this message translates to:
  /// **'Add a repository under Browse, then install an extension for it.'**
  String get global_search_no_sources_hint;

  /// No description provided for @global_search_only_pinned.
  ///
  /// In en, this message translates to:
  /// **'You have {count, plural, =1{1 source} other{{count} sources}} for this, but only pinned ones are searched.'**
  String global_search_only_pinned(int count);

  /// No description provided for @global_search_only_pinned_hint.
  ///
  /// In en, this message translates to:
  /// **'Pin one, or turn off \"Only include pinned sources\" in Browse settings.'**
  String get global_search_only_pinned_hint;

  /// No description provided for @global_search_all_nsfw.
  ///
  /// In en, this message translates to:
  /// **'Every source you have for this is marked NSFW, and those are hidden.'**
  String get global_search_all_nsfw;

  /// No description provided for @global_search_all_nsfw_hint.
  ///
  /// In en, this message translates to:
  /// **'Turn on NSFW sources in Browse settings to search them.'**
  String get global_search_all_nsfw_hint;

  /// No description provided for @missing_source_check_result_message.
  ///
  /// In en, this message translates to:
  /// **'These library entries point at a source that isn\'t installed on this device. Tap one to migrate it to an installed source, install the matching extension, or use \"Delete a source & its manga\" to remove them.'**
  String get missing_source_check_result_message;

  /// No description provided for @related_titles.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get related_titles;

  /// No description provided for @related_none.
  ///
  /// In en, this message translates to:
  /// **'Nothing related was found for this title.'**
  String get related_none;

  /// No description provided for @relation_adaptation.
  ///
  /// In en, this message translates to:
  /// **'Adaptation'**
  String get relation_adaptation;

  /// No description provided for @relation_sequel.
  ///
  /// In en, this message translates to:
  /// **'Sequel'**
  String get relation_sequel;

  /// No description provided for @relation_prequel.
  ///
  /// In en, this message translates to:
  /// **'Prequel'**
  String get relation_prequel;

  /// No description provided for @relation_parent.
  ///
  /// In en, this message translates to:
  /// **'Parent story'**
  String get relation_parent;

  /// No description provided for @relation_side_story.
  ///
  /// In en, this message translates to:
  /// **'Side story'**
  String get relation_side_story;

  /// No description provided for @relation_spin_off.
  ///
  /// In en, this message translates to:
  /// **'Spin-off'**
  String get relation_spin_off;

  /// No description provided for @relation_alternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative version'**
  String get relation_alternative;

  /// No description provided for @auto_library_update.
  ///
  /// In en, this message translates to:
  /// **'Automatic library updates'**
  String get auto_library_update;

  /// No description provided for @auto_library_update_never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get auto_library_update_never;

  /// No description provided for @auto_library_update_12_hours.
  ///
  /// In en, this message translates to:
  /// **'Every 12 hours'**
  String get auto_library_update_12_hours;

  /// No description provided for @auto_library_update_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get auto_library_update_daily;

  /// No description provided for @auto_library_update_2_days.
  ///
  /// In en, this message translates to:
  /// **'Every 2 days'**
  String get auto_library_update_2_days;

  /// No description provided for @auto_library_update_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get auto_library_update_weekly;

  /// No description provided for @auto_library_update_wifi_only.
  ///
  /// In en, this message translates to:
  /// **'Only on Wi-Fi'**
  String get auto_library_update_wifi_only;

  /// No description provided for @auto_library_update_wifi_only_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip the scheduled update while on mobile data.'**
  String get auto_library_update_wifi_only_subtitle;

  /// No description provided for @library_update_restrictions.
  ///
  /// In en, this message translates to:
  /// **'Skip when updating'**
  String get library_update_restrictions;

  /// No description provided for @library_update_skip_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed series'**
  String get library_update_skip_completed;

  /// No description provided for @library_update_skip_unread.
  ///
  /// In en, this message translates to:
  /// **'Series with unread chapters'**
  String get library_update_skip_unread;

  /// No description provided for @library_update_skip_not_started.
  ///
  /// In en, this message translates to:
  /// **'Series not started'**
  String get library_update_skip_not_started;

  /// No description provided for @library_update_restrictions_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies to every library update. Categories set to skip updates are also left out when the whole library is updated.'**
  String get library_update_restrictions_subtitle;

  /// No description provided for @library_update_restrictions_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get library_update_restrictions_none;

  /// No description provided for @padding.
  ///
  /// In en, this message translates to:
  /// **'Padding'**
  String get padding;

  /// No description provided for @page_mode.
  ///
  /// In en, this message translates to:
  /// **'Page mode'**
  String get page_mode;

  /// No description provided for @single_page.
  ///
  /// In en, this message translates to:
  /// **'Single page'**
  String get single_page;

  /// No description provided for @double_page.
  ///
  /// In en, this message translates to:
  /// **'Double page'**
  String get double_page;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @theme_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_dark;

  /// No description provided for @theme_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_light;

  /// No description provided for @theme_black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get theme_black;

  /// No description provided for @theme_sepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get theme_sepia;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @chapter_swipe_actions.
  ///
  /// In en, this message translates to:
  /// **'Chapter swipe actions'**
  String get chapter_swipe_actions;

  /// No description provided for @chapter_swipe_start.
  ///
  /// In en, this message translates to:
  /// **'Swipe right'**
  String get chapter_swipe_start;

  /// No description provided for @chapter_swipe_end.
  ///
  /// In en, this message translates to:
  /// **'Swipe left'**
  String get chapter_swipe_end;

  /// No description provided for @chapter_swipe_toggle_bookmark.
  ///
  /// In en, this message translates to:
  /// **'Toggle bookmark'**
  String get chapter_swipe_toggle_bookmark;

  /// No description provided for @chapter_swipe_toggle_read.
  ///
  /// In en, this message translates to:
  /// **'Toggle read'**
  String get chapter_swipe_toggle_read;

  /// No description provided for @chapter_swipe_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get chapter_swipe_download;

  /// No description provided for @chapter_swipe_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get chapter_swipe_disabled;

  /// No description provided for @update_errors.
  ///
  /// In en, this message translates to:
  /// **'Update errors'**
  String get update_errors;

  /// No description provided for @no_update_errors.
  ///
  /// In en, this message translates to:
  /// **'No update errors'**
  String get no_update_errors;

  /// No description provided for @clear_all.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clear_all;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @previous_episode.
  ///
  /// In en, this message translates to:
  /// **'Previous episode'**
  String get previous_episode;

  /// No description provided for @clear_logs.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get clear_logs;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// No description provided for @color_yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get color_yellow;

  /// No description provided for @color_cyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get color_cyan;

  /// No description provided for @color_green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get color_green;

  /// No description provided for @color_orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get color_orange;

  /// No description provided for @continue_watching.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get continue_watching;

  /// No description provided for @search_your_anime.
  ///
  /// In en, this message translates to:
  /// **'Search your anime'**
  String get search_your_anime;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @hidden_categories.
  ///
  /// In en, this message translates to:
  /// **'Hidden categories'**
  String get hidden_categories;

  /// No description provided for @new_category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get new_category;

  /// No description provided for @local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local;

  /// No description provided for @tv_home_rows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get tv_home_rows;

  /// No description provided for @genre_rows.
  ///
  /// In en, this message translates to:
  /// **'Genre rows'**
  String get genre_rows;

  /// No description provided for @share_backup_file.
  ///
  /// In en, this message translates to:
  /// **'Share Mangayomi backup file'**
  String get share_backup_file;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @migrate_source.
  ///
  /// In en, this message translates to:
  /// **'Migrate source'**
  String get migrate_source;

  /// No description provided for @cloudflare_bypass_proxy.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare bypass proxy'**
  String get cloudflare_bypass_proxy;

  /// No description provided for @custom_doh_url.
  ///
  /// In en, this message translates to:
  /// **'Custom DoH URL'**
  String get custom_doh_url;

  /// No description provided for @custom_doh_url_helper.
  ///
  /// In en, this message translates to:
  /// **'Must be an https DoH (JSON) endpoint'**
  String get custom_doh_url_helper;

  /// No description provided for @anime_only_tv_layout.
  ///
  /// In en, this message translates to:
  /// **'Anime-only TV layout'**
  String get anime_only_tv_layout;

  /// No description provided for @anime_only_beta.
  ///
  /// In en, this message translates to:
  /// **'Anime only (beta)'**
  String get anime_only_beta;

  /// No description provided for @tv_home_beta.
  ///
  /// In en, this message translates to:
  /// **'TV home (beta)'**
  String get tv_home_beta;

  /// No description provided for @tv_player_beta.
  ///
  /// In en, this message translates to:
  /// **'TV player (beta)'**
  String get tv_player_beta;

  /// No description provided for @mark_as_read.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get mark_as_read;

  /// No description provided for @mark_as_unread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get mark_as_unread;

  /// No description provided for @mark_as_seen.
  ///
  /// In en, this message translates to:
  /// **'Mark as watched'**
  String get mark_as_seen;

  /// No description provided for @mark_as_unseen.
  ///
  /// In en, this message translates to:
  /// **'Mark as unwatched'**
  String get mark_as_unseen;

  /// No description provided for @mark_previous_as_seen.
  ///
  /// In en, this message translates to:
  /// **'Mark previous as watched'**
  String get mark_previous_as_seen;

  /// No description provided for @mark_all_as_seen.
  ///
  /// In en, this message translates to:
  /// **'Mark all as watched'**
  String get mark_all_as_seen;

  /// No description provided for @marked_as_unread.
  ///
  /// In en, this message translates to:
  /// **'Marked as unread'**
  String get marked_as_unread;

  /// No description provided for @marked_as_seen.
  ///
  /// In en, this message translates to:
  /// **'Marked as watched'**
  String get marked_as_seen;

  /// No description provided for @marked_as_unseen.
  ///
  /// In en, this message translates to:
  /// **'Marked as unwatched'**
  String get marked_as_unseen;

  /// No description provided for @titles_marked_seen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title marked as watched} other{{count} titles marked as watched}}'**
  String titles_marked_seen(int count);

  /// No description provided for @titles_marked_unseen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title marked as unwatched} other{{count} titles marked as unwatched}}'**
  String titles_marked_unseen(int count);

  /// No description provided for @delete_downloads_question.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this download?} other{Delete these {count} downloads?}}'**
  String delete_downloads_question(int count);

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @remove_bookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get remove_bookmark;

  /// No description provided for @previous_chapter.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get previous_chapter;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @go_forward.
  ///
  /// In en, this message translates to:
  /// **'Go forward'**
  String get go_forward;

  /// No description provided for @invert_selection.
  ///
  /// In en, this message translates to:
  /// **'Invert selection'**
  String get invert_selection;

  /// No description provided for @select_between.
  ///
  /// In en, this message translates to:
  /// **'Select between'**
  String get select_between;

  /// No description provided for @show_password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get show_password;

  /// No description provided for @hide_password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hide_password;

  /// No description provided for @always_on_top.
  ///
  /// In en, this message translates to:
  /// **'Always on top'**
  String get always_on_top;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @exit_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get exit_fullscreen;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @switch_tracker.
  ///
  /// In en, this message translates to:
  /// **'Switch tracker'**
  String get switch_tracker;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @show_category.
  ///
  /// In en, this message translates to:
  /// **'Show category'**
  String get show_category;

  /// No description provided for @hide_category.
  ///
  /// In en, this message translates to:
  /// **'Hide category'**
  String get hide_category;

  /// No description provided for @skip_updates.
  ///
  /// In en, this message translates to:
  /// **'Skip when updating the library'**
  String get skip_updates;

  /// No description provided for @show_repository.
  ///
  /// In en, this message translates to:
  /// **'Show repository'**
  String get show_repository;

  /// No description provided for @hide_repository.
  ///
  /// In en, this message translates to:
  /// **'Hide repository'**
  String get hide_repository;

  /// No description provided for @set_as_default.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get set_as_default;

  /// No description provided for @change_display_mode.
  ///
  /// In en, this message translates to:
  /// **'Change display mode'**
  String get change_display_mode;

  /// No description provided for @back_to_results.
  ///
  /// In en, this message translates to:
  /// **'Back to results'**
  String get back_to_results;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @group_nav_destinations.
  ///
  /// In en, this message translates to:
  /// **'Group the navigation'**
  String get group_nav_destinations;

  /// No description provided for @group_nav_destinations_subtitle.
  ///
  /// In en, this message translates to:
  /// **'One Library tab with a switcher for manga, anime and novels, and one Activity tab for updates and history'**
  String get group_nav_destinations_subtitle;

  /// No description provided for @continue_reading.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_reading;

  /// No description provided for @show_continue_shelf.
  ///
  /// In en, this message translates to:
  /// **'Show the Continue row'**
  String get show_continue_shelf;

  /// No description provided for @show_active_filters.
  ///
  /// In en, this message translates to:
  /// **'Show active filters'**
  String get show_active_filters;

  /// No description provided for @excluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get excluded;

  /// No description provided for @remove_filter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get remove_filter;

  /// No description provided for @current_chapter.
  ///
  /// In en, this message translates to:
  /// **'Current chapter'**
  String get current_chapter;

  /// No description provided for @current_episode.
  ///
  /// In en, this message translates to:
  /// **'Current episode'**
  String get current_episode;

  /// No description provided for @series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @chapters_read.
  ///
  /// In en, this message translates to:
  /// **'Chapters read'**
  String get chapters_read;

  /// No description provided for @read_or_seen.
  ///
  /// In en, this message translates to:
  /// **'Read or seen'**
  String get read_or_seen;

  /// No description provided for @time_spent.
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get time_spent;

  /// No description provided for @search_settings.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get search_settings;

  /// No description provided for @search_settings_hint.
  ///
  /// In en, this message translates to:
  /// **'Type a setting\'s name, or a word from its description'**
  String get search_settings_hint;

  /// No description provided for @reading_mode_for.
  ///
  /// In en, this message translates to:
  /// **'Reading mode for {name}'**
  String reading_mode_for(String name);

  /// No description provided for @default_is.
  ///
  /// In en, this message translates to:
  /// **'Default: {name}'**
  String default_is(String name);

  /// No description provided for @use_default.
  ///
  /// In en, this message translates to:
  /// **'Use the default'**
  String get use_default;

  /// No description provided for @is_the_default.
  ///
  /// In en, this message translates to:
  /// **'This is your default reading mode'**
  String get is_the_default;

  /// No description provided for @page_layout.
  ///
  /// In en, this message translates to:
  /// **'Page layout and zoom'**
  String get page_layout;

  /// No description provided for @reader_section_mode_summary.
  ///
  /// In en, this message translates to:
  /// **'Default mode, scale, background, preloading, fullscreen'**
  String get reader_section_mode_summary;

  /// No description provided for @reader_section_layout_summary.
  ///
  /// In en, this message translates to:
  /// **'Wide pages, double pages, landscape zoom'**
  String get reader_section_layout_summary;

  /// No description provided for @reader_section_navigation_summary.
  ///
  /// In en, this message translates to:
  /// **'Tap zones, layout, hiding the menu, page flash'**
  String get reader_section_navigation_summary;

  /// No description provided for @reader_section_swipe_summary.
  ///
  /// In en, this message translates to:
  /// **'What swiping a chapter does in a list'**
  String get reader_section_swipe_summary;

  /// No description provided for @all_reader_settings.
  ///
  /// In en, this message translates to:
  /// **'All reader settings'**
  String get all_reader_settings;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @removed_from_history.
  ///
  /// In en, this message translates to:
  /// **'Removed from history'**
  String get removed_from_history;

  /// No description provided for @n_new_chapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new chapter} other{{count} new chapters}}'**
  String n_new_chapters(int count);

  /// No description provided for @page_color_white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get page_color_white;

  /// No description provided for @page_color_black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get page_color_black;

  /// No description provided for @page_color_night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get page_color_night;

  /// No description provided for @page_color_sepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get page_color_sepia;

  /// No description provided for @page_color_coffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get page_color_coffee;

  /// No description provided for @page_color_silver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get page_color_silver;

  /// No description provided for @page_color_graphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get page_color_graphite;

  /// No description provided for @page_color_mist.
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get page_color_mist;

  /// No description provided for @page_color_paper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get page_color_paper;

  /// No description provided for @page_color_sky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get page_color_sky;

  /// No description provided for @page_color_mint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get page_color_mint;

  /// No description provided for @page_color_honey.
  ///
  /// In en, this message translates to:
  /// **'Honey'**
  String get page_color_honey;

  /// No description provided for @next_episode_in.
  ///
  /// In en, this message translates to:
  /// **'Next episode in {seconds} s'**
  String next_episode_in(int seconds);

  /// No description provided for @stay_on_this_episode.
  ///
  /// In en, this message translates to:
  /// **'Stay on this episode'**
  String get stay_on_this_episode;

  /// No description provided for @got_it.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get got_it;

  /// No description provided for @gesture_brightness.
  ///
  /// In en, this message translates to:
  /// **'Slide up or down on the left for brightness'**
  String get gesture_brightness;

  /// No description provided for @gesture_volume.
  ///
  /// In en, this message translates to:
  /// **'Slide up or down on the right for volume'**
  String get gesture_volume;

  /// No description provided for @gesture_double_tap_skip.
  ///
  /// In en, this message translates to:
  /// **'Double-tap a side to skip back or ahead'**
  String get gesture_double_tap_skip;

  /// No description provided for @gesture_drag_seek.
  ///
  /// In en, this message translates to:
  /// **'Drag sideways to move through the video'**
  String get gesture_drag_seek;

  /// No description provided for @gesture_long_press_speed.
  ///
  /// In en, this message translates to:
  /// **'Press and hold to speed up'**
  String get gesture_long_press_speed;

  /// No description provided for @tap_to_continue.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to continue'**
  String get tap_to_continue;

  /// No description provided for @empty_library_hint.
  ///
  /// In en, this message translates to:
  /// **'Find a series in Browse and add it to your library.'**
  String get empty_library_hint;

  /// No description provided for @more_filters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get more_filters;

  /// No description provided for @resume_all_downloads.
  ///
  /// In en, this message translates to:
  /// **'Resume all downloads'**
  String get resume_all_downloads;

  /// No description provided for @download_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get download_failed;

  /// No description provided for @download_all.
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get download_all;

  /// No description provided for @n_chapters_queued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter queued} other{{count} chapters queued}}'**
  String n_chapters_queued(int count);

  /// No description provided for @n_selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String n_selected(int count);

  /// No description provided for @settings_general_summary.
  ///
  /// In en, this message translates to:
  /// **'Library updates, network'**
  String get settings_general_summary;

  /// No description provided for @settings_appearance_summary.
  ///
  /// In en, this message translates to:
  /// **'Theme, palette, navigation, type'**
  String get settings_appearance_summary;

  /// No description provided for @settings_novel_reader_summary.
  ///
  /// In en, this message translates to:
  /// **'Font, page color, read aloud'**
  String get settings_novel_reader_summary;

  /// No description provided for @settings_player_summary.
  ///
  /// In en, this message translates to:
  /// **'Playback, subtitles, audio, decoder'**
  String get settings_player_summary;

  /// No description provided for @settings_downloads_summary.
  ///
  /// In en, this message translates to:
  /// **'Location, Wi-Fi only, simultaneous downloads'**
  String get settings_downloads_summary;

  /// No description provided for @settings_tracking_summary.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList, AniList, Kitsu and more'**
  String get settings_tracking_summary;

  /// No description provided for @settings_syncing_summary.
  ///
  /// In en, this message translates to:
  /// **'Keep your progress in step on your own server'**
  String get settings_syncing_summary;

  /// No description provided for @settings_browse_summary.
  ///
  /// In en, this message translates to:
  /// **'Extensions, repositories, sources'**
  String get settings_browse_summary;

  /// No description provided for @settings_security_summary.
  ///
  /// In en, this message translates to:
  /// **'App lock, secure screen'**
  String get settings_security_summary;

  /// No description provided for @settings_data_summary.
  ///
  /// In en, this message translates to:
  /// **'Backups, library maintenance, cache'**
  String get settings_data_summary;

  /// No description provided for @settings_about_summary.
  ///
  /// In en, this message translates to:
  /// **'Version, updates, error reports'**
  String get settings_about_summary;

  /// No description provided for @minutes_left.
  ///
  /// In en, this message translates to:
  /// **'≈ {minutes} min left'**
  String minutes_left(int minutes);

  /// No description provided for @group_playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get group_playback;

  /// No description provided for @group_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get group_subtitles;

  /// No description provided for @group_screen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get group_screen;

  /// No description provided for @aniskip.
  ///
  /// In en, this message translates to:
  /// **'AniSkip'**
  String get aniskip;

  /// No description provided for @seconds_short.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds_short(int n);

  /// No description provided for @unknown_language_codes.
  ///
  /// In en, this message translates to:
  /// **'Unknown language code: {codes}'**
  String unknown_language_codes(String codes);

  /// No description provided for @group_network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get group_network;

  /// No description provided for @group_discord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get group_discord;

  /// No description provided for @invalid_url.
  ///
  /// In en, this message translates to:
  /// **'Enter a URL starting with {scheme}'**
  String invalid_url(String scheme);

  /// No description provided for @group_cleanup.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get group_cleanup;

  /// No description provided for @remove_entries_confirm.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Remove 1 entry and its history? This can\'t be undone.} other{Remove {n} entries and their history? This can\'t be undone.}}'**
  String remove_entries_confirm(int n);

  /// No description provided for @group_library_maintenance.
  ///
  /// In en, this message translates to:
  /// **'Library maintenance'**
  String get group_library_maintenance;

  /// No description provided for @group_diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get group_diagnostics;

  /// No description provided for @update_no_notes.
  ///
  /// In en, this message translates to:
  /// **'No release notes.'**
  String get update_no_notes;

  /// No description provided for @update_download_failed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String update_download_failed(String error);

  /// No description provided for @update_network_error.
  ///
  /// In en, this message translates to:
  /// **'Network error while downloading.'**
  String get update_network_error;

  /// No description provided for @update_write_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t write the APK file.'**
  String get update_write_failed;

  /// No description provided for @update_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get update_later;

  /// No description provided for @update_installed_version.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get update_installed_version;

  /// No description provided for @update_new_version.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get update_new_version;

  /// No description provided for @update_published.
  ///
  /// In en, this message translates to:
  /// **'Published on {date}'**
  String update_published(String date);

  /// No description provided for @update_pre_release.
  ///
  /// In en, this message translates to:
  /// **'Pre-release'**
  String get update_pre_release;

  /// No description provided for @update_notes_features.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get update_notes_features;

  /// No description provided for @update_notes_fixes.
  ///
  /// In en, this message translates to:
  /// **'Fixes'**
  String get update_notes_fixes;

  /// No description provided for @update_notes_other.
  ///
  /// In en, this message translates to:
  /// **'Improvements'**
  String get update_notes_other;

  /// No description provided for @update_hint_install.
  ///
  /// In en, this message translates to:
  /// **'The app downloads the update, then Android asks you to confirm the installation. Your library stays as it is.'**
  String get update_hint_install;

  /// No description provided for @update_hint_browser.
  ///
  /// In en, this message translates to:
  /// **'The release page opens in your browser: download the file for your system from there, then install it.'**
  String get update_hint_browser;

  /// No description provided for @update_hint_ios.
  ///
  /// In en, this message translates to:
  /// **'The release page opens in your browser: download the .ipa file from there, then sign and install it.'**
  String get update_hint_ios;

  /// No description provided for @update_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get update_downloading;

  /// No description provided for @update_installing.
  ///
  /// In en, this message translates to:
  /// **'Opening the installer…'**
  String get update_installing;

  /// No description provided for @update_install_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the installer.'**
  String get update_install_failed;

  /// No description provided for @update_browser_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser.'**
  String get update_browser_failed;

  /// No description provided for @deselect_all.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselect_all;

  /// No description provided for @update_failed_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry couldn\'t be updated} other{{count} entries couldn\'t be updated}}'**
  String update_failed_count(int count);

  /// No description provided for @sort_ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sort_ascending;

  /// No description provided for @sort_descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sort_descending;

  /// No description provided for @not_downloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get not_downloaded;

  /// No description provided for @n_tracked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing tracked yet} =1{1 entry tracked} other{{count} entries tracked}}'**
  String n_tracked(int count);

  /// No description provided for @no_tracker_connected.
  ///
  /// In en, this message translates to:
  /// **'No tracker connected'**
  String get no_tracker_connected;

  /// No description provided for @no_tracker_connected_message.
  ///
  /// In en, this message translates to:
  /// **'Log in to a service in Settings › Tracking to see its lists here.'**
  String get no_tracker_connected_message;

  /// No description provided for @edit_metadata.
  ///
  /// In en, this message translates to:
  /// **'Edit metadata'**
  String get edit_metadata;

  /// No description provided for @group_modes.
  ///
  /// In en, this message translates to:
  /// **'Modes'**
  String get group_modes;

  /// No description provided for @group_app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get group_app;

  /// No description provided for @group_sources_services.
  ///
  /// In en, this message translates to:
  /// **'Sources and services'**
  String get group_sources_services;

  /// No description provided for @n_sources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sources} =1{1 source} other{{count} sources}}'**
  String n_sources(int count);

  /// No description provided for @tv_player_beta_subtitle.
  ///
  /// In en, this message translates to:
  /// **'On: the player made for the TV remote. Off: the original player.'**
  String get tv_player_beta_subtitle;

  /// No description provided for @anime_only_beta_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide manga and novels across the app. Turn off to show everything.'**
  String get anime_only_beta_subtitle;

  /// No description provided for @download_queue_start_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the download queue: {error}'**
  String download_queue_start_failed(String error);

  /// No description provided for @group_interface.
  ///
  /// In en, this message translates to:
  /// **'Interface'**
  String get group_interface;

  /// No description provided for @group_navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get group_navigation;

  /// No description provided for @tv_home_beta_subtitle.
  ///
  /// In en, this message translates to:
  /// **'An anime home in rows (continue, new episodes, categories) instead of the flat grid'**
  String get tv_home_beta_subtitle;

  /// No description provided for @cloudflare_bypass_proxy_hint.
  ///
  /// In en, this message translates to:
  /// **'Optional FlareSolverr or Byparr address'**
  String get cloudflare_bypass_proxy_hint;

  /// No description provided for @cloudflare_bypass_proxy_message.
  ///
  /// In en, this message translates to:
  /// **'A FlareSolverr or Byparr endpoint. Leave empty to turn it off.'**
  String get cloudflare_bypass_proxy_message;

  /// No description provided for @group_explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get group_explore;

  /// No description provided for @explore_recommendations_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Titles like this one'**
  String get explore_recommendations_subtitle;

  /// No description provided for @explore_related_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Its adaptations, spin-offs and other versions'**
  String get explore_related_subtitle;

  /// No description provided for @explore_watch_order_subtitle.
  ///
  /// In en, this message translates to:
  /// **'The order to watch the whole story in'**
  String get explore_watch_order_subtitle;

  /// No description provided for @explore_sequels_subtitle.
  ///
  /// In en, this message translates to:
  /// **'What comes after, from your tracker'**
  String get explore_sequels_subtitle;

  /// No description provided for @tap_zone_menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get tap_zone_menu;

  /// No description provided for @tap_zone_previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tap_zone_previous;

  /// No description provided for @tap_zone_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tap_zone_next;

  /// No description provided for @back_to_series.
  ///
  /// In en, this message translates to:
  /// **'Back to the series'**
  String get back_to_series;

  /// No description provided for @keyboard_shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keyboard_shortcuts;

  /// No description provided for @shortcut_previous_page.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get shortcut_previous_page;

  /// No description provided for @shortcut_next_page.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get shortcut_next_page;

  /// No description provided for @shortcut_toggle_bars.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the bars'**
  String get shortcut_toggle_bars;

  /// No description provided for @shortcut_zoom_in.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get shortcut_zoom_in;

  /// No description provided for @shortcut_zoom_out.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get shortcut_zoom_out;

  /// No description provided for @shortcut_zoom_reset.
  ///
  /// In en, this message translates to:
  /// **'Fit the page'**
  String get shortcut_zoom_reset;

  /// No description provided for @shortcut_wheel_zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom with the mouse'**
  String get shortcut_wheel_zoom;

  /// No description provided for @mouse_wheel.
  ///
  /// In en, this message translates to:
  /// **'Wheel'**
  String get mouse_wheel;

  /// No description provided for @shortcut_leave.
  ///
  /// In en, this message translates to:
  /// **'Leave the reader'**
  String get shortcut_leave;

  /// No description provided for @shortcut_show.
  ///
  /// In en, this message translates to:
  /// **'Show these shortcuts'**
  String get shortcut_show;

  /// No description provided for @color_red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get color_red;

  /// No description provided for @color_blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get color_blue;

  /// No description provided for @color_opacity.
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get color_opacity;

  /// No description provided for @volume_keys_paging.
  ///
  /// In en, this message translates to:
  /// **'Turn pages with the volume buttons'**
  String get volume_keys_paging;

  /// No description provided for @volume_keys_paging_ios.
  ///
  /// In en, this message translates to:
  /// **'The volume is held at half while reading, so both buttons work, and comes back as it was when you leave.'**
  String get volume_keys_paging_ios;

  /// No description provided for @volume_keys_inverted.
  ///
  /// In en, this message translates to:
  /// **'Invert the volume buttons'**
  String get volume_keys_inverted;

  /// No description provided for @reader_orientation.
  ///
  /// In en, this message translates to:
  /// **'Screen orientation'**
  String get reader_orientation;

  /// No description provided for @orientation_free.
  ///
  /// In en, this message translates to:
  /// **'Follow the device'**
  String get orientation_free;

  /// No description provided for @orientation_portrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get orientation_portrait;

  /// No description provided for @orientation_landscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get orientation_landscape;

  /// No description provided for @screen_brightness.
  ///
  /// In en, this message translates to:
  /// **'Screen brightness'**
  String get screen_brightness;

  /// No description provided for @screen_brightness_system.
  ///
  /// In en, this message translates to:
  /// **'Follows the system'**
  String get screen_brightness_system;

  /// No description provided for @shortcut_play_pause.
  ///
  /// In en, this message translates to:
  /// **'Play or pause'**
  String get shortcut_play_pause;

  /// No description provided for @shortcut_seek_back.
  ///
  /// In en, this message translates to:
  /// **'Back {n} s'**
  String shortcut_seek_back(int n);

  /// No description provided for @shortcut_seek_forward.
  ///
  /// In en, this message translates to:
  /// **'Forward {n} s'**
  String shortcut_seek_forward(int n);

  /// No description provided for @shortcut_volume_up.
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get shortcut_volume_up;

  /// No description provided for @shortcut_volume_down.
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get shortcut_volume_down;

  /// No description provided for @shortcut_mute.
  ///
  /// In en, this message translates to:
  /// **'Mute or unmute'**
  String get shortcut_mute;

  /// No description provided for @shortcut_skip_intro.
  ///
  /// In en, this message translates to:
  /// **'Skip the intro ({n} s)'**
  String shortcut_skip_intro(int n);

  /// No description provided for @shortcut_previous_frame.
  ///
  /// In en, this message translates to:
  /// **'Previous frame'**
  String get shortcut_previous_frame;

  /// No description provided for @shortcut_next_frame.
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get shortcut_next_frame;

  /// No description provided for @shortcut_shaders.
  ///
  /// In en, this message translates to:
  /// **'Anime4K shaders'**
  String get shortcut_shaders;

  /// No description provided for @shortcut_shaders_off.
  ///
  /// In en, this message translates to:
  /// **'Shaders off'**
  String get shortcut_shaders_off;

  /// No description provided for @autoplay_next.
  ///
  /// In en, this message translates to:
  /// **'Autoplay next episode'**
  String get autoplay_next;

  /// No description provided for @subtitle_preview_sample.
  ///
  /// In en, this message translates to:
  /// **'The journey goes on.'**
  String get subtitle_preview_sample;

  /// No description provided for @text_style.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get text_style;

  /// No description provided for @code_editor.
  ///
  /// In en, this message translates to:
  /// **'Code editor'**
  String get code_editor;

  /// No description provided for @code_view_code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code_view_code;

  /// No description provided for @code_view_test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get code_view_test;

  /// No description provided for @code_view_console.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get code_view_console;

  /// No description provided for @code_function.
  ///
  /// In en, this message translates to:
  /// **'Function'**
  String get code_function;

  /// No description provided for @code_page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get code_page;

  /// No description provided for @code_query.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get code_query;

  /// No description provided for @code_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get code_url;

  /// No description provided for @code_html.
  ///
  /// In en, this message translates to:
  /// **'HTML'**
  String get code_html;

  /// No description provided for @code_execute.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get code_execute;

  /// No description provided for @code_executing.
  ///
  /// In en, this message translates to:
  /// **'Running…'**
  String get code_executing;

  /// No description provided for @code_no_result.
  ///
  /// In en, this message translates to:
  /// **'No result yet'**
  String get code_no_result;

  /// No description provided for @code_no_result_message.
  ///
  /// In en, this message translates to:
  /// **'Run a function to see what it returns.'**
  String get code_no_result_message;

  /// No description provided for @code_console.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get code_console;

  /// No description provided for @code_no_logs.
  ///
  /// In en, this message translates to:
  /// **'No logs yet'**
  String get code_no_logs;

  /// No description provided for @tv_empty_anime_library.
  ///
  /// In en, this message translates to:
  /// **'Your anime library is empty'**
  String get tv_empty_anime_library;

  /// No description provided for @tv_empty_anime_library_hint.
  ///
  /// In en, this message translates to:
  /// **'Add anime from Browse to fill your home'**
  String get tv_empty_anime_library_hint;

  /// No description provided for @browse_anime.
  ///
  /// In en, this message translates to:
  /// **'Browse anime'**
  String get browse_anime;

  /// No description provided for @no_episodes_yet.
  ///
  /// In en, this message translates to:
  /// **'No episodes yet'**
  String get no_episodes_yet;

  /// No description provided for @filler.
  ///
  /// In en, this message translates to:
  /// **'Filler'**
  String get filler;

  /// No description provided for @obsolete.
  ///
  /// In en, this message translates to:
  /// **'Obsolete'**
  String get obsolete;

  /// No description provided for @every_n_days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every day} other{Every {n} days}}'**
  String every_n_days(int n);

  /// No description provided for @update_interval_unknown.
  ///
  /// In en, this message translates to:
  /// **'No estimate'**
  String get update_interval_unknown;

  /// No description provided for @group_reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get group_reading;

  /// No description provided for @group_reading_watching.
  ///
  /// In en, this message translates to:
  /// **'Reading and watching'**
  String get group_reading_watching;

  /// No description provided for @novel_reader.
  ///
  /// In en, this message translates to:
  /// **'Novel reader'**
  String get novel_reader;

  /// No description provided for @all_languages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get all_languages;

  /// No description provided for @calendar_format_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendar_format_month;

  /// No description provided for @calendar_format_two_weeks.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get calendar_format_two_weeks;

  /// No description provided for @calendar_format_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendar_format_week;

  /// No description provided for @read_count.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read_count;

  /// No description provided for @watched_count.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get watched_count;

  /// No description provided for @source_code_error_title.
  ///
  /// In en, this message translates to:
  /// **'This source\'s code did not run'**
  String get source_code_error_title;

  /// No description provided for @source_code_error_failed.
  ///
  /// In en, this message translates to:
  /// **'{what} failed: the screen fell back so readers can go on'**
  String source_code_error_failed(String what);

  /// No description provided for @copy_error.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy_error;

  /// No description provided for @error_copied.
  ///
  /// In en, this message translates to:
  /// **'Error copied'**
  String get error_copied;

  /// No description provided for @no_categories_yet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get no_categories_yet;

  /// No description provided for @no_categories_yet_message.
  ///
  /// In en, this message translates to:
  /// **'Group your library into categories you name and order yourself.'**
  String get no_categories_yet_message;

  /// No description provided for @settings_keyboard_shortcuts_summary.
  ///
  /// In en, this message translates to:
  /// **'Rebind the reader and player keys'**
  String get settings_keyboard_shortcuts_summary;

  /// No description provided for @shortcut_reset_all.
  ///
  /// In en, this message translates to:
  /// **'Reset all shortcuts'**
  String get shortcut_reset_all;

  /// No description provided for @shortcut_press_key.
  ///
  /// In en, this message translates to:
  /// **'Press a key to replace the current ones…'**
  String get shortcut_press_key;

  /// No description provided for @shortcut_key_in_use.
  ///
  /// In en, this message translates to:
  /// **'Already used by: {action}'**
  String shortcut_key_in_use(String action);

  /// No description provided for @external_browser.
  ///
  /// In en, this message translates to:
  /// **'Open external links with'**
  String get external_browser;

  /// No description provided for @system_default.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get system_default;

  /// No description provided for @no_browsers_detected.
  ///
  /// In en, this message translates to:
  /// **'No browsers detected'**
  String get no_browsers_detected;

  /// No description provided for @on_this_device.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get on_this_device;

  /// No description provided for @local_tracking.
  ///
  /// In en, this message translates to:
  /// **'Track on this device'**
  String get local_tracking;

  /// No description provided for @local_tracking_desc.
  ///
  /// In en, this message translates to:
  /// **'Keep status, progress, score and dates for each series here, without an account. Nothing is sent anywhere. Turning it off keeps what it holds.'**
  String get local_tracking_desc;

  /// No description provided for @track_add_one.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get track_add_one;

  /// No description provided for @track_change_match.
  ///
  /// In en, this message translates to:
  /// **'Change match'**
  String get track_change_match;

  /// No description provided for @track_remove.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get track_remove;

  /// No description provided for @track_remove_local_msg.
  ///
  /// In en, this message translates to:
  /// **'Its status, progress, score and dates are deleted from this device.'**
  String get track_remove_local_msg;

  /// No description provided for @track_remove_online_msg.
  ///
  /// In en, this message translates to:
  /// **'The entry stays on {tracker}: only its link to this series is removed here.'**
  String track_remove_online_msg(String tracker);

  /// No description provided for @update_from_repo.
  ///
  /// In en, this message translates to:
  /// **'From {repo}'**
  String update_from_repo(String repo);

  /// No description provided for @update_from_other_repo.
  ///
  /// In en, this message translates to:
  /// **'Update from another repository?'**
  String get update_from_other_repo;

  /// No description provided for @update_from_other_repo_msg.
  ///
  /// In en, this message translates to:
  /// **'{name} was installed from {origin}. Version {version} comes from {other}: once it is installed, {name} takes its updates from {other}. Only go ahead if you trust that repository.'**
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  );

  /// No description provided for @update_all_foreign.
  ///
  /// In en, this message translates to:
  /// **'Some updates come from another repository'**
  String get update_all_foreign;

  /// No description provided for @update_all_foreign_msg.
  ///
  /// In en, this message translates to:
  /// **'Once updated, these extensions take their updates from the new repository. Only include them if you trust it.'**
  String get update_all_foreign_msg;

  /// No description provided for @update_all_skip_foreign.
  ///
  /// In en, this message translates to:
  /// **'Only from their own repository'**
  String get update_all_skip_foreign;

  /// No description provided for @device_sync.
  ///
  /// In en, this message translates to:
  /// **'Sync between your devices'**
  String get device_sync;

  /// No description provided for @device_sync_summary.
  ///
  /// In en, this message translates to:
  /// **'No server needed: one of your devices hosts, the others pair with it'**
  String get device_sync_summary;

  /// No description provided for @device_sync_host_section.
  ///
  /// In en, this message translates to:
  /// **'This device as host'**
  String get device_sync_host_section;

  /// No description provided for @device_sync_host.
  ///
  /// In en, this message translates to:
  /// **'Host sync on this device'**
  String get device_sync_host;

  /// No description provided for @device_sync_host_info.
  ///
  /// In en, this message translates to:
  /// **'Your other devices sync with this one over your local network or Tailscale, encrypted, and only once paired. Keep the app open on this device so they can sync.'**
  String get device_sync_host_info;

  /// No description provided for @device_sync_host_running.
  ///
  /// In en, this message translates to:
  /// **'Listening on port {port}'**
  String device_sync_host_running(String port);

  /// No description provided for @device_sync_host_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the host: {error}'**
  String device_sync_host_failed(String error);

  /// No description provided for @device_sync_add_device.
  ///
  /// In en, this message translates to:
  /// **'Add a device'**
  String get device_sync_add_device;

  /// No description provided for @device_sync_paired_devices.
  ///
  /// In en, this message translates to:
  /// **'Paired devices'**
  String get device_sync_paired_devices;

  /// No description provided for @device_sync_no_paired.
  ///
  /// In en, this message translates to:
  /// **'No device paired yet'**
  String get device_sync_no_paired;

  /// No description provided for @device_sync_paired_on.
  ///
  /// In en, this message translates to:
  /// **'Paired on {date}'**
  String device_sync_paired_on(String date);

  /// No description provided for @device_sync_forget_title.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String device_sync_forget_title(String name);

  /// No description provided for @device_sync_forget_message.
  ///
  /// In en, this message translates to:
  /// **'This device stops accepting it at once. It can pair again later with a new QR code.'**
  String get device_sync_forget_message;

  /// No description provided for @device_sync_join_section.
  ///
  /// In en, this message translates to:
  /// **'Join a host'**
  String get device_sync_join_section;

  /// No description provided for @device_sync_join_info.
  ///
  /// In en, this message translates to:
  /// **'Pair with the device that hosts sync. Its QR code is under Add a device on that device.'**
  String get device_sync_join_info;

  /// No description provided for @device_sync_scan.
  ///
  /// In en, this message translates to:
  /// **'Scan the host\'s QR code'**
  String get device_sync_scan;

  /// No description provided for @device_sync_paste.
  ///
  /// In en, this message translates to:
  /// **'Paste a pairing link'**
  String get device_sync_paste;

  /// No description provided for @device_sync_link.
  ///
  /// In en, this message translates to:
  /// **'Pairing link'**
  String get device_sync_link;

  /// No description provided for @device_sync_link_invalid.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a pairing link'**
  String get device_sync_link_invalid;

  /// No description provided for @device_sync_pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get device_sync_pair;

  /// No description provided for @device_sync_pairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing… accept this device on the host'**
  String get device_sync_pairing;

  /// No description provided for @device_sync_paired.
  ///
  /// In en, this message translates to:
  /// **'Paired with the host'**
  String get device_sync_paired;

  /// No description provided for @device_sync_wrong_code.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Show a new QR code on the host and try again.'**
  String get device_sync_wrong_code;

  /// No description provided for @device_sync_refused.
  ///
  /// In en, this message translates to:
  /// **'The host turned this device down, or the code expired.'**
  String get device_sync_refused;

  /// No description provided for @device_sync_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the host. Both devices need to be on the same network.'**
  String get device_sync_unreachable;

  /// No description provided for @device_sync_invite_info.
  ///
  /// In en, this message translates to:
  /// **'On the other device, open Settings → Sync → Sync between your devices and scan this code, or paste the link. It works once, for 5 minutes.'**
  String get device_sync_invite_info;

  /// No description provided for @device_sync_copy_link.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get device_sync_copy_link;

  /// No description provided for @device_sync_link_copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get device_sync_link_copied;

  /// No description provided for @device_sync_no_network.
  ///
  /// In en, this message translates to:
  /// **'This device isn\'t on a local network, so no other device can reach it.'**
  String get device_sync_no_network;

  /// No description provided for @device_sync_allow_title.
  ///
  /// In en, this message translates to:
  /// **'Allow this device?'**
  String get device_sync_allow_title;

  /// No description provided for @device_sync_allow_message.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" wants to sync with this device. Allow it only if it\'s yours.'**
  String device_sync_allow_message(String name);

  /// No description provided for @device_sync_allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get device_sync_allow;

  /// No description provided for @device_sync_deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get device_sync_deny;

  /// No description provided for @device_sync_switch_title.
  ///
  /// In en, this message translates to:
  /// **'Change what this device syncs with?'**
  String get device_sync_switch_title;

  /// No description provided for @device_sync_switch_message.
  ///
  /// In en, this message translates to:
  /// **'This device stops syncing with {server}. Nothing is deleted, here or there.'**
  String device_sync_switch_message(String server);

  /// No description provided for @device_sync_with_host.
  ///
  /// In en, this message translates to:
  /// **'Synced with the host at {server}'**
  String device_sync_with_host(String server);

  /// No description provided for @device_sync_with_this_device.
  ///
  /// In en, this message translates to:
  /// **'Synced with this device\'s host'**
  String get device_sync_with_this_device;

  /// No description provided for @device_sync_leave.
  ///
  /// In en, this message translates to:
  /// **'Stop syncing with the host'**
  String get device_sync_leave;

  /// No description provided for @device_sync_stop_host_title.
  ///
  /// In en, this message translates to:
  /// **'Stop hosting?'**
  String get device_sync_stop_host_title;

  /// No description provided for @device_sync_stop_host_message.
  ///
  /// In en, this message translates to:
  /// **'Your other devices can\'t sync until it\'s back on. What the host stored stays on this device.'**
  String get device_sync_stop_host_message;

  /// No description provided for @device_sync_scan_hint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on the host'**
  String get device_sync_scan_hint;

  /// No description provided for @sync_refused.
  ///
  /// In en, this message translates to:
  /// **'The sync was refused because of {what}. Update Mangayomi and the sync server, then try again.'**
  String sync_refused(String what);

  /// No description provided for @sync_rows_not_sent.
  ///
  /// In en, this message translates to:
  /// **'These items are too long to sync and were left out: {items}'**
  String sync_rows_not_sent(String items);

  /// No description provided for @missing_chapters_title.
  ///
  /// In en, this message translates to:
  /// **'Missing chapters'**
  String get missing_chapters_title;

  /// No description provided for @missing_episodes_title.
  ///
  /// In en, this message translates to:
  /// **'Missing episodes'**
  String get missing_episodes_title;

  /// No description provided for @missing_chapters_info.
  ///
  /// In en, this message translates to:
  /// **'No chapter of this series carries these numbers. The source may not have them, or may have numbered them differently.'**
  String get missing_chapters_info;

  /// No description provided for @missing_chapters_skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Chapter {numbers} is missing} other{Chapters {numbers} are missing}}'**
  String missing_chapters_skipped(int count, String numbers);

  /// No description provided for @missing_chapters_skipped_message.
  ///
  /// In en, this message translates to:
  /// **'The next chapter is {chapter}.'**
  String missing_chapters_skipped_message(String chapter);

  /// No description provided for @warn_missing_chapters.
  ///
  /// In en, this message translates to:
  /// **'Warn about missing chapters'**
  String get warn_missing_chapters;

  /// No description provided for @warn_missing_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Before going to the next chapter, say which chapter numbers it skips.'**
  String get warn_missing_chapters_subtitle;

  /// No description provided for @danmaku.
  ///
  /// In en, this message translates to:
  /// **'Danmaku'**
  String get danmaku;

  /// No description provided for @danmaku_failed.
  ///
  /// In en, this message translates to:
  /// **'Comments failed to load. Tap to try again.'**
  String get danmaku_failed;

  /// No description provided for @show_danmaku.
  ///
  /// In en, this message translates to:
  /// **'Show danmaku'**
  String get show_danmaku;

  /// No description provided for @show_danmaku_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bullet comments, where the source has them'**
  String get show_danmaku_subtitle;

  /// No description provided for @danmaku_outline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get danmaku_outline;

  /// No description provided for @danmaku_outline_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get danmaku_outline_none;

  /// No description provided for @danmaku_size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get danmaku_size;

  /// No description provided for @danmaku_area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get danmaku_area;

  /// No description provided for @danmaku_density.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get danmaku_density;

  /// No description provided for @danmaku_hide_spam.
  ///
  /// In en, this message translates to:
  /// **'Hide spam'**
  String get danmaku_hide_spam;

  /// No description provided for @danmaku_hide_types.
  ///
  /// In en, this message translates to:
  /// **'Hide comment types'**
  String get danmaku_hide_types;

  /// No description provided for @danmaku_scrolling.
  ///
  /// In en, this message translates to:
  /// **'Scrolling'**
  String get danmaku_scrolling;

  /// No description provided for @danmaku_top.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get danmaku_top;

  /// No description provided for @danmaku_bottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get danmaku_bottom;

  /// No description provided for @danmaku_repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get danmaku_repeats;

  /// No description provided for @include_danmaku.
  ///
  /// In en, this message translates to:
  /// **'Include danmaku'**
  String get include_danmaku;

  /// No description provided for @downloading_file.
  ///
  /// In en, this message translates to:
  /// **'Downloading the file…'**
  String get downloading_file;

  /// No description provided for @file_not_downloaded.
  ///
  /// In en, this message translates to:
  /// **'The file could not be downloaded. Check the connection and try again.'**
  String get file_not_downloaded;

  /// No description provided for @book_file_missing.
  ///
  /// In en, this message translates to:
  /// **'The file is not in “{folder}”: it was moved, renamed or deleted.'**
  String book_file_missing(String folder);

  /// No description provided for @local_title_missing.
  ///
  /// In en, this message translates to:
  /// **'Its files are not in “{folder}”: they were moved, renamed or deleted. Your progress is kept.'**
  String local_title_missing(String folder);

  /// No description provided for @local_missing_badge.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get local_missing_badge;

  /// No description provided for @add_new_books_to.
  ///
  /// In en, this message translates to:
  /// **'Add new books to'**
  String get add_new_books_to;

  /// No description provided for @keep_books_downloaded_tip.
  ///
  /// In en, this message translates to:
  /// **'Books in iCloud Drive may be removed from this device to save space and download again when opened. To keep them here, in Files touch and hold the folder and choose Keep Downloaded.'**
  String get keep_books_downloaded_tip;

  /// No description provided for @book_not_added.
  ///
  /// In en, this message translates to:
  /// **'“{folder}” can\'t be reached, so nothing was added. Pick the folder again under Settings, Downloads.'**
  String book_not_added(String folder);

  /// No description provided for @book_folder_not_set_up.
  ///
  /// In en, this message translates to:
  /// **'Not on this device: the folder “{folder}” isn\'t set up here. Add the folder this is in, and it opens.'**
  String book_folder_not_set_up(String folder);

  /// No description provided for @book_still_downloading.
  ///
  /// In en, this message translates to:
  /// **'iCloud is still downloading the file. Try again in a moment.'**
  String get book_still_downloading;

  /// No description provided for @local_icloud_download_failed.
  ///
  /// In en, this message translates to:
  /// **'iCloud couldn\'t download this book. Check the connection and try again.'**
  String get local_icloud_download_failed;

  /// No description provided for @book_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name} ({size})…'**
  String book_downloading(String name, String size);

  /// No description provided for @book_downloading_name.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}…'**
  String book_downloading_name(String name);

  /// No description provided for @book_format_unsupported.
  ///
  /// In en, this message translates to:
  /// **'{format} books aren\'t supported: {message}'**
  String book_format_unsupported(String format, String message);

  /// No description provided for @set_up_folders.
  ///
  /// In en, this message translates to:
  /// **'Set up folders'**
  String get set_up_folders;

  /// No description provided for @repick_folder.
  ///
  /// In en, this message translates to:
  /// **'Re-pick folder'**
  String get repick_folder;

  /// No description provided for @book_already_there.
  ///
  /// In en, this message translates to:
  /// **'Already in your books folder: {names}'**
  String book_already_there(String names);

  /// No description provided for @import_volumes_title.
  ///
  /// In en, this message translates to:
  /// **'Volumes of one title?'**
  String get import_volumes_title;

  /// No description provided for @import_volumes_msg.
  ///
  /// In en, this message translates to:
  /// **'These {count} files look like volumes of “{name}”. Add them as one title, or keep them as separate books.'**
  String import_volumes_msg(int count, String name);

  /// No description provided for @import_volumes_one.
  ///
  /// In en, this message translates to:
  /// **'One title'**
  String get import_volumes_one;

  /// No description provided for @import_volumes_separate.
  ///
  /// In en, this message translates to:
  /// **'Separate books'**
  String get import_volumes_separate;

  /// No description provided for @delete_local_files_msg.
  ///
  /// In en, this message translates to:
  /// **'{files} is deleted from its folder. It is gone on every device that shares the folder, and this can\'t be undone.'**
  String delete_local_files_msg(String files);

  /// No description provided for @added_to_library.
  ///
  /// In en, this message translates to:
  /// **'Added to the library'**
  String get added_to_library;

  /// No description provided for @adding_book.
  ///
  /// In en, this message translates to:
  /// **'Adding {name}…'**
  String adding_book(String name);

  /// No description provided for @book_open_failed.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be opened: {reason}'**
  String book_open_failed(String name, String reason);

  /// No description provided for @pick_folder_hint.
  ///
  /// In en, this message translates to:
  /// **'In the picker, go into the folder you want, then tap Open.'**
  String get pick_folder_hint;

  /// No description provided for @folders_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Folders can\'t be picked on this install'**
  String get folders_unavailable;

  /// No description provided for @folders_unavailable_why.
  ///
  /// In en, this message translates to:
  /// **'Your signing service signed Mangayomi as {signed}, while the app\'s own ID is {bundle}. iOS only lets an app open folders and files in place when the two match, so here folders can\'t be picked and opening a book from Files with Mangayomi fails. Put your books in Mangayomi\'s own folder instead (Files › On My iPhone › Mangayomi › local), which it reads by itself, or add them with Import.'**
  String folders_unavailable_why(String signed, String bundle);

  /// No description provided for @show_in_files.
  ///
  /// In en, this message translates to:
  /// **'Show in Files'**
  String get show_in_files;

  /// No description provided for @remove_from_library.
  ///
  /// In en, this message translates to:
  /// **'Remove from library'**
  String get remove_from_library;

  /// No description provided for @delete_file_everywhere.
  ///
  /// In en, this message translates to:
  /// **'Delete file everywhere'**
  String get delete_file_everywhere;

  /// No description provided for @delete_files.
  ///
  /// In en, this message translates to:
  /// **'Delete files'**
  String get delete_files;

  /// No description provided for @local_files_not_deleted.
  ///
  /// In en, this message translates to:
  /// **'Some files could not be deleted, so these stay in the library: {titles}'**
  String local_files_not_deleted(String titles);

  /// No description provided for @keep_on_this_device.
  ///
  /// In en, this message translates to:
  /// **'Keep on this device'**
  String get keep_on_this_device;

  /// No description provided for @also_delete_downloads.
  ///
  /// In en, this message translates to:
  /// **'Also delete their downloaded files'**
  String get also_delete_downloads;

  /// No description provided for @backup_restored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backup_restored;

  /// No description provided for @app_lock_turned_off_no_passcode.
  ///
  /// In en, this message translates to:
  /// **'App lock is off: this device no longer has a passcode or biometrics to unlock it with.'**
  String get app_lock_turned_off_no_passcode;

  /// No description provided for @photos_access_denied.
  ///
  /// In en, this message translates to:
  /// **'Mangayomi may not add to Photos. Allow it in Settings > Privacy & Security > Photos.'**
  String get photos_access_denied;

  /// No description provided for @picture_not_saved.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be saved'**
  String get picture_not_saved;

  /// No description provided for @picture_not_available.
  ///
  /// In en, this message translates to:
  /// **'The picture has not loaded yet'**
  String get picture_not_available;

  /// No description provided for @downloads_stay_where_they_are.
  ///
  /// In en, this message translates to:
  /// **'Downloads made so far stay in the folder they are in. The app still finds and deletes them there while the folder exists. New downloads go to the new folder.'**
  String get downloads_stay_where_they_are;

  /// No description provided for @mark_previous_as_read.
  ///
  /// In en, this message translates to:
  /// **'Mark previous as read'**
  String get mark_previous_as_read;

  /// No description provided for @already_downloaded_or_queued.
  ///
  /// In en, this message translates to:
  /// **'Already downloaded or in the queue'**
  String get already_downloaded_or_queued;

  /// No description provided for @download_deleted.
  ///
  /// In en, this message translates to:
  /// **'Download deleted'**
  String get download_deleted;

  /// No description provided for @no_chapters.
  ///
  /// In en, this message translates to:
  /// **'No chapters'**
  String get no_chapters;

  /// No description provided for @no_episodes.
  ///
  /// In en, this message translates to:
  /// **'No episodes'**
  String get no_episodes;

  /// No description provided for @no_chapters_match_filters.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filters'**
  String get no_chapters_match_filters;

  /// No description provided for @clear_filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clear_filters;

  /// No description provided for @pull_to_refresh_chapters.
  ///
  /// In en, this message translates to:
  /// **'Pull down to ask the source again.'**
  String get pull_to_refresh_chapters;

  /// No description provided for @sync_server_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the sync server, or it is not a Mangayomi sync server. Check its address and the connection.'**
  String get sync_server_unreachable;

  /// No description provided for @sync_sign_in_again.
  ///
  /// In en, this message translates to:
  /// **'The sync session has ended. Sign in again in Settings > Sync.'**
  String get sync_sign_in_again;

  /// No description provided for @device_sync_invite_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open pairing. Make sure this device is the host, then try again.'**
  String get device_sync_invite_failed;

  /// No description provided for @tracker_update_pending.
  ///
  /// In en, this message translates to:
  /// **'Could not update {tracker}. It is sent again when the app opens or the network returns.'**
  String tracker_update_pending(String tracker);

  /// No description provided for @tracker_not_sent_yet.
  ///
  /// In en, this message translates to:
  /// **'Progress not sent yet: sent again when the app opens or the network returns'**
  String get tracker_not_sent_yet;

  /// No description provided for @tracker_login_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in to {tracker}. Try again.'**
  String tracker_login_failed(String tracker);

  /// No description provided for @shelf_search_results.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get shelf_search_results;

  /// No description provided for @shelf_continue_watching_series.
  ///
  /// In en, this message translates to:
  /// **'Continue watching series'**
  String get shelf_continue_watching_series;

  /// No description provided for @shelf_continue_watching_movies.
  ///
  /// In en, this message translates to:
  /// **'Continue watching movies'**
  String get shelf_continue_watching_movies;

  /// No description provided for @shelf_watchlist_series.
  ///
  /// In en, this message translates to:
  /// **'Watchlist series'**
  String get shelf_watchlist_series;

  /// No description provided for @shelf_watchlist_movies.
  ///
  /// In en, this message translates to:
  /// **'Watchlist movies'**
  String get shelf_watchlist_movies;

  /// No description provided for @shelf_trending_series.
  ///
  /// In en, this message translates to:
  /// **'Trending series'**
  String get shelf_trending_series;

  /// No description provided for @shelf_trending_movies.
  ///
  /// In en, this message translates to:
  /// **'Trending movies'**
  String get shelf_trending_movies;

  /// No description provided for @shelf_popular_series.
  ///
  /// In en, this message translates to:
  /// **'Popular series'**
  String get shelf_popular_series;

  /// No description provided for @shelf_popular_movies.
  ///
  /// In en, this message translates to:
  /// **'Popular movies'**
  String get shelf_popular_movies;

  /// No description provided for @shelf_top_series.
  ///
  /// In en, this message translates to:
  /// **'Top series of all time'**
  String get shelf_top_series;

  /// No description provided for @shelf_top_movies.
  ///
  /// In en, this message translates to:
  /// **'Top movies of all time'**
  String get shelf_top_movies;

  /// No description provided for @shelf_airing_series.
  ///
  /// In en, this message translates to:
  /// **'Airing series'**
  String get shelf_airing_series;

  /// No description provided for @shelf_airing_anime.
  ///
  /// In en, this message translates to:
  /// **'Airing anime'**
  String get shelf_airing_anime;

  /// No description provided for @shelf_popular_anime.
  ///
  /// In en, this message translates to:
  /// **'Popular anime'**
  String get shelf_popular_anime;

  /// No description provided for @shelf_upcoming_anime.
  ///
  /// In en, this message translates to:
  /// **'Upcoming anime'**
  String get shelf_upcoming_anime;

  /// No description provided for @shelf_latest_anime.
  ///
  /// In en, this message translates to:
  /// **'Latest anime'**
  String get shelf_latest_anime;

  /// No description provided for @shelf_best_rated_anime.
  ///
  /// In en, this message translates to:
  /// **'Best rated anime'**
  String get shelf_best_rated_anime;

  /// No description provided for @shelf_trending_anime.
  ///
  /// In en, this message translates to:
  /// **'Trending anime'**
  String get shelf_trending_anime;

  /// No description provided for @shelf_continue_reading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get shelf_continue_reading;

  /// No description provided for @shelf_popular_manga.
  ///
  /// In en, this message translates to:
  /// **'Popular manga'**
  String get shelf_popular_manga;

  /// No description provided for @shelf_top_manga.
  ///
  /// In en, this message translates to:
  /// **'Top manga'**
  String get shelf_top_manga;

  /// No description provided for @shelf_top_manhwa.
  ///
  /// In en, this message translates to:
  /// **'Top manhwa'**
  String get shelf_top_manhwa;

  /// No description provided for @shelf_top_manhua.
  ///
  /// In en, this message translates to:
  /// **'Top manhua'**
  String get shelf_top_manhua;

  /// No description provided for @shelf_upcoming_manga.
  ///
  /// In en, this message translates to:
  /// **'Upcoming manga'**
  String get shelf_upcoming_manga;

  /// No description provided for @shelf_trending_manga.
  ///
  /// In en, this message translates to:
  /// **'Trending manga'**
  String get shelf_trending_manga;

  /// No description provided for @shelf_latest_manga.
  ///
  /// In en, this message translates to:
  /// **'Latest manga'**
  String get shelf_latest_manga;

  /// No description provided for @shelf_best_rated_manga.
  ///
  /// In en, this message translates to:
  /// **'Best rated manga'**
  String get shelf_best_rated_manga;

  /// No description provided for @repositories_not_read.
  ///
  /// In en, this message translates to:
  /// **'Could not read: {names}'**
  String repositories_not_read(String names);

  /// No description provided for @extensions_updated.
  ///
  /// In en, this message translates to:
  /// **'Updated extensions: {names}'**
  String extensions_updated(String names);

  /// No description provided for @extensions_not_updated.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {names}'**
  String extensions_not_updated(String names);

  /// No description provided for @pull_to_refresh_extensions.
  ///
  /// In en, this message translates to:
  /// **'Pull down to read the repositories again.'**
  String get pull_to_refresh_extensions;

  /// No description provided for @check_for_extension_updates_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reads the repositories when the app opens. Pull down on the Extensions tab to read them now.'**
  String get check_for_extension_updates_subtitle;

  /// No description provided for @mihon_runtime.
  ///
  /// In en, this message translates to:
  /// **'Mihon extension runtime'**
  String get mihon_runtime;

  /// No description provided for @mihon_runtime_ios_description.
  ///
  /// In en, this message translates to:
  /// **'Runs Mihon (Java) extensions on this device. It is incomplete in this build, so Mihon extensions may not work. Other extensions don\'t need it.'**
  String get mihon_runtime_ios_description;

  /// No description provided for @android_proxy_description.
  ///
  /// In en, this message translates to:
  /// **'Optional: the address of a device running M-Extension-Server, to run Mihon extensions there.'**
  String get android_proxy_description;

  /// No description provided for @delete_cookies_message.
  ///
  /// In en, this message translates to:
  /// **'This signs you out of this source\'s website in the app.'**
  String get delete_cookies_message;

  /// No description provided for @uninstall_extension_detail.
  ///
  /// In en, this message translates to:
  /// **'Its settings and sign-ins are removed. Titles in your library stay.'**
  String get uninstall_extension_detail;

  /// No description provided for @needs_page_tap_zones.
  ///
  /// In en, this message translates to:
  /// **'Turn on page tap zones to use this.'**
  String get needs_page_tap_zones;

  /// No description provided for @auto_library_update_when.
  ///
  /// In en, this message translates to:
  /// **'Checks your library for new chapters when the app opens or comes back, once this much time has passed. It never runs while the app is closed.'**
  String get auto_library_update_when;

  /// No description provided for @user_agent_reset_hint.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty to go back to the default.'**
  String get user_agent_reset_hint;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queued;

  /// No description provided for @download_empty_chapter.
  ///
  /// In en, this message translates to:
  /// **'The source sent an empty chapter'**
  String get download_empty_chapter;

  /// No description provided for @drag_to_reorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get drag_to_reorder;

  /// No description provided for @delete_all_downloads.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloads'**
  String get delete_all_downloads;

  /// No description provided for @delete_all_downloads_message.
  ///
  /// In en, this message translates to:
  /// **'Every downloaded chapter and episode is deleted from this device, and the download queue is emptied. Titles stay in your library.'**
  String get delete_all_downloads_message;

  /// No description provided for @downloads_deleted.
  ///
  /// In en, this message translates to:
  /// **'Downloads deleted'**
  String get downloads_deleted;

  /// No description provided for @local_folders_read.
  ///
  /// In en, this message translates to:
  /// **'Local folders read again'**
  String get local_folders_read;

  /// No description provided for @local_folder_overlap.
  ///
  /// In en, this message translates to:
  /// **'This overlaps {name}, which is already added.'**
  String local_folder_overlap(String name);

  /// No description provided for @local_folder_access_restored.
  ///
  /// In en, this message translates to:
  /// **'Access to {name} restored.'**
  String local_folder_access_restored(String name);

  /// No description provided for @local_folder_cant_reach.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach'**
  String get local_folder_cant_reach;

  /// No description provided for @local_folder_access_lost.
  ///
  /// In en, this message translates to:
  /// **'Access lost'**
  String get local_folder_access_lost;

  /// No description provided for @local_folder_repick.
  ///
  /// In en, this message translates to:
  /// **'Re-pick'**
  String get local_folder_repick;

  /// No description provided for @local_folder_change_location.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get local_folder_change_location;

  /// No description provided for @remove_local_folder.
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get remove_local_folder;

  /// No description provided for @remove_local_folder_confirm.
  ///
  /// In en, this message translates to:
  /// **'Your files stay where they are. {count, plural, =0{No titles are} =1{1 title is} other{{count} titles are}} hidden until the folder is added again.'**
  String remove_local_folder_confirm(int count);

  /// No description provided for @local_folder_titles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title} other{{count} titles}}'**
  String local_folder_titles(int count);

  /// No description provided for @local_folders_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get local_folders_all;

  /// No description provided for @local_empty_no_folder.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get local_empty_no_folder;

  /// No description provided for @local_empty_no_folder_msg.
  ///
  /// In en, this message translates to:
  /// **'Add a folder that holds your books, manga or anime, or open a file from Files.'**
  String get local_empty_no_folder_msg;

  /// No description provided for @local_empty_no_titles.
  ///
  /// In en, this message translates to:
  /// **'Nothing found in your folders'**
  String get local_empty_no_titles;

  /// No description provided for @local_formats_novel.
  ///
  /// In en, this message translates to:
  /// **'Books are read from EPUB files: one on its own, or a folder per title. MOBI, AZW3 and FB2 are not supported.'**
  String get local_formats_novel;

  /// No description provided for @local_formats_manga.
  ///
  /// In en, this message translates to:
  /// **'Each title is a folder of chapters: image folders, or CBZ, ZIP, CBT and TAR files. Images are JPG, PNG and WebP.'**
  String get local_formats_manga;

  /// No description provided for @local_formats_anime.
  ///
  /// In en, this message translates to:
  /// **'Each title is a folder of video files: MP4, MKV, MOV, AVI, FLV, WMV or MPEG.'**
  String get local_formats_anime;

  /// No description provided for @local_book_in_icloud.
  ///
  /// In en, this message translates to:
  /// **'This book is still in iCloud and is not on this device yet.'**
  String get local_book_in_icloud;

  /// No description provided for @local_book_in_icloud_short.
  ///
  /// In en, this message translates to:
  /// **'In iCloud'**
  String get local_book_in_icloud_short;

  /// No description provided for @local_book_cant_read.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be read'**
  String get local_book_cant_read;

  /// No description provided for @local_book_unreadable_error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {name}: {error}'**
  String local_book_unreadable_error(Object name, Object error);

  /// No description provided for @local_source_summary.
  ///
  /// In en, this message translates to:
  /// **'{titles, plural, =1{1 title} other{{titles} titles}} in {folders, plural, =1{1 folder} other{{folders} folders}}'**
  String local_source_summary(int titles, int folders);

  /// No description provided for @local_source_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found yet'**
  String get local_source_empty;

  /// No description provided for @local_title_gone.
  ///
  /// In en, this message translates to:
  /// **'That title is no longer in your folders.'**
  String get local_title_gone;

  /// No description provided for @local_folder_name_used.
  ///
  /// In en, this message translates to:
  /// **'A folder is already named {name}.'**
  String local_folder_name_used(String name);

  /// No description provided for @local_folder_name_invalid.
  ///
  /// In en, this message translates to:
  /// **'A name can\'t contain / or \\'**
  String get local_folder_name_invalid;

  /// No description provided for @resolve_challenge.
  ///
  /// In en, this message translates to:
  /// **'Resolve challenge'**
  String get resolve_challenge;

  /// No description provided for @resolve_cloudflare_challenge.
  ///
  /// In en, this message translates to:
  /// **'Resolve the Cloudflare challenge'**
  String get resolve_cloudflare_challenge;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @sync_server_unsupported.
  ///
  /// In en, this message translates to:
  /// **'The sync server answered, but not as a server this version of the app can sync with. Check its address, or update the server.'**
  String get sync_server_unsupported;

  /// No description provided for @sync_pair_again.
  ///
  /// In en, this message translates to:
  /// **'The host no longer knows this device. Pair this device with the host again in Settings > Sync.'**
  String get sync_pair_again;

  /// No description provided for @book_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get book_copy;

  /// No description provided for @book_highlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get book_highlight;

  /// No description provided for @book_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get book_note;

  /// No description provided for @book_go_to_note.
  ///
  /// In en, this message translates to:
  /// **'Go to note'**
  String get book_go_to_note;

  /// No description provided for @book_copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get book_copied;

  /// No description provided for @book_cannot_open.
  ///
  /// In en, this message translates to:
  /// **'This book can\'t be opened: {message}'**
  String book_cannot_open(String message);

  /// No description provided for @book_cannot_open_now.
  ///
  /// In en, this message translates to:
  /// **'This book can\'t be opened right now.'**
  String get book_cannot_open_now;

  /// No description provided for @book_format_not_supported.
  ///
  /// In en, this message translates to:
  /// **'This device\'s reader can only open EPUB books. Convert this book to EPUB to read it here.'**
  String get book_format_not_supported;

  /// No description provided for @book_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get book_back;

  /// No description provided for @book_back_to_page.
  ///
  /// In en, this message translates to:
  /// **'Back to page {page}'**
  String book_back_to_page(String page);

  /// No description provided for @book_contents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get book_contents;

  /// No description provided for @book_bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get book_bookmarks;

  /// No description provided for @book_highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get book_highlights;

  /// No description provided for @book_look.
  ///
  /// In en, this message translates to:
  /// **'Themes & Settings'**
  String get book_look;

  /// No description provided for @book_page_of.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String book_page_of(String current, String total);

  /// No description provided for @book_chapter_of.
  ///
  /// In en, this message translates to:
  /// **'Chapter {current} of {total}'**
  String book_chapter_of(String current, String total);

  /// No description provided for @book_minutes_left.
  ///
  /// In en, this message translates to:
  /// **'{count} min left in chapter'**
  String book_minutes_left(int count);

  /// No description provided for @book_pages_left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page left in chapter} other{{count} pages left in chapter}}'**
  String book_pages_left(int count);

  /// No description provided for @book_time_left_book.
  ///
  /// In en, this message translates to:
  /// **'{time} left in book'**
  String book_time_left_book(String time);

  /// No description provided for @book_hours_minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String book_hours_minutes(int hours, int minutes);

  /// No description provided for @book_status_cycle.
  ///
  /// In en, this message translates to:
  /// **'Show other progress'**
  String get book_status_cycle;

  /// No description provided for @book_highlight_deleted.
  ///
  /// In en, this message translates to:
  /// **'Highlight deleted'**
  String get book_highlight_deleted;

  /// No description provided for @book_bookmark_removed.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get book_bookmark_removed;

  /// No description provided for @book_incognito_not_saved.
  ///
  /// In en, this message translates to:
  /// **'Incognito: highlights and notes aren\'t saved.'**
  String get book_incognito_not_saved;

  /// No description provided for @book_underline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get book_underline;

  /// No description provided for @book_color_yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get book_color_yellow;

  /// No description provided for @book_color_green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get book_color_green;

  /// No description provided for @book_color_blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get book_color_blue;

  /// No description provided for @book_color_pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get book_color_pink;

  /// No description provided for @book_color_purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get book_color_purple;

  /// No description provided for @book_search_previous.
  ///
  /// In en, this message translates to:
  /// **'Previous result'**
  String get book_search_previous;

  /// No description provided for @book_search_next.
  ///
  /// In en, this message translates to:
  /// **'Next result'**
  String get book_search_next;

  /// No description provided for @book_search_position.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String book_search_position(int current, int total);

  /// No description provided for @book_settings_reset.
  ///
  /// In en, this message translates to:
  /// **'Settings reset'**
  String get book_settings_reset;

  /// No description provided for @vocabulary_no_match.
  ///
  /// In en, this message translates to:
  /// **'No saved words match.'**
  String get vocabulary_no_match;

  /// No description provided for @vocabulary_deleted.
  ///
  /// In en, this message translates to:
  /// **'Word deleted'**
  String get vocabulary_deleted;

  /// No description provided for @book_export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get book_export;

  /// No description provided for @book_no_bookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet. Tap the bookmark at the top to mark a page.'**
  String get book_no_bookmarks;

  /// No description provided for @book_no_highlights.
  ///
  /// In en, this message translates to:
  /// **'No highlights yet. Select text to highlight it or add a note.'**
  String get book_no_highlights;

  /// No description provided for @book_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search this book'**
  String get book_search_hint;

  /// No description provided for @book_go_to_page.
  ///
  /// In en, this message translates to:
  /// **'Go to page {page}'**
  String book_go_to_page(String page);

  /// No description provided for @book_search_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String book_search_count(int count);

  /// No description provided for @book_ios_dictionary.
  ///
  /// In en, this message translates to:
  /// **'iOS Dictionary'**
  String get book_ios_dictionary;

  /// No description provided for @book_translate_into.
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get book_translate_into;

  /// No description provided for @book_second_language.
  ///
  /// In en, this message translates to:
  /// **'Second language'**
  String get book_second_language;

  /// No description provided for @book_second_language_for.
  ///
  /// In en, this message translates to:
  /// **'For text already in {language}'**
  String book_second_language_for(String language);

  /// No description provided for @book_lookup.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get book_lookup;

  /// No description provided for @book_device_language.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get book_device_language;

  /// No description provided for @book_lookup_speak.
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get book_lookup_speak;

  /// No description provided for @book_lookup_save.
  ///
  /// In en, this message translates to:
  /// **'Save to Vocabulary'**
  String get book_lookup_save;

  /// No description provided for @book_lookup_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to Vocabulary'**
  String get book_lookup_saved;

  /// No description provided for @book_lookup_known.
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get book_lookup_known;

  /// No description provided for @book_lookup_saved_empty.
  ///
  /// In en, this message translates to:
  /// **'Saved without a meaning'**
  String get book_lookup_saved_empty;

  /// No description provided for @book_lookup_removed.
  ///
  /// In en, this message translates to:
  /// **'Removed from Vocabulary'**
  String get book_lookup_removed;

  /// No description provided for @book_lookup_try_part.
  ///
  /// In en, this message translates to:
  /// **'Look up part of it:'**
  String get book_lookup_try_part;

  /// No description provided for @book_lookup_needs_download.
  ///
  /// In en, this message translates to:
  /// **'Translating {languages} needs a one-time download, then works offline.'**
  String book_lookup_needs_download(String languages);

  /// No description provided for @book_lookup_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get book_lookup_download;

  /// No description provided for @book_lookup_downloading.
  ///
  /// In en, this message translates to:
  /// **'Getting {languages} ready to translate on this device'**
  String book_lookup_downloading(String languages);

  /// No description provided for @book_lookup_same.
  ///
  /// In en, this message translates to:
  /// **'This is already in {language}. Choose a second language to translate it into.'**
  String book_lookup_same(String language);

  /// No description provided for @book_lookup_search_languages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get book_lookup_search_languages;

  /// No description provided for @book_lookup_on_device.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get book_lookup_on_device;

  /// No description provided for @book_lookup_recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get book_lookup_recent;

  /// No description provided for @book_lookup_all.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get book_lookup_all;

  /// No description provided for @book_chapter_slow.
  ///
  /// In en, this message translates to:
  /// **'This chapter is taking too long to load.'**
  String get book_chapter_slow;

  /// No description provided for @book_lookup_instant.
  ///
  /// In en, this message translates to:
  /// **'Open a long-pressed word\'s card at once'**
  String get book_lookup_instant;

  /// No description provided for @book_lookup_edge.
  ///
  /// In en, this message translates to:
  /// **'Card position'**
  String get book_lookup_edge;

  /// No description provided for @book_lookup_auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get book_lookup_auto;

  /// No description provided for @book_lookup_top.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get book_lookup_top;

  /// No description provided for @book_lookup_bottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get book_lookup_bottom;

  /// No description provided for @book_lookup_to_top.
  ///
  /// In en, this message translates to:
  /// **'Move the card to the top'**
  String get book_lookup_to_top;

  /// No description provided for @book_lookup_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Move the card to the bottom'**
  String get book_lookup_to_bottom;

  /// No description provided for @book_lookup_in_sentence.
  ///
  /// In en, this message translates to:
  /// **'In this sentence'**
  String get book_lookup_in_sentence;

  /// No description provided for @book_lookup_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove from Vocabulary'**
  String get book_lookup_remove;

  /// No description provided for @book_translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get book_translate;

  /// No description provided for @book_dictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get book_dictionary;

  /// No description provided for @book_translator.
  ///
  /// In en, this message translates to:
  /// **'Translator'**
  String get book_translator;

  /// No description provided for @book_lookup_translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get book_lookup_translation;

  /// No description provided for @book_lookup_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get book_lookup_back;

  /// No description provided for @book_pronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get book_pronunciation;

  /// No description provided for @book_lookup_similar.
  ///
  /// In en, this message translates to:
  /// **'Similar: {words}'**
  String book_lookup_similar(String words);

  /// No description provided for @book_lookup_instead.
  ///
  /// In en, this message translates to:
  /// **'{chosen} couldn\'t be reached, so this is from {used}.'**
  String book_lookup_instead(String chosen, String used);

  /// No description provided for @book_lookup_no_entry.
  ///
  /// In en, this message translates to:
  /// **'None of the dictionaries has “{word}”.'**
  String book_lookup_no_entry(String word);

  /// No description provided for @book_lookup_no_entry_in.
  ///
  /// In en, this message translates to:
  /// **'No entry for “{word}” in {dictionary}.'**
  String book_lookup_no_entry_in(String word, String dictionary);

  /// No description provided for @book_lookup_unreachable.
  ///
  /// In en, this message translates to:
  /// **'{dictionary} couldn\'t be reached. Check your connection.'**
  String book_lookup_unreachable(String dictionary);

  /// No description provided for @book_lookup_blocked.
  ///
  /// In en, this message translates to:
  /// **'{dictionary} refused the request.'**
  String book_lookup_blocked(String dictionary);

  /// No description provided for @book_lookup_unreadable.
  ///
  /// In en, this message translates to:
  /// **'{dictionary} answered, but its reply couldn\'t be read.'**
  String book_lookup_unreadable(String dictionary);

  /// No description provided for @book_offline_missing.
  ///
  /// In en, this message translates to:
  /// **'The offline dictionary isn\'t on this device yet.'**
  String get book_offline_missing;

  /// No description provided for @book_lookup_phrase.
  ///
  /// In en, this message translates to:
  /// **'Look up {phrase}'**
  String book_lookup_phrase(String phrase);

  /// No description provided for @book_lookup_needs_key.
  ///
  /// In en, this message translates to:
  /// **'{name} needs your key: add it under Translator in the lookup settings.'**
  String book_lookup_needs_key(String name);

  /// No description provided for @book_lookup_key_refused.
  ///
  /// In en, this message translates to:
  /// **'{name} refused the key{detail}.'**
  String book_lookup_key_refused(String name, String detail);

  /// No description provided for @book_lookup_quota.
  ///
  /// In en, this message translates to:
  /// **'{name}: too many requests, or the quota is used up{detail}.'**
  String book_lookup_quota(String name, String detail);

  /// No description provided for @book_lookup_cannot_reach.
  ///
  /// In en, this message translates to:
  /// **'{name} couldn\'t be reached.'**
  String book_lookup_cannot_reach(String name);

  /// No description provided for @book_lookup_timeout.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t answer in time.'**
  String book_lookup_timeout(String name);

  /// No description provided for @book_lookup_cannot_translate.
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t translate {languages}.'**
  String book_lookup_cannot_translate(String name, String languages);

  /// No description provided for @book_lookup_translate_error.
  ///
  /// In en, this message translates to:
  /// **'{name} couldn\'t translate this{detail}.'**
  String book_lookup_translate_error(String name, String detail);

  /// No description provided for @book_lookup_try.
  ///
  /// In en, this message translates to:
  /// **'Try {name}'**
  String book_lookup_try(String name);

  /// No description provided for @book_lookup_not_saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save the word.'**
  String get book_lookup_not_saved;

  /// No description provided for @book_dictionary_cambridge_zh.
  ///
  /// In en, this message translates to:
  /// **'Cambridge English–Chinese'**
  String get book_dictionary_cambridge_zh;

  /// No description provided for @book_dictionary_cambridge_zh_short.
  ///
  /// In en, this message translates to:
  /// **'Cambridge EN–ZH'**
  String get book_dictionary_cambridge_zh_short;

  /// No description provided for @book_dictionaries_bilingual.
  ///
  /// In en, this message translates to:
  /// **'English–Chinese'**
  String get book_dictionaries_bilingual;

  /// No description provided for @book_dictionaries_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get book_dictionaries_english;

  /// No description provided for @book_dictionaries_note.
  ///
  /// In en, this message translates to:
  /// **'When the dictionary can\'t be reached, the card uses the offline dictionary if it is downloaded, and on iPhone the iOS dictionaries.'**
  String get book_dictionaries_note;

  /// No description provided for @book_dictionary_about_youdao.
  ///
  /// In en, this message translates to:
  /// **'Chinese senses with Collins\' English definitions'**
  String get book_dictionary_about_youdao;

  /// No description provided for @book_dictionary_about_bing.
  ///
  /// In en, this message translates to:
  /// **'Chinese senses with English definitions and examples'**
  String get book_dictionary_about_bing;

  /// No description provided for @book_dictionary_about_cambridge_zh.
  ///
  /// In en, this message translates to:
  /// **'Cambridge\'s learner\'s senses, each with its Chinese'**
  String get book_dictionary_about_cambridge_zh;

  /// No description provided for @book_dictionary_about_offline.
  ///
  /// In en, this message translates to:
  /// **'ECDICT on this device: works without a connection'**
  String get book_dictionary_about_offline;

  /// No description provided for @book_dictionary_about_cambridge.
  ///
  /// In en, this message translates to:
  /// **'Learner\'s definitions with guidewords and CEFR levels'**
  String get book_dictionary_about_cambridge;

  /// No description provided for @book_dictionary_about_oxford.
  ///
  /// In en, this message translates to:
  /// **'Oxford Advanced Learner\'s Dictionary'**
  String get book_dictionary_about_oxford;

  /// No description provided for @book_dictionary_about_longman.
  ///
  /// In en, this message translates to:
  /// **'Longman Dictionary of Contemporary English'**
  String get book_dictionary_about_longman;

  /// No description provided for @book_dictionary_about_google.
  ///
  /// In en, this message translates to:
  /// **'Oxford Languages\' short definitions, with synonyms'**
  String get book_dictionary_about_google;

  /// No description provided for @book_dictionary_about_vocabulary.
  ///
  /// In en, this message translates to:
  /// **'A friendly paragraph about the word, then its senses'**
  String get book_dictionary_about_vocabulary;

  /// No description provided for @book_dictionary_en.
  ///
  /// In en, this message translates to:
  /// **'Dictionary for English'**
  String get book_dictionary_en;

  /// No description provided for @book_dictionary_zh.
  ///
  /// In en, this message translates to:
  /// **'Dictionary for Chinese'**
  String get book_dictionary_zh;

  /// No description provided for @book_dictionaries_note_zh.
  ///
  /// In en, this message translates to:
  /// **'A word the dictionary doesn\'t have is looked up in the others, from the top.'**
  String get book_dictionaries_note_zh;

  /// No description provided for @book_dictionary_about_apple.
  ///
  /// In en, this message translates to:
  /// **'The dictionaries turned on in this iPhone\'s Settings, under General, Dictionary'**
  String get book_dictionary_about_apple;

  /// No description provided for @book_dictionary_about_guifan.
  ///
  /// In en, this message translates to:
  /// **'Definitions in Chinese with examples, and the English'**
  String get book_dictionary_about_guifan;

  /// No description provided for @book_dictionary_about_moedict.
  ///
  /// In en, this message translates to:
  /// **'Taiwan\'s Ministry of Education: older words too, with quotations'**
  String get book_dictionary_about_moedict;

  /// No description provided for @book_dictionary_about_hanying.
  ///
  /// In en, this message translates to:
  /// **'Chinese words in English, with examples'**
  String get book_dictionary_about_hanying;

  /// No description provided for @book_dictionary_about_cedict.
  ///
  /// In en, this message translates to:
  /// **'Chinese to English without a connection: CC-CEDICT (CC BY-SA 4.0)'**
  String get book_dictionary_about_cedict;

  /// No description provided for @book_dictionary_about_baike.
  ///
  /// In en, this message translates to:
  /// **'Baidu\'s encyclopedia: people, places and events'**
  String get book_dictionary_about_baike;

  /// No description provided for @book_dictionary_about_wiktionary.
  ///
  /// In en, this message translates to:
  /// **'Definitions in English'**
  String get book_dictionary_about_wiktionary;

  /// No description provided for @book_lookup_google.
  ///
  /// In en, this message translates to:
  /// **'Search on Google'**
  String get book_lookup_google;

  /// No description provided for @book_translator_apple.
  ///
  /// In en, this message translates to:
  /// **'Apple Translate'**
  String get book_translator_apple;

  /// No description provided for @book_translator_ai.
  ///
  /// In en, this message translates to:
  /// **'AI model'**
  String get book_translator_ai;

  /// No description provided for @book_translator_about_google.
  ///
  /// In en, this message translates to:
  /// **'Free, no key needed'**
  String get book_translator_about_google;

  /// No description provided for @book_translator_about_apple.
  ///
  /// In en, this message translates to:
  /// **'On this iPhone: the text stays on it'**
  String get book_translator_about_apple;

  /// No description provided for @book_translator_about_deepl.
  ///
  /// In en, this message translates to:
  /// **'Your DeepL API key; the free plan gives 500,000 characters a month'**
  String get book_translator_about_deepl;

  /// No description provided for @book_translator_about_azure.
  ///
  /// In en, this message translates to:
  /// **'Your Azure Translator key; the free tier gives 2 million characters a month'**
  String get book_translator_about_azure;

  /// No description provided for @book_translator_about_ai.
  ///
  /// In en, this message translates to:
  /// **'Any OpenAI-compatible model: its address, model and key; it also says what the word means here'**
  String get book_translator_about_ai;

  /// No description provided for @book_translator_key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get book_translator_key;

  /// No description provided for @book_translator_region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get book_translator_region;

  /// No description provided for @book_translator_url.
  ///
  /// In en, this message translates to:
  /// **'API address'**
  String get book_translator_url;

  /// No description provided for @book_translator_model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get book_translator_model;

  /// No description provided for @book_translator_keys_stay.
  ///
  /// In en, this message translates to:
  /// **'Keys stay in this device\'s secure storage: they are not synced or backed up.'**
  String get book_translator_keys_stay;

  /// No description provided for @book_translator_show_key.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get book_translator_show_key;

  /// No description provided for @book_translator_hide_key.
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get book_translator_hide_key;

  /// No description provided for @book_translator_key_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t store the key on this device. It works until the app closes.'**
  String get book_translator_key_failed;

  /// No description provided for @book_form_possessive.
  ///
  /// In en, this message translates to:
  /// **'possessive'**
  String get book_form_possessive;

  /// No description provided for @book_form_plural.
  ///
  /// In en, this message translates to:
  /// **'plural'**
  String get book_form_plural;

  /// No description provided for @book_form_past.
  ///
  /// In en, this message translates to:
  /// **'past tense'**
  String get book_form_past;

  /// No description provided for @book_form_past_participle.
  ///
  /// In en, this message translates to:
  /// **'past participle'**
  String get book_form_past_participle;

  /// No description provided for @book_form_ing.
  ///
  /// In en, this message translates to:
  /// **'present participle'**
  String get book_form_ing;

  /// No description provided for @book_form_third.
  ///
  /// In en, this message translates to:
  /// **'third person singular'**
  String get book_form_third;

  /// No description provided for @book_form_comparative.
  ///
  /// In en, this message translates to:
  /// **'comparative'**
  String get book_form_comparative;

  /// No description provided for @book_form_superlative.
  ///
  /// In en, this message translates to:
  /// **'superlative'**
  String get book_form_superlative;

  /// No description provided for @book_form_of.
  ///
  /// In en, this message translates to:
  /// **'{kinds} of {base}'**
  String book_form_of(String kinds, String base);

  /// No description provided for @book_form_of_unknown.
  ///
  /// In en, this message translates to:
  /// **'A form of {base}'**
  String book_form_of_unknown(String base);

  /// No description provided for @book_lookup_apple_model.
  ///
  /// In en, this message translates to:
  /// **'Apple Intelligence'**
  String get book_lookup_apple_model;

  /// No description provided for @book_lookup_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get book_lookup_more;

  /// No description provided for @book_lookup_less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get book_lookup_less;

  /// No description provided for @book_offline_dictionary.
  ///
  /// In en, this message translates to:
  /// **'Offline dictionary'**
  String get book_offline_dictionary;

  /// No description provided for @book_offline_delete_msg.
  ///
  /// In en, this message translates to:
  /// **'Delete the offline dictionary? It must be downloaded again to use it ({size}).'**
  String book_offline_delete_msg(String size);

  /// No description provided for @book_offline_delete_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the dictionary.'**
  String get book_offline_delete_failed;

  /// No description provided for @book_offline_download.
  ///
  /// In en, this message translates to:
  /// **'Download ({size})'**
  String book_offline_download(String size);

  /// No description provided for @book_offline_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String book_offline_downloading(int percent);

  /// No description provided for @book_offline_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the dictionary.'**
  String get book_offline_failed;

  /// No description provided for @book_search_all_chapters.
  ///
  /// In en, this message translates to:
  /// **'Search all chapters'**
  String get book_search_all_chapters;

  /// No description provided for @book_search_opened_only.
  ///
  /// In en, this message translates to:
  /// **'Only chapters opened so far were searched; the rest are fetched from the source.'**
  String get book_search_opened_only;

  /// No description provided for @vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get vocabulary;

  /// No description provided for @vocabulary_empty.
  ///
  /// In en, this message translates to:
  /// **'Words you save from a book\'s lookup card show up here.'**
  String get vocabulary_empty;

  /// No description provided for @vocabulary_go_to_place.
  ///
  /// In en, this message translates to:
  /// **'Go to place'**
  String get vocabulary_go_to_place;

  /// No description provided for @vocabulary_book_gone.
  ///
  /// In en, this message translates to:
  /// **'That book isn\'t in your library anymore.'**
  String get vocabulary_book_gone;

  /// No description provided for @vocabulary_all_books.
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get vocabulary_all_books;

  /// No description provided for @vocabulary_delete_words.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this word?} other{Delete these {count} words?}}'**
  String vocabulary_delete_words(int count);

  /// No description provided for @anki_add.
  ///
  /// In en, this message translates to:
  /// **'Add to Anki'**
  String get anki_add;

  /// No description provided for @anki_export.
  ///
  /// In en, this message translates to:
  /// **'Export for Anki'**
  String get anki_export;

  /// No description provided for @anki_added.
  ///
  /// In en, this message translates to:
  /// **'Added to Anki'**
  String get anki_added;

  /// No description provided for @anki_connect_missing.
  ///
  /// In en, this message translates to:
  /// **'Open Anki with the AnkiConnect add-on to add cards.'**
  String get anki_connect_missing;

  /// No description provided for @anki_mobile_missing.
  ///
  /// In en, this message translates to:
  /// **'Install AnkiMobile to add cards.'**
  String get anki_mobile_missing;

  /// No description provided for @anki_failed.
  ///
  /// In en, this message translates to:
  /// **'Anki didn\'t take the card: {error}'**
  String anki_failed(String error);

  /// No description provided for @anki_settings.
  ///
  /// In en, this message translates to:
  /// **'Anki cards'**
  String get anki_settings;

  /// No description provided for @anki_deck.
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get anki_deck;

  /// No description provided for @anki_note_type.
  ///
  /// In en, this message translates to:
  /// **'Note type'**
  String get anki_note_type;

  /// No description provided for @anki_front_field.
  ///
  /// In en, this message translates to:
  /// **'Front field'**
  String get anki_front_field;

  /// No description provided for @anki_back_field.
  ///
  /// In en, this message translates to:
  /// **'Back field'**
  String get anki_back_field;

  /// No description provided for @anki_profile.
  ///
  /// In en, this message translates to:
  /// **'AnkiMobile profile (optional)'**
  String get anki_profile;

  /// No description provided for @local_scan_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read your books folder: {error}'**
  String local_scan_failed(String error);

  /// No description provided for @library_save_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your library: {reason}'**
  String library_save_failed(String reason);

  /// No description provided for @local_icloud_waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 book is still in iCloud: its chapters come in on Wi-Fi, or when you open it} other{{count} books are still in iCloud: their chapters come in on Wi-Fi, or when you open them}}'**
  String local_icloud_waiting(int count);

  /// No description provided for @local_books_unreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {names}: damaged, or locked with DRM'**
  String local_books_unreadable(String names);

  /// No description provided for @local_folders_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {names}: the folder may have moved, or its drive or iCloud access is gone'**
  String local_folders_unreachable(String names);

  /// No description provided for @local_folder_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open {names}: the folder is no longer accessible. Pick it again.'**
  String local_folder_unreachable(String names);

  /// No description provided for @book_note_hint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get book_note_hint;

  /// No description provided for @book_finished.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the end'**
  String get book_finished;

  /// No description provided for @book_next.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String book_next(String name);

  /// No description provided for @book_theme_auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get book_theme_auto;

  /// No description provided for @book_theme_white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get book_theme_white;

  /// No description provided for @book_theme_paper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get book_theme_paper;

  /// No description provided for @book_theme_calm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get book_theme_calm;

  /// No description provided for @book_theme_focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get book_theme_focus;

  /// No description provided for @book_theme_quiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get book_theme_quiet;

  /// No description provided for @book_theme_night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get book_theme_night;

  /// No description provided for @book_theme_custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get book_theme_custom;

  /// No description provided for @book_font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get book_font;

  /// No description provided for @book_font_original.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get book_font_original;

  /// No description provided for @book_font_zh.
  ///
  /// In en, this message translates to:
  /// **'Font for Chinese books'**
  String get book_font_zh;

  /// No description provided for @book_font_delete_msg.
  ///
  /// In en, this message translates to:
  /// **'Delete this font? It must be downloaded again to use it ({size}).'**
  String book_font_delete_msg(String size);

  /// No description provided for @book_font_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the font.'**
  String get book_font_failed;

  /// No description provided for @book_view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get book_view;

  /// No description provided for @book_view_books.
  ///
  /// In en, this message translates to:
  /// **'View of books'**
  String get book_view_books;

  /// No description provided for @book_view_web.
  ///
  /// In en, this message translates to:
  /// **'View of web novels'**
  String get book_view_web;

  /// No description provided for @book_view_pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get book_view_pages;

  /// No description provided for @book_view_scroll.
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get book_view_scroll;

  /// No description provided for @book_stop_at_chapter_ends.
  ///
  /// In en, this message translates to:
  /// **'Stop at chapter ends'**
  String get book_stop_at_chapter_ends;

  /// No description provided for @book_page_turn.
  ///
  /// In en, this message translates to:
  /// **'Page turn'**
  String get book_page_turn;

  /// No description provided for @book_turn_slide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get book_turn_slide;

  /// No description provided for @book_turn_curl.
  ///
  /// In en, this message translates to:
  /// **'Curl'**
  String get book_turn_curl;

  /// No description provided for @book_turn_fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get book_turn_fade;

  /// No description provided for @book_turn_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get book_turn_none;

  /// No description provided for @book_two_pages.
  ///
  /// In en, this message translates to:
  /// **'Two pages side by side when wide'**
  String get book_two_pages;

  /// No description provided for @book_taps.
  ///
  /// In en, this message translates to:
  /// **'Taps'**
  String get book_taps;

  /// No description provided for @book_taps_margins.
  ///
  /// In en, this message translates to:
  /// **'Margins turn'**
  String get book_taps_margins;

  /// No description provided for @book_taps_forward.
  ///
  /// In en, this message translates to:
  /// **'Both forward'**
  String get book_taps_forward;

  /// No description provided for @book_taps_none.
  ///
  /// In en, this message translates to:
  /// **'Controls only'**
  String get book_taps_none;

  /// No description provided for @book_layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get book_layout;

  /// No description provided for @book_line_spacing.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get book_line_spacing;

  /// No description provided for @book_as_book.
  ///
  /// In en, this message translates to:
  /// **'Book\'s'**
  String get book_as_book;

  /// No description provided for @book_margins.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get book_margins;

  /// No description provided for @book_line_length.
  ///
  /// In en, this message translates to:
  /// **'Line length'**
  String get book_line_length;

  /// No description provided for @book_character_spacing.
  ///
  /// In en, this message translates to:
  /// **'Character spacing'**
  String get book_character_spacing;

  /// No description provided for @book_word_spacing.
  ///
  /// In en, this message translates to:
  /// **'Word spacing'**
  String get book_word_spacing;

  /// No description provided for @book_paragraphs.
  ///
  /// In en, this message translates to:
  /// **'Paragraphs'**
  String get book_paragraphs;

  /// No description provided for @book_paragraphs_indent.
  ///
  /// In en, this message translates to:
  /// **'Indented'**
  String get book_paragraphs_indent;

  /// No description provided for @book_paragraphs_spaced.
  ///
  /// In en, this message translates to:
  /// **'Spaced'**
  String get book_paragraphs_spaced;

  /// No description provided for @book_justify.
  ///
  /// In en, this message translates to:
  /// **'Justify text'**
  String get book_justify;

  /// No description provided for @book_hyphenate.
  ///
  /// In en, this message translates to:
  /// **'Hyphenation'**
  String get book_hyphenate;

  /// No description provided for @book_bold.
  ///
  /// In en, this message translates to:
  /// **'Bold text'**
  String get book_bold;

  /// No description provided for @book_publisher_styles.
  ///
  /// In en, this message translates to:
  /// **'Book\'s design'**
  String get book_publisher_styles;

  /// No description provided for @book_horizontal_text.
  ///
  /// In en, this message translates to:
  /// **'Horizontal text'**
  String get book_horizontal_text;

  /// No description provided for @book_line_guide.
  ///
  /// In en, this message translates to:
  /// **'Line guide'**
  String get book_line_guide;

  /// No description provided for @book_status_line.
  ///
  /// In en, this message translates to:
  /// **'Status line'**
  String get book_status_line;

  /// No description provided for @book_show_page.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get book_show_page;

  /// No description provided for @book_show_place.
  ///
  /// In en, this message translates to:
  /// **'Page or chapter number'**
  String get book_show_place;

  /// No description provided for @book_show_pages_left.
  ///
  /// In en, this message translates to:
  /// **'Pages left in chapter'**
  String get book_show_pages_left;

  /// No description provided for @book_show_time_left.
  ///
  /// In en, this message translates to:
  /// **'Time left in chapter'**
  String get book_show_time_left;

  /// No description provided for @book_show_percent.
  ///
  /// In en, this message translates to:
  /// **'Percentage of book'**
  String get book_show_percent;

  /// No description provided for @book_read_aloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get book_read_aloud;

  /// No description provided for @book_nothing_to_read.
  ///
  /// In en, this message translates to:
  /// **'Nothing to read aloud here'**
  String get book_nothing_to_read;

  /// No description provided for @book_sleep_timer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get book_sleep_timer;

  /// No description provided for @book_sleep_off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get book_sleep_off;

  /// No description provided for @book_sleep_in.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String book_sleep_in(int minutes);

  /// No description provided for @book_sleep_chapter_end.
  ///
  /// In en, this message translates to:
  /// **'End of chapter'**
  String get book_sleep_chapter_end;

  /// No description provided for @sleep_episode_end.
  ///
  /// In en, this message translates to:
  /// **'End of episode'**
  String get sleep_episode_end;

  /// No description provided for @sleep_timer_paused.
  ///
  /// In en, this message translates to:
  /// **'Paused by the sleep timer'**
  String get sleep_timer_paused;

  /// No description provided for @tts_back_to_voice.
  ///
  /// In en, this message translates to:
  /// **'Back to the spoken text'**
  String get tts_back_to_voice;

  /// No description provided for @tts_voice_automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get tts_voice_automatic;

  /// No description provided for @tts_voice_system.
  ///
  /// In en, this message translates to:
  /// **'The system’s voice'**
  String get tts_voice_system;

  /// No description provided for @book_voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get book_voice;

  /// No description provided for @book_voice_premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get book_voice_premium;

  /// No description provided for @book_voice_enhanced.
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get book_voice_enhanced;

  /// No description provided for @book_voice_download.
  ///
  /// In en, this message translates to:
  /// **'Get a better Apple voice'**
  String get book_voice_download;

  /// No description provided for @book_voice_download_how.
  ///
  /// In en, this message translates to:
  /// **'Leave Mangayomi and open iOS\'s own Settings (the gray gear), then Accessibility › Read & Speak › Voices. Choose the language and download a voice marked Enhanced or Premium. It then shows here.'**
  String get book_voice_download_how;

  /// No description provided for @speech_rules.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation rules'**
  String get speech_rules;

  /// No description provided for @speech_rules_empty.
  ///
  /// In en, this message translates to:
  /// **'A rule replaces a name, word or reading with how it should sound, before any voice reads it.'**
  String get speech_rules_empty;

  /// No description provided for @speech_rule_add.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get speech_rule_add;

  /// No description provided for @speech_rule_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get speech_rule_edit;

  /// No description provided for @speech_rule_find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get speech_rule_find;

  /// No description provided for @speech_rule_replace.
  ///
  /// In en, this message translates to:
  /// **'Say instead'**
  String get speech_rule_replace;

  /// No description provided for @speech_rule_regex.
  ///
  /// In en, this message translates to:
  /// **'Regular expression'**
  String get speech_rule_regex;

  /// No description provided for @speech_rule_sample.
  ///
  /// In en, this message translates to:
  /// **'Sample sentence'**
  String get speech_rule_sample;

  /// No description provided for @speech_rule_silent.
  ///
  /// In en, this message translates to:
  /// **'Not spoken'**
  String get speech_rule_silent;

  /// No description provided for @speech_rule_sounds.
  ///
  /// In en, this message translates to:
  /// **'Spoken as: {text}'**
  String speech_rule_sounds(String text);

  /// No description provided for @speech_rule_deleted.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted'**
  String get speech_rule_deleted;

  /// No description provided for @removed_from_library.
  ///
  /// In en, this message translates to:
  /// **'Removed from library'**
  String get removed_from_library;

  /// No description provided for @titles_marked_read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title marked as read} other{{count} titles marked as read}}'**
  String titles_marked_read(int count);

  /// No description provided for @titles_marked_unread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title marked as unread} other{{count} titles marked as unread}}'**
  String titles_marked_unread(int count);

  /// No description provided for @empty_category.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category yet'**
  String get empty_category;

  /// No description provided for @empty_category_hint.
  ///
  /// In en, this message translates to:
  /// **'Hold a title in the library to select it, then set its categories.'**
  String get empty_category_hint;

  /// No description provided for @library_update_found.
  ///
  /// In en, this message translates to:
  /// **'{chapters, plural, =0{No new chapters} =1{1 new chapter} other{{chapters} new chapters in {titles, plural, =1{1 title} other{{titles} titles}}}}'**
  String library_update_found(int chapters, int titles);

  /// No description provided for @library_update_skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title skipped by your update settings} other{{count} titles skipped by your update settings}}'**
  String library_update_skipped(int count);

  /// No description provided for @update_errors_cleared.
  ///
  /// In en, this message translates to:
  /// **'Update errors cleared'**
  String get update_errors_cleared;

  /// No description provided for @scale_type_fill_screen.
  ///
  /// In en, this message translates to:
  /// **'Fill screen'**
  String get scale_type_fill_screen;

  /// No description provided for @scale_type_shrink.
  ///
  /// In en, this message translates to:
  /// **'Shrink only'**
  String get scale_type_shrink;

  /// No description provided for @danmaku_outline_thin.
  ///
  /// In en, this message translates to:
  /// **'Thin'**
  String get danmaku_outline_thin;

  /// No description provided for @danmaku_outline_thick.
  ///
  /// In en, this message translates to:
  /// **'Thick'**
  String get danmaku_outline_thick;

  /// No description provided for @danmaku_no_limit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get danmaku_no_limit;

  /// No description provided for @danmaku_white.
  ///
  /// In en, this message translates to:
  /// **'All in white'**
  String get danmaku_white;

  /// No description provided for @reload_chapter.
  ///
  /// In en, this message translates to:
  /// **'Reload chapter'**
  String get reload_chapter;

  /// No description provided for @downloads_disk_full.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage. Downloads are paused.'**
  String get downloads_disk_full;

  /// No description provided for @n_chapters_queued_paused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter queued. Downloads are paused.} other{{count} chapters queued. Downloads are paused.}}'**
  String n_chapters_queued_paused(int count);

  /// No description provided for @last_backup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {when}'**
  String last_backup(String when);

  /// No description provided for @replace_summary_current_kinds.
  ///
  /// In en, this message translates to:
  /// **'{manga} manga, {anime} anime, {novels, plural, =1{1 novel} other{{novels} novels}} in your library now.'**
  String replace_summary_current_kinds(Object manga, Object anime, num novels);

  /// No description provided for @device_sync_leave_message.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted, here or there. What you delete here in the meantime comes back if this device joins again.'**
  String get device_sync_leave_message;

  /// No description provided for @download_video_quality.
  ///
  /// In en, this message translates to:
  /// **'Video quality'**
  String get download_video_quality;

  /// No description provided for @download_video_quality_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Which video an episode download takes when the source offers several.'**
  String get download_video_quality_subtitle;

  /// No description provided for @download_video_first.
  ///
  /// In en, this message translates to:
  /// **'The source\'s first'**
  String get download_video_first;

  /// No description provided for @download_video_best.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get download_video_best;

  /// No description provided for @download_video_smallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get download_video_smallest;

  /// No description provided for @keep_screen_on_while_downloading.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on while downloading'**
  String get keep_screen_on_while_downloading;

  /// No description provided for @keep_screen_on_while_downloading_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads on iPhone stop soon after the screen locks.'**
  String get keep_screen_on_while_downloading_subtitle;

  /// No description provided for @default_category.
  ///
  /// In en, this message translates to:
  /// **'Default category'**
  String get default_category;

  /// No description provided for @default_category_description.
  ///
  /// In en, this message translates to:
  /// **'Where a title goes when you add it to the library'**
  String get default_category_description;

  /// No description provided for @default_category_ask.
  ///
  /// In en, this message translates to:
  /// **'Always ask'**
  String get default_category_ask;

  /// No description provided for @default_category_none.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get default_category_none;

  /// No description provided for @added_to_category.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String added_to_category(String name);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @mark_all_as_read.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get mark_all_as_read;

  /// No description provided for @marked_as_read.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get marked_as_read;

  /// No description provided for @import_mode_message_kinds.
  ///
  /// In en, this message translates to:
  /// **'Merge this backup into your library, or replace your {kinds, select, manga{manga} anime{anime} other{manga and anime}} with it.'**
  String import_mode_message_kinds(String kinds);

  /// No description provided for @import_mode_replace_subtitle_kinds.
  ///
  /// In en, this message translates to:
  /// **'Deletes your {kinds, select, manga{manga} anime{anime} other{manga and anime}} and puts this backup\'s in their place. Everything else stays as it is.'**
  String import_mode_replace_subtitle_kinds(String kinds);

  /// No description provided for @replace_summary_title_kinds.
  ///
  /// In en, this message translates to:
  /// **'Ready to replace your {kinds, select, manga{manga} anime{anime} other{manga and anime}}'**
  String replace_summary_title_kinds(String kinds);

  /// No description provided for @replace_summary_message_kinds.
  ///
  /// In en, this message translates to:
  /// **'This deletes your {kinds, select, manga{manga} anime{anime} other{manga and anime}} ({currentCount} series) and replaces them with {backupCount} series from this backup. Everything else stays as it is, local books included. This can only be undone by rolling back.'**
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  );

  /// No description provided for @replace_result_message_kinds.
  ///
  /// In en, this message translates to:
  /// **'Replaced your {kinds, select, manga{manga} anime{anime} other{manga and anime}} with {count} series from the backup.'**
  String replace_result_message_kinds(String kinds, int count);

  /// No description provided for @skip_intro_length.
  ///
  /// In en, this message translates to:
  /// **'Skip length'**
  String get skip_intro_length;

  /// No description provided for @danmaku_delay.
  ///
  /// In en, this message translates to:
  /// **'Comment delay'**
  String get danmaku_delay;

  /// No description provided for @danmaku_delay_hint.
  ///
  /// In en, this message translates to:
  /// **'For comments that come too early (+) or too late (-). Kept for this series.'**
  String get danmaku_delay_hint;

  /// No description provided for @fullscreen_phone_info.
  ///
  /// In en, this message translates to:
  /// **'Hides the clock and battery while reading.'**
  String get fullscreen_phone_info;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'as',
    'de',
    'en',
    'es',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'th',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'as':
      return AppLocalizationsAs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
