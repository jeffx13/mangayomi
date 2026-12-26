import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/settings/general/providers/doh_provider_notifier.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/pure_black_dark_mode_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/providers/tint_surfaces_state_provider.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';

typedef SettingsText = String Function(AppLocalizations l10n);

/// What keeps a row off its page until it is changed.
class SettingsNeed {
  const SettingsNeed(this.row, this.met, this.note, {this.tab});

  SettingsNeed.on(SettingsText row, bool Function(WidgetRef ref) isOn)
    : this(row, (ref, _) => isOn(ref), (l) => l.settings_needs_on(row(l)));

  SettingsNeed.off(SettingsText row, bool Function(WidgetRef ref) isOn)
    : this(row, (ref, _) => !isOn(ref), (l) => l.settings_needs_off(row(l)));

  SettingsNeed.value(
    SettingsText row,
    SettingsText value,
    bool Function(WidgetRef ref) has,
  ) : this(
        row,
        (ref, _) => has(ref),
        (l) => l.settings_needs_value(row(l), value(l)),
      );

  /// The row that holds it back, which a result opens instead.
  final SettingsText row;
  final bool Function(WidgetRef ref, BuildContext context) met;

  /// What a result says about it.
  final SettingsText note;

  /// The tab [row] is on, when not the result's own.
  final SettingsTab? tab;
}

/// One row, group, tab or page that the search in Settings can find.
class SettingsEntry {
  const SettingsEntry(
    this.page,
    this.title, {
    this.tab,
    this.group,
    this.words = '',
    this.needs = const [],
    this.route,
    this.opener,
    this.isGroup = false,
    this.whole = false,
    this.visible,
  });

  final SettingsPage page;
  final SettingsTab? tab;
  final SettingsText title;

  /// The group label over the row, as written on the page.
  final SettingsText? group;

  /// Other words for it, in any language.
  final String words;

  /// The first unmet one is what the result names.
  final List<SettingsNeed> needs;

  /// A page reached from [page], where the row is instead.
  final String? route;

  /// The row of [page] that opens the sheet or page the row is on, which a
  /// result shows.
  final SettingsText? opener;

  /// The title is a group's label rather than a row's.
  final bool isGroup;

  /// A whole page or tab, with no row to show.
  final bool whole;

  /// Whether the row is on the page at all, as for a library that is hidden.
  final bool Function(WidgetRef ref)? visible;
}

SettingsEntry _page(SettingsPage page, {String words = ''}) =>
    SettingsEntry(page, page.title, words: words, whole: true);

SettingsEntry _tab(SettingsPage page, SettingsTab tab, {String words = ''}) =>
    SettingsEntry(page, tab.title, tab: tab, words: words, whole: true);

SettingsEntry _group(
  SettingsPage page,
  SettingsText title, {
  SettingsTab? tab,
  String words = '',
}) => SettingsEntry(
  page,
  title,
  tab: tab,
  group: title,
  words: words,
  isGroup: true,
);

/// Everything the search of Settings finds, by the platforms its row is on;
/// settings_index_test holds it to the pages.
List<SettingsEntry> settingsEntries() => [
  ..._appearance(),
  ..._library(),
  ..._mangaReader(),
  ..._novelReader(),
  ..._player(),
  ..._learning(),
  if (isDesktop) _page(SettingsPage.keyboard, words: 'keys hotkeys 快捷键'),
  ..._downloads(),
  ..._backup(),
  ..._sources(),
  ..._tracking(),
  ..._security(),
  ..._about(),
];

List<SettingsEntry> _appearance() {
  const page = SettingsPage.appearance;
  SettingsEntry row(
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
    String? route,
  }) => SettingsEntry(
    page,
    title,
    group: group,
    words: words,
    needs: needs,
    route: route,
  );
  String theme(AppLocalizations l) => l.theme;
  String interface(AppLocalizations l) => l.group_interface;
  String navigation(AppLocalizations l) => l.group_navigation;
  String timestamp(AppLocalizations l) => l.timestamp;
  const nav = '/customNavigationSettings';
  return [
    _page(page, words: 'theme look 主题 外观'),
    _group(page, theme, words: 'colour color 配色 颜色'),
    row(
      (l) => l.follow_system_theme,
      group: theme,
      words: 'dark light night 深色 夜间 ダーク 다크',
    ),
    row(
      (l) => l.dark_mode,
      group: theme,
      words: 'night 深色 夜间模式 ダーク 다크',
      needs: [
        SettingsNeed.off(
          (l) => l.follow_system_theme,
          (ref) => ref.watch(followSystemThemeStateProvider),
        ),
      ],
    ),
    row(
      (l) => l.pure_black_dark_mode,
      group: theme,
      words: 'oled amoled night 纯黑 漆黑',
      needs: [
        SettingsNeed(
          (l) => l.follow_system_theme,
          (ref, context) => Theme.of(context).brightness == Brightness.dark,
          (l) => l.settings_needs_dark,
        ),
      ],
    ),
    row(
      (l) => l.own_color,
      group: theme,
      words: 'custom colour hex accent 自定义 自选颜色 色 색',
    ),
    row(
      (l) => l.accent_from_covers,
      group: theme,
      words: 'colour dynamic 封面颜色 表紙 표지',
    ),
    row((l) => l.tint_surfaces_with_palette, group: theme, words: 'color 染色'),
    row(
      (l) => l.color_blend_level,
      group: theme,
      needs: [
        SettingsNeed.on(
          (l) => l.tint_surfaces_with_palette,
          (ref) => ref.watch(tintSurfacesStateProvider),
        ),
        SettingsNeed(
          (l) => l.pure_black_dark_mode,
          (ref, context) =>
              !ref.watch(pureBlackDarkModeStateProvider) ||
              Theme.of(context).brightness != Brightness.dark,
          (l) => l.settings_needs_off(l.pure_black_dark_mode),
        ),
      ],
    ),
    if (isMobile && !isTv)
      _group(page, (l) => l.app_icon, words: 'home screen 图标 アイコン 아이콘'),
    _group(page, interface),
    row(
      (l) => l.app_ui_scale,
      group: interface,
      words: 'zoom size large 缩放 大小 文字',
    ),
    row(
      (l) => l.app_language,
      group: interface,
      words: 'language locale 语言 言語 언어',
    ),
    row((l) => l.font, group: interface, words: 'typeface 字体 フォント 글꼴'),
    _group(page, navigation, words: 'tabs bar 标签栏'),
    if (!isTv)
      row(
        (l) => l.tab_bar,
        group: navigation,
        words:
            'floating navigation bar capsule glass 悬浮导航栏 '
            'フローティングナビゲーションバー 떠 있는 내비게이션 바',
      ),
    row(
      (l) => l.bar_names,
      group: navigation,
      words: 'reader player toolbar icons 按钮 ボタン 버튼',
    ),
    row((l) => l.show_updates_badge, group: navigation, words: 'count 角标'),
    row((l) => l.reorder_navigation, group: navigation, words: 'tabs order 排序'),
    row(
      (l) => l.show_nav_double_tap_tooltip,
      group: navigation,
      words: 'search hint 提示',
    ),
    if (isTv) row((l) => l.tv_home_beta, group: navigation),
    _group(page, timestamp, words: 'time date 时间'),
    row((l) => l.relative_timestamp, group: timestamp, words: 'ago 几天前'),
    row((l) => l.date_format, group: timestamp, words: '日期格式'),
    if (isTv) row((l) => l.anime_only_tv_layout, route: nav),
  ];
}

