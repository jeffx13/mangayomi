// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get library => 'ชั้นหนังสือ';

  @override
  String get updates => 'อัปเดต';

  @override
  String get history => 'ประวัติ';

  @override
  String get browse => 'เรียกดู';

  @override
  String get more => 'เพิ่มเติม';

  @override
  String get show_more => 'แสดงเพิ่ม';

  @override
  String get show_less => 'แสดงน้อยลง';

  @override
  String get open_random_entry => 'เปิดเรื่องแบบสุ่ม';

  @override
  String get import => 'นำเข้า';

  @override
  String get open_video_files => 'เปิดไฟล์วิดีโอ';

  @override
  String get filter => 'ตัวกรอง';

  @override
  String get ignore_filters => 'ไม่สนใจตัวกรอง';

  @override
  String get downloaded => 'ดาวน์โหลดแล้ว';

  @override
  String get unread => 'ยังไม่อ่าน';

  @override
  String get unwatched => 'ยังไม่ได้ดู';

  @override
  String get started => 'เริ่มแล้ว';

  @override
  String get bookmarked => 'บุ๊กมาร์กแล้ว';

  @override
  String get sort => 'เรียง';

  @override
  String get alphabetically => 'ตามตัวอักษร';

  @override
  String get last_read => 'อ่านล่าสุด';

  @override
  String get last_watched => 'ดูครั้งสุดท้าย';

  @override
  String get last_update_check => 'ตรวจหาอัปเดตล่าสุด';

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
          'คุณกำลังจะลบ$entryTypePluralของเรื่องนี้ออกจากชั้นหนังสือทั้งหมด $count $entryType',
      one: 'คุณกำลังจะลบ$entryTypeเดียวของเรื่องนี้ออกจากชั้นหนังสือ',
    );
    return '$_temp0\nเรื่องนี้จะถูกนำออกจากชั้นหนังสือของคุณด้วย\n\nหมายเหตุ: ตัวไฟล์จะไม่ถูกลบ';
  }

  @override
  String get chapter => 'ตอน';

  @override
  String get episode => 'ตอน';

  @override
  String get unread_count => 'จำนวนที่ยังไม่อ่าน';

  @override
  String get unwatched_count => 'จำนวนที่ยังไม่ได้ดู';

  @override
  String get latest_chapter => 'ตอนล่าสุด';

  @override
  String get latest_episode => 'ตอนล่าสุด';

  @override
  String get date_added => 'วันที่เพิ่ม';

  @override
  String get display => 'แสดงผล';

  @override
  String get display_mode => 'โหมดแสดงผล';

  @override
  String get compact_grid => 'ตารางกะทัดรัด';

  @override
  String get compression_level => 'ระดับการบีบอัด';

  @override
  String compression_info(Object level) {
    return 'การบีบอัดที่สูงขึ้น = พื้นที่น้อยลง แต่ CPU มากขึ้น ค่าเริ่มต้น: $level';
  }

  @override
  String get comfortable_grid => 'ตารางแบบสบายตา';

  @override
  String get cover_only_grid => 'ภาพปกเท่านั้น';

  @override
  String get list => 'รายการ';

  @override
  String get badges => 'ป้าย';

  @override
  String get downloaded_chapters => 'ตอนที่ดาวน์โหลดแล้ว';

  @override
  String get downloaded_episodes => 'ตอนที่ดาวน์โหลด';

  @override
  String get language => 'ภาษา';

  @override
  String get tabs => 'แถบ';

  @override
  String get show_category_tabs => 'แสดงแถบหมวดหมู่';

  @override
  String get show_numbers_of_items => 'แสดงจำนวนรายการ';

  @override
  String get other => 'อื่น ๆ';

  @override
  String get show_continue_reading_buttons => 'แสดงปุ่มอ่านต่อ';

  @override
  String get show_continue_watching_buttons => 'แสดงปุ่มดูต่อไป';

  @override
  String get empty_library => 'ชั้นหนังสือว่างเปล่า';

  @override
  String get search => 'ค้นหา';

  @override
  String get no_recent_updates => 'ยังไม่มีการอัปเดต';

  @override
  String get remove_everything => 'ลบออกทุกอย่าง';

  @override
  String get read_again => 'อ่านอีกครั้ง';

  @override
  String get watch_again => 'ดูอีกครั้ง';

  @override
  String remove_history_msg(String tab) {
    return 'ลบประวัติของแท็บ $tab ใช่ไหม ประวัติของแท็บอื่นยังอยู่';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'ลบการอัปเดตของแท็บ $tab ใช่ไหม การอัปเดตของแท็บอื่นยังอยู่';
  }

  @override
  String get ok => 'ตกลง';

  @override
  String get done => 'เสร็จ';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get remove => 'ลบ';

  @override
  String get last_used => 'ใช้ล่าสุด';

  @override
  String get pinned => 'ปักหมุด';

  @override
  String get sources => 'แหล่งที่มา';

  @override
  String get install => 'ติดตั้ง';

  @override
  String get update => 'อัปเดต';

  @override
  String update_named(String name) {
    return 'อัปเดต $name';
  }

  @override
  String get latest => 'ล่าสุด';

  @override
  String get extensions => 'ส่วนขยาย';

  @override
  String get no_extension_repositories => 'ยังไม่มีที่เก็บส่วนขยาย';

  @override
  String get add_repository => 'เพิ่มที่เก็บ';

  @override
  String get no_extensions_listed => 'ไม่มีส่วนขยายให้แสดง';

  @override
  String get manage_repositories => 'ที่เก็บ';

  @override
  String get migrate => 'เปลี่ยนแหล่งที่มา';

  @override
  String get mass_migration_title => 'เปลี่ยนแหล่งที่มาทั้งหมด';

  @override
  String get mass_migration_leave_title => 'หยุดเปลี่ยนแหล่งที่มาหรือไม่';

  @override
  String get mass_migration_leave_msg =>
      'เรื่องที่เปลี่ยนแล้วจะคงไว้ ที่เหลือเป็นเหมือนเดิม';

  @override
  String get mass_migration_preview_items => 'เลือกเรื่อง';

  @override
  String get mass_migration_destination_source => 'แหล่งที่มาใหม่';

  @override
  String get mass_migration_no_library_items => 'ไม่มีเรื่องในคลัง';

  @override
  String get mass_migration_no_destination_sources =>
      'ไม่มีแหล่งที่มาอื่นที่ติดตั้งไว้';

  @override
  String get mass_migration_installed => 'ติดตั้งแล้ว';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เรื่อง',
      one: '1 เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'เลือกแหล่งที่มาใหม่';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'กำลังค้นหารายการที่ตรงกันใน $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'เรื่องที่ $current จาก $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'ตรงกันแล้ว: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'ไม่ตรงกัน: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'ตรวจผลที่ตรงกันใน $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'พบรายการที่ตรงกัน: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'ไม่พบรายการที่ตรงกัน: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'เลือกไว้เพื่อเปลี่ยน: $count';
  }

  @override
  String get mass_migration_finish_review => 'ตรวจเสร็จแล้ว';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'เปลี่ยนแหล่งที่มาของ $count เรื่อง';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'กำลังเปลี่ยนไปที่ $source';
  }

  @override
  String get mass_migration_no_items_selected => 'ยังไม่ได้เลือกเรื่อง';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'กำลังเปลี่ยนเรื่องที่ $current จาก $total';
  }

  @override
  String get mass_migration_complete => 'เปลี่ยนแหล่งที่มาแล้ว';

  @override
  String get mass_migration_complete_success_message =>
      'เรื่องที่เลือกทั้งหมดได้แหล่งที่มาใหม่แล้ว';

  @override
  String get mass_migration_complete_partial_message =>
      'เสร็จแล้ว แต่บางเรื่องยังต้องตรวจดู';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'ประมวลผลแล้ว';

  @override
  String get mass_migration_matched => 'ตรงกัน';

  @override
  String get mass_migration_migrated => 'เปลี่ยนแล้ว';

  @override
  String get mass_migration_skipped => 'ข้ามแล้ว';

  @override
  String get mass_migration_failed => 'ล้มเหลว';

  @override
  String get mass_migration_failed_items => 'เรื่องที่ล้มเหลว';

  @override
  String get mass_migration_exit => 'เสร็จสิ้น';

  @override
  String get mass_migration_no_destination_match =>
      'ไม่พบรายการที่ตรงกันที่ปลายทาง';

  @override
  String get mass_migration_no_destination_chapters =>
      'แหล่งที่มาใหม่ไม่มีตอน จึงเปลี่ยนแหล่งที่มาของเรื่องนี้ไม่ได้';

  @override
  String get mass_migration_no_destination_episodes =>
      'แหล่งที่มาใหม่ไม่มีตอน จึงเปลี่ยนแหล่งที่มาของเรื่องนี้ไม่ได้';

  @override
  String mass_migration_query(Object query) {
    return 'คำค้นหา: $query';
  }

  @override
  String get mass_migration_skip => 'ข้าม';

  @override
  String get mass_migration_loading => 'กำลังโหลด...';

  @override
  String get loading => 'กำลังโหลด';

  @override
  String get mass_migration_choose_another_result => 'เลือกผลลัพธ์อื่น';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'และอีก $count ตอน...';
  }

  @override
  String get mass_migration_unknown_title => 'ไม่ทราบชื่อเรื่อง';

  @override
  String get mass_migration_unknown_match => 'ไม่ทราบรายการที่ตรงกัน';

  @override
  String get mass_migration_unknown_source => 'ไม่ทราบแหล่งที่มา';

  @override
  String get migrate_confirm => 'เปลี่ยนแหล่งที่มาหรือไม่';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters ล่าสุด $date';
  }

  @override
  String migrate_yours(int count) {
    return 'ของคุณ: $count';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'ของคุณ: $count อ่านถึง $place';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การเปลี่ยนแหล่งที่มาจะลบไฟล์ดาวน์โหลดของเรื่องเดิมทั้งหมด',
      one: 'การเปลี่ยนแหล่งที่มาจะลบไฟล์ดาวน์โหลดของเรื่องเดิม',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'บุ๊กมาร์ก ไฮไลต์ และโน้ตของ $chapters ที่ไม่มีในนั้นจะหายไป';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'ตอนที่ $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'บทที่ $first–$last';
  }

  @override
  String get clean_database => 'ล้างฐานข้อมูล';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x รายการ',
    );
    return 'ล้างฐานข้อมูลแล้ว! ลบ $_temp0';
  }

  @override
  String get clean_database_desc =>
      'ลบเรื่องที่ไม่อยู่ในชั้นหนังสือพร้อมประวัติ ไฟล์ในเครื่องยังอยู่';

  @override
  String get incognito_mode => 'โหมดไม่ระบุตัวตน';

  @override
  String get incognito_mode_description => 'หยุดประวัติการอ่านชั่วคราว';

  @override
  String mode_turned_off(String mode) {
    return 'ปิด “$mode” แล้ว';
  }

  @override
  String get downloaded_only => 'ที่ดาวน์โหลดแล้วเท่านั้น';

  @override
  String get downloaded_only_description => 'แสดงเฉพาะเรื่องที่ดาวน์โหลดไว้';

  @override
  String get download_queue => 'คิวดาวน์โหลด';

  @override
  String get categories => 'หมวดหมู่';

  @override
  String get statistics => 'สถิติ';

  @override
  String get stats_days => 'รายวัน';

  @override
  String get stats_week => 'สัปดาห์';

  @override
  String get stats_month => 'เดือน';

  @override
  String get stats_year => 'ปี';

  @override
  String get stats_this_week => 'สัปดาห์นี้';

  @override
  String get stats_week_figure => 'สัปดาห์นี้';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
      one: '$count วัน',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'เดือนนี้';

  @override
  String get stats_this_year => 'ปีนี้';

  @override
  String get stats_in_a_row => 'ติดต่อกัน';

  @override
  String get stats_words_saved => 'คำที่บันทึก';

  @override
  String get stats_minutes_a_day => 'นาทีต่อวัน';

  @override
  String get stats_hours_a_month => 'ชั่วโมงต่อเดือน';

  @override
  String stats_counted_since(String date) {
    return 'นับตั้งแต่ $date ก่อนหน้านั้นไม่มีข้อมูล';
  }

  @override
  String get stats_nothing => 'ยังไม่ได้อ่านหรือดูอะไร';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ตัวอักษร',
      one: '$countString ตัวอักษร',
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
      other: '$countString คำ',
      one: '$countString คำ',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'หนังสือเสียง';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get open_source_licenses => 'ใบอนุญาตซอฟต์แวร์โอเพนซอร์ส';

  @override
  String get open_source_licenses_subtitle =>
      'แพ็กเกจที่ใช้สร้าง Tabiyomi และใบอนุญาตของแต่ละแพ็กเกจ';

  @override
  String get open_source_licenses_empty => 'ไม่มีข้อมูลใบอนุญาต';

  @override
  String get help => 'ช่วยเหลือ';

  @override
  String get no_downloads => 'ยังไม่มีการดาวน์โหลด';

  @override
  String get edit_categories => 'แก้ไขหมวดหมู่';

  @override
  String get add => 'เพิ่ม';

  @override
  String get add_category => 'เพิ่มหมวดหมู่';

  @override
  String get update_these_titles => 'อัปเดตเรื่องเหล่านี้';

  @override
  String get show_in_the_library => 'แสดงในคลัง';

  @override
  String get all_categories => 'หมวดหมู่ทั้งหมด';

  @override
  String get all_categories_hint => 'จัดลำดับ เพิ่ม ลบ';

  @override
  String category_hidden(String name) {
    return 'ซ่อน “$name” แล้ว';
  }

  @override
  String get name => 'ชื่อ';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => 'มีหมวดหมู่ชื่อนี้อยู่แล้ว!';

  @override
  String get delete_category => 'ลบหมวดหมู่';

  @override
  String delete_category_msg(Object name) {
    return 'คุณต้องการลบหมวดหมู่ $name นี้หรือไม่?';
  }

  @override
  String get rename_category => 'เปลี่ยนชื่อหมวดหมู่';

  @override
  String get general => 'ทั่วไป';

  @override
  String get app_language => 'ภาษาของแอป';

  @override
  String get default_subtitle_language => 'ภาษาคำบรรยายเริ่มต้น';

  @override
  String get appearance => 'รูปลักษณ์';

  @override
  String get theme => 'ธีม';

  @override
  String get dark_mode => 'โหมดมืด';

  @override
  String get follow_system_theme => 'ตามอุปกรณ์';

  @override
  String get on => 'เปิด';

  @override
  String get off => 'ปิด';

  @override
  String get pure_black_dark_mode => 'ดำสนิท';

  @override
  String get tint_surfaces_with_palette => 'แต้มสีพื้นหลัง';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'ใส่สีให้พื้นหลัง การ์ด และแถบด้วย ไม่ใช่แค่ปุ่ม';

  @override
  String get timestamp => 'วันที่';

  @override
  String get relative_timestamp => 'วันที่แบบสัมพัทธ์';

  @override
  String get relative_timestamp_short => 'สั้น (วันนี้, เมื่อวาน)';

  @override
  String get relative_timestamp_long => 'ยาว (3 วันที่แล้ว)';

  @override
  String get date_format => 'รูปแบบวันที่';

  @override
  String get reader => 'การอ่าน';

  @override
  String get refresh => 'รีเฟรช';

  @override
  String get reader_subtitle => 'การแสดงผล หน้า ปุ่มควบคุม ตอน';

  @override
  String get reading_mode_vertical => 'แนวตั้ง';

  @override
  String get reading_mode_left_to_right => 'ซ้ายไปขวา';

  @override
  String get reading_mode_right_to_left => 'ขวาไปซ้าย';

  @override
  String get reading_mode_vertical_continuous => 'แนวตั้งแบบต่อเนื่อง';

  @override
  String get reading_mode_webtoon => 'เว็บตูน';

  @override
  String get double_tap_animation_speed =>
      'ความเร็วการเคลื่อนไหวของการแตะสองครั้ง';

  @override
  String get double_tap => 'แตะสองครั้ง';

  @override
  String get zoom => 'ซูม';

  @override
  String get panel_by_panel => 'ทีละช่อง';

  @override
  String get sharpen_pages => 'ทำให้หน้าที่เบลอคมชัดขึ้น';

  @override
  String get normal => 'ปกติ';

  @override
  String get fast => 'เร็ว';

  @override
  String get no_animation => 'ไม่มีการเคลื่อนไหว';

  @override
  String get animate_page_transitions => 'การเคลื่อนไหวเมื่อเปลี่ยนหน้า';

  @override
  String get crop_borders => 'ตัดขอบ';

  @override
  String get downloads => 'ดาวน์โหลด';

  @override
  String get download_location => 'ตำแหน่งดาวน์โหลด';

  @override
  String get custom_location => 'ตำแหน่งที่กำหนดเอง';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'บน iPad ของฉัน',
      'other': 'บน iPhone ของฉัน',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'เฉพาะ Wi-Fi';

  @override
  String get save_as_cbz_archive => 'จัดเก็บเป็น CBZ';

  @override
  String get delete_download_after_reading => 'ลบไฟล์ดาวน์โหลดหลังอ่านหรือดูจบ';

  @override
  String get delete_after_reading_slot => 'ลบตอนไหน';

  @override
  String get delete_after_reading_last => 'ตอนที่เพิ่งอ่านหรือดูจบ';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ย้อนกลับไป $n ตอน',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'เก็บตอนที่จบแล้วไว้บ้าง เพื่อย้อนกลับไปดูได้แบบออฟไลน์';

  @override
  String get delete_bookmarked_after_reading => 'ลบตอนที่บุ๊กมาร์กไว้ด้วย';

  @override
  String get auto_download => 'ดาวน์โหลดอัตโนมัติ';

  @override
  String get download_new_chapters => 'ดาวน์โหลดตอนใหม่';

  @override
  String get download_new_chapters_subtitle =>
      'หลังอัปเดตชั้นหนังสือ ให้เข้าคิวดาวน์โหลดตอนใหม่ที่ยังไม่ได้อ่านของเรื่องที่อยู่ในชั้นหนังสือ';

  @override
  String get download_new_chapters_included => 'เฉพาะหมวดหมู่เหล่านี้';

  @override
  String get download_new_chapters_excluded => 'ยกเว้นหมวดหมู่เหล่านี้';

  @override
  String get download_new_chapters_all_categories => 'ทุกหมวดหมู่';

  @override
  String get download_ahead => 'ดาวน์โหลดล่วงหน้าขณะอ่าน';

  @override
  String get download_ahead_subtitle =>
      'ขณะอ่านตอนที่ดาวน์โหลดแล้วของเรื่องในชั้นหนังสือ ให้ดาวน์โหลดตอนถัดไปที่ยังไม่ได้อ่าน';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ตอนถัดไป',
      one: 'ตอนถัดไป',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'ดาวน์โหลดล่วงหน้าขณะดู';

  @override
  String get download_ahead_watching_subtitle =>
      'ขณะดูตอนที่ดาวน์โหลดแล้วของเรื่องในชั้นหนังสือ ให้ดาวน์โหลดตอนถัดไปที่ยังไม่ได้ดู';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ตอนถัดไป',
      one: 'ตอนถัดไป',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'ดาวน์โหลดพร้อมกัน';

  @override
  String get only_include_pinned_sources => 'เฉพาะแหล่งที่ปักหมุดเท่านั้น';

  @override
  String get nsfw_sources => 'แหล่งที่มา NSFW (18+)';

  @override
  String get nsfw_sources_show => 'แสดงในรายการแหล่งที่มาและส่วนขยาย';

  @override
  String get nsfw_sources_info =>
      'สิ่งนี้ไม่ได้ป้องกันส่วนขยายที่ไม่เป็นทางการหรือที่อาจถูกตั้งค่าสถานะผิดพลาดจากการแสดงเนื้อหา NSFW (18+) ภายในแอป';

  @override
  String get version => 'เวอร์ชัน';

  @override
  String get check_for_update => 'ตรวจสอบการอัปเดต';

  @override
  String get release_notes => 'บันทึกประจำรุ่น';

  @override
  String get logs_on => 'เปิดการบันทึก';

  @override
  String get share_app_logs => 'แชร์บันทึกแอป';

  @override
  String get no_app_logs => 'ไม่มีไฟล์ logs.txt!';

  @override
  String get failed => 'ล้มเหลว!';

  @override
  String n_days_ago(Object days) {
    return '$days วันที่แล้ว';
  }

  @override
  String get today => 'วันนี้';

  @override
  String get yesterday => 'เมื่อวาน';

  @override
  String get a_week_ago => 'สัปดาห์ที่แล้ว';

  @override
  String get next_week => 'สัปดาห์หน้า';

  @override
  String get add_to_library => 'เพิ่มไปที่ชั้นหนังสือ';

  @override
  String get completed => 'จบแล้ว';

  @override
  String get ongoing => 'ยังไม่จบ';

  @override
  String get on_hiatus => 'พักชั่วคราว';

  @override
  String get canceled => 'ยกเลิก';

  @override
  String get publishing_finished => 'ตีพิมพ์จบแล้ว';

  @override
  String get unknown => 'ไม่รู้จัก';

  @override
  String get error => 'ข้อผิดพลาด';

  @override
  String error_with_message(Object error) {
    return 'ข้อผิดพลาด: $error';
  }

  @override
  String get no_pages_available => 'ข้อผิดพลาด: ไม่มีหน้าให้แสดง';

  @override
  String get set_categories => 'ตั้งหมวดหมู่';

  @override
  String get edit => 'แก้ไข';

  @override
  String get in_library => 'ในชั้นหนังสือ';

  @override
  String get filter_scanlator_groups => 'กรองกลุ่มแปล';

  @override
  String get reset => 'คืนค่า';

  @override
  String get source_title => 'ชื่อแหล่งที่มา';

  @override
  String get create_extension => 'สร้างส่วนขยาย';

  @override
  String get developer_mode => 'โหมดนักพัฒนา';

  @override
  String get developer_mode_subtitle =>
      'แสดงเครื่องมือนักพัฒนาส่วนขยาย (สร้างส่วนขยาย, แก้ไขโค้ด)';

  @override
  String get choose_extension_language => 'เลือกภาษาส่วนขยาย';

  @override
  String get lang => 'ภาษา';

  @override
  String get base_url => 'URL หลัก';

  @override
  String get api_url_optional => 'URL ของ API (ไม่บังคับ)';

  @override
  String get icon_url => 'URL ไอคอน';

  @override
  String get source_icon_url => 'URL ไอคอนแหล่งที่มา';

  @override
  String get notes => 'หมายเหตุ';

  @override
  String get extension_name_example => 'ตัวอย่าง: myAnime';

  @override
  String get language_code_example => 'ตัวอย่าง: th';

  @override
  String get base_url_example => 'ตัวอย่าง: https://example.com';

  @override
  String get api_url_example => 'ตัวอย่าง: https://api.example.com';

  @override
  String get extension_notes_example => 'ตัวอย่าง: ส่วนขยายนี้ต้องเข้าสู่ระบบ';

  @override
  String get type => 'ประเภท';

  @override
  String get target => 'เป้าหมาย';

  @override
  String get source_type_single => 'เว็บเดียว';

  @override
  String get source_type_multi => 'หลายเว็บ';

  @override
  String get source_type_torrent => 'ทอร์เรนต์';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS คอมไพล์ของ LNReader';

  @override
  String get source_created_successfully => 'สร้างแหล่งที่มาเรียบร้อยแล้ว';

  @override
  String get source_updated_successfully => 'อัปเดตแหล่งที่มาแล้ว';

  @override
  String get source_already_exists => 'แหล่งที่มามีอยู่แล้ว';

  @override
  String get error_when_creating_source => 'เกิดข้อผิดพลาดในการสร้างแหล่งที่มา';

  @override
  String get error_when_updating_source => 'เกิดข้อผิดพลาดขณะอัปเดตแหล่งที่มา';

  @override
  String get cookies_deleted => 'ลบคุกกี้แล้ว!';

  @override
  String get delete_all_cookies => 'ลบคุกกี้ทั้งหมด';

  @override
  String get chapter_number => 'หมายเลขตอน';

  @override
  String get episode_number => 'หมายเลขตอน';

  @override
  String get share => 'แชร์';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ตอน',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ขาด $count ตอน',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'ไม่มีคำอธิบาย';

  @override
  String get resume => 'ทำต่อ';

  @override
  String get read => 'อ่าน';

  @override
  String get watch => 'ดู';

  @override
  String get popular => 'ยอดนิยม';

  @override
  String get open_in_browser => 'เปิดในเบราว์เซอร์';

  @override
  String get clear_cookie => 'ล้างคุกกี้';

  @override
  String get show_page_number => 'แสดงเลขหน้า';

  @override
  String get from_library => 'จากชั้นหนังสือ';

  @override
  String get downloaded_chapter => 'ตอนที่ดาวน์โหลด';

  @override
  String get all_pages => 'ทุกหน้า';

  @override
  String page(Object page) {
    return 'หน้าที่ $page';
  }

  @override
  String get global_search => 'ค้นหาในทุกแหล่ง';

  @override
  String get color_blend_level => 'ความเข้มของสีแต้ม';

  @override
  String get accent_from_covers => 'สีจากภาพปก';

  @override
  String get accent_from_covers_subtitle =>
      'ปุ่มและลิงก์ของแต่ละเรื่องใช้สีตามภาพปก';

  @override
  String get own_color => 'สีของคุณ';

  @override
  String get own_color_hue => 'เฉดสี';

  @override
  String get own_color_lightness => 'ความสว่าง';

  @override
  String get own_color_hex => 'รหัสสี Hex';

  @override
  String get own_color_hex_help => 'หกตัวอักษร 0-9 และ A-F';

  @override
  String get own_color_use => 'ใช้สีนี้';

  @override
  String get app_icon => 'ไอคอน';

  @override
  String get app_icon_failed => 'เปลี่ยนไอคอนไม่ได้';

  @override
  String get color_persimmon => 'ส้มลูกพลับ';

  @override
  String get color_pine => 'เขียวสน';

  @override
  String current(Object char) {
    return 'ปัจจุบัน $char';
  }

  @override
  String finished(Object char) {
    return 'เสร็จแล้ว $char';
  }

  @override
  String next(Object char) {
    return 'ถัดไป $char';
  }

  @override
  String previous(Object char) {
    return 'ก่อนหน้า $char';
  }

  @override
  String get no_result => 'ไม่พบผลลัพธ์';

  @override
  String settings_search_none(String query) {
    return 'ไม่พบการตั้งค่าสำหรับ “$query”';
  }

  @override
  String get send => 'ส่ง';

  @override
  String get delete => 'ลบ';

  @override
  String get start_downloading => 'เริ่มดาวน์โหลด';

  @override
  String get retry => 'ลองใหม่';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'ดาวน์โหลด $chapter ไม่ได้: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'ดาวน์โหลดแล้ว $done ล้มเหลว $failed';
  }

  @override
  String get waiting_for_wifi => 'รอ Wi-Fi';

  @override
  String get waiting_for_network => 'รอเครือข่าย';

  @override
  String get downloads_wait_for_network =>
      'ไม่มีการเชื่อมต่อ การดาวน์โหลดจะทำต่อเมื่อเชื่อมต่อได้';

  @override
  String get download_no_video => 'แหล่งที่มาไม่ส่งวิดีโอที่ดาวน์โหลดได้มา';

  @override
  String get download_source_timeout => 'แหล่งที่มาตอบกลับไม่ทันเวลา';

  @override
  String get cancel_all_downloads => 'ยกเลิกการดาวน์โหลดทั้งหมด';

  @override
  String get cancel_all_downloads_msg =>
      'ยกเลิกการดาวน์โหลดทั้งหมดในคิวไหม สิ่งที่บันทึกไว้แล้วจะถูกลบ';

  @override
  String get clear_failed_downloads => 'ล้างที่ล้มเหลว';

  @override
  String get clear_failed_downloads_msg =>
      'นำรายการที่ดาวน์โหลดล้มเหลวออกจากคิวไหม';

  @override
  String update_check_failed(String reason) {
    return 'ตรวจหาการอัปเดตไม่ได้: $reason';
  }

  @override
  String get retry_failed => 'ลองที่ล้มเหลวอีกครั้ง';

  @override
  String get backup_created => 'สร้างข้อมูลสำรองแล้ว';

  @override
  String backup_failed(String reason) {
    return 'สำรองข้อมูลไม่สำเร็จ: $reason';
  }

  @override
  String get backup_unrecognized => 'ไฟล์นี้ไม่ใช่ข้อมูลสำรองที่แอปกู้คืนได้';

  @override
  String restore_failed(String reason) {
    return 'กู้คืนไม่ได้: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'กู้คืนข้อมูลสำรองแล้ว แต่ยังไม่ได้ซิงค์: $reason\nการซิงค์ครั้งถัดไปจะส่งให้';
  }

  @override
  String get add_chapters => 'เพิ่มตอน';

  @override
  String get delete_chapters => 'ลบออกจากชั้นหนังสือไหม';

  @override
  String get local_chapters_files_stay =>
      'ไฟล์จริงจะไม่ถูกลบ การสแกนใหม่จึงนำกลับมาได้';

  @override
  String get default0 => 'ค่าเริ่มต้น';

  @override
  String get total_chapters => 'ตอนทั้งหมด';

  @override
  String get total_episodes => 'รวมตอน';

  @override
  String get import_files => 'ไฟล์';

  @override
  String get split_epub_chapters => 'แบ่งเป็นตอน';

  @override
  String get split_epub_chapters_description =>
      'นำเข้าแต่ละบทใน EPUB เป็นรายการแยกกัน';

  @override
  String get dont_split_epub_chapters => 'ไม่ต้องแบ่ง';

  @override
  String get nothing_read_recently => 'ยังไม่ได้อ่านอะไรเลย';

  @override
  String get nothing_watched_recently => 'ไม่ได้ดูอะไรเมื่อเร็วๆ นี้';

  @override
  String get status => 'สถานะ';

  @override
  String get not_started => 'ยังไม่เริ่ม';

  @override
  String get score => 'คะแนน';

  @override
  String get start_date => 'วันที่เริ่ม';

  @override
  String get finish_date => 'วันที่สิ้นสุด';

  @override
  String get reading => 'กำลังอ่าน';

  @override
  String get on_hold => 'พักไว้ก่อน';

  @override
  String get dropped => 'เลิกอ่าน';

  @override
  String get plan_to_read => 'วางแผนจะอ่าน';

  @override
  String get re_reading => 'อ่านซ้ำอีกครั้ง';

  @override
  String get chapters => 'ตอน';

  @override
  String get add_tracker => 'เพิ่มการติดตาม';

  @override
  String get one_tracker => '1 ตัวติดตาม';

  @override
  String n_tracker(Object n) {
    return '$n ตัวติดตาม';
  }

  @override
  String get tracking => 'การติดตาม';

  @override
  String get syncing => 'การซิงค์';

  @override
  String get sync_starting => 'กำลังเริ่มการซิงค์...';

  @override
  String get sync_finished => 'การซิงค์เสร็จสิ้น';

  @override
  String get sync_pair_anew => 'จับคู่อีกครั้ง';

  @override
  String get sync_unpaired => 'ไม่ได้จับคู่แล้ว';

  @override
  String get sync_away_help =>
      'ให้ทั้งสองอยู่ในเครือข่ายเดียวกันหรือบน Tailscale';

  @override
  String get sync_away => 'ติดต่อโฮสต์ไม่ได้';

  @override
  String get sync_with_this_device => 'กับโฮสต์ของอุปกรณ์นี้';

  @override
  String sync_with_host(String server) {
    return 'กับโฮสต์ที่ $server';
  }

  @override
  String get sync_never => 'ยังไม่เคยซิงค์';

  @override
  String sync_last(String when) {
    return 'ซิงค์ล่าสุด: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'ซิงค์เมื่อ $time';
  }

  @override
  String get sync_failed => 'การซิงค์ล้มเหลว';

  @override
  String get sync_restore_in_progress => 'ข้ามการซิงค์ — กำลังกู้คืน';

  @override
  String sync_progress_percent(Object percent) {
    return 'กำลังซิงค์… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'กำลังซิงค์…';

  @override
  String get sync_button_sync => 'ซิงค์ตอนนี้';

  @override
  String get sync_button_upload => 'อัปโหลดเท่านั้น';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return 'โฮสต์จะรับคลังของ $_temp0 เครื่องนี้';
  }

  @override
  String get sync_button_upload_info =>
      'ข้อมูลของอุปกรณ์นี้จะเขียนทับข้อมูลของโฮสต์ในส่วนที่มีเหมือนกัน จะไม่มีการลบข้อมูลบนโฮสต์';

  @override
  String get sync_button_download => 'ดาวน์โหลดเท่านั้น';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone ',
      'ipad': 'iPad ',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return '$_temp0เครื่องนี้จะได้รับทุกอย่างจากโฮสต์';
  }

  @override
  String get sync_button_download_info =>
      'ดึงทุกอย่างจากโฮสต์ จะไม่มีการลบข้อมูลบนอุปกรณ์นี้';

  @override
  String get sync_status_unauthorized => 'จับคู่กับโฮสต์อีกครั้ง';

  @override
  String get sync_on => 'ซิงค์เอง';

  @override
  String get sync_auto => 'ซิงค์ขณะเปิดแอปด้วย';

  @override
  String get sync_once => 'ครั้งเดียว ทิศทางเดียว';

  @override
  String get sync_devices => 'อุปกรณ์';

  @override
  String get sync_when_info => 'เมื่อเปิด ออกจาก และกลับมาที่แอป';

  @override
  String get sync_auto_off => 'ปิด';

  @override
  String get sync_auto_5_minutes => 'ทุก 5 นาที';

  @override
  String get sync_auto_10_minutes => 'ทุก 10 นาที';

  @override
  String get sync_auto_30_minutes => 'ทุก 30 นาที';

  @override
  String get sync_auto_1_hour => 'ทุก 1 ชั่วโมง';

  @override
  String get sync_auto_3_hours => 'ทุก 3 ชั่วโมง';

  @override
  String get sync_auto_6_hours => 'ทุก 6 ชั่วโมง';

  @override
  String get sync_auto_12_hours => 'ทุก 12 ชั่วโมง';

  @override
  String get description => 'คำอธิบาย';

  @override
  String get reorder_navigation => 'ปรับแต่งการนำทาง';

  @override
  String get reorder_navigation_description =>
      'จัดเรียงและปรับแต่งการนำทางแต่ละรายการตามความต้องการของคุณ';

  @override
  String get nav_always_shown => 'แสดงเสมอ';

  @override
  String get nav_not_shown => 'ไม่อยู่ในแถบ';

  @override
  String nav_shown_as(String name) {
    return 'ในแถบใช้ชื่อ $name';
  }

  @override
  String get nav_order_help =>
      'ลากเพื่อเปลี่ยนลำดับ คลังและกิจกรรมจะใช้ชื่อส่วนนั้นเมื่อเปิดอยู่เพียงส่วนเดียว';

  @override
  String get tab_bar => 'แถบแท็บ';

  @override
  String get tab_bar_glass => 'กระจก';

  @override
  String get tab_bar_plain => 'เรียบ';

  @override
  String get tab_bar_small => 'เล็ก';

  @override
  String get show_updates_badge => 'แสดงป้ายเมื่อมีตอนใหม่';

  @override
  String get show_updates_badge_description =>
      'นับตอนที่พบตั้งแต่คุณเปิดหน้าอัปเดตครั้งล่าสุด';

  @override
  String get full_screen_player => 'ใช้โหมดเต็มหน้าจอ';

  @override
  String episode_progress(Object n) {
    return 'ที่ $n';
  }

  @override
  String n_episodes(int n) {
    return '$n ตอน';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ขาด $count ตอน',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'แหล่งมังงะ';

  @override
  String get anime_sources => 'แหล่งอนิเมะ';

  @override
  String get novel_sources => 'แหล่งที่มานิยาย';

  @override
  String get anime_extensions => 'ส่วนขยายอนิเมะ';

  @override
  String get manga_extensions => 'ส่วนขยายมังงะ';

  @override
  String get novel_extensions => 'ส่วนขยายของนิยาย';

  @override
  String get extension_settings => 'การตั้งค่าส่วนขยาย';

  @override
  String get anime => 'อนิเมะ';

  @override
  String get manga => 'มังงะ';

  @override
  String get novel => 'นิยาย';

  @override
  String get library_no_category_exist => 'คุณยังไม่ได้สร้างหมวดหมู่อะไรเลย';

  @override
  String get watching => 'กำลังดู';

  @override
  String get plan_to_watch => 'วางแผนว่าจะดู';

  @override
  String get re_watching => 'ดูซ้ำอีกครั้ง';

  @override
  String get episodes => 'ตอน';

  @override
  String get download => 'ดาวน์โหลด';

  @override
  String get upload => 'อัปโหลด';

  @override
  String get new_update_available => 'มีอัปเดตใหม่พร้อมใช้งาน';

  @override
  String get searching_for_updates => 'กำลังค้นหาการอัปเดต...';

  @override
  String get no_new_updates_available => 'ยังไม่มีอัปเดตใหม่พร้อมใช้งาน';

  @override
  String get uninstall => 'ถอนการติดตั้ง';

  @override
  String uninstall_extension(Object ext) {
    return 'ถอนการติดตั้งส่วนขยาย $ext หรือไม่?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'แตะสองครั้งเพื่อค้นหา $type ทั้งหมด';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'แสดงคำแนะนำการค้นหาด้วยการแตะสองครั้ง';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'แสดงคำแนะนำในแท็บชั้นหนังสือว่าการแตะสองครั้งจะเปิด “ค้นหาจากทั้งหมด”';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" มีอยู่ในชั้นหนังสือของคุณแล้วผ่าน $source';
  }

  @override
  String get add_anyway => 'เพิ่มต่อไป';

  @override
  String get extension_detail => 'รายละเอียดส่วนขยาย';

  @override
  String get scale_type => 'ประเภทสเกล';

  @override
  String get scale_type_fit_screen => 'พอดีจอ';

  @override
  String get scale_type_stretch => 'เต็มจอ';

  @override
  String get scale_type_fit_width => 'พอดีความกว้าง';

  @override
  String get scale_type_fit_height => 'พอดีความสูง';

  @override
  String get scale_type_original_size => 'ขนาดดั้งเดิม';

  @override
  String get page_preload_amount => 'จำนวนหน้าที่โหลดล่วงหน้า';

  @override
  String get page_preload_amount_subtitle =>
      'จำนวนหน้าที่จะโหลดไว้ล่วงหน้าเมื่ออ่าน ค่าที่สูงจะส่งผลให้ประสบการณ์การอ่านไหลลื่นยิ่งขึ้น โดยใช้แคชและเครือข่ายที่มากขึ้น';

  @override
  String get image_loading_error => 'ไม่สามารถโหลดรูปภาพนี้ได้';

  @override
  String get page_error_no_connection => 'ไม่มีการเชื่อมต่อ';

  @override
  String get page_error_busy => 'เซิร์ฟเวอร์ไม่ว่าง';

  @override
  String get page_error_not_found => 'ไม่พบหน้า';

  @override
  String get add_episodes => 'เพิ่มตอน';

  @override
  String get video_quality => 'คุณภาพ';

  @override
  String get video_subtitle => 'คำบรรยาย';

  @override
  String get check_for_extension_updates => 'ตรวจสอบการอัปเดตส่วนขยาย';

  @override
  String get auto_extensions_updates => 'อัปเดตส่วนขยายอัตโนมัติ';

  @override
  String get check_for_app_updates => 'ตรวจสอบการอัปเดตแอปเมื่อเริ่มต้น';

  @override
  String get reading_mode => 'โหมดการอ่าน';

  @override
  String get custom_filter => 'ตัวกรองที่กำหนดเอง';

  @override
  String get background_from_page => 'ตามหน้า';

  @override
  String get background_from_page_hint =>
      'พื้นหลังใช้สีขอบของแต่ละหน้า แบบแถบยาวยังเป็นสีดำ';

  @override
  String get background_color => 'สีพื้นหลัง';

  @override
  String get white => 'ขาว';

  @override
  String get black => 'ดำ';

  @override
  String get grey => 'เทา';

  @override
  String get automaic => 'อัตโนมัติ';

  @override
  String get load_more => 'โหลดเพิ่ม';

  @override
  String get cancel_all_for_this_series => 'ยกเลิกทั้งหมดของเรื่องนี้';

  @override
  String get move_to_top => 'ย้ายไปบนสุด';

  @override
  String get move_series_to_top => 'ย้ายเรื่องไปบนสุด';

  @override
  String get move_to_bottom => 'ย้ายไปล่างสุด';

  @override
  String get move_series_to_bottom => 'ย้ายเรื่องไปล่างสุด';

  @override
  String get login => 'เข้าสู่ระบบ';

  @override
  String login_into(Object tracker) {
    return 'เข้าสู่ระบบ $tracker';
  }

  @override
  String get email_adress => 'ที่อยู่อีเมล';

  @override
  String get wrong_email_or_password => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get password => 'รหัสผ่าน';

  @override
  String log_out_from(Object tracker) {
    return 'ออกจากระบบของ $tracker?';
  }

  @override
  String get log_out => 'ออกจากระบบ';

  @override
  String get update_pending => 'กำลังรออัปเดต';

  @override
  String get update_all => 'อัปเดตทั้งหมด';

  @override
  String get backup_and_restore => 'การสำรองและกู้คืนข้อมูล';

  @override
  String get create_backup => 'สร้างข้อมูลสำรอง';

  @override
  String get backup_now_without_keys => 'ทุกอย่างยกเว้นคีย์และการลงชื่อเข้าใช้';

  @override
  String get backup_now_all => 'ทุกอย่าง รวมคีย์และการลงชื่อเข้าใช้';

  @override
  String get back_up_now => 'สำรองตอนนี้';

  @override
  String get restore_backup => 'กู้คืนข้อมูลสำรอง';

  @override
  String get encrypt_backups => 'เข้ารหัสข้อมูลสำรอง';

  @override
  String get encrypt_backups_info =>
      'ป้องกันไฟล์สำรองด้วยรหัสผ่านโดยใช้การเข้ารหัส AES';

  @override
  String get no_secure_storage => 'ไม่พบที่จัดเก็บที่ปลอดภัย';

  @override
  String get no_keyring_warning =>
      'ระบบนี้ไม่มีบริการพวงกุญแจ (เช่น gnome-keyring หรือ kwallet บน Linux) จึงเก็บรหัสผ่านอย่างปลอดภัยไม่ได้\n\nจะเก็บแบบไม่เข้ารหัสไว้ในฐานข้อมูลของแอปบนเครื่องแทนไหม ผู้ที่เข้าถึงข้อมูลแอปบนอุปกรณ์นี้ได้จะอ่านรหัสผ่านได้';

  @override
  String get backup_store_unencrypted => 'จัดเก็บโดยไม่เข้ารหัส';

  @override
  String get enter_backup_password => 'ป้อนรหัสผ่านข้อมูลสำรอง';

  @override
  String get incorrect_password_try_again =>
      'รหัสผ่านไม่ถูกต้อง โปรดลองอีกครั้ง';

  @override
  String get set_backup_password => 'ตั้งรหัสผ่านข้อมูลสำรอง';

  @override
  String get confirm_password => 'ยืนยันรหัสผ่าน';

  @override
  String get passwords_do_not_match => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get password_required_to_restore =>
      'จำเป็นต้องใช้รหัสผ่านในการกู้คืนข้อมูลสำรองนี้';

  @override
  String get backup_frequency => 'ความถี่การสำรองข้อมูล';

  @override
  String get backup_location => 'ตำแหน่งจัดเก็บไฟล์สำรอง';

  @override
  String get backup_and_restore_warning_info =>
      'คุณควรเก็บสำเนาไฟล์สำรองไว้ที่อื่นด้วย';

  @override
  String get every_6_hours => 'ทุก 6 ชั่วโมง';

  @override
  String get every_12_hours => 'ทุก 12 ชั่วโมง';

  @override
  String get daily => 'ทุกวัน';

  @override
  String get every_2_days => 'ทุก 2 วัน';

  @override
  String get weekly => 'ทุกสัปดาห์';

  @override
  String get restore_sync_question_title => 'ซิงค์การกู้คืนนี้หรือไม่?';

  @override
  String get restore_sync_question_message_replace =>
      'อุปกรณ์นี้ซิงค์กับอุปกรณ์อื่นของคุณ อัปโหลดชั้นหนังสือที่กู้คืนตอนนี้ไหม สิ่งที่อยู่ในข้อมูลสำรองจะแทนที่ข้อมูลบนอุปกรณ์เหล่านั้น ส่วนเรื่องที่ไม่มีในข้อมูลสำรองจะยังอยู่ที่นั่น ถ้าไม่ จะไม่มีการอัปโหลด';

  @override
  String get restore_sync_question_message_merge =>
      'อุปกรณ์นี้ซิงค์กับอุปกรณ์อื่นของคุณ ซิงค์การเปลี่ยนแปลงจากการกู้คืนตอนนี้ไหม ข้อมูลที่ใหม่กว่าบนอุปกรณ์เหล่านั้นจะยังอยู่ ถ้าไม่ จะส่งขึ้นไปในการซิงค์ครั้งถัดไป';

  @override
  String get restore_sync_question_skip => 'ไว้ทีหลัง';

  @override
  String get restore_sync_question_confirm => 'ใช่ ซิงค์';

  @override
  String get restore_sync_disabled_question_title => 'การซิงค์ถูกปิดใช้งานอยู่';

  @override
  String get restore_sync_disabled_question_message =>
      'การซิงค์ปิดอยู่ ต้องการเปิดอีกครั้งและอัปโหลดข้อมูลที่กู้คืนหรือไม่?';

  @override
  String get restore_sync_question_reenable => 'ใช่ เปิดใช้งานและซิงค์';

  @override
  String get restore_sync_question_keep_disabled => 'ปิดไว้ต่อไป';

  @override
  String get restore_sync_uploading => 'กำลังซิงค์ข้อมูลที่กู้คืน…';

  @override
  String get restore_sync_upload_success => 'ซิงค์ข้อมูลที่กู้คืนสำเร็จ';

  @override
  String get services => 'บริการ';

  @override
  String get tracking_warning_info =>
      'สิ่งที่คุณอ่านหรือดูจะถูกส่งไปยังเว็บไซต์เหล่านี้ เชื่อมเรื่องด้วยการติดตามในหน้าของเรื่อง';

  @override
  String get use_page_tap_zones => 'แตะด้านข้างเพื่อพลิกหน้า';

  @override
  String get manage_trackers => 'จัดการตัวติดตาม';

  @override
  String get restore => 'กู้คืน';

  @override
  String get restore_here => 'กู้คืนที่นี่';

  @override
  String get save_as => 'จัดเก็บเป็น';

  @override
  String get backups => 'ข้อมูลสำรอง';

  @override
  String get by_name => 'โดยชื่อ';

  @override
  String get chapter_order => 'ลำดับตอน';

  @override
  String get sort_in_order => 'ตามลำดับ';

  @override
  String get sort_by_date => 'ตามวันที่';

  @override
  String get sort_by_group => 'ตามกลุ่ม';

  @override
  String get sort_first_to_last => 'ตอนแรกไปตอนสุดท้าย';

  @override
  String get sort_last_to_first => 'ตอนสุดท้ายไปตอนแรก';

  @override
  String get sort_oldest_first => 'เก่าสุดก่อน';

  @override
  String get sort_newest_first => 'ใหม่สุดก่อน';

  @override
  String get sort_a_to_z => 'A ถึง Z';

  @override
  String get sort_z_to_a => 'Z ถึง A';

  @override
  String get use_for_all_manga => 'ใช้กับมังงะทั้งหมด';

  @override
  String get use_for_all_novels => 'ใช้กับนิยายทั้งหมด';

  @override
  String get use_for_all_anime => 'ใช้กับอนิเมะทั้งหมด';

  @override
  String get default_order_changed => 'เปลี่ยนลำดับเริ่มต้นแล้ว';

  @override
  String get installed => 'ติดตั้งแล้ว';

  @override
  String get auto_scroll => 'เลื่อนอัตโนมัติ';

  @override
  String get auto_scroll_continuous_only => 'เฉพาะตอนอ่านในโหมดต่อเนื่อง';

  @override
  String get video_audio => 'เสียง';

  @override
  String get player => 'ตัวเล่น';

  @override
  String get markEpisodeAsSeenSetting =>
      'กำหนดจุดที่จะทำเครื่องหมายตอนว่าดูแล้ว';

  @override
  String get mark_duplicate_chapters_read =>
      'ทำเครื่องหมายตอนที่หมายเลขซ้ำกันว่าอ่านแล้ว';

  @override
  String get skip_read_chapters => 'ข้ามตอนที่อ่านแล้ว';

  @override
  String get skip_read_chapters_subtitle =>
      'ปุ่มตอนถัดไปและตอนก่อนหน้าจะข้ามตอนที่อ่านแล้ว';

  @override
  String get skip_filtered_chapters => 'ข้ามตอนที่ถูกกรอง';

  @override
  String get skip_duplicate_chapters => 'ข้ามตอนที่ซ้ำ';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'อ่านเพียงฉบับเดียวของแต่ละหมายเลขตอน โดยเลือกจากกลุ่มแปลเดียวกันเมื่อมี';

  @override
  String get default_playback_speed_length => 'ความเร็วการเล่นเริ่มต้น';

  @override
  String get updateProgressAfterReading => 'อัปเดตความคืบหน้าหลังอ่าน';

  @override
  String get no_sources_installed => 'ยังไม่มีแหล่งใดถูกติดตั้ง!';

  @override
  String get show_extensions => 'แสดงส่วนขยาย';

  @override
  String get skip_back_forward_by => 'ระยะข้ามไปข้างหน้าและย้อนกลับ';

  @override
  String get skip_back_forward_by_info =>
      'ในตัวเล่น หน้าจอล็อก และการอ่านออกเสียง';

  @override
  String get enable_auto_skip => 'ข้ามอัตโนมัติ';

  @override
  String get aniskip_button_timeout => 'ปุ่มข้ามแสดงนาน';

  @override
  String get skip_opening => 'ข้ามเพลงเปิด';

  @override
  String get skip_ending => 'ข้ามเพลงปิด';

  @override
  String get skip_recap => 'ข้ามเรื่องย่อตอนก่อน';

  @override
  String get openings_endings => 'เพลงเปิดและเพลงปิด';

  @override
  String get enable_auto_skip_info => 'เมื่อปิด จะแสดงปุ่มข้ามแทน';

  @override
  String get aniskip_about =>
      'เวลาที่ผู้ชมทำเครื่องหมายไว้ สำหรับอนิเมะหลายเรื่อง';

  @override
  String get aniskip_searching => 'กำลังค้นหาตอนนี้…';

  @override
  String get aniskip_no_times => 'ไม่มีเวลาของตอนนี้';

  @override
  String get aniskip_no_show => 'ไม่พบเรื่องนี้';

  @override
  String get aniskip_failed => 'เข้าถึง AniSkip ไม่ได้';

  @override
  String get aniskip_show => 'เรื่อง';

  @override
  String get own_skip_times => 'เวลาที่ตั้งเองของเรื่องนี้';

  @override
  String get own_skip_times_info => 'ใช้เมื่อ AniSkip ไม่มีข้อมูล';

  @override
  String get skip_button_jumps => 'ปุ่มข้ามเลื่อนไป';

  @override
  String get skip_part_opening => 'เพลงเปิด';

  @override
  String get skip_part_ending => 'เพลงปิด';

  @override
  String get skip_part_recap => 'เรื่องย่อตอนก่อน';

  @override
  String get skip_starts_at => 'เริ่มที่';

  @override
  String get skip_ending_too_long => 'ไม่ได้ข้าม: เพลงปิดต้องสั้นกว่าครึ่งตอน';

  @override
  String get skip_ending_too_long_file =>
      'ไม่ได้ข้าม: เพลงปิดต้องสั้นกว่าครึ่งไฟล์';

  @override
  String get opening_skipped => 'ข้ามเพลงเปิดแล้ว';

  @override
  String get ending_skipped => 'ข้ามเพลงปิดแล้ว';

  @override
  String get recap_skipped => 'ข้ามเรื่องย่อแล้ว';

  @override
  String get fullscreen => 'เต็มจอ';

  @override
  String get fullscreen_wayland_info =>
      'บน Wayland จะไม่ใช้ตอนเปิดแอป: การสลับหน้าต่างเป็นเต็มจออาจทำให้แอปค้าง (บั๊กของ Flutter)';

  @override
  String get update_library => 'อัปเดตชั้นหนังสือ';

  @override
  String get update_category => 'อัปเดตหมวดหมู่';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · ล้มเหลว $failed',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'กำลังอัปเดตชั้นหนังสืออยู่แล้ว';

  @override
  String get next_chapter => 'ตอนถัดไป';

  @override
  String get next_5_chapters => '5 ตอนถัดไป';

  @override
  String get next_10_chapters => '10 ตอนถัดไป';

  @override
  String get next_25_chapters => '25 ตอนถัดไป';

  @override
  String get all_chapters => 'ทุกตอน';

  @override
  String get next_episode => 'ตอนถัดไป';

  @override
  String get next_5_episodes => '5 ตอนถัดไป';

  @override
  String get next_10_episodes => '10 ตอนถัดไป';

  @override
  String get next_25_episodes => '25 ตอนถัดไป';

  @override
  String get all_episodes => 'ทุกตอน';

  @override
  String get cover_saved => 'จัดเก็บภาพปกแล้ว';

  @override
  String get cover_save_failed => 'บันทึกภาพปกไม่ได้';

  @override
  String get cover_share_failed => 'แชร์ภาพปกไม่ได้';

  @override
  String get set_as_cover => 'ตั้งเป็นภาพปก';

  @override
  String get use_this_as_cover_art => 'ใช้สิ่งนี้เป็นภาพปก?';

  @override
  String get save => 'จัดเก็บ';

  @override
  String get picture_saved => 'จัดเก็บรูปแล้ว';

  @override
  String get picture_saved_to_photos => 'บันทึกภาพไปที่รูปภาพแล้ว';

  @override
  String get cover_updated => 'อัปเดตภาพปกแล้ว';

  @override
  String get cover_removed => 'ลบภาพปกแล้ว';

  @override
  String cover_too_large(String size) {
    return 'ภาพปกใหญ่กว่า 5 MB ($size MB) จึงข้ามไป';
  }

  @override
  String get all => 'ทั้งหมด';

  @override
  String tv_category_hidden(Object name) {
    return 'ซ่อน “$name” แล้ว · กด OK ค้างที่ “ทั้งหมด” เพื่อเลิกซ่อน';
  }

  @override
  String get tv_no_hidden_categories => 'ไม่มีหมวดหมู่ที่ซ่อนไว้';

  @override
  String get include_subtitles => 'รวมคำบรรยาย';

  @override
  String get blend_mode_default => 'ค่าเริ่มต้น';

  @override
  String get blend_mode_multiply => 'คูณ';

  @override
  String get blend_mode_screen => 'สกรีน';

  @override
  String get blend_mode_overlay => 'ซ้อนทับ';

  @override
  String get blend_mode_colorDodge => 'ดอดจ์สี';

  @override
  String get blend_mode_lighten => 'ทำให้สว่าง';

  @override
  String get blend_mode_colorBurn => 'เบิร์นสี';

  @override
  String get blend_mode_darken => 'ทำให้มืด';

  @override
  String get blend_mode_difference => 'ผลต่าง';

  @override
  String get blend_mode_saturation => 'ความอิ่มสี';

  @override
  String get blend_mode_softLight => 'แสงนุ่ม';

  @override
  String get blend_mode_plus => 'บวก';

  @override
  String get blend_mode_exclusion => 'เอ็กซ์คลูชัน';

  @override
  String get custom_color_filter => 'กำหนดตัวกรองสีเอง';

  @override
  String get color_filter_blend_mode => 'โหมดผสมตัวกรองสี';

  @override
  String get enable_all => 'เปิดทั้งหมด';

  @override
  String get disable_all => 'ปิดทั้งหมด';

  @override
  String get font => 'อักษร';

  @override
  String font_download_failed(String name) {
    return 'ดาวน์โหลดแบบอักษร $name ไม่ได้';
  }

  @override
  String get color => 'สี';

  @override
  String get font_size => 'ขนาดอักษร';

  @override
  String get text => 'อักษร';

  @override
  String get border => 'เส้นขอบ';

  @override
  String get background => 'พื้นหลัง';

  @override
  String get no_subtite_warning_message =>
      'ไม่มีผลกระทบเนื่องจากไม่มีคำบรรยายใด ๆ ในวีดีโอนี้';

  @override
  String get grid_size => 'ขนาดตาราง';

  @override
  String n_per_row(Object n) {
    return '$n ต่อแถว';
  }

  @override
  String get horizontal_continious => 'แนวนอนต่อเนื่อง';

  @override
  String get edit_code => 'แก้ไขโค้ด';

  @override
  String get subtitles_on_by_default => 'เปิดคำบรรยาย';

  @override
  String get subtitles_on_by_default_info =>
      'เมื่อปิด ตอนต่าง ๆ จะเริ่มโดยไม่มีคำบรรยายจนกว่าคุณจะเลือกแทร็ก';

  @override
  String get use_libass => 'คำบรรยายแบบมีสไตล์ (ASS)';

  @override
  String get use_libass_info =>
      'แสดงคำบรรยายด้วยแบบอักษร สี และตำแหน่งของไฟล์ เมื่อปิด ทั้งหมดจะเป็นข้อความธรรมดาตามสไตล์ของคุณ';

  @override
  String get override_ass_subtitles => 'ใช้สไตล์คำบรรยายของฉัน';

  @override
  String get override_ass_subtitles_info =>
      'ใช้ขนาดและสีของคุณกับคำบรรยายทุกแบบ รวมถึง ASS เมื่อปิด คำบรรยายจะใช้สไตล์เริ่มต้นของตัวเอง';

  @override
  String get torrent_stream => 'สตรีมทอเรนต์';

  @override
  String get add_torrent => 'เพิ่มทอเรนต์';

  @override
  String get enter_torrent_hint_text =>
      'ป้อน URL ของลิงก์แม่เหล็กหรือไฟล์ทอร์เรนต์';

  @override
  String get torrent_url => 'URL ทอร์เรนต์';

  @override
  String get or => 'หรือ';

  @override
  String get advanced => 'ขั้นสูง';

  @override
  String n_hour_ago(Object hour) {
    return '$hour ชั่วโมงที่แล้ว';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours ชั่วโมงที่แล้ว';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute นาทีที่แล้ว';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes นาทีที่แล้ว';
  }

  @override
  String n_day_ago(Object day) {
    return '$day วันที่แล้ว';
  }

  @override
  String get now => 'ตอนนี้';

  @override
  String get storage => 'พื้นที่จัดเก็บ';

  @override
  String get cache_cleared => 'ล้างแคชแล้ว';

  @override
  String get clear_cache => 'ล้างแคช';

  @override
  String get backup_source_accounts_info =>
      'บัญชีที่พิมพ์ไว้ในการตั้งค่าของแหล่งที่มาจะถูกบันทึกเฉพาะเมื่อข้อมูลสำรองมีรหัสผ่าน';

  @override
  String get backup_keys_and_sign_ins => 'คีย์และการลงชื่อเข้าใช้';

  @override
  String get backup_keys_and_sign_ins_info =>
      'ตัวติดตาม คุกกี้ และคีย์ของตัวแปล, AI และเสียงพูด';

  @override
  String get backup_keys_locked_note =>
      'ไฟล์ล็อกด้วยรหัสผ่าน ไม่มีใครเปิดได้หากไม่มีรหัสนั้น';

  @override
  String get backup_lock_title => 'ล็อกข้อมูลสำรองนี้';

  @override
  String get backup_lock_info =>
      'ไม่มีใครเปิดไฟล์ได้หากไม่มีรหัสผ่านนี้ แม้แต่เพื่อนำชั้นหนังสือของคุณกลับมา เก็บไว้ในที่ปลอดภัย';

  @override
  String get backup_use_saved_password => 'ใช้รหัสผ่านสำรองข้อมูลของฉัน';

  @override
  String get backup_creating => 'กำลังสร้างข้อมูลสำรอง…';

  @override
  String get backup_opening => 'กำลังเปิดข้อมูลสำรอง…';

  @override
  String get backup_locked_keys_info =>
      'ข้อมูลสำรองนี้มีคีย์และการลงชื่อเข้าใช้ ป้อนรหัสผ่านที่ใช้ล็อก';

  @override
  String get backup_damaged => 'ไฟล์สำรองนี้เสียหายหรือไม่สมบูรณ์';

  @override
  String get backup_holds => 'ข้อมูลสำรองนี้มี:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การลงชื่อเข้าใช้ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'คีย์ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'คุกกี้ของ $count เว็บไซต์',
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
      other: 'คุกกี้ของ $count เว็บไซต์',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'อุปกรณ์นี้มีข้อมูลชุดอื่นสำหรับ: $names';
  }

  @override
  String get backup_keep_device => 'ใช้ของอุปกรณ์นี้';

  @override
  String get backup_use_file => 'ใช้ของข้อมูลสำรอง';

  @override
  String get backup_came_along => 'กู้คืนแล้ว:';

  @override
  String get backup_nothing_came =>
      'ไม่มีการลงชื่อเข้าใช้หรือคีย์ที่เปลี่ยนแปลง';

  @override
  String get backup_by_hand =>
      'สิ่งที่ยังต้องทำเอง: จับคู่เพื่อซิงค์อีกครั้งถ้าคุณใช้อยู่ ดาวน์โหลดหรือนำเข้าตอนและหนังสือของคุณอีกครั้ง และตั้งค่าหน้าอ่านหนังสือ ซึ่งแต่ละอุปกรณ์เก็บการตั้งค่าของตัวเอง';

  @override
  String get backup_keys_not_saved =>
      'บันทึกคีย์หรือการลงชื่อเข้าใช้บางรายการบนอุปกรณ์นี้ไม่ได้ ป้อนอีกครั้งในการตั้งค่า';

  @override
  String get backup_password_missing =>
      'ไม่มีรหัสผ่านบนอุปกรณ์นี้ ตั้งใหม่ได้ใน “สำรองข้อมูลและซิงค์”';

  @override
  String get create => 'สร้าง';

  @override
  String get downloads_are_limited_to_wifi =>
      'การดาวน์โหลดจำกัดเฉพาะ Wi-Fi เท่านั้น';

  @override
  String get android_proxy_server =>
      'เซิร์ฟเวอร์พร็อกซี Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'รับเซิร์ฟเวอร์ซิงค์ที่นี่';

  @override
  String get undefined => 'ไม่ได้กำหนด';

  @override
  String get remove_extensions_repo => 'ลบ URL ที่เก็บ';

  @override
  String get url_cannot_be_empty => 'URL ไม่สามารถเว้นว่างได้';

  @override
  String get repo_url => 'ที่อยู่คลังส่วนเสริม';

  @override
  String get invalid_url_format => 'รูปแบบ URL ไม่ถูกต้อง';

  @override
  String get repo_url_hint => 'ดัชนีของที่เก็บ หรือที่อยู่เว็บไซต์ของที่เก็บ';

  @override
  String get invalid_repo_source => 'แหล่งที่มาไม่ถูกต้อง - ลบออก';

  @override
  String get clear_all_sources => 'ล้างแหล่งที่มาทั้งหมด';

  @override
  String get clear_all_sources_msg =>
      'ลบแหล่งที่มาทั้งหมด รวมถึงส่วนขยายที่ติดตั้งไว้';

  @override
  String get clear_all_sources_confirm =>
      'การนี้จะลบแหล่งที่มาทั้งหมด รวมถึงส่วนขยายที่ติดตั้งและที่คุณเขียนในตัวแก้ไขโค้ด และย้อนกลับไม่ได้ ดำเนินการต่อไหม';

  @override
  String get sources_cleared => 'ล้างแหล่งที่มาแล้ว!';

  @override
  String get repo_added => 'เพิ่มที่เก็บแล้ว!';

  @override
  String get repo_already_exists => 'มีที่เก็บนี้อยู่แล้ว!';

  @override
  String get add_repo => 'เพิ่มที่เก็บ?';

  @override
  String get add_repo_sources_to_add => 'รายการส่วนขยายที่จะเพิ่ม:';

  @override
  String get add_repo_warning =>
      'ส่วนขยายจากที่เก็บเหล่านี้ทำงานภายในแอป เพิ่มเฉพาะที่เก็บที่คุณไว้ใจเท่านั้น';

  @override
  String get genre_search_library => 'ค้นหาประเภทในชั้นหนังสือ';

  @override
  String get genre_search_source => 'เรียกดูในแหล่งที่มา';

  @override
  String get source_not_added => 'ยังไม่ได้ติดตั้งแหล่งที่มา';

  @override
  String get chapter_has_no_text => 'ตอนนี้ไม่มีข้อความ';

  @override
  String get load_own_subtitles => 'โหลดคำบรรยายของคุณเอง...';

  @override
  String get search_subtitles => 'ค้นหาคำบรรยายออนไลน์...';

  @override
  String get find_subtitles => 'ค้นหาคำบรรยาย';

  @override
  String get subtitle_fits => 'ตรงกับวิดีโอนี้';

  @override
  String get subtitle_hearing => 'สำหรับผู้บกพร่องทางการได้ยิน';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'บรรทัดแรก';

  @override
  String get subtitle_second_line => 'บรรทัดที่สอง';

  @override
  String get subtitle_by_itself => 'ค้นหาคำบรรยายของตอนถัดไปให้เอง';

  @override
  String get subtitle_word_timeout => 'ไม่ตอบ';

  @override
  String get subtitle_word_limit => 'เกินขีดจำกัด';

  @override
  String get subtitle_word_refused => 'ถูกปฏิเสธ';

  @override
  String get subtitle_word_unreachable => 'ออฟไลน์';

  @override
  String get subtitle_word_key => 'คีย์ถูกปฏิเสธ';

  @override
  String get subtitle_switch_off => 'ปิดใช้';

  @override
  String get subtitle_switch_on => 'เปิดใช้';

  @override
  String get subtitle_add_key => 'เพิ่มคีย์';

  @override
  String get subtitle_change_key => 'เปลี่ยนคีย์';

  @override
  String get subtitle_keys => 'คีย์ของแหล่งคำบรรยาย';

  @override
  String get subtitle_key_added => 'เพิ่มแล้ว';

  @override
  String get subtitle_key_missing => 'ยังไม่ได้เพิ่ม';

  @override
  String get subtitle_key_unchecked => 'บันทึกแล้ว แต่ยังตรวจสอบไม่ได้ตอนนี้';

  @override
  String get subtitle_key => 'คีย์';

  @override
  String get subtitle_second_delay => 'หน่วงเวลาบรรทัดที่สอง';

  @override
  String get learning_line_back => 'บรรทัดก่อนหน้า';

  @override
  String get learning_line_again => 'อีกครั้ง';

  @override
  String get learning_line_next => 'บรรทัดถัดไป';

  @override
  String get learning_hold_to_see => 'กดค้างเพื่อดูบรรทัด';

  @override
  String get learning_all_lines => 'ทุกบรรทัด';

  @override
  String get learning_search_lines => 'ค้นหาในบรรทัด';

  @override
  String get learning_timing => 'จังหวะเวลา';

  @override
  String get learning_tap_heard => 'แตะบรรทัดที่คุณได้ยิน';

  @override
  String get learning_tap_heard_info =>
      'วิดีโอเล่นต่อไป คำบรรยายจะเลื่อนให้บรรทัดนี้ขึ้นตอนนี้';

  @override
  String learning_later(String seconds) {
    return 'ตอนนี้ช้ากว่าในไฟล์ $seconds วิ';
  }

  @override
  String learning_earlier(String seconds) {
    return 'ตอนนี้เร็วกว่าในไฟล์ $seconds วิ';
  }

  @override
  String get learning_lines_so_far =>
      'คำบรรยายนี้อยู่ในไฟล์วิดีโอ บรรทัดจึงแสดงเมื่อเล่นถึง';

  @override
  String get learning_lines_pictures =>
      'คำบรรยายนี้เป็นรูปภาพ จึงแสดงเป็นรายการไม่ได้';

  @override
  String get learning_lines_none => 'ไม่ได้เปิดคำบรรยาย';

  @override
  String get learning_no_words => 'ไม่พบคำตรงนั้น';

  @override
  String get learning_read_failed => 'อ่านรูปภาพไม่ได้';

  @override
  String extension_notes(Object notes) {
    return 'หมายเหตุ: $notes';
  }

  @override
  String get unsupported_repo => 'ที่เก็บนี้ไม่ใช่ดัชนีส่วนขยายที่รองรับ';

  @override
  String get adding_repo => 'กำลังเพิ่มที่เก็บ...';

  @override
  String get repo_unreachable =>
      'เข้าถึงที่เก็บไม่ได้ ตรวจสอบการเชื่อมต่อของคุณ';

  @override
  String get end_of_chapter => 'จบตอน';

  @override
  String get chapter_completed => 'อ่านจบตอนแล้ว';

  @override
  String get continue_to_next_chapter => 'เลื่อนต่อไปเพื่ออ่านตอนถัดไป';

  @override
  String get no_next_chapter => 'ไม่มีตอนถัดไป';

  @override
  String get nothing_to_resume => 'ยังไม่มีอะไรให้ทำต่อ';

  @override
  String get you_have_finished_reading => 'คุณอ่านจบแล้ว';

  @override
  String get return_to_the_list_of_chapters => 'กลับไปที่รายการตอน';

  @override
  String get read_next => 'อ่านต่อ';

  @override
  String get watch_next => 'ดูต่อ';

  @override
  String count_left(int count) {
    return 'เหลือ $count';
  }

  @override
  String percent_left(int percent) {
    return 'เหลือ $percent%';
  }

  @override
  String n_downloaded(int count) {
    return 'ดาวน์โหลดแล้ว $count';
  }

  @override
  String n_unread(int count) {
    return 'ยังไม่อ่าน $count';
  }

  @override
  String n_unwatched(int count) {
    return 'ยังไม่ได้ดู $count';
  }

  @override
  String get hwdec => 'ตัวถอดรหัสฮาร์ดแวร์';

  @override
  String get enable_hardware_accel => 'การเร่งฮาร์ดแวร์';

  @override
  String get enable_hardware_accel_info =>
      'ลองสลับถ้าวิดีโอกระตุก ภาพผิดปกติ หรือแอปเด้ง';

  @override
  String get track_library_navigate => 'แสดงในชั้นหนังสือ';

  @override
  String get track_library_add_confirm =>
      'เพิ่มเรื่องนี้ไปยังชั้นหนังสือของคุณไหม';

  @override
  String get tracker_not_signed_in =>
      'ยังไม่ได้ลงชื่อเข้าใช้ ลงชื่อได้ที่ การตั้งค่า > การติดตาม';

  @override
  String tracker_linked(String tracker) {
    return 'เชื่อมกับ $tracker แล้ว';
  }

  @override
  String mark_range_as_read(String range) {
    return 'ทำเครื่องหมาย $range ว่าอ่านแล้ว';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'ทำเครื่องหมาย $range ว่าดูแล้ว';
  }

  @override
  String get tracker_unlink => 'ยกเลิกการเชื่อม';

  @override
  String get tracker_not_on_list => 'ไม่อยู่ในรายการของคุณ';

  @override
  String get tracker_checking => 'กำลังตรวจรายการของคุณ…';

  @override
  String get tracker_check_failed => 'ตรวจรายการของคุณไม่ได้';

  @override
  String tracker_add_as(String tracker) {
    return 'เพิ่มใน $tracker เป็น';
  }

  @override
  String tracker_at_episode(int number) {
    return 'คุณอยู่ที่ตอนที่ $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'คุณอยู่ที่ตอนที่ $number';
  }

  @override
  String get tracker_is_this_it => 'ใช่เรื่องนี้ไหม';

  @override
  String get tracker_link_it => 'ใช่ เชื่อมเลย';

  @override
  String get tracker_search_another => 'ค้นหาเรื่องอื่น';

  @override
  String get tracker_finished => 'จบแล้ว';

  @override
  String get format_ona => 'ซีรีส์ทางเว็บ';

  @override
  String get format_movie => 'ภาพยนตร์';

  @override
  String get format_tv => 'ซีรีส์ทีวี';

  @override
  String get format_special => 'ตอนพิเศษ';

  @override
  String get format_music => 'มิวสิกวิดีโอ';

  @override
  String get format_one_shot => 'ตอนเดียวจบ';

  @override
  String get format_light_novel => 'ไลต์โนเวล';

  @override
  String get tracker_airing => 'กำลังออกอากาศ';

  @override
  String get tracker_not_out => 'ยังไม่ออก';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired จาก $count ตอน';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'เปิดใน $tracker';
  }

  @override
  String get tracker_stop_info => 'รายการของคุณบนเว็บไซต์ยังคงเดิม';

  @override
  String get tracker_remove_from_list => 'นำออกจากรายการของฉัน';

  @override
  String get tracker_remove_info => 'ลบสถานะ คะแนน และวันที่บนเว็บนั้น';

  @override
  String tracker_removed(String tracker) {
    return 'นำออกจากรายการ $tracker ของคุณแล้ว';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'นำออกจากรายการ $tracker ของคุณไม่ได้';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'หยุดติดตามใน $tracker แล้ว';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'ใน $tracker ซีซัน $number เป็นอีกรายการหนึ่ง';
  }

  @override
  String get tracker_link => 'เชื่อม';

  @override
  String tracker_link_season(int number) {
    return 'เชื่อมซีซัน $number';
  }

  @override
  String get tracker_link_all => 'ใช่ เชื่อมทั้งหมด';

  @override
  String get tracker_link_all_seasons => 'เชื่อมทุกซีซัน';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'ซีซันใน $tracker ไม่ตรงกับตอนที่มีที่นี่';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'โหลดซีซันใน $tracker ไม่ได้';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries รายการ, $episodes ตอน';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return 'ตอน $here ของคุณคือตอนที่ $number ของ $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'ตอน $here ของคุณคือตอนที่ $number';
  }

  @override
  String tracker_mark_before(int count) {
    return 'ทำเครื่องหมาย $count รายการก่อนหน้าว่าดูจบ';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'ที่นี่คุณดูถึง $number แล้ว';
  }

  @override
  String tracker_other_seasons(int count) {
    return 'ซีซันอื่น $count ซีซัน';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first ถึง $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'เริ่มที่ตอนที่ $number';
  }

  @override
  String get tracker_begins_title => 'เริ่มที่ตอน';

  @override
  String tracker_later_seasons(int count) {
    return '$count ซีซันถัดไป';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '$count ซีซันก่อนหน้า';
  }

  @override
  String get tracker_tab_series_movies => 'ซีรีส์และภาพยนตร์';

  @override
  String get track_library_switch => 'สลับไปยังตัวติดตามอื่น';

  @override
  String get go_back => 'ย้อนกลับ';

  @override
  String get enable_discord_rpc => 'เปิดใช้งาน Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'ซ่อน Discord RPC ในโหมดไม่ระบุตัวตน';

  @override
  String get rpc_show_reading_watching_progress =>
      'แสดงตอนปัจจุบันใน Discord (ต้องรีสตาร์ท)';

  @override
  String get rpc_show_title => 'แสดงชื่อปัจจุบันใน Discord';

  @override
  String get rpc_show_cover_image => 'แสดงภาพปกปัจจุบันใน Discord';

  @override
  String get enable_mpv => 'เปิดใช้งาน mpv shaders / scripts';

  @override
  String get custom_buttons_need_mpv =>
      'ปุ่มกำหนดเองทำงานเฉพาะเมื่อเปิดตัวเลือกนี้ แตะเพื่อเปิดขั้นสูง';

  @override
  String get mpv_info => 'รองรับสคริปต์ .js ใน mpv/scripts/';

  @override
  String get mpv_redownload => 'กู้คืนไฟล์ mpv';

  @override
  String get mpv_redownload_info => 'แทนที่ไฟล์กำหนดค่าเดิมด้วยไฟล์ใหม่';

  @override
  String get mpv_download => 'mpv ต้องมีไฟล์การตั้งค่า เพิ่มตอนนี้ไหม';

  @override
  String get mpv_reset_message =>
      'การนี้จะแทนที่ mpv.conf, input.conf, เชเดอร์ และสคริปต์ด้วยไฟล์ที่มากับแอป การแก้ไขของคุณจะหายไป';

  @override
  String get mpv_config_ready => 'ไฟล์กำหนดค่า MPV พร้อมแล้ว';

  @override
  String get mpv_config_folder_failed =>
      'เปิดโฟลเดอร์ mpv ไม่ได้ ตรวจสอบว่าแอปใช้พื้นที่เก็บข้อมูลได้';

  @override
  String get custom_buttons => 'ปุ่มกำหนดเอง';

  @override
  String get custom_buttons_info =>
      'รันโค้ด Lua ด้วยปุ่มกำหนดเอง เพิ่มเฉพาะโค้ดที่คุณไว้ใจ';

  @override
  String get custom_buttons_edit => 'แก้ไขปุ่มกำหนดเอง';

  @override
  String get custom_buttons_add => 'เพิ่มปุ่มกำหนดเอง';

  @override
  String get custom_buttons_added => 'เพิ่มปุ่มกำหนดเองแล้ว!';

  @override
  String get custom_buttons_delete => 'ลบปุ่มกำหนดเอง';

  @override
  String get custom_buttons_text => 'ข้อความปุ่ม';

  @override
  String get custom_buttons_text_req => 'ต้องระบุข้อความปุ่ม';

  @override
  String get custom_buttons_js_code => 'โค้ด Lua';

  @override
  String get custom_buttons_js_code_req => 'ต้องมีโค้ด Lua';

  @override
  String get custom_buttons_js_code_long => 'โค้ด Lua (เมื่อกดค้าง)';

  @override
  String get custom_buttons_startup => 'โค้ด Lua (เมื่อเริ่มต้น)';

  @override
  String get custom_buttons_add_warning =>
      'ปุ่มนี้รันโค้ด Lua ด้านล่างในตัวเล่นวิดีโอ ซึ่งเข้าถึงไฟล์และรันโปรแกรมได้ เพิ่มเฉพาะเมื่อคุณไว้ใจที่มาของลิงก์นี้';

  @override
  String get enable_gpu_next => 'เปิดใช้งาน gpu-next (Android เท่านั้น)';

  @override
  String get enable_gpu_next_info => 'เอ็นจิ้นการแสดงผลวิดีโอใหม่';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'ไม่มี';

  @override
  String get use_yuv420p => 'ใช้รูปแบบพิกเซล YUV420P';

  @override
  String get use_yuv420p_info =>
      'อาจแก้ไขหน้าจอดำในบางตัวแปลงสัญญาณวิดีโอ ยังสามารถปรับปรุงประสิทธิภาพได้โดยเสียคุณภาพ';

  @override
  String get audio_preferred_languages => 'ภาษาที่ต้องการ';

  @override
  String get audio_languages_help =>
      'วิดีโอที่มีแทร็กเสียงหลายรายการจะเริ่มด้วยภาษาแรกในรายการนี้ที่มี';

  @override
  String get enable_audio_pitch_correction =>
      'เปิดใช้งานการแก้ระดับเสียงสูงต่ำ';

  @override
  String get enable_audio_pitch_correction_info =>
      'ป้องกันไม่ให้เสียงกลายเป็นเสียงสูงที่ความเร็วเร็วขึ้นและเสียงต่ำที่ความเร็วช้าลง';

  @override
  String get audio_channels => 'ช่องเสียง';

  @override
  String get audio_channels_auto => 'อัตโนมัติ';

  @override
  String get audio_channels_auto_safe => 'อัตโนมัติ (ปลอดภัย)';

  @override
  String get audio_channels_mono => 'โมโน';

  @override
  String get audio_channels_stereo => 'สเตอริโอ';

  @override
  String get audio_channels_reverse_stereo => 'สเตอริโอสลับข้าง';

  @override
  String get volume_boost_cap => 'ขีดจำกัดการเพิ่มระดับเสียง';

  @override
  String get subtitle_delay => 'ความล่าช้า';

  @override
  String get subtitle_timing => 'เวลาของคำบรรยาย';

  @override
  String get timing => 'เวลา';

  @override
  String get audio_delay => 'ดีเลย์เสียง';

  @override
  String get audio_delay_subtitle =>
      'เล่นเสียงช้ากว่าภาพ (ค่าบวก) หรือเร็วกว่าภาพ (ค่าลบ) ค่านี้จะคงไว้ข้ามจากตอนหนึ่งไปอีกตอน';

  @override
  String get subtitle_speed => 'ความเร็ว';

  @override
  String get tracks => 'แทร็ก';

  @override
  String get playback_speed => 'ความเร็วในการเล่น';

  @override
  String get shaders => 'เชเดอร์';

  @override
  String get stats_toggle => 'เปิด/ปิดสถิติ';

  @override
  String stats_page(int page) {
    return 'สถิติ หน้า $page';
  }

  @override
  String get clear_shaders => 'ล้างเชเดอร์';

  @override
  String get video_fit => 'พอดีหน้าจอ';

  @override
  String get calendar_info =>
      'วันที่มาจากแหล่งที่มา, Bangumi หรือ AniList หากไม่มี วันที่จะประมาณจากการออกก่อนหน้า';

  @override
  String in_n_day(Object days) {
    return 'ใน $days วัน';
  }

  @override
  String in_n_days(Object days) {
    return 'ใน $days วัน';
  }

  @override
  String get clear_library => 'ล้างชั้นหนังสือ';

  @override
  String get clear_library_desc =>
      'เลือกล้างรายการมังงะ, อนิเมะ และ/หรือ นิยายทั้งหมด';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name โดย $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'คอลเลกชัน Trakt อย่างเป็นทางการ: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'คอลเลกชัน Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'ซีซันของ $title';
  }

  @override
  String get watch_order_select_source => 'แหล่งลำดับ';

  @override
  String get watch_order_incomplete => 'บางเรื่องอาจขาดหายไป';

  @override
  String watch_order_season(int number) {
    return 'ซีซัน $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'ตอนที่ $number';
  }

  @override
  String get local_folder_structure => 'โครงสร้างของโฟลเดอร์ในเครื่อง';

  @override
  String get local_folder => 'โฟลเดอร์ในเครื่อง';

  @override
  String get add_local_folder => 'เพิ่มโฟลเดอร์ในเครื่อง';

  @override
  String get rescan_local_folder => 'สแกนโฟลเดอร์ในเครื่องทั้งหมดอีกครั้งทันที';

  @override
  String get clear_local_library => 'ล้างชั้นหนังสือในเครื่อง';

  @override
  String get clear_local_library_desc =>
      'ลบโฟลเดอร์และไฟล์เก็บถาวรในเครื่องออกจากชั้นหนังสือ';

  @override
  String get clear_local_library_msg =>
      'การดำเนินการนี้จะลบรายการในเครื่องออกจากชั้นหนังสือ เรื่องจากโฟลเดอร์จะยังเก็บความคืบหน้าการอ่านไว้ และการสแกนครั้งต่อไปจะไม่เพิ่มกลับมา เรื่องที่นำเข้าจะถูกลบพร้อมสำเนาไฟล์ที่แอปเก็บไว้ ส่วนไฟล์ในโฟลเดอร์ของคุณจะยังอยู่';

  @override
  String get custom => 'กำหนดเอง';

  @override
  String failed_to_create_cbz(Object error) {
    return 'สร้าง CBZ ล้มเหลว: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'เกิดข้อผิดพลาดในการอ่านภาพหน้าปก: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'เกิดข้อผิดพลาดในการอ่านข้อมูลเมตา: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'เกิดข้อผิดพลาดในการอ่านหน้าปกตอน: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'เกิดข้อผิดพลาดในการอ่านหน้าปกไฟล์เก็บถาวร: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'เกิดข้อผิดพลาดในการรับชั้นหนังสือในเครื่อง: $error';
  }

  @override
  String get export_metadata => 'ส่งออกข้อมูลเมตา';

  @override
  String get exported => 'ส่งออกแล้ว';

  @override
  String failed_to_export_metadata(Object error) {
    return 'ส่งออกข้อมูลเมตาล้มเหลว: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'ไม่สามารถเริ่มเซิร์ฟเวอร์แก้ปัญหา Cloudflare ได้';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare กำลังตรวจสอบ เพิ่ม URL สำหรับเลี่ยงได้ที่ การตั้งค่า > แหล่งที่มา';

  @override
  String tracker_token_expired(Object tracker) {
    return 'โทเค็น $tracker หมดอายุ';
  }

  @override
  String get video_list_empty => 'รายการวิดีโอว่างเปล่า';

  @override
  String get video_ended_early => 'วิดีโอจบก่อนเวลา';

  @override
  String get show_controls => 'แสดงปุ่มควบคุม';

  @override
  String get hide_controls => 'ซ่อนปุ่มควบคุม';

  @override
  String could_not_launch_url(Object url) {
    return 'ไม่สามารถเปิด $url ได้';
  }

  @override
  String get text_align => 'การจัดแนวข้อความ';

  @override
  String get text_align_left => 'ชิดซ้าย';

  @override
  String get text_align_center => 'กึ่งกลาง';

  @override
  String get text_align_right => 'ชิดขวา';

  @override
  String get text_align_justify => 'เต็มแนว';

  @override
  String get line_height => 'ความสูงบรรทัด';

  @override
  String get show_scroll_percentage => 'แสดงเปอร์เซ็นต์การเลื่อน';

  @override
  String get remove_extra_paragraph_spacing => 'ลบช่องว่างพิเศษระหว่างย่อหน้า';

  @override
  String select_label_color(Object label) {
    return 'เลือกสี $label';
  }

  @override
  String get default_user_agent => 'ตัวแทนผู้ใช้เริ่มต้น';

  @override
  String get forceLandscapeMode => 'บังคับโหมดแนวนอน';

  @override
  String get remember_player_volume => 'จำระดับเสียง';

  @override
  String get picture_in_picture => 'ภาพซ้อนภาพ';

  @override
  String get pip_on_leave => 'ภาพซ้อนภาพเมื่อออกจากแอป';

  @override
  String get pip_on_leave_info =>
      'เมื่อไปที่หน้าจอโฮม วิดีโอจะเล่นต่อในหน้าต่างเล็ก';

  @override
  String get keep_audio_in_background => 'เล่นเสียงต่อในเบื้องหลัง';

  @override
  String get keep_audio_in_background_info =>
      'เมื่อล็อกโทรศัพท์หรือออกจากแอปโดยไม่ใช้ภาพซ้อนภาพ เสียงจะเล่นต่อและควบคุมได้จากหน้าจอล็อก เมื่อปิด วิดีโอจะหยุดรอจนคุณกลับมา';

  @override
  String get remember_player_volume_subtitle =>
      'เริ่มแต่ละตอนที่ระดับเสียงเดียวกับตอนก่อนหน้าที่ใช้ล่าสุด';

  @override
  String get remember_player_brightness => 'จำความสว่าง';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'ผู้ให้บริการ DNS';

  @override
  String get tracked => 'ติดตามแล้ว';

  @override
  String get auth_unlock_msg => 'ยืนยันตัวตนเพื่อปลดล็อก Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi ถูกล็อก';

  @override
  String get authenticating => 'กำลังยืนยันตัวตน...';

  @override
  String get lock => 'ล็อก';

  @override
  String get unlock => 'ปลดล็อก';

  @override
  String get reader_locked_hint =>
      'หน้าจอล็อกอยู่ แตะค้างไว้ แล้วแตะรูปแม่กุญแจเพื่อปลดล็อก';

  @override
  String get security => 'ความปลอดภัย';

  @override
  String get auth_to_change_security_setting =>
      'ยืนยันตัวตนเพื่อเปลี่ยนการตั้งค่าความปลอดภัย';

  @override
  String get auth_locked_out =>
      'ลองมากเกินไป รอสักครู่ หรือปลดล็อกอุปกรณ์ด้วยรหัสก่อน';

  @override
  String get auth_failed => 'ยืนยันตัวคุณไม่ได้ ลองอีกครั้ง';

  @override
  String get app_lock => 'ล็อกแอป';

  @override
  String get app_lock_delay => 'ล็อกหลังจาก';

  @override
  String get app_lock_delay_immediately => 'เมื่อออกจากแอป';

  @override
  String app_lock_delay_minutes(int n) {
    return 'ไม่อยู่ $n นาที';
  }

  @override
  String get app_lock_delay_launch_only => 'เฉพาะตอนเปิดแอป';

  @override
  String get secure_screen => 'หน้าจอปลอดภัย';

  @override
  String get secure_screen_subtitle => 'ซ่อนแอปในตัวสลับแอป';

  @override
  String get secure_screen_subtitle_android =>
      'ซ่อนแอปในตัวสลับแอป ภาพหน้าจอ และการบันทึกหน้าจอ';

  @override
  String get secure_screen_never => 'ไม่เลย';

  @override
  String get secure_screen_incognito => 'ในโหมดไม่ระบุตัวตน';

  @override
  String get secure_screen_always => 'เสมอ';

  @override
  String get background_work => 'งานเบื้องหลัง';

  @override
  String get background_work_in_progress => 'กำลังดำเนินการ…';

  @override
  String get background_downloading => 'กำลังดาวน์โหลด';

  @override
  String get background_updating_library => 'กำลังอัปเดตชั้นหนังสือ';

  @override
  String get background_restoring => 'กำลังกู้คืนข้อมูลสำรอง';

  @override
  String get background_syncing => 'กำลังซิงค์';

  @override
  String get background_casting => 'กำลังแคสต์ไปยังทีวี';

  @override
  String get background_cancel_downloads => 'ยกเลิกการดาวน์โหลด';

  @override
  String get background_stop_update => 'หยุดการอัปเดต';

  @override
  String get hide_notification_content => 'ซ่อนเนื้อหาการแจ้งเตือน';

  @override
  String get hide_notification_content_subtitle =>
      'การแจ้งเตือนจะบอกว่าแอปกำลังทำอะไรอยู่ โดยไม่ระบุชื่อเรื่องหรือตอน';

  @override
  String get require_biometric_or_device_credential =>
      'ต้องใช้การยืนยันตัวตนแบบไบโอเมตริกหรือข้อมูลประจำตัวอุปกรณ์เพื่อเปิดแอป';

  @override
  String get biometric_or_device_credential_not_available =>
      'ไม่มีการยืนยันตัวตนแบบไบโอเมตริกในอุปกรณ์นี้';

  @override
  String get app_lock_description =>
      'ขอให้ปลดล็อกเมื่อเปิดแอป และเมื่อกลับมาหลังผ่านเวลาที่คุณตั้งไว้';

  @override
  String get keep_screen_on => 'เปิดหน้าจอไว้';

  @override
  String get webtoon_side_padding => 'ช่องว่างด้านข้างของ Webtoon';

  @override
  String get show_page_gaps => 'แสดงช่องว่างระหว่างหน้า';

  @override
  String get invert_colors => 'กลับสี';

  @override
  String get grayscale => 'โทนสีเทา';

  @override
  String get brightness => 'ความสว่าง';

  @override
  String get video_filters => 'ตัวกรองวิดีโอ';

  @override
  String get video_filter_contrast => 'คอนทราสต์';

  @override
  String get video_filter_saturation => 'ความอิ่มสี';

  @override
  String get video_filter_gamma => 'แกมมา';

  @override
  String get video_filter_hue => 'เฉดสี';

  @override
  String get volume => 'ระดับเสียง';

  @override
  String get contrast => 'คอนทราสต์';

  @override
  String get saturation => 'ความอิ่มสี';

  @override
  String get navigation_layout => 'เลย์เอาต์การนำทาง';

  @override
  String get nav_layout_default => 'ค่าเริ่มต้น';

  @override
  String get nav_layout_l_shaped => 'รูป L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'ขอบ';

  @override
  String get nav_layout_right_and_left => 'ขวาและซ้าย';

  @override
  String get nav_layout_disabled => 'ปิดใช้งาน';

  @override
  String get color_enhancements => 'การปรับปรุงสี';

  @override
  String get total => 'รวม';

  @override
  String get mean_per_title => 'ค่าเฉลี่ยต่อชื่อเรื่อง';

  @override
  String get completion_rate => 'อัตราการเสร็จสิ้น';

  @override
  String get watching_time => 'เวลาการดู';

  @override
  String get reading_time => 'เวลาการอ่าน';

  @override
  String duration_days(int count) {
    return '$count วัน';
  }

  @override
  String duration_hours(int count) {
    return '$count ชม.';
  }

  @override
  String duration_minutes(int count) {
    return '$count นาที';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes นาที $seconds วิ';
  }

  @override
  String get read_percentage => 'เปอร์เซ็นต์การอ่าน';

  @override
  String get watched_percentage => 'เปอร์เซ็นต์การดู';

  @override
  String get entries => 'เรื่อง';

  @override
  String get android_proxy_server_mihon => 'พร็อกซีเซิร์ฟเวอร์ Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'ดาวน์โหลดและตั้งค่าพร็อกซีเซิร์ฟเวอร์ที่จำเป็นสำหรับใช้ส่วนขยาย Mihon';

  @override
  String get mihon_proxy_server => 'พร็อกซีเซิร์ฟเวอร์ Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'ดาวน์โหลดชุดพร็อกซีเซิร์ฟเวอร์ก่อนใช้ส่วนขยาย Mihon ชุดนี้มี JRE และไฟล์ JAR ของเซิร์ฟเวอร์ส่วนขยาย';

  @override
  String get checking_files => 'กำลังตรวจสอบไฟล์';

  @override
  String get files_installed => 'ติดตั้งไฟล์แล้ว';

  @override
  String get files_missing => 'ไฟล์หายไป';

  @override
  String get update_files => 'อัปเดตไฟล์';

  @override
  String get up_to_date => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get detect_files_in_selected_folder => 'ตรวจหาไฟล์ในโฟลเดอร์ที่เลือก';

  @override
  String get preparing_download => 'กำลังเตรียมดาวน์โหลด...';

  @override
  String get install_location => 'ตำแหน่งติดตั้ง';

  @override
  String get jre_executable => 'ไฟล์เรียกทำงาน JRE';

  @override
  String get extension_server_jar => 'ไฟล์ JAR ของเซิร์ฟเวอร์ส่วนขยาย';

  @override
  String get installed_version => 'เวอร์ชันที่ติดตั้ง';

  @override
  String get latest_version => 'เวอร์ชันล่าสุด';

  @override
  String get set_proxy_address => 'ตั้งที่อยู่พร็อกซี';

  @override
  String get no_newer_proxy_server_release_available =>
      'ไม่มีพร็อกซีเซิร์ฟเวอร์รุ่นใหม่กว่านี้';

  @override
  String get could_not_check_proxy_server_updates =>
      'ตรวจหาการอัปเดตพร็อกซีเซิร์ฟเวอร์ไม่ได้';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'ชุดไฟล์ที่ดาวน์โหลดมาไม่มีไฟล์ที่ต้องการ';

  @override
  String get extension_server_files_ready => 'ไฟล์เซิร์ฟเวอร์ส่วนขยายพร้อมแล้ว';

  @override
  String get select_extension_server_folder =>
      'เลือกโฟลเดอร์เซิร์ฟเวอร์ส่วนขยาย';

  @override
  String get selected_folder_does_not_exist => 'ไม่มีโฟลเดอร์ที่เลือกอยู่';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'ไม่พบไฟล์เซิร์ฟเวอร์ส่วนขยายในโฟลเดอร์ที่เลือก';

  @override
  String get extension_server_files_linked =>
      'เชื่อมโยงไฟล์เซิร์ฟเวอร์ส่วนขยายแล้ว';

  @override
  String get extension_server_action_failed =>
      'ทำไม่สำเร็จ ตรวจสอบการเชื่อมต่อและว่าโฟลเดอร์เขียนได้ แล้วลองอีกครั้ง';

  @override
  String get proxy_server_ip_hint =>
      'IP ของเซิร์ฟเวอร์ (เช่น 10.0.0.5 หรือ https://example.com)';

  @override
  String get not_configured => 'ยังไม่ได้ตั้งค่า';

  @override
  String get stop => 'หยุด';

  @override
  String get webview => 'มุมมองเว็บ';

  @override
  String get website => 'เว็บไซต์';

  @override
  String get sort_and_display => 'การเรียงและการแสดงผล';

  @override
  String get groups => 'กลุ่ม';

  @override
  String go_to_number(String number) {
    return 'ไปที่ $number';
  }

  @override
  String get go_to_chapter => 'ไปที่ตอน';

  @override
  String get go_to_episode => 'ไปที่ตอน';

  @override
  String get number_word => 'หมายเลข';

  @override
  String get go => 'ไป';

  @override
  String get not_installed => 'ยังไม่ได้ติดตั้ง';

  @override
  String get read_more => 'เพิ่มเติม';

  @override
  String get read_less => 'ย่อ';

  @override
  String get tts => 'ข้อความเป็นเสียง';

  @override
  String get tts_speed => 'ความเร็ว';

  @override
  String get tts_pitch => 'ระดับเสียงสูงต่ำ';

  @override
  String get tts_read_on => 'อ่านต่อในตอนถัดไป';

  @override
  String get tts_language => 'ภาษา';

  @override
  String get tts_stop => 'หยุด';

  @override
  String get tts_play => 'เล่น';

  @override
  String get tts_pause => 'หยุดชั่วคราว';

  @override
  String get tts_previous => 'ประโยคก่อนหน้า';

  @override
  String get tts_next => 'ประโยคถัดไป';

  @override
  String tts_error(String message) {
    return 'อ่านออกเสียงไม่สำเร็จ: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'ดาวน์โหลดพจนานุกรมสำหรับความหมายของคำ ($size)';
  }

  @override
  String get story_so_far => 'เรื่องราวที่ผ่านมา';

  @override
  String get bar_story => 'เรื่องราว';

  @override
  String get story_who => 'นี่คือใคร';

  @override
  String story_up_to_chapter(String chapter) {
    return 'ถึงตอนที่ $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'ปรากฏครั้งแรกในตอนที่ $chapter';
  }

  @override
  String get story_up_to_page => 'ถึงหน้านี้';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'อ่านล่าสุดเมื่อ $weeks สัปดาห์ก่อน',
      one: 'อ่านล่าสุดเมื่อ 1 สัปดาห์ก่อน',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'ทุกตำแหน่ง';

  @override
  String get story_ask_more => 'ถามต่อ';

  @override
  String get story_longer => 'ยาวขึ้น';

  @override
  String get story_nothing => 'ไม่มีข้อความให้อ้างอิงจนถึงหน้านี้';

  @override
  String story_sent(String service) {
    return '$service จะได้รับบางส่วนของหนังสือจนถึงหน้านี้ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ';
  }

  @override
  String get story_sent_free =>
      'Google อาจใช้สิ่งที่ส่งด้วยคีย์ฟรีเพื่อปรับปรุงผลิตภัณฑ์';

  @override
  String get tts_dialogue_voice => 'เสียงบทสนทนา';

  @override
  String get tts_dialogue_voice_info =>
      'อีกเสียงหนึ่งสำหรับข้อความในเครื่องหมายคำพูด';

  @override
  String get tts_dialogue_voice_off => 'อ่านทั้งหมดด้วยเสียงเดียว';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'ย่อหน้า $current จาก $total';
  }

  @override
  String get tts_default => 'ค่าเริ่มต้น';

  @override
  String get tts_azure => 'เสียงของ Azure';

  @override
  String get tts_azure_about =>
      'เสียงเป็นธรรมชาติ เช่น Ava, Andrew, 晓晓 และ 云希 ด้วยคีย์ฟรีของคุณเอง';

  @override
  String get tts_azure_key => 'คีย์ Speech';

  @override
  String get tts_azure_region => 'ภูมิภาค';

  @override
  String get tts_azure_check => 'ตรวจสอบ';

  @override
  String tts_azure_ok(int count) {
    return 'คีย์ใช้ได้: มี $count เสียงให้ใช้';
  }

  @override
  String tts_azure_usage(String used) {
    return 'เดือนนี้: ใช้ $used จากอักขระฟรี 500,000 ตัว';
  }

  @override
  String get tts_azure_help =>
      'สร้างทรัพยากร Speech ในพอร์ทัล Azure แพ็กเกจฟรี F0 ใช้ได้ 500,000 อักขระต่อเดือน';

  @override
  String tts_azure_fallback(String message) {
    return 'ใช้เสียงของ Azure ไม่ได้ จึงให้เสียงของระบบอ่านต่อ: $message';
  }

  @override
  String get azure_fail_key => 'Azure Speech ปฏิเสธคีย์ ตรวจสอบคีย์และภูมิภาค';

  @override
  String get azure_fail_refused =>
      'Azure Speech ปฏิเสธคำขอ: สาเหตุอยู่ที่คีย์ ภูมิภาค หรืออักขระฟรีของเดือนนี้';

  @override
  String get azure_fail_limit =>
      'ถึงโควตาหรือขีดจำกัดอัตราการใช้งานของ Azure Speech แล้ว';

  @override
  String get azure_fail_voice =>
      'Azure Speech ไม่รับคำขอ ตรวจสอบว่ามีเสียงนี้ในภูมิภาคนี้';

  @override
  String get azure_fail_timeout => 'Azure Speech หมดเวลา';

  @override
  String get azure_fail_network =>
      'เข้าถึง Azure Speech ไม่ได้ ตรวจสอบการเชื่อมต่อและภูมิภาค';

  @override
  String azure_fail_other(String reason) {
    return 'Azure Speech ล้มเหลว: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech ส่งรายการที่อ่านไม่ได้มา';

  @override
  String get azure_fail_no_audio => 'Azure Speech ไม่ได้ส่งเสียงมา';

  @override
  String get azure_fail_key_removed => 'คีย์ Azure Speech ถูกนำออกแล้ว';

  @override
  String get tts_fail_refused => 'ระบบไม่รับข้อความนี้';

  @override
  String get tts_fail_no_voice => 'ไม่มีเสียงติดตั้งอยู่ในอุปกรณ์นี้';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'เก็บไฟล์เสียงไม่ได้: $reason';
  }

  @override
  String get tts_fail_read_audio => 'อ่านไฟล์เสียงไม่ได้';

  @override
  String tts_fail_play_audio(String reason) {
    return 'เล่นเสียงไม่ได้: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'ไม่พบรูปภาพในโฟลเดอร์: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'ไม่พบรูปภาพในไฟล์เก็บถาวร: $path';
  }

  @override
  String get book_not_a_book => 'ไม่ใช่ไฟล์หนังสือ';

  @override
  String get book_no_package => 'ไม่มีเอกสารแพ็กเกจ';

  @override
  String book_part_unreadable(String part) {
    return 'อ่าน $part ไม่ได้';
  }

  @override
  String image_not_loaded(String name) {
    return 'โหลดรูปภาพไม่ได้: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'ห้ามซูมออกในแบบแถบยาว';

  @override
  String get webtoon_double_tap_zoom_enabled => 'แตะสองครั้งเพื่อซูมเว็บตูน';

  @override
  String get navigate_to_pan => 'เลื่อนดูหน้าที่ซูมก่อนพลิกหน้า';

  @override
  String get navigate_to_pan_subtitle =>
      'การพลิกหน้าจะเลื่อนไปตามหน้าที่ซูมก่อน';

  @override
  String get split_wide_pages => 'แบ่งหน้าคู่';

  @override
  String get dual_page_invert => 'สลับหน้าคู่ที่ถูกแบ่ง';

  @override
  String get dual_page_rotate_to_fit => 'หมุนเพื่อปรับให้พอดี';

  @override
  String get dual_page_rotate_to_fit_invert => 'กลับทิศทางการหมุน';

  @override
  String get double_page_single_first_page => 'หน้าแรกหน้าเดียว';

  @override
  String get double_page_single_first_page_subtitle =>
      'แสดงหน้าแรกเดี่ยวๆ ในโหมดสองหน้า';

  @override
  String get double_page_auto => 'หน้าคู่อัตโนมัติ';

  @override
  String get double_page_auto_subtitle =>
      'สลับเป็นโหมดหน้าคู่อัตโนมัติในแนวนอน';

  @override
  String get landscape_zoom => 'ซูมแนวนอนอัตโนมัติ';

  @override
  String get zoom_start_position => 'ตำแหน่งเริ่มต้นของการซูม';

  @override
  String get zoom_start_left => 'ซ้าย';

  @override
  String get zoom_start_right => 'ขวา';

  @override
  String get zoom_start_center => 'ตรงกลาง';

  @override
  String get tapping_inversion => 'การกลับด้านการแตะ';

  @override
  String get tapping_inversion_none => 'ไม่มี';

  @override
  String get tapping_inversion_horizontal => 'แนวนอน';

  @override
  String get tapping_inversion_vertical => 'แนวตั้ง';

  @override
  String get tapping_inversion_both => 'ทั้งสองแบบ';

  @override
  String get flash_on_page_change => 'กะพริบเมื่อเปลี่ยนหน้า';

  @override
  String get flash_on_page_change_subtitle =>
      'ตัวช่วยป้องกันหน้าจอ AMOLED เบิร์น';

  @override
  String get flash_color => 'สีของการกะพริบ';

  @override
  String get flash_color_black => 'สีดำ';

  @override
  String get flash_color_white => 'สีขาว';

  @override
  String get flash_color_white_black => 'สีขาวและสีดำ';

  @override
  String get show_navigation_overlay_on_start => 'แสดงโซนแตะเมื่อเริ่มอ่าน';

  @override
  String get reader_hide_threshold => 'ระยะเลื่อนที่ทำให้ปุ่มควบคุมซ่อน';

  @override
  String get reader_hide_threshold_highest => 'สั้นที่สุด (5 px)';

  @override
  String get reader_hide_threshold_high => 'สั้น (13 px)';

  @override
  String get reader_hide_threshold_low => 'ยาว (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'ยาวที่สุด (47 px)';

  @override
  String get error_no_pages_available =>
      'เกิดข้อผิดพลาด: ไม่มีหน้าที่พร้อมใช้งาน';

  @override
  String get app_ui_scale => 'ขนาดตัวอักษร';

  @override
  String get app_ui_scale_subtitle =>
      'ปรับข้อความ ปุ่ม และไอคอนให้ใหญ่ขึ้นหรือเล็กลง';

  @override
  String get allow_concurrent_downloads => 'อนุญาตให้ดาวน์โหลดพร้อมกัน';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'ดาวน์โหลดจากหลายแหล่งที่มาพร้อมกัน แต่ละแหล่งยังโหลดทีละตอน';

  @override
  String get download_delay => 'ความล่าช้าในการดาวน์โหลด';

  @override
  String get download_delay_subtitle =>
      'ปิดอยู่ เพิ่มการเว้นช่วงแบบสุ่มระหว่างตอนเพื่อลดภาระของแหล่งที่มา';

  @override
  String get save_search => 'บันทึกการค้นหา';

  @override
  String get saved_searches => 'การค้นหาที่บันทึกไว้';

  @override
  String get enter_search_to_save_first => 'ป้อนการค้นหาเพื่อบันทึกก่อน';

  @override
  String get no_saved_searches =>
      'ไม่มีการค้นหาที่บันทึกไว้สำหรับแหล่งที่มานี้เพื่อ\nทำการค้นหาแล้วเลือก \"บันทึกการค้นหา\"';

  @override
  String get source => 'แหล่งที่มา';

  @override
  String get something_went_wrong => 'เกิดข้อผิดพลาดบางอย่าง';

  @override
  String get failed_offline => 'ไม่มีการเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get failed_offline_advice => 'จะโหลดเองเมื่อคุณเชื่อมต่อได้อีกครั้ง';

  @override
  String failed_not_answering(String name) {
    return '$name ไม่ตอบสนอง';
  }

  @override
  String get failed_not_answering_advice =>
      'อาจล่มอยู่ชั่วครู่ อุปกรณ์นี้ไม่มีปัญหาอะไร';

  @override
  String get startup_failed => 'Tabiyomi ไม่สามารถเริ่มต้นทำงานได้';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แหล่งที่มาไม่มีผลลัพธ์',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'โหลดแหล่งที่มา $count แห่งไม่ได้',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return 'ตอบแล้ว $done จาก $total';
  }

  @override
  String get no_titles_match => 'ไม่มีเรื่องที่ตรงกัน';

  @override
  String get search_by_hand => 'ค้นหาเอง';

  @override
  String get change_try_another_name => 'ลองชื่ออื่น';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แหล่งพบเรื่องอื่น',
      one: '1 แหล่งพบเรื่องอื่น',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name และอีก $count แหล่งยังค้นหาอยู่';
  }

  @override
  String change_searching_one(String name) {
    return '$name ยังค้นหาอยู่';
  }

  @override
  String change_newest(String date) {
    return 'ใหม่สุด $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list และ $last';
  }

  @override
  String change_only(String ranges) {
    return 'มีแค่ $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'ไม่มีตอนที่ $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'ไม่มีตอนที่ $number';
  }

  @override
  String change_has_episode(String number) {
    return 'มีตอนที่ $number ของคุณ';
  }

  @override
  String change_has_chapter(String number) {
    return 'มีตอนที่ $number ของคุณ';
  }

  @override
  String change_at_episode(String number) {
    return 'คุณอยู่ตอนที่ $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'คุณอยู่ตอนที่ $number';
  }

  @override
  String get import_mode_title => 'ต้องการนำเข้าอย่างไร?';

  @override
  String get import_mode_message =>
      'เลือกว่าจะผสานข้อมูลสำรองนี้เข้ากับชั้นหนังสือปัจจุบัน หรือแทนที่ทั้งชั้นหนังสือ';

  @override
  String get import_mode_keep_existing => 'ผสาน';

  @override
  String get import_mode_keep_existing_subtitle =>
      'เพิ่มเรื่องใหม่และอัปเดตเรื่องที่ตรงกัน ไม่ลบอะไรในชั้นหนังสือปัจจุบัน การตั้งค่าและส่วนขยายคงเดิม';

  @override
  String get import_mode_replace => 'แทนที่';

  @override
  String get import_mode_replace_subtitle =>
      'ลบชั้นหนังสือปัจจุบันทั้งหมดและแทนที่ด้วยข้อมูลสำรองนี้';

  @override
  String get replace_summary_title => 'พร้อมแทนที่ชั้นหนังสือของคุณ';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'การนี้จะลบชั้นหนังสือปัจจุบันทั้งหมด ($currentCount เรื่อง) แล้วแทนที่ด้วย $backupCount เรื่องจากข้อมูลสำรองนี้ เลิกทำได้ด้วยการย้อนกลับการเปลี่ยนแปลงเท่านั้น';
  }

  @override
  String get replace_summary_confirm => 'แทนที่';

  @override
  String replace_result_message(Object count) {
    return 'แทนที่ชั้นหนังสือด้วย $count เรื่องจากข้อมูลสำรองเรียบร้อยแล้ว';
  }

  @override
  String get category_conflict_title => 'พบหมวดหมู่ที่มีอยู่แล้ว';

  @override
  String get category_conflict_message =>
      'ข้อมูลสำรองมีหมวดหมู่ที่คุณมีอยู่แล้ว หมวดหมู่ที่ทำเครื่องหมายจะรับเรื่องจากข้อมูลสำรอง ส่วนเรื่องของหมวดหมู่อื่นจะเข้ามาโดยไม่มีหมวดหมู่';

  @override
  String get source_conflict_title => 'ไม่พบแหล่งที่มา';

  @override
  String get source_conflict_message =>
      'แหล่งที่มาในข้อมูลสำรองเหล่านี้ไม่ตรงกับส่วนขยายที่ติดตั้งไว้ เก็บชื่อเดิมไว้ (นำเข้าโดยไม่มีแหล่งที่มาที่ใช้งานได้) หรือย้ายไปยังส่วนขยายที่ติดตั้งแล้ว เพื่อให้อัปเดตเรื่องเหล่านี้ได้';

  @override
  String get source_conflict_keep => 'เก็บชื่อเดิมไว้';

  @override
  String get import_summary_title => 'พร้อมนำเข้า';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: 'ตอนใหม่ $newChapters ตอน',
    );
    return 'เรื่องใหม่ $newSeries เรื่อง จะอัปเดตเรื่องเดิม $updatedSeries เรื่อง และเพิ่ม$_temp0 ไม่มีสิ่งใดในชั้นหนังสือถูกลบ';
  }

  @override
  String get import_summary_confirm => 'นำเข้า';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: 'นิยาย $novels เรื่อง',
    );
    return 'ข้อมูลสำรองนี้มีมังงะ $manga เรื่อง อนิเมะ $anime เรื่อง และ$_temp0';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'หนังสือในเครื่อง $count เล่ม',
    );
    return '$_temp0';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'หนังสือในเครื่อง $count เล่ม',
    );
    return '$_temp0 โฟลเดอร์ที่ยังไม่ได้ตั้งค่าบนเครื่องนี้: $folders';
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
      other: 'ตอนใหม่ $newChapters ตอน',
    );
    return 'นำเข้าเรื่องใหม่ $newSeries เรื่อง อัปเดตเรื่องเดิม $updatedSeries เรื่อง และเพิ่ม$_temp0';
  }

  @override
  String get roll_back => 'ย้อนกลับ';

  @override
  String get roll_back_confirm_message =>
      'กู้คืนชั้นหนังสือกลับไปยังสแนปช็อตนิรภัยที่เก็บไว้ก่อนการเปลี่ยนแปลงนี้ และยกเลิกทุกอย่างที่เพิ่งทำไป';

  @override
  String get restore_without_safety_copy_title => 'ไม่มีสำเนาสำรองไว้';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'บันทึกชั้นหนังสือปัจจุบันไม่ได้ ($reason) การกู้คืนนี้จึงย้อนกลับไม่ได้ ยังจะกู้คืนไหม';
  }

  @override
  String get restore_without_safety_copy_confirm => 'กู้คืนต่อ';

  @override
  String get roll_back_done => 'ย้อนกลับไปยังสแนปช็อตก่อนหน้าเรียบร้อยแล้ว';

  @override
  String get roll_back_undo_description => 'ก่อนย้อนกลับ';

  @override
  String get restoring_backup => 'กำลังกู้คืนชั้นหนังสือ…';

  @override
  String get roll_back_last_change => 'ย้อนกลับการเปลี่ยนแปลงล่าสุด';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'สแนปช็อต: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'มี $count การเปลี่ยนแปลงล่าสุดที่สามารถย้อนกลับได้';
  }

  @override
  String get delete_source_title => 'ลบแหล่งที่มาและเรื่องของมัน';

  @override
  String get delete_source_subtitle =>
      'เลือกแหล่งที่มาแล้วลบทุกเรื่องของมันในชั้นหนังสือ พร้อมตอน ไฟล์ดาวน์โหลด ประวัติ และการติดตาม';

  @override
  String get delete_source_pick_title => 'เลือกแหล่งที่มาที่จะลบ';

  @override
  String get delete_source_empty => 'ไม่พบแหล่งที่มาในชั้นหนังสือ';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'ลบ $sourceName หรือไม่?';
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
      other: '$chapterCount ตอน',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: 'ประวัติ $historyCount รายการ',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: 'รายการอัปเดต $updateCount รายการ',
    );
    return 'การนี้จะลบถาวร $mangaCount เรื่อง $_temp0 $_temp1 และ$_temp2 ลิงก์การติดตามจะยังอยู่ เลิกทำไม่ได้ เว้นแต่จะใช้การย้อนกลับการเปลี่ยนแปลง';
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
      other: '$chapterCount ตอน',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: 'ประวัติ $historyCount รายการ',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: 'รายการอัปเดต $updateCount รายการ',
    );
    return 'การนี้จะลบถาวร $mangaCount เรื่อง $_temp0 $_temp1 และ$_temp2 ลิงก์การติดตามจะยังอยู่ เลิกทำไม่ได้ เว้นแต่จะใช้การย้อนกลับการเปลี่ยนแปลง';
  }

  @override
  String get delete_source_also_remove_extension => 'ถอนการติดตั้งส่วนขยายด้วย';

  @override
  String get delete_source_keep_history => 'เก็บประวัติการอ่านไว้';

  @override
  String get delete_source_keep_downloads => 'เก็บบันทึกการดาวน์โหลดไว้';

  @override
  String get delete_source_button => 'ลบ';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'ลบ $mangaCount เรื่องจาก $sourceName แล้ว';
  }

  @override
  String delete_source_failed(String reason) {
    return 'ลบแหล่งที่มาไม่ได้: $reason';
  }

  @override
  String get merge_manga_title => 'ผสานเรื่องที่ซ้ำกัน';

  @override
  String get merge_manga_subtitle =>
      'ค้นหาเรื่องที่ชื่อเดียวกันในแหล่งที่มาเดียว เช่น หลังผสานสองแหล่งที่มา แล้วรวมเป็นเรื่องเดียว';

  @override
  String get merge_manga_none_found => 'ไม่พบเรื่องที่น่าจะซ้ำกัน';

  @override
  String get merge_manga_pick_title => 'เรื่องที่อาจซ้ำกัน';

  @override
  String get merge_manga_choose_primary_title =>
      'ต้องการผสานเรื่องอื่นเข้ากับเรื่องใด?';

  @override
  String get merge_manga_choose_primary_message =>
      'เรื่องอื่นจะถูกรวมเข้ากับเรื่องที่คุณเลือก';

  @override
  String get merge_manga_button => 'ผสาน';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return 'ผสานเรื่องที่ซ้ำกัน $count เรื่องเข้ากับ $mangaName แล้ว';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'ผสานเรื่องไม่ได้: $reason';
  }

  @override
  String get merge_preview_title => 'ยืนยันการผสาน';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'พบ $totalChapters ตอนในรายการอื่น ซ้ำ $duplicateChapters ตอนซึ่งจะถูกตัดออก (เก็บชุดที่มีความคืบหน้าการอ่าน) และจะเพิ่ม $keptChapters ตอน ลิงก์การติดตามที่ซ้ำ $duplicateTracks ลิงก์จะถูกตัดออกด้วย';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'พบ $totalChapters ตอนในรายการอื่น ซ้ำ $duplicateChapters ตอนซึ่งจะถูกตัดออก (เก็บชุดที่มีความคืบหน้าการดู) และจะเพิ่ม $keptChapters ตอน ลิงก์การติดตามที่ซ้ำ $duplicateTracks ลิงก์จะถูกตัดออกด้วย';
  }

  @override
  String get memory_overlay => 'แสดงการใช้งานหน่วยความจำ';

  @override
  String get memory_overlay_subtitle =>
      'แสดงข้อมูลการใช้หน่วยความจำของแอปแบบเรียลไทม์ สำหรับการวัดบนอุปกรณ์: สังเกตขณะเลื่อนดูชั้นหนังสือหรืออ่านตอน';

  @override
  String get error_reports => 'รายงานข้อผิดพลาด';

  @override
  String get error_reports_subtitle => 'ข้อผิดพลาดที่พบและวิธีการรายงาน';

  @override
  String get error_reports_empty => 'ยังไม่มีอะไรผิดพลาด';

  @override
  String get error_reports_empty_hint =>
      'ข้อผิดพลาดที่แอปพบจะเก็บไว้ที่นี่เพื่อให้คุณรายงานได้';

  @override
  String get error_reports_likely_cause => 'สาเหตุที่เป็นไปได้';

  @override
  String get error_cause_browser_check =>
      'แหล่งที่มานี้อยู่หลัง Cloudflare และไม่ผ่านการตรวจสอบ การเปิดแหล่งที่มาในเบราว์เซอร์ในตัวสักครั้งมักจะแก้ได้';

  @override
  String get error_cause_network =>
      'แอปเข้าถึงเครือข่ายไม่ได้ หรือติดต่อแหล่งที่มาไม่ได้';

  @override
  String get error_cause_timeout => 'คำขอหนึ่งใช้เวลาตอบนานเกินไป';

  @override
  String get error_cause_certificate =>
      'สร้างการเชื่อมต่อที่ปลอดภัยกับแหล่งที่มาไม่ได้';

  @override
  String get error_cause_nested_write =>
      'มีการเขียนฐานข้อมูลครั้งหนึ่งทำงานซ้อนอยู่ในอีกครั้งหนึ่ง นี่เป็นบั๊กของแอป ไม่ได้เกิดจากสิ่งที่คุณทำ';

  @override
  String get error_cause_database => 'ฐานข้อมูลปฏิเสธการดำเนินการ';

  @override
  String get error_cause_file =>
      'อ่านหรือเขียนไฟล์ไม่ได้ มักเกิดจากสิทธิ์เข้าถึงพื้นที่จัดเก็บข้อมูล';

  @override
  String get error_cause_image =>
      'โหลดรูปภาพไม่ได้ แหล่งที่มาอาจต้องการเฮดเดอร์ที่ส่วนขยายไม่ได้ส่งไป หรือลิงก์อาจหมดอายุแล้ว';

  @override
  String get error_cause_unsupported =>
      'สิ่งที่แอปร้องขอยังไม่รองรับบนแพลตฟอร์มนี้';

  @override
  String get error_cause_assumption =>
      'แอปคาดว่ามีบางอย่างอยู่ แต่กลับไม่มี นี่เป็นบั๊กของแอป';

  @override
  String get error_reports_report => 'รายงานบน GitHub';

  @override
  String get error_reports_copy => 'คัดลอก';

  @override
  String get error_reports_copied => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get clear => 'ล้าง';

  @override
  String get error_reports_extension_failure =>
      'ข้อผิดพลาดนี้มาจากส่วนขยาย ไม่ใช่จาก Tabiyomi ส่วนขยายเขียนและดูแลโดยผู้ดูแลที่เก็บที่คุณติดตั้งแหล่งที่มานี้ การแก้ไขจึงต้องทำที่นั่น ข้อมูลที่ควรแจ้งพวกเขาคือชื่อแหล่งที่มาและสิ่งที่คุณกำลังเปิด';

  @override
  String get error_reports_already_reported => 'รายงานแล้ว';

  @override
  String get error_reports_expected_failure =>
      'ปัญหานี้มักเกิดจากแหล่งที่มาหรือเครือข่ายมากกว่าตัวแอป เช่น ลิงก์หมดอายุ เซิร์ฟเวอร์ล่ม หรือการเชื่อมต่อหลุด ควรรายงานเฉพาะเมื่อเกิดซ้ำกับแหล่งที่มาที่ใช้งานได้ตามปกติในที่อื่น';

  @override
  String get share_unavailable_copied =>
      'ไม่สามารถแชร์ได้ จึงคัดลอกไปยังคลิปบอร์ดแทน';

  @override
  String get onboarding_title => 'ยินดีต้อนรับสู่ Tabiyomi';

  @override
  String get onboarding_language_title => 'เลือกภาษาของคุณ';

  @override
  String get onboarding_language_body =>
      'Tabiyomi จะแสดงเป็นภาษานี้ คุณเปลี่ยนได้ภายหลังในส่วนรูปลักษณ์';

  @override
  String get onboarding_libraries_body =>
      'เลือกสิ่งที่คุณอ่านและดู ส่วนที่เหลือจะถูกซ่อน และเปลี่ยนภายหลังได้ในหน้ารูปลักษณ์';

  @override
  String get onboarding_next => 'ถัดไป';

  @override
  String get onboarding_restore => 'กู้คืนข้อมูลสำรอง';

  @override
  String get onboarding_pair => 'จับคู่กับอุปกรณ์อื่น';

  @override
  String get onboarding_coming_from =>
      'ใช้ Tabiyomi, Mangayomi หรือ Mihon อยู่แล้วใช่ไหม';

  @override
  String get onboarding_open_files => 'เปิดไฟล์';

  @override
  String get onboarding_local_folder => 'เพิ่มโฟลเดอร์';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตั้งค่าไว้แล้ว $count โฟลเดอร์',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'ใช้ได้ทั้งมังงะ อนิเมะ และนิยาย แต่ละเรื่องจะเข้าชั้นหนังสือที่ถูกต้องตามสิ่งที่อยู่ข้างใน';

  @override
  String get onboarding_local_scanning => 'กำลังสแกนโฟลเดอร์';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'ลบโฟลเดอร์';

  @override
  String get onboarding_local_in_downloads =>
      'นี่คือโฟลเดอร์ดาวน์โหลดของแอป การเพิ่มจะสร้างสำเนาในเครื่องชุดที่สองของชั้นหนังสือที่แอปดูแลอยู่แล้ว';

  @override
  String get onboarding_local_empty =>
      'ไม่พบอะไร เลือกโฟลเดอร์ที่รวมโฟลเดอร์มังงะของคุณ ไม่ใช่โฟลเดอร์ของมังงะเรื่องเดียว';

  @override
  String get onboarding_repo_failed =>
      'อ่านที่เก็บนี้ไม่ได้ ตรวจสอบที่อยู่และการเชื่อมต่อของคุณ';

  @override
  String get onboarding_repo_title => 'เพิ่มแหล่งที่มา';

  @override
  String get onboarding_body =>
      'Tabiyomi ไม่มีแหล่งที่มาในตัว เพิ่มที่เก็บด้วยที่อยู่ของมัน หรือเปิดไฟล์ที่คุณมี';

  @override
  String get onboarding_add => 'เพิ่มที่เก็บ';

  @override
  String get onboarding_skip => 'ข้ามไปก่อน';

  @override
  String get onboarding_continue => 'ดำเนินการต่อ';

  @override
  String get onboarding_later =>
      'คุณเพิ่มทีหลังได้ในการตั้งค่า หัวข้อแหล่งที่มา';

  @override
  String get onboarding_replay => 'แสดงหน้าจอต้อนรับ';

  @override
  String get onboarding_replay_subtitle => 'เปิดหน้าจอตั้งค่าเริ่มต้นอีกครั้ง';

  @override
  String global_search_no_sources(String itemType) {
    return 'ไม่ได้ติดตั้งแหล่งที่มาของ $itemType';
  }

  @override
  String get global_search_no_sources_hint =>
      'เพิ่มที่เก็บใต้เมนูเรียกดู จากนั้นติดตั้งส่วนขยายที่เกี่ยวข้อง';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แหล่งที่มา',
    );
    return 'คุณมี $_temp0 สำหรับสิ่งนี้ แต่จะค้นหาเฉพาะแหล่งที่ถูกปักหมุดไว้เท่านั้น';
  }

  @override
  String get global_search_only_pinned_hint =>
      'ปักหมุดสักแหล่ง หรือปิด \"เฉพาะแหล่งที่ปักหมุดเท่านั้น\" ใน การตั้งค่า > แหล่งที่มา';

  @override
  String get global_search_all_nsfw =>
      'แหล่งที่มาทั้งหมดที่คุณมีสำหรับสิ่งนี้ถูกทำเครื่องหมายเป็น NSFW และถูกซ่อนไว้';

  @override
  String get global_search_all_nsfw_hint =>
      'เปิดแหล่งที่มา NSFW ใน การตั้งค่า > แหล่งที่มา เพื่อค้นหาในนั้น';

  @override
  String get related_titles => 'เรื่องที่เกี่ยวข้อง';

  @override
  String get related_none => 'ไม่พบเรื่องที่เกี่ยวข้องสำหรับเรื่องนี้';

  @override
  String get related_in_order => 'ตามลำดับ';

  @override
  String get related_same_story => 'เรื่องเดียวกัน';

  @override
  String get related_if_you_like => 'ถ้าคุณชอบเรื่องนี้';

  @override
  String get related_you_are_here => 'คุณอยู่ที่นี่';

  @override
  String get related_in_your_library => 'อยู่ในชั้นหนังสือ';

  @override
  String get related_seen => 'ดูแล้ว';

  @override
  String get related_read => 'อ่านแล้ว';

  @override
  String related_n_seen(int count) {
    return 'ดูแล้ว $count ตอน';
  }

  @override
  String related_n_read(int count) {
    return 'อ่านแล้ว $count ตอน';
  }

  @override
  String get relation_sequel => 'ภาคต่อ';

  @override
  String get relation_prequel => 'ภาคก่อน';

  @override
  String get relation_parent => 'เรื่องหลัก';

  @override
  String get relation_side_story => 'เรื่องย่อย';

  @override
  String get relation_spin_off => 'สปินออฟ';

  @override
  String get relation_alternative => 'ฉบับอื่น';

  @override
  String get auto_library_update => 'อัปเดตชั้นหนังสืออัตโนมัติ';

  @override
  String get auto_library_update_never => 'ไม่เคย';

  @override
  String get auto_library_update_12_hours => 'ทุก 12 ชั่วโมง';

  @override
  String get auto_library_update_daily => 'ทุกวัน';

  @override
  String get auto_library_update_2_days => 'ทุก 2 วัน';

  @override
  String get auto_library_update_weekly => 'ทุกสัปดาห์';

  @override
  String get auto_library_update_wifi_only => 'เฉพาะ Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'การอัปเดตอัตโนมัติและการตรวจในเบื้องหลังจะรอ Wi-Fi';

  @override
  String get library_update_restrictions => 'ข้ามเมื่ออัปเดต';

  @override
  String get library_update_skip_ended => 'จบแล้ว และมีครบทุกตอนที่นี่';

  @override
  String get library_update_skip_unread => 'เรื่องที่มีตอนที่ยังไม่ได้อ่าน';

  @override
  String get library_update_skip_not_started => 'เรื่องที่ยังไม่ได้เริ่มอ่าน';

  @override
  String get library_update_restrictions_subtitle =>
      'มีผลกับการอัปเดตชั้นหนังสือทุกครั้ง หมวดหมู่ที่ตั้งให้ข้ามการอัปเดตจะถูกข้ามเมื่ออัปเดตชั้นหนังสือทั้งหมดด้วย เรื่องที่จบแล้วยังคงถูกตรวจสอบเดือนละครั้ง';

  @override
  String get library_update_restrictions_none => 'ไม่มี';

  @override
  String get padding => 'ระยะขอบ';

  @override
  String get page_mode => 'โหมดหน้า';

  @override
  String get single_page => 'หน้าเดี่ยว';

  @override
  String get double_page => 'หน้าคู่';

  @override
  String get speed => 'ความเร็ว';

  @override
  String get speed_slider => 'แถบเลื่อนความเร็ว';

  @override
  String get speed_step => 'ขั้นละ';

  @override
  String get speed_slowest => 'ช้าสุด';

  @override
  String get speed_fastest => 'เร็วสุด';

  @override
  String get player_sleep => 'ตั้งเวลาปิด';

  @override
  String sound_chapter_of(int current, int total) {
    return 'ตอน $current จาก $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'เหลือ $left จาก $total';
  }

  @override
  String get sound_text_add => 'เพิ่มข้อความ';

  @override
  String get sound_text_none => 'ยังไม่มีข้อความ';

  @override
  String get sound_text_none_hint =>
      'ไฟล์คำบรรยายชื่อเดียวกันที่อยู่ข้างไฟล์เสียงจะถูกใช้เอง';

  @override
  String get sound_text_back => 'กลับไปที่เสียง';

  @override
  String get sound_text_bad => 'ไม่พบข้อความในไฟล์นั้น';

  @override
  String get sound_text_show => 'แสดงข้อความ';

  @override
  String get sound_text_cover => 'แสดงปก';

  @override
  String get sound_text_replace => 'เปลี่ยนข้อความ';

  @override
  String get sound_text_remove => 'ลบข้อความ';

  @override
  String get sound_from_files => 'จากแอปไฟล์';

  @override
  String get sound_listen_elsewhere =>
      'iPhone หรือ Mac เวอร์ชัน 26 ขึ้นไปฟังคู่กับ EPUB หรือ TXT ของหนังสือได้';

  @override
  String get sound_listen_download => 'ดาวน์โหลดเสียงก่อนจึงจะฟังได้';

  @override
  String get sound_listening_this => 'กำลังฟังบทนี้';

  @override
  String sound_listening(int percent) {
    return 'กำลังฟัง · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'กำลังเตรียมภาษา · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return 'ฟังแล้ว $percent%';
  }

  @override
  String get sound_listen_go_on => 'ฟังต่อ';

  @override
  String get sound_listen_stop => 'หยุดฟัง';

  @override
  String get sound_listen_no_match => 'ไม่พบถ้อยคำของหนังสือในเสียงนี้';

  @override
  String get sound_listen_system => 'อุปกรณ์นี้ฟังไม่ได้';

  @override
  String get sound_listen_language => 'อุปกรณ์นี้ฟังภาษาของหนังสือไม่ได้';

  @override
  String get sound_listen_model_failed => 'ดึงภาษาไม่สำเร็จ';

  @override
  String get sound_listen_sound => 'อ่านเสียงของไฟล์นี้ไม่ได้';

  @override
  String get sound_listen_book_bad => 'อ่านหนังสือเล่มนั้นไม่ได้';

  @override
  String get sound_listen_no_books =>
      'ไม่มีหนังสือ EPUB หรือ TXT ในคลังหรือโฟลเดอร์ในเครื่อง';

  @override
  String get background_listening => 'กำลังฟังหนังสือ';

  @override
  String get sound_position => 'ตำแหน่ง';

  @override
  String sound_left_in_book(String time) {
    return 'เหลือ $time ในเล่ม';
  }

  @override
  String sound_left_in_file(String time) {
    return 'เหลือ $time ในไฟล์นี้';
  }

  @override
  String get more_settings => 'การตั้งค่าเพิ่มเติม';

  @override
  String get player_skip => 'ข้าม';

  @override
  String get player_full => 'เต็มจอ';

  @override
  String get theme_dark => 'มืด';

  @override
  String get theme_light => 'สว่าง';

  @override
  String get theme_black => 'ดำ';

  @override
  String get theme_sepia => 'ซีเปีย';

  @override
  String get decrease => 'ลด';

  @override
  String get increase => 'เพิ่ม';

  @override
  String get chapter_swipe_actions => 'การกระทำการปัดตอน';

  @override
  String get chapter_swipe_start => 'ปัดไปทางขวา';

  @override
  String get chapter_swipe_end => 'ปัดไปทางซ้าย';

  @override
  String get chapter_swipe_toggle_bookmark => 'สลับบุ๊กมาร์ก';

  @override
  String get chapter_swipe_toggle_read => 'สลับสถานะการอ่าน';

  @override
  String get chapter_swipe_download => 'ดาวน์โหลด';

  @override
  String get chapter_swipe_disabled => 'ปิดใช้งาน';

  @override
  String get update_errors => 'ข้อผิดพลาดในการอัปเดต';

  @override
  String get no_update_errors => 'ไม่มีข้อผิดพลาดในการอัปเดต';

  @override
  String get clear_all => 'ล้างทั้งหมด';

  @override
  String get dismiss => 'ปิด';

  @override
  String get previous_episode => 'ตอนก่อนหน้า';

  @override
  String get clear_logs => 'ล้างบันทึก';

  @override
  String get bold => 'ตัวหนา';

  @override
  String get italic => 'ตัวเอียง';

  @override
  String get color_yellow => 'เหลือง';

  @override
  String get color_cyan => 'ฟ้าอมเขียว';

  @override
  String get color_green => 'เขียว';

  @override
  String get color_orange => 'ส้ม';

  @override
  String get continue_watching => 'ดูต่อ';

  @override
  String get search_your_anime => 'ค้นหาอนิเมะของคุณ';

  @override
  String get category => 'หมวดหมู่';

  @override
  String get hidden_categories => 'หมวดหมู่ที่ซ่อน';

  @override
  String get new_category => 'หมวดหมู่ใหม่';

  @override
  String get local => 'ในเครื่อง';

  @override
  String get tv_home_rows => 'แถว';

  @override
  String get genre_rows => 'แถวตามประเภท';

  @override
  String get share_backup_file => 'แชร์ไฟล์สำรอง Tabiyomi';

  @override
  String get close => 'ปิด';

  @override
  String get cloudflare_bypass_proxy => 'พร็อกซีเลี่ยง Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH ที่กำหนดเอง';

  @override
  String get custom_doh_url_helper =>
      'ที่อยู่ https ของเซิร์ฟเวอร์ DNS-over-HTTPS เช่น https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'เลย์เอาต์ทีวีเฉพาะอนิเมะ';

  @override
  String get anime_only_beta => 'อนิเมะเท่านั้น (เบต้า)';

  @override
  String get tv_home_beta => 'หน้าแรกทีวี (เบต้า)';

  @override
  String get tv_player_beta => 'ตัวเล่นทีวี (เบต้า)';

  @override
  String get mark_as_read => 'ทำเครื่องหมายว่าอ่านแล้ว';

  @override
  String get mark_as_unread => 'ทำเครื่องหมายว่ายังไม่อ่าน';

  @override
  String get mark_as_seen => 'ทำเครื่องหมายว่าดูแล้ว';

  @override
  String get mark_as_unseen => 'ทำเครื่องหมายว่ายังไม่ดู';

  @override
  String get mark_previous_as_seen => 'ทำเครื่องหมายก่อนหน้าว่าดูแล้ว';

  @override
  String get mark_all_as_seen => 'ทำเครื่องหมายทั้งหมดว่าดูแล้ว';

  @override
  String get marked_as_unread => 'ทำเครื่องหมายว่ายังไม่อ่านแล้ว';

  @override
  String get marked_as_seen => 'ทำเครื่องหมายว่าดูแล้ว';

  @override
  String get marked_as_unseen => 'ทำเครื่องหมายว่ายังไม่ดูแล้ว';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทำเครื่องหมาย $count เรื่องว่าดูแล้ว',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทำเครื่องหมาย $count เรื่องว่ายังไม่ดู',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'บุ๊กมาร์ก';

  @override
  String get remove_bookmark => 'เอาบุ๊กมาร์กออก';

  @override
  String get previous_chapter => 'ตอนก่อนหน้า';

  @override
  String get pin => 'ปักหมุด';

  @override
  String get unpin => 'เลิกปักหมุด';

  @override
  String get go_forward => 'ไปข้างหน้า';

  @override
  String get invert_selection => 'กลับการเลือก';

  @override
  String get select_between => 'เลือกระหว่าง';

  @override
  String get show_password => 'แสดงรหัสผ่าน';

  @override
  String get hide_password => 'ซ่อนรหัสผ่าน';

  @override
  String get always_on_top => 'อยู่ด้านบนเสมอ';

  @override
  String get mute => 'ปิดเสียง';

  @override
  String get unmute => 'เปิดเสียง';

  @override
  String get exit_fullscreen => 'ออกจากเต็มหน้าจอ';

  @override
  String get play => 'เล่น';

  @override
  String get pause => 'หยุดชั่วคราว';

  @override
  String get switch_tracker => 'สลับตัวติดตาม';

  @override
  String get rename => 'เปลี่ยนชื่อ';

  @override
  String get show_category => 'แสดงหมวดหมู่';

  @override
  String get hide_category => 'ซ่อนหมวดหมู่';

  @override
  String get skip_updates => 'ข้ามเมื่ออัปเดตชั้นหนังสือ';

  @override
  String get show_repository => 'แสดงที่เก็บ';

  @override
  String get hide_repository => 'ซ่อนที่เก็บ';

  @override
  String get repository_not_answering => 'ไม่ตอบสนอง';

  @override
  String get repositories_note =>
      'ที่อยู่เดียวก็พอ มังงะ อนิเมะ และนิยายทั้งหมดที่มีจะปรากฏในหน้าเรียกดู';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อัปเดต $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get show => 'แสดง';

  @override
  String get set_as_default => 'ตั้งเป็นค่าเริ่มต้น';

  @override
  String get change_display_mode => 'เปลี่ยนโหมดการแสดงผล';

  @override
  String get activity => 'กิจกรรม';

  @override
  String get continue_reading => 'อ่านต่อ';

  @override
  String get show_continue_shelf => 'แสดงแถวอ่านต่อ';

  @override
  String get show_active_filters => 'แสดงตัวกรองที่ใช้อยู่';

  @override
  String get excluded => 'ยกเว้น';

  @override
  String get remove_filter => 'เอาตัวกรองออก';

  @override
  String get current_chapter => 'ตอนปัจจุบัน';

  @override
  String get current_episode => 'ตอนปัจจุบัน';

  @override
  String get series => 'เรื่อง';

  @override
  String get chapters_read => 'ตอนที่อ่านแล้ว';

  @override
  String get read_or_seen => 'อ่านหรือดูแล้ว';

  @override
  String get time_spent => 'เวลาที่ใช้';

  @override
  String get search_settings => 'ค้นหาการตั้งค่า';

  @override
  String get settings_changed_lately => 'เปลี่ยนล่าสุด';

  @override
  String reading_mode_for(String name) {
    return 'โหมดการอ่านสำหรับ $name';
  }

  @override
  String get use_default => 'ใช้ค่าเริ่มต้น';

  @override
  String default_manga_is(String name) {
    return 'ค่าเริ่มต้นของมังงะ: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'ค่าเริ่มต้นของแถบยาว: $name';
  }

  @override
  String get set_default_manga => 'ตั้งเป็นค่าเริ่มต้นของมังงะ';

  @override
  String get set_default_strip => 'ตั้งเป็นค่าเริ่มต้นของแถบยาว';

  @override
  String get is_default_manga => 'นี่คือค่าเริ่มต้นของมังงะ';

  @override
  String get is_default_strip => 'นี่คือค่าเริ่มต้นของแถบยาว';

  @override
  String get reading_mode_manga => 'โหมดอ่านมังงะ';

  @override
  String get reading_mode_strips => 'โหมดอ่านแถบยาว';

  @override
  String get reading_mode_strips_info =>
      'สำหรับเว็บตูน มันฮวา และเรื่องอื่นที่หน้าสูงมาก';

  @override
  String get page_options => 'ตัวเลือกของหน้า';

  @override
  String get page_layout => 'เลย์เอาต์หน้าและการซูม';

  @override
  String get all_reader_settings => 'การตั้งค่าหน้าอ่านทั้งหมด';

  @override
  String get undo => 'เลิกทำ';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นำออกจากประวัติแล้ว $count รายการ',
      one: 'นำออกจากประวัติแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get view => 'ดู';

  @override
  String get page_color_white => 'ขาว';

  @override
  String get page_color_black => 'ดำ';

  @override
  String get page_color_night => 'กลางคืน';

  @override
  String get page_color_sepia => 'ซีเปีย';

  @override
  String get page_color_coffee => 'กาแฟ';

  @override
  String get page_color_silver => 'เงิน';

  @override
  String get page_color_graphite => 'กราไฟต์';

  @override
  String get page_color_mist => 'หมอก';

  @override
  String get page_color_paper => 'กระดาษ';

  @override
  String get page_color_sky => 'ท้องฟ้า';

  @override
  String get page_color_mint => 'มิ้นต์';

  @override
  String get page_color_honey => 'น้ำผึ้ง';

  @override
  String next_episode_in(int seconds) {
    return 'ตอนถัดไปใน $seconds วิ';
  }

  @override
  String get stay_on_this_episode => 'อยู่ที่ตอนนี้';

  @override
  String get got_it => 'เข้าใจแล้ว';

  @override
  String get gesture_brightness => 'ปัดขึ้นหรือลงด้านซ้ายเพื่อปรับความสว่าง';

  @override
  String get gesture_volume => 'ปัดขึ้นหรือลงด้านขวาเพื่อปรับเสียง';

  @override
  String get gesture_double_tap_skip =>
      'แตะสองครั้งที่ด้านใดด้านหนึ่งเพื่อย้อนหรือข้าม';

  @override
  String get gesture_drag_seek => 'ลากไปด้านข้างเพื่อเลื่อนในวิดีโอ';

  @override
  String get gesture_long_press_speed => 'กดค้างเพื่อเร่งความเร็ว';

  @override
  String get tap_to_continue => 'แตะที่ใดก็ได้เพื่อดำเนินการต่อ';

  @override
  String get empty_library_hint => 'หาเรื่องในเรียกดูแล้วเพิ่มลงชั้นหนังสือ';

  @override
  String get resume_all_downloads => 'ดาวน์โหลดทั้งหมดต่อ';

  @override
  String get download_failed => 'ล้มเหลว';

  @override
  String get download_subtitles_missing => 'ยังไม่ได้ดึงคำบรรยาย';

  @override
  String get download_danmaku_missing => 'ยังไม่ได้ดึง danmaku';

  @override
  String get download_extras_missing => 'ยังไม่ได้ดึงคำบรรยายและ danmaku';

  @override
  String get download_all => 'ดาวน์โหลดทั้งหมด';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เข้าคิว $count ตอน',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เข้าคิว $count ตอน',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles เรื่อง',
    );
    return 'เพิ่ม $chapters จาก $_temp0 เข้าคิวแล้ว';
  }

  @override
  String n_selected(int count) {
    return 'เลือก $count รายการ';
  }

  @override
  String get settings_appearance_summary => 'ธีม ชุดสี การนำทาง แบบอักษร';

  @override
  String get settings_novel_reader_summary =>
      'แบบอักษร ปุ่มควบคุม อ่านออกเสียง ค้นคำ';

  @override
  String get learning => 'การเรียนรู้';

  @override
  String get settings_learning_summary => 'คำในวิดีโอ มังงะ และหนังสือ';

  @override
  String get learning_videos => 'วิดีโอ';

  @override
  String get learning_tap_word => 'แตะคำ';

  @override
  String get learning_tap_word_info => 'ในคำบรรยาย วิดีโอจะรอไว้ก่อน';

  @override
  String get learning_line_buttons => 'ปุ่มประโยค';

  @override
  String get learning_line_buttons_info =>
      'ประโยคก่อนหน้า ฟังอีกครั้ง และประโยคถัดไป บนแถบ';

  @override
  String get learning_hidden_line => 'ซ่อนประโยค';

  @override
  String get learning_hidden_line_info => 'ปิดไว้จนกว่าจะแตะค้าง';

  @override
  String get learning_second_subtitle => 'คำบรรยายที่สอง';

  @override
  String get learning_plain_subtitles => 'ตัดชื่อและ [เสียง] ออก';

  @override
  String get learning_hold_bubble => 'แตะค้างที่กรอบคำพูด';

  @override
  String get learning_hold_bubble_info => 'อ่านคำแล้วเปิดการ์ด';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens เป็นผู้อ่านคำ จึงต้องส่งหน้านั้นไป';

  @override
  String get learning_picture_reader => 'ผู้อ่านคำ';

  @override
  String get learning_picture_reader_info => 'ระบบจะส่งรูปไปยัง Google Lens';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone เครื่องนี้',
      'ipad': 'iPad เครื่องนี้',
      'computer': 'คอมพิวเตอร์เครื่องนี้',
      'other': 'อุปกรณ์นี้',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'หนังสือ';

  @override
  String get learning_hard_words => 'ความหมายเหนือคำยาก';

  @override
  String get learning_hard_words_info =>
      'สำหรับคำอังกฤษที่พบน้อยกว่าคำที่คุณรู้';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'นอกเหนือจาก $countString คำที่ใช้บ่อยที่สุด';
  }

  @override
  String get learning_story => 'คนนี้คือใคร เรื่องราวจนถึงตอนนี้';

  @override
  String get learning_story_info => 'ถาม AI ของคุณ เฉพาะถึงหน้าที่อ่าน';

  @override
  String get learning_words => 'คำ';

  @override
  String get settings_player_summary => 'การเล่น คำบรรยาย เสียง ดันมาคุ';

  @override
  String get settings_downloads_summary =>
      'ตำแหน่ง โฟลเดอร์ในเครื่อง พื้นที่เก็บข้อมูล';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu และอื่น ๆ';

  @override
  String get settings_browse_summary => 'ส่วนขยาย ที่เก็บ เครือข่าย';

  @override
  String get settings_security_summary => 'ล็อกแอป หน้าจอปลอดภัย';

  @override
  String get settings_about_summary => 'เวอร์ชัน การอัปเดต รายงานข้อผิดพลาด';

  @override
  String minutes_left(int minutes) {
    return '≈ เหลือ $minutes นาที';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'ยังไม่ได้โหลด: $names เปิดเรื่องนั้นเพื่อโหลด';
  }

  @override
  String get group_playback => 'การเล่น';

  @override
  String get group_subtitles => 'คำบรรยาย';

  @override
  String get group_screen => 'หน้าจอ';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n วิ';
  }

  @override
  String get group_network => 'เครือข่าย';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'ป้อน URL ที่ขึ้นต้นด้วย $scheme';
  }

  @override
  String get group_cleanup => 'ล้างข้อมูล';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'นำ $n เรื่องและประวัติออกไหม เลิกทำไม่ได้',
      one: 'นำ $n เรื่องและประวัติออกไหม เลิกทำไม่ได้',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'การดูแลชั้นหนังสือ';

  @override
  String get group_diagnostics => 'การวินิจฉัย';

  @override
  String get update_no_notes => 'ไม่มีบันทึกประจำรุ่น';

  @override
  String update_download_failed(String error) {
    return 'ดาวน์โหลดล้มเหลว: $error';
  }

  @override
  String get update_network_error => 'เกิดข้อผิดพลาดของเครือข่ายขณะดาวน์โหลด';

  @override
  String get update_write_failed => 'ไม่สามารถเขียนไฟล์ APK ได้';

  @override
  String get update_installed_version => 'ที่ติดตั้งอยู่';

  @override
  String get update_new_version => 'เวอร์ชันใหม่';

  @override
  String update_published(String date) {
    return 'เผยแพร่เมื่อ $date';
  }

  @override
  String get update_pre_release => 'รุ่นทดลอง';

  @override
  String get update_notes_features => 'มาใหม่';

  @override
  String get update_notes_fixes => 'การแก้ไข';

  @override
  String get update_notes_other => 'การปรับปรุง';

  @override
  String get update_hint_install =>
      'แอปจะดาวน์โหลดอัปเดต จากนั้น Android จะขอให้คุณยืนยันการติดตั้ง ชั้นหนังสือของคุณจะยังคงเดิม';

  @override
  String get update_hint_browser =>
      'หน้าของรุ่นจะเปิดในเบราว์เซอร์: ดาวน์โหลดไฟล์สำหรับระบบของคุณจากที่นั่น แล้วติดตั้ง';

  @override
  String get update_hint_ios =>
      'หน้ารุ่นจะเปิดในเบราว์เซอร์ ดาวน์โหลดไฟล์ .ipa จากที่นั่น แล้วเซ็นและติดตั้ง';

  @override
  String get update_downloading => 'กำลังดาวน์โหลด…';

  @override
  String get update_installing => 'กำลังเปิดตัวติดตั้ง…';

  @override
  String get update_install_failed => 'ไม่สามารถเปิดตัวติดตั้งได้';

  @override
  String get update_browser_failed => 'ไม่สามารถเปิดเบราว์เซอร์ได้';

  @override
  String get deselect_all => 'ยกเลิกการเลือกทั้งหมด';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อัปเดตไม่ได้ $count เรื่อง',
      one: 'อัปเดตไม่ได้ $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'จากน้อยไปมาก';

  @override
  String get sort_descending => 'จากมากไปน้อย';

  @override
  String get not_downloaded => 'ยังไม่ได้ดาวน์โหลด';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ติดตาม $count เรื่อง',
      one: 'ติดตาม $count เรื่อง',
      zero: 'ยังไม่มีการติดตาม',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'ไม่มีตัวติดตามที่เชื่อมต่อ';

  @override
  String get no_tracker_connected_message =>
      'ดูรายการ AniList, MyAnimeList หรือ Kitsu ของคุณที่นี่';

  @override
  String get edit_metadata => 'แก้ไขข้อมูลเมตา';

  @override
  String get group_app => 'แอป';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แหล่ง',
      one: '1 แหล่ง',
      zero: 'ไม่มีแหล่ง',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'เปิด: ตัวเล่นที่ทำมาสำหรับรีโมตทีวี ปิด: ตัวเล่นเดิม';

  @override
  String get anime_only_beta_subtitle =>
      'ซ่อนมังงะและนิยายทั่วทั้งแอป ปิดเพื่อแสดงทุกอย่าง';

  @override
  String download_queue_start_failed(String error) {
    return 'ไม่สามารถเริ่มคิวดาวน์โหลดได้: $error';
  }

  @override
  String get group_interface => 'อินเทอร์เฟซ';

  @override
  String get group_navigation => 'การนำทาง';

  @override
  String get tv_home_beta_subtitle =>
      'หน้าแรกอนิเมะแบบแถว (ดูต่อ ตอนใหม่ หมวดหมู่) แทนตารางแบบเรียบ';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'ที่อยู่ FlareSolverr หรือ Byparr (ไม่บังคับ)';

  @override
  String get cloudflare_bypass_proxy_message =>
      'ปลายทาง FlareSolverr หรือ Byparr เว้นว่างเพื่อปิด';

  @override
  String get tap_zone_menu => 'เมนู';

  @override
  String get tap_zone_previous => 'ก่อนหน้า';

  @override
  String get tap_zone_next => 'ถัดไป';

  @override
  String get back_to_series => 'กลับไปที่เรื่อง';

  @override
  String get keyboard_shortcuts => 'แป้นพิมพ์ลัด';

  @override
  String get shortcut_previous_page => 'หน้าก่อนหน้า';

  @override
  String get shortcut_next_page => 'หน้าถัดไป';

  @override
  String get shortcut_toggle_bars => 'แสดงหรือซ่อนแถบ';

  @override
  String get shortcut_zoom_in => 'ซูมเข้า';

  @override
  String get shortcut_zoom_out => 'ซูมออก';

  @override
  String get shortcut_zoom_reset => 'พอดีหน้า';

  @override
  String get shortcut_wheel_zoom => 'ซูมด้วยเมาส์';

  @override
  String get mouse_wheel => 'ล้อเลื่อน';

  @override
  String get shortcut_leave => 'ออกจากหน้าอ่าน';

  @override
  String get shortcut_show => 'แสดงแป้นพิมพ์ลัดเหล่านี้';

  @override
  String get color_red => 'แดง';

  @override
  String get color_blue => 'น้ำเงิน';

  @override
  String get color_opacity => 'ความทึบ';

  @override
  String get volume_keys_paging => 'พลิกหน้าด้วยปุ่มเสียง';

  @override
  String get volume_keys_paging_ios =>
      'ระหว่างอ่าน ระดับเสียงจะถูกคงไว้ครึ่งหนึ่งเพื่อให้ใช้ได้ทั้งสองปุ่ม และกลับเป็นเหมือนเดิมเมื่อออก';

  @override
  String get volume_keys_inverted => 'สลับปุ่มเสียง';

  @override
  String get reader_orientation => 'การวางแนวหน้าจอ';

  @override
  String get orientation_free => 'ตามอุปกรณ์';

  @override
  String get orientation_portrait => 'แนวตั้ง';

  @override
  String get orientation_landscape => 'แนวนอน';

  @override
  String get screen_brightness => 'ความสว่างหน้าจอ';

  @override
  String get screen_brightness_system => 'ตามระบบ';

  @override
  String get shortcut_play_pause => 'เล่นหรือหยุดชั่วคราว';

  @override
  String shortcut_seek_back(int n) {
    return 'ย้อน $n วิ';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'ข้าม $n วิ';
  }

  @override
  String get shortcut_volume_up => 'เพิ่มเสียง';

  @override
  String get shortcut_volume_down => 'ลดเสียง';

  @override
  String get shortcut_mute => 'ปิดหรือเปิดเสียง';

  @override
  String shortcut_skip_intro(int n) {
    return 'ข้ามช่วงเปิด ($n วิ)';
  }

  @override
  String get shortcut_previous_frame => 'เฟรมก่อนหน้า';

  @override
  String get shortcut_next_frame => 'เฟรมถัดไป';

  @override
  String get shortcut_shaders => 'เชเดอร์ Anime4K';

  @override
  String get shortcut_shaders_off => 'ปิดเชเดอร์';

  @override
  String get autoplay_next => 'เล่นตอนถัดไปอัตโนมัติ';

  @override
  String get autoplay_next_file => 'เล่นไฟล์ถัดไปอัตโนมัติ';

  @override
  String get autoplay_next_file_info => 'ในหนังสือเสียง';

  @override
  String get next_file => 'ไฟล์ถัดไป';

  @override
  String get previous_file => 'ไฟล์ก่อนหน้า';

  @override
  String next_file_in(int seconds) {
    return 'ไฟล์ถัดไปใน $seconds วิ';
  }

  @override
  String get stay_on_this_file => 'อยู่ที่ไฟล์นี้';

  @override
  String get sleep_file_end => 'เมื่อจบไฟล์';

  @override
  String get file_ended_early => 'ไฟล์จบก่อนเวลา';

  @override
  String get audio_track => 'แทร็กเสียง';

  @override
  String track_number(int number) {
    return 'แทร็ก $number';
  }

  @override
  String skip_time(String time) {
    return 'ข้าม $time';
  }

  @override
  String get back_and_forward => 'ย้อนกลับและไปข้างหน้า';

  @override
  String cast_unplayable_file(String device) {
    return '$device เล่นไฟล์นี้ไม่ได้';
  }

  @override
  String cast_play_on(String device) {
    return 'เล่นบน $device';
  }

  @override
  String get subtitle_preview_sample => 'การเดินทางยังดำเนินต่อไป';

  @override
  String get text_style => 'สไตล์';

  @override
  String get code_editor => 'ตัวแก้ไขโค้ด';

  @override
  String get code_view_code => 'โค้ด';

  @override
  String get code_view_test => 'ทดสอบ';

  @override
  String get code_view_console => 'คอนโซล';

  @override
  String get code_function => 'ฟังก์ชัน';

  @override
  String get code_page => 'หน้า';

  @override
  String get code_query => 'คำค้นหา';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'รัน';

  @override
  String get code_executing => 'กำลังรัน…';

  @override
  String get code_no_result => 'ยังไม่มีผลลัพธ์';

  @override
  String get code_no_result_message => 'รันฟังก์ชันเพื่อดูว่าคืนค่าอะไร';

  @override
  String get code_console => 'คอนโซล';

  @override
  String get code_no_logs => 'ยังไม่มีบันทึก';

  @override
  String get tv_empty_anime_library => 'ชั้นหนังสืออนิเมะของคุณว่างเปล่า';

  @override
  String get tv_empty_anime_library_hint =>
      'เพิ่มอนิเมะจากหน้าเรียกดูเพื่อเติมหน้าแรก';

  @override
  String get browse_anime => 'เรียกดูอนิเมะ';

  @override
  String get no_episodes_yet => 'ยังไม่มีตอน';

  @override
  String get filler => 'ฟิลเลอร์';

  @override
  String get trailer => 'ตัวอย่าง';

  @override
  String get obsolete => 'ล้าสมัย';

  @override
  String get group_reading => 'การอ่าน';

  @override
  String get group_reading_watching => 'การอ่านและการดู';

  @override
  String get novel_reader => 'หน้าอ่านนิยาย';

  @override
  String get all_languages => 'ทุกภาษา';

  @override
  String get read_count => 'อ่านแล้ว';

  @override
  String get watched_count => 'ดูแล้ว';

  @override
  String get heard_count => 'ฟังแล้ว';

  @override
  String get unheard => 'ยังไม่ได้ฟัง';

  @override
  String get source_code_error_title => 'โค้ดของแหล่งนี้ไม่ทำงาน';

  @override
  String source_code_error_failed(String what) {
    return '$what ล้มเหลว: หน้าจอใช้ค่าสำรองเพื่อให้ใช้งานต่อได้';
  }

  @override
  String get copy_error => 'คัดลอก';

  @override
  String get error_copied => 'คัดลอกข้อผิดพลาดแล้ว';

  @override
  String get no_categories_yet => 'ยังไม่มีหมวดหมู่';

  @override
  String get no_categories_yet_message =>
      'จัดชั้นหนังสือของคุณเป็นหมวดหมู่ที่คุณตั้งชื่อและเรียงลำดับเอง';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'เปลี่ยนปุ่มของหน้าอ่านและตัวเล่น';

  @override
  String get shortcut_reset_all => 'รีเซ็ตแป้นพิมพ์ลัดทั้งหมด';

  @override
  String get shortcut_press_key => 'กดปุ่มเพื่อแทนปุ่มปัจจุบัน…';

  @override
  String shortcut_key_in_use(String action) {
    return 'ถูกใช้แล้วโดย: $action';
  }

  @override
  String get external_browser => 'เปิดลิงก์ภายนอกด้วย';

  @override
  String get system_default => 'ค่าเริ่มต้นของระบบ';

  @override
  String get no_browsers_detected => 'ไม่พบเบราว์เซอร์';

  @override
  String get on_this_device => 'ในอุปกรณ์นี้';

  @override
  String get local_tracking => 'ติดตามในอุปกรณ์นี้';

  @override
  String get local_tracking_desc =>
      'เก็บสถานะ ความคืบหน้า คะแนน และวันที่ของแต่ละเรื่องไว้ที่นี่โดยไม่ต้องมีบัญชี ไม่มีการส่งข้อมูลไปที่ใด เมื่อปิด ข้อมูลที่บันทึกไว้จะยังคงอยู่';

  @override
  String get track_add_one => 'อีกหนึ่ง';

  @override
  String get track_change_match => 'เชื่อมรายการอื่น';

  @override
  String get track_remove => 'หยุดติดตามที่นี่';

  @override
  String get track_remove_local_msg =>
      'สถานะ ความคืบหน้า คะแนน และวันที่จะถูกลบออกจากอุปกรณ์นี้';

  @override
  String update_from_repo(String repo) {
    return 'จาก $repo';
  }

  @override
  String get update_from_other_repo => 'อัปเดตจากที่เก็บอื่นหรือไม่';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name ติดตั้งจาก $origin เวอร์ชัน $version มาจาก $other เมื่อติดตั้งแล้ว $name จะรับการอัปเดตจาก $other ดำเนินการต่อเฉพาะเมื่อคุณเชื่อถือที่เก็บนั้น';
  }

  @override
  String get update_all_foreign => 'การอัปเดตบางรายการมาจากที่เก็บอื่น';

  @override
  String get update_all_foreign_msg =>
      'เมื่ออัปเดตแล้ว ส่วนขยายเหล่านี้จะรับการอัปเดตจากที่เก็บใหม่ รวมไว้เฉพาะเมื่อคุณเชื่อถือ';

  @override
  String get update_all_skip_foreign => 'เฉพาะจากที่เก็บเดิมของตัวเอง';

  @override
  String get device_sync => 'ซิงค์ระหว่างอุปกรณ์ของคุณ';

  @override
  String get device_sync_host_section => 'ใช้อุปกรณ์นี้เป็นโฮสต์';

  @override
  String get device_sync_host => 'โฮสต์การซิงค์บนอุปกรณ์นี้';

  @override
  String get device_sync_host_info =>
      'อุปกรณ์อื่นของคุณจะซิงค์กับอุปกรณ์นี้ผ่านเครือข่ายภายในหรือ Tailscale แบบเข้ารหัส และเฉพาะหลังจากจับคู่แล้วเท่านั้น เปิดแอปไว้บนอุปกรณ์นี้เพื่อให้อุปกรณ์อื่นซิงค์ได้';

  @override
  String device_sync_host_running(String port) {
    return 'กำลังรอการเชื่อมต่อที่พอร์ต $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'พอร์ต $taken ถูกใช้อยู่ ตอนนี้โฮสต์จึงรอการเชื่อมต่อที่พอร์ต $port อุปกรณ์ที่จับคู่แล้วจะพบโฮสต์อีกครั้งเมื่อกลับไปใช้พอร์ต $taken';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'ไม่สามารถเริ่มโฮสต์: $error';
  }

  @override
  String get device_sync_add_device => 'เพิ่มอุปกรณ์';

  @override
  String get device_sync_paired_devices => 'อุปกรณ์ที่จับคู่แล้ว';

  @override
  String get device_sync_no_paired => 'ยังไม่มีอุปกรณ์ที่จับคู่';

  @override
  String device_sync_paired_on(String date) {
    return 'จับคู่เมื่อ $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'ลบ $name ใช่ไหม?';
  }

  @override
  String get device_sync_forget_message =>
      'อุปกรณ์นี้จะหยุดยอมรับอุปกรณ์นั้นทันที สามารถจับคู่ใหม่ภายหลังด้วยคิวอาร์โค้ดใหม่';

  @override
  String get device_sync_join_section => 'เข้าร่วมโฮสต์';

  @override
  String get device_sync_join_info =>
      'จับคู่กับอุปกรณ์ที่โฮสต์การซิงค์ หรือกับเซิร์ฟเวอร์ซิงค์ของคุณเอง อุปกรณ์จะแสดงคิวอาร์โค้ดของตัวเองใน “เพิ่มอุปกรณ์”';

  @override
  String get device_sync_scan => 'สแกนคิวอาร์โค้ดของโฮสต์';

  @override
  String get device_sync_paste => 'วางลิงก์จับคู่';

  @override
  String get device_sync_link => 'ลิงก์จับคู่';

  @override
  String get device_sync_link_invalid => 'นี่ไม่ใช่ลิงก์จับคู่';

  @override
  String get device_sync_pair => 'จับคู่';

  @override
  String get device_sync_link_title => 'จับคู่กับอุปกรณ์นี้ไหม';

  @override
  String device_sync_link_message(String host) {
    return 'ชั้นหนังสือ ประวัติ และการตั้งค่าของคุณจะถูกแชร์กับ $host จับคู่กับอุปกรณ์ของคุณเองเท่านั้น';
  }

  @override
  String history_sync_trouble(String date) {
    return 'การซิงค์ใช้งานไม่ได้ตั้งแต่ $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter หน้า $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter หน้า $page จาก $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter อ่านแล้ว';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter ดูแล้ว';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter ถัดไป: $next';
  }

  @override
  String n_new(int count) {
    return 'ใหม่ $count';
  }

  @override
  String next_named(String name) {
    return 'ถัดไป: $name';
  }

  @override
  String get upcoming => 'กำลังจะมา';

  @override
  String get tomorrow => 'พรุ่งนี้';

  @override
  String get upcoming_episode => 'ตอนใหม่';

  @override
  String get upcoming_chapter => 'ตอนใหม่';

  @override
  String release_out_not_at(String source) {
    return 'ออกแล้ว แต่ยังไม่มีใน $source';
  }

  @override
  String get release_looking => 'กำลังค้นหา…';

  @override
  String get release_not_there => 'ยังไม่มี';

  @override
  String get release_there => 'มีแล้ว';

  @override
  String get release_other_sources => 'แหล่งอื่น';

  @override
  String get release_no_other_source => 'ไม่มีในแหล่งอื่น';

  @override
  String get nothing_upcoming => 'ยังไม่มีรายการที่คาดว่าจะมา';

  @override
  String get nothing_that_day => 'ไม่มีอะไรในวันนั้น';

  @override
  String get show_all_days => 'แสดงทุกวัน';

  @override
  String get no_fixed_day => 'ไม่มีวันแน่นอน';

  @override
  String get no_dates_known => 'ยังไม่ทราบวันที่';

  @override
  String get around_this_day => 'ราววันดังกล่าว';

  @override
  String last_on(String date) {
    return 'ล่าสุด $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$firstและ$second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ประมาณทุก $n วัน',
      one: 'ประมาณทุกวัน',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ประมาณทุก $n สัปดาห์',
      one: 'ประมาณทุกสัปดาห์',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ประมาณทุก $n เดือน',
      one: 'ประมาณทุกเดือน',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'ตอนใหม่มาเมื่อไร';

  @override
  String get when_new_chapters => 'ตอนใหม่มาเมื่อไร';

  @override
  String get release_worked_out => 'ให้แอปคำนวณเอง';

  @override
  String release_weekly(String day) {
    return 'ทุก$day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days เวลา $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when จาก$source';
  }

  @override
  String release_from_only(String source) {
    return 'จาก$source';
  }

  @override
  String release_calendar(String name) {
    return 'ปฏิทินของ $name';
  }

  @override
  String release_next(String list) {
    return 'ถัดไป: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number ในวันที่ $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, คาดจาก$count ตอนล่าสุด มี $kept ตอนที่มาตรงวัน';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, คาดจาก$count บทล่าสุด มี $kept ตอนที่มาตรงวัน';
  }

  @override
  String get release_chosen => 'ในวันที่ฉันเลือก';

  @override
  String get release_none => 'ไม่มีมาอีกแล้ว';

  @override
  String get release_none_info => 'นำออกจาก “กำลังจะมา” และไม่ตรวจหาของใหม่อีก';

  @override
  String get release_time => 'เวลา';

  @override
  String get release_any_time => 'เวลาใดก็ได้';

  @override
  String get release_how_often => 'ความถี่';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n สัปดาห์',
      one: 'ทุกสัปดาห์',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'ทุก $n สัปดาห์ใน$day';
  }

  @override
  String release_every_month(int n) {
    return 'ทุกเดือนวันที่ $n';
  }

  @override
  String release_about(String time) {
    return 'ประมาณ $time';
  }

  @override
  String get release_seems_over => 'คาดว่าจะไม่มีมาอีก';

  @override
  String get device_sync_pairing => 'กำลังจับคู่… ยอมรับอุปกรณ์นี้บนโฮสต์';

  @override
  String get device_sync_paired => 'จับคู่กับโฮสต์แล้ว';

  @override
  String get device_sync_wrong_code =>
      'รหัสไม่ถูกต้อง แสดงคิวอาร์โค้ดใหม่บนโฮสต์แล้วลองอีกครั้ง';

  @override
  String get device_sync_refused => 'โฮสต์ปฏิเสธอุปกรณ์นี้ หรือรหัสหมดอายุแล้ว';

  @override
  String get device_sync_closed =>
      'ขณะนี้โฮสต์ไม่รับอุปกรณ์ใหม่ แสดงคิวอาร์โค้ดใหม่บนโฮสต์แล้วลองอีกครั้ง';

  @override
  String get device_sync_closed_by_codes =>
      'ปิดการจับคู่แล้วหลังจากใส่รหัสผิดห้าครั้ง';

  @override
  String get device_sync_code_expired => 'รหัสนี้หมดอายุแล้ว';

  @override
  String get device_sync_new_code => 'รหัสใหม่';

  @override
  String get device_sync_unreachable =>
      'ไม่สามารถเชื่อมต่อโฮสต์ได้ อุปกรณ์ทั้งสองต้องอยู่ในเครือข่ายเดียวกัน';

  @override
  String get device_sync_invite_info =>
      'บนอุปกรณ์อีกเครื่อง เปิด การตั้งค่า → สำรองข้อมูลและซิงค์ → การซิงค์ → จับคู่กับอุปกรณ์หรือเซิร์ฟเวอร์ แล้วสแกนโค้ดนี้หรือวางลิงก์ ใช้ได้ครั้งเดียว ภายใน 5 นาที';

  @override
  String get device_sync_copy_link => 'คัดลอกลิงก์';

  @override
  String get device_sync_link_copied => 'คัดลอกลิงก์แล้ว';

  @override
  String get device_sync_no_network =>
      'อุปกรณ์นี้ไม่ได้อยู่ในเครือข่ายภายใน จึงไม่มีอุปกรณ์อื่นเชื่อมต่อได้';

  @override
  String get device_sync_allow_title => 'อนุญาตอุปกรณ์นี้ไหม?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\" ต้องการซิงค์กับอุปกรณ์นี้ อนุญาตเฉพาะเมื่อเป็นอุปกรณ์ของคุณ';
  }

  @override
  String get device_sync_allow => 'อนุญาต';

  @override
  String get device_sync_deny => 'ปฏิเสธ';

  @override
  String get device_sync_switch_title =>
      'เปลี่ยนสิ่งที่อุปกรณ์นี้ซิงค์ด้วยไหม?';

  @override
  String device_sync_switch_message(String server) {
    return 'อุปกรณ์นี้จะหยุดซิงค์กับ $server ไม่มีอะไรถูกลบ ทั้งที่นี่และที่นั่น';
  }

  @override
  String device_sync_with_host(String server) {
    return 'ซิงค์กับโฮสต์ที่ $server';
  }

  @override
  String get device_sync_with_this_device => 'ซิงค์กับโฮสต์ของอุปกรณ์นี้';

  @override
  String get device_sync_leave => 'หยุดซิงค์กับโฮสต์';

  @override
  String get stop_syncing => 'หยุดซิงค์';

  @override
  String get device_sync_stop_host_title => 'หยุดโฮสต์ไหม?';

  @override
  String get stop_hosting => 'หยุดเป็นโฮสต์';

  @override
  String get device_sync_stop_host_message =>
      'อุปกรณ์อื่นของคุณจะซิงค์ไม่ได้จนกว่าจะเปิดอีกครั้ง ข้อมูลที่โฮสต์เก็บไว้ยังคงอยู่บนอุปกรณ์นี้';

  @override
  String get device_sync_scan_hint => 'เล็งกล้องไปที่คิวอาร์โค้ดบนโฮสต์';

  @override
  String get device_sync_no_camera => 'ใช้กล้องที่นี่ไม่ได้';

  @override
  String get device_sync_camera_off => 'ปิดการเข้าถึงกล้องอยู่';

  @override
  String sync_refused(String what) {
    return 'การซิงค์ถูกปฏิเสธเนื่องจาก $what อัปเดต Tabiyomi และเซิร์ฟเวอร์ซิงค์ แล้วลองอีกครั้ง';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'รายการเหล่านี้ยาวเกินกว่าจะซิงค์และถูกข้ามไป: $items';
  }

  @override
  String get missing_chapters_title => 'ตอนที่ขาดหายไป';

  @override
  String get missing_episodes_title => 'ตอนที่ขาดหายไป';

  @override
  String get missing_chapters_info =>
      'ไม่มีตอนใดของเรื่องนี้ที่มีหมายเลขเหล่านี้ แหล่งที่มาอาจไม่มี หรืออาจใช้หมายเลขต่างออกไป';

  @override
  String get missing_episodes_info =>
      'ไม่มีตอนใดของเรื่องนี้ที่มีหมายเลขเหล่านี้ แหล่งที่มาอาจไม่มี หรืออาจใช้หมายเลขต่างออกไป';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตอนที่ $numbers ขาดหายไป',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'ตอนถัดไปคือ $chapter';
  }

  @override
  String get warn_missing_chapters => 'เตือนเมื่อมีตอนที่ขาดหายไป';

  @override
  String get warn_missing_chapters_subtitle =>
      'ก่อนไปตอนถัดไป ให้แจ้งว่าจะข้ามตอนหมายเลขใดบ้าง';

  @override
  String get danmaku => 'ดันมาคุ';

  @override
  String get danmaku_failed => 'โหลดความคิดเห็นไม่ได้ แตะเพื่อลองอีกครั้ง';

  @override
  String get show_danmaku => 'แสดงดันมาคุ';

  @override
  String get show_danmaku_subtitle =>
      'ความคิดเห็นลอยจากแหล่งที่มาหรือเว็บไซต์อื่น';

  @override
  String get danmaku_outline => 'เส้นขอบ';

  @override
  String get danmaku_outline_none => 'ไม่มี';

  @override
  String get danmaku_size => 'ขนาด';

  @override
  String get danmaku_area => 'พื้นที่';

  @override
  String get danmaku_density => 'ความหนาแน่น';

  @override
  String get danmaku_hide_spam => 'ซ่อนสแปม';

  @override
  String get danmaku_hide_types => 'ซ่อนประเภทความคิดเห็น';

  @override
  String get danmaku_scrolling => 'เลื่อน';

  @override
  String get danmaku_top => 'ด้านบน';

  @override
  String get danmaku_bottom => 'ด้านล่าง';

  @override
  String get danmaku_repeats => 'ข้อความซ้ำ';

  @override
  String get include_danmaku => 'รวมดันมาคุด้วย';

  @override
  String get downloading_file => 'กำลังดาวน์โหลดไฟล์…';

  @override
  String get file_not_downloaded =>
      'ดาวน์โหลดไฟล์ไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String book_file_missing(String folder) {
    return 'ไม่มีไฟล์ใน “$folder” ไฟล์ถูกย้าย เปลี่ยนชื่อ หรือลบแล้ว';
  }

  @override
  String local_title_missing(String folder) {
    return 'ไม่มีไฟล์ของเรื่องนี้ใน “$folder” ไฟล์ถูกย้าย เปลี่ยนชื่อ หรือลบแล้ว ความคืบหน้าของคุณยังอยู่';
  }

  @override
  String get local_missing_badge => 'หายไป';

  @override
  String get add_new_books_to => 'เพิ่มหนังสือใหม่ไปที่';

  @override
  String get keep_books_downloaded_tip =>
      'หนังสือใน iCloud Drive อาจถูกนำออกจากอุปกรณ์นี้เพื่อประหยัดพื้นที่ และดาวน์โหลดใหม่เมื่อเปิด หากต้องการเก็บไว้ในเครื่อง ให้แตะโฟลเดอร์ค้างในแอปไฟล์ แล้วเลือก “เก็บการดาวน์โหลดไว้”';

  @override
  String book_not_added(String folder) {
    return 'เข้าถึง “$folder” ไม่ได้ จึงไม่ได้เพิ่มอะไร เลือกโฟลเดอร์อีกครั้งในการตั้งค่า การดาวน์โหลดและพื้นที่เก็บข้อมูล';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'ไม่มีบนอุปกรณ์นี้: ยังไม่ได้ตั้งค่าโฟลเดอร์ “$folder” ที่นี่ เพิ่มโฟลเดอร์ที่มีหนังสือนี้แล้วจะเปิดได้';
  }

  @override
  String get book_still_downloading =>
      'iCloud ยังดาวน์โหลดไฟล์อยู่ ลองอีกครั้งในอีกสักครู่';

  @override
  String get local_icloud_download_failed =>
      'iCloud ดาวน์โหลดหนังสือเล่มนี้ไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String book_downloading(String name, String size) {
    return 'กำลังดาวน์โหลด $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'กำลังดาวน์โหลด $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'ไม่รองรับหนังสือแบบ $format: $message';
  }

  @override
  String get set_up_folders => 'ตั้งค่าโฟลเดอร์';

  @override
  String get repick_folder => 'เลือกโฟลเดอร์ใหม่';

  @override
  String book_already_there(String names) {
    return 'มีอยู่ในโฟลเดอร์หนังสือแล้ว: $names';
  }

  @override
  String get import_volumes_title => 'เป็นหลายเล่มของเรื่องเดียวกันไหม';

  @override
  String import_volumes_msg(int count, String name) {
    return 'ไฟล์ $count ไฟล์นี้ดูเหมือนเป็นหลายเล่มของ “$name” จะเพิ่มเป็นเรื่องเดียว หรือแยกเป็นหนังสือคนละเล่ม';
  }

  @override
  String get import_volumes_one => 'เรื่องเดียว';

  @override
  String get import_volumes_separate => 'แยกเล่ม';

  @override
  String delete_local_files_msg(String files) {
    return '$files จะถูกลบออกจากโฟลเดอร์ หายไปจากทุกอุปกรณ์ที่ใช้โฟลเดอร์ร่วมกัน และเลิกทำไม่ได้';
  }

  @override
  String get added_to_library => 'เพิ่มไปที่ชั้นหนังสือแล้ว';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพิ่มหนังสือแล้ว $count เล่ม',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'กำลังเพิ่ม $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'เปิด $name ไม่ได้: $reason';
  }

  @override
  String get pick_folder_hint =>
      'ในหน้าต่างเลือก ให้เข้าไปในโฟลเดอร์ที่ต้องการ แล้วแตะ “เปิด”';

  @override
  String get folders_unavailable => 'การติดตั้งนี้เลือกโฟลเดอร์ไม่ได้';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'บริการเซ็นแอปของคุณเซ็น Tabiyomi เป็น $signed แต่ ID ของแอปเองคือ $bundle iOS ยอมให้แอปเปิดโฟลเดอร์และไฟล์จากตำแหน่งเดิมเมื่อทั้งสองตรงกันเท่านั้น จึงเลือกโฟลเดอร์ไม่ได้ และเปิดหนังสือจากแอปไฟล์ด้วย Tabiyomi ไม่สำเร็จ ให้ใส่หนังสือในโฟลเดอร์ของ Tabiyomi เองแทน (ไฟล์ › บน iPhone ของฉัน › Tabiyomi › local) ซึ่งแอปอ่านเอง หรือเพิ่มด้วยการนำเข้า';
  }

  @override
  String get show_in_files => 'แสดงในแอปไฟล์';

  @override
  String get remove_from_library => 'นำออกจากชั้นหนังสือ';

  @override
  String get delete_file_everywhere => 'ลบไฟล์ทุกที่';

  @override
  String local_files_not_deleted(String titles) {
    return 'ลบบางไฟล์ไม่ได้ รายการเหล่านี้จึงยังอยู่ในชั้นหนังสือ: $titles';
  }

  @override
  String get keep_on_this_device => 'เก็บไว้ในอุปกรณ์นี้';

  @override
  String get also_delete_downloads => 'ลบไฟล์ที่ดาวน์โหลดไว้ด้วย';

  @override
  String get backup_restored => 'กู้คืนข้อมูลสำรองแล้ว';

  @override
  String get app_lock_turned_off_no_passcode =>
      'ล็อกแอปปิดอยู่: อุปกรณ์นี้ไม่มีรหัสผ่านหรือไบโอเมตริกสำหรับปลดล็อกแล้ว';

  @override
  String get photos_access_denied =>
      'Tabiyomi ไม่ได้รับอนุญาตให้เพิ่มลงในรูปภาพ อนุญาตได้ที่ การตั้งค่า > ความเป็นส่วนตัวและความปลอดภัย > รูปภาพ';

  @override
  String get picture_not_saved => 'บันทึกภาพไม่ได้';

  @override
  String get picture_not_available => 'ภาพยังโหลดไม่เสร็จ';

  @override
  String get downloads_stay_where_they_are =>
      'ไฟล์ที่ดาวน์โหลดไว้แล้วยังอยู่ในโฟลเดอร์เดิม แอปยังค้นหาและลบจากที่นั่นได้ตราบที่โฟลเดอร์ยังอยู่ การดาวน์โหลดใหม่จะไปที่โฟลเดอร์ใหม่';

  @override
  String get mark_previous_as_read => 'ทำเครื่องหมายก่อนหน้าว่าอ่านแล้ว';

  @override
  String get already_downloaded_or_queued => 'ดาวน์โหลดแล้วหรืออยู่ในคิว';

  @override
  String get no_unread_to_download => 'ไม่มีตอนที่ยังไม่อ่านให้ดาวน์โหลด';

  @override
  String get no_unwatched_to_download => 'ไม่มีตอนที่ยังไม่ดูให้ดาวน์โหลด';

  @override
  String get no_chapters => 'ไม่มีตอน';

  @override
  String get no_episodes => 'ไม่มีตอน';

  @override
  String get no_chapters_match_filters => 'ไม่มีรายการตรงกับตัวกรอง';

  @override
  String get clear_filters => 'ล้างตัวกรอง';

  @override
  String get pull_to_refresh_chapters => 'ดึงลงเพื่อถามแหล่งที่มาอีกครั้ง';

  @override
  String get device_sync_invite_failed =>
      'เปิดการจับคู่ไม่ได้ ตรวจสอบว่าอุปกรณ์นี้เป็นโฮสต์ แล้วลองอีกครั้ง';

  @override
  String tracker_update_pending(String tracker) {
    return 'อัปเดต $tracker ไม่ได้ จะส่งใหม่เมื่อเปิดแอปหรือเครือข่ายกลับมา';
  }

  @override
  String get tracker_not_sent_yet =>
      'ยังไม่ได้ส่งความคืบหน้า จะส่งใหม่เมื่อเปิดแอปหรือเครือข่ายกลับมา';

  @override
  String tracker_login_failed(String tracker) {
    return 'ลงชื่อเข้าใช้ $tracker ไม่ได้ ลองอีกครั้ง';
  }

  @override
  String get shelf_search_results => 'ผลการค้นหา';

  @override
  String get shelf_continue_watching_series => 'ดูซีรีส์ต่อ';

  @override
  String get shelf_continue_watching_movies => 'ดูภาพยนตร์ต่อ';

  @override
  String get shelf_watchlist_series => 'ซีรีส์ที่จะดู';

  @override
  String get shelf_watchlist_movies => 'ภาพยนตร์ที่จะดู';

  @override
  String get shelf_trending_series => 'ซีรีส์มาแรง';

  @override
  String get shelf_trending_movies => 'ภาพยนตร์มาแรง';

  @override
  String get shelf_popular_series => 'ซีรีส์ยอดนิยม';

  @override
  String get shelf_popular_movies => 'ภาพยนตร์ยอดนิยม';

  @override
  String get shelf_top_series => 'ซีรีส์ยอดเยี่ยมตลอดกาล';

  @override
  String get shelf_top_movies => 'ภาพยนตร์ยอดเยี่ยมตลอดกาล';

  @override
  String get shelf_airing_series => 'ซีรีส์ที่กำลังฉาย';

  @override
  String get shelf_airing_anime => 'อนิเมะที่กำลังฉาย';

  @override
  String get shelf_popular_anime => 'อนิเมะยอดนิยม';

  @override
  String get shelf_upcoming_anime => 'อนิเมะที่กำลังจะมา';

  @override
  String get shelf_latest_anime => 'อนิเมะล่าสุด';

  @override
  String get shelf_best_rated_anime => 'อนิเมะคะแนนสูงสุด';

  @override
  String get shelf_trending_anime => 'อนิเมะมาแรง';

  @override
  String get shelf_continue_reading => 'อ่านต่อ';

  @override
  String get shelf_popular_manga => 'มังงะยอดนิยม';

  @override
  String get shelf_top_manga => 'มังงะยอดเยี่ยม';

  @override
  String get shelf_top_manhwa => 'มันฮวายอดเยี่ยม';

  @override
  String get shelf_top_manhua => 'มั่นฮว่ายอดเยี่ยม';

  @override
  String get shelf_upcoming_manga => 'มังงะที่กำลังจะมา';

  @override
  String get shelf_trending_manga => 'มังงะมาแรง';

  @override
  String get shelf_latest_manga => 'มังงะล่าสุด';

  @override
  String get shelf_best_rated_manga => 'มังงะคะแนนสูงสุด';

  @override
  String get shelf_trending_novels => 'นิยายมาแรง';

  @override
  String get shelf_popular_novels => 'นิยายยอดนิยม';

  @override
  String get shelf_best_rated => 'คะแนนสูงสุด';

  @override
  String get shelf_most_read => 'อ่านมากที่สุด';

  @override
  String repositories_not_read(String names) {
    return 'อ่านไม่ได้: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'ส่วนขยายที่อัปเดตแล้ว: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'อัปเดตไม่ได้: $names';
  }

  @override
  String get pull_to_refresh_extensions => 'ดึงลงเพื่ออ่านที่เก็บอีกครั้ง';

  @override
  String get check_for_extension_updates_subtitle =>
      'อ่านที่เก็บเมื่อเปิดแอป ดึงลงในแท็บส่วนขยายเพื่ออ่านตอนนี้';

  @override
  String get android_proxy_description =>
      'ไม่บังคับ: ที่อยู่ของอุปกรณ์ที่รัน M-Extension-Server เพื่อรันส่วนขยาย Mihon ที่นั่น';

  @override
  String get delete_cookies_message =>
      'การนี้จะออกจากระบบเว็บไซต์ของแหล่งที่มานี้ในแอป';

  @override
  String get uninstall_extension_detail =>
      'การตั้งค่าและการลงชื่อเข้าใช้จะถูกลบ เรื่องในชั้นหนังสือยังอยู่';

  @override
  String get needs_page_tap_zones =>
      'เปิด “แตะด้านข้างเพื่อพลิกหน้า” เพื่อใช้ตัวเลือกนี้';

  @override
  String get auto_library_update_when =>
      'ตรวจหาตอนใหม่ในชั้นหนังสือเมื่อเปิดแอปหรือกลับมาที่แอป หลังผ่านไปตามเวลานี้ ไม่ทำงานขณะปิดแอป';

  @override
  String get user_agent_reset_hint => 'เว้นว่างไว้เพื่อกลับไปใช้ค่าเริ่มต้น';

  @override
  String get paused => 'หยุดชั่วคราว';

  @override
  String get queued => 'อยู่ในคิว';

  @override
  String get download_empty_chapter => 'แหล่งที่มาส่งตอนที่ว่างเปล่ามา';

  @override
  String get drag_to_reorder => 'ลากเพื่อจัดลำดับ';

  @override
  String get bar_mark_read => 'อ่านแล้ว';

  @override
  String get bar_mark_unread => 'ยังไม่อ่าน';

  @override
  String get bar_mark_seen => 'ดูแล้ว';

  @override
  String get bar_mark_unseen => 'ยังไม่ดู';

  @override
  String get bar_mark_previous => 'ก่อนหน้า';

  @override
  String get bar_unbookmark => 'ลบบุ๊กมาร์ก';

  @override
  String get bar_buttons_title => 'ปุ่มบนแถบ';

  @override
  String get bar_buttons_help =>
      'ลากเพื่อเปลี่ยนลำดับ ปุ่มที่ปิดไว้จะอยู่ใน ⋮ ด้านบน';

  @override
  String get bar_buttons_help_player =>
      'ลากเพื่อเปลี่ยนลำดับ ปุ่มที่ปิดไว้จะอยู่ในการตั้งค่า';

  @override
  String get bar_buttons_help_remote =>
      'ใช้ปุ่มลูกศรเพื่อเปลี่ยนลำดับ ปุ่มที่ปิดไว้จะอยู่ใน ⋮ ด้านบน';

  @override
  String get bar_names => 'ชื่อใต้ปุ่ม';

  @override
  String get bar_names_info => 'ในหน้าอ่านและตัวเล่น';

  @override
  String get bar_always_there => 'แสดงเสมอ';

  @override
  String get bar_pages => 'หน้า';

  @override
  String get bar_mode => 'โหมด';

  @override
  String get bar_crop => 'ตัดขอบ';

  @override
  String get bar_double => 'หน้าคู่';

  @override
  String get bar_save_page => 'จัดเก็บหน้านี้';

  @override
  String get bar_web => 'เว็บ';

  @override
  String reader_read_from(String group) {
    return 'อ่านจาก $group';
  }

  @override
  String get reader_read_copy => 'อ่านอีกฉบับ';

  @override
  String get delete_all_downloads => 'ลบไฟล์ดาวน์โหลดทั้งหมด';

  @override
  String get delete_all_downloads_message =>
      'ทุกตอนที่ดาวน์โหลดไว้จะถูกลบจากอุปกรณ์นี้ และล้างคิวดาวน์โหลด เรื่องต่างๆ ยังอยู่ในชั้นหนังสือ';

  @override
  String get downloads_deleted => 'ลบไฟล์ดาวน์โหลดแล้ว';

  @override
  String get local_folders_read => 'อ่านโฟลเดอร์ในเครื่องใหม่แล้ว';

  @override
  String local_folder_overlap(String name) {
    return 'ซ้อนทับกับ $name ซึ่งเพิ่มไว้แล้ว';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'เข้าถึง $name ได้อีกครั้งแล้ว';
  }

  @override
  String get local_folder_cant_reach => 'เข้าถึงไม่ได้';

  @override
  String get local_folder_access_lost => 'สิทธิ์เข้าถึงหายไป';

  @override
  String get local_folder_repick => 'เลือกใหม่';

  @override
  String get local_folder_change_location => 'เปลี่ยนตำแหน่ง';

  @override
  String get remove_local_folder => 'นำโฟลเดอร์ออก';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เรื่อง',
      zero: 'ไม่มีเรื่องใด',
    );
    return 'ไฟล์ของคุณยังอยู่ที่เดิม $_temp0จะถูกซ่อนจนกว่าจะเพิ่มโฟลเดอร์อีกครั้ง';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'ทั้งหมด';

  @override
  String get local_empty_no_folder => 'ยังไม่มีโฟลเดอร์';

  @override
  String get local_empty_no_folder_msg =>
      'เพิ่มโฟลเดอร์ที่มีหนังสือ มังงะ หรืออนิเมะของคุณ หรือเปิดไฟล์จากแอปไฟล์';

  @override
  String get local_empty_no_titles => 'ไม่พบอะไรในโฟลเดอร์ของคุณ';

  @override
  String get local_formats_novel =>
      'หนังสืออ่านจากไฟล์ EPUB, MOBI, AZW3, FB2 และ TXT: ไฟล์เดี่ยว หรือหนึ่งโฟลเดอร์ต่อหนึ่งเรื่อง';

  @override
  String get local_formats_novel_no_web =>
      'หนังสืออ่านจากไฟล์ EPUB และ TXT: ไฟล์เดี่ยว หรือหนึ่งโฟลเดอร์ต่อหนึ่งเรื่อง ไม่รองรับ MOBI, AZW3 และ FB2';

  @override
  String get local_formats_manga =>
      'หนึ่งเรื่องคือหนึ่งโฟลเดอร์ของตอน: โฟลเดอร์รูปภาพ หรือไฟล์ CBZ, ZIP, CBT และ TAR รูปภาพเป็น JPG, PNG และ WebP';

  @override
  String get local_formats_anime =>
      'หนึ่งเรื่องคือหนึ่งโฟลเดอร์ของไฟล์วิดีโอ (MP4, MKV, MOV, AVI, FLV, WMV หรือ MPEG) หรือไฟล์เสียง หนังสือเสียงแบบไฟล์เดียว (M4B, MP3, M4A, AAC, OGG, Opus หรือ FLAC) วางเดี่ยวๆ ก็ได้';

  @override
  String get local_book_in_icloud =>
      'หนังสือเล่มนี้ยังอยู่ใน iCloud และยังไม่มีบนอุปกรณ์นี้';

  @override
  String get local_book_in_icloud_short => 'อยู่ใน iCloud';

  @override
  String get local_book_cant_read => 'อ่านไม่ได้';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'อ่าน $name ไม่ได้: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles เรื่อง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders โฟลเดอร์',
    );
    return '$_temp0 ใน $_temp1';
  }

  @override
  String get local_source_empty => 'ยังไม่พบอะไร';

  @override
  String get local_title_gone => 'เรื่องนั้นไม่อยู่ในโฟลเดอร์ของคุณแล้ว';

  @override
  String local_folder_name_used(String name) {
    return 'มีโฟลเดอร์ชื่อ $name อยู่แล้ว';
  }

  @override
  String get local_folder_name_invalid => 'ชื่อห้ามมี / หรือ \\';

  @override
  String get details => 'รายละเอียด';

  @override
  String get sync_pair_again =>
      'โฮสต์ไม่รู้จักอุปกรณ์นี้แล้ว จับคู่อุปกรณ์กับโฮสต์อีกครั้งใน การตั้งค่า > สำรองข้อมูลและซิงค์';

  @override
  String get book_copy => 'คัดลอก';

  @override
  String get book_highlight => 'ไฮไลต์';

  @override
  String get book_note => 'โน้ต';

  @override
  String get book_go_to_note => 'ไปที่โน้ต';

  @override
  String get book_copied => 'คัดลอกแล้ว';

  @override
  String get book_lookup_copy_text => 'คัดลอกข้อความที่เลือก';

  @override
  String book_cannot_open(String message) {
    return 'เปิดหนังสือเล่มนี้ไม่ได้: $message';
  }

  @override
  String get book_cannot_open_now => 'ตอนนี้เปิดหนังสือเล่มนี้ไม่ได้';

  @override
  String get book_format_not_supported =>
      'ตัวอ่านของอุปกรณ์นี้เปิดได้เฉพาะหนังสือ EPUB และ TXT แปลงหนังสือเป็น EPUB เพื่ออ่านที่นี่';

  @override
  String get book_back => 'กลับ';

  @override
  String book_back_to_page(String page) {
    return 'กลับไปหน้า $page';
  }

  @override
  String get book_back_to_timer => 'กลับไปจุดที่เริ่มตั้งเวลา';

  @override
  String get bar_listen => 'ฟัง';

  @override
  String get bar_rotate => 'หมุน';

  @override
  String get bar_scroll => 'เลื่อน';

  @override
  String book_page(String page) {
    return 'หน้า $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'ตอน $number';
  }

  @override
  String get book_contents => 'สารบัญ';

  @override
  String get book_bookmarks => 'บุ๊กมาร์ก';

  @override
  String get book_highlights => 'ไฮไลต์';

  @override
  String get book_look => 'ธีมและการตั้งค่า';

  @override
  String book_page_of(String current, String total) {
    return '$current จาก $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'ตอน $current จาก $total';
  }

  @override
  String book_minutes_left(int count) {
    return 'เหลือ $count นาทีในตอนนี้';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือ $count หน้าในตอนนี้',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'เหลือ $time ในเล่ม';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours ชม. $minutes นาที';
  }

  @override
  String get book_status_cycle => 'แสดงความคืบหน้าแบบอื่น';

  @override
  String get book_highlight_deleted => 'ลบไฮไลต์แล้ว';

  @override
  String get book_bookmark_removed => 'นำบุ๊กมาร์กออกแล้ว';

  @override
  String get book_incognito_not_saved =>
      'โหมดไม่ระบุตัวตน: ไม่บันทึกไฮไลต์และโน้ต';

  @override
  String get book_underline => 'ขีดเส้นใต้';

  @override
  String get book_color_yellow => 'เหลือง';

  @override
  String get book_color_green => 'เขียว';

  @override
  String get book_color_blue => 'น้ำเงิน';

  @override
  String get book_color_pink => 'ชมพู';

  @override
  String get book_color_purple => 'ม่วง';

  @override
  String get book_search_previous => 'ผลลัพธ์ก่อนหน้า';

  @override
  String get book_search_next => 'ผลลัพธ์ถัดไป';

  @override
  String book_search_position(int current, int total) {
    return '$current จาก $total';
  }

  @override
  String get book_settings_reset => 'รีเซ็ตการตั้งค่าแล้ว';

  @override
  String get vocabulary_no_match => 'ไม่มีคำที่บันทึกไว้ตรงกัน';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลบ $count คำแล้ว',
      one: 'ลบคำแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'ส่งออก';

  @override
  String get book_no_bookmarks =>
      'ยังไม่มีบุ๊กมาร์ก แตะรูปบุ๊กมาร์กด้านบนเพื่อคั่นหน้า';

  @override
  String get book_no_highlights =>
      'ยังไม่มีไฮไลต์ เลือกข้อความเพื่อไฮไลต์หรือเพิ่มโน้ต';

  @override
  String get book_search_hint => 'ค้นหาในเล่มนี้';

  @override
  String book_go_to_page(String page) {
    return 'ไปที่หน้า $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'ไปที่ตอน $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ผลลัพธ์',
      zero: 'ไม่มีผลลัพธ์',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'พจนานุกรม iOS';

  @override
  String get book_translate_into => 'แปลเป็น';

  @override
  String get book_second_language => 'ภาษาที่สอง';

  @override
  String book_second_language_for(String language) {
    return 'สำหรับข้อความที่เป็น$languageอยู่แล้ว';
  }

  @override
  String get book_lookup => 'ค้นคำ';

  @override
  String get book_device_language => 'ภาษาของอุปกรณ์';

  @override
  String get book_lookup_speak => 'ฟังเสียง';

  @override
  String get book_lookup_save => 'บันทึกลงคลังคำศัพท์';

  @override
  String get book_lookup_saved => 'บันทึกลงคลังคำศัพท์แล้ว';

  @override
  String get book_lookup_known => 'บันทึกไว้แล้ว';

  @override
  String get book_lookup_saved_empty => 'บันทึกโดยไม่มีความหมาย';

  @override
  String get book_lookup_removed => 'นำออกจากคลังคำศัพท์แล้ว';

  @override
  String get book_lookup_try_part => 'ค้นเฉพาะบางส่วน:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'การแปล$languagesต้องดาวน์โหลดครั้งเดียว จากนั้นใช้แบบออฟไลน์ได้';
  }

  @override
  String get book_lookup_download => 'ดาวน์โหลด';

  @override
  String book_lookup_downloading(String languages) {
    return 'กำลังเตรียม$languagesสำหรับแปลบนอุปกรณ์นี้';
  }

  @override
  String book_lookup_same(String language) {
    return 'ข้อความนี้เป็น$languageอยู่แล้ว เลือกภาษาที่สองเพื่อแปลเป็นภาษานั้น';
  }

  @override
  String get book_lookup_search_languages => 'ค้นหาภาษา';

  @override
  String get book_lookup_on_device => 'บนอุปกรณ์นี้';

  @override
  String get book_lookup_recent => 'ล่าสุด';

  @override
  String get book_lookup_all => 'ทุกภาษา';

  @override
  String get book_chapter_slow => 'ตอนนี้ใช้เวลาโหลดนานเกินไป';

  @override
  String get book_lookup_instant => 'เปิดการ์ดทันทีเมื่อกดค้างที่คำ';

  @override
  String get book_lookup_edge => 'ตำแหน่งการ์ด';

  @override
  String get book_lookup_auto => 'อัตโนมัติ';

  @override
  String get book_lookup_top => 'ด้านบน';

  @override
  String get book_lookup_bottom => 'ด้านล่าง';

  @override
  String get book_lookup_to_top => 'ย้ายการ์ดไปด้านบน';

  @override
  String get book_lookup_to_bottom => 'ย้ายการ์ดไปด้านล่าง';

  @override
  String get book_lookup_in_sentence => 'ในประโยคนี้';

  @override
  String get book_lookup_ask_meaning => 'ถาม AI ว่าในที่นี้หมายถึงอะไร';

  @override
  String get book_lookup_find => 'ค้นหาในหนังสือเล่มนี้';

  @override
  String get book_lookup_remove => 'นำออกจากคลังคำศัพท์';

  @override
  String get book_translate => 'แปล';

  @override
  String get book_dictionary => 'พจนานุกรม';

  @override
  String get book_translator => 'ตัวแปล';

  @override
  String get book_lookup_translation => 'คำแปล';

  @override
  String get book_lookup_back => 'กลับ';

  @override
  String get book_pronunciation => 'การออกเสียง';

  @override
  String book_lookup_similar(String words) {
    return 'คล้ายกัน: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'ไม่มีพจนานุกรมใดมีคำว่า “$word”';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'ไม่มีคำว่า “$word” ใน $dictionary';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'เข้าถึง $dictionary ไม่ได้ ตรวจสอบการเชื่อมต่อของคุณ';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary ปฏิเสธคำขอ';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary ตอบกลับ แต่อ่านคำตอบไม่ได้';
  }

  @override
  String get book_offline_missing => 'ยังไม่มีพจนานุกรมออฟไลน์บนอุปกรณ์นี้';

  @override
  String book_lookup_phrase(String phrase) {
    return 'ค้นคำว่า $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name ต้องใช้คีย์ของคุณ เพิ่มได้ในหัวข้อตัวแปลของการตั้งค่าค้นคำ';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name ปฏิเสธคีย์$detail';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: คำขอมากเกินไป หรือใช้โควตาหมดแล้ว$detail';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'เข้าถึง $name ไม่ได้';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name ตอบกลับไม่ทันเวลา';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name แปล$languagesไม่ได้';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name แปลข้อความนี้ไม่ได้$detail';
  }

  @override
  String book_lookup_try(String name) {
    return 'ลอง $name';
  }

  @override
  String get book_lookup_not_saved => 'บันทึกคำไม่ได้';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge อังกฤษ–จีน';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'สองภาษา';

  @override
  String get book_dictionary_about_bing => 'สองภาษา มีตัวอย่าง';

  @override
  String get book_dictionary_about_cambridge_zh => 'สองภาษา สำหรับผู้เรียน';

  @override
  String get book_dictionary_about_offline => 'ออฟไลน์ สองภาษา';

  @override
  String get book_dictionary_about_cambridge => 'สำหรับผู้เรียน มีระดับคำ';

  @override
  String get book_dictionary_about_oxford => 'สำหรับผู้เรียน';

  @override
  String get book_dictionary_about_longman => 'สำหรับผู้เรียน';

  @override
  String get book_dictionary_about_google => 'คำจำกัดความสั้นๆ และคำพ้อง';

  @override
  String get book_dictionary_about_vocabulary => 'อธิบายด้วยคำง่ายๆ';

  @override
  String get book_dictionary_en => 'พจนานุกรมสำหรับภาษาอังกฤษ';

  @override
  String get book_dictionary_zh => 'พจนานุกรมสำหรับภาษาจีน';

  @override
  String get book_dictionaries => 'พจนานุกรม';

  @override
  String get book_dictionary_other => 'พจนานุกรมสำหรับภาษาอื่น';

  @override
  String get book_dictionaries_order_note =>
      'พจนานุกรมแรกที่เปิดไว้จะเป็นผู้ตอบ ถ้าไม่มีคำนั้นหรือเข้าถึงไม่ได้ อันที่เหลือจะตอบแทนตามลำดับนี้';

  @override
  String get book_offline_state_missing => 'ยังไม่ได้ดาวน์โหลด';

  @override
  String get book_lookup_card_settings => 'การ์ด';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'ไม่มีใน $dictionary จาก $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why จาก $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'ไม่มีคำตอบจาก $dictionaries';
  }

  @override
  String get book_lookup_none_on => 'ปิดพจนานุกรมสำหรับคำนี้ไว้ทั้งหมด';

  @override
  String get book_lookup_did_you_mean => 'คุณหมายถึง:';

  @override
  String get book_dictionary_about_apple => 'ของ Apple เปิดใช้ในการตั้งค่า iOS';

  @override
  String get book_dictionary_about_guifan => 'ภาษาจีนมาตรฐาน พร้อมภาษาอังกฤษ';

  @override
  String get book_dictionary_about_moedict => 'ของไต้หวัน มีคำเก่าด้วย';

  @override
  String get book_dictionary_about_hanying => 'สองภาษา';

  @override
  String get book_dictionary_about_cedict =>
      'ออฟไลน์ สองภาษา · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'สารานุกรม';

  @override
  String get book_dictionary_about_wiktionary => 'ฟรี หลายภาษา';

  @override
  String get book_lookup_google => 'ค้นหาบน Google';

  @override
  String get book_translator_apple => 'Apple แปลภาษา';

  @override
  String get book_translator_ai => 'โมเดล AI';

  @override
  String get book_translator_about_google => 'ฟรี ไม่ต้องใช้คีย์';

  @override
  String get book_translator_about_apple =>
      'บน iPhone เครื่องนี้: ข้อความไม่ออกจากเครื่อง';

  @override
  String get book_translator_about_deepl =>
      'คีย์ DeepL API ของคุณ แพ็กเกจฟรีใช้ได้ 500,000 อักขระต่อเดือน';

  @override
  String get book_translator_about_azure =>
      'คีย์ Azure Translator ของคุณ แพ็กเกจฟรีใช้ได้ 2 ล้านอักขระต่อเดือน';

  @override
  String get book_translator_about_ai =>
      'บริการเดียวกับถาม AI และบอกด้วยว่าคำนี้หมายถึงอะไรในบริบทนี้';

  @override
  String get book_translator_key => 'คีย์';

  @override
  String get book_translator_region => 'ภูมิภาค';

  @override
  String get book_translator_url => 'ที่อยู่ API';

  @override
  String get book_translator_model => 'โมเดล';

  @override
  String get book_translator_keys_stay =>
      'คีย์เก็บอยู่ในพื้นที่ปลอดภัยของอุปกรณ์นี้ ไม่มีการซิงค์ และมีเพียงข้อมูลสำรองที่ล็อกด้วยรหัสผ่านเท่านั้นที่พกไปได้';

  @override
  String get book_translator_show_key => 'แสดงคีย์';

  @override
  String get book_translator_hide_key => 'ซ่อนคีย์';

  @override
  String get book_translator_key_failed =>
      'เก็บคีย์บนอุปกรณ์นี้ไม่ได้ คีย์ใช้ได้จนกว่าจะปิดแอป';

  @override
  String get book_form_possessive => 'รูปแสดงความเป็นเจ้าของ';

  @override
  String get book_form_plural => 'รูปพหูพจน์';

  @override
  String get book_form_past => 'รูปอดีต';

  @override
  String get book_form_past_participle => 'รูปกริยาช่องที่สาม';

  @override
  String get book_form_ing => 'รูปกริยาเติม -ing';

  @override
  String get book_form_third => 'รูปบุรุษที่สามเอกพจน์';

  @override
  String get book_form_comparative => 'ขั้นกว่า';

  @override
  String get book_form_superlative => 'ขั้นสุด';

  @override
  String book_form_of(String kinds, String base) {
    return '$kindsของ $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'รูปหนึ่งของ $base';
  }

  @override
  String get book_lookup_more => 'เพิ่มเติม';

  @override
  String get book_lookup_less => 'ย่อ';

  @override
  String get book_offline_dictionary => 'พจนานุกรมออฟไลน์';

  @override
  String book_offline_delete_msg(String size) {
    return 'ลบพจนานุกรมออฟไลน์ไหม ต้องดาวน์โหลดใหม่ก่อนใช้อีกครั้ง ($size)';
  }

  @override
  String get book_offline_delete_failed => 'ลบพจนานุกรมไม่ได้';

  @override
  String book_offline_download(String size) {
    return 'ดาวน์โหลด ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'กำลังดาวน์โหลด… $percent%';
  }

  @override
  String get book_offline_failed => 'ดาวน์โหลดพจนานุกรมไม่ได้';

  @override
  String get book_auto_slower => 'ช้าลง';

  @override
  String get book_auto_faster => 'เร็วขึ้น';

  @override
  String book_auto_wpm(int words) {
    return '$words คำ/นาที';
  }

  @override
  String get book_translate_paragraphs => 'คำแปลใต้ย่อหน้า';

  @override
  String get book_translate_paragraphs_about =>
      'ใช้ตัวแปลที่เลือกไว้สำหรับค้นคำ';

  @override
  String get book_search_all_chapters => 'ค้นหาทุกตอน';

  @override
  String get book_search_opened_only =>
      'ค้นเฉพาะตอนที่ดาวน์โหลดแล้วและที่เคยเปิด ตอนที่เหลือจะดึงจากแหล่งที่มา';

  @override
  String get book_pictures => 'รูปภาพ';

  @override
  String book_picture_number(int number) {
    return 'รูปภาพ $number';
  }

  @override
  String get book_no_pictures => 'หนังสือเล่มนี้ไม่มีรูปภาพ';

  @override
  String get book_no_pictures_opened => 'ตอนที่เปิดแล้วไม่มีรูปภาพ';

  @override
  String get book_pictures_all_chapters => 'ดูในทุกตอน';

  @override
  String get book_pictures_opened_only =>
      'ดูเฉพาะตอนที่เปิดแล้ว ตอนที่เหลือต้องดึงจากแหล่งที่มา';

  @override
  String get book_show_in_book => 'แสดงในหนังสือ';

  @override
  String get vocabulary => 'คลังคำศัพท์';

  @override
  String get vocabulary_empty =>
      'คำที่คุณบันทึกจากการ์ดค้นคำในหนังสือจะแสดงที่นี่';

  @override
  String get vocabulary_go_to_place => 'ไปยังตำแหน่ง';

  @override
  String get vocabulary_book_gone => 'หนังสือเล่มนั้นไม่อยู่ในชั้นหนังสือแล้ว';

  @override
  String get vocabulary_all_books => 'หนังสือทั้งหมด';

  @override
  String get vocabulary_review => 'ทบทวน';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วันนี้ $count คำ',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'ไม่มีคำถึงกำหนด';

  @override
  String vocabulary_review_waits(String when) {
    return 'ไม่มีคำถึงกำหนด · ครั้งถัดไป: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'ครั้งถัดไป: $when';
  }

  @override
  String get vocabulary_when_later => 'ภายหลังในวันนี้';

  @override
  String get vocabulary_when_tomorrow => 'พรุ่งนี้';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วันนี้เหลือ $count คำ',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'แสดงคำตอบ';

  @override
  String get review_again => 'อีกครั้ง';

  @override
  String get review_hard => 'ยาก';

  @override
  String get review_good => 'ดี';

  @override
  String get review_easy => 'ง่าย';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'ของวันนี้ครบแล้ว';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทบทวนแล้ว $count คำ',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'อีกสิบคำ';

  @override
  String get anki_add => 'เพิ่มไปยัง Anki';

  @override
  String get anki_export => 'ส่งออกสำหรับ Anki';

  @override
  String get anki_added => 'เพิ่มไปยัง Anki แล้ว';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ส่งคำใหม่ $count คำ',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ส่ง $count คำไปยัง Anki แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'อัปเดตใน Anki แล้ว';

  @override
  String get anki_connect_missing =>
      'เปิด Anki ที่มีส่วนเสริม AnkiConnect เพื่อเพิ่มการ์ด';

  @override
  String get anki_mobile_missing => 'ติดตั้ง AnkiMobile เพื่อเพิ่มการ์ด';

  @override
  String anki_failed(String error) {
    return 'Anki ไม่รับการ์ด: $error';
  }

  @override
  String get anki_settings => 'การ์ด Anki';

  @override
  String get anki_button => 'การ์ดในแตะเดียว';

  @override
  String get anki_button_info => 'ปุ่มบนการ์ดคำจะเพิ่มลง Anki ทันที';

  @override
  String get anki_word_audio => 'เสียงคำ';

  @override
  String get anki_picture => 'รูปภาพ';

  @override
  String get anki_deck => 'สำรับ';

  @override
  String get anki_note_type => 'ประเภทโน้ต';

  @override
  String get anki_front_field => 'ฟิลด์ด้านหน้า';

  @override
  String get anki_back_field => 'ฟิลด์ด้านหลัง';

  @override
  String get anki_profile => 'โปรไฟล์ AnkiMobile (ไม่บังคับ)';

  @override
  String local_scan_failed(String error) {
    return 'อ่านโฟลเดอร์หนังสือของคุณไม่ได้: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'บันทึกชั้นหนังสือไม่ได้: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'หนังสือ $count เล่มยังอยู่ใน iCloud ตอนต่างๆ จะเข้ามาเมื่อใช้ Wi-Fi หรือเมื่อคุณเปิด',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'อ่าน $names ไม่ได้: ไฟล์เสียหายหรือล็อกด้วย DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'เปิด $names ไม่ได้: โฟลเดอร์อาจถูกย้าย หรือเข้าถึงไดรฟ์หรือ iCloud ของมันไม่ได้แล้ว';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'เปิด $names ไม่ได้: เข้าถึงโฟลเดอร์ไม่ได้แล้ว เลือกใหม่อีกครั้ง';
  }

  @override
  String get book_note_hint => 'เพิ่มโน้ต';

  @override
  String get book_finished => 'คุณอ่านจบแล้ว';

  @override
  String book_next(String name) {
    return 'ถัดไป: $name';
  }

  @override
  String get book_theme_auto => 'อัตโนมัติ';

  @override
  String get book_theme_white => 'ขาว';

  @override
  String get book_theme_paper => 'กระดาษ';

  @override
  String get book_theme_calm => 'สงบ';

  @override
  String get book_theme_focus => 'โฟกัส';

  @override
  String get book_theme_quiet => 'เงียบ';

  @override
  String get book_theme_night => 'กลางคืน';

  @override
  String get book_theme_custom => 'กำหนดเอง';

  @override
  String get book_font => 'แบบอักษร';

  @override
  String get book_font_original => 'ต้นฉบับ';

  @override
  String get book_font_zh => 'แบบอักษรสำหรับหนังสือจีน';

  @override
  String book_font_delete_msg(String size) {
    return 'ลบแบบอักษรนี้ไหม ต้องดาวน์โหลดใหม่ก่อนใช้อีกครั้ง ($size)';
  }

  @override
  String get book_font_failed => 'ดาวน์โหลดแบบอักษรไม่ได้';

  @override
  String get book_view => 'มุมมอง';

  @override
  String get book_view_books => 'มุมมองของหนังสือ';

  @override
  String get book_view_web => 'มุมมองของนิยายบนเว็บ';

  @override
  String get book_view_pages => 'หน้า';

  @override
  String get book_view_scroll => 'เลื่อน';

  @override
  String get book_stop_at_chapter_ends => 'หยุดเมื่อจบตอน';

  @override
  String get book_page_turn => 'การพลิกหน้า';

  @override
  String get book_turn_slide => 'สไลด์';

  @override
  String get book_turn_curl => 'ม้วนหน้า';

  @override
  String get book_turn_fade => 'เลือนจาง';

  @override
  String get book_turn_none => 'ไม่มี';

  @override
  String get book_two_pages => 'สองหน้าเคียงกันเมื่อจอกว้าง';

  @override
  String get book_taps => 'การแตะ';

  @override
  String get book_taps_margins => 'ขอบพลิกหน้า';

  @override
  String get book_taps_forward => 'สองข้างไปต่อ';

  @override
  String get book_taps_none => 'ปุ่มควบคุมเท่านั้น';

  @override
  String get book_layout => 'เลย์เอาต์';

  @override
  String get book_line_spacing => 'ระยะบรรทัด';

  @override
  String get book_as_book => 'ตามหนังสือ';

  @override
  String get book_margins => 'ระยะขอบ';

  @override
  String get book_line_length => 'ความยาวบรรทัด';

  @override
  String get book_character_spacing => 'ระยะตัวอักษร';

  @override
  String get book_word_spacing => 'ระยะคำ';

  @override
  String get book_paragraphs => 'ย่อหน้า';

  @override
  String get book_paragraphs_indent => 'เยื้อง';

  @override
  String get book_paragraphs_spaced => 'เว้นช่อง';

  @override
  String get book_justify => 'จัดข้อความเต็มแนว';

  @override
  String get book_hyphenate => 'ตัดคำด้วยยัติภังค์';

  @override
  String get book_bold => 'ตัวหนา';

  @override
  String get book_publisher_styles => 'รูปแบบของหนังสือ';

  @override
  String get book_horizontal_text => 'ข้อความแนวนอน';

  @override
  String get book_vertical_text => 'เขียนแนวตั้ง';

  @override
  String get book_marks => 'เครื่องหมาย';

  @override
  String get book_no_marks =>
      'ยังไม่มีที่ทำเครื่องหมายไว้ แตะที่คั่นหน้าด้านบน หรือเลือกข้อความเพื่อไฮไลต์';

  @override
  String get book_no_notes => 'ยังไม่มีบันทึก เลือกข้อความเพื่อเพิ่ม';

  @override
  String book_note_line(String note) {
    return 'บันทึก: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'หน้า $page จาก $total';
  }

  @override
  String get book_other_buttons => 'ปุ่มอื่น';

  @override
  String get book_jump_title => 'ไปที่';

  @override
  String get book_jump_page => 'หน้า';

  @override
  String get book_jump_chapter => 'บท';

  @override
  String get book_jump_percent => 'เปอร์เซ็นต์';

  @override
  String get book_line_guide => 'แถบนำบรรทัด';

  @override
  String get book_status_line => 'บรรทัดสถานะ';

  @override
  String get book_show_page => 'เลขหน้า';

  @override
  String get book_show_place => 'เลขหน้าหรือเลขตอน';

  @override
  String get book_show_pages_left => 'หน้าที่เหลือในตอน';

  @override
  String get book_show_time_left => 'เวลาที่เหลือในตอน';

  @override
  String get book_show_percent => 'เปอร์เซ็นต์ของเล่ม';

  @override
  String get book_read_aloud => 'อ่านออกเสียง';

  @override
  String get book_nothing_to_read => 'ไม่มีข้อความให้อ่านออกเสียงที่นี่';

  @override
  String get book_sleep_timer => 'ตั้งเวลาปิด';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get book_sleep_chapter_end => 'เมื่อจบตอน';

  @override
  String get sleep_episode_end => 'เมื่อจบตอน';

  @override
  String get sleep_timer_paused => 'หยุดโดยตัวตั้งเวลาปิด';

  @override
  String sleep_timer_again(String length) {
    return 'ตั้งเวลาปิดอีกครั้งแล้ว: $length';
  }

  @override
  String get sleep_time_left => 'เวลาที่เหลือ';

  @override
  String get sleep_set_for => 'ตั้งไว้';

  @override
  String get sleep_stops_at => 'หยุดเวลา';

  @override
  String sleep_stops_at_time(String time) {
    return 'หยุดเวลา $time';
  }

  @override
  String get sleep_or_at_end => 'หรือหยุดเมื่อจบ';

  @override
  String get sleep_this_chapter => 'บทนี้';

  @override
  String get sleep_this_file => 'ไฟล์นี้';

  @override
  String get sleep_this_episode => 'ตอนที่เล่นอยู่';

  @override
  String get sleep_the_book => 'เล่มนี้';

  @override
  String get sleep_whole_book => 'ทั้งเล่ม';

  @override
  String sleep_in(String time) {
    return 'อีก $time';
  }

  @override
  String get tts_back_to_voice => 'กลับไปที่ข้อความที่กำลังอ่าน';

  @override
  String get tts_voice_automatic => 'อัตโนมัติ';

  @override
  String get tts_voice_system => 'เสียงของระบบ';

  @override
  String get book_voice => 'เสียง';

  @override
  String get book_voice_premium => 'พรีเมียม';

  @override
  String get book_voice_enhanced => 'คุณภาพสูง';

  @override
  String get book_voice_download => 'รับเสียง Apple ที่ดีกว่า';

  @override
  String get book_voice_download_how =>
      'ออกจาก Tabiyomi แล้วเปิดการตั้งค่าของ iOS (รูปเฟืองสีเทา) จากนั้นไปที่ การช่วยการเข้าถึง › อ่านและพูด › เสียง เลือกภาษาแล้วดาวน์โหลดเสียงที่ระบุว่าคุณภาพสูงหรือพรีเมียม แล้วเสียงจะแสดงที่นี่';

  @override
  String get speech_rules => 'กฎการออกเสียง';

  @override
  String get speech_rules_empty =>
      'กฎจะแทนชื่อ คำ หรือคำอ่าน ด้วยเสียงที่ควรจะเป็น ก่อนที่เสียงใดๆ จะอ่าน';

  @override
  String get speech_rule_add => 'เพิ่มกฎ';

  @override
  String get speech_rule_edit => 'แก้ไขกฎ';

  @override
  String get speech_rule_find => 'ค้นหา';

  @override
  String get speech_rule_replace => 'ให้อ่านว่า';

  @override
  String get speech_rule_regex => 'นิพจน์ทั่วไป (regex)';

  @override
  String get speech_rule_sample => 'ประโยคตัวอย่าง';

  @override
  String get speech_rule_silent => 'ไม่อ่านออกเสียง';

  @override
  String speech_rule_sounds(String text) {
    return 'อ่านว่า: $text';
  }

  @override
  String get speech_rule_deleted => 'ลบกฎแล้ว';

  @override
  String get removed_from_library => 'นำออกจากชั้นหนังสือแล้ว';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นำ $count เรื่องออกจากชั้นหนังสือแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'นำออกจากชั้นหนังสือแล้ว รวมถึงไฟล์ที่นำเข้า';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทำเครื่องหมาย $count เรื่องว่าอ่านแล้ว',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทำเครื่องหมาย $count เรื่องว่ายังไม่อ่าน',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'ยังไม่มีอะไรในหมวดหมู่นี้';

  @override
  String get empty_category_hint =>
      'แตะเรื่องค้างไว้ในชั้นหนังสือเพื่อเลือก แล้วตั้งหมวดหมู่';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles เรื่อง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: 'ตอนใหม่ $chapters ตอนใน $_temp0',
      one: 'ตอนใหม่ 1 ตอน',
      zero: 'ไม่มีตอนใหม่',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles เรื่อง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: 'ตอนใหม่ $chapters ตอนใน $_temp0',
      one: 'ตอนใหม่ 1 ตอน',
      zero: 'ไม่มีตอนใหม่',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้าม $count เรื่องตามการตั้งค่าการอัปเดตของคุณ',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'ล้างข้อผิดพลาดการอัปเดตแล้ว';

  @override
  String get scale_type_fill_screen => 'เต็มจอ';

  @override
  String get scale_type_shrink => 'ย่อเท่านั้น';

  @override
  String get danmaku_outline_thin => 'บาง';

  @override
  String get danmaku_outline_thick => 'หนา';

  @override
  String get danmaku_no_outline => 'ไม่มีเส้นขอบ';

  @override
  String get player_finding_video => 'กำลังค้นหาวิดีโอ';

  @override
  String get player_other_servers => 'ลองเซิร์ฟเวอร์อื่น';

  @override
  String get player_release_to_cancel => 'ปล่อยเพื่อยกเลิก';

  @override
  String get player_video_failed => 'โหลดวิดีโอนี้ไม่สำเร็จ';

  @override
  String player_video_failed_from(String source) {
    return 'โหลดวิดีโอจาก $source ไม่สำเร็จ';
  }

  @override
  String get danmaku_no_limit => 'ไม่จำกัด';

  @override
  String get danmaku_white => 'สีขาวทั้งหมด';

  @override
  String get reload_chapter => 'โหลดตอนใหม่อีกครั้ง';

  @override
  String get downloads_disk_full =>
      'พื้นที่เก็บข้อมูลไม่พอ หยุดดาวน์โหลดชั่วคราว';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เข้าคิว $count ตอน การดาวน์โหลดหยุดชั่วคราว',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เข้าคิว $count ตอน การดาวน์โหลดหยุดชั่วคราว',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'สำรองข้อมูลล่าสุด';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: 'นิยาย $novels เรื่อง',
    );
    return 'ตอนนี้ในชั้นหนังสือมีมังงะ $manga เรื่อง อนิเมะ $anime เรื่อง และ$_temp0';
  }

  @override
  String get device_sync_leave_message =>
      'ไม่มีการลบอะไรทั้งฝั่งนี้และฝั่งโน้น สิ่งที่คุณลบที่นี่ระหว่างนั้นจะกลับมาถ้าอุปกรณ์นี้เข้าร่วมอีก';

  @override
  String get sync_between_devices => 'ระหว่างอุปกรณ์ของคุณ';

  @override
  String get sync_through_storage => 'ผ่านที่เก็บข้อมูลของคุณเอง';

  @override
  String get sync_pair_with => 'จับคู่กับอุปกรณ์หรือเซิร์ฟเวอร์';

  @override
  String get sync_pair_with_summary => 'สแกนโค้ดหรือวางลิงก์ของเครื่องนั้น';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return 'ให้เครื่องอื่นจับคู่กับ$_temp0เครื่องนี้';
  }

  @override
  String get sync_let_others_summary => 'เครื่องนี้เก็บคลังไว้ขณะเปิดแอป';

  @override
  String get webdav_summary => 'Nextcloud, NAS หรือเซิร์ฟเวอร์ของคุณเอง';

  @override
  String get webdav_address => 'ที่อยู่';

  @override
  String get webdav_address_invalid => 'นี่ไม่ใช่ที่อยู่';

  @override
  String get webdav_change => 'เปลี่ยนที่อยู่';

  @override
  String get webdav_connect => 'เชื่อมต่อ';

  @override
  String sync_with_name(String name) {
    return 'กับ $name';
  }

  @override
  String get sync_other_way => 'ซิงค์ด้วยวิธีอื่น';

  @override
  String get sync_stop_storage_message =>
      'ไม่มีอะไรถูกลบ ทั้งในเครื่องนี้และในที่เก็บ';

  @override
  String get storage_away => 'เข้าถึงที่เก็บข้อมูลไม่ได้';

  @override
  String get storage_away_help => 'ตรวจสอบการเชื่อมต่อและที่อยู่';

  @override
  String get storage_certificate => 'อุปกรณ์นี้ไม่เชื่อถือใบรับรองของที่นั่น';

  @override
  String get storage_sign_in => 'ชื่อหรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get storage_forbidden => 'บัญชีนี้เก็บไฟล์ที่นั่นไม่ได้';

  @override
  String get storage_not_found => 'ไม่มีอะไรอยู่ที่ที่อยู่นี้';

  @override
  String get storage_not_webdav => 'ที่อยู่นี้ไม่ตอบสนองแบบ WebDAV';

  @override
  String get storage_conflict =>
      'ที่เก็บวางไฟล์ไว้ที่นั่นไม่ได้ ตรวจสอบที่อยู่';

  @override
  String get storage_locked => 'ไฟล์ในที่เก็บถูกล็อก ลองอีกครั้งภายหลัง';

  @override
  String get storage_full => 'ที่เก็บข้อมูลเต็ม';

  @override
  String get storage_other => 'ที่เก็บข้อมูลตอบกลับด้วยข้อผิดพลาด';

  @override
  String storage_file_damaged(String device) {
    return 'ไฟล์จาก $device ในที่เก็บเสียหายและถูกข้ามไป';
  }

  @override
  String storage_file_newer(String device) {
    return '$device ใช้ Tabiyomi ที่ใหม่กว่า อัปเดตเครื่องนี้เพื่อรับสิ่งที่ส่งมา';
  }

  @override
  String get storage_device_unnamed => 'อุปกรณ์อื่น';

  @override
  String get storage_devices_none => 'ยังไม่มีอุปกรณ์ใดซิงค์ที่นี่';

  @override
  String get storage_forget_message =>
      'ไฟล์ของเครื่องนั้นจะถูกลบจากที่เก็บ สิ่งที่ซิงค์แล้วยังอยู่ในอุปกรณ์ของคุณ';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': ' iPhone ',
      'ipad': ' iPad ',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return 'อุปกรณ์อื่นของคุณจะใช้คลังของ$_temp0เครื่องนี้';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone ',
      'ipad': 'iPad ',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return '$_temp0เครื่องนี้จะได้รับทุกอย่างจากอุปกรณ์อื่น';
  }

  @override
  String get sync_upload_storage_info =>
      'ข้อมูลของอุปกรณ์นี้จะเขียนทับของอุปกรณ์อื่นในส่วนที่มีเหมือนกัน ไม่มีอะไรถูกลบที่นั่น';

  @override
  String get sync_download_storage_info =>
      'ดึงทุกอย่างจากที่เก็บข้อมูล ไม่มีอะไรถูกลบในอุปกรณ์นี้';

  @override
  String get storage_forget_unnamed => 'นำอุปกรณ์อีกเครื่องออกหรือไม่';

  @override
  String get download_video_quality => 'คุณภาพวิดีโอ';

  @override
  String get download_video_quality_subtitle =>
      'จะดาวน์โหลดวิดีโอตัวไหนเมื่อแหล่งที่มามีให้หลายตัว';

  @override
  String get download_video_first => 'ตัวแรกของแหล่งที่มา';

  @override
  String get download_video_best => 'ดีที่สุด';

  @override
  String get download_video_smallest => 'เล็กที่สุด';

  @override
  String get keep_screen_on_while_downloading =>
      'เปิดหน้าจอค้างไว้ขณะดาวน์โหลด';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'ตั้งแต่ iOS 26 การดาวน์โหลดที่คุณเริ่มจะทำต่อแม้หน้าจอล็อก ส่วนรายการอื่นจะหยุดในไม่ช้า';

  @override
  String get default_category => 'หมวดหมู่เริ่มต้น';

  @override
  String get default_category_description =>
      'เรื่องจะไปที่ไหนเมื่อเพิ่มเข้าชั้นหนังสือ';

  @override
  String get default_category_ask => 'ถามทุกครั้ง';

  @override
  String get default_category_none => 'ไม่มีหมวดหมู่';

  @override
  String added_to_category(String name) {
    return 'เพิ่มไปที่ $name แล้ว';
  }

  @override
  String get change => 'เปลี่ยน';

  @override
  String get mark_all_as_read => 'ทำเครื่องหมายทั้งหมดว่าอ่านแล้ว';

  @override
  String get marked_as_read => 'ทำเครื่องหมายว่าอ่านแล้ว';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'มังงะ',
      'anime': 'อนิเมะ',
      'other': 'มังงะและอนิเมะ',
    });
    return 'ผสานข้อมูลสำรองนี้เข้ากับชั้นหนังสือ หรือแทนที่$_temp0ของคุณด้วยข้อมูลนี้';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'มังงะ',
      'anime': 'อนิเมะ',
      'other': 'มังงะและอนิเมะ',
    });
    return 'ลบ$_temp0ของคุณ แล้วใส่ของข้อมูลสำรองนี้แทน อย่างอื่นคงเดิม';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'มังงะ',
      'anime': 'อนิเมะ',
      'other': 'มังงะและอนิเมะ',
    });
    return 'พร้อมแทนที่$_temp0ของคุณ';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'มังงะ',
      'anime': 'อนิเมะ',
      'other': 'มังงะและอนิเมะ',
    });
    return 'การนี้จะลบ$_temp0ของคุณ ($currentCount เรื่อง) แล้วแทนที่ด้วย $backupCount เรื่องจากข้อมูลสำรองนี้ อย่างอื่นคงเดิม รวมถึงหนังสือในเครื่อง เลิกทำได้ด้วยการย้อนกลับการเปลี่ยนแปลงเท่านั้น';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'มังงะ',
      'anime': 'อนิเมะ',
      'other': 'มังงะและอนิเมะ',
    });
    return 'แทนที่$_temp0ของคุณด้วย $count เรื่องจากข้อมูลสำรองแล้ว';
  }

  @override
  String get skip_intro_length => 'ระยะการข้าม';

  @override
  String get danmaku_delay => 'หน่วงความคิดเห็น';

  @override
  String get danmaku_delay_hint =>
      'สำหรับความคิดเห็นที่มาเร็วไป (+) หรือช้าไป (-) จำไว้สำหรับเรื่องนี้';

  @override
  String get fullscreen_phone_info => 'ซ่อนนาฬิกาและแบตเตอรี่ขณะอ่าน';

  @override
  String get restore_kotatsu_warning =>
      'การนี้จะแทนที่มังงะและหมวดหมู่ของคุณด้วยของในข้อมูลสำรอง อนิเมะ นิยาย และหนังสือในเครื่องยังอยู่ ตอนและความคืบหน้าการอ่านจะไม่ถูกนำมาด้วย';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยังไม่ได้ติดตั้งแหล่งที่มา $count แห่ง: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'ถาม AI';

  @override
  String get ask_grammar => 'ไวยากรณ์';

  @override
  String get ask_simpler => 'ง่ายขึ้น';

  @override
  String get ask_background => 'ภูมิหลัง';

  @override
  String get ask_field_hint => 'ถามคำถามของคุณเอง';

  @override
  String get ask_send => 'ส่ง';

  @override
  String get ask_stop => 'หยุด';

  @override
  String get ask_thinking => 'กำลังคิด…';

  @override
  String ask_asking(String service) {
    return 'กำลังถาม $service…';
  }

  @override
  String get ask_this_iphone => 'iPhone เครื่องนี้';

  @override
  String get ask_my_computer => 'คอมพิวเตอร์ของฉัน';

  @override
  String get ask_other_address => 'ที่อยู่อื่น';

  @override
  String ask_stood_in(String problem) {
    return '$problem iPhone เครื่องนี้ตอบแทนแล้ว';
  }

  @override
  String get ask_settings => 'การตั้งค่าถาม AI';

  @override
  String ask_fail_no_key(String service) {
    return '$service ยังไม่มีคีย์';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service ต้องมีที่อยู่และโมเดล';
  }

  @override
  String ask_fail_key(String service) {
    return '$service ไม่รับคีย์นี้';
  }

  @override
  String ask_fail_credit(String service) {
    return 'บัญชี $service เครดิตหมดแล้ว';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service ถึงขีดจำกัดแล้ว';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': 'นาทีละ $count โทเค็น',
      'tokens_day': 'วันละ $count โทเค็น',
      'requests_day': 'วันละ $count คำขอ',
      'other': 'นาทีละ $count คำขอ',
    });
    return '$service ให้โมเดลนี้ใช้ได้$_temp0';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'จะทำต่อเองใน $seconds วินาที';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'ลองใหม่ในอีก $time';
  }

  @override
  String get ask_limit_try_later => 'ลองใหม่ภายหลัง';

  @override
  String get ask_other_model => 'โมเดลอื่น';

  @override
  String get ask_other_translator => 'ตัวแปลอื่น';

  @override
  String ask_fail_network(String service) {
    return 'เข้าถึง $service ไม่ได้ ตรวจสอบการเชื่อมต่อ';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service ใช้เวลาตอบนานเกินไป';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service บล็อกคำถามนี้';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service ตอบด้วย $model ไม่ได้ เลือกโมเดลอื่น';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model ต้องใช้บัญชี $service แบบชำระเงิน เลือกโมเดลอื่น';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'คีย์ $service ของคุณใช้ $model ไม่ได้ เลือกโมเดลอื่น';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'ข้อความนี้ยาวเกินไปสำหรับ $service ลองเลือกให้สั้นลง';
  }

  @override
  String ask_fail_server(String service) {
    return '$service มีปัญหาภายในของตัวเอง ลองใหม่ภายหลัง';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service ไม่ได้ส่งคำตอบมา';
  }

  @override
  String get ask_fail_cut => 'คำตอบถูกตัดเพราะถึงขีดจำกัดความยาว';

  @override
  String get ask_stopped => 'หยุดแล้ว';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service ตอบไม่ได้: $detail';
  }

  @override
  String get ask_device_off =>
      'เปิด Apple Intelligence ในการตั้งค่าของ iPhone เพื่อใช้โมเดลของเครื่อง';

  @override
  String get ask_device_downloading => 'iPhone ยังดาวน์โหลดโมเดลอยู่';

  @override
  String get ask_device_ineligible =>
      'iPhone เครื่องนี้รันโมเดลของ Apple ไม่ได้';

  @override
  String get ask_device_old => 'โมเดลของ Apple ต้องใช้ iOS 26';

  @override
  String get ask_device_language =>
      'โมเดลของ iPhone เครื่องนี้ไม่รองรับภาษานี้';

  @override
  String get ask_device_about => 'ฟรีและออฟไลน์ ไม่มีอะไรออกจาก iPhone';

  @override
  String get ask_keyless_note => 'ฟรีโดยไม่ใช้คีย์: 2 คำถามต่อนาที';

  @override
  String ask_sent(String service) {
    return '$service จะได้รับข้อความที่เลือก ประโยคและย่อหน้าของข้อความ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ';
  }

  @override
  String get ask_sent_device => 'ทุกอย่างอยู่ใน iPhone เครื่องนี้';

  @override
  String get ask_sent_gemini =>
      'Google จะได้รับข้อความที่เลือก ประโยคและย่อหน้าของข้อความ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ และอาจใช้สิ่งที่ส่งด้วยคีย์ฟรีเพื่อปรับปรุงผลิตภัณฑ์';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter ส่งต่อข้อความที่เลือก ประโยคและย่อหน้าของข้อความ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ ให้บริษัทที่รันโมเดล';

  @override
  String get ask_sent_ovh =>
      'OVHcloud จะได้รับข้อความที่เลือก ประโยคและย่อหน้าของข้อความ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ โดยระบุว่าไม่เก็บสิ่งใดไว้';

  @override
  String get ask_sent_own =>
      'ข้อความที่เลือก ประโยคและย่อหน้าของข้อความ ชื่อและผู้แต่งหนังสือ และคำถามของคุณ จะส่งไปยังที่อยู่ที่คุณพิมพ์';

  @override
  String get ask_none => 'ยังไม่ได้ตั้งค่า';

  @override
  String get ask_group_paid => 'เสียเงิน';

  @override
  String get ask_group_own => 'ของคุณเอง';

  @override
  String get ask_key_optional => 'คีย์ (ถ้าต้องใช้)';

  @override
  String get ask_get_key => 'ขอคีย์';

  @override
  String get ask_choose_model => 'เลือกจากรายการของบริการ';

  @override
  String get ask_no_models => 'ไม่มีรายการโมเดล';

  @override
  String get ask_models_works => 'ใช้งานได้';

  @override
  String get ask_models_untried => 'ยังไม่ได้ตรวจ';

  @override
  String get ask_models_fail => 'ใช้ไม่ได้';

  @override
  String get ask_models_check => 'ตรวจสอบ';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตรวจทั้งหมด $count',
      one: 'ตรวจ',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'กำลังตรวจ $done จาก $total';
  }

  @override
  String get ask_models_patience => 'เวลาสูงสุดต่อคำตอบ';

  @override
  String get ask_models_patience_about =>
      'โมเดลที่ช้ากว่านี้จะไปอยู่ใน “ใช้ไม่ได้”';

  @override
  String get ask_models_check_about =>
      'การตรวจจะถามคำถามสั้น ๆ หนึ่งข้อกับแต่ละโมเดล';

  @override
  String get ask_model_credit => 'ต้องมีเครดิต';

  @override
  String get ask_model_access => 'คีย์ของคุณใช้ไม่ได้';

  @override
  String get ask_model_unfit => 'ไม่ตอบคำถาม';

  @override
  String get ask_model_free => 'ฟรี';

  @override
  String ask_model_slow(int seconds) {
    return 'ใช้เวลาเกิน $seconds วินาที';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds วิ';
  }

  @override
  String ask_model_over(int seconds) {
    return 'เกิน $seconds วิ';
  }

  @override
  String ask_model_score(int score) {
    return '$score จาก 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score จาก 100';
  }

  @override
  String get ask_sort_both => 'ดีที่สุด';

  @override
  String get ask_sort_fast => 'เร็วที่สุด';

  @override
  String get ask_sort_smart => 'ฉลาดที่สุด';

  @override
  String get ask_scores_from =>
      'ฉลาดที่สุด: จาก 100 โมเดล ชนะกี่โมเดลในการโหวตแบบไม่เปิดชื่อของ Arena ≈ คำนวณจากอายุและราคา';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model คิดมาแล้ว $seconds วิ';
  }

  @override
  String get ask_testing => 'กำลังทดสอบ…';

  @override
  String get ask_answer_in => 'ตอบเป็นภาษา';

  @override
  String get ask_save_note => 'บันทึกเป็นโน้ตของคำ';

  @override
  String get ask_note_saved => 'บันทึกลงโน้ตของคำแล้ว';

  @override
  String book_lookup_all_senses(int count) {
    return 'แสดงความหมายทั้ง $count ข้อ';
  }

  @override
  String get book_lookup_examples => 'ตัวอย่าง';

  @override
  String get book_lookup_has_none => 'ไม่มีคำนี้';

  @override
  String get book_lookup_no_reply => 'ไม่ตอบ';

  @override
  String get book_lookup_arrange => 'จัดเรียงพจนานุกรม…';

  @override
  String get book_lookup_wants_key => 'ต้องมีคีย์';

  @override
  String get book_lookup_keys_languages => 'คีย์และภาษา…';

  @override
  String get ask_meaning => 'ความหมายตรงนี้';

  @override
  String get ask_examples => 'ตัวอย่าง';

  @override
  String ask_about(String text) {
    return 'ถามเกี่ยวกับ “$text”';
  }

  @override
  String get ask_again => 'ถามอีกครั้ง';

  @override
  String get ask_listen => 'ฟัง';

  @override
  String get ask_device_stand_in =>
      'ใช้ iPhone เครื่องนี้เมื่อบริการไม่ตอบสนอง';

  @override
  String get ask_who => 'ให้ใครเป็นผู้ตอบ';

  @override
  String get ask_own_key => 'ใช้คีย์ของคุณเอง';

  @override
  String get ask_own_key_about =>
      'Gemini และ Groq ใช้ฟรี หรือ ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'เพิ่มหรือเปลี่ยน…';

  @override
  String get ask_who_answers => 'ผู้ตอบ';

  @override
  String get ask_ready => 'พร้อม';

  @override
  String get ask_not_ready => 'ต้องมีคีย์';

  @override
  String get ask_add_service => 'เพิ่มบริการ';

  @override
  String get ask_add_service_about =>
      'แบบฟรี แบบเสียเงิน หรือคอมพิวเตอร์ของคุณเอง';

  @override
  String get ask_answers => 'คำตอบ';

  @override
  String get ask_language => 'ภาษา';

  @override
  String get ask_language_app => 'แอป';

  @override
  String get ask_language_book => 'หนังสือ';

  @override
  String get ask_length => 'ความยาว';

  @override
  String get ask_length_short => 'สั้น';

  @override
  String get ask_length_long => 'ยาวขึ้น';

  @override
  String get ask_at_once => 'ถามความหมายทันที';

  @override
  String get ask_at_once_about => 'ทันทีที่เปิด “ถาม AI”';

  @override
  String get ask_questions_on_card => 'คำถามบนการ์ด';

  @override
  String get ask_own_question => 'คำถามของคุณเอง';

  @override
  String get ask_own_question_hint => 'คำนี้มีที่มาจากไหน';

  @override
  String ask_use_service(String service) {
    return 'ใช้ $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'นำ $service ออก';
  }

  @override
  String get ask_suggested => 'แนะนำ';

  @override
  String ask_works(String service, String seconds) {
    return 'ใช้งานได้ $service ตอบใน $seconds วินาที';
  }

  @override
  String get ask_get_free_key => 'ขอคีย์ฟรี';

  @override
  String get ask_with_free_key => 'ใช้คีย์ฟรี';

  @override
  String get ask_no_key_about => 'ไม่ต้องมีคีย์ 2 คำถามต่อนาที';

  @override
  String get ask_group_free_all => 'ฟรี';

  @override
  String get ask_translator_needs => 'เลือกบริการเพื่อใช้แปล';

  @override
  String ask_removed(String service) {
    return 'นำ $service ออกแล้ว';
  }

  @override
  String get manga_reader => 'หน้าอ่านมังงะ';

  @override
  String get downloads_and_storage => 'การดาวน์โหลดและพื้นที่เก็บข้อมูล';

  @override
  String get backup_and_sync => 'สำรองข้อมูลและซิงค์';

  @override
  String get group_files_sources => 'ไฟล์และแหล่งที่มา';

  @override
  String get settings_tab_backup => 'สำรองข้อมูล';

  @override
  String get settings_tab_pages => 'หน้า';

  @override
  String get settings_tab_controls => 'ปุ่มควบคุม';

  @override
  String get settings_tab_page => 'หน้า';

  @override
  String get settings_tab_controls_screen => 'ปุ่มควบคุมและหน้าจอ';

  @override
  String get settings_library_summary => 'การอัปเดต หมวดหมู่';

  @override
  String get settings_backup_summary => 'ข้อมูลสำรอง ซิงค์ระหว่างอุปกรณ์';

  @override
  String get settings_voice_per_language => 'เลือกแยกแต่ละภาษา';

  @override
  String settings_needs_on(String name) {
    return 'แสดงเมื่อเปิด “$name”';
  }

  @override
  String settings_needs_off(String name) {
    return 'แสดงเมื่อปิด “$name”';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'แสดงเมื่อ “$name” เป็น “$value”';
  }

  @override
  String get settings_needs_dark => 'แสดงในธีมมืด';

  @override
  String get settings_needs_categories => 'แสดงเมื่อมีหมวดหมู่แล้ว';

  @override
  String get discard_changes => 'ทิ้งการเปลี่ยนแปลงไหม';

  @override
  String get discard => 'ทิ้ง';

  @override
  String get settings_needs_change =>
      'แสดงหลังชั้นหนังสือมีการเปลี่ยนแปลงที่เลิกทำได้';

  @override
  String get flash_frequency => 'ความถี่การกะพริบ';

  @override
  String get flash_length => 'ระยะเวลากะพริบ';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทุก $n หน้า',
      one: 'ทุกหน้า',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n มิลลิวินาที';
  }

  @override
  String get video_decoding => 'การถอดรหัสวิดีโอ';

  @override
  String get group_scripts => 'สคริปต์';

  @override
  String get subtitle_appearance => 'ลักษณะคำบรรยาย';

  @override
  String chapter_numbered(int number) {
    return 'ตอนที่ $number';
  }

  @override
  String get add_files => 'เพิ่มไฟล์';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'เหลือ $time';
  }

  @override
  String get downloads_by_title_info =>
      'ดูว่าแต่ละเรื่องใช้พื้นที่เท่าไร และลบตอนได้';

  @override
  String get free_space => 'เพิ่มพื้นที่ว่าง';

  @override
  String get delete_read_downloads => 'ลบที่อ่านและดูแล้ว';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ดาวน์โหลด $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลบไฟล์ดาวน์โหลด $count รายการแล้ว',
      one: 'ลบไฟล์ดาวน์โหลดแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'ใหญ่สุดก่อน';

  @override
  String page_of(int page, int total) {
    return 'หน้า $page จาก $total';
  }

  @override
  String get unfinished => 'ยังไม่จบ';

  @override
  String get source_check_title => 'ตรวจแหล่งที่มาของฉัน';

  @override
  String get source_check_subtitle =>
      'ขอหน้าแรกจากแหล่งที่มาที่ติดตั้งแต่ละแหล่ง';

  @override
  String get source_check_start => 'ตรวจอีกครั้ง';

  @override
  String get source_check_stop => 'หยุด';

  @override
  String source_check_progress(int done, int total) {
    return 'กำลังตรวจ: ตอบแล้ว $done จาก $total';
  }

  @override
  String source_check_last(String when) {
    return 'ตรวจล่าสุด: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แหล่งต้องตรวจดู',
      zero: 'แหล่งที่ตอบกลับใช้งานได้ทั้งหมด',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'กำลังรอ';

  @override
  String get source_check_asking => 'กำลังตรวจ';

  @override
  String get source_check_unchecked => 'ยังไม่ตรวจ';

  @override
  String get source_check_works => 'ใช้งานได้';

  @override
  String source_check_slow(int seconds) {
    return 'ใช้งานได้ แต่ช้า ($seconds วินาที)';
  }

  @override
  String get source_problem_empty => 'ตอบกลับโดยไม่มีเรื่องใดเลย';

  @override
  String get source_problem_browser => 'ต้องตรวจสอบในเบราว์เซอร์';

  @override
  String get source_problem_refused => 'เว็บไซต์ปฏิเสธคำขอ';

  @override
  String get source_problem_busy => 'ถามบ่อยเกินไป รอสักพัก';

  @override
  String get source_problem_page_missing => 'ไม่พบหน้า เว็บไซต์อาจย้ายแล้ว';

  @override
  String get source_problem_site_not_found => 'ไม่พบที่อยู่ของเว็บไซต์';

  @override
  String get source_problem_no_connection => 'เชื่อมต่อไม่ได้';

  @override
  String get source_problem_site_down => 'เว็บไซต์มีปัญหา';

  @override
  String get source_problem_timed_out => 'ไม่ตอบกลับทันเวลา';

  @override
  String get source_problem_extension => 'ส่วนขยายเกิดข้อผิดพลาด';

  @override
  String get source_check_open_web => 'เปิดในเว็บวิว';

  @override
  String get source_check_hide => 'ซ่อนแหล่งที่มา';

  @override
  String source_hidden(String name) {
    return 'ซ่อน $name แล้ว ตัวกรองในเรียกดูแสดงกลับได้';
  }

  @override
  String get sourceless_title => 'เรื่องที่ไม่มีแหล่งที่มา';

  @override
  String get sourceless_none => 'ทุกเรื่องในชั้นหนังสือมีแหล่งที่มา';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'ติดตั้ง';

  @override
  String get sourceless_installing => 'กำลังติดตั้ง';

  @override
  String get missing_sources_title => 'ชั้นหนังสือของคุณกลับมาแล้ว';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มังงะ $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อนิเมะ $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นิยาย $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ต้องใช้แหล่งที่มา $count แห่งจึงจะเปิดได้:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ติดตั้งแหล่งที่มา $count แห่ง',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'กำลังติดตั้ง $index จาก $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ติดตั้งแหล่งที่มาแล้ว $count แห่ง',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'ติดตั้ง $name';
  }

  @override
  String extension_installed(String name) {
    return 'ติดตั้ง $name แล้ว';
  }

  @override
  String get open => 'เปิด';

  @override
  String get later => 'ภายหลัง';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'มี $count เรื่องที่แหล่งที่มาไม่มีในที่เก็บใดของคุณ ดูได้ใน “เรื่องที่ไม่มีแหล่งที่มา”',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first และ $second';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first $second และ $third';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count เรื่องต้องใช้แหล่งที่มาของตน เพิ่มที่เก็บที่มีแหล่งที่มาเหล่านั้น',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ขาดแหล่งที่มา $count แห่ง',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยังเปิดไม่ได้ $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'ค้นหาทุกแหล่งที่มา';

  @override
  String get discover => 'สำรวจ';

  @override
  String get filter_languages => 'กรองภาษา';

  @override
  String get own_files => 'ไฟล์ของคุณ';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': ' iPhone เครื่องนี้',
      'ipad': ' iPad เครื่องนี้',
      'computer': 'คอมพิวเตอร์เครื่องนี้',
      'other': 'อุปกรณ์นี้',
    });
    return 'ใน$_temp0';
  }

  @override
  String get shelf_this_season => 'ซีซันนี้';

  @override
  String get source_advice_browser =>
      'เปิดในเว็บวิว ผ่านการตรวจสอบ แล้วลองอีกครั้ง';

  @override
  String site_check_title(String site) {
    return '$site ต้องการรู้ว่าคุณเป็นมนุษย์';
  }

  @override
  String get site_check_advice =>
      'ผ่านการตรวจสอบหนึ่งครั้ง แล้วหน้านี้จะโหลดเอง';

  @override
  String get site_check_open => 'เปิดการตรวจสอบ';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เรื่องกำลังรออยู่',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'เปิดในเว็บวิว อาจต้องตรวจสอบหรือลงชื่อเข้าใช้';

  @override
  String get source_advice_busy => 'รอสักสองสามนาที แล้วลองอีกครั้ง';

  @override
  String get source_advice_page_missing =>
      'ตรวจที่อยู่ของแหล่งที่มาในการตั้งค่า หรืออัปเดตส่วนขยาย';

  @override
  String get source_advice_site_not_found =>
      'ตรวจการเชื่อมต่อและที่อยู่ของแหล่งที่มาในการตั้งค่า';

  @override
  String get source_advice_no_connection => 'ตรวจการเชื่อมต่อ แล้วลองอีกครั้ง';

  @override
  String get source_advice_site_down => 'ลองใหม่ภายหลัง';

  @override
  String get source_advice_timed_out =>
      'ลองอีกครั้ง หรือเปิดในเว็บวิวเพื่อดูว่าเว็บไซต์ยังใช้ได้ไหม';

  @override
  String get source_advice_extension => 'ลองหาการอัปเดตของส่วนขยาย';

  @override
  String source_scrambles_pages(String name) {
    return '$name สลับภาพหน้าของตนและต้องมีขั้นตอนที่แอปนี้ไม่ได้ทำ';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'ข้อมูลรูปภาพ',
      'zip': 'ไฟล์ใน ZIP',
      'other': 'ข้อความ',
    });
    return '$name ส่งหน้าที่แอปนี้ยังแสดงไม่ได้ ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'เซิร์ฟเวอร์ส่วนขยายตอบกลับ HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'เซิร์ฟเวอร์ส่วนขยายไม่ได้ส่งอะไรกลับมา (HTTP $status) ตรวจสอบว่าทำงานอยู่ที่ การตั้งค่า > เรียกดู > เซิร์ฟเวอร์ส่วนขยาย';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'อ่านคำตอบของเซิร์ฟเวอร์ส่วนขยายไม่ได้ (HTTP $status)';
  }

  @override
  String get episode_details => 'รายละเอียดตอน';

  @override
  String get web_episode_info => 'ชื่อตอนและภาพจากเว็บ';

  @override
  String get web_episode_info_info =>
      'รวมถึงวันออกฉาย ป้ายฟิลเลอร์ และคะแนน ส่งชื่อเรื่องไปที่ AniList และ AniZip และชื่อภาษาจีนไปที่ Bangumi';

  @override
  String episode_airs(int number, String day, String time) {
    return 'ตอนที่ $number ออกอากาศ $day เวลา $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'ตอนที่ $number ออกอากาศวันนี้ เวลา $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'ตอนที่ $number ออกอากาศพรุ่งนี้ เวลา $time';
  }

  @override
  String chapter_expected(String day) {
    return 'คาดว่าตอนใหม่จะมาราว $day';
  }

  @override
  String get chapter_expected_today => 'คาดว่าตอนใหม่จะมาวันนี้';

  @override
  String get chapter_expected_tomorrow => 'คาดว่าตอนใหม่จะมาพรุ่งนี้';

  @override
  String next_release(String day) {
    return 'ออกครั้งถัดไป: $day';
  }

  @override
  String get next_release_today => 'ออกครั้งถัดไป: วันนี้';

  @override
  String get next_release_tomorrow => 'ออกครั้งถัดไป: พรุ่งนี้';

  @override
  String episode_expected(String day) {
    return 'คาดว่าตอนใหม่จะมาราว$day';
  }

  @override
  String get episode_expected_today => 'คาดว่าตอนใหม่จะมาวันนี้';

  @override
  String get episode_expected_tomorrow => 'คาดว่าตอนใหม่จะมาพรุ่งนี้';

  @override
  String get blur_unwatched_pictures => 'เบลอภาพของตอนที่ยังไม่ดู';

  @override
  String get blur_unwatched_pictures_info => 'ตอนถัดไปยังแสดงชัด';

  @override
  String get stall_title => 'โหลดนานผิดปกติ';

  @override
  String get no_internet => 'ไม่มีอินเทอร์เน็ต';

  @override
  String get lock_stream_ended => 'สตรีมสิ้นสุดแล้ว';

  @override
  String get lock_file_gone => 'ไม่มีไฟล์นี้แล้ว';

  @override
  String get lock_sound_taken => 'แอปอื่นใช้เสียงอยู่';

  @override
  String try_server(String server) {
    return 'ลอง $server';
  }

  @override
  String get keep_waiting => 'รอต่อ';

  @override
  String get load_again => 'โหลดใหม่';

  @override
  String get reader_translate_page => 'แปลหน้านี้';

  @override
  String get reader_show_original => 'แสดงต้นฉบับ';

  @override
  String get reader_translating => 'กำลังแปล…';

  @override
  String get reader_reading_page => 'กำลังอ่านหน้า';

  @override
  String reader_words_unread(String name) {
    return '$name อ่านหน้านี้ไม่ได้';
  }

  @override
  String get reader_load_page_again => 'โหลดหน้านี้อีกครั้ง';

  @override
  String get reader_load_again_failed => 'โหลดหน้านี้อีกครั้งไม่ได้';

  @override
  String get reader_go_to_page => 'ไปยังหน้า';

  @override
  String get torrent_waiting => 'กำลังรอทอร์เรนต์';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n เพียร์',
      zero: 'ยังไม่มีเพียร์',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return 'ดาวน์โหลดแล้ว $percent%';
  }

  @override
  String get torrent_no_peers => 'ไม่มีเพียร์ตอบกลับสำหรับทอร์เรนต์นี้';

  @override
  String get scrub_pictures => 'ภาพตัวอย่างขณะเลื่อนแถบเวลา';

  @override
  String get scrub_pictures_info =>
      'แสดงเฟรมตรงจุดที่ลากบนแถบเวลา โดยโหลดสตรีมเพิ่มอีกเล็กน้อย';

  @override
  String get skip_stream_ads => 'ข้ามโฆษณาในสตรีม';

  @override
  String get skip_stream_ads_info =>
      'ตัดโฆษณาที่แทรกในวิดีโอออก ทั้งตอนเล่นและดาวน์โหลด';

  @override
  String subtitle_key_refused(String source) {
    return '$source: คีย์ถูกปฏิเสธ';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: ถึงขีดจำกัดแล้ว';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: ไม่มีการตอบกลับ';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: เชื่อมต่อไม่ได้';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: ถูกปฏิเสธ';
  }

  @override
  String get subtitle_broken => 'เปิดไม่ได้';

  @override
  String get subtitle_fragment => 'มีเพียงไม่กี่บรรทัด';

  @override
  String get subtitle_other_language => 'เป็นภาษาอื่น';

  @override
  String subtitle_loaded(String source) {
    return 'โหลดคำบรรยายแล้ว: $source';
  }

  @override
  String get cast => 'แคสต์ไปยังทีวี';

  @override
  String get cast_searching => 'กำลังค้นหาทีวี…';

  @override
  String get cast_none_found =>
      'ไม่พบ Chromecast หรือ Google TV ทีวีต้องอยู่ในเครือข่าย Wi-Fi เดียวกัน';

  @override
  String get cast_local_network =>
      'Tabiyomi ต้องเปิด “เครือข่ายภายใน” ในการตั้งค่าด้วย';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'เลือก Apple TV หรือทีวีที่รองรับ AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'เล่นวิดีโอบน $device';
  }

  @override
  String cast_connecting(String device) {
    return 'กำลังเชื่อมต่อกับ $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'กำลังเชื่อมต่อกับ $device อีกครั้ง…';
  }

  @override
  String cast_loading(String device) {
    return 'กำลังโหลดบน $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'กำลังเล่นบน $device';
  }

  @override
  String get cast_stop => 'หยุดแคสต์';

  @override
  String get cast_volume => 'ระดับเสียงทีวี';

  @override
  String get cast_torrent => 'เล่นทอร์เรนต์บนทีวีไม่ได้';

  @override
  String get cast_separate_audio =>
      'เสียงนี้เป็นไฟล์แยก ซึ่งทีวีเล่นพร้อมกันไม่ได้ เลือกเสียงของวิดีโอเองเพื่อแคสต์';

  @override
  String cast_format(String device, String format) {
    return '$device เล่นวิดีโอแบบ $format ไม่ได้';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device เล่นเสียงแบบ $format ไม่ได้';
  }

  @override
  String cast_unreachable(String device) {
    return 'เชื่อมต่อกับ $device ไม่ได้';
  }

  @override
  String cast_unplayable(String device) {
    return '$device เล่นวิดีโอนี้ไม่ได้';
  }

  @override
  String cast_lost(String device) {
    return 'การเชื่อมต่อกับ $device หลุด อาจยังเล่นอยู่';
  }

  @override
  String cast_ended(String device) {
    return 'สิ้นสุดการแคสต์ไปยัง $device';
  }

  @override
  String cast_sound_only(String device) {
    return '$device เล่นได้แต่เสียง';
  }

  @override
  String get cast_no_network => 'เชื่อมต่อเครือข่าย Wi-Fi เพื่อแคสต์';

  @override
  String get backup_copy_to_sync =>
      'คัดลอกข้อมูลสำรองอัตโนมัติไปยังคอมพิวเตอร์ซิงค์';

  @override
  String get backup_copy_never => 'ยังไม่ได้คัดลอกข้อมูลสำรอง';

  @override
  String backup_copy_last(String when, String size) {
    return 'คัดลอกล่าสุด: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'ข้อมูลสำรองล่าสุดใหญ่เกินไปสำหรับคอมพิวเตอร์ซิงค์ (จำกัด $size)';
  }

  @override
  String get backup_copy_update_host =>
      'อัปเดตคอมพิวเตอร์ซิงค์เพื่อเก็บข้อมูลสำรองที่นั่น';

  @override
  String get backup_copy_needs_auto => 'การสำรองข้อมูลอัตโนมัติปิดอยู่';

  @override
  String get settings_needs_sync_computer =>
      'แสดงเมื่อจับคู่กับคอมพิวเตอร์ซิงค์';

  @override
  String get settings_needs_paired => 'จะแสดงเมื่อจับคู่อุปกรณ์นี้แล้ว';

  @override
  String get sync_backups_title => 'บนคอมพิวเตอร์ซิงค์ของคุณ';

  @override
  String get sync_backups_loading => 'กำลังค้นหาข้อมูลสำรอง…';

  @override
  String get sync_backups_none => 'ยังไม่มีข้อมูลสำรองที่นั่น';

  @override
  String get sync_backups_unreachable => 'เข้าถึงคอมพิวเตอร์ซิงค์ไม่ได้';

  @override
  String sync_backups_this_device(String name) {
    return '$name (อุปกรณ์นี้)';
  }

  @override
  String get sync_backups_downloading => 'กำลังดาวน์โหลดข้อมูลสำรอง';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done จาก $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'ดาวน์โหลดข้อมูลสำรองไม่ได้: $error';
  }

  @override
  String get sync_backups_gone =>
      'ข้อมูลสำรองนั้นไม่อยู่บนคอมพิวเตอร์ซิงค์แล้ว';

  @override
  String get device_sync_backups_section => 'ข้อมูลสำรองที่เก็บไว้ที่นี่';

  @override
  String get device_sync_backups_info =>
      'อุปกรณ์ที่จับคู่จะคัดลอกข้อมูลสำรองอัตโนมัติล่าสุดมาที่นี่ เก็บห้าชุดล่าสุดของแต่ละอุปกรณ์';

  @override
  String get device_sync_backup_delete_title => 'ลบข้อมูลสำรองนี้ไหม';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'คอมพิวเตอร์',
      'other': 'อุปกรณ์',
    });
    return 'สำเนาข้อมูลสำรองของ $name ($when) จะถูกลบออกจาก $_temp0 เครื่องนี้';
  }

  @override
  String get notify_new_chapters => 'แจ้งเตือนตอนใหม่';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'ตรวจวันละสองสามครั้งเมื่อ $system อนุญาต และส่งการแจ้งเตือนแบบเงียบหนึ่งครั้งเมื่อมีตอนใหม่';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'การแจ้งเตือนของ Tabiyomi ปิดอยู่ อนุญาตได้ในการตั้งค่า $system หัวข้อ Tabiyomi';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'ดึงข้อมูลใหม่อยู่เบื้องหลังปิดอยู่ในการตั้งค่า iOS จึงไม่มีการตรวจขณะปิดแอป';

  @override
  String get notify_new_chapters_restricted =>
      'Android จำกัดการใช้แบตเตอรี่ของ Tabiyomi จึงไม่มีการตรวจขณะปิดแอป';

  @override
  String get open_settings => 'เปิดการตั้งค่า';

  @override
  String get turn_on => 'เปิด';

  @override
  String get not_now => 'ไว้ทีหลัง';

  @override
  String get new_chapters_title => 'ตอนใหม่';

  @override
  String get new_episodes_title => 'ตอนใหม่';

  @override
  String get new_chapters_and_episodes_title => 'ตอนใหม่ของมังงะและอนิเมะ';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใน $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'ปิดการแจ้งเตือนของเรื่องนี้';

  @override
  String get unmute_title_notifications => 'เปิดการแจ้งเตือนของเรื่องนี้';

  @override
  String tv_hidden_categories(String all) {
    return 'ทุกเรื่องอยู่ในหมวดหมู่ที่ซ่อนไว้\nกด OK ค้างที่ “$all” เพื่อเลิกซ่อนสักหมวดหมู่';
  }

  @override
  String get tv_no_match => 'ไม่มีอนิเมะที่ตรงกัน';

  @override
  String tv_no_match_in(String category) {
    return 'ไม่มีอนิเมะที่ตรงกันใน “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'ไม่มีอนิเมะที่ตรงกับตัวกรองปัจจุบัน\nเปลี่ยนตัวกรองได้จากปุ่มข้างช่องค้นหา';

  @override
  String get recently_added => 'เพิ่มล่าสุด';

  @override
  String get tv_category_empty =>
      'ยังไม่มีอนิเมะในหมวดหมู่นี้\nเพิ่มเรื่องได้จากหน้ารายละเอียดของเรื่องนั้น';

  @override
  String tv_resume_at(String time) {
    return 'ที่ $time';
  }

  @override
  String tv_new_count(int count) {
    return 'ใหม่ $count';
  }

  @override
  String get decoder_auto_hardware => 'อัตโนมัติ (ฮาร์ดแวร์)';

  @override
  String get decoder_software => 'ซอฟต์แวร์ (ไม่ใช้ฮาร์ดแวร์)';

  @override
  String source_has_episode(String number) {
    return 'มีตอนที่ $number';
  }

  @override
  String get source_not_there => 'ไม่มี';

  @override
  String get source_no_answer => 'ไม่ตอบ';

  @override
  String get source_playing_now => 'กำลังเล่น';

  @override
  String back_to_source(String source) {
    return 'กลับไปที่ $source';
  }

  @override
  String get no_other_source_installed => 'ไม่ได้ติดตั้งแหล่งอื่น';

  @override
  String get auto_server => 'เปลี่ยนเซิร์ฟเวอร์เอง';

  @override
  String get auto_server_info => 'เมื่อเล่นไม่ได้หรือไม่มีภาพ 20 วินาที';

  @override
  String player_trying_server(String server) {
    return 'กำลังลอง $server';
  }

  @override
  String get stream_stats => 'ข้อมูลสตรีม';

  @override
  String get stream_stats_info => 'ขนาด โคเดก ความเร็ว และเฟรมที่หลุดบนวิดีโอ';

  @override
  String stats_ahead(int seconds) {
    return 'ล่วงหน้า $seconds วิ';
  }

  @override
  String stats_dropped(int count) {
    return 'หลุด $count';
  }

  @override
  String get mobile_data_quality => 'คุณภาพสูงสุดเมื่อใช้เน็ตมือถือ';

  @override
  String get mobile_data_as_given => 'ตามที่แหล่งให้มา';

  @override
  String get frame_back => 'เฟรมก่อนหน้า';

  @override
  String get frame_forward => 'เฟรมถัดไป';

  @override
  String get skip_mark_start => 'เริ่มตรงนี้';

  @override
  String get skip_mark_end => 'จบตรงนี้';

  @override
  String skip_mark_at(String time) {
    return 'ภาพที่ $time';
  }

  @override
  String get skip_left_after => 'วิดีโอที่เหลือหลังเพลงปิด';

  @override
  String get frame => 'เฟรม';

  @override
  String get unread_only => 'เฉพาะที่ยังไม่อ่าน';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นำออกจากอัปเดตแล้ว $count รายการ',
      one: 'นำออกจากอัปเดตแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'ยังไม่ได้ตรวจสอบ';

  @override
  String get checked_just_now => 'เพิ่งตรวจสอบ';

  @override
  String checked_when(String when) {
    return 'ตรวจสอบเมื่อ $when';
  }

  @override
  String get checked_yesterday => 'ตรวจสอบเมื่อวาน';

  @override
  String n_failed(int count) {
    return 'ล้มเหลว $count';
  }

  @override
  String get check_now => 'ตรวจสอบตอนนี้';

  @override
  String new_chapters_offer_line(String kind) {
    return 'แจ้งเตือนตอนใหม่';
  }

  @override
  String get install_the_source => 'ติดตั้งแหล่งที่มา';

  @override
  String get change_source => 'เปลี่ยนแหล่งที่มา';

  @override
  String get source_not_installed => 'ยังไม่ได้ติดตั้งแหล่งที่มา';

  @override
  String get show_original => 'แสดงต้นฉบับ';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown จาก $count';
  }

  @override
  String get description_not_loaded => 'โหลดคำอธิบายไม่สำเร็จ';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลองใหม่ $count แหล่ง',
      one: 'ลองใหม่ 1 แหล่ง',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return 'ยังไม่ได้ติดตั้ง $source';
  }

  @override
  String get no_downloads_hint =>
      'สิ่งที่คุณดาวน์โหลดไว้อ่านหรือดูแบบออฟไลน์จะแสดงที่นี่';

  @override
  String get delete_watched_downloads => 'ลบที่ดูแล้ว';

  @override
  String get delete_read_only_downloads => 'ลบที่อ่านแล้ว';

  @override
  String done_of_total(String done, String total) {
    return '$done จาก $total';
  }

  @override
  String per_second(String size) {
    return '$size/วินาที';
  }

  @override
  String get not_set_up => 'ยังไม่ได้ตั้งค่า';

  @override
  String get not_synced_yet => 'ยังไม่ได้ซิงค์';

  @override
  String synced_with(String time, String host) {
    return '$time กับ $host';
  }

  @override
  String n_left(int count) {
    return 'เหลือ $count';
  }

  @override
  String n_today(int count) {
    return 'วันนี้ $count';
  }

  @override
  String get titles_tile => 'เรื่อง';

  @override
  String get remove_from_continue => 'นำออกจากดูต่อ';

  @override
  String get removed_from_continue => 'นำออกจากดูต่อแล้ว';

  @override
  String get title_page => 'หน้าเรื่อง';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นำออก $count เรื่อง',
      one: 'นำออก $count เรื่อง',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'ค้นหาในแหล่ง $kind ทั้งหมด';
  }

  @override
  String get search_extensions => 'ค้นหาส่วนขยาย';

  @override
  String get reset_filters => 'รีเซ็ตตัวกรอง';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือ $count หน้า',
      one: 'เหลือ 1 หน้า',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'สองภาษา';

  @override
  String get speech_rules_none => 'ยังไม่มีกฎ';

  @override
  String get not_on_this_device => 'ไม่มีในอุปกรณ์นี้';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'ยังไม่ได้ตั้งค่าโฟลเดอร์ “$folder” ที่นี่ เพิ่มโฟลเดอร์ที่เก็บอยู่แล้วจะเปิดได้';
  }

  @override
  String get cannot_open_title => 'เปิดไม่ได้';

  @override
  String get book_cannot_open_title => 'เปิดหนังสือเล่มนี้ไม่ได้';

  @override
  String get book_tab_look => 'หน้าตา';

  @override
  String get book_tab_words => 'คำ';

  @override
  String get book_by_day => 'กลางวัน';

  @override
  String get book_at_night => 'กลางคืน';

  @override
  String get book_all_books => 'หนังสือทุกเล่ม';

  @override
  String get book_this_book => 'เล่มนี้';

  @override
  String get book_own_look => 'เล่มนี้มีหน้าตาของตัวเอง';

  @override
  String get book_use_all_books => 'ใช้หน้าตาของหนังสือทุกเล่ม';

  @override
  String get book_font_add => 'เพิ่มฟอนต์';

  @override
  String get book_font_not_one => 'ไฟล์นั้นไม่ใช่ฟอนต์';

  @override
  String get book_font_remove_msg =>
      'นำฟอนต์นี้ออกจากแอปหรือไม่ ไฟล์ต้นฉบับยังอยู่';

  @override
  String get book_is_finished => 'อ่านจบแล้ว';

  @override
  String get books_finished => 'หนังสือที่อ่านจบ';

  @override
  String get book_mark_finished => 'ทำเครื่องหมายว่าอ่านจบ';

  @override
  String get book_mark_not_finished => 'ทำเครื่องหมายว่ายังอ่านไม่จบ';

  @override
  String get book_marked_finished => 'ทำเครื่องหมายว่าอ่านจบแล้ว';

  @override
  String get book_marked_not_finished => 'ทำเครื่องหมายว่ายังอ่านไม่จบแล้ว';

  @override
  String get book_search_again => 'ค้นอีกครั้ง';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยังไม่ได้ดาวน์โหลด $count ตอน',
      one: 'ยังไม่ได้ดาวน์โหลด 1 ตอน',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'โหลด $count ตอนไม่ได้',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'หนังสือด้วย';

  @override
  String get books_wifi_only => 'หนังสือผ่าน Wi-Fi เท่านั้น';

  @override
  String get books_too_summary => 'ไฟล์ของหนังสือในเครื่อง (EPUB และข้อความ)';

  @override
  String books_in_storage(int count, String size) {
    return '$count ไฟล์ · $size อุปกรณ์อื่นจะดึงเมื่อเปิด';
  }

  @override
  String get books_title => 'หนังสือในที่เก็บของคุณ';

  @override
  String get books_none => 'ไม่มีหนังสือในที่เก็บของคุณ';

  @override
  String books_fetch_all(int count) {
    return 'ดึงทั้งหมด ($count)';
  }

  @override
  String get books_fetch => 'ดึง';

  @override
  String books_fetching(int done, int total) {
    return 'กำลังดึง $done จาก $total';
  }

  @override
  String get books_remove => 'ลบออกจากที่เก็บ';

  @override
  String get books_remove_message =>
      'จะถูกลบออกจากที่เก็บ ไฟล์ในอุปกรณ์ยังอยู่';

  @override
  String get books_keep_title => 'อยู่ในที่เก็บด้วย';

  @override
  String books_keep_message(String name) {
    return '“$name” ยังอยู่ในที่เก็บของคุณ ลบจากที่นั่นด้วยไหม';
  }

  @override
  String get books_keep => 'เก็บไว้ที่นั่น';

  @override
  String get books_not_in_library => 'ไม่อยู่ในคลังของคุณ';

  @override
  String get book_in_storage_badge => 'อยู่ในที่เก็บ';

  @override
  String get book_in_storage =>
      'ไม่อยู่ในอุปกรณ์นี้ เมื่อเปิดจะดึงจากที่เก็บของคุณ';

  @override
  String get drive_summary => 'ลงชื่อเข้าใช้ด้วย Google';

  @override
  String get drive_sign_in_again => 'ลงชื่อเข้าใช้อีกครั้ง';

  @override
  String get drive_signed_out =>
      'Google ไม่รับการลงชื่อเข้าใช้นี้แล้ว โปรดลงชื่อเข้าใช้อีกครั้ง';

  @override
  String get drive_busy => 'Google ขอให้ชะลอ ลองอีกครั้งภายหลัง';

  @override
  String get drive_not_signed_in => 'การลงชื่อเข้าใช้ไม่เสร็จ';

  @override
  String get drive_waiting => 'ลงชื่อเข้าใช้ในเบราว์เซอร์ให้เสร็จแล้วกลับมา';

  @override
  String get drive_done_page => 'ลงชื่อเข้าใช้แล้ว ปิดหน้านี้ได้';

  @override
  String place_on_device(String place, String device) {
    return '$place บน $device ของคุณ';
  }

  @override
  String place_on_other(String place) {
    return '$place บนอุปกรณ์อื่นของคุณ';
  }

  @override
  String get place_go => 'ไปที่นั่น';

  @override
  String place_back(String place) {
    return 'กลับไปที่ $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count ไฟล์ · $size';
  }

  @override
  String get book_dictionary_ja => 'พจนานุกรมภาษาญี่ปุ่น';

  @override
  String get dictionary_other_languages => 'อื่น ๆ';

  @override
  String dictionary_own_about(String size) {
    return 'ของคุณ · ออฟไลน์ · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'ของคุณ · ความถี่ของคำ · $size';
  }

  @override
  String get dictionary_add => 'เพิ่มพจนานุกรม';

  @override
  String get dictionary_add_about => 'ไฟล์ Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'กำลังเพิ่ม… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return 'เพิ่ม $name แล้ว';
  }

  @override
  String dictionary_removed(String name) {
    return 'นำ $name ออกแล้ว';
  }

  @override
  String get dictionary_not_zip => 'ไฟล์นี้ไม่ใช่ .zip';

  @override
  String get dictionary_no_index => 'ไม่ใช่พจนานุกรม Yomitan: ไม่มี index.json';

  @override
  String get dictionary_format => 'ไม่รองรับรูปแบบ Yomitan นี้';

  @override
  String get dictionary_empty => 'พจนานุกรมนี้ไม่มีคำหรือความถี่';

  @override
  String get dictionary_broken => 'ไฟล์เสียหาย';

  @override
  String get dictionary_not_added => 'เพิ่มพจนานุกรมไม่ได้';

  @override
  String get dictionary_anki_deck => 'สำรับ Anki';

  @override
  String get dictionary_ranks => 'คำนี้ใช้บ่อยแค่ไหน';

  @override
  String lookup_top_words(String count) {
    return 'อันดับ $count แรก';
  }

  @override
  String get dictionary_look_up => 'ค้นหาคำ';

  @override
  String get dictionary_recent => 'ค้นหาล่าสุด';

  @override
  String get dictionary_recent_none => 'คำที่คุณค้นหาจะแสดงที่นี่';

  @override
  String get dictionary_cleared => 'ล้างรายการแล้ว';

  @override
  String get download_limits => 'ขีดจำกัด';

  @override
  String get download_room => 'พื้นที่สำหรับการดาวน์โหลด';

  @override
  String get download_room_desc =>
      'การดาวน์โหลดล่วงหน้าและอัตโนมัติจะหยุดที่นี่';

  @override
  String get download_hours_only => 'เฉพาะบางช่วงเวลา';

  @override
  String get download_hours_only_desc =>
      'รายการที่เข้าคิวเองจะรอช่วงเวลานั้น ส่วนที่คุณเริ่มจะทำทันที';

  @override
  String get download_hours_from => 'ตั้งแต่';

  @override
  String get download_hours_to => 'ถึง';

  @override
  String get waiting_for_room => 'รอพื้นที่';

  @override
  String waiting_until(String time) {
    return 'รอจนถึง $time';
  }

  @override
  String get download_room_full => 'การดาวน์โหลดถึงขีดจำกัดแล้ว';

  @override
  String download_room_full_ask(String size) {
    return 'ใช้พื้นที่ $size ขึ้นไป จะดาวน์โหลดต่อหรือไม่';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'การดาวน์โหลดถึง $size แล้ว รอพื้นที่ $count รายการ';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'รายการที่เข้าคิวเองจะเริ่มตั้งแต่ $from ถึง $to รออยู่ $count รายการ';
  }

  @override
  String get download_room_raise => 'เพิ่มขีดจำกัด';

  @override
  String get download_now => 'ดาวน์โหลดเลย';

  @override
  String get tracker_volumes => 'เล่ม';

  @override
  String get bangumi_token => 'โทเค็นการเข้าถึง';

  @override
  String get bangumi_token_how =>
      'สร้างโทเค็นการเข้าถึงในหน้าของ Bangumi คัดลอกแล้ววางที่นี่ โทเค็นใช้ได้นานสุดหนึ่งปี';

  @override
  String get bangumi_token_open => 'เปิดหน้าโทเค็นของ Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi ไม่รับโทเค็นนี้';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'โทเค็น Bangumi ของคุณจะหมดอายุในอีก $days วัน',
      zero: 'โทเค็น Bangumi ของคุณหมดอายุวันนี้',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'โทเค็นใหม่';

  @override
  String tracker_dropped_at(int number) {
    return 'เลิกที่ $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'นับตอนที่ $number แล้ว';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'นับบทที่ $number แล้ว';
  }

  @override
  String get tracker_nothing_to_count => 'นับถึงตอนจบแล้ว';

  @override
  String get danmaku_find => 'ค้นหาดันมาคุ';

  @override
  String get danmaku_other_sites => 'เว็บไซต์อื่น';

  @override
  String danmaku_comments_count(String count) {
    return '$count ความคิดเห็น';
  }

  @override
  String get danmaku_from_source => 'จากแหล่งที่มา';

  @override
  String get danmaku_from_other_sites => 'ดันมาคุจากเว็บไซต์อื่น';

  @override
  String get danmaku_searching => 'กำลังค้นหา';

  @override
  String get danmaku_not_there => 'ไม่มี';

  @override
  String get danmaku_choose => 'เลือก';

  @override
  String get danmaku_use_it => 'ใช้อันนี้';

  @override
  String danmaku_no_answer(String site) {
    return '$site ไม่ตอบ';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'ยาว $theirs วิดีโอนี้ยาว $ours';
  }

  @override
  String get danmaku_unsure_season => 'ไม่แน่ใจ: อาจเป็นซีซันอื่น';

  @override
  String danmaku_unsure_name(String name) {
    return 'ไม่แน่ใจ: พบในชื่อ $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return 'มี $show แต่ไม่มีตอนนี้';
  }

  @override
  String danmaku_video_length(String length) {
    return 'วิดีโอนี้ยาว $length';
  }

  @override
  String get danmaku_choose_show => 'เลือกเรื่อง';

  @override
  String get danmaku_choose_episode => 'เลือกตอน';

  @override
  String get danmaku_choice_stays =>
      'ตัวเลือกของคุณจะใช้กับเรื่องนี้ ตอนถัดไปจะตามมาเอง';

  @override
  String get danmaku_search_again => 'ค้นหาเองอีกครั้ง';

  @override
  String next_in(int seconds) {
    return 'ถัดไปใน $seconds วิ';
  }
}
