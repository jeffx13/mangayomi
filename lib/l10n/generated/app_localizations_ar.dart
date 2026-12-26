// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get library => 'المكتبة';

  @override
  String get updates => 'التحديثات';

  @override
  String get history => 'السجل';

  @override
  String get browse => 'تصفح';

  @override
  String get more => 'المزيد';

  @override
  String get show_more => 'عرض المزيد';

  @override
  String get show_less => 'عرض أقل';

  @override
  String get open_random_entry => 'فتح عنوان عشوائي';

  @override
  String get import => 'استيراد';

  @override
  String get open_video_files => 'فتح ملفات فيديو';

  @override
  String get filter => 'تصفية';

  @override
  String get ignore_filters => 'تجاهل عوامل التصفية';

  @override
  String get downloaded => 'منزَّل';

  @override
  String get unread => 'غير مقروء';

  @override
  String get unwatched => 'لم يشاهد';

  @override
  String get started => 'بدأ';

  @override
  String get bookmarked => 'بإشارة مرجعية';

  @override
  String get sort => 'ترتيب';

  @override
  String get alphabetically => 'أبجدياً';

  @override
  String get last_read => 'آخر قراءة';

  @override
  String get last_watched => 'آخر مشاهدة';

  @override
  String get last_update_check => 'آخر فحص للتحديثات';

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
          'أنت على وشك حذف جميع $entryTypePlural لهذا العنوان من المكتبة (العدد: $count).',
      many:
          'أنت على وشك حذف جميع $entryTypePlural لهذا العنوان من المكتبة (العدد: $count).',
      few:
          'أنت على وشك حذف جميع $entryTypePlural لهذا العنوان من المكتبة (العدد: $count).',
      two:
          'أنت على وشك حذف جميع $entryTypePlural لهذا العنوان من المكتبة (العدد: $count).',
      one: 'أنت على وشك حذف آخر $entryType لهذا العنوان من المكتبة.',
      zero:
          'أنت على وشك حذف جميع $entryTypePlural لهذا العنوان من المكتبة (العدد: $count).',
    );
    return '$_temp0\nسيؤدي هذا أيضًا إلى إزالة العنوان من مكتبتك.\n\nملاحظة: لن تُحذف الملفات نفسها.';
  }

  @override
  String get chapter => 'فصل';

  @override
  String get episode => 'حلقة';

  @override
  String get unread_count => 'عدد غير المقروء';

  @override
  String get unwatched_count => 'عدد غير المشاهد';

  @override
  String get latest_chapter => 'أحدث فصل';

  @override
  String get latest_episode => 'الحلقة الأخيرة';

  @override
  String get date_added => 'تاريخ الإضافة';

  @override
  String get display => 'عرض';

  @override
  String get display_mode => 'وضع العرض';

  @override
  String get compact_grid => 'شبكة مضغوطة';

  @override
  String get compression_level => 'مستوى الضغط';

  @override
  String compression_info(Object level) {
    return 'كلما زاد الضغط، قل حجم ملف النسخة الاحتياطية، ولكنه يستهلك المزيد من المعالج. الافتراضي: $level';
  }

  @override
  String get comfortable_grid => 'شبكة مريحة';

  @override
  String get cover_only_grid => 'شبكة الغلاف فقط';

  @override
  String get list => 'قائمة';

  @override
  String get badges => 'شارات';

  @override
  String get downloaded_chapters => 'الفصول المنزَّلة';

  @override
  String get downloaded_episodes => 'الحلقات المنزَّلة';

  @override
  String get language => 'اللغة';

  @override
  String get tabs => 'التبويبات';

  @override
  String get show_category_tabs => 'إظهار تبويبات الفئة';

  @override
  String get show_numbers_of_items => 'إظهار عدد العناصر';

  @override
  String get other => 'آخر';

  @override
  String get show_continue_reading_buttons =>
      'إظهار أزرار الاستمرار في القراءة';

  @override
  String get show_continue_watching_buttons => 'إظهار أزرار المتابعة';

  @override
  String get empty_library => 'مكتبة فارغة';

  @override
  String get search => 'بحث';

  @override
  String get no_recent_updates => 'لا تحديثات حديثة';

  @override
  String get remove_everything => 'إزالة كل شيء';

  @override
  String get read_again => 'القراءة مرة أخرى';

  @override
  String get watch_again => 'المشاهدة مرة أخرى';

  @override
  String remove_history_msg(String tab) {
    return 'إزالة سجل علامة التبويب $tab؟ تحتفظ علامات التبويب الأخرى بسجلاتها.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'إزالة تحديثات علامة التبويب $tab؟ تحتفظ علامات التبويب الأخرى بتحديثاتها.';
  }

  @override
  String get ok => 'حسنًا';

  @override
  String get done => 'تم';

  @override
  String get cancel => 'إلغاء';

  @override
  String get remove => 'إزالة';

  @override
  String get last_used => 'آخر استخدام';

  @override
  String get pinned => 'مثبت';

  @override
  String get sources => 'المصادر';

  @override
  String get install => 'تثبيت';

  @override
  String get update => 'تحديث';

  @override
  String update_named(String name) {
    return 'تحديث $name';
  }

  @override
  String get latest => 'الأحدث';

  @override
  String get extensions => 'الإضافات';

  @override
  String get no_extension_repositories => 'لا يوجد مستودع إضافات بعد';

  @override
  String get add_repository => 'إضافة مستودع';

  @override
  String get no_extensions_listed => 'لا توجد إضافات لعرضها';

  @override
  String get manage_repositories => 'المستودعات';

  @override
  String get migrate => 'تغيير المصدر';

  @override
  String get mass_migration_title => 'تغيير المصدر للجميع';

  @override
  String get mass_migration_leave_title => 'إيقاف تغيير المصادر؟';

  @override
  String get mass_migration_leave_msg =>
      'العناوين التي تغيّر مصدرها تبقى كذلك، والباقي يبقى كما هو.';

  @override
  String get mass_migration_preview_items => 'اختر العناوين';

  @override
  String get mass_migration_destination_source => 'المصدر الجديد';

  @override
  String get mass_migration_no_library_items => 'لا عناوين في مكتبتك';

  @override
  String get mass_migration_no_destination_sources =>
      'لا توجد مصادر أخرى مثبتة.';

  @override
  String get mass_migration_installed => 'تم التثبيت';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      one: 'عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'اختر المصدر الجديد';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'البحث عن مطابقات في $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'العنوان $current من $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'المطابقات حتى الآن: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'لا يوجد تطابق: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'مراجعة المطابقات لـ $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'المطابقات التي تم العثور عليها: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'لا توجد مطابقات: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'المحدد للتغيير: $count';
  }

  @override
  String get mass_migration_finish_review => 'إنهاء المراجعة';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'تغيير مصدر $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'جارٍ التغيير إلى $source';
  }

  @override
  String get mass_migration_no_items_selected => 'لم يتم تحديد أي عنوان.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'جارٍ تغيير العنوان $current من $total';
  }

  @override
  String get mass_migration_complete => 'تم تغيير المصادر';

  @override
  String get mass_migration_complete_success_message =>
      'صار لكل العناوين المحددة مصدرها الجديد.';

  @override
  String get mass_migration_complete_partial_message =>
      'تم، لكن بعض العناوين تحتاج إلى مراجعة.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source ← $destination';
  }

  @override
  String get mass_migration_processed => 'تمت المعالجة';

  @override
  String get mass_migration_matched => 'متطابق';

  @override
  String get mass_migration_migrated => 'تم تغييرها';

  @override
  String get mass_migration_skipped => 'تم التخطي';

  @override
  String get mass_migration_failed => 'فشل';

  @override
  String get mass_migration_failed_items => 'عناوين فشلت';

  @override
  String get mass_migration_exit => 'تم';

  @override
  String get mass_migration_no_destination_match =>
      'لم يتم العثور على تطابق في الوجهة';

  @override
  String get mass_migration_no_destination_chapters =>
      'المصدر الجديد لا يحتوي على فصول، لذا لا يمكن تغيير مصدر هذا العنوان.';

  @override
  String get mass_migration_no_destination_episodes =>
      'المصدر الجديد لا يحتوي على حلقات، لذا لا يمكن تغيير مصدر هذا العنوان.';

  @override
  String mass_migration_query(Object query) {
    return 'الاستعلام: $query';
  }

  @override
  String get mass_migration_skip => 'تخطي';

  @override
  String get mass_migration_loading => 'جاري التحميل...';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get mass_migration_choose_another_result => 'اختر نتيجة أخرى';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'و $count أكثر...';
  }

  @override
  String get mass_migration_unknown_title => 'عنوان غير معروف';

  @override
  String get mass_migration_unknown_match => 'تطابق غير معروف';

  @override
  String get mass_migration_unknown_source => 'مصدر غير معروف';

  @override
  String get migrate_confirm => 'تغيير المصدر؟';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters، أحدثها: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'لديك: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'لديك: $count، وصلت القراءة إلى $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تغيير المصدر يحذف تنزيلات العناوين القديمة.',
      one: 'تغيير المصدر يحذف تنزيلات العنوان القديم.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'ستُفقد الإشارات المرجعية والتظليلات والملاحظات في $chapters غير المدرجة هناك.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'الحلقات $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'الفصول $first–$last';
  }

  @override
  String get clean_database => 'تنظيف قاعدة البيانات';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: 'أُزيل $x إدخال',
      many: 'أُزيل $x إدخالًا',
      few: 'أُزيلت $x إدخالات',
      two: 'أُزيل إدخالان',
      one: 'أُزيل إدخال واحد',
    );
    return 'تم تنظيف قاعدة البيانات! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'يزيل العناوين غير الموجودة في المكتبة مع سجلها. تبقى الملفات المحلية.';

  @override
  String get incognito_mode => 'وضع التخفي';

  @override
  String get incognito_mode_description => 'يوقف سجل القراءة';

  @override
  String mode_turned_off(String mode) {
    return 'تم إيقاف «$mode»';
  }

  @override
  String get downloaded_only => 'المنزَّلة فقط';

  @override
  String get downloaded_only_description =>
      'عرض العناوين المنزّلة فقط في مكتبتك';

  @override
  String get download_queue => 'قائمة انتظار التنزيل';

  @override
  String get categories => 'الفئات';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get stats_days => 'الأيام';

  @override
  String get stats_week => 'أسبوع';

  @override
  String get stats_month => 'شهر';

  @override
  String get stats_year => 'سنة';

  @override
  String get stats_this_week => 'هذا الأسبوع';

  @override
  String get stats_week_figure => 'هذا الأسبوع';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      few: '$count أيام',
      two: 'يومان',
      one: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'هذا الشهر';

  @override
  String get stats_this_year => 'هذه السنة';

  @override
  String get stats_in_a_row => 'على التوالي';

  @override
  String get stats_words_saved => 'كلمات محفوظة';

  @override
  String get stats_minutes_a_day => 'الدقائق في اليوم';

  @override
  String get stats_hours_a_month => 'الساعات في الشهر';

  @override
  String stats_counted_since(String date) {
    return 'يُحسب منذ $date. لا يُعرف شيء مما قبله.';
  }

  @override
  String get stats_nothing => 'لا شيء قُرئ أو شوهد';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString حرف',
      few: '$countString أحرف',
      two: 'حرفان',
      one: '$countString حرف',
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
      other: '$countString كلمة',
      few: '$countString كلمات',
      two: 'كلمتان',
      one: '$countString كلمة',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'كتاب صوتي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get about => 'حول';

  @override
  String get open_source_licenses => 'التراخيص مفتوحة المصدر';

  @override
  String get open_source_licenses_subtitle =>
      'الحزم التي بُنيت بها Tabiyomi وتراخيصها';

  @override
  String get open_source_licenses_empty => 'لا تتوفر معلومات عن التراخيص.';

  @override
  String get help => 'مساعدة';

  @override
  String get no_downloads => 'لا توجد تنزيلات';

  @override
  String get edit_categories => 'تحرير الفئات';

  @override
  String get add => 'إضافة';

  @override
  String get add_category => 'إضافة فئة';

  @override
  String get update_these_titles => 'تحديث هذه العناوين';

  @override
  String get show_in_the_library => 'إظهار في المكتبة';

  @override
  String get all_categories => 'كل الفئات';

  @override
  String get all_categories_hint => 'الترتيب والإضافة والحذف';

  @override
  String category_hidden(String name) {
    return 'تم إخفاء «$name»';
  }

  @override
  String get name => 'اسم';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'الرابط';

  @override
  String get add_category_error_exist => 'فئة بهذا الاسم موجودة بالفعل!';

  @override
  String get delete_category => 'حذف الفئة';

  @override
  String delete_category_msg(Object name) {
    return 'هل ترغب في حذف الفئة $name؟';
  }

  @override
  String get rename_category => 'إعادة تسمية الفئة';

  @override
  String get general => 'عام';

  @override
  String get app_language => 'لغة التطبيق';

  @override
  String get default_subtitle_language => 'لغة الترجمة الافتراضية';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get dark_mode => 'الوضع المظلم';

  @override
  String get follow_system_theme => 'مطابقة الجهاز';

  @override
  String get on => 'مفعل';

  @override
  String get off => 'معطل';

  @override
  String get pure_black_dark_mode => 'أسود خالص';

  @override
  String get tint_surfaces_with_palette => 'تلوين الخلفيات';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'يلوّن الخلفيات والبطاقات والأشرطة أيضًا، لا الأزرار فقط';

  @override
  String get timestamp => 'التواريخ';

  @override
  String get relative_timestamp => 'التواريخ النسبية';

  @override
  String get relative_timestamp_short => 'قصير (اليوم، أمس)';

  @override
  String get relative_timestamp_long => 'طويل (منذ 3 أيام)';

  @override
  String get date_format => 'تنسيق التاريخ';

  @override
  String get reader => 'القارئ';

  @override
  String get refresh => 'تحديث';

  @override
  String get reader_subtitle => 'العرض والصفحات وعناصر التحكم والفصول';

  @override
  String get reading_mode_vertical => 'عمودي';

  @override
  String get reading_mode_left_to_right => 'من اليسار إلى اليمين';

  @override
  String get reading_mode_right_to_left => 'من اليمين إلى اليسار';

  @override
  String get reading_mode_vertical_continuous => 'عمودي مستمر';

  @override
  String get reading_mode_webtoon => 'ويبتون';

  @override
  String get double_tap_animation_speed => 'سرعة النقر المزدوج';

  @override
  String get double_tap => 'نقر مزدوج';

  @override
  String get zoom => 'تكبير';

  @override
  String get panel_by_panel => 'لوحة تلو لوحة';

  @override
  String get sharpen_pages => 'توضيح الصفحات الباهتة';

  @override
  String get normal => 'عادي';

  @override
  String get fast => 'سريع';

  @override
  String get no_animation => 'بدون رسوم متحركة';

  @override
  String get animate_page_transitions => 'تحريك انتقالات الصفحة';

  @override
  String get crop_borders => 'قص الحواف';

  @override
  String get downloads => 'التنزيلات';

  @override
  String get download_location => 'موقع التنزيل';

  @override
  String get custom_location => 'موقع مخصص';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'على الـ iPad',
      'other': 'على الـ iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'عبر Wi-Fi فقط';

  @override
  String get save_as_cbz_archive => 'حفظ كأرشيف CBZ';

  @override
  String get delete_download_after_reading =>
      'حذف التنزيل بعد القراءة أو المشاهدة';

  @override
  String get delete_after_reading_slot => 'الفصل أو الحلقة المراد حذفها';

  @override
  String get delete_after_reading_last => 'ما قُرئ أو شوهد للتو';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قبله بـ$n فصل أو حلقة',
      many: 'قبله بـ$n فصلًا أو حلقة',
      few: 'قبله بـ$n فصول أو حلقات',
      two: 'قبله بفصلين أو حلقتين',
      one: 'قبله بفصل أو حلقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'الاحتفاظ ببعض الفصول أو الحلقات المنتهية يتيح لك العودة إليها دون اتصال.';

  @override
  String get delete_bookmarked_after_reading =>
      'حذف الفصول والحلقات ذات الإشارة المرجعية أيضًا';

  @override
  String get auto_download => 'التنزيل التلقائي';

  @override
  String get download_new_chapters => 'تنزيل الفصول الجديدة';

  @override
  String get download_new_chapters_subtitle =>
      'بعد تحديث المكتبة، أضف إلى قائمة الانتظار الفصول الجديدة غير المقروءة للسلاسل الموجودة في المكتبة';

  @override
  String get download_new_chapters_included => 'هذه الفئات فقط';

  @override
  String get download_new_chapters_excluded => 'باستثناء هذه الفئات';

  @override
  String get download_new_chapters_all_categories => 'جميع الفئات';

  @override
  String get download_ahead => 'التنزيل مسبقاً أثناء القراءة';

  @override
  String get download_ahead_subtitle =>
      'أثناء قراءة فصل محمّل من سلسلة في المكتبة، قم بتنزيل الفصول غير المقروءة التالية.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الـ$n فصل التالية',
      many: 'الـ$n فصلًا التالية',
      few: 'الفصول الـ$n التالية',
      two: 'الفصلان التاليان',
      one: 'الفصل التالي',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'التنزيل مسبقًا أثناء المشاهدة';

  @override
  String get download_ahead_watching_subtitle =>
      'أثناء مشاهدة حلقة منزَّلة من مسلسل في المكتبة، تُنزَّل الحلقات التالية غير المشاهدة.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الـ$n حلقة التالية',
      many: 'الـ$n حلقة التالية',
      few: 'الحلقات الـ$n التالية',
      two: 'الحلقتان التاليتان',
      one: 'الحلقة التالية',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'التنزيلات المتزامنة';

  @override
  String get only_include_pinned_sources => 'تضمين المصادر المثبتة فقط';

  @override
  String get nsfw_sources => 'مصادر البالغين (+18)';

  @override
  String get nsfw_sources_show => 'إظهار في قوائم المصادر والإضافات';

  @override
  String get nsfw_sources_info =>
      'هذا لا يمنع الإضافات غير الرسمية أو المصنفة بشكل غير صحيح من عرض محتوى NSFW (18+) داخل التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get check_for_update => 'التحقق من التحديثات';

  @override
  String get release_notes => 'ملاحظات الإصدار';

  @override
  String get logs_on => 'تفعيل التسجيل';

  @override
  String get share_app_logs => 'مشاركة سجلات التطبيق';

  @override
  String get no_app_logs => 'لا يتوفر ملف logs.txt!';

  @override
  String get failed => 'فشل!';

  @override
  String n_days_ago(Object days) {
    return 'منذ $days أيام';
  }

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get a_week_ago => 'منذ أسبوع';

  @override
  String get next_week => 'الأسبوع القادم';

  @override
  String get add_to_library => 'إضافة إلى المكتبة';

  @override
  String get completed => 'مكتمل';

  @override
  String get ongoing => 'جاري';

  @override
  String get on_hiatus => 'في فترة توقف';

  @override
  String get canceled => 'ملغى';

  @override
  String get publishing_finished => 'انتهاء النشر';

  @override
  String get unknown => 'غير معروف';

  @override
  String get error => 'خطأ';

  @override
  String error_with_message(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get no_pages_available => 'خطأ: لا توجد صفحات متاحة';

  @override
  String get set_categories => 'ضبط الفئات';

  @override
  String get edit => 'تحرير';

  @override
  String get in_library => 'في المكتبة';

  @override
  String get filter_scanlator_groups => 'تصفية مجموعات المترجمين';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get source_title => 'عنوان المصدر';

  @override
  String get create_extension => 'إنشاء إضافة';

  @override
  String get developer_mode => 'وضع المطور';

  @override
  String get developer_mode_subtitle =>
      'إظهار أدوات مطور الإضافات (إنشاء إضافة، تعديل الكود)';

  @override
  String get choose_extension_language => 'اختر لغة الإضافة';

  @override
  String get lang => 'اللغة';

  @override
  String get base_url => 'الرابط الأساسي';

  @override
  String get api_url_optional => 'رابط API (اختياري)';

  @override
  String get icon_url => 'رابط الأيقونة';

  @override
  String get source_icon_url => 'رابط أيقونة المصدر';

  @override
  String get notes => 'ملاحظات';

  @override
  String get extension_name_example => 'مثال: myAnime';

  @override
  String get language_code_example => 'مثال: ar';

  @override
  String get base_url_example => 'مثال: https://example.com';

  @override
  String get api_url_example => 'مثال: https://api.example.com';

  @override
  String get extension_notes_example => 'مثال: هذه الإضافة تتطلب تسجيل الدخول';

  @override
  String get type => 'النوع';

  @override
  String get target => 'الهدف';

  @override
  String get source_type_single => 'مفرد';

  @override
  String get source_type_multi => 'متعدد';

  @override
  String get source_type_torrent => 'تورنت';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS مجمع لـ LNReader';

  @override
  String get source_created_successfully => 'تم إنشاء المصدر بنجاح';

  @override
  String get source_updated_successfully => 'تم تحديث المصدر';

  @override
  String get source_already_exists => 'المصدر موجود بالفعل';

  @override
  String get error_when_creating_source => 'خطأ أثناء إنشاء المصدر';

  @override
  String get error_when_updating_source => 'خطأ أثناء تحديث المصدر';

  @override
  String get cookies_deleted => 'تم حذف ملفات تعريف الارتباط!';

  @override
  String get delete_all_cookies => 'حذف جميع ملفات تعريف الارتباط';

  @override
  String get chapter_number => 'رقم الفصل';

  @override
  String get episode_number => 'رقم الحلقة';

  @override
  String get share => 'مشاركة';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فصل',
      many: '$n فصلًا',
      few: '$n فصول',
      two: 'فصلان',
      one: 'فصل واحد',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل مفقود',
      many: '$count فصلًا مفقودًا',
      few: '$count فصول مفقودة',
      two: 'فصلان مفقودان',
      one: 'فصل واحد مفقود',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'لا يوجد وصف';

  @override
  String get resume => 'استئناف';

  @override
  String get read => 'قراءة';

  @override
  String get watch => 'مشاهدة';

  @override
  String get popular => 'شائع';

  @override
  String get open_in_browser => 'فتح في المتصفح';

  @override
  String get clear_cookie => 'مسح الكوكي';

  @override
  String get show_page_number => 'عرض رقم الصفحة';

  @override
  String get from_library => 'من المكتبة';

  @override
  String get downloaded_chapter => 'الفصل المنزَّل';

  @override
  String get all_pages => 'كل الصفحات';

  @override
  String page(Object page) {
    return 'الصفحة $page';
  }

  @override
  String get global_search => 'البحث في كل المصادر';

  @override
  String get color_blend_level => 'شدة التلوين';

  @override
  String get accent_from_covers => 'ألوان من الأغلفة';

  @override
  String get accent_from_covers_subtitle =>
      'تأخذ أزرار العنوان وروابطه لون غلافه';

  @override
  String get own_color => 'لون مخصص';

  @override
  String get own_color_hue => 'تدرج اللون';

  @override
  String get own_color_lightness => 'السطوع';

  @override
  String get own_color_hex => 'رمز Hex';

  @override
  String get own_color_hex_help =>
      'ستة رموز: الأرقام من 0 إلى 9 والأحرف من A إلى F.';

  @override
  String get own_color_use => 'استخدام اللون';

  @override
  String get app_icon => 'الأيقونة';

  @override
  String get app_icon_failed => 'تعذّر تغيير الأيقونة';

  @override
  String get color_persimmon => 'كاكي';

  @override
  String get color_pine => 'صنوبري';

  @override
  String current(Object char) {
    return 'الحالي $char';
  }

  @override
  String finished(Object char) {
    return 'منتهي $char';
  }

  @override
  String next(Object char) {
    return 'التالي $char';
  }

  @override
  String previous(Object char) {
    return 'السابق $char';
  }

  @override
  String get no_result => 'لا نتائج';

  @override
  String settings_search_none(String query) {
    return 'لا يوجد إعداد يطابق «$query»';
  }

  @override
  String get send => 'إرسال';

  @override
  String get delete => 'حذف';

  @override
  String get start_downloading => 'ابدأ التنزيل الآن';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'تعذّر تنزيل $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'تم تنزيل $done، وفشل $failed';
  }

  @override
  String get waiting_for_wifi => 'في انتظار Wi-Fi';

  @override
  String get waiting_for_network => 'في انتظار الشبكة';

  @override
  String get downloads_wait_for_network =>
      'لا يوجد اتصال. تُستأنف التنزيلات عند عودته.';

  @override
  String get download_no_video => 'لم يُرجع المصدر أي فيديو قابل للتنزيل';

  @override
  String get download_source_timeout => 'لم يستجب المصدر في الوقت المناسب';

  @override
  String get cancel_all_downloads => 'إلغاء كل التنزيلات';

  @override
  String get cancel_all_downloads_msg =>
      'إلغاء كل تنزيل في قائمة الانتظار؟ سيُحذف ما حُفظ منها حتى الآن.';

  @override
  String get clear_failed_downloads => 'مسح الفاشلة';

  @override
  String get clear_failed_downloads_msg =>
      'إزالة التنزيلات الفاشلة من قائمة الانتظار؟';

  @override
  String update_check_failed(String reason) {
    return 'تعذّر البحث عن تحديثات: $reason';
  }

  @override
  String get retry_failed => 'إعادة محاولة الفاشلة';

  @override
  String get backup_created => 'تم إنشاء النسخة الاحتياطية';

  @override
  String backup_failed(String reason) {
    return 'فشل النسخ الاحتياطي: $reason';
  }

  @override
  String get backup_unrecognized =>
      'هذا الملف ليس نسخة احتياطية يمكن للتطبيق استعادتها.';

  @override
  String restore_failed(String reason) {
    return 'تعذّرت الاستعادة: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'استُعيدت النسخة الاحتياطية، لكنها لم تُزامَن بعد: $reason\nسترسلها المزامنة التالية.';
  }

  @override
  String get add_chapters => 'إضافة فصول';

  @override
  String get delete_chapters => 'الحذف من المكتبة؟';

  @override
  String get local_chapters_files_stay =>
      'لن تُحذف الملفات نفسها، لذا يمكن لإعادة الفحص أن تعيدها.';

  @override
  String get default0 => 'الافتراضي';

  @override
  String get total_chapters => 'مجموع الفصول';

  @override
  String get total_episodes => 'إجمالي الحلقات';

  @override
  String get import_files => 'ملفات';

  @override
  String get split_epub_chapters => 'تقسيم إلى فصول';

  @override
  String get split_epub_chapters_description =>
      'استيراد كل فصل EPUB كإدخال منفصل';

  @override
  String get dont_split_epub_chapters => 'عدم التقسيم';

  @override
  String get nothing_read_recently => 'لم يتم قراءة شيء مؤخراً';

  @override
  String get nothing_watched_recently => 'لم تشاهد شيئًا مؤخرًا';

  @override
  String get status => 'الحالة';

  @override
  String get not_started => 'لم يبدأ';

  @override
  String get score => 'التقييم';

  @override
  String get start_date => 'تاريخ البدء';

  @override
  String get finish_date => 'تاريخ الانتهاء';

  @override
  String get reading => 'قراءة';

  @override
  String get on_hold => 'معلق';

  @override
  String get dropped => 'متوقف';

  @override
  String get plan_to_read => 'خطط للقراءة';

  @override
  String get re_reading => 'إعادة القراءة';

  @override
  String get chapters => 'الفصول';

  @override
  String get add_tracker => 'إضافة تتبع';

  @override
  String get one_tracker => 'متتبع واحد';

  @override
  String n_tracker(Object n) {
    return '$n متتبعات';
  }

  @override
  String get tracking => 'تتبع';

  @override
  String get syncing => 'مزامنة';

  @override
  String get sync_starting => 'بدء المزامنة...';

  @override
  String get sync_finished => 'تم الانتهاء من المزامنة';

  @override
  String get sync_pair_anew => 'الاقتران مجددًا';

  @override
  String get sync_unpaired => 'لم يعد مقترنًا';

  @override
  String get sync_away_help =>
      'أبقِ الجهازين على الشبكة نفسها أو على Tailscale.';

  @override
  String get sync_away => 'تعذّر الوصول إلى المضيف';

  @override
  String get sync_with_this_device => 'مع مضيف هذا الجهاز';

  @override
  String sync_with_host(String server) {
    return 'مع المضيف على $server';
  }

  @override
  String get sync_never => 'لم تتم المزامنة بعد';

  @override
  String sync_last(String when) {
    return 'آخر مزامنة: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'تمت المزامنة في $time';
  }

  @override
  String get sync_failed => 'فشل المزامنة';

  @override
  String get sync_restore_in_progress =>
      'تم تخطي المزامنة — الاستعادة قيد التقدم';

  @override
  String sync_progress_percent(Object percent) {
    return 'جارٍ المزامنة… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'جارٍ المزامنة…';

  @override
  String get sync_button_sync => 'المزامنة الآن';

  @override
  String get sync_button_upload => 'رفع فقط';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'يأخذ المضيف مكتبة هذا $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'ستحل بيانات هذا الجهاز محل بيانات المضيف في كل ما لديه أيضًا. لا يُحذف شيء من المضيف.';

  @override
  String get sync_button_download => 'تنزيل فقط';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'يحصل هذا $_temp0 على كل ما لدى المضيف';
  }

  @override
  String get sync_button_download_info =>
      'يجلب كل شيء من المضيف. لا يُحذف شيء من هذا الجهاز.';

  @override
  String get sync_status_unauthorized => 'اقترن بالمضيف مجددًا.';

  @override
  String get sync_on => 'المزامنة تلقائيًا';

  @override
  String get sync_auto => 'أيضًا والتطبيق مفتوح';

  @override
  String get sync_once => 'مرة واحدة، في اتجاه واحد';

  @override
  String get sync_devices => 'الأجهزة';

  @override
  String get sync_when_info => 'عند فتح التطبيق ومغادرته والعودة إليه';

  @override
  String get sync_auto_off => 'معطل';

  @override
  String get sync_auto_5_minutes => 'كل 5 دقائق';

  @override
  String get sync_auto_10_minutes => 'كل 10 دقائق';

  @override
  String get sync_auto_30_minutes => 'كل 30 دقيقة';

  @override
  String get sync_auto_1_hour => 'كل ساعة';

  @override
  String get sync_auto_3_hours => 'كل 3 ساعات';

  @override
  String get sync_auto_6_hours => 'كل 6 ساعات';

  @override
  String get sync_auto_12_hours => 'كل 12 ساعة';

  @override
  String get description => 'الوصف';

  @override
  String get reorder_navigation => 'تخصيص التنقل';

  @override
  String get reorder_navigation_description =>
      'أعد ترتيب وتبديل كل تنقل حسب احتياجاتك';

  @override
  String get nav_always_shown => 'يظهر دائمًا';

  @override
  String get nav_not_shown => 'غير موجود في الشريط';

  @override
  String nav_shown_as(String name) {
    return 'في الشريط باسم $name';
  }

  @override
  String get nav_order_help =>
      'اسحب لتغيير الترتيب. تأخذ المكتبة والنشاط اسم القسم عندما يكون الوحيد المفعّل.';

  @override
  String get tab_bar => 'شريط التبويب';

  @override
  String get tab_bar_glass => 'زجاجي';

  @override
  String get tab_bar_plain => 'عادي';

  @override
  String get tab_bar_small => 'صغير';

  @override
  String get show_updates_badge => 'إظهار شارة للفصول الجديدة';

  @override
  String get show_updates_badge_description =>
      'تحسب الفصول التي عُثر عليها منذ آخر فتح للتحديثات';

  @override
  String get full_screen_player => 'استخدام الشاشة الكاملة';

  @override
  String episode_progress(Object n) {
    return 'عند $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n حلقة',
      many: '$n حلقة',
      few: '$n حلقات',
      two: 'حلقتان',
      one: 'حلقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حلقة مفقودة',
      many: '$count حلقة مفقودة',
      few: '$count حلقات مفقودة',
      two: 'حلقتان مفقودتان',
      one: 'حلقة واحدة مفقودة',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'مصادر المانغا';

  @override
  String get anime_sources => 'مصادر الأنمي';

  @override
  String get novel_sources => 'مصادر الروايات';

  @override
  String get anime_extensions => 'إضافات الأنمي';

  @override
  String get manga_extensions => 'إضافات المانغا';

  @override
  String get novel_extensions => 'إضافات الروايات';

  @override
  String get extension_settings => 'إعدادات الإضافة';

  @override
  String get anime => 'أنمي';

  @override
  String get manga => 'مانغا';

  @override
  String get novel => 'رواية';

  @override
  String get library_no_category_exist => 'ليس لديك أي فئات بعد';

  @override
  String get watching => 'مشاهدة';

  @override
  String get plan_to_watch => 'خطة للمشاهدة';

  @override
  String get re_watching => 'إعادة المشاهدة';

  @override
  String get episodes => 'الحلقات';

  @override
  String get download => 'تنزيل';

  @override
  String get upload => 'رفع';

  @override
  String get new_update_available => 'تحديث جديد متاح';

  @override
  String get searching_for_updates => 'جارٍ البحث عن التحديثات...';

  @override
  String get no_new_updates_available => 'لا يوجد تحديثات جديدة متاحة';

  @override
  String get uninstall => 'إلغاء التثبيت';

  @override
  String uninstall_extension(Object ext) {
    return 'هل تريد إلغاء تثبيت إضافة $ext؟';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'انقر مرتين للبحث في كل $type';
  }

  @override
  String get show_nav_double_tap_tooltip => 'إظهار تلميح البحث بالنقر المزدوج';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'إظهار تلميح على علامة تبويب المكتبة يوضح أن النقر المزدوج يفتح البحث العام';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" موجود بالفعل في مكتبتك عبر $source.';
  }

  @override
  String get add_anyway => 'إضافة على أي حال';

  @override
  String get extension_detail => 'تفاصيل الإضافة';

  @override
  String get scale_type => 'نوع التحجيم';

  @override
  String get scale_type_fit_screen => 'ملاءمة الشاشة';

  @override
  String get scale_type_stretch => 'ملء';

  @override
  String get scale_type_fit_width => 'ملاءمة العرض';

  @override
  String get scale_type_fit_height => 'ملاءمة الارتفاع';

  @override
  String get scale_type_original_size => 'الحجم الأصلي';

  @override
  String get page_preload_amount => 'عدد الصفحات المحمّلة مسبقًا';

  @override
  String get page_preload_amount_subtitle =>
      'عدد الصفحات التي يتم تحميلها مسبقاً أثناء القراءة. القيم الأعلى توفر تجربة قراءة أكثر سلاسة، ولكنها تتطلب استخدام أكبر للذاكرة المؤقتة والشبكة.';

  @override
  String get image_loading_error => 'تعذر تحميل هذه الصورة';

  @override
  String get page_error_no_connection => 'لا يوجد اتصال';

  @override
  String get page_error_busy => 'الخادم مشغول';

  @override
  String get page_error_not_found => 'الصفحة غير موجودة';

  @override
  String get add_episodes => 'إضافة حلقات';

  @override
  String get video_quality => 'الجودة';

  @override
  String get video_subtitle => 'الترجمة';

  @override
  String get check_for_extension_updates => 'البحث عن تحديثات الإضافات';

  @override
  String get auto_extensions_updates => 'التحديث التلقائي للإضافات';

  @override
  String get check_for_app_updates => 'تحقق من تحديثات التطبيق عند بدء التشغيل';

  @override
  String get reading_mode => 'وضع القراءة';

  @override
  String get custom_filter => 'تصفية مخصصة';

  @override
  String get background_from_page => 'من الصفحة';

  @override
  String get background_from_page_hint =>
      'تأخذ الصفحات لون حوافها، وتبقى الأشرطة سوداء';

  @override
  String get background_color => 'لون الخلفية';

  @override
  String get white => 'أبيض';

  @override
  String get black => 'أسود';

  @override
  String get grey => 'رمادي';

  @override
  String get automaic => 'تلقائي';

  @override
  String get load_more => 'تحميل المزيد';

  @override
  String get cancel_all_for_this_series => 'إلغاء الكل لهذا العنوان';

  @override
  String get move_to_top => 'نقل إلى الأعلى';

  @override
  String get move_series_to_top => 'نقل العنوان إلى الأعلى';

  @override
  String get move_to_bottom => 'نقل إلى الأسفل';

  @override
  String get move_series_to_bottom => 'نقل العنوان إلى الأسفل';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String login_into(Object tracker) {
    return 'تسجيل الدخول إلى $tracker';
  }

  @override
  String get email_adress => 'عنوان البريد الإلكتروني';

  @override
  String get wrong_email_or_password =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get password => 'كلمة المرور';

  @override
  String log_out_from(Object tracker) {
    return 'هل تريد تسجيل الخروج من $tracker؟';
  }

  @override
  String get log_out => 'تسجيل الخروج';

  @override
  String get update_pending => 'تحديث معلق';

  @override
  String get update_all => 'تحديث الكل';

  @override
  String get backup_and_restore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get create_backup => 'إنشاء نسخة احتياطية';

  @override
  String get backup_now_without_keys => 'كل شيء عدا المفاتيح وتسجيلات الدخول';

  @override
  String get backup_now_all => 'كل شيء، مع المفاتيح وتسجيلات الدخول';

  @override
  String get back_up_now => 'انسخ احتياطيًا الآن';

  @override
  String get restore_backup => 'استعادة النسخة الاحتياطية';

  @override
  String get encrypt_backups => 'تشفير النسخ الاحتياطية';

  @override
  String get encrypt_backups_info =>
      'حماية النسخ بكلمة مرور باستخدام تشفير AES';

  @override
  String get no_secure_storage => 'لم يتم العثور على تخزين آمن';

  @override
  String get no_keyring_warning =>
      'لا تتوفر في هذا النظام خدمة لحفظ المفاتيح (مثل gnome-keyring أو kwallet على Linux)، لذا لا يمكن حفظ كلمة المرور بأمان.\n\nهل تريد حفظها غير مشفرة في قاعدة بيانات التطبيق المحلية؟ سيتمكن من قراءتها أي شخص يصل إلى بيانات التطبيق على هذا الجهاز.';

  @override
  String get backup_store_unencrypted => 'حفظ دون تشفير';

  @override
  String get enter_backup_password => 'أدخل كلمة مرور النسخة الاحتياطية';

  @override
  String get incorrect_password_try_again =>
      'كلمة المرور غير صحيحة، حاول مجدداً.';

  @override
  String get set_backup_password => 'تعيين كلمة مرور النسخة الاحتياطية';

  @override
  String get confirm_password => 'تأكيد كلمة المرور';

  @override
  String get passwords_do_not_match => 'كلمتا المرور غير متطابقتين';

  @override
  String get password_required_to_restore =>
      'يلزم إدخال كلمة المرور لاستعادة هذه النسخة.';

  @override
  String get backup_frequency => 'تكرار النسخ الاحتياطي';

  @override
  String get backup_location => 'موقع النسخ الاحتياطي';

  @override
  String get backup_and_restore_warning_info =>
      'يجب الاحتفاظ بنسخ من النسخ الاحتياطية في أماكن أخرى كذلك';

  @override
  String get every_6_hours => 'كل 6 ساعات';

  @override
  String get every_12_hours => 'كل 12 ساعة';

  @override
  String get daily => 'يومياً';

  @override
  String get every_2_days => 'كل يومين';

  @override
  String get weekly => 'أسبوعياً';

  @override
  String get restore_sync_question_title => 'مزامنة هذه الاستعادة؟';

  @override
  String get restore_sync_question_message_replace =>
      'يتزامن هذا الجهاز مع أجهزتك الأخرى. هل تريد رفع المكتبة المستعادة الآن؟ ما تحويه النسخة الاحتياطية يحل محل ما لديها، والعناوين التي ليست فيها تبقى هناك. وإن لم توافق، فلن يُرفع شيء.';

  @override
  String get restore_sync_question_message_merge =>
      'يتزامن هذا الجهاز مع أجهزتك الأخرى. هل تريد مزامنة ما غيّرته هذه الاستعادة الآن؟ تبقى البيانات الأحدث عليها. وإن لم توافق، فسيُرفع مع المزامنة التالية.';

  @override
  String get restore_sync_question_skip => 'ليس الآن';

  @override
  String get restore_sync_question_confirm => 'نعم، مزامنة';

  @override
  String get restore_sync_disabled_question_title => 'المزامنة معطلة حالياً';

  @override
  String get restore_sync_disabled_question_message =>
      'المزامنة متوقفة. هل تريد إعادة تفعيلها ورفع البيانات المستعادة؟';

  @override
  String get restore_sync_question_reenable => 'نعم، إعادة تفعيل ومزامنة';

  @override
  String get restore_sync_question_keep_disabled => 'الإبقاء معطلة';

  @override
  String get restore_sync_uploading => 'جارٍ مزامنة البيانات المستعادة…';

  @override
  String get restore_sync_upload_success => 'تمت مزامنة البيانات المستعادة';

  @override
  String get services => 'الخدمات';

  @override
  String get tracking_warning_info =>
      'ما تقرأه أو تشاهده يُرسل إلى هذه المواقع. اربط العنوان من «التتبع» في صفحته.';

  @override
  String get use_page_tap_zones => 'النقر على الجانبين لقلب الصفحات';

  @override
  String get manage_trackers => 'إدارة المتتبعات';

  @override
  String get restore => 'استعادة';

  @override
  String get restore_here => 'استعادة هنا';

  @override
  String get save_as => 'حفظ باسم';

  @override
  String get backups => 'النسخ الاحتياطية';

  @override
  String get by_name => 'حسب الاسم';

  @override
  String get chapter_order => 'ترتيب الفصول';

  @override
  String get sort_in_order => 'بالتسلسل';

  @override
  String get sort_by_date => 'حسب التاريخ';

  @override
  String get sort_by_group => 'حسب الفريق';

  @override
  String get sort_first_to_last => 'من الأول إلى الأخير';

  @override
  String get sort_last_to_first => 'من الأخير إلى الأول';

  @override
  String get sort_oldest_first => 'الأقدم أولًا';

  @override
  String get sort_newest_first => 'الأحدث أولًا';

  @override
  String get sort_a_to_z => 'من أ إلى ي';

  @override
  String get sort_z_to_a => 'من ي إلى أ';

  @override
  String get use_for_all_manga => 'استخدامه لكل المانغا';

  @override
  String get use_for_all_novels => 'استخدامه لكل الروايات';

  @override
  String get use_for_all_anime => 'استخدامه لكل الأنمي';

  @override
  String get default_order_changed => 'تم تغيير الترتيب الافتراضي';

  @override
  String get installed => 'مثبت';

  @override
  String get auto_scroll => 'التمرير التلقائي';

  @override
  String get auto_scroll_continuous_only =>
      'أثناء القراءة في الوضع المتواصل فقط';

  @override
  String get video_audio => 'الصوت';

  @override
  String get player => 'المشغل';

  @override
  String get markEpisodeAsSeenSetting =>
      'في أي نقطة لوضع علامة على الحلقة كمشاهدة';

  @override
  String get mark_duplicate_chapters_read =>
      'ضع علامة على أرقام الفصول المكررة كمقروءة';

  @override
  String get skip_read_chapters => 'تخطي الفصول المقروءة';

  @override
  String get skip_read_chapters_subtitle =>
      'ينتقل الفصل التالي والسابق متجاوزين الفصول المقروءة.';

  @override
  String get skip_filtered_chapters => 'تخطي الفصول المصفّاة';

  @override
  String get skip_duplicate_chapters => 'تخطي الفصول المكررة';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'اقرأ نسخة واحدة من كل رقم فصل، من نفس المترجم عند توفره.';

  @override
  String get default_playback_speed_length => 'سرعة التشغيل الافتراضية';

  @override
  String get updateProgressAfterReading => 'تحديث التقدم بعد القراءة';

  @override
  String get no_sources_installed => 'لم يتم تثبيت مصادر!';

  @override
  String get show_extensions => 'عرض الإضافات';

  @override
  String get skip_back_forward_by => 'مدة التقديم والترجيع';

  @override
  String get skip_back_forward_by_info =>
      'في المشغل وعلى شاشة القفل وفي القراءة بصوت عالٍ';

  @override
  String get enable_auto_skip => 'التخطي تلقائيًا';

  @override
  String get aniskip_button_timeout => 'يبقى زر التخطي لمدة';

  @override
  String get skip_opening => 'تخطي البداية';

  @override
  String get skip_ending => 'تخطي النهاية';

  @override
  String get skip_recap => 'تخطي الملخص';

  @override
  String get openings_endings => 'المقدمات والنهايات';

  @override
  String get enable_auto_skip_info => 'عند الإيقاف يظهر زر «تخطي» بدلًا من ذلك';

  @override
  String get aniskip_about => 'توقيتات حددها المشاهدون لكثير من الأنمي';

  @override
  String get aniskip_searching => 'جارٍ البحث عن هذه الحلقة…';

  @override
  String get aniskip_no_times => 'لا توجد توقيتات لهذه الحلقة';

  @override
  String get aniskip_no_show => 'لم يُعثر على العمل';

  @override
  String get aniskip_failed => 'تعذّر الوصول إلى AniSkip';

  @override
  String get aniskip_show => 'العمل';

  @override
  String get own_skip_times => 'توقيتات هذا العمل الخاصة';

  @override
  String get own_skip_times_info => 'تُستخدم حيث لا توجد توقيتات في AniSkip.';

  @override
  String get skip_button_jumps => 'مقدار قفزة زر «تخطي»';

  @override
  String get skip_part_opening => 'المقدمة';

  @override
  String get skip_part_ending => 'النهاية';

  @override
  String get skip_part_recap => 'الملخص';

  @override
  String get skip_starts_at => 'يبدأ عند';

  @override
  String get skip_ending_too_long =>
      'لم تُتخطَّ: يجب أن تكون النهاية أقصر من نصف الحلقة';

  @override
  String get skip_ending_too_long_file =>
      'لم يتم التخطي: يجب أن تكون النهاية أقصر من نصف الملف';

  @override
  String get opening_skipped => 'تم تخطي المقدمة';

  @override
  String get ending_skipped => 'تم تخطي النهاية';

  @override
  String get recap_skipped => 'تم تخطي الملخص';

  @override
  String get fullscreen => 'شاشة كاملة';

  @override
  String get fullscreen_wayland_info =>
      'في Wayland، لا يُطبَّق عند الفتح: قد يؤدي تبديل النافذة إلى ملء الشاشة إلى تجميد التطبيق (خلل في Flutter)';

  @override
  String get update_library => 'تحديث المكتبة';

  @override
  String get update_category => 'تحديث الفئة';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · فشل $failed',
      zero: '',
    );
    return '⁦$cur / $max⁩$_temp0';
  }

  @override
  String get library_update_running => 'تحديث المكتبة قيد التشغيل بالفعل';

  @override
  String get next_chapter => 'الفصل التالي';

  @override
  String get next_5_chapters => 'الفصول الخمسة التالية';

  @override
  String get next_10_chapters => 'الفصول العشرة التالية';

  @override
  String get next_25_chapters => 'الفصول الخمسة والعشرون التالية';

  @override
  String get all_chapters => 'كل الفصول';

  @override
  String get next_episode => 'الحلقة التالية';

  @override
  String get next_5_episodes => 'الحلقات الخمس التالية';

  @override
  String get next_10_episodes => 'العشر حلقات التالية';

  @override
  String get next_25_episodes => 'الخمسة وعشرون حلقة التالية';

  @override
  String get all_episodes => 'كل الحلقات';

  @override
  String get cover_saved => 'تم حفظ الغلاف';

  @override
  String get cover_save_failed => 'تعذّر حفظ الغلاف';

  @override
  String get cover_share_failed => 'تعذّرت مشاركة الغلاف';

  @override
  String get set_as_cover => 'تعيين كغلاف';

  @override
  String get use_this_as_cover_art => 'هل تريد استخدام هذه الصورة كغلاف؟';

  @override
  String get save => 'حفظ';

  @override
  String get picture_saved => 'تم حفظ الصورة';

  @override
  String get picture_saved_to_photos => 'حُفظت الصورة في تطبيق الصور';

  @override
  String get cover_updated => 'تم تحديث الغلاف';

  @override
  String get cover_removed => 'تمت إزالة الغلاف';

  @override
  String cover_too_large(String size) {
    return 'صورة الغلاف أكبر من 5 ميغابايت ($size ميغابايت)، لذا تم تخطيها.';
  }

  @override
  String get all => 'الكل';

  @override
  String tv_category_hidden(Object name) {
    return 'أُخفيت «$name» · اضغط مطولًا على OK فوق «الكل» لإظهارها';
  }

  @override
  String get tv_no_hidden_categories => 'لا توجد فئات مخفية';

  @override
  String get include_subtitles => 'تضمين الترجمة';

  @override
  String get blend_mode_default => 'الافتراضي';

  @override
  String get blend_mode_multiply => 'ضرب';

  @override
  String get blend_mode_screen => 'الشاشة';

  @override
  String get blend_mode_overlay => 'تراكيب';

  @override
  String get blend_mode_colorDodge => 'تفادي اللون';

  @override
  String get blend_mode_lighten => 'تفتيح';

  @override
  String get blend_mode_colorBurn => 'حرق اللون';

  @override
  String get blend_mode_darken => 'تظليل';

  @override
  String get blend_mode_difference => 'الفرق';

  @override
  String get blend_mode_saturation => 'التشبع';

  @override
  String get blend_mode_softLight => 'ضوء ناعم';

  @override
  String get blend_mode_plus => 'زائد';

  @override
  String get blend_mode_exclusion => 'استثناء';

  @override
  String get custom_color_filter => 'مرشح اللون المخصص';

  @override
  String get color_filter_blend_mode => 'وضع امتزاج مرشح اللون';

  @override
  String get enable_all => 'تمكين الكل';

  @override
  String get disable_all => 'تعطيل الكل';

  @override
  String get font => 'الخط';

  @override
  String font_download_failed(String name) {
    return 'تعذّر تنزيل الخط $name';
  }

  @override
  String get color => 'اللون';

  @override
  String get font_size => 'حجم الخط';

  @override
  String get text => 'النص';

  @override
  String get border => 'الحدود';

  @override
  String get background => 'الخلفية';

  @override
  String get no_subtite_warning_message =>
      'لا تؤثر لأنه لا توجد مسارات ترجمة في هذا الفيديو';

  @override
  String get grid_size => 'حجم الشبكة';

  @override
  String n_per_row(Object n) {
    return '$n في الصف الواحد';
  }

  @override
  String get horizontal_continious => 'مستمر أفقياً';

  @override
  String get edit_code => 'تحرير الكود';

  @override
  String get subtitles_on_by_default => 'تشغيل الترجمة';

  @override
  String get subtitles_on_by_default_info =>
      'عند الإيقاف، تبدأ الحلقات بدون ترجمة حتى تختار مسارًا';

  @override
  String get use_libass => 'ترجمة منسّقة (ASS)';

  @override
  String get use_libass_info =>
      'ترسم الترجمة بخطوطها وألوانها ومواضعها. عند الإيقاف تظهر كلها نصًا عاديًا بنمطك.';

  @override
  String get override_ass_subtitles => 'استخدام نمط الترجمة الخاص بي';

  @override
  String get override_ass_subtitles_info =>
      'يطبّق حجمك وألوانك على كل الترجمات، بما فيها ASS. عند الإيقاف، تستخدم الترجمات نمطها الافتراضي';

  @override
  String get torrent_stream => 'بث التورنت';

  @override
  String get add_torrent => 'إضافة تورنت';

  @override
  String get enter_torrent_hint_text => 'أدخل رابط مغناطيس أو رابط ملف تورنت';

  @override
  String get torrent_url => 'رابط التورنت';

  @override
  String get or => 'أو';

  @override
  String get advanced => 'متقدم';

  @override
  String n_hour_ago(Object hour) {
    return 'قبل $hour ساعة';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'قبل $hours ساعات';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'قبل $minute دقيقة';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'قبل $minutes دقائق';
  }

  @override
  String n_day_ago(Object day) {
    return 'قبل $day يوم';
  }

  @override
  String get now => 'الآن';

  @override
  String get storage => 'التخزين';

  @override
  String get cache_cleared => 'تم مسح ذاكرة التخزين المؤقت';

  @override
  String get clear_cache => 'مسح ذاكرة التخزين المؤقت';

  @override
  String get backup_source_accounts_info =>
      'لا تُحفظ الحسابات المكتوبة في إعدادات المصدر إلا إذا كانت للنسخة الاحتياطية كلمة مرور';

  @override
  String get backup_keys_and_sign_ins => 'المفاتيح وبيانات الدخول';

  @override
  String get backup_keys_and_sign_ins_info =>
      'المتتبعات وملفات تعريف الارتباط ومفاتيح المترجم والذكاء الاصطناعي والنطق';

  @override
  String get backup_keys_locked_note =>
      'الملف مقفل بكلمة مرور. لا يمكن لأحد فتحه دونها.';

  @override
  String get backup_lock_title => 'قفل هذه النسخة';

  @override
  String get backup_lock_info =>
      'لا يمكن لأحد فتح الملف دون كلمة المرور هذه، ولا حتى لاستعادة مكتبتك. احفظها في مكان آمن.';

  @override
  String get backup_use_saved_password => 'استخدام كلمة مرور النسخ الاحتياطي';

  @override
  String get backup_creating => 'جارٍ إنشاء النسخة الاحتياطية…';

  @override
  String get backup_opening => 'جارٍ فتح النسخة الاحتياطية…';

  @override
  String get backup_locked_keys_info =>
      'تحتوي هذه النسخة على مفاتيح وبيانات دخول. أدخل كلمة المرور التي قُفلت بها.';

  @override
  String get backup_damaged => 'ملف النسخة الاحتياطية هذا تالف أو غير مكتمل.';

  @override
  String get backup_holds => 'تحتوي هذه النسخة على:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل دخول',
      many: '$count تسجيل دخول',
      few: '$count تسجيلات دخول',
      two: 'تسجيلا دخول',
      one: 'تسجيل دخول واحد',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مفتاح',
      many: '$count مفتاحًا',
      few: '$count مفاتيح',
      two: 'مفتاحان',
      one: 'مفتاح واحد',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ملفات تعريف الارتباط لـ$count موقع',
      many: 'ملفات تعريف الارتباط لـ$count موقعًا',
      few: 'ملفات تعريف الارتباط لـ$count مواقع',
      two: 'ملفات تعريف الارتباط لموقعين',
      one: 'ملفات تعريف الارتباط لموقع واحد',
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
      other: 'ملفات تعريف الارتباط لـ$count موقع',
      many: 'ملفات تعريف الارتباط لـ$count موقعًا',
      few: 'ملفات تعريف الارتباط لـ$count مواقع',
      two: 'ملفات تعريف الارتباط لموقعين',
      one: 'ملفات تعريف الارتباط لموقع واحد',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'لدى هذا الجهاز قيم أخرى لـ: $names.';
  }

  @override
  String get backup_keep_device => 'الإبقاء على ما في الجهاز';

  @override
  String get backup_use_file => 'استخدام ما في النسخة';

  @override
  String get backup_came_along => 'استُعيد:';

  @override
  String get backup_nothing_came => 'لم تتغير أي بيانات دخول أو مفاتيح.';

  @override
  String get backup_by_hand =>
      'يبقى عليك يدويًا: إعادة الإقران للمزامنة إن كنت تستخدمها، وتنزيل فصولك وحلقاتك وكتبك أو استيرادها من جديد، وإعداد قارئ الكتب، إذ يحتفظ كل جهاز بإعداداته الخاصة.';

  @override
  String get backup_keys_not_saved =>
      'تعذّر حفظ بعض المفاتيح أو بيانات الدخول على هذا الجهاز. أدخلها مرة أخرى في الإعدادات.';

  @override
  String get backup_password_missing =>
      'كلمة المرور غير موجودة على هذا الجهاز. عيّنها مرة أخرى في «النسخ الاحتياطي والمزامنة».';

  @override
  String get create => 'إنشاء';

  @override
  String get downloads_are_limited_to_wifi => 'التنزيلات مقتصرة على Wi-Fi فقط';

  @override
  String get android_proxy_server => 'خادم بروكسي Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'احصل على خادم المزامنة من هنا';

  @override
  String get undefined => 'غير محدد';

  @override
  String get remove_extensions_repo => 'إزالة عنوان URL للمستودع';

  @override
  String get url_cannot_be_empty => 'لا يمكن أن يكون عنوان URL فارغًا';

  @override
  String get repo_url => 'عنوان المستودع';

  @override
  String get invalid_url_format => 'تنسيق عنوان URL غير صالح';

  @override
  String get repo_url_hint => 'فهرس مستودع أو عنوان موقعه';

  @override
  String get invalid_repo_source => 'مصدر غير صالح - أزِله';

  @override
  String get clear_all_sources => 'مسح جميع المصادر';

  @override
  String get clear_all_sources_msg =>
      'يزيل جميع المصادر، بما فيها الإضافات المثبتة';

  @override
  String get clear_all_sources_confirm =>
      'يمحو هذا كل المصادر، بما فيها الإضافات المثبتة وما كتبته في محرر الشيفرة. لا يمكن التراجع عن ذلك. هل تريد المتابعة؟';

  @override
  String get sources_cleared => 'تم مسح المصادر!';

  @override
  String get repo_added => 'تمت إضافة مستودع المصدر!';

  @override
  String get repo_already_exists => 'المستودع موجود بالفعل!';

  @override
  String get add_repo => 'إضافة مستودع؟';

  @override
  String get add_repo_sources_to_add => 'قوائم الإضافات التي ستُضاف:';

  @override
  String get add_repo_warning =>
      'تعمل الإضافات من هذه المستودعات داخل التطبيق. لا تضف إلا المستودعات التي تثق بها.';

  @override
  String get genre_search_library => 'بحث النوع في المكتبة';

  @override
  String get genre_search_source => 'تصفح في المصدر';

  @override
  String get source_not_added => 'المصدر غير مثبت';

  @override
  String get chapter_has_no_text => 'لا يحتوي هذا الفصل على نص.';

  @override
  String get load_own_subtitles => 'تحميل الترجمة الخاصة بك...';

  @override
  String get search_subtitles => 'البحث عن ترجمات عبر الإنترنت...';

  @override
  String get find_subtitles => 'البحث عن ترجمات';

  @override
  String get subtitle_fits => 'تناسب هذا الفيديو';

  @override
  String get subtitle_hearing => 'لضعاف السمع';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'السطر الأول';

  @override
  String get subtitle_second_line => 'السطر الثاني';

  @override
  String get subtitle_by_itself => 'البحث تلقائيًا عن ترجمة الحلقة التالية';

  @override
  String get subtitle_word_timeout => 'لا رد';

  @override
  String get subtitle_word_limit => 'بلغ الحد';

  @override
  String get subtitle_word_refused => 'مرفوض';

  @override
  String get subtitle_word_unreachable => 'غير متصل';

  @override
  String get subtitle_word_key => 'المفتاح مرفوض';

  @override
  String get subtitle_switch_off => 'إيقاف';

  @override
  String get subtitle_switch_on => 'تشغيل';

  @override
  String get subtitle_add_key => 'إضافة مفتاح';

  @override
  String get subtitle_change_key => 'تغيير المفتاح';

  @override
  String get subtitle_keys => 'مفاتيح مصادر الترجمة';

  @override
  String get subtitle_key_added => 'أُضيف';

  @override
  String get subtitle_key_missing => 'لم يُضف';

  @override
  String get subtitle_key_unchecked => 'حُفظ، لكن تعذر التحقق منه الآن';

  @override
  String get subtitle_key => 'المفتاح';

  @override
  String get subtitle_second_delay => 'تأخير السطر الثاني';

  @override
  String get learning_line_back => 'السطر السابق';

  @override
  String get learning_line_again => 'مرة أخرى';

  @override
  String get learning_line_next => 'السطر التالي';

  @override
  String get learning_hold_to_see => 'اضغط مطولاً لرؤية السطر';

  @override
  String get learning_all_lines => 'كل الأسطر';

  @override
  String get learning_search_lines => 'ابحث في الأسطر';

  @override
  String get learning_timing => 'التوقيت';

  @override
  String get learning_tap_heard => 'المس السطر الذي تسمعه';

  @override
  String get learning_tap_heard_info =>
      'يستمر الفيديو. تُزاح الترجمة ليظهر هذا السطر الآن.';

  @override
  String learning_later(String seconds) {
    return 'الآن متأخرة $seconds ث عما في الملف';
  }

  @override
  String learning_earlier(String seconds) {
    return 'الآن متقدمة $seconds ث عما في الملف';
  }

  @override
  String get learning_lines_so_far =>
      'هذه الترجمة داخل ملف الفيديو، لذا تُدرج أسطرها أثناء تشغيلها';

  @override
  String get learning_lines_pictures => 'هذه الترجمة صور، ولا يمكن سردها';

  @override
  String get learning_lines_none => 'لا توجد ترجمة مفعّلة';

  @override
  String get learning_no_words => 'لم يُعثر على كلمات هناك';

  @override
  String get learning_read_failed => 'تعذّرت قراءة الصورة';

  @override
  String extension_notes(Object notes) {
    return 'ملاحظات: $notes';
  }

  @override
  String get unsupported_repo => 'هذا المستودع ليس فهرس إضافات مدعوماً.';

  @override
  String get adding_repo => 'جارٍ إضافة المستودع...';

  @override
  String get repo_unreachable => 'تعذّر الوصول إلى المستودع. تحقق من اتصالك.';

  @override
  String get end_of_chapter => 'نهاية الفصل';

  @override
  String get chapter_completed => 'اكتمل الفصل';

  @override
  String get continue_to_next_chapter => 'واصل لقراءة الفصل التالي';

  @override
  String get no_next_chapter => 'لا يوجد فصل تالٍ';

  @override
  String get nothing_to_resume => 'لا يوجد ما يُستأنف بعد';

  @override
  String get you_have_finished_reading => 'لقد انتهيت من القراءة';

  @override
  String get return_to_the_list_of_chapters => 'العودة إلى قائمة الفصول';

  @override
  String get read_next => 'اقرأ التالي';

  @override
  String get watch_next => 'شاهد التالي';

  @override
  String count_left(int count) {
    return 'المتبقي: $count';
  }

  @override
  String percent_left(int percent) {
    return 'المتبقي $percent%';
  }

  @override
  String n_downloaded(int count) {
    return 'المنزَّلة: $count';
  }

  @override
  String n_unread(int count) {
    return 'غير المقروءة: $count';
  }

  @override
  String n_unwatched(int count) {
    return 'غير المشاهَدة: $count';
  }

  @override
  String get hwdec => 'فك الترميز بالعتاد';

  @override
  String get enable_hardware_accel => 'تسريع الأجهزة';

  @override
  String get enable_hardware_accel_info =>
      'بدّله إذا تقطّع الفيديو أو ظهرت فيه تشوهات أو تعطّل';

  @override
  String get track_library_navigate => 'عرض في المكتبة';

  @override
  String get track_library_add_confirm =>
      'هل تريد إضافة هذا العنوان إلى مكتبتك؟';

  @override
  String get tracker_not_signed_in =>
      'لم تسجّل الدخول. سجّله من الإعدادات > التتبع.';

  @override
  String tracker_linked(String tracker) {
    return 'تم الربط مع $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'تعليم $range كمقروءة';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'تعليم $range كمُشاهَدة';
  }

  @override
  String get tracker_unlink => 'إلغاء الربط';

  @override
  String get tracker_not_on_list => 'ليس في قائمتك';

  @override
  String get tracker_checking => 'جارٍ التحقق من قائمتك…';

  @override
  String get tracker_check_failed => 'تعذّر التحقق من قائمتك';

  @override
  String tracker_add_as(String tracker) {
    return 'الإضافة إلى $tracker بحالة';
  }

  @override
  String tracker_at_episode(int number) {
    return 'أنت عند الحلقة $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'أنت عند الفصل $number';
  }

  @override
  String get tracker_is_this_it => 'هل هذا هو؟';

  @override
  String get tracker_link_it => 'نعم، اربطه';

  @override
  String get tracker_search_another => 'البحث عن غيره';

  @override
  String get tracker_finished => 'مكتمل';

  @override
  String get format_ona => 'مسلسل ويب';

  @override
  String get format_movie => 'فيلم';

  @override
  String get format_tv => 'مسلسل تلفزيوني';

  @override
  String get format_special => 'حلقة خاصة';

  @override
  String get format_music => 'فيديو موسيقي';

  @override
  String get format_one_shot => 'ون شوت';

  @override
  String get format_light_novel => 'رواية خفيفة';

  @override
  String get tracker_airing => 'يُعرض الآن';

  @override
  String get tracker_not_out => 'لم يصدر بعد';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired من $count حلقة';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'فتح في $tracker';
  }

  @override
  String get tracker_stop_info => 'تبقى قائمتك على الموقع كما هي';

  @override
  String get tracker_remove_from_list => 'إزالة من قائمتي';

  @override
  String get tracker_remove_info => 'يحذف الحالة والتقييم والتواريخ هناك';

  @override
  String tracker_removed(String tracker) {
    return 'أُزيل من قائمتك على $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'تعذّرت الإزالة من قائمتك على $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'تم إيقاف التتبع على $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'للموسم $number مدخل مستقل على $tracker';
  }

  @override
  String get tracker_link => 'ربط';

  @override
  String tracker_link_season(int number) {
    return 'ربط الموسم $number';
  }

  @override
  String get tracker_link_all => 'نعم، اربطها كلها';

  @override
  String get tracker_link_all_seasons => 'ربط كل المواسم';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'مواسم $tracker لا تتطابق مع الحلقات هنا';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'لم يتم تحميل مواسم $tracker';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries مدخل',
      many: '$entries مدخلًا',
      few: '$entries مدخلات',
      two: 'مدخلان',
      one: 'مدخل واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes حلقة',
      many: '$episodes حلقة',
      few: '$episodes حلقات',
      two: 'حلقتان',
      one: 'حلقة واحدة',
    );
    return '$tracker · $_temp0، $_temp1';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'الحلقة $here لديك هي رقم $number من $season',
      'other': 'الفصل $here لديك هو رقم $number من $season',
    });
    return '$_temp0';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'الحلقة $here لديك هي رقم $number',
      'other': 'الفصل $here لديك هو رقم $number',
    });
    return '$_temp0';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وضع علامة مكتمل على $count السابقة له',
      few: 'وضع علامة مكتمل على $count السابقة له',
      two: 'وضع علامة مكتمل على الاثنين السابقين له',
      one: 'وضع علامة مكتمل على السابق له',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'لقد شاهدت حتى $number هنا';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موسمًا آخر',
      few: '$count مواسم أخرى',
      two: 'موسمان آخران',
      one: 'موسم آخر',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first إلى $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'يبدأ من الحلقة $number';
  }

  @override
  String get tracker_begins_title => 'يبدأ من الحلقة';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موسمًا لاحقًا',
      few: '$count مواسم لاحقة',
      two: 'موسمان لاحقان',
      one: 'موسم لاحق واحد',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موسمًا سابقًا',
      few: '$count مواسم سابقة',
      two: 'موسمان سابقان',
      one: 'موسم سابق واحد',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'المسلسلات والأفلام';

  @override
  String get track_library_switch => 'التبديل إلى متتبع آخر';

  @override
  String get go_back => 'العودة';

  @override
  String get enable_discord_rpc => 'تمكين Discord RPC';

  @override
  String get hide_discord_rpc_incognito => 'إخفاء Discord RPC في وضع التخفي';

  @override
  String get rpc_show_reading_watching_progress =>
      'إظهار الفصل الحالي في Discord (يتطلب إعادة التشغيل)';

  @override
  String get rpc_show_title => 'إظهار العنوان الحالي في Discord';

  @override
  String get rpc_show_cover_image => 'إظهار صورة الغلاف الحالية في Discord';

  @override
  String get enable_mpv => 'تمكين تظليل / سكريبتات mpv';

  @override
  String get custom_buttons_need_mpv =>
      'لا تعمل الأزرار المخصصة إلا عند تشغيل هذا الخيار. انقر لفتح الإعدادات المتقدمة.';

  @override
  String get mpv_info => 'يدعم سكريبتات .js تحت mpv/scripts/';

  @override
  String get mpv_redownload => 'استعادة ملفات mpv';

  @override
  String get mpv_redownload_info => 'يستبدل ملفات الإعداد القديمة بأخرى جديدة';

  @override
  String get mpv_download =>
      'يحتاج mpv إلى ملفات إعداداته. هل تريد إضافتها الآن؟';

  @override
  String get mpv_reset_message =>
      'يستبدل هذا mpv.conf وinput.conf والمظلِّلات والنصوص البرمجية بتلك المرفقة مع التطبيق. ستفقد تغييراتك عليها.';

  @override
  String get mpv_config_ready => 'ملفات إعداد MPV جاهزة';

  @override
  String get mpv_config_folder_failed =>
      'تعذّر فتح مجلد mpv. تأكد من السماح للتطبيق باستخدام التخزين.';

  @override
  String get custom_buttons => 'أزرار مخصصة';

  @override
  String get custom_buttons_info =>
      'نفّذ شيفرة Lua بأزرار مخصصة. لا تُضف إلا شيفرة تثق بها';

  @override
  String get custom_buttons_edit => 'تحرير الأزرار المخصصة';

  @override
  String get custom_buttons_add => 'إضافة زر مخصص';

  @override
  String get custom_buttons_added => 'تمت إضافة الزر المخصص!';

  @override
  String get custom_buttons_delete => 'حذف الزر المخصص';

  @override
  String get custom_buttons_text => 'نص الزر';

  @override
  String get custom_buttons_text_req => 'نص الزر مطلوب';

  @override
  String get custom_buttons_js_code => 'شيفرة Lua';

  @override
  String get custom_buttons_js_code_req => 'شيفرة Lua مطلوبة';

  @override
  String get custom_buttons_js_code_long => 'شيفرة Lua (عند الضغط المطول)';

  @override
  String get custom_buttons_startup => 'شيفرة Lua (عند بدء التشغيل)';

  @override
  String get custom_buttons_add_warning =>
      'يشغّل هذا الزر شيفرة Lua أدناه في مشغل الفيديو، وهي قادرة على الوصول إلى ملفاتك وتشغيل البرامج. لا تضفه إلا إذا كنت تثق بمصدر هذا الرابط.';

  @override
  String get enable_gpu_next => 'تمكين gpu-next (Android فقط)';

  @override
  String get enable_gpu_next_info => 'محرك عرض فيديو جديد';

  @override
  String get debanding => 'تنعيم تدرج الألوان';

  @override
  String get debanding_none => 'بلا';

  @override
  String get use_yuv420p => 'استخدام تنسيق بكسل YUV420P';

  @override
  String get use_yuv420p_info =>
      'قد يصلح الشاشات السوداء على بعض برامج ترميز الفيديو، ويمكن أيضًا تحسين الأداء على حساب الجودة';

  @override
  String get audio_preferred_languages => 'اللغات المفضلة';

  @override
  String get audio_languages_help =>
      'يبدأ الفيديو ذو المسارات الصوتية المتعددة بأول لغة من هذه اللغات يتوفر عليها.';

  @override
  String get enable_audio_pitch_correction => 'تمكين تصحيح طبقة الصوت';

  @override
  String get enable_audio_pitch_correction_info =>
      'يمنع الصوت من أن يصبح حادًا بسرعات أسرع وعميقًا بسرعات أبطأ';

  @override
  String get audio_channels => 'قنوات الصوت';

  @override
  String get audio_channels_auto => 'تلقائي';

  @override
  String get audio_channels_auto_safe => 'تلقائي (آمن)';

  @override
  String get audio_channels_mono => 'أحادي';

  @override
  String get audio_channels_stereo => 'ستيريو';

  @override
  String get audio_channels_reverse_stereo => 'ستيريو معكوس';

  @override
  String get volume_boost_cap => 'حد تعزيز الصوت';

  @override
  String get subtitle_delay => 'التأخير';

  @override
  String get subtitle_timing => 'توقيت الترجمة';

  @override
  String get timing => 'التوقيت';

  @override
  String get audio_delay => 'تأخير الصوت';

  @override
  String get audio_delay_subtitle =>
      'يشغّل الصوت متأخراً (موجب) أو متقدماً (سالب) عن الصورة. يُحفظ من حلقة إلى التي تليها.';

  @override
  String get subtitle_speed => 'السرعة';

  @override
  String get tracks => 'المسارات';

  @override
  String get playback_speed => 'سرعة التشغيل';

  @override
  String get shaders => 'المظللات (Shaders)';

  @override
  String get stats_toggle => 'إظهار الإحصاءات أو إخفاؤها';

  @override
  String stats_page(int page) {
    return 'صفحة الإحصاءات $page';
  }

  @override
  String get clear_shaders => 'إزالة المظلِّلات';

  @override
  String get video_fit => 'ملاءمة';

  @override
  String get calendar_info =>
      'تأتي التواريخ من المصدر أو Bangumi أو AniList. وإن لم تذكر تاريخًا فهو تقدير من الإصدارات السابقة.';

  @override
  String in_n_day(Object days) {
    return 'في $days يوم';
  }

  @override
  String in_n_days(Object days) {
    return 'في $days أيام';
  }

  @override
  String get clear_library => 'مسح المكتبة';

  @override
  String get clear_library_desc =>
      'اختر مسح جميع إدخالات المانغا والأنمي و/أو الروايات';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name بواسطة $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'مجموعة Trakt الرسمية: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'مجموعة Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'مواسم $title';
  }

  @override
  String get watch_order_select_source => 'مصدر الترتيب';

  @override
  String get watch_order_incomplete => 'قد تكون بعض العناوين ناقصة';

  @override
  String watch_order_season(int number) {
    return 'الموسم $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'الحلقة $number';
  }

  @override
  String get local_folder_structure => 'هيكل المجلد المحلي';

  @override
  String get local_folder => 'المجلدات المحلية';

  @override
  String get add_local_folder => 'إضافة مجلد محلي';

  @override
  String get rescan_local_folder => 'إعادة فحص جميع المجلدات المحلية الآن';

  @override
  String get clear_local_library => 'مسح المكتبة المحلية';

  @override
  String get clear_local_library_desc =>
      'إزالة المجلدات والأرشيفات المحلية من المكتبة';

  @override
  String get clear_local_library_msg =>
      'سيؤدي هذا إلى إزالة العناوين المحلية من المكتبة. تحتفظ عناوين المجلدات بتقدم قراءتها ولا يعيدها الفحص التالي. تُحذف العناوين المستوردة مع نسخ ملفاتها المحفوظة في التطبيق، أما الملفات الموجودة في مجلداتك فتبقى.';

  @override
  String get custom => 'مخصص';

  @override
  String failed_to_create_cbz(Object error) {
    return 'فشل إنشاء CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'خطأ في قراءة صورة الغلاف: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'خطأ في قراءة البيانات الوصفية: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'خطأ في قراءة غلاف الفصل: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'خطأ في قراءة غلاف الأرشيف: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'خطأ في جلب المكتبة المحلية: $error';
  }

  @override
  String get export_metadata => 'تصدير البيانات الوصفية';

  @override
  String get exported => 'تم التصدير';

  @override
  String failed_to_export_metadata(Object error) {
    return 'فشل تصدير البيانات الوصفية: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'تعذر بدء خادم حل Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'تحقق Cloudflare. أضف رابط تجاوز في الإعدادات > المصادر.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'انتهت صلاحية رمز $tracker';
  }

  @override
  String get video_list_empty => 'قائمة الفيديو فارغة';

  @override
  String get video_ended_early => 'انتهى الفيديو قبل أوانه';

  @override
  String get show_controls => 'إظهار عناصر التحكم';

  @override
  String get hide_controls => 'إخفاء عناصر التحكم';

  @override
  String could_not_launch_url(Object url) {
    return 'تعذر فتح $url';
  }

  @override
  String get text_align => 'محاذاة النص';

  @override
  String get text_align_left => 'محاذاة لليسار';

  @override
  String get text_align_center => 'توسيط';

  @override
  String get text_align_right => 'محاذاة لليمين';

  @override
  String get text_align_justify => 'ضبط';

  @override
  String get line_height => 'ارتفاع السطر';

  @override
  String get show_scroll_percentage => 'إظهار نسبة التمرير';

  @override
  String get remove_extra_paragraph_spacing =>
      'إزالة المسافات الإضافية بين الفقرات';

  @override
  String select_label_color(Object label) {
    return 'تحديد لون $label';
  }

  @override
  String get default_user_agent => 'وكيل المستخدم الافتراضي';

  @override
  String get forceLandscapeMode => 'فرض الوضع الأفقي';

  @override
  String get remember_player_volume => 'تذكر مستوى الصوت';

  @override
  String get picture_in_picture => 'صورة داخل صورة';

  @override
  String get pip_on_leave => 'صورة داخل صورة عند مغادرة التطبيق';

  @override
  String get pip_on_leave_info =>
      'عند الانتقال إلى الشاشة الرئيسية يستمر تشغيل الفيديو في نافذة صغيرة';

  @override
  String get keep_audio_in_background => 'مواصلة تشغيل الصوت في الخلفية';

  @override
  String get keep_audio_in_background_info =>
      'عند قفل الهاتف أو مغادرة التطبيق دون صورة داخل صورة، يستمر الصوت وتتحكم به من شاشة القفل. عند الإيقاف يتوقف الفيديو مؤقتًا حتى تعود.';

  @override
  String get remember_player_volume_subtitle =>
      'ابدأ كل حلقة بمستوى الصوت الذي انتهت به الحلقة السابقة';

  @override
  String get remember_player_brightness => 'تذكر السطوع';

  @override
  String get dns_over_https => 'DNS عبر HTTPS ‏(DoH)';

  @override
  String get dns_provider => 'مزود DNS';

  @override
  String get tracked => 'متتبَّع';

  @override
  String get auth_unlock_msg => 'المصادقة لفتح قفل Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi مقفول';

  @override
  String get authenticating => 'جاري المصادقة...';

  @override
  String get lock => 'قفل';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get reader_locked_hint =>
      'الشاشة مقفلة. اضغط مطولًا، ثم انقر على القفل لفتحها.';

  @override
  String get security => 'الأمان';

  @override
  String get auth_to_change_security_setting =>
      'المصادقة لتغيير إعدادات الأمان';

  @override
  String get auth_locked_out =>
      'محاولات كثيرة جدًا. انتظر قليلًا، أو افتح قفل جهازك برمز الدخول أولًا.';

  @override
  String get auth_failed => 'تعذّر التحقق من هويتك. حاول مرة أخرى.';

  @override
  String get app_lock => 'قفل التطبيق';

  @override
  String get app_lock_delay => 'القفل بعد';

  @override
  String get app_lock_delay_immediately => 'مغادرة التطبيق';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n دقيقة بعيداً';
  }

  @override
  String get app_lock_delay_launch_only => 'عند تشغيل التطبيق فقط';

  @override
  String get secure_screen => 'شاشة آمنة';

  @override
  String get secure_screen_subtitle => 'يخفي التطبيق في مبدّل التطبيقات.';

  @override
  String get secure_screen_subtitle_android =>
      'يخفي التطبيق في مبدّل التطبيقات ولقطات الشاشة وتسجيلاتها.';

  @override
  String get secure_screen_never => 'أبداً';

  @override
  String get secure_screen_incognito => 'في وضع التصفح المتخفي';

  @override
  String get secure_screen_always => 'دائماً';

  @override
  String get background_work => 'المهام في الخلفية';

  @override
  String get background_work_in_progress => 'جارٍ العمل…';

  @override
  String get background_downloading => 'جارٍ التنزيل';

  @override
  String get background_updating_library => 'جارٍ تحديث المكتبة';

  @override
  String get background_restoring => 'جارٍ استعادة النسخة الاحتياطية';

  @override
  String get background_syncing => 'جارٍ المزامنة';

  @override
  String get background_casting => 'البث إلى تلفاز';

  @override
  String get background_cancel_downloads => 'إلغاء التنزيلات';

  @override
  String get background_stop_update => 'إيقاف التحديث';

  @override
  String get hide_notification_content => 'إخفاء محتوى الإشعارات';

  @override
  String get hide_notification_content_subtitle =>
      'تُظهر الإشعارات ما يفعله التطبيق دون ذكر أسماء السلاسل أو الفصول';

  @override
  String get require_biometric_or_device_credential =>
      'يتطلب المصادقة البيومترية أو بيانات اعتماد الجهاز لفتح التطبيق';

  @override
  String get biometric_or_device_credential_not_available =>
      'المصادقة البيومترية غير متاحة على هذا الجهاز';

  @override
  String get app_lock_description =>
      'يطلب منك فتح القفل عند فتح التطبيق، وعند العودة إليه بعد المهلة التي تحددها.';

  @override
  String get keep_screen_on => 'إبقاء الشاشة مضاءة';

  @override
  String get webtoon_side_padding => 'حشو جوانب الويبتون';

  @override
  String get show_page_gaps => 'إظهار فجوات الصفحات';

  @override
  String get invert_colors => 'عكس الألوان';

  @override
  String get grayscale => 'تدرج رمادي';

  @override
  String get brightness => 'السطوع';

  @override
  String get video_filters => 'مرشحات الفيديو';

  @override
  String get video_filter_contrast => 'التباين';

  @override
  String get video_filter_saturation => 'التشبع';

  @override
  String get video_filter_gamma => 'جاما';

  @override
  String get video_filter_hue => 'درجة اللون';

  @override
  String get volume => 'مستوى الصوت';

  @override
  String get contrast => 'التباين';

  @override
  String get saturation => 'التشبع';

  @override
  String get navigation_layout => 'تخطيط التنقل';

  @override
  String get nav_layout_default => 'افتراضي';

  @override
  String get nav_layout_l_shaped => 'على شكل L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'الحافة';

  @override
  String get nav_layout_right_and_left => 'اليمين واليسار';

  @override
  String get nav_layout_disabled => 'معطل';

  @override
  String get color_enhancements => 'تحسينات اللون';

  @override
  String get total => 'الإجمالي';

  @override
  String get mean_per_title => 'المتوسط لكل عنوان';

  @override
  String get completion_rate => 'معدل الإكمال';

  @override
  String get watching_time => 'وقت المشاهدة';

  @override
  String get reading_time => 'وقت القراءة';

  @override
  String duration_days(int count) {
    return '$count ي';
  }

  @override
  String duration_hours(int count) {
    return '$count س';
  }

  @override
  String duration_minutes(int count) {
    return '$count د';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes د $seconds ث';
  }

  @override
  String get read_percentage => 'نسبة القراءة';

  @override
  String get watched_percentage => 'نسبة المشاهدة';

  @override
  String get entries => 'العناوين';

  @override
  String get android_proxy_server_mihon => 'خادم بروكسي أندرويد (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'نزِّل خادم الوكيل المطلوب لاستخدام إضافات Mihon واضبطه';

  @override
  String get mihon_proxy_server => 'خادم بروكسي Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'نزِّل حزمة خادم الوكيل قبل استخدام إضافات Mihon. تتضمن الحزمة JRE وملف JAR الخاص بخادم الإضافات.';

  @override
  String get checking_files => 'جاري فحص الملفات';

  @override
  String get files_installed => 'الملفات المثبتة';

  @override
  String get files_missing => 'الملفات المفقودة';

  @override
  String get update_files => 'تحديث الملفات';

  @override
  String get up_to_date => 'محدث';

  @override
  String get detect_files_in_selected_folder => 'كشف الملفات في المجلد المختار';

  @override
  String get preparing_download => 'جارٍ تحضير التنزيل...';

  @override
  String get install_location => 'موقع التثبيت';

  @override
  String get jre_executable => 'JRE قابل للتنفيذ';

  @override
  String get extension_server_jar => 'ملف JAR لخادم الإضافات';

  @override
  String get installed_version => 'الإصدار المثبت';

  @override
  String get latest_version => 'أحدث إصدار';

  @override
  String get set_proxy_address => 'ضبط عنوان الوكيل';

  @override
  String get no_newer_proxy_server_release_available =>
      'لا يوجد إصدار أحدث من خادم البروكسي متاح.';

  @override
  String get could_not_check_proxy_server_updates =>
      'تعذر التحقق من تحديثات خادم البروكسي.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'الحزمة المنزَّلة لا تحتوي على الملفات المتوقعة.';

  @override
  String get extension_server_files_ready => 'ملفات خادم الإضافات جاهزة.';

  @override
  String get select_extension_server_folder => 'اختر مجلد خادم الإضافات';

  @override
  String get selected_folder_does_not_exist => 'المجلد المختار غير موجود.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'لم يتم العثور على ملفات خادم الإضافات في المجلد المختار.';

  @override
  String get extension_server_files_linked => 'تم ربط ملفات خادم الإضافات.';

  @override
  String get extension_server_action_failed =>
      'لم ينجح ذلك. تحقق من اتصالك ومن إمكانية الكتابة في المجلد، ثم أعد المحاولة.';

  @override
  String get proxy_server_ip_hint =>
      'عنوان IP للخادم (مثلاً 10.0.0.5 أو https://example.com)';

  @override
  String get not_configured => 'غير مهيأ';

  @override
  String get stop => 'إيقاف';

  @override
  String get webview => 'عرض الويب';

  @override
  String get website => 'الموقع';

  @override
  String get sort_and_display => 'الترتيب والعرض';

  @override
  String get groups => 'المجموعات';

  @override
  String go_to_number(String number) {
    return 'الانتقال إلى $number';
  }

  @override
  String get go_to_chapter => 'الذهاب إلى فصل';

  @override
  String get go_to_episode => 'الذهاب إلى حلقة';

  @override
  String get number_word => 'الرقم';

  @override
  String get go => 'اذهب';

  @override
  String get not_installed => 'غير مثبت';

  @override
  String get read_more => 'المزيد';

  @override
  String get read_less => 'أقل';

  @override
  String get tts => 'تحويل النص إلى كلام';

  @override
  String get tts_speed => 'السرعة';

  @override
  String get tts_pitch => 'طبقة الصوت';

  @override
  String get tts_read_on => 'المتابعة إلى الفصل التالي';

  @override
  String get tts_language => 'اللغة';

  @override
  String get tts_stop => 'إيقاف';

  @override
  String get tts_play => 'تشغيل';

  @override
  String get tts_pause => 'إيقاف مؤقت';

  @override
  String get tts_previous => 'الجملة السابقة';

  @override
  String get tts_next => 'الجملة التالية';

  @override
  String tts_error(String message) {
    return 'فشلت القراءة بصوت عالٍ: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'نزّل القاموس لمعاني الكلمات ($size)';
  }

  @override
  String get story_so_far => 'القصة حتى الآن';

  @override
  String get bar_story => 'القصة';

  @override
  String get story_who => 'من هذا؟';

  @override
  String story_up_to_chapter(String chapter) {
    return 'حتى الفصل $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'ظهر أول مرة في الفصل $chapter';
  }

  @override
  String get story_up_to_page => 'حتى هذه الصفحة';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'آخر قراءة قبل $weeks أسبوع',
      many: 'آخر قراءة قبل $weeks أسبوعًا',
      few: 'آخر قراءة قبل $weeks أسابيع',
      two: 'آخر قراءة قبل أسبوعين',
      one: 'آخر قراءة قبل أسبوع',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'كل المواضع';

  @override
  String get story_ask_more => 'اسأل أكثر';

  @override
  String get story_longer => 'أطول';

  @override
  String get story_nothing => 'لا يوجد نص يُعتمد عليه حتى هذه الصفحة';

  @override
  String story_sent(String service) {
    return 'يتلقى $service أجزاءً من الكتاب حتى هذه الصفحة وعنوانه ومؤلفه وأسئلتك.';
  }

  @override
  String get story_sent_free =>
      'قد تستخدم Google ما ترسله المفاتيح المجانية لتحسين منتجاتها.';

  @override
  String get tts_dialogue_voice => 'صوت الحوار';

  @override
  String get tts_dialogue_voice_info => 'صوت آخر لما بين علامتي التنصيص';

  @override
  String get tts_dialogue_voice_off => 'صوت واحد يقرأ كل شيء';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'الفقرة $current من $total';
  }

  @override
  String get tts_default => 'افتراضي';

  @override
  String get tts_azure => 'أصوات Azure';

  @override
  String get tts_azure_about =>
      'أصوات طبيعية، مثل Ava وAndrew و晓晓 و云希، بمفتاح مجاني خاص بك';

  @override
  String get tts_azure_key => 'مفتاح النطق';

  @override
  String get tts_azure_region => 'المنطقة';

  @override
  String get tts_azure_check => 'تحقق';

  @override
  String tts_azure_ok(int count) {
    return 'المفتاح يعمل: الأصوات المتاحة: $count.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'هذا الشهر: $used من 500,000 حرف مجاني';
  }

  @override
  String get tts_azure_help =>
      'أنشئ مورد Speech في بوابة Azure، إذ تغطي فئته المجانية F0 ‏500,000 حرف شهريًا.';

  @override
  String tts_azure_fallback(String message) {
    return 'صوت Azure غير متاح، لذا يتابع صوت النظام القراءة: $message';
  }

  @override
  String get azure_fail_key =>
      'رفض Azure Speech المفتاح. تحقق من المفتاح والمنطقة.';

  @override
  String get azure_fail_refused =>
      'رفض Azure Speech الطلب، والسبب في المفتاح أو المنطقة أو الأحرف المجانية لهذا الشهر.';

  @override
  String get azure_fail_limit => 'تم بلوغ حصة Azure Speech أو حد معدل الطلبات.';

  @override
  String get azure_fail_voice =>
      'لم يقبل Azure Speech الطلب؛ تأكد من أن الصوت موجود في هذه المنطقة.';

  @override
  String get azure_fail_timeout => 'انتهت مهلة Azure Speech.';

  @override
  String get azure_fail_network =>
      'تعذّر الوصول إلى Azure Speech. تحقق من الاتصال والمنطقة.';

  @override
  String azure_fail_other(String reason) {
    return 'فشل Azure Speech: $reason';
  }

  @override
  String get azure_fail_list => 'أرسل Azure Speech قائمة غير قابلة للقراءة.';

  @override
  String get azure_fail_no_audio => 'لم يرسل Azure Speech أي صوت.';

  @override
  String get azure_fail_key_removed => 'أُزيل مفتاح Azure Speech.';

  @override
  String get tts_fail_refused => 'لم يقبل النظام النص.';

  @override
  String get tts_fail_no_voice => 'لا يوجد صوت مثبت على هذا الجهاز.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'تعذّر حفظ الصوت: $reason';
  }

  @override
  String get tts_fail_read_audio => 'تعذّرت قراءة ملف الصوت.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'تعذّر تشغيل الصوت: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'لا توجد صور في المجلد: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'لا توجد صور في الأرشيف: $path';
  }

  @override
  String get book_not_a_book => 'ليس ملف كتاب';

  @override
  String get book_no_package => 'مستند الحزمة مفقود';

  @override
  String book_part_unreadable(String part) {
    return 'تعذّرت قراءة $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'لم تُحمَّل الصورة: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'منع التصغير في الأشرطة الطويلة';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'النقر المزدوج للتكبير في الويبتون';

  @override
  String get navigate_to_pan => 'تحريك الصفحة المكبرة قبل قلبها';

  @override
  String get navigate_to_pan_subtitle =>
      'ينتقل قلب الصفحة أولًا عبر الصفحة المكبرة';

  @override
  String get split_wide_pages => 'تقسيم الصفحات العريضة';

  @override
  String get dual_page_invert => 'عكس نصفي الصفحات المقسمة';

  @override
  String get dual_page_rotate_to_fit => 'التدوير للملاءمة';

  @override
  String get dual_page_rotate_to_fit_invert => 'عكس اتجاه التدوير';

  @override
  String get double_page_single_first_page => 'الصفحة الأولى مفردة';

  @override
  String get double_page_single_first_page_subtitle =>
      'عرض الصفحة الأولى بمفردها في وضع الصفحتين';

  @override
  String get double_page_auto => 'صفحة مزدوجة تلقائياً';

  @override
  String get double_page_auto_subtitle =>
      'التبديل إلى وضع الصفحة المزدوجة تلقائياً في الوضع الأفقي';

  @override
  String get landscape_zoom => 'تكبير تلقائي للوضع الأفقي';

  @override
  String get zoom_start_position => 'موضع بدء التكبير';

  @override
  String get zoom_start_left => 'اليسار';

  @override
  String get zoom_start_right => 'اليمين';

  @override
  String get zoom_start_center => 'الوسط';

  @override
  String get tapping_inversion => 'عكس النقر';

  @override
  String get tapping_inversion_none => 'لا شيء';

  @override
  String get tapping_inversion_horizontal => 'أفقي';

  @override
  String get tapping_inversion_vertical => 'عمودي';

  @override
  String get tapping_inversion_both => 'كلاهما';

  @override
  String get flash_on_page_change => 'وميض عند تغيير الصفحة';

  @override
  String get flash_on_page_change_subtitle => 'مساعد منع احتراق شاشة AMOLED';

  @override
  String get flash_color => 'لون الوميض';

  @override
  String get flash_color_black => 'أسود';

  @override
  String get flash_color_white => 'أبيض';

  @override
  String get flash_color_white_black => 'أبيض وأسود';

  @override
  String get show_navigation_overlay_on_start => 'إظهار مناطق التنقل عند البدء';

  @override
  String get reader_hide_threshold => 'مقدار التمرير الذي يخفي عناصر التحكم';

  @override
  String get reader_hide_threshold_highest => 'الأقصر (5 بكسل)';

  @override
  String get reader_hide_threshold_high => 'قصير (13 بكسل)';

  @override
  String get reader_hide_threshold_low => 'طويل (31 بكسل)';

  @override
  String get reader_hide_threshold_lowest => 'الأطول (47 بكسل)';

  @override
  String get error_no_pages_available => 'خطأ: لا توجد صفحات متاحة';

  @override
  String get app_ui_scale => 'حجم النص';

  @override
  String get app_ui_scale_subtitle =>
      'يكبّر النص والأزرار والأيقونات أو يصغّرها';

  @override
  String get allow_concurrent_downloads => 'السماح بالتنزيلات المتزامنة';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'التنزيل من عدة مصادر في آن واحد. يظل لكل مصدر فصل واحد في كل مرة.';

  @override
  String get download_delay => 'تأخير التنزيل';

  @override
  String get download_delay_subtitle =>
      'إيقاف. أضف انتظارًا مع اهتزاز عشوائي بين الفصول لتكون أكثر لطفًا على المصادر.';

  @override
  String get save_search => 'حفظ البحث';

  @override
  String get saved_searches => 'عمليات البحث المحفوظة';

  @override
  String get enter_search_to_save_first => 'أدخل بحثًا لحفظه أولاً';

  @override
  String get no_saved_searches =>
      'لا توجد عمليات بحث محفوظة لهذا المصدر حتى الآن.\nقم بإجراء بحث، ثم اختر \"حفظ البحث\".';

  @override
  String get source => 'المصدر';

  @override
  String get something_went_wrong => 'حدث خطأ ما';

  @override
  String get failed_offline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get failed_offline_advice => 'سيتم التحميل تلقائيًا عند عودة الاتصال.';

  @override
  String failed_not_answering(String name) {
    return '$name لا يستجيب';
  }

  @override
  String get failed_not_answering_advice =>
      'قد يكون متوقفًا لبعض الوقت. لا توجد مشكلة في هذا الجهاز.';

  @override
  String get startup_failed => 'تعذر على Tabiyomi إكمال بدء التشغيل';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدراً بلا نتائج',
      few: '$count مصادر بلا نتائج',
      one: 'مصدر واحد بلا نتائج',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يُحمَّل $count مصدر',
      many: 'لم يُحمَّل $count مصدرًا',
      few: 'لم تُحمَّل $count مصادر',
      two: 'لم يُحمَّل مصدران',
      one: 'لم يُحمَّل مصدر واحد',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return 'أجاب $done من $total';
  }

  @override
  String get no_titles_match => 'لا عنوان مطابق';

  @override
  String get search_by_hand => 'ابحث يدويًا';

  @override
  String get change_try_another_name => 'جرّب اسمًا آخر';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصادر وجدت عناوين أخرى',
      one: 'مصدر واحد وجد عناوين أخرى',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name و$count آخرون ما زالوا يبحثون';
  }

  @override
  String change_searching_one(String name) {
    return '$name ما زال يبحث';
  }

  @override
  String change_newest(String date) {
    return 'الأحدث: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list و$last';
  }

  @override
  String change_only(String ranges) {
    return 'فقط $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'لا توجد الحلقة $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'لا يوجد الفصل $number';
  }

  @override
  String change_has_episode(String number) {
    return 'فيه حلقتك $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'فيه فصلك $number';
  }

  @override
  String change_at_episode(String number) {
    return 'أنت عند الحلقة $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'أنت عند الفصل $number';
  }

  @override
  String get import_mode_title => 'كيف تريد الاستيراد؟';

  @override
  String get import_mode_message =>
      'اختر دمج هذه النسخة مع المكتبة الحالية أو استبدال المكتبة بأكملها.';

  @override
  String get import_mode_keep_existing => 'دمج';

  @override
  String get import_mode_keep_existing_subtitle =>
      'يضيف السلاسل الجديدة ويحدّث المتطابقة. لا يُحذف شيء من مكتبتك الحالية، وتبقى إعداداتك وإضافاتك كما هي.';

  @override
  String get import_mode_replace => 'استبدال';

  @override
  String get import_mode_replace_subtitle =>
      'حذف المكتبة الحالية واستبدالها بهذه النسخة';

  @override
  String get replace_summary_title => 'جاهز لاستبدال المكتبة';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'سيؤدي هذا إلى حذف مكتبتك الحالية بالكامل (عدد السلاسل: $currentCount) واستبدالها بسلاسل هذه النسخة الاحتياطية (عددها: $backupCount). لا يمكن إلغاء ذلك إلا بالتراجع عن هذا التغيير.';
  }

  @override
  String get replace_summary_confirm => 'استبدال';

  @override
  String replace_result_message(Object count) {
    return 'تم استبدال المكتبة بـ $count سلسلة من النسخة الاحتياطية.';
  }

  @override
  String get category_conflict_title => 'توجد فئات بالأسماء نفسها';

  @override
  String get category_conflict_message =>
      'تحتوي النسخة الاحتياطية على فئات لديك بالفعل. الفئات المحددة تستقبل أعمال النسخة، وأعمال الفئات الأخرى تُضاف بلا فئة.';

  @override
  String get source_conflict_title => 'المصادر غير موجودة';

  @override
  String get source_conflict_message =>
      'مصادر النسخة الاحتياطية هذه لا تطابق أي إضافة مثبتة. أبقِ الاسم الأصلي (تُستورد دون مصدر يعمل)، أو رحّلها إلى إضافة مثبتة ليمكن تحديث هذه السلاسل.';

  @override
  String get source_conflict_keep => 'الاحتفاظ بالاسم الأصلي';

  @override
  String get import_summary_title => 'جاهز للاستيراد';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters فصل جديد',
      many: '$newChapters فصلًا جديدًا',
      few: '$newChapters فصول جديدة',
      two: 'فصلان جديدان',
      one: 'فصل جديد واحد',
    );
    return 'سلاسل جديدة: $newSeries، وسلاسل موجودة ستُحدَّث: $updatedSeries، وستضاف $_temp0. لن يُحذف أي شيء موجود في مكتبتك.';
  }

  @override
  String get import_summary_confirm => 'استيراد';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels رواية',
      many: '$novels رواية',
      few: '$novels روايات',
      two: 'روايتان',
      one: 'رواية واحدة',
    );
    return 'في هذه النسخة: مانغا $manga، أنمي $anime، $_temp0.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كتاب محلي',
      many: '$count كتابًا محليًا',
      few: '$count كتب محلية',
      two: 'كتابان محليان',
      one: 'كتاب محلي واحد',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كتاب محلي',
      many: '$count كتابًا محليًا',
      few: '$count كتب محلية',
      two: 'كتابان محليان',
      one: 'كتاب محلي واحد',
    );
    return '$_temp0؛ مجلدات غير مُعدّة هنا: $folders.';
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
      other: '$newChapters فصل جديد',
      many: '$newChapters فصلًا جديدًا',
      few: '$newChapters فصول جديدة',
      two: 'فصلان جديدان',
      one: 'فصل جديد واحد',
    );
    return 'استُوردت سلاسل جديدة: $newSeries، وحُدّثت سلاسل موجودة: $updatedSeries، وأضيف $_temp0.';
  }

  @override
  String get roll_back => 'تراجع';

  @override
  String get roll_back_confirm_message =>
      'استعادة المكتبة إلى اللقطة المحفوظة قبل هذا التغيير مباشرة.';

  @override
  String get restore_without_safety_copy_title => 'لا توجد نسخة أمان';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'تعذّر حفظ مكتبتك الحالية ($reason)، لذا لا يمكن التراجع عن هذه الاستعادة. هل تريد الاستعادة على أي حال؟';
  }

  @override
  String get restore_without_safety_copy_confirm => 'استعادة على أي حال';

  @override
  String get roll_back_done => 'تم التراجع إلى اللقطة السابقة.';

  @override
  String get roll_back_undo_description => 'قبل التراجع';

  @override
  String get restoring_backup => 'جارٍ استعادة المكتبة…';

  @override
  String get roll_back_last_change => 'التراجع عن آخر تغيير';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'لقطة: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'التغييرات الأخيرة المتاحة للتراجع: $count';
  }

  @override
  String get delete_source_title => 'حذف مصدر وعناوينه';

  @override
  String get delete_source_subtitle =>
      'اختر مصدرًا وأزل كل عناوينه من مكتبتك، مع فصولها وتنزيلاتها وسجلها وتتبعها';

  @override
  String get delete_source_pick_title => 'اختر مصدراً لحذفه';

  @override
  String get delete_source_empty => 'لم يتم العثور على مصادر في المكتبة.';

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
      many: '$chapterCount فصلًا',
      few: '$chapterCount فصول',
      two: 'فصلان',
      one: 'فصل واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount إدخال سجل',
      many: '$historyCount إدخال سجل',
      few: '$historyCount إدخالات سجل',
      two: 'إدخالا سجل',
      one: 'إدخال سجل واحد',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount إدخال تحديث',
      many: '$updateCount إدخال تحديث',
      few: '$updateCount إدخالات تحديث',
      two: 'إدخالا تحديث',
      one: 'إدخال تحديث واحد',
    );
    return 'سيؤدي هذا إلى حذف نهائي لما يلي: العناوين: $mangaCount، $_temp0، $_temp1 و$_temp2. تُحفظ روابط التتبع. لا يمكن إلغاء ذلك إلا بالتراجع عن هذا التغيير.';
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
      other: '$chapterCount حلقة',
      many: '$chapterCount حلقة',
      few: '$chapterCount حلقات',
      two: 'حلقتان',
      one: 'حلقة واحدة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount إدخال سجل',
      many: '$historyCount إدخال سجل',
      few: '$historyCount إدخالات سجل',
      two: 'إدخالا سجل',
      one: 'إدخال سجل واحد',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount إدخال تحديث',
      many: '$updateCount إدخال تحديث',
      few: '$updateCount إدخالات تحديث',
      two: 'إدخالا تحديث',
      one: 'إدخال تحديث واحد',
    );
    return 'سيؤدي هذا إلى حذف نهائي لما يلي: العناوين: $mangaCount، $_temp0، $_temp1 و$_temp2. تُحفظ روابط التتبع. لا يمكن إلغاء ذلك إلا بالتراجع عن هذا التغيير.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'إزالة الإضافة المثبتة أيضاً';

  @override
  String get delete_source_keep_history => 'الاحتفاظ بسجل القراءة';

  @override
  String get delete_source_keep_downloads => 'الاحتفاظ بسجلات التنزيل';

  @override
  String get delete_source_button => 'حذف';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'حُذفت العناوين من $sourceName: $mangaCount.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'تعذّر حذف المصدر: $reason';
  }

  @override
  String get merge_manga_title => 'دمج العناوين المكررة';

  @override
  String get merge_manga_subtitle =>
      'يبحث عن عناوين بالاسم نفسه ضمن مصدر واحد، كما يحدث بعد دمج مصدرين، ويدمجها في عنوان واحد';

  @override
  String get merge_manga_none_found =>
      'لم يُعثر على عناوين يُرجَّح أنها مكررة.';

  @override
  String get merge_manga_pick_title => 'عناوين يُحتمل أنها مكررة';

  @override
  String get merge_manga_choose_primary_title => 'إلى أي مانغا يجب دمج البقية؟';

  @override
  String get merge_manga_choose_primary_message =>
      'تُدمج البقية في العنوان الذي تختاره.';

  @override
  String get merge_manga_button => 'دمج';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return 'دُمجت العناوين المكررة ($count) في $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'تعذّر دمج العناوين: $reason';
  }

  @override
  String get merge_preview_title => 'تأكيد الدمج';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'الفصول الموجودة في الإدخالات الأخرى: $totalChapters. المكررة منها: $duplicateChapters وستُسقط (مع الإبقاء على النسخة التي فيها تقدم القراءة)، وستضاف: $keptChapters. وستُسقط أيضًا روابط التتبع المكررة: $duplicateTracks.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'الحلقات الموجودة في الإدخالات الأخرى: $totalChapters. المكررة منها: $duplicateChapters وستُسقط (مع الإبقاء على النسخة التي فيها تقدم المشاهدة)، وستضاف: $keptChapters. وستُسقط أيضًا روابط التتبع المكررة: $duplicateTracks.';
  }

  @override
  String get memory_overlay => 'إظهار استخدام الذاكرة';

  @override
  String get memory_overlay_subtitle =>
      'قراءة مباشرة لاستهلاك الذاكرة في التطبيق. للقياس على الجهاز بدلاً من التخمين: راقبها أثناء التمرير في المكتبة أو قراءة فصل.';

  @override
  String get error_reports => 'تقارير الأخطاء';

  @override
  String get error_reports_subtitle => 'الأخطاء المسجلة وطريقة الإبلاغ عنها';

  @override
  String get error_reports_empty => 'لم يحدث أي خطأ';

  @override
  String get error_reports_empty_hint =>
      'تُحفظ هنا الأخطاء التي يرصدها التطبيق لتتمكن من الإبلاغ عنها.';

  @override
  String get error_reports_likely_cause => 'السبب المحتمل';

  @override
  String get error_cause_browser_check =>
      'المصدر محمي بواسطة Cloudflare ولم يُجتز التحقق. غالبًا ما يحل المشكلة فتح المصدر مرة واحدة في المتصفح المدمج.';

  @override
  String get error_cause_network =>
      'تعذّر على التطبيق الوصول إلى الشبكة، أو كان المصدر غير متاح.';

  @override
  String get error_cause_timeout =>
      'استغرق الرد على أحد الطلبات وقتًا أطول من اللازم.';

  @override
  String get error_cause_certificate => 'تعذّر إنشاء اتصال آمن بالمصدر.';

  @override
  String get error_cause_nested_write =>
      'جرت عملية كتابة في قاعدة البيانات داخل عملية أخرى. هذا خلل في التطبيق، وليس بسبب شيء فعلته.';

  @override
  String get error_cause_database => 'رفضت قاعدة البيانات إحدى العمليات.';

  @override
  String get error_cause_file =>
      'تعذّرت قراءة ملف أو الكتابة فيه، وغالبًا ما يكون السبب إذن التخزين.';

  @override
  String get error_cause_image =>
      'تعذّر تحميل صورة. ربما يحتاج المصدر إلى ترويسات لا ترسلها الإضافة، أو ربما انتهت صلاحية الرابط.';

  @override
  String get error_cause_unsupported =>
      'طلب التطبيق شيئًا غير متوفر على هذا النظام.';

  @override
  String get error_cause_assumption =>
      'افترض التطبيق وجود شيء لم يكن موجودًا. هذا خلل في التطبيق.';

  @override
  String get error_reports_report => 'إبلاغ على GitHub';

  @override
  String get error_reports_copy => 'نسخ';

  @override
  String get error_reports_copied => 'تم النسخ إلى الحافظة';

  @override
  String get clear => 'مسح';

  @override
  String get error_reports_extension_failure =>
      'هذا الخطأ ناتج عن إضافة وليس من تطبيق Tabiyomi. تتم كتابة الإضافات وصيانتها بواسطة مسؤولي المستودع الذي قمت بتثبيت هذا المصدر منه، لذا يجب إصلاحه هناك. اسم المصدر وما كنت تفتحه هي تفاصيل مفيدة لتقديمها لهم.';

  @override
  String get error_reports_already_reported => 'تم الإبلاغ مسبقاً';

  @override
  String get error_reports_expected_failure =>
      'عادةً ما يعود هذا إلى المصدر أو الشبكة وليس التطبيق: رابط منتهي الصلاحية، أو خادم معطل، أو انقطاع في الاتصال. يستحق الإبلاغ فقط إذا استمر في الحدوث على مصدر يعمل في أماكن أخرى.';

  @override
  String get share_unavailable_copied =>
      'المشاركة غير متاحة، تم النسخ إلى الحافظة.';

  @override
  String get onboarding_title => 'مرحباً بك في Tabiyomi';

  @override
  String get onboarding_language_title => 'اختر لغتك';

  @override
  String get onboarding_language_body =>
      'يُعرض Tabiyomi بهذه اللغة. يمكنك تغييرها لاحقًا من المظهر.';

  @override
  String get onboarding_libraries_body =>
      'اختر ما تقرؤه وتشاهده. يبقى الباقي مخفيًا، ويمكنك تغيير ذلك لاحقًا من المظهر.';

  @override
  String get onboarding_next => 'التالي';

  @override
  String get onboarding_restore => 'استعادة نسخة احتياطية';

  @override
  String get onboarding_pair => 'الاقتران بجهاز آخر';

  @override
  String get onboarding_coming_from =>
      'هل تستخدم Tabiyomi أو Mangayomi أو Mihon بالفعل؟';

  @override
  String get onboarding_open_files => 'فتح الملفات';

  @override
  String get onboarding_local_folder => 'إضافة مجلد';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجلد مُعدّ بالفعل',
      many: '$count مجلدًا مُعدًّا بالفعل',
      few: '$count مجلدات مُعدّة بالفعل',
      two: 'مجلدان مُعدّان بالفعل',
      one: 'مجلد واحد مُعدّ بالفعل',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'المانغا والأنمي والروايات كلها مدعومة. يذهب كل عنوان إلى المكتبة المناسبة حسب محتواه.';

  @override
  String get onboarding_local_scanning => 'جارٍ فحص المجلد';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُثر على $count عنوان',
      many: 'عُثر على $count عنوانًا',
      few: 'عُثر على $count عناوين',
      two: 'عُثر على عنوانين',
      one: 'عُثر على عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'إزالة المجلد';

  @override
  String get onboarding_local_in_downloads =>
      'هذا مجلد تنزيلات التطبيق. إضافته تنشئ نسخة محلية ثانية من مكتبة يديرها التطبيق بالفعل.';

  @override
  String get onboarding_local_empty =>
      'لم يُعثر على شيء. اختر المجلد الذي يضم مجلدات المانغا، لا مجلد مانغا واحدة.';

  @override
  String get onboarding_repo_failed =>
      'تعذرت قراءة ذلك المستودع. تحقق من العنوان ومن اتصالك.';

  @override
  String get onboarding_repo_title => 'إضافة مصدر';

  @override
  String get onboarding_body =>
      'ليس في Tabiyomi مصادر خاصة به. أضف مستودعًا بعنوانه، أو افتح ملفات لديك.';

  @override
  String get onboarding_add => 'إضافة مستودع';

  @override
  String get onboarding_skip => 'تخطي الآن';

  @override
  String get onboarding_continue => 'متابعة';

  @override
  String get onboarding_later =>
      'يمكنك إضافة واحد لاحقًا من الإعدادات، ضمن المصادر.';

  @override
  String get onboarding_replay => 'عرض شاشة الترحيب';

  @override
  String get onboarding_replay_subtitle => 'فتح شاشة الإعداد الأولى مجدداً';

  @override
  String global_search_no_sources(String itemType) {
    return 'لا توجد مصادر $itemType مثبتة.';
  }

  @override
  String get global_search_no_sources_hint =>
      'أضف مستودعاً ضمن قسم التصفح، ثم قم بتثبيت إضافة له.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدراً',
      few: '$count مصادر',
      one: 'مصدر واحد',
    );
    return 'لديك $_temp0 لهذا، ولكن يتم البحث في المصادر المثبتة فقط.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'ثبّت مصدرًا، أو أوقف «تضمين المصادر المثبتة فقط» في الإعدادات > المصادر.';

  @override
  String get global_search_all_nsfw =>
      'جميع مصادرك لهذا مصنفة كـ NSFW وهي مخفية.';

  @override
  String get global_search_all_nsfw_hint =>
      'شغّل مصادر البالغين في الإعدادات > المصادر للبحث فيها.';

  @override
  String get related_titles => 'ذات صلة';

  @override
  String get related_none => 'لم يتم العثور على أي أعمال ذات صلة بهذا العنوان.';

  @override
  String get related_in_order => 'بالترتيب';

  @override
  String get related_same_story => 'القصة نفسها';

  @override
  String get related_if_you_like => 'إن أعجبك هذا';

  @override
  String get related_you_are_here => 'أنت هنا';

  @override
  String get related_in_your_library => 'في مكتبتك';

  @override
  String get related_seen => 'مُشاهَد';

  @override
  String get related_read => 'مقروء';

  @override
  String related_n_seen(int count) {
    return 'شوهد $count';
  }

  @override
  String related_n_read(int count) {
    return 'قُرئ $count';
  }

  @override
  String get relation_sequel => 'تكملة';

  @override
  String get relation_prequel => 'جزء سابق';

  @override
  String get relation_parent => 'القصة الرئيسية';

  @override
  String get relation_side_story => 'قصة جانبية';

  @override
  String get relation_spin_off => 'عمل مشتق (Spin-off)';

  @override
  String get relation_alternative => 'نسخة بديلة';

  @override
  String get auto_library_update => 'تحديثات المكتبة التلقائية';

  @override
  String get auto_library_update_never => 'أبداً';

  @override
  String get auto_library_update_12_hours => 'كل 12 ساعة';

  @override
  String get auto_library_update_daily => 'يومياً';

  @override
  String get auto_library_update_2_days => 'كل يومين';

  @override
  String get auto_library_update_weekly => 'أسبوعياً';

  @override
  String get auto_library_update_wifi_only => 'عبر Wi-Fi فقط';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'تنتظر التحديثات التلقائية وعمليات التحقق في الخلفية اتصال Wi-Fi';

  @override
  String get library_update_restrictions => 'تخطي عند التحديث';

  @override
  String get library_update_skip_ended =>
      'انتهت، وكل الحلقات أو الفصول موجودة هنا';

  @override
  String get library_update_skip_unread => 'السلاسل التي بها فصول غير مقروءة';

  @override
  String get library_update_skip_not_started => 'السلاسل التي لم تبدأ';

  @override
  String get library_update_restrictions_subtitle =>
      'ينطبق على كل تحديث للمكتبة. الفئات المضبوطة على تخطي التحديثات تُستثنى أيضاً عند تحديث المكتبة بأكملها. يظل العنوان المنتهي يُفحص مرة في الشهر.';

  @override
  String get library_update_restrictions_none => 'لا شيء';

  @override
  String get padding => 'الهامش';

  @override
  String get page_mode => 'وضع الصفحة';

  @override
  String get single_page => 'صفحة مفردة';

  @override
  String get double_page => 'صفحة مزدوجة';

  @override
  String get speed => 'السرعة';

  @override
  String get speed_slider => 'شريط السرعة';

  @override
  String get speed_step => 'الخطوة';

  @override
  String get speed_slowest => 'الأبطأ';

  @override
  String get speed_fastest => 'الأسرع';

  @override
  String get player_sleep => 'النوم';

  @override
  String sound_chapter_of(int current, int total) {
    return 'الفصل $current من $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'بقي $left من $total';
  }

  @override
  String get sound_text_add => 'إضافة النص';

  @override
  String get sound_text_none => 'لا يوجد نص بعد';

  @override
  String get sound_text_none_hint =>
      'يُؤخذ تلقائيًا ملف الترجمة الموجود بجانب الصوت وبالاسم نفسه.';

  @override
  String get sound_text_back => 'العودة إلى الصوت';

  @override
  String get sound_text_bad => 'لم يُعثر على نص في ذلك الملف';

  @override
  String get sound_text_show => 'عرض النص';

  @override
  String get sound_text_cover => 'عرض الغلاف';

  @override
  String get sound_text_replace => 'استبدال النص';

  @override
  String get sound_text_remove => 'إزالة النص';

  @override
  String get sound_from_files => 'من «الملفات»';

  @override
  String get sound_listen_elsewhere =>
      'يستطيع iPhone أو Mac بالإصدار 26 أو أحدث الاستماع مع ملف EPUB أو TXT للكتاب.';

  @override
  String get sound_listen_download => 'نزّل الصوت أولاً للاستماع إليه';

  @override
  String get sound_listening_this => 'جارٍ الاستماع إلى هذا الفصل';

  @override
  String sound_listening(int percent) {
    return 'جارٍ الاستماع · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'جارٍ تجهيز اللغة · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return 'تم الاستماع إلى $percent%';
  }

  @override
  String get sound_listen_go_on => 'متابعة الاستماع';

  @override
  String get sound_listen_stop => 'إيقاف الاستماع';

  @override
  String get sound_listen_no_match => 'لم يُعثر على كلمات الكتاب في هذا الصوت';

  @override
  String get sound_listen_system => 'لا يستطيع هذا الجهاز الاستماع';

  @override
  String get sound_listen_language =>
      'لا يستطيع هذا الجهاز الاستماع بلغة الكتاب';

  @override
  String get sound_listen_model_failed => 'تعذّر جلب اللغة';

  @override
  String get sound_listen_sound => 'تعذّرت قراءة صوت هذا الملف';

  @override
  String get sound_listen_book_bad => 'تعذّرت قراءة هذا الكتاب';

  @override
  String get sound_listen_no_books =>
      'لا يوجد كتاب EPUB أو TXT في المكتبة أو المجلد المحلي';

  @override
  String get background_listening => 'الاستماع إلى كتاب';

  @override
  String get sound_position => 'الموضع';

  @override
  String sound_left_in_book(String time) {
    return 'بقي $time في الكتاب';
  }

  @override
  String sound_left_in_file(String time) {
    return 'بقي $time في هذا الملف';
  }

  @override
  String get more_settings => 'المزيد من الإعدادات';

  @override
  String get player_skip => 'تخطي';

  @override
  String get player_full => 'ملء الشاشة';

  @override
  String get theme_dark => 'داكن';

  @override
  String get theme_light => 'فاتح';

  @override
  String get theme_black => 'أسود';

  @override
  String get theme_sepia => 'سيبيا';

  @override
  String get decrease => 'تقليل';

  @override
  String get increase => 'زيادة';

  @override
  String get chapter_swipe_actions => 'إجراءات سحب الفصل';

  @override
  String get chapter_swipe_start => 'السحب لليمين';

  @override
  String get chapter_swipe_end => 'السحب لليسار';

  @override
  String get chapter_swipe_toggle_bookmark => 'تبديل الإشارة المرجعية';

  @override
  String get chapter_swipe_toggle_read => 'تبديل حالة القراءة';

  @override
  String get chapter_swipe_download => 'تنزيل';

  @override
  String get chapter_swipe_disabled => 'معطل';

  @override
  String get update_errors => 'أخطاء التحديث';

  @override
  String get no_update_errors => 'لا توجد أخطاء تحديث';

  @override
  String get clear_all => 'مسح الكل';

  @override
  String get dismiss => 'إغلاق';

  @override
  String get previous_episode => 'الحلقة السابقة';

  @override
  String get clear_logs => 'مسح السجلات';

  @override
  String get bold => 'عريض';

  @override
  String get italic => 'مائل';

  @override
  String get color_yellow => 'أصفر';

  @override
  String get color_cyan => 'سماوي';

  @override
  String get color_green => 'أخضر';

  @override
  String get color_orange => 'برتقالي';

  @override
  String get continue_watching => 'متابعة المشاهدة';

  @override
  String get search_your_anime => 'ابحث في الأنمي الخاص بك';

  @override
  String get category => 'الفئة';

  @override
  String get hidden_categories => 'الفئات المخفية';

  @override
  String get new_category => 'فئة جديدة';

  @override
  String get local => 'محلي';

  @override
  String get tv_home_rows => 'الصفوف';

  @override
  String get genre_rows => 'صفوف التصنيفات';

  @override
  String get share_backup_file => 'مشاركة نسخة Tabiyomi الاحتياطية';

  @override
  String get close => 'إغلاق';

  @override
  String get cloudflare_bypass_proxy => 'وكيل تجاوز Cloudflare';

  @override
  String get custom_doh_url => 'رابط DoH مخصص';

  @override
  String get custom_doh_url_helper =>
      'عنوان https لخادم DNS-over-HTTPS، مثل https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'تخطيط التلفاز للأنمي فقط';

  @override
  String get anime_only_beta => 'الأنمي فقط (تجريبي)';

  @override
  String get tv_home_beta => 'رئيسية التلفاز (تجريبي)';

  @override
  String get tv_player_beta => 'مشغل التلفاز (تجريبي)';

  @override
  String get mark_as_read => 'تعليم كمقروء';

  @override
  String get mark_as_unread => 'تعليم كغير مقروء';

  @override
  String get mark_as_seen => 'تعليم كمُشاهَد';

  @override
  String get mark_as_unseen => 'تعليم كغير مُشاهَد';

  @override
  String get mark_previous_as_seen => 'تعليم السابق كمُشاهَد';

  @override
  String get mark_all_as_seen => 'تعليم الكل كمُشاهَد';

  @override
  String get marked_as_unread => 'عُلّم كغير مقروء';

  @override
  String get marked_as_seen => 'عُلّم كمُشاهَد';

  @override
  String get marked_as_unseen => 'عُلّم كغير مُشاهَد';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُلّم $count عنوان كمُشاهَد',
      many: 'عُلّم $count عنوانًا كمُشاهَد',
      few: 'عُلّمت $count عناوين كمُشاهَدة',
      two: 'عُلّم عنوانان كمُشاهَدين',
      one: 'عُلّم عنوان واحد كمُشاهَد',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُلّم $count عنوان كغير مُشاهَد',
      many: 'عُلّم $count عنوانًا كغير مُشاهَد',
      few: 'عُلّمت $count عناوين كغير مُشاهَدة',
      two: 'عُلّم عنوانان كغير مُشاهَدين',
      one: 'عُلّم عنوان واحد كغير مُشاهَد',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'إشارة مرجعية';

  @override
  String get remove_bookmark => 'إزالة الإشارة المرجعية';

  @override
  String get previous_chapter => 'الفصل السابق';

  @override
  String get pin => 'تثبيت';

  @override
  String get unpin => 'إلغاء التثبيت';

  @override
  String get go_forward => 'التقدم';

  @override
  String get invert_selection => 'عكس التحديد';

  @override
  String get select_between => 'تحديد ما بينها';

  @override
  String get show_password => 'إظهار كلمة المرور';

  @override
  String get hide_password => 'إخفاء كلمة المرور';

  @override
  String get always_on_top => 'دائمًا في المقدمة';

  @override
  String get mute => 'كتم الصوت';

  @override
  String get unmute => 'إلغاء الكتم';

  @override
  String get exit_fullscreen => 'الخروج من ملء الشاشة';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get switch_tracker => 'تبديل المتتبع';

  @override
  String get rename => 'إعادة التسمية';

  @override
  String get show_category => 'إظهار الفئة';

  @override
  String get hide_category => 'إخفاء الفئة';

  @override
  String get skip_updates => 'التخطي عند تحديث المكتبة';

  @override
  String get show_repository => 'إظهار المستودع';

  @override
  String get hide_repository => 'إخفاء المستودع';

  @override
  String get repository_not_answering => 'لا يستجيب';

  @override
  String get repositories_note =>
      'يكفي عنوان واحد: كل ما فيه من مانغا وأنمي وروايات يظهر في «تصفح»';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحديث',
      many: '$count تحديثًا',
      few: '$count تحديثات',
      two: 'تحديثان',
      one: 'تحديث واحد',
      zero: 'لا تحديثات',
    );
    return '$_temp0';
  }

  @override
  String get show => 'إظهار';

  @override
  String get set_as_default => 'تعيين كافتراضي';

  @override
  String get change_display_mode => 'تغيير وضع العرض';

  @override
  String get activity => 'النشاط';

  @override
  String get continue_reading => 'متابعة';

  @override
  String get show_continue_shelf => 'إظهار ما تقرأه';

  @override
  String get show_active_filters => 'إظهار عوامل التصفية النشطة';

  @override
  String get excluded => 'مستبعد';

  @override
  String get remove_filter => 'إزالة عامل التصفية';

  @override
  String get current_chapter => 'الفصل الحالي';

  @override
  String get current_episode => 'الحلقة الحالية';

  @override
  String get series => 'السلاسل';

  @override
  String get chapters_read => 'الفصول المقروءة';

  @override
  String get read_or_seen => 'المقروء أو المُشاهَد';

  @override
  String get time_spent => 'الوقت المستغرق';

  @override
  String get search_settings => 'البحث في الإعدادات';

  @override
  String get settings_changed_lately => 'تغيّرت مؤخرًا';

  @override
  String reading_mode_for(String name) {
    return 'وضع القراءة لـ $name';
  }

  @override
  String get use_default => 'استخدام الافتراضي';

  @override
  String default_manga_is(String name) {
    return 'الافتراضي للمانغا: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'الافتراضي للأشرطة الطويلة: $name';
  }

  @override
  String get set_default_manga => 'تعيينه افتراضيًا للمانغا';

  @override
  String get set_default_strip => 'تعيينه افتراضيًا للأشرطة الطويلة';

  @override
  String get is_default_manga => 'هذا هو الافتراضي للمانغا';

  @override
  String get is_default_strip => 'هذا هو الافتراضي للأشرطة الطويلة';

  @override
  String get reading_mode_manga => 'وضع قراءة المانغا';

  @override
  String get reading_mode_strips => 'وضع قراءة الأشرطة الطويلة';

  @override
  String get reading_mode_strips_info =>
      'للويبتون والمانهوا وغيرها ذات الصفحات الطويلة جدًا';

  @override
  String get page_options => 'خيارات الصفحة';

  @override
  String get page_layout => 'تخطيط الصفحة والتكبير';

  @override
  String get all_reader_settings => 'كل إعدادات القارئ';

  @override
  String get undo => 'تراجع';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُزيل $count عنوان من السجل',
      many: 'أُزيل $count عنوانًا من السجل',
      few: 'أُزيلت $count عناوين من السجل',
      two: 'أُزيل عنوانان من السجل',
      one: 'أُزيل من السجل',
      zero: 'لم يُزل شيء من السجل',
    );
    return '$_temp0';
  }

  @override
  String get view => 'عرض';

  @override
  String get page_color_white => 'أبيض';

  @override
  String get page_color_black => 'أسود';

  @override
  String get page_color_night => 'ليلي';

  @override
  String get page_color_sepia => 'بني داكن';

  @override
  String get page_color_coffee => 'قهوة';

  @override
  String get page_color_silver => 'فضي';

  @override
  String get page_color_graphite => 'جرافيت';

  @override
  String get page_color_mist => 'ضباب';

  @override
  String get page_color_paper => 'ورق';

  @override
  String get page_color_sky => 'سماء';

  @override
  String get page_color_mint => 'نعناع';

  @override
  String get page_color_honey => 'عسل';

  @override
  String next_episode_in(int seconds) {
    return 'الحلقة التالية بعد $seconds ث';
  }

  @override
  String get stay_on_this_episode => 'البقاء في هذه الحلقة';

  @override
  String get got_it => 'فهمت';

  @override
  String get gesture_brightness => 'اسحب لأعلى أو لأسفل على اليسار لضبط السطوع';

  @override
  String get gesture_volume => 'اسحب لأعلى أو لأسفل على اليمين لضبط الصوت';

  @override
  String get gesture_double_tap_skip =>
      'انقر مرتين على أحد الجانبين للرجوع أو التقدم';

  @override
  String get gesture_drag_seek => 'اسحب جانبيًا للتنقل في الفيديو';

  @override
  String get gesture_long_press_speed => 'اضغط مطولًا للتسريع';

  @override
  String get tap_to_continue => 'انقر في أي مكان للمتابعة';

  @override
  String get empty_library_hint => 'ابحث عن عنوان في التصفّح وأضفه إلى مكتبتك.';

  @override
  String get resume_all_downloads => 'استئناف كل التنزيلات';

  @override
  String get download_failed => 'فشل';

  @override
  String get download_subtitles_missing => 'لم تُجلب الترجمة';

  @override
  String get download_danmaku_missing => 'لم تُجلب تعليقات danmaku';

  @override
  String get download_extras_missing => 'لم تُجلب الترجمة وتعليقات danmaku';

  @override
  String get download_all => 'تنزيل الكل';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل في قائمة الانتظار',
      many: '$count فصلًا في قائمة الانتظار',
      few: '$count فصول في قائمة الانتظار',
      two: 'فصلان في قائمة الانتظار',
      one: 'فصل واحد في قائمة الانتظار',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حلقة في قائمة الانتظار',
      many: '$count حلقة في قائمة الانتظار',
      few: '$count حلقات في قائمة الانتظار',
      two: 'حلقتان في قائمة الانتظار',
      one: 'حلقة واحدة في قائمة الانتظار',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    return 'تمت إضافة $chapters من $_temp0 إلى قائمة الانتظار';
  }

  @override
  String n_selected(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get settings_appearance_summary => 'السمة، لوحة الألوان، التنقل، الخط';

  @override
  String get settings_novel_reader_summary =>
      'الخط، التحكم، القراءة بصوت عالٍ، البحث عن الكلمات';

  @override
  String get learning => 'التعلّم';

  @override
  String get settings_learning_summary => 'كلمات في الفيديو والمانجا والكتب';

  @override
  String get learning_videos => 'الفيديو';

  @override
  String get learning_tap_word => 'النقر على كلمة';

  @override
  String get learning_tap_word_info => 'في الترجمة؛ ينتظر الفيديو أثناء ذلك';

  @override
  String get learning_line_buttons => 'أزرار الجمل';

  @override
  String get learning_line_buttons_info =>
      'الجملة السابقة وإعادة والجملة التالية، في الشريط';

  @override
  String get learning_hidden_line => 'جملة مخفية';

  @override
  String get learning_hidden_line_info => 'مغطاة حتى تضغط عليها مطولًا';

  @override
  String get learning_second_subtitle => 'ترجمة ثانية';

  @override
  String get learning_plain_subtitles => 'حذف الأسماء و[الأصوات]';

  @override
  String get learning_hold_bubble => 'الضغط مطولًا على فقاعة';

  @override
  String get learning_hold_bubble_info => 'يقرأ كلماتها ويفتح البطاقة';

  @override
  String get learning_hold_bubble_google =>
      'يقرأ Google Lens كلماتها، لذا تُرسل الصفحة إليه';

  @override
  String get learning_picture_reader => 'يقرأ الكلمات';

  @override
  String get learning_picture_reader_info => 'تُرسل الصورة إلى Google Lens';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'هذا الـ iPhone',
      'ipad': 'هذا الـ iPad',
      'computer': 'هذا الحاسوب',
      'other': 'هذا الجهاز',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'الكتب';

  @override
  String get learning_hard_words => 'المعنى فوق الكلمات الصعبة';

  @override
  String get learning_hard_words_info =>
      'للكلمات الإنجليزية الأندر من التي تعرفها';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'ما بعد أكثر $countString كلمة شيوعًا';
  }

  @override
  String get learning_story => 'من هذا، القصة حتى الآن';

  @override
  String get learning_story_info => 'يسأل ذكاءك الاصطناعي، حتى صفحتك فقط';

  @override
  String get learning_words => 'الكلمات';

  @override
  String get settings_player_summary => 'التشغيل، الترجمات، الصوت، دانماكو';

  @override
  String get settings_downloads_summary => 'الموقع، المجلدات المحلية، التخزين';

  @override
  String get settings_tracking_summary => 'MyAnimeList وAniList وKitsu وغيرها';

  @override
  String get settings_browse_summary => 'الإضافات، المستودعات، الشبكة';

  @override
  String get settings_security_summary => 'قفل التطبيق، حماية الشاشة';

  @override
  String get settings_about_summary => 'الإصدار، التحديثات، تقارير الأخطاء';

  @override
  String minutes_left(int minutes) {
    return '≈ تبقى $minutes د';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'لم تُحمَّل بعد: $names. افتح عنوانًا لتحميله.';
  }

  @override
  String get group_playback => 'التشغيل';

  @override
  String get group_subtitles => 'الترجمات';

  @override
  String get group_screen => 'الشاشة';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n ث';
  }

  @override
  String get group_network => 'الشبكة';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'أدخل رابطًا يبدأ بـ $scheme';
  }

  @override
  String get group_cleanup => 'التنظيف';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'إزالة $n من العناوين وسجلها؟ لا يمكن التراجع.',
      one: 'إزالة $n عنوان وسجله؟ لا يمكن التراجع.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'صيانة المكتبة';

  @override
  String get group_diagnostics => 'التشخيص';

  @override
  String get update_no_notes => 'لا توجد ملاحظات إصدار.';

  @override
  String update_download_failed(String error) {
    return 'فشل التنزيل: $error';
  }

  @override
  String get update_network_error => 'خطأ في الشبكة أثناء التنزيل.';

  @override
  String get update_write_failed => 'تعذّرت كتابة ملف APK.';

  @override
  String get update_installed_version => 'المثبّت';

  @override
  String get update_new_version => 'الإصدار الجديد';

  @override
  String update_published(String date) {
    return 'نُشر في $date';
  }

  @override
  String get update_pre_release => 'إصدار تجريبي';

  @override
  String get update_notes_features => 'الجديد';

  @override
  String get update_notes_fixes => 'الإصلاحات';

  @override
  String get update_notes_other => 'التحسينات';

  @override
  String get update_hint_install =>
      'يقوم التطبيق بتنزيل التحديث، ثم يطلب منك Android تأكيد التثبيت. تبقى مكتبتك كما هي.';

  @override
  String get update_hint_browser =>
      'تُفتح صفحة الإصدار في المتصفح: نزّل منها ملف نظامك ثم ثبّته.';

  @override
  String get update_hint_ios =>
      'تُفتح صفحة الإصدار في متصفحك: نزّل ملف ‎.ipa منها، ثم وقّعه وثبّته.';

  @override
  String get update_downloading => 'جارٍ التنزيل…';

  @override
  String get update_installing => 'جارٍ فتح أداة التثبيت…';

  @override
  String get update_install_failed => 'تعذّر فتح أداة التثبيت.';

  @override
  String get update_browser_failed => 'تعذّر فتح المتصفح.';

  @override
  String get deselect_all => 'إلغاء تحديد الكل';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر تحديث $count من العناوين',
      one: 'تعذّر تحديث عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'تصاعدي';

  @override
  String get sort_descending => 'تنازلي';

  @override
  String get not_downloaded => 'غير منزَّل';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count من العناوين المتتبَّعة',
      one: 'عنوان واحد متتبَّع',
      zero: 'لا شيء متتبَّع بعد',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'لا يوجد متتبع متصل';

  @override
  String get no_tracker_connected_message =>
      'اطّلع هنا على قوائمك في AniList أو MyAnimeList أو Kitsu.';

  @override
  String get edit_metadata => 'تعديل البيانات الوصفية';

  @override
  String get group_app => 'التطبيق';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count من المصادر',
      one: 'مصدر واحد',
      zero: 'لا توجد مصادر',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'تشغيل: المشغل المصمم لجهاز التحكم بالتلفاز. إيقاف: المشغل الأصلي.';

  @override
  String get anime_only_beta_subtitle =>
      'إخفاء المانغا والروايات في كامل التطبيق. أوقفه لإظهار كل شيء.';

  @override
  String download_queue_start_failed(String error) {
    return 'تعذّر بدء قائمة التنزيل: $error';
  }

  @override
  String get group_interface => 'الواجهة';

  @override
  String get group_navigation => 'التنقل';

  @override
  String get tv_home_beta_subtitle =>
      'رئيسية أنمي على شكل صفوف (المتابعة، الحلقات الجديدة، الفئات) بدل الشبكة المسطحة';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'عنوان FlareSolverr أو Byparr اختياري';

  @override
  String get cloudflare_bypass_proxy_message =>
      'نقطة FlareSolverr أو Byparr. اتركه فارغًا لإيقافه.';

  @override
  String get tap_zone_menu => 'القائمة';

  @override
  String get tap_zone_previous => 'السابق';

  @override
  String get tap_zone_next => 'التالي';

  @override
  String get back_to_series => 'العودة إلى السلسلة';

  @override
  String get keyboard_shortcuts => 'اختصارات لوحة المفاتيح';

  @override
  String get shortcut_previous_page => 'الصفحة السابقة';

  @override
  String get shortcut_next_page => 'الصفحة التالية';

  @override
  String get shortcut_toggle_bars => 'إظهار الأشرطة أو إخفاؤها';

  @override
  String get shortcut_zoom_in => 'تكبير';

  @override
  String get shortcut_zoom_out => 'تصغير';

  @override
  String get shortcut_zoom_reset => 'ملاءمة الصفحة';

  @override
  String get shortcut_wheel_zoom => 'التكبير بالفأرة';

  @override
  String get mouse_wheel => 'العجلة';

  @override
  String get shortcut_leave => 'مغادرة القارئ';

  @override
  String get shortcut_show => 'إظهار هذه الاختصارات';

  @override
  String get color_red => 'أحمر';

  @override
  String get color_blue => 'أزرق';

  @override
  String get color_opacity => 'العتامة';

  @override
  String get volume_keys_paging => 'تقليب الصفحات بأزرار الصوت';

  @override
  String get volume_keys_paging_ios =>
      'يُبقى الصوت عند المنتصف أثناء القراءة كي يعمل الزران، ويعود كما كان عند المغادرة.';

  @override
  String get volume_keys_inverted => 'عكس أزرار الصوت';

  @override
  String get reader_orientation => 'اتجاه الشاشة';

  @override
  String get orientation_free => 'اتباع الجهاز';

  @override
  String get orientation_portrait => 'عمودي';

  @override
  String get orientation_landscape => 'أفقي';

  @override
  String get screen_brightness => 'سطوع الشاشة';

  @override
  String get screen_brightness_system => 'يتبع النظام';

  @override
  String get shortcut_play_pause => 'تشغيل أو إيقاف مؤقت';

  @override
  String shortcut_seek_back(int n) {
    return 'الرجوع $n ث';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'التقدم $n ث';
  }

  @override
  String get shortcut_volume_up => 'رفع الصوت';

  @override
  String get shortcut_volume_down => 'خفض الصوت';

  @override
  String get shortcut_mute => 'كتم الصوت أو إلغاؤه';

  @override
  String shortcut_skip_intro(int n) {
    return 'تخطي المقدمة ($n ث)';
  }

  @override
  String get shortcut_previous_frame => 'الإطار السابق';

  @override
  String get shortcut_next_frame => 'الإطار التالي';

  @override
  String get shortcut_shaders => 'مظللات Anime4K';

  @override
  String get shortcut_shaders_off => 'إيقاف المظللات';

  @override
  String get autoplay_next => 'تشغيل الحلقة التالية تلقائيًا';

  @override
  String get autoplay_next_file => 'تشغيل الملف التالي تلقائيًا';

  @override
  String get autoplay_next_file_info => 'في الكتب الصوتية';

  @override
  String get next_file => 'الملف التالي';

  @override
  String get previous_file => 'الملف السابق';

  @override
  String next_file_in(int seconds) {
    return 'الملف التالي بعد $seconds ث';
  }

  @override
  String get stay_on_this_file => 'البقاء في هذا الملف';

  @override
  String get sleep_file_end => 'نهاية الملف';

  @override
  String get file_ended_early => 'انتهى الملف قبل أوانه';

  @override
  String get audio_track => 'المسار الصوتي';

  @override
  String track_number(int number) {
    return 'المسار $number';
  }

  @override
  String skip_time(String time) {
    return 'تخطي $time';
  }

  @override
  String get back_and_forward => 'الترجيع والتقديم';

  @override
  String cast_unplayable_file(String device) {
    return 'تعذّر على $device تشغيل هذا الملف';
  }

  @override
  String cast_play_on(String device) {
    return 'تشغيل على $device';
  }

  @override
  String get subtitle_preview_sample => 'الرحلة مستمرة.';

  @override
  String get text_style => 'النمط';

  @override
  String get code_editor => 'محرر الشيفرة';

  @override
  String get code_view_code => 'الشيفرة';

  @override
  String get code_view_test => 'اختبار';

  @override
  String get code_view_console => 'وحدة التحكم';

  @override
  String get code_function => 'الدالة';

  @override
  String get code_page => 'الصفحة';

  @override
  String get code_query => 'الاستعلام';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'تشغيل';

  @override
  String get code_executing => 'جارٍ التشغيل…';

  @override
  String get code_no_result => 'لا نتيجة بعد';

  @override
  String get code_no_result_message => 'شغّل دالة لرؤية ما تُرجعه.';

  @override
  String get code_console => 'وحدة التحكم';

  @override
  String get code_no_logs => 'لا سجلات بعد';

  @override
  String get tv_empty_anime_library => 'مكتبة الأنمي فارغة';

  @override
  String get tv_empty_anime_library_hint =>
      'أضف أنمي من التصفح لملء الصفحة الرئيسية';

  @override
  String get browse_anime => 'تصفح الأنمي';

  @override
  String get no_episodes_yet => 'لا حلقات بعد';

  @override
  String get filler => 'حلقة حشو';

  @override
  String get trailer => 'إعلان ترويجي';

  @override
  String get obsolete => 'قديمة';

  @override
  String get group_reading => 'القراءة';

  @override
  String get group_reading_watching => 'القراءة والمشاهدة';

  @override
  String get novel_reader => 'قارئ الروايات';

  @override
  String get all_languages => 'كل اللغات';

  @override
  String get read_count => 'مقروءة';

  @override
  String get watched_count => 'مُشاهَدة';

  @override
  String get heard_count => 'مسموع';

  @override
  String get unheard => 'غير مسموع';

  @override
  String get source_code_error_title => 'لم تعمل شيفرة هذا المصدر';

  @override
  String source_code_error_failed(String what) {
    return 'فشل $what: استخدمت الشاشة قيمة احتياطية لتتمكن من المتابعة';
  }

  @override
  String get copy_error => 'نسخ';

  @override
  String get error_copied => 'تم نسخ الخطأ';

  @override
  String get no_categories_yet => 'لا توجد فئات بعد';

  @override
  String get no_categories_yet_message =>
      'نظّم مكتبتك في فئات تسمّيها وترتّبها بنفسك.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'أعد تعيين مفاتيح القارئ والمشغل';

  @override
  String get shortcut_reset_all => 'إعادة تعيين كل الاختصارات';

  @override
  String get shortcut_press_key => 'اضغط مفتاحًا ليحل محل الحالية…';

  @override
  String shortcut_key_in_use(String action) {
    return 'مستخدم بالفعل في: $action';
  }

  @override
  String get external_browser => 'فتح الروابط الخارجية باستخدام';

  @override
  String get system_default => 'الافتراضي للنظام';

  @override
  String get no_browsers_detected => 'لم يتم اكتشاف متصفحات';

  @override
  String get on_this_device => 'على هذا الجهاز';

  @override
  String get local_tracking => 'التتبع على هذا الجهاز';

  @override
  String get local_tracking_desc =>
      'يحفظ هنا حالة كل سلسلة وتقدمها وتقييمها وتواريخها، بدون حساب. لا يتم إرسال أي شيء. عند إيقافه يبقى ما تم حفظه.';

  @override
  String get track_add_one => 'واحد آخر';

  @override
  String get track_change_match => 'الربط بمدخل آخر';

  @override
  String get track_remove => 'إيقاف التتبع هنا';

  @override
  String get track_remove_local_msg =>
      'سيتم حذف الحالة والتقدم والتقييم والتواريخ من هذا الجهاز';

  @override
  String update_from_repo(String repo) {
    return 'من $repo';
  }

  @override
  String get update_from_other_repo => 'التحديث من مستودع آخر؟';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return 'تم تثبيت $name من $origin. يأتي الإصدار $version من $other: بعد تثبيته، سيحصل $name على تحديثاته من $other. تابع فقط إذا كنت تثق بهذا المستودع.';
  }

  @override
  String get update_all_foreign => 'بعض التحديثات تأتي من مستودع آخر';

  @override
  String get update_all_foreign_msg =>
      'بعد التحديث، ستحصل هذه الإضافات على تحديثاتها من المستودع الجديد. لا تضمّنها إلا إذا كنت تثق به.';

  @override
  String get update_all_skip_foreign => 'من مستودعها فقط';

  @override
  String get device_sync => 'المزامنة بين أجهزتك';

  @override
  String get device_sync_host_section => 'هذا الجهاز كمضيف';

  @override
  String get device_sync_host => 'استضافة المزامنة على هذا الجهاز';

  @override
  String get device_sync_host_info =>
      'تتزامن أجهزتك الأخرى مع هذا الجهاز عبر شبكتك المحلية أو Tailscale، بشكل مشفّر، وفقط بعد الاقتران. أبقِ التطبيق مفتوحًا على هذا الجهاز لتتمكن من المزامنة.';

  @override
  String device_sync_host_running(String port) {
    return 'يستمع على المنفذ $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'المنفذ $taken قيد الاستخدام، لذا يستمع المضيف على المنفذ $port مؤقتًا. ستجده الأجهزة المقترنة من جديد عند عودته إلى المنفذ $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'تعذّر تشغيل المضيف: $error';
  }

  @override
  String get device_sync_add_device => 'إضافة جهاز';

  @override
  String get device_sync_paired_devices => 'الأجهزة المقترنة';

  @override
  String get device_sync_no_paired => 'لا يوجد جهاز مقترن بعد';

  @override
  String device_sync_paired_on(String date) {
    return 'اقترن في $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get device_sync_forget_message =>
      'يتوقف هذا الجهاز عن قبوله فورًا. يمكنه الاقتران مجددًا لاحقًا برمز QR جديد.';

  @override
  String get device_sync_join_section => 'الانضمام إلى مضيف';

  @override
  String get device_sync_join_info =>
      'اقترن بالجهاز الذي يستضيف المزامنة، أو بخادم مزامنة خاص بك. يعرض الجهاز رمز QR الخاص به ضمن «إضافة جهاز».';

  @override
  String get device_sync_scan => 'مسح رمز QR الخاص بالمضيف';

  @override
  String get device_sync_paste => 'لصق رابط اقتران';

  @override
  String get device_sync_link => 'رابط الاقتران';

  @override
  String get device_sync_link_invalid => 'هذا ليس رابط اقتران';

  @override
  String get device_sync_pair => 'اقتران';

  @override
  String get device_sync_link_title => 'الاقتران بهذا الجهاز؟';

  @override
  String device_sync_link_message(String host) {
    return 'ستتم مشاركة مكتبتك وسجلك وإعداداتك مع $host. لا تقترن إلا بجهاز تملكه.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'لم تعمل المزامنة منذ $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter، $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter، الصفحة $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter، الصفحة $page من $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter، مقروء';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter، تمت المشاهدة';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter، التالي: $next';
  }

  @override
  String n_new(int count) {
    return '$count جديدة';
  }

  @override
  String next_named(String name) {
    return 'التالي: $name';
  }

  @override
  String get upcoming => 'القادم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get upcoming_episode => 'حلقة جديدة';

  @override
  String get upcoming_chapter => 'فصل جديد';

  @override
  String release_out_not_at(String source) {
    return 'صدرت، وليست في $source بعد';
  }

  @override
  String get release_looking => 'جارٍ البحث…';

  @override
  String get release_not_there => 'ليست هناك بعد';

  @override
  String get release_there => 'موجودة هناك';

  @override
  String get release_other_sources => 'مصادر أخرى';

  @override
  String get release_no_other_source => 'لا يوجد في أي مصدر آخر';

  @override
  String get nothing_upcoming => 'لا شيء متوقع بعد';

  @override
  String get nothing_that_day => 'لا شيء في هذا اليوم';

  @override
  String get show_all_days => 'عرض كل الأيام';

  @override
  String get no_fixed_day => 'دون يوم ثابت';

  @override
  String get no_dates_known => 'لا مواعيد معروفة بعد';

  @override
  String get around_this_day => 'في هذا اليوم تقريبًا';

  @override
  String last_on(String date) {
    return 'آخرها في $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first، $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first و$second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n يوم تقريبًا',
      many: 'كل $n يومًا تقريبًا',
      few: 'كل $n أيام تقريبًا',
      two: 'كل يومين تقريبًا',
      one: 'كل يوم تقريبًا',
      zero: 'كل $n يوم تقريبًا',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n أسبوع تقريبًا',
      many: 'كل $n أسبوعًا تقريبًا',
      few: 'كل $n أسابيع تقريبًا',
      two: 'كل أسبوعين تقريبًا',
      one: 'كل أسبوع تقريبًا',
      zero: 'كل $n أسبوع تقريبًا',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n شهر تقريبًا',
      many: 'كل $n شهرًا تقريبًا',
      few: 'كل $n أشهر تقريبًا',
      two: 'كل شهرين تقريبًا',
      one: 'كل شهر تقريبًا',
      zero: 'كل $n شهر تقريبًا',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'موعد صدور الحلقات الجديدة';

  @override
  String get when_new_chapters => 'موعد صدور الفصول الجديدة';

  @override
  String get release_worked_out => 'يحدده التطبيق';

  @override
  String release_weekly(String day) {
    return 'كل $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days في $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when، من $source.';
  }

  @override
  String release_from_only(String source) {
    return 'من $source.';
  }

  @override
  String release_calendar(String name) {
    return 'تقويم $name';
  }

  @override
  String release_next(String list) {
    return 'التالي: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number في $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, تقدير من آخر $count من الحلقات. صدر $kept منها في يومه';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, تقدير من آخر $count من الفصول. صدر $kept منها في يومه';
  }

  @override
  String get release_chosen => 'في أيام أختارها';

  @override
  String get release_none => 'لن يصدر المزيد';

  @override
  String get release_none_info => 'يخرج من «القادم» ولا يُبحث له عن جديد';

  @override
  String get release_time => 'الوقت';

  @override
  String get release_any_time => 'أي وقت';

  @override
  String get release_how_often => 'التكرار';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n أسبوع',
      many: 'كل $n أسبوعًا',
      few: 'كل $n أسابيع',
      two: 'كل أسبوعين',
      one: 'كل أسبوع',
      zero: 'كل $n أسبوع',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n أسبوع يوم $day',
      many: 'كل $n أسبوعًا يوم $day',
      few: 'كل $n أسابيع يوم $day',
      two: 'كل أسبوعين يوم $day',
      one: 'كل أسبوع يوم $day',
      zero: 'كل $n أسبوع يوم $day',
    );
    return '$_temp0';
  }

  @override
  String release_every_month(int n) {
    return 'كل شهر في اليوم $n';
  }

  @override
  String release_about(String time) {
    return 'حوالي $time';
  }

  @override
  String get release_seems_over => 'لا يُتوقع المزيد';

  @override
  String get device_sync_pairing => 'جارٍ الاقتران… اقبل هذا الجهاز على المضيف';

  @override
  String get device_sync_paired => 'تم الاقتران بالمضيف';

  @override
  String get device_sync_wrong_code =>
      'رمز خاطئ. اعرض رمز QR جديدًا على المضيف وحاول مرة أخرى.';

  @override
  String get device_sync_refused =>
      'رفض المضيف هذا الجهاز، أو انتهت صلاحية الرمز.';

  @override
  String get device_sync_closed =>
      'المضيف لا يقبل أجهزة جديدة الآن. اعرض رمز QR جديدًا على المضيف وحاول مرة أخرى.';

  @override
  String get device_sync_closed_by_codes =>
      'أُغلق الإقران بعد خمسة رموز خاطئة.';

  @override
  String get device_sync_code_expired => 'انتهت صلاحية هذا الرمز.';

  @override
  String get device_sync_new_code => 'رمز جديد';

  @override
  String get device_sync_unreachable =>
      'تعذّر الوصول إلى المضيف. يجب أن يكون الجهازان على الشبكة نفسها.';

  @override
  String get device_sync_invite_info =>
      'على الجهاز الآخر، افتح الإعدادات ← النسخ الاحتياطي والمزامنة ← مزامنة ← الاقتران بجهاز أو خادم وامسح هذا الرمز، أو الصق الرابط. يعمل مرة واحدة، لمدة 5 دقائق.';

  @override
  String get device_sync_copy_link => 'نسخ الرابط';

  @override
  String get device_sync_link_copied => 'تم نسخ الرابط';

  @override
  String get device_sync_no_network =>
      'هذا الجهاز ليس على شبكة محلية، لذا لا يمكن لأي جهاز آخر الوصول إليه.';

  @override
  String get device_sync_allow_title => 'السماح لهذا الجهاز؟';

  @override
  String device_sync_allow_message(String name) {
    return 'يريد «$name» المزامنة مع هذا الجهاز. اسمح له فقط إن كان جهازك.';
  }

  @override
  String get device_sync_allow => 'سماح';

  @override
  String get device_sync_deny => 'رفض';

  @override
  String get device_sync_switch_title => 'تغيير ما يتزامن معه هذا الجهاز؟';

  @override
  String device_sync_switch_message(String server) {
    return 'يتوقف هذا الجهاز عن المزامنة مع $server. لا يُحذف شيء، لا هنا ولا هناك.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'متزامن مع المضيف على $server';
  }

  @override
  String get device_sync_with_this_device => 'متزامن مع مضيف هذا الجهاز';

  @override
  String get device_sync_leave => 'إيقاف المزامنة مع المضيف';

  @override
  String get stop_syncing => 'إيقاف المزامنة';

  @override
  String get device_sync_stop_host_title => 'إيقاف الاستضافة؟';

  @override
  String get stop_hosting => 'إيقاف الاستضافة';

  @override
  String get device_sync_stop_host_message =>
      'لن تتمكن أجهزتك الأخرى من المزامنة حتى يعود للعمل. ما خزّنه المضيف يبقى على هذا الجهاز.';

  @override
  String get device_sync_scan_hint => 'وجّه الكاميرا نحو رمز QR على المضيف';

  @override
  String get device_sync_no_camera => 'لا يمكن استخدام الكاميرا هنا';

  @override
  String get device_sync_camera_off => 'الوصول إلى الكاميرا متوقف';

  @override
  String sync_refused(String what) {
    return 'رُفضت المزامنة بسبب $what. حدّث Tabiyomi وخادم المزامنة، ثم حاول مرة أخرى.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'هذه العناصر أطول من أن تُزامَن وقد استُبعدت: $items';
  }

  @override
  String get missing_chapters_title => 'الفصول المفقودة';

  @override
  String get missing_episodes_title => 'الحلقات المفقودة';

  @override
  String get missing_chapters_info =>
      'لا يحمل أي فصل من هذه السلسلة هذه الأرقام. قد لا يتوفر في المصدر، أو قد يكون مرقّمًا بشكل مختلف.';

  @override
  String get missing_episodes_info =>
      'لا تحمل أي حلقة من هذا المسلسل هذه الأرقام. قد لا تتوفر في المصدر، أو قد تكون مرقّمة بشكل مختلف.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الفصول $numbers مفقودة',
      one: 'الفصل $numbers مفقود',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'الفصل التالي هو $chapter.';
  }

  @override
  String get warn_missing_chapters => 'التحذير من الفصول المفقودة';

  @override
  String get warn_missing_chapters_subtitle =>
      'قبل الانتقال إلى الفصل التالي، اذكر أرقام الفصول التي سيتم تخطيها.';

  @override
  String get danmaku => 'دانماكو';

  @override
  String get danmaku_failed => 'تعذّر تحميل التعليقات. انقر لإعادة المحاولة.';

  @override
  String get show_danmaku => 'إظهار الدانماكو';

  @override
  String get show_danmaku_subtitle =>
      'تعليقات متحركة من المصدر أو من مواقع أخرى';

  @override
  String get danmaku_outline => 'الحدود';

  @override
  String get danmaku_outline_none => 'بلا';

  @override
  String get danmaku_size => 'الحجم';

  @override
  String get danmaku_area => 'المساحة';

  @override
  String get danmaku_density => 'الكثافة';

  @override
  String get danmaku_hide_spam => 'إخفاء المزعجة';

  @override
  String get danmaku_hide_types => 'إخفاء أنواع التعليقات';

  @override
  String get danmaku_scrolling => 'متحركة';

  @override
  String get danmaku_top => 'أعلى';

  @override
  String get danmaku_bottom => 'أسفل';

  @override
  String get danmaku_repeats => 'المكررة';

  @override
  String get include_danmaku => 'تضمين الدانماكو';

  @override
  String get downloading_file => 'جارٍ تنزيل الملف…';

  @override
  String get file_not_downloaded =>
      'تعذّر تنزيل الملف. تحقق من الاتصال وأعد المحاولة.';

  @override
  String book_file_missing(String folder) {
    return 'الملف ليس في «$folder»: نُقل أو أُعيدت تسميته أو حُذف.';
  }

  @override
  String local_title_missing(String folder) {
    return 'ملفاته ليست في «$folder»: نُقلت أو أُعيدت تسميتها أو حُذفت. تقدمك محفوظ.';
  }

  @override
  String get local_missing_badge => 'مفقود';

  @override
  String get add_new_books_to => 'إضافة الكتب الجديدة إلى';

  @override
  String get keep_books_downloaded_tip =>
      'قد تُزال الكتب في iCloud Drive من هذا الجهاز لتوفير المساحة، وتُنزَّل ثانيةً عند فتحها. لإبقائها هنا، المس المجلد مطولًا في «الملفات» واختر «الاحتفاظ بالتنزيل».';

  @override
  String book_not_added(String folder) {
    return 'تعذّر الوصول إلى «$folder»، فلم يُضف شيء. اختر المجلد مرة أخرى من الإعدادات، التنزيلات والتخزين.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'ليس على هذا الجهاز: المجلد «$folder» غير مُعدّ هنا. أضف المجلد الذي يحتويه وسيُفتح.';
  }

  @override
  String get book_still_downloading =>
      'لا يزال iCloud ينزّل الملف. أعد المحاولة بعد قليل.';

  @override
  String get local_icloud_download_failed =>
      'تعذّر على iCloud تنزيل هذا الكتاب. تحقق من الاتصال وأعد المحاولة.';

  @override
  String book_downloading(String name, String size) {
    return 'جارٍ تنزيل $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'جارٍ تنزيل $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'كتب $format غير مدعومة: $message';
  }

  @override
  String get set_up_folders => 'إعداد المجلدات';

  @override
  String get repick_folder => 'اختيار المجلد من جديد';

  @override
  String book_already_there(String names) {
    return 'موجود بالفعل في مجلد كتبك: $names';
  }

  @override
  String get import_volumes_title => 'مجلدات لعنوان واحد؟';

  @override
  String import_volumes_msg(int count, String name) {
    return 'تبدو هذه الملفات ($count) مجلدات من «$name». أضفها كعنوان واحد، أو أبقِها كتبًا منفصلة.';
  }

  @override
  String get import_volumes_one => 'عنوان واحد';

  @override
  String get import_volumes_separate => 'كتب منفصلة';

  @override
  String delete_local_files_msg(String files) {
    return 'سيُحذف $files من مجلده. سيختفي من كل جهاز يشارك المجلد، ولا يمكن التراجع عن ذلك.';
  }

  @override
  String get added_to_library => 'أُضيف إلى المكتبة';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count كتاب',
      many: 'أُضيف $count كتابًا',
      few: 'أُضيفت $count كتب',
      two: 'أُضيف كتابان',
      one: 'أُضيف كتاب واحد',
      zero: 'لم يُضف أي كتاب',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'جارٍ إضافة $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'تعذّر فتح $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'في نافذة الاختيار، ادخل المجلد الذي تريده ثم انقر «فتح»';

  @override
  String get folders_unavailable => 'لا يمكن اختيار المجلدات في هذا التثبيت';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'وقّعت خدمة التوقيع لديك Tabiyomi بالمعرّف $signed، بينما معرّف التطبيق نفسه $bundle. لا يسمح iOS للتطبيق بفتح المجلدات والملفات في مكانها إلا إذا تطابقا، لذا يتعذر هنا اختيار المجلدات ويفشل فتح كتاب من «الملفات» بـ Tabiyomi. ضع كتبك بدلًا من ذلك في مجلد Tabiyomi نفسه (الملفات › على الـ iPhone ‏› Tabiyomi ‏› local)، فيقرؤها وحده، أو أضفها عبر «استيراد».';
  }

  @override
  String get show_in_files => 'إظهار في «الملفات»';

  @override
  String get remove_from_library => 'إزالة من المكتبة';

  @override
  String get delete_file_everywhere => 'حذف الملف من كل مكان';

  @override
  String local_files_not_deleted(String titles) {
    return 'تعذّر حذف بعض الملفات، لذا تبقى هذه في المكتبة: $titles';
  }

  @override
  String get keep_on_this_device => 'الإبقاء على هذا الجهاز';

  @override
  String get also_delete_downloads => 'حذف ملفاتها المنزَّلة أيضًا';

  @override
  String get backup_restored => 'استُعيدت النسخة الاحتياطية';

  @override
  String get app_lock_turned_off_no_passcode =>
      'قفل التطبيق متوقف: لم يعد في هذا الجهاز رمز دخول أو مقاييس حيوية لفتحه.';

  @override
  String get photos_access_denied =>
      'لا يُسمح لـ Tabiyomi بالإضافة إلى «الصور». اسمح بذلك من الإعدادات > الخصوصية والأمن > الصور.';

  @override
  String get picture_not_saved => 'تعذّر حفظ الصورة';

  @override
  String get picture_not_available => 'لم تُحمَّل الصورة بعد';

  @override
  String get downloads_stay_where_they_are =>
      'تبقى التنزيلات السابقة في مجلدها. ولا يزال التطبيق يجدها ويحذفها هناك ما دام المجلد موجودًا. تذهب التنزيلات الجديدة إلى المجلد الجديد.';

  @override
  String get mark_previous_as_read => 'تعليم السابق كمقروء';

  @override
  String get already_downloaded_or_queued =>
      'منزَّل أو في قائمة الانتظار بالفعل';

  @override
  String get no_unread_to_download => 'لا يوجد غير مقروء لتنزيله';

  @override
  String get no_unwatched_to_download => 'لا يوجد غير مشاهد لتنزيله';

  @override
  String get no_chapters => 'لا توجد فصول';

  @override
  String get no_episodes => 'لا توجد حلقات';

  @override
  String get no_chapters_match_filters => 'لا شيء يطابق عوامل التصفية';

  @override
  String get clear_filters => 'مسح عوامل التصفية';

  @override
  String get pull_to_refresh_chapters => 'اسحب للأسفل لسؤال المصدر مرة أخرى.';

  @override
  String get device_sync_invite_failed =>
      'تعذّر فتح الإقران. تأكد أن هذا الجهاز هو المضيف ثم أعد المحاولة.';

  @override
  String tracker_update_pending(String tracker) {
    return 'تعذّر تحديث $tracker. سيُرسل مرة أخرى عند فتح التطبيق أو عودة الشبكة.';
  }

  @override
  String get tracker_not_sent_yet =>
      'لم يُرسل التقدم بعد: سيُرسل مرة أخرى عند فتح التطبيق أو عودة الشبكة';

  @override
  String tracker_login_failed(String tracker) {
    return 'تعذّر تسجيل الدخول إلى $tracker. أعد المحاولة.';
  }

  @override
  String get shelf_search_results => 'نتائج البحث';

  @override
  String get shelf_continue_watching_series => 'متابعة مشاهدة المسلسلات';

  @override
  String get shelf_continue_watching_movies => 'متابعة مشاهدة الأفلام';

  @override
  String get shelf_watchlist_series => 'مسلسلات قائمة المشاهدة';

  @override
  String get shelf_watchlist_movies => 'أفلام قائمة المشاهدة';

  @override
  String get shelf_trending_series => 'المسلسلات الرائجة';

  @override
  String get shelf_trending_movies => 'الأفلام الرائجة';

  @override
  String get shelf_popular_series => 'المسلسلات الشائعة';

  @override
  String get shelf_popular_movies => 'الأفلام الشائعة';

  @override
  String get shelf_top_series => 'أفضل المسلسلات على الإطلاق';

  @override
  String get shelf_top_movies => 'أفضل الأفلام على الإطلاق';

  @override
  String get shelf_airing_series => 'مسلسلات تُعرض حاليًا';

  @override
  String get shelf_airing_anime => 'أنمي يُعرض حاليًا';

  @override
  String get shelf_popular_anime => 'الأنمي الشائع';

  @override
  String get shelf_upcoming_anime => 'الأنمي القادم';

  @override
  String get shelf_latest_anime => 'أحدث الأنمي';

  @override
  String get shelf_best_rated_anime => 'الأنمي الأعلى تقييمًا';

  @override
  String get shelf_trending_anime => 'الأنمي الرائج';

  @override
  String get shelf_continue_reading => 'متابعة القراءة';

  @override
  String get shelf_popular_manga => 'المانغا الشائعة';

  @override
  String get shelf_top_manga => 'أفضل المانغا';

  @override
  String get shelf_top_manhwa => 'أفضل المانهوا';

  @override
  String get shelf_top_manhua => 'أفضل المانهوا الصينية';

  @override
  String get shelf_upcoming_manga => 'المانغا القادمة';

  @override
  String get shelf_trending_manga => 'المانغا الرائجة';

  @override
  String get shelf_latest_manga => 'أحدث المانغا';

  @override
  String get shelf_best_rated_manga => 'المانغا الأعلى تقييمًا';

  @override
  String get shelf_trending_novels => 'الروايات الرائجة';

  @override
  String get shelf_popular_novels => 'الروايات الشائعة';

  @override
  String get shelf_best_rated => 'الأعلى تقييمًا';

  @override
  String get shelf_most_read => 'الأكثر قراءة';

  @override
  String repositories_not_read(String names) {
    return 'تعذّرت قراءة: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'الإضافات المحدَّثة: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'تعذّر تحديث: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'اسحب للأسفل لقراءة المستودعات مرة أخرى.';

  @override
  String get check_for_extension_updates_subtitle =>
      'يقرأ المستودعات عند فتح التطبيق. اسحب للأسفل في علامة تبويب الإضافات لقراءتها الآن.';

  @override
  String get android_proxy_description =>
      'اختياري: عنوان جهاز يشغّل M-Extension-Server، لتشغيل إضافات Mihon عليه.';

  @override
  String get delete_cookies_message =>
      'يؤدي هذا إلى تسجيل خروجك من موقع هذا المصدر في التطبيق.';

  @override
  String get uninstall_extension_detail =>
      'ستُزال إعداداتها وبيانات الدخول. تبقى العناوين في مكتبتك.';

  @override
  String get needs_page_tap_zones =>
      'شغّل «النقر على الجانبين لقلب الصفحات» لاستخدام هذا.';

  @override
  String get auto_library_update_when =>
      'يبحث في مكتبتك عن فصول جديدة عند فتح التطبيق أو العودة إليه، بعد مرور هذه المدة. لا يعمل أبدًا والتطبيق مغلق.';

  @override
  String get user_agent_reset_hint => 'اتركه فارغًا للعودة إلى الافتراضي.';

  @override
  String get paused => 'متوقف مؤقتًا';

  @override
  String get queued => 'في الانتظار';

  @override
  String get download_empty_chapter => 'أرسل المصدر فصلًا فارغًا';

  @override
  String get drag_to_reorder => 'اسحب لإعادة الترتيب';

  @override
  String get bar_mark_read => 'كمقروء';

  @override
  String get bar_mark_unread => 'كغير مقروء';

  @override
  String get bar_mark_seen => 'كمُشاهَد';

  @override
  String get bar_mark_unseen => 'كغير مُشاهَد';

  @override
  String get bar_mark_previous => 'السابقة';

  @override
  String get bar_unbookmark => 'إزالة الإشارة';

  @override
  String get bar_buttons_title => 'أزرار الشريط';

  @override
  String get bar_buttons_help =>
      'اسحب لتغيير الترتيب. ما تعطّله يبقى ضمن ⋮ في الأعلى.';

  @override
  String get bar_buttons_help_player =>
      'اسحب لتغيير الترتيب. ما تعطّله يبقى في الإعدادات.';

  @override
  String get bar_buttons_help_remote =>
      'استخدم الأسهم لتغيير الترتيب. ما تعطّله يبقى ضمن ⋮ في الأعلى.';

  @override
  String get bar_names => 'الأسماء تحت الأزرار';

  @override
  String get bar_names_info => 'في شاشات القراءة والمشغّل';

  @override
  String get bar_always_there => 'ظاهر دائمًا';

  @override
  String get bar_pages => 'الصفحات';

  @override
  String get bar_mode => 'الوضع';

  @override
  String get bar_crop => 'قص';

  @override
  String get bar_double => 'مزدوج';

  @override
  String get bar_save_page => 'حفظ الصفحة';

  @override
  String get bar_web => 'الويب';

  @override
  String reader_read_from(String group) {
    return 'القراءة من $group';
  }

  @override
  String get reader_read_copy => 'قراءة النسخة الأخرى';

  @override
  String get delete_all_downloads => 'حذف كل التنزيلات';

  @override
  String get delete_all_downloads_message =>
      'سيُحذف كل فصل وحلقة منزَّلة من هذا الجهاز، وتُفرَّغ قائمة التنزيل. تبقى العناوين في مكتبتك.';

  @override
  String get downloads_deleted => 'حُذفت التنزيلات';

  @override
  String get local_folders_read => 'أُعيدت قراءة المجلدات المحلية';

  @override
  String local_folder_overlap(String name) {
    return 'يتداخل هذا مع $name المضاف بالفعل.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'استُعيد الوصول إلى $name.';
  }

  @override
  String get local_folder_cant_reach => 'تعذّر الوصول';

  @override
  String get local_folder_access_lost => 'فُقد الوصول';

  @override
  String get local_folder_repick => 'اختيار من جديد';

  @override
  String get local_folder_change_location => 'تغيير الموقع';

  @override
  String get remove_local_folder => 'إزالة المجلد';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُخفى $count عنوان',
      many: 'سيُخفى $count عنوانًا',
      few: 'ستُخفى $count عناوين',
      two: 'سيُخفى عنوانان',
      one: 'سيُخفى عنوان واحد',
      zero: 'لن يُخفى أي عنوان',
    );
    return 'تبقى ملفاتك في مكانها. $_temp0 حتى يُضاف المجلد من جديد.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      many: '$count عنوانًا',
      few: '$count عناوين',
      two: 'عنوانان',
      one: 'عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'الكل';

  @override
  String get local_empty_no_folder => 'لا توجد مجلدات بعد';

  @override
  String get local_empty_no_folder_msg =>
      'أضف مجلدًا يحوي كتبك أو المانغا أو الأنمي، أو افتح ملفًا من «الملفات».';

  @override
  String get local_empty_no_titles => 'لم يُعثر على شيء في مجلداتك';

  @override
  String get local_formats_novel =>
      'تُقرأ الكتب من ملفات EPUB وMOBI وAZW3 وFB2 وTXT: ملف واحد، أو مجلد لكل عنوان.';

  @override
  String get local_formats_novel_no_web =>
      'تُقرأ الكتب من ملفات EPUB وTXT: ملف واحد، أو مجلد لكل عنوان. صيغ MOBI وAZW3 وFB2 غير مدعومة.';

  @override
  String get local_formats_manga =>
      'كل عنوان مجلد من الفصول: مجلدات صور، أو ملفات CBZ وZIP وCBT وTAR. الصور بصيغ JPG وPNG وWebP.';

  @override
  String get local_formats_anime =>
      'كل عنوان مجلد من ملفات الفيديو (MP4 أو MKV أو MOV أو AVI أو FLV أو WMV أو MPEG) أو الملفات الصوتية. ويمكن أيضًا أن يكون الكتاب الصوتي في ملف واحد (M4B أو MP3 أو M4A أو AAC أو OGG أو Opus أو FLAC) قائمًا بذاته.';

  @override
  String get local_book_in_icloud =>
      'لا يزال هذا الكتاب في iCloud وليس على هذا الجهاز بعد.';

  @override
  String get local_book_in_icloud_short => 'في iCloud';

  @override
  String get local_book_cant_read => 'تتعذر قراءته';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'تعذّرت قراءة $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانان',
      one: 'عنوان واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders مجلد',
      many: '$folders مجلدًا',
      few: '$folders مجلدات',
      two: 'مجلدين',
      one: 'مجلد واحد',
    );
    return '$_temp0 في $_temp1';
  }

  @override
  String get local_source_empty => 'لم يُعثر على شيء بعد';

  @override
  String get local_title_gone => 'لم يعد هذا العنوان في مجلداتك.';

  @override
  String local_folder_name_used(String name) {
    return 'يوجد بالفعل مجلد باسم $name.';
  }

  @override
  String get local_folder_name_invalid => 'لا يمكن أن يحتوي الاسم على / أو \\';

  @override
  String get details => 'التفاصيل';

  @override
  String get sync_pair_again =>
      'لم يعد المضيف يعرف هذا الجهاز. أعد إقرانه بالمضيف من الإعدادات > النسخ الاحتياطي والمزامنة.';

  @override
  String get book_copy => 'نسخ';

  @override
  String get book_highlight => 'تمييز';

  @override
  String get book_note => 'ملاحظة';

  @override
  String get book_go_to_note => 'الانتقال إلى الملاحظة';

  @override
  String get book_copied => 'تم النسخ';

  @override
  String get book_lookup_copy_text => 'نسخ النص المحدد';

  @override
  String book_cannot_open(String message) {
    return 'لا يمكن فتح هذا الكتاب: $message';
  }

  @override
  String get book_cannot_open_now => 'لا يمكن فتح هذا الكتاب الآن.';

  @override
  String get book_format_not_supported =>
      'قارئ هذا الجهاز يفتح كتب EPUB وTXT فقط. حوّل هذا الكتاب إلى EPUB لقراءته هنا.';

  @override
  String get book_back => 'رجوع';

  @override
  String book_back_to_page(String page) {
    return 'العودة إلى الصفحة $page';
  }

  @override
  String get book_back_to_timer => 'العودة إلى حيث بدأ المؤقت';

  @override
  String get bar_listen => 'استماع';

  @override
  String get bar_rotate => 'تدوير';

  @override
  String get bar_scroll => 'تمرير';

  @override
  String book_page(String page) {
    return 'الصفحة $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'فصل $number';
  }

  @override
  String get book_contents => 'المحتويات';

  @override
  String get book_bookmarks => 'الإشارات المرجعية';

  @override
  String get book_highlights => 'التمييزات';

  @override
  String get book_look => 'السمات والإعدادات';

  @override
  String book_page_of(String current, String total) {
    return '$current من $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'الفصل $current من $total';
  }

  @override
  String book_minutes_left(int count) {
    return 'بقي $count د في الفصل';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count صفحة في الفصل',
      many: 'بقيت $count صفحة في الفصل',
      few: 'بقيت $count صفحات في الفصل',
      two: 'بقيت صفحتان في الفصل',
      one: 'بقيت صفحة واحدة في الفصل',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'بقي $time في الكتاب';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get book_status_cycle => 'إظهار تقدم آخر';

  @override
  String get book_highlight_deleted => 'حُذف التمييز';

  @override
  String get book_bookmark_removed => 'أُزيلت الإشارة المرجعية';

  @override
  String get book_incognito_not_saved =>
      'التصفح المتخفي: لا تُحفظ التمييزات والملاحظات.';

  @override
  String get book_underline => 'تسطير';

  @override
  String get book_color_yellow => 'أصفر';

  @override
  String get book_color_green => 'أخضر';

  @override
  String get book_color_blue => 'أزرق';

  @override
  String get book_color_pink => 'وردي';

  @override
  String get book_color_purple => 'بنفسجي';

  @override
  String get book_search_previous => 'النتيجة السابقة';

  @override
  String get book_search_next => 'النتيجة التالية';

  @override
  String book_search_position(int current, int total) {
    return '$current من $total';
  }

  @override
  String get book_settings_reset => 'أُعيد ضبط الإعدادات';

  @override
  String get vocabulary_no_match => 'لا توجد كلمات محفوظة مطابقة';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حُذفت $count كلمة',
      many: 'حُذفت $count كلمة',
      few: 'حُذفت $count كلمات',
      two: 'حُذفت كلمتان',
      one: 'حُذفت الكلمة',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'تصدير';

  @override
  String get book_no_bookmarks =>
      'لا إشارات مرجعية بعد. انقر على الإشارة في الأعلى لتعليم صفحة.';

  @override
  String get book_no_highlights =>
      'لا تمييزات بعد. حدد نصًا لتمييزه أو لإضافة ملاحظة.';

  @override
  String get book_search_hint => 'البحث في هذا الكتاب';

  @override
  String book_go_to_page(String page) {
    return 'الانتقال إلى الصفحة $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'الانتقال إلى الفصل $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'قاموس iOS';

  @override
  String get book_translate_into => 'الترجمة إلى';

  @override
  String get book_second_language => 'اللغة الثانية';

  @override
  String book_second_language_for(String language) {
    return 'للنص المكتوب أصلًا باللغة $language';
  }

  @override
  String get book_lookup => 'بحث';

  @override
  String get book_device_language => 'لغة الجهاز';

  @override
  String get book_lookup_speak => 'نطق';

  @override
  String get book_lookup_save => 'حفظ في المفردات';

  @override
  String get book_lookup_saved => 'حُفظت في المفردات';

  @override
  String get book_lookup_known => 'محفوظة بالفعل';

  @override
  String get book_lookup_saved_empty => 'حُفظت دون معنى';

  @override
  String get book_lookup_removed => 'أُزيلت من المفردات';

  @override
  String get book_lookup_try_part => 'ابحث عن جزء منها:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'تحتاج ترجمة $languages إلى تنزيل لمرة واحدة، ثم تعمل دون اتصال.';
  }

  @override
  String get book_lookup_download => 'تنزيل';

  @override
  String book_lookup_downloading(String languages) {
    return 'جارٍ تجهيز $languages للترجمة على هذا الجهاز';
  }

  @override
  String book_lookup_same(String language) {
    return 'هذا النص باللغة $language أصلًا. اختر لغة ثانية لترجمته إليها.';
  }

  @override
  String get book_lookup_search_languages => 'البحث في اللغات';

  @override
  String get book_lookup_on_device => 'على هذا الجهاز';

  @override
  String get book_lookup_recent => 'الأخيرة';

  @override
  String get book_lookup_all => 'كل اللغات';

  @override
  String get book_chapter_slow => 'يستغرق تحميل هذا الفصل وقتًا طويلًا.';

  @override
  String get book_lookup_instant => 'فتح بطاقة الكلمة فور الضغط المطول';

  @override
  String get book_lookup_edge => 'موضع البطاقة';

  @override
  String get book_lookup_auto => 'تلقائي';

  @override
  String get book_lookup_top => 'أعلى';

  @override
  String get book_lookup_bottom => 'أسفل';

  @override
  String get book_lookup_to_top => 'نقل البطاقة إلى الأعلى';

  @override
  String get book_lookup_to_bottom => 'نقل البطاقة إلى الأسفل';

  @override
  String get book_lookup_in_sentence => 'في هذه الجملة';

  @override
  String get book_lookup_ask_meaning => 'اسأل الذكاء الاصطناعي عن معناها هنا';

  @override
  String get book_lookup_find => 'البحث في هذا الكتاب';

  @override
  String get book_lookup_remove => 'إزالة من المفردات';

  @override
  String get book_translate => 'ترجمة';

  @override
  String get book_dictionary => 'القاموس';

  @override
  String get book_translator => 'المترجم';

  @override
  String get book_lookup_translation => 'الترجمة';

  @override
  String get book_lookup_back => 'رجوع';

  @override
  String get book_pronunciation => 'النطق';

  @override
  String book_lookup_similar(String words) {
    return 'مشابهة: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'لا يوجد «$word» في أي من القواميس.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'لا يوجد مدخل لـ«$word» في $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'تعذّر الوصول إلى $dictionary. تحقق من اتصالك.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return 'رفض $dictionary الطلب.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return 'استجاب $dictionary لكن تعذّرت قراءة رده.';
  }

  @override
  String get book_offline_missing =>
      'القاموس غير المتصل ليس على هذا الجهاز بعد.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'ابحث عن $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return 'يحتاج $name إلى مفتاحك: أضفه ضمن المترجم في إعدادات البحث عن الكلمات.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return 'رفض $name المفتاح$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: طلبات كثيرة جدًا، أو نفدت الحصة$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'تعذّر الوصول إلى $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return 'لم يستجب $name في الوقت المناسب.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return 'لا يستطيع $name ترجمة $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return 'تعذّر على $name ترجمة هذا$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'جرّب $name';
  }

  @override
  String get book_lookup_not_saved => 'تعذّر حفظ الكلمة.';

  @override
  String get book_dictionary_cambridge_zh => 'كامبريدج إنجليزي–صيني';

  @override
  String get book_dictionary_cambridge_zh_short => 'كامبريدج EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'ثنائي اللغة';

  @override
  String get book_dictionary_about_bing => 'ثنائي اللغة، مع أمثلة';

  @override
  String get book_dictionary_about_cambridge_zh => 'ثنائي اللغة، للمتعلمين';

  @override
  String get book_dictionary_about_offline => 'دون اتصال، ثنائي اللغة';

  @override
  String get book_dictionary_about_cambridge => 'للمتعلمين، مع المستويات';

  @override
  String get book_dictionary_about_oxford => 'للمتعلمين';

  @override
  String get book_dictionary_about_longman => 'للمتعلمين';

  @override
  String get book_dictionary_about_google => 'تعريفات قصيرة ومرادفات';

  @override
  String get book_dictionary_about_vocabulary => 'شرح بكلمات بسيطة';

  @override
  String get book_dictionary_en => 'قاموس الإنجليزية';

  @override
  String get book_dictionary_zh => 'قاموس الصينية';

  @override
  String get book_dictionaries => 'القواميس';

  @override
  String get book_dictionary_other => 'قاموس اللغات الأخرى';

  @override
  String get book_dictionaries_order_note =>
      'يجيب أول قاموس مشغَّل. وإذا لم يكن فيه مدخل أو تعذّر الوصول إليه، تحل محله البقية بهذا الترتيب.';

  @override
  String get book_offline_state_missing => 'غير منزَّل';

  @override
  String get book_lookup_card_settings => 'البطاقة';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'غير موجود في $dictionary. من $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why من $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'لا رد من $dictionaries.';
  }

  @override
  String get book_lookup_none_on => 'كل قواميس هذه الكلمة متوقفة.';

  @override
  String get book_lookup_did_you_mean => 'هل تقصد:';

  @override
  String get book_dictionary_about_apple =>
      'قواميس Apple المشغَّلة في إعدادات iOS';

  @override
  String get book_dictionary_about_guifan => 'الصينية القياسية، مع الإنجليزية';

  @override
  String get book_dictionary_about_moedict =>
      'قاموس تايوان، ويشمل الكلمات القديمة';

  @override
  String get book_dictionary_about_hanying => 'ثنائي اللغة';

  @override
  String get book_dictionary_about_cedict =>
      'دون اتصال، ثنائي اللغة · CC-CEDICT ‏(CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'موسوعة';

  @override
  String get book_dictionary_about_wiktionary => 'مجاني، بلغات كثيرة';

  @override
  String get book_lookup_google => 'البحث في Google';

  @override
  String get book_translator_apple => 'ترجمة Apple';

  @override
  String get book_translator_ai => 'نموذج ذكاء اصطناعي';

  @override
  String get book_translator_about_google => 'مجاني، دون مفتاح';

  @override
  String get book_translator_about_apple =>
      'على هذا الـ iPhone: يبقى النص عليه';

  @override
  String get book_translator_about_deepl =>
      'مفتاح DeepL API الخاص بك؛ تمنح الخطة المجانية 500,000 حرف شهريًا';

  @override
  String get book_translator_about_azure =>
      'مفتاح Azure Translator الخاص بك؛ تمنح الفئة المجانية مليوني حرف شهريًا';

  @override
  String get book_translator_about_ai =>
      'الخدمة التي تستخدمها «اسأل الذكاء الاصطناعي»، وتوضح أيضًا معنى الكلمة هنا';

  @override
  String get book_translator_key => 'المفتاح';

  @override
  String get book_translator_region => 'المنطقة';

  @override
  String get book_translator_url => 'عنوان API';

  @override
  String get book_translator_model => 'النموذج';

  @override
  String get book_translator_keys_stay =>
      'تبقى المفاتيح في التخزين الآمن لهذا الجهاز. لا تتم مزامنتها، ولا يمكن أن تحملها إلا نسخة احتياطية مقفلة بكلمة مرور.';

  @override
  String get book_translator_show_key => 'إظهار المفتاح';

  @override
  String get book_translator_hide_key => 'إخفاء المفتاح';

  @override
  String get book_translator_key_failed =>
      'تعذّر تخزين المفتاح على هذا الجهاز. يعمل حتى إغلاق التطبيق.';

  @override
  String get book_form_possessive => 'صيغة الملكية';

  @override
  String get book_form_plural => 'الجمع';

  @override
  String get book_form_past => 'الماضي';

  @override
  String get book_form_past_participle => 'التصريف الثالث';

  @override
  String get book_form_ing => 'اسم الفاعل (ing)';

  @override
  String get book_form_third => 'المفرد الغائب';

  @override
  String get book_form_comparative => 'صيغة المقارنة';

  @override
  String get book_form_superlative => 'صيغة التفضيل';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds من $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'صيغة من $base';
  }

  @override
  String get book_lookup_more => 'المزيد';

  @override
  String get book_lookup_less => 'أقل';

  @override
  String get book_offline_dictionary => 'القاموس غير المتصل';

  @override
  String book_offline_delete_msg(String size) {
    return 'حذف القاموس غير المتصل؟ يجب تنزيله مجددًا لاستخدامه ($size).';
  }

  @override
  String get book_offline_delete_failed => 'تعذّر حذف القاموس.';

  @override
  String book_offline_download(String size) {
    return 'تنزيل ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'جارٍ التنزيل… $percent%';
  }

  @override
  String get book_offline_failed => 'تعذّر تنزيل القاموس.';

  @override
  String get book_auto_slower => 'أبطأ';

  @override
  String get book_auto_faster => 'أسرع';

  @override
  String book_auto_wpm(int words) {
    return '$words كلمة/د';
  }

  @override
  String get book_translate_paragraphs => 'الترجمة تحت الفقرات';

  @override
  String get book_translate_paragraphs_about =>
      'بالمترجم المختار للبحث عن الكلمات';

  @override
  String get book_search_all_chapters => 'البحث في كل الفصول';

  @override
  String get book_search_opened_only =>
      'بُحث في الفصول المنزّلة والمفتوحة فقط، وتُجلب البقية من المصدر';

  @override
  String get book_pictures => 'الصور';

  @override
  String book_picture_number(int number) {
    return 'الصورة $number';
  }

  @override
  String get book_no_pictures => 'لا توجد صور في هذا الكتاب.';

  @override
  String get book_no_pictures_opened =>
      'لا توجد صور في الفصول المفتوحة حتى الآن.';

  @override
  String get book_pictures_all_chapters => 'البحث في كل الفصول';

  @override
  String get book_pictures_opened_only =>
      'لم يُنظر إلا في الفصول التي فُتحت حتى الآن، أما البقية فتُجلب من المصدر';

  @override
  String get book_show_in_book => 'إظهار في الكتاب';

  @override
  String get vocabulary => 'المفردات';

  @override
  String get vocabulary_empty =>
      'تظهر هنا الكلمات التي تحفظها من بطاقة البحث في الكتاب.';

  @override
  String get vocabulary_go_to_place => 'الانتقال إلى الموضع';

  @override
  String get vocabulary_book_gone => 'لم يعد هذا الكتاب في مكتبتك.';

  @override
  String get vocabulary_all_books => 'كل الكتب';

  @override
  String get vocabulary_review => 'مراجعة';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة اليوم',
      many: '$count كلمة اليوم',
      few: '$count كلمات اليوم',
      two: 'كلمتان اليوم',
      one: 'كلمة واحدة اليوم',
      zero: 'لا كلمات اليوم',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'لا شيء مستحق';

  @override
  String vocabulary_review_waits(String when) {
    return 'لا شيء مستحق · التالي $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'التالي $when';
  }

  @override
  String get vocabulary_when_later => 'لاحقًا اليوم';

  @override
  String get vocabulary_when_tomorrow => 'غدًا';

  @override
  String vocabulary_when_day(String day) {
    return 'يوم $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count كلمة اليوم',
      many: 'بقيت $count كلمة اليوم',
      few: 'بقيت $count كلمات اليوم',
      two: 'بقيت كلمتان اليوم',
      one: 'بقيت كلمة واحدة اليوم',
      zero: 'لم يتبقَّ شيء اليوم',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'إظهار الإجابة';

  @override
  String get review_again => 'مجددًا';

  @override
  String get review_hard => 'صعب';

  @override
  String get review_good => 'جيد';

  @override
  String get review_easy => 'سهل';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'انتهت مراجعة اليوم';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رُوجعت $count كلمة',
      many: 'رُوجعت $count كلمة',
      few: 'رُوجعت $count كلمات',
      two: 'رُوجعت كلمتان',
      one: 'رُوجعت كلمة واحدة',
      zero: 'لم تُراجَع أي كلمة',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'عشر أخرى';

  @override
  String get anki_add => 'إضافة إلى Anki';

  @override
  String get anki_export => 'تصدير لـ Anki';

  @override
  String get anki_added => 'أُضيفت إلى Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرسال $count كلمة جديدة',
      many: 'إرسال $count كلمة جديدة',
      few: 'إرسال $count كلمات جديدة',
      two: 'إرسال كلمتين جديدتين',
      one: 'إرسال كلمة جديدة واحدة',
      zero: 'لا كلمات جديدة لإرسالها',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسلت $count كلمة إلى Anki',
      many: 'أُرسلت $count كلمة إلى Anki',
      few: 'أُرسلت $count كلمات إلى Anki',
      two: 'أُرسلت كلمتان إلى Anki',
      one: 'أُرسلت كلمة واحدة إلى Anki',
      zero: 'لم تُرسل أي كلمة إلى Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'تم التحديث في Anki';

  @override
  String get anki_connect_missing =>
      'افتح Anki مع إضافة AnkiConnect لإضافة البطاقات.';

  @override
  String get anki_mobile_missing => 'ثبّت AnkiMobile لإضافة البطاقات.';

  @override
  String anki_failed(String error) {
    return 'لم يقبل Anki البطاقة: $error';
  }

  @override
  String get anki_settings => 'بطاقات Anki';

  @override
  String get anki_button => 'بطاقة بلمسة واحدة';

  @override
  String get anki_button_info => 'زر في بطاقة الكلمة يضيفها إلى Anki فورًا';

  @override
  String get anki_word_audio => 'صوت الكلمة';

  @override
  String get anki_picture => 'صورة';

  @override
  String get anki_deck => 'الرزمة';

  @override
  String get anki_note_type => 'نوع الملاحظة';

  @override
  String get anki_front_field => 'حقل الوجه';

  @override
  String get anki_back_field => 'حقل الظهر';

  @override
  String get anki_profile => 'ملف AnkiMobile الشخصي (اختياري)';

  @override
  String local_scan_failed(String error) {
    return 'تعذّرت قراءة مجلد كتبك: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'تعذّر حفظ مكتبتك: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لا يزال $count كتاب في iCloud: تصل فصولها عبر Wi-Fi أو عند فتحها',
      many:
          'لا يزال $count كتابًا في iCloud: تصل فصولها عبر Wi-Fi أو عند فتحها',
      few: 'لا تزال $count كتب في iCloud: تصل فصولها عبر Wi-Fi أو عند فتحها',
      two: 'لا يزال كتابان في iCloud: تصل فصولهما عبر Wi-Fi أو عند فتحهما',
      one: 'لا يزال كتاب واحد في iCloud: تصل فصوله عبر Wi-Fi أو عند فتحه',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'تعذّرت قراءة $names: تالفة أو مقفلة بإدارة الحقوق الرقمية (DRM)';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'تعذّر فتح $names: ربما نُقل المجلد، أو لم يعد محرك أقراصه أو وصول iCloud متاحًا';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'تعذّر فتح $names: لم يعد الوصول إلى المجلد ممكنًا. اختره من جديد.';
  }

  @override
  String get book_note_hint => 'إضافة ملاحظة';

  @override
  String get book_finished => 'وصلت إلى النهاية';

  @override
  String book_next(String name) {
    return 'التالي: $name';
  }

  @override
  String get book_theme_auto => 'تلقائي';

  @override
  String get book_theme_white => 'أبيض';

  @override
  String get book_theme_paper => 'ورقي';

  @override
  String get book_theme_calm => 'هادئ';

  @override
  String get book_theme_focus => 'تركيز';

  @override
  String get book_theme_quiet => 'ساكن';

  @override
  String get book_theme_night => 'ليلي';

  @override
  String get book_theme_custom => 'مخصص';

  @override
  String get book_font => 'الخط';

  @override
  String get book_font_original => 'الأصلي';

  @override
  String get book_font_zh => 'خط الكتب الصينية';

  @override
  String book_font_delete_msg(String size) {
    return 'حذف هذا الخط؟ يجب تنزيله مجددًا لاستخدامه ($size).';
  }

  @override
  String get book_font_failed => 'تعذّر تنزيل الخط.';

  @override
  String get book_view => 'العرض';

  @override
  String get book_view_books => 'عرض الكتب';

  @override
  String get book_view_web => 'عرض روايات الويب';

  @override
  String get book_view_pages => 'صفحات';

  @override
  String get book_view_scroll => 'تمرير';

  @override
  String get book_stop_at_chapter_ends => 'التوقف عند نهايات الفصول';

  @override
  String get book_page_turn => 'قلب الصفحة';

  @override
  String get book_turn_slide => 'انزلاق';

  @override
  String get book_turn_curl => 'طي';

  @override
  String get book_turn_fade => 'تلاشٍ';

  @override
  String get book_turn_none => 'بلا';

  @override
  String get book_two_pages => 'صفحتان متجاورتان عند العرض الواسع';

  @override
  String get book_taps => 'النقرات';

  @override
  String get book_taps_margins => 'الهوامش تقلب';

  @override
  String get book_taps_forward => 'الجانبان للأمام';

  @override
  String get book_taps_none => 'التحكم فقط';

  @override
  String get book_layout => 'التخطيط';

  @override
  String get book_line_spacing => 'تباعد الأسطر';

  @override
  String get book_as_book => 'كما في الكتاب';

  @override
  String get book_margins => 'الهوامش';

  @override
  String get book_line_length => 'طول السطر';

  @override
  String get book_character_spacing => 'تباعد الأحرف';

  @override
  String get book_word_spacing => 'تباعد الكلمات';

  @override
  String get book_paragraphs => 'الفقرات';

  @override
  String get book_paragraphs_indent => 'بمسافة بادئة';

  @override
  String get book_paragraphs_spaced => 'متباعدة';

  @override
  String get book_justify => 'ضبط النص';

  @override
  String get book_hyphenate => 'تقسيم الكلمات';

  @override
  String get book_bold => 'خط عريض';

  @override
  String get book_publisher_styles => 'تصميم الكتاب';

  @override
  String get book_horizontal_text => 'نص أفقي';

  @override
  String get book_vertical_text => 'كتابة عمودية';

  @override
  String get book_marks => 'العلامات';

  @override
  String get book_no_marks =>
      'لا توجد علامات بعد. اضغط على الإشارة المرجعية في الأعلى، أو حدّد نصًا لتظليله.';

  @override
  String get book_no_notes => 'لا توجد ملاحظات بعد. حدّد نصًا لإضافة ملاحظة.';

  @override
  String book_note_line(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get book_other_buttons => 'الأزرار الأخرى';

  @override
  String get book_jump_title => 'الانتقال إلى';

  @override
  String get book_jump_page => 'صفحة';

  @override
  String get book_jump_chapter => 'فصل';

  @override
  String get book_jump_percent => 'نسبة مئوية';

  @override
  String get book_line_guide => 'دليل السطر';

  @override
  String get book_status_line => 'سطر الحالة';

  @override
  String get book_show_page => 'رقم الصفحة';

  @override
  String get book_show_place => 'رقم الصفحة أو الفصل';

  @override
  String get book_show_pages_left => 'الصفحات المتبقية في الفصل';

  @override
  String get book_show_time_left => 'الوقت المتبقي في الفصل';

  @override
  String get book_show_percent => 'النسبة المئوية من الكتاب';

  @override
  String get book_read_aloud => 'القراءة بصوت عالٍ';

  @override
  String get book_nothing_to_read => 'لا يوجد هنا ما يُقرأ بصوت عالٍ';

  @override
  String get book_sleep_timer => 'مؤقت النوم';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes د';
  }

  @override
  String get book_sleep_chapter_end => 'نهاية الفصل';

  @override
  String get sleep_episode_end => 'نهاية الحلقة';

  @override
  String get sleep_timer_paused => 'أوقفه مؤقت النوم';

  @override
  String sleep_timer_again(String length) {
    return 'أُعيد ضبط مؤقت النوم: $length';
  }

  @override
  String get sleep_time_left => 'الوقت المتبقي';

  @override
  String get sleep_set_for => 'المدة المحددة';

  @override
  String get sleep_stops_at => 'يتوقف عند';

  @override
  String sleep_stops_at_time(String time) {
    return 'يتوقف عند $time';
  }

  @override
  String get sleep_or_at_end => 'أو التوقف عند نهاية';

  @override
  String get sleep_this_chapter => 'هذا الفصل';

  @override
  String get sleep_this_file => 'هذا الملف';

  @override
  String get sleep_this_episode => 'هذه الحلقة';

  @override
  String get sleep_the_book => 'الكتاب';

  @override
  String get sleep_whole_book => 'الكتاب كله';

  @override
  String sleep_in(String time) {
    return 'بعد $time';
  }

  @override
  String get tts_back_to_voice => 'العودة إلى النص المنطوق';

  @override
  String get tts_voice_automatic => 'تلقائي';

  @override
  String get tts_voice_system => 'صوت النظام';

  @override
  String get book_voice => 'الصوت';

  @override
  String get book_voice_premium => 'مميز';

  @override
  String get book_voice_enhanced => 'محسّن';

  @override
  String get book_voice_download => 'الحصول على صوت Apple أفضل';

  @override
  String get book_voice_download_how =>
      'غادر Tabiyomi وافتح إعدادات iOS نفسها (الترس الرمادي)، ثم تسهيلات الاستخدام › القراءة والنطق › الأصوات. اختر اللغة ونزّل صوتًا موسومًا بـ«محسّن» أو «مميز». سيظهر هنا بعدها.';

  @override
  String get speech_rules => 'قواعد النطق';

  @override
  String get speech_rules_empty =>
      'تستبدل القاعدة باسم أو كلمة أو قراءة ما ينبغي أن تُنطق به، قبل أن يقرأها أي صوت.';

  @override
  String get speech_rule_add => 'إضافة قاعدة';

  @override
  String get speech_rule_edit => 'تحرير القاعدة';

  @override
  String get speech_rule_find => 'بحث عن';

  @override
  String get speech_rule_replace => 'انطق بدلًا منه';

  @override
  String get speech_rule_regex => 'تعبير نمطي';

  @override
  String get speech_rule_sample => 'جملة تجريبية';

  @override
  String get speech_rule_silent => 'لا يُنطق';

  @override
  String speech_rule_sounds(String text) {
    return 'يُنطق: $text';
  }

  @override
  String get speech_rule_deleted => 'حُذفت القاعدة';

  @override
  String get removed_from_library => 'أُزيل من المكتبة';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُزيل $count عنوان من المكتبة',
      many: 'أُزيل $count عنوانًا من المكتبة',
      few: 'أُزيلت $count عناوين من المكتبة',
      two: 'أُزيل عنوانان من المكتبة',
      one: 'أُزيل عنوان واحد من المكتبة',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'أُزيل من المكتبة مع الملفات المستوردة';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُلّم $count عنوان كمقروء',
      many: 'عُلّم $count عنوانًا كمقروء',
      few: 'عُلّمت $count عناوين كمقروءة',
      two: 'عُلّم عنوانان كمقروءين',
      one: 'عُلّم عنوان واحد كمقروء',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُلّم $count عنوان كغير مقروء',
      many: 'عُلّم $count عنوانًا كغير مقروء',
      few: 'عُلّمت $count عناوين كغير مقروءة',
      two: 'عُلّم عنوانان كغير مقروءين',
      one: 'عُلّم عنوان واحد كغير مقروء',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'لا شيء في هذه الفئة بعد';

  @override
  String get empty_category_hint =>
      'اضغط مطولًا على عنوان في المكتبة لتحديده، ثم اضبط فئاته.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp2 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp3 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp4 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters فصل جديد في $_temp0',
      many: '$chapters فصلًا جديدًا في $_temp1',
      few: '$chapters فصول جديدة في $_temp2',
      two: 'فصلان جديدان في $_temp3',
      one: 'فصل جديد واحد',
      zero: 'لا فصول جديدة',
    );
    return '$_temp4';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp2 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp3 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles عنوان',
      many: '$titles عنوانًا',
      few: '$titles عناوين',
      two: 'عنوانين',
      one: 'عنوان واحد',
    );
    String _temp4 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters حلقة جديدة في $_temp0',
      many: '$chapters حلقة جديدة في $_temp1',
      few: '$chapters حلقات جديدة في $_temp2',
      two: 'حلقتان جديدتان في $_temp3',
      one: 'حلقة جديدة واحدة',
      zero: 'لا حلقات جديدة',
    );
    return '$_temp4';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تخطت إعدادات التحديث $count عنوان',
      many: 'تخطت إعدادات التحديث $count عنوانًا',
      few: 'تخطت إعدادات التحديث $count عناوين',
      two: 'تخطت إعدادات التحديث عنوانين',
      one: 'تخطت إعدادات التحديث عنوانًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'مُسحت أخطاء التحديث';

  @override
  String get scale_type_fill_screen => 'ملء الشاشة';

  @override
  String get scale_type_shrink => 'تصغير فقط';

  @override
  String get danmaku_outline_thin => 'رفيعة';

  @override
  String get danmaku_outline_thick => 'سميكة';

  @override
  String get danmaku_no_outline => 'بدون إطار';

  @override
  String get player_finding_video => 'جارٍ البحث عن الفيديو';

  @override
  String get player_other_servers => 'جرّب خادمًا آخر';

  @override
  String get player_release_to_cancel => 'ارفع إصبعك للإلغاء';

  @override
  String get player_video_failed => 'لم يُحمَّل هذا الفيديو';

  @override
  String player_video_failed_from(String source) {
    return 'لم يُحمَّل الفيديو من $source';
  }

  @override
  String get danmaku_no_limit => 'بلا حد';

  @override
  String get danmaku_white => 'الكل بالأبيض';

  @override
  String get reload_chapter => 'إعادة تحميل الفصل';

  @override
  String get downloads_disk_full =>
      'لا توجد مساحة تخزين كافية. التنزيلات متوقفة مؤقتًا.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      many: '$count فصلًا في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      few: '$count فصول في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      two: 'فصلان في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      one: 'فصل واحد في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حلقة في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      many: '$count حلقة في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      few: '$count حلقات في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      two: 'حلقتان في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
      one: 'حلقة واحدة في قائمة الانتظار. التنزيلات متوقفة مؤقتًا.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'آخر نسخة احتياطية';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels رواية',
      many: '$novels رواية',
      few: '$novels روايات',
      two: 'روايتان',
      one: 'رواية واحدة',
    );
    return 'في مكتبتك الآن: مانغا $manga، أنمي $anime، $_temp0.';
  }

  @override
  String get device_sync_leave_message =>
      'لا يُحذف شيء، هنا ولا هناك. وما تحذفه هنا في هذه الأثناء يعود إذا انضم هذا الجهاز من جديد.';

  @override
  String get sync_between_devices => 'بين أجهزتك';

  @override
  String get sync_through_storage => 'عبر مساحة تخزين تخصك';

  @override
  String get sync_pair_with => 'الاقتران بجهاز أو خادم';

  @override
  String get sync_pair_with_summary => 'امسح رمزه أو الصق رابطه';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'السماح للآخرين بالاقتران بهذا $_temp0';
  }

  @override
  String get sync_let_others_summary => 'يحتفظ بالمكتبة ما دام التطبيق مفتوحًا';

  @override
  String get webdav_summary => 'Nextcloud أو NAS أو خادمك الخاص';

  @override
  String get webdav_address => 'العنوان';

  @override
  String get webdav_address_invalid => 'هذا ليس عنوانًا';

  @override
  String get webdav_change => 'تغيير العنوان';

  @override
  String get webdav_connect => 'اتصال';

  @override
  String sync_with_name(String name) {
    return 'مع $name';
  }

  @override
  String get sync_other_way => 'المزامنة بطريقة أخرى';

  @override
  String get sync_stop_storage_message =>
      'لا يُحذف شيء، لا هنا ولا في التخزين.';

  @override
  String get storage_away => 'تعذر الوصول إلى التخزين';

  @override
  String get storage_away_help => 'تحقق من الاتصال ومن العنوان.';

  @override
  String get storage_certificate => 'هذا الجهاز لا يثق بشهادته.';

  @override
  String get storage_sign_in => 'الاسم أو كلمة المرور غير صحيحة.';

  @override
  String get storage_forbidden => 'لا يستطيع هذا الحساب حفظ الملفات هناك.';

  @override
  String get storage_not_found => 'لا يوجد شيء في هذا العنوان.';

  @override
  String get storage_not_webdav => 'هذا العنوان لا يستجيب كـ WebDAV.';

  @override
  String get storage_conflict =>
      'لم يتمكن التخزين من وضع الملف هناك. تحقق من العنوان.';

  @override
  String get storage_locked => 'أحد الملفات في التخزين مقفل. حاول لاحقًا.';

  @override
  String get storage_full => 'مساحة التخزين ممتلئة.';

  @override
  String get storage_other => 'رد التخزين بخطأ.';

  @override
  String storage_file_damaged(String device) {
    return 'أحد ملفات $device في التخزين تالف وقد تُرك.';
  }

  @override
  String storage_file_newer(String device) {
    return 'لدى $device إصدار أحدث من Tabiyomi. حدّث هذا الجهاز ليستقبل ما يرسله.';
  }

  @override
  String get storage_device_unnamed => 'جهاز آخر';

  @override
  String get storage_devices_none => 'لم يزامن أي جهاز هنا بعد';

  @override
  String get storage_forget_message =>
      'ستُزال ملفاته من التخزين. ويبقى ما زامنه على أجهزتك.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'كمبيوتر',
      'other': 'جهاز',
    });
    return 'تأخذ أجهزتك الأخرى مكتبة هذا الـ$_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'يحصل هذا $_temp0 على كل ما لدى أجهزتك الأخرى';
  }

  @override
  String get sync_upload_storage_info =>
      'ستحل بيانات هذا الجهاز محل بيانات الأجهزة الأخرى فيما لديها أيضًا. لا يُحذف شيء هناك.';

  @override
  String get sync_download_storage_info =>
      'يجلب كل شيء من التخزين. لا يُحذف شيء على هذا الجهاز.';

  @override
  String get storage_forget_unnamed => 'أتريد إزالة الجهاز الآخر؟';

  @override
  String get download_video_quality => 'جودة الفيديو';

  @override
  String get download_video_quality_subtitle =>
      'أي فيديو يأخذه تنزيل الحلقة عندما يوفر المصدر عدة خيارات.';

  @override
  String get download_video_first => 'الأول لدى المصدر';

  @override
  String get download_video_best => 'الأفضل';

  @override
  String get download_video_smallest => 'الأصغر';

  @override
  String get keep_screen_on_while_downloading =>
      'إبقاء الشاشة مضاءة أثناء التنزيل';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'بدءًا من iOS 26، تستمر التنزيلات التي تبدأها أنت حتى مع قفل الشاشة، أما البقية فتتوقف بعد قليل';

  @override
  String get default_category => 'الفئة الافتراضية';

  @override
  String get default_category_description =>
      'أين يذهب العنوان عند إضافته إلى المكتبة';

  @override
  String get default_category_ask => 'السؤال دائمًا';

  @override
  String get default_category_none => 'بلا فئة';

  @override
  String added_to_category(String name) {
    return 'أُضيف إلى $name';
  }

  @override
  String get change => 'تغيير';

  @override
  String get mark_all_as_read => 'تعليم الكل كمقروء';

  @override
  String get marked_as_read => 'عُلّم كمقروء';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'المانغا',
      'anime': 'الأنمي',
      'other': 'المانغا والأنمي',
    });
    return 'ادمج هذه النسخة في مكتبتك، أو استبدل بها $_temp0 لديك.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'المانغا',
      'anime': 'الأنمي',
      'other': 'المانغا والأنمي',
    });
    return 'يحذف $_temp0 لديك ويضع ما في هذه النسخة مكانها. ويبقى كل ما عدا ذلك كما هو.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'المانغا',
      'anime': 'الأنمي',
      'other': 'المانغا والأنمي',
    });
    return 'جاهز لاستبدال $_temp0 لديك';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'المانغا',
      'anime': 'الأنمي',
      'other': 'المانغا والأنمي',
    });
    return 'يحذف هذا $_temp0 لديك (السلاسل: $currentCount) ويستبدل بها سلاسل هذه النسخة (السلاسل: $backupCount). ويبقى كل ما عدا ذلك كما هو، بما فيه الكتب المحلية. لا يمكن إلغاء ذلك إلا بالتراجع عن هذا التغيير.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'المانغا',
      'anime': 'الأنمي',
      'other': 'المانغا والأنمي',
    });
    return 'استُبدلت بـ$_temp0 لديك سلاسل من النسخة الاحتياطية (العدد: $count).';
  }

  @override
  String get skip_intro_length => 'مدة التخطي';

  @override
  String get danmaku_delay => 'تأخير التعليقات';

  @override
  String get danmaku_delay_hint =>
      'للتعليقات التي تأتي مبكرة جدًا (+) أو متأخرة جدًا (-). يُحفظ لهذه السلسلة.';

  @override
  String get fullscreen_phone_info => 'يخفي الساعة والبطارية أثناء القراءة.';

  @override
  String get restore_kotatsu_warning =>
      'يستبدل هذا المانغا لديك وفئاتها بما في النسخة الاحتياطية. يبقى الأنمي والروايات والكتب المحلية. ولا تُنقل الفصول وتقدم القراءة.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدر غير مثبت: $names',
      many: '$count مصدرًا غير مثبت: $names',
      few: '$count مصادر غير مثبتة: $names',
      two: 'مصدران غير مثبتين: $names',
      one: 'مصدر واحد غير مثبت: $names',
      zero: 'لا توجد مصادر غير مثبتة: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'اسأل الذكاء الاصطناعي';

  @override
  String get ask_grammar => 'القواعد';

  @override
  String get ask_simpler => 'أبسط';

  @override
  String get ask_background => 'السياق';

  @override
  String get ask_field_hint => 'اطرح سؤالك';

  @override
  String get ask_send => 'إرسال';

  @override
  String get ask_stop => 'إيقاف';

  @override
  String get ask_thinking => 'جارٍ التفكير…';

  @override
  String ask_asking(String service) {
    return 'جارٍ سؤال $service…';
  }

  @override
  String get ask_this_iphone => 'هذا الـ iPhone';

  @override
  String get ask_my_computer => 'حاسوبي';

  @override
  String get ask_other_address => 'عنوان آخر';

  @override
  String ask_stood_in(String problem) {
    return '$problem أجاب هذا الـ iPhone بدلًا من ذلك.';
  }

  @override
  String get ask_settings => 'إعدادات «اسأل الذكاء الاصطناعي»';

  @override
  String ask_fail_no_key(String service) {
    return 'لا يوجد مفتاح لـ $service بعد.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return 'يحتاج $service إلى عنوان ونموذج.';
  }

  @override
  String ask_fail_key(String service) {
    return 'لم يقبل $service المفتاح.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'نفد رصيد حساب $service.';
  }

  @override
  String ask_limit_reached(String service) {
    return 'بلغت خدمة $service حدّها.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count رمز في الدقيقة',
      'tokens_day': '$count رمز في اليوم',
      'requests_day': '$count طلب في اليوم',
      'other': '$count طلب في الدقيقة',
    });
    return 'تسمح $service لهذا النموذج بـ$_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'يُستأنف تلقائيًا بعد $seconds ث.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'أعد المحاولة بعد $time.';
  }

  @override
  String get ask_limit_try_later => 'أعد المحاولة لاحقًا.';

  @override
  String get ask_other_model => 'نموذج آخر';

  @override
  String get ask_other_translator => 'مترجم آخر';

  @override
  String ask_fail_network(String service) {
    return 'تعذّر الوصول إلى $service. تحقق من الاتصال.';
  }

  @override
  String ask_fail_timeout(String service) {
    return 'استغرق $service وقتًا طويلًا للرد.';
  }

  @override
  String ask_fail_blocked(String service) {
    return 'حظر $service هذا السؤال.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return 'لا يستطيع $service الإجابة بالنموذج $model. اختر نموذجًا آخر.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return 'يحتاج $model إلى حساب $service مدفوع. اختر نموذجًا آخر.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'لا يُسمح لمفتاح $service الخاص بك باستخدام $model. اختر نموذجًا آخر.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'هذا أطول مما يقبله $service. جرّب تحديدًا أقصر.';
  }

  @override
  String ask_fail_server(String service) {
    return 'لدى $service مشكلة من جانبه. حاول لاحقًا.';
  }

  @override
  String ask_fail_empty(String service) {
    return 'لم يرسل $service أي إجابة.';
  }

  @override
  String get ask_fail_cut => 'قُطعت الإجابة عند حد طولها.';

  @override
  String get ask_stopped => 'تم الإيقاف.';

  @override
  String ask_fail_error(String service, String detail) {
    return 'تعذّر على $service الإجابة: $detail';
  }

  @override
  String get ask_device_off =>
      'شغّل Apple Intelligence في إعدادات الـ iPhone لاستخدام نموذجه.';

  @override
  String get ask_device_downloading => 'لا يزال الـ iPhone ينزّل نموذجه.';

  @override
  String get ask_device_ineligible =>
      'لا يستطيع هذا الـ iPhone تشغيل نموذج Apple.';

  @override
  String get ask_device_old => 'يتطلب نموذج Apple نظام iOS 26.';

  @override
  String get ask_device_language => 'نموذج هذا الـ iPhone لا يتحدث هذه اللغة.';

  @override
  String get ask_device_about => 'مجاني ودون اتصال؛ لا شيء يغادر الـ iPhone';

  @override
  String get ask_keyless_note => 'مجاني دون مفتاح: سؤالان في الدقيقة.';

  @override
  String ask_sent(String service) {
    return 'يتلقى $service النص المحدد وجملته وفقرته، وعنوان الكتاب ومؤلفه، وأسئلتك.';
  }

  @override
  String get ask_sent_device => 'يبقى كل شيء على هذا الـ iPhone.';

  @override
  String get ask_sent_gemini =>
      'تتلقى Google النص المحدد وجملته وفقرته، وعنوان الكتاب ومؤلفه، وأسئلتك، وقد تستخدم ما ترسله المفاتيح المجانية لتحسين منتجاتها.';

  @override
  String get ask_sent_openrouter =>
      'يمرر OpenRouter النص المحدد وجملته وفقرته، وعنوان الكتاب ومؤلفه، وأسئلتك إلى الشركة المشغّلة للنموذج.';

  @override
  String get ask_sent_ovh =>
      'تتلقى OVHcloud النص المحدد وجملته وفقرته، وعنوان الكتاب ومؤلفه، وأسئلتك. وتقول إنها لا تخزّن شيئًا منها.';

  @override
  String get ask_sent_own =>
      'يُرسل النص المحدد وجملته وفقرته، وعنوان الكتاب ومؤلفه، وأسئلتك إلى العنوان الذي كتبته.';

  @override
  String get ask_none => 'لم يُعدّ شيء';

  @override
  String get ask_group_paid => 'مدفوع';

  @override
  String get ask_group_own => 'خاص بك';

  @override
  String get ask_key_optional => 'المفتاح (إن طلبه)';

  @override
  String get ask_get_key => 'الحصول على مفتاح';

  @override
  String get ask_choose_model => 'الاختيار من قائمة الخدمة';

  @override
  String get ask_no_models => 'لا توجد نماذج في القائمة.';

  @override
  String get ask_models_works => 'تعمل';

  @override
  String get ask_models_untried => 'لم تُفحص بعد';

  @override
  String get ask_models_fail => 'لا يعمل';

  @override
  String get ask_models_check => 'فحص';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فحص الكل ($count)',
      one: 'فحص',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'جارٍ الفحص، $done من $total';
  }

  @override
  String get ask_models_patience => 'المهلة لكل إجابة';

  @override
  String get ask_models_patience_about => 'النماذج الأبطأ تنتقل إلى «لا يعمل».';

  @override
  String get ask_models_check_about =>
      'الفحص يطرح على كل نموذج سؤالًا قصيرًا واحدًا.';

  @override
  String get ask_model_credit => 'يحتاج إلى رصيد';

  @override
  String get ask_model_access => 'غير متاح لمفتاحك';

  @override
  String get ask_model_unfit => 'لا يجيب عن الأسئلة';

  @override
  String get ask_model_free => 'مجاني';

  @override
  String ask_model_slow(int seconds) {
    return 'استغرق أكثر من $seconds ث';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds ث';
  }

  @override
  String ask_model_over(int seconds) {
    return 'أكثر من $seconds ث';
  }

  @override
  String ask_model_score(int score) {
    return '$score من 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score من 100';
  }

  @override
  String get ask_sort_both => 'الأفضل';

  @override
  String get ask_sort_fast => 'الأسرع';

  @override
  String get ask_sort_smart => 'الأذكى';

  @override
  String get ask_scores_from =>
      'الأذكى: كم نموذجًا من كل 100 يتفوّق عليه في التصويت الأعمى على Arena. ≈ محسوب من عمره وسعره.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return 'يفكر $model منذ $seconds ث.';
  }

  @override
  String get ask_testing => 'جارٍ الاختبار…';

  @override
  String get ask_answer_in => 'لغة الإجابة';

  @override
  String get ask_save_note => 'حفظ كملاحظة للكلمة';

  @override
  String get ask_note_saved => 'حُفظ في ملاحظة الكلمة';

  @override
  String book_lookup_all_senses(int count) {
    return 'عرض كل المعاني ($count)';
  }

  @override
  String get book_lookup_examples => 'أمثلة';

  @override
  String get book_lookup_has_none => 'لا مدخل';

  @override
  String get book_lookup_no_reply => 'لا رد';

  @override
  String get book_lookup_arrange => 'ترتيب القواميس…';

  @override
  String get book_lookup_wants_key => 'يلزمه مفتاح';

  @override
  String get book_lookup_keys_languages => 'المفاتيح واللغات…';

  @override
  String get ask_meaning => 'المعنى هنا';

  @override
  String get ask_examples => 'أمثلة';

  @override
  String ask_about(String text) {
    return 'اسأل عن «$text»';
  }

  @override
  String get ask_again => 'السؤال مجددًا';

  @override
  String get ask_listen => 'استماع';

  @override
  String get ask_device_stand_in => 'استخدام هذا iPhone عندما لا تستجيب الخدمة';

  @override
  String get ask_who => 'من يجيب؟';

  @override
  String get ask_own_key => 'بمفتاحك الخاص';

  @override
  String get ask_own_key_about =>
      'Gemini وGroq مجانيان، أو ChatGPT وClaude وDeepSeek…';

  @override
  String get ask_add_or_change => 'إضافة أو تغيير…';

  @override
  String get ask_who_answers => 'من يجيب';

  @override
  String get ask_ready => 'جاهز';

  @override
  String get ask_not_ready => 'يلزمه مفتاح';

  @override
  String get ask_add_service => 'إضافة خدمة';

  @override
  String get ask_add_service_about => 'خدمات مجانية ومدفوعة، أو حاسوبك';

  @override
  String get ask_answers => 'الإجابات';

  @override
  String get ask_language => 'اللغة';

  @override
  String get ask_language_app => 'التطبيق';

  @override
  String get ask_language_book => 'الكتاب';

  @override
  String get ask_length => 'الطول';

  @override
  String get ask_length_short => 'قصيرة';

  @override
  String get ask_length_long => 'أطول';

  @override
  String get ask_at_once => 'السؤال عن المعنى فورًا';

  @override
  String get ask_at_once_about => 'بمجرد فتح «اسأل الذكاء الاصطناعي»';

  @override
  String get ask_questions_on_card => 'الأسئلة على البطاقة';

  @override
  String get ask_own_question => 'سؤالك الخاص';

  @override
  String get ask_own_question_hint => 'ما أصل هذه الكلمة؟';

  @override
  String ask_use_service(String service) {
    return 'استخدام $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'إزالة $service';
  }

  @override
  String get ask_suggested => 'مقترح';

  @override
  String ask_works(String service, String seconds) {
    return 'يعمل. أجاب $service خلال $seconds ث.';
  }

  @override
  String get ask_get_free_key => 'الحصول على مفتاح مجاني';

  @override
  String get ask_with_free_key => 'بمفتاح مجاني';

  @override
  String get ask_no_key_about => 'دون مفتاح، سؤالان في الدقيقة';

  @override
  String get ask_group_free_all => 'مجاني';

  @override
  String get ask_translator_needs => 'اختر خدمة للترجمة بها';

  @override
  String ask_removed(String service) {
    return 'تمت إزالة $service';
  }

  @override
  String get manga_reader => 'قارئ المانغا';

  @override
  String get downloads_and_storage => 'التنزيلات والتخزين';

  @override
  String get backup_and_sync => 'النسخ الاحتياطي والمزامنة';

  @override
  String get group_files_sources => 'الملفات والمصادر';

  @override
  String get settings_tab_backup => 'النسخ';

  @override
  String get settings_tab_pages => 'الصفحات';

  @override
  String get settings_tab_controls => 'التحكم';

  @override
  String get settings_tab_page => 'الصفحة';

  @override
  String get settings_tab_controls_screen => 'التحكم والشاشة';

  @override
  String get settings_library_summary => 'التحديثات، الفئات';

  @override
  String get settings_backup_summary =>
      'النسخ الاحتياطية، المزامنة بين الأجهزة';

  @override
  String get settings_voice_per_language => 'يُختار لكل لغة';

  @override
  String settings_needs_on(String name) {
    return 'يظهر عند تشغيل «$name»';
  }

  @override
  String settings_needs_off(String name) {
    return 'يظهر عند إيقاف «$name»';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'يظهر عندما يكون «$name» هو «$value»';
  }

  @override
  String get settings_needs_dark => 'يظهر في السمة الداكنة';

  @override
  String get settings_needs_categories => 'يظهر عند وجود فئات';

  @override
  String get discard_changes => 'تجاهل التغييرات؟';

  @override
  String get discard => 'تجاهل';

  @override
  String get settings_needs_change =>
      'يظهر بعد تغيير في المكتبة يمكن التراجع عنه';

  @override
  String get flash_frequency => 'تواتر الوميض';

  @override
  String get flash_length => 'مدة الوميض';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n صفحة',
      many: 'كل $n صفحة',
      few: 'كل $n صفحات',
      two: 'كل صفحتين',
      one: 'كل صفحة',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n مللي ث';
  }

  @override
  String get video_decoding => 'فك ترميز الفيديو';

  @override
  String get group_scripts => 'النصوص البرمجية';

  @override
  String get subtitle_appearance => 'مظهر الترجمة';

  @override
  String chapter_numbered(int number) {
    return 'الفصل $number';
  }

  @override
  String get add_files => 'إضافة ملفات';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ملف',
      many: '$n ملفًا',
      few: '$n ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'المتبقي $time';
  }

  @override
  String get downloads_by_title_info =>
      'اطّلع على ما يشغله كل عنوان، واحذف الفصول أو الحلقات';

  @override
  String get free_space => 'إخلاء مساحة';

  @override
  String get delete_read_downloads => 'حذف المقروء والمُشاهَد';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تنزيل',
      many: '$count تنزيلًا',
      few: '$count تنزيلات',
      two: 'تنزيلان',
      one: 'تنزيل واحد',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حُذف $count تنزيل',
      many: 'حُذف $count تنزيلًا',
      few: 'حُذفت $count تنزيلات',
      two: 'حُذف تنزيلان',
      one: 'حُذف التنزيل',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'الأكبر أولًا';

  @override
  String page_of(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get unfinished => 'غير مكتمل';

  @override
  String get source_check_title => 'فحص مصادري';

  @override
  String get source_check_subtitle => 'اطلب من كل مصدر مثبت صفحته الأولى';

  @override
  String get source_check_start => 'إعادة الفحص';

  @override
  String get source_check_stop => 'إيقاف';

  @override
  String source_check_progress(int done, int total) {
    return 'جارٍ الفحص: استجاب $done من $total';
  }

  @override
  String source_check_last(String when) {
    return 'آخر فحص: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدر يحتاج إلى انتباه',
      many: '$count مصدرًا يحتاج إلى انتباه',
      few: '$count مصادر تحتاج إلى انتباه',
      two: 'مصدران يحتاجان إلى انتباه',
      one: 'مصدر واحد يحتاج إلى انتباه',
      zero: 'كل مصدر استجاب يعمل',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'في الانتظار';

  @override
  String get source_check_asking => 'جارٍ الفحص';

  @override
  String get source_check_unchecked => 'لم يُفحص';

  @override
  String get source_check_works => 'يعمل';

  @override
  String source_check_slow(int seconds) {
    return 'يعمل لكن ببطء ($seconds ث)';
  }

  @override
  String get source_problem_empty => 'استجاب دون أي عناوين';

  @override
  String get source_problem_browser => 'يحتاج إلى تحقق في المتصفح';

  @override
  String get source_problem_refused => 'رفض الموقع الطلب';

  @override
  String get source_problem_busy => 'طلبات متكررة جدًا: انتظر قليلًا';

  @override
  String get source_problem_page_missing =>
      'الصفحة غير موجودة: ربما انتقل الموقع';

  @override
  String get source_problem_site_not_found => 'لم يُعثر على عنوان الموقع';

  @override
  String get source_problem_no_connection => 'تعذّر الاتصال';

  @override
  String get source_problem_site_down => 'يواجه الموقع مشكلة';

  @override
  String get source_problem_timed_out => 'لا رد في الوقت المناسب';

  @override
  String get source_problem_extension => 'خطأ في الإضافة';

  @override
  String get source_check_open_web => 'فتح في عرض الويب';

  @override
  String get source_check_hide => 'إخفاء المصدر';

  @override
  String source_hidden(String name) {
    return '$name مخفي. يُظهره عامل التصفية في «تصفح» من جديد.';
  }

  @override
  String get sourceless_title => 'عناوين بلا مصدر';

  @override
  String get sourceless_none => 'لكل عنوان في مكتبتك مصدره';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان',
      many: '$count عنوانًا',
      few: '$count عناوين',
      two: 'عنوانان',
      one: 'عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'تثبيته';

  @override
  String get sourceless_installing => 'جارٍ التثبيت';

  @override
  String get missing_sources_title => 'عادت مكتبتك';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مانغا',
      many: '$count مانغا',
      few: '$count مانغا',
      two: 'مانغتان',
      one: 'مانغا واحدة',
      zero: 'لا مانغا',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أنمي',
      many: '$count أنمي',
      few: '$count أنمي',
      two: 'أنميان',
      one: 'أنمي واحد',
      zero: 'لا أنمي',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رواية',
      many: '$count رواية',
      few: '$count روايات',
      two: 'روايتان',
      one: 'رواية واحدة',
      zero: 'لا روايات',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تحتاج إلى $count مصدر لتُفتح:',
      many: 'تحتاج إلى $count مصدرًا لتُفتح:',
      few: 'تحتاج إلى $count مصادر لتُفتح:',
      two: 'تحتاج إلى مصدرين لتُفتح:',
      one: 'تحتاج إلى مصدر واحد لتُفتح:',
      zero: 'لا تحتاج إلى أي مصدر لتُفتح:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تثبيت $count مصدر',
      many: 'تثبيت $count مصدرًا',
      few: 'تثبيت $count مصادر',
      two: 'تثبيت مصدرين',
      one: 'تثبيت مصدر واحد',
      zero: 'لا مصادر لتثبيتها',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'جارٍ تثبيت $index من $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تثبيت $count مصدر',
      many: 'تم تثبيت $count مصدرًا',
      few: 'تم تثبيت $count مصادر',
      two: 'تم تثبيت مصدرين',
      one: 'تم تثبيت مصدر واحد',
      zero: 'لم يُثبّت أي مصدر',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'تثبيت $name';
  }

  @override
  String extension_installed(String name) {
    return 'تم تثبيت $name';
  }

  @override
  String get open => 'فتح';

  @override
  String get later => 'لاحقًا';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count عنوان مصدرها لا يوفره أي من مستودعاتك. تجدها ضمن «عناوين بلا مصدر».',
      many:
          '$count عنوانًا مصدرها لا يوفره أي من مستودعاتك. تجدها ضمن «عناوين بلا مصدر».',
      few:
          '$count عناوين مصدرها لا يوفره أي من مستودعاتك. تجدها ضمن «عناوين بلا مصدر».',
      two: 'عنوانان مصدرهما لا يوفره أي من مستودعاتك. تجدهما ضمن «عناوين بلا مصدر».',
      one: 'عنوان واحد مصدره لا يوفره أي من مستودعاتك. تجده ضمن «عناوين بلا مصدر».',
      zero: 'لا يوجد عنوان مصدره غير متوفر في مستودعاتك.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first و$second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first و$second و$third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان تحتاج إلى مصادرها. أضف المستودعات التي تأتي منها.',
      many: '$count عنوانًا تحتاج إلى مصادرها. أضف المستودعات التي تأتي منها.',
      few: '$count عناوين تحتاج إلى مصادرها. أضف المستودعات التي تأتي منها.',
      two: 'عنوانان يحتاجان إلى مصدريهما. أضف المستودعات التي يأتيان منها.',
      one: 'عنوان واحد يحتاج إلى مصدره. أضف المستودع الذي يأتي منه.',
      zero: 'لا عناوين تحتاج إلى مصادرها.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدر مفقود.',
      many: '$count مصدرًا مفقودًا.',
      few: '$count مصادر مفقودة.',
      two: 'مصدران مفقودان.',
      one: 'مصدر واحد مفقود.',
      zero: 'لا توجد مصادر مفقودة.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوان لا يُفتح بعد.',
      many: '$count عنوانًا لا يُفتح بعد.',
      few: '$count عناوين لا تُفتح بعد.',
      two: 'عنوانان لا يُفتحان بعد.',
      one: 'عنوان واحد لا يُفتح بعد.',
      zero: 'كل العناوين تُفتح.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'البحث في كل المصادر';

  @override
  String get discover => 'استكشاف';

  @override
  String get filter_languages => 'تصفية اللغات';

  @override
  String get own_files => 'ملفاتك';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'الـ iPhone',
      'ipad': 'الـ iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'على هذا $_temp0';
  }

  @override
  String get shelf_this_season => 'هذا الموسم';

  @override
  String get source_advice_browser =>
      'افتحه في عرض الويب، واجتز التحقق، ثم أعد المحاولة.';

  @override
  String site_check_title(String site) {
    return 'يريد $site التأكد من أنك إنسان';
  }

  @override
  String get site_check_advice =>
      'اجتز التحقق مرة واحدة، ثم تُحمَّل هذه الصفحة من تلقاء نفسها.';

  @override
  String get site_check_open => 'فتح التحقق';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنوانًا ينتظره',
      few: '$count عناوين تنتظره',
      two: 'عنوانان ينتظرانه',
      one: 'عنوان واحد ينتظره',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'افتحه في عرض الويب: قد يطلب تحققًا أو تسجيل دخول.';

  @override
  String get source_advice_busy => 'انتظر بضع دقائق ثم أعد المحاولة.';

  @override
  String get source_advice_page_missing =>
      'تحقق من عنوان المصدر في إعداداته، أو حدّث الإضافة.';

  @override
  String get source_advice_site_not_found =>
      'تحقق من اتصالك، ومن عنوان المصدر في إعداداته.';

  @override
  String get source_advice_no_connection => 'تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get source_advice_site_down => 'حاول لاحقًا.';

  @override
  String get source_advice_timed_out =>
      'أعد المحاولة، أو افتحه في عرض الويب لمعرفة ما إذا كان الموقع يعمل.';

  @override
  String get source_advice_extension => 'ابحث عن تحديث للإضافة.';

  @override
  String source_scrambles_pages(String name) {
    return '$name يبعثر صور صفحاته ويحتاج إلى خطوة لا ينفذها هذا التطبيق';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'بيانات صور',
      'zip': 'ملف داخل ZIP',
      'other': 'نص',
    });
    return 'يعيد $name صفحات لا يستطيع هذا التطبيق عرضها بعد ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'رد خادم الإضافات بـ HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'لم يرسل خادم الإضافات أي شيء (HTTP $status). تأكد من أنه يعمل، في الإعدادات > تصفح > خادم الإضافات.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'تعذرت قراءة رد خادم الإضافات (HTTP $status)';
  }

  @override
  String get episode_details => 'تفاصيل الحلقة';

  @override
  String get web_episode_info => 'عناوين الحلقات وصورها من الويب';

  @override
  String get web_episode_info_info =>
      'وكذلك أيام الصدور وعلامات الحشو والتقييمات. يرسل اسم العمل إلى AniList وAniZip، والاسم الصيني إلى Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'تُعرض الحلقة $number يوم $day، $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'تُعرض الحلقة $number اليوم، $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'تُعرض الحلقة $number غدًا، $time';
  }

  @override
  String chapter_expected(String day) {
    return 'فصل جديد متوقع نحو $day';
  }

  @override
  String get chapter_expected_today => 'فصل جديد متوقع اليوم';

  @override
  String get chapter_expected_tomorrow => 'فصل جديد متوقع غدًا';

  @override
  String next_release(String day) {
    return 'الإصدار التالي: $day';
  }

  @override
  String get next_release_today => 'الإصدار التالي: اليوم';

  @override
  String get next_release_tomorrow => 'الإصدار التالي: غدًا';

  @override
  String episode_expected(String day) {
    return 'يُتوقع صدور حلقة جديدة قرابة $day';
  }

  @override
  String get episode_expected_today => 'يُتوقع صدور حلقة جديدة اليوم';

  @override
  String get episode_expected_tomorrow => 'يُتوقع صدور حلقة جديدة غدًا';

  @override
  String get blur_unwatched_pictures => 'تمويه صور الحلقات غير المشاهَدة';

  @override
  String get blur_unwatched_pictures_info => 'تبقى التالية واضحة';

  @override
  String get stall_title => 'التحميل يستغرق وقتًا طويلًا';

  @override
  String get no_internet => 'لا يوجد إنترنت';

  @override
  String get lock_stream_ended => 'انقطع البث';

  @override
  String get lock_file_gone => 'لم يعد الملف موجودًا';

  @override
  String get lock_sound_taken => 'استحوذ تطبيق آخر على الصوت';

  @override
  String try_server(String server) {
    return 'جرّب $server';
  }

  @override
  String get keep_waiting => 'متابعة الانتظار';

  @override
  String get load_again => 'إعادة التحميل';

  @override
  String get reader_translate_page => 'ترجمة الصفحة';

  @override
  String get reader_show_original => 'عرض الأصل';

  @override
  String get reader_translating => 'جارٍ الترجمة…';

  @override
  String get reader_reading_page => 'جارٍ قراءة الصفحة';

  @override
  String reader_words_unread(String name) {
    return 'تعذّر على $name قراءة الصفحة.';
  }

  @override
  String get reader_load_page_again => 'تحميل هذه الصفحة مجددًا';

  @override
  String get reader_load_again_failed => 'تعذّر تحميل هذه الصفحة مجددًا.';

  @override
  String get reader_go_to_page => 'الانتقال إلى صفحة';

  @override
  String get torrent_waiting => 'في انتظار التورنت';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قرين',
      many: '$n قرينًا',
      few: '$n أقران',
      two: 'قرينان',
      one: 'قرين واحد',
      zero: 'لا أقران بعد',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return 'تم تنزيل $percent%';
  }

  @override
  String get torrent_no_peers => 'لم يستجب أي نظير لهذا التورنت';

  @override
  String get scrub_pictures => 'صور أثناء التمرير على الشريط';

  @override
  String get scrub_pictures_info =>
      'يعرض الإطار الذي تسحب إليه على الخط الزمني، ويحمّل من البث قدرًا أكبر قليلًا';

  @override
  String get skip_stream_ads => 'تخطّي الإعلانات في البث';

  @override
  String get skip_stream_ads_info =>
      'يحذف الإعلانات المدرجة في الفيديو عند التشغيل والتنزيل';

  @override
  String subtitle_key_refused(String source) {
    return '$source: المفتاح مرفوض';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: تم بلوغ الحد';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: لا يوجد رد';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: يتعذر الاتصال';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: تم رفض الطلب';
  }

  @override
  String get subtitle_broken => 'تعذّر الفتح';

  @override
  String get subtitle_fragment => 'بضعة أسطر فقط';

  @override
  String get subtitle_other_language => 'بلغة أخرى';

  @override
  String subtitle_loaded(String source) {
    return 'تم تحميل الترجمة: $source';
  }

  @override
  String get cast => 'البث إلى تلفاز';

  @override
  String get cast_searching => 'جارٍ البحث عن أجهزة تلفاز…';

  @override
  String get cast_none_found =>
      'لم يُعثر على Chromecast أو Google TV. يجب أن يكون التلفاز على شبكة Wi-Fi نفسها.';

  @override
  String get cast_local_network =>
      'يحتاج Tabiyomi أيضًا إلى تفعيل «الشبكة المحلية» في «الإعدادات».';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'اختر Apple TV أو تلفازًا يدعم AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'تشغيل الفيديو على $device';
  }

  @override
  String cast_connecting(String device) {
    return 'جارٍ الاتصال بـ $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'جارٍ إعادة الاتصال بـ $device…';
  }

  @override
  String cast_loading(String device) {
    return 'جارٍ التحميل على $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'قيد التشغيل على $device';
  }

  @override
  String get cast_stop => 'إيقاف البث';

  @override
  String get cast_volume => 'مستوى صوت التلفاز';

  @override
  String get cast_torrent => 'لا يمكن تشغيل التورنت على التلفاز.';

  @override
  String get cast_separate_audio =>
      'هذا الصوت ملف منفصل لا يستطيع التلفاز تشغيله مع الفيديو. اختر صوت الفيديو نفسه للبث.';

  @override
  String cast_format(String device, String format) {
    return 'لا يستطيع $device تشغيل فيديو $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return 'لا يستطيع $device تشغيل صوت $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'تعذّر الاتصال بـ $device';
  }

  @override
  String cast_unplayable(String device) {
    return 'تعذّر على $device تشغيل هذا الفيديو';
  }

  @override
  String cast_lost(String device) {
    return 'انقطع الاتصال بـ $device. ربما لا يزال يشغّل.';
  }

  @override
  String cast_ended(String device) {
    return 'انتهى البث إلى $device';
  }

  @override
  String cast_sound_only(String device) {
    return '$device يشغّل الصوت فقط';
  }

  @override
  String get cast_no_network => 'اتصل بشبكة Wi-Fi للبث';

  @override
  String get backup_copy_to_sync =>
      'نسخ النسخ الاحتياطية التلقائية إلى حاسوب المزامنة';

  @override
  String get backup_copy_never => 'لم تُنسخ نسخة احتياطية بعد';

  @override
  String backup_copy_last(String when, String size) {
    return 'آخر نسخة: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'كانت آخر نسخة احتياطية أكبر مما يقبله حاسوب المزامنة (الحد $size)';
  }

  @override
  String get backup_copy_update_host =>
      'حدّث حاسوب المزامنة لحفظ النسخ الاحتياطية عليه';

  @override
  String get backup_copy_needs_auto => 'النسخ الاحتياطي التلقائي متوقف';

  @override
  String get settings_needs_sync_computer => 'يظهر عند الإقران بحاسوب مزامنة';

  @override
  String get settings_needs_paired => 'يظهر بعد اقتران هذا الجهاز';

  @override
  String get sync_backups_title => 'على حاسوب المزامنة';

  @override
  String get sync_backups_loading => 'جارٍ البحث عن النسخ الاحتياطية…';

  @override
  String get sync_backups_none => 'لا نسخ احتياطية هناك بعد';

  @override
  String get sync_backups_unreachable => 'تعذّر الوصول إلى حاسوب المزامنة';

  @override
  String sync_backups_this_device(String name) {
    return '$name (هذا الجهاز)';
  }

  @override
  String get sync_backups_downloading => 'جارٍ تنزيل النسخة الاحتياطية';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done من $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'تعذّر تنزيل النسخة الاحتياطية: $error';
  }

  @override
  String get sync_backups_gone =>
      'لم تعد تلك النسخة الاحتياطية على حاسوب المزامنة';

  @override
  String get device_sync_backups_section => 'النسخ المحفوظة هنا';

  @override
  String get device_sync_backups_info =>
      'تنسخ الأجهزة المقترنة أحدث نسخة احتياطية تلقائية لها هنا. وتُحفظ آخر خمس من كل جهاز.';

  @override
  String get device_sync_backup_delete_title => 'حذف هذه النسخة الاحتياطية؟';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'الكمبيوتر',
      'other': 'الجهاز',
    });
    return 'تُزال نسخة النسخة الاحتياطية الخاصة بـ $name ‏($when) من هذا $_temp0.';
  }

  @override
  String get notify_new_chapters => 'الإشعار بالفصول الجديدة';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'يتحقق بضع مرات في اليوم، حين يسمح $system، ويرسل إشعارًا هادئًا واحدًا بالفصول والحلقات الجديدة.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'الإشعارات متوقفة لـ Tabiyomi. اسمح بها من إعدادات $system، ضمن Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'تحديث التطبيقات في الخلفية متوقف في إعدادات iOS، لذا لا يُبحث عن شيء والتطبيق مغلق.';

  @override
  String get notify_new_chapters_restricted =>
      'يقيّد Android استخدام Tabiyomi للبطارية، لذا لا يُبحث عن شيء والتطبيق مغلق.';

  @override
  String get open_settings => 'فتح الإعدادات';

  @override
  String get turn_on => 'تشغيل';

  @override
  String get not_now => 'ليس الآن';

  @override
  String get new_chapters_title => 'فصول جديدة';

  @override
  String get new_episodes_title => 'حلقات جديدة';

  @override
  String get new_chapters_and_episodes_title => 'فصول وحلقات جديدة';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في $count عنوان',
      many: 'في $count عنوانًا',
      few: 'في $count عناوين',
      two: 'في عنوانين',
      one: 'في عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'إيقاف إشعارات هذا العنوان';

  @override
  String get unmute_title_notifications => 'تشغيل إشعارات هذا العنوان';

  @override
  String tv_hidden_categories(String all) {
    return 'كل العناوين ضمن فئات مخفية.\nاضغط مطولًا على OK فوق «$all» لإظهار إحداها.';
  }

  @override
  String get tv_no_match => 'لا يوجد أنمي مطابق';

  @override
  String tv_no_match_in(String category) {
    return 'لا يوجد أنمي مطابق في «$category»';
  }

  @override
  String get tv_filters_match_none =>
      'لا يوجد أنمي يطابق عوامل التصفية الحالية.\nغيّرها من الزر المجاور للبحث.';

  @override
  String get recently_added => 'المضافة حديثًا';

  @override
  String get tv_category_empty =>
      'لا يوجد أنمي في هذه الفئة بعد.\nأضف عناوين إليها من صفحة تفاصيل العنوان.';

  @override
  String tv_resume_at(String time) {
    return 'عند $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count جديدة';
  }

  @override
  String get decoder_auto_hardware => 'تلقائي (العتاد)';

  @override
  String get decoder_software => 'برمجي (دون العتاد)';

  @override
  String source_has_episode(String number) {
    return 'فيه الحلقة $number';
  }

  @override
  String get source_not_there => 'غير موجودة';

  @override
  String get source_no_answer => 'لم يرد';

  @override
  String get source_playing_now => 'قيد التشغيل الآن';

  @override
  String back_to_source(String source) {
    return 'العودة إلى $source';
  }

  @override
  String get no_other_source_installed => 'لا يوجد مصدر آخر مثبّت';

  @override
  String get auto_server => 'خادم آخر تلقائيًا';

  @override
  String get auto_server_info => 'بعد تعذّر التشغيل أو 20 ثانية بلا صورة';

  @override
  String player_trying_server(String server) {
    return 'جارٍ تجربة $server';
  }

  @override
  String get stream_stats => 'معلومات البث';

  @override
  String get stream_stats_info =>
      'الحجم والترميز والسرعة والإطارات المفقودة فوق الفيديو';

  @override
  String stats_ahead(int seconds) {
    return '$seconds ث محمّلة مسبقًا';
  }

  @override
  String stats_dropped(int count) {
    return '$count مفقودة';
  }

  @override
  String get mobile_data_quality => 'أعلى جودة على بيانات الجوال';

  @override
  String get mobile_data_as_given => 'كما يقدّمها المصدر';

  @override
  String get frame_back => 'الإطار السابق';

  @override
  String get frame_forward => 'الإطار التالي';

  @override
  String get skip_mark_start => 'يبدأ هنا';

  @override
  String get skip_mark_end => 'ينتهي هنا';

  @override
  String skip_mark_at(String time) {
    return 'الصورة عند $time';
  }

  @override
  String get skip_left_after => 'المتبقي من الفيديو بعد النهاية';

  @override
  String get frame => 'إطار';

  @override
  String get unread_only => 'غير المقروء فقط';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُزيل $count من التحديثات',
      one: 'أُزيل من التحديثات',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'لم يُفحص بعد';

  @override
  String get checked_just_now => 'فُحص الآن';

  @override
  String checked_when(String when) {
    return 'فُحص: $when';
  }

  @override
  String get checked_yesterday => 'فُحص أمس';

  @override
  String n_failed(int count) {
    return 'فشل $count';
  }

  @override
  String get check_now => 'افحص الآن';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'بالحلقات الجديدة',
      'other': 'بالفصول الجديدة',
    });
    return 'أعلمني $_temp0';
  }

  @override
  String get install_the_source => 'تثبيت المصدر';

  @override
  String get change_source => 'تغيير المصدر';

  @override
  String get source_not_installed => 'المصدر غير مثبّت';

  @override
  String get show_original => 'عرض الأصل';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown من $count';
  }

  @override
  String get description_not_loaded => 'تعذر تحميل الوصف';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إعادة محاولة $count مصادر',
      one: 'إعادة محاولة مصدر واحد',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source غير مثبّت';
  }

  @override
  String get no_downloads_hint =>
      'يظهر هنا ما تنزّله للقراءة أو المشاهدة دون اتصال.';

  @override
  String get delete_watched_downloads => 'حذف ما شوهد';

  @override
  String get delete_read_only_downloads => 'حذف ما قُرئ';

  @override
  String done_of_total(String done, String total) {
    return '$done من $total';
  }

  @override
  String per_second(String size) {
    return '$size/ث';
  }

  @override
  String get not_set_up => 'غير معدّ';

  @override
  String get not_synced_yet => 'لم تتم المزامنة بعد';

  @override
  String synced_with(String time, String host) {
    return '$time مع $host';
  }

  @override
  String n_left(int count) {
    return 'بقي $count';
  }

  @override
  String n_today(int count) {
    return 'اليوم $count';
  }

  @override
  String get titles_tile => 'العناوين';

  @override
  String get remove_from_continue => 'إزالة من المتابعة';

  @override
  String get removed_from_continue => 'أُزيل من المتابعة';

  @override
  String get title_page => 'صفحة العنوان';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إزالة $count من العناوين',
      one: 'إزالة عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'البحث في كل مصادر $kind';
  }

  @override
  String get search_extensions => 'البحث في الإضافات';

  @override
  String get reset_filters => 'إعادة ضبط المرشحات';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count صفحة',
      few: 'بقيت $count صفحات',
      two: 'بقيت صفحتان',
      one: 'بقيت صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'ثنائي اللغة';

  @override
  String get speech_rules_none => 'لا قواعد بعد';

  @override
  String get not_on_this_device => 'ليس على هذا الجهاز';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'المجلد «$folder» غير مُعدّ هنا. أضف المجلد الذي يحتويه وسيُفتح.';
  }

  @override
  String get cannot_open_title => 'تعذّر الفتح';

  @override
  String get book_cannot_open_title => 'تعذّر فتح هذا الكتاب';

  @override
  String get book_tab_look => 'المظهر';

  @override
  String get book_tab_words => 'الكلمات';

  @override
  String get book_by_day => 'نهارًا';

  @override
  String get book_at_night => 'ليلًا';

  @override
  String get book_all_books => 'كل الكتب';

  @override
  String get book_this_book => 'هذا الكتاب';

  @override
  String get book_own_look => 'لهذا الكتاب مظهر خاص';

  @override
  String get book_use_all_books => 'استخدم مظهر كل الكتب';

  @override
  String get book_font_add => 'إضافة خط';

  @override
  String get book_font_not_one => 'هذا الملف ليس خطًا';

  @override
  String get book_font_remove_msg =>
      'أتزيل هذا الخط من التطبيق؟ يبقى الملف الأصلي.';

  @override
  String get book_is_finished => 'مكتمل';

  @override
  String get books_finished => 'الكتب المكتملة';

  @override
  String get book_mark_finished => 'وضع علامة مكتمل';

  @override
  String get book_mark_not_finished => 'وضع علامة غير مكتمل';

  @override
  String get book_marked_finished => 'وُضعت علامة مكتمل';

  @override
  String get book_marked_not_finished => 'وُضعت علامة غير مكتمل';

  @override
  String get book_search_again => 'ابحث من جديد';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصلًا غير منزّل',
      few: '$count فصول غير منزّلة',
      two: 'فصلان غير منزّلين',
      one: 'فصل واحد غير منزّل',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يُحمَّل $count فصل',
      many: 'لم يُحمَّل $count فصلًا',
      few: 'لم تُحمَّل $count فصول',
      two: 'لم يُحمَّل فصلان',
      one: 'لم يُحمَّل فصل واحد',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'الكتب أيضًا';

  @override
  String get books_wifi_only => 'الكتب عبر Wi-Fi فقط';

  @override
  String get books_too_summary => 'ملفات كتبك المحلية (EPUB ونص)';

  @override
  String books_in_storage(int count, String size) {
    return 'الملفات: $count · $size؛ تجلب الأجهزة الأخرى الملف عند فتحه';
  }

  @override
  String get books_title => 'الكتب في مساحة التخزين';

  @override
  String get books_none => 'لا كتب في مساحة التخزين';

  @override
  String books_fetch_all(int count) {
    return 'جلب الكل ($count)';
  }

  @override
  String get books_fetch => 'جلب';

  @override
  String books_fetching(int done, int total) {
    return 'جارٍ الجلب $done من $total';
  }

  @override
  String get books_remove => 'إزالة من التخزين';

  @override
  String get books_remove_message =>
      'سيُزال من مساحة التخزين. تبقى الملفات على أجهزتك.';

  @override
  String get books_keep_title => 'موجود أيضًا في التخزين';

  @override
  String books_keep_message(String name) {
    return 'يبقى «$name» في مساحة التخزين. هل تزيله من هناك أيضًا؟';
  }

  @override
  String get books_keep => 'إبقاؤه هناك';

  @override
  String get books_not_in_library => 'ليس في مكتبتك';

  @override
  String get book_in_storage_badge => 'في التخزين';

  @override
  String get book_in_storage =>
      'ليس على هذا الجهاز. عند فتحه يُجلب من مساحة التخزين.';

  @override
  String get drive_summary => 'تسجيل الدخول باستخدام Google';

  @override
  String get drive_sign_in_again => 'تسجيل الدخول مجددًا';

  @override
  String get drive_signed_out =>
      'لم تعد Google تقبل تسجيل الدخول هذا. سجّل الدخول مجددًا.';

  @override
  String get drive_busy => 'تطلب Google التمهّل. حاول بعد قليل.';

  @override
  String get drive_not_signed_in => 'لم يكتمل تسجيل الدخول';

  @override
  String get drive_waiting => 'أكمل تسجيل الدخول في المتصفح ثم عُد.';

  @override
  String get drive_done_page => 'تم تسجيل الدخول. يمكنك إغلاق هذه الصفحة.';

  @override
  String place_on_device(String place, String device) {
    return '$place على $device';
  }

  @override
  String place_on_other(String place) {
    return '$place على جهازك الآخر';
  }

  @override
  String get place_go => 'الانتقال إليه';

  @override
  String place_back(String place) {
    return 'العودة إلى $place';
  }

  @override
  String books_count(int count, String size) {
    return 'الملفات: $count · $size';
  }

  @override
  String get book_dictionary_ja => 'قاموس للغة اليابانية';

  @override
  String get dictionary_other_languages => 'أخرى';

  @override
  String dictionary_own_about(String size) {
    return 'قاموسك · دون اتصال · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'قاموسك · مدى شيوع الكلمات · $size';
  }

  @override
  String get dictionary_add => 'إضافة قاموس';

  @override
  String get dictionary_add_about => 'ملف Yomitan ‏(‎.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'جارٍ الإضافة… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return 'تمت إضافة $name';
  }

  @override
  String dictionary_removed(String name) {
    return 'تمت إزالة $name';
  }

  @override
  String get dictionary_not_zip => 'هذا ليس ملف ‎.zip.';

  @override
  String get dictionary_no_index =>
      'ليس قاموس Yomitan: لا يحتوي على index.json.';

  @override
  String get dictionary_format => 'تنسيق Yomitan هذا غير مدعوم.';

  @override
  String get dictionary_empty => 'لا يحتوي هذا القاموس على كلمات أو ترددات.';

  @override
  String get dictionary_broken => 'الملف تالف.';

  @override
  String get dictionary_not_added => 'تعذّرت إضافة القاموس.';

  @override
  String get dictionary_anki_deck => 'مجموعة Anki';

  @override
  String get dictionary_ranks => 'مدى شيوع الكلمة';

  @override
  String lookup_top_words(String count) {
    return 'أول $count';
  }

  @override
  String get dictionary_look_up => 'ابحث عن كلمة';

  @override
  String get dictionary_recent => 'ما بحثت عنه مؤخرًا';

  @override
  String get dictionary_recent_none => 'تظهر هنا الكلمات التي تبحث عنها';

  @override
  String get dictionary_cleared => 'تم مسح القائمة';

  @override
  String get download_limits => 'الحدود';

  @override
  String get download_room => 'مساحة التنزيلات';

  @override
  String get download_room_desc => 'يتوقف التنزيل المسبق والتلقائي هنا';

  @override
  String get download_hours_only => 'في ساعات محددة فقط';

  @override
  String get download_hours_only_desc =>
      'ما يُضاف إلى الطابور تلقائيًا ينتظرها، وما تبدؤه أنت يبدأ فورًا';

  @override
  String get download_hours_from => 'من';

  @override
  String get download_hours_to => 'إلى';

  @override
  String get waiting_for_room => 'بانتظار مساحة';

  @override
  String waiting_until(String time) {
    return 'بانتظار $time';
  }

  @override
  String get download_room_full => 'بلغت التنزيلات حدها';

  @override
  String download_room_full_ask(String size) {
    return 'تشغل $size أو أكثر. هل تريد التنزيل على أي حال؟';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'بلغت التنزيلات $size. بانتظار مساحة: $count.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'ما يُضاف تلقائيًا يبدأ من $from إلى $to. بالانتظار: $count.';
  }

  @override
  String get download_room_raise => 'رفع الحد';

  @override
  String get download_now => 'نزّل الآن';

  @override
  String get tracker_volumes => 'المجلدات';

  @override
  String get bangumi_token => 'رمز الوصول';

  @override
  String get bangumi_token_how =>
      'أنشئ رمز وصول في صفحة Bangumi وانسخه والصقه هنا. تنتهي صلاحيته بعد سنة على الأكثر.';

  @override
  String get bangumi_token_open => 'افتح صفحة رموز Bangumi';

  @override
  String get bangumi_token_refused => 'لم يقبل Bangumi هذا الرمز';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'الأيام المتبقية لرمز Bangumi: $days',
      zero: 'ينتهي رمز Bangumi اليوم',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'رمز جديد';

  @override
  String tracker_dropped_at(int number) {
    return 'تُرك عند $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'سُجلت الحلقة $number';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'سُجل الفصل $number';
  }

  @override
  String get tracker_nothing_to_count => 'سُجل حتى النهاية';

  @override
  String get danmaku_find => 'البحث عن دانماكو';

  @override
  String get danmaku_other_sites => 'مواقع أخرى';

  @override
  String danmaku_comments_count(String count) {
    return '$count تعليقًا';
  }

  @override
  String get danmaku_from_source => 'من المصدر';

  @override
  String get danmaku_from_other_sites => 'دانماكو من مواقع أخرى';

  @override
  String get danmaku_searching => 'جارٍ البحث';

  @override
  String get danmaku_not_there => 'غير موجود';

  @override
  String get danmaku_choose => 'اختيار';

  @override
  String get danmaku_use_it => 'استخدمه';

  @override
  String danmaku_no_answer(String site) {
    return 'لم يرد $site';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'مدته $theirs وهذا الفيديو $ours';
  }

  @override
  String get danmaku_unsure_season => 'غير مؤكد: قد يكون موسمًا آخر';

  @override
  String danmaku_unsure_name(String name) {
    return 'غير مؤكد: وُجد باسم $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show موجود، لكن ليست هذه الحلقة';
  }

  @override
  String danmaku_video_length(String length) {
    return 'مدة هذا الفيديو $length';
  }

  @override
  String get danmaku_choose_show => 'اختر العمل';

  @override
  String get danmaku_choose_episode => 'اختر الحلقة';

  @override
  String get danmaku_choice_stays =>
      'يبقى اختيارك لهذا العمل، وتتبعه الحلقات التالية تلقائيًا.';

  @override
  String get danmaku_search_again => 'البحث تلقائيًا من جديد';

  @override
  String next_in(int seconds) {
    return 'التالي خلال $seconds ث';
  }
}
