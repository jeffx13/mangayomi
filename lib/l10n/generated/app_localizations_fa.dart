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
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'باز کردن مورد تصادفی';

  @override
  String get import => 'درون‌ریزی';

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
          'شما در حال حذف همه $count $entryTypePlural این $mediaType از کتابخانه هستید.',
      one: 'شما در حال حذف تنها $entryType این $mediaType از کتابخانه هستید.',
    );
    return '$_temp0\nبا این کار، کل $mediaType نیز از کتابخانه شما حذف خواهد شد.\n\nنکته: خود فایل‌ها حذف نخواهند شد.';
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
  String get local_source => 'منبع محلی';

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
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'با این کار تاریخ خواندن این فصل حذف می‌شود. آیا مطمئن هستید؟';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'تأیید';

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
  String get latest => 'جدیدترین';

  @override
  String get extensions => 'افزونه‌ها';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'مهاجرت';

  @override
  String get mass_migration_title => 'مهاجرت دسته‌جمعی';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'پیش‌نمایش موارد';

  @override
  String get mass_migration_destination_source => 'منبع مقصد';

  @override
  String get mass_migration_no_library_items =>
      'هیچ موردی از کتابخانه برای مهاجرت دسته‌جمعی در دسترس نیست.';

  @override
  String get mass_migration_no_destination_sources =>
      'هیچ منبع مقصد نصب‌شده‌ای در دسترس نیست.';

  @override
  String get mass_migration_installed => 'نصب‌شده';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد',
      one: '۱ مورد',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'انتخاب منبع مقصد';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'یافتن موارد منطبق در $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'در حال پردازش مورد $current از $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'در حال انتظار به مدت ۲ ثانیه قبل از مورد بعدی...';

  @override
  String get mass_migration_waiting_next_migration =>
      'در حال انتظار به مدت ۲ ثانیه قبل از مهاجرت بعدی...';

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
    return 'انتخاب‌شده برای مهاجرت: $count';
  }

  @override
  String get mass_migration_finish_review => 'پایان بررسی';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'مهاجرت موارد انتخاب‌شده ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'در حال مهاجرت موارد انتخاب‌شده به $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'هیچ موردی برای مهاجرت انتخاب نشده است.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'در حال مهاجرت مورد $current از $total';
  }

  @override
  String get mass_migration_complete => 'مهاجرت دسته‌جمعی کامل شد';

  @override
  String get mass_migration_complete_success_message =>
      'همه موارد انتخاب‌شده با موفقیت پردازش شدند.';

  @override
  String get mass_migration_complete_partial_message =>
      'مهاجرت پایان یافت اما چند مورد هنوز به بررسی دستی نیاز دارند.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'پردازش‌شده';

  @override
  String get mass_migration_matched => 'منطبق‌شده';

  @override
  String get mass_migration_migrated => 'مهاجرت‌داده‌شده';

  @override
  String get mass_migration_skipped => 'ردشده';

  @override
  String get mass_migration_failed => 'ناموفق';

  @override
  String get mass_migration_failed_items => 'موارد ناموفق';

  @override
  String get mass_migration_exit => 'خروج از مهاجرت دسته‌جمعی';

  @override
  String get mass_migration_no_destination_match =>
      'هیچ تطابقی در مقصد یافت نشد';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'پرس‌وجو: $query';
  }

  @override
  String get mass_migration_skip => 'رد کردن';

  @override
  String get mass_migration_loading => 'در حال بارگذاری...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'انتخاب نتیجه‌ای دیگر';

  @override
  String get mass_migration_source_chapters => 'فصل‌های منبع';

  @override
  String get mass_migration_destination_chapters => 'فصل‌های مقصد';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل',
      one: '۱ فصل',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل منبع',
      one: '۱ فصل منبع',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل مقصد',
      one: '۱ فصل مقصد',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'هیچ فصلی پیدا نشد.';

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
  String get mass_migration_unknown_chapter => 'فصل نامشخص';

  @override
  String get migrate_confirm => 'مهاجرت به منبعی دیگر';

  @override
  String get clean_database => 'پاک‌سازی پایگاه داده';

  @override
  String cleaned_database(num x) {
    return 'پایگاه داده پاک‌سازی شد! $x مورد حذف شد';
  }

  @override
  String get clean_database_desc =>
      'با این کار تمام مواردی که به کتابخانه اضافه نشده‌اند حذف خواهند شد!';

  @override
  String get incognito_mode => 'حالت ناشناس';

  @override
  String get incognito_mode_description =>
      'تاریخچه خواندن را موقتاً متوقف می‌کند';

  @override
  String get downloaded_only => 'فقط دانلودشده‌ها';

  @override
  String get downloaded_only_description =>
      'فقط موارد دانلودشده در کتابخانه نمایش داده شوند';

  @override
  String get download_queue => 'صف دانلود';

  @override
  String get categories => 'دسته‌ها';

  @override
  String get statistics => 'آمار';

  @override
  String get settings => 'تنظیمات';

  @override
  String get about => 'درباره';

  @override
  String get open_source_licenses => 'مجوزهای متن‌باز';

  @override
  String get open_source_licenses_subtitle =>
      'بسته‌های مورد استفاده در ساخت Mangayomi و مجوزهای آن‌ها';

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
  String get follow_system_theme => 'پیروی از تم سیستم';

  @override
  String get on => 'روشن';

  @override
  String get off => 'خاموش';

  @override
  String get pure_black_dark_mode => 'حالت تاریک کاملاً سیاه';

  @override
  String get tint_surfaces_with_palette => 'رنگ‌آمیزی سطوح با پالت';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'پس‌زمینه‌ها، کارت‌ها و نوارها را مانند گذشته با پالت انتخابی رنگ‌آمیزی می‌کند. در صورت خاموش بودن، خنثی می‌مانند و پالت فقط رنگ شاخص را تغییر می‌دهد.';

  @override
  String get timestamp => 'برچسب زمان';

  @override
  String get relative_timestamp => 'برچسب زمان نسبی';

  @override
  String get relative_timestamp_short => 'کوتاه (امروز، دیروز)';

  @override
  String get relative_timestamp_long => 'طولانی (کوتاه+، n روز پیش)';

  @override
  String get date_format => 'قالب تاریخ';

  @override
  String get reader => 'خواننده';

  @override
  String get refresh => 'تازه‌سازی';

  @override
  String get reader_subtitle => 'حالت خواندن، نمایش، ناوبری';

  @override
  String get default_reading_mode => 'حالت خواندن پیش‌فرض';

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
  String get only_on_wifi => 'فقط از طریق وای‌فای';

  @override
  String get save_as_cbz_archive => 'ذخیره به عنوان بایگانی CBZ';

  @override
  String get delete_download_after_reading => 'حذف دانلود پس از خواندن';

  @override
  String get delete_after_reading_slot => 'حذف کدام فصل';

  @override
  String get delete_after_reading_last => 'فصلی که به‌تازگی خوانده شده';

  @override
  String delete_after_reading_nth(int n) {
    return '$n فصل قبل';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'نگه‌داشتن چند فصل خوانده‌شده به شما امکان می‌دهد در حالت آفلاین به آن‌ها بازگردید.';

  @override
  String get delete_bookmarked_after_reading => 'فصل‌های نشان‌شده نیز حذف شوند';

  @override
  String get auto_download => 'دانلود خودکار';

  @override
  String get download_new_chapters => 'دانلود فصل‌های جدید';

  @override
  String get download_new_chapters_subtitle =>
      'پس از به‌روزرسانی کتابخانه، فصل‌های جدید خوانده‌نشده از مجموعه‌های موجود در کتابخانه به صف دانلود اضافه شوند.';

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
    return '$n فصل بعدی';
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
  String get concurrent_downloads => 'دانلودهای هم‌زمان';

  @override
  String get only_include_pinned_sources => 'فقط شامل منابع سنجاق‌شده باشد';

  @override
  String get nsfw_sources => 'منابع NSFW (+18)';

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
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'فعال‌سازی ثبت گزارش';

  @override
  String get share_app_logs => 'اشتراک‌گذاری گزارش‌های برنامه';

  @override
  String get no_app_logs => 'فایل log.txt موجود نیست!';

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
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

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
  String get by_chapter_number => 'بر اساس شماره فصل';

  @override
  String get by_episode_number => 'بر اساس شماره قسمت';

  @override
  String get by_upload_date => 'بر اساس تاریخ بارگذاری';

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
  String get base_url => 'آدرس پایه (BaseUrl)';

  @override
  String get api_url_optional => 'آدرس ApiUrl (اختیاری)';

  @override
  String get icon_url => 'آدرس آیکون (iconUrl)';

  @override
  String get source_icon_url => 'آدرس آیکون منبع';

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
  String get source_type_single => 'تک‌منبعی';

  @override
  String get source_type_multi => 'چندمنبعی';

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
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'منبع از قبل وجود دارد';

  @override
  String get error_when_creating_source => 'خطا هنگام ایجاد منبع';

  @override
  String get error_when_updating_source => 'Error when updating source';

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
    return '$n فصل';
  }

  @override
  String missing_chapters(num count) {
    return '$count فصل ناموجود';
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
  String page(Object page) {
    return 'صفحه $page';
  }

  @override
  String get global_search => 'جستجوی سراسری';

  @override
  String get color_blend_level => 'سطح ترکیب رنگ';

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
  String get send => 'ارسال';

  @override
  String get delete => 'حذف';

  @override
  String get start_downloading => 'شروع دانلود اکنون';

  @override
  String get retry => 'تلاش مجدد';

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
  String get add_chapters => 'افزودن فصل‌ها';

  @override
  String get delete_chapters => 'فصل حذف شود؟';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'پیش‌فرض';

  @override
  String get total_chapters => 'مجموع فصل‌ها';

  @override
  String get total_episodes => 'مجموع قسمت‌ها';

  @override
  String get import_local_file => 'وارد کردن فایل محلی';

  @override
  String get import_files => 'فایل‌ها';

  @override
  String get split_epub_chapters => 'تفکیک به فصل‌ها';

  @override
  String get split_epub_chapters_description =>
      'وارد کردن هر فصل EPUB به عنوان یک مورد جداگانه';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'به‌تازگی چیزی خوانده نشده است';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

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
  String get sync_logged => 'ورود با موفقیت انجام شد';

  @override
  String get syncing_subtitle =>
      'پیشرفت خود را از طریق یک سرور خودمیزبان در چندین دستگاه همگام‌سازی کنید.';

  @override
  String get last_sync => 'آخرین همگام‌سازی در: ';

  @override
  String get sync_login_browser => 'ورود با مرورگر';

  @override
  String get sync_server => 'آدرس سرور همگام‌سازی';

  @override
  String get sync_starting => 'شروع همگام‌سازی…';

  @override
  String get sync_finished => 'همگام‌سازی پایان یافت';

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
  String get sync_button_sync => 'همگام‌سازی پیشرفت';

  @override
  String get sync_button_upload => 'فقط بارگذاری';

  @override
  String get sync_button_upload_info =>
      'داده‌های این دستگاه در سرور برای هر موردی که در هر دو وجود دارد بازنویسی خواهد شد. هیچ چیزی در سرور حذف نمی‌شود.';

  @override
  String get sync_button_download => 'فقط دانلود';

  @override
  String get sync_button_download_info =>
      'همه موارد را از سرور دریافت می‌کند. هیچ چیزی در این دستگاه حذف نمی‌شود.';

  @override
  String get sync_status_not_configured => 'متصل نیست';

  @override
  String get sync_status_checking => 'در حال بررسی اتصال…';

  @override
  String get sync_status_connected => 'متصل';

  @override
  String get sync_status_unauthorized =>
      'نشست منقضی شده است، لطفاً دوباره وارد شوید';

  @override
  String get sync_status_unreachable => 'عدم دسترسی به سرور';

  @override
  String get sync_section_general => 'عمومی';

  @override
  String get sync_on => 'فعال‌سازی همگام‌سازی';

  @override
  String get sync_auto => 'همگام‌سازی خودکار';

  @override
  String get sync_auto_warning =>
      'همگام‌سازی خودکار در حال حاضر یک قابلیت آزمایشی است!';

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
  String get dialog_confirm => 'تأیید';

  @override
  String get description => 'توضیحات';

  @override
  String get reorder_navigation => 'سفارشی‌سازی ناوبری';

  @override
  String get reorder_navigation_description =>
      'ترتیب موارد ناوبری را تغییر دهید و هرکدام را بر اساس نیاز خود فعال یا غیرفعال کنید.';

  @override
  String get floating_navigation_bar => 'نوار ناوبری شناور';

  @override
  String get floating_navigation_bar_description =>
      'استفاده از یک کپسول شناور به‌جای نوار ناوبری چسبیده استاندارد.';

  @override
  String get show_updates_badge => 'نمایش نشان روی آیکون «به‌روزرسانی‌ها»';

  @override
  String get show_updates_badge_description =>
      'شمارش فصل‌های دریافت‌شده از زمان آخرین باز کردن «به‌روزرسانی‌ها».';

  @override
  String get full_screen_player => 'استفاده از تمام‌صفحه';

  @override
  String get full_screen_player_info =>
      'استفاده خودکار از تمام‌صفحه هنگام پخش ویدیو.';

  @override
  String episode_progress(Object n) {
    return 'پیشرفت: $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قسمت',
      one: '۱ قسمت',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    return '$count قسمت ناموجود';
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
      'نمایش یک راهنما روی مقصدهای ناوبری مانگا/انیمه/رمان با این توضیح که دوبار ضربه زدن «جستجوی سراسری» را باز می‌کند.';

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
  String get scale_type_stretch => 'کشیده';

  @override
  String get scale_type_fit_width => 'برازش با عرض';

  @override
  String get scale_type_fit_height => 'برازش با ارتفاع';

  @override
  String get scale_type_original_size => 'اندازه اصلی';

  @override
  String get scale_type_smart_fit => 'برازش هوشمند';

  @override
  String get page_preload_amount => 'میزان پیش‌بارگذاری صفحات';

  @override
  String get page_preload_amount_subtitle =>
      'تعداد صفحاتی که هنگام خواندن از قبل بارگذاری می‌شوند. مقادیر بالاتر تجربه روان‌تری در خواندن ایجاد می‌کنند، اما حافظه کش و اینترنت بیشتری مصرف خواهند کرد.';

  @override
  String get image_loading_error => 'بارگذاری این تصویر امکان‌پذیر نبود';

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
  String get auto_extensions_updates_subtitle =>
      'هنگام انتشار نسخه جدید، افزونه به‌طور خودکار به‌روزرسانی می‌شود.';

  @override
  String get check_for_app_updates =>
      'بررسی به‌روزرسانی‌های برنامه هنگام راه‌اندازی';

  @override
  String get reading_mode => 'حالت خواندن';

  @override
  String get custom_filter => 'فیلتر سفارشی';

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
  String get load_more => 'بارگذاری بیشتر';

  @override
  String get cancel_all_for_this_series => 'لغو همه برای این مجموعه';

  @override
  String get move_to_top => 'انتقال به بالا';

  @override
  String get move_series_to_top => 'انتقال مجموعه به بالا';

  @override
  String get move_to_bottom => 'انتقال به پایین';

  @override
  String get move_series_to_bottom => 'انتقال مجموعه به پایین';

  @override
  String get login => 'ورود';

  @override
  String login_into(Object tracker) {
    return 'ورود به $tracker';
  }

  @override
  String get email_adress => 'آدرس ایمیل';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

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
  String get library_entries => 'ورودی‌های کتابخانه';

  @override
  String get chapters_and_episode => 'فصل‌ها و قسمت‌ها';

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
  String get restore_backup_warning_title =>
      'بازیابی فایل پشتیبان تمام داده‌های موجود را بازنویسی خواهد کرد.\n\nبازیابی ادامه یابد؟';

  @override
  String get restore_sync_question_title => 'این بازیابی همگام‌سازی شود؟';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'بله، همگام‌سازی';

  @override
  String get restore_sync_disabled_question_title =>
      'همگام‌سازی در حال حاضر غیرفعال است';

  @override
  String get restore_sync_disabled_question_message =>
      'همگام‌سازی غیرفعال است. دوباره فعال شود و این داده‌های بازیابی‌شده در سرور شما بارگذاری شوند؟';

  @override
  String get restore_sync_question_reenable =>
      'بله، فعال‌سازی مجدد و همگام‌سازی';

  @override
  String get restore_sync_question_keep_disabled => 'غیرفعال بماند';

  @override
  String get restore_sync_uploading =>
      'در حال همگام‌سازی داده‌های بازیابی‌شده با سرور…';

  @override
  String get restore_sync_upload_success =>
      'داده‌های بازیابی‌شده با سرور همگام‌سازی شدند';

  @override
  String get services => 'سرویس‌ها';

  @override
  String get tracking_warning_info =>
      'همگام‌سازی یک‌طرفه برای به‌روزرسانی پیشرفت فصل در سرویس‌های پیگیری. پیگیری ورودی‌های جداگانه را از دکمه پیگیری آن‌ها تنظیم کنید.';

  @override
  String get use_page_tap_zones => 'استفاده از ناحیه‌های لمس صفحه';

  @override
  String get manage_trackers => 'مدیریت پیگیری‌کننده‌ها';

  @override
  String get restore => 'بازیابی';

  @override
  String get backups => 'پشتیبان‌گیری‌ها';

  @override
  String get by_scanlator => 'بر اساس اسکنلیتور';

  @override
  String get by_name => 'بر اساس نام';

  @override
  String get installed => 'نصب‌شده';

  @override
  String get auto_scroll => 'پیمایش خودکار';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'صدا';

  @override
  String get video_audio_info =>
      'زبان‌های ترجیحی، تصحیح زیروبمی صدا، کانال‌های صوتی';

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
  String get default_skip_intro_length =>
      'مدت‌زمان پیش‌فرض رد کردن تیتراژ آغازین';

  @override
  String get default_playback_speed_length => 'میزان پیش‌فرض سرعت پخش';

  @override
  String get updateProgressAfterReading => 'به‌روزرسانی پیشرفت پس از خواندن';

  @override
  String get no_sources_installed => 'هیچ منبعی نصب نشده است!';

  @override
  String get show_extensions => 'نمایش افزونه‌ها';

  @override
  String get default_skip_forward_skip_length => 'مدت‌زمان پیش‌فرض پرش به جلو';

  @override
  String get enable_auto_skip => 'فعال‌سازی پرش خودکار';

  @override
  String get aniskip_button_timeout => 'مدت نمایش دکمه';

  @override
  String get skip_opening => 'رد کردن تیتراژ آغازین';

  @override
  String get skip_ending => 'رد کردن تیتراژ پایانی';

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
  String get fullscreen => 'تمام‌صفحه';

  @override
  String get fullscreen_wayland_info =>
      'در Wayland هنگام باز شدن اعمال نمی‌شود: تمام‌صفحه کردن پنجره ممکن است برنامه را از کار بیندازد (یک باگ Flutter).';

  @override
  String get update_library => 'به‌روزرسانی کتابخانه';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'در حال به‌روزرسانی کتابخانه ($cur / $max) - ناموفق: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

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
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'تنظیم به‌عنوان جلد';

  @override
  String get use_this_as_cover_art => 'از این تصویر به‌عنوان جلد استفاده شود؟';

  @override
  String get save => 'ذخیره';

  @override
  String get picture_saved => 'تصویر ذخیره شد';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'جلد به‌روزرسانی شد';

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
  String get font => 'فونت';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'رنگ';

  @override
  String get font_size => 'اندازه فونت';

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
      'اگر خاموش باشد، قسمت‌ها تا زمانی که یک تراک انتخاب کنید بدون زیرنویس شروع می‌شوند.';

  @override
  String get use_libass => 'فعال‌سازی libass';

  @override
  String get use_libass_info =>
      'استفاده از رندر زیرنویس مبتنی بر libass برای بک‌اند بومی.';

  @override
  String get override_ass_subtitles => 'استفاده از سبک زیرنویس من';

  @override
  String get override_ass_subtitles_info =>
      'اندازه و رنگ‌های شما را روی همهٔ زیرنویس‌ها، از جمله ASS، اعمال می‌کند. اگر خاموش باشد، زیرنویس‌ها از سبک پیش‌فرض استفاده می‌کنند';

  @override
  String get torrent_stream => 'پخش تورنت';

  @override
  String get add_torrent => 'افزودن تورنت';

  @override
  String get enter_torrent_hint_text =>
      'نشانی URL مگنت یا فایل تورنت را وارد کنید';

  @override
  String get torrent_url => 'نشانی URL تورنت';

  @override
  String get or => 'یا';

  @override
  String get advanced => 'پیشرفته';

  @override
  String get advanced_info => 'پیکربندی mpv';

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
  String library_last_updated(Object lastUpdated) {
    return 'آخرین به‌روزرسانی کتابخانه: $lastUpdated';
  }

  @override
  String get data_and_storage => 'داده‌ها و فضای ذخیره‌سازی';

  @override
  String get download_location_info => 'برای دانلود فصل‌ها استفاده می‌شود';

  @override
  String get storage => 'فضای ذخیره‌سازی';

  @override
  String get clear_chapter_and_episode_cache =>
      'پاک کردن حافظه پنهان فصل‌ها و قسمت‌ها';

  @override
  String get cache_cleared => 'حافظه پنهان پاک شد';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'پاک کردن حافظه پنهان فصل/قسمت هنگام راه‌اندازی برنامه';

  @override
  String get app_settings => 'تنظیمات برنامه';

  @override
  String get sources_settings => 'تنظیمات منابع';

  @override
  String get include_sensitive_settings =>
      'شامل تنظیمات حساس (مانند توکن‌های ورود پیگیری‌کننده)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'ایجاد';

  @override
  String get downloads_are_limited_to_wifi =>
      'دانلودها فقط به Wi-Fi محدود هستند';

  @override
  String get recommendations => 'پیشنهادها';

  @override
  String get manga_extensions_repo => 'مخزن افزونه‌های مانگا';

  @override
  String get anime_extensions_repo => 'مخزن افزونه‌های انیمه';

  @override
  String get novel_extensions_repo => 'مخزن افزونه‌های رمان';

  @override
  String get android_proxy_server => 'سرور پروکسی اندروید (M-Extension-Server)';

  @override
  String get get_sync_server => 'دریافت سرور همگام‌سازی از اینجا';

  @override
  String get undefined => 'تعریف‌نشده';

  @override
  String get empty_extensions_repo => 'شما هیچ نشانی URL مخزنی در اینجا ندارید';

  @override
  String get add_extensions_repo => 'افزودن نشانی URL مخزن';

  @override
  String get remove_extensions_repo => 'حذف نشانی URL مخزن';

  @override
  String get manage_manga_repo_urls => 'مدیریت نشانی‌های URL مخزن مانگا';

  @override
  String get manage_anime_repo_urls => 'مدیریت نشانی‌های URL مخزن انیمه';

  @override
  String get manage_novel_repo_urls => 'مدیریت نشانی‌های URL مخزن رمان';

  @override
  String get url_cannot_be_empty => 'نشانی URL نمی‌تواند خالی باشد';

  @override
  String get repo_url => 'نشانی URL مخزن';

  @override
  String get invalid_url_format => 'قالب نامعتبر نشانی URL';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'پاک کردن همه منابع';

  @override
  String get clear_all_sources_msg =>
      'با این کار تمام منابع برنامه به‌طور کامل پاک خواهند شد.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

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
  String get source_not_added => 'منبع نصب نشده است!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'بارگذاری زیرنویس‌های خودتان...';

  @override
  String get search_subtitles => 'جستجوی آنلاین زیرنویس...';

  @override
  String extension_notes(Object notes) {
    return 'یادداشت‌ها: $notes';
  }

  @override
  String get unsupported_repo => 'این مخزن یک فهرست افزونه پشتیبانی‌شده نیست.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'پایان فصل';

  @override
  String get chapter_completed => 'فصل کامل شد';

  @override
  String get continue_to_next_chapter =>
      'برای خواندن فصل بعدی به پیمایش ادامه دهید';

  @override
  String get no_next_chapter => 'فصل بعدی وجود ندارد';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'خواندن را به پایان رساندید';

  @override
  String get return_to_the_list_of_chapters => 'بازگشت به فهرست فصل‌ها';

  @override
  String get hwdec => 'رمزگشای سخت‌افزاری';

  @override
  String get enable_hardware_accel => 'شتاب سخت‌افزاری';

  @override
  String get enable_hardware_accel_info =>
      'اگر با باگ یا خرابی مواجه هستید، آن را روشن/خاموش کنید';

  @override
  String get track_library_navigate => 'رفتن به ورودی محلی موجود';

  @override
  String get track_library_add => 'افزودن به کتابخانه محلی';

  @override
  String get track_library_add_confirm =>
      'افزودن مورد پیگیری‌شده به کتابخانه محلی';

  @override
  String get track_library_not_logged =>
      'برای استفاده از این ویژگی، وارد سرویس پیگیری مربوطه شوید!';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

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
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'پشتیبانی از اسکریپت‌های .js در مسیر mpv/scripts/';

  @override
  String get mpv_redownload => 'دانلود مجدد فایل‌های پیکربندی mpv';

  @override
  String get mpv_redownload_info =>
      'فایل‌های پیکربندی قدیمی را با نسخه جدید جایگزین می‌کند!';

  @override
  String get mpv_download =>
      'فایل‌های پیکربندی MPV مورد نیاز هستند!\nاکنون دانلود شوند؟';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'دکمه‌های سفارشی';

  @override
  String get custom_buttons_info => 'اجرای کد Lua با دکمه‌های سفارشی';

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
  String get custom_buttons_js_code => 'کد lua';

  @override
  String get custom_buttons_js_code_req => 'کد lua الزامی است';

  @override
  String get custom_buttons_js_code_long => 'کد lua (با لمس طولانی)';

  @override
  String get custom_buttons_startup => 'کد lua (هنگام راه‌اندازی)';

  @override
  String get custom_buttons_add_warning =>
      'این دکمه کد Lua زیر را در پخش‌کننده ویدیو اجرا می‌کند که می‌تواند به فایل‌های شما دسترسی داشته باشد و برنامه‌ها را اجرا کند. تنها در صورتی آن را اضافه کنید که به منبع این پیوند اعتماد دارید.';

  @override
  String get decoder => 'رمزگشا';

  @override
  String get decoder_info => 'رمزگشایی سخت‌افزاری، قالب پیکسل، نوارزدایی';

  @override
  String get enable_gpu_next => 'فعال‌سازی gpu-next (فقط اندروید)';

  @override
  String get enable_gpu_next_info => 'یک بک‌اند جدید برای رندر ویدیو';

  @override
  String get debanding => 'نوارزدایی';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'استفاده از فرمت پیکسلی YUV420P';

  @override
  String get use_yuv420p_info =>
      'ممکن است مشکل صفحه سیاه را در برخی کدک‌های ویدیویی برطرف کند، همچنین می‌تواند عملکرد را به بهای کاهش کیفیت بهبود دهد';

  @override
  String get audio_preferred_languages => 'زبان‌های صوتی ترجیحی';

  @override
  String get audio_preferred_languages_info =>
      'زبان(های) صوتی برای انتخاب پیش‌فرض در ویدیویی با چند جریان صوتی؛ کدهای ۲ یا ۳ حرفی زبان (مانند: en، de، fr) کار می‌کنند. چند مقدار را می‌توان با ویرگول از هم جدا کرد.';

  @override
  String get enable_audio_pitch_correction => 'فعال‌سازی تصحیح زیروبمی صدا';

  @override
  String get enable_audio_pitch_correction_info =>
      'از زیر شدن صدا در سرعت‌های بالاتر و بم شدن آن در سرعت‌های پایین‌تر جلوگیری می‌کند';

  @override
  String get audio_channels => 'کانال‌های صوتی';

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
  String get volume_boost_cap => 'سقف تقویت صدا';

  @override
  String get internal_player => 'پخش‌کننده داخلی';

  @override
  String get internal_player_info => 'پیشرفت، کنترل‌ها، جهت‌گیری';

  @override
  String get subtitle_delay_text => 'تأخیر زیرنویس';

  @override
  String get subtitle_delay => 'تأخیر (میلی‌ثانیه)';

  @override
  String get audio_delay => 'تأخیر صدا (میلی‌ثانیه)';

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
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'تناسب';

  @override
  String get calendar => 'تقویم';

  @override
  String get calendar_no_data => 'هنوز داده‌ای وجود ندارد.';

  @override
  String get calendar_info =>
      'تقویم تنها قادر است بارگذاری فصل بعدی را بر اساس بارگذاری‌های قبلی پیش‌بینی کند. ممکن است برخی داده‌ها ۱۰۰٪ دقیق نباشند!';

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
  String get watch_order => 'ترتیب تماشا';

  @override
  String get watch_order_role_current => 'فعلی';

  @override
  String get watch_order_role_previous => 'قبلی';

  @override
  String get watch_order_role_next => 'بعدی';

  @override
  String get watch_order_source_release_order => 'ترتیب انتشار';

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
  String watch_order_season(int number) {
    return 'فصل $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'قسمت $number';
  }

  @override
  String get sequels => 'دنباله‌ها';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'امتیاز $rating';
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
      'حذف ورودی‌های پوشه محلی و آرشیو از کتابخانه.';

  @override
  String get clear_local_library_msg =>
      'این کار ورودی‌های پوشه محلی و آرشیو را از کتابخانه شما حذف می‌کند. فایل‌ها از روی دیسک حذف نخواهند شد.';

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
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return 'توکن $tracker منقضی شده است';
  }

  @override
  String get video_list_empty => 'فهرست ویدیوها خالی است';

  @override
  String could_not_launch_url(Object url) {
    return 'باز کردن $url ممکن نشد';
  }

  @override
  String get text_align => 'تراز متن';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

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
  String get forceLandscapeModeSubtitle =>
      'پخش‌کننده مجبور به استفاده از جهت افقی می‌شود.';

  @override
  String get remember_player_volume => 'به‌خاطر سپردن میزان صدا';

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
      'شروع هر قسمت با همان میزان صدایی که قسمت قبلی با آن پایان یافت.';

  @override
  String get remember_player_brightness => 'به‌خاطر سپردن روشنایی';

  @override
  String get dns_over_https => 'پروتکل DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'ارائه‌دهنده DNS';

  @override
  String get tracked => 'پیگیری‌شده';

  @override
  String get auth_unlock_msg => 'برای باز کردن قفل Mangayomi احراز هویت کنید';

  @override
  String get app_locked => 'برنامه Mangayomi قفل است';

  @override
  String get authenticating => 'در حال احراز هویت...';

  @override
  String get lock => 'قفل';

  @override
  String get unlock => 'باز کردن قفل';

  @override
  String get security => 'امنیت';

  @override
  String get auth_to_change_security_setting =>
      'برای تغییر تنظیمات امنیتی احراز هویت کنید';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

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
      'پنهان کردن برنامه از تعویض‌کننده برنامه‌ها، و در اندروید از اسکرین‌شات‌ها و ضبط صفحه.';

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
  String get background_cancel_downloads => 'لغو دانلودها';

  @override
  String get background_stop_update => 'توقف به‌روزرسانی';

  @override
  String get hide_notification_content => 'پنهان کردن محتوای اعلان';

  @override
  String get hide_notification_content_subtitle =>
      'اعلان‌ها فعالیت برنامه را بدون ذکر نام سریال یا فصل‌ها نشان می‌دهند.';

  @override
  String get require_biometric_or_device_credential =>
      'نیاز به بیومتریک یا اطلاعات احراز هویت دستگاه برای باز کردن برنامه';

  @override
  String get biometric_or_device_credential_not_available =>
      'احراز هویت بیومتریک در این دستگاه در دسترس نیست';

  @override
  String get app_lock_description =>
      'وقتی قفل برنامه فعال باشد، هر بار که برنامه را باز می‌کنید یا از پس‌زمینه به آن برمی‌گردید، از شما خواسته می‌شود احراز هویت کنید.';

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
  String get read_percentage => 'درصد خوانده‌شده';

  @override
  String get entries => 'ورودی‌ها';

  @override
  String get android_proxy_server_mihon => 'سرور پروکسی اندروید (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'دانلود و پیکربندی سرور پروکسی لازم برای استفاده از افزونه‌های Mihon.';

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
  String get no_extension_server_bundle_available_for_this_platform =>
      'هیچ بسته سرور افزونه‌ای برای این پلتفرم در دسترس نیست.';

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
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'آدرس IP سرور (مانند 10.0.0.5 یا https://example.com)';

  @override
  String get not_configured => 'پیکربندی نشده';

  @override
  String get start_server_on_launch => 'راه‌اندازی سرور هنگام شروع برنامه';

  @override
  String get runtime_status => 'وضعیت زمان اجرا';

  @override
  String get running => 'در حال اجرا';

  @override
  String get stopped => 'متوقف‌شده';

  @override
  String get start => 'شروع';

  @override
  String get stop => 'توقف';

  @override
  String get webview => 'وب‌ویو';

  @override
  String get tts => 'تبدیل متن به گفتار';

  @override
  String get tts_speed => 'سرعت';

  @override
  String get tts_pitch => 'زیروبمی';

  @override
  String get tts_read_on => 'Read on into the next chapter';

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
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'پاراگراف $current از $total';
  }

  @override
  String get tts_default => 'پیش‌فرض';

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
  String get webtoon_disable_zoom_out => 'غیرفعال کردن کوچک‌نمایی در وب‌تون';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'بزرگ‌نمایی با دوبار ضربه در وب‌تون';

  @override
  String get navigate_to_pan => 'ناوبری برای جابه‌جایی تصویر';

  @override
  String get navigate_to_pan_subtitle =>
      'جابه‌جایی تصویر بزرگ‌شده پیش از رفتن به صفحه بعد';

  @override
  String get split_wide_pages => 'تقسیم صفحات عریض';

  @override
  String get split_tall_images => 'تقسیم تصاویر بلند';

  @override
  String get split_tall_images_subtitle =>
      'در وب‌تون: نمایش تصاویر بسیار بلند در قالب تکه‌ها که هر بار یکی رمزگشایی می‌شود تا حافظه کمتری مصرف شود. هم‌زمان با «برش حاشیه‌ها» کار نمی‌کند.';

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
  String flash_interval(String n) {
    return 'فاصله فلاش: $n صفحه';
  }

  @override
  String flash_duration(String n) {
    return 'مدت فلاش: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'نمایش لایه ناوبری هنگام راه‌اندازی';

  @override
  String get reader_hide_threshold => 'آستانه پنهان‌سازی خواننده';

  @override
  String get reader_hide_threshold_highest => 'بیشترین (5 px)';

  @override
  String get reader_hide_threshold_high => 'زیاد (13 px)';

  @override
  String get reader_hide_threshold_low => 'کم (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'کمترین (47 px)';

  @override
  String get error_no_pages_available => 'خطا: صفحه‌ای موجود نیست';

  @override
  String get app_ui_scale => 'مقیاس رابط کاربری';

  @override
  String get app_ui_scale_subtitle =>
      'برای تناسب با صفحه نمایش و فاصله دید خود، رابط کاربری را بزرگ‌تر یا کوچک‌تر کنید.';

  @override
  String get allow_concurrent_downloads => 'اجازه دانلودهای هم‌زمان';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'دانلود هم‌زمان از منابع مختلف. برای جلوگیری از بار بیش از حد روی یک منبع، فصل‌ها در آن همچنان یکی پس از دیگری دانلود می‌شوند. برای اینکه همه دانلودها یکی‌یکی انجام شوند، این گزینه را خاموش کنید.';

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
  String get startup_failed => 'راه‌اندازی Mangayomi کامل نشد';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع بدون نتیجه',
      one: '1 منبع بدون نتیجه',
    );
    return '$_temp0';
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
      'مجموعه‌های جدید را اضافه می‌کند و موارد منطبق را به‌روزرسانی می‌نماید. هیچ چیز از کتابخانه فعلی شما حذف نمی‌شود.';

  @override
  String get import_mode_replace => 'جایگزینی';

  @override
  String get import_mode_replace_subtitle =>
      'کل کتابخانه فعلی شما را حذف کرده و آن را با این فایل پشتیبان جایگزین می‌کند.';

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
      'این فایل پشتیبان شامل دسته‌هایی است که از قبل در کتابخانه شما وجود دارند. برای ادغام مجموعه‌های ورودی در دسته موجود، گزینه نگه‌داری را انتخاب کنید، یا با حذف آن، مجموعه‌ها را بدون دسته بگذارید.';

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
    return 'تعداد $newSeries مجموعه جدید، $updatedSeries مجموعه موجود به‌روزرسانی خواهند شد و $newChapters فصل جدید اضافه می‌شود. هیچ موردی از کتابخانه فعلی شما حذف نخواهد شد.';
  }

  @override
  String get import_summary_confirm => 'وارد کردن';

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
    return 'تعداد $newSeries مجموعه جدید وارد شد، $updatedSeries مورد موجود به‌روزرسانی شد و $newChapters فصل جدید اضافه گردید.';
  }

  @override
  String get roll_back => 'بازگشت به عقب';

  @override
  String get roll_back_confirm_message =>
      'این کار کتابخانه شما را به تصویر فوری ایمنی که درست قبل از این تغییر گرفته شده بود بازیابی می‌کند و تمام تغییرات اعمال‌شده را لغو می‌نماید.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'به تصویر فوری پیش از تغییر بازگردانده شد.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'در حال بازیابی کتابخانه شما…';

  @override
  String get roll_back_last_change => 'بازگشت به آخرین تغییر';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'تصویر فوری از $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'تعداد $count تغییر اخیر برای بازگشت به عقب موجود است';
  }

  @override
  String get delete_source_title => 'حذف یک منبع و مانگاهای آن';

  @override
  String get delete_source_subtitle =>
      'یک منبع را انتخاب کرده و تمام مانگاهای آن در کتابخانه را به همراه فصل‌ها، دانلودها، تاریخچه و پیگیری‌هایشان حذف کنید.';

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
    return 'این کار $mangaCount مانگا، $chapterCount فصل، $historyCount مورد تاریخچه و $updateCount مورد به‌روزرسانی را برای همیشه حذف می‌کند. پیوندهای پیگیری حفظ می‌شوند. این عمل تنها با بازگشت به عقب قابل بازگردانی است.';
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
    return 'تعداد $mangaCount مانگا از $sourceName حذف شد.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'ادغام مانگاهای تکراری';

  @override
  String get merge_manga_subtitle =>
      'مانگاهایی با عنوان یکسان در یک منبع را (مثلاً پس از ادغام منابع تکراری) پیدا کرده و در یکی ادغام می‌کند، بدون اینکه چیزی که می‌خواهید حفظ شود حذف گردد.';

  @override
  String get merge_manga_none_found => 'هیچ مانگای احتمالاً تکراری یافت نشد.';

  @override
  String get merge_manga_pick_title => 'مانگاهای احتمالاً تکراری';

  @override
  String get merge_manga_choose_primary_title =>
      'سایر موارد در کدام‌یک ادغام شوند؟';

  @override
  String get merge_manga_choose_primary_message =>
      'فصل‌ها، تاریخچه و پیگیری از سایر موارد در گزینه‌ای که انتخاب می‌کنید ادغام خواهند شد — هیچ چیز حذف نمی‌شود.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل',
      one: '1 فصل',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'ادغام';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'تعداد $count مانگای تکراری در $mangaName ادغام شد.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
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
  String get error_reports_empty =>
      'مشکلی رخ نداده است. خطاهایی که برنامه ثبت می‌کند در اینجا نگه‌داری می‌شوند تا بتوانید آن‌ها را گزارش دهید.';

  @override
  String get error_reports_likely_cause => 'علت احتمالی';

  @override
  String get error_reports_report => 'گزارش در GitHub';

  @override
  String get error_reports_banner_action => 'مشاهده';

  @override
  String get error_reports_copy => 'کپی';

  @override
  String get error_reports_copied => 'در کلیپ‌بورد کپی شد';

  @override
  String get error_reports_clear => 'پاک کردن';

  @override
  String get error_reports_extension_failure =>
      'این خطا از یک افزونه ناشی شده است، نه از Mangayomi. افزونه‌ها توسط گردانندگان مخزنی که این منبع را از آن نصب کرده‌اید نوشته و نگه‌داری می‌شوند، بنابراین رفع مشکل باید در آنجا انجام شود. نام منبع و آنچه در حال باز کردنش بودید، جزئیات مفیدی هستند که می‌توانید به آن‌ها ارائه دهید.';

  @override
  String get error_reports_already_reported => 'قبلاً گزارش شده است';

  @override
  String get error_reports_expected_failure =>
      'این مورد معمولاً مربوط به منبع یا شبکه است و نه برنامه: پیوندی که منقضی شده، سروری که از دسترس خارج شده یا اتصالی که قطع شده است. فقط در صورتی ارزش گزارش دارد که در منبعی رخ دهد که در جاهای دیگر کار می‌کند و این مشکل تکرار شود.';

  @override
  String get share_unavailable_copied =>
      'اشتراک‌گذاری در این پلتفرم در دسترس نیست، بنابراین در کلیپ‌بورد کپی شد.';

  @override
  String get onboarding_title => 'به Mangayomi خوش آمدید';

  @override
  String get onboarding_language_title => 'زبان خود را انتخاب کنید';

  @override
  String get onboarding_language_body =>
      'برنامه Mangayomi به این زبان نمایش داده می‌شود. می‌توانید بعداً آن را در بخش «ظاهر» تغییر دهید.';

  @override
  String get onboarding_nav_grouped_body =>
      'برای هر کتابخانه یک برگه جداگانه داشته باشید، یا آن‌ها را در یک برگه «کتابخانه» گروه‌بندی کنید؛ و به‌روزرسانی‌ها و تاریخچه را در یک برگه «فعالیت» قرار دهید.';

  @override
  String get onboarding_nav_grouped => 'برگه‌های گروه‌بندی‌شده';

  @override
  String get onboarding_nav_grouped_inside =>
      'هر برگه گروه‌بندی‌شده از بالای صفحه خود جابه‌جا می‌شود';

  @override
  String get onboarding_libraries_body =>
      'آنچه می‌خوانید و تماشا می‌کنید را انتخاب کنید. مواردی که انتخاب نکنید در نوار ناوبری قرار نمی‌گیرند، و می‌توانید بعداً آن را در بخش «ظاهر» تغییر دهید.';

  @override
  String get onboarding_nav_title => 'کتابخانه‌های شما';

  @override
  String get onboarding_nav_split => 'یک برگه برای هر کدام';

  @override
  String get onboarding_next => 'بعدی';

  @override
  String get onboarding_restore => 'بازیابی فایل پشتیبان';

  @override
  String get onboarding_or_local => 'یا از فایل‌هایی که دارید استفاده کنید';

  @override
  String get onboarding_local_folder => 'افزودن یک پوشه';

  @override
  String onboarding_local_existing(num count) {
    return 'تعداد $count پوشه از قبل تنظیم شده است';
  }

  @override
  String get onboarding_local_any_type =>
      'مانگا، انیمه و رمان همگی کار می‌کنند. هر عنوان بر اساس محتوای درونی‌اش به کتابخانه مناسب می‌رود.';

  @override
  String get onboarding_local_scanning => 'در حال اسکن پوشه';

  @override
  String onboarding_local_found(num count) {
    return 'تعداد $count عنوان یافت شد';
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
      'برنامه Mangayomi به‌خودی‌خود هیچ منبعی ندارد. یک مخزن اضافه کنید تا افزونه‌های موجود در آن برای نصب و مرور در دسترس قرار گیرند.';

  @override
  String get onboarding_add => 'افزودن مخزن';

  @override
  String get onboarding_skip => 'فعلاً صرف‌نظر شود';

  @override
  String get onboarding_continue => 'ادامه';

  @override
  String get onboarding_later =>
      'می‌توانید بعداً در «تنظیمات ← مرور» یکی اضافه کنید.';

  @override
  String get onboarding_replay => 'نمایش صفحه خوش‌آمدگویی';

  @override
  String get onboarding_replay_subtitle =>
      'صفحه اجرای اولیه را دوباره باز می‌کند، همان صفحه‌ای که در نصب تازه برنامه نشان داده می‌شود.';

  @override
  String get missing_source_check_title => 'بررسی منابع مفقود';

  @override
  String get missing_source_check_subtitle =>
      'یافتن مواردی از کتابخانه که افزونه آن‌ها نصب نشده است — بازیابی یک فایل پشتیبان ممکن است مواردی را باقی بگذارد که به منبعی اشاره دارند که هرگز روی این دستگاه نصب نکرده‌اید.';

  @override
  String get missing_source_check_none_found =>
      'منبع همه موارد کتابخانه نصب شده است.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع مفقود است',
      one: '1 منبع مفقود است',
    );
    return '$_temp0';
  }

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
      one: '1 منبع',
    );
    return 'شما $_temp0 برای این مورد دارید، اما فقط منابع سنجاق‌شده جستجو می‌شوند.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'یکی را سنجاق کنید، یا «فقط منابع سنجاق‌شده گنجانده شوند» را در تنظیمات مرور خاموش کنید.';

  @override
  String get global_search_all_nsfw =>
      'تمام منابعی که برای این مورد دارید با برچسب NSFW مشخص شده‌اند و پنهان هستند.';

  @override
  String get global_search_all_nsfw_hint =>
      'منابع NSFW را در تنظیمات مرور روشن کنید تا در آن‌ها جستجو شود.';

  @override
  String get missing_source_check_result_message =>
      'این موارد کتابخانه به منبعی اشاره دارند که روی این دستگاه نصب نشده است. روی یکی ضربه بزنید تا به یک منبع نصب‌شده منتقل شود، افزونه منطبق را نصب کنید، یا از «حذف یک منبع و مانگاهای آن» برای حذفشان استفاده نمایید.';

  @override
  String get related_titles => 'مرتبط';

  @override
  String get related_none => 'هیچ مورد مرتبطی برای این عنوان پیدا نشد.';

  @override
  String get relation_adaptation => 'اقتباس';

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
      'صرف‌نظر از به‌روزرسانی زمان‌بندی‌شده هنگام استفاده از اینترنت همراه.';

  @override
  String get library_update_restrictions => 'صرف‌نظر هنگام به‌روزرسانی';

  @override
  String get library_update_skip_completed => 'مجموعه‌های کامل‌شده';

  @override
  String get library_update_skip_unread =>
      'مجموعه‌های دارای فصل‌های خوانده‌نشده';

  @override
  String get library_update_skip_not_started => 'مجموعه‌های شروع‌نشده';

  @override
  String get library_update_restrictions_subtitle =>
      'روی همه به‌روزرسانی‌های کتابخانه اعمال می‌شود. دسته‌هایی که برای رد کردن به‌روزرسانی‌ها تنظیم شده‌اند نیز هنگام به‌روزرسانی کل کتابخانه کنار گذاشته می‌شوند.';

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
  String get share_backup_file => 'اشتراک‌گذاری فایل پشتیبان Mangayomi';

  @override
  String get close => 'بستن';

  @override
  String get migrate_source => 'مهاجرت منبع';

  @override
  String get cloudflare_bypass_proxy => 'پروکسی دور زدن Cloudflare';

  @override
  String get custom_doh_url => 'نشانی URL سفارشی DoH';

  @override
  String get custom_doh_url_helper =>
      'باید یک نقطه پایانی https DoH (JSON) باشد';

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
  String get bookmark => 'نشانک';

  @override
  String get remove_bookmark => 'حذف نشانک';

  @override
  String get previous_chapter => 'فصل قبلی';

  @override
  String get pin => 'سنجاق کردن';

  @override
  String get unpin => 'Unpin';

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
  String get set_as_default => 'تنظیم به‌عنوان پیش‌فرض';

  @override
  String get change_display_mode => 'تغییر حالت نمایش';

  @override
  String get back_to_results => 'بازگشت به نتایج';

  @override
  String get activity => 'فعالیت';

  @override
  String get group_nav_destinations => 'گروه‌بندی ناوبری';

  @override
  String get group_nav_destinations_subtitle =>
      'یک برگهٔ «کتابخانه» با تعویض‌کننده برای مانگا، انیمه و رمان، و یک برگهٔ «فعالیت» برای به‌روزرسانی‌ها و تاریخچه';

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
  String get current_episode => 'Current episode';

  @override
  String get series => 'مجموعه';

  @override
  String get chapters_read => 'فصل‌های خوانده‌شده';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'جستجوی تنظیمات';

  @override
  String get search_settings_hint =>
      'نام یک تنظیم یا کلمه‌ای از توضیحات آن را بنویسید';

  @override
  String reading_mode_for(String name) {
    return 'حالت خواندن برای $name';
  }

  @override
  String default_is(String name) {
    return 'پیش‌فرض: $name';
  }

  @override
  String get use_default => 'استفاده از پیش‌فرض';

  @override
  String get is_the_default => 'این حالت خواندن پیش‌فرض شما است';

  @override
  String get page_layout => 'چیدمان صفحه و بزرگ‌نمایی';

  @override
  String get reader_section_mode_summary =>
      'حالت پیش‌فرض، مقیاس، پس‌زمینه، پیش‌بارگذاری، تمام‌صفحه';

  @override
  String get reader_section_layout_summary =>
      'صفحه‌های عریض، صفحه‌های دوتایی، بزرگ‌نمایی افقی';

  @override
  String get reader_section_navigation_summary =>
      'ناحیه‌های ضربه، چیدمان، پنهان‌کردن منو، چشمک صفحه';

  @override
  String get reader_section_swipe_summary =>
      'عملکرد کشیدن انگشت روی یک فصل در فهرست';

  @override
  String get all_reader_settings => 'همهٔ تنظیمات خواننده';

  @override
  String get undo => 'واگرد';

  @override
  String get removed_from_history => 'از تاریخچه حذف شد';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل جدید',
      one: '1 فصل جدید',
    );
    return '$_temp0';
  }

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
    return 'قسمت بعدی در $seconds s';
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
      'یک مجموعه را در «مرور» پیدا کرده و به کتابخانهٔ خود اضافه کنید.';

  @override
  String get more_filters => 'فیلترهای بیشتر';

  @override
  String get resume_all_downloads => 'ادامهٔ همهٔ دانلودها';

  @override
  String get download_failed => 'ناموفق';

  @override
  String get download_all => 'دانلود همه';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل در صف',
      one: '1 فصل در صف',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return '$count مورد انتخاب شد';
  }

  @override
  String get settings_general_summary => 'زبان، به‌روزرسانی‌های کتابخانه، شبکه';

  @override
  String get settings_appearance_summary => 'تم، پالت رنگ، ناوبری، قلم';

  @override
  String get settings_novel_reader_summary =>
      'قلم، رنگ صفحه، تبدیل متن به گفتار';

  @override
  String get settings_player_summary => 'پخش، زیرنویس، صدا، رمزگشا';

  @override
  String get settings_downloads_summary =>
      'محل ذخیره، فقط Wi-Fi، دانلودهای همزمان';

  @override
  String get settings_tracking_summary =>
      'سرویس‌های MyAnimeList، AniList، Kitsu و موارد دیگر';

  @override
  String get settings_syncing_summary =>
      'همگام نگه‌داشتن پیشرفت خود روی سرور شخصی';

  @override
  String get settings_browse_summary => 'افزونه‌ها، مخازن، منابع';

  @override
  String get settings_security_summary => 'قفل برنامه';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary => 'نسخه، به‌روزرسانی‌ها، گزارش‌های خطا';

  @override
  String minutes_left(int minutes) {
    return 'حدود $minutes min باقی‌مانده';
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
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'کد زبان ناشناخته: $codes';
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
    return 'آیا $n مورد و تاریخچهٔ آن‌ها حذف شوند؟ این کار غیرقابل‌بازگشت است.';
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
  String get update_later => 'بعداً';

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
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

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
      other: '$count مورد به‌روزرسانی نشد',
      one: '1 مورد به‌روزرسانی نشد',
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
      other: '$count مورد پیگیری شد',
      one: '1 مورد پیگیری شد',
      zero: 'هنوز موردی پیگیری نشده است',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'هیچ سرویس پیگیری متصل نیست';

  @override
  String get no_tracker_connected_message =>
      'برای مشاهدهٔ فهرست‌های یک سرویس در اینجا، در «تنظیمات ← پیگیری» وارد آن شوید.';

  @override
  String get edit_metadata => 'ویرایش متادیتا';

  @override
  String get group_modes => 'حالت‌ها';

  @override
  String get group_app => 'برنامه';

  @override
  String get group_sources_services => 'منابع و سرویس‌ها';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منبع',
      one: '1 منبع',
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
  String get group_explore => 'کاوش';

  @override
  String get explore_recommendations_subtitle => 'عناوین مشابه این عنوان';

  @override
  String get explore_related_subtitle =>
      'اقتباس‌ها، نسخه‌های فرعی و سایر نسخه‌ها';

  @override
  String get explore_watch_order_subtitle => 'ترتیب تماشای کل داستان';

  @override
  String get explore_sequels_subtitle =>
      'قسمت‌های بعدی، برگرفته از سرویس پیگیری شما';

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
  String get obsolete => 'منسوخ‌شده';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'هر $n روز',
      one: 'هر روز',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'بدون تخمین';

  @override
  String get group_reading => 'خواندن';

  @override
  String get group_reading_watching => 'خواندن و تماشا';

  @override
  String get novel_reader => 'خوانندهٔ رمان';

  @override
  String get all_languages => 'همهٔ زبان‌ها';

  @override
  String get calendar_format_month => 'ماه';

  @override
  String get calendar_format_two_weeks => '۲ هفته';

  @override
  String get calendar_format_week => 'هفته';

  @override
  String get read_count => 'خوانده‌شده';

  @override
  String get watched_count => 'تماشاشده';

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
  String get shortcut_press_key => 'یک کلید را فشار دهید…';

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
  String get track_change_match => 'تغییر تطبیق';

  @override
  String get track_remove => 'توقف پیگیری';

  @override
  String get track_remove_local_msg =>
      'وضعیت، پیشرفت، امتیاز و تاریخ‌ها از این دستگاه حذف می‌شوند.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'مورد در $tracker باقی می‌ماند: اینجا فقط پیوند آن با این مجموعه حذف می‌شود.';
  }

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
  String get device_sync_summary =>
      'بدون نیاز به سرور: یکی از دستگاه‌هایتان میزبان می‌شود و بقیه با آن جفت می‌شوند';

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
      'با دستگاهی که میزبان همگام‌سازی است جفت شوید. کد QR آن در بخش «افزودن دستگاه» روی همان دستگاه است.';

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
  String get device_sync_unreachable =>
      'دسترسی به میزبان ممکن نشد. هر دو دستگاه باید در یک شبکه باشند.';

  @override
  String get device_sync_invite_info =>
      'روی دستگاه دیگر، تنظیمات ← همگام‌سازی ← همگام‌سازی بین دستگاه‌های شما را باز کنید و این کد را اسکن کنید، یا پیوند را بچسبانید. فقط یک بار و به مدت 5 دقیقه کار می‌کند.';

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
  String get device_sync_stop_host_title => 'میزبانی متوقف شود؟';

  @override
  String get device_sync_stop_host_message =>
      'دستگاه‌های دیگرتان تا زمانی که دوباره روشن شود نمی‌توانند همگام شوند. آنچه میزبان ذخیره کرده روی این دستگاه می‌ماند.';

  @override
  String get device_sync_scan_hint =>
      'دوربین را به سمت کد QR روی میزبان بگیرید';

  @override
  String sync_refused(String what) {
    return 'همگام‌سازی به دلیل $what رد شد. Mangayomi و سرور همگام‌سازی را به‌روزرسانی کنید و دوباره تلاش کنید.';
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
