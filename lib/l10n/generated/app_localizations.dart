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
  /// **'Open random title'**
  String get open_random_entry;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @open_video_files.
  ///
  /// In en, this message translates to:
  /// **'Open video files'**
  String get open_video_files;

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
  /// **'{count, plural, =1{You are deleting the only {entryType} of this title from the library.} other{You are deleting all {count} {entryTypePlural} of this title from the library.}}\nThis will also remove the title from your library.\n\nNote: The files themselves will not be deleted.'**
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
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

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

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

  /// No description provided for @update_named.
  ///
  /// In en, this message translates to:
  /// **'Update {name}'**
  String update_named(String name);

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
  /// **'Change source'**
  String get migrate;

  /// No description provided for @mass_migration_title.
  ///
  /// In en, this message translates to:
  /// **'Change source for all'**
  String get mass_migration_title;

  /// No description provided for @mass_migration_leave_title.
  ///
  /// In en, this message translates to:
  /// **'Stop changing sources?'**
  String get mass_migration_leave_title;

  /// No description provided for @mass_migration_leave_msg.
  ///
  /// In en, this message translates to:
  /// **'Titles already changed stay changed; the rest stay as they are.'**
  String get mass_migration_leave_msg;

  /// No description provided for @mass_migration_preview_items.
  ///
  /// In en, this message translates to:
  /// **'Choose titles'**
  String get mass_migration_preview_items;

  /// No description provided for @mass_migration_destination_source.
  ///
  /// In en, this message translates to:
  /// **'New source'**
  String get mass_migration_destination_source;

  /// No description provided for @mass_migration_no_library_items.
  ///
  /// In en, this message translates to:
  /// **'No titles in your library'**
  String get mass_migration_no_library_items;

  /// No description provided for @mass_migration_no_destination_sources.
  ///
  /// In en, this message translates to:
  /// **'No other sources are installed.'**
  String get mass_migration_no_destination_sources;

  /// No description provided for @mass_migration_installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get mass_migration_installed;

  /// No description provided for @mass_migration_item_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title} other{{count} titles}}'**
  String mass_migration_item_count(int count);

  /// No description provided for @mass_migration_select_destination_source.
  ///
  /// In en, this message translates to:
  /// **'Choose the new source'**
  String get mass_migration_select_destination_source;

  /// No description provided for @mass_migration_finding_matches.
  ///
  /// In en, this message translates to:
  /// **'Finding matches in {source} · {language}'**
  String mass_migration_finding_matches(Object source, Object language);

  /// No description provided for @mass_migration_processing_item.
  ///
  /// In en, this message translates to:
  /// **'Title {current} of {total}'**
  String mass_migration_processing_item(int current, int total);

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
  /// **'Selected to change: {count}'**
  String mass_migration_selected_to_migrate(int count);

  /// No description provided for @mass_migration_finish_review.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get mass_migration_finish_review;

  /// No description provided for @mass_migration_migrate_selected.
  ///
  /// In en, this message translates to:
  /// **'Change the source of {count, plural, =1{1 title} other{{count} titles}}'**
  String mass_migration_migrate_selected(int count);

  /// No description provided for @mass_migration_migrating_selected.
  ///
  /// In en, this message translates to:
  /// **'Changing to {source}'**
  String mass_migration_migrating_selected(Object source);

  /// No description provided for @mass_migration_no_items_selected.
  ///
  /// In en, this message translates to:
  /// **'No titles selected.'**
  String get mass_migration_no_items_selected;

  /// No description provided for @mass_migration_migrating_item.
  ///
  /// In en, this message translates to:
  /// **'Changing title {current} of {total}'**
  String mass_migration_migrating_item(int current, int total);

  /// No description provided for @mass_migration_complete.
  ///
  /// In en, this message translates to:
  /// **'Sources changed'**
  String get mass_migration_complete;

  /// No description provided for @mass_migration_complete_success_message.
  ///
  /// In en, this message translates to:
  /// **'All selected titles have their new source.'**
  String get mass_migration_complete_success_message;

  /// No description provided for @mass_migration_complete_partial_message.
  ///
  /// In en, this message translates to:
  /// **'Done, but a few titles still need a look.'**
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
  /// **'Changed'**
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
  /// **'Failed titles'**
  String get mass_migration_failed_items;

  /// No description provided for @mass_migration_exit.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mass_migration_exit;

  /// No description provided for @mass_migration_no_destination_match.
  ///
  /// In en, this message translates to:
  /// **'No destination match found'**
  String get mass_migration_no_destination_match;

  /// No description provided for @mass_migration_no_destination_chapters.
  ///
  /// In en, this message translates to:
  /// **'The new source lists no chapters, so this title\'s source can\'t be changed.'**
  String get mass_migration_no_destination_chapters;

  /// No description provided for @mass_migration_no_destination_episodes.
  ///
  /// In en, this message translates to:
  /// **'The new source lists no episodes, so this title\'s source can\'t be changed.'**
  String get mass_migration_no_destination_episodes;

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

  /// No description provided for @migrate_confirm.
  ///
  /// In en, this message translates to:
  /// **'Change source?'**
  String get migrate_confirm;

  /// No description provided for @migrate_theirs.
  ///
  /// In en, this message translates to:
  /// **'{chapters}.'**
  String migrate_theirs(String chapters);

  /// No description provided for @migrate_theirs_newest.
  ///
  /// In en, this message translates to:
  /// **'{chapters}, newest {date}.'**
  String migrate_theirs_newest(String chapters, String date);

  /// No description provided for @migrate_yours.
  ///
  /// In en, this message translates to:
  /// **'Yours: {count}.'**
  String migrate_yours(int count);

  /// No description provided for @migrate_yours_read.
  ///
  /// In en, this message translates to:
  /// **'Yours: {count}, read to {place}.'**
  String migrate_yours_read(int count, int place);

  /// No description provided for @migrate_deletes_downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Changing the source deletes the old title\'s downloads.} other{Changing the source deletes the old titles\' downloads.}}'**
  String migrate_deletes_downloads(int count);

  /// No description provided for @migrate_loses_marks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks, highlights and notes of {chapters} not listed there will be lost.'**
  String migrate_loses_marks(String chapters);

  /// No description provided for @upcoming_episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes {first}–{last}'**
  String upcoming_episodes(int first, int last);

  /// No description provided for @upcoming_chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters {first}–{last}'**
  String upcoming_chapters(int first, int last);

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
  /// **'Removes titles that are not in the library, with their history. Local files stay.'**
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

  /// No description provided for @mode_turned_off.
  ///
  /// In en, this message translates to:
  /// **'{mode} turned off'**
  String mode_turned_off(String mode);

  /// No description provided for @downloaded_only.
  ///
  /// In en, this message translates to:
  /// **'Downloaded only'**
  String get downloaded_only;

  /// No description provided for @downloaded_only_description.
  ///
  /// In en, this message translates to:
  /// **'Only show downloaded titles in your library'**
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

  /// No description provided for @stats_days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get stats_days;

  /// No description provided for @stats_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get stats_week;

  /// No description provided for @stats_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get stats_month;

  /// No description provided for @stats_year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get stats_year;

  /// No description provided for @stats_this_week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get stats_this_week;

  /// No description provided for @stats_week_figure.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get stats_week_figure;

  /// No description provided for @stats_day_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String stats_day_count(int count);

  /// No description provided for @stats_this_month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get stats_this_month;

  /// No description provided for @stats_this_year.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get stats_this_year;

  /// No description provided for @stats_in_a_row.
  ///
  /// In en, this message translates to:
  /// **'in a row'**
  String get stats_in_a_row;

  /// No description provided for @stats_words_saved.
  ///
  /// In en, this message translates to:
  /// **'words saved'**
  String get stats_words_saved;

  /// No description provided for @stats_minutes_a_day.
  ///
  /// In en, this message translates to:
  /// **'Minutes a day'**
  String get stats_minutes_a_day;

  /// No description provided for @stats_hours_a_month.
  ///
  /// In en, this message translates to:
  /// **'Hours a month'**
  String get stats_hours_a_month;

  /// No description provided for @stats_counted_since.
  ///
  /// In en, this message translates to:
  /// **'Counted since {date}. Nothing from before is known.'**
  String stats_counted_since(String date);

  /// No description provided for @stats_nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing read or watched'**
  String get stats_nothing;

  /// No description provided for @stats_characters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character} other{{count} characters}}'**
  String stats_characters(int count);

  /// No description provided for @stats_words.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String stats_words(int count);

  /// No description provided for @audiobook.
  ///
  /// In en, this message translates to:
  /// **'Audiobook'**
  String get audiobook;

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
  /// **'The packages Tabiyomi is built with, and their licenses'**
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

  /// No description provided for @update_these_titles.
  ///
  /// In en, this message translates to:
  /// **'Update these titles'**
  String get update_these_titles;

  /// No description provided for @show_in_the_library.
  ///
  /// In en, this message translates to:
  /// **'Show in the library'**
  String get show_in_the_library;

  /// No description provided for @all_categories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get all_categories;

  /// No description provided for @all_categories_hint.
  ///
  /// In en, this message translates to:
  /// **'Order, add, delete'**
  String get all_categories_hint;

  /// No description provided for @category_hidden.
  ///
  /// In en, this message translates to:
  /// **'Hid “{name}”'**
  String category_hidden(String name);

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
  /// **'Follow the device'**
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
  /// **'Pure black'**
  String get pure_black_dark_mode;

  /// No description provided for @tint_surfaces_with_palette.
  ///
  /// In en, this message translates to:
  /// **'Tint backgrounds'**
  String get tint_surfaces_with_palette;

  /// No description provided for @tint_surfaces_with_palette_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Colors backgrounds, cards and bars too, not only buttons'**
  String get tint_surfaces_with_palette_subtitle;

  /// No description provided for @timestamp.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get timestamp;

  /// No description provided for @relative_timestamp.
  ///
  /// In en, this message translates to:
  /// **'Relative dates'**
  String get relative_timestamp;

  /// No description provided for @relative_timestamp_short.
  ///
  /// In en, this message translates to:
  /// **'Short (Today, Yesterday)'**
  String get relative_timestamp_short;

  /// No description provided for @relative_timestamp_long.
  ///
  /// In en, this message translates to:
  /// **'Long (3 days ago)'**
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
  /// **'Display, pages, controls, chapters'**
  String get reader_subtitle;

  /// No description provided for @reading_mode_vertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get reading_mode_vertical;

  /// No description provided for @reading_mode_left_to_right.
  ///
  /// In en, this message translates to:
  /// **'Left to right'**
  String get reading_mode_left_to_right;

  /// No description provided for @reading_mode_right_to_left.
  ///
  /// In en, this message translates to:
  /// **'Right to left'**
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

  /// No description provided for @double_tap.
  ///
  /// In en, this message translates to:
  /// **'Double tap'**
  String get double_tap;

  /// No description provided for @zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoom;

  /// No description provided for @panel_by_panel.
  ///
  /// In en, this message translates to:
  /// **'Panel by panel'**
  String get panel_by_panel;

  /// No description provided for @sharpen_pages.
  ///
  /// In en, this message translates to:
  /// **'Sharpen soft pages'**
  String get sharpen_pages;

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

  /// No description provided for @on_my_device.
  ///
  /// In en, this message translates to:
  /// **'{device, select, ipad{On My iPad} other{On My iPhone}}'**
  String on_my_device(String device);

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
  /// **'After a library update, queue the new unread chapters of titles already in the library'**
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
  /// **'While reading a downloaded chapter of a title in the library, download the next unread ones.'**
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
  /// **'While watching a downloaded episode of a title in the library, download the next unwatched ones.'**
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

  /// No description provided for @all_pages.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get all_pages;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String page(Object page);

  /// No description provided for @global_search.
  ///
  /// In en, this message translates to:
  /// **'Search all sources'**
  String get global_search;

  /// No description provided for @color_blend_level.
  ///
  /// In en, this message translates to:
  /// **'Tint strength'**
  String get color_blend_level;

  /// No description provided for @accent_from_covers.
  ///
  /// In en, this message translates to:
  /// **'Colors from covers'**
  String get accent_from_covers;

  /// No description provided for @accent_from_covers_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A title\'s buttons and links take the color of its cover'**
  String get accent_from_covers_subtitle;

  /// No description provided for @own_color.
  ///
  /// In en, this message translates to:
  /// **'Own color'**
  String get own_color;

  /// No description provided for @own_color_hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get own_color_hue;

  /// No description provided for @own_color_lightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get own_color_lightness;

  /// No description provided for @own_color_hex.
  ///
  /// In en, this message translates to:
  /// **'Hex code'**
  String get own_color_hex;

  /// No description provided for @own_color_hex_help.
  ///
  /// In en, this message translates to:
  /// **'Six characters, 0-9 and A-F.'**
  String get own_color_hex_help;

  /// No description provided for @own_color_use.
  ///
  /// In en, this message translates to:
  /// **'Use color'**
  String get own_color_use;

  /// No description provided for @app_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get app_icon;

  /// No description provided for @app_icon_failed.
  ///
  /// In en, this message translates to:
  /// **'The icon couldn\'t be changed'**
  String get app_icon_failed;

  /// No description provided for @color_persimmon.
  ///
  /// In en, this message translates to:
  /// **'Persimmon'**
  String get color_persimmon;

  /// No description provided for @color_pine.
  ///
  /// In en, this message translates to:
  /// **'Pine'**
  String get color_pine;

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
  /// **'No results'**
  String get no_result;

  /// No description provided for @settings_search_none.
  ///
  /// In en, this message translates to:
  /// **'No setting found for “{query}”'**
  String settings_search_none(String query);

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

  /// No description provided for @downloads_done_and_failed.
  ///
  /// In en, this message translates to:
  /// **'{done} downloaded, {failed} failed'**
  String downloads_done_and_failed(int done, int failed);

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
  /// **'Backup restored, but not synced yet: {reason}\nThe next sync sends it.'**
  String restore_sync_push_failed(String reason);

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

  /// No description provided for @sync_pair_anew.
  ///
  /// In en, this message translates to:
  /// **'Pair again'**
  String get sync_pair_anew;

  /// No description provided for @sync_unpaired.
  ///
  /// In en, this message translates to:
  /// **'No longer paired'**
  String get sync_unpaired;

  /// No description provided for @sync_away_help.
  ///
  /// In en, this message translates to:
  /// **'Keep both on the same network or Tailscale.'**
  String get sync_away_help;

  /// No description provided for @sync_away.
  ///
  /// In en, this message translates to:
  /// **'Host not reachable'**
  String get sync_away;

  /// No description provided for @sync_with_this_device.
  ///
  /// In en, this message translates to:
  /// **'With this device\'s host'**
  String get sync_with_this_device;

  /// No description provided for @sync_with_host.
  ///
  /// In en, this message translates to:
  /// **'With the host at {server}'**
  String sync_with_host(String server);

  /// No description provided for @sync_never.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get sync_never;

  /// No description provided for @sync_last.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {when}'**
  String sync_last(String when);

  /// No description provided for @sync_synced_at.
  ///
  /// In en, this message translates to:
  /// **'Synced at {time}'**
  String sync_synced_at(String time);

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
  /// **'Sync now'**
  String get sync_button_sync;

  /// No description provided for @sync_button_upload.
  ///
  /// In en, this message translates to:
  /// **'Upload only'**
  String get sync_button_upload;

  /// No description provided for @sync_upload_what.
  ///
  /// In en, this message translates to:
  /// **'The host takes over this {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}\'s library'**
  String sync_upload_what(String device);

  /// No description provided for @sync_button_upload_info.
  ///
  /// In en, this message translates to:
  /// **'This device\'s data will overwrite the host\'s for anything it also has. Nothing on the host gets deleted.'**
  String get sync_button_upload_info;

  /// No description provided for @sync_button_download.
  ///
  /// In en, this message translates to:
  /// **'Download only'**
  String get sync_button_download;

  /// No description provided for @sync_download_what.
  ///
  /// In en, this message translates to:
  /// **'This {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}} gets everything from the host'**
  String sync_download_what(String device);

  /// No description provided for @sync_button_download_info.
  ///
  /// In en, this message translates to:
  /// **'Pulls in everything from the host. Nothing on this device gets deleted.'**
  String get sync_button_download_info;

  /// No description provided for @sync_status_unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Pair with the host again.'**
  String get sync_status_unauthorized;

  /// No description provided for @sync_on.
  ///
  /// In en, this message translates to:
  /// **'Sync automatically'**
  String get sync_on;

  /// No description provided for @sync_auto.
  ///
  /// In en, this message translates to:
  /// **'Also while the app is open'**
  String get sync_auto;

  /// No description provided for @sync_once.
  ///
  /// In en, this message translates to:
  /// **'Once, in one direction'**
  String get sync_once;

  /// No description provided for @sync_devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get sync_devices;

  /// No description provided for @sync_when_info.
  ///
  /// In en, this message translates to:
  /// **'As you open, leave and come back to the app'**
  String get sync_when_info;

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
  /// **'Reorder the tabs and switch them on or off'**
  String get reorder_navigation_description;

  /// No description provided for @nav_always_shown.
  ///
  /// In en, this message translates to:
  /// **'Always shown'**
  String get nav_always_shown;

  /// No description provided for @nav_not_shown.
  ///
  /// In en, this message translates to:
  /// **'Not in the bar'**
  String get nav_not_shown;

  /// No description provided for @nav_shown_as.
  ///
  /// In en, this message translates to:
  /// **'In the bar as {name}'**
  String nav_shown_as(String name);

  /// No description provided for @nav_order_help.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. Library and Activity take a part\'s name when it is the only one on.'**
  String get nav_order_help;

  /// No description provided for @tab_bar.
  ///
  /// In en, this message translates to:
  /// **'Tab bar'**
  String get tab_bar;

  /// No description provided for @tab_bar_glass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get tab_bar_glass;

  /// No description provided for @tab_bar_plain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get tab_bar_plain;

  /// No description provided for @tab_bar_small.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get tab_bar_small;

  /// No description provided for @show_updates_badge.
  ///
  /// In en, this message translates to:
  /// **'Show badge for new chapters'**
  String get show_updates_badge;

  /// No description provided for @show_updates_badge_description.
  ///
  /// In en, this message translates to:
  /// **'Count the chapters found since you last opened Updates'**
  String get show_updates_badge_description;

  /// No description provided for @full_screen_player.
  ///
  /// In en, this message translates to:
  /// **'Use fullscreen'**
  String get full_screen_player;

  /// No description provided for @episode_progress.
  ///
  /// In en, this message translates to:
  /// **'{n} in'**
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

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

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
  /// **'Show a tooltip on the Library tab explaining that double-tapping opens Global Search'**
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
  /// **'Fill'**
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

  /// No description provided for @page_preload_amount.
  ///
  /// In en, this message translates to:
  /// **'Pages loaded ahead'**
  String get page_preload_amount;

  /// No description provided for @page_preload_amount_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How many pages to load ahead while reading. More make reading smoother but use more storage and data.'**
  String get page_preload_amount_subtitle;

  /// No description provided for @image_loading_error.
  ///
  /// In en, this message translates to:
  /// **'This image couldn\'t be loaded'**
  String get image_loading_error;

  /// No description provided for @page_error_no_connection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get page_error_no_connection;

  /// No description provided for @page_error_busy.
  ///
  /// In en, this message translates to:
  /// **'The server is busy'**
  String get page_error_busy;

  /// No description provided for @page_error_not_found.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get page_error_not_found;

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

  /// No description provided for @background_from_page.
  ///
  /// In en, this message translates to:
  /// **'From the page'**
  String get background_from_page;

  /// No description provided for @background_from_page_hint.
  ///
  /// In en, this message translates to:
  /// **'Pages take the color of their own edges; strips stay black'**
  String get background_from_page_hint;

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
  /// **'Cancel all for this title'**
  String get cancel_all_for_this_series;

  /// No description provided for @move_to_top.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get move_to_top;

  /// No description provided for @move_series_to_top.
  ///
  /// In en, this message translates to:
  /// **'Move title to top'**
  String get move_series_to_top;

  /// No description provided for @move_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Move to bottom'**
  String get move_to_bottom;

  /// No description provided for @move_series_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Move title to bottom'**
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
  /// **'Log out of {tracker}?'**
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

  /// No description provided for @backup_now_without_keys.
  ///
  /// In en, this message translates to:
  /// **'Everything but keys and sign-ins'**
  String get backup_now_without_keys;

  /// No description provided for @backup_now_all.
  ///
  /// In en, this message translates to:
  /// **'Everything, with keys and sign-ins'**
  String get backup_now_all;

  /// No description provided for @back_up_now.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get back_up_now;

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

  /// No description provided for @backup_store_unencrypted.
  ///
  /// In en, this message translates to:
  /// **'Store unencrypted'**
  String get backup_store_unencrypted;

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

  /// No description provided for @restore_sync_question_title.
  ///
  /// In en, this message translates to:
  /// **'Sync this restore?'**
  String get restore_sync_question_title;

  /// No description provided for @restore_sync_question_message_replace.
  ///
  /// In en, this message translates to:
  /// **'This device syncs with your other devices. Upload the restored library now? What the backup holds replaces what they have; titles it lacks stay there. If not, nothing is uploaded.'**
  String get restore_sync_question_message_replace;

  /// No description provided for @restore_sync_question_message_merge.
  ///
  /// In en, this message translates to:
  /// **'This device syncs with your other devices. Sync what this restore changed now? Newer data on them is kept. If not, it goes up with the next sync.'**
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
  /// **'Sync is turned off. Turn it back on and upload the restored data?'**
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
  /// **'Syncing the restored data…'**
  String get restore_sync_uploading;

  /// No description provided for @restore_sync_upload_success.
  ///
  /// In en, this message translates to:
  /// **'Restored data synced'**
  String get restore_sync_upload_success;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @tracking_warning_info.
  ///
  /// In en, this message translates to:
  /// **'What you read or watch is sent to these sites. Link a title with Tracking on its page.'**
  String get tracking_warning_info;

  /// No description provided for @use_page_tap_zones.
  ///
  /// In en, this message translates to:
  /// **'Tap the sides to turn pages'**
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

  /// No description provided for @restore_here.
  ///
  /// In en, this message translates to:
  /// **'Restore here'**
  String get restore_here;

  /// No description provided for @save_as.
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get save_as;

  /// No description provided for @backups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backups;

  /// No description provided for @by_name.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get by_name;

  /// No description provided for @chapter_order.
  ///
  /// In en, this message translates to:
  /// **'Chapter order'**
  String get chapter_order;

  /// No description provided for @sort_in_order.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get sort_in_order;

  /// No description provided for @sort_by_date.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get sort_by_date;

  /// No description provided for @sort_by_group.
  ///
  /// In en, this message translates to:
  /// **'By group'**
  String get sort_by_group;

  /// No description provided for @sort_first_to_last.
  ///
  /// In en, this message translates to:
  /// **'First to last'**
  String get sort_first_to_last;

  /// No description provided for @sort_last_to_first.
  ///
  /// In en, this message translates to:
  /// **'Last to first'**
  String get sort_last_to_first;

  /// No description provided for @sort_oldest_first.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sort_oldest_first;

  /// No description provided for @sort_newest_first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sort_newest_first;

  /// No description provided for @sort_a_to_z.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get sort_a_to_z;

  /// No description provided for @sort_z_to_a.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get sort_z_to_a;

  /// No description provided for @use_for_all_manga.
  ///
  /// In en, this message translates to:
  /// **'Use for all manga'**
  String get use_for_all_manga;

  /// No description provided for @use_for_all_novels.
  ///
  /// In en, this message translates to:
  /// **'Use for all novels'**
  String get use_for_all_novels;

  /// No description provided for @use_for_all_anime.
  ///
  /// In en, this message translates to:
  /// **'Use for all anime'**
  String get use_for_all_anime;

  /// No description provided for @default_order_changed.
  ///
  /// In en, this message translates to:
  /// **'Default order changed'**
  String get default_order_changed;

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

  /// No description provided for @video_audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get video_audio;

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

  /// No description provided for @skip_back_forward_by.
  ///
  /// In en, this message translates to:
  /// **'Skip back and forward by'**
  String get skip_back_forward_by;

  /// No description provided for @skip_back_forward_by_info.
  ///
  /// In en, this message translates to:
  /// **'In the player, on the lock screen and in read aloud'**
  String get skip_back_forward_by_info;

  /// No description provided for @enable_auto_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip automatically'**
  String get enable_auto_skip;

  /// No description provided for @aniskip_button_timeout.
  ///
  /// In en, this message translates to:
  /// **'Skip button stays for'**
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
  /// **'Off shows a Skip button instead'**
  String get enable_auto_skip_info;

  /// No description provided for @aniskip_about.
  ///
  /// In en, this message translates to:
  /// **'From AniSkip for anime, from TheIntroDB and IntroDB for other series and films'**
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
  /// **'The times couldn\'t be loaded'**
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
  /// **'Used where viewers marked none.'**
  String get own_skip_times_info;

  /// No description provided for @skip_button_jumps.
  ///
  /// In en, this message translates to:
  /// **'Skip button jumps'**
  String get skip_button_jumps;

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

  /// No description provided for @skip_ending_too_long.
  ///
  /// In en, this message translates to:
  /// **'Not skipped: an ending has to be shorter than half the episode'**
  String get skip_ending_too_long;

  /// No description provided for @skip_ending_too_long_file.
  ///
  /// In en, this message translates to:
  /// **'Not skipped: an ending has to be shorter than half the file'**
  String get skip_ending_too_long_file;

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
  /// **'Under Wayland, not applied on opening: switching the window to fullscreen can freeze the app (a Flutter bug)'**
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

  /// No description provided for @library_update_progress.
  ///
  /// In en, this message translates to:
  /// **'{cur} of {max}{failed, plural, =0{} other{ · {failed} failed}}'**
  String library_update_progress(Object cur, num failed, Object max);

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

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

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
  /// **'Off, episodes start without subtitles until you pick a track'**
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

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @cache_cleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cache_cleared;

  /// No description provided for @clear_cache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clear_cache;

  /// No description provided for @backup_source_accounts_info.
  ///
  /// In en, this message translates to:
  /// **'Accounts typed into a source\'s settings are saved only when the backup has a password'**
  String get backup_source_accounts_info;

  /// No description provided for @backup_keys_and_sign_ins.
  ///
  /// In en, this message translates to:
  /// **'Keys and sign-ins'**
  String get backup_keys_and_sign_ins;

  /// No description provided for @backup_keys_and_sign_ins_info.
  ///
  /// In en, this message translates to:
  /// **'Trackers, cookies, and translator, AI and speech keys'**
  String get backup_keys_and_sign_ins_info;

  /// No description provided for @backup_keys_locked_note.
  ///
  /// In en, this message translates to:
  /// **'The file is locked with a password. Nobody can open it without that password.'**
  String get backup_keys_locked_note;

  /// No description provided for @backup_lock_title.
  ///
  /// In en, this message translates to:
  /// **'Lock this backup'**
  String get backup_lock_title;

  /// No description provided for @backup_lock_info.
  ///
  /// In en, this message translates to:
  /// **'Nobody can open the file without this password, not even to get your library back. Keep it somewhere safe.'**
  String get backup_lock_info;

  /// No description provided for @backup_use_saved_password.
  ///
  /// In en, this message translates to:
  /// **'Use my backup password'**
  String get backup_use_saved_password;

  /// No description provided for @backup_creating.
  ///
  /// In en, this message translates to:
  /// **'Creating the backup…'**
  String get backup_creating;

  /// No description provided for @backup_opening.
  ///
  /// In en, this message translates to:
  /// **'Opening the backup…'**
  String get backup_opening;

  /// No description provided for @backup_locked_keys_info.
  ///
  /// In en, this message translates to:
  /// **'This backup holds keys and sign-ins. Enter the password it was locked with.'**
  String get backup_locked_keys_info;

  /// No description provided for @backup_damaged.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged or incomplete.'**
  String get backup_damaged;

  /// No description provided for @backup_holds.
  ///
  /// In en, this message translates to:
  /// **'This backup holds:'**
  String get backup_holds;

  /// No description provided for @backup_sign_ins_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sign-in} other{{count} sign-ins}}'**
  String backup_sign_ins_count(int count);

  /// No description provided for @backup_keys_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 key} other{{count} keys}}'**
  String backup_keys_count(int count);

  /// No description provided for @backup_cookie_sites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cookies for 1 site} other{Cookies for {count} sites}}'**
  String backup_cookie_sites(int count);

  /// No description provided for @backup_list_line.
  ///
  /// In en, this message translates to:
  /// **'{what}: {names}'**
  String backup_list_line(String what, String names);

  /// No description provided for @backup_cookies_of_sites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{the cookies of 1 site} other{the cookies of {count} sites}}'**
  String backup_cookies_of_sites(int count);

  /// No description provided for @backup_differs.
  ///
  /// In en, this message translates to:
  /// **'This device has its own for: {names}.'**
  String backup_differs(String names);

  /// No description provided for @backup_keep_device.
  ///
  /// In en, this message translates to:
  /// **'Keep this device\'s'**
  String get backup_keep_device;

  /// No description provided for @backup_use_file.
  ///
  /// In en, this message translates to:
  /// **'Use the backup\'s'**
  String get backup_use_file;

  /// No description provided for @backup_came_along.
  ///
  /// In en, this message translates to:
  /// **'Restored:'**
  String get backup_came_along;

  /// No description provided for @backup_nothing_came.
  ///
  /// In en, this message translates to:
  /// **'No sign-ins or keys were changed.'**
  String get backup_nothing_came;

  /// No description provided for @backup_by_hand.
  ///
  /// In en, this message translates to:
  /// **'Still to do by hand: pair for sync again if you use it; download or import your chapters, episodes and books again; and set up the book reader, whose settings each device keeps for itself.'**
  String get backup_by_hand;

  /// No description provided for @backup_keys_not_saved.
  ///
  /// In en, this message translates to:
  /// **'Some keys or sign-ins could not be saved on this device. Enter them again in Settings.'**
  String get backup_keys_not_saved;

  /// No description provided for @backup_password_missing.
  ///
  /// In en, this message translates to:
  /// **'the password is missing on this device. Set it again in Backup and sync.'**
  String get backup_password_missing;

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

  /// No description provided for @remove_extensions_repo.
  ///
  /// In en, this message translates to:
  /// **'Remove repo URL'**
  String get remove_extensions_repo;

  /// No description provided for @url_cannot_be_empty.
  ///
  /// In en, this message translates to:
  /// **'URL cannot be empty'**
  String get url_cannot_be_empty;

  /// No description provided for @repo_url.
  ///
  /// In en, this message translates to:
  /// **'Repository address'**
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
  /// **'Removes every source, installed extensions included'**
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
  /// **'Source is not installed'**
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

  /// No description provided for @find_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Find subtitles'**
  String get find_subtitles;

  /// No description provided for @subtitle_fits.
  ///
  /// In en, this message translates to:
  /// **'Fits this video'**
  String get subtitle_fits;

  /// No description provided for @subtitle_hearing.
  ///
  /// In en, this message translates to:
  /// **'for the hard of hearing'**
  String get subtitle_hearing;

  /// No description provided for @subtitle_on_page.
  ///
  /// In en, this message translates to:
  /// **'opens the site\'s page'**
  String get subtitle_on_page;

  /// No description provided for @subtitle_first_line.
  ///
  /// In en, this message translates to:
  /// **'First line'**
  String get subtitle_first_line;

  /// No description provided for @subtitle_second_line.
  ///
  /// In en, this message translates to:
  /// **'Second line'**
  String get subtitle_second_line;

  /// No description provided for @subtitle_by_itself.
  ///
  /// In en, this message translates to:
  /// **'Find the next episode\'s subtitles automatically'**
  String get subtitle_by_itself;

  /// No description provided for @subtitle_word_timeout.
  ///
  /// In en, this message translates to:
  /// **'no answer'**
  String get subtitle_word_timeout;

  /// No description provided for @subtitle_word_limit.
  ///
  /// In en, this message translates to:
  /// **'limit'**
  String get subtitle_word_limit;

  /// No description provided for @subtitle_word_refused.
  ///
  /// In en, this message translates to:
  /// **'refused'**
  String get subtitle_word_refused;

  /// No description provided for @subtitle_word_unreachable.
  ///
  /// In en, this message translates to:
  /// **'offline'**
  String get subtitle_word_unreachable;

  /// No description provided for @subtitle_word_key.
  ///
  /// In en, this message translates to:
  /// **'key refused'**
  String get subtitle_word_key;

  /// No description provided for @subtitle_switch_off.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get subtitle_switch_off;

  /// No description provided for @subtitle_switch_on.
  ///
  /// In en, this message translates to:
  /// **'Switch on'**
  String get subtitle_switch_on;

  /// No description provided for @subtitle_add_key.
  ///
  /// In en, this message translates to:
  /// **'Add key'**
  String get subtitle_add_key;

  /// No description provided for @subtitle_change_key.
  ///
  /// In en, this message translates to:
  /// **'Change key'**
  String get subtitle_change_key;

  /// No description provided for @subtitle_keys.
  ///
  /// In en, this message translates to:
  /// **'Keys for subtitle sources'**
  String get subtitle_keys;

  /// No description provided for @subtitle_key_added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get subtitle_key_added;

  /// No description provided for @subtitle_key_missing.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get subtitle_key_missing;

  /// No description provided for @subtitle_key_unchecked.
  ///
  /// In en, this message translates to:
  /// **'Saved, but it couldn\'t be checked now'**
  String get subtitle_key_unchecked;

  /// No description provided for @subtitle_key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get subtitle_key;

  /// No description provided for @subtitle_second_delay.
  ///
  /// In en, this message translates to:
  /// **'Second line delay'**
  String get subtitle_second_delay;

  /// No description provided for @learning_line_back.
  ///
  /// In en, this message translates to:
  /// **'Line back'**
  String get learning_line_back;

  /// No description provided for @learning_line_again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get learning_line_again;

  /// No description provided for @learning_line_next.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get learning_line_next;

  /// No description provided for @learning_hold_to_see.
  ///
  /// In en, this message translates to:
  /// **'Hold to see the line'**
  String get learning_hold_to_see;

  /// No description provided for @learning_all_lines.
  ///
  /// In en, this message translates to:
  /// **'All lines'**
  String get learning_all_lines;

  /// No description provided for @learning_search_lines.
  ///
  /// In en, this message translates to:
  /// **'Search the lines'**
  String get learning_search_lines;

  /// No description provided for @learning_timing.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get learning_timing;

  /// No description provided for @learning_tap_heard.
  ///
  /// In en, this message translates to:
  /// **'Tap the line you hear'**
  String get learning_tap_heard;

  /// No description provided for @learning_tap_heard_info.
  ///
  /// In en, this message translates to:
  /// **'The video plays on. The subtitles are moved so that this line comes now.'**
  String get learning_tap_heard_info;

  /// No description provided for @learning_later.
  ///
  /// In en, this message translates to:
  /// **'Now {seconds} s later than the file says'**
  String learning_later(String seconds);

  /// No description provided for @learning_earlier.
  ///
  /// In en, this message translates to:
  /// **'Now {seconds} s earlier than the file says'**
  String learning_earlier(String seconds);

  /// No description provided for @learning_lines_so_far.
  ///
  /// In en, this message translates to:
  /// **'This subtitle is inside the video file, so its lines are listed as they play'**
  String get learning_lines_so_far;

  /// No description provided for @learning_lines_pictures.
  ///
  /// In en, this message translates to:
  /// **'These subtitles are pictures, so they can\'t be listed'**
  String get learning_lines_pictures;

  /// No description provided for @learning_lines_none.
  ///
  /// In en, this message translates to:
  /// **'No subtitle is on'**
  String get learning_lines_none;

  /// No description provided for @learning_no_words.
  ///
  /// In en, this message translates to:
  /// **'No words found there'**
  String get learning_no_words;

  /// No description provided for @learning_read_failed.
  ///
  /// In en, this message translates to:
  /// **'The picture couldn\'t be read'**
  String get learning_read_failed;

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

  /// No description provided for @read_next.
  ///
  /// In en, this message translates to:
  /// **'Read next'**
  String get read_next;

  /// No description provided for @watch_next.
  ///
  /// In en, this message translates to:
  /// **'Watch next'**
  String get watch_next;

  /// No description provided for @count_left.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String count_left(int count);

  /// No description provided for @percent_left.
  ///
  /// In en, this message translates to:
  /// **'{percent}% left'**
  String percent_left(int percent);

  /// No description provided for @n_downloaded.
  ///
  /// In en, this message translates to:
  /// **'{count} downloaded'**
  String n_downloaded(int count);

  /// No description provided for @n_unread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String n_unread(int count);

  /// No description provided for @n_unwatched.
  ///
  /// In en, this message translates to:
  /// **'{count} unwatched'**
  String n_unwatched(int count);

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
  /// **'Change this if videos stutter, glitch or crash'**
  String get enable_hardware_accel_info;

  /// No description provided for @track_library_navigate.
  ///
  /// In en, this message translates to:
  /// **'Show in library'**
  String get track_library_navigate;

  /// No description provided for @track_library_add_confirm.
  ///
  /// In en, this message translates to:
  /// **'Add this title to your library?'**
  String get track_library_add_confirm;

  /// No description provided for @tracker_not_signed_in.
  ///
  /// In en, this message translates to:
  /// **'Not signed in. Sign in under Settings > Tracking.'**
  String get tracker_not_signed_in;

  /// No description provided for @tracker_linked.
  ///
  /// In en, this message translates to:
  /// **'Linked to {tracker}'**
  String tracker_linked(String tracker);

  /// No description provided for @mark_range_as_read.
  ///
  /// In en, this message translates to:
  /// **'Mark {range} as read'**
  String mark_range_as_read(String range);

  /// No description provided for @mark_range_as_watched.
  ///
  /// In en, this message translates to:
  /// **'Mark {range} as watched'**
  String mark_range_as_watched(String range);

  /// No description provided for @tracker_unlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get tracker_unlink;

  /// No description provided for @tracker_not_on_list.
  ///
  /// In en, this message translates to:
  /// **'Not on your list'**
  String get tracker_not_on_list;

  /// No description provided for @tracker_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking your list…'**
  String get tracker_checking;

  /// No description provided for @tracker_check_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not check your list'**
  String get tracker_check_failed;

  /// No description provided for @tracker_add_as.
  ///
  /// In en, this message translates to:
  /// **'Add to {tracker} as'**
  String tracker_add_as(String tracker);

  /// No description provided for @tracker_at_episode.
  ///
  /// In en, this message translates to:
  /// **'You are at episode {number}'**
  String tracker_at_episode(int number);

  /// No description provided for @tracker_at_chapter.
  ///
  /// In en, this message translates to:
  /// **'You are at chapter {number}'**
  String tracker_at_chapter(int number);

  /// No description provided for @tracker_is_this_it.
  ///
  /// In en, this message translates to:
  /// **'Is this it?'**
  String get tracker_is_this_it;

  /// No description provided for @tracker_link_it.
  ///
  /// In en, this message translates to:
  /// **'Yes, link it'**
  String get tracker_link_it;

  /// No description provided for @tracker_search_another.
  ///
  /// In en, this message translates to:
  /// **'Search for another'**
  String get tracker_search_another;

  /// No description provided for @tracker_finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get tracker_finished;

  /// No description provided for @format_ona.
  ///
  /// In en, this message translates to:
  /// **'Web series'**
  String get format_ona;

  /// No description provided for @format_movie.
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get format_movie;

  /// No description provided for @format_tv.
  ///
  /// In en, this message translates to:
  /// **'TV series'**
  String get format_tv;

  /// No description provided for @format_special.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get format_special;

  /// No description provided for @format_music.
  ///
  /// In en, this message translates to:
  /// **'Music video'**
  String get format_music;

  /// No description provided for @format_one_shot.
  ///
  /// In en, this message translates to:
  /// **'One-shot'**
  String get format_one_shot;

  /// No description provided for @format_light_novel.
  ///
  /// In en, this message translates to:
  /// **'Light novel'**
  String get format_light_novel;

  /// No description provided for @tracker_airing.
  ///
  /// In en, this message translates to:
  /// **'Airing'**
  String get tracker_airing;

  /// No description provided for @tracker_not_out.
  ///
  /// In en, this message translates to:
  /// **'Not out yet'**
  String get tracker_not_out;

  /// No description provided for @tracker_aired_of.
  ///
  /// In en, this message translates to:
  /// **'{aired} of {count} episodes'**
  String tracker_aired_of(int aired, int count);

  /// No description provided for @tracker_open_on.
  ///
  /// In en, this message translates to:
  /// **'Open on {tracker}'**
  String tracker_open_on(String tracker);

  /// No description provided for @tracker_stop_info.
  ///
  /// In en, this message translates to:
  /// **'Your list on the site stays as it is'**
  String get tracker_stop_info;

  /// No description provided for @tracker_remove_from_list.
  ///
  /// In en, this message translates to:
  /// **'Remove from my list'**
  String get tracker_remove_from_list;

  /// No description provided for @tracker_remove_info.
  ///
  /// In en, this message translates to:
  /// **'Deletes status, score and dates there'**
  String get tracker_remove_info;

  /// No description provided for @tracker_removed.
  ///
  /// In en, this message translates to:
  /// **'Removed from your {tracker} list'**
  String tracker_removed(String tracker);

  /// No description provided for @tracker_remove_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove it from your {tracker} list'**
  String tracker_remove_failed(String tracker);

  /// No description provided for @tracker_stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped tracking on {tracker}'**
  String tracker_stopped(String tracker);

  /// No description provided for @tracker_season_entry.
  ///
  /// In en, this message translates to:
  /// **'Season {number} is an entry of its own on {tracker}'**
  String tracker_season_entry(int number, String tracker);

  /// No description provided for @tracker_link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get tracker_link;

  /// No description provided for @tracker_link_season.
  ///
  /// In en, this message translates to:
  /// **'Link season {number}'**
  String tracker_link_season(int number);

  /// No description provided for @tracker_link_all.
  ///
  /// In en, this message translates to:
  /// **'Yes, link them all'**
  String get tracker_link_all;

  /// No description provided for @tracker_link_all_seasons.
  ///
  /// In en, this message translates to:
  /// **'Link all seasons'**
  String get tracker_link_all_seasons;

  /// No description provided for @tracker_seasons_do_not_fit.
  ///
  /// In en, this message translates to:
  /// **'The seasons on {tracker} do not add up to the episodes here'**
  String tracker_seasons_do_not_fit(String tracker);

  /// No description provided for @tracker_seasons_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'The seasons on {tracker} didn\'t load'**
  String tracker_seasons_not_loaded(String tracker);

  /// No description provided for @tracker_season_entries.
  ///
  /// In en, this message translates to:
  /// **'{tracker} · {entries, plural, =1{1 entry} other{{entries} entries}}, {episodes, plural, =1{1 episode} other{{episodes} episodes}}'**
  String tracker_season_entries(String tracker, int entries, int episodes);

  /// No description provided for @tracker_your_number_of.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, anime{Your episode {here} is episode {number} of {season}} other{Your chapter {here} is chapter {number} of {season}}}'**
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  );

  /// No description provided for @tracker_your_number.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, anime{Your episode {here} is episode {number} there} other{Your chapter {here} is chapter {number} there}}'**
  String tracker_your_number(String kind, int here, int number);

  /// No description provided for @tracker_mark_before.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mark the one before it as completed} other{Mark the {count} before it as completed}}'**
  String tracker_mark_before(int count);

  /// No description provided for @tracker_watched_up_to.
  ///
  /// In en, this message translates to:
  /// **'You have watched up to {number} here'**
  String tracker_watched_up_to(int number);

  /// No description provided for @tracker_other_seasons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other season} other{{count} other seasons}}'**
  String tracker_other_seasons(int count);

  /// No description provided for @tracker_episode_range.
  ///
  /// In en, this message translates to:
  /// **'{first} to {last}'**
  String tracker_episode_range(int first, int last);

  /// No description provided for @tracker_begins_at.
  ///
  /// In en, this message translates to:
  /// **'Begins at episode {number}'**
  String tracker_begins_at(int number);

  /// No description provided for @tracker_begins_title.
  ///
  /// In en, this message translates to:
  /// **'Begins at episode'**
  String get tracker_begins_title;

  /// No description provided for @tracker_later_seasons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 later season} other{{count} later seasons}}'**
  String tracker_later_seasons(int count);

  /// No description provided for @tracker_earlier_seasons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 earlier season} other{{count} earlier seasons}}'**
  String tracker_earlier_seasons(int count);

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
  /// **'Restore mpv files'**
  String get mpv_redownload;

  /// No description provided for @mpv_redownload_info.
  ///
  /// In en, this message translates to:
  /// **'Replaces the old config files with new ones'**
  String get mpv_redownload_info;

  /// No description provided for @mpv_download.
  ///
  /// In en, this message translates to:
  /// **'mpv needs its settings files. Add them now?'**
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

  /// No description provided for @audio_languages_help.
  ///
  /// In en, this message translates to:
  /// **'A video with several audio tracks starts with the first of these languages it has.'**
  String get audio_languages_help;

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

  /// No description provided for @subtitle_delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get subtitle_delay;

  /// No description provided for @subtitle_timing.
  ///
  /// In en, this message translates to:
  /// **'Subtitle timing'**
  String get subtitle_timing;

  /// No description provided for @timing.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get timing;

  /// No description provided for @audio_delay.
  ///
  /// In en, this message translates to:
  /// **'Audio delay'**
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

  /// No description provided for @calendar_info.
  ///
  /// In en, this message translates to:
  /// **'Dates come from the source, Bangumi or AniList. Where they give none, the date is a guess from earlier releases.'**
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

  /// No description provided for @watch_order_incomplete.
  ///
  /// In en, this message translates to:
  /// **'Some titles may be missing'**
  String get watch_order_incomplete;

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
  /// **'Remove local folder and archive entries from the library'**
  String get clear_local_library_desc;

  /// No description provided for @clear_local_library_msg.
  ///
  /// In en, this message translates to:
  /// **'This removes local folder and archive entries from your library. Folder titles keep their reading progress and are not added back by the next scan. Imported titles are removed along with the app\'s copies of their files; files in your folders stay.'**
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
  /// **'Cloudflare check. Add a bypass URL in Settings > Sources.'**
  String get cloudflare_add_bypass_url;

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

  /// No description provided for @video_ended_early.
  ///
  /// In en, this message translates to:
  /// **'The video ended early'**
  String get video_ended_early;

  /// No description provided for @show_controls.
  ///
  /// In en, this message translates to:
  /// **'Show controls'**
  String get show_controls;

  /// No description provided for @hide_controls.
  ///
  /// In en, this message translates to:
  /// **'Hide controls'**
  String get hide_controls;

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
  /// **'Going to the home screen keeps the video playing in a small window'**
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
  /// **'Start each episode at the volume the last one ended with'**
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
  /// **'Authenticate to unlock Tabiyomi'**
  String get auth_unlock_msg;

  /// No description provided for @app_locked.
  ///
  /// In en, this message translates to:
  /// **'Tabiyomi is locked'**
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

  /// No description provided for @reader_locked_hint.
  ///
  /// In en, this message translates to:
  /// **'Screen locked. Touch and hold, then tap the padlock to unlock.'**
  String get reader_locked_hint;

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
  /// **'Hide the app from the app switcher.'**
  String get secure_screen_subtitle;

  /// No description provided for @secure_screen_subtitle_android.
  ///
  /// In en, this message translates to:
  /// **'Hide the app from the app switcher, screenshots and screen recordings.'**
  String get secure_screen_subtitle_android;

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
  /// **'Updating the library'**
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

  /// No description provided for @background_casting.
  ///
  /// In en, this message translates to:
  /// **'Casting to a TV'**
  String get background_casting;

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
  /// **'Notifications say what the app is doing without naming titles or chapters'**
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
  /// **'Average per title'**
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

  /// No description provided for @minutes_seconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String minutes_seconds(int minutes, int seconds);

  /// No description provided for @read_percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage read'**
  String get read_percentage;

  /// No description provided for @watched_percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage watched'**
  String get watched_percentage;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get entries;

  /// No description provided for @android_proxy_server_mihon.
  ///
  /// In en, this message translates to:
  /// **'Android Proxy Server (Mihon)'**
  String get android_proxy_server_mihon;

  /// No description provided for @android_proxy_server_mihon_description.
  ///
  /// In en, this message translates to:
  /// **'Download and configure the proxy server required to use Mihon extensions'**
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

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @webview.
  ///
  /// In en, this message translates to:
  /// **'Web view'**
  String get webview;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @sort_and_display.
  ///
  /// In en, this message translates to:
  /// **'Sort and display'**
  String get sort_and_display;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @go_to_number.
  ///
  /// In en, this message translates to:
  /// **'Go to {number}'**
  String go_to_number(String number);

  /// No description provided for @go_to_chapter.
  ///
  /// In en, this message translates to:
  /// **'Go to chapter'**
  String get go_to_chapter;

  /// No description provided for @go_to_episode.
  ///
  /// In en, this message translates to:
  /// **'Go to episode'**
  String get go_to_episode;

  /// No description provided for @number_word.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get number_word;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @not_installed.
  ///
  /// In en, this message translates to:
  /// **'not installed'**
  String get not_installed;

  /// No description provided for @read_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get read_more;

  /// No description provided for @read_less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get read_less;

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

  /// No description provided for @book_gloss_download.
  ///
  /// In en, this message translates to:
  /// **'Download the dictionary for word meanings ({size})'**
  String book_gloss_download(String size);

  /// No description provided for @story_so_far.
  ///
  /// In en, this message translates to:
  /// **'The story so far'**
  String get story_so_far;

  /// No description provided for @bar_story.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get bar_story;

  /// No description provided for @story_who.
  ///
  /// In en, this message translates to:
  /// **'Who is this?'**
  String get story_who;

  /// No description provided for @story_up_to_chapter.
  ///
  /// In en, this message translates to:
  /// **'Up to chapter {chapter}'**
  String story_up_to_chapter(String chapter);

  /// No description provided for @story_first_seen.
  ///
  /// In en, this message translates to:
  /// **'first seen in chapter {chapter}'**
  String story_first_seen(String chapter);

  /// No description provided for @story_up_to_page.
  ///
  /// In en, this message translates to:
  /// **'Up to this page'**
  String get story_up_to_page;

  /// No description provided for @story_last_read.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Last read 1 week ago} other{Last read {weeks} weeks ago}}'**
  String story_last_read(int weeks);

  /// No description provided for @story_all_places.
  ///
  /// In en, this message translates to:
  /// **'All places'**
  String get story_all_places;

  /// No description provided for @story_ask_more.
  ///
  /// In en, this message translates to:
  /// **'Ask more'**
  String get story_ask_more;

  /// No description provided for @story_longer.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get story_longer;

  /// No description provided for @story_nothing.
  ///
  /// In en, this message translates to:
  /// **'There is no text to go by up to this page'**
  String get story_nothing;

  /// No description provided for @story_sent.
  ///
  /// In en, this message translates to:
  /// **'{service} receives parts of the book up to this page, its title and author, and your questions.'**
  String story_sent(String service);

  /// No description provided for @story_sent_free.
  ///
  /// In en, this message translates to:
  /// **'Google may use what free keys send to improve its products.'**
  String get story_sent_free;

  /// No description provided for @tts_dialogue_voice.
  ///
  /// In en, this message translates to:
  /// **'Voice for dialogue'**
  String get tts_dialogue_voice;

  /// No description provided for @tts_dialogue_voice_info.
  ///
  /// In en, this message translates to:
  /// **'A different voice for text in quotation marks'**
  String get tts_dialogue_voice_info;

  /// No description provided for @tts_dialogue_voice_off.
  ///
  /// In en, this message translates to:
  /// **'One voice reads everything'**
  String get tts_dialogue_voice_off;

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

  /// No description provided for @azure_fail_key.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech refused the key. Check the key and the region.'**
  String get azure_fail_key;

  /// No description provided for @azure_fail_refused.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech refused the request: the key, the region or the month\'s free characters.'**
  String get azure_fail_refused;

  /// No description provided for @azure_fail_limit.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech quota or rate limit reached.'**
  String get azure_fail_limit;

  /// No description provided for @azure_fail_voice.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech did not accept the request; check that the voice exists in this region.'**
  String get azure_fail_voice;

  /// No description provided for @azure_fail_timeout.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech timed out.'**
  String get azure_fail_timeout;

  /// No description provided for @azure_fail_network.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Azure Speech. Check the connection and the region.'**
  String get azure_fail_network;

  /// No description provided for @azure_fail_other.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech failed: {reason}'**
  String azure_fail_other(String reason);

  /// No description provided for @azure_fail_list.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech sent an unreadable list.'**
  String get azure_fail_list;

  /// No description provided for @azure_fail_no_audio.
  ///
  /// In en, this message translates to:
  /// **'Azure Speech sent no audio.'**
  String get azure_fail_no_audio;

  /// No description provided for @azure_fail_key_removed.
  ///
  /// In en, this message translates to:
  /// **'The Azure Speech key was removed.'**
  String get azure_fail_key_removed;

  /// No description provided for @tts_fail_refused.
  ///
  /// In en, this message translates to:
  /// **'The system did not take the text.'**
  String get tts_fail_refused;

  /// No description provided for @tts_fail_no_voice.
  ///
  /// In en, this message translates to:
  /// **'No voice is installed on this device.'**
  String get tts_fail_no_voice;

  /// No description provided for @tts_fail_keep_audio.
  ///
  /// In en, this message translates to:
  /// **'Could not keep the audio: {reason}'**
  String tts_fail_keep_audio(String reason);

  /// No description provided for @tts_fail_read_audio.
  ///
  /// In en, this message translates to:
  /// **'The audio could not be read.'**
  String get tts_fail_read_audio;

  /// No description provided for @tts_fail_play_audio.
  ///
  /// In en, this message translates to:
  /// **'Could not play the audio: {reason}'**
  String tts_fail_play_audio(String reason);

  /// No description provided for @no_images_in_folder.
  ///
  /// In en, this message translates to:
  /// **'No images found in folder: {path}'**
  String no_images_in_folder(String path);

  /// No description provided for @no_images_in_archive.
  ///
  /// In en, this message translates to:
  /// **'No images found in archive: {path}'**
  String no_images_in_archive(String path);

  /// No description provided for @book_not_a_book.
  ///
  /// In en, this message translates to:
  /// **'Not a book file'**
  String get book_not_a_book;

  /// No description provided for @book_no_package.
  ///
  /// In en, this message translates to:
  /// **'No package document'**
  String get book_no_package;

  /// No description provided for @book_part_unreadable.
  ///
  /// In en, this message translates to:
  /// **'Unreadable {part}'**
  String book_part_unreadable(String part);

  /// No description provided for @image_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'Image not loaded: {name}'**
  String image_not_loaded(String name);

  /// No description provided for @webtoon_disable_zoom_out.
  ///
  /// In en, this message translates to:
  /// **'No zooming out in long strips'**
  String get webtoon_disable_zoom_out;

  /// No description provided for @webtoon_double_tap_zoom_enabled.
  ///
  /// In en, this message translates to:
  /// **'Webtoon double tap zoom'**
  String get webtoon_double_tap_zoom_enabled;

  /// No description provided for @navigate_to_pan.
  ///
  /// In en, this message translates to:
  /// **'Pan zoomed pages before turning'**
  String get navigate_to_pan;

  /// No description provided for @navigate_to_pan_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A page turn first moves across the zoomed page'**
  String get navigate_to_pan_subtitle;

  /// No description provided for @split_wide_pages.
  ///
  /// In en, this message translates to:
  /// **'Split wide pages'**
  String get split_wide_pages;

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

  /// No description provided for @show_navigation_overlay_on_start.
  ///
  /// In en, this message translates to:
  /// **'Show navigation overlay on startup'**
  String get show_navigation_overlay_on_start;

  /// No description provided for @reader_hide_threshold.
  ///
  /// In en, this message translates to:
  /// **'Scrolling that hides the controls'**
  String get reader_hide_threshold;

  /// No description provided for @reader_hide_threshold_highest.
  ///
  /// In en, this message translates to:
  /// **'Shortest (5 px)'**
  String get reader_hide_threshold_highest;

  /// No description provided for @reader_hide_threshold_high.
  ///
  /// In en, this message translates to:
  /// **'Short (13 px)'**
  String get reader_hide_threshold_high;

  /// No description provided for @reader_hide_threshold_low.
  ///
  /// In en, this message translates to:
  /// **'Long (31 px)'**
  String get reader_hide_threshold_low;

  /// No description provided for @reader_hide_threshold_lowest.
  ///
  /// In en, this message translates to:
  /// **'Longest (47 px)'**
  String get reader_hide_threshold_lowest;

  /// No description provided for @error_no_pages_available.
  ///
  /// In en, this message translates to:
  /// **'Error: no pages available'**
  String get error_no_pages_available;

  /// No description provided for @app_ui_scale.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get app_ui_scale;

  /// No description provided for @app_ui_scale_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Makes text, buttons and icons larger or smaller'**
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

  /// No description provided for @failed_offline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get failed_offline;

  /// No description provided for @failed_offline_advice.
  ///
  /// In en, this message translates to:
  /// **'This loads as soon as you\'re connected again.'**
  String get failed_offline_advice;

  /// No description provided for @failed_not_answering.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t answering'**
  String failed_not_answering(String name);

  /// No description provided for @failed_not_answering_advice.
  ///
  /// In en, this message translates to:
  /// **'It may be down for a moment. Nothing is wrong on this device.'**
  String get failed_not_answering_advice;

  /// No description provided for @startup_failed.
  ///
  /// In en, this message translates to:
  /// **'Tabiyomi couldn\'t start'**
  String get startup_failed;

  /// Header of the collapsed group in global search holding every source that failed or found nothing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source with no results} other{{count} sources with no results}}'**
  String sources_with_no_results(int count);

  /// No description provided for @sources_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source didn\'t load} other{{count} sources didn\'t load}}'**
  String sources_not_loaded(int count);

  /// No description provided for @sources_answered.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} answered'**
  String sources_answered(int done, int total);

  /// No description provided for @no_titles_match.
  ///
  /// In en, this message translates to:
  /// **'No titles match'**
  String get no_titles_match;

  /// No description provided for @search_by_hand.
  ///
  /// In en, this message translates to:
  /// **'Search by hand'**
  String get search_by_hand;

  /// No description provided for @change_try_another_name.
  ///
  /// In en, this message translates to:
  /// **'Try another name'**
  String get change_try_another_name;

  /// No description provided for @change_other_titles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source found other titles} other{{count} sources found other titles}}'**
  String change_other_titles(int count);

  /// No description provided for @change_searching.
  ///
  /// In en, this message translates to:
  /// **'{name} and {count} more still searching'**
  String change_searching(String name, int count);

  /// No description provided for @change_searching_one.
  ///
  /// In en, this message translates to:
  /// **'{name} still searching'**
  String change_searching_one(String name);

  /// No description provided for @change_newest.
  ///
  /// In en, this message translates to:
  /// **'newest {date}'**
  String change_newest(String date);

  /// No description provided for @change_and.
  ///
  /// In en, this message translates to:
  /// **'{list} and {last}'**
  String change_and(String list, String last);

  /// No description provided for @change_only.
  ///
  /// In en, this message translates to:
  /// **'Only {ranges}'**
  String change_only(String ranges);

  /// No description provided for @change_lacks_episode.
  ///
  /// In en, this message translates to:
  /// **'No episode {number}'**
  String change_lacks_episode(String number);

  /// No description provided for @change_lacks_chapter.
  ///
  /// In en, this message translates to:
  /// **'No chapter {number}'**
  String change_lacks_chapter(String number);

  /// No description provided for @change_has_episode.
  ///
  /// In en, this message translates to:
  /// **'Has your episode {number}'**
  String change_has_episode(String number);

  /// No description provided for @change_has_chapter.
  ///
  /// In en, this message translates to:
  /// **'Has your chapter {number}'**
  String change_has_chapter(String number);

  /// No description provided for @change_at_episode.
  ///
  /// In en, this message translates to:
  /// **'You are at episode {number}'**
  String change_at_episode(String number);

  /// No description provided for @change_at_chapter.
  ///
  /// In en, this message translates to:
  /// **'You are at chapter {number}'**
  String change_at_chapter(String number);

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
  /// **'Adds new titles and updates matching ones. Nothing in your current library is removed, and your settings and extensions stay as they are.'**
  String get import_mode_keep_existing_subtitle;

  /// No description provided for @import_mode_replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get import_mode_replace;

  /// No description provided for @import_mode_replace_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes your entire current library and replaces it with this backup'**
  String get import_mode_replace_subtitle;

  /// No description provided for @replace_summary_title.
  ///
  /// In en, this message translates to:
  /// **'Ready to replace your library'**
  String get replace_summary_title;

  /// No description provided for @replace_summary_message.
  ///
  /// In en, this message translates to:
  /// **'This deletes your entire current library ({currentCount} titles) and replaces it with {backupCount} titles from this backup. This can only be undone by rolling back.'**
  String replace_summary_message(Object currentCount, Object backupCount);

  /// No description provided for @replace_summary_confirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace_summary_confirm;

  /// No description provided for @replace_result_message.
  ///
  /// In en, this message translates to:
  /// **'Replaced your library with {count} titles from this backup.'**
  String replace_result_message(Object count);

  /// No description provided for @category_conflict_title.
  ///
  /// In en, this message translates to:
  /// **'Existing categories found'**
  String get category_conflict_title;

  /// No description provided for @category_conflict_message.
  ///
  /// In en, this message translates to:
  /// **'The backup has categories you already have. Ticked ones take in its titles; titles of the others come in without a category.'**
  String get category_conflict_message;

  /// No description provided for @source_conflict_title.
  ///
  /// In en, this message translates to:
  /// **'Sources not found'**
  String get source_conflict_title;

  /// No description provided for @source_conflict_message.
  ///
  /// In en, this message translates to:
  /// **'These backup sources don\'t match an installed extension. Keep the original name (imported without a working source), or migrate to an installed extension so these titles can be updated.'**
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
  /// **'{newSeries} new titles, {updatedSeries} existing titles will be updated, and {newChapters, plural, =1{1 new chapter} other{{newChapters} new chapters}} will be added. Nothing already in your library will be removed.'**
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
  /// **'Imported {newSeries} new titles, updated {updatedSeries} existing, added {newChapters, plural, =1{1 new chapter} other{{newChapters} new chapters}}.'**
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
  /// **'Snapshot: {date} — {description}'**
  String roll_back_last_change_subtitle(Object date, Object description);

  /// No description provided for @roll_back_available_count.
  ///
  /// In en, this message translates to:
  /// **'Recent changes to roll back to: {count}'**
  String roll_back_available_count(Object count);

  /// No description provided for @delete_source_title.
  ///
  /// In en, this message translates to:
  /// **'Delete a source and its titles'**
  String get delete_source_title;

  /// No description provided for @delete_source_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a source and remove every title it has in your library, along with their chapters, downloads, history and tracking'**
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
  /// **'This permanently deletes {mangaCount} titles, {chapterCount, plural, =1{1 chapter} other{{chapterCount} chapters}}, {historyCount, plural, =1{1 history entry} other{{historyCount} history entries}} and {updateCount, plural, =1{1 update entry} other{{updateCount} update entries}}. Tracking links are kept. This cannot be undone except by rolling back.'**
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  );

  /// No description provided for @delete_source_confirm_message_episodes.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes {mangaCount} titles, {chapterCount, plural, =1{1 episode} other{{chapterCount} episodes}}, {historyCount, plural, =1{1 history entry} other{{historyCount} history entries}} and {updateCount, plural, =1{1 update entry} other{{updateCount} update entries}}. Tracking links are kept. This cannot be undone except by rolling back.'**
  String delete_source_confirm_message_episodes(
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
  /// **'Deleted {mangaCount} titles from {sourceName}.'**
  String delete_source_result_message(Object mangaCount, Object sourceName);

  /// No description provided for @delete_source_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the source: {reason}'**
  String delete_source_failed(String reason);

  /// No description provided for @merge_manga_title.
  ///
  /// In en, this message translates to:
  /// **'Merge duplicate titles'**
  String get merge_manga_title;

  /// No description provided for @merge_manga_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Finds titles with the same name under one source, as after merging two sources, and folds them into one'**
  String get merge_manga_subtitle;

  /// No description provided for @merge_manga_none_found.
  ///
  /// In en, this message translates to:
  /// **'No likely duplicate titles found.'**
  String get merge_manga_none_found;

  /// No description provided for @merge_manga_pick_title.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate titles'**
  String get merge_manga_pick_title;

  /// No description provided for @merge_manga_choose_primary_title.
  ///
  /// In en, this message translates to:
  /// **'Which one should the others merge into?'**
  String get merge_manga_choose_primary_title;

  /// No description provided for @merge_manga_choose_primary_message.
  ///
  /// In en, this message translates to:
  /// **'The others are folded into the one you pick.'**
  String get merge_manga_choose_primary_message;

  /// No description provided for @merge_manga_button.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge_manga_button;

  /// No description provided for @merge_manga_result_message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Merged {count} duplicate title into {mangaName}.} other{Merged {count} duplicate titles into {mangaName}.}}'**
  String merge_manga_result_message(num count, Object mangaName);

  /// No description provided for @merge_manga_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t merge the titles: {reason}'**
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

  /// No description provided for @merge_manga_preview_message_episodes.
  ///
  /// In en, this message translates to:
  /// **'{totalChapters} episodes found across the other entries. {duplicateChapters} are duplicates and will be dropped (keeping whichever copy has watch progress); {keptChapters} will be added. {duplicateTracks} duplicate tracking link(s) will also be dropped.'**
  String merge_manga_preview_message_episodes(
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
  /// **'Nothing has gone wrong'**
  String get error_reports_empty;

  /// No description provided for @error_reports_empty_hint.
  ///
  /// In en, this message translates to:
  /// **'Errors the app catches are kept here so you can report them.'**
  String get error_reports_empty_hint;

  /// No description provided for @error_reports_likely_cause.
  ///
  /// In en, this message translates to:
  /// **'Likely cause'**
  String get error_reports_likely_cause;

  /// No description provided for @error_cause_browser_check.
  ///
  /// In en, this message translates to:
  /// **'The source is behind Cloudflare and the check did not pass. Opening the source in the built-in browser once usually clears it.'**
  String get error_cause_browser_check;

  /// No description provided for @error_cause_network.
  ///
  /// In en, this message translates to:
  /// **'The app could not reach the network or the source was unreachable.'**
  String get error_cause_network;

  /// No description provided for @error_cause_timeout.
  ///
  /// In en, this message translates to:
  /// **'A request took too long to answer.'**
  String get error_cause_timeout;

  /// No description provided for @error_cause_certificate.
  ///
  /// In en, this message translates to:
  /// **'The secure connection to the source could not be established.'**
  String get error_cause_certificate;

  /// No description provided for @error_cause_nested_write.
  ///
  /// In en, this message translates to:
  /// **'A database write ran inside another one. This is an app bug, not something you did.'**
  String get error_cause_nested_write;

  /// No description provided for @error_cause_database.
  ///
  /// In en, this message translates to:
  /// **'The database rejected an operation.'**
  String get error_cause_database;

  /// No description provided for @error_cause_file.
  ///
  /// In en, this message translates to:
  /// **'A file could not be read or written, often a storage permission.'**
  String get error_cause_file;

  /// No description provided for @error_cause_image.
  ///
  /// In en, this message translates to:
  /// **'An image could not be loaded. The source may need headers the extension is not sending, or the link may have expired.'**
  String get error_cause_image;

  /// No description provided for @error_cause_unsupported.
  ///
  /// In en, this message translates to:
  /// **'Something the app asked for is not implemented on this platform.'**
  String get error_cause_unsupported;

  /// No description provided for @error_cause_assumption.
  ///
  /// In en, this message translates to:
  /// **'The app assumed something was there and it was not. This is an app bug.'**
  String get error_cause_assumption;

  /// No description provided for @error_reports_report.
  ///
  /// In en, this message translates to:
  /// **'Report on GitHub'**
  String get error_reports_report;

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

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @error_reports_extension_failure.
  ///
  /// In en, this message translates to:
  /// **'This came from an extension, not from Tabiyomi. Extensions are written and maintained by whoever runs the repository you installed this source from, so a fix has to go there. The source name and what you were opening are the useful details to give them.'**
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
  /// **'Welcome to Tabiyomi'**
  String get onboarding_title;

  /// No description provided for @onboarding_language_title.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboarding_language_title;

  /// No description provided for @onboarding_language_body.
  ///
  /// In en, this message translates to:
  /// **'Tabiyomi is shown in this language. You can change it later under Appearance.'**
  String get onboarding_language_body;

  /// No description provided for @onboarding_libraries_body.
  ///
  /// In en, this message translates to:
  /// **'Pick what you read and watch. The rest stays hidden, and you can change this later under Appearance.'**
  String get onboarding_libraries_body;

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

  /// No description provided for @onboarding_pair.
  ///
  /// In en, this message translates to:
  /// **'Pair with another device'**
  String get onboarding_pair;

  /// No description provided for @onboarding_coming_from.
  ///
  /// In en, this message translates to:
  /// **'Already using Tabiyomi, Mangayomi or Mihon?'**
  String get onboarding_coming_from;

  /// No description provided for @onboarding_open_files.
  ///
  /// In en, this message translates to:
  /// **'Open files'**
  String get onboarding_open_files;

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
  /// **'Tabiyomi has no sources of its own. Add a repository by its address, or open files you have.'**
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
  /// **'You can add one later in Settings, under Sources.'**
  String get onboarding_later;

  /// No description provided for @onboarding_replay.
  ///
  /// In en, this message translates to:
  /// **'Show the welcome screen'**
  String get onboarding_replay;

  /// No description provided for @onboarding_replay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens the first-run screen again, the one a new install starts on'**
  String get onboarding_replay_subtitle;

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
  /// **'Pin one, or turn off \"Only include pinned sources\" in Settings > Sources.'**
  String get global_search_only_pinned_hint;

  /// No description provided for @global_search_all_nsfw.
  ///
  /// In en, this message translates to:
  /// **'Every source you have for this is marked NSFW, and those are hidden.'**
  String get global_search_all_nsfw;

  /// No description provided for @global_search_all_nsfw_hint.
  ///
  /// In en, this message translates to:
  /// **'Turn on NSFW sources in Settings > Sources to search them.'**
  String get global_search_all_nsfw_hint;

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

  /// No description provided for @related_in_order.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get related_in_order;

  /// No description provided for @related_same_story.
  ///
  /// In en, this message translates to:
  /// **'The same story'**
  String get related_same_story;

  /// No description provided for @related_if_you_like.
  ///
  /// In en, this message translates to:
  /// **'If you like this'**
  String get related_if_you_like;

  /// No description provided for @related_you_are_here.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get related_you_are_here;

  /// No description provided for @related_in_your_library.
  ///
  /// In en, this message translates to:
  /// **'in your library'**
  String get related_in_your_library;

  /// No description provided for @related_seen.
  ///
  /// In en, this message translates to:
  /// **'seen'**
  String get related_seen;

  /// No description provided for @related_read.
  ///
  /// In en, this message translates to:
  /// **'read'**
  String get related_read;

  /// No description provided for @related_n_seen.
  ///
  /// In en, this message translates to:
  /// **'{count} seen'**
  String related_n_seen(int count);

  /// No description provided for @related_n_read.
  ///
  /// In en, this message translates to:
  /// **'{count} read'**
  String related_n_read(int count);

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
  /// **'Automatic updates and background checks wait for Wi-Fi'**
  String get auto_library_update_wifi_only_subtitle;

  /// No description provided for @library_update_restrictions.
  ///
  /// In en, this message translates to:
  /// **'Skip when updating'**
  String get library_update_restrictions;

  /// No description provided for @library_update_skip_ended.
  ///
  /// In en, this message translates to:
  /// **'Titles that have ended and are complete here'**
  String get library_update_skip_ended;

  /// No description provided for @library_update_skip_unread.
  ///
  /// In en, this message translates to:
  /// **'Titles with unread chapters'**
  String get library_update_skip_unread;

  /// No description provided for @library_update_skip_not_started.
  ///
  /// In en, this message translates to:
  /// **'Titles not started'**
  String get library_update_skip_not_started;

  /// No description provided for @library_update_restrictions_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies to every library update. Categories set to skip updates are also left out when the whole library is updated. A title that has ended is still looked at once a month.'**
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

  /// No description provided for @speed_slider.
  ///
  /// In en, this message translates to:
  /// **'Speed slider'**
  String get speed_slider;

  /// No description provided for @speed_step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get speed_step;

  /// No description provided for @speed_slowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get speed_slowest;

  /// No description provided for @speed_fastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get speed_fastest;

  /// No description provided for @player_sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get player_sleep;

  /// No description provided for @sound_chapter_of.
  ///
  /// In en, this message translates to:
  /// **'chapter {current} of {total}'**
  String sound_chapter_of(int current, int total);

  /// No description provided for @audio_left_of_total.
  ///
  /// In en, this message translates to:
  /// **'{left} left of {total}'**
  String audio_left_of_total(String left, String total);

  /// No description provided for @sound_text_add.
  ///
  /// In en, this message translates to:
  /// **'Add its text'**
  String get sound_text_add;

  /// No description provided for @sound_text_none.
  ///
  /// In en, this message translates to:
  /// **'No text yet'**
  String get sound_text_none;

  /// No description provided for @sound_text_none_hint.
  ///
  /// In en, this message translates to:
  /// **'A subtitle file beside the sound, with the same name, is picked up automatically.'**
  String get sound_text_none_hint;

  /// No description provided for @sound_text_back.
  ///
  /// In en, this message translates to:
  /// **'Back to the voice'**
  String get sound_text_back;

  /// No description provided for @sound_text_bad.
  ///
  /// In en, this message translates to:
  /// **'No text found in that file'**
  String get sound_text_bad;

  /// No description provided for @sound_text_show.
  ///
  /// In en, this message translates to:
  /// **'Show the text'**
  String get sound_text_show;

  /// No description provided for @sound_text_cover.
  ///
  /// In en, this message translates to:
  /// **'Show the cover'**
  String get sound_text_cover;

  /// No description provided for @sound_text_replace.
  ///
  /// In en, this message translates to:
  /// **'Replace its text'**
  String get sound_text_replace;

  /// No description provided for @sound_text_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove its text'**
  String get sound_text_remove;

  /// No description provided for @sound_from_files.
  ///
  /// In en, this message translates to:
  /// **'From Files'**
  String get sound_from_files;

  /// No description provided for @sound_listen_elsewhere.
  ///
  /// In en, this message translates to:
  /// **'An iPhone or a Mac with version 26 or later can listen to an EPUB or TXT of the book.'**
  String get sound_listen_elsewhere;

  /// No description provided for @sound_listen_download.
  ///
  /// In en, this message translates to:
  /// **'Download the audio first to listen to it'**
  String get sound_listen_download;

  /// No description provided for @sound_listening_this.
  ///
  /// In en, this message translates to:
  /// **'Listening to this chapter'**
  String get sound_listening_this;

  /// No description provided for @sound_listening.
  ///
  /// In en, this message translates to:
  /// **'Listening · {percent}%'**
  String sound_listening(int percent);

  /// No description provided for @sound_listen_model.
  ///
  /// In en, this message translates to:
  /// **'Getting the language ready · {percent}%'**
  String sound_listen_model(int percent);

  /// No description provided for @sound_listened.
  ///
  /// In en, this message translates to:
  /// **'{percent}% listened'**
  String sound_listened(int percent);

  /// No description provided for @sound_listen_go_on.
  ///
  /// In en, this message translates to:
  /// **'Go on listening'**
  String get sound_listen_go_on;

  /// No description provided for @sound_listen_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get sound_listen_stop;

  /// No description provided for @sound_listen_no_match.
  ///
  /// In en, this message translates to:
  /// **'The book\'s words weren\'t found in this sound'**
  String get sound_listen_no_match;

  /// No description provided for @sound_listen_system.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t listen'**
  String get sound_listen_system;

  /// No description provided for @sound_listen_language.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t listen in the book\'s language'**
  String get sound_listen_language;

  /// No description provided for @sound_listen_model_failed.
  ///
  /// In en, this message translates to:
  /// **'The language couldn\'t be fetched'**
  String get sound_listen_model_failed;

  /// No description provided for @sound_listen_sound.
  ///
  /// In en, this message translates to:
  /// **'This file\'s sound couldn\'t be read'**
  String get sound_listen_sound;

  /// No description provided for @sound_listen_book_bad.
  ///
  /// In en, this message translates to:
  /// **'That book couldn\'t be read'**
  String get sound_listen_book_bad;

  /// No description provided for @sound_listen_no_books.
  ///
  /// In en, this message translates to:
  /// **'No EPUB or TXT book in the library or the local folder'**
  String get sound_listen_no_books;

  /// No description provided for @background_listening.
  ///
  /// In en, this message translates to:
  /// **'Listening to a book'**
  String get background_listening;

  /// No description provided for @sound_position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get sound_position;

  /// No description provided for @sound_left_in_book.
  ///
  /// In en, this message translates to:
  /// **'{time} left in the book'**
  String sound_left_in_book(String time);

  /// No description provided for @sound_left_in_file.
  ///
  /// In en, this message translates to:
  /// **'{time} left in this file'**
  String sound_left_in_file(String time);

  /// No description provided for @more_settings.
  ///
  /// In en, this message translates to:
  /// **'More settings'**
  String get more_settings;

  /// No description provided for @player_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get player_skip;

  /// No description provided for @player_full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get player_full;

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
  /// **'Share Tabiyomi backup file'**
  String get share_backup_file;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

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
  /// **'An https address of a DNS-over-HTTPS server, such as https://example.com/dns-query'**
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

  /// No description provided for @repository_not_answering.
  ///
  /// In en, this message translates to:
  /// **'not answering'**
  String get repository_not_answering;

  /// No description provided for @repositories_note.
  ///
  /// In en, this message translates to:
  /// **'One address is enough: whatever it has for manga, anime and novels appears in Browse'**
  String get repositories_note;

  /// No description provided for @n_updates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 update} other{{count} updates}}'**
  String n_updates(int count);

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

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

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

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

  /// No description provided for @settings_changed_lately.
  ///
  /// In en, this message translates to:
  /// **'Changed lately'**
  String get settings_changed_lately;

  /// No description provided for @reading_mode_for.
  ///
  /// In en, this message translates to:
  /// **'Reading mode for {name}'**
  String reading_mode_for(String name);

  /// No description provided for @use_default.
  ///
  /// In en, this message translates to:
  /// **'Use the default'**
  String get use_default;

  /// No description provided for @default_manga_is.
  ///
  /// In en, this message translates to:
  /// **'Default for manga: {name}'**
  String default_manga_is(String name);

  /// No description provided for @default_strip_is.
  ///
  /// In en, this message translates to:
  /// **'Default for long strips: {name}'**
  String default_strip_is(String name);

  /// No description provided for @set_default_manga.
  ///
  /// In en, this message translates to:
  /// **'Set as default for manga'**
  String get set_default_manga;

  /// No description provided for @set_default_strip.
  ///
  /// In en, this message translates to:
  /// **'Set as default for long strips'**
  String get set_default_strip;

  /// No description provided for @is_default_manga.
  ///
  /// In en, this message translates to:
  /// **'This is the default for manga'**
  String get is_default_manga;

  /// No description provided for @is_default_strip.
  ///
  /// In en, this message translates to:
  /// **'This is the default for long strips'**
  String get is_default_strip;

  /// No description provided for @reading_mode_manga.
  ///
  /// In en, this message translates to:
  /// **'Reading mode for manga'**
  String get reading_mode_manga;

  /// No description provided for @reading_mode_strips.
  ///
  /// In en, this message translates to:
  /// **'Reading mode for long strips'**
  String get reading_mode_strips;

  /// No description provided for @reading_mode_strips_info.
  ///
  /// In en, this message translates to:
  /// **'For webtoons, manhwa and others with very tall pages'**
  String get reading_mode_strips_info;

  /// No description provided for @page_options.
  ///
  /// In en, this message translates to:
  /// **'Page options'**
  String get page_options;

  /// No description provided for @page_layout.
  ///
  /// In en, this message translates to:
  /// **'Page layout and zoom'**
  String get page_layout;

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

  /// No description provided for @history_lines_removed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed from history} other{{count} removed from history}}'**
  String history_lines_removed(int count);

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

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
  /// **'Find a title in Browse and add it to your library.'**
  String get empty_library_hint;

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

  /// No description provided for @download_subtitles_missing.
  ///
  /// In en, this message translates to:
  /// **'Subtitles not fetched'**
  String get download_subtitles_missing;

  /// No description provided for @download_danmaku_missing.
  ///
  /// In en, this message translates to:
  /// **'Danmaku not fetched'**
  String get download_danmaku_missing;

  /// No description provided for @download_extras_missing.
  ///
  /// In en, this message translates to:
  /// **'Subtitles and danmaku not fetched'**
  String get download_extras_missing;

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

  /// No description provided for @n_episodes_queued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode queued} other{{count} episodes queued}}'**
  String n_episodes_queued(int count);

  /// No description provided for @queued_of_titles.
  ///
  /// In en, this message translates to:
  /// **'{chapters} of {titles, plural, =1{1 title} other{{titles} titles}} queued'**
  String queued_of_titles(String chapters, int titles);

  /// No description provided for @n_selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String n_selected(int count);

  /// No description provided for @settings_appearance_summary.
  ///
  /// In en, this message translates to:
  /// **'Theme, palette, navigation, type'**
  String get settings_appearance_summary;

  /// No description provided for @settings_novel_reader_summary.
  ///
  /// In en, this message translates to:
  /// **'Font, controls, read aloud, look up'**
  String get settings_novel_reader_summary;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @settings_learning_summary.
  ///
  /// In en, this message translates to:
  /// **'Words in videos, manga and books'**
  String get settings_learning_summary;

  /// No description provided for @learning_videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get learning_videos;

  /// No description provided for @learning_tap_word.
  ///
  /// In en, this message translates to:
  /// **'Tap a word'**
  String get learning_tap_word;

  /// No description provided for @learning_tap_word_info.
  ///
  /// In en, this message translates to:
  /// **'In subtitles; the video pauses meanwhile'**
  String get learning_tap_word_info;

  /// No description provided for @learning_line_buttons.
  ///
  /// In en, this message translates to:
  /// **'Line buttons'**
  String get learning_line_buttons;

  /// No description provided for @learning_line_buttons_info.
  ///
  /// In en, this message translates to:
  /// **'Line back, again and next line, in the bar'**
  String get learning_line_buttons_info;

  /// No description provided for @learning_hidden_line.
  ///
  /// In en, this message translates to:
  /// **'Hidden line'**
  String get learning_hidden_line;

  /// No description provided for @learning_hidden_line_info.
  ///
  /// In en, this message translates to:
  /// **'Covered until you hold it'**
  String get learning_hidden_line_info;

  /// No description provided for @learning_second_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Second subtitle'**
  String get learning_second_subtitle;

  /// No description provided for @learning_plain_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Leave out names and [sounds]'**
  String get learning_plain_subtitles;

  /// No description provided for @learning_hold_bubble.
  ///
  /// In en, this message translates to:
  /// **'Hold a bubble'**
  String get learning_hold_bubble;

  /// No description provided for @learning_hold_bubble_info.
  ///
  /// In en, this message translates to:
  /// **'Reads its words and opens the card'**
  String get learning_hold_bubble_info;

  /// No description provided for @learning_hold_bubble_google.
  ///
  /// In en, this message translates to:
  /// **'Google Lens reads its words, so the page is sent there'**
  String get learning_hold_bubble_google;

  /// No description provided for @learning_picture_reader.
  ///
  /// In en, this message translates to:
  /// **'Words are read by'**
  String get learning_picture_reader;

  /// No description provided for @learning_picture_reader_info.
  ///
  /// In en, this message translates to:
  /// **'With Google Lens, the picture is sent to Google'**
  String get learning_picture_reader_info;

  /// No description provided for @learning_this_device.
  ///
  /// In en, this message translates to:
  /// **'This {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}'**
  String learning_this_device(String device);

  /// No description provided for @learning_books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get learning_books;

  /// No description provided for @learning_hard_words.
  ///
  /// In en, this message translates to:
  /// **'Meaning above hard words'**
  String get learning_hard_words;

  /// No description provided for @learning_hard_words_info.
  ///
  /// In en, this message translates to:
  /// **'For English words rarer than the ones you know'**
  String get learning_hard_words_info;

  /// No description provided for @learning_hard_words_beyond.
  ///
  /// In en, this message translates to:
  /// **'Beyond the {count} most common words'**
  String learning_hard_words_beyond(int count);

  /// No description provided for @learning_story.
  ///
  /// In en, this message translates to:
  /// **'Who is this? and The story so far'**
  String get learning_story;

  /// No description provided for @learning_story_info.
  ///
  /// In en, this message translates to:
  /// **'Asks your AI, only up to your page'**
  String get learning_story_info;

  /// No description provided for @learning_words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get learning_words;

  /// No description provided for @settings_player_summary.
  ///
  /// In en, this message translates to:
  /// **'Playback, subtitles, audio, danmaku'**
  String get settings_player_summary;

  /// No description provided for @settings_downloads_summary.
  ///
  /// In en, this message translates to:
  /// **'Location, local folders, storage'**
  String get settings_downloads_summary;

  /// No description provided for @settings_tracking_summary.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList, AniList, Kitsu and more'**
  String get settings_tracking_summary;

  /// No description provided for @settings_browse_summary.
  ///
  /// In en, this message translates to:
  /// **'Extensions, repositories, network'**
  String get settings_browse_summary;

  /// No description provided for @settings_security_summary.
  ///
  /// In en, this message translates to:
  /// **'App lock, secure screen'**
  String get settings_security_summary;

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

  /// No description provided for @downloads_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'Not loaded yet: {names}. Open a title to load it.'**
  String downloads_not_loaded(String names);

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
  /// **'Times marked by viewers'**
  String get aniskip;

  /// No description provided for @seconds_short.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds_short(num n);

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
  /// **'{n, plural, =1{Remove 1 title and its history? This can\'t be undone.} other{Remove {n} titles and their history? This can\'t be undone.}}'**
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
  /// **'{count, plural, =1{1 title couldn\'t be updated} other{{count} titles couldn\'t be updated}}'**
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
  /// **'{count, plural, =0{Nothing tracked yet} =1{1 title tracked} other{{count} titles tracked}}'**
  String n_tracked(int count);

  /// No description provided for @no_tracker_connected.
  ///
  /// In en, this message translates to:
  /// **'No tracker connected'**
  String get no_tracker_connected;

  /// No description provided for @no_tracker_connected_message.
  ///
  /// In en, this message translates to:
  /// **'See your AniList, MyAnimeList or Kitsu lists here.'**
  String get no_tracker_connected_message;

  /// No description provided for @edit_metadata.
  ///
  /// In en, this message translates to:
  /// **'Edit metadata'**
  String get edit_metadata;

  /// No description provided for @group_app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get group_app;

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

  /// No description provided for @autoplay_next_file.
  ///
  /// In en, this message translates to:
  /// **'Play the next file automatically'**
  String get autoplay_next_file;

  /// No description provided for @autoplay_next_file_info.
  ///
  /// In en, this message translates to:
  /// **'In audiobooks'**
  String get autoplay_next_file_info;

  /// No description provided for @next_file.
  ///
  /// In en, this message translates to:
  /// **'Next file'**
  String get next_file;

  /// No description provided for @previous_file.
  ///
  /// In en, this message translates to:
  /// **'Previous file'**
  String get previous_file;

  /// No description provided for @next_file_in.
  ///
  /// In en, this message translates to:
  /// **'Next file in {seconds} s'**
  String next_file_in(int seconds);

  /// No description provided for @stay_on_this_file.
  ///
  /// In en, this message translates to:
  /// **'Stay on this file'**
  String get stay_on_this_file;

  /// No description provided for @sleep_file_end.
  ///
  /// In en, this message translates to:
  /// **'End of file'**
  String get sleep_file_end;

  /// No description provided for @file_ended_early.
  ///
  /// In en, this message translates to:
  /// **'The file ended early'**
  String get file_ended_early;

  /// No description provided for @audio_track.
  ///
  /// In en, this message translates to:
  /// **'Audio track'**
  String get audio_track;

  /// No description provided for @track_number.
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String track_number(int number);

  /// No description provided for @skip_time.
  ///
  /// In en, this message translates to:
  /// **'Skip {time}'**
  String skip_time(String time);

  /// No description provided for @back_and_forward.
  ///
  /// In en, this message translates to:
  /// **'Back and forward'**
  String get back_and_forward;

  /// No description provided for @cast_unplayable_file.
  ///
  /// In en, this message translates to:
  /// **'{device} couldn\'t play this file'**
  String cast_unplayable_file(String device);

  /// No description provided for @cast_play_on.
  ///
  /// In en, this message translates to:
  /// **'Play on {device}'**
  String cast_play_on(String device);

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

  /// No description provided for @trailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get trailer;

  /// No description provided for @obsolete.
  ///
  /// In en, this message translates to:
  /// **'Obsolete'**
  String get obsolete;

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

  /// No description provided for @heard_count.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get heard_count;

  /// No description provided for @unheard.
  ///
  /// In en, this message translates to:
  /// **'Unheard'**
  String get unheard;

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
  /// **'Keep status, progress, score and dates for each title here, without an account. Nothing is sent anywhere. Turning it off keeps what it holds.'**
  String get local_tracking_desc;

  /// No description provided for @track_add_one.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get track_add_one;

  /// No description provided for @track_change_match.
  ///
  /// In en, this message translates to:
  /// **'Link another entry'**
  String get track_change_match;

  /// No description provided for @track_remove.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking here'**
  String get track_remove;

  /// No description provided for @track_remove_local_msg.
  ///
  /// In en, this message translates to:
  /// **'Its status, progress, score and dates are deleted from this device'**
  String get track_remove_local_msg;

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

  /// No description provided for @device_sync_host_elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Port {taken} is in use, so the host listens on {port} for now. Paired devices find it again once it is back on {taken}.'**
  String device_sync_host_elsewhere(String taken, String port);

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
  /// **'Pair with the device that hosts sync, or with a sync server of your own. A device shows its QR code under Add a device.'**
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

  /// No description provided for @device_sync_link_title.
  ///
  /// In en, this message translates to:
  /// **'Pair with this device?'**
  String get device_sync_link_title;

  /// No description provided for @device_sync_link_message.
  ///
  /// In en, this message translates to:
  /// **'Your library, history and settings will be shared with {host}. Pair only with a device of yours.'**
  String device_sync_link_message(String host);

  /// No description provided for @history_sync_trouble.
  ///
  /// In en, this message translates to:
  /// **'Sync hasn\'t worked since {date}'**
  String history_sync_trouble(String date);

  /// No description provided for @history_line.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, {progress}'**
  String history_line(String chapter, String progress);

  /// No description provided for @history_line_page.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, page {page}'**
  String history_line_page(String chapter, int page);

  /// No description provided for @history_line_page_of.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, page {page} of {total}'**
  String history_line_page_of(String chapter, int page, int total);

  /// No description provided for @history_line_read.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, read'**
  String history_line_read(String chapter);

  /// No description provided for @history_line_watched.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, watched'**
  String history_line_watched(String chapter);

  /// No description provided for @history_line_next.
  ///
  /// In en, this message translates to:
  /// **'{chapter}, next: {next}'**
  String history_line_next(String chapter, String next);

  /// No description provided for @n_new.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String n_new(int count);

  /// No description provided for @next_named.
  ///
  /// In en, this message translates to:
  /// **'next: {name}'**
  String next_named(String name);

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @upcoming_episode.
  ///
  /// In en, this message translates to:
  /// **'New episode'**
  String get upcoming_episode;

  /// No description provided for @upcoming_chapter.
  ///
  /// In en, this message translates to:
  /// **'New chapter'**
  String get upcoming_chapter;

  /// No description provided for @release_out_not_at.
  ///
  /// In en, this message translates to:
  /// **'Out, not at {source} yet'**
  String release_out_not_at(String source);

  /// No description provided for @release_looking.
  ///
  /// In en, this message translates to:
  /// **'Looking…'**
  String get release_looking;

  /// No description provided for @release_not_there.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get release_not_there;

  /// No description provided for @release_there.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get release_there;

  /// No description provided for @release_other_sources.
  ///
  /// In en, this message translates to:
  /// **'Other sources'**
  String get release_other_sources;

  /// No description provided for @release_no_other_source.
  ///
  /// In en, this message translates to:
  /// **'No other source has it'**
  String get release_no_other_source;

  /// No description provided for @nothing_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing expected yet'**
  String get nothing_upcoming;

  /// No description provided for @nothing_that_day.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get nothing_that_day;

  /// No description provided for @show_all_days.
  ///
  /// In en, this message translates to:
  /// **'Show all days'**
  String get show_all_days;

  /// No description provided for @no_fixed_day.
  ///
  /// In en, this message translates to:
  /// **'No fixed day'**
  String get no_fixed_day;

  /// No description provided for @no_dates_known.
  ///
  /// In en, this message translates to:
  /// **'No dates known yet'**
  String get no_dates_known;

  /// No description provided for @around_this_day.
  ///
  /// In en, this message translates to:
  /// **'around this day'**
  String get around_this_day;

  /// No description provided for @last_on.
  ///
  /// In en, this message translates to:
  /// **'last on {date}'**
  String last_on(String date);

  /// No description provided for @with_comma.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second}'**
  String with_comma(String first, String second);

  /// No description provided for @with_and.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String with_and(String first, String second);

  /// No description provided for @about_every_n_days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{New about every day} other{New about every {n} days}}'**
  String about_every_n_days(int n);

  /// No description provided for @about_every_n_weeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{About every week} other{About every {n} weeks}}'**
  String about_every_n_weeks(int n);

  /// No description provided for @about_every_n_months.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{About every month} other{About every {n} months}}'**
  String about_every_n_months(int n);

  /// No description provided for @when_new_episodes.
  ///
  /// In en, this message translates to:
  /// **'When new episodes come'**
  String get when_new_episodes;

  /// No description provided for @when_new_chapters.
  ///
  /// In en, this message translates to:
  /// **'When new chapters come'**
  String get when_new_chapters;

  /// No description provided for @release_worked_out.
  ///
  /// In en, this message translates to:
  /// **'Worked out by the app'**
  String get release_worked_out;

  /// No description provided for @release_weekly.
  ///
  /// In en, this message translates to:
  /// **'{day}s'**
  String release_weekly(String day);

  /// No description provided for @release_at_time.
  ///
  /// In en, this message translates to:
  /// **'{days} at {time}'**
  String release_at_time(String days, String time);

  /// No description provided for @release_from.
  ///
  /// In en, this message translates to:
  /// **'{when}, from {source}.'**
  String release_from(String when, String source);

  /// No description provided for @release_from_only.
  ///
  /// In en, this message translates to:
  /// **'From {source}.'**
  String release_from_only(String source);

  /// No description provided for @release_calendar.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s calendar'**
  String release_calendar(String name);

  /// No description provided for @release_next.
  ///
  /// In en, this message translates to:
  /// **'Next: {list}'**
  String release_next(String list);

  /// No description provided for @release_number_on.
  ///
  /// In en, this message translates to:
  /// **'{number} on {date}'**
  String release_number_on(int number, String date);

  /// No description provided for @release_guessed_episodes.
  ///
  /// In en, this message translates to:
  /// **'{when}, guessed from its last {count, plural, one{{count} episode} other{{count} episodes}}. {kept} of them came on the day'**
  String release_guessed_episodes(String when, int kept, int count);

  /// No description provided for @release_guessed_chapters.
  ///
  /// In en, this message translates to:
  /// **'{when}, guessed from its last {count, plural, one{{count} chapter} other{{count} chapters}}. {kept} of them came on the day'**
  String release_guessed_chapters(String when, int kept, int count);

  /// No description provided for @release_chosen.
  ///
  /// In en, this message translates to:
  /// **'On days I choose'**
  String get release_chosen;

  /// No description provided for @release_none.
  ///
  /// In en, this message translates to:
  /// **'Nothing more to come'**
  String get release_none;

  /// No description provided for @release_none_info.
  ///
  /// In en, this message translates to:
  /// **'Removed from Upcoming and no longer checked'**
  String get release_none_info;

  /// No description provided for @release_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get release_time;

  /// No description provided for @release_any_time.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get release_any_time;

  /// No description provided for @release_how_often.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get release_how_often;

  /// No description provided for @every_n_weeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every week} other{Every {n} weeks}}'**
  String every_n_weeks(int n);

  /// No description provided for @release_every_weeks.
  ///
  /// In en, this message translates to:
  /// **'Every {n} weeks on {day}'**
  String release_every_weeks(int n, String day);

  /// No description provided for @release_every_month.
  ///
  /// In en, this message translates to:
  /// **'Every month on day {n}'**
  String release_every_month(int n);

  /// No description provided for @release_about.
  ///
  /// In en, this message translates to:
  /// **'about {time}'**
  String release_about(String time);

  /// No description provided for @release_seems_over.
  ///
  /// In en, this message translates to:
  /// **'Nothing more expected'**
  String get release_seems_over;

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

  /// No description provided for @device_sync_closed.
  ///
  /// In en, this message translates to:
  /// **'The host isn\'t taking new devices now. Show a new QR code on the host and try again.'**
  String get device_sync_closed;

  /// No description provided for @device_sync_closed_by_codes.
  ///
  /// In en, this message translates to:
  /// **'Pairing was closed after five wrong codes.'**
  String get device_sync_closed_by_codes;

  /// No description provided for @device_sync_code_expired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get device_sync_code_expired;

  /// No description provided for @device_sync_new_code.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get device_sync_new_code;

  /// No description provided for @device_sync_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the host. Both devices need to be on the same network.'**
  String get device_sync_unreachable;

  /// No description provided for @device_sync_invite_info.
  ///
  /// In en, this message translates to:
  /// **'On the other device, open Settings → Backup and sync → Sync → Pair with a device or server and scan this code, or paste the link. It works once, for 5 minutes.'**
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

  /// No description provided for @stop_syncing.
  ///
  /// In en, this message translates to:
  /// **'Stop syncing'**
  String get stop_syncing;

  /// No description provided for @device_sync_stop_host_title.
  ///
  /// In en, this message translates to:
  /// **'Stop hosting?'**
  String get device_sync_stop_host_title;

  /// No description provided for @stop_hosting.
  ///
  /// In en, this message translates to:
  /// **'Stop hosting'**
  String get stop_hosting;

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

  /// No description provided for @device_sync_no_camera.
  ///
  /// In en, this message translates to:
  /// **'The camera can\'t be used here'**
  String get device_sync_no_camera;

  /// No description provided for @device_sync_camera_off.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get device_sync_camera_off;

  /// No description provided for @sync_refused.
  ///
  /// In en, this message translates to:
  /// **'The sync was refused because of {what}. Update Tabiyomi and the sync server, then try again.'**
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

  /// No description provided for @missing_episodes_info.
  ///
  /// In en, this message translates to:
  /// **'No episode of this series carries these numbers. The source may not have them, or may have numbered them differently.'**
  String get missing_episodes_info;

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
  /// **'Bullet comments, from the source or other sites'**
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
  /// **'“{folder}” can\'t be reached, so nothing was added. Pick the folder again under Settings, Downloads and storage.'**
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

  /// No description provided for @books_added.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 book} other{Added {count} books}}'**
  String books_added(int count);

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
  /// **'In the picker, go into the folder you want, then tap Open'**
  String get pick_folder_hint;

  /// No description provided for @folders_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Folders can\'t be picked on this install'**
  String get folders_unavailable;

  /// No description provided for @folders_unavailable_why.
  ///
  /// In en, this message translates to:
  /// **'Your signing service signed Tabiyomi as {signed}, while the app\'s own ID is {bundle}. iOS only lets an app open folders and files in place when the two match, so here folders can\'t be picked and opening a book from Files with Tabiyomi fails. Put your books in Tabiyomi\'s own folder instead (Files › On My iPhone › Tabiyomi › local), which it reads by itself, or add them with Import.'**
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
  /// **'Tabiyomi may not add to Photos. Allow it in Settings > Privacy & Security > Photos.'**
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

  /// No description provided for @no_unread_to_download.
  ///
  /// In en, this message translates to:
  /// **'Nothing unread to download'**
  String get no_unread_to_download;

  /// No description provided for @no_unwatched_to_download.
  ///
  /// In en, this message translates to:
  /// **'Nothing unwatched to download'**
  String get no_unwatched_to_download;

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

  /// No description provided for @shelf_trending_novels.
  ///
  /// In en, this message translates to:
  /// **'Trending novels'**
  String get shelf_trending_novels;

  /// No description provided for @shelf_popular_novels.
  ///
  /// In en, this message translates to:
  /// **'Popular novels'**
  String get shelf_popular_novels;

  /// No description provided for @shelf_best_rated.
  ///
  /// In en, this message translates to:
  /// **'Best rated'**
  String get shelf_best_rated;

  /// No description provided for @shelf_most_read.
  ///
  /// In en, this message translates to:
  /// **'Most read'**
  String get shelf_most_read;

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
  /// **'Turn on “Tap the sides to turn pages” to use this.'**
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

  /// This and the bar_ words after it stand under an icon, five to a phone's width: keep them short.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get bar_mark_read;

  /// No description provided for @bar_mark_unread.
  ///
  /// In en, this message translates to:
  /// **'Mark unread'**
  String get bar_mark_unread;

  /// No description provided for @bar_mark_seen.
  ///
  /// In en, this message translates to:
  /// **'Mark watched'**
  String get bar_mark_seen;

  /// No description provided for @bar_mark_unseen.
  ///
  /// In en, this message translates to:
  /// **'Mark unwatched'**
  String get bar_mark_unseen;

  /// No description provided for @bar_mark_previous.
  ///
  /// In en, this message translates to:
  /// **'Mark previous'**
  String get bar_mark_previous;

  /// No description provided for @bar_unbookmark.
  ///
  /// In en, this message translates to:
  /// **'Unbookmark'**
  String get bar_unbookmark;

  /// No description provided for @bar_buttons_title.
  ///
  /// In en, this message translates to:
  /// **'Buttons in the bar'**
  String get bar_buttons_title;

  /// No description provided for @bar_buttons_help.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. Buttons you switch off stay in ⋮ at the top.'**
  String get bar_buttons_help;

  /// No description provided for @bar_buttons_help_player.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. Buttons you switch off stay in Settings.'**
  String get bar_buttons_help_player;

  /// No description provided for @bar_buttons_help_remote.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows to change the order. Buttons you switch off stay in ⋮ at the top.'**
  String get bar_buttons_help_remote;

  /// No description provided for @bar_names.
  ///
  /// In en, this message translates to:
  /// **'Names under the buttons'**
  String get bar_names;

  /// No description provided for @bar_names_info.
  ///
  /// In en, this message translates to:
  /// **'In the readers and the player'**
  String get bar_names_info;

  /// No description provided for @bar_always_there.
  ///
  /// In en, this message translates to:
  /// **'always there'**
  String get bar_always_there;

  /// No description provided for @bar_pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get bar_pages;

  /// No description provided for @bar_mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get bar_mode;

  /// No description provided for @bar_crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get bar_crop;

  /// No description provided for @bar_double.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get bar_double;

  /// No description provided for @bar_save_page.
  ///
  /// In en, this message translates to:
  /// **'Save the page'**
  String get bar_save_page;

  /// No description provided for @bar_web.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get bar_web;

  /// No description provided for @reader_read_from.
  ///
  /// In en, this message translates to:
  /// **'Read from {group}'**
  String reader_read_from(String group);

  /// No description provided for @reader_read_copy.
  ///
  /// In en, this message translates to:
  /// **'Read the other copy'**
  String get reader_read_copy;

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
  /// **'Books are read from EPUB, MOBI, AZW3, FB2 and TXT files: one on its own, or a folder per title.'**
  String get local_formats_novel;

  /// No description provided for @local_formats_novel_no_web.
  ///
  /// In en, this message translates to:
  /// **'Books are read from EPUB and TXT files: one on its own, or a folder per title. MOBI, AZW3 and FB2 are not supported.'**
  String get local_formats_novel_no_web;

  /// No description provided for @local_formats_manga.
  ///
  /// In en, this message translates to:
  /// **'Each title is a folder of chapters: image folders, or CBZ, ZIP, CBT and TAR files. Images are JPG, PNG and WebP.'**
  String get local_formats_manga;

  /// No description provided for @local_formats_anime.
  ///
  /// In en, this message translates to:
  /// **'Each title is a folder of video files (MP4, MKV, MOV, AVI, FLV, WMV or MPEG) or of audio files. An audiobook in one file (M4B, MP3, M4A, AAC, OGG, Opus or FLAC) can also stand on its own.'**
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

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @sync_pair_again.
  ///
  /// In en, this message translates to:
  /// **'The host no longer knows this device. Pair this device with the host again in Settings > Backup and sync.'**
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

  /// No description provided for @book_lookup_copy_text.
  ///
  /// In en, this message translates to:
  /// **'Copy the selected text'**
  String get book_lookup_copy_text;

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
  /// **'This device\'s reader can only open EPUB and TXT books. Convert this book to EPUB to read it here.'**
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

  /// No description provided for @book_back_to_timer.
  ///
  /// In en, this message translates to:
  /// **'Back to where the timer started'**
  String get book_back_to_timer;

  /// The bar_ texts stand under an icon, six to a phone's width: keep them short.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get bar_listen;

  /// No description provided for @bar_rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get bar_rotate;

  /// No description provided for @bar_scroll.
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get bar_scroll;

  /// No description provided for @book_page.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String book_page(String page);

  /// No description provided for @book_chapter_short.
  ///
  /// In en, this message translates to:
  /// **'Ch. {number}'**
  String book_chapter_short(String number);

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
  /// **'No saved words match'**
  String get vocabulary_no_match;

  /// No description provided for @vocabulary_deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Word deleted} other{{count} words deleted}}'**
  String vocabulary_deleted(int count);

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

  /// No description provided for @book_go_to_chapter.
  ///
  /// In en, this message translates to:
  /// **'Go to chapter {number}'**
  String book_go_to_chapter(String number);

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

  /// No description provided for @book_lookup_ask_meaning.
  ///
  /// In en, this message translates to:
  /// **'Ask AI what it means here'**
  String get book_lookup_ask_meaning;

  /// No description provided for @book_lookup_find.
  ///
  /// In en, this message translates to:
  /// **'Find in this book'**
  String get book_lookup_find;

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

  /// No description provided for @book_dictionary_about_youdao.
  ///
  /// In en, this message translates to:
  /// **'Bilingual'**
  String get book_dictionary_about_youdao;

  /// No description provided for @book_dictionary_about_bing.
  ///
  /// In en, this message translates to:
  /// **'Bilingual, with examples'**
  String get book_dictionary_about_bing;

  /// No description provided for @book_dictionary_about_cambridge_zh.
  ///
  /// In en, this message translates to:
  /// **'Bilingual, for learners'**
  String get book_dictionary_about_cambridge_zh;

  /// No description provided for @book_dictionary_about_offline.
  ///
  /// In en, this message translates to:
  /// **'Offline, bilingual'**
  String get book_dictionary_about_offline;

  /// No description provided for @book_dictionary_about_cambridge.
  ///
  /// In en, this message translates to:
  /// **'For learners, with levels'**
  String get book_dictionary_about_cambridge;

  /// No description provided for @book_dictionary_about_oxford.
  ///
  /// In en, this message translates to:
  /// **'For learners'**
  String get book_dictionary_about_oxford;

  /// No description provided for @book_dictionary_about_longman.
  ///
  /// In en, this message translates to:
  /// **'For learners'**
  String get book_dictionary_about_longman;

  /// No description provided for @book_dictionary_about_google.
  ///
  /// In en, this message translates to:
  /// **'Short definitions and synonyms'**
  String get book_dictionary_about_google;

  /// No description provided for @book_dictionary_about_vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Explained in plain words'**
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

  /// No description provided for @book_dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Dictionaries'**
  String get book_dictionaries;

  /// No description provided for @book_dictionary_other.
  ///
  /// In en, this message translates to:
  /// **'Dictionary for other languages'**
  String get book_dictionary_other;

  /// No description provided for @book_dictionaries_order_note.
  ///
  /// In en, this message translates to:
  /// **'The first one switched on answers. When it has no entry or can\'t be reached, the others stand in, in this order.'**
  String get book_dictionaries_order_note;

  /// No description provided for @book_offline_state_missing.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get book_offline_state_missing;

  /// No description provided for @book_lookup_card_settings.
  ///
  /// In en, this message translates to:
  /// **'The card'**
  String get book_lookup_card_settings;

  /// No description provided for @book_lookup_not_in.
  ///
  /// In en, this message translates to:
  /// **'Not in {dictionary}. From {other}:'**
  String book_lookup_not_in(String dictionary, String other);

  /// No description provided for @book_lookup_from.
  ///
  /// In en, this message translates to:
  /// **'{why} From {dictionary}:'**
  String book_lookup_from(String why, String dictionary);

  /// No description provided for @book_lookup_no_answer.
  ///
  /// In en, this message translates to:
  /// **'No answer from {dictionaries}.'**
  String book_lookup_no_answer(String dictionaries);

  /// No description provided for @book_lookup_none_on.
  ///
  /// In en, this message translates to:
  /// **'Every dictionary for this word is switched off.'**
  String get book_lookup_none_on;

  /// No description provided for @book_lookup_did_you_mean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean:'**
  String get book_lookup_did_you_mean;

  /// No description provided for @book_dictionary_about_apple.
  ///
  /// In en, this message translates to:
  /// **'Apple\'s, turned on in iOS Settings'**
  String get book_dictionary_about_apple;

  /// No description provided for @book_dictionary_about_guifan.
  ///
  /// In en, this message translates to:
  /// **'Standard Chinese, with English'**
  String get book_dictionary_about_guifan;

  /// No description provided for @book_dictionary_about_moedict.
  ///
  /// In en, this message translates to:
  /// **'Taiwan\'s, older words too'**
  String get book_dictionary_about_moedict;

  /// No description provided for @book_dictionary_about_hanying.
  ///
  /// In en, this message translates to:
  /// **'Bilingual'**
  String get book_dictionary_about_hanying;

  /// No description provided for @book_dictionary_about_cedict.
  ///
  /// In en, this message translates to:
  /// **'Offline, bilingual · CC-CEDICT (CC BY-SA 4.0)'**
  String get book_dictionary_about_cedict;

  /// No description provided for @book_dictionary_about_baike.
  ///
  /// In en, this message translates to:
  /// **'Encyclopedia'**
  String get book_dictionary_about_baike;

  /// No description provided for @book_dictionary_about_wiktionary.
  ///
  /// In en, this message translates to:
  /// **'Free, many languages'**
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
  /// **'On this iPhone; the text never leaves it'**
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
  /// **'The service Ask AI uses; it also says what the word means here'**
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
  /// **'Keys stay in this device\'s secure storage. They are not synced, and only a backup locked with a password can carry them.'**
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

  /// No description provided for @book_auto_slower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get book_auto_slower;

  /// No description provided for @book_auto_faster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get book_auto_faster;

  /// No description provided for @book_auto_wpm.
  ///
  /// In en, this message translates to:
  /// **'{words} wpm'**
  String book_auto_wpm(int words);

  /// No description provided for @book_translate_paragraphs.
  ///
  /// In en, this message translates to:
  /// **'Translation under paragraphs'**
  String get book_translate_paragraphs;

  /// No description provided for @book_translate_paragraphs_about.
  ///
  /// In en, this message translates to:
  /// **'With the translator chosen for looking words up'**
  String get book_translate_paragraphs_about;

  /// No description provided for @book_search_all_chapters.
  ///
  /// In en, this message translates to:
  /// **'Search all chapters'**
  String get book_search_all_chapters;

  /// No description provided for @book_search_opened_only.
  ///
  /// In en, this message translates to:
  /// **'Only downloaded and opened chapters were searched; the rest are fetched from the source'**
  String get book_search_opened_only;

  /// No description provided for @book_pictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get book_pictures;

  /// No description provided for @book_picture_number.
  ///
  /// In en, this message translates to:
  /// **'Picture {number}'**
  String book_picture_number(int number);

  /// No description provided for @book_no_pictures.
  ///
  /// In en, this message translates to:
  /// **'No pictures in this book.'**
  String get book_no_pictures;

  /// No description provided for @book_no_pictures_opened.
  ///
  /// In en, this message translates to:
  /// **'No pictures in the chapters opened so far.'**
  String get book_no_pictures_opened;

  /// No description provided for @book_pictures_all_chapters.
  ///
  /// In en, this message translates to:
  /// **'Look in all chapters'**
  String get book_pictures_all_chapters;

  /// No description provided for @book_pictures_opened_only.
  ///
  /// In en, this message translates to:
  /// **'Only chapters opened so far were looked through; the rest are fetched from the source'**
  String get book_pictures_opened_only;

  /// No description provided for @book_show_in_book.
  ///
  /// In en, this message translates to:
  /// **'Show in book'**
  String get book_show_in_book;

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

  /// No description provided for @vocabulary_review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get vocabulary_review;

  /// No description provided for @vocabulary_review_today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word today} other{{count} words today}}'**
  String vocabulary_review_today(int count);

  /// No description provided for @vocabulary_review_nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get vocabulary_review_nothing;

  /// No description provided for @vocabulary_review_waits.
  ///
  /// In en, this message translates to:
  /// **'Nothing due · next {when}'**
  String vocabulary_review_waits(String when);

  /// No description provided for @vocabulary_review_next.
  ///
  /// In en, this message translates to:
  /// **'Next {when}'**
  String vocabulary_review_next(String when);

  /// No description provided for @vocabulary_when_later.
  ///
  /// In en, this message translates to:
  /// **'later today'**
  String get vocabulary_when_later;

  /// No description provided for @vocabulary_when_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get vocabulary_when_tomorrow;

  /// No description provided for @vocabulary_when_day.
  ///
  /// In en, this message translates to:
  /// **'on {day}'**
  String vocabulary_when_day(String day);

  /// No description provided for @vocabulary_review_left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 left today} other{{count} left today}}'**
  String vocabulary_review_left(int count);

  /// No description provided for @vocabulary_review_show.
  ///
  /// In en, this message translates to:
  /// **'Show the answer'**
  String get vocabulary_review_show;

  /// No description provided for @review_again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get review_again;

  /// No description provided for @review_hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get review_hard;

  /// No description provided for @review_good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get review_good;

  /// No description provided for @review_easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get review_easy;

  /// No description provided for @review_days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String review_days(int count);

  /// No description provided for @vocabulary_review_done.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get vocabulary_review_done;

  /// No description provided for @vocabulary_review_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word reviewed} other{{count} words reviewed}}'**
  String vocabulary_review_count(int count);

  /// No description provided for @vocabulary_review_more.
  ///
  /// In en, this message translates to:
  /// **'Ten more'**
  String get vocabulary_review_more;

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

  /// No description provided for @anki_send.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 new word} other{Send {count} new words}}'**
  String anki_send(int count);

  /// No description provided for @anki_sent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word sent to Anki} other{{count} words sent to Anki}}'**
  String anki_sent(int count);

  /// No description provided for @anki_updated.
  ///
  /// In en, this message translates to:
  /// **'Updated in Anki'**
  String get anki_updated;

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

  /// No description provided for @anki_button.
  ///
  /// In en, this message translates to:
  /// **'One-tap card'**
  String get anki_button;

  /// No description provided for @anki_button_info.
  ///
  /// In en, this message translates to:
  /// **'A button on the word card adds it to Anki at once'**
  String get anki_button_info;

  /// No description provided for @anki_word_audio.
  ///
  /// In en, this message translates to:
  /// **'Word audio'**
  String get anki_word_audio;

  /// No description provided for @anki_picture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get anki_picture;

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
  /// **'Original'**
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

  /// No description provided for @book_vertical_text.
  ///
  /// In en, this message translates to:
  /// **'Vertical writing'**
  String get book_vertical_text;

  /// No description provided for @book_marks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get book_marks;

  /// No description provided for @book_no_marks.
  ///
  /// In en, this message translates to:
  /// **'Nothing marked yet. Tap the bookmark at the top, or select text to highlight it.'**
  String get book_no_marks;

  /// No description provided for @book_no_notes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Select text to add one.'**
  String get book_no_notes;

  /// No description provided for @book_note_line.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String book_note_line(String note);

  /// No description provided for @book_page_in_chapter.
  ///
  /// In en, this message translates to:
  /// **'page {page} of {total}'**
  String book_page_in_chapter(int page, int total);

  /// No description provided for @book_other_buttons.
  ///
  /// In en, this message translates to:
  /// **'Other buttons'**
  String get book_other_buttons;

  /// No description provided for @book_jump_title.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get book_jump_title;

  /// No description provided for @book_jump_page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get book_jump_page;

  /// No description provided for @book_jump_chapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get book_jump_chapter;

  /// No description provided for @book_jump_percent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get book_jump_percent;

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

  /// No description provided for @sleep_timer_again.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer set again: {length}'**
  String sleep_timer_again(String length);

  /// No description provided for @sleep_time_left.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get sleep_time_left;

  /// No description provided for @sleep_set_for.
  ///
  /// In en, this message translates to:
  /// **'Set for'**
  String get sleep_set_for;

  /// No description provided for @sleep_stops_at.
  ///
  /// In en, this message translates to:
  /// **'Stops at'**
  String get sleep_stops_at;

  /// No description provided for @sleep_stops_at_time.
  ///
  /// In en, this message translates to:
  /// **'Stops at {time}'**
  String sleep_stops_at_time(String time);

  /// No description provided for @sleep_or_at_end.
  ///
  /// In en, this message translates to:
  /// **'Or stop at the end of'**
  String get sleep_or_at_end;

  /// No description provided for @sleep_this_chapter.
  ///
  /// In en, this message translates to:
  /// **'this chapter'**
  String get sleep_this_chapter;

  /// No description provided for @sleep_this_file.
  ///
  /// In en, this message translates to:
  /// **'this file'**
  String get sleep_this_file;

  /// No description provided for @sleep_this_episode.
  ///
  /// In en, this message translates to:
  /// **'this episode'**
  String get sleep_this_episode;

  /// No description provided for @sleep_the_book.
  ///
  /// In en, this message translates to:
  /// **'the book'**
  String get sleep_the_book;

  /// No description provided for @sleep_whole_book.
  ///
  /// In en, this message translates to:
  /// **'the whole book'**
  String get sleep_whole_book;

  /// No description provided for @sleep_in.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String sleep_in(String time);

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
  /// **'Leave Tabiyomi and open iOS\'s own Settings (the gray gear), then Accessibility › Read & Speak › Voices. Choose the language and download a voice marked Enhanced or Premium. It then shows here.'**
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

  /// No description provided for @titles_removed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title removed from library} other{{count} titles removed from library}}'**
  String titles_removed(int count);

  /// No description provided for @removed_with_imported_files.
  ///
  /// In en, this message translates to:
  /// **'Removed from library, imported files too'**
  String get removed_with_imported_files;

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

  /// No description provided for @library_update_found_episodes.
  ///
  /// In en, this message translates to:
  /// **'{chapters, plural, =0{No new episodes} =1{1 new episode} other{{chapters} new episodes in {titles, plural, =1{1 title} other{{titles} titles}}}}'**
  String library_update_found_episodes(int chapters, int titles);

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

  /// No description provided for @danmaku_no_outline.
  ///
  /// In en, this message translates to:
  /// **'No outline'**
  String get danmaku_no_outline;

  /// No description provided for @player_finding_video.
  ///
  /// In en, this message translates to:
  /// **'Finding the video'**
  String get player_finding_video;

  /// No description provided for @player_other_servers.
  ///
  /// In en, this message translates to:
  /// **'Try another server'**
  String get player_other_servers;

  /// No description provided for @player_release_to_cancel.
  ///
  /// In en, this message translates to:
  /// **'Release to cancel'**
  String get player_release_to_cancel;

  /// No description provided for @player_video_failed.
  ///
  /// In en, this message translates to:
  /// **'This video did not load'**
  String get player_video_failed;

  /// No description provided for @player_video_failed_from.
  ///
  /// In en, this message translates to:
  /// **'The video from {source} did not load'**
  String player_video_failed_from(String source);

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

  /// No description provided for @n_episodes_queued_paused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode queued. Downloads are paused.} other{{count} episodes queued. Downloads are paused.}}'**
  String n_episodes_queued_paused(int count);

  /// No description provided for @last_backup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get last_backup;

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

  /// No description provided for @sync_between_devices.
  ///
  /// In en, this message translates to:
  /// **'Between your devices'**
  String get sync_between_devices;

  /// No description provided for @sync_through_storage.
  ///
  /// In en, this message translates to:
  /// **'Through a storage of yours'**
  String get sync_through_storage;

  /// No description provided for @sync_pair_with.
  ///
  /// In en, this message translates to:
  /// **'Pair with a device or server'**
  String get sync_pair_with;

  /// No description provided for @sync_pair_with_summary.
  ///
  /// In en, this message translates to:
  /// **'Scan its code or paste its link'**
  String get sync_pair_with_summary;

  /// No description provided for @sync_let_others.
  ///
  /// In en, this message translates to:
  /// **'Let others pair with this {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}'**
  String sync_let_others(String device);

  /// No description provided for @sync_let_others_summary.
  ///
  /// In en, this message translates to:
  /// **'It holds the library while the app is open'**
  String get sync_let_others_summary;

  /// No description provided for @webdav_summary.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud, a NAS, your own server'**
  String get webdav_summary;

  /// No description provided for @webdav_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get webdav_address;

  /// No description provided for @webdav_address_invalid.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t an address'**
  String get webdav_address_invalid;

  /// No description provided for @webdav_change.
  ///
  /// In en, this message translates to:
  /// **'Change the address'**
  String get webdav_change;

  /// No description provided for @webdav_connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get webdav_connect;

  /// No description provided for @sync_with_name.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String sync_with_name(String name);

  /// No description provided for @sync_other_way.
  ///
  /// In en, this message translates to:
  /// **'Sync another way'**
  String get sync_other_way;

  /// No description provided for @sync_stop_storage_message.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted, here or in the storage.'**
  String get sync_stop_storage_message;

  /// No description provided for @storage_away.
  ///
  /// In en, this message translates to:
  /// **'Storage not reachable'**
  String get storage_away;

  /// No description provided for @storage_away_help.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and the address.'**
  String get storage_away_help;

  /// No description provided for @storage_certificate.
  ///
  /// In en, this message translates to:
  /// **'Its certificate isn\'t trusted on this device.'**
  String get storage_certificate;

  /// No description provided for @storage_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Wrong name or password.'**
  String get storage_sign_in;

  /// No description provided for @storage_forbidden.
  ///
  /// In en, this message translates to:
  /// **'This sign-in may not keep files there.'**
  String get storage_forbidden;

  /// No description provided for @storage_not_found.
  ///
  /// In en, this message translates to:
  /// **'There is nothing at this address.'**
  String get storage_not_found;

  /// No description provided for @storage_not_webdav.
  ///
  /// In en, this message translates to:
  /// **'This address doesn\'t answer as WebDAV.'**
  String get storage_not_webdav;

  /// No description provided for @storage_conflict.
  ///
  /// In en, this message translates to:
  /// **'The storage couldn\'t put the file there. Check the address.'**
  String get storage_conflict;

  /// No description provided for @storage_locked.
  ///
  /// In en, this message translates to:
  /// **'A file in the storage is locked. Try again later.'**
  String get storage_locked;

  /// No description provided for @storage_full.
  ///
  /// In en, this message translates to:
  /// **'The storage is full.'**
  String get storage_full;

  /// No description provided for @storage_other.
  ///
  /// In en, this message translates to:
  /// **'The storage answered with an error.'**
  String get storage_other;

  /// No description provided for @storage_file_damaged.
  ///
  /// In en, this message translates to:
  /// **'A file from {device} in the storage is damaged and was left out.'**
  String storage_file_damaged(String device);

  /// No description provided for @storage_file_newer.
  ///
  /// In en, this message translates to:
  /// **'{device} has a newer Tabiyomi. Update this one to take what it sends.'**
  String storage_file_newer(String device);

  /// No description provided for @storage_device_unnamed.
  ///
  /// In en, this message translates to:
  /// **'Another device'**
  String get storage_device_unnamed;

  /// No description provided for @storage_devices_none.
  ///
  /// In en, this message translates to:
  /// **'No device has synced here yet'**
  String get storage_devices_none;

  /// No description provided for @storage_forget_message.
  ///
  /// In en, this message translates to:
  /// **'Its files are removed from the storage. What it synced stays on your devices.'**
  String get storage_forget_message;

  /// No description provided for @sync_upload_storage_what.
  ///
  /// In en, this message translates to:
  /// **'Your other devices take over this {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}\'s library'**
  String sync_upload_storage_what(String device);

  /// No description provided for @sync_download_storage_what.
  ///
  /// In en, this message translates to:
  /// **'This {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}} gets everything from your other devices'**
  String sync_download_storage_what(String device);

  /// No description provided for @sync_upload_storage_info.
  ///
  /// In en, this message translates to:
  /// **'This device\'s data will overwrite your other devices\' for anything they also have. Nothing gets deleted there.'**
  String get sync_upload_storage_info;

  /// No description provided for @sync_download_storage_info.
  ///
  /// In en, this message translates to:
  /// **'Pulls in everything from the storage. Nothing on this device gets deleted.'**
  String get sync_download_storage_info;

  /// No description provided for @storage_forget_unnamed.
  ///
  /// In en, this message translates to:
  /// **'Remove the other device?'**
  String get storage_forget_unnamed;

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
  /// **'From iOS 26, downloads you start go on with the screen locked; others stop soon after'**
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
  /// **'This deletes your {kinds, select, manga{manga} anime{anime} other{manga and anime}} ({currentCount} titles) and replaces them with {backupCount} titles from this backup. Everything else stays as it is, local books included. This can only be undone by rolling back.'**
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  );

  /// No description provided for @replace_result_message_kinds.
  ///
  /// In en, this message translates to:
  /// **'Replaced your {kinds, select, manga{manga} anime{anime} other{manga and anime}} with {count} titles from the backup.'**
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

  /// No description provided for @restore_kotatsu_warning.
  ///
  /// In en, this message translates to:
  /// **'This replaces your manga and their categories with those in the backup. Anime, novels and local books stay. Chapters and reading progress are not carried over.'**
  String get restore_kotatsu_warning;

  /// No description provided for @restore_missing_extensions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source is not installed: {names}} other{{count} sources are not installed: {names}}}'**
  String restore_missing_extensions(int count, String names);

  /// No description provided for @ask_ai.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get ask_ai;

  /// No description provided for @ask_grammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get ask_grammar;

  /// No description provided for @ask_simpler.
  ///
  /// In en, this message translates to:
  /// **'Simpler'**
  String get ask_simpler;

  /// No description provided for @ask_background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get ask_background;

  /// No description provided for @ask_field_hint.
  ///
  /// In en, this message translates to:
  /// **'Ask your own question'**
  String get ask_field_hint;

  /// No description provided for @ask_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get ask_send;

  /// No description provided for @ask_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get ask_stop;

  /// No description provided for @ask_thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get ask_thinking;

  /// No description provided for @ask_asking.
  ///
  /// In en, this message translates to:
  /// **'Asking {service}…'**
  String ask_asking(String service);

  /// No description provided for @ask_this_iphone.
  ///
  /// In en, this message translates to:
  /// **'This iPhone'**
  String get ask_this_iphone;

  /// No description provided for @ask_my_computer.
  ///
  /// In en, this message translates to:
  /// **'My computer'**
  String get ask_my_computer;

  /// No description provided for @ask_other_address.
  ///
  /// In en, this message translates to:
  /// **'Another address'**
  String get ask_other_address;

  /// No description provided for @ask_stood_in.
  ///
  /// In en, this message translates to:
  /// **'{problem} This iPhone answered instead.'**
  String ask_stood_in(String problem);

  /// No description provided for @ask_settings.
  ///
  /// In en, this message translates to:
  /// **'Ask AI settings'**
  String get ask_settings;

  /// No description provided for @ask_fail_no_key.
  ///
  /// In en, this message translates to:
  /// **'{service} has no key yet.'**
  String ask_fail_no_key(String service);

  /// No description provided for @ask_fail_incomplete.
  ///
  /// In en, this message translates to:
  /// **'{service} needs an address and a model.'**
  String ask_fail_incomplete(String service);

  /// No description provided for @ask_fail_key.
  ///
  /// In en, this message translates to:
  /// **'{service} did not accept the key.'**
  String ask_fail_key(String service);

  /// No description provided for @ask_fail_credit.
  ///
  /// In en, this message translates to:
  /// **'The {service} account is out of credit.'**
  String ask_fail_credit(String service);

  /// No description provided for @ask_limit_reached.
  ///
  /// In en, this message translates to:
  /// **'{service} has reached its limit.'**
  String ask_limit_reached(String service);

  /// No description provided for @ask_limit_of.
  ///
  /// In en, this message translates to:
  /// **'{service} allows this model {what, select, tokens_minute{{count} tokens a minute} tokens_day{{count} tokens a day} requests_day{{count} requests a day} other{{count} requests a minute}}.'**
  String ask_limit_of(String service, String what, String count);

  /// No description provided for @ask_limit_goes_on.
  ///
  /// In en, this message translates to:
  /// **'Continues in {seconds} s.'**
  String ask_limit_goes_on(int seconds);

  /// No description provided for @ask_limit_try_in.
  ///
  /// In en, this message translates to:
  /// **'Try again in {time}.'**
  String ask_limit_try_in(String time);

  /// No description provided for @ask_limit_try_later.
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get ask_limit_try_later;

  /// No description provided for @ask_other_model.
  ///
  /// In en, this message translates to:
  /// **'Other model'**
  String get ask_other_model;

  /// No description provided for @ask_other_translator.
  ///
  /// In en, this message translates to:
  /// **'Other translator'**
  String get ask_other_translator;

  /// No description provided for @ask_fail_network.
  ///
  /// In en, this message translates to:
  /// **'{service} can\'t be reached. Check the connection.'**
  String ask_fail_network(String service);

  /// No description provided for @ask_fail_timeout.
  ///
  /// In en, this message translates to:
  /// **'{service} took too long to answer.'**
  String ask_fail_timeout(String service);

  /// No description provided for @ask_fail_blocked.
  ///
  /// In en, this message translates to:
  /// **'{service} blocked this question.'**
  String ask_fail_blocked(String service);

  /// No description provided for @ask_fail_model.
  ///
  /// In en, this message translates to:
  /// **'{service} can\'t answer with {model}. Choose another model.'**
  String ask_fail_model(String service, String model);

  /// No description provided for @ask_fail_plan.
  ///
  /// In en, this message translates to:
  /// **'{model} needs a paid {service} account. Choose another model.'**
  String ask_fail_plan(String service, String model);

  /// No description provided for @ask_fail_access.
  ///
  /// In en, this message translates to:
  /// **'Your {service} key may not use {model}. Choose another model.'**
  String ask_fail_access(String service, String model);

  /// No description provided for @ask_fail_too_long.
  ///
  /// In en, this message translates to:
  /// **'This is too long for {service}. Try a shorter selection.'**
  String ask_fail_too_long(String service);

  /// No description provided for @ask_fail_server.
  ///
  /// In en, this message translates to:
  /// **'{service} has a problem of its own. Try again later.'**
  String ask_fail_server(String service);

  /// No description provided for @ask_fail_empty.
  ///
  /// In en, this message translates to:
  /// **'{service} sent no answer.'**
  String ask_fail_empty(String service);

  /// No description provided for @ask_fail_cut.
  ///
  /// In en, this message translates to:
  /// **'The answer was cut short at its length limit.'**
  String get ask_fail_cut;

  /// No description provided for @ask_stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get ask_stopped;

  /// No description provided for @ask_fail_error.
  ///
  /// In en, this message translates to:
  /// **'{service} could not answer: {detail}'**
  String ask_fail_error(String service, String detail);

  /// No description provided for @ask_device_off.
  ///
  /// In en, this message translates to:
  /// **'Turn on Apple Intelligence in the iPhone\'s Settings to use its model.'**
  String get ask_device_off;

  /// No description provided for @ask_device_downloading.
  ///
  /// In en, this message translates to:
  /// **'The iPhone is still downloading its model.'**
  String get ask_device_downloading;

  /// No description provided for @ask_device_ineligible.
  ///
  /// In en, this message translates to:
  /// **'This iPhone can\'t run Apple\'s model.'**
  String get ask_device_ineligible;

  /// No description provided for @ask_device_old.
  ///
  /// In en, this message translates to:
  /// **'Apple\'s model needs iOS 26.'**
  String get ask_device_old;

  /// No description provided for @ask_device_language.
  ///
  /// In en, this message translates to:
  /// **'This iPhone\'s model does not speak this language.'**
  String get ask_device_language;

  /// No description provided for @ask_device_about.
  ///
  /// In en, this message translates to:
  /// **'Free and offline; nothing leaves the iPhone'**
  String get ask_device_about;

  /// No description provided for @ask_keyless_note.
  ///
  /// In en, this message translates to:
  /// **'Free without a key: 2 questions a minute.'**
  String get ask_keyless_note;

  /// No description provided for @ask_sent.
  ///
  /// In en, this message translates to:
  /// **'{service} receives the selection, its sentence and paragraph, the book\'s title and author, and your questions.'**
  String ask_sent(String service);

  /// No description provided for @ask_sent_device.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this iPhone.'**
  String get ask_sent_device;

  /// No description provided for @ask_sent_gemini.
  ///
  /// In en, this message translates to:
  /// **'Google receives the selection, its sentence and paragraph, the book\'s title and author, and your questions, and may use what free keys send to improve its products.'**
  String get ask_sent_gemini;

  /// No description provided for @ask_sent_openrouter.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter passes the selection, its sentence and paragraph, the book\'s title and author, and your questions to the company running the model.'**
  String get ask_sent_openrouter;

  /// No description provided for @ask_sent_ovh.
  ///
  /// In en, this message translates to:
  /// **'OVHcloud receives the selection, its sentence and paragraph, the book\'s title and author, and your questions. It says it stores none of them.'**
  String get ask_sent_ovh;

  /// No description provided for @ask_sent_own.
  ///
  /// In en, this message translates to:
  /// **'The selection, its sentence and paragraph, the book\'s title and author, and your questions go to the address you typed.'**
  String get ask_sent_own;

  /// No description provided for @ask_none.
  ///
  /// In en, this message translates to:
  /// **'None set up'**
  String get ask_none;

  /// No description provided for @ask_group_paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get ask_group_paid;

  /// No description provided for @ask_group_own.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get ask_group_own;

  /// No description provided for @ask_key_optional.
  ///
  /// In en, this message translates to:
  /// **'Key (if it asks for one)'**
  String get ask_key_optional;

  /// No description provided for @ask_get_key.
  ///
  /// In en, this message translates to:
  /// **'Get a key'**
  String get ask_get_key;

  /// No description provided for @ask_choose_model.
  ///
  /// In en, this message translates to:
  /// **'Choose from the service\'s list'**
  String get ask_choose_model;

  /// No description provided for @ask_no_models.
  ///
  /// In en, this message translates to:
  /// **'No models listed.'**
  String get ask_no_models;

  /// No description provided for @ask_models_works.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get ask_models_works;

  /// No description provided for @ask_models_untried.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get ask_models_untried;

  /// No description provided for @ask_models_fail.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t work'**
  String get ask_models_fail;

  /// No description provided for @ask_models_check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get ask_models_check;

  /// No description provided for @ask_models_check_all.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Check} other{Check all {count}}}'**
  String ask_models_check_all(int count);

  /// No description provided for @ask_models_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking, {done} of {total}'**
  String ask_models_checking(int done, int total);

  /// No description provided for @ask_models_patience.
  ///
  /// In en, this message translates to:
  /// **'Time limit for an answer'**
  String get ask_models_patience;

  /// No description provided for @ask_models_patience_about.
  ///
  /// In en, this message translates to:
  /// **'Slower models go under “Doesn\'t work”.'**
  String get ask_models_patience_about;

  /// No description provided for @ask_models_check_about.
  ///
  /// In en, this message translates to:
  /// **'A check asks each model one short question.'**
  String get ask_models_check_about;

  /// No description provided for @ask_model_credit.
  ///
  /// In en, this message translates to:
  /// **'Needs credit'**
  String get ask_model_credit;

  /// No description provided for @ask_model_access.
  ///
  /// In en, this message translates to:
  /// **'Not open to your key'**
  String get ask_model_access;

  /// No description provided for @ask_model_unfit.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t answer questions'**
  String get ask_model_unfit;

  /// No description provided for @ask_model_free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get ask_model_free;

  /// No description provided for @ask_model_slow.
  ///
  /// In en, this message translates to:
  /// **'Took longer than {seconds} s'**
  String ask_model_slow(int seconds);

  /// No description provided for @ask_model_seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String ask_model_seconds(String seconds);

  /// No description provided for @ask_model_over.
  ///
  /// In en, this message translates to:
  /// **'over {seconds} s'**
  String ask_model_over(int seconds);

  /// No description provided for @ask_model_score.
  ///
  /// In en, this message translates to:
  /// **'{score} of 100'**
  String ask_model_score(int score);

  /// No description provided for @ask_model_score_about.
  ///
  /// In en, this message translates to:
  /// **'≈{score} of 100'**
  String ask_model_score_about(int score);

  /// No description provided for @ask_sort_both.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get ask_sort_both;

  /// No description provided for @ask_sort_fast.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get ask_sort_fast;

  /// No description provided for @ask_sort_smart.
  ///
  /// In en, this message translates to:
  /// **'Smartest'**
  String get ask_sort_smart;

  /// No description provided for @ask_scores_from.
  ///
  /// In en, this message translates to:
  /// **'Smartest: of 100 models, how many it beats in Arena\'s blind votes. ≈ worked out from its age and price.'**
  String get ask_scores_from;

  /// No description provided for @ask_thinking_for.
  ///
  /// In en, this message translates to:
  /// **'{model} has been thinking for {seconds} s.'**
  String ask_thinking_for(String model, int seconds);

  /// No description provided for @ask_testing.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get ask_testing;

  /// No description provided for @ask_answer_in.
  ///
  /// In en, this message translates to:
  /// **'Answer in'**
  String get ask_answer_in;

  /// No description provided for @ask_save_note.
  ///
  /// In en, this message translates to:
  /// **'Save as the word\'s note'**
  String get ask_save_note;

  /// No description provided for @ask_note_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to the word\'s note'**
  String get ask_note_saved;

  /// No description provided for @book_lookup_all_senses.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} senses'**
  String book_lookup_all_senses(int count);

  /// No description provided for @book_lookup_examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get book_lookup_examples;

  /// No description provided for @book_lookup_has_none.
  ///
  /// In en, this message translates to:
  /// **'no entry'**
  String get book_lookup_has_none;

  /// No description provided for @book_lookup_no_reply.
  ///
  /// In en, this message translates to:
  /// **'no answer'**
  String get book_lookup_no_reply;

  /// No description provided for @book_lookup_arrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange dictionaries…'**
  String get book_lookup_arrange;

  /// No description provided for @book_lookup_wants_key.
  ///
  /// In en, this message translates to:
  /// **'needs a key'**
  String get book_lookup_wants_key;

  /// No description provided for @book_lookup_keys_languages.
  ///
  /// In en, this message translates to:
  /// **'Keys and languages…'**
  String get book_lookup_keys_languages;

  /// No description provided for @ask_meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning here'**
  String get ask_meaning;

  /// No description provided for @ask_examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get ask_examples;

  /// No description provided for @ask_about.
  ///
  /// In en, this message translates to:
  /// **'Ask about “{text}”'**
  String ask_about(String text);

  /// No description provided for @ask_again.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get ask_again;

  /// No description provided for @ask_listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get ask_listen;

  /// No description provided for @ask_device_stand_in.
  ///
  /// In en, this message translates to:
  /// **'Use this iPhone when the service doesn\'t answer'**
  String get ask_device_stand_in;

  /// No description provided for @ask_who.
  ///
  /// In en, this message translates to:
  /// **'Who should answer?'**
  String get ask_who;

  /// No description provided for @ask_own_key.
  ///
  /// In en, this message translates to:
  /// **'With your own key'**
  String get ask_own_key;

  /// No description provided for @ask_own_key_about.
  ///
  /// In en, this message translates to:
  /// **'Gemini and Groq are free, or ChatGPT, Claude, DeepSeek…'**
  String get ask_own_key_about;

  /// No description provided for @ask_add_or_change.
  ///
  /// In en, this message translates to:
  /// **'Add or change…'**
  String get ask_add_or_change;

  /// No description provided for @ask_who_answers.
  ///
  /// In en, this message translates to:
  /// **'Who answers'**
  String get ask_who_answers;

  /// No description provided for @ask_ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ask_ready;

  /// No description provided for @ask_not_ready.
  ///
  /// In en, this message translates to:
  /// **'Needs a key'**
  String get ask_not_ready;

  /// No description provided for @ask_add_service.
  ///
  /// In en, this message translates to:
  /// **'Add a service'**
  String get ask_add_service;

  /// No description provided for @ask_add_service_about.
  ///
  /// In en, this message translates to:
  /// **'Free ones, paid ones, your own computer'**
  String get ask_add_service_about;

  /// No description provided for @ask_answers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get ask_answers;

  /// No description provided for @ask_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get ask_language;

  /// No description provided for @ask_language_app.
  ///
  /// In en, this message translates to:
  /// **'App\'s'**
  String get ask_language_app;

  /// No description provided for @ask_language_book.
  ///
  /// In en, this message translates to:
  /// **'Book\'s'**
  String get ask_language_book;

  /// No description provided for @ask_length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get ask_length;

  /// No description provided for @ask_length_short.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get ask_length_short;

  /// No description provided for @ask_length_long.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get ask_length_long;

  /// No description provided for @ask_at_once.
  ///
  /// In en, this message translates to:
  /// **'Ask what it means at once'**
  String get ask_at_once;

  /// No description provided for @ask_at_once_about.
  ///
  /// In en, this message translates to:
  /// **'As soon as Ask AI opens'**
  String get ask_at_once_about;

  /// No description provided for @ask_questions_on_card.
  ///
  /// In en, this message translates to:
  /// **'Questions on the card'**
  String get ask_questions_on_card;

  /// No description provided for @ask_own_question.
  ///
  /// In en, this message translates to:
  /// **'Your own question'**
  String get ask_own_question;

  /// No description provided for @ask_own_question_hint.
  ///
  /// In en, this message translates to:
  /// **'Where does this word come from?'**
  String get ask_own_question_hint;

  /// No description provided for @ask_use_service.
  ///
  /// In en, this message translates to:
  /// **'Use {service}'**
  String ask_use_service(String service);

  /// No description provided for @ask_remove_service.
  ///
  /// In en, this message translates to:
  /// **'Remove {service}'**
  String ask_remove_service(String service);

  /// No description provided for @ask_suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get ask_suggested;

  /// No description provided for @ask_works.
  ///
  /// In en, this message translates to:
  /// **'Works. {service} answered in {seconds} s.'**
  String ask_works(String service, String seconds);

  /// No description provided for @ask_get_free_key.
  ///
  /// In en, this message translates to:
  /// **'Get a free key'**
  String get ask_get_free_key;

  /// No description provided for @ask_with_free_key.
  ///
  /// In en, this message translates to:
  /// **'With a free key'**
  String get ask_with_free_key;

  /// No description provided for @ask_no_key_about.
  ///
  /// In en, this message translates to:
  /// **'No key, 2 questions a minute'**
  String get ask_no_key_about;

  /// No description provided for @ask_group_free_all.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get ask_group_free_all;

  /// No description provided for @ask_translator_needs.
  ///
  /// In en, this message translates to:
  /// **'Choose a service to translate with it'**
  String get ask_translator_needs;

  /// No description provided for @ask_removed.
  ///
  /// In en, this message translates to:
  /// **'{service} removed'**
  String ask_removed(String service);

  /// No description provided for @manga_reader.
  ///
  /// In en, this message translates to:
  /// **'Manga reader'**
  String get manga_reader;

  /// No description provided for @downloads_and_storage.
  ///
  /// In en, this message translates to:
  /// **'Downloads and storage'**
  String get downloads_and_storage;

  /// No description provided for @backup_and_sync.
  ///
  /// In en, this message translates to:
  /// **'Backup and sync'**
  String get backup_and_sync;

  /// No description provided for @group_files_sources.
  ///
  /// In en, this message translates to:
  /// **'Files and sources'**
  String get group_files_sources;

  /// No description provided for @settings_tab_backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settings_tab_backup;

  /// No description provided for @settings_tab_pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get settings_tab_pages;

  /// No description provided for @settings_tab_controls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get settings_tab_controls;

  /// No description provided for @settings_tab_page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get settings_tab_page;

  /// No description provided for @settings_tab_controls_screen.
  ///
  /// In en, this message translates to:
  /// **'Controls and screen'**
  String get settings_tab_controls_screen;

  /// No description provided for @settings_library_summary.
  ///
  /// In en, this message translates to:
  /// **'Updates, categories'**
  String get settings_library_summary;

  /// No description provided for @settings_backup_summary.
  ///
  /// In en, this message translates to:
  /// **'Backups, sync between devices'**
  String get settings_backup_summary;

  /// No description provided for @settings_voice_per_language.
  ///
  /// In en, this message translates to:
  /// **'Chosen for each language'**
  String get settings_voice_per_language;

  /// No description provided for @settings_needs_on.
  ///
  /// In en, this message translates to:
  /// **'Shown when “{name}” is on'**
  String settings_needs_on(String name);

  /// No description provided for @settings_needs_off.
  ///
  /// In en, this message translates to:
  /// **'Shown when “{name}” is off'**
  String settings_needs_off(String name);

  /// No description provided for @settings_needs_value.
  ///
  /// In en, this message translates to:
  /// **'Shown when “{name}” is “{value}”'**
  String settings_needs_value(String name, String value);

  /// No description provided for @settings_needs_dark.
  ///
  /// In en, this message translates to:
  /// **'Shown in a dark theme'**
  String get settings_needs_dark;

  /// No description provided for @settings_needs_categories.
  ///
  /// In en, this message translates to:
  /// **'Shown once there are categories'**
  String get settings_needs_categories;

  /// No description provided for @discard_changes.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discard_changes;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @settings_needs_change.
  ///
  /// In en, this message translates to:
  /// **'Shown after a library change it can undo'**
  String get settings_needs_change;

  /// No description provided for @flash_frequency.
  ///
  /// In en, this message translates to:
  /// **'Flash frequency'**
  String get flash_frequency;

  /// No description provided for @flash_length.
  ///
  /// In en, this message translates to:
  /// **'Flash length'**
  String get flash_length;

  /// No description provided for @every_n_pages.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every page} other{Every {n} pages}}'**
  String every_n_pages(int n);

  /// No description provided for @n_milliseconds.
  ///
  /// In en, this message translates to:
  /// **'{n} ms'**
  String n_milliseconds(int n);

  /// No description provided for @video_decoding.
  ///
  /// In en, this message translates to:
  /// **'Video decoding'**
  String get video_decoding;

  /// No description provided for @group_scripts.
  ///
  /// In en, this message translates to:
  /// **'Scripts'**
  String get group_scripts;

  /// No description provided for @subtitle_appearance.
  ///
  /// In en, this message translates to:
  /// **'Subtitle appearance'**
  String get subtitle_appearance;

  /// No description provided for @chapter_numbered.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapter_numbered(int number);

  /// No description provided for @add_files.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get add_files;

  /// No description provided for @n_files.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 file} other{{n} files}}'**
  String n_files(int n);

  /// No description provided for @audio_time_left.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String audio_time_left(String time);

  /// No description provided for @downloads_by_title_info.
  ///
  /// In en, this message translates to:
  /// **'See what each title takes, and delete chapters or episodes'**
  String get downloads_by_title_info;

  /// No description provided for @free_space.
  ///
  /// In en, this message translates to:
  /// **'Free space'**
  String get free_space;

  /// No description provided for @delete_read_downloads.
  ///
  /// In en, this message translates to:
  /// **'Delete what is read and watched'**
  String get delete_read_downloads;

  /// No description provided for @n_downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download} other{{count} downloads}}'**
  String n_downloads(int count);

  /// No description provided for @n_downloads_deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Download deleted} other{{count} downloads deleted}}'**
  String n_downloads_deleted(int count);

  /// No description provided for @sort_largest_first.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get sort_largest_first;

  /// No description provided for @page_of.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String page_of(int page, int total);

  /// No description provided for @unfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get unfinished;

  /// No description provided for @source_check_title.
  ///
  /// In en, this message translates to:
  /// **'Check my sources'**
  String get source_check_title;

  /// No description provided for @source_check_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask each installed source for its first page'**
  String get source_check_subtitle;

  /// No description provided for @source_check_start.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get source_check_start;

  /// No description provided for @source_check_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get source_check_stop;

  /// No description provided for @source_check_progress.
  ///
  /// In en, this message translates to:
  /// **'Checking: {done} of {total} answered'**
  String source_check_progress(int done, int total);

  /// No description provided for @source_check_last.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {when}'**
  String source_check_last(String when);

  /// No description provided for @source_check_attention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Every source that answered works} =1{1 source needs attention} other{{count} sources need attention}}'**
  String source_check_attention(int count);

  /// No description provided for @source_check_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get source_check_waiting;

  /// No description provided for @source_check_asking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get source_check_asking;

  /// No description provided for @source_check_unchecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get source_check_unchecked;

  /// No description provided for @source_check_works.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get source_check_works;

  /// No description provided for @source_check_slow.
  ///
  /// In en, this message translates to:
  /// **'Works, but slowly ({seconds} s)'**
  String source_check_slow(int seconds);

  /// No description provided for @source_problem_empty.
  ///
  /// In en, this message translates to:
  /// **'Answered with no titles'**
  String get source_problem_empty;

  /// No description provided for @source_problem_browser.
  ///
  /// In en, this message translates to:
  /// **'Needs a check in the browser'**
  String get source_problem_browser;

  /// No description provided for @source_problem_refused.
  ///
  /// In en, this message translates to:
  /// **'The site refused the request'**
  String get source_problem_refused;

  /// No description provided for @source_problem_busy.
  ///
  /// In en, this message translates to:
  /// **'Asked too often: wait a while'**
  String get source_problem_busy;

  /// No description provided for @source_problem_page_missing.
  ///
  /// In en, this message translates to:
  /// **'Page not found: the site may have moved'**
  String get source_problem_page_missing;

  /// No description provided for @source_problem_site_not_found.
  ///
  /// In en, this message translates to:
  /// **'The site\'s address was not found'**
  String get source_problem_site_not_found;

  /// No description provided for @source_problem_no_connection.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect'**
  String get source_problem_no_connection;

  /// No description provided for @source_problem_site_down.
  ///
  /// In en, this message translates to:
  /// **'The site is having trouble'**
  String get source_problem_site_down;

  /// No description provided for @source_problem_timed_out.
  ///
  /// In en, this message translates to:
  /// **'No answer in time'**
  String get source_problem_timed_out;

  /// No description provided for @source_problem_extension.
  ///
  /// In en, this message translates to:
  /// **'Error in the extension'**
  String get source_problem_extension;

  /// No description provided for @source_check_open_web.
  ///
  /// In en, this message translates to:
  /// **'Open in web view'**
  String get source_check_open_web;

  /// No description provided for @source_check_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide source'**
  String get source_check_hide;

  /// No description provided for @source_hidden.
  ///
  /// In en, this message translates to:
  /// **'{name} is hidden. Browse\'s filter shows it again.'**
  String source_hidden(String name);

  /// No description provided for @sourceless_title.
  ///
  /// In en, this message translates to:
  /// **'Titles without a source'**
  String get sourceless_title;

  /// No description provided for @sourceless_none.
  ///
  /// In en, this message translates to:
  /// **'Every title in your library has its source'**
  String get sourceless_none;

  /// No description provided for @sourceless_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title} other{{count} titles}}'**
  String sourceless_count(int count);

  /// No description provided for @sourceless_install.
  ///
  /// In en, this message translates to:
  /// **'Install it'**
  String get sourceless_install;

  /// No description provided for @sourceless_installing.
  ///
  /// In en, this message translates to:
  /// **'Installing'**
  String get sourceless_installing;

  /// No description provided for @missing_sources_title.
  ///
  /// In en, this message translates to:
  /// **'Your library is back'**
  String get missing_sources_title;

  /// No description provided for @n_manga.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 manga} other{{count} manga}}'**
  String n_manga(int count);

  /// No description provided for @n_anime.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 anime} other{{count} anime}}'**
  String n_anime(int count);

  /// No description provided for @n_novels.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 novel} other{{count} novels}}'**
  String n_novels(int count);

  /// No description provided for @need_n_sources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{They need one source to open:} other{They need {count} sources to open:}}'**
  String need_n_sources(int count);

  /// No description provided for @install_n_sources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Install 1 source} other{Install {count} sources}}'**
  String install_n_sources(int count);

  /// No description provided for @installing_n_of.
  ///
  /// In en, this message translates to:
  /// **'Installing {index} of {count}'**
  String installing_n_of(int index, int count);

  /// No description provided for @sources_installed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source installed} other{{count} sources installed}}'**
  String sources_installed(int count);

  /// No description provided for @install_named.
  ///
  /// In en, this message translates to:
  /// **'Install {name}'**
  String install_named(String name);

  /// No description provided for @extension_installed.
  ///
  /// In en, this message translates to:
  /// **'{name} installed'**
  String extension_installed(String name);

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @missing_sources_unoffered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title has a source that none of your repositories offers. It is under “Titles without a source”.} other{{count} titles have a source that none of your repositories offers. They are under “Titles without a source”.}}'**
  String missing_sources_unoffered(int count);

  /// No description provided for @restored_one.
  ///
  /// In en, this message translates to:
  /// **'{first}.'**
  String restored_one(Object first);

  /// No description provided for @restored_two.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}.'**
  String restored_two(Object first, Object second);

  /// No description provided for @restored_three.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {third}.'**
  String restored_three(Object first, Object second, Object third);

  /// No description provided for @sources_need_repository.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title needs its source. Add the repository it comes from.} other{{count} titles need their sources. Add the repositories they come from.}}'**
  String sources_need_repository(num count);

  /// No description provided for @missing_sources_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source is missing.} other{{count} sources are missing.}}'**
  String missing_sources_count(int count);

  /// No description provided for @missing_sources_waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title doesn\'t open yet.} other{{count} titles don\'t open yet.}}'**
  String missing_sources_waiting(int count);

  /// No description provided for @creator_search_all.
  ///
  /// In en, this message translates to:
  /// **'Search all sources'**
  String get creator_search_all;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @filter_languages.
  ///
  /// In en, this message translates to:
  /// **'Filter languages'**
  String get filter_languages;

  /// No description provided for @own_files.
  ///
  /// In en, this message translates to:
  /// **'Own files'**
  String get own_files;

  /// No description provided for @sources_on_device.
  ///
  /// In en, this message translates to:
  /// **'On this {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}'**
  String sources_on_device(String device);

  /// No description provided for @shelf_this_season.
  ///
  /// In en, this message translates to:
  /// **'This season'**
  String get shelf_this_season;

  /// No description provided for @source_advice_browser.
  ///
  /// In en, this message translates to:
  /// **'Open it in the web view, pass the check, then try again.'**
  String get source_advice_browser;

  /// No description provided for @site_check_title.
  ///
  /// In en, this message translates to:
  /// **'{site} wants to know you\'re human'**
  String site_check_title(String site);

  /// No description provided for @site_check_advice.
  ///
  /// In en, this message translates to:
  /// **'Pass its check once, then this page loads automatically.'**
  String get site_check_advice;

  /// No description provided for @site_check_open.
  ///
  /// In en, this message translates to:
  /// **'Open the check'**
  String get site_check_open;

  /// No description provided for @site_check_waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title waits for it} other{{count} titles wait for it}}'**
  String site_check_waiting(int count);

  /// No description provided for @source_advice_refused.
  ///
  /// In en, this message translates to:
  /// **'Open it in the web view: it may want a check or a sign-in.'**
  String get source_advice_refused;

  /// No description provided for @source_advice_busy.
  ///
  /// In en, this message translates to:
  /// **'Wait a few minutes, then try again.'**
  String get source_advice_busy;

  /// No description provided for @source_advice_page_missing.
  ///
  /// In en, this message translates to:
  /// **'Check the source\'s address in its settings, or update the extension.'**
  String get source_advice_page_missing;

  /// No description provided for @source_advice_site_not_found.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, and the source\'s address in its settings.'**
  String get source_advice_site_not_found;

  /// No description provided for @source_advice_no_connection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then try again.'**
  String get source_advice_no_connection;

  /// No description provided for @source_advice_site_down.
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get source_advice_site_down;

  /// No description provided for @source_advice_timed_out.
  ///
  /// In en, this message translates to:
  /// **'Try again, or open it in the web view to see whether the site is up.'**
  String get source_advice_timed_out;

  /// No description provided for @source_advice_extension.
  ///
  /// In en, this message translates to:
  /// **'Look for an update of the extension.'**
  String get source_advice_extension;

  /// No description provided for @source_scrambles_pages.
  ///
  /// In en, this message translates to:
  /// **'{name} scrambles its page images and needs a step this app does not run'**
  String source_scrambles_pages(String name);

  /// No description provided for @source_pages_not_pictures.
  ///
  /// In en, this message translates to:
  /// **'{name} returns pages this app cannot show yet ({kind, select, image{image data} zip{ZIP entry} other{text}})'**
  String source_pages_not_pictures(String name, String kind);

  /// No description provided for @extension_server_answered.
  ///
  /// In en, this message translates to:
  /// **'The extension server answered HTTP {status}'**
  String extension_server_answered(int status);

  /// No description provided for @extension_server_silent.
  ///
  /// In en, this message translates to:
  /// **'The extension server sent nothing (HTTP {status}). Check that it is running, under Settings > Browse > Extension server.'**
  String extension_server_silent(int status);

  /// No description provided for @extension_server_unreadable.
  ///
  /// In en, this message translates to:
  /// **'The extension server\'s answer could not be read (HTTP {status})'**
  String extension_server_unreadable(int status);

  /// No description provided for @episode_details.
  ///
  /// In en, this message translates to:
  /// **'Episode details'**
  String get episode_details;

  /// No description provided for @web_episode_info.
  ///
  /// In en, this message translates to:
  /// **'Episode titles and pictures from the web'**
  String get web_episode_info;

  /// No description provided for @web_episode_info_info.
  ///
  /// In en, this message translates to:
  /// **'Also release days, filler marks and scores. Sends the title\'s name to AniList and AniZip, and a Chinese one to Bangumi.'**
  String get web_episode_info_info;

  /// No description provided for @episode_airs.
  ///
  /// In en, this message translates to:
  /// **'Episode {number} airs {day}, {time}'**
  String episode_airs(int number, String day, String time);

  /// No description provided for @episode_airs_today.
  ///
  /// In en, this message translates to:
  /// **'Episode {number} airs today, {time}'**
  String episode_airs_today(int number, String time);

  /// No description provided for @episode_airs_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Episode {number} airs tomorrow, {time}'**
  String episode_airs_tomorrow(int number, String time);

  /// No description provided for @chapter_expected.
  ///
  /// In en, this message translates to:
  /// **'New chapter expected around {day}'**
  String chapter_expected(String day);

  /// No description provided for @chapter_expected_today.
  ///
  /// In en, this message translates to:
  /// **'New chapter expected today'**
  String get chapter_expected_today;

  /// No description provided for @chapter_expected_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'New chapter expected tomorrow'**
  String get chapter_expected_tomorrow;

  /// No description provided for @next_release.
  ///
  /// In en, this message translates to:
  /// **'Next release: {day}'**
  String next_release(String day);

  /// No description provided for @next_release_today.
  ///
  /// In en, this message translates to:
  /// **'Next release: today'**
  String get next_release_today;

  /// No description provided for @next_release_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next release: tomorrow'**
  String get next_release_tomorrow;

  /// No description provided for @episode_expected.
  ///
  /// In en, this message translates to:
  /// **'New episode expected around {day}'**
  String episode_expected(String day);

  /// No description provided for @episode_expected_today.
  ///
  /// In en, this message translates to:
  /// **'New episode expected today'**
  String get episode_expected_today;

  /// No description provided for @episode_expected_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'New episode expected tomorrow'**
  String get episode_expected_tomorrow;

  /// No description provided for @blur_unwatched_pictures.
  ///
  /// In en, this message translates to:
  /// **'Blur pictures of unwatched episodes'**
  String get blur_unwatched_pictures;

  /// No description provided for @blur_unwatched_pictures_info.
  ///
  /// In en, this message translates to:
  /// **'The next one stays clear'**
  String get blur_unwatched_pictures_info;

  /// No description provided for @stall_title.
  ///
  /// In en, this message translates to:
  /// **'This is taking a while'**
  String get stall_title;

  /// No description provided for @no_internet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get no_internet;

  /// No description provided for @lock_stream_ended.
  ///
  /// In en, this message translates to:
  /// **'The stream ended'**
  String get lock_stream_ended;

  /// No description provided for @lock_file_gone.
  ///
  /// In en, this message translates to:
  /// **'The file is gone'**
  String get lock_file_gone;

  /// No description provided for @lock_sound_taken.
  ///
  /// In en, this message translates to:
  /// **'Another app took the sound'**
  String get lock_sound_taken;

  /// No description provided for @try_server.
  ///
  /// In en, this message translates to:
  /// **'Try {server}'**
  String try_server(String server);

  /// No description provided for @keep_waiting.
  ///
  /// In en, this message translates to:
  /// **'Keep waiting'**
  String get keep_waiting;

  /// No description provided for @load_again.
  ///
  /// In en, this message translates to:
  /// **'Load again'**
  String get load_again;

  /// No description provided for @reader_translate_page.
  ///
  /// In en, this message translates to:
  /// **'Translate the page'**
  String get reader_translate_page;

  /// No description provided for @reader_show_original.
  ///
  /// In en, this message translates to:
  /// **'Show the original'**
  String get reader_show_original;

  /// No description provided for @reader_translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get reader_translating;

  /// No description provided for @reader_reading_page.
  ///
  /// In en, this message translates to:
  /// **'Reading the page'**
  String get reader_reading_page;

  /// No description provided for @reader_words_unread.
  ///
  /// In en, this message translates to:
  /// **'{name} couldn\'t read the page.'**
  String reader_words_unread(String name);

  /// No description provided for @reader_load_page_again.
  ///
  /// In en, this message translates to:
  /// **'Load this page again'**
  String get reader_load_page_again;

  /// No description provided for @reader_load_again_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page again.'**
  String get reader_load_again_failed;

  /// No description provided for @reader_go_to_page.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get reader_go_to_page;

  /// No description provided for @torrent_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the torrent'**
  String get torrent_waiting;

  /// No description provided for @torrent_peers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No peers yet} =1{1 peer} other{{n} peers}}'**
  String torrent_peers(int n);

  /// No description provided for @torrent_downloaded.
  ///
  /// In en, this message translates to:
  /// **'{percent}% downloaded'**
  String torrent_downloaded(int percent);

  /// No description provided for @torrent_no_peers.
  ///
  /// In en, this message translates to:
  /// **'No peers answered for this torrent'**
  String get torrent_no_peers;

  /// No description provided for @scrub_pictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures while scrubbing'**
  String get scrub_pictures;

  /// No description provided for @scrub_pictures_info.
  ///
  /// In en, this message translates to:
  /// **'Shows the frame you drag to on the timeline; loads a little more of a stream'**
  String get scrub_pictures_info;

  /// No description provided for @skip_stream_ads.
  ///
  /// In en, this message translates to:
  /// **'Skip ads in streams'**
  String get skip_stream_ads;

  /// No description provided for @skip_stream_ads_info.
  ///
  /// In en, this message translates to:
  /// **'Leaves out ads spliced into a video, when playing and downloading'**
  String get skip_stream_ads_info;

  /// No description provided for @subtitle_key_refused.
  ///
  /// In en, this message translates to:
  /// **'{source}: key refused'**
  String subtitle_key_refused(String source);

  /// No description provided for @subtitle_limit_reached.
  ///
  /// In en, this message translates to:
  /// **'{source}: limit reached'**
  String subtitle_limit_reached(String source);

  /// No description provided for @subtitle_no_answer.
  ///
  /// In en, this message translates to:
  /// **'{source}: no answer'**
  String subtitle_no_answer(String source);

  /// No description provided for @subtitle_unreachable.
  ///
  /// In en, this message translates to:
  /// **'{source}: can\'t be reached'**
  String subtitle_unreachable(String source);

  /// No description provided for @subtitle_refused.
  ///
  /// In en, this message translates to:
  /// **'{source}: refused'**
  String subtitle_refused(String source);

  /// No description provided for @subtitle_broken.
  ///
  /// In en, this message translates to:
  /// **'Could not open'**
  String get subtitle_broken;

  /// No description provided for @subtitle_fragment.
  ///
  /// In en, this message translates to:
  /// **'Only a few lines'**
  String get subtitle_fragment;

  /// No description provided for @subtitle_other_language.
  ///
  /// In en, this message translates to:
  /// **'In another language'**
  String get subtitle_other_language;

  /// No description provided for @subtitle_loaded.
  ///
  /// In en, this message translates to:
  /// **'Subtitle loaded: {source}'**
  String subtitle_loaded(String source);

  /// No description provided for @cast.
  ///
  /// In en, this message translates to:
  /// **'Cast to a TV'**
  String get cast;

  /// No description provided for @cast_searching.
  ///
  /// In en, this message translates to:
  /// **'Looking for TVs…'**
  String get cast_searching;

  /// No description provided for @cast_none_found.
  ///
  /// In en, this message translates to:
  /// **'No Chromecast or Google TV found. The TV has to be on the same Wi-Fi network.'**
  String get cast_none_found;

  /// No description provided for @cast_local_network.
  ///
  /// In en, this message translates to:
  /// **'Tabiyomi also needs Local Network to be on, in Settings.'**
  String get cast_local_network;

  /// No description provided for @cast_airplay.
  ///
  /// In en, this message translates to:
  /// **'AirPlay'**
  String get cast_airplay;

  /// No description provided for @cast_airplay_hint.
  ///
  /// In en, this message translates to:
  /// **'Choose an Apple TV or AirPlay TV'**
  String get cast_airplay_hint;

  /// No description provided for @cast_airplay_play.
  ///
  /// In en, this message translates to:
  /// **'Play the video on {device}'**
  String cast_airplay_play(String device);

  /// No description provided for @cast_connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {device}…'**
  String cast_connecting(String device);

  /// No description provided for @cast_reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to {device}…'**
  String cast_reconnecting(String device);

  /// No description provided for @cast_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading on {device}…'**
  String cast_loading(String device);

  /// No description provided for @cast_playing_on.
  ///
  /// In en, this message translates to:
  /// **'Playing on {device}'**
  String cast_playing_on(String device);

  /// No description provided for @cast_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop casting'**
  String get cast_stop;

  /// No description provided for @cast_volume.
  ///
  /// In en, this message translates to:
  /// **'TV volume'**
  String get cast_volume;

  /// No description provided for @cast_torrent.
  ///
  /// In en, this message translates to:
  /// **'Torrents can\'t play on a TV.'**
  String get cast_torrent;

  /// No description provided for @cast_separate_audio.
  ///
  /// In en, this message translates to:
  /// **'This sound is a separate file, which a TV can\'t play along. Choose the video\'s own sound to cast.'**
  String get cast_separate_audio;

  /// No description provided for @cast_format.
  ///
  /// In en, this message translates to:
  /// **'{device} can\'t play {format} video.'**
  String cast_format(String device, String format);

  /// No description provided for @cast_format_sound.
  ///
  /// In en, this message translates to:
  /// **'{device} can\'t play {format} sound.'**
  String cast_format_sound(String device, String format);

  /// No description provided for @cast_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to {device}'**
  String cast_unreachable(String device);

  /// No description provided for @cast_unplayable.
  ///
  /// In en, this message translates to:
  /// **'{device} couldn\'t play this video'**
  String cast_unplayable(String device);

  /// No description provided for @cast_lost.
  ///
  /// In en, this message translates to:
  /// **'Lost the connection to {device}. It may still be playing.'**
  String cast_lost(String device);

  /// No description provided for @cast_ended.
  ///
  /// In en, this message translates to:
  /// **'Casting to {device} ended'**
  String cast_ended(String device);

  /// No description provided for @cast_sound_only.
  ///
  /// In en, this message translates to:
  /// **'{device} only plays sound'**
  String cast_sound_only(String device);

  /// No description provided for @cast_no_network.
  ///
  /// In en, this message translates to:
  /// **'Connect to a Wi-Fi network to cast'**
  String get cast_no_network;

  /// No description provided for @backup_copy_to_sync.
  ///
  /// In en, this message translates to:
  /// **'Copy automatic backups to the sync computer'**
  String get backup_copy_to_sync;

  /// No description provided for @backup_copy_never.
  ///
  /// In en, this message translates to:
  /// **'No backup copied yet'**
  String get backup_copy_never;

  /// No description provided for @backup_copy_last.
  ///
  /// In en, this message translates to:
  /// **'Last copy: {when} · {size}'**
  String backup_copy_last(String when, String size);

  /// No description provided for @backup_copy_too_large.
  ///
  /// In en, this message translates to:
  /// **'The last backup was too large for the sync computer (limit {size})'**
  String backup_copy_too_large(String size);

  /// No description provided for @backup_copy_update_host.
  ///
  /// In en, this message translates to:
  /// **'Update the sync computer to keep backups there'**
  String get backup_copy_update_host;

  /// No description provided for @backup_copy_needs_auto.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups are off'**
  String get backup_copy_needs_auto;

  /// No description provided for @settings_needs_sync_computer.
  ///
  /// In en, this message translates to:
  /// **'Shown when paired with a sync computer'**
  String get settings_needs_sync_computer;

  /// No description provided for @settings_needs_paired.
  ///
  /// In en, this message translates to:
  /// **'Shown once this device is paired'**
  String get settings_needs_paired;

  /// No description provided for @sync_backups_title.
  ///
  /// In en, this message translates to:
  /// **'On your sync computer'**
  String get sync_backups_title;

  /// No description provided for @sync_backups_loading.
  ///
  /// In en, this message translates to:
  /// **'Looking for backups…'**
  String get sync_backups_loading;

  /// No description provided for @sync_backups_none.
  ///
  /// In en, this message translates to:
  /// **'No backups there yet'**
  String get sync_backups_none;

  /// No description provided for @sync_backups_unreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the sync computer'**
  String get sync_backups_unreachable;

  /// No description provided for @sync_backups_this_device.
  ///
  /// In en, this message translates to:
  /// **'{name} (this device)'**
  String sync_backups_this_device(String name);

  /// No description provided for @sync_backups_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the backup'**
  String get sync_backups_downloading;

  /// No description provided for @sync_backups_download_progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String sync_backups_download_progress(String done, String total);

  /// No description provided for @sync_backups_download_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the backup: {error}'**
  String sync_backups_download_failed(String error);

  /// No description provided for @sync_backups_gone.
  ///
  /// In en, this message translates to:
  /// **'That backup is no longer on the sync computer'**
  String get sync_backups_gone;

  /// No description provided for @device_sync_backups_section.
  ///
  /// In en, this message translates to:
  /// **'Backups kept here'**
  String get device_sync_backups_section;

  /// No description provided for @device_sync_backups_info.
  ///
  /// In en, this message translates to:
  /// **'Paired devices copy their newest automatic backup here. The last five of each device are kept.'**
  String get device_sync_backups_info;

  /// No description provided for @device_sync_backup_delete_title.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup?'**
  String get device_sync_backup_delete_title;

  /// No description provided for @device_sync_backup_delete_message.
  ///
  /// In en, this message translates to:
  /// **'The copy of {name}\'s backup ({when}) is removed from this {device, select, iphone{iPhone} ipad{iPad} computer{computer} other{device}}.'**
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  );

  /// No description provided for @notify_new_chapters.
  ///
  /// In en, this message translates to:
  /// **'Notify about new chapters'**
  String get notify_new_chapters;

  /// No description provided for @notify_new_chapters_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Checks a few times a day, when {system} allows, and sends one quiet notification for new chapters and episodes.'**
  String notify_new_chapters_subtitle(String system);

  /// No description provided for @notify_new_chapters_refused.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Tabiyomi. Allow them in {system} Settings, under Tabiyomi.'**
  String notify_new_chapters_refused(String system);

  /// No description provided for @notify_new_chapters_no_refresh.
  ///
  /// In en, this message translates to:
  /// **'Background App Refresh is off in iOS Settings, so nothing is looked for while the app is closed.'**
  String get notify_new_chapters_no_refresh;

  /// No description provided for @notify_new_chapters_restricted.
  ///
  /// In en, this message translates to:
  /// **'Android limits Tabiyomi\'s battery use, so nothing is looked for while the app is closed.'**
  String get notify_new_chapters_restricted;

  /// No description provided for @open_settings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get open_settings;

  /// No description provided for @turn_on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turn_on;

  /// No description provided for @not_now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get not_now;

  /// No description provided for @new_chapters_title.
  ///
  /// In en, this message translates to:
  /// **'New chapters'**
  String get new_chapters_title;

  /// No description provided for @new_episodes_title.
  ///
  /// In en, this message translates to:
  /// **'New episodes'**
  String get new_episodes_title;

  /// No description provided for @new_chapters_and_episodes_title.
  ///
  /// In en, this message translates to:
  /// **'New chapters and episodes'**
  String get new_chapters_and_episodes_title;

  /// No description provided for @new_in_n_titles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 title} other{In {count} titles}}'**
  String new_in_n_titles(int count);

  /// No description provided for @mute_title_notifications.
  ///
  /// In en, this message translates to:
  /// **'Turn off notifications for this title'**
  String get mute_title_notifications;

  /// No description provided for @unmute_title_notifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications for this title'**
  String get unmute_title_notifications;

  /// No description provided for @tv_hidden_categories.
  ///
  /// In en, this message translates to:
  /// **'Every title sits in a hidden category.\nHold OK on “{all}” to unhide one.'**
  String tv_hidden_categories(String all);

  /// No description provided for @tv_no_match.
  ///
  /// In en, this message translates to:
  /// **'No matching anime'**
  String get tv_no_match;

  /// No description provided for @tv_no_match_in.
  ///
  /// In en, this message translates to:
  /// **'No matching anime in “{category}”'**
  String tv_no_match_in(String category);

  /// No description provided for @tv_filters_match_none.
  ///
  /// In en, this message translates to:
  /// **'No anime matches the current filters.\nChange them from the button beside search.'**
  String get tv_filters_match_none;

  /// No description provided for @recently_added.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get recently_added;

  /// No description provided for @tv_category_empty.
  ///
  /// In en, this message translates to:
  /// **'No anime in this category yet.\nAdd titles to it from a title’s detail page.'**
  String get tv_category_empty;

  /// No description provided for @tv_resume_at.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String tv_resume_at(String time);

  /// No description provided for @tv_new_count.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String tv_new_count(int count);

  /// No description provided for @decoder_auto_hardware.
  ///
  /// In en, this message translates to:
  /// **'Auto (hardware)'**
  String get decoder_auto_hardware;

  /// No description provided for @decoder_software.
  ///
  /// In en, this message translates to:
  /// **'Software (no hardware)'**
  String get decoder_software;

  /// No description provided for @source_has_episode.
  ///
  /// In en, this message translates to:
  /// **'Has episode {number}'**
  String source_has_episode(String number);

  /// No description provided for @source_not_there.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get source_not_there;

  /// No description provided for @source_no_answer.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t answer'**
  String get source_no_answer;

  /// No description provided for @source_playing_now.
  ///
  /// In en, this message translates to:
  /// **'Playing now'**
  String get source_playing_now;

  /// No description provided for @back_to_source.
  ///
  /// In en, this message translates to:
  /// **'Back to {source}'**
  String back_to_source(String source);

  /// No description provided for @no_other_source_installed.
  ///
  /// In en, this message translates to:
  /// **'No other source is installed'**
  String get no_other_source_installed;

  /// No description provided for @auto_server.
  ///
  /// In en, this message translates to:
  /// **'Switch servers automatically'**
  String get auto_server;

  /// No description provided for @auto_server_info.
  ///
  /// In en, this message translates to:
  /// **'After a failure or 20 seconds without a picture'**
  String get auto_server_info;

  /// No description provided for @player_trying_server.
  ///
  /// In en, this message translates to:
  /// **'Trying {server}'**
  String player_trying_server(String server);

  /// No description provided for @stream_stats.
  ///
  /// In en, this message translates to:
  /// **'Stream info'**
  String get stream_stats;

  /// No description provided for @stream_stats_info.
  ///
  /// In en, this message translates to:
  /// **'Size, codec, speed and dropped frames over the video'**
  String get stream_stats_info;

  /// No description provided for @stats_ahead.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s ahead'**
  String stats_ahead(int seconds);

  /// No description provided for @stats_dropped.
  ///
  /// In en, this message translates to:
  /// **'{count} dropped'**
  String stats_dropped(int count);

  /// No description provided for @mobile_data_quality.
  ///
  /// In en, this message translates to:
  /// **'Highest quality on mobile data'**
  String get mobile_data_quality;

  /// No description provided for @mobile_data_as_given.
  ///
  /// In en, this message translates to:
  /// **'Same as the source'**
  String get mobile_data_as_given;

  /// No description provided for @frame_back.
  ///
  /// In en, this message translates to:
  /// **'Previous frame'**
  String get frame_back;

  /// No description provided for @frame_forward.
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get frame_forward;

  /// No description provided for @skip_mark_start.
  ///
  /// In en, this message translates to:
  /// **'Starts here'**
  String get skip_mark_start;

  /// No description provided for @skip_mark_end.
  ///
  /// In en, this message translates to:
  /// **'Ends here'**
  String get skip_mark_end;

  /// No description provided for @skip_mark_at.
  ///
  /// In en, this message translates to:
  /// **'Now at {time}'**
  String skip_mark_at(String time);

  /// No description provided for @skip_left_after.
  ///
  /// In en, this message translates to:
  /// **'Video left after the ending'**
  String get skip_left_after;

  /// No description provided for @frame.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get frame;

  /// No description provided for @unread_only.
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get unread_only;

  /// No description provided for @updates_removed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed from Updates} other{{count} removed from Updates}}'**
  String updates_removed(int count);

  /// No description provided for @not_checked_yet.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get not_checked_yet;

  /// No description provided for @checked_just_now.
  ///
  /// In en, this message translates to:
  /// **'Checked just now'**
  String get checked_just_now;

  /// No description provided for @checked_when.
  ///
  /// In en, this message translates to:
  /// **'Checked {when}'**
  String checked_when(String when);

  /// No description provided for @checked_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Checked yesterday'**
  String get checked_yesterday;

  /// No description provided for @n_failed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String n_failed(int count);

  /// No description provided for @check_now.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get check_now;

  /// No description provided for @new_chapters_offer_line.
  ///
  /// In en, this message translates to:
  /// **'Get notified about new {kind, select, anime{episodes} other{chapters}}'**
  String new_chapters_offer_line(String kind);

  /// No description provided for @install_the_source.
  ///
  /// In en, this message translates to:
  /// **'Install the source'**
  String get install_the_source;

  /// No description provided for @change_source.
  ///
  /// In en, this message translates to:
  /// **'Change source'**
  String get change_source;

  /// No description provided for @source_not_installed.
  ///
  /// In en, this message translates to:
  /// **'The source isn\'t installed'**
  String get source_not_installed;

  /// No description provided for @show_original.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get show_original;

  /// No description provided for @shown_of_all.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {count}'**
  String shown_of_all(int shown, int count);

  /// No description provided for @description_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the description'**
  String get description_not_loaded;

  /// No description provided for @retry_n_sources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Retry 1 source} other{Retry {count} sources}}'**
  String retry_n_sources(int count);

  /// No description provided for @source_not_installed_named.
  ///
  /// In en, this message translates to:
  /// **'{source} isn\'t installed'**
  String source_not_installed_named(String source);

  /// No description provided for @no_downloads_hint.
  ///
  /// In en, this message translates to:
  /// **'What you download to read or watch offline shows up here.'**
  String get no_downloads_hint;

  /// No description provided for @delete_watched_downloads.
  ///
  /// In en, this message translates to:
  /// **'Delete what is watched'**
  String get delete_watched_downloads;

  /// No description provided for @delete_read_only_downloads.
  ///
  /// In en, this message translates to:
  /// **'Delete what is read'**
  String get delete_read_only_downloads;

  /// No description provided for @done_of_total.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String done_of_total(String done, String total);

  /// No description provided for @per_second.
  ///
  /// In en, this message translates to:
  /// **'{size}/s'**
  String per_second(String size);

  /// No description provided for @not_set_up.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get not_set_up;

  /// No description provided for @not_synced_yet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get not_synced_yet;

  /// No description provided for @synced_with.
  ///
  /// In en, this message translates to:
  /// **'{time} with {host}'**
  String synced_with(String time, String host);

  /// No description provided for @n_left.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String n_left(int count);

  /// No description provided for @n_today.
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String n_today(int count);

  /// No description provided for @titles_tile.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get titles_tile;

  /// No description provided for @remove_from_continue.
  ///
  /// In en, this message translates to:
  /// **'Remove from Continue'**
  String get remove_from_continue;

  /// No description provided for @removed_from_continue.
  ///
  /// In en, this message translates to:
  /// **'Removed from Continue'**
  String get removed_from_continue;

  /// No description provided for @title_page.
  ///
  /// In en, this message translates to:
  /// **'Title page'**
  String get title_page;

  /// No description provided for @remove_n_titles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove 1 title} other{Remove {count} titles}}'**
  String remove_n_titles(int count);

  /// No description provided for @search_all_kind_sources.
  ///
  /// In en, this message translates to:
  /// **'Search all sources · {kind}'**
  String search_all_kind_sources(String kind);

  /// No description provided for @search_extensions.
  ///
  /// In en, this message translates to:
  /// **'Search extensions'**
  String get search_extensions;

  /// No description provided for @reset_filters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get reset_filters;

  /// No description provided for @pages_left_short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page left} other{{count} pages left}}'**
  String pages_left_short(int count);

  /// No description provided for @book_bilingual.
  ///
  /// In en, this message translates to:
  /// **'Bilingual'**
  String get book_bilingual;

  /// No description provided for @speech_rules_none.
  ///
  /// In en, this message translates to:
  /// **'No rules yet'**
  String get speech_rules_none;

  /// No description provided for @not_on_this_device.
  ///
  /// In en, this message translates to:
  /// **'Not on this device'**
  String get not_on_this_device;

  /// No description provided for @folder_not_set_up_advice.
  ///
  /// In en, this message translates to:
  /// **'The folder “{folder}” isn\'t set up here. Add the folder this is in, and it opens.'**
  String folder_not_set_up_advice(String folder);

  /// No description provided for @cannot_open_title.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this'**
  String get cannot_open_title;

  /// No description provided for @book_cannot_open_title.
  ///
  /// In en, this message translates to:
  /// **'This book can\'t be opened'**
  String get book_cannot_open_title;

  /// No description provided for @book_tab_look.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get book_tab_look;

  /// No description provided for @book_tab_words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get book_tab_words;

  /// No description provided for @book_by_day.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get book_by_day;

  /// No description provided for @book_at_night.
  ///
  /// In en, this message translates to:
  /// **'At night'**
  String get book_at_night;

  /// No description provided for @book_all_books.
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get book_all_books;

  /// No description provided for @book_this_book.
  ///
  /// In en, this message translates to:
  /// **'This book'**
  String get book_this_book;

  /// No description provided for @book_own_look.
  ///
  /// In en, this message translates to:
  /// **'This book has its own look'**
  String get book_own_look;

  /// No description provided for @book_use_all_books.
  ///
  /// In en, this message translates to:
  /// **'Use the look of all books'**
  String get book_use_all_books;

  /// No description provided for @book_font_add.
  ///
  /// In en, this message translates to:
  /// **'Add a font'**
  String get book_font_add;

  /// No description provided for @book_font_not_one.
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t a font'**
  String get book_font_not_one;

  /// No description provided for @book_font_remove_msg.
  ///
  /// In en, this message translates to:
  /// **'Remove this font from the app? The file you added it from stays.'**
  String get book_font_remove_msg;

  /// No description provided for @book_is_finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get book_is_finished;

  /// No description provided for @books_finished.
  ///
  /// In en, this message translates to:
  /// **'Books finished'**
  String get books_finished;

  /// No description provided for @book_mark_finished.
  ///
  /// In en, this message translates to:
  /// **'Mark as finished'**
  String get book_mark_finished;

  /// No description provided for @book_mark_not_finished.
  ///
  /// In en, this message translates to:
  /// **'Mark as not finished'**
  String get book_mark_not_finished;

  /// No description provided for @book_marked_finished.
  ///
  /// In en, this message translates to:
  /// **'Marked as finished'**
  String get book_marked_finished;

  /// No description provided for @book_marked_not_finished.
  ///
  /// In en, this message translates to:
  /// **'Marked as not finished'**
  String get book_marked_not_finished;

  /// No description provided for @book_search_again.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get book_search_again;

  /// No description provided for @book_search_not_downloaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter isn\'t downloaded} other{{count} chapters aren\'t downloaded}}'**
  String book_search_not_downloaded(int count);

  /// No description provided for @book_chapters_not_loaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter didn\'t load} other{{count} chapters didn\'t load}}'**
  String book_chapters_not_loaded(int count);

  /// No description provided for @books_too.
  ///
  /// In en, this message translates to:
  /// **'Books too'**
  String get books_too;

  /// No description provided for @books_wifi_only.
  ///
  /// In en, this message translates to:
  /// **'Books only on Wi-Fi'**
  String get books_wifi_only;

  /// No description provided for @books_too_summary.
  ///
  /// In en, this message translates to:
  /// **'The files of your local books (EPUB and text)'**
  String get books_too_summary;

  /// No description provided for @books_in_storage.
  ///
  /// In en, this message translates to:
  /// **'{count} files · {size}; other devices fetch one when it is opened'**
  String books_in_storage(int count, String size);

  /// No description provided for @books_title.
  ///
  /// In en, this message translates to:
  /// **'Books in your storage'**
  String get books_title;

  /// No description provided for @books_none.
  ///
  /// In en, this message translates to:
  /// **'No books in your storage'**
  String get books_none;

  /// No description provided for @books_fetch_all.
  ///
  /// In en, this message translates to:
  /// **'Fetch all ({count})'**
  String books_fetch_all(int count);

  /// No description provided for @books_fetch.
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get books_fetch;

  /// No description provided for @books_fetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching {done} of {total}'**
  String books_fetching(int done, int total);

  /// No description provided for @books_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove from storage'**
  String get books_remove;

  /// No description provided for @books_remove_message.
  ///
  /// In en, this message translates to:
  /// **'It is removed from your storage. Files on your devices stay.'**
  String get books_remove_message;

  /// No description provided for @books_keep_title.
  ///
  /// In en, this message translates to:
  /// **'Also in your storage'**
  String get books_keep_title;

  /// No description provided for @books_keep_message.
  ///
  /// In en, this message translates to:
  /// **'“{name}” stays in your storage. Remove it there too?'**
  String books_keep_message(String name);

  /// No description provided for @books_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep it there'**
  String get books_keep;

  /// No description provided for @books_not_in_library.
  ///
  /// In en, this message translates to:
  /// **'Not in your library'**
  String get books_not_in_library;

  /// No description provided for @book_in_storage_badge.
  ///
  /// In en, this message translates to:
  /// **'In your storage'**
  String get book_in_storage_badge;

  /// No description provided for @book_in_storage.
  ///
  /// In en, this message translates to:
  /// **'Not on this device. Opening it fetches it from your storage.'**
  String get book_in_storage;

  /// No description provided for @drive_summary.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get drive_summary;

  /// No description provided for @drive_sign_in_again.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get drive_sign_in_again;

  /// No description provided for @drive_signed_out.
  ///
  /// In en, this message translates to:
  /// **'Google no longer accepts this sign-in. Sign in again.'**
  String get drive_signed_out;

  /// No description provided for @drive_busy.
  ///
  /// In en, this message translates to:
  /// **'Google asks to slow down. Try again in a while.'**
  String get drive_busy;

  /// No description provided for @drive_not_signed_in.
  ///
  /// In en, this message translates to:
  /// **'The sign-in did not finish'**
  String get drive_not_signed_in;

  /// No description provided for @drive_waiting.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in in your browser, then come back.'**
  String get drive_waiting;

  /// No description provided for @drive_done_page.
  ///
  /// In en, this message translates to:
  /// **'Signed in. You can close this page.'**
  String get drive_done_page;

  /// No description provided for @place_on_device.
  ///
  /// In en, this message translates to:
  /// **'{place} on your {device}'**
  String place_on_device(String place, String device);

  /// No description provided for @place_on_other.
  ///
  /// In en, this message translates to:
  /// **'{place} on your other device'**
  String place_on_other(String place);

  /// No description provided for @place_go.
  ///
  /// In en, this message translates to:
  /// **'Go there'**
  String get place_go;

  /// No description provided for @place_back.
  ///
  /// In en, this message translates to:
  /// **'Back to {place}'**
  String place_back(String place);

  /// No description provided for @books_count.
  ///
  /// In en, this message translates to:
  /// **'{count} files · {size}'**
  String books_count(int count, String size);

  /// No description provided for @book_dictionary_ja.
  ///
  /// In en, this message translates to:
  /// **'Dictionary for Japanese'**
  String get book_dictionary_ja;

  /// No description provided for @dictionary_other_languages.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get dictionary_other_languages;

  /// No description provided for @dictionary_own_about.
  ///
  /// In en, this message translates to:
  /// **'Your own · offline · {size}'**
  String dictionary_own_about(String size);

  /// No description provided for @dictionary_own_ranks.
  ///
  /// In en, this message translates to:
  /// **'Your own · how common words are · {size}'**
  String dictionary_own_ranks(String size);

  /// No description provided for @dictionary_add.
  ///
  /// In en, this message translates to:
  /// **'Add a dictionary'**
  String get dictionary_add;

  /// No description provided for @dictionary_add_about.
  ///
  /// In en, this message translates to:
  /// **'A Yomitan file (.zip)'**
  String get dictionary_add_about;

  /// No description provided for @dictionary_adding.
  ///
  /// In en, this message translates to:
  /// **'Adding… {percent}%'**
  String dictionary_adding(int percent);

  /// No description provided for @dictionary_added.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String dictionary_added(String name);

  /// No description provided for @dictionary_removed.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String dictionary_removed(String name);

  /// No description provided for @dictionary_not_zip.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a .zip file.'**
  String get dictionary_not_zip;

  /// No description provided for @dictionary_no_index.
  ///
  /// In en, this message translates to:
  /// **'Not a Yomitan dictionary: it has no index.json.'**
  String get dictionary_no_index;

  /// No description provided for @dictionary_format.
  ///
  /// In en, this message translates to:
  /// **'This Yomitan format isn\'t supported.'**
  String get dictionary_format;

  /// No description provided for @dictionary_empty.
  ///
  /// In en, this message translates to:
  /// **'This dictionary has no words or frequencies.'**
  String get dictionary_empty;

  /// No description provided for @dictionary_broken.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged.'**
  String get dictionary_broken;

  /// No description provided for @dictionary_not_added.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the dictionary.'**
  String get dictionary_not_added;

  /// No description provided for @dictionary_anki_deck.
  ///
  /// In en, this message translates to:
  /// **'Anki deck'**
  String get dictionary_anki_deck;

  /// No description provided for @dictionary_ranks.
  ///
  /// In en, this message translates to:
  /// **'How common a word is'**
  String get dictionary_ranks;

  /// No description provided for @lookup_top_words.
  ///
  /// In en, this message translates to:
  /// **'Top {count}'**
  String lookup_top_words(String count);

  /// No description provided for @dictionary_look_up.
  ///
  /// In en, this message translates to:
  /// **'Look up a word'**
  String get dictionary_look_up;

  /// No description provided for @dictionary_recent.
  ///
  /// In en, this message translates to:
  /// **'Looked up lately'**
  String get dictionary_recent;

  /// No description provided for @dictionary_recent_none.
  ///
  /// In en, this message translates to:
  /// **'Words you look up show here'**
  String get dictionary_recent_none;

  /// No description provided for @dictionary_cleared.
  ///
  /// In en, this message translates to:
  /// **'List cleared'**
  String get dictionary_cleared;

  /// No description provided for @download_limits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get download_limits;

  /// No description provided for @download_room.
  ///
  /// In en, this message translates to:
  /// **'Room for downloads'**
  String get download_room;

  /// No description provided for @download_room_desc.
  ///
  /// In en, this message translates to:
  /// **'Automatic downloads stop at this size'**
  String get download_room_desc;

  /// No description provided for @download_hours_only.
  ///
  /// In en, this message translates to:
  /// **'Only at certain hours'**
  String get download_hours_only;

  /// No description provided for @download_hours_only_desc.
  ///
  /// In en, this message translates to:
  /// **'Automatic downloads wait for these hours; what you start yourself begins at once'**
  String get download_hours_only_desc;

  /// No description provided for @download_hours_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get download_hours_from;

  /// No description provided for @download_hours_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get download_hours_to;

  /// No description provided for @waiting_for_room.
  ///
  /// In en, this message translates to:
  /// **'Waiting for room'**
  String get waiting_for_room;

  /// No description provided for @waiting_until.
  ///
  /// In en, this message translates to:
  /// **'Waiting until {time}'**
  String waiting_until(String time);

  /// No description provided for @download_room_full.
  ///
  /// In en, this message translates to:
  /// **'Downloads are at their limit'**
  String get download_room_full;

  /// No description provided for @download_room_full_ask.
  ///
  /// In en, this message translates to:
  /// **'They take {size} or more. Download all the same?'**
  String download_room_full_ask(String size);

  /// No description provided for @download_room_reached.
  ///
  /// In en, this message translates to:
  /// **'Downloads have reached {size}. {count, plural, =1{1 is waiting} other{{count} are waiting}} for room.'**
  String download_room_reached(String size, int count);

  /// No description provided for @download_hours_waiting.
  ///
  /// In en, this message translates to:
  /// **'Automatic downloads run from {from} to {to}. {count, plural, =1{1 is waiting} other{{count} are waiting}}.'**
  String download_hours_waiting(String from, String to, int count);

  /// No description provided for @download_room_raise.
  ///
  /// In en, this message translates to:
  /// **'Raise the limit'**
  String get download_room_raise;

  /// No description provided for @download_now.
  ///
  /// In en, this message translates to:
  /// **'Download now'**
  String get download_now;

  /// No description provided for @tracker_volumes.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get tracker_volumes;

  /// No description provided for @bangumi_token.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get bangumi_token;

  /// No description provided for @bangumi_token_how.
  ///
  /// In en, this message translates to:
  /// **'Make an access token on Bangumi\'s page, copy it and paste it here. It expires after a year at most.'**
  String get bangumi_token_how;

  /// No description provided for @bangumi_token_open.
  ///
  /// In en, this message translates to:
  /// **'Open Bangumi\'s token page'**
  String get bangumi_token_open;

  /// No description provided for @bangumi_token_refused.
  ///
  /// In en, this message translates to:
  /// **'Bangumi didn\'t accept this token'**
  String get bangumi_token_refused;

  /// No description provided for @bangumi_token_runs_out.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your Bangumi token expires today} =1{Your Bangumi token expires in 1 day} other{Your Bangumi token expires in {days} days}}'**
  String bangumi_token_runs_out(int days);

  /// No description provided for @bangumi_new_token.
  ///
  /// In en, this message translates to:
  /// **'New token'**
  String get bangumi_new_token;

  /// No description provided for @tracker_dropped_at.
  ///
  /// In en, this message translates to:
  /// **'Dropped at {number}'**
  String tracker_dropped_at(int number);

  /// No description provided for @tracker_counted_episode.
  ///
  /// In en, this message translates to:
  /// **'Episode {number} counted'**
  String tracker_counted_episode(int number);

  /// No description provided for @tracker_counted_chapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number} counted'**
  String tracker_counted_chapter(int number);

  /// No description provided for @tracker_nothing_to_count.
  ///
  /// In en, this message translates to:
  /// **'Already counted to the end'**
  String get tracker_nothing_to_count;

  /// No description provided for @danmaku_find.
  ///
  /// In en, this message translates to:
  /// **'Find danmaku'**
  String get danmaku_find;

  /// No description provided for @danmaku_other_sites.
  ///
  /// In en, this message translates to:
  /// **'Other sites'**
  String get danmaku_other_sites;

  /// No description provided for @danmaku_comments_count.
  ///
  /// In en, this message translates to:
  /// **'{count} comments'**
  String danmaku_comments_count(String count);

  /// No description provided for @danmaku_from_source.
  ///
  /// In en, this message translates to:
  /// **'From the source'**
  String get danmaku_from_source;

  /// No description provided for @danmaku_from_other_sites.
  ///
  /// In en, this message translates to:
  /// **'Danmaku from other sites'**
  String get danmaku_from_other_sites;

  /// No description provided for @danmaku_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get danmaku_searching;

  /// No description provided for @danmaku_not_there.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get danmaku_not_there;

  /// No description provided for @danmaku_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get danmaku_choose;

  /// No description provided for @danmaku_use_it.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get danmaku_use_it;

  /// No description provided for @danmaku_no_answer.
  ///
  /// In en, this message translates to:
  /// **'{site} did not answer'**
  String danmaku_no_answer(String site);

  /// No description provided for @danmaku_unsure_length.
  ///
  /// In en, this message translates to:
  /// **'{theirs} long, this video is {ours}'**
  String danmaku_unsure_length(String theirs, String ours);

  /// No description provided for @danmaku_unsure_season.
  ///
  /// In en, this message translates to:
  /// **'Not sure: may be another season'**
  String get danmaku_unsure_season;

  /// No description provided for @danmaku_unsure_name.
  ///
  /// In en, this message translates to:
  /// **'Not sure: found as {name}'**
  String danmaku_unsure_name(String name);

  /// No description provided for @danmaku_lacks_episode.
  ///
  /// In en, this message translates to:
  /// **'{show} is there, but not this episode'**
  String danmaku_lacks_episode(String show);

  /// No description provided for @danmaku_video_length.
  ///
  /// In en, this message translates to:
  /// **'This video is {length} long'**
  String danmaku_video_length(String length);

  /// No description provided for @danmaku_choose_show.
  ///
  /// In en, this message translates to:
  /// **'choose the show'**
  String get danmaku_choose_show;

  /// No description provided for @danmaku_choose_episode.
  ///
  /// In en, this message translates to:
  /// **'choose the episode'**
  String get danmaku_choose_episode;

  /// No description provided for @danmaku_choice_stays.
  ///
  /// In en, this message translates to:
  /// **'Your choice is kept for this show and used for the next episodes.'**
  String get danmaku_choice_stays;

  /// No description provided for @danmaku_search_again.
  ///
  /// In en, this message translates to:
  /// **'Search automatically again'**
  String get danmaku_search_again;

  /// No description provided for @next_in.
  ///
  /// In en, this message translates to:
  /// **'Next in {seconds} s'**
  String next_in(int seconds);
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
