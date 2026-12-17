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
  String get history => 'التاريخ';

  @override
  String get browse => 'تصفح';

  @override
  String get more => 'المزيد';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'فتح مدخل عشوائي';

  @override
  String get import => 'استيراد';

  @override
  String get filter => 'مرشح';

  @override
  String get ignore_filters => 'تجاهل مرشح';

  @override
  String get downloaded => 'تم التحميل';

  @override
  String get unread => 'غير مقروء';

  @override
  String get unwatched => 'لم يشاهد';

  @override
  String get started => 'بدأ';

  @override
  String get bookmarked => 'مُرجع';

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
          'أنت بتحذف كل الـ$count $entryTypePlural من هذا الـ$mediaType من المكتبة.',
      one: 'أنت بتحذف الـ$entryType الوحيد من هذا الـ$mediaType من المكتبة.',
    );
    return '$_temp0\nهذا كمان هيشيل الـ$mediaType بالكامل من مكتبتك.\n\nملاحظة: الملفات نفسها مش هتتحذف.';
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
  String get downloaded_chapters => 'الفصول المحملة';

  @override
  String get downloaded_episodes => 'الحلقات المحملة';

  @override
  String get language => 'اللغة';

  @override
  String get local_source => 'مصدر محلي';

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
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'سيتم إزالة تاريخ القراءة لهذا الفصل. هل أنت متأكد؟';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'حسنًا';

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
  String get latest => 'الأحدث';

  @override
  String get extensions => 'الإضافات';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'ترحيل';

  @override
  String get mass_migration_title => 'الهجرة الجماعية';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'معاينة العناصر';

  @override
  String get mass_migration_destination_source => 'المصدر الوجهة';

  @override
  String get mass_migration_no_library_items =>
      'لا توجد عناصر مكتبة متاحة للهجرة الجماعية.';

  @override
  String get mass_migration_no_destination_sources =>
      'لا توجد مصادر وجهة مثبتة متاحة.';

  @override
  String get mass_migration_installed => 'تم التثبيت';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصر',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'اختر المصدر الوجهة';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'البحث عن مطابقات في $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'جاري معالجة العنصر $current من $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'الانتظار لمدة ثانيتين قبل العنصر التالي...';

  @override
  String get mass_migration_waiting_next_migration =>
      'الانتظار لمدة ثانيتين قبل الهجرة التالية...';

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
    return 'المختارة للهجرة: $count';
  }

  @override
  String get mass_migration_finish_review => 'إنهاء المراجعة';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'هجرة العناصر المختارة ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'جاري هجرة العناصر المختارة إلى $source';
  }

  @override
  String get mass_migration_no_items_selected => 'لم يتم اختيار عناصر للهجرة.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'جاري هجرة العنصر $current من $total';
  }

  @override
  String get mass_migration_complete => 'اكتملت الهجرة الجماعية';

  @override
  String get mass_migration_complete_success_message =>
      'تمت معالجة جميع العناصر المختارة بنجاح.';

  @override
  String get mass_migration_complete_partial_message =>
      'انتهت الهجرة مع بقاء بعض العناصر التي لا تزال بحاجة إلى اهتمام يدوي.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source ← $destination';
  }

  @override
  String get mass_migration_processed => 'تمت المعالجة';

  @override
  String get mass_migration_matched => 'متطابق';

  @override
  String get mass_migration_migrated => 'تمت الهجرة';

  @override
  String get mass_migration_skipped => 'تم التخطي';

  @override
  String get mass_migration_failed => 'فشل';

  @override
  String get mass_migration_failed_items => 'العناصر الفاشلة';

  @override
  String get mass_migration_exit => 'الخروج من الهجرة الجماعية';

  @override
  String get mass_migration_no_destination_match =>
      'لم يتم العثور على تطابق في الوجهة';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'الاستعلام: $query';
  }

  @override
  String get mass_migration_skip => 'تخطي';

  @override
  String get mass_migration_loading => 'جاري التحميل...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'اختر نتيجة أخرى';

  @override
  String get mass_migration_source_chapters => 'فصول المصدر';

  @override
  String get mass_migration_destination_chapters => 'فصول الوجهة';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل',
      many: '$count فصل',
      few: '$count فصول',
      two: 'فصلان',
      one: 'فصل واحد',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل مصدر',
      many: '$count فصل مصدر',
      few: '$count فصول مصدر',
      two: 'فصلان للمصدر',
      one: 'فصل مصدر واحد',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصل وجهة',
      many: '$count فصل وجهة',
      few: '$count فصول وجهة',
      two: 'فصلان للوجهة',
      one: 'فصل وجهة واحد',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'لم يتم العثور على فصول.';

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
  String get mass_migration_unknown_chapter => 'فصل غير معروف';

  @override
  String get migrate_confirm => 'الانتقال إلى مصدر آخر';

  @override
  String get clean_database => 'تنظيف قاعدة البيانات';

  @override
  String cleaned_database(num x) {
    return 'تم تنظيف قاعدة البيانات! تمت إزالة $x إدخالات';
  }

  @override
  String get clean_database_desc =>
      'سيؤدي هذا إلى إزالة جميع العناصر التي لم تتم إضافتها إلى المكتبة!';

  @override
  String get incognito_mode => 'وضع التخفي';

  @override
  String get incognito_mode_description => 'يوقف سجل القراءة';

  @override
  String get downloaded_only => 'المحملة فقط';

  @override
  String get downloaded_only_description =>
      'إظهار الإدخالات المحملة فقط في مكتبتك';

  @override
  String get download_queue => 'قائمة الانتظار للتحميل';

  @override
  String get categories => 'الفئات';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get about => 'حول';

  @override
  String get open_source_licenses => 'التراخيص مفتوحة المصدر';

  @override
  String get open_source_licenses_subtitle =>
      'الحزم التي بُنيت بها Mangayomi وتراخيصها';

  @override
  String get open_source_licenses_empty => 'لا تتوفر معلومات عن التراخيص.';

  @override
  String get help => 'مساعدة';

  @override
  String get no_downloads => 'لا توجد تحميلات';

  @override
  String get edit_categories => 'تحرير الفئات';

  @override
  String get add => 'إضافة';

  @override
  String get add_category => 'إضافة فئة';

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
  String get theme => 'الثيم';

  @override
  String get dark_mode => 'الوضع المظلم';

  @override
  String get follow_system_theme => 'اتبع سمة النظام';

  @override
  String get on => 'مفعل';

  @override
  String get off => 'معطل';

  @override
  String get pure_black_dark_mode => 'الوضع المظلم الأسود النقي';

  @override
  String get tint_surfaces_with_palette => 'تلوين الأسطح بلوحة الألوان';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'يلوّن الخلفيات والبطاقات والأشرطة باللوحة المختارة، كما في السابق. عند الإيقاف تبقى محايدة ولا تلوّن اللوحة إلا لون التمييز.';

  @override
  String get timestamp => 'طابع الوقت';

  @override
  String get relative_timestamp => 'طابع الوقت النسبي';

  @override
  String get relative_timestamp_short => 'قصير (اليوم، أمس)';

  @override
  String get relative_timestamp_long => 'طويل (قصير+، منذ عدة أيام)';

  @override
  String get date_format => 'تنسيق التاريخ';

  @override
  String get reader => 'القارئ';

  @override
  String get refresh => 'تحديث';

  @override
  String get reader_subtitle => 'وضع القراءة، العرض، التنقل';

  @override
  String get default_reading_mode => 'وضع القراءة الافتراضي';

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
  String get downloads => 'التحميلات';

  @override
  String get download_location => 'موقع التحميل';

  @override
  String get custom_location => 'موقع مخصص';

  @override
  String get only_on_wifi => 'فقط على الواي فاي';

  @override
  String get save_as_cbz_archive => 'حفظ كأرشيف CBZ';

  @override
  String get delete_download_after_reading => 'حذف التحميل بعد القراءة';

  @override
  String get delete_after_reading_slot => 'أي فصل يُحذف';

  @override
  String get delete_after_reading_last => 'الفصل الذي قُرئ للتو';

  @override
  String delete_after_reading_nth(int n) {
    return 'قبل $n فصول';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'الاحتفاظ ببعض الفصول المقروءة يتيح لك العودة إليها دون اتصال.';

  @override
  String get delete_bookmarked_after_reading =>
      'حذف الفصول المحفوظة بالإشارة المرجعية أيضاً';

  @override
  String get auto_download => 'التنزيل التلقائي';

  @override
  String get download_new_chapters => 'تنزيل الفصول الجديدة';

  @override
  String get download_new_chapters_subtitle =>
      'بعد تحديث المكتبة، أضف إلى قائمة الانتظار الفصول الجديدة غير المقروءة للسلاسل الموجودة في المكتبة.';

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
    return 'الفصول الـ$n التالية';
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
  String get concurrent_downloads => 'التحميلات المتزامنة';

  @override
  String get only_include_pinned_sources => 'تضمين المصادر المثبتة فقط';

  @override
  String get nsfw_sources => 'مصادر NSFW (+18)';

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
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'تفعيل التسجيل';

  @override
  String get share_app_logs => 'مشاركة سجلات التطبيق';

  @override
  String get no_app_logs => 'لا يوجد ملف log.txt!';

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
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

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
  String get by_chapter_number => 'حسب رقم الفصل';

  @override
  String get by_episode_number => 'حسب رقم الحلقة';

  @override
  String get by_upload_date => 'حسب تاريخ الرفع';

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
  String get source_type_single => 'فردي';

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
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'المصدر موجود بالفعل';

  @override
  String get error_when_creating_source => 'خطأ أثناء إنشاء المصدر';

  @override
  String get error_when_updating_source => 'Error when updating source';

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
    return '$n فصول';
  }

  @override
  String missing_chapters(num count) {
    return 'فصول مفقودة: $count';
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
  String get downloaded_chapter => 'الفصل المحمل';

  @override
  String page(Object page) {
    return 'الصفحة $page';
  }

  @override
  String get global_search => 'البحث العام';

  @override
  String get color_blend_level => 'مستوى خلط الألوان';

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
  String get send => 'إرسال';

  @override
  String get delete => 'حذف';

  @override
  String get start_downloading => 'ابدأ التحميل الآن';

  @override
  String get retry => 'إعادة المحاولة';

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
  String get add_chapters => 'إضافة فصول';

  @override
  String get delete_chapters => 'حذف الفصل؟';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'الافتراضي';

  @override
  String get total_chapters => 'مجموع الفصول';

  @override
  String get total_episodes => 'إجمالي الحلقات';

  @override
  String get import_local_file => 'استيراد ملف محلي';

  @override
  String get import_files => 'ملفات';

  @override
  String get split_epub_chapters => 'تقسيم إلى فصول';

  @override
  String get split_epub_chapters_description =>
      'استيراد كل فصل EPUB كإدخال منفصل';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'لم يتم قراءة شيء مؤخراً';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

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
  String get one_tracker => '1 تتبع';

  @override
  String n_tracker(Object n) {
    return '$n تتبعات';
  }

  @override
  String get tracking => 'تتبع';

  @override
  String get syncing => 'مزامنة';

  @override
  String get sync_logged => 'تم تسجيل الدخول بنجاح';

  @override
  String get syncing_subtitle =>
      'قم بمزامنة تقدمك عبر أجهزتك من خلال خادم مستضاف ذاتيًا.';

  @override
  String get last_sync => 'آخر مزامنة في: ';

  @override
  String get sync_login_browser => 'تسجيل الدخول باستخدام المتصفح';

  @override
  String get sync_server => 'عنوان خادم المزامنة';

  @override
  String get sync_starting => 'بدء المزامنة...';

  @override
  String get sync_finished => 'تم الانتهاء من المزامنة';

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
  String get sync_button_sync => 'مزامنة التقدم';

  @override
  String get sync_button_upload => 'رفع فقط';

  @override
  String get sync_button_upload_info =>
      'ستستبدل هذه العملية البيانات البعيدة بالكامل بالبيانات المحلية!';

  @override
  String get sync_button_download => 'تنزيل فقط';

  @override
  String get sync_button_download_info =>
      'ستستبدل هذه العملية البيانات المحلية بالكامل بالبيانات البعيدة!';

  @override
  String get sync_status_not_configured => 'غير متصل';

  @override
  String get sync_status_checking => 'جارٍ التحقق من الاتصال...';

  @override
  String get sync_status_connected => 'متصل';

  @override
  String get sync_status_unauthorized =>
      'انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى';

  @override
  String get sync_status_unreachable => 'تعذر الوصول إلى الخادم';

  @override
  String get sync_section_general => 'عام';

  @override
  String get sync_on => 'تمكين المزامنة';

  @override
  String get sync_auto => 'المزامنة التلقائية';

  @override
  String get sync_auto_warning => 'المزامنة التلقائية هي ميزة تجريبية حاليًا!';

  @override
  String get sync_auto_off => 'إيقاف';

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
  String get dialog_confirm => 'تأكيد';

  @override
  String get description => 'الوصف';

  @override
  String get reorder_navigation => 'تخصيص التنقل';

  @override
  String get reorder_navigation_description =>
      'أعد ترتيب وتبديل كل تنقل حسب احتياجاتك.';

  @override
  String get floating_navigation_bar => 'شريط تنقل عائم';

  @override
  String get floating_navigation_bar_description =>
      'استخدام كبسولة عائمة بدل شريط التنقل الثابت.';

  @override
  String get show_updates_badge => 'إظهار شارة على أيقونة التحديثات';

  @override
  String get show_updates_badge_description =>
      'تحسب الفصول التي عُثر عليها منذ آخر فتح للتحديثات.';

  @override
  String get full_screen_player => 'استخدام الشاشة الكاملة';

  @override
  String get full_screen_player_info =>
      'استخدام الشاشة الكاملة تلقائيًا عند تشغيل الفيديو.';

  @override
  String episode_progress(Object n) {
    return 'التقدم: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n حلقات';
  }

  @override
  String missing_episodes(num count) {
    return 'حلقات مفقودة: $count';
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
  String get download => 'تحميل';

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
    return 'هل ترغب في إلغاء تثبيت امتداد $ext؟';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'انقر مرتين للبحث في كل $type';
  }

  @override
  String get show_nav_double_tap_tooltip => 'إظهار تلميح البحث بالنقر المزدوج';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'إظهار تلميح على وجهات مانغا/أنمي/روايات يوضح أن النقر المزدوج يفتح البحث الشامل.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" موجود بالفعل في مكتبتك عبر $source.';
  }

  @override
  String get add_anyway => 'إضافة على أي حال';

  @override
  String get extension_detail => 'تفاصيل الامتداد';

  @override
  String get scale_type => 'نوع التحجيم';

  @override
  String get scale_type_fit_screen => 'ملاءمة الشاشة';

  @override
  String get scale_type_stretch => 'تمديد';

  @override
  String get scale_type_fit_width => 'ملاءمة العرض';

  @override
  String get scale_type_fit_height => 'ملاءمة الارتفاع';

  @override
  String get scale_type_original_size => 'الحجم الأصلي';

  @override
  String get scale_type_smart_fit => 'ملاءمة ذكية';

  @override
  String get page_preload_amount => 'كمية تحميل الصفحات مسبقاً';

  @override
  String get page_preload_amount_subtitle =>
      'عدد الصفحات التي يتم تحميلها مسبقاً أثناء القراءة. القيم الأعلى توفر تجربة قراءة أكثر سلاسة، ولكنها تتطلب استخدام أكبر للذاكرة المؤقتة والشبكة.';

  @override
  String get image_loading_error => 'تعذر تحميل هذه الصورة';

  @override
  String get add_episodes => 'إضافة حلقات';

  @override
  String get video_quality => 'الجودة';

  @override
  String get video_subtitle => 'الترجمة';

  @override
  String get check_for_extension_updates => 'البحث عن تحديثات الامتداد';

  @override
  String get auto_extensions_updates => 'تحديثات الامتداد التلقائية';

  @override
  String get auto_extensions_updates_subtitle =>
      'سيتم تحديث الامتداد تلقائياً عند توفر إصدار جديد.';

  @override
  String get check_for_app_updates => 'تحقق من تحديثات التطبيق عند بدء التشغيل';

  @override
  String get reading_mode => 'وضع القراءة';

  @override
  String get custom_filter => 'فلتر مخصص';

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
  String get cancel_all_for_this_series => 'إلغاء الكل لهذه السلسلة';

  @override
  String get move_to_top => 'نقل إلى الأعلى';

  @override
  String get move_series_to_top => 'نقل السلسلة إلى الأعلى';

  @override
  String get move_to_bottom => 'نقل إلى الأسفل';

  @override
  String get move_series_to_bottom => 'نقل السلسلة إلى الأسفل';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String login_into(Object tracker) {
    return 'تسجيل الدخول إلى $tracker';
  }

  @override
  String get email_adress => 'عنوان البريد الإلكتروني';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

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
      'لا يتوفر في النظام خدمة إدارة المفاتيح، لذا لا يمكن حفظ كلمة المرور بأمان.\n\nهل تريد حفظها غير مشفرة في قاعدة البيانات المحلية؟';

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
  String get library_entries => 'مدخلات المكتبة';

  @override
  String get chapters_and_episode => 'الفصول والحلقات';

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
  String get restore_backup_warning_title =>
      'استعادة النسخة الاحتياطية ستؤدي إلى الكتابة فوق جميع البيانات الحالية.\n\nهل تريد الاستمرار في الاستعادة؟';

  @override
  String get restore_sync_question_title => 'مزامنة هذه الاستعادة؟';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'نعم، مزامنة';

  @override
  String get restore_sync_disabled_question_title => 'المزامنة معطلة حالياً';

  @override
  String get restore_sync_disabled_question_message =>
      'المزامنة متوقفة. هل تريد إعادة تفعيلها ورفع البيانات المستعادة إلى الخادم؟';

  @override
  String get restore_sync_question_reenable => 'نعم، إعادة تفعيل ومزامنة';

  @override
  String get restore_sync_question_keep_disabled => 'الإبقاء معطلة';

  @override
  String get restore_sync_uploading =>
      'جارٍ مزامنة البيانات المستعادة مع الخادم…';

  @override
  String get restore_sync_upload_success =>
      'تمت مزامنة البيانات المستعادة مع الخادم';

  @override
  String get services => 'الخدمات';

  @override
  String get tracking_warning_info =>
      'مزامنة في اتجاه واحد لتحديث تقدم الفصول في خدمات التتبع. قم بإعداد التتبع لكل مدخل على حدة من خلال زر التتبع الخاص به.';

  @override
  String get use_page_tap_zones => 'استخدام مناطق النقر في الصفحة';

  @override
  String get manage_trackers => 'إدارة أدوات التتبع';

  @override
  String get restore => 'استعادة';

  @override
  String get backups => 'النسخ الاحتياطية';

  @override
  String get by_scanlator => 'حسب المترجم';

  @override
  String get by_name => 'حسب الاسم';

  @override
  String get installed => 'مثبت';

  @override
  String get auto_scroll => 'التمرير التلقائي';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'الصوت';

  @override
  String get video_audio_info =>
      'اللغات المفضلة، تصحيح طبقة الصوت، قنوات الصوت';

  @override
  String get player => 'لاعب';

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
  String get default_skip_intro_length => 'طول تخطي المقدمة الافتراضي';

  @override
  String get default_playback_speed_length => 'طول سرعة التشغيل الافتراضية';

  @override
  String get updateProgressAfterReading => 'تحديث التقدم بعد القراءة';

  @override
  String get no_sources_installed => 'لم يتم تثبيت مصادر!';

  @override
  String get show_extensions => 'عرض الإضافات';

  @override
  String get default_skip_forward_skip_length => 'طول التخطي الافتراضي للأمام';

  @override
  String get enable_auto_skip => 'تمكين التخطي التلقائي';

  @override
  String get aniskip_button_timeout => 'مهلة زر';

  @override
  String get skip_opening => 'تخطي البداية';

  @override
  String get skip_ending => 'تخطي النهاية';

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
  String get fullscreen => 'شاشة كاملة';

  @override
  String get fullscreen_wayland_info =>
      'في Wayland، لا يُطبَّق عند الفتح: قد يؤدي تبديل النافذة إلى ملء الشاشة إلى تجميد التطبيق (خلل في Flutter).';

  @override
  String get update_library => 'تحديث المكتبة';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'جاري تحديث المكتبة ($max / $cur) - فشل: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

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
  String get cover_saved => 'الغلاف المحفوظ';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'تعيين كغطاء';

  @override
  String get use_this_as_cover_art => 'هل تريد استخدام هذا كفن الغلاف؟';

  @override
  String get save => 'حفظ';

  @override
  String get picture_saved => 'الصورة المحفوظة';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'تم تحديث الغلاف';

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
    return 'Could not download the font $name';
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
      'عند الإيقاف، تبدأ الحلقات بدون ترجمة حتى تختار مسارًا.';

  @override
  String get use_libass => 'تفعيل libass';

  @override
  String get use_libass_info =>
      'استخدام عرض الترجمة المستندة إلى libass للواجهة الخلفية الأصلية.';

  @override
  String get override_ass_subtitles => 'استخدام نمط الترجمة الخاص بي';

  @override
  String get override_ass_subtitles_info =>
      'يطبّق الحجم والألوان التي اخترتها على كل الترجمات، بما فيها ASS. عند الإيقاف، تستخدم الترجمات نمطها الافتراضي';

  @override
  String get torrent_stream => 'بث التورنت';

  @override
  String get add_torrent => 'إضافة تورنت';

  @override
  String get enter_torrent_hint_text => 'أدخل رابط ملف التورنت أو المغناطيس';

  @override
  String get torrent_url => 'رابط التورنت';

  @override
  String get or => 'أو';

  @override
  String get advanced => 'متقدم';

  @override
  String get advanced_info => 'تكوين mpv';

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
  String library_last_updated(Object lastUpdated) {
    return 'آخر تحديث للمكتبة: $lastUpdated';
  }

  @override
  String get data_and_storage => 'البيانات والتخزين';

  @override
  String get download_location_info => 'تُستخدم لتنزيل الفصول';

  @override
  String get storage => 'التخزين';

  @override
  String get clear_chapter_and_episode_cache =>
      'مسح ذاكرة التخزين المؤقت للفصول والحلقات';

  @override
  String get cache_cleared => 'تم مسح ذاكرة التخزين المؤقت';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'مسح ذاكرة التخزين المؤقت للفصول/الحلقات عند فتح التطبيق';

  @override
  String get app_settings => 'إعدادات التطبيق';

  @override
  String get sources_settings => 'إعدادات المصادر';

  @override
  String get include_sensitive_settings =>
      'تضمين الإعدادات الحساسة (مثل رموز تسجيل الدخول للمتعقب)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'إنشاء';

  @override
  String get downloads_are_limited_to_wifi => 'التنزيلات مقتصرة على Wi-Fi فقط';

  @override
  String get recommendations => 'التوصيات';

  @override
  String get manga_extensions_repo => 'مستودع إضافات المانجا';

  @override
  String get anime_extensions_repo => 'مستودع إضافات الأنمي';

  @override
  String get novel_extensions_repo => 'مستودع إضافات الروايات';

  @override
  String get android_proxy_server => 'خادم بروكسي Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'احصل على خادم المزامنة من هنا';

  @override
  String get undefined => 'غير محدد';

  @override
  String get empty_extensions_repo => 'ليس لديك أي عناوين URL للمستودع هنا';

  @override
  String get add_extensions_repo => 'إضافة عنوان URL للمستودع';

  @override
  String get remove_extensions_repo => 'إزالة عنوان URL للمستودع';

  @override
  String get manage_manga_repo_urls => 'إدارة عناوين URL لمستودع المانجا';

  @override
  String get manage_anime_repo_urls => 'إدارة عناوين URL لمستودع الأنمي';

  @override
  String get manage_novel_repo_urls => 'إدارة عناوين URL لمستودع الروايات';

  @override
  String get url_cannot_be_empty => 'لا يمكن أن يكون عنوان URL فارغًا';

  @override
  String get repo_url => 'عنوان URL للمستودع';

  @override
  String get invalid_url_format => 'تنسيق عنوان URL غير صالح';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'مسح جميع المصادر';

  @override
  String get clear_all_sources_msg =>
      'سيؤدي هذا إلى مسح جميع مصادر التطبيق تمامًا.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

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
  String get source_not_added => 'المصدر غير مثبت!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'تحميل الترجمة الخاصة بك...';

  @override
  String get search_subtitles => 'البحث عن ترجمات عبر الإنترنت...';

  @override
  String extension_notes(Object notes) {
    return 'ملاحظات: $notes';
  }

  @override
  String get unsupported_repo => 'هذا المستودع ليس فهرس إضافات مدعوماً.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'نهاية الفصل';

  @override
  String get chapter_completed => 'اكتمل الفصل';

  @override
  String get continue_to_next_chapter => 'استمر في التمرير لقراءة الفصل التالي';

  @override
  String get no_next_chapter => 'لا يوجد فصل تالٍ';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'لقد انتهيت من القراءة';

  @override
  String get return_to_the_list_of_chapters => 'العودة إلى قائمة الفصول';

  @override
  String get hwdec => 'فك تشفير الأجهزة';

  @override
  String get enable_hardware_accel => 'تسريع الأجهزة';

  @override
  String get enable_hardware_accel_info =>
      'قم بتشغيله/إيقافه إذا كنت تواجه أخطاء أو أعطال';

  @override
  String get track_library_navigate => 'انتقل إلى الإدخال المحلي الموجود';

  @override
  String get track_library_add => 'أضف إلى المكتبة المحلية';

  @override
  String get track_library_add_confirm =>
      'إضافة العنصر المتتبع إلى المكتبة المحلية';

  @override
  String get track_library_not_logged =>
      'قم بتسجيل الدخول إلى المتتبع المقابل لاستخدام هذه الميزة!';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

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
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'يدعم سكريبتات .js تحت mpv/scripts/';

  @override
  String get mpv_redownload => 'إعادة تنزيل ملفات تكوين mpv';

  @override
  String get mpv_redownload_info => 'يستبدل ملفات التكوين القديمة بأخرى جديدة!';

  @override
  String get mpv_download => 'ملفات تكوين MPV مطلوبة!\nتنزيل الآن؟';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'أزرار مخصصة';

  @override
  String get custom_buttons_info => 'تنفيذ كود lua بأزرار مخصصة';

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
  String get custom_buttons_js_code => 'كود lua';

  @override
  String get custom_buttons_js_code_req => 'كود lua مطلوب';

  @override
  String get custom_buttons_js_code_long => 'كود lua (عند الضغط لفترة طويلة)';

  @override
  String get custom_buttons_startup => 'كود lua (عند بدء التشغيل)';

  @override
  String get custom_buttons_add_warning =>
      'يشغّل هذا الزر شيفرة Lua أدناه في مشغل الفيديو، وهي قادرة على الوصول إلى ملفاتك وتشغيل البرامج. لا تضفه إلا إذا كنت تثق بمصدر هذا الرابط.';

  @override
  String get decoder => 'فك التشفير';

  @override
  String get decoder_info => 'فك تشفير الأجهزة، تنسيق البكسل، إزالة التدرج';

  @override
  String get enable_gpu_next => 'تمكين gpu-next (Android فقط)';

  @override
  String get enable_gpu_next_info => 'محرك عرض فيديو جديد';

  @override
  String get debanding => 'إزالة التدرج';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'استخدام تنسيق بكسل YUV420P';

  @override
  String get use_yuv420p_info =>
      'قد يصلح الشاشات السوداء على بعض برامج ترميز الفيديو، ويمكن أيضًا تحسين الأداء على حساب الجودة';

  @override
  String get audio_preferred_languages => 'اللغات المفضلة';

  @override
  String get audio_preferred_languages_info =>
      'لغة (لغات) الصوت المراد تحديدها افتراضيًا على فيديو يحتوي على تدفقات صوت متعددة، رموز لغة من 2/3 أحرف (مثل: ar، en، ja). يمكن فصل القيم المتعددة بفاصلة.';

  @override
  String get enable_audio_pitch_correction => 'تمكين تصحيح طبقة الصوت';

  @override
  String get enable_audio_pitch_correction_info =>
      'يمنع الصوت من أن يصبح حادًا بسرعات أسرع وعميقًا بسرعات أبطأ';

  @override
  String get audio_channels => 'قنوات الصوت';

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
  String get volume_boost_cap => 'حد تعزيز الصوت';

  @override
  String get internal_player => 'المشغل الداخلي';

  @override
  String get internal_player_info => 'التقدم، عناصر التحكم، الاتجاه';

  @override
  String get subtitle_delay_text => 'تأخير الترجمة';

  @override
  String get subtitle_delay => 'التأخير (ms)';

  @override
  String get audio_delay => 'تأخير الصوت (ms)';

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
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'ملاءمة';

  @override
  String get calendar => 'التقويم';

  @override
  String get calendar_no_data => 'لا توجد بيانات حتى الآن.';

  @override
  String get calendar_info =>
      'لا يمكن للتقويم التنبؤ بتحميل الفصل التالي إلا بناءً على التحميلات القديمة. قد لا تكون بعض البيانات دقيقة بنسبة 100٪!';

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
      'اختر مسح جميع إدخالات المانجا والأنمي و/أو الرواية';

  @override
  String get watch_order => 'ترتيب المشاهدة';

  @override
  String get watch_order_role_current => 'الحالي';

  @override
  String get watch_order_role_previous => 'السابق';

  @override
  String get watch_order_role_next => 'التالي';

  @override
  String get watch_order_source_release_order => 'ترتيب الإصدار';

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
  String watch_order_season(int number) {
    return 'الموسم $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'الحلقة $number';
  }

  @override
  String get sequels => 'الأجزاء التالية';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'التقييم $rating';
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
      'إزالة المجلدات والأرشيفات المحلية من المكتبة.';

  @override
  String get clear_local_library_msg =>
      'سيؤدي هذا إلى إزالة المجلدات المحلية من المكتبة دون حذف الملفات من القرص.';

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
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return 'انتهت صلاحية رمز $tracker';
  }

  @override
  String get video_list_empty => 'قائمة الفيديو فارغة';

  @override
  String could_not_launch_url(Object url) {
    return 'تعذر فتح $url';
  }

  @override
  String get text_align => 'محاذاة النص';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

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
  String get forceLandscapeMode => 'فرض وضع المناظر الطبيعية';

  @override
  String get forceLandscapeModeSubtitle =>
      'فرض المشغل لاستخدام اتجاه المناظر الطبيعية.';

  @override
  String get remember_player_volume => 'تذكر مستوى الصوت';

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
      'ابدأ كل حلقة بمستوى الصوت الذي انتهت به الحلقة السابقة.';

  @override
  String get remember_player_brightness => 'تذكر السطوع';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'مزود DNS';

  @override
  String get tracked => 'تتبع';

  @override
  String get auth_unlock_msg => 'المصادقة لفتح قفل Mangayomi';

  @override
  String get app_locked => 'Mangayomi مقفول';

  @override
  String get authenticating => 'جاري المصادقة...';

  @override
  String get lock => 'قفل';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get security => 'الأمان';

  @override
  String get auth_to_change_security_setting =>
      'المصادقة لتغيير إعدادات الأمان';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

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
  String get secure_screen_subtitle =>
      'إخفاء التطبيق من مبدّل التطبيقات، وعلى Android من لقطات الشاشة وتسجيلات الشاشة.';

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
  String get background_cancel_downloads => 'إلغاء التنزيلات';

  @override
  String get background_stop_update => 'إيقاف التحديث';

  @override
  String get hide_notification_content => 'إخفاء محتوى الإشعارات';

  @override
  String get hide_notification_content_subtitle =>
      'تُظهر الإشعارات ما يفعله التطبيق دون ذكر أسماء السلاسل أو الفصول.';

  @override
  String get require_biometric_or_device_credential =>
      'يتطلب المصادقة البيومترية أو بيانات اعتماد الجهاز لفتح التطبيق';

  @override
  String get biometric_or_device_credential_not_available =>
      'المصادقة البيومترية غير متاحة على هذا الجهاز';

  @override
  String get app_lock_description =>
      'عند تفعيل قفل التطبيق، سيُطلب منك المصادقة\nفي كل مرة تفتح التطبيق أو تعود إليه من الخلفية.';

  @override
  String get keep_screen_on => 'إبقاء الشاشة مضاءة';

  @override
  String get webtoon_side_padding => 'حشو جانب الويب توون';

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
  String get navigation_layout => 'تخطيط الملاحة';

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
  String get read_percentage => 'نسبة القراءة';

  @override
  String get entries => 'الإدخالات';

  @override
  String get android_proxy_server_mihon => 'خادم بروكسي أندرويد (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'قم بتنزيل وتكوين خادم البروكسي المطلوب لاستخدام امتدادات Mihon.';

  @override
  String get mihon_proxy_server => 'خادم بروكسي Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'قم بتحميل حزمة خادم الوكيل قبل استخدام إضافات Mihon. تتضمن الحزمة JRE ومعلف JAR الخاص بخادم الإضافات.';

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
  String get preparing_download => 'جاري تحضير التحميل...';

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
  String get no_extension_server_bundle_available_for_this_platform =>
      'لا تتوفر حزمة خادم إضافات لهذا النظام.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'الحزمة المحملة لا تحتوي على الملفات المتوقعة.';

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
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'عنوان IP للخادم (مثلاً 10.0.0.5 أو https://example.com)';

  @override
  String get not_configured => 'غير مهيأ';

  @override
  String get start_server_on_launch => 'تشغيل الخادم عند بدء التطبيق';

  @override
  String get runtime_status => 'حالة التشغيل';

  @override
  String get running => 'قيد التشغيل';

  @override
  String get stopped => 'متوقف';

  @override
  String get start => 'بدء';

  @override
  String get stop => 'إيقاف';

  @override
  String get webview => 'عرض الويب';

  @override
  String get tts => 'تحويل النص إلى كلام';

  @override
  String get tts_speed => 'السرعة';

  @override
  String get tts_pitch => 'التيمبر';

  @override
  String get tts_read_on => 'Read on into the next chapter';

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
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'الفقرة $current من $total';
  }

  @override
  String get tts_default => 'افتراضي';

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
  String get webtoon_disable_zoom_out => 'تعطيل التصغير في الويب تون';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'النقر المزدوج للتكبير في الويب تون';

  @override
  String get navigate_to_pan => 'التنقل للسحب';

  @override
  String get navigate_to_pan_subtitle => 'تحريك الصورة المكبرة قبل قلب الصفحة';

  @override
  String get split_wide_pages => 'تقسيم الصفحات العريضة';

  @override
  String get split_tall_images => 'تقسيم الصور الطويلة';

  @override
  String get split_tall_images_subtitle =>
      'ويبتون: اعرض الصور الطويلة جداً مقسّمة إلى شرائح، تُفكّ واحدة تلو الأخرى لاستهلاك ذاكرة أقل. لا تعمل مع خيار قص الحواف.';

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
  String flash_interval(String n) {
    return 'معدل الوميض: كل $n صفحات';
  }

  @override
  String flash_duration(String n) {
    return 'مدة الوميض: $n مللي ثانية';
  }

  @override
  String get show_navigation_overlay_on_start => 'إظهار واجهة التنقل عند البدء';

  @override
  String get reader_hide_threshold => 'حد إخفاء القارئ';

  @override
  String get reader_hide_threshold_highest => 'الأعلى (5 بكسل)';

  @override
  String get reader_hide_threshold_high => 'مرتفع (13 بكسل)';

  @override
  String get reader_hide_threshold_low => 'منخفض (31 بكسل)';

  @override
  String get reader_hide_threshold_lowest => 'الأدنى (47 بكسل)';

  @override
  String get error_no_pages_available => 'خطأ: لا توجد صفحات متاحة';

  @override
  String get app_ui_scale => 'حجم الواجهة';

  @override
  String get app_ui_scale_subtitle =>
      'اجعل الواجهة أكبر أو أصغر لتناسب شاشتك ومسافة المشاهدة.';

  @override
  String get allow_concurrent_downloads => 'السماح بالتنزيلات المتزامنة';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'قم بالتنزيل من مصادر مختلفة في نفس الوقت. يقوم مصدر واحد فقط بتنزيل فصل واحد في المرة حتى لا يتم الإرهاق. أطفئها للتنزيل واحدة تلو الأخرى في كل مكان.';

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
  String get startup_failed => 'تعذر على Mangayomi إكمال بدء التشغيل';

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
  String get import_mode_title => 'كيف تريد الاستيراد؟';

  @override
  String get import_mode_message =>
      'اختر دمج هذه النسخة مع المكتبة الحالية أو استبدال المكتبة بأكملها.';

  @override
  String get import_mode_keep_existing => 'دمج';

  @override
  String get import_mode_keep_existing_subtitle =>
      'إضافة السلاسل الجديدة وتحديث المطابقة. لن يتم حذف أي شيء.';

  @override
  String get import_mode_replace => 'استبدال';

  @override
  String get import_mode_replace_subtitle =>
      'حذف المكتبة الحالية واستبدالها بهذه النسخة.';

  @override
  String get replace_summary_title => 'جاهز لاستبدال المكتبة';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'سيؤدي هذا إلى حذف $currentCount سلسلة واستبدالها بـ $backupCount سلسلة.';
  }

  @override
  String get replace_summary_confirm => 'استبدال';

  @override
  String replace_result_message(Object count) {
    return 'تم استبدال المكتبة بـ $count سلسلة من النسخة الاحتياطية.';
  }

  @override
  String get category_conflict_title => 'تم العثور على تصنيفات موجودة';

  @override
  String get category_conflict_message =>
      'تحتوي النسخة على تصنيفات موجودة بالفعل في المكتبة.';

  @override
  String get source_conflict_title => 'المصادر غير موجودة';

  @override
  String get source_conflict_message => 'بعض المصادر لا تطابق أي إضافة مثبتة.';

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
    return '$newSeries سلسلة جديدة، وتحديث $updatedSeries، وإضافة $newChapters فصول.';
  }

  @override
  String get import_summary_confirm => 'استيراد';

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
    return 'تم استيراد $newSeries جديدة، وتحديث $updatedSeries، وإضافة $newChapters فصول.';
  }

  @override
  String get roll_back => 'تراجع';

  @override
  String get roll_back_confirm_message =>
      'استعادة المكتبة إلى اللقطة المحفوظة قبل هذا التغيير مباشرة.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'تم التراجع إلى اللقطة السابقة.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'جارٍ استعادة المكتبة…';

  @override
  String get roll_back_last_change => 'التراجع عن آخر تغيير';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'لقطة من $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count تغييرات متاحة للتراجع';
  }

  @override
  String get delete_source_title => 'حذف مصدر ومانغاته';

  @override
  String get delete_source_subtitle =>
      'حذف جميع مانغات المصدر وفصوله وتنزيلاته وسجله من المكتبة.';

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
    return 'سيؤدي هذا إلى حذف نهائي لـ $mangaCount مانغا و$chapterCount فصول و$historyCount سجلات.';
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
    return 'تم حذف $mangaCount مانغا من $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'دمج المانغا المكررة';

  @override
  String get merge_manga_subtitle =>
      'البحث عن مانغا بنفس العنوان تحت نفس المصدر ودمجها معاً.';

  @override
  String get merge_manga_none_found => 'لم يتم العثور على مانغا مكررة.';

  @override
  String get merge_manga_pick_title => 'مانغا مكررة محتملة';

  @override
  String get merge_manga_choose_primary_title => 'إلى أي مانغا يجب دمج البقية؟';

  @override
  String get merge_manga_choose_primary_message =>
      'سيتم دمج الفصول والسجل والتتبع في المانغا المختارة دون حذف شيء.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصلاً',
      few: '$count فصول',
      one: 'فصل واحد',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'دمج';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'تم دمج $count مانغا مكررة في $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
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
    return 'تم العثور على $totalChapters فصول. سيتم تجاهل $duplicateChapters مكررة وإضافة $keptChapters.';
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
  String get error_reports_empty => 'لم تحدث أي أخطاء.';

  @override
  String get error_reports_likely_cause => 'السبب المحتمل';

  @override
  String get error_reports_report => 'إبلاغ على GitHub';

  @override
  String get error_reports_banner_action => 'عرض';

  @override
  String get error_reports_copy => 'نسخ';

  @override
  String get error_reports_copied => 'تم النسخ إلى الحافظة';

  @override
  String get error_reports_clear => 'مسح';

  @override
  String get error_reports_extension_failure =>
      'هذا الخطأ ناتج عن إضافة وليس من تطبيق Mangayomi. تتم كتابة الإضافات وصيانتها بواسطة مسؤولي المستودع الذي قمت بتثبيت هذا المصدر منه، لذا يجب إصلاحه هناك. اسم المصدر وما كنت تفتحه هي تفاصيل مفيدة لتقديمها لهم.';

  @override
  String get error_reports_already_reported => 'تم الإبلاغ مسبقاً';

  @override
  String get error_reports_expected_failure =>
      'عادةً ما يعود هذا إلى المصدر أو الشبكة وليس التطبيق: رابط منتهي الصلاحية، أو خادم معطل، أو انقطاع في الاتصال. يستحق الإبلاغ فقط إذا استمر في الحدوث على مصدر يعمل في أماكن أخرى.';

  @override
  String get share_unavailable_copied =>
      'المشاركة غير متاحة، تم النسخ إلى الحافظة.';

  @override
  String get onboarding_title => 'مرحباً بك في Mangayomi';

  @override
  String get onboarding_language_title => 'اختر لغتك';

  @override
  String get onboarding_language_body =>
      'يُعرض Mangayomi بهذه اللغة. يمكنك تغييرها لاحقًا من المظهر.';

  @override
  String get onboarding_nav_grouped_body =>
      'احتفظ بعلامة تبويب لكل مكتبة، أو اجمعها خلف علامة تبويب واحدة للمكتبة، مع التحديثات والسجل خلف علامة تبويب واحدة للنشاط.';

  @override
  String get onboarding_nav_grouped => 'علامات تبويب مجمّعة';

  @override
  String get onboarding_nav_grouped_inside =>
      'يُبدَّل كل تبويب مجمّع من أعلى شاشته';

  @override
  String get onboarding_libraries_body => 'اختر ما تقرأه وتشاهده.';

  @override
  String get onboarding_nav_title => 'مكتباتك';

  @override
  String get onboarding_nav_split => 'تبويب لكل نوع';

  @override
  String get onboarding_next => 'التالي';

  @override
  String get onboarding_restore => 'استعادة نسخة احتياطية';

  @override
  String get onboarding_or_local => 'أو استخدام ملفات موجودة لديك';

  @override
  String get onboarding_local_folder => 'إضافة مجلد';

  @override
  String onboarding_local_existing(num count) {
    return '$count مجلدات معدة بالفعل';
  }

  @override
  String get onboarding_local_any_type => 'يدعم المانغا والأنمي والروايات.';

  @override
  String get onboarding_local_scanning => 'جارٍ فحص المجلد';

  @override
  String onboarding_local_found(num count) {
    return 'تم العثور على $count عناوين';
  }

  @override
  String get onboarding_local_remove => 'إزالة المجلد';

  @override
  String get onboarding_local_in_downloads => 'هذا مجلد تنزيلات التطبيق.';

  @override
  String get onboarding_local_empty =>
      'لم يتم العثور على شيء. اختر المجلد الرئيسي.';

  @override
  String get onboarding_repo_failed => 'تعذر قراءة المستودع.';

  @override
  String get onboarding_repo_title => 'إضافة مصدر';

  @override
  String get onboarding_body =>
      'أضف مستودعاً لتتمكن من تثبيت الإضافات وتصفحها.';

  @override
  String get onboarding_add => 'إضافة مستودع';

  @override
  String get onboarding_skip => 'تخطي الآن';

  @override
  String get onboarding_continue => 'متابعة';

  @override
  String get onboarding_later => 'يمكنك إضافته لاحقاً من الإعدادات > تصفح.';

  @override
  String get onboarding_replay => 'عرض شاشة الترحيب';

  @override
  String get onboarding_replay_subtitle => 'فتح شاشة الإعداد الأولى مجدداً.';

  @override
  String get missing_source_check_title => 'فحص المصادر المفقودة';

  @override
  String get missing_source_check_subtitle =>
      'العثور على عناصر لم يتم تثبيت إضافاتها.';

  @override
  String get missing_source_check_none_found => 'جميع مصادر المكتبة مثبتة.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصدراً مفقوداً',
      few: '$count مصادر مفقودة',
      one: 'مصدر واحد مفقود',
    );
    return '$_temp0';
  }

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
      'قم بتثبيت أحدها، أو أوقف تشغيل \"تضمين المصادر المثبتة فقط\" في إعدادات التصفح.';

  @override
  String get global_search_all_nsfw =>
      'جميع مصادرك لهذا مصنفة كـ NSFW وهي مخفية.';

  @override
  String get global_search_all_nsfw_hint =>
      'قم بتفعيل مصادر NSFW في إعدادات التصفح للبحث فيها.';

  @override
  String get missing_source_check_result_message =>
      'تشير هذه العناصر إلى مصادر غير مثبتة. اضغط لنقلها أو ثبت الإضافة.';

  @override
  String get related_titles => 'ذات صلة';

  @override
  String get related_none => 'لم يتم العثور على أي أعمال ذات صلة بهذا العنوان.';

  @override
  String get relation_adaptation => 'اقتباس';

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
      'تخطي التحديث المجدول أثناء استخدام بيانات الجوال.';

  @override
  String get library_update_restrictions => 'تخطي عند التحديث';

  @override
  String get library_update_skip_completed => 'السلاسل المكتملة';

  @override
  String get library_update_skip_unread => 'السلاسل التي بها فصول غير مقروءة';

  @override
  String get library_update_skip_not_started => 'السلاسل التي لم تبدأ';

  @override
  String get library_update_restrictions_subtitle =>
      'ينطبق على كل تحديث للمكتبة. الفئات المضبوطة على تخطي التحديثات تُستثنى أيضاً عند تحديث المكتبة بأكملها.';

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
  String get share_backup_file => 'مشاركة نسخة Mangayomi الاحتياطية';

  @override
  String get close => 'إغلاق';

  @override
  String get migrate_source => 'ترحيل المصدر';

  @override
  String get cloudflare_bypass_proxy => 'وكيل تجاوز Cloudflare';

  @override
  String get custom_doh_url => 'رابط DoH مخصص';

  @override
  String get custom_doh_url_helper => 'يجب أن يكون نقطة DoH (JSON) عبر https';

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
  String get bookmark => 'إشارة مرجعية';

  @override
  String get remove_bookmark => 'إزالة الإشارة المرجعية';

  @override
  String get previous_chapter => 'الفصل السابق';

  @override
  String get pin => 'تثبيت';

  @override
  String get unpin => 'Unpin';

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
  String get set_as_default => 'تعيين كافتراضي';

  @override
  String get change_display_mode => 'تغيير وضع العرض';

  @override
  String get back_to_results => 'العودة إلى النتائج';

  @override
  String get activity => 'النشاط';

  @override
  String get group_nav_destinations => 'تجميع التنقل';

  @override
  String get group_nav_destinations_subtitle =>
      'تبويب مكتبة واحد بمبدّل للمانغا والأنمي والروايات، وتبويب نشاط واحد للتحديثات والسجل';

  @override
  String get continue_reading => 'متابعة';

  @override
  String get show_continue_shelf => 'إظهار ما تقرأه';

  @override
  String get show_active_filters => 'إظهار عوامل التصفية النشطة';

  @override
  String get excluded => 'مستبعد';

  @override
  String get remove_filter => 'إزالة الفلتر';

  @override
  String get current_chapter => 'الفصل الحالي';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'السلسلة';

  @override
  String get chapters_read => 'الفصول المقروءة';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'البحث في الإعدادات';

  @override
  String get search_settings_hint => 'اكتب اسم إعداد أو كلمة من وصفه';

  @override
  String reading_mode_for(String name) {
    return 'وضع القراءة لـ $name';
  }

  @override
  String default_is(String name) {
    return 'الافتراضي: $name';
  }

  @override
  String get use_default => 'استخدام الافتراضي';

  @override
  String get is_the_default => 'هذا وضع القراءة الافتراضي لديك';

  @override
  String get page_layout => 'تخطيط الصفحة والتكبير';

  @override
  String get reader_section_mode_summary =>
      'الوضع الافتراضي، التحجيم، الخلفية، التحميل المسبق، ملء الشاشة';

  @override
  String get reader_section_layout_summary =>
      'الصفحات العريضة، الصفحات المزدوجة، التكبير الأفقي';

  @override
  String get reader_section_navigation_summary =>
      'مناطق اللمس، التخطيط، إخفاء القائمة، وميض الصفحة';

  @override
  String get reader_section_swipe_summary => 'ما يفعله سحب فصل في قائمة';

  @override
  String get all_reader_settings => 'كل إعدادات القارئ';

  @override
  String get undo => 'تراجع';

  @override
  String get removed_from_history => 'أُزيل من السجل';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصول جديدة',
      one: 'فصل جديد واحد',
    );
    return '$_temp0';
  }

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
  String get empty_library_hint => 'ابحث عن سلسلة في التصفح وأضفها إلى مكتبتك.';

  @override
  String get more_filters => 'مزيد من الفلاتر';

  @override
  String get resume_all_downloads => 'استئناف كل التنزيلات';

  @override
  String get download_failed => 'فشل';

  @override
  String get download_all => 'تنزيل الكل';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فصول في قائمة الانتظار',
      one: 'فصل واحد في قائمة الانتظار',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get settings_general_summary => 'اللغة، تحديثات المكتبة، الشبكة';

  @override
  String get settings_appearance_summary => 'السمة، لوحة الألوان، التنقل، الخط';

  @override
  String get settings_novel_reader_summary =>
      'الخط، لون الصفحة، القراءة الصوتية';

  @override
  String get settings_player_summary => 'التشغيل، الترجمات، الصوت، فك الترميز';

  @override
  String get settings_downloads_summary =>
      'الموقع، Wi-Fi فقط، التنزيلات المتزامنة';

  @override
  String get settings_tracking_summary => 'MyAnimeList وAniList وKitsu وغيرها';

  @override
  String get settings_syncing_summary => 'أبقِ تقدمك متزامنًا على خادمك الخاص';

  @override
  String get settings_browse_summary => 'الإضافات، المستودعات، المصادر';

  @override
  String get settings_security_summary => 'قفل التطبيق';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary => 'الإصدار، التحديثات، تقارير الأخطاء';

  @override
  String minutes_left(int minutes) {
    return '≈ تبقى $minutes د';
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
  String seconds_short(int n) {
    return '$n ث';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'رمز لغة غير معروف: $codes';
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
    return 'إزالة $n من العناصر وسجلها؟ لا يمكن التراجع عن ذلك.';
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
  String get update_later => 'لاحقًا';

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
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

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
      other: 'تعذّر تحديث $count من العناصر',
      one: 'تعذّر تحديث عنصر واحد',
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
      other: '$count من العناصر متتبَّعة',
      one: 'عنصر واحد متتبَّع',
      zero: 'لا شيء متتبَّع بعد',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'لا يوجد متتبع متصل';

  @override
  String get no_tracker_connected_message =>
      'سجّل الدخول إلى خدمة من الإعدادات › التتبع لرؤية قوائمها هنا.';

  @override
  String get edit_metadata => 'تعديل البيانات الوصفية';

  @override
  String get group_modes => 'الأوضاع';

  @override
  String get group_app => 'التطبيق';

  @override
  String get group_sources_services => 'المصادر والخدمات';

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
  String get group_explore => 'استكشاف';

  @override
  String get explore_recommendations_subtitle => 'عناوين مشابهة لهذا';

  @override
  String get explore_related_subtitle =>
      'اقتباساته وأعماله الجانبية ونسخه الأخرى';

  @override
  String get explore_watch_order_subtitle => 'ترتيب مشاهدة القصة كاملة';

  @override
  String get explore_sequels_subtitle => 'ما يأتي بعده، من متتبعك';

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
  String get obsolete => 'قديمة';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n أيام',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'لا يوجد تقدير';

  @override
  String get group_reading => 'القراءة';

  @override
  String get group_reading_watching => 'القراءة والمشاهدة';

  @override
  String get novel_reader => 'قارئ الروايات';

  @override
  String get all_languages => 'كل اللغات';

  @override
  String get calendar_format_month => 'شهر';

  @override
  String get calendar_format_two_weeks => 'أسبوعان';

  @override
  String get calendar_format_week => 'أسبوع';

  @override
  String get read_count => 'مقروءة';

  @override
  String get watched_count => 'مُشاهَدة';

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
  String get shortcut_press_key => 'اضغط على مفتاح…';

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
  String get track_change_match => 'تغيير المطابقة';

  @override
  String get track_remove => 'إيقاف التتبع';

  @override
  String get track_remove_local_msg =>
      'سيتم حذف الحالة والتقدم والتقييم والتواريخ من هذا الجهاز.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'يبقى الإدخال على $tracker: تتم هنا إزالة ارتباطه بهذه السلسلة فقط.';
  }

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
  String get device_sync_summary =>
      'لا حاجة إلى خادم: يستضيف أحد أجهزتك المزامنة، وتقترن الأجهزة الأخرى به';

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
      'اقترن بالجهاز الذي يستضيف المزامنة. رمز QR الخاص به موجود في «إضافة جهاز» على ذلك الجهاز.';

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
  String get device_sync_unreachable =>
      'تعذّر الوصول إلى المضيف. يجب أن يكون الجهازان على الشبكة نفسها.';

  @override
  String get device_sync_invite_info =>
      'على الجهاز الآخر، افتح الإعدادات ← المزامنة ← المزامنة بين أجهزتك وامسح هذا الرمز، أو الصق الرابط. يعمل مرة واحدة، لمدة 5 دقائق.';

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
  String get device_sync_stop_host_title => 'إيقاف الاستضافة؟';

  @override
  String get device_sync_stop_host_message =>
      'لن تتمكن أجهزتك الأخرى من المزامنة حتى يعود للعمل. ما خزّنه المضيف يبقى على هذا الجهاز.';

  @override
  String get device_sync_scan_hint => 'وجّه الكاميرا نحو رمز QR على المضيف';

  @override
  String sync_refused(String what) {
    return 'رُفضت المزامنة بسبب $what. حدّث Mangayomi وخادم المزامنة، ثم حاول مرة أخرى.';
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
