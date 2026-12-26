// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get library => 'ライブラリ';

  @override
  String get updates => '更新';

  @override
  String get history => '履歴';

  @override
  String get browse => 'ブラウズ';

  @override
  String get more => 'その他';

  @override
  String get show_more => 'もっと見る';

  @override
  String get show_less => '閉じる';

  @override
  String get open_random_entry => 'ランダムに開く';

  @override
  String get import => 'インポート';

  @override
  String get open_video_files => '動画ファイルを開く';

  @override
  String get filter => 'フィルター';

  @override
  String get ignore_filters => 'フィルターを無視';

  @override
  String get downloaded => 'ダウンロード済み';

  @override
  String get unread => '未読';

  @override
  String get unwatched => '未視聴';

  @override
  String get started => '開始済み';

  @override
  String get bookmarked => 'ブックマーク済み';

  @override
  String get sort => '並び替え';

  @override
  String get alphabetically => 'アルファベット順';

  @override
  String get last_read => '最後に読んだ';

  @override
  String get last_watched => '最後に視聴';

  @override
  String get last_update_check => '最終更新確認';

  @override
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この作品のすべての$count個の$entryTypePluralをライブラリから削除しようとしています。',
      one: 'この作品の唯一の$entryTypeをライブラリから削除しようとしています。',
    );
    return '$_temp0\nこれにより、作品もライブラリから削除されます。\n\n注：ファイル自体は削除されません。';
  }

  @override
  String get chapter => 'チャプター';

  @override
  String get episode => 'エピソード';

  @override
  String get unread_count => '未読数';

  @override
  String get unwatched_count => '未視聴数';

  @override
  String get latest_chapter => '最新チャプター';

  @override
  String get latest_episode => '最新エピソード';

  @override
  String get date_added => '追加日';

  @override
  String get display => '表示';

  @override
  String get display_mode => '表示モード';

  @override
  String get compact_grid => 'コンパクトグリッド';

  @override
  String get compression_level => '圧縮レベル';

  @override
  String compression_info(Object level) {
    return '圧縮レベルを上げるほどバックアップファイルは小さくなりますが、CPUを多く使います。デフォルト: $level';
  }

  @override
  String get comfortable_grid => 'ゆったりグリッド';

  @override
  String get cover_only_grid => 'カバーのみのグリッド';

  @override
  String get list => 'リスト';

  @override
  String get badges => 'バッジ';

  @override
  String get downloaded_chapters => 'ダウンロード済みチャプター';

  @override
  String get downloaded_episodes => 'ダウンロード済みエピソード';

  @override
  String get language => '言語';

  @override
  String get tabs => 'タブ';

  @override
  String get show_category_tabs => 'カテゴリタブを表示';

  @override
  String get show_numbers_of_items => '作品数を表示';

  @override
  String get other => 'その他';

  @override
  String get show_continue_reading_buttons => '「続きを読む」ボタンを表示';

  @override
  String get show_continue_watching_buttons => '「続きを見る」ボタンを表示';

  @override
  String get empty_library => 'ライブラリが空です';

  @override
  String get search => '検索';

  @override
  String get no_recent_updates => '最近の更新がありません';

  @override
  String get remove_everything => 'すべて削除';

  @override
  String get read_again => 'もう一度読む';

  @override
  String get watch_again => 'もう一度見る';

  @override
  String remove_history_msg(String tab) {
    return '「$tab」タブの履歴を削除しますか？他のタブはそのままです。';
  }

  @override
  String remove_updates_msg(String tab) {
    return '「$tab」タブの更新を削除しますか？他のタブはそのままです。';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => '完了';

  @override
  String get cancel => 'キャンセル';

  @override
  String get remove => '削除';

  @override
  String get last_used => '最後に使用';

  @override
  String get pinned => 'ピン留め済み';

  @override
  String get sources => 'ソース';

  @override
  String get install => 'インストール';

  @override
  String get update => '更新';

  @override
  String update_named(String name) {
    return '$name を更新';
  }

  @override
  String get latest => '最新';

  @override
  String get extensions => '拡張機能';

  @override
  String get no_extension_repositories => '拡張機能のリポジトリがまだありません';

  @override
  String get add_repository => 'リポジトリを追加';

  @override
  String get no_extensions_listed => '表示できる拡張機能はありません';

  @override
  String get manage_repositories => 'リポジトリ';

  @override
  String get migrate => 'ソースを変更';

  @override
  String get mass_migration_title => 'すべてのソースを変更';

  @override
  String get mass_migration_leave_title => 'ソースの変更を中止しますか？';

  @override
  String get mass_migration_leave_msg => '変更済みの作品はそのまま、残りは元のソースに残ります。';

  @override
  String get mass_migration_preview_items => '作品を選択';

  @override
  String get mass_migration_destination_source => '新しいソース';

  @override
  String get mass_migration_no_library_items => 'ライブラリに作品がありません';

  @override
  String get mass_migration_no_destination_sources => 'ほかのソースがインストールされていません。';

  @override
  String get mass_migration_installed => 'インストール済み';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => '新しいソースを選ぶ';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source・$languageで一致を検索中';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return '作品 $current/$total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'これまでの一致: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return '一致なし: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '$sourceの一致を確認';
  }

  @override
  String mass_migration_found_matches(int count) {
    return '見つかった一致: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return '一致なし: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return '変更対象：$count';
  }

  @override
  String get mass_migration_finish_review => '確認を完了';

  @override
  String mass_migration_migrate_selected(int count) {
    return '$count件のソースを変更';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '$sourceに変更中';
  }

  @override
  String get mass_migration_no_items_selected => '作品が選択されていません。';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return '変更中 $current/$total';
  }

  @override
  String get mass_migration_complete => 'ソースを変更しました';

  @override
  String get mass_migration_complete_success_message =>
      '選択した作品はすべて新しいソースになりました。';

  @override
  String get mass_migration_complete_partial_message =>
      '完了しましたが、確認が必要な作品があります。';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => '処理済み';

  @override
  String get mass_migration_matched => '一致';

  @override
  String get mass_migration_migrated => '変更済み';

  @override
  String get mass_migration_skipped => 'スキップ';

  @override
  String get mass_migration_failed => '失敗';

  @override
  String get mass_migration_failed_items => '失敗した作品';

  @override
  String get mass_migration_exit => '完了';

  @override
  String get mass_migration_no_destination_match => '移行先に一致するものが見つかりません';

  @override
  String get mass_migration_no_destination_chapters =>
      '新しいソースに章がないため、この作品のソースは変更できません。';

  @override
  String get mass_migration_no_destination_episodes =>
      '新しいソースにエピソードがないため、この作品のソースは変更できません。';

  @override
  String mass_migration_query(Object query) {
    return '検索語: $query';
  }

  @override
  String get mass_migration_skip => 'スキップ';

  @override
  String get mass_migration_loading => '読み込み中...';

  @override
  String get loading => '読み込み中';

  @override
  String get mass_migration_choose_another_result => '別の結果を選択';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'ほか$count件...';
  }

  @override
  String get mass_migration_unknown_title => '不明なタイトル';

  @override
  String get mass_migration_unknown_match => '不明な一致';

  @override
  String get mass_migration_unknown_source => '不明なソース';

  @override
  String get migrate_confirm => 'ソースを変更しますか？';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters。';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters、最新 $date。';
  }

  @override
  String migrate_yours(int count) {
    return '現在：$count。';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return '現在：$count、$place まで既読。';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ソースを変更すると、元の作品のダウンロードは削除されます。',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return '移行先にない$chaptersのしおり、ハイライト、メモは失われます。';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return '第$first～$last話';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return '第$first～$last章';
  }

  @override
  String get clean_database => 'データベースを整理';

  @override
  String cleaned_database(num x) {
    return 'データベースを整理しました。$x件を削除しました';
  }

  @override
  String get clean_database_desc => 'ライブラリにない作品を履歴ごと削除します。ローカルのファイルは残ります。';

  @override
  String get incognito_mode => 'シークレットモード';

  @override
  String get incognito_mode_description => '閲覧履歴の記録を一時停止';

  @override
  String mode_turned_off(String mode) {
    return '$modeをオフにしました';
  }

  @override
  String get downloaded_only => 'ダウンロード済みのみ';

  @override
  String get downloaded_only_description => 'ライブラリにダウンロード済みの作品のみを表示';

  @override
  String get download_queue => 'ダウンロードキュー';

  @override
  String get categories => 'カテゴリ';

  @override
  String get statistics => '統計';

  @override
  String get stats_days => '日ごと';

  @override
  String get stats_week => '週';

  @override
  String get stats_month => '月';

  @override
  String get stats_year => '年';

  @override
  String get stats_this_week => '今週';

  @override
  String get stats_week_figure => '今週';

  @override
  String stats_day_count(int count) {
    return '$count日';
  }

  @override
  String get stats_this_month => '今月';

  @override
  String get stats_this_year => '今年';

  @override
  String get stats_in_a_row => '連続';

  @override
  String get stats_words_saved => '保存した単語';

  @override
  String get stats_minutes_a_day => '1日あたりの分';

  @override
  String get stats_hours_a_month => '月ごとの時間';

  @override
  String stats_counted_since(String date) {
    return '$date から記録しています。それ以前の記録はありません。';
  }

  @override
  String get stats_nothing => '読んだり見たりしたものはありません';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString文字';
  }

  @override
  String stats_words(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString語';
  }

  @override
  String get audiobook => 'オーディオブック';

  @override
  String get settings => '設定';

  @override
  String get about => 'このアプリについて';

  @override
  String get open_source_licenses => 'オープンソースライセンス';

  @override
  String get open_source_licenses_subtitle => 'Tabiyomiが使用しているパッケージとそのライセンス';

  @override
  String get open_source_licenses_empty => 'ライセンス情報はありません。';

  @override
  String get help => 'ヘルプ';

  @override
  String get no_downloads => 'ダウンロードなし';

  @override
  String get edit_categories => 'カテゴリ編集';

  @override
  String get add => '追加';

  @override
  String get add_category => 'カテゴリを追加';

  @override
  String get update_these_titles => 'この作品を更新する';

  @override
  String get show_in_the_library => 'ライブラリに表示';

  @override
  String get all_categories => 'すべてのカテゴリ';

  @override
  String get all_categories_hint => '並べ替え・追加・削除';

  @override
  String category_hidden(String name) {
    return '「$name」を非表示にしました';
  }

  @override
  String get name => '名前';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => 'このカテゴリ名は既に存在します！';

  @override
  String get delete_category => 'カテゴリを削除';

  @override
  String delete_category_msg(Object name) {
    return 'カテゴリ$nameを削除しますか？';
  }

  @override
  String get rename_category => 'カテゴリ名を変更';

  @override
  String get general => '一般';

  @override
  String get app_language => 'アプリの言語';

  @override
  String get default_subtitle_language => 'デフォルトの字幕言語';

  @override
  String get appearance => '外観';

  @override
  String get theme => 'テーマ';

  @override
  String get dark_mode => 'ダークモード';

  @override
  String get follow_system_theme => 'デバイスの設定に合わせる';

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get pure_black_dark_mode => '純黒の背景';

  @override
  String get tint_surfaces_with_palette => '背景に色を付ける';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'ボタンだけでなく、背景やカード、バーにも色を付けます';

  @override
  String get timestamp => '日付';

  @override
  String get relative_timestamp => '相対的な日付';

  @override
  String get relative_timestamp_short => '簡易（今日、昨日）';

  @override
  String get relative_timestamp_long => '詳細（3日前）';

  @override
  String get date_format => '日付形式';

  @override
  String get reader => 'リーダー';

  @override
  String get refresh => '更新';

  @override
  String get reader_subtitle => '表示、ページ、操作、チャプター';

  @override
  String get reading_mode_vertical => '縦読み';

  @override
  String get reading_mode_left_to_right => '左から右へ';

  @override
  String get reading_mode_right_to_left => '右から左へ';

  @override
  String get reading_mode_vertical_continuous => '縦スクロール';

  @override
  String get reading_mode_webtoon => 'ウェブトゥーン';

  @override
  String get double_tap_animation_speed => 'ダブルタップのアニメーション速度';

  @override
  String get double_tap => 'ダブルタップ';

  @override
  String get zoom => '拡大';

  @override
  String get panel_by_panel => 'コマごと';

  @override
  String get sharpen_pages => 'ぼやけたページをシャープに';

  @override
  String get normal => '標準';

  @override
  String get fast => '速い';

  @override
  String get no_animation => 'アニメーションなし';

  @override
  String get animate_page_transitions => 'ページ遷移をアニメーション化';

  @override
  String get crop_borders => '余白を切り取る';

  @override
  String get downloads => 'ダウンロード';

  @override
  String get download_location => 'ダウンロード先';

  @override
  String get custom_location => '指定の場所';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'このiPad内',
      'other': 'このiPhone内',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Wi-Fi接続時のみ';

  @override
  String get save_as_cbz_archive => 'CBZアーカイブとして保存';

  @override
  String get delete_download_after_reading => '読了・視聴後に削除';

  @override
  String get delete_after_reading_slot => '削除するチャプターまたはエピソード';

  @override
  String get delete_after_reading_last => '読んだ・見たばかりのもの';

  @override
  String delete_after_reading_nth(int n) {
    return '$n 件前のチャプターまたはエピソード';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      '読んだチャプターや見たエピソードを少し残しておくと、オフラインでも見返せます。';

  @override
  String get delete_bookmarked_after_reading => 'ブックマーク済みのチャプターやエピソードも削除';

  @override
  String get auto_download => '自動ダウンロード';

  @override
  String get download_new_chapters => '新しいチャプターをダウンロード';

  @override
  String get download_new_chapters_subtitle =>
      'ライブラリの更新後、ライブラリに登録済みの作品の新しい未読チャプターをダウンロードキューに追加します';

  @override
  String get download_new_chapters_included => 'これらのカテゴリのみ';

  @override
  String get download_new_chapters_excluded => 'これらのカテゴリを除く';

  @override
  String get download_new_chapters_all_categories => 'すべてのカテゴリ';

  @override
  String get download_ahead => '読書中に先読みダウンロード';

  @override
  String get download_ahead_subtitle =>
      'ライブラリの作品のダウンロード済みチャプターを読んでいる間に、次の未読チャプターをダウンロードします。';

  @override
  String download_ahead_count(int n) {
    return '次の$nチャプター';
  }

  @override
  String get download_ahead_watching => '視聴中に先読みダウンロード';

  @override
  String get download_ahead_watching_subtitle =>
      'ライブラリの作品のダウンロード済みエピソードを視聴している間に、次の未視聴エピソードをダウンロードします。';

  @override
  String download_ahead_episodes(int n) {
    return '次の$nエピソード';
  }

  @override
  String get concurrent_downloads => '同時ダウンロード';

  @override
  String get only_include_pinned_sources => 'ピン留め済みソースのみを含める';

  @override
  String get nsfw_sources => 'NSFW (18+) ソース';

  @override
  String get nsfw_sources_show => 'ソースと拡張機能のリストに表示';

  @override
  String get nsfw_sources_info =>
      '非公式の拡張機能や分類が誤っている可能性のある拡張機能によって、NSFW（18+）コンテンツがアプリ内に表示されるのを防ぐものではありません。';

  @override
  String get version => 'バージョン';

  @override
  String get check_for_update => '更新を確認';

  @override
  String get release_notes => 'リリースノート';

  @override
  String get logs_on => 'ログを有効にする';

  @override
  String get share_app_logs => 'アプリのログを共有';

  @override
  String get no_app_logs => 'logs.txtがありません';

  @override
  String get failed => '失敗！';

  @override
  String n_days_ago(Object days) {
    return '$days日前';
  }

  @override
  String get today => '今日';

  @override
  String get yesterday => '昨日';

  @override
  String get a_week_ago => '1週間前';

  @override
  String get next_week => '来週';

  @override
  String get add_to_library => 'ライブラリに追加';

  @override
  String get completed => '完了';

  @override
  String get ongoing => '進行中';

  @override
  String get on_hiatus => '休止中';

  @override
  String get canceled => '打ち切り';

  @override
  String get publishing_finished => '出版終了';

  @override
  String get unknown => '不明';

  @override
  String get error => 'エラー';

  @override
  String error_with_message(Object error) {
    return 'エラー: $error';
  }

  @override
  String get no_pages_available => 'エラー: 利用可能なページがありません';

  @override
  String get set_categories => 'カテゴリを設定';

  @override
  String get edit => '編集';

  @override
  String get in_library => 'ライブラリ内';

  @override
  String get filter_scanlator_groups => '翻訳グループで絞り込む';

  @override
  String get reset => 'リセット';

  @override
  String get source_title => 'ソースタイトル';

  @override
  String get create_extension => '拡張機能を作成';

  @override
  String get developer_mode => '開発者モード';

  @override
  String get developer_mode_subtitle => '拡張機能の開発者ツール（拡張機能の作成、コード編集）を表示';

  @override
  String get choose_extension_language => '拡張機能の言語を選択';

  @override
  String get lang => '言語';

  @override
  String get base_url => 'ベースURL';

  @override
  String get api_url_optional => 'API URL（任意）';

  @override
  String get icon_url => 'アイコンURL';

  @override
  String get source_icon_url => 'ソースアイコンURL';

  @override
  String get notes => '備考';

  @override
  String get extension_name_example => '例: myAnime';

  @override
  String get language_code_example => '例: ja';

  @override
  String get base_url_example => '例: https://example.com';

  @override
  String get api_url_example => '例: https://api.example.com';

  @override
  String get extension_notes_example => '例: この拡張機能にはログインが必要です';

  @override
  String get type => 'タイプ';

  @override
  String get target => 'ターゲット';

  @override
  String get source_type_single => '単一';

  @override
  String get source_type_multi => '複数';

  @override
  String get source_type_torrent => 'トレント';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReaderコンパイル済みJS';

  @override
  String get source_created_successfully => 'ソースが正常に作成されました';

  @override
  String get source_updated_successfully => 'ソースを更新しました';

  @override
  String get source_already_exists => 'ソースは既に存在します';

  @override
  String get error_when_creating_source => 'ソース作成エラー';

  @override
  String get error_when_updating_source => 'ソースの更新中にエラーが発生しました';

  @override
  String get cookies_deleted => 'Cookieを削除しました！';

  @override
  String get delete_all_cookies => 'すべてのCookieを削除';

  @override
  String get chapter_number => 'チャプター番号';

  @override
  String get episode_number => 'エピソード番号';

  @override
  String get share => '共有';

  @override
  String n_chapters(num n) {
    return '$n チャプター';
  }

  @override
  String missing_chapters(num count) {
    return '不足しているチャプター: $count';
  }

  @override
  String get no_description => '説明なし';

  @override
  String get resume => '再開';

  @override
  String get read => '読む';

  @override
  String get watch => '視聴';

  @override
  String get popular => '人気';

  @override
  String get open_in_browser => 'ブラウザで開く';

  @override
  String get clear_cookie => 'Cookieを削除';

  @override
  String get show_page_number => 'ページ番号を表示';

  @override
  String get from_library => 'ライブラリから';

  @override
  String get downloaded_chapter => 'ダウンロード済みチャプター';

  @override
  String get all_pages => 'すべてのページ';

  @override
  String page(Object page) {
    return '$pageページ';
  }

  @override
  String get global_search => 'グローバル検索';

  @override
  String get color_blend_level => '色の濃さ';

  @override
  String get accent_from_covers => 'カバーの色を使う';

  @override
  String get accent_from_covers_subtitle => '作品ページのボタンとリンクがカバーの色になります';

  @override
  String get own_color => '好きな色';

  @override
  String get own_color_hue => '色相';

  @override
  String get own_color_lightness => '明るさ';

  @override
  String get own_color_hex => '16進コード';

  @override
  String get own_color_hex_help => '0〜9 と A〜F の 6 文字。';

  @override
  String get own_color_use => 'この色にする';

  @override
  String get app_icon => 'アイコン';

  @override
  String get app_icon_failed => 'アイコンを変更できませんでした';

  @override
  String get color_persimmon => '柿色';

  @override
  String get color_pine => '松葉色';

  @override
  String current(Object char) {
    return '現在の$char';
  }

  @override
  String finished(Object char) {
    return '完了した$char';
  }

  @override
  String next(Object char) {
    return '次の$char';
  }

  @override
  String previous(Object char) {
    return '前の$char';
  }

  @override
  String get no_result => '結果がありません';

  @override
  String settings_search_none(String query) {
    return '「$query」に一致する設定はありません';
  }

  @override
  String get send => '送信';

  @override
  String get delete => '削除';

  @override
  String get start_downloading => '今すぐダウンロード開始';

  @override
  String get retry => '再試行';

  @override
  String download_failed_for(String chapter, String reason) {
    return '$chapter をダウンロードできませんでした：$reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done件ダウンロード、$failed件失敗';
  }

  @override
  String get waiting_for_wifi => 'Wi-Fi 待ち';

  @override
  String get waiting_for_network => 'ネットワーク待ち';

  @override
  String get downloads_wait_for_network => '接続がありません。接続が戻るとダウンロードを再開します。';

  @override
  String get download_no_video => 'ソースがダウンロードできる動画を返しませんでした';

  @override
  String get download_source_timeout => 'ソースが時間内に応答しませんでした';

  @override
  String get cancel_all_downloads => 'すべてのダウンロードをキャンセル';

  @override
  String get cancel_all_downloads_msg =>
      'キューのダウンロードをすべてキャンセルしますか？途中まで保存したものは削除されます。';

  @override
  String get clear_failed_downloads => '失敗分をクリア';

  @override
  String get clear_failed_downloads_msg => '失敗したダウンロードをキューから削除しますか？';

  @override
  String update_check_failed(String reason) {
    return 'アップデートを確認できませんでした：$reason';
  }

  @override
  String get retry_failed => '失敗分を再試行';

  @override
  String get backup_created => 'バックアップを作成しました';

  @override
  String backup_failed(String reason) {
    return 'バックアップに失敗しました：$reason';
  }

  @override
  String get backup_unrecognized => 'このファイルは復元できるバックアップではありません。';

  @override
  String restore_failed(String reason) {
    return '復元できませんでした：$reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'バックアップは復元しましたが、まだ同期していません：$reason\n次の同期で送信されます。';
  }

  @override
  String get add_chapters => 'チャプターを追加';

  @override
  String get delete_chapters => 'ライブラリから削除しますか？';

  @override
  String get local_chapters_files_stay =>
      'ファイル自体は削除されないため、再スキャンすると再び表示されることがあります。';

  @override
  String get default0 => 'デフォルト';

  @override
  String get total_chapters => '総チャプター数';

  @override
  String get total_episodes => '総エピソード数';

  @override
  String get import_files => 'ファイル';

  @override
  String get split_epub_chapters => 'チャプターに分割';

  @override
  String get split_epub_chapters_description => '各EPUBチャプターを別の項目としてインポート';

  @override
  String get dont_split_epub_chapters => '分割しない';

  @override
  String get nothing_read_recently => '最近読んだものがありません';

  @override
  String get nothing_watched_recently => '最近視聴したものがありません';

  @override
  String get status => 'ステータス';

  @override
  String get not_started => '未開始';

  @override
  String get score => 'スコア';

  @override
  String get start_date => '開始日';

  @override
  String get finish_date => '完了日';

  @override
  String get reading => '読書中';

  @override
  String get on_hold => '保留中';

  @override
  String get dropped => '中断';

  @override
  String get plan_to_read => '読む予定';

  @override
  String get re_reading => '再読中';

  @override
  String get chapters => 'チャプター';

  @override
  String get add_tracker => 'トラッキングを追加';

  @override
  String get one_tracker => '1トラッカー';

  @override
  String n_tracker(Object n) {
    return '$nトラッカー';
  }

  @override
  String get tracking => 'トラッキング';

  @override
  String get syncing => '同期';

  @override
  String get sync_starting => '同期を開始しています...';

  @override
  String get sync_finished => '同期完了';

  @override
  String get sync_pair_anew => 'もう一度ペアリング';

  @override
  String get sync_unpaired => 'ペアリングが解除されました';

  @override
  String get sync_away_help => '両方を同じネットワークか Tailscale につないでください。';

  @override
  String get sync_away => 'ホストに接続できません';

  @override
  String get sync_with_this_device => 'このデバイスのホストと';

  @override
  String sync_with_host(String server) {
    return '$serverのホストと';
  }

  @override
  String get sync_never => 'まだ同期していません';

  @override
  String sync_last(String when) {
    return '前回の同期: $when';
  }

  @override
  String sync_synced_at(String time) {
    return '$timeに同期しました';
  }

  @override
  String get sync_failed => '同期失敗';

  @override
  String get sync_restore_in_progress => '同期をスキップ — 復元中';

  @override
  String sync_progress_percent(Object percent) {
    return '同期中… $percent%';
  }

  @override
  String get sync_progress_indeterminate => '同期中…';

  @override
  String get sync_button_sync => '今すぐ同期';

  @override
  String get sync_button_upload => 'アップロードのみ';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': 'デバイス',
    });
    return 'ホストがこの$_temp0のライブラリを取り込みます';
  }

  @override
  String get sync_button_upload_info =>
      'ホストにもある項目は、このデバイスのデータで上書きされます。ホストのデータは削除されません。';

  @override
  String get sync_button_download => 'ダウンロードのみ';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': 'デバイス',
    });
    return 'この$_temp0がホストからすべてを受け取ります';
  }

  @override
  String get sync_button_download_info => 'ホストからすべてを取り込みます。このデバイスのデータは削除されません。';

  @override
  String get sync_status_unauthorized => 'もう一度ホストとペアリングしてください。';

  @override
  String get sync_on => '自動で同期';

  @override
  String get sync_auto => 'アプリを開いている間も同期';

  @override
  String get sync_once => '一方向に一度だけ';

  @override
  String get sync_devices => 'デバイス';

  @override
  String get sync_when_info => 'アプリを開くとき、離れるとき、戻るとき';

  @override
  String get sync_auto_off => 'オフ';

  @override
  String get sync_auto_5_minutes => '5分ごと';

  @override
  String get sync_auto_10_minutes => '10分ごと';

  @override
  String get sync_auto_30_minutes => '30分ごと';

  @override
  String get sync_auto_1_hour => '1時間ごと';

  @override
  String get sync_auto_3_hours => '3時間ごと';

  @override
  String get sync_auto_6_hours => '6時間ごと';

  @override
  String get sync_auto_12_hours => '12時間ごと';

  @override
  String get description => '説明';

  @override
  String get reorder_navigation => 'ナビゲーションをカスタマイズ';

  @override
  String get reorder_navigation_description => '必要に合わせて項目の並べ替えや表示の切り替えができます';

  @override
  String get nav_always_shown => '常に表示';

  @override
  String get nav_not_shown => 'バーに表示しない';

  @override
  String nav_shown_as(String name) {
    return 'バーでは「$name」と表示';
  }

  @override
  String get nav_order_help => 'ドラッグで順番を変更。ライブラリとアクティビティは、オンが1つだけならその名前になります。';

  @override
  String get tab_bar => 'タブバー';

  @override
  String get tab_bar_glass => 'ガラス';

  @override
  String get tab_bar_plain => '標準';

  @override
  String get tab_bar_small => '小';

  @override
  String get show_updates_badge => '新しいチャプターのバッジを表示';

  @override
  String get show_updates_badge_description => '前回「更新」を開いてから見つかったチャプターの数を表示します';

  @override
  String get full_screen_player => 'フルスクリーンを使用';

  @override
  String episode_progress(Object n) {
    return '$n まで';
  }

  @override
  String n_episodes(int n) {
    return '$n エピソード';
  }

  @override
  String missing_episodes(num count) {
    return '不足しているエピソード: $count';
  }

  @override
  String get manga_sources => 'マンガソース';

  @override
  String get anime_sources => 'アニメソース';

  @override
  String get novel_sources => '小説ソース';

  @override
  String get anime_extensions => 'アニメ拡張機能';

  @override
  String get manga_extensions => 'マンガ拡張機能';

  @override
  String get novel_extensions => '小説拡張機能';

  @override
  String get extension_settings => '拡張機能設定';

  @override
  String get anime => 'アニメ';

  @override
  String get manga => 'マンガ';

  @override
  String get novel => '小説';

  @override
  String get library_no_category_exist => 'まだカテゴリがありません';

  @override
  String get watching => '視聴中';

  @override
  String get plan_to_watch => '視聴予定';

  @override
  String get re_watching => '再視聴中';

  @override
  String get episodes => 'エピソード';

  @override
  String get download => 'ダウンロード';

  @override
  String get upload => 'アップロード';

  @override
  String get new_update_available => '新しい更新が利用可能です';

  @override
  String get searching_for_updates => '更新を検索しています...';

  @override
  String get no_new_updates_available => '新しい更新は利用できません';

  @override
  String get uninstall => 'アンインストール';

  @override
  String uninstall_extension(Object ext) {
    return '$ext拡張機能をアンインストールしますか？';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'ダブルタップしてすべての$typeを検索';
  }

  @override
  String get show_nav_double_tap_tooltip => 'ダブルタップ検索のヒントを表示';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'ライブラリのタブに、ダブルタップすると全体検索が開くことを示すツールチップを表示します';

  @override
  String already_in_library(Object source, Object title) {
    return '「$title」はすでに$source経由でライブラリに存在します。';
  }

  @override
  String get add_anyway => 'それでも追加';

  @override
  String get extension_detail => '拡張機能の詳細';

  @override
  String get scale_type => 'スケールタイプ';

  @override
  String get scale_type_fit_screen => '画面にフィット';

  @override
  String get scale_type_stretch => '画面いっぱい';

  @override
  String get scale_type_fit_width => '幅にフィット';

  @override
  String get scale_type_fit_height => '高さにフィット';

  @override
  String get scale_type_original_size => 'オリジナルサイズ';

  @override
  String get page_preload_amount => '先読みするページ数';

  @override
  String get page_preload_amount_subtitle =>
      '読書中に先読みするページ数です。多いほどスムーズに読めますが、キャッシュと通信量が増えます。';

  @override
  String get image_loading_error => 'この画像を読み込めませんでした';

  @override
  String get page_error_no_connection => '接続できません';

  @override
  String get page_error_busy => 'サーバーが混み合っています';

  @override
  String get page_error_not_found => 'ページが見つかりません';

  @override
  String get add_episodes => 'エピソードを追加';

  @override
  String get video_quality => '画質';

  @override
  String get video_subtitle => '字幕';

  @override
  String get check_for_extension_updates => '拡張機能の更新を確認';

  @override
  String get auto_extensions_updates => '拡張機能の自動更新';

  @override
  String get check_for_app_updates => '起動時にアプリ更新を確認';

  @override
  String get reading_mode => '読書モード';

  @override
  String get custom_filter => 'カスタムフィルター';

  @override
  String get background_from_page => 'ページに合わせる';

  @override
  String get background_from_page_hint => '背景は各ページの端の色になります。縦スクロール作品は黒のままです';

  @override
  String get background_color => '背景色';

  @override
  String get white => '白';

  @override
  String get black => '黒';

  @override
  String get grey => 'グレー';

  @override
  String get automaic => '自動';

  @override
  String get load_more => 'もっと読み込む';

  @override
  String get cancel_all_for_this_series => 'この作品をすべてキャンセル';

  @override
  String get move_to_top => '一番上へ移動';

  @override
  String get move_series_to_top => '作品を一番上へ移動';

  @override
  String get move_to_bottom => '一番下へ移動';

  @override
  String get move_series_to_bottom => '作品を一番下へ移動';

  @override
  String get login => 'ログイン';

  @override
  String login_into(Object tracker) {
    return '$trackerにログイン';
  }

  @override
  String get email_adress => 'メールアドレス';

  @override
  String get wrong_email_or_password => 'メールアドレスまたはパスワードが違います';

  @override
  String get password => 'パスワード';

  @override
  String log_out_from(Object tracker) {
    return '$trackerからログアウトしますか？';
  }

  @override
  String get log_out => 'ログアウト';

  @override
  String get update_pending => '更新保留中';

  @override
  String get update_all => 'すべて更新';

  @override
  String get backup_and_restore => 'バックアップと復元';

  @override
  String get create_backup => 'バックアップを作成';

  @override
  String get backup_now_without_keys => 'キーとログイン情報を除くすべて';

  @override
  String get backup_now_all => 'すべて（キーとログイン情報を含む）';

  @override
  String get back_up_now => '今すぐバックアップ';

  @override
  String get restore_backup => 'バックアップを復元';

  @override
  String get encrypt_backups => 'バックアップを暗号化';

  @override
  String get encrypt_backups_info => 'AES暗号化によりバックアップをパスワード保護します';

  @override
  String get no_secure_storage => '安全なストレージが見つかりません';

  @override
  String get no_keyring_warning =>
      'キーリングサービスがないためパスワードを安全に保存できません。\n\nローカルデータベースに暗号化なしで保存しますか？この端末のアプリデータにアクセスできる人なら誰でも読めるようになります。';

  @override
  String get backup_store_unencrypted => '暗号化せずに保存';

  @override
  String get enter_backup_password => 'バックアップパスワードを入力';

  @override
  String get incorrect_password_try_again => 'パスワードが正しくありません。再試行してください。';

  @override
  String get set_backup_password => 'バックアップパスワードを設定';

  @override
  String get confirm_password => 'パスワードを確認';

  @override
  String get passwords_do_not_match => 'パスワードが一致しません';

  @override
  String get password_required_to_restore => '復元にはパスワードが必要です。';

  @override
  String get backup_frequency => 'バックアップ頻度';

  @override
  String get backup_location => 'バックアップの保存先';

  @override
  String get backup_and_restore_warning_info =>
      'バックアップのコピーを他の場所にも保管することをお勧めします';

  @override
  String get every_6_hours => '6時間ごと';

  @override
  String get every_12_hours => '12時間ごと';

  @override
  String get daily => '毎日';

  @override
  String get every_2_days => '2日ごと';

  @override
  String get weekly => '毎週';

  @override
  String get restore_sync_question_title => 'この復元を同期しますか？';

  @override
  String get restore_sync_question_message_replace =>
      'このデバイスは他のデバイスと同期しています。復元したライブラリを今すぐアップロードしますか？ バックアップの内容が他のデバイスの内容を置き換えます。バックアップにないタイトルはそのまま残ります。しない場合は何もアップロードされません。';

  @override
  String get restore_sync_question_message_merge =>
      'このデバイスは他のデバイスと同期しています。今回の復元による変更を今すぐ同期しますか？ 他のデバイスにある新しいデータはそのまま残ります。しない場合は次回の同期で送信されます。';

  @override
  String get restore_sync_question_skip => '今はしない';

  @override
  String get restore_sync_question_confirm => 'はい、同期する';

  @override
  String get restore_sync_disabled_question_title => '同期は現在無効です';

  @override
  String get restore_sync_disabled_question_message =>
      '同期はオフになっています。同期をオンに戻して、復元したデータをアップロードしますか？';

  @override
  String get restore_sync_question_reenable => 'はい、有効化して同期';

  @override
  String get restore_sync_question_keep_disabled => '無効のままにする';

  @override
  String get restore_sync_uploading => '復元データを同期中…';

  @override
  String get restore_sync_upload_success => '復元データを同期しました';

  @override
  String get services => 'サービス';

  @override
  String get tracking_warning_info =>
      '読んだ・見た進み具合はこれらのサイトに送られます。作品ページの「トラッキング」で紐付けてください。';

  @override
  String get use_page_tap_zones => '画面の端をタップしてページ送り';

  @override
  String get manage_trackers => 'トラッカーを管理';

  @override
  String get restore => '復元';

  @override
  String get restore_here => 'このデバイスに復元';

  @override
  String get save_as => '名前を付けて保存';

  @override
  String get backups => 'バックアップ';

  @override
  String get by_name => '名前別';

  @override
  String get chapter_order => 'チャプターの並び順';

  @override
  String get sort_in_order => '番号順';

  @override
  String get sort_by_date => '日付順';

  @override
  String get sort_by_group => 'グループ順';

  @override
  String get sort_first_to_last => '最初から最後へ';

  @override
  String get sort_last_to_first => '最後から最初へ';

  @override
  String get sort_oldest_first => '古い順';

  @override
  String get sort_newest_first => '新しい順';

  @override
  String get sort_a_to_z => 'A→Z';

  @override
  String get sort_z_to_a => 'Z→A';

  @override
  String get use_for_all_manga => 'すべてのマンガに適用';

  @override
  String get use_for_all_novels => 'すべての小説に適用';

  @override
  String get use_for_all_anime => 'すべてのアニメに適用';

  @override
  String get default_order_changed => 'デフォルトの並び順を変更しました';

  @override
  String get installed => 'インストール済み';

  @override
  String get auto_scroll => '自動スクロール';

  @override
  String get auto_scroll_continuous_only => '連続スクロールの読書モードでのみ使えます';

  @override
  String get video_audio => '音声';

  @override
  String get player => 'プレーヤー';

  @override
  String get markEpisodeAsSeenSetting => 'エピソードを視聴済みにするタイミング';

  @override
  String get mark_duplicate_chapters_read => '重複するチャプター番号を既読にする';

  @override
  String get skip_read_chapters => '既読チャプターをスキップ';

  @override
  String get skip_read_chapters_subtitle =>
      '次のチャプター・前のチャプターへの移動時に、既読のチャプターを飛ばします。';

  @override
  String get skip_filtered_chapters => '絞り込みで非表示のチャプターをスキップ';

  @override
  String get skip_duplicate_chapters => '重複チャプターをスキップ';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'チャプター番号ごとに1つを読みます。可能な場合は同じ翻訳グループのものを選びます。';

  @override
  String get default_playback_speed_length => 'デフォルトの再生速度';

  @override
  String get updateProgressAfterReading => '読み終えたら進み具合を更新';

  @override
  String get no_sources_installed => 'ソースがインストールされていません！';

  @override
  String get show_extensions => '拡張機能を表示';

  @override
  String get skip_back_forward_by => '巻き戻し・早送りの秒数';

  @override
  String get skip_back_forward_by_info => 'プレーヤー、ロック画面、読み上げで使います';

  @override
  String get enable_auto_skip => '自動でスキップ';

  @override
  String get aniskip_button_timeout => 'スキップボタンの表示時間';

  @override
  String get skip_opening => 'オープニングをスキップ';

  @override
  String get skip_ending => 'エンディングをスキップ';

  @override
  String get skip_recap => 'あらすじをスキップ';

  @override
  String get openings_endings => 'オープニングとエンディング';

  @override
  String get enable_auto_skip_info => 'オフのときはスキップボタンを表示します';

  @override
  String get aniskip_about => 'アニメは AniSkip、ほかの作品は TheIntroDB と IntroDB から';

  @override
  String get aniskip_searching => 'このエピソードを検索中…';

  @override
  String get aniskip_no_times => 'このエピソードの時間はありません';

  @override
  String get aniskip_no_show => '作品が見つかりません';

  @override
  String get aniskip_failed => '時間を読み込めませんでした';

  @override
  String get aniskip_show => '作品';

  @override
  String get own_skip_times => 'この作品の時間';

  @override
  String get own_skip_times_info => '視聴者が記録した時間がないときに使います。';

  @override
  String get skip_button_jumps => 'スキップボタンで進む時間';

  @override
  String get skip_part_opening => 'オープニング';

  @override
  String get skip_part_ending => 'エンディング';

  @override
  String get skip_part_recap => 'あらすじ';

  @override
  String get skip_starts_at => '開始位置';

  @override
  String get skip_ending_too_long => 'スキップされません：エンディングはエピソードの半分より短い必要があります';

  @override
  String get skip_ending_too_long_file => 'スキップされません：エンディングはファイルの半分より短い必要があります';

  @override
  String get opening_skipped => 'オープニングをスキップしました';

  @override
  String get ending_skipped => 'エンディングをスキップしました';

  @override
  String get recap_skipped => 'あらすじをスキップしました';

  @override
  String get fullscreen => 'フルスクリーン';

  @override
  String get fullscreen_wayland_info =>
      'Waylandでは起動時に適用されません：ウィンドウをフルスクリーンにするとアプリがフリーズすることがあります（Flutterの不具合）';

  @override
  String get update_library => 'ライブラリを更新';

  @override
  String get update_category => 'このカテゴリを更新';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · 失敗 $failed 件',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'ライブラリは更新中です';

  @override
  String get next_chapter => '次のチャプター';

  @override
  String get next_5_chapters => '次の5チャプター';

  @override
  String get next_10_chapters => '次の10チャプター';

  @override
  String get next_25_chapters => '次の25チャプター';

  @override
  String get all_chapters => 'すべてのチャプター';

  @override
  String get next_episode => '次のエピソード';

  @override
  String get next_5_episodes => '次の5エピソード';

  @override
  String get next_10_episodes => '次の10エピソード';

  @override
  String get next_25_episodes => '次の25エピソード';

  @override
  String get all_episodes => 'すべてのエピソード';

  @override
  String get cover_saved => 'カバーを保存しました';

  @override
  String get cover_save_failed => 'カバーを保存できませんでした';

  @override
  String get cover_share_failed => 'カバーを共有できませんでした';

  @override
  String get set_as_cover => 'カバーに設定';

  @override
  String get use_this_as_cover_art => 'これをカバーアートとして使用しますか？';

  @override
  String get save => '保存';

  @override
  String get picture_saved => '画像を保存しました';

  @override
  String get picture_saved_to_photos => '画像を写真に保存しました';

  @override
  String get cover_updated => 'カバーを更新しました';

  @override
  String get cover_removed => 'カバーを削除しました';

  @override
  String cover_too_large(String size) {
    return 'カバー画像（$size MB）が 5 MB を超えているため、スキップしました。';
  }

  @override
  String get all => 'すべて';

  @override
  String tv_category_hidden(Object name) {
    return '「$name」を非表示にしました · 「すべて」で OK を長押しすると再表示します';
  }

  @override
  String get tv_no_hidden_categories => '非表示のカテゴリはありません';

  @override
  String get include_subtitles => '字幕を含める';

  @override
  String get blend_mode_default => 'デフォルト';

  @override
  String get blend_mode_multiply => '乗算';

  @override
  String get blend_mode_screen => 'スクリーン';

  @override
  String get blend_mode_overlay => 'オーバーレイ';

  @override
  String get blend_mode_colorDodge => '覆い焼きカラー';

  @override
  String get blend_mode_lighten => '明るく';

  @override
  String get blend_mode_colorBurn => '焼き込みカラー';

  @override
  String get blend_mode_darken => '暗く';

  @override
  String get blend_mode_difference => '差';

  @override
  String get blend_mode_saturation => '彩度';

  @override
  String get blend_mode_softLight => 'ソフトライト';

  @override
  String get blend_mode_plus => 'プラス';

  @override
  String get blend_mode_exclusion => '除外';

  @override
  String get custom_color_filter => 'カスタムカラーフィルター';

  @override
  String get color_filter_blend_mode => 'カラーフィルターブレンドモード';

  @override
  String get enable_all => 'すべて有効化';

  @override
  String get disable_all => 'すべて無効化';

  @override
  String get font => 'フォント';

  @override
  String font_download_failed(String name) {
    return 'フォント $name をダウンロードできませんでした';
  }

  @override
  String get color => '色';

  @override
  String get font_size => 'フォントサイズ';

  @override
  String get text => 'テキスト';

  @override
  String get border => '境界線';

  @override
  String get background => '背景';

  @override
  String get no_subtite_warning_message => 'この動画には字幕トラックがないため効果はありません';

  @override
  String get grid_size => 'グリッドサイズ';

  @override
  String n_per_row(Object n) {
    return '1行あたり$n個';
  }

  @override
  String get horizontal_continious => '横スクロール';

  @override
  String get edit_code => 'コードを編集';

  @override
  String get subtitles_on_by_default => '字幕をオンにする';

  @override
  String get subtitles_on_by_default_info => 'オフの場合、トラックを選ぶまで字幕なしでエピソードを開始します';

  @override
  String get use_libass => '装飾字幕（ASS）';

  @override
  String get use_libass_info =>
      '字幕が持つフォント、色、位置のまま表示します。オフにすると、すべて自分のスタイルの文字だけで表示します。';

  @override
  String get override_ass_subtitles => '自分の字幕スタイルを使用';

  @override
  String get override_ass_subtitles_info =>
      'サイズと色を ASS を含むすべての字幕に適用します。オフの場合、字幕はデフォルトのスタイルを使用します';

  @override
  String get torrent_stream => 'トレントストリーム';

  @override
  String get add_torrent => 'トレントを追加';

  @override
  String get enter_torrent_hint_text => 'マグネットまたはトレントファイルのURLを入力';

  @override
  String get torrent_url => 'トレントURL';

  @override
  String get or => 'または';

  @override
  String get advanced => '詳細設定';

  @override
  String n_hour_ago(Object hour) {
    return '$hour時間前';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours時間前';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute分前';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes分前';
  }

  @override
  String n_day_ago(Object day) {
    return '$day日前';
  }

  @override
  String get now => '今';

  @override
  String get storage => 'ストレージ';

  @override
  String get cache_cleared => 'キャッシュをクリアしました';

  @override
  String get clear_cache => 'キャッシュを消去';

  @override
  String get backup_source_accounts_info =>
      'ソースの設定に入力したアカウントは、バックアップにパスワードがある場合だけ保存されます';

  @override
  String get backup_keys_and_sign_ins => 'キーとログイン情報';

  @override
  String get backup_keys_and_sign_ins_info => 'トラッカー、Cookie、翻訳・AI・読み上げのキー';

  @override
  String get backup_keys_locked_note => 'ファイルはパスワードで保護されます。パスワードがなければ誰も開けません。';

  @override
  String get backup_lock_title => 'このバックアップをロック';

  @override
  String get backup_lock_info =>
      'このパスワードがなければ、誰もファイルを開けません。ライブラリを戻すこともできません。安全な場所に控えてください。';

  @override
  String get backup_use_saved_password => '設定済みのバックアップのパスワードを使う';

  @override
  String get backup_creating => 'バックアップを作成中…';

  @override
  String get backup_opening => 'バックアップを開いています…';

  @override
  String get backup_locked_keys_info =>
      'このバックアップにはキーとログイン情報が含まれます。ロックに使ったパスワードを入力してください。';

  @override
  String get backup_damaged => 'このバックアップファイルは壊れているか、不完全です。';

  @override
  String get backup_holds => 'このバックアップの内容:';

  @override
  String backup_sign_ins_count(int count) {
    return 'ログイン $count 件';
  }

  @override
  String backup_keys_count(int count) {
    return 'キー $count 件';
  }

  @override
  String backup_cookie_sites(int count) {
    return '$count サイトの Cookie';
  }

  @override
  String backup_list_line(String what, String names) {
    return '$what: $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    return '$count サイトの Cookie';
  }

  @override
  String backup_differs(String names) {
    return 'このデバイスの次の項目は内容が異なります: $names';
  }

  @override
  String get backup_keep_device => 'このデバイスのものを残す';

  @override
  String get backup_use_file => 'バックアップのものを使う';

  @override
  String get backup_came_along => '復元した項目:';

  @override
  String get backup_nothing_came => 'ログイン情報とキーは変更していません。';

  @override
  String get backup_by_hand =>
      '手作業が必要なこと: 同期を使う場合は再ペアリングし、チャプター、エピソード、本を再ダウンロードまたは再インポートしてください。ブックリーダーの設定はデバイスごとのため、設定し直してください。';

  @override
  String get backup_keys_not_saved =>
      '一部のキーまたはログイン情報をこのデバイスに保存できませんでした。設定でもう一度入力してください。';

  @override
  String get backup_password_missing =>
      'このデバイスにパスワードがありません。「バックアップと同期」でもう一度設定してください。';

  @override
  String get create => '作成';

  @override
  String get downloads_are_limited_to_wifi => 'ダウンロードはWi-Fiに制限されています';

  @override
  String get android_proxy_server => 'Androidプロキシサーバー（M-Extension-Server）';

  @override
  String get get_sync_server => '同期サーバーをここで入手';

  @override
  String get undefined => '未定義';

  @override
  String get remove_extensions_repo => 'リポジトリURLを削除';

  @override
  String get url_cannot_be_empty => 'URLは空にできません';

  @override
  String get repo_url => 'リポジトリのアドレス';

  @override
  String get invalid_url_format => '無効なURL形式';

  @override
  String get repo_url_hint => 'インデックスまたはサイトのアドレス';

  @override
  String get invalid_repo_source => '無効なソースです。削除してください';

  @override
  String get clear_all_sources => 'すべてのソースをクリア';

  @override
  String get clear_all_sources_msg => 'インストール済みの拡張機能を含め、すべてのソースを削除します';

  @override
  String get clear_all_sources_confirm =>
      'インストール済みの拡張機能や、コードエディタで作成した拡張機能を含め、すべてのソースが削除されます。元に戻せません。続行しますか？';

  @override
  String get sources_cleared => 'ソースがクリアされました！';

  @override
  String get repo_added => 'ソースリポジトリが追加されました！';

  @override
  String get repo_already_exists => 'リポジトリは既に存在します！';

  @override
  String get add_repo => 'リポジトリを追加しますか？';

  @override
  String get add_repo_sources_to_add => '追加される拡張機能リスト:';

  @override
  String get add_repo_warning =>
      'これらのリポジトリの拡張機能はアプリ内で実行されます。信頼できるリポジトリだけを追加してください。';

  @override
  String get genre_search_library => 'ライブラリでジャンル検索';

  @override
  String get genre_search_source => 'ソースでブラウズ';

  @override
  String get source_not_added => 'ソースがインストールされていません';

  @override
  String get chapter_has_no_text => 'このチャプターにはテキストがありません。';

  @override
  String get load_own_subtitles => '独自の字幕を読み込む...';

  @override
  String get search_subtitles => 'オンラインで字幕を検索...';

  @override
  String get find_subtitles => '字幕を探す';

  @override
  String get subtitle_fits => 'この動画に合う';

  @override
  String get subtitle_hearing => '聴覚障害者向け';

  @override
  String get subtitle_on_page => 'サイトのページを開きます';

  @override
  String get subtitle_first_line => '1行目';

  @override
  String get subtitle_second_line => '2行目';

  @override
  String get subtitle_by_itself => '次の話の字幕を自動で探す';

  @override
  String get subtitle_word_timeout => '応答なし';

  @override
  String get subtitle_word_limit => '上限';

  @override
  String get subtitle_word_refused => '拒否';

  @override
  String get subtitle_word_unreachable => '接続不可';

  @override
  String get subtitle_word_key => 'キー拒否';

  @override
  String get subtitle_switch_off => 'オフにする';

  @override
  String get subtitle_switch_on => 'オンにする';

  @override
  String get subtitle_add_key => 'キーを追加';

  @override
  String get subtitle_change_key => 'キーを変更';

  @override
  String get subtitle_keys => '字幕ソースのキー';

  @override
  String get subtitle_key_added => '追加済み';

  @override
  String get subtitle_key_missing => '未追加';

  @override
  String get subtitle_key_unchecked => '保存しましたが、今は確認できません';

  @override
  String get subtitle_key => 'キー';

  @override
  String get subtitle_second_delay => '2行目の遅延';

  @override
  String get learning_line_back => '前の行';

  @override
  String get learning_line_again => 'もう一度';

  @override
  String get learning_line_next => '次の行';

  @override
  String get learning_hold_to_see => '長押しで字幕を表示';

  @override
  String get learning_all_lines => 'すべての行';

  @override
  String get learning_search_lines => 'セリフを検索';

  @override
  String get learning_timing => 'タイミング';

  @override
  String get learning_tap_heard => '聞こえた行をタップ';

  @override
  String get learning_tap_heard_info => '動画は再生されたままです。この行が今表示されるように字幕をずらします。';

  @override
  String learning_later(String seconds) {
    return 'ファイルの時刻より $seconds 秒遅く表示中';
  }

  @override
  String learning_earlier(String seconds) {
    return 'ファイルの時刻より $seconds 秒早く表示中';
  }

  @override
  String get learning_lines_so_far => 'この字幕は動画ファイルの中にあるため、再生された行から順に表示されます';

  @override
  String get learning_lines_pictures => 'この字幕は画像のため、一覧にできません';

  @override
  String get learning_lines_none => '字幕がオフです';

  @override
  String get learning_no_words => 'そこに文字は見つかりません';

  @override
  String get learning_read_failed => '画面を読み取れませんでした';

  @override
  String extension_notes(Object notes) {
    return '備考: $notes';
  }

  @override
  String get unsupported_repo => 'このリポジトリは対応している拡張機能のインデックスではありません。';

  @override
  String get adding_repo => 'リポジトリを追加しています...';

  @override
  String get repo_unreachable => 'リポジトリに接続できませんでした。接続を確認してください。';

  @override
  String get end_of_chapter => 'チャプターの終わり';

  @override
  String get chapter_completed => 'チャプター完了';

  @override
  String get continue_to_next_chapter => 'そのまま進むと次のチャプターを読めます';

  @override
  String get no_next_chapter => '次のチャプターはありません';

  @override
  String get nothing_to_resume => '再開できるものはまだありません';

  @override
  String get you_have_finished_reading => '読了しました';

  @override
  String get return_to_the_list_of_chapters => 'チャプターリストに戻る';

  @override
  String get read_next => '次に読む';

  @override
  String get watch_next => '次に見る';

  @override
  String count_left(int count) {
    return '残り$count';
  }

  @override
  String percent_left(int percent) {
    return '残り$percent%';
  }

  @override
  String n_downloaded(int count) {
    return 'ダウンロード済み $count件';
  }

  @override
  String n_unread(int count) {
    return '未読 $count件';
  }

  @override
  String n_unwatched(int count) {
    return '未視聴 $count件';
  }

  @override
  String get hwdec => 'ハードウェアデコーダー';

  @override
  String get enable_hardware_accel => 'ハードウェアアクセラレーション';

  @override
  String get enable_hardware_accel_info => '動画がカクつく、乱れる、クラッシュするときに切り替えてください';

  @override
  String get track_library_navigate => 'ライブラリで表示';

  @override
  String get track_library_add_confirm => 'この作品をライブラリに追加しますか？';

  @override
  String get tracker_not_signed_in => 'ログインしていません。「設定 > トラッキング」でログインしてください。';

  @override
  String tracker_linked(String tracker) {
    return '$tracker に紐付けました';
  }

  @override
  String mark_range_as_read(String range) {
    return '$rangeを既読にする';
  }

  @override
  String mark_range_as_watched(String range) {
    return '$rangeを視聴済みにする';
  }

  @override
  String get tracker_unlink => '紐付けを解除';

  @override
  String get tracker_not_on_list => 'リストにありません';

  @override
  String get tracker_checking => 'リストを確認中…';

  @override
  String get tracker_check_failed => 'リストを確認できませんでした';

  @override
  String tracker_add_as(String tracker) {
    return '$tracker に追加';
  }

  @override
  String tracker_at_episode(int number) {
    return '第$number話まで視聴';
  }

  @override
  String tracker_at_chapter(int number) {
    return '第$number章まで読了';
  }

  @override
  String get tracker_is_this_it => 'これですか？';

  @override
  String get tracker_link_it => 'はい、リンクする';

  @override
  String get tracker_search_another => '別のものを検索';

  @override
  String get tracker_finished => '完結';

  @override
  String get format_ona => 'Webアニメ';

  @override
  String get format_movie => '映画';

  @override
  String get format_tv => 'TVシリーズ';

  @override
  String get format_special => '特別編';

  @override
  String get format_music => 'ミュージックビデオ';

  @override
  String get format_one_shot => '読み切り';

  @override
  String get format_light_novel => 'ライトノベル';

  @override
  String get tracker_airing => '放送中';

  @override
  String get tracker_not_out => '公開前';

  @override
  String tracker_aired_of(int aired, int count) {
    return '全$count話中$aired話';
  }

  @override
  String tracker_open_on(String tracker) {
    return '$tracker で開く';
  }

  @override
  String get tracker_stop_info => 'サイトのリストはそのままです';

  @override
  String get tracker_remove_from_list => 'マイリストから削除';

  @override
  String get tracker_remove_info => 'サイト上の状態・スコア・日付が削除されます';

  @override
  String tracker_removed(String tracker) {
    return '$tracker のリストから削除しました';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return '$tracker のリストから削除できませんでした';
  }

  @override
  String tracker_stopped(String tracker) {
    return '$tracker のトラッキングをやめました';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return '$tracker では第$number期は別の作品です';
  }

  @override
  String get tracker_link => 'リンク';

  @override
  String tracker_link_season(int number) {
    return '第$number期をリンク';
  }

  @override
  String get tracker_link_all => 'はい、すべてリンク';

  @override
  String get tracker_link_all_seasons => '全シーズンをリンク';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return '$trackerのシーズンを合わせても、ここのエピソードと一致しません';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return '$trackerのシーズンを読み込めませんでした';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    return '$tracker · $entries作品、$episodesエピソード';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return '第$here話は$seasonの第$number話です';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return '第$here話はここでは第$number話です';
  }

  @override
  String tracker_mark_before(int count) {
    return 'これより前の$count件を完了にする';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'ここでは$numberまで視聴しました';
  }

  @override
  String tracker_other_seasons(int count) {
    return '他の$countシーズン';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first～$last';
  }

  @override
  String tracker_begins_at(int number) {
    return '第$number話から';
  }

  @override
  String get tracker_begins_title => '開始話';

  @override
  String tracker_later_seasons(int count) {
    return '以降の$countシーズン';
  }

  @override
  String tracker_earlier_seasons(int count) {
    return '以前の$countシーズン';
  }

  @override
  String get tracker_tab_series_movies => 'シリーズと映画';

  @override
  String get track_library_switch => '別のトラッカーに切り替え';

  @override
  String get go_back => '戻る';

  @override
  String get enable_discord_rpc => 'Discord RPCを有効化';

  @override
  String get hide_discord_rpc_incognito => 'シークレットモードでDiscord RPCを非表示';

  @override
  String get rpc_show_reading_watching_progress =>
      'Discordに現在のチャプターを表示（再起動が必要）';

  @override
  String get rpc_show_title => 'Discordに現在の作品名を表示';

  @override
  String get rpc_show_cover_image => 'Discordに現在のカバー画像を表示';

  @override
  String get enable_mpv => 'mpvシェーダー/スクリプトを有効化';

  @override
  String get custom_buttons_need_mpv =>
      'この設定がオンの間だけカスタムボタンが動作します。タップして詳細設定を開きます。';

  @override
  String get mpv_info => 'mpv/scripts/配下の.jsスクリプトをサポート';

  @override
  String get mpv_redownload => 'mpv ファイルを復元';

  @override
  String get mpv_redownload_info => '古い設定ファイルを新しいものに置き換えます';

  @override
  String get mpv_download => 'mpv には設定ファイルが必要です。今追加しますか？';

  @override
  String get mpv_reset_message =>
      'mpv.conf、input.conf、シェーダー、スクリプトをアプリ付属のものに置き換えます。変更した内容は失われます。';

  @override
  String get mpv_config_ready => 'MPV設定ファイルの準備ができました';

  @override
  String get mpv_config_folder_failed =>
      'mpvフォルダを開けませんでした。アプリにストレージの権限があるか確認してください。';

  @override
  String get custom_buttons => 'カスタムボタン';

  @override
  String get custom_buttons_info => 'カスタムボタンでLuaコードを実行します。信頼できるコードのみ追加してください';

  @override
  String get custom_buttons_edit => 'カスタムボタンを編集';

  @override
  String get custom_buttons_add => 'カスタムボタンを追加';

  @override
  String get custom_buttons_added => 'カスタムボタンが追加されました！';

  @override
  String get custom_buttons_delete => 'カスタムボタンを削除';

  @override
  String get custom_buttons_text => 'ボタンテキスト';

  @override
  String get custom_buttons_text_req => 'ボタンテキストが必要です';

  @override
  String get custom_buttons_js_code => 'Luaコード';

  @override
  String get custom_buttons_js_code_req => 'Luaコードが必要です';

  @override
  String get custom_buttons_js_code_long => 'Luaコード（長押し時）';

  @override
  String get custom_buttons_startup => 'Luaコード（起動時）';

  @override
  String get custom_buttons_add_warning =>
      'このボタンは下の Lua コードを動画プレーヤーで実行します。このコードはファイルにアクセスしたりプログラムを実行したりできます。リンクの出どころを信頼できる場合だけ追加してください。';

  @override
  String get enable_gpu_next => 'gpu-nextを有効化（Androidのみ）';

  @override
  String get enable_gpu_next_info => '新しい映像レンダリングエンジン';

  @override
  String get debanding => 'デバンディング';

  @override
  String get debanding_none => 'なし';

  @override
  String get use_yuv420p => 'YUV420Pピクセル形式を使用';

  @override
  String get use_yuv420p_info =>
      '一部の動画コーデックで画面が黒くなる問題が直ることがあります。画質は下がりますが、パフォーマンスが向上する場合もあります';

  @override
  String get audio_preferred_languages => '優先言語';

  @override
  String get audio_languages_help => '音声が複数ある動画は、この一覧で最初に当てはまる言語で始まります。';

  @override
  String get enable_audio_pitch_correction => '音声のピッチ補正を有効化';

  @override
  String get enable_audio_pitch_correction_info =>
      '高速再生で音声が高くなったり、低速再生で低くなったりするのを防ぎます';

  @override
  String get audio_channels => '音声チャンネル';

  @override
  String get audio_channels_auto => '自動';

  @override
  String get audio_channels_auto_safe => '自動（安全）';

  @override
  String get audio_channels_mono => 'モノラル';

  @override
  String get audio_channels_stereo => 'ステレオ';

  @override
  String get audio_channels_reverse_stereo => 'ステレオ反転';

  @override
  String get volume_boost_cap => '音量ブーストの上限';

  @override
  String get subtitle_delay => '遅延';

  @override
  String get subtitle_timing => '字幕のタイミング';

  @override
  String get timing => 'タイミング';

  @override
  String get audio_delay => '音声遅延';

  @override
  String get audio_delay_subtitle =>
      '映像より音声を遅らせ（正の値）、または早め（負の値）に再生します。次のエピソードにも引き継がれます。';

  @override
  String get subtitle_speed => '速度';

  @override
  String get tracks => 'トラック';

  @override
  String get playback_speed => '再生速度';

  @override
  String get shaders => 'シェーダー';

  @override
  String get stats_toggle => '統計の表示切替';

  @override
  String stats_page(int page) {
    return '統計 $page ページ目';
  }

  @override
  String get clear_shaders => 'シェーダーを解除';

  @override
  String get video_fit => '画面サイズに合わせる';

  @override
  String get calendar_info =>
      '日付はソース、Bangumi、または AniList のものです。どれにもない場合は、過去の更新から予測した日付です。';

  @override
  String in_n_day(Object days) {
    return '$days日後';
  }

  @override
  String in_n_days(Object days) {
    return '$days日後';
  }

  @override
  String get clear_library => 'ライブラリをクリア';

  @override
  String get clear_library_desc => 'マンガ、アニメ、小説の作品をすべて削除するかを選びます';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$author による $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Trakt 公式コレクション: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt コレクション: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$title のシーズン';
  }

  @override
  String get watch_order_select_source => '視聴順の情報元';

  @override
  String get watch_order_incomplete => '一部の作品が抜けている可能性があります';

  @override
  String watch_order_season(int number) {
    return 'シーズン $number';
  }

  @override
  String watch_order_episode(int number) {
    return '第$number話';
  }

  @override
  String get local_folder_structure => 'ローカルフォルダ構造';

  @override
  String get local_folder => 'ローカルフォルダ';

  @override
  String get add_local_folder => 'ローカルフォルダを追加';

  @override
  String get rescan_local_folder => 'すべてのローカルフォルダを今すぐ再スキャン';

  @override
  String get clear_local_library => 'ローカルライブラリをクリア';

  @override
  String get clear_local_library_desc => 'ローカルフォルダとアーカイブの作品をライブラリから削除します';

  @override
  String get clear_local_library_msg =>
      'ローカルフォルダとアーカイブの作品がライブラリから削除されます。フォルダの作品の読書の進み具合は保持され、次回のスキャンでも再追加されません。インポートした作品は、アプリが保存したファイルのコピーも削除されます。フォルダ内のファイルは残ります。';

  @override
  String get custom => 'カスタム';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZの作成に失敗しました: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'カバー画像の読み込みエラー: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'メタデータの読み込みエラー: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'チャプターのカバー画像の読み込みエラー: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'アーカイブカバー画像の読み込みエラー: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'ローカルライブラリ取得エラー: $error';
  }

  @override
  String get export_metadata => 'メタデータをエクスポート';

  @override
  String get exported => 'エクスポートしました';

  @override
  String failed_to_export_metadata(Object error) {
    return 'メタデータのエクスポートに失敗: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Cloudflare解決サーバーを起動できませんでした。';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare の確認が必要です。設定 > ソース でバイパス URL を追加してください。';

  @override
  String tracker_token_expired(Object tracker) {
    return '$trackerのトークンが期限切れです';
  }

  @override
  String get video_list_empty => '動画リストが空です';

  @override
  String get video_ended_early => '動画が途中で終了しました';

  @override
  String get show_controls => '操作ボタンを表示';

  @override
  String get hide_controls => '操作ボタンを隠す';

  @override
  String could_not_launch_url(Object url) {
    return '$url を開けませんでした';
  }

  @override
  String get text_align => 'テキスト配置';

  @override
  String get text_align_left => '左揃え';

  @override
  String get text_align_center => '中央揃え';

  @override
  String get text_align_right => '右揃え';

  @override
  String get text_align_justify => '両端揃え';

  @override
  String get line_height => '行の高さ';

  @override
  String get show_scroll_percentage => 'スクロール率を表示';

  @override
  String get remove_extra_paragraph_spacing => '余分な段落間隔を削除';

  @override
  String select_label_color(Object label) {
    return '$labelの色を選択';
  }

  @override
  String get default_user_agent => 'デフォルトのユーザーエージェント';

  @override
  String get forceLandscapeMode => '横向きに固定';

  @override
  String get remember_player_volume => '音量を記憶';

  @override
  String get picture_in_picture => 'ピクチャ・イン・ピクチャ';

  @override
  String get pip_on_leave => 'アプリを離れるときにピクチャ・イン・ピクチャ';

  @override
  String get pip_on_leave_info => 'ホーム画面に戻っても、動画は小さなウインドウで再生を続けます';

  @override
  String get keep_audio_in_background => 'バックグラウンドで音声を再生し続ける';

  @override
  String get keep_audio_in_background_info =>
      '画面をロックしたり、ピクチャ・イン・ピクチャなしでアプリを離れたりしても音声が続き、ロック画面で操作できます。オフにすると、戻るまで一時停止します。';

  @override
  String get remember_player_volume_subtitle => '各エピソードを、前のエピソード終了時の音量で開始します';

  @override
  String get remember_player_brightness => '明るさを記憶';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNSプロバイダー';

  @override
  String get tracked => 'トラッキング中';

  @override
  String get auth_unlock_msg => 'Tabiyomiのロックを解除するために認証してください';

  @override
  String get app_locked => 'Tabiyomiはロックされています';

  @override
  String get authenticating => '認証中です...';

  @override
  String get lock => 'ロック';

  @override
  String get unlock => 'ロック解除';

  @override
  String get reader_locked_hint => '画面をロックしました。長押ししてから鍵ボタンをタップすると解除できます。';

  @override
  String get security => 'セキュリティ';

  @override
  String get auth_to_change_security_setting => 'セキュリティ設定を変更するために認証してください';

  @override
  String get auth_locked_out => '試行回数が多すぎます。しばらく待つか、先にデバイスのパスコードでロックを解除してください。';

  @override
  String get auth_failed => '本人確認ができませんでした。もう一度お試しください。';

  @override
  String get app_lock => 'アプリのロック';

  @override
  String get app_lock_delay => 'ロックするまでの時間';

  @override
  String get app_lock_delay_immediately => 'アプリから離れたとき';

  @override
  String app_lock_delay_minutes(int n) {
    return '離れてから$n分後';
  }

  @override
  String get app_lock_delay_launch_only => 'アプリの起動時のみ';

  @override
  String get secure_screen => '画面のセキュリティ保護';

  @override
  String get secure_screen_subtitle => 'アプリの切り替え画面で内容を隠します。';

  @override
  String get secure_screen_subtitle_android =>
      'アプリの切り替え画面、スクリーンショット、画面録画で内容を隠します。';

  @override
  String get secure_screen_never => 'しない';

  @override
  String get secure_screen_incognito => 'シークレットモード時';

  @override
  String get secure_screen_always => '常に';

  @override
  String get background_work => 'バックグラウンド処理';

  @override
  String get background_work_in_progress => '処理中…';

  @override
  String get background_downloading => 'ダウンロード中';

  @override
  String get background_updating_library => 'ライブラリを更新中';

  @override
  String get background_restoring => 'バックアップを復元中';

  @override
  String get background_syncing => '同期中';

  @override
  String get background_casting => 'テレビにキャスト中';

  @override
  String get background_cancel_downloads => 'ダウンロードをキャンセル';

  @override
  String get background_stop_update => '更新を停止';

  @override
  String get hide_notification_content => '通知の内容を非表示';

  @override
  String get hide_notification_content_subtitle =>
      '通知には、作品名やチャプター名を含めず、アプリの動作のみを表示します';

  @override
  String get require_biometric_or_device_credential =>
      'アプリを開くには、生体認証またはデバイスの認証情報が必要です';

  @override
  String get biometric_or_device_credential_not_available =>
      'このデバイスでは生体認証は使用できません';

  @override
  String get app_lock_description =>
      'アプリを開くときに認証を求めます。戻るときは、設定した時間が過ぎている場合に求めます。';

  @override
  String get keep_screen_on => '画面をオンに保つ';

  @override
  String get webtoon_side_padding => 'ウェブトゥーンの左右の余白';

  @override
  String get show_page_gaps => 'ページ間の隙間を表示';

  @override
  String get invert_colors => '色を反転';

  @override
  String get grayscale => 'グレースケール';

  @override
  String get brightness => '明るさ';

  @override
  String get video_filters => '映像フィルター';

  @override
  String get video_filter_contrast => 'コントラスト';

  @override
  String get video_filter_saturation => '彩度';

  @override
  String get video_filter_gamma => 'ガンマ';

  @override
  String get video_filter_hue => '色相';

  @override
  String get volume => '音量';

  @override
  String get contrast => 'コントラスト';

  @override
  String get saturation => '彩度';

  @override
  String get navigation_layout => 'ナビゲーションレイアウト';

  @override
  String get nav_layout_default => 'デフォルト';

  @override
  String get nav_layout_l_shaped => 'L字型';

  @override
  String get nav_layout_kindle => 'Kindle風';

  @override
  String get nav_layout_edge => 'エッジ';

  @override
  String get nav_layout_right_and_left => '右と左';

  @override
  String get nav_layout_disabled => '無効';

  @override
  String get color_enhancements => '色の強化';

  @override
  String get total => '合計';

  @override
  String get mean_per_title => 'タイトルごとの平均';

  @override
  String get completion_rate => '完了率';

  @override
  String get watching_time => '視聴時間';

  @override
  String get reading_time => '読書時間';

  @override
  String duration_days(int count) {
    return '$count 日';
  }

  @override
  String duration_hours(int count) {
    return '$count 時間';
  }

  @override
  String duration_minutes(int count) {
    return '$count 分';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String get read_percentage => '既読率';

  @override
  String get watched_percentage => '視聴済みの割合';

  @override
  String get entries => '作品';

  @override
  String get android_proxy_server_mihon => 'Androidプロキシサーバー (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon拡張機能の利用に必要なプロキシサーバーをダウンロードして設定します';

  @override
  String get mihon_proxy_server => 'Mihonプロキシサーバー';

  @override
  String get extension_server_intro_with_jre =>
      'Mihon拡張機能を使う前に、プロキシサーバーのバンドルをダウンロードしてください。バンドルにはJREと拡張機能サーバーのJARが含まれます。';

  @override
  String get checking_files => 'ファイルを確認中';

  @override
  String get files_installed => 'インストール済みのファイル';

  @override
  String get files_missing => 'ファイルがありません';

  @override
  String get update_files => 'ファイルを更新';

  @override
  String get up_to_date => '最新';

  @override
  String get detect_files_in_selected_folder => '選択したフォルダ内のファイルを検出';

  @override
  String get preparing_download => 'ダウンロードを準備中...';

  @override
  String get install_location => 'インストール先';

  @override
  String get jre_executable => 'JRE実行ファイル';

  @override
  String get extension_server_jar => '拡張機能サーバーのJAR';

  @override
  String get installed_version => 'インストール済みバージョン';

  @override
  String get latest_version => '最新バージョン';

  @override
  String get set_proxy_address => 'プロキシのアドレスを設定';

  @override
  String get no_newer_proxy_server_release_available =>
      '新しいプロキシサーバーのリリースはありません。';

  @override
  String get could_not_check_proxy_server_updates => 'プロキシサーバーの更新を確認できませんでした。';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'ダウンロードしたバンドルに必要なファイルが含まれていません。';

  @override
  String get extension_server_files_ready => '拡張機能サーバーのファイルの準備ができました。';

  @override
  String get select_extension_server_folder => '拡張機能サーバーのフォルダを選択';

  @override
  String get selected_folder_does_not_exist => '選択したフォルダは存在しません。';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      '選択したフォルダに拡張機能サーバーのファイルが見つかりませんでした。';

  @override
  String get extension_server_files_linked => '拡張機能サーバーのファイルをリンクしました。';

  @override
  String get extension_server_action_failed =>
      '失敗しました。接続とフォルダの書き込み権限を確認して、もう一度お試しください。';

  @override
  String get proxy_server_ip_hint =>
      'サーバーIP (例: 10.0.0.5 または https://example.com)';

  @override
  String get not_configured => '未設定';

  @override
  String get stop => '停止';

  @override
  String get webview => 'WebView';

  @override
  String get website => 'サイト';

  @override
  String get sort_and_display => '並べ替えと表示';

  @override
  String get groups => '翻訳グループ';

  @override
  String go_to_number(String number) {
    return '$number へ移動';
  }

  @override
  String get go_to_chapter => '章へ移動';

  @override
  String get go_to_episode => '話へ移動';

  @override
  String get number_word => '番号';

  @override
  String get go => '移動';

  @override
  String get not_installed => '未インストール';

  @override
  String get read_more => 'もっと見る';

  @override
  String get read_less => '閉じる';

  @override
  String get tts => 'テキスト読み上げ';

  @override
  String get tts_speed => '速度';

  @override
  String get tts_pitch => 'ピッチ';

  @override
  String get tts_read_on => '次の章へ続けて読み上げる';

  @override
  String get tts_language => '言語';

  @override
  String get tts_stop => '停止';

  @override
  String get tts_play => '再生';

  @override
  String get tts_pause => '一時停止';

  @override
  String get tts_previous => '前の文';

  @override
  String get tts_next => '次の文';

  @override
  String tts_error(String message) {
    return '読み上げに失敗しました: $message';
  }

  @override
  String book_gloss_download(String size) {
    return '単語の意味に使う辞書をダウンロード（$size）';
  }

  @override
  String get story_so_far => 'これまでのあらすじ';

  @override
  String get bar_story => 'あらすじ';

  @override
  String get story_who => 'これは誰？';

  @override
  String story_up_to_chapter(String chapter) {
    return '第$chapter章まで';
  }

  @override
  String story_first_seen(String chapter) {
    return '初登場は第$chapter章';
  }

  @override
  String get story_up_to_page => 'このページまで';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '最後に読んだのは$weeks週間前',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'すべての場所';

  @override
  String get story_ask_more => 'さらに質問';

  @override
  String get story_longer => 'もっと詳しく';

  @override
  String get story_nothing => 'このページまでに手がかりになる文章がありません';

  @override
  String story_sent(String service) {
    return '$serviceには、このページまでの本文の一部、書名と著者、あなたの質問が送られます。';
  }

  @override
  String get story_sent_free => 'Google は、無料キーで送られた内容を製品の改善に使うことがあります。';

  @override
  String get tts_dialogue_voice => '会話の声';

  @override
  String get tts_dialogue_voice_info => 'かぎ括弧の中は別の声で読みます';

  @override
  String get tts_dialogue_voice_off => 'すべてを同じ声で読み上げます';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return '段落$current/$total';
  }

  @override
  String get tts_default => 'デフォルト';

  @override
  String get tts_azure => 'Azure の音声';

  @override
  String get tts_azure_about => 'Ava、Andrew、晓晓、云希などの自然な音声。自分の無料キーで使えます';

  @override
  String get tts_azure_key => 'Speech キー';

  @override
  String get tts_azure_region => 'リージョン';

  @override
  String get tts_azure_check => '確認';

  @override
  String tts_azure_ok(int count) {
    return 'キーは有効です。利用できる音声は $count 種類です。';
  }

  @override
  String tts_azure_usage(String used) {
    return '今月: 無料枠 500,000 文字のうち $used 文字';
  }

  @override
  String get tts_azure_help =>
      'Azure ポータルで Speech リソースを作成します。無料の F0 プランは月 500,000 文字までです。';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure の音声を使えないため、システムの音声で続けます: $message';
  }

  @override
  String get azure_fail_key => 'Azure の音声サービスがキーを拒否しました。キーとリージョンを確認してください。';

  @override
  String get azure_fail_refused =>
      'Azure の音声サービスがリクエストを拒否しました。キー、リージョン、または今月の無料文字数が原因です。';

  @override
  String get azure_fail_limit => 'Azure の音声サービスの割り当てまたはレートの上限に達しました。';

  @override
  String get azure_fail_voice =>
      'Azure の音声サービスがリクエストを受け付けませんでした。このリージョンにその音声があるか確認してください。';

  @override
  String get azure_fail_timeout => 'Azure の音声サービスがタイムアウトしました。';

  @override
  String get azure_fail_network =>
      'Azure の音声サービスに接続できませんでした。通信環境とリージョンを確認してください。';

  @override
  String azure_fail_other(String reason) {
    return 'Azure の音声サービスでエラーが発生しました：$reason';
  }

  @override
  String get azure_fail_list => 'Azure の音声サービスから読み取れない一覧が届きました。';

  @override
  String get azure_fail_no_audio => 'Azure の音声サービスから音声が届きませんでした。';

  @override
  String get azure_fail_key_removed => 'Azure の音声サービスのキーは削除されています。';

  @override
  String get tts_fail_refused => 'システムがテキストを受け付けませんでした。';

  @override
  String get tts_fail_no_voice => 'このデバイスには音声がインストールされていません。';

  @override
  String tts_fail_keep_audio(String reason) {
    return '音声を保存できませんでした: $reason';
  }

  @override
  String get tts_fail_read_audio => '音声を読み取れませんでした。';

  @override
  String tts_fail_play_audio(String reason) {
    return '音声を再生できませんでした: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'フォルダに画像がありません: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'アーカイブに画像がありません: $path';
  }

  @override
  String get book_not_a_book => '本のファイルではありません';

  @override
  String get book_no_package => 'パッケージ文書がありません';

  @override
  String book_part_unreadable(String part) {
    return '$part を読み取れません';
  }

  @override
  String image_not_loaded(String name) {
    return '画像を読み込めませんでした：$name';
  }

  @override
  String get webtoon_disable_zoom_out => '縦スクロールで縮小しない';

  @override
  String get webtoon_double_tap_zoom_enabled => 'ウェブトゥーンのダブルタップズーム';

  @override
  String get navigate_to_pan => 'ページ送りの前に拡大画像を移動';

  @override
  String get navigate_to_pan_subtitle => 'ページ送りの操作で、まず拡大した画面内を移動します';

  @override
  String get split_wide_pages => '見開きページを分割';

  @override
  String get dual_page_invert => '分割した半ページの左右を反転';

  @override
  String get dual_page_rotate_to_fit => '画面に合わせて回転';

  @override
  String get dual_page_rotate_to_fit_invert => '回転方向を反転';

  @override
  String get double_page_single_first_page => '最初のページを単独表示';

  @override
  String get double_page_single_first_page_subtitle =>
      '見開きモードで最初のページ（表紙）を単独で表示する';

  @override
  String get double_page_auto => '自動見開き表示';

  @override
  String get double_page_auto_subtitle => '横向き時に自動で見開き表示モードに切り替える';

  @override
  String get landscape_zoom => '横画面自動ズーム';

  @override
  String get zoom_start_position => 'ズーム開始位置';

  @override
  String get zoom_start_left => '左';

  @override
  String get zoom_start_right => '右';

  @override
  String get zoom_start_center => '中央';

  @override
  String get tapping_inversion => 'タップ反転';

  @override
  String get tapping_inversion_none => 'なし';

  @override
  String get tapping_inversion_horizontal => '横方向';

  @override
  String get tapping_inversion_vertical => '縦方向';

  @override
  String get tapping_inversion_both => '両方';

  @override
  String get flash_on_page_change => 'ページ切り替え時に点滅';

  @override
  String get flash_on_page_change_subtitle => 'AMOLEDの焼き付き防止に役立ちます';

  @override
  String get flash_color => '点滅の色';

  @override
  String get flash_color_black => '黒';

  @override
  String get flash_color_white => '白';

  @override
  String get flash_color_white_black => '白 & 黒';

  @override
  String get show_navigation_overlay_on_start => '起動時にナビゲーションオーバーレイを表示';

  @override
  String get reader_hide_threshold => '操作バーが隠れるスクロール量';

  @override
  String get reader_hide_threshold_highest => '最短（5 px）';

  @override
  String get reader_hide_threshold_high => '短め（13 px）';

  @override
  String get reader_hide_threshold_low => '長め（31 px）';

  @override
  String get reader_hide_threshold_lowest => '最長（47 px）';

  @override
  String get error_no_pages_available => 'エラー：利用可能なページがありません';

  @override
  String get app_ui_scale => '文字サイズ';

  @override
  String get app_ui_scale_subtitle => '文字、ボタン、アイコンを大きく、または小さくします';

  @override
  String get allow_concurrent_downloads => '同時ダウンロードを許可';

  @override
  String get allow_concurrent_downloads_subtitle =>
      '複数のソースから同時にダウンロードします。各ソースは一度に1チャプターずつです。';

  @override
  String get download_delay => 'ダウンロード遅延';

  @override
  String get download_delay_subtitle =>
      'オフ。ソースに負担をかけないように、チャプターの間にランダムな長さの待ち時間を入れます。';

  @override
  String get save_search => '検索を保存';

  @override
  String get saved_searches => '保存済み検索';

  @override
  String get enter_search_to_save_first => 'まず検索を入力して保存してください';

  @override
  String get no_saved_searches =>
      'このソースの保存済み検索はまだありません。\n検索を実行してから、「検索を保存」を選択してください。';

  @override
  String get source => 'ソース';

  @override
  String get something_went_wrong => '問題が発生しました';

  @override
  String get failed_offline => 'インターネットに接続されていません';

  @override
  String get failed_offline_advice => '接続が戻ると自動で読み込みます。';

  @override
  String failed_not_answering(String name) {
    return '$nameが応答しません';
  }

  @override
  String get failed_not_answering_advice => '一時的に止まっているのかもしれません。この端末に問題はありません。';

  @override
  String get startup_failed => 'Tabiyomiの起動に失敗しました';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のソースで結果なし',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のソースを読み込めませんでした',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$total件中$done件が応答';
  }

  @override
  String get no_titles_match => '該当する作品はありません';

  @override
  String get search_by_hand => '手動で検索';

  @override
  String get change_try_another_name => '別の名前で試してください';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のソースは別の作品のみ',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$nameほか$count件を検索中';
  }

  @override
  String change_searching_one(String name) {
    return '$nameを検索中';
  }

  @override
  String change_newest(String date) {
    return '最新 $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list、$last';
  }

  @override
  String change_only(String ranges) {
    return '$ranges のみ';
  }

  @override
  String change_lacks_episode(String number) {
    return '第$number話なし';
  }

  @override
  String change_lacks_chapter(String number) {
    return '第$number章なし';
  }

  @override
  String change_has_episode(String number) {
    return 'いまの第$number話あり';
  }

  @override
  String change_has_chapter(String number) {
    return 'いまの第$number章あり';
  }

  @override
  String change_at_episode(String number) {
    return 'いまは第$number話';
  }

  @override
  String change_at_chapter(String number) {
    return 'いまは第$number章';
  }

  @override
  String get import_mode_title => 'どのようにインポートしますか？';

  @override
  String get import_mode_message => '現在のライブラリに統合するか、完全に置き換えるか選択してください。';

  @override
  String get import_mode_keep_existing => '統合';

  @override
  String get import_mode_keep_existing_subtitle =>
      '新しい作品を追加し、一致するものを更新します。今のライブラリからは何も削除されず、設定と拡張機能はそのままです。';

  @override
  String get import_mode_replace => '置き換え';

  @override
  String get import_mode_replace_subtitle => '現在のライブラリを削除しバックアップで置き換えます';

  @override
  String get replace_summary_title => 'ライブラリを置き換える準備ができました';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return '現在の$currentCount作品を削除し、バックアップの$backupCount作品に置き換えます。ロールバックしない限り元に戻せません。';
  }

  @override
  String get replace_summary_confirm => '置き換える';

  @override
  String replace_result_message(Object count) {
    return 'ライブラリを$count作品に置き換えました。';
  }

  @override
  String get category_conflict_title => '既存のカテゴリが見つかりました';

  @override
  String get category_conflict_message =>
      'このバックアップには、ライブラリにすでにあるカテゴリが含まれています。チェックしたカテゴリには追加する作品がまとめられます。チェックを外すと、それらの作品は未分類になります。';

  @override
  String get source_conflict_title => 'ソースが見つかりません';

  @override
  String get source_conflict_message =>
      'これらのバックアップのソースに対応する拡張機能がインストールされていません。元の名前を保持する（使えるソースなしでインポート）か、インストール済みの拡張機能に移行すると作品を更新できるようになります。';

  @override
  String get source_conflict_keep => '元の名前を保持（ソースなし）';

  @override
  String get import_summary_title => 'インポート準備完了';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '新規$newSeries作品、更新$updatedSeries作品、新規$newChaptersチャプターを追加します。ライブラリの既存の内容は削除されません。';
  }

  @override
  String get import_summary_confirm => 'インポート';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    return 'このバックアップにはマンガ $manga 件、アニメ $anime 件、小説 $novels 件があります。';
  }

  @override
  String restore_preview_local_books(num count) {
    return 'ローカルの本 $count 冊。';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    return 'ローカルの本 $count 冊。このデバイスで未設定のフォルダ: $folders。';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '新規$newSeries作品、更新$updatedSeries作品、$newChaptersチャプターを追加しました。';
  }

  @override
  String get roll_back => 'ロールバック';

  @override
  String get roll_back_confirm_message =>
      'この変更の直前に保存したスナップショットにライブラリを戻し、今回の変更をすべて取り消します。';

  @override
  String get restore_without_safety_copy_title => '安全コピーがありません';

  @override
  String restore_without_safety_copy_message(String reason) {
    return '現在のライブラリを保存できなかったため（$reason）、この復元は元に戻せません。それでも復元しますか？';
  }

  @override
  String get restore_without_safety_copy_confirm => 'それでも復元';

  @override
  String get roll_back_done => '以前のスナップショットにロールバックしました。';

  @override
  String get roll_back_undo_description => 'ロールバック前';

  @override
  String get restoring_backup => 'ライブラリを復元中…';

  @override
  String get roll_back_last_change => '前回の変更をロールバック';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'スナップショット: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'ロールバック可能な変更: $count件';
  }

  @override
  String get delete_source_title => 'ソースと作品を削除';

  @override
  String get delete_source_subtitle =>
      '選択したソースの作品を、チャプター、ダウンロード、履歴、トラッキング情報とともにライブラリからすべて削除します';

  @override
  String get delete_source_pick_title => '削除するソースを選択';

  @override
  String get delete_source_empty => 'ライブラリにソースが見つかりません。';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceNameを削除しますか？';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return '$mangaCount作品、$chapterCountチャプター、$historyCount件の履歴、$updateCount件の更新が完全に削除されます。トラッキングリンクは保持されます。ロールバックしない限り元に戻せません。';
  }

  @override
  String delete_source_confirm_message_episodes(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return '$mangaCount作品、$chapterCountエピソード、$historyCount件の履歴、$updateCount件の更新が完全に削除されます。トラッキングリンクは保持されます。ロールバックしない限り元に戻せません。';
  }

  @override
  String get delete_source_also_remove_extension => 'インストール済み拡張機能も削除';

  @override
  String get delete_source_keep_history => '読書履歴を保持';

  @override
  String get delete_source_keep_downloads => 'ダウンロード記録を保持';

  @override
  String get delete_source_button => '削除';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$sourceNameから$mangaCount作品を削除しました。';
  }

  @override
  String delete_source_failed(String reason) {
    return 'ソースを削除できませんでした：$reason';
  }

  @override
  String get merge_manga_title => '重複作品を統合';

  @override
  String get merge_manga_subtitle => '同じソース内の同名作品を1つにまとめます（2つのソースを統合した後など）';

  @override
  String get merge_manga_none_found => '重複作品は見つかりませんでした。';

  @override
  String get merge_manga_pick_title => '重複の可能性がある作品';

  @override
  String get merge_manga_choose_primary_title => 'どの作品に統合しますか？';

  @override
  String get merge_manga_choose_primary_message => 'ほかの作品は、選んだ作品にまとめられます。';

  @override
  String get merge_manga_button => '統合';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return '$count件の重複作品を$mangaNameに統合しました。';
  }

  @override
  String merge_manga_failed(String reason) {
    return '作品を統合できませんでした：$reason';
  }

  @override
  String get merge_preview_title => '統合の確認';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'ほかの作品で合計$totalChaptersチャプターが見つかりました。$duplicateChapters件は重複のため除外されます（読書の進み具合があるコピーを残します）。$keptChaptersチャプターが追加されます。重複するトラッキングリンク$duplicateTracks件も除外されます。';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'ほかの作品で合計$totalChaptersエピソードが見つかりました。$duplicateChapters件は重複のため除外されます（視聴の進み具合があるコピーを残します）。$keptChaptersエピソードが追加されます。重複するトラッキングリンク$duplicateTracks件も除外されます。';
  }

  @override
  String get memory_overlay => 'メモリ使用量を表示';

  @override
  String get memory_overlay_subtitle =>
      'アプリが保持しているメモリのリアルタイム表示です。推測ではなくデバイス上で測定できるように、ライブラリのスクロール中や読書中に確認してください。';

  @override
  String get error_reports => 'エラーレポート';

  @override
  String get error_reports_subtitle => 'アプリで発生したエラーの確認と報告';

  @override
  String get error_reports_empty => '問題は起きていません';

  @override
  String get error_reports_empty_hint => 'アプリで発生したエラーはここに保存され、報告できます。';

  @override
  String get error_reports_likely_cause => '考えられる原因';

  @override
  String get error_cause_browser_check =>
      'このソースは Cloudflare で保護されており、確認を通過できませんでした。内蔵ブラウザーでソースを一度開くと、たいてい解消します。';

  @override
  String get error_cause_network => 'アプリがネットワークに接続できなかったか、ソースに接続できませんでした。';

  @override
  String get error_cause_timeout => 'リクエストの応答に時間がかかりすぎました。';

  @override
  String get error_cause_certificate => 'ソースとの安全な接続を確立できませんでした。';

  @override
  String get error_cause_nested_write =>
      'データベースの書き込みが別の書き込みの中で実行されました。これはアプリの不具合で、お使いの方の操作が原因ではありません。';

  @override
  String get error_cause_database => 'データベースが操作を拒否しました。';

  @override
  String get error_cause_file => 'ファイルを読み書きできませんでした。ストレージの権限が原因のことがよくあります。';

  @override
  String get error_cause_image =>
      '画像を読み込めませんでした。拡張機能が送っていないヘッダーをソースが必要としているか、リンクの期限が切れている可能性があります。';

  @override
  String get error_cause_unsupported => 'アプリが求めた機能がこのプラットフォームには実装されていません。';

  @override
  String get error_cause_assumption => 'アプリがあると想定していたものがありませんでした。これはアプリの不具合です。';

  @override
  String get error_reports_report => 'GitHubで報告';

  @override
  String get error_reports_copy => 'コピー';

  @override
  String get error_reports_copied => 'クリップボードにコピーしました';

  @override
  String get clear => 'クリア';

  @override
  String get error_reports_extension_failure =>
      'これはTabiyomiではなく拡張機能に起因するエラーです。拡張機能はインストール元のリポジトリ管理者によって作成・管理されているため、そちらで修正する必要があります。ソース名と開こうとした項目を伝えると役立ちます。';

  @override
  String get error_reports_already_reported => '報告済み';

  @override
  String get error_reports_expected_failure =>
      'これは通常、アプリではなくソースまたはネットワークの問題です（リンクの期限切れ、サーバーダウン、接続切断など）。他では動作しているソースで発生し続ける場合にのみ報告することをお勧めします。';

  @override
  String get share_unavailable_copied =>
      'このプラットフォームでは共有できないため、クリップボードにコピーしました。';

  @override
  String get onboarding_title => 'Tabiyomiへようこそ';

  @override
  String get onboarding_language_title => '言語を選択';

  @override
  String get onboarding_language_body =>
      'Tabiyomi はこの言語で表示されます。あとで「外観」から変更できます。';

  @override
  String get onboarding_libraries_body =>
      '読むものと観るものを選んでください。それ以外は非表示になり、後で「外観」から変更できます。';

  @override
  String get onboarding_next => '次へ';

  @override
  String get onboarding_restore => 'バックアップを復元';

  @override
  String get onboarding_pair => '別の端末とペアリング';

  @override
  String get onboarding_coming_from => 'Tabiyomi、Mangayomi、Mihon をお使いですか？';

  @override
  String get onboarding_open_files => 'ファイルを開く';

  @override
  String get onboarding_local_folder => 'フォルダを追加';

  @override
  String onboarding_local_existing(num count) {
    return '設定済みフォルダ: $count個';
  }

  @override
  String get onboarding_local_any_type =>
      'マンガ、アニメ、小説のどれでも使えます。各作品は中身に応じて対応するライブラリに入ります。';

  @override
  String get onboarding_local_scanning => 'フォルダをスキャン中';

  @override
  String onboarding_local_found(num count) {
    return '$count作品見つかりました';
  }

  @override
  String get onboarding_local_remove => 'フォルダを削除';

  @override
  String get onboarding_local_in_downloads =>
      'これはアプリのダウンロードフォルダです。追加すると、アプリがすでに管理しているライブラリのコピーがローカルにもう1つできます。';

  @override
  String get onboarding_local_empty =>
      '何も見つかりませんでした。1つのマンガではなく、マンガのフォルダが入っているフォルダを選んでください。';

  @override
  String get onboarding_repo_failed => 'リポジトリを読み込めませんでした。アドレスと接続を確認してください。';

  @override
  String get onboarding_repo_title => 'ソースを追加';

  @override
  String get onboarding_body =>
      'Tabiyomi には最初からソースは入っていません。アドレスを入力してリポジトリを追加するか、お持ちのファイルを開いてください。';

  @override
  String get onboarding_add => 'リポジトリを追加';

  @override
  String get onboarding_skip => '今はスキップ';

  @override
  String get onboarding_continue => '続ける';

  @override
  String get onboarding_later => '設定 > ソース から後で追加できます。';

  @override
  String get onboarding_replay => 'ウェルカム画面を表示';

  @override
  String get onboarding_replay_subtitle => '新規インストール時に表示される最初の画面をもう一度開きます';

  @override
  String global_search_no_sources(String itemType) {
    return '$itemTypeのソースがインストールされていません。';
  }

  @override
  String get global_search_no_sources_hint =>
      '「ブラウズ」でリポジトリを追加し、拡張機能をインストールしてください。';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '対象のソースは$_temp0ありますが、検索されるのはピン留め済みのソースのみです。';
  }

  @override
  String get global_search_only_pinned_hint =>
      'ソースをピン留めするか、設定 > ソース で「ピン留め済みソースのみを含める」をオフにしてください。';

  @override
  String get global_search_all_nsfw =>
      'これに使えるソースはすべてNSFWに指定されているため、非表示になっています。';

  @override
  String get global_search_all_nsfw_hint =>
      '検索するには 設定 > ソース で NSFW ソースを有効にしてください。';

  @override
  String get related_titles => '関連作品';

  @override
  String get related_none => 'この作品に関連する作品は見つかりませんでした。';

  @override
  String get related_in_order => '順番に';

  @override
  String get related_same_story => '同じ物語';

  @override
  String get related_if_you_like => 'これが好きなら';

  @override
  String get related_you_are_here => '現在の位置';

  @override
  String get related_in_your_library => 'ライブラリにあり';

  @override
  String get related_seen => '視聴済み';

  @override
  String get related_read => '読了';

  @override
  String related_n_seen(int count) {
    return '$count話視聴';
  }

  @override
  String related_n_read(int count) {
    return '$count話既読';
  }

  @override
  String get relation_sequel => '続編';

  @override
  String get relation_prequel => '前日譚';

  @override
  String get relation_parent => '本編';

  @override
  String get relation_side_story => '外伝';

  @override
  String get relation_spin_off => 'スピンオフ';

  @override
  String get relation_alternative => '別バージョン';

  @override
  String get auto_library_update => 'ライブラリの自動更新';

  @override
  String get auto_library_update_never => '更新しない';

  @override
  String get auto_library_update_12_hours => '12時間ごと';

  @override
  String get auto_library_update_daily => '毎日';

  @override
  String get auto_library_update_2_days => '2日ごと';

  @override
  String get auto_library_update_weekly => '毎週';

  @override
  String get auto_library_update_wifi_only => 'Wi-Fi接続時のみ';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      '自動更新とバックグラウンド確認はWi-Fi接続時に行います';

  @override
  String get library_update_restrictions => '更新時にスキップ';

  @override
  String get library_update_skip_ended => '完結し、すべてのエピソードや章がそろっている';

  @override
  String get library_update_skip_unread => '未読チャプターがある作品';

  @override
  String get library_update_skip_not_started => '未開始の作品';

  @override
  String get library_update_restrictions_subtitle =>
      'すべてのライブラリ更新に適用されます。更新をスキップするよう設定したカテゴリも、ライブラリ全体を更新する際は除外されます。完結した作品も月に1回は確認します。';

  @override
  String get library_update_restrictions_none => 'なし';

  @override
  String get padding => '余白';

  @override
  String get page_mode => 'ページモード';

  @override
  String get single_page => '単一ページ';

  @override
  String get double_page => '見開きページ';

  @override
  String get speed => '速度';

  @override
  String get speed_slider => '速度スライダー';

  @override
  String get speed_step => '刻み';

  @override
  String get speed_slowest => '最も遅く';

  @override
  String get speed_fastest => '最も速く';

  @override
  String get player_sleep => 'スリープ';

  @override
  String sound_chapter_of(int current, int total) {
    return '第$current章 / 全$total章';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return '$totalのうち残り$left';
  }

  @override
  String get sound_text_add => 'テキストを追加';

  @override
  String get sound_text_none => 'テキストはまだありません';

  @override
  String get sound_text_none_hint => '音声の横にある同じ名前の字幕ファイルは自動で読み込まれます。';

  @override
  String get sound_text_back => '朗読の位置に戻る';

  @override
  String get sound_text_bad => 'このファイルにテキストがありません';

  @override
  String get sound_text_show => 'テキストを表示';

  @override
  String get sound_text_cover => '表紙を表示';

  @override
  String get sound_text_replace => 'テキストを差し替え';

  @override
  String get sound_text_remove => 'テキストを削除';

  @override
  String get sound_from_files => '「ファイル」から';

  @override
  String get sound_listen_elsewhere =>
      'バージョン26以降の iPhone か Mac なら、この本の EPUB や TXT に合わせて聞き取れます。';

  @override
  String get sound_listen_download => '聞き取るには先に音声をダウンロードしてください';

  @override
  String get sound_listening_this => 'この章を聞き取っています';

  @override
  String sound_listening(int percent) {
    return '聞き取り中 · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return '言語を準備中 · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% 聞き取り済み';
  }

  @override
  String get sound_listen_go_on => '聞き取りを再開';

  @override
  String get sound_listen_stop => '聞き取りを停止';

  @override
  String get sound_listen_no_match => 'この音声に本の文章が見つかりませんでした';

  @override
  String get sound_listen_system => 'この端末では聞き取れません';

  @override
  String get sound_listen_language => 'この端末はこの本の言語を聞き取れません';

  @override
  String get sound_listen_model_failed => '言語データを取得できませんでした';

  @override
  String get sound_listen_sound => 'このファイルの音声を読み込めませんでした';

  @override
  String get sound_listen_book_bad => 'その本を読み込めませんでした';

  @override
  String get sound_listen_no_books => '本棚とローカルフォルダーに EPUB や TXT の本がありません';

  @override
  String get background_listening => '本を聞き取っています';

  @override
  String get sound_position => '再生位置';

  @override
  String sound_left_in_book(String time) {
    return '本の残り $time';
  }

  @override
  String sound_left_in_file(String time) {
    return 'このファイルの残り $time';
  }

  @override
  String get more_settings => 'その他の設定';

  @override
  String get player_skip => 'スキップ';

  @override
  String get player_full => '全画面';

  @override
  String get theme_dark => 'ダーク';

  @override
  String get theme_light => 'ライト';

  @override
  String get theme_black => 'ブラック';

  @override
  String get theme_sepia => 'セピア';

  @override
  String get decrease => '減らす';

  @override
  String get increase => '増やす';

  @override
  String get chapter_swipe_actions => 'チャプターのスワイプ操作';

  @override
  String get chapter_swipe_start => '右にスワイプ';

  @override
  String get chapter_swipe_end => '左にスワイプ';

  @override
  String get chapter_swipe_toggle_bookmark => 'ブックマークを切り替え';

  @override
  String get chapter_swipe_toggle_read => '既読/未読を切り替え';

  @override
  String get chapter_swipe_download => 'ダウンロード';

  @override
  String get chapter_swipe_disabled => '無効';

  @override
  String get update_errors => '更新エラー';

  @override
  String get no_update_errors => '更新エラーはありません';

  @override
  String get clear_all => 'すべてクリア';

  @override
  String get dismiss => '閉じる';

  @override
  String get previous_episode => '前のエピソード';

  @override
  String get clear_logs => 'ログをクリア';

  @override
  String get bold => '太字';

  @override
  String get italic => '斜体';

  @override
  String get color_yellow => '黄';

  @override
  String get color_cyan => 'シアン';

  @override
  String get color_green => '緑';

  @override
  String get color_orange => 'オレンジ';

  @override
  String get continue_watching => '続きを見る';

  @override
  String get search_your_anime => 'アニメを検索';

  @override
  String get category => 'カテゴリ';

  @override
  String get hidden_categories => '非表示のカテゴリ';

  @override
  String get new_category => '新しいカテゴリ';

  @override
  String get local => 'ローカル';

  @override
  String get tv_home_rows => '行';

  @override
  String get genre_rows => 'ジャンルの行';

  @override
  String get share_backup_file => 'Tabiyomi のバックアップを共有';

  @override
  String get close => '閉じる';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare 回避プロキシ';

  @override
  String get custom_doh_url => 'カスタム DoH URL';

  @override
  String get custom_doh_url_helper =>
      'DNS-over-HTTPS サーバーの https アドレス（例: https://example.com/dns-query）';

  @override
  String get anime_only_tv_layout => 'アニメ専用の TV レイアウト';

  @override
  String get anime_only_beta => 'アニメのみ (ベータ)';

  @override
  String get tv_home_beta => 'TV ホーム (ベータ)';

  @override
  String get tv_player_beta => 'TV プレーヤー (ベータ)';

  @override
  String get mark_as_read => '既読にする';

  @override
  String get mark_as_unread => '未読にする';

  @override
  String get mark_as_seen => '視聴済みにする';

  @override
  String get mark_as_unseen => '未視聴にする';

  @override
  String get mark_previous_as_seen => 'これより前を視聴済みにする';

  @override
  String get mark_all_as_seen => 'すべて視聴済みにする';

  @override
  String get marked_as_unread => '未読にしました';

  @override
  String get marked_as_seen => '視聴済みにしました';

  @override
  String get marked_as_unseen => '未視聴にしました';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品を視聴済みにしました',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品を未視聴にしました',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'ブックマーク';

  @override
  String get remove_bookmark => 'ブックマークを外す';

  @override
  String get previous_chapter => '前のチャプター';

  @override
  String get pin => 'ピン留め';

  @override
  String get unpin => 'ピン留めを外す';

  @override
  String get go_forward => '進む';

  @override
  String get invert_selection => '選択を反転';

  @override
  String get select_between => '範囲を選択';

  @override
  String get show_password => 'パスワードを表示';

  @override
  String get hide_password => 'パスワードを隠す';

  @override
  String get always_on_top => '常に最前面';

  @override
  String get mute => 'ミュート';

  @override
  String get unmute => 'ミュート解除';

  @override
  String get exit_fullscreen => 'フルスクリーンを終了';

  @override
  String get play => '再生';

  @override
  String get pause => '一時停止';

  @override
  String get switch_tracker => 'トラッカーを切り替え';

  @override
  String get rename => '名前を変更';

  @override
  String get show_category => 'カテゴリを表示';

  @override
  String get hide_category => 'カテゴリを非表示';

  @override
  String get skip_updates => 'ライブラリ更新時にスキップ';

  @override
  String get show_repository => 'リポジトリを表示';

  @override
  String get hide_repository => 'リポジトリを非表示';

  @override
  String get repository_not_answering => '応答なし';

  @override
  String get repositories_note =>
      'アドレスは1つで十分です。マンガ、アニメ、小説のソースがあれば「ブラウズ」に表示されます。';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更新 $count 件',
      one: '更新 1 件',
    );
    return '$_temp0';
  }

  @override
  String get show => '表示';

  @override
  String get set_as_default => 'デフォルトに設定';

  @override
  String get change_display_mode => '表示モードを変更';

  @override
  String get activity => 'アクティビティ';

  @override
  String get continue_reading => '続ける';

  @override
  String get show_continue_shelf => '読んでいる作品を表示';

  @override
  String get show_active_filters => '有効なフィルターを表示';

  @override
  String get excluded => '除外';

  @override
  String get remove_filter => 'フィルターを解除';

  @override
  String get current_chapter => '現在のチャプター';

  @override
  String get current_episode => '現在のエピソード';

  @override
  String get series => '作品';

  @override
  String get chapters_read => '読んだチャプター';

  @override
  String get read_or_seen => '既読・視聴済み';

  @override
  String get time_spent => '合計時間';

  @override
  String get search_settings => '設定を検索';

  @override
  String get settings_changed_lately => '最近の変更';

  @override
  String reading_mode_for(String name) {
    return '$name の読書モード';
  }

  @override
  String get use_default => 'デフォルトを使う';

  @override
  String default_manga_is(String name) {
    return 'マンガのデフォルト: $name';
  }

  @override
  String default_strip_is(String name) {
    return '縦読み作品のデフォルト: $name';
  }

  @override
  String get set_default_manga => 'マンガのデフォルトに設定';

  @override
  String get set_default_strip => '縦読み作品のデフォルトに設定';

  @override
  String get is_default_manga => 'マンガのデフォルトです';

  @override
  String get is_default_strip => '縦読み作品のデフォルトです';

  @override
  String get reading_mode_manga => 'マンガの読書モード';

  @override
  String get reading_mode_strips => '縦読み作品の読書モード';

  @override
  String get reading_mode_strips_info => 'ウェブトゥーンや韓国マンガなど、縦に長いページの作品';

  @override
  String get page_options => 'ページの操作';

  @override
  String get page_layout => 'ページレイアウトとズーム';

  @override
  String get all_reader_settings => 'リーダーのすべての設定';

  @override
  String get undo => '元に戻す';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を履歴から削除しました',
      one: '履歴から削除しました',
    );
    return '$_temp0';
  }

  @override
  String get view => '表示';

  @override
  String get page_color_white => '白';

  @override
  String get page_color_black => '黒';

  @override
  String get page_color_night => '夜';

  @override
  String get page_color_sepia => 'セピア';

  @override
  String get page_color_coffee => 'コーヒー';

  @override
  String get page_color_silver => 'シルバー';

  @override
  String get page_color_graphite => 'グラファイト';

  @override
  String get page_color_mist => '霧';

  @override
  String get page_color_paper => '紙';

  @override
  String get page_color_sky => '空';

  @override
  String get page_color_mint => 'ミント';

  @override
  String get page_color_honey => 'ハニー';

  @override
  String next_episode_in(int seconds) {
    return '$seconds 秒後に次のエピソード';
  }

  @override
  String get stay_on_this_episode => 'このエピソードに留まる';

  @override
  String get got_it => '了解';

  @override
  String get gesture_brightness => '左側を上下にスライドして明るさを調整';

  @override
  String get gesture_volume => '右側を上下にスライドして音量を調整';

  @override
  String get gesture_double_tap_skip => '左右をダブルタップして戻る・進む';

  @override
  String get gesture_drag_seek => '横にドラッグして動画内を移動';

  @override
  String get gesture_long_press_speed => '長押しで早送り';

  @override
  String get tap_to_continue => 'どこかをタップして続ける';

  @override
  String get empty_library_hint => '「ブラウズ」で作品を探してライブラリに追加しましょう。';

  @override
  String get resume_all_downloads => 'すべてのダウンロードを再開';

  @override
  String get download_failed => '失敗';

  @override
  String get download_subtitles_missing => '字幕を取得できていません';

  @override
  String get download_danmaku_missing => '弾幕を取得できていません';

  @override
  String get download_extras_missing => '字幕と弾幕を取得できていません';

  @override
  String get download_all => 'すべてダウンロード';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count チャプターをキューに追加',
      one: '1 チャプターをキューに追加',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count エピソードをキューに追加',
      one: '1 エピソードをキューに追加',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles作品',
    );
    return '$_temp0の$chaptersをキューに追加しました';
  }

  @override
  String n_selected(int count) {
    return '$count 件を選択';
  }

  @override
  String get settings_appearance_summary => 'テーマ、パレット、ナビゲーション、フォント';

  @override
  String get settings_novel_reader_summary => 'フォント、操作、読み上げ、調べる';

  @override
  String get learning => '学習';

  @override
  String get settings_learning_summary => '動画・漫画・本の単語';

  @override
  String get learning_videos => '動画';

  @override
  String get learning_tap_word => '単語をタップ';

  @override
  String get learning_tap_word_info => '字幕の単語を調べる間、動画は止まります';

  @override
  String get learning_line_buttons => 'セリフのボタン';

  @override
  String get learning_line_buttons_info => '前のセリフ、もう一度、次のセリフをバーに表示';

  @override
  String get learning_hidden_line => '字幕を隠す';

  @override
  String get learning_hidden_line_info => '長押しすると見えます';

  @override
  String get learning_second_subtitle => '第2字幕';

  @override
  String get learning_plain_subtitles => '話者名と [効果音] を省く';

  @override
  String get learning_hold_bubble => '吹き出しを長押し';

  @override
  String get learning_hold_bubble_info => '文字を読み取って単語カードを開きます';

  @override
  String get learning_hold_bubble_google => 'Google レンズが文字を読み取るため、ページが送信されます';

  @override
  String get learning_picture_reader => '文字の読み取り';

  @override
  String get learning_picture_reader_info => 'Google レンズには画像が送信されます';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'この iPhone',
      'ipad': 'この iPad',
      'computer': 'このパソコン',
      'other': 'このデバイス',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => '本';

  @override
  String get learning_hard_words => '難しい単語の上に意味';

  @override
  String get learning_hard_words_info => '知っている単語よりまれな英単語に表示します';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'よく使う $countString 語より難しいもの';
  }

  @override
  String get learning_story => '人物の説明とこれまでのあらすじ';

  @override
  String get learning_story_info => '読んだページまでの内容だけを AI に尋ねます';

  @override
  String get learning_words => '単語';

  @override
  String get settings_player_summary => '再生、字幕、音声、弾幕';

  @override
  String get settings_downloads_summary => '保存先、ローカルフォルダ、ストレージ';

  @override
  String get settings_tracking_summary => 'MyAnimeList、AniList、Kitsu など';

  @override
  String get settings_browse_summary => '拡張機能、リポジトリ、ネットワーク';

  @override
  String get settings_security_summary => 'アプリのロック、画面のセキュリティ保護';

  @override
  String get settings_about_summary => 'バージョン、アップデート、エラーレポート';

  @override
  String minutes_left(int minutes) {
    return '残り約 $minutes 分';
  }

  @override
  String downloads_not_loaded(String names) {
    return '未読み込み: $names。作品を開くと読み込まれます。';
  }

  @override
  String get group_playback => '再生';

  @override
  String get group_subtitles => '字幕';

  @override
  String get group_screen => '画面';

  @override
  String get aniskip => '視聴者が記録した時間';

  @override
  String seconds_short(num n) {
    return '$n 秒';
  }

  @override
  String get group_network => 'ネットワーク';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '$scheme で始まる URL を入力してください';
  }

  @override
  String get group_cleanup => 'クリーンアップ';

  @override
  String remove_entries_confirm(int n) {
    return '$n件の作品とその履歴を削除しますか？元に戻せません。';
  }

  @override
  String get group_library_maintenance => 'ライブラリのメンテナンス';

  @override
  String get group_diagnostics => '診断';

  @override
  String get update_no_notes => 'リリースノートはありません。';

  @override
  String update_download_failed(String error) {
    return 'ダウンロードに失敗しました: $error';
  }

  @override
  String get update_network_error => 'ダウンロード中にネットワークエラーが発生しました。';

  @override
  String get update_write_failed => 'APK ファイルを書き込めませんでした。';

  @override
  String get update_installed_version => 'インストール済み';

  @override
  String get update_new_version => '新しいバージョン';

  @override
  String update_published(String date) {
    return '公開日: $date';
  }

  @override
  String get update_pre_release => 'プレリリース';

  @override
  String get update_notes_features => '新機能';

  @override
  String get update_notes_fixes => '修正';

  @override
  String get update_notes_other => '改善';

  @override
  String get update_hint_install =>
      'アプリがアップデートをダウンロードし、その後 Android がインストールの確認を求めます。ライブラリはそのまま残ります。';

  @override
  String get update_hint_browser =>
      'リリースページがブラウザで開きます。お使いのシステム用のファイルをダウンロードしてインストールしてください。';

  @override
  String get update_hint_ios =>
      'リリースページがブラウザで開きます。そこから .ipa ファイルをダウンロードし、署名してインストールしてください。';

  @override
  String get update_downloading => 'ダウンロード中…';

  @override
  String get update_installing => 'インストーラーを開いています…';

  @override
  String get update_install_failed => 'インストーラーを開けませんでした。';

  @override
  String get update_browser_failed => 'ブラウザを開けませんでした。';

  @override
  String get deselect_all => 'すべて選択解除';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作品を更新できませんでした',
      one: '1件の作品を更新できませんでした',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => '昇順';

  @override
  String get sort_descending => '降順';

  @override
  String get not_downloaded => '未ダウンロード';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件をトラッキング中',
      one: '1件をトラッキング中',
      zero: 'トラッキング中の作品はまだありません',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => '接続されたトラッカーはありません';

  @override
  String get no_tracker_connected_message =>
      'AniList、MyAnimeList、Kitsuのリストをここで確認できます。';

  @override
  String get edit_metadata => 'メタデータを編集';

  @override
  String get group_app => 'アプリ';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ソース',
      one: '1 ソース',
      zero: 'ソースなし',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle => 'オン: TV リモコン用のプレーヤー。オフ: 従来のプレーヤー。';

  @override
  String get anime_only_beta_subtitle => 'アプリ全体でマンガと小説を隠します。オフにするとすべて表示されます。';

  @override
  String download_queue_start_failed(String error) {
    return 'ダウンロードキューを開始できませんでした: $error';
  }

  @override
  String get group_interface => 'インターフェース';

  @override
  String get group_navigation => 'ナビゲーション';

  @override
  String get tv_home_beta_subtitle =>
      '平らなグリッドの代わりに、行で並ぶアニメのホーム (続きを見る、新しいエピソード、カテゴリ)';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'FlareSolverr または Byparr のアドレス (任意)';

  @override
  String get cloudflare_bypass_proxy_message =>
      'FlareSolverr または Byparr のエンドポイント。空欄でオフになります。';

  @override
  String get tap_zone_menu => 'メニュー';

  @override
  String get tap_zone_previous => '前へ';

  @override
  String get tap_zone_next => '次へ';

  @override
  String get back_to_series => '作品に戻る';

  @override
  String get keyboard_shortcuts => 'キーボードショートカット';

  @override
  String get shortcut_previous_page => '前のページ';

  @override
  String get shortcut_next_page => '次のページ';

  @override
  String get shortcut_toggle_bars => 'バーの表示・非表示';

  @override
  String get shortcut_zoom_in => '拡大';

  @override
  String get shortcut_zoom_out => '縮小';

  @override
  String get shortcut_zoom_reset => 'ページに合わせる';

  @override
  String get shortcut_wheel_zoom => 'マウスでズーム';

  @override
  String get mouse_wheel => 'ホイール';

  @override
  String get shortcut_leave => 'リーダーを終了';

  @override
  String get shortcut_show => 'このショートカット一覧を表示';

  @override
  String get color_red => '赤';

  @override
  String get color_blue => '青';

  @override
  String get color_opacity => '不透明度';

  @override
  String get volume_keys_paging => '音量ボタンでページをめくる';

  @override
  String get volume_keys_paging_ios => '読書中は両方のボタンが使えるよう音量を半分に保ち、終了時に元へ戻します。';

  @override
  String get volume_keys_inverted => '音量ボタンを反転';

  @override
  String get reader_orientation => '画面の向き';

  @override
  String get orientation_free => 'デバイスに合わせる';

  @override
  String get orientation_portrait => '縦向き';

  @override
  String get orientation_landscape => '横向き';

  @override
  String get screen_brightness => '画面の明るさ';

  @override
  String get screen_brightness_system => 'システムに従う';

  @override
  String get shortcut_play_pause => '再生・一時停止';

  @override
  String shortcut_seek_back(int n) {
    return '$n 秒戻る';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n 秒進む';
  }

  @override
  String get shortcut_volume_up => '音量を上げる';

  @override
  String get shortcut_volume_down => '音量を下げる';

  @override
  String get shortcut_mute => 'ミュート・解除';

  @override
  String shortcut_skip_intro(int n) {
    return 'オープニングをスキップ ($n 秒)';
  }

  @override
  String get shortcut_previous_frame => '前のフレーム';

  @override
  String get shortcut_next_frame => '次のフレーム';

  @override
  String get shortcut_shaders => 'Anime4K シェーダー';

  @override
  String get shortcut_shaders_off => 'シェーダーをオフ';

  @override
  String get autoplay_next => '次のエピソードを自動再生';

  @override
  String get autoplay_next_file => '次のファイルを自動で再生';

  @override
  String get autoplay_next_file_info => 'オーディオブックの場合';

  @override
  String get next_file => '次のファイル';

  @override
  String get previous_file => '前のファイル';

  @override
  String next_file_in(int seconds) {
    return '$seconds秒後に次のファイル';
  }

  @override
  String get stay_on_this_file => 'このファイルにとどまる';

  @override
  String get sleep_file_end => 'ファイルの最後';

  @override
  String get file_ended_early => 'ファイルが途中で終わりました';

  @override
  String get audio_track => '音声トラック';

  @override
  String track_number(int number) {
    return 'トラック $number';
  }

  @override
  String skip_time(String time) {
    return '$timeをスキップ';
  }

  @override
  String get back_and_forward => '巻き戻し・早送り';

  @override
  String cast_unplayable_file(String device) {
    return '$device はこのファイルを再生できませんでした';
  }

  @override
  String cast_play_on(String device) {
    return '$device で再生';
  }

  @override
  String get subtitle_preview_sample => '旅はまだ続く。';

  @override
  String get text_style => 'スタイル';

  @override
  String get code_editor => 'コードエディター';

  @override
  String get code_view_code => 'コード';

  @override
  String get code_view_test => 'テスト';

  @override
  String get code_view_console => 'コンソール';

  @override
  String get code_function => '関数';

  @override
  String get code_page => 'ページ';

  @override
  String get code_query => '検索語';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => '実行';

  @override
  String get code_executing => '実行中…';

  @override
  String get code_no_result => 'まだ結果はありません';

  @override
  String get code_no_result_message => '関数を実行すると、返り値が表示されます。';

  @override
  String get code_console => 'コンソール';

  @override
  String get code_no_logs => 'まだログはありません';

  @override
  String get tv_empty_anime_library => 'アニメのライブラリは空です';

  @override
  String get tv_empty_anime_library_hint => '「ブラウズ」からアニメを追加してホームを埋めましょう';

  @override
  String get browse_anime => 'アニメをブラウズ';

  @override
  String get no_episodes_yet => 'まだエピソードはありません';

  @override
  String get filler => 'フィラー';

  @override
  String get trailer => '予告編';

  @override
  String get obsolete => '廃止';

  @override
  String get group_reading => '読書';

  @override
  String get group_reading_watching => '読書と視聴';

  @override
  String get novel_reader => '小説リーダー';

  @override
  String get all_languages => 'すべての言語';

  @override
  String get read_count => '既読';

  @override
  String get watched_count => '視聴済み';

  @override
  String get heard_count => '聴取済み';

  @override
  String get unheard => '未聴取';

  @override
  String get source_code_error_title => 'このソースのコードが実行できませんでした';

  @override
  String source_code_error_failed(String what) {
    return '$what に失敗しました: 続けられるよう、画面は代替の値を使っています';
  }

  @override
  String get copy_error => 'コピー';

  @override
  String get error_copied => 'エラーをコピーしました';

  @override
  String get no_categories_yet => 'カテゴリはまだありません';

  @override
  String get no_categories_yet_message => 'ライブラリを、自分で名前と順番を決めたカテゴリに分けましょう。';

  @override
  String get settings_keyboard_shortcuts_summary => 'リーダーとプレーヤーのキーを変更';

  @override
  String get shortcut_reset_all => 'すべてのショートカットをリセット';

  @override
  String get shortcut_press_key => 'キーを押すと現在のキーと置き換わります…';

  @override
  String shortcut_key_in_use(String action) {
    return 'すでに使用中: $action';
  }

  @override
  String get external_browser => '外部リンクを開くアプリ';

  @override
  String get system_default => 'システムのデフォルト';

  @override
  String get no_browsers_detected => 'ブラウザが見つかりません';

  @override
  String get on_this_device => 'このデバイス上';

  @override
  String get local_tracking => 'このデバイスでトラッキング';

  @override
  String get local_tracking_desc =>
      'アカウントなしで、各作品のステータス、進捗、スコア、日付をここに保存します。何も送信されません。オフにしても保存済みの内容は残ります。';

  @override
  String get track_add_one => '1つ追加';

  @override
  String get track_change_match => '別の作品をリンク';

  @override
  String get track_remove => 'ここではトラッキングをやめる';

  @override
  String get track_remove_local_msg => 'ステータス、進捗、スコア、日付がこのデバイスから削除されます';

  @override
  String update_from_repo(String repo) {
    return '$repo から';
  }

  @override
  String get update_from_other_repo => '別のリポジトリから更新しますか？';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name は $origin からインストールされました。バージョン $version は $other のものです。インストールすると、$name は $other から更新を受け取ります。そのリポジトリを信頼できる場合のみ続行してください。';
  }

  @override
  String get update_all_foreign => '一部の更新は別のリポジトリのものです';

  @override
  String get update_all_foreign_msg =>
      '更新後、これらの拡張機能は新しいリポジトリから更新を受け取ります。信頼できる場合のみ含めてください。';

  @override
  String get update_all_skip_foreign => '元のリポジトリからのみ';

  @override
  String get device_sync => 'デバイス間で同期';

  @override
  String get device_sync_host_section => 'このデバイスをホストにする';

  @override
  String get device_sync_host => 'このデバイスで同期をホスト';

  @override
  String get device_sync_host_info =>
      '他のデバイスは、ローカルネットワークまたはTailscale経由で、暗号化され、ペアリング後にのみこのデバイスと同期します。同期できるよう、このデバイスでアプリを開いたままにしてください。';

  @override
  String device_sync_host_running(String port) {
    return 'ポート$portで待機中';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'ポート$takenが使用中のため、今はポート$portで待機中です。ペアリング済みのデバイスは、$takenに戻ると再び接続できます。';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'ホストを開始できませんでした：$error';
  }

  @override
  String get device_sync_add_device => 'デバイスを追加';

  @override
  String get device_sync_paired_devices => 'ペアリング済みのデバイス';

  @override
  String get device_sync_no_paired => 'ペアリングされたデバイスはまだありません';

  @override
  String device_sync_paired_on(String date) {
    return '$dateにペアリング';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$nameを削除しますか？';
  }

  @override
  String get device_sync_forget_message =>
      'このデバイスは直ちにその相手を受け付けなくなります。あとで新しいQRコードを使って再度ペアリングできます。';

  @override
  String get device_sync_join_section => 'ホストに参加';

  @override
  String get device_sync_join_info =>
      '同期をホストしているデバイス、または自分の同期サーバーとペアリングします。デバイスのQRコードは「デバイスを追加」にあります。';

  @override
  String get device_sync_scan => 'ホストのQRコードをスキャン';

  @override
  String get device_sync_paste => 'ペアリングリンクを貼り付け';

  @override
  String get device_sync_link => 'ペアリングリンク';

  @override
  String get device_sync_link_invalid => 'これはペアリングリンクではありません';

  @override
  String get device_sync_pair => 'ペアリング';

  @override
  String get device_sync_link_title => 'この端末とペアリングしますか？';

  @override
  String device_sync_link_message(String host) {
    return 'ライブラリ、履歴、設定が $host と共有されます。自分の端末とだけペアリングしてください。';
  }

  @override
  String history_sync_trouble(String date) {
    return '$date から同期できていません';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter、$progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter、$page ページ';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter、$page/$total ページ';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter、既読';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter、視聴済み';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter、次: $next';
  }

  @override
  String n_new(int count) {
    return '新着 $count 件';
  }

  @override
  String next_named(String name) {
    return '次: $name';
  }

  @override
  String get upcoming => '今後の予定';

  @override
  String get tomorrow => '明日';

  @override
  String get upcoming_episode => '新しいエピソード';

  @override
  String get upcoming_chapter => '新しいチャプター';

  @override
  String release_out_not_at(String source) {
    return '配信済み、$sourceにはまだありません';
  }

  @override
  String get release_looking => '確認中…';

  @override
  String get release_not_there => 'まだありません';

  @override
  String get release_there => 'あります';

  @override
  String get release_other_sources => 'ほかのソース';

  @override
  String get release_no_other_source => 'ほかのソースにはありません';

  @override
  String get nothing_upcoming => '今後の予定はまだありません';

  @override
  String get nothing_that_day => 'この日は何もありません';

  @override
  String get show_all_days => 'すべての日を表示';

  @override
  String get no_fixed_day => '決まった日なし';

  @override
  String get no_dates_known => '日付はまだわかりません';

  @override
  String get around_this_day => 'この日ごろ';

  @override
  String last_on(String date) {
    return '前回は$date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first、$second';
  }

  @override
  String with_and(String first, String second) {
    return '$firstと$second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '約$n日ごと',
      one: 'ほぼ毎日',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '約$n週間ごと',
      one: 'ほぼ毎週',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '約$nか月ごと',
      one: 'ほぼ毎月',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => '新しいエピソードが来る日';

  @override
  String get when_new_chapters => '新しい章が来る日';

  @override
  String get release_worked_out => 'アプリが割り出す';

  @override
  String release_weekly(String day) {
    return '毎週$day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when（$sourceより）';
  }

  @override
  String release_from_only(String source) {
    return '$sourceより';
  }

  @override
  String release_calendar(String name) {
    return '$nameのカレンダー';
  }

  @override
  String release_next(String list) {
    return '次回：$list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$numberは$date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, 直近$count話からの推測。うち$kept本がその日に公開されました';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, 直近$count章からの推測。うち$kept本がその日に公開されました';
  }

  @override
  String get release_chosen => '自分で選んだ日';

  @override
  String get release_none => '続きはもう来ない';

  @override
  String get release_none_info => '「今後の予定」から外れ、更新も確認しません';

  @override
  String get release_time => '時刻';

  @override
  String get release_any_time => '指定なし';

  @override
  String get release_how_often => '頻度';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n週間ごと',
      one: '毎週',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return '$n週間ごとの$day';
  }

  @override
  String release_every_month(int n) {
    return '毎月$n日';
  }

  @override
  String release_about(String time) {
    return '$timeごろ';
  }

  @override
  String get release_seems_over => '続きはなさそうです';

  @override
  String get device_sync_pairing => 'ペアリング中… ホストでこのデバイスを承認してください';

  @override
  String get device_sync_paired => 'ホストとペアリングしました';

  @override
  String get device_sync_wrong_code =>
      'コードが正しくありません。ホストで新しいQRコードを表示して、もう一度お試しください。';

  @override
  String get device_sync_refused => 'ホストがこのデバイスを拒否したか、コードの有効期限が切れました。';

  @override
  String get device_sync_closed =>
      'ホストは現在、新しいデバイスを受け付けていません。ホストで新しいQRコードを表示して、もう一度お試しください。';

  @override
  String get device_sync_closed_by_codes => '間違ったコードが5回送られたため、ペアリングを終了しました。';

  @override
  String get device_sync_code_expired => 'このコードは期限切れです。';

  @override
  String get device_sync_new_code => '新しいコード';

  @override
  String get device_sync_unreachable =>
      'ホストに接続できませんでした。両方のデバイスが同じネットワーク上にある必要があります。';

  @override
  String get device_sync_invite_info =>
      'もう一方のデバイスで、設定 → バックアップと同期 → 同期 → 端末やサーバーとペアリング を開いてこのコードをスキャンするか、リンクを貼り付けてください。1回限り、5分間有効です。';

  @override
  String get device_sync_copy_link => 'リンクをコピー';

  @override
  String get device_sync_link_copied => 'リンクをコピーしました';

  @override
  String get device_sync_no_network =>
      'このデバイスはローカルネットワークに接続されていないため、他のデバイスから接続できません。';

  @override
  String get device_sync_allow_title => 'このデバイスを許可しますか？';

  @override
  String device_sync_allow_message(String name) {
    return '「$name」がこのデバイスとの同期を求めています。自分のデバイスである場合のみ許可してください。';
  }

  @override
  String get device_sync_allow => '許可';

  @override
  String get device_sync_deny => '拒否';

  @override
  String get device_sync_switch_title => 'このデバイスの同期先を変更しますか？';

  @override
  String device_sync_switch_message(String server) {
    return 'このデバイスは$serverとの同期を停止します。こちらでもあちらでも、何も削除されません。';
  }

  @override
  String device_sync_with_host(String server) {
    return '$serverのホストと同期中';
  }

  @override
  String get device_sync_with_this_device => 'このデバイスのホストと同期中';

  @override
  String get device_sync_leave => 'ホストとの同期を停止';

  @override
  String get stop_syncing => '同期をやめる';

  @override
  String get device_sync_stop_host_title => 'ホストを停止しますか？';

  @override
  String get stop_hosting => 'ホストをやめる';

  @override
  String get device_sync_stop_host_message =>
      '再開するまで、他のデバイスは同期できません。ホストが保存したデータはこのデバイスに残ります。';

  @override
  String get device_sync_scan_hint => 'ホストのQRコードにカメラを向けてください';

  @override
  String get device_sync_no_camera => 'カメラを使用できません';

  @override
  String get device_sync_camera_off => 'カメラへのアクセスがオフです';

  @override
  String sync_refused(String what) {
    return '$whatのため同期が拒否されました。Tabiyomiと同期サーバーを更新してから、もう一度お試しください。';
  }

  @override
  String sync_rows_not_sent(String items) {
    return '次の項目は長すぎるため同期されませんでした：$items';
  }

  @override
  String get missing_chapters_title => '不足しているチャプター';

  @override
  String get missing_episodes_title => '不足しているエピソード';

  @override
  String get missing_chapters_info =>
      'この作品にはこれらの番号のチャプターがありません。ソースに存在しないか、別の番号が付けられている可能性があります。';

  @override
  String get missing_episodes_info =>
      'この作品にはこれらの番号のエピソードがありません。ソースに存在しないか、別の番号が付けられている可能性があります。';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'チャプター$numbersがありません',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return '次のチャプターは$chapterです。';
  }

  @override
  String get warn_missing_chapters => '不足しているチャプターを警告';

  @override
  String get warn_missing_chapters_subtitle =>
      '次のチャプターに進む前に、飛ばされるチャプター番号を表示します。';

  @override
  String get danmaku => '弾幕';

  @override
  String get danmaku_failed => 'コメントを読み込めませんでした。タップして再試行。';

  @override
  String get show_danmaku => '弾幕を表示';

  @override
  String get show_danmaku_subtitle => 'ソースや他のサイトの弾幕を表示';

  @override
  String get danmaku_outline => '縁取り';

  @override
  String get danmaku_outline_none => 'なし';

  @override
  String get danmaku_size => 'サイズ';

  @override
  String get danmaku_area => '表示範囲';

  @override
  String get danmaku_density => '密度';

  @override
  String get danmaku_hide_spam => 'スパムを非表示';

  @override
  String get danmaku_hide_types => '非表示にするコメントの種類';

  @override
  String get danmaku_scrolling => 'スクロール';

  @override
  String get danmaku_top => '上部';

  @override
  String get danmaku_bottom => '下部';

  @override
  String get danmaku_repeats => '重複';

  @override
  String get include_danmaku => '弾幕も保存';

  @override
  String get downloading_file => 'ファイルをダウンロードしています…';

  @override
  String get file_not_downloaded => 'ファイルをダウンロードできませんでした。接続を確認してもう一度お試しください。';

  @override
  String book_file_missing(String folder) {
    return '「$folder」にファイルがありません。移動、名前の変更、削除されたようです。';
  }

  @override
  String local_title_missing(String folder) {
    return 'ファイルが「$folder」にありません。移動、名前の変更、または削除された可能性があります。進捗は保持されています。';
  }

  @override
  String get local_missing_badge => '見つかりません';

  @override
  String get add_new_books_to => '新しい本の追加先';

  @override
  String get keep_books_downloaded_tip =>
      'iCloud Drive の本は、容量を節約するためにこのデバイスから削除され、開いたときに再ダウンロードされることがあります。このデバイスに残すには、ファイルアプリでフォルダを長押しして「ダウンロードしたままにする」を選びます。';

  @override
  String book_not_added(String folder) {
    return '「$folder」にアクセスできないため、何も追加されませんでした。設定の「ダウンロードとストレージ」でフォルダを選び直してください。';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'このデバイスにはありません。フォルダ「$folder」が設定されていません。このファイルがあるフォルダを追加すると開けます。';
  }

  @override
  String get book_still_downloading =>
      'iCloud がまだファイルをダウンロード中です。しばらくしてからもう一度お試しください。';

  @override
  String get local_icloud_download_failed =>
      'iCloud からこの本をダウンロードできませんでした。接続を確認して、もう一度お試しください。';

  @override
  String book_downloading(String name, String size) {
    return '$name（$size）をダウンロード中…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name をダウンロード中…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format 形式の本には対応していません：$message';
  }

  @override
  String get set_up_folders => 'フォルダを設定';

  @override
  String get repick_folder => 'フォルダを選び直す';

  @override
  String book_already_there(String names) {
    return 'すでに本のフォルダにあります：$names';
  }

  @override
  String get import_volumes_title => '1つの作品の巻として追加しますか？';

  @override
  String import_volumes_msg(int count, String name) {
    return 'この $count 個のファイルは「$name」の巻のようです。1つの作品として追加するか、別々の本として追加します。';
  }

  @override
  String get import_volumes_one => '1つの作品';

  @override
  String get import_volumes_separate => '別々の本';

  @override
  String delete_local_files_msg(String files) {
    return '$files をフォルダから削除します。フォルダを共有するすべてのデバイスから消え、元に戻せません。';
  }

  @override
  String get added_to_library => 'ライブラリに追加しました';

  @override
  String books_added(int count) {
    return '$count冊を追加しました';
  }

  @override
  String adding_book(String name) {
    return '$name を追加しています…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name を開けませんでした: $reason';
  }

  @override
  String get pick_folder_hint => 'ピッカーで追加したいフォルダの中に入ってから、「開く」をタップします';

  @override
  String get folders_unavailable => 'このインストールではフォルダを選べません';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return '署名サービスが Tabiyomi を $signed として署名しましたが、アプリ本来の ID は $bundle です。iOS はこの 2 つが一致するときだけアプリにフォルダやファイルをその場で開かせるため、ここではフォルダを選べず、「ファイル」から Tabiyomi で本を開くこともできません。代わりに本を Tabiyomi 専用のフォルダ（ファイル › このiPhone内 › Tabiyomi › local）に入れてください。Tabiyomi が自動で読み込みます。「インポート」でも追加できます。';
  }

  @override
  String get show_in_files => '「ファイル」で表示';

  @override
  String get remove_from_library => 'ライブラリから削除';

  @override
  String get delete_file_everywhere => 'すべてのデバイスからファイルを削除';

  @override
  String local_files_not_deleted(String titles) {
    return '一部のファイルを削除できなかったため、次の作品はライブラリに残ります：$titles';
  }

  @override
  String get keep_on_this_device => 'このデバイスに保持';

  @override
  String get also_delete_downloads => 'ダウンロードしたファイルも削除';

  @override
  String get backup_restored => 'バックアップを復元しました';

  @override
  String get app_lock_turned_off_no_passcode =>
      'アプリのロックをオフにしました。このデバイスにはロック解除に使えるパスコードや生体認証がありません。';

  @override
  String get photos_access_denied =>
      'Tabiyomi は写真に追加できません。設定 > プライバシーとセキュリティ > 写真 で許可してください。';

  @override
  String get picture_not_saved => '画像を保存できませんでした';

  @override
  String get picture_not_available => '画像はまだ読み込まれていません';

  @override
  String get downloads_stay_where_they_are =>
      'これまでのダウンロードは元のフォルダに残ります。そのフォルダがある限り、アプリはそこでダウンロードを見つけたり削除したりできます。新しいダウンロードは新しいフォルダに保存されます。';

  @override
  String get mark_previous_as_read => 'これより前を既読にする';

  @override
  String get already_downloaded_or_queued => 'ダウンロード済みかキューにあります';

  @override
  String get no_unread_to_download => 'ダウンロードする未読はありません';

  @override
  String get no_unwatched_to_download => 'ダウンロードする未視聴はありません';

  @override
  String get no_chapters => 'チャプターがありません';

  @override
  String get no_episodes => 'エピソードがありません';

  @override
  String get no_chapters_match_filters => 'フィルターに一致するものがありません';

  @override
  String get clear_filters => 'フィルターをクリア';

  @override
  String get pull_to_refresh_chapters => '下に引いてソースに再度問い合わせます。';

  @override
  String get device_sync_invite_failed =>
      'ペアリングを開始できませんでした。このデバイスがホストであることを確認して、もう一度お試しください。';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker を更新できませんでした。アプリを開いたときやネットワークが戻ったときに再送します。';
  }

  @override
  String get tracker_not_sent_yet =>
      '進捗はまだ送信されていません。アプリを開いたときやネットワークが戻ったときに再送します';

  @override
  String tracker_login_failed(String tracker) {
    return '$tracker にログインできませんでした。もう一度お試しください。';
  }

  @override
  String get shelf_search_results => '検索結果';

  @override
  String get shelf_continue_watching_series => '視聴中のシリーズ';

  @override
  String get shelf_continue_watching_movies => '視聴中の映画';

  @override
  String get shelf_watchlist_series => 'ウォッチリストのシリーズ';

  @override
  String get shelf_watchlist_movies => 'ウォッチリストの映画';

  @override
  String get shelf_trending_series => '注目のシリーズ';

  @override
  String get shelf_trending_movies => '注目の映画';

  @override
  String get shelf_popular_series => '人気のシリーズ';

  @override
  String get shelf_popular_movies => '人気の映画';

  @override
  String get shelf_top_series => '歴代トップのシリーズ';

  @override
  String get shelf_top_movies => '歴代トップの映画';

  @override
  String get shelf_airing_series => '放送中のシリーズ';

  @override
  String get shelf_airing_anime => '放送中のアニメ';

  @override
  String get shelf_popular_anime => '人気のアニメ';

  @override
  String get shelf_upcoming_anime => '配信予定のアニメ';

  @override
  String get shelf_latest_anime => '最新のアニメ';

  @override
  String get shelf_best_rated_anime => '高評価のアニメ';

  @override
  String get shelf_trending_anime => '注目のアニメ';

  @override
  String get shelf_continue_reading => '読書中';

  @override
  String get shelf_popular_manga => '人気のマンガ';

  @override
  String get shelf_top_manga => 'トップのマンガ';

  @override
  String get shelf_top_manhwa => 'トップの韓国マンガ';

  @override
  String get shelf_top_manhua => 'トップの中国マンガ';

  @override
  String get shelf_upcoming_manga => '発売予定のマンガ';

  @override
  String get shelf_trending_manga => '注目のマンガ';

  @override
  String get shelf_latest_manga => '最新のマンガ';

  @override
  String get shelf_best_rated_manga => '高評価のマンガ';

  @override
  String get shelf_trending_novels => '注目の小説';

  @override
  String get shelf_popular_novels => '人気の小説';

  @override
  String get shelf_best_rated => '高評価';

  @override
  String get shelf_most_read => 'よく読まれている';

  @override
  String repositories_not_read(String names) {
    return '読み込めませんでした: $names';
  }

  @override
  String extensions_updated(String names) {
    return '拡張機能を更新しました: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return '更新できませんでした: $names';
  }

  @override
  String get pull_to_refresh_extensions => '下に引いてリポジトリを読み込み直します。';

  @override
  String get check_for_extension_updates_subtitle =>
      'アプリを開いたときにリポジトリを読み込みます。拡張機能タブを下に引くと今すぐ読み込みます。';

  @override
  String get android_proxy_description =>
      '任意: M-Extension-Server を実行しているデバイスのアドレス。Mihon 拡張機能をそこで実行します。';

  @override
  String get delete_cookies_message => 'アプリ内でこのソースのウェブサイトからログアウトされます。';

  @override
  String get uninstall_extension_detail => '設定とログイン情報は削除されます。ライブラリの作品は残ります。';

  @override
  String get needs_page_tap_zones => '「画面の端をタップしてページ送り」をオンにすると使えます。';

  @override
  String get auto_library_update_when =>
      'アプリを開いたときや戻ったときに、この時間が過ぎていればライブラリの新しいチャプターを確認します。アプリを閉じている間は実行されません。';

  @override
  String get user_agent_reset_hint => '空にするとデフォルトに戻ります。';

  @override
  String get paused => '一時停止中';

  @override
  String get queued => '待機中';

  @override
  String get download_empty_chapter => 'ソースが空のチャプターを返しました';

  @override
  String get drag_to_reorder => 'ドラッグして並べ替え';

  @override
  String get bar_mark_read => '既読';

  @override
  String get bar_mark_unread => '未読';

  @override
  String get bar_mark_seen => '視聴済み';

  @override
  String get bar_mark_unseen => '未視聴';

  @override
  String get bar_mark_previous => 'これより前';

  @override
  String get bar_unbookmark => '外す';

  @override
  String get bar_buttons_title => 'バーのボタン';

  @override
  String get bar_buttons_help => 'ドラッグで順番を変えます。オフのボタンは上の ⋮ にあります。';

  @override
  String get bar_buttons_help_player => 'ドラッグで順番を変えます。オフのボタンは「設定」にあります。';

  @override
  String get bar_buttons_help_remote => '矢印で順番を変えます。オフのボタンは上の ⋮ にあります。';

  @override
  String get bar_names => 'ボタンの下に名前を表示';

  @override
  String get bar_names_info => 'リーダーとプレーヤーで';

  @override
  String get bar_always_there => '常に表示';

  @override
  String get bar_pages => 'ページ';

  @override
  String get bar_mode => 'モード';

  @override
  String get bar_crop => '余白';

  @override
  String get bar_double => '見開き';

  @override
  String get bar_save_page => 'ページを保存';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return '$group版を読む';
  }

  @override
  String get reader_read_copy => '別の版を読む';

  @override
  String get delete_all_downloads => 'すべてのダウンロードを削除';

  @override
  String get delete_all_downloads_message =>
      'このデバイスにダウンロードしたすべてのチャプターとエピソードが削除され、ダウンロードキューも空になります。ライブラリの作品は残ります。';

  @override
  String get downloads_deleted => 'ダウンロードを削除しました';

  @override
  String get local_folders_read => 'ローカルフォルダを読み込み直しました';

  @override
  String local_folder_overlap(String name) {
    return '追加済みの「$name」と重なっています。';
  }

  @override
  String local_folder_access_restored(String name) {
    return '「$name」へのアクセスを復元しました。';
  }

  @override
  String get local_folder_cant_reach => '到達できません';

  @override
  String get local_folder_access_lost => 'アクセスが失われました';

  @override
  String get local_folder_repick => '選び直す';

  @override
  String get local_folder_change_location => '場所を変更';

  @override
  String get remove_local_folder => 'フォルダを削除';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作品',
    );
    return 'ファイルはそのまま残ります。フォルダを追加し直すまで、$_temp0は非表示になります。';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の作品',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'すべて';

  @override
  String get local_empty_no_folder => 'フォルダはまだありません';

  @override
  String get local_empty_no_folder_msg =>
      '本、マンガ、アニメが入っているフォルダを追加するか、「ファイル」からファイルを開いてください。';

  @override
  String get local_empty_no_titles => 'フォルダに何も見つかりません';

  @override
  String get local_formats_novel =>
      'EPUB、MOBI、AZW3、FB2、TXT ファイルを読み込みます。単独のファイル、またはタイトルごとのフォルダに入れてください。';

  @override
  String get local_formats_novel_no_web =>
      'EPUB と TXT ファイルを読み込みます。単独のファイル、またはタイトルごとのフォルダに入れてください。MOBI、AZW3、FB2 には対応していません。';

  @override
  String get local_formats_manga =>
      '各作品はチャプターのフォルダです。画像フォルダ、または CBZ、ZIP、CBT、TAR ファイル。画像は JPG、PNG、WebP です。';

  @override
  String get local_formats_anime =>
      '各作品は動画ファイル（MP4、MKV、MOV、AVI、FLV、WMV、MPEG）または音声ファイルのフォルダです。1ファイルのオーディオブック（M4B、MP3、M4A、AAC、OGG、Opus、FLAC）はそのまま置くこともできます。';

  @override
  String get local_book_in_icloud => 'この本はまだ iCloud にあり、このデバイスにはありません。';

  @override
  String get local_book_in_icloud_short => 'iCloud 上';

  @override
  String get local_book_cant_read => '読み込めません';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name を読み込めませんでした: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    return '$folders 個のフォルダに $titles 作品';
  }

  @override
  String get local_source_empty => 'まだ何も見つかりません';

  @override
  String get local_title_gone => 'この作品はフォルダにありません。';

  @override
  String local_folder_name_used(String name) {
    return '「$name」という名前のフォルダがすでにあります。';
  }

  @override
  String get local_folder_name_invalid => '名前に / や \\ は使えません';

  @override
  String get details => '詳細';

  @override
  String get sync_pair_again =>
      'ホストはこのデバイスを認識しなくなりました。設定 > バックアップと同期 で、このデバイスをホストともう一度ペアリングしてください。';

  @override
  String get book_copy => 'コピー';

  @override
  String get book_highlight => 'ハイライト';

  @override
  String get book_note => 'メモ';

  @override
  String get book_go_to_note => '注へ移動';

  @override
  String get book_copied => 'コピーしました';

  @override
  String get book_lookup_copy_text => '選択したテキストをコピー';

  @override
  String book_cannot_open(String message) {
    return 'この本を開けません: $message';
  }

  @override
  String get book_cannot_open_now => '今はこの本を開けません。';

  @override
  String get book_format_not_supported =>
      'このデバイスのリーダーで開けるのは EPUB と TXT の本だけです。この本を EPUB に変換してから読んでください。';

  @override
  String get book_back => '戻る';

  @override
  String book_back_to_page(String page) {
    return '$pageページに戻る';
  }

  @override
  String get book_back_to_timer => 'タイマーを始めた箇所に戻る';

  @override
  String get bar_listen => '読み上げ';

  @override
  String get bar_rotate => '回転';

  @override
  String get bar_scroll => 'スクロール';

  @override
  String book_page(String page) {
    return '$pageページ';
  }

  @override
  String book_chapter_short(String number) {
    return '$number章';
  }

  @override
  String get book_contents => '目次';

  @override
  String get book_bookmarks => 'ブックマーク';

  @override
  String get book_highlights => 'ハイライト';

  @override
  String get book_look => 'テーマと設定';

  @override
  String book_page_of(String current, String total) {
    return '$current / $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return '第$current章 / 全$total章';
  }

  @override
  String book_minutes_left(int count) {
    return 'この章の残り$count分';
  }

  @override
  String book_pages_left(int count) {
    return 'この章の残り$countページ';
  }

  @override
  String book_time_left_book(String time) {
    return '本の残り $time';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours 時間 $minutes 分';
  }

  @override
  String get book_status_cycle => '別の進み具合を表示';

  @override
  String get book_highlight_deleted => 'ハイライトを削除しました';

  @override
  String get book_bookmark_removed => 'ブックマークを削除しました';

  @override
  String get book_incognito_not_saved => 'シークレットモード：ハイライトとメモは保存されません。';

  @override
  String get book_underline => '下線';

  @override
  String get book_color_yellow => '黄';

  @override
  String get book_color_green => '緑';

  @override
  String get book_color_blue => '青';

  @override
  String get book_color_pink => 'ピンク';

  @override
  String get book_color_purple => '紫';

  @override
  String get book_search_previous => '前の結果';

  @override
  String get book_search_next => '次の結果';

  @override
  String book_search_position(int current, int total) {
    return '$total 件中 $current 件目';
  }

  @override
  String get book_settings_reset => '設定をリセットしました';

  @override
  String get vocabulary_no_match => '一致する単語はありません';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 語を削除しました',
      one: '単語を削除しました',
    );
    return '$_temp0';
  }

  @override
  String get book_export => '書き出す';

  @override
  String get book_no_bookmarks => 'ブックマークはまだありません。上部のブックマークをタップするとページに付けられます。';

  @override
  String get book_no_highlights => 'ハイライトはまだありません。テキストを選択してハイライトやメモを追加できます。';

  @override
  String get book_search_hint => 'この本を検索';

  @override
  String book_go_to_page(String page) {
    return '$pageページへ移動';
  }

  @override
  String book_go_to_chapter(String number) {
    return '第$number章へ移動';
  }

  @override
  String book_search_count(int count) {
    return '$count件';
  }

  @override
  String get book_ios_dictionary => 'iOS 辞書';

  @override
  String get book_translate_into => '翻訳先';

  @override
  String get book_second_language => '第2言語';

  @override
  String book_second_language_for(String language) {
    return 'すでに$languageの文章用';
  }

  @override
  String get book_lookup => '調べる';

  @override
  String get book_device_language => 'デバイスの言語';

  @override
  String get book_lookup_speak => '読み上げる';

  @override
  String get book_lookup_save => '単語帳に保存';

  @override
  String get book_lookup_saved => '単語帳に保存しました';

  @override
  String get book_lookup_known => '単語帳に登録済み';

  @override
  String get book_lookup_saved_empty => '意味なしで保存しました';

  @override
  String get book_lookup_removed => '単語帳から削除しました';

  @override
  String get book_lookup_try_part => '一部を調べる：';

  @override
  String book_lookup_needs_download(String languages) {
    return '$languagesの翻訳には一度だけダウンロードが必要です。その後はオフラインで使えます。';
  }

  @override
  String get book_lookup_download => 'ダウンロード';

  @override
  String book_lookup_downloading(String languages) {
    return 'このデバイスで$languagesを翻訳する準備をしています';
  }

  @override
  String book_lookup_same(String language) {
    return 'すでに$languageです。翻訳先の第2言語を選んでください。';
  }

  @override
  String get book_lookup_search_languages => '言語を検索';

  @override
  String get book_lookup_on_device => 'このデバイス';

  @override
  String get book_lookup_recent => '最近';

  @override
  String get book_lookup_all => 'すべての言語';

  @override
  String get book_chapter_slow => 'この章の読み込みに時間がかかりすぎています。';

  @override
  String get book_lookup_instant => '長押しした単語のカードをすぐに開く';

  @override
  String get book_lookup_edge => 'カードの位置';

  @override
  String get book_lookup_auto => '自動';

  @override
  String get book_lookup_top => '上';

  @override
  String get book_lookup_bottom => '下';

  @override
  String get book_lookup_to_top => 'カードを上に移動';

  @override
  String get book_lookup_to_bottom => 'カードを下に移動';

  @override
  String get book_lookup_in_sentence => 'この文では';

  @override
  String get book_lookup_ask_meaning => 'ここでの意味を AI に聞く';

  @override
  String get book_lookup_find => 'この本の中を探す';

  @override
  String get book_lookup_remove => '単語帳から削除';

  @override
  String get book_translate => '翻訳';

  @override
  String get book_dictionary => '辞書';

  @override
  String get book_translator => '翻訳サービス';

  @override
  String get book_lookup_translation => '翻訳';

  @override
  String get book_lookup_back => '戻る';

  @override
  String get book_pronunciation => '発音';

  @override
  String book_lookup_similar(String words) {
    return '類義語：$words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return '「$word」はどの辞書にもありません。';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionaryに「$word」は載っていません。';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionaryに接続できません。接続を確認してください。';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionaryがリクエストを拒否しました。';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionaryは応答しましたが、内容を読み取れませんでした。';
  }

  @override
  String get book_offline_missing => 'オフライン辞書はまだこのデバイスにありません。';

  @override
  String book_lookup_phrase(String phrase) {
    return '$phraseを調べる';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$nameにはキーが必要です。調べる設定の「翻訳サービス」で入力してください。';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$nameがキーを拒否しました$detail。';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name：リクエストが多すぎるか、上限に達しました$detail。';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$nameに接続できません。';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$nameが時間内に応答しませんでした。';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$nameは$languagesを翻訳できません。';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$nameはこれを翻訳できませんでした$detail。';
  }

  @override
  String book_lookup_try(String name) {
    return '$nameで試す';
  }

  @override
  String get book_lookup_not_saved => '保存できませんでした。';

  @override
  String get book_dictionary_cambridge_zh => 'ケンブリッジ英中';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge 英中';

  @override
  String get book_dictionary_about_youdao => '二言語';

  @override
  String get book_dictionary_about_bing => '二言語・例文付き';

  @override
  String get book_dictionary_about_cambridge_zh => '二言語の学習辞典';

  @override
  String get book_dictionary_about_offline => 'オフライン・二言語';

  @override
  String get book_dictionary_about_cambridge => '学習者向け・レベル表示';

  @override
  String get book_dictionary_about_oxford => '学習者向け';

  @override
  String get book_dictionary_about_longman => '学習者向け';

  @override
  String get book_dictionary_about_google => '短い定義と類義語';

  @override
  String get book_dictionary_about_vocabulary => 'やさしい言葉で解説';

  @override
  String get book_dictionary_en => '英語の辞書';

  @override
  String get book_dictionary_zh => '中国語の辞書';

  @override
  String get book_dictionaries => '辞書';

  @override
  String get book_dictionary_other => 'その他の言語の辞書';

  @override
  String get book_dictionaries_order_note =>
      'オンになっている一番上の辞書が答えます。載っていないか接続できないときは、この順にほかの辞書を使います。';

  @override
  String get book_offline_state_missing => '未ダウンロード';

  @override
  String get book_lookup_card_settings => '検索カード';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return '$dictionaryにはありません。$otherより：';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why$dictionaryより：';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return '$dictionariesから応答がありません。';
  }

  @override
  String get book_lookup_none_on => 'この語に使う辞書はすべてオフです。';

  @override
  String get book_lookup_did_you_mean => 'もしかして：';

  @override
  String get book_dictionary_about_apple => 'Apple の辞書（iOS の設定でオン）';

  @override
  String get book_dictionary_about_guifan => '標準中国語・英語付き';

  @override
  String get book_dictionary_about_moedict => '台湾の辞書・古語も';

  @override
  String get book_dictionary_about_hanying => '二言語';

  @override
  String get book_dictionary_about_cedict =>
      'オフライン・二言語 · CC-CEDICT（CC BY-SA 4.0）';

  @override
  String get book_dictionary_about_baike => '百科事典';

  @override
  String get book_dictionary_about_wiktionary => '無料・多言語';

  @override
  String get book_lookup_google => 'Google で検索';

  @override
  String get book_translator_apple => 'Apple 翻訳';

  @override
  String get book_translator_ai => 'AI モデル';

  @override
  String get book_translator_about_google => '無料、キー不要';

  @override
  String get book_translator_about_apple => 'この iPhone 上で翻訳：テキストは外に送られません';

  @override
  String get book_translator_about_deepl => 'あなたの DeepL API キー。無料プランは月 50 万文字';

  @override
  String get book_translator_about_azure =>
      'あなたの Azure Translator キー。無料枠は月 200 万文字';

  @override
  String get book_translator_about_ai => '「AI に質問」のサービスを使います。この文での単語の意味も示します';

  @override
  String get book_translator_key => 'キー';

  @override
  String get book_translator_region => 'リージョン';

  @override
  String get book_translator_url => 'API アドレス';

  @override
  String get book_translator_model => 'モデル';

  @override
  String get book_translator_keys_stay =>
      'キーはこのデバイスの安全な保管領域にあります。同期はされず、パスワードで保護したバックアップにのみ含められます。';

  @override
  String get book_translator_show_key => 'キーを表示';

  @override
  String get book_translator_hide_key => 'キーを隠す';

  @override
  String get book_translator_key_failed =>
      'キーをこのデバイスに保存できませんでした。アプリを閉じるまでは使えます。';

  @override
  String get book_form_possessive => '所有格';

  @override
  String get book_form_plural => '複数形';

  @override
  String get book_form_past => '過去形';

  @override
  String get book_form_past_participle => '過去分詞';

  @override
  String get book_form_ing => '現在分詞';

  @override
  String get book_form_third => '三人称単数';

  @override
  String get book_form_comparative => '比較級';

  @override
  String get book_form_superlative => '最上級';

  @override
  String book_form_of(String kinds, String base) {
    return '$base の$kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base の変化形';
  }

  @override
  String get book_lookup_more => 'もっと見る';

  @override
  String get book_lookup_less => '閉じる';

  @override
  String get book_offline_dictionary => 'オフライン辞書';

  @override
  String book_offline_delete_msg(String size) {
    return 'オフライン辞書を削除しますか？使うには再ダウンロードが必要です（$size）。';
  }

  @override
  String get book_offline_delete_failed => '辞書を削除できませんでした。';

  @override
  String book_offline_download(String size) {
    return 'ダウンロード（$size）';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'ダウンロード中… $percent%';
  }

  @override
  String get book_offline_failed => '辞書をダウンロードできませんでした。';

  @override
  String get book_auto_slower => '遅くする';

  @override
  String get book_auto_faster => '速くする';

  @override
  String book_auto_wpm(int words) {
    return '$words語/分';
  }

  @override
  String get book_translate_paragraphs => '段落の下に訳文を表示';

  @override
  String get book_translate_paragraphs_about => '単語を調べるときに選んだ翻訳サービスを使います';

  @override
  String get book_search_all_chapters => 'すべての章を検索';

  @override
  String get book_search_opened_only => 'ダウンロード済みと開いた章だけを検索しました。残りはソースから取得します。';

  @override
  String get book_pictures => '挿絵';

  @override
  String book_picture_number(int number) {
    return '挿絵 $number';
  }

  @override
  String get book_no_pictures => 'この本に挿絵はありません。';

  @override
  String get book_no_pictures_opened => 'これまでに開いた章に挿絵はありません。';

  @override
  String get book_pictures_all_chapters => 'すべての章を調べる';

  @override
  String get book_pictures_opened_only => 'これまでに開いた章だけを調べました。残りはソースから取得します。';

  @override
  String get book_show_in_book => '本の中で見る';

  @override
  String get vocabulary => '単語帳';

  @override
  String get vocabulary_empty => '本の検索カードで保存した単語がここに表示されます。';

  @override
  String get vocabulary_go_to_place => 'その場所へ';

  @override
  String get vocabulary_book_gone => 'その本はもうライブラリにありません。';

  @override
  String get vocabulary_all_books => 'すべての本';

  @override
  String get vocabulary_review => '復習';

  @override
  String vocabulary_review_today(int count) {
    return '今日は$count語';
  }

  @override
  String get vocabulary_review_nothing => '復習する単語はありません';

  @override
  String vocabulary_review_waits(String when) {
    return '復習する単語はありません · 次回：$when';
  }

  @override
  String vocabulary_review_next(String when) {
    return '次回：$when';
  }

  @override
  String get vocabulary_when_later => '今日このあと';

  @override
  String get vocabulary_when_tomorrow => '明日';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    return '今日は残り$count語';
  }

  @override
  String get vocabulary_review_show => '答えを見る';

  @override
  String get review_again => 'もう一度';

  @override
  String get review_hard => '難しい';

  @override
  String get review_good => '正解';

  @override
  String get review_easy => '簡単';

  @override
  String review_days(int count) {
    return '$count日';
  }

  @override
  String get vocabulary_review_done => '今日の分は終わりです';

  @override
  String vocabulary_review_count(int count) {
    return '$count語を復習しました';
  }

  @override
  String get vocabulary_review_more => 'あと10語';

  @override
  String get anki_add => 'Ankiに追加';

  @override
  String get anki_export => 'Anki用に書き出す';

  @override
  String get anki_added => 'Ankiに追加しました';

  @override
  String anki_send(int count) {
    return '新しい単語を$count語送る';
  }

  @override
  String anki_sent(int count) {
    return '$count語をAnkiに送りました';
  }

  @override
  String get anki_updated => 'Ankiで更新しました';

  @override
  String get anki_connect_missing => 'AnkiConnectアドオンを入れたAnkiを開いてから追加してください。';

  @override
  String get anki_mobile_missing => 'カードを追加するにはAnkiMobileをインストールしてください。';

  @override
  String anki_failed(String error) {
    return 'Ankiがカードを受け付けませんでした：$error';
  }

  @override
  String get anki_settings => 'Ankiカード';

  @override
  String get anki_button => 'ワンタップでカード';

  @override
  String get anki_button_info => '単語カードのボタンですぐに Anki に追加';

  @override
  String get anki_word_audio => '単語の音声';

  @override
  String get anki_picture => '画像';

  @override
  String get anki_deck => 'デッキ';

  @override
  String get anki_note_type => 'ノートタイプ';

  @override
  String get anki_front_field => '表面のフィールド';

  @override
  String get anki_back_field => '裏面のフィールド';

  @override
  String get anki_profile => 'AnkiMobileのプロファイル（任意）';

  @override
  String local_scan_failed(String error) {
    return '本のフォルダを読み込めませんでした：$error';
  }

  @override
  String library_save_failed(String reason) {
    return 'ライブラリを保存できませんでした：$reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 冊がまだ iCloud にあります。Wi-Fi 接続時か開いたときに章を読み込みます',
      one: '1 冊がまだ iCloud にあります。Wi-Fi 接続時か開いたときに章を読み込みます',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names を読み込めません：破損しているか DRM で保護されています';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names を開けません：フォルダが移動したか、ドライブまたは iCloud へのアクセスが失われた可能性があります';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names を開けません：フォルダにアクセスできなくなりました。選び直してください。';
  }

  @override
  String get book_note_hint => 'メモを追加';

  @override
  String get book_finished => '最後まで読みました';

  @override
  String book_next(String name) {
    return '次: $name';
  }

  @override
  String get book_theme_auto => '自動';

  @override
  String get book_theme_white => 'ホワイト';

  @override
  String get book_theme_paper => 'ペーパー';

  @override
  String get book_theme_calm => 'カーム';

  @override
  String get book_theme_focus => 'フォーカス';

  @override
  String get book_theme_quiet => 'クワイエット';

  @override
  String get book_theme_night => 'ナイト';

  @override
  String get book_theme_custom => 'カスタム';

  @override
  String get book_font => 'フォント';

  @override
  String get book_font_original => 'オリジナル';

  @override
  String get book_font_zh => '中国語の本のフォント';

  @override
  String book_font_delete_msg(String size) {
    return 'このフォントを削除しますか？使うには再ダウンロードが必要です（$size）。';
  }

  @override
  String get book_font_failed => 'フォントをダウンロードできませんでした。';

  @override
  String get book_view => '表示';

  @override
  String get book_view_books => '本の表示';

  @override
  String get book_view_web => 'ウェブ小説の表示';

  @override
  String get book_view_pages => 'ページ';

  @override
  String get book_view_scroll => 'スクロール';

  @override
  String get book_stop_at_chapter_ends => '章の終わりで止める';

  @override
  String get book_page_turn => 'ページめくり';

  @override
  String get book_turn_slide => 'スライド';

  @override
  String get book_turn_curl => 'めくり';

  @override
  String get book_turn_fade => 'フェード';

  @override
  String get book_turn_none => 'なし';

  @override
  String get book_two_pages => '横長の画面では見開き';

  @override
  String get book_taps => 'タップ';

  @override
  String get book_taps_margins => '左右でめくる';

  @override
  String get book_taps_forward => '両側で次へ';

  @override
  String get book_taps_none => '操作表示のみ';

  @override
  String get book_layout => 'レイアウト';

  @override
  String get book_line_spacing => '行間';

  @override
  String get book_as_book => '本のまま';

  @override
  String get book_margins => '余白';

  @override
  String get book_line_length => '行の長さ';

  @override
  String get book_character_spacing => '文字間隔';

  @override
  String get book_word_spacing => '単語間隔';

  @override
  String get book_paragraphs => '段落';

  @override
  String get book_paragraphs_indent => '字下げ';

  @override
  String get book_paragraphs_spaced => '段落間を空ける';

  @override
  String get book_justify => '両端揃え';

  @override
  String get book_hyphenate => 'ハイフネーション';

  @override
  String get book_bold => '文字を太く';

  @override
  String get book_publisher_styles => '本のデザイン';

  @override
  String get book_horizontal_text => '横書き';

  @override
  String get book_vertical_text => '縦書き';

  @override
  String get book_marks => 'マーク';

  @override
  String get book_no_marks => 'まだ何もありません。上のしおりをタップするか、文字を選んでハイライトします。';

  @override
  String get book_no_notes => 'メモはまだありません。文字を選んで追加します。';

  @override
  String book_note_line(String note) {
    return 'メモ：$note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return '$page/$total ページ';
  }

  @override
  String get book_other_buttons => 'ほかのボタン';

  @override
  String get book_jump_title => '移動';

  @override
  String get book_jump_page => 'ページ';

  @override
  String get book_jump_chapter => '章';

  @override
  String get book_jump_percent => 'パーセント';

  @override
  String get book_line_guide => 'ラインガイド';

  @override
  String get book_status_line => 'ステータス行';

  @override
  String get book_show_page => 'ページ番号';

  @override
  String get book_show_place => 'ページ番号または章番号';

  @override
  String get book_show_pages_left => '章の残りページ';

  @override
  String get book_show_time_left => '章の残り時間';

  @override
  String get book_show_percent => '本全体の割合';

  @override
  String get book_read_aloud => '読み上げ';

  @override
  String get book_nothing_to_read => 'ここには読み上げる内容がありません';

  @override
  String get book_sleep_timer => 'スリープタイマー';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes分';
  }

  @override
  String get book_sleep_chapter_end => '章の終わり';

  @override
  String get sleep_episode_end => 'エピソードの終わり';

  @override
  String get sleep_timer_paused => 'スリープタイマーで一時停止しました';

  @override
  String sleep_timer_again(String length) {
    return 'スリープタイマーをもう一度設定しました: $length';
  }

  @override
  String get sleep_time_left => '残り時間';

  @override
  String get sleep_set_for => '設定時間';

  @override
  String get sleep_stops_at => '停止時刻';

  @override
  String sleep_stops_at_time(String time) {
    return '$time に停止';
  }

  @override
  String get sleep_or_at_end => 'または次の終わりで停止';

  @override
  String get sleep_this_chapter => 'この章';

  @override
  String get sleep_this_file => 'このファイル';

  @override
  String get sleep_this_episode => 'このエピソード';

  @override
  String get sleep_the_book => 'この本';

  @override
  String get sleep_whole_book => '本全体';

  @override
  String sleep_in(String time) {
    return 'あと$time';
  }

  @override
  String get tts_back_to_voice => '読み上げている箇所に戻る';

  @override
  String get tts_voice_automatic => '自動';

  @override
  String get tts_voice_system => 'システムの音声';

  @override
  String get book_voice => '音声';

  @override
  String get book_voice_premium => 'プレミアム';

  @override
  String get book_voice_enhanced => '拡張';

  @override
  String get book_voice_download => 'より良い Apple の音声を入手';

  @override
  String get book_voice_download_how =>
      'Tabiyomi ではなく iOS の「設定」アプリ（灰色の歯車）を開き、「アクセシビリティ」›「リーダーと読み上げ」›「声」で言語を選び、「拡張」または「プレミアム」と付いた声をダウンロードしてください。ここに表示されるようになります。';

  @override
  String get speech_rules => '読み方のルール';

  @override
  String get speech_rules_empty => 'ルールは、音声が読み上げる前に、名前や語句を指定した読み方に置き換えます。';

  @override
  String get speech_rule_add => 'ルールを追加';

  @override
  String get speech_rule_edit => 'ルールを編集';

  @override
  String get speech_rule_find => '検索';

  @override
  String get speech_rule_replace => '読み替え';

  @override
  String get speech_rule_regex => '正規表現';

  @override
  String get speech_rule_sample => 'サンプル文';

  @override
  String get speech_rule_silent => '読み上げない';

  @override
  String speech_rule_sounds(String text) {
    return '読み上げ：$text';
  }

  @override
  String get speech_rule_deleted => 'ルールを削除しました';

  @override
  String get removed_from_library => 'ライブラリから削除しました';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品をライブラリから削除しました',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files => 'インポートしたファイルごとライブラリから削除しました';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品を既読にしました',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品を未読にしました',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'このカテゴリにはまだ作品がありません';

  @override
  String get empty_category_hint => 'ライブラリで作品を長押しして選択し、カテゴリを設定してください。';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$titles 作品に新しいチャプター $chapters 件',
      zero: '新しいチャプターはありません',
    );
    return '$_temp0';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$titles 作品に新しいエピソード $chapters 件',
      zero: '新しいエピソードはありません',
    );
    return '$_temp0';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更新設定により $count 作品をスキップしました',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => '更新エラーをクリアしました';

  @override
  String get scale_type_fill_screen => '画面いっぱい';

  @override
  String get scale_type_shrink => '縮小のみ';

  @override
  String get danmaku_outline_thin => '細い';

  @override
  String get danmaku_outline_thick => '太い';

  @override
  String get danmaku_no_outline => '縁取りなし';

  @override
  String get player_finding_video => '動画を探しています';

  @override
  String get player_other_servers => '別のサーバーを試す';

  @override
  String get player_release_to_cancel => '指を離すとキャンセル';

  @override
  String get player_video_failed => 'この動画を読み込めませんでした';

  @override
  String player_video_failed_from(String source) {
    return '$source の動画を読み込めませんでした';
  }

  @override
  String get danmaku_no_limit => '無制限';

  @override
  String get danmaku_white => 'すべて白色';

  @override
  String get reload_chapter => 'チャプターを再読み込み';

  @override
  String get downloads_disk_full => '空き容量が足りません。ダウンロードを一時停止しました。';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count チャプターをキューに追加しました。ダウンロードは一時停止中です。',
      one: '1 チャプターをキューに追加しました。ダウンロードは一時停止中です。',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count エピソードをキューに追加しました。ダウンロードは一時停止中です。',
      one: '1 エピソードをキューに追加しました。ダウンロードは一時停止中です。',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => '最終バックアップ';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    return '今のライブラリにはマンガ $manga 件、アニメ $anime 件、小説 $novels 件があります。';
  }

  @override
  String get device_sync_leave_message =>
      'こちらでもあちらでも、何も削除されません。その間にここで削除したものは、このデバイスが再び参加すると戻ります。';

  @override
  String get sync_between_devices => '自分の端末どうし';

  @override
  String get sync_through_storage => '自分のストレージ経由';

  @override
  String get sync_pair_with => '端末やサーバーとペアリング';

  @override
  String get sync_pair_with_summary => 'QRコードを読み取るかリンクを貼り付け';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': '端末',
    });
    return 'ほかの端末をこの$_temp0とペアリング';
  }

  @override
  String get sync_let_others_summary => 'アプリを開いている間、ライブラリを預かります';

  @override
  String get webdav_summary => 'Nextcloud、NAS、自分のサーバー';

  @override
  String get webdav_address => 'アドレス';

  @override
  String get webdav_address_invalid => 'アドレスではありません';

  @override
  String get webdav_change => 'アドレスを変更';

  @override
  String get webdav_connect => '接続';

  @override
  String sync_with_name(String name) {
    return '$name と';
  }

  @override
  String get sync_other_way => '別の方法で同期';

  @override
  String get sync_stop_storage_message => 'この端末でもストレージでも何も削除されません。';

  @override
  String get storage_away => 'ストレージに接続できません';

  @override
  String get storage_away_help => '接続とアドレスを確認してください。';

  @override
  String get storage_certificate => 'その証明書はこの端末で信頼されていません。';

  @override
  String get storage_sign_in => '名前かパスワードが違います。';

  @override
  String get storage_forbidden => 'このアカウントではそこにファイルを保存できません。';

  @override
  String get storage_not_found => 'このアドレスには何もありません。';

  @override
  String get storage_not_webdav => 'このアドレスは WebDAV として応答しません。';

  @override
  String get storage_conflict => 'ストレージがファイルを置けませんでした。アドレスを確認してください。';

  @override
  String get storage_locked => 'ストレージのファイルがロックされています。後でもう一度お試しください。';

  @override
  String get storage_full => 'ストレージがいっぱいです。';

  @override
  String get storage_other => 'ストレージがエラーを返しました。';

  @override
  String storage_file_damaged(String device) {
    return 'ストレージにある $device のファイルが壊れているため、除外しました。';
  }

  @override
  String storage_file_newer(String device) {
    return '$device の Tabiyomi は新しいバージョンです。取り込むにはこの端末を更新してください。';
  }

  @override
  String get storage_device_unnamed => '別の端末';

  @override
  String get storage_devices_none => 'まだどの端末も同期していません';

  @override
  String get storage_forget_message => 'そのファイルはストレージから削除されます。同期済みの内容は端末に残ります。';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': '端末',
    });
    return 'ほかの端末がこの$_temp0のライブラリを引き継ぎます';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': '端末',
    });
    return 'この$_temp0がほかの端末からすべてを受け取ります';
  }

  @override
  String get sync_upload_storage_info =>
      'ほかの端末にもある項目は、この端末のデータで上書きされます。向こうでは何も削除されません。';

  @override
  String get sync_download_storage_info => 'ストレージからすべてを取り込みます。この端末では何も削除されません。';

  @override
  String get storage_forget_unnamed => '別の端末を削除しますか？';

  @override
  String get download_video_quality => '動画の画質';

  @override
  String get download_video_quality_subtitle =>
      'ソースが複数の動画を提供している場合に、エピソードのダウンロードで選ぶ動画です。';

  @override
  String get download_video_first => 'ソースの先頭';

  @override
  String get download_video_best => '最高画質';

  @override
  String get download_video_smallest => '最小サイズ';

  @override
  String get keep_screen_on_while_downloading => 'ダウンロード中は画面をオンにしておく';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'iOS 26 以降、自分で始めたダウンロードは画面をロックしても続きます。ほかはまもなく止まります。';

  @override
  String get default_category => 'デフォルトカテゴリ';

  @override
  String get default_category_description => 'ライブラリに追加した作品を入れるカテゴリ';

  @override
  String get default_category_ask => '毎回確認';

  @override
  String get default_category_none => 'カテゴリなし';

  @override
  String added_to_category(String name) {
    return '$nameに追加しました';
  }

  @override
  String get change => '変更';

  @override
  String get mark_all_as_read => 'すべて既読にする';

  @override
  String get marked_as_read => '既読にしました';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'マンガ',
      'anime': 'アニメ',
      'other': 'マンガとアニメ',
    });
    return 'このバックアップを現在のライブラリに統合するか、$_temp0だけを置き換えるか選択してください。';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'マンガ',
      'anime': 'アニメ',
      'other': 'マンガとアニメ',
    });
    return '現在の$_temp0を削除し、このバックアップのもので置き換えます。それ以外はそのままです。';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'マンガ',
      'anime': 'アニメ',
      'other': 'マンガとアニメ',
    });
    return '$_temp0を置き換える準備ができました';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'マンガ',
      'anime': 'アニメ',
      'other': 'マンガとアニメ',
    });
    return '現在の$_temp0$currentCount作品を削除し、バックアップの$backupCount作品に置き換えます。ローカルの本を含め、それ以外はそのままです。ロールバックしない限り元に戻せません。';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'マンガ',
      'anime': 'アニメ',
      'other': 'マンガとアニメ',
    });
    return '$_temp0をバックアップの$count作品に置き換えました。';
  }

  @override
  String get skip_intro_length => 'スキップの長さ';

  @override
  String get danmaku_delay => '弾幕のずれ';

  @override
  String get danmaku_delay_hint => '弾幕が早すぎるときは +、遅すぎるときは - に。この作品だけに保存されます。';

  @override
  String get fullscreen_phone_info => '読書中は時刻とバッテリー残量を隠します。';

  @override
  String get restore_kotatsu_warning =>
      'マンガとそのカテゴリをバックアップの内容に置き換えます。アニメ、小説、ローカルの本はそのままです。チャプターと読書の進み具合は引き継がれません。';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未インストールのソースが$count件あります：$names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'AI に質問';

  @override
  String get ask_grammar => '文法';

  @override
  String get ask_simpler => 'やさしく';

  @override
  String get ask_background => '背景知識';

  @override
  String get ask_field_hint => '自由に質問';

  @override
  String get ask_send => '送信';

  @override
  String get ask_stop => '停止';

  @override
  String get ask_thinking => '考えています…';

  @override
  String ask_asking(String service) {
    return '$serviceに問い合わせています…';
  }

  @override
  String get ask_this_iphone => 'この iPhone';

  @override
  String get ask_my_computer => '自分のパソコン';

  @override
  String get ask_other_address => '別のアドレス';

  @override
  String ask_stood_in(String problem) {
    return '$problem代わりにこの iPhone が答えました。';
  }

  @override
  String get ask_settings => '「AI に質問」の設定';

  @override
  String ask_fail_no_key(String service) {
    return '$serviceのキーがまだありません。';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$serviceにはアドレスとモデルが必要です。';
  }

  @override
  String ask_fail_key(String service) {
    return '$serviceがキーを受け付けませんでした。';
  }

  @override
  String ask_fail_credit(String service) {
    return '$serviceのアカウントの残高がありません。';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service が上限に達しました。';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '1分あたり $count トークン',
      'tokens_day': '1日あたり $count トークン',
      'requests_day': '1日あたり $count 回',
      'other': '1分あたり $count 回',
    });
    return '$service がこのモデルに認めているのは$_temp0までです。';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return '$seconds秒後に自動で続けます。';
  }

  @override
  String ask_limit_try_in(String time) {
    return '$time後にもう一度お試しください。';
  }

  @override
  String get ask_limit_try_later => 'しばらくしてからもう一度お試しください。';

  @override
  String get ask_other_model => '別のモデル';

  @override
  String get ask_other_translator => '別の翻訳';

  @override
  String ask_fail_network(String service) {
    return '$serviceに接続できません。通信環境を確認してください。';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$serviceの応答に時間がかかりすぎました。';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$serviceがこの質問をブロックしました。';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$serviceは $model で回答できません。別のモデルを選んでください。';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model には$serviceの有料アカウントが必要です。別のモデルを選んでください。';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'この$serviceのキーでは $model を使えません。別のモデルを選んでください。';
  }

  @override
  String ask_fail_too_long(String service) {
    return '$serviceには長すぎます。選択範囲を短くしてください。';
  }

  @override
  String ask_fail_server(String service) {
    return '$service側で問題が起きています。後でもう一度お試しください。';
  }

  @override
  String ask_fail_empty(String service) {
    return '$serviceから回答がありませんでした。';
  }

  @override
  String get ask_fail_cut => '回答は長さの上限で途切れました。';

  @override
  String get ask_stopped => '停止しました。';

  @override
  String ask_fail_error(String service, String detail) {
    return '$serviceは回答できませんでした：$detail';
  }

  @override
  String get ask_device_off =>
      '本体のモデルを使うには、iPhone の「設定」で Apple Intelligence をオンにしてください。';

  @override
  String get ask_device_downloading => 'iPhone はまだモデルをダウンロード中です。';

  @override
  String get ask_device_ineligible => 'この iPhone では Apple のモデルを使えません。';

  @override
  String get ask_device_old => 'Apple のモデルには iOS 26 が必要です。';

  @override
  String get ask_device_language => 'この iPhone のモデルはこの言語に対応していません。';

  @override
  String get ask_device_about => '無料・オフライン。内容は iPhone の外に出ません';

  @override
  String get ask_keyless_note => 'キー不要・無料：1分間に2問まで。';

  @override
  String ask_sent(String service) {
    return '$serviceには、選択した部分、その文と段落、書名と著者、あなたの質問が送られます。';
  }

  @override
  String get ask_sent_device => 'すべてこの iPhone の中にとどまります。';

  @override
  String get ask_sent_gemini =>
      'Google には、選択した部分、その文と段落、書名と著者、あなたの質問が送られます。無料キーで送った内容は製品の改善に使われることがあります。';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter は、選択した部分、その文と段落、書名と著者、あなたの質問を、モデルを運営する会社に渡します。';

  @override
  String get ask_sent_ovh =>
      'OVHcloud には、選択した部分、その文と段落、書名と著者、あなたの質問が送られます。同社は保存しないとしています。';

  @override
  String get ask_sent_own => '選択した部分、その文と段落、書名と著者、あなたの質問は、入力したアドレスに送られます。';

  @override
  String get ask_none => '未設定';

  @override
  String get ask_group_paid => '有料';

  @override
  String get ask_group_own => '自分の環境';

  @override
  String get ask_key_optional => 'キー（必要な場合）';

  @override
  String get ask_get_key => 'キーを取得';

  @override
  String get ask_choose_model => 'サービスの一覧から選ぶ';

  @override
  String get ask_no_models => 'モデルがありません。';

  @override
  String get ask_models_works => '使えるモデル';

  @override
  String get ask_models_untried => '未確認';

  @override
  String get ask_models_fail => '使えない';

  @override
  String get ask_models_check => '確認';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件すべて確認',
      one: '確認',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return '確認中 $done/$total';
  }

  @override
  String get ask_models_patience => '回答の制限時間';

  @override
  String get ask_models_patience_about => 'これより遅いモデルは「使えない」に入ります。';

  @override
  String get ask_models_check_about => '確認では、各モデルに短い質問を 1 つ送ります。';

  @override
  String get ask_model_credit => '残高が必要';

  @override
  String get ask_model_access => 'このキーでは使えません';

  @override
  String get ask_model_unfit => '質問には答えません';

  @override
  String get ask_model_free => '無料';

  @override
  String ask_model_slow(int seconds) {
    return '$seconds秒を超えた';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds秒';
  }

  @override
  String ask_model_over(int seconds) {
    return '$seconds秒超';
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
  String get ask_sort_both => 'おすすめ順';

  @override
  String get ask_sort_fast => '速い順';

  @override
  String get ask_sort_smart => '賢い順';

  @override
  String get ask_scores_from =>
      '賢い順：Arenaの匿名投票で100モデル中いくつに勝つか。≈は公開時期と価格からの推定です。';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$modelは$seconds秒考えています。';
  }

  @override
  String get ask_testing => 'テスト中…';

  @override
  String get ask_answer_in => '回答の言語';

  @override
  String get ask_save_note => '単語のメモに保存';

  @override
  String get ask_note_saved => '単語のメモに保存しました';

  @override
  String book_lookup_all_senses(int count) {
    return '$count件の語義をすべて表示';
  }

  @override
  String get book_lookup_examples => '例文';

  @override
  String get book_lookup_has_none => '項目なし';

  @override
  String get book_lookup_no_reply => '応答なし';

  @override
  String get book_lookup_arrange => '辞書を並べ替え…';

  @override
  String get book_lookup_wants_key => 'キーが必要';

  @override
  String get book_lookup_keys_languages => 'キーと言語…';

  @override
  String get ask_meaning => 'ここでの意味';

  @override
  String get ask_examples => '例文';

  @override
  String ask_about(String text) {
    return '「$text」について質問';
  }

  @override
  String get ask_again => 'もう一度質問';

  @override
  String get ask_listen => '聞く';

  @override
  String get ask_device_stand_in => 'サービスが答えないときはこの iPhone を使う';

  @override
  String get ask_who => 'どのサービスが答えますか？';

  @override
  String get ask_own_key => '自分のキーを使う';

  @override
  String get ask_own_key_about =>
      'Gemini と Groq は無料。ほかに ChatGPT、Claude、DeepSeek など…';

  @override
  String get ask_add_or_change => '追加・変更…';

  @override
  String get ask_who_answers => '回答するサービス';

  @override
  String get ask_ready => '準備完了';

  @override
  String get ask_not_ready => 'キーが必要';

  @override
  String get ask_add_service => 'サービスを追加';

  @override
  String get ask_add_service_about => '無料、有料、自分のパソコン';

  @override
  String get ask_answers => '回答';

  @override
  String get ask_language => '言語';

  @override
  String get ask_language_app => 'アプリ';

  @override
  String get ask_language_book => '本';

  @override
  String get ask_length => '長さ';

  @override
  String get ask_length_short => '短め';

  @override
  String get ask_length_long => '長め';

  @override
  String get ask_at_once => 'すぐに意味を質問する';

  @override
  String get ask_at_once_about => '「AI に質問」を開くと同時に';

  @override
  String get ask_questions_on_card => 'カードに表示する質問';

  @override
  String get ask_own_question => '自分の質問';

  @override
  String get ask_own_question_hint => 'この単語の語源は？';

  @override
  String ask_use_service(String service) {
    return '$serviceを使う';
  }

  @override
  String ask_remove_service(String service) {
    return '$serviceを削除';
  }

  @override
  String get ask_suggested => 'おすすめ';

  @override
  String ask_works(String service, String seconds) {
    return '正常に動作しています。$serviceが$seconds秒で回答しました。';
  }

  @override
  String get ask_get_free_key => '無料のキーを取得';

  @override
  String get ask_with_free_key => '無料のキーで利用';

  @override
  String get ask_no_key_about => 'キー不要、1分間に2問まで';

  @override
  String get ask_group_free_all => '無料';

  @override
  String get ask_translator_needs => '翻訳に使うサービスを選んでください';

  @override
  String ask_removed(String service) {
    return '$serviceを削除しました';
  }

  @override
  String get manga_reader => 'マンガリーダー';

  @override
  String get downloads_and_storage => 'ダウンロードとストレージ';

  @override
  String get backup_and_sync => 'バックアップと同期';

  @override
  String get group_files_sources => 'ファイルとソース';

  @override
  String get settings_tab_backup => 'バックアップ';

  @override
  String get settings_tab_pages => 'ページ';

  @override
  String get settings_tab_controls => '操作';

  @override
  String get settings_tab_page => 'ページ';

  @override
  String get settings_tab_controls_screen => '操作と画面';

  @override
  String get settings_library_summary => '更新、カテゴリ';

  @override
  String get settings_backup_summary => 'バックアップ、デバイス間の同期';

  @override
  String get settings_voice_per_language => '言語ごとに選択';

  @override
  String settings_needs_on(String name) {
    return '「$name」がオンのときに表示';
  }

  @override
  String settings_needs_off(String name) {
    return '「$name」がオフのときに表示';
  }

  @override
  String settings_needs_value(String name, String value) {
    return '「$name」が「$value」のときに表示';
  }

  @override
  String get settings_needs_dark => 'ダークテーマで表示';

  @override
  String get settings_needs_categories => 'カテゴリがあると表示されます';

  @override
  String get discard_changes => '変更を破棄しますか？';

  @override
  String get discard => '破棄';

  @override
  String get settings_needs_change => '元に戻せる変更があるときに表示';

  @override
  String get flash_frequency => '点滅の頻度';

  @override
  String get flash_length => '点滅の長さ';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nページごと',
      one: '毎ページ',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ミリ秒';
  }

  @override
  String get video_decoding => '映像のデコード';

  @override
  String get group_scripts => 'スクリプト';

  @override
  String get subtitle_appearance => '字幕の見た目';

  @override
  String chapter_numbered(int number) {
    return '第$number章';
  }

  @override
  String get add_files => 'ファイルを追加';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nファイル',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '残り$time';
  }

  @override
  String get downloads_by_title_info => '作品ごとの使用容量を確認して、チャプターやエピソードを削除';

  @override
  String get free_space => '空き容量を増やす';

  @override
  String get delete_read_downloads => '読んだもの・観たものを削除';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ダウンロード$count件',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ダウンロードを$count件削除しました',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'サイズの大きい順';

  @override
  String page_of(int page, int total) {
    return '$page/$totalページ';
  }

  @override
  String get unfinished => '途中のもの';

  @override
  String get source_check_title => 'ソースを確認';

  @override
  String get source_check_subtitle => 'インストール済みの各ソースに最初のページを問い合わせます';

  @override
  String get source_check_start => 'もう一度確認';

  @override
  String get source_check_stop => '中止';

  @override
  String source_check_progress(int done, int total) {
    return '確認中：$total 件中 $done 件が応答';
  }

  @override
  String source_check_last(String when) {
    return '前回の確認：$when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のソースに対応が必要です',
      one: '1 件のソースに対応が必要です',
      zero: '応答したソースはすべて正常です',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => '待機中';

  @override
  String get source_check_asking => '確認中';

  @override
  String get source_check_unchecked => '未確認';

  @override
  String get source_check_works => '正常';

  @override
  String source_check_slow(int seconds) {
    return '使えますが遅いです（$seconds 秒）';
  }

  @override
  String get source_problem_empty => '応答はありますが作品がありません';

  @override
  String get source_problem_browser => 'ブラウザでの認証が必要です';

  @override
  String get source_problem_refused => 'サイトがリクエストを拒否しました';

  @override
  String get source_problem_busy => 'アクセスが多すぎます。しばらくお待ちください';

  @override
  String get source_problem_page_missing => 'ページが見つかりません。サイトが移転した可能性があります';

  @override
  String get source_problem_site_not_found => 'サイトのアドレスが見つかりません';

  @override
  String get source_problem_no_connection => '接続できません';

  @override
  String get source_problem_site_down => 'サイトに不具合が起きています';

  @override
  String get source_problem_timed_out => '時間内に応答がありません';

  @override
  String get source_problem_extension => '拡張機能でエラーが発生しました';

  @override
  String get source_check_open_web => 'WebView で開く';

  @override
  String get source_check_hide => 'ソースを非表示';

  @override
  String source_hidden(String name) {
    return '$name を非表示にしました。「ブラウズ」の絞り込みから再表示できます。';
  }

  @override
  String get sourceless_title => 'ソースのない作品';

  @override
  String get sourceless_none => 'ライブラリの作品はすべてソースがあります';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品',
      one: '1 作品',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'インストール';

  @override
  String get sourceless_installing => 'インストール中';

  @override
  String get missing_sources_title => 'ライブラリが戻りました';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'マンガ $count 作品',
      one: 'マンガ 1 作品',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アニメ $count 作品',
      one: 'アニメ 1 作品',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小説 $count 作品',
      one: '小説 1 作品',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '開くにはソースが $count 件必要です：',
      one: '開くにはソースが 1 件必要です：',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ソースを $count 件インストール',
      one: 'ソースを 1 件インストール',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'インストール中 $index/$count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ソースを $count 件インストールしました',
      one: 'ソースを 1 件インストールしました',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '$name をインストール';
  }

  @override
  String extension_installed(String name) {
    return '$name をインストールしました';
  }

  @override
  String get open => '開く';

  @override
  String get later => '後で';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品のソースはどのリポジトリにもありません。「ソースのない作品」にあります。',
      one: '1 作品のソースはどのリポジトリにもありません。「ソースのない作品」にあります。',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first。';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$firstと$second。';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first、$second、$third。';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品のソースがありません。ソースのあるリポジトリを追加してください。',
      one: '1 作品のソースがありません。ソースのあるリポジトリを追加してください。',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ソースが $count 件ありません。',
      one: 'ソースが 1 件ありません。',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品はまだ開けません。',
      one: '1 作品はまだ開けません。',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'すべてのソースを検索';

  @override
  String get discover => '見つける';

  @override
  String get filter_languages => '言語で絞り込む';

  @override
  String get own_files => '自分のファイル';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'このiPhone内',
      'ipad': 'このiPad内',
      'computer': 'このコンピュータ内',
      'other': 'このデバイス内',
    });
    return '$_temp0';
  }

  @override
  String get shelf_this_season => '今期';

  @override
  String get source_advice_browser => 'WebView で開き、認証を済ませてから再試行してください。';

  @override
  String site_check_title(String site) {
    return '$site が人間かどうかを確認しています';
  }

  @override
  String get site_check_advice => '認証を一度済ませると、このページは自動で読み込まれます。';

  @override
  String get site_check_open => '認証を開く';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品が待っています',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused => 'WebView で開いてください。認証やログインが必要かもしれません。';

  @override
  String get source_advice_busy => '数分待ってから再試行してください。';

  @override
  String get source_advice_page_missing => 'ソースの設定でアドレスを確認するか、拡張機能を更新してください。';

  @override
  String get source_advice_site_not_found => '接続と、ソースの設定にあるアドレスを確認してください。';

  @override
  String get source_advice_no_connection => '接続を確認してから再試行してください。';

  @override
  String get source_advice_site_down => 'しばらくしてから再試行してください。';

  @override
  String get source_advice_timed_out =>
      '再試行するか、WebView で開いてサイトが動いているか確認してください。';

  @override
  String get source_advice_extension => '拡張機能の更新を確認してください。';

  @override
  String source_scrambles_pages(String name) {
    return '$name はページ画像を並べ替えて配信しており、このアプリが実行しない処理が必要です';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': '画像データ',
      'zip': 'ZIP 内のファイル',
      'other': 'テキスト',
    });
    return '$name が返したページは、このアプリではまだ表示できません（$_temp0）';
  }

  @override
  String extension_server_answered(int status) {
    return '拡張機能サーバーが HTTP $status を返しました';
  }

  @override
  String extension_server_silent(int status) {
    return '拡張機能サーバーから何も返されませんでした（HTTP $status）。設定 > ブラウズ > 拡張機能サーバー で、起動していることを確認してください。';
  }

  @override
  String extension_server_unreadable(int status) {
    return '拡張機能サーバーの応答を読み取れませんでした（HTTP $status）';
  }

  @override
  String get episode_details => 'エピソード情報';

  @override
  String get web_episode_info => 'エピソードのタイトルと画像をウェブから取得';

  @override
  String get web_episode_info_info =>
      '配信日、フィラーの印、評価も表示します。作品名を AniList と AniZip に送ります。中国語の作品名は Bangumi にも送ります。';

  @override
  String episode_airs(int number, String day, String time) {
    return '第$number話は$day $timeに放送';
  }

  @override
  String episode_airs_today(int number, String time) {
    return '第$number話は今日 $timeに放送';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return '第$number話は明日 $timeに放送';
  }

  @override
  String chapter_expected(String day) {
    return '$dayごろに新しいチャプターが公開される見込み';
  }

  @override
  String get chapter_expected_today => '今日、新しいチャプターが公開される見込み';

  @override
  String get chapter_expected_tomorrow => '明日、新しいチャプターが公開される見込み';

  @override
  String next_release(String day) {
    return '次の公開：$day';
  }

  @override
  String get next_release_today => '次の公開：今日';

  @override
  String get next_release_tomorrow => '次の公開：明日';

  @override
  String episode_expected(String day) {
    return '$dayごろに新しいエピソードが公開される見込み';
  }

  @override
  String get episode_expected_today => '今日、新しいエピソードが公開される見込み';

  @override
  String get episode_expected_tomorrow => '明日、新しいエピソードが公開される見込み';

  @override
  String get blur_unwatched_pictures => '未視聴エピソードの画像をぼかす';

  @override
  String get blur_unwatched_pictures_info => '次に見るエピソードはぼかしません';

  @override
  String get stall_title => '読み込みに時間がかかっています';

  @override
  String get no_internet => 'インターネットに接続されていません';

  @override
  String get lock_stream_ended => 'ストリームが途切れました';

  @override
  String get lock_file_gone => 'ファイルがありません';

  @override
  String get lock_sound_taken => '別のアプリが音声を使っています';

  @override
  String try_server(String server) {
    return '$server を試す';
  }

  @override
  String get keep_waiting => '待ち続ける';

  @override
  String get load_again => 'もう一度読み込む';

  @override
  String get reader_translate_page => 'ページを翻訳';

  @override
  String get reader_show_original => '原文を表示';

  @override
  String get reader_translating => '翻訳中…';

  @override
  String get reader_reading_page => 'ページを読み取り中';

  @override
  String reader_words_unread(String name) {
    return '$nameはページを読み取れませんでした。';
  }

  @override
  String get reader_load_page_again => 'このページを再読み込み';

  @override
  String get reader_load_again_failed => 'このページを再読み込みできませんでした。';

  @override
  String get reader_go_to_page => 'ページへ移動';

  @override
  String get torrent_waiting => 'トレントを待っています';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ピア $n',
      zero: 'ピアがまだいません',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% ダウンロード済み';
  }

  @override
  String get torrent_no_peers => 'このトレントに応答するピアがありません';

  @override
  String get scrub_pictures => 'シーク中にプレビューを表示';

  @override
  String get scrub_pictures_info => 'シークバーで移動する先の映像を表示します。ストリーミングでは読み込みが少し増えます';

  @override
  String get skip_stream_ads => 'ストリーム内の広告を飛ばす';

  @override
  String get skip_stream_ads_info => '再生とダウンロードで、動画に差し込まれた広告を除きます';

  @override
  String subtitle_key_refused(String source) {
    return '$source: キーが拒否されました';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: 上限に達しました';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: 応答がありません';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: 接続できません';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: 拒否されました';
  }

  @override
  String get subtitle_broken => '開けませんでした';

  @override
  String get subtitle_fragment => '数行しかありません';

  @override
  String get subtitle_other_language => '別の言語です';

  @override
  String subtitle_loaded(String source) {
    return '字幕を読み込みました: $source';
  }

  @override
  String get cast => 'テレビにキャスト';

  @override
  String get cast_searching => 'テレビを探しています…';

  @override
  String get cast_none_found =>
      'Chromecast や Google TV が見つかりません。テレビを同じ Wi-Fi ネットワークに接続してください。';

  @override
  String get cast_local_network => '「設定」で Tabiyomi の「ローカルネットワーク」もオンにしてください。';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Apple TV や AirPlay 対応テレビを選びます';

  @override
  String cast_airplay_play(String device) {
    return '$device で動画を再生';
  }

  @override
  String cast_connecting(String device) {
    return '$device に接続しています…';
  }

  @override
  String cast_reconnecting(String device) {
    return '$device に再接続しています…';
  }

  @override
  String cast_loading(String device) {
    return '$device で読み込んでいます…';
  }

  @override
  String cast_playing_on(String device) {
    return '$device で再生中';
  }

  @override
  String get cast_stop => 'キャストを停止';

  @override
  String get cast_volume => 'テレビの音量';

  @override
  String get cast_torrent => 'トレントの動画はテレビで再生できません。';

  @override
  String get cast_separate_audio =>
      'この音声は別ファイルのため、テレビでは一緒に再生できません。動画に含まれる音声を選んでからキャストしてください。';

  @override
  String cast_format(String device, String format) {
    return '$device は $format の映像を再生できません。';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device は $format の音声を再生できません。';
  }

  @override
  String cast_unreachable(String device) {
    return '$device に接続できませんでした';
  }

  @override
  String cast_unplayable(String device) {
    return '$device はこの動画を再生できませんでした';
  }

  @override
  String cast_lost(String device) {
    return '$device との接続が切れました。テレビでは再生が続いている可能性があります。';
  }

  @override
  String cast_ended(String device) {
    return '$device へのキャストが終了しました';
  }

  @override
  String cast_sound_only(String device) {
    return '$device は音声のみ再生できます';
  }

  @override
  String get cast_no_network => 'キャストするには Wi-Fi ネットワークに接続してください';

  @override
  String get backup_copy_to_sync => '自動バックアップを同期用パソコンにコピー';

  @override
  String get backup_copy_never => 'まだコピーしたバックアップはありません';

  @override
  String backup_copy_last(String when, String size) {
    return '最終コピー: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return '直近のバックアップは同期用パソコンの上限（$size）を超えています';
  }

  @override
  String get backup_copy_update_host => '同期用パソコンにバックアップを保存するには、そちらを更新してください';

  @override
  String get backup_copy_needs_auto => '自動バックアップはオフです';

  @override
  String get settings_needs_sync_computer => '同期用パソコンとペアリングすると表示されます';

  @override
  String get settings_needs_paired => 'このデバイスをペアリングすると表示されます';

  @override
  String get sync_backups_title => '同期用パソコンにあるバックアップ';

  @override
  String get sync_backups_loading => 'バックアップを確認しています…';

  @override
  String get sync_backups_none => 'まだバックアップはありません';

  @override
  String get sync_backups_unreachable => '同期用パソコンに接続できません';

  @override
  String sync_backups_this_device(String name) {
    return '$name（このデバイス）';
  }

  @override
  String get sync_backups_downloading => 'バックアップをダウンロード中';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done / $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'バックアップをダウンロードできませんでした: $error';
  }

  @override
  String get sync_backups_gone => 'このバックアップは同期用パソコンにもうありません';

  @override
  String get device_sync_backups_section => 'ここに保存されたバックアップ';

  @override
  String get device_sync_backups_info =>
      'ペアリング済みのデバイスは最新の自動バックアップをここにコピーします。デバイスごとに直近の5件を保存します。';

  @override
  String get device_sync_backup_delete_title => 'このバックアップを削除しますか？';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'パソコン',
      'other': 'デバイス',
    });
    return '$nameのバックアップのコピー（$when）をこの$_temp0から削除します。';
  }

  @override
  String get notify_new_chapters => '新しいチャプターを通知';

  @override
  String notify_new_chapters_subtitle(String system) {
    return '$systemが許すタイミングで1日数回確認し、新しいチャプターやエピソードを音なしの通知1件でお知らせします。';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Tabiyomiの通知はオフです。$systemの「設定」のTabiyomiで許可してください。';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'iOSの設定で「Appのバックグラウンド更新」がオフのため、アプリを閉じている間は確認されません。';

  @override
  String get notify_new_chapters_restricted =>
      'Androidが Tabiyomi のバッテリー使用を制限しているため、アプリを閉じている間は確認されません。';

  @override
  String get open_settings => '設定を開く';

  @override
  String get turn_on => 'オンにする';

  @override
  String get not_now => '今はしない';

  @override
  String get new_chapters_title => '新しいチャプター';

  @override
  String get new_episodes_title => '新しいエピソード';

  @override
  String get new_chapters_and_episodes_title => '新しいチャプターとエピソード';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品に更新',
      one: '1作品に更新',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'この作品の通知をオフにする';

  @override
  String get unmute_title_notifications => 'この作品の通知をオンにする';

  @override
  String tv_hidden_categories(String all) {
    return 'すべての作品が非表示のカテゴリにあります。\n「$all」で決定ボタンを長押しすると再表示できます。';
  }

  @override
  String get tv_no_match => '一致するアニメはありません';

  @override
  String tv_no_match_in(String category) {
    return '「$category」に一致するアニメはありません';
  }

  @override
  String get tv_filters_match_none =>
      '現在のフィルターに一致するアニメはありません。\n検索の横のボタンで変更できます。';

  @override
  String get recently_added => '最近追加';

  @override
  String get tv_category_empty => 'このカテゴリにはまだアニメがありません。\n作品の詳細ページから追加できます。';

  @override
  String tv_resume_at(String time) {
    return '$time から';
  }

  @override
  String tv_new_count(int count) {
    return '新着 $count';
  }

  @override
  String get decoder_auto_hardware => '自動（ハードウェア）';

  @override
  String get decoder_software => 'ソフトウェア（ハードウェア不使用）';

  @override
  String source_has_episode(String number) {
    return '第$number話あり';
  }

  @override
  String get source_not_there => 'なし';

  @override
  String get source_no_answer => '応答なし';

  @override
  String get source_playing_now => '再生中';

  @override
  String back_to_source(String source) {
    return '$sourceに戻る';
  }

  @override
  String get no_other_source_installed => 'ほかのソースは未インストールです';

  @override
  String get auto_server => 'サーバーを自動で切り替える';

  @override
  String get auto_server_info => '失敗した時や20秒間映らない時';

  @override
  String player_trying_server(String server) {
    return '$serverを試しています';
  }

  @override
  String get stream_stats => '配信の情報';

  @override
  String get stream_stats_info => '解像度、コーデック、速度、ドロップフレームを映像に表示';

  @override
  String stats_ahead(int seconds) {
    return '先読み$seconds秒';
  }

  @override
  String stats_dropped(int count) {
    return 'ドロップ $count';
  }

  @override
  String get mobile_data_quality => 'モバイル通信時の最高画質';

  @override
  String get mobile_data_as_given => 'ソースのまま';

  @override
  String get frame_back => '前のフレーム';

  @override
  String get frame_forward => '次のフレーム';

  @override
  String get skip_mark_start => 'ここから';

  @override
  String get skip_mark_end => 'ここまで';

  @override
  String skip_mark_at(String time) {
    return '現在の映像: $time';
  }

  @override
  String get skip_left_after => 'エンディング後に残る時間';

  @override
  String get frame => 'フレーム';

  @override
  String get unread_only => '未読のみ';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更新から $count 件を削除しました',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'まだ確認していません';

  @override
  String get checked_just_now => 'たった今確認';

  @override
  String checked_when(String when) {
    return '$whenに確認';
  }

  @override
  String get checked_yesterday => '昨日確認';

  @override
  String n_failed(int count) {
    return '$count 件失敗';
  }

  @override
  String get check_now => '今すぐ確認';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'エピソード',
      'other': '話',
    });
    return '新しい$_temp0を通知で受け取る';
  }

  @override
  String get install_the_source => 'ソースをインストール';

  @override
  String get change_source => 'ソースを変更';

  @override
  String get source_not_installed => 'ソースがインストールされていません';

  @override
  String get show_original => '原文を表示';

  @override
  String shown_of_all(int shown, int count) {
    return '$count件中$shown件';
  }

  @override
  String get description_not_loaded => 'あらすじを読み込めませんでした';

  @override
  String retry_n_sources(int count) {
    return '$count件のソースを再試行';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source はインストールされていません';
  }

  @override
  String get no_downloads_hint => 'オフラインで読む・見るためにダウンロードしたものがここに表示されます。';

  @override
  String get delete_watched_downloads => '視聴済みを削除';

  @override
  String get delete_read_only_downloads => '既読を削除';

  @override
  String done_of_total(String done, String total) {
    return '$done / $total';
  }

  @override
  String per_second(String size) {
    return '$size/秒';
  }

  @override
  String get not_set_up => '未設定';

  @override
  String get not_synced_yet => 'まだ同期していません';

  @override
  String synced_with(String time, String host) {
    return '$time（$host）';
  }

  @override
  String n_left(int count) {
    return '残り $count';
  }

  @override
  String n_today(int count) {
    return '今日 $count';
  }

  @override
  String get titles_tile => '作品';

  @override
  String get remove_from_continue => '「続きから」から外す';

  @override
  String get removed_from_continue => '「続きから」から外しました';

  @override
  String get title_page => '作品ページ';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 作品を削除',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'すべての$kindソースを検索';
  }

  @override
  String get search_extensions => '拡張機能を検索';

  @override
  String get reset_filters => 'フィルターをリセット';

  @override
  String pages_left_short(int count) {
    return '残り$countページ';
  }

  @override
  String get book_bilingual => '対訳';

  @override
  String get speech_rules_none => 'ルールはまだありません';

  @override
  String get not_on_this_device => 'この端末にはありません';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'フォルダ「$folder」はこの端末で設定されていません。このファイルがあるフォルダを追加すると開けます。';
  }

  @override
  String get cannot_open_title => '開けません';

  @override
  String get book_cannot_open_title => 'この本は開けません';

  @override
  String get book_tab_look => '見た目';

  @override
  String get book_tab_words => 'ことば';

  @override
  String get book_by_day => '昼';

  @override
  String get book_at_night => '夜';

  @override
  String get book_all_books => 'すべての本';

  @override
  String get book_this_book => 'この本';

  @override
  String get book_own_look => 'この本には専用の見た目があります';

  @override
  String get book_use_all_books => 'すべての本の見た目を使う';

  @override
  String get book_font_add => 'フォントを追加';

  @override
  String get book_font_not_one => 'このファイルはフォントではありません';

  @override
  String get book_font_remove_msg => 'このフォントをアプリから削除しますか？元のファイルは残ります。';

  @override
  String get book_is_finished => '読了';

  @override
  String get books_finished => '読了した本';

  @override
  String get book_mark_finished => '読了にする';

  @override
  String get book_mark_not_finished => '未読了にする';

  @override
  String get book_marked_finished => '読了にしました';

  @override
  String get book_marked_not_finished => '未読了にしました';

  @override
  String get book_search_again => 'もう一度検索';

  @override
  String book_search_not_downloaded(int count) {
    return '$count章は未ダウンロードです';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count章を読み込めませんでした',
    );
    return '$_temp0';
  }

  @override
  String get books_too => '本も同期';

  @override
  String get books_wifi_only => '本は Wi-Fi のみ';

  @override
  String get books_too_summary => 'ローカルの本のファイル（EPUB とテキスト）';

  @override
  String books_in_storage(int count, String size) {
    return '$count 件 · $size。他の端末は開くときに取得します';
  }

  @override
  String get books_title => 'ストレージの本';

  @override
  String get books_none => 'ストレージに本はありません';

  @override
  String books_fetch_all(int count) {
    return 'すべて取得（$count）';
  }

  @override
  String get books_fetch => '取得';

  @override
  String books_fetching(int done, int total) {
    return '取得中 $done/$total';
  }

  @override
  String get books_remove => 'ストレージから削除';

  @override
  String get books_remove_message => 'ストレージから削除されます。端末のファイルは残ります。';

  @override
  String get books_keep_title => 'ストレージにもあります';

  @override
  String books_keep_message(String name) {
    return '「$name」はストレージに残ります。そちらからも削除しますか？';
  }

  @override
  String get books_keep => '残す';

  @override
  String get books_not_in_library => 'ライブラリにありません';

  @override
  String get book_in_storage_badge => 'ストレージにあります';

  @override
  String get book_in_storage => 'この端末にはありません。開くとストレージから取得します。';

  @override
  String get drive_summary => 'Google でログイン';

  @override
  String get drive_sign_in_again => 'もう一度ログイン';

  @override
  String get drive_signed_out => 'Google がこのログインを受け付けなくなりました。もう一度ログインしてください。';

  @override
  String get drive_busy => 'Google から間隔を空けるよう求められました。しばらくして再試行してください。';

  @override
  String get drive_not_signed_in => 'ログインが完了しませんでした';

  @override
  String get drive_waiting => 'ブラウザでログインを完了してから戻ってください。';

  @override
  String get drive_done_page => 'ログインしました。このページは閉じてかまいません。';

  @override
  String place_on_device(String place, String device) {
    return '$deviceでは$place';
  }

  @override
  String place_on_other(String place) {
    return '別の端末では$place';
  }

  @override
  String get place_go => 'そこへ移動';

  @override
  String place_back(String place) {
    return '$placeに戻る';
  }

  @override
  String books_count(int count, String size) {
    return '$count 件 · $size';
  }

  @override
  String get book_dictionary_ja => '日本語の辞書';

  @override
  String get dictionary_other_languages => 'その他';

  @override
  String dictionary_own_about(String size) {
    return '追加した辞書 · オフライン · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return '追加した辞書 · 単語の頻度 · $size';
  }

  @override
  String get dictionary_add => '辞書を追加';

  @override
  String get dictionary_add_about => 'Yomitan のファイル（.zip）';

  @override
  String dictionary_adding(int percent) {
    return '追加中… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name を追加しました';
  }

  @override
  String dictionary_removed(String name) {
    return '$name を削除しました';
  }

  @override
  String get dictionary_not_zip => '.zip ファイルではありません。';

  @override
  String get dictionary_no_index => 'Yomitan の辞書ではありません。index.json がありません。';

  @override
  String get dictionary_format => 'この Yomitan の形式には対応していません。';

  @override
  String get dictionary_empty => 'この辞書には単語も頻度もありません。';

  @override
  String get dictionary_broken => 'ファイルが壊れています。';

  @override
  String get dictionary_not_added => '辞書を追加できませんでした。';

  @override
  String get dictionary_anki_deck => 'Anki のデッキ';

  @override
  String get dictionary_ranks => '単語の使用頻度';

  @override
  String lookup_top_words(String count) {
    return '上位 $count';
  }

  @override
  String get dictionary_look_up => '単語を調べる';

  @override
  String get dictionary_recent => '最近調べた単語';

  @override
  String get dictionary_recent_none => '調べた単語はここに表示されます';

  @override
  String get dictionary_cleared => 'リストを消去しました';

  @override
  String get download_limits => '上限';

  @override
  String get download_room => 'ダウンロードの容量';

  @override
  String get download_room_desc => '先読みと自動ダウンロードはここで止まります';

  @override
  String get download_hours_only => '決まった時間だけ';

  @override
  String get download_hours_only_desc =>
      '自動で追加されたものはその時間まで待ち、自分で始めたものはすぐに始まります';

  @override
  String get download_hours_from => '開始';

  @override
  String get download_hours_to => '終了';

  @override
  String get waiting_for_room => '空き容量を待っています';

  @override
  String waiting_until(String time) {
    return '$time まで待機';
  }

  @override
  String get download_room_full => 'ダウンロードが上限に達しています';

  @override
  String download_room_full_ask(String size) {
    return '$size 以上を使っています。それでもダウンロードしますか？';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'ダウンロードが $size に達しました。$count 件が空きを待っています。';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return '自動で追加されたものは $from から $to にダウンロードします。$count 件が待機中です。';
  }

  @override
  String get download_room_raise => '上限を上げる';

  @override
  String get download_now => '今すぐダウンロード';

  @override
  String get tracker_volumes => '巻数';

  @override
  String get bangumi_token => 'アクセストークン';

  @override
  String get bangumi_token_how =>
      'Bangumi のページでアクセストークンを作成し、コピーしてここに貼り付けます。有効期限は最長 1 年です。';

  @override
  String get bangumi_token_open => 'Bangumi のトークンページを開く';

  @override
  String get bangumi_token_refused => 'Bangumi はこのトークンを受け付けませんでした';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bangumi のトークンはあと $days 日で期限切れです',
      zero: 'Bangumi のトークンは今日で期限切れです',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => '新しいトークン';

  @override
  String tracker_dropped_at(int number) {
    return '$number で中断';
  }

  @override
  String tracker_counted_episode(int number) {
    return '第 $number 話まで記録しました';
  }

  @override
  String tracker_counted_chapter(int number) {
    return '第 $number 章まで記録しました';
  }

  @override
  String get tracker_nothing_to_count => '最後まで記録済みです';

  @override
  String get danmaku_find => '弾幕を探す';

  @override
  String get danmaku_other_sites => '他のサイト';

  @override
  String danmaku_comments_count(String count) {
    return 'コメント $count 件';
  }

  @override
  String get danmaku_from_source => 'ソースから';

  @override
  String get danmaku_from_other_sites => '他のサイトの弾幕';

  @override
  String get danmaku_searching => '検索中';

  @override
  String get danmaku_not_there => '見つかりません';

  @override
  String get danmaku_choose => '選ぶ';

  @override
  String get danmaku_use_it => '使う';

  @override
  String danmaku_no_answer(String site) {
    return '$site から応答がありません';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return '長さ $theirs、この動画は $ours';
  }

  @override
  String get danmaku_unsure_season => '不確か：別のシーズンかもしれません';

  @override
  String danmaku_unsure_name(String name) {
    return '不確か：「$name」として見つかりました';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '「$show」はありますが、この回はありません';
  }

  @override
  String danmaku_video_length(String length) {
    return 'この動画の長さは $length';
  }

  @override
  String get danmaku_choose_show => '作品を選ぶ';

  @override
  String get danmaku_choose_episode => '話数を選ぶ';

  @override
  String get danmaku_choice_stays => '選んだ内容はこの作品に保存され、次の話も自動で続きます。';

  @override
  String get danmaku_search_again => '自動で探し直す';

  @override
  String next_in(int seconds) {
    return '$seconds秒後に次へ';
  }
}
