// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get library => 'लाइब्रेरी';

  @override
  String get updates => 'अपडेट';

  @override
  String get history => 'इतिहास';

  @override
  String get browse => 'ब्राउज़';

  @override
  String get more => 'अधिक';

  @override
  String get show_more => 'और दिखाएँ';

  @override
  String get show_less => 'कम दिखाएँ';

  @override
  String get open_random_entry => 'कोई भी शीर्षक खोलें';

  @override
  String get import => 'इंपोर्ट करें';

  @override
  String get open_video_files => 'वीडियो फ़ाइलें खोलें';

  @override
  String get filter => 'फ़िल्टर';

  @override
  String get ignore_filters => 'फ़िल्टर नजरअंदाज करें';

  @override
  String get downloaded => 'डाउनलोड किया गया';

  @override
  String get unread => 'अपठित';

  @override
  String get unwatched => 'अनदेखा';

  @override
  String get started => 'शुरू किया';

  @override
  String get bookmarked => 'बुकमार्क किया';

  @override
  String get sort => 'छाँटें';

  @override
  String get alphabetically => 'वर्णानुक्रम';

  @override
  String get last_read => 'आखिरी बार पढ़ा';

  @override
  String get last_watched => 'अंतिम बार देखा गया';

  @override
  String get last_update_check => 'आखिरी अपडेट जांच';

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
          'आप लाइब्रेरी से इस शीर्षक के सभी $count $entryTypePlural हटा रहे हैं।',
      one: 'आप लाइब्रेरी से इस शीर्षक का एकमात्र $entryType हटा रहे हैं।',
    );
    return '$_temp0\nइससे यह शीर्षक भी आपकी लाइब्रेरी से हट जाएगा।\n\nध्यान दें: फ़ाइलें खुद नहीं हटाई जाएँगी।';
  }

  @override
  String get chapter => 'अध्याय';

  @override
  String get episode => 'एपिसोड';

  @override
  String get unread_count => 'अपठित गिनती';

  @override
  String get unwatched_count => 'अनदेखी गिनती';

  @override
  String get latest_chapter => 'नवीनतम अध्याय';

  @override
  String get latest_episode => 'नवीनतम एपिसोड';

  @override
  String get date_added => 'जोड़ने की तारीख';

  @override
  String get display => 'प्रदर्शन';

  @override
  String get display_mode => 'प्रदर्शन मोड';

  @override
  String get compact_grid => 'संक्षिप्त ग्रिड';

  @override
  String get compression_level => 'संपीड़न स्तर';

  @override
  String compression_info(Object level) {
    return 'संपीड़न जितना अधिक होगा, बैकअप फ़ाइल उतनी ही कम जगह लेगी, लेकिन यह अधिक CPU का उपयोग करेगी। डिफ़ॉल्ट: $level';
  }

  @override
  String get comfortable_grid => 'आरामदायक ग्रिड';

  @override
  String get cover_only_grid => 'केवल कवर ग्रिड';

  @override
  String get list => 'सूची';

  @override
  String get badges => 'बैज';

  @override
  String get downloaded_chapters => 'डाउनलोड किए गए अध्याय';

  @override
  String get downloaded_episodes => 'डाउनलोड किए गए एपिसोड';

  @override
  String get language => 'भाषा';

  @override
  String get tabs => 'टैब';

  @override
  String get show_category_tabs => 'श्रेणी टैब दिखाएँ';

  @override
  String get show_numbers_of_items => 'आइटम की संख्या दिखाएँ';

  @override
  String get other => 'अन्य';

  @override
  String get show_continue_reading_buttons => 'पढ़ना जारी रखें बटन दिखाएँ';

  @override
  String get show_continue_watching_buttons => 'देखना जारी रखें बटन दिखाएँ';

  @override
  String get empty_library => 'खाली लाइब्रेरी';

  @override
  String get search => 'खोजें';

  @override
  String get no_recent_updates => 'कोई हालिया अपडेट नहीं';

  @override
  String get remove_everything => 'सब कुछ हटाएँ';

  @override
  String get read_again => 'फिर से पढ़ें';

  @override
  String get watch_again => 'फिर से देखें';

  @override
  String remove_history_msg(String tab) {
    return '$tab टैब का इतिहास हटाएँ? बाकी टैब का इतिहास बना रहेगा।';
  }

  @override
  String remove_updates_msg(String tab) {
    return '$tab टैब के अपडेट हटाएँ? बाकी टैब के अपडेट बने रहेंगे।';
  }

  @override
  String get ok => 'ठीक है';

  @override
  String get done => 'हो गया';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get last_used => 'आखिरी बार उपयोग';

  @override
  String get pinned => 'पिन किया गया';

  @override
  String get sources => 'स्रोत';

  @override
  String get install => 'इंस्टॉल करें';

  @override
  String get update => 'अपडेट करें';

  @override
  String update_named(String name) {
    return '$name अपडेट करें';
  }

  @override
  String get latest => 'नवीनतम';

  @override
  String get extensions => 'एक्सटेंशन';

  @override
  String get no_extension_repositories =>
      'अभी कोई एक्सटेंशन रिपॉज़िटरी नहीं है';

  @override
  String get add_repository => 'रिपॉज़िटरी जोड़ें';

  @override
  String get no_extensions_listed => 'दिखाने के लिए कोई एक्सटेंशन नहीं';

  @override
  String get manage_repositories => 'रिपॉज़िटरी';

  @override
  String get migrate => 'स्रोत बदलें';

  @override
  String get mass_migration_title => 'सभी का स्रोत बदलें';

  @override
  String get mass_migration_leave_title => 'स्रोत बदलना रोकें?';

  @override
  String get mass_migration_leave_msg =>
      'जिन शीर्षकों का स्रोत बदल चुका है वे वैसे ही रहेंगे; बाकी जैसे हैं वैसे रहेंगे।';

  @override
  String get mass_migration_preview_items => 'शीर्षक चुनें';

  @override
  String get mass_migration_destination_source => 'नया स्रोत';

  @override
  String get mass_migration_no_library_items =>
      'आपकी लाइब्रेरी में कोई शीर्षक नहीं';

  @override
  String get mass_migration_no_destination_sources =>
      'कोई और स्रोत इंस्टॉल नहीं है।';

  @override
  String get mass_migration_installed => 'इंस्टॉल है';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक',
      one: '$count शीर्षक',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'नया स्रोत चुनें';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source · $language में मिलान खोजा जा रहा है';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'शीर्षक $current / $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'अब तक मिलान हुआ: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'कोई मिलान नहीं: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '$source के लिए मिलान की समीक्षा करें';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'मिले मिलान: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'कोई मिलान नहीं: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'बदलने के लिए चुने: $count';
  }

  @override
  String get mass_migration_finish_review => 'समीक्षा पूरी करें';

  @override
  String mass_migration_migrate_selected(int count) {
    return '$count का स्रोत बदलें';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '$source पर बदला जा रहा है';
  }

  @override
  String get mass_migration_no_items_selected => 'कोई शीर्षक नहीं चुना गया।';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'शीर्षक बदला जा रहा है $current / $total';
  }

  @override
  String get mass_migration_complete => 'स्रोत बदल गए';

  @override
  String get mass_migration_complete_success_message =>
      'चुने गए सभी शीर्षकों को नया स्रोत मिल गया।';

  @override
  String get mass_migration_complete_partial_message =>
      'हो गया, पर कुछ शीर्षक अभी देखने बाकी हैं।';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'संसाधित';

  @override
  String get mass_migration_matched => 'मिल गया';

  @override
  String get mass_migration_migrated => 'बदले गए';

  @override
  String get mass_migration_skipped => 'छोड़ दिया';

  @override
  String get mass_migration_failed => 'विफल';

  @override
  String get mass_migration_failed_items => 'विफल शीर्षक';

  @override
  String get mass_migration_exit => 'हो गया';

  @override
  String get mass_migration_no_destination_match =>
      'कोई गंतव्य मिलान नहीं मिला';

  @override
  String get mass_migration_no_destination_chapters =>
      'नए स्रोत में कोई अध्याय नहीं है, इसलिए इस शीर्षक का स्रोत नहीं बदला जा सकता।';

  @override
  String get mass_migration_no_destination_episodes =>
      'नए स्रोत में कोई एपिसोड नहीं है, इसलिए इस शीर्षक का स्रोत नहीं बदला जा सकता।';

  @override
  String mass_migration_query(Object query) {
    return 'क्वेरी: $query';
  }

  @override
  String get mass_migration_skip => 'छोड़ें';

  @override
  String get mass_migration_loading => 'लोड हो रहा है...';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get mass_migration_choose_another_result => 'दूसरा परिणाम चुनें';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'और $count अधिक...';
  }

  @override
  String get mass_migration_unknown_title => 'अज्ञात शीर्षक';

  @override
  String get mass_migration_unknown_match => 'अज्ञात मिलान';

  @override
  String get mass_migration_unknown_source => 'अज्ञात स्रोत';

  @override
  String get migrate_confirm => 'स्रोत बदलें?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters।';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, नवीनतम $date।';
  }

  @override
  String migrate_yours(int count) {
    return 'आपके पास: $count।';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'आपके पास: $count, $place तक पढ़ा।';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्रोत बदलने पर पुराने शीर्षकों के डाउनलोड हट जाते हैं।',
      one: 'स्रोत बदलने पर पुराने शीर्षक के डाउनलोड हट जाते हैं।',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'वहाँ सूची में न होने वाले $chapters के बुकमार्क, हाइलाइट और नोट खो जाएँगे।';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'एपिसोड $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'अध्याय $first–$last';
  }

  @override
  String get clean_database => 'डेटाबेस साफ़ करें';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x प्रविष्टियाँ',
      one: '$x प्रविष्टि',
    );
    return 'डेटाबेस साफ़ हो गया! $_temp0 हटाई गईं';
  }

  @override
  String get clean_database_desc =>
      'जो शीर्षक लाइब्रेरी में नहीं हैं, उन्हें उनके इतिहास सहित हटाता है। लोकल फ़ाइलें बनी रहती हैं।';

  @override
  String get incognito_mode => 'गुप्त मोड';

  @override
  String get incognito_mode_description => 'पढ़ने का इतिहास रोकता है';

  @override
  String mode_turned_off(String mode) {
    return '“$mode” बंद किया गया';
  }

  @override
  String get downloaded_only => 'केवल डाउनलोड किए गए';

  @override
  String get downloaded_only_description =>
      'लाइब्रेरी में केवल डाउनलोड किए शीर्षक दिखाएँ';

  @override
  String get download_queue => 'डाउनलोड कतार';

  @override
  String get categories => 'श्रेणियाँ';

  @override
  String get statistics => 'सांख्यिकी';

  @override
  String get stats_days => 'दिन';

  @override
  String get stats_week => 'सप्ताह';

  @override
  String get stats_month => 'महीना';

  @override
  String get stats_year => 'साल';

  @override
  String get stats_this_week => 'इस सप्ताह';

  @override
  String get stats_week_figure => 'इस सप्ताह';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'इस महीने';

  @override
  String get stats_this_year => 'इस साल';

  @override
  String get stats_in_a_row => 'लगातार';

  @override
  String get stats_words_saved => 'सहेजे गए शब्द';

  @override
  String get stats_minutes_a_day => 'प्रति दिन मिनट';

  @override
  String get stats_hours_a_month => 'प्रति महीना घंटे';

  @override
  String stats_counted_since(String date) {
    return '$date से गिना गया। उससे पहले का कुछ पता नहीं।';
  }

  @override
  String get stats_nothing => 'कुछ पढ़ा या देखा नहीं';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString अक्षर',
      one: '$countString अक्षर',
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
      other: '$countString शब्द',
      one: '$countString शब्द',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'ऑडियोबुक';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get about => 'के बारे में';

  @override
  String get open_source_licenses => 'ओपन सोर्स लाइसेंस';

  @override
  String get open_source_licenses_subtitle =>
      'वे पैकेज जिनसे Tabiyomi बना है, और उनके लाइसेंस';

  @override
  String get open_source_licenses_empty =>
      'कोई लाइसेंस जानकारी उपलब्ध नहीं है।';

  @override
  String get help => 'मदद';

  @override
  String get no_downloads => 'कोई डाउनलोड नहीं';

  @override
  String get edit_categories => 'श्रेणियाँ संपादित करें';

  @override
  String get add => 'जोड़ें';

  @override
  String get add_category => 'श्रेणी जोड़ें';

  @override
  String get update_these_titles => 'इन शीर्षकों को अपडेट करें';

  @override
  String get show_in_the_library => 'लाइब्रेरी में दिखाएँ';

  @override
  String get all_categories => 'सभी श्रेणियाँ';

  @override
  String get all_categories_hint => 'क्रम बदलें, जोड़ें, हटाएँ';

  @override
  String category_hidden(String name) {
    return '“$name” छिपाई गई';
  }

  @override
  String get name => 'नाम';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'यूआरएल';

  @override
  String get add_category_error_exist => 'इस नाम की श्रेणी पहले से मौजूद है!';

  @override
  String get delete_category => 'श्रेणी हटाएँ';

  @override
  String delete_category_msg(Object name) {
    return 'क्या आप श्रेणी $name को हटाना चाहते हैं?';
  }

  @override
  String get rename_category => 'श्रेणी का नाम बदलें';

  @override
  String get general => 'सामान्य';

  @override
  String get app_language => 'ऐप की भाषा';

  @override
  String get default_subtitle_language => 'डिफ़ॉल्ट उपशीर्षक भाषा';

  @override
  String get appearance => 'दिखावट';

  @override
  String get theme => 'थीम';

  @override
  String get dark_mode => 'डार्क मोड';

  @override
  String get follow_system_theme => 'डिवाइस के अनुसार';

  @override
  String get on => 'चालू';

  @override
  String get off => 'बंद';

  @override
  String get pure_black_dark_mode => 'गहरा काला';

  @override
  String get tint_surfaces_with_palette => 'बैकग्राउंड पर रंगत';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'सिर्फ़ बटन ही नहीं, बैकग्राउंड, कार्ड और बार भी रंगे जाते हैं';

  @override
  String get timestamp => 'तारीखें';

  @override
  String get relative_timestamp => 'सापेक्ष तारीखें';

  @override
  String get relative_timestamp_short => 'संक्षिप्त (आज, कल)';

  @override
  String get relative_timestamp_long => 'लंबा (3 दिन पहले)';

  @override
  String get date_format => 'तारीख प्रारूप';

  @override
  String get reader => 'रीडर';

  @override
  String get refresh => 'ताज़ा करें';

  @override
  String get reader_subtitle => 'डिस्प्ले, पेज, कंट्रोल, अध्याय';

  @override
  String get reading_mode_vertical => 'लंबवत';

  @override
  String get reading_mode_left_to_right => 'बाएँ से दाएँ';

  @override
  String get reading_mode_right_to_left => 'दाएँ से बाएँ';

  @override
  String get reading_mode_vertical_continuous => 'लंबवत निरंतर';

  @override
  String get reading_mode_webtoon => 'वेबटून';

  @override
  String get double_tap_animation_speed => 'डबल टैप एनिमेशन गति';

  @override
  String get double_tap => 'दो बार टैप';

  @override
  String get zoom => 'ज़ूम';

  @override
  String get panel_by_panel => 'पैनल दर पैनल';

  @override
  String get sharpen_pages => 'धुंधले पन्ने साफ़ करें';

  @override
  String get normal => 'सामान्य';

  @override
  String get fast => 'तेज़';

  @override
  String get no_animation => 'कोई एनिमेशन नहीं';

  @override
  String get animate_page_transitions => 'पेज ट्रांज़िशन को एनिमेट करें';

  @override
  String get crop_borders => 'किनारों को काटें';

  @override
  String get downloads => 'डाउनलोड';

  @override
  String get download_location => 'डाउनलोड स्थान';

  @override
  String get custom_location => 'कस्टम स्थान';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'मेरे iPad पर',
      'other': 'मेरे iPhone पर',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'सिर्फ़ Wi-Fi पर';

  @override
  String get save_as_cbz_archive => 'सीबीजेड आर्काइव के रूप में सहेजें';

  @override
  String get delete_download_after_reading =>
      'पढ़ने या देखने के बाद डाउनलोड हटाएँ';

  @override
  String get delete_after_reading_slot => 'कौन-सा अध्याय या एपिसोड हटाएँ';

  @override
  String get delete_after_reading_last => 'अभी पढ़ा या देखा हुआ';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n अध्याय या एपिसोड पीछे वाला',
      one: '$n अध्याय या एपिसोड पीछे वाला',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'कुछ पूरे हो चुके अध्याय या एपिसोड रखने से आप उन पर ऑफ़लाइन लौट सकते हैं।';

  @override
  String get delete_bookmarked_after_reading =>
      'बुकमार्क किए गए अध्याय और एपिसोड भी हटाएँ';

  @override
  String get auto_download => 'स्वतः डाउनलोड';

  @override
  String get download_new_chapters => 'नए अध्याय डाउनलोड करें';

  @override
  String get download_new_chapters_subtitle =>
      'लाइब्रेरी अपडेट के बाद, लाइब्रेरी में मौजूद सीरीज़ के नए अपठित अध्याय डाउनलोड कतार में जोड़ें';

  @override
  String get download_new_chapters_included => 'केवल ये श्रेणियाँ';

  @override
  String get download_new_chapters_excluded => 'ये श्रेणियाँ छोड़कर';

  @override
  String get download_new_chapters_all_categories => 'सभी श्रेणियाँ';

  @override
  String get download_ahead => 'पढ़ते समय आगे से डाउनलोड करें';

  @override
  String get download_ahead_subtitle =>
      'लाइब्रेरी की सीरीज़ का डाउनलोड किया गया अध्याय पढ़ते समय, अगले अपठित अध्याय डाउनलोड करें।';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'अगले $n अध्याय',
      one: 'अगला $n अध्याय',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'देखते समय आगे के डाउनलोड करें';

  @override
  String get download_ahead_watching_subtitle =>
      'लाइब्रेरी की किसी सीरीज़ का डाउनलोड किया हुआ एपिसोड देखते समय अगले अनदेखे एपिसोड डाउनलोड करें।';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'अगले $n एपिसोड',
      one: 'अगला $n एपिसोड',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'समवर्ती डाउनलोड';

  @override
  String get only_include_pinned_sources => 'केवल पिन किए गए स्रोत शामिल करें';

  @override
  String get nsfw_sources => 'NSFW (18+) स्रोत';

  @override
  String get nsfw_sources_show => 'स्रोत और एक्सटेंशन सूची में दिखाएँ';

  @override
  String get nsfw_sources_info =>
      'यह अनौपचारिक या संभावित रूप से गलत तरीके से चिह्नित एक्सटेंशन को ऐप के भीतर एनएसएफडब्ल्यू (18+) सामग्री को सामने लाने से नहीं रोकता';

  @override
  String get version => 'संस्करण';

  @override
  String get check_for_update => 'अपडेट के लिए जांचें';

  @override
  String get release_notes => 'रिलीज़ नोट्स';

  @override
  String get logs_on => 'लॉगिंग सक्षम करें';

  @override
  String get share_app_logs => 'ऐप लॉग साझा करें';

  @override
  String get no_app_logs => 'कोई logs.txt उपलब्ध नहीं!';

  @override
  String get failed => 'विफल!';

  @override
  String n_days_ago(Object days) {
    return '$days दिन पहले';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get a_week_ago => 'एक सप्ताह पहले';

  @override
  String get next_week => 'अगले सप्ताह';

  @override
  String get add_to_library => 'लाइब्रेरी में जोड़ें';

  @override
  String get completed => 'पूरा हुआ';

  @override
  String get ongoing => 'चल रहा है';

  @override
  String get on_hiatus => 'विराम पर';

  @override
  String get canceled => 'रद्द';

  @override
  String get publishing_finished => 'प्रकाशन समाप्त';

  @override
  String get unknown => 'अज्ञात';

  @override
  String get error => 'त्रुटि';

  @override
  String error_with_message(Object error) {
    return 'त्रुटि: $error';
  }

  @override
  String get no_pages_available => 'त्रुटि: कोई पेज उपलब्ध नहीं है';

  @override
  String get set_categories => 'श्रेणियाँ सेट करें';

  @override
  String get edit => 'संपादित करें';

  @override
  String get in_library => 'लाइब्रेरी में';

  @override
  String get filter_scanlator_groups => 'स्कैनलेटर समूहों को फ़िल्टर करें';

  @override
  String get reset => 'रीसेट';

  @override
  String get source_title => 'स्रोत शीर्षक';

  @override
  String get create_extension => 'एक्सटेंशन बनाएं';

  @override
  String get developer_mode => 'डेवलपर मोड';

  @override
  String get developer_mode_subtitle =>
      'एक्सटेंशन डेवलपर उपकरण दिखाएं (एक्सटेंशन बनाएं, कोड संपादित करें)';

  @override
  String get choose_extension_language => 'एक्सटेंशन की भाषा चुनें';

  @override
  String get lang => 'भाषा';

  @override
  String get base_url => 'बेस URL';

  @override
  String get api_url_optional => 'API URL (वैकल्पिक)';

  @override
  String get icon_url => 'आइकन URL';

  @override
  String get source_icon_url => 'स्रोत आइकन URL';

  @override
  String get notes => 'नोट्स';

  @override
  String get extension_name_example => 'उदा: myAnime';

  @override
  String get language_code_example => 'उदा: hi';

  @override
  String get base_url_example => 'उदा: https://example.com';

  @override
  String get api_url_example => 'उदा: https://api.example.com';

  @override
  String get extension_notes_example =>
      'उदा: इस एक्सटेंशन के लिए लॉगिन आवश्यक है';

  @override
  String get type => 'प्रकार';

  @override
  String get target => 'लक्ष्य';

  @override
  String get source_type_single => 'एकल';

  @override
  String get source_type_multi => 'बहु';

  @override
  String get source_type_torrent => 'टोरेंट';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader संकलित JS';

  @override
  String get source_created_successfully => 'स्रोत सफलतापूर्वक बनाया गया';

  @override
  String get source_updated_successfully => 'स्रोत अपडेट हो गया';

  @override
  String get source_already_exists => 'स्रोत पहले से मौजूद है';

  @override
  String get error_when_creating_source => 'स्रोत बनाते समय त्रुटि';

  @override
  String get error_when_updating_source => 'स्रोत अपडेट करते समय त्रुटि';

  @override
  String get cookies_deleted => 'कुकीज़ हटा दी गईं!';

  @override
  String get delete_all_cookies => 'सभी कुकीज़ हटाएं';

  @override
  String get chapter_number => 'अध्याय संख्या';

  @override
  String get episode_number => 'एपिसोड नंबर';

  @override
  String get share => 'साझा करें';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n अध्याय',
      one: '$n अध्याय',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय गायब',
      one: '$count अध्याय गायब',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'कोई विवरण नहीं';

  @override
  String get resume => 'जारी रखें';

  @override
  String get read => 'पढ़ें';

  @override
  String get watch => 'देखें';

  @override
  String get popular => 'लोकप्रिय';

  @override
  String get open_in_browser => 'ब्राउज़र में खोलें';

  @override
  String get clear_cookie => 'कुकी साफ़ करें';

  @override
  String get show_page_number => 'पेज नंबर दिखाएँ';

  @override
  String get from_library => 'लाइब्रेरी से';

  @override
  String get downloaded_chapter => 'डाउनलोड किया गया अध्याय';

  @override
  String get all_pages => 'सभी पेज';

  @override
  String page(Object page) {
    return 'पेज $page';
  }

  @override
  String get global_search => 'सभी स्रोतों में खोजें';

  @override
  String get color_blend_level => 'रंगत की तीव्रता';

  @override
  String get accent_from_covers => 'कवर से रंग';

  @override
  String get accent_from_covers_subtitle =>
      'शीर्षक के बटन और लिंक उसके कवर का रंग लेते हैं';

  @override
  String get own_color => 'अपना रंग';

  @override
  String get own_color_hue => 'रंगत';

  @override
  String get own_color_lightness => 'हल्कापन';

  @override
  String get own_color_hex => 'हेक्स कोड';

  @override
  String get own_color_hex_help => 'छह अक्षर, 0-9 और A-F।';

  @override
  String get own_color_use => 'रंग लगाएँ';

  @override
  String get app_icon => 'आइकन';

  @override
  String get app_icon_failed => 'आइकन बदला नहीं जा सका';

  @override
  String get color_persimmon => 'तेंदू नारंगी';

  @override
  String get color_pine => 'चीड़ हरा';

  @override
  String current(Object char) {
    return 'वर्तमान $char';
  }

  @override
  String finished(Object char) {
    return 'समाप्त $char';
  }

  @override
  String next(Object char) {
    return 'अगला $char';
  }

  @override
  String previous(Object char) {
    return 'पिछला $char';
  }

  @override
  String get no_result => 'कोई परिणाम नहीं';

  @override
  String settings_search_none(String query) {
    return '“$query” के लिए कोई सेटिंग नहीं मिली';
  }

  @override
  String get send => 'भेजें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get start_downloading => 'अब डाउनलोड शुरू करें';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String download_failed_for(String chapter, String reason) {
    return '$chapter डाउनलोड नहीं हो सका: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done डाउनलोड हुए, $failed विफल';
  }

  @override
  String get waiting_for_wifi => 'Wi-Fi का इंतज़ार';

  @override
  String get waiting_for_network => 'नेटवर्क का इंतज़ार';

  @override
  String get downloads_wait_for_network =>
      'कनेक्शन नहीं है। कनेक्शन लौटने पर डाउनलोड जारी होंगे।';

  @override
  String get download_no_video =>
      'स्रोत से डाउनलोड करने लायक कोई वीडियो नहीं मिला';

  @override
  String get download_source_timeout => 'स्रोत ने समय पर जवाब नहीं दिया';

  @override
  String get cancel_all_downloads => 'सभी डाउनलोड रद्द करें';

  @override
  String get cancel_all_downloads_msg =>
      'कतार के सभी डाउनलोड रद्द करें? अब तक सहेजा गया डेटा हट जाएगा।';

  @override
  String get clear_failed_downloads => 'विफल हटाएँ';

  @override
  String get clear_failed_downloads_msg => 'विफल डाउनलोड कतार से हटाएँ?';

  @override
  String update_check_failed(String reason) {
    return 'अपडेट की जाँच नहीं हो सकी: $reason';
  }

  @override
  String get retry_failed => 'विफल फिर आज़माएँ';

  @override
  String get backup_created => 'बैकअप बन गया';

  @override
  String backup_failed(String reason) {
    return 'बैकअप विफल: $reason';
  }

  @override
  String get backup_unrecognized =>
      'यह फ़ाइल ऐसा बैकअप नहीं है जिसे ऐप पुनर्स्थापित कर सके।';

  @override
  String restore_failed(String reason) {
    return 'पुनर्स्थापित नहीं हो सका: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'बैकअप पुनर्स्थापित हो गया, पर अभी सिंक नहीं हुआ: $reason\nअगला सिंक इसे भेज देगा।';
  }

  @override
  String get add_chapters => 'अध्याय जोड़ें';

  @override
  String get delete_chapters => 'लाइब्रेरी से हटाएँ?';

  @override
  String get local_chapters_files_stay =>
      'फ़ाइलें नहीं हटाई जाएँगी, इसलिए दोबारा स्कैन करने पर वे वापस आ सकती हैं।';

  @override
  String get default0 => 'डिफ़ॉल्ट';

  @override
  String get total_chapters => 'कुल अध्याय';

  @override
  String get total_episodes => 'कुल एपिसोड';

  @override
  String get import_files => 'फ़ाइलें';

  @override
  String get split_epub_chapters => 'अध्याय में विभाजित करें';

  @override
  String get split_epub_chapters_description =>
      'प्रत्येक EPUB अध्याय को एक अलग प्रविष्टि के रूप में इंपोर्ट करें';

  @override
  String get dont_split_epub_chapters => 'विभाजित न करें';

  @override
  String get nothing_read_recently => 'हाल ही में कुछ भी नहीं पढ़ा';

  @override
  String get nothing_watched_recently => 'हाल में कुछ नहीं देखा';

  @override
  String get status => 'स्थिति';

  @override
  String get not_started => 'शुरू नहीं हुआ';

  @override
  String get score => 'स्कोर';

  @override
  String get start_date => 'शुरू की तारीख';

  @override
  String get finish_date => 'समाप्ति की तारीख';

  @override
  String get reading => 'पढ़ रहा है';

  @override
  String get on_hold => 'रोक पर';

  @override
  String get dropped => 'छोड़ दिया';

  @override
  String get plan_to_read => 'पढ़ने की योजना';

  @override
  String get re_reading => 'पुनः पढ़ रहा है';

  @override
  String get chapters => 'अध्याय';

  @override
  String get add_tracker => 'ट्रैकर जोड़ें';

  @override
  String get one_tracker => '1 ट्रैकर';

  @override
  String n_tracker(Object n) {
    return '$n ट्रैकर';
  }

  @override
  String get tracking => 'ट्रैकिंग';

  @override
  String get syncing => 'सिंक';

  @override
  String get sync_starting => 'सिंक शुरू हो रहा है...';

  @override
  String get sync_finished => 'सिंक पूर्ण';

  @override
  String get sync_pair_anew => 'दोबारा पेयर करें';

  @override
  String get sync_unpaired => 'अब पेयर नहीं है';

  @override
  String get sync_away_help => 'दोनों को एक ही नेटवर्क या Tailscale पर रखें।';

  @override
  String get sync_away => 'होस्ट तक पहुँच नहीं';

  @override
  String get sync_with_this_device => 'इस डिवाइस के होस्ट के साथ';

  @override
  String sync_with_host(String server) {
    return '$server वाले होस्ट के साथ';
  }

  @override
  String get sync_never => 'अभी सिंक नहीं हुआ';

  @override
  String sync_last(String when) {
    return 'पिछला सिंक: $when';
  }

  @override
  String sync_synced_at(String time) {
    return '$time पर सिंक हुआ';
  }

  @override
  String get sync_failed => 'सिंक विफल';

  @override
  String get sync_restore_in_progress =>
      'सिंक छोड़ दिया गया — पुनर्स्थापना जारी है';

  @override
  String sync_progress_percent(Object percent) {
    return 'सिंक हो रहा है… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'सिंक हो रहा है…';

  @override
  String get sync_button_sync => 'अभी सिंक करें';

  @override
  String get sync_button_upload => 'केवल अपलोड करें';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'होस्ट इस $_temp0 की लाइब्रेरी ले लेता है';
  }

  @override
  String get sync_button_upload_info =>
      'इस डिवाइस का डेटा होस्ट पर मौजूद उन्हीं चीज़ों को बदल देगा। होस्ट से कुछ नहीं हटाया जाता।';

  @override
  String get sync_button_download => 'केवल डाउनलोड करें';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'इस $_temp0 को होस्ट से सब कुछ मिलता है';
  }

  @override
  String get sync_button_download_info =>
      'होस्ट से सब कुछ लाता है। इस डिवाइस से कुछ नहीं हटाया जाता।';

  @override
  String get sync_status_unauthorized => 'होस्ट से दोबारा पेयर करें।';

  @override
  String get sync_on => 'अपने आप सिंक करें';

  @override
  String get sync_auto => 'ऐप खुला रहने पर भी';

  @override
  String get sync_once => 'एक बार, एक दिशा में';

  @override
  String get sync_devices => 'डिवाइस';

  @override
  String get sync_when_info => 'ऐप खोलने, छोड़ने और लौटने पर';

  @override
  String get sync_auto_off => 'बंद';

  @override
  String get sync_auto_5_minutes => 'हर 5 मिनट';

  @override
  String get sync_auto_10_minutes => 'हर 10 मिनट';

  @override
  String get sync_auto_30_minutes => 'हर 30 मिनट';

  @override
  String get sync_auto_1_hour => 'हर 1 घंटे';

  @override
  String get sync_auto_3_hours => 'हर 3 घंटे';

  @override
  String get sync_auto_6_hours => 'हर 6 घंटे';

  @override
  String get sync_auto_12_hours => 'हर 12 घंटे';

  @override
  String get description => 'विवरण';

  @override
  String get reorder_navigation => 'नेविगेशन को अनुकूलित करें';

  @override
  String get reorder_navigation_description =>
      'अपनी आवश्यकताओं के अनुसार प्रत्येक नेविगेशन को पुनर्व्यवस्थित और टॉगल करें';

  @override
  String get nav_always_shown => 'हमेशा दिखता है';

  @override
  String get nav_not_shown => 'बार में नहीं है';

  @override
  String nav_shown_as(String name) {
    return 'बार में $name के रूप में';
  }

  @override
  String get nav_order_help =>
      'क्रम बदलने के लिए खींचें। जब सिर्फ़ एक हिस्सा चालू हो, तो लाइब्रेरी और गतिविधि उसी का नाम लेते हैं।';

  @override
  String get tab_bar => 'टैब बार';

  @override
  String get tab_bar_glass => 'काँच जैसा';

  @override
  String get tab_bar_plain => 'सादा';

  @override
  String get tab_bar_small => 'छोटा';

  @override
  String get show_updates_badge => 'नए अध्यायों के लिए बैज दिखाएँ';

  @override
  String get show_updates_badge_description =>
      'पिछली बार अपडेट खोलने के बाद मिले अध्यायों की गिनती करता है';

  @override
  String get full_screen_player => 'पूर्ण स्क्रीन का उपयोग करें';

  @override
  String episode_progress(Object n) {
    return '$n पर';
  }

  @override
  String n_episodes(int n) {
    return '$n एपिसोड';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एपिसोड गायब',
      one: '$count एपिसोड गायब',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'मंगा स्रोत';

  @override
  String get anime_sources => 'एनीमे स्रोत';

  @override
  String get novel_sources => 'उपन्यास स्रोत';

  @override
  String get anime_extensions => 'एनीमे एक्सटेंशन';

  @override
  String get manga_extensions => 'मंगा एक्सटेंशन';

  @override
  String get novel_extensions => 'उपन्यास एक्सटेंशन';

  @override
  String get extension_settings => 'एक्सटेंशन सेटिंग्स';

  @override
  String get anime => 'एनीमे';

  @override
  String get manga => 'मंगा';

  @override
  String get novel => 'उपन्यास';

  @override
  String get library_no_category_exist => 'आपके पास अभी कोई श्रेणी नहीं है';

  @override
  String get watching => 'देख रहा है';

  @override
  String get plan_to_watch => 'देखने की योजना';

  @override
  String get re_watching => 'पुनः देख रहा है';

  @override
  String get episodes => 'एपिसोड';

  @override
  String get download => 'डाउनलोड';

  @override
  String get upload => 'अपलोड';

  @override
  String get new_update_available => 'नया अपडेट उपलब्ध';

  @override
  String get searching_for_updates => 'अपडेट की खोज हो रही है...';

  @override
  String get no_new_updates_available => 'कोई नया अपडेट उपलब्ध नहीं';

  @override
  String get uninstall => 'हटाएँ';

  @override
  String uninstall_extension(Object ext) {
    return '$ext एक्सटेंशन हटाएँ?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'सभी $type खोजने के लिए दो बार टैप करें';
  }

  @override
  String get show_nav_double_tap_tooltip => 'डबल-टैप खोज संकेत दिखाएं';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'लाइब्रेरी टैब पर एक टूलटिप दिखाएँ, जो बताए कि दो बार टैप करने से वैश्विक खोज खुलती है';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" पहले से ही $source के माध्यम से आपकी लाइब्रेरी में है।';
  }

  @override
  String get add_anyway => 'फिर भी जोड़ें';

  @override
  String get extension_detail => 'एक्सटेंशन का विवरण';

  @override
  String get scale_type => 'स्केल प्रकार';

  @override
  String get scale_type_fit_screen => 'स्क्रीन पर फिट';

  @override
  String get scale_type_stretch => 'भरें';

  @override
  String get scale_type_fit_width => 'चौड़ाई पर फिट';

  @override
  String get scale_type_fit_height => 'ऊँचाई पर फिट';

  @override
  String get scale_type_original_size => 'मूल आकार';

  @override
  String get page_preload_amount => 'पहले से लोड होने वाले पेज';

  @override
  String get page_preload_amount_subtitle =>
      'पढ़ते समय प्रीलोड करने वाले पेजों की मात्रा। उच्च मानों से पढ़ने का अनुभव बेहतर होगा, लेकिन कैश और नेटवर्क उपयोग अधिक होगा।';

  @override
  String get image_loading_error => 'यह छवि लोड नहीं हो सकी';

  @override
  String get page_error_no_connection => 'कनेक्शन नहीं है';

  @override
  String get page_error_busy => 'सर्वर व्यस्त है';

  @override
  String get page_error_not_found => 'पेज नहीं मिला';

  @override
  String get add_episodes => 'एपिसोड जोड़ें';

  @override
  String get video_quality => 'गुणवत्ता';

  @override
  String get video_subtitle => 'उपशीर्षक';

  @override
  String get check_for_extension_updates => 'एक्सटेंशन अपडेट की जाँच करें';

  @override
  String get auto_extensions_updates => 'स्वचालित एक्सटेंशन अपडेट';

  @override
  String get check_for_app_updates => 'स्टार्टअप पर ऐप अपडेट जांचें';

  @override
  String get reading_mode => 'पढ़ने का मोड';

  @override
  String get custom_filter => 'कस्टम फ़िल्टर';

  @override
  String get background_from_page => 'पेज से';

  @override
  String get background_from_page_hint =>
      'पेज अपने किनारों का रंग लेते हैं; स्ट्रिप काली रहती हैं';

  @override
  String get background_color => 'पृष्ठभूमि रंग';

  @override
  String get white => 'सफेद';

  @override
  String get black => 'काला';

  @override
  String get grey => 'ग्रे';

  @override
  String get automaic => 'स्वचालित';

  @override
  String get load_more => 'और लोड करें';

  @override
  String get cancel_all_for_this_series => 'इस शीर्षक के सभी रद्द करें';

  @override
  String get move_to_top => 'सबसे ऊपर ले जाएँ';

  @override
  String get move_series_to_top => 'शीर्षक को सबसे ऊपर ले जाएँ';

  @override
  String get move_to_bottom => 'सबसे नीचे ले जाएँ';

  @override
  String get move_series_to_bottom => 'शीर्षक को सबसे नीचे ले जाएँ';

  @override
  String get login => 'लॉग इन करें';

  @override
  String login_into(Object tracker) {
    return '$tracker में लॉग इन करें';
  }

  @override
  String get email_adress => 'ईमेल पता';

  @override
  String get wrong_email_or_password => 'गलत ईमेल या पासवर्ड';

  @override
  String get password => 'पासवर्ड';

  @override
  String log_out_from(Object tracker) {
    return '$tracker से लॉग आउट करें?';
  }

  @override
  String get log_out => 'लॉग आउट';

  @override
  String get update_pending => 'अपडेट लंबित';

  @override
  String get update_all => 'सभी अपडेट करें';

  @override
  String get backup_and_restore => 'बैकअप और पुनर्स्थापना';

  @override
  String get create_backup => 'बैकअप बनाएँ';

  @override
  String get backup_now_without_keys => 'कुंजियों और साइन-इन के अलावा सब';

  @override
  String get backup_now_all => 'सब कुछ, कुंजियों और साइन-इन सहित';

  @override
  String get back_up_now => 'अभी बैकअप लें';

  @override
  String get restore_backup => 'बैकअप पुनर्स्थापित करें';

  @override
  String get encrypt_backups => 'बैकअप एन्क्रिप्ट करें';

  @override
  String get encrypt_backups_info =>
      'AES एन्क्रिप्शन के साथ पासवर्ड से बैकअप सुरक्षित करें';

  @override
  String get no_secure_storage => 'कोई सुरक्षित स्टोरेज नहीं मिला';

  @override
  String get no_keyring_warning =>
      'इस सिस्टम पर कोई कीरिंग सेवा (जैसे Linux पर gnome-keyring या kwallet) उपलब्ध नहीं है, इसलिए पासवर्ड सुरक्षित रूप से नहीं रखा जा सकता।\n\nक्या इसे बिना एन्क्रिप्शन के ऐप के लोकल डेटाबेस में रखें? इस डिवाइस के ऐप डेटा तक पहुँच रखने वाला कोई भी इसे पढ़ सकेगा।';

  @override
  String get backup_store_unencrypted => 'बिना एन्क्रिप्शन सहेजें';

  @override
  String get enter_backup_password => 'बैकअप पासवर्ड दर्ज करें';

  @override
  String get incorrect_password_try_again => 'गलत पासवर्ड, पुनः प्रयास करें।';

  @override
  String get set_backup_password => 'बैकअप पासवर्ड सेट करें';

  @override
  String get confirm_password => 'पासवर्ड की पुष्टि करें';

  @override
  String get passwords_do_not_match => 'पासवर्ड मेल नहीं खाते';

  @override
  String get password_required_to_restore =>
      'इस बैकअप को पुनर्स्थापित करने के लिए पासवर्ड आवश्यक है।';

  @override
  String get backup_frequency => 'बैकअप आवृत्ति';

  @override
  String get backup_location => 'बैकअप स्थान';

  @override
  String get backup_and_restore_warning_info =>
      'आपको बैकअप की प्रतियां अन्य स्थानों पर भी रखनी चाहिए';

  @override
  String get every_6_hours => 'हर 6 घंटे';

  @override
  String get every_12_hours => 'हर 12 घंटे';

  @override
  String get daily => 'दैनिक';

  @override
  String get every_2_days => 'हर 2 दिन';

  @override
  String get weekly => 'साप्ताहिक';

  @override
  String get restore_sync_question_title => 'इस पुनर्स्थापना को सिंक करें?';

  @override
  String get restore_sync_question_message_replace =>
      'यह डिवाइस आपके अन्य डिवाइस के साथ सिंक होता है। पुनर्स्थापित लाइब्रेरी अभी अपलोड करें? बैकअप में जो है वह उनके डेटा की जगह ले लेगा; जो शीर्षक उसमें नहीं हैं, वे वहीं बने रहेंगे। ऐसा न करने पर कुछ भी अपलोड नहीं होगा।';

  @override
  String get restore_sync_question_message_merge =>
      'यह डिवाइस आपके अन्य डिवाइस के साथ सिंक होता है। इस पुनर्स्थापना के बदलाव अभी सिंक करें? उन पर मौजूद नया डेटा बना रहेगा। न करने पर बदलाव अगले सिंक में जाएँगे।';

  @override
  String get restore_sync_question_skip => 'अभी नहीं';

  @override
  String get restore_sync_question_confirm => 'हाँ, सिंक करें';

  @override
  String get restore_sync_disabled_question_title =>
      'सिंक वर्तमान में अक्षम है';

  @override
  String get restore_sync_disabled_question_message =>
      'सिंक बंद है। इसे फिर से चालू करके पुनर्स्थापित डेटा अपलोड करें?';

  @override
  String get restore_sync_question_reenable => 'हाँ, पुनः सक्षम और सिंक करें';

  @override
  String get restore_sync_question_keep_disabled => 'अक्षम रखें';

  @override
  String get restore_sync_uploading => 'पुनर्स्थापित डेटा सिंक हो रहा है…';

  @override
  String get restore_sync_upload_success => 'पुनर्स्थापित डेटा सिंक हो गया';

  @override
  String get services => 'सेवाएँ';

  @override
  String get tracking_warning_info =>
      'आप जो पढ़ते या देखते हैं वह इन साइटों को भेजा जाता है। शीर्षक के पेज पर ट्रैकिंग से उसे जोड़ें।';

  @override
  String get use_page_tap_zones => 'पेज पलटने के लिए किनारों पर टैप करें';

  @override
  String get manage_trackers => 'ट्रैकर्स प्रबंधित करें';

  @override
  String get restore => 'पुनर्स्थापित करें';

  @override
  String get restore_here => 'यहाँ पुनर्स्थापित करें';

  @override
  String get save_as => 'इस रूप में सहेजें';

  @override
  String get backups => 'बैकअप';

  @override
  String get by_name => 'नाम के अनुसार';

  @override
  String get chapter_order => 'अध्यायों का क्रम';

  @override
  String get sort_in_order => 'क्रम से';

  @override
  String get sort_by_date => 'तारीख से';

  @override
  String get sort_by_group => 'ग्रुप से';

  @override
  String get sort_first_to_last => 'पहले से आखिरी';

  @override
  String get sort_last_to_first => 'आखिरी से पहले';

  @override
  String get sort_oldest_first => 'पुराने पहले';

  @override
  String get sort_newest_first => 'नए पहले';

  @override
  String get sort_a_to_z => 'A से Z';

  @override
  String get sort_z_to_a => 'Z से A';

  @override
  String get use_for_all_manga => 'सभी मंगा पर लागू करें';

  @override
  String get use_for_all_novels => 'सभी उपन्यासों पर लागू करें';

  @override
  String get use_for_all_anime => 'सभी एनीमे पर लागू करें';

  @override
  String get default_order_changed => 'डिफ़ॉल्ट क्रम बदल गया';

  @override
  String get installed => 'इंस्टॉल किए गए';

  @override
  String get auto_scroll => 'स्वचालित स्क्रॉल';

  @override
  String get auto_scroll_continuous_only => 'सिर्फ़ लगातार मोड में पढ़ते समय';

  @override
  String get video_audio => 'ऑडियो';

  @override
  String get player => 'प्लेयर';

  @override
  String get markEpisodeAsSeenSetting =>
      'एपिसोड को कब देखा गया के रूप में चिह्नित करना है';

  @override
  String get mark_duplicate_chapters_read =>
      'डुप्लिकेट अध्याय संख्याओं को पढ़ा गया के रूप में चिह्नित करें';

  @override
  String get skip_read_chapters => 'पढ़े हुए अध्याय छोड़ें';

  @override
  String get skip_read_chapters_subtitle =>
      'अगला और पिछला अध्याय, पहले से पढ़े गए अध्यायों को छोड़ देगा।';

  @override
  String get skip_filtered_chapters => 'फ़िल्टर किए गए अध्याय छोड़ें';

  @override
  String get skip_duplicate_chapters => 'डुप्लिकेट अध्याय छोड़ें';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'हर अध्याय संख्या की एक प्रति पढ़ें, और जब संभव हो तो उसी स्कैनलेटर से।';

  @override
  String get default_playback_speed_length => 'डिफ़ॉल्ट प्लेबैक गति';

  @override
  String get updateProgressAfterReading => 'पढ़ने के बाद प्रगति अपडेट करें';

  @override
  String get no_sources_installed => 'कोई स्रोत इंस्टॉल नहीं है!';

  @override
  String get show_extensions => 'एक्सटेंशन दिखाएँ';

  @override
  String get skip_back_forward_by => 'आगे-पीछे स्किप की अवधि';

  @override
  String get skip_back_forward_by_info =>
      'प्लेयर, लॉक स्क्रीन और ज़ोर से पढ़ने में';

  @override
  String get enable_auto_skip => 'अपने-आप स्किप करें';

  @override
  String get aniskip_button_timeout => 'स्किप बटन रहता है';

  @override
  String get skip_opening => 'ओपनिंग स्किप करें';

  @override
  String get skip_ending => 'एंडिंग स्किप करें';

  @override
  String get skip_recap => 'रीकैप स्किप करें';

  @override
  String get openings_endings => 'ओपनिंग और एंडिंग';

  @override
  String get enable_auto_skip_info => 'बंद होने पर इसकी जगह स्किप बटन दिखता है';

  @override
  String get aniskip_about => 'कई एनीमे के लिए दर्शकों के चिह्नित समय';

  @override
  String get aniskip_searching => 'इस एपिसोड को खोजा जा रहा है…';

  @override
  String get aniskip_no_times => 'इस एपिसोड के समय नहीं हैं';

  @override
  String get aniskip_no_show => 'शो नहीं मिला';

  @override
  String get aniskip_failed => 'AniSkip तक पहुँच नहीं हो सकी';

  @override
  String get aniskip_show => 'शो';

  @override
  String get own_skip_times => 'इस शो के अपने समय';

  @override
  String get own_skip_times_info =>
      'जहाँ AniSkip के समय नहीं हैं, वहाँ इस्तेमाल होते हैं।';

  @override
  String get skip_button_jumps => 'स्किप बटन आगे बढ़ाता है';

  @override
  String get skip_part_opening => 'ओपनिंग';

  @override
  String get skip_part_ending => 'एंडिंग';

  @override
  String get skip_part_recap => 'रीकैप';

  @override
  String get skip_starts_at => 'शुरू होने का समय';

  @override
  String get skip_ending_too_long =>
      'स्किप नहीं किया: एंडिंग आधे एपिसोड से छोटी होनी चाहिए';

  @override
  String get skip_ending_too_long_file =>
      'स्किप नहीं किया: एंडिंग आधी फ़ाइल से छोटी होनी चाहिए';

  @override
  String get opening_skipped => 'ओपनिंग स्किप की गई';

  @override
  String get ending_skipped => 'एंडिंग स्किप की गई';

  @override
  String get recap_skipped => 'रीकैप स्किप किया गया';

  @override
  String get fullscreen => 'पूर्ण स्क्रीन';

  @override
  String get fullscreen_wayland_info =>
      'Wayland पर खोलते समय लागू नहीं होता: विंडो को पूर्ण स्क्रीन में बदलने से ऐप फ़्रीज़ हो सकता है (Flutter की एक खामी)';

  @override
  String get update_library => 'लाइब्रेरी अपडेट करें';

  @override
  String get update_category => 'श्रेणी अपडेट करें';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed विफल',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'लाइब्रेरी का अपडेट पहले से चल रहा है';

  @override
  String get next_chapter => 'अगला अध्याय';

  @override
  String get next_5_chapters => 'अगले 5 अध्याय';

  @override
  String get next_10_chapters => 'अगले 10 अध्याय';

  @override
  String get next_25_chapters => 'अगले 25 अध्याय';

  @override
  String get all_chapters => 'सभी अध्याय';

  @override
  String get next_episode => 'अगला एपिसोड';

  @override
  String get next_5_episodes => 'अगले 5 एपिसोड';

  @override
  String get next_10_episodes => 'अगले 10 एपिसोड';

  @override
  String get next_25_episodes => 'अगले 25 एपिसोड';

  @override
  String get all_episodes => 'सभी एपिसोड';

  @override
  String get cover_saved => 'कवर सहेजा गया';

  @override
  String get cover_save_failed => 'कवर सहेजा नहीं जा सका';

  @override
  String get cover_share_failed => 'कवर साझा नहीं हो सका';

  @override
  String get set_as_cover => 'कवर के रूप में सेट करें';

  @override
  String get use_this_as_cover_art => 'इसे कवर आर्ट के रूप में उपयोग करें?';

  @override
  String get save => 'सहेजें';

  @override
  String get picture_saved => 'तस्वीर सहेजी गई';

  @override
  String get picture_saved_to_photos => 'तस्वीर फ़ोटो में सहेजी गई';

  @override
  String get cover_updated => 'कवर अपडेट किया गया';

  @override
  String get cover_removed => 'कवर हटाया गया';

  @override
  String cover_too_large(String size) {
    return 'कवर छवि 5 MB से बड़ी है ($size MB), इसलिए छोड़ दी गई।';
  }

  @override
  String get all => 'सभी';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” छिपाई गई · दिखाने के लिए “सभी” पर OK दबाए रखें';
  }

  @override
  String get tv_no_hidden_categories => 'कोई छिपी श्रेणी नहीं';

  @override
  String get include_subtitles => 'उपशीर्षक शामिल करें';

  @override
  String get blend_mode_default => 'डिफ़ॉल्ट';

  @override
  String get blend_mode_multiply => 'गुणा करें';

  @override
  String get blend_mode_screen => 'स्क्रीन';

  @override
  String get blend_mode_overlay => 'ओवरले';

  @override
  String get blend_mode_colorDodge => 'ColorDodge';

  @override
  String get blend_mode_lighten => 'हल्का करें';

  @override
  String get blend_mode_colorBurn => 'ColorBurn';

  @override
  String get blend_mode_darken => 'गहरा करें';

  @override
  String get blend_mode_difference => 'अंतर';

  @override
  String get blend_mode_saturation => 'संतृप्ति';

  @override
  String get blend_mode_softLight => 'SoftLight';

  @override
  String get blend_mode_plus => 'प्लस';

  @override
  String get blend_mode_exclusion => 'बहिष्करण';

  @override
  String get custom_color_filter => 'कस्टम रंग फ़िल्टर';

  @override
  String get color_filter_blend_mode => 'रंग फ़िल्टर ब्लेंड मोड';

  @override
  String get enable_all => 'सभी सक्षम करें';

  @override
  String get disable_all => 'सभी अक्षम करें';

  @override
  String get font => 'फ़ॉन्ट';

  @override
  String font_download_failed(String name) {
    return 'फ़ॉन्ट $name डाउनलोड नहीं हो सका';
  }

  @override
  String get color => 'रंग';

  @override
  String get font_size => 'फ़ॉन्ट आकार';

  @override
  String get text => 'पाठ';

  @override
  String get border => 'सीमा';

  @override
  String get background => 'पृष्ठभूमि';

  @override
  String get no_subtite_warning_message =>
      'इस वीडियो में कोई उपशीर्षक ट्रैक नहीं है इसलिए कोई प्रभाव नहीं है';

  @override
  String get grid_size => 'ग्रिड आकार';

  @override
  String n_per_row(Object n) {
    return 'प्रति पंक्ति $n';
  }

  @override
  String get horizontal_continious => 'क्षैतिज निरंतर';

  @override
  String get edit_code => 'कोड संपादित करें';

  @override
  String get subtitles_on_by_default => 'उपशीर्षक चालू करें';

  @override
  String get subtitles_on_by_default_info =>
      'बंद होने पर, ट्रैक चुनने तक एपिसोड बिना उपशीर्षक के शुरू होते हैं';

  @override
  String get use_libass => 'स्टाइल वाले उपशीर्षक (ASS)';

  @override
  String get use_libass_info =>
      'उपशीर्षक अपने फ़ॉन्ट, रंग और जगह के साथ दिखते हैं। बंद होने पर सभी आपकी शैली में सादे टेक्स्ट रहते हैं।';

  @override
  String get override_ass_subtitles => 'मेरी उपशीर्षक शैली का उपयोग करें';

  @override
  String get override_ass_subtitles_info =>
      'आपका आकार और रंग ASS समेत हर उपशीर्षक पर लागू होता है। बंद होने पर उपशीर्षक अपनी डिफ़ॉल्ट शैली में दिखते हैं';

  @override
  String get torrent_stream => 'टॉरेंट स्ट्रीम';

  @override
  String get add_torrent => 'टॉरेंट जोड़ें';

  @override
  String get enter_torrent_hint_text => 'मैग्नेट या टोरेंट फ़ाइल का URL डालें';

  @override
  String get torrent_url => 'टोरेंट URL';

  @override
  String get or => 'या';

  @override
  String get advanced => 'उन्नत';

  @override
  String n_hour_ago(Object hour) {
    return '$hour घंटे पहले';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours घंटे पहले';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute मिनट पहले';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String n_day_ago(Object day) {
    return '$day दिन पहले';
  }

  @override
  String get now => 'अभी';

  @override
  String get storage => 'स्टोरेज';

  @override
  String get cache_cleared => 'कैश साफ़ हो गया';

  @override
  String get clear_cache => 'कैश साफ़ करें';

  @override
  String get backup_source_accounts_info =>
      'स्रोत की सेटिंग्स में लिखे गए खाते तभी सहेजे जाते हैं जब बैकअप में पासवर्ड हो';

  @override
  String get backup_keys_and_sign_ins => 'कुंजियाँ और साइन-इन';

  @override
  String get backup_keys_and_sign_ins_info =>
      'ट्रैकर, कुकी, और अनुवादक, AI व स्पीच की कुंजियाँ';

  @override
  String get backup_keys_locked_note =>
      'फ़ाइल पासवर्ड से लॉक है। उस पासवर्ड के बिना इसे कोई नहीं खोल सकता।';

  @override
  String get backup_lock_title => 'यह बैकअप लॉक करें';

  @override
  String get backup_lock_info =>
      'इस पासवर्ड के बिना फ़ाइल कोई नहीं खोल सकता, आपकी लाइब्रेरी वापस पाने के लिए भी नहीं। इसे सुरक्षित जगह रखें।';

  @override
  String get backup_use_saved_password => 'मेरा बैकअप पासवर्ड इस्तेमाल करें';

  @override
  String get backup_creating => 'बैकअप बन रहा है…';

  @override
  String get backup_opening => 'बैकअप खुल रहा है…';

  @override
  String get backup_locked_keys_info =>
      'इस बैकअप में कुंजियाँ और साइन-इन हैं। जिस पासवर्ड से इसे लॉक किया था, वह डालें।';

  @override
  String get backup_damaged => 'यह बैकअप फ़ाइल खराब या अधूरी है।';

  @override
  String get backup_holds => 'इस बैकअप में है:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साइन-इन',
      one: '$count साइन-इन',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कुंजियाँ',
      one: '$count कुंजी',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साइटों की कुकी',
      one: '$count साइट की कुकी',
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
      other: '$count साइटों की कुकी',
      one: '$count साइट की कुकी',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'इस डिवाइस पर इनके लिए अलग जानकारी है: $names।';
  }

  @override
  String get backup_keep_device => 'इस डिवाइस वाली रखें';

  @override
  String get backup_use_file => 'बैकअप वाली लें';

  @override
  String get backup_came_along => 'पुनर्स्थापित हुए:';

  @override
  String get backup_nothing_came => 'कोई साइन-इन या कुंजी नहीं बदली।';

  @override
  String get backup_by_hand =>
      'यह अभी खुद करना बाकी है: सिंक इस्तेमाल करते हों तो फिर से पेयर करें; अपने अध्याय, एपिसोड और किताबें फिर से डाउनलोड या इंपोर्ट करें; और बुक रीडर सेट करें, जिसकी सेटिंग्स हर डिवाइस अलग रखता है।';

  @override
  String get backup_keys_not_saved =>
      'कुछ कुंजियाँ या साइन-इन इस डिवाइस पर सहेजे नहीं जा सके। उन्हें सेटिंग्स में फिर से डालें।';

  @override
  String get backup_password_missing =>
      'इस डिवाइस पर पासवर्ड नहीं है। इसे ‘बैकअप और सिंक’ में फिर से सेट करें।';

  @override
  String get create => 'बनाएं';

  @override
  String get downloads_are_limited_to_wifi => 'डाउनलोड केवल Wi-Fi तक सीमित हैं';

  @override
  String get android_proxy_server =>
      'Android प्रॉक्सी सर्वर (M-Extension-Server)';

  @override
  String get get_sync_server => 'सिंक सर्वर यहां प्राप्त करें';

  @override
  String get undefined => 'अपरिभाषित';

  @override
  String get remove_extensions_repo => 'रिपॉज़िटरी URL हटाएँ';

  @override
  String get url_cannot_be_empty => 'URL खाली नहीं हो सकता';

  @override
  String get repo_url => 'रिपॉज़िटरी का पता';

  @override
  String get invalid_url_format => 'अमान्य URL प्रारूप';

  @override
  String get repo_url_hint => 'रिपॉज़िटरी इंडेक्स या उसकी साइट का पता';

  @override
  String get invalid_repo_source => 'अमान्य स्रोत - इसे हटाएँ';

  @override
  String get clear_all_sources => 'सभी स्रोत साफ़ करें';

  @override
  String get clear_all_sources_msg =>
      'यह एप्लिकेशन के सभी स्रोतों को पूरी तरह से मिटा देगा';

  @override
  String get clear_all_sources_confirm =>
      'इससे हर स्रोत मिट जाएगा, इंस्टॉल किए एक्सटेंशन और कोड एडिटर में आपके लिखे स्रोत भी। इसे पूर्ववत नहीं किया जा सकता। जारी रखें?';

  @override
  String get sources_cleared => 'स्रोत साफ़ हो गए!';

  @override
  String get repo_added => 'स्रोत रिपॉज़िटरी जोड़ी गई!';

  @override
  String get repo_already_exists => 'रिपॉज़िटरी पहले से मौजूद है!';

  @override
  String get add_repo => 'रिपॉज़िटरी जोड़ें?';

  @override
  String get add_repo_sources_to_add => 'जोड़ी जाने वाली एक्सटेंशन सूचियाँ:';

  @override
  String get add_repo_warning =>
      'इन रिपॉज़िटरी के एक्सटेंशन ऐप के अंदर चलते हैं। केवल भरोसेमंद रिपॉज़िटरी ही जोड़ें।';

  @override
  String get genre_search_library => 'लाइब्रेरी में शैली खोजें';

  @override
  String get genre_search_source => 'स्रोत में ब्राउज़ करें';

  @override
  String get source_not_added => 'स्रोत इंस्टॉल नहीं है';

  @override
  String get chapter_has_no_text => 'इस अध्याय में कोई टेक्स्ट नहीं है।';

  @override
  String get load_own_subtitles => 'अपने स्वयं के उपशीर्षक लोड करें...';

  @override
  String get search_subtitles => 'उपशीर्षक ऑनलाइन खोजें...';

  @override
  String get find_subtitles => 'सबटाइटल खोजें';

  @override
  String get subtitle_fits => 'इस वीडियो के लिए सही';

  @override
  String get subtitle_hearing => 'कम सुनने वालों के लिए';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'पहली पंक्ति';

  @override
  String get subtitle_second_line => 'दूसरी पंक्ति';

  @override
  String get subtitle_by_itself => 'अगले एपिसोड के उपशीर्षक अपने आप खोजें';

  @override
  String get subtitle_word_timeout => 'कोई जवाब नहीं';

  @override
  String get subtitle_word_limit => 'सीमा';

  @override
  String get subtitle_word_refused => 'अस्वीकृत';

  @override
  String get subtitle_word_unreachable => 'ऑफ़लाइन';

  @override
  String get subtitle_word_key => 'कुंजी अस्वीकृत';

  @override
  String get subtitle_switch_off => 'बंद करें';

  @override
  String get subtitle_switch_on => 'चालू करें';

  @override
  String get subtitle_add_key => 'कुंजी जोड़ें';

  @override
  String get subtitle_change_key => 'कुंजी बदलें';

  @override
  String get subtitle_keys => 'सबटाइटल स्रोतों की कुंजियाँ';

  @override
  String get subtitle_key_added => 'जोड़ी गई';

  @override
  String get subtitle_key_missing => 'नहीं जोड़ी गई';

  @override
  String get subtitle_key_unchecked => 'सहेज ली गई, पर अभी जाँच नहीं हो सकी';

  @override
  String get subtitle_key => 'कुंजी';

  @override
  String get subtitle_second_delay => 'दूसरी पंक्ति की देरी';

  @override
  String get learning_line_back => 'पिछली पंक्ति';

  @override
  String get learning_line_again => 'फिर से';

  @override
  String get learning_line_next => 'अगली पंक्ति';

  @override
  String get learning_hold_to_see => 'पंक्ति देखने के लिए दबाए रखें';

  @override
  String get learning_all_lines => 'सभी पंक्तियाँ';

  @override
  String get learning_search_lines => 'पंक्तियों में खोजें';

  @override
  String get learning_timing => 'समय';

  @override
  String get learning_tap_heard => 'जो पंक्ति सुन रहे हैं उस पर टैप करें';

  @override
  String get learning_tap_heard_info =>
      'वीडियो चलता रहता है। उपशीर्षक ऐसे खिसकाए जाते हैं कि यह पंक्ति अभी आए।';

  @override
  String learning_later(String seconds) {
    return 'अब फ़ाइल से $seconds से. देर से';
  }

  @override
  String learning_earlier(String seconds) {
    return 'अब फ़ाइल से $seconds से. पहले';
  }

  @override
  String get learning_lines_so_far =>
      'यह उपशीर्षक वीडियो फ़ाइल के अंदर है, इसलिए पंक्तियाँ चलने के साथ जुड़ती हैं';

  @override
  String get learning_lines_pictures =>
      'ये उपशीर्षक चित्र हैं, इनकी सूची नहीं बन सकती';

  @override
  String get learning_lines_none => 'कोई उपशीर्षक चालू नहीं है';

  @override
  String get learning_no_words => 'वहाँ कोई शब्द नहीं मिला';

  @override
  String get learning_read_failed => 'चित्र पढ़ा नहीं जा सका';

  @override
  String extension_notes(Object notes) {
    return 'नोट्स: $notes';
  }

  @override
  String get unsupported_repo =>
      'यह रिपॉज़िटरी समर्थित एक्सटेंशन इंडेक्स नहीं है।';

  @override
  String get adding_repo => 'रिपॉज़िटरी जोड़ी जा रही है...';

  @override
  String get repo_unreachable =>
      'रिपॉज़िटरी तक पहुँच नहीं हो सकी। अपना कनेक्शन जाँचें।';

  @override
  String get end_of_chapter => 'अध्याय का अंत';

  @override
  String get chapter_completed => 'अध्याय पूर्ण';

  @override
  String get continue_to_next_chapter =>
      'अगला अध्याय पढ़ने के लिए आगे बढ़ते रहें';

  @override
  String get no_next_chapter => 'कोई अगला अध्याय नहीं';

  @override
  String get nothing_to_resume => 'जारी रखने को अभी कुछ नहीं';

  @override
  String get you_have_finished_reading => 'आपने पढ़ना समाप्त कर लिया है';

  @override
  String get return_to_the_list_of_chapters => 'अध्यायों की सूची में वापस जाएं';

  @override
  String get read_next => 'आगे पढ़ें';

  @override
  String get watch_next => 'आगे देखें';

  @override
  String count_left(int count) {
    return '$count बाकी';
  }

  @override
  String percent_left(int percent) {
    return '$percent% बाकी';
  }

  @override
  String n_downloaded(int count) {
    return '$count डाउनलोड किए गए';
  }

  @override
  String n_unread(int count) {
    return '$count अपठित';
  }

  @override
  String n_unwatched(int count) {
    return '$count अनदेखे';
  }

  @override
  String get hwdec => 'हार्डवेयर डिकोडर';

  @override
  String get enable_hardware_accel => 'हार्डवेयर त्वरण';

  @override
  String get enable_hardware_accel_info =>
      'वीडियो अटके, गड़बड़ दिखे या क्रैश हो तो इसे बदलें';

  @override
  String get track_library_navigate => 'लाइब्रेरी में दिखाएँ';

  @override
  String get track_library_add_confirm =>
      'यह शीर्षक अपनी लाइब्रेरी में जोड़ें?';

  @override
  String get tracker_not_signed_in =>
      'साइन इन नहीं है। सेटिंग्स > ट्रैकिंग में साइन इन करें।';

  @override
  String tracker_linked(String tracker) {
    return '$tracker से लिंक किया गया';
  }

  @override
  String mark_range_as_read(String range) {
    return '$range को पढ़ा हुआ चिह्नित करें';
  }

  @override
  String mark_range_as_watched(String range) {
    return '$range को देखा हुआ चिह्नित करें';
  }

  @override
  String get tracker_unlink => 'अनलिंक करें';

  @override
  String get tracker_not_on_list => 'आपकी सूची में नहीं';

  @override
  String get tracker_checking => 'आपकी सूची जाँची जा रही है…';

  @override
  String get tracker_check_failed => 'आपकी सूची जाँची नहीं जा सकी';

  @override
  String tracker_add_as(String tracker) {
    return '$tracker में इस रूप में जोड़ें';
  }

  @override
  String tracker_at_episode(int number) {
    return 'आप एपिसोड $number पर हैं';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'आप अध्याय $number पर हैं';
  }

  @override
  String get tracker_is_this_it => 'क्या यही है?';

  @override
  String get tracker_link_it => 'हाँ, लिंक करें';

  @override
  String get tracker_search_another => 'दूसरा खोजें';

  @override
  String get tracker_finished => 'पूरा हुआ';

  @override
  String get format_ona => 'वेब सीरीज़';

  @override
  String get format_movie => 'फ़िल्म';

  @override
  String get format_tv => 'टीवी सीरीज़';

  @override
  String get format_special => 'विशेष';

  @override
  String get format_music => 'संगीत वीडियो';

  @override
  String get format_one_shot => 'वन-शॉट';

  @override
  String get format_light_novel => 'लाइट नॉवेल';

  @override
  String get tracker_airing => 'प्रसारण जारी';

  @override
  String get tracker_not_out => 'अभी नहीं आया';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$count में से $aired एपिसोड';
  }

  @override
  String tracker_open_on(String tracker) {
    return '$tracker पर खोलें';
  }

  @override
  String get tracker_stop_info => 'साइट पर आपकी सूची वैसी ही रहती है';

  @override
  String get tracker_remove_from_list => 'मेरी सूची से हटाएँ';

  @override
  String get tracker_remove_info =>
      'वहाँ स्थिति, स्कोर और तारीखें मिट जाती हैं';

  @override
  String tracker_removed(String tracker) {
    return 'आपकी $tracker सूची से हटाया गया';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'आपकी $tracker सूची से हटाया नहीं जा सका';
  }

  @override
  String tracker_stopped(String tracker) {
    return '$tracker पर ट्रैकिंग बंद की गई';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return '$tracker पर सीज़न $number की अलग प्रविष्टि है';
  }

  @override
  String get tracker_link => 'लिंक करें';

  @override
  String tracker_link_season(int number) {
    return 'सीज़न $number लिंक करें';
  }

  @override
  String get tracker_link_all => 'हाँ, सभी लिंक करें';

  @override
  String get tracker_link_all_seasons => 'सभी सीज़न लिंक करें';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return '$tracker के सीज़न यहाँ के एपिसोड से मेल नहीं खाते';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return '$tracker के सीज़न लोड नहीं हुए';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries प्रविष्टियाँ, $episodes एपिसोड';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return 'आपका $here, $season का नंबर $number है';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'आपका $here नंबर $number है';
  }

  @override
  String tracker_mark_before(int count) {
    return 'इससे पहले के $count को पूरा चिह्नित करें';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'आपने यहाँ $number तक देखा है';
  }

  @override
  String tracker_other_seasons(int count) {
    return '$count अन्य सीज़न';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first से $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'एपिसोड $number से शुरू';
  }

  @override
  String get tracker_begins_title => 'इस एपिसोड से शुरू';

  @override
  String tracker_later_seasons(int count) {
    return '$count बाद के सीज़न';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '$count पिछले सीज़न';
  }

  @override
  String get tracker_tab_series_movies => 'सीरीज़ और फ़िल्में';

  @override
  String get track_library_switch => 'किसी अन्य ट्रैकर पर स्विच करें';

  @override
  String get go_back => 'वापस जाएं';

  @override
  String get enable_discord_rpc => 'Discord RPC सक्षम करें';

  @override
  String get hide_discord_rpc_incognito => 'गुप्त मोड में Discord RPC छिपाएं';

  @override
  String get rpc_show_reading_watching_progress =>
      'Discord में वर्तमान अध्याय दिखाएं (पुनरारंभ की आवश्यकता है)';

  @override
  String get rpc_show_title => 'Discord में वर्तमान शीर्षक दिखाएं';

  @override
  String get rpc_show_cover_image => 'Discord में वर्तमान कवर छवि दिखाएं';

  @override
  String get enable_mpv => 'mpv शेडर्स / स्क्रिप्ट सक्षम करें';

  @override
  String get custom_buttons_need_mpv =>
      'कस्टम बटन तभी चलते हैं जब यह चालू हो। उन्नत खोलने के लिए टैप करें।';

  @override
  String get mpv_info => 'mpv/scripts/ के तहत .js स्क्रिप्ट का समर्थन करता है';

  @override
  String get mpv_redownload => 'mpv फ़ाइलें पुनर्स्थापित करें';

  @override
  String get mpv_redownload_info => 'पुरानी कॉन्फ़िग फ़ाइलें नई से बदल देता है';

  @override
  String get mpv_download => 'mpv को उसकी सेटिंग्स फ़ाइलें चाहिए। अभी जोड़ें?';

  @override
  String get mpv_reset_message =>
      'इससे mpv.conf, input.conf, शेडर और स्क्रिप्ट की जगह ऐप के साथ आने वाली फ़ाइलें आ जाएँगी। उनमें किए आपके बदलाव मिट जाएँगे।';

  @override
  String get mpv_config_ready => 'MPV कॉन्फ़िग फ़ाइलें तैयार हैं';

  @override
  String get mpv_config_folder_failed =>
      'mpv फ़ोल्डर नहीं खुल सका। जाँचें कि ऐप को स्टोरेज इस्तेमाल करने की अनुमति है।';

  @override
  String get custom_buttons => 'कस्टम बटन';

  @override
  String get custom_buttons_info =>
      'कस्टम बटन से Lua कोड चलाएँ। सिर्फ़ भरोसेमंद कोड जोड़ें';

  @override
  String get custom_buttons_edit => 'कस्टम बटन संपादित करें';

  @override
  String get custom_buttons_add => 'कस्टम बटन जोड़ें';

  @override
  String get custom_buttons_added => 'कस्टम बटन जोड़ा गया!';

  @override
  String get custom_buttons_delete => 'कस्टम बटन हटाएं';

  @override
  String get custom_buttons_text => 'बटन टेक्स्ट';

  @override
  String get custom_buttons_text_req => 'बटन टेक्स्ट आवश्यक';

  @override
  String get custom_buttons_js_code => 'Lua कोड';

  @override
  String get custom_buttons_js_code_req => 'Lua कोड ज़रूरी है';

  @override
  String get custom_buttons_js_code_long => 'Lua कोड (देर तक दबाने पर)';

  @override
  String get custom_buttons_startup => 'Lua कोड (शुरू होने पर)';

  @override
  String get custom_buttons_add_warning =>
      'यह बटन नीचे दिया Lua कोड वीडियो प्लेयर में चलाता है, जो आपकी फ़ाइलें पढ़ सकता है और प्रोग्राम चला सकता है। इसे तभी जोड़ें जब आपको इस लिंक के स्रोत पर भरोसा हो।';

  @override
  String get enable_gpu_next => 'gpu-next सक्षम करें (केवल Android)';

  @override
  String get enable_gpu_next_info => 'एक नया वीडियो रेंडरिंग इंजन';

  @override
  String get debanding => 'डीबैंडिंग';

  @override
  String get debanding_none => 'कोई नहीं';

  @override
  String get use_yuv420p => 'YUV420P पिक्सेल प्रारूप का उपयोग करें';

  @override
  String get use_yuv420p_info =>
      'कुछ वीडियो कोडेक्स पर काली स्क्रीन को ठीक कर सकता है, गुणवत्ता की कीमत पर प्रदर्शन में भी सुधार कर सकता है';

  @override
  String get audio_preferred_languages => 'पसंदीदा भाषाएँ';

  @override
  String get audio_languages_help =>
      'कई ऑडियो ट्रैक वाला वीडियो इन भाषाओं में से पहली उपलब्ध भाषा से शुरू होता है।';

  @override
  String get enable_audio_pitch_correction => 'ऑडियो पिच करेक्शन सक्षम करें';

  @override
  String get enable_audio_pitch_correction_info =>
      'तेज गति पर ऑडियो को उच्च-पिच और धीमी गति पर निम्न-पिच होने से रोकता है';

  @override
  String get audio_channels => 'ऑडियो चैनल';

  @override
  String get audio_channels_auto => 'ऑटो';

  @override
  String get audio_channels_auto_safe => 'ऑटो (सुरक्षित)';

  @override
  String get audio_channels_mono => 'मोनो';

  @override
  String get audio_channels_stereo => 'स्टीरियो';

  @override
  String get audio_channels_reverse_stereo => 'उलटा स्टीरियो';

  @override
  String get volume_boost_cap => 'वॉल्यूम बूस्ट कैप';

  @override
  String get subtitle_delay => 'विलंब';

  @override
  String get subtitle_timing => 'उपशीर्षक का समय';

  @override
  String get timing => 'समय';

  @override
  String get audio_delay => 'ऑडियो विलंब';

  @override
  String get audio_delay_subtitle =>
      'आवाज़ को चित्र से बाद में (धनात्मक) या पहले (ऋणात्मक) चलाता है। एक एपिसोड से अगले तक बरकरार रहता है।';

  @override
  String get subtitle_speed => 'गति';

  @override
  String get tracks => 'ट्रैक';

  @override
  String get playback_speed => 'प्लेबैक गति';

  @override
  String get shaders => 'शेडर्स';

  @override
  String get stats_toggle => 'आँकड़े दिखाएँ/छिपाएँ';

  @override
  String stats_page(int page) {
    return 'आँकड़े पेज $page';
  }

  @override
  String get clear_shaders => 'शेडर हटाएँ';

  @override
  String get video_fit => 'फ़िट';

  @override
  String get calendar_info =>
      'तारीखें स्रोत, Bangumi या AniList से आती हैं। कोई तारीख न हो तो पिछली रिलीज़ से अनुमान लगाया जाता है।';

  @override
  String in_n_day(Object days) {
    return '$days दिन में';
  }

  @override
  String in_n_days(Object days) {
    return '$days दिनों में';
  }

  @override
  String get clear_library => 'लाइब्रेरी साफ़ करें';

  @override
  String get clear_library_desc =>
      'सभी मंगा, एनीमे और/या उपन्यास प्रविष्टियों को साफ़ करने का चयन करें';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$author द्वारा $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'आधिकारिक Trakt संग्रह: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt संग्रह: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$title के सीज़न';
  }

  @override
  String get watch_order_select_source => 'क्रम का स्रोत';

  @override
  String get watch_order_incomplete => 'कुछ शीर्षक छूटे हो सकते हैं';

  @override
  String watch_order_season(int number) {
    return 'सीज़न $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'एपिसोड $number';
  }

  @override
  String get local_folder_structure => 'लोकल फ़ोल्डर की संरचना';

  @override
  String get local_folder => 'लोकल फ़ोल्डर';

  @override
  String get add_local_folder => 'लोकल फ़ोल्डर जोड़ें';

  @override
  String get rescan_local_folder => 'सभी लोकल फ़ोल्डर अभी फिर से स्कैन करें';

  @override
  String get clear_local_library => 'लोकल लाइब्रेरी साफ़ करें';

  @override
  String get clear_local_library_desc =>
      'लाइब्रेरी से लोकल फ़ोल्डर और आर्काइव प्रविष्टियाँ हटाएँ';

  @override
  String get clear_local_library_msg =>
      'इससे आपकी लाइब्रेरी से लोकल फ़ोल्डर और आर्काइव प्रविष्टियाँ हट जाएँगी। फ़ोल्डर वाले शीर्षकों की पढ़ने की प्रगति बनी रहती है और अगला स्कैन उन्हें वापस नहीं जोड़ता। इंपोर्ट किए गए शीर्षक ऐप में रखी उनकी फ़ाइलों की कॉपी के साथ हट जाते हैं; आपके फ़ोल्डरों की फ़ाइलें बनी रहती हैं।';

  @override
  String get custom => 'कस्टम';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ बनाने में विफल: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'कवर छवि पढ़ने में त्रुटि: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'मेटाडेटा पढ़ने में त्रुटि: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'अध्याय कवर छवि पढ़ने में त्रुटि: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'संग्रह कवर छवि पढ़ने में त्रुटि: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'लोकल लाइब्रेरी प्राप्त करने में त्रुटि: $error';
  }

  @override
  String get export_metadata => 'मेटाडेटा एक्सपोर्ट करें';

  @override
  String get exported => 'एक्सपोर्ट किया गया';

  @override
  String failed_to_export_metadata(Object error) {
    return 'मेटाडेटा एक्सपोर्ट करने में विफल: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'क्लाउडफ्लेयर रिज़ॉल्यूशन सर्वर प्रारंभ नहीं हो सका।';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare जाँच। सेटिंग्स > स्रोत में बायपास URL जोड़ें।';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker टोकन समाप्त हो गया';
  }

  @override
  String get video_list_empty => 'वीडियो सूची खाली है';

  @override
  String get video_ended_early => 'वीडियो समय से पहले खत्म हो गया';

  @override
  String get show_controls => 'कंट्रोल दिखाएँ';

  @override
  String get hide_controls => 'कंट्रोल छिपाएँ';

  @override
  String could_not_launch_url(Object url) {
    return '$url को खोला नहीं जा सका';
  }

  @override
  String get text_align => 'पाठ संरेखण';

  @override
  String get text_align_left => 'बाएँ संरेखित करें';

  @override
  String get text_align_center => 'बीच में संरेखित करें';

  @override
  String get text_align_right => 'दाएँ संरेखित करें';

  @override
  String get text_align_justify => 'जस्टिफ़ाई करें';

  @override
  String get line_height => 'लाइन ऊंचाई';

  @override
  String get show_scroll_percentage => 'स्क्रॉल प्रतिशत दिखाएं';

  @override
  String get remove_extra_paragraph_spacing =>
      'अतिरिक्त पैराग्राफ स्पेसिंग हटाएं';

  @override
  String select_label_color(Object label) {
    return '$label रंग चुनें';
  }

  @override
  String get default_user_agent => 'डिफ़ॉल्ट यूजर एजेंट';

  @override
  String get forceLandscapeMode => 'लैंडस्केप मोड को फोर्स करें';

  @override
  String get remember_player_volume => 'वॉल्यूम याद रखें';

  @override
  String get picture_in_picture => 'पिक्चर में पिक्चर';

  @override
  String get pip_on_leave => 'ऐप छोड़ने पर पिक्चर में पिक्चर';

  @override
  String get pip_on_leave_info =>
      'होम स्क्रीन पर जाने पर वीडियो छोटी विंडो में चलता रहता है';

  @override
  String get keep_audio_in_background => 'बैकग्राउंड में ऑडियो चलता रहे';

  @override
  String get keep_audio_in_background_info =>
      'फ़ोन लॉक करने या पिक्चर में पिक्चर के बिना ऐप छोड़ने पर आवाज़ चलती रहती है और लॉक स्क्रीन से नियंत्रित होती है। बंद होने पर वीडियो आपके लौटने तक रुका रहता है।';

  @override
  String get remember_player_volume_subtitle =>
      'हर एपिसोड उसी वॉल्यूम पर शुरू करें जिस पर पिछला समाप्त हुआ था';

  @override
  String get remember_player_brightness => 'चमक याद रखें';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS प्रदाता';

  @override
  String get tracked => 'ट्रैक किया गया';

  @override
  String get auth_unlock_msg => 'Tabiyomi अनलॉक करने के लिए प्रमाणित करें';

  @override
  String get app_locked => 'Tabiyomi लॉक है';

  @override
  String get authenticating => 'प्रमाणीकरण चल रहा है...';

  @override
  String get lock => 'लॉक करें';

  @override
  String get unlock => 'अनलॉक करें';

  @override
  String get reader_locked_hint =>
      'स्क्रीन लॉक है। अनलॉक करने के लिए छूकर रखें, फिर ताले पर टैप करें।';

  @override
  String get security => 'सुरक्षा';

  @override
  String get auth_to_change_security_setting =>
      'सुरक्षा सेटिंग्स बदलने के लिए प्रमाणित करें';

  @override
  String get auth_locked_out =>
      'बहुत ज़्यादा कोशिशें। थोड़ा रुकें, या पहले अपना डिवाइस पासकोड से अनलॉक करें।';

  @override
  String get auth_failed => 'आपकी पहचान की पुष्टि नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get app_lock => 'ऐप लॉक';

  @override
  String get app_lock_delay => 'इसके बाद लॉक करें';

  @override
  String get app_lock_delay_immediately => 'ऐप छोड़ते ही';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n मिनट दूर रहने पर';
  }

  @override
  String get app_lock_delay_launch_only => 'केवल ऐप शुरू होने पर';

  @override
  String get secure_screen => 'सुरक्षित स्क्रीन';

  @override
  String get secure_screen_subtitle => 'ऐप स्विचर में ऐप को छिपाता है।';

  @override
  String get secure_screen_subtitle_android =>
      'ऐप स्विचर, स्क्रीनशॉट और स्क्रीन रिकॉर्डिंग में ऐप को छिपाता है।';

  @override
  String get secure_screen_never => 'कभी नहीं';

  @override
  String get secure_screen_incognito => 'गुप्त मोड में';

  @override
  String get secure_screen_always => 'हमेशा';

  @override
  String get background_work => 'बैकग्राउंड कार्य';

  @override
  String get background_work_in_progress => 'कार्य जारी है…';

  @override
  String get background_downloading => 'डाउनलोड हो रहा है';

  @override
  String get background_updating_library => 'लाइब्रेरी अपडेट हो रही है';

  @override
  String get background_restoring => 'बैकअप पुनर्स्थापित हो रहा है';

  @override
  String get background_syncing => 'सिंक हो रहा है';

  @override
  String get background_casting => 'टीवी पर कास्ट हो रहा है';

  @override
  String get background_cancel_downloads => 'डाउनलोड रद्द करें';

  @override
  String get background_stop_update => 'अपडेट रोकें';

  @override
  String get hide_notification_content => 'सूचना की सामग्री छिपाएँ';

  @override
  String get hide_notification_content_subtitle =>
      'सूचनाएँ बताती हैं कि ऐप क्या कर रहा है, लेकिन सीरीज़ या अध्यायों के नाम नहीं बताती';

  @override
  String get require_biometric_or_device_credential =>
      'ऐप खोलने के लिए बायोमेट्रिक या डिवाइस क्रेडेंशियल आवश्यक है';

  @override
  String get biometric_or_device_credential_not_available =>
      'इस डिवाइस पर बायोमेट्रिक प्रमाणन उपलब्ध नहीं है';

  @override
  String get app_lock_description =>
      'ऐप खोलने पर, और तय की गई देरी के बाद ऐप पर लौटने पर अनलॉक करने को कहता है।';

  @override
  String get keep_screen_on => 'स्क्रीन को चालू रखें';

  @override
  String get webtoon_side_padding => 'वेबटूनन साइड पैडिंग';

  @override
  String get show_page_gaps => 'पेजों के बीच अंतर दिखाएँ';

  @override
  String get invert_colors => 'रंगों को उल्टा करें';

  @override
  String get grayscale => 'ग्रेस्केल';

  @override
  String get brightness => 'चमक';

  @override
  String get video_filters => 'वीडियो फ़िल्टर';

  @override
  String get video_filter_contrast => 'विपरीतता';

  @override
  String get video_filter_saturation => 'संतृप्ति';

  @override
  String get video_filter_gamma => 'गामा';

  @override
  String get video_filter_hue => 'ह्यू';

  @override
  String get volume => 'वॉल्यूम';

  @override
  String get contrast => 'विपरीतता';

  @override
  String get saturation => 'संतृप्ति';

  @override
  String get navigation_layout => 'नेविगेशन लेआउट';

  @override
  String get nav_layout_default => 'डिफ़ॉल्ट';

  @override
  String get nav_layout_l_shaped => 'L-आकार';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'किनारा';

  @override
  String get nav_layout_right_and_left => 'दाएं और बाएं';

  @override
  String get nav_layout_disabled => 'अक्षम';

  @override
  String get color_enhancements => 'रंग बढ़ाना';

  @override
  String get total => 'कुल';

  @override
  String get mean_per_title => 'प्रति शीर्षक औसत';

  @override
  String get completion_rate => 'पूर्णता दर';

  @override
  String get watching_time => 'देखने का समय';

  @override
  String get reading_time => 'पढ़ने का समय';

  @override
  String duration_days(int count) {
    return '$count दिन';
  }

  @override
  String duration_hours(int count) {
    return '$count घं॰';
  }

  @override
  String duration_minutes(int count) {
    return '$count मि॰';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes मि॰ $seconds से.';
  }

  @override
  String get read_percentage => 'पढ़ने का प्रतिशत';

  @override
  String get watched_percentage => 'देखने का प्रतिशत';

  @override
  String get entries => 'शीर्षक';

  @override
  String get android_proxy_server_mihon => 'Android प्रॉक्सी सर्वर (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon एक्सटेंशन का उपयोग करने के लिए आवश्यक प्रॉक्सी सर्वर डाउनलोड और कॉन्फ़िगर करें';

  @override
  String get mihon_proxy_server => 'Mihon प्रॉक्सी सर्वर';

  @override
  String get extension_server_intro_with_jre =>
      'मिहोन एक्सटेंशन (Mihon extensions) का उपयोग करने से पहले प्रॉक्सी सर्वर बंडल डाउनलोड करें। बंडल में JRE और एक्सटेंशन सर्वर JAR शामिल है।';

  @override
  String get checking_files => 'फ़ाइलें जाँची जा रही हैं';

  @override
  String get files_installed => 'फ़ाइलें इंस्टॉल हैं';

  @override
  String get files_missing => 'फ़ाइलें गायब हैं';

  @override
  String get update_files => 'फ़ाइलें अपडेट करें';

  @override
  String get up_to_date => 'अप-टू-डेट';

  @override
  String get detect_files_in_selected_folder =>
      'चुने फ़ोल्डर में फ़ाइलें खोजें';

  @override
  String get preparing_download => 'डाउनलोड की तैयारी की जा रही है...';

  @override
  String get install_location => 'इंस्टॉल की जगह';

  @override
  String get jre_executable => 'JRE निष्पादन योग्य (Executable)';

  @override
  String get extension_server_jar => 'एक्सटेंशन सर्वर JAR';

  @override
  String get installed_version => 'इंस्टॉल किया गया संस्करण';

  @override
  String get latest_version => 'नवीनतम संस्करण';

  @override
  String get set_proxy_address => 'प्रॉक्सी पता सेट करें';

  @override
  String get no_newer_proxy_server_release_available =>
      'कोई नया प्रॉक्सी सर्वर रिलीज़ उपलब्ध नहीं है।';

  @override
  String get could_not_check_proxy_server_updates =>
      'प्रॉक्सी सर्वर अपडेट की जांच नहीं की जा सकी।';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'डाउनलोड किए बंडल में ज़रूरी फ़ाइलें नहीं हैं।';

  @override
  String get extension_server_files_ready =>
      'एक्सटेंशन सर्वर की फ़ाइलें तैयार हैं।';

  @override
  String get select_extension_server_folder => 'एक्सटेंशन सर्वर फ़ोल्डर चुनें';

  @override
  String get selected_folder_does_not_exist => 'चयनित फ़ोल्डर मौजूद नहीं है।';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'चुने फ़ोल्डर में एक्सटेंशन सर्वर की फ़ाइलें नहीं मिलीं।';

  @override
  String get extension_server_files_linked =>
      'एक्सटेंशन सर्वर की फ़ाइलें लिंक हो गईं।';

  @override
  String get extension_server_action_failed =>
      'यह नहीं हो सका। अपना कनेक्शन और फ़ोल्डर में लिखने की अनुमति जाँचें, फिर कोशिश करें।';

  @override
  String get proxy_server_ip_hint =>
      'सर्वर IP (उदा: 10.0.0.5 या https://example.com)';

  @override
  String get not_configured => 'सेट नहीं है';

  @override
  String get stop => 'रोकें';

  @override
  String get webview => 'वेब व्यू';

  @override
  String get website => 'वेबसाइट';

  @override
  String get sort_and_display => 'क्रम और प्रदर्शन';

  @override
  String get groups => 'समूह';

  @override
  String go_to_number(String number) {
    return '$number पर जाएँ';
  }

  @override
  String get go_to_chapter => 'अध्याय पर जाएँ';

  @override
  String get go_to_episode => 'एपिसोड पर जाएँ';

  @override
  String get number_word => 'संख्या';

  @override
  String get go => 'जाएँ';

  @override
  String get not_installed => 'इंस्टॉल नहीं';

  @override
  String get read_more => 'अधिक';

  @override
  String get read_less => 'कम';

  @override
  String get tts => 'पाठ-से-बोली';

  @override
  String get tts_speed => 'गति';

  @override
  String get tts_pitch => 'पिच';

  @override
  String get tts_read_on => 'अगले अध्याय में भी पढ़ते रहें';

  @override
  String get tts_language => 'भाषा';

  @override
  String get tts_stop => 'रोकें';

  @override
  String get tts_play => 'चलाएँ';

  @override
  String get tts_pause => 'रोकें';

  @override
  String get tts_previous => 'पिछला वाक्य';

  @override
  String get tts_next => 'अगला वाक्य';

  @override
  String tts_error(String message) {
    return 'ज़ोर से पढ़ना विफल: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'शब्दों के अर्थ के लिए शब्दकोश डाउनलोड करें ($size)';
  }

  @override
  String get story_so_far => 'अब तक की कहानी';

  @override
  String get bar_story => 'कहानी';

  @override
  String get story_who => 'यह कौन है?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'अध्याय $chapter तक';
  }

  @override
  String story_first_seen(String chapter) {
    return 'पहली बार अध्याय $chapter में';
  }

  @override
  String get story_up_to_page => 'इस पृष्ठ तक';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'आख़िरी बार $weeks सप्ताह पहले पढ़ा',
      one: 'आख़िरी बार $weeks सप्ताह पहले पढ़ा',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'सभी जगहें';

  @override
  String get story_ask_more => 'और पूछें';

  @override
  String get story_longer => 'लंबा';

  @override
  String get story_nothing => 'इस पृष्ठ तक आधार के लिए कोई पाठ नहीं है';

  @override
  String story_sent(String service) {
    return '$service को इस पृष्ठ तक पुस्तक के कुछ अंश, उसका शीर्षक व लेखक और आपके सवाल मिलते हैं।';
  }

  @override
  String get story_sent_free =>
      'Google मुफ़्त कुंजी से भेजी चीज़ें अपने उत्पाद बेहतर करने में इस्तेमाल कर सकता है।';

  @override
  String get tts_dialogue_voice => 'संवाद की आवाज़';

  @override
  String get tts_dialogue_voice_info =>
      'उद्धरण चिह्नों में लिखी बात के लिए दूसरी आवाज़';

  @override
  String get tts_dialogue_voice_off => 'एक ही आवाज़ सब कुछ पढ़ती है';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return '$total में से पैराग्राफ़ $current';
  }

  @override
  String get tts_default => 'डिफ़ॉल्ट';

  @override
  String get tts_azure => 'Azure आवाज़ें';

  @override
  String get tts_azure_about =>
      'Ava, Andrew, 晓晓 और 云希 जैसी स्वाभाविक आवाज़ें, आपकी अपनी मुफ़्त कुंजी से';

  @override
  String get tts_azure_key => 'स्पीच कुंजी';

  @override
  String get tts_azure_region => 'क्षेत्र';

  @override
  String get tts_azure_check => 'जाँचें';

  @override
  String tts_azure_ok(int count) {
    return 'कुंजी काम करती है: $count आवाज़ें उपलब्ध हैं।';
  }

  @override
  String tts_azure_usage(String used) {
    return 'इस महीने: 500,000 मुफ़्त अक्षरों में से $used';
  }

  @override
  String get tts_azure_help =>
      'Azure पोर्टल में Speech रिसोर्स बनाएँ; इसके मुफ़्त F0 टियर में हर महीने 500,000 अक्षर मिलते हैं।';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure की आवाज़ उपलब्ध नहीं, इसलिए सिस्टम की आवाज़ पढ़ रही है: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech ने कुंजी अस्वीकार कर दी। कुंजी और क्षेत्र जाँचें।';

  @override
  String get azure_fail_refused =>
      'Azure Speech ने अनुरोध अस्वीकार कर दिया: वजह कुंजी, क्षेत्र या महीने के मुफ़्त अक्षर हैं।';

  @override
  String get azure_fail_limit =>
      'Azure Speech का कोटा या दर सीमा पूरी हो गई है।';

  @override
  String get azure_fail_voice =>
      'Azure Speech ने अनुरोध स्वीकार नहीं किया; जाँचें कि यह आवाज़ इस क्षेत्र में मौजूद है।';

  @override
  String get azure_fail_timeout => 'Azure Speech का समय समाप्त हो गया।';

  @override
  String get azure_fail_network =>
      'Azure Speech तक पहुँच नहीं हो सकी। कनेक्शन और क्षेत्र जाँचें।';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech विफल रहा: $reason';
  }

  @override
  String get azure_fail_list =>
      'Azure Speech ने ऐसी सूची भेजी जो पढ़ी नहीं जा सकी।';

  @override
  String get azure_fail_no_audio => 'Azure Speech ने कोई ऑडियो नहीं भेजा।';

  @override
  String get azure_fail_key_removed => 'Azure Speech की कुंजी हटा दी गई है।';

  @override
  String get tts_fail_refused => 'सिस्टम ने टेक्स्ट स्वीकार नहीं किया।';

  @override
  String get tts_fail_no_voice => 'इस डिवाइस पर कोई आवाज़ इंस्टॉल नहीं है।';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'ऑडियो सहेजा नहीं जा सका: $reason';
  }

  @override
  String get tts_fail_read_audio => 'ऑडियो पढ़ा नहीं जा सका।';

  @override
  String tts_fail_play_audio(String reason) {
    return 'ऑडियो चलाया नहीं जा सका: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'फ़ोल्डर में कोई छवि नहीं है: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'आर्काइव में कोई छवि नहीं है: $path';
  }

  @override
  String get book_not_a_book => 'यह किताब की फ़ाइल नहीं है';

  @override
  String get book_no_package => 'पैकेज दस्तावेज़ नहीं है';

  @override
  String book_part_unreadable(String part) {
    return '$part पढ़ा नहीं जा सकता';
  }

  @override
  String image_not_loaded(String name) {
    return 'छवि लोड नहीं हुई: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'लंबी स्ट्रिप में ज़ूम आउट बंद';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'वेबटून ज़ूम के लिए डबल-टैप करें';

  @override
  String get navigate_to_pan => 'पलटने से पहले ज़ूम पेज खिसकाएँ';

  @override
  String get navigate_to_pan_subtitle =>
      'पेज पलटने का इशारा पहले ज़ूम किए पेज पर आगे बढ़ता है';

  @override
  String get split_wide_pages => 'चौड़े पेज विभाजित करें';

  @override
  String get dual_page_invert => 'विभाजित पेज के हिस्से उलटें';

  @override
  String get dual_page_rotate_to_fit => 'फिट करने के लिए घुमाएं';

  @override
  String get dual_page_rotate_to_fit_invert => 'घूर्णन की दिशा उलटें';

  @override
  String get double_page_single_first_page => 'पहला पेज अकेला';

  @override
  String get double_page_single_first_page_subtitle =>
      'दो पेज वाले मोड में पहला पेज अकेला दिखाएँ';

  @override
  String get double_page_auto => 'अपने-आप दो पेज';

  @override
  String get double_page_auto_subtitle =>
      'लैंडस्केप में अपने-आप दो पेज वाले मोड पर जाएँ';

  @override
  String get landscape_zoom => 'स्वचालित लैंडस्केप ज़ूम';

  @override
  String get zoom_start_position => 'ज़ूम प्रारंभ स्थिति';

  @override
  String get zoom_start_left => 'बायें';

  @override
  String get zoom_start_right => 'दायें';

  @override
  String get zoom_start_center => 'केंद्र';

  @override
  String get tapping_inversion => 'टैपिंग प्रतिलोम';

  @override
  String get tapping_inversion_none => 'कोई नहीं';

  @override
  String get tapping_inversion_horizontal => 'क्षैतिज';

  @override
  String get tapping_inversion_vertical => 'लंबवत';

  @override
  String get tapping_inversion_both => 'दोनों';

  @override
  String get flash_on_page_change => 'पेज बदलने पर फ़्लैश';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED एंटी-रिटेंशन सहायक';

  @override
  String get flash_color => 'फ़्लैश का रंग';

  @override
  String get flash_color_black => 'काला';

  @override
  String get flash_color_white => 'सफेद';

  @override
  String get flash_color_white_black => 'सफेद और काला';

  @override
  String get show_navigation_overlay_on_start => 'शुरू में टैप ज़ोन दिखाएँ';

  @override
  String get reader_hide_threshold => 'कितना स्क्रोल करने पर कंट्रोल छिपें';

  @override
  String get reader_hide_threshold_highest => 'सबसे कम (5 px)';

  @override
  String get reader_hide_threshold_high => 'कम (13 px)';

  @override
  String get reader_hide_threshold_low => 'ज़्यादा (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'सबसे ज़्यादा (47 px)';

  @override
  String get error_no_pages_available => 'त्रुटि: कोई पेज उपलब्ध नहीं है';

  @override
  String get app_ui_scale => 'टेक्स्ट का आकार';

  @override
  String get app_ui_scale_subtitle =>
      'टेक्स्ट, बटन और आइकन बड़े या छोटे करता है';

  @override
  String get allow_concurrent_downloads => 'समवर्ती डाउनलोड की अनुमति दें';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'एक साथ कई स्रोतों से डाउनलोड करें। हर स्रोत से फिर भी एक बार में एक ही अध्याय आता है।';

  @override
  String get download_delay => 'डाउनलोड में देरी';

  @override
  String get download_delay_subtitle =>
      'बंद। स्रोतों के लिए अधिक सौम्य होने के लिए अध्यायों के बीच यादृच्छिक जिटर के साथ प्रतीक्षा जोड़ें।';

  @override
  String get save_search => 'खोज सहेजें';

  @override
  String get saved_searches => 'सहेजी गई खोजें';

  @override
  String get enter_search_to_save_first => 'पहले खोज दर्ज करें';

  @override
  String get no_saved_searches =>
      'इस स्रोत के लिए अभी तक कोई सहेजी गई खोज नहीं है।\nएक खोज चलाएं, फिर \"खोज सहेजें\" चुनें।';

  @override
  String get source => 'स्रोत';

  @override
  String get something_went_wrong => 'कुछ गलत हो गया';

  @override
  String get failed_offline => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get failed_offline_advice =>
      'दोबारा कनेक्ट होते ही यह अपने-आप लोड हो जाएगा।';

  @override
  String failed_not_answering(String name) {
    return '$name जवाब नहीं दे रहा';
  }

  @override
  String get failed_not_answering_advice =>
      'हो सकता है यह थोड़ी देर के लिए बंद हो। इस डिवाइस पर कोई खराबी नहीं है।';

  @override
  String get startup_failed => 'Tabiyomi प्रारंभ नहीं हो सका';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोतों में कोई नतीजा नहीं',
      one: '$count स्रोत में कोई नतीजा नहीं',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत लोड नहीं हुए',
      one: '$count स्रोत लोड नहीं हुआ',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$total में से $done ने जवाब दिया';
  }

  @override
  String get no_titles_match => 'कोई शीर्षक मेल नहीं खाता';

  @override
  String get search_by_hand => 'खुद खोजें';

  @override
  String get change_try_another_name => 'कोई और नाम आज़माएँ';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोतों को दूसरे शीर्षक मिले',
      one: '$count स्रोत को दूसरे शीर्षक मिले',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name और $count और खोज रहे हैं';
  }

  @override
  String change_searching_one(String name) {
    return '$name अभी खोज रहा है';
  }

  @override
  String change_newest(String date) {
    return 'सबसे नया $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list और $last';
  }

  @override
  String change_only(String ranges) {
    return 'सिर्फ़ $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'एपिसोड $number नहीं है';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'अध्याय $number नहीं है';
  }

  @override
  String change_has_episode(String number) {
    return 'आपका एपिसोड $number है';
  }

  @override
  String change_has_chapter(String number) {
    return 'आपका अध्याय $number है';
  }

  @override
  String change_at_episode(String number) {
    return 'आप एपिसोड $number पर हैं';
  }

  @override
  String change_at_chapter(String number) {
    return 'आप अध्याय $number पर हैं';
  }

  @override
  String get import_mode_title => 'इसे कैसे इंपोर्ट किया जाना चाहिए?';

  @override
  String get import_mode_message =>
      'इस बैकअप को वर्तमान लाइब्रेरी में मर्ज करें या पूरी लाइब्रेरी बदलें।';

  @override
  String get import_mode_keep_existing => 'मर्ज करें';

  @override
  String get import_mode_keep_existing_subtitle =>
      'नई सीरीज़ जोड़ता है और मिलती-जुलती को अपडेट करता है। आपकी मौजूदा लाइब्रेरी से कुछ नहीं हटता, और सेटिंग्स व एक्सटेंशन वैसे ही रहते हैं।';

  @override
  String get import_mode_replace => 'बदलें';

  @override
  String get import_mode_replace_subtitle =>
      'वर्तमान लाइब्रेरी को हटाकर बैकअप से बदलता है';

  @override
  String get replace_summary_title => 'लाइब्रेरी बदलने के लिए तैयार';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'इससे आपकी पूरी मौजूदा लाइब्रेरी ($currentCount सीरीज़) हट जाएगी और उसकी जगह इस बैकअप की $backupCount सीरीज़ आएँगी। इसे सिर्फ़ रोलबैक से ही पलटा जा सकता है।';
  }

  @override
  String get replace_summary_confirm => 'बदलें';

  @override
  String replace_result_message(Object count) {
    return 'आपकी लाइब्रेरी इस बैकअप की $count सीरीज़ से बदल दी गई।';
  }

  @override
  String get category_conflict_title => 'मौजूदा श्रेणियां मिलीं';

  @override
  String get category_conflict_message =>
      'बैकअप में ऐसी श्रेणियाँ हैं जो आपके पास पहले से हैं। चुनी हुई श्रेणियों में बैकअप के शीर्षक जुड़ेंगे; बाकी के शीर्षक बिना श्रेणी आएँगे।';

  @override
  String get source_conflict_title => 'स्रोत नहीं मिले';

  @override
  String get source_conflict_message =>
      'बैकअप के ये स्रोत किसी इंस्टॉल किए एक्सटेंशन से मेल नहीं खाते। मूल नाम रखें (बिना चालू स्रोत के इंपोर्ट होंगे), या किसी इंस्टॉल किए एक्सटेंशन पर माइग्रेट करें ताकि ये सीरीज़ अपडेट हो सकें।';

  @override
  String get source_conflict_keep => 'मूल नाम रखें';

  @override
  String get import_summary_title => 'इंपोर्ट करने के लिए तैयार';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters नए अध्याय जुड़ेंगे',
      one: '$newChapters नया अध्याय जुड़ेगा',
    );
    return '$newSeries नई सीरीज़, $updatedSeries मौजूदा सीरीज़ अपडेट होंगी, और $_temp0। आपकी लाइब्रेरी से कुछ नहीं हटेगा।';
  }

  @override
  String get import_summary_confirm => 'इंपोर्ट करें';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels उपन्यास',
      one: '$novels उपन्यास',
    );
    return 'इस बैकअप में $manga मंगा, $anime एनीमे, $_temp0 हैं।';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोकल किताबें',
      one: '$count लोकल किताब',
    );
    return '$_temp0।';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोकल किताबें',
      one: '$count लोकल किताब',
    );
    return '$_temp0; यहाँ सेट न किए गए फ़ोल्डर: $folders।';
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
      other: '$newChapters नए अध्याय जुड़े',
      one: '$newChapters नया अध्याय जुड़ा',
    );
    return '$newSeries नई सीरीज़ इंपोर्ट हुईं, $updatedSeries मौजूदा अपडेट हुईं, $_temp0।';
  }

  @override
  String get roll_back => 'रोलबैक करें';

  @override
  String get roll_back_confirm_message =>
      'यह लाइब्रेरी को इस बदलाव से ठीक पहले के स्नैपशॉट पर पुनर्स्थापित करता है।';

  @override
  String get restore_without_safety_copy_title => 'कोई सुरक्षा कॉपी नहीं';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'आपकी मौजूदा लाइब्रेरी सहेजी नहीं जा सकी ($reason), इसलिए यह पुनर्स्थापना वापस नहीं ली जा सकेगी। फिर भी पुनर्स्थापित करें?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'फिर भी करें';

  @override
  String get roll_back_done => 'पिछले स्नैपशॉट पर रोलबैक कर दिया गया।';

  @override
  String get roll_back_undo_description => 'वापस लेने से पहले';

  @override
  String get restoring_backup => 'लाइब्रेरी पुनर्स्थापित हो रही है…';

  @override
  String get roll_back_last_change => 'अंतिम परिवर्तन वापस लें';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'स्नैपशॉट: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'रोलबैक के लिए $count हालिया परिवर्तन उपलब्ध हैं';
  }

  @override
  String get delete_source_title => 'स्रोत और उसके शीर्षक हटाएँ';

  @override
  String get delete_source_subtitle =>
      'कोई स्रोत चुनें और लाइब्रेरी से उसके सभी शीर्षक, उनके अध्याय, डाउनलोड, इतिहास और ट्रैकिंग समेत हटाएँ';

  @override
  String get delete_source_pick_title => 'हटाने के लिए स्रोत चुनें';

  @override
  String get delete_source_empty => 'लाइब्रेरी में कोई स्रोत नहीं मिला।';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceName हटाएं?';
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
      other: '$chapterCount अध्याय',
      one: '$chapterCount अध्याय',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount इतिहास प्रविष्टियाँ',
      one: '$historyCount इतिहास प्रविष्टि',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount अपडेट प्रविष्टियाँ',
      one: '$updateCount अपडेट प्रविष्टि',
    );
    return 'इससे $mangaCount शीर्षक, $_temp0, $_temp1 और $_temp2 हमेशा के लिए हट जाएँगे। ट्रैकिंग लिंक बने रहेंगे। इसे सिर्फ़ रोलबैक से ही पलटा जा सकता है।';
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
      other: '$chapterCount एपिसोड',
      one: '$chapterCount एपिसोड',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount इतिहास प्रविष्टियाँ',
      one: '$historyCount इतिहास प्रविष्टि',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount अपडेट प्रविष्टियाँ',
      one: '$updateCount अपडेट प्रविष्टि',
    );
    return 'इससे $mangaCount शीर्षक, $_temp0, $_temp1 और $_temp2 हमेशा के लिए हट जाएँगे। ट्रैकिंग लिंक बने रहेंगे। इसे सिर्फ़ रोलबैक से ही पलटा जा सकता है।';
  }

  @override
  String get delete_source_also_remove_extension =>
      'इंस्टॉल किया गया एक्सटेंशन भी हटाएँ';

  @override
  String get delete_source_keep_history => 'पठन इतिहास रखें';

  @override
  String get delete_source_keep_downloads => 'डाउनलोड रिकॉर्ड रखें';

  @override
  String get delete_source_button => 'हटाएं';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$sourceName से $mangaCount शीर्षक हटाए गए।';
  }

  @override
  String delete_source_failed(String reason) {
    return 'स्रोत हटाया नहीं जा सका: $reason';
  }

  @override
  String get merge_manga_title => 'डुप्लिकेट शीर्षक मिलाएँ';

  @override
  String get merge_manga_subtitle =>
      'एक ही स्रोत में समान नाम वाले शीर्षक खोजता है, जैसे दो स्रोत मिलाने के बाद, और उन्हें एक में मिला देता है';

  @override
  String get merge_manga_none_found =>
      'कोई संभावित डुप्लिकेट शीर्षक नहीं मिला।';

  @override
  String get merge_manga_pick_title => 'संभावित डुप्लिकेट शीर्षक';

  @override
  String get merge_manga_choose_primary_title =>
      'दूसरों को किसमें मर्ज किया जाना चाहिए?';

  @override
  String get merge_manga_choose_primary_message =>
      'बाकी आपके चुने हुए में मिला दिए जाते हैं।';

  @override
  String get merge_manga_button => 'मर्ज करें';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '$count डुप्लिकेट शीर्षक $mangaName में मिलाए गए।';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'शीर्षक मिलाए नहीं जा सके: $reason';
  }

  @override
  String get merge_preview_title => 'मर्ज की पुष्टि करें';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'बाकी प्रविष्टियों में $totalChapters अध्याय मिले। $duplicateChapters डुप्लिकेट हैं और छोड़ दिए जाएँगे (पढ़ने की प्रगति वाली कॉपी रखी जाएगी); $keptChapters जोड़े जाएँगे। $duplicateTracks डुप्लिकेट ट्रैकिंग लिंक भी छोड़े जाएँगे।';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'बाकी प्रविष्टियों में $totalChapters एपिसोड मिले। $duplicateChapters डुप्लिकेट हैं और छोड़ दिए जाएँगे (देखने की प्रगति वाली कॉपी रखी जाएगी); $keptChapters जोड़े जाएँगे। $duplicateTracks डुप्लिकेट ट्रैकिंग लिंक भी छोड़े जाएँगे।';
  }

  @override
  String get memory_overlay => 'मेमोरी उपयोग दिखाएं';

  @override
  String get memory_overlay_subtitle =>
      'ऐप द्वारा उपयोग की जा रही मेमोरी का लाइव विवरण। उपकरण पर सटीक माप के लिए: लाइब्रेरी स्क्रॉल करते समय या अध्याय पढ़ते समय देखें।';

  @override
  String get error_reports => 'त्रुटि रिपोर्ट';

  @override
  String get error_reports_subtitle =>
      'ऐप द्वारा पकड़ी गई त्रुटियां और रिपोर्ट करने का तरीका';

  @override
  String get error_reports_empty => 'अभी तक कुछ गलत नहीं हुआ';

  @override
  String get error_reports_empty_hint =>
      'ऐप जो त्रुटियाँ पकड़ता है वे यहाँ रखी जाती हैं, ताकि आप उन्हें रिपोर्ट कर सकें।';

  @override
  String get error_reports_likely_cause => 'संभावित कारण';

  @override
  String get error_cause_browser_check =>
      'स्रोत Cloudflare के पीछे है और जाँच पास नहीं हुई। स्रोत को एक बार बिल्ट-इन ब्राउज़र में खोलने से आमतौर पर यह ठीक हो जाता है।';

  @override
  String get error_cause_network =>
      'ऐप नेटवर्क तक नहीं पहुँच सका, या स्रोत उपलब्ध नहीं था।';

  @override
  String get error_cause_timeout => 'किसी अनुरोध का जवाब आने में बहुत समय लगा।';

  @override
  String get error_cause_certificate =>
      'स्रोत से सुरक्षित कनेक्शन नहीं बन सका।';

  @override
  String get error_cause_nested_write =>
      'डेटाबेस में लिखने की एक क्रिया दूसरी क्रिया के अंदर चली। यह ऐप का बग है, आपकी किसी गलती का नहीं।';

  @override
  String get error_cause_database => 'डेटाबेस ने एक क्रिया अस्वीकार कर दी।';

  @override
  String get error_cause_file =>
      'कोई फ़ाइल पढ़ी या लिखी नहीं जा सकी, अक्सर स्टोरेज की अनुमति के कारण।';

  @override
  String get error_cause_image =>
      'कोई छवि लोड नहीं हो सकी। हो सकता है कि स्रोत को ऐसे हेडर चाहिए जो एक्सटेंशन नहीं भेज रहा, या लिंक की समय-सीमा समाप्त हो गई हो।';

  @override
  String get error_cause_unsupported =>
      'ऐप ने जो चीज़ माँगी, वह इस प्लेटफ़ॉर्म पर लागू नहीं की गई है।';

  @override
  String get error_cause_assumption =>
      'ऐप ने मान लिया था कि कोई चीज़ मौजूद है, पर वह नहीं थी। यह ऐप का बग है।';

  @override
  String get error_reports_report => 'GitHub पर रिपोर्ट करें';

  @override
  String get error_reports_copy => 'कॉपी करें';

  @override
  String get error_reports_copied => 'क्लिपबोर्ड पर कॉपी किया गया';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get error_reports_extension_failure =>
      'यह त्रुटि किसी एक्सटेंशन से आई है, Tabiyomi से नहीं। एक्सटेंशन वही लोग लिखते और सँभालते हैं जो वह रिपॉज़िटरी चलाते हैं जहाँ से आपने यह स्रोत इंस्टॉल किया है, इसलिए सुधार वहीं होगा। उन्हें स्रोत का नाम और आप क्या खोल रहे थे, यह बताना काम आएगा।';

  @override
  String get error_reports_already_reported =>
      'पहले ही रिपोर्ट किया जा चुका है';

  @override
  String get error_reports_expected_failure =>
      'यह आमतौर पर ऐप के बजाय स्रोत या नेटवर्क के कारण होता है: पुराना पड़ चुका लिंक, बंद सर्वर या टूटा हुआ कनेक्शन। रिपोर्ट तभी करें जब यह ऐसे स्रोत पर बार-बार हो जो दूसरी जगह काम करता है।';

  @override
  String get share_unavailable_copied =>
      'साझाकरण उपलब्ध नहीं है, क्लिपबोर्ड पर कॉपी किया गया।';

  @override
  String get onboarding_title => 'Tabiyomi में आपका स्वागत है';

  @override
  String get onboarding_language_title => 'अपनी भाषा चुनें';

  @override
  String get onboarding_language_body =>
      'Tabiyomi इसी भाषा में दिखेगा। आप इसे बाद में दिखावट में बदल सकते हैं।';

  @override
  String get onboarding_libraries_body =>
      'जो आप पढ़ते और देखते हैं उसे चुनें। बाकी छिपा रहता है, और इसे बाद में दिखावट में बदल सकते हैं।';

  @override
  String get onboarding_next => 'अगला';

  @override
  String get onboarding_restore => 'बैकअप पुनर्स्थापित करें';

  @override
  String get onboarding_pair => 'दूसरे डिवाइस से पेयर करें';

  @override
  String get onboarding_coming_from =>
      'क्या आप पहले से Tabiyomi, Mangayomi या Mihon इस्तेमाल करते हैं?';

  @override
  String get onboarding_open_files => 'फ़ाइलें खोलें';

  @override
  String get onboarding_local_folder => 'फ़ोल्डर जोड़ें';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोल्डर पहले से सेट हैं',
      one: '$count फ़ोल्डर पहले से सेट है',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'मंगा, एनीमे और उपन्यास, तीनों चलते हैं। हर शीर्षक अपनी सामग्री के अनुसार सही लाइब्रेरी में जाता है।';

  @override
  String get onboarding_local_scanning => 'फ़ोल्डर स्कैन किया जा रहा है';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक मिले',
      one: '$count शीर्षक मिला',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'फ़ोल्डर हटाएं';

  @override
  String get onboarding_local_in_downloads =>
      'यह ऐप का डाउनलोड फ़ोल्डर है। इसे जोड़ने से ऐप की पहले से सँभाली लाइब्रेरी की एक दूसरी, लोकल कॉपी बन जाती है।';

  @override
  String get onboarding_local_empty =>
      'कुछ नहीं मिला। वह फ़ोल्डर चुनें जिसमें आपके मंगा के फ़ोल्डर हैं, किसी एक मंगा का नहीं।';

  @override
  String get onboarding_repo_failed =>
      'वह रिपॉज़िटरी पढ़ी नहीं जा सकी। पता और अपना कनेक्शन जाँचें।';

  @override
  String get onboarding_repo_title => 'स्रोत जोड़ें';

  @override
  String get onboarding_body =>
      'Tabiyomi के अपने कोई स्रोत नहीं हैं। पते से कोई रिपॉज़िटरी जोड़ें, या अपनी फ़ाइलें खोलें।';

  @override
  String get onboarding_add => 'रिपॉज़िटरी जोड़ें';

  @override
  String get onboarding_skip => 'अभी छोड़ें';

  @override
  String get onboarding_continue => 'जारी रखें';

  @override
  String get onboarding_later =>
      'आप बाद में सेटिंग्स में स्रोत के तहत जोड़ सकते हैं।';

  @override
  String get onboarding_replay => 'स्वागत स्क्रीन दिखाएं';

  @override
  String get onboarding_replay_subtitle => 'प्रारंभिक सेटअप स्क्रीन पुनः खोलें';

  @override
  String global_search_no_sources(String itemType) {
    return 'कोई $itemType स्रोत इंस्टॉल नहीं है।';
  }

  @override
  String get global_search_no_sources_hint =>
      'ब्राउज़ में एक रिपॉज़िटरी जोड़ें, फिर उसका कोई एक्सटेंशन इंस्टॉल करें।';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत हैं',
      one: '$count स्रोत है',
    );
    return 'इसके लिए आपके पास $_temp0, पर सिर्फ़ पिन किए गए स्रोतों में खोज होती है।';
  }

  @override
  String get global_search_only_pinned_hint =>
      'किसी को पिन करें, या सेटिंग्स > स्रोत में \"केवल पिन किए गए स्रोत शामिल करें\" बंद करें।';

  @override
  String get global_search_all_nsfw =>
      'इसके लिए आपके सभी स्रोत NSFW चिह्नित हैं और छिपे हुए हैं।';

  @override
  String get global_search_all_nsfw_hint =>
      'इनमें खोजने के लिए सेटिंग्स > स्रोत में NSFW स्रोत चालू करें।';

  @override
  String get related_titles => 'संबंधित';

  @override
  String get related_none => 'इस शीर्षक के लिए कोई संबंधित सामग्री नहीं मिली।';

  @override
  String get related_in_order => 'क्रम से';

  @override
  String get related_same_story => 'वही कहानी';

  @override
  String get related_if_you_like => 'अगर यह पसंद है';

  @override
  String get related_you_are_here => 'आप यहाँ हैं';

  @override
  String get related_in_your_library => 'आपकी लाइब्रेरी में';

  @override
  String get related_seen => 'देखा हुआ';

  @override
  String get related_read => 'पढ़ा हुआ';

  @override
  String related_n_seen(int count) {
    return '$count देखे';
  }

  @override
  String related_n_read(int count) {
    return '$count पढ़े';
  }

  @override
  String get relation_sequel => 'सीक्वल';

  @override
  String get relation_prequel => 'प्रीक्वल';

  @override
  String get relation_parent => 'मूल कहानी';

  @override
  String get relation_side_story => 'साइड स्टोरी';

  @override
  String get relation_spin_off => 'स्पिन-ऑफ';

  @override
  String get relation_alternative => 'वैकल्पिक संस्करण';

  @override
  String get auto_library_update => 'स्वचालित लाइब्रेरी अपडेट';

  @override
  String get auto_library_update_never => 'कभी नहीं';

  @override
  String get auto_library_update_12_hours => 'प्रत्येक 12 घंटे में';

  @override
  String get auto_library_update_daily => 'दैनिक';

  @override
  String get auto_library_update_2_days => 'प्रत्येक 2 दिन में';

  @override
  String get auto_library_update_weekly => 'साप्ताहिक';

  @override
  String get auto_library_update_wifi_only => 'सिर्फ़ Wi-Fi पर';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'अपने-आप होने वाले अपडेट और बैकग्राउंड जाँच Wi-Fi का इंतज़ार करते हैं';

  @override
  String get library_update_restrictions => 'अपडेट के समय छोड़ें';

  @override
  String get library_update_skip_ended =>
      'समाप्त हो चुकी हैं और हर एपिसोड या अध्याय यहाँ है';

  @override
  String get library_update_skip_unread => 'अपठित अध्याय वाली सीरीज़';

  @override
  String get library_update_skip_not_started => 'शुरू न की गई सीरीज़';

  @override
  String get library_update_restrictions_subtitle =>
      'हर लाइब्रेरी अपडेट पर लागू होता है। जिन श्रेणियों में अपडेट छोड़ने के लिए सेट है, वे भी पूरी लाइब्रेरी अपडेट होने पर छोड़ दी जाती हैं। समाप्त हो चुके शीर्षक को भी महीने में एक बार देखा जाता है।';

  @override
  String get library_update_restrictions_none => 'कोई नहीं';

  @override
  String get padding => 'पैडिंग';

  @override
  String get page_mode => 'पेज मोड';

  @override
  String get single_page => 'एक पेज';

  @override
  String get double_page => 'दो पेज';

  @override
  String get speed => 'गति';

  @override
  String get speed_slider => 'गति स्लाइडर';

  @override
  String get speed_step => 'कदम';

  @override
  String get speed_slowest => 'सबसे धीमी';

  @override
  String get speed_fastest => 'सबसे तेज़';

  @override
  String get player_sleep => 'स्लीप';

  @override
  String sound_chapter_of(int current, int total) {
    return '$total में से अध्याय $current';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$total में से $left बाकी';
  }

  @override
  String get sound_text_add => 'इसका पाठ जोड़ें';

  @override
  String get sound_text_none => 'अभी कोई पाठ नहीं';

  @override
  String get sound_text_none_hint =>
      'ऑडियो के साथ रखी उसी नाम की सबटाइटल फ़ाइल अपने आप ले ली जाती है।';

  @override
  String get sound_text_back => 'आवाज़ पर लौटें';

  @override
  String get sound_text_bad => 'उस फ़ाइल में कोई पाठ नहीं मिला';

  @override
  String get sound_text_show => 'पाठ दिखाएँ';

  @override
  String get sound_text_cover => 'कवर दिखाएँ';

  @override
  String get sound_text_replace => 'पाठ बदलें';

  @override
  String get sound_text_remove => 'पाठ हटाएँ';

  @override
  String get sound_from_files => 'फ़ाइल्स से';

  @override
  String get sound_listen_elsewhere =>
      'वर्शन 26 या उसके बाद वाला iPhone या Mac किताब के EPUB या TXT के साथ सुन सकता है।';

  @override
  String get sound_listen_download => 'सुनने के लिए पहले ऑडियो डाउनलोड करें';

  @override
  String get sound_listening_this => 'यह अध्याय सुना जा रहा है';

  @override
  String sound_listening(int percent) {
    return 'सुना जा रहा है · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'भाषा तैयार हो रही है · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% सुना गया';
  }

  @override
  String get sound_listen_go_on => 'सुनना जारी रखें';

  @override
  String get sound_listen_stop => 'सुनना रोकें';

  @override
  String get sound_listen_no_match => 'इस आवाज़ में किताब के शब्द नहीं मिले';

  @override
  String get sound_listen_system => 'यह डिवाइस सुन नहीं सकता';

  @override
  String get sound_listen_language =>
      'यह डिवाइस किताब की भाषा में नहीं सुन सकता';

  @override
  String get sound_listen_model_failed => 'भाषा नहीं लाई जा सकी';

  @override
  String get sound_listen_sound => 'इस फ़ाइल की आवाज़ पढ़ी नहीं जा सकी';

  @override
  String get sound_listen_book_bad => 'वह किताब पढ़ी नहीं जा सकी';

  @override
  String get sound_listen_no_books =>
      'लाइब्रेरी या लोकल फ़ोल्डर में कोई EPUB या TXT किताब नहीं है';

  @override
  String get background_listening => 'एक किताब सुनी जा रही है';

  @override
  String get sound_position => 'स्थिति';

  @override
  String sound_left_in_book(String time) {
    return 'किताब में $time बाकी';
  }

  @override
  String sound_left_in_file(String time) {
    return 'इस फ़ाइल में $time बाकी';
  }

  @override
  String get more_settings => 'और सेटिंग्स';

  @override
  String get player_skip => 'स्किप';

  @override
  String get player_full => 'फ़ुल';

  @override
  String get theme_dark => 'गहरा';

  @override
  String get theme_light => 'हल्का';

  @override
  String get theme_black => 'काला';

  @override
  String get theme_sepia => 'सेपिया';

  @override
  String get decrease => 'घटाएं';

  @override
  String get increase => 'बढ़ाएं';

  @override
  String get chapter_swipe_actions => 'अध्याय स्वाइप क्रियाएं';

  @override
  String get chapter_swipe_start => 'दाएं स्वाइप करें';

  @override
  String get chapter_swipe_end => 'बाएं स्वाइप करें';

  @override
  String get chapter_swipe_toggle_bookmark => 'बुकमार्क टॉगल करें';

  @override
  String get chapter_swipe_toggle_read => 'पढ़ा गया टॉगल करें';

  @override
  String get chapter_swipe_download => 'डाउनलोड करें';

  @override
  String get chapter_swipe_disabled => 'अक्षम';

  @override
  String get update_errors => 'अपडेट त्रुटियाँ';

  @override
  String get no_update_errors => 'कोई अपडेट त्रुटि नहीं';

  @override
  String get clear_all => 'सब साफ़ करें';

  @override
  String get dismiss => 'बंद करें';

  @override
  String get previous_episode => 'पिछला एपिसोड';

  @override
  String get clear_logs => 'लॉग साफ़ करें';

  @override
  String get bold => 'बोल्ड';

  @override
  String get italic => 'इटैलिक';

  @override
  String get color_yellow => 'पीला';

  @override
  String get color_cyan => 'सियान';

  @override
  String get color_green => 'हरा';

  @override
  String get color_orange => 'नारंगी';

  @override
  String get continue_watching => 'देखना जारी रखें';

  @override
  String get search_your_anime => 'अपने एनीमे खोजें';

  @override
  String get category => 'श्रेणी';

  @override
  String get hidden_categories => 'छिपी श्रेणियाँ';

  @override
  String get new_category => 'नई श्रेणी';

  @override
  String get local => 'लोकल';

  @override
  String get tv_home_rows => 'पंक्तियाँ';

  @override
  String get genre_rows => 'शैली पंक्तियाँ';

  @override
  String get share_backup_file => 'Tabiyomi बैकअप साझा करें';

  @override
  String get close => 'बंद करें';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare बायपास प्रॉक्सी';

  @override
  String get custom_doh_url => 'कस्टम DoH URL';

  @override
  String get custom_doh_url_helper =>
      'DNS-over-HTTPS सर्वर का https पता, जैसे https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'केवल एनीमे टीवी लेआउट';

  @override
  String get anime_only_beta => 'केवल एनीमे (बीटा)';

  @override
  String get tv_home_beta => 'टीवी होम (बीटा)';

  @override
  String get tv_player_beta => 'टीवी प्लेयर (बीटा)';

  @override
  String get mark_as_read => 'पढ़ा हुआ चिह्नित करें';

  @override
  String get mark_as_unread => 'अपठित चिह्नित करें';

  @override
  String get mark_as_seen => 'देखा हुआ चिह्नित करें';

  @override
  String get mark_as_unseen => 'न देखा हुआ चिह्नित करें';

  @override
  String get mark_previous_as_seen => 'पिछले देखे हुए चिह्नित करें';

  @override
  String get mark_all_as_seen => 'सभी देखे हुए चिह्नित करें';

  @override
  String get marked_as_unread => 'अपठित चिह्नित';

  @override
  String get marked_as_seen => 'देखा हुआ चिह्नित';

  @override
  String get marked_as_unseen => 'अनदेखा चिह्नित';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक देखे हुए चिह्नित',
      one: '$count शीर्षक देखा हुआ चिह्नित',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक अनदेखे चिह्नित',
      one: '$count शीर्षक अनदेखा चिह्नित',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'बुकमार्क';

  @override
  String get remove_bookmark => 'बुकमार्क हटाएँ';

  @override
  String get previous_chapter => 'पिछला अध्याय';

  @override
  String get pin => 'पिन करें';

  @override
  String get unpin => 'अनपिन करें';

  @override
  String get go_forward => 'आगे जाएँ';

  @override
  String get invert_selection => 'चयन उलटें';

  @override
  String get select_between => 'बीच में चुनें';

  @override
  String get show_password => 'पासवर्ड दिखाएँ';

  @override
  String get hide_password => 'पासवर्ड छिपाएँ';

  @override
  String get always_on_top => 'हमेशा ऊपर';

  @override
  String get mute => 'म्यूट';

  @override
  String get unmute => 'अनम्यूट';

  @override
  String get exit_fullscreen => 'फ़ुलस्क्रीन से बाहर निकलें';

  @override
  String get play => 'चलाएँ';

  @override
  String get pause => 'रोकें';

  @override
  String get switch_tracker => 'ट्रैकर बदलें';

  @override
  String get rename => 'नाम बदलें';

  @override
  String get show_category => 'श्रेणी दिखाएँ';

  @override
  String get hide_category => 'श्रेणी छिपाएँ';

  @override
  String get skip_updates => 'लाइब्रेरी अपडेट करते समय छोड़ें';

  @override
  String get show_repository => 'रिपॉज़िटरी दिखाएँ';

  @override
  String get hide_repository => 'रिपॉज़िटरी छिपाएँ';

  @override
  String get repository_not_answering => 'जवाब नहीं दे रही';

  @override
  String get repositories_note =>
      'एक पता काफ़ी है: उसमें मंगा, एनीमे और उपन्यासों के लिए जो कुछ है, वह ब्राउज़ में दिखता है';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपडेट',
      one: '$count अपडेट',
    );
    return '$_temp0';
  }

  @override
  String get show => 'दिखाएँ';

  @override
  String get set_as_default => 'डिफ़ॉल्ट बनाएँ';

  @override
  String get change_display_mode => 'डिस्प्ले मोड बदलें';

  @override
  String get activity => 'गतिविधि';

  @override
  String get continue_reading => 'जारी रखें';

  @override
  String get show_continue_shelf => '“जारी रखें” वाली पंक्ति दिखाएँ';

  @override
  String get show_active_filters => 'सक्रिय फ़िल्टर दिखाएँ';

  @override
  String get excluded => 'शामिल नहीं';

  @override
  String get remove_filter => 'फ़िल्टर हटाएँ';

  @override
  String get current_chapter => 'वर्तमान अध्याय';

  @override
  String get current_episode => 'मौजूदा एपिसोड';

  @override
  String get series => 'सीरीज़';

  @override
  String get chapters_read => 'पढ़े गए अध्याय';

  @override
  String get read_or_seen => 'पढ़े या देखे';

  @override
  String get time_spent => 'बिताया समय';

  @override
  String get search_settings => 'सेटिंग खोजें';

  @override
  String get settings_changed_lately => 'हाल में बदली गईं';

  @override
  String reading_mode_for(String name) {
    return '$name के लिए पढ़ने का मोड';
  }

  @override
  String get use_default => 'डिफ़ॉल्ट इस्तेमाल करें';

  @override
  String default_manga_is(String name) {
    return 'मंगा का डिफ़ॉल्ट: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'लंबी स्ट्रिप का डिफ़ॉल्ट: $name';
  }

  @override
  String get set_default_manga => 'मंगा के लिए डिफ़ॉल्ट बनाएँ';

  @override
  String get set_default_strip => 'लंबी स्ट्रिप के लिए डिफ़ॉल्ट बनाएँ';

  @override
  String get is_default_manga => 'यह मंगा का डिफ़ॉल्ट है';

  @override
  String get is_default_strip => 'यह लंबी स्ट्रिप का डिफ़ॉल्ट है';

  @override
  String get reading_mode_manga => 'मंगा के लिए पढ़ने का मोड';

  @override
  String get reading_mode_strips => 'लंबी स्ट्रिप के लिए पढ़ने का मोड';

  @override
  String get reading_mode_strips_info =>
      'वेबटून, मनह्वा और बहुत लंबे पेज वाली दूसरी सामग्री के लिए';

  @override
  String get page_options => 'पेज के विकल्प';

  @override
  String get page_layout => 'पेज लेआउट और ज़ूम';

  @override
  String get all_reader_settings => 'सभी रीडर सेटिंग';

  @override
  String get undo => 'पूर्ववत करें';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इतिहास से $count हटाए गए',
      one: 'इतिहास से हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get view => 'देखें';

  @override
  String get page_color_white => 'सफ़ेद';

  @override
  String get page_color_black => 'काला';

  @override
  String get page_color_night => 'रात';

  @override
  String get page_color_sepia => 'सीपिया';

  @override
  String get page_color_coffee => 'कॉफ़ी';

  @override
  String get page_color_silver => 'चाँदी';

  @override
  String get page_color_graphite => 'ग्रेफ़ाइट';

  @override
  String get page_color_mist => 'धुंध';

  @override
  String get page_color_paper => 'कागज़';

  @override
  String get page_color_sky => 'आसमान';

  @override
  String get page_color_mint => 'पुदीना';

  @override
  String get page_color_honey => 'शहद';

  @override
  String next_episode_in(int seconds) {
    return 'अगला एपिसोड $seconds सेकंड में';
  }

  @override
  String get stay_on_this_episode => 'इसी एपिसोड पर रहें';

  @override
  String get got_it => 'समझ गए';

  @override
  String get gesture_brightness => 'चमक के लिए बाईं ओर ऊपर या नीचे स्लाइड करें';

  @override
  String get gesture_volume => 'वॉल्यूम के लिए दाईं ओर ऊपर या नीचे स्लाइड करें';

  @override
  String get gesture_double_tap_skip =>
      'पीछे या आगे जाने के लिए किसी तरफ़ दो बार टैप करें';

  @override
  String get gesture_drag_seek =>
      'वीडियो में आगे-पीछे जाने के लिए बगल में खींचें';

  @override
  String get gesture_long_press_speed => 'तेज़ करने के लिए दबाकर रखें';

  @override
  String get tap_to_continue => 'जारी रखने के लिए कहीं भी टैप करें';

  @override
  String get empty_library_hint =>
      'ब्राउज़ में कोई शीर्षक ढूँढें और लाइब्रेरी में जोड़ें।';

  @override
  String get resume_all_downloads => 'सभी डाउनलोड फिर शुरू करें';

  @override
  String get download_failed => 'विफल';

  @override
  String get download_subtitles_missing => 'सबटाइटल नहीं मिले';

  @override
  String get download_danmaku_missing => 'Danmaku नहीं मिला';

  @override
  String get download_extras_missing => 'सबटाइटल और danmaku नहीं मिले';

  @override
  String get download_all => 'सब डाउनलोड करें';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय कतार में',
      one: '$count अध्याय कतार में',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एपिसोड कतार में',
      one: '$count एपिसोड कतार में',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles शीर्षकों',
      one: '$titles शीर्षक',
    );
    return '$_temp0 के $chapters कतार में जोड़े गए';
  }

  @override
  String n_selected(int count) {
    return '$count चुने गए';
  }

  @override
  String get settings_appearance_summary => 'थीम, पैलेट, नेविगेशन, फ़ॉन्ट';

  @override
  String get settings_novel_reader_summary =>
      'फ़ॉन्ट, कंट्रोल, ज़ोर से पढ़ना, शब्द खोज';

  @override
  String get learning => 'सीखना';

  @override
  String get settings_learning_summary => 'वीडियो, मंगा और किताबों के शब्द';

  @override
  String get learning_videos => 'वीडियो';

  @override
  String get learning_tap_word => 'शब्द पर टैप करें';

  @override
  String get learning_tap_word_info => 'सबटाइटल में; वीडियो तब तक रुका रहता है';

  @override
  String get learning_line_buttons => 'वाक्य के बटन';

  @override
  String get learning_line_buttons_info =>
      'पिछला वाक्य, फिर से और अगला, बार में';

  @override
  String get learning_hidden_line => 'छिपा वाक्य';

  @override
  String get learning_hidden_line_info => 'दबाकर रखने तक ढका रहता है';

  @override
  String get learning_second_subtitle => 'दूसरा सबटाइटल';

  @override
  String get learning_plain_subtitles => 'नाम और [आवाज़ें] हटाएँ';

  @override
  String get learning_hold_bubble => 'संवाद को दबाकर रखें';

  @override
  String get learning_hold_bubble_info => 'उसके शब्द पढ़कर कार्ड खोलता है';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens इसके शब्द पढ़ता है, इसलिए पृष्ठ वहाँ भेजा जाता है';

  @override
  String get learning_picture_reader => 'शब्द पढ़ने वाला';

  @override
  String get learning_picture_reader_info =>
      'Google Lens को तस्वीर भेजी जाती है';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'यह iPhone',
      'ipad': 'यह iPad',
      'computer': 'यह कंप्यूटर',
      'other': 'यह डिवाइस',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'किताबें';

  @override
  String get learning_hard_words => 'कठिन शब्दों के ऊपर अर्थ';

  @override
  String get learning_hard_words_info =>
      'उन अंग्रेज़ी शब्दों के लिए जो आपके जाने शब्दों से कम चलते हैं';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'सबसे आम $countString शब्दों से आगे';
  }

  @override
  String get learning_story => 'यह कौन है, अब तक की कहानी';

  @override
  String get learning_story_info => 'आपके AI से पूछता है, केवल आपके पृष्ठ तक';

  @override
  String get learning_words => 'शब्द';

  @override
  String get settings_player_summary => 'प्लेबैक, उपशीर्षक, ऑडियो, डैनमाकू';

  @override
  String get settings_downloads_summary => 'जगह, लोकल फ़ोल्डर, स्टोरेज';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu और अन्य';

  @override
  String get settings_browse_summary => 'एक्सटेंशन, रिपॉज़िटरी, नेटवर्क';

  @override
  String get settings_security_summary => 'ऐप लॉक, सुरक्षित स्क्रीन';

  @override
  String get settings_about_summary => 'संस्करण, अपडेट, त्रुटि रिपोर्ट';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes मिनट बाकी';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'अभी लोड नहीं हुए: $names। लोड करने के लिए शीर्षक खोलें।';
  }

  @override
  String get group_playback => 'प्लेबैक';

  @override
  String get group_subtitles => 'उपशीर्षक';

  @override
  String get group_screen => 'स्क्रीन';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n से.';
  }

  @override
  String get group_network => 'नेटवर्क';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '$scheme से शुरू होने वाला URL दर्ज करें';
  }

  @override
  String get group_cleanup => 'सफ़ाई';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n शीर्षक और उनका इतिहास हटाएँ? इसे पलटा नहीं जा सकता।',
      one: '$n शीर्षक और उसका इतिहास हटाएँ? इसे पलटा नहीं जा सकता।',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'लाइब्रेरी रखरखाव';

  @override
  String get group_diagnostics => 'निदान';

  @override
  String get update_no_notes => 'कोई रिलीज़ नोट नहीं।';

  @override
  String update_download_failed(String error) {
    return 'डाउनलोड विफल: $error';
  }

  @override
  String get update_network_error => 'डाउनलोड करते समय नेटवर्क त्रुटि।';

  @override
  String get update_write_failed => 'APK फ़ाइल लिखी नहीं जा सकी।';

  @override
  String get update_installed_version => 'इंस्टॉल किया गया';

  @override
  String get update_new_version => 'नया संस्करण';

  @override
  String update_published(String date) {
    return '$date को प्रकाशित';
  }

  @override
  String get update_pre_release => 'प्री-रिलीज़';

  @override
  String get update_notes_features => 'नया';

  @override
  String get update_notes_fixes => 'सुधार';

  @override
  String get update_notes_other => 'बेहतरी';

  @override
  String get update_hint_install =>
      'ऐप अपडेट डाउनलोड करता है, फिर Android आपसे इंस्टॉलेशन की पुष्टि करने को कहता है। आपकी लाइब्रेरी जैसी है वैसी ही रहती है।';

  @override
  String get update_hint_browser =>
      'रिलीज़ पेज आपके ब्राउज़र में खुलता है: वहाँ से अपने सिस्टम की फ़ाइल डाउनलोड करके इंस्टॉल करें।';

  @override
  String get update_hint_ios =>
      'रिलीज़ पेज आपके ब्राउज़र में खुलता है: वहाँ से .ipa फ़ाइल डाउनलोड करें, फिर उसे साइन करके इंस्टॉल करें।';

  @override
  String get update_downloading => 'डाउनलोड हो रहा है…';

  @override
  String get update_installing => 'इंस्टॉलर खोला जा रहा है…';

  @override
  String get update_install_failed => 'इंस्टॉलर नहीं खुल सका।';

  @override
  String get update_browser_failed => 'ब्राउज़र नहीं खुल सका।';

  @override
  String get deselect_all => 'सारा चयन हटाएँ';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक अपडेट नहीं हो सके',
      one: '$count शीर्षक अपडेट नहीं हो सका',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'आरोही';

  @override
  String get sort_descending => 'अवरोही';

  @override
  String get not_downloaded => 'डाउनलोड नहीं हुआ';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक ट्रैक में',
      one: '$count शीर्षक ट्रैक में',
      zero: 'अभी कुछ ट्रैक नहीं',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'कोई ट्रैकर जुड़ा नहीं';

  @override
  String get no_tracker_connected_message =>
      'अपनी AniList, MyAnimeList या Kitsu सूचियाँ यहाँ देखें।';

  @override
  String get edit_metadata => 'मेटाडेटा संपादित करें';

  @override
  String get group_app => 'ऐप';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत',
      one: '$count स्रोत',
      zero: 'कोई स्रोत नहीं',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'चालू: टीवी रिमोट के लिए बना प्लेयर। बंद: मूल प्लेयर।';

  @override
  String get anime_only_beta_subtitle =>
      'पूरे ऐप में मंगा और उपन्यास छिपाएँ। सब दिखाने के लिए बंद करें।';

  @override
  String download_queue_start_failed(String error) {
    return 'डाउनलोड कतार शुरू नहीं हो सकी: $error';
  }

  @override
  String get group_interface => 'इंटरफ़ेस';

  @override
  String get group_navigation => 'नेविगेशन';

  @override
  String get tv_home_beta_subtitle =>
      'सपाट ग्रिड की जगह पंक्तियों वाला एनीमे होम (जारी रखें, नए एपिसोड, श्रेणियाँ)';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'वैकल्पिक FlareSolverr या Byparr पता';

  @override
  String get cloudflare_bypass_proxy_message =>
      'FlareSolverr या Byparr एंडपॉइंट। बंद करने के लिए खाली छोड़ें।';

  @override
  String get tap_zone_menu => 'मेनू';

  @override
  String get tap_zone_previous => 'पिछला';

  @override
  String get tap_zone_next => 'अगला';

  @override
  String get back_to_series => 'सीरीज़ पर वापस जाएँ';

  @override
  String get keyboard_shortcuts => 'कीबोर्ड शॉर्टकट';

  @override
  String get shortcut_previous_page => 'पिछला पेज';

  @override
  String get shortcut_next_page => 'अगला पेज';

  @override
  String get shortcut_toggle_bars => 'बार दिखाएँ या छिपाएँ';

  @override
  String get shortcut_zoom_in => 'ज़ूम इन';

  @override
  String get shortcut_zoom_out => 'ज़ूम आउट';

  @override
  String get shortcut_zoom_reset => 'पेज फ़िट करें';

  @override
  String get shortcut_wheel_zoom => 'माउस से ज़ूम करें';

  @override
  String get mouse_wheel => 'व्हील';

  @override
  String get shortcut_leave => 'रीडर छोड़ें';

  @override
  String get shortcut_show => 'ये शॉर्टकट दिखाएँ';

  @override
  String get color_red => 'लाल';

  @override
  String get color_blue => 'नीला';

  @override
  String get color_opacity => 'अपारदर्शिता';

  @override
  String get volume_keys_paging => 'वॉल्यूम बटन से पेज पलटें';

  @override
  String get volume_keys_paging_ios =>
      'पढ़ते समय वॉल्यूम आधे पर रखा जाता है ताकि दोनों बटन काम करें, और बाहर निकलने पर पहले जैसा हो जाता है।';

  @override
  String get volume_keys_inverted => 'वॉल्यूम बटन उलटें';

  @override
  String get reader_orientation => 'स्क्रीन ओरिएंटेशन';

  @override
  String get orientation_free => 'डिवाइस के अनुसार';

  @override
  String get orientation_portrait => 'पोर्ट्रेट';

  @override
  String get orientation_landscape => 'लैंडस्केप';

  @override
  String get screen_brightness => 'स्क्रीन की चमक';

  @override
  String get screen_brightness_system => 'सिस्टम के अनुसार';

  @override
  String get shortcut_play_pause => 'चलाएँ या रोकें';

  @override
  String shortcut_seek_back(int n) {
    return '$n सेकंड पीछे';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n सेकंड आगे';
  }

  @override
  String get shortcut_volume_up => 'वॉल्यूम बढ़ाएँ';

  @override
  String get shortcut_volume_down => 'वॉल्यूम घटाएँ';

  @override
  String get shortcut_mute => 'म्यूट या अनम्यूट';

  @override
  String shortcut_skip_intro(int n) {
    return 'इंट्रो छोड़ें ($n सेकंड)';
  }

  @override
  String get shortcut_previous_frame => 'पिछला फ़्रेम';

  @override
  String get shortcut_next_frame => 'अगला फ़्रेम';

  @override
  String get shortcut_shaders => 'Anime4K शेडर';

  @override
  String get shortcut_shaders_off => 'शेडर बंद';

  @override
  String get autoplay_next => 'अगला एपिसोड अपने-आप चलाएँ';

  @override
  String get autoplay_next_file => 'अगली फ़ाइल अपने-आप चलाएँ';

  @override
  String get autoplay_next_file_info => 'ऑडियोबुक में';

  @override
  String get next_file => 'अगली फ़ाइल';

  @override
  String get previous_file => 'पिछली फ़ाइल';

  @override
  String next_file_in(int seconds) {
    return 'अगली फ़ाइल $seconds सेकंड में';
  }

  @override
  String get stay_on_this_file => 'इसी फ़ाइल पर रहें';

  @override
  String get sleep_file_end => 'फ़ाइल के अंत पर';

  @override
  String get file_ended_early => 'फ़ाइल समय से पहले खत्म हो गई';

  @override
  String get audio_track => 'ऑडियो ट्रैक';

  @override
  String track_number(int number) {
    return 'ट्रैक $number';
  }

  @override
  String skip_time(String time) {
    return '$time स्किप करें';
  }

  @override
  String get back_and_forward => 'पीछे और आगे';

  @override
  String cast_unplayable_file(String device) {
    return '$device पर यह फ़ाइल नहीं चल सकी';
  }

  @override
  String cast_play_on(String device) {
    return '$device पर चलाएँ';
  }

  @override
  String get subtitle_preview_sample => 'सफ़र जारी है।';

  @override
  String get text_style => 'शैली';

  @override
  String get code_editor => 'कोड संपादक';

  @override
  String get code_view_code => 'कोड';

  @override
  String get code_view_test => 'परीक्षण';

  @override
  String get code_view_console => 'कंसोल';

  @override
  String get code_function => 'फ़ंक्शन';

  @override
  String get code_page => 'पेज';

  @override
  String get code_query => 'क्वेरी';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'चलाएँ';

  @override
  String get code_executing => 'चल रहा है…';

  @override
  String get code_no_result => 'अभी कोई परिणाम नहीं';

  @override
  String get code_no_result_message =>
      'कोई फ़ंक्शन चलाएँ और देखें कि वह क्या लौटाता है।';

  @override
  String get code_console => 'कंसोल';

  @override
  String get code_no_logs => 'अभी कोई लॉग नहीं';

  @override
  String get tv_empty_anime_library => 'आपकी एनीमे लाइब्रेरी खाली है';

  @override
  String get tv_empty_anime_library_hint =>
      'अपना होम भरने के लिए ब्राउज़ से एनीमे जोड़ें';

  @override
  String get browse_anime => 'एनीमे ब्राउज़ करें';

  @override
  String get no_episodes_yet => 'अभी कोई एपिसोड नहीं';

  @override
  String get filler => 'फ़िलर';

  @override
  String get trailer => 'ट्रेलर';

  @override
  String get obsolete => 'पुराना';

  @override
  String get group_reading => 'पढ़ना';

  @override
  String get group_reading_watching => 'पढ़ना और देखना';

  @override
  String get novel_reader => 'उपन्यास रीडर';

  @override
  String get all_languages => 'सभी भाषाएँ';

  @override
  String get read_count => 'पढ़े गए';

  @override
  String get watched_count => 'देखे गए';

  @override
  String get heard_count => 'सुना गया';

  @override
  String get unheard => 'अनसुना';

  @override
  String get source_code_error_title => 'इस स्रोत का कोड नहीं चला';

  @override
  String source_code_error_failed(String what) {
    return '$what विफल: स्क्रीन ने आगे बढ़ने के लिए वैकल्पिक मान अपनाया';
  }

  @override
  String get copy_error => 'कॉपी करें';

  @override
  String get error_copied => 'त्रुटि कॉपी की गई';

  @override
  String get no_categories_yet => 'अभी कोई श्रेणी नहीं';

  @override
  String get no_categories_yet_message =>
      'अपनी लाइब्रेरी को अपनी नाम दी और क्रमबद्ध की गई श्रेणियों में बाँटें।';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'रीडर और प्लेयर की कुंजियाँ बदलें';

  @override
  String get shortcut_reset_all => 'सभी शॉर्टकट रीसेट करें';

  @override
  String get shortcut_press_key =>
      'मौजूदा कुंजियाँ बदलने के लिए कोई कुंजी दबाएँ…';

  @override
  String shortcut_key_in_use(String action) {
    return 'पहले से उपयोग में: $action';
  }

  @override
  String get external_browser => 'बाहरी लिंक इससे खोलें';

  @override
  String get system_default => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get no_browsers_detected => 'कोई ब्राउज़र नहीं मिला';

  @override
  String get on_this_device => 'इस डिवाइस पर';

  @override
  String get local_tracking => 'इस डिवाइस पर ट्रैक करें';

  @override
  String get local_tracking_desc =>
      'बिना खाते के हर सीरीज़ की स्थिति, प्रगति, स्कोर और तिथियाँ यहीं रखता है। कुछ भी कहीं नहीं भेजा जाता। बंद करने पर सहेजी गई जानकारी बनी रहती है।';

  @override
  String get track_add_one => 'एक और';

  @override
  String get track_change_match => 'दूसरी प्रविष्टि लिंक करें';

  @override
  String get track_remove => 'यहाँ ट्रैक करना बंद करें';

  @override
  String get track_remove_local_msg =>
      'इसकी स्थिति, प्रगति, स्कोर और तिथियाँ इस डिवाइस से हटा दी जाएँगी';

  @override
  String update_from_repo(String repo) {
    return '$repo से';
  }

  @override
  String get update_from_other_repo => 'किसी दूसरी रिपॉज़िटरी से अपडेट करें?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name को $origin से इंस्टॉल किया गया था। संस्करण $version $other से आता है: इंस्टॉल होने के बाद $name अपने अपडेट $other से लेगा। केवल तभी आगे बढ़ें जब आपको उस रिपॉज़िटरी पर भरोसा हो।';
  }

  @override
  String get update_all_foreign => 'कुछ अपडेट किसी दूसरी रिपॉज़िटरी से आते हैं';

  @override
  String get update_all_foreign_msg =>
      'अपडेट होने के बाद ये एक्सटेंशन अपने अपडेट नई रिपॉज़िटरी से लेंगे। इन्हें तभी शामिल करें जब आपको उस पर भरोसा हो।';

  @override
  String get update_all_skip_foreign => 'केवल अपनी रिपॉज़िटरी से';

  @override
  String get device_sync => 'अपने डिवाइसों के बीच सिंक करें';

  @override
  String get device_sync_host_section => 'यह डिवाइस होस्ट के रूप में';

  @override
  String get device_sync_host => 'इस डिवाइस पर सिंक होस्ट करें';

  @override
  String get device_sync_host_info =>
      'आपके अन्य डिवाइस आपके लोकल नेटवर्क या Tailscale के ज़रिए, एन्क्रिप्टेड रूप में और केवल पेयर होने के बाद, इस डिवाइस से सिंक होते हैं। उन्हें सिंक करने देने के लिए इस डिवाइस पर ऐप खुला रखें।';

  @override
  String device_sync_host_running(String port) {
    return 'पोर्ट $port पर सुन रहा है';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'पोर्ट $taken इस्तेमाल में है, इसलिए होस्ट फ़िलहाल $port पर सुन रहा है। $taken पर लौटने पर पेयर किए गए डिवाइस उसे फिर ढूँढ लेंगे।';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'होस्ट शुरू नहीं हो सका: $error';
  }

  @override
  String get device_sync_add_device => 'डिवाइस जोड़ें';

  @override
  String get device_sync_paired_devices => 'पेयर किए गए डिवाइस';

  @override
  String get device_sync_no_paired => 'अभी तक कोई डिवाइस पेयर नहीं किया गया';

  @override
  String device_sync_paired_on(String date) {
    return '$date को पेयर किया गया';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get device_sync_forget_message =>
      'यह डिवाइस उसे तुरंत स्वीकार करना बंद कर देता है। वह बाद में नए QR कोड से फिर पेयर हो सकता है।';

  @override
  String get device_sync_join_section => 'किसी होस्ट से जुड़ें';

  @override
  String get device_sync_join_info =>
      'सिंक होस्ट करने वाले डिवाइस से, या अपने खुद के सिंक सर्वर से पेयर करें। कोई डिवाइस अपना QR कोड “डिवाइस जोड़ें” में दिखाता है।';

  @override
  String get device_sync_scan => 'होस्ट का QR कोड स्कैन करें';

  @override
  String get device_sync_paste => 'पेयरिंग लिंक पेस्ट करें';

  @override
  String get device_sync_link => 'पेयरिंग लिंक';

  @override
  String get device_sync_link_invalid => 'यह पेयरिंग लिंक नहीं है';

  @override
  String get device_sync_pair => 'पेयर करें';

  @override
  String get device_sync_link_title => 'इस डिवाइस से पेयर करें?';

  @override
  String device_sync_link_message(String host) {
    return 'आपकी लाइब्रेरी, इतिहास और सेटिंग्स $host के साथ साझा होंगी। केवल अपने किसी डिवाइस से ही पेयर करें।';
  }

  @override
  String history_sync_trouble(String date) {
    return '$date से सिंक काम नहीं कर रहा है';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, पेज $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, $total में से पेज $page';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, पढ़ा गया';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, देखा गया';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, अगला: $next';
  }

  @override
  String n_new(int count) {
    return 'नए: $count';
  }

  @override
  String next_named(String name) {
    return 'अगला: $name';
  }

  @override
  String get upcoming => 'आने वाले';

  @override
  String get tomorrow => 'कल';

  @override
  String get upcoming_episode => 'नया एपिसोड';

  @override
  String get upcoming_chapter => 'नया अध्याय';

  @override
  String release_out_not_at(String source) {
    return 'आ चुका है, $source पर अभी नहीं';
  }

  @override
  String get release_looking => 'खोज रहे हैं…';

  @override
  String get release_not_there => 'अभी वहाँ नहीं';

  @override
  String get release_there => 'वहाँ है';

  @override
  String get release_other_sources => 'अन्य स्रोत';

  @override
  String get release_no_other_source => 'किसी अन्य स्रोत में नहीं है';

  @override
  String get nothing_upcoming => 'अभी कुछ आने की उम्मीद नहीं';

  @override
  String get nothing_that_day => 'इस दिन कुछ नहीं';

  @override
  String get show_all_days => 'सभी दिन दिखाएँ';

  @override
  String get no_fixed_day => 'कोई तय दिन नहीं';

  @override
  String get no_dates_known => 'अभी तारीखें पता नहीं';

  @override
  String get around_this_day => 'इसी दिन के आसपास';

  @override
  String last_on(String date) {
    return 'पिछली बार $date को';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first और $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'लगभग हर $n दिन में',
      one: 'लगभग हर दिन',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'लगभग हर $n सप्ताह में',
      one: 'लगभग हर सप्ताह',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'लगभग हर $n महीने में',
      one: 'लगभग हर महीने',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'नए एपिसोड कब आते हैं';

  @override
  String get when_new_chapters => 'नए अध्याय कब आते हैं';

  @override
  String get release_worked_out => 'ऐप खुद पता लगाए';

  @override
  String release_weekly(String day) {
    return 'हर $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days $time बजे';
  }

  @override
  String release_from(String when, String source) {
    return '$when, $source के अनुसार।';
  }

  @override
  String release_from_only(String source) {
    return '$source के अनुसार।';
  }

  @override
  String release_calendar(String name) {
    return '$name के कैलेंडर';
  }

  @override
  String release_next(String list) {
    return 'अगला: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$date को $number';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, पिछले $count एपिसोड से अनुमान। उनमें से $kept उसी दिन आए';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, पिछले $count अध्यायों से अनुमान। उनमें से $kept उसी दिन आए';
  }

  @override
  String get release_chosen => 'मेरे चुने दिनों पर';

  @override
  String get release_none => 'आगे कुछ नहीं आएगा';

  @override
  String get release_none_info =>
      '‘आने वाले’ से हट जाता है और नई ख़बर के लिए जाँच नहीं होती';

  @override
  String get release_time => 'समय';

  @override
  String get release_any_time => 'किसी भी समय';

  @override
  String get release_how_often => 'कितनी बार';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'हर $n सप्ताह में',
      one: 'हर सप्ताह',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'हर $n सप्ताह में $day को';
  }

  @override
  String release_every_month(int n) {
    return 'हर महीने $n तारीख को';
  }

  @override
  String release_about(String time) {
    return 'लगभग $time';
  }

  @override
  String get release_seems_over => 'और कुछ आने की उम्मीद नहीं';

  @override
  String get device_sync_pairing =>
      'पेयर हो रहा है… होस्ट पर इस डिवाइस को स्वीकार करें';

  @override
  String get device_sync_paired => 'होस्ट से पेयर हो गया';

  @override
  String get device_sync_wrong_code =>
      'गलत कोड। होस्ट पर नया QR कोड दिखाएँ और फिर से कोशिश करें।';

  @override
  String get device_sync_refused =>
      'होस्ट ने इस डिवाइस को अस्वीकार कर दिया, या कोड की समय-सीमा समाप्त हो गई।';

  @override
  String get device_sync_closed =>
      'होस्ट अभी नए डिवाइस नहीं ले रहा है। होस्ट पर नया QR कोड दिखाएँ और फिर से कोशिश करें।';

  @override
  String get device_sync_closed_by_codes =>
      'पाँच गलत कोड के बाद पेयरिंग बंद कर दी गई।';

  @override
  String get device_sync_code_expired => 'इस कोड की समय-सीमा खत्म हो गई है।';

  @override
  String get device_sync_new_code => 'नया कोड';

  @override
  String get device_sync_unreachable =>
      'होस्ट तक नहीं पहुँच सका। दोनों डिवाइस एक ही नेटवर्क पर होने चाहिए।';

  @override
  String get device_sync_invite_info =>
      'दूसरे डिवाइस पर सेटिंग्स → बैकअप और सिंक → “सिंक → किसी डिवाइस या सर्वर से पेयर करें” खोलें और यह कोड स्कैन करें, या लिंक पेस्ट करें। यह एक बार, 5 मिनट तक काम करता है।';

  @override
  String get device_sync_copy_link => 'लिंक कॉपी करें';

  @override
  String get device_sync_link_copied => 'लिंक कॉपी किया गया';

  @override
  String get device_sync_no_network =>
      'यह डिवाइस किसी लोकल नेटवर्क पर नहीं है, इसलिए कोई अन्य डिवाइस उस तक नहीं पहुँच सकता।';

  @override
  String get device_sync_allow_title => 'इस डिवाइस को अनुमति दें?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\" इस डिवाइस के साथ सिंक करना चाहता है। अनुमति तभी दें जब यह आपका हो।';
  }

  @override
  String get device_sync_allow => 'अनुमति दें';

  @override
  String get device_sync_deny => 'अस्वीकार करें';

  @override
  String get device_sync_switch_title =>
      'यह डिवाइस किसके साथ सिंक करे, यह बदलें?';

  @override
  String device_sync_switch_message(String server) {
    return 'यह डिवाइस $server के साथ सिंक करना बंद कर देता है। कुछ भी हटाया नहीं जाता, न यहाँ न वहाँ।';
  }

  @override
  String device_sync_with_host(String server) {
    return '$server पर होस्ट के साथ सिंक किया गया';
  }

  @override
  String get device_sync_with_this_device =>
      'इस डिवाइस के होस्ट के साथ सिंक किया गया';

  @override
  String get device_sync_leave => 'होस्ट के साथ सिंक करना बंद करें';

  @override
  String get stop_syncing => 'सिंक बंद करें';

  @override
  String get device_sync_stop_host_title => 'होस्ट करना बंद करें?';

  @override
  String get stop_hosting => 'होस्टिंग बंद करें';

  @override
  String get device_sync_stop_host_message =>
      'जब तक यह फिर से चालू नहीं होता, आपके अन्य डिवाइस सिंक नहीं कर सकते। होस्ट ने जो संग्रहीत किया है वह इसी डिवाइस पर रहता है।';

  @override
  String get device_sync_scan_hint =>
      'कैमरे को होस्ट पर दिख रहे QR कोड की ओर करें';

  @override
  String get device_sync_no_camera => 'यहाँ कैमरा इस्तेमाल नहीं किया जा सकता';

  @override
  String get device_sync_camera_off => 'कैमरा की अनुमति बंद है';

  @override
  String sync_refused(String what) {
    return '$what के कारण सिंक अस्वीकार कर दिया गया। Tabiyomi और सिंक सर्वर को अपडेट करें, फिर से कोशिश करें।';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'ये आइटम सिंक करने के लिए बहुत लंबे हैं और छोड़ दिए गए: $items';
  }

  @override
  String get missing_chapters_title => 'अनुपलब्ध अध्याय';

  @override
  String get missing_episodes_title => 'अनुपलब्ध एपिसोड';

  @override
  String get missing_chapters_info =>
      'इस सीरीज़ के किसी भी अध्याय पर ये नंबर नहीं हैं। हो सकता है स्रोत में ये न हों, या उन्हें अलग तरह से क्रमांकित किया गया हो।';

  @override
  String get missing_episodes_info =>
      'इस सीरीज़ के किसी भी एपिसोड पर ये नंबर नहीं हैं। हो सकता है स्रोत में ये न हों, या उन्हें अलग तरह से क्रमांकित किया गया हो।';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अध्याय $numbers अनुपलब्ध हैं',
      one: 'अध्याय $numbers अनुपलब्ध है',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'अगला अध्याय $chapter है।';
  }

  @override
  String get warn_missing_chapters =>
      'अनुपलब्ध अध्यायों के बारे में चेतावनी दें';

  @override
  String get warn_missing_chapters_subtitle =>
      'अगले अध्याय पर जाने से पहले बताएँ कि वह कौन-से अध्याय नंबर छोड़ता है।';

  @override
  String get danmaku => 'डैनमाकू';

  @override
  String get danmaku_failed =>
      'टिप्पणियाँ लोड नहीं हुईं। फिर कोशिश के लिए टैप करें।';

  @override
  String get show_danmaku => 'डैनमाकू दिखाएँ';

  @override
  String get show_danmaku_subtitle =>
      'स्रोत या अन्य साइटों से तैरती टिप्पणियाँ';

  @override
  String get danmaku_outline => 'आउटलाइन';

  @override
  String get danmaku_outline_none => 'कोई नहीं';

  @override
  String get danmaku_size => 'आकार';

  @override
  String get danmaku_area => 'क्षेत्र';

  @override
  String get danmaku_density => 'घनत्व';

  @override
  String get danmaku_hide_spam => 'स्पैम छिपाएँ';

  @override
  String get danmaku_hide_types => 'टिप्पणी के प्रकार छिपाएँ';

  @override
  String get danmaku_scrolling => 'चलती';

  @override
  String get danmaku_top => 'ऊपर';

  @override
  String get danmaku_bottom => 'नीचे';

  @override
  String get danmaku_repeats => 'दोहराव';

  @override
  String get include_danmaku => 'डैनमाकू भी शामिल करें';

  @override
  String get downloading_file => 'फ़ाइल डाउनलोड हो रही है…';

  @override
  String get file_not_downloaded =>
      'फ़ाइल डाउनलोड नहीं हो सकी। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String book_file_missing(String folder) {
    return 'फ़ाइल “$folder” में नहीं है: इसे हटाया, नाम बदला या कहीं और ले जाया गया है।';
  }

  @override
  String local_title_missing(String folder) {
    return 'इसकी फ़ाइलें “$folder” में नहीं हैं: उन्हें हटाया, नाम बदला या कहीं और ले जाया गया है। आपकी प्रगति बनी हुई है।';
  }

  @override
  String get local_missing_badge => 'गायब';

  @override
  String get add_new_books_to => 'नई किताबें यहाँ जोड़ें';

  @override
  String get keep_books_downloaded_tip =>
      'जगह बचाने के लिए iCloud Drive की किताबें इस डिवाइस से हटाई जा सकती हैं और खोलने पर फिर डाउनलोड होती हैं। उन्हें यहीं रखने के लिए फ़ाइल ऐप में फ़ोल्डर को छूकर रखें और “डाउनलोड रखें” चुनें।';

  @override
  String book_not_added(String folder) {
    return '“$folder” तक पहुँच नहीं हो रही, इसलिए कुछ नहीं जोड़ा गया। सेटिंग्स, डाउनलोड और स्टोरेज में फ़ोल्डर फिर से चुनें।';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'इस डिवाइस पर नहीं: फ़ोल्डर “$folder” यहाँ सेट नहीं है। वह फ़ोल्डर जोड़ें जिसमें यह है, तो यह खुल जाएगी।';
  }

  @override
  String get book_still_downloading =>
      'iCloud अभी फ़ाइल डाउनलोड कर रहा है। कुछ देर में फिर कोशिश करें।';

  @override
  String get local_icloud_download_failed =>
      'iCloud यह किताब डाउनलोड नहीं कर सका। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String book_downloading(String name, String size) {
    return '$name डाउनलोड हो रही है ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name डाउनलोड हो रही है…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format किताबें समर्थित नहीं हैं: $message';
  }

  @override
  String get set_up_folders => 'फ़ोल्डर सेट करें';

  @override
  String get repick_folder => 'फ़ोल्डर फिर चुनें';

  @override
  String book_already_there(String names) {
    return 'आपके किताबों के फ़ोल्डर में पहले से है: $names';
  }

  @override
  String get import_volumes_title => 'एक ही शीर्षक के खंड?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'ये $count फ़ाइलें “$name” के खंड लगती हैं। इन्हें एक शीर्षक के रूप में जोड़ें, या अलग-अलग किताबें रखें।';
  }

  @override
  String get import_volumes_one => 'एक शीर्षक';

  @override
  String get import_volumes_separate => 'अलग किताबें';

  @override
  String delete_local_files_msg(String files) {
    return '$files इसके फ़ोल्डर से हटा दी जाएगी। यह फ़ोल्डर साझा करने वाले हर डिवाइस से हट जाएगी, और इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get added_to_library => 'लाइब्रेरी में जोड़ा गया';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count किताबें जोड़ी गईं',
      one: '$count किताब जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return '$name जोड़ी जा रही है…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name नहीं खुल सकी: $reason';
  }

  @override
  String get pick_folder_hint =>
      'चयन स्क्रीन में अपने मनचाहे फ़ोल्डर के अंदर जाएँ, फिर “खोलें” पर टैप करें';

  @override
  String get folders_unavailable => 'इस इंस्टॉल पर फ़ोल्डर नहीं चुने जा सकते';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'आपकी साइनिंग सेवा ने Tabiyomi को $signed के रूप में साइन किया है, जबकि ऐप की अपनी ID $bundle है। iOS ऐप को फ़ोल्डर और फ़ाइलें सीधे तभी खोलने देता है जब दोनों मेल खाएँ, इसलिए यहाँ फ़ोल्डर नहीं चुने जा सकते और फ़ाइल ऐप से Tabiyomi में किताब खोलना विफल होता है। इसकी जगह किताबें Tabiyomi के अपने फ़ोल्डर में रखें (फ़ाइल › मेरे iPhone पर › Tabiyomi › local), जिसे यह खुद पढ़ता है, या उन्हें इंपोर्ट से जोड़ें।';
  }

  @override
  String get show_in_files => 'फ़ाइल ऐप में दिखाएँ';

  @override
  String get remove_from_library => 'लाइब्रेरी से निकालें';

  @override
  String get delete_file_everywhere => 'फ़ाइल हर जगह से हटाएँ';

  @override
  String local_files_not_deleted(String titles) {
    return 'कुछ फ़ाइलें हटाई नहीं जा सकीं, इसलिए ये लाइब्रेरी में रहेंगे: $titles';
  }

  @override
  String get keep_on_this_device => 'इस डिवाइस पर रखें';

  @override
  String get also_delete_downloads => 'इनकी डाउनलोड की हुई फ़ाइलें भी हटाएँ';

  @override
  String get backup_restored => 'बैकअप पुनर्स्थापित हो गया';

  @override
  String get app_lock_turned_off_no_passcode =>
      'ऐप लॉक बंद है: इसे अनलॉक करने के लिए इस डिवाइस पर अब कोई पासकोड या बायोमेट्रिक नहीं है।';

  @override
  String get photos_access_denied =>
      'Tabiyomi को फ़ोटो में जोड़ने की अनुमति नहीं है। सेटिंग्स > निजता और सुरक्षा > फ़ोटो में अनुमति दें।';

  @override
  String get picture_not_saved => 'तस्वीर सहेजी नहीं जा सकी';

  @override
  String get picture_not_available => 'तस्वीर अभी लोड नहीं हुई है';

  @override
  String get downloads_stay_where_they_are =>
      'अब तक के डाउनलोड अपने मौजूदा फ़ोल्डर में ही रहेंगे। फ़ोल्डर के रहते ऐप उन्हें वहीं ढूँढता और हटाता रहेगा। नए डाउनलोड नए फ़ोल्डर में जाएँगे।';

  @override
  String get mark_previous_as_read => 'पिछले पढ़े हुए चिह्नित करें';

  @override
  String get already_downloaded_or_queued =>
      'पहले से डाउनलोड है या कतार में है';

  @override
  String get no_unread_to_download => 'डाउनलोड के लिए कुछ अपठित नहीं';

  @override
  String get no_unwatched_to_download => 'डाउनलोड के लिए कुछ अनदेखा नहीं';

  @override
  String get no_chapters => 'कोई अध्याय नहीं';

  @override
  String get no_episodes => 'कोई एपिसोड नहीं';

  @override
  String get no_chapters_match_filters => 'फ़िल्टर से कुछ मेल नहीं खाता';

  @override
  String get clear_filters => 'फ़िल्टर हटाएँ';

  @override
  String get pull_to_refresh_chapters =>
      'स्रोत से फिर पूछने के लिए नीचे खींचें।';

  @override
  String get device_sync_invite_failed =>
      'पेयरिंग शुरू नहीं हो सकी। पक्का करें कि यही डिवाइस होस्ट है, फिर कोशिश करें।';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker अपडेट नहीं हो सका। ऐप खुलने या नेटवर्क लौटने पर फिर भेजा जाएगा।';
  }

  @override
  String get tracker_not_sent_yet =>
      'प्रगति अभी नहीं भेजी गई: ऐप खुलने या नेटवर्क लौटने पर फिर भेजी जाएगी';

  @override
  String tracker_login_failed(String tracker) {
    return '$tracker में साइन इन नहीं हो सका। फिर कोशिश करें।';
  }

  @override
  String get shelf_search_results => 'खोज के नतीजे';

  @override
  String get shelf_continue_watching_series => 'सीरीज़ देखना जारी रखें';

  @override
  String get shelf_continue_watching_movies => 'फ़िल्में देखना जारी रखें';

  @override
  String get shelf_watchlist_series => 'वॉचलिस्ट की सीरीज़';

  @override
  String get shelf_watchlist_movies => 'वॉचलिस्ट की फ़िल्में';

  @override
  String get shelf_trending_series => 'ट्रेंडिंग सीरीज़';

  @override
  String get shelf_trending_movies => 'ट्रेंडिंग फ़िल्में';

  @override
  String get shelf_popular_series => 'लोकप्रिय सीरीज़';

  @override
  String get shelf_popular_movies => 'लोकप्रिय फ़िल्में';

  @override
  String get shelf_top_series => 'अब तक की शीर्ष सीरीज़';

  @override
  String get shelf_top_movies => 'अब तक की शीर्ष फ़िल्में';

  @override
  String get shelf_airing_series => 'प्रसारित हो रही सीरीज़';

  @override
  String get shelf_airing_anime => 'प्रसारित हो रहे एनीमे';

  @override
  String get shelf_popular_anime => 'लोकप्रिय एनीमे';

  @override
  String get shelf_upcoming_anime => 'आने वाले एनीमे';

  @override
  String get shelf_latest_anime => 'नवीनतम एनीमे';

  @override
  String get shelf_best_rated_anime => 'सबसे ज़्यादा रेटिंग वाले एनीमे';

  @override
  String get shelf_trending_anime => 'ट्रेंडिंग एनीमे';

  @override
  String get shelf_continue_reading => 'पढ़ना जारी रखें';

  @override
  String get shelf_popular_manga => 'लोकप्रिय मंगा';

  @override
  String get shelf_top_manga => 'शीर्ष मंगा';

  @override
  String get shelf_top_manhwa => 'शीर्ष मनह्वा';

  @override
  String get shelf_top_manhua => 'शीर्ष मनहुआ';

  @override
  String get shelf_upcoming_manga => 'आने वाले मंगा';

  @override
  String get shelf_trending_manga => 'ट्रेंडिंग मंगा';

  @override
  String get shelf_latest_manga => 'नवीनतम मंगा';

  @override
  String get shelf_best_rated_manga => 'सबसे ज़्यादा रेटिंग वाले मंगा';

  @override
  String get shelf_trending_novels => 'ट्रेंडिंग उपन्यास';

  @override
  String get shelf_popular_novels => 'लोकप्रिय उपन्यास';

  @override
  String get shelf_best_rated => 'सबसे ज़्यादा रेटिंग वाले';

  @override
  String get shelf_most_read => 'सबसे ज़्यादा पढ़े गए';

  @override
  String repositories_not_read(String names) {
    return 'पढ़ा नहीं जा सका: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'अपडेट हुए एक्सटेंशन: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'अपडेट नहीं हो सके: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'रिपॉज़िटरी फिर पढ़ने के लिए नीचे खींचें।';

  @override
  String get check_for_extension_updates_subtitle =>
      'ऐप खुलने पर रिपॉज़िटरी पढ़ता है। अभी पढ़ने के लिए एक्सटेंशन टैब पर नीचे खींचें।';

  @override
  String get android_proxy_description =>
      'वैकल्पिक: M-Extension-Server चला रहे डिवाइस का पता, ताकि Mihon एक्सटेंशन वहाँ चलें।';

  @override
  String get delete_cookies_message =>
      'इससे आप ऐप में इस स्रोत की वेबसाइट से साइन आउट हो जाएँगे।';

  @override
  String get uninstall_extension_detail =>
      'इसकी सेटिंग्स और साइन-इन हट जाएँगे। लाइब्रेरी के शीर्षक बने रहेंगे।';

  @override
  String get needs_page_tap_zones =>
      'इसे इस्तेमाल करने के लिए “पेज पलटने के लिए किनारों पर टैप करें” चालू करें।';

  @override
  String get auto_library_update_when =>
      'इतना समय बीतने पर, ऐप खुलने या वापस आने पर लाइब्रेरी में नए अध्याय जाँचता है। ऐप बंद रहते कभी नहीं चलता।';

  @override
  String get user_agent_reset_hint => 'डिफ़ॉल्ट पर लौटने के लिए खाली छोड़ें।';

  @override
  String get paused => 'रुका हुआ';

  @override
  String get queued => 'कतार में';

  @override
  String get download_empty_chapter => 'स्रोत ने खाली अध्याय भेजा';

  @override
  String get drag_to_reorder => 'क्रम बदलने के लिए खींचें';

  @override
  String get bar_mark_read => 'पढ़ा हुआ';

  @override
  String get bar_mark_unread => 'अपठित';

  @override
  String get bar_mark_seen => 'देखा हुआ';

  @override
  String get bar_mark_unseen => 'अनदेखा';

  @override
  String get bar_mark_previous => 'पिछले';

  @override
  String get bar_unbookmark => 'बुकमार्क हटाएँ';

  @override
  String get bar_buttons_title => 'बार के बटन';

  @override
  String get bar_buttons_help =>
      'क्रम बदलने के लिए खींचें। जो बंद हैं, वे ऊपर ⋮ में रहते हैं।';

  @override
  String get bar_buttons_help_player =>
      'क्रम बदलने के लिए खींचें। जो बंद हैं, वे सेटिंग्स में रहते हैं।';

  @override
  String get bar_buttons_help_remote =>
      'क्रम बदलने के लिए तीर कुंजियाँ इस्तेमाल करें। जो बंद हैं, वे ऊपर ⋮ में रहते हैं।';

  @override
  String get bar_names => 'बटनों के नीचे नाम';

  @override
  String get bar_names_info => 'रीडर और प्लेयर में';

  @override
  String get bar_always_there => 'हमेशा मौजूद';

  @override
  String get bar_pages => 'पेज';

  @override
  String get bar_mode => 'मोड';

  @override
  String get bar_crop => 'काटें';

  @override
  String get bar_double => 'दो पेज';

  @override
  String get bar_save_page => 'पेज सहेजें';

  @override
  String get bar_web => 'वेब';

  @override
  String reader_read_from(String group) {
    return '$group से पढ़ें';
  }

  @override
  String get reader_read_copy => 'दूसरी कॉपी पढ़ें';

  @override
  String get delete_all_downloads => 'सभी डाउनलोड हटाएँ';

  @override
  String get delete_all_downloads_message =>
      'हर डाउनलोड किया अध्याय और एपिसोड इस डिवाइस से हट जाएगा और डाउनलोड कतार खाली हो जाएगी। शीर्षक लाइब्रेरी में बने रहेंगे।';

  @override
  String get downloads_deleted => 'डाउनलोड हटाए गए';

  @override
  String get local_folders_read => 'लोकल फ़ोल्डर फिर पढ़े गए';

  @override
  String local_folder_overlap(String name) {
    return 'यह $name से ओवरलैप होता है, जो पहले से जोड़ा हुआ है।';
  }

  @override
  String local_folder_access_restored(String name) {
    return '$name की पहुँच फिर मिल गई।';
  }

  @override
  String get local_folder_cant_reach => 'पहुँच नहीं';

  @override
  String get local_folder_access_lost => 'पहुँच खो गई';

  @override
  String get local_folder_repick => 'फिर चुनें';

  @override
  String get local_folder_change_location => 'जगह बदलें';

  @override
  String get remove_local_folder => 'फ़ोल्डर निकालें';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक फ़ोल्डर दोबारा जोड़ने तक छिपे रहेंगे',
      one: '$count शीर्षक फ़ोल्डर दोबारा जोड़ने तक छिपा रहेगा',
      zero: 'कोई शीर्षक नहीं छिपेगा',
    );
    return 'आपकी फ़ाइलें वहीं रहेंगी। $_temp0।';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक',
      one: '$count शीर्षक',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'सभी';

  @override
  String get local_empty_no_folder => 'अभी कोई फ़ोल्डर नहीं';

  @override
  String get local_empty_no_folder_msg =>
      'अपनी किताबों, मंगा या एनीमे वाला फ़ोल्डर जोड़ें, या फ़ाइल ऐप से कोई फ़ाइल खोलें।';

  @override
  String get local_empty_no_titles => 'आपके फ़ोल्डरों में कुछ नहीं मिला';

  @override
  String get local_formats_novel =>
      'किताबें EPUB, MOBI, AZW3, FB2 और TXT फ़ाइलों से पढ़ी जाती हैं: अकेली फ़ाइल, या हर शीर्षक का एक फ़ोल्डर।';

  @override
  String get local_formats_novel_no_web =>
      'किताबें EPUB और TXT फ़ाइलों से पढ़ी जाती हैं: अकेली फ़ाइल, या हर शीर्षक का एक फ़ोल्डर। MOBI, AZW3 और FB2 समर्थित नहीं हैं।';

  @override
  String get local_formats_manga =>
      'हर शीर्षक अध्यायों का एक फ़ोल्डर है: छवि फ़ोल्डर, या CBZ, ZIP, CBT और TAR फ़ाइलें। छवियाँ JPG, PNG और WebP होती हैं।';

  @override
  String get local_formats_anime =>
      'हर शीर्षक वीडियो फ़ाइलों (MP4, MKV, MOV, AVI, FLV, WMV या MPEG) या ऑडियो फ़ाइलों का एक फ़ोल्डर है। एक फ़ाइल वाली ऑडियोबुक (M4B, MP3, M4A, AAC, OGG, Opus या FLAC) अकेली भी रह सकती है।';

  @override
  String get local_book_in_icloud =>
      'यह किताब अभी iCloud में है, इस डिवाइस पर नहीं।';

  @override
  String get local_book_in_icloud_short => 'iCloud में';

  @override
  String get local_book_cant_read => 'पढ़ी नहीं जा सकती';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name पढ़ी नहीं जा सकी: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders फ़ोल्डरों',
      one: '$folders फ़ोल्डर',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles शीर्षक',
      one: '$titles शीर्षक',
    );
    return '$_temp0 में $_temp1';
  }

  @override
  String get local_source_empty => 'अभी कुछ नहीं मिला';

  @override
  String get local_title_gone => 'वह शीर्षक अब आपके फ़ोल्डरों में नहीं है।';

  @override
  String local_folder_name_used(String name) {
    return '$name नाम का फ़ोल्डर पहले से है।';
  }

  @override
  String get local_folder_name_invalid => 'नाम में / या \\ नहीं हो सकता';

  @override
  String get details => 'विवरण';

  @override
  String get sync_pair_again =>
      'होस्ट अब इस डिवाइस को नहीं पहचानता। सेटिंग्स > बैकअप और सिंक में इस डिवाइस को होस्ट से फिर पेयर करें।';

  @override
  String get book_copy => 'कॉपी करें';

  @override
  String get book_highlight => 'हाइलाइट करें';

  @override
  String get book_note => 'नोट';

  @override
  String get book_go_to_note => 'नोट पर जाएँ';

  @override
  String get book_copied => 'कॉपी हो गया';

  @override
  String get book_lookup_copy_text => 'चुना गया टेक्स्ट कॉपी करें';

  @override
  String book_cannot_open(String message) {
    return 'यह किताब नहीं खुल सकती: $message';
  }

  @override
  String get book_cannot_open_now => 'यह किताब अभी नहीं खुल सकती।';

  @override
  String get book_format_not_supported =>
      'इस डिवाइस का रीडर केवल EPUB और TXT किताबें खोल सकता है। यहाँ पढ़ने के लिए किताब को EPUB में बदलें।';

  @override
  String get book_back => 'वापस';

  @override
  String book_back_to_page(String page) {
    return 'पेज $page पर वापस';
  }

  @override
  String get book_back_to_timer => 'जहाँ टाइमर शुरू हुआ था, वहाँ लौटें';

  @override
  String get bar_listen => 'सुनें';

  @override
  String get bar_rotate => 'घुमाएँ';

  @override
  String get bar_scroll => 'स्क्रॉल';

  @override
  String book_page(String page) {
    return 'पेज $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'अध्याय $number';
  }

  @override
  String get book_contents => 'विषय-सूची';

  @override
  String get book_bookmarks => 'बुकमार्क';

  @override
  String get book_highlights => 'हाइलाइट';

  @override
  String get book_look => 'थीम और सेटिंग्स';

  @override
  String book_page_of(String current, String total) {
    return '$total में से $current';
  }

  @override
  String book_chapter_of(String current, String total) {
    return '$total में से अध्याय $current';
  }

  @override
  String book_minutes_left(int count) {
    return 'अध्याय में $count मि॰ बाकी';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अध्याय में $count पेज बाकी',
      one: 'अध्याय में $count पेज बाकी',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'किताब में $time बाकी';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours घं॰ $minutes मि॰';
  }

  @override
  String get book_status_cycle => 'दूसरी प्रगति दिखाएँ';

  @override
  String get book_highlight_deleted => 'हाइलाइट हटाया गया';

  @override
  String get book_bookmark_removed => 'बुकमार्क हटाया गया';

  @override
  String get book_incognito_not_saved =>
      'गुप्त मोड: हाइलाइट और नोट सहेजे नहीं जाते।';

  @override
  String get book_underline => 'रेखांकित करें';

  @override
  String get book_color_yellow => 'पीला';

  @override
  String get book_color_green => 'हरा';

  @override
  String get book_color_blue => 'नीला';

  @override
  String get book_color_pink => 'गुलाबी';

  @override
  String get book_color_purple => 'बैंगनी';

  @override
  String get book_search_previous => 'पिछला नतीजा';

  @override
  String get book_search_next => 'अगला नतीजा';

  @override
  String book_search_position(int current, int total) {
    return '$total में से $current';
  }

  @override
  String get book_settings_reset => 'सेटिंग्स रीसेट हुईं';

  @override
  String get vocabulary_no_match => 'कोई सहेजा शब्द मेल नहीं खाता';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शब्द हटाए गए',
      one: 'शब्द हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'एक्सपोर्ट करें';

  @override
  String get book_no_bookmarks =>
      'अभी कोई बुकमार्क नहीं। पेज चिह्नित करने के लिए ऊपर बुकमार्क पर टैप करें।';

  @override
  String get book_no_highlights =>
      'अभी कोई हाइलाइट नहीं। हाइलाइट या नोट के लिए टेक्स्ट चुनें।';

  @override
  String get book_search_hint => 'इस किताब में खोजें';

  @override
  String book_go_to_page(String page) {
    return 'पेज $page पर जाएँ';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'अध्याय $number पर जाएँ';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नतीजे',
      one: '$count नतीजा',
      zero: 'कोई नतीजा नहीं',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'iOS शब्दकोश';

  @override
  String get book_translate_into => 'इसमें अनुवाद करें';

  @override
  String get book_second_language => 'दूसरी भाषा';

  @override
  String book_second_language_for(String language) {
    return 'पहले से $language वाले टेक्स्ट के लिए';
  }

  @override
  String get book_lookup => 'अर्थ देखें';

  @override
  String get book_device_language => 'डिवाइस की भाषा';

  @override
  String get book_lookup_speak => 'उच्चारण सुनें';

  @override
  String get book_lookup_save => 'शब्दावली में सहेजें';

  @override
  String get book_lookup_saved => 'शब्दावली में सहेजा गया';

  @override
  String get book_lookup_known => 'पहले से सहेजा है';

  @override
  String get book_lookup_saved_empty => 'बिना अर्थ के सहेजा गया';

  @override
  String get book_lookup_removed => 'शब्दावली से हटाया गया';

  @override
  String get book_lookup_try_part => 'इसका कोई हिस्सा खोजें:';

  @override
  String book_lookup_needs_download(String languages) {
    return '$languages के अनुवाद के लिए एक बार डाउनलोड ज़रूरी है, फिर यह ऑफ़लाइन चलता है।';
  }

  @override
  String get book_lookup_download => 'डाउनलोड करें';

  @override
  String book_lookup_downloading(String languages) {
    return 'इस डिवाइस पर अनुवाद के लिए $languages तैयार हो रही हैं';
  }

  @override
  String book_lookup_same(String language) {
    return 'यह पहले से $language में है। अनुवाद के लिए दूसरी भाषा चुनें।';
  }

  @override
  String get book_lookup_search_languages => 'भाषाएँ खोजें';

  @override
  String get book_lookup_on_device => 'इस डिवाइस पर';

  @override
  String get book_lookup_recent => 'हाल की';

  @override
  String get book_lookup_all => 'सभी भाषाएँ';

  @override
  String get book_chapter_slow => 'यह अध्याय लोड होने में बहुत समय ले रहा है।';

  @override
  String get book_lookup_instant => 'शब्द को देर तक दबाते ही कार्ड खोलें';

  @override
  String get book_lookup_edge => 'कार्ड की जगह';

  @override
  String get book_lookup_auto => 'ऑटो';

  @override
  String get book_lookup_top => 'ऊपर';

  @override
  String get book_lookup_bottom => 'नीचे';

  @override
  String get book_lookup_to_top => 'कार्ड ऊपर ले जाएँ';

  @override
  String get book_lookup_to_bottom => 'कार्ड नीचे ले जाएँ';

  @override
  String get book_lookup_in_sentence => 'इस वाक्य में';

  @override
  String get book_lookup_ask_meaning => 'AI से यहाँ इसका अर्थ पूछें';

  @override
  String get book_lookup_find => 'इस किताब में खोजें';

  @override
  String get book_lookup_remove => 'शब्दावली से हटाएँ';

  @override
  String get book_translate => 'अनुवाद करें';

  @override
  String get book_dictionary => 'शब्दकोश';

  @override
  String get book_translator => 'अनुवादक';

  @override
  String get book_lookup_translation => 'अनुवाद';

  @override
  String get book_lookup_back => 'वापस';

  @override
  String get book_pronunciation => 'उच्चारण';

  @override
  String book_lookup_similar(String words) {
    return 'मिलते-जुलते: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'किसी भी शब्दकोश में “$word” नहीं है।';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionary में “$word” की कोई प्रविष्टि नहीं।';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary तक पहुँच नहीं हो सकी। अपना कनेक्शन जाँचें।';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary ने अनुरोध अस्वीकार कर दिया।';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary ने जवाब दिया, पर उसे पढ़ा नहीं जा सका।';
  }

  @override
  String get book_offline_missing =>
      'ऑफ़लाइन शब्दकोश अभी इस डिवाइस पर नहीं है।';

  @override
  String book_lookup_phrase(String phrase) {
    return '$phrase का अर्थ देखें';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name को आपकी कुंजी चाहिए: इसे शब्द खोज सेटिंग्स में अनुवादक के तहत जोड़ें।';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name ने कुंजी अस्वीकार की$detail।';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: बहुत ज़्यादा अनुरोध, या कोटा खत्म हो गया$detail।';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name तक पहुँच नहीं हो सकी।';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name ने समय पर जवाब नहीं दिया।';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name $languages का अनुवाद नहीं कर सकता।';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name इसका अनुवाद नहीं कर सका$detail।';
  }

  @override
  String book_lookup_try(String name) {
    return '$name आज़माएँ';
  }

  @override
  String get book_lookup_not_saved => 'शब्द सहेजा नहीं जा सका।';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge अंग्रेज़ी–चीनी';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'द्विभाषी';

  @override
  String get book_dictionary_about_bing => 'द्विभाषी, उदाहरणों के साथ';

  @override
  String get book_dictionary_about_cambridge_zh =>
      'द्विभाषी, सीखने वालों के लिए';

  @override
  String get book_dictionary_about_offline => 'ऑफ़लाइन, द्विभाषी';

  @override
  String get book_dictionary_about_cambridge =>
      'सीखने वालों के लिए, स्तरों के साथ';

  @override
  String get book_dictionary_about_oxford => 'सीखने वालों के लिए';

  @override
  String get book_dictionary_about_longman => 'सीखने वालों के लिए';

  @override
  String get book_dictionary_about_google => 'छोटी परिभाषाएँ और पर्यायवाची';

  @override
  String get book_dictionary_about_vocabulary => 'आसान शब्दों में समझाया गया';

  @override
  String get book_dictionary_en => 'अंग्रेज़ी का शब्दकोश';

  @override
  String get book_dictionary_zh => 'चीनी का शब्दकोश';

  @override
  String get book_dictionaries => 'शब्दकोश';

  @override
  String get book_dictionary_other => 'अन्य भाषाओं का शब्दकोश';

  @override
  String get book_dictionaries_order_note =>
      'चालू किया पहला शब्दकोश जवाब देता है। उसमें प्रविष्टि न हो या उस तक पहुँच न हो, तो बाकी इसी क्रम में उसकी जगह लेते हैं।';

  @override
  String get book_offline_state_missing => 'डाउनलोड नहीं है';

  @override
  String get book_lookup_card_settings => 'कार्ड';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return '$dictionary में नहीं। $other से:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why $dictionary से:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return '$dictionaries से कोई जवाब नहीं।';
  }

  @override
  String get book_lookup_none_on => 'इस शब्द के सभी शब्दकोश बंद हैं।';

  @override
  String get book_lookup_did_you_mean => 'क्या आपका मतलब था:';

  @override
  String get book_dictionary_about_apple =>
      'Apple के, iOS सेटिंग्स में चालू किए हुए';

  @override
  String get book_dictionary_about_guifan => 'मानक चीनी, अंग्रेज़ी के साथ';

  @override
  String get book_dictionary_about_moedict => 'ताइवान का, पुराने शब्द भी';

  @override
  String get book_dictionary_about_hanying => 'द्विभाषी';

  @override
  String get book_dictionary_about_cedict =>
      'ऑफ़लाइन, द्विभाषी · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'विश्वकोश';

  @override
  String get book_dictionary_about_wiktionary => 'मुफ़्त, कई भाषाएँ';

  @override
  String get book_lookup_google => 'Google पर खोजें';

  @override
  String get book_translator_apple => 'Apple अनुवाद';

  @override
  String get book_translator_ai => 'AI मॉडल';

  @override
  String get book_translator_about_google => 'मुफ़्त, कुंजी की ज़रूरत नहीं';

  @override
  String get book_translator_about_apple =>
      'इस iPhone पर: टेक्स्ट इसी पर रहता है';

  @override
  String get book_translator_about_deepl =>
      'आपकी DeepL API कुंजी; मुफ़्त प्लान में हर महीने 500,000 अक्षर';

  @override
  String get book_translator_about_azure =>
      'आपकी Azure Translator कुंजी; मुफ़्त टियर में हर महीने 20 लाख अक्षर';

  @override
  String get book_translator_about_ai =>
      'वही सेवा जो AI से पूछें में है; यह भी बताती है कि यहाँ शब्द का क्या अर्थ है';

  @override
  String get book_translator_key => 'कुंजी';

  @override
  String get book_translator_region => 'क्षेत्र';

  @override
  String get book_translator_url => 'API पता';

  @override
  String get book_translator_model => 'मॉडल';

  @override
  String get book_translator_keys_stay =>
      'कुंजियाँ इस डिवाइस के सुरक्षित स्टोरेज में रहती हैं। वे सिंक नहीं होतीं, और सिर्फ़ पासवर्ड से लॉक किया बैकअप ही उन्हें साथ ले जा सकता है।';

  @override
  String get book_translator_show_key => 'कुंजी दिखाएँ';

  @override
  String get book_translator_hide_key => 'कुंजी छिपाएँ';

  @override
  String get book_translator_key_failed =>
      'इस डिवाइस पर कुंजी सहेजी नहीं जा सकी। यह ऐप बंद होने तक काम करेगी।';

  @override
  String get book_form_possessive => 'संबंधकारक';

  @override
  String get book_form_plural => 'बहुवचन';

  @override
  String get book_form_past => 'भूतकाल';

  @override
  String get book_form_past_participle => 'भूत कृदंत';

  @override
  String get book_form_ing => 'वर्तमान कृदंत';

  @override
  String get book_form_third => 'अन्य पुरुष एकवचन';

  @override
  String get book_form_comparative => 'तुलनात्मक रूप';

  @override
  String get book_form_superlative => 'उत्तमावस्था';

  @override
  String book_form_of(String kinds, String base) {
    return '$base का $kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base का एक रूप';
  }

  @override
  String get book_lookup_more => 'और';

  @override
  String get book_lookup_less => 'कम';

  @override
  String get book_offline_dictionary => 'ऑफ़लाइन शब्दकोश';

  @override
  String book_offline_delete_msg(String size) {
    return 'ऑफ़लाइन शब्दकोश हटाएँ? इस्तेमाल के लिए इसे फिर डाउनलोड करना होगा ($size)।';
  }

  @override
  String get book_offline_delete_failed => 'शब्दकोश हटाया नहीं जा सका।';

  @override
  String book_offline_download(String size) {
    return 'डाउनलोड करें ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'डाउनलोड हो रहा है… $percent%';
  }

  @override
  String get book_offline_failed => 'शब्दकोश डाउनलोड नहीं हो सका।';

  @override
  String get book_auto_slower => 'धीमा';

  @override
  String get book_auto_faster => 'तेज़';

  @override
  String book_auto_wpm(int words) {
    return '$words शब्द/मिनट';
  }

  @override
  String get book_translate_paragraphs => 'पैराग्राफ़ के नीचे अनुवाद';

  @override
  String get book_translate_paragraphs_about =>
      'शब्द खोज के लिए चुने अनुवादक से';

  @override
  String get book_search_all_chapters => 'सभी अध्यायों में खोजें';

  @override
  String get book_search_opened_only =>
      'केवल डाउनलोड और खोले गए अध्याय खोजे गए; बाकी स्रोत से लाए जाते हैं';

  @override
  String get book_pictures => 'तस्वीरें';

  @override
  String book_picture_number(int number) {
    return 'तस्वीर $number';
  }

  @override
  String get book_no_pictures => 'इस किताब में कोई तस्वीर नहीं।';

  @override
  String get book_no_pictures_opened =>
      'अब तक खोले गए अध्यायों में कोई तस्वीर नहीं।';

  @override
  String get book_pictures_all_chapters => 'सभी अध्यायों में देखें';

  @override
  String get book_pictures_opened_only =>
      'सिर्फ़ अब तक खोले गए अध्यायों में देखा गया; बाकी स्रोत से लाने होंगे';

  @override
  String get book_show_in_book => 'किताब में दिखाएँ';

  @override
  String get vocabulary => 'शब्दावली';

  @override
  String get vocabulary_empty =>
      'किताब के शब्द कार्ड से सहेजे शब्द यहाँ दिखते हैं।';

  @override
  String get vocabulary_go_to_place => 'उस जगह जाएँ';

  @override
  String get vocabulary_book_gone => 'वह किताब अब आपकी लाइब्रेरी में नहीं है।';

  @override
  String get vocabulary_all_books => 'सभी किताबें';

  @override
  String get vocabulary_review => 'दोहराएँ';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count शब्द',
      one: 'आज $count शब्द',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'अभी कुछ बाकी नहीं';

  @override
  String vocabulary_review_waits(String when) {
    return 'अभी कुछ बाकी नहीं · अगली बार $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'अगली बार $when';
  }

  @override
  String get vocabulary_when_later => 'आज बाद में';

  @override
  String get vocabulary_when_tomorrow => 'कल';

  @override
  String vocabulary_when_day(String day) {
    return '$day को';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count बाकी',
      one: 'आज $count बाकी',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'उत्तर दिखाएँ';

  @override
  String get review_again => 'फिर से';

  @override
  String get review_hard => 'कठिन';

  @override
  String get review_good => 'अच्छा';

  @override
  String get review_easy => 'आसान';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'आज का पूरा हुआ';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शब्द दोहराए गए',
      one: '$count शब्द दोहराया गया',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'दस और';

  @override
  String get anki_add => 'Anki में जोड़ें';

  @override
  String get anki_export => 'Anki के लिए एक्सपोर्ट करें';

  @override
  String get anki_added => 'Anki में जोड़ा गया';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए शब्द भेजें',
      one: '$count नया शब्द भेजें',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शब्द Anki में भेजे गए',
      one: '$count शब्द Anki में भेजा गया',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Anki में अपडेट किया गया';

  @override
  String get anki_connect_missing =>
      'कार्ड जोड़ने के लिए AnkiConnect ऐड-ऑन वाला Anki खोलें।';

  @override
  String get anki_mobile_missing =>
      'कार्ड जोड़ने के लिए AnkiMobile इंस्टॉल करें।';

  @override
  String anki_failed(String error) {
    return 'Anki ने कार्ड नहीं लिया: $error';
  }

  @override
  String get anki_settings => 'Anki कार्ड';

  @override
  String get anki_button => 'एक टैप में कार्ड';

  @override
  String get anki_button_info =>
      'शब्द कार्ड का एक बटन उसे तुरंत Anki में जोड़ता है';

  @override
  String get anki_word_audio => 'शब्द का ऑडियो';

  @override
  String get anki_picture => 'तस्वीर';

  @override
  String get anki_deck => 'डेक';

  @override
  String get anki_note_type => 'नोट का प्रकार';

  @override
  String get anki_front_field => 'आगे का फ़ील्ड';

  @override
  String get anki_back_field => 'पीछे का फ़ील्ड';

  @override
  String get anki_profile => 'AnkiMobile प्रोफ़ाइल (वैकल्पिक)';

  @override
  String local_scan_failed(String error) {
    return 'आपका किताबों का फ़ोल्डर पढ़ा नहीं जा सका: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'आपकी लाइब्रेरी सहेजी नहीं जा सकी: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count किताबें अभी iCloud में हैं: उनके अध्याय Wi-Fi पर, या उन्हें खोलने पर आएँगे',
      one:
          '$count किताब अभी iCloud में है: उसके अध्याय Wi-Fi पर, या उसे खोलने पर आएँगे',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names पढ़ी नहीं जा सकीं: खराब हैं, या DRM से लॉक हैं';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names नहीं खुल सके: शायद फ़ोल्डर कहीं और चला गया है, या उसकी ड्राइव या iCloud तक पहुँच नहीं रही';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names नहीं खुल सकता: फ़ोल्डर तक अब पहुँच नहीं है। इसे फिर से चुनें।';
  }

  @override
  String get book_note_hint => 'नोट जोड़ें';

  @override
  String get book_finished => 'आप अंत तक पहुँच गए';

  @override
  String book_next(String name) {
    return 'अगली: $name';
  }

  @override
  String get book_theme_auto => 'ऑटो';

  @override
  String get book_theme_white => 'सफ़ेद';

  @override
  String get book_theme_paper => 'कागज़';

  @override
  String get book_theme_calm => 'शांत';

  @override
  String get book_theme_focus => 'फ़ोकस';

  @override
  String get book_theme_quiet => 'सौम्य';

  @override
  String get book_theme_night => 'रात';

  @override
  String get book_theme_custom => 'कस्टम';

  @override
  String get book_font => 'फ़ॉन्ट';

  @override
  String get book_font_original => 'मूल';

  @override
  String get book_font_zh => 'चीनी किताबों का फ़ॉन्ट';

  @override
  String book_font_delete_msg(String size) {
    return 'यह फ़ॉन्ट हटाएँ? इस्तेमाल के लिए इसे फिर डाउनलोड करना होगा ($size)।';
  }

  @override
  String get book_font_failed => 'फ़ॉन्ट डाउनलोड नहीं हो सका।';

  @override
  String get book_view => 'दृश्य';

  @override
  String get book_view_books => 'किताबों का दृश्य';

  @override
  String get book_view_web => 'वेब उपन्यासों का दृश्य';

  @override
  String get book_view_pages => 'पेज';

  @override
  String get book_view_scroll => 'स्क्रोल';

  @override
  String get book_stop_at_chapter_ends => 'अध्याय के अंत पर रुकें';

  @override
  String get book_page_turn => 'पेज पलटना';

  @override
  String get book_turn_slide => 'स्लाइड';

  @override
  String get book_turn_curl => 'मोड़';

  @override
  String get book_turn_fade => 'फ़ेड';

  @override
  String get book_turn_none => 'कोई नहीं';

  @override
  String get book_two_pages => 'चौड़ी स्क्रीन पर दो पेज साथ-साथ';

  @override
  String get book_taps => 'टैप';

  @override
  String get book_taps_margins => 'हाशिए से पलटें';

  @override
  String get book_taps_forward => 'दोनों ओर से आगे';

  @override
  String get book_taps_none => 'सिर्फ़ कंट्रोल';

  @override
  String get book_layout => 'लेआउट';

  @override
  String get book_line_spacing => 'पंक्ति अंतर';

  @override
  String get book_as_book => 'किताब जैसा';

  @override
  String get book_margins => 'हाशिए';

  @override
  String get book_line_length => 'पंक्ति की लंबाई';

  @override
  String get book_character_spacing => 'अक्षर अंतर';

  @override
  String get book_word_spacing => 'शब्द अंतर';

  @override
  String get book_paragraphs => 'पैराग्राफ़';

  @override
  String get book_paragraphs_indent => 'इंडेंट वाले';

  @override
  String get book_paragraphs_spaced => 'अंतर वाले';

  @override
  String get book_justify => 'टेक्स्ट जस्टिफ़ाई करें';

  @override
  String get book_hyphenate => 'हाइफ़न से शब्द तोड़ें';

  @override
  String get book_bold => 'बोल्ड टेक्स्ट';

  @override
  String get book_publisher_styles => 'किताब का डिज़ाइन';

  @override
  String get book_horizontal_text => 'क्षैतिज टेक्स्ट';

  @override
  String get book_vertical_text => 'लंबवत लेखन';

  @override
  String get book_marks => 'निशान';

  @override
  String get book_no_marks =>
      'अभी कुछ चिह्नित नहीं है। ऊपर बुकमार्क पर टैप करें, या हाइलाइट करने के लिए पाठ चुनें।';

  @override
  String get book_no_notes => 'अभी कोई नोट नहीं है। जोड़ने के लिए पाठ चुनें।';

  @override
  String book_note_line(String note) {
    return 'नोट: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return '$total में से पृष्ठ $page';
  }

  @override
  String get book_other_buttons => 'अन्य बटन';

  @override
  String get book_jump_title => 'यहाँ जाएँ';

  @override
  String get book_jump_page => 'पृष्ठ';

  @override
  String get book_jump_chapter => 'अध्याय';

  @override
  String get book_jump_percent => 'प्रतिशत';

  @override
  String get book_line_guide => 'पंक्ति गाइड';

  @override
  String get book_status_line => 'स्थिति पंक्ति';

  @override
  String get book_show_page => 'पेज संख्या';

  @override
  String get book_show_place => 'पेज या अध्याय संख्या';

  @override
  String get book_show_pages_left => 'अध्याय में बचे पेज';

  @override
  String get book_show_time_left => 'अध्याय में बचा समय';

  @override
  String get book_show_percent => 'किताब का प्रतिशत';

  @override
  String get book_read_aloud => 'ज़ोर से पढ़ें';

  @override
  String get book_nothing_to_read => 'यहाँ ज़ोर से पढ़ने को कुछ नहीं';

  @override
  String get book_sleep_timer => 'स्लीप टाइमर';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes मि॰';
  }

  @override
  String get book_sleep_chapter_end => 'अध्याय के अंत पर';

  @override
  String get sleep_episode_end => 'एपिसोड के अंत पर';

  @override
  String get sleep_timer_paused => 'स्लीप टाइमर ने रोक दिया';

  @override
  String sleep_timer_again(String length) {
    return 'स्लीप टाइमर फिर से सेट हुआ: $length';
  }

  @override
  String get sleep_time_left => 'बाकी समय';

  @override
  String get sleep_set_for => 'सेट किया';

  @override
  String get sleep_stops_at => 'रुकने का समय';

  @override
  String sleep_stops_at_time(String time) {
    return '$time पर रुकेगा';
  }

  @override
  String get sleep_or_at_end => 'या इसके अंत पर रुकें';

  @override
  String get sleep_this_chapter => 'यह अध्याय';

  @override
  String get sleep_this_file => 'यह फ़ाइल';

  @override
  String get sleep_this_episode => 'यह एपिसोड';

  @override
  String get sleep_the_book => 'किताब';

  @override
  String get sleep_whole_book => 'पूरी किताब';

  @override
  String sleep_in(String time) {
    return '$time में';
  }

  @override
  String get tts_back_to_voice => 'पढ़े जा रहे टेक्स्ट पर लौटें';

  @override
  String get tts_voice_automatic => 'अपने-आप';

  @override
  String get tts_voice_system => 'सिस्टम की आवाज़';

  @override
  String get book_voice => 'आवाज़';

  @override
  String get book_voice_premium => 'प्रीमियम';

  @override
  String get book_voice_enhanced => 'उन्नत';

  @override
  String get book_voice_download => 'Apple की बेहतर आवाज़ पाएँ';

  @override
  String get book_voice_download_how =>
      'Tabiyomi से बाहर आकर iOS की अपनी सेटिंग्स (ग्रे गियर) खोलें, फिर सुलभता › पढ़ें और बोलें › आवाज़ें। भाषा चुनें और “उन्नत” या “प्रीमियम” वाली कोई आवाज़ डाउनलोड करें। फिर वह यहाँ दिखेगी।';

  @override
  String get speech_rules => 'उच्चारण के नियम';

  @override
  String get speech_rules_empty =>
      'नियम से कोई नाम, शब्द या पढ़त उस रूप में बदल जाती है जैसे उसे बोला जाना चाहिए, किसी भी आवाज़ के पढ़ने से पहले।';

  @override
  String get speech_rule_add => 'नियम जोड़ें';

  @override
  String get speech_rule_edit => 'नियम संपादित करें';

  @override
  String get speech_rule_find => 'खोजें';

  @override
  String get speech_rule_replace => 'इसकी जगह बोलें';

  @override
  String get speech_rule_regex => 'रेगुलर एक्सप्रेशन';

  @override
  String get speech_rule_sample => 'नमूना वाक्य';

  @override
  String get speech_rule_silent => 'बोला नहीं जाता';

  @override
  String speech_rule_sounds(String text) {
    return 'ऐसे बोला जाता है: $text';
  }

  @override
  String get speech_rule_deleted => 'नियम हटाया गया';

  @override
  String get removed_from_library => 'लाइब्रेरी से निकाला गया';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक लाइब्रेरी से निकाले गए',
      one: '$count शीर्षक लाइब्रेरी से निकाला गया',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'लाइब्रेरी से निकाला गया, इंपोर्ट की हुई फ़ाइलें भी';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक पढ़े हुए चिह्नित',
      one: '$count शीर्षक पढ़ा हुआ चिह्नित',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक अपठित चिह्नित',
      one: '$count शीर्षक अपठित चिह्नित',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'इस श्रेणी में अभी कुछ नहीं';

  @override
  String get empty_category_hint =>
      'लाइब्रेरी में किसी शीर्षक को दबाए रखकर चुनें, फिर उसकी श्रेणियाँ तय करें।';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles शीर्षकों',
      one: '$titles शीर्षक',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 में $chapters नए अध्याय',
      one: '$chapters नया अध्याय',
      zero: 'कोई नया अध्याय नहीं',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles शीर्षकों',
      one: '$titles शीर्षक',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$_temp0 में $chapters नए एपिसोड',
      one: '$chapters नया एपिसोड',
      zero: 'कोई नया एपिसोड नहीं',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक आपकी अपडेट सेटिंग्स के कारण छोड़े गए',
      one: '$count शीर्षक आपकी अपडेट सेटिंग्स के कारण छोड़ा गया',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'अपडेट की त्रुटियाँ साफ़ की गईं';

  @override
  String get scale_type_fill_screen => 'स्क्रीन भरें';

  @override
  String get scale_type_shrink => 'सिर्फ़ छोटा करें';

  @override
  String get danmaku_outline_thin => 'पतली';

  @override
  String get danmaku_outline_thick => 'मोटी';

  @override
  String get danmaku_no_outline => 'आउटलाइन नहीं';

  @override
  String get player_finding_video => 'वीडियो खोजा जा रहा है';

  @override
  String get player_other_servers => 'दूसरा सर्वर आज़माएँ';

  @override
  String get player_release_to_cancel => 'रद्द करने के लिए छोड़ें';

  @override
  String get player_video_failed => 'यह वीडियो लोड नहीं हुआ';

  @override
  String player_video_failed_from(String source) {
    return '$source से वीडियो लोड नहीं हुआ';
  }

  @override
  String get danmaku_no_limit => 'कोई सीमा नहीं';

  @override
  String get danmaku_white => 'सभी सफ़ेद';

  @override
  String get reload_chapter => 'अध्याय फिर लोड करें';

  @override
  String get downloads_disk_full => 'स्टोरेज कम है। डाउनलोड रुके हुए हैं।';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय कतार में। डाउनलोड रुके हुए हैं।',
      one: '$count अध्याय कतार में। डाउनलोड रुके हुए हैं।',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एपिसोड कतार में। डाउनलोड रुके हुए हैं।',
      one: '$count एपिसोड कतार में। डाउनलोड रुके हुए हैं।',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'पिछला बैकअप';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels उपन्यास',
      one: '$novels उपन्यास',
    );
    return 'आपकी लाइब्रेरी में अभी $manga मंगा, $anime एनीमे, $_temp0 हैं।';
  }

  @override
  String get device_sync_leave_message =>
      'यहाँ या वहाँ कुछ नहीं हटेगा। इस बीच आप यहाँ जो हटाएँगे, वह इस डिवाइस के दोबारा जुड़ने पर लौट आएगा।';

  @override
  String get sync_between_devices => 'आपके डिवाइसों के बीच';

  @override
  String get sync_through_storage => 'आपके अपने स्टोरेज के ज़रिए';

  @override
  String get sync_pair_with => 'किसी डिवाइस या सर्वर से पेयर करें';

  @override
  String get sync_pair_with_summary => 'उसका कोड स्कैन करें या लिंक पेस्ट करें';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'दूसरों को इस $_temp0 से पेयर होने दें';
  }

  @override
  String get sync_let_others_summary =>
      'ऐप खुला रहने तक लाइब्रेरी इसी के पास रहती है';

  @override
  String get webdav_summary => 'Nextcloud, NAS, आपका अपना सर्वर';

  @override
  String get webdav_address => 'पता';

  @override
  String get webdav_address_invalid => 'यह कोई पता नहीं है';

  @override
  String get webdav_change => 'पता बदलें';

  @override
  String get webdav_connect => 'कनेक्ट करें';

  @override
  String sync_with_name(String name) {
    return '$name के साथ';
  }

  @override
  String get sync_other_way => 'दूसरे तरीक़े से सिंक करें';

  @override
  String get sync_stop_storage_message =>
      'यहाँ या स्टोरेज में कुछ भी नहीं हटाया जाता।';

  @override
  String get storage_away => 'स्टोरेज तक नहीं पहुँच पा रहे';

  @override
  String get storage_away_help => 'कनेक्शन और पता जाँचें।';

  @override
  String get storage_certificate =>
      'यह डिवाइस उसके सर्टिफ़िकेट पर भरोसा नहीं करता।';

  @override
  String get storage_sign_in => 'नाम या पासवर्ड ग़लत है।';

  @override
  String get storage_forbidden => 'इस खाते से वहाँ फ़ाइलें नहीं रखी जा सकतीं।';

  @override
  String get storage_not_found => 'इस पते पर कुछ नहीं है।';

  @override
  String get storage_not_webdav => 'यह पता WebDAV की तरह जवाब नहीं देता।';

  @override
  String get storage_conflict => 'स्टोरेज फ़ाइल वहाँ नहीं रख सका। पता जाँचें।';

  @override
  String get storage_locked =>
      'स्टोरेज की एक फ़ाइल लॉक है। बाद में फिर कोशिश करें।';

  @override
  String get storage_full => 'स्टोरेज भर गया है।';

  @override
  String get storage_other => 'स्टोरेज ने त्रुटि के साथ जवाब दिया।';

  @override
  String storage_file_damaged(String device) {
    return 'स्टोरेज में $device की एक फ़ाइल ख़राब है और छोड़ दी गई।';
  }

  @override
  String storage_file_newer(String device) {
    return '$device पर Tabiyomi का नया संस्करण है। उसका भेजा हुआ लेने के लिए इसे अपडेट करें।';
  }

  @override
  String get storage_device_unnamed => 'दूसरा डिवाइस';

  @override
  String get storage_devices_none =>
      'यहाँ अभी किसी डिवाइस ने सिंक नहीं किया है';

  @override
  String get storage_forget_message =>
      'उसकी फ़ाइलें स्टोरेज से हटा दी जाती हैं। जो उसने सिंक किया वह आपके डिवाइसों पर रहता है।';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'आपके दूसरे डिवाइस इस $_temp0 की लाइब्रेरी अपना लेते हैं';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'इस $_temp0 को आपके दूसरे डिवाइसों से सब कुछ मिलता है';
  }

  @override
  String get sync_upload_storage_info =>
      'जो दूसरे डिवाइसों पर भी है, उस पर इस डिवाइस का डेटा लिख दिया जाएगा। वहाँ कुछ नहीं हटेगा।';

  @override
  String get sync_download_storage_info =>
      'स्टोरेज से सब कुछ लाता है। इस डिवाइस पर कुछ नहीं हटेगा।';

  @override
  String get storage_forget_unnamed => 'दूसरे डिवाइस को हटाएँ?';

  @override
  String get download_video_quality => 'वीडियो की गुणवत्ता';

  @override
  String get download_video_quality_subtitle =>
      'स्रोत में कई वीडियो हों तो एपिसोड डाउनलोड कौन-सा ले।';

  @override
  String get download_video_first => 'स्रोत का पहला';

  @override
  String get download_video_best => 'सबसे अच्छा';

  @override
  String get download_video_smallest => 'सबसे छोटा';

  @override
  String get keep_screen_on_while_downloading =>
      'डाउनलोड के दौरान स्क्रीन चालू रखें';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'iOS 26 से, आपके शुरू किए डाउनलोड स्क्रीन लॉक होने पर भी चलते रहते हैं; बाकी कुछ ही देर में रुक जाते हैं';

  @override
  String get default_category => 'डिफ़ॉल्ट श्रेणी';

  @override
  String get default_category_description =>
      'लाइब्रेरी में जोड़ने पर शीर्षक कहाँ जाए';

  @override
  String get default_category_ask => 'हर बार पूछें';

  @override
  String get default_category_none => 'कोई श्रेणी नहीं';

  @override
  String added_to_category(String name) {
    return '$name में जोड़ा गया';
  }

  @override
  String get change => 'बदलें';

  @override
  String get mark_all_as_read => 'सभी पढ़े हुए चिह्नित करें';

  @override
  String get marked_as_read => 'पढ़ा हुआ चिह्नित';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'मंगा',
      'anime': 'एनीमे',
      'other': 'मंगा और एनीमे',
    });
    return 'इस बैकअप को अपनी लाइब्रेरी में मिलाएँ, या अपने $_temp0 को इससे बदल दें।';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'मंगा',
      'anime': 'एनीमे',
      'other': 'मंगा और एनीमे',
    });
    return 'आपके $_temp0 हटाकर उनकी जगह इस बैकअप वाले रखता है। बाकी सब वैसा ही रहता है।';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'मंगा',
      'anime': 'एनीमे',
      'other': 'मंगा और एनीमे',
    });
    return 'आपके $_temp0 बदलने के लिए तैयार';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'मंगा',
      'anime': 'एनीमे',
      'other': 'मंगा और एनीमे',
    });
    return 'इससे आपके $_temp0 ($currentCount सीरीज़) हट जाएँगे और उनकी जगह इस बैकअप की $backupCount सीरीज़ आएँगी। लोकल किताबों समेत बाकी सब वैसा ही रहेगा। इसे सिर्फ़ रोलबैक से ही पलटा जा सकता है।';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'मंगा',
      'anime': 'एनीमे',
      'other': 'मंगा और एनीमे',
    });
    return 'आपके $_temp0 बैकअप की $count सीरीज़ से बदल दिए गए।';
  }

  @override
  String get skip_intro_length => 'स्किप की अवधि';

  @override
  String get danmaku_delay => 'टिप्पणी में देरी';

  @override
  String get danmaku_delay_hint =>
      'बहुत पहले (+) या बहुत देर से (-) आने वाली टिप्पणियों के लिए। इस सीरीज़ के लिए याद रहता है।';

  @override
  String get fullscreen_phone_info => 'पढ़ते समय घड़ी और बैटरी छिपाता है।';

  @override
  String get restore_kotatsu_warning =>
      'इससे आपके मंगा और उनकी श्रेणियाँ बैकअप वालों से बदल जाएँगी। एनीमे, उपन्यास और लोकल किताबें बनी रहेंगी। अध्याय और पढ़ने की प्रगति साथ नहीं आती।';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत इंस्टॉल नहीं हैं: $names',
      one: '$count स्रोत इंस्टॉल नहीं है: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'AI से पूछें';

  @override
  String get ask_grammar => 'व्याकरण';

  @override
  String get ask_simpler => 'आसान भाषा';

  @override
  String get ask_background => 'संदर्भ';

  @override
  String get ask_field_hint => 'अपना सवाल पूछें';

  @override
  String get ask_send => 'भेजें';

  @override
  String get ask_stop => 'रोकें';

  @override
  String get ask_thinking => 'सोच रहा है…';

  @override
  String ask_asking(String service) {
    return '$service से पूछा जा रहा है…';
  }

  @override
  String get ask_this_iphone => 'यह iPhone';

  @override
  String get ask_my_computer => 'मेरा कंप्यूटर';

  @override
  String get ask_other_address => 'कोई और पता';

  @override
  String ask_stood_in(String problem) {
    return '$problem इसकी जगह इस iPhone ने जवाब दिया।';
  }

  @override
  String get ask_settings => 'AI से पूछें की सेटिंग्स';

  @override
  String ask_fail_no_key(String service) {
    return '$service की कुंजी अभी नहीं है।';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service को पता और मॉडल चाहिए।';
  }

  @override
  String ask_fail_key(String service) {
    return '$service ने कुंजी स्वीकार नहीं की।';
  }

  @override
  String ask_fail_credit(String service) {
    return '$service खाते का क्रेडिट खत्म हो गया है।';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service की सीमा पूरी हो गई है।';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': 'हर मिनट $count टोकन',
      'tokens_day': 'हर दिन $count टोकन',
      'requests_day': 'हर दिन $count अनुरोध',
      'other': 'हर मिनट $count अनुरोध',
    });
    return '$service इस मॉडल को $_temp0 देता है।';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds से॰ में अपने आप आगे बढ़ेगा।';
  }

  @override
  String ask_limit_try_in(String time) {
    return '$time बाद फिर कोशिश करें।';
  }

  @override
  String get ask_limit_try_later => 'बाद में फिर कोशिश करें।';

  @override
  String get ask_other_model => 'दूसरा मॉडल';

  @override
  String get ask_other_translator => 'दूसरा अनुवादक';

  @override
  String ask_fail_network(String service) {
    return '$service तक पहुँच नहीं हो रही। कनेक्शन जाँचें।';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service ने जवाब देने में बहुत समय लिया।';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service ने यह सवाल रोक दिया।';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service $model से जवाब नहीं दे सकता। कोई दूसरा मॉडल चुनें।';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model के लिए $service का सशुल्क खाता चाहिए। कोई दूसरा मॉडल चुनें।';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'आपकी $service कुंजी $model का इस्तेमाल नहीं कर सकती। कोई दूसरा मॉडल चुनें।';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'यह $service के लिए बहुत लंबा है। छोटा चयन आज़माएँ।';
  }

  @override
  String ask_fail_server(String service) {
    return '$service में अपनी कोई समस्या है। बाद में फिर कोशिश करें।';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service ने कोई जवाब नहीं भेजा।';
  }

  @override
  String get ask_fail_cut => 'लंबाई की सीमा पर जवाब बीच में कट गया।';

  @override
  String get ask_stopped => 'रोका गया।';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service जवाब नहीं दे सका: $detail';
  }

  @override
  String get ask_device_off =>
      'iPhone का मॉडल इस्तेमाल करने के लिए उसकी सेटिंग्स में Apple Intelligence चालू करें।';

  @override
  String get ask_device_downloading =>
      'iPhone अभी अपना मॉडल डाउनलोड कर रहा है।';

  @override
  String get ask_device_ineligible => 'यह iPhone Apple का मॉडल नहीं चला सकता।';

  @override
  String get ask_device_old => 'Apple के मॉडल के लिए iOS 26 चाहिए।';

  @override
  String get ask_device_language => 'इस iPhone का मॉडल यह भाषा नहीं बोलता।';

  @override
  String get ask_device_about =>
      'मुफ़्त और ऑफ़लाइन; iPhone से कुछ बाहर नहीं जाता';

  @override
  String get ask_keyless_note => 'बिना कुंजी मुफ़्त: हर मिनट 2 सवाल।';

  @override
  String ask_sent(String service) {
    return '$service को चुना हुआ टेक्स्ट, उसका वाक्य और पैराग्राफ़, किताब का शीर्षक व लेखक और आपके सवाल मिलते हैं।';
  }

  @override
  String get ask_sent_device => 'सब कुछ इसी iPhone पर रहता है।';

  @override
  String get ask_sent_gemini =>
      'Google को चुना हुआ टेक्स्ट, उसका वाक्य और पैराग्राफ़, किताब का शीर्षक व लेखक और आपके सवाल मिलते हैं, और वह मुफ़्त कुंजी से भेजी चीज़ें अपने उत्पाद बेहतर करने में इस्तेमाल कर सकता है।';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter चुना हुआ टेक्स्ट, उसका वाक्य और पैराग्राफ़, किताब का शीर्षक व लेखक और आपके सवाल मॉडल चलाने वाली कंपनी को भेजता है।';

  @override
  String get ask_sent_ovh =>
      'OVHcloud को चुना हुआ टेक्स्ट, उसका वाक्य और पैराग्राफ़, किताब का शीर्षक व लेखक और आपके सवाल मिलते हैं। उसके अनुसार वह इनमें से कुछ नहीं रखता।';

  @override
  String get ask_sent_own =>
      'चुना हुआ टेक्स्ट, उसका वाक्य और पैराग्राफ़, किताब का शीर्षक व लेखक और आपके सवाल आपके लिखे पते पर जाते हैं।';

  @override
  String get ask_none => 'कोई सेट नहीं';

  @override
  String get ask_group_paid => 'सशुल्क';

  @override
  String get ask_group_own => 'आपका अपना';

  @override
  String get ask_key_optional => 'कुंजी (अगर माँगे)';

  @override
  String get ask_get_key => 'कुंजी पाएँ';

  @override
  String get ask_choose_model => 'सेवा की सूची से चुनें';

  @override
  String get ask_no_models => 'कोई मॉडल सूची में नहीं।';

  @override
  String get ask_models_works => 'काम करते हैं';

  @override
  String get ask_models_untried => 'अभी जाँचा नहीं गया';

  @override
  String get ask_models_fail => 'काम नहीं करता';

  @override
  String get ask_models_check => 'जाँचें';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count जाँचें',
      one: 'जाँचें',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'जाँच जारी, $total में से $done';
  }

  @override
  String get ask_models_patience => 'हर जवाब की समय-सीमा';

  @override
  String get ask_models_patience_about =>
      'इससे धीमे मॉडल “काम नहीं करता” में जाते हैं।';

  @override
  String get ask_models_check_about =>
      'जाँच में हर मॉडल से एक छोटा सवाल पूछा जाता है।';

  @override
  String get ask_model_credit => 'क्रेडिट चाहिए';

  @override
  String get ask_model_access => 'आपकी कुंजी के लिए उपलब्ध नहीं';

  @override
  String get ask_model_unfit => 'सवालों के जवाब नहीं देता';

  @override
  String get ask_model_free => 'मुफ़्त';

  @override
  String ask_model_slow(int seconds) {
    return '$seconds से॰ से ज़्यादा लगे';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds सेकंड';
  }

  @override
  String ask_model_over(int seconds) {
    return '$seconds सेकंड से ज़्यादा';
  }

  @override
  String ask_model_score(int score) {
    return '100 में से $score';
  }

  @override
  String ask_model_score_about(int score) {
    return '100 में से ≈$score';
  }

  @override
  String get ask_sort_both => 'सबसे अच्छे';

  @override
  String get ask_sort_fast => 'सबसे तेज़';

  @override
  String get ask_sort_smart => 'सबसे होशियार';

  @override
  String get ask_scores_from =>
      'सबसे होशियार: Arena के गुमनाम वोटों में यह 100 में से कितने मॉडलों को हराता है। ≈ उम्र और कीमत से निकाला गया।';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model को सोचते हुए $seconds सेकंड हो गए हैं।';
  }

  @override
  String get ask_testing => 'जाँच हो रही है…';

  @override
  String get ask_answer_in => 'जवाब की भाषा';

  @override
  String get ask_save_note => 'शब्द के नोट में सहेजें';

  @override
  String get ask_note_saved => 'शब्द के नोट में सहेजा गया';

  @override
  String book_lookup_all_senses(int count) {
    return 'सभी $count अर्थ दिखाएँ';
  }

  @override
  String get book_lookup_examples => 'उदाहरण';

  @override
  String get book_lookup_has_none => 'प्रविष्टि नहीं';

  @override
  String get book_lookup_no_reply => 'जवाब नहीं';

  @override
  String get book_lookup_arrange => 'शब्दकोश व्यवस्थित करें…';

  @override
  String get book_lookup_wants_key => 'कुंजी चाहिए';

  @override
  String get book_lookup_keys_languages => 'कुंजियाँ और भाषाएँ…';

  @override
  String get ask_meaning => 'यहाँ अर्थ';

  @override
  String get ask_examples => 'उदाहरण';

  @override
  String ask_about(String text) {
    return '“$text” के बारे में पूछें';
  }

  @override
  String get ask_again => 'फिर पूछें';

  @override
  String get ask_listen => 'सुनें';

  @override
  String get ask_device_stand_in =>
      'सेवा के जवाब न देने पर इस iPhone का इस्तेमाल करें';

  @override
  String get ask_who => 'जवाब कौन दे?';

  @override
  String get ask_own_key => 'अपनी कुंजी से';

  @override
  String get ask_own_key_about =>
      'Gemini और Groq मुफ़्त हैं, या ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'जोड़ें या बदलें…';

  @override
  String get ask_who_answers => 'जवाब कौन देता है';

  @override
  String get ask_ready => 'तैयार';

  @override
  String get ask_not_ready => 'कुंजी चाहिए';

  @override
  String get ask_add_service => 'सेवा जोड़ें';

  @override
  String get ask_add_service_about => 'मुफ़्त, सशुल्क, आपका अपना कंप्यूटर';

  @override
  String get ask_answers => 'जवाब';

  @override
  String get ask_language => 'भाषा';

  @override
  String get ask_language_app => 'ऐप';

  @override
  String get ask_language_book => 'किताब';

  @override
  String get ask_length => 'लंबाई';

  @override
  String get ask_length_short => 'छोटे';

  @override
  String get ask_length_long => 'लंबे';

  @override
  String get ask_at_once => 'तुरंत अर्थ पूछें';

  @override
  String get ask_at_once_about => '‘AI से पूछें’ खुलते ही';

  @override
  String get ask_questions_on_card => 'कार्ड पर सवाल';

  @override
  String get ask_own_question => 'आपका अपना सवाल';

  @override
  String get ask_own_question_hint => 'यह शब्द कहाँ से आया है?';

  @override
  String ask_use_service(String service) {
    return '$service इस्तेमाल करें';
  }

  @override
  String ask_remove_service(String service) {
    return '$service हटाएँ';
  }

  @override
  String get ask_suggested => 'सुझाया गया';

  @override
  String ask_works(String service, String seconds) {
    return 'काम कर रहा है। $service ने $seconds से॰ में जवाब दिया।';
  }

  @override
  String get ask_get_free_key => 'मुफ़्त कुंजी पाएँ';

  @override
  String get ask_with_free_key => 'मुफ़्त कुंजी से';

  @override
  String get ask_no_key_about => 'बिना कुंजी, हर मिनट 2 सवाल';

  @override
  String get ask_group_free_all => 'मुफ़्त';

  @override
  String get ask_translator_needs => 'इससे अनुवाद के लिए कोई सेवा चुनें';

  @override
  String ask_removed(String service) {
    return '$service हटाया गया';
  }

  @override
  String get manga_reader => 'मंगा रीडर';

  @override
  String get downloads_and_storage => 'डाउनलोड और स्टोरेज';

  @override
  String get backup_and_sync => 'बैकअप और सिंक';

  @override
  String get group_files_sources => 'फ़ाइलें और स्रोत';

  @override
  String get settings_tab_backup => 'बैकअप';

  @override
  String get settings_tab_pages => 'पेज';

  @override
  String get settings_tab_controls => 'कंट्रोल';

  @override
  String get settings_tab_page => 'पेज';

  @override
  String get settings_tab_controls_screen => 'कंट्रोल और स्क्रीन';

  @override
  String get settings_library_summary => 'अपडेट, श्रेणियाँ';

  @override
  String get settings_backup_summary => 'बैकअप, डिवाइसों के बीच सिंक';

  @override
  String get settings_voice_per_language => 'हर भाषा के लिए अलग चुनी जाती है';

  @override
  String settings_needs_on(String name) {
    return '“$name” चालू होने पर दिखता है';
  }

  @override
  String settings_needs_off(String name) {
    return '“$name” बंद होने पर दिखता है';
  }

  @override
  String settings_needs_value(String name, String value) {
    return '“$name” के “$value” होने पर दिखता है';
  }

  @override
  String get settings_needs_dark => 'गहरी थीम में दिखता है';

  @override
  String get settings_needs_categories => 'श्रेणियाँ बनने पर दिखता है';

  @override
  String get discard_changes => 'बदलाव छोड़ दें?';

  @override
  String get discard => 'छोड़ें';

  @override
  String get settings_needs_change =>
      'लाइब्रेरी में पूर्ववत होने लायक बदलाव के बाद दिखता है';

  @override
  String get flash_frequency => 'फ़्लैश की आवृत्ति';

  @override
  String get flash_length => 'फ़्लैश की अवधि';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'हर $n पेज पर',
      one: 'हर $n पेज पर',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n मि॰से॰';
  }

  @override
  String get video_decoding => 'वीडियो डिकोडिंग';

  @override
  String get group_scripts => 'स्क्रिप्ट';

  @override
  String get subtitle_appearance => 'उपशीर्षक का रूप';

  @override
  String chapter_numbered(int number) {
    return 'अध्याय $number';
  }

  @override
  String get add_files => 'फ़ाइलें जोड़ें';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n फ़ाइलें',
      one: '$n फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time बाकी';
  }

  @override
  String get downloads_by_title_info =>
      'देखें कि हर शीर्षक कितनी जगह लेता है, और अध्याय या एपिसोड हटाएँ';

  @override
  String get free_space => 'जगह खाली करें';

  @override
  String get delete_read_downloads => 'पढ़े और देखे हुए हटाएँ';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड',
      one: '$count डाउनलोड',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड हटाए गए',
      one: '$count डाउनलोड हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'सबसे बड़े पहले';

  @override
  String page_of(int page, int total) {
    return '$total में से पेज $page';
  }

  @override
  String get unfinished => 'अधूरे';

  @override
  String get source_check_title => 'मेरे स्रोत जाँचें';

  @override
  String get source_check_subtitle =>
      'हर इंस्टॉल किए स्रोत से उसका पहला पेज माँगें';

  @override
  String get source_check_start => 'फिर जाँचें';

  @override
  String get source_check_stop => 'रोकें';

  @override
  String source_check_progress(int done, int total) {
    return 'जाँच जारी: $total में से $done ने जवाब दिया';
  }

  @override
  String source_check_last(String when) {
    return 'पिछली जाँच: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोतों पर ध्यान दें',
      one: '$count स्रोत पर ध्यान दें',
      zero: 'जवाब देने वाले सभी स्रोत काम करते हैं',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'इंतज़ार में';

  @override
  String get source_check_asking => 'जाँच हो रही है';

  @override
  String get source_check_unchecked => 'जाँचा नहीं';

  @override
  String get source_check_works => 'काम करता है';

  @override
  String source_check_slow(int seconds) {
    return 'काम करता है, पर धीरे ($seconds से॰)';
  }

  @override
  String get source_problem_empty => 'जवाब में कोई शीर्षक नहीं';

  @override
  String get source_problem_browser => 'ब्राउज़र में जाँच ज़रूरी';

  @override
  String get source_problem_refused => 'साइट ने अनुरोध अस्वीकार किया';

  @override
  String get source_problem_busy => 'बहुत बार पूछा गया: कुछ देर रुकें';

  @override
  String get source_problem_page_missing =>
      'पेज नहीं मिला: शायद साइट कहीं और चली गई है';

  @override
  String get source_problem_site_not_found => 'साइट का पता नहीं मिला';

  @override
  String get source_problem_no_connection => 'कनेक्ट नहीं हो सका';

  @override
  String get source_problem_site_down => 'साइट में दिक्कत है';

  @override
  String get source_problem_timed_out => 'समय पर जवाब नहीं';

  @override
  String get source_problem_extension => 'एक्सटेंशन में त्रुटि';

  @override
  String get source_check_open_web => 'वेब व्यू में खोलें';

  @override
  String get source_check_hide => 'स्रोत छिपाएँ';

  @override
  String source_hidden(String name) {
    return '$name छिपा दिया गया। ब्राउज़ का फ़िल्टर इसे फिर दिखाता है।';
  }

  @override
  String get sourceless_title => 'बिना स्रोत वाले शीर्षक';

  @override
  String get sourceless_none => 'आपकी लाइब्रेरी के हर शीर्षक का स्रोत मौजूद है';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक',
      one: '$count शीर्षक',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'इंस्टॉल करें';

  @override
  String get sourceless_installing => 'इंस्टॉल हो रहा है';

  @override
  String get missing_sources_title => 'आपकी लाइब्रेरी वापस आ गई है';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मंगा',
      one: '$count मंगा',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एनीमे',
      one: '$count एनीमे',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उपन्यास',
      one: '$count उपन्यास',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इन्हें खुलने के लिए $count स्रोत चाहिए:',
      one: 'इन्हें खुलने के लिए $count स्रोत चाहिए:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत इंस्टॉल करें',
      one: '$count स्रोत इंस्टॉल करें',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return '$count में से $index इंस्टॉल हो रहा है';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत इंस्टॉल हुए',
      one: '$count स्रोत इंस्टॉल हुआ',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '$name इंस्टॉल करें';
  }

  @override
  String extension_installed(String name) {
    return '$name इंस्टॉल हुआ';
  }

  @override
  String get open => 'खोलें';

  @override
  String get later => 'बाद में';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count शीर्षकों का स्रोत ऐसा है जो आपकी कोई रिपॉज़िटरी नहीं देती। वे “बिना स्रोत वाले शीर्षक” में हैं।',
      one:
          '$count शीर्षक का स्रोत ऐसा है जो आपकी कोई रिपॉज़िटरी नहीं देती। वह “बिना स्रोत वाले शीर्षक” में है।',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first।';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first और $second।';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second और $third।';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count शीर्षकों को उनके स्रोत चाहिए। वे रिपॉज़िटरी जोड़ें जहाँ से वे आते हैं।',
      one:
          '$count शीर्षक को उसका स्रोत चाहिए। वह रिपॉज़िटरी जोड़ें जहाँ से वह आता है।',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत मौजूद नहीं हैं।',
      one: '$count स्रोत मौजूद नहीं है।',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक अभी नहीं खुलते।',
      one: '$count शीर्षक अभी नहीं खुलता।',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'सभी स्रोतों में खोजें';

  @override
  String get discover => 'खोजबीन';

  @override
  String get filter_languages => 'भाषाएँ फ़िल्टर करें';

  @override
  String get own_files => 'अपनी फ़ाइलें';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return 'इस $_temp0 पर';
  }

  @override
  String get shelf_this_season => 'इस सीज़न';

  @override
  String get source_advice_browser =>
      'इसे वेब व्यू में खोलें, जाँच पूरी करें, फिर कोशिश करें।';

  @override
  String site_check_title(String site) {
    return '$site जानना चाहता है कि आप इंसान हैं';
  }

  @override
  String get site_check_advice =>
      'इसकी जाँच एक बार पूरी करें, फिर यह पृष्ठ अपने आप लोड होगा।';

  @override
  String get site_check_open => 'जाँच खोलें';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक इसका इंतज़ार कर रहे हैं',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'इसे वेब व्यू में खोलें: शायद इसे कोई जाँच या साइन-इन चाहिए।';

  @override
  String get source_advice_busy => 'कुछ मिनट रुकें, फिर कोशिश करें।';

  @override
  String get source_advice_page_missing =>
      'स्रोत की सेटिंग्स में उसका पता जाँचें, या एक्सटेंशन अपडेट करें।';

  @override
  String get source_advice_site_not_found =>
      'अपना कनेक्शन और स्रोत की सेटिंग्स में उसका पता जाँचें।';

  @override
  String get source_advice_no_connection =>
      'अपना कनेक्शन जाँचें, फिर कोशिश करें।';

  @override
  String get source_advice_site_down => 'बाद में फिर कोशिश करें।';

  @override
  String get source_advice_timed_out =>
      'फिर कोशिश करें, या वेब व्यू में खोलकर देखें कि साइट चल रही है या नहीं।';

  @override
  String get source_advice_extension => 'एक्सटेंशन का अपडेट देखें।';

  @override
  String source_scrambles_pages(String name) {
    return '$name अपने पेज की तस्वीरें उलट-पलट देता है और इसके लिए एक ऐसा चरण चाहिए जो यह ऐप नहीं चलाता';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'इमेज डेटा',
      'zip': 'ZIP प्रविष्टि',
      'other': 'टेक्स्ट',
    });
    return '$name ऐसे पेज लौटाता है जिन्हें यह ऐप अभी नहीं दिखा सकता ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'एक्सटेंशन सर्वर ने HTTP $status जवाब दिया';
  }

  @override
  String extension_server_silent(int status) {
    return 'एक्सटेंशन सर्वर ने कुछ नहीं भेजा (HTTP $status)। सेटिंग्स > ब्राउज़ > एक्सटेंशन सर्वर में जाँचें कि वह चल रहा है।';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'एक्सटेंशन सर्वर का जवाब पढ़ा नहीं जा सका (HTTP $status)';
  }

  @override
  String get episode_details => 'एपिसोड का विवरण';

  @override
  String get web_episode_info => 'वेब से एपिसोड के शीर्षक और तस्वीरें';

  @override
  String get web_episode_info_info =>
      'रिलीज़ के दिन, फ़िलर के निशान और स्कोर भी। शीर्षक का नाम AniList और AniZip को, और चीनी नाम Bangumi को भेजता है।';

  @override
  String episode_airs(int number, String day, String time) {
    return 'एपिसोड $number $day, $time को आएगा';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'एपिसोड $number आज $time पर आएगा';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'एपिसोड $number कल $time पर आएगा';
  }

  @override
  String chapter_expected(String day) {
    return 'नया अध्याय $day के आसपास आने की उम्मीद';
  }

  @override
  String get chapter_expected_today => 'नया अध्याय आज आने की उम्मीद';

  @override
  String get chapter_expected_tomorrow => 'नया अध्याय कल आने की उम्मीद';

  @override
  String next_release(String day) {
    return 'अगली रिलीज़: $day';
  }

  @override
  String get next_release_today => 'अगली रिलीज़: आज';

  @override
  String get next_release_tomorrow => 'अगली रिलीज़: कल';

  @override
  String episode_expected(String day) {
    return 'नया एपिसोड $day के आसपास आने की उम्मीद';
  }

  @override
  String get episode_expected_today => 'आज नया एपिसोड आने की उम्मीद';

  @override
  String get episode_expected_tomorrow => 'कल नया एपिसोड आने की उम्मीद';

  @override
  String get blur_unwatched_pictures => 'अनदेखे एपिसोड की तस्वीरें धुंधली करें';

  @override
  String get blur_unwatched_pictures_info =>
      'अगले एपिसोड की तस्वीर साफ़ रहती है';

  @override
  String get stall_title => 'लोड होने में समय लग रहा है';

  @override
  String get no_internet => 'इंटरनेट नहीं है';

  @override
  String get lock_stream_ended => 'स्ट्रीम रुक गई';

  @override
  String get lock_file_gone => 'फ़ाइल अब नहीं है';

  @override
  String get lock_sound_taken => 'किसी दूसरे ऐप ने आवाज़ ले ली';

  @override
  String try_server(String server) {
    return '$server आज़माएँ';
  }

  @override
  String get keep_waiting => 'इंतज़ार करें';

  @override
  String get load_again => 'फिर लोड करें';

  @override
  String get reader_translate_page => 'पेज का अनुवाद करें';

  @override
  String get reader_show_original => 'मूल दिखाएँ';

  @override
  String get reader_translating => 'अनुवाद हो रहा है…';

  @override
  String get reader_reading_page => 'पेज पढ़ा जा रहा है';

  @override
  String reader_words_unread(String name) {
    return '$name पेज नहीं पढ़ सका।';
  }

  @override
  String get reader_load_page_again => 'यह पेज फिर से लोड करें';

  @override
  String get reader_load_again_failed => 'यह पेज फिर से लोड नहीं हो सका।';

  @override
  String get reader_go_to_page => 'पेज पर जाएँ';

  @override
  String get torrent_waiting => 'टोरेंट का इंतज़ार';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n पीयर',
      one: '$n पीयर',
      zero: 'अभी कोई पीयर नहीं',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% डाउनलोड हुआ';
  }

  @override
  String get torrent_no_peers => 'इस टोरेंट के लिए किसी पीयर से जवाब नहीं मिला';

  @override
  String get scrub_pictures => 'सीक करते समय तस्वीरें';

  @override
  String get scrub_pictures_info =>
      'टाइमलाइन पर जहाँ खींचें वहाँ का फ़्रेम दिखाता है; स्ट्रीम का थोड़ा और हिस्सा लोड होता है';

  @override
  String get skip_stream_ads => 'स्ट्रीम के विज्ञापन छोड़ें';

  @override
  String get skip_stream_ads_info =>
      'वीडियो में जोड़े गए विज्ञापन चलाते और डाउनलोड करते समय हटा देता है';

  @override
  String subtitle_key_refused(String source) {
    return '$source: कुंजी अस्वीकृत';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: सीमा पूरी हुई';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: कोई जवाब नहीं';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: संपर्क नहीं हो सका';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: अनुरोध अस्वीकृत';
  }

  @override
  String get subtitle_broken => 'खोला नहीं जा सका';

  @override
  String get subtitle_fragment => 'बस कुछ पंक्तियाँ';

  @override
  String get subtitle_other_language => 'दूसरी भाषा में';

  @override
  String subtitle_loaded(String source) {
    return 'सबटाइटल लोड हुआ: $source';
  }

  @override
  String get cast => 'टीवी पर कास्ट करें';

  @override
  String get cast_searching => 'टीवी खोजे जा रहे हैं…';

  @override
  String get cast_none_found =>
      'कोई Chromecast या Google TV नहीं मिला। टीवी उसी Wi-Fi नेटवर्क पर होना चाहिए।';

  @override
  String get cast_local_network =>
      'Tabiyomi को सेटिंग्स में “लोकल नेटवर्क” भी चालू चाहिए।';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Apple TV या AirPlay वाला टीवी चुनें';

  @override
  String cast_airplay_play(String device) {
    return '$device पर वीडियो चलाएँ';
  }

  @override
  String cast_connecting(String device) {
    return '$device से कनेक्ट हो रहा है…';
  }

  @override
  String cast_reconnecting(String device) {
    return '$device से फिर कनेक्ट हो रहा है…';
  }

  @override
  String cast_loading(String device) {
    return '$device पर लोड हो रहा है…';
  }

  @override
  String cast_playing_on(String device) {
    return '$device पर चल रहा है';
  }

  @override
  String get cast_stop => 'कास्ट करना बंद करें';

  @override
  String get cast_volume => 'टीवी की आवाज़';

  @override
  String get cast_torrent => 'टोरेंट टीवी पर नहीं चल सकते।';

  @override
  String get cast_separate_audio =>
      'यह आवाज़ अलग फ़ाइल है, जिसे टीवी साथ में नहीं चला सकता। कास्ट करने के लिए वीडियो की अपनी आवाज़ चुनें।';

  @override
  String cast_format(String device, String format) {
    return '$device $format वीडियो नहीं चला सकता।';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device $format आवाज़ नहीं चला सकता।';
  }

  @override
  String cast_unreachable(String device) {
    return '$device से कनेक्ट नहीं हो सका';
  }

  @override
  String cast_unplayable(String device) {
    return '$device यह वीडियो नहीं चला सका';
  }

  @override
  String cast_lost(String device) {
    return '$device से कनेक्शन टूट गया। हो सकता है वहाँ अब भी चल रहा हो।';
  }

  @override
  String cast_ended(String device) {
    return '$device पर कास्ट खत्म हुआ';
  }

  @override
  String cast_sound_only(String device) {
    return '$device सिर्फ़ आवाज़ चलाता है';
  }

  @override
  String get cast_no_network => 'कास्ट करने के लिए Wi-Fi नेटवर्क से जुड़ें';

  @override
  String get backup_copy_to_sync =>
      'अपने-आप बने बैकअप सिंक कंप्यूटर पर कॉपी करें';

  @override
  String get backup_copy_never => 'अभी कोई बैकअप कॉपी नहीं हुआ';

  @override
  String backup_copy_last(String when, String size) {
    return 'पिछली कॉपी: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'पिछला बैकअप सिंक कंप्यूटर के लिए बहुत बड़ा था (सीमा $size)';
  }

  @override
  String get backup_copy_update_host =>
      'वहाँ बैकअप रखने के लिए सिंक कंप्यूटर अपडेट करें';

  @override
  String get backup_copy_needs_auto => 'अपने-आप बैकअप बंद है';

  @override
  String get settings_needs_sync_computer =>
      'सिंक कंप्यूटर से पेयर होने पर दिखता है';

  @override
  String get settings_needs_paired => 'यह डिवाइस पेयर होने पर दिखता है';

  @override
  String get sync_backups_title => 'आपके सिंक कंप्यूटर पर';

  @override
  String get sync_backups_loading => 'बैकअप खोजे जा रहे हैं…';

  @override
  String get sync_backups_none => 'वहाँ अभी कोई बैकअप नहीं';

  @override
  String get sync_backups_unreachable => 'सिंक कंप्यूटर तक पहुँच नहीं हो सकी';

  @override
  String sync_backups_this_device(String name) {
    return '$name (यह डिवाइस)';
  }

  @override
  String get sync_backups_downloading => 'बैकअप डाउनलोड हो रहा है';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$total में से $done';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'बैकअप डाउनलोड नहीं हो सका: $error';
  }

  @override
  String get sync_backups_gone => 'वह बैकअप अब सिंक कंप्यूटर पर नहीं है';

  @override
  String get device_sync_backups_section => 'यहाँ रखे बैकअप';

  @override
  String get device_sync_backups_info =>
      'पेयर किए डिवाइस अपना सबसे नया अपने-आप बना बैकअप यहाँ कॉपी करते हैं। हर डिवाइस के आखिरी पाँच रखे जाते हैं।';

  @override
  String get device_sync_backup_delete_title => 'यह बैकअप हटाएँ?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'कंप्यूटर',
      'other': 'डिवाइस',
    });
    return '$name के बैकअप की कॉपी ($when) इस $_temp0 से हटा दी जाती है।';
  }

  @override
  String get notify_new_chapters => 'नए अध्यायों की सूचना दें';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'जब $system अनुमति दे, दिन में कुछ बार जाँचता है और नए अध्यायों व एपिसोड के लिए एक शांत सूचना भेजता है।';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Tabiyomi की सूचनाएँ बंद हैं। $system सेटिंग्स में Tabiyomi के तहत इन्हें अनुमति दें।';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'iOS सेटिंग्स में बैकग्राउंड ऐप रिफ़्रेश बंद है, इसलिए ऐप बंद रहते कुछ नहीं जाँचा जाता।';

  @override
  String get notify_new_chapters_restricted =>
      'Android ने Tabiyomi का बैटरी इस्तेमाल सीमित कर रखा है, इसलिए ऐप बंद रहते कुछ नहीं जाँचा जाता।';

  @override
  String get open_settings => 'सेटिंग्स खोलें';

  @override
  String get turn_on => 'चालू करें';

  @override
  String get not_now => 'अभी नहीं';

  @override
  String get new_chapters_title => 'नए अध्याय';

  @override
  String get new_episodes_title => 'नए एपिसोड';

  @override
  String get new_chapters_and_episodes_title => 'नए अध्याय और एपिसोड';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षकों में',
      one: '$count शीर्षक में',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'इस शीर्षक की सूचनाएँ बंद करें';

  @override
  String get unmute_title_notifications => 'इस शीर्षक की सूचनाएँ चालू करें';

  @override
  String tv_hidden_categories(String all) {
    return 'हर शीर्षक किसी छिपी श्रेणी में है।\nकिसी को दिखाने के लिए “$all” पर OK दबाए रखें।';
  }

  @override
  String get tv_no_match => 'कोई मेल खाता एनीमे नहीं';

  @override
  String tv_no_match_in(String category) {
    return '“$category” में कोई मेल खाता एनीमे नहीं';
  }

  @override
  String get tv_filters_match_none =>
      'कोई एनीमे मौजूदा फ़िल्टर से मेल नहीं खाता।\nउन्हें खोज के पास वाले बटन से बदलें।';

  @override
  String get recently_added => 'हाल ही में जोड़े गए';

  @override
  String get tv_category_empty =>
      'इस श्रेणी में अभी कोई एनीमे नहीं है।\nकिसी शीर्षक के विवरण पेज से उसे इसमें जोड़ें।';

  @override
  String tv_resume_at(String time) {
    return '$time से';
  }

  @override
  String tv_new_count(int count) {
    return '$count नए';
  }

  @override
  String get decoder_auto_hardware => 'स्वचालित (हार्डवेयर)';

  @override
  String get decoder_software => 'सॉफ़्टवेयर (बिना हार्डवेयर)';

  @override
  String source_has_episode(String number) {
    return 'एपिसोड $number है';
  }

  @override
  String get source_not_there => 'वहाँ नहीं है';

  @override
  String get source_no_answer => 'जवाब नहीं दिया';

  @override
  String get source_playing_now => 'अभी चल रहा है';

  @override
  String back_to_source(String source) {
    return '$source पर लौटें';
  }

  @override
  String get no_other_source_installed => 'कोई और स्रोत इंस्टॉल नहीं है';

  @override
  String get auto_server => 'अपने आप दूसरा सर्वर';

  @override
  String get auto_server_info => 'विफल होने या 20 सेकंड तक चित्र न आने पर';

  @override
  String player_trying_server(String server) {
    return '$server आज़मा रहे हैं';
  }

  @override
  String get stream_stats => 'स्ट्रीम की जानकारी';

  @override
  String get stream_stats_info => 'वीडियो पर आकार, कोडेक, गति और छूटे फ़्रेम';

  @override
  String stats_ahead(int seconds) {
    return '$seconds से आगे तक लोड';
  }

  @override
  String stats_dropped(int count) {
    return '$count छूटे';
  }

  @override
  String get mobile_data_quality => 'मोबाइल डेटा पर अधिकतम क्वालिटी';

  @override
  String get mobile_data_as_given => 'जैसी स्रोत दे';

  @override
  String get frame_back => 'पिछला फ़्रेम';

  @override
  String get frame_forward => 'अगला फ़्रेम';

  @override
  String get skip_mark_start => 'यहाँ से शुरू';

  @override
  String get skip_mark_end => 'यहाँ खत्म';

  @override
  String skip_mark_at(String time) {
    return 'चित्र $time पर';
  }

  @override
  String get skip_left_after => 'एंडिंग के बाद बचा वीडियो';

  @override
  String get frame => 'फ़्रेम';

  @override
  String get unread_only => 'केवल अपठित';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अपडेट से $count हटाए गए',
      one: 'अपडेट से हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'अभी तक जाँचा नहीं';

  @override
  String get checked_just_now => 'अभी-अभी जाँचा';

  @override
  String checked_when(String when) {
    return 'जाँचा: $when';
  }

  @override
  String get checked_yesterday => 'कल जाँचा';

  @override
  String n_failed(int count) {
    return '$count विफल';
  }

  @override
  String get check_now => 'अभी जाँचें';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'एपिसोड',
      'other': 'अध्यायों',
    });
    return 'नए $_temp0 की सूचना पाएँ';
  }

  @override
  String get install_the_source => 'स्रोत इंस्टॉल करें';

  @override
  String get change_source => 'स्रोत बदलें';

  @override
  String get source_not_installed => 'स्रोत इंस्टॉल नहीं है';

  @override
  String get show_original => 'मूल दिखाएँ';

  @override
  String shown_of_all(int shown, int count) {
    return '$count में से $shown';
  }

  @override
  String get description_not_loaded => 'विवरण लोड नहीं हो सका';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्रोत फिर आज़माएँ',
      one: '$count स्रोत फिर आज़माएँ',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source इंस्टॉल नहीं है';
  }

  @override
  String get no_downloads_hint =>
      'ऑफ़लाइन पढ़ने या देखने के लिए डाउनलोड की गई चीज़ें यहाँ दिखती हैं।';

  @override
  String get delete_watched_downloads => 'देखा हुआ हटाएँ';

  @override
  String get delete_read_only_downloads => 'पढ़ा हुआ हटाएँ';

  @override
  String done_of_total(String done, String total) {
    return '$total में से $done';
  }

  @override
  String per_second(String size) {
    return '$size/से';
  }

  @override
  String get not_set_up => 'सेट नहीं है';

  @override
  String get not_synced_yet => 'अभी सिंक नहीं हुआ';

  @override
  String synced_with(String time, String host) {
    return '$time, $host के साथ';
  }

  @override
  String n_left(int count) {
    return '$count बाकी';
  }

  @override
  String n_today(int count) {
    return 'आज $count';
  }

  @override
  String get titles_tile => 'शीर्षक';

  @override
  String get remove_from_continue => 'जारी रखें से हटाएँ';

  @override
  String get removed_from_continue => 'जारी रखें से हटाया गया';

  @override
  String get title_page => 'शीर्षक पृष्ठ';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक हटाएँ',
      one: '$count शीर्षक हटाएँ',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'सभी $kind स्रोतों में खोजें';
  }

  @override
  String get search_extensions => 'एक्सटेंशन खोजें';

  @override
  String get reset_filters => 'फ़िल्टर रीसेट करें';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज बाकी',
      one: '$count पेज बाकी',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'द्विभाषी';

  @override
  String get speech_rules_none => 'अभी कोई नियम नहीं';

  @override
  String get not_on_this_device => 'इस डिवाइस पर नहीं है';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'फ़ोल्डर “$folder” यहाँ सेट नहीं है। वह फ़ोल्डर जोड़ें जिसमें यह है, तब यह खुलेगा।';
  }

  @override
  String get cannot_open_title => 'खोला नहीं जा सकता';

  @override
  String get book_cannot_open_title => 'यह किताब खोली नहीं जा सकती';

  @override
  String get book_tab_look => 'रूप';

  @override
  String get book_tab_words => 'शब्द';

  @override
  String get book_by_day => 'दिन में';

  @override
  String get book_at_night => 'रात में';

  @override
  String get book_all_books => 'सभी किताबें';

  @override
  String get book_this_book => 'यह किताब';

  @override
  String get book_own_look => 'इस किताब का अपना रूप है';

  @override
  String get book_use_all_books => 'सभी किताबों वाला रूप लें';

  @override
  String get book_font_add => 'फ़ॉन्ट जोड़ें';

  @override
  String get book_font_not_one => 'यह फ़ाइल फ़ॉन्ट नहीं है';

  @override
  String get book_font_remove_msg =>
      'इस फ़ॉन्ट को ऐप से हटाएँ? मूल फ़ाइल बनी रहेगी।';

  @override
  String get book_is_finished => 'पूरी पढ़ी';

  @override
  String get books_finished => 'पूरी पढ़ी किताबें';

  @override
  String get book_mark_finished => 'पूरी पढ़ी चिह्नित करें';

  @override
  String get book_mark_not_finished => 'अधूरी चिह्नित करें';

  @override
  String get book_marked_finished => 'पूरी पढ़ी चिह्नित की गई';

  @override
  String get book_marked_not_finished => 'अधूरी चिह्नित की गई';

  @override
  String get book_search_again => 'फिर खोजें';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय डाउनलोड नहीं हैं',
      one: '$count अध्याय डाउनलोड नहीं है',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय लोड नहीं हुए',
      one: '$count अध्याय लोड नहीं हुआ',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'किताबें भी';

  @override
  String get books_wifi_only => 'किताबें सिर्फ़ Wi-Fi पर';

  @override
  String get books_too_summary =>
      'आपकी लोकल किताबों की फ़ाइलें (EPUB और टेक्स्ट)';

  @override
  String books_in_storage(int count, String size) {
    return '$count फ़ाइलें · $size; दूसरे डिवाइस खोलने पर लाते हैं';
  }

  @override
  String get books_title => 'आपके स्टोरेज की किताबें';

  @override
  String get books_none => 'आपके स्टोरेज में कोई किताब नहीं';

  @override
  String books_fetch_all(int count) {
    return 'सब लाएँ ($count)';
  }

  @override
  String get books_fetch => 'लाएँ';

  @override
  String books_fetching(int done, int total) {
    return '$total में से $done ला रहे हैं';
  }

  @override
  String get books_remove => 'स्टोरेज से हटाएँ';

  @override
  String get books_remove_message =>
      'यह आपके स्टोरेज से हट जाएगी। डिवाइस की फ़ाइलें रहेंगी।';

  @override
  String get books_keep_title => 'आपके स्टोरेज में भी है';

  @override
  String books_keep_message(String name) {
    return '“$name” आपके स्टोरेज में रहती है। वहाँ से भी हटाएँ?';
  }

  @override
  String get books_keep => 'वहीं रखें';

  @override
  String get books_not_in_library => 'आपकी लाइब्रेरी में नहीं';

  @override
  String get book_in_storage_badge => 'आपके स्टोरेज में';

  @override
  String get book_in_storage =>
      'इस डिवाइस पर नहीं है। खोलने पर आपके स्टोरेज से आएगी।';

  @override
  String get drive_summary => 'Google से साइन इन करें';

  @override
  String get drive_sign_in_again => 'फिर से साइन इन करें';

  @override
  String get drive_signed_out =>
      'Google अब यह साइन-इन स्वीकार नहीं करता। फिर से साइन इन करें।';

  @override
  String get drive_busy =>
      'Google धीमे चलने को कह रहा है। थोड़ी देर बाद कोशिश करें।';

  @override
  String get drive_not_signed_in => 'साइन-इन पूरा नहीं हुआ';

  @override
  String get drive_waiting => 'ब्राउज़र में साइन-इन पूरा करके लौटें।';

  @override
  String get drive_done_page => 'साइन इन हो गया। आप यह पेज बंद कर सकते हैं।';

  @override
  String place_on_device(String place, String device) {
    return 'आपके $device पर $place';
  }

  @override
  String place_on_other(String place) {
    return 'आपके दूसरे डिवाइस पर $place';
  }

  @override
  String get place_go => 'वहाँ जाएँ';

  @override
  String place_back(String place) {
    return '$place पर लौटें';
  }

  @override
  String books_count(int count, String size) {
    return '$count फ़ाइलें · $size';
  }

  @override
  String get book_dictionary_ja => 'जापानी के लिए शब्दकोश';

  @override
  String get dictionary_other_languages => 'अन्य';

  @override
  String dictionary_own_about(String size) {
    return 'आपका अपना · ऑफ़लाइन · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'आपका अपना · शब्द कितने आम हैं · $size';
  }

  @override
  String get dictionary_add => 'शब्दकोश जोड़ें';

  @override
  String get dictionary_add_about => 'एक Yomitan फ़ाइल (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'जोड़ा जा रहा है… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name जोड़ा गया';
  }

  @override
  String dictionary_removed(String name) {
    return '$name हटाया गया';
  }

  @override
  String get dictionary_not_zip => 'वह .zip फ़ाइल नहीं है।';

  @override
  String get dictionary_no_index =>
      'यह Yomitan शब्दकोश नहीं है: इसमें index.json नहीं है।';

  @override
  String get dictionary_format => 'यह Yomitan प्रारूप समर्थित नहीं है।';

  @override
  String get dictionary_empty => 'इस शब्दकोश में कोई शब्द या आवृत्ति नहीं है।';

  @override
  String get dictionary_broken => 'फ़ाइल खराब है।';

  @override
  String get dictionary_not_added => 'शब्दकोश जोड़ा नहीं जा सका।';

  @override
  String get dictionary_anki_deck => 'Anki डेक';

  @override
  String get dictionary_ranks => 'कोई शब्द कितना आम है';

  @override
  String lookup_top_words(String count) {
    return 'शीर्ष $count';
  }

  @override
  String get dictionary_look_up => 'कोई शब्द खोजें';

  @override
  String get dictionary_recent => 'हाल में खोजे गए';

  @override
  String get dictionary_recent_none => 'आपके खोजे शब्द यहाँ दिखेंगे';

  @override
  String get dictionary_cleared => 'सूची साफ़ की गई';

  @override
  String get download_limits => 'सीमाएँ';

  @override
  String get download_room => 'डाउनलोड के लिए जगह';

  @override
  String get download_room_desc =>
      'पहले से और अपने-आप होने वाला डाउनलोड यहाँ रुकता है';

  @override
  String get download_hours_only => 'केवल कुछ घंटों में';

  @override
  String get download_hours_only_desc =>
      'अपने-आप कतार में लगा हुआ उन घंटों की प्रतीक्षा करता है; आपका शुरू किया तुरंत चलता है';

  @override
  String get download_hours_from => 'से';

  @override
  String get download_hours_to => 'तक';

  @override
  String get waiting_for_room => 'जगह की प्रतीक्षा';

  @override
  String waiting_until(String time) {
    return '$time तक प्रतीक्षा';
  }

  @override
  String get download_room_full => 'डाउनलोड अपनी सीमा पर हैं';

  @override
  String download_room_full_ask(String size) {
    return 'इन्होंने $size या अधिक जगह ली है। फिर भी डाउनलोड करें?';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'डाउनलोड $size तक पहुँच गए। जगह की प्रतीक्षा में: $count।';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'अपने-आप कतार में लगा $from से $to तक शुरू होता है। प्रतीक्षा में: $count।';
  }

  @override
  String get download_room_raise => 'सीमा बढ़ाएँ';

  @override
  String get download_now => 'अभी डाउनलोड करें';

  @override
  String get tracker_volumes => 'खंड';

  @override
  String get bangumi_token => 'एक्सेस टोकन';

  @override
  String get bangumi_token_how =>
      'Bangumi के पेज पर एक्सेस टोकन बनाएँ, कॉपी करके यहाँ चिपकाएँ। यह अधिकतम एक साल चलता है।';

  @override
  String get bangumi_token_open => 'Bangumi का टोकन पेज खोलें';

  @override
  String get bangumi_token_refused => 'Bangumi ने यह टोकन स्वीकार नहीं किया';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bangumi टोकन समाप्त होने में बचे दिन: $days',
      zero: 'आपका Bangumi टोकन आज समाप्त होगा',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'नया टोकन';

  @override
  String tracker_dropped_at(int number) {
    return '$number पर छोड़ा';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'एपिसोड $number गिना गया';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'अध्याय $number गिना गया';
  }

  @override
  String get tracker_nothing_to_count => 'अंत तक गिना जा चुका है';

  @override
  String get danmaku_find => 'डैनमाकू खोजें';

  @override
  String get danmaku_other_sites => 'अन्य साइटें';

  @override
  String danmaku_comments_count(String count) {
    return '$count टिप्पणियाँ';
  }

  @override
  String get danmaku_from_source => 'स्रोत से';

  @override
  String get danmaku_from_other_sites => 'अन्य साइटों से डैनमाकू';

  @override
  String get danmaku_searching => 'खोज रहे हैं';

  @override
  String get danmaku_not_there => 'वहाँ नहीं है';

  @override
  String get danmaku_choose => 'चुनें';

  @override
  String get danmaku_use_it => 'इसे लें';

  @override
  String danmaku_no_answer(String site) {
    return '$site ने जवाब नहीं दिया';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'इसकी लंबाई $theirs है, इस वीडियो की $ours';
  }

  @override
  String get danmaku_unsure_season => 'पक्का नहीं: शायद दूसरा सीज़न है';

  @override
  String danmaku_unsure_name(String name) {
    return 'पक्का नहीं: $name नाम से मिला';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show है, पर यह एपिसोड नहीं';
  }

  @override
  String danmaku_video_length(String length) {
    return 'इस वीडियो की लंबाई $length है';
  }

  @override
  String get danmaku_choose_show => 'शो चुनें';

  @override
  String get danmaku_choose_episode => 'एपिसोड चुनें';

  @override
  String get danmaku_choice_stays =>
      'आपका चुनाव इस शो के लिए रहता है, अगले एपिसोड अपने-आप साथ चलते हैं।';

  @override
  String get danmaku_search_again => 'फिर से अपने-आप खोजें';

  @override
  String next_in(int seconds) {
    return '$seconds से. में अगला';
  }
}
