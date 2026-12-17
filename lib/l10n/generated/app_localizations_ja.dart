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
  String last_entry_delete_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
    Object mediaType,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この$mediaTypeのすべての$count個の$entryTypePluralをライブラリから削除しようとしています。',
      one: 'この$mediaTypeの唯一の$entryTypeをライブラリから削除しようとしています。',
    );
    return '$_temp0\nこれにより、$mediaType全体もライブラリから削除されます。\n\n注：ファイル自体は削除されません。';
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
    return '圧縮が高い=スペースが少ないがCPUが多い。デフォルト: $level';
  }

  @override
  String get comfortable_grid => '快適グリッド';

  @override
  String get cover_only_grid => 'カバーのみグリッド';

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
  String get local_source => 'ローカルソース';

  @override
  String get tabs => 'タブ';

  @override
  String get show_category_tabs => 'カテゴリタブを表示';

  @override
  String get show_numbers_of_items => 'アイテム数を表示';

  @override
  String get other => 'その他';

  @override
  String get show_continue_reading_buttons => '読み続けるボタンを表示';

  @override
  String get show_continue_watching_buttons => '視聴を続けるボタンを表示';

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
  String get migrate => '移行';

  @override
  String get mass_migration_title => '一括移行';

  @override
  String get mass_migration_leave_title => '移行を中止しますか？';

  @override
  String get mass_migration_leave_msg => '移行済みの作品はそのままで、残りは移行されません。';

  @override
  String get mass_migration_preview_items => 'プレビューアイテム';

  @override
  String get mass_migration_destination_source => '移行先のソース';

  @override
  String get mass_migration_no_library_items => '一括移行できるライブラリの項目がありません。';

  @override
  String get mass_migration_no_destination_sources =>
      '利用できるインストール済みの移行先ソースがありません。';

  @override
  String get mass_migration_installed => 'インストール済み';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => '移行先のソースを選択';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source・$languageで一致を検索中';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return '$total件中$current件目を処理中';
  }

  @override
  String get mass_migration_waiting_next_item => '次の項目まで2秒待機中...';

  @override
  String get mass_migration_waiting_next_migration => '次の移行まで2秒待機中...';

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
    return '移行対象に選択: $count';
  }

  @override
  String get mass_migration_finish_review => '確認を完了';

  @override
  String mass_migration_migrate_selected(int count) {
    return '選択した項目を移行 ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '選択した項目を$sourceへ移行中';
  }

  @override
  String get mass_migration_no_items_selected => '移行する項目が選択されていません。';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return '$total件中$current件目を移行中';
  }

  @override
  String get mass_migration_complete => '一括移行が完了しました';

  @override
  String get mass_migration_complete_success_message => '選択したすべての項目を正常に処理しました。';

  @override
  String get mass_migration_complete_partial_message =>
      '移行は完了しましたが、手動での対応が必要な項目が残っています。';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => '処理済み';

  @override
  String get mass_migration_matched => '一致';

  @override
  String get mass_migration_migrated => '移行済み';

  @override
  String get mass_migration_skipped => 'スキップ';

  @override
  String get mass_migration_failed => '失敗';

  @override
  String get mass_migration_failed_items => 'Failed Items';

  @override
  String get mass_migration_exit => 'Exit Mass Migration';

  @override
  String get mass_migration_no_destination_match => '移行先に一致するものが見つかりません';

  @override
  String get mass_migration_no_destination_chapters =>
      '移行先に章がないため、この作品は移行できません。';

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
  String get mass_migration_source_chapters => '移行元のチャプター';

  @override
  String get mass_migration_destination_chapters => '移行先のチャプター';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countチャプター',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '移行元$countチャプター',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '移行先$countチャプター',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'チャプターが見つかりません。';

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
  String get mass_migration_unknown_chapter => '不明なチャプター';

  @override
  String get migrate_confirm => '別のソースに移行';

  @override
  String get clean_database => 'データベースをクリーン';

  @override
  String cleaned_database(num x) {
    return 'データベースがクリーンされました！$x個のエントリが削除されました';
  }

  @override
  String get clean_database_desc => 'これによりライブラリに追加されていないすべてのアイテムが削除されます！';

  @override
  String get incognito_mode => 'シークレットモード';

  @override
  String get incognito_mode_description => '読取履歴を一時停止';

  @override
  String get downloaded_only => 'ダウンロード済みのみ';

  @override
  String get downloaded_only_description => 'ライブラリにダウンロード済みエントリのみを表示';

  @override
  String get download_queue => 'ダウンロードキュー';

  @override
  String get categories => 'カテゴリ';

  @override
  String get statistics => '統計';

  @override
  String get settings => '設定';

  @override
  String get about => 'について';

  @override
  String get open_source_licenses => 'オープンソースライセンス';

  @override
  String get open_source_licenses_subtitle => 'Mangayomiが使用しているパッケージとそのライセンス';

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
  String get app_language => 'アプリ言語';

  @override
  String get default_subtitle_language => 'デフォルト字幕言語';

  @override
  String get appearance => '外観';

  @override
  String get theme => 'テーマ';

  @override
  String get dark_mode => 'ダークモード';

  @override
  String get follow_system_theme => 'システムテーマに従う';

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get pure_black_dark_mode => '純黒ダークモード';

  @override
  String get tint_surfaces_with_palette => 'サーフェスをパレットで色付け';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      '以前のように、背景・カード・バーを選んだパレットで色付けします。オフにすると中立色のままで、パレットはアクセントだけに使われます。';

  @override
  String get timestamp => 'タイムスタンプ';

  @override
  String get relative_timestamp => '相対タイムスタンプ';

  @override
  String get relative_timestamp_short => '短い(今日、昨日)';

  @override
  String get relative_timestamp_long => '長い(短い+、n日前)';

  @override
  String get date_format => '日付形式';

  @override
  String get reader => 'リーダー';

  @override
  String get refresh => '更新';

  @override
  String get reader_subtitle => '読取モード、表示、ナビゲーション';

  @override
  String get default_reading_mode => 'デフォルト読取モード';

  @override
  String get reading_mode_vertical => '垂直';

  @override
  String get reading_mode_left_to_right => '左から右へ';

  @override
  String get reading_mode_right_to_left => '右から左へ';

  @override
  String get reading_mode_vertical_continuous => '垂直連続';

  @override
  String get reading_mode_webtoon => 'ウェブトゥーン';

  @override
  String get double_tap_animation_speed => 'ダブルタップアニメーション速度';

  @override
  String get normal => '普通';

  @override
  String get fast => '速い';

  @override
  String get no_animation => 'アニメーションなし';

  @override
  String get animate_page_transitions => 'ページ遷移をアニメーション化';

  @override
  String get crop_borders => '境界をトリミング';

  @override
  String get downloads => 'ダウンロード';

  @override
  String get download_location => 'ダウンロード場所';

  @override
  String get custom_location => 'カスタムロケーション';

  @override
  String get only_on_wifi => 'Wi-Fiのみ';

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
      'ライブラリの更新後、ライブラリに登録済みの作品の新しい未読チャプターをダウンロードキューに追加します。';

  @override
  String get download_new_chapters_included => 'これらのカテゴリーのみ';

  @override
  String get download_new_chapters_excluded => 'これらのカテゴリーを除く';

  @override
  String get download_new_chapters_all_categories => 'すべてのカテゴリー';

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
      'これは、非公式またはおそらく不正にフラグが付いた拡張機能がアプリ内でNSFW（18+）コンテンツをサーフェスするのを防ぎません';

  @override
  String get version => 'バージョン';

  @override
  String get check_for_update => '更新を確認';

  @override
  String get release_notes => 'リリースノート';

  @override
  String get logs_on => 'ログを有効にする';

  @override
  String get share_app_logs => 'アプリログを共有';

  @override
  String get no_app_logs => 'logs.txtファイルが利用できません！';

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
  String get remove_from_library_msg => 'ライブラリから外しますか？既読とダウンロードは残ります。';

  @override
  String get completed => '完了';

  @override
  String get ongoing => '進行中';

  @override
  String get on_hiatus => '休止中';

  @override
  String get canceled => 'キャンセル';

  @override
  String get publishing_finished => '出版が終了';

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
  String get in_library => 'ライブラリに追加済み';

  @override
  String get filter_scanlator_groups => 'スキャンレータグループをフィルター';

  @override
  String get reset => 'リセット';

  @override
  String get by_chapter_number => 'チャプター番号別';

  @override
  String get by_episode_number => 'エピソード番号別';

  @override
  String get by_upload_date => 'アップロード日時別';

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
    return '不足している話数: $count';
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
  String get open_in_browser => 'ブラウザーで開く';

  @override
  String get clear_cookie => 'クッキーをクリア';

  @override
  String get show_page_number => 'ページ番号を表示';

  @override
  String get from_library => 'ライブラリから';

  @override
  String get downloaded_chapter => 'ダウンロード済みチャプター';

  @override
  String page(Object page) {
    return '$pageページ';
  }

  @override
  String get global_search => 'グローバル検索';

  @override
  String get color_blend_level => 'カラーブレンドレベル';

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
  String get clear_failed_downloads => '失敗分を消去';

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
    return 'バックアップは復元しましたが、同期サーバーに送れませんでした（$reason）。次の同期が成功するまで、サーバーには古いデータが残ります。';
  }

  @override
  String get sync_sign_in_failed => 'サインインできませんでした';

  @override
  String sync_sign_in_failed_reason(String reason) {
    return 'サインインできませんでした：$reason';
  }

  @override
  String get add_chapters => 'チャプターを追加';

  @override
  String get delete_chapters => 'チャプターを削除しますか？';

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
  String get import_local_file => 'ローカルファイルをインポート';

  @override
  String get import_files => 'ファイル';

  @override
  String get split_epub_chapters => 'チャプターに分割';

  @override
  String get split_epub_chapters_description => '各EPUBチャプターを別のエントリとしてインポート';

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
  String get syncing => '同期中';

  @override
  String get sync_logged => 'ログイン済み';

  @override
  String get syncing_subtitle => 'セルフホストサーバーを通じて複数デバイス間で進行状況を同期します。';

  @override
  String get last_sync => '最終同期';

  @override
  String get sync_login_browser => 'ブラウザでログイン';

  @override
  String get sync_server => '同期サーバーアドレス';

  @override
  String get sync_starting => '同期を開始しています...';

  @override
  String get sync_finished => '同期完了';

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
  String get sync_button_sync => '進行状況を同期';

  @override
  String get sync_button_upload => 'アップロードのみ';

  @override
  String get sync_button_upload_info =>
      'このデバイスのデータは、サーバーにもある項目についてサーバー側のデータを上書きします。サーバー上のデータは削除されません。';

  @override
  String get sync_button_download => 'ダウンロードのみ';

  @override
  String get sync_button_download_info =>
      'サーバーのすべてのデータを取り込みます。このデバイスのデータは削除されません。';

  @override
  String get sync_status_not_configured => '未接続';

  @override
  String get sync_status_checking => '接続を確認中...';

  @override
  String get sync_status_connected => '接続済み';

  @override
  String get sync_status_unauthorized => 'セッションが切れました。再ログインしてください';

  @override
  String get sync_status_unreachable => 'サーバーに接続できません';

  @override
  String get sync_section_general => '一般';

  @override
  String get sync_on => '同期を有効化';

  @override
  String get sync_auto => '自動同期';

  @override
  String get sync_auto_warning => '自動同期は現在実験的な機能です！';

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
  String get dialog_confirm => '確認';

  @override
  String get description => '説明';

  @override
  String get reorder_navigation => 'ナビゲーションをカスタマイズ';

  @override
  String get reorder_navigation_description =>
      'ニーズに合わせて各ナビゲーションを並べ替えたり切り替えたりします。';

  @override
  String get floating_navigation_bar => 'フローティングナビゲーションバー';

  @override
  String get floating_navigation_bar_description =>
      '固定のナビゲーションバーの代わりに、浮かぶカプセルを使います。';

  @override
  String get show_updates_badge => 'アップデートのアイコンにバッジを表示';

  @override
  String get show_updates_badge_description =>
      '前回アップデートを開いてから見つかったチャプターの数を表示します。';

  @override
  String get full_screen_player => 'フルスクリーンを使用';

  @override
  String get full_screen_player_info => '動画再生時に自動的にフルスクリーンを使用します。';

  @override
  String episode_progress(Object n) {
    return '進行状況: $n';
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
      'マンガ/アニメ/ノベルのナビゲーションで、ダブルタップで全体検索が開くことを示すツールチップを表示します。';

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
  String get scale_type_stretch => 'ストレッチ';

  @override
  String get scale_type_fit_width => '幅にフィット';

  @override
  String get scale_type_fit_height => '高さにフィット';

  @override
  String get scale_type_original_size => 'オリジナルサイズ';

  @override
  String get scale_type_smart_fit => 'スマートフィット';

  @override
  String get page_preload_amount => 'ページプリロード量';

  @override
  String get page_preload_amount_subtitle =>
      '読取時にプリロードするページ数。値が高いほど、スムーズな読取体験が得られます。ただし、キャッシュとネットワーク使用量が増加します。';

  @override
  String get image_loading_error => 'この画像を読み込めませんでした';

  @override
  String get add_episodes => 'エピソードを追加';

  @override
  String get video_quality => '品質';

  @override
  String get video_subtitle => '字幕';

  @override
  String get check_for_extension_updates => '拡張機能の更新を確認';

  @override
  String get auto_extensions_updates => '自動拡張機能更新';

  @override
  String get auto_extensions_updates_subtitle =>
      '新しいバージョンが利用可能な場合は、拡張機能を自動的に更新します。';

  @override
  String get check_for_app_updates => '起動時にアプリ更新を確認';

  @override
  String get reading_mode => '読取モード';

  @override
  String get custom_filter => 'カスタムフィルター';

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
  String get cancel_all_for_this_series => 'このシリーズのすべてをキャンセル';

  @override
  String get move_to_top => '一番上へ移動';

  @override
  String get move_series_to_top => 'シリーズを一番上へ移動';

  @override
  String get move_to_bottom => '一番下へ移動';

  @override
  String get move_series_to_bottom => 'シリーズを一番下へ移動';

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
  String get restore_backup => 'バックアップを復元';

  @override
  String get encrypt_backups => 'バックアップを暗号化';

  @override
  String get encrypt_backups_info => 'AES暗号化によりバックアップをパスワード保護します';

  @override
  String get no_secure_storage => '安全なストレージが見つかりません';

  @override
  String get no_keyring_warning =>
      'キーリングサービスがないためパスワードを安全に保存できません。\n\nローカルデータベースに暗号化なしで保存しますか？';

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
  String get backup_location => 'バックアップロケーション';

  @override
  String get backup_and_restore_warning_info =>
      'バックアップのコピーを他の場所にも保管することをお勧めします';

  @override
  String get library_entries => 'ライブラリエントリ';

  @override
  String get chapters_and_episode => 'チャプターとエピソード';

  @override
  String get every_6_hours => '6時間ごと';

  @override
  String get every_12_hours => '12時間ごと';

  @override
  String get daily => '毎日';

  @override
  String get every_2_days => '2日ごと';

  @override
  String get weekly => '週ごと';

  @override
  String get restore_backup_warning_title =>
      'バックアップを復元すると、すべての既存データが上書きされます。\n\n復元を続けますか？';

  @override
  String get restore_sync_question_title => 'この復元を同期しますか？';

  @override
  String get restore_sync_question_message_replace =>
      'この端末は同期サーバーに接続されています。復元したライブラリを今すぐアップロードしますか？ 他の端末のデータは上書きされます。しない場合は何もアップロードされません。';

  @override
  String get restore_sync_question_message_merge =>
      'この端末は同期サーバーに接続されています。今回の復元による変更を今すぐ同期しますか？ サーバーや他の端末にある新しいデータはそのまま残ります。しない場合は次回の同期で送信されます。';

  @override
  String get restore_sync_question_skip => '今はしない';

  @override
  String get restore_sync_question_confirm => 'はい、同期する';

  @override
  String get restore_sync_disabled_question_title => '同期は現在無効です';

  @override
  String get restore_sync_disabled_question_message =>
      '同期を再有効化してサーバーにアップロードしますか？';

  @override
  String get restore_sync_question_reenable => 'はい、有効化して同期';

  @override
  String get restore_sync_question_keep_disabled => '無効のままにする';

  @override
  String get restore_sync_uploading => '復元データをサーバーに同期中…';

  @override
  String get restore_sync_upload_success => '復元データをサーバーに同期しました';

  @override
  String get services => 'サービス';

  @override
  String get tracking_warning_info =>
      'トラッキングサービスのチャプター進度を更新するための一方向同期。トラッキングボタンから個々のエントリの追跡を設定します。';

  @override
  String get use_page_tap_zones => 'ページタップゾーンを使用';

  @override
  String get manage_trackers => 'トラッカーを管理';

  @override
  String get restore => '復元';

  @override
  String get backups => 'バックアップ';

  @override
  String get by_scanlator => 'スキャンレーター別';

  @override
  String get by_name => '名前別';

  @override
  String get installed => 'インストール済み';

  @override
  String get auto_scroll => '自動スクロール';

  @override
  String get auto_scroll_continuous_only => '連続スクロールの読書モードでのみ使えます';

  @override
  String get chapter_load_offline_hint => 'ソースに接続できません。ダウンロード済みの章はオフラインで読めます。';

  @override
  String get video_audio => 'オーディオ';

  @override
  String get video_audio_info => '優先言語、ピッチ補正、オーディオチャンネル';

  @override
  String get player => 'プレーヤー';

  @override
  String get markEpisodeAsSeenSetting => 'エピソードを視聴済みにするタイミング';

  @override
  String get mark_duplicate_chapters_read => '重複する章番号を読済みとしてマーク';

  @override
  String get skip_read_chapters => '既読チャプターをスキップ';

  @override
  String get skip_read_chapters_subtitle =>
      '次のチャプター・前のチャプターへの移動時に、既読のチャプターを飛ばします。';

  @override
  String get skip_filtered_chapters => 'フィルター済みチャプターをスキップ';

  @override
  String get skip_duplicate_chapters => '重複チャプターをスキップ';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'チャプター番号ごとに1つを読みます。可能な場合は同じ翻訳グループのものを選びます。';

  @override
  String get default_skip_intro_length => 'デフォルトイントロスキップ長';

  @override
  String get default_playback_speed_length => 'デフォルトの再生速度';

  @override
  String get updateProgressAfterReading => '読後にプログレスを更新';

  @override
  String get no_sources_installed => 'ソースがインストールされていません！';

  @override
  String get show_extensions => '拡張機能を表示';

  @override
  String get default_skip_forward_skip_length => 'ダブルタップのスキップ時間';

  @override
  String get enable_auto_skip => '自動でスキップ';

  @override
  String get aniskip_button_timeout => 'ボタンタイムアウト';

  @override
  String get skip_opening => 'オープニングをスキップ';

  @override
  String get skip_ending => 'エンディングをスキップ';

  @override
  String get skip_recap => 'あらすじをスキップ';

  @override
  String get openings_endings => 'オープニングとエンディング';

  @override
  String get enable_auto_skip_info => 'オフのときはスキップボタンを表示します。';

  @override
  String get aniskip_info =>
      'AniSkip には視聴者が記録した多くのアニメの時間があり、作品名で探します。ない場合は、視聴中にプレーヤーの設定で決めた作品ごとの時間を使います。';

  @override
  String get aniskip_about => '視聴者が記録した、多くのアニメの時間です。';

  @override
  String get aniskip_searching => 'このエピソードを検索中…';

  @override
  String get aniskip_no_times => 'このエピソードの時間はありません';

  @override
  String get aniskip_no_show => '作品が見つかりません';

  @override
  String get aniskip_failed => 'AniSkip に接続できませんでした';

  @override
  String get aniskip_show => '作品';

  @override
  String get own_skip_times => 'この作品の時間';

  @override
  String get own_skip_times_info => 'AniSkip に時間がないときに使います。';

  @override
  String get skip_part_opening => 'オープニング';

  @override
  String get skip_part_ending => 'エンディング';

  @override
  String get skip_part_recap => 'あらすじ';

  @override
  String get skip_starts_at => '開始位置';

  @override
  String skip_starts_here(String time) {
    return 'ここから始まる（$time）';
  }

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
      'Waylandでは起動時に適用されません：ウィンドウを全画面にするとアプリがフリーズすることがあります（Flutterの不具合）。';

  @override
  String get update_library => 'ライブラリを更新';

  @override
  String get update_category => 'このカテゴリを更新';

  @override
  String updating_library(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · 失敗 $failed 件',
      zero: '',
    );
    return '更新中 $cur / $max$_temp0';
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
    return 'カバー画像が 5 MB（$size MB）を超えているため、スキップしました。';
  }

  @override
  String get tv_all => 'すべて';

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
  String get no_subtite_warning_message => 'このビデオには字幕トラックがないため効果はありません';

  @override
  String get grid_size => 'グリッドサイズ';

  @override
  String n_per_row(Object n) {
    return '1行あたり$n個';
  }

  @override
  String get horizontal_continious => '横スクロール連続';

  @override
  String get edit_code => 'コードを編集';

  @override
  String get subtitles_on_by_default => '字幕をオンにする';

  @override
  String get subtitles_on_by_default_info => 'オフの場合、トラックを選ぶまで字幕なしでエピソードを開始します。';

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
  String get advanced_info => 'mpv設定';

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
  String library_last_updated(Object lastUpdated) {
    return 'ライブラリ最終更新: $lastUpdated';
  }

  @override
  String get data_and_storage => 'データとストレージ';

  @override
  String get download_location_info => 'チャプターダウンロードに使用';

  @override
  String get storage => 'ストレージ';

  @override
  String get clear_chapter_and_episode_cache => 'キャッシュをクリア';

  @override
  String get cache_cleared => 'キャッシュをクリアしました';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'アプリ起動時にチャプター/エピソードキャッシュをクリア';

  @override
  String get app_settings => 'アプリ設定';

  @override
  String get sources_settings => 'ソース設定';

  @override
  String get include_sensitive_settings => '機密設定を含める（例：トラッカーログイントークン）';

  @override
  String get backup_tokens_unencrypted_note =>
      'トラッカーのログイン情報は、このバックアップに平文で保存されます。「バックアップを暗号化」をオンにして保護してください。';

  @override
  String get create => '作成';

  @override
  String get downloads_are_limited_to_wifi => 'ダウンロードはWi-Fiに制限されています';

  @override
  String get recommendations => 'おすすめ';

  @override
  String get manga_extensions_repo => 'マンガ拡張機能リポジトリ';

  @override
  String get anime_extensions_repo => 'アニメ拡張機能リポジトリ';

  @override
  String get novel_extensions_repo => '小説拡張機能リポジトリ';

  @override
  String get android_proxy_server => 'Androidプロキシサーバー（M-Extension-Server）';

  @override
  String get get_sync_server => '同期サーバーをここで入手';

  @override
  String get undefined => '未定義';

  @override
  String get empty_extensions_repo => 'リポジトリがまだありません';

  @override
  String get add_extensions_repo => 'リポジトリURLを追加';

  @override
  String get remove_extensions_repo => 'リポジトリURLを削除';

  @override
  String get manage_manga_repo_urls => 'マンガリポジトリURLを管理';

  @override
  String get manage_anime_repo_urls => 'アニメリポジトリURLを管理';

  @override
  String get manage_novel_repo_urls => '小説リポジトリURLを管理';

  @override
  String get url_cannot_be_empty => 'URLは空にできません';

  @override
  String get repo_url => 'リポジトリURL';

  @override
  String get invalid_url_format => '無効なURL形式';

  @override
  String get repo_url_hint => 'リポジトリのインデックス、またはそのサイトのアドレス';

  @override
  String get invalid_repo_source => '無効なソースです。削除してください';

  @override
  String get clear_all_sources => 'すべてのソースをクリア';

  @override
  String get clear_all_sources_msg => 'インストール済みの拡張機能を含め、すべてのソースを削除します。';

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
  String get source_not_added => 'ソースがインストールされていません！';

  @override
  String get chapter_has_no_text => 'この章にはテキストがありません。';

  @override
  String get load_own_subtitles => '独自の字幕を読み込む...';

  @override
  String get search_subtitles => 'オンラインで字幕を検索...';

  @override
  String extension_notes(Object notes) {
    return '注：$notes';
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
  String get hwdec => 'ハードウェアデコーダー';

  @override
  String get enable_hardware_accel => 'ハードウェアアクセラレーション';

  @override
  String get enable_hardware_accel_info => '動画がカクつく、乱れる、クラッシュするときに切り替えてください';

  @override
  String get track_library_navigate => '既存のローカルエントリに移動';

  @override
  String get track_library_add => 'ローカルライブラリに追加';

  @override
  String get track_library_add_confirm => '追跡アイテムをローカルライブラリに追加';

  @override
  String get track_library_not_logged => 'この機能を使用するには、対応するトラッカーにログインしてください！';

  @override
  String get tracker_not_signed_in => 'サインインしていません。「設定 > トラッキング」でサインインしてください。';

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
  String get rpc_show_title => 'Discordに現在のタイトルを表示';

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
  String get mpv_redownload => 'mpv設定ファイルを再ダウンロード';

  @override
  String get mpv_redownload_info => '古い設定ファイルを新しいものに置き換えます';

  @override
  String get mpv_download => 'MPV設定ファイルが必要です！\n今すぐダウンロードしますか？';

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
  String get custom_buttons_info => 'カスタムボタンでluaコードを実行。信頼できるコードのみ追加してください';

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
  String get custom_buttons_js_code => 'luaコード';

  @override
  String get custom_buttons_js_code_req => 'luaコードが必要です';

  @override
  String get custom_buttons_js_code_long => 'luaコード（長押し時）';

  @override
  String get custom_buttons_startup => 'luaコード（起動時）';

  @override
  String get custom_buttons_add_warning =>
      'このボタンは下の Lua コードを動画プレーヤーで実行します。このコードはファイルにアクセスしたりプログラムを実行したりできます。リンクの出どころを信頼できる場合だけ追加してください。';

  @override
  String get decoder => 'デコーダー';

  @override
  String get decoder_info => 'ハードウェアデコーディング、ピクセル形式、デバンディング';

  @override
  String get enable_gpu_next => 'gpu-nextを有効化（Androidのみ）';

  @override
  String get enable_gpu_next_info => '新しいビデオレンダリングエンジン';

  @override
  String get debanding => 'デバンディング';

  @override
  String get debanding_none => 'なし';

  @override
  String get use_yuv420p => 'YUV420Pピクセル形式を使用';

  @override
  String get use_yuv420p_info =>
      '一部のビデオコーデックで黒い画面を修正し、品質を犠牲にしてパフォーマンスを向上させることもできます';

  @override
  String get audio_preferred_languages => '優先言語';

  @override
  String get audio_preferred_languages_info =>
      '複数のオーディオストリームを持つビデオでデフォルトで選択されるオーディオ言語、2/3文字の言語コード（例：ja、en）。複数の値はカンマで区切ることができます。';

  @override
  String get enable_audio_pitch_correction => 'オーディオピッチ補正を有効化';

  @override
  String get enable_audio_pitch_correction_info =>
      '高速再生時にオーディオが高音になり、低速再生時に低音になるのを防ぎます';

  @override
  String get audio_channels => 'オーディオチャンネル';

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
  String get volume_boost_cap => '音量ブーストキャップ';

  @override
  String get internal_player => '内蔵プレーヤー';

  @override
  String get internal_player_info => '進行状況、コントロール、向き';

  @override
  String get subtitle_delay_text => '字幕遅延';

  @override
  String get subtitle_delay => '遅延（ms）';

  @override
  String get audio_delay => '音声遅延（ms）';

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
  String get calendar => 'カレンダー';

  @override
  String get calendar_no_data => 'まだデータがありません。';

  @override
  String get calendar_info =>
      'カレンダーは過去のアップロードに基づいて次のチャプターアップロードを予測できるだけです。一部のデータは100％正確ではない可能性があります！';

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
  String get clear_library_desc => 'すべてのマンガ、アニメ、および/または小説エントリをクリアする選択';

  @override
  String get watch_order => '視聴順';

  @override
  String get watch_order_role_current => '現在';

  @override
  String get watch_order_role_previous => '前';

  @override
  String get watch_order_role_next => '次';

  @override
  String get watch_order_source_release_order => '公開順';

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
  String get watch_order_select_source => '順番のソース';

  @override
  String watch_order_season(int number) {
    return 'シーズン $number';
  }

  @override
  String watch_order_episode(int number) {
    return '第$number話';
  }

  @override
  String get sequels => '続編';

  @override
  String recommendation_rating_accessibility(String rating) {
    return '評価 $rating';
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
  String get clear_local_library_desc => 'ローカルフォルダおよびアーカイブをライブラリから削除します。';

  @override
  String get clear_local_library_msg =>
      'ライブラリからローカルのエントリが削除されます。フォルダ内のタイトルは読書の進捗が保持され、次回のスキャンで再追加されません。ディスク上のファイルは削除されません。';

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
    return '章カバー画像の読み込みエラー: $error';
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
      'Cloudflare の確認が必要です。設定 > 一般でバイパス URL を追加してください。';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare の確認が必要です（HTTP $code）';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return '$trackerのトークンが期限切れです';
  }

  @override
  String get video_list_empty => '動画リストが空です';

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
  String get default_user_agent => '既定のユーザーエージェント';

  @override
  String get forceLandscapeMode => 'ランドスケープモードを強制';

  @override
  String get forceLandscapeModeSubtitle => 'プレーヤーを強制的にランドスケープ向きで使用させます。';

  @override
  String get remember_player_volume => '音量を記憶';

  @override
  String get picture_in_picture => 'ピクチャ・イン・ピクチャ';

  @override
  String get pip_on_leave => 'アプリを離れるときにピクチャ・イン・ピクチャ';

  @override
  String get pip_on_leave_info =>
      'ホーム画面に戻ると、ビデオが小さなウインドウで再生を続けます。オフにすると、戻るまで一時停止します。';

  @override
  String get keep_audio_in_background => 'バックグラウンドで音声を再生し続ける';

  @override
  String get keep_audio_in_background_info =>
      '画面をロックしたり、ピクチャ・イン・ピクチャなしでアプリを離れたりしても音声が続き、ロック画面で操作できます。オフにすると、戻るまで一時停止します。';

  @override
  String get remember_player_volume_subtitle => '各エピソードを、前のエピソード終了時の音量で開始します。';

  @override
  String get remember_player_brightness => '明るさを記憶';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNSプロバイダー';

  @override
  String get tracked => '追跡中';

  @override
  String get auth_unlock_msg => 'Mangayomiのロックを解除するために認証してください';

  @override
  String get app_locked => 'Mangayomiはロックされています';

  @override
  String get authenticating => '認証中です...';

  @override
  String get lock => 'ロック';

  @override
  String get unlock => 'ロック解除';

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
  String get secure_screen_subtitle =>
      'アプリスイッチャーからアプリを隠します。Androidでは、スクリーンショットと画面録画も防止します。';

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
  String get background_cancel_downloads => 'ダウンロードをキャンセル';

  @override
  String get background_stop_update => '更新を停止';

  @override
  String get hide_notification_content => '通知の内容を非表示';

  @override
  String get hide_notification_content_subtitle =>
      '通知には、作品名やチャプター名を含めず、アプリの動作のみを表示します。';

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
  String get webtoon_side_padding => 'ウェブトゥーンのサイドパディング';

  @override
  String get show_page_gaps => 'ページギャップを表示';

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
  String get nav_layout_default => '既定';

  @override
  String get nav_layout_l_shaped => 'L字型';

  @override
  String get nav_layout_kindle => 'Kindle';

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
  String get read_percentage => '読みの割合';

  @override
  String get entries => 'エントリ';

  @override
  String get android_proxy_server_mihon => 'Androidプロキシサーバー (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon拡張機能の利用に必要なプロキシサーバーをダウンロードして設定します。';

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
  String get detect_files_in_selected_folder => '選択したフォルダー内のファイルを検出';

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
  String get no_extension_server_bundle_available_for_this_platform =>
      'このプラットフォームで利用できる拡張機能サーバーのバンドルはありません。';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'ダウンロードしたバンドルに必要なファイルが含まれていません。';

  @override
  String get extension_server_files_ready => '拡張機能サーバーのファイルの準備ができました。';

  @override
  String get select_extension_server_folder => '拡張機能サーバーのフォルダーを選択';

  @override
  String get selected_folder_does_not_exist => '選択したフォルダーは存在しません。';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      '選択したフォルダーに拡張機能サーバーのファイルが見つかりませんでした。';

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
  String get start_server_on_launch => '起動時にサーバーを開始';

  @override
  String get runtime_status => '実行状態';

  @override
  String get running => '実行中';

  @override
  String get stopped => '停止';

  @override
  String get start => '開始';

  @override
  String get stop => '停止';

  @override
  String get webview => 'Webview';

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
  String image_not_loaded(String name) {
    return '画像を読み込めませんでした：$name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Webtoonの縮小を無効化';

  @override
  String get webtoon_double_tap_zoom_enabled => 'Webtoonダブルタップズーム';

  @override
  String get navigate_to_pan => 'ナビゲーションをスクロールに変換';

  @override
  String get navigate_to_pan_subtitle => 'ページをめくる前に拡大した画像を移動する';

  @override
  String get split_wide_pages => '見開きページを分割';

  @override
  String get split_tall_images => '縦長の画像を分割';

  @override
  String get split_tall_images_subtitle =>
      'ウェブトゥーン：非常に縦長の画像を1つずつ分割して読み込み、メモリ使用量を抑えます。「枠線をトリミング」と併用できません。';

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
  String get flash_on_page_change_subtitle => 'AMOLED焼き付き防止アシスタント';

  @override
  String get flash_color => '点滅の色';

  @override
  String get flash_color_black => '黒';

  @override
  String get flash_color_white => '白';

  @override
  String get flash_color_white_black => '白 & 黒';

  @override
  String flash_interval(String n) {
    return '点滅間隔：$nページ';
  }

  @override
  String flash_duration(String n) {
    return '点滅時間：$nミリ秒';
  }

  @override
  String get show_navigation_overlay_on_start => '起動時にナビゲーションオーバーレイを表示';

  @override
  String get reader_hide_threshold => 'リーダーを隠す閾値';

  @override
  String get reader_hide_threshold_highest => '最も高い (5 px)';

  @override
  String get reader_hide_threshold_high => '高い (13 px)';

  @override
  String get reader_hide_threshold_low => '低い (31 px)';

  @override
  String get reader_hide_threshold_lowest => '最も低い (47 px)';

  @override
  String get error_no_pages_available => 'エラー：利用可能なページがありません';

  @override
  String get app_ui_scale => 'インターフェーススケール';

  @override
  String get app_ui_scale_subtitle =>
      'インターフェースをお使いのスクリーンと視聴距離に合わせて大きくまたは小さくします。';

  @override
  String get allow_concurrent_downloads => '同時ダウンロードを許可';

  @override
  String get allow_concurrent_downloads_subtitle =>
      '複数のソースから同時にダウンロードします。各ソースは一度に1章ずつです。';

  @override
  String get download_delay => 'ダウンロード遅延';

  @override
  String get download_delay_subtitle =>
      'オフ。ソースに優しくするために、章間にランダムジッターを伴う待機を追加します。';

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
  String get startup_failed => 'Mangayomiの起動に失敗しました';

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
  String get import_mode_title => 'どのようにインポートしますか？';

  @override
  String get import_mode_message => '現在のライブラリに統合するか、完全に置き換えるか選択してください。';

  @override
  String get import_mode_keep_existing => '統合';

  @override
  String get import_mode_keep_existing_subtitle =>
      '新しい作品を追加し、一致するものを更新します。今のライブラリからは何も削除されず、設定と拡張機能はそのままです。';

  @override
  String get import_mode_replace => '置換';

  @override
  String get import_mode_replace_subtitle => '現在のライブラリを削除しバックアップで置き換えます。';

  @override
  String get replace_summary_title => 'ライブラリを置き換える準備ができました';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return '現在の$currentCount作品を削除し、バックアップの$backupCount作品に置き換えます。ロールバックしない限り元に戻せません。';
  }

  @override
  String get replace_summary_confirm => '置換';

  @override
  String replace_result_message(Object count) {
    return 'ライブラリを$count作品に置き換えました。';
  }

  @override
  String get category_conflict_title => '既存のカテゴリが見つかりました';

  @override
  String get category_conflict_message => 'バックアップに既存のカテゴリが含まれています。';

  @override
  String get source_conflict_title => 'ソースが見つかりません';

  @override
  String get source_conflict_message => '一部のソースに対応する拡張機能がありません。';

  @override
  String get source_conflict_keep => '元の名前を保持';

  @override
  String get import_summary_title => 'インポート準備完了';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '新規$newSeries作品、更新$updatedSeries作品、新規$newChapters話を追加します。';
  }

  @override
  String get import_summary_confirm => 'インポート';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    return 'このバックアップには漫画 $manga 件、アニメ $anime 件、小説 $novels 件があります。';
  }

  @override
  String restore_preview_local_books(num count) {
    return 'ローカルの本 $count 冊。';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    return 'ローカルの本 $count 冊。この端末で未設定のフォルダ: $folders。';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '新規$newSeries作品、更新$updatedSeries作品、$newChapters話を追加しました。';
  }

  @override
  String get roll_back => 'ロールバック';

  @override
  String get roll_back_confirm_message => '変更前のスナップショットにライブラリを復元します。';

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
    return '$date のスナップショット — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'ロールバック可能な変更: $count件';
  }

  @override
  String get delete_source_title => 'ソースと作品を削除';

  @override
  String get delete_source_subtitle => '選択したソースの作品、話、ダウンロード、履歴をすべて削除します。';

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
    return '$mangaCount作品、$chapterCount話、$historyCount件の履歴、$updateCount件の更新が完全に削除されます。トラッキングリンクは保持されます。ロールバックしない限り元に戻せません。';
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
  String get merge_manga_subtitle => '同じソース内の同名作品を統合します。';

  @override
  String get merge_manga_none_found => '重複作品は見つかりませんでした。';

  @override
  String get merge_manga_pick_title => '重複の可能性がある作品';

  @override
  String get merge_manga_choose_primary_title => 'どの作品に統合しますか？';

  @override
  String get merge_manga_choose_primary_message => '話、履歴、追跡情報が選択した作品に集約されます。';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 話',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => '統合';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return '$count件の重複作品を$mangaNameに統合しました。';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'マンガを統合できませんでした：$reason';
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
    return '他のエントリーで合計$totalChapters話が見つかりました。$duplicateChapters件は重複のため除外されます（読書進捗のあるコピーを残します）。$keptChapters話が追加されます。重複するトラッキングリンク$duplicateTracks件も除外されます。';
  }

  @override
  String get memory_overlay => 'メモリ使用量を表示';

  @override
  String get memory_overlay_subtitle =>
      'アプリが保持しているメモリのリアルタイム表示。推測ではなく端末上で測定するために、ライブラリのスクロールや閲覧中に確認できます。';

  @override
  String get error_reports => 'エラーレポート';

  @override
  String get error_reports_subtitle => 'アプリで発生したエラーの確認と報告';

  @override
  String get error_reports_empty => 'エラーはありません。';

  @override
  String get error_reports_likely_cause => '考えられる原因';

  @override
  String get error_reports_report => 'GitHubで報告';

  @override
  String get error_reports_banner_action => '表示';

  @override
  String get error_reports_copy => 'コピー';

  @override
  String get error_reports_copied => 'クリップボードにコピーしました';

  @override
  String get error_reports_clear => 'クリア';

  @override
  String get error_reports_extension_failure =>
      'これはMangayomiではなく拡張機能に起因するエラーです。拡張機能はインストール元のリポジトリ管理者によって作成・管理されているため、そちらで修正する必要があります。ソース名と開こうとした項目を伝えると役立ちます。';

  @override
  String get error_reports_already_reported => '報告済み';

  @override
  String get error_reports_expected_failure =>
      'これは通常、アプリではなくソースまたはネットワークの問題です（リンクの期限切れ、サーバーダウン、接続切断など）。他では動作しているソースで発生し続ける場合にのみ報告することをお勧めします。';

  @override
  String get share_unavailable_copied => '共有機能が利用できないためクリップボードにコピーしました。';

  @override
  String get onboarding_title => 'Mangayomiへようこそ';

  @override
  String get onboarding_language_title => '言語を選択';

  @override
  String get onboarding_language_body =>
      'Mangayomi はこの言語で表示されます。あとで「外観」から変更できます。';

  @override
  String get onboarding_nav_grouped_body =>
      'ライブラリごとにタブを分けるか、ひとつの「ライブラリ」タブにまとめます。「更新」と「履歴」はひとつの「アクティビティ」タブにまとまります。';

  @override
  String get onboarding_nav_grouped => 'グループ化したタブ';

  @override
  String get onboarding_nav_grouped_inside => 'グループ化したタブは画面上部で切り替えます';

  @override
  String get onboarding_libraries_body => '読みたいもの、観たいものを選択してください。';

  @override
  String get onboarding_nav_title => 'ライブラリ';

  @override
  String get onboarding_nav_split => '個別のタブ';

  @override
  String get onboarding_next => '次へ';

  @override
  String get onboarding_restore => 'バックアップを復元';

  @override
  String get onboarding_or_local => 'または手持ちのファイルを使用';

  @override
  String get onboarding_local_folder => 'フォルダを追加';

  @override
  String onboarding_local_existing(num count) {
    return '設定済みフォルダ: $count個';
  }

  @override
  String get onboarding_local_any_type => 'マンガ、アニメ、小説に対応しています。';

  @override
  String get onboarding_local_scanning => 'フォルダをスキャン中';

  @override
  String onboarding_local_found(num count) {
    return '$count作品見つかりました';
  }

  @override
  String get onboarding_local_remove => 'フォルダを削除';

  @override
  String get onboarding_local_in_downloads => 'これはアプリのダウンロードフォルダです。';

  @override
  String get onboarding_local_empty => '見つかりませんでした。親フォルダを選択してください。';

  @override
  String get onboarding_repo_failed => 'リポジトリを読み込めませんでした。';

  @override
  String get onboarding_repo_title => 'ソースを追加';

  @override
  String get onboarding_body => 'リポジトリを追加して拡張機能をインストールしましょう。';

  @override
  String get onboarding_add => 'リポジトリを追加';

  @override
  String get onboarding_skip => '今はスキップ';

  @override
  String get onboarding_continue => '続ける';

  @override
  String get onboarding_later => '設定 > 閲覧から後で追加できます。';

  @override
  String get onboarding_replay => 'ウェルカム画面を表示';

  @override
  String get onboarding_replay_subtitle => '初期設定画面を再度開きます。';

  @override
  String get missing_source_check_title => '不足しているソースを確認';

  @override
  String get missing_source_check_subtitle => '拡張機能が未インストールの作品を検出します。';

  @override
  String get missing_source_check_none_found => 'すべてのソースがインストールされています。';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のソースが未インストール',
    );
    return '$_temp0';
  }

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
      other: '$count 件',
    );
    return '対象のソースが$_temp0ありますが、固定されたソースのみが検索されます。';
  }

  @override
  String get global_search_only_pinned_hint =>
      'ソースをピン留めするか、ブラウズ設定で「固定されたソースのみ含める」を無効にしてください。';

  @override
  String get global_search_all_nsfw => 'この項目のすべてのソースがNSFWに設定されており、非表示になっています。';

  @override
  String get global_search_all_nsfw_hint => '検索するにはブラウズ設定でNSFWソースを有効にしてください。';

  @override
  String get missing_source_check_result_message =>
      'これらの作品のソースがインストールされていません。移行するか拡張機能をインストールしてください。';

  @override
  String get related_titles => '関連作品';

  @override
  String get related_none => 'この作品に関連する作品は見つかりませんでした。';

  @override
  String get relation_adaptation => 'メディアミックス';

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
      'モバイルデータ通信中は予定された更新をスキップします。';

  @override
  String get library_update_restrictions => '更新時にスキップ';

  @override
  String get library_update_skip_completed => '完結済みの作品';

  @override
  String get library_update_skip_unread => '未読チャプターがある作品';

  @override
  String get library_update_skip_not_started => '未開始の作品';

  @override
  String get library_update_restrictions_subtitle =>
      'すべてのライブラリ更新に適用されます。更新をスキップするよう設定したカテゴリーも、ライブラリ全体を更新する際は除外されます。';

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
  String get chapter_swipe_actions => 'チャプタースワイプ操作';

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
  String get share_backup_file => 'Mangayomi のバックアップを共有';

  @override
  String get close => '閉じる';

  @override
  String get migrate_source => 'ソースを移行';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare 回避プロキシ';

  @override
  String get custom_doh_url => 'カスタム DoH URL';

  @override
  String get custom_doh_url_helper => 'https の DoH (JSON) エンドポイントである必要があります';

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
  String get mark_previous_as_seen => '前を視聴済みにする';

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
  String delete_downloads_question(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ダウンロード$count件を削除しますか？',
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
  String get exit_fullscreen => '全画面を終了';

  @override
  String get play => '再生';

  @override
  String get pause => '一時停止';

  @override
  String get switch_tracker => 'トラッカーを切り替え';

  @override
  String get rename => '名前変更';

  @override
  String get show_category => 'カテゴリを表示';

  @override
  String get hide_category => 'カテゴリを隠す';

  @override
  String get skip_updates => 'ライブラリ更新時にスキップ';

  @override
  String get show_repository => 'リポジトリを表示';

  @override
  String get hide_repository => 'リポジトリを隠す';

  @override
  String get set_as_default => 'デフォルトに設定';

  @override
  String get change_display_mode => '表示モードを変更';

  @override
  String get back_to_results => '結果に戻る';

  @override
  String get activity => 'アクティビティ';

  @override
  String get group_nav_destinations => 'ナビゲーションをまとめる';

  @override
  String get group_nav_destinations_subtitle =>
      'マンガ・アニメ・小説を切り替えられる「ライブラリ」タブと、更新と履歴をまとめた「アクティビティ」タブ';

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
  String get series => 'シリーズ';

  @override
  String get chapters_read => '読んだチャプター';

  @override
  String get read_or_seen => '既読・視聴済み';

  @override
  String get time_spent => '合計時間';

  @override
  String get search_settings => '設定を検索';

  @override
  String get search_settings_hint => '設定名か、その説明に含まれる言葉を入力';

  @override
  String reading_mode_for(String name) {
    return '$name の読書モード';
  }

  @override
  String default_is(String name) {
    return 'デフォルト: $name';
  }

  @override
  String get use_default => 'デフォルトを使う';

  @override
  String get is_the_default => 'これがあなたのデフォルトの読書モードです';

  @override
  String get page_layout => 'ページレイアウトとズーム';

  @override
  String get reader_section_mode_summary => 'デフォルトのモード、拡大縮小、背景、先読み、全画面';

  @override
  String get reader_section_layout_summary => '横長ページ、見開き、横向きでのズーム';

  @override
  String get reader_section_navigation_summary => 'タップゾーン、配置、メニューを隠す、ページフラッシュ';

  @override
  String get reader_section_swipe_summary => 'リストでチャプターをスワイプしたときの動作';

  @override
  String get all_reader_settings => 'リーダーのすべての設定';

  @override
  String get undo => '元に戻す';

  @override
  String get removed_from_history => '履歴から削除しました';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいチャプター $count 件',
      one: '新しいチャプター 1 件',
    );
    return '$_temp0';
  }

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
  String get empty_library_hint => '「ブラウズ」でシリーズを探してライブラリに追加しましょう。';

  @override
  String get more_filters => 'その他のフィルター';

  @override
  String get resume_all_downloads => 'すべてのダウンロードを再開';

  @override
  String get download_failed => '失敗';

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
  String n_selected(int count) {
    return '$count 件を選択';
  }

  @override
  String get settings_general_summary => 'ライブラリの更新、ネットワーク';

  @override
  String get settings_appearance_summary => 'テーマ、パレット、ナビゲーション、フォント';

  @override
  String get settings_novel_reader_summary => 'フォント、ページの色、読み上げ';

  @override
  String get settings_player_summary => '再生、字幕、音声、デコーダー';

  @override
  String get settings_downloads_summary => '保存先、Wi-Fi のみ、同時ダウンロード';

  @override
  String get settings_tracking_summary => 'MyAnimeList、AniList、Kitsu など';

  @override
  String get settings_syncing_summary => '自分のサーバーで進捗を同期';

  @override
  String get settings_browse_summary => '拡張機能、リポジトリ、ソース';

  @override
  String get settings_security_summary => 'アプリのロック、画面のセキュリティ保護';

  @override
  String get settings_data_summary => 'バックアップ、ライブラリのメンテナンス、キャッシュ';

  @override
  String get settings_about_summary => 'バージョン、アップデート、エラーレポート';

  @override
  String minutes_left(int minutes) {
    return '残り約 $minutes 分';
  }

  @override
  String get group_playback => '再生';

  @override
  String get group_subtitles => '字幕';

  @override
  String get group_screen => '画面';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n 秒';
  }

  @override
  String unknown_language_codes(String codes) {
    return '不明な言語コード: $codes';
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
    return '$n 件のエントリとその履歴を削除しますか?元に戻せません。';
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
  String get update_later => '後で';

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
      other: '$count 件のエントリを更新できませんでした',
      one: '1 件のエントリを更新できませんでした',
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
      other: '$count 件を追跡中',
      one: '1 件を追跡中',
      zero: 'まだ何も追跡していません',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => '接続されたトラッカーはありません';

  @override
  String get no_tracker_connected_message =>
      '設定 › トラッキングでサービスにログインすると、そのリストがここに表示されます。';

  @override
  String get edit_metadata => 'メタデータを編集';

  @override
  String get group_modes => 'モード';

  @override
  String get group_app => 'アプリ';

  @override
  String get group_sources_services => 'ソースとサービス';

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
  String get group_explore => '探索';

  @override
  String get explore_recommendations_subtitle => 'これに似た作品';

  @override
  String get explore_related_subtitle => 'アニメ化・スピンオフ・その他の版';

  @override
  String get explore_watch_order_subtitle => '物語全体を見る順番';

  @override
  String get explore_sequels_subtitle => 'トラッカーから、この後の作品';

  @override
  String get tap_zone_menu => 'メニュー';

  @override
  String get tap_zone_previous => '前へ';

  @override
  String get tap_zone_next => '次へ';

  @override
  String get back_to_series => 'シリーズに戻る';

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
  String get orientation_free => '端末に合わせる';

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
  String get obsolete => '廃止';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 日ごと',
      one: '毎日',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => '推定なし';

  @override
  String get group_reading => '読書';

  @override
  String get group_reading_watching => '読書と視聴';

  @override
  String get novel_reader => '小説リーダー';

  @override
  String get all_languages => 'すべての言語';

  @override
  String get calendar_format_month => '月';

  @override
  String get calendar_format_two_weeks => '2 週間';

  @override
  String get calendar_format_week => '週';

  @override
  String get read_count => '既読';

  @override
  String get watched_count => '視聴済み';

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
  String get local_tracking => 'このデバイスで記録';

  @override
  String get local_tracking_desc =>
      'アカウントなしで、各シリーズのステータス、進捗、スコア、日付をここに保存します。何も送信されません。オフにしても保存済みの内容は残ります。';

  @override
  String get track_add_one => '1つ追加';

  @override
  String get track_change_match => '一致を変更';

  @override
  String get track_remove => '記録をやめる';

  @override
  String get track_remove_local_msg => 'ステータス、進捗、スコア、日付がこのデバイスから削除されます。';

  @override
  String track_remove_online_msg(String tracker) {
    return 'エントリは $tracker に残ります。ここではこのシリーズとのリンクのみ削除されます。';
  }

  @override
  String update_from_repo(String repo) {
    return '$repo から';
  }

  @override
  String get update_from_other_repo => '別のリポジトリからアップデートしますか？';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name は $origin からインストールされました。バージョン $version は $other のものです。インストールすると、$name は $other からアップデートを受け取ります。そのリポジトリを信頼できる場合のみ続行してください。';
  }

  @override
  String get update_all_foreign => '一部のアップデートは別のリポジトリのものです';

  @override
  String get update_all_foreign_msg =>
      'アップデート後、これらの拡張機能は新しいリポジトリからアップデートを受け取ります。信頼できる場合のみ含めてください。';

  @override
  String get update_all_skip_foreign => '元のリポジトリからのみ';

  @override
  String get device_sync => 'デバイス間で同期';

  @override
  String get device_sync_summary => 'サーバー不要：デバイスの1台がホストになり、他のデバイスがペアリングします';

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
      'このデバイスはただちに受け付けを停止します。後で新しいQRコードで再度ペアリングできます。';

  @override
  String get device_sync_join_section => 'ホストに参加';

  @override
  String get device_sync_join_info =>
      '同期をホストしているデバイスとペアリングします。QRコードはそのデバイスの「デバイスを追加」にあります。';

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
  String get device_sync_pairing => 'ペアリング中… ホストでこのデバイスを承認してください';

  @override
  String get device_sync_paired => 'ホストとペアリングしました';

  @override
  String get device_sync_wrong_code =>
      'コードが正しくありません。ホストで新しいQRコードを表示して、もう一度お試しください。';

  @override
  String get device_sync_refused => 'ホストがこのデバイスを拒否したか、コードの有効期限が切れました。';

  @override
  String get device_sync_unreachable =>
      'ホストに接続できませんでした。両方のデバイスが同じネットワーク上にある必要があります。';

  @override
  String get device_sync_invite_info =>
      'もう一方のデバイスで、設定 → 同期 → デバイス間で同期 を開いてこのコードをスキャンするか、リンクを貼り付けてください。1回限り、5分間有効です。';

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
  String get device_sync_stop_host_title => 'ホストを停止しますか？';

  @override
  String get device_sync_stop_host_message =>
      '再開するまで、他のデバイスは同期できません。ホストが保存したデータはこのデバイスに残ります。';

  @override
  String get device_sync_scan_hint => 'ホストのQRコードにカメラを向けてください';

  @override
  String sync_refused(String what) {
    return '$whatのため同期が拒否されました。Mangayomiと同期サーバーを更新してから、もう一度お試しください。';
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
      'このシリーズにはこれらの番号のチャプターがありません。ソースに存在しないか、別の番号が付けられている可能性があります。';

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
  String get show_danmaku_subtitle => 'ソースが対応している場合に弾幕を表示';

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
  String get local_missing_badge => '欠落';

  @override
  String get add_new_books_to => '新しい本の追加先';

  @override
  String get keep_books_downloaded_tip =>
      'iCloud Drive の本は、容量を節約するためにこのデバイスから削除され、開いたときに再ダウンロードされることがあります。このデバイスに残すには、ファイルアプリでフォルダを長押しして「ダウンロードしたままにする」を選びます。';

  @override
  String book_not_added(String folder) {
    return '「$folder」にアクセスできないため、何も追加されませんでした。設定の「ダウンロード」でフォルダを選び直してください。';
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
  String adding_book(String name) {
    return '$name を追加しています…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name を開けませんでした: $reason';
  }

  @override
  String get pick_folder_hint => 'ピッカーで追加したいフォルダの中に入ってから、「開く」をタップします。';

  @override
  String get folders_unavailable => 'このインストールではフォルダを選べません';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return '署名サービスが Mangayomi を $signed として署名しましたが、アプリ本来の ID は $bundle です。iOS はこの 2 つが一致するときだけアプリにフォルダやファイルをその場で開かせるため、ここではフォルダを選べず、「ファイル」から Mangayomi で本を開くこともできません。代わりに本を Mangayomi 専用のフォルダ（ファイル › このiPhone内 › Mangayomi › local）に入れてください。Mangayomi が自動で読み込みます。「インポート」でも追加できます。';
  }

  @override
  String get show_in_files => '「ファイル」で表示';

  @override
  String get remove_from_library => 'ライブラリから削除';

  @override
  String get delete_file_everywhere => 'すべてのデバイスからファイルを削除';

  @override
  String get delete_files => 'ファイルを削除';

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
      'Mangayomi は写真に追加できません。設定 > プライバシーとセキュリティ > 写真 で許可してください。';

  @override
  String get picture_not_saved => '画像を保存できませんでした';

  @override
  String get picture_not_available => '画像はまだ読み込まれていません';

  @override
  String get downloads_stay_where_they_are =>
      'これまでのダウンロードは元のフォルダに残ります。そのフォルダがある限り、アプリはそこでダウンロードを見つけたり削除したりできます。新しいダウンロードは新しいフォルダに保存されます。';

  @override
  String get mark_previous_as_read => '前を既読にする';

  @override
  String get already_downloaded_or_queued => 'ダウンロード済みかキューにあります';

  @override
  String get download_deleted => 'ダウンロードを削除しました';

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
  String get sync_server_unreachable =>
      '同期サーバーに接続できないか、Mangayomi の同期サーバーではありません。アドレスと接続を確認してください。';

  @override
  String get sync_sign_in_again => '同期のセッションが終了しました。設定 > 同期 で再度サインインしてください。';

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
    return '$tracker にサインインできませんでした。もう一度お試しください。';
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
  String get mihon_runtime => 'Mihon 拡張機能ランタイム';

  @override
  String get mihon_runtime_ios_description =>
      'このデバイスで Mihon（Java）拡張機能を実行します。このビルドでは不完全なため、Mihon 拡張機能は動作しない場合があります。他の拡張機能には不要です。';

  @override
  String get android_proxy_description =>
      '任意: M-Extension-Server を実行しているデバイスのアドレス。Mihon 拡張機能をそこで実行します。';

  @override
  String get delete_cookies_message => 'アプリ内でこのソースのウェブサイトからサインアウトされます。';

  @override
  String get uninstall_extension_detail => '設定とサインイン情報は削除されます。ライブラリの作品は残ります。';

  @override
  String get needs_page_tap_zones => 'ページのタップゾーンをオンにすると使えます。';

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
  String get delete_all_downloads => 'すべてのダウンロードを削除';

  @override
  String get delete_all_downloads_message =>
      'このデバイスにダウンロードしたすべてのチャプターとエピソードが削除され、ダウンロードキューも空になります。ライブラリの作品は残ります。';

  @override
  String get downloads_deleted => 'ダウンロードを削除しました';

  @override
  String get local_folders_read => 'ローカルフォルダーを読み込み直しました';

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
      'EPUB ファイルを読み込みます。単独のファイル、またはタイトルごとのフォルダに入れてください。MOBI、AZW3、FB2 には対応していません。';

  @override
  String get local_formats_manga =>
      '各作品は章のフォルダです。画像フォルダ、または CBZ、ZIP、CBT、TAR ファイル。画像は JPG、PNG、WebP です。';

  @override
  String get local_formats_anime =>
      '各作品は動画ファイルのフォルダです。MP4、MKV、MOV、AVI、FLV、WMV、MPEG。';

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
  String get local_title_gone => 'このタイトルはフォルダにありません。';

  @override
  String local_folder_name_used(String name) {
    return '「$name」という名前のフォルダがすでにあります。';
  }

  @override
  String get local_folder_name_invalid => '名前に / や \\ は使えません';

  @override
  String get resolve_challenge => '認証を解決';

  @override
  String get resolve_cloudflare_challenge => 'Cloudflare の認証を解決';

  @override
  String get details => '詳細';

  @override
  String get sync_server_unsupported =>
      '同期サーバーは応答しましたが、このバージョンのアプリが同期できるサーバーではありません。アドレスを確認するか、サーバーを更新してください。';

  @override
  String get sync_pair_again =>
      'ホストはこのデバイスを認識しなくなりました。設定 > 同期 で、このデバイスをホストともう一度ペアリングしてください。';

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
  String book_cannot_open(String message) {
    return 'この本を開けません: $message';
  }

  @override
  String get book_cannot_open_now => '今はこの本を開けません。';

  @override
  String get book_format_not_supported =>
      'この端末のリーダーで開けるのは EPUB の本だけです。この本を EPUB に変換してから読んでください。';

  @override
  String get book_back => '戻る';

  @override
  String book_back_to_page(String page) {
    return '$pageページに戻る';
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
  String get book_bookmark_removed => 'しおりを削除しました';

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
  String get vocabulary_no_match => '一致する単語はありません。';

  @override
  String get vocabulary_deleted => '単語を削除しました';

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
  String get book_device_language => '端末の言語';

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
  String book_lookup_instead(String chosen, String used) {
    return '$chosenに接続できないため、$usedの結果です。';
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
  String get book_dictionaries_bilingual => '英中';

  @override
  String get book_dictionaries_english => '英英';

  @override
  String get book_dictionaries_note =>
      '辞書に接続できないときは、ダウンロード済みのオフライン辞書を、iPhone では iOS の辞書も使います。';

  @override
  String get book_dictionary_about_youdao => '中国語の語義とコリンズの英語定義';

  @override
  String get book_dictionary_about_bing => '中国語の語義と英語の定義・例文';

  @override
  String get book_dictionary_about_cambridge_zh => 'ケンブリッジ学習辞典の語義と中国語訳';

  @override
  String get book_dictionary_about_offline => '端末内の ECDICT：オフラインで使えます';

  @override
  String get book_dictionary_about_cambridge => '学習者向けの定義、ガイドワードと CEFR レベル付き';

  @override
  String get book_dictionary_about_oxford => 'オックスフォード現代英英辞典';

  @override
  String get book_dictionary_about_longman => 'ロングマン現代英英辞典';

  @override
  String get book_dictionary_about_google => 'Oxford Languages の短い定義と類義語';

  @override
  String get book_dictionary_about_vocabulary => '単語についての読みやすい解説と語義';

  @override
  String get book_dictionary_en => '英語の辞書';

  @override
  String get book_dictionary_zh => '中国語の辞書';

  @override
  String get book_dictionaries_note_zh => '選んだ辞書にない語は、ほかの辞書を上から順に調べます。';

  @override
  String get book_dictionary_about_apple => 'この iPhone の「設定」>「一般」>「辞書」でオンにした辞書';

  @override
  String get book_dictionary_about_guifan => '中国語の語釈と用例、英語付き';

  @override
  String get book_dictionary_about_moedict => '台湾教育部の辞書。古い言葉も引用例付き';

  @override
  String get book_dictionary_about_hanying => '中国語の語の英訳と用例';

  @override
  String get book_dictionary_about_cedict =>
      '中国語の語の英訳。オフラインで使えます：CC-CEDICT（CC BY-SA 4.0）';

  @override
  String get book_dictionary_about_baike => '百度の百科事典。人物、地名、出来事';

  @override
  String get book_dictionary_about_wiktionary => '英語の語釈';

  @override
  String get book_lookup_google => 'Google で検索';

  @override
  String get book_translator_apple => 'Apple 翻訳';

  @override
  String get book_translator_ai => 'AI モデル';

  @override
  String get book_translator_about_google => '無料、キー不要';

  @override
  String get book_translator_about_apple => 'この iPhone 上で翻訳：テキストは端末から出ません';

  @override
  String get book_translator_about_deepl => 'あなたの DeepL API キー。無料プランは月 50 万文字';

  @override
  String get book_translator_about_azure =>
      'あなたの Azure Translator キー。無料枠は月 200 万文字';

  @override
  String get book_translator_about_ai =>
      'OpenAI 互換の任意のモデル：アドレス、モデル、キー。この文での単語の意味も示します';

  @override
  String get book_translator_key => 'キー';

  @override
  String get book_translator_region => 'リージョン';

  @override
  String get book_translator_url => 'API アドレス';

  @override
  String get book_translator_model => 'モデル';

  @override
  String get book_translator_keys_stay => 'キーはこの端末の安全な保管領域にあり、同期やバックアップはされません。';

  @override
  String get book_translator_show_key => 'キーを表示';

  @override
  String get book_translator_hide_key => 'キーを隠す';

  @override
  String get book_translator_key_failed => 'キーをこの端末に保存できませんでした。アプリを閉じるまでは使えます。';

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
  String get book_lookup_apple_model => 'Apple Intelligence';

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
  String get book_search_all_chapters => 'すべての章を検索';

  @override
  String get book_search_opened_only => 'これまでに開いた章だけを検索しました。残りはソースから取得します。';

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
  String vocabulary_delete_words(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 語を削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String get anki_add => 'Ankiに追加';

  @override
  String get anki_export => 'Anki用に書き出す';

  @override
  String get anki_added => 'Ankiに追加しました';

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
  String get book_sleep_off => 'オフ';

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
      'Mangayomi ではなく iOS の「設定」アプリ（灰色の歯車）を開き、「アクセシビリティ」›「リーダーと読み上げ」›「声」で言語を選び、「拡張」または「プレミアム」と付いた声をダウンロードしてください。ここに表示されるようになります。';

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
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '更新設定により $count 作品をスキップしました',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => '更新エラーを消去しました';

  @override
  String get scale_type_fill_screen => '画面いっぱい';

  @override
  String get scale_type_shrink => '縮小のみ';

  @override
  String get danmaku_outline_thin => '細い';

  @override
  String get danmaku_outline_thick => '太い';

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
  String last_backup(String when) {
    return '最終バックアップ: $when';
  }

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    return '今のライブラリには漫画 $manga 件、アニメ $anime 件、小説 $novels 件があります。';
  }

  @override
  String get device_sync_leave_message =>
      'こちらでもあちらでも、何も削除されません。その間にここで削除したものは、このデバイスが再び参加すると戻ります。';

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
      'iPhone では、画面がロックされるとまもなくダウンロードが停止します。';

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
      'manga': '漫画',
      'anime': 'アニメ',
      'other': '漫画とアニメ',
    });
    return 'このバックアップを現在のライブラリに統合するか、$_temp0だけを置き換えるか選択してください。';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': 'アニメ',
      'other': '漫画とアニメ',
    });
    return '現在の$_temp0を削除し、このバックアップのもので置き換えます。それ以外はそのままです。';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': 'アニメ',
      'other': '漫画とアニメ',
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
      'manga': '漫画',
      'anime': 'アニメ',
      'other': '漫画とアニメ',
    });
    return '現在の$_temp0$currentCount作品を削除し、バックアップの$backupCount作品に置き換えます。ローカルの本を含め、それ以外はそのままです。ロールバックしない限り元に戻せません。';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '漫画',
      'anime': 'アニメ',
      'other': '漫画とアニメ',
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
}
