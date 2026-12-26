// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get library => 'کتابخانه';

  @override
  String get updates => 'به‌روزرسانی‌ها';

  @override
  String get history => 'تاریخچه';

  @override
  String get browse => 'مرور';

  @override
  String get more => 'بیشتر';

  @override
  String get show_more => 'نمایش بیشتر';

  @override
  String get show_less => 'نمایش کمتر';

  @override
  String get open_random_entry => 'باز کردن یک عنوان تصادفی';

  @override
  String get import => 'درون‌ریزی';

  @override
  String get open_video_files => 'باز کردن پرونده‌های ویدیویی';

  @override
  String get filter => 'فیلتر';

  @override
  String get ignore_filters => 'نادیده گرفتن فیلترها';

  @override
  String get downloaded => 'دانلودشده';

  @override
  String get unread => 'خوانده‌نشده';

  @override
  String get unwatched => 'دیده‌نشده';

  @override
  String get started => 'شروع‌شده';

  @override
  String get bookmarked => 'نشان‌شده';

  @override
  String get sort => 'مرتب‌سازی';

  @override
  String get alphabetically => 'به ترتیب الفبا';

  @override
  String get last_read => 'آخرین خوانده‌شده';

  @override
  String get last_watched => 'آخرین دیده‌شده';

  @override
  String get last_update_check => 'آخرین بررسی به‌روزرسانی';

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
          'در حال حذف همه $entryTypePluralی این عنوان از کتابخانه هستید (تعداد: $count).',
      one: 'در حال حذف تنها $entryType این عنوان از کتابخانه هستید.',
    );
    return '$_temp0\nبا این کار خود عنوان هم از کتابخانه شما حذف می‌شود.\n\nتوجه: خود فایل‌ها حذف نمی‌شوند.';
  }

  @override
  String get chapter => 'فصل';

  @override
  String get episode => 'قسمت';

  @override
  String get unread_count => 'تعداد خوانده‌نشده';

  @override
  String get unwatched_count => 'تعداد دیده‌نشده';

  @override
  String get latest_chapter => 'آخرین فصل';

  @override
  String get latest_episode => 'آخرین قسمت';

  @override
  String get date_added => 'تاریخ افزودن';

  @override
  String get display => 'نمایش';

  @override
  String get display_mode => 'حالت نمایش';

  @override
  String get compact_grid => 'شبکه فشرده';

  @override
  String get compression_level => 'سطح فشرده‌سازی';

  @override
  String compression_info(Object level) {
    return 'هرچه فشرده‌سازی بیشتر باشد، فایل پشتیبان فضای کمتری اشغال می‌کند، اما از پردازنده بیشتری استفاده می‌کند. پیش‌فرض: $level';
  }

  @override
  String get comfortable_grid => 'شبکه راحت';

  @override
  String get cover_only_grid => 'شبکه فقط جلد';

  @override
  String get list => 'فهرست';

  @override
  String get badges => 'نشان‌ها';

  @override
  String get downloaded_chapters => 'فصل‌های دانلودشده';

  @override
  String get downloaded_episodes => 'قسمت‌های دانلودشده';

  @override
  String get language => 'زبان';

  @override
  String get tabs => 'برگه‌ها';

  @override
  String get show_category_tabs => 'نمایش برگه‌های دسته‌ها';

  @override
  String get show_numbers_of_items => 'نمایش تعداد موارد';

  @override
  String get other => 'سایر';

  @override
  String get show_continue_reading_buttons => 'نمایش دکمه‌های ادامه خواندن';

  @override
  String get show_continue_watching_buttons => 'نمایش دکمه‌های ادامه تماشا';

  @override
  String get empty_library => 'کتابخانه خالی است';

  @override
  String get search => 'جستجو';

  @override
  String get no_recent_updates => 'هیچ به‌روزرسانی اخیری وجود ندارد';

  @override
  String get remove_everything => 'حذف همه چیز';

  @override
  String get read_again => 'دوباره خواندن';

  @override
  String get watch_again => 'دوباره تماشا کردن';

  @override
  String remove_history_msg(String tab) {
    return 'تاریخچه برگه $tab حذف شود؟ برگه‌های دیگر تاریخچه خود را نگه می‌دارند.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'به‌روزرسانی‌های برگه $tab حذف شود؟ برگه‌های دیگر به‌روزرسانی‌های خود را نگه می‌دارند.';
  }

  @override
  String get ok => 'تأیید';

  @override
  String get done => 'تمام';

  @override
  String get cancel => 'لغو';

  @override
  String get remove => 'حذف';

  @override
  String get last_used => 'آخرین استفاده';

  @override
  String get pinned => 'سنجاق‌شده';

  @override
  String get sources => 'منابع';

  @override
  String get install => 'نصب';

  @override
  String get update => 'به‌روزرسانی';

  @override
  String update_named(String name) {
    return 'به‌روزرسانی $name';
  }

  @override
  String get latest => 'جدیدترین';

  @override
  String get extensions => 'افزونه‌ها';

  @override
  String get no_extension_repositories => 'هنوز مخزن افزونه‌ای ندارید';

  @override
  String get add_repository => 'افزودن مخزن';

  @override
  String get no_extensions_listed => 'افزونه‌ای برای نمایش نیست';

  @override
  String get manage_repositories => 'مخزن‌ها';

  @override
  String get migrate => 'تغییر منبع';

  @override
  String get mass_migration_title => 'تغییر منبع همه';

  @override
  String get mass_migration_leave_title => 'تغییر منبع‌ها متوقف شود؟';

  @override
  String get mass_migration_leave_msg =>
      'عنوان‌هایی که منبعشان تغییر کرده همان‌طور می‌مانند و بقیه دست‌نخورده‌اند.';

  @override
  String get mass_migration_preview_items => 'انتخاب عنوان‌ها';

  @override
  String get mass_migration_destination_source => 'منبع جدید';

  @override
  String get mass_migration_no_library_items => 'عنوانی در کتابخانه نیست';

  @override
  String get mass_migration_no_destination_sources => 'منبع دیگری نصب نیست.';

  @override
  String get mass_migration_installed => 'نصب‌شده';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      one: '$count عنوان',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'منبع جدید را انتخاب کنید';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'یافتن موارد منطبق در $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'عنوان $current از $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'موارد منطبق تاکنون: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'بدون تطابق: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'بررسی موارد منطبق برای $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'موارد منطبق پیداشده: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'بدون تطابق: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'انتخاب‌شده برای تغییر: $count';
  }

  @override
  String get mass_migration_finish_review => 'پایان بررسی';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'تغییر منبع $count عنوان';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'در حال تغییر به $source';
  }

  @override
  String get mass_migration_no_items_selected => 'عنوانی انتخاب نشده است.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'در حال تغییر عنوان $current از $total';
  }

  @override
  String get mass_migration_complete => 'منبع‌ها تغییر کرد';

  @override
  String get mass_migration_complete_success_message =>
      'همه عنوان‌های انتخاب‌شده منبع جدید گرفتند.';

  @override
  String get mass_migration_complete_partial_message =>
      'انجام شد، اما چند عنوان هنوز نیاز به بررسی دارند.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source ← $destination';
  }

  @override
  String get mass_migration_processed => 'پردازش‌شده';

  @override
  String get mass_migration_matched => 'منطبق‌شده';

  @override
  String get mass_migration_migrated => 'تغییر کرد';

  @override
  String get mass_migration_skipped => 'ردشده';

  @override
  String get mass_migration_failed => 'ناموفق';

  @override
  String get mass_migration_failed_items => 'عنوان‌های ناموفق';

  @override
  String get mass_migration_exit => 'انجام شد';

  @override
  String get mass_migration_no_destination_match =>
      'هیچ تطابقی در مقصد یافت نشد';

  @override
  String get mass_migration_no_destination_chapters =>
      'منبع جدید هیچ فصلی ندارد، پس منبع این عنوان تغییر نمی‌کند.';

  @override
  String get mass_migration_no_destination_episodes =>
      'منبع جدید هیچ قسمتی ندارد، پس منبع این عنوان تغییر نمی‌کند.';

  @override
  String mass_migration_query(Object query) {
    return 'پرس‌وجو: $query';
  }

  @override
  String get mass_migration_skip => 'رد کردن';

  @override
  String get mass_migration_loading => 'در حال بارگیری...';

  @override
  String get loading => 'در حال بارگیری';

  @override
  String get mass_migration_choose_another_result => 'انتخاب نتیجه‌ای دیگر';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'و $count مورد دیگر...';
  }

  @override
  String get mass_migration_unknown_title => 'عنوان نامشخص';

  @override
  String get mass_migration_unknown_match => 'تطابق نامشخص';

  @override
  String get mass_migration_unknown_source => 'منبع نامشخص';

  @override
  String get migrate_confirm => 'منبع تغییر کند؟';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters، تازه‌ترین: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'نسخه شما: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'نسخه شما: $count، خوانده‌شده تا $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تغییر منبع بارگیری‌های عنوان‌های قدیمی را پاک می‌کند.',
      one: 'تغییر منبع بارگیری‌های عنوان قدیمی را پاک می‌کند.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'نشانک‌ها، برجسته‌سازی‌ها و یادداشت‌های $chapters که آنجا فهرست نشده‌اند از بین می‌روند.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'قسمت‌های $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'فصل‌های $first–$last';
  }

  @override
  String get clean_database => 'پاک‌سازی پایگاه داده';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x مورد',
      one: '$x مورد',
    );
    return 'پایگاه داده پاک‌سازی شد! $_temp0 حذف شد';
  }

  @override
  String get clean_database_desc =>
      'عنوان‌هایی را که در کتابخانه نیستند همراه با تاریخچه‌شان حذف می‌کند. فایل‌های محلی باقی می‌مانند.';

  @override
  String get incognito_mode => 'حالت ناشناس';

  @override
  String get incognito_mode_description =>
      'تاریخچه خواندن را موقتاً متوقف می‌کند';

  @override
  String mode_turned_off(String mode) {
    return '«$mode» خاموش شد';
  }

  @override
  String get downloaded_only => 'فقط دانلودشده‌ها';

  @override
  String get downloaded_only_description =>
      'فقط عنوان‌های بارگیری‌شده را در کتابخانه نشان بده';

  @override
  String get download_queue => 'صف دانلود';

  @override
  String get categories => 'دسته‌ها';

  @override
  String get statistics => 'آمار';

  @override
  String get stats_days => 'روزها';

  @override
  String get stats_week => 'هفته';

  @override
  String get stats_month => 'ماه';

  @override
  String get stats_year => 'سال';

  @override
  String get stats_this_week => 'این هفته';

  @override
  String get stats_week_figure => 'این هفته';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز',
      one: '$count روز',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'این ماه';

  @override
  String get stats_this_year => 'امسال';

  @override
  String get stats_in_a_row => 'پشت سر هم';

  @override
  String get stats_words_saved => 'واژهٔ ذخیره‌شده';

  @override
  String get stats_minutes_a_day => 'دقیقه در روز';

  @override
  String get stats_hours_a_month => 'ساعت در ماه';

  @override
  String stats_counted_since(String date) {
    return 'از $date شمرده می‌شود. از پیش از آن چیزی در دست نیست.';
  }

  @override
  String get stats_nothing => 'چیزی خوانده یا دیده نشده';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString نویسه',
      one: '$countString نویسه',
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
      other: '$countString واژه',
      one: '$countString واژه',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'کتاب صوتی';

  @override
  String get settings => 'تنظیمات';

  @override
  String get about => 'درباره';

  @override
  String get open_source_licenses => 'مجوزهای متن‌باز';

  @override
  String get open_source_licenses_subtitle =>
      'بسته‌های مورد استفاده در ساخت Tabiyomi و مجوزهای آن‌ها';

  @override
  String get open_source_licenses_empty => 'اطلاعات مجوزی در دسترس نیست.';

  @override
  String get help => 'راهنما';

  @override
  String get no_downloads => 'هیچ دانلودی وجود ندارد';

  @override
  String get edit_categories => 'ویرایش دسته‌ها';

  @override
  String get add => 'افزودن';

  @override
  String get add_category => 'افزودن دسته';

  @override
  String get update_these_titles => 'به‌روزرسانی این عنوان‌ها';

  @override
  String get show_in_the_library => 'نمایش در کتابخانه';

  @override
  String get all_categories => 'همهٔ دسته‌ها';

  @override
  String get all_categories_hint => 'ترتیب، افزودن، حذف';

  @override
  String category_hidden(String name) {
    return '«$name» پنهان شد';
  }

  @override
  String get name => 'نام';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'نشانی URL';

  @override
  String get add_category_error_exist => 'دسته‌ای با این نام از قبل وجود دارد!';

  @override
  String get delete_category => 'حذف دسته';

  @override
  String delete_category_msg(Object name) {
    return 'آیا می‌خواهید دسته $name را حذف کنید؟';
  }

  @override
  String get rename_category => 'تغییر نام دسته';

  @override
  String get general => 'عمومی';

  @override
  String get app_language => 'زبان برنامه';

  @override
  String get default_subtitle_language => 'زبان پیش‌فرض زیرنویس';

  @override
  String get appearance => 'ظاهر';

  @override
  String get theme => 'تم';

  @override
  String get dark_mode => 'حالت تاریک';

  @override
  String get follow_system_theme => 'مطابق دستگاه';

  @override
  String get on => 'روشن';

  @override
  String get off => 'خاموش';

  @override
  String get pure_black_dark_mode => 'مشکی خالص';

  @override
  String get tint_surfaces_with_palette => 'رنگ‌دادن به پس‌زمینه';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'علاوه بر دکمه‌ها، پس‌زمینه‌ها، کارت‌ها و نوارها هم رنگ می‌گیرند';

  @override
  String get timestamp => 'تاریخ‌ها';

  @override
  String get relative_timestamp => 'تاریخ‌های نسبی';

  @override
  String get relative_timestamp_short => 'کوتاه (امروز، دیروز)';

  @override
  String get relative_timestamp_long => 'طولانی (3 روز پیش)';

  @override
  String get date_format => 'قالب تاریخ';

  @override
  String get reader => 'خواننده';

  @override
  String get refresh => 'تازه‌سازی';

  @override
  String get reader_subtitle => 'نمایش، صفحه‌ها، کنترل‌ها، فصل‌ها';

  @override
  String get reading_mode_vertical => 'عمودی';

  @override
  String get reading_mode_left_to_right => 'چپ به راست';

  @override
  String get reading_mode_right_to_left => 'راست به چپ';

  @override
  String get reading_mode_vertical_continuous => 'عمودی پیوسته';

  @override
  String get reading_mode_webtoon => 'وب‌تون';

  @override
  String get double_tap_animation_speed => 'سرعت پویانمایی دو بار ضربه';

  @override
  String get double_tap => 'دو بار ضربه';

  @override
  String get zoom => 'بزرگ‌نمایی';

  @override
  String get panel_by_panel => 'قاب به قاب';

  @override
  String get sharpen_pages => 'واضح‌کردن صفحه‌های تار';

  @override
  String get normal => 'عادی';

  @override
  String get fast => 'سریع';

  @override
  String get no_animation => 'بدون پویانمایی';

  @override
  String get animate_page_transitions => 'پویانمایی جابه‌جایی صفحات';

  @override
  String get crop_borders => 'برش حاشیه‌ها';

  @override
  String get downloads => 'دانلودها';

  @override
  String get download_location => 'محل دانلود';

  @override
  String get custom_location => 'محل سفارشی';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'روی iPad من',
      'other': 'روی iPhone من',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'فقط با Wi-Fi';

  @override
  String get save_as_cbz_archive => 'ذخیره به عنوان بایگانی CBZ';

  @override
  String get delete_download_after_reading =>
      'حذف دانلود پس از خواندن یا تماشا';

  @override
  String get delete_after_reading_slot => 'کدام فصل یا قسمت حذف شود';

  @override
  String get delete_after_reading_last => 'همانی که تازه خوانده یا تماشا شد';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فصل یا قسمت قبل',
      one: '$n فصل یا قسمت قبل',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'با نگه‌داشتن چند فصل یا قسمت تمام‌شده می‌توانید آفلاین به آن‌ها برگردید.';

  @override
  String get delete_bookmarked_after_reading =>
      'فصل‌ها و قسمت‌های نشان‌شده هم حذف شوند';

  @override
  String get auto_download => 'دانلود خودکار';

  @override
  String get download_new_chapters => 'دانلود فصل‌های جدید';

  @override
  String get download_new_chapters_subtitle =>
      'پس از به‌روزرسانی کتابخانه، فصل‌های جدید خوانده‌نشده از مجموعه‌های موجود در کتابخانه به صف دانلود اضافه شوند';

  @override
  String get download_new_chapters_included => 'فقط این دسته‌ها';

  @override
  String get download_new_chapters_excluded => 'به‌جز این دسته‌ها';

  @override
  String get download_new_chapters_all_categories => 'همه دسته‌ها';

  @override
  String get download_ahead => 'دانلود جلوتر هنگام خواندن';

  @override
  String get download_ahead_subtitle =>
      'هنگام خواندن فصل دانلودشده از مجموعه‌ای در کتابخانه، فصل‌های خوانده‌نشده بعدی دانلود شوند.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فصل بعدی',
      one: '$n فصل بعدی',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'دانلود جلوتر هنگام تماشا';

  @override
  String get download_ahead_watching_subtitle =>
      'هنگام تماشای قسمت دانلودشده از مجموعه‌ای در کتابخانه، قسمت‌های تماشانشده بعدی دانلود می‌شوند.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قسمت بعدی',
      one: '$n قسمت بعدی',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'دانلودهای هم‌زمان';

  @override
  String get only_include_pinned_sources => 'فقط شامل منابع سنجاق‌شده باشد';

  @override
  String get nsfw_sources => 'منابع بزرگسالان (+۱۸)';

  @override
  String get nsfw_sources_show => 'نمایش در فهرست منابع و افزونه‌ها';

  @override
  String get nsfw_sources_info =>
      'این گزینه مانع از نمایش محتوای NSFW (۱۸+) توسط افزونه‌های غیررسمی یا با برچسب نادرست درون برنامه نمی‌شود';

  @override
  String get version => 'نسخه';

  @override
  String get check_for_update => 'بررسی به‌روزرسانی';

  @override
  String get release_notes => 'یادداشت‌های انتشار';

  @override
  String get logs_on => 'فعال‌سازی ثبت گزارش';

  @override
  String get share_app_logs => 'اشتراک‌گذاری گزارش‌های برنامه';

  @override
  String get no_app_logs => 'فایل logs.txt وجود ندارد!';

  @override
  String get failed => 'ناموفق بود!';

  @override
  String n_days_ago(Object days) {
    return '$days روز پیش';
  }

  @override
  String get today => 'امروز';

  @override
  String get yesterday => 'دیروز';

  @override
  String get a_week_ago => 'یک هفته پیش';

  @override
  String get next_week => 'هفته آینده';

  @override
  String get add_to_library => 'افزودن به کتابخانه';

  @override
  String get completed => 'تکمیل‌شده';

  @override
  String get ongoing => 'در حال انتشار';

  @override
  String get on_hiatus => 'در حال وقفه';

  @override
  String get canceled => 'لغوشده';

  @override
  String get publishing_finished => 'پایان انتشار';

  @override
  String get unknown => 'نامشخص';

  @override
  String get error => 'خطا';

  @override
  String error_with_message(Object error) {
    return 'خطا: $error';
  }

  @override
  String get no_pages_available => 'خطا: هیچ صفحه‌ای در دسترس نیست';

  @override
  String get set_categories => 'تنظیم دسته‌ها';

  @override
  String get edit => 'ویرایش';

  @override
  String get in_library => 'در کتابخانه';

  @override
  String get filter_scanlator_groups => 'فیلتر گروه‌های ترجمه';

  @override
  String get reset => 'بازنشانی';

  @override
  String get source_title => 'عنوان منبع';

  @override
  String get create_extension => 'ایجاد افزونه';

  @override
  String get developer_mode => 'حالت توسعه‌دهنده';

  @override
  String get developer_mode_subtitle =>
      'نمایش ابزارهای توسعه‌دهنده افزونه (ایجاد افزونه، ویرایش کد)';

  @override
  String get choose_extension_language => 'انتخاب زبان افزونه';

  @override
  String get lang => 'زبان';

  @override
  String get base_url => 'نشانی پایه';

  @override
  String get api_url_optional => 'نشانی API (اختیاری)';

  @override
  String get icon_url => 'نشانی نماد';

  @override
  String get source_icon_url => 'نشانی نماد منبع';

  @override
  String get notes => 'یادداشت‌ها';

  @override
  String get extension_name_example => 'مثال: myAnime';

  @override
  String get language_code_example => 'مثال: en';

  @override
  String get base_url_example => 'مثال: https://example.com';

  @override
  String get api_url_example => 'مثال: https://api.example.com';

  @override
  String get extension_notes_example => 'مثال: این افزونه نیاز به ورود دارد';

  @override
  String get type => 'نوع';

  @override
  String get target => 'هدف';

  @override
  String get source_type_single => 'تکی';

  @override
  String get source_type_multi => 'چندگانه';

  @override
  String get source_type_torrent => 'تورنت';

  @override
  String get source_language_dart => 'زبان Dart';

  @override
  String get source_language_javascript => 'زبان JavaScript';

  @override
  String get source_language_lnreader_compiled_js =>
      'کد کامپایل‌شده LNReader JS';

  @override
  String get source_created_successfully => 'منبع با موفقیت ایجاد شد';

  @override
  String get source_updated_successfully => 'منبع به‌روزرسانی شد';

  @override
  String get source_already_exists => 'منبع از قبل وجود دارد';

  @override
  String get error_when_creating_source => 'خطا هنگام ایجاد منبع';

  @override
  String get error_when_updating_source => 'خطا در به‌روزرسانی منبع';

  @override
  String get cookies_deleted => 'کوکی‌ها حذف شدند!';

  @override
  String get delete_all_cookies => 'حذف همه کوکی‌ها';

  @override
  String get chapter_number => 'شماره فصل';

  @override
  String get episode_number => 'شماره قسمت';

  @override
  String get share => 'اشتراک‌گذاری';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فصل',
      one: '$n فصل',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل ناموجود',
      one: '$count فصل ناموجود',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'بدون توضیحات';

  @override
  String get resume => 'ادامه';

  @override
  String get read => 'خواندن';

  @override
  String get watch => 'تماشا';

  @override
  String get popular => 'محبوب';

  @override
  String get open_in_browser => 'باز کردن در مرورگر';

  @override
  String get clear_cookie => 'پاک کردن کوکی';

  @override
  String get show_page_number => 'نمایش شماره صفحه';

  @override
  String get from_library => 'از کتابخانه';

  @override
  String get downloaded_chapter => 'فصل دانلودشده';

  @override
  String get all_pages => 'همه صفحه‌ها';

  @override
  String page(Object page) {
    return 'صفحه $page';
  }

  @override
  String get global_search => 'جستجو در همهٔ منبع‌ها';

  @override
  String get color_blend_level => 'شدت رنگ';

  @override
  String get accent_from_covers => 'رنگ از روی جلد';

  @override
  String get accent_from_covers_subtitle =>
      'دکمه‌ها و پیوندهای هر عنوان رنگ جلد آن را می‌گیرند';

  @override
  String get own_color => 'رنگ دلخواه';

  @override
  String get own_color_hue => 'فام';

  @override
  String get own_color_lightness => 'روشنایی';

  @override
  String get own_color_hex => 'کد هگز';

  @override
  String get own_color_hex_help => 'شش نویسه: رقم‌های 0 تا 9 و حرف‌های A تا F.';

  @override
  String get own_color_use => 'استفاده از رنگ';

  @override
  String get app_icon => 'نماد برنامه';

  @override
  String get app_icon_failed => 'تغییر نماد ممکن نشد';

  @override
  String get color_persimmon => 'خرمالویی';

  @override
  String get color_pine => 'کاجی';

  @override
  String current(Object char) {
    return 'فعلی: $char';
  }

  @override
  String finished(Object char) {
    return 'تمام‌شده: $char';
  }

  @override
  String next(Object char) {
    return 'بعدی: $char';
  }

  @override
  String previous(Object char) {
    return 'قبلی: $char';
  }

  @override
  String get no_result => 'نتیجه‌ای یافت نشد';

  @override
  String settings_search_none(String query) {
    return 'تنظیمی برای «$query» پیدا نشد';
  }

  @override
  String get send => 'ارسال';

  @override
  String get delete => 'حذف';

  @override
  String get start_downloading => 'شروع دانلود اکنون';

  @override
  String get retry => 'تلاش مجدد';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'دانلود $chapter ممکن نشد: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done مورد دانلود شد، $failed مورد ناموفق';
  }

  @override
  String get waiting_for_wifi => 'در انتظار Wi-Fi';

  @override
  String get waiting_for_network => 'در انتظار شبکه';

  @override
  String get downloads_wait_for_network =>
      'اتصالی نیست. با وصل‌شدن دوباره، دانلودها ادامه می‌یابند.';

  @override
  String get download_no_video => 'منبع هیچ ویدیوی قابل دانلودی برنگرداند';

  @override
  String get download_source_timeout => 'منبع به‌موقع پاسخ نداد';

  @override
  String get cancel_all_downloads => 'لغو همه دانلودها';

  @override
  String get cancel_all_downloads_msg =>
      'همه دانلودهای صف لغو شوند؟ آنچه تاکنون ذخیره شده حذف می‌شود.';

  @override
  String get clear_failed_downloads => 'پاک‌کردن ناموفق‌ها';

  @override
  String get clear_failed_downloads_msg => 'دانلودهای ناموفق از صف حذف شوند؟';

  @override
  String update_check_failed(String reason) {
    return 'بررسی به‌روزرسانی ممکن نشد: $reason';
  }

  @override
  String get retry_failed => 'تلاش دوباره ناموفق‌ها';

  @override
  String get backup_created => 'پشتیبان ایجاد شد';

  @override
  String backup_failed(String reason) {
    return 'پشتیبان‌گیری ناموفق بود: $reason';
  }

  @override
  String get backup_unrecognized =>
      'این فایل پشتیبانی نیست که برنامه بتواند بازیابی کند.';

  @override
  String restore_failed(String reason) {
    return 'بازیابی ممکن نشد: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'پشتیبان بازیابی شد، اما هنوز همگام نشده است: $reason\nهمگام‌سازی بعدی آن را می‌فرستد.';
  }

  @override
  String get add_chapters => 'افزودن فصل‌ها';

  @override
  String get delete_chapters => 'از کتابخانه حذف شود؟';

  @override
  String get local_chapters_files_stay =>
      'خود فایل‌ها حذف نمی‌شوند، بنابراین اسکن دوباره می‌تواند آن‌ها را برگرداند.';

  @override
  String get default0 => 'پیش‌فرض';

  @override
  String get total_chapters => 'مجموع فصل‌ها';

  @override
  String get total_episodes => 'مجموع قسمت‌ها';

  @override
  String get import_files => 'فایل‌ها';

  @override
  String get split_epub_chapters => 'تفکیک به فصل‌ها';

  @override
  String get split_epub_chapters_description =>
      'وارد کردن هر فصل EPUB به عنوان یک مورد جداگانه';

  @override
  String get dont_split_epub_chapters => 'تفکیک نشود';

  @override
  String get nothing_read_recently => 'به‌تازگی چیزی خوانده نشده است';

  @override
  String get nothing_watched_recently => 'به‌تازگی چیزی تماشا نشده';

  @override
  String get status => 'وضعیت';

  @override
  String get not_started => 'شروع‌نشده';

  @override
  String get score => 'امتیاز';

  @override
  String get start_date => 'تاریخ شروع';

  @override
  String get finish_date => 'تاریخ پایان';

  @override
  String get reading => 'در حال خواندن';

  @override
  String get on_hold => 'معلق';

  @override
  String get dropped => 'رهاشده';

  @override
  String get plan_to_read => 'برنامه‌ریزی برای خواندن';

  @override
  String get re_reading => 'خواندن مجدد';

  @override
  String get chapters => 'فصل‌ها';

  @override
  String get add_tracker => 'افزودن پیگیری';

  @override
  String get one_tracker => '۱ سرویس پیگیری';

  @override
  String n_tracker(Object n) {
    return '$n سرویس پیگیری';
  }

  @override
  String get tracking => 'پیگیری';

  @override
  String get syncing => 'همگام‌سازی';

  @override
  String get sync_starting => 'شروع همگام‌سازی…';

  @override
  String get sync_finished => 'همگام‌سازی پایان یافت';

  @override
  String get sync_pair_anew => 'جفت‌سازی دوباره';

  @override
  String get sync_unpaired => 'دیگر جفت نیست';

  @override
  String get sync_away_help =>
      'هر دو را در یک شبکه یا روی Tailscale نگه دارید.';

  @override
  String get sync_away => 'میزبان در دسترس نیست';

  @override
  String get sync_with_this_device => 'با میزبان همین دستگاه';

  @override
  String sync_with_host(String server) {
    return 'با میزبان در $server';
  }

  @override
  String get sync_never => 'هنوز همگام نشده';

  @override
  String sync_last(String when) {
    return 'آخرین همگام‌سازی: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'همگام‌شده در $time';
  }

  @override
  String get sync_failed => 'همگام‌سازی ناموفق بود';

  @override
  String get sync_restore_in_progress =>
      'همگام‌سازی نادیده گرفته شد — بازیابی در حال انجام است';

  @override
  String sync_progress_percent(Object percent) {
    return 'در حال همگام‌سازی… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'در حال همگام‌سازی…';

  @override
  String get sync_button_sync => 'اکنون همگام کن';

  @override
  String get sync_button_upload => 'فقط بارگذاری';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'کامپیوتر',
      'other': 'دستگاه',
    });
    return 'میزبان کتابخانهٔ این $_temp0 را می‌گیرد';
  }

  @override
  String get sync_button_upload_info =>
      'داده‌های این دستگاه جایگزین داده‌های میزبان در هر چیزی می‌شود که او هم دارد. چیزی از میزبان حذف نمی‌شود.';

  @override
  String get sync_button_download => 'فقط دانلود';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'رایانه',
      'other': 'دستگاه',
    });
    return 'این $_temp0 همه‌چیز را از میزبان می‌گیرد';
  }

  @override
  String get sync_button_download_info =>
      'همه‌چیز را از میزبان می‌گیرد. چیزی از این دستگاه حذف نمی‌شود.';

  @override
  String get sync_status_unauthorized => 'دوباره با میزبان جفت کنید.';

  @override
  String get sync_on => 'همگام‌سازی خودکار';

  @override
  String get sync_auto => 'هنگام باز بودن برنامه هم';

  @override
  String get sync_once => 'یک بار، در یک جهت';

  @override
  String get sync_devices => 'دستگاه‌ها';

  @override
  String get sync_when_info => 'هنگام باز کردن، ترک و بازگشت به برنامه';

  @override
  String get sync_auto_off => 'خاموش';

  @override
  String get sync_auto_5_minutes => 'هر ۵ دقیقه';

  @override
  String get sync_auto_10_minutes => 'هر ۱۰ دقیقه';

  @override
  String get sync_auto_30_minutes => 'هر ۳۰ دقیقه';

  @override
  String get sync_auto_1_hour => 'هر ۱ ساعت';

  @override
  String get sync_auto_3_hours => 'هر ۳ ساعت';

  @override
  String get sync_auto_6_hours => 'هر ۶ ساعت';

  @override
  String get sync_auto_12_hours => 'هر ۱۲ ساعت';

  @override
  String get description => 'توضیحات';

  @override
  String get reorder_navigation => 'سفارشی‌سازی ناوبری';

  @override
  String get reorder_navigation_description =>
      'ترتیب موارد ناوبری را تغییر دهید و هرکدام را بر اساس نیاز خود فعال یا غیرفعال کنید';

  @override
  String get nav_always_shown => 'همیشه نمایش داده می‌شود';

  @override
  String get nav_not_shown => 'در نوار نیست';

  @override
  String nav_shown_as(String name) {
    return 'در نوار با نام $name';
  }

  @override
  String get nav_order_help =>
      'برای تغییر ترتیب بکشید. وقتی تنها یک بخش روشن باشد، کتابخانه و فعالیت نام همان بخش را می‌گیرند.';

  @override
  String get tab_bar => 'نوار زبانه';

  @override
  String get tab_bar_glass => 'شیشه‌ای';

  @override
  String get tab_bar_plain => 'ساده';

  @override
  String get tab_bar_small => 'کوچک';

  @override
  String get show_updates_badge => 'نمایش نشان برای فصل‌های جدید';

  @override
  String get show_updates_badge_description =>
      'شمارش فصل‌های دریافت‌شده از زمان آخرین باز کردن «به‌روزرسانی‌ها»';

  @override
  String get full_screen_player => 'استفاده از تمام‌صفحه';

  @override
  String episode_progress(Object n) {
    return 'در $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قسمت',
      one: '$n قسمت',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قسمت ناموجود',
      one: '$count قسمت ناموجود',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'منابع مانگا';

  @override
  String get anime_sources => 'منابع انیمه';

  @override
  String get novel_sources => 'منابع رمان';

  @override
  String get anime_extensions => 'افزونه‌های انیمه';

  @override
  String get manga_extensions => 'افزونه‌های مانگا';

  @override
  String get novel_extensions => 'افزونه‌های رمان';

  @override
  String get extension_settings => 'تنظیمات افزونه';

  @override
  String get anime => 'انیمه';

  @override
  String get manga => 'مانگا';

  @override
  String get novel => 'رمان';

  @override
  String get library_no_category_exist => 'شما هنوز هیچ دسته‌ای ندارید';

  @override
  String get watching => 'در حال تماشا';

  @override
  String get plan_to_watch => 'برنامه‌ریزی برای تماشا';

  @override
  String get re_watching => 'تماشای مجدد';

  @override
  String get episodes => 'قسمت‌ها';

  @override
  String get download => 'دانلود';

  @override
  String get upload => 'بارگذاری';

  @override
  String get new_update_available => 'به‌روزرسانی جدید موجود است';

  @override
  String get searching_for_updates => 'در حال جستجوی به‌روزرسانی‌ها…';

  @override
  String get no_new_updates_available => 'به‌روزرسانی جدیدی در دسترس نیست';

  @override
  String get uninstall => 'حذف نصب';

  @override
  String uninstall_extension(Object ext) {
    return 'افزونه $ext حذف نصب شود؟';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'برای جستجو در همه $type دوبار ضربه بزنید';
  }

  @override
  String get show_nav_double_tap_tooltip => 'نمایش راهنمای جستجو با دوبار ضربه';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'نمایش یک راهنما روی برگه کتابخانه با این توضیح که دوبار ضربه زدن «جستجوی سراسری» را باز می‌کند';

  @override
  String already_in_library(Object source, Object title) {
    return 'عنوان «$title» از طریق $source از قبل در کتابخانه شما موجود است.';
  }

  @override
  String get add_anyway => 'افزودن در هر صورت';

  @override
  String get extension_detail => 'جزئیات افزونه';

  @override
  String get scale_type => 'نوع مقیاس';

  @override
  String get scale_type_fit_screen => 'برازش با صفحه';

  @override
  String get scale_type_stretch => 'پر کردن';

  @override
  String get scale_type_fit_width => 'برازش با عرض';

  @override
  String get scale_type_fit_height => 'برازش با ارتفاع';

  @override
  String get scale_type_original_size => 'اندازه اصلی';

  @override
  String get page_preload_amount => 'تعداد صفحه‌های پیش‌بارگیری‌شده';

  @override
  String get page_preload_amount_subtitle =>
      'تعداد صفحاتی که هنگام خواندن از قبل بارگیری می‌شوند. مقادیر بالاتر تجربه روان‌تری در خواندن ایجاد می‌کنند، اما حافظه کش و اینترنت بیشتری مصرف خواهند کرد.';

  @override
  String get image_loading_error => 'بارگیری این تصویر امکان‌پذیر نبود';

  @override
  String get page_error_no_connection => 'اتصالی نیست';

  @override
  String get page_error_busy => 'سرور مشغول است';

  @override
  String get page_error_not_found => 'صفحه پیدا نشد';

  @override
  String get add_episodes => 'افزودن قسمت‌ها';

  @override
  String get video_quality => 'کیفیت';

  @override
  String get video_subtitle => 'زیرنویس';

  @override
  String get check_for_extension_updates => 'بررسی به‌روزرسانی‌های افزونه';

  @override
  String get auto_extensions_updates => 'به‌روزرسانی خودکار افزونه‌ها';

  @override
  String get check_for_app_updates =>
      'بررسی به‌روزرسانی‌های برنامه هنگام راه‌اندازی';

  @override
  String get reading_mode => 'حالت خواندن';

  @override
  String get custom_filter => 'فیلتر سفارشی';

  @override
  String get background_from_page => 'از خود صفحه';

  @override
  String get background_from_page_hint =>
      'صفحه‌ها رنگ لبه‌های خود را می‌گیرند؛ نوارها سیاه می‌مانند';

  @override
  String get background_color => 'رنگ پس‌زمینه';

  @override
  String get white => 'سفید';

  @override
  String get black => 'سیاه';

  @override
  String get grey => 'خاکستری';

  @override
  String get automaic => 'خودکار';

  @override
  String get load_more => 'بارگیری بیشتر';

  @override
  String get cancel_all_for_this_series => 'لغو همه برای این عنوان';

  @override
  String get move_to_top => 'انتقال به بالا';

  @override
  String get move_series_to_top => 'بردن عنوان به بالا';

  @override
  String get move_to_bottom => 'انتقال به پایین';

  @override
  String get move_series_to_bottom => 'بردن عنوان به پایین';

  @override
  String get login => 'ورود';

  @override
  String login_into(Object tracker) {
    return 'ورود به $tracker';
  }

  @override
  String get email_adress => 'آدرس ایمیل';

  @override
  String get wrong_email_or_password => 'ایمیل یا رمز عبور نادرست است';

  @override
  String get password => 'رمز عبور';

  @override
  String log_out_from(Object tracker) {
    return 'خروج از $tracker؟';
  }

  @override
  String get log_out => 'خروج';

  @override
  String get update_pending => 'در انتظار به‌روزرسانی';

  @override
  String get update_all => 'به‌روزرسانی همه';

  @override
  String get backup_and_restore => 'پشتیبان‌گیری و بازیابی';

  @override
  String get create_backup => 'ایجاد پشتیبان';

  @override
  String get backup_now_without_keys => 'همه‌چیز جز کلیدها و ورودها';

  @override
  String get backup_now_all => 'همه‌چیز، همراه کلیدها و ورودها';

  @override
  String get back_up_now => 'اکنون پشتیبان بگیر';

  @override
  String get restore_backup => 'بازیابی پشتیبان';

  @override
  String get encrypt_backups => 'رمزگذاری پشتیبان‌ها';

  @override
  String get encrypt_backups_info =>
      'محافظت از فایل‌های پشتیبان با رمز عبور با استفاده از رمزگذاری AES';

  @override
  String get no_secure_storage => 'فضای ذخیره‌سازی امن پیدا نشد';

  @override
  String get no_keyring_warning =>
      'این سیستم سرویس دسته کلید در دسترسی ندارد (مانند gnome-keyring یا kwallet در Linux)، بنابراین رمز عبور را نمی‌توان به‌صورت امن ذخیره کرد.\n\nبه‌جای آن، بدون رمزگذاری در پایگاه داده محلی برنامه ذخیره شود؟ هر کسی که به داده‌های برنامه در این دستگاه دسترسی داشته باشد می‌تواند آن را بخواند.';

  @override
  String get backup_store_unencrypted => 'ذخیره بدون رمزگذاری';

  @override
  String get enter_backup_password => 'رمز عبور پشتیبان را وارد کنید';

  @override
  String get incorrect_password_try_again =>
      'رمز عبور نادرست است، دوباره امتحان کنید.';

  @override
  String get set_backup_password => 'تنظیم رمز عبور پشتیبان';

  @override
  String get confirm_password => 'تأیید رمز عبور';

  @override
  String get passwords_do_not_match => 'رمزهای عبور مطابقت ندارند';

  @override
  String get password_required_to_restore =>
      'برای بازیابی این پشتیبان به رمز عبور نیاز است.';

  @override
  String get backup_frequency => 'بسامد پشتیبان‌گیری';

  @override
  String get backup_location => 'محل پشتیبان‌گیری';

  @override
  String get backup_and_restore_warning_info =>
      'باید نسخه‌هایی از فایل‌های پشتیبان را در مکان‌های دیگر نیز نگه دارید';

  @override
  String get every_6_hours => 'هر ۶ ساعت';

  @override
  String get every_12_hours => 'هر ۱۲ ساعت';

  @override
  String get daily => 'روزانه';

  @override
  String get every_2_days => 'هر ۲ روز';

  @override
  String get weekly => 'هفتگی';

  @override
  String get restore_sync_question_title => 'این بازیابی همگام‌سازی شود؟';

  @override
  String get restore_sync_question_message_replace =>
      'این دستگاه با دستگاه‌های دیگرتان همگام می‌شود. کتابخانه بازیابی‌شده اکنون بارگذاری شود؟ محتوای پشتیبان جایگزین داده‌های آن‌ها می‌شود؛ عنوان‌هایی که در آن نیستند همان‌جا می‌مانند. در غیر این صورت چیزی بارگذاری نمی‌شود.';

  @override
  String get restore_sync_question_message_merge =>
      'این دستگاه با دستگاه‌های دیگرتان همگام می‌شود. تغییرات این بازیابی اکنون همگام شوند؟ داده‌های تازه‌تر آن‌ها حفظ می‌شوند. در غیر این صورت، در همگام‌سازی بعدی فرستاده می‌شوند.';

  @override
  String get restore_sync_question_skip => 'اکنون نه';

  @override
  String get restore_sync_question_confirm => 'بله، همگام‌سازی';

  @override
  String get restore_sync_disabled_question_title =>
      'همگام‌سازی در حال حاضر غیرفعال است';

  @override
  String get restore_sync_disabled_question_message =>
      'همگام‌سازی غیرفعال است. دوباره فعال شود و داده‌های بازیابی‌شده بارگذاری شوند؟';

  @override
  String get restore_sync_question_reenable =>
      'بله، فعال‌سازی مجدد و همگام‌سازی';

  @override
  String get restore_sync_question_keep_disabled => 'غیرفعال بماند';

  @override
  String get restore_sync_uploading =>
      'در حال همگام‌سازی داده‌های بازیابی‌شده…';

  @override
  String get restore_sync_upload_success =>
      'داده‌های بازیابی‌شده همگام‌سازی شدند';

  @override
  String get services => 'سرویس‌ها';

  @override
  String get tracking_warning_info =>
      'آنچه می‌خوانید یا تماشا می‌کنید به این سایت‌ها فرستاده می‌شود. عنوان را از «ردیابی» در صفحه‌اش پیوند دهید.';

  @override
  String get use_page_tap_zones => 'ورق‌زدن با ضربه روی کناره‌ها';

  @override
  String get manage_trackers => 'مدیریت سرویس‌های پیگیری';

  @override
  String get restore => 'بازیابی';

  @override
  String get restore_here => 'بازیابی در اینجا';

  @override
  String get save_as => 'ذخیره با نام';

  @override
  String get backups => 'پشتیبان‌ها';

  @override
  String get by_name => 'بر اساس نام';

  @override
  String get chapter_order => 'ترتیب فصل‌ها';

  @override
  String get sort_in_order => 'به ترتیب';

  @override
  String get sort_by_date => 'بر اساس تاریخ';

  @override
  String get sort_by_group => 'بر اساس گروه';

  @override
  String get sort_first_to_last => 'از اول به آخر';

  @override
  String get sort_last_to_first => 'از آخر به اول';

  @override
  String get sort_oldest_first => 'قدیمی‌ترین اول';

  @override
  String get sort_newest_first => 'تازه‌ترین اول';

  @override
  String get sort_a_to_z => 'الف تا ی';

  @override
  String get sort_z_to_a => 'ی تا الف';

  @override
  String get use_for_all_manga => 'برای همه مانگاها';

  @override
  String get use_for_all_novels => 'برای همه رمان‌ها';

  @override
  String get use_for_all_anime => 'برای همه انیمه‌ها';

  @override
  String get default_order_changed => 'ترتیب پیش‌فرض تغییر کرد';

  @override
  String get installed => 'نصب‌شده';

  @override
  String get auto_scroll => 'پیمایش خودکار';

  @override
  String get auto_scroll_continuous_only => 'فقط هنگام خواندن در حالت پیوسته';

  @override
  String get video_audio => 'صدا';

  @override
  String get player => 'پخش‌کننده';

  @override
  String get markEpisodeAsSeenSetting =>
      'در چه نقطه‌ای قسمت به‌عنوان دیده‌شده علامت‌گذاری شود';

  @override
  String get mark_duplicate_chapters_read =>
      'علامت‌گذاری شماره‌های تکراری فصل به‌عنوان خوانده‌شده';

  @override
  String get skip_read_chapters => 'رد کردن فصل‌های خوانده‌شده';

  @override
  String get skip_read_chapters_subtitle =>
      'فصل بعدی و قبلی از مواردی که قبلاً خوانده شده‌اند عبور می‌کنند.';

  @override
  String get skip_filtered_chapters => 'رد کردن فصل‌های فیلترشده';

  @override
  String get skip_duplicate_chapters => 'رد کردن فصل‌های تکراری';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'خواندن یک نسخه از هر شماره فصل، از همان اسکنلیتور در صورت وجود.';

  @override
  String get default_playback_speed_length => 'سرعت پخش پیش‌فرض';

  @override
  String get updateProgressAfterReading => 'به‌روزرسانی پیشرفت پس از خواندن';

  @override
  String get no_sources_installed => 'هیچ منبعی نصب نشده است!';

  @override
  String get show_extensions => 'نمایش افزونه‌ها';

  @override
  String get skip_back_forward_by => 'مقدار پرش به عقب و جلو';

  @override
  String get skip_back_forward_by_info => 'در پخش‌کننده، صفحه قفل و بلندخوانی';

  @override
  String get enable_auto_skip => 'رد کردن خودکار';

  @override
  String get aniskip_button_timeout => 'دکمهٔ رد کردن می‌ماند برای';

  @override
  String get skip_opening => 'رد کردن تیتراژ آغازین';

  @override
  String get skip_ending => 'رد کردن تیتراژ پایانی';

  @override
  String get skip_recap => 'رد کردن خلاصه';

  @override
  String get openings_endings => 'تیتراژ آغاز و پایان';

  @override
  String get enable_auto_skip_info =>
      'اگر خاموش باشد، به‌جای آن دکمه «رد کردن» نشان داده می‌شود';

  @override
  String get aniskip_about =>
      'زمان‌هایی که بینندگان برای بسیاری از انیمه‌ها علامت زده‌اند';

  @override
  String get aniskip_searching => 'در حال جستجوی این قسمت…';

  @override
  String get aniskip_no_times => 'برای این قسمت زمانی نیست';

  @override
  String get aniskip_no_show => 'اثر پیدا نشد';

  @override
  String get aniskip_failed => 'دسترسی به AniSkip ممکن نشد';

  @override
  String get aniskip_show => 'اثر';

  @override
  String get own_skip_times => 'زمان‌های خود این اثر';

  @override
  String get own_skip_times_info =>
      'جایی که AniSkip زمانی ندارد استفاده می‌شود.';

  @override
  String get skip_button_jumps => 'میزان پرش دکمه «رد کردن»';

  @override
  String get skip_part_opening => 'تیتراژ آغاز';

  @override
  String get skip_part_ending => 'تیتراژ پایان';

  @override
  String get skip_part_recap => 'خلاصه';

  @override
  String get skip_starts_at => 'شروع در';

  @override
  String get skip_ending_too_long =>
      'رد نشد: تیتراژ پایان باید از نصف قسمت کوتاه‌تر باشد';

  @override
  String get skip_ending_too_long_file =>
      'رد نشد: تیتراژ پایان باید کوتاه‌تر از نصف فایل باشد';

  @override
  String get opening_skipped => 'تیتراژ آغاز رد شد';

  @override
  String get ending_skipped => 'تیتراژ پایان رد شد';

  @override
  String get recap_skipped => 'خلاصه رد شد';

  @override
  String get fullscreen => 'تمام‌صفحه';

  @override
  String get fullscreen_wayland_info =>
      'در Wayland هنگام باز شدن اعمال نمی‌شود: تمام‌صفحه کردن پنجره ممکن است برنامه را از کار بیندازد (یک باگ Flutter)';

  @override
  String get update_library => 'به‌روزرسانی کتابخانه';

  @override
  String get update_category => 'به‌روزرسانی دسته';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed ناموفق',
      zero: '',
    );
    return '⁦$cur / $max⁩$_temp0';
  }

  @override
  String get library_update_running => 'به‌روزرسانی کتابخانه در حال اجراست';

  @override
  String get next_chapter => 'فصل بعدی';

  @override
  String get next_5_chapters => '۵ فصل بعدی';

  @override
  String get next_10_chapters => '۱۰ فصل بعدی';

  @override
  String get next_25_chapters => '۲۵ فصل بعدی';

  @override
  String get all_chapters => 'همه فصل‌ها';

  @override
  String get next_episode => 'قسمت بعدی';

  @override
  String get next_5_episodes => '۵ قسمت بعدی';

  @override
  String get next_10_episodes => '۱۰ قسمت بعدی';

  @override
  String get next_25_episodes => '۲۵ قسمت بعدی';

  @override
  String get all_episodes => 'همه قسمت‌ها';

  @override
  String get cover_saved => 'جلد ذخیره شد';

  @override
  String get cover_save_failed => 'ذخیره جلد ممکن نشد';

  @override
  String get cover_share_failed => 'هم‌رسانی جلد ممکن نشد';

  @override
  String get set_as_cover => 'تنظیم به‌عنوان جلد';

  @override
  String get use_this_as_cover_art => 'از این تصویر به‌عنوان جلد استفاده شود؟';

  @override
  String get save => 'ذخیره';

  @override
  String get picture_saved => 'تصویر ذخیره شد';

  @override
  String get picture_saved_to_photos => 'تصویر در «تصاویر» ذخیره شد';

  @override
  String get cover_updated => 'جلد به‌روزرسانی شد';

  @override
  String get cover_removed => 'جلد حذف شد';

  @override
  String cover_too_large(String size) {
    return 'تصویر جلد بزرگ‌تر از ۵ مگابایت است ($size مگابایت)، بنابراین رد شد.';
  }

  @override
  String get all => 'همه';

  @override
  String tv_category_hidden(Object name) {
    return '«$name» پنهان شد · برای نمایش، OK را روی «همه» نگه دارید';
  }

  @override
  String get tv_no_hidden_categories => 'دسته پنهانی نیست';

  @override
  String get include_subtitles => 'گنجاندن زیرنویس‌ها';

  @override
  String get blend_mode_default => 'پیش‌فرض';

  @override
  String get blend_mode_multiply => 'ضرب';

  @override
  String get blend_mode_screen => 'غربال';

  @override
  String get blend_mode_overlay => 'هم‌پوشانی';

  @override
  String get blend_mode_colorDodge => 'روشن‌سازی رنگ';

  @override
  String get blend_mode_lighten => 'روشن‌تر';

  @override
  String get blend_mode_colorBurn => 'تیره‌سازی رنگ';

  @override
  String get blend_mode_darken => 'تیره‌تر';

  @override
  String get blend_mode_difference => 'تفاضل';

  @override
  String get blend_mode_saturation => 'اشباع';

  @override
  String get blend_mode_softLight => 'نور ملایم';

  @override
  String get blend_mode_plus => 'جمع';

  @override
  String get blend_mode_exclusion => 'تفکیک';

  @override
  String get custom_color_filter => 'فیلتر رنگی سفارشی';

  @override
  String get color_filter_blend_mode => 'حالت آمیختگی فیلتر رنگ';

  @override
  String get enable_all => 'فعال‌سازی همه';

  @override
  String get disable_all => 'غیرفعال‌سازی همه';

  @override
  String get font => 'قلم';

  @override
  String font_download_failed(String name) {
    return 'دانلود قلم $name ممکن نشد';
  }

  @override
  String get color => 'رنگ';

  @override
  String get font_size => 'اندازه قلم';

  @override
  String get text => 'متن';

  @override
  String get border => 'حاشیه';

  @override
  String get background => 'پس‌زمینه';

  @override
  String get no_subtite_warning_message =>
      'تأثیری ندارد زیرا هیچ شیار زیرنویسی در این ویدیو وجود ندارد';

  @override
  String get grid_size => 'اندازه شبکه';

  @override
  String n_per_row(Object n) {
    return '$n در هر ردیف';
  }

  @override
  String get horizontal_continious => 'افقی پیوسته';

  @override
  String get edit_code => 'ویرایش کد';

  @override
  String get subtitles_on_by_default => 'روشن کردن زیرنویس';

  @override
  String get subtitles_on_by_default_info =>
      'اگر خاموش باشد، قسمت‌ها تا زمانی که یک تراک انتخاب کنید بدون زیرنویس شروع می‌شوند';

  @override
  String get use_libass => 'زیرنویس سبک‌دار (ASS)';

  @override
  String get use_libass_info =>
      'زیرنویس‌ها را با قلم‌ها، رنگ‌ها و جایگاه خودشان رسم می‌کند. اگر خاموش باشد، همه متن ساده با سبک شما هستند.';

  @override
  String get override_ass_subtitles => 'استفاده از سبک زیرنویس من';

  @override
  String get override_ass_subtitles_info =>
      'اندازه و رنگ‌های شما را روی همه زیرنویس‌ها، از جمله ASS، اعمال می‌کند. اگر خاموش باشد، زیرنویس‌ها از سبک پیش‌فرض خود استفاده می‌کنند';

  @override
  String get torrent_stream => 'پخش تورنت';

  @override
  String get add_torrent => 'افزودن تورنت';

  @override
  String get enter_torrent_hint_text => 'نشانی مگنت یا فایل تورنت را وارد کنید';

  @override
  String get torrent_url => 'نشانی تورنت';

  @override
  String get or => 'یا';

  @override
  String get advanced => 'پیشرفته';

  @override
  String n_hour_ago(Object hour) {
    return '$hour ساعت قبل';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours ساعت قبل';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute دقیقه قبل';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes دقیقه قبل';
  }

  @override
  String n_day_ago(Object day) {
    return '$day روز قبل';
  }

  @override
  String get now => 'اکنون';

  @override
  String get storage => 'فضای ذخیره‌سازی';

  @override
  String get cache_cleared => 'حافظه پنهان پاک شد';

  @override
  String get clear_cache => 'پاک کردن حافظه نهان';

  @override
  String get backup_source_accounts_info =>
      'حساب‌هایی که در تنظیمات منبع وارد شده‌اند فقط وقتی ذخیره می‌شوند که پشتیبان رمز عبور داشته باشد';

  @override
  String get backup_keys_and_sign_ins => 'کلیدها و ورودها';

  @override
  String get backup_keys_and_sign_ins_info =>
      'سرویس‌های پیگیری، کوکی‌ها و کلیدهای مترجم، هوش مصنوعی و گفتار';

  @override
  String get backup_keys_locked_note =>
      'فایل با رمز عبور قفل شده است. هیچ‌کس بدون آن نمی‌تواند بازش کند.';

  @override
  String get backup_lock_title => 'قفل‌کردن این پشتیبان';

  @override
  String get backup_lock_info =>
      'بدون این رمز عبور هیچ‌کس نمی‌تواند فایل را باز کند، حتی برای بازگرداندن کتابخانه‌تان. آن را جای امنی نگه دارید.';

  @override
  String get backup_use_saved_password => 'استفاده از رمز عبور پشتیبان من';

  @override
  String get backup_creating => 'در حال ایجاد پشتیبان…';

  @override
  String get backup_opening => 'در حال باز کردن پشتیبان…';

  @override
  String get backup_locked_keys_info =>
      'این پشتیبان کلیدها و ورودها را دارد. رمز عبوری را که با آن قفل شده وارد کنید.';

  @override
  String get backup_damaged => 'این فایل پشتیبان آسیب دیده یا ناقص است.';

  @override
  String get backup_holds => 'این پشتیبان شامل موارد زیر است:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورود',
      one: '$count ورود',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کلید',
      one: '$count کلید',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'کوکی‌های $count سایت',
      one: 'کوکی‌های $count سایت',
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
      other: 'کوکی‌های $count سایت',
      one: 'کوکی‌های $count سایت',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'این دستگاه برای این‌ها مقدار دیگری دارد: $names.';
  }

  @override
  String get backup_keep_device => 'نگه‌داشتن مال دستگاه';

  @override
  String get backup_use_file => 'استفاده از مال پشتیبان';

  @override
  String get backup_came_along => 'بازیابی شد:';

  @override
  String get backup_nothing_came => 'هیچ ورود یا کلیدی تغییر نکرد.';

  @override
  String get backup_by_hand =>
      'کارهایی که باید دستی انجام دهید: اگر از همگام‌سازی استفاده می‌کنید دوباره جفت کنید؛ فصل‌ها، قسمت‌ها و کتاب‌ها را دوباره دانلود یا وارد کنید؛ و خواننده کتاب را تنظیم کنید که هر دستگاه تنظیمات آن را برای خود نگه می‌دارد.';

  @override
  String get backup_keys_not_saved =>
      'برخی کلیدها یا ورودها روی این دستگاه ذخیره نشدند. آن‌ها را دوباره در تنظیمات وارد کنید.';

  @override
  String get backup_password_missing =>
      'رمز عبور روی این دستگاه نیست. آن را دوباره در «پشتیبان‌گیری و همگام‌سازی» تنظیم کنید.';

  @override
  String get create => 'ایجاد';

  @override
  String get downloads_are_limited_to_wifi =>
      'دانلودها فقط به Wi-Fi محدود هستند';

  @override
  String get android_proxy_server => 'سرور پروکسی اندروید (M-Extension-Server)';

  @override
  String get get_sync_server => 'دریافت سرور همگام‌سازی از اینجا';

  @override
  String get undefined => 'تعریف‌نشده';

  @override
  String get remove_extensions_repo => 'حذف نشانی URL مخزن';

  @override
  String get url_cannot_be_empty => 'نشانی URL نمی‌تواند خالی باشد';

  @override
  String get repo_url => 'نشانی مخزن';

  @override
  String get invalid_url_format => 'قالب نامعتبر نشانی URL';

  @override
  String get repo_url_hint => 'فهرست یک مخزن یا نشانی سایت آن';

  @override
  String get invalid_repo_source => 'منبع نامعتبر - حذفش کنید';

  @override
  String get clear_all_sources => 'پاک کردن همه منابع';

  @override
  String get clear_all_sources_msg =>
      'همه منابع، از جمله افزونه‌های نصب‌شده، را حذف می‌کند';

  @override
  String get clear_all_sources_confirm =>
      'همه منابع، از جمله افزونه‌های نصب‌شده و هر چه در ویرایشگر کد نوشته‌اید، پاک می‌شوند. این کار بازگشت‌ناپذیر است. ادامه می‌دهید؟';

  @override
  String get sources_cleared => 'منابع پاک شدند!';

  @override
  String get repo_added => 'مخزن منبع اضافه شد!';

  @override
  String get repo_already_exists => 'مخزن از قبل وجود دارد!';

  @override
  String get add_repo => 'افزودن مخزن؟';

  @override
  String get add_repo_sources_to_add =>
      'فهرست‌های افزونه‌ای که اضافه خواهند شد:';

  @override
  String get add_repo_warning =>
      'افزونه‌های این مخازن در داخل برنامه اجرا می‌شوند. فقط مخازنی را اضافه کنید که به آن‌ها اعتماد دارید.';

  @override
  String get genre_search_library => 'جستجوی ژانر در کتابخانه';

  @override
  String get genre_search_source => 'مرور در منبع';

  @override
  String get source_not_added => 'منبع نصب نیست';

  @override
  String get chapter_has_no_text => 'این فصل متنی ندارد.';

  @override
  String get load_own_subtitles => 'بارگذاری زیرنویس‌های خودتان...';

  @override
  String get search_subtitles => 'جستجوی آنلاین زیرنویس...';

  @override
  String get find_subtitles => 'یافتن زیرنویس';

  @override
  String get subtitle_fits => 'مناسب این ویدیو';

  @override
  String get subtitle_hearing => 'برای کم‌شنوایان';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'خط اول';

  @override
  String get subtitle_second_line => 'خط دوم';

  @override
  String get subtitle_by_itself => 'یافتن خودکار زیرنویس قسمت بعد';

  @override
  String get subtitle_word_timeout => 'بدون پاسخ';

  @override
  String get subtitle_word_limit => 'محدودیت';

  @override
  String get subtitle_word_refused => 'رد شد';

  @override
  String get subtitle_word_unreachable => 'آفلاین';

  @override
  String get subtitle_word_key => 'کلید رد شد';

  @override
  String get subtitle_switch_off => 'خاموش کردن';

  @override
  String get subtitle_switch_on => 'روشن کردن';

  @override
  String get subtitle_add_key => 'افزودن کلید';

  @override
  String get subtitle_change_key => 'تغییر کلید';

  @override
  String get subtitle_keys => 'کلیدهای منابع زیرنویس';

  @override
  String get subtitle_key_added => 'افزوده شده';

  @override
  String get subtitle_key_missing => 'افزوده نشده';

  @override
  String get subtitle_key_unchecked => 'ذخیره شد، اما اکنون بررسی آن ممکن نبود';

  @override
  String get subtitle_key => 'کلید';

  @override
  String get subtitle_second_delay => 'تأخیر خط دوم';

  @override
  String get learning_line_back => 'خط قبل';

  @override
  String get learning_line_again => 'دوباره';

  @override
  String get learning_line_next => 'خط بعد';

  @override
  String get learning_hold_to_see => 'برای دیدن خط نگه دارید';

  @override
  String get learning_all_lines => 'همه خط‌ها';

  @override
  String get learning_search_lines => 'جستجو در خط‌ها';

  @override
  String get learning_timing => 'زمان‌بندی';

  @override
  String get learning_tap_heard => 'خطی را که می‌شنوید لمس کنید';

  @override
  String get learning_tap_heard_info =>
      'ویدیو ادامه دارد. زیرنویس‌ها جابه‌جا می‌شوند تا این خط حالا بیاید.';

  @override
  String learning_later(String seconds) {
    return 'اکنون $seconds ثانیه دیرتر از فایل';
  }

  @override
  String learning_earlier(String seconds) {
    return 'اکنون $seconds ثانیه زودتر از فایل';
  }

  @override
  String get learning_lines_so_far =>
      'این زیرنویس داخل فایل ویدیوست، برای همین خط‌هایش هنگام پخش فهرست می‌شوند';

  @override
  String get learning_lines_pictures =>
      'این زیرنویس‌ها تصویرند و نمی‌توان فهرستشان کرد';

  @override
  String get learning_lines_none => 'هیچ زیرنویسی روشن نیست';

  @override
  String get learning_no_words => 'واژه‌ای آنجا پیدا نشد';

  @override
  String get learning_read_failed => 'خواندن تصویر ممکن نشد';

  @override
  String extension_notes(Object notes) {
    return 'یادداشت‌ها: $notes';
  }

  @override
  String get unsupported_repo => 'این مخزن یک فهرست افزونه پشتیبانی‌شده نیست.';

  @override
  String get adding_repo => 'در حال افزودن مخزن...';

  @override
  String get repo_unreachable =>
      'دسترسی به مخزن ممکن نشد. اتصال خود را بررسی کنید.';

  @override
  String get end_of_chapter => 'پایان فصل';

  @override
  String get chapter_completed => 'فصل کامل شد';

  @override
  String get continue_to_next_chapter => 'برای خواندن فصل بعدی ادامه دهید';

  @override
  String get no_next_chapter => 'فصل بعدی وجود ندارد';

  @override
  String get nothing_to_resume => 'هنوز چیزی برای ادامه نیست';

  @override
  String get you_have_finished_reading => 'خواندن را به پایان رساندید';

  @override
  String get return_to_the_list_of_chapters => 'بازگشت به فهرست فصل‌ها';

  @override
  String get read_next => 'خواندن بعدی';

  @override
  String get watch_next => 'تماشای بعدی';

  @override
  String count_left(int count) {
    return '$count باقی‌مانده';
  }

  @override
  String percent_left(int percent) {
    return '$percent% باقی‌مانده';
  }

  @override
  String n_downloaded(int count) {
    return '$count دانلودشده';
  }

  @override
  String n_unread(int count) {
    return '$count خوانده‌نشده';
  }

  @override
  String n_unwatched(int count) {
    return '$count دیده‌نشده';
  }

  @override
  String get hwdec => 'رمزگشای سخت‌افزاری';

  @override
  String get enable_hardware_accel => 'شتاب سخت‌افزاری';

  @override
  String get enable_hardware_accel_info =>
      'اگر ویدیو گیر می‌کند، تصویر خراب می‌شود یا برنامه بسته می‌شود، آن را تغییر دهید';

  @override
  String get track_library_navigate => 'نمایش در کتابخانه';

  @override
  String get track_library_add_confirm =>
      'این عنوان به کتابخانه شما افزوده شود؟';

  @override
  String get tracker_not_signed_in =>
      'وارد نشده‌اید. از تنظیمات > پیگیری وارد شوید.';

  @override
  String tracker_linked(String tracker) {
    return 'به $tracker پیوند داده شد';
  }

  @override
  String mark_range_as_read(String range) {
    return 'علامت‌گذاری $range به‌عنوان خوانده‌شده';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'علامت‌گذاری $range به‌عنوان دیده‌شده';
  }

  @override
  String get tracker_unlink => 'قطع پیوند';

  @override
  String get tracker_not_on_list => 'در فهرست شما نیست';

  @override
  String get tracker_checking => 'در حال بررسی فهرست شما…';

  @override
  String get tracker_check_failed => 'بررسی فهرست شما ممکن نشد';

  @override
  String tracker_add_as(String tracker) {
    return 'افزودن به $tracker با وضعیت';
  }

  @override
  String tracker_at_episode(int number) {
    return 'شما در قسمت $number هستید';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'شما در فصل $number هستید';
  }

  @override
  String get tracker_is_this_it => 'همین است؟';

  @override
  String get tracker_link_it => 'بله، پیوندش دهید';

  @override
  String get tracker_search_another => 'جستجوی مورد دیگر';

  @override
  String get tracker_finished => 'تمام‌شده';

  @override
  String get format_ona => 'سریال وب';

  @override
  String get format_movie => 'فیلم';

  @override
  String get format_tv => 'سریال تلویزیونی';

  @override
  String get format_special => 'ویژه';

  @override
  String get format_music => 'موزیک ویدیو';

  @override
  String get format_one_shot => 'تک‌قسمتی';

  @override
  String get format_light_novel => 'لایت ناول';

  @override
  String get tracker_airing => 'در حال پخش';

  @override
  String get tracker_not_out => 'هنوز منتشر نشده';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired از $count قسمت';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'باز کردن در $tracker';
  }

  @override
  String get tracker_stop_info => 'فهرست شما در سایت همان‌طور می‌ماند';

  @override
  String get tracker_remove_from_list => 'حذف از فهرست من';

  @override
  String get tracker_remove_info =>
      'وضعیت، امتیاز و تاریخ‌ها را آنجا حذف می‌کند';

  @override
  String tracker_removed(String tracker) {
    return 'از فهرست $tracker شما حذف شد';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'حذف از فهرست $tracker شما ممکن نشد';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'پیگیری در $tracker متوقف شد';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'فصل $number در $tracker مورد جداگانه‌ای است';
  }

  @override
  String get tracker_link => 'پیوند';

  @override
  String tracker_link_season(int number) {
    return 'پیوند فصل $number';
  }

  @override
  String get tracker_link_all => 'بله، همه را پیوند دهید';

  @override
  String get tracker_link_all_seasons => 'پیوند همهٔ فصل‌ها';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'فصل‌های $tracker با قسمت‌های اینجا جور در نمی‌آیند';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'فصل‌های $tracker بارگیری نشدند';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries مدخل، $episodes قسمت';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return '$here شما شمارهٔ $number از $season است';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return '$here شما شمارهٔ $number است';
  }

  @override
  String tracker_mark_before(int count) {
    return '$count مورد پیش از آن را تکمیل‌شده علامت بزنید';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'اینجا تا $number دیده‌اید';
  }

  @override
  String tracker_other_seasons(int count) {
    return '$count فصل دیگر';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first تا $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'از قسمت $number شروع می‌شود';
  }

  @override
  String get tracker_begins_title => 'از قسمت شروع می‌شود';

  @override
  String tracker_later_seasons(int count) {
    return '$count فصل بعدی';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '$count فصل قبلی';
  }

  @override
  String get tracker_tab_series_movies => 'سریال‌ها و فیلم‌ها';

  @override
  String get track_library_switch => 'تغییر به یک سرویس پیگیری دیگر';

  @override
  String get go_back => 'بازگشت';

  @override
  String get enable_discord_rpc => 'فعال‌سازی Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'مخفی کردن Discord RPC در حالت ناشناس';

  @override
  String get rpc_show_reading_watching_progress =>
      'نمایش فصل فعلی در Discord (نیازمند راه‌اندازی مجدد)';

  @override
  String get rpc_show_title => 'نمایش عنوان فعلی در Discord';

  @override
  String get rpc_show_cover_image => 'نمایش تصویر جلد فعلی در Discord';

  @override
  String get enable_mpv => 'فعال‌سازی شیدرها / اسکریپت‌های mpv';

  @override
  String get custom_buttons_need_mpv =>
      'دکمه‌های سفارشی فقط وقتی این گزینه روشن است کار می‌کنند. برای باز کردن تنظیمات پیشرفته ضربه بزنید.';

  @override
  String get mpv_info => 'پشتیبانی از اسکریپت‌های .js در مسیر mpv/scripts/';

  @override
  String get mpv_redownload => 'بازیابی فایل‌های mpv';

  @override
  String get mpv_redownload_info =>
      'فایل‌های پیکربندی قدیمی را با فایل‌های جدید جایگزین می‌کند';

  @override
  String get mpv_download =>
      'mpv به فایل‌های تنظیماتش نیاز دارد. اکنون افزوده شوند؟';

  @override
  String get mpv_reset_message =>
      'mpv.conf، input.conf، سایه‌زن‌ها و اسکریپت‌ها با نسخه همراه برنامه جایگزین می‌شوند. تغییرات شما در آن‌ها از بین می‌رود.';

  @override
  String get mpv_config_ready => 'فایل‌های پیکربندی MPV آماده‌اند';

  @override
  String get mpv_config_folder_failed =>
      'پوشه mpv باز نشد. بررسی کنید برنامه اجازه استفاده از فضای ذخیره‌سازی داشته باشد.';

  @override
  String get custom_buttons => 'دکمه‌های سفارشی';

  @override
  String get custom_buttons_info =>
      'کد Lua را با دکمه‌های سفارشی اجرا کنید. فقط کدی را که به آن اعتماد دارید اضافه کنید';

  @override
  String get custom_buttons_edit => 'ویرایش دکمه‌های سفارشی';

  @override
  String get custom_buttons_add => 'افزودن دکمه سفارشی';

  @override
  String get custom_buttons_added => 'دکمه سفارشی اضافه شد!';

  @override
  String get custom_buttons_delete => 'حذف دکمه سفارشی';

  @override
  String get custom_buttons_text => 'متن دکمه';

  @override
  String get custom_buttons_text_req => 'متن دکمه الزامی است';

  @override
  String get custom_buttons_js_code => 'کد Lua';

  @override
  String get custom_buttons_js_code_req => 'کد Lua الزامی است';

  @override
  String get custom_buttons_js_code_long => 'کد Lua (با لمس طولانی)';

  @override
  String get custom_buttons_startup => 'کد Lua (هنگام راه‌اندازی)';

  @override
  String get custom_buttons_add_warning =>
      'این دکمه کد Lua زیر را در پخش‌کننده ویدیو اجرا می‌کند که می‌تواند به فایل‌های شما دسترسی داشته باشد و برنامه‌ها را اجرا کند. تنها در صورتی آن را اضافه کنید که به منبع این پیوند اعتماد دارید.';

  @override
  String get enable_gpu_next => 'فعال‌سازی gpu-next (فقط اندروید)';

  @override
  String get enable_gpu_next_info => 'یک بک‌اند جدید برای رندر ویدیو';

  @override
  String get debanding => 'نوارزدایی';

  @override
  String get debanding_none => 'هیچ';

  @override
  String get use_yuv420p => 'استفاده از فرمت پیکسلی YUV420P';

  @override
  String get use_yuv420p_info =>
      'ممکن است مشکل صفحه سیاه را در برخی کدک‌های ویدیویی برطرف کند، همچنین می‌تواند عملکرد را به بهای کاهش کیفیت بهبود دهد';

  @override
  String get audio_preferred_languages => 'زبان‌های ترجیحی';

  @override
  String get audio_languages_help =>
      'ویدیویی با چند باند صوتی با نخستین زبانی از این فهرست که داشته باشد آغاز می‌شود.';

  @override
  String get enable_audio_pitch_correction => 'فعال‌سازی تصحیح زیروبمی صدا';

  @override
  String get enable_audio_pitch_correction_info =>
      'از زیر شدن صدا در سرعت‌های بالاتر و بم شدن آن در سرعت‌های پایین‌تر جلوگیری می‌کند';

  @override
  String get audio_channels => 'کانال‌های صوتی';

  @override
  String get audio_channels_auto => 'خودکار';

  @override
  String get audio_channels_auto_safe => 'خودکار (ایمن)';

  @override
  String get audio_channels_mono => 'مونو';

  @override
  String get audio_channels_stereo => 'استریو';

  @override
  String get audio_channels_reverse_stereo => 'استریوی معکوس';

  @override
  String get volume_boost_cap => 'سقف تقویت صدا';

  @override
  String get subtitle_delay => 'تأخیر';

  @override
  String get subtitle_timing => 'زمان‌بندی زیرنویس';

  @override
  String get timing => 'زمان‌بندی';

  @override
  String get audio_delay => 'تأخیر صدا';

  @override
  String get audio_delay_subtitle =>
      'صدا را دیرتر (مثبت) یا زودتر (منفی) از تصویر پخش می‌کند. از یک قسمت به قسمت بعدی حفظ می‌شود.';

  @override
  String get subtitle_speed => 'سرعت';

  @override
  String get tracks => 'ترک‌ها';

  @override
  String get playback_speed => 'سرعت پخش';

  @override
  String get shaders => 'شیدرها';

  @override
  String get stats_toggle => 'نمایش/پنهان‌کردن آمار';

  @override
  String stats_page(int page) {
    return 'صفحه آمار $page';
  }

  @override
  String get clear_shaders => 'برداشتن سایه‌زن‌ها';

  @override
  String get video_fit => 'تناسب';

  @override
  String get calendar_info =>
      'تاریخ‌ها از منبع، Bangumi یا AniList می‌آیند. اگر تاریخی ندهند، از انتشارهای قبلی تخمین زده می‌شود.';

  @override
  String in_n_day(Object days) {
    return '$days روز دیگر';
  }

  @override
  String in_n_days(Object days) {
    return '$days روز دیگر';
  }

  @override
  String get clear_library => 'پاک‌سازی کتابخانه';

  @override
  String get clear_library_desc =>
      'انتخاب برای پاک‌سازی تمام ورودی‌های مانگا، انیمه و/یا رمان';

  @override
  String watch_order_source_community_list(String name, String author) {
    return 'فهرست $name از $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'مجموعه رسمی Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'مجموعه Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'فصل‌های $title';
  }

  @override
  String get watch_order_select_source => 'منبع ترتیب';

  @override
  String get watch_order_incomplete => 'ممکن است برخی عنوان‌ها جا افتاده باشند';

  @override
  String watch_order_season(int number) {
    return 'فصل $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'قسمت $number';
  }

  @override
  String get local_folder_structure => 'ساختار پوشه محلی';

  @override
  String get local_folder => 'پوشه‌های محلی';

  @override
  String get add_local_folder => 'افزودن پوشه محلی';

  @override
  String get rescan_local_folder => 'پویش مجدد همه پوشه‌های محلی';

  @override
  String get clear_local_library => 'پاک‌سازی کتابخانه محلی';

  @override
  String get clear_local_library_desc =>
      'حذف ورودی‌های پوشه محلی و آرشیو از کتابخانه';

  @override
  String get clear_local_library_msg =>
      'این کار ورودی‌های پوشه محلی و آرشیو را از کتابخانه شما حذف می‌کند. عنوان‌های پوشه‌ها پیشرفت خواندنشان را نگه می‌دارند و اسکن بعدی آن‌ها را برنمی‌گرداند. عنوان‌های واردشده همراه با نسخه‌ای که برنامه از فایل‌هایشان نگه داشته حذف می‌شوند؛ فایل‌های داخل پوشه‌های شما باقی می‌مانند.';

  @override
  String get custom => 'سفارشی';

  @override
  String failed_to_create_cbz(Object error) {
    return 'خطا در ایجاد CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'خطا در خواندن تصویر جلد: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'خطا در خواندن متادیتا: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'خطا در خواندن تصویر جلد فصل: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'خطا در خواندن تصویر جلد آرشیو: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'خطا در دریافت کتابخانه محلی: $error';
  }

  @override
  String get export_metadata => 'برون‌بری متادیتا';

  @override
  String get exported => 'برون‌بری شد';

  @override
  String failed_to_export_metadata(Object error) {
    return 'خطا در برون‌بری متادیتا: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'راه‌اندازی Cloudflare Resolution Webview Server ناموفق بود.';

  @override
  String get cloudflare_add_bypass_url =>
      'بررسی Cloudflare. در تنظیمات > منابع یک نشانی دورزدن اضافه کنید.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'توکن $tracker منقضی شده است';
  }

  @override
  String get video_list_empty => 'فهرست ویدیوها خالی است';

  @override
  String get video_ended_early => 'ویدیو زودتر از موعد تمام شد';

  @override
  String get show_controls => 'نمایش کنترل‌ها';

  @override
  String get hide_controls => 'پنهان کردن کنترل‌ها';

  @override
  String could_not_launch_url(Object url) {
    return 'باز کردن $url ممکن نشد';
  }

  @override
  String get text_align => 'تراز متن';

  @override
  String get text_align_left => 'چین از چپ';

  @override
  String get text_align_center => 'وسط‌چین';

  @override
  String get text_align_right => 'چین از راست';

  @override
  String get text_align_justify => 'تراز دوطرفه';

  @override
  String get line_height => 'ارتفاع خط';

  @override
  String get show_scroll_percentage => 'نمایش درصد پیمایش';

  @override
  String get remove_extra_paragraph_spacing => 'حذف فاصله اضافی پاراگراف';

  @override
  String select_label_color(Object label) {
    return 'انتخاب رنگ $label';
  }

  @override
  String get default_user_agent => 'عامل کاربر پیش‌فرض';

  @override
  String get forceLandscapeMode => 'اجبار حالت افقی';

  @override
  String get remember_player_volume => 'به‌خاطر سپردن میزان صدا';

  @override
  String get picture_in_picture => 'تصویر در تصویر';

  @override
  String get pip_on_leave => 'تصویر در تصویر هنگام خروج از برنامه';

  @override
  String get pip_on_leave_info =>
      'با رفتن به صفحه اصلی، ویدیو در پنجره‌ای کوچک ادامه می‌یابد';

  @override
  String get keep_audio_in_background => 'ادامه پخش صدا در پس‌زمینه';

  @override
  String get keep_audio_in_background_info =>
      'وقتی گوشی را قفل می‌کنید یا بدون تصویر در تصویر از برنامه خارج می‌شوید، صدا ادامه می‌یابد و از صفحه قفل کنترل می‌شود. اگر خاموش باشد، ویدیو تا بازگشت شما متوقف می‌ماند.';

  @override
  String get remember_player_volume_subtitle =>
      'شروع هر قسمت با همان میزان صدایی که قسمت قبلی با آن پایان یافت';

  @override
  String get remember_player_brightness => 'به‌خاطر سپردن روشنایی';

  @override
  String get dns_over_https => 'پروتکل DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'ارائه‌دهنده DNS';

  @override
  String get tracked => 'پیگیری‌شده';

  @override
  String get auth_unlock_msg => 'برای باز کردن قفل Tabiyomi احراز هویت کنید';

  @override
  String get app_locked => 'برنامه Tabiyomi قفل است';

  @override
  String get authenticating => 'در حال احراز هویت...';

  @override
  String get lock => 'قفل';

  @override
  String get unlock => 'باز کردن قفل';

  @override
  String get reader_locked_hint =>
      'صفحه قفل است. لمس کنید و نگه دارید، سپس برای باز کردن روی قفل ضربه بزنید.';

  @override
  String get security => 'امنیت';

  @override
  String get auth_to_change_security_setting =>
      'برای تغییر تنظیمات امنیتی احراز هویت کنید';

  @override
  String get auth_locked_out =>
      'تلاش‌ها بیش از حد بود. کمی صبر کنید، یا ابتدا دستگاه را با رمز آن باز کنید.';

  @override
  String get auth_failed => 'هویت شما تأیید نشد. دوباره تلاش کنید.';

  @override
  String get app_lock => 'قفل برنامه';

  @override
  String get app_lock_delay => 'قفل شدن پس از';

  @override
  String get app_lock_delay_immediately => 'هنگام خروج از برنامه';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n دقیقه دوری';
  }

  @override
  String get app_lock_delay_launch_only => 'فقط هنگام شروع برنامه';

  @override
  String get secure_screen => 'صفحه امن';

  @override
  String get secure_screen_subtitle =>
      'برنامه را در جابه‌جاگر برنامه‌ها پنهان می‌کند.';

  @override
  String get secure_screen_subtitle_android =>
      'برنامه را در جابه‌جاگر برنامه‌ها، عکس‌ها و ضبط‌های صفحه پنهان می‌کند.';

  @override
  String get secure_screen_never => 'هرگز';

  @override
  String get secure_screen_incognito => 'در حالت ناشناس';

  @override
  String get secure_screen_always => 'همیشه';

  @override
  String get background_work => 'فعالیت پس‌زمینه';

  @override
  String get background_work_in_progress => 'در حال کار…';

  @override
  String get background_downloading => 'در حال دانلود';

  @override
  String get background_updating_library => 'در حال به‌روزرسانی کتابخانه';

  @override
  String get background_restoring => 'در حال بازیابی پشتیبان';

  @override
  String get background_syncing => 'در حال همگام‌سازی';

  @override
  String get background_casting => 'در حال پخش روی تلویزیون';

  @override
  String get background_cancel_downloads => 'لغو دانلودها';

  @override
  String get background_stop_update => 'توقف به‌روزرسانی';

  @override
  String get hide_notification_content => 'پنهان کردن محتوای اعلان';

  @override
  String get hide_notification_content_subtitle =>
      'اعلان‌ها فعالیت برنامه را بدون ذکر نام مجموعه یا فصل‌ها نشان می‌دهند';

  @override
  String get require_biometric_or_device_credential =>
      'نیاز به بیومتریک یا اطلاعات احراز هویت دستگاه برای باز کردن برنامه';

  @override
  String get biometric_or_device_credential_not_available =>
      'احراز هویت بیومتریک در این دستگاه در دسترس نیست';

  @override
  String get app_lock_description =>
      'هنگام باز کردن برنامه، و هنگام بازگشت به آن پس از مهلتی که تعیین کرده‌اید، باز کردن قفل خواسته می‌شود.';

  @override
  String get keep_screen_on => 'روشن نگه داشتن صفحه';

  @override
  String get webtoon_side_padding => 'حاشیه کناری وب‌تون';

  @override
  String get show_page_gaps => 'نمایش فاصله بین صفحات';

  @override
  String get invert_colors => 'معکوس کردن رنگ‌ها';

  @override
  String get grayscale => 'طیف خاکستری';

  @override
  String get brightness => 'روشنایی';

  @override
  String get video_filters => 'فیلترهای ویدیو';

  @override
  String get video_filter_contrast => 'کنتراست';

  @override
  String get video_filter_saturation => 'اشباع رنگ';

  @override
  String get video_filter_gamma => 'گاما';

  @override
  String get video_filter_hue => 'فام';

  @override
  String get volume => 'میزان صدا';

  @override
  String get contrast => 'کنتراست';

  @override
  String get saturation => 'اشباع رنگ';

  @override
  String get navigation_layout => 'چیدمان ناوبری';

  @override
  String get nav_layout_default => 'پیش‌فرض';

  @override
  String get nav_layout_l_shaped => 'طرح L-شکل';

  @override
  String get nav_layout_kindle => 'سبک Kindle';

  @override
  String get nav_layout_edge => 'لبه';

  @override
  String get nav_layout_right_and_left => 'راست و چپ';

  @override
  String get nav_layout_disabled => 'غیرفعال';

  @override
  String get color_enhancements => 'بهبود رنگ';

  @override
  String get total => 'مجموع';

  @override
  String get mean_per_title => 'میانگین برای هر عنوان';

  @override
  String get completion_rate => 'نرخ تکمیل';

  @override
  String get watching_time => 'زمان تماشا';

  @override
  String get reading_time => 'زمان مطالعه';

  @override
  String duration_days(int count) {
    return '$count روز';
  }

  @override
  String duration_hours(int count) {
    return '$count ساعت';
  }

  @override
  String duration_minutes(int count) {
    return '$count دقیقه';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes دقیقه $seconds ثانیه';
  }

  @override
  String get read_percentage => 'درصد خوانده‌شده';

  @override
  String get watched_percentage => 'درصد تماشاشده';

  @override
  String get entries => 'عنوان‌ها';

  @override
  String get android_proxy_server_mihon => 'سرور پروکسی اندروید (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'دانلود و پیکربندی سرور پروکسی لازم برای استفاده از افزونه‌های Mihon';

  @override
  String get mihon_proxy_server => 'سرور پروکسی Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'پیش از استفاده از افزونه‌های Mihon، بسته سرور پروکسی را دانلود کنید. این بسته شامل JRE و فایل JAR سرور افزونه است.';

  @override
  String get checking_files => 'در حال بررسی فایل‌ها';

  @override
  String get files_installed => 'فایل‌های نصب‌شده';

  @override
  String get files_missing => 'فایل‌های ناموجود';

  @override
  String get update_files => 'به‌روزرسانی فایل‌ها';

  @override
  String get up_to_date => 'به‌روز';

  @override
  String get detect_files_in_selected_folder =>
      'شناسایی فایل‌ها در پوشه انتخاب‌شده';

  @override
  String get preparing_download => 'آماده‌سازی دانلود...';

  @override
  String get install_location => 'محل نصب';

  @override
  String get jre_executable => 'فایل اجرایی JRE';

  @override
  String get extension_server_jar => 'فایل JAR سرور افزونه';

  @override
  String get installed_version => 'نسخه نصب‌شده';

  @override
  String get latest_version => 'آخرین نسخه';

  @override
  String get set_proxy_address => 'تنظیم آدرس پروکسی';

  @override
  String get no_newer_proxy_server_release_available =>
      'نسخه جدیدتری از سرور پروکسی در دسترس نیست.';

  @override
  String get could_not_check_proxy_server_updates =>
      'بررسی به‌روزرسانی‌های سرور پروکسی امکان‌پذیر نبود.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'بسته دانلودشده حاوی فایل‌های مورد انتظار نیست.';

  @override
  String get extension_server_files_ready =>
      'فایل‌های سرور افزونه آماده هستند.';

  @override
  String get select_extension_server_folder => 'انتخاب پوشه سرور افزونه';

  @override
  String get selected_folder_does_not_exist => 'پوشه انتخاب‌شده وجود ندارد.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'هیچ فایل سرور افزونه‌ای در پوشه انتخاب‌شده یافت نشد.';

  @override
  String get extension_server_files_linked =>
      'فایل‌های سرور افزونه پیوند داده شدند.';

  @override
  String get extension_server_action_failed =>
      'انجام نشد. اتصال خود و قابل‌نوشتن بودن پوشه را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get proxy_server_ip_hint =>
      'آدرس IP سرور (مانند 10.0.0.5 یا https://example.com)';

  @override
  String get not_configured => 'پیکربندی نشده';

  @override
  String get stop => 'توقف';

  @override
  String get webview => 'نمای وب';

  @override
  String get website => 'وب‌سایت';

  @override
  String get sort_and_display => 'مرتب‌سازی و نمایش';

  @override
  String get groups => 'گروه‌ها';

  @override
  String go_to_number(String number) {
    return 'رفتن به $number';
  }

  @override
  String get go_to_chapter => 'رفتن به فصل';

  @override
  String get go_to_episode => 'رفتن به قسمت';

  @override
  String get number_word => 'شماره';

  @override
  String get go => 'برو';

  @override
  String get not_installed => 'نصب نیست';

  @override
  String get read_more => 'بیشتر';

  @override
  String get read_less => 'کمتر';

  @override
  String get tts => 'تبدیل متن به گفتار';

  @override
  String get tts_speed => 'سرعت';

  @override
  String get tts_pitch => 'زیروبمی';

  @override
  String get tts_read_on => 'ادامه خواندن در فصل بعد';

  @override
  String get tts_language => 'زبان';

  @override
  String get tts_stop => 'توقف';

  @override
  String get tts_play => 'پخش';

  @override
  String get tts_pause => 'مکث';

  @override
  String get tts_previous => 'جملهٔ قبلی';

  @override
  String get tts_next => 'جملهٔ بعدی';

  @override
  String tts_error(String message) {
    return 'بلندخوانی ناموفق بود: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'دانلود واژه‌نامه برای معنی واژه‌ها ($size)';
  }

  @override
  String get story_so_far => 'داستان تا اینجا';

  @override
  String get bar_story => 'داستان';

  @override
  String get story_who => 'این کیست؟';

  @override
  String story_up_to_chapter(String chapter) {
    return 'تا فصل $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'نخستین بار در فصل $chapter';
  }

  @override
  String get story_up_to_page => 'تا این صفحه';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'آخرین بار $weeks هفته پیش خوانده شد',
      one: 'آخرین بار $weeks هفته پیش خوانده شد',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'همهٔ جاها';

  @override
  String get story_ask_more => 'بیشتر بپرس';

  @override
  String get story_longer => 'بلندتر';

  @override
  String get story_nothing => 'تا این صفحه متنی برای تکیه کردن نیست';

  @override
  String story_sent(String service) {
    return '$service بخش‌هایی از کتاب تا این صفحه، عنوان و نویسنده آن و پرسش‌هایتان را دریافت می‌کند.';
  }

  @override
  String get story_sent_free =>
      'ممکن است Google آنچه با کلیدهای رایگان فرستاده می‌شود را برای بهبود محصولاتش به کار برد.';

  @override
  String get tts_dialogue_voice => 'صدای گفت‌وگو';

  @override
  String get tts_dialogue_voice_info => 'صدایی دیگر برای آنچه در گیومه آمده';

  @override
  String get tts_dialogue_voice_off => 'یک صدا همه‌چیز را می‌خواند';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'پاراگراف $current از $total';
  }

  @override
  String get tts_default => 'پیش‌فرض';

  @override
  String get tts_azure => 'صداهای Azure';

  @override
  String get tts_azure_about =>
      'صداهای طبیعی، مانند Ava، Andrew، 晓晓 و 云希، با کلید رایگان خودتان';

  @override
  String get tts_azure_key => 'کلید گفتار';

  @override
  String get tts_azure_region => 'منطقه';

  @override
  String get tts_azure_check => 'بررسی';

  @override
  String tts_azure_ok(int count) {
    return 'کلید کار می‌کند: $count صدا در دسترس است.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'این ماه: $used از ۵۰۰٬۰۰۰ نویسه رایگان';
  }

  @override
  String get tts_azure_help =>
      'در درگاه Azure یک منبع Speech بسازید؛ رده رایگان F0 آن ماهانه ۵۰۰٬۰۰۰ نویسه را پوشش می‌دهد.';

  @override
  String tts_azure_fallback(String message) {
    return 'صدای Azure در دسترس نیست، پس صدای سیستم ادامه می‌دهد: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech کلید را نپذیرفت. کلید و منطقه را بررسی کنید.';

  @override
  String get azure_fail_refused =>
      'Azure Speech درخواست را رد کرد: مشکل از کلید، منطقه یا نویسه‌های رایگان این ماه است.';

  @override
  String get azure_fail_limit =>
      'به سقف سهمیه یا محدودیت نرخ درخواست Azure Speech رسیده‌اید.';

  @override
  String get azure_fail_voice =>
      'Azure Speech درخواست را نپذیرفت؛ بررسی کنید که این صدا در این منطقه وجود داشته باشد.';

  @override
  String get azure_fail_timeout => 'مهلت پاسخ Azure Speech تمام شد.';

  @override
  String get azure_fail_network =>
      'دسترسی به Azure Speech ممکن نشد. اتصال و منطقه را بررسی کنید.';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech ناموفق بود: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech فهرستی ناخوانا فرستاد.';

  @override
  String get azure_fail_no_audio => 'Azure Speech صدایی نفرستاد.';

  @override
  String get azure_fail_key_removed => 'کلید Azure Speech حذف شد.';

  @override
  String get tts_fail_refused => 'سیستم متن را نپذیرفت.';

  @override
  String get tts_fail_no_voice => 'هیچ صدایی روی این دستگاه نصب نیست.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'ذخیره صدا ممکن نشد: $reason';
  }

  @override
  String get tts_fail_read_audio => 'فایل صدا خوانده نشد.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'پخش صدا ممکن نشد: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'تصویری در پوشه نیست: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'تصویری در آرشیو نیست: $path';
  }

  @override
  String get book_not_a_book => 'فایل کتاب نیست';

  @override
  String get book_no_package => 'سند بسته وجود ندارد';

  @override
  String book_part_unreadable(String part) {
    return '$part خوانا نیست';
  }

  @override
  String image_not_loaded(String name) {
    return 'تصویر بارگیری نشد: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'بدون کوچک‌نمایی در نوارهای بلند';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'بزرگ‌نمایی با دوبار ضربه در وب‌تون';

  @override
  String get navigate_to_pan => 'جابه‌جایی صفحه بزرگ‌شده پیش از ورق‌زدن';

  @override
  String get navigate_to_pan_subtitle =>
      'ورق‌زدن ابتدا روی صفحه بزرگ‌شده حرکت می‌کند';

  @override
  String get split_wide_pages => 'تقسیم صفحات عریض';

  @override
  String get dual_page_invert => 'معکوس کردن نیم‌صفحه‌های برش‌خورده';

  @override
  String get dual_page_rotate_to_fit => 'چرخش برای تناسب';

  @override
  String get dual_page_rotate_to_fit_invert => 'معکوس کردن جهت چرخش';

  @override
  String get double_page_single_first_page => 'صفحه اول تکی';

  @override
  String get double_page_single_first_page_subtitle =>
      'نمایش صفحه اول به‌تنهایی در حالت دوصفحه‌ای';

  @override
  String get double_page_auto => 'حالت دوصفحه‌ای خودکار';

  @override
  String get double_page_auto_subtitle =>
      'تغییر خودکار به حالت دوصفحه‌ای در جهت افقی';

  @override
  String get landscape_zoom => 'بزرگ‌نمایی خودکار در حالت افقی';

  @override
  String get zoom_start_position => 'موقعیت شروع بزرگ‌نمایی';

  @override
  String get zoom_start_left => 'چپ';

  @override
  String get zoom_start_right => 'راست';

  @override
  String get zoom_start_center => 'مرکز';

  @override
  String get tapping_inversion => 'معکوس‌سازی ضربه';

  @override
  String get tapping_inversion_none => 'هیچ‌کدام';

  @override
  String get tapping_inversion_horizontal => 'افقی';

  @override
  String get tapping_inversion_vertical => 'عمودی';

  @override
  String get tapping_inversion_both => 'هر دو';

  @override
  String get flash_on_page_change => 'فلاش هنگام تغییر صفحه';

  @override
  String get flash_on_page_change_subtitle =>
      'ابزار کمکی جلوگیری از ماندگاری تصویر AMOLED';

  @override
  String get flash_color => 'رنگ فلاش';

  @override
  String get flash_color_black => 'سیاه';

  @override
  String get flash_color_white => 'سفید';

  @override
  String get flash_color_white_black => 'سفید و سیاه';

  @override
  String get show_navigation_overlay_on_start =>
      'نمایش راهنمای ناوبری هنگام شروع';

  @override
  String get reader_hide_threshold =>
      'مقدار پیمایشی که کنترل‌ها را پنهان می‌کند';

  @override
  String get reader_hide_threshold_highest => 'کوتاه‌ترین (5 px)';

  @override
  String get reader_hide_threshold_high => 'کوتاه (13 px)';

  @override
  String get reader_hide_threshold_low => 'بلند (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'بلندترین (47 px)';

  @override
  String get error_no_pages_available => 'خطا: صفحه‌ای موجود نیست';

  @override
  String get app_ui_scale => 'اندازه متن';

  @override
  String get app_ui_scale_subtitle =>
      'متن، دکمه‌ها و نمادها را بزرگ‌تر یا کوچک‌تر می‌کند';

  @override
  String get allow_concurrent_downloads => 'اجازه دانلودهای هم‌زمان';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'دانلود هم‌زمان از چند منبع. از هر منبع همچنان یک فصل در هر بار دانلود می‌شود.';

  @override
  String get download_delay => 'تأخیر دانلود';

  @override
  String get download_delay_subtitle =>
      'خاموش. افزودن یک مکث با نوسان تصادفی بین فصل‌ها برای کاهش فشار بر منابع.';

  @override
  String get save_search => 'ذخیره جستجو';

  @override
  String get saved_searches => 'جستجوهای ذخیره‌شده';

  @override
  String get enter_search_to_save_first =>
      'ابتدا عبارتی را برای ذخیره جستجو وارد کنید';

  @override
  String get no_saved_searches =>
      'هنوز هیچ جستجوی ذخیره‌شده‌ای برای این منبع وجود ندارد.\nجستجویی انجام دهید، سپس «ذخیره جستجو» را انتخاب کنید.';

  @override
  String get source => 'منبع';

  @override
  String get something_went_wrong => 'مشکلی پیش آمد';

  @override
  String get failed_offline => 'اتصال اینترنت برقرار نیست';

  @override
  String get failed_offline_advice =>
      'پس از وصل شدن دوباره، خودبه‌خود بارگیری می‌شود.';

  @override
  String failed_not_answering(String name) {
    return '$name پاسخ نمی‌دهد';
  }

  @override
  String get failed_not_answering_advice =>
      'شاید برای مدتی از دسترس خارج باشد. این دستگاه مشکلی ندارد.';

  @override
  String get startup_failed => 'راه‌اندازی Tabiyomi کامل نشد';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع بدون نتیجه',
      one: '$count منبع بدون نتیجه',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع بارگذاری نشد',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done از $total پاسخ دادند';
  }

  @override
  String get no_titles_match => 'عنوانی پیدا نشد';

  @override
  String get search_by_hand => 'جست‌وجوی دستی';

  @override
  String get change_try_another_name => 'نام دیگری امتحان کنید';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع عنوان‌های دیگری یافتند',
      one: '$count منبع عنوان‌های دیگری یافت',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name و $count منبع دیگر هنوز می‌جویند';
  }

  @override
  String change_searching_one(String name) {
    return '$name هنوز می‌جوید';
  }

  @override
  String change_newest(String date) {
    return 'تازه‌ترین $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list و $last';
  }

  @override
  String change_only(String ranges) {
    return 'فقط $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'قسمت $number ندارد';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'فصل $number ندارد';
  }

  @override
  String change_has_episode(String number) {
    return 'قسمت $number شما را دارد';
  }

  @override
  String change_has_chapter(String number) {
    return 'فصل $number شما را دارد';
  }

  @override
  String change_at_episode(String number) {
    return 'شما در قسمت $number هستید';
  }

  @override
  String change_at_chapter(String number) {
    return 'شما در فصل $number هستید';
  }

  @override
  String get import_mode_title => 'این مورد چگونه وارد شود؟';

  @override
  String get import_mode_message =>
      'انتخاب کنید که آیا این فایل پشتیبان با کتابخانه فعلی شما ادغام شود، یا کل کتابخانه با آن جایگزین گردد.';

  @override
  String get import_mode_keep_existing => 'ادغام';

  @override
  String get import_mode_keep_existing_subtitle =>
      'مجموعه‌های جدید را اضافه و موارد منطبق را به‌روزرسانی می‌کند. چیزی از کتابخانه فعلی حذف نمی‌شود و تنظیمات و افزونه‌ها دست‌نخورده می‌مانند.';

  @override
  String get import_mode_replace => 'جایگزینی';

  @override
  String get import_mode_replace_subtitle =>
      'کل کتابخانه فعلی شما را حذف کرده و آن را با این فایل پشتیبان جایگزین می‌کند';

  @override
  String get replace_summary_title => 'آماده جایگزینی کتابخانه شما';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'این کار کل کتابخانه فعلی شما ($currentCount مجموعه) را حذف کرده و آن را با $backupCount مجموعه از این فایل پشتیبان جایگزین می‌کند. این عمل تنها با بازگشت به عقب قابل بازگردانی است.';
  }

  @override
  String get replace_summary_confirm => 'جایگزینی';

  @override
  String replace_result_message(Object count) {
    return 'کتابخانه شما با $count مجموعه از این فایل پشتیبان جایگزین شد.';
  }

  @override
  String get category_conflict_title => 'دسته‌های موجود یافت شدند';

  @override
  String get category_conflict_message =>
      'این پشتیبان دسته‌هایی دارد که از قبل دارید. دسته‌های علامت‌خورده عنوان‌های پشتیبان را می‌گیرند؛ عنوان‌های بقیه بدون دسته اضافه می‌شوند.';

  @override
  String get source_conflict_title => 'منابع یافت نشدند';

  @override
  String get source_conflict_message =>
      'این منابع پشتیبان با هیچ افزونه نصب‌شده‌ای مطابقت ندارند. نام اصلی را حفظ کنید (بدون منبع فعال وارد می‌شود)، یا به یک افزونه نصب‌شده انتقال دهید تا این مجموعه‌ها بتوانند به‌روزرسانی شوند.';

  @override
  String get source_conflict_keep => 'حفظ نام اصلی (بدون منبع فعال)';

  @override
  String get import_summary_title => 'آماده برای وارد کردن';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters فصل جدید',
      one: '$newChapters فصل جدید',
    );
    return '$newSeries مجموعه جدید اضافه و $updatedSeries مجموعه موجود به‌روزرسانی می‌شود و $_temp0 افزوده می‌شود. چیزی از کتابخانه شما حذف نمی‌شود.';
  }

  @override
  String get import_summary_confirm => 'وارد کردن';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels رمان',
      one: '$novels رمان',
    );
    return 'در این پشتیبان: $manga مانگا، $anime انیمه، $_temp0.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کتاب محلی',
      one: '$count کتاب محلی',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کتاب محلی',
      one: '$count کتاب محلی',
    );
    return '$_temp0؛ پوشه‌هایی که اینجا تنظیم نشده‌اند: $folders.';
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
      other: '$newChapters فصل جدید',
      one: '$newChapters فصل جدید',
    );
    return '$newSeries مجموعه جدید وارد و $updatedSeries مورد موجود به‌روزرسانی شد و $_temp0 افزوده شد.';
  }

  @override
  String get roll_back => 'بازگشت به عقب';

  @override
  String get roll_back_confirm_message =>
      'این کار کتابخانه شما را به تصویر فوری ایمنی که درست قبل از این تغییر گرفته شده بود بازیابی می‌کند و تمام تغییرات اعمال‌شده را لغو می‌نماید.';

  @override
  String get restore_without_safety_copy_title => 'بدون نسخه احتیاطی';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'کتابخانه فعلی شما ذخیره نشد ($reason)، بنابراین این بازیابی قابل برگشت نیست. باز هم بازیابی شود؟';
  }

  @override
  String get restore_without_safety_copy_confirm => 'باز هم بازیابی شود';

  @override
  String get roll_back_done => 'به تصویر فوری پیش از تغییر بازگردانده شد.';

  @override
  String get roll_back_undo_description => 'پیش از بازگشت به عقب';

  @override
  String get restoring_backup => 'در حال بازیابی کتابخانه شما…';

  @override
  String get roll_back_last_change => 'بازگشت به آخرین تغییر';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'تصویر فوری: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'تعداد $count تغییر اخیر برای بازگشت به عقب موجود است';
  }

  @override
  String get delete_source_title => 'حذف منبع و عنوان‌هایش';

  @override
  String get delete_source_subtitle =>
      'منبعی را انتخاب کنید تا همه عنوان‌های آن در کتابخانه، همراه فصل‌ها، دانلودها، تاریخچه و پیگیری‌شان حذف شوند';

  @override
  String get delete_source_pick_title => 'انتخاب یک منبع برای حذف';

  @override
  String get delete_source_empty => 'هیچ منبعی در کتابخانه شما یافت نشد.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'حذف $sourceName؟';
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
      other: '$chapterCount فصل',
      one: '$chapterCount فصل',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount مورد تاریخچه',
      one: '$historyCount مورد تاریخچه',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount مورد به‌روزرسانی',
      one: '$updateCount مورد به‌روزرسانی',
    );
    return 'این کار $mangaCount عنوان، $_temp0، $_temp1 و $_temp2 را برای همیشه حذف می‌کند. پیوندهای پیگیری حفظ می‌شوند. فقط با «بازگشت به عقب» می‌توان آن را برگرداند.';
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
      other: '$chapterCount قسمت',
      one: '$chapterCount قسمت',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount مورد تاریخچه',
      one: '$historyCount مورد تاریخچه',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount مورد به‌روزرسانی',
      one: '$updateCount مورد به‌روزرسانی',
    );
    return 'این کار $mangaCount عنوان، $_temp0، $_temp1 و $_temp2 را برای همیشه حذف می‌کند. پیوندهای پیگیری حفظ می‌شوند. فقط با «بازگشت به عقب» می‌توان آن را برگرداند.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'افزونه نصب‌شده نیز حذف شود';

  @override
  String get delete_source_keep_history => 'حفظ تاریخچه خواندن';

  @override
  String get delete_source_keep_downloads => 'حفظ سوابق دانلود';

  @override
  String get delete_source_button => 'حذف';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$mangaCount عنوان از $sourceName حذف شد.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'حذف منبع ممکن نشد: $reason';
  }

  @override
  String get merge_manga_title => 'ادغام عنوان‌های تکراری';

  @override
  String get merge_manga_subtitle =>
      'عنوان‌های هم‌نام زیر یک منبع را (مثلاً پس از ادغام دو منبع) پیدا و آن‌ها را یکی می‌کند';

  @override
  String get merge_manga_none_found => 'عنوان احتمالاً تکراری پیدا نشد.';

  @override
  String get merge_manga_pick_title => 'عنوان‌های احتمالاً تکراری';

  @override
  String get merge_manga_choose_primary_title =>
      'سایر موارد در کدام‌یک ادغام شوند؟';

  @override
  String get merge_manga_choose_primary_message =>
      'بقیه در موردی که انتخاب می‌کنید ادغام می‌شوند.';

  @override
  String get merge_manga_button => 'ادغام';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '$count عنوان تکراری در $mangaName ادغام شد.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'ادغام عنوان‌ها ممکن نشد: $reason';
  }

  @override
  String get merge_preview_title => 'تأیید ادغام';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'تعداد $totalChapters فصل در سایر موارد یافت شد. $duplicateChapters مورد تکراری هستند و نادیده گرفته خواهند شد (نسخه‌ای که دارای پیشرفت خواندن است حفظ می‌شود)؛ $keptChapters فصل اضافه خواهد شد. همچنین $duplicateTracks پیوند پیگیری تکراری نادیده گرفته می‌شود.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'تعداد $totalChapters قسمت در سایر موارد یافت شد. $duplicateChapters مورد تکراری هستند و نادیده گرفته خواهند شد (نسخه‌ای که دارای پیشرفت تماشا است حفظ می‌شود)؛ $keptChapters قسمت اضافه خواهد شد. همچنین $duplicateTracks پیوند پیگیری تکراری نادیده گرفته می‌شود.';
  }

  @override
  String get memory_overlay => 'نمایش مصرف حافظه';

  @override
  String get memory_overlay_subtitle =>
      'نمایش زنده‌ای از میزان حافظه اشغال‌شده توسط برنامه. برای اندازه‌گیری واقعی روی دستگاه به جای حدس زدن: هنگام پیمایش در کتابخانه یا خواندن فصل آن را مشاهده کنید.';

  @override
  String get error_reports => 'گزارش‌های خطا';

  @override
  String get error_reports_subtitle =>
      'خطاهایی که برنامه با آن‌ها مواجه شده و روشی برای گزارش آن‌ها';

  @override
  String get error_reports_empty => 'مشکلی رخ نداده است';

  @override
  String get error_reports_empty_hint =>
      'خطاهایی که برنامه ثبت می‌کند در اینجا نگه‌داری می‌شوند تا بتوانید آن‌ها را گزارش دهید.';

  @override
  String get error_reports_likely_cause => 'علت احتمالی';

  @override
  String get error_cause_browser_check =>
      'منبع پشت Cloudflare است و بررسی آن تأیید نشد. معمولاً یک بار باز کردن منبع در مرورگر داخلی مشکل را برطرف می‌کند.';

  @override
  String get error_cause_network =>
      'برنامه نتوانست به شبکه دسترسی پیدا کند یا منبع در دسترس نبود.';

  @override
  String get error_cause_timeout => 'پاسخ به یک درخواست بیش از حد طول کشید.';

  @override
  String get error_cause_certificate => 'برقراری اتصال امن با منبع ممکن نشد.';

  @override
  String get error_cause_nested_write =>
      'یک عملیات نوشتن در پایگاه داده درون عملیاتی دیگر اجرا شد. این اشکال برنامه است، نه کاری که شما کرده‌اید.';

  @override
  String get error_cause_database => 'پایگاه داده یک عملیات را رد کرد.';

  @override
  String get error_cause_file =>
      'خواندن یا نوشتن یک فایل ممکن نشد؛ اغلب به دلیل مجوز فضای ذخیره‌سازی.';

  @override
  String get error_cause_image =>
      'بارگیری یک تصویر ممکن نشد. شاید منبع به سرآیندهایی نیاز دارد که افزونه نمی‌فرستد، یا شاید پیوند منقضی شده باشد.';

  @override
  String get error_cause_unsupported =>
      'چیزی که برنامه درخواست کرده در این پلتفرم پیاده‌سازی نشده است.';

  @override
  String get error_cause_assumption =>
      'برنامه فرض کرده بود چیزی وجود دارد، اما وجود نداشت. این اشکال برنامه است.';

  @override
  String get error_reports_report => 'گزارش در GitHub';

  @override
  String get error_reports_copy => 'کپی';

  @override
  String get error_reports_copied => 'در کلیپ‌بورد کپی شد';

  @override
  String get clear => 'پاک کردن';

  @override
  String get error_reports_extension_failure =>
      'این خطا از یک افزونه ناشی شده است، نه از Tabiyomi. افزونه‌ها توسط گردانندگان مخزنی که این منبع را از آن نصب کرده‌اید نوشته و نگه‌داری می‌شوند، بنابراین رفع مشکل باید در آنجا انجام شود. نام منبع و آنچه در حال باز کردنش بودید، جزئیات مفیدی هستند که می‌توانید به آن‌ها ارائه دهید.';

  @override
  String get error_reports_already_reported => 'قبلاً گزارش شده است';

  @override
  String get error_reports_expected_failure =>
      'این مورد معمولاً مربوط به منبع یا شبکه است و نه برنامه: پیوندی که منقضی شده، سروری که از دسترس خارج شده یا اتصالی که قطع شده است. فقط در صورتی ارزش گزارش دارد که در منبعی رخ دهد که در جاهای دیگر کار می‌کند و این مشکل تکرار شود.';

  @override
  String get share_unavailable_copied =>
      'اشتراک‌گذاری در این پلتفرم در دسترس نیست، بنابراین در کلیپ‌بورد کپی شد.';

  @override
  String get onboarding_title => 'به Tabiyomi خوش آمدید';

  @override
  String get onboarding_language_title => 'زبان خود را انتخاب کنید';

  @override
  String get onboarding_language_body =>
      'برنامه Tabiyomi به این زبان نمایش داده می‌شود. می‌توانید بعداً آن را در بخش «ظاهر» تغییر دهید.';

  @override
  String get onboarding_libraries_body =>
      'آنچه می‌خوانید و تماشا می‌کنید را انتخاب کنید. بقیه پنهان می‌ماند و بعداً می‌توانید از «ظاهر» تغییرش دهید.';

  @override
  String get onboarding_next => 'بعدی';

  @override
  String get onboarding_restore => 'بازیابی فایل پشتیبان';

  @override
  String get onboarding_pair => 'جفت کردن با دستگاهی دیگر';

  @override
  String get onboarding_coming_from =>
      'از قبل از Tabiyomi، Mangayomi یا Mihon استفاده می‌کنید؟';

  @override
  String get onboarding_open_files => 'باز کردن فایل‌ها';

  @override
  String get onboarding_local_folder => 'افزودن یک پوشه';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پوشه از قبل تنظیم شده',
      one: '$count پوشه از قبل تنظیم شده',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'مانگا، انیمه و رمان همگی کار می‌کنند. هر عنوان بر اساس محتوای درونی‌اش به کتابخانه مناسب می‌رود.';

  @override
  String get onboarding_local_scanning => 'در حال اسکن پوشه';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان پیدا شد',
      one: '$count عنوان پیدا شد',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'حذف آن پوشه';

  @override
  String get onboarding_local_in_downloads =>
      'این پوشه دانلودهای برنامه است. افزودن آن باعث ایجاد یک نسخه محلی دوم از کتابخانه‌ای می‌شود که برنامه از قبل مدیریت می‌کند.';

  @override
  String get onboarding_local_empty =>
      'چیزی پیدا نشد. پوشه‌ای را انتخاب کنید که شامل پوشه‌های مانگای شماست، نه فقط یک مانگا.';

  @override
  String get onboarding_repo_failed =>
      'خواندن آن مخزن امکان‌پذیر نبود. نشانی و اتصال خود را بررسی کنید.';

  @override
  String get onboarding_repo_title => 'افزودن یک منبع';

  @override
  String get onboarding_body =>
      'برنامه Tabiyomi به‌خودی‌خود هیچ منبعی ندارد. یک مخزن را با نشانی آن اضافه کنید، یا فایل‌هایی را که دارید باز کنید.';

  @override
  String get onboarding_add => 'افزودن مخزن';

  @override
  String get onboarding_skip => 'فعلاً صرف‌نظر شود';

  @override
  String get onboarding_continue => 'ادامه';

  @override
  String get onboarding_later =>
      'می‌توانید بعداً در تنظیمات، بخش منابع، یکی اضافه کنید.';

  @override
  String get onboarding_replay => 'نمایش صفحه خوش‌آمدگویی';

  @override
  String get onboarding_replay_subtitle =>
      'صفحه اجرای اولیه را دوباره باز می‌کند، همان صفحه‌ای که در نصب تازه برنامه نشان داده می‌شود';

  @override
  String global_search_no_sources(String itemType) {
    return 'هیچ منبع $itemType نصب نشده است.';
  }

  @override
  String get global_search_no_sources_hint =>
      'یک مخزن در بخش «مرور» اضافه کنید، سپس افزونه‌ای برای آن نصب نمایید.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع',
      one: '$count منبع',
    );
    return 'برای این مورد $_temp0 دارید، اما فقط منابع سنجاق‌شده جستجو می‌شوند.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'یکی را سنجاق کنید، یا «فقط شامل منابع سنجاق‌شده باشد» را در تنظیمات > منابع خاموش کنید.';

  @override
  String get global_search_all_nsfw =>
      'تمام منابعی که برای این مورد دارید با برچسب NSFW مشخص شده‌اند و پنهان هستند.';

  @override
  String get global_search_all_nsfw_hint =>
      'برای جستجو در منابع بزرگسالان، آن‌ها را در تنظیمات > منابع روشن کنید.';

  @override
  String get related_titles => 'مرتبط';

  @override
  String get related_none => 'هیچ مورد مرتبطی برای این عنوان پیدا نشد.';

  @override
  String get related_in_order => 'به ترتیب';

  @override
  String get related_same_story => 'همان داستان';

  @override
  String get related_if_you_like => 'اگر این را دوست دارید';

  @override
  String get related_you_are_here => 'شما اینجایید';

  @override
  String get related_in_your_library => 'در کتابخانه شما';

  @override
  String get related_seen => 'دیده‌شده';

  @override
  String get related_read => 'خوانده‌شده';

  @override
  String related_n_seen(int count) {
    return '$count دیده‌شده';
  }

  @override
  String related_n_read(int count) {
    return '$count خوانده‌شده';
  }

  @override
  String get relation_sequel => 'دنباله';

  @override
  String get relation_prequel => 'پیش‌درآمد';

  @override
  String get relation_parent => 'داستان اصلی';

  @override
  String get relation_side_story => 'داستان فرعی';

  @override
  String get relation_spin_off => 'اسپین‌آف';

  @override
  String get relation_alternative => 'نسخه جایگزین';

  @override
  String get auto_library_update => 'به‌روزرسانی‌های خودکار کتابخانه';

  @override
  String get auto_library_update_never => 'هرگز';

  @override
  String get auto_library_update_12_hours => 'هر 12 ساعت';

  @override
  String get auto_library_update_daily => 'روزانه';

  @override
  String get auto_library_update_2_days => 'هر 2 روز';

  @override
  String get auto_library_update_weekly => 'هفتگی';

  @override
  String get auto_library_update_wifi_only => 'فقط با Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'به‌روزرسانی‌های خودکار و بررسی‌های پس‌زمینه منتظر Wi-Fi می‌مانند';

  @override
  String get library_update_restrictions => 'صرف‌نظر هنگام به‌روزرسانی';

  @override
  String get library_update_skip_ended =>
      'تمام‌شده، با همهٔ قسمت‌ها یا فصل‌ها در اینجا';

  @override
  String get library_update_skip_unread =>
      'مجموعه‌های دارای فصل‌های خوانده‌نشده';

  @override
  String get library_update_skip_not_started => 'مجموعه‌های شروع‌نشده';

  @override
  String get library_update_restrictions_subtitle =>
      'روی همه به‌روزرسانی‌های کتابخانه اعمال می‌شود. دسته‌هایی که برای رد کردن به‌روزرسانی‌ها تنظیم شده‌اند نیز هنگام به‌روزرسانی کل کتابخانه کنار گذاشته می‌شوند. عنوان تمام‌شده همچنان ماهی یک بار بررسی می‌شود.';

  @override
  String get library_update_restrictions_none => 'هیچ‌کدام';

  @override
  String get padding => 'فاصله‌گذاری';

  @override
  String get page_mode => 'حالت صفحه';

  @override
  String get single_page => 'تک‌صفحه‌ای';

  @override
  String get double_page => 'دوصفحه‌ای';

  @override
  String get speed => 'سرعت';

  @override
  String get speed_slider => 'لغزندهٔ سرعت';

  @override
  String get speed_step => 'گام';

  @override
  String get speed_slowest => 'کندترین';

  @override
  String get speed_fastest => 'تندترین';

  @override
  String get player_sleep => 'خواب';

  @override
  String sound_chapter_of(int current, int total) {
    return 'فصل $current از $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$left از $total مانده';
  }

  @override
  String get sound_text_add => 'افزودن متن';

  @override
  String get sound_text_none => 'هنوز متنی نیست';

  @override
  String get sound_text_none_hint =>
      'فایل زیرنویس هم‌نامی که کنار صدا باشد خودبه‌خود برداشته می‌شود.';

  @override
  String get sound_text_back => 'بازگشت به صدا';

  @override
  String get sound_text_bad => 'در آن فایل متنی پیدا نشد';

  @override
  String get sound_text_show => 'نمایش متن';

  @override
  String get sound_text_cover => 'نمایش جلد';

  @override
  String get sound_text_replace => 'جایگزینی متن';

  @override
  String get sound_text_remove => 'حذف متن';

  @override
  String get sound_from_files => 'از «فایل‌ها»';

  @override
  String get sound_listen_elsewhere =>
      'آیفون یا مک با نسخهٔ ۲۶ یا بالاتر می‌تواند همراه با EPUB یا TXT کتاب گوش دهد.';

  @override
  String get sound_listen_download => 'برای گوش دادن، اول صدا را دانلود کنید';

  @override
  String get sound_listening_this => 'در حال گوش دادن به این فصل';

  @override
  String sound_listening(int percent) {
    return 'در حال گوش دادن · $percent٪';
  }

  @override
  String sound_listen_model(int percent) {
    return 'در حال آماده کردن زبان · $percent٪';
  }

  @override
  String sound_listened(int percent) {
    return '$percent٪ گوش داده شد';
  }

  @override
  String get sound_listen_go_on => 'ادامهٔ گوش دادن';

  @override
  String get sound_listen_stop => 'توقف گوش دادن';

  @override
  String get sound_listen_no_match => 'واژه‌های کتاب در این صدا پیدا نشد';

  @override
  String get sound_listen_system => 'این دستگاه نمی‌تواند گوش دهد';

  @override
  String get sound_listen_language =>
      'این دستگاه نمی‌تواند به زبان کتاب گوش دهد';

  @override
  String get sound_listen_model_failed => 'دریافت زبان ممکن نشد';

  @override
  String get sound_listen_sound => 'خواندن صدای این فایل ممکن نشد';

  @override
  String get sound_listen_book_bad => 'خواندن آن کتاب ممکن نشد';

  @override
  String get sound_listen_no_books =>
      'هیچ کتاب EPUB یا TXT در کتابخانه یا پوشهٔ محلی نیست';

  @override
  String get background_listening => 'در حال گوش دادن به یک کتاب';

  @override
  String get sound_position => 'موقعیت';

  @override
  String sound_left_in_book(String time) {
    return '$time تا پایان کتاب';
  }

  @override
  String sound_left_in_file(String time) {
    return '$time تا پایان این فایل';
  }

  @override
  String get more_settings => 'تنظیمات بیشتر';

  @override
  String get player_skip => 'رد کردن';

  @override
  String get player_full => 'تمام‌صفحه';

  @override
  String get theme_dark => 'تاریک';

  @override
  String get theme_light => 'روشن';

  @override
  String get theme_black => 'سیاه';

  @override
  String get theme_sepia => 'سپیا';

  @override
  String get decrease => 'کاهش';

  @override
  String get increase => 'افزایش';

  @override
  String get chapter_swipe_actions => 'اقدامات کشیدن انگشت روی فصل';

  @override
  String get chapter_swipe_start => 'کشیدن به راست';

  @override
  String get chapter_swipe_end => 'کشیدن به چپ';

  @override
  String get chapter_swipe_toggle_bookmark => 'تغییر وضعیت نشانک';

  @override
  String get chapter_swipe_toggle_read => 'تغییر وضعیت خوانده‌شده';

  @override
  String get chapter_swipe_download => 'دانلود';

  @override
  String get chapter_swipe_disabled => 'غیرفعال';

  @override
  String get update_errors => 'خطاهای به‌روزرسانی';

  @override
  String get no_update_errors => 'بدون خطای به‌روزرسانی';

  @override
  String get clear_all => 'پاک کردن همه';

  @override
  String get dismiss => 'رد کردن';

  @override
  String get previous_episode => 'قسمت قبلی';

  @override
  String get clear_logs => 'پاک کردن لاگ‌ها';

  @override
  String get bold => 'پررنگ';

  @override
  String get italic => 'مورب';

  @override
  String get color_yellow => 'زرد';

  @override
  String get color_cyan => 'فیروزه‌ای';

  @override
  String get color_green => 'سبز';

  @override
  String get color_orange => 'نارنجی';

  @override
  String get continue_watching => 'ادامه تماشا';

  @override
  String get search_your_anime => 'جستجوی انیمه‌های شما';

  @override
  String get category => 'دسته';

  @override
  String get hidden_categories => 'دسته‌های پنهان';

  @override
  String get new_category => 'دسته جدید';

  @override
  String get local => 'محلی';

  @override
  String get tv_home_rows => 'ردیف‌ها';

  @override
  String get genre_rows => 'ردیف‌های ژانر';

  @override
  String get share_backup_file => 'اشتراک‌گذاری فایل پشتیبان Tabiyomi';

  @override
  String get close => 'بستن';

  @override
  String get cloudflare_bypass_proxy => 'پروکسی دور زدن Cloudflare';

  @override
  String get custom_doh_url => 'نشانی URL سفارشی DoH';

  @override
  String get custom_doh_url_helper =>
      'نشانی https یک سرور DNS-over-HTTPS، مانند https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'طرح‌بندی تلویزیون فقط انیمه';

  @override
  String get anime_only_beta => 'فقط انیمه (بتا)';

  @override
  String get tv_home_beta => 'صفحه اصلی تلویزیون (بتا)';

  @override
  String get tv_player_beta => 'پخش‌کننده تلویزیون (بتا)';

  @override
  String get mark_as_read => 'علامت‌گذاری به‌عنوان خوانده‌شده';

  @override
  String get mark_as_unread => 'علامت‌گذاری به‌عنوان خوانده‌نشده';

  @override
  String get mark_as_seen => 'علامت‌گذاری به‌عنوان دیده‌شده';

  @override
  String get mark_as_unseen => 'علامت‌گذاری به‌عنوان دیده‌نشده';

  @override
  String get mark_previous_as_seen => 'علامت‌گذاری قبلی‌ها به‌عنوان دیده‌شده';

  @override
  String get mark_all_as_seen => 'علامت‌گذاری همه به‌عنوان دیده‌شده';

  @override
  String get marked_as_unread => 'خوانده‌نشده علامت خورد';

  @override
  String get marked_as_seen => 'دیده‌شده علامت خورد';

  @override
  String get marked_as_unseen => 'دیده‌نشده علامت خورد';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان دیده‌شده علامت خورد',
      one: '$count عنوان دیده‌شده علامت خورد',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان دیده‌نشده علامت خورد',
      one: '$count عنوان دیده‌نشده علامت خورد',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'نشانک';

  @override
  String get remove_bookmark => 'حذف نشانک';

  @override
  String get previous_chapter => 'فصل قبلی';

  @override
  String get pin => 'سنجاق کردن';

  @override
  String get unpin => 'برداشتن سنجاق';

  @override
  String get go_forward => 'رفتن به جلو';

  @override
  String get invert_selection => 'معکوس‌کردن انتخاب';

  @override
  String get select_between => 'انتخاب موارد میانی';

  @override
  String get show_password => 'نمایش گذرواژه';

  @override
  String get hide_password => 'پنهان‌کردن گذرواژه';

  @override
  String get always_on_top => 'همیشه در بالا';

  @override
  String get mute => 'بی‌صدا';

  @override
  String get unmute => 'وصل صدا';

  @override
  String get exit_fullscreen => 'خروج از تمام‌صفحه';

  @override
  String get play => 'پخش';

  @override
  String get pause => 'مکث';

  @override
  String get switch_tracker => 'تغییر سرویس پیگیری';

  @override
  String get rename => 'تغییر نام';

  @override
  String get show_category => 'نمایش دسته';

  @override
  String get hide_category => 'پنهان‌کردن دسته';

  @override
  String get skip_updates => 'رد شدن هنگام به‌روزرسانی کتابخانه';

  @override
  String get show_repository => 'نمایش مخزن';

  @override
  String get hide_repository => 'پنهان‌کردن مخزن';

  @override
  String get repository_not_answering => 'پاسخ نمی‌دهد';

  @override
  String get repositories_note =>
      'یک نشانی کافی است: هر چه برای مانگا، انیمه و رمان داشته باشد در «مرور» نمایان می‌شود';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count به‌روزرسانی',
      one: '$count به‌روزرسانی',
    );
    return '$_temp0';
  }

  @override
  String get show => 'نمایش';

  @override
  String get set_as_default => 'تنظیم به‌عنوان پیش‌فرض';

  @override
  String get change_display_mode => 'تغییر حالت نمایش';

  @override
  String get activity => 'فعالیت';

  @override
  String get continue_reading => 'ادامه';

  @override
  String get show_continue_shelf => 'نمایش موارد در حال خواندن';

  @override
  String get show_active_filters => 'نمایش فیلترهای فعال';

  @override
  String get excluded => 'مستثنی‌شده';

  @override
  String get remove_filter => 'حذف فیلتر';

  @override
  String get current_chapter => 'فصل فعلی';

  @override
  String get current_episode => 'قسمت فعلی';

  @override
  String get series => 'مجموعه';

  @override
  String get chapters_read => 'فصل‌های خوانده‌شده';

  @override
  String get read_or_seen => 'خوانده یا دیده‌شده';

  @override
  String get time_spent => 'زمان صرف‌شده';

  @override
  String get search_settings => 'جستجوی تنظیمات';

  @override
  String get settings_changed_lately => 'تغییرات اخیر';

  @override
  String reading_mode_for(String name) {
    return 'حالت خواندن برای $name';
  }

  @override
  String get use_default => 'استفاده از پیش‌فرض';

  @override
  String default_manga_is(String name) {
    return 'پیش‌فرض مانگا: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'پیش‌فرض نوارهای بلند: $name';
  }

  @override
  String get set_default_manga => 'پیش‌فرض برای مانگا شود';

  @override
  String get set_default_strip => 'پیش‌فرض برای نوارهای بلند شود';

  @override
  String get is_default_manga => 'این پیش‌فرض مانگا است';

  @override
  String get is_default_strip => 'این پیش‌فرض نوارهای بلند است';

  @override
  String get reading_mode_manga => 'حالت خواندن مانگا';

  @override
  String get reading_mode_strips => 'حالت خواندن نوارهای بلند';

  @override
  String get reading_mode_strips_info =>
      'برای وب‌تون، مانهوا و دیگر آثار با صفحه‌های بسیار بلند';

  @override
  String get page_options => 'گزینه‌های صفحه';

  @override
  String get page_layout => 'چیدمان صفحه و بزرگ‌نمایی';

  @override
  String get all_reader_settings => 'همهٔ تنظیمات خواننده';

  @override
  String get undo => 'واگرد';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد از تاریخچه حذف شد',
      one: 'از تاریخچه حذف شد',
    );
    return '$_temp0';
  }

  @override
  String get view => 'مشاهده';

  @override
  String get page_color_white => 'سفید';

  @override
  String get page_color_black => 'سیاه';

  @override
  String get page_color_night => 'شب';

  @override
  String get page_color_sepia => 'سپیا';

  @override
  String get page_color_coffee => 'قهوه‌ای';

  @override
  String get page_color_silver => 'نقره‌ای';

  @override
  String get page_color_graphite => 'گرافیتی';

  @override
  String get page_color_mist => 'مه‌آلود';

  @override
  String get page_color_paper => 'کاغذی';

  @override
  String get page_color_sky => 'آسمانی';

  @override
  String get page_color_mint => 'نعنایی';

  @override
  String get page_color_honey => 'عسلی';

  @override
  String next_episode_in(int seconds) {
    return 'قسمت بعدی تا $seconds ثانیه دیگر';
  }

  @override
  String get stay_on_this_episode => 'ماندن در این قسمت';

  @override
  String get got_it => 'متوجه شدم';

  @override
  String get gesture_brightness =>
      'برای تنظیم روشنایی، در سمت چپ به بالا یا پایین بکشید';

  @override
  String get gesture_volume =>
      'برای تنظیم صدا، در سمت راست به بالا یا پایین بکشید';

  @override
  String get gesture_double_tap_skip =>
      'برای پرش به عقب یا جلو، روی یکی از طرفین دو بار ضربه بزنید';

  @override
  String get gesture_drag_seek =>
      'برای جابه‌جایی در ویدیو، انگشت خود را به طرفین بکشید';

  @override
  String get gesture_long_press_speed =>
      'برای افزایش سرعت، انگشت خود را نگه دارید';

  @override
  String get tap_to_continue => 'برای ادامه، هر جایی ضربه بزنید';

  @override
  String get empty_library_hint =>
      'در مرور عنوانی پیدا کنید و به کتابخانه بیفزایید.';

  @override
  String get resume_all_downloads => 'ادامهٔ همهٔ دانلودها';

  @override
  String get download_failed => 'ناموفق';

  @override
  String get download_subtitles_missing => 'زیرنویس دریافت نشد';

  @override
  String get download_danmaku_missing => 'Danmaku دریافت نشد';

  @override
  String get download_extras_missing => 'زیرنویس و danmaku دریافت نشد';

  @override
  String get download_all => 'دانلود همه';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل در صف',
      one: '$count فصل در صف',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قسمت در صف',
      one: '$count قسمت در صف',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      one: '$titles عنوان',
    );
    return '$chapters از $_temp0 در صف قرار گرفت';
  }

  @override
  String n_selected(int count) {
    return '$count مورد انتخاب شد';
  }

  @override
  String get settings_appearance_summary => 'تم، پالت رنگ، ناوبری، قلم';

  @override
  String get settings_novel_reader_summary =>
      'قلم، کنترل‌ها، بلندخوانی، جستجوی واژه';

  @override
  String get learning => 'یادگیری';

  @override
  String get settings_learning_summary => 'واژه‌ها در ویدیو، مانگا و کتاب';

  @override
  String get learning_videos => 'ویدیوها';

  @override
  String get learning_tap_word => 'لمس یک واژه';

  @override
  String get learning_tap_word_info => 'در زیرنویس؛ ویدیو در این مدت می‌ایستد';

  @override
  String get learning_line_buttons => 'دکمه‌های جمله';

  @override
  String get learning_line_buttons_info =>
      'جملهٔ قبل، دوباره و جملهٔ بعد، در نوار';

  @override
  String get learning_hidden_line => 'جملهٔ پنهان';

  @override
  String get learning_hidden_line_info => 'پوشیده تا وقتی نگهش دارید';

  @override
  String get learning_second_subtitle => 'زیرنویس دوم';

  @override
  String get learning_plain_subtitles => 'حذف نام‌ها و [صداها]';

  @override
  String get learning_hold_bubble => 'نگه داشتن حباب گفتگو';

  @override
  String get learning_hold_bubble_info =>
      'واژه‌هایش را می‌خواند و کارت را باز می‌کند';

  @override
  String get learning_hold_bubble_google =>
      'واژه‌هایش را Google Lens می‌خواند، پس صفحه به آن فرستاده می‌شود';

  @override
  String get learning_picture_reader => 'خوانندهٔ واژه‌ها';

  @override
  String get learning_picture_reader_info =>
      'تصویر برای Google Lens فرستاده می‌شود';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'این iPhone',
      'ipad': 'این iPad',
      'computer': 'این رایانه',
      'other': 'این دستگاه',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'کتاب‌ها';

  @override
  String get learning_hard_words => 'معنی بالای واژه‌های دشوار';

  @override
  String get learning_hard_words_info =>
      'برای واژه‌های انگلیسی کمیاب‌تر از آنچه می‌دانید';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'فراتر از $countString واژهٔ پرکاربرد';
  }

  @override
  String get learning_story => 'این کیست، داستان تا اینجا';

  @override
  String get learning_story_info =>
      'از هوش مصنوعی شما می‌پرسد، فقط تا صفحهٔ شما';

  @override
  String get learning_words => 'واژه‌ها';

  @override
  String get settings_player_summary => 'پخش، زیرنویس، صدا، دانماکو';

  @override
  String get settings_downloads_summary =>
      'محل ذخیره، پوشه‌های محلی، فضای ذخیره‌سازی';

  @override
  String get settings_tracking_summary =>
      'سرویس‌های MyAnimeList، AniList، Kitsu و موارد دیگر';

  @override
  String get settings_browse_summary => 'افزونه‌ها، مخزن‌ها، شبکه';

  @override
  String get settings_security_summary => 'قفل برنامه، امنیت صفحه';

  @override
  String get settings_about_summary => 'نسخه، به‌روزرسانی‌ها، گزارش‌های خطا';

  @override
  String minutes_left(int minutes) {
    return 'حدود $minutes min باقی‌مانده';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'هنوز بارگیری نشده: $names. برای بارگیری، عنوان را باز کنید.';
  }

  @override
  String get group_playback => 'پخش';

  @override
  String get group_subtitles => 'زیرنویس‌ها';

  @override
  String get group_screen => 'صفحه‌نمایش';

  @override
  String get aniskip => 'قابلیت AniSkip';

  @override
  String seconds_short(num n) {
    return '$n ثانیه';
  }

  @override
  String get group_network => 'شبکه';

  @override
  String get group_discord => 'بخش Discord';

  @override
  String invalid_url(String scheme) {
    return 'یک URL وارد کنید که با $scheme شروع شود';
  }

  @override
  String get group_cleanup => 'پاک‌سازی';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عنوان و تاریخچه‌شان حذف شود؟ برگشت‌پذیر نیست.',
      one: '$n عنوان و تاریخچه‌اش حذف شود؟ برگشت‌پذیر نیست.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'نگهداری کتابخانه';

  @override
  String get group_diagnostics => 'عیب‌یابی';

  @override
  String get update_no_notes => 'بدون یادداشت‌های انتشار.';

  @override
  String update_download_failed(String error) {
    return 'دانلود ناموفق بود: $error';
  }

  @override
  String get update_network_error => 'خطای شبکه هنگام دانلود.';

  @override
  String get update_write_failed => 'امکان نوشتن فایل APK وجود نداشت.';

  @override
  String get update_installed_version => 'نصب‌شده';

  @override
  String get update_new_version => 'نسخه جدید';

  @override
  String update_published(String date) {
    return 'منتشرشده در $date';
  }

  @override
  String get update_pre_release => 'پیش‌انتشار';

  @override
  String get update_notes_features => 'تازه‌ها';

  @override
  String get update_notes_fixes => 'رفع اشکال‌ها';

  @override
  String get update_notes_other => 'بهبودها';

  @override
  String get update_hint_install =>
      'برنامه به‌روزرسانی را دانلود می‌کند، سپس Android از شما می‌خواهد نصب را تأیید کنید. کتابخانه شما تغییری نمی‌کند.';

  @override
  String get update_hint_browser =>
      'صفحه انتشار در مرورگر باز می‌شود: فایل مناسب سیستم خود را از آنجا دانلود و نصب کنید.';

  @override
  String get update_hint_ios =>
      'صفحه انتشار در مرورگر باز می‌شود: فایل ‎.ipa را از آنجا دانلود کنید، سپس امضا و نصبش کنید.';

  @override
  String get update_downloading => 'در حال دانلود…';

  @override
  String get update_installing => 'در حال باز کردن نصب‌کننده…';

  @override
  String get update_install_failed => 'نصب‌کننده باز نشد.';

  @override
  String get update_browser_failed => 'مرورگر باز نشد.';

  @override
  String get deselect_all => 'لغو انتخاب همه';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان به‌روزرسانی نشد',
      one: '$count عنوان به‌روزرسانی نشد',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'صعودی';

  @override
  String get sort_descending => 'نزولی';

  @override
  String get not_downloaded => 'دانلود‌نشده';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان پیگیری می‌شود',
      one: '$count عنوان پیگیری می‌شود',
      zero: 'هنوز چیزی پیگیری نمی‌شود',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'هیچ سرویس پیگیری متصل نیست';

  @override
  String get no_tracker_connected_message =>
      'فهرست‌های AniList، MyAnimeList یا Kitsu خود را اینجا ببینید.';

  @override
  String get edit_metadata => 'ویرایش متادیتا';

  @override
  String get group_app => 'برنامه';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع',
      one: '$count منبع',
      zero: 'بدون منبع',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'روشن: پخش‌کنندهٔ مخصوص کنترل تلویزیون. خاموش: پخش‌کنندهٔ اصلی.';

  @override
  String get anime_only_beta_subtitle =>
      'پنهان‌کردن مانگا و رمان در سراسر برنامه. برای نمایش همه‌چیز، خاموش کنید.';

  @override
  String download_queue_start_failed(String error) {
    return 'شروع صف دانلود امکان‌پذیر نبود: $error';
  }

  @override
  String get group_interface => 'رابط کاربری';

  @override
  String get group_navigation => 'ناوبری';

  @override
  String get tv_home_beta_subtitle =>
      'صفحهٔ اصلی انیمه به‌صورت ردیفی (ادامه، قسمت‌های جدید، دسته‌ها) به‌جای شبکهٔ ساده';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'آدرس اختیاری FlareSolverr یا Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'یک نقطهٔ پایانی FlareSolverr یا Byparr. برای غیرفعال‌کردن، خالی بگذارید.';

  @override
  String get tap_zone_menu => 'منو';

  @override
  String get tap_zone_previous => 'قبلی';

  @override
  String get tap_zone_next => 'بعدی';

  @override
  String get back_to_series => 'بازگشت به مجموعه';

  @override
  String get keyboard_shortcuts => 'میانبرهای صفحه‌کلید';

  @override
  String get shortcut_previous_page => 'صفحهٔ قبلی';

  @override
  String get shortcut_next_page => 'صفحهٔ بعدی';

  @override
  String get shortcut_toggle_bars => 'نمایش یا پنهان‌کردن نوارها';

  @override
  String get shortcut_zoom_in => 'بزرگ‌نمایی';

  @override
  String get shortcut_zoom_out => 'کوچک‌نمایی';

  @override
  String get shortcut_zoom_reset => 'تطبیق با صفحه';

  @override
  String get shortcut_wheel_zoom => 'بزرگ‌نمایی با ماوس';

  @override
  String get mouse_wheel => 'چرخ ماوس';

  @override
  String get shortcut_leave => 'خروج از خواننده';

  @override
  String get shortcut_show => 'نمایش این میانبرها';

  @override
  String get color_red => 'قرمز';

  @override
  String get color_blue => 'آبی';

  @override
  String get color_opacity => 'میزان شفافیت';

  @override
  String get volume_keys_paging => 'ورق‌زدن صفحات با دکمه‌های صدا';

  @override
  String get volume_keys_paging_ios =>
      'صدا هنگام خواندن روی نیمه نگه داشته می‌شود تا هر دو دکمه کار کنند، و هنگام خروج به حالت قبل بازمی‌گردد.';

  @override
  String get volume_keys_inverted => 'معکوس‌کردن دکمه‌های صدا';

  @override
  String get reader_orientation => 'جهت صفحه‌نمایش';

  @override
  String get orientation_free => 'پیروی از دستگاه';

  @override
  String get orientation_portrait => 'عمودی';

  @override
  String get orientation_landscape => 'افقی';

  @override
  String get screen_brightness => 'روشنایی صفحه‌نمایش';

  @override
  String get screen_brightness_system => 'پیروی از سیستم';

  @override
  String get shortcut_play_pause => 'پخش یا مکث';

  @override
  String shortcut_seek_back(int n) {
    return 'پرش $n s به عقب';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'پرش $n s به جلو';
  }

  @override
  String get shortcut_volume_up => 'افزایش صدا';

  @override
  String get shortcut_volume_down => 'کاهش صدا';

  @override
  String get shortcut_mute => 'بی‌صدا یا باصدا کردن';

  @override
  String shortcut_skip_intro(int n) {
    return 'رد کردن تیتراژ ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'فریم قبلی';

  @override
  String get shortcut_next_frame => 'فریم بعدی';

  @override
  String get shortcut_shaders => 'شیدرهای Anime4K';

  @override
  String get shortcut_shaders_off => 'خاموش‌کردن شیدرها';

  @override
  String get autoplay_next => 'پخش خودکار قسمت بعدی';

  @override
  String get autoplay_next_file => 'پخش خودکار فایل بعدی';

  @override
  String get autoplay_next_file_info => 'در کتاب‌های صوتی';

  @override
  String get next_file => 'فایل بعدی';

  @override
  String get previous_file => 'فایل قبلی';

  @override
  String next_file_in(int seconds) {
    return 'فایل بعدی تا $seconds ثانیه دیگر';
  }

  @override
  String get stay_on_this_file => 'ماندن در این فایل';

  @override
  String get sleep_file_end => 'پایان فایل';

  @override
  String get file_ended_early => 'فایل زودتر از موعد تمام شد';

  @override
  String get audio_track => 'ترک صوتی';

  @override
  String track_number(int number) {
    return 'ترک $number';
  }

  @override
  String skip_time(String time) {
    return 'رد کردن $time';
  }

  @override
  String get back_and_forward => 'پرش به عقب و جلو';

  @override
  String cast_unplayable_file(String device) {
    return '$device نتوانست این فایل را پخش کند';
  }

  @override
  String cast_play_on(String device) {
    return 'پخش روی $device';
  }

  @override
  String get subtitle_preview_sample => 'سفر ادامه دارد.';

  @override
  String get text_style => 'سبک';

  @override
  String get code_editor => 'ویرایشگر کد';

  @override
  String get code_view_code => 'کد';

  @override
  String get code_view_test => 'آزمایش';

  @override
  String get code_view_console => 'کنسول';

  @override
  String get code_function => 'تابع';

  @override
  String get code_page => 'صفحه';

  @override
  String get code_query => 'پرس‌وجو';

  @override
  String get code_url => 'آدرس URL';

  @override
  String get code_html => 'کد HTML';

  @override
  String get code_execute => 'اجرا';

  @override
  String get code_executing => 'در حال اجرا…';

  @override
  String get code_no_result => 'هنوز نتیجه‌ای وجود ندارد';

  @override
  String get code_no_result_message =>
      'تابعی را اجرا کنید تا خروجی آن را ببینید.';

  @override
  String get code_console => 'کنسول';

  @override
  String get code_no_logs => 'هنوز لاگی وجود ندارد';

  @override
  String get tv_empty_anime_library => 'کتابخانهٔ انیمهٔ شما خالی است';

  @override
  String get tv_empty_anime_library_hint =>
      'برای پر کردن صفحهٔ اصلی، از «مرور» انیمه اضافه کنید';

  @override
  String get browse_anime => 'مرور انیمه';

  @override
  String get no_episodes_yet => 'هنوز قسمتی وجود ندارد';

  @override
  String get filler => 'فیلر';

  @override
  String get trailer => 'تریلر';

  @override
  String get obsolete => 'منسوخ‌شده';

  @override
  String get group_reading => 'خواندن';

  @override
  String get group_reading_watching => 'خواندن و تماشا';

  @override
  String get novel_reader => 'خوانندهٔ رمان';

  @override
  String get all_languages => 'همهٔ زبان‌ها';

  @override
  String get read_count => 'خوانده‌شده';

  @override
  String get watched_count => 'تماشاشده';

  @override
  String get heard_count => 'شنیده‌شده';

  @override
  String get unheard => 'شنیده‌نشده';

  @override
  String get source_code_error_title => 'کد این منبع اجرا نشد';

  @override
  String source_code_error_failed(String what) {
    return 'اجرای $what ناموفق بود: صفحه به حالت قبلی برگشت تا خوانندگان بتوانند ادامه دهند';
  }

  @override
  String get copy_error => 'کپی';

  @override
  String get error_copied => 'خطا کپی شد';

  @override
  String get no_categories_yet => 'هنوز دسته‌ای وجود ندارد';

  @override
  String get no_categories_yet_message =>
      'کتابخانهٔ خود را در دسته‌هایی که خودتان نام‌گذاری و مرتب می‌کنید، گروه‌بندی کنید.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'تغییر کلیدهای خواننده و پخش‌کننده';

  @override
  String get shortcut_reset_all => 'بازنشانی همهٔ میانبرها';

  @override
  String get shortcut_press_key =>
      'برای جایگزینی کلیدهای فعلی، کلیدی را فشار دهید…';

  @override
  String shortcut_key_in_use(String action) {
    return 'قبلاً استفاده شده توسط: $action';
  }

  @override
  String get external_browser => 'بازکردن پیوندهای خارجی با';

  @override
  String get system_default => 'پیش‌فرض سیستم';

  @override
  String get no_browsers_detected => 'هیچ مرورگری یافت نشد';

  @override
  String get on_this_device => 'روی این دستگاه';

  @override
  String get local_tracking => 'پیگیری روی این دستگاه';

  @override
  String get local_tracking_desc =>
      'وضعیت، پیشرفت، امتیاز و تاریخ‌های هر مجموعه را بدون حساب کاربری اینجا نگه می‌دارد. چیزی به جایی ارسال نمی‌شود. با خاموش کردن، داده‌های ذخیره‌شده باقی می‌مانند.';

  @override
  String get track_add_one => 'یکی بیشتر';

  @override
  String get track_change_match => 'پیوند با مورد دیگر';

  @override
  String get track_remove => 'توقف پیگیری در اینجا';

  @override
  String get track_remove_local_msg =>
      'وضعیت، پیشرفت، امتیاز و تاریخ‌ها از این دستگاه حذف می‌شوند';

  @override
  String update_from_repo(String repo) {
    return 'از $repo';
  }

  @override
  String get update_from_other_repo => 'به‌روزرسانی از مخزن دیگر؟';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name از $origin نصب شده است. نسخهٔ $version از $other می‌آید: پس از نصب، $name به‌روزرسانی‌ها را از $other می‌گیرد. فقط اگر به آن مخزن اعتماد دارید ادامه دهید.';
  }

  @override
  String get update_all_foreign => 'برخی به‌روزرسانی‌ها از مخزن دیگری می‌آیند';

  @override
  String get update_all_foreign_msg =>
      'پس از به‌روزرسانی، این افزونه‌ها به‌روزرسانی‌ها را از مخزن جدید می‌گیرند. فقط اگر به آن اعتماد دارید آن‌ها را شامل کنید.';

  @override
  String get update_all_skip_foreign => 'فقط از مخزن خودشان';

  @override
  String get device_sync => 'همگام‌سازی بین دستگاه‌های شما';

  @override
  String get device_sync_host_section => 'این دستگاه به‌عنوان میزبان';

  @override
  String get device_sync_host => 'میزبانی همگام‌سازی روی این دستگاه';

  @override
  String get device_sync_host_info =>
      'دستگاه‌های دیگرتان از طریق شبکه محلی یا Tailscale، به‌صورت رمزگذاری‌شده و فقط پس از جفت شدن، با این دستگاه همگام می‌شوند. برنامه را روی این دستگاه باز نگه دارید تا بتوانند همگام شوند.';

  @override
  String device_sync_host_running(String port) {
    return 'در حال گوش دادن روی درگاه $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'درگاه $taken در حال استفاده است، بنابراین میزبان فعلاً روی $port گوش می‌دهد. وقتی دوباره به $taken برگردد، دستگاه‌های جفت‌شده آن را باز پیدا می‌کنند.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'راه‌اندازی میزبان ممکن نشد: $error';
  }

  @override
  String get device_sync_add_device => 'افزودن دستگاه';

  @override
  String get device_sync_paired_devices => 'دستگاه‌های جفت‌شده';

  @override
  String get device_sync_no_paired => 'هنوز هیچ دستگاهی جفت نشده است';

  @override
  String device_sync_paired_on(String date) {
    return 'جفت‌شده در $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name حذف شود؟';
  }

  @override
  String get device_sync_forget_message =>
      'این دستگاه بلافاصله پذیرفتن آن را متوقف می‌کند. بعداً می‌تواند با یک کد QR جدید دوباره جفت شود.';

  @override
  String get device_sync_join_section => 'پیوستن به میزبان';

  @override
  String get device_sync_join_info =>
      'با دستگاهی که میزبان همگام‌سازی است، یا با سرور همگام‌سازی خودتان جفت کنید. هر دستگاه کد QR خود را در «افزودن دستگاه» نشان می‌دهد.';

  @override
  String get device_sync_scan => 'اسکن کد QR میزبان';

  @override
  String get device_sync_paste => 'چسباندن پیوند جفت‌سازی';

  @override
  String get device_sync_link => 'پیوند جفت‌سازی';

  @override
  String get device_sync_link_invalid => 'این پیوند جفت‌سازی نیست';

  @override
  String get device_sync_pair => 'جفت کردن';

  @override
  String get device_sync_link_title => 'با این دستگاه جفت شود؟';

  @override
  String device_sync_link_message(String host) {
    return 'کتابخانه، تاریخچه و تنظیمات شما با $host به اشتراک گذاشته می‌شود. فقط با دستگاه خودتان جفت کنید.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'همگام‌سازی از $date کار نکرده است';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter، $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter، صفحه $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter، صفحه $page از $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter، خوانده‌شده';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter، دیده‌شده';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter، بعدی: $next';
  }

  @override
  String n_new(int count) {
    return '$count تازه';
  }

  @override
  String next_named(String name) {
    return 'بعدی: $name';
  }

  @override
  String get upcoming => 'پیش‌رو';

  @override
  String get tomorrow => 'فردا';

  @override
  String get upcoming_episode => 'قسمت جدید';

  @override
  String get upcoming_chapter => 'فصل جدید';

  @override
  String release_out_not_at(String source) {
    return 'منتشر شده، هنوز در $source نیست';
  }

  @override
  String get release_looking => 'در حال جستجو…';

  @override
  String get release_not_there => 'هنوز آنجا نیست';

  @override
  String get release_there => 'آنجا هست';

  @override
  String get release_other_sources => 'منابع دیگر';

  @override
  String get release_no_other_source => 'هیچ منبع دیگری آن را ندارد';

  @override
  String get nothing_upcoming => 'هنوز چیزی انتظار نمی‌رود';

  @override
  String get nothing_that_day => 'در این روز چیزی نیست';

  @override
  String get show_all_days => 'نمایش همهٔ روزها';

  @override
  String get no_fixed_day => 'بدون روز ثابت';

  @override
  String get no_dates_known => 'هنوز تاریخی معلوم نیست';

  @override
  String get around_this_day => 'حوالی همین روز';

  @override
  String last_on(String date) {
    return 'آخرین بار در $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first، $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first و $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تقریباً هر $n روز',
      one: 'تقریباً هر روز',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تقریباً هر $n هفته',
      one: 'تقریباً هر هفته',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تقریباً هر $n ماه',
      one: 'تقریباً هر ماه',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'زمان انتشار قسمت‌های جدید';

  @override
  String get when_new_chapters => 'زمان انتشار فصل‌های جدید';

  @override
  String get release_worked_out => 'برنامه تشخیص می‌دهد';

  @override
  String release_weekly(String day) {
    return '$day‌ها';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days ساعت $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when، به گفتهٔ $source.';
  }

  @override
  String release_from_only(String source) {
    return 'به گفتهٔ $source.';
  }

  @override
  String release_calendar(String name) {
    return 'تقویم $name';
  }

  @override
  String release_next(String list) {
    return 'بعدی: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number در $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, برآورد از $count قسمت آخر. $kept تا از آن‌ها در همان روز منتشر شد';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, برآورد از $count فصل آخر. $kept تا از آن‌ها در همان روز منتشر شد';
  }

  @override
  String get release_chosen => 'در روزهایی که انتخاب می‌کنم';

  @override
  String get release_none => 'دیگر چیزی منتشر نمی‌شود';

  @override
  String get release_none_info =>
      'از «پیش‌رو» بیرون می‌رود و دیگر برای موارد جدید بررسی نمی‌شود';

  @override
  String get release_time => 'ساعت';

  @override
  String get release_any_time => 'هر ساعتی';

  @override
  String get release_how_often => 'هر چند وقت';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'هر $n هفته',
      one: 'هر هفته',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'هر $n هفته، $day';
  }

  @override
  String release_every_month(int n) {
    return 'هر ماه، روز $n';
  }

  @override
  String release_about(String time) {
    return 'حدود $time';
  }

  @override
  String get release_seems_over => 'انتظار مورد تازه‌ای نیست';

  @override
  String get device_sync_pairing =>
      'در حال جفت‌سازی… این دستگاه را روی میزبان بپذیرید';

  @override
  String get device_sync_paired => 'با میزبان جفت شد';

  @override
  String get device_sync_wrong_code =>
      'کد اشتباه است. یک کد QR جدید روی میزبان نمایش دهید و دوباره تلاش کنید.';

  @override
  String get device_sync_refused =>
      'میزبان این دستگاه را رد کرد، یا کد منقضی شده است.';

  @override
  String get device_sync_closed =>
      'میزبان اکنون دستگاه جدیدی نمی‌پذیرد. یک کد QR جدید روی میزبان نمایش دهید و دوباره تلاش کنید.';

  @override
  String get device_sync_closed_by_codes =>
      'جفت‌سازی پس از پنج کد اشتباه بسته شد.';

  @override
  String get device_sync_code_expired => 'این کد منقضی شده است.';

  @override
  String get device_sync_new_code => 'کد جدید';

  @override
  String get device_sync_unreachable =>
      'دسترسی به میزبان ممکن نشد. هر دو دستگاه باید در یک شبکه باشند.';

  @override
  String get device_sync_invite_info =>
      'روی دستگاه دیگر، تنظیمات ← پشتیبان‌گیری و همگام‌سازی ← همگام‌سازی ← جفت شدن با دستگاه یا سرور را باز کنید و این کد را اسکن کنید یا پیوند را جای‌گذاری کنید. فقط یک بار و تا ۵ دقیقه کار می‌کند.';

  @override
  String get device_sync_copy_link => 'کپی پیوند';

  @override
  String get device_sync_link_copied => 'پیوند کپی شد';

  @override
  String get device_sync_no_network =>
      'این دستگاه به شبکه محلی وصل نیست، بنابراین هیچ دستگاه دیگری نمی‌تواند به آن دسترسی پیدا کند.';

  @override
  String get device_sync_allow_title => 'به این دستگاه اجازه داده شود؟';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» می‌خواهد با این دستگاه همگام شود. فقط اگر مال شماست اجازه دهید.';
  }

  @override
  String get device_sync_allow => 'اجازه دادن';

  @override
  String get device_sync_deny => 'رد کردن';

  @override
  String get device_sync_switch_title =>
      'مقصد همگام‌سازی این دستگاه تغییر کند؟';

  @override
  String device_sync_switch_message(String server) {
    return 'این دستگاه دیگر با $server همگام نمی‌شود. هیچ چیزی حذف نمی‌شود، نه اینجا و نه آنجا.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'همگام با میزبان در $server';
  }

  @override
  String get device_sync_with_this_device => 'همگام با میزبان این دستگاه';

  @override
  String get device_sync_leave => 'توقف همگام‌سازی با میزبان';

  @override
  String get stop_syncing => 'توقف همگام‌سازی';

  @override
  String get device_sync_stop_host_title => 'میزبانی متوقف شود؟';

  @override
  String get stop_hosting => 'توقف میزبانی';

  @override
  String get device_sync_stop_host_message =>
      'دستگاه‌های دیگرتان تا زمانی که دوباره روشن شود نمی‌توانند همگام شوند. آنچه میزبان ذخیره کرده روی این دستگاه می‌ماند.';

  @override
  String get device_sync_scan_hint =>
      'دوربین را به سمت کد QR روی میزبان بگیرید';

  @override
  String get device_sync_no_camera => 'اینجا نمی‌توان از دوربین استفاده کرد';

  @override
  String get device_sync_camera_off => 'دسترسی به دوربین خاموش است';

  @override
  String sync_refused(String what) {
    return 'همگام‌سازی به دلیل $what رد شد. Tabiyomi و سرور همگام‌سازی را به‌روزرسانی کنید و دوباره تلاش کنید.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'این موارد برای همگام‌سازی بیش از حد طولانی هستند و کنار گذاشته شدند: $items';
  }

  @override
  String get missing_chapters_title => 'فصل‌های ناموجود';

  @override
  String get missing_episodes_title => 'قسمت‌های ناموجود';

  @override
  String get missing_chapters_info =>
      'هیچ فصلی از این مجموعه این شماره‌ها را ندارد. ممکن است منبع آن‌ها را نداشته باشد، یا شماره‌گذاری متفاوتی داشته باشد.';

  @override
  String get missing_episodes_info =>
      'هیچ قسمتی از این مجموعه این شماره‌ها را ندارد. ممکن است منبع آن‌ها را نداشته باشد، یا شماره‌گذاری متفاوتی داشته باشد.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فصل‌های $numbers ناموجودند',
      one: 'فصل $numbers ناموجود است',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'فصل بعدی $chapter است.';
  }

  @override
  String get warn_missing_chapters => 'هشدار درباره فصل‌های ناموجود';

  @override
  String get warn_missing_chapters_subtitle =>
      'پیش از رفتن به فصل بعدی، بگوید کدام شماره‌های فصل رد می‌شوند.';

  @override
  String get danmaku => 'دانماکو';

  @override
  String get danmaku_failed =>
      'نظرها بارگیری نشدند. برای تلاش دوباره ضربه بزنید.';

  @override
  String get show_danmaku => 'نمایش دانماکو';

  @override
  String get show_danmaku_subtitle => 'نظرهای شناور از منبع یا سایت‌های دیگر';

  @override
  String get danmaku_outline => 'دور متن';

  @override
  String get danmaku_outline_none => 'هیچ';

  @override
  String get danmaku_size => 'اندازه';

  @override
  String get danmaku_area => 'ناحیه';

  @override
  String get danmaku_density => 'تراکم';

  @override
  String get danmaku_hide_spam => 'پنهان‌کردن هرزنظرها';

  @override
  String get danmaku_hide_types => 'پنهان‌کردن انواع نظر';

  @override
  String get danmaku_scrolling => 'متحرک';

  @override
  String get danmaku_top => 'بالا';

  @override
  String get danmaku_bottom => 'پایین';

  @override
  String get danmaku_repeats => 'تکراری‌ها';

  @override
  String get include_danmaku => 'همراه دانماکو';

  @override
  String get downloading_file => 'در حال دانلود فایل…';

  @override
  String get file_not_downloaded =>
      'فایل دانلود نشد. اتصال را بررسی کنید و دوباره تلاش کنید.';

  @override
  String book_file_missing(String folder) {
    return 'فایل در «$folder» نیست: جابه‌جا، تغییرنام‌داده یا حذف شده است.';
  }

  @override
  String local_title_missing(String folder) {
    return 'فایل‌های آن در «$folder» نیستند: جابه‌جا، تغییرنام‌داده یا حذف شده‌اند. پیشرفت شما حفظ می‌شود.';
  }

  @override
  String get local_missing_badge => 'ناموجود';

  @override
  String get add_new_books_to => 'افزودن کتاب‌های جدید به';

  @override
  String get keep_books_downloaded_tip =>
      'کتاب‌های iCloud Drive ممکن است برای صرفه‌جویی در فضا از این دستگاه برداشته شوند و هنگام باز کردن دوباره دانلود شوند. برای نگه‌داشتنشان اینجا، در «فایل‌ها» پوشه را لمس کنید و نگه دارید و «دانلودشده نگه دار» را انتخاب کنید.';

  @override
  String book_not_added(String folder) {
    return 'دسترسی به «$folder» ممکن نیست، پس چیزی اضافه نشد. پوشه را در تنظیمات، دانلودها و فضای ذخیره‌سازی دوباره انتخاب کنید.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'روی این دستگاه نیست: پوشه «$folder» اینجا تنظیم نشده است. پوشه‌ای را که این در آن است اضافه کنید تا باز شود.';
  }

  @override
  String get book_still_downloading =>
      'iCloud هنوز در حال دانلود فایل است. کمی بعد دوباره تلاش کنید.';

  @override
  String get local_icloud_download_failed =>
      'iCloud نتوانست این کتاب را دانلود کند. اتصال را بررسی کنید و دوباره تلاش کنید.';

  @override
  String book_downloading(String name, String size) {
    return 'در حال دانلود $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'در حال دانلود $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'کتاب‌های $format پشتیبانی نمی‌شوند: $message';
  }

  @override
  String get set_up_folders => 'تنظیم پوشه‌ها';

  @override
  String get repick_folder => 'انتخاب دوباره پوشه';

  @override
  String book_already_there(String names) {
    return 'از قبل در پوشه کتاب‌های شما هست: $names';
  }

  @override
  String get import_volumes_title => 'جلدهای یک عنوان؟';

  @override
  String import_volumes_msg(int count, String name) {
    return 'این $count فایل شبیه جلدهای «$name» هستند. آن‌ها را یک عنوان اضافه کنید یا کتاب‌های جدا نگه دارید.';
  }

  @override
  String get import_volumes_one => 'یک عنوان';

  @override
  String get import_volumes_separate => 'کتاب‌های جدا';

  @override
  String delete_local_files_msg(String files) {
    return '$files از پوشه‌اش حذف می‌شود. از همه دستگاه‌هایی که آن پوشه را دارند پاک می‌شود و این کار بازگشت‌ناپذیر است.';
  }

  @override
  String get added_to_library => 'به کتابخانه اضافه شد';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کتاب افزوده شد',
      one: '$count کتاب افزوده شد',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'در حال افزودن $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name باز نشد: $reason';
  }

  @override
  String get pick_folder_hint =>
      'در پنجره انتخاب، وارد پوشه دلخواه شوید و سپس «باز کردن» را بزنید';

  @override
  String get folders_unavailable => 'در این نصب نمی‌توان پوشه انتخاب کرد';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'سرویس امضای شما Tabiyomi را با $signed امضا کرده، در حالی که شناسه خود برنامه $bundle است. iOS فقط وقتی این دو یکسان باشند اجازه می‌دهد برنامه پوشه‌ها و فایل‌ها را در جای خود باز کند؛ پس اینجا پوشه قابل انتخاب نیست و باز کردن کتاب از «فایل‌ها» با Tabiyomi ناموفق می‌شود. به‌جای آن کتاب‌ها را در پوشه خود Tabiyomi بگذارید (فایل‌ها › روی iPhone من › Tabiyomi › local) که خودش آن را می‌خواند، یا با «وارد کردن» اضافه کنید.';
  }

  @override
  String get show_in_files => 'نمایش در «فایل‌ها»';

  @override
  String get remove_from_library => 'حذف از کتابخانه';

  @override
  String get delete_file_everywhere => 'حذف فایل از همه‌جا';

  @override
  String local_files_not_deleted(String titles) {
    return 'برخی فایل‌ها حذف نشدند، پس این‌ها در کتابخانه می‌مانند: $titles';
  }

  @override
  String get keep_on_this_device => 'نگه‌داشتن روی این دستگاه';

  @override
  String get also_delete_downloads => 'فایل‌های دانلودشده‌شان هم حذف شود';

  @override
  String get backup_restored => 'پشتیبان بازیابی شد';

  @override
  String get app_lock_turned_off_no_passcode =>
      'قفل برنامه خاموش است: این دستگاه دیگر رمز یا قفل زیست‌سنجی برای باز کردن آن ندارد.';

  @override
  String get photos_access_denied =>
      'Tabiyomi اجازه افزودن به «تصاویر» را ندارد. در تنظیمات > حریم خصوصی و امنیت > تصاویر اجازه دهید.';

  @override
  String get picture_not_saved => 'تصویر ذخیره نشد';

  @override
  String get picture_not_available => 'تصویر هنوز بارگیری نشده است';

  @override
  String get downloads_stay_where_they_are =>
      'دانلودهای قبلی در پوشه خود می‌مانند. تا وقتی پوشه وجود دارد، برنامه همچنان آن‌ها را آنجا پیدا و حذف می‌کند. دانلودهای جدید به پوشه جدید می‌روند.';

  @override
  String get mark_previous_as_read => 'علامت‌گذاری قبلی‌ها به‌عنوان خوانده‌شده';

  @override
  String get already_downloaded_or_queued => 'از قبل دانلود شده یا در صف است';

  @override
  String get no_unread_to_download => 'مورد خوانده‌نشده‌ای برای دانلود نیست';

  @override
  String get no_unwatched_to_download => 'مورد تماشانشده‌ای برای دانلود نیست';

  @override
  String get no_chapters => 'فصلی نیست';

  @override
  String get no_episodes => 'قسمتی نیست';

  @override
  String get no_chapters_match_filters => 'چیزی با فیلترها مطابقت ندارد';

  @override
  String get clear_filters => 'پاک‌کردن فیلترها';

  @override
  String get pull_to_refresh_chapters =>
      'برای پرسیدن دوباره از منبع، پایین بکشید.';

  @override
  String get device_sync_invite_failed =>
      'جفت‌سازی باز نشد. مطمئن شوید این دستگاه میزبان است و دوباره تلاش کنید.';

  @override
  String tracker_update_pending(String tracker) {
    return 'به‌روزرسانی $tracker ممکن نشد. با باز شدن برنامه یا برگشتن شبکه دوباره فرستاده می‌شود.';
  }

  @override
  String get tracker_not_sent_yet =>
      'پیشرفت هنوز فرستاده نشده: با باز شدن برنامه یا برگشتن شبکه دوباره فرستاده می‌شود';

  @override
  String tracker_login_failed(String tracker) {
    return 'ورود به $tracker ممکن نشد. دوباره تلاش کنید.';
  }

  @override
  String get shelf_search_results => 'نتایج جستجو';

  @override
  String get shelf_continue_watching_series => 'ادامه تماشای سریال‌ها';

  @override
  String get shelf_continue_watching_movies => 'ادامه تماشای فیلم‌ها';

  @override
  String get shelf_watchlist_series => 'سریال‌های فهرست تماشا';

  @override
  String get shelf_watchlist_movies => 'فیلم‌های فهرست تماشا';

  @override
  String get shelf_trending_series => 'سریال‌های پرطرفدار روز';

  @override
  String get shelf_trending_movies => 'فیلم‌های پرطرفدار روز';

  @override
  String get shelf_popular_series => 'سریال‌های محبوب';

  @override
  String get shelf_popular_movies => 'فیلم‌های محبوب';

  @override
  String get shelf_top_series => 'برترین سریال‌های تاریخ';

  @override
  String get shelf_top_movies => 'برترین فیلم‌های تاریخ';

  @override
  String get shelf_airing_series => 'سریال‌های در حال پخش';

  @override
  String get shelf_airing_anime => 'انیمه‌های در حال پخش';

  @override
  String get shelf_popular_anime => 'انیمه‌های محبوب';

  @override
  String get shelf_upcoming_anime => 'انیمه‌های پیش‌رو';

  @override
  String get shelf_latest_anime => 'تازه‌ترین انیمه‌ها';

  @override
  String get shelf_best_rated_anime => 'انیمه‌های با بالاترین امتیاز';

  @override
  String get shelf_trending_anime => 'انیمه‌های پرطرفدار روز';

  @override
  String get shelf_continue_reading => 'ادامه خواندن';

  @override
  String get shelf_popular_manga => 'مانگاهای محبوب';

  @override
  String get shelf_top_manga => 'برترین مانگاها';

  @override
  String get shelf_top_manhwa => 'برترین مانهواها';

  @override
  String get shelf_top_manhua => 'برترین مانهواهای چینی';

  @override
  String get shelf_upcoming_manga => 'مانگاهای پیش‌رو';

  @override
  String get shelf_trending_manga => 'مانگاهای پرطرفدار روز';

  @override
  String get shelf_latest_manga => 'تازه‌ترین مانگاها';

  @override
  String get shelf_best_rated_manga => 'مانگاهای با بالاترین امتیاز';

  @override
  String get shelf_trending_novels => 'رمان‌های پرطرفدار روز';

  @override
  String get shelf_popular_novels => 'رمان‌های محبوب';

  @override
  String get shelf_best_rated => 'بالاترین امتیاز';

  @override
  String get shelf_most_read => 'پرخواننده‌ترین‌ها';

  @override
  String repositories_not_read(String names) {
    return 'خوانده نشد: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'افزونه‌های به‌روزشده: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'به‌روزرسانی نشد: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'برای خواندن دوباره مخزن‌ها پایین بکشید.';

  @override
  String get check_for_extension_updates_subtitle =>
      'مخزن‌ها را هنگام باز شدن برنامه می‌خواند. برای خواندن همین حالا، در برگه افزونه‌ها پایین بکشید.';

  @override
  String get android_proxy_description =>
      'اختیاری: نشانی دستگاهی که M-Extension-Server روی آن اجرا می‌شود، برای اجرای افزونه‌های Mihon روی آن.';

  @override
  String get delete_cookies_message =>
      'با این کار از وب‌سایت این منبع در برنامه خارج می‌شوید.';

  @override
  String get uninstall_extension_detail =>
      'تنظیمات و ورودهای آن حذف می‌شود. عنوان‌های کتابخانه می‌مانند.';

  @override
  String get needs_page_tap_zones =>
      'برای استفاده از این، «ورق‌زدن با ضربه روی کناره‌ها» را روشن کنید.';

  @override
  String get auto_library_update_when =>
      'وقتی برنامه باز می‌شود یا به آن برمی‌گردید و این مدت گذشته باشد، کتابخانه را برای فصل‌های جدید بررسی می‌کند. وقتی برنامه بسته است هرگز اجرا نمی‌شود.';

  @override
  String get user_agent_reset_hint => 'برای بازگشت به پیش‌فرض خالی بگذارید.';

  @override
  String get paused => 'متوقف شده';

  @override
  String get queued => 'در صف';

  @override
  String get download_empty_chapter => 'منبع فصل خالی فرستاد';

  @override
  String get drag_to_reorder => 'برای تغییر ترتیب بکشید';

  @override
  String get bar_mark_read => 'خوانده‌شده';

  @override
  String get bar_mark_unread => 'خوانده‌نشده';

  @override
  String get bar_mark_seen => 'دیده‌شده';

  @override
  String get bar_mark_unseen => 'دیده‌نشده';

  @override
  String get bar_mark_previous => 'قبلی‌ها';

  @override
  String get bar_unbookmark => 'حذف نشانک';

  @override
  String get bar_buttons_title => 'دکمه‌های نوار';

  @override
  String get bar_buttons_help =>
      'برای تغییر ترتیب بکشید. آنچه خاموش است در ⋮ بالا می‌ماند.';

  @override
  String get bar_buttons_help_player =>
      'برای تغییر ترتیب بکشید. آنچه خاموش است در تنظیمات می‌ماند.';

  @override
  String get bar_buttons_help_remote =>
      'برای تغییر ترتیب از کلیدهای جهت‌دار استفاده کنید. آنچه خاموش است در ⋮ بالا می‌ماند.';

  @override
  String get bar_names => 'نام زیر دکمه‌ها';

  @override
  String get bar_names_info => 'در خواننده‌ها و پخش‌کننده';

  @override
  String get bar_always_there => 'همیشه هست';

  @override
  String get bar_pages => 'صفحه‌ها';

  @override
  String get bar_mode => 'حالت';

  @override
  String get bar_crop => 'برش';

  @override
  String get bar_double => 'دوصفحه‌ای';

  @override
  String get bar_save_page => 'ذخیره صفحه';

  @override
  String get bar_web => 'وب';

  @override
  String reader_read_from(String group) {
    return 'خواندن از $group';
  }

  @override
  String get reader_read_copy => 'خواندن نسخه دیگر';

  @override
  String get delete_all_downloads => 'حذف همه دانلودها';

  @override
  String get delete_all_downloads_message =>
      'همه فصل‌ها و قسمت‌های دانلودشده از این دستگاه حذف و صف دانلود خالی می‌شود. عنوان‌ها در کتابخانه می‌مانند.';

  @override
  String get downloads_deleted => 'دانلودها حذف شدند';

  @override
  String get local_folders_read => 'پوشه‌های محلی دوباره خوانده شدند';

  @override
  String local_folder_overlap(String name) {
    return 'با $name که از قبل اضافه شده هم‌پوشانی دارد.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'دسترسی به $name برقرار شد.';
  }

  @override
  String get local_folder_cant_reach => 'در دسترس نیست';

  @override
  String get local_folder_access_lost => 'دسترسی قطع شد';

  @override
  String get local_folder_repick => 'انتخاب دوباره';

  @override
  String get local_folder_change_location => 'تغییر محل';

  @override
  String get remove_local_folder => 'حذف پوشه';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان تا افزودن دوباره پوشه پنهان می‌شوند',
      one: '$count عنوان تا افزودن دوباره پوشه پنهان می‌شود',
      zero: 'هیچ عنوانی پنهان نمی‌شود',
    );
    return 'فایل‌های شما سر جایشان می‌مانند. $_temp0.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      one: '$count عنوان',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'همه';

  @override
  String get local_empty_no_folder => 'هنوز پوشه‌ای نیست';

  @override
  String get local_empty_no_folder_msg =>
      'پوشه‌ای که کتاب، مانگا یا انیمه دارد اضافه کنید، یا فایلی را از «فایل‌ها» باز کنید.';

  @override
  String get local_empty_no_titles => 'در پوشه‌هایتان چیزی پیدا نشد';

  @override
  String get local_formats_novel =>
      'کتاب‌ها از فایل‌های EPUB، MOBI، AZW3، FB2 و TXT خوانده می‌شوند: تکی، یا یک پوشه برای هر عنوان.';

  @override
  String get local_formats_novel_no_web =>
      'کتاب‌ها از فایل‌های EPUB و TXT خوانده می‌شوند: تکی، یا یک پوشه برای هر عنوان. قالب‌های MOBI، AZW3 و FB2 پشتیبانی نمی‌شوند.';

  @override
  String get local_formats_manga =>
      'هر عنوان پوشه‌ای از فصل‌هاست: پوشه‌های تصویر، یا فایل‌های CBZ، ZIP، CBT و TAR. تصویرها JPG، PNG و WebP هستند.';

  @override
  String get local_formats_anime =>
      'هر عنوان پوشه‌ای از فایل‌های ویدیویی (MP4، MKV، MOV، AVI، FLV، WMV یا MPEG) یا صوتی است. کتاب صوتی تک‌فایلی (M4B، MP3، M4A، AAC، OGG، Opus یا FLAC) هم می‌تواند به‌تنهایی باشد.';

  @override
  String get local_book_in_icloud =>
      'این کتاب هنوز در iCloud است و روی این دستگاه نیست.';

  @override
  String get local_book_in_icloud_short => 'در iCloud';

  @override
  String get local_book_cant_read => 'خواندنی نیست';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name خوانده نشد: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      one: '$titles عنوان',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders پوشه',
      one: '$folders پوشه',
    );
    return '$_temp0 در $_temp1';
  }

  @override
  String get local_source_empty => 'هنوز چیزی پیدا نشده';

  @override
  String get local_title_gone => 'آن عنوان دیگر در پوشه‌های شما نیست.';

  @override
  String local_folder_name_used(String name) {
    return 'پوشه‌ای با نام $name از قبل هست.';
  }

  @override
  String get local_folder_name_invalid => 'نام نمی‌تواند / یا \\ داشته باشد';

  @override
  String get details => 'جزئیات';

  @override
  String get sync_pair_again =>
      'میزبان دیگر این دستگاه را نمی‌شناسد. در تنظیمات > پشتیبان‌گیری و همگام‌سازی دوباره آن را با میزبان جفت کنید.';

  @override
  String get book_copy => 'کپی';

  @override
  String get book_highlight => 'هایلایت';

  @override
  String get book_note => 'یادداشت';

  @override
  String get book_go_to_note => 'رفتن به یادداشت';

  @override
  String get book_copied => 'کپی شد';

  @override
  String get book_lookup_copy_text => 'کپی متن انتخاب‌شده';

  @override
  String book_cannot_open(String message) {
    return 'این کتاب باز نمی‌شود: $message';
  }

  @override
  String get book_cannot_open_now => 'این کتاب فعلاً باز نمی‌شود.';

  @override
  String get book_format_not_supported =>
      'خوانندهٔ این دستگاه فقط کتاب‌های EPUB و TXT را باز می‌کند. برای خواندن در اینجا کتاب را به EPUB تبدیل کنید.';

  @override
  String get book_back => 'بازگشت';

  @override
  String book_back_to_page(String page) {
    return 'بازگشت به صفحه $page';
  }

  @override
  String get book_back_to_timer => 'بازگشت به جایی که زمان‌سنج شروع شد';

  @override
  String get bar_listen => 'شنیدن';

  @override
  String get bar_rotate => 'چرخش';

  @override
  String get bar_scroll => 'پیمایش';

  @override
  String book_page(String page) {
    return 'صفحه $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'فصل $number';
  }

  @override
  String get book_contents => 'فهرست مطالب';

  @override
  String get book_bookmarks => 'نشانک‌ها';

  @override
  String get book_highlights => 'هایلایت‌ها';

  @override
  String get book_look => 'تم‌ها و تنظیمات';

  @override
  String book_page_of(String current, String total) {
    return '$current از $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'فصل $current از $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count دقیقه تا پایان فصل';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحه تا پایان فصل',
      one: '$count صفحه تا پایان فصل',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time تا پایان کتاب';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours ساعت $minutes دقیقه';
  }

  @override
  String get book_status_cycle => 'نمایش پیشرفت دیگر';

  @override
  String get book_highlight_deleted => 'هایلایت حذف شد';

  @override
  String get book_bookmark_removed => 'نشانک حذف شد';

  @override
  String get book_incognito_not_saved =>
      'حالت ناشناس: هایلایت‌ها و یادداشت‌ها ذخیره نمی‌شوند.';

  @override
  String get book_underline => 'زیرخط';

  @override
  String get book_color_yellow => 'زرد';

  @override
  String get book_color_green => 'سبز';

  @override
  String get book_color_blue => 'آبی';

  @override
  String get book_color_pink => 'صورتی';

  @override
  String get book_color_purple => 'بنفش';

  @override
  String get book_search_previous => 'نتیجه قبلی';

  @override
  String get book_search_next => 'نتیجه بعدی';

  @override
  String book_search_position(int current, int total) {
    return '$current از $total';
  }

  @override
  String get book_settings_reset => 'تنظیمات بازنشانی شد';

  @override
  String get vocabulary_no_match => 'هیچ واژه ذخیره‌شده‌ای مطابقت ندارد';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count واژه حذف شد',
      one: 'واژه حذف شد',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'برون‌بری';

  @override
  String get book_no_bookmarks =>
      'هنوز نشانکی نیست. برای نشان‌کردن صفحه، روی نشانک بالا ضربه بزنید.';

  @override
  String get book_no_highlights =>
      'هنوز هایلایتی نیست. برای هایلایت یا افزودن یادداشت، متن را انتخاب کنید.';

  @override
  String get book_search_hint => 'جستجو در این کتاب';

  @override
  String book_go_to_page(String page) {
    return 'رفتن به صفحه $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'رفتن به فصل $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتیجه',
      one: '$count نتیجه',
      zero: 'نتیجه‌ای نیست',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'واژه‌نامه iOS';

  @override
  String get book_translate_into => 'ترجمه به';

  @override
  String get book_second_language => 'زبان دوم';

  @override
  String book_second_language_for(String language) {
    return 'برای متنی که از قبل به $language است';
  }

  @override
  String get book_lookup => 'جستجوی واژه';

  @override
  String get book_device_language => 'زبان دستگاه';

  @override
  String get book_lookup_speak => 'تلفظ';

  @override
  String get book_lookup_save => 'ذخیره در واژگان';

  @override
  String get book_lookup_saved => 'در واژگان ذخیره شد';

  @override
  String get book_lookup_known => 'قبلاً ذخیره شده';

  @override
  String get book_lookup_saved_empty => 'بدون معنی ذخیره شد';

  @override
  String get book_lookup_removed => 'از واژگان حذف شد';

  @override
  String get book_lookup_try_part => 'بخشی از آن را جستجو کنید:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'ترجمه $languages به یک دانلود یک‌باره نیاز دارد و پس از آن آفلاین کار می‌کند.';
  }

  @override
  String get book_lookup_download => 'دانلود';

  @override
  String book_lookup_downloading(String languages) {
    return 'در حال آماده‌سازی $languages برای ترجمه روی این دستگاه';
  }

  @override
  String book_lookup_same(String language) {
    return 'این متن از قبل به $language است. برای ترجمه، زبان دومی انتخاب کنید.';
  }

  @override
  String get book_lookup_search_languages => 'جستجوی زبان‌ها';

  @override
  String get book_lookup_on_device => 'روی این دستگاه';

  @override
  String get book_lookup_recent => 'اخیر';

  @override
  String get book_lookup_all => 'همه زبان‌ها';

  @override
  String get book_chapter_slow => 'بارگیری این فصل بیش از حد طول کشیده است.';

  @override
  String get book_lookup_instant => 'باز شدن فوری کارت با نگه‌داشتن واژه';

  @override
  String get book_lookup_edge => 'جای کارت';

  @override
  String get book_lookup_auto => 'خودکار';

  @override
  String get book_lookup_top => 'بالا';

  @override
  String get book_lookup_bottom => 'پایین';

  @override
  String get book_lookup_to_top => 'بردن کارت به بالا';

  @override
  String get book_lookup_to_bottom => 'بردن کارت به پایین';

  @override
  String get book_lookup_in_sentence => 'در این جمله';

  @override
  String get book_lookup_ask_meaning => 'پرسش معنایش در اینجا از هوش مصنوعی';

  @override
  String get book_lookup_find => 'جستجو در این کتاب';

  @override
  String get book_lookup_remove => 'حذف از واژگان';

  @override
  String get book_translate => 'ترجمه';

  @override
  String get book_dictionary => 'واژه‌نامه';

  @override
  String get book_translator => 'مترجم';

  @override
  String get book_lookup_translation => 'ترجمه';

  @override
  String get book_lookup_back => 'بازگشت';

  @override
  String get book_pronunciation => 'تلفظ';

  @override
  String book_lookup_similar(String words) {
    return 'مشابه: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'هیچ‌یک از واژه‌نامه‌ها «$word» را ندارد.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'مدخلی برای «$word» در $dictionary نیست.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'دسترسی به $dictionary ممکن نشد. اتصال خود را بررسی کنید.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary درخواست را رد کرد.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary پاسخ داد، اما پاسخش خوانده نشد.';
  }

  @override
  String get book_offline_missing =>
      'واژه‌نامه آفلاین هنوز روی این دستگاه نیست.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'جستجوی $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name به کلید شما نیاز دارد: آن را در تنظیمات جستجوی واژه، بخش مترجم اضافه کنید.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name کلید را نپذیرفت$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: درخواست‌ها بیش از حد است یا سهمیه تمام شده$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'دسترسی به $name ممکن نشد.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name به‌موقع پاسخ نداد.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name نمی‌تواند $languages را ترجمه کند.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name نتوانست این را ترجمه کند$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'امتحان $name';
  }

  @override
  String get book_lookup_not_saved => 'واژه ذخیره نشد.';

  @override
  String get book_dictionary_cambridge_zh => 'کمبریج انگلیسی–چینی';

  @override
  String get book_dictionary_cambridge_zh_short => 'کمبریج EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'دوزبانه';

  @override
  String get book_dictionary_about_bing => 'دوزبانه، با مثال';

  @override
  String get book_dictionary_about_cambridge_zh => 'دوزبانه، برای زبان‌آموزان';

  @override
  String get book_dictionary_about_offline => 'آفلاین، دوزبانه';

  @override
  String get book_dictionary_about_cambridge => 'برای زبان‌آموزان، با سطح‌بندی';

  @override
  String get book_dictionary_about_oxford => 'برای زبان‌آموزان';

  @override
  String get book_dictionary_about_longman => 'برای زبان‌آموزان';

  @override
  String get book_dictionary_about_google => 'تعریف‌های کوتاه و مترادف‌ها';

  @override
  String get book_dictionary_about_vocabulary => 'توضیح به زبان ساده';

  @override
  String get book_dictionary_en => 'واژه‌نامه انگلیسی';

  @override
  String get book_dictionary_zh => 'واژه‌نامه چینی';

  @override
  String get book_dictionaries => 'واژه‌نامه‌ها';

  @override
  String get book_dictionary_other => 'واژه‌نامه زبان‌های دیگر';

  @override
  String get book_dictionaries_order_note =>
      'اولین واژه‌نامه روشن پاسخ می‌دهد. اگر مدخلی نداشته باشد یا در دسترس نباشد، بقیه به همین ترتیب جایش را می‌گیرند.';

  @override
  String get book_offline_state_missing => 'دانلود نشده';

  @override
  String get book_lookup_card_settings => 'کارت';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'در $dictionary نیست. از $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why از $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'پاسخی از $dictionaries نیامد.';
  }

  @override
  String get book_lookup_none_on => 'همه واژه‌نامه‌های این واژه خاموش‌اند.';

  @override
  String get book_lookup_did_you_mean => 'منظورتان این بود:';

  @override
  String get book_dictionary_about_apple =>
      'واژه‌نامه‌های Apple که در تنظیمات iOS روشن شده‌اند';

  @override
  String get book_dictionary_about_guifan => 'چینی معیار، همراه انگلیسی';

  @override
  String get book_dictionary_about_moedict =>
      'واژه‌نامه تایوان، با واژه‌های قدیمی';

  @override
  String get book_dictionary_about_hanying => 'دوزبانه';

  @override
  String get book_dictionary_about_cedict =>
      'آفلاین، دوزبانه · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'دانشنامه';

  @override
  String get book_dictionary_about_wiktionary => 'رایگان، چندزبانه';

  @override
  String get book_lookup_google => 'جستجو در Google';

  @override
  String get book_translator_apple => 'مترجم Apple';

  @override
  String get book_translator_ai => 'مدل هوش مصنوعی';

  @override
  String get book_translator_about_google => 'رایگان، بدون کلید';

  @override
  String get book_translator_about_apple =>
      'روی این iPhone: متن از آن خارج نمی‌شود';

  @override
  String get book_translator_about_deepl =>
      'کلید DeepL API خودتان؛ طرح رایگان ماهانه ۵۰۰٬۰۰۰ نویسه می‌دهد';

  @override
  String get book_translator_about_azure =>
      'کلید Azure Translator خودتان؛ رده رایگان ماهانه ۲ میلیون نویسه می‌دهد';

  @override
  String get book_translator_about_ai =>
      'سرویسی که «پرسش از هوش مصنوعی» به کار می‌برد؛ معنی واژه در اینجا را هم می‌گوید';

  @override
  String get book_translator_key => 'کلید';

  @override
  String get book_translator_region => 'منطقه';

  @override
  String get book_translator_url => 'نشانی API';

  @override
  String get book_translator_model => 'مدل';

  @override
  String get book_translator_keys_stay =>
      'کلیدها در فضای امن این دستگاه می‌مانند. همگام نمی‌شوند و فقط پشتیبانی که با رمز عبور قفل شده می‌تواند آن‌ها را همراه داشته باشد.';

  @override
  String get book_translator_show_key => 'نمایش کلید';

  @override
  String get book_translator_hide_key => 'پنهان‌کردن کلید';

  @override
  String get book_translator_key_failed =>
      'کلید روی این دستگاه ذخیره نشد. تا بسته شدن برنامه کار می‌کند.';

  @override
  String get book_form_possessive => 'صورت ملکی';

  @override
  String get book_form_plural => 'جمع';

  @override
  String get book_form_past => 'زمان گذشته';

  @override
  String get book_form_past_participle => 'صفت مفعولی';

  @override
  String get book_form_ing => 'وجه وصفی حال';

  @override
  String get book_form_third => 'سوم‌شخص مفرد';

  @override
  String get book_form_comparative => 'صفت تفضیلی';

  @override
  String get book_form_superlative => 'صفت عالی';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds از $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'صورتی از $base';
  }

  @override
  String get book_lookup_more => 'بیشتر';

  @override
  String get book_lookup_less => 'کمتر';

  @override
  String get book_offline_dictionary => 'واژه‌نامه آفلاین';

  @override
  String book_offline_delete_msg(String size) {
    return 'واژه‌نامه آفلاین حذف شود؟ برای استفاده باید دوباره دانلود شود ($size).';
  }

  @override
  String get book_offline_delete_failed => 'حذف واژه‌نامه ممکن نشد.';

  @override
  String book_offline_download(String size) {
    return 'دانلود ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'در حال دانلود… $percent%';
  }

  @override
  String get book_offline_failed => 'دانلود واژه‌نامه ممکن نشد.';

  @override
  String get book_auto_slower => 'کندتر';

  @override
  String get book_auto_faster => 'تندتر';

  @override
  String book_auto_wpm(int words) {
    return '$words واژه در دقیقه';
  }

  @override
  String get book_translate_paragraphs => 'ترجمه زیر بندها';

  @override
  String get book_translate_paragraphs_about =>
      'با مترجمی که برای جستجوی واژه انتخاب شده';

  @override
  String get book_search_all_chapters => 'جستجو در همه فصل‌ها';

  @override
  String get book_search_opened_only =>
      'فقط فصل‌های بارگیری‌شده و بازشده جست‌وجو شدند؛ بقیه از منبع گرفته می‌شوند';

  @override
  String get book_pictures => 'تصویرها';

  @override
  String book_picture_number(int number) {
    return 'تصویر $number';
  }

  @override
  String get book_no_pictures => 'این کتاب تصویری ندارد.';

  @override
  String get book_no_pictures_opened =>
      'در فصل‌هایی که تاکنون باز شده‌اند تصویری نیست.';

  @override
  String get book_pictures_all_chapters => 'جستجو در همه فصل‌ها';

  @override
  String get book_pictures_opened_only =>
      'فقط فصل‌هایی که تاکنون باز شده‌اند بررسی شدند؛ بقیه از منبع گرفته می‌شوند';

  @override
  String get book_show_in_book => 'نمایش در کتاب';

  @override
  String get vocabulary => 'واژگان';

  @override
  String get vocabulary_empty =>
      'واژه‌هایی که از کارت واژه‌یاب کتاب ذخیره کنید اینجا نشان داده می‌شوند.';

  @override
  String get vocabulary_go_to_place => 'رفتن به محل';

  @override
  String get vocabulary_book_gone => 'آن کتاب دیگر در کتابخانه شما نیست.';

  @override
  String get vocabulary_all_books => 'همه کتاب‌ها';

  @override
  String get vocabulary_review => 'مرور';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count واژه برای امروز',
      one: '$count واژه برای امروز',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'چیزی در نوبت نیست';

  @override
  String vocabulary_review_waits(String when) {
    return 'چیزی در نوبت نیست · بعدی: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'بعدی: $when';
  }

  @override
  String get vocabulary_when_later => 'امروز، کمی بعد';

  @override
  String get vocabulary_when_tomorrow => 'فردا';

  @override
  String vocabulary_when_day(String day) {
    return 'روز $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد برای امروز مانده',
      one: '$count مورد برای امروز مانده',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'نمایش پاسخ';

  @override
  String get review_again => 'دوباره';

  @override
  String get review_hard => 'سخت';

  @override
  String get review_good => 'خوب';

  @override
  String get review_easy => 'آسان';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز',
      one: '$count روز',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'برای امروز تمام شد';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count واژه مرور شد',
      one: '$count واژه مرور شد',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'ده تای دیگر';

  @override
  String get anki_add => 'افزودن به Anki';

  @override
  String get anki_export => 'برون‌بری برای Anki';

  @override
  String get anki_added => 'به Anki اضافه شد';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ارسال $count واژه جدید',
      one: 'ارسال $count واژه جدید',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count واژه به Anki فرستاده شد',
      one: '$count واژه به Anki فرستاده شد',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'در Anki به‌روز شد';

  @override
  String get anki_connect_missing =>
      'برای افزودن کارت، Anki را با افزونه AnkiConnect باز کنید.';

  @override
  String get anki_mobile_missing => 'برای افزودن کارت، AnkiMobile را نصب کنید.';

  @override
  String anki_failed(String error) {
    return 'Anki کارت را نپذیرفت: $error';
  }

  @override
  String get anki_settings => 'کارت‌های Anki';

  @override
  String get anki_button => 'کارت با یک لمس';

  @override
  String get anki_button_info =>
      'دکمه‌ای روی کارت واژه که فوراً آن را به Anki می‌افزاید';

  @override
  String get anki_word_audio => 'تلفظ واژه';

  @override
  String get anki_picture => 'تصویر';

  @override
  String get anki_deck => 'دسته کارت';

  @override
  String get anki_note_type => 'نوع یادداشت';

  @override
  String get anki_front_field => 'فیلد روی کارت';

  @override
  String get anki_back_field => 'فیلد پشت کارت';

  @override
  String get anki_profile => 'نمایه AnkiMobile (اختیاری)';

  @override
  String local_scan_failed(String error) {
    return 'پوشه کتاب‌های شما خوانده نشد: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'کتابخانه شما ذخیره نشد: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count کتاب هنوز در iCloud هستند: فصل‌هایشان با Wi-Fi یا هنگام باز کردن می‌آیند',
      one:
          '$count کتاب هنوز در iCloud است: فصل‌هایش با Wi-Fi یا هنگام باز کردن می‌آیند',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names خوانده نشد: آسیب دیده یا با DRM قفل شده';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names باز نشد: شاید پوشه جابه‌جا شده، یا دسترسی به درایو یا iCloud آن از بین رفته باشد';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names باز نمی‌شود: پوشه دیگر در دسترس نیست. دوباره انتخابش کنید.';
  }

  @override
  String get book_note_hint => 'افزودن یادداشت';

  @override
  String get book_finished => 'به پایان رسیدید';

  @override
  String book_next(String name) {
    return 'بعدی: $name';
  }

  @override
  String get book_theme_auto => 'خودکار';

  @override
  String get book_theme_white => 'سفید';

  @override
  String get book_theme_paper => 'کاغذی';

  @override
  String get book_theme_calm => 'آرام';

  @override
  String get book_theme_focus => 'تمرکز';

  @override
  String get book_theme_quiet => 'بی‌صدا';

  @override
  String get book_theme_night => 'شب';

  @override
  String get book_theme_custom => 'سفارشی';

  @override
  String get book_font => 'قلم';

  @override
  String get book_font_original => 'اصلی';

  @override
  String get book_font_zh => 'قلم کتاب‌های چینی';

  @override
  String book_font_delete_msg(String size) {
    return 'این قلم حذف شود؟ برای استفاده باید دوباره دانلود شود ($size).';
  }

  @override
  String get book_font_failed => 'دانلود قلم ممکن نشد.';

  @override
  String get book_view => 'نما';

  @override
  String get book_view_books => 'نمای کتاب‌ها';

  @override
  String get book_view_web => 'نمای رمان‌های وب';

  @override
  String get book_view_pages => 'صفحه‌ای';

  @override
  String get book_view_scroll => 'پیمایشی';

  @override
  String get book_stop_at_chapter_ends => 'توقف در پایان فصل‌ها';

  @override
  String get book_page_turn => 'ورق‌زدن';

  @override
  String get book_turn_slide => 'لغزش';

  @override
  String get book_turn_curl => 'تاخوردن';

  @override
  String get book_turn_fade => 'محو شدن';

  @override
  String get book_turn_none => 'هیچ';

  @override
  String get book_two_pages => 'دو صفحه کنار هم در نمای پهن';

  @override
  String get book_taps => 'ضربه‌ها';

  @override
  String get book_taps_margins => 'حاشیه‌ها ورق بزنند';

  @override
  String get book_taps_forward => 'دو طرف به جلو';

  @override
  String get book_taps_none => 'فقط کنترل‌ها';

  @override
  String get book_layout => 'چیدمان';

  @override
  String get book_line_spacing => 'فاصله سطرها';

  @override
  String get book_as_book => 'مطابق کتاب';

  @override
  String get book_margins => 'حاشیه‌ها';

  @override
  String get book_line_length => 'طول سطر';

  @override
  String get book_character_spacing => 'فاصله نویسه‌ها';

  @override
  String get book_word_spacing => 'فاصله واژه‌ها';

  @override
  String get book_paragraphs => 'بندها';

  @override
  String get book_paragraphs_indent => 'با تورفتگی';

  @override
  String get book_paragraphs_spaced => 'بافاصله';

  @override
  String get book_justify => 'تراز دوطرفه متن';

  @override
  String get book_hyphenate => 'شکستن واژه‌ها با خط تیره';

  @override
  String get book_bold => 'متن پررنگ';

  @override
  String get book_publisher_styles => 'طراحی کتاب';

  @override
  String get book_horizontal_text => 'متن افقی';

  @override
  String get book_vertical_text => 'نوشتار عمودی';

  @override
  String get book_marks => 'نشانه‌ها';

  @override
  String get book_no_marks =>
      'هنوز چیزی نشانه‌گذاری نشده است. روی نشانک بالا بزنید، یا متنی را برای برجسته‌کردن انتخاب کنید.';

  @override
  String get book_no_notes =>
      'هنوز یادداشتی نیست. برای افزودن، متنی را انتخاب کنید.';

  @override
  String book_note_line(String note) {
    return 'یادداشت: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'صفحهٔ $page از $total';
  }

  @override
  String get book_other_buttons => 'دکمه‌های دیگر';

  @override
  String get book_jump_title => 'رفتن به';

  @override
  String get book_jump_page => 'صفحه';

  @override
  String get book_jump_chapter => 'فصل';

  @override
  String get book_jump_percent => 'درصد';

  @override
  String get book_line_guide => 'راهنمای سطر';

  @override
  String get book_status_line => 'سطر وضعیت';

  @override
  String get book_show_page => 'شماره صفحه';

  @override
  String get book_show_place => 'شماره صفحه یا فصل';

  @override
  String get book_show_pages_left => 'صفحه‌های مانده تا پایان فصل';

  @override
  String get book_show_time_left => 'زمان مانده تا پایان فصل';

  @override
  String get book_show_percent => 'درصد کتاب';

  @override
  String get book_read_aloud => 'بلندخوانی';

  @override
  String get book_nothing_to_read => 'اینجا چیزی برای بلندخوانی نیست';

  @override
  String get book_sleep_timer => 'زمان‌سنج خواب';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes دقیقه';
  }

  @override
  String get book_sleep_chapter_end => 'پایان فصل';

  @override
  String get sleep_episode_end => 'پایان قسمت';

  @override
  String get sleep_timer_paused => 'با زمان‌سنج خواب متوقف شد';

  @override
  String sleep_timer_again(String length) {
    return 'زمان‌سنج خواب دوباره تنظیم شد: $length';
  }

  @override
  String get sleep_time_left => 'زمان باقی‌مانده';

  @override
  String get sleep_set_for => 'تنظیم‌شده';

  @override
  String get sleep_stops_at => 'توقف در';

  @override
  String sleep_stops_at_time(String time) {
    return 'توقف در $time';
  }

  @override
  String get sleep_or_at_end => 'یا توقف در پایانِ';

  @override
  String get sleep_this_chapter => 'این فصل';

  @override
  String get sleep_this_file => 'این فایل';

  @override
  String get sleep_this_episode => 'این قسمت';

  @override
  String get sleep_the_book => 'کتاب';

  @override
  String get sleep_whole_book => 'کل کتاب';

  @override
  String sleep_in(String time) {
    return '$time دیگر';
  }

  @override
  String get tts_back_to_voice => 'بازگشت به متن در حال خواندن';

  @override
  String get tts_voice_automatic => 'خودکار';

  @override
  String get tts_voice_system => 'صدای سیستم';

  @override
  String get book_voice => 'صدا';

  @override
  String get book_voice_premium => 'ممتاز';

  @override
  String get book_voice_enhanced => 'بهبودیافته';

  @override
  String get book_voice_download => 'دریافت صدای بهتر Apple';

  @override
  String get book_voice_download_how =>
      'از Tabiyomi خارج شوید و تنظیمات خود iOS (چرخ‌دنده خاکستری) را باز کنید، سپس دسترسی‌پذیری › خواندن و گفتن › صداها. زبان را انتخاب کنید و صدایی با نشان «بهبودیافته» یا «ممتاز» دانلود کنید. بعد اینجا نشان داده می‌شود.';

  @override
  String get speech_rules => 'قواعد تلفظ';

  @override
  String get speech_rules_empty =>
      'هر قاعده، پیش از آنکه صدایی متن را بخواند، نام، واژه یا خوانشی را با شیوه درست گفتنش جایگزین می‌کند.';

  @override
  String get speech_rule_add => 'افزودن قاعده';

  @override
  String get speech_rule_edit => 'ویرایش قاعده';

  @override
  String get speech_rule_find => 'یافتن';

  @override
  String get speech_rule_replace => 'به‌جایش بگو';

  @override
  String get speech_rule_regex => 'عبارت باقاعده';

  @override
  String get speech_rule_sample => 'جمله نمونه';

  @override
  String get speech_rule_silent => 'خوانده نمی‌شود';

  @override
  String speech_rule_sounds(String text) {
    return 'خوانده می‌شود: $text';
  }

  @override
  String get speech_rule_deleted => 'قاعده حذف شد';

  @override
  String get removed_from_library => 'از کتابخانه حذف شد';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان از کتابخانه حذف شد',
      one: '$count عنوان از کتابخانه حذف شد',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'از کتابخانه حذف شد، فایل‌های واردشده هم';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان خوانده‌شده علامت خورد',
      one: '$count عنوان خوانده‌شده علامت خورد',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان خوانده‌نشده علامت خورد',
      one: '$count عنوان خوانده‌نشده علامت خورد',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'هنوز چیزی در این دسته نیست';

  @override
  String get empty_category_hint =>
      'عنوانی را در کتابخانه نگه دارید تا انتخاب شود، سپس دسته‌هایش را تنظیم کنید.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      one: '$titles عنوان',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters فصل جدید در $_temp0',
      one: '$chapters فصل جدید',
      zero: 'فصل جدیدی نیست',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      one: '$titles عنوان',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters قسمت جدید در $_temp0',
      one: '$chapters قسمت جدید',
      zero: 'قسمت جدیدی نیست',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان طبق تنظیمات به‌روزرسانی رد شدند',
      one: '$count عنوان طبق تنظیمات به‌روزرسانی رد شد',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'خطاهای به‌روزرسانی پاک شدند';

  @override
  String get scale_type_fill_screen => 'پرکردن صفحه';

  @override
  String get scale_type_shrink => 'فقط کوچک‌کردن';

  @override
  String get danmaku_outline_thin => 'نازک';

  @override
  String get danmaku_outline_thick => 'ضخیم';

  @override
  String get danmaku_no_outline => 'بدون خط دور';

  @override
  String get player_finding_video => 'در حال یافتن ویدیو';

  @override
  String get player_other_servers => 'سرور دیگری را امتحان کنید';

  @override
  String get player_release_to_cancel => 'برای لغو رها کنید';

  @override
  String get player_video_failed => 'این ویدیو بارگیری نشد';

  @override
  String player_video_failed_from(String source) {
    return 'ویدیوی $source بارگیری نشد';
  }

  @override
  String get danmaku_no_limit => 'بدون محدودیت';

  @override
  String get danmaku_white => 'همه سفید';

  @override
  String get reload_chapter => 'بارگیری دوباره فصل';

  @override
  String get downloads_disk_full =>
      'فضای ذخیره‌سازی کافی نیست. دانلودها متوقف شدند.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل در صف. دانلودها متوقف‌اند.',
      one: '$count فصل در صف. دانلودها متوقف‌اند.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قسمت در صف. دانلودها متوقف‌اند.',
      one: '$count قسمت در صف. دانلودها متوقف‌اند.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'آخرین پشتیبان';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels رمان',
      one: '$novels رمان',
    );
    return 'اکنون در کتابخانه شما: $manga مانگا، $anime انیمه، $_temp0.';
  }

  @override
  String get device_sync_leave_message =>
      'هیچ چیزی نه اینجا و نه آنجا حذف نمی‌شود. آنچه در این مدت اینجا حذف کنید، اگر این دستگاه دوباره بپیوندد برمی‌گردد.';

  @override
  String get sync_between_devices => 'بین دستگاه‌های شما';

  @override
  String get sync_through_storage => 'از راه فضای ذخیره‌سازی خودتان';

  @override
  String get sync_pair_with => 'جفت شدن با دستگاه یا سرور';

  @override
  String get sync_pair_with_summary => 'کدش را اسکن کنید یا پیوندش را بچسبانید';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'رایانه',
      'other': 'دستگاه',
    });
    return 'اجازه جفت شدن دیگران با این $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'تا وقتی برنامه باز است کتابخانه را نگه می‌دارد';

  @override
  String get webdav_summary => 'Nextcloud، یک NAS یا سرور خودتان';

  @override
  String get webdav_address => 'نشانی';

  @override
  String get webdav_address_invalid => 'این نشانی نیست';

  @override
  String get webdav_change => 'تغییر نشانی';

  @override
  String get webdav_connect => 'اتصال';

  @override
  String sync_with_name(String name) {
    return 'با $name';
  }

  @override
  String get sync_other_way => 'همگام‌سازی به روشی دیگر';

  @override
  String get sync_stop_storage_message =>
      'چیزی پاک نمی‌شود، نه اینجا و نه در فضای ذخیره‌سازی.';

  @override
  String get storage_away => 'فضای ذخیره‌سازی در دسترس نیست';

  @override
  String get storage_away_help => 'اتصال و نشانی را بررسی کنید.';

  @override
  String get storage_certificate => 'این دستگاه به گواهی آن اعتماد ندارد.';

  @override
  String get storage_sign_in => 'نام یا گذرواژه نادرست است.';

  @override
  String get storage_forbidden => 'این حساب نمی‌تواند آنجا پرونده نگه دارد.';

  @override
  String get storage_not_found => 'در این نشانی چیزی نیست.';

  @override
  String get storage_not_webdav => 'این نشانی مانند WebDAV پاسخ نمی‌دهد.';

  @override
  String get storage_conflict =>
      'فضای ذخیره‌سازی نتوانست پرونده را آنجا بگذارد. نشانی را بررسی کنید.';

  @override
  String get storage_locked =>
      'پرونده‌ای در فضای ذخیره‌سازی قفل است. بعدا دوباره امتحان کنید.';

  @override
  String get storage_full => 'فضای ذخیره‌سازی پر است.';

  @override
  String get storage_other => 'فضای ذخیره‌سازی با خطا پاسخ داد.';

  @override
  String storage_file_damaged(String device) {
    return 'پرونده‌ای از $device در فضای ذخیره‌سازی آسیب دیده و کنار گذاشته شد.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device نسخه تازه‌تری از Tabiyomi دارد. برای دریافت آنچه می‌فرستد این دستگاه را به‌روز کنید.';
  }

  @override
  String get storage_device_unnamed => 'دستگاهی دیگر';

  @override
  String get storage_devices_none => 'هنوز هیچ دستگاهی اینجا همگام نشده است';

  @override
  String get storage_forget_message =>
      'پرونده‌هایش از فضای ذخیره‌سازی پاک می‌شود. آنچه همگام کرده روی دستگاه‌هایتان می‌ماند.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'رایانه',
      'other': 'دستگاه',
    });
    return 'دستگاه‌های دیگر شما کتابخانه این $_temp0 را می‌گیرند';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'رایانه',
      'other': 'دستگاه',
    });
    return 'این $_temp0 همه‌چیز را از دستگاه‌های دیگرتان می‌گیرد';
  }

  @override
  String get sync_upload_storage_info =>
      'داده‌های این دستگاه روی آنچه دستگاه‌های دیگر هم دارند نوشته می‌شود. آنجا چیزی پاک نمی‌شود.';

  @override
  String get sync_download_storage_info =>
      'همه چیز را از فضای ذخیره‌سازی می‌آورد. روی این دستگاه چیزی پاک نمی‌شود.';

  @override
  String get storage_forget_unnamed => 'دستگاه دیگر پاک شود؟';

  @override
  String get download_video_quality => 'کیفیت ویدیو';

  @override
  String get download_video_quality_subtitle =>
      'وقتی منبع چند ویدیو دارد، دانلود قسمت کدام را بردارد.';

  @override
  String get download_video_first => 'اولین مورد منبع';

  @override
  String get download_video_best => 'بهترین';

  @override
  String get download_video_smallest => 'کم‌حجم‌ترین';

  @override
  String get keep_screen_on_while_downloading => 'روشن ماندن صفحه هنگام دانلود';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'از iOS 26، دانلودهایی که خودتان شروع می‌کنید با صفحه قفل هم ادامه می‌یابند؛ بقیه کمی بعد متوقف می‌شوند';

  @override
  String get default_category => 'دسته پیش‌فرض';

  @override
  String get default_category_description =>
      'جایی که عنوان هنگام افزودن به کتابخانه می‌رود';

  @override
  String get default_category_ask => 'همیشه بپرس';

  @override
  String get default_category_none => 'بدون دسته';

  @override
  String added_to_category(String name) {
    return 'به $name اضافه شد';
  }

  @override
  String get change => 'تغییر';

  @override
  String get mark_all_as_read => 'علامت‌گذاری همه به‌عنوان خوانده‌شده';

  @override
  String get marked_as_read => 'خوانده‌شده علامت خورد';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'مانگاهای',
      'anime': 'انیمه‌های',
      'other': 'مانگاها و انیمه‌های',
    });
    return 'این پشتیبان را با کتابخانه ادغام کنید، یا $_temp0 خود را با آن جایگزین کنید.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'مانگاهای',
      'anime': 'انیمه‌های',
      'other': 'مانگاها و انیمه‌های',
    });
    return '$_temp0 شما را حذف و موارد این پشتیبان را جایشان می‌گذارد. بقیه دست‌نخورده می‌ماند.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'مانگاهای',
      'anime': 'انیمه‌های',
      'other': 'مانگاها و انیمه‌های',
    });
    return 'آماده جایگزینی $_temp0 شما';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'مانگاهای',
      'anime': 'انیمه‌های',
      'other': 'مانگاها و انیمه‌های',
    });
    return 'این کار $_temp0 شما ($currentCount مجموعه) را حذف و با $backupCount مجموعه این پشتیبان جایگزین می‌کند. بقیه، از جمله کتاب‌های محلی، دست‌نخورده می‌ماند. فقط با «بازگشت به عقب» می‌توان آن را برگرداند.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'مانگاهای',
      'anime': 'انیمه‌های',
      'other': 'مانگاها و انیمه‌های',
    });
    return '$_temp0 شما با $count مجموعه از پشتیبان جایگزین شد.';
  }

  @override
  String get skip_intro_length => 'مقدار رد کردن';

  @override
  String get danmaku_delay => 'تأخیر نظرها';

  @override
  String get danmaku_delay_hint =>
      'برای نظرهایی که زودتر (+) یا دیرتر (-) می‌آیند. برای این مجموعه ذخیره می‌شود.';

  @override
  String get fullscreen_phone_info =>
      'ساعت و باتری را هنگام خواندن پنهان می‌کند.';

  @override
  String get restore_kotatsu_warning =>
      'مانگاها و دسته‌هایشان با موارد پشتیبان جایگزین می‌شوند. انیمه، رمان و کتاب‌های محلی می‌مانند. فصل‌ها و پیشرفت خواندن منتقل نمی‌شوند.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع نصب نشده است: $names',
      one: '$count منبع نصب نشده است: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'پرسش از هوش مصنوعی';

  @override
  String get ask_grammar => 'دستور زبان';

  @override
  String get ask_simpler => 'ساده‌تر';

  @override
  String get ask_background => 'پیشینه';

  @override
  String get ask_field_hint => 'پرسش خودتان را بپرسید';

  @override
  String get ask_send => 'ارسال';

  @override
  String get ask_stop => 'توقف';

  @override
  String get ask_thinking => 'در حال فکر کردن…';

  @override
  String ask_asking(String service) {
    return 'در حال پرسیدن از $service…';
  }

  @override
  String get ask_this_iphone => 'این iPhone';

  @override
  String get ask_my_computer => 'رایانه من';

  @override
  String get ask_other_address => 'نشانی دیگر';

  @override
  String ask_stood_in(String problem) {
    return '$problem به‌جای آن، این iPhone پاسخ داد.';
  }

  @override
  String get ask_settings => 'تنظیمات پرسش از هوش مصنوعی';

  @override
  String ask_fail_no_key(String service) {
    return '$service هنوز کلیدی ندارد.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service به نشانی و مدل نیاز دارد.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service کلید را نپذیرفت.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'اعتبار حساب $service تمام شده است.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service به حد مجاز خود رسیده است.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count توکن در دقیقه',
      'tokens_day': '$count توکن در روز',
      'requests_day': '$count درخواست در روز',
      'other': '$count درخواست در دقیقه',
    });
    return '$service به این مدل $_temp0 اجازه می‌دهد.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds ثانیهٔ دیگر خودبه‌خود ادامه می‌یابد.';
  }

  @override
  String ask_limit_try_in(String time) {
    return '$time دیگر دوباره امتحان کنید.';
  }

  @override
  String get ask_limit_try_later => 'بعداً دوباره امتحان کنید.';

  @override
  String get ask_other_model => 'مدل دیگر';

  @override
  String get ask_other_translator => 'مترجم دیگر';

  @override
  String ask_fail_network(String service) {
    return 'دسترسی به $service ممکن نیست. اتصال را بررسی کنید.';
  }

  @override
  String ask_fail_timeout(String service) {
    return 'پاسخ $service بیش از حد طول کشید.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service این پرسش را مسدود کرد.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service نمی‌تواند با $model پاسخ دهد. مدل دیگری انتخاب کنید.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model به حساب پولی $service نیاز دارد. مدل دیگری انتخاب کنید.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'کلید $service شما اجازهٔ استفاده از $model را ندارد. مدل دیگری انتخاب کنید.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'این برای $service بیش از حد طولانی است. بخش کوتاه‌تری انتخاب کنید.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service خودش مشکل دارد. بعداً تلاش کنید.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service پاسخی نفرستاد.';
  }

  @override
  String get ask_fail_cut => 'پاسخ در سقف طولش قطع شد.';

  @override
  String get ask_stopped => 'متوقف شد.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service نتوانست پاسخ دهد: $detail';
  }

  @override
  String get ask_device_off =>
      'برای استفاده از مدل iPhone، Apple Intelligence را در تنظیمات آن روشن کنید.';

  @override
  String get ask_device_downloading => 'iPhone هنوز در حال دانلود مدلش است.';

  @override
  String get ask_device_ineligible =>
      'این iPhone نمی‌تواند مدل Apple را اجرا کند.';

  @override
  String get ask_device_old => 'مدل Apple به iOS 26 نیاز دارد.';

  @override
  String get ask_device_language => 'مدل این iPhone به این زبان صحبت نمی‌کند.';

  @override
  String get ask_device_about => 'رایگان و آفلاین؛ چیزی از iPhone خارج نمی‌شود';

  @override
  String get ask_keyless_note => 'رایگان بدون کلید: دو پرسش در دقیقه.';

  @override
  String ask_sent(String service) {
    return '$service متن انتخابی، جمله و بند آن، عنوان و نویسنده کتاب و پرسش‌هایتان را دریافت می‌کند.';
  }

  @override
  String get ask_sent_device => 'همه چیز روی این iPhone می‌ماند.';

  @override
  String get ask_sent_gemini =>
      'Google متن انتخابی، جمله و بند آن، عنوان و نویسنده کتاب و پرسش‌هایتان را دریافت می‌کند و ممکن است آنچه با کلیدهای رایگان فرستاده می‌شود را برای بهبود محصولاتش به کار برد.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter متن انتخابی، جمله و بند آن، عنوان و نویسنده کتاب و پرسش‌هایتان را به شرکتی که مدل را اجرا می‌کند می‌دهد.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud متن انتخابی، جمله و بند آن، عنوان و نویسنده کتاب و پرسش‌هایتان را دریافت می‌کند. می‌گوید هیچ‌کدام را ذخیره نمی‌کند.';

  @override
  String get ask_sent_own =>
      'متن انتخابی، جمله و بند آن، عنوان و نویسنده کتاب و پرسش‌هایتان به نشانی‌ای که نوشته‌اید فرستاده می‌شود.';

  @override
  String get ask_none => 'چیزی تنظیم نشده';

  @override
  String get ask_group_paid => 'پولی';

  @override
  String get ask_group_own => 'مال خودتان';

  @override
  String get ask_key_optional => 'کلید (اگر بخواهد)';

  @override
  String get ask_get_key => 'دریافت کلید';

  @override
  String get ask_choose_model => 'انتخاب از فهرست سرویس';

  @override
  String get ask_no_models => 'مدلی در فهرست نیست.';

  @override
  String get ask_models_works => 'کار می‌کنند';

  @override
  String get ask_models_untried => 'هنوز بررسی نشده';

  @override
  String get ask_models_fail => 'کار نمی‌کند';

  @override
  String get ask_models_check => 'بررسی';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بررسی همهٔ $count مدل',
      one: 'بررسی',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'در حال بررسی، $done از $total';
  }

  @override
  String get ask_models_patience => 'مهلت هر پاسخ';

  @override
  String get ask_models_patience_about =>
      'مدل‌های کندتر زیر «کار نمی‌کند» می‌روند.';

  @override
  String get ask_models_check_about => 'بررسی از هر مدل یک پرسش کوتاه می‌پرسد.';

  @override
  String get ask_model_credit => 'به اعتبار نیاز دارد';

  @override
  String get ask_model_access => 'برای کلید شما باز نیست';

  @override
  String get ask_model_unfit => 'به پرسش‌ها پاسخ نمی‌دهد';

  @override
  String get ask_model_free => 'رایگان';

  @override
  String ask_model_slow(int seconds) {
    return 'بیش از $seconds ثانیه طول کشید';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds ثانیه';
  }

  @override
  String ask_model_over(int seconds) {
    return 'بیش از $seconds ثانیه';
  }

  @override
  String ask_model_score(int score) {
    return '$score از 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score از 100';
  }

  @override
  String get ask_sort_both => 'بهترین';

  @override
  String get ask_sort_fast => 'سریع‌ترین';

  @override
  String get ask_sort_smart => 'باهوش‌ترین';

  @override
  String get ask_scores_from =>
      'باهوش‌ترین: از هر ۱۰۰ مدل، چند مدل را در رأی‌گیری ناشناس Arena شکست می‌دهد. ≈ از روی سن و قیمت برآورد شده.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model $seconds ثانیه است که فکر می‌کند.';
  }

  @override
  String get ask_testing => 'در حال آزمایش…';

  @override
  String get ask_answer_in => 'زبان پاسخ';

  @override
  String get ask_save_note => 'ذخیره به‌عنوان یادداشت واژه';

  @override
  String get ask_note_saved => 'در یادداشت واژه ذخیره شد';

  @override
  String book_lookup_all_senses(int count) {
    return 'نمایش هر $count معنی';
  }

  @override
  String get book_lookup_examples => 'مثال‌ها';

  @override
  String get book_lookup_has_none => 'مدخلی ندارد';

  @override
  String get book_lookup_no_reply => 'بی‌پاسخ';

  @override
  String get book_lookup_arrange => 'چیدمان واژه‌نامه‌ها…';

  @override
  String get book_lookup_wants_key => 'کلید می‌خواهد';

  @override
  String get book_lookup_keys_languages => 'کلیدها و زبان‌ها…';

  @override
  String get ask_meaning => 'معنی در اینجا';

  @override
  String get ask_examples => 'مثال‌ها';

  @override
  String ask_about(String text) {
    return 'دربارهٔ «$text» بپرسید';
  }

  @override
  String get ask_again => 'دوباره بپرس';

  @override
  String get ask_listen => 'گوش دادن';

  @override
  String get ask_device_stand_in =>
      'وقتی سرویس پاسخ نمی‌دهد از این iPhone استفاده شود';

  @override
  String get ask_who => 'چه کسی پاسخ دهد؟';

  @override
  String get ask_own_key => 'با کلید خودتان';

  @override
  String get ask_own_key_about =>
      'Gemini و Groq رایگان‌اند، یا ChatGPT، Claude، DeepSeek…';

  @override
  String get ask_add_or_change => 'افزودن یا تغییر…';

  @override
  String get ask_who_answers => 'پاسخ‌دهنده';

  @override
  String get ask_ready => 'آماده';

  @override
  String get ask_not_ready => 'کلید می‌خواهد';

  @override
  String get ask_add_service => 'افزودن سرویس';

  @override
  String get ask_add_service_about => 'رایگان‌ها، پولی‌ها، رایانه خودتان';

  @override
  String get ask_answers => 'پاسخ‌ها';

  @override
  String get ask_language => 'زبان';

  @override
  String get ask_language_app => 'برنامه';

  @override
  String get ask_language_book => 'کتاب';

  @override
  String get ask_length => 'طول';

  @override
  String get ask_length_short => 'کوتاه';

  @override
  String get ask_length_long => 'بلندتر';

  @override
  String get ask_at_once => 'پرسیدن فوری معنی';

  @override
  String get ask_at_once_about => 'همین که «پرسش از هوش مصنوعی» باز شود';

  @override
  String get ask_questions_on_card => 'پرسش‌های روی کارت';

  @override
  String get ask_own_question => 'پرسش خودتان';

  @override
  String get ask_own_question_hint => 'ریشهٔ این واژه چیست؟';

  @override
  String ask_use_service(String service) {
    return 'استفاده از $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'حذف $service';
  }

  @override
  String get ask_suggested => 'پیشنهادی';

  @override
  String ask_works(String service, String seconds) {
    return 'کار می‌کند. $service در $seconds ثانیه پاسخ داد.';
  }

  @override
  String get ask_get_free_key => 'دریافت کلید رایگان';

  @override
  String get ask_with_free_key => 'با کلید رایگان';

  @override
  String get ask_no_key_about => 'بدون کلید، ۲ پرسش در دقیقه';

  @override
  String get ask_group_free_all => 'رایگان';

  @override
  String get ask_translator_needs => 'برای ترجمه، سرویسی انتخاب کنید';

  @override
  String ask_removed(String service) {
    return '$service حذف شد';
  }

  @override
  String get manga_reader => 'خواننده مانگا';

  @override
  String get downloads_and_storage => 'دانلودها و فضای ذخیره‌سازی';

  @override
  String get backup_and_sync => 'پشتیبان‌گیری و همگام‌سازی';

  @override
  String get group_files_sources => 'فایل‌ها و منابع';

  @override
  String get settings_tab_backup => 'پشتیبان';

  @override
  String get settings_tab_pages => 'صفحه‌ها';

  @override
  String get settings_tab_controls => 'کنترل‌ها';

  @override
  String get settings_tab_page => 'صفحه';

  @override
  String get settings_tab_controls_screen => 'کنترل‌ها و نمایشگر';

  @override
  String get settings_library_summary => 'به‌روزرسانی‌ها، دسته‌ها';

  @override
  String get settings_backup_summary => 'پشتیبان‌ها، همگام‌سازی دستگاه‌ها';

  @override
  String get settings_voice_per_language => 'برای هر زبان انتخاب می‌شود';

  @override
  String settings_needs_on(String name) {
    return 'وقتی «$name» روشن است نمایش داده می‌شود';
  }

  @override
  String settings_needs_off(String name) {
    return 'وقتی «$name» خاموش است نمایش داده می‌شود';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'وقتی «$name» روی «$value» است نمایش داده می‌شود';
  }

  @override
  String get settings_needs_dark => 'در تم تیره نمایش داده می‌شود';

  @override
  String get settings_needs_categories => 'وقتی دسته‌ای باشد نمایش داده می‌شود';

  @override
  String get discard_changes => 'از تغییرات صرف‌نظر شود؟';

  @override
  String get discard => 'صرف‌نظر';

  @override
  String get settings_needs_change =>
      'پس از تغییری در کتابخانه که قابل برگشت است نمایش داده می‌شود';

  @override
  String get flash_frequency => 'تناوب چشمک';

  @override
  String get flash_length => 'مدت چشمک';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'هر $n صفحه',
      one: 'هر $n صفحه',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n میلی‌ثانیه';
  }

  @override
  String get video_decoding => 'رمزگشایی ویدیو';

  @override
  String get group_scripts => 'اسکریپت‌ها';

  @override
  String get subtitle_appearance => 'ظاهر زیرنویس';

  @override
  String chapter_numbered(int number) {
    return 'فصل $number';
  }

  @override
  String get add_files => 'افزودن فایل';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فایل',
      one: '$n فایل',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time باقی‌مانده';
  }

  @override
  String get downloads_by_title_info =>
      'ببینید هر عنوان چقدر جا گرفته و فصل‌ها یا قسمت‌ها را حذف کنید';

  @override
  String get free_space => 'خالی کردن فضا';

  @override
  String get delete_read_downloads => 'حذف خوانده‌ها و دیده‌ها';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دانلود',
      one: '$count دانلود',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دانلود حذف شد',
      one: '$count دانلود حذف شد',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'بزرگ‌ترین اول';

  @override
  String page_of(int page, int total) {
    return 'صفحه $page از $total';
  }

  @override
  String get unfinished => 'ناتمام';

  @override
  String get source_check_title => 'بررسی منابع من';

  @override
  String get source_check_subtitle => 'صفحه اول هر منبع نصب‌شده درخواست می‌شود';

  @override
  String get source_check_start => 'بررسی دوباره';

  @override
  String get source_check_stop => 'توقف';

  @override
  String source_check_progress(int done, int total) {
    return 'در حال بررسی: $done از $total پاسخ دادند';
  }

  @override
  String source_check_last(String when) {
    return 'آخرین بررسی: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع نیاز به رسیدگی دارند',
      one: '$count منبع نیاز به رسیدگی دارد',
      zero: 'همه منابعی که پاسخ دادند کار می‌کنند',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'در انتظار';

  @override
  String get source_check_asking => 'در حال بررسی';

  @override
  String get source_check_unchecked => 'بررسی نشده';

  @override
  String get source_check_works => 'کار می‌کند';

  @override
  String source_check_slow(int seconds) {
    return 'کار می‌کند، اما کند ($seconds ثانیه)';
  }

  @override
  String get source_problem_empty => 'بدون هیچ عنوانی پاسخ داد';

  @override
  String get source_problem_browser => 'نیاز به تأیید در مرورگر دارد';

  @override
  String get source_problem_refused => 'سایت درخواست را رد کرد';

  @override
  String get source_problem_busy => 'درخواست‌ها زیاد بود: کمی صبر کنید';

  @override
  String get source_problem_page_missing =>
      'صفحه پیدا نشد: شاید سایت جابه‌جا شده';

  @override
  String get source_problem_site_not_found => 'نشانی سایت پیدا نشد';

  @override
  String get source_problem_no_connection => 'اتصال برقرار نشد';

  @override
  String get source_problem_site_down => 'سایت مشکل دارد';

  @override
  String get source_problem_timed_out => 'به‌موقع پاسخ نداد';

  @override
  String get source_problem_extension => 'خطا در افزونه';

  @override
  String get source_check_open_web => 'باز کردن در نمای وب';

  @override
  String get source_check_hide => 'پنهان‌کردن منبع';

  @override
  String source_hidden(String name) {
    return '$name پنهان شد. فیلتر «مرور» دوباره نشانش می‌دهد.';
  }

  @override
  String get sourceless_title => 'عنوان‌های بدون منبع';

  @override
  String get sourceless_none => 'همه عنوان‌های کتابخانه منبع خود را دارند';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      one: '$count عنوان',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'نصبش کن';

  @override
  String get sourceless_installing => 'در حال نصب';

  @override
  String get missing_sources_title => 'کتابخانه شما برگشت';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مانگا',
      one: '$count مانگا',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count انیمه',
      one: '$count انیمه',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رمان',
      one: '$count رمان',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'برای باز شدن به $count منبع نیاز دارند:',
      one: 'برای باز شدن به $count منبع نیاز دارند:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نصب $count منبع',
      one: 'نصب $count منبع',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'در حال نصب $index از $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع نصب شد',
      one: '$count منبع نصب شد',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'نصب $name';
  }

  @override
  String extension_installed(String name) {
    return '$name نصب شد';
  }

  @override
  String get open => 'باز کردن';

  @override
  String get later => 'بعداً';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count عنوان منبعی دارند که هیچ‌کدام از مخزن‌های شما ارائه نمی‌دهد. در «عنوان‌های بدون منبع» هستند.',
      one:
          '$count عنوان منبعی دارد که هیچ‌کدام از مخزن‌های شما ارائه نمی‌دهد. در «عنوان‌های بدون منبع» است.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first و $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first، $second و $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count عنوان به منابع خود نیاز دارند. مخزن‌هایی را که از آن‌ها می‌آیند اضافه کنید.',
      one:
          '$count عنوان به منبع خود نیاز دارد. مخزنی را که از آن می‌آید اضافه کنید.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع موجود نیست.',
      one: '$count منبع موجود نیست.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان هنوز باز نمی‌شوند.',
      one: '$count عنوان هنوز باز نمی‌شود.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'جستجو در همه منابع';

  @override
  String get discover => 'کاوش';

  @override
  String get filter_languages => 'فیلتر زبان‌ها';

  @override
  String get own_files => 'فایل‌های خودتان';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'رایانه',
      'other': 'دستگاه',
    });
    return 'روی این $_temp0';
  }

  @override
  String get shelf_this_season => 'این فصل پخش';

  @override
  String get source_advice_browser =>
      'آن را در نمای وب باز کنید، تأیید را بگذرانید و دوباره تلاش کنید.';

  @override
  String site_check_title(String site) {
    return '$site می‌خواهد بداند که انسان هستید';
  }

  @override
  String get site_check_advice =>
      'یک بار تأیید آن را بگذرانید، سپس این صفحه خودش بارگیری می‌شود.';

  @override
  String get site_check_open => 'باز کردن تأیید';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان منتظر آن است',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'آن را در نمای وب باز کنید: شاید تأیید یا ورود بخواهد.';

  @override
  String get source_advice_busy => 'چند دقیقه صبر کنید و دوباره تلاش کنید.';

  @override
  String get source_advice_page_missing =>
      'نشانی منبع را در تنظیماتش بررسی کنید، یا افزونه را به‌روز کنید.';

  @override
  String get source_advice_site_not_found =>
      'اتصال خود و نشانی منبع را در تنظیماتش بررسی کنید.';

  @override
  String get source_advice_no_connection =>
      'اتصال خود را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get source_advice_site_down => 'بعداً تلاش کنید.';

  @override
  String get source_advice_timed_out =>
      'دوباره تلاش کنید، یا در نمای وب باز کنید تا ببینید سایت برقرار است یا نه.';

  @override
  String get source_advice_extension => 'دنبال به‌روزرسانی افزونه بگردید.';

  @override
  String source_scrambles_pages(String name) {
    return '$name تصاویر صفحه‌هایش را به‌هم می‌ریزد و به مرحله‌ای نیاز دارد که این برنامه اجرا نمی‌کند';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'دادهٔ تصویر',
      'zip': 'فایلی درون ZIP',
      'other': 'متن',
    });
    return '$name صفحه‌هایی برمی‌گرداند که این برنامه هنوز نمی‌تواند نشان دهد ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'سرور افزونه با HTTP $status پاسخ داد';
  }

  @override
  String extension_server_silent(int status) {
    return 'سرور افزونه چیزی نفرستاد (HTTP $status). در تنظیمات > مرور > سرور افزونه بررسی کنید که در حال اجرا باشد.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'پاسخ سرور افزونه خوانده نشد (HTTP $status)';
  }

  @override
  String get episode_details => 'جزئیات قسمت';

  @override
  String get web_episode_info => 'عنوان و تصویر قسمت‌ها از وب';

  @override
  String get web_episode_info_info =>
      'همچنین روزهای انتشار، نشان فیلر و امتیازها. نام اثر را به AniList و AniZip، و نام چینی را به Bangumi می‌فرستد.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'قسمت $number $day، $time پخش می‌شود';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'قسمت $number امروز $time پخش می‌شود';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'قسمت $number فردا $time پخش می‌شود';
  }

  @override
  String chapter_expected(String day) {
    return 'فصل جدید حدود $day انتظار می‌رود';
  }

  @override
  String get chapter_expected_today => 'فصل جدید امروز انتظار می‌رود';

  @override
  String get chapter_expected_tomorrow => 'فصل جدید فردا انتظار می‌رود';

  @override
  String next_release(String day) {
    return 'انتشار بعدی: $day';
  }

  @override
  String get next_release_today => 'انتشار بعدی: امروز';

  @override
  String get next_release_tomorrow => 'انتشار بعدی: فردا';

  @override
  String episode_expected(String day) {
    return 'انتظار می‌رود قسمت تازه حوالی $day منتشر شود';
  }

  @override
  String get episode_expected_today =>
      'انتظار می‌رود قسمت تازه امروز منتشر شود';

  @override
  String get episode_expected_tomorrow =>
      'انتظار می‌رود قسمت تازه فردا منتشر شود';

  @override
  String get blur_unwatched_pictures => 'تار کردن تصویر قسمت‌های دیده‌نشده';

  @override
  String get blur_unwatched_pictures_info => 'قسمت بعدی واضح می‌ماند';

  @override
  String get stall_title => 'بارگیری طول کشیده است';

  @override
  String get no_internet => 'اینترنت نیست';

  @override
  String get lock_stream_ended => 'پخش قطع شد';

  @override
  String get lock_file_gone => 'پرونده دیگر وجود ندارد';

  @override
  String get lock_sound_taken => 'برنامه دیگری صدا را گرفت';

  @override
  String try_server(String server) {
    return 'امتحان $server';
  }

  @override
  String get keep_waiting => 'منتظر می‌مانم';

  @override
  String get load_again => 'بارگیری دوباره';

  @override
  String get reader_translate_page => 'ترجمهٔ صفحه';

  @override
  String get reader_show_original => 'نمایش متن اصلی';

  @override
  String get reader_translating => 'در حال ترجمه…';

  @override
  String get reader_reading_page => 'در حال خواندن صفحه';

  @override
  String reader_words_unread(String name) {
    return '$name نتوانست صفحه را بخواند.';
  }

  @override
  String get reader_load_page_again => 'بارگیری دوبارهٔ این صفحه';

  @override
  String get reader_load_again_failed => 'بارگیری دوبارهٔ این صفحه ممکن نشد.';

  @override
  String get reader_go_to_page => 'رفتن به صفحه';

  @override
  String get torrent_waiting => 'در انتظار تورنت';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n همتا',
      one: '$n همتا',
      zero: 'هنوز همتایی نیست',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% دانلود شده';
  }

  @override
  String get torrent_no_peers => 'هیچ همتایی برای این تورنت پاسخ نداد';

  @override
  String get scrub_pictures => 'تصویر هنگام جابه‌جایی نوار';

  @override
  String get scrub_pictures_info =>
      'فریمی را که روی خط زمان به آن می‌کشید نشان می‌دهد؛ کمی بیشتر از پخش آنلاین بارگیری می‌کند';

  @override
  String get skip_stream_ads => 'رد کردن تبلیغات در پخش';

  @override
  String get skip_stream_ads_info =>
      'تبلیغات جاسازی‌شده در ویدیو را هنگام پخش و دانلود حذف می‌کند';

  @override
  String subtitle_key_refused(String source) {
    return '$source: کلید رد شد';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: به سقف رسید';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: پاسخی نیامد';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: اتصال برقرار نشد';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: درخواست رد شد';
  }

  @override
  String get subtitle_broken => 'باز نشد';

  @override
  String get subtitle_fragment => 'فقط چند خط';

  @override
  String get subtitle_other_language => 'به زبانی دیگر';

  @override
  String subtitle_loaded(String source) {
    return 'زیرنویس بارگیری شد: $source';
  }

  @override
  String get cast => 'پخش روی تلویزیون';

  @override
  String get cast_searching => 'در حال جستجوی تلویزیون‌ها…';

  @override
  String get cast_none_found =>
      'Chromecast یا Google TV پیدا نشد. تلویزیون باید در همان شبکه Wi-Fi باشد.';

  @override
  String get cast_local_network =>
      'Tabiyomi همچنین لازم دارد «شبکه محلی» در «تنظیمات» روشن باشد.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'یک Apple TV یا تلویزیون AirPlay انتخاب کنید';

  @override
  String cast_airplay_play(String device) {
    return 'پخش ویدیو روی $device';
  }

  @override
  String cast_connecting(String device) {
    return 'در حال اتصال به $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'در حال اتصال دوباره به $device…';
  }

  @override
  String cast_loading(String device) {
    return 'در حال بارگیری روی $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'در حال پخش روی $device';
  }

  @override
  String get cast_stop => 'توقف پخش روی تلویزیون';

  @override
  String get cast_volume => 'صدای تلویزیون';

  @override
  String get cast_torrent => 'تورنت روی تلویزیون پخش نمی‌شود.';

  @override
  String get cast_separate_audio =>
      'این صدا فایل جداگانه‌ای است که تلویزیون نمی‌تواند همراه ویدیو پخش کند. برای پخش، صدای خود ویدیو را انتخاب کنید.';

  @override
  String cast_format(String device, String format) {
    return '$device نمی‌تواند ویدیوی $format پخش کند.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device نمی‌تواند صدای $format پخش کند.';
  }

  @override
  String cast_unreachable(String device) {
    return 'اتصال به $device برقرار نشد';
  }

  @override
  String cast_unplayable(String device) {
    return '$device نتوانست این ویدیو را پخش کند';
  }

  @override
  String cast_lost(String device) {
    return 'اتصال به $device قطع شد. شاید هنوز در حال پخش باشد.';
  }

  @override
  String cast_ended(String device) {
    return 'پخش روی $device پایان یافت';
  }

  @override
  String cast_sound_only(String device) {
    return '$device فقط صدا پخش می‌کند';
  }

  @override
  String get cast_no_network => 'برای پخش روی تلویزیون به شبکه Wi-Fi وصل شوید';

  @override
  String get backup_copy_to_sync =>
      'رونوشت پشتیبان‌های خودکار روی رایانه همگام‌سازی';

  @override
  String get backup_copy_never => 'هنوز پشتیبانی رونوشت نشده';

  @override
  String backup_copy_last(String when, String size) {
    return 'آخرین رونوشت: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'آخرین پشتیبان برای رایانه همگام‌سازی بیش از حد بزرگ بود (سقف $size)';
  }

  @override
  String get backup_copy_update_host =>
      'برای نگه‌داشتن پشتیبان‌ها، رایانه همگام‌سازی را به‌روز کنید';

  @override
  String get backup_copy_needs_auto => 'پشتیبان‌گیری خودکار خاموش است';

  @override
  String get settings_needs_sync_computer =>
      'وقتی با رایانه همگام‌سازی جفت شده نمایش داده می‌شود';

  @override
  String get settings_needs_paired =>
      'پس از جفت شدن این دستگاه نمایش داده می‌شود';

  @override
  String get sync_backups_title => 'روی رایانه همگام‌سازی';

  @override
  String get sync_backups_loading => 'در حال جستجوی پشتیبان‌ها…';

  @override
  String get sync_backups_none => 'هنوز پشتیبانی آنجا نیست';

  @override
  String get sync_backups_unreachable => 'دسترسی به رایانه همگام‌سازی ممکن نشد';

  @override
  String sync_backups_this_device(String name) {
    return '$name (این دستگاه)';
  }

  @override
  String get sync_backups_downloading => 'در حال دانلود پشتیبان';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done از $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'دانلود پشتیبان ممکن نشد: $error';
  }

  @override
  String get sync_backups_gone => 'آن پشتیبان دیگر روی رایانه همگام‌سازی نیست';

  @override
  String get device_sync_backups_section => 'پشتیبان‌های نگه‌داشته‌شده اینجا';

  @override
  String get device_sync_backups_info =>
      'دستگاه‌های جفت‌شده تازه‌ترین پشتیبان خودکارشان را اینجا رونوشت می‌کنند. پنج مورد آخر هر دستگاه نگه داشته می‌شود.';

  @override
  String get device_sync_backup_delete_title => 'این پشتیبان حذف شود؟';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'کامپیوتر',
      'other': 'دستگاه',
    });
    return 'رونوشت پشتیبان $name ‏($when) از این $_temp0 حذف می‌شود.';
  }

  @override
  String get notify_new_chapters => 'اعلان فصل‌های جدید';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'هر روز چند بار، هر وقت $system اجازه دهد، بررسی می‌کند و برای فصل‌ها و قسمت‌های جدید یک اعلان بی‌صدا می‌فرستد.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'اعلان‌های Tabiyomi خاموش‌اند. در تنظیمات $system، بخش Tabiyomi، اجازه دهید.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      '«تازه‌سازی برنامه در پس‌زمینه» در تنظیمات iOS خاموش است، پس وقتی برنامه بسته است چیزی بررسی نمی‌شود.';

  @override
  String get notify_new_chapters_restricted =>
      'Android مصرف باتری Tabiyomi را محدود کرده است، پس وقتی برنامه بسته است چیزی بررسی نمی‌شود.';

  @override
  String get open_settings => 'باز کردن تنظیمات';

  @override
  String get turn_on => 'روشن کردن';

  @override
  String get not_now => 'اکنون نه';

  @override
  String get new_chapters_title => 'فصل‌های جدید';

  @override
  String get new_episodes_title => 'قسمت‌های جدید';

  @override
  String get new_chapters_and_episodes_title => 'فصل‌ها و قسمت‌های جدید';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'در $count عنوان',
      one: 'در $count عنوان',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'خاموش کردن اعلان‌های این عنوان';

  @override
  String get unmute_title_notifications => 'روشن کردن اعلان‌های این عنوان';

  @override
  String tv_hidden_categories(String all) {
    return 'همه عنوان‌ها در دسته‌های پنهان هستند.\nبرای آشکار کردن یکی، OK را روی «$all» نگه دارید.';
  }

  @override
  String get tv_no_match => 'انیمه‌ای مطابق نیست';

  @override
  String tv_no_match_in(String category) {
    return 'انیمه‌ای مطابق در «$category» نیست';
  }

  @override
  String get tv_filters_match_none =>
      'هیچ انیمه‌ای با فیلترهای فعلی مطابقت ندارد.\nآن‌ها را از دکمه کنار جستجو تغییر دهید.';

  @override
  String get recently_added => 'تازه افزوده‌شده';

  @override
  String get tv_category_empty =>
      'هنوز انیمه‌ای در این دسته نیست.\nاز صفحه جزئیات هر عنوان، آن را به این دسته اضافه کنید.';

  @override
  String tv_resume_at(String time) {
    return 'از $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count تازه';
  }

  @override
  String get decoder_auto_hardware => 'خودکار (سخت‌افزاری)';

  @override
  String get decoder_software => 'نرم‌افزاری (بدون سخت‌افزار)';

  @override
  String source_has_episode(String number) {
    return 'قسمت $number را دارد';
  }

  @override
  String get source_not_there => 'آنجا نیست';

  @override
  String get source_no_answer => 'پاسخ نداد';

  @override
  String get source_playing_now => 'در حال پخش';

  @override
  String back_to_source(String source) {
    return 'بازگشت به $source';
  }

  @override
  String get no_other_source_installed => 'منبع دیگری نصب نیست';

  @override
  String get auto_server => 'تعویض خودکار سرور';

  @override
  String get auto_server_info => 'پس از خطا یا ۲۰ ثانیه بدون تصویر';

  @override
  String player_trying_server(String server) {
    return 'در حال امتحان $server';
  }

  @override
  String get stream_stats => 'مشخصات پخش';

  @override
  String get stream_stats_info =>
      'اندازه، کدک، سرعت و فریم‌های افتاده روی ویدیو';

  @override
  String stats_ahead(int seconds) {
    return '$seconds ثانیه جلوتر';
  }

  @override
  String stats_dropped(int count) {
    return '$count فریم افتاده';
  }

  @override
  String get mobile_data_quality => 'بالاترین کیفیت با دادهٔ همراه';

  @override
  String get mobile_data_as_given => 'همان که منبع می‌دهد';

  @override
  String get frame_back => 'فریم قبلی';

  @override
  String get frame_forward => 'فریم بعدی';

  @override
  String get skip_mark_start => 'از اینجا شروع';

  @override
  String get skip_mark_end => 'اینجا تمام';

  @override
  String skip_mark_at(String time) {
    return 'تصویر در $time';
  }

  @override
  String get skip_left_after => 'باقی‌ماندهٔ ویدیو پس از تیتراژ پایان';

  @override
  String get frame => 'فریم';

  @override
  String get unread_only => 'فقط خوانده‌نشده‌ها';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد از به‌روزرسانی‌ها حذف شد',
      one: 'از به‌روزرسانی‌ها حذف شد',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'هنوز بررسی نشده';

  @override
  String get checked_just_now => 'همین حالا بررسی شد';

  @override
  String checked_when(String when) {
    return 'بررسی: $when';
  }

  @override
  String get checked_yesterday => 'دیروز بررسی شد';

  @override
  String n_failed(int count) {
    return '$count ناموفق';
  }

  @override
  String get check_now => 'اکنون بررسی کن';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'قسمت‌های',
      'other': 'فصل‌های',
    });
    return 'از $_temp0 تازه باخبرم کن';
  }

  @override
  String get install_the_source => 'نصب منبع';

  @override
  String get change_source => 'تغییر منبع';

  @override
  String get source_not_installed => 'منبع نصب نیست';

  @override
  String get show_original => 'نمایش متن اصلی';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown از $count';
  }

  @override
  String get description_not_loaded => 'توضیحات بارگیری نشد';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تلاش دوباره برای $count منبع',
      one: 'تلاش دوباره برای $count منبع',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source نصب نیست';
  }

  @override
  String get no_downloads_hint =>
      'آنچه برای خواندن یا تماشای آفلاین بارگیری کنید اینجا نشان داده می‌شود.';

  @override
  String get delete_watched_downloads => 'حذف تماشاشده‌ها';

  @override
  String get delete_read_only_downloads => 'حذف خوانده‌شده‌ها';

  @override
  String done_of_total(String done, String total) {
    return '$done از $total';
  }

  @override
  String per_second(String size) {
    return '$size/ث';
  }

  @override
  String get not_set_up => 'تنظیم نشده';

  @override
  String get not_synced_yet => 'هنوز همگام نشده';

  @override
  String synced_with(String time, String host) {
    return '$time با $host';
  }

  @override
  String n_left(int count) {
    return '$count مانده';
  }

  @override
  String n_today(int count) {
    return 'امروز $count';
  }

  @override
  String get titles_tile => 'عنوان‌ها';

  @override
  String get remove_from_continue => 'حذف از ادامه';

  @override
  String get removed_from_continue => 'از ادامه حذف شد';

  @override
  String get title_page => 'صفحهٔ عنوان';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف $count عنوان',
      one: 'حذف $count عنوان',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'جستجو در همهٔ منبع‌های $kind';
  }

  @override
  String get search_extensions => 'جستجوی افزونه‌ها';

  @override
  String get reset_filters => 'بازنشانی پالایه‌ها';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحه مانده',
      one: '$count صفحه مانده',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'دوزبانه';

  @override
  String get speech_rules_none => 'هنوز قاعده‌ای نیست';

  @override
  String get not_on_this_device => 'در این دستگاه نیست';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'پوشهٔ «$folder» اینجا تنظیم نشده است. پوشه‌ای را که در آن است بیفزایید تا باز شود.';
  }

  @override
  String get cannot_open_title => 'باز نمی‌شود';

  @override
  String get book_cannot_open_title => 'این کتاب باز نمی‌شود';

  @override
  String get book_tab_look => 'ظاهر';

  @override
  String get book_tab_words => 'واژه‌ها';

  @override
  String get book_by_day => 'روز';

  @override
  String get book_at_night => 'شب';

  @override
  String get book_all_books => 'همهٔ کتاب‌ها';

  @override
  String get book_this_book => 'این کتاب';

  @override
  String get book_own_look => 'این کتاب ظاهر خودش را دارد';

  @override
  String get book_use_all_books => 'ظاهر همهٔ کتاب‌ها';

  @override
  String get book_font_add => 'افزودن قلم';

  @override
  String get book_font_not_one => 'این فایل قلم نیست';

  @override
  String get book_font_remove_msg =>
      'این قلم از برنامه حذف شود؟ فایل اصلی می‌ماند.';

  @override
  String get book_is_finished => 'تمام‌شده';

  @override
  String get books_finished => 'کتاب‌های تمام‌شده';

  @override
  String get book_mark_finished => 'نشان‌گذاری به‌عنوان تمام‌شده';

  @override
  String get book_mark_not_finished => 'نشان‌گذاری به‌عنوان ناتمام';

  @override
  String get book_marked_finished => 'تمام‌شده نشان‌گذاری شد';

  @override
  String get book_marked_not_finished => 'ناتمام نشان‌گذاری شد';

  @override
  String get book_search_again => 'جست‌وجوی دوباره';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل بارگیری نشده است',
      one: '$count فصل بارگیری نشده است',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل بارگذاری نشد',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'کتاب‌ها هم';

  @override
  String get books_wifi_only => 'کتاب‌ها فقط با Wi-Fi';

  @override
  String get books_too_summary => 'فایل‌های کتاب‌های محلی شما (EPUB و متن)';

  @override
  String books_in_storage(int count, String size) {
    return '$count فایل · $size؛ دستگاه‌های دیگر هنگام باز کردن دریافت می‌کنند';
  }

  @override
  String get books_title => 'کتاب‌ها در فضای ذخیره‌سازی';

  @override
  String get books_none => 'کتابی در فضای ذخیره‌سازی نیست';

  @override
  String books_fetch_all(int count) {
    return 'دریافت همه ($count)';
  }

  @override
  String get books_fetch => 'دریافت';

  @override
  String books_fetching(int done, int total) {
    return 'در حال دریافت $done از $total';
  }

  @override
  String get books_remove => 'حذف از فضای ذخیره‌سازی';

  @override
  String get books_remove_message =>
      'از فضای ذخیره‌سازی حذف می‌شود. فایل‌های دستگاه‌ها می‌مانند.';

  @override
  String get books_keep_title => 'در فضای ذخیره‌سازی هم هست';

  @override
  String books_keep_message(String name) {
    return '«$name» در فضای ذخیره‌سازی می‌ماند. از آنجا هم حذف شود؟';
  }

  @override
  String get books_keep => 'آنجا بماند';

  @override
  String get books_not_in_library => 'در کتابخانه شما نیست';

  @override
  String get book_in_storage_badge => 'در فضای ذخیره‌سازی';

  @override
  String get book_in_storage =>
      'روی این دستگاه نیست. با باز کردن از فضای ذخیره‌سازی دریافت می‌شود.';

  @override
  String get drive_summary => 'ورود با Google';

  @override
  String get drive_sign_in_again => 'ورود دوباره';

  @override
  String get drive_signed_out =>
      'Google دیگر این ورود را نمی‌پذیرد. دوباره وارد شوید.';

  @override
  String get drive_busy =>
      'Google می‌خواهد آهسته‌تر باشید. کمی بعد دوباره تلاش کنید.';

  @override
  String get drive_not_signed_in => 'ورود کامل نشد';

  @override
  String get drive_waiting => 'ورود را در مرورگر تمام کنید و برگردید.';

  @override
  String get drive_done_page => 'وارد شدید. می‌توانید این صفحه را ببندید.';

  @override
  String place_on_device(String place, String device) {
    return '$place در $device شما';
  }

  @override
  String place_on_other(String place) {
    return '$place در دستگاه دیگر شما';
  }

  @override
  String get place_go => 'رفتن به آنجا';

  @override
  String place_back(String place) {
    return 'بازگشت به $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count فایل · $size';
  }

  @override
  String get book_dictionary_ja => 'واژه‌نامهٔ ژاپنی';

  @override
  String get dictionary_other_languages => 'سایر';

  @override
  String dictionary_own_about(String size) {
    return 'افزودهٔ شما · آفلاین · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'افزودهٔ شما · میزان رواج واژه‌ها · $size';
  }

  @override
  String get dictionary_add => 'افزودن واژه‌نامه';

  @override
  String get dictionary_add_about => 'یک فایل Yomitan ‏(‎.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'در حال افزودن… $percent٪';
  }

  @override
  String dictionary_added(String name) {
    return '$name افزوده شد';
  }

  @override
  String dictionary_removed(String name) {
    return '$name برداشته شد';
  }

  @override
  String get dictionary_not_zip => 'این فایل ‎.zip نیست.';

  @override
  String get dictionary_no_index =>
      'واژه‌نامهٔ Yomitan نیست: index.json ندارد.';

  @override
  String get dictionary_format => 'این قالب Yomitan پشتیبانی نمی‌شود.';

  @override
  String get dictionary_empty => 'این واژه‌نامه هیچ واژه یا بسامدی ندارد.';

  @override
  String get dictionary_broken => 'فایل آسیب دیده است.';

  @override
  String get dictionary_not_added => 'افزودن واژه‌نامه ممکن نشد.';

  @override
  String get dictionary_anki_deck => 'دستهٔ Anki';

  @override
  String get dictionary_ranks => 'میزان رواج واژه';

  @override
  String lookup_top_words(String count) {
    return '$count واژهٔ پرکاربرد';
  }

  @override
  String get dictionary_look_up => 'یک واژه را جست‌وجو کنید';

  @override
  String get dictionary_recent => 'جست‌وجوهای اخیر';

  @override
  String get dictionary_recent_none =>
      'واژه‌هایی که جست‌وجو می‌کنید اینجا می‌آیند';

  @override
  String get dictionary_cleared => 'فهرست پاک شد';

  @override
  String get download_limits => 'محدودیت‌ها';

  @override
  String get download_room => 'فضای دانلودها';

  @override
  String get download_room_desc => 'دانلود پیشاپیش و خودکار اینجا متوقف می‌شود';

  @override
  String get download_hours_only => 'فقط در ساعت‌های معین';

  @override
  String get download_hours_only_desc =>
      'آنچه خودکار در صف می‌رود منتظر آن ساعت‌ها می‌ماند؛ آنچه شما آغاز کنید فوراً اجرا می‌شود';

  @override
  String get download_hours_from => 'از';

  @override
  String get download_hours_to => 'تا';

  @override
  String get waiting_for_room => 'منتظر فضا';

  @override
  String waiting_until(String time) {
    return 'منتظر تا $time';
  }

  @override
  String get download_room_full => 'دانلودها به سقف رسیده‌اند';

  @override
  String download_room_full_ask(String size) {
    return '$size یا بیشتر جا گرفته‌اند. با این حال دانلود شود؟';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'دانلودها به $size رسیدند. منتظر فضا: $count.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'صف خودکار از $from تا $to آغاز می‌شود. در انتظار: $count.';
  }

  @override
  String get download_room_raise => 'بالا بردن سقف';

  @override
  String get download_now => 'اکنون دانلود شود';

  @override
  String get tracker_volumes => 'جلدها';

  @override
  String get bangumi_token => 'توکن دسترسی';

  @override
  String get bangumi_token_how =>
      'در صفحهٔ Bangumi یک توکن دسترسی بسازید، رونوشت بگیرید و اینجا جای‌گذاری کنید. حداکثر یک سال اعتبار دارد.';

  @override
  String get bangumi_token_open => 'باز کردن صفحهٔ توکن Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi این توکن را نپذیرفت';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'روزهای مانده تا انقضای توکن Bangumi: $days',
      zero: 'توکن Bangumi شما امروز منقضی می‌شود',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'توکن تازه';

  @override
  String tracker_dropped_at(int number) {
    return 'رهاشده در $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'قسمت $number ثبت شد';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'فصل $number ثبت شد';
  }

  @override
  String get tracker_nothing_to_count => 'تا پایان ثبت شده است';

  @override
  String get danmaku_find => 'یافتن دانماکو';

  @override
  String get danmaku_other_sites => 'سایت‌های دیگر';

  @override
  String danmaku_comments_count(String count) {
    return '$count نظر';
  }

  @override
  String get danmaku_from_source => 'از منبع';

  @override
  String get danmaku_from_other_sites => 'دانماکو از سایت‌های دیگر';

  @override
  String get danmaku_searching => 'در حال جستجو';

  @override
  String get danmaku_not_there => 'آنجا نیست';

  @override
  String get danmaku_choose => 'انتخاب';

  @override
  String get danmaku_use_it => 'استفاده';

  @override
  String danmaku_no_answer(String site) {
    return '$site پاسخ نداد';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'مدت آن $theirs است و این ویدیو $ours';
  }

  @override
  String get danmaku_unsure_season => 'مطمئن نیست: شاید فصل دیگری باشد';

  @override
  String danmaku_unsure_name(String name) {
    return 'مطمئن نیست: با نام $name پیدا شد';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show هست، اما این قسمت نه';
  }

  @override
  String danmaku_video_length(String length) {
    return 'مدت این ویدیو $length است';
  }

  @override
  String get danmaku_choose_show => 'اثر را انتخاب کنید';

  @override
  String get danmaku_choose_episode => 'قسمت را انتخاب کنید';

  @override
  String get danmaku_choice_stays =>
      'انتخاب شما برای این اثر می‌ماند و قسمت‌های بعدی خودبه‌خود دنبال می‌شوند.';

  @override
  String get danmaku_search_again => 'دوباره خودکار جستجو شود';

  @override
  String next_in(int seconds) {
    return 'بعدی تا $seconds ثانیه';
  }
}
