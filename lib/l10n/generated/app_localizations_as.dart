// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Assamese (`as`).
class AppLocalizationsAs extends AppLocalizations {
  AppLocalizationsAs([String locale = 'as']) : super(locale);

  @override
  String get library => 'পুথিভঁৰাল';

  @override
  String get updates => 'আপডেট';

  @override
  String get history => 'ইতিহাস';

  @override
  String get browse => 'ব্ৰাউজ';

  @override
  String get more => 'অধিক';

  @override
  String get show_more => 'অধিক দেখুৱাওক';

  @override
  String get show_less => 'কম দেখুৱাওক';

  @override
  String get open_random_entry => 'যিকোনো শিৰোনাম খোলক';

  @override
  String get import => 'ইমপৰ্ট';

  @override
  String get open_video_files => 'ভিডিঅ’ ফাইল খোলক';

  @override
  String get filter => 'ফিল্টাৰ';

  @override
  String get ignore_filters => 'ফিল্টাৰসমূহ উপেক্ষা কৰক';

  @override
  String get downloaded => 'ডাউনলোড কৰা';

  @override
  String get unread => 'নপঢ়া';

  @override
  String get unwatched => 'নোচোৱা';

  @override
  String get started => 'আৰম্ভ কৰা';

  @override
  String get bookmarked => 'বুকমাৰ্ক কৰা';

  @override
  String get sort => 'শাৰী কৰক';

  @override
  String get alphabetically => 'বৰ্ণানুক্ৰমে';

  @override
  String get last_read => 'শেষত পঢ়া';

  @override
  String get last_watched => 'শেষত চোৱা';

  @override
  String get last_update_check => 'শেষ আপডেট পৰীক্ষা';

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
          'আপুনি পুথিভঁৰালৰ পৰা এই শিৰোনামৰ আটাইকেইটা ($countটা) $entryTypePlural মচিবলৈ ওলাইছে।',
      one:
          'আপুনি পুথিভঁৰালৰ পৰা এই শিৰোনামৰ একমাত্ৰ $entryTypeটো মচিবলৈ ওলাইছে।',
    );
    return '$_temp0\nইয়াৰ লগতে শিৰোনামটোও আপোনাৰ পুথিভঁৰালৰ পৰা আঁতৰি যাব।\n\nটোকা: আচল ফাইলবোৰ মচা নহ\'ব।';
  }

  @override
  String get chapter => 'অধ্যায়';

  @override
  String get episode => 'খণ্ড';

  @override
  String get unread_count => 'নপঢ়াৰ সংখ্যা';

  @override
  String get unwatched_count => 'নোচোৱাৰ সংখ্যা';

  @override
  String get latest_chapter => 'শেহতীয়া অধ্যায়';

  @override
  String get latest_episode => 'শেহতীয়া খণ্ড';

  @override
  String get date_added => 'যোগ কৰাৰ তাৰিখ';

  @override
  String get display => 'প্ৰদৰ্শন';

  @override
  String get display_mode => 'প্ৰদৰ্শন মোড';

  @override
  String get compact_grid => 'সংক্ষিপ্ত গ্ৰিড';

  @override
  String get compression_level => 'সংকোচনৰ স্তৰ';

  @override
  String compression_info(Object level) {
    return 'সংকোচন যিমানে বেছি হ’ব, বেকাপ ফাইলটোৱে সিমানেই কম ঠাই ল’ব, কিন্তু ই অধিক CPU ব্যৱহাৰ কৰিব। ডিফল্ট: $level';
  }

  @override
  String get comfortable_grid => 'আৰামদায়ক গ্ৰিড';

  @override
  String get cover_only_grid => 'মাত্ৰ কভাৰৰ গ্ৰিড';

  @override
  String get list => 'তালিকা';

  @override
  String get badges => 'বেজ';

  @override
  String get downloaded_chapters => 'ডাউনলোড কৰা অধ্যায়';

  @override
  String get downloaded_episodes => 'ডাউনলোড কৰা খণ্ডসমূহ';

  @override
  String get language => 'ভাষা';

  @override
  String get tabs => 'টেব';

  @override
  String get show_category_tabs => 'শ্ৰেণীৰ টেব দেখুৱাওক';

  @override
  String get show_numbers_of_items => 'বস্তুৰ সংখ্যা দেখুৱাওক';

  @override
  String get other => 'অন্যান্য';

  @override
  String get show_continue_reading_buttons =>
      'পঢ়া অব্যাহত ৰখাৰ বুটাম দেখুৱাওক';

  @override
  String get show_continue_watching_buttons =>
      'চোৱা অব্যাহত ৰাখক বুটাম দেখুৱাওক';

  @override
  String get empty_library => 'খালী পুথিভঁৰাল';

  @override
  String get search => 'সন্ধান';

  @override
  String get no_recent_updates => 'শেহতীয়া আপডেট নাই';

  @override
  String get remove_everything => 'সকলো আঁতৰাওক';

  @override
  String get read_again => 'পুনৰ পঢ়ক';

  @override
  String get watch_again => 'পুনৰ চাওক';

  @override
  String remove_history_msg(String tab) {
    return '$tab টেবৰ ইতিহাস আঁতৰাবনে? আন টেববোৰৰ ইতিহাস থাকিব।';
  }

  @override
  String remove_updates_msg(String tab) {
    return '$tab টেবৰ আপডেটবোৰ আঁতৰাবনে? আন টেববোৰৰ আপডেট থাকিব।';
  }

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get done => 'হ\'ল';

  @override
  String get cancel => 'বাতিল';

  @override
  String get remove => 'আঁতৰাওক';

  @override
  String get last_used => 'শেষবাৰ ব্যৱহৃত';

  @override
  String get pinned => 'পিন কৰা';

  @override
  String get sources => 'উৎস';

  @override
  String get install => 'ইনষ্টল';

  @override
  String get update => 'আপডেট';

  @override
  String update_named(String name) {
    return '$name আপডেট কৰক';
  }

  @override
  String get latest => 'শেহতীয়া';

  @override
  String get extensions => 'এক্সটেনশন';

  @override
  String get no_extension_repositories =>
      'এতিয়ালৈ কোনো এক্সটেনশন ৰিপজিটৰী নাই';

  @override
  String get add_repository => 'ৰিপজিটৰী যোগ কৰক';

  @override
  String get no_extensions_listed => 'দেখুৱাবলৈ কোনো এক্সটেনশন নাই';

  @override
  String get manage_repositories => 'ৰিপজিটৰী';

  @override
  String get migrate => 'উৎস সলনি কৰক';

  @override
  String get mass_migration_title => 'সকলোৰে উৎস সলনি কৰক';

  @override
  String get mass_migration_leave_title => 'উৎস সলনি বন্ধ কৰিবনে?';

  @override
  String get mass_migration_leave_msg =>
      'ইতিমধ্যে সলনি হোৱা শিৰোনাম তেনেকৈয়ে থাকিব; বাকীবোৰ যেনে আছে তেনে থাকিব।';

  @override
  String get mass_migration_preview_items => 'শিৰোনাম বাছক';

  @override
  String get mass_migration_destination_source => 'নতুন উৎস';

  @override
  String get mass_migration_no_library_items =>
      'আপোনাৰ পুথিভঁৰালত কোনো শিৰোনাম নাই';

  @override
  String get mass_migration_no_destination_sources =>
      'আন কোনো উৎস ইনষ্টল কৰা নাই।';

  @override
  String get mass_migration_installed => 'ইনষ্টল কৰা হৈছে';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা আইটেম',
      one: '$countটা আইটেম',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'নতুন উৎস বাছক';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source · $language ত মিল বিচাৰি থকা হৈছে';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'শিৰোনাম $current / $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'এতিয়ালৈকে মিলা আইটেম: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'মিলা নাই: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '$source ৰ বাবে অমিলবোৰ পৰ্যালোচনা কৰক';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'মিলা আইটেম পোৱা গৈছে: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'কোনো মিল নাই: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'সলনি কৰিবলৈ বাছনি কৰা: $count';
  }

  @override
  String get mass_migration_finish_review => 'পৰ্যালোচনা সমাপ্ত কৰক';

  @override
  String mass_migration_migrate_selected(int count) {
    return '$countটাৰ উৎস সলনি কৰক';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '$sourceলৈ সলনি হৈ আছে';
  }

  @override
  String get mass_migration_no_items_selected => 'কোনো শিৰোনাম বাছনি কৰা নাই।';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'শিৰোনাম সলনি হৈ আছে $current / $total';
  }

  @override
  String get mass_migration_complete => 'উৎস সলনি হ’ল';

  @override
  String get mass_migration_complete_success_message =>
      'বাছনি কৰা সকলো শিৰোনামে নতুন উৎস পালে।';

  @override
  String get mass_migration_complete_partial_message =>
      'হ’ল, কিন্তু কেইটামান শিৰোনাম এতিয়াও চাব লাগিব।';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'প্ৰক্ৰিয়াকৃত';

  @override
  String get mass_migration_matched => 'মিলা';

  @override
  String get mass_migration_migrated => 'সলনি হ’ল';

  @override
  String get mass_migration_skipped => 'স্কিপ কৰা হৈছে';

  @override
  String get mass_migration_failed => 'ব্যৰ্থ হৈছে';

  @override
  String get mass_migration_failed_items => 'বিফল শিৰোনাম';

  @override
  String get mass_migration_exit => 'হ’ল';

  @override
  String get mass_migration_no_destination_match =>
      'কোনো গন্তব্য মিল পোৱা নগ’ল';

  @override
  String get mass_migration_no_destination_chapters =>
      'নতুন উৎসত কোনো অধ্যায় নাই, সেয়ে এই শিৰোনামৰ উৎস সলনি কৰিব নোৱাৰি।';

  @override
  String get mass_migration_no_destination_episodes =>
      'নতুন উৎসত কোনো খণ্ড নাই, সেয়ে এই শিৰোনামৰ উৎস সলনি কৰিব নোৱাৰি।';

  @override
  String mass_migration_query(Object query) {
    return 'প্ৰশ্ন: $query';
  }

  @override
  String get mass_migration_skip => 'স্কিপ কৰক';

  @override
  String get mass_migration_loading => 'লোড হৈ আছে...';

  @override
  String get loading => 'লোড হৈ আছে';

  @override
  String get mass_migration_choose_another_result => 'আন এটা ফলাফল বাছনি কৰক';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'আৰু $count টা অধিক...';
  }

  @override
  String get mass_migration_unknown_title => 'অজ্ঞাত শিৰোনাম';

  @override
  String get mass_migration_unknown_match => 'অজ্ঞাত মিল';

  @override
  String get mass_migration_unknown_source => 'অজ্ঞাত উৎস';

  @override
  String get migrate_confirm => 'উৎস সলনি কৰিবনে?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters।';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, শেহতীয়া: $date।';
  }

  @override
  String migrate_yours(int count) {
    return 'আপোনাৰ: $count।';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'আপোনাৰ: $count, $placeলৈ পঢ়া।';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'উৎস সলালে পুৰণি শিৰোনামবোৰৰ ডাউনলোড মচ খায়।',
      one: 'উৎস সলালে পুৰণি শিৰোনামৰ ডাউনলোড মচ খায়।',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'তাত তালিকাভুক্ত নোহোৱা $chaptersৰ বুকমাৰ্ক, হাইলাইট আৰু টোকা হেৰাই যাব।';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'খণ্ড $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'অধ্যায় $first–$last';
  }

  @override
  String get clean_database => 'ডাটাবেছ পৰিষ্কাৰ কৰক';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$xটা প্ৰৱিষ্টি',
      one: '$xটা প্ৰৱিষ্টি',
    );
    return 'ডাটাবেছ পৰিষ্কাৰ হ\'ল! $_temp0 আঁতৰোৱা হ\'ল';
  }

  @override
  String get clean_database_desc =>
      'পুথিভঁৰালত নথকা শিৰোনামবোৰ সেইবোৰৰ ইতিহাসৰ সৈতে আঁতৰায়। স্থানীয় ফাইল থাকি যায়।';

  @override
  String get incognito_mode => 'গোপন মোড';

  @override
  String get incognito_mode_description => 'পঢ়াৰ ইতিহাস স্থগিত কৰে';

  @override
  String mode_turned_off(String mode) {
    return '“$mode” অফ কৰা হ\'ল';
  }

  @override
  String get downloaded_only => 'কেৱল ডাউনলোড কৰা';

  @override
  String get downloaded_only_description =>
      'পুথিভঁৰালত কেৱল ডাউনলোড কৰা শিৰোনাম দেখুৱাওক';

  @override
  String get download_queue => 'ডাউনলোড শাৰী';

  @override
  String get categories => 'শ্ৰেণী';

  @override
  String get statistics => 'পৰিসংখ্যা';

  @override
  String get stats_days => 'দিন';

  @override
  String get stats_week => 'সপ্তাহ';

  @override
  String get stats_month => 'মাহ';

  @override
  String get stats_year => 'বছৰ';

  @override
  String get stats_this_week => 'এই সপ্তাহ';

  @override
  String get stats_week_figure => 'এই সপ্তাহ';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      one: '$count দিন',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'এই মাহ';

  @override
  String get stats_this_year => 'এই বছৰ';

  @override
  String get stats_in_a_row => 'একেৰাহে';

  @override
  String get stats_words_saved => 'সংৰক্ষিত শব্দ';

  @override
  String get stats_minutes_a_day => 'দিনে মিনিট';

  @override
  String get stats_hours_a_month => 'মাহে ঘণ্টা';

  @override
  String stats_counted_since(String date) {
    return '$dateৰ পৰা গণনা কৰা হৈছে। আগৰ একো জনা নাযায়।';
  }

  @override
  String get stats_nothing => 'একো পঢ়া বা চোৱা হোৱা নাই';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটা আখৰ',
      one: '$countStringটা আখৰ',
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
      other: '$countStringটা শব্দ',
      one: '$countStringটা শব্দ',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'অডিঅ\'বুক';

  @override
  String get settings => 'ছেটিং';

  @override
  String get about => 'এপৰ বিষয়ে';

  @override
  String get open_source_licenses => 'মুক্ত উৎস লাইচেঞ্চ';

  @override
  String get open_source_licenses_subtitle =>
      'Tabiyomi নিৰ্মাণত ব্যৱহৃত পেকেজ আৰু সিহতৰ লাইচেঞ্চ';

  @override
  String get open_source_licenses_empty => 'লাইচেঞ্চৰ তথ্য উপলব্ধ নাই।';

  @override
  String get help => 'সহায়';

  @override
  String get no_downloads => 'কোনো ডাউনলোড নাই';

  @override
  String get edit_categories => 'শ্ৰেণী সম্পাদনা';

  @override
  String get add => 'যোগ কৰক';

  @override
  String get add_category => 'শ্ৰেণী যোগ কৰক';

  @override
  String get update_these_titles => 'এই শিৰোনামবোৰ আপডেট কৰক';

  @override
  String get show_in_the_library => 'লাইব্ৰেৰীত দেখুৱাওক';

  @override
  String get all_categories => 'সকলো শ্ৰেণী';

  @override
  String get all_categories_hint => 'ক্ৰম, যোগ, মচা';

  @override
  String category_hidden(String name) {
    return '“$name” লুকুওৱা হ\'ল';
  }

  @override
  String get name => 'নাম';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => 'এই নামৰ শ্ৰেণী ইতিমধ্যে আছে!';

  @override
  String get delete_category => 'শ্ৰেণী মচক';

  @override
  String delete_category_msg(Object name) {
    return 'আপুনি $name শ্ৰেণী মচিব বিচাৰে নে?';
  }

  @override
  String get rename_category => 'শ্ৰেণীৰ নাম সলনি কৰক';

  @override
  String get general => 'সাধাৰণ';

  @override
  String get app_language => 'এপৰ ভাষা';

  @override
  String get default_subtitle_language => 'ডিফল্ট উপশিৰোনাম ভাষা';

  @override
  String get appearance => 'চেহেৰা';

  @override
  String get theme => 'থীম';

  @override
  String get dark_mode => 'ডাৰ্ক মোড';

  @override
  String get follow_system_theme => 'ডিভাইচ অনুসৰি';

  @override
  String get on => 'অন';

  @override
  String get off => 'অফ';

  @override
  String get pure_black_dark_mode => 'সম্পূৰ্ণ ক\'লা';

  @override
  String get tint_surfaces_with_palette => 'পটভূমিত ৰং';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'কেৱল বুটামেই নহয়, পটভূমি, কাৰ্ড আৰু বাৰতো ৰং দিয়ে';

  @override
  String get timestamp => 'তাৰিখ';

  @override
  String get relative_timestamp => 'আপেক্ষিক তাৰিখ';

  @override
  String get relative_timestamp_short => 'চমু (আজি, কালি)';

  @override
  String get relative_timestamp_long => 'দীঘল (3 দিন আগতে)';

  @override
  String get date_format => 'তাৰিখৰ ফৰ্মেট';

  @override
  String get reader => 'ৰিডাৰ';

  @override
  String get refresh => 'ৰিফ্ৰেছ';

  @override
  String get reader_subtitle => 'প্ৰদৰ্শন, পৃষ্ঠা, নিয়ন্ত্ৰণ, অধ্যায়';

  @override
  String get reading_mode_vertical => 'উলম্ব';

  @override
  String get reading_mode_left_to_right => 'বাওঁফালৰ পৰা সোঁফাললৈ';

  @override
  String get reading_mode_right_to_left => 'সোঁফালৰ পৰা বাওঁফাললৈ';

  @override
  String get reading_mode_vertical_continuous => 'উলম্ব অবিৰত';

  @override
  String get reading_mode_webtoon => 'ৱেবটুন';

  @override
  String get double_tap_animation_speed => 'ডাবল টেপ এনিমেশনৰ গতি';

  @override
  String get double_tap => 'দুবাৰ টেপ';

  @override
  String get zoom => 'ডাঙৰ কৰক';

  @override
  String get panel_by_panel => 'পেনেল অনুসৰি';

  @override
  String get sharpen_pages => 'অস্পষ্ট পৃষ্ঠা স্পষ্ট কৰক';

  @override
  String get normal => 'সাধাৰণ';

  @override
  String get fast => 'দ্ৰুত';

  @override
  String get no_animation => 'কোনো এনিমেশন নাই';

  @override
  String get animate_page_transitions => 'পৃষ্ঠা স্থানান্তৰ এনিমেট কৰক';

  @override
  String get crop_borders => 'সীমা কাটক';

  @override
  String get downloads => 'ডাউনলোড';

  @override
  String get download_location => 'ডাউনলোডৰ স্থান';

  @override
  String get custom_location => 'কাষ্টম স্থান';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'মোৰ iPadত',
      'other': 'মোৰ iPhoneত',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'কেৱল Wi-Fi ত';

  @override
  String get save_as_cbz_archive => 'CBZ আৰ্কাইভ হিচাপে সাঁচক';

  @override
  String get delete_download_after_reading => 'পঢ়া বা চোৱাৰ পিছত ডাউনলোড মচক';

  @override
  String get delete_after_reading_slot => 'কোনটো অধ্যায় বা খণ্ড মচিব';

  @override
  String get delete_after_reading_last => 'এইমাত্ৰ পঢ়া বা চোৱাটো';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nটা অধ্যায় বা খণ্ড আগৰটো',
      one: '$nটা অধ্যায় বা খণ্ড আগৰটো',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'কেইটামান সমাপ্ত অধ্যায় বা খণ্ড ৰাখিলে আপুনি অফলাইনতো সেইবোৰলৈ উভতি যাব পাৰিব।';

  @override
  String get delete_bookmarked_after_reading =>
      'বুকমাৰ্ক কৰা অধ্যায় আৰু খণ্ডও মচক';

  @override
  String get auto_download => 'স্বয়ংক্ৰিয় ডাউনলোড';

  @override
  String get download_new_chapters => 'নতুন অধ্যায় ডাউনলোড কৰক';

  @override
  String get download_new_chapters_subtitle =>
      'পুথিভঁৰাল আপডেটৰ পিছত, পুথিভঁৰালত থকা ছিৰিজৰ নতুন নপঢ়া অধ্যায়বোৰ ডাউনলোডৰ শাৰীত ৰাখক';

  @override
  String get download_new_chapters_included => 'কেৱল এই শ্ৰেণীসমূহ';

  @override
  String get download_new_chapters_excluded => 'এই শ্ৰেণীসমূহ বাদে';

  @override
  String get download_new_chapters_all_categories => 'সকলো শ্ৰেণী';

  @override
  String get download_ahead => 'পঢ়াৰ সময়ত আগত ডাউনলোড কৰক';

  @override
  String get download_ahead_subtitle =>
      'পুথিভঁৰালৰ ছিৰিজৰ ডাউনলোড কৰা অধ্যায় পঢ়োঁতে, পৰৱৰ্তী নপঢ়া অধ্যায়বোৰ ডাউনলোড কৰক।';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'পৰৱৰ্তী $nটা অধ্যায়',
      one: 'পৰৱৰ্তী $nটা অধ্যায়',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'চোৱাৰ সময়ত আগতীয়াকৈ ডাউনলোড';

  @override
  String get download_ahead_watching_subtitle =>
      'পুথিভঁৰালৰ কোনো ছিৰিজৰ ডাউনলোড কৰা খণ্ড চোৱাৰ সময়ত পৰৱৰ্তী নোচোৱাবোৰ ডাউনলোড কৰক।';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'পৰৱৰ্তী $nটা খণ্ড',
      one: 'পৰৱৰ্তী $nটা খণ্ড',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'সমসাময়িক ডাউনলোড';

  @override
  String get only_include_pinned_sources => 'কেৱল পিন কৰা উৎস অন্তৰ্ভুক্ত কৰক';

  @override
  String get nsfw_sources => 'NSFW (18+) উৎস';

  @override
  String get nsfw_sources_show => 'উৎস আৰু এক্সটেনশন তালিকাত দেখুৱাওক';

  @override
  String get nsfw_sources_info =>
      'ইয়ে অফিচিয়েল নহোৱা বা সম্ভৱতঃ ভুলকৈ ফ্লেগ কৰা এক্সটেনশনৰ পৰা NSFW (18+) বিষয়বস্তু এপত দেখা দিয়াৰ পৰা ৰক্ষা নকৰে';

  @override
  String get version => 'সংস্কৰণ';

  @override
  String get check_for_update => 'আপডেটৰ বাবে পৰীক্ষা কৰক';

  @override
  String get release_notes => 'ৰিলিজ টোকা';

  @override
  String get logs_on => 'লগিং সক্ষম কৰক';

  @override
  String get share_app_logs => 'এপ লগ শ্বেয়াৰ কৰক';

  @override
  String get no_app_logs => 'কোনো logs.txt উপলব্ধ নাই!';

  @override
  String get failed => 'বিফল!';

  @override
  String n_days_ago(Object days) {
    return '$days দিনৰ আগতে';
  }

  @override
  String get today => 'আজি';

  @override
  String get yesterday => 'কালি';

  @override
  String get a_week_ago => 'এসপ্তাহৰ আগতে';

  @override
  String get next_week => 'পৰৱৰ্তী সপ্তাহ';

  @override
  String get add_to_library => 'পুথিভঁৰালত যোগ কৰক';

  @override
  String get completed => 'সম্পূৰ্ণ';

  @override
  String get ongoing => 'চলি আছে';

  @override
  String get on_hiatus => 'বিৰতিত';

  @override
  String get canceled => 'বাতিল কৰা';

  @override
  String get publishing_finished => 'প্ৰকাশ সমাপ্ত';

  @override
  String get unknown => 'অজ্ঞাত';

  @override
  String get error => 'ত্ৰুটি';

  @override
  String error_with_message(Object error) {
    return 'ত্ৰুটি: $error';
  }

  @override
  String get no_pages_available => 'ত্ৰুটি: কোনো পৃষ্ঠা উপলব্ধ নাই';

  @override
  String get set_categories => 'শ্ৰেণী নিৰ্ধাৰণ কৰক';

  @override
  String get edit => 'সম্পাদনা';

  @override
  String get in_library => 'পুথিভঁৰালত';

  @override
  String get filter_scanlator_groups => 'স্কেনলেটৰ গ্ৰুপ ফিল্টাৰ কৰক';

  @override
  String get reset => 'ৰিছেট';

  @override
  String get source_title => 'উৎসৰ শিৰোনাম';

  @override
  String get create_extension => 'এক্সটেনশন সৃষ্টি কৰক';

  @override
  String get developer_mode => 'ডিভেলপাৰ ম\'ড';

  @override
  String get developer_mode_subtitle =>
      'এক্সটেনশন ডিভেলপাৰ সঁজুলিসমূহ দেখুৱাওক (এক্সটেনশন সৃষ্টি, ক\'ড সম্পাদনা)';

  @override
  String get choose_extension_language => 'এক্সটেনশনৰ ভাষা বাছক';

  @override
  String get lang => 'ভাষা';

  @override
  String get base_url => 'মূল URL';

  @override
  String get api_url_optional => 'API URL (ঐচ্ছিক)';

  @override
  String get icon_url => 'আইকন URL';

  @override
  String get source_icon_url => 'উৎস আইকন URL';

  @override
  String get notes => 'টোকা';

  @override
  String get extension_name_example => 'উদাহৰণ: myAnime';

  @override
  String get language_code_example => 'উদাহৰণ: as';

  @override
  String get base_url_example => 'উদাহৰণ: https://example.com';

  @override
  String get api_url_example => 'উদাহৰণ: https://api.example.com';

  @override
  String get extension_notes_example =>
      'উদাহৰণ: এই এক্সটেনশনৰ বাবে লগইন প্ৰয়োজন';

  @override
  String get type => 'প্ৰকাৰ';

  @override
  String get target => 'লক্ষ্য';

  @override
  String get source_type_single => 'একক';

  @override
  String get source_type_multi => 'একাধিক';

  @override
  String get source_type_torrent => 'টৰেণ্ট';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader সংকলিত JS';

  @override
  String get source_created_successfully => 'উৎস সফলতাৰে সৃষ্টি কৰা হ\'ল';

  @override
  String get source_updated_successfully => 'উৎস আপডেট হ\'ল';

  @override
  String get source_already_exists => 'উৎস ইতিমধ্যে আছে';

  @override
  String get error_when_creating_source => 'উৎস সৃষ্টি কৰোঁতে ত্ৰুটি';

  @override
  String get error_when_updating_source => 'উৎস আপডেট কৰোঁতে ত্ৰুটি';

  @override
  String get cookies_deleted => 'কুকিজ মচি পেলোৱা হ\'ল!';

  @override
  String get delete_all_cookies => 'সকলো কুকিজ মচক';

  @override
  String get chapter_number => 'অধ্যায় নম্বৰ';

  @override
  String get episode_number => 'খণ্ড নম্বৰ';

  @override
  String get share => 'শ্বেয়াৰ';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nটা অধ্যায়',
      one: '$nটা অধ্যায়',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা অধ্যায় নাই',
      one: '$countটা অধ্যায় নাই',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'কোনো বিৱৰণ নাই';

  @override
  String get resume => 'পুনৰ আৰম্ভ';

  @override
  String get read => 'পঢ়ক';

  @override
  String get watch => 'চাওক';

  @override
  String get popular => 'জনপ্ৰিয়';

  @override
  String get open_in_browser => 'ব্ৰাউজাৰত খোলক';

  @override
  String get clear_cookie => 'কুকী আঁতৰাওক';

  @override
  String get show_page_number => 'পৃষ্ঠাৰ সংখ্যা দেখুৱাওক';

  @override
  String get from_library => 'পুথিভঁৰালৰ পৰা';

  @override
  String get downloaded_chapter => 'ডাউনলোড কৰা অধ্যায়';

  @override
  String get all_pages => 'সকলো পৃষ্ঠা';

  @override
  String page(Object page) {
    return 'পৃষ্ঠা $page';
  }

  @override
  String get global_search => 'সকলো উৎসত সন্ধান কৰক';

  @override
  String get color_blend_level => 'ৰঙৰ গাঢ়তা';

  @override
  String get accent_from_covers => 'কভাৰৰ পৰা ৰং';

  @override
  String get accent_from_covers_subtitle =>
      'শিৰোনামৰ বুটাম আৰু লিংকবোৰে ইয়াৰ কভাৰৰ ৰং লয়';

  @override
  String get own_color => 'নিজৰ ৰং';

  @override
  String get own_color_hue => 'ৰঙৰ ধৰণ';

  @override
  String get own_color_lightness => 'উজ্জ্বলতা';

  @override
  String get own_color_hex => 'হেক্স ক\'ড';

  @override
  String get own_color_hex_help => 'ছয়টা আখৰ, 0-9 আৰু A-F।';

  @override
  String get own_color_use => 'ৰং ব্যৱহাৰ কৰক';

  @override
  String get app_icon => 'আইকন';

  @override
  String get app_icon_failed => 'আইকন সলনি কৰিব পৰা নগ\'ল';

  @override
  String get color_persimmon => 'কেন্দু কমলা';

  @override
  String get color_pine => 'পাইন সেউজীয়া';

  @override
  String current(Object char) {
    return 'বৰ্তমান $char';
  }

  @override
  String finished(Object char) {
    return 'শেষ $char';
  }

  @override
  String next(Object char) {
    return 'পৰৱৰ্তী $char';
  }

  @override
  String previous(Object char) {
    return 'পূৰ্বৰ $char';
  }

  @override
  String get no_result => 'কোনো ফলাফল নাই';

  @override
  String settings_search_none(String query) {
    return '“$query”ৰ বাবে কোনো ছেটিং পোৱা নগ’ল';
  }

  @override
  String get send => 'পঠিয়াওক';

  @override
  String get delete => 'মচক';

  @override
  String get start_downloading => 'এতিয়া ডাউনলোড আৰম্ভ কৰক';

  @override
  String get retry => 'পুনৰ চেষ্টা কৰক';

  @override
  String download_failed_for(String chapter, String reason) {
    return '$chapter ডাউনলোড কৰিব পৰা নগ\'ল: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$doneটা ডাউনলোড হ\'ল, $failedটা বিফল';
  }

  @override
  String get waiting_for_wifi => 'Wi-Fi ৰ বাবে অপেক্ষা';

  @override
  String get waiting_for_network => 'নেটৱৰ্কৰ বাবে অপেক্ষা';

  @override
  String get downloads_wait_for_network =>
      'সংযোগ নাই। সংযোগ ঘূৰি আহিলে ডাউনলোড চলি থাকিব।';

  @override
  String get download_no_video => 'উৎসই ডাউনলোড কৰিব পৰা কোনো ভিডিঅ\' নিদিলে';

  @override
  String get download_source_timeout => 'উৎসই সময়মতে উত্তৰ নিদিলে';

  @override
  String get cancel_all_downloads => 'সকলো ডাউনলোড বাতিল কৰক';

  @override
  String get cancel_all_downloads_msg =>
      'শাৰীৰ সকলো ডাউনলোড বাতিল কৰিবনে? এতিয়ালৈ সংৰক্ষণ কৰাখিনি মচা হ\'ব।';

  @override
  String get clear_failed_downloads => 'বিফলবোৰ আঁতৰাওক';

  @override
  String get clear_failed_downloads_msg =>
      'বিফল ডাউনলোডবোৰ শাৰীৰ পৰা আঁতৰাবনে?';

  @override
  String update_check_failed(String reason) {
    return 'আপডেট পৰীক্ষা কৰিব পৰা নগ\'ল: $reason';
  }

  @override
  String get retry_failed => 'বিফলবোৰ পুনৰ চেষ্টা';

  @override
  String get backup_created => 'বেকআপ সৃষ্টি হ\'ল';

  @override
  String backup_failed(String reason) {
    return 'বেকআপ বিফল: $reason';
  }

  @override
  String get backup_unrecognized =>
      'এই ফাইলটো এপে পুনৰুদ্ধাৰ কৰিব পৰা বেকআপ নহয়।';

  @override
  String restore_failed(String reason) {
    return 'পুনৰুদ্ধাৰ কৰিব পৰা নগ\'ল: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'বেকআপ পুনৰুদ্ধাৰ হ\'ল, কিন্তু এতিয়াও সিংক হোৱা নাই: $reason\nপৰৱৰ্তী সিংকে ইয়াক পঠিয়াব।';
  }

  @override
  String get add_chapters => 'অধ্যায় যোগ কৰক';

  @override
  String get delete_chapters => 'পুথিভঁৰালৰ পৰা মচিবনে?';

  @override
  String get local_chapters_files_stay =>
      'ফাইলবোৰ মচা নহ\'ব, গতিকে পুনৰ স্কেন কৰিলে সেইবোৰ ঘূৰি আহিব পাৰে।';

  @override
  String get default0 => 'ডিফল্ট';

  @override
  String get total_chapters => 'মুঠ অধ্যায়';

  @override
  String get total_episodes => 'মুঠ খণ্ড';

  @override
  String get import_files => 'ফাইল';

  @override
  String get split_epub_chapters => 'অধ্যায়লৈ বিভক্ত কৰক';

  @override
  String get split_epub_chapters_description =>
      'প্ৰতিটো EPUB অধ্যায় পৃথক প্ৰৱিষ্টি হিচাপে ইমপৰ্ট কৰক';

  @override
  String get dont_split_epub_chapters => 'বিভক্ত নকৰিব';

  @override
  String get nothing_read_recently => 'শেহতীয়াকৈ একো পঢ়া নাই';

  @override
  String get nothing_watched_recently => 'শেহতীয়াকৈ একো চোৱা হোৱা নাই';

  @override
  String get status => 'স্থিতি';

  @override
  String get not_started => 'আৰম্ভ হোৱা নাই';

  @override
  String get score => 'স্ক’ৰ';

  @override
  String get start_date => 'আৰম্ভৰ তাৰিখ';

  @override
  String get finish_date => 'শেষৰ তাৰিখ';

  @override
  String get reading => 'পঢ়ি আছে';

  @override
  String get on_hold => 'ৰখা আছে';

  @override
  String get dropped => 'বাদ দিয়া';

  @override
  String get plan_to_read => 'পঢ়াৰ পৰিকল্পনা';

  @override
  String get re_reading => 'পুনৰ পঢ়ি আছে';

  @override
  String get chapters => 'অধ্যায়';

  @override
  String get add_tracker => 'ট্ৰেকাৰ যোগ কৰক';

  @override
  String get one_tracker => '১ টা ট্ৰেকাৰ';

  @override
  String n_tracker(Object n) {
    return '$n টা ট্ৰেকাৰ';
  }

  @override
  String get tracking => 'ট্ৰেকিং';

  @override
  String get syncing => 'সিংক';

  @override
  String get sync_starting => 'সিংক আৰম্ভ হৈছে...';

  @override
  String get sync_finished => 'সিংক সম্পূৰ্ণ';

  @override
  String get sync_pair_anew => 'পুনৰ পেয়াৰ কৰক';

  @override
  String get sync_unpaired => 'আৰু পেয়াৰ হৈ থকা নাই';

  @override
  String get sync_away_help => 'দুয়োটাকে একে নেটৱৰ্ক বা Tailscaleত ৰাখক।';

  @override
  String get sync_away => 'হ’ষ্টলৈ সংযোগ নহয়';

  @override
  String get sync_with_this_device => 'এই ডিভাইচৰ হ’ষ্টৰ সৈতে';

  @override
  String sync_with_host(String server) {
    return '$serverৰ হ’ষ্টৰ সৈতে';
  }

  @override
  String get sync_never => 'এতিয়াও ছিংক হোৱা নাই';

  @override
  String sync_last(String when) {
    return 'শেষ ছিংক: $when';
  }

  @override
  String sync_synced_at(String time) {
    return '$timeত ছিংক হ’ল';
  }

  @override
  String get sync_failed => 'সিংক বিফল';

  @override
  String get sync_restore_in_progress =>
      'সিংক এৰাই চলা হ\'ল — পুনৰুদ্ধাৰ চলি আছে';

  @override
  String sync_progress_percent(Object percent) {
    return 'সিংক হৈ আছে… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'সিংক হৈ আছে…';

  @override
  String get sync_button_sync => 'এতিয়া ছিংক কৰক';

  @override
  String get sync_button_upload => 'কেৱল আপলোড কৰক';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return 'হ’ষ্টে এই $_temp0ৰ লাইব্ৰেৰী লয়';
  }

  @override
  String get sync_button_upload_info =>
      'হ’ষ্টতো থকা সকলো বস্তুত এই ডিভাইচৰ ডেটাই হ’ষ্টৰ ডেটা সলনি কৰিব। হ’ষ্টৰ পৰা একো মচা নহয়।';

  @override
  String get sync_button_download => 'কেৱল ডাউনলোড কৰক';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return 'এই $_temp0টোৱে হ’ষ্টৰ পৰা সকলো পায়';
  }

  @override
  String get sync_button_download_info =>
      'হ’ষ্টৰ পৰা সকলো আনে। এই ডিভাইচৰ পৰা একো মচা নহয়।';

  @override
  String get sync_status_unauthorized => 'হ’ষ্টৰ সৈতে পুনৰ পেয়াৰ কৰক।';

  @override
  String get sync_on => 'নিজে ছিংক কৰক';

  @override
  String get sync_auto => 'এপ খোলা থাকোঁতেও';

  @override
  String get sync_once => 'এবাৰ, এটা দিশত';

  @override
  String get sync_devices => 'ডিভাইচ';

  @override
  String get sync_when_info => 'এপ খোলোতে, এৰোতে আৰু উভতি আহোঁতে';

  @override
  String get sync_auto_off => 'অফ';

  @override
  String get sync_auto_5_minutes => 'প্ৰতি ৫ মিনিট';

  @override
  String get sync_auto_10_minutes => 'প্ৰতি ১০ মিনিট';

  @override
  String get sync_auto_30_minutes => 'প্ৰতি ৩০ মিনিট';

  @override
  String get sync_auto_1_hour => 'প্ৰতি ১ ঘণ্টা';

  @override
  String get sync_auto_3_hours => 'প্ৰতি ৩ ঘণ্টা';

  @override
  String get sync_auto_6_hours => 'প্ৰতি ৬ ঘণ্টা';

  @override
  String get sync_auto_12_hours => 'প্ৰতি ১২ ঘণ্টা';

  @override
  String get description => 'বিৱৰণ';

  @override
  String get reorder_navigation => 'নেভিগেশ্বন কাষ্টমাইজ কৰক';

  @override
  String get reorder_navigation_description =>
      'আপোনাৰ প্ৰয়োজন অনুসৰি প্ৰতিটো নেভিগেশ্বন পুনৰ্বিন্যাস আৰু টগল কৰক';

  @override
  String get nav_always_shown => 'সদায় দেখুওৱা হয়';

  @override
  String get nav_not_shown => 'বাৰত নাই';

  @override
  String nav_shown_as(String name) {
    return 'বাৰত $name হিচাপে';
  }

  @override
  String get nav_order_help =>
      'ক্ৰম সলাবলৈ টানক। কেৱল এটা অংশ অন থাকিলে লাইব্ৰেৰী আৰু কাৰ্যকলাপে তাৰ নাম লয়।';

  @override
  String get tab_bar => 'টেব বাৰ';

  @override
  String get tab_bar_glass => 'কাঁচসদৃশ';

  @override
  String get tab_bar_plain => 'সাধাৰণ';

  @override
  String get tab_bar_small => 'সৰু';

  @override
  String get show_updates_badge => 'নতুন অধ্যায়ৰ বাবে বেজ দেখুৱাওক';

  @override
  String get show_updates_badge_description =>
      'আপুনি শেষবাৰ আপডেট খোলাৰ পিছত পোৱা অধ্যায়সমূহ গণনা কৰে';

  @override
  String get full_screen_player => 'সম্পূৰ্ণ স্ক্ৰীন ব্যৱহাৰ কৰক';

  @override
  String episode_progress(Object n) {
    return '$nত';
  }

  @override
  String n_episodes(int n) {
    return '$n খণ্ড';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা খণ্ড নাই',
      one: '$countটা খণ্ড নাই',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'মাংগা উৎস';

  @override
  String get anime_sources => 'এনিমে উৎস';

  @override
  String get novel_sources => 'উপন্যাস উৎস';

  @override
  String get anime_extensions => 'এনিমে এক্সটেনশন';

  @override
  String get manga_extensions => 'মাংগা এক্সটেনশন';

  @override
  String get novel_extensions => 'উপন্যাস এক্সটেনশন';

  @override
  String get extension_settings => 'এক্সটেনশন ছেটিংছ';

  @override
  String get anime => 'এনিমে';

  @override
  String get manga => 'মাংগা';

  @override
  String get novel => 'উপন্যাস';

  @override
  String get library_no_category_exist => 'আপোনাৰ এতিয়াও কোনো শ্ৰেণী নাই';

  @override
  String get watching => 'চাই আছে';

  @override
  String get plan_to_watch => 'চোৱাৰ পৰিকল্পনা';

  @override
  String get re_watching => 'পুনৰ চাই আছে';

  @override
  String get episodes => 'খণ্ড';

  @override
  String get download => 'ডাউনলোড';

  @override
  String get upload => 'আপল’ড';

  @override
  String get new_update_available => 'নতুন আপডেট উপলব্ধ';

  @override
  String get searching_for_updates => 'আপডেটৰ বাবে সন্ধান কৰি আছে...';

  @override
  String get no_new_updates_available => 'কোনো নতুন আপডেট উপলব্ধ নাই';

  @override
  String get uninstall => 'আনইনষ্টল';

  @override
  String uninstall_extension(Object ext) {
    return '$ext এক্সটেনশন আনইনষ্টল কৰিব নে?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'সকলো $type সন্ধান কৰিবলৈ দুবাৰ স্পৰ্শ কৰক';
  }

  @override
  String get show_nav_double_tap_tooltip => 'ডাবল-টেপ সন্ধানৰ ইংগিত দেখুৱাওক';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'দুবাৰ স্পৰ্শ কৰিলে গ্ল’বেল সন্ধান খোল খায় বুলি বুজোৱা এটা টুলটিপ পুথিভঁৰাল টেবত দেখুৱাওক';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" ইতিমধ্যে $sourceৰ জৰিয়তে আপোনাৰ পুথিভঁৰালত আছে।';
  }

  @override
  String get add_anyway => 'তথাপিও যোগ কৰক';

  @override
  String get extension_detail => 'এক্সটেনশনৰ বিৱৰণ';

  @override
  String get scale_type => 'স্কেলৰ ধৰণ';

  @override
  String get scale_type_fit_screen => 'স্ক্ৰীনৰ সৈতে মিলাওক';

  @override
  String get scale_type_stretch => 'ভৰাওক';

  @override
  String get scale_type_fit_width => 'প্ৰস্থৰ সৈতে মিলাওক';

  @override
  String get scale_type_fit_height => 'উচ্চতাৰ সৈতে মিলাওক';

  @override
  String get scale_type_original_size => 'মূল আকাৰ';

  @override
  String get page_preload_amount => 'আগতীয়াকৈ লোড হোৱা পৃষ্ঠা';

  @override
  String get page_preload_amount_subtitle =>
      'পঢ়াৰ সময়ত প্ৰিলোড কৰিবলগীয়া পৃষ্ঠাৰ পৰিমাণ। অধিক মানে মসৃণ পঢ়াৰ অভিজ্ঞতা, কিন্তু কেশ্ব আৰু নেটৱৰ্কৰ ব্যৱহাৰ বেছি হ’ব।';

  @override
  String get image_loading_error => 'এই ছবি লোড কৰিব পৰা নগ’ল';

  @override
  String get page_error_no_connection => 'সংযোগ নাই';

  @override
  String get page_error_busy => 'চাৰ্ভাৰ ব্যস্ত';

  @override
  String get page_error_not_found => 'পৃষ্ঠা পোৱা নগ\'ল';

  @override
  String get add_episodes => 'খণ্ড যোগ কৰক';

  @override
  String get video_quality => 'মান';

  @override
  String get video_subtitle => 'উপশিৰোনাম';

  @override
  String get check_for_extension_updates => 'এক্সটেনশন আপডেটৰ বাবে পৰীক্ষা কৰক';

  @override
  String get auto_extensions_updates => 'স্বয়ংক্ৰিয় এক্সটেনশন আপডেট';

  @override
  String get check_for_app_updates => 'ষ্টাৰ্টআপত এপ আপডেট পৰীক্ষা কৰক';

  @override
  String get reading_mode => 'পঢ়াৰ মোড';

  @override
  String get custom_filter => 'কাষ্টম ফিল্টাৰ';

  @override
  String get background_from_page => 'পৃষ্ঠাৰ পৰা';

  @override
  String get background_from_page_hint =>
      'পৃষ্ঠাই নিজৰ কাষৰ ৰং লয়; ষ্ট্ৰিপ ক\'লা থাকে';

  @override
  String get background_color => 'পটভূমিৰ ৰং';

  @override
  String get white => 'বগা';

  @override
  String get black => 'ক’লা';

  @override
  String get grey => 'ধূসৰ';

  @override
  String get automaic => 'স্বয়ংক্ৰিয়';

  @override
  String get load_more => 'অধিক লোড কৰক';

  @override
  String get cancel_all_for_this_series => 'এই শিৰোনামৰ সকলো বাতিল কৰক';

  @override
  String get move_to_top => 'ওপৰলৈ নিয়ক';

  @override
  String get move_series_to_top => 'শিৰোনামটো ওপৰলৈ নিয়ক';

  @override
  String get move_to_bottom => 'তললৈ নিয়ক';

  @override
  String get move_series_to_bottom => 'শিৰোনামটো তললৈ নিয়ক';

  @override
  String get login => 'লগ ইন';

  @override
  String login_into(Object tracker) {
    return '$tracker ত লগ ইন কৰক';
  }

  @override
  String get email_adress => 'ইমেইল ঠিকনা';

  @override
  String get wrong_email_or_password => 'ভুল ইমেইল বা পাছৱৰ্ড';

  @override
  String get password => 'পাছৱৰ্ড';

  @override
  String log_out_from(Object tracker) {
    return '$tracker ৰ পৰা লগ আউট কৰিব নে?';
  }

  @override
  String get log_out => 'লগ আউট';

  @override
  String get update_pending => 'আপডেট বাকী আছে';

  @override
  String get update_all => 'সকলো আপডেট কৰক';

  @override
  String get backup_and_restore => 'বেকআপ আৰু পুনৰুদ্ধাৰ';

  @override
  String get create_backup => 'বেকআপ সৃষ্টি কৰক';

  @override
  String get backup_now_without_keys => 'চাবি আৰু ছাইন-ইনৰ বাহিৰে সকলো';

  @override
  String get backup_now_all => 'চাবি আৰু ছাইন-ইনসহ সকলো';

  @override
  String get back_up_now => 'এতিয়া বেকআপ লওক';

  @override
  String get restore_backup => 'বেকআপ পুনৰুদ্ধাৰ';

  @override
  String get encrypt_backups => 'বেকআপ এনক্ৰিপ্ট কৰক';

  @override
  String get encrypt_backups_info =>
      'AES এনক্ৰিপচনৰ সহায়ত পাছৱৰ্ডেৰে বেকআপ সুৰক্ষিত কৰক';

  @override
  String get no_secure_storage => 'কোনো সুৰক্ষিত ষ্ট\'ৰেজ পোৱা নগ\'ল';

  @override
  String get no_keyring_warning =>
      'এই ছিষ্টেমত কোনো কি-ৰিং সেৱা নাই (যেনে Linux ত gnome-keyring বা kwallet), সেয়ে পাছৱৰ্ডটো সুৰক্ষিতভাৱে সংৰক্ষণ কৰিব নোৱাৰি।\n\nতাৰ সলনি এপৰ স্থানীয় ডাটাবেছত এনক্ৰিপ্ট নকৰাকৈ সংৰক্ষণ কৰিবনে? এই ডিভাইচৰ এপ ডাটা চাব পৰা যিকোনো লোকে ইয়াক পঢ়িব পাৰিব।';

  @override
  String get backup_store_unencrypted => 'এনক্ৰিপ্ট নকৰাকৈ সংৰক্ষণ কৰক';

  @override
  String get enter_backup_password => 'বেকআপ পাছৱৰ্ড দিয়ক';

  @override
  String get incorrect_password_try_again => 'ভুল পাছৱৰ্ড, পুনৰ চেষ্টা কৰক।';

  @override
  String get set_backup_password => 'বেকআপ পাছৱৰ্ড ছেট কৰক';

  @override
  String get confirm_password => 'পাছৱৰ্ড নিশ্চিত কৰক';

  @override
  String get passwords_do_not_match => 'পাছৱৰ্ড মিল খোৱা নাই';

  @override
  String get password_required_to_restore =>
      'এই বেকআপ পুনৰুদ্ধাৰ কৰিবলৈ পাছৱৰ্ড প্ৰয়োজন।';

  @override
  String get backup_frequency => 'বেকআপৰ কম্পাঙ্ক';

  @override
  String get backup_location => 'বেকআপৰ স্থান';

  @override
  String get backup_and_restore_warning_info =>
      'আপুনি বেকআপৰ কপি অন্য ঠাইতো ৰাখিব লাগে';

  @override
  String get every_6_hours => 'প্ৰতি ৬ ঘণ্টা';

  @override
  String get every_12_hours => 'প্ৰতি ১২ ঘণ্টা';

  @override
  String get daily => 'দৈনিক';

  @override
  String get every_2_days => 'প্ৰতি ২ দিন';

  @override
  String get weekly => 'সাপ্তাহিক';

  @override
  String get restore_sync_question_title => 'এই পুনৰুদ্ধাৰ সিংক কৰিবনে?';

  @override
  String get restore_sync_question_message_replace =>
      'এই ডিভাইচটো আপোনাৰ আন ডিভাইচৰ সৈতে সিংক হয়। পুনৰুদ্ধাৰ কৰা পুথিভঁৰাল এতিয়াই আপলোড কৰিবনে? বেকআপত যি আছে সিয়ে সেইবোৰত থকাৰ ঠাই ল\'ব; তাত নথকা শিৰোনামবোৰ তাতেই থাকি যাব। নকৰিলে একো আপলোড নহয়।';

  @override
  String get restore_sync_question_message_merge =>
      'এই ডিভাইচটো আপোনাৰ আন ডিভাইচৰ সৈতে সিংক হয়। এই পুনৰুদ্ধাৰত হোৱা সলনিবোৰ এতিয়াই সিংক কৰিবনে? সেইবোৰৰ নতুন ডাটা ৰখা হ\'ব। নকৰিলে পৰৱৰ্তী সিংকত যাব।';

  @override
  String get restore_sync_question_skip => 'এতিয়া নহয়';

  @override
  String get restore_sync_question_confirm => 'হয়, সিংক কৰক';

  @override
  String get restore_sync_disabled_question_title => 'সিংক বৰ্তমান অক্ষম আছে';

  @override
  String get restore_sync_disabled_question_message =>
      'সিংক বন্ধ আছে। পুনৰ সক্ষম কৰি পুনৰুদ্ধাৰ কৰা ডাটা আপলোড কৰিবনে?';

  @override
  String get restore_sync_question_reenable => 'হয়, সক্ষম আৰু সিংক কৰক';

  @override
  String get restore_sync_question_keep_disabled => 'অক্ষম কৰি ৰাখক';

  @override
  String get restore_sync_uploading => 'পুনৰুদ্ধাৰ কৰা ডাটা সিংক কৰা হৈছে…';

  @override
  String get restore_sync_upload_success => 'পুনৰুদ্ধাৰ কৰা ডাটা সিংক হ\'ল';

  @override
  String get services => 'সেৱা';

  @override
  String get tracking_warning_info =>
      'আপুনি যি পঢ়ে বা চায় সেয়া এই ছাইটবোৰলৈ পঠোৱা হয়। শিৰোনামৰ পৃষ্ঠাত ট্ৰেকিঙেৰে সংযোগ কৰক।';

  @override
  String get use_page_tap_zones => 'পৃষ্ঠা লুটিয়াবলৈ কাষত টেপ কৰক';

  @override
  String get manage_trackers => 'ট্ৰেকাৰ পৰিচালনা কৰক';

  @override
  String get restore => 'পুনৰুদ্ধাৰ';

  @override
  String get restore_here => 'ইয়াত পুনৰুদ্ধাৰ কৰক';

  @override
  String get save_as => 'নাম দি সংৰক্ষণ কৰক';

  @override
  String get backups => 'বেকআপ';

  @override
  String get by_name => 'নাম অনুসৰি';

  @override
  String get chapter_order => 'অধ্যায়ৰ ক্ৰম';

  @override
  String get sort_in_order => 'ক্ৰম অনুসৰি';

  @override
  String get sort_by_date => 'তাৰিখ অনুসৰি';

  @override
  String get sort_by_group => 'গোট অনুসৰি';

  @override
  String get sort_first_to_last => 'প্ৰথমৰ পৰা শেষলৈ';

  @override
  String get sort_last_to_first => 'শেষৰ পৰা প্ৰথমলৈ';

  @override
  String get sort_oldest_first => 'পুৰণি আগতে';

  @override
  String get sort_newest_first => 'নতুন আগতে';

  @override
  String get sort_a_to_z => 'A ৰ পৰা Z';

  @override
  String get sort_z_to_a => 'Z ৰ পৰা A';

  @override
  String get use_for_all_manga => 'সকলো মাংগাত প্ৰয়োগ কৰক';

  @override
  String get use_for_all_novels => 'সকলো উপন্যাসত প্ৰয়োগ কৰক';

  @override
  String get use_for_all_anime => 'সকলো এনিমেত প্ৰয়োগ কৰক';

  @override
  String get default_order_changed => 'ডিফল্ট ক্ৰম সলনি হ\'ল';

  @override
  String get installed => 'ইনষ্টল কৰা';

  @override
  String get auto_scroll => 'স্বয়ংক্ৰিয় স্ক্ৰ\'ল';

  @override
  String get auto_scroll_continuous_only => 'কেৱল অবিৰত ম\'ডত পঢ়ি থাকোঁতে';

  @override
  String get video_audio => 'অডিঅ\'';

  @override
  String get player => 'প্লেয়াৰ';

  @override
  String get markEpisodeAsSeenSetting =>
      'খণ্ডটো কেতিয়া দেখা বুলি চিহ্নিত কৰিব';

  @override
  String get mark_duplicate_chapters_read =>
      'একে নম্বৰৰ অধ্যায়বোৰো পঢ়া বুলি চিহ্নিত কৰক';

  @override
  String get skip_read_chapters => 'পঢ়া অধ্যায় এৰি যাওক';

  @override
  String get skip_read_chapters_subtitle =>
      'পৰৱৰ্তী আৰু আগৰ অধ্যায়ে ইতিমধ্যে পঢ়া অধ্যায়বোৰ এৰি যায়।';

  @override
  String get skip_filtered_chapters => 'ফিল্টাৰ কৰা অধ্যায় এৰি যাওক';

  @override
  String get skip_duplicate_chapters => 'ডুপ্লিকেট অধ্যায় এৰি যাওক';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'প্ৰতিটো অধ্যায় নম্বৰৰ এটা কপি পঢ়ক, সম্ভৱ হ\'লে একে স্ক্যানলেটৰৰ।';

  @override
  String get default_playback_speed_length => 'ডিফল্ট প্লেবেক গতি';

  @override
  String get updateProgressAfterReading => 'পঢ়াৰ পিছত অগ্ৰগতি আপডেট কৰক';

  @override
  String get no_sources_installed => 'কোনো উৎস ইনষ্টল কৰা নাই!';

  @override
  String get show_extensions => 'এক্সটেনশন দেখুৱাওক';

  @override
  String get skip_back_forward_by => 'আগ-পিছ যোৱাৰ পৰিমাণ';

  @override
  String get skip_back_forward_by_info =>
      'প্লেয়াৰ, লক স্ক্ৰীন আৰু ডাঙৰকৈ পঢ়াত';

  @override
  String get enable_auto_skip => 'স্বয়ংক্ৰিয়ভাৱে এৰক';

  @override
  String get aniskip_button_timeout => 'স্কিপ বুটাম থাকে';

  @override
  String get skip_opening => 'ওপেনিং স্কিপ কৰক';

  @override
  String get skip_ending => 'এণ্ডিং স্কিপ কৰক';

  @override
  String get skip_recap => 'পুনৰালোচনা এৰক';

  @override
  String get openings_endings => 'অপেনিং আৰু এণ্ডিং';

  @override
  String get enable_auto_skip_info =>
      'অফ থাকিলে তাৰ সলনি এটা ‘স্কিপ’ বুটাম দেখুৱায়';

  @override
  String get aniskip_about => 'বহু এনিমেৰ বাবে দৰ্শকে চিহ্নিত কৰা সময়';

  @override
  String get aniskip_searching => 'এই খণ্ডটো বিচাৰি থকা হৈছে…';

  @override
  String get aniskip_no_times => 'এই খণ্ডৰ কোনো সময় নাই';

  @override
  String get aniskip_no_show => 'শ্ব\' পোৱা নগ\'ল';

  @override
  String get aniskip_failed => 'AniSkip লৈ সংযোগ কৰিব পৰা নগ\'ল';

  @override
  String get aniskip_show => 'শ্ব\'';

  @override
  String get own_skip_times => 'এই শ্ব\'ৰ নিজা সময়';

  @override
  String get own_skip_times_info => 'য\'ত AniSkip ৰ সময় নাই ত\'ত ব্যৱহাৰ হয়।';

  @override
  String get skip_button_jumps => 'স্কিপ বুটামে আগবঢ়ায়';

  @override
  String get skip_part_opening => 'অপেনিং';

  @override
  String get skip_part_ending => 'এণ্ডিং';

  @override
  String get skip_part_recap => 'পুনৰালোচনা';

  @override
  String get skip_starts_at => 'আৰম্ভণিৰ সময়';

  @override
  String get skip_ending_too_long =>
      'এৰা নহ\'ল: এণ্ডিং খণ্ডটোৰ আধাতকৈ চুটি হ\'ব লাগিব';

  @override
  String get skip_ending_too_long_file =>
      'এৰা নহ\'ল: এণ্ডিং ফাইলটোৰ আধাতকৈ চুটি হ\'ব লাগিব';

  @override
  String get opening_skipped => 'অপেনিং এৰা হ\'ল';

  @override
  String get ending_skipped => 'এণ্ডিং এৰা হ\'ল';

  @override
  String get recap_skipped => 'পুনৰালোচনা এৰা হ\'ল';

  @override
  String get fullscreen => 'সম্পূৰ্ণ স্ক্ৰীন';

  @override
  String get fullscreen_wayland_info =>
      'Wayland-ত খোলোঁতে প্ৰয়োগ কৰা নহয়: ৱিণ্ড\'টো সম্পূৰ্ণ স্ক্ৰীনলৈ সলনি কৰিলে এপটো ৰৈ যাব পাৰে (Flutter-ৰ এটা বাগ)';

  @override
  String get update_library => 'পুথিভঁৰাল আপডেট কৰক';

  @override
  String get update_category => 'শ্ৰেণী আপডেট কৰক';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failedটা বিফল',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'পুথিভঁৰালৰ আপডেট ইতিমধ্যে চলি আছে';

  @override
  String get next_chapter => 'পৰৱৰ্তী অধ্যায়';

  @override
  String get next_5_chapters => 'পৰৱৰ্তী ৫ টা অধ্যায়';

  @override
  String get next_10_chapters => 'পৰৱৰ্তী ১০ টা অধ্যায়';

  @override
  String get next_25_chapters => 'পৰৱৰ্তী ২৫ টা অধ্যায়';

  @override
  String get all_chapters => 'সকলো অধ্যায়';

  @override
  String get next_episode => 'পৰৱৰ্তী খণ্ড';

  @override
  String get next_5_episodes => 'পৰৱৰ্তী ৫ টা খণ্ড';

  @override
  String get next_10_episodes => 'পৰৱৰ্তী ১০ টা খণ্ড';

  @override
  String get next_25_episodes => 'পৰৱৰ্তী ২৫ টা খণ্ড';

  @override
  String get all_episodes => 'সকলো খণ্ড';

  @override
  String get cover_saved => 'কভাৰ সংৰক্ষিত';

  @override
  String get cover_save_failed => 'কভাৰ সংৰক্ষণ কৰিব পৰা নগ\'ল';

  @override
  String get cover_share_failed => 'কভাৰ শ্বেয়াৰ কৰিব পৰা নগ\'ল';

  @override
  String get set_as_cover => 'কভাৰ হিচাপে সেট কৰক';

  @override
  String get use_this_as_cover_art => 'ইয়াক কভাৰ আৰ্ট হিচাপে ব্যৱহাৰ কৰিবনে?';

  @override
  String get save => 'সংৰক্ষণ কৰক';

  @override
  String get picture_saved => 'ছবি সংৰক্ষিত';

  @override
  String get picture_saved_to_photos => 'ছবিখন ফটোত সংৰক্ষিত হ\'ল';

  @override
  String get cover_updated => 'কভাৰ আপডেট কৰা হ\'ল';

  @override
  String get cover_removed => 'কভাৰ আঁতৰোৱা হ\'ল';

  @override
  String cover_too_large(String size) {
    return 'কভাৰ ছবিখন 5 MB তকৈ ডাঙৰ ($size MB), সেয়ে বাদ দিয়া হ\'ল।';
  }

  @override
  String get all => 'সকলো';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” লুকুওৱা হ\'ল · দেখুৱাবলৈ “সকলো” ত OK টিপি ধৰক';
  }

  @override
  String get tv_no_hidden_categories => 'কোনো লুকুওৱা শ্ৰেণী নাই';

  @override
  String get include_subtitles => 'উপশিৰোনাম অন্তৰ্ভুক্ত কৰক';

  @override
  String get blend_mode_default => 'ডিফল্ট';

  @override
  String get blend_mode_multiply => 'গুণ কৰক';

  @override
  String get blend_mode_screen => 'স্ক্ৰীন';

  @override
  String get blend_mode_overlay => 'অভাৰলে';

  @override
  String get blend_mode_colorDodge => 'ColorDodge';

  @override
  String get blend_mode_lighten => 'পাতল কৰক';

  @override
  String get blend_mode_colorBurn => 'ColorBurn';

  @override
  String get blend_mode_darken => 'গাঢ় কৰক';

  @override
  String get blend_mode_difference => 'পাৰ্থক্য';

  @override
  String get blend_mode_saturation => 'সংপৃক্ততা';

  @override
  String get blend_mode_softLight => 'SoftLight';

  @override
  String get blend_mode_plus => 'যোগ কৰক';

  @override
  String get blend_mode_exclusion => 'বৰ্জন';

  @override
  String get custom_color_filter => 'কাষ্টম ৰং ফিল্টাৰ';

  @override
  String get color_filter_blend_mode => 'ৰং ফিল্টাৰ ব্লেণ্ড মোড';

  @override
  String get enable_all => 'সকলো সক্ষম কৰক';

  @override
  String get disable_all => 'সকলো নিষ্ক্ৰিয় কৰক';

  @override
  String get font => 'ফণ্ট';

  @override
  String font_download_failed(String name) {
    return '$name ফণ্ট ডাউনলোড কৰিব পৰা নগ\'ল';
  }

  @override
  String get color => 'ৰং';

  @override
  String get font_size => 'ফণ্ট আকাৰ';

  @override
  String get text => 'পাঠ';

  @override
  String get border => 'সীমা';

  @override
  String get background => 'পটভূমি';

  @override
  String get no_subtite_warning_message =>
      'এই ভিডিঅ\'ত কোনো উপশিৰোনাম ট্ৰেক নাই সেয়েহে কোনো প্ৰভাৱ নাই';

  @override
  String get grid_size => 'গ্ৰিড আকাৰ';

  @override
  String n_per_row(Object n) {
    return 'প্ৰতি শাৰীত $n';
  }

  @override
  String get horizontal_continious => 'অনুভূমিক অবিৰত';

  @override
  String get edit_code => 'ক\'ড সম্পাদনা কৰক';

  @override
  String get subtitles_on_by_default => 'উপশিৰোনাম অন কৰক';

  @override
  String get subtitles_on_by_default_info =>
      'বন্ধ থাকিলে, আপুনি এটা ট্ৰেক বাছনি নকৰালৈকে খণ্ডসমূহ উপশিৰোনাম অবিহনে আৰম্ভ হয়';

  @override
  String get use_libass => 'শৈলীযুক্ত উপশিৰোনাম (ASS)';

  @override
  String get use_libass_info =>
      'উপশিৰোনামবোৰ নিজৰ ফণ্ট, ৰং আৰু স্থানেৰে দেখুৱায়। অফ থাকিলে সকলো আপোনাৰ শৈলীত সাধাৰণ পাঠ হয়।';

  @override
  String get override_ass_subtitles => 'মোৰ উপশিৰোনাম শৈলী ব্যৱহাৰ কৰক';

  @override
  String get override_ass_subtitles_info =>
      'আপোনাৰ আকাৰ আৰু ৰং ASS কে ধৰি সকলো উপশিৰোনামত প্ৰয়োগ হয়। অফ থাকিলে উপশিৰোনামে নিজৰ ডিফল্ট শৈলী ব্যৱহাৰ কৰে';

  @override
  String get torrent_stream => 'টৰেণ্ট ষ্ট্ৰীম';

  @override
  String get add_torrent => 'টৰেণ্ট যোগ কৰক';

  @override
  String get enter_torrent_hint_text => 'মেগনেট বা টৰেণ্ট ফাইলৰ URL দিয়ক';

  @override
  String get torrent_url => 'টৰেণ্ট URL';

  @override
  String get or => 'বা';

  @override
  String get advanced => 'উন্নত';

  @override
  String n_hour_ago(Object hour) {
    return '$hour ঘণ্টা পূৰ্বে';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours ঘণ্টা পূৰ্বে';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute মিনিট পূৰ্বে';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes মিনিট পূৰ্বে';
  }

  @override
  String n_day_ago(Object day) {
    return '$day দিন পূৰ্বে';
  }

  @override
  String get now => 'এতিয়া';

  @override
  String get storage => 'ষ্ট\'ৰেজ';

  @override
  String get cache_cleared => 'কেচ পৰিষ্কাৰ হ\'ল';

  @override
  String get clear_cache => 'কেশ্ব মচক';

  @override
  String get backup_source_accounts_info =>
      'উৎসৰ ছেটিঙত লিখা একাউণ্টবোৰ বেকআপত পাছৱৰ্ড থাকিলেহে সংৰক্ষণ কৰা হয়';

  @override
  String get backup_keys_and_sign_ins => 'কী আৰু ছাইন-ইন';

  @override
  String get backup_keys_and_sign_ins_info =>
      'ট্ৰেকাৰ, কুকি, আৰু অনুবাদক, AI আৰু স্পীচ কী';

  @override
  String get backup_keys_locked_note =>
      'ফাইলটো পাছৱৰ্ডেৰে লক কৰা। সেই পাছৱৰ্ড নহ\'লে কোনেও খুলিব নোৱাৰে।';

  @override
  String get backup_lock_title => 'এই বেকআপ লক কৰক';

  @override
  String get backup_lock_info =>
      'এই পাছৱৰ্ড নহ\'লে কোনেও ফাইলটো খুলিব নোৱাৰে, আপোনাৰ পুথিভঁৰাল ঘূৰাই পাবলৈও নহয়। ইয়াক সুৰক্ষিত ঠাইত ৰাখক।';

  @override
  String get backup_use_saved_password => 'মোৰ বেকআপ পাছৱৰ্ড ব্যৱহাৰ কৰক';

  @override
  String get backup_creating => 'বেকআপ সৃষ্টি কৰা হৈছে…';

  @override
  String get backup_opening => 'বেকআপ খোলা হৈছে…';

  @override
  String get backup_locked_keys_info =>
      'এই বেকআপত কী আৰু ছাইন-ইন আছে। যি পাছৱৰ্ডেৰে লক কৰা হৈছিল সেইটো দিয়ক।';

  @override
  String get backup_damaged => 'এই বেকআপ ফাইলটো বিকল বা অসম্পূৰ্ণ।';

  @override
  String get backup_holds => 'এই বেকআপত আছে:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ছাইন-ইন',
      one: '$countটা ছাইন-ইন',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা কী',
      one: '$countটা কী',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ছাইটৰ কুকি',
      one: '$countটা ছাইটৰ কুকি',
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
      other: '$countটা ছাইটৰ কুকি',
      one: '$countটা ছাইটৰ কুকি',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'এই ডিভাইচত ইয়াৰ বাবে বেলেগ তথ্য আছে: $names।';
  }

  @override
  String get backup_keep_device => 'এই ডিভাইচৰটো ৰাখক';

  @override
  String get backup_use_file => 'বেকআপৰটো লওক';

  @override
  String get backup_came_along => 'পুনৰুদ্ধাৰ হ\'ল:';

  @override
  String get backup_nothing_came => 'কোনো ছাইন-ইন বা কী সলনি হোৱা নাই।';

  @override
  String get backup_by_hand =>
      'এতিয়াও নিজে কৰিবলগীয়া: সিংক ব্যৱহাৰ কৰিলে পুনৰ পেয়াৰ কৰক; আপোনাৰ অধ্যায়, খণ্ড আৰু কিতাপ পুনৰ ডাউনলোড বা ইমপৰ্ট কৰক; আৰু বুক ৰিডাৰ ছেট আপ কৰক, যাৰ ছেটিং প্ৰতিটো ডিভাইচে নিজে ৰাখে।';

  @override
  String get backup_keys_not_saved =>
      'কিছুমান কী বা ছাইন-ইন এই ডিভাইচত সংৰক্ষণ কৰিব পৰা নগ\'ল। ছেটিঙত পুনৰ দিয়ক।';

  @override
  String get backup_password_missing =>
      'এই ডিভাইচত পাছৱৰ্ডটো নাই। ‘বেকআপ আৰু সিংক’ত পুনৰ ছেট কৰক।';

  @override
  String get create => 'সৃষ্টি কৰক';

  @override
  String get downloads_are_limited_to_wifi => 'ডাউনলোডসমূহ কেৱল Wi-Fiলৈ সীমিত';

  @override
  String get android_proxy_server =>
      'Android প্ৰক্সি চাৰ্ভাৰ (M-Extension-Server)';

  @override
  String get get_sync_server => 'সিংক চাৰ্ভাৰ ইয়াত প্ৰাপ্ত কৰক';

  @override
  String get undefined => 'অপৰিভাষিত';

  @override
  String get remove_extensions_repo => 'ৰিপজিটৰী URL আঁতৰাওক';

  @override
  String get url_cannot_be_empty => 'URL খালী হ\'ব নোৱাৰে';

  @override
  String get repo_url => 'ৰিপজিটৰিৰ ঠিকনা';

  @override
  String get invalid_url_format => 'অবৈধ URL বিন্যাস';

  @override
  String get repo_url_hint => 'ৰিপজিটৰী ইনডেক্স বা ইয়াৰ ছাইটৰ ঠিকনা';

  @override
  String get invalid_repo_source => 'অবৈধ উৎস - আঁতৰাওক';

  @override
  String get clear_all_sources => 'সকলো উৎস পৰিষ্কাৰ কৰক';

  @override
  String get clear_all_sources_msg =>
      'ইনষ্টল কৰা এক্সটেনশনকে ধৰি প্ৰতিটো উৎস আঁতৰায়';

  @override
  String get clear_all_sources_confirm =>
      'ই ইনষ্টল কৰা এক্সটেনশন আৰু ক\'ড এডিটৰত আপুনি লিখাবোৰকে ধৰি প্ৰতিটো উৎস মচিব। ইয়াক পূৰ্বাৱস্থালৈ নিব নোৱাৰি। আগবাঢ়িবনে?';

  @override
  String get sources_cleared => 'উৎসসমূহ পৰিষ্কাৰ হ\'ল!';

  @override
  String get repo_added => 'উৎস ৰিপজিটৰী যোগ কৰা হ\'ল!';

  @override
  String get repo_already_exists => 'ৰিপজিটৰীটো ইতিমধ্যে আছে!';

  @override
  String get add_repo => 'ৰিপজিটৰী যোগ কৰিবনে?';

  @override
  String get add_repo_sources_to_add => 'যোগ কৰা হ\'ব এই এক্সটেনশন তালিকাবোৰ:';

  @override
  String get add_repo_warning =>
      'এই ৰিপজিটৰীবোৰৰ এক্সটেনশন এপৰ ভিতৰত চলে। কেৱল বিশ্বাসযোগ্য ৰিপজিটৰীহে যোগ কৰক।';

  @override
  String get genre_search_library => 'পুথিভঁৰালত ধাৰা বিচাৰক';

  @override
  String get genre_search_source => 'উৎসত ব্ৰাউজ কৰক';

  @override
  String get source_not_added => 'উৎস ইনষ্টল কৰা নাই';

  @override
  String get chapter_has_no_text => 'এই অধ্যায়ত কোনো পাঠ নাই।';

  @override
  String get load_own_subtitles => 'নিজৰ উপশিৰোনামসমূহ লোড কৰক...';

  @override
  String get search_subtitles => 'উপশিৰোনামসমূহ অনলাইনত বিচাৰক...';

  @override
  String get find_subtitles => 'চাবটাইটেল বিচাৰক';

  @override
  String get subtitle_fits => 'এই ভিডিঅ’ৰ সৈতে মিলে';

  @override
  String get subtitle_hearing => 'কম শুনা লোকৰ বাবে';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'প্ৰথম শাৰী';

  @override
  String get subtitle_second_line => 'দ্বিতীয় শাৰী';

  @override
  String get subtitle_by_itself => 'পিছৰ খণ্ডৰ উপশিৰোনাম নিজে বিচাৰক';

  @override
  String get subtitle_word_timeout => 'উত্তৰ নাই';

  @override
  String get subtitle_word_limit => 'সীমা';

  @override
  String get subtitle_word_refused => 'নাকচ';

  @override
  String get subtitle_word_unreachable => 'অফলাইন';

  @override
  String get subtitle_word_key => 'চাবি নাকচ';

  @override
  String get subtitle_switch_off => 'বন্ধ কৰক';

  @override
  String get subtitle_switch_on => 'অন কৰক';

  @override
  String get subtitle_add_key => 'চাবি যোগ কৰক';

  @override
  String get subtitle_change_key => 'চাবি সলনি কৰক';

  @override
  String get subtitle_keys => 'চাবটাইটেল উৎসৰ চাবি';

  @override
  String get subtitle_key_added => 'যোগ কৰা হৈছে';

  @override
  String get subtitle_key_missing => 'যোগ কৰা হোৱা নাই';

  @override
  String get subtitle_key_unchecked =>
      'সাঁচি থোৱা হ’ল, কিন্তু এতিয়া পৰীক্ষা কৰিব পৰা নগ’ল';

  @override
  String get subtitle_key => 'চাবি';

  @override
  String get subtitle_second_delay => 'দ্বিতীয় শাৰীৰ পলম';

  @override
  String get learning_line_back => 'আগৰ শাৰী';

  @override
  String get learning_line_again => 'আকৌ';

  @override
  String get learning_line_next => 'পিছৰ শাৰী';

  @override
  String get learning_hold_to_see => 'শাৰীটো চাবলৈ ধৰি ৰাখক';

  @override
  String get learning_all_lines => 'সকলো শাৰী';

  @override
  String get learning_search_lines => 'শাৰী সন্ধান কৰক';

  @override
  String get learning_timing => 'সময় মিলোৱা';

  @override
  String get learning_tap_heard => 'আপুনি শুনা শাৰীটোত টিপক';

  @override
  String get learning_tap_heard_info =>
      'ভিডিঅ\' চলি থাকে। এই শাৰীটো এতিয়া ওলোৱাকৈ উপশিৰোনাম সলোৱা হয়।';

  @override
  String learning_later(String seconds) {
    return 'এতিয়া ফাইলতকৈ $seconds ছেকেণ্ড পলমকৈ';
  }

  @override
  String learning_earlier(String seconds) {
    return 'এতিয়া ফাইলতকৈ $seconds ছেকেণ্ড আগতে';
  }

  @override
  String get learning_lines_so_far =>
      'এই উপশিৰোনাম ভিডিঅ\' ফাইলৰ ভিতৰত আছে, সেয়ে শাৰীবোৰ চলাৰ লগে লগে তালিকাত আহে';

  @override
  String get learning_lines_pictures =>
      'এই উপশিৰোনাম ছবি, সেয়ে তালিকা কৰিব নোৱাৰি';

  @override
  String get learning_lines_none => 'কোনো উপশিৰোনাম অন কৰা নাই';

  @override
  String get learning_no_words => 'তাত কোনো শব্দ পোৱা নগ\'ল';

  @override
  String get learning_read_failed => 'ছবিখন পঢ়িব পৰা নগ\'ল';

  @override
  String extension_notes(Object notes) {
    return 'টোকা: $notes';
  }

  @override
  String get unsupported_repo => 'এই ৰিপজিটৰীটো সমৰ্থিত এক্সটেনশন সূচী নহয়।';

  @override
  String get adding_repo => 'ৰিপজিটৰী যোগ কৰা হৈছে...';

  @override
  String get repo_unreachable =>
      'ৰিপজিটৰীলৈ সংযোগ কৰিব পৰা নগ\'ল। আপোনাৰ সংযোগ পৰীক্ষা কৰক।';

  @override
  String get end_of_chapter => 'অধ্যায়ৰ শেষ';

  @override
  String get chapter_completed => 'অধ্যায় সম্পূৰ্ণ';

  @override
  String get continue_to_next_chapter => 'পৰৱৰ্তী অধ্যায় পঢ়িবলৈ আগবাঢ়ি থাকক';

  @override
  String get no_next_chapter => 'কোনো পৰৱৰ্তী অধ্যায় নাই';

  @override
  String get nothing_to_resume => 'পুনৰ আৰম্ভ কৰিবলৈ এতিয়াও একো নাই';

  @override
  String get you_have_finished_reading => 'আপুনি পঢ়া শেষ কৰিলে';

  @override
  String get return_to_the_list_of_chapters =>
      'অধ্যায়সমূহৰ তালিকালৈ উভতি যাওক';

  @override
  String get read_next => 'পৰৱৰ্তীটো পঢ়ক';

  @override
  String get watch_next => 'পৰৱৰ্তীটো চাওক';

  @override
  String count_left(int count) {
    return '$countটা বাকী';
  }

  @override
  String percent_left(int percent) {
    return '$percent% বাকী';
  }

  @override
  String n_downloaded(int count) {
    return '$countটা ডাউনলোড কৰা';
  }

  @override
  String n_unread(int count) {
    return '$countটা নপঢ়া';
  }

  @override
  String n_unwatched(int count) {
    return '$countটা নোচোৱা';
  }

  @override
  String get hwdec => 'হাৰ্ডৱেৰ ডিক\'ডাৰ';

  @override
  String get enable_hardware_accel => 'হাৰ্ডৱেৰ ত্বৰণ';

  @override
  String get enable_hardware_accel_info =>
      'ভিডিঅ\' আটকিলে, বিকৃত দেখালে বা ক্ৰেশ্ব হ\'লে ইয়াক সলনি কৰক';

  @override
  String get track_library_navigate => 'পুথিভঁৰালত দেখুৱাওক';

  @override
  String get track_library_add_confirm =>
      'এই শিৰোনামটো আপোনাৰ পুথিভঁৰালত যোগ কৰিবনে?';

  @override
  String get tracker_not_signed_in =>
      'ছাইন ইন কৰা নাই। ছেটিং > ট্ৰেকিংত ছাইন ইন কৰক।';

  @override
  String tracker_linked(String tracker) {
    return '$trackerৰ সৈতে লিংক কৰা হ\'ল';
  }

  @override
  String mark_range_as_read(String range) {
    return '$range পঢ়া বুলি চিহ্নিত কৰক';
  }

  @override
  String mark_range_as_watched(String range) {
    return '$range চোৱা বুলি চিহ্নিত কৰক';
  }

  @override
  String get tracker_unlink => 'আনলিংক কৰক';

  @override
  String get tracker_not_on_list => 'আপোনাৰ তালিকাত নাই';

  @override
  String get tracker_checking => 'আপোনাৰ তালিকা পৰীক্ষা কৰা হৈছে…';

  @override
  String get tracker_check_failed => 'আপোনাৰ তালিকা পৰীক্ষা কৰিব পৰা নগ\'ল';

  @override
  String tracker_add_as(String tracker) {
    return '$trackerত এইদৰে যোগ কৰক';
  }

  @override
  String tracker_at_episode(int number) {
    return 'আপুনি খণ্ড $numberত আছে';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'আপুনি অধ্যায় $numberত আছে';
  }

  @override
  String get tracker_is_this_it => 'এইটোৱেই নেকি?';

  @override
  String get tracker_link_it => 'হয়, লিংক কৰক';

  @override
  String get tracker_search_another => 'আন এটা সন্ধান কৰক';

  @override
  String get tracker_finished => 'সম্পূৰ্ণ';

  @override
  String get format_ona => 'ৱেব ছিৰিজ';

  @override
  String get format_movie => 'চলচ্চিত্ৰ';

  @override
  String get format_tv => 'টিভি ছিৰিজ';

  @override
  String get format_special => 'বিশেষ';

  @override
  String get format_music => 'সংগীত ভিডিঅ\'';

  @override
  String get format_one_shot => 'একক কাহিনী';

  @override
  String get format_light_novel => 'লাইট নভেল';

  @override
  String get tracker_airing => 'সম্প্ৰচাৰ চলি আছে';

  @override
  String get tracker_not_out => 'এতিয়াও ওলোৱা নাই';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$count টাৰ $aired টা খণ্ড';
  }

  @override
  String tracker_open_on(String tracker) {
    return '$trackerত খোলক';
  }

  @override
  String get tracker_stop_info => 'ছাইটত আপোনাৰ তালিকা যেনে আছে তেনেই থাকে';

  @override
  String get tracker_remove_from_list => 'মোৰ তালিকাৰ পৰা আঁতৰাওক';

  @override
  String get tracker_remove_info =>
      'তাত স্থিতি, স্ক’ৰ আৰু তাৰিখ মচি পেলোৱা হয়';

  @override
  String tracker_removed(String tracker) {
    return 'আপোনাৰ $tracker তালিকাৰ পৰা আঁতৰোৱা হ\'ল';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'আপোনাৰ $tracker তালিকাৰ পৰা আঁতৰাব পৰা নগ\'ল';
  }

  @override
  String tracker_stopped(String tracker) {
    return '$trackerত ট্ৰেকিং বন্ধ কৰা হ\'ল';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return '$trackerত ছিজন $numberৰ সুকীয়া প্ৰৱিষ্টি আছে';
  }

  @override
  String get tracker_link => 'লিংক কৰক';

  @override
  String tracker_link_season(int number) {
    return 'ছিজন $number লিংক কৰক';
  }

  @override
  String get tracker_link_all => 'হয়, সকলো লিংক কৰক';

  @override
  String get tracker_link_all_seasons => 'সকলো ছিজন লিংক কৰক';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return '$trackerৰ ছিজনবোৰ ইয়াৰ খণ্ডবোৰৰ সৈতে নিমিলে';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return '$trackerৰ ছিজনবোৰ ল’ড নহ’ল';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries টা এণ্ট্ৰি, $episodes টা খণ্ড';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return 'আপোনাৰ $here হৈছে $seasonৰ $number নম্বৰ';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'আপোনাৰ $here হৈছে $number নম্বৰ';
  }

  @override
  String tracker_mark_before(int count) {
    return 'ইয়াৰ আগৰ $count টা সম্পূৰ্ণ বুলি চিহ্নিত কৰক';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'আপুনি ইয়াত $numberলৈকে চাইছে';
  }

  @override
  String tracker_other_seasons(int count) {
    return 'আন $count টা ছিজন';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$firstৰ পৰা $lastলৈ';
  }

  @override
  String tracker_begins_at(int number) {
    return 'খণ্ড $numberত আৰম্ভ হয়';
  }

  @override
  String get tracker_begins_title => 'এই খণ্ডৰ পৰা আৰম্ভ';

  @override
  String tracker_later_seasons(int count) {
    return 'পিছৰ $count টা ছিজন';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return 'আগৰ $count টা ছিজন';
  }

  @override
  String get tracker_tab_series_movies => 'ছিৰিজ আৰু চলচ্চিত্ৰ';

  @override
  String get track_library_switch => 'অন্য ট্ৰেকাৰলৈ সলনি কৰক';

  @override
  String get go_back => 'উভতি যাওক';

  @override
  String get enable_discord_rpc => 'Discord RPC সক্ষম কৰক';

  @override
  String get hide_discord_rpc_incognito => 'গোপন মোডত Discord RPC লুকুৱাওক';

  @override
  String get rpc_show_reading_watching_progress =>
      'Discordত বৰ্তমান অধ্যায় দেখুৱাওক (পুনৰাৰম্ভৰ প্ৰয়োজন)';

  @override
  String get rpc_show_title => 'Discordত বৰ্তমান শিৰোনাম দেখুৱাওক';

  @override
  String get rpc_show_cover_image => 'Discordত বৰ্তমান কভাৰ ছবি দেখুৱাওক';

  @override
  String get enable_mpv => 'mpv ছেডাৰ / স্ক্ৰিপ্ট সক্ষম কৰক';

  @override
  String get custom_buttons_need_mpv =>
      'কাষ্টম বুটাম কেৱল এইটো অন থাকিলেহে চলে। উন্নত ছেটিং খুলিবলৈ টেপ কৰক।';

  @override
  String get mpv_info => 'mpv/scripts/ৰ অধীনত .js স্ক্ৰিপ্ট সমৰ্থন কৰে';

  @override
  String get mpv_redownload => 'mpv ফাইল পুনৰুদ্ধাৰ কৰক';

  @override
  String get mpv_redownload_info => 'পুৰণি কনফিগ ফাইলবোৰ নতুনেৰে সলনি কৰে';

  @override
  String get mpv_download =>
      'mpvক ইয়াৰ ছেটিং ফাইলবোৰ লাগে। এতিয়া যোগ কৰিবনে?';

  @override
  String get mpv_reset_message =>
      'ই mpv.conf, input.conf, শ্বেডাৰ আৰু স্ক্ৰিপ্টবোৰ এপৰ লগত অহাবোৰেৰে সলনি কৰে। সেইবোৰত কৰা আপোনাৰ সলনিবোৰ হেৰাব।';

  @override
  String get mpv_config_ready => 'MPV কনফিগ ফাইল সাজু';

  @override
  String get mpv_config_folder_failed =>
      'mpv ফ\'ল্ডাৰ খুলিব পৰা নগ\'ল। এপটোৱে ষ্ট\'ৰেজ ব্যৱহাৰ কৰিব পাৰেনে পৰীক্ষা কৰক।';

  @override
  String get custom_buttons => 'কাষ্টম বুটাম';

  @override
  String get custom_buttons_info =>
      'কাষ্টম বুটামেৰে Lua ক\'ড চলাওক। কেৱল বিশ্বাসযোগ্য ক\'ড যোগ কৰক';

  @override
  String get custom_buttons_edit => 'কাষ্টম বুটাম সম্পাদনা কৰক';

  @override
  String get custom_buttons_add => 'কাষ্টম বুটাম যোগ কৰক';

  @override
  String get custom_buttons_added => 'কাষ্টম বুটাম যোগ কৰা হ\'ল!';

  @override
  String get custom_buttons_delete => 'কাষ্টম বুটাম মচক';

  @override
  String get custom_buttons_text => 'বুটাম টেক্সট';

  @override
  String get custom_buttons_text_req => 'বুটাম টেক্সট প্ৰয়োজনীয়';

  @override
  String get custom_buttons_js_code => 'Lua ক\'ড';

  @override
  String get custom_buttons_js_code_req => 'Lua ক\'ড আৱশ্যক';

  @override
  String get custom_buttons_js_code_long => 'Lua ক\'ড (দীঘলীয়া প্ৰেছত)';

  @override
  String get custom_buttons_startup => 'Lua ক\'ড (আৰম্ভণিত)';

  @override
  String get custom_buttons_add_warning =>
      'এই বুটামে তলৰ Lua ক\'ড ভিডিঅ\' প্লেয়াৰত চলায়, যিয়ে আপোনাৰ ফাইল চাব আৰু প্ৰ\'গ্ৰাম চলাব পাৰে। এই লিংকৰ উৎসক বিশ্বাস কৰিলেহে যোগ কৰক।';

  @override
  String get enable_gpu_next => 'gpu-next সক্ষম কৰক (কেৱল Android)';

  @override
  String get enable_gpu_next_info => 'এক নতুন ভিডিঅ\' ৰেণ্ডাৰিং ইঞ্জিন';

  @override
  String get debanding => 'ডিবেণ্ডিং';

  @override
  String get debanding_none => 'নাই';

  @override
  String get use_yuv420p => 'YUV420P পিক্সেল ফৰমেট ব্যৱহাৰ কৰক';

  @override
  String get use_yuv420p_info =>
      'কিছুমান ভিডিঅ\' ক\'ডেকত ক\'লা স্ক্ৰীন ঠিক কৰিব পাৰে, গুণমানৰ মূল্যত প্ৰদৰ্শন উন্নত কৰিব পাৰে';

  @override
  String get audio_preferred_languages => 'পচন্দৰ ভাষা';

  @override
  String get audio_languages_help =>
      'একাধিক অডিঅ’ ট্ৰেক থকা ভিডিঅ’ এই ভাষাবোৰৰ ভিতৰত থকা প্ৰথমটোৰে আৰম্ভ হয়।';

  @override
  String get enable_audio_pitch_correction => 'অডিঅ\' পিচ সংশোধন সক্ষম কৰক';

  @override
  String get enable_audio_pitch_correction_info =>
      'দ্ৰুত গতিত অডিঅ\' উচ্চ-পিচ আৰু লেহেম গতিত নিম্ন-পিচ হোৱাৰ পৰা ৰোধ কৰে';

  @override
  String get audio_channels => 'অডিঅ\' চেনেলসমূহ';

  @override
  String get audio_channels_auto => 'স্বয়ং';

  @override
  String get audio_channels_auto_safe => 'স্বয়ং (সুৰক্ষিত)';

  @override
  String get audio_channels_mono => 'ম\'নো';

  @override
  String get audio_channels_stereo => 'ষ্টেৰিঅ\'';

  @override
  String get audio_channels_reverse_stereo => 'ওলোটা ষ্টেৰিঅ\'';

  @override
  String get volume_boost_cap => 'ভলিউম বুষ্ট কেপ';

  @override
  String get subtitle_delay => 'বিলম্ব';

  @override
  String get subtitle_timing => 'উপশিৰোনামৰ সময়';

  @override
  String get timing => 'সময়';

  @override
  String get audio_delay => 'অডিঅ\' বিলম্ব';

  @override
  String get audio_delay_subtitle =>
      'ছবিতকৈ শব্দ পিছত (ধনাত্মক) বা আগত (ঋণাত্মক) বজোৱা হয়। এটা খণ্ডৰ পৰা পৰৱৰ্তী খণ্ডলৈ ৰখা হয়।';

  @override
  String get subtitle_speed => 'গতি';

  @override
  String get tracks => 'ট্ৰেকসমূহ';

  @override
  String get playback_speed => 'প্লেবেকৰ গতি';

  @override
  String get shaders => 'শ্বেডাৰসমূহ';

  @override
  String get stats_toggle => 'পৰিসংখ্যা দেখুৱাওক/লুকুৱাওক';

  @override
  String stats_page(int page) {
    return 'পৰিসংখ্যা পৃষ্ঠা $page';
  }

  @override
  String get clear_shaders => 'শ্বেডাৰ আঁতৰাওক';

  @override
  String get video_fit => 'ফিট';

  @override
  String get calendar_info =>
      'তাৰিখ উৎস, Bangumi বা AniListৰ পৰা আহে। নাথাকিলে আগৰ প্ৰকাশৰ পৰা অনুমান কৰা হয়।';

  @override
  String in_n_day(Object days) {
    return '$days দিনত';
  }

  @override
  String in_n_days(Object days) {
    return '$days দিনত';
  }

  @override
  String get clear_library => 'পুথিভঁৰাল পৰিষ্কাৰ কৰক';

  @override
  String get clear_library_desc =>
      'সকলো মাংগা, এনিমে আৰু/বা উপন্যাস এণ্ট্ৰিসমূহ পৰিষ্কাৰ কৰিবলৈ নিৰ্বাচন কৰক';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$authorৰ $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'আনুষ্ঠানিক Trakt সংগ্ৰহ: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt সংগ্ৰহ: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$titleৰ ছিজন';
  }

  @override
  String get watch_order_select_source => 'ক্ৰমৰ উৎস';

  @override
  String get watch_order_incomplete => 'কিছুমান শিৰোনাম বাদ পৰি থাকিব পাৰে';

  @override
  String watch_order_season(int number) {
    return 'ছিজন $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'খণ্ড $number';
  }

  @override
  String get local_folder_structure => 'স্থানীয় ফ\'ল্ডাৰৰ গাঁথনি';

  @override
  String get local_folder => 'স্থানীয় ফ\'ল্ডাৰ';

  @override
  String get add_local_folder => 'স্থানীয় ফ\'ল্ডাৰ যোগ কৰক';

  @override
  String get rescan_local_folder =>
      'সকলো স্থানীয় ফ\'ল্ডাৰ এতিয়াই পুনৰ স্কেন কৰক';

  @override
  String get clear_local_library => 'স্থানীয় পুথিভঁৰাল পৰিষ্কাৰ কৰক';

  @override
  String get clear_local_library_desc =>
      'পুথিভঁৰালৰ পৰা স্থানীয় ফ\'ল্ডাৰ আৰু আৰ্কাইভ আঁতৰাওক';

  @override
  String get clear_local_library_msg =>
      'ইয়াৰ দ্বাৰা স্থানীয় প্ৰৱিষ্টিসমূহ পুথিভঁৰালৰ পৰা আঁতৰিব। ফ\'ল্ডাৰৰ শিৰোনামবোৰে পঢ়াৰ অগ্ৰগতি ৰাখে আৰু পৰৱৰ্তী স্কেনে সেইবোৰ পুনৰ যোগ নকৰে। ইমপৰ্ট কৰা শিৰোনামবোৰ এপে ৰখা ফাইলৰ কপিৰ সৈতে ডিলিট হয়; আপোনাৰ ফ\'ল্ডাৰৰ ফাইলবোৰ থাকি যায়।';

  @override
  String get custom => 'স্বনিৰ্বাচিত';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ সৃষ্টি কৰাত ব্যৰ্থ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'কভাৰ ছবি পঢ়াত ত্ৰুটি: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'মেটাডেটা পঢ়াত ত্ৰুটি: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'অধ্যায় কভাৰ পঢ়াত ত্ৰুটি: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'আৰ্কাইভ কভাৰ পঢ়াত ত্ৰুটি: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'স্থানীয় পুথিভঁৰাল পোৱাত ত্ৰুটি: $error';
  }

  @override
  String get export_metadata => 'মেটাডাটা এক্সপৰ্ট কৰক';

  @override
  String get exported => 'এক্সপৰ্ট কৰা হ\'ল';

  @override
  String failed_to_export_metadata(Object error) {
    return 'মেটাডেটা এক্সপৰ্ট কৰাত ব্যৰ্থ: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Cloudflare সমাধান চাৰ্ভাৰ আৰম্ভ নহ\'ল।';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare পৰীক্ষা। ছেটিং > উৎসত এটা বাইপাছ URL যোগ কৰক।';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker টোকেনৰ ম্যাদ উকলিল';
  }

  @override
  String get video_list_empty => 'ভিডিঅ\' তালিকা খালী';

  @override
  String get video_ended_early => 'ভিডিঅ\' সময়ৰ আগতে শেষ হ\'ল';

  @override
  String get show_controls => 'নিয়ন্ত্ৰণ দেখুৱাওক';

  @override
  String get hide_controls => 'নিয়ন্ত্ৰণ লুকুৱাওক';

  @override
  String could_not_launch_url(Object url) {
    return '$url খুলিব পৰা নগ\'ল';
  }

  @override
  String get text_align => 'পাঠ সংৰেখণ';

  @override
  String get text_align_left => 'বাওঁফালে মিলাওক';

  @override
  String get text_align_center => 'মাজত মিলাওক';

  @override
  String get text_align_right => 'সোঁফালে মিলাওক';

  @override
  String get text_align_justify => 'দুয়োফালে সমান কৰক';

  @override
  String get line_height => 'শাৰী উচ্চতা';

  @override
  String get show_scroll_percentage => 'স্ক্ৰ\'ল শতাংশ দেখুৱাওক';

  @override
  String get remove_extra_paragraph_spacing =>
      'অতিৰিक্ত অনুচ্ছেদ স্পেছিং আঁতৰাওক';

  @override
  String select_label_color(Object label) {
    return '$label ৰং নিৰ্বাচন কৰক';
  }

  @override
  String get default_user_agent => 'ডিফল্ট ব্যৱহাৰকাৰী এজেন্ট';

  @override
  String get forceLandscapeMode => 'ল্যান্ডস্কেপ মোড বাধ্য কৰক';

  @override
  String get remember_player_volume => 'ভলিউম মনত ৰাখক';

  @override
  String get picture_in_picture => 'পিকচাৰ-ইন-পিকচাৰ';

  @override
  String get pip_on_leave => 'এপ এৰিলে পিকচাৰ-ইন-পিকচাৰ';

  @override
  String get pip_on_leave_info =>
      'হোম স্ক্ৰীনলৈ গ\'লে ভিডিঅ\'টো সৰু উইণ্ড\'ত চলি থাকে';

  @override
  String get keep_audio_in_background => 'নেপথ্যত অডিঅ\' চলাই ৰাখক';

  @override
  String get keep_audio_in_background_info =>
      'ফোন লক কৰিলে বা পিকচাৰ-ইন-পিকচাৰ নোহোৱাকৈ এপ এৰিলে শব্দ চলি থাকে আৰু লক স্ক্ৰীনৰ পৰা নিয়ন্ত্ৰণ কৰিব পাৰি। অফ থাকিলে আপুনি ঘূৰি নহালৈ ভিডিঅ\' ৰৈ থাকে।';

  @override
  String get remember_player_volume_subtitle =>
      'প্ৰতিটো খণ্ড আগৰ খণ্ডটো শেষ হোৱা ভলিউমত আৰম্ভ কৰক';

  @override
  String get remember_player_brightness => 'উজ্জ্বলতা মনত ৰাখক';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS প্ৰদানকাৰী';

  @override
  String get tracked => 'ট্ৰেক কৰা';

  @override
  String get auth_unlock_msg => 'Tabiyomi আনলক কৰিবলৈ আপোনাৰ পৰিচয় প্ৰমাণ কৰক';

  @override
  String get app_locked => 'Tabiyomi লক কৰা আছে';

  @override
  String get authenticating => 'সত্যাপন কৰা হৈছে...';

  @override
  String get lock => 'লক কৰক';

  @override
  String get unlock => 'আনলক';

  @override
  String get reader_locked_hint =>
      'স্ক্ৰীন লক আছে। খুলিবলৈ স্পৰ্শ কৰি ধৰি ৰাখক, তাৰ পিছত তলাত টেপ কৰক।';

  @override
  String get security => 'নিৰাপত্তা';

  @override
  String get auth_to_change_security_setting =>
      'নিৰাপত্তা ছেটিং সলনি কৰিবলৈ আপোনাৰ পৰিচয় প্ৰমাণ কৰক';

  @override
  String get auth_locked_out =>
      'অত্যধিক চেষ্টা। অলপ অপেক্ষা কৰক, বা প্ৰথমে পাছক\'ডেৰে ডিভাইচ আনলক কৰক।';

  @override
  String get auth_failed =>
      'আপুনি বুলি সত্যাপন কৰিব পৰা নগ\'ল। পুনৰ চেষ্টা কৰক।';

  @override
  String get app_lock => 'এপ লক';

  @override
  String get app_lock_delay => 'এইসময়ৰ পিছত লক কৰক';

  @override
  String get app_lock_delay_immediately => 'এপ এৰি যোৱাৰ সময়ত';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n মিনিট দূৰত';
  }

  @override
  String get app_lock_delay_launch_only => 'কেৱল এপ আৰম্ভ হওঁতে';

  @override
  String get secure_screen => 'সুৰক্ষিত স্ক্ৰীন';

  @override
  String get secure_screen_subtitle => 'এপ ছুইচাৰত এপটো লুকুৱায়।';

  @override
  String get secure_screen_subtitle_android =>
      'এপ ছুইচাৰ, স্ক্ৰীণশ্বট আৰু স্ক্ৰীণ ৰেকৰ্ডিঙত এপটো লুকুৱায়।';

  @override
  String get secure_screen_never => 'কেতিয়াও নহয়';

  @override
  String get secure_screen_incognito => 'গোপন মোডত';

  @override
  String get secure_screen_always => 'সদায়';

  @override
  String get background_work => 'নেপথ্যৰ কাম';

  @override
  String get background_work_in_progress => 'কাম চলি আছে…';

  @override
  String get background_downloading => 'ডাউনলোড কৰি আছে';

  @override
  String get background_updating_library => 'পুথিভঁৰাল আপডেট কৰি আছে';

  @override
  String get background_restoring => 'বেকআপ পুনৰুদ্ধাৰ কৰি আছে';

  @override
  String get background_syncing => 'সিংক কৰি আছে';

  @override
  String get background_casting => 'টিভিত কাষ্ট হৈ আছে';

  @override
  String get background_cancel_downloads => 'ডাউনলোড বাতিল কৰক';

  @override
  String get background_stop_update => 'আপডেট বন্ধ কৰক';

  @override
  String get hide_notification_content => 'জাননীৰ বিষয়বস্তু লুকাওক';

  @override
  String get hide_notification_content_subtitle =>
      'জাননীয়ে ছিৰিজ বা অধ্যায়ৰ নাম নোলোৱাকৈ এপে কি কৰি আছে সেই কথা জনায়';

  @override
  String get require_biometric_or_device_credential =>
      'এপ খুলিবলৈ বায়\'মেট্ৰিক বা ডিভাইচৰ লক বিচাৰক';

  @override
  String get biometric_or_device_credential_not_available =>
      'এই ডিভাইচত বায়\'মেট্ৰিক সত্যাপন উপলব্ধ নহয়';

  @override
  String get app_lock_description =>
      'এপ খোলোঁতে, আৰু আপুনি ঠিক কৰা সময়ৰ পিছত ঘূৰি আহিলে আনলক কৰিবলৈ কয়।';

  @override
  String get keep_screen_on => 'স্ক্ৰীন অন ৰাখক';

  @override
  String get webtoon_side_padding => 'ৱেবটুনৰ কাষৰ পেডিং';

  @override
  String get show_page_gaps => 'পৃষ্ঠাৰ মাজৰ ফাঁক দেখুৱাওক';

  @override
  String get invert_colors => 'ৰং ওলোটাওক';

  @override
  String get grayscale => 'গ্ৰেস্কেল';

  @override
  String get brightness => 'উজ্জ্বলতা';

  @override
  String get video_filters => 'ভিডিঅ\' ফিল্টাৰ';

  @override
  String get video_filter_contrast => 'বৈপৰীত্য';

  @override
  String get video_filter_saturation => 'স্যাচুৰেশ্যন';

  @override
  String get video_filter_gamma => 'গামা';

  @override
  String get video_filter_hue => 'বৰ্ণ';

  @override
  String get volume => 'ভলিউম';

  @override
  String get contrast => 'বৈপৰীত্য';

  @override
  String get saturation => 'সংপৃক্ততা';

  @override
  String get navigation_layout => 'টেপ জ\'নৰ বিন্যাস';

  @override
  String get nav_layout_default => 'ডিফল্ট';

  @override
  String get nav_layout_l_shaped => 'L-আকৃতি';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'কাষ';

  @override
  String get nav_layout_right_and_left => 'সোঁ আৰু বাওঁ';

  @override
  String get nav_layout_disabled => 'অক্ষম';

  @override
  String get color_enhancements => 'ৰং উন্নতি';

  @override
  String get total => 'সৰ্বমুঠ';

  @override
  String get mean_per_title => 'প্ৰতিটো শিৰোনামৰ গড়';

  @override
  String get completion_rate => 'সম্পূৰ্ণ হোৱাৰ হাৰ';

  @override
  String get watching_time => 'চোৱাৰ সময়';

  @override
  String get reading_time => 'পঢ়াৰ সময়';

  @override
  String duration_days(int count) {
    return '$count দিন';
  }

  @override
  String duration_hours(int count) {
    return '$count ঘণ্টা';
  }

  @override
  String duration_minutes(int count) {
    return '$count মিনিট';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes মিনিট $seconds ছে.';
  }

  @override
  String get read_percentage => 'পঢ়াৰ শতাংশ';

  @override
  String get watched_percentage => 'চোৱাৰ শতাংশ';

  @override
  String get entries => 'শিৰোনাম';

  @override
  String get android_proxy_server_mihon => 'Android প্ৰক্সি চাৰ্ভাৰ (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon এক্সটেনশন ব্যৱহাৰ কৰিবলৈ লগা প্ৰক্সি চাৰ্ভাৰটো ডাউনলোড আৰু কনফিগাৰ কৰক';

  @override
  String get mihon_proxy_server => 'Mihon প্ৰক্সি চাৰ্ভাৰ';

  @override
  String get extension_server_intro_with_jre =>
      'Mihon এক্সটেনশন ব্যৱহাৰ কৰাৰ আগতে প্ৰক্সি চাৰ্ভাৰ বাণ্ডল ডাউনলোড কৰক। বাণ্ডলটোত JRE আৰু এক্সটেনশন চাৰ্ভাৰ JAR থাকে।';

  @override
  String get checking_files => 'ফাইল পৰীক্ষা কৰা হৈছে';

  @override
  String get files_installed => 'ফাইল ইনষ্টল কৰা আছে';

  @override
  String get files_missing => 'ফাইল নাই';

  @override
  String get update_files => 'ফাইল আপডেট কৰক';

  @override
  String get up_to_date => 'আপডেট হৈ আছে';

  @override
  String get detect_files_in_selected_folder =>
      'বাছনি কৰা ফ\'ল্ডাৰত ফাইল বিচাৰক';

  @override
  String get preparing_download => 'ডাউনলোড সাজু কৰা হৈছে...';

  @override
  String get install_location => 'ইনষ্টল কৰা স্থান';

  @override
  String get jre_executable => 'JRE এক্সিকিউটেবল';

  @override
  String get extension_server_jar => 'এক্সটেনশন চাৰ্ভাৰ JAR';

  @override
  String get installed_version => 'ইনষ্টল থকা সংস্কৰণ';

  @override
  String get latest_version => 'শেহতীয়া সংস্কৰণ';

  @override
  String get set_proxy_address => 'প্ৰক্সি ঠিকনা ছেট কৰক';

  @override
  String get no_newer_proxy_server_release_available =>
      'প্ৰক্সি চাৰ্ভাৰৰ কোনো নতুন সংস্কৰণ নাই।';

  @override
  String get could_not_check_proxy_server_updates =>
      'প্ৰক্সি চাৰ্ভাৰৰ আপডেট পৰীক্ষা কৰিব পৰা নগ\'ল।';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'ডাউনলোড কৰা বাণ্ডলত আশা কৰা ফাইলবোৰ নাই।';

  @override
  String get extension_server_files_ready => 'এক্সটেনশন চাৰ্ভাৰৰ ফাইল সাজু।';

  @override
  String get select_extension_server_folder =>
      'এক্সটেনশন চাৰ্ভাৰ ফ\'ল্ডাৰ বাছনি কৰক';

  @override
  String get selected_folder_does_not_exist => 'বাছনি কৰা ফ\'ল্ডাৰটো নাই।';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'বাছনি কৰা ফ\'ল্ডাৰত কোনো এক্সটেনশন চাৰ্ভাৰ ফাইল পোৱা নগ\'ল।';

  @override
  String get extension_server_files_linked =>
      'এক্সটেনশন চাৰ্ভাৰৰ ফাইল সংযুক্ত হ\'ল।';

  @override
  String get extension_server_action_failed =>
      'সেয়া নহ\'ল। আপোনাৰ সংযোগ আৰু ফ\'ল্ডাৰত লিখিব পাৰিনে পৰীক্ষা কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String get proxy_server_ip_hint =>
      'চাৰ্ভাৰ IP (যেনে, 10.0.0.5 বা https://example.com)';

  @override
  String get not_configured => 'কনফিগাৰ কৰা হোৱা নাই';

  @override
  String get stop => 'বন্ধ কৰক';

  @override
  String get webview => 'ৱেব ভিউ';

  @override
  String get website => 'ৱেবছাইট';

  @override
  String get sort_and_display => 'শাৰী কৰক আৰু প্ৰদৰ্শন';

  @override
  String get groups => 'গ্ৰুপ';

  @override
  String go_to_number(String number) {
    return '$numberলৈ যাওক';
  }

  @override
  String get go_to_chapter => 'অধ্যায়লৈ যাওক';

  @override
  String get go_to_episode => 'খণ্ডলৈ যাওক';

  @override
  String get number_word => 'নম্বৰ';

  @override
  String get go => 'যাওক';

  @override
  String get not_installed => 'ইনষ্টল কৰা নাই';

  @override
  String get read_more => 'অধিক';

  @override
  String get read_less => 'কম';

  @override
  String get tts => 'ডাঙৰকৈ পঢ়া';

  @override
  String get tts_speed => 'গতি';

  @override
  String get tts_pitch => 'পিচ';

  @override
  String get tts_read_on => 'পৰৱৰ্তী অধ্যায়লৈও পঢ়ি যাওক';

  @override
  String get tts_language => 'ভাষা';

  @override
  String get tts_stop => 'বন্ধ কৰক';

  @override
  String get tts_play => 'চলাওক';

  @override
  String get tts_pause => 'ৰখাওক';

  @override
  String get tts_previous => 'আগৰ বাক্য';

  @override
  String get tts_next => 'পৰৱৰ্তী বাক্য';

  @override
  String tts_error(String message) {
    return 'ডাঙৰকৈ পঢ়া বিফল: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'শব্দৰ অৰ্থৰ বাবে অভিধান ডাউনলোড কৰক ($size)';
  }

  @override
  String get story_so_far => 'এতিয়ালৈকে কাহিনী';

  @override
  String get bar_story => 'কাহিনী';

  @override
  String get story_who => 'এওঁ কোন?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'অধ্যায় $chapterলৈকে';
  }

  @override
  String story_first_seen(String chapter) {
    return 'প্ৰথমবাৰ অধ্যায় $chapterত দেখা গৈছিল';
  }

  @override
  String get story_up_to_page => 'এই পৃষ্ঠালৈকে';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'শেষবাৰ $weeks সপ্তাহ আগতে পঢ়া হৈছিল',
      one: 'শেষবাৰ $weeks সপ্তাহ আগতে পঢ়া হৈছিল',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'সকলো ঠাই';

  @override
  String get story_ask_more => 'আৰু সোধক';

  @override
  String get story_longer => 'দীঘলকৈ';

  @override
  String get story_nothing => 'এই পৃষ্ঠালৈকে ভিত্তি কৰিবলৈ কোনো পাঠ নাই';

  @override
  String story_sent(String service) {
    return '$service এ এই পৃষ্ঠালৈকে কিতাপখনৰ কিছু অংশ, ইয়াৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন পায়।';
  }

  @override
  String get story_sent_free =>
      'Google এ বিনামূলীয়া কীৰে পঠিওৱাখিনি নিজৰ সামগ্ৰী উন্নত কৰিবলৈ ব্যৱহাৰ কৰিব পাৰে।';

  @override
  String get tts_dialogue_voice => 'কথোপকথনৰ কণ্ঠ';

  @override
  String get tts_dialogue_voice_info =>
      'উদ্ধৃতি চিনৰ ভিতৰত থকা অংশৰ বাবে আন এটা কণ্ঠ';

  @override
  String get tts_dialogue_voice_off => 'এটা মাতেই সকলো পঢ়ে';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'অনুচ্ছেদ $current / $total';
  }

  @override
  String get tts_default => 'ডিফল্ট';

  @override
  String get tts_azure => 'Azure কণ্ঠ';

  @override
  String get tts_azure_about =>
      'আপোনাৰ নিজৰ বিনামূলীয়া কীৰে Ava, Andrew, 晓晓 আৰু 云希 ৰ দৰে স্বাভাৱিক কণ্ঠ';

  @override
  String get tts_azure_key => 'স্পীচ কী';

  @override
  String get tts_azure_region => 'অঞ্চল';

  @override
  String get tts_azure_check => 'পৰীক্ষা কৰক';

  @override
  String tts_azure_ok(int count) {
    return 'কীটোৱে কাম কৰে: $countটা কণ্ঠ উপলব্ধ।';
  }

  @override
  String tts_azure_usage(String used) {
    return 'এই মাহত: 500,000 বিনামূলীয়া আখৰৰ $usedটা';
  }

  @override
  String get tts_azure_help =>
      'Azure পৰ্টেলত এটা Speech ৰিছ\'ৰ্ছ সৃষ্টি কৰক; ইয়াৰ বিনামূলীয়া F0 টিয়াৰত মাহে 500,000 আখৰ পোৱা যায়।';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure ৰ কণ্ঠ উপলব্ধ নহয়, সেয়ে ছিষ্টেমৰ কণ্ঠই পঢ়িছে: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech এ কীটো নাকচ কৰিলে। কী আৰু অঞ্চল পৰীক্ষা কৰক।';

  @override
  String get azure_fail_refused =>
      'Azure Speech এ অনুৰোধটো নাকচ কৰিলে: কাৰণটো হ\'ল কী, অঞ্চল বা মাহটোৰ বিনামূলীয়া আখৰ।';

  @override
  String get azure_fail_limit => 'Azure Speech ৰ কোটা বা হাৰৰ সীমা পূৰ্ণ হ\'ল।';

  @override
  String get azure_fail_voice =>
      'Azure Speech এ অনুৰোধটো গ্ৰহণ নকৰিলে; কণ্ঠটো এই অঞ্চলত আছে নে পৰীক্ষা কৰক।';

  @override
  String get azure_fail_timeout => 'Azure Speech ৰ সময় উকলি গ\'ল।';

  @override
  String get azure_fail_network =>
      'Azure Speech লৈ সংযোগ কৰিব পৰা নগ\'ল। সংযোগ আৰু অঞ্চল পৰীক্ষা কৰক।';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech বিফল হ\'ল: $reason';
  }

  @override
  String get azure_fail_list =>
      'Azure Speech এ পঢ়িব নোৱাৰা তালিকা এখন পঠিয়ালে।';

  @override
  String get azure_fail_no_audio => 'Azure Speech এ কোনো অডিঅ\' নপঠিয়ালে।';

  @override
  String get azure_fail_key_removed => 'Azure Speech ৰ কীটো আঁতৰোৱা হ\'ল।';

  @override
  String get tts_fail_refused => 'ছিষ্টেমে পাঠটো গ্ৰহণ নকৰিলে।';

  @override
  String get tts_fail_no_voice => 'এই ডিভাইচত কোনো কণ্ঠ ইনষ্টল কৰা নাই।';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'অডিঅ\' ৰাখিব পৰা নগ\'ল: $reason';
  }

  @override
  String get tts_fail_read_audio => 'অডিঅ\' পঢ়িব পৰা নগ\'ল।';

  @override
  String tts_fail_play_audio(String reason) {
    return 'অডিঅ\' চলাব পৰা নগ\'ল: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'ফ\'ল্ডাৰত কোনো ছবি নাই: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'আৰ্কাইভত কোনো ছবি নাই: $path';
  }

  @override
  String get book_not_a_book => 'এইটো কিতাপৰ ফাইল নহয়';

  @override
  String get book_no_package => 'পেকেজ নথি নাই';

  @override
  String book_part_unreadable(String part) {
    return '$part পঢ়িব নোৱাৰি';
  }

  @override
  String image_not_loaded(String name) {
    return 'ছবি লোড নহ\'ল: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'দীঘল ষ্ট্ৰিপত জুম আউট বন্ধ';

  @override
  String get webtoon_double_tap_zoom_enabled => 'ৱেবটুনত ডাবল টেপ জুম';

  @override
  String get navigate_to_pan => 'লুটিওৱাৰ আগতে জুম কৰা পৃষ্ঠা সৰাওক';

  @override
  String get navigate_to_pan_subtitle =>
      'পৃষ্ঠা লুটিয়ালে প্ৰথমে জুম কৰা পৃষ্ঠাখনত আগবাঢ়ে';

  @override
  String get split_wide_pages => 'বহল পৃষ্ঠা ভাগ কৰক';

  @override
  String get dual_page_invert => 'কটা আধা পৃষ্ঠা ওলোটাওক';

  @override
  String get dual_page_rotate_to_fit => 'খাপ খুৱাবলৈ ঘূৰাওক';

  @override
  String get dual_page_rotate_to_fit_invert => 'ঘূৰোৱাৰ দিশ ওলোটাওক';

  @override
  String get double_page_single_first_page => 'প্ৰথম পৃষ্ঠা একক';

  @override
  String get double_page_single_first_page_subtitle =>
      'দ্বি-পৃষ্ঠা ম\'ডত প্ৰথম পৃষ্ঠাটো অকলে প্ৰদৰ্শন কৰক';

  @override
  String get double_page_auto => 'স্বয়ংক্ৰিয় দুটা পৃষ্ঠা';

  @override
  String get double_page_auto_subtitle =>
      'লেণ্ডস্কেপ ম\'ডত স্বয়ংক্ৰিয়ভাৱে দুটা পৃষ্ঠাৰ ম\'ডলৈ সলনি কৰক';

  @override
  String get landscape_zoom => 'লেণ্ডস্কেপত স্বয়ংক্ৰিয় জুম';

  @override
  String get zoom_start_position => 'জুম আৰম্ভ হোৱা স্থান';

  @override
  String get zoom_start_left => 'বাওঁফালে';

  @override
  String get zoom_start_right => 'সোঁফালে';

  @override
  String get zoom_start_center => 'মাজত';

  @override
  String get tapping_inversion => 'টেপ জ\'ন ওলোটোৱা';

  @override
  String get tapping_inversion_none => 'নাই';

  @override
  String get tapping_inversion_horizontal => 'অনুভূমিক';

  @override
  String get tapping_inversion_vertical => 'উলম্ব';

  @override
  String get tapping_inversion_both => 'দুয়োটা';

  @override
  String get flash_on_page_change => 'পৃষ্ঠা সলনিত ফ্লেশ্ব';

  @override
  String get flash_on_page_change_subtitle =>
      'AMOLED স্ক্ৰীনত ছবি ৰৈ যোৱা ৰোধ কৰে';

  @override
  String get flash_color => 'ফ্লেশ্বৰ ৰং';

  @override
  String get flash_color_black => 'ক\'লা';

  @override
  String get flash_color_white => 'বগা';

  @override
  String get flash_color_white_black => 'বগা আৰু ক\'লা';

  @override
  String get show_navigation_overlay_on_start => 'আৰম্ভণিত টেপ জ\'ন দেখুৱাওক';

  @override
  String get reader_hide_threshold => 'নিয়ন্ত্ৰণ লুকুওৱা স্ক্ৰ\'লৰ পৰিমাণ';

  @override
  String get reader_hide_threshold_highest => 'আটাইতকৈ কম (5 px)';

  @override
  String get reader_hide_threshold_high => 'কম (13 px)';

  @override
  String get reader_hide_threshold_low => 'বেছি (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'আটাইতকৈ বেছি (47 px)';

  @override
  String get error_no_pages_available => 'ত্ৰুটি: কোনো পৃষ্ঠা উপলব্ধ নাই';

  @override
  String get app_ui_scale => 'পাঠৰ আকাৰ';

  @override
  String get app_ui_scale_subtitle => 'পাঠ, বুটাম আৰু আইকন ডাঙৰ বা সৰু কৰে';

  @override
  String get allow_concurrent_downloads => 'একেলগে ডাউনলোডৰ অনুমতি দিয়ক';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'একেলগে কেইবাটাও উৎসৰ পৰা ডাউনলোড কৰক। প্ৰতিটো উৎসৰ পৰা তথাপি এবাৰত এটা অধ্যায়হে আহে।';

  @override
  String get download_delay => 'ডাউনলোডৰ বিৰতি';

  @override
  String get download_delay_subtitle =>
      'অফ। উৎসবোৰৰ ওপৰত চাপ কমাবলৈ অধ্যায়বোৰৰ মাজত অনিয়মিত দৈৰ্ঘ্যৰ অপেক্ষা যোগ কৰক।';

  @override
  String get save_search => 'সন্ধান সংৰক্ষণ কৰক';

  @override
  String get saved_searches => 'সংৰক্ষিত সন্ধান';

  @override
  String get enter_search_to_save_first =>
      'সংৰক্ষণ কৰিবলৈ প্ৰথমে এটা সন্ধান লিখক';

  @override
  String get no_saved_searches =>
      'এই উৎসৰ বাবে এতিয়াও কোনো সংৰক্ষিত সন্ধান নাই।\nএটা সন্ধান কৰক, তাৰ পিছত \"সন্ধান সংৰক্ষণ কৰক\" বাছনি কৰক।';

  @override
  String get source => 'উৎস';

  @override
  String get something_went_wrong => 'কিবা ভুল হ\'ল';

  @override
  String get failed_offline => 'ইণ্টাৰনেট সংযোগ নাই';

  @override
  String get failed_offline_advice =>
      'আপুনি পুনৰ সংযুক্ত হ\'লে ই নিজে নিজে ল\'ড হ\'ব।';

  @override
  String failed_not_answering(String name) {
    return '$nameএ সঁহাৰি দিয়া নাই';
  }

  @override
  String get failed_not_answering_advice =>
      'ই কিছু সময়ৰ বাবে বন্ধ থাকিব পাৰে। এই ডিভাইচত কোনো সমস্যা নাই।';

  @override
  String get startup_failed => 'Tabiyomi আৰম্ভ হ\'ব নোৱাৰিলে';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎসত কোনো ফলাফল নাই',
      one: '$countটা উৎসত কোনো ফলাফল নাই',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস লোড নহ\'ল',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$totalৰ ভিতৰত $doneটাই উত্তৰ দিলে';
  }

  @override
  String get no_titles_match => 'কোনো শিৰোনাম নিমিলে';

  @override
  String get search_by_hand => 'নিজে বিচাৰক';

  @override
  String get change_try_another_name => 'আন এটা নাম চেষ্টা কৰক';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎসত আন শিৰোনাম পোৱা গ’ল',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name আৰু $countটাই এতিয়াও বিচাৰি আছে';
  }

  @override
  String change_searching_one(String name) {
    return '$name এতিয়াও বিচাৰি আছে';
  }

  @override
  String change_newest(String date) {
    return 'নতুনতম $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list আৰু $last';
  }

  @override
  String change_only(String ranges) {
    return 'কেৱল $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'খণ্ড $number নাই';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'অধ্যায় $number নাই';
  }

  @override
  String change_has_episode(String number) {
    return 'আপোনাৰ খণ্ড $number আছে';
  }

  @override
  String change_has_chapter(String number) {
    return 'আপোনাৰ অধ্যায় $number আছে';
  }

  @override
  String change_at_episode(String number) {
    return 'আপুনি খণ্ড $numberত আছে';
  }

  @override
  String change_at_chapter(String number) {
    return 'আপুনি অধ্যায় $numberত আছে';
  }

  @override
  String get import_mode_title => 'ইয়াক কেনেকৈ ইমপৰ্ট কৰিব?';

  @override
  String get import_mode_message =>
      'এই বেকআপটো আপোনাৰ বৰ্তমান পুথিভঁৰালত মিলাওক, বা ইয়াৰে গোটেই পুথিভঁৰাল সলনি কৰক।';

  @override
  String get import_mode_keep_existing => 'একত্ৰিত কৰক';

  @override
  String get import_mode_keep_existing_subtitle =>
      'নতুন ছিৰিজ যোগ কৰে আৰু মিল থকাবোৰ আপডেট কৰে। আপোনাৰ বৰ্তমান পুথিভঁৰালৰ পৰা একো আঁতৰোৱা নহয়, আৰু ছেটিং আৰু এক্সটেনশন যেনেকৈ আছে তেনেকৈ থাকে।';

  @override
  String get import_mode_replace => 'সলনি কৰক';

  @override
  String get import_mode_replace_subtitle =>
      'বৰ্তমানৰ পুথিভঁৰাল ডিলিট কৰি এই বেকআপেৰে সলনি কৰে';

  @override
  String get replace_summary_title => 'পুথিভঁৰাল সলনি কৰিবলৈ সাজু';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'ই আপোনাৰ বৰ্তমানৰ গোটেই পুথিভঁৰাল ($currentCountটা ছিৰিজ) মচি এই বেকআপৰ $backupCountটা ছিৰিজেৰে সলনি কৰে। কেৱল ৰ\'ল বেক কৰিহে ঘূৰাব পাৰি।';
  }

  @override
  String get replace_summary_confirm => 'সলনি কৰক';

  @override
  String replace_result_message(Object count) {
    return 'আপোনাৰ পুথিভঁৰাল এই বেকআপৰ $countটা ছিৰিজেৰে সলনি কৰা হ\'ল।';
  }

  @override
  String get category_conflict_title => 'পূৰ্বৰ শ্ৰেণী পোৱা গ\'ল';

  @override
  String get category_conflict_message =>
      'বেকআপত এনে শ্ৰেণী আছে যিবোৰ আপোনাৰ ইতিমধ্যে আছে। টিক দিয়াবোৰে বেকআপৰ শিৰোনামবোৰ লয়; বাকীবোৰৰ শিৰোনাম শ্ৰেণী নোহোৱাকৈ আহিব।';

  @override
  String get source_conflict_title => 'উৎস পোৱা নগ\'ল';

  @override
  String get source_conflict_message =>
      'বেকআপৰ এই উৎসবোৰ কোনো ইনষ্টল কৰা এক্সটেনশনৰ সৈতে নিমিলে। মূল নামটো ৰাখক (কাম কৰা উৎস নোহোৱাকৈ ইমপৰ্ট হ\'ব), বা এই ছিৰিজবোৰ আপডেট হ\'ব পৰাকৈ ইনষ্টল কৰা এটা এক্সটেনশনলৈ স্থানান্তৰ কৰক।';

  @override
  String get source_conflict_keep => 'মূল নাম ৰাখক';

  @override
  String get import_summary_title => 'ইমপৰ্ট কৰিবলৈ সাজু';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChaptersটা নতুন অধ্যায়',
      one: '$newChaptersটা নতুন অধ্যায়',
    );
    return '$newSeriesটা নতুন ছিৰিজ, $updatedSeriesটা বৰ্তমান ছিৰিজ আপডেট হ\'ব, আৰু $_temp0 যোগ হ\'ব। আপোনাৰ পুথিভঁৰালৰ পৰা একো আঁতৰোৱা নহ\'ব।';
  }

  @override
  String get import_summary_confirm => 'ইমপৰ্ট কৰক';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novelsখন উপন্যাস',
      one: '$novelsখন উপন্যাস',
    );
    return 'এই বেকআপত $manga মাংগা, $anime এনিমে, $_temp0 আছে।';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countখন স্থানীয় কিতাপ',
      one: '$countখন স্থানীয় কিতাপ',
    );
    return '$_temp0।';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countখন স্থানীয় কিতাপ',
      one: '$countখন স্থানীয় কিতাপ',
    );
    return '$_temp0; ইয়াত ছেট আপ নকৰা ফ\'ল্ডাৰ: $folders।';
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
      other: '$newChaptersটা নতুন অধ্যায়',
      one: '$newChaptersটা নতুন অধ্যায়',
    );
    return '$newSeriesটা নতুন ছিৰিজ ইমপৰ্ট হ\'ল, $updatedSeriesটা বৰ্তমানৰ আপডেট হ\'ল, $_temp0 যোগ হ\'ল।';
  }

  @override
  String get roll_back => 'ৰ\'ল বেক কৰক';

  @override
  String get roll_back_confirm_message =>
      'এই সলনিৰ ঠিক আগতে লোৱা সুৰক্ষা স্নেপশ্বটলৈ আপোনাৰ পুথিভঁৰাল ঘূৰাই আনে, আৰু ই কৰা সকলো সলনি বাতিল হয়।';

  @override
  String get restore_without_safety_copy_title => 'কোনো সুৰক্ষা কপি নাই';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'আপোনাৰ বৰ্তমান পুথিভঁৰাল সংৰক্ষণ কৰিব পৰা নগ\'ল ($reason), সেয়ে এই পুনৰুদ্ধাৰ ঘূৰাই নিব নোৱাৰিব। তথাপি পুনৰুদ্ধাৰ কৰিবনে?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'তথাপি কৰক';

  @override
  String get roll_back_done => 'সলনিৰ আগৰ স্নেপশ্বটলৈ ৰ\'ল বেক কৰা হ\'ল।';

  @override
  String get roll_back_undo_description => 'ৰ\'ল বেক কৰাৰ আগতে';

  @override
  String get restoring_backup => 'পুথিভঁৰাল পুনৰুদ্ধাৰ কৰা হৈছে…';

  @override
  String get roll_back_last_change => 'শেষ সলনি ৰ\'ল বেক কৰক';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'স্ন্যাপশ্বট: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'ৰ\'ল বেক কৰিবলৈ $countটা শেহতীয়া সলনি আছে';
  }

  @override
  String get delete_source_title => 'উৎস আৰু ইয়াৰ শিৰোনাম মচক';

  @override
  String get delete_source_subtitle =>
      'এটা উৎস বাছনি কৰি পুথিভঁৰালত থকা ইয়াৰ সকলো শিৰোনাম, সেইবোৰৰ অধ্যায়, ডাউনলোড, ইতিহাস আৰু ট্ৰেকিংসহ আঁতৰাওক';

  @override
  String get delete_source_pick_title => 'মচিবলগীয়া উৎস বাছক';

  @override
  String get delete_source_empty => 'পুথিভঁৰালত কোনো উৎস পোৱা নগ\'ল।';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceName মচিবনে?';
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
      other: '$chapterCountটা অধ্যায়',
      one: '$chapterCountটা অধ্যায়',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCountটা ইতিহাস প্ৰৱিষ্টি',
      one: '$historyCountটা ইতিহাস প্ৰৱিষ্টি',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCountটা আপডেট প্ৰৱিষ্টি',
      one: '$updateCountটা আপডেট প্ৰৱিষ্টি',
    );
    return 'ই $mangaCountটা শিৰোনাম, $_temp0, $_temp1 আৰু $_temp2 স্থায়ীভাৱে মচিব। ট্ৰেকিং লিংকবোৰ থাকিব। ৰ\'ল বেকৰ বাহিৰে ইয়াক ঘূৰাই নিব নোৱাৰি।';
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
      other: '$chapterCountটা খণ্ড',
      one: '$chapterCountটা খণ্ড',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCountটা ইতিহাস প্ৰৱিষ্টি',
      one: '$historyCountটা ইতিহাস প্ৰৱিষ্টি',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCountটা আপডেট প্ৰৱিষ্টি',
      one: '$updateCountটা আপডেট প্ৰৱিষ্টি',
    );
    return 'ই $mangaCountটা শিৰোনাম, $_temp0, $_temp1 আৰু $_temp2 স্থায়ীভাৱে মচিব। ট্ৰেকিং লিংকবোৰ থাকিব। ৰ\'ল বেকৰ বাহিৰে ইয়াক ঘূৰাই নিব নোৱাৰি।';
  }

  @override
  String get delete_source_also_remove_extension =>
      'ইনষ্টল কৰা এক্সটেনশনো আঁতৰাওক';

  @override
  String get delete_source_keep_history => 'পঢ়াৰ ইতিহাস ৰাখক';

  @override
  String get delete_source_keep_downloads => 'ডাউনলোড ৰেকৰ্ড ৰাখক';

  @override
  String get delete_source_button => 'মচক';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$sourceName ৰ পৰা $mangaCountটা শিৰোনাম মচা হ\'ল।';
  }

  @override
  String delete_source_failed(String reason) {
    return 'উৎস মচিব পৰা নগ\'ল: $reason';
  }

  @override
  String get merge_manga_title => 'নকল শিৰোনাম একত্ৰিত কৰক';

  @override
  String get merge_manga_subtitle =>
      'একেটা উৎসৰ অধীনত একে নামৰ শিৰোনাম বিচাৰে, যেনে দুটা উৎস একত্ৰিত কৰাৰ পিছত, আৰু সেইবোৰ এটাত একত্ৰিত কৰে';

  @override
  String get merge_manga_none_found => 'সম্ভাব্য কোনো নকল শিৰোনাম পোৱা নগ\'ল।';

  @override
  String get merge_manga_pick_title => 'সম্ভাব্য নকল শিৰোনাম';

  @override
  String get merge_manga_choose_primary_title => 'আনবোৰ কোনটোত একত্ৰিত হ\'ব?';

  @override
  String get merge_manga_choose_primary_message =>
      'আপুনি বাছনি কৰাটোত বাকীবোৰ একত্ৰিত কৰা হয়।';

  @override
  String get merge_manga_button => 'একত্ৰিত কৰক';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '$countটা নকল শিৰোনাম $mangaName ত একত্ৰিত কৰা হ\'ল।';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'শিৰোনামবোৰ একত্ৰিত কৰিব পৰা নগ\'ল: $reason';
  }

  @override
  String get merge_preview_title => 'একত্ৰীকৰণ নিশ্চিত কৰক';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'আন প্ৰৱিষ্টিবোৰত $totalChaptersটা অধ্যায় পোৱা গ\'ল। $duplicateChaptersটা নকল আৰু বাদ দিয়া হ\'ব (পঢ়াৰ অগ্ৰগতি থকা কপিটো ৰখা হ\'ব); $keptChaptersটা যোগ হ\'ব। $duplicateTracksটা নকল ট্ৰেকিং লিংকো বাদ দিয়া হ\'ব।';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'আন প্ৰৱিষ্টিবোৰত $totalChaptersটা খণ্ড পোৱা গ\'ল। $duplicateChaptersটা নকল আৰু বাদ দিয়া হ\'ব (চোৱাৰ অগ্ৰগতি থকা কপিটো ৰখা হ\'ব); $keptChaptersটা যোগ হ\'ব। $duplicateTracksটা নকল ট্ৰেকিং লিংকো বাদ দিয়া হ\'ব।';
  }

  @override
  String get memory_overlay => 'মেমৰিৰ ব্যৱহাৰ দেখুৱাওক';

  @override
  String get memory_overlay_subtitle =>
      'এপে ব্যৱহাৰ কৰা মেমৰিৰ লাইভ তথ্য। ডিভাইচত সঠিকভাৱে নিৰীক্ষণ কৰিবলৈ: পুথিভঁৰাল স্ক্ৰল কৰোঁতে বা অধ্যায় পঢ়োঁতে লক্ষ্য কৰক।';

  @override
  String get error_reports => 'ত্ৰুটিৰ প্ৰতিবেদন';

  @override
  String get error_reports_subtitle =>
      'এপে ধৰা পেলোৱা ত্ৰুটিসমূহ আৰু ৰিপ\'ৰ্ট কৰাৰ উপায়';

  @override
  String get error_reports_empty => 'কোনো সমস্যা হোৱা নাই';

  @override
  String get error_reports_empty_hint =>
      'এপে ধৰা পেলোৱা ত্ৰুটিবোৰ ইয়াত ৰখা হয়, যাতে আপুনি ৰিপ\'ৰ্ট কৰিব পাৰে।';

  @override
  String get error_reports_likely_cause => 'সম্ভাব্য কাৰণ';

  @override
  String get error_cause_browser_check =>
      'উৎসটো Cloudflare ৰ পিছত আছে আৰু পৰীক্ষাত উত্তীৰ্ণ হ\'ব পৰা নগ\'ল। উৎসটো অন্তৰ্নিৰ্মিত ব্ৰাউজাৰত এবাৰ খুলিলে সাধাৰণতে ই ঠিক হয়।';

  @override
  String get error_cause_network =>
      'এপটোৱে নেটৱৰ্কলৈ সংযোগ কৰিব নোৱাৰিলে বা উৎসটো পোৱা নগ\'ল।';

  @override
  String get error_cause_timeout => 'এটা অনুৰোধৰ উত্তৰ আহিবলৈ বহুত সময় লাগিল।';

  @override
  String get error_cause_certificate =>
      'উৎসলৈ সুৰক্ষিত সংযোগ স্থাপন কৰিব পৰা নগ\'ল।';

  @override
  String get error_cause_nested_write =>
      'ডাটাবেছত লিখাৰ এটা কাম আন এটাৰ ভিতৰত চলিল। এইটো এপৰ বাগ, আপুনি কৰা কোনো কামৰ বাবে হোৱা নাই।';

  @override
  String get error_cause_database => 'ডাটাবেছে এটা কাৰ্য নাকচ কৰিলে।';

  @override
  String get error_cause_file =>
      'এটা ফাইল পঢ়িব বা লিখিব পৰা নগ\'ল, প্ৰায়ে ষ্ট\'ৰেজ অনুমতিৰ বাবে।';

  @override
  String get error_cause_image =>
      'এখন ছবি লোড কৰিব পৰা নগ\'ল। হয়তো উৎসটোক এনে হেডাৰ লাগে যিবোৰ এক্সটেনশনে পঠিওৱা নাই, বা লিংকটোৰ ম্যাদ উকলি গৈছে।';

  @override
  String get error_cause_unsupported =>
      'এপটোৱে বিচৰা কিবা এটা এই প্লেটফৰ্মত ৰূপায়ণ কৰা হোৱা নাই।';

  @override
  String get error_cause_assumption =>
      'এপটোৱে কিবা এটা আছে বুলি ধৰি লৈছিল, কিন্তু সেয়া নাছিল। এইটো এপৰ বাগ।';

  @override
  String get error_reports_report => 'GitHub ত ৰিপ\'ৰ্ট কৰক';

  @override
  String get error_reports_copy => 'কপি কৰক';

  @override
  String get error_reports_copied => 'ক্লিপব\'ৰ্ডলৈ কপি কৰা হ\'ল';

  @override
  String get clear => 'পৰিষ্কাৰ কৰক';

  @override
  String get error_reports_extension_failure =>
      'এইটো এটা এক্সটেনশনৰ পৰা আহিছে, Tabiyomi-ৰ পৰা নহয়। যিটো ৰিপজিটৰীৰ পৰা আপুনি এই উৎস ইনষ্টল কৰিছিল সেই ৰিপজিটৰীৰ পৰিচালকসকলে ইয়াক পৰিচালনা কৰে, সেয়েহে সমাধান তাতেই হ\'ব লাগিব। উৎসৰ নাম আৰু আপুনি কি খুলি আছিল, সেয়া তেওঁলোকক জনালে কামত আহিব।';

  @override
  String get error_reports_already_reported => 'ইতিমধ্যে ৰিপৰ্ট কৰা হৈছে';

  @override
  String get error_reports_expected_failure =>
      'এইটো সাধাৰণতে এপৰ নহয়, উৎস বা নেটৱৰ্কৰ সমস্যা: ম্যাদ উকলি যোৱা লিংক, বন্ধ হৈ থকা চাৰ্ভাৰ, বা বিচ্ছিন্ন হোৱা সংযোগ। আন ঠাইত ভালদৰে চলা উৎসত বাৰে বাৰে হ\'লেহে ৰিপ\'ৰ্ট কৰক।';

  @override
  String get share_unavailable_copied =>
      'শ্বেয়াৰ উপলব্ধ নহয়, ক্লিপব\'ৰ্ডলৈ কপি কৰা হ\'ল।';

  @override
  String get onboarding_title => 'Tabiyomi লৈ স্বাগতম';

  @override
  String get onboarding_language_title => 'আপোনাৰ ভাষা বাছক';

  @override
  String get onboarding_language_body =>
      'Tabiyomi এই ভাষাত দেখুওৱা হৈছে। পিছত চেহেৰাত ইয়াক সলনি কৰিব পাৰে।';

  @override
  String get onboarding_libraries_body =>
      'আপুনি যি পঢ়ে আৰু চায় সেয়া বাছক। বাকীখিনি লুকাই থাকে, আৰু পিছত ৰূপত সলনি কৰিব পাৰে।';

  @override
  String get onboarding_next => 'পৰৱৰ্তী';

  @override
  String get onboarding_restore => 'বেকআপ পুনৰুদ্ধাৰ কৰক';

  @override
  String get onboarding_pair => 'আন এটা ডিভাইচৰ সৈতে পেয়াৰ কৰক';

  @override
  String get onboarding_coming_from =>
      'আপুনি আগৰে পৰা Tabiyomi, Mangayomi বা Mihon ব্যৱহাৰ কৰে নেকি?';

  @override
  String get onboarding_open_files => 'ফাইল খোলক';

  @override
  String get onboarding_local_folder => 'ফ\'ল্ডাৰ যোগ কৰক';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ফ\'ল্ডাৰ ইতিমধ্যে ছেট আপ আছে',
      one: '$countটা ফ\'ল্ডাৰ ইতিমধ্যে ছেট আপ আছে',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'মাংগা, এনিমে আৰু উপন্যাস সকলো চলে। ভিতৰত কি আছে সেই অনুসৰি প্ৰতিটো শিৰোনাম সঠিক পুথিভঁৰাললৈ যায়।';

  @override
  String get onboarding_local_scanning => 'ফ\'ল্ডাৰ স্কেন কৰা হৈছে';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম পোৱা গ\'ল',
      one: '$countটা শিৰোনাম পোৱা গ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'ফ\'ল্ডাৰ আঁতৰাওক';

  @override
  String get onboarding_local_in_downloads =>
      'সেইটো এপৰ ডাউনলোড ফ\'ল্ডাৰ। ইয়াক যোগ কৰিলে এপে ইতিমধ্যে পৰিচালনা কৰা পুথিভঁৰালৰ এটা দ্বিতীয়, স্থানীয় কপি হয়।';

  @override
  String get onboarding_local_empty =>
      'একো পোৱা নগ\'ল। এটা মাংগা নহয়, আপোনাৰ মাংগা ফ\'ল্ডাৰবোৰ থকা ফ\'ল্ডাৰটো বাছনি কৰক।';

  @override
  String get onboarding_repo_failed =>
      'সেই ৰিপজিটৰী পঢ়িব পৰা নগ\'ল। ঠিকনা আৰু আপোনাৰ সংযোগ পৰীক্ষা কৰক।';

  @override
  String get onboarding_repo_title => 'উৎস যোগ কৰক';

  @override
  String get onboarding_body =>
      'Tabiyomi ৰ নিজা কোনো উৎস নাই। ঠিকনাৰে এটা ৰিপজিটৰী যোগ কৰক, বা আপোনাৰ ফাইল খোলক।';

  @override
  String get onboarding_add => 'ৰিপজিটৰী যোগ কৰক';

  @override
  String get onboarding_skip => 'এতিয়া বাদ দিয়ক';

  @override
  String get onboarding_continue => 'অব্যাহত ৰাখক';

  @override
  String get onboarding_later => 'আপুনি পিছত ছেটিঙৰ উৎসৰ অধীনত যোগ কৰিব পাৰিব।';

  @override
  String get onboarding_replay => 'স্বাগতম স্ক্ৰীন দেখুৱাওক';

  @override
  String get onboarding_replay_subtitle => 'প্ৰাৰম্ভিক ছেটআপ স্ক্ৰীন পুনৰ খোলক';

  @override
  String global_search_no_sources(String itemType) {
    return 'কোনো $itemType উৎস ইনষ্টল কৰা নাই।';
  }

  @override
  String get global_search_no_sources_hint =>
      'ব্ৰাউজৰ অধীনত এটা ৰিপজিটৰী যোগ কৰক, তাৰ পিছত তাৰ বাবে এটা এক্সটেনশন ইনষ্টল কৰক।';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস',
      one: '$countটা উৎস',
    );
    return 'ইয়াৰ বাবে আপোনাৰ $_temp0 আছে, কিন্তু কেৱল পিন কৰাবোৰতহে সন্ধান কৰা হয়।';
  }

  @override
  String get global_search_only_pinned_hint =>
      'এটা পিন কৰক, বা ছেটিং > উৎসত \"কেৱল পিন কৰা উৎস অন্তৰ্ভুক্ত কৰক\" অফ কৰক।';

  @override
  String get global_search_all_nsfw =>
      'ইয়াৰ বাবে আপোনাৰ সকলো উৎস NSFW হিচাপে চিহ্নিত আৰু লুকুওৱা হৈছে।';

  @override
  String get global_search_all_nsfw_hint =>
      'সেইবোৰত সন্ধান কৰিবলৈ ছেটিং > উৎসত NSFW উৎস অন কৰক।';

  @override
  String get related_titles => 'সম্পৰ্কিত';

  @override
  String get related_none => 'এই শীৰ্ষকৰ বাবে কোনো সম্পৰ্কিত বিষয় পোৱা নগ\'ল।';

  @override
  String get related_in_order => 'ক্ৰম অনুসৰি';

  @override
  String get related_same_story => 'একেটা কাহিনী';

  @override
  String get related_if_you_like => 'এইটো ভাল পালে';

  @override
  String get related_you_are_here => 'আপুনি ইয়াত আছে';

  @override
  String get related_in_your_library => 'আপোনাৰ পুথিভঁৰালত';

  @override
  String get related_seen => 'চোৱা হ\'ল';

  @override
  String get related_read => 'পঢ়া হ\'ল';

  @override
  String related_n_seen(int count) {
    return '$countটা চোৱা';
  }

  @override
  String related_n_read(int count) {
    return '$countটা পঢ়া';
  }

  @override
  String get relation_sequel => 'পৰৱৰ্তী অংশ';

  @override
  String get relation_prequel => 'পূৰ্বৱৰ্তী অংশ';

  @override
  String get relation_parent => 'মূল কাহিনী';

  @override
  String get relation_side_story => 'পাৰ্শ্ব কাহিনী';

  @override
  String get relation_spin_off => 'স্পিন-অফ';

  @override
  String get relation_alternative => 'বিকল্প সংস্কৰণ';

  @override
  String get auto_library_update => 'স্বয়ংক্ৰিয় পুথিভঁৰাল আপডেট';

  @override
  String get auto_library_update_never => 'কেতিয়াও নহয়';

  @override
  String get auto_library_update_12_hours => 'প্ৰতি ১২ ঘণ্টাত';

  @override
  String get auto_library_update_daily => 'দৈনিক';

  @override
  String get auto_library_update_2_days => 'প্ৰতি ২ দিনত';

  @override
  String get auto_library_update_weekly => 'সাপ্তাহিক';

  @override
  String get auto_library_update_wifi_only => 'কেৱল Wi-Fi ত';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'স্বয়ংক্ৰিয় আপডেট আৰু নেপথ্য পৰীক্ষাই Wi-Fi লৈ অপেক্ষা কৰে';

  @override
  String get library_update_restrictions => 'আপডেটৰ সময়ত এৰি যাওক';

  @override
  String get library_update_skip_ended =>
      'শেষ হৈছে, আৰু সকলো খণ্ড বা অধ্যায় ইয়াত আছে';

  @override
  String get library_update_skip_unread => 'নপঢ়া অধ্যায় থকা ছিৰিজ';

  @override
  String get library_update_skip_not_started => 'আৰম্ভ নকৰা ছিৰিজ';

  @override
  String get library_update_restrictions_subtitle =>
      'প্ৰতিটো পুথিভঁৰাল আপডেটত প্ৰযোজ্য। আপডেট এৰি যাবলৈ ছেট কৰা শ্ৰেণীসমূহো সম্পূৰ্ণ পুথিভঁৰাল আপডেট কৰোঁতে বাদ পৰে। শেষ হোৱা শিৰোনাম তথাপি মাহে এবাৰ চোৱা হয়।';

  @override
  String get library_update_restrictions_none => 'একো নাই';

  @override
  String get padding => 'পেডিং';

  @override
  String get page_mode => 'পৃষ্ঠা ম\'ড';

  @override
  String get single_page => 'একক পৃষ্ঠা';

  @override
  String get double_page => 'দুটা পৃষ্ঠা';

  @override
  String get speed => 'গতি';

  @override
  String get speed_slider => 'গতিৰ স্লাইডাৰ';

  @override
  String get speed_step => 'খোজ';

  @override
  String get speed_slowest => 'আটাইতকৈ লেহেমীয়া';

  @override
  String get speed_fastest => 'আটাইতকৈ দ্ৰুত';

  @override
  String get player_sleep => 'স্লীপ';

  @override
  String sound_chapter_of(int current, int total) {
    return '$totalৰ ভিতৰত অধ্যায় $current';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$totalৰ ভিতৰত $left বাকী';
  }

  @override
  String get sound_text_add => 'ইয়াৰ পাঠ যোগ কৰক';

  @override
  String get sound_text_none => 'এতিয়াও কোনো পাঠ নাই';

  @override
  String get sound_text_none_hint =>
      'অডিঅ\'ৰ কাষত থকা একে নামৰ চাবটাইটেল ফাইল নিজে নিজে লোৱা হয়।';

  @override
  String get sound_text_back => 'কণ্ঠলৈ উভতি যাওক';

  @override
  String get sound_text_bad => 'সেই ফাইলত কোনো পাঠ পোৱা নগ\'ল';

  @override
  String get sound_text_show => 'পাঠ দেখুৱাওক';

  @override
  String get sound_text_cover => 'বেটুপাত দেখুৱাওক';

  @override
  String get sound_text_replace => 'পাঠ সলনি কৰক';

  @override
  String get sound_text_remove => 'পাঠ আঁতৰাওক';

  @override
  String get sound_from_files => 'ফাইলছৰ পৰা';

  @override
  String get sound_listen_elsewhere =>
      'সংস্কৰণ 26 বা তাৰ পিছৰ iPhone বা Mac-এ কিতাপখনৰ EPUB বা TXT-ৰ সৈতে শুনিব পাৰে।';

  @override
  String get sound_listen_download => 'শুনিবলৈ প্ৰথমে অডিঅ’টো ডাউনল’ড কৰক';

  @override
  String get sound_listening_this => 'এই অধ্যায়টো শুনি থকা হৈছে';

  @override
  String sound_listening(int percent) {
    return 'শুনি থকা হৈছে · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'ভাষাটো সাজু কৰি থকা হৈছে · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% শুনা হ’ল';
  }

  @override
  String get sound_listen_go_on => 'শুনা অব্যাহত ৰাখক';

  @override
  String get sound_listen_stop => 'শুনা বন্ধ কৰক';

  @override
  String get sound_listen_no_match => 'এই শব্দত কিতাপখনৰ কথাবোৰ পোৱা নগ’ল';

  @override
  String get sound_listen_system => 'এই ডিভাইচে শুনিব নোৱাৰে';

  @override
  String get sound_listen_language => 'এই ডিভাইচে কিতাপখনৰ ভাষাত শুনিব নোৱাৰে';

  @override
  String get sound_listen_model_failed => 'ভাষাটো আনিব পৰা নগ’ল';

  @override
  String get sound_listen_sound => 'এই ফাইলৰ শব্দ পঢ়িব পৰা নগ’ল';

  @override
  String get sound_listen_book_bad => 'সেই কিতাপখন পঢ়িব পৰা নগ’ল';

  @override
  String get sound_listen_no_books =>
      'লাইব্ৰেৰী বা স্থানীয় ফ’ল্ডাৰত কোনো EPUB বা TXT কিতাপ নাই';

  @override
  String get background_listening => 'এখন কিতাপ শুনি থকা হৈছে';

  @override
  String get sound_position => 'স্থান';

  @override
  String sound_left_in_book(String time) {
    return 'কিতাপত $time বাকী';
  }

  @override
  String sound_left_in_file(String time) {
    return 'এই ফাইলত $time বাকী';
  }

  @override
  String get more_settings => 'অধিক ছেটিং';

  @override
  String get player_skip => 'স্কিপ';

  @override
  String get player_full => 'সম্পূৰ্ণ';

  @override
  String get theme_dark => 'ডাঠ';

  @override
  String get theme_light => 'উজ্জ্বল';

  @override
  String get theme_black => 'ক\'লা';

  @override
  String get theme_sepia => 'চেপিয়া';

  @override
  String get decrease => 'হ্ৰাস কৰক';

  @override
  String get increase => 'বৃদ্ধি কৰক';

  @override
  String get chapter_swipe_actions => 'অধ্যায় স্বাইপ কাৰ্য্য';

  @override
  String get chapter_swipe_start => 'সোঁফালে স্বাইপ কৰক';

  @override
  String get chapter_swipe_end => 'বাওঁফালে স্বাইপ কৰক';

  @override
  String get chapter_swipe_toggle_bookmark => 'বুকমাৰ্ক টগল কৰক';

  @override
  String get chapter_swipe_toggle_read => 'পঢ়া হৈছে বুলি টগল কৰক';

  @override
  String get chapter_swipe_download => 'ডাউনলোড';

  @override
  String get chapter_swipe_disabled => 'অক্ষম';

  @override
  String get update_errors => 'আপডেটৰ ত্ৰুটি';

  @override
  String get no_update_errors => 'আপডেটৰ কোনো ত্ৰুটি নাই';

  @override
  String get clear_all => 'সকলো মচক';

  @override
  String get dismiss => 'বন্ধ কৰক';

  @override
  String get previous_episode => 'আগৰ খণ্ড';

  @override
  String get clear_logs => 'লগ মচক';

  @override
  String get bold => 'ডাঠ';

  @override
  String get italic => 'হেলনীয়া';

  @override
  String get color_yellow => 'হালধীয়া';

  @override
  String get color_cyan => 'চায়ান';

  @override
  String get color_green => 'সেউজীয়া';

  @override
  String get color_orange => 'কমলা';

  @override
  String get continue_watching => 'চাই থাকক';

  @override
  String get search_your_anime => 'আপোনাৰ এনিমে বিচাৰক';

  @override
  String get category => 'শ্ৰেণী';

  @override
  String get hidden_categories => 'লুকুৱাই ৰখা শ্ৰেণী';

  @override
  String get new_category => 'নতুন শ্ৰেণী';

  @override
  String get local => 'স্থানীয়';

  @override
  String get tv_home_rows => 'শাৰী';

  @override
  String get genre_rows => 'ধৰণ অনুসৰি শাৰী';

  @override
  String get share_backup_file => 'Tabiyomi বেকআপ শ্বেয়াৰ কৰক';

  @override
  String get close => 'বন্ধ কৰক';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare বাইপাছ প্ৰক্সি';

  @override
  String get custom_doh_url => 'নিজা DoH URL';

  @override
  String get custom_doh_url_helper =>
      'DNS-over-HTTPS চাৰ্ভাৰৰ এটা https ঠিকনা, যেনে https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'কেৱল এনিমেৰ টিভি লেআউট';

  @override
  String get anime_only_beta => 'কেৱল এনিমে (বিটা)';

  @override
  String get tv_home_beta => 'টিভি হোম (বিটা)';

  @override
  String get tv_player_beta => 'টিভি প্লেয়াৰ (বিটা)';

  @override
  String get mark_as_read => 'পঢ়া বুলি চিহ্নিত কৰক';

  @override
  String get mark_as_unread => 'নপঢ়া বুলি চিহ্নিত কৰক';

  @override
  String get mark_as_seen => 'চোৱা বুলি চিহ্নিত কৰক';

  @override
  String get mark_as_unseen => 'নোচোৱা বুলি চিহ্নিত কৰক';

  @override
  String get mark_previous_as_seen => 'আগৰবোৰ চোৱা বুলি চিহ্নিত কৰক';

  @override
  String get mark_all_as_seen => 'সকলো চোৱা বুলি চিহ্নিত কৰক';

  @override
  String get marked_as_unread => 'নপঢ়া বুলি চিহ্নিত হ\'ল';

  @override
  String get marked_as_seen => 'চোৱা বুলি চিহ্নিত হ\'ল';

  @override
  String get marked_as_unseen => 'নোচোৱা বুলি চিহ্নিত হ\'ল';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম চোৱা বুলি চিহ্নিত',
      one: '$countটা শিৰোনাম চোৱা বুলি চিহ্নিত',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম নোচোৱা বুলি চিহ্নিত',
      one: '$countটা শিৰোনাম নোচোৱা বুলি চিহ্নিত',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'বুকমাৰ্ক';

  @override
  String get remove_bookmark => 'বুকমাৰ্ক আঁতৰাওক';

  @override
  String get previous_chapter => 'আগৰ অধ্যায়';

  @override
  String get pin => 'পিন কৰক';

  @override
  String get unpin => 'আনপিন কৰক';

  @override
  String get go_forward => 'আগলৈ যাওক';

  @override
  String get invert_selection => 'বাছনি ওলোটাওক';

  @override
  String get select_between => 'মাজৰখিনি বাছনি কৰক';

  @override
  String get show_password => 'পাছৱৰ্ড দেখুৱাওক';

  @override
  String get hide_password => 'পাছৱৰ্ড লুকুৱাওক';

  @override
  String get always_on_top => 'সদায় ওপৰত';

  @override
  String get mute => 'মিউট';

  @override
  String get unmute => 'আনমিউট';

  @override
  String get exit_fullscreen => 'সম্পূৰ্ণ স্ক্ৰীনৰ পৰা ওলাওক';

  @override
  String get play => 'চলাওক';

  @override
  String get pause => 'ৰখাওক';

  @override
  String get switch_tracker => 'ট্ৰেকাৰ সলনি কৰক';

  @override
  String get rename => 'নাম সলনি কৰক';

  @override
  String get show_category => 'শ্ৰেণী দেখুৱাওক';

  @override
  String get hide_category => 'শ্ৰেণী লুকুৱাওক';

  @override
  String get skip_updates => 'পুথিভঁৰাল আপডেট কৰোঁতে এৰি দিয়ক';

  @override
  String get show_repository => 'ৰিপজিটৰী দেখুৱাওক';

  @override
  String get hide_repository => 'ৰিপজিটৰী লুকুৱাওক';

  @override
  String get repository_not_answering => 'সঁহাৰি দিয়া নাই';

  @override
  String get repositories_note =>
      'এটা ঠিকনাই যথেষ্ট: তাত মাংগা, এনিমে আৰু উপন্যাসৰ বাবে যি আছে, সেয়া ব্ৰাউজত দেখা যায়';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা আপডেট',
      one: '$countটা আপডেট',
    );
    return '$_temp0';
  }

  @override
  String get show => 'দেখুৱাওক';

  @override
  String get set_as_default => 'ডিফল্ট হিচাপে ছেট কৰক';

  @override
  String get change_display_mode => 'প্ৰদৰ্শন মোড সলনি কৰক';

  @override
  String get activity => 'কাৰ্যকলাপ';

  @override
  String get continue_reading => 'চলাই যাওক';

  @override
  String get show_continue_shelf => '‘চলাই যাওক’ শাৰী দেখুৱাওক';

  @override
  String get show_active_filters => 'সক্ৰিয় ফিল্টাৰ দেখুৱাওক';

  @override
  String get excluded => 'বাদ দিয়া';

  @override
  String get remove_filter => 'ফিল্টাৰ আঁতৰাওক';

  @override
  String get current_chapter => 'বৰ্তমান অধ্যায়';

  @override
  String get current_episode => 'বৰ্তমানৰ খণ্ড';

  @override
  String get series => 'ছিৰিজ';

  @override
  String get chapters_read => 'পঢ়া অধ্যায়';

  @override
  String get read_or_seen => 'পঢ়া বা চোৱা';

  @override
  String get time_spent => 'কটোৱা সময়';

  @override
  String get search_settings => 'ছেটিং বিচাৰক';

  @override
  String get settings_changed_lately => 'শেহতীয়াকৈ সলনি হোৱা';

  @override
  String reading_mode_for(String name) {
    return '$nameৰ বাবে পঢ়া মোড';
  }

  @override
  String get use_default => 'ডিফল্ট ব্যৱহাৰ কৰক';

  @override
  String default_manga_is(String name) {
    return 'মাংগাৰ ডিফল্ট: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'দীঘল ষ্ট্ৰিপৰ ডিফল্ট: $name';
  }

  @override
  String get set_default_manga => 'মাংগাৰ ডিফল্ট কৰক';

  @override
  String get set_default_strip => 'দীঘল ষ্ট্ৰিপৰ ডিফল্ট কৰক';

  @override
  String get is_default_manga => 'এইটো মাংগাৰ ডিফল্ট';

  @override
  String get is_default_strip => 'এইটো দীঘল ষ্ট্ৰিপৰ ডিফল্ট';

  @override
  String get reading_mode_manga => 'মাংগাৰ পঢ়াৰ ম\'ড';

  @override
  String get reading_mode_strips => 'দীঘল ষ্ট্ৰিপৰ পঢ়াৰ ম\'ড';

  @override
  String get reading_mode_strips_info =>
      'ৱেবটুন, মানহৱা আৰু অতি ওখ পৃষ্ঠা থকা আনবোৰৰ বাবে';

  @override
  String get page_options => 'পৃষ্ঠাৰ বিকল্প';

  @override
  String get page_layout => 'পৃষ্ঠাৰ লেআউট আৰু জুম';

  @override
  String get all_reader_settings => 'ৰিডাৰৰ সকলো ছেটিং';

  @override
  String get undo => 'পূৰ্বাৱস্থালৈ নিয়ক';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ইতিহাসৰ পৰা $countটা আঁতৰোৱা হ\'ল',
      one: 'ইতিহাসৰ পৰা আঁতৰোৱা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get view => 'চাওক';

  @override
  String get page_color_white => 'বগা';

  @override
  String get page_color_black => 'ক\'লা';

  @override
  String get page_color_night => 'ৰাতি';

  @override
  String get page_color_sepia => 'ছেপিয়া';

  @override
  String get page_color_coffee => 'কফি';

  @override
  String get page_color_silver => 'ৰূপালী';

  @override
  String get page_color_graphite => 'গ্ৰেফাইট';

  @override
  String get page_color_mist => 'কুঁৱলী';

  @override
  String get page_color_paper => 'কাগজ';

  @override
  String get page_color_sky => 'আকাশ';

  @override
  String get page_color_mint => 'পুদিনা';

  @override
  String get page_color_honey => 'মৌ';

  @override
  String next_episode_in(int seconds) {
    return 'পিছৰ খণ্ড $seconds ছেকেণ্ডত';
  }

  @override
  String get stay_on_this_episode => 'এই খণ্ডতে থাকক';

  @override
  String get got_it => 'বুজিলোঁ';

  @override
  String get gesture_brightness =>
      'উজ্জ্বলতাৰ বাবে বাওঁফালে ওপৰলৈ বা তললৈ ছোৱাইপ কৰক';

  @override
  String get gesture_volume => 'ভলিউমৰ বাবে সোঁফালে ওপৰলৈ বা তললৈ ছোৱাইপ কৰক';

  @override
  String get gesture_double_tap_skip =>
      'পিছুৱাবলৈ বা আগুৱাবলৈ এফালে দুবাৰ টেপ কৰক';

  @override
  String get gesture_drag_seek => 'ভিডিঅ\'ত আগ-পিছ কৰিবলৈ কাষলৈ টানক';

  @override
  String get gesture_long_press_speed => 'খৰ কৰিবলৈ হেঁচি ধৰি ৰাখক';

  @override
  String get tap_to_continue => 'আগবাঢ়িবলৈ য\'তে-ত\'তে টেপ কৰক';

  @override
  String get empty_library_hint =>
      'ব্ৰাউজত এটা শিৰোনাম বিচাৰি পুথিভঁৰালত যোগ কৰক।';

  @override
  String get resume_all_downloads => 'সকলো ডাউনলোড পুনৰ আৰম্ভ কৰক';

  @override
  String get download_failed => 'বিফল';

  @override
  String get download_subtitles_missing => 'উপশিৰোনাম অনা নহ’ল';

  @override
  String get download_danmaku_missing => 'Danmaku অনা নহ’ল';

  @override
  String get download_extras_missing => 'উপশিৰোনাম আৰু danmaku অনা নহ’ল';

  @override
  String get download_all => 'সকলো ডাউনলোড কৰক';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা অধ্যায় শাৰীত',
      one: '$countটা অধ্যায় শাৰীত',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা খণ্ড শাৰীত',
      one: '$countটা খণ্ড শাৰীত',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titlesটা শিৰোনামৰ',
      one: '$titlesটা শিৰোনামৰ',
    );
    return '$_temp0 $chapters শাৰীত যোগ কৰা হ\'ল';
  }

  @override
  String n_selected(int count) {
    return '$countটা বাছনি কৰা হ\'ল';
  }

  @override
  String get settings_appearance_summary => 'থীম, পেলেট, নেভিগেচন, ফণ্ট';

  @override
  String get settings_novel_reader_summary =>
      'ফণ্ট, নিয়ন্ত্ৰণ, ডাঙৰকৈ পঢ়া, শব্দ সন্ধান';

  @override
  String get learning => 'শিকণ';

  @override
  String get settings_learning_summary => 'ভিডিঅ’, মাংগা আৰু কিতাপৰ শব্দ';

  @override
  String get learning_videos => 'ভিডিঅ’';

  @override
  String get learning_tap_word => 'শব্দ এটাত টিপক';

  @override
  String get learning_tap_word_info => 'ছাবটাইটেলত; ভিডিঅ’টো তেতিয়ালৈ ৰৈ থাকে';

  @override
  String get learning_line_buttons => 'বাক্যৰ বুটাম';

  @override
  String get learning_line_buttons_info =>
      'আগৰ বাক্য, আকৌ আৰু পিছৰ বাক্য, বাৰত';

  @override
  String get learning_hidden_line => 'লুকাই থকা বাক্য';

  @override
  String get learning_hidden_line_info => 'টিপি ধৰি ৰখালৈকে ঢকা থাকে';

  @override
  String get learning_second_subtitle => 'দ্বিতীয় ছাবটাইটেল';

  @override
  String get learning_plain_subtitles => 'নাম আৰু [শব্দ] এৰি দিয়ক';

  @override
  String get learning_hold_bubble => 'সংলাপ টিপি ধৰক';

  @override
  String get learning_hold_bubble_info => 'ইয়াৰ শব্দ পঢ়ি কাৰ্ডখন খোলে';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens এ ইয়াৰ শব্দ পঢ়ে, সেয়ে পৃষ্ঠাটো তালৈ পঠিওৱা হয়';

  @override
  String get learning_picture_reader => 'শব্দ পঢ়ে';

  @override
  String get learning_picture_reader_info => 'Google Lens লৈ ছবিখন পঠিওৱা হয়';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'এই iPhone',
      'ipad': 'এই iPad',
      'computer': 'এই কম্পিউটাৰ',
      'other': 'এই ডিভাইচ',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'কিতাপ';

  @override
  String get learning_hard_words => 'টান শব্দৰ ওপৰত অৰ্থ';

  @override
  String get learning_hard_words_info =>
      'আপুনি জনাবোৰতকৈ বিৰল ইংৰাজী শব্দৰ বাবে';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'আটাইতকৈ সুলভ $countString টা শব্দৰ বাহিৰত';
  }

  @override
  String get learning_story => 'এওঁ কোন, এতিয়ালৈকে কাহিনী';

  @override
  String get learning_story_info => 'আপোনাৰ AI ক সোধে, কেৱল আপোনাৰ পৃষ্ঠালৈকে';

  @override
  String get learning_words => 'শব্দ';

  @override
  String get settings_player_summary => 'প্লেবেক, উপশিৰোনাম, অডিঅ\', ডানমাকু';

  @override
  String get settings_downloads_summary => 'স্থান, স্থানীয় ফ\'ল্ডাৰ, ষ্ট\'ৰেজ';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu আৰু অন্যান্য';

  @override
  String get settings_browse_summary => 'এক্সটেনশন, ৰিপজিটৰী, নেটৱৰ্ক';

  @override
  String get settings_security_summary => 'এপ লক, সুৰক্ষিত স্ক্ৰীন';

  @override
  String get settings_about_summary => 'সংস্কৰণ, আপডেট, ত্ৰুটিৰ প্ৰতিবেদন';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes মিনিট বাকী';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'এতিয়াও ল\'ড হোৱা নাই: $names। ল\'ড কৰিবলৈ শিৰোনামটো খোলক।';
  }

  @override
  String get group_playback => 'প্লেবেক';

  @override
  String get group_subtitles => 'উপশিৰোনাম';

  @override
  String get group_screen => 'স্ক্ৰীন';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n ছে.';
  }

  @override
  String get group_network => 'নেটৱৰ্ক';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '$schemeৰে আৰম্ভ হোৱা এটা URL দিয়ক';
  }

  @override
  String get group_cleanup => 'চাফাই';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nটা শিৰোনাম আৰু ইতিহাস আঁতৰাবনে? ইয়াক ওভতাব নোৱাৰি।',
      one: '$nটা শিৰোনাম আৰু ইতিহাস আঁতৰাবনে? ইয়াক ওভতাব নোৱাৰি।',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'পুথিভঁৰালৰ ৰক্ষণাবেক্ষণ';

  @override
  String get group_diagnostics => 'নিদান';

  @override
  String get update_no_notes => 'ৰিলিজ টোকা নাই।';

  @override
  String update_download_failed(String error) {
    return 'ডাউনলোড বিফল: $error';
  }

  @override
  String get update_network_error => 'ডাউনলোড কৰোঁতে নেটৱৰ্ক ত্ৰুটি।';

  @override
  String get update_write_failed => 'APK ফাইল লিখিব পৰা নগ\'ল।';

  @override
  String get update_installed_version => 'ইনষ্টল কৰা';

  @override
  String get update_new_version => 'নতুন সংস্কৰণ';

  @override
  String update_published(String date) {
    return '$dateত প্ৰকাশিত';
  }

  @override
  String get update_pre_release => 'প্ৰি-ৰিলিজ';

  @override
  String get update_notes_features => 'নতুন';

  @override
  String get update_notes_fixes => 'সংশোধন';

  @override
  String get update_notes_other => 'উন্নতি';

  @override
  String get update_hint_install =>
      'এপটোৱে আপডেট ডাউনলোড কৰে, তাৰ পিছত Android এ ইনষ্টলেচন নিশ্চিত কৰিবলৈ ক\'ব। আপোনাৰ পুথিভঁৰাল একে থাকিব।';

  @override
  String get update_hint_browser =>
      'ৰিলিজ পৃষ্ঠাটো আপোনাৰ ব্ৰাউজাৰত খোল খাব: তাৰ পৰা আপোনাৰ ছিষ্টেমৰ ফাইলটো ডাউনলোড কৰি ইনষ্টল কৰক।';

  @override
  String get update_hint_ios =>
      'ৰিলিজ পৃষ্ঠাটো আপোনাৰ ব্ৰাউজাৰত খোল খায়: তাৰ পৰা .ipa ফাইলটো ডাউনলোড কৰক, তাৰ পিছত ছাইন কৰি ইনষ্টল কৰক।';

  @override
  String get update_downloading => 'ডাউনলোড হৈ আছে…';

  @override
  String get update_installing => 'ইনষ্টলাৰ খোলা হৈছে…';

  @override
  String get update_install_failed => 'ইনষ্টলাৰ খুলিব পৰা নগ\'ল।';

  @override
  String get update_browser_failed => 'ব্ৰাউজাৰ খুলিব পৰা নগ\'ল।';

  @override
  String get deselect_all => 'সকলো বাছনি আঁতৰাওক';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম আপডেট কৰিব পৰা নগ’ল',
      one: '$countটা শিৰোনাম আপডেট কৰিব পৰা নগ’ল',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'উৰ্ধ্বক্ৰম';

  @override
  String get sort_descending => 'অধঃক্ৰম';

  @override
  String get not_downloaded => 'ডাউনলোড কৰা হোৱা নাই';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম ট্ৰেকত',
      one: '$countটা শিৰোনাম ট্ৰেকত',
      zero: 'এতিয়াও একো ট্ৰেক কৰা নাই',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'কোনো ট্ৰেকাৰ সংযুক্ত নাই';

  @override
  String get no_tracker_connected_message =>
      'আপোনাৰ AniList, MyAnimeList বা Kitsu তালিকা ইয়াত চাওক।';

  @override
  String get edit_metadata => 'মেটাডেটা সম্পাদনা কৰক';

  @override
  String get group_app => 'এপ';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস',
      one: '$countটা উৎস',
      zero: 'কোনো উৎস নাই',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'অন: টিভি ৰিম\'টৰ বাবে বনোৱা প্লেয়াৰ। অফ: মূল প্লেয়াৰ।';

  @override
  String get anime_only_beta_subtitle =>
      'গোটেই এপত মাংগা আৰু উপন্যাস লুকুৱাওক। সকলো দেখুৱাবলৈ বন্ধ কৰক।';

  @override
  String download_queue_start_failed(String error) {
    return 'ডাউনলোডৰ শাৰী আৰম্ভ কৰিব পৰা নগ\'ল: $error';
  }

  @override
  String get group_interface => 'ইণ্টাৰফেচ';

  @override
  String get group_navigation => 'নেভিগেচন';

  @override
  String get tv_home_beta_subtitle =>
      'সমতল গ্ৰিডৰ সলনি শাৰীত সজোৱা এনিমে হোম (চাই থাকক, নতুন খণ্ড, শ্ৰেণী)';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'ঐচ্ছিক FlareSolverr বা Byparr ঠিকনা';

  @override
  String get cloudflare_bypass_proxy_message =>
      'এটা FlareSolverr বা Byparr এণ্ডপইণ্ট। বন্ধ কৰিবলৈ খালী ৰাখক।';

  @override
  String get tap_zone_menu => 'মেনু';

  @override
  String get tap_zone_previous => 'আগৰ';

  @override
  String get tap_zone_next => 'পিছৰ';

  @override
  String get back_to_series => 'ছিৰিজলৈ উভতি যাওক';

  @override
  String get keyboard_shortcuts => 'কীবৰ্ড চৰ্টকাট';

  @override
  String get shortcut_previous_page => 'আগৰ পৃষ্ঠা';

  @override
  String get shortcut_next_page => 'পিছৰ পৃষ্ঠা';

  @override
  String get shortcut_toggle_bars => 'বাৰ দেখুৱাওক বা লুকুৱাওক';

  @override
  String get shortcut_zoom_in => 'জুম ইন';

  @override
  String get shortcut_zoom_out => 'জুম আউট';

  @override
  String get shortcut_zoom_reset => 'পৃষ্ঠা খাপ খুৱাওক';

  @override
  String get shortcut_wheel_zoom => 'মাউছেৰে জুম কৰক';

  @override
  String get mouse_wheel => 'হুইল';

  @override
  String get shortcut_leave => 'ৰিডাৰৰ পৰা ওলাওক';

  @override
  String get shortcut_show => 'এই চৰ্টকাটবোৰ দেখুৱাওক';

  @override
  String get color_red => 'ৰঙা';

  @override
  String get color_blue => 'নীলা';

  @override
  String get color_opacity => 'অস্বচ্ছতা';

  @override
  String get volume_keys_paging => 'ভলিউম বুটামেৰে পৃষ্ঠা লুটিয়াওক';

  @override
  String get volume_keys_paging_ios =>
      'পঢ়োঁতে ভলিউম আধাত ৰখা হয় যাতে দুয়োটা বুটাম কাম কৰে, আৰু ওলাই গ\'লে আগৰ দৰে হয়।';

  @override
  String get volume_keys_inverted => 'ভলিউম বুটাম ওলোটাওক';

  @override
  String get reader_orientation => 'স্ক্ৰীনৰ দিশ';

  @override
  String get orientation_free => 'ডিভাইচ অনুসৰি';

  @override
  String get orientation_portrait => 'প\'ৰ্ট্ৰেইট';

  @override
  String get orientation_landscape => 'লেণ্ডস্কেপ';

  @override
  String get screen_brightness => 'স্ক্ৰীনৰ উজ্জ্বলতা';

  @override
  String get screen_brightness_system => 'চিষ্টেম অনুসৰি';

  @override
  String get shortcut_play_pause => 'চলাওক বা ৰখাওক';

  @override
  String shortcut_seek_back(int n) {
    return '$n ছেকেণ্ড পিছলৈ';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n ছেকেণ্ড আগলৈ';
  }

  @override
  String get shortcut_volume_up => 'ভলিউম বঢ়াওক';

  @override
  String get shortcut_volume_down => 'ভলিউম কমাওক';

  @override
  String get shortcut_mute => 'মিউট বা আনমিউট';

  @override
  String shortcut_skip_intro(int n) {
    return 'আৰম্ভণি এৰক ($n ছেকেণ্ড)';
  }

  @override
  String get shortcut_previous_frame => 'আগৰ ফ্ৰেম';

  @override
  String get shortcut_next_frame => 'পিছৰ ফ্ৰেম';

  @override
  String get shortcut_shaders => 'Anime4K শ্বেডাৰ';

  @override
  String get shortcut_shaders_off => 'শ্বেডাৰ বন্ধ';

  @override
  String get autoplay_next => 'পৰৱৰ্তী খণ্ড স্বয়ংক্ৰিয়ভাৱে চলাওক';

  @override
  String get autoplay_next_file => 'পৰৱৰ্তী ফাইল স্বয়ংক্ৰিয়ভাৱে চলাওক';

  @override
  String get autoplay_next_file_info => 'অডিঅ\'বুকত';

  @override
  String get next_file => 'পৰৱৰ্তী ফাইল';

  @override
  String get previous_file => 'পূৰ্বৱৰ্তী ফাইল';

  @override
  String next_file_in(int seconds) {
    return 'পিছৰ ফাইল $seconds ছেকেণ্ডত';
  }

  @override
  String get stay_on_this_file => 'এই ফাইলতে থাকক';

  @override
  String get sleep_file_end => 'ফাইলৰ শেষত';

  @override
  String get file_ended_early => 'ফাইলটো সময়ৰ আগতে শেষ হ\'ল';

  @override
  String get audio_track => 'অডিঅ\' ট্ৰেক';

  @override
  String track_number(int number) {
    return 'ট্ৰেক $number';
  }

  @override
  String skip_time(String time) {
    return '$time স্কিপ কৰক';
  }

  @override
  String get back_and_forward => 'পিছলৈ আৰু আগলৈ';

  @override
  String cast_unplayable_file(String device) {
    return '$device এ এই ফাইল চলাব নোৱাৰিলে';
  }

  @override
  String cast_play_on(String device) {
    return '$device ত চলাওক';
  }

  @override
  String get subtitle_preview_sample => 'যাত্ৰা চলি আছে।';

  @override
  String get text_style => 'শৈলী';

  @override
  String get code_editor => 'ক\'ড সম্পাদক';

  @override
  String get code_view_code => 'ক\'ড';

  @override
  String get code_view_test => 'পৰীক্ষা';

  @override
  String get code_view_console => 'কনছ\'ল';

  @override
  String get code_function => 'ফাংচন';

  @override
  String get code_page => 'পৃষ্ঠা';

  @override
  String get code_query => 'কুৱেৰী';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'চলাওক';

  @override
  String get code_executing => 'চলি আছে…';

  @override
  String get code_no_result => 'এতিয়ালৈকে কোনো ফলাফল নাই';

  @override
  String get code_no_result_message => 'এটা ফাংচন চলাই চাওক ই কি ঘূৰাই দিয়ে।';

  @override
  String get code_console => 'কনছ\'ল';

  @override
  String get code_no_logs => 'এতিয়ালৈকে কোনো লগ নাই';

  @override
  String get tv_empty_anime_library => 'আপোনাৰ এনিমে পুথিভঁৰাল খালী';

  @override
  String get tv_empty_anime_library_hint =>
      'আপোনাৰ হোম ভৰাবলৈ ব্ৰাউজৰ পৰা এনিমে যোগ কৰক';

  @override
  String get browse_anime => 'এনিমে ব্ৰাউজ কৰক';

  @override
  String get no_episodes_yet => 'এতিয়ালৈকে কোনো খণ্ড নাই';

  @override
  String get filler => 'ফিলাৰ';

  @override
  String get trailer => 'ট্ৰেইলাৰ';

  @override
  String get obsolete => 'পুৰণি';

  @override
  String get group_reading => 'পঢ়া';

  @override
  String get group_reading_watching => 'পঢ়া আৰু চোৱা';

  @override
  String get novel_reader => 'উপন্যাস ৰিডাৰ';

  @override
  String get all_languages => 'সকলো ভাষা';

  @override
  String get read_count => 'পঢ়া';

  @override
  String get watched_count => 'চোৱা';

  @override
  String get heard_count => 'শুনা হৈছে';

  @override
  String get unheard => 'শুনা হোৱা নাই';

  @override
  String get source_code_error_title => 'এই উৎসৰ ক\'ড চলা নাছিল';

  @override
  String source_code_error_failed(String what) {
    return '$what বিফল: আগবাঢ়িব পৰাকৈ স্ক্ৰীনে বিকল্প মান ল\'লে';
  }

  @override
  String get copy_error => 'কপি কৰক';

  @override
  String get error_copied => 'ত্ৰুটি কপি কৰা হ\'ল';

  @override
  String get no_categories_yet => 'এতিয়ালৈকে কোনো শ্ৰেণী নাই';

  @override
  String get no_categories_yet_message =>
      'আপুনি নিজে নাম দিয়া আৰু সজোৱা শ্ৰেণীত আপোনাৰ পুথিভঁৰাল ভাগ কৰক।';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'ৰিডাৰ আৰু প্লেয়াৰৰ কী সলনি কৰক';

  @override
  String get shortcut_reset_all => 'সকলো শ্বৰ্টকাট ৰিছেট কৰক';

  @override
  String get shortcut_press_key => 'বৰ্তমানবোৰ সলনি কৰিবলৈ এটা কী টিপক…';

  @override
  String shortcut_key_in_use(String action) {
    return 'ইতিমধ্যে ব্যৱহৃত: $action';
  }

  @override
  String get external_browser => 'বাহ্যিক লিংক ইয়াৰে খোলক';

  @override
  String get system_default => 'ছিষ্টেম ডিফল্ট';

  @override
  String get no_browsers_detected => 'কোনো ব্ৰাউজাৰ পোৱা নগ\'ল';

  @override
  String get on_this_device => 'এই ডিভাইচত';

  @override
  String get local_tracking => 'এই ডিভাইচত ট্ৰেক কৰক';

  @override
  String get local_tracking_desc =>
      'একাউণ্ট অবিহনে প্ৰতিটো ছিৰিজৰ স্থিতি, অগ্ৰগতি, স্ক\'ৰ আৰু তাৰিখ ইয়াতে ৰাখে। একো ক\'তো পঠিওৱা নহয়। বন্ধ কৰিলেও সংৰক্ষিত তথ্য থাকি যায়।';

  @override
  String get track_add_one => 'আৰু এটা';

  @override
  String get track_change_match => 'আন এটা প্ৰৱিষ্টি লিংক কৰক';

  @override
  String get track_remove => 'ইয়াত ট্ৰেক কৰা বন্ধ কৰক';

  @override
  String get track_remove_local_msg =>
      'ইয়াৰ স্থিতি, অগ্ৰগতি, স্ক\'ৰ আৰু তাৰিখ এই ডিভাইচৰ পৰা মচি পেলোৱা হ\'ব';

  @override
  String update_from_repo(String repo) {
    return '$repoৰ পৰা';
  }

  @override
  String get update_from_other_repo => 'আন এটা ৰিপজিটৰীৰ পৰা আপডেট কৰিবনে?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name $originৰ পৰা ইনষ্টল কৰা হৈছিল। সংস্কৰণ $version $otherৰ পৰা আহিছে: ইনষ্টল কৰাৰ পিছত $nameএ $otherৰ পৰা আপডেট ল\'ব। সেই ৰিপজিটৰীত বিশ্বাস থাকিলেহে আগবাঢ়ক।';
  }

  @override
  String get update_all_foreign => 'কিছুমান আপডেট আন এটা ৰিপজিটৰীৰ পৰা আহিছে';

  @override
  String get update_all_foreign_msg =>
      'আপডেট হোৱাৰ পিছত এই এক্সটেনশনসমূহে নতুন ৰিপজিটৰীৰ পৰা আপডেট ল\'ব। বিশ্বাস থাকিলেহে সেইবোৰ অন্তৰ্ভুক্ত কৰক।';

  @override
  String get update_all_skip_foreign => 'কেৱল নিজৰ ৰিপজিটৰীৰ পৰা';

  @override
  String get device_sync => 'আপোনাৰ ডিভাইচসমূহৰ মাজত সিংক';

  @override
  String get device_sync_host_section => 'এই ডিভাইচটো হ\'ষ্ট হিচাপে';

  @override
  String get device_sync_host => 'এই ডিভাইচত সিংক হ\'ষ্ট কৰক';

  @override
  String get device_sync_host_info =>
      'আপোনাৰ আন ডিভাইচবোৰ আপোনাৰ স্থানীয় নেটৱৰ্ক বা Tailscale-ৰ জৰিয়তে, এনক্ৰিপ্ট কৰি আৰু কেৱল পেয়াৰ হোৱাৰ পিছতহে, এই ডিভাইচৰ সৈতে সিংক হয়। সেইবোৰে সিংক কৰিব পৰাকৈ এই ডিভাইচত এপটো খুলি ৰাখক।';

  @override
  String device_sync_host_running(String port) {
    return 'প\'ৰ্ট $portত শুনি আছে';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'প\'ৰ্ট $taken ব্যৱহাৰ হৈ আছে, সেয়ে হ\'ষ্টে আপাততঃ $portত শুনি আছে। ই পুনৰ $takenলৈ ঘূৰি আহিলে পেয়াৰ কৰা ডিভাইচবোৰে ইয়াক আকৌ বিচাৰি পাব।';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'হ\'ষ্ট আৰম্ভ কৰিব পৰা নগ\'ল: $error';
  }

  @override
  String get device_sync_add_device => 'এটা ডিভাইচ যোগ কৰক';

  @override
  String get device_sync_paired_devices => 'পেয়াৰ কৰা ডিভাইচসমূহ';

  @override
  String get device_sync_no_paired =>
      'এতিয়ালৈকে কোনো ডিভাইচ পেয়াৰ কৰা হোৱা নাই';

  @override
  String device_sync_paired_on(String date) {
    return '$dateত পেয়াৰ কৰা হৈছিল';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name আঁতৰাব নেকি?';
  }

  @override
  String get device_sync_forget_message =>
      'এই ডিভাইচটোৱে তাক তৎক্ষণাত গ্ৰহণ কৰা বন্ধ কৰে। পিছত নতুন QR ক\'ডেৰে পুনৰ পেয়াৰ কৰিব পাৰি।';

  @override
  String get device_sync_join_section => 'এটা হ\'ষ্টত যোগদান কৰক';

  @override
  String get device_sync_join_info =>
      'সিংক হ\'ষ্ট কৰা ডিভাইচটোৰ সৈতে, বা আপোনাৰ নিজৰ সিংক চাৰ্ভাৰৰ সৈতে পেয়াৰ কৰক। ডিভাইচে ইয়াৰ QR ক\'ড “এটা ডিভাইচ যোগ কৰক”ৰ তলত দেখুৱায়।';

  @override
  String get device_sync_scan => 'হ\'ষ্টৰ QR ক\'ড স্কেন কৰক';

  @override
  String get device_sync_paste => 'এটা পেয়াৰিং লিংক পেষ্ট কৰক';

  @override
  String get device_sync_link => 'পেয়াৰিং লিংক';

  @override
  String get device_sync_link_invalid => 'এইটো পেয়াৰিং লিংক নহয়';

  @override
  String get device_sync_pair => 'পেয়াৰ কৰক';

  @override
  String get device_sync_link_title => 'এই ডিভাইচৰ সৈতে পেয়াৰ কৰিবনে?';

  @override
  String device_sync_link_message(String host) {
    return 'আপোনাৰ পুথিভঁৰাল, ইতিহাস আৰু ছেটিং $hostৰ সৈতে শ্বেয়াৰ কৰা হ\'ব। কেৱল আপোনাৰ নিজৰ ডিভাইচৰ সৈতেহে পেয়াৰ কৰক।';
  }

  @override
  String history_sync_trouble(String date) {
    return '$dateৰ পৰা সিংকে কাম কৰা নাই';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, পৃষ্ঠা $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, $totalৰ ভিতৰত পৃষ্ঠা $page';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, পঢ়া হ\'ল';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, চোৱা হ\'ল';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, পৰৱৰ্তী: $next';
  }

  @override
  String n_new(int count) {
    return '$countটা নতুন';
  }

  @override
  String next_named(String name) {
    return 'পৰৱৰ্তী: $name';
  }

  @override
  String get upcoming => 'আহিবলগীয়া';

  @override
  String get tomorrow => 'কাইলৈ';

  @override
  String get upcoming_episode => 'নতুন খণ্ড';

  @override
  String get upcoming_chapter => 'নতুন অধ্যায়';

  @override
  String release_out_not_at(String source) {
    return 'ওলাইছে, $source ত এতিয়াও নাই';
  }

  @override
  String get release_looking => 'বিচাৰি থকা হৈছে…';

  @override
  String get release_not_there => 'এতিয়াও তাত নাই';

  @override
  String get release_there => 'তাত আছে';

  @override
  String get release_other_sources => 'অন্য উৎস';

  @override
  String get release_no_other_source => 'আন কোনো উৎসত নাই';

  @override
  String get nothing_upcoming => 'এতিয়ালৈকে একো আশা কৰা হোৱা নাই';

  @override
  String get nothing_that_day => 'এই দিনত একো নাই';

  @override
  String get show_all_days => 'সকলো দিন দেখুৱাওক';

  @override
  String get no_fixed_day => 'কোনো নিৰ্দিষ্ট দিন নাই';

  @override
  String get no_dates_known => 'এতিয়াও কোনো তাৰিখ জনা নাই';

  @override
  String get around_this_day => 'এই দিনৰ আশে-পাশে';

  @override
  String last_on(String date) {
    return 'শেষবাৰ $dateত';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first আৰু $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'প্ৰায় প্ৰতি $n দিনত',
      one: 'প্ৰায় প্ৰতিদিনে',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'প্ৰায় প্ৰতি $n সপ্তাহত',
      one: 'প্ৰায় প্ৰতি সপ্তাহে',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'প্ৰায় প্ৰতি $n মাহত',
      one: 'প্ৰায় প্ৰতি মাহে',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'নতুন খণ্ড কেতিয়া আহে';

  @override
  String get when_new_chapters => 'নতুন অধ্যায় কেতিয়া আহে';

  @override
  String get release_worked_out => 'এপে নিজে উলিয়াব';

  @override
  String release_weekly(String day) {
    return 'প্ৰতি $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days, $timeত';
  }

  @override
  String release_from(String when, String source) {
    return '$when, $sourceৰ পৰা।';
  }

  @override
  String release_from_only(String source) {
    return '$sourceৰ পৰা।';
  }

  @override
  String release_calendar(String name) {
    return '$nameৰ কেলেণ্ডাৰ';
  }

  @override
  String release_next(String list) {
    return 'পৰৱৰ্তী: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$dateত $number';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, শেষৰ $countটা খণ্ডৰ পৰা অনুমান কৰা হৈছে। তাৰে $keptটা সেই দিনতে আহিছে';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, শেষৰ $countটা অধ্যায়ৰ পৰা অনুমান কৰা হৈছে। তাৰে $keptটা সেই দিনতে আহিছে';
  }

  @override
  String get release_chosen => 'মই বাছনি কৰা দিনত';

  @override
  String get release_none => 'আৰু একো নাহে';

  @override
  String get release_none_info =>
      '‘আহিবলগীয়া’ৰ পৰা আঁতৰে আৰু নতুন খবৰৰ বাবে আৰু বিচৰা নহয়';

  @override
  String get release_time => 'সময়';

  @override
  String get release_any_time => 'যিকোনো সময়ত';

  @override
  String get release_how_often => 'কিমান ঘনাই';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'প্ৰতি $n সপ্তাহত',
      one: 'প্ৰতি সপ্তাহে',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'প্ৰতি $n সপ্তাহত, $day';
  }

  @override
  String release_every_month(int n) {
    return 'প্ৰতি মাহৰ $n তাৰিখে';
  }

  @override
  String release_about(String time) {
    return 'প্ৰায় $time';
  }

  @override
  String get release_seems_over => 'আৰু একো অহাৰ আশা নাই';

  @override
  String get device_sync_pairing =>
      'পেয়াৰ কৰি আছে… হ\'ষ্টত এই ডিভাইচটো গ্ৰহণ কৰক';

  @override
  String get device_sync_paired => 'হ\'ষ্টৰ সৈতে পেয়াৰ হ\'ল';

  @override
  String get device_sync_wrong_code =>
      'ভুল ক\'ড। হ\'ষ্টত নতুন QR ক\'ড দেখুৱাই পুনৰ চেষ্টা কৰক।';

  @override
  String get device_sync_refused =>
      'হ\'ষ্টে এই ডিভাইচটো নাকচ কৰিলে, বা ক\'ডটোৰ ম্যাদ উকলিল।';

  @override
  String get device_sync_closed =>
      'হ\'ষ্টে এতিয়া নতুন ডিভাইচ গ্ৰহণ কৰা নাই। হ\'ষ্টত নতুন QR ক\'ড দেখুৱাই পুনৰ চেষ্টা কৰক।';

  @override
  String get device_sync_closed_by_codes =>
      'পাঁচটা ভুল ক\'ডৰ পাছত পেয়াৰিং বন্ধ কৰা হ\'ল।';

  @override
  String get device_sync_code_expired => 'এই ক’ডটোৰ ম্যাদ উকলিছে।';

  @override
  String get device_sync_new_code => 'নতুন ক\'ড';

  @override
  String get device_sync_unreachable =>
      'হ\'ষ্টলৈ উপনীত হ\'ব পৰা নগ\'ল। দুয়োটা ডিভাইচ একেটা নেটৱৰ্কত থাকিব লাগিব।';

  @override
  String get device_sync_invite_info =>
      'আনটো ডিভাইচত ছেটিং → বেকআপ আৰু সিংক → সিংক → কোনো ডিভাইচ বা চাৰ্ভাৰৰ সৈতে পেয়াৰ কৰক খুলি এই ক\'ডটো স্কেন কৰক, বা লিংকটো পেষ্ট কৰক। ই এবাৰ, 5 মিনিটৰ বাবে কাম কৰে।';

  @override
  String get device_sync_copy_link => 'লিংক কপি কৰক';

  @override
  String get device_sync_link_copied => 'লিংক কপি কৰা হ\'ল';

  @override
  String get device_sync_no_network =>
      'এই ডিভাইচটো কোনো স্থানীয় নেটৱৰ্কত নাই, গতিকে আন কোনো ডিভাইচে ইয়াক পাব নোৱাৰে।';

  @override
  String get device_sync_allow_title => 'এই ডিভাইচটোক অনুমতি দিব নেকি?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\"-এ এই ডিভাইচৰ সৈতে সিংক কৰিব বিচাৰে। ই আপোনাৰ হ\'লেহে অনুমতি দিয়ক।';
  }

  @override
  String get device_sync_allow => 'অনুমতি দিয়ক';

  @override
  String get device_sync_deny => 'নাকচ কৰক';

  @override
  String get device_sync_switch_title =>
      'এই ডিভাইচে কিহৰ সৈতে সিংক কৰে সলনি কৰিব নেকি?';

  @override
  String device_sync_switch_message(String server) {
    return 'এই ডিভাইচে $serverৰ সৈতে সিংক কৰা বন্ধ কৰে। ইয়াত বা তাত একো মচা নহয়।';
  }

  @override
  String device_sync_with_host(String server) {
    return '$serverত থকা হ\'ষ্টৰ সৈতে সিংক কৰা হৈছে';
  }

  @override
  String get device_sync_with_this_device =>
      'এই ডিভাইচৰ হ\'ষ্টৰ সৈতে সিংক কৰা হৈছে';

  @override
  String get device_sync_leave => 'হ\'ষ্টৰ সৈতে সিংক বন্ধ কৰক';

  @override
  String get stop_syncing => 'ছিংক বন্ধ কৰক';

  @override
  String get device_sync_stop_host_title => 'হ\'ষ্টিং বন্ধ কৰিব নেকি?';

  @override
  String get stop_hosting => 'হ’ষ্টিং বন্ধ কৰক';

  @override
  String get device_sync_stop_host_message =>
      'ই পুনৰ অন নোহোৱালৈকে আপোনাৰ আন ডিভাইচবোৰে সিংক কৰিব নোৱাৰে। হ\'ষ্টে সংৰক্ষণ কৰা বস্তুবোৰ এই ডিভাইচতে থাকে।';

  @override
  String get device_sync_scan_hint => 'কেমেৰাটো হ\'ষ্টৰ QR ক\'ডৰ ফালে ধৰক';

  @override
  String get device_sync_no_camera => 'ইয়াত কেমেৰা ব্যৱহাৰ কৰিব নোৱাৰি';

  @override
  String get device_sync_camera_off => 'কেমেৰাৰ অনুমতি অফ আছে';

  @override
  String sync_refused(String what) {
    return '$whatৰ বাবে সিংক নাকচ কৰা হ\'ল। Tabiyomi আৰু সিংক চাৰ্ভাৰ আপডেট কৰক, তাৰ পিছত পুনৰ চেষ্টা কৰক।';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'এই বস্তুবোৰ সিংক কৰিবলৈ অতি দীঘল আৰু বাদ দিয়া হ\'ল: $items';
  }

  @override
  String get missing_chapters_title => 'বাদ পৰা অধ্যায়সমূহ';

  @override
  String get missing_episodes_title => 'বাদ পৰা খণ্ডসমূহ';

  @override
  String get missing_chapters_info =>
      'এই ছিৰিজৰ কোনো অধ্যায়তে এই নম্বৰবোৰ নাই। উৎসত হয়তো এইবোৰ নাই, বা বেলেগ ধৰণে নম্বৰ দিয়া হৈছে।';

  @override
  String get missing_episodes_info =>
      'এই ছিৰিজৰ কোনো খণ্ডত এই নম্বৰবোৰ নাই। উৎসত হয়তো এইবোৰ নাই, বা বেলেগ ধৰণে নম্বৰ দিয়া হৈছে।';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'অধ্যায় $numbers বাদ পৰিছে',
      one: 'অধ্যায় $numbers বাদ পৰিছে',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'পৰৱৰ্তী অধ্যায় $chapter।';
  }

  @override
  String get warn_missing_chapters => 'বাদ পৰা অধ্যায়ৰ বিষয়ে সতৰ্ক কৰক';

  @override
  String get warn_missing_chapters_subtitle =>
      'পৰৱৰ্তী অধ্যায়লৈ যোৱাৰ আগতে, ই কোনবোৰ অধ্যায় নম্বৰ এৰি যায় কওক।';

  @override
  String get danmaku => 'ডানমাকু';

  @override
  String get danmaku_failed => 'মন্তব্য লোড নহ\'ল। পুনৰ চেষ্টা কৰিবলৈ টেপ কৰক।';

  @override
  String get show_danmaku => 'ডানমাকু দেখুৱাওক';

  @override
  String get show_danmaku_subtitle =>
      'উৎস বা অন্য ছাইটৰ পৰা ওপৰত ভাহি যোৱা মন্তব্য';

  @override
  String get danmaku_outline => 'বাহ্যৰেখা';

  @override
  String get danmaku_outline_none => 'নাই';

  @override
  String get danmaku_size => 'আকাৰ';

  @override
  String get danmaku_area => 'অঞ্চল';

  @override
  String get danmaku_density => 'ঘনত্ব';

  @override
  String get danmaku_hide_spam => 'স্পাম লুকুৱাওক';

  @override
  String get danmaku_hide_types => 'মন্তব্যৰ প্ৰকাৰ লুকুৱাওক';

  @override
  String get danmaku_scrolling => 'চলন্ত';

  @override
  String get danmaku_top => 'ওপৰত';

  @override
  String get danmaku_bottom => 'তলত';

  @override
  String get danmaku_repeats => 'পুনৰাবৃত্তি';

  @override
  String get include_danmaku => 'ডানমাকুও লওক';

  @override
  String get downloading_file => 'ফাইল ডাউনলোড হৈ আছে…';

  @override
  String get file_not_downloaded =>
      'ফাইলটো ডাউনলোড কৰিব পৰা নগ\'ল। সংযোগ পৰীক্ষা কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String book_file_missing(String folder) {
    return 'ফাইলটো “$folder” ত নাই: ইয়াক স্থানান্তৰ, পুনৰ নামকৰণ বা মচা হৈছে।';
  }

  @override
  String local_title_missing(String folder) {
    return 'ইয়াৰ ফাইলবোৰ “$folder” ত নাই: সেইবোৰ স্থানান্তৰ, পুনৰ নামকৰণ বা মচা হৈছে। আপোনাৰ অগ্ৰগতি ৰখা আছে।';
  }

  @override
  String get local_missing_badge => 'নাই';

  @override
  String get add_new_books_to => 'নতুন কিতাপ ইয়াত যোগ কৰক';

  @override
  String get keep_books_downloaded_tip =>
      'ঠাই ৰাহি কৰিবলৈ iCloud Drive ত থকা কিতাপ এই ডিভাইচৰ পৰা আঁতৰোৱা হ\'ব পাৰে আৰু খুলিলে পুনৰ ডাউনলোড হয়। ইয়াত ৰাখিবলৈ ফাইল এপত ফ\'ল্ডাৰটো স্পৰ্শ কৰি ধৰি ৰাখক আৰু “ডাউনলোড কৰি ৰাখক” বাছনি কৰক।';

  @override
  String book_not_added(String folder) {
    return '“$folder” লৈ সংযোগ কৰিব পৰা নাই, সেয়ে একো যোগ কৰা নহ\'ল। ছেটিং, ডাউনলোড আৰু ষ্ট\'ৰেজত ফ\'ল্ডাৰটো পুনৰ বাছনি কৰক।';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'এই ডিভাইচত নাই: “$folder” ফ\'ল্ডাৰটো ইয়াত ছেট আপ কৰা নাই। ইয়াক ধাৰণ কৰা ফ\'ল্ডাৰটো যোগ কৰিলে ই খোল খাব।';
  }

  @override
  String get book_still_downloading =>
      'iCloud এ এতিয়াও ফাইলটো ডাউনলোড কৰি আছে। অলপ পিছত পুনৰ চেষ্টা কৰক।';

  @override
  String get local_icloud_download_failed =>
      'iCloud এ এই কিতাপখন ডাউনলোড কৰিব নোৱাৰিলে। সংযোগ পৰীক্ষা কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String book_downloading(String name, String size) {
    return '$name ডাউনলোড হৈ আছে ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name ডাউনলোড হৈ আছে…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format কিতাপ সমৰ্থিত নহয়: $message';
  }

  @override
  String get set_up_folders => 'ফ\'ল্ডাৰ ছেট আপ কৰক';

  @override
  String get repick_folder => 'ফ\'ল্ডাৰ পুনৰ বাছনি';

  @override
  String book_already_there(String names) {
    return 'আপোনাৰ কিতাপৰ ফ\'ল্ডাৰত ইতিমধ্যে আছে: $names';
  }

  @override
  String get import_volumes_title => 'এটা শিৰোনামৰে খণ্ডবোৰ নেকি?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'এই $countটা ফাইল “$name” ৰ ভলিউম যেন লাগে। সেইবোৰ এটা শিৰোনাম হিচাপে যোগ কৰক, বা পৃথক কিতাপ হিচাপে ৰাখক।';
  }

  @override
  String get import_volumes_one => 'এটা শিৰোনাম';

  @override
  String get import_volumes_separate => 'পৃথক কিতাপ';

  @override
  String delete_local_files_msg(String files) {
    return '$files ইয়াৰ ফ\'ল্ডাৰৰ পৰা মচা হ\'ব। ফ\'ল্ডাৰটো ভাগ কৰা প্ৰতিটো ডিভাইচৰ পৰা ই আঁতৰি যাব, আৰু ইয়াক ঘূৰাই আনিব নোৱাৰি।';
  }

  @override
  String get added_to_library => 'পুথিভঁৰালত যোগ হ\'ল';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countখন কিতাপ যোগ হ\'ল',
      one: '$countখন কিতাপ যোগ হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return '$name যোগ কৰা হৈছে…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name খুলিব পৰা নগ\'ল: $reason';
  }

  @override
  String get pick_folder_hint =>
      'বাছনি স্ক্ৰীনত বিচৰা ফ\'ল্ডাৰটোৰ ভিতৰলৈ যাওক, তাৰ পিছত “খোলক” ত টেপ কৰক';

  @override
  String get folders_unavailable => 'এই ইনষ্টলত ফ\'ল্ডাৰ বাছনি কৰিব নোৱাৰি';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'আপোনাৰ ছাইনিং সেৱাই Tabiyomi ক $signed হিচাপে ছাইন কৰিছে, আনহাতে এপটোৰ নিজৰ ID হ\'ল $bundle। দুয়োটা মিলিলেহে iOS এ এপক ফ\'ল্ডাৰ আৰু ফাইল পোনপটীয়াকৈ খুলিবলৈ দিয়ে, সেয়ে ইয়াত ফ\'ল্ডাৰ বাছনি কৰিব নোৱাৰি আৰু ফাইল এপৰ পৰা Tabiyomi ত কিতাপ খোলাটো বিফল হয়। তাৰ সলনি কিতাপবোৰ Tabiyomi ৰ নিজৰ ফ\'ল্ডাৰত ৰাখক (Files › On My iPhone › Tabiyomi › local), যিটো ই নিজে পঢ়ে, বা ইমপৰ্টেৰে যোগ কৰক।';
  }

  @override
  String get show_in_files => 'ফাইল এপত দেখুৱাওক';

  @override
  String get remove_from_library => 'পুথিভঁৰালৰ পৰা আঁতৰাওক';

  @override
  String get delete_file_everywhere => 'সকলোতে ফাইল মচক';

  @override
  String local_files_not_deleted(String titles) {
    return 'কিছুমান ফাইল মচিব পৰা নগ\'ল, সেয়ে এইবোৰ পুথিভঁৰালত থাকিব: $titles';
  }

  @override
  String get keep_on_this_device => 'এই ডিভাইচত ৰাখক';

  @override
  String get also_delete_downloads => 'সেইবোৰৰ ডাউনলোড কৰা ফাইলো মচক';

  @override
  String get backup_restored => 'বেকআপ পুনৰুদ্ধাৰ হ\'ল';

  @override
  String get app_lock_turned_off_no_passcode =>
      'এপ লক অফ: এই ডিভাইচত ইয়াক আনলক কৰিবলৈ আৰু কোনো পাছক\'ড বা বায়\'মেট্ৰিক নাই।';

  @override
  String get photos_access_denied =>
      'Tabiyomi য়ে ফটোত যোগ কৰিব নোৱাৰে। ছেটিং > গোপনীয়তা আৰু সুৰক্ষা > ফটোত অনুমতি দিয়ক।';

  @override
  String get picture_not_saved => 'ছবিখন সংৰক্ষণ কৰিব পৰা নগ\'ল';

  @override
  String get picture_not_available => 'ছবিখন এতিয়াও লোড হোৱা নাই';

  @override
  String get downloads_stay_where_they_are =>
      'এতিয়ালৈ কৰা ডাউনলোডবোৰ যি ফ\'ল্ডাৰত আছে তাতে থাকিব। ফ\'ল্ডাৰটো থকালৈকে এপে সেইবোৰ তাতে বিচাৰি পায় আৰু মচে। নতুন ডাউনলোড নতুন ফ\'ল্ডাৰলৈ যাব।';

  @override
  String get mark_previous_as_read => 'আগৰবোৰ পঢ়া বুলি চিহ্নিত কৰক';

  @override
  String get already_downloaded_or_queued =>
      'ইতিমধ্যে ডাউনলোড কৰা বা শাৰীত আছে';

  @override
  String get no_unread_to_download => 'ডাউনলোড কৰিবলৈ নপঢ়া একো নাই';

  @override
  String get no_unwatched_to_download => 'ডাউনলোড কৰিবলৈ নোচোৱা একো নাই';

  @override
  String get no_chapters => 'কোনো অধ্যায় নাই';

  @override
  String get no_episodes => 'কোনো খণ্ড নাই';

  @override
  String get no_chapters_match_filters => 'ফিল্টাৰৰ সৈতে একো নিমিলে';

  @override
  String get clear_filters => 'ফিল্টাৰ আঁতৰাওক';

  @override
  String get pull_to_refresh_chapters => 'উৎসক পুনৰ সুধিবলৈ তললৈ টানক।';

  @override
  String get device_sync_invite_failed =>
      'পেয়াৰিং খুলিব পৰা নগ\'ল। এই ডিভাইচটোৱেই হ\'ষ্ট বুলি নিশ্চিত কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker আপডেট কৰিব পৰা নগ\'ল। এপ খুলিলে বা নেটৱৰ্ক ঘূৰি আহিলে পুনৰ পঠিওৱা হ\'ব।';
  }

  @override
  String get tracker_not_sent_yet =>
      'অগ্ৰগতি এতিয়াও পঠিওৱা হোৱা নাই: এপ খুলিলে বা নেটৱৰ্ক ঘূৰি আহিলে পুনৰ পঠিওৱা হ\'ব';

  @override
  String tracker_login_failed(String tracker) {
    return '$tracker ত ছাইন ইন কৰিব পৰা নগ\'ল। পুনৰ চেষ্টা কৰক।';
  }

  @override
  String get shelf_search_results => 'সন্ধানৰ ফলাফল';

  @override
  String get shelf_continue_watching_series => 'ছিৰিজ চাই থাকক';

  @override
  String get shelf_continue_watching_movies => 'চলচ্চিত্ৰ চাই থাকক';

  @override
  String get shelf_watchlist_series => 'ৱাচলিষ্টৰ ছিৰিজ';

  @override
  String get shelf_watchlist_movies => 'ৱাচলিষ্টৰ চলচ্চিত্ৰ';

  @override
  String get shelf_trending_series => 'ট্ৰেণ্ডিং ছিৰিজ';

  @override
  String get shelf_trending_movies => 'ট্ৰেণ্ডিং চলচ্চিত্ৰ';

  @override
  String get shelf_popular_series => 'জনপ্ৰিয় ছিৰিজ';

  @override
  String get shelf_popular_movies => 'জনপ্ৰিয় চলচ্চিত্ৰ';

  @override
  String get shelf_top_series => 'সৰ্বকালৰ শ্ৰেষ্ঠ ছিৰিজ';

  @override
  String get shelf_top_movies => 'সৰ্বকালৰ শ্ৰেষ্ঠ চলচ্চিত্ৰ';

  @override
  String get shelf_airing_series => 'সম্প্ৰচাৰ হৈ থকা ছিৰিজ';

  @override
  String get shelf_airing_anime => 'সম্প্ৰচাৰ হৈ থকা এনিমে';

  @override
  String get shelf_popular_anime => 'জনপ্ৰিয় এনিমে';

  @override
  String get shelf_upcoming_anime => 'আহিবলগীয়া এনিমে';

  @override
  String get shelf_latest_anime => 'শেহতীয়া এনিমে';

  @override
  String get shelf_best_rated_anime => 'সৰ্বোচ্চ ৰেটিঙৰ এনিমে';

  @override
  String get shelf_trending_anime => 'ট্ৰেণ্ডিং এনিমে';

  @override
  String get shelf_continue_reading => 'পঢ়ি থাকক';

  @override
  String get shelf_popular_manga => 'জনপ্ৰিয় মাংগা';

  @override
  String get shelf_top_manga => 'শ্ৰেষ্ঠ মাংগা';

  @override
  String get shelf_top_manhwa => 'শ্ৰেষ্ঠ মানহৱা';

  @override
  String get shelf_top_manhua => 'শ্ৰেষ্ঠ মানহুৱা';

  @override
  String get shelf_upcoming_manga => 'আহিবলগীয়া মাংগা';

  @override
  String get shelf_trending_manga => 'ট্ৰেণ্ডিং মাংগা';

  @override
  String get shelf_latest_manga => 'শেহতীয়া মাংগা';

  @override
  String get shelf_best_rated_manga => 'সৰ্বোচ্চ ৰেটিঙৰ মাংগা';

  @override
  String get shelf_trending_novels => 'ট্ৰেণ্ডিং উপন্যাস';

  @override
  String get shelf_popular_novels => 'জনপ্ৰিয় উপন্যাস';

  @override
  String get shelf_best_rated => 'সৰ্বোচ্চ ৰেটিঙৰ';

  @override
  String get shelf_most_read => 'আটাইতকৈ বেছি পঢ়া';

  @override
  String repositories_not_read(String names) {
    return 'পঢ়িব পৰা নগ\'ল: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'আপডেট হোৱা এক্সটেনশন: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'আপডেট কৰিব পৰা নগ\'ল: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'ৰিপজিটৰীবোৰ পুনৰ পঢ়িবলৈ তললৈ টানক।';

  @override
  String get check_for_extension_updates_subtitle =>
      'এপ খুলিলে ৰিপজিটৰী পঢ়ে। এতিয়াই পঢ়িবলৈ এক্সটেনশন টেবত তললৈ টানক।';

  @override
  String get android_proxy_description =>
      'ঐচ্ছিক: Mihon এক্সটেনশন তাত চলাবলৈ M-Extension-Server চলি থকা ডিভাইচৰ ঠিকনা।';

  @override
  String get delete_cookies_message =>
      'ই আপোনাক এপত এই উৎসৰ ৱেবছাইটৰ পৰা ছাইন আউট কৰে।';

  @override
  String get uninstall_extension_detail =>
      'ইয়াৰ ছেটিং আৰু ছাইন-ইন আঁতৰোৱা হয়। পুথিভঁৰালৰ শিৰোনামবোৰ থাকে।';

  @override
  String get needs_page_tap_zones =>
      'ইয়াক ব্যৱহাৰ কৰিবলৈ “পৃষ্ঠা লুটিয়াবলৈ কাষত টেপ কৰক” অন কৰক।';

  @override
  String get auto_library_update_when =>
      'ইমান সময় পাৰ হোৱাৰ পিছত এপ খুলিলে বা ঘূৰি আহিলে পুথিভঁৰালত নতুন অধ্যায় বিচাৰে। এপ বন্ধ থকা অৱস্থাত কেতিয়াও নচলে।';

  @override
  String get user_agent_reset_hint => 'ডিফল্টলৈ উভতিবলৈ খালী ৰাখক।';

  @override
  String get paused => 'ৰখোৱা আছে';

  @override
  String get queued => 'শাৰীত';

  @override
  String get download_empty_chapter => 'উৎসই এটা খালী অধ্যায় পঠিয়ালে';

  @override
  String get drag_to_reorder => 'ক্ৰম সলাবলৈ টানক';

  @override
  String get bar_mark_read => 'পঢ়া';

  @override
  String get bar_mark_unread => 'নপঢ়া';

  @override
  String get bar_mark_seen => 'চোৱা';

  @override
  String get bar_mark_unseen => 'নোচোৱা';

  @override
  String get bar_mark_previous => 'আগৰবোৰ';

  @override
  String get bar_unbookmark => 'বুকমাৰ্ক মচক';

  @override
  String get bar_buttons_title => 'বাৰৰ বুটাম';

  @override
  String get bar_buttons_help =>
      'ক্ৰম সলাবলৈ টানি নিয়ক। যিবোৰ অফ, সেইবোৰ ওপৰৰ ⋮ত থাকে।';

  @override
  String get bar_buttons_help_player =>
      'ক্ৰম সলাবলৈ টানি নিয়ক। যিবোৰ অফ, সেইবোৰ ছেটিঙত থাকে।';

  @override
  String get bar_buttons_help_remote =>
      'ক্ৰম সলাবলৈ কাঁড় চিহ্নবোৰ ব্যৱহাৰ কৰক। যিবোৰ অফ, সেইবোৰ ওপৰৰ ⋮ত থাকে।';

  @override
  String get bar_names => 'বুটামৰ তলত নাম';

  @override
  String get bar_names_info => 'ৰিডাৰ আৰু প্লেয়াৰত';

  @override
  String get bar_always_there => 'সদায় থাকে';

  @override
  String get bar_pages => 'পৃষ্ঠা';

  @override
  String get bar_mode => 'মোড';

  @override
  String get bar_crop => 'কাটক';

  @override
  String get bar_double => 'দুটা পৃষ্ঠা';

  @override
  String get bar_save_page => 'পৃষ্ঠাটো সংৰক্ষণ কৰক';

  @override
  String get bar_web => 'ৱেব';

  @override
  String reader_read_from(String group) {
    return '$groupৰ পৰা পঢ়ক';
  }

  @override
  String get reader_read_copy => 'আনটো কপি পঢ়ক';

  @override
  String get delete_all_downloads => 'সকলো ডাউনলোড মচক';

  @override
  String get delete_all_downloads_message =>
      'এই ডিভাইচৰ পৰা ডাউনলোড কৰা প্ৰতিটো অধ্যায় আৰু খণ্ড মচা হ\'ব, আৰু ডাউনলোড শাৰী খালী কৰা হ\'ব। শিৰোনামবোৰ পুথিভঁৰালত থাকিব।';

  @override
  String get downloads_deleted => 'ডাউনলোড মচা হ\'ল';

  @override
  String get local_folders_read => 'স্থানীয় ফ\'ল্ডাৰ পুনৰ পঢ়া হ\'ল';

  @override
  String local_folder_overlap(String name) {
    return 'ই ইতিমধ্যে যোগ কৰা $name ৰ সৈতে অভাৰলেপ কৰে।';
  }

  @override
  String local_folder_access_restored(String name) {
    return '$name ৰ এক্সেছ ঘূৰি আহিল।';
  }

  @override
  String get local_folder_cant_reach => 'পোৱা নাযায়';

  @override
  String get local_folder_access_lost => 'এক্সেছ হেৰাল';

  @override
  String get local_folder_repick => 'পুনৰ বাছক';

  @override
  String get local_folder_change_location => 'স্থান সলনি কৰক';

  @override
  String get remove_local_folder => 'ফ\'ল্ডাৰ আঁতৰাওক';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ফ\'ল্ডাৰটো পুনৰ যোগ নকৰালৈ $countটা শিৰোনাম লুকাই থাকিব',
      one: 'ফ\'ল্ডাৰটো পুনৰ যোগ নকৰালৈ $countটা শিৰোনাম লুকাই থাকিব',
      zero: 'কোনো শিৰোনাম লুকুওৱা নহ\'ব',
    );
    return 'আপোনাৰ ফাইল য\'ত আছে ত\'তে থাকিব। $_temp0।';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম',
      one: '$countটা শিৰোনাম',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'সকলো';

  @override
  String get local_empty_no_folder => 'এতিয়াও কোনো ফ\'ল্ডাৰ নাই';

  @override
  String get local_empty_no_folder_msg =>
      'আপোনাৰ কিতাপ, মাংগা বা এনিমে থকা ফ\'ল্ডাৰ যোগ কৰক, বা ফাইল এপৰ পৰা কোনো ফাইল খোলক।';

  @override
  String get local_empty_no_titles => 'আপোনাৰ ফ\'ল্ডাৰত একো পোৱা নগ\'ল';

  @override
  String get local_formats_novel =>
      'কিতাপ EPUB, MOBI, AZW3, FB2 আৰু TXT ফাইলৰ পৰা পঢ়া হয়: অকলশৰীয়া ফাইল, বা প্ৰতিটো শিৰোনামৰ এটা ফ\'ল্ডাৰ।';

  @override
  String get local_formats_novel_no_web =>
      'কিতাপ EPUB আৰু TXT ফাইলৰ পৰা পঢ়া হয়: অকলশৰীয়া ফাইল, বা প্ৰতিটো শিৰোনামৰ এটা ফ\'ল্ডাৰ। MOBI, AZW3 আৰু FB2 সমৰ্থিত নহয়।';

  @override
  String get local_formats_manga =>
      'প্ৰতিটো শিৰোনাম হ\'ল অধ্যায়ৰ ফ\'ল্ডাৰ: ছবিৰ ফ\'ল্ডাৰ, বা CBZ, ZIP, CBT আৰু TAR ফাইল। ছবি JPG, PNG আৰু WebP।';

  @override
  String get local_formats_anime =>
      'প্ৰতিটো শিৰোনাম ভিডিঅ\' ফাইল (MP4, MKV, MOV, AVI, FLV, WMV বা MPEG) বা অডিঅ\' ফাইলৰ ফ\'ল্ডাৰ। এটা ফাইলৰ অডিঅ\'বুক (M4B, MP3, M4A, AAC, OGG, Opus বা FLAC) অকলেও থাকিব পাৰে।';

  @override
  String get local_book_in_icloud =>
      'এই কিতাপখন এতিয়াও iCloud ত আছে, এই ডিভাইচত নাই।';

  @override
  String get local_book_in_icloud_short => 'iCloud ত';

  @override
  String get local_book_cant_read => 'পঢ়িব নোৱাৰি';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name পঢ়িব পৰা নগ\'ল: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$foldersটা ফ\'ল্ডাৰত',
      one: '$foldersটা ফ\'ল্ডাৰত',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titlesটা শিৰোনাম',
      one: '$titlesটা শিৰোনাম',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get local_source_empty => 'এতিয়াও একো পোৱা নাই';

  @override
  String get local_title_gone => 'সেই শিৰোনাম আৰু আপোনাৰ ফ\'ল্ডাৰত নাই।';

  @override
  String local_folder_name_used(String name) {
    return '$name নামৰ ফ\'ল্ডাৰ ইতিমধ্যে আছে।';
  }

  @override
  String get local_folder_name_invalid => 'নামত / বা \\ থাকিব নোৱাৰে';

  @override
  String get details => 'বিৱৰণ';

  @override
  String get sync_pair_again =>
      'হ\'ষ্টে এই ডিভাইচটো আৰু চিনি নাপায়। ছেটিং > বেকআপ আৰু সিংকত ইয়াক হ\'ষ্টৰ সৈতে পুনৰ পেয়াৰ কৰক।';

  @override
  String get book_copy => 'কপি কৰক';

  @override
  String get book_highlight => 'হাইলাইট';

  @override
  String get book_note => 'টোকা';

  @override
  String get book_go_to_note => 'টোকালৈ যাওক';

  @override
  String get book_copied => 'কপি হ\'ল';

  @override
  String get book_lookup_copy_text => 'বাছনি কৰা পাঠ কপি কৰক';

  @override
  String book_cannot_open(String message) {
    return 'এই কিতাপখন খুলিব নোৱাৰি: $message';
  }

  @override
  String get book_cannot_open_now => 'এই কিতাপখন এতিয়া খুলিব নোৱাৰি।';

  @override
  String get book_format_not_supported =>
      'এই ডিভাইচৰ ৰিডাৰে কেৱল EPUB আৰু TXT কিতাপ খুলিব পাৰে। ইয়াত পঢ়িবলৈ কিতাপখন EPUB লৈ ৰূপান্তৰ কৰক।';

  @override
  String get book_back => 'উভতি যাওক';

  @override
  String book_back_to_page(String page) {
    return '$page পৃষ্ঠালৈ উভতক';
  }

  @override
  String get book_back_to_timer => 'টাইমাৰ আৰম্ভ হোৱা ঠাইলৈ উভতি যাওক';

  @override
  String get bar_listen => 'শুনক';

  @override
  String get bar_rotate => 'ঘূৰাওক';

  @override
  String get bar_scroll => 'স্ক্ৰ\'ল';

  @override
  String book_page(String page) {
    return 'পৃষ্ঠা $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'অধ্যায় $number';
  }

  @override
  String get book_contents => 'সূচীপত্ৰ';

  @override
  String get book_bookmarks => 'বুকমাৰ্ক';

  @override
  String get book_highlights => 'হাইলাইট';

  @override
  String get book_look => 'থীম আৰু ছেটিং';

  @override
  String book_page_of(String current, String total) {
    return '$totalৰ ভিতৰত $current';
  }

  @override
  String book_chapter_of(String current, String total) {
    return '$totalৰ ভিতৰত অধ্যায় $current';
  }

  @override
  String book_minutes_left(int count) {
    return 'অধ্যায়ত $count মিনিট বাকী';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'অধ্যায়ত $count পৃষ্ঠা বাকী',
      one: 'অধ্যায়ত $count পৃষ্ঠা বাকী',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'কিতাপত $time বাকী';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours ঘণ্টা $minutes মিনিট';
  }

  @override
  String get book_status_cycle => 'আন অগ্ৰগতি দেখুৱাওক';

  @override
  String get book_highlight_deleted => 'হাইলাইট মচা হ\'ল';

  @override
  String get book_bookmark_removed => 'বুকমাৰ্ক আঁতৰোৱা হ\'ল';

  @override
  String get book_incognito_not_saved =>
      'গোপন মোড: হাইলাইট আৰু টোকা সংৰক্ষণ কৰা নহয়।';

  @override
  String get book_underline => 'তলত আঁচ';

  @override
  String get book_color_yellow => 'হালধীয়া';

  @override
  String get book_color_green => 'সেউজীয়া';

  @override
  String get book_color_blue => 'নীলা';

  @override
  String get book_color_pink => 'গুলপীয়া';

  @override
  String get book_color_purple => 'বেঙুনীয়া';

  @override
  String get book_search_previous => 'আগৰ ফলাফল';

  @override
  String get book_search_next => 'পৰৱৰ্তী ফলাফল';

  @override
  String book_search_position(int current, int total) {
    return '$totalৰ ভিতৰত $current';
  }

  @override
  String get book_settings_reset => 'ছেটিং ৰিছেট হ\'ল';

  @override
  String get vocabulary_no_match => 'কোনো সংৰক্ষিত শব্দ নিমিলে';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শব্দ মচা হ\'ল',
      one: 'শব্দ মচা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'এক্সপৰ্ট কৰক';

  @override
  String get book_no_bookmarks =>
      'এতিয়াও কোনো বুকমাৰ্ক নাই। পৃষ্ঠা চিহ্নিত কৰিবলৈ ওপৰৰ বুকমাৰ্কত টেপ কৰক।';

  @override
  String get book_no_highlights =>
      'এতিয়াও কোনো হাইলাইট নাই। হাইলাইট বা টোকাৰ বাবে পাঠ বাছনি কৰক।';

  @override
  String get book_search_hint => 'এই কিতাপত সন্ধান';

  @override
  String book_go_to_page(String page) {
    return '$page পৃষ্ঠালৈ যাওক';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'অধ্যায় $numberলৈ যাওক';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ফলাফল',
      one: '$countটা ফলাফল',
      zero: 'কোনো ফলাফল নাই',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'iOS অভিধান';

  @override
  String get book_translate_into => 'ইয়ালৈ অনুবাদ কৰক';

  @override
  String get book_second_language => 'দ্বিতীয় ভাষা';

  @override
  String book_second_language_for(String language) {
    return 'ইতিমধ্যে $language ত থকা পাঠৰ বাবে';
  }

  @override
  String get book_lookup => 'অৰ্থ চাওক';

  @override
  String get book_device_language => 'ডিভাইচৰ ভাষা';

  @override
  String get book_lookup_speak => 'উচ্চাৰণ শুনক';

  @override
  String get book_lookup_save => 'শব্দভাণ্ডাৰত সংৰক্ষণ';

  @override
  String get book_lookup_saved => 'শব্দভাণ্ডাৰত সংৰক্ষিত';

  @override
  String get book_lookup_known => 'ইতিমধ্যে সংৰক্ষিত';

  @override
  String get book_lookup_saved_empty => 'অৰ্থ নোহোৱাকৈ সংৰক্ষিত';

  @override
  String get book_lookup_removed => 'শব্দভাণ্ডাৰৰ পৰা আঁতৰোৱা হ\'ল';

  @override
  String get book_lookup_try_part => 'ইয়াৰ এটা অংশ বিচাৰক:';

  @override
  String book_lookup_needs_download(String languages) {
    return '$languages অনুবাদৰ বাবে এবাৰ ডাউনলোড লাগে, তাৰ পিছত অফলাইনত চলে।';
  }

  @override
  String get book_lookup_download => 'ডাউনলোড';

  @override
  String book_lookup_downloading(String languages) {
    return 'এই ডিভাইচত অনুবাদৰ বাবে $languages সাজু কৰা হৈছে';
  }

  @override
  String book_lookup_same(String language) {
    return 'ই ইতিমধ্যে $language ত আছে। অনুবাদৰ বাবে দ্বিতীয় ভাষা বাছনি কৰক।';
  }

  @override
  String get book_lookup_search_languages => 'ভাষা সন্ধান কৰক';

  @override
  String get book_lookup_on_device => 'এই ডিভাইচত';

  @override
  String get book_lookup_recent => 'শেহতীয়া';

  @override
  String get book_lookup_all => 'সকলো ভাষা';

  @override
  String get book_chapter_slow => 'এই অধ্যায়টো লোড হ\'বলৈ বহুত সময় লৈছে।';

  @override
  String get book_lookup_instant => 'দীঘলকৈ টিপা শব্দৰ কাৰ্ড লগে লগে খোলক';

  @override
  String get book_lookup_edge => 'কাৰ্ডৰ স্থান';

  @override
  String get book_lookup_auto => 'স্বয়ং';

  @override
  String get book_lookup_top => 'ওপৰত';

  @override
  String get book_lookup_bottom => 'তলত';

  @override
  String get book_lookup_to_top => 'কাৰ্ডটো ওপৰলৈ নিয়ক';

  @override
  String get book_lookup_to_bottom => 'কাৰ্ডটো তললৈ নিয়ক';

  @override
  String get book_lookup_in_sentence => 'এই বাক্যত';

  @override
  String get book_lookup_ask_meaning => 'ইয়াত ইয়াৰ অৰ্থ কি, AI ক সোধক';

  @override
  String get book_lookup_find => 'এই কিতাপত বিচাৰক';

  @override
  String get book_lookup_remove => 'শব্দভাণ্ডাৰৰ পৰা আঁতৰাওক';

  @override
  String get book_translate => 'অনুবাদ কৰক';

  @override
  String get book_dictionary => 'অভিধান';

  @override
  String get book_translator => 'অনুবাদক';

  @override
  String get book_lookup_translation => 'অনুবাদ';

  @override
  String get book_lookup_back => 'উভতি যাওক';

  @override
  String get book_pronunciation => 'উচ্চাৰণ';

  @override
  String book_lookup_similar(String words) {
    return 'মিল থকা: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'কোনো অভিধানতে “$word” নাই।';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionary ত “$word” ৰ কোনো প্ৰৱিষ্টি নাই।';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary লৈ সংযোগ কৰিব পৰা নগ\'ল। আপোনাৰ সংযোগ পৰীক্ষা কৰক।';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary এ অনুৰোধ প্ৰত্যাখ্যান কৰিলে।';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary এ উত্তৰ দিলে, কিন্তু সেয়া পঢ়িব পৰা নগ\'ল।';
  }

  @override
  String get book_offline_missing => 'অফলাইন অভিধান এতিয়াও এই ডিভাইচত নাই।';

  @override
  String book_lookup_phrase(String phrase) {
    return '$phrase ৰ অৰ্থ চাওক';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name ক আপোনাৰ কী লাগে: শব্দ সন্ধান ছেটিঙৰ অনুবাদকৰ অধীনত যোগ কৰক।';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name এ কীটো প্ৰত্যাখ্যান কৰিলে$detail।';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: অত্যধিক অনুৰোধ, বা কোটা শেষ হ\'ল$detail।';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name লৈ সংযোগ কৰিব পৰা নগ\'ল।';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name এ সময়মতে উত্তৰ নিদিলে।';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name এ $languages অনুবাদ কৰিব নোৱাৰে।';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name এ ইয়াক অনুবাদ কৰিব নোৱাৰিলে$detail।';
  }

  @override
  String book_lookup_try(String name) {
    return '$name চেষ্টা কৰক';
  }

  @override
  String get book_lookup_not_saved => 'শব্দটো সংৰক্ষণ কৰিব পৰা নগ\'ল।';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge ইংৰাজী–চীনা';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'দ্বিভাষিক';

  @override
  String get book_dictionary_about_bing => 'দ্বিভাষিক, উদাহৰণসহ';

  @override
  String get book_dictionary_about_cambridge_zh => 'দ্বিভাষিক, শিকাৰুৰ বাবে';

  @override
  String get book_dictionary_about_offline => 'অফলাইন, দ্বিভাষিক';

  @override
  String get book_dictionary_about_cambridge => 'শিকাৰুৰ বাবে, স্তৰসহ';

  @override
  String get book_dictionary_about_oxford => 'শিকাৰুৰ বাবে';

  @override
  String get book_dictionary_about_longman => 'শিকাৰুৰ বাবে';

  @override
  String get book_dictionary_about_google => 'চমু সংজ্ঞা আৰু সমাৰ্থক শব্দ';

  @override
  String get book_dictionary_about_vocabulary => 'সহজ ভাষাত বুজোৱা';

  @override
  String get book_dictionary_en => 'ইংৰাজীৰ অভিধান';

  @override
  String get book_dictionary_zh => 'চীনা ভাষাৰ অভিধান';

  @override
  String get book_dictionaries => 'অভিধান';

  @override
  String get book_dictionary_other => 'আন ভাষাৰ অভিধান';

  @override
  String get book_dictionaries_order_note =>
      'অন কৰা প্ৰথমটোৱে উত্তৰ দিয়ে। তাত প্ৰৱিষ্টি নাথাকিলে বা সংযোগ কৰিব নোৱাৰিলে, বাকীবোৰে এই ক্ৰমত তাৰ ঠাই লয়।';

  @override
  String get book_offline_state_missing => 'ডাউনলোড কৰা নাই';

  @override
  String get book_lookup_card_settings => 'কাৰ্ড';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return '$dictionary ত নাই। $other ৰ পৰা:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why $dictionary ৰ পৰা:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return '$dictionaries ৰ পৰা কোনো উত্তৰ নাই।';
  }

  @override
  String get book_lookup_none_on => 'এই শব্দৰ সকলো অভিধান অফ আছে।';

  @override
  String get book_lookup_did_you_mean => 'আপুনি বুজাব বিচাৰিছিল নেকি:';

  @override
  String get book_dictionary_about_apple => 'Apple ৰ, iOS ছেটিঙত অন কৰা';

  @override
  String get book_dictionary_about_guifan => 'প্ৰামাণিক চীনা, ইংৰাজীসহ';

  @override
  String get book_dictionary_about_moedict => 'তাইৱানৰ, পুৰণি শব্দও';

  @override
  String get book_dictionary_about_hanying => 'দ্বিভাষিক';

  @override
  String get book_dictionary_about_cedict =>
      'অফলাইন, দ্বিভাষিক · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'বিশ্বকোষ';

  @override
  String get book_dictionary_about_wiktionary => 'বিনামূলীয়া, বহু ভাষা';

  @override
  String get book_lookup_google => 'Google ত সন্ধান কৰক';

  @override
  String get book_translator_apple => 'Apple অনুবাদ';

  @override
  String get book_translator_ai => 'AI মডেল';

  @override
  String get book_translator_about_google => 'বিনামূলীয়া, কীৰ প্ৰয়োজন নাই';

  @override
  String get book_translator_about_apple => 'এই iPhone ত: পাঠ ইয়াতে থাকে';

  @override
  String get book_translator_about_deepl =>
      'আপোনাৰ DeepL API কী; বিনামূলীয়া প্লেনত মাহে 500,000 আখৰ';

  @override
  String get book_translator_about_azure =>
      'আপোনাৰ Azure Translator কী; বিনামূলীয়া টিয়াৰত মাহে 20 লাখ আখৰ';

  @override
  String get book_translator_about_ai =>
      'AI ক সোধক-এ ব্যৱহাৰ কৰা সেৱা; ই ইয়াত শব্দটোৰ অৰ্থও কয়';

  @override
  String get book_translator_key => 'কী';

  @override
  String get book_translator_region => 'অঞ্চল';

  @override
  String get book_translator_url => 'API ঠিকনা';

  @override
  String get book_translator_model => 'মডেল';

  @override
  String get book_translator_keys_stay =>
      'কীবোৰ এই ডিভাইচৰ সুৰক্ষিত ষ্ট\'ৰেজত থাকে। সেইবোৰ সিংক নহয়, আৰু কেৱল পাছৱৰ্ডেৰে লক কৰা বেকআপেহে কঢ়িয়াব পাৰে।';

  @override
  String get book_translator_show_key => 'কী দেখুৱাওক';

  @override
  String get book_translator_hide_key => 'কী লুকুৱাওক';

  @override
  String get book_translator_key_failed =>
      'এই ডিভাইচত কী সংৰক্ষণ কৰিব পৰা নগ\'ল। এপ বন্ধ নোহোৱালৈকে ই কাম কৰিব।';

  @override
  String get book_form_possessive => 'সম্বন্ধ পদ';

  @override
  String get book_form_plural => 'বহুবচন';

  @override
  String get book_form_past => 'অতীত কাল';

  @override
  String get book_form_past_participle => 'অতীত কৃদন্ত';

  @override
  String get book_form_ing => 'বৰ্তমান কৃদন্ত';

  @override
  String get book_form_third => 'তৃতীয় পুৰুষ একবচন';

  @override
  String get book_form_comparative => 'তুলনাবাচক ৰূপ';

  @override
  String get book_form_superlative => 'চৰমবাচক ৰূপ';

  @override
  String book_form_of(String kinds, String base) {
    return '$base ৰ $kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base ৰ এটা ৰূপ';
  }

  @override
  String get book_lookup_more => 'অধিক';

  @override
  String get book_lookup_less => 'কম';

  @override
  String get book_offline_dictionary => 'অফলাইন অভিধান';

  @override
  String book_offline_delete_msg(String size) {
    return 'অফলাইন অভিধান মচিবনে? ব্যৱহাৰ কৰিবলৈ পুনৰ ডাউনলোড কৰিব লাগিব ($size)।';
  }

  @override
  String get book_offline_delete_failed => 'অভিধান মচিব পৰা নগ\'ল।';

  @override
  String book_offline_download(String size) {
    return 'ডাউনলোড ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'ডাউনলোড হৈ আছে… $percent%';
  }

  @override
  String get book_offline_failed => 'অভিধান ডাউনলোড কৰিব পৰা নগ\'ল।';

  @override
  String get book_auto_slower => 'লাহে';

  @override
  String get book_auto_faster => 'বেগাই';

  @override
  String book_auto_wpm(int words) {
    return '$words শব্দ/মিনিট';
  }

  @override
  String get book_translate_paragraphs => 'অনুচ্ছেদৰ তলত অনুবাদ';

  @override
  String get book_translate_paragraphs_about =>
      'শব্দ চাবলৈ বাছনি কৰা অনুবাদকেৰে';

  @override
  String get book_search_all_chapters => 'সকলো অধ্যায়ত সন্ধান';

  @override
  String get book_search_opened_only =>
      'কেৱল ডাউনল\'ড কৰা আৰু খোলা অধ্যায় বিচৰা হ\'ল; বাকীখিনি উৎসৰ পৰা অনা হয়';

  @override
  String get book_pictures => 'ছবি';

  @override
  String book_picture_number(int number) {
    return 'ছবি $number';
  }

  @override
  String get book_no_pictures => 'এই কিতাপত কোনো ছবি নাই।';

  @override
  String get book_no_pictures_opened => 'এতিয়ালৈ খোলা অধ্যায়ত কোনো ছবি নাই।';

  @override
  String get book_pictures_all_chapters => 'সকলো অধ্যায়ত চাওক';

  @override
  String get book_pictures_opened_only =>
      'কেৱল এতিয়ালৈ খোলা অধ্যায়বোৰহে চোৱা হ\'ল; বাকীবোৰ উৎসৰ পৰা আনিব লাগিব';

  @override
  String get book_show_in_book => 'কিতাপত দেখুৱাওক';

  @override
  String get vocabulary => 'শব্দভাণ্ডাৰ';

  @override
  String get vocabulary_empty =>
      'কিতাপৰ শব্দ কাৰ্ডৰ পৰা সংৰক্ষণ কৰা শব্দবোৰ ইয়াত দেখা যায়।';

  @override
  String get vocabulary_go_to_place => 'সেই ঠাইলৈ যাওক';

  @override
  String get vocabulary_book_gone => 'সেই কিতাপখন আৰু আপোনাৰ পুথিভঁৰালত নাই।';

  @override
  String get vocabulary_all_books => 'সকলো কিতাপ';

  @override
  String get vocabulary_review => 'পুনৰীক্ষণ';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আজি $countটা শব্দ',
      one: 'আজি $countটা শব্দ',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'এতিয়া একো বাকী নাই';

  @override
  String vocabulary_review_waits(String when) {
    return 'এতিয়া একো বাকী নাই · পৰৱৰ্তী: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'পৰৱৰ্তী: $when';
  }

  @override
  String get vocabulary_when_later => 'আজি পিছত';

  @override
  String get vocabulary_when_tomorrow => 'কাইলৈ';

  @override
  String vocabulary_when_day(String day) {
    return '$dayত';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আজিলৈ $countটা বাকী',
      one: 'আজিলৈ $countটা বাকী',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'উত্তৰ দেখুৱাওক';

  @override
  String get review_again => 'পুনৰ';

  @override
  String get review_hard => 'কঠিন';

  @override
  String get review_good => 'ভাল';

  @override
  String get review_easy => 'সহজ';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      one: '$count দিন',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'আজিৰ বাবে সম্পূৰ্ণ';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শব্দ পুনৰীক্ষণ কৰা হ\'ল',
      one: '$countটা শব্দ পুনৰীক্ষণ কৰা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'আৰু দহটা';

  @override
  String get anki_add => 'Anki ত যোগ কৰক';

  @override
  String get anki_export => 'Anki ৰ বাবে এক্সপৰ্ট';

  @override
  String get anki_added => 'Anki ত যোগ হ\'ল';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা নতুন শব্দ পঠিয়াওক',
      one: '$countটা নতুন শব্দ পঠিয়াওক',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শব্দ Ankiলৈ পঠিওৱা হ\'ল',
      one: '$countটা শব্দ Ankiলৈ পঠিওৱা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Ankiত আপডেট কৰা হ\'ল';

  @override
  String get anki_connect_missing =>
      'কাৰ্ড যোগ কৰিবলৈ AnkiConnect এড-অনৰ সৈতে Anki খোলক।';

  @override
  String get anki_mobile_missing => 'কাৰ্ড যোগ কৰিবলৈ AnkiMobile ইনষ্টল কৰক।';

  @override
  String anki_failed(String error) {
    return 'Anki য়ে কাৰ্ডটো নল\'লে: $error';
  }

  @override
  String get anki_settings => 'Anki কাৰ্ড';

  @override
  String get anki_button => 'এক টেপত কাৰ্ড';

  @override
  String get anki_button_info =>
      'শব্দ কাৰ্ডৰ এটা বুটামে তৎক্ষণাৎ Anki-ত যোগ কৰে';

  @override
  String get anki_word_audio => 'শব্দৰ অডিঅ\'';

  @override
  String get anki_picture => 'ছবি';

  @override
  String get anki_deck => 'ডেক';

  @override
  String get anki_note_type => 'টোকাৰ প্ৰকাৰ';

  @override
  String get anki_front_field => 'সন্মুখৰ ফিল্ড';

  @override
  String get anki_back_field => 'পিছফালৰ ফিল্ড';

  @override
  String get anki_profile => 'AnkiMobile প্ৰ\'ফাইল (ঐচ্ছিক)';

  @override
  String local_scan_failed(String error) {
    return 'আপোনাৰ কিতাপৰ ফ\'ল্ডাৰ পঢ়িব পৰা নগ\'ল: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'আপোনাৰ পুথিভঁৰাল সংৰক্ষণ কৰিব পৰা নগ\'ল: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countখন কিতাপ এতিয়াও iCloud ত: সেইবোৰৰ অধ্যায় Wi-Fi ত, বা আপুনি খুলিলে আহিব',
      one:
          '$countখন কিতাপ এতিয়াও iCloud ত: ইয়াৰ অধ্যায়বোৰ Wi-Fi ত, বা আপুনি খুলিলে আহিব',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names পঢ়িব পৰা নগ\'ল: বিকল, বা DRM ৰে লক কৰা';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names খুলিব পৰা নগ\'ল: হয়তো ফ\'ল্ডাৰটো স্থানান্তৰ হৈছে, বা ইয়াৰ ড্ৰাইভ বা iCloud এক্সেছ নাই';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names খুলিব নোৱাৰি: ফ\'ল্ডাৰটো আৰু এক্সেছ কৰিব নোৱাৰি। পুনৰ বাছনি কৰক।';
  }

  @override
  String get book_note_hint => 'টোকা যোগ কৰক';

  @override
  String get book_finished => 'আপুনি শেষত উপস্থিত হ\'ল';

  @override
  String book_next(String name) {
    return 'পৰৱৰ্তী: $name';
  }

  @override
  String get book_theme_auto => 'স্বয়ং';

  @override
  String get book_theme_white => 'বগা';

  @override
  String get book_theme_paper => 'কাগজ';

  @override
  String get book_theme_calm => 'শান্ত';

  @override
  String get book_theme_focus => 'ফ\'কাছ';

  @override
  String get book_theme_quiet => 'নীৰৱ';

  @override
  String get book_theme_night => 'ৰাতি';

  @override
  String get book_theme_custom => 'কাষ্টম';

  @override
  String get book_font => 'ফণ্ট';

  @override
  String get book_font_original => 'মূল';

  @override
  String get book_font_zh => 'চীনা কিতাপৰ ফণ্ট';

  @override
  String book_font_delete_msg(String size) {
    return 'এই ফণ্টটো মচিবনে? ব্যৱহাৰ কৰিবলৈ পুনৰ ডাউনলোড কৰিব লাগিব ($size)।';
  }

  @override
  String get book_font_failed => 'ফণ্ট ডাউনলোড কৰিব পৰা নগ\'ল।';

  @override
  String get book_view => 'ভিউ';

  @override
  String get book_view_books => 'কিতাপৰ ভিউ';

  @override
  String get book_view_web => 'ৱেব উপন্যাসৰ ভিউ';

  @override
  String get book_view_pages => 'পৃষ্ঠা';

  @override
  String get book_view_scroll => 'স্ক্ৰ\'ল';

  @override
  String get book_stop_at_chapter_ends => 'অধ্যায়ৰ শেষত ৰওক';

  @override
  String get book_page_turn => 'পৃষ্ঠা লুটিওৱা';

  @override
  String get book_turn_slide => 'স্লাইড';

  @override
  String get book_turn_curl => 'মোৰোকা';

  @override
  String get book_turn_fade => 'ফেড';

  @override
  String get book_turn_none => 'নাই';

  @override
  String get book_two_pages => 'বহল স্ক্ৰীনত দুটা পৃষ্ঠা কাষে কাষে';

  @override
  String get book_taps => 'টেপ';

  @override
  String get book_taps_margins => 'কাষে লুটিয়ায়';

  @override
  String get book_taps_forward => 'দুয়োফালে আগলৈ';

  @override
  String get book_taps_none => 'কেৱল নিয়ন্ত্ৰণ';

  @override
  String get book_layout => 'লেআউট';

  @override
  String get book_line_spacing => 'শাৰীৰ ব্যৱধান';

  @override
  String get book_as_book => 'কিতাপৰ দৰে';

  @override
  String get book_margins => 'মাৰ্জিন';

  @override
  String get book_line_length => 'শাৰীৰ দৈৰ্ঘ্য';

  @override
  String get book_character_spacing => 'আখৰৰ ব্যৱধান';

  @override
  String get book_word_spacing => 'শব্দৰ ব্যৱধান';

  @override
  String get book_paragraphs => 'অনুচ্ছেদ';

  @override
  String get book_paragraphs_indent => 'ইণ্ডেণ্ট';

  @override
  String get book_paragraphs_spaced => 'ফাঁক থকা';

  @override
  String get book_justify => 'পাঠ দুয়োফালে সমান';

  @override
  String get book_hyphenate => 'হাইফেনেৰে শব্দ ভাঙক';

  @override
  String get book_bold => 'বোল্ড পাঠ';

  @override
  String get book_publisher_styles => 'কিতাপৰ ডিজাইন';

  @override
  String get book_horizontal_text => 'অনুভূমিক পাঠ';

  @override
  String get book_vertical_text => 'উলম্ব লিখন';

  @override
  String get book_marks => 'চিহ্নসমূহ';

  @override
  String get book_no_marks =>
      'এতিয়ালৈ একো চিহ্নিত কৰা হোৱা নাই। ওপৰৰ বুকমাৰ্কত টিপক, বা হাইলাইট কৰিবলৈ পাঠ বাছনি কৰক।';

  @override
  String get book_no_notes =>
      'এতিয়ালৈ কোনো টোকা নাই। এটা যোগ কৰিবলৈ পাঠ বাছনি কৰক।';

  @override
  String book_note_line(String note) {
    return 'টোকা: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return '$totalৰ পৃষ্ঠা $page';
  }

  @override
  String get book_other_buttons => 'অন্য বুটামবোৰ';

  @override
  String get book_jump_title => 'লৈ যাওক';

  @override
  String get book_jump_page => 'পৃষ্ঠা';

  @override
  String get book_jump_chapter => 'অধ্যায়';

  @override
  String get book_jump_percent => 'শতাংশ';

  @override
  String get book_line_guide => 'শাৰী গাইড';

  @override
  String get book_status_line => 'স্থিতি শাৰী';

  @override
  String get book_show_page => 'পৃষ্ঠা নম্বৰ';

  @override
  String get book_show_place => 'পৃষ্ঠা বা অধ্যায় নম্বৰ';

  @override
  String get book_show_pages_left => 'অধ্যায়ত বাকী পৃষ্ঠা';

  @override
  String get book_show_time_left => 'অধ্যায়ত বাকী সময়';

  @override
  String get book_show_percent => 'কিতাপৰ শতাংশ';

  @override
  String get book_read_aloud => 'ডাঙৰকৈ পঢ়ক';

  @override
  String get book_nothing_to_read => 'ইয়াত ডাঙৰকৈ পঢ়িবলৈ একো নাই';

  @override
  String get book_sleep_timer => 'স্লীপ টাইমাৰ';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes মিনিট';
  }

  @override
  String get book_sleep_chapter_end => 'অধ্যায়ৰ শেষত';

  @override
  String get sleep_episode_end => 'খণ্ডৰ শেষত';

  @override
  String get sleep_timer_paused => 'স্লীপ টাইমাৰে ৰখালে';

  @override
  String sleep_timer_again(String length) {
    return 'স্লীপ টাইমাৰ পুনৰ ছেট কৰা হ\'ল: $length';
  }

  @override
  String get sleep_time_left => 'বাকী সময়';

  @override
  String get sleep_set_for => 'ছেট কৰা';

  @override
  String get sleep_stops_at => 'বন্ধ হ\'ব';

  @override
  String sleep_stops_at_time(String time) {
    return '$time বজাত বন্ধ হ\'ব';
  }

  @override
  String get sleep_or_at_end => 'বা ইয়াৰ শেষত বন্ধ কৰক';

  @override
  String get sleep_this_chapter => 'এই অধ্যায়';

  @override
  String get sleep_this_file => 'এই ফাইল';

  @override
  String get sleep_this_episode => 'এই খণ্ড';

  @override
  String get sleep_the_book => 'কিতাপ';

  @override
  String get sleep_whole_book => 'গোটেই কিতাপ';

  @override
  String sleep_in(String time) {
    return '$time পিছত';
  }

  @override
  String get tts_back_to_voice => 'পঢ়ি থকা পাঠলৈ উভতক';

  @override
  String get tts_voice_automatic => 'স্বয়ংক্ৰিয়';

  @override
  String get tts_voice_system => 'ছিষ্টেমৰ কণ্ঠ';

  @override
  String get book_voice => 'কণ্ঠ';

  @override
  String get book_voice_premium => 'প্ৰিমিয়াম';

  @override
  String get book_voice_enhanced => 'উন্নত';

  @override
  String get book_voice_download => 'Apple ৰ উন্নত কণ্ঠ লওক';

  @override
  String get book_voice_download_how =>
      'Tabiyomi ৰ পৰা ওলাই iOS ৰ নিজৰ ছেটিং (ধূসৰ গিয়েৰ) খোলক, তাৰ পিছত সুগম্যতা › পঢ়া আৰু কোৱা › কণ্ঠ। ভাষা বাছনি কৰি “উন্নত” বা “প্ৰিমিয়াম” চিহ্নিত এটা কণ্ঠ ডাউনলোড কৰক। তাৰ পিছত ই ইয়াত দেখা যাব।';

  @override
  String get speech_rules => 'উচ্চাৰণৰ নিয়ম';

  @override
  String get speech_rules_empty =>
      'যিকোনো কণ্ঠই পঢ়াৰ আগতে, নিয়মে নাম, শব্দ বা উচ্চাৰণ যেনেকৈ শুনিব লাগে তেনেকৈ সলনি কৰে।';

  @override
  String get speech_rule_add => 'নিয়ম যোগ কৰক';

  @override
  String get speech_rule_edit => 'নিয়ম সম্পাদনা';

  @override
  String get speech_rule_find => 'বিচাৰক';

  @override
  String get speech_rule_replace => 'ইয়াৰ সলনি কওক';

  @override
  String get speech_rule_regex => 'ৰেগুলাৰ এক্সপ্ৰেশ্যন';

  @override
  String get speech_rule_sample => 'নমুনা বাক্য';

  @override
  String get speech_rule_silent => 'কোৱা নহয়';

  @override
  String speech_rule_sounds(String text) {
    return 'এনেদৰে কোৱা হয়: $text';
  }

  @override
  String get speech_rule_deleted => 'নিয়ম মচা হ\'ল';

  @override
  String get removed_from_library => 'পুথিভঁৰালৰ পৰা আঁতৰোৱা হ\'ল';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'পুথিভঁৰালৰ পৰা $countটা শিৰোনাম আঁতৰোৱা হ\'ল',
      one: 'পুথিভঁৰালৰ পৰা $countটা শিৰোনাম আঁতৰোৱা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'পুথিভঁৰালৰ পৰা আঁতৰোৱা হ\'ল, ইমপৰ্ট কৰা ফাইলো';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম পঢ়া বুলি চিহ্নিত',
      one: '$countটা শিৰোনাম পঢ়া বুলি চিহ্নিত',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম নপঢ়া বুলি চিহ্নিত',
      one: '$countটা শিৰোনাম নপঢ়া বুলি চিহ্নিত',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'এই শ্ৰেণীত এতিয়াও একো নাই';

  @override
  String get empty_category_hint =>
      'পুথিভঁৰালত শিৰোনাম টিপি ধৰি বাছনি কৰক, তাৰ পিছত ইয়াৰ শ্ৰেণী নিৰ্ধাৰণ কৰক।';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titlesটা শিৰোনামত',
      one: '$titlesটা শিৰোনামত',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 $chaptersটা নতুন অধ্যায়',
      one: '$chaptersটা নতুন অধ্যায়',
      zero: 'কোনো নতুন অধ্যায় নাই',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titlesটা শিৰোনামত',
      one: '$titlesটা শিৰোনামত',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 $chaptersটা নতুন খণ্ড',
      one: '$chaptersটা নতুন খণ্ড',
      zero: 'কোনো নতুন খণ্ড নাই',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আপোনাৰ আপডেট ছেটিঙৰ বাবে $countটা শিৰোনাম বাদ দিয়া হ\'ল',
      one: 'আপোনাৰ আপডেট ছেটিঙৰ বাবে $countটা শিৰোনাম বাদ দিয়া হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'আপডেটৰ ত্ৰুটি পৰিষ্কাৰ কৰা হ\'ল';

  @override
  String get scale_type_fill_screen => 'স্ক্ৰীন ভৰাওক';

  @override
  String get scale_type_shrink => 'কেৱল সৰু কৰক';

  @override
  String get danmaku_outline_thin => 'পাতল';

  @override
  String get danmaku_outline_thick => 'ডাঠ';

  @override
  String get danmaku_no_outline => 'আউটলাইন নাই';

  @override
  String get player_finding_video => 'ভিডিঅ’ বিচাৰি থকা হৈছে';

  @override
  String get player_other_servers => 'আন এটা চাৰ্ভাৰ চেষ্টা কৰক';

  @override
  String get player_release_to_cancel => 'বাতিল কৰিবলৈ এৰি দিয়ক';

  @override
  String get player_video_failed => 'এই ভিডিঅ’টো ল’ড নহ’ল';

  @override
  String player_video_failed_from(String source) {
    return '$sourceৰ পৰা ভিডিঅ’টো ল’ড নহ’ল';
  }

  @override
  String get danmaku_no_limit => 'সীমা নাই';

  @override
  String get danmaku_white => 'সকলো বগা';

  @override
  String get reload_chapter => 'অধ্যায় পুনৰ লোড কৰক';

  @override
  String get downloads_disk_full => 'পৰ্যাপ্ত ষ্ট\'ৰেজ নাই। ডাউনলোড ৰখোৱা আছে।';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা অধ্যায় শাৰীত। ডাউনলোড ৰখোৱা আছে।',
      one: '$countটা অধ্যায় শাৰীত। ডাউনলোড ৰখোৱা আছে।',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা খণ্ড শাৰীত। ডাউনলোড ৰখোৱা আছে।',
      one: '$countটা খণ্ড শাৰীত। ডাউনলোড ৰখোৱা আছে।',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'শেষ বেকআপ';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novelsখন উপন্যাস',
      one: '$novelsখন উপন্যাস',
    );
    return 'আপোনাৰ পুথিভঁৰালত এতিয়া $manga মাংগা, $anime এনিমে, $_temp0 আছে।';
  }

  @override
  String get device_sync_leave_message =>
      'ইয়াত বা তাত একো মচা নহয়। ইয়াৰ মাজতে আপুনি ইয়াত যি মচে, এই ডিভাইচ পুনৰ যোগ দিলে সেয়া ঘূৰি আহে।';

  @override
  String get sync_between_devices => 'আপোনাৰ ডিভাইচবোৰৰ মাজত';

  @override
  String get sync_through_storage => 'আপোনাৰ নিজৰ ষ্ট\'ৰেজৰ যোগেদি';

  @override
  String get sync_pair_with => 'কোনো ডিভাইচ বা চাৰ্ভাৰৰ সৈতে পেয়াৰ কৰক';

  @override
  String get sync_pair_with_summary => 'তাৰ ক\'ড স্কেন কৰক বা লিংক পে\'ষ্ট কৰক';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return 'আনক এই $_temp0 ৰ সৈতে পেয়াৰ হ\'বলৈ দিয়ক';
  }

  @override
  String get sync_let_others_summary => 'এপ খোলা থাকোঁতে ই লাইব্ৰেৰী ৰাখে';

  @override
  String get webdav_summary => 'Nextcloud, NAS, আপোনাৰ নিজৰ চাৰ্ভাৰ';

  @override
  String get webdav_address => 'ঠিকনা';

  @override
  String get webdav_address_invalid => 'এইটো ঠিকনা নহয়';

  @override
  String get webdav_change => 'ঠিকনা সলনি কৰক';

  @override
  String get webdav_connect => 'সংযোগ কৰক';

  @override
  String sync_with_name(String name) {
    return '$nameৰ সৈতে';
  }

  @override
  String get sync_other_way => 'আন উপায়েৰে ছিংক কৰক';

  @override
  String get sync_stop_storage_message => 'ইয়াত বা ষ্ট\'ৰেজত একো মচা নহয়।';

  @override
  String get storage_away => 'ষ্ট\'ৰেজলৈ যাব পৰা নাই';

  @override
  String get storage_away_help => 'সংযোগ আৰু ঠিকনা পৰীক্ষা কৰক।';

  @override
  String get storage_certificate => 'এই ডিভাইচে তাৰ প্ৰমাণপত্ৰ বিশ্বাস নকৰে।';

  @override
  String get storage_sign_in => 'নাম বা পাছৱৰ্ড ভুল।';

  @override
  String get storage_forbidden => 'এই একাউণ্টে তাত ফাইল ৰাখিব নোৱাৰে।';

  @override
  String get storage_not_found => 'এই ঠিকনাত একো নাই।';

  @override
  String get storage_not_webdav => 'এই ঠিকনাই WebDAV হিচাপে উত্তৰ নিদিয়ে।';

  @override
  String get storage_conflict =>
      'ষ্ট\'ৰেজে ফাইলটো তাত ৰাখিব নোৱাৰিলে। ঠিকনা পৰীক্ষা কৰক।';

  @override
  String get storage_locked =>
      'ষ্ট\'ৰেজৰ এটা ফাইল লক হৈ আছে। পিছত আকৌ চেষ্টা কৰক।';

  @override
  String get storage_full => 'ষ্ট\'ৰেজ ভৰি গৈছে।';

  @override
  String get storage_other => 'ষ্ট\'ৰেজে এটা ত্ৰুটিৰে উত্তৰ দিলে।';

  @override
  String storage_file_damaged(String device) {
    return 'ষ্ট\'ৰেজত থকা $deviceৰ এটা ফাইল বিকল আৰু বাদ দিয়া হ\'ল।';
  }

  @override
  String storage_file_newer(String device) {
    return '$deviceত নতুন Tabiyomi আছে। সি পঠোৱা বস্তু ল\'বলৈ এইটো আপডেট কৰক।';
  }

  @override
  String get storage_device_unnamed => 'আন এটা ডিভাইচ';

  @override
  String get storage_devices_none =>
      'এতিয়ালৈকে কোনো ডিভাইচে ইয়াত ছিংক কৰা নাই';

  @override
  String get storage_forget_message =>
      'তাৰ ফাইলবোৰ ষ্ট\'ৰেজৰ পৰা আঁতৰোৱা হয়। সি ছিংক কৰা বস্তু আপোনাৰ ডিভাইচত থাকে।';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return 'আপোনাৰ আন ডিভাইচে এই $_temp0ৰ লাইব্ৰেৰী লয়';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return 'এই $_temp0টোৱে আপোনাৰ আন ডিভাইচৰ পৰা সকলো পায়';
  }

  @override
  String get sync_upload_storage_info =>
      'আন ডিভাইচতো থকা বস্তুত এই ডিভাইচৰ ডেটা লিখা হ\'ব। তাত একো মচা নহয়।';

  @override
  String get sync_download_storage_info =>
      'ষ্ট\'ৰেজৰ পৰা সকলো আনে। এই ডিভাইচত একো মচা নহয়।';

  @override
  String get storage_forget_unnamed => 'আনটো ডিভাইচ আঁতৰাবনে?';

  @override
  String get download_video_quality => 'ভিডিঅ\'ৰ মান';

  @override
  String get download_video_quality_subtitle =>
      'উৎসই কেইবাটাও দিলে খণ্ড ডাউনলোডে কোনটো ভিডিঅ\' লয়।';

  @override
  String get download_video_first => 'উৎসৰ প্ৰথমটো';

  @override
  String get download_video_best => 'সৰ্বোত্তম';

  @override
  String get download_video_smallest => 'আটাইতকৈ সৰু';

  @override
  String get keep_screen_on_while_downloading =>
      'ডাউনলোডৰ সময়ত স্ক্ৰীন অন ৰাখক';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'iOS 26ৰ পৰা, আপুনি আৰম্ভ কৰা ডাউনলোড স্ক্ৰীন লক থাকিলেও চলি থাকে; বাকীবোৰ অলপ পিছতে ৰৈ যায়';

  @override
  String get default_category => 'ডিফল্ট শ্ৰেণী';

  @override
  String get default_category_description =>
      'পুথিভঁৰালত যোগ কৰিলে শিৰোনাম ক\'লৈ যায়';

  @override
  String get default_category_ask => 'সদায় সোধক';

  @override
  String get default_category_none => 'কোনো শ্ৰেণী নহয়';

  @override
  String added_to_category(String name) {
    return '$name ত যোগ হ\'ল';
  }

  @override
  String get change => 'সলনি';

  @override
  String get mark_all_as_read => 'সকলো পঢ়া বুলি চিহ্নিত কৰক';

  @override
  String get marked_as_read => 'পঢ়া বুলি চিহ্নিত হ\'ল';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'মাংগা',
      'anime': 'এনিমে',
      'other': 'মাংগা আৰু এনিমে',
    });
    return 'এই বেকআপটো আপোনাৰ পুথিভঁৰালত মিলাওক, বা ইয়াৰে আপোনাৰ $_temp0 সলনি কৰক।';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'মাংগা',
      'anime': 'এনিমে',
      'other': 'মাংগা আৰু এনিমে',
    });
    return 'আপোনাৰ $_temp0 মচি তাৰ ঠাইত এই বেকআপৰবোৰ ৰাখে। বাকী সকলো যেনেকৈ আছে তেনেকৈ থাকে।';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'মাংগা',
      'anime': 'এনিমে',
      'other': 'মাংগা আৰু এনিমে',
    });
    return 'আপোনাৰ $_temp0 সলনি কৰিবলৈ সাজু';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'মাংগা',
      'anime': 'এনিমে',
      'other': 'মাংগা আৰু এনিমে',
    });
    return 'ই আপোনাৰ $_temp0 ($currentCountটা ছিৰিজ) মচি এই বেকআপৰ $backupCountটা ছিৰিজেৰে সলনি কৰে। স্থানীয় কিতাপকে ধৰি বাকী সকলো তেনেকৈ থাকে। কেৱল ৰ\'ল বেক কৰিহে ঘূৰাব পাৰি।';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'মাংগা',
      'anime': 'এনিমে',
      'other': 'মাংগা আৰু এনিমে',
    });
    return 'আপোনাৰ $_temp0 বেকআপৰ $countটা ছিৰিজেৰে সলনি কৰা হ\'ল।';
  }

  @override
  String get skip_intro_length => 'এৰাৰ দৈৰ্ঘ্য';

  @override
  String get danmaku_delay => 'মন্তব্যৰ পলম';

  @override
  String get danmaku_delay_hint =>
      'অতি আগতে (+) বা অতি পলমকৈ (-) অহা মন্তব্যৰ বাবে। এই ছিৰিজৰ বাবে ৰখা হয়।';

  @override
  String get fullscreen_phone_info => 'পঢ়াৰ সময়ত ঘড়ী আৰু বেটাৰী লুকুৱায়।';

  @override
  String get restore_kotatsu_warning =>
      'ই আপোনাৰ মাংগা আৰু সেইবোৰৰ শ্ৰেণী বেকআপৰবোৰেৰে সলনি কৰে। এনিমে, উপন্যাস আৰু স্থানীয় কিতাপ থাকে। অধ্যায় আৰু পঢ়াৰ অগ্ৰগতি অনা নহয়।';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস ইনষ্টল কৰা নাই: $names',
      one: '$countটা উৎস ইনষ্টল কৰা নাই: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'AI ক সোধক';

  @override
  String get ask_grammar => 'ব্যাকৰণ';

  @override
  String get ask_simpler => 'সহজকৈ';

  @override
  String get ask_background => 'প্ৰসংগ';

  @override
  String get ask_field_hint => 'নিজৰ প্ৰশ্ন সোধক';

  @override
  String get ask_send => 'পঠিয়াওক';

  @override
  String get ask_stop => 'ৰখাওক';

  @override
  String get ask_thinking => 'ভাবি আছে…';

  @override
  String ask_asking(String service) {
    return '$service ক সোধা হৈছে…';
  }

  @override
  String get ask_this_iphone => 'এই iPhone';

  @override
  String get ask_my_computer => 'মোৰ কম্পিউটাৰ';

  @override
  String get ask_other_address => 'আন ঠিকনা';

  @override
  String ask_stood_in(String problem) {
    return '$problem তাৰ সলনি এই iPhone এ উত্তৰ দিলে।';
  }

  @override
  String get ask_settings => 'AI ক সোধক ছেটিং';

  @override
  String ask_fail_no_key(String service) {
    return '$service ৰ এতিয়াও কী নাই।';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service ক ঠিকনা আৰু মডেল লাগে।';
  }

  @override
  String ask_fail_key(String service) {
    return '$service এ কীটো গ্ৰহণ নকৰিলে।';
  }

  @override
  String ask_fail_credit(String service) {
    return '$service একাউণ্টৰ ক্ৰেডিট শেষ হ\'ল।';
  }

  @override
  String ask_limit_reached(String service) {
    return '$serviceৰ সীমা শেষ হৈছে।';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': 'প্ৰতি মিনিটত $count টকেন',
      'tokens_day': 'প্ৰতি দিনে $count টকেন',
      'requests_day': 'প্ৰতি দিনে $count অনুৰোধ',
      'other': 'প্ৰতি মিনিটত $count অনুৰোধ',
    });
    return '$serviceএ এই মডেলক $_temp0 দিয়ে।';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds ছেকেণ্ডত নিজে নিজে আগবাঢ়িব।';
  }

  @override
  String ask_limit_try_in(String time) {
    return '$time পাছত আকৌ চেষ্টা কৰক।';
  }

  @override
  String get ask_limit_try_later => 'পাছত আকৌ চেষ্টা কৰক।';

  @override
  String get ask_other_model => 'আন মডেল';

  @override
  String get ask_other_translator => 'আন অনুবাদক';

  @override
  String ask_fail_network(String service) {
    return '$service লৈ সংযোগ কৰিব পৰা নাই। সংযোগ পৰীক্ষা কৰক।';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service এ উত্তৰ দিবলৈ বহুত সময় ল\'লে।';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service এ এই প্ৰশ্নটো অৱৰোধ কৰিলে।';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service এ $model ৰে উত্তৰ দিব নোৱাৰে। আন এটা মডেল বাছনি কৰক।';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model ৰ বাবে $service ৰ পেইড একাউণ্ট লাগে। আন এটা মডেল বাছনি কৰক।';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'আপোনাৰ $service কীয়ে $model ব্যৱহাৰ কৰিব নোৱাৰে। আন এটা মডেল বাছনি কৰক।';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'ই $service ৰ বাবে অতি দীঘল। চুটি বাছনি এটা চেষ্টা কৰক।';
  }

  @override
  String ask_fail_server(String service) {
    return '$service ৰ নিজৰ এটা সমস্যা হৈছে। পিছত পুনৰ চেষ্টা কৰক।';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service এ কোনো উত্তৰ নপঠিয়ালে।';
  }

  @override
  String get ask_fail_cut => 'দৈৰ্ঘ্যৰ সীমাত উত্তৰটো মাজতে কাট খালে।';

  @override
  String get ask_stopped => 'ৰখোৱা হ\'ল।';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service এ উত্তৰ দিব নোৱাৰিলে: $detail';
  }

  @override
  String get ask_device_off =>
      'iPhone ৰ মডেল ব্যৱহাৰ কৰিবলৈ ইয়াৰ ছেটিঙত Apple Intelligence অন কৰক।';

  @override
  String get ask_device_downloading =>
      'iPhone এ এতিয়াও ইয়াৰ মডেল ডাউনলোড কৰি আছে।';

  @override
  String get ask_device_ineligible => 'এই iPhone এ Apple ৰ মডেল চলাব নোৱাৰে।';

  @override
  String get ask_device_old => 'Apple ৰ মডেলক iOS 26 লাগে।';

  @override
  String get ask_device_language => 'এই iPhone ৰ মডেলে এই ভাষা নকয়।';

  @override
  String get ask_device_about =>
      'বিনামূলীয়া আৰু অফলাইন; iPhone ৰ পৰা একো বাহিৰলৈ নাযায়';

  @override
  String get ask_keyless_note => 'কী নোহোৱাকৈ বিনামূলীয়া: মিনিটত 2টা প্ৰশ্ন।';

  @override
  String ask_sent(String service) {
    return '$service এ বাছনি কৰা অংশ, ইয়াৰ বাক্য আৰু অনুচ্ছেদ, কিতাপৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন পায়।';
  }

  @override
  String get ask_sent_device => 'সকলো এই iPhone তে থাকে।';

  @override
  String get ask_sent_gemini =>
      'Google এ বাছনি কৰা অংশ, ইয়াৰ বাক্য আৰু অনুচ্ছেদ, কিতাপৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন পায়, আৰু বিনামূলীয়া কীৰে পঠিওৱাখিনি নিজৰ সামগ্ৰী উন্নত কৰিবলৈ ব্যৱহাৰ কৰিব পাৰে।';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter এ বাছনি কৰা অংশ, ইয়াৰ বাক্য আৰু অনুচ্ছেদ, কিতাপৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন মডেল চলোৱা কোম্পানীলৈ পঠিয়ায়।';

  @override
  String get ask_sent_ovh =>
      'OVHcloud এ বাছনি কৰা অংশ, ইয়াৰ বাক্য আৰু অনুচ্ছেদ, কিতাপৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন পায়। ইয়াৰ মতে ই একো জমা নাৰাখে।';

  @override
  String get ask_sent_own =>
      'বাছনি কৰা অংশ, ইয়াৰ বাক্য আৰু অনুচ্ছেদ, কিতাপৰ শিৰোনাম আৰু লেখক, আৰু আপোনাৰ প্ৰশ্ন আপুনি লিখা ঠিকনালৈ যায়।';

  @override
  String get ask_none => 'কোনো ছেট আপ নাই';

  @override
  String get ask_group_paid => 'পেইড';

  @override
  String get ask_group_own => 'আপোনাৰ নিজৰ';

  @override
  String get ask_key_optional => 'কী (যদি বিচাৰে)';

  @override
  String get ask_get_key => 'কী লওক';

  @override
  String get ask_choose_model => 'সেৱাৰ তালিকাৰ পৰা বাছক';

  @override
  String get ask_no_models => 'কোনো মডেল তালিকাত নাই।';

  @override
  String get ask_models_works => 'কাম কৰে';

  @override
  String get ask_models_untried => 'এতিয়াও পৰীক্ষা কৰা হোৱা নাই';

  @override
  String get ask_models_fail => 'কাম নকৰে';

  @override
  String get ask_models_check => 'পৰীক্ষা কৰক';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আটাইবোৰ পৰীক্ষা কৰক ($count)',
      one: 'পৰীক্ষা কৰক',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'পৰীক্ষা চলি আছে, $totalৰ ভিতৰত $done';
  }

  @override
  String get ask_models_patience => 'প্ৰতিটো উত্তৰৰ বাবে সময়সীমা';

  @override
  String get ask_models_patience_about =>
      'তাতকৈ লেহেমীয়া মডেল “কাম নকৰে”ৰ তলত যায়।';

  @override
  String get ask_models_check_about =>
      'পৰীক্ষাই প্ৰতিটো মডেলক এটা চুটি প্ৰশ্ন সোধে।';

  @override
  String get ask_model_credit => 'ক্ৰেডিট লাগে';

  @override
  String get ask_model_access => 'আপোনাৰ কীৰ বাবে মুকলি নহয়';

  @override
  String get ask_model_unfit => 'প্ৰশ্নৰ উত্তৰ নিদিয়ে';

  @override
  String get ask_model_free => 'বিনামূলীয়া';

  @override
  String ask_model_slow(int seconds) {
    return '$seconds ছেকেণ্ডতকৈ বেছি লাগিল';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds ছেকেণ্ড';
  }

  @override
  String ask_model_over(int seconds) {
    return '$seconds ছেকেণ্ডতকৈ বেছি';
  }

  @override
  String ask_model_score(int score) {
    return '100ৰ ভিতৰত $score';
  }

  @override
  String ask_model_score_about(int score) {
    return '100ৰ ভিতৰত ≈$score';
  }

  @override
  String get ask_sort_both => 'শ্ৰেষ্ঠ';

  @override
  String get ask_sort_fast => 'আটাইতকৈ দ্ৰুত';

  @override
  String get ask_sort_smart => 'আটাইতকৈ চতুৰ';

  @override
  String get ask_scores_from =>
      'আটাইতকৈ চতুৰ: Arenaৰ নাম নেদেখুওৱা ভোটত ই ১০০টা মডেলৰ কিমানটাক পিছ পেলায়। ≈ বয়স আৰু মূল্যৰ পৰা হিচাপ কৰা।';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model এ $seconds ছেকেণ্ড ধৰি ভাবি আছে।';
  }

  @override
  String get ask_testing => 'পৰীক্ষা কৰা হৈছে…';

  @override
  String get ask_answer_in => 'উত্তৰৰ ভাষা';

  @override
  String get ask_save_note => 'শব্দৰ টোকা হিচাপে সংৰক্ষণ';

  @override
  String get ask_note_saved => 'শব্দৰ টোকাত সংৰক্ষিত';

  @override
  String book_lookup_all_senses(int count) {
    return 'সকলো $countটা অৰ্থ দেখুৱাওক';
  }

  @override
  String get book_lookup_examples => 'উদাহৰণ';

  @override
  String get book_lookup_has_none => 'ভুক্তি নাই';

  @override
  String get book_lookup_no_reply => 'উত্তৰ নাই';

  @override
  String get book_lookup_arrange => 'অভিধান সজাওক…';

  @override
  String get book_lookup_wants_key => 'কী লাগে';

  @override
  String get book_lookup_keys_languages => 'কী আৰু ভাষা…';

  @override
  String get ask_meaning => 'ইয়াত অৰ্থ';

  @override
  String get ask_examples => 'উদাহৰণ';

  @override
  String ask_about(String text) {
    return '“$text”ৰ বিষয়ে সোধক';
  }

  @override
  String get ask_again => 'আকৌ সোধক';

  @override
  String get ask_listen => 'শুনক';

  @override
  String get ask_device_stand_in => 'সেৱাই সঁহাৰি নিদিলে এই iPhone ব্যৱহাৰ কৰক';

  @override
  String get ask_who => 'কোনে উত্তৰ দিব?';

  @override
  String get ask_own_key => 'নিজৰ কীৰে';

  @override
  String get ask_own_key_about =>
      'Gemini আৰু Groq বিনামূলীয়া, বা ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'যোগ বা সলনি কৰক…';

  @override
  String get ask_who_answers => 'কোনে উত্তৰ দিয়ে';

  @override
  String get ask_ready => 'সাজু';

  @override
  String get ask_not_ready => 'কী লাগে';

  @override
  String get ask_add_service => 'সেৱা যোগ কৰক';

  @override
  String get ask_add_service_about =>
      'বিনামূলীয়া, পেইড, আপোনাৰ নিজৰ কম্পিউটাৰ';

  @override
  String get ask_answers => 'উত্তৰ';

  @override
  String get ask_language => 'ভাষা';

  @override
  String get ask_language_app => 'এপ';

  @override
  String get ask_language_book => 'কিতাপ';

  @override
  String get ask_length => 'দৈৰ্ঘ্য';

  @override
  String get ask_length_short => 'চুটি';

  @override
  String get ask_length_long => 'দীঘলীয়া';

  @override
  String get ask_at_once => 'লগে লগে অৰ্থ সোধক';

  @override
  String get ask_at_once_about => '‘AI ক সোধক’ খোলাৰ লগে লগে';

  @override
  String get ask_questions_on_card => 'কাৰ্ডত থকা প্ৰশ্ন';

  @override
  String get ask_own_question => 'আপোনাৰ নিজৰ প্ৰশ্ন';

  @override
  String get ask_own_question_hint => 'এই শব্দটো ক\'ৰ পৰা আহিছে?';

  @override
  String ask_use_service(String service) {
    return '$service ব্যৱহাৰ কৰক';
  }

  @override
  String ask_remove_service(String service) {
    return '$service আঁতৰাওক';
  }

  @override
  String get ask_suggested => 'পৰামৰ্শিত';

  @override
  String ask_works(String service, String seconds) {
    return 'কাম কৰিছে। $service এ $seconds ছেকেণ্ডত উত্তৰ দিলে।';
  }

  @override
  String get ask_get_free_key => 'বিনামূলীয়া কী লওক';

  @override
  String get ask_with_free_key => 'বিনামূলীয়া কীৰে';

  @override
  String get ask_no_key_about => 'কী নালাগে, মিনিটত 2টা প্ৰশ্ন';

  @override
  String get ask_group_free_all => 'বিনামূলীয়া';

  @override
  String get ask_translator_needs => 'ইয়াৰে অনুবাদ কৰিবলৈ এটা সেৱা বাছক';

  @override
  String ask_removed(String service) {
    return '$service আঁতৰোৱা হ\'ল';
  }

  @override
  String get manga_reader => 'মাংগা ৰিডাৰ';

  @override
  String get downloads_and_storage => 'ডাউনলোড আৰু ষ্ট\'ৰেজ';

  @override
  String get backup_and_sync => 'বেকআপ আৰু সিংক';

  @override
  String get group_files_sources => 'ফাইল আৰু উৎস';

  @override
  String get settings_tab_backup => 'বেকআপ';

  @override
  String get settings_tab_pages => 'পৃষ্ঠা';

  @override
  String get settings_tab_controls => 'নিয়ন্ত্ৰণ';

  @override
  String get settings_tab_page => 'পৃষ্ঠা';

  @override
  String get settings_tab_controls_screen => 'নিয়ন্ত্ৰণ আৰু স্ক্ৰীন';

  @override
  String get settings_library_summary => 'আপডেট, শ্ৰেণী';

  @override
  String get settings_backup_summary => 'বেকআপ, ডিভাইচৰ মাজত সিংক';

  @override
  String get settings_voice_per_language => 'প্ৰতিটো ভাষাৰ বাবে বাছনি কৰা';

  @override
  String settings_needs_on(String name) {
    return '“$name” অন থাকিলে দেখায়';
  }

  @override
  String settings_needs_off(String name) {
    return '“$name” অফ থাকিলে দেখায়';
  }

  @override
  String settings_needs_value(String name, String value) {
    return '“$name” “$value” হ\'লে দেখায়';
  }

  @override
  String get settings_needs_dark => 'গাঢ় থীমত দেখায়';

  @override
  String get settings_needs_categories => 'শ্ৰেণী থাকিলে দেখায়';

  @override
  String get discard_changes => 'সলনি বাতিল কৰিবনে?';

  @override
  String get discard => 'বাতিল কৰক';

  @override
  String get settings_needs_change => 'ঘূৰাব পৰা পুথিভঁৰাল সলনিৰ পিছত দেখায়';

  @override
  String get flash_frequency => 'ফ্লেশ্বৰ কম্পাঙ্ক';

  @override
  String get flash_length => 'ফ্লেশ্বৰ দৈৰ্ঘ্য';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'প্ৰতি $n পৃষ্ঠাত',
      one: 'প্ৰতি $n পৃষ্ঠাত',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n মিছে';
  }

  @override
  String get video_decoding => 'ভিডিঅ\' ডিক\'ডিং';

  @override
  String get group_scripts => 'স্ক্ৰিপ্ট';

  @override
  String get subtitle_appearance => 'উপশিৰোনামৰ ৰূপ';

  @override
  String chapter_numbered(int number) {
    return 'অধ্যায় $number';
  }

  @override
  String get add_files => 'ফাইল যোগ কৰক';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nটা ফাইল',
      one: '$nটা ফাইল',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time বাকী';
  }

  @override
  String get downloads_by_title_info =>
      'প্ৰতিটো শিৰোনামে কিমান ঠাই লয় চাওক, আৰু অধ্যায় বা খণ্ড মচক';

  @override
  String get free_space => 'ঠাই খালী কৰক';

  @override
  String get delete_read_downloads => 'পঢ়া আৰু চোৱাবোৰ মচক';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ডাউনলোড',
      one: '$countটা ডাউনলোড',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা ডাউনলোড মচা হ\'ল',
      one: '$countটা ডাউনলোড মচা হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'ডাঙৰ আগতে';

  @override
  String page_of(int page, int total) {
    return '$totalৰ ভিতৰত পৃষ্ঠা $page';
  }

  @override
  String get unfinished => 'অসমাপ্ত';

  @override
  String get source_check_title => 'মোৰ উৎস পৰীক্ষা কৰক';

  @override
  String get source_check_subtitle =>
      'প্ৰতিটো ইনষ্টল কৰা উৎসৰ পৰা ইয়াৰ প্ৰথম পৃষ্ঠা বিচাৰক';

  @override
  String get source_check_start => 'পুনৰ পৰীক্ষা';

  @override
  String get source_check_stop => 'ৰখাওক';

  @override
  String source_check_progress(int done, int total) {
    return 'পৰীক্ষা হৈ আছে: $totalৰ ভিতৰত $doneটাই উত্তৰ দিলে';
  }

  @override
  String source_check_last(String when) {
    return 'শেষ পৰীক্ষা: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎসলৈ মন দিয়া দৰকাৰ',
      one: '$countটা উৎসলৈ মন দিয়া দৰকাৰ',
      zero: 'উত্তৰ দিয়া সকলো উৎসই কাম কৰে',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'অপেক্ষাত';

  @override
  String get source_check_asking => 'পৰীক্ষা হৈ আছে';

  @override
  String get source_check_unchecked => 'পৰীক্ষা কৰা নাই';

  @override
  String get source_check_works => 'কাম কৰে';

  @override
  String source_check_slow(int seconds) {
    return 'কাম কৰে, কিন্তু লাহে ($seconds ছে)';
  }

  @override
  String get source_problem_empty => 'উত্তৰত কোনো শিৰোনাম নাই';

  @override
  String get source_problem_browser => 'ব্ৰাউজাৰত পৰীক্ষা দৰকাৰ';

  @override
  String get source_problem_refused => 'ছাইটে অনুৰোধ প্ৰত্যাখ্যান কৰিলে';

  @override
  String get source_problem_busy => 'সঘনাই সোধা হৈছে: অলপ অপেক্ষা কৰক';

  @override
  String get source_problem_page_missing =>
      'পৃষ্ঠা পোৱা নগ\'ল: হয়তো ছাইটটো স্থানান্তৰ হৈছে';

  @override
  String get source_problem_site_not_found => 'ছাইটৰ ঠিকনা পোৱা নগ\'ল';

  @override
  String get source_problem_no_connection => 'সংযোগ কৰিব পৰা নগ\'ল';

  @override
  String get source_problem_site_down => 'ছাইটত সমস্যা হৈছে';

  @override
  String get source_problem_timed_out => 'সময়মতে উত্তৰ নাই';

  @override
  String get source_problem_extension => 'এক্সটেনশনত ত্ৰুটি';

  @override
  String get source_check_open_web => 'ৱেব ভিউত খোলক';

  @override
  String get source_check_hide => 'উৎস লুকুৱাওক';

  @override
  String source_hidden(String name) {
    return '$name লুকুওৱা হ\'ল। ব্ৰাউজৰ ফিল্টাৰে ইয়াক পুনৰ দেখুৱায়।';
  }

  @override
  String get sourceless_title => 'উৎস নোহোৱা শিৰোনাম';

  @override
  String get sourceless_none => 'আপোনাৰ পুথিভঁৰালৰ প্ৰতিটো শিৰোনামৰ উৎস আছে';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম',
      one: '$countটা শিৰোনাম',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'ইনষ্টল কৰক';

  @override
  String get sourceless_installing => 'ইনষ্টল হৈ আছে';

  @override
  String get missing_sources_title => 'আপোনাৰ পুথিভঁৰাল ঘূৰি আহিল';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা মাংগা',
      one: '$countটা মাংগা',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা এনিমে',
      one: '$countটা এনিমে',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countখন উপন্যাস',
      one: '$countখন উপন্যাস',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সেইবোৰ খুলিবলৈ $countটা উৎস লাগে:',
      one: 'সেইবোৰ খুলিবলৈ $countটা উৎস লাগে:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস ইনষ্টল কৰক',
      one: '$countটা উৎস ইনষ্টল কৰক',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return '$countটাৰ ভিতৰত $index নম্বৰটো ইনষ্টল হৈ আছে';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস ইনষ্টল হ\'ল',
      one: '$countটা উৎস ইনষ্টল হ\'ল',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '$name ইনষ্টল কৰক';
  }

  @override
  String extension_installed(String name) {
    return '$name ইনষ্টল হ\'ল';
  }

  @override
  String get open => 'খোলক';

  @override
  String get later => 'পিছত';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countটা শিৰোনামৰ এনে উৎস আছে যিটো আপোনাৰ কোনো ৰিপজিটৰীয়ে আগ নবঢ়ায়। সেইবোৰ “উৎস নোহোৱা শিৰোনাম”ৰ তলত আছে।',
      one:
          '$countটা শিৰোনামৰ এনে উৎস আছে যিটো আপোনাৰ কোনো ৰিপজিটৰীয়ে আগ নবঢ়ায়। সেইটো “উৎস নোহোৱা শিৰোনাম”ৰ তলত আছে।',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first।';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first আৰু $second।';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second আৰু $third।';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countটা শিৰোনামক সিহঁতৰ উৎস লাগে। যিবোৰ ৰিপজিটৰীৰ পৰা সেইবোৰ আহে সেইবোৰ যোগ কৰক।',
      one:
          '$countটা শিৰোনামক ইয়াৰ উৎস লাগে। যিটো ৰিপজিটৰীৰ পৰা ই আহে সেইটো যোগ কৰক।',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস নাই।',
      one: '$countটা উৎস নাই।',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম এতিয়াও নোখোলে।',
      one: '$countটা শিৰোনাম এতিয়াও নোখোলে।',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'সকলো উৎসত সন্ধান কৰক';

  @override
  String get discover => 'আৱিষ্কাৰ';

  @override
  String get filter_languages => 'ভাষা ফিল্টাৰ কৰক';

  @override
  String get own_files => 'নিজৰ ফাইল';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone ত',
      'ipad': 'iPad ত',
      'computer': 'কম্পিউটাৰত',
      'other': 'ডিভাইচত',
    });
    return 'এই $_temp0';
  }

  @override
  String get shelf_this_season => 'এই ছিজন';

  @override
  String get source_advice_browser =>
      'ৱেব ভিউত খুলি পৰীক্ষাটো সম্পূৰ্ণ কৰক, তাৰ পিছত পুনৰ চেষ্টা কৰক।';

  @override
  String site_check_title(String site) {
    return '$site এ জানিব বিচাৰে যে আপুনি মানুহ';
  }

  @override
  String get site_check_advice =>
      'ইয়াৰ পৰীক্ষা এবাৰ পাৰ কৰক, তাৰ পিছত এই পৃষ্ঠা নিজে নিজে ল\'ড হ\'ব।';

  @override
  String get site_check_open => 'পৰীক্ষা খোলক';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শীৰ্ষকে ইয়াৰ বাবে অপেক্ষা কৰিছে',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'ৱেব ভিউত খোলক: হয়তো ইয়াক পৰীক্ষা বা ছাইন-ইন লাগে।';

  @override
  String get source_advice_busy => 'কেইমিনিটমান অপেক্ষা কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String get source_advice_page_missing =>
      'ছেটিঙত উৎসৰ ঠিকনা পৰীক্ষা কৰক, বা এক্সটেনশন আপডেট কৰক।';

  @override
  String get source_advice_site_not_found =>
      'আপোনাৰ সংযোগ, আৰু ছেটিঙত উৎসৰ ঠিকনা পৰীক্ষা কৰক।';

  @override
  String get source_advice_no_connection =>
      'আপোনাৰ সংযোগ পৰীক্ষা কৰি পুনৰ চেষ্টা কৰক।';

  @override
  String get source_advice_site_down => 'পিছত পুনৰ চেষ্টা কৰক।';

  @override
  String get source_advice_timed_out =>
      'পুনৰ চেষ্টা কৰক, বা ছাইটটো চলি আছেনে চাবলৈ ৱেব ভিউত খোলক।';

  @override
  String get source_advice_extension => 'এক্সটেনশনৰ আপডেট বিচাৰক।';

  @override
  String source_scrambles_pages(String name) {
    return '$name এ নিজৰ পৃষ্ঠাৰ ছবিবোৰ খেলিমেলি কৰে আৰু ইয়াৰ বাবে এনে এটা পদক্ষেপ লাগে যিটো এই এপে নচলায়';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'ছবিৰ ডেটা',
      'zip': 'ZIP-ৰ ভিতৰৰ ফাইল',
      'other': 'পাঠ',
    });
    return '$name এ এনে পৃষ্ঠা দিয়ে যিবোৰ এই এপে এতিয়াও দেখুৱাব নোৱাৰে ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'এক্সটেনশন চাৰ্ভাৰে HTTP $status উত্তৰ দিলে';
  }

  @override
  String extension_server_silent(int status) {
    return 'এক্সটেনশন চাৰ্ভাৰে একো নপঠালে (HTTP $status)। ছেটিং > ব্ৰাউজ > এক্সটেনশন চাৰ্ভাৰত ই চলি আছে নেকি চাওক।';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'এক্সটেনশন চাৰ্ভাৰৰ উত্তৰ পঢ়িব পৰা নগ’ল (HTTP $status)';
  }

  @override
  String get episode_details => 'খণ্ডৰ বিৱৰণ';

  @override
  String get web_episode_info => 'ৱেবৰ পৰা খণ্ডৰ শিৰোনাম আৰু ছবি';

  @override
  String get web_episode_info_info =>
      'লগতে মুক্তিৰ দিন, ফিলাৰ চিহ্ন আৰু স্ক\'ৰ। শিৰোনামৰ নাম AniList আৰু AniZip লৈ, আৰু চীনা নাম Bangumi লৈ পঠিয়ায়।';

  @override
  String episode_airs(int number, String day, String time) {
    return 'খণ্ড $number $day, $time ত সম্প্ৰচাৰ হ\'ব';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'খণ্ড $number আজি $time ত সম্প্ৰচাৰ হ\'ব';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'খণ্ড $number কাইলৈ $time ত সম্প্ৰচাৰ হ\'ব';
  }

  @override
  String chapter_expected(String day) {
    return '$day ৰ আশে-পাশে নতুন অধ্যায় আশা কৰা হৈছে';
  }

  @override
  String get chapter_expected_today => 'আজি নতুন অধ্যায় আশা কৰা হৈছে';

  @override
  String get chapter_expected_tomorrow => 'কাইলৈ নতুন অধ্যায় আশা কৰা হৈছে';

  @override
  String next_release(String day) {
    return 'পৰৱৰ্তী মুক্তি: $day';
  }

  @override
  String get next_release_today => 'পৰৱৰ্তী মুক্তি: আজি';

  @override
  String get next_release_tomorrow => 'পৰৱৰ্তী মুক্তি: কাইলৈ';

  @override
  String episode_expected(String day) {
    return '$day মানত নতুন খণ্ড অহাৰ আশা';
  }

  @override
  String get episode_expected_today => 'আজি নতুন খণ্ড অহাৰ আশা';

  @override
  String get episode_expected_tomorrow => 'কাইলৈ নতুন খণ্ড অহাৰ আশা';

  @override
  String get blur_unwatched_pictures => 'নোচোৱা খণ্ডৰ ছবি অস্পষ্ট কৰক';

  @override
  String get blur_unwatched_pictures_info => 'পৰৱৰ্তীটোৰ ছবি স্পষ্ট থাকে';

  @override
  String get stall_title => 'লোড হ\'বলৈ সময় লাগিছে';

  @override
  String get no_internet => 'ইণ্টাৰনেট নাই';

  @override
  String get lock_stream_ended => 'ষ্ট্ৰীম শেষ হ’ল';

  @override
  String get lock_file_gone => 'ফাইলটো আৰু নাই';

  @override
  String get lock_sound_taken => 'আন এটা এপে ধ্বনি লৈ ললে';

  @override
  String try_server(String server) {
    return '$server চেষ্টা কৰক';
  }

  @override
  String get keep_waiting => 'অপেক্ষা কৰক';

  @override
  String get load_again => 'পুনৰ লোড কৰক';

  @override
  String get reader_translate_page => 'পৃষ্ঠাটো অনুবাদ কৰক';

  @override
  String get reader_show_original => 'মূলটো দেখুৱাওক';

  @override
  String get reader_translating => 'অনুবাদ কৰি থকা হৈছে…';

  @override
  String get reader_reading_page => 'পৃষ্ঠাটো পঢ়ি থকা হৈছে';

  @override
  String reader_words_unread(String name) {
    return '$nameএ পৃষ্ঠাটো পঢ়িব নোৱাৰিলে।';
  }

  @override
  String get reader_load_page_again => 'এই পৃষ্ঠাটো পুনৰ ল\'ড কৰক';

  @override
  String get reader_load_again_failed =>
      'এই পৃষ্ঠাটো পুনৰ ল\'ড কৰিব পৰা নগ\'ল।';

  @override
  String get reader_go_to_page => 'পৃষ্ঠালৈ যাওক';

  @override
  String get torrent_waiting => 'টৰেণ্টৰ বাবে অপেক্ষা';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nটা পীয়েৰ',
      one: '$nটা পীয়েৰ',
      zero: 'এতিয়াও কোনো পীয়েৰ নাই',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% ডাউনলোড হ\'ল';
  }

  @override
  String get torrent_no_peers => 'এই টৰেণ্টৰ বাবে কোনো পীয়েৰে সঁহাৰি নিদিলে';

  @override
  String get scrub_pictures => 'আগ-পিছ কৰোঁতে ছবি';

  @override
  String get scrub_pictures_info =>
      'টাইমলাইনত আপুনি টনা ঠাইৰ ফ্ৰেম দেখুৱায়; ষ্ট্ৰীমৰ অলপ বেছি লোড কৰে';

  @override
  String get skip_stream_ads => 'ষ্ট্ৰীমৰ বিজ্ঞাপন এৰি যাওক';

  @override
  String get skip_stream_ads_info =>
      'ভিডিঅ\'ত সুমুৱাই দিয়া বিজ্ঞাপন চলোৱা আৰু ডাউনল\'ড কৰোঁতে আঁতৰায়';

  @override
  String subtitle_key_refused(String source) {
    return '$source: কী প্ৰত্যাখ্যান কৰা হ\'ল';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: সীমা পালে';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: কোনো উত্তৰ নাই';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: সংযোগ কৰিব পৰা নগ\'ল';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: অনুৰোধ প্ৰত্যাখ্যান';
  }

  @override
  String get subtitle_broken => 'খুলিব পৰা নগ\'ল';

  @override
  String get subtitle_fragment => 'মাত্ৰ কেইটামান শাৰী';

  @override
  String get subtitle_other_language => 'আন এটা ভাষাত';

  @override
  String subtitle_loaded(String source) {
    return 'উপশিৰোনাম ল\'ড হ\'ল: $source';
  }

  @override
  String get cast => 'টিভিত কাষ্ট কৰক';

  @override
  String get cast_searching => 'টিভি বিচাৰি থকা হৈছে…';

  @override
  String get cast_none_found =>
      'কোনো Chromecast বা Google TV পোৱা নগ\'ল। টিভিটো একেটা Wi-Fi নেটৱৰ্কত থাকিব লাগিব।';

  @override
  String get cast_local_network =>
      'Tabiyomiক ছেটিঙত “স্থানীয় নেটৱৰ্ক”ও অন থকাটো লাগে।';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'এটা Apple TV বা AirPlay টিভি বাছক';

  @override
  String cast_airplay_play(String device) {
    return '$device ত ভিডিঅ\' চলাওক';
  }

  @override
  String cast_connecting(String device) {
    return '$device লৈ সংযোগ হৈ আছে…';
  }

  @override
  String cast_reconnecting(String device) {
    return '$device লৈ পুনৰ সংযোগ হৈ আছে…';
  }

  @override
  String cast_loading(String device) {
    return '$device ত লোড হৈ আছে…';
  }

  @override
  String cast_playing_on(String device) {
    return '$device ত চলি আছে';
  }

  @override
  String get cast_stop => 'কাষ্ট কৰা বন্ধ কৰক';

  @override
  String get cast_volume => 'টিভিৰ ভলিউম';

  @override
  String get cast_torrent => 'টৰেণ্ট টিভিত চলিব নোৱাৰে।';

  @override
  String get cast_separate_audio =>
      'এই শব্দ এটা পৃথক ফাইল, যাক টিভিয়ে লগতে চলাব নোৱাৰে। কাষ্ট কৰিবলৈ ভিডিঅ\'ৰ নিজৰ শব্দ বাছক।';

  @override
  String cast_format(String device, String format) {
    return '$device এ $format ভিডিঅ\' চলাব নোৱাৰে।';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device এ $format শব্দ চলাব নোৱাৰে।';
  }

  @override
  String cast_unreachable(String device) {
    return '$device লৈ সংযোগ কৰিব পৰা নগ\'ল';
  }

  @override
  String cast_unplayable(String device) {
    return '$device এ এই ভিডিঅ\' চলাব নোৱাৰিলে';
  }

  @override
  String cast_lost(String device) {
    return '$device ৰ সৈতে সংযোগ হেৰাল। ই হয়তো এতিয়াও চলি আছে।';
  }

  @override
  String cast_ended(String device) {
    return '$device লৈ কাষ্টিং শেষ হ\'ল';
  }

  @override
  String cast_sound_only(String device) {
    return '$device এ কেৱল শব্দ বজায়';
  }

  @override
  String get cast_no_network => 'কাষ্ট কৰিবলৈ Wi-Fi নেটৱৰ্কত সংযোগ কৰক';

  @override
  String get backup_copy_to_sync =>
      'স্বয়ংক্ৰিয় বেকআপ সিংক কম্পিউটাৰলৈ কপি কৰক';

  @override
  String get backup_copy_never => 'এতিয়াও কোনো বেকআপ কপি হোৱা নাই';

  @override
  String backup_copy_last(String when, String size) {
    return 'শেষ কপি: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'শেষ বেকআপটো সিংক কম্পিউটাৰৰ বাবে অতি ডাঙৰ আছিল (সীমা $size)';
  }

  @override
  String get backup_copy_update_host =>
      'তাত বেকআপ ৰাখিবলৈ সিংক কম্পিউটাৰ আপডেট কৰক';

  @override
  String get backup_copy_needs_auto => 'স্বয়ংক্ৰিয় বেকআপ অফ আছে';

  @override
  String get settings_needs_sync_computer =>
      'সিংক কম্পিউটাৰৰ সৈতে পেয়াৰ থাকিলে দেখায়';

  @override
  String get settings_needs_paired => 'এই ডিভাইচ পেয়াৰ হ’লে দেখা যায়';

  @override
  String get sync_backups_title => 'আপোনাৰ সিংক কম্পিউটাৰত';

  @override
  String get sync_backups_loading => 'বেকআপ বিচাৰি থকা হৈছে…';

  @override
  String get sync_backups_none => 'তাত এতিয়াও কোনো বেকআপ নাই';

  @override
  String get sync_backups_unreachable =>
      'সিংক কম্পিউটাৰলৈ সংযোগ কৰিব পৰা নগ\'ল';

  @override
  String sync_backups_this_device(String name) {
    return '$name (এই ডিভাইচ)';
  }

  @override
  String get sync_backups_downloading => 'বেকআপ ডাউনলোড হৈ আছে';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$totalৰ ভিতৰত $done';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'বেকআপ ডাউনলোড কৰিব পৰা নগ\'ল: $error';
  }

  @override
  String get sync_backups_gone => 'সেই বেকআপটো আৰু সিংক কম্পিউটাৰত নাই';

  @override
  String get device_sync_backups_section => 'ইয়াত ৰখা বেকআপ';

  @override
  String get device_sync_backups_info =>
      'পেয়াৰ কৰা ডিভাইচবোৰে নিজৰ নতুনতম স্বয়ংক্ৰিয় বেকআপ ইয়ালৈ কপি কৰে। প্ৰতিটো ডিভাইচৰ শেষৰ পাঁচটা ৰখা হয়।';

  @override
  String get device_sync_backup_delete_title => 'এই বেকআপ মচিবনে?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'কম্পিউটাৰ',
      'other': 'ডিভাইচ',
    });
    return '$nameৰ বেকআপৰ কপি ($when) এই $_temp0ৰ পৰা আঁতৰোৱা হয়।';
  }

  @override
  String get notify_new_chapters => 'নতুন অধ্যায়ৰ জাননী দিয়ক';

  @override
  String notify_new_chapters_subtitle(String system) {
    return '$system এ অনুমতি দিলে দিনটোত কেইবাবাৰ পৰীক্ষা কৰে, আৰু নতুন অধ্যায় আৰু খণ্ডৰ বাবে এটা নীৰৱ জাননী পঠিয়ায়।';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Tabiyomi ৰ জাননী অফ আছে। $system ছেটিঙত Tabiyomi ৰ অধীনত অনুমতি দিয়ক।';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'iOS ছেটিঙত বেকগ্ৰাউণ্ড এপ ৰিফ্ৰেছ অফ আছে, সেয়ে এপ বন্ধ থকা অৱস্থাত একো বিচৰা নহয়।';

  @override
  String get notify_new_chapters_restricted =>
      'Android এ Tabiyomi ৰ বেটাৰী ব্যৱহাৰ সীমিত কৰিছে, সেয়ে এপ বন্ধ থকা অৱস্থাত একো বিচৰা নহয়।';

  @override
  String get open_settings => 'ছেটিং খোলক';

  @override
  String get turn_on => 'অন কৰক';

  @override
  String get not_now => 'এতিয়া নহয়';

  @override
  String get new_chapters_title => 'নতুন অধ্যায়';

  @override
  String get new_episodes_title => 'নতুন খণ্ড';

  @override
  String get new_chapters_and_episodes_title => 'নতুন অধ্যায় আৰু খণ্ড';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনামত',
      one: '$countটা শিৰোনামত',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'এই শিৰোনামৰ জাননী অফ কৰক';

  @override
  String get unmute_title_notifications => 'এই শিৰোনামৰ জাননী অন কৰক';

  @override
  String tv_hidden_categories(String all) {
    return 'প্ৰতিটো শিৰোনাম লুকুওৱা শ্ৰেণীত আছে।\nএটা দেখুৱাবলৈ “$all”ত OK টিপি ধৰক।';
  }

  @override
  String get tv_no_match => 'মিল থকা কোনো এনিমে নাই';

  @override
  String tv_no_match_in(String category) {
    return '“$category”ত মিল থকা কোনো এনিমে নাই';
  }

  @override
  String get tv_filters_match_none =>
      'বৰ্তমানৰ ফিল্টাৰৰ সৈতে কোনো এনিমে নিমিলে।\nসন্ধানৰ কাষৰ বুটামটোৰ পৰা সেইবোৰ সলনি কৰক।';

  @override
  String get recently_added => 'শেহতীয়াকৈ যোগ কৰা';

  @override
  String get tv_category_empty =>
      'এই শ্ৰেণীত এতিয়াও কোনো এনিমে নাই।\nকোনো শিৰোনামৰ বিৱৰণ পৃষ্ঠাৰ পৰা ইয়াত যোগ কৰক।';

  @override
  String tv_resume_at(String time) {
    return '$timeৰ পৰা';
  }

  @override
  String tv_new_count(int count) {
    return '$countটা নতুন';
  }

  @override
  String get decoder_auto_hardware => 'স্বয়ংক্ৰিয় (হাৰ্ডৱেৰ)';

  @override
  String get decoder_software => 'ছফ্টৱেৰ (হাৰ্ডৱেৰ নোহোৱাকৈ)';

  @override
  String source_has_episode(String number) {
    return '$number নং খণ্ড আছে';
  }

  @override
  String get source_not_there => 'তাত নাই';

  @override
  String get source_no_answer => 'উত্তৰ নিদিলে';

  @override
  String get source_playing_now => 'এতিয়া চলি আছে';

  @override
  String back_to_source(String source) {
    return '$sourceলৈ উভতি যাওক';
  }

  @override
  String get no_other_source_installed => 'আন কোনো উৎস ইনষ্টল কৰা নাই';

  @override
  String get auto_server => 'নিজে নিজে আন ছাৰ্ভাৰ';

  @override
  String get auto_server_info => 'বিফল হ’লে বা ২০ ছেকেণ্ড ছবি নাথাকিলে';

  @override
  String player_trying_server(String server) {
    return '$server চেষ্টা কৰি আছে';
  }

  @override
  String get stream_stats => 'ষ্ট্ৰীমৰ তথ্য';

  @override
  String get stream_stats_info =>
      'ভিডিঅ’ৰ ওপৰত আকাৰ, কোডেক, গতি আৰু হেৰোৱা ফ্ৰেম';

  @override
  String stats_ahead(int seconds) {
    return '$seconds ছে আগতীয়া';
  }

  @override
  String stats_dropped(int count) {
    return '$count টা হেৰাল';
  }

  @override
  String get mobile_data_quality => 'ম’বাইল ডাটাত সৰ্বোচ্চ মান';

  @override
  String get mobile_data_as_given => 'উৎসই দিয়া মতে';

  @override
  String get frame_back => 'আগৰ ফ্ৰেম';

  @override
  String get frame_forward => 'পিছৰ ফ্ৰেম';

  @override
  String get skip_mark_start => 'ইয়াত আৰম্ভ';

  @override
  String get skip_mark_end => 'ইয়াত শেষ';

  @override
  String skip_mark_at(String time) {
    return 'ছবি $timeত';
  }

  @override
  String get skip_left_after => 'এণ্ডিঙৰ পিছত থকা ভিডিঅ’';

  @override
  String get frame => 'ফ্ৰেম';

  @override
  String get unread_only => 'কেৱল নপঢ়া';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আপডেটৰ পৰা $countটা আঁতৰোৱা হ’ল',
      one: 'আপডেটৰ পৰা আঁতৰোৱা হ’ল',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'এতিয়াও পৰীক্ষা কৰা হোৱা নাই';

  @override
  String get checked_just_now => 'এইমাত্ৰ পৰীক্ষা কৰা হ’ল';

  @override
  String checked_when(String when) {
    return 'পৰীক্ষা: $when';
  }

  @override
  String get checked_yesterday => 'কালি পৰীক্ষা কৰা হ’ল';

  @override
  String n_failed(int count) {
    return '$countটা বিফল';
  }

  @override
  String get check_now => 'এতিয়া পৰীক্ষা কৰক';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'খণ্ডৰ',
      'other': 'অধ্যায়ৰ',
    });
    return 'নতুন $_temp0 জাননী লওক';
  }

  @override
  String get install_the_source => 'উৎসটো ইনষ্টল কৰক';

  @override
  String get change_source => 'উৎস সলনি কৰক';

  @override
  String get source_not_installed => 'উৎসটো ইনষ্টল কৰা নাই';

  @override
  String get show_original => 'মূল দেখুৱাওক';

  @override
  String shown_of_all(int shown, int count) {
    return '$countৰ ভিতৰত $shown';
  }

  @override
  String get description_not_loaded => 'বিৱৰণ ল’ড কৰিব পৰা নগ’ল';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা উৎস পুনৰ চেষ্টা কৰক',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source ইনষ্টল কৰা নাই';
  }

  @override
  String get no_downloads_hint =>
      'অফলাইনত পঢ়িবলৈ বা চাবলৈ ডাউনলোড কৰা বস্তু ইয়াত দেখা যায়।';

  @override
  String get delete_watched_downloads => 'চোৱা খিনি মচক';

  @override
  String get delete_read_only_downloads => 'পঢ়া খিনি মচক';

  @override
  String done_of_total(String done, String total) {
    return '$totalৰ $done';
  }

  @override
  String per_second(String size) {
    return '$size/ছে';
  }

  @override
  String get not_set_up => 'ছেট কৰা নাই';

  @override
  String get not_synced_yet => 'এতিয়াও ছিংক হোৱা নাই';

  @override
  String synced_with(String time, String host) {
    return '$time, $hostৰ সৈতে';
  }

  @override
  String n_left(int count) {
    return '$countটা বাকী';
  }

  @override
  String n_today(int count) {
    return 'আজি $countটা';
  }

  @override
  String get titles_tile => 'শিৰোনাম';

  @override
  String get remove_from_continue => 'অব্যাহত ৰাখকৰ পৰা আঁতৰাওক';

  @override
  String get removed_from_continue => 'অব্যাহত ৰাখকৰ পৰা আঁতৰোৱা হ’ল';

  @override
  String get title_page => 'শিৰোনাম পৃষ্ঠা';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটা শিৰোনাম আঁতৰাওক',
      one: '$countটা শিৰোনাম আঁতৰাওক',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'সকলো $kind উৎসত সন্ধান কৰক';
  }

  @override
  String get search_extensions => 'এক্সটেনচন বিচাৰক';

  @override
  String get reset_filters => 'ফিল্টাৰ ৰিছেট কৰক';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count পৃষ্ঠা বাকী',
      one: '$count পৃষ্ঠা বাকী',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'দ্বিভাষিক';

  @override
  String get speech_rules_none => 'এতিয়ালৈকে কোনো নিয়ম নাই';

  @override
  String get not_on_this_device => 'এই ডিভাইচত নাই';

  @override
  String folder_not_set_up_advice(String folder) {
    return '“$folder” ফ\'ল্ডাৰটো ইয়াত ছেট কৰা হোৱা নাই। ই থকা ফ\'ল্ডাৰটো যোগ কৰক, তেতিয়া খুলিব।';
  }

  @override
  String get cannot_open_title => 'খুলিব নোৱাৰি';

  @override
  String get book_cannot_open_title => 'এই কিতাপখন খুলিব নোৱাৰি';

  @override
  String get book_tab_look => 'ৰূপ';

  @override
  String get book_tab_words => 'শব্দ';

  @override
  String get book_by_day => 'দিনত';

  @override
  String get book_at_night => 'ৰাতি';

  @override
  String get book_all_books => 'সকলো কিতাপ';

  @override
  String get book_this_book => 'এই কিতাপ';

  @override
  String get book_own_look => 'এই কিতাপৰ নিজা ৰূপ আছে';

  @override
  String get book_use_all_books => 'সকলো কিতাপৰ ৰূপ ব্যৱহাৰ কৰক';

  @override
  String get book_font_add => 'ফণ্ট যোগ কৰক';

  @override
  String get book_font_not_one => 'সেই ফাইলটো ফণ্ট নহয়';

  @override
  String get book_font_remove_msg =>
      'এপৰ পৰা এই ফণ্টটো আঁতৰাবনে? মূল ফাইলটো থাকিব।';

  @override
  String get book_is_finished => 'পঢ়ি শেষ';

  @override
  String get books_finished => 'পঢ়ি শেষ কৰা কিতাপ';

  @override
  String get book_mark_finished => 'শেষ বুলি চিহ্নিত কৰক';

  @override
  String get book_mark_not_finished => 'শেষ নোহোৱা বুলি চিহ্নিত কৰক';

  @override
  String get book_marked_finished => 'শেষ বুলি চিহ্নিত কৰা হ\'ল';

  @override
  String get book_marked_not_finished => 'শেষ নোহোৱা বুলি চিহ্নিত কৰা হ\'ল';

  @override
  String get book_search_again => 'আকৌ বিচাৰক';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count টা অধ্যায় ডাউনল\'ড কৰা নাই',
      one: '$count টা অধ্যায় ডাউনল\'ড কৰা নাই',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count টা অধ্যায় লোড নহ\'ল',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'কিতাপো';

  @override
  String get books_wifi_only => 'কিতাপ কেৱল Wi-Fiত';

  @override
  String get books_too_summary => 'আপোনাৰ স্থানীয় কিতাপৰ ফাইল (EPUB আৰু পাঠ)';

  @override
  String books_in_storage(int count, String size) {
    return '$countটা ফাইল · $size; আন ডিভাইচে খুলিলেহে আনে';
  }

  @override
  String get books_title => 'সংৰক্ষণত থকা কিতাপ';

  @override
  String get books_none => 'আপোনাৰ সংৰক্ষণত কোনো কিতাপ নাই';

  @override
  String books_fetch_all(int count) {
    return 'সকলো আনক ($count)';
  }

  @override
  String get books_fetch => 'আনক';

  @override
  String books_fetching(int done, int total) {
    return '$totalৰ ভিতৰত $done অনা হৈছে';
  }

  @override
  String get books_remove => 'সংৰক্ষণৰ পৰা আঁতৰাওক';

  @override
  String get books_remove_message =>
      'ই আপোনাৰ সংৰক্ষণৰ পৰা আঁতৰোৱা হ\'ব। ডিভাইচৰ ফাইলবোৰ থাকিব।';

  @override
  String get books_keep_title => 'সংৰক্ষণতো আছে';

  @override
  String books_keep_message(String name) {
    return '“$name” আপোনাৰ সংৰক্ষণত থাকিব। তাৰ পৰাও আঁতৰাবনে?';
  }

  @override
  String get books_keep => 'তাতেই ৰাখক';

  @override
  String get books_not_in_library => 'আপোনাৰ লাইব্ৰেৰীত নাই';

  @override
  String get book_in_storage_badge => 'সংৰক্ষণত আছে';

  @override
  String get book_in_storage => 'এই ডিভাইচত নাই। খুলিলে সংৰক্ষণৰ পৰা অনা হ\'ব।';

  @override
  String get drive_summary => 'Google-ৰে চাইন ইন কৰক';

  @override
  String get drive_sign_in_again => 'আকৌ চাইন ইন কৰক';

  @override
  String get drive_signed_out =>
      'Google-এ এই চাইন-ইন আৰু গ্ৰহণ নকৰে। আকৌ চাইন ইন কৰক।';

  @override
  String get drive_busy => 'Google-এ লাহে কৰিবলৈ কৈছে। অলপ পিছত চেষ্টা কৰক।';

  @override
  String get drive_not_signed_in => 'চাইন-ইন সম্পূৰ্ণ নহ\'ল';

  @override
  String get drive_waiting => 'ব্ৰাউজাৰত চাইন-ইন শেষ কৰি উভতি আহক।';

  @override
  String get drive_done_page => 'চাইন ইন হ\'ল। এই পৃষ্ঠা বন্ধ কৰিব পাৰে।';

  @override
  String place_on_device(String place, String device) {
    return 'আপোনাৰ $deviceত $place';
  }

  @override
  String place_on_other(String place) {
    return 'আপোনাৰ আনটো ডিভাইচত $place';
  }

  @override
  String get place_go => 'তালৈ যাওক';

  @override
  String place_back(String place) {
    return '$placeলৈ উভতক';
  }

  @override
  String books_count(int count, String size) {
    return '$countটা ফাইল · $size';
  }

  @override
  String get book_dictionary_ja => 'জাপানীৰ অভিধান';

  @override
  String get dictionary_other_languages => 'অন্যান্য';

  @override
  String dictionary_own_about(String size) {
    return 'আপোনাৰ নিজৰ · অফলাইন · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'আপোনাৰ নিজৰ · শব্দ কিমান প্ৰচলিত · $size';
  }

  @override
  String get dictionary_add => 'অভিধান যোগ কৰক';

  @override
  String get dictionary_add_about => 'এটা Yomitan ফাইল (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'যোগ কৰা হৈছে… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name যোগ কৰা হ’ল';
  }

  @override
  String dictionary_removed(String name) {
    return '$name আঁতৰোৱা হ’ল';
  }

  @override
  String get dictionary_not_zip => 'সেইটো .zip ফাইল নহয়।';

  @override
  String get dictionary_no_index =>
      'Yomitan অভিধান নহয়: ইয়াত index.json নাই।';

  @override
  String get dictionary_format => 'এই Yomitan ফৰ্মেট সমৰ্থিত নহয়।';

  @override
  String get dictionary_empty => 'এই অভিধানত কোনো শব্দ বা কম্পাঙ্ক নাই।';

  @override
  String get dictionary_broken => 'ফাইলটো ক্ষতিগ্ৰস্ত।';

  @override
  String get dictionary_not_added => 'অভিধানখন যোগ কৰিব পৰা নগ’ল।';

  @override
  String get dictionary_anki_deck => 'Anki ডেক';

  @override
  String get dictionary_ranks => 'শব্দ এটা কিমান প্ৰচলিত';

  @override
  String lookup_top_words(String count) {
    return 'শীৰ্ষ $count';
  }

  @override
  String get dictionary_look_up => 'এটা শব্দ বিচাৰক';

  @override
  String get dictionary_recent => 'শেহতীয়াকৈ বিচৰা';

  @override
  String get dictionary_recent_none => 'আপুনি বিচৰা শব্দবোৰ ইয়াত দেখা যাব';

  @override
  String get dictionary_cleared => 'তালিকা খালী কৰা হ’ল';

  @override
  String get download_limits => 'সীমা';

  @override
  String get download_room => 'ডাউনল’ডৰ বাবে ঠাই';

  @override
  String get download_room_desc => 'আগতীয়া আৰু নিজে হোৱা ডাউনল’ড ইয়াত ৰয়';

  @override
  String get download_hours_only => 'কেৱল নিৰ্দিষ্ট সময়ত';

  @override
  String get download_hours_only_desc =>
      'নিজে শাৰীত লগাবোৰে সেই সময়লৈ ৰয়; আপুনি আৰম্ভ কৰাটো লগে লগে চলে';

  @override
  String get download_hours_from => 'পৰা';

  @override
  String get download_hours_to => 'লৈ';

  @override
  String get waiting_for_room => 'ঠাইলৈ অপেক্ষা';

  @override
  String waiting_until(String time) {
    return '$time লৈ অপেক্ষা';
  }

  @override
  String get download_room_full => 'ডাউনল’ড সীমাত আছে';

  @override
  String download_room_full_ask(String size) {
    return 'এইবোৰে $size বা অধিক লৈছে। তথাপি ডাউনল’ড কৰিবনে?';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'ডাউনল’ড $size পালেগৈ। ঠাইলৈ অপেক্ষাত: $count।';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'নিজে শাৰীত লগাবোৰ $fromৰ পৰা $toলৈ আৰম্ভ হয়। অপেক্ষাত: $count।';
  }

  @override
  String get download_room_raise => 'সীমা বঢ়াওক';

  @override
  String get download_now => 'এতিয়াই ডাউনল’ড কৰক';

  @override
  String get tracker_volumes => 'খণ্ড';

  @override
  String get bangumi_token => 'এক্সেছ ট’কেন';

  @override
  String get bangumi_token_how =>
      'Bangumiৰ পৃষ্ঠাত এটা এক্সেছ ট’কেন বনাই কপি কৰি ইয়াত পেষ্ট কৰক। ই সৰ্বাধিক এবছৰ চলে।';

  @override
  String get bangumi_token_open => 'Bangumiৰ ট’কেন পৃষ্ঠা খোলক';

  @override
  String get bangumi_token_refused => 'Bangumiয়ে এই ট’কেন গ্ৰহণ নকৰিলে';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bangumi ট’কেনৰ ম্যাদ শেষ হ’বলৈ বাকী দিন: $days',
      zero: 'আপোনাৰ Bangumi ট’কেনৰ ম্যাদ আজি শেষ হ’ব',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'নতুন ট’কেন';

  @override
  String tracker_dropped_at(int number) {
    return '$numberত এৰা হ’ল';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'খণ্ড $number গণা হ’ল';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'অধ্যায় $number গণা হ’ল';
  }

  @override
  String get tracker_nothing_to_count => 'শেষলৈ গণা হৈ গৈছে';

  @override
  String get danmaku_find => 'ডানমাকু বিচাৰক';

  @override
  String get danmaku_other_sites => 'অন্য ছাইট';

  @override
  String danmaku_comments_count(String count) {
    return '$countটা মন্তব্য';
  }

  @override
  String get danmaku_from_source => 'উৎসৰ পৰা';

  @override
  String get danmaku_from_other_sites => 'অন্য ছাইটৰ ডানমাকু';

  @override
  String get danmaku_searching => 'বিচাৰি থকা হৈছে';

  @override
  String get danmaku_not_there => 'তাত নাই';

  @override
  String get danmaku_choose => 'বাছনি কৰক';

  @override
  String get danmaku_use_it => 'ব্যৱহাৰ কৰক';

  @override
  String danmaku_no_answer(String site) {
    return '$site-এ উত্তৰ নিদিলে';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'ই $theirs দীঘল, এই ভিডিঅ\' $ours';
  }

  @override
  String get danmaku_unsure_season => 'নিশ্চিত নহয়: অন্য ছিজন হ\'ব পাৰে';

  @override
  String danmaku_unsure_name(String name) {
    return 'নিশ্চিত নহয়: $name নামেৰে পোৱা গৈছে';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show আছে, কিন্তু এই খণ্ড নাই';
  }

  @override
  String danmaku_video_length(String length) {
    return 'এই ভিডিঅ’ $length দীঘল';
  }

  @override
  String get danmaku_choose_show => 'অনুষ্ঠান বাছক';

  @override
  String get danmaku_choose_episode => 'খণ্ড বাছক';

  @override
  String get danmaku_choice_stays =>
      'আপোনাৰ পচন্দ এই অনুষ্ঠানৰ বাবে থাকিব, পিছৰ খণ্ডবোৰ নিজে নিজে আহিব।';

  @override
  String get danmaku_search_again => 'আকৌ নিজে বিচাৰক';

  @override
  String next_in(int seconds) {
    return '$seconds ছেকেণ্ডত পৰৱৰ্তী';
  }
}