List<SettingsEntry> _library() {
  const page = SettingsPage.library;
  SettingsEntry row(
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(page, title, group: group, words: words, needs: needs);
  String updates(AppLocalizations l) => l.updates;
  String categories(AppLocalizations l) => l.categories;
  return [
    _page(page, words: '书架 ライブラリ 라이브러리'),
    _group(page, updates),
    row(
      (l) => l.auto_library_update,
      group: updates,
      words: 'refresh update 刷新 更新 업데이트',
    ),
    row(
      (l) => l.auto_library_update_wifi_only,
      group: updates,
      words: 'wi-fi wifi cellular data 流量 蜂窝 モバイル 데이터',
      needs: [
        SettingsNeed.on(
          (l) => l.auto_library_update,
          (ref) =>
              ref.watch(autoLibraryUpdateIntervalStateProvider) > 0 ||
              (NewChapterNotifications.isSupported &&
                  (ref.watch(settingsStreamProvider).value?.notifyNewChapters ??
                      false)),
        ),
      ],
    ),
    row(
      (l) => l.library_update_restrictions,
      group: updates,
      words: 'skip refresh 跳过 更新',
    ),
    if (NewChapterNotifications.isSupported)
      row(
        (l) => l.notify_new_chapters,
        group: updates,
        words: 'notification badge episode 通知 剧集 提醒 お知らせ 알림',
      ),
    _group(page, categories, words: '分类 类别 カテゴリ 카테고리'),
    row((l) => l.edit_categories, group: categories),
    _group(page, (l) => l.default_category),
    _group(
      page,
      (l) => l.chapter_order,
      words:
          'sort episodes first last oldest newest reverse '
          '排序 顺序 倒序 並び順 정렬',
    ),
  ];
}

List<SettingsEntry> _mangaReader() {
  const page = SettingsPage.mangaReader;
  SettingsEntry row(
    SettingsTab tab,
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(
    page,
    title,
    tab: tab,
    group: group,
    words: words,
    needs: needs,
  );
  const display = SettingsTab.display;
  const pages = SettingsTab.pages;
  const controls = SettingsTab.controls;
  const chapters = SettingsTab.chapters;
  String flash(AppLocalizations l) => l.flash_on_page_change;
  String layout(AppLocalizations l) => l.page_layout;
  String webtoon(AppLocalizations l) => l.reading_mode_webtoon;
  String reading(AppLocalizations l) => l.group_reading;
  String swipe(AppLocalizations l) => l.chapter_swipe_actions;
  final needsFlash = [
    SettingsNeed.on(
      (l) => l.flash_on_page_change,
      (ref) => ref.watch(flashOnPageChangeStateProvider),
    ),
  ];
  return [
    _page(page, words: 'comic 漫画 만화'),
    _tab(page, display),
    _tab(page, pages),
    _tab(page, controls),
    _tab(page, chapters),
    row(
      display,
      (l) => l.reading_mode_manga,
      words: 'default direction right left rtl ltr paged 方向 默认 阅读模式',
    ),
    row(
      display,
      (l) => l.reading_mode_strips,
      words: 'default webtoon manhwa manhua vertical 条漫 长条 默认',
    ),
    row(display, (l) => l.scale_type, words: 'fit zoom 缩放'),
    row(display, (l) => l.background_color, words: '背景色'),
    row(display, (l) => l.fullscreen, words: '全屏 全画面 전체 화면'),
    if (readerOrientationSupported)
      row(
        display,
        (l) => l.reader_orientation,
        words: 'rotate landscape portrait 横屏 旋转 向き 회전',
      ),
    if (ScreenBrightness.isSupported)
      row(display, (l) => l.screen_brightness, words: '亮度 明るさ 밝기'),
    row(display, (l) => l.show_page_number),
    row(display, (l) => l.keep_screen_on, words: 'sleep awake 常亮 息屏 スリープ'),
    row(display, (l) => l.animate_page_transitions, words: '动画'),
    row(display, (l) => l.double_tap, words: 'zoom panel guided view 双击 分镜 コマ'),
    row(display, (l) => l.double_tap_animation_speed, words: '双击'),
    _group(page, flash, tab: display, words: 'e-ink oled 闪烁'),
    row(display, (l) => l.flash_on_page_change, group: flash),
    row(display, (l) => l.flash_color, group: flash, needs: needsFlash),
    row(display, (l) => l.flash_frequency, group: flash, needs: needsFlash),
    row(display, (l) => l.flash_length, group: flash, needs: needsFlash),
    row(pages, (l) => l.crop_borders, words: 'margins 裁边 白边 余白'),
    row(pages, (l) => l.sharpen_pages, words: 'blurry scan upscale 锐化 模糊'),
    row(pages, (l) => l.navigate_to_pan, words: 'zoom pan 平移 放大'),
    row(pages, (l) => l.page_preload_amount, words: 'preload cache 预加载'),
    _group(page, layout, tab: pages, words: 'double page spread 双页 見開き'),
    row(pages, (l) => l.split_wide_pages, group: layout, words: '分割 跨页'),
    row(
      pages,
      (l) => l.dual_page_invert,
      group: layout,
      needs: [
        SettingsNeed.on(
          (l) => l.split_wide_pages,
          (ref) => ref.watch(splitWidePagesStateProvider),
        ),
      ],
    ),
    row(
      pages,
      (l) => l.dual_page_rotate_to_fit,
      group: layout,
      words: 'rotate 旋转',
    ),
    row(
      pages,
      (l) => l.dual_page_rotate_to_fit_invert,
      group: layout,
      needs: [
        SettingsNeed.on(
          (l) => l.dual_page_rotate_to_fit,
          (ref) => ref.watch(dualPageRotateToFitStateProvider),
        ),
      ],
    ),
    row(pages, (l) => l.double_page_single_first_page, group: layout),
    row(pages, (l) => l.double_page_auto, group: layout, words: 'landscape'),
    row(pages, (l) => l.landscape_zoom, group: layout, words: '横屏'),
    row(
      pages,
      (l) => l.zoom_start_position,
      group: layout,
      needs: [
        SettingsNeed.on(
          (l) => l.landscape_zoom,
          (ref) => ref.watch(landscapeZoomStateProvider),
        ),
      ],
    ),
    _group(page, webtoon, tab: pages, words: 'long strip 条漫 長条'),
    row(pages, (l) => l.webtoon_disable_zoom_out, group: webtoon),
    row(pages, (l) => l.webtoon_double_tap_zoom_enabled, group: webtoon),
    row(pages, (l) => l.show_page_gaps, group: webtoon, words: '间距'),
    row(pages, (l) => l.webtoon_side_padding, group: webtoon, words: '边距'),
    row(
      controls,
      (l) => l.use_page_tap_zones,
      words: 'tap zones touch 点按 翻页 タップ',
    ),
    row(controls, (l) => l.navigation_layout, words: 'tap zones layout'),
    row(controls, (l) => l.tapping_inversion, words: 'invert swap 反转'),
    row(controls, (l) => l.reader_hide_threshold, words: 'menu toolbar 菜单'),
    row(controls, (l) => l.show_navigation_overlay_on_start),
    if (VolumeKeys.isSupported) ...[
      row(controls, (l) => l.volume_keys_paging, words: 'buttons 音量键 音量ボタン'),
      row(
        controls,
        (l) => l.volume_keys_inverted,
        needs: [
          SettingsNeed.on(
            (l) => l.volume_keys_paging,
            (ref) => ref.watch(volumeKeysPagingStateProvider),
          ),
        ],
      ),
    ],
    _group(page, reading, tab: chapters),
    row(chapters, (l) => l.skip_read_chapters, group: reading, words: '跳过'),
    row(chapters, (l) => l.skip_filtered_chapters, group: reading),
    row(chapters, (l) => l.skip_duplicate_chapters, group: reading),
    row(chapters, (l) => l.mark_duplicate_chapters_read, group: reading),
    row(chapters, (l) => l.warn_missing_chapters, group: reading),
    _group(page, swipe, tab: chapters, words: 'gesture 滑动 手势'),
    row(chapters, (l) => l.chapter_swipe_start, group: swipe),
    row(chapters, (l) => l.chapter_swipe_end, group: swipe),
  ];
}

List<SettingsEntry> _novelReader() {
  const page = SettingsPage.novelReader;
  SettingsEntry row(
    SettingsTab tab,
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(
    page,
    title,
    tab: tab,
    group: group,
    words: words,
    needs: needs,
  );
  const look = SettingsTab.bookPage;
  const screen = SettingsTab.bookControls;
  const aloud = SettingsTab.readAloud;
  const lookUp = SettingsTab.lookUp;
  String layout(AppLocalizations l) => l.book_layout;
  String dictionaries(AppLocalizations l) => l.book_dictionaries;
  String translation(AppLocalizations l) => l.book_lookup_translation;
  String ask(AppLocalizations l) => l.ask_ai;
  String card(AppLocalizations l) => l.book_lookup_card_settings;
  bool view(WidgetRef ref, String view) {
    final o = ref.watch(bookReaderOptionsProvider);
    return o.bookView == view || o.webView == view;
  }

  final needsPaged = [
    SettingsNeed.value(
      (l) => l.book_view_books,
      (l) => l.book_view_pages,
      (ref) => view(ref, 'paged'),
    ),
  ];
  SettingsEntry under(SettingsText title, {String words = ''}) => SettingsEntry(
    page,
    title,
    tab: lookUp,
    group: ask,
    words: words,
    opener: (l) => l.ask_who_answers,
  );
  return [
    _page(page, words: 'novel book epub 小说 小説 소설'),
    _tab(page, look, words: 'font size theme night sepia 字号 主题 文字サイズ 글자 크기'),
    _tab(page, screen),
    if (page.tabs.contains(aloud))
      _tab(page, aloud, words: 'tts speech voice 朗读 听书 読み上げ 음성'),
    _tab(page, lookUp, words: 'dictionary translate 查词 翻译 辞書 사전'),
    if (hasWebView) ...[
      row(look, (l) => l.book_font, words: 'typeface 字体 フォント 글꼴'),
      row(look, (l) => l.book_font_zh, words: 'chinese 中文字体'),
      row(look, (l) => l.book_view_books, words: 'scroll pages 翻页 滚动'),
      row(look, (l) => l.book_view_web, words: 'scroll pages 网络小说'),
      row(
        look,
        (l) => l.book_stop_at_chapter_ends,
        needs: [
          SettingsNeed.value(
            (l) => l.book_view_books,
            (l) => l.book_view_scroll,
            (ref) => view(ref, 'scrolled'),
          ),
        ],
      ),
      row(
        look,
        (l) => l.book_page_turn,
        words: 'animation curl 翻页动画',
        needs: needsPaged,
      ),
      row(look, (l) => l.book_two_pages, words: 'spread 双页', needs: needsPaged),
      row(look, (l) => l.book_taps, words: 'tap zones 点按', needs: needsPaged),
      SettingsEntry(page, layout, tab: look, words: 'spacing margins 版式'),
      row(
        look,
        (l) => l.book_translate_paragraphs,
        words: 'translation bilingual 翻译 对照 翻訳 번역',
      ),
      row(look, (l) => l.book_line_spacing, group: layout, words: '行距'),
      row(look, (l) => l.book_margins, group: layout, words: '页边距'),
      row(look, (l) => l.book_line_length, group: layout, words: 'width 行宽'),
      row(look, (l) => l.book_character_spacing, group: layout, words: '字距'),
      row(look, (l) => l.book_word_spacing, group: layout, words: '词距'),
      row(look, (l) => l.book_paragraphs, words: 'indent 段落 缩进'),
      row(look, (l) => l.book_justify, words: '对齐'),
      row(look, (l) => l.book_hyphenate, words: '断字'),
      row(look, (l) => l.book_bold, words: '加粗'),
      row(look, (l) => l.book_publisher_styles, words: '出版社样式'),
      row(look, (l) => l.book_vertical_text, words: '竖排 直排 縦書き'),
      row(look, (l) => l.book_horizontal_text, words: '横排'),
      row(look, (l) => l.book_line_guide, words: 'ruler 尺'),
      row(look, (l) => l.book_status_line, words: 'progress 状态栏 进度'),
      row(look, (l) => l.book_show_place),
      row(look, (l) => l.book_show_pages_left),
      row(look, (l) => l.book_show_time_left),
      row(look, (l) => l.book_show_percent),
    ] else ...[
      _group(page, (l) => l.theme, tab: look, words: 'night 主题'),
      _group(page, (l) => l.text_align, tab: look, words: '对齐'),
      _group(page, (l) => l.display, tab: look),
      row(look, (l) => l.font_size, words: '字号'),
      row(look, (l) => l.padding, words: '边距'),
      row(look, (l) => l.line_height, words: '行距'),
      _group(page, (l) => l.font, tab: look, words: '字体'),
      _group(page, (l) => l.reading_mode, tab: look, words: 'scroll 翻页'),
      SettingsEntry(
        page,
        (l) => l.page_mode,
        tab: look,
        group: (l) => l.page_mode,
        isGroup: true,
        needs: [
          SettingsNeed.value(
            (l) => l.reading_mode,
            (l) => l.reading_mode_left_to_right,
            (ref) => ref.watch(novelPagedByDefaultStateProvider),
          ),
        ],
      ),
    ],
    if (readerOrientationSupported)
      row(
        screen,
        (l) => l.reader_orientation,
        words: 'rotate landscape portrait 横屏 旋转 向き 회전',
      ),
    if (ScreenBrightness.isSupported)
      row(screen, (l) => l.screen_brightness, words: '亮度 明るさ 밝기'),
    row(screen, (l) => l.keep_screen_on, words: 'sleep awake 常亮 息屏'),
    if (isMobile) row(screen, (l) => l.fullscreen, words: '全屏'),
    if (!hasWebView) ...[
      row(screen, (l) => l.show_scroll_percentage, words: 'progress 进度'),
      row(screen, (l) => l.remove_extra_paragraph_spacing, words: '段落'),
      row(screen, (l) => l.use_page_tap_zones, words: 'tap zones 点按'),
    ],
    if (VolumeKeys.isSupported) ...[
      row(screen, (l) => l.volume_keys_paging, words: 'buttons 音量键'),
      row(
        screen,
        (l) => l.volume_keys_inverted,
        needs: [
          SettingsNeed.on(
            (l) => l.volume_keys_paging,
            (ref) => ref.watch(volumeKeysPagingStateProvider),
          ),
        ],
      ),
    ],
    if (page.tabs.contains(aloud)) ...[
      row(aloud, (l) => l.book_voice, words: 'tts speaker 嗓音 声音 声 목소리'),
      row(
        aloud,
        (l) => l.tts_dialogue_voice,
        words: 'quotes speech 对话 引号 会話 대화',
      ),
      row(aloud, (l) => l.tts_speed, words: 'rate 语速 速度'),
      row(aloud, (l) => l.tts_pitch, words: '音调 音高'),
      row(aloud, (l) => l.tts_read_on, words: 'next chapter 连续'),
      row(aloud, (l) => l.tts_language, words: 'language 语言 言語 언어'),
    ],
    _group(
      page,
      dictionaries,
      tab: lookUp,
      words: 'dictionary order offline download 词典 顺序 离线 辞書 사전',
    ),
    row(
      lookUp,
      (l) => l.book_dictionary_en,
      group: dictionaries,
      words: 'english 英语词典 英和',
    ),
    row(
      lookUp,
      (l) => l.book_dictionary_zh,
      group: dictionaries,
      words: 'chinese 中文词典',
    ),
    if (dictionaryGroups['other']!.where(availableHere).length > 1)
      row(lookUp, (l) => l.book_dictionary_other, group: dictionaries),
    _group(page, translation, tab: lookUp),
    row(
      lookUp,
      (l) => l.book_translator,
      group: translation,
      words: 'translate 翻译 翻訳 번역',
    ),
    row(
      lookUp,
      (l) => l.book_translate_into,
      group: translation,
      words: 'language 语言',
    ),
    row(lookUp, (l) => l.book_second_language, group: translation),
    _group(
      page,
      ask,
      tab: lookUp,
      words: 'chatgpt gemini claude model 人工智能 大模型 人工知能 인공지능',
    ),
    row(
      lookUp,
      (l) => l.ask_who_answers,
      group: ask,
      words: 'service api key address 密钥 キー 키',
    ),
    // These are on Ask AI's own page, which that row opens.
    under((l) => l.ask_add_service, words: 'api key address 密钥 キー 키'),
    under((l) => l.ask_language, words: 'answer 语言 言語'),
    under((l) => l.ask_length, words: 'short long answer 长度'),
    under((l) => l.ask_at_once),
    if (isIOS)
      under(
        (l) => l.ask_device_stand_in,
        words: 'offline fallback apple intelligence 离线 オフライン 오프라인',
      ),
    under((l) => l.ask_questions_on_card, words: 'grammar own 问题 質問'),
    under((l) => l.ask_own_question),
    _group(page, card, tab: lookUp),
    row(
      lookUp,
      (l) => l.book_pronunciation,
      group: card,
      words: 'accent uk us 发音',
    ),
    row(lookUp, (l) => l.book_lookup_instant, group: card, words: '即时查词'),
    row(lookUp, (l) => l.book_lookup_edge, group: card, words: 'top bottom'),
    row(lookUp, (l) => l.anki_settings, words: 'flashcard 卡片 背单词 単語'),
    row(lookUp, (l) => l.anki_deck),
    row(lookUp, (l) => l.anki_note_type),
    row(lookUp, (l) => l.anki_front_field),
    row(lookUp, (l) => l.anki_back_field),
    if (isIOS) row(lookUp, (l) => l.anki_profile),
    if (isIOS || isDesktop) ...[
      row(lookUp, (l) => l.anki_button, words: 'one tap flashcard 一键 制卡'),
      row(lookUp, (l) => l.anki_word_audio, words: 'sound pronunciation 发音'),
      row(lookUp, (l) => l.anki_picture, words: 'screenshot image 图片 画像'),
    ],
  ];
}

List<SettingsEntry> _player() {
  const page = SettingsPage.player;
  SettingsEntry row(
    SettingsTab tab,
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
    bool isGroup = false,
  }) => SettingsEntry(
    page,
    title,
    tab: tab,
    group: group,
    words: words,
    needs: needs,
    isGroup: isGroup,
  );
  const playback = SettingsTab.playback;
  const subtitles = SettingsTab.subtitles;
  const audio = SettingsTab.audio;
  const screen = SettingsTab.screen;
  const comments = SettingsTab.comments;
  const advanced = SettingsTab.advanced;
  String openings(AppLocalizations l) => l.openings_endings;
  String episodes(AppLocalizations l) => l.episode_details;
  String appearance(AppLocalizations l) => l.subtitle_appearance;
  String decoding(AppLocalizations l) => l.video_decoding;
  String scripts(AppLocalizations l) => l.group_scripts;
  // With libass the style applies only while it is in use.
  final needsStyle = [
    SettingsNeed(
      (l) => l.override_ass_subtitles,
      (ref, _) =>
          !ref.watch(useLibassStateProvider) ||
          ref.watch(overrideAssSubtitlesStateProvider),
      (l) => l.settings_needs_on(l.override_ass_subtitles),
    ),
  ];
  return [
    _page(page, words: 'video anime 播放器 视频 プレーヤー 플레이어'),
    _tab(page, playback),
    _tab(page, subtitles, words: 'subtitle caption 字幕 자막'),
    _tab(page, audio, words: 'sound 声音 音声 오디오'),
    _tab(page, screen),
    _tab(page, comments, words: 'danmaku 弹幕 コメント 댓글'),
    _tab(page, advanced),
    if (isTv) row(playback, (l) => l.tv_player_beta),
    row(playback, (l) => l.default_playback_speed_length, words: '倍速'),
    row(
      playback,
      (l) => l.skip_back_forward_by,
      words:
          'double tap seek rewind fast seconds lock screen read aloud '
          '快进 快退 双击 锁屏',
    ),
    row(playback, (l) => l.skip_button_jumps, words: 'skip opening 片头'),
    row(playback, (l) => l.markEpisodeAsSeenSetting, words: 'watched 已看'),
    row(playback, (l) => l.autoplay_next, words: 'autoplay next episode 连播'),
    row(
      playback,
      (l) => l.autoplay_next_file,
      words: 'autoplay audiobook sound 有声书 连播',
    ),
    row(
      playback,
      (l) => l.scrub_pictures,
      words: 'preview thumbnail seek bar data 预览 缩略图',
    ),
    row(
      playback,
      (l) => l.skip_stream_ads,
      words: 'advertising advertisement commercial hls 广告 去广告',
    ),
    row(
      playback,
      (l) => l.auto_server,
      words: 'server switch fail buffering 换源 服务器',
    ),
    if (isMobile && !isTv)
      row(
        playback,
        (l) => l.mobile_data_quality,
        words: 'resolution 1080p 720p 480p cellular 流量 画质',
      ),
    _group(page, openings, tab: playback, words: 'intro outro 片头 片尾'),
    row(playback, (l) => l.enable_auto_skip, group: openings),
    row(playback, (l) => l.aniskip, group: openings),
    row(playback, (l) => l.aniskip_button_timeout, group: openings),
    _group(page, episodes, tab: playback, words: '剧集 标题'),
    row(
      playback,
      (l) => l.web_episode_info,
      group: episodes,
      words: 'anilist anizip thumbnail air date airing next 剧集 标题 图片',
    ),
    row(
      playback,
      (l) => l.blur_unwatched_pictures,
      group: episodes,
      words: 'spoiler thumbnail hide 剧透 模糊',
    ),
    row(
      subtitles,
      (l) => l.default_subtitle_language,
      words: 'language caption 语言 字幕',
    ),
    row(subtitles, (l) => l.subtitles_on_by_default, words: 'caption 字幕'),
    row(subtitles, (l) => l.use_libass, words: 'ass ssa 字幕'),
    row(
      subtitles,
      (l) => l.subtitle_by_itself,
      words: 'search online automatic download 字幕 自动',
    ),
    _group(
      page,
      (l) => l.subtitle_keys,
      tab: subtitles,
      words: 'search online api subdl assrt jimaku 密钥 字幕',
    ),
    row(
      subtitles,
      (_) => 'SubDL',
      group: (l) => l.subtitle_keys,
      words: 'key api subtitle 密钥',
    ),
    row(
      subtitles,
      (_) => 'assrt.net',
      group: (l) => l.subtitle_keys,
      words: 'key api subtitle 密钥 射手',
    ),
    row(
      subtitles,
      (_) => 'Jimaku',
      group: (l) => l.subtitle_keys,
      words: 'key api subtitle japanese 密钥',
    ),
    _group(page, appearance, tab: subtitles, words: 'style color 字幕样式'),
    row(
      subtitles,
      (l) => l.override_ass_subtitles,
      group: appearance,
      needs: [
        SettingsNeed.on(
          (l) => l.use_libass,
          (ref) => ref.watch(useLibassStateProvider),
        ),
      ],
    ),
    row(subtitles, (l) => l.font, group: appearance, needs: needsStyle),
    row(
      subtitles,
      (l) => l.font_size,
      group: appearance,
      words: '字号',
      needs: needsStyle,
    ),
    row(subtitles, (l) => l.color, group: appearance, needs: needsStyle),
    row(audio, (l) => l.audio_preferred_languages, words: 'language 语言'),
    row(audio, (l) => l.enable_audio_pitch_correction, words: '变调'),
    row(audio, (l) => l.audio_channels, words: 'mono stereo 声道'),
    if (isDesktop) row(audio, (l) => l.volume_boost_cap, words: '音量'),
    row(audio, (l) => l.audio_delay, words: 'sync 延迟'),
    row(screen, (l) => l.full_screen_player, words: '全屏'),
    if (!isDesktop && !isTv)
      row(
        screen,
        (l) => l.forceLandscapeMode,
        words: 'orientation rotate landscape 横屏 旋转 向き 회전',
      ),
    row(screen, (l) => l.remember_player_volume, words: '音量'),
    if (isMobile && !isTv) ...[
      row(screen, (l) => l.pip_on_leave, words: 'picture in picture 画中画'),
      row(screen, (l) => l.keep_audio_in_background, words: 'lock 后台 锁屏'),
    ],
    if (!isDesktop && !isTv)
      row(screen, (l) => l.remember_player_brightness, words: '亮度'),
    row(comments, (l) => l.show_danmaku, words: 'danmaku comments 弹幕'),
    row(comments, (l) => l.danmaku_outline, words: '描边'),
    row(comments, (l) => l.color_opacity, words: 'transparency 透明度'),
    row(comments, (l) => l.danmaku_size, words: '字号 大小'),
    row(comments, (l) => l.speed, words: '速度'),
    row(comments, (l) => l.danmaku_area, words: '区域'),
    row(comments, (l) => l.danmaku_density, words: '密度'),
    row(comments, (l) => l.danmaku_hide_spam, words: '过滤 屏蔽'),
    row(comments, (l) => l.bold, words: '加粗'),
    row(comments, (l) => l.danmaku_white, words: '白色'),
    _group(page, (l) => l.danmaku_hide_types, tab: comments, words: '屏蔽'),
    row(
      advanced,
      (l) => l.stream_stats,
      words: 'statistics codec fps dropped frames speed 码率 丢帧',
    ),
    _group(page, decoding, tab: advanced, words: 'codec 解码 硬解'),
    row(advanced, (l) => l.enable_hardware_accel, group: decoding),
    row(advanced, (l) => l.hwdec, group: decoding, words: '硬解'),
    if (isAndroid) row(advanced, (l) => l.enable_gpu_next, group: decoding),
    row(advanced, (l) => l.debanding, group: decoding),
    row(advanced, (l) => l.use_yuv420p, group: decoding),
    _group(page, scripts, tab: advanced, words: 'mpv lua 脚本'),
    row(advanced, (l) => l.custom_buttons, group: scripts, words: 'lua 按钮'),
    row(advanced, (l) => l.enable_mpv, group: scripts, words: 'config'),
    row(advanced, (l) => l.mpv_redownload, group: scripts),
  ];
}

List<SettingsEntry> _downloads() {
  const page = SettingsPage.downloads;
  SettingsEntry row(
    SettingsTab tab,
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(
    page,
    title,
    tab: tab,
    group: group,
    words: words,
    needs: needs,
  );
  const downloads = SettingsTab.downloads;
  const folders = SettingsTab.localFolders;
  const storage = SettingsTab.storage;
  String auto(AppLocalizations l) => l.auto_download;
  String queue(AppLocalizations l) => l.download_queue;
  String limits(AppLocalizations l) => l.download_limits;
  final atHours = [
    SettingsNeed.on(
      (l) => l.download_hours_only,
      (ref) => ref.watch(downloadHoursStateProvider).only,
    ),
  ];
  String cleanup(AppLocalizations l) => l.group_cleanup;
  final needsDelete = [
    SettingsNeed.on(
      (l) => l.delete_download_after_reading,
      (ref) => ref.watch(deleteDownloadAfterReadingStateProvider),
    ),
  ];
  final needsCategories = [
    SettingsNeed.on(
      (l) => l.download_new_chapters,
      (ref) => ref.watch(downloadNewChaptersStateProvider),
    ),
    SettingsNeed(
      (l) => l.download_new_chapters,
      (_, _) => categoryRepository.getAll().isNotEmpty,
      (l) => l.settings_needs_categories,
    ),
  ];
  return [
    _page(page, words: 'offline 下载 ダウンロード 다운로드'),
    _tab(page, downloads),
    _tab(page, folders, words: 'import files 导入'),
    _tab(page, storage, words: 'cache space 缓存 空间 容量 저장'),
    row(downloads, (l) => l.download_location, words: 'folder path 位置 路径'),
    row(
      downloads,
      (l) => l.only_on_wifi,
      words: 'wi-fi wifi cellular data 流量 蜂窝 モバイル 데이터',
    ),
    row(downloads, (l) => l.keep_screen_on_while_downloading, words: '常亮'),
    row(downloads, (l) => l.download_video_quality, words: 'resolution 画质'),
    row(downloads, (l) => l.save_as_cbz_archive, words: 'zip archive'),
    row(downloads, (l) => l.include_danmaku, words: 'comments 弹幕'),
    row(downloads, (l) => l.delete_download_after_reading, words: '看完删除'),
    row(downloads, (l) => l.delete_after_reading_slot, needs: needsDelete),
    row(
      downloads,
      (l) => l.delete_bookmarked_after_reading,
      needs: needsDelete,
    ),
    _group(page, auto, tab: downloads, words: '自动下载'),
    row(downloads, (l) => l.download_new_chapters, group: auto),
    row(
      downloads,
      (l) => l.download_new_chapters_included,
      group: auto,
      needs: needsCategories,
    ),
    row(
      downloads,
      (l) => l.download_new_chapters_excluded,
      group: auto,
      needs: needsCategories,
    ),
    row(downloads, (l) => l.download_ahead, group: auto, words: '预下载'),
    row(downloads, (l) => l.download_ahead_watching, group: auto),
    _group(page, limits, tab: downloads, words: '限制 上限'),
    row(
      downloads,
      (l) => l.download_room,
      group: limits,
      words: 'storage space size gb 空间 容量 上限',
    ),
    row(
      downloads,
      (l) => l.download_hours_only,
      group: limits,
      words: 'time schedule night 时间 时段 夜间',
    ),
    row(downloads, (l) => l.download_hours_from, group: limits, needs: atHours),
    row(downloads, (l) => l.download_hours_to, group: limits, needs: atHours),
    _group(page, queue, tab: downloads, words: '队列'),
    row(downloads, (l) => l.allow_concurrent_downloads, group: queue),
    row(
      downloads,
      (l) => l.concurrent_downloads,
      group: queue,
      needs: [
        SettingsNeed.on(
          (l) => l.allow_concurrent_downloads,
          (ref) => ref.watch(allowConcurrentDownloadsStateProvider),
        ),
      ],
    ),
    row(downloads, (l) => l.download_delay, group: queue, words: '间隔'),
    row(folders, (l) => l.add_new_books_to, words: 'books 书 导入'),
    row(folders, (l) => l.add_local_folder, words: 'import folder 导入'),
    row(folders, (l) => l.rescan_local_folder, words: 'refresh scan 扫描'),
    row(folders, (l) => l.local_folder_structure, words: 'layout 结构'),
    row(
      storage,
      (l) => l.downloads,
      words: 'size space series queue manage delete read watched 占用 空间 队列',
    ),
    row(
      storage,
      (l) => l.clear_cache,
      words: 'chapter episode cover cache space storage 章节 剧集 封面 缓存 空间',
    ),
    row(storage, (l) => l.delete_all_downloads, words: 'space storage 空间'),
    _group(page, cleanup, tab: storage, words: 'delete remove 清理 删除'),
    row(storage, (l) => l.clean_database, group: cleanup),
    row(storage, (l) => l.clear_library, group: cleanup),
    row(storage, (l) => l.clear_local_library, group: cleanup),
  ];
}

const _syncComputer = SettingsNeed(
  _deviceSync,
  _hasSyncComputer,
  _needsSyncComputer,
  tab: SettingsTab.sync,
);
String _deviceSync(AppLocalizations l) => l.sync_pair_with;
bool _hasSyncComputer(WidgetRef ref, BuildContext context) =>
    ref.watch(synchingProvider(syncId: 1)).hostFingerprint != null;
String _needsSyncComputer(AppLocalizations l) => l.settings_needs_sync_computer;

List<SettingsEntry> _backup() {
  const page = SettingsPage.backup;
  SettingsEntry row(
    SettingsTab tab,
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(
    page,
    title,
    tab: tab,
    group: group,
    words: words,
    needs: needs,
  );
  const backup = SettingsTab.backup;
  const sync = SettingsTab.sync;
  String restore(AppLocalizations l) => l.backup_and_restore;
  final paired = SettingsNeed(
    _deviceSync,
    (ref, _) => ref.watch(synchingProvider(syncId: 1)).isConnected,
    (l) => l.settings_needs_paired,
    tab: sync,
  );
  final storage = SettingsNeed(
    (l) => 'WebDAV',
    (ref, _) => ref.watch(synchingProvider(syncId: 1)).storage != null,
    (l) => l.settings_needs_on('WebDAV'),
    tab: sync,
  );
  // The ways to set it up are the page itself until one is.
  final unpaired = SettingsNeed(
    (l) => l.sync_other_way,
    (ref, _) => !ref.watch(synchingProvider(syncId: 1)).isConnected,
    (l) => l.sync_other_way,
    tab: sync,
  );
  return [
    _page(page, words: 'backup export restore import 备份 恢复 백업'),
    _tab(page, backup, words: 'export restore import 备份 恢复'),
    _tab(page, sync, words: 'devices 同步 同期 동기화'),
    _group(page, restore, tab: backup),
    row(
      backup,
      (l) => l.back_up_now,
      group: restore,
      words: 'create backup export 导出 创建备份',
    ),
    row(backup, (l) => l.restore_backup, group: restore, words: 'import 导入'),
    row(
      backup,
      (l) => l.roll_back_last_change,
      group: restore,
      words: 'undo 撤销',
      needs: [
        SettingsNeed(
          (l) => l.restore_backup,
          (ref, _) =>
              ref.watch(lastLibrarySnapshotProvider).asData?.value.isNotEmpty ??
              false,
          (l) => l.settings_needs_change,
        ),
      ],
    ),
    row(backup, (l) => l.backup_frequency, group: restore, words: 'auto 自动'),
    if (!isIOS) row(backup, (l) => l.backup_location, group: restore),
    row(backup, (l) => l.encrypt_backups, group: restore, words: 'password 密码'),
    row(backup, (l) => l.compression_level, group: restore),
    SettingsEntry(
      page,
      (l) => l.sync_backups_title,
      tab: backup,
      group: (l) => l.sync_backups_title,
      isGroup: true,
      words: 'sync computer restore 同步 备份',
      needs: const [_syncComputer],
    ),
    row(
      backup,
      (l) => l.backup_copy_to_sync,
      group: (l) => l.sync_backups_title,
      words: 'auto upload 自动备份',
      needs: const [_syncComputer],
    ),
    row(
      sync,
      (l) => l.sync_pair_with,
      words: 'pair qr host server 配对 服务器',
      needs: [unpaired],
    ),
    // The page names the device, which a search can't: the row above it, the
    // same words everywhere, is the one shown.
    SettingsEntry(
      page,
      (l) => l.sync_let_others('other'),
      tab: sync,
      words: 'host pair 主机 配对',
      needs: [unpaired],
      opener: (l) => l.sync_pair_with,
    ),
    row(
      sync,
      (l) => 'WebDAV',
      words: 'nextcloud nas cloud storage 网盘 云 存储',
      needs: [unpaired],
    ),
    row(sync, (l) => l.webdav_change, words: 'webdav', needs: [storage]),
    if (GoogleClient.of(isIos: isIOS) != null) ...[
      row(
        sync,
        (l) => 'Google Drive',
        words: 'cloud storage 谷歌 云 存储',
        needs: [unpaired],
      ),
      row(
        sync,
        (l) => l.drive_sign_in_again,
        words: 'google',
        needs: [storage],
      ),
    ],
    row(sync, (l) => l.sync_other_way, words: 'webdav pair', needs: [paired]),
    row(sync, (l) => l.stop_syncing, needs: [storage]),
    row(sync, (l) => l.books_too, words: 'epub txt 书', needs: [storage]),
    row(sync, (l) => l.books_wifi_only, words: 'epub txt 书', needs: [storage]),
    row(sync, (l) => l.sync_on, words: 'enable 启用', needs: [paired]),
    row(sync, (l) => l.sync_auto, words: 'auto sync 自动同步', needs: [paired]),
    row(sync, (l) => l.sync_devices, words: 'pair unpair 设备', needs: [paired]),
  ];
}

List<SettingsEntry> _sources() {
  const page = SettingsPage.sources;
  SettingsEntry row(
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
    String? route,
    bool Function(WidgetRef)? visible,
  }) => SettingsEntry(
    page,
    title,
    group: group,
    words: words,
    needs: needs,
    route: route,
    visible: visible,
  );
  String extensions(AppLocalizations l) => l.extensions;
  String globalSearch(AppLocalizations l) => l.global_search;
  String nsfw(AppLocalizations l) => l.nsfw_sources;
  String maintenance(AppLocalizations l) => l.group_library_maintenance;
  String network(AppLocalizations l) => l.group_network;
  String cleanup(AppLocalizations l) => l.group_cleanup;
  const server = '/extensionServer';
  return [
    _page(page, words: 'extensions repository browse 扩展 源 拡張機能 확장'),
    _group(page, extensions, words: '扩展'),
    if (isTv) row((l) => l.anime_only_beta),
    row(
      (l) => l.manage_repositories,
      group: extensions,
      // Older names of this page are searched too.
      words:
          'manage manga anime novel extensions repository repo urls '
          '漫画扩展仓库 动画扩展仓库 小说扩展仓库 '
          'マンガ拡張機能リポジトリ アニメ拡張機能リポジトリ 小説拡張機能リポジトリ '
          '만화 애니 소설 확장 프로그램 저장소',
    ),
    row(
      (l) => l.source_check_title,
      group: extensions,
      words: 'broken health test dead 检查 失效 確認 확인',
    ),
    row(
      (l) => l.check_for_extension_updates,
      group: extensions,
      words: 'update 更新',
    ),
    row(
      (l) => l.auto_extensions_updates,
      group: extensions,
      words: 'update 自动更新',
      needs: [
        SettingsNeed.on(
          (l) => l.check_for_extension_updates,
          (ref) => ref.watch(checkForExtensionsUpdateStateProvider),
        ),
      ],
    ),
    row((l) => l.developer_mode, group: extensions, words: '开发者'),
    _group(page, globalSearch, words: '搜索'),
    row((l) => l.only_include_pinned_sources, group: globalSearch),
    _group(page, nsfw, words: 'adult 18+ 成人'),
    row((l) => l.nsfw_sources_show, group: nsfw, words: 'adult 18+ 成人'),
    _group(page, maintenance, words: '书架 维护'),
    row((l) => l.sourceless_title, group: maintenance, words: '缺失'),
    row(
      (l) => l.merge_manga_title,
      group: maintenance,
      words: 'duplicate 重复 合并',
    ),
    row((l) => l.delete_source_title, group: maintenance, words: 'remove 删除'),
    _group(page, network, words: 'proxy dns cloudflare 网络 代理'),
    row((l) => l.dns_over_https, group: network, words: 'doh dns proxy 代理'),
    row(
      (l) => l.dns_provider,
      group: network,
      words: 'custom url doh 1.1.1.1',
      needs: [
        SettingsNeed.on(
          (l) => l.dns_over_https,
          (ref) => ref.watch(doHProviderStateProvider).enabled,
        ),
      ],
    ),
    row((l) => l.default_user_agent, group: network, words: 'ua 浏览器标识'),
    row(
      (l) => l.cloudflare_bypass_proxy,
      group: network,
      words: 'proxy flaresolverr 代理 验证',
    ),
    if (isLinux) row((l) => l.external_browser, group: network),
    _group(page, cleanup),
    row((l) => l.clear_all_sources, group: cleanup, words: '删除 清空'),
    if (!isAndroid && mihonRuntimeAvailable) ...[
      row(
        (l) => l.android_proxy_server_mihon,
        group: extensions,
        words: 'mihon tachiyomi java apk',
      ),
      SettingsEntry(
        page,
        (l) => l.mihon_proxy_server,
        group: (l) => l.mihon_proxy_server,
        route: server,
        isGroup: true,
      ),
      row((l) => l.install_location, route: server),
      row((l) => l.detect_files_in_selected_folder, route: server),
      row((l) => l.set_proxy_address, route: server, words: 'proxy 代理'),
    ],
  ];
}

List<SettingsEntry> _tracking() {
  const page = SettingsPage.tracking;
  SettingsEntry row(
    SettingsText title, {
    SettingsText? group,
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(page, title, group: group, words: words, needs: needs);
  String services(AppLocalizations l) => l.services;
  String device(AppLocalizations l) => l.on_this_device;
  String discord(AppLocalizations l) => l.group_discord;
  final needsRpc = [
    SettingsNeed.on(
      (l) => l.enable_discord_rpc,
      (ref) => ref.watch(enableDiscordRpcStateProvider),
    ),
  ];
  return [
    _page(page, words: 'anilist myanimelist mal kitsu simkl trakt 追踪 トラッキング'),
    row((l) => l.updateProgressAfterReading, words: 'sync progress 进度'),
    _group(page, services, words: 'login account 账号 anilist mal'),
    _group(page, device),
    row((l) => l.local_tracking, group: device),
    row((l) => l.manage_trackers, words: 'account 账号'),
    if (isDesktop) ...[
      _group(page, discord),
      row((l) => l.enable_discord_rpc, group: discord),
      row((l) => l.hide_discord_rpc_incognito, group: discord, needs: needsRpc),
      row(
        (l) => l.rpc_show_reading_watching_progress,
        group: discord,
        needs: needsRpc,
      ),
      row((l) => l.rpc_show_title, group: discord, needs: needsRpc),
      row((l) => l.rpc_show_cover_image, group: discord, needs: needsRpc),
    ],
  ];
}

List<SettingsEntry> _learning() {
  const page = SettingsPage.learning;
  SettingsEntry row(SettingsText title, SettingsText group, String words) =>
      SettingsEntry(page, title, group: group, words: words);
  String videos(AppLocalizations l) => l.learning_videos;
  String manga(AppLocalizations l) => l.manga;
  String books(AppLocalizations l) => l.learning_books;
  String words(AppLocalizations l) => l.learning_words;
  return [
    _page(page, words: 'learn language study 学习 语言 学習 語学 학습 언어'),
    _group(page, videos, words: 'subtitle 字幕 자막'),
    row(
      (l) => l.learning_tap_word,
      videos,
      'subtitle dictionary look up 字幕 查词 辞書 자막 사전',
    ),
    row(
      (l) => l.learning_line_buttons,
      videos,
      'subtitle repeat again 字幕 重听 跟读 繰り返し 반복',
    ),
    row(
      (l) => l.learning_hidden_line,
      videos,
      'subtitle blur cover 字幕 模糊 听力 자막',
    ),
    row(
      (l) => l.learning_second_subtitle,
      videos,
      'dual bilingual two 双语 字幕 二か国語 이중 자막',
    ),
    row(
      (l) => l.learning_plain_subtitles,
      videos,
      'sdh hearing impaired speaker 听障 字幕',
    ),
    row(
      (l) => l.learning_hold_bubble,
      manga,
      'ocr dictionary look up speech 漫画 识别 查词 吹き出し 말풍선',
    ),
    SettingsEntry(
      page,
      (l) => l.learning_picture_reader,
      group: manga,
      words: 'ocr google lens vision 识别 文字認識',
      visible: (ref) => ref.watch(deviceReadsPicturesProvider).value ?? false,
    ),
    row((l) => l.learning_hard_words, books, 'gloss word wise 生词 注释 ルビ 뜻'),
    row(
      (l) => l.learning_story,
      books,
      'ai recap character summary 前情 人物 あらすじ 줄거리',
    ),
    row(
      (l) => l.book_dictionaries,
      words,
      'dictionary order offline voice 词典 辞書 사전',
    ),
    row((l) => l.book_lookup, words, 'dictionary translate 词典 翻译 辞書 사전'),
    row((l) => l.anki_settings, words, 'anki flashcard 卡片'),
    // These stand on the dictionaries' own page.
    for (final (title, about) in <(SettingsText, String)>[
      ((l) => l.dictionary_add, 'yomitan import own zip 导入 辞書 追加 사전'),
      ((l) => l.dictionary_anki_deck, 'anki deck 牌组 デッキ 덱'),
      ((l) => l.dictionary_ranks, 'frequency rank top 词频 頻度 빈도'),
    ])
      SettingsEntry(
        page,
        title,
        group: (l) => l.book_dictionaries,
        route: '/dictionaries',
        words: about,
      ),
  ];
}

List<SettingsEntry> _security() {
  const page = SettingsPage.security;
  SettingsEntry row(
    SettingsText title, {
    String words = '',
    List<SettingsNeed> needs = const [],
  }) => SettingsEntry(page, title, words: words, needs: needs);
  return [
    if (!isLinux) ...[
      _page(page, words: 'lock privacy face id password 锁 密码 ロック 잠금'),
      row(
        (l) => l.app_lock,
        words: 'lock face id touch password biometric 指纹 密码 面容',
      ),
      row(
        (l) => l.app_lock_delay,
        words: 'lock 锁定',
        needs: [
          SettingsNeed.on(
            (l) => l.app_lock,
            (ref) => ref.watch(appLockEnabledStateProvider),
          ),
        ],
      ),
      if (isMobile) ...[
        row((l) => l.secure_screen, words: 'screenshot privacy 截图 隐私'),
        row((l) => l.hide_notification_content, words: 'privacy 通知'),
      ],
    ],
  ];
}

List<SettingsEntry> _about() {
  const page = SettingsPage.about;
  SettingsEntry row(
    SettingsText title, {
    SettingsText? group,
    String words = '',
  }) => SettingsEntry(page, title, group: group, words: words);
  String updates(AppLocalizations l) => l.updates;
  String diagnostics(AppLocalizations l) => l.group_diagnostics;
  String advanced(AppLocalizations l) => l.advanced;
  return [
    _page(page, words: 'version 版本 バージョン 버전'),
    _group(page, updates),
    row((l) => l.check_for_app_updates, group: updates, words: 'update 更新'),
    row((l) => l.check_for_update, group: updates, words: 'update 更新'),
    row((l) => l.release_notes, group: updates, words: 'changelog 更新日志'),
    _group(page, diagnostics),
    row((l) => l.error_reports, group: diagnostics, words: 'crash bug 崩溃'),
    row((l) => l.logs_on, group: diagnostics, words: 'log 日志'),
    row((l) => l.share_app_logs, group: diagnostics, words: 'log 日志'),
    row((l) => l.open_source_licenses, words: 'license 许可'),
    _group(page, advanced),
    row((l) => l.memory_overlay, group: advanced, words: 'ram 内存'),
    row((l) => l.onboarding_replay, group: advanced, words: 'welcome 欢迎'),
  ];
}
