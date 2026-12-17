// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get library => '图书馆';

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
  String get open_random_entry => '随机打开条目';

  @override
  String get import => '导入';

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
  String get bookmarked => '已书签';

  @override
  String get sort => '排序';

  @override
  String get alphabetically => '按字母顺序';

  @override
  String get last_read => '最后阅读';

  @override
  String get last_watched => '上次观看';

  @override
  String get last_update_check => '最后更新检查';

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
      other: '你正在从你的库中删除此$mediaType的全部$count$entryTypePlural。',
      one: '你正在从你的库中删除此$mediaType的唯一$entryType。',
    );
    return '$_temp0\n这也会将整个$mediaType从你的库中移除。\n\n注意：文件本身不会被删除。';
  }

  @override
  String get chapter => '章节';

  @override
  String get episode => '剧集';

  @override
  String get unread_count => '未读计数';

  @override
  String get unwatched_count => '未观看计数';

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
  String get downloaded_episodes => '下载的剧集';

  @override
  String get language => '语言';

  @override
  String get local_source => '本地来源';

  @override
  String get tabs => '标签';

  @override
  String get show_category_tabs => '显示类别标签';

  @override
  String get show_numbers_of_items => '显示项目数';

  @override
  String get other => '其他';

  @override
  String get show_continue_reading_buttons => '显示继续阅读按钮';

  @override
  String get show_continue_watching_buttons => '显示继续观看按钮';

  @override
  String get empty_library => '空图书馆';

  @override
  String get search => '搜索';

  @override
  String get no_recent_updates => '无最近更新';

  @override
  String get remove_everything => '删除所有';

  @override
  String get read_again => '重新阅读';

  @override
  String get watch_again => '重新观看';

  @override
  String remove_history_msg(String tab) {
    return '清除「$tab」标签页的历史记录？其他标签页不受影响。';
  }

  @override
  String remove_updates_msg(String tab) {
    return '清除「$tab」标签页的更新？其他标签页不受影响。';
  }

  @override
  String get ok => '好';

  @override
  String get cancel => '取消';

  @override
  String get remove => '移除';

  @override
  String get last_used => '最后使用';

  @override
  String get pinned => '已固定';

  @override
  String get sources => '来源';

  @override
  String get install => '安装';

  @override
  String get update => '更新';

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
  String get migrate => '迁移';

  @override
  String get mass_migration_title => '批量迁移';

  @override
  String get mass_migration_leave_title => '停止迁移？';

  @override
  String get mass_migration_leave_msg => '已迁移的作品保持不变，其余的不会迁移。';

  @override
  String get mass_migration_preview_items => '预览项目';

  @override
  String get mass_migration_destination_source => '目标源';

  @override
  String get mass_migration_no_library_items => '没有可供批量迁移的图库项目。';

  @override
  String get mass_migration_no_destination_sources => '没有可用的已安装目标源。';

  @override
  String get mass_migration_installed => '已安装';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个项目',
      one: '1个项目',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => '选择目标源';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '正在 $source · $language 中寻找匹配项';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return '正在处理第 $current / $total 个项目';
  }

  @override
  String get mass_migration_waiting_next_item => '等待2秒后处理下一个项目...';

  @override
  String get mass_migration_waiting_next_migration => '等待2秒后处理下一项迁移...';

  @override
  String mass_migration_matched_so_far(int count) {
    return '目前已匹配: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return '未匹配: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '复检 $source 的匹配项';
  }

  @override
  String mass_migration_found_matches(int count) {
    return '找到匹配项: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return '未找到匹配: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return '选定迁移: $count';
  }

  @override
  String get mass_migration_finish_review => '结束复检';

  @override
  String mass_migration_migrate_selected(int count) {
    return '迁移选定项目 ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '正在将选定项目迁移至 $source';
  }

  @override
  String get mass_migration_no_items_selected => '未选定任何迁移项目。';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return '正在迁移第 $current / $total 个项目';
  }

  @override
  String get mass_migration_complete => '批量迁移完成';

  @override
  String get mass_migration_complete_success_message => '所有选定项目均已处理成功。';

  @override
  String get mass_migration_complete_partial_message => '迁移结束，但部分项目仍需手动处理。';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => '已处理';

  @override
  String get mass_migration_matched => '已匹配';

  @override
  String get mass_migration_migrated => '已迁移';

  @override
  String get mass_migration_skipped => '已跳过';

  @override
  String get mass_migration_failed => '失败';

  @override
  String get mass_migration_failed_items => '失败项目';

  @override
  String get mass_migration_exit => '退出批量迁移';

  @override
  String get mass_migration_no_destination_match => '未找到目标匹配项';

  @override
  String get mass_migration_no_destination_chapters => '目标源没有列出任何章节，无法迁移此作品。';

  @override
  String mass_migration_query(Object query) {
    return '查询条件: $query';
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
  String get mass_migration_source_chapters => '原章节';

  @override
  String get mass_migration_destination_chapters => '目标章节';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个章节',
      one: '1个章节',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个原章节',
      one: '1个原章节',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个目标章节',
      one: '1个目标章节',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => '未找到章节。';

  @override
  String mass_migration_and_more_chapters(int count) {
    return '以及更多 $count 个...';
  }

  @override
  String get mass_migration_unknown_title => '未知标题';

  @override
  String get mass_migration_unknown_match => '未知匹配';

  @override
  String get mass_migration_unknown_source => '未知源';

  @override
  String get mass_migration_unknown_chapter => '未知章节';

  @override
  String get migrate_confirm => '迁移到另一个来源';

  @override
  String get clean_database => '清理数据库';

  @override
  String cleaned_database(num x) {
    return '数据库已清理！已移除 $x 条目';
  }

  @override
  String get clean_database_desc => '这将移除所有未添加到图书馆的项目！';

  @override
  String get incognito_mode => '隐身模式';

  @override
  String get incognito_mode_description => '暂停阅读历史';

  @override
  String get downloaded_only => '仅已下载';

  @override
  String get downloaded_only_description => '仅显示库中已下载的条目';

  @override
  String get download_queue => '下载队列';

  @override
  String get categories => '类别';

  @override
  String get statistics => '统计';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get open_source_licenses => '开源许可证';

  @override
  String get open_source_licenses_subtitle => 'Mangayomi 所使用的软件包及其许可证';

  @override
  String get open_source_licenses_empty => '没有可用的许可证信息。';

  @override
  String get help => '帮助';

  @override
  String get no_downloads => '无下载';

  @override
  String get edit_categories => '编辑类别';

  @override
  String get add => '添加';

  @override
  String get add_category => '添加类别';

  @override
  String get name => '名称';

  @override
  String label_value(Object label, Object value) {
    return '$label：$value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => '此名称的类别已存在！';

  @override
  String get delete_category => '删除类别';

  @override
  String delete_category_msg(Object name) {
    return '你希望删除类别 $name 吗？';
  }

  @override
  String get rename_category => '重命名类别';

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
  String get dark_mode => '暗模式';

  @override
  String get follow_system_theme => '跟随系统主题';

  @override
  String get on => '开';

  @override
  String get off => '关';

  @override
  String get pure_black_dark_mode => '纯黑暗模式';

  @override
  String get tint_surfaces_with_palette => '用调色板为界面着色';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      '像以前一样，用所选调色板为背景、卡片和栏着色。关闭时它们保持中性色，调色板只用于强调色。';

  @override
  String get timestamp => '时间戳';

  @override
  String get relative_timestamp => '相对时间戳';

  @override
  String get relative_timestamp_short => '短（今天，昨天）';

  @override
  String get relative_timestamp_long => '长（短+，n天前）';

  @override
  String get date_format => '日期格式';

  @override
  String get reader => '阅读器';

  @override
  String get refresh => '刷新';

  @override
  String get reader_subtitle => '阅读模式，显示，导航';

  @override
  String get default_reading_mode => '默认阅读模式';

  @override
  String get reading_mode_vertical => '垂直';

  @override
  String get reading_mode_left_to_right => '从左到右';

  @override
  String get reading_mode_right_to_left => '从右到左';

  @override
  String get reading_mode_vertical_continuous => '垂直连续';

  @override
  String get reading_mode_webtoon => '网络漫画';

  @override
  String get double_tap_animation_speed => '双击动画速度';

  @override
  String get normal => '正常';

  @override
  String get fast => '快';

  @override
  String get no_animation => '无动画';

  @override
  String get animate_page_transitions => '动画页面过渡';

  @override
  String get crop_borders => '裁剪边框';

  @override
  String get downloads => '下载';

  @override
  String get download_location => '下载位置';

  @override
  String get custom_location => '自定义位置';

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
  String get download_new_chapters_subtitle => '图书馆更新后，将库中作品的新未读章节加入下载队列。';

  @override
  String get download_new_chapters_included => '仅限这些类别';

  @override
  String get download_new_chapters_excluded => '这些类别除外';

  @override
  String get download_new_chapters_all_categories => '所有类别';

  @override
  String get download_ahead => '阅读时提前下载';

  @override
  String get download_ahead_subtitle => '阅读库中作品的已下载章节时，下载接下来的未读章节。';

  @override
  String download_ahead_count(int n) {
    return '接下来的 $n 个章节';
  }

  @override
  String get download_ahead_watching => '观看时提前下载';

  @override
  String get download_ahead_watching_subtitle => '观看库中作品的已下载剧集时，下载接下来的未看剧集。';

  @override
  String download_ahead_episodes(int n) {
    return '接下来的 $n 集';
  }

  @override
  String get concurrent_downloads => '并发下载';

  @override
  String get only_include_pinned_sources => '仅包括固定来源';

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
  String get release_notes => '发行说明';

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
  String get add_to_library => '添加到图书馆';

  @override
  String get remove_from_library_msg => '从图书馆移除？已读记录和下载会保留。';

  @override
  String get completed => '已完成';

  @override
  String get ongoing => '进行中';

  @override
  String get on_hiatus => '暂停';

  @override
  String get canceled => '已取消';

  @override
  String get publishing_finished => '发布完成';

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
  String get set_categories => '设置类别';

  @override
  String get edit => '编辑';

  @override
  String get in_library => '在图书馆';

  @override
  String get filter_scanlator_groups => '筛选扫描翻译组';

  @override
  String get reset => '重置';

  @override
  String get by_chapter_number => '按章节号';

  @override
  String get by_episode_number => '按集数';

  @override
  String get by_upload_date => '按上传日期';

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
  String get source_icon_url => '图源图标 URL';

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
  String get source_created_successfully => '图源创建成功';

  @override
  String get source_updated_successfully => '来源更新成功';

  @override
  String get source_already_exists => '图源已存在';

  @override
  String get error_when_creating_source => '创建图源时出错';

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
  String get popular => '流行';

  @override
  String get open_in_browser => '在浏览器中打开';

  @override
  String get clear_cookie => '清除Cookie';

  @override
  String get show_page_number => '显示页码';

  @override
  String get from_library => '来自图书馆';

  @override
  String get downloaded_chapter => '已下载章节';

  @override
  String page(Object page) {
    return '页面 $page';
  }

  @override
  String get global_search => '全球搜索';

  @override
  String get color_blend_level => '颜色混合级别';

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
    return '备份已恢复，但未能发送到同步服务器（$reason）。在下次同步成功前，服务器保留旧数据。';
  }

  @override
  String get sync_sign_in_failed => '无法登录';

  @override
  String sync_sign_in_failed_reason(String reason) {
    return '无法登录：$reason';
  }

  @override
  String get add_chapters => '添加章节';

  @override
  String get delete_chapters => '删除章节？';

  @override
  String get local_chapters_files_stay => '文件本身不会被删除，重新扫描后可能会再次出现。';

  @override
  String get default0 => '默认';

  @override
  String get total_chapters => '总章节数';

  @override
  String get total_episodes => '总集数';

  @override
  String get import_local_file => '导入本地文件';

  @override
  String get import_files => '文件';

  @override
  String get split_epub_chapters => '分章节导入';

  @override
  String get split_epub_chapters_description => '将每个EPUB章节作为单独条目导入';

  @override
  String get dont_split_epub_chapters => '不拆分';

  @override
  String get nothing_read_recently => '最近未阅读';

  @override
  String get nothing_watched_recently => '最近未观看';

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
  String get reading => '阅读';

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
  String get sync_logged => '已登录';

  @override
  String get syncing_subtitle => '通过自托管的服务器在多个设备上同步你的进度。';

  @override
  String get last_sync => '上次同步';

  @override
  String get sync_login_browser => '使用浏览器登录';

  @override
  String get sync_server => '同步服务器地址';

  @override
  String get sync_starting => '开始同步...';

  @override
  String get sync_finished => '同步完成';

  @override
  String get sync_failed => '同步失败';

  @override
  String get sync_restore_in_progress => '已跳过同步 — 正在恢复中';

  @override
  String sync_progress_percent(Object percent) {
    return '正在同步… $percent%';
  }

  @override
  String get sync_progress_indeterminate => '正在同步…';

  @override
  String get sync_button_sync => '同步进度';

  @override
  String get sync_button_upload => '仅上传';

  @override
  String get sync_button_upload_info => '本设备的数据会覆盖服务器上同样存在的数据。服务器上的任何内容都不会被删除。';

  @override
  String get sync_button_download => '仅下载';

  @override
  String get sync_button_download_info => '从服务器拉取全部数据。本设备上的任何内容都不会被删除。';

  @override
  String get sync_status_not_configured => '未连接';

  @override
  String get sync_status_checking => '正在检查连接...';

  @override
  String get sync_status_connected => '已连接';

  @override
  String get sync_status_unauthorized => '会话已过期，请重新登录';

  @override
  String get sync_status_unreachable => '无法连接到服务器';

  @override
  String get sync_section_general => '通用';

  @override
  String get sync_on => '启用同步';

  @override
  String get sync_auto => '自动同步';

  @override
  String get sync_auto_warning => '自动同步目前是实验性功能！';

  @override
  String get sync_auto_off => '关闭';

  @override
  String get sync_auto_5_minutes => '每5分钟';

  @override
  String get sync_auto_10_minutes => '每10分钟';

  @override
  String get sync_auto_30_minutes => '每30分钟';

  @override
  String get sync_auto_1_hour => '每1小时';

  @override
  String get sync_auto_3_hours => '每3小时';

  @override
  String get sync_auto_6_hours => '每6小时';

  @override
  String get sync_auto_12_hours => '每12小时';

  @override
  String get dialog_confirm => '确认';

  @override
  String get description => '描述';

  @override
  String get reorder_navigation => '自定义导航';

  @override
  String get reorder_navigation_description => '根据需要重新排序和切换每个导航。';

  @override
  String get floating_navigation_bar => '悬浮导航栏';

  @override
  String get floating_navigation_bar_description => '使用悬浮胶囊代替固定的导航栏。';

  @override
  String get show_updates_badge => '在“更新”图标上显示角标';

  @override
  String get show_updates_badge_description => '统计自上次打开“更新”以来发现的章节数。';

  @override
  String get full_screen_player => '使用全屏';

  @override
  String get full_screen_player_info => '播放视频时自动使用全屏。';

  @override
  String episode_progress(Object n) {
    return '进度：$n';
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
  String get library_no_category_exist => '你还没有任何类别';

  @override
  String get watching => '观看中';

  @override
  String get plan_to_watch => '计划观看';

  @override
  String get re_watching => '重看';

  @override
  String get episodes => '集';

  @override
  String get download => '下载';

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
  String get show_nav_double_tap_tooltip_subtitle =>
      '在漫画/动画/小说导航栏上显示提示，说明双击可打开全局搜索。';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" 已通过 $source 添加到您的图书馆中。';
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
  String get scale_type_stretch => '拉伸';

  @override
  String get scale_type_fit_width => '适合宽度';

  @override
  String get scale_type_fit_height => '适合高度';

  @override
  String get scale_type_original_size => '原始大小';

  @override
  String get scale_type_smart_fit => '智能适配';

  @override
  String get page_preload_amount => '页面预加载量';

  @override
  String get page_preload_amount_subtitle =>
      '阅读时预加载的页面数量。更高的值将导致更顺畅的阅读体验，但会增加缓存和网络使用。';

  @override
  String get image_loading_error => '无法加载此图片';

  @override
  String get add_episodes => '添加集数';

  @override
  String get video_quality => '质量';

  @override
  String get video_subtitle => '字幕';

  @override
  String get check_for_extension_updates => '检查扩展更新';

  @override
  String get auto_extensions_updates => '自动扩展更新';

  @override
  String get auto_extensions_updates_subtitle => '当有新版本可用时，将自动更新扩展。';

  @override
  String get check_for_app_updates => '启动时检查应用更新';

  @override
  String get reading_mode => '阅读模式';

  @override
  String get custom_filter => '自定义筛选';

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
  String get cancel_all_for_this_series => '为此系列取消所有';

  @override
  String get move_to_top => '移到顶部';

  @override
  String get move_series_to_top => '将系列移到顶部';

  @override
  String get move_to_bottom => '移到底部';

  @override
  String get move_series_to_bottom => '将系列移到底部';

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
    return '从 $tracker 注销？';
  }

  @override
  String get log_out => '注销';

  @override
  String get update_pending => '更新待定';

  @override
  String get update_all => '更新全部';

  @override
  String get backup_and_restore => '备份和恢复';

  @override
  String get create_backup => '创建备份';

  @override
  String get restore_backup => '恢复备份';

  @override
  String get encrypt_backups => '加密备份';

  @override
  String get encrypt_backups_info => '使用 AES 加密和密码保护备份文件';

  @override
  String get no_secure_storage => '未找到安全存储';

  @override
  String get no_keyring_warning => '当前系统没有密钥环服务，无法安全存储密码。\n\n是否以明文形式存储在本地数据库中？';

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
  String get library_entries => '图书馆条目';

  @override
  String get chapters_and_episode => '章节和集数';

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
  String get restore_backup_warning_title => '恢复备份将覆盖所有现有数据。\n\n继续恢复？';

  @override
  String get restore_sync_question_title => '是否同步此次恢复？';

  @override
  String get restore_sync_question_message_replace =>
      '此设备已连接到同步服务器。是否立即将恢复的资料库上传？这会覆盖其他设备上的数据。选择否则不会上传。';

  @override
  String get restore_sync_question_message_merge =>
      '此设备已连接到同步服务器。是否立即同步此次恢复所做的更改？服务器和其他设备上更新的数据会保留。选择否则会在下次同步时上传。';

  @override
  String get restore_sync_question_skip => '暂不';

  @override
  String get restore_sync_question_confirm => '是，进行同步';

  @override
  String get restore_sync_disabled_question_title => '同步当前已禁用';

  @override
  String get restore_sync_disabled_question_message =>
      '同步已关闭。是否重新开启并将恢复的数据上传到服务器？';

  @override
  String get restore_sync_question_reenable => '是，重新开启并同步';

  @override
  String get restore_sync_question_keep_disabled => '保持禁用';

  @override
  String get restore_sync_uploading => '正在同步恢复的数据到服务器…';

  @override
  String get restore_sync_upload_success => '恢复的数据已同步到服务器';

  @override
  String get services => '服务';

  @override
  String get tracking_warning_info => '单向同步以更新跟踪服务中的章节进度。从它们的跟踪按钮为个别条目设置跟踪。';

  @override
  String get use_page_tap_zones => '使用页面点击区域';

  @override
  String get manage_trackers => '管理跟踪器';

  @override
  String get restore => '恢复';

  @override
  String get backups => '备份';

  @override
  String get by_scanlator => '按翻译者';

  @override
  String get by_name => '按名称';

  @override
  String get installed => '已安装';

  @override
  String get auto_scroll => '自动滚动';

  @override
  String get auto_scroll_continuous_only => '仅在连续阅读模式下可用';

  @override
  String get chapter_load_offline_hint => '无法连接到来源。已下载的章节可离线阅读。';

  @override
  String get video_audio => '音频';

  @override
  String get video_audio_info => '首选语言、音调校正、音频通道';

  @override
  String get player => '播放器';

  @override
  String get markEpisodeAsSeenSetting => '标记剧集为已看的时间点';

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
      '每个章节号只阅读一份；如有多个版本，优先选择同一译者的版本。';

  @override
  String get default_skip_intro_length => '默认跳过介绍长度';

  @override
  String get default_playback_speed_length => '默认播放速度';

  @override
  String get updateProgressAfterReading => '阅读后更新进度';

  @override
  String get no_sources_installed => '未安装任何来源！';

  @override
  String get show_extensions => '显示扩展';

  @override
  String get default_skip_forward_skip_length => '双击跳过时长';

  @override
  String get enable_auto_skip => '自动跳过';

  @override
  String get aniskip_button_timeout => '按钮超时';

  @override
  String get skip_opening => '跳过片头';

  @override
  String get skip_ending => '跳过片尾';

  @override
  String get skip_recap => '跳过前情提要';

  @override
  String get openings_endings => '片头与片尾';

  @override
  String get enable_auto_skip_info => '关闭时改为显示“跳过”按钮。';

  @override
  String get aniskip_info =>
      'AniSkip 有许多动画由观众标记的时间，按作品标题查找。没有时使用该作品自己的时间，可在观看时于播放器设置中设定。';

  @override
  String get aniskip_about => '由观众标记的时间，涵盖许多动画。';

  @override
  String get aniskip_searching => '正在查找本集…';

  @override
  String get aniskip_no_times => '没有本集的时间';

  @override
  String get aniskip_no_show => '未找到作品';

  @override
  String get aniskip_failed => '无法连接 AniSkip';

  @override
  String get aniskip_show => '作品';

  @override
  String get own_skip_times => '本作品自己的时间';

  @override
  String get own_skip_times_info => '在 AniSkip 没有时间时使用。';

  @override
  String get skip_part_opening => '片头';

  @override
  String get skip_part_ending => '片尾';

  @override
  String get skip_part_recap => '前情提要';

  @override
  String get skip_starts_at => '开始时间';

  @override
  String skip_starts_here(String time) {
    return '从这里开始（$time）';
  }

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
      '在 Wayland 下打开时不应用：将窗口切换为全屏可能导致应用卡死（Flutter 的问题）。';

  @override
  String get update_library => '更新库';

  @override
  String get update_category => '更新此分类';

  @override
  String updating_library(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed 部失败',
      zero: '',
    );
    return '正在更新 $cur / $max$_temp0';
  }

  @override
  String get library_update_running => '库正在更新';

  @override
  String get next_chapter => '下一章';

  @override
  String get next_5_chapters => '下5章';

  @override
  String get next_10_chapters => '下10章';

  @override
  String get next_25_chapters => '下25章';

  @override
  String get all_chapters => '所有章节';

  @override
  String get next_episode => '下一集';

  @override
  String get next_5_episodes => '接下来的 5 集';

  @override
  String get next_10_episodes => '接下来的 10 集';

  @override
  String get next_25_episodes => '接下来的 25 集';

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
  String get tv_all => '全部';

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
  String get blend_mode_difference => '差异';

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
    return '$n 每行';
  }

  @override
  String get horizontal_continious => '水平连续';

  @override
  String get edit_code => '编辑代码';

  @override
  String get subtitles_on_by_default => '开启字幕';

  @override
  String get subtitles_on_by_default_info => '关闭时，剧集开始时没有字幕，直到你选择字幕轨道。';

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
  String get advanced_info => 'mpv 配置';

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
  String library_last_updated(Object lastUpdated) {
    return '图书馆最近更新时间：$lastUpdated';
  }

  @override
  String get data_and_storage => '数据与存储';

  @override
  String get download_location_info => '用于章节下载';

  @override
  String get storage => '存储';

  @override
  String get clear_chapter_and_episode_cache => '清除缓存';

  @override
  String get cache_cleared => '缓存已清除';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch => '启动应用时清除章节/剧集缓存';

  @override
  String get app_settings => '应用设置';

  @override
  String get sources_settings => '来源设置';

  @override
  String get include_sensitive_settings => '包含敏感设置（例如追踪器登录令牌）';

  @override
  String get backup_tokens_unencrypted_note =>
      '追踪服务的登录信息会以明文保存在此备份中。请开启“加密备份”以保护它们。';

  @override
  String get create => '创建';

  @override
  String get downloads_are_limited_to_wifi => '下载仅限于WiFi';

  @override
  String get recommendations => '推荐';

  @override
  String get manga_extensions_repo => '漫画扩展库';

  @override
  String get anime_extensions_repo => '动画扩展库';

  @override
  String get novel_extensions_repo => '小说扩展库';

  @override
  String get android_proxy_server => 'Android 代理服务器（M-Extension-Server）';

  @override
  String get get_sync_server => '在此获取同步服务器';

  @override
  String get undefined => '未定义';

  @override
  String get empty_extensions_repo => '扩展库为空';

  @override
  String get add_extensions_repo => '添加扩展库';

  @override
  String get remove_extensions_repo => '移除扩展库';

  @override
  String get manage_manga_repo_urls => '管理漫画库URL';

  @override
  String get manage_anime_repo_urls => '管理动画库URL';

  @override
  String get manage_novel_repo_urls => '管理小说库URL';

  @override
  String get url_cannot_be_empty => 'URL不能为空';

  @override
  String get repo_url => '库URL';

  @override
  String get invalid_url_format => '无效的URL格式';

  @override
  String get repo_url_hint => '仓库索引或其网站地址';

  @override
  String get invalid_repo_source => '无效的源，请移除';

  @override
  String get clear_all_sources => '清除所有来源';

  @override
  String get clear_all_sources_msg => '清除所有来源，包括已安装的扩展。';

  @override
  String get clear_all_sources_confirm =>
      '这会清除所有来源，包括已安装的扩展和你在代码编辑器中编写的扩展，且无法撤销。要继续吗？';

  @override
  String get sources_cleared => '来源已清除';

  @override
  String get repo_added => '库已添加';

  @override
  String get repo_already_exists => '软件源仓库已存在！';

  @override
  String get add_repo => '添加库';

  @override
  String get add_repo_sources_to_add => '将添加以下扩展列表：';

  @override
  String get add_repo_warning => '这些仓库中的扩展会在应用内运行。请只添加你信任的仓库。';

  @override
  String get genre_search_library => '按类别搜索图书馆';

  @override
  String get genre_search_source => '按类别搜索来源';

  @override
  String get source_not_added => '来源未添加';

  @override
  String get chapter_has_no_text => '这一章没有文字。';

  @override
  String get load_own_subtitles => '加载自定义字幕';

  @override
  String get search_subtitles => '在线搜索字幕...';

  @override
  String extension_notes(Object notes) {
    return '备注：$notes';
  }

  @override
  String get unsupported_repo => '此版本库不是受支持的扩展索引。';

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
  String get you_have_finished_reading => '您已读完';

  @override
  String get return_to_the_list_of_chapters => '返回章节列表';

  @override
  String get hwdec => '硬件解码器';

  @override
  String get enable_hardware_accel => '硬件加速';

  @override
  String get enable_hardware_accel_info => '视频卡顿、花屏或崩溃时，可以切换此项';

  @override
  String get track_library_navigate => '转到现有本地条目';

  @override
  String get track_library_add => '添加到本地库';

  @override
  String get track_library_add_confirm => '将跟踪项目添加到本地库';

  @override
  String get track_library_not_logged => '请登录相应的跟踪器以使用此功能！';

  @override
  String get tracker_not_signed_in => '未登录。请在“设置 > 追踪”中登录。';

  @override
  String get tracker_tab_series_movies => '剧集和电影';

  @override
  String get track_library_switch => '切换到另一个跟踪器';

  @override
  String get go_back => '返回';

  @override
  String get enable_discord_rpc => '启用 Discord RPC';

  @override
  String get hide_discord_rpc_incognito => '隐身模式下隐藏 Discord RPC';

  @override
  String get rpc_show_reading_watching_progress => '在 Discord 中显示当前章节（需要重启）';

  @override
  String get rpc_show_title => '在 Discord 中显示当前标题';

  @override
  String get rpc_show_cover_image => '在 Discord 中显示当前封面图片';

  @override
  String get enable_mpv => '启用 mpv 着色器/脚本';

  @override
  String get custom_buttons_need_mpv => '仅在此项开启时，自定义按钮才会运行。点按打开高级设置。';

  @override
  String get mpv_info => '支持 mpv/scripts/ 下的 .js 脚本';

  @override
  String get mpv_redownload => '重新下载 mpv 配置文件';

  @override
  String get mpv_redownload_info => '用新的配置文件替换旧的';

  @override
  String get mpv_download => '需要 MPV 配置文件！\n现在下载？';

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
  String get decoder => '解码器';

  @override
  String get decoder_info => '硬件解码、像素格式、去色带';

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
  String get use_yuv420p_info => '可以修复某些视频编解码器上的黑屏，也可以以质量为代价提高性能';

  @override
  String get audio_preferred_languages => '首选语言';

  @override
  String get audio_preferred_languages_info =>
      '在具有多个音频流的视频上默认选择的音频语言，2/3 字母语言代码（例如：zh、en、ja）。多个值可以用逗号分隔。';

  @override
  String get enable_audio_pitch_correction => '启用音频音调校正';

  @override
  String get enable_audio_pitch_correction_info => '防止音频在较快速度时变高音，在较慢速度时变低音';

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
  String get internal_player => '内部播放器';

  @override
  String get internal_player_info => '进度、控制、方向';

  @override
  String get subtitle_delay_text => '字幕延迟';

  @override
  String get subtitle_delay => '延迟（毫秒）';

  @override
  String get audio_delay => '音频延迟（毫秒）';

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
  String get calendar => '日历';

  @override
  String get calendar_no_data => '暂无数据。';

  @override
  String get calendar_info => '日历只能根据旧的上传预测下一章的上传。某些数据可能不是 100% 准确！';

  @override
  String in_n_day(Object days) {
    return '$days 天后';
  }

  @override
  String in_n_days(Object days) {
    return '$days 天后';
  }

  @override
  String get clear_library => '清空库';

  @override
  String get clear_library_desc => '选择清除所有漫画、动画和/或小说条目';

  @override
  String get watch_order => '观看顺序';

  @override
  String get watch_order_role_current => '当前';

  @override
  String get watch_order_role_previous => '上一部';

  @override
  String get watch_order_role_next => '下一部';

  @override
  String get watch_order_source_release_order => '上映顺序';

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
  String watch_order_season(int number) {
    return '第 $number 季';
  }

  @override
  String watch_order_episode(int number) {
    return '第 $number 集';
  }

  @override
  String get sequels => '续集';

  @override
  String recommendation_rating_accessibility(String rating) {
    return '评分 $rating';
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
  String get clear_local_library => '清空本地图书馆';

  @override
  String get clear_local_library_desc => '从图书馆中移除本地文件夹和压缩包条目。';

  @override
  String get clear_local_library_msg =>
      '这将从书库中移除本地条目。文件夹中的书籍会保留阅读进度，下次扫描时不会重新添加。不会删除磁盘上的文件。';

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
    return '获取本地图书馆时出错：$error';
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
  String get cloudflare_add_bypass_url => 'Cloudflare 验证。请在设置 > 通用中添加绕过地址。';

  @override
  String cloudflare_verification_required(int code) {
    return '需要 Cloudflare 验证（HTTP $code）';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker 令牌已过期';
  }

  @override
  String get video_list_empty => '视频列表为空';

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
  String get forceLandscapeModeSubtitle => '强制播放器使用横屏方向。';

  @override
  String get remember_player_volume => '记住音量';

  @override
  String get picture_in_picture => '画中画';

  @override
  String get pip_on_leave => '离开应用时画中画';

  @override
  String get pip_on_leave_info => '回到主屏幕时，视频在小窗中继续播放。关闭后，视频会暂停，直到你回来。';

  @override
  String get keep_audio_in_background => '在后台继续播放声音';

  @override
  String get keep_audio_in_background_info =>
      '锁屏或不开画中画离开应用时，声音继续播放，可在锁屏上控制。关闭后，视频会暂停，直到你回来。';

  @override
  String get remember_player_volume_subtitle => '每集都以上一集结束时的音量开始播放。';

  @override
  String get remember_player_brightness => '记住亮度';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS提供商';

  @override
  String get tracked => '已追踪';

  @override
  String get auth_unlock_msg => '验证以解锁Mangayomi';

  @override
  String get app_locked => 'Mangayomi已锁定';

  @override
  String get authenticating => '正在验证...';

  @override
  String get lock => '锁定';

  @override
  String get unlock => '解锁';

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
  String get secure_screen_subtitle => '在应用切换器中隐藏应用；在 Android 上还会禁止截图和录屏。';

  @override
  String get secure_screen_never => '从不';

  @override
  String get secure_screen_incognito => '隐身模式时';

  @override
  String get secure_screen_always => '始终';

  @override
  String get background_work => '后台任务';

  @override
  String get background_work_in_progress => '处理中…';

  @override
  String get background_downloading => '下载中';

  @override
  String get background_updating_library => '正在更新图书馆';

  @override
  String get background_restoring => '正在恢复备份';

  @override
  String get background_syncing => '同步中';

  @override
  String get background_cancel_downloads => '取消下载';

  @override
  String get background_stop_update => '停止更新';

  @override
  String get hide_notification_content => '隐藏通知内容';

  @override
  String get hide_notification_content_subtitle => '通知只说明应用正在执行的操作，不显示作品或章节名称。';

  @override
  String get require_biometric_or_device_credential => '需要生物识别或设备凭证才能打开应用';

  @override
  String get biometric_or_device_credential_not_available => '此设备上没有生物识别';

  @override
  String get app_lock_description => '打开应用时会要求解锁，返回应用时则在超过你设置的延迟后要求解锁。';

  @override
  String get keep_screen_on => '保持屏幕开启';

  @override
  String get webtoon_side_padding => 'Webtoon侧边填充';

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
  String get nav_layout_right_and_left => '右和左';

  @override
  String get nav_layout_disabled => '已禁用';

  @override
  String get color_enhancements => '色彩增强';

  @override
  String get total => '总计';

  @override
  String get mean_per_title => '单个标题平均';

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
  String get read_percentage => '阅读百分比';

  @override
  String get entries => '条目';

  @override
  String get android_proxy_server_mihon => 'Android 代理服务器（Mihon）';

  @override
  String get android_proxy_server_mihon_description =>
      '下载并配置使用 Mihon 扩展所需的代理服务器。';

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
  String get installed_version => '当前版本';

  @override
  String get latest_version => '最新版本';

  @override
  String get set_proxy_address => '设置代理地址';

  @override
  String get no_newer_proxy_server_release_available => '没有可用的新代理服务器版本。';

  @override
  String get could_not_check_proxy_server_updates => '无法检查代理服务器更新。';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      '当前平台没有可用的扩展服务器包。';

  @override
  String get downloaded_bundle_missing_expected_files => '下载的项目不包含预期文件。';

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
  String get start_server_on_launch => '启动时开启服务';

  @override
  String get runtime_status => '运行状态';

  @override
  String get running => '运行中';

  @override
  String get stopped => '已停止';

  @override
  String get start => '启动';

  @override
  String get stop => '停止';

  @override
  String get webview => 'Webview';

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
  String image_not_loaded(String name) {
    return '图片未加载：$name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Webtoon禁用缩小';

  @override
  String get webtoon_double_tap_zoom_enabled => 'Webtoon双击缩放';

  @override
  String get navigate_to_pan => '导航前移动已放大图像';

  @override
  String get navigate_to_pan_subtitle => '翻页前先移动放大的图像';

  @override
  String get split_wide_pages => '拆分双页';

  @override
  String get split_tall_images => '分割长图';

  @override
  String get split_tall_images_subtitle =>
      '条漫：将超高图片分片显示，每次只解码一片，以减少内存占用。不能与「裁剪边框」同时使用。';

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
  String flash_interval(String n) {
    return '闪烁间隔：$n页';
  }

  @override
  String flash_duration(String n) {
    return '闪烁持续时间：$n毫秒';
  }

  @override
  String get show_navigation_overlay_on_start => '启动时显示导航浮层';

  @override
  String get reader_hide_threshold => '隐藏阅读器界面的阈值';

  @override
  String get reader_hide_threshold_highest => '最高 (5 px)';

  @override
  String get reader_hide_threshold_high => '高 (13 px)';

  @override
  String get reader_hide_threshold_low => '低 (31 px)';

  @override
  String get reader_hide_threshold_lowest => '最低 (47 px)';

  @override
  String get error_no_pages_available => '错误：无可用页面';

  @override
  String get app_ui_scale => '界面缩放';

  @override
  String get app_ui_scale_subtitle => '根据你的屏幕和观看距离，使界面更大或更小。';

  @override
  String get allow_concurrent_downloads => '允许并发下载';

  @override
  String get allow_concurrent_downloads_subtitle => '同时从多个来源下载，每个来源仍一次下载一个章节。';

  @override
  String get download_delay => '下载延迟';

  @override
  String get download_delay_subtitle => '关闭。在章节之间添加随机抖动的等待，以便更温柔地对待来源。';

  @override
  String get save_search => '保存搜索';

  @override
  String get saved_searches => '已保存的搜索';

  @override
  String get enter_search_to_save_first => '先输入搜索进行保存';

  @override
  String get no_saved_searches => '此来源还没有保存的搜索。\n执行搜索，然后选择\"保存搜索\"。';

  @override
  String get source => '来源';

  @override
  String get something_went_wrong => '出错了';

  @override
  String get startup_failed => 'Mangayomi 无法完成启动';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个图源无结果',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => '如何导入此备份？';

  @override
  String get import_mode_message => '选择将此备份合并到当前图书馆，还是完全替换当前图书馆。';

  @override
  String get import_mode_keep_existing => '合并';

  @override
  String get import_mode_keep_existing_subtitle =>
      '添加新条目并更新匹配条目。不会删除现有内容，设置和扩展保持不变。';

  @override
  String get import_mode_replace => '替换';

  @override
  String get import_mode_replace_subtitle => '清空当前图书馆并完全替换为备份内容。';

  @override
  String get replace_summary_title => '准备替换图书馆';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return '这将删除当前的所有条目（$currentCount 项），并替换为备份中的 $backupCount 项。除非回滚，否则无法撤销。';
  }

  @override
  String get replace_summary_confirm => '替换';

  @override
  String replace_result_message(Object count) {
    return '已将图书馆替换为备份中的 $count 个条目。';
  }

  @override
  String get category_conflict_title => '发现已有分类';

  @override
  String get category_conflict_message => '备份中包含图书馆中已存在的分类。';

  @override
  String get source_conflict_title => '未找到图源';

  @override
  String get source_conflict_message => '备份中的部分图源未安装相应扩展。';

  @override
  String get source_conflict_keep => '保留原名';

  @override
  String get import_summary_title => '准备导入';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '将导入 $newSeries 个新条目，更新 $updatedSeries 个已有条目，并添加 $newChapters 个章节。';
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
    return '$count 本本地书籍;此设备上未设置的文件夹:$folders。';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '已导入 $newSeries 个新条目，更新 $updatedSeries 个条目，添加 $newChapters 个章节。';
  }

  @override
  String get roll_back => '回滚';

  @override
  String get roll_back_confirm_message => '将图书馆恢复到本次更改前的安全快照。';

  @override
  String get restore_without_safety_copy_title => '无法保存安全副本';

  @override
  String restore_without_safety_copy_message(String reason) {
    return '无法保存当前资料库（$reason），因此此次恢复无法回滚。仍要恢复吗？';
  }

  @override
  String get restore_without_safety_copy_confirm => '仍要恢复';

  @override
  String get roll_back_done => '已回滚至更改前的快照。';

  @override
  String get roll_back_undo_description => '回滚之前';

  @override
  String get restoring_backup => '正在恢复图书馆…';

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
  String get delete_source_title => '删除图源及其漫画';

  @override
  String get delete_source_subtitle => '从图书馆中删除指定图源的所有内容（含章节、下载和历史）。';

  @override
  String get delete_source_pick_title => '选择要删除的图源';

  @override
  String get delete_source_empty => '图书馆中没有找到图源。';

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
    return '将永久删除 $mangaCount 部漫画、$chapterCount 个章节、$historyCount 条历史记录和 $updateCount 条更新记录。追踪链接会保留。除非回滚，否则无法撤销。';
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
    return '已从 $sourceName 中删除 $mangaCount 部漫画。';
  }

  @override
  String delete_source_failed(String reason) {
    return '无法删除来源：$reason';
  }

  @override
  String get merge_manga_title => '合并重复漫画';

  @override
  String get merge_manga_subtitle => '查找同图源下标题相同的漫画并进行合并。';

  @override
  String get merge_manga_none_found => '未找到重复漫画。';

  @override
  String get merge_manga_pick_title => '可能重复的漫画';

  @override
  String get merge_manga_choose_primary_title => '要合并到哪一部漫画？';

  @override
  String get merge_manga_choose_primary_message => '其他条目的章节、历史和追踪将合并到所选项中。';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 章节',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => '合并';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return '已将 $count 部重复漫画合并到 $mangaName。';
  }

  @override
  String merge_manga_failed(String reason) {
    return '无法合并漫画：$reason';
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
    return '在其他条目中共找到 $totalChapters 个章节。其中 $duplicateChapters 个为重复项，将被丢弃（保留有阅读进度的副本）；将添加 $keptChapters 个章节。另有 $duplicateTracks 个重复的追踪链接也将被丢弃。';
  }

  @override
  String get memory_overlay => '显示内存占用';

  @override
  String get memory_overlay_subtitle =>
      '实时显示应用占用的内存。可在滚动图书馆或阅读章节时实时观察设备上的内存变化。';

  @override
  String get error_reports => '错误报告';

  @override
  String get error_reports_subtitle => '应用捕获的错误及反馈入口';

  @override
  String get error_reports_empty => '运行正常，无错误记录。';

  @override
  String get error_reports_likely_cause => '可能原因';

  @override
  String get error_reports_report => '在 GitHub 上反馈';

  @override
  String get error_reports_banner_action => '查看';

  @override
  String get error_reports_copy => '复制';

  @override
  String get error_reports_copied => '已复制到剪贴板';

  @override
  String get error_reports_clear => '清除';

  @override
  String get error_reports_extension_failure =>
      '此错误来自扩展插件，而非 Mangayomi 本身。扩展由插件仓库的维护者编写和维护，因此需要在插件仓库中修复。请向他们提供插件名称和当时正在打开的内容。';

  @override
  String get error_reports_already_reported => '已报告';

  @override
  String get error_reports_expected_failure =>
      '这通常是来源网站或网络问题，而非应用本身的问题（如链接已失效、服务器宕机或网络连接中断）。仅当在其他地方正常工作的来源上持续出现此问题时才有必要报告。';

  @override
  String get share_unavailable_copied => '此平台不支持分享，已复制到剪贴板。';

  @override
  String get onboarding_title => '欢迎使用 Mangayomi';

  @override
  String get onboarding_language_title => '选择语言';

  @override
  String get onboarding_language_body => 'Mangayomi 将以此语言显示。之后可在“外观”中更改。';

  @override
  String get onboarding_nav_grouped_body =>
      '为每个图书馆保留一个标签页，或将它们合并到一个“图书馆”标签页，并将“更新”和“历史”合并到一个“动态”标签页。';

  @override
  String get onboarding_nav_grouped => '合并的标签页';

  @override
  String get onboarding_nav_grouped_inside => '每个合并的标签页都在其屏幕顶部切换';

  @override
  String get onboarding_libraries_body => '选择您要阅读和观看的内容类型。';

  @override
  String get onboarding_nav_title => '您的图书馆';

  @override
  String get onboarding_nav_split => '独立标签页';

  @override
  String get onboarding_next => '下一步';

  @override
  String get onboarding_restore => '恢复备份';

  @override
  String get onboarding_or_local => '或使用现有本地文件';

  @override
  String get onboarding_local_folder => '添加文件夹';

  @override
  String onboarding_local_existing(num count) {
    return '已设置 $count 个文件夹';
  }

  @override
  String get onboarding_local_any_type => '支持漫画、动漫与轻小说。';

  @override
  String get onboarding_local_scanning => '正在扫描文件夹';

  @override
  String onboarding_local_found(num count) {
    return '找到 $count 个作品';
  }

  @override
  String get onboarding_local_remove => '移除该文件夹';

  @override
  String get onboarding_local_in_downloads => '这是应用的下载文件夹。';

  @override
  String get onboarding_local_empty => '未找到内容。请选择父级文件夹。';

  @override
  String get onboarding_repo_failed => '无法读取该仓库。';

  @override
  String get onboarding_repo_title => '添加图源';

  @override
  String get onboarding_body => '添加仓库即可浏览和安装丰富的扩展插件。';

  @override
  String get onboarding_add => '添加仓库';

  @override
  String get onboarding_skip => '暂时跳过';

  @override
  String get onboarding_continue => '继续';

  @override
  String get onboarding_later => '您可以稍后在“设置 > 浏览”中添加。';

  @override
  String get onboarding_replay => '显示欢迎界面';

  @override
  String get onboarding_replay_subtitle => '重新打开首次运行的引导设置界面。';

  @override
  String get missing_source_check_title => '检查缺失图源';

  @override
  String get missing_source_check_subtitle => '查找未安装对应扩展的图书馆条目。';

  @override
  String get missing_source_check_none_found => '图书馆中所有条目的图源均已安装。';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺少 $count 个图源',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return '未安装任何 $itemType 来源。';
  }

  @override
  String get global_search_no_sources_hint => '请在“浏览”中添加仓库并安装相应的扩展插件。';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个来源',
    );
    return '您有 $_temp0，但仅会搜索已固定的来源。';
  }

  @override
  String get global_search_only_pinned_hint => '请固定某个来源，或在浏览设置中关闭“仅包含固定的来源”。';

  @override
  String get global_search_all_nsfw => '该分类下的所有来源均被标记为 NSFW 并已被隐藏。';

  @override
  String get global_search_all_nsfw_hint => '请在浏览设置中开启 NSFW 来源后再进行搜索。';

  @override
  String get missing_source_check_result_message =>
      '这些条目关联的图源未安装。点击可进行迁移或安装对应扩展。';

  @override
  String get related_titles => '相关作品';

  @override
  String get related_none => '未找到该作品的相关作品。';

  @override
  String get relation_adaptation => '改编';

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
  String get auto_library_update => '图书馆自动更新';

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
  String get auto_library_update_wifi_only => '仅限 Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle => '使用移动数据时跳过计划更新。';

  @override
  String get library_update_restrictions => '更新时跳过';

  @override
  String get library_update_skip_completed => '已完结的作品';

  @override
  String get library_update_skip_unread => '有未读章节的作品';

  @override
  String get library_update_skip_not_started => '未开始的作品';

  @override
  String get library_update_restrictions_subtitle =>
      '适用于所有图书馆更新。设为跳过更新的类别，在更新整个图书馆时也会被排除。';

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
  String get theme_dark => '暗色';

  @override
  String get theme_light => '浅色';

  @override
  String get theme_black => '纯黑';

  @override
  String get theme_sepia => '复古';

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
  String get tv_home_rows => '行';

  @override
  String get genre_rows => '类型行';

  @override
  String get share_backup_file => '分享 Mangayomi 备份';

  @override
  String get close => '关闭';

  @override
  String get migrate_source => '迁移来源';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare 绕过代理';

  @override
  String get custom_doh_url => '自定义 DoH 地址';

  @override
  String get custom_doh_url_helper => '必须是 https 的 DoH（JSON）端点';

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
  String delete_downloads_question(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除这 $count 个下载？',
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
  String get skip_updates => '更新图书馆时跳过';

  @override
  String get show_repository => '显示仓库';

  @override
  String get hide_repository => '隐藏仓库';

  @override
  String get set_as_default => '设为默认';

  @override
  String get change_display_mode => '更改显示模式';

  @override
  String get back_to_results => '返回结果';

  @override
  String get activity => '动态';

  @override
  String get group_nav_destinations => '合并导航';

  @override
  String get group_nav_destinations_subtitle =>
      '一个可在漫画、动画和小说之间切换的“图书馆”标签，以及一个包含更新和历史的“动态”标签';

  @override
  String get continue_reading => '继续';

  @override
  String get show_continue_shelf => '显示正在阅读的作品';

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
  String get series => '系列';

  @override
  String get chapters_read => '已读章节';

  @override
  String get read_or_seen => '已读和已看';

  @override
  String get time_spent => '总用时';

  @override
  String get search_settings => '搜索设置';

  @override
  String get search_settings_hint => '输入设置名称，或其说明中的一个词';

  @override
  String reading_mode_for(String name) {
    return '$name 的阅读模式';
  }

  @override
  String default_is(String name) {
    return '默认：$name';
  }

  @override
  String get use_default => '使用默认';

  @override
  String get is_the_default => '这是你的默认阅读模式';

  @override
  String get page_layout => '页面布局与缩放';

  @override
  String get reader_section_mode_summary => '默认模式、缩放、背景、预加载、全屏';

  @override
  String get reader_section_layout_summary => '宽页面、双页、横屏缩放';

  @override
  String get reader_section_navigation_summary => '点击区域、布局、隐藏菜单、翻页闪烁';

  @override
  String get reader_section_swipe_summary => '在列表中滑动章节时的操作';

  @override
  String get all_reader_settings => '所有阅读器设置';

  @override
  String get undo => '撤销';

  @override
  String get removed_from_history => '已从历史中移除';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个新章节',
      one: '1 个新章节',
    );
    return '$_temp0';
  }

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
  String get empty_library_hint => '在“浏览”中找到系列并添加到图书馆。';

  @override
  String get more_filters => '更多筛选';

  @override
  String get resume_all_downloads => '继续所有下载';

  @override
  String get download_failed => '失败';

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
  String n_selected(int count) {
    return '已选择 $count 项';
  }

  @override
  String get settings_general_summary => '图书馆更新、网络';

  @override
  String get settings_appearance_summary => '主题、调色板、导航、字体';

  @override
  String get settings_novel_reader_summary => '字体、页面颜色、朗读';

  @override
  String get settings_player_summary => '播放、字幕、音频、解码器';

  @override
  String get settings_downloads_summary => '位置、仅限 Wi-Fi、同时下载';

  @override
  String get settings_tracking_summary => 'MyAnimeList、AniList、Kitsu 等';

  @override
  String get settings_syncing_summary => '在你自己的服务器上同步进度';

  @override
  String get settings_browse_summary => '扩展、仓库、来源';

  @override
  String get settings_security_summary => '应用锁、安全屏幕';

  @override
  String get settings_data_summary => '备份、图书馆维护、缓存';

  @override
  String get settings_about_summary => '版本、更新、错误报告';

  @override
  String minutes_left(int minutes) {
    return '约剩 $minutes 分钟';
  }

  @override
  String get group_playback => '播放';

  @override
  String get group_subtitles => '字幕';

  @override
  String get group_screen => '屏幕';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n 秒';
  }

  @override
  String unknown_language_codes(String codes) {
    return '未知语言代码：$codes';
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
    return '要移除 $n 个条目及其历史吗？此操作无法撤销。';
  }

  @override
  String get group_library_maintenance => '图书馆维护';

  @override
  String get group_diagnostics => '诊断';

  @override
  String get update_no_notes => '没有发行说明。';

  @override
  String update_download_failed(String error) {
    return '下载失败：$error';
  }

  @override
  String get update_network_error => '下载时发生网络错误。';

  @override
  String get update_write_failed => '无法写入 APK 文件。';

  @override
  String get update_later => '稍后';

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
  String get update_hint_install => '应用会下载更新，然后 Android 会请你确认安装。你的图书馆不会改变。';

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
      other: '$count 个条目无法更新',
      one: '1 个条目无法更新',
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
      other: '正在追踪 $count 个条目',
      one: '正在追踪 1 个条目',
      zero: '尚未追踪任何条目',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => '未连接追踪器';

  @override
  String get no_tracker_connected_message => '在 设置 › 追踪 中登录服务后，其列表会显示在这里。';

  @override
  String get edit_metadata => '编辑元数据';

  @override
  String get group_modes => '模式';

  @override
  String get group_app => '应用';

  @override
  String get group_sources_services => '来源与服务';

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
  String get group_explore => '探索';

  @override
  String get explore_recommendations_subtitle => '与此类似的作品';

  @override
  String get explore_related_subtitle => '其改编、衍生作品和其他版本';

  @override
  String get explore_watch_order_subtitle => '观看完整故事的顺序';

  @override
  String get explore_sequels_subtitle => '来自追踪器的后续作品';

  @override
  String get tap_zone_menu => '菜单';

  @override
  String get tap_zone_previous => '上一页';

  @override
  String get tap_zone_next => '下一页';

  @override
  String get back_to_series => '返回系列';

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
  String get tv_empty_anime_library => '你的动画图书馆是空的';

  @override
  String get tv_empty_anime_library_hint => '从“浏览”添加动画来充实你的主页';

  @override
  String get browse_anime => '浏览动画';

  @override
  String get no_episodes_yet => '暂无剧集';

  @override
  String get filler => '填充集';

  @override
  String get obsolete => '已过时';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '每 $n 天',
      one: '每天',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => '无法估计';

  @override
  String get group_reading => '阅读';

  @override
  String get group_reading_watching => '阅读与观看';

  @override
  String get novel_reader => '小说阅读器';

  @override
  String get all_languages => '所有语言';

  @override
  String get calendar_format_month => '月';

  @override
  String get calendar_format_two_weeks => '两周';

  @override
  String get calendar_format_week => '周';

  @override
  String get read_count => '已读';

  @override
  String get watched_count => '已看';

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
  String get no_categories_yet_message => '用你自己命名和排序的分类来整理图书馆。';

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
  String get track_change_match => '更改匹配';

  @override
  String get track_remove => '停止追踪';

  @override
  String get track_remove_local_msg => '其状态、进度、评分和日期将从此设备删除。';

  @override
  String track_remove_online_msg(String tracker) {
    return '该条目仍保留在 $tracker 上：这里只移除它与此作品的关联。';
  }

  @override
  String update_from_repo(String repo) {
    return '来自 $repo';
  }

  @override
  String get update_from_other_repo => '要从其他存储库更新吗？';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name 是从 $origin 安装的。版本 $version 来自 $other：安装后，$name 将从 $other 获取更新。请仅在信任该存储库时继续。';
  }

  @override
  String get update_all_foreign => '部分更新来自其他存储库';

  @override
  String get update_all_foreign_msg => '更新后，这些扩展将从新存储库获取更新。请仅在信任它时才包含。';

  @override
  String get update_all_skip_foreign => '仅来自其原有存储库';

  @override
  String get device_sync => '在你的设备之间同步';

  @override
  String get device_sync_summary => '无需服务器：一台设备作为主机，其他设备与之配对';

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
  String get device_sync_join_info => '与托管同步的设备配对。它的二维码位于该设备的“添加设备”中。';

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
  String get device_sync_pairing => '正在配对… 请在主机上接受此设备';

  @override
  String get device_sync_paired => '已与主机配对';

  @override
  String get device_sync_wrong_code => '代码错误。请在主机上显示新的二维码后重试。';

  @override
  String get device_sync_refused => '主机拒绝了此设备，或代码已过期。';

  @override
  String get device_sync_unreachable => '无法连接到主机。两台设备需要在同一网络中。';

  @override
  String get device_sync_invite_info =>
      '在另一台设备上，打开 设置 → 同步 → 在你的设备之间同步，然后扫描此二维码或粘贴链接。仅可使用一次，有效期 5 分钟。';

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
  String get device_sync_stop_host_title => '停止托管？';

  @override
  String get device_sync_stop_host_message =>
      '在重新开启之前，你的其他设备无法同步。主机存储的内容会保留在此设备上。';

  @override
  String get device_sync_scan_hint => '将相机对准主机上的二维码';

  @override
  String sync_refused(String what) {
    return '由于 $what，同步被拒绝。请更新 Mangayomi 和同步服务器后重试。';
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
  String get missing_chapters_info => '此系列没有任何章节使用这些编号。来源可能没有这些章节，或使用了不同的编号。';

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
  String get show_danmaku_subtitle => '来源提供时显示弹幕';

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
    return '无法访问“$folder”，所以没有添加任何内容。请在“设置”“下载”中重新选择该文件夹。';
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
  String get added_to_library => '已添加到图书馆';

  @override
  String adding_book(String name) {
    return '正在添加 $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '无法打开 $name：$reason';
  }

  @override
  String get pick_folder_hint => '在选择器中进入要添加的文件夹，然后轻点“打开”。';

  @override
  String get folders_unavailable => '此安装无法选择文件夹';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return '你的签名服务以 $signed 的身份签名了 Mangayomi，而应用自身的 ID 是 $bundle。只有两者一致时，iOS 才允许应用就地打开文件夹和文件，因此这里无法选择文件夹，在“文件”中用 Mangayomi 打开书籍也会失败。请改为把书放进 Mangayomi 自己的文件夹（文件 › 我的 iPhone › Mangayomi › local），Mangayomi 会自动读取；也可以用“导入”添加。';
  }

  @override
  String get show_in_files => '在“文件”中显示';

  @override
  String get remove_from_library => '从图书馆移除';

  @override
  String get delete_file_everywhere => '在所有设备上删除文件';

  @override
  String get delete_files => '删除文件';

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
      'Mangayomi 无法添加到“照片”。请在“设置”>“隐私与安全性”>“照片”中允许。';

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
  String get download_deleted => '已删除下载';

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
  String get sync_server_unreachable =>
      '无法连接同步服务器，或它不是 Mangayomi 同步服务器。请检查地址和网络连接。';

  @override
  String get sync_sign_in_again => '同步会话已结束。请在“设置”>“同步”中重新登录。';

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
  String get mihon_runtime => 'Mihon 扩展运行环境';

  @override
  String get mihon_runtime_ios_description =>
      '在此设备上运行 Mihon（Java）扩展。此版本中它并不完整，因此 Mihon 扩展可能无法使用。其他扩展不需要它。';

  @override
  String get android_proxy_description =>
      '可选：运行 M-Extension-Server 的设备地址，用于在该设备上运行 Mihon 扩展。';

  @override
  String get delete_cookies_message => '这会让你在应用中退出此来源的网站。';

  @override
  String get uninstall_extension_detail => '其设置和登录信息将被删除。图书馆中的作品会保留。';

  @override
  String get needs_page_tap_zones => '开启页面点击区域后才能使用。';

  @override
  String get auto_library_update_when =>
      '在应用打开或返回时，如果已超过所设时间，就检查图书馆中的新章节。应用关闭时不会运行。';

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
  String get delete_all_downloads => '删除所有下载';

  @override
  String get delete_all_downloads_message =>
      '此设备上所有已下载的章节和剧集都会被删除，下载队列也会清空。图书馆中的作品会保留。';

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
      '读取 EPUB 文件：单独一个文件，或每本书一个文件夹。不支持 MOBI、AZW3 和 FB2。';

  @override
  String get local_formats_manga =>
      '每部作品是一个包含章节的文件夹：图片文件夹，或 CBZ、ZIP、CBT、TAR 文件。图片为 JPG、PNG 和 WebP。';

  @override
  String get local_formats_anime =>
      '每部作品是一个视频文件夹：MP4、MKV、MOV、AVI、FLV、WMV 或 MPEG。';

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
  String get resolve_challenge => '完成验证';

  @override
  String get resolve_cloudflare_challenge => '完成 Cloudflare 验证';

  @override
  String get details => '详情';

  @override
  String get sync_server_unsupported =>
      '同步服务器有响应，但不是此版本应用可以同步的服务器。请检查地址，或更新服务器。';

  @override
  String get sync_pair_again => '主机已不再识别此设备。请在“设置”>“同步”中重新将此设备与主机配对。';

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
  String book_cannot_open(String message) {
    return '无法打开此书：$message';
  }

  @override
  String get book_cannot_open_now => '暂时无法打开这本书。';

  @override
  String get book_format_not_supported =>
      '此设备的阅读器只能打开 EPUB 图书。请将这本书转换为 EPUB 后再阅读。';

  @override
  String get book_back => '返回';

  @override
  String book_back_to_page(String page) {
    return '返回第 $page 页';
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
  String get book_highlight_deleted => '已删除标注';

  @override
  String get book_bookmark_removed => '已移除书签';

  @override
  String get book_incognito_not_saved => '无痕模式：标注和笔记不会保存。';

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
  String get vocabulary_no_match => '没有匹配的单词。';

  @override
  String get vocabulary_deleted => '已删除单词';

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
  String book_lookup_instead(String chosen, String used) {
    return '无法连接$chosen，以下来自$used。';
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
  String get book_dictionaries_bilingual => '英汉';

  @override
  String get book_dictionaries_english => '英英';

  @override
  String get book_dictionaries_note =>
      '无法连接所选词典时，查词卡片会使用已下载的离线词典，在 iPhone 上还会使用 iOS 词典。';

  @override
  String get book_dictionary_about_youdao => '中文释义，附柯林斯英文解释';

  @override
  String get book_dictionary_about_bing => '中文释义，附英文解释和例句';

  @override
  String get book_dictionary_about_cambridge_zh => '剑桥学习词典的释义，附中文';

  @override
  String get book_dictionary_about_offline => '设备上的 ECDICT：无需联网';

  @override
  String get book_dictionary_about_cambridge => '学习型释义，附义项提示词和 CEFR 等级';

  @override
  String get book_dictionary_about_oxford => '牛津高阶英语词典';

  @override
  String get book_dictionary_about_longman => '朗文当代英语词典';

  @override
  String get book_dictionary_about_google => '牛津语言的简明释义，附同义词';

  @override
  String get book_dictionary_about_vocabulary => '先用一段话讲解单词，再列出义项';

  @override
  String get book_dictionary_en => '英文词典';

  @override
  String get book_dictionary_zh => '中文词典';

  @override
  String get book_dictionaries_note_zh => '所选词典没有的词，会从上到下查其他词典。';

  @override
  String get book_dictionary_about_apple => '此 iPhone“设置 > 通用 > 词典”中已打开的词典';

  @override
  String get book_dictionary_about_guifan => '中文释义和例句，附英文';

  @override
  String get book_dictionary_about_moedict => '台湾教育部辞典：也收古语词，附古籍引文';

  @override
  String get book_dictionary_about_hanying => '中文词的英文释义和例句';

  @override
  String get book_dictionary_about_cedict =>
      '中文词的英文释义，无需联网：CC-CEDICT（CC BY-SA 4.0）';

  @override
  String get book_dictionary_about_baike => '百度的百科全书：人物、地名和事件';

  @override
  String get book_dictionary_about_wiktionary => '英文释义';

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
  String get book_translator_about_ai =>
      '任意兼容 OpenAI 的模型：填写地址、模型和密钥；还会说明这个词在此处的意思';

  @override
  String get book_translator_key => '密钥';

  @override
  String get book_translator_region => '区域';

  @override
  String get book_translator_url => 'API 地址';

  @override
  String get book_translator_model => '模型';

  @override
  String get book_translator_keys_stay => '密钥保存在此设备的安全存储中，不会同步或备份。';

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
  String get book_lookup_apple_model => 'Apple 智能';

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
  String get book_search_all_chapters => '搜索所有章节';

  @override
  String get book_search_opened_only => '只搜索了已打开的章节，其余章节需从来源获取。';

  @override
  String get vocabulary => '生词本';

  @override
  String get vocabulary_empty => '在书中查词卡片里保存的单词会显示在这里。';

  @override
  String get vocabulary_go_to_place => '跳到原文';

  @override
  String get vocabulary_book_gone => '这本书已不在图书馆中。';

  @override
  String get vocabulary_all_books => '所有书';

  @override
  String vocabulary_delete_words(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除这 $count 个单词？',
    );
    return '$_temp0';
  }

  @override
  String get anki_add => '添加到 Anki';

  @override
  String get anki_export => '导出给 Anki';

  @override
  String get anki_added => '已添加到 Anki';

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
    return '无法保存资料库：$reason';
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
  String get book_taps_forward => '两侧都向后';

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
  String get book_sleep_off => '关闭';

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
      '离开 Mangayomi，打开 iOS 自带的“设置”（灰色齿轮），依次进入“无障碍”›“阅读与朗读”›“声音”，选择语言，下载标有“增强”或“高级”的声音，之后它会显示在这里。';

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
  String get removed_from_library => '已从图书馆移除';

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
  String get empty_category => '此类别中还没有作品';

  @override
  String get empty_category_hint => '在图书馆中长按作品将其选中，然后设置类别。';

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
  String last_backup(String when) {
    return '上次备份：$when';
  }

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    return '图书馆现有 $manga 部漫画、$anime 部动画、$novels 本小说。';
  }

  @override
  String get device_sync_leave_message =>
      '两边都不会删除任何内容。在此期间你在这里删除的内容，会在此设备重新加入后恢复。';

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
      'iPhone 上的下载会在屏幕锁定后不久停止。';

  @override
  String get default_category => '默认类别';

  @override
  String get default_category_description => '将作品加入图书馆时放入的类别';

  @override
  String get default_category_ask => '每次询问';

  @override
  String get default_category_none => '无类别';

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
    return '将此备份合并到当前图书馆，或用它替换你的$_temp0。';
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
    return '这将删除你的$_temp0（$currentCount 项），并替换为备份中的 $backupCount 项。其他内容保持不变，包括本地书籍。除非回滚，否则无法撤销。';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': '动画',
      'other': '漫画和动画',
    });
    return '已将你的$_temp0替换为备份中的 $count 项。';
  }

  @override
  String get skip_intro_length => '跳过时长';

  @override
  String get danmaku_delay => '弹幕延迟';

  @override
  String get danmaku_delay_hint => '弹幕出现得太早就往 + 调，太晚就往 - 调。只对本作品生效，并会记住。';

  @override
  String get fullscreen_phone_info => '阅读时隐藏时间和电量。';
}
