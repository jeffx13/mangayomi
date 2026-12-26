// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get library => '书架';

  @override
  String get updates => '更新';

  @override
  String get history => '历史';

  @override
  String get browse => '浏览';

  @override
  String get more => '更多';

  @override
  String get show_more => '展开';

  @override
  String get show_less => '收起';

  @override
  String get open_random_entry => '随机打开作品';

  @override
  String get import => '导入';

  @override
  String get open_video_files => '打开视频文件';

  @override
  String get filter => '筛选';

  @override
  String get ignore_filters => '忽略\n筛选';

  @override
  String get downloaded => '已下载';

  @override
  String get unread => '未读';

  @override
  String get unwatched => '未观看';

  @override
  String get started => '已开始';

  @override
  String get bookmarked => '已加书签';

  @override
  String get sort => '排序';

  @override
  String get alphabetically => '按字母顺序';

  @override
  String get last_read => '上次阅读';

  @override
  String get last_watched => '上次观看';

  @override
  String get last_update_check => '上次检查更新';

  @override
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将从书架删除这部作品的全部$entryTypePlural（共 $count 个）。',
      one: '将从书架删除这部作品仅有的$entryType。',
    );
    return '$_temp0\n这部作品也会从书架移除。\n\n注意：文件本身不会删除。';
  }

  @override
  String get chapter => '章节';

  @override
  String get episode => '剧集';

  @override
  String get unread_count => '未读数量';

  @override
  String get unwatched_count => '未看数量';

  @override
  String get latest_chapter => '最新章节';

  @override
  String get latest_episode => '最新一集';

  @override
  String get date_added => '添加日期';

  @override
  String get display => '显示';

  @override
  String get display_mode => '显示模式';

  @override
  String get compact_grid => '紧凑网格';

  @override
  String get compression_level => '压缩级别';

  @override
  String compression_info(Object level) {
    return '压缩率越高，备份文件占用的空间越小，但会消耗更多的CPU。默认值：$level';
  }

  @override
  String get comfortable_grid => '舒适网格';

  @override
  String get cover_only_grid => '仅封面网格';

  @override
  String get list => '列表';

  @override
  String get badges => '徽章';

  @override
  String get downloaded_chapters => '已下载章节';

  @override
  String get downloaded_episodes => '已下载剧集';

  @override
  String get language => '语言';

  @override
  String get tabs => '标签页';

  @override
  String get show_category_tabs => '显示分类标签';

  @override
  String get show_numbers_of_items => '显示作品数量';

  @override
  String get other => '其他';

  @override
  String get show_continue_reading_buttons => '显示继续阅读按钮';

  @override
  String get show_continue_watching_buttons => '显示继续观看按钮';

  @override
  String get empty_library => '书架是空的';

  @override
  String get search => '搜索';

  @override
  String get no_recent_updates => '最近没有更新';

  @override
  String get remove_everything => '全部移除';

  @override
  String get read_again => '重新阅读';

  @override
  String get watch_again => '重新观看';

  @override
  String remove_history_msg(String tab) {
    return '清除“$tab”标签页的历史记录？其他标签页不受影响。';
  }

  @override
  String remove_updates_msg(String tab) {
    return '清除“$tab”标签页的更新记录？其他标签页不受影响。';
  }

  @override
  String get ok => '好';

  @override
  String get done => '完成';

  @override
  String get cancel => '取消';

  @override
  String get remove => '移除';

  @override
  String get last_used => '上次使用';

  @override
  String get pinned => '已固定';

  @override
  String get sources => '来源';

  @override
  String get install => '安装';

  @override
  String get update => '更新';

  @override
  String update_named(String name) {
    return '更新 $name';
  }

  @override
  String get latest => '最新';

  @override
  String get extensions => '扩展';

  @override
  String get no_extension_repositories => '还没有扩展仓库';

  @override
  String get add_repository => '添加仓库';

  @override
  String get no_extensions_listed => '没有可显示的扩展';

  @override
  String get manage_repositories => '仓库';

  @override
  String get migrate => '更换来源';

  @override
  String get mass_migration_title => '全部更换来源';

  @override
  String get mass_migration_leave_title => '停止更换来源？';

  @override
  String get mass_migration_leave_msg => '已更换的作品保持更换，其余保持原样。';

  @override
  String get mass_migration_preview_items => '选择作品';

  @override
  String get mass_migration_destination_source => '新来源';

  @override
  String get mass_migration_no_library_items => '书架中没有作品';

  @override
  String get mass_migration_no_destination_sources => '没有安装其他来源。';

  @override
  String get mass_migration_installed => '已安装';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => '选择新来源';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '正在 $source · $language 中查找匹配项';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return '第 $current/$total 部作品';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return '已匹配：$count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return '未匹配：$count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '核对 $source 的匹配结果';
  }

  @override
  String mass_migration_found_matches(int count) {
    return '找到匹配：$count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return '无匹配：$count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return '将更换：$count';
  }

  @override
  String get mass_migration_finish_review => '完成核对';

  @override
  String mass_migration_migrate_selected(int count) {
    return '更换 $count 部作品的来源';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '正在更换到 $source';
  }

  @override
  String get mass_migration_no_items_selected => '未选择任何作品。';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return '正在更换第 $current/$total 部';
  }

  @override
  String get mass_migration_complete => '来源已更换';

  @override
  String get mass_migration_complete_success_message => '所选作品均已更换来源。';

  @override
  String get mass_migration_complete_partial_message => '已完成，但仍有几部作品需要处理。';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => '已处理';

  @override
  String get mass_migration_matched => '已匹配';

  @override
  String get mass_migration_migrated => '已更换';

  @override
  String get mass_migration_skipped => '已跳过';

  @override
  String get mass_migration_failed => '失败';

  @override
  String get mass_migration_failed_items => '失败的作品';

  @override
  String get mass_migration_exit => '完成';

  @override
  String get mass_migration_no_destination_match => '目标来源中未找到匹配';

  @override
  String get mass_migration_no_destination_chapters => '新来源没有任何章节，无法更换此作品的来源。';

  @override
  String get mass_migration_no_destination_episodes => '新来源没有任何剧集，无法更换此作品的来源。';

  @override
  String mass_migration_query(Object query) {
    return '搜索词：$query';
  }

  @override
  String get mass_migration_skip => '跳过';

  @override
  String get mass_migration_loading => '正在加载...';

  @override
  String get loading => '正在加载';

  @override
  String get mass_migration_choose_another_result => '选择其他结果';

  @override
  String mass_migration_and_more_chapters(int count) {
    return '另有 $count 章…';
  }

  @override
  String get mass_migration_unknown_title => '未知标题';

  @override
  String get mass_migration_unknown_match => '未知匹配';

  @override
  String get mass_migration_unknown_source => '未知来源';

  @override
  String get migrate_confirm => '更换来源？';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters。';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters，最新 $date。';
  }

  @override
  String migrate_yours(int count) {
    return '现有：$count。';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return '现有：$count，已看到 $place。';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更换来源会删除原作品的下载内容。',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return '新来源没有列出的$chapters上的书签、划线和笔记将丢失。';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return '第 $first–$last 集';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return '第 $first–$last 章';
  }

  @override
  String get clean_database => '清理数据库';

  @override
  String cleaned_database(num x) {
    return '数据库已清理！已移除 $x 个条目';
  }

  @override
  String get clean_database_desc => '移除不在书架中的作品及其历史记录。本地文件保留。';

  @override
  String get incognito_mode => '无痕模式';

  @override
  String get incognito_mode_description => '暂停阅读历史';

  @override
  String mode_turned_off(String mode) {
    return '已关闭$mode';
  }

  @override
  String get downloaded_only => '仅已下载';

  @override
  String get downloaded_only_description => '书架中只显示已下载的作品';

  @override
  String get download_queue => '下载队列';

  @override
  String get categories => '分类';

  @override
  String get statistics => '统计';

  @override
  String get stats_days => '每天';

  @override
  String get stats_week => '周';

  @override
  String get stats_month => '月';

  @override
  String get stats_year => '年';

  @override
  String get stats_this_week => '本周';

  @override
  String get stats_week_figure => '本周';

  @override
  String stats_day_count(int count) {
    return '$count 天';
  }

  @override
  String get stats_this_month => '本月';

  @override
  String get stats_this_year => '今年';

  @override
  String get stats_in_a_row => '连续';

  @override
  String get stats_words_saved => '个生词';

  @override
  String get stats_minutes_a_day => '每天分钟数';

  @override
  String get stats_hours_a_month => '每月小时数';

  @override
  String stats_counted_since(String date) {
    return '从 $date 开始统计，之前的没有记录。';
  }

  @override
  String get stats_nothing => '没有阅读或观看';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 字';
  }

  @override
  String stats_words(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 词';
  }

  @override
  String get audiobook => '有声书';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get open_source_licenses => '开源许可证';

  @override
  String get open_source_licenses_subtitle => 'Tabiyomi 所使用的软件包及其许可证';

  @override
  String get open_source_licenses_empty => '没有可用的许可证信息。';

  @override
  String get help => '帮助';

  @override
  String get no_downloads => '无下载';

  @override
  String get edit_categories => '编辑分类';

  @override
  String get add => '添加';

  @override
  String get add_category => '添加分类';

  @override
  String get update_these_titles => '更新这些作品';

  @override
  String get show_in_the_library => '在书架中显示';

  @override
  String get all_categories => '所有分类';

  @override
  String get all_categories_hint => '排序、添加、删除';

  @override
  String category_hidden(String name) {
    return '已隐藏“$name”';
  }

  @override
  String get name => '名称';

  @override
  String label_value(Object label, Object value) {
    return '$label：$value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => '已有同名分类！';

  @override
  String get delete_category => '删除分类';

  @override
  String delete_category_msg(Object name) {
    return '要删除分类“$name”吗？';
  }

  @override
  String get rename_category => '重命名分类';

  @override
  String get general => '通用';

  @override
  String get app_language => '应用语言';

  @override
  String get default_subtitle_language => '默认字幕语言';

  @override
  String get appearance => '外观';

  @override
  String get theme => '主题';

  @override
  String get dark_mode => '深色模式';

  @override
  String get follow_system_theme => '跟随系统';

  @override
  String get on => '开';

  @override
  String get off => '关';

  @override
  String get pure_black_dark_mode => '纯黑背景';

  @override
  String get tint_surfaces_with_palette => '背景着色';

  @override
  String get tint_surfaces_with_palette_subtitle => '背景、卡片和栏也带上颜色，而不只是按钮';

  @override
  String get timestamp => '日期';

  @override
  String get relative_timestamp => '相对日期';

  @override
  String get relative_timestamp_short => '简短（今天、昨天）';

  @override
  String get relative_timestamp_long => '详细（3 天前）';

  @override
  String get date_format => '日期格式';

  @override
  String get reader => '阅读器';

  @override
  String get refresh => '刷新';

  @override
  String get reader_subtitle => '显示、页面、操作、章节';

  @override
  String get reading_mode_vertical => '垂直';

  @override
  String get reading_mode_left_to_right => '从左到右';

  @override
  String get reading_mode_right_to_left => '从右到左';

  @override
  String get reading_mode_vertical_continuous => '垂直连续';

  @override
  String get reading_mode_webtoon => '条漫';

  @override
  String get double_tap_animation_speed => '双击动画速度';

  @override
  String get double_tap => '双击';

  @override
  String get zoom => '缩放';

  @override
  String get panel_by_panel => '逐格阅读';

  @override
  String get sharpen_pages => '锐化模糊页面';

  @override
  String get normal => '正常';

  @override
  String get fast => '快';

  @override
  String get no_animation => '无动画';

  @override
  String get animate_page_transitions => '翻页动画';

  @override
  String get crop_borders => '裁剪边框';

  @override
  String get downloads => '下载';

  @override
  String get download_location => '下载位置';

  @override
  String get custom_location => '自定义位置';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': '我的 iPad',
      'other': '我的 iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => '仅在 Wi-Fi 下';

  @override
  String get save_as_cbz_archive => '保存为CBZ档案';

  @override
  String get delete_download_after_reading => '读完或看完后删除下载内容';

  @override
  String get delete_after_reading_slot => '删除哪个章节或剧集';

  @override
  String get delete_after_reading_last => '刚读完或看完的那个';

  @override
  String delete_after_reading_nth(int n) {
    return '往前 $n 个章节或剧集';
  }

  @override
  String get delete_after_reading_slot_subtitle => '保留几个已读章节或已看剧集，方便离线时回看。';

  @override
  String get delete_bookmarked_after_reading => '同时删除已加书签的章节和剧集';

  @override
  String get auto_download => '自动下载';

  @override
  String get download_new_chapters => '下载新章节';

  @override
  String get download_new_chapters_subtitle => '书架更新后，将书架中作品新增的未读章节加入下载队列';

  @override
  String get download_new_chapters_included => '仅限这些分类';

  @override
  String get download_new_chapters_excluded => '这些分类除外';

  @override
  String get download_new_chapters_all_categories => '所有分类';

  @override
  String get download_ahead => '阅读时提前下载';

  @override
  String get download_ahead_subtitle => '阅读书架中作品的已下载章节时，自动下载后面的未读章节。';

  @override
  String download_ahead_count(int n) {
    return '接下来的 $n 个章节';
  }

  @override
  String get download_ahead_watching => '观看时提前下载';

  @override
  String get download_ahead_watching_subtitle => '观看书架中作品的已下载剧集时，自动下载后面的未看剧集。';

  @override
  String download_ahead_episodes(int n) {
    return '接下来的 $n 集';
  }

  @override
  String get concurrent_downloads => '并发下载';

  @override
  String get only_include_pinned_sources => '仅包含已固定的来源';

  @override
  String get nsfw_sources => 'NSFW（18+）来源';

  @override
  String get nsfw_sources_show => '在来源和扩展列表中显示';

  @override
  String get nsfw_sources_info => '这不会阻止非官方或可能被错误标记的扩展在应用内显示NSFW（18+）内容';

  @override
  String get version => '版本';

  @override
  String get check_for_update => '检查更新';

  @override
  String get release_notes => '更新说明';

  @override
  String get logs_on => '启用日志';

  @override
  String get share_app_logs => '分享应用日志';

  @override
  String get no_app_logs => '没有可用的 logs.txt 文件！';

  @override
  String get failed => '失败！';

  @override
  String n_days_ago(Object days) {
    return '$days天前';
  }

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get a_week_ago => '一周前';

  @override
  String get next_week => '下周';

  @override
  String get add_to_library => '加入书架';

  @override
  String get completed => '已完成';

  @override
  String get ongoing => '进行中';

  @override
  String get on_hiatus => '停更中';

  @override
  String get canceled => '已取消';

  @override
  String get publishing_finished => '连载结束';

  @override
  String get unknown => '未知';

  @override
  String get error => '错误';

  @override
  String error_with_message(Object error) {
    return '错误：$error';
  }

  @override
  String get no_pages_available => '错误：无可用页面';

  @override
  String get set_categories => '设置分类';

  @override
  String get edit => '编辑';

  @override
  String get in_library => '已在书架';

  @override
  String get filter_scanlator_groups => '筛选汉化组';

  @override
  String get reset => '重置';

  @override
  String get source_title => '来源标题';

  @override
  String get create_extension => '创建扩展';

  @override
  String get developer_mode => '开发者模式';

  @override
  String get developer_mode_subtitle => '显示扩展开发者工具（创建扩展、编辑代码）';

  @override
  String get choose_extension_language => '选择扩展语言';

  @override
  String get lang => '语言';

  @override
  String get base_url => '基础 URL';

  @override
  String get api_url_optional => 'API URL（可选）';

  @override
  String get icon_url => '图标 URL';

  @override
  String get source_icon_url => '来源图标 URL';

  @override
  String get notes => '备注';

  @override
  String get extension_name_example => '例如：myAnime';

  @override
  String get language_code_example => '例如：zh';

  @override
  String get base_url_example => '例如：https://example.com';

  @override
  String get api_url_example => '例如：https://api.example.com';

  @override
  String get extension_notes_example => '例如：此扩展需要登录';

  @override
  String get type => '类型';

  @override
  String get target => '目标';

  @override
  String get source_type_single => '单一';

  @override
  String get source_type_multi => '多源';

  @override
  String get source_type_torrent => '种子 (Torrent)';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader 编译 JS';

  @override
  String get source_created_successfully => '来源创建成功';

  @override
  String get source_updated_successfully => '来源更新成功';

  @override
  String get source_already_exists => '来源已存在';

  @override
  String get error_when_creating_source => '创建来源时出错';

  @override
  String get error_when_updating_source => '更新来源时出错';

  @override
  String get cookies_deleted => 'Cookie 已删除！';

  @override
  String get delete_all_cookies => '删除所有 Cookie';

  @override
  String get chapter_number => '章节号';

  @override
  String get episode_number => '集数';

  @override
  String get share => '分享';

  @override
  String n_chapters(num n) {
    return '$n章';
  }

  @override
  String missing_chapters(num count) {
    return '缺少 $count 个章节';
  }

  @override
  String get no_description => '无描述';

  @override
  String get resume => '继续';

  @override
  String get read => '阅读';

  @override
  String get watch => '观看';

  @override
  String get popular => '热门';

  @override
  String get open_in_browser => '在浏览器中打开';

  @override
  String get clear_cookie => '清除Cookie';

  @override
  String get show_page_number => '显示页码';

  @override
  String get from_library => '来自书架';

  @override
  String get downloaded_chapter => '已下载章节';

  @override
  String get all_pages => '全部页面';

  @override
  String page(Object page) {
    return '第 $page 页';
  }

  @override
  String get global_search => '全局搜索';

  @override
  String get color_blend_level => '着色浓度';

  @override
  String get accent_from_covers => '从封面取色';

  @override
  String get accent_from_covers_subtitle => '作品页面的按钮和链接使用封面的颜色';

  @override
  String get own_color => '自定义颜色';

  @override
  String get own_color_hue => '色相';

  @override
  String get own_color_lightness => '明度';

  @override
  String get own_color_hex => '十六进制代码';

  @override
  String get own_color_hex_help => '6 个字符：0-9 和 A-F。';

  @override
  String get own_color_use => '使用此颜色';

  @override
  String get app_icon => '图标';

  @override
  String get app_icon_failed => '无法更换图标';

  @override
  String get color_persimmon => '柿色';

  @override
  String get color_pine => '松绿';

  @override
  String current(Object char) {
    return '当前 $char';
  }

  @override
  String finished(Object char) {
    return '完成 $char';
  }

  @override
  String next(Object char) {
    return '下一个 $char';
  }

  @override
  String previous(Object char) {
    return '上一个 $char';
  }

  @override
  String get no_result => '无结果';

  @override
  String settings_search_none(String query) {
    return '没有找到与“$query”相关的设置';
  }

  @override
  String get send => '发送';

  @override
  String get delete => '删除';

  @override
  String get start_downloading => '立即开始下载';

  @override
  String get retry => '重试';

  @override
  String download_failed_for(String chapter, String reason) {
    return '无法下载 $chapter：$reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '已下载 $done 个，$failed 个失败';
  }

  @override
  String get waiting_for_wifi => '等待 Wi-Fi';

  @override
  String get waiting_for_network => '等待网络';

  @override
  String get downloads_wait_for_network => '没有网络连接，恢复后将继续下载。';

  @override
  String get download_no_video => '来源没有返回可下载的视频';

  @override
  String get download_source_timeout => '来源未能及时响应';

  @override
  String get cancel_all_downloads => '取消全部下载';

  @override
  String get cancel_all_downloads_msg => '取消队列中的全部下载？已保存的部分将被删除。';

  @override
  String get clear_failed_downloads => '清除失败项';

  @override
  String get clear_failed_downloads_msg => '从队列中移除失败的下载？';

  @override
  String update_check_failed(String reason) {
    return '无法检查更新：$reason';
  }

  @override
  String get retry_failed => '重试失败项';

  @override
  String get backup_created => '备份已创建';

  @override
  String backup_failed(String reason) {
    return '备份失败：$reason';
  }

  @override
  String get backup_unrecognized => '此文件不是可恢复的备份。';

  @override
  String restore_failed(String reason) {
    return '无法恢复：$reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return '备份已恢复，但尚未同步：$reason\n下次同步时会发送。';
  }

  @override
  String get add_chapters => '添加章节';

  @override
  String get delete_chapters => '从书架中删除？';

  @override
  String get local_chapters_files_stay => '文件本身不会被删除，重新扫描后可能会再次出现。';

  @override
  String get default0 => '默认';

  @override
  String get total_chapters => '总章节数';

  @override
  String get total_episodes => '总集数';

  @override
  String get import_files => '文件';

  @override
  String get split_epub_chapters => '分章节导入';

  @override
  String get split_epub_chapters_description => '将每个EPUB章节作为单独条目导入';

  @override
  String get dont_split_epub_chapters => '不拆分';

  @override
  String get nothing_read_recently => '最近没有阅读记录';

  @override
  String get nothing_watched_recently => '最近没有观看记录';

  @override
  String get status => '状态';

  @override
  String get not_started => '未开始';

  @override
  String get score => '评分';

  @override
  String get start_date => '开始日期';

  @override
  String get finish_date => '完成日期';

  @override
  String get reading => '在读';

  @override
  String get on_hold => '搁置';

  @override
  String get dropped => '已放弃';

  @override
  String get plan_to_read => '计划阅读';

  @override
  String get re_reading => '重读';

  @override
  String get chapters => '章节';

  @override
  String get add_tracker => '添加追踪';

  @override
  String get one_tracker => '1个追踪器';

  @override
  String n_tracker(Object n) {
    return '$n个追踪器';
  }

  @override
  String get tracking => '追踪';

  @override
  String get syncing => '同步';

  @override
  String get sync_starting => '开始同步...';

  @override
  String get sync_finished => '同步完成';

  @override
  String get sync_pair_anew => '重新配对';

  @override
  String get sync_unpaired => '配对已解除';

  @override
  String get sync_away_help => '请让两台设备处于同一网络或 Tailscale。';

  @override
  String get sync_away => '连不上主机';

  @override
  String get sync_with_this_device => '与本设备上的主机';

  @override
  String sync_with_host(String server) {
    return '与 $server 上的主机';
  }

  @override
  String get sync_never => '尚未同步';

  @override
  String sync_last(String when) {
    return '上次同步：$when';
  }

  @override
  String sync_synced_at(String time) {
    return '已于 $time 同步';
  }

  @override
  String get sync_failed => '同步失败';

  @override
  String get sync_restore_in_progress => '已跳过同步 — 正在恢复备份';

  @override
  String sync_progress_percent(Object percent) {
    return '正在同步… $percent%';
  }

  @override
  String get sync_progress_indeterminate => '正在同步…';

  @override
  String get sync_button_sync => '立即同步';

  @override
  String get sync_button_upload => '仅上传';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': '这部 iPhone ',
      'ipad': '这台 iPad ',
      'computer': '这台电脑',
      'other': '此设备',
    });
    return '主机采用$_temp0的书架';
  }

  @override
  String get sync_button_upload_info => '本设备的数据会覆盖主机上同样存在的数据。主机上的任何内容都不会被删除。';

  @override
  String get sync_button_download => '仅下载';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': '这部 iPhone ',
      'ipad': '这台 iPad ',
      'computer': '这台电脑',
      'other': '此设备',
    });
    return '$_temp0从主机获取所有内容';
  }

  @override
  String get sync_button_download_info => '从主机拉取全部数据。本设备上的任何内容都不会被删除。';

  @override
  String get sync_status_unauthorized => '请重新与主机配对。';

  @override
  String get sync_on => '自动同步';

  @override
  String get sync_auto => '应用打开期间也同步';

  @override
  String get sync_once => '单向同步一次';

  @override
  String get sync_devices => '设备';

  @override
  String get sync_when_info => '打开、离开和返回应用时';

  @override
  String get sync_auto_off => '关闭';

  @override
  String get sync_auto_5_minutes => '每5分钟';

  @override
  String get sync_auto_10_minutes => '每10分钟';

  @override
  String get sync_auto_30_minutes => '每30分钟';

  @override
  String get sync_auto_1_hour => '每小时';

  @override
  String get sync_auto_3_hours => '每3小时';

  @override
  String get sync_auto_6_hours => '每6小时';

  @override
  String get sync_auto_12_hours => '每12小时';

  @override
  String get description => '描述';

  @override
  String get reorder_navigation => '自定义导航';

  @override
  String get reorder_navigation_description => '按需调整导航项的顺序和显示';

  @override
  String get nav_always_shown => '始终显示';

  @override
  String get nav_not_shown => '不在底栏中';

  @override
  String nav_shown_as(String name) {
    return '底栏中显示为$name';
  }

  @override
  String get nav_order_help => '拖动可调整顺序。“书架”和“动态”只开启一项时，使用该项的名称。';

  @override
  String get tab_bar => '标签栏';

  @override
  String get tab_bar_glass => '玻璃';

  @override
  String get tab_bar_plain => '普通';

  @override
  String get tab_bar_small => '小巧';

  @override
  String get show_updates_badge => '显示新章节角标';

  @override
  String get show_updates_badge_description => '统计自上次打开“更新”以来发现的章节数';

  @override
  String get full_screen_player => '使用全屏';

  @override
  String episode_progress(Object n) {
    return '看到 $n';
  }

  @override
  String n_episodes(int n) {
    return '$n集';
  }

  @override
  String missing_episodes(num count) {
    return '缺少 $count 集';
  }

  @override
  String get manga_sources => '漫画来源';

  @override
  String get anime_sources => '动画来源';

  @override
  String get novel_sources => '小说来源';

  @override
  String get anime_extensions => '动画扩展';

  @override
  String get manga_extensions => '漫画扩展';

  @override
  String get novel_extensions => '小说扩展';

  @override
  String get extension_settings => '扩展设置';

  @override
  String get anime => '动画';

  @override
  String get manga => '漫画';

  @override
  String get novel => '小说';

  @override
  String get library_no_category_exist => '你还没有任何分类';

  @override
  String get watching => '观看中';

  @override
  String get plan_to_watch => '计划观看';

  @override
  String get re_watching => '重看';

  @override
  String get episodes => '剧集';

  @override
  String get download => '下载';

  @override
  String get upload => '上传';

  @override
  String get new_update_available => '有新更新可用';

  @override
  String get searching_for_updates => '正在搜索更新...';

  @override
  String get no_new_updates_available => '没有新的更新可用';

  @override
  String get uninstall => '卸载';

  @override
  String uninstall_extension(Object ext) {
    return '卸载 $ext 扩展？';
  }

  @override
  String double_tap_search_hint(Object type) {
    return '双击以搜索全部 $type';
  }

  @override
  String get show_nav_double_tap_tooltip => '显示双击搜索提示';

  @override
  String get show_nav_double_tap_tooltip_subtitle => '在“书架”标签上显示提示，说明双击可打开全局搜索';

  @override
  String already_in_library(Object source, Object title) {
    return '《$title》已在你的书架中（来源：$source）。';
  }

  @override
  String get add_anyway => '仍然添加';

  @override
  String get extension_detail => '扩展详情';

  @override
  String get scale_type => '缩放类型';

  @override
  String get scale_type_fit_screen => '适合屏幕';

  @override
  String get scale_type_stretch => '填充';

  @override
  String get scale_type_fit_width => '适合宽度';

  @override
  String get scale_type_fit_height => '适合高度';

  @override
  String get scale_type_original_size => '原始大小';

  @override
  String get page_preload_amount => '预加载页数';

  @override
  String get page_preload_amount_subtitle =>
      '阅读时提前加载的页数。数值越大，阅读越流畅，但占用的缓存和流量也越多。';

  @override
  String get image_loading_error => '无法加载此图片';

  @override
  String get page_error_no_connection => '无法连接';

  @override
  String get page_error_busy => '服务器繁忙';

  @override
  String get page_error_not_found => '页面不存在';

  @override
  String get add_episodes => '添加集数';

  @override
  String get video_quality => '画质';

  @override
  String get video_subtitle => '字幕';

  @override
  String get check_for_extension_updates => '检查扩展更新';

  @override
  String get auto_extensions_updates => '自动更新扩展';

  @override
  String get check_for_app_updates => '启动时检查应用更新';

  @override
  String get reading_mode => '阅读模式';

  @override
  String get custom_filter => '自定义筛选';

  @override
  String get background_from_page => '跟随页面';

  @override
  String get background_from_page_hint => '翻页时背景取自每页边缘的颜色；条漫保持黑色';

  @override
  String get background_color => '背景颜色';

  @override
  String get white => '白色';

  @override
  String get black => '黑色';

  @override
  String get grey => '灰色';

  @override
  String get automaic => '自动';

  @override
  String get load_more => '加载更多';

  @override
  String get cancel_all_for_this_series => '取消此作品的全部下载';

  @override
  String get move_to_top => '移到顶部';

  @override
  String get move_series_to_top => '整部作品移到顶部';

  @override
  String get move_to_bottom => '移到底部';

  @override
  String get move_series_to_bottom => '整部作品移到底部';

  @override
  String get login => '登录';

  @override
  String login_into(Object tracker) {
    return '登录到 $tracker';
  }

  @override
  String get email_adress => '电子邮件地址';

  @override
  String get wrong_email_or_password => '邮箱或密码错误';

  @override
  String get password => '密码';

  @override
  String log_out_from(Object tracker) {
    return '要退出 $tracker 的登录吗？';
  }

  @override
  String get log_out => '退出登录';

  @override
  String get update_pending => '待更新';

  @override
  String get update_all => '更新全部';

  @override
  String get backup_and_restore => '备份和恢复';

  @override
  String get create_backup => '创建备份';

  @override
  String get backup_now_without_keys => '全部内容，不含密钥和登录信息';

  @override
  String get backup_now_all => '全部内容，含密钥和登录信息';

  @override
  String get back_up_now => '立即备份';

  @override
  String get restore_backup => '恢复备份';

  @override
  String get encrypt_backups => '加密备份';

  @override
  String get encrypt_backups_info => '使用 AES 加密和密码保护备份文件';

  @override
  String get no_secure_storage => '未找到安全存储';

  @override
  String get no_keyring_warning =>
      '当前系统没有密钥环服务（如 Linux 上的 gnome-keyring 或 kwallet），无法安全存储密码。\n\n是否改为不加密地保存在应用的本地数据库中？任何能访问此设备上应用数据的人都能读到它。';

  @override
  String get backup_store_unencrypted => '不加密存储';

  @override
  String get enter_backup_password => '输入备份密码';

  @override
  String get incorrect_password_try_again => '密码错误，请重试。';

  @override
  String get set_backup_password => '设置备份密码';

  @override
  String get confirm_password => '确认密码';

  @override
  String get passwords_do_not_match => '密码不匹配';

  @override
  String get password_required_to_restore => '需要密码才能恢复此备份。';

  @override
  String get backup_frequency => '备份频率';

  @override
  String get backup_location => '备份位置';

  @override
  String get backup_and_restore_warning_info => '你应该在其他地方保存备份副本';

  @override
  String get every_6_hours => '每6小时';

  @override
  String get every_12_hours => '每12小时';

  @override
  String get daily => '每日';

  @override
  String get every_2_days => '每2天';

  @override
  String get weekly => '每周';

  @override
  String get restore_sync_question_title => '是否同步此次恢复？';

  @override
  String get restore_sync_question_message_replace =>
      '此设备与你的其他设备同步。现在上传恢复后的书架吗？备份中的内容会替换其他设备上的内容；备份中没有的作品仍保留在那里。选择否则不会上传任何内容。';

  @override
  String get restore_sync_question_message_merge =>
      '此设备与你的其他设备同步。是否立即同步此次恢复所做的更改？其他设备上更新的数据会保留。选择否则会在下次同步时上传。';

  @override
  String get restore_sync_question_skip => '暂不';

  @override
  String get restore_sync_question_confirm => '是，同步';

  @override
  String get restore_sync_disabled_question_title => '同步当前已禁用';

  @override
  String get restore_sync_disabled_question_message => '同步已关闭。是否重新开启并上传恢复的数据？';

  @override
  String get restore_sync_question_reenable => '是，重新开启并同步';

  @override
  String get restore_sync_question_keep_disabled => '保持禁用';

  @override
  String get restore_sync_uploading => '正在同步恢复的数据…';

  @override
  String get restore_sync_upload_success => '恢复的数据已同步';

  @override
  String get services => '服务';

  @override
  String get tracking_warning_info => '你阅读或观看的进度会发送到这些网站。在作品页面的“追踪”中关联作品。';

  @override
  String get use_page_tap_zones => '点按两侧翻页';

  @override
  String get manage_trackers => '管理追踪器';

  @override
  String get restore => '恢复';

  @override
  String get restore_here => '恢复到此设备';

  @override
  String get save_as => '另存为';

  @override
  String get backups => '备份';

  @override
  String get by_name => '按名称';

  @override
  String get chapter_order => '章节顺序';

  @override
  String get sort_in_order => '按顺序';

  @override
  String get sort_by_date => '按日期';

  @override
  String get sort_by_group => '按汉化组';

  @override
  String get sort_first_to_last => '从前到后';

  @override
  String get sort_last_to_first => '从后到前';

  @override
  String get sort_oldest_first => '最早的在前';

  @override
  String get sort_newest_first => '最新的在前';

  @override
  String get sort_a_to_z => 'A 到 Z';

  @override
  String get sort_z_to_a => 'Z 到 A';

  @override
  String get use_for_all_manga => '用于所有漫画';

  @override
  String get use_for_all_novels => '用于所有小说';

  @override
  String get use_for_all_anime => '用于所有动画';

  @override
  String get default_order_changed => '默认顺序已更改';

  @override
  String get installed => '已安装';

  @override
  String get auto_scroll => '自动滚动';

  @override
  String get auto_scroll_continuous_only => '仅在连续阅读模式下可用';

  @override
  String get video_audio => '音频';

  @override
  String get player => '播放器';

  @override
  String get markEpisodeAsSeenSetting => '何时将剧集标为已看';

  @override
  String get mark_duplicate_chapters_read => '将重复的章节号标记为已读';

  @override
  String get skip_read_chapters => '跳过已读章节';

  @override
  String get skip_read_chapters_subtitle => '切换到下一章或上一章时，跳过已读的章节。';

  @override
  String get skip_filtered_chapters => '跳过被筛选的章节';

  @override
  String get skip_duplicate_chapters => '跳过重复章节';

  @override
  String get skip_duplicate_chapters_subtitle =>
      '每个章节号只阅读一份；有多个版本时，优先选择同一汉化组的版本。';

  @override
  String get default_playback_speed_length => '默认播放速度';

  @override
  String get updateProgressAfterReading => '阅读后更新进度';

  @override
  String get no_sources_installed => '未安装任何来源！';

  @override
  String get show_extensions => '显示扩展';

  @override
  String get skip_back_forward_by => '快退和快进时长';

  @override
  String get skip_back_forward_by_info => '用于播放器、锁定屏幕和朗读';

  @override
  String get enable_auto_skip => '自动跳过';

  @override
  String get aniskip_button_timeout => '跳过按钮停留时长';

  @override
  String get skip_opening => '跳过片头';

  @override
  String get skip_ending => '跳过片尾';

  @override
  String get skip_recap => '跳过前情提要';

  @override
  String get openings_endings => '片头与片尾';

  @override
  String get enable_auto_skip_info => '关闭时改为显示“跳过”按钮';

  @override
  String get aniskip_about => '动漫来自 AniSkip，其他剧集和电影来自 TheIntroDB 和 IntroDB';

  @override
  String get aniskip_searching => '正在查找本集…';

  @override
  String get aniskip_no_times => '没有本集的时间';

  @override
  String get aniskip_no_show => '未找到作品';

  @override
  String get aniskip_failed => '无法加载这些时间';

  @override
  String get aniskip_show => '作品';

  @override
  String get own_skip_times => '本作品自己的时间';

  @override
  String get own_skip_times_info => '在没有观众标记的时间时使用。';

  @override
  String get skip_button_jumps => '“跳过”按钮前进时长';

  @override
  String get skip_part_opening => '片头';

  @override
  String get skip_part_ending => '片尾';

  @override
  String get skip_part_recap => '前情提要';

  @override
  String get skip_starts_at => '开始时间';

  @override
  String get skip_ending_too_long => '不会跳过：片尾须短于整集的一半';

  @override
  String get skip_ending_too_long_file => '不会跳过：片尾须短于整个文件的一半';

  @override
  String get opening_skipped => '已跳过片头';

  @override
  String get ending_skipped => '已跳过片尾';

  @override
  String get recap_skipped => '已跳过前情提要';

  @override
  String get fullscreen => '全屏';

  @override
  String get fullscreen_wayland_info =>
      '在 Wayland 下打开时不应用：将窗口切换为全屏可能导致应用卡死（Flutter 的问题）';

  @override
  String get update_library => '更新书架';

  @override
  String get update_category => '更新此分类';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed 部失败',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => '书架正在更新';

  @override
  String get next_chapter => '下一章';

  @override
  String get next_5_chapters => '后 5 章';

  @override
  String get next_10_chapters => '后 10 章';

  @override
  String get next_25_chapters => '后 25 章';

  @override
  String get all_chapters => '所有章节';

  @override
  String get next_episode => '下一集';

  @override
  String get next_5_episodes => '后 5 集';

  @override
  String get next_10_episodes => '后 10 集';

  @override
  String get next_25_episodes => '后 25 集';

  @override
  String get all_episodes => '所有剧集';

  @override
  String get cover_saved => '封面已保存';

  @override
  String get cover_save_failed => '无法保存封面';

  @override
  String get cover_share_failed => '无法分享封面';

  @override
  String get set_as_cover => '设置为封面';

  @override
  String get use_this_as_cover_art => '使用此作为封面？';

  @override
  String get save => '保存';

  @override
  String get picture_saved => '图片已保存';

  @override
  String get picture_saved_to_photos => '图片已保存到“照片”';

  @override
  String get cover_updated => '封面已更新';

  @override
  String get cover_removed => '封面已移除';

  @override
  String cover_too_large(String size) {
    return '封面图片超过 5 MB（$size MB），已跳过。';
  }

  @override
  String get all => '全部';

  @override
  String tv_category_hidden(Object name) {
    return '已隐藏“$name”· 在“全部”上长按确定键可取消隐藏';
  }

  @override
  String get tv_no_hidden_categories => '没有隐藏的分类';

  @override
  String get include_subtitles => '包含字幕';

  @override
  String get blend_mode_default => '默认';

  @override
  String get blend_mode_multiply => '正片叠底';

  @override
  String get blend_mode_screen => '滤色';

  @override
  String get blend_mode_overlay => '叠加';

  @override
  String get blend_mode_colorDodge => '颜色减淡';

  @override
  String get blend_mode_lighten => '变亮';

  @override
  String get blend_mode_colorBurn => '颜色加深';

  @override
  String get blend_mode_darken => '变暗';

  @override
  String get blend_mode_difference => '差值';

  @override
  String get blend_mode_saturation => '饱和度';

  @override
  String get blend_mode_softLight => '柔光';

  @override
  String get blend_mode_plus => '加';

  @override
  String get blend_mode_exclusion => '排除';

  @override
  String get custom_color_filter => '自定义颜色滤镜';

  @override
  String get color_filter_blend_mode => '颜色滤镜混合模式';

  @override
  String get enable_all => '启用全部';

  @override
  String get disable_all => '禁用全部';

  @override
  String get font => '字体';

  @override
  String font_download_failed(String name) {
    return '无法下载字体 $name';
  }

  @override
  String get color => '颜色';

  @override
  String get font_size => '字号';

  @override
  String get text => '文本';

  @override
  String get border => '边框';

  @override
  String get background => '背景';

  @override
  String get no_subtite_warning_message => '由于此视频中没有字幕轨道，因此无效。';

  @override
  String get grid_size => '网格大小';

  @override
  String n_per_row(Object n) {
    return '每行 $n 个';
  }

  @override
  String get horizontal_continious => '水平连续';

  @override
  String get edit_code => '编辑代码';

  @override
  String get subtitles_on_by_default => '开启字幕';

  @override
  String get subtitles_on_by_default_info => '关闭时，剧集开始时没有字幕，直到你选择字幕轨道';

  @override
  String get use_libass => '特效字幕（ASS）';

  @override
  String get use_libass_info => '按字幕自带的字体、颜色和位置显示。关闭后，所有字幕都以你的样式显示为纯文本。';

  @override
  String get override_ass_subtitles => '使用我的字幕样式';

  @override
  String get override_ass_subtitles_info =>
      '将你的大小和颜色应用到所有字幕，包括 ASS。关闭时，字幕使用默认样式';

  @override
  String get torrent_stream => '种子流';

  @override
  String get add_torrent => '添加种子';

  @override
  String get enter_torrent_hint_text => '输入磁力链接或种子文件 URL';

  @override
  String get torrent_url => '种子 URL';

  @override
  String get or => '或';

  @override
  String get advanced => '高级';

  @override
  String n_hour_ago(Object hour) {
    return '$hour小时前';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours小时前';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute分钟前';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes分钟前';
  }

  @override
  String n_day_ago(Object day) {
    return '$day天前';
  }

  @override
  String get now => '现在';

  @override
  String get storage => '存储';

  @override
  String get cache_cleared => '缓存已清除';

  @override
  String get clear_cache => '清除缓存';

  @override
  String get backup_source_accounts_info => '在来源设置中填写的账号只有在备份设有密码时才会保存';

  @override
  String get backup_keys_and_sign_ins => '密钥和登录信息';

  @override
  String get backup_keys_and_sign_ins_info => '追踪器、Cookie、翻译、AI 和朗读密钥';

  @override
  String get backup_keys_locked_note => '备份文件会用密码锁定。没有密码，任何人都无法打开。';

  @override
  String get backup_lock_title => '锁定此备份';

  @override
  String get backup_lock_info => '没有这个密码，任何人都打不开此文件，连书架也无法找回。请妥善保管。';

  @override
  String get backup_use_saved_password => '使用我的备份密码';

  @override
  String get backup_creating => '正在创建备份…';

  @override
  String get backup_opening => '正在打开备份…';

  @override
  String get backup_locked_keys_info => '此备份包含密钥和登录信息。请输入锁定它时使用的密码。';

  @override
  String get backup_damaged => '此备份文件已损坏或不完整。';

  @override
  String get backup_holds => '此备份包含：';

  @override
  String backup_sign_ins_count(int count) {
    return '$count 项登录';
  }

  @override
  String backup_keys_count(int count) {
    return '$count 个密钥';
  }

  @override
  String backup_cookie_sites(int count) {
    return '$count 个网站的 Cookie';
  }

  @override
  String backup_list_line(String what, String names) {
    return '$what：$names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    return '$count 个网站的 Cookie';
  }

  @override
  String backup_differs(String names) {
    return '本设备上的以下项目与备份不同：$names。';
  }

  @override
  String get backup_keep_device => '保留本设备的';

  @override
  String get backup_use_file => '使用备份中的';

  @override
  String get backup_came_along => '已恢复：';

  @override
  String get backup_nothing_came => '没有更改任何登录信息或密钥。';

  @override
  String get backup_by_hand =>
      '仍需手动完成：如使用同步，请重新配对；章节、剧集和书籍需重新下载或导入；电子书阅读器的设置按设备保存，需重新设置。';

  @override
  String get backup_keys_not_saved => '部分密钥或登录信息无法保存到本设备。请在设置中重新输入。';

  @override
  String get backup_password_missing => '本设备上没有备份密码。请在“备份与同步”中重新设置。';

  @override
  String get create => '创建';

  @override
  String get downloads_are_limited_to_wifi => '仅限在 Wi-Fi 下下载';

  @override
  String get android_proxy_server => 'Android 代理服务器（M-Extension-Server）';

  @override
  String get get_sync_server => '在此获取同步服务器';

  @override
  String get undefined => '未定义';

  @override
  String get remove_extensions_repo => '移除仓库地址';

  @override
  String get url_cannot_be_empty => 'URL 不能为空';

  @override
  String get repo_url => '仓库地址';

  @override
  String get invalid_url_format => 'URL 格式无效';

  @override
  String get repo_url_hint => '仓库索引或其网站地址';

  @override
  String get invalid_repo_source => '来源无效，请移除';

  @override
  String get clear_all_sources => '清除所有来源';

  @override
  String get clear_all_sources_msg => '清除所有来源，包括已安装的扩展';

  @override
  String get clear_all_sources_confirm =>
      '这会清除所有来源，包括已安装的扩展和你在代码编辑器中编写的扩展，且无法撤销。要继续吗？';

  @override
  String get sources_cleared => '已清除来源！';

  @override
  String get repo_added => '已添加仓库！';

  @override
  String get repo_already_exists => '该仓库已存在！';

  @override
  String get add_repo => '要添加此仓库吗？';

  @override
  String get add_repo_sources_to_add => '将添加以下扩展列表：';

  @override
  String get add_repo_warning => '这些仓库中的扩展会在应用内运行。请只添加你信任的仓库。';

  @override
  String get genre_search_library => '在书架中搜索此类型';

  @override
  String get genre_search_source => '在来源中浏览';

  @override
  String get source_not_added => '来源未安装';

  @override
  String get chapter_has_no_text => '这一章没有文字。';

  @override
  String get load_own_subtitles => '加载自定义字幕';

  @override
  String get search_subtitles => '在线搜索字幕...';

  @override
  String get find_subtitles => '查找字幕';

  @override
  String get subtitle_fits => '适合此视频';

  @override
  String get subtitle_hearing => '听障字幕';

  @override
  String get subtitle_on_page => '会打开网站页面';

  @override
  String get subtitle_first_line => '第一行';

  @override
  String get subtitle_second_line => '第二行';

  @override
  String get subtitle_by_itself => '自动为下一集查找字幕';

  @override
  String get subtitle_word_timeout => '无响应';

  @override
  String get subtitle_word_limit => '已达上限';

  @override
  String get subtitle_word_refused => '被拒绝';

  @override
  String get subtitle_word_unreachable => '无法连接';

  @override
  String get subtitle_word_key => '密钥无效';

  @override
  String get subtitle_switch_off => '停用';

  @override
  String get subtitle_switch_on => '启用';

  @override
  String get subtitle_add_key => '添加密钥';

  @override
  String get subtitle_change_key => '更换密钥';

  @override
  String get subtitle_keys => '字幕来源的密钥';

  @override
  String get subtitle_key_added => '已添加';

  @override
  String get subtitle_key_missing => '未添加';

  @override
  String get subtitle_key_unchecked => '已保存，但暂时无法验证';

  @override
  String get subtitle_key => '密钥';

  @override
  String get subtitle_second_delay => '第二行延迟';

  @override
  String get learning_line_back => '上一句';

  @override
  String get learning_line_again => '重听';

  @override
  String get learning_line_next => '下一句';

  @override
  String get learning_hold_to_see => '按住查看字幕';

  @override
  String get learning_all_lines => '全部台词';

  @override
  String get learning_search_lines => '搜索台词';

  @override
  String get learning_timing => '对时';

  @override
  String get learning_tap_heard => '点按你听到的那句';

  @override
  String get learning_tap_heard_info => '视频继续播放。字幕会整体移动，使这一句在此刻出现。';

  @override
  String learning_later(String seconds) {
    return '现在比文件中的时间晚 $seconds 秒';
  }

  @override
  String learning_earlier(String seconds) {
    return '现在比文件中的时间早 $seconds 秒';
  }

  @override
  String get learning_lines_so_far => '此字幕内嵌在视频文件中，台词会随播放逐句列出';

  @override
  String get learning_lines_pictures => '此字幕是图片，无法列出';

  @override
  String get learning_lines_none => '未开启字幕';

  @override
  String get learning_no_words => '此处没有找到文字';

  @override
  String get learning_read_failed => '无法识别画面';

  @override
  String extension_notes(Object notes) {
    return '备注：$notes';
  }

  @override
  String get unsupported_repo => '此仓库不是受支持的扩展索引。';

  @override
  String get adding_repo => '正在添加仓库...';

  @override
  String get repo_unreachable => '无法访问该仓库，请检查网络连接。';

  @override
  String get end_of_chapter => '章节结束';

  @override
  String get chapter_completed => '章节完成';

  @override
  String get continue_to_next_chapter => '继续往后翻，阅读下一章';

  @override
  String get no_next_chapter => '没有下一章';

  @override
  String get nothing_to_resume => '还没有可继续的内容';

  @override
  String get you_have_finished_reading => '你已读完';

  @override
  String get return_to_the_list_of_chapters => '返回章节列表';

  @override
  String get read_next => '接下来读';

  @override
  String get watch_next => '接下来看';

  @override
  String count_left(int count) {
    return '剩余 $count';
  }

  @override
  String percent_left(int percent) {
    return '剩余 $percent%';
  }

  @override
  String n_downloaded(int count) {
    return '已下载 $count';
  }

  @override
  String n_unread(int count) {
    return '未读 $count';
  }

  @override
  String n_unwatched(int count) {
    return '未观看 $count';
  }

  @override
  String get hwdec => '硬件解码器';

  @override
  String get enable_hardware_accel => '硬件加速';

  @override
  String get enable_hardware_accel_info => '视频卡顿、花屏或崩溃时，可以切换此项';

  @override
  String get track_library_navigate => '在书架中查看';

  @override
  String get track_library_add_confirm => '将这部作品加入书架？';

  @override
  String get tracker_not_signed_in => '未登录。请在“设置 > 追踪”中登录。';

  @override
  String tracker_linked(String tracker) {
    return '已关联到 $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return '将 $range 标记为已读';
  }

  @override
  String mark_range_as_watched(String range) {
    return '将 $range 标记为已看';
  }

  @override
  String get tracker_unlink => '取消关联';

  @override
  String get tracker_not_on_list => '不在你的列表中';

  @override
  String get tracker_checking => '正在查看你的列表…';

  @override
  String get tracker_check_failed => '无法查看你的列表';

  @override
  String tracker_add_as(String tracker) {
    return '添加到 $tracker，状态为';
  }

  @override
  String tracker_at_episode(int number) {
    return '你看到第 $number 集';
  }

  @override
  String tracker_at_chapter(int number) {
    return '你读到第 $number 话';
  }

  @override
  String get tracker_is_this_it => '是这个吗？';

  @override
  String get tracker_link_it => '是的，关联';

  @override
  String get tracker_search_another => '搜索其他';

  @override
  String get tracker_finished => '已完结';

  @override
  String get format_ona => '网络动画';

  @override
  String get format_movie => '电影';

  @override
  String get format_tv => '电视剧集';

  @override
  String get format_special => '特别篇';

  @override
  String get format_music => '音乐视频';

  @override
  String get format_one_shot => '短篇';

  @override
  String get format_light_novel => '轻小说';

  @override
  String get tracker_airing => '更新中';

  @override
  String get tracker_not_out => '尚未播出';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$count 集中的 $aired 集';
  }

  @override
  String tracker_open_on(String tracker) {
    return '在 $tracker 上打开';
  }

  @override
  String get tracker_stop_info => '网站上的列表保持不变';

  @override
  String get tracker_remove_from_list => '从我的列表中删除';

  @override
  String get tracker_remove_info => '会删除网站上的状态、评分和日期';

  @override
  String tracker_removed(String tracker) {
    return '已从你的 $tracker 列表中删除';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return '无法从你的 $tracker 列表中删除';
  }

  @override
  String tracker_stopped(String tracker) {
    return '已停止在 $tracker 上追踪';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return '在 $tracker 上，第 $number 季是单独的条目';
  }

  @override
  String get tracker_link => '关联';

  @override
  String tracker_link_season(int number) {
    return '关联第 $number 季';
  }

  @override
  String get tracker_link_all => '是的，全部关联';

  @override
  String get tracker_link_all_seasons => '关联所有季';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return '$tracker 上各季的集数与这里的对不上';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return '$tracker 上的各季没有加载出来';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries 个条目，$episodes 集';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': '你的第 $here 集是$season的第 $number 集',
      'other': '你的第 $here 话是$season的第 $number 话',
    });
    return '$_temp0';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': '你的第 $here 集是那里的第 $number 集',
      'other': '你的第 $here 话是那里的第 $number 话',
    });
    return '$_temp0';
  }

  @override
  String tracker_mark_before(int count) {
    return '将之前的 $count 个标记为已完成';
  }

  @override
  String tracker_watched_up_to(int number) {
    return '你在这里看到了第 $number 集';
  }

  @override
  String tracker_other_seasons(int count) {
    return '其他 $count 季';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first 至 $last';
  }

  @override
  String tracker_begins_at(int number) {
    return '从第 $number 集开始';
  }

  @override
  String get tracker_begins_title => '从第几集开始';

  @override
  String tracker_later_seasons(int count) {
    return '之后的 $count 季';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '之前的 $count 季';
  }

  @override
  String get tracker_tab_series_movies => '剧集和电影';

  @override
  String get track_library_switch => '切换到另一个追踪器';

  @override
  String get go_back => '返回';

  @override
  String get enable_discord_rpc => '启用 Discord RPC';

  @override
  String get hide_discord_rpc_incognito => '无痕模式下隐藏 Discord RPC';

  @override
  String get rpc_show_reading_watching_progress => '在 Discord 中显示当前章节（需要重启）';

  @override
  String get rpc_show_title => '在 Discord 中显示当前作品名';

  @override
  String get rpc_show_cover_image => '在 Discord 中显示当前封面图片';

  @override
  String get enable_mpv => '启用 mpv 着色器/脚本';

  @override
  String get custom_buttons_need_mpv => '仅在此项开启时，自定义按钮才会运行。点按打开高级设置。';

  @override
  String get mpv_info => '支持 mpv/scripts/ 下的 .js 脚本';

  @override
  String get mpv_redownload => '恢复 mpv 文件';

  @override
  String get mpv_redownload_info => '用新的配置文件替换旧的';

  @override
  String get mpv_download => 'mpv 需要它的设置文件。现在添加吗？';

  @override
  String get mpv_reset_message =>
      '这会用应用自带的文件替换 mpv.conf、input.conf、着色器和脚本，你对它们的修改将丢失。';

  @override
  String get mpv_config_ready => 'MPV 配置文件已就绪';

  @override
  String get mpv_config_folder_failed => '无法打开 mpv 文件夹。请检查应用是否有存储权限。';

  @override
  String get custom_buttons => '自定义按钮';

  @override
  String get custom_buttons_info => '使用自定义按钮执行 Lua 代码，请只添加可信的代码';

  @override
  String get custom_buttons_edit => '编辑自定义按钮';

  @override
  String get custom_buttons_add => '添加自定义按钮';

  @override
  String get custom_buttons_added => '已添加自定义按钮！';

  @override
  String get custom_buttons_delete => '删除自定义按钮';

  @override
  String get custom_buttons_text => '按钮文本';

  @override
  String get custom_buttons_text_req => '按钮文本必填';

  @override
  String get custom_buttons_js_code => 'Lua 代码';

  @override
  String get custom_buttons_js_code_req => 'Lua 代码必填';

  @override
  String get custom_buttons_js_code_long => 'Lua 代码（长按时）';

  @override
  String get custom_buttons_startup => 'Lua 代码（启动时）';

  @override
  String get custom_buttons_add_warning =>
      '此按钮会在视频播放器中运行下面的 Lua 代码，这些代码可以访问你的文件并运行程序。只有在你信任此链接的来源时才添加。';

  @override
  String get enable_gpu_next => '启用 gpu-next（仅限 Android）';

  @override
  String get enable_gpu_next_info => '新的视频渲染引擎';

  @override
  String get debanding => '去色带';

  @override
  String get debanding_none => '无';

  @override
  String get use_yuv420p => '使用 YUV420P 像素格式';

  @override
  String get use_yuv420p_info => '可修复部分视频编码的黑屏问题，也能以画质换取性能';

  @override
  String get audio_preferred_languages => '首选语言';

  @override
  String get audio_languages_help => '有多条音轨的视频会使用列表中它最先具备的语言。';

  @override
  String get enable_audio_pitch_correction => '启用音频音调校正';

  @override
  String get enable_audio_pitch_correction_info => '避免加速播放时声音变尖、减速播放时声音变低沉';

  @override
  String get audio_channels => '音频通道';

  @override
  String get audio_channels_auto => '自动';

  @override
  String get audio_channels_auto_safe => '自动（安全）';

  @override
  String get audio_channels_mono => '单声道';

  @override
  String get audio_channels_stereo => '立体声';

  @override
  String get audio_channels_reverse_stereo => '反向立体声';

  @override
  String get volume_boost_cap => '音量增强上限';

  @override
  String get subtitle_delay => '延迟';

  @override
  String get subtitle_timing => '字幕同步';

  @override
  String get timing => '同步';

  @override
  String get audio_delay => '音频延迟';

  @override
  String get audio_delay_subtitle => '让声音比画面延后（正值）或提前（负值）播放。在各集之间保持不变。';

  @override
  String get subtitle_speed => '速度';

  @override
  String get tracks => '轨道';

  @override
  String get playback_speed => '播放速度';

  @override
  String get shaders => '着色器';

  @override
  String get stats_toggle => '切换统计信息';

  @override
  String stats_page(int page) {
    return '统计信息第 $page 页';
  }

  @override
  String get clear_shaders => '清除着色器';

  @override
  String get video_fit => '画面适配';

  @override
  String get calendar_info =>
      '日期由来源、Bangumi 或 AniList 提供。都没有时，日期是根据以往的更新时间推测的。';

  @override
  String in_n_day(Object days) {
    return '$days 天后';
  }

  @override
  String in_n_days(Object days) {
    return '$days 天后';
  }

  @override
  String get clear_library => '清空书架';

  @override
  String get clear_library_desc => '选择要清除的内容：漫画、动画和/或小说';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$author 的 $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Trakt 官方合集：$name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt 合集：$name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$title 的各季';
  }

  @override
  String get watch_order_select_source => '顺序来源';

  @override
  String get watch_order_incomplete => '部分作品可能缺失';

  @override
  String watch_order_season(int number) {
    return '第 $number 季';
  }

  @override
  String watch_order_episode(int number) {
    return '第 $number 集';
  }

  @override
  String get local_folder_structure => '本地文件夹结构';

  @override
  String get local_folder => '本地文件夹';

  @override
  String get add_local_folder => '添加本地文件夹';

  @override
  String get rescan_local_folder => '立即重新扫描所有本地文件夹';

  @override
  String get clear_local_library => '清空本地书架';

  @override
  String get clear_local_library_desc => '从书架中移除本地文件夹和压缩包中的作品';

  @override
  String get clear_local_library_msg =>
      '这将从书架中移除本地文件夹和压缩包中的作品。文件夹中的作品会保留阅读进度，下次扫描时不会重新添加。导入的作品会连同应用保存的文件副本一起删除；你文件夹里的文件不会删除。';

  @override
  String get custom => '自定义';

  @override
  String failed_to_create_cbz(Object error) {
    return '创建 CBZ 失败：$error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return '读取封面出错：$error';
  }

  @override
  String error_reading_metadata(Object error) {
    return '读取元数据出错：$error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return '读取章节封面出错：$error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return '读取归档封面出错：$error';
  }

  @override
  String error_getting_local_library(Object error) {
    return '读取本地书架时出错：$error';
  }

  @override
  String get export_metadata => '导出元数据';

  @override
  String get exported => '已导出';

  @override
  String failed_to_export_metadata(Object error) {
    return '导出元数据失败：$error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      '无法启动 Cloudflare 验证 Webview 服务。';

  @override
  String get cloudflare_add_bypass_url => 'Cloudflare 验证。请在设置 > 来源中添加绕过地址。';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker 令牌已过期';
  }

  @override
  String get video_list_empty => '视频列表为空';

  @override
  String get video_ended_early => '视频提前结束了';

  @override
  String get show_controls => '显示控制按钮';

  @override
  String get hide_controls => '隐藏控制按钮';

  @override
  String could_not_launch_url(Object url) {
    return '无法打开 $url';
  }

  @override
  String get text_align => '文字对齐';

  @override
  String get text_align_left => '左对齐';

  @override
  String get text_align_center => '居中对齐';

  @override
  String get text_align_right => '右对齐';

  @override
  String get text_align_justify => '两端对齐';

  @override
  String get line_height => '行高';

  @override
  String get show_scroll_percentage => '显示滚动百分比';

  @override
  String get remove_extra_paragraph_spacing => '删除额外的段落间距';

  @override
  String select_label_color(Object label) {
    return '选择 $label 颜色';
  }

  @override
  String get default_user_agent => '默认用户代理';

  @override
  String get forceLandscapeMode => '强制横屏模式';

  @override
  String get remember_player_volume => '记住音量';

  @override
  String get picture_in_picture => '画中画';

  @override
  String get pip_on_leave => '离开应用时开启画中画';

  @override
  String get pip_on_leave_info => '回到主屏幕时，视频在小窗中继续播放';

  @override
  String get keep_audio_in_background => '在后台继续播放声音';

  @override
  String get keep_audio_in_background_info =>
      '锁屏或不开画中画离开应用时，声音继续播放，可在锁屏上控制。关闭后，视频会暂停，直到你回来。';

  @override
  String get remember_player_volume_subtitle => '每集都以上一集结束时的音量开始播放';

  @override
  String get remember_player_brightness => '记住亮度';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS 服务商';

  @override
  String get tracked => '已追踪';

  @override
  String get auth_unlock_msg => '验证以解锁Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi已锁定';

  @override
  String get authenticating => '正在验证...';

  @override
  String get lock => '锁定';

  @override
  String get unlock => '解锁';

  @override
  String get reader_locked_hint => '屏幕已锁定。长按页面，再点锁形按钮即可解锁。';

  @override
  String get security => '安全';

  @override
  String get auth_to_change_security_setting => '验证以更改安全设置';

  @override
  String get auth_locked_out => '尝试次数过多。请稍候，或先用设备密码解锁设备。';

  @override
  String get auth_failed => '无法验证身份，请重试。';

  @override
  String get app_lock => '应用锁';

  @override
  String get app_lock_delay => '锁定时机';

  @override
  String get app_lock_delay_immediately => '离开应用时';

  @override
  String app_lock_delay_minutes(int n) {
    return '离开 $n 分钟后';
  }

  @override
  String get app_lock_delay_launch_only => '仅在应用启动时';

  @override
  String get secure_screen => '安全屏幕';

  @override
  String get secure_screen_subtitle => '在应用切换器中隐藏应用。';

  @override
  String get secure_screen_subtitle_android => '在应用切换器、截图和录屏中隐藏应用。';

  @override
  String get secure_screen_never => '从不';

  @override
  String get secure_screen_incognito => '无痕模式时';

  @override
  String get secure_screen_always => '始终';

  @override
  String get background_work => '后台任务';

  @override
  String get background_work_in_progress => '处理中…';

  @override
  String get background_downloading => '下载中';

  @override
  String get background_updating_library => '正在更新书架';

  @override
  String get background_restoring => '正在恢复备份';

  @override
  String get background_syncing => '同步中';

  @override
  String get background_casting => '正在投屏';

  @override
  String get background_cancel_downloads => '取消下载';

  @override
  String get background_stop_update => '停止更新';

  @override
  String get hide_notification_content => '隐藏通知内容';

  @override
  String get hide_notification_content_subtitle => '通知只说明应用正在执行的操作，不显示作品或章节名称';

  @override
  String get require_biometric_or_device_credential => '需要生物识别或设备凭证才能打开应用';

  @override
  String get biometric_or_device_credential_not_available => '此设备无法使用生物识别';

  @override
  String get app_lock_description => '打开应用时需要解锁；离开超过设定时间后返回时也需要。';

  @override
  String get keep_screen_on => '保持屏幕开启';

  @override
  String get webtoon_side_padding => '条漫两侧留白';

  @override
  String get show_page_gaps => '显示页面间隙';

  @override
  String get invert_colors => '反转颜色';

  @override
  String get grayscale => '灰度';

  @override
  String get brightness => '亮度';

  @override
  String get video_filters => '视频滤镜';

  @override
  String get video_filter_contrast => '对比度';

  @override
  String get video_filter_saturation => '饱和度';

  @override
  String get video_filter_gamma => '伽马';

  @override
  String get video_filter_hue => '色相';

  @override
  String get volume => '音量';

  @override
  String get contrast => '对比度';

  @override
  String get saturation => '饱和度';

  @override
  String get navigation_layout => '导航布局';

  @override
  String get nav_layout_default => '默认';

  @override
  String get nav_layout_l_shaped => 'L形';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => '边缘';

  @override
  String get nav_layout_right_and_left => '左右';

  @override
  String get nav_layout_disabled => '已禁用';

  @override
  String get color_enhancements => '色彩增强';

  @override
  String get total => '总计';

  @override
  String get mean_per_title => '平均每部作品';

  @override
  String get completion_rate => '完成率';

  @override
  String get watching_time => '观看时间';

  @override
  String get reading_time => '阅读时间';

  @override
  String duration_days(int count) {
    return '$count 天';
  }

  @override
  String duration_hours(int count) {
    return '$count 小时';
  }

  @override
  String duration_minutes(int count) {
    return '$count 分钟';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String get read_percentage => '阅读百分比';

  @override
  String get watched_percentage => '观看百分比';

  @override
  String get entries => '作品';

  @override
  String get android_proxy_server_mihon => 'Android 代理服务器（Mihon）';

  @override
  String get android_proxy_server_mihon_description =>
      '下载并配置使用 Mihon 扩展所需的代理服务器';

  @override
  String get mihon_proxy_server => 'Mihon 代理服务器';

  @override
  String get extension_server_intro_with_jre =>
      '在使用 Mihon 扩展前请先下载代理服务器包。该包内含 JRE 和扩展服务器 JAR。';

  @override
  String get checking_files => '正在检查文件';

  @override
  String get files_installed => '文件已安装';

  @override
  String get files_missing => '文件缺失';

  @override
  String get update_files => '更新文件';

  @override
  String get up_to_date => '已是最新';

  @override
  String get detect_files_in_selected_folder => '在选定文件夹中检测文件';

  @override
  String get preparing_download => '正在准备下载...';

  @override
  String get install_location => '安装位置';

  @override
  String get jre_executable => 'JRE 可执行文件';

  @override
  String get extension_server_jar => '扩展服务器 JAR';

  @override
  String get installed_version => '已安装版本';

  @override
  String get latest_version => '最新版本';

  @override
  String get set_proxy_address => '设置代理地址';

  @override
  String get no_newer_proxy_server_release_available => '没有可用的新代理服务器版本。';

  @override
  String get could_not_check_proxy_server_updates => '无法检查代理服务器更新。';

  @override
  String get downloaded_bundle_missing_expected_files => '下载的服务器包缺少所需文件。';

  @override
  String get extension_server_files_ready => '扩展服务器文件已就绪。';

  @override
  String get select_extension_server_folder => '选择扩展服务器文件夹';

  @override
  String get selected_folder_does_not_exist => '选定文件夹不存在。';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      '在选定文件夹中未找到扩展服务器文件。';

  @override
  String get extension_server_files_linked => '扩展服务器文件已链接。';

  @override
  String get extension_server_action_failed => '操作失败。请检查网络连接以及文件夹是否可写，然后重试。';

  @override
  String get proxy_server_ip_hint =>
      '服务器 IP（例如 10.0.0.5 或 https://example.com）';

  @override
  String get not_configured => '未配置';

  @override
  String get stop => '停止';

  @override
  String get webview => '网页视图';

  @override
  String get website => '网站';

  @override
  String get sort_and_display => '排序和显示';

  @override
  String get groups => '汉化组';

  @override
  String go_to_number(String number) {
    return '跳到 $number';
  }

  @override
  String get go_to_chapter => '跳到章节';

  @override
  String get go_to_episode => '跳到剧集';

  @override
  String get number_word => '编号';

  @override
  String get go => '前往';

  @override
  String get not_installed => '未安装';

  @override
  String get read_more => '更多';

  @override
  String get read_less => '收起';

  @override
  String get tts => '文字转语音';

  @override
  String get tts_speed => '速度';

  @override
  String get tts_pitch => '音调';

  @override
  String get tts_read_on => '读完继续朗读下一章';

  @override
  String get tts_language => '语言';

  @override
  String get tts_stop => '停止';

  @override
  String get tts_play => '播放';

  @override
  String get tts_pause => '暂停';

  @override
  String get tts_previous => '上一句';

  @override
  String get tts_next => '下一句';

  @override
  String tts_error(String message) {
    return '朗读失败：$message';
  }

  @override
  String book_gloss_download(String size) {
    return '下载单词释义所用的词典（$size）';
  }

  @override
  String get story_so_far => '前情提要';

  @override
  String get bar_story => '剧情';

  @override
  String get story_who => '这是谁？';

  @override
  String story_up_to_chapter(String chapter) {
    return '截至第 $chapter 章';
  }

  @override
  String story_first_seen(String chapter) {
    return '首次出现于第 $chapter 章';
  }

  @override
  String get story_up_to_page => '截至本页';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '上次阅读是 $weeks 周前',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => '所有出现处';

  @override
  String get story_ask_more => '继续提问';

  @override
  String get story_longer => '详细一些';

  @override
  String get story_nothing => '截至本页没有可依据的文字';

  @override
  String story_sent(String service) {
    return '$service会收到书中截至本页的部分内容、书名和作者，以及你的问题。';
  }

  @override
  String get story_sent_free => 'Google 可能会将使用免费密钥发送的内容用于改进其产品。';

  @override
  String get tts_dialogue_voice => '对话语音';

  @override
  String get tts_dialogue_voice_info => '引号里的话用另一个声音朗读';

  @override
  String get tts_dialogue_voice_off => '全部由同一个声音朗读';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return '第$current段，共$total段';
  }

  @override
  String get tts_default => '默认';

  @override
  String get tts_azure => 'Azure 语音';

  @override
  String get tts_azure_about => '晓晓、云希、Ava、Andrew 等自然的声音，需使用自己的免费密钥';

  @override
  String get tts_azure_key => '语音密钥';

  @override
  String get tts_azure_region => '区域';

  @override
  String get tts_azure_check => '检查';

  @override
  String tts_azure_ok(int count) {
    return '密钥有效，可用 $count 种语音。';
  }

  @override
  String tts_azure_usage(String used) {
    return '本月：已用 $used 个字符，免费额度 500,000 个';
  }

  @override
  String get tts_azure_help => '在 Azure 门户创建语音资源；免费的 F0 层每月含 500,000 个字符。';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure 语音不可用，改用系统语音继续朗读：$message';
  }

  @override
  String get azure_fail_key => 'Azure 语音拒绝了此密钥。请检查密钥和区域。';

  @override
  String get azure_fail_refused => 'Azure 语音拒绝了请求：可能是密钥、区域或本月免费字符数的问题。';

  @override
  String get azure_fail_limit => '已达到 Azure 语音的配额或频率上限。';

  @override
  String get azure_fail_voice => 'Azure 语音未接受请求；请确认该区域有此语音。';

  @override
  String get azure_fail_timeout => 'Azure 语音响应超时。';

  @override
  String get azure_fail_network => '无法连接 Azure 语音。请检查网络和区域。';

  @override
  String azure_fail_other(String reason) {
    return 'Azure 语音出错：$reason';
  }

  @override
  String get azure_fail_list => 'Azure 语音返回的列表无法读取。';

  @override
  String get azure_fail_no_audio => 'Azure 语音没有返回音频。';

  @override
  String get azure_fail_key_removed => 'Azure 语音密钥已被移除。';

  @override
  String get tts_fail_refused => '系统未接受该文本。';

  @override
  String get tts_fail_no_voice => '此设备上未安装语音。';

  @override
  String tts_fail_keep_audio(String reason) {
    return '无法保存音频：$reason';
  }

  @override
  String get tts_fail_read_audio => '无法读取音频。';

  @override
  String tts_fail_play_audio(String reason) {
    return '无法播放音频：$reason';
  }

  @override
  String no_images_in_folder(String path) {
    return '文件夹中没有图片：$path';
  }

  @override
  String no_images_in_archive(String path) {
    return '压缩包中没有图片：$path';
  }

  @override
  String get book_not_a_book => '不是书籍文件';

  @override
  String get book_no_package => '缺少包文档';

  @override
  String book_part_unreadable(String part) {
    return '无法读取 $part';
  }

  @override
  String image_not_loaded(String name) {
    return '图片未加载：$name';
  }

  @override
  String get webtoon_disable_zoom_out => '条漫禁止缩小';

  @override
  String get webtoon_double_tap_zoom_enabled => '条漫双击缩放';

  @override
  String get navigate_to_pan => '翻页前先平移放大的页面';

  @override
  String get navigate_to_pan_subtitle => '翻页操作先在放大的页面上移动';

  @override
  String get split_wide_pages => '拆分跨页';

  @override
  String get dual_page_invert => '反转拆分的半页';

  @override
  String get dual_page_rotate_to_fit => '旋转以适应';

  @override
  String get dual_page_rotate_to_fit_invert => '反转旋转方向';

  @override
  String get double_page_single_first_page => '首页单页显示';

  @override
  String get double_page_single_first_page_subtitle => '在双页模式下单页显示第一页（封面）';

  @override
  String get double_page_auto => '自动双页';

  @override
  String get double_page_auto_subtitle => '横屏时自动切换到双页模式';

  @override
  String get landscape_zoom => '横屏自动缩放';

  @override
  String get zoom_start_position => '缩放起始位置';

  @override
  String get zoom_start_left => '左';

  @override
  String get zoom_start_right => '右';

  @override
  String get zoom_start_center => '中';

  @override
  String get tapping_inversion => '点击反转';

  @override
  String get tapping_inversion_none => '无';

  @override
  String get tapping_inversion_horizontal => '水平';

  @override
  String get tapping_inversion_vertical => '垂直';

  @override
  String get tapping_inversion_both => '两者';

  @override
  String get flash_on_page_change => '翻页时闪烁';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED 防烧屏辅助';

  @override
  String get flash_color => '闪烁颜色';

  @override
  String get flash_color_black => '黑色';

  @override
  String get flash_color_white => '白色';

  @override
  String get flash_color_white_black => '白与黑';

  @override
  String get show_navigation_overlay_on_start => '启动时显示导航浮层';

  @override
  String get reader_hide_threshold => '隐藏操作栏的滚动距离';

  @override
  String get reader_hide_threshold_highest => '最短（5 px）';

  @override
  String get reader_hide_threshold_high => '较短（13 px）';

  @override
  String get reader_hide_threshold_low => '较长（31 px）';

  @override
  String get reader_hide_threshold_lowest => '最长（47 px）';

  @override
  String get error_no_pages_available => '错误：无可用页面';

  @override
  String get app_ui_scale => '文字大小';

  @override
  String get app_ui_scale_subtitle => '放大或缩小文字、按钮和图标';

  @override
  String get allow_concurrent_downloads => '允许并发下载';

  @override
  String get allow_concurrent_downloads_subtitle => '同时从多个来源下载，每个来源仍一次下载一个章节。';

  @override
  String get download_delay => '下载延迟';

  @override
  String get download_delay_subtitle => '关闭。在章节之间加入随机时长的等待，以减轻来源网站的压力。';

  @override
  String get save_search => '保存搜索';

  @override
  String get saved_searches => '已保存的搜索';

  @override
  String get enter_search_to_save_first => '请先输入要保存的搜索内容';

  @override
  String get no_saved_searches => '此来源还没有已保存的搜索。\n搜索一次，然后点按“保存搜索”。';

  @override
  String get source => '来源';

  @override
  String get something_went_wrong => '出错了';

  @override
  String get failed_offline => '没有网络连接';

  @override
  String get failed_offline_advice => '恢复连接后会自动加载。';

  @override
  String failed_not_answering(String name) {
    return '$name 没有响应';
  }

  @override
  String get failed_not_answering_advice => '它可能暂时无法使用，这台设备没有问题。';

  @override
  String get startup_failed => 'Tabiyomi 无法完成启动';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源无结果',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个源没有加载',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done/$total 个来源已回应';
  }

  @override
  String get no_titles_match => '没有匹配的作品';

  @override
  String get search_by_hand => '手动搜索';

  @override
  String get change_try_another_name => '换个名称试试';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源只找到其他作品',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name 等另外 $count 个来源仍在搜索';
  }

  @override
  String change_searching_one(String name) {
    return '$name 仍在搜索';
  }

  @override
  String change_newest(String date) {
    return '最新 $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list 和 $last';
  }

  @override
  String change_only(String ranges) {
    return '只有 $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return '没有第 $number 集';
  }

  @override
  String change_lacks_chapter(String number) {
    return '没有第 $number 章';
  }

  @override
  String change_has_episode(String number) {
    return '有你看到的第 $number 集';
  }

  @override
  String change_has_chapter(String number) {
    return '有你看到的第 $number 章';
  }

  @override
  String change_at_episode(String number) {
    return '你看到第 $number 集';
  }

  @override
  String change_at_chapter(String number) {
    return '你看到第 $number 章';
  }

  @override
  String get import_mode_title => '如何导入此备份？';

  @override
  String get import_mode_message => '选择将此备份合并到当前书架，还是用它替换整个书架。';

  @override
  String get import_mode_keep_existing => '合并';

  @override
  String get import_mode_keep_existing_subtitle =>
      '添加新作品并更新匹配的作品。书架中的内容不会删除，设置和扩展保持不变。';

  @override
  String get import_mode_replace => '替换';

  @override
  String get import_mode_replace_subtitle => '删除当前整个书架，并替换为此备份的内容';

  @override
  String get replace_summary_title => '准备替换书架';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return '这将删除当前整个书架（$currentCount 部作品），并替换为备份中的 $backupCount 部作品。只能通过回滚撤销。';
  }

  @override
  String get replace_summary_confirm => '替换';

  @override
  String replace_result_message(Object count) {
    return '已将书架替换为备份中的 $count 部作品。';
  }

  @override
  String get category_conflict_title => '发现已有分类';

  @override
  String get category_conflict_message =>
      '备份中有些分类在书架里已经存在。保持勾选，新作品会并入已有分类；取消勾选，这些作品则不归入任何分类。';

  @override
  String get source_conflict_title => '未找到来源';

  @override
  String get source_conflict_message =>
      '备份中的这些来源没有对应的已安装扩展。可保留原名（导入后没有可用来源），或迁移到已安装的扩展，以便继续更新这些作品。';

  @override
  String get source_conflict_keep => '保留原名（无可用来源）';

  @override
  String get import_summary_title => '准备导入';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '将导入 $newSeries 部新作品，更新 $updatedSeries 部已有作品，并添加 $newChapters 个章节。书架中已有的内容不会删除。';
  }

  @override
  String get import_summary_confirm => '导入';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    return '此备份包含 $manga 部漫画、$anime 部动画、$novels 本小说。';
  }

  @override
  String restore_preview_local_books(num count) {
    return '$count 本本地书籍。';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    return '$count 本本地书籍；此设备上未设置的文件夹：$folders。';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '已导入 $newSeries 部新作品，更新 $updatedSeries 部作品，添加 $newChapters 个章节。';
  }

  @override
  String get roll_back => '回滚';

  @override
  String get roll_back_confirm_message => '将书架恢复到本次更改前的安全快照，撤销刚才的全部改动。';

  @override
  String get restore_without_safety_copy_title => '没有安全副本';

  @override
  String restore_without_safety_copy_message(String reason) {
    return '无法保存当前书架（$reason），因此此次恢复无法回滚。仍要恢复吗？';
  }

  @override
  String get restore_without_safety_copy_confirm => '仍要恢复';

  @override
  String get roll_back_done => '已回滚至更改前的快照。';

  @override
  String get roll_back_undo_description => '回滚之前';

  @override
  String get restoring_backup => '正在恢复书架…';

  @override
  String get roll_back_last_change => '回滚上次更改';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return '快照时间：$date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '有 $count 个最近更改可供回滚';
  }

  @override
  String get delete_source_title => '删除来源及其作品';

  @override
  String get delete_source_subtitle => '选择一个来源，从书架中删除它的所有作品（含章节、下载、历史和追踪）';

  @override
  String get delete_source_pick_title => '选择要删除的来源';

  @override
  String get delete_source_empty => '书架中没有找到任何来源。';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '删除 $sourceName？';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return '将永久删除 $mangaCount 部作品、$chapterCount 个章节、$historyCount 条历史记录和 $updateCount 条更新记录。追踪链接会保留。除非回滚，否则无法撤销。';
  }

  @override
  String delete_source_confirm_message_episodes(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return '将永久删除 $mangaCount 部作品、$chapterCount 集、$historyCount 条历史记录和 $updateCount 条更新记录。追踪链接会保留。除非回滚，否则无法撤销。';
  }

  @override
  String get delete_source_also_remove_extension => '同时卸载对应扩展';

  @override
  String get delete_source_keep_history => '保留阅读历史';

  @override
  String get delete_source_keep_downloads => '保留下载记录';

  @override
  String get delete_source_button => '删除';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '已从 $sourceName 中删除 $mangaCount 部作品。';
  }

  @override
  String delete_source_failed(String reason) {
    return '无法删除来源：$reason';
  }

  @override
  String get merge_manga_title => '合并重复作品';

  @override
  String get merge_manga_subtitle => '查找同一来源下名称相同的作品（例如合并两个来源后），将它们合为一个';

  @override
  String get merge_manga_none_found => '未找到重复作品。';

  @override
  String get merge_manga_pick_title => '可能重复的作品';

  @override
  String get merge_manga_choose_primary_title => '要合并到哪一部作品？';

  @override
  String get merge_manga_choose_primary_message => '其他作品将并入你选择的作品。';

  @override
  String get merge_manga_button => '合并';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '已将 $count 部重复作品合并到 $mangaName。';
  }

  @override
  String merge_manga_failed(String reason) {
    return '无法合并作品：$reason';
  }

  @override
  String get merge_preview_title => '确认合并';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '在其他作品中共找到 $totalChapters 个章节。其中 $duplicateChapters 个为重复项，将被丢弃（保留有阅读进度的副本）；将添加 $keptChapters 个章节。另有 $duplicateTracks 个重复的追踪链接也将被丢弃。';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '在其他作品中共找到 $totalChapters 集。其中 $duplicateChapters 个为重复项，将被丢弃（保留有观看进度的副本）；将添加 $keptChapters 集。另有 $duplicateTracks 个重复的追踪链接也将被丢弃。';
  }

  @override
  String get memory_overlay => '显示内存占用';

  @override
  String get memory_overlay_subtitle => '实时显示应用占用的内存。可在滚动书架或阅读章节时直接在设备上观察。';

  @override
  String get error_reports => '错误报告';

  @override
  String get error_reports_subtitle => '应用捕获的错误及反馈入口';

  @override
  String get error_reports_empty => '运行正常，无错误记录';

  @override
  String get error_reports_empty_hint => '应用捕获的错误会保存在这里，方便你上报。';

  @override
  String get error_reports_likely_cause => '可能原因';

  @override
  String get error_cause_browser_check =>
      '该来源受 Cloudflare 保护，验证未通过。通常在内置浏览器中打开一次该来源即可解决。';

  @override
  String get error_cause_network => '应用无法连接网络，或无法访问该来源。';

  @override
  String get error_cause_timeout => '请求超时，迟迟没有响应。';

  @override
  String get error_cause_certificate => '无法与该来源建立安全连接。';

  @override
  String get error_cause_nested_write => '一次数据库写入在另一次写入中执行。这是应用的错误，与您的操作无关。';

  @override
  String get error_cause_database => '数据库拒绝了一项操作。';

  @override
  String get error_cause_file => '无法读取或写入文件，通常是存储权限的问题。';

  @override
  String get error_cause_image => '无法加载图片。该来源可能需要扩展未发送的请求标头，或者链接已失效。';

  @override
  String get error_cause_unsupported => '应用所需的某项功能在此平台上尚未实现。';

  @override
  String get error_cause_assumption => '应用以为某项内容存在，但它并不存在。这是应用的错误。';

  @override
  String get error_reports_report => '在 GitHub 上反馈';

  @override
  String get error_reports_copy => '复制';

  @override
  String get error_reports_copied => '已复制到剪贴板';

  @override
  String get clear => '清除';

  @override
  String get error_reports_extension_failure =>
      '此错误来自扩展，而非 Tabiyomi 本身。扩展由你安装此来源所用仓库的维护者编写和维护，需要由他们修复。请向他们提供来源名称和当时正在打开的内容。';

  @override
  String get error_reports_already_reported => '已报告';

  @override
  String get error_reports_expected_failure =>
      '这通常是来源网站或网络问题，而非应用本身的问题（如链接已失效、服务器宕机或网络连接中断）。仅当在其他地方正常工作的来源上持续出现此问题时才有必要报告。';

  @override
  String get share_unavailable_copied => '此平台不支持分享，已复制到剪贴板。';

  @override
  String get onboarding_title => '欢迎使用 Tabiyomi';

  @override
  String get onboarding_language_title => '选择语言';

  @override
  String get onboarding_language_body => 'Tabiyomi 将以此语言显示。之后可在“外观”中更改。';

  @override
  String get onboarding_libraries_body => '选择你阅读和观看的内容。其余内容会隐藏，以后可以在“外观”中更改。';

  @override
  String get onboarding_next => '下一步';

  @override
  String get onboarding_restore => '恢复备份';

  @override
  String get onboarding_pair => '与另一台设备配对';

  @override
  String get onboarding_coming_from => '已经在用 Tabiyomi、Mangayomi 或 Mihon？';

  @override
  String get onboarding_open_files => '打开文件';

  @override
  String get onboarding_local_folder => '添加文件夹';

  @override
  String onboarding_local_existing(num count) {
    return '已设置 $count 个文件夹';
  }

  @override
  String get onboarding_local_any_type => '漫画、动画和小说都支持。每部作品会按内容归入对应的书架。';

  @override
  String get onboarding_local_scanning => '正在扫描文件夹';

  @override
  String onboarding_local_found(num count) {
    return '找到 $count 个作品';
  }

  @override
  String get onboarding_local_remove => '移除该文件夹';

  @override
  String get onboarding_local_in_downloads =>
      '这是应用的下载文件夹。添加它会让应用已在管理的作品再多出一份本地副本。';

  @override
  String get onboarding_local_empty => '没有找到内容。请选择存放各部漫画文件夹的上一级文件夹，而不是单部漫画。';

  @override
  String get onboarding_repo_failed => '无法读取该仓库，请检查地址和网络连接。';

  @override
  String get onboarding_repo_title => '添加来源';

  @override
  String get onboarding_body => 'Tabiyomi 本身不带任何来源。输入地址添加仓库，或打开你已有的文件。';

  @override
  String get onboarding_add => '添加仓库';

  @override
  String get onboarding_skip => '暂时跳过';

  @override
  String get onboarding_continue => '继续';

  @override
  String get onboarding_later => '之后可以在“设置 > 来源”中添加。';

  @override
  String get onboarding_replay => '显示欢迎界面';

  @override
  String get onboarding_replay_subtitle => '重新打开首次运行的引导设置界面';

  @override
  String global_search_no_sources(String itemType) {
    return '未安装任何 $itemType 来源。';
  }

  @override
  String get global_search_no_sources_hint => '请在“浏览”中添加仓库，然后安装相应的扩展。';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源',
    );
    return '此类内容有 $_temp0，但只会搜索已固定的来源。';
  }

  @override
  String get global_search_only_pinned_hint =>
      '请固定某个来源，或在“设置 > 来源”中关闭“仅包含已固定的来源”。';

  @override
  String get global_search_all_nsfw => '此类内容的来源全部标记为 NSFW，已被隐藏。';

  @override
  String get global_search_all_nsfw_hint => '请在“设置 > 来源”中开启 NSFW 来源后再进行搜索。';

  @override
  String get related_titles => '相关作品';

  @override
  String get related_none => '未找到该作品的相关作品。';

  @override
  String get related_in_order => '按顺序';

  @override
  String get related_same_story => '同一故事';

  @override
  String get related_if_you_like => '喜欢这部的话';

  @override
  String get related_you_are_here => '当前位置';

  @override
  String get related_in_your_library => '已在书架';

  @override
  String get related_seen => '已看完';

  @override
  String get related_read => '已读完';

  @override
  String related_n_seen(int count) {
    return '已看 $count';
  }

  @override
  String related_n_read(int count) {
    return '已读 $count';
  }

  @override
  String get relation_sequel => '续作';

  @override
  String get relation_prequel => '前传';

  @override
  String get relation_parent => '原作/主线';

  @override
  String get relation_side_story => '外传';

  @override
  String get relation_spin_off => '衍生作';

  @override
  String get relation_alternative => '平行/替代版本';

  @override
  String get auto_library_update => '书架自动更新';

  @override
  String get auto_library_update_never => '从不';

  @override
  String get auto_library_update_12_hours => '每 12 小时';

  @override
  String get auto_library_update_daily => '每天';

  @override
  String get auto_library_update_2_days => '每 2 天';

  @override
  String get auto_library_update_weekly => '每周';

  @override
  String get auto_library_update_wifi_only => '仅在 Wi-Fi 下';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      '自动更新和后台检查仅在连接 Wi-Fi 时进行';

  @override
  String get library_update_restrictions => '更新时跳过';

  @override
  String get library_update_skip_ended => '已完结且剧集或章节齐全';

  @override
  String get library_update_skip_unread => '有未读章节的作品';

  @override
  String get library_update_skip_not_started => '未开始的作品';

  @override
  String get library_update_restrictions_subtitle =>
      '适用于所有书架更新。更新整个书架时，设为跳过更新的分类也会被排除。已完结的作品仍会每月检查一次。';

  @override
  String get library_update_restrictions_none => '无';

  @override
  String get padding => '内边距';

  @override
  String get page_mode => '翻页模式';

  @override
  String get single_page => '单页';

  @override
  String get double_page => '双页';

  @override
  String get speed => '速度';

  @override
  String get speed_slider => '速度滑块';

  @override
  String get speed_step => '步长';

  @override
  String get speed_slowest => '最慢';

  @override
  String get speed_fastest => '最快';

  @override
  String get player_sleep => '睡眠';

  @override
  String sound_chapter_of(int current, int total) {
    return '第 $current / $total 章';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '剩余 $left，共 $total';
  }

  @override
  String get sound_text_add => '添加文本';

  @override
  String get sound_text_none => '还没有文本';

  @override
  String get sound_text_none_hint => '与音频放在一起的同名字幕文件会自动载入。';

  @override
  String get sound_text_back => '回到朗读处';

  @override
  String get sound_text_bad => '该文件中没有找到文本';

  @override
  String get sound_text_show => '显示文本';

  @override
  String get sound_text_cover => '显示封面';

  @override
  String get sound_text_replace => '更换文本';

  @override
  String get sound_text_remove => '移除文本';

  @override
  String get sound_from_files => '从“文件”';

  @override
  String get sound_listen_elsewhere =>
      '版本 26 及以上的 iPhone 或 Mac 可以对照本书的 EPUB 或 TXT 来听。';

  @override
  String get sound_listen_download => '请先下载音频才能听辨';

  @override
  String get sound_listening_this => '正在听辨这一章';

  @override
  String sound_listening(int percent) {
    return '听辨中 · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return '正在准备语言 · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '已听辨 $percent%';
  }

  @override
  String get sound_listen_go_on => '继续听辨';

  @override
  String get sound_listen_stop => '停止听辨';

  @override
  String get sound_listen_no_match => '在这段音频里没有找到书中的文字';

  @override
  String get sound_listen_system => '此设备无法听辨';

  @override
  String get sound_listen_language => '此设备无法听辨本书的语言';

  @override
  String get sound_listen_model_failed => '无法获取语言数据';

  @override
  String get sound_listen_sound => '无法读取此文件的声音';

  @override
  String get sound_listen_book_bad => '无法读取这本书';

  @override
  String get sound_listen_no_books => '书架和本地文件夹里没有 EPUB 或 TXT 书籍';

  @override
  String get background_listening => '正在听辨有声书';

  @override
  String get sound_position => '播放位置';

  @override
  String sound_left_in_book(String time) {
    return '本书剩余 $time';
  }

  @override
  String sound_left_in_file(String time) {
    return '本文件剩余 $time';
  }

  @override
  String get more_settings => '更多设置';

  @override
  String get player_skip => '快进';

  @override
  String get player_full => '全屏';

  @override
  String get theme_dark => '深色';

  @override
  String get theme_light => '浅色';

  @override
  String get theme_black => '纯黑';

  @override
  String get theme_sepia => '棕褐';

  @override
  String get decrease => '减少';

  @override
  String get increase => '增加';

  @override
  String get chapter_swipe_actions => '章节滑动操作';

  @override
  String get chapter_swipe_start => '向右滑动';

  @override
  String get chapter_swipe_end => '向左滑动';

  @override
  String get chapter_swipe_toggle_bookmark => '切换书签';

  @override
  String get chapter_swipe_toggle_read => '切换已读状态';

  @override
  String get chapter_swipe_download => '下载';

  @override
  String get chapter_swipe_disabled => '已禁用';

  @override
  String get update_errors => '更新错误';

  @override
  String get no_update_errors => '没有更新错误';

  @override
  String get clear_all => '全部清除';

  @override
  String get dismiss => '关闭';

  @override
  String get previous_episode => '上一集';

  @override
  String get clear_logs => '清除日志';

  @override
  String get bold => '粗体';

  @override
  String get italic => '斜体';

  @override
  String get color_yellow => '黄色';

  @override
  String get color_cyan => '青色';

  @override
  String get color_green => '绿色';

  @override
  String get color_orange => '橙色';

  @override
  String get continue_watching => '继续观看';

  @override
  String get search_your_anime => '搜索你的动画';

  @override
  String get category => '分类';

  @override
  String get hidden_categories => '隐藏的分类';

  @override
  String get new_category => '新建分类';

  @override
  String get local => '本地';

  @override
  String get tv_home_rows => '栏目';

  @override
  String get genre_rows => '类型栏目';

  @override
  String get share_backup_file => '分享 Tabiyomi 备份';

  @override
  String get close => '关闭';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare 绕过代理';

  @override
  String get custom_doh_url => '自定义 DoH 地址';

  @override
  String get custom_doh_url_helper =>
      'DNS-over-HTTPS 服务器的 https 地址，例如 https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => '仅动画的电视布局';

  @override
  String get anime_only_beta => '仅动画（测试版）';

  @override
  String get tv_home_beta => '电视主页（测试版）';

  @override
  String get tv_player_beta => '电视播放器（测试版）';

  @override
  String get mark_as_read => '标为已读';

  @override
  String get mark_as_unread => '标为未读';

  @override
  String get mark_as_seen => '标为已看';

  @override
  String get mark_as_unseen => '标为未看';

  @override
  String get mark_previous_as_seen => '将之前的标为已看';

  @override
  String get mark_all_as_seen => '全部标为已看';

  @override
  String get marked_as_unread => '已标为未读';

  @override
  String get marked_as_seen => '已标为已看';

  @override
  String get marked_as_unseen => '已标为未看';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 部作品标为已看',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 部作品标为未看',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => '书签';

  @override
  String get remove_bookmark => '移除书签';

  @override
  String get previous_chapter => '上一章';

  @override
  String get pin => '固定';

  @override
  String get unpin => '取消固定';

  @override
  String get go_forward => '前进';

  @override
  String get invert_selection => '反选';

  @override
  String get select_between => '选择之间的内容';

  @override
  String get show_password => '显示密码';

  @override
  String get hide_password => '隐藏密码';

  @override
  String get always_on_top => '窗口置顶';

  @override
  String get mute => '静音';

  @override
  String get unmute => '取消静音';

  @override
  String get exit_fullscreen => '退出全屏';

  @override
  String get play => '播放';

  @override
  String get pause => '暂停';

  @override
  String get switch_tracker => '切换追踪器';

  @override
  String get rename => '重命名';

  @override
  String get show_category => '显示分类';

  @override
  String get hide_category => '隐藏分类';

  @override
  String get skip_updates => '更新书架时跳过';

  @override
  String get show_repository => '显示仓库';

  @override
  String get hide_repository => '隐藏仓库';

  @override
  String get repository_not_answering => '无响应';

  @override
  String get repositories_note => '一个地址就够了：其中的漫画、动画和小说来源都会出现在“浏览”中';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个更新',
      one: '1 个更新',
    );
    return '$_temp0';
  }

  @override
  String get show => '查看';

  @override
  String get set_as_default => '设为默认';

  @override
  String get change_display_mode => '更改显示模式';

  @override
  String get activity => '动态';

  @override
  String get continue_reading => '继续';

  @override
  String get show_continue_shelf => '显示“继续”栏';

  @override
  String get show_active_filters => '显示已启用的筛选';

  @override
  String get excluded => '已排除';

  @override
  String get remove_filter => '移除筛选';

  @override
  String get current_chapter => '当前章节';

  @override
  String get current_episode => '当前剧集';

  @override
  String get series => '作品';

  @override
  String get chapters_read => '已读章节';

  @override
  String get read_or_seen => '已读和已看';

  @override
  String get time_spent => '总用时';

  @override
  String get search_settings => '搜索设置';

  @override
  String get settings_changed_lately => '最近更改';

  @override
  String reading_mode_for(String name) {
    return '$name 的阅读模式';
  }

  @override
  String get use_default => '使用默认';

  @override
  String default_manga_is(String name) {
    return '漫画默认：$name';
  }

  @override
  String default_strip_is(String name) {
    return '条漫默认：$name';
  }

  @override
  String get set_default_manga => '设为漫画默认';

  @override
  String get set_default_strip => '设为条漫默认';

  @override
  String get is_default_manga => '这是漫画的默认模式';

  @override
  String get is_default_strip => '这是条漫的默认模式';

  @override
  String get reading_mode_manga => '漫画阅读模式';

  @override
  String get reading_mode_strips => '条漫阅读模式';

  @override
  String get reading_mode_strips_info => '用于条漫、韩漫等长页作品';

  @override
  String get page_options => '页面操作';

  @override
  String get page_layout => '页面布局与缩放';

  @override
  String get all_reader_settings => '所有阅读器设置';

  @override
  String get undo => '撤销';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从历史中移除 $count 条',
      one: '已从历史中移除',
    );
    return '$_temp0';
  }

  @override
  String get view => '查看';

  @override
  String get page_color_white => '白色';

  @override
  String get page_color_black => '黑色';

  @override
  String get page_color_night => '夜间';

  @override
  String get page_color_sepia => '棕褐';

  @override
  String get page_color_coffee => '咖啡';

  @override
  String get page_color_silver => '银色';

  @override
  String get page_color_graphite => '石墨';

  @override
  String get page_color_mist => '薄雾';

  @override
  String get page_color_paper => '纸张';

  @override
  String get page_color_sky => '天空';

  @override
  String get page_color_mint => '薄荷';

  @override
  String get page_color_honey => '蜂蜜';

  @override
  String next_episode_in(int seconds) {
    return '$seconds 秒后播放下一集';
  }

  @override
  String get stay_on_this_episode => '停留在本集';

  @override
  String get got_it => '知道了';

  @override
  String get gesture_brightness => '在左侧上下滑动调节亮度';

  @override
  String get gesture_volume => '在右侧上下滑动调节音量';

  @override
  String get gesture_double_tap_skip => '双击一侧可后退或快进';

  @override
  String get gesture_drag_seek => '左右拖动以调整播放位置';

  @override
  String get gesture_long_press_speed => '长按加速播放';

  @override
  String get tap_to_continue => '点按任意位置继续';

  @override
  String get empty_library_hint => '在“浏览”中找一部作品，加入书架。';

  @override
  String get resume_all_downloads => '继续所有下载';

  @override
  String get download_failed => '失败';

  @override
  String get download_subtitles_missing => '字幕未获取';

  @override
  String get download_danmaku_missing => '弹幕未获取';

  @override
  String get download_extras_missing => '字幕和弹幕未获取';

  @override
  String get download_all => '全部下载';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 章已加入队列',
      one: '1 章已加入队列',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 集已加入队列',
      one: '1 集已加入队列',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles 部作品',
    );
    return '$_temp0的 $chapters已加入队列';
  }

  @override
  String n_selected(int count) {
    return '已选择 $count 项';
  }

  @override
  String get settings_appearance_summary => '主题、调色板、导航、字体';

  @override
  String get settings_novel_reader_summary => '字体、操作、朗读、查词';

  @override
  String get learning => '学习';

  @override
  String get settings_learning_summary => '视频、漫画和书中的单词';

  @override
  String get learning_videos => '视频';

  @override
  String get learning_tap_word => '点按单词';

  @override
  String get learning_tap_word_info => '在字幕中查词，视频会暂停等待';

  @override
  String get learning_line_buttons => '逐句按钮';

  @override
  String get learning_line_buttons_info => '上一句、重听、下一句，显示在控制栏';

  @override
  String get learning_hidden_line => '遮住字幕';

  @override
  String get learning_hidden_line_info => '按住才会显示';

  @override
  String get learning_second_subtitle => '第二字幕';

  @override
  String get learning_plain_subtitles => '去掉人名和 [音效]';

  @override
  String get learning_hold_bubble => '长按对话框';

  @override
  String get learning_hold_bubble_info => '识别文字并打开查词卡片';

  @override
  String get learning_hold_bubble_google => '由 Google Lens 识别文字，漫画页会发送过去';

  @override
  String get learning_picture_reader => '文字识别方式';

  @override
  String get learning_picture_reader_info => '使用 Google Lens 时会发送图片';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': '这台 iPhone',
      'ipad': '这台 iPad',
      'computer': '这台电脑',
      'other': '这台设备',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => '书籍';

  @override
  String get learning_hard_words => '生词上方显示释义';

  @override
  String get learning_hard_words_info => '用于比你已掌握的更少见的英语单词';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '最常用的 $countString 词以外';
  }

  @override
  String get learning_story => '这是谁、前情提要';

  @override
  String get learning_story_info => '询问你的 AI，只涉及你读到的地方';

  @override
  String get learning_words => '单词';

  @override
  String get settings_player_summary => '播放、字幕、音频、弹幕';

  @override
  String get settings_downloads_summary => '位置、本地文件夹、存储';

  @override
  String get settings_tracking_summary => 'MyAnimeList、AniList、Kitsu 等';

  @override
  String get settings_browse_summary => '扩展、仓库、网络';

  @override
  String get settings_security_summary => '应用锁、安全屏幕';

  @override
  String get settings_about_summary => '版本、更新、错误报告';

  @override
  String minutes_left(int minutes) {
    return '约剩 $minutes 分钟';
  }

  @override
  String downloads_not_loaded(String names) {
    return '尚未加载：$names。打开作品即可加载。';
  }

  @override
  String get group_playback => '播放';

  @override
  String get group_subtitles => '字幕';

  @override
  String get group_screen => '屏幕';

  @override
  String get aniskip => '观众标记的时间';

  @override
  String seconds_short(num n) {
    return '$n 秒';
  }

  @override
  String get group_network => '网络';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '请输入以 $scheme 开头的网址';
  }

  @override
  String get group_cleanup => '清理';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '要移除 $n 部作品及其历史记录吗？此操作无法撤销。',
      one: '要移除 1 部作品及其历史记录吗？此操作无法撤销。',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => '书架维护';

  @override
  String get group_diagnostics => '诊断';

  @override
  String get update_no_notes => '没有更新说明。';

  @override
  String update_download_failed(String error) {
    return '下载失败：$error';
  }

  @override
  String get update_network_error => '下载时发生网络错误。';

  @override
  String get update_write_failed => '无法写入 APK 文件。';

  @override
  String get update_installed_version => '已安装';

  @override
  String get update_new_version => '新版本';

  @override
  String update_published(String date) {
    return '发布于 $date';
  }

  @override
  String get update_pre_release => '预发布版';

  @override
  String get update_notes_features => '新功能';

  @override
  String get update_notes_fixes => '修复';

  @override
  String get update_notes_other => '改进';

  @override
  String get update_hint_install => '应用会下载更新，然后 Android 会请你确认安装。你的书架不会改变。';

  @override
  String get update_hint_browser => '发布页面将在浏览器中打开：请从那里下载适合你系统的文件，然后安装。';

  @override
  String get update_hint_ios => '发布页面会在浏览器中打开：从那里下载 .ipa 文件，然后签名并安装。';

  @override
  String get update_downloading => '正在下载…';

  @override
  String get update_installing => '正在打开安装程序…';

  @override
  String get update_install_failed => '无法打开安装程序。';

  @override
  String get update_browser_failed => '无法打开浏览器。';

  @override
  String get deselect_all => '取消全选';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品无法更新',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => '升序';

  @override
  String get sort_descending => '降序';

  @override
  String get not_downloaded => '未下载';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在追踪 $count 部作品',
      zero: '尚未追踪任何作品',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => '未连接追踪器';

  @override
  String get no_tracker_connected_message =>
      '在这里查看你的 AniList、MyAnimeList 或 Kitsu 列表。';

  @override
  String get edit_metadata => '编辑元数据';

  @override
  String get group_app => '应用';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源',
      one: '1 个来源',
      zero: '没有来源',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle => '开启：为电视遥控器设计的播放器。关闭：原来的播放器。';

  @override
  String get anime_only_beta_subtitle => '在整个应用中隐藏漫画和小说。关闭即可显示全部。';

  @override
  String download_queue_start_failed(String error) {
    return '无法启动下载队列：$error';
  }

  @override
  String get group_interface => '界面';

  @override
  String get group_navigation => '导航';

  @override
  String get tv_home_beta_subtitle => '按行排列的动画主页（继续观看、新剧集、分类），代替平铺网格';

  @override
  String get cloudflare_bypass_proxy_hint => '可选的 FlareSolverr 或 Byparr 地址';

  @override
  String get cloudflare_bypass_proxy_message =>
      'FlareSolverr 或 Byparr 端点。留空即关闭。';

  @override
  String get tap_zone_menu => '菜单';

  @override
  String get tap_zone_previous => '上一页';

  @override
  String get tap_zone_next => '下一页';

  @override
  String get back_to_series => '返回作品页';

  @override
  String get keyboard_shortcuts => '键盘快捷键';

  @override
  String get shortcut_previous_page => '上一页';

  @override
  String get shortcut_next_page => '下一页';

  @override
  String get shortcut_toggle_bars => '显示或隐藏栏';

  @override
  String get shortcut_zoom_in => '放大';

  @override
  String get shortcut_zoom_out => '缩小';

  @override
  String get shortcut_zoom_reset => '适应页面';

  @override
  String get shortcut_wheel_zoom => '用鼠标缩放';

  @override
  String get mouse_wheel => '滚轮';

  @override
  String get shortcut_leave => '退出阅读器';

  @override
  String get shortcut_show => '显示这些快捷键';

  @override
  String get color_red => '红色';

  @override
  String get color_blue => '蓝色';

  @override
  String get color_opacity => '不透明度';

  @override
  String get volume_keys_paging => '用音量键翻页';

  @override
  String get volume_keys_paging_ios => '阅读时音量保持在一半，以便两个按键都能使用，离开时恢复原样。';

  @override
  String get volume_keys_inverted => '反转音量键';

  @override
  String get reader_orientation => '屏幕方向';

  @override
  String get orientation_free => '跟随设备';

  @override
  String get orientation_portrait => '竖屏';

  @override
  String get orientation_landscape => '横屏';

  @override
  String get screen_brightness => '屏幕亮度';

  @override
  String get screen_brightness_system => '跟随系统';

  @override
  String get shortcut_play_pause => '播放或暂停';

  @override
  String shortcut_seek_back(int n) {
    return '后退 $n 秒';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '前进 $n 秒';
  }

  @override
  String get shortcut_volume_up => '调高音量';

  @override
  String get shortcut_volume_down => '调低音量';

  @override
  String get shortcut_mute => '静音或取消静音';

  @override
  String shortcut_skip_intro(int n) {
    return '跳过片头（$n 秒）';
  }

  @override
  String get shortcut_previous_frame => '上一帧';

  @override
  String get shortcut_next_frame => '下一帧';

  @override
  String get shortcut_shaders => 'Anime4K 着色器';

  @override
  String get shortcut_shaders_off => '关闭着色器';

  @override
  String get autoplay_next => '自动播放下一集';

  @override
  String get autoplay_next_file => '自动播放下一个文件';

  @override
  String get autoplay_next_file_info => '用于有声书';

  @override
  String get next_file => '下一个文件';

  @override
  String get previous_file => '上一个文件';

  @override
  String next_file_in(int seconds) {
    return '$seconds 秒后播放下一个文件';
  }

  @override
  String get stay_on_this_file => '停在此文件';

  @override
  String get sleep_file_end => '当前文件结束时';

  @override
  String get file_ended_early => '文件提前结束了';

  @override
  String get audio_track => '音轨';

  @override
  String track_number(int number) {
    return '音轨 $number';
  }

  @override
  String skip_time(String time) {
    return '跳过 $time';
  }

  @override
  String get back_and_forward => '快退和快进';

  @override
  String cast_unplayable_file(String device) {
    return '$device 无法播放此文件';
  }

  @override
  String cast_play_on(String device) {
    return '在 $device 上播放';
  }

  @override
  String get subtitle_preview_sample => '旅程仍在继续。';

  @override
  String get text_style => '样式';

  @override
  String get code_editor => '代码编辑器';

  @override
  String get code_view_code => '代码';

  @override
  String get code_view_test => '测试';

  @override
  String get code_view_console => '控制台';

  @override
  String get code_function => '函数';

  @override
  String get code_page => '页码';

  @override
  String get code_query => '查询';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => '运行';

  @override
  String get code_executing => '正在运行…';

  @override
  String get code_no_result => '暂无结果';

  @override
  String get code_no_result_message => '运行一个函数，查看它返回的内容。';

  @override
  String get code_console => '控制台';

  @override
  String get code_no_logs => '暂无日志';

  @override
  String get tv_empty_anime_library => '你的动画书架是空的';

  @override
  String get tv_empty_anime_library_hint => '从“浏览”添加动画来充实你的主页';

  @override
  String get browse_anime => '浏览动画';

  @override
  String get no_episodes_yet => '暂无剧集';

  @override
  String get filler => '填充集';

  @override
  String get trailer => '预告';

  @override
  String get obsolete => '已过时';

  @override
  String get group_reading => '阅读';

  @override
  String get group_reading_watching => '阅读与观看';

  @override
  String get novel_reader => '小说阅读器';

  @override
  String get all_languages => '所有语言';

  @override
  String get read_count => '已读';

  @override
  String get watched_count => '已看';

  @override
  String get heard_count => '已听';

  @override
  String get unheard => '未听';

  @override
  String get source_code_error_title => '此来源的代码未能运行';

  @override
  String source_code_error_failed(String what) {
    return '$what 失败：界面已改用备用值，以便继续使用';
  }

  @override
  String get copy_error => '复制';

  @override
  String get error_copied => '已复制错误';

  @override
  String get no_categories_yet => '还没有分类';

  @override
  String get no_categories_yet_message => '用你自己命名和排序的分类来整理书架。';

  @override
  String get settings_keyboard_shortcuts_summary => '更改阅读器和播放器的按键';

  @override
  String get shortcut_reset_all => '重置所有快捷键';

  @override
  String get shortcut_press_key => '请按一个键，替换当前按键…';

  @override
  String shortcut_key_in_use(String action) {
    return '已被占用：$action';
  }

  @override
  String get external_browser => '打开外部链接的方式';

  @override
  String get system_default => '系统默认';

  @override
  String get no_browsers_detected => '未检测到浏览器';

  @override
  String get on_this_device => '在此设备上';

  @override
  String get local_tracking => '在此设备上追踪';

  @override
  String get local_tracking_desc =>
      '无需账号，在此保存每部作品的状态、进度、评分和日期。不会发送任何内容。关闭后，已保存的内容仍会保留。';

  @override
  String get track_add_one => '再加一个';

  @override
  String get track_change_match => '关联其他条目';

  @override
  String get track_remove => '在此停止追踪';

  @override
  String get track_remove_local_msg => '其状态、进度、评分和日期将从此设备删除';

  @override
  String update_from_repo(String repo) {
    return '来自 $repo';
  }

  @override
  String get update_from_other_repo => '要从其他仓库更新吗？';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name 是从 $origin 安装的。版本 $version 来自 $other：安装后，$name 将从 $other 获取更新。请仅在信任该仓库时继续。';
  }

  @override
  String get update_all_foreign => '部分更新来自其他仓库';

  @override
  String get update_all_foreign_msg => '更新后，这些扩展将从新仓库获取更新。请仅在信任它时才包含。';

  @override
  String get update_all_skip_foreign => '仅更新来自原仓库的';

  @override
  String get device_sync => '在你的设备之间同步';

  @override
  String get device_sync_host_section => '将此设备作为主机';

  @override
  String get device_sync_host => '在此设备上托管同步';

  @override
  String get device_sync_host_info =>
      '你的其他设备通过局域网或 Tailscale 与此设备同步，全程加密，且仅在配对后进行。请在此设备上保持应用打开，以便它们同步。';

  @override
  String device_sync_host_running(String port) {
    return '正在监听端口 $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return '端口 $taken 被占用，主机暂时使用端口 $port。恢复到端口 $taken 后，已配对的设备才能再连上。';
  }

  @override
  String device_sync_host_failed(String error) {
    return '无法启动主机：$error';
  }

  @override
  String get device_sync_add_device => '添加设备';

  @override
  String get device_sync_paired_devices => '已配对的设备';

  @override
  String get device_sync_no_paired => '尚无已配对的设备';

  @override
  String device_sync_paired_on(String date) {
    return '配对于 $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return '移除 $name？';
  }

  @override
  String get device_sync_forget_message => '此设备将立即停止接受它。之后可以用新的二维码重新配对。';

  @override
  String get device_sync_join_section => '加入主机';

  @override
  String get device_sync_join_info => '与托管同步的设备或你自己的同步服务器配对。设备的二维码位于其“添加设备”中。';

  @override
  String get device_sync_scan => '扫描主机的二维码';

  @override
  String get device_sync_paste => '粘贴配对链接';

  @override
  String get device_sync_link => '配对链接';

  @override
  String get device_sync_link_invalid => '这不是配对链接';

  @override
  String get device_sync_pair => '配对';

  @override
  String get device_sync_link_title => '与这台设备配对？';

  @override
  String device_sync_link_message(String host) {
    return '你的书架、历史记录和设置将与 $host 共享。请只与你自己的设备配对。';
  }

  @override
  String history_sync_trouble(String date) {
    return '自 $date 起同步一直失败';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter，$progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter，第 $page 页';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter，第 $page/$total 页';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter，已读';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter，已看';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter，下一个：$next';
  }

  @override
  String n_new(int count) {
    return '$count 个更新';
  }

  @override
  String next_named(String name) {
    return '下一个：$name';
  }

  @override
  String get upcoming => '即将更新';

  @override
  String get tomorrow => '明天';

  @override
  String get upcoming_episode => '新剧集';

  @override
  String get upcoming_chapter => '新章节';

  @override
  String release_out_not_at(String source) {
    return '已播出，$source 还没有';
  }

  @override
  String get release_looking => '查找中…';

  @override
  String get release_not_there => '还没有';

  @override
  String get release_there => '已有';

  @override
  String get release_other_sources => '其他来源';

  @override
  String get release_no_other_source => '其他来源都没有';

  @override
  String get nothing_upcoming => '暂时没有即将更新的内容';

  @override
  String get nothing_that_day => '这一天没有更新';

  @override
  String get show_all_days => '显示所有日期';

  @override
  String get no_fixed_day => '没有固定日期';

  @override
  String get no_dates_known => '还没有已知的日期';

  @override
  String get around_this_day => '大约在这一天';

  @override
  String last_on(String date) {
    return '上次为 $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first，$second';
  }

  @override
  String with_and(String first, String second) {
    return '$first和$second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '大约每 $n 天',
      one: '大约每天',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '大约每 $n 周',
      one: '大约每周',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '大约每 $n 个月',
      one: '大约每月',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => '新剧集何时更新';

  @override
  String get when_new_chapters => '新章节何时更新';

  @override
  String get release_worked_out => '由应用推算';

  @override
  String release_weekly(String day) {
    return '每$day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when，来自$source。';
  }

  @override
  String release_from_only(String source) {
    return '来自$source。';
  }

  @override
  String release_calendar(String name) {
    return '$name 放送日历';
  }

  @override
  String release_next(String list) {
    return '下次：$list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number（$date）';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, 根据最近 $count 集推测。其中 $kept 集在当天更新';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, 根据最近 $count 章推测。其中 $kept 章在当天更新';
  }

  @override
  String get release_chosen => '在我选择的日子';

  @override
  String get release_none => '不会再更新';

  @override
  String get release_none_info => '从“即将更新”中移除，也不再检查更新';

  @override
  String get release_time => '时间';

  @override
  String get release_any_time => '不限';

  @override
  String get release_how_often => '频率';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '每 $n 周',
      one: '每周',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return '每 $n 周的$day';
  }

  @override
  String release_every_month(int n) {
    return '每月 $n 日';
  }

  @override
  String release_about(String time) {
    return '约 $time';
  }

  @override
  String get release_seems_over => '预计不会再更新';

  @override
  String get device_sync_pairing => '正在配对… 请在主机上接受此设备';

  @override
  String get device_sync_paired => '已与主机配对';

  @override
  String get device_sync_wrong_code => '代码错误。请在主机上显示新的二维码后重试。';

  @override
  String get device_sync_refused => '主机拒绝了此设备，或代码已过期。';

  @override
  String get device_sync_closed => '主机目前不接受新设备。请在主机上显示新的二维码后重试。';

  @override
  String get device_sync_closed_by_codes => '输错代码五次后，配对已关闭。';

  @override
  String get device_sync_code_expired => '此代码已过期。';

  @override
  String get device_sync_new_code => '新代码';

  @override
  String get device_sync_unreachable => '无法连接到主机。两台设备需要在同一网络中。';

  @override
  String get device_sync_invite_info =>
      '在另一台设备上，打开 设置 → 备份与同步 → 同步 → 与设备或服务器配对，然后扫描此二维码或粘贴链接。仅可使用一次，有效期 5 分钟。';

  @override
  String get device_sync_copy_link => '复制链接';

  @override
  String get device_sync_link_copied => '链接已复制';

  @override
  String get device_sync_no_network => '此设备未连接局域网，因此其他设备无法连接到它。';

  @override
  String get device_sync_allow_title => '允许此设备？';

  @override
  String device_sync_allow_message(String name) {
    return '“$name”想要与此设备同步。仅在它属于你时才允许。';
  }

  @override
  String get device_sync_allow => '允许';

  @override
  String get device_sync_deny => '拒绝';

  @override
  String get device_sync_switch_title => '更改此设备的同步对象？';

  @override
  String device_sync_switch_message(String server) {
    return '此设备将停止与 $server 同步。两边都不会删除任何内容。';
  }

  @override
  String device_sync_with_host(String server) {
    return '已与 $server 上的主机同步';
  }

  @override
  String get device_sync_with_this_device => '已与此设备的主机同步';

  @override
  String get device_sync_leave => '停止与主机同步';

  @override
  String get stop_syncing => '停止同步';

  @override
  String get device_sync_stop_host_title => '停止托管？';

  @override
  String get stop_hosting => '停止作为主机';

  @override
  String get device_sync_stop_host_message =>
      '在重新开启之前，你的其他设备无法同步。主机存储的内容会保留在此设备上。';

  @override
  String get device_sync_scan_hint => '将相机对准主机上的二维码';

  @override
  String get device_sync_no_camera => '无法使用相机';

  @override
  String get device_sync_camera_off => '相机权限已关闭';

  @override
  String sync_refused(String what) {
    return '由于 $what，同步被拒绝。请更新 Tabiyomi 和同步服务器后重试。';
  }

  @override
  String sync_rows_not_sent(String items) {
    return '以下项目过长，无法同步，已被略过：$items';
  }

  @override
  String get missing_chapters_title => '缺失的章节';

  @override
  String get missing_episodes_title => '缺失的剧集';

  @override
  String get missing_chapters_info => '此作品没有任何章节使用这些编号。来源可能没有这些章节，或使用了不同的编号。';

  @override
  String get missing_episodes_info => '此作品没有任何剧集使用这些编号。来源可能没有这些剧集，或使用了不同的编号。';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺少第 $numbers 章',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return '下一章是 $chapter。';
  }

  @override
  String get warn_missing_chapters => '提醒缺失的章节';

  @override
  String get warn_missing_chapters_subtitle => '在前往下一章之前，提示会跳过哪些章节编号。';

  @override
  String get danmaku => '弹幕';

  @override
  String get danmaku_failed => '弹幕加载失败，点按重试。';

  @override
  String get show_danmaku => '显示弹幕';

  @override
  String get show_danmaku_subtitle => '来源自带或其他网站的弹幕';

  @override
  String get danmaku_outline => '描边';

  @override
  String get danmaku_outline_none => '无';

  @override
  String get danmaku_size => '大小';

  @override
  String get danmaku_area => '显示区域';

  @override
  String get danmaku_density => '密度';

  @override
  String get danmaku_hide_spam => '隐藏垃圾弹幕';

  @override
  String get danmaku_hide_types => '隐藏的弹幕类型';

  @override
  String get danmaku_scrolling => '滚动';

  @override
  String get danmaku_top => '顶部';

  @override
  String get danmaku_bottom => '底部';

  @override
  String get danmaku_repeats => '重复';

  @override
  String get include_danmaku => '包含弹幕';

  @override
  String get downloading_file => '正在下载文件…';

  @override
  String get file_not_downloaded => '无法下载该文件。请检查网络连接后重试。';

  @override
  String book_file_missing(String folder) {
    return '“$folder”中找不到该文件：它被移动、重命名或删除了。';
  }

  @override
  String local_title_missing(String folder) {
    return '它的文件已不在“$folder”中：被移动、重命名或删除了。你的阅读进度已保留。';
  }

  @override
  String get local_missing_badge => '缺失';

  @override
  String get add_new_books_to => '新书添加到';

  @override
  String get keep_books_downloaded_tip =>
      'iCloud 云盘中的书可能会为节省空间从此设备移除，打开时再重新下载。要保留在此设备上，请在“文件”中按住该文件夹并选择“保持下载”。';

  @override
  String book_not_added(String folder) {
    return '无法访问“$folder”，所以没有添加任何内容。请在“设置 > 下载与存储”中重新选择该文件夹。';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return '不在此设备上：此设备尚未设置文件夹“$folder”。添加它所在的文件夹后即可打开。';
  }

  @override
  String get book_still_downloading => 'iCloud 仍在下载该文件。请稍后再试。';

  @override
  String get local_icloud_download_failed => 'iCloud 无法下载这本书。请检查网络连接后重试。';

  @override
  String book_downloading(String name, String size) {
    return '正在下载 $name（$size）…';
  }

  @override
  String book_downloading_name(String name) {
    return '正在下载 $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '不支持 $format 格式的书：$message';
  }

  @override
  String get set_up_folders => '设置文件夹';

  @override
  String get repick_folder => '重新选择文件夹';

  @override
  String book_already_there(String names) {
    return '已在你的图书文件夹中：$names';
  }

  @override
  String get import_volumes_title => '作为同一部作品的各卷？';

  @override
  String import_volumes_msg(int count, String name) {
    return '这 $count 个文件看起来是“$name”的各卷。作为同一部作品添加，还是分别作为单独的书？';
  }

  @override
  String get import_volumes_one => '同一部作品';

  @override
  String get import_volumes_separate => '分别添加';

  @override
  String delete_local_files_msg(String files) {
    return '将从文件夹中删除 $files。共享该文件夹的所有设备上都会消失，且无法撤销。';
  }

  @override
  String get added_to_library => '已加入书架';

  @override
  String books_added(int count) {
    return '已添加 $count 本书';
  }

  @override
  String adding_book(String name) {
    return '正在添加 $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '无法打开 $name：$reason';
  }

  @override
  String get pick_folder_hint => '在选择器中进入要添加的文件夹，然后点按“打开”';

  @override
  String get folders_unavailable => '此安装无法选择文件夹';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return '你的签名服务以 $signed 的身份签名了 Tabiyomi，而应用自身的 ID 是 $bundle。只有两者一致时，iOS 才允许应用就地打开文件夹和文件，因此这里无法选择文件夹，在“文件”中用 Tabiyomi 打开书籍也会失败。请改为把书放进 Tabiyomi 自己的文件夹（文件 › 我的 iPhone › Tabiyomi › local），Tabiyomi 会自动读取；也可以用“导入”添加。';
  }

  @override
  String get show_in_files => '在“文件”中显示';

  @override
  String get remove_from_library => '从书架移除';

  @override
  String get delete_file_everywhere => '在所有设备上删除文件';

  @override
  String local_files_not_deleted(String titles) {
    return '部分文件无法删除，以下作品保留在书架中：$titles';
  }

  @override
  String get keep_on_this_device => '保留在此设备上';

  @override
  String get also_delete_downloads => '同时删除已下载的文件';

  @override
  String get backup_restored => '备份已恢复';

  @override
  String get app_lock_turned_off_no_passcode => '应用锁已关闭：此设备已没有可用于解锁的密码或生物识别。';

  @override
  String get photos_access_denied =>
      'Tabiyomi 无法添加到“照片”。请在“设置”>“隐私与安全性”>“照片”中允许。';

  @override
  String get picture_not_saved => '无法保存图片';

  @override
  String get picture_not_available => '图片还没有加载完';

  @override
  String get downloads_stay_where_they_are =>
      '已下载的内容会留在原来的文件夹中，只要该文件夹仍然存在，应用仍会在那里找到并删除它们。新的下载会保存到新文件夹。';

  @override
  String get mark_previous_as_read => '将之前的标记为已读';

  @override
  String get already_downloaded_or_queued => '已下载或已在队列中';

  @override
  String get no_unread_to_download => '没有可下载的未读章节';

  @override
  String get no_unwatched_to_download => '没有可下载的未观看剧集';

  @override
  String get no_chapters => '没有章节';

  @override
  String get no_episodes => '没有剧集';

  @override
  String get no_chapters_match_filters => '没有符合筛选条件的内容';

  @override
  String get clear_filters => '清除筛选';

  @override
  String get pull_to_refresh_chapters => '下拉以重新向来源获取。';

  @override
  String get device_sync_invite_failed => '无法开启配对。请确认此设备是主机，然后重试。';

  @override
  String tracker_update_pending(String tracker) {
    return '无法更新 $tracker。会在应用打开或网络恢复时重新发送。';
  }

  @override
  String get tracker_not_sent_yet => '进度尚未发送：会在应用打开或网络恢复时重新发送';

  @override
  String tracker_login_failed(String tracker) {
    return '无法登录 $tracker。请重试。';
  }

  @override
  String get shelf_search_results => '搜索结果';

  @override
  String get shelf_continue_watching_series => '继续观看剧集';

  @override
  String get shelf_continue_watching_movies => '继续观看电影';

  @override
  String get shelf_watchlist_series => '待看剧集';

  @override
  String get shelf_watchlist_movies => '待看电影';

  @override
  String get shelf_trending_series => '热门剧集';

  @override
  String get shelf_trending_movies => '热门电影';

  @override
  String get shelf_popular_series => '人气剧集';

  @override
  String get shelf_popular_movies => '人气电影';

  @override
  String get shelf_top_series => '历史最佳剧集';

  @override
  String get shelf_top_movies => '历史最佳电影';

  @override
  String get shelf_airing_series => '正在播出的剧集';

  @override
  String get shelf_airing_anime => '正在播出的动画';

  @override
  String get shelf_popular_anime => '热门动画';

  @override
  String get shelf_upcoming_anime => '即将播出的动画';

  @override
  String get shelf_latest_anime => '最新动画';

  @override
  String get shelf_best_rated_anime => '高分动画';

  @override
  String get shelf_trending_anime => '热门趋势动画';

  @override
  String get shelf_continue_reading => '继续阅读';

  @override
  String get shelf_popular_manga => '热门漫画';

  @override
  String get shelf_top_manga => '顶级漫画';

  @override
  String get shelf_top_manhwa => '顶级韩国漫画';

  @override
  String get shelf_top_manhua => '顶级国产漫画';

  @override
  String get shelf_upcoming_manga => '即将发行的漫画';

  @override
  String get shelf_trending_manga => '热门趋势漫画';

  @override
  String get shelf_latest_manga => '最新漫画';

  @override
  String get shelf_best_rated_manga => '高分漫画';

  @override
  String get shelf_trending_novels => '热门趋势小说';

  @override
  String get shelf_popular_novels => '热门小说';

  @override
  String get shelf_best_rated => '评分最高';

  @override
  String get shelf_most_read => '阅读最多';

  @override
  String repositories_not_read(String names) {
    return '无法读取：$names';
  }

  @override
  String extensions_updated(String names) {
    return '已更新扩展：$names';
  }

  @override
  String extensions_not_updated(String names) {
    return '无法更新：$names';
  }

  @override
  String get pull_to_refresh_extensions => '下拉以重新读取仓库。';

  @override
  String get check_for_extension_updates_subtitle =>
      '在应用打开时读取仓库。在“扩展”标签页下拉可立即读取。';

  @override
  String get android_proxy_description =>
      '可选：运行 M-Extension-Server 的设备地址，用于在该设备上运行 Mihon 扩展。';

  @override
  String get delete_cookies_message => '这会让你在应用中退出此来源的网站。';

  @override
  String get uninstall_extension_detail => '其设置和登录信息将被删除。书架中的作品会保留。';

  @override
  String get needs_page_tap_zones => '开启“点按两侧翻页”后才能使用。';

  @override
  String get auto_library_update_when =>
      '在应用打开或返回时，如果已超过所设时间，就检查书架作品的新章节。应用关闭时不会检查。';

  @override
  String get user_agent_reset_hint => '留空即可恢复默认值。';

  @override
  String get paused => '已暂停';

  @override
  String get queued => '排队中';

  @override
  String get download_empty_chapter => '来源返回了空章节';

  @override
  String get drag_to_reorder => '拖动以排序';

  @override
  String get bar_mark_read => '标为已读';

  @override
  String get bar_mark_unread => '标为未读';

  @override
  String get bar_mark_seen => '标为已看';

  @override
  String get bar_mark_unseen => '标为未看';

  @override
  String get bar_mark_previous => '之前全部';

  @override
  String get bar_unbookmark => '移除书签';

  @override
  String get bar_buttons_title => '工具栏按钮';

  @override
  String get bar_buttons_help => '拖动可调整顺序。关闭的按钮在顶部的 ⋮ 中。';

  @override
  String get bar_buttons_help_player => '拖动可调整顺序。关闭的按钮在“设置”中。';

  @override
  String get bar_buttons_help_remote => '用箭头调整顺序。关闭的按钮在顶部的 ⋮ 中。';

  @override
  String get bar_names => '按钮下显示名称';

  @override
  String get bar_names_info => '阅读器和播放器中';

  @override
  String get bar_always_there => '始终显示';

  @override
  String get bar_pages => '页面';

  @override
  String get bar_mode => '模式';

  @override
  String get bar_crop => '裁边';

  @override
  String get bar_double => '双页';

  @override
  String get bar_save_page => '保存此页';

  @override
  String get bar_web => '网页';

  @override
  String reader_read_from(String group) {
    return '读 $group 的版本';
  }

  @override
  String get reader_read_copy => '读另一个版本';

  @override
  String get delete_all_downloads => '删除所有下载';

  @override
  String get delete_all_downloads_message =>
      '此设备上所有已下载的章节和剧集都会被删除，下载队列也会清空。书架中的作品会保留。';

  @override
  String get downloads_deleted => '下载已删除';

  @override
  String get local_folders_read => '已重新读取本地文件夹';

  @override
  String local_folder_overlap(String name) {
    return '这与已添加的“$name”重叠。';
  }

  @override
  String local_folder_access_restored(String name) {
    return '已恢复对“$name”的访问。';
  }

  @override
  String get local_folder_cant_reach => '无法访问';

  @override
  String get local_folder_access_lost => '访问已丢失';

  @override
  String get local_folder_repick => '重新选择';

  @override
  String get local_folder_change_location => '更改位置';

  @override
  String get remove_local_folder => '移除文件夹';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个作品',
    );
    return '你的文件不会被改动。文件夹重新添加之前，$_temp0会被隐藏。';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个作品',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => '全部';

  @override
  String get local_empty_no_folder => '还没有文件夹';

  @override
  String get local_empty_no_folder_msg => '添加存放图书、漫画或动画的文件夹，或从“文件”中打开一个文件。';

  @override
  String get local_empty_no_titles => '文件夹中没有找到内容';

  @override
  String get local_formats_novel =>
      '图书可为 EPUB、MOBI、AZW3、FB2 或 TXT 文件：单独一个文件，或每本书一个文件夹。';

  @override
  String get local_formats_novel_no_web =>
      '图书需为 EPUB 或 TXT 文件：单独一个文件，或每本书一个文件夹。不支持 MOBI、AZW3 和 FB2。';

  @override
  String get local_formats_manga =>
      '每部作品是一个包含章节的文件夹：图片文件夹，或 CBZ、ZIP、CBT、TAR 文件。图片为 JPG、PNG 和 WebP。';

  @override
  String get local_formats_anime =>
      '每部作品是一个视频文件夹（MP4、MKV、MOV、AVI、FLV、WMV 或 MPEG）或音频文件夹。单个文件的有声书（M4B、MP3、M4A、AAC、OGG、Opus 或 FLAC）也可以直接放置。';

  @override
  String get local_book_in_icloud => '这本书还在 iCloud 中，尚未下载到此设备。';

  @override
  String get local_book_in_icloud_short => '在 iCloud 中';

  @override
  String get local_book_cant_read => '无法读取';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '无法读取 $name：$error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    return '$folders个文件夹中的 $titles 部作品';
  }

  @override
  String get local_source_empty => '尚未找到内容';

  @override
  String get local_title_gone => '该作品已不在你的文件夹中。';

  @override
  String local_folder_name_used(String name) {
    return '已有名为“$name”的文件夹。';
  }

  @override
  String get local_folder_name_invalid => '名称不能包含 / 或 \\';

  @override
  String get details => '详情';

  @override
  String get sync_pair_again => '主机已不再识别此设备。请在“设置”>“备份与同步”中重新将此设备与主机配对。';

  @override
  String get book_copy => '复制';

  @override
  String get book_highlight => '高亮';

  @override
  String get book_note => '笔记';

  @override
  String get book_go_to_note => '前往注释';

  @override
  String get book_copied => '已复制';

  @override
  String get book_lookup_copy_text => '复制所选文字';

  @override
  String book_cannot_open(String message) {
    return '无法打开此书：$message';
  }

  @override
  String get book_cannot_open_now => '暂时无法打开这本书。';

  @override
  String get book_format_not_supported =>
      '此设备的阅读器只能打开 EPUB 和 TXT 图书。请将这本书转换为 EPUB 后再阅读。';

  @override
  String get book_back => '返回';

  @override
  String book_back_to_page(String page) {
    return '返回第 $page 页';
  }

  @override
  String get book_back_to_timer => '回到开始定时的地方';

  @override
  String get bar_listen => '朗读';

  @override
  String get bar_rotate => '旋转';

  @override
  String get bar_scroll => '滚动';

  @override
  String book_page(String page) {
    return '第 $page 页';
  }

  @override
  String book_chapter_short(String number) {
    return '第 $number 章';
  }

  @override
  String get book_contents => '目录';

  @override
  String get book_bookmarks => '书签';

  @override
  String get book_highlights => '高亮与笔记';

  @override
  String get book_look => '主题与设置';

  @override
  String book_page_of(String current, String total) {
    return '$current / $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return '第 $current / $total 章';
  }

  @override
  String book_minutes_left(int count) {
    return '本章剩余 $count 分钟';
  }

  @override
  String book_pages_left(int count) {
    return '本章还剩 $count 页';
  }

  @override
  String book_time_left_book(String time) {
    return '全书还剩 $time';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get book_status_cycle => '切换进度显示';

  @override
  String get book_highlight_deleted => '已删除高亮';

  @override
  String get book_bookmark_removed => '已移除书签';

  @override
  String get book_incognito_not_saved => '无痕模式：高亮和笔记不会保存。';

  @override
  String get book_underline => '下划线';

  @override
  String get book_color_yellow => '黄色';

  @override
  String get book_color_green => '绿色';

  @override
  String get book_color_blue => '蓝色';

  @override
  String get book_color_pink => '粉色';

  @override
  String get book_color_purple => '紫色';

  @override
  String get book_search_previous => '上一个结果';

  @override
  String get book_search_next => '下一个结果';

  @override
  String book_search_position(int current, int total) {
    return '第 $current 个，共 $total 个';
  }

  @override
  String get book_settings_reset => '已恢复默认设置';

  @override
  String get vocabulary_no_match => '没有匹配的单词';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个单词',
      one: '已删除单词',
    );
    return '$_temp0';
  }

  @override
  String get book_export => '导出';

  @override
  String get book_no_bookmarks => '还没有书签。点按顶部的书签按钮来标记页面。';

  @override
  String get book_no_highlights => '还没有高亮。选择文字即可高亮或添加笔记。';

  @override
  String get book_search_hint => '在本书中搜索';

  @override
  String book_go_to_page(String page) {
    return '前往第 $page 页';
  }

  @override
  String book_go_to_chapter(String number) {
    return '前往第 $number 章';
  }

  @override
  String book_search_count(int count) {
    return '$count 个结果';
  }

  @override
  String get book_ios_dictionary => 'iOS 词典';

  @override
  String get book_translate_into => '翻译为';

  @override
  String get book_second_language => '第二语言';

  @override
  String book_second_language_for(String language) {
    return '用于已经是$language的文字';
  }

  @override
  String get book_lookup => '查词';

  @override
  String get book_device_language => '设备语言';

  @override
  String get book_lookup_speak => '朗读';

  @override
  String get book_lookup_save => '存入生词本';

  @override
  String get book_lookup_saved => '已存入生词本';

  @override
  String get book_lookup_known => '已在生词本中';

  @override
  String get book_lookup_saved_empty => '已保存，但没有释义';

  @override
  String get book_lookup_removed => '已从生词本移除';

  @override
  String get book_lookup_try_part => '查其中一部分：';

  @override
  String book_lookup_needs_download(String languages) {
    return '翻译$languages需要先下载一次，之后可离线使用。';
  }

  @override
  String get book_lookup_download => '下载';

  @override
  String book_lookup_downloading(String languages) {
    return '正在准备在此设备上翻译$languages';
  }

  @override
  String book_lookup_same(String language) {
    return '这已经是$language。请选择要译成的第二语言。';
  }

  @override
  String get book_lookup_search_languages => '搜索语言';

  @override
  String get book_lookup_on_device => '此设备上';

  @override
  String get book_lookup_recent => '最近';

  @override
  String get book_lookup_all => '所有语言';

  @override
  String get book_chapter_slow => '本章加载时间过长。';

  @override
  String get book_lookup_instant => '长按单词时直接打开卡片';

  @override
  String get book_lookup_edge => '卡片位置';

  @override
  String get book_lookup_auto => '自动';

  @override
  String get book_lookup_top => '顶部';

  @override
  String get book_lookup_bottom => '底部';

  @override
  String get book_lookup_to_top => '将卡片移到顶部';

  @override
  String get book_lookup_to_bottom => '将卡片移到底部';

  @override
  String get book_lookup_in_sentence => '在这句话中';

  @override
  String get book_lookup_ask_meaning => '问 AI 它在这里的意思';

  @override
  String get book_lookup_find => '在本书中查找';

  @override
  String get book_lookup_remove => '从生词本移除';

  @override
  String get book_translate => '翻译';

  @override
  String get book_dictionary => '词典';

  @override
  String get book_translator => '翻译服务';

  @override
  String get book_lookup_translation => '翻译';

  @override
  String get book_lookup_back => '返回';

  @override
  String get book_pronunciation => '发音';

  @override
  String book_lookup_similar(String words) {
    return '近义词：$words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return '所有词典中都没有“$word”。';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionary中没有“$word”。';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '无法连接$dictionary，请检查网络。';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary拒绝了请求。';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary已响应，但无法解析其内容。';
  }

  @override
  String get book_offline_missing => '离线词典尚未下载到此设备。';

  @override
  String book_lookup_phrase(String phrase) {
    return '查询 $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name需要你的密钥：请在查词设置的“翻译服务”中填写。';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name拒绝了密钥$detail。';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name：请求过多或额度已用完$detail。';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '无法连接$name。';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name未及时响应。';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name无法翻译$languages。';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name无法翻译这段内容$detail。';
  }

  @override
  String book_lookup_try(String name) {
    return '改用$name';
  }

  @override
  String get book_lookup_not_saved => '未能保存。';

  @override
  String get book_dictionary_cambridge_zh => '剑桥英汉';

  @override
  String get book_dictionary_cambridge_zh_short => '剑桥英汉';

  @override
  String get book_dictionary_about_youdao => '双语';

  @override
  String get book_dictionary_about_bing => '双语，带例句';

  @override
  String get book_dictionary_about_cambridge_zh => '双语学习词典';

  @override
  String get book_dictionary_about_offline => '离线，双语';

  @override
  String get book_dictionary_about_cambridge => '学习词典，带等级';

  @override
  String get book_dictionary_about_oxford => '学习词典';

  @override
  String get book_dictionary_about_longman => '学习词典';

  @override
  String get book_dictionary_about_google => '简明释义和同义词';

  @override
  String get book_dictionary_about_vocabulary => '用浅显的话讲解';

  @override
  String get book_dictionary_en => '英文词典';

  @override
  String get book_dictionary_zh => '中文词典';

  @override
  String get book_dictionaries => '词典';

  @override
  String get book_dictionary_other => '其他语言的词典';

  @override
  String get book_dictionaries_order_note =>
      '由第一个打开的词典回答；查不到词或无法连接时，按此顺序改用其他词典。';

  @override
  String get book_offline_state_missing => '未下载';

  @override
  String get book_lookup_card_settings => '查词卡片';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return '$dictionary中没有。以下来自$other：';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why以下来自$dictionary：';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return '$dictionaries没有回应。';
  }

  @override
  String get book_lookup_none_on => '适用于这个词的词典都已关闭。';

  @override
  String get book_lookup_did_you_mean => '你要查的是不是：';

  @override
  String get book_dictionary_about_apple => '苹果词典，在 iOS 设置中打开';

  @override
  String get book_dictionary_about_guifan => '规范汉语，附英文';

  @override
  String get book_dictionary_about_moedict => '台湾辞典，也收古语词';

  @override
  String get book_dictionary_about_hanying => '双语';

  @override
  String get book_dictionary_about_cedict => '离线，双语 · CC-CEDICT（CC BY-SA 4.0）';

  @override
  String get book_dictionary_about_baike => '百科全书';

  @override
  String get book_dictionary_about_wiktionary => '免费，多种语言';

  @override
  String get book_lookup_google => '用 Google 搜索';

  @override
  String get book_translator_apple => 'Apple 翻译';

  @override
  String get book_translator_ai => 'AI 模型';

  @override
  String get book_translator_about_google => '免费，无需密钥';

  @override
  String get book_translator_about_apple => '在此 iPhone 上翻译，文本不会离开设备';

  @override
  String get book_translator_about_deepl => '你的 DeepL API 密钥；免费版每月 50 万字符';

  @override
  String get book_translator_about_azure => '你的 Azure 翻译密钥；免费层每月 200 万字符';

  @override
  String get book_translator_about_ai => '使用“问 AI”所选的服务；还会说明这个词在此处的意思';

  @override
  String get book_translator_key => '密钥';

  @override
  String get book_translator_region => '区域';

  @override
  String get book_translator_url => 'API 地址';

  @override
  String get book_translator_model => '模型';

  @override
  String get book_translator_keys_stay =>
      '密钥保存在此设备的安全存储中。它们不会同步，只有设了密码的备份才能包含它们。';

  @override
  String get book_translator_show_key => '显示密钥';

  @override
  String get book_translator_hide_key => '隐藏密钥';

  @override
  String get book_translator_key_failed => '无法将密钥存入此设备，关闭应用前仍可使用。';

  @override
  String get book_form_possessive => '所有格';

  @override
  String get book_form_plural => '复数';

  @override
  String get book_form_past => '过去式';

  @override
  String get book_form_past_participle => '过去分词';

  @override
  String get book_form_ing => '现在分词';

  @override
  String get book_form_third => '第三人称单数';

  @override
  String get book_form_comparative => '比较级';

  @override
  String get book_form_superlative => '最高级';

  @override
  String book_form_of(String kinds, String base) {
    return '$base 的$kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base 的变形';
  }

  @override
  String get book_lookup_more => '更多';

  @override
  String get book_lookup_less => '收起';

  @override
  String get book_offline_dictionary => '离线词典';

  @override
  String book_offline_delete_msg(String size) {
    return '删除离线词典？再次使用需要重新下载（$size）。';
  }

  @override
  String get book_offline_delete_failed => '无法删除词典。';

  @override
  String book_offline_download(String size) {
    return '下载（$size）';
  }

  @override
  String book_offline_downloading(int percent) {
    return '正在下载… $percent%';
  }

  @override
  String get book_offline_failed => '词典下载失败。';

  @override
  String get book_auto_slower => '减慢';

  @override
  String get book_auto_faster => '加快';

  @override
  String book_auto_wpm(int words) {
    return '$words 词/分';
  }

  @override
  String get book_translate_paragraphs => '段落下方显示译文';

  @override
  String get book_translate_paragraphs_about => '使用查词时所选的翻译服务';

  @override
  String get book_search_all_chapters => '搜索所有章节';

  @override
  String get book_search_opened_only => '只搜索了已下载和已打开的章节，其余章节需从来源获取';

  @override
  String get book_pictures => '插图';

  @override
  String book_picture_number(int number) {
    return '第 $number 张图';
  }

  @override
  String get book_no_pictures => '这本书里没有插图。';

  @override
  String get book_no_pictures_opened => '已打开的章节里没有插图。';

  @override
  String get book_pictures_all_chapters => '查看所有章节';

  @override
  String get book_pictures_opened_only => '只查看了已打开的章节，其余章节需从来源获取';

  @override
  String get book_show_in_book => '在书中查看';

  @override
  String get vocabulary => '生词本';

  @override
  String get vocabulary_empty => '在书中查词卡片里保存的单词会显示在这里。';

  @override
  String get vocabulary_go_to_place => '跳到原文';

  @override
  String get vocabulary_book_gone => '这本书已不在书架中。';

  @override
  String get vocabulary_all_books => '所有书';

  @override
  String get vocabulary_review => '复习';

  @override
  String vocabulary_review_today(int count) {
    return '今天 $count 个单词';
  }

  @override
  String get vocabulary_review_nothing => '暂无待复习';

  @override
  String vocabulary_review_waits(String when) {
    return '暂无待复习 · 下次：$when';
  }

  @override
  String vocabulary_review_next(String when) {
    return '下次复习：$when';
  }

  @override
  String get vocabulary_when_later => '今天晚些时候';

  @override
  String get vocabulary_when_tomorrow => '明天';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    return '今天还剩 $count 个';
  }

  @override
  String get vocabulary_review_show => '显示答案';

  @override
  String get review_again => '重来';

  @override
  String get review_hard => '困难';

  @override
  String get review_good => '良好';

  @override
  String get review_easy => '简单';

  @override
  String review_days(int count) {
    return '$count 天';
  }

  @override
  String get vocabulary_review_done => '今天的复习完成了';

  @override
  String vocabulary_review_count(int count) {
    return '已复习 $count 个单词';
  }

  @override
  String get vocabulary_review_more => '再来 10 个';

  @override
  String get anki_add => '添加到 Anki';

  @override
  String get anki_export => '导出 Anki 文件';

  @override
  String get anki_added => '已添加到 Anki';

  @override
  String anki_send(int count) {
    return '发送 $count 个新单词';
  }

  @override
  String anki_sent(int count) {
    return '已发送 $count 个单词到 Anki';
  }

  @override
  String get anki_updated => '已在 Anki 中更新';

  @override
  String get anki_connect_missing => '请打开装有 AnkiConnect 插件的 Anki 再添加卡片。';

  @override
  String get anki_mobile_missing => '请先安装 AnkiMobile 再添加卡片。';

  @override
  String anki_failed(String error) {
    return 'Anki 没有接受这张卡片：$error';
  }

  @override
  String get anki_settings => 'Anki 卡片';

  @override
  String get anki_button => '一键制卡';

  @override
  String get anki_button_info => '查词卡片上的按钮可立即添加到 Anki';

  @override
  String get anki_word_audio => '单词发音';

  @override
  String get anki_picture => '图片';

  @override
  String get anki_deck => '牌组';

  @override
  String get anki_note_type => '笔记类型';

  @override
  String get anki_front_field => '正面字段';

  @override
  String get anki_back_field => '背面字段';

  @override
  String get anki_profile => 'AnkiMobile 配置文件（可选）';

  @override
  String local_scan_failed(String error) {
    return '无法读取书籍文件夹：$error';
  }

  @override
  String library_save_failed(String reason) {
    return '无法保存书架：$reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书还在 iCloud 中：连上 Wi-Fi 或打开时载入章节',
      one: '1 本书还在 iCloud 中：连上 Wi-Fi 或打开时载入章节',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '无法读取 $names：文件已损坏或受 DRM 保护';
  }

  @override
  String local_folders_unreachable(String names) {
    return '无法打开 $names：文件夹可能已移动，或其磁盘、iCloud 访问已失效';
  }

  @override
  String local_folder_unreachable(String names) {
    return '无法打开 $names：文件夹已无法访问，请重新选择。';
  }

  @override
  String get book_note_hint => '添加笔记';

  @override
  String get book_finished => '已读到结尾';

  @override
  String book_next(String name) {
    return '下一本：$name';
  }

  @override
  String get book_theme_auto => '自动';

  @override
  String get book_theme_white => '白色';

  @override
  String get book_theme_paper => '纸张';

  @override
  String get book_theme_calm => '柔和';

  @override
  String get book_theme_focus => '专注';

  @override
  String get book_theme_quiet => '静谧';

  @override
  String get book_theme_night => '夜间';

  @override
  String get book_theme_custom => '自定义';

  @override
  String get book_font => '字体';

  @override
  String get book_font_original => '原书字体';

  @override
  String get book_font_zh => '中文书的字体';

  @override
  String book_font_delete_msg(String size) {
    return '删除此字体？再次使用需要重新下载（$size）。';
  }

  @override
  String get book_font_failed => '字体下载失败。';

  @override
  String get book_view => '阅读方式';

  @override
  String get book_view_books => '书籍的阅读方式';

  @override
  String get book_view_web => '网络小说的阅读方式';

  @override
  String get book_view_pages => '翻页';

  @override
  String get book_view_scroll => '滚动';

  @override
  String get book_stop_at_chapter_ends => '在章节末尾停下';

  @override
  String get book_page_turn => '翻页效果';

  @override
  String get book_turn_slide => '滑动';

  @override
  String get book_turn_curl => '卷页';

  @override
  String get book_turn_fade => '淡入';

  @override
  String get book_turn_none => '无';

  @override
  String get book_two_pages => '宽屏时双页并排';

  @override
  String get book_taps => '点按';

  @override
  String get book_taps_margins => '两侧翻页';

  @override
  String get book_taps_forward => '两侧都翻下一页';

  @override
  String get book_taps_none => '仅显示控件';

  @override
  String get book_layout => '排版';

  @override
  String get book_line_spacing => '行距';

  @override
  String get book_as_book => '原书';

  @override
  String get book_margins => '页边距';

  @override
  String get book_line_length => '行宽';

  @override
  String get book_character_spacing => '字间距';

  @override
  String get book_word_spacing => '词间距';

  @override
  String get book_paragraphs => '段落';

  @override
  String get book_paragraphs_indent => '首行缩进';

  @override
  String get book_paragraphs_spaced => '段间空行';

  @override
  String get book_justify => '两端对齐';

  @override
  String get book_hyphenate => '自动断词';

  @override
  String get book_bold => '粗体文字';

  @override
  String get book_publisher_styles => '保留原书样式';

  @override
  String get book_horizontal_text => '横排文字';

  @override
  String get book_vertical_text => '竖排文字';

  @override
  String get book_marks => '标记';

  @override
  String get book_no_marks => '还没有标记。点按顶部的书签，或选择文字进行高亮。';

  @override
  String get book_no_notes => '还没有笔记。选择文字即可添加。';

  @override
  String book_note_line(String note) {
    return '笔记：$note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return '第 $page/$total 页';
  }

  @override
  String get book_other_buttons => '其他按钮';

  @override
  String get book_jump_title => '跳转';

  @override
  String get book_jump_page => '页码';

  @override
  String get book_jump_chapter => '章节';

  @override
  String get book_jump_percent => '百分比';

  @override
  String get book_line_guide => '阅读标尺';

  @override
  String get book_status_line => '状态栏';

  @override
  String get book_show_page => '页码';

  @override
  String get book_show_place => '页码或章节号';

  @override
  String get book_show_pages_left => '本章剩余页数';

  @override
  String get book_show_time_left => '本章剩余时间';

  @override
  String get book_show_percent => '全书进度';

  @override
  String get book_read_aloud => '朗读';

  @override
  String get book_nothing_to_read => '这里没有可朗读的内容';

  @override
  String get book_sleep_timer => '睡眠定时';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get book_sleep_chapter_end => '本章结束时';

  @override
  String get sleep_episode_end => '本集结束时';

  @override
  String get sleep_timer_paused => '睡眠定时已暂停播放';

  @override
  String sleep_timer_again(String length) {
    return '已重新设置睡眠定时：$length';
  }

  @override
  String get sleep_time_left => '剩余时间';

  @override
  String get sleep_set_for => '设定时长';

  @override
  String get sleep_stops_at => '停止时间';

  @override
  String sleep_stops_at_time(String time) {
    return '将于 $time 停止';
  }

  @override
  String get sleep_or_at_end => '或在播完后停止';

  @override
  String get sleep_this_chapter => '本章';

  @override
  String get sleep_this_file => '本文件';

  @override
  String get sleep_this_episode => '本集';

  @override
  String get sleep_the_book => '全书';

  @override
  String get sleep_whole_book => '全书';

  @override
  String sleep_in(String time) {
    return '$time后';
  }

  @override
  String get tts_back_to_voice => '回到朗读处';

  @override
  String get tts_voice_automatic => '自动';

  @override
  String get tts_voice_system => '系统语音';

  @override
  String get book_voice => '语音';

  @override
  String get book_voice_premium => '高级';

  @override
  String get book_voice_enhanced => '增强';

  @override
  String get book_voice_download => '下载更好的 Apple 语音';

  @override
  String get book_voice_download_how =>
      '离开 Tabiyomi，打开 iOS 自带的“设置”（灰色齿轮），依次进入“无障碍”›“阅读与朗读”›“声音”，选择语言，下载标有“增强”或“高级”的声音，之后它会显示在这里。';

  @override
  String get speech_rules => '发音规则';

  @override
  String get speech_rules_empty => '规则会在朗读前，把人名、词语或读音替换成你希望听到的说法。';

  @override
  String get speech_rule_add => '添加规则';

  @override
  String get speech_rule_edit => '编辑规则';

  @override
  String get speech_rule_find => '查找';

  @override
  String get speech_rule_replace => '改读为';

  @override
  String get speech_rule_regex => '正则表达式';

  @override
  String get speech_rule_sample => '示例句子';

  @override
  String get speech_rule_silent => '不读出';

  @override
  String speech_rule_sounds(String text) {
    return '读作：$text';
  }

  @override
  String get speech_rule_deleted => '已删除规则';

  @override
  String get removed_from_library => '已从书架移除';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 部作品从书架移除',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files => '已从书架移除，包括导入的文件';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 部作品标为已读',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 部作品标为未读',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => '此分类中还没有作品';

  @override
  String get empty_category_hint => '在书架中长按作品将其选中，然后设置分类。';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$titles 部作品有 $chapters 个新章节',
      zero: '没有新章节',
    );
    return '$_temp0';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$titles 部作品新增 $chapters 集',
      zero: '没有新剧集',
    );
    return '$_temp0';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '按更新设置跳过了 $count 部作品',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => '已清除更新错误';

  @override
  String get scale_type_fill_screen => '填满屏幕';

  @override
  String get scale_type_shrink => '仅缩小';

  @override
  String get danmaku_outline_thin => '细';

  @override
  String get danmaku_outline_thick => '粗';

  @override
  String get danmaku_no_outline => '无描边';

  @override
  String get player_finding_video => '正在查找视频';

  @override
  String get player_other_servers => '试试其他服务器';

  @override
  String get player_release_to_cancel => '松手取消';

  @override
  String get player_video_failed => '视频未能加载';

  @override
  String player_video_failed_from(String source) {
    return '来自 $source 的视频未能加载';
  }

  @override
  String get danmaku_no_limit => '不限';

  @override
  String get danmaku_white => '统一为白色';

  @override
  String get reload_chapter => '重新加载章节';

  @override
  String get downloads_disk_full => '存储空间不足，下载已暂停。';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 章已加入队列，下载已暂停。',
      one: '1 章已加入队列，下载已暂停。',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 集已加入队列，下载已暂停。',
      one: '1 集已加入队列，下载已暂停。',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => '上次备份';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    return '书架现有 $manga 部漫画、$anime 部动画、$novels 本小说。';
  }

  @override
  String get device_sync_leave_message =>
      '两边都不会删除任何内容。在此期间你在这里删除的内容，会在此设备重新加入后恢复。';

  @override
  String get sync_between_devices => '在你的设备之间';

  @override
  String get sync_through_storage => '通过你自己的存储';

  @override
  String get sync_pair_with => '与设备或服务器配对';

  @override
  String get sync_pair_with_summary => '扫描它的二维码或粘贴链接';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': ' iPhone',
      'ipad': ' iPad',
      'computer': '电脑',
      'other': '设备',
    });
    return '让其他设备与这台$_temp0配对';
  }

  @override
  String get sync_let_others_summary => '应用打开时由它保存书架';

  @override
  String get webdav_summary => 'Nextcloud、NAS、自己的服务器';

  @override
  String get webdav_address => '地址';

  @override
  String get webdav_address_invalid => '这不是一个地址';

  @override
  String get webdav_change => '更改地址';

  @override
  String get webdav_connect => '连接';

  @override
  String sync_with_name(String name) {
    return '与 $name';
  }

  @override
  String get sync_other_way => '改用其他方式同步';

  @override
  String get sync_stop_storage_message => '这里和存储中的内容都不会删除。';

  @override
  String get storage_away => '无法连接存储';

  @override
  String get storage_away_help => '请检查网络和地址。';

  @override
  String get storage_certificate => '本设备不信任它的证书。';

  @override
  String get storage_sign_in => '名称或密码错误。';

  @override
  String get storage_forbidden => '这个账号无权在那里保存文件。';

  @override
  String get storage_not_found => '这个地址下什么也没有。';

  @override
  String get storage_not_webdav => '这个地址不是 WebDAV。';

  @override
  String get storage_conflict => '存储无法把文件放到那里。请检查地址。';

  @override
  String get storage_locked => '存储中的一个文件被锁定。请稍后再试。';

  @override
  String get storage_full => '存储空间已满。';

  @override
  String get storage_other => '存储返回了错误。';

  @override
  String storage_file_damaged(String device) {
    return '存储中来自 $device 的一个文件已损坏，已跳过。';
  }

  @override
  String storage_file_newer(String device) {
    return '$device 上的 Tabiyomi 版本更新。请更新本设备以接收它的内容。';
  }

  @override
  String get storage_device_unnamed => '另一台设备';

  @override
  String get storage_devices_none => '还没有设备在此同步';

  @override
  String get storage_forget_message => '将从存储中删除它的文件。它已同步的内容会保留在你的设备上。';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': ' iPhone',
      'ipad': ' iPad',
      'computer': '电脑',
      'other': '设备',
    });
    return '其他设备改用此$_temp0的书架';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': '这部 iPhone ',
      'ipad': '这台 iPad ',
      'computer': '这台电脑',
      'other': '此设备',
    });
    return '$_temp0从其他设备获取所有内容';
  }

  @override
  String get sync_upload_storage_info => '对于其他设备上也有的内容，将以本设备的数据覆盖。那边不会删除任何内容。';

  @override
  String get sync_download_storage_info => '从存储中取回全部内容。本设备上不会删除任何内容。';

  @override
  String get storage_forget_unnamed => '移除另一台设备？';

  @override
  String get download_video_quality => '视频画质';

  @override
  String get download_video_quality_subtitle => '来源提供多个视频时，下载剧集所选用的那一个。';

  @override
  String get download_video_first => '来源的第一个';

  @override
  String get download_video_best => '最高';

  @override
  String get download_video_smallest => '最小';

  @override
  String get keep_screen_on_while_downloading => '下载时保持屏幕常亮';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      '从 iOS 26 起，你手动开始的下载在锁屏后会继续；其他下载很快就会停止';

  @override
  String get default_category => '默认分类';

  @override
  String get default_category_description => '将作品加入书架时放入的分类';

  @override
  String get default_category_ask => '每次询问';

  @override
  String get default_category_none => '无分类';

  @override
  String added_to_category(String name) {
    return '已添加到 $name';
  }

  @override
  String get change => '更改';

  @override
  String get mark_all_as_read => '全部标为已读';

  @override
  String get marked_as_read => '已标为已读';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '将此备份合并到当前书架，或用它替换你的$_temp0。';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '删除你的$_temp0，换成此备份中的。其他内容保持不变。';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '准备替换你的$_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '这将删除你的$_temp0（$currentCount 部作品），并替换为备份中的 $backupCount 部作品。其他内容保持不变，包括本地书籍。只能通过回滚撤销。';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '已将你的$_temp0替换为备份中的 $count 部作品。';
  }

  @override
  String get skip_intro_length => '跳过时长';

  @override
  String get danmaku_delay => '弹幕延迟';

  @override
  String get danmaku_delay_hint => '弹幕出现得太早就往 + 调，太晚就往 - 调。只对本作品生效，并会记住。';

  @override
  String get fullscreen_phone_info => '阅读时隐藏时间和电量。';

  @override
  String get restore_kotatsu_warning =>
      '这会用备份中的漫画及其分类替换你现有的漫画和分类。动画、小说和本地书籍保持不变。章节和阅读进度不会导入。';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源尚未安装：$names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => '问 AI';

  @override
  String get ask_grammar => '语法';

  @override
  String get ask_simpler => '说简单点';

  @override
  String get ask_background => '背景知识';

  @override
  String get ask_field_hint => '自己提问';

  @override
  String get ask_send => '发送';

  @override
  String get ask_stop => '停止';

  @override
  String get ask_thinking => '思考中…';

  @override
  String ask_asking(String service) {
    return '正在询问$service…';
  }

  @override
  String get ask_this_iphone => '此 iPhone';

  @override
  String get ask_my_computer => '我的电脑';

  @override
  String get ask_other_address => '其他地址';

  @override
  String ask_stood_in(String problem) {
    return '$problem改由此 iPhone 回答。';
  }

  @override
  String get ask_settings => '“问 AI”设置';

  @override
  String ask_fail_no_key(String service) {
    return '还没有填写$service的密钥。';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service还需要地址和模型。';
  }

  @override
  String ask_fail_key(String service) {
    return '$service不接受此密钥。';
  }

  @override
  String ask_fail_credit(String service) {
    return '$service账户余额不足。';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service 已达到限额。';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '每分钟 $count 个 token',
      'tokens_day': '每天 $count 个 token',
      'requests_day': '每天 $count 次请求',
      'other': '每分钟 $count 次请求',
    });
    return '$service 允许此模型$_temp0。';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds 秒后自动继续。';
  }

  @override
  String ask_limit_try_in(String time) {
    return '请在 $time后重试。';
  }

  @override
  String get ask_limit_try_later => '请稍后重试。';

  @override
  String get ask_other_model => '换个模型';

  @override
  String get ask_other_translator => '换个翻译';

  @override
  String ask_fail_network(String service) {
    return '无法连接$service，请检查网络。';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service回应超时。';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service拒绝回答这个问题。';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service无法用 $model 回答。请选择其他模型。';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model 需要付费的$service账户。请选择其他模型。';
  }

  @override
  String ask_fail_access(String service, String model) {
    return '你的$service密钥无权使用 $model。请选择其他模型。';
  }

  @override
  String ask_fail_too_long(String service) {
    return '内容超出了$service的长度限制，请少选一些。';
  }

  @override
  String ask_fail_server(String service) {
    return '$service服务出错，请稍后再试。';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service没有返回回答。';
  }

  @override
  String get ask_fail_cut => '回答达到长度上限，已被截断。';

  @override
  String get ask_stopped => '已停止。';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service无法回答：$detail';
  }

  @override
  String get ask_device_off => '要使用本机模型，请在 iPhone 的“设置”中开启 Apple 智能。';

  @override
  String get ask_device_downloading => 'iPhone 仍在下载模型。';

  @override
  String get ask_device_ineligible => '此 iPhone 无法运行 Apple 的模型。';

  @override
  String get ask_device_old => 'Apple 的模型需要 iOS 26。';

  @override
  String get ask_device_language => '此 iPhone 的模型不支持这种语言。';

  @override
  String get ask_device_about => '免费、离线，内容不会离开 iPhone';

  @override
  String get ask_keyless_note => '无需密钥、免费：每分钟 2 个问题。';

  @override
  String ask_sent(String service) {
    return '$service会收到选中的文字、所在的句子和段落、书名和作者，以及你的问题。';
  }

  @override
  String get ask_sent_device => '所有内容都留在此 iPhone 上。';

  @override
  String get ask_sent_gemini =>
      'Google 会收到选中的文字、所在的句子和段落、书名和作者，以及你的问题；使用免费密钥发送的内容可能被用于改进其产品。';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter 会把选中的文字、所在的句子和段落、书名和作者，以及你的问题转交给运行该模型的公司。';

  @override
  String get ask_sent_ovh =>
      'OVHcloud 会收到选中的文字、所在的句子和段落、书名和作者，以及你的问题；其声明不会保存这些内容。';

  @override
  String get ask_sent_own => '选中的文字、所在的句子和段落、书名和作者，以及你的问题会发送到你填写的地址。';

  @override
  String get ask_none => '尚未设置';

  @override
  String get ask_group_paid => '付费';

  @override
  String get ask_group_own => '自备';

  @override
  String get ask_key_optional => '密钥（如需要）';

  @override
  String get ask_get_key => '获取密钥';

  @override
  String get ask_choose_model => '从服务的列表中选择';

  @override
  String get ask_no_models => '没有列出任何模型。';

  @override
  String get ask_models_works => '可用';

  @override
  String get ask_models_untried => '尚未检测';

  @override
  String get ask_models_fail => '不可用';

  @override
  String get ask_models_check => '检查';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '检测全部 $count 个',
      one: '检测',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return '正在检测，$done/$total';
  }

  @override
  String get ask_models_patience => '每个回答的时限';

  @override
  String get ask_models_patience_about => '更慢的模型归入“不可用”。';

  @override
  String get ask_models_check_about => '检查会向每个模型发送一个简短的问题。';

  @override
  String get ask_model_credit => '需要余额';

  @override
  String get ask_model_access => '你的密钥无权使用';

  @override
  String get ask_model_unfit => '不回答问题';

  @override
  String get ask_model_free => '免费';

  @override
  String ask_model_slow(int seconds) {
    return '超过 $seconds 秒';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String ask_model_over(int seconds) {
    return '超过 $seconds 秒';
  }

  @override
  String ask_model_score(int score) {
    return '$score/100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score/100';
  }

  @override
  String get ask_sort_both => '最佳';

  @override
  String get ask_sort_fast => '最快';

  @override
  String get ask_sort_smart => '最聪明';

  @override
  String get ask_scores_from =>
      '最聪明：在 Arena 的盲测投票中胜过 100 个模型里的多少个。≈ 由发布时间和价格推算。';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model 已思考 $seconds 秒。';
  }

  @override
  String get ask_testing => '测试中…';

  @override
  String get ask_answer_in => '回答语言';

  @override
  String get ask_save_note => '存为生词笔记';

  @override
  String get ask_note_saved => '已存到生词笔记';

  @override
  String book_lookup_all_senses(int count) {
    return '显示全部 $count 个释义';
  }

  @override
  String get book_lookup_examples => '例句';

  @override
  String get book_lookup_has_none => '未收录';

  @override
  String get book_lookup_no_reply => '无响应';

  @override
  String get book_lookup_arrange => '管理词典…';

  @override
  String get book_lookup_wants_key => '需要密钥';

  @override
  String get book_lookup_keys_languages => '密钥与语言…';

  @override
  String get ask_meaning => '此处含义';

  @override
  String get ask_examples => '例句';

  @override
  String ask_about(String text) {
    return '就“$text”提问';
  }

  @override
  String get ask_again => '重新提问';

  @override
  String get ask_listen => '朗读';

  @override
  String get ask_device_stand_in => '服务没有回答时使用此 iPhone';

  @override
  String get ask_who => '由谁来回答？';

  @override
  String get ask_own_key => '使用自己的密钥';

  @override
  String get ask_own_key_about =>
      'Gemini 和 Groq 免费，也可用 ChatGPT、Claude、DeepSeek…';

  @override
  String get ask_add_or_change => '添加或更改…';

  @override
  String get ask_who_answers => '由谁回答';

  @override
  String get ask_ready => '可用';

  @override
  String get ask_not_ready => '需要密钥';

  @override
  String get ask_add_service => '添加服务';

  @override
  String get ask_add_service_about => '免费的、付费的、你自己的电脑';

  @override
  String get ask_answers => '回答';

  @override
  String get ask_language => '语言';

  @override
  String get ask_language_app => '应用';

  @override
  String get ask_language_book => '书';

  @override
  String get ask_length => '长度';

  @override
  String get ask_length_short => '简短';

  @override
  String get ask_length_long => '详细';

  @override
  String get ask_at_once => '立即询问含义';

  @override
  String get ask_at_once_about => '打开“问 AI”时即提问';

  @override
  String get ask_questions_on_card => '卡片上的问题';

  @override
  String get ask_own_question => '自定义问题';

  @override
  String get ask_own_question_hint => '这个词是怎么来的？';

  @override
  String ask_use_service(String service) {
    return '使用 $service';
  }

  @override
  String ask_remove_service(String service) {
    return '移除 $service';
  }

  @override
  String get ask_suggested => '推荐';

  @override
  String ask_works(String service, String seconds) {
    return '可以使用。$service 用了 $seconds 秒作答。';
  }

  @override
  String get ask_get_free_key => '获取免费密钥';

  @override
  String get ask_with_free_key => '使用免费密钥';

  @override
  String get ask_no_key_about => '无需密钥，每分钟 2 个问题';

  @override
  String get ask_group_free_all => '免费';

  @override
  String get ask_translator_needs => '选择一个服务后即可用它翻译';

  @override
  String ask_removed(String service) {
    return '已移除 $service';
  }

  @override
  String get manga_reader => '漫画阅读器';

  @override
  String get downloads_and_storage => '下载与存储';

  @override
  String get backup_and_sync => '备份与同步';

  @override
  String get group_files_sources => '文件与来源';

  @override
  String get settings_tab_backup => '备份';

  @override
  String get settings_tab_pages => '页面';

  @override
  String get settings_tab_controls => '操作';

  @override
  String get settings_tab_page => '版面';

  @override
  String get settings_tab_controls_screen => '操作与屏幕';

  @override
  String get settings_library_summary => '更新、分类';

  @override
  String get settings_backup_summary => '备份、设备间同步';

  @override
  String get settings_voice_per_language => '按语言分别选择';

  @override
  String settings_needs_on(String name) {
    return '开启“$name”后显示';
  }

  @override
  String settings_needs_off(String name) {
    return '关闭“$name”后显示';
  }

  @override
  String settings_needs_value(String name, String value) {
    return '“$name”设为“$value”时显示';
  }

  @override
  String get settings_needs_dark => '深色主题下显示';

  @override
  String get settings_needs_categories => '有分类后显示';

  @override
  String get discard_changes => '放弃更改？';

  @override
  String get discard => '放弃';

  @override
  String get settings_needs_change => '有可撤销的书架改动时显示';

  @override
  String get flash_frequency => '闪烁频率';

  @override
  String get flash_length => '闪烁时长';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '每$n页',
      one: '每页',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n 毫秒';
  }

  @override
  String get video_decoding => '视频解码';

  @override
  String get group_scripts => '脚本';

  @override
  String get subtitle_appearance => '字幕外观';

  @override
  String chapter_numbered(int number) {
    return '第 $number 章';
  }

  @override
  String get add_files => '添加文件';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个文件',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '剩余 $time';
  }

  @override
  String get downloads_by_title_info => '查看各作品占用的空间，删除章节或剧集';

  @override
  String get free_space => '释放空间';

  @override
  String get delete_read_downloads => '删除已读和已看的下载';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个下载',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个下载',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => '从大到小';

  @override
  String page_of(int page, int total) {
    return '第 $page/$total 页';
  }

  @override
  String get unfinished => '未看完';

  @override
  String get source_check_title => '检查我的来源';

  @override
  String get source_check_subtitle => '向每个已安装的来源请求第一页';

  @override
  String get source_check_start => '重新检查';

  @override
  String get source_check_stop => '停止';

  @override
  String source_check_progress(int done, int total) {
    return '正在检查：已回应 $done/$total';
  }

  @override
  String source_check_last(String when) {
    return '上次检查：$when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源需要处理',
      zero: '已回应的来源均正常',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => '等待中';

  @override
  String get source_check_asking => '检查中';

  @override
  String get source_check_unchecked => '未检查';

  @override
  String get source_check_works => '正常';

  @override
  String source_check_slow(int seconds) {
    return '可用，但较慢（$seconds 秒）';
  }

  @override
  String get source_problem_empty => '有回应，但没有任何作品';

  @override
  String get source_problem_browser => '需要在浏览器中通过验证';

  @override
  String get source_problem_refused => '网站拒绝了请求';

  @override
  String get source_problem_busy => '请求过于频繁，请稍后再试';

  @override
  String get source_problem_page_missing => '找不到页面：网站可能已搬迁';

  @override
  String get source_problem_site_not_found => '找不到网站地址';

  @override
  String get source_problem_no_connection => '无法连接';

  @override
  String get source_problem_site_down => '网站出现故障';

  @override
  String get source_problem_timed_out => '超时未回应';

  @override
  String get source_problem_extension => '扩展出错';

  @override
  String get source_check_open_web => '在网页视图中打开';

  @override
  String get source_check_hide => '隐藏来源';

  @override
  String source_hidden(String name) {
    return '已隐藏 $name。可在“浏览”的筛选中重新显示。';
  }

  @override
  String get sourceless_title => '失去来源的作品';

  @override
  String get sourceless_none => '书架中每部作品的来源都在';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品',
      one: '1 部作品',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => '安装此来源';

  @override
  String get sourceless_installing => '正在安装';

  @override
  String get missing_sources_title => '书架已恢复';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部漫画',
      one: '1 部漫画',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部动画',
      one: '1 部动画',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部小说',
      one: '1 部小说',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '打开它们需要 $count 个来源：',
      one: '打开它们需要 1 个来源：',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '安装 $count 个来源',
      one: '安装 1 个来源',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return '正在安装 $index/$count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已安装 $count 个来源',
      one: '已安装 1 个来源',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '安装 $name';
  }

  @override
  String extension_installed(String name) {
    return '已安装 $name';
  }

  @override
  String get open => '打开';

  @override
  String get later => '稍后';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 部作品的来源在你的任何仓库中都没有。它们在“失去来源的作品”中。',
      one: '有 1 部作品的来源在你的任何仓库中都没有。它在“失去来源的作品”中。',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first。';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first和$second。';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first、$second和$third。';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品还缺来源。请添加它们所在的仓库。',
      one: '1 部作品还缺来源。请添加它所在的仓库。',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺少 $count 个来源。',
      one: '缺少 1 个来源。',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品暂时无法打开。',
      one: '1 部作品暂时无法打开。',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => '搜索所有来源';

  @override
  String get discover => '发现';

  @override
  String get filter_languages => '筛选语言';

  @override
  String get own_files => '自己的文件';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': '此 iPhone 上',
      'ipad': '此 iPad 上',
      'computer': '此电脑上',
      'other': '此设备上',
    });
    return '$_temp0';
  }

  @override
  String get shelf_this_season => '本季';

  @override
  String get source_advice_browser => '在网页视图中打开，通过验证后重试。';

  @override
  String site_check_title(String site) {
    return '$site 想确认你是真人';
  }

  @override
  String get site_check_advice => '通过一次验证后，此页面会自动加载。';

  @override
  String get site_check_open => '打开验证';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品在等待',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused => '在网页视图中打开：网站可能需要验证或登录。';

  @override
  String get source_advice_busy => '请等几分钟后重试。';

  @override
  String get source_advice_page_missing => '请在来源设置中检查网址，或更新扩展。';

  @override
  String get source_advice_site_not_found => '请检查网络连接，以及来源设置中的网址。';

  @override
  String get source_advice_no_connection => '请检查网络连接后重试。';

  @override
  String get source_advice_site_down => '请稍后再试。';

  @override
  String get source_advice_timed_out => '请重试，或在网页视图中打开，看看网站是否正常。';

  @override
  String get source_advice_extension => '请查看扩展是否有更新。';

  @override
  String source_scrambles_pages(String name) {
    return '$name 打乱了页面图片，还原需要本应用未运行的步骤';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': '图片数据',
      'zip': 'ZIP 内的文件',
      'other': '文本',
    });
    return '$name 返回了本应用暂时无法显示的页面（$_temp0）';
  }

  @override
  String extension_server_answered(int status) {
    return '扩展服务器返回 HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return '扩展服务器没有返回任何内容（HTTP $status）。请在 设置 > 浏览 > 扩展服务器 中确认它正在运行。';
  }

  @override
  String extension_server_unreadable(int status) {
    return '无法读取扩展服务器的回应（HTTP $status）';
  }

  @override
  String get episode_details => '剧集信息';

  @override
  String get web_episode_info => '从网络获取剧集标题和图片';

  @override
  String get web_episode_info_info =>
      '还包括更新日期、填充集标记和评分。会将作品名发送给 AniList 和 AniZip，中文名还会发送给 Bangumi。';

  @override
  String episode_airs(int number, String day, String time) {
    return '第$number集将于$day $time播出';
  }

  @override
  String episode_airs_today(int number, String time) {
    return '第$number集将于今天 $time播出';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return '第$number集将于明天 $time播出';
  }

  @override
  String chapter_expected(String day) {
    return '预计$day前后更新新章节';
  }

  @override
  String get chapter_expected_today => '预计今天更新新章节';

  @override
  String get chapter_expected_tomorrow => '预计明天更新新章节';

  @override
  String next_release(String day) {
    return '下次更新：$day';
  }

  @override
  String get next_release_today => '下次更新：今天';

  @override
  String get next_release_tomorrow => '下次更新：明天';

  @override
  String episode_expected(String day) {
    return '预计$day前后更新新剧集';
  }

  @override
  String get episode_expected_today => '预计今天更新新剧集';

  @override
  String get episode_expected_tomorrow => '预计明天更新新剧集';

  @override
  String get blur_unwatched_pictures => '模糊未观看剧集的图片';

  @override
  String get blur_unwatched_pictures_info => '下一集保持清晰';

  @override
  String get stall_title => '加载时间过长';

  @override
  String get no_internet => '没有网络连接';

  @override
  String get lock_stream_ended => '视频流已中断';

  @override
  String get lock_file_gone => '文件已不存在';

  @override
  String get lock_sound_taken => '声音被其他应用占用';

  @override
  String try_server(String server) {
    return '换用 $server';
  }

  @override
  String get keep_waiting => '继续等待';

  @override
  String get load_again => '重新加载';

  @override
  String get reader_translate_page => '翻译此页';

  @override
  String get reader_show_original => '显示原文';

  @override
  String get reader_translating => '正在翻译…';

  @override
  String get reader_reading_page => '正在识别页面';

  @override
  String reader_words_unread(String name) {
    return '$name无法识别此页。';
  }

  @override
  String get reader_load_page_again => '重新加载此页';

  @override
  String get reader_load_again_failed => '无法重新加载此页。';

  @override
  String get reader_go_to_page => '跳转到页';

  @override
  String get torrent_waiting => '正在等待种子';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个节点',
      zero: '尚无节点',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '已下载 $percent%';
  }

  @override
  String get torrent_no_peers => '没有节点响应此种子';

  @override
  String get scrub_pictures => '拖动进度时显示画面';

  @override
  String get scrub_pictures_info => '拖动进度条时显示该处的画面；在线视频会多加载一点数据';

  @override
  String get skip_stream_ads => '跳过视频流中的广告';

  @override
  String get skip_stream_ads_info => '播放和下载时去掉插入视频中的广告';

  @override
  String subtitle_key_refused(String source) {
    return '$source：密钥被拒绝';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source：已达上限';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source：没有响应';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source：无法连接';
  }

  @override
  String subtitle_refused(String source) {
    return '$source：请求被拒绝';
  }

  @override
  String get subtitle_broken => '无法打开';

  @override
  String get subtitle_fragment => '只有几行';

  @override
  String get subtitle_other_language => '语言不符';

  @override
  String subtitle_loaded(String source) {
    return '已加载字幕：$source';
  }

  @override
  String get cast => '投屏到电视';

  @override
  String get cast_searching => '正在查找电视…';

  @override
  String get cast_none_found =>
      '未找到 Chromecast 或 Google TV。电视需要连接到同一个 Wi-Fi 网络。';

  @override
  String get cast_local_network => '还需要在“设置”中为 Tabiyomi 打开“本地网络”。';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => '选择 Apple TV 或 AirPlay 电视';

  @override
  String cast_airplay_play(String device) {
    return '在 $device 上播放视频';
  }

  @override
  String cast_connecting(String device) {
    return '正在连接 $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return '正在重新连接 $device…';
  }

  @override
  String cast_loading(String device) {
    return '正在 $device 上加载…';
  }

  @override
  String cast_playing_on(String device) {
    return '正在 $device 上播放';
  }

  @override
  String get cast_stop => '停止投屏';

  @override
  String get cast_volume => '电视音量';

  @override
  String get cast_torrent => '种子视频无法在电视上播放。';

  @override
  String get cast_separate_audio => '当前音轨是单独的文件，电视无法同时播放。请改选视频自带的音轨后再投屏。';

  @override
  String cast_format(String device, String format) {
    return '$device 无法播放 $format 视频。';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device 无法播放 $format 音频。';
  }

  @override
  String cast_unreachable(String device) {
    return '无法连接到 $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device 无法播放此视频';
  }

  @override
  String cast_lost(String device) {
    return '与 $device 的连接已断开，电视可能仍在播放。';
  }

  @override
  String cast_ended(String device) {
    return '已结束投屏到 $device';
  }

  @override
  String cast_sound_only(String device) {
    return '$device 只能播放声音';
  }

  @override
  String get cast_no_network => '请先连接 Wi-Fi 网络再投屏';

  @override
  String get backup_copy_to_sync => '将自动备份复制到同步电脑';

  @override
  String get backup_copy_never => '尚未复制任何备份';

  @override
  String backup_copy_last(String when, String size) {
    return '上次复制：$when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return '上一个备份超出了同步电脑的大小限制（上限 $size）';
  }

  @override
  String get backup_copy_update_host => '请更新同步电脑上的软件，才能在那里保存备份';

  @override
  String get backup_copy_needs_auto => '自动备份已关闭';

  @override
  String get settings_needs_sync_computer => '与同步电脑配对后显示';

  @override
  String get settings_needs_paired => '设备配对后显示';

  @override
  String get sync_backups_title => '同步电脑上的备份';

  @override
  String get sync_backups_loading => '正在查找备份…';

  @override
  String get sync_backups_none => '那里还没有备份';

  @override
  String get sync_backups_unreachable => '无法连接同步电脑';

  @override
  String sync_backups_this_device(String name) {
    return '$name（本设备）';
  }

  @override
  String get sync_backups_downloading => '正在下载备份';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done / $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return '无法下载备份：$error';
  }

  @override
  String get sync_backups_gone => '该备份已不在同步电脑上';

  @override
  String get device_sync_backups_section => '保存在此的备份';

  @override
  String get device_sync_backups_info => '已配对的设备会将最新的自动备份复制到这里。每台设备保留最近五个。';

  @override
  String get device_sync_backup_delete_title => '要删除此备份吗？';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': '电脑',
      'other': '设备',
    });
    return '将从此$_temp0中移除 $name 的备份副本（$when）。';
  }

  @override
  String get notify_new_chapters => '新章节通知';

  @override
  String notify_new_chapters_subtitle(String system) {
    return '在 $system 允许时每天检查几次，有新章节或新剧集时发送一条静默通知。';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Tabiyomi 的通知已关闭。请在 $system 设置的 Tabiyomi 中允许通知。';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'iOS 设置中的“后台 App 刷新”已关闭，应用关闭时不会检查新章节。';

  @override
  String get notify_new_chapters_restricted =>
      'Android 限制了 Tabiyomi 的电池使用，应用关闭时不会检查新章节。';

  @override
  String get open_settings => '打开设置';

  @override
  String get turn_on => '开启';

  @override
  String get not_now => '以后再说';

  @override
  String get new_chapters_title => '新章节';

  @override
  String get new_episodes_title => '新剧集';

  @override
  String get new_chapters_and_episodes_title => '新章节与新剧集';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部作品有更新',
      one: '1 部作品有更新',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => '关闭此作品的通知';

  @override
  String get unmute_title_notifications => '开启此作品的通知';

  @override
  String tv_hidden_categories(String all) {
    return '所有作品都在隐藏的分类里。\n在“$all”上长按确认键可取消隐藏。';
  }

  @override
  String get tv_no_match => '没有匹配的动画';

  @override
  String tv_no_match_in(String category) {
    return '“$category”中没有匹配的动画';
  }

  @override
  String get tv_filters_match_none => '没有动画符合当前筛选条件。\n请用搜索旁的按钮修改。';

  @override
  String get recently_added => '最近添加';

  @override
  String get tv_category_empty => '此分类还没有动画。\n可在作品详情页把作品加进来。';

  @override
  String tv_resume_at(String time) {
    return '看到 $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count 个新';
  }

  @override
  String get decoder_auto_hardware => '自动（硬件）';

  @override
  String get decoder_software => '软件（不使用硬件）';

  @override
  String source_has_episode(String number) {
    return '有第 $number 集';
  }

  @override
  String get source_not_there => '没有';

  @override
  String get source_no_answer => '没有回应';

  @override
  String get source_playing_now => '正在播放';

  @override
  String back_to_source(String source) {
    return '返回 $source';
  }

  @override
  String get no_other_source_installed => '没有安装其他来源';

  @override
  String get auto_server => '自动换服务器';

  @override
  String get auto_server_info => '播放失败或 20 秒没有画面时';

  @override
  String player_trying_server(String server) {
    return '正在尝试 $server';
  }

  @override
  String get stream_stats => '视频流信息';

  @override
  String get stream_stats_info => '在视频上显示尺寸、编码、速度和丢帧';

  @override
  String stats_ahead(int seconds) {
    return '已缓冲 $seconds 秒';
  }

  @override
  String stats_dropped(int count) {
    return '丢帧 $count';
  }

  @override
  String get mobile_data_quality => '移动数据下的最高画质';

  @override
  String get mobile_data_as_given => '按来源提供';

  @override
  String get frame_back => '上一帧';

  @override
  String get frame_forward => '下一帧';

  @override
  String get skip_mark_start => '从这里开始';

  @override
  String get skip_mark_end => '到这里结束';

  @override
  String skip_mark_at(String time) {
    return '画面位于 $time';
  }

  @override
  String get skip_left_after => '片尾之后剩余的视频';

  @override
  String get frame => '帧';

  @override
  String get unread_only => '仅未读';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从更新中移除 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => '尚未检查';

  @override
  String get checked_just_now => '刚刚检查过';

  @override
  String checked_when(String when) {
    return '$when检查';
  }

  @override
  String get checked_yesterday => '昨天检查';

  @override
  String n_failed(int count) {
    return '$count 个失败';
  }

  @override
  String get check_now => '立即检查';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': '新剧集',
      'other': '新章节',
    });
    return '有$_temp0时通知我';
  }

  @override
  String get install_the_source => '安装该来源';

  @override
  String get change_source => '更换来源';

  @override
  String get source_not_installed => '来源未安装';

  @override
  String get show_original => '显示原文';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown/$count';
  }

  @override
  String get description_not_loaded => '简介加载失败';

  @override
  String retry_n_sources(int count) {
    return '重试 $count 个来源';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source 未安装';
  }

  @override
  String get no_downloads_hint => '下载到本地离线阅读或观看的内容会显示在这里。';

  @override
  String get delete_watched_downloads => '删除已看内容';

  @override
  String get delete_read_only_downloads => '删除已读内容';

  @override
  String done_of_total(String done, String total) {
    return '$done / $total';
  }

  @override
  String per_second(String size) {
    return '$size/秒';
  }

  @override
  String get not_set_up => '未设置';

  @override
  String get not_synced_yet => '尚未同步';

  @override
  String synced_with(String time, String host) {
    return '$time 与 $host';
  }

  @override
  String n_left(int count) {
    return '剩余 $count';
  }

  @override
  String n_today(int count) {
    return '今天 $count';
  }

  @override
  String get titles_tile => '作品';

  @override
  String get remove_from_continue => '从“继续”中移除';

  @override
  String get removed_from_continue => '已从“继续”中移除';

  @override
  String get title_page => '作品页面';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '移除 $count 部作品',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return '搜索所有$kind来源';
  }

  @override
  String get search_extensions => '搜索扩展';

  @override
  String get reset_filters => '重置筛选';

  @override
  String pages_left_short(int count) {
    return '剩 $count 页';
  }

  @override
  String get book_bilingual => '双语';

  @override
  String get speech_rules_none => '还没有规则';

  @override
  String get not_on_this_device => '不在此设备上';

  @override
  String folder_not_set_up_advice(String folder) {
    return '这里没有设置文件夹“$folder”。添加它所在的文件夹即可打开。';
  }

  @override
  String get cannot_open_title => '无法打开';

  @override
  String get book_cannot_open_title => '无法打开这本书';

  @override
  String get book_tab_look => '外观';

  @override
  String get book_tab_words => '词语';

  @override
  String get book_by_day => '白天';

  @override
  String get book_at_night => '夜间';

  @override
  String get book_all_books => '所有书';

  @override
  String get book_this_book => '这本书';

  @override
  String get book_own_look => '这本书有自己的外观';

  @override
  String get book_use_all_books => '使用所有书的外观';

  @override
  String get book_font_add => '添加字体';

  @override
  String get book_font_not_one => '该文件不是字体';

  @override
  String get book_font_remove_msg => '要从应用中移除此字体吗？原文件会保留。';

  @override
  String get book_is_finished => '已读完';

  @override
  String get books_finished => '读完的书';

  @override
  String get book_mark_finished => '标记为已读完';

  @override
  String get book_mark_not_finished => '标记为未读完';

  @override
  String get book_marked_finished => '已标记为读完';

  @override
  String get book_marked_not_finished => '已标记为未读完';

  @override
  String get book_search_again => '重新搜索';

  @override
  String book_search_not_downloaded(int count) {
    return '$count 章未下载';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 章没有加载',
    );
    return '$_temp0';
  }

  @override
  String get books_too => '同时同步书籍';

  @override
  String get books_wifi_only => '仅在 Wi-Fi 下传书';

  @override
  String get books_too_summary => '本地书籍的文件（EPUB 和文本）';

  @override
  String books_in_storage(int count, String size) {
    return '$count 个文件 · $size；其他设备打开时才下载';
  }

  @override
  String get books_title => '存储中的书籍';

  @override
  String get books_none => '存储中还没有书籍';

  @override
  String books_fetch_all(int count) {
    return '全部下载（$count）';
  }

  @override
  String get books_fetch => '下载';

  @override
  String books_fetching(int done, int total) {
    return '正在下载 $done/$total';
  }

  @override
  String get books_remove => '从存储中移除';

  @override
  String get books_remove_message => '它会从你的存储中移除。设备上的文件保留。';

  @override
  String get books_keep_title => '存储中也有一份';

  @override
  String books_keep_message(String name) {
    return '“$name”仍在你的存储中。也要从那里移除吗？';
  }

  @override
  String get books_keep => '保留';

  @override
  String get books_not_in_library => '不在书架中';

  @override
  String get book_in_storage_badge => '在你的存储中';

  @override
  String get book_in_storage => '此设备上没有。打开时会从你的存储下载。';

  @override
  String get drive_summary => '使用 Google 登录';

  @override
  String get drive_sign_in_again => '重新登录';

  @override
  String get drive_signed_out => 'Google 不再接受此次登录。请重新登录。';

  @override
  String get drive_busy => 'Google 要求放慢请求。请稍后再试。';

  @override
  String get drive_not_signed_in => '登录未完成';

  @override
  String get drive_waiting => '请在浏览器中完成登录后返回。';

  @override
  String get drive_done_page => '已登录。可以关闭此页面。';

  @override
  String place_on_device(String place, String device) {
    return '你的$device上读到$place';
  }

  @override
  String place_on_other(String place) {
    return '另一台设备上读到$place';
  }

  @override
  String get place_go => '跳转过去';

  @override
  String place_back(String place) {
    return '返回$place';
  }

  @override
  String books_count(int count, String size) {
    return '$count 个文件 · $size';
  }

  @override
  String get book_dictionary_ja => '日文词典';

  @override
  String get dictionary_other_languages => '其他';

  @override
  String dictionary_own_about(String size) {
    return '自己添加 · 离线 · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return '自己添加 · 词频 · $size';
  }

  @override
  String get dictionary_add => '添加词典';

  @override
  String get dictionary_add_about => 'Yomitan 文件（.zip）';

  @override
  String dictionary_adding(int percent) {
    return '正在添加… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '已添加 $name';
  }

  @override
  String dictionary_removed(String name) {
    return '已移除 $name';
  }

  @override
  String get dictionary_not_zip => '这不是 .zip 文件。';

  @override
  String get dictionary_no_index => '不是 Yomitan 词典：缺少 index.json。';

  @override
  String get dictionary_format => '不支持这种 Yomitan 格式。';

  @override
  String get dictionary_empty => '这部词典没有词条或词频。';

  @override
  String get dictionary_broken => '文件已损坏。';

  @override
  String get dictionary_not_added => '无法添加词典。';

  @override
  String get dictionary_anki_deck => 'Anki 牌组';

  @override
  String get dictionary_ranks => '词的常用程度';

  @override
  String lookup_top_words(String count) {
    return '前 $count';
  }

  @override
  String get dictionary_look_up => '查一个词';

  @override
  String get dictionary_recent => '最近查过';

  @override
  String get dictionary_recent_none => '查过的词会显示在这里';

  @override
  String get dictionary_cleared => '列表已清空';

  @override
  String get download_limits => '限制';

  @override
  String get download_room => '下载可用空间';

  @override
  String get download_room_desc => '提前下载和自动下载到此为止';

  @override
  String get download_hours_only => '仅在指定时段';

  @override
  String get download_hours_only_desc => '自动加入队列的会等到该时段；手动开始的立即下载';

  @override
  String get download_hours_from => '开始时间';

  @override
  String get download_hours_to => '结束时间';

  @override
  String get waiting_for_room => '等待空间';

  @override
  String waiting_until(String time) {
    return '等到 $time';
  }

  @override
  String get download_room_full => '下载已达上限';

  @override
  String download_room_full_ask(String size) {
    return '已占用 $size 或更多。仍要下载吗？';
  }

  @override
  String download_room_reached(String size, int count) {
    return '下载已达 $size。$count 项等待空间。';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return '自动加入的下载在 $from 至 $to 进行。$count 项等待中。';
  }

  @override
  String get download_room_raise => '提高上限';

  @override
  String get download_now => '立即下载';

  @override
  String get tracker_volumes => '卷数';

  @override
  String get bangumi_token => '访问令牌';

  @override
  String get bangumi_token_how => '在 Bangumi 页面生成访问令牌，复制后粘贴到这里。令牌最长一年有效。';

  @override
  String get bangumi_token_open => '打开 Bangumi 令牌页面';

  @override
  String get bangumi_token_refused => 'Bangumi 未接受此令牌';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bangumi 令牌将在 $days 天后到期',
      zero: 'Bangumi 令牌今天到期',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => '新令牌';

  @override
  String tracker_dropped_at(int number) {
    return '弃于 $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return '已记到第 $number 集';
  }

  @override
  String tracker_counted_chapter(int number) {
    return '已记到第 $number 章';
  }

  @override
  String get tracker_nothing_to_count => '已记到最后';

  @override
  String get danmaku_find => '查找弹幕';

  @override
  String get danmaku_other_sites => '其他网站';

  @override
  String danmaku_comments_count(String count) {
    return '$count 条弹幕';
  }

  @override
  String get danmaku_from_source => '来源自带';

  @override
  String get danmaku_from_other_sites => '来自其他网站的弹幕';

  @override
  String get danmaku_searching => '正在搜索';

  @override
  String get danmaku_not_there => '没有找到';

  @override
  String get danmaku_choose => '选择';

  @override
  String get danmaku_use_it => '使用';

  @override
  String danmaku_no_answer(String site) {
    return '$site 没有回应';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return '它长 $theirs，本视频长 $ours';
  }

  @override
  String get danmaku_unsure_season => '不确定：可能是另一季';

  @override
  String danmaku_unsure_name(String name) {
    return '不确定：找到的是《$name》';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '有《$show》，但没有这一集';
  }

  @override
  String danmaku_video_length(String length) {
    return '本视频长 $length';
  }

  @override
  String get danmaku_choose_show => '选择节目';

  @override
  String get danmaku_choose_episode => '选择集数';

  @override
  String get danmaku_choice_stays => '你的选择会用于整部剧，之后的集数会自动跟上。';

  @override
  String get danmaku_search_again => '重新自动搜索';

  @override
  String next_in(int seconds) {
    return '$seconds 秒后播放下一个';
  }
}
