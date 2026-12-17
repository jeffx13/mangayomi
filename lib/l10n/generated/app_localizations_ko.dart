// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get library => '보관함';

  @override
  String get updates => '업데이트';

  @override
  String get history => '기록';

  @override
  String get browse => '탐색';

  @override
  String get more => '더보기';

  @override
  String get show_more => '더 보기';

  @override
  String get show_less => '접기';

  @override
  String get open_random_entry => '무작위 항목 열기';

  @override
  String get import => '가져오기';

  @override
  String get filter => '필터';

  @override
  String get ignore_filters => '필터 무시';

  @override
  String get downloaded => '다운로드됨';

  @override
  String get unread => '안 읽음';

  @override
  String get unwatched => '안 봄';

  @override
  String get started => '시작됨';

  @override
  String get bookmarked => '북마크됨';

  @override
  String get sort => '정렬';

  @override
  String get alphabetically => '가나다순';

  @override
  String get last_read => '최근에 읽음';

  @override
  String get last_watched => '최근에 시청함';

  @override
  String get last_update_check => '최근 업데이트 확인';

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
      other: '보관함에서 이 $mediaType의 $entryTypePlural $count개를 모두 삭제합니다.',
      one: '보관함에서 이 $mediaType의 유일한 $entryType을(를) 삭제합니다.',
    );
    return '$_temp0\n이 작업은 보관함에서 해당 $mediaType 전체를 제거합니다.\n\n참고: 실제 파일은 삭제되지 않습니다.';
  }

  @override
  String get chapter => '화';

  @override
  String get episode => '에피소드';

  @override
  String get unread_count => '안 읽은 개수';

  @override
  String get unwatched_count => '안 본 개수';

  @override
  String get latest_chapter => '최신 화';

  @override
  String get latest_episode => '최신 에피소드';

  @override
  String get date_added => '추가된 날짜';

  @override
  String get display => '표시';

  @override
  String get display_mode => '표시 모드';

  @override
  String get compact_grid => '작은 그리드';

  @override
  String get compression_level => '압축 수준';

  @override
  String compression_info(Object level) {
    return '압축률이 높을수록 백업 파일 용량은 줄어들지만 CPU를 더 많이 사용합니다. 기본값: $level';
  }

  @override
  String get comfortable_grid => '편안한 그리드';

  @override
  String get cover_only_grid => '표지만 표시하는 그리드';

  @override
  String get list => '목록';

  @override
  String get badges => '배지';

  @override
  String get downloaded_chapters => '다운로드한 화';

  @override
  String get downloaded_episodes => '다운로드한 에피소드';

  @override
  String get language => '언어';

  @override
  String get local_source => '로컬 소스';

  @override
  String get tabs => '탭';

  @override
  String get show_category_tabs => '카테고리 탭 표시';

  @override
  String get show_numbers_of_items => '항목 수 표시';

  @override
  String get other => '기타';

  @override
  String get show_continue_reading_buttons => '계속 읽기 버튼 표시';

  @override
  String get show_continue_watching_buttons => '계속 시청하기 버튼 표시';

  @override
  String get empty_library => '보관함이 비어있음';

  @override
  String get search => '검색';

  @override
  String get no_recent_updates => '최근 업데이트 없음';

  @override
  String get remove_everything => '모두 지우기';

  @override
  String get read_again => '다시 읽기';

  @override
  String get watch_again => '다시 보기';

  @override
  String remove_history_msg(String tab) {
    return '\'$tab\' 탭의 기록을 지울까요? 다른 탭은 그대로입니다.';
  }

  @override
  String remove_updates_msg(String tab) {
    return '\'$tab\' 탭의 업데이트를 지울까요? 다른 탭은 그대로입니다.';
  }

  @override
  String get ok => '확인';

  @override
  String get cancel => '취소';

  @override
  String get remove => '삭제';

  @override
  String get last_used => '최근 사용';

  @override
  String get pinned => '고정됨';

  @override
  String get sources => '소스';

  @override
  String get install => '설치';

  @override
  String get update => '업데이트';

  @override
  String get latest => '최신';

  @override
  String get extensions => '확장 프로그램';

  @override
  String get no_extension_repositories => '확장 저장소가 아직 없습니다';

  @override
  String get add_repository => '저장소 추가';

  @override
  String get no_extensions_listed => '표시할 확장 프로그램이 없습니다';

  @override
  String get manage_repositories => '저장소';

  @override
  String get migrate => '마이그레이션';

  @override
  String get mass_migration_title => '일괄 마이그레이션';

  @override
  String get mass_migration_leave_title => '이전을 중단할까요?';

  @override
  String get mass_migration_leave_msg => '이미 이전한 작품은 그대로 두고, 나머지는 이전하지 않습니다.';

  @override
  String get mass_migration_preview_items => '항목 미리보기';

  @override
  String get mass_migration_destination_source => '대상 소스';

  @override
  String get mass_migration_no_library_items => '일괄 마이그레이션할 보관함 항목이 없습니다.';

  @override
  String get mass_migration_no_destination_sources => '설치된 대상 소스가 없습니다.';

  @override
  String get mass_migration_installed => '설치됨';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
      one: '1개 항목',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => '대상 소스 선택';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return '$source · $language에서 일치하는 항목 찾는 중';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return '항목 처리 중: $current / $total';
  }

  @override
  String get mass_migration_waiting_next_item => '다음 항목 처리 전 2초 대기 중...';

  @override
  String get mass_migration_waiting_next_migration => '다음 마이그레이션 전 2초 대기 중...';

  @override
  String mass_migration_matched_so_far(int count) {
    return '지금까지 일치한 항목: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return '일치하지 않음: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return '$source의 일치 항목 검토';
  }

  @override
  String mass_migration_found_matches(int count) {
    return '일치하는 항목 찾음: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return '일치하는 항목 없음: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return '마이그레이션하도록 선택됨: $count';
  }

  @override
  String get mass_migration_finish_review => '검토 완료';

  @override
  String mass_migration_migrate_selected(int count) {
    return '선택한 항목 마이그레이션 ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return '선택한 항목을 $source(으)로 마이그레이션 중';
  }

  @override
  String get mass_migration_no_items_selected => '마이그레이션할 항목이 선택되지 않았습니다.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return '마이그레이션 중: $current / $total';
  }

  @override
  String get mass_migration_complete => '일괄 마이그레이션 완료';

  @override
  String get mass_migration_complete_success_message =>
      '선택한 모든 항목이 성공적으로 처리되었습니다.';

  @override
  String get mass_migration_complete_partial_message =>
      '마이그레이션이 완료되었지만 수동으로 확인해야 할 항목이 일부 있습니다.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => '처리됨';

  @override
  String get mass_migration_matched => '일치함';

  @override
  String get mass_migration_migrated => '마이그레이션됨';

  @override
  String get mass_migration_skipped => '건너뜀';

  @override
  String get mass_migration_failed => '실패함';

  @override
  String get mass_migration_failed_items => '실패한 항목';

  @override
  String get mass_migration_exit => '일괄 마이그레이션 종료';

  @override
  String get mass_migration_no_destination_match => '일치하는 대상을 찾을 수 없음';

  @override
  String get mass_migration_no_destination_chapters =>
      '대상에 챕터가 없어 이 작품을 이전할 수 없습니다.';

  @override
  String mass_migration_query(Object query) {
    return '검색어: $query';
  }

  @override
  String get mass_migration_skip => '건너뛰기';

  @override
  String get mass_migration_loading => '로딩 중...';

  @override
  String get loading => '불러오는 중';

  @override
  String get mass_migration_choose_another_result => '다른 결과 선택';

  @override
  String get mass_migration_source_chapters => '원본 화';

  @override
  String get mass_migration_destination_chapters => '대상 화';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count화',
      one: '1화',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원본 $count화',
      one: '원본 1화',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '대상 $count화',
      one: '대상 1화',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => '화를 찾을 수 없습니다.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return '그리고 $count개 더...';
  }

  @override
  String get mass_migration_unknown_title => '알 수 없는 제목';

  @override
  String get mass_migration_unknown_match => '알 수 없는 일치 항목';

  @override
  String get mass_migration_unknown_source => '알 수 없는 소스';

  @override
  String get mass_migration_unknown_chapter => '알 수 없는 화';

  @override
  String get migrate_confirm => '다른 소스로 마이그레이션';

  @override
  String get clean_database => '데이터베이스 정리';

  @override
  String cleaned_database(num x) {
    return '데이터베이스가 정리되었습니다! $x개의 항목이 삭제되었습니다.';
  }

  @override
  String get clean_database_desc => '보관함에 추가되지 않은 모든 항목을 제거합니다!';

  @override
  String get incognito_mode => '시크릿 모드';

  @override
  String get incognito_mode_description => '읽기 기록을 일시 중지합니다.';

  @override
  String get downloaded_only => '다운로드 항목만';

  @override
  String get downloaded_only_description => '보관함에 다운로드한 항목만 표시합니다.';

  @override
  String get download_queue => '다운로드 대기열';

  @override
  String get categories => '카테고리';

  @override
  String get statistics => '통계';

  @override
  String get settings => '설정';

  @override
  String get about => '정보';

  @override
  String get open_source_licenses => '오픈 소스 라이선스';

  @override
  String get open_source_licenses_subtitle => 'Mangayomi를 구성하는 패키지와 각 라이선스';

  @override
  String get open_source_licenses_empty => '라이선스 정보가 없습니다.';

  @override
  String get help => '도움말';

  @override
  String get no_downloads => '다운로드 없음';

  @override
  String get edit_categories => '카테고리 편집';

  @override
  String get add => '추가';

  @override
  String get add_category => '카테고리 추가';

  @override
  String get name => '이름';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist => '같은 이름의 카테고리가 이미 존재합니다!';

  @override
  String get delete_category => '카테고리 삭제';

  @override
  String delete_category_msg(Object name) {
    return '$name 카테고리를 삭제하시겠습니까?';
  }

  @override
  String get rename_category => '카테고리 이름 변경';

  @override
  String get general => '일반';

  @override
  String get app_language => '앱 언어';

  @override
  String get default_subtitle_language => '기본 자막 언어';

  @override
  String get appearance => '모양';

  @override
  String get theme => '테마';

  @override
  String get dark_mode => '다크 모드';

  @override
  String get follow_system_theme => '시스템 테마 따르기';

  @override
  String get on => '켜짐';

  @override
  String get off => '꺼짐';

  @override
  String get pure_black_dark_mode => '완전한 블랙 다크 모드';

  @override
  String get tint_surfaces_with_palette => '팔레트로 표면 물들이기';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      '예전처럼 배경, 카드, 바를 선택한 팔레트로 물들입니다. 끄면 중립색으로 남고 팔레트는 강조색에만 쓰입니다.';

  @override
  String get timestamp => '타임스탬프';

  @override
  String get relative_timestamp => '상대적 타임스탬프';

  @override
  String get relative_timestamp_short => '짧게 (오늘, 어제)';

  @override
  String get relative_timestamp_long => '길게 (짧게+, n일 전)';

  @override
  String get date_format => '날짜 형식';

  @override
  String get reader => '리더';

  @override
  String get refresh => '새로고침';

  @override
  String get reader_subtitle => '읽기 모드, 표시, 탐색';

  @override
  String get default_reading_mode => '기본 읽기 모드';

  @override
  String get reading_mode_vertical => '수직';

  @override
  String get reading_mode_left_to_right => '왼쪽에서 오른쪽으로';

  @override
  String get reading_mode_right_to_left => '오른쪽에서 왼쪽으로';

  @override
  String get reading_mode_vertical_continuous => '수직 연속';

  @override
  String get reading_mode_webtoon => '웹툰';

  @override
  String get double_tap_animation_speed => '더블 탭 애니메이션 속도';

  @override
  String get normal => '보통';

  @override
  String get fast => '빠름';

  @override
  String get no_animation => '애니메이션 없음';

  @override
  String get animate_page_transitions => '페이지 전환 애니메이션';

  @override
  String get crop_borders => '여백 자르기';

  @override
  String get downloads => '다운로드';

  @override
  String get download_location => '다운로드 위치';

  @override
  String get custom_location => '사용자 지정 위치';

  @override
  String get only_on_wifi => 'Wi-Fi에서만';

  @override
  String get save_as_cbz_archive => 'CBZ 압축 파일로 저장';

  @override
  String get delete_download_after_reading => '읽거나 본 후 다운로드 삭제';

  @override
  String get delete_after_reading_slot => '삭제할 챕터 또는 에피소드';

  @override
  String get delete_after_reading_last => '방금 읽거나 본 것';

  @override
  String delete_after_reading_nth(int n) {
    return '$n개 전의 챕터 또는 에피소드';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      '읽은 챕터나 본 에피소드를 몇 개 남겨 두면 오프라인에서도 다시 볼 수 있습니다.';

  @override
  String get delete_bookmarked_after_reading => '북마크한 챕터나 에피소드도 함께 삭제';

  @override
  String get auto_download => '자동 다운로드';

  @override
  String get download_new_chapters => '새 화 다운로드';

  @override
  String get download_new_chapters_subtitle =>
      '보관함을 업데이트한 후, 보관함에 있는 작품의 새 안 읽은 화를 다운로드 대기열에 추가합니다.';

  @override
  String get download_new_chapters_included => '이 카테고리만';

  @override
  String get download_new_chapters_excluded => '이 카테고리 제외';

  @override
  String get download_new_chapters_all_categories => '모든 카테고리';

  @override
  String get download_ahead => '읽는 중 미리 다운로드';

  @override
  String get download_ahead_subtitle =>
      '보관함에 있는 작품의 다운로드된 화를 읽는 동안, 다음 안 읽은 화를 다운로드합니다.';

  @override
  String download_ahead_count(int n) {
    return '다음 $n화';
  }

  @override
  String get download_ahead_watching => '시청 중 미리 다운로드';

  @override
  String get download_ahead_watching_subtitle =>
      '보관함에 있는 작품의 다운로드된 에피소드를 시청하는 동안, 다음 시청하지 않은 에피소드를 다운로드합니다.';

  @override
  String download_ahead_episodes(int n) {
    return '다음 에피소드 $n개';
  }

  @override
  String get concurrent_downloads => '동시 다운로드 수';

  @override
  String get only_include_pinned_sources => '고정된 소스만 포함';

  @override
  String get nsfw_sources => 'NSFW (18+) 소스';

  @override
  String get nsfw_sources_show => '소스 및 확장 프로그램 목록에 표시';

  @override
  String get nsfw_sources_info =>
      '이 설정을 꺼도 비공식적이거나 플래그가 잘못 지정된 확장 프로그램에서 NSFW(18+) 콘텐츠가 노출되는 것을 막지는 못합니다.';

  @override
  String get version => '버전';

  @override
  String get check_for_update => '업데이트 확인';

  @override
  String get release_notes => '릴리스 노트';

  @override
  String get logs_on => '로깅 활성화';

  @override
  String get share_app_logs => '앱 로그 공유';

  @override
  String get no_app_logs => '사용 가능한 logs.txt가 없습니다!';

  @override
  String get failed => '실패!';

  @override
  String n_days_ago(Object days) {
    return '$days일 전';
  }

  @override
  String get today => '오늘';

  @override
  String get yesterday => '어제';

  @override
  String get a_week_ago => '1주일 전';

  @override
  String get next_week => '다음 주';

  @override
  String get add_to_library => '보관함에 추가';

  @override
  String get remove_from_library_msg => '보관함에서 뺄까요? 읽은 기록과 다운로드는 남습니다.';

  @override
  String get completed => '완결';

  @override
  String get ongoing => '연재 중';

  @override
  String get on_hiatus => '휴재';

  @override
  String get canceled => '취소됨';

  @override
  String get publishing_finished => '출판 완료';

  @override
  String get unknown => '알 수 없음';

  @override
  String get error => '오류';

  @override
  String error_with_message(Object error) {
    return '오류: $error';
  }

  @override
  String get no_pages_available => '오류: 사용 가능한 페이지가 없습니다';

  @override
  String get set_categories => '카테고리 설정';

  @override
  String get edit => '편집';

  @override
  String get in_library => '보관함에 있음';

  @override
  String get filter_scanlator_groups => '번역 그룹 필터';

  @override
  String get reset => '초기화';

  @override
  String get by_chapter_number => '화 번호별';

  @override
  String get by_episode_number => '에피소드 번호별';

  @override
  String get by_upload_date => '업로드 날짜별';

  @override
  String get source_title => '소스 제목';

  @override
  String get create_extension => '확장 프로그램 만들기';

  @override
  String get developer_mode => '개발자 모드';

  @override
  String get developer_mode_subtitle => '확장 프로그램 개발자 도구 표시 (확장 프로그램 생성, 코드 편집)';

  @override
  String get choose_extension_language => '확장 프로그램 언어 선택';

  @override
  String get lang => '언어';

  @override
  String get base_url => '기본 URL';

  @override
  String get api_url_optional => 'API URL (선택)';

  @override
  String get icon_url => '아이콘 URL';

  @override
  String get source_icon_url => '소스 아이콘 URL';

  @override
  String get notes => '참고사항';

  @override
  String get extension_name_example => '예: myAnime';

  @override
  String get language_code_example => '예: ko';

  @override
  String get base_url_example => '예: https://example.com';

  @override
  String get api_url_example => '예: https://api.example.com';

  @override
  String get extension_notes_example => '예: 이 확장 프로그램은 로그인이 필요합니다';

  @override
  String get type => '유형';

  @override
  String get target => '대상';

  @override
  String get source_type_single => '단일';

  @override
  String get source_type_multi => '다중';

  @override
  String get source_type_torrent => '토렌트';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader 컴파일 JS';

  @override
  String get source_created_successfully => '소스가 성공적으로 생성되었습니다';

  @override
  String get source_updated_successfully => '소스를 업데이트했습니다';

  @override
  String get source_already_exists => '소스가 이미 존재합니다';

  @override
  String get error_when_creating_source => '소스 생성 중 오류 발생';

  @override
  String get error_when_updating_source => '소스를 업데이트하는 중 오류가 발생했습니다';

  @override
  String get cookies_deleted => '쿠키가 삭제되었습니다!';

  @override
  String get delete_all_cookies => '모든 쿠키 삭제';

  @override
  String get chapter_number => '화 번호';

  @override
  String get episode_number => '에피소드 번호';

  @override
  String get share => '공유';

  @override
  String n_chapters(num n) {
    return '$n화';
  }

  @override
  String missing_chapters(num count) {
    return '$count화 누락됨';
  }

  @override
  String get no_description => '설명 없음';

  @override
  String get resume => '이어서 보기';

  @override
  String get read => '읽기';

  @override
  String get watch => '시청';

  @override
  String get popular => '인기';

  @override
  String get open_in_browser => '브라우저에서 열기';

  @override
  String get clear_cookie => '쿠키 지우기';

  @override
  String get show_page_number => '페이지 번호 표시';

  @override
  String get from_library => '보관함에서';

  @override
  String get downloaded_chapter => '다운로드한 화';

  @override
  String page(Object page) {
    return '$page 페이지';
  }

  @override
  String get global_search => '전체 검색';

  @override
  String get color_blend_level => '색상 혼합 수준';

  @override
  String current(Object char) {
    return '현재 $char';
  }

  @override
  String finished(Object char) {
    return '완료된 $char';
  }

  @override
  String next(Object char) {
    return '다음 $char';
  }

  @override
  String previous(Object char) {
    return '이전 $char';
  }

  @override
  String get no_result => '결과 없음';

  @override
  String get send => '보내기';

  @override
  String get delete => '삭제';

  @override
  String get start_downloading => '지금 다운로드 시작';

  @override
  String get retry => '재시도';

  @override
  String download_failed_for(String chapter, String reason) {
    return '$chapter 다운로드 실패: $reason';
  }

  @override
  String get waiting_for_wifi => 'Wi-Fi 대기 중';

  @override
  String get waiting_for_network => '네트워크 대기 중';

  @override
  String get downloads_wait_for_network =>
      '연결되어 있지 않습니다. 연결이 돌아오면 다운로드를 이어갑니다.';

  @override
  String get download_no_video => '소스가 다운로드할 수 있는 영상을 반환하지 않았습니다';

  @override
  String get download_source_timeout => '소스가 제때 응답하지 않았습니다';

  @override
  String get cancel_all_downloads => '모든 다운로드 취소';

  @override
  String get cancel_all_downloads_msg =>
      '대기열의 모든 다운로드를 취소할까요? 지금까지 저장된 부분은 삭제됩니다.';

  @override
  String get clear_failed_downloads => '실패 항목 지우기';

  @override
  String get clear_failed_downloads_msg => '실패한 다운로드를 대기열에서 지울까요?';

  @override
  String update_check_failed(String reason) {
    return '업데이트를 확인하지 못했습니다: $reason';
  }

  @override
  String get retry_failed => '실패 항목 다시 시도';

  @override
  String get backup_created => '백업을 만들었습니다';

  @override
  String backup_failed(String reason) {
    return '백업 실패: $reason';
  }

  @override
  String get backup_unrecognized => '복원할 수 있는 백업 파일이 아닙니다.';

  @override
  String restore_failed(String reason) {
    return '복원하지 못했습니다: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return '백업을 복원했지만 동기화 서버로 보내지 못했습니다($reason). 다음 동기화가 성공할 때까지 서버에는 이전 데이터가 남습니다.';
  }

  @override
  String get sync_sign_in_failed => '로그인하지 못했습니다';

  @override
  String sync_sign_in_failed_reason(String reason) {
    return '로그인하지 못했습니다: $reason';
  }

  @override
  String get add_chapters => '화 추가';

  @override
  String get delete_chapters => '화를 삭제하시겠습니까?';

  @override
  String get local_chapters_files_stay =>
      '파일 자체는 삭제되지 않으므로 다시 스캔하면 다시 나타날 수 있습니다.';

  @override
  String get default0 => '기본값';

  @override
  String get total_chapters => '총 화수';

  @override
  String get total_episodes => '총 에피소드';

  @override
  String get import_local_file => '로컬 파일 가져오기';

  @override
  String get import_files => '파일';

  @override
  String get split_epub_chapters => '화별로 나누기';

  @override
  String get split_epub_chapters_description => '각 EPUB 챕터를 별도의 항목으로 가져옵니다.';

  @override
  String get dont_split_epub_chapters => '나누지 않음';

  @override
  String get nothing_read_recently => '최근에 읽은 항목이 없습니다';

  @override
  String get nothing_watched_recently => '최근에 시청한 항목이 없습니다';

  @override
  String get status => '상태';

  @override
  String get not_started => '시작 안 함';

  @override
  String get score => '점수';

  @override
  String get start_date => '시작일';

  @override
  String get finish_date => '종료일';

  @override
  String get reading => '읽는 중';

  @override
  String get on_hold => '보류 중';

  @override
  String get dropped => '하차';

  @override
  String get plan_to_read => '읽을 예정';

  @override
  String get re_reading => '재독 중';

  @override
  String get chapters => '화';

  @override
  String get add_tracker => '트래킹 추가';

  @override
  String get one_tracker => '1개의 트래커';

  @override
  String n_tracker(Object n) {
    return '$n개의 트래커';
  }

  @override
  String get tracking => '트래킹';

  @override
  String get syncing => '동기화';

  @override
  String get sync_logged => '로그인됨';

  @override
  String get syncing_subtitle => '셀프 호스팅 서버를 통해 여러 기기 간에 진행 상황을 동기화합니다.';

  @override
  String get last_sync => '마지막 동기화';

  @override
  String get sync_login_browser => '브라우저로 로그인';

  @override
  String get sync_server => '동기화 서버 주소';

  @override
  String get sync_starting => '동기화 시작 중...';

  @override
  String get sync_finished => '동기화 완료';

  @override
  String get sync_failed => '동기화 실패';

  @override
  String get sync_restore_in_progress => '동기화 건너뜀 — 복원 진행 중';

  @override
  String sync_progress_percent(Object percent) {
    return '동기화 중… $percent%';
  }

  @override
  String get sync_progress_indeterminate => '동기화 중…';

  @override
  String get sync_button_sync => '진행 상황 동기화';

  @override
  String get sync_button_upload => '업로드 전용';

  @override
  String get sync_button_upload_info =>
      '이 기기의 데이터가 서버의 데이터에 덮어씌워집니다. 서버의 데이터는 삭제되지 않습니다.';

  @override
  String get sync_button_download => '다운로드 전용';

  @override
  String get sync_button_download_info =>
      '서버에서 모든 데이터를 가져옵니다. 이 기기의 데이터는 삭제되지 않습니다.';

  @override
  String get sync_status_not_configured => '연결되지 않음';

  @override
  String get sync_status_checking => '연결 확인 중...';

  @override
  String get sync_status_connected => '연결됨';

  @override
  String get sync_status_unauthorized => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get sync_status_unreachable => '서버에 연결할 수 없음';

  @override
  String get sync_section_general => '일반';

  @override
  String get sync_on => '동기화 활성화';

  @override
  String get sync_auto => '자동 동기화';

  @override
  String get sync_auto_warning => '자동 동기화는 현재 실험적인 기능입니다!';

  @override
  String get sync_auto_off => '꺼짐';

  @override
  String get sync_auto_5_minutes => '5분마다';

  @override
  String get sync_auto_10_minutes => '10분마다';

  @override
  String get sync_auto_30_minutes => '30분마다';

  @override
  String get sync_auto_1_hour => '1시간마다';

  @override
  String get sync_auto_3_hours => '3시간마다';

  @override
  String get sync_auto_6_hours => '6시간마다';

  @override
  String get sync_auto_12_hours => '12시간마다';

  @override
  String get dialog_confirm => '확인';

  @override
  String get description => '설명';

  @override
  String get reorder_navigation => '내비게이션 사용자 설정';

  @override
  String get reorder_navigation_description =>
      '필요에 따라 내비게이션 순서를 변경하고 켜거나 끌 수 있습니다.';

  @override
  String get floating_navigation_bar => '떠 있는 내비게이션 바';

  @override
  String get floating_navigation_bar_description =>
      '고정된 내비게이션 바 대신 떠 있는 캡슐을 사용합니다.';

  @override
  String get show_updates_badge => '업데이트 아이콘에 배지 표시';

  @override
  String get show_updates_badge_description =>
      '업데이트를 마지막으로 연 이후 발견된 챕터 수를 표시합니다.';

  @override
  String get full_screen_player => '전체 화면 사용';

  @override
  String get full_screen_player_info => '비디오 재생 시 자동으로 전체 화면을 사용합니다.';

  @override
  String episode_progress(Object n) {
    return '진행률: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n개 에피소드';
  }

  @override
  String missing_episodes(num count) {
    return '$count개 에피소드 누락됨';
  }

  @override
  String get manga_sources => '만화 소스';

  @override
  String get anime_sources => '애니 소스';

  @override
  String get novel_sources => '소설 소스';

  @override
  String get anime_extensions => '애니 확장 프로그램';

  @override
  String get manga_extensions => '만화 확장 프로그램';

  @override
  String get novel_extensions => '소설 확장 프로그램';

  @override
  String get extension_settings => '확장 프로그램 설정';

  @override
  String get anime => '애니';

  @override
  String get manga => '만화';

  @override
  String get novel => '소설';

  @override
  String get library_no_category_exist => '아직 카테고리가 없습니다.';

  @override
  String get watching => '시청 중';

  @override
  String get plan_to_watch => '시청 예정';

  @override
  String get re_watching => '재시청 중';

  @override
  String get episodes => '에피소드';

  @override
  String get download => '다운로드';

  @override
  String get new_update_available => '새 업데이트 사용 가능';

  @override
  String get searching_for_updates => '업데이트 검색 중...';

  @override
  String get no_new_updates_available => '새로운 업데이트가 없습니다.';

  @override
  String get uninstall => '제거';

  @override
  String uninstall_extension(Object ext) {
    return '$ext 확장 프로그램을 제거하시겠습니까?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return '모든 $type 검색하려면 두 번 탭하세요';
  }

  @override
  String get show_nav_double_tap_tooltip => '더블 탭 검색 힌트 표시';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      '만화/애니/소설 탭에서 더블 탭하면 전체 검색이 열린다는 툴팁을 표시합니다.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\"은(는) 이미 $source을(를) 통해 보관함에 있습니다.';
  }

  @override
  String get add_anyway => '계속 추가';

  @override
  String get extension_detail => '확장 프로그램 상세 정보';

  @override
  String get scale_type => '화면 비율 유형';

  @override
  String get scale_type_fit_screen => '화면에 맞춤';

  @override
  String get scale_type_stretch => '늘리기';

  @override
  String get scale_type_fit_width => '너비에 맞춤';

  @override
  String get scale_type_fit_height => '높이에 맞춤';

  @override
  String get scale_type_original_size => '원본 크기';

  @override
  String get scale_type_smart_fit => '스마트 맞춤';

  @override
  String get page_preload_amount => '미리 불러올 페이지 수';

  @override
  String get page_preload_amount_subtitle =>
      '읽을 때 미리 로드할 페이지 수입니다. 값이 클수록 읽기가 더 부드러워지지만 캐시 및 네트워크 사용량이 늘어납니다.';

  @override
  String get image_loading_error => '이 이미지를 불러올 수 없습니다';

  @override
  String get add_episodes => '에피소드 추가';

  @override
  String get video_quality => '화질';

  @override
  String get video_subtitle => '자막';

  @override
  String get check_for_extension_updates => '확장 프로그램 업데이트 확인';

  @override
  String get auto_extensions_updates => '자동 확장 프로그램 업데이트';

  @override
  String get auto_extensions_updates_subtitle =>
      '새 버전이 있을 때 자동으로 확장 프로그램을 업데이트합니다.';

  @override
  String get check_for_app_updates => '시작 시 앱 업데이트 확인';

  @override
  String get reading_mode => '읽기 모드';

  @override
  String get custom_filter => '사용자 정의 필터';

  @override
  String get background_color => '배경색';

  @override
  String get white => '흰색';

  @override
  String get black => '검은색';

  @override
  String get grey => '회색';

  @override
  String get automaic => '자동';

  @override
  String get load_more => '더 불러오기';

  @override
  String get cancel_all_for_this_series => '이 시리즈 모두 취소';

  @override
  String get move_to_top => '맨 위로 이동';

  @override
  String get move_series_to_top => '시리즈를 맨 위로 이동';

  @override
  String get move_to_bottom => '맨 아래로 이동';

  @override
  String get move_series_to_bottom => '시리즈를 맨 아래로 이동';

  @override
  String get login => '로그인';

  @override
  String login_into(Object tracker) {
    return '$tracker 로그인';
  }

  @override
  String get email_adress => '이메일 주소';

  @override
  String get wrong_email_or_password => '이메일 또는 비밀번호가 올바르지 않습니다';

  @override
  String get password => '비밀번호';

  @override
  String log_out_from(Object tracker) {
    return '$tracker에서 로그아웃하시겠습니까?';
  }

  @override
  String get log_out => '로그아웃';

  @override
  String get update_pending => '업데이트 대기 중';

  @override
  String get update_all => '모두 업데이트';

  @override
  String get backup_and_restore => '백업 및 복원';

  @override
  String get create_backup => '백업 생성';

  @override
  String get restore_backup => '백업 복원';

  @override
  String get encrypt_backups => '백업 암호화';

  @override
  String get encrypt_backups_info => 'AES 암호화를 사용하여 백업 파일을 비밀번호로 보호합니다.';

  @override
  String get no_secure_storage => '보안 저장소를 찾을 수 없음';

  @override
  String get no_keyring_warning =>
      '이 시스템에는 사용 가능한 키링 서비스가 없으므로 비밀번호를 안전하게 저장할 수 없습니다.\n\n대신 로컬 앱 데이터베이스에 암호화되지 않은 상태로 저장하시겠습니까? 기기의 앱 데이터에 접근할 수 있는 사람은 누구나 읽을 수 있습니다.';

  @override
  String get enter_backup_password => '백업 비밀번호 입력';

  @override
  String get incorrect_password_try_again => '잘못된 비밀번호입니다. 다시 시도해 주세요.';

  @override
  String get set_backup_password => '백업 비밀번호 설정';

  @override
  String get confirm_password => '비밀번호 확인';

  @override
  String get passwords_do_not_match => '비밀번호가 일치하지 않습니다';

  @override
  String get password_required_to_restore => '이 백업을 복원하려면 비밀번호가 필요합니다.';

  @override
  String get backup_frequency => '백업 빈도';

  @override
  String get backup_location => '백업 위치';

  @override
  String get backup_and_restore_warning_info => '백업본은 다른 곳에도 안전하게 보관해야 합니다';

  @override
  String get library_entries => '보관함 항목';

  @override
  String get chapters_and_episode => '화 및 에피소드';

  @override
  String get every_6_hours => '6시간마다';

  @override
  String get every_12_hours => '12시간마다';

  @override
  String get daily => '매일';

  @override
  String get every_2_days => '2일마다';

  @override
  String get weekly => '매주';

  @override
  String get restore_backup_warning_title =>
      '백업을 복원하면 기존 데이터를 모두 덮어씁니다.\n\n복원을 계속하시겠습니까?';

  @override
  String get restore_sync_question_title => '이 복원 데이터를 동기화하시겠습니까?';

  @override
  String get restore_sync_question_message_replace =>
      '이 기기는 동기화 서버에 연결되어 있습니다. 복원한 라이브러리를 지금 업로드하시겠습니까? 다른 기기의 데이터를 덮어씁니다. 아니요를 선택하면 아무것도 업로드되지 않습니다.';

  @override
  String get restore_sync_question_message_merge =>
      '이 기기는 동기화 서버에 연결되어 있습니다. 이번 복원으로 바뀐 내용을 지금 동기화하시겠습니까? 서버와 다른 기기의 더 최신 데이터는 유지됩니다. 아니요를 선택하면 다음 동기화 때 올라갑니다.';

  @override
  String get restore_sync_question_skip => '지금은 안 함';

  @override
  String get restore_sync_question_confirm => '예, 동기화합니다';

  @override
  String get restore_sync_disabled_question_title => '현재 동기화가 비활성화되어 있습니다';

  @override
  String get restore_sync_disabled_question_message =>
      '동기화가 꺼져 있습니다. 다시 켜서 이 복원된 데이터를 서버에 업로드하시겠습니까?';

  @override
  String get restore_sync_question_reenable => '예, 다시 활성화 및 동기화';

  @override
  String get restore_sync_question_keep_disabled => '비활성화 유지';

  @override
  String get restore_sync_uploading => '복원된 데이터를 서버에 동기화 중…';

  @override
  String get restore_sync_upload_success => '복원된 데이터가 서버에 동기화되었습니다';

  @override
  String get services => '서비스';

  @override
  String get tracking_warning_info =>
      '트래킹 서비스의 챕터 진행 상황을 업데이트하기 위한 단방향 동기화입니다. 각 항목의 트래킹 버튼에서 개별 항목에 대한 트래킹을 설정하세요.';

  @override
  String get use_page_tap_zones => '페이지 탭 영역 사용';

  @override
  String get manage_trackers => '트래커 관리';

  @override
  String get restore => '복원';

  @override
  String get backups => '백업';

  @override
  String get by_scanlator => '번역 그룹별';

  @override
  String get by_name => '이름순';

  @override
  String get installed => '설치됨';

  @override
  String get auto_scroll => '자동 스크롤';

  @override
  String get auto_scroll_continuous_only => '연속 읽기 모드에서만 사용할 수 있습니다';

  @override
  String get chapter_load_offline_hint =>
      '소스에 연결할 수 없습니다. 다운로드한 챕터는 오프라인으로 읽을 수 있습니다.';

  @override
  String get video_audio => '오디오';

  @override
  String get video_audio_info => '선호하는 언어, 피치 보정, 오디오 채널';

  @override
  String get player => '플레이어';

  @override
  String get markEpisodeAsSeenSetting => '에피소드를 시청한 것으로 표시할 지점';

  @override
  String get mark_duplicate_chapters_read => '중복 화 번호를 읽은 상태로 표시';

  @override
  String get skip_read_chapters => '읽은 화 건너뛰기';

  @override
  String get skip_read_chapters_subtitle => '다음 화와 이전 화로 이동할 때 이미 읽은 화를 건너뜁니다.';

  @override
  String get skip_filtered_chapters => '필터링된 화 건너뛰기';

  @override
  String get skip_duplicate_chapters => '중복 화 건너뛰기';

  @override
  String get skip_duplicate_chapters_subtitle =>
      '화 번호마다 한 편만 읽습니다. 가능하면 같은 번역팀의 판본을 읽습니다.';

  @override
  String get default_skip_intro_length => '기본 인트로 건너뛰기 시간';

  @override
  String get default_playback_speed_length => '기본 재생 속도';

  @override
  String get updateProgressAfterReading => '읽은 후 진행 상황 업데이트';

  @override
  String get no_sources_installed => '설치된 소스가 없습니다!';

  @override
  String get show_extensions => '확장 프로그램 표시';

  @override
  String get default_skip_forward_skip_length => '두 번 탭 건너뛰기 시간';

  @override
  String get enable_auto_skip => '자동으로 건너뛰기';

  @override
  String get aniskip_button_timeout => '버튼 시간 초과';

  @override
  String get skip_opening => '오프닝 건너뛰기';

  @override
  String get skip_ending => '엔딩 건너뛰기';

  @override
  String get skip_recap => '요약 건너뛰기';

  @override
  String get openings_endings => '오프닝과 엔딩';

  @override
  String get enable_auto_skip_info => '끄면 대신 건너뛰기 버튼을 표시합니다.';

  @override
  String get aniskip_info =>
      'AniSkip에는 시청자가 표시한 여러 애니의 시간이 있으며 작품 제목으로 찾습니다. 없으면 시청 중 플레이어 설정에서 정한 작품별 시간을 사용합니다.';

  @override
  String get aniskip_about => '시청자가 표시한 여러 애니의 시간입니다.';

  @override
  String get aniskip_searching => '이 에피소드를 찾는 중…';

  @override
  String get aniskip_no_times => '이 에피소드의 시간이 없습니다';

  @override
  String get aniskip_no_show => '작품을 찾을 수 없습니다';

  @override
  String get aniskip_failed => 'AniSkip에 연결할 수 없습니다';

  @override
  String get aniskip_show => '작품';

  @override
  String get own_skip_times => '이 작품의 시간';

  @override
  String get own_skip_times_info => 'AniSkip에 시간이 없을 때 사용합니다.';

  @override
  String get skip_part_opening => '오프닝';

  @override
  String get skip_part_ending => '엔딩';

  @override
  String get skip_part_recap => '요약';

  @override
  String get skip_starts_at => '시작 위치';

  @override
  String skip_starts_here(String time) {
    return '여기서 시작 ($time)';
  }

  @override
  String get opening_skipped => '오프닝을 건너뛰었습니다';

  @override
  String get ending_skipped => '엔딩을 건너뛰었습니다';

  @override
  String get recap_skipped => '요약을 건너뛰었습니다';

  @override
  String get fullscreen => '전체 화면';

  @override
  String get fullscreen_wayland_info =>
      'Wayland에서는 열 때 적용되지 않습니다: 창을 전체 화면으로 전환하면 앱이 멈출 수 있습니다(Flutter 버그).';

  @override
  String get update_library => '보관함 업데이트';

  @override
  String get update_category => '이 카테고리 업데이트';

  @override
  String updating_library(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · 실패 $failed개',
      zero: '',
    );
    return '업데이트 중 $cur / $max$_temp0';
  }

  @override
  String get library_update_running => '보관함을 이미 업데이트하는 중입니다';

  @override
  String get next_chapter => '다음 화';

  @override
  String get next_5_chapters => '다음 5화';

  @override
  String get next_10_chapters => '다음 10화';

  @override
  String get next_25_chapters => '다음 25화';

  @override
  String get all_chapters => '모든 화';

  @override
  String get next_episode => '다음 에피소드';

  @override
  String get next_5_episodes => '다음 5개 에피소드';

  @override
  String get next_10_episodes => '다음 10개 에피소드';

  @override
  String get next_25_episodes => '다음 25개 에피소드';

  @override
  String get all_episodes => '모든 에피소드';

  @override
  String get cover_saved => '표지 저장됨';

  @override
  String get cover_save_failed => '표지를 저장하지 못했습니다';

  @override
  String get cover_share_failed => '표지를 공유할 수 없습니다';

  @override
  String get set_as_cover => '표지로 설정';

  @override
  String get use_this_as_cover_art => '이 이미지를 표지로 사용하시겠습니까?';

  @override
  String get save => '저장';

  @override
  String get picture_saved => '사진 저장됨';

  @override
  String get picture_saved_to_photos => '사진 앱에 저장했습니다';

  @override
  String get cover_updated => '표지 업데이트됨';

  @override
  String get cover_removed => '표지를 삭제했습니다';

  @override
  String cover_too_large(String size) {
    return '표지 이미지가 5MB(${size}MB)를 넘어 건너뛰었습니다.';
  }

  @override
  String get tv_all => '전체';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” 숨김 · “전체”에서 확인을 길게 누르면 다시 표시됩니다';
  }

  @override
  String get tv_no_hidden_categories => '숨긴 카테고리가 없습니다';

  @override
  String get include_subtitles => '자막 포함';

  @override
  String get blend_mode_default => '기본';

  @override
  String get blend_mode_multiply => '곱하기 (Multiply)';

  @override
  String get blend_mode_screen => '화면 (Screen)';

  @override
  String get blend_mode_overlay => '오버레이 (Overlay)';

  @override
  String get blend_mode_colorDodge => '색상 다지 (ColorDodge)';

  @override
  String get blend_mode_lighten => '밝게 (Lighten)';

  @override
  String get blend_mode_colorBurn => '색상 번 (ColorBurn)';

  @override
  String get blend_mode_darken => '어둡게 (Darken)';

  @override
  String get blend_mode_difference => '차이 (Difference)';

  @override
  String get blend_mode_saturation => '채도 (Saturation)';

  @override
  String get blend_mode_softLight => '소프트 라이트 (SoftLight)';

  @override
  String get blend_mode_plus => '더하기 (Plus)';

  @override
  String get blend_mode_exclusion => '제외 (Exclusion)';

  @override
  String get custom_color_filter => '사용자 정의 색상 필터';

  @override
  String get color_filter_blend_mode => '색상 필터 혼합 모드';

  @override
  String get enable_all => '모두 활성화';

  @override
  String get disable_all => '모두 비활성화';

  @override
  String get font => '글꼴';

  @override
  String font_download_failed(String name) {
    return '$name 글꼴을 다운로드할 수 없습니다';
  }

  @override
  String get color => '색상';

  @override
  String get font_size => '글꼴 크기';

  @override
  String get text => '텍스트';

  @override
  String get border => '테두리';

  @override
  String get background => '배경';

  @override
  String get no_subtite_warning_message => '이 비디오에는 자막 트랙이 없으므로 효과가 없습니다.';

  @override
  String get grid_size => '그리드 크기';

  @override
  String n_per_row(Object n) {
    return '가로 $n개';
  }

  @override
  String get horizontal_continious => '수평 연속';

  @override
  String get edit_code => '코드 편집';

  @override
  String get subtitles_on_by_default => '자막 켜기';

  @override
  String get subtitles_on_by_default_info =>
      '끄면 트랙을 선택할 때까지 자막 없이 에피소드가 시작됩니다.';

  @override
  String get use_libass => '스타일 자막(ASS)';

  @override
  String get use_libass_info =>
      '자막이 지닌 글꼴, 색상, 위치 그대로 표시합니다. 끄면 모두 내 스타일의 일반 글자로 표시합니다.';

  @override
  String get override_ass_subtitles => '내 자막 스타일 사용';

  @override
  String get override_ass_subtitles_info =>
      '크기와 색상을 ASS를 포함한 모든 자막에 적용합니다. 끄면 자막에 기본 스타일이 사용됩니다';

  @override
  String get torrent_stream => '토렌트 스트림';

  @override
  String get add_torrent => '토렌트 추가';

  @override
  String get enter_torrent_hint_text => '마그넷 또는 토렌트 파일 URL 입력';

  @override
  String get torrent_url => '토렌트 URL';

  @override
  String get or => '또는';

  @override
  String get advanced => '고급';

  @override
  String get advanced_info => 'mpv 설정';

  @override
  String n_hour_ago(Object hour) {
    return '$hour시간 전';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours시간 전';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute분 전';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes분 전';
  }

  @override
  String n_day_ago(Object day) {
    return '$day일 전';
  }

  @override
  String get now => '방금 전';

  @override
  String library_last_updated(Object lastUpdated) {
    return '보관함 최근 업데이트: $lastUpdated';
  }

  @override
  String get data_and_storage => '데이터 및 저장소';

  @override
  String get download_location_info => '챕터 다운로드에 사용됨';

  @override
  String get storage => '저장소';

  @override
  String get clear_chapter_and_episode_cache => '캐시 지우기';

  @override
  String get cache_cleared => '캐시 지워짐';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      '앱 시작 시 화/에피소드 캐시 지우기';

  @override
  String get app_settings => '앱 설정';

  @override
  String get sources_settings => '소스 설정';

  @override
  String get include_sensitive_settings => '민감한 설정 포함 (예: 트래커 로그인 토큰)';

  @override
  String get backup_tokens_unencrypted_note =>
      '트래커 로그인 정보가 이 백업에 일반 텍스트로 저장됩니다. 보호하려면 \'백업 암호화\'를 켜세요.';

  @override
  String get create => '만들기';

  @override
  String get downloads_are_limited_to_wifi => '다운로드가 Wi-Fi 환경으로 제한되어 있습니다';

  @override
  String get recommendations => '추천';

  @override
  String get manga_extensions_repo => '만화 확장 프로그램 저장소';

  @override
  String get anime_extensions_repo => '애니 확장 프로그램 저장소';

  @override
  String get novel_extensions_repo => '소설 확장 프로그램 저장소';

  @override
  String get android_proxy_server => 'Android 프록시 서버 (M-Extension-Server)';

  @override
  String get get_sync_server => '여기에서 동기화 서버 받기';

  @override
  String get undefined => '정의되지 않음';

  @override
  String get empty_extensions_repo => '아직 저장소가 없습니다';

  @override
  String get add_extensions_repo => '저장소 URL 추가';

  @override
  String get remove_extensions_repo => '저장소 URL 삭제';

  @override
  String get manage_manga_repo_urls => '만화 저장소 URL 관리';

  @override
  String get manage_anime_repo_urls => '애니 저장소 URL 관리';

  @override
  String get manage_novel_repo_urls => '소설 저장소 URL 관리';

  @override
  String get url_cannot_be_empty => 'URL은 비워둘 수 없습니다.';

  @override
  String get repo_url => '저장소 URL';

  @override
  String get invalid_url_format => '잘못된 URL 형식';

  @override
  String get repo_url_hint => '저장소 색인 또는 해당 사이트 주소';

  @override
  String get invalid_repo_source => '잘못된 소스입니다. 삭제하세요';

  @override
  String get clear_all_sources => '모든 소스 지우기';

  @override
  String get clear_all_sources_msg => '설치된 확장 프로그램을 포함해 모든 소스를 삭제합니다.';

  @override
  String get clear_all_sources_confirm =>
      '설치된 확장 프로그램과 코드 편집기에서 직접 작성한 확장 프로그램을 포함해 모든 소스가 삭제됩니다. 되돌릴 수 없습니다. 계속하시겠습니까?';

  @override
  String get sources_cleared => '소스가 모두 지워졌습니다!';

  @override
  String get repo_added => '소스 저장소가 추가되었습니다!';

  @override
  String get repo_already_exists => '저장소가 이미 존재합니다!';

  @override
  String get add_repo => '저장소를 추가하시겠습니까?';

  @override
  String get add_repo_sources_to_add => '추가될 확장 프로그램 목록:';

  @override
  String get add_repo_warning =>
      '이 저장소의 확장 프로그램은 앱 안에서 실행됩니다. 신뢰하는 저장소만 추가하세요.';

  @override
  String get genre_search_library => '보관함에서 장르 검색';

  @override
  String get genre_search_source => '소스에서 찾기';

  @override
  String get source_not_added => '소스가 설치되지 않았습니다!';

  @override
  String get chapter_has_no_text => '이 챕터에 텍스트가 없습니다.';

  @override
  String get load_own_subtitles => '내 자막 불러오기...';

  @override
  String get search_subtitles => '온라인에서 자막 검색...';

  @override
  String extension_notes(Object notes) {
    return '참고사항: $notes';
  }

  @override
  String get unsupported_repo => '이 저장소는 지원되는 확장 프로그램 인덱스가 아닙니다.';

  @override
  String get adding_repo => '저장소를 추가하는 중...';

  @override
  String get repo_unreachable => '저장소에 연결할 수 없습니다. 연결을 확인하세요.';

  @override
  String get end_of_chapter => '이번 화 끝';

  @override
  String get chapter_completed => '화 완료됨';

  @override
  String get continue_to_next_chapter => '계속 넘기면 다음 화를 읽을 수 있습니다';

  @override
  String get no_next_chapter => '다음 화 없음';

  @override
  String get nothing_to_resume => '아직 이어볼 항목이 없습니다';

  @override
  String get you_have_finished_reading => '다 읽었습니다';

  @override
  String get return_to_the_list_of_chapters => '회차 목록으로 돌아가기';

  @override
  String get hwdec => '하드웨어 디코더';

  @override
  String get enable_hardware_accel => '하드웨어 가속';

  @override
  String get enable_hardware_accel_info => '영상이 끊기거나 깨지거나 앱이 종료되면 바꿔 보세요';

  @override
  String get track_library_navigate => '기존 로컬 항목으로 이동';

  @override
  String get track_library_add => '로컬 보관함에 추가';

  @override
  String get track_library_add_confirm => '트래킹 중인 항목을 로컬 보관함에 추가합니다.';

  @override
  String get track_library_not_logged => '이 기능을 사용하려면 해당 트래커에 로그인하세요!';

  @override
  String get tracker_not_signed_in => '로그인하지 않았습니다. 설정 > 트래킹에서 로그인하세요.';

  @override
  String get tracker_tab_series_movies => '시리즈와 영화';

  @override
  String get track_library_switch => '다른 트래커로 전환';

  @override
  String get go_back => '뒤로 가기';

  @override
  String get enable_discord_rpc => 'Discord RPC 활성화';

  @override
  String get hide_discord_rpc_incognito => '시크릿 모드 중 Discord RPC 숨기기';

  @override
  String get rpc_show_reading_watching_progress =>
      'Discord에 현재 진행 중인 화/에피소드 표시 (재시작 필요)';

  @override
  String get rpc_show_title => 'Discord에 현재 제목 표시';

  @override
  String get rpc_show_cover_image => 'Discord에 현재 표지 이미지 표시';

  @override
  String get enable_mpv => 'mpv 셰이더 / 스크립트 활성화';

  @override
  String get custom_buttons_need_mpv =>
      '이 설정이 켜져 있어야 사용자 정의 버튼이 동작합니다. 눌러서 고급 설정을 엽니다.';

  @override
  String get mpv_info => 'mpv/scripts/ 아래의 .js 스크립트를 지원합니다.';

  @override
  String get mpv_redownload => 'mpv 설정 파일 다시 다운로드';

  @override
  String get mpv_redownload_info => '이전 설정 파일을 새 파일로 교체합니다';

  @override
  String get mpv_download => 'MPV 설정 파일이 필요합니다!\n지금 다운로드하시겠습니까?';

  @override
  String get mpv_reset_message =>
      'mpv.conf, input.conf, 셰이더, 스크립트를 앱에 포함된 파일로 교체합니다. 직접 수정한 내용은 사라집니다.';

  @override
  String get mpv_config_ready => 'MPV 설정 파일이 준비되었습니다';

  @override
  String get mpv_config_folder_failed => 'mpv 폴더를 열 수 없습니다. 앱의 저장소 권한을 확인하세요.';

  @override
  String get custom_buttons => '사용자 정의 버튼';

  @override
  String get custom_buttons_info => '사용자 정의 버튼으로 Lua 코드 실행. 신뢰하는 코드만 추가하세요';

  @override
  String get custom_buttons_edit => '사용자 정의 버튼 편집';

  @override
  String get custom_buttons_add => '사용자 정의 버튼 추가';

  @override
  String get custom_buttons_added => '사용자 정의 버튼이 추가되었습니다!';

  @override
  String get custom_buttons_delete => '사용자 정의 버튼 삭제';

  @override
  String get custom_buttons_text => '버튼 텍스트';

  @override
  String get custom_buttons_text_req => '버튼 텍스트가 필요합니다';

  @override
  String get custom_buttons_js_code => 'Lua 코드';

  @override
  String get custom_buttons_js_code_req => 'Lua 코드가 필요합니다';

  @override
  String get custom_buttons_js_code_long => 'Lua 코드 (길게 누를 때)';

  @override
  String get custom_buttons_startup => 'Lua 코드 (시작 시)';

  @override
  String get custom_buttons_add_warning =>
      '이 버튼은 아래 Lua 코드를 동영상 플레이어에서 실행하며, 이 코드는 파일에 접근하고 프로그램을 실행할 수 있습니다. 링크의 출처를 신뢰할 때만 추가하세요.';

  @override
  String get decoder => '디코더';

  @override
  String get decoder_info => '하드웨어 디코딩, 픽셀 포맷, 디밴딩';

  @override
  String get enable_gpu_next => 'gpu-next 활성화 (Android 전용)';

  @override
  String get enable_gpu_next_info => '새로운 비디오 렌더링 백엔드';

  @override
  String get debanding => '디밴딩 (Debanding)';

  @override
  String get debanding_none => '없음';

  @override
  String get use_yuv420p => 'YUV420P 픽셀 포맷 사용';

  @override
  String get use_yuv420p_info =>
      '일부 비디오 코덱의 검은 화면을 수정할 수 있으며, 화질을 희생하여 성능을 향상시킬 수도 있습니다.';

  @override
  String get audio_preferred_languages => '선호하는 언어';

  @override
  String get audio_preferred_languages_info =>
      '여러 오디오 스트림이 있는 비디오에서 기본으로 선택할 오디오 언어입니다. 2/3글자 언어 코드(예: en, ko, ja)를 지원하며 쉼표로 구분하여 여러 개를 입력할 수 있습니다.';

  @override
  String get enable_audio_pitch_correction => '오디오 피치 보정 활성화';

  @override
  String get enable_audio_pitch_correction_info =>
      '빠른 속도에서 오디오가 고음이 되거나 느린 속도에서 저음이 되는 것을 방지합니다.';

  @override
  String get audio_channels => '오디오 채널';

  @override
  String get audio_channels_auto => '자동';

  @override
  String get audio_channels_auto_safe => '자동(안전)';

  @override
  String get audio_channels_mono => '모노';

  @override
  String get audio_channels_stereo => '스테레오';

  @override
  String get audio_channels_reverse_stereo => '스테레오 반전';

  @override
  String get volume_boost_cap => '볼륨 부스트 제한';

  @override
  String get internal_player => '내장 플레이어';

  @override
  String get internal_player_info => '진행률, 컨트롤, 화면 방향';

  @override
  String get subtitle_delay_text => '자막 지연 시간';

  @override
  String get subtitle_delay => '지연 (ms)';

  @override
  String get audio_delay => '오디오 지연 (ms)';

  @override
  String get audio_delay_subtitle =>
      '소리를 화면보다 늦게(양수) 또는 빠르게(음수) 재생합니다. 다음 에피소드에도 유지됩니다.';

  @override
  String get subtitle_speed => '속도';

  @override
  String get tracks => '트랙';

  @override
  String get playback_speed => '재생 속도';

  @override
  String get shaders => '셰이더';

  @override
  String get stats_toggle => '통계 표시 전환';

  @override
  String stats_page(int page) {
    return '통계 $page페이지';
  }

  @override
  String get clear_shaders => '셰이더 해제';

  @override
  String get video_fit => '맞춤';

  @override
  String get calendar => '캘린더';

  @override
  String get calendar_no_data => '아직 데이터가 없습니다.';

  @override
  String get calendar_info =>
      '캘린더는 이전 업로드 기록을 기반으로 다음 화 업로드를 예측할 뿐입니다. 일부 데이터는 100% 정확하지 않을 수 있습니다!';

  @override
  String in_n_day(Object days) {
    return '$days일 후';
  }

  @override
  String in_n_days(Object days) {
    return '$days일 후';
  }

  @override
  String get clear_library => '보관함 비우기';

  @override
  String get clear_library_desc => '모든 만화, 애니 또는 소설 항목 삭제 선택';

  @override
  String get watch_order => '시청 순서';

  @override
  String get watch_order_role_current => '현재';

  @override
  String get watch_order_role_previous => '이전';

  @override
  String get watch_order_role_next => '다음';

  @override
  String get watch_order_source_release_order => '공개 순서';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$author의 $name';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Trakt 공식 컬렉션: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt 컬렉션: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return '$title의 시즌';
  }

  @override
  String get watch_order_select_source => '순서 출처';

  @override
  String watch_order_season(int number) {
    return '시즌 $number';
  }

  @override
  String watch_order_episode(int number) {
    return '$number화';
  }

  @override
  String get sequels => '후속작';

  @override
  String recommendation_rating_accessibility(String rating) {
    return '평점 $rating';
  }

  @override
  String get local_folder_structure => '로컬 폴더 구조';

  @override
  String get local_folder => '로컬 폴더';

  @override
  String get add_local_folder => '로컬 폴더 추가';

  @override
  String get rescan_local_folder => '지금 모든 로컬 폴더 다시 스캔';

  @override
  String get clear_local_library => '로컬 보관함 비우기';

  @override
  String get clear_local_library_desc => '보관함에서 로컬 폴더 및 압축 파일 항목을 제거합니다.';

  @override
  String get clear_local_library_msg =>
      '보관함에서 로컬 폴더 및 압축 파일 항목이 제거됩니다. 폴더의 책은 읽기 진행 상황이 유지되며 다음 스캔에서 다시 추가되지 않습니다. 디스크에 있는 파일은 삭제되지 않습니다.';

  @override
  String get custom => '사용자 정의';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ 생성 실패: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return '표지 이미지 읽기 오류: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return '메타데이터 읽기 오류: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return '화 표지 이미지 읽기 오류: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return '압축 파일 표지 이미지 읽기 오류: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return '로컬 보관함 가져오기 오류: $error';
  }

  @override
  String get export_metadata => '메타데이터 내보내기';

  @override
  String get exported => '내보냄';

  @override
  String failed_to_export_metadata(Object error) {
    return '메타데이터 내보내기 실패: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Cloudflare 확인 웹뷰 서버를 시작할 수 없습니다.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare 확인이 필요합니다. 설정 > 일반에서 우회 URL을 추가하세요.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare 확인이 필요합니다 (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker 토큰이 만료되었습니다';
  }

  @override
  String get video_list_empty => '비디오 목록이 비어 있습니다';

  @override
  String could_not_launch_url(Object url) {
    return '$url을(를) 실행할 수 없습니다';
  }

  @override
  String get text_align => '텍스트 정렬';

  @override
  String get text_align_left => '왼쪽 정렬';

  @override
  String get text_align_center => '가운데 정렬';

  @override
  String get text_align_right => '오른쪽 정렬';

  @override
  String get text_align_justify => '양쪽 정렬';

  @override
  String get line_height => '줄 높이';

  @override
  String get show_scroll_percentage => '스크롤 비율 표시';

  @override
  String get remove_extra_paragraph_spacing => '단락 사이 추가 공백 제거';

  @override
  String select_label_color(Object label) {
    return '$label 색상 선택';
  }

  @override
  String get default_user_agent => '기본 User-Agent';

  @override
  String get forceLandscapeMode => '가로 모드 강제';

  @override
  String get forceLandscapeModeSubtitle => '플레이어에서 가로 방향을 강제합니다.';

  @override
  String get remember_player_volume => '음량 기억';

  @override
  String get picture_in_picture => '화면 속 화면';

  @override
  String get pip_on_leave => '앱을 나갈 때 화면 속 화면';

  @override
  String get pip_on_leave_info =>
      '홈 화면으로 가면 동영상이 작은 창에서 계속 재생됩니다. 끄면 돌아올 때까지 일시 정지됩니다.';

  @override
  String get keep_audio_in_background => '백그라운드에서 소리 계속 재생';

  @override
  String get keep_audio_in_background_info =>
      '휴대폰을 잠그거나 화면 속 화면 없이 앱을 나가도 소리가 계속 재생되고 잠금 화면에서 조작할 수 있습니다. 끄면 돌아올 때까지 일시 정지됩니다.';

  @override
  String get remember_player_volume_subtitle =>
      '각 에피소드를 이전 에피소드가 끝났을 때의 음량으로 시작합니다.';

  @override
  String get remember_player_brightness => '밝기 기억';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS 제공자';

  @override
  String get tracked => '트래킹됨';

  @override
  String get auth_unlock_msg => 'Mangayomi 잠금을 해제하려면 인증하세요';

  @override
  String get app_locked => 'Mangayomi가 잠겨있습니다';

  @override
  String get authenticating => '인증 중...';

  @override
  String get lock => '잠금';

  @override
  String get unlock => '잠금 해제';

  @override
  String get security => '보안';

  @override
  String get auth_to_change_security_setting => '보안 설정을 변경하려면 인증하세요';

  @override
  String get auth_locked_out => '시도 횟수가 너무 많습니다. 잠시 기다리거나 먼저 기기 암호로 잠금을 해제하세요.';

  @override
  String get auth_failed => '본인 확인에 실패했습니다. 다시 시도하세요.';

  @override
  String get app_lock => '앱 잠금';

  @override
  String get app_lock_delay => '잠금 시점';

  @override
  String get app_lock_delay_immediately => '앱을 나갈 때';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n분 동안 자리 비움';
  }

  @override
  String get app_lock_delay_launch_only => '앱을 시작할 때만';

  @override
  String get secure_screen => '보안 화면';

  @override
  String get secure_screen_subtitle =>
      '앱 전환 화면에서 앱을 숨기고, Android에서는 스크린샷과 화면 녹화도 막습니다.';

  @override
  String get secure_screen_never => '사용 안 함';

  @override
  String get secure_screen_incognito => '시크릿 모드에서';

  @override
  String get secure_screen_always => '항상';

  @override
  String get background_work => '백그라운드 작업';

  @override
  String get background_work_in_progress => '작업 중…';

  @override
  String get background_downloading => '다운로드 중';

  @override
  String get background_updating_library => '보관함 업데이트 중';

  @override
  String get background_restoring => '백업 복원 중';

  @override
  String get background_syncing => '동기화 중';

  @override
  String get background_cancel_downloads => '다운로드 취소';

  @override
  String get background_stop_update => '업데이트 중지';

  @override
  String get hide_notification_content => '알림 내용 숨기기';

  @override
  String get hide_notification_content_subtitle =>
      '알림에 작품이나 화 이름 없이 앱이 하는 작업만 표시합니다.';

  @override
  String get require_biometric_or_device_credential =>
      '앱을 열 때 생체 인식 또는 기기 자격 증명 요구';

  @override
  String get biometric_or_device_credential_not_available =>
      '이 기기에서는 생체 인증을 사용할 수 없습니다';

  @override
  String get app_lock_description =>
      '앱을 열 때 잠금 해제를 요구하고, 앱으로 돌아올 때는 설정한 지연 시간이 지난 경우에 요구합니다.';

  @override
  String get keep_screen_on => '화면 켜짐 유지';

  @override
  String get webtoon_side_padding => '웹툰 측면 여백';

  @override
  String get show_page_gaps => '페이지 간격 표시';

  @override
  String get invert_colors => '색상 반전';

  @override
  String get grayscale => '흑백';

  @override
  String get brightness => '밝기';

  @override
  String get video_filters => '비디오 필터';

  @override
  String get video_filter_contrast => '대비';

  @override
  String get video_filter_saturation => '채도';

  @override
  String get video_filter_gamma => '감마';

  @override
  String get video_filter_hue => '색조';

  @override
  String get volume => '볼륨';

  @override
  String get contrast => '대비';

  @override
  String get saturation => '채도';

  @override
  String get navigation_layout => '탐색 레이아웃';

  @override
  String get nav_layout_default => '기본';

  @override
  String get nav_layout_l_shaped => 'L자형';

  @override
  String get nav_layout_kindle => '킨들 스타일';

  @override
  String get nav_layout_edge => '가장자리';

  @override
  String get nav_layout_right_and_left => '오른쪽 및 왼쪽';

  @override
  String get nav_layout_disabled => '비활성화됨';

  @override
  String get color_enhancements => '색상 향상';

  @override
  String get total => '총합';

  @override
  String get mean_per_title => '작품당 평균';

  @override
  String get completion_rate => '완료율';

  @override
  String get watching_time => '시청 시간';

  @override
  String get reading_time => '읽은 시간';

  @override
  String duration_days(int count) {
    return '$count일';
  }

  @override
  String duration_hours(int count) {
    return '$count시간';
  }

  @override
  String duration_minutes(int count) {
    return '$count분';
  }

  @override
  String get read_percentage => '읽은 비율';

  @override
  String get entries => '항목';

  @override
  String get android_proxy_server_mihon => 'Android 프록시 서버 (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Mihon 확장 프로그램을 사용하는 데 필요한 프록시 서버를 다운로드하고 설정합니다.';

  @override
  String get mihon_proxy_server => 'Mihon 프록시 서버';

  @override
  String get extension_server_intro_with_jre =>
      'Mihon 확장 프로그램을 사용하기 전에 프록시 서버 번들을 다운로드하세요. 번들에는 JRE 및 확장 프로그램 서버 JAR이 포함되어 있습니다.';

  @override
  String get checking_files => '파일 확인 중';

  @override
  String get files_installed => '파일 설치됨';

  @override
  String get files_missing => '파일 누락됨';

  @override
  String get update_files => '파일 업데이트';

  @override
  String get up_to_date => '최신 상태';

  @override
  String get detect_files_in_selected_folder => '선택한 폴더에서 파일 감지';

  @override
  String get preparing_download => '다운로드 준비 중...';

  @override
  String get install_location => '설치 위치';

  @override
  String get jre_executable => 'JRE 실행 파일';

  @override
  String get extension_server_jar => '확장 프로그램 서버 JAR';

  @override
  String get installed_version => '설치된 버전';

  @override
  String get latest_version => '최신 버전';

  @override
  String get set_proxy_address => '프록시 주소 설정';

  @override
  String get no_newer_proxy_server_release_available =>
      '사용 가능한 새로운 프록시 서버 릴리스가 없습니다.';

  @override
  String get could_not_check_proxy_server_updates => '프록시 서버 업데이트를 확인할 수 없습니다.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      '이 플랫폼에서 사용할 수 있는 확장 프로그램 서버 번들이 없습니다.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      '다운로드한 번들에 예상된 파일이 없습니다.';

  @override
  String get extension_server_files_ready => '확장 프로그램 서버 파일이 준비되었습니다.';

  @override
  String get select_extension_server_folder => '확장 프로그램 서버 폴더 선택';

  @override
  String get selected_folder_does_not_exist => '선택한 폴더가 존재하지 않습니다.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      '선택한 폴더에서 확장 프로그램 서버 파일을 찾을 수 없습니다.';

  @override
  String get extension_server_files_linked => '확장 프로그램 서버 파일이 연결되었습니다.';

  @override
  String get extension_server_action_failed =>
      '실패했습니다. 연결 상태와 폴더 쓰기 권한을 확인한 뒤 다시 시도하세요.';

  @override
  String get proxy_server_ip_hint =>
      '서버 IP (예: 10.0.0.5 또는 https://example.com)';

  @override
  String get not_configured => '구성되지 않음';

  @override
  String get start_server_on_launch => '시작 시 서버 시작';

  @override
  String get runtime_status => '실행 상태';

  @override
  String get running => '실행 중';

  @override
  String get stopped => '중지됨';

  @override
  String get start => '시작';

  @override
  String get stop => '중지';

  @override
  String get webview => '웹뷰';

  @override
  String get tts => '텍스트 음성 변환 (TTS)';

  @override
  String get tts_speed => '속도';

  @override
  String get tts_pitch => '피치';

  @override
  String get tts_read_on => '다음 화로 이어서 읽기';

  @override
  String get tts_language => '언어';

  @override
  String get tts_stop => '정지';

  @override
  String get tts_play => '재생';

  @override
  String get tts_pause => '일시 정지';

  @override
  String get tts_previous => '이전 문장';

  @override
  String get tts_next => '다음 문장';

  @override
  String tts_error(String message) {
    return '읽어 주기에 실패했습니다: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return '단락 $current / $total';
  }

  @override
  String get tts_default => '기본';

  @override
  String get tts_azure => 'Azure 음성';

  @override
  String get tts_azure_about =>
      'Ava, Andrew, 晓晓, 云希 같은 자연스러운 음성. 직접 만든 무료 키로 사용합니다';

  @override
  String get tts_azure_key => 'Speech 키';

  @override
  String get tts_azure_region => '지역';

  @override
  String get tts_azure_check => '확인';

  @override
  String tts_azure_ok(int count) {
    return '키가 정상입니다. 사용할 수 있는 음성은 $count개입니다.';
  }

  @override
  String tts_azure_usage(String used) {
    return '이번 달: 무료 500,000자 중 $used자';
  }

  @override
  String get tts_azure_help =>
      'Azure 포털에서 Speech 리소스를 만드세요. 무료 F0 요금제는 월 500,000자까지입니다.';

  @override
  String tts_azure_fallback(String message) {
    return 'Azure 음성을 사용할 수 없어 시스템 음성으로 계속 읽습니다: $message';
  }

  @override
  String image_not_loaded(String name) {
    return '이미지를 불러오지 못했습니다: $name';
  }

  @override
  String get webtoon_disable_zoom_out => '웹툰 축소 비활성화';

  @override
  String get webtoon_double_tap_zoom_enabled => '웹툰 더블 탭 확대';

  @override
  String get navigate_to_pan => '패닝하여 이동';

  @override
  String get navigate_to_pan_subtitle => '페이지를 넘기기 전에 확대된 이미지를 이동합니다';

  @override
  String get split_wide_pages => '넓은 페이지 분할';

  @override
  String get split_tall_images => '긴 이미지 나누기';

  @override
  String get split_tall_images_subtitle =>
      '웹툰: 매우 긴 이미지를 조각으로 나누어 한 번에 하나씩 디코딩해 메모리를 적게 사용합니다. \'테두리 자르기\'를 사용할 때는 적용되지 않습니다.';

  @override
  String get dual_page_invert => '잘린 페이지 반전';

  @override
  String get dual_page_rotate_to_fit => '크기에 맞게 회전';

  @override
  String get dual_page_rotate_to_fit_invert => '회전 방향 반전';

  @override
  String get double_page_single_first_page => '첫 페이지는 한 장으로';

  @override
  String get double_page_single_first_page_subtitle =>
      '두 페이지 모드에서 첫 번째 페이지만 단일 페이지로 표시합니다';

  @override
  String get double_page_auto => '자동 두 쪽 보기';

  @override
  String get double_page_auto_subtitle => '가로 모드에서 자동으로 두 쪽 보기 모드로 전환';

  @override
  String get landscape_zoom => '자동 가로 확대';

  @override
  String get zoom_start_position => '확대 시작 위치';

  @override
  String get zoom_start_left => '왼쪽';

  @override
  String get zoom_start_right => '오른쪽';

  @override
  String get zoom_start_center => '가운데';

  @override
  String get tapping_inversion => '탭 반전';

  @override
  String get tapping_inversion_none => '없음';

  @override
  String get tapping_inversion_horizontal => '수평';

  @override
  String get tapping_inversion_vertical => '수직';

  @override
  String get tapping_inversion_both => '모두';

  @override
  String get flash_on_page_change => '페이지 변경 시 플래시';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED 번인 방지 도우미';

  @override
  String get flash_color => '플래시 색상';

  @override
  String get flash_color_black => '검은색';

  @override
  String get flash_color_white => '흰색';

  @override
  String get flash_color_white_black => '흰색 & 검은색';

  @override
  String flash_interval(String n) {
    return '플래시 간격: $n 페이지';
  }

  @override
  String flash_duration(String n) {
    return '플래시 지속 시간: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start => '시작 시 내비게이션 오버레이 표시';

  @override
  String get reader_hide_threshold => '리더 숨김 임계값';

  @override
  String get reader_hide_threshold_highest => '최고 (5 px)';

  @override
  String get reader_hide_threshold_high => '높음 (13 px)';

  @override
  String get reader_hide_threshold_low => '낮음 (31 px)';

  @override
  String get reader_hide_threshold_lowest => '최저 (47 px)';

  @override
  String get error_no_pages_available => '오류: 사용 가능한 페이지가 없습니다';

  @override
  String get app_ui_scale => '인터페이스 비율';

  @override
  String get app_ui_scale_subtitle => '화면 및 시청 거리에 맞게 인터페이스를 크거나 작게 조정합니다.';

  @override
  String get allow_concurrent_downloads => '동시 다운로드 허용';

  @override
  String get allow_concurrent_downloads_subtitle =>
      '여러 소스에서 동시에 다운로드합니다. 소스마다 한 번에 한 화씩 받습니다.';

  @override
  String get download_delay => '다운로드 지연';

  @override
  String get download_delay_subtitle =>
      '꺼짐. 소스에 부담을 덜 주기 위해 다운로드 사이에 무작위 대기 시간을 추가합니다.';

  @override
  String get save_search => '검색 저장';

  @override
  String get saved_searches => '저장된 검색';

  @override
  String get enter_search_to_save_first => '먼저 저장할 검색어를 입력하세요';

  @override
  String get no_saved_searches =>
      '이 소스에 아직 저장된 검색이 없습니다.\n검색을 실행한 다음 \"검색 저장\"을 선택하세요.';

  @override
  String get source => '소스';

  @override
  String get something_went_wrong => '문제가 발생했습니다';

  @override
  String get startup_failed => 'Mangayomi를 시작할 수 없습니다';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '결과가 없는 소스 $count개',
      one: '결과가 없는 소스 1개',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => '어떻게 가져오시겠습니까?';

  @override
  String get import_mode_message =>
      '이 백업을 현재 보관함에 병합할지, 아니면 전체 보관함을 백업으로 덮어쓸지 선택하세요.';

  @override
  String get import_mode_keep_existing => '병합';

  @override
  String get import_mode_keep_existing_subtitle =>
      '새로운 시리즈를 추가하고 일치하는 시리즈를 업데이트합니다. 현재 보관함의 항목은 제거되지 않으며, 설정과 확장 프로그램은 그대로입니다.';

  @override
  String get import_mode_replace => '덮어쓰기';

  @override
  String get import_mode_replace_subtitle => '현재 보관함을 모두 삭제하고 이 백업으로 덮어씁니다.';

  @override
  String get replace_summary_title => '보관함을 덮어쓸 준비가 되었습니다';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return '이 작업은 현재 보관함(시리즈 $currentCount개)을 완전히 삭제하고 백업에 있는 $backupCount개의 시리즈로 덮어씁니다. 롤백을 통해서만 되돌릴 수 있습니다.';
  }

  @override
  String get replace_summary_confirm => '덮어쓰기';

  @override
  String replace_result_message(Object count) {
    return '백업의 $count개 시리즈로 보관함을 덮어썼습니다.';
  }

  @override
  String get category_conflict_title => '기존 카테고리가 발견되었습니다';

  @override
  String get category_conflict_message =>
      '백업에 보관함에 이미 존재하는 카테고리가 있습니다. 가져온 시리즈를 기존 카테고리에 포함하려면 유지를 선택하고, 시리즈를 카테고리 없이 두려면 삭제를 선택하세요.';

  @override
  String get source_conflict_title => '소스를 찾을 수 없음';

  @override
  String get source_conflict_message =>
      '이 백업의 소스가 설치된 확장 프로그램과 일치하지 않습니다. 원래 이름을 유지하거나(작동하는 소스 없이 가져옴), 이 시리즈가 업데이트될 수 있도록 설치된 확장 프로그램으로 마이그레이션하세요.';

  @override
  String get source_conflict_keep => '원래 이름 유지 (활성 소스 없음)';

  @override
  String get import_summary_title => '가져올 준비가 되었습니다';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '새로운 시리즈 $newSeries개, 업데이트할 기존 시리즈 $updatedSeries개, 새로 추가될 화 $newChapters개입니다. 보관함에 이미 있는 항목은 제거되지 않습니다.';
  }

  @override
  String get import_summary_confirm => '가져오기';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    return '이 백업에는 만화 $manga개, 애니메이션 $anime개, 소설 $novels개가 있습니다.';
  }

  @override
  String restore_preview_local_books(num count) {
    return '로컬 책 $count권.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    return '로컬 책 $count권. 이 기기에 설정되지 않은 폴더: $folders.';
  }

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '새로운 시리즈 $newSeries개 가져옴, 기존 시리즈 $updatedSeries개 업데이트됨, 화 $newChapters개 추가됨.';
  }

  @override
  String get roll_back => '롤백';

  @override
  String get roll_back_confirm_message =>
      '이 변경 직전에 생성된 스냅샷으로 보관함을 복원하여 방금 수행한 모든 작업을 취소합니다.';

  @override
  String get restore_without_safety_copy_title => '안전 사본 없음';

  @override
  String restore_without_safety_copy_message(String reason) {
    return '현재 라이브러리를 저장하지 못해($reason) 이 복원은 되돌릴 수 없습니다. 그래도 복원하시겠습니까?';
  }

  @override
  String get restore_without_safety_copy_confirm => '그래도 복원';

  @override
  String get roll_back_done => '변경 전 스냅샷으로 롤백되었습니다.';

  @override
  String get roll_back_undo_description => '롤백 전';

  @override
  String get restoring_backup => '보관함 복원 중…';

  @override
  String get roll_back_last_change => '마지막 변경 사항 롤백';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return '$date의 스냅샷 — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '롤백 가능한 최근 변경 사항 $count개';
  }

  @override
  String get delete_source_title => '소스 및 해당 만화 삭제';

  @override
  String get delete_source_subtitle =>
      '소스를 선택하고 보관함에 있는 모든 만화를 챕터, 다운로드, 기록, 트래킹과 함께 제거합니다.';

  @override
  String get delete_source_pick_title => '삭제할 소스 선택';

  @override
  String get delete_source_empty => '보관함에서 소스를 찾을 수 없습니다.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceName을(를) 삭제하시겠습니까?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return '만화 $mangaCount개, 챕터 $chapterCount개, 기록 $historyCount개, 업데이트 $updateCount개가 영구적으로 삭제됩니다. 트래킹 링크는 유지됩니다. 롤백하지 않는 한 되돌릴 수 없습니다.';
  }

  @override
  String get delete_source_also_remove_extension => '설치된 확장 프로그램도 함께 제거';

  @override
  String get delete_source_keep_history => '읽기 기록 유지';

  @override
  String get delete_source_keep_downloads => '다운로드 기록 유지';

  @override
  String get delete_source_button => '삭제';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$sourceName에서 $mangaCount개의 만화가 삭제되었습니다.';
  }

  @override
  String delete_source_failed(String reason) {
    return '소스를 삭제하지 못했습니다: $reason';
  }

  @override
  String get merge_manga_title => '중복 만화 병합';

  @override
  String get merge_manga_subtitle =>
      '동일한 소스에 동일한 제목의 만화를 찾아 (예: 중복 소스 병합 후) 보관할 항목을 삭제하지 않고 하나로 통합합니다.';

  @override
  String get merge_manga_none_found => '중복된 만화가 발견되지 않았습니다.';

  @override
  String get merge_manga_pick_title => '중복일 가능성이 있는 만화';

  @override
  String get merge_manga_choose_primary_title => '어떤 항목으로 병합하시겠습니까?';

  @override
  String get merge_manga_choose_primary_message =>
      '다른 항목의 챕터, 기록 및 트래킹이 선택한 항목으로 병합됩니다. 삭제되는 항목은 없습니다.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count화',
      one: '1화',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => '병합';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return '$count개의 중복된 만화를 $mangaName(으)로 병합했습니다.';
  }

  @override
  String merge_manga_failed(String reason) {
    return '만화를 병합하지 못했습니다: $reason';
  }

  @override
  String get merge_preview_title => '병합 확인';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '다른 항목에서 $totalChapters개의 챕터가 발견되었습니다. 중복된 $duplicateChapters개는 삭제되며 (읽기 진행 상태가 있는 복사본 유지) 새로운 $keptChapters개의 챕터가 추가됩니다. $duplicateTracks개의 중복된 트래킹 링크도 삭제됩니다.';
  }

  @override
  String get memory_overlay => '메모리 사용량 표시';

  @override
  String get memory_overlay_subtitle =>
      '앱이 점유 중인 메모리를 실시간으로 표시합니다. 추측이 아닌 기기에서 직접 측정하려면 보관함을 스크롤하거나 화를 읽을 때 확인하세요.';

  @override
  String get error_reports => '오류 보고서';

  @override
  String get error_reports_subtitle => '앱에서 발생한 오류 및 보고 방법';

  @override
  String get error_reports_empty =>
      '문제가 발생하지 않았습니다. 앱에서 잡아낸 오류가 여기에 보관되어 보고할 수 있습니다.';

  @override
  String get error_reports_likely_cause => '예상되는 원인';

  @override
  String get error_reports_report => 'GitHub에 보고하기';

  @override
  String get error_reports_banner_action => '확인';

  @override
  String get error_reports_copy => '복사';

  @override
  String get error_reports_copied => '클립보드에 복사되었습니다';

  @override
  String get error_reports_clear => '지우기';

  @override
  String get error_reports_extension_failure =>
      '이 오류는 Mangayomi 앱이 아닌 확장 프로그램에서 발생했습니다. 확장 프로그램은 설치한 저장소의 관리자가 유지보수하므로 해당 저장소에 수정 요청을 해야 합니다. 소스 이름과 열려던 항목에 대한 세부 정보를 제공하면 유용합니다.';

  @override
  String get error_reports_already_reported => '이미 보고됨';

  @override
  String get error_reports_expected_failure =>
      '이 문제는 대개 앱 오류보다는 소스 자체나 네트워크 오류로 인해 발생합니다 (예: 만료된 링크, 서버 다운, 연결 끊김). 다른 곳에서는 잘 작동하는 소스에서 이 오류가 계속 발생할 경우에만 보고하는 것이 좋습니다.';

  @override
  String get share_unavailable_copied =>
      '이 플랫폼에서는 공유 기능을 사용할 수 없어 클립보드에 복사되었습니다.';

  @override
  String get onboarding_title => 'Mangayomi에 오신 것을 환영합니다';

  @override
  String get onboarding_language_title => '언어 선택';

  @override
  String get onboarding_language_body =>
      'Mangayomi가 이 언어로 표시됩니다. 나중에 테마 설정에서 변경할 수 있습니다.';

  @override
  String get onboarding_nav_grouped_body =>
      '라이브러리마다 탭을 따로 두거나, 하나의 라이브러리 탭으로 묶고 업데이트와 기록은 하나의 활동 탭으로 묶을 수 있습니다.';

  @override
  String get onboarding_nav_grouped => '그룹화된 탭';

  @override
  String get onboarding_nav_grouped_inside => '그룹화된 각 탭은 화면 상단에서 전환합니다';

  @override
  String get onboarding_libraries_body =>
      '읽거나 볼 카테고리를 선택하세요. 선택하지 않은 항목은 하단 바에 표시되지 않으며 나중에 설정의 모양 메뉴에서 변경할 수 있습니다.';

  @override
  String get onboarding_nav_title => '보관함 설정';

  @override
  String get onboarding_nav_split => '각각의 탭 사용';

  @override
  String get onboarding_next => '다음';

  @override
  String get onboarding_restore => '백업에서 복원';

  @override
  String get onboarding_or_local => '또는 가지고 있는 파일 사용하기';

  @override
  String get onboarding_local_folder => '폴더 추가';

  @override
  String onboarding_local_existing(num count) {
    return '폴더 $count개가 이미 설정됨';
  }

  @override
  String get onboarding_local_any_type =>
      '만화, 애니, 소설 모두 가능합니다. 각 작품은 폴더 안의 내용을 기반으로 알맞은 보관함에 배정됩니다.';

  @override
  String get onboarding_local_scanning => '폴더 스캔 중';

  @override
  String onboarding_local_found(num count) {
    return '작품 $count개 찾음';
  }

  @override
  String get onboarding_local_remove => '해당 폴더 제거';

  @override
  String get onboarding_local_in_downloads =>
      '이곳은 앱의 다운로드 폴더입니다. 이 폴더를 추가하면 앱이 관리하는 보관함의 두 번째 로컬 사본이 만들어집니다.';

  @override
  String get onboarding_local_empty =>
      '아무것도 찾지 못했습니다. 단일 만화가 아니라 여러 만화 폴더가 들어있는 최상위 폴더를 선택하세요.';

  @override
  String get onboarding_repo_failed => '해당 저장소를 읽을 수 없습니다. 주소와 연결 상태를 확인하세요.';

  @override
  String get onboarding_repo_title => '소스 추가';

  @override
  String get onboarding_body =>
      'Mangayomi에는 기본 소스가 포함되어 있지 않습니다. 저장소를 추가하면 확장 프로그램을 설치하여 탐색할 수 있습니다.';

  @override
  String get onboarding_add => '저장소 추가';

  @override
  String get onboarding_skip => '일단 건너뛰기';

  @override
  String get onboarding_continue => '계속';

  @override
  String get onboarding_later => '나중에 설정의 탐색 메뉴에서 추가할 수 있습니다.';

  @override
  String get onboarding_replay => '환영 화면 다시 보기';

  @override
  String get onboarding_replay_subtitle => '새로 설치할 때 표시되는 첫 실행 화면을 다시 엽니다.';

  @override
  String get missing_source_check_title => '누락된 소스 확인';

  @override
  String get missing_source_check_subtitle =>
      '설치되지 않은 확장 프로그램과 연결된 보관함 항목을 찾습니다. 백업 복원 시 이 기기에 설치되지 않은 소스를 가리키는 항목이 남을 수 있습니다.';

  @override
  String get missing_source_check_none_found => '보관함 항목의 모든 소스가 설치되어 있습니다.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '누락된 소스 $count개',
      one: '누락된 소스 1개',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return '$itemType 소스가 설치되지 않았습니다.';
  }

  @override
  String get global_search_no_sources_hint =>
      '탐색 메뉴에서 저장소를 추가한 후 해당 확장 프로그램을 설치하세요.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
      one: '1개',
    );
    return '해당 소스가 $_temp0 있지만, 고정된 소스만 검색됩니다.';
  }

  @override
  String get global_search_only_pinned_hint =>
      '하나를 고정하거나, 탐색 설정에서 \"고정된 소스만 포함\"을 끄세요.';

  @override
  String get global_search_all_nsfw =>
      '이 유형에 대한 모든 소스가 NSFW로 표시되어 있으며 숨겨져 있습니다.';

  @override
  String get global_search_all_nsfw_hint => '검색하려면 탐색 설정에서 NSFW 소스를 활성화하세요.';

  @override
  String get missing_source_check_result_message =>
      '이 보관함 항목들은 현재 기기에 설치되지 않은 소스를 가리킵니다. 항목을 눌러 설치된 소스로 마이그레이션하거나, 알맞은 확장 프로그램을 설치하거나, \"소스 및 해당 만화 삭제\"를 사용하여 제거하세요.';

  @override
  String get related_titles => '관련 항목';

  @override
  String get related_none => '이 작품과 관련된 항목을 찾을 수 없습니다.';

  @override
  String get relation_adaptation => '미디어 믹스 (Adaptation)';

  @override
  String get relation_sequel => '후속작';

  @override
  String get relation_prequel => '이전작';

  @override
  String get relation_parent => '본편';

  @override
  String get relation_side_story => '외전';

  @override
  String get relation_spin_off => '스핀오프';

  @override
  String get relation_alternative => '대체 버전';

  @override
  String get auto_library_update => '보관함 자동 업데이트';

  @override
  String get auto_library_update_never => '사용 안 함';

  @override
  String get auto_library_update_12_hours => '12시간마다';

  @override
  String get auto_library_update_daily => '매일';

  @override
  String get auto_library_update_2_days => '2일마다';

  @override
  String get auto_library_update_weekly => '매주';

  @override
  String get auto_library_update_wifi_only => 'Wi-Fi에서만';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      '모바일 데이터 사용 중에는 예약된 업데이트를 건너뜁니다.';

  @override
  String get library_update_restrictions => '업데이트 시 건너뛰기';

  @override
  String get library_update_skip_completed => '완결된 작품';

  @override
  String get library_update_skip_unread => '안 읽은 화가 있는 작품';

  @override
  String get library_update_skip_not_started => '시작하지 않은 작품';

  @override
  String get library_update_restrictions_subtitle =>
      '모든 보관함 업데이트에 적용됩니다. 업데이트 건너뛰기로 설정된 카테고리는 전체 보관함을 업데이트할 때도 제외됩니다.';

  @override
  String get library_update_restrictions_none => '없음';

  @override
  String get padding => '여백';

  @override
  String get page_mode => '페이지 모드';

  @override
  String get single_page => '한 쪽 보기';

  @override
  String get double_page => '두 쪽 보기';

  @override
  String get speed => '속도';

  @override
  String get theme_dark => '다크';

  @override
  String get theme_light => '라이트';

  @override
  String get theme_black => '블랙';

  @override
  String get theme_sepia => '세피아';

  @override
  String get decrease => '감소';

  @override
  String get increase => '증가';

  @override
  String get chapter_swipe_actions => '화 스와이프 동작';

  @override
  String get chapter_swipe_start => '오른쪽으로 밀기';

  @override
  String get chapter_swipe_end => '왼쪽으로 밀기';

  @override
  String get chapter_swipe_toggle_bookmark => '북마크 전환';

  @override
  String get chapter_swipe_toggle_read => '읽음 전환';

  @override
  String get chapter_swipe_download => '다운로드';

  @override
  String get chapter_swipe_disabled => '사용 안 함';

  @override
  String get update_errors => '업데이트 오류';

  @override
  String get no_update_errors => '업데이트 오류 없음';

  @override
  String get clear_all => '모두 지우기';

  @override
  String get dismiss => '닫기';

  @override
  String get previous_episode => '이전 에피소드';

  @override
  String get clear_logs => '로그 지우기';

  @override
  String get bold => '굵게';

  @override
  String get italic => '기울임꼴';

  @override
  String get color_yellow => '노랑';

  @override
  String get color_cyan => '청록';

  @override
  String get color_green => '초록';

  @override
  String get color_orange => '주황';

  @override
  String get continue_watching => '이어서 보기';

  @override
  String get search_your_anime => '내 애니메이션 검색';

  @override
  String get category => '카테고리';

  @override
  String get hidden_categories => '숨긴 카테고리';

  @override
  String get new_category => '새 카테고리';

  @override
  String get local => '로컬';

  @override
  String get tv_home_rows => '행';

  @override
  String get genre_rows => '장르별 행';

  @override
  String get share_backup_file => 'Mangayomi 백업 공유';

  @override
  String get close => '닫기';

  @override
  String get migrate_source => '소스 이전';

  @override
  String get cloudflare_bypass_proxy => 'Cloudflare 우회 프록시';

  @override
  String get custom_doh_url => '사용자 지정 DoH URL';

  @override
  String get custom_doh_url_helper => 'https DoH(JSON) 엔드포인트여야 합니다';

  @override
  String get anime_only_tv_layout => '애니메이션 전용 TV 레이아웃';

  @override
  String get anime_only_beta => '애니메이션만 (베타)';

  @override
  String get tv_home_beta => 'TV 홈 (베타)';

  @override
  String get tv_player_beta => 'TV 플레이어 (베타)';

  @override
  String get mark_as_read => '읽음으로 표시';

  @override
  String get mark_as_unread => '읽지 않음으로 표시';

  @override
  String get mark_as_seen => '시청함으로 표시';

  @override
  String get mark_as_unseen => '시청 안 함으로 표시';

  @override
  String get mark_previous_as_seen => '이전 항목을 시청함으로 표시';

  @override
  String get mark_all_as_seen => '모두 시청함으로 표시';

  @override
  String get marked_as_unread => '읽지 않음으로 표시했습니다';

  @override
  String get marked_as_seen => '시청함으로 표시했습니다';

  @override
  String get marked_as_unseen => '시청 안 함으로 표시했습니다';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개를 시청함으로 표시했습니다',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개를 시청 안 함으로 표시했습니다',
    );
    return '$_temp0';
  }

  @override
  String delete_downloads_question(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다운로드 $count개를 삭제하시겠습니까?',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => '북마크';

  @override
  String get remove_bookmark => '북마크 해제';

  @override
  String get previous_chapter => '이전 챕터';

  @override
  String get pin => '고정';

  @override
  String get unpin => '고정 해제';

  @override
  String get go_forward => '앞으로';

  @override
  String get invert_selection => '선택 반전';

  @override
  String get select_between => '사이 선택';

  @override
  String get show_password => '비밀번호 표시';

  @override
  String get hide_password => '비밀번호 숨기기';

  @override
  String get always_on_top => '항상 위에';

  @override
  String get mute => '음소거';

  @override
  String get unmute => '음소거 해제';

  @override
  String get exit_fullscreen => '전체 화면 종료';

  @override
  String get play => '재생';

  @override
  String get pause => '일시정지';

  @override
  String get switch_tracker => '트래커 전환';

  @override
  String get rename => '이름 바꾸기';

  @override
  String get show_category => '카테고리 표시';

  @override
  String get hide_category => '카테고리 숨기기';

  @override
  String get skip_updates => '라이브러리 업데이트 시 건너뛰기';

  @override
  String get show_repository => '저장소 표시';

  @override
  String get hide_repository => '저장소 숨기기';

  @override
  String get set_as_default => '기본값으로 설정';

  @override
  String get change_display_mode => '표시 모드 변경';

  @override
  String get back_to_results => '결과로 돌아가기';

  @override
  String get activity => '활동';

  @override
  String get group_nav_destinations => '내비게이션 묶기';

  @override
  String get group_nav_destinations_subtitle =>
      '만화, 애니메이션, 소설을 전환하는 라이브러리 탭 하나와 업데이트와 기록을 위한 활동 탭 하나';

  @override
  String get continue_reading => '계속';

  @override
  String get show_continue_shelf => '읽고 있는 작품 표시';

  @override
  String get show_active_filters => '활성 필터 표시';

  @override
  String get excluded => '제외됨';

  @override
  String get remove_filter => '필터 제거';

  @override
  String get current_chapter => '현재 챕터';

  @override
  String get current_episode => '현재 에피소드';

  @override
  String get series => '시리즈';

  @override
  String get chapters_read => '읽은 챕터';

  @override
  String get read_or_seen => '읽거나 본 항목';

  @override
  String get time_spent => '보낸 시간';

  @override
  String get search_settings => '설정 검색';

  @override
  String get search_settings_hint => '설정 이름이나 설명에 있는 단어를 입력하세요';

  @override
  String reading_mode_for(String name) {
    return '$name의 읽기 모드';
  }

  @override
  String default_is(String name) {
    return '기본값: $name';
  }

  @override
  String get use_default => '기본값 사용';

  @override
  String get is_the_default => '기본 읽기 모드입니다';

  @override
  String get page_layout => '페이지 레이아웃 및 확대';

  @override
  String get reader_section_mode_summary => '기본 모드, 크기 조정, 배경, 미리 불러오기, 전체 화면';

  @override
  String get reader_section_layout_summary => '넓은 페이지, 두 쪽 보기, 가로 모드 확대';

  @override
  String get reader_section_navigation_summary => '탭 영역, 배치, 메뉴 숨기기, 페이지 깜박임';

  @override
  String get reader_section_swipe_summary => '목록에서 챕터를 밀었을 때의 동작';

  @override
  String get all_reader_settings => '모든 리더 설정';

  @override
  String get undo => '실행 취소';

  @override
  String get removed_from_history => '기록에서 삭제됨';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 챕터 $count개',
      one: '새 챕터 1개',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => '흰색';

  @override
  String get page_color_black => '검정';

  @override
  String get page_color_night => '밤';

  @override
  String get page_color_sepia => '세피아';

  @override
  String get page_color_coffee => '커피';

  @override
  String get page_color_silver => '은색';

  @override
  String get page_color_graphite => '흑연';

  @override
  String get page_color_mist => '안개';

  @override
  String get page_color_paper => '종이';

  @override
  String get page_color_sky => '하늘';

  @override
  String get page_color_mint => '민트';

  @override
  String get page_color_honey => '꿀';

  @override
  String next_episode_in(int seconds) {
    return '$seconds초 후 다음 에피소드';
  }

  @override
  String get stay_on_this_episode => '이 에피소드에 머물기';

  @override
  String get got_it => '확인';

  @override
  String get gesture_brightness => '왼쪽을 위아래로 밀어 밝기 조절';

  @override
  String get gesture_volume => '오른쪽을 위아래로 밀어 음량 조절';

  @override
  String get gesture_double_tap_skip => '한쪽을 두 번 탭해 뒤로 또는 앞으로 건너뛰기';

  @override
  String get gesture_drag_seek => '옆으로 끌어 동영상 위치 이동';

  @override
  String get gesture_long_press_speed => '길게 눌러 빨리 재생';

  @override
  String get tap_to_continue => '아무 곳이나 탭해 계속';

  @override
  String get empty_library_hint => '탐색에서 시리즈를 찾아 라이브러리에 추가하세요.';

  @override
  String get more_filters => '필터 더보기';

  @override
  String get resume_all_downloads => '모든 다운로드 재개';

  @override
  String get download_failed => '실패';

  @override
  String get download_all => '모두 다운로드';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '챕터 $count개 대기 중',
      one: '챕터 1개 대기 중',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return '$count개 선택됨';
  }

  @override
  String get settings_general_summary => '라이브러리 업데이트, 네트워크';

  @override
  String get settings_appearance_summary => '테마, 팔레트, 내비게이션, 글꼴';

  @override
  String get settings_novel_reader_summary => '글꼴, 페이지 색, 소리 내어 읽기';

  @override
  String get settings_player_summary => '재생, 자막, 오디오, 디코더';

  @override
  String get settings_downloads_summary => '위치, Wi-Fi 전용, 동시 다운로드';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu 등';

  @override
  String get settings_syncing_summary => '내 서버에서 진행 상황을 동기화';

  @override
  String get settings_browse_summary => '확장 프로그램, 저장소, 소스';

  @override
  String get settings_security_summary => '앱 잠금, 보안 화면';

  @override
  String get settings_data_summary => '백업, 라이브러리 관리, 캐시';

  @override
  String get settings_about_summary => '버전, 업데이트, 오류 보고';

  @override
  String minutes_left(int minutes) {
    return '약 $minutes분 남음';
  }

  @override
  String get group_playback => '재생';

  @override
  String get group_subtitles => '자막';

  @override
  String get group_screen => '화면';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n초';
  }

  @override
  String unknown_language_codes(String codes) {
    return '알 수 없는 언어 코드: $codes';
  }

  @override
  String get group_network => '네트워크';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return '$scheme(으)로 시작하는 URL을 입력하세요';
  }

  @override
  String get group_cleanup => '정리';

  @override
  String remove_entries_confirm(int n) {
    return '항목 $n개와 그 기록을 삭제할까요? 되돌릴 수 없습니다.';
  }

  @override
  String get group_library_maintenance => '라이브러리 관리';

  @override
  String get group_diagnostics => '진단';

  @override
  String get update_no_notes => '릴리스 노트가 없습니다.';

  @override
  String update_download_failed(String error) {
    return '다운로드 실패: $error';
  }

  @override
  String get update_network_error => '다운로드 중 네트워크 오류가 발생했습니다.';

  @override
  String get update_write_failed => 'APK 파일을 쓸 수 없습니다.';

  @override
  String get update_later => '나중에';

  @override
  String get update_installed_version => '설치됨';

  @override
  String get update_new_version => '새 버전';

  @override
  String update_published(String date) {
    return '$date에 게시됨';
  }

  @override
  String get update_pre_release => '사전 릴리스';

  @override
  String get update_notes_features => '새로운 기능';

  @override
  String get update_notes_fixes => '수정 사항';

  @override
  String get update_notes_other => '개선 사항';

  @override
  String get update_hint_install =>
      '앱이 업데이트를 다운로드한 다음 Android에서 설치를 확인하도록 요청합니다. 라이브러리는 그대로 유지됩니다.';

  @override
  String get update_hint_browser =>
      '릴리스 페이지가 브라우저에서 열립니다. 사용 중인 시스템용 파일을 다운로드해 설치하세요.';

  @override
  String get update_hint_ios =>
      '릴리스 페이지가 브라우저에서 열립니다. 거기서 .ipa 파일을 내려받아 서명한 뒤 설치하세요.';

  @override
  String get update_downloading => '다운로드 중…';

  @override
  String get update_installing => '설치 프로그램을 여는 중…';

  @override
  String get update_install_failed => '설치 프로그램을 열 수 없습니다.';

  @override
  String get update_browser_failed => '브라우저를 열 수 없습니다.';

  @override
  String get deselect_all => '모두 선택 해제';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개를 업데이트하지 못했습니다',
      one: '항목 1개를 업데이트하지 못했습니다',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => '오름차순';

  @override
  String get sort_descending => '내림차순';

  @override
  String get not_downloaded => '다운로드 안 됨';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 추적 중',
      one: '항목 1개 추적 중',
      zero: '아직 추적하는 항목 없음',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => '연결된 트래커 없음';

  @override
  String get no_tracker_connected_message =>
      '설정 › 트래킹에서 서비스에 로그인하면 여기에 목록이 표시됩니다.';

  @override
  String get edit_metadata => '메타데이터 편집';

  @override
  String get group_modes => '모드';

  @override
  String get group_app => '앱';

  @override
  String get group_sources_services => '소스 및 서비스';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '소스 $count개',
      one: '소스 1개',
      zero: '소스 없음',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle => '켜기: TV 리모컨용 플레이어. 끄기: 기존 플레이어.';

  @override
  String get anime_only_beta_subtitle => '앱 전체에서 만화와 소설을 숨깁니다. 끄면 모두 표시됩니다.';

  @override
  String download_queue_start_failed(String error) {
    return '다운로드 대기열을 시작하지 못했습니다: $error';
  }

  @override
  String get group_interface => '인터페이스';

  @override
  String get group_navigation => '내비게이션';

  @override
  String get tv_home_beta_subtitle =>
      '평평한 격자 대신 행으로 구성된 애니메이션 홈(이어서 보기, 새 에피소드, 카테고리)';

  @override
  String get cloudflare_bypass_proxy_hint => '선택 사항: FlareSolverr 또는 Byparr 주소';

  @override
  String get cloudflare_bypass_proxy_message =>
      'FlareSolverr 또는 Byparr 엔드포인트입니다. 비워 두면 꺼집니다.';

  @override
  String get group_explore => '탐색';

  @override
  String get explore_recommendations_subtitle => '이것과 비슷한 작품';

  @override
  String get explore_related_subtitle => '각색, 스핀오프 및 다른 버전';

  @override
  String get explore_watch_order_subtitle => '이야기 전체를 보는 순서';

  @override
  String get explore_sequels_subtitle => '트래커가 알려 주는 다음 작품';

  @override
  String get tap_zone_menu => '메뉴';

  @override
  String get tap_zone_previous => '이전';

  @override
  String get tap_zone_next => '다음';

  @override
  String get back_to_series => '시리즈로 돌아가기';

  @override
  String get keyboard_shortcuts => '키보드 단축키';

  @override
  String get shortcut_previous_page => '이전 페이지';

  @override
  String get shortcut_next_page => '다음 페이지';

  @override
  String get shortcut_toggle_bars => '바 표시 또는 숨기기';

  @override
  String get shortcut_zoom_in => '확대';

  @override
  String get shortcut_zoom_out => '축소';

  @override
  String get shortcut_zoom_reset => '페이지에 맞추기';

  @override
  String get shortcut_wheel_zoom => '마우스로 확대/축소';

  @override
  String get mouse_wheel => '휠';

  @override
  String get shortcut_leave => '리더 나가기';

  @override
  String get shortcut_show => '이 단축키 보기';

  @override
  String get color_red => '빨강';

  @override
  String get color_blue => '파랑';

  @override
  String get color_opacity => '불투명도';

  @override
  String get volume_keys_paging => '음량 버튼으로 페이지 넘기기';

  @override
  String get volume_keys_paging_ios =>
      '읽는 동안 두 버튼이 모두 작동하도록 음량을 절반으로 유지하고, 나가면 원래대로 돌아갑니다.';

  @override
  String get volume_keys_inverted => '음량 버튼 반전';

  @override
  String get reader_orientation => '화면 방향';

  @override
  String get orientation_free => '기기 따르기';

  @override
  String get orientation_portrait => '세로';

  @override
  String get orientation_landscape => '가로';

  @override
  String get screen_brightness => '화면 밝기';

  @override
  String get screen_brightness_system => '시스템 설정 따름';

  @override
  String get shortcut_play_pause => '재생 또는 일시정지';

  @override
  String shortcut_seek_back(int n) {
    return '$n초 뒤로';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n초 앞으로';
  }

  @override
  String get shortcut_volume_up => '음량 높이기';

  @override
  String get shortcut_volume_down => '음량 낮추기';

  @override
  String get shortcut_mute => '음소거 또는 해제';

  @override
  String shortcut_skip_intro(int n) {
    return '오프닝 건너뛰기($n초)';
  }

  @override
  String get shortcut_previous_frame => '이전 프레임';

  @override
  String get shortcut_next_frame => '다음 프레임';

  @override
  String get shortcut_shaders => 'Anime4K 셰이더';

  @override
  String get shortcut_shaders_off => '셰이더 끄기';

  @override
  String get autoplay_next => '다음 에피소드 자동 재생';

  @override
  String get subtitle_preview_sample => '여정은 계속된다.';

  @override
  String get text_style => '스타일';

  @override
  String get code_editor => '코드 편집기';

  @override
  String get code_view_code => '코드';

  @override
  String get code_view_test => '테스트';

  @override
  String get code_view_console => '콘솔';

  @override
  String get code_function => '함수';

  @override
  String get code_page => '페이지';

  @override
  String get code_query => '검색어';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => '실행';

  @override
  String get code_executing => '실행 중…';

  @override
  String get code_no_result => '아직 결과 없음';

  @override
  String get code_no_result_message => '함수를 실행하면 반환값이 표시됩니다.';

  @override
  String get code_console => '콘솔';

  @override
  String get code_no_logs => '아직 로그 없음';

  @override
  String get tv_empty_anime_library => '애니메이션 라이브러리가 비어 있습니다';

  @override
  String get tv_empty_anime_library_hint => '탐색에서 애니메이션을 추가해 홈을 채우세요';

  @override
  String get browse_anime => '애니메이션 탐색';

  @override
  String get no_episodes_yet => '아직 에피소드 없음';

  @override
  String get filler => '필러';

  @override
  String get obsolete => '구식';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일마다',
      one: '매일',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => '추정치 없음';

  @override
  String get group_reading => '읽기';

  @override
  String get group_reading_watching => '읽기 및 시청';

  @override
  String get novel_reader => '소설 리더';

  @override
  String get all_languages => '모든 언어';

  @override
  String get calendar_format_month => '월';

  @override
  String get calendar_format_two_weeks => '2주';

  @override
  String get calendar_format_week => '주';

  @override
  String get read_count => '읽음';

  @override
  String get watched_count => '시청함';

  @override
  String get source_code_error_title => '이 소스의 코드가 실행되지 않았습니다';

  @override
  String source_code_error_failed(String what) {
    return '$what 실패: 계속할 수 있도록 화면이 대체 값을 사용했습니다';
  }

  @override
  String get copy_error => '복사';

  @override
  String get error_copied => '오류를 복사했습니다';

  @override
  String get no_categories_yet => '아직 카테고리가 없습니다';

  @override
  String get no_categories_yet_message => '직접 이름과 순서를 정한 카테고리로 라이브러리를 정리하세요.';

  @override
  String get settings_keyboard_shortcuts_summary => '리더와 플레이어의 키 변경';

  @override
  String get shortcut_reset_all => '모든 단축키 초기화';

  @override
  String get shortcut_press_key => '키를 누르면 현재 키를 대체합니다…';

  @override
  String shortcut_key_in_use(String action) {
    return '이미 사용 중: $action';
  }

  @override
  String get external_browser => '외부 링크 열기';

  @override
  String get system_default => '시스템 기본값';

  @override
  String get no_browsers_detected => '브라우저를 찾을 수 없음';

  @override
  String get on_this_device => '이 기기에서';

  @override
  String get local_tracking => '이 기기에서 추적';

  @override
  String get local_tracking_desc =>
      '계정 없이 각 시리즈의 상태, 진행도, 점수, 날짜를 여기에 보관합니다. 아무것도 전송되지 않습니다. 꺼도 저장된 내용은 유지됩니다.';

  @override
  String get track_add_one => '하나 더';

  @override
  String get track_change_match => '일치 항목 변경';

  @override
  String get track_remove => '추적 중단';

  @override
  String get track_remove_local_msg => '상태, 진행도, 점수, 날짜가 이 기기에서 삭제됩니다.';

  @override
  String track_remove_online_msg(String tracker) {
    return '항목은 $tracker에 남아 있으며, 여기서는 이 시리즈와의 연결만 제거됩니다.';
  }

  @override
  String update_from_repo(String repo) {
    return '$repo에서';
  }

  @override
  String get update_from_other_repo => '다른 저장소에서 업데이트할까요?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name은(는) $origin에서 설치되었습니다. 버전 $version은(는) $other에서 제공됩니다. 설치하면 $name은(는) $other에서 업데이트를 받습니다. 해당 저장소를 신뢰하는 경우에만 계속하세요.';
  }

  @override
  String get update_all_foreign => '일부 업데이트는 다른 저장소에서 제공됩니다';

  @override
  String get update_all_foreign_msg =>
      '업데이트 후 이 확장 프로그램은 새 저장소에서 업데이트를 받습니다. 신뢰하는 경우에만 포함하세요.';

  @override
  String get update_all_skip_foreign => '원래 저장소에서만';

  @override
  String get device_sync => '내 기기 간 동기화';

  @override
  String get device_sync_summary => '서버 불필요: 기기 하나가 호스트가 되고 나머지 기기가 페어링합니다';

  @override
  String get device_sync_host_section => '이 기기를 호스트로';

  @override
  String get device_sync_host => '이 기기에서 동기화 호스팅';

  @override
  String get device_sync_host_info =>
      '다른 기기는 로컬 네트워크 또는 Tailscale을 통해 암호화된 상태로, 페어링된 후에만 이 기기와 동기화합니다. 동기화할 수 있도록 이 기기에서 앱을 열어 두세요.';

  @override
  String device_sync_host_running(String port) {
    return '포트 $port에서 대기 중';
  }

  @override
  String device_sync_host_failed(String error) {
    return '호스트를 시작할 수 없습니다: $error';
  }

  @override
  String get device_sync_add_device => '기기 추가';

  @override
  String get device_sync_paired_devices => '페어링된 기기';

  @override
  String get device_sync_no_paired => '아직 페어링된 기기가 없습니다';

  @override
  String device_sync_paired_on(String date) {
    return '$date에 페어링됨';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name을(를) 제거할까요?';
  }

  @override
  String get device_sync_forget_message =>
      '이 기기는 즉시 해당 기기를 더 이상 받아들이지 않습니다. 나중에 새 QR 코드로 다시 페어링할 수 있습니다.';

  @override
  String get device_sync_join_section => '호스트에 참여';

  @override
  String get device_sync_join_info =>
      '동기화를 호스팅하는 기기와 페어링하세요. QR 코드는 해당 기기의 기기 추가에 있습니다.';

  @override
  String get device_sync_scan => '호스트의 QR 코드 스캔';

  @override
  String get device_sync_paste => '페어링 링크 붙여넣기';

  @override
  String get device_sync_link => '페어링 링크';

  @override
  String get device_sync_link_invalid => '페어링 링크가 아닙니다';

  @override
  String get device_sync_pair => '페어링';

  @override
  String get device_sync_pairing => '페어링 중… 호스트에서 이 기기를 수락하세요';

  @override
  String get device_sync_paired => '호스트와 페어링됨';

  @override
  String get device_sync_wrong_code =>
      '코드가 잘못되었습니다. 호스트에서 새 QR 코드를 표시하고 다시 시도하세요.';

  @override
  String get device_sync_refused => '호스트가 이 기기를 거부했거나 코드가 만료되었습니다.';

  @override
  String get device_sync_unreachable =>
      '호스트에 연결할 수 없습니다. 두 기기가 같은 네트워크에 있어야 합니다.';

  @override
  String get device_sync_invite_info =>
      '다른 기기에서 설정 → 동기화 → 내 기기 간 동기화를 열고 이 코드를 스캔하거나 링크를 붙여넣으세요. 한 번, 5분 동안 사용할 수 있습니다.';

  @override
  String get device_sync_copy_link => '링크 복사';

  @override
  String get device_sync_link_copied => '링크가 복사되었습니다';

  @override
  String get device_sync_no_network =>
      '이 기기는 로컬 네트워크에 연결되어 있지 않아 다른 기기가 연결할 수 없습니다.';

  @override
  String get device_sync_allow_title => '이 기기를 허용할까요?';

  @override
  String device_sync_allow_message(String name) {
    return '\"$name\"이(가) 이 기기와 동기화하려고 합니다. 본인 기기인 경우에만 허용하세요.';
  }

  @override
  String get device_sync_allow => '허용';

  @override
  String get device_sync_deny => '거부';

  @override
  String get device_sync_switch_title => '이 기기의 동기화 대상을 변경할까요?';

  @override
  String device_sync_switch_message(String server) {
    return '이 기기는 $server와(과)의 동기화를 중지합니다. 이곳이나 그곳에서 아무것도 삭제되지 않습니다.';
  }

  @override
  String device_sync_with_host(String server) {
    return '$server의 호스트와 동기화됨';
  }

  @override
  String get device_sync_with_this_device => '이 기기의 호스트와 동기화됨';

  @override
  String get device_sync_leave => '호스트와의 동기화 중지';

  @override
  String get device_sync_stop_host_title => '호스팅을 중지할까요?';

  @override
  String get device_sync_stop_host_message =>
      '다시 켤 때까지 다른 기기는 동기화할 수 없습니다. 호스트가 저장한 내용은 이 기기에 남아 있습니다.';

  @override
  String get device_sync_scan_hint => '호스트의 QR 코드에 카메라를 맞추세요';

  @override
  String sync_refused(String what) {
    return '$what 때문에 동기화가 거부되었습니다. Mangayomi와 동기화 서버를 업데이트한 후 다시 시도하세요.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return '다음 항목은 너무 길어 동기화에서 제외되었습니다: $items';
  }

  @override
  String get missing_chapters_title => '누락된 화';

  @override
  String get missing_episodes_title => '누락된 에피소드';

  @override
  String get missing_chapters_info =>
      '이 시리즈에는 이 번호를 가진 화가 없습니다. 소스에 없거나 다르게 번호가 매겨졌을 수 있습니다.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$numbers화가 누락되었습니다',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return '다음 화는 $chapter입니다.';
  }

  @override
  String get warn_missing_chapters => '누락된 화 경고';

  @override
  String get warn_missing_chapters_subtitle =>
      '다음 화로 넘어가기 전에 건너뛰는 화 번호를 알려줍니다.';

  @override
  String get danmaku => '탄막';

  @override
  String get danmaku_failed => '댓글을 불러오지 못했습니다. 탭하여 다시 시도하세요.';

  @override
  String get show_danmaku => '탄막 표시';

  @override
  String get show_danmaku_subtitle => '소스에서 지원하는 경우 탄막 표시';

  @override
  String get danmaku_outline => '윤곽선';

  @override
  String get danmaku_outline_none => '없음';

  @override
  String get danmaku_size => '크기';

  @override
  String get danmaku_area => '표시 영역';

  @override
  String get danmaku_density => '밀도';

  @override
  String get danmaku_hide_spam => '스팸 숨기기';

  @override
  String get danmaku_hide_types => '숨길 댓글 유형';

  @override
  String get danmaku_scrolling => '스크롤';

  @override
  String get danmaku_top => '상단';

  @override
  String get danmaku_bottom => '하단';

  @override
  String get danmaku_repeats => '반복';

  @override
  String get include_danmaku => '탄막 포함';

  @override
  String get downloading_file => '파일을 다운로드하는 중…';

  @override
  String get file_not_downloaded => '파일을 다운로드할 수 없습니다. 연결을 확인한 후 다시 시도하세요.';

  @override
  String book_file_missing(String folder) {
    return '“$folder”에 파일이 없습니다. 이동, 이름 변경 또는 삭제되었습니다.';
  }

  @override
  String local_title_missing(String folder) {
    return '파일이 “$folder”에 없습니다. 이동, 이름 변경 또는 삭제되었을 수 있습니다. 진행 상황은 유지됩니다.';
  }

  @override
  String get local_missing_badge => '누락';

  @override
  String get add_new_books_to => '새 책 추가 위치';

  @override
  String get keep_books_downloaded_tip =>
      'iCloud Drive의 책은 공간 확보를 위해 이 기기에서 제거되었다가 열 때 다시 다운로드될 수 있습니다. 이 기기에 두려면 파일 앱에서 폴더를 길게 누르고 ‘다운로드 상태 유지’를 선택하세요.';

  @override
  String book_not_added(String folder) {
    return '“$folder”에 접근할 수 없어 아무것도 추가하지 못했습니다. 설정의 다운로드에서 폴더를 다시 선택하세요.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return '이 기기에 없음: 폴더 “$folder”이(가) 설정되어 있지 않습니다. 파일이 있는 폴더를 추가하면 열립니다.';
  }

  @override
  String get book_still_downloading =>
      'iCloud가 아직 파일을 다운로드하는 중입니다. 잠시 후 다시 시도하세요.';

  @override
  String get local_icloud_download_failed =>
      'iCloud에서 이 책을 다운로드하지 못했습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String book_downloading(String name, String size) {
    return '$name($size) 다운로드 중…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name 다운로드 중…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format 책은 지원되지 않습니다: $message';
  }

  @override
  String get set_up_folders => '폴더 설정';

  @override
  String get repick_folder => '폴더 다시 선택';

  @override
  String book_already_there(String names) {
    return '이미 책 폴더에 있습니다: $names';
  }

  @override
  String get import_volumes_title => '한 작품의 권으로 추가할까요?';

  @override
  String import_volumes_msg(int count, String name) {
    return '이 파일 $count개는 “$name”의 권처럼 보입니다. 한 작품으로 추가하거나 각각 별도의 책으로 둡니다.';
  }

  @override
  String get import_volumes_one => '한 작품';

  @override
  String get import_volumes_separate => '각각의 책';

  @override
  String delete_local_files_msg(String files) {
    return '$files을(를) 폴더에서 삭제합니다. 폴더를 공유하는 모든 기기에서 사라지며 되돌릴 수 없습니다.';
  }

  @override
  String get added_to_library => '보관함에 추가했습니다';

  @override
  String adding_book(String name) {
    return '$name 추가 중…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name을(를) 열 수 없습니다: $reason';
  }

  @override
  String get pick_folder_hint => '선택 화면에서 원하는 폴더 안으로 들어간 다음 \'열기\'를 탭하세요.';

  @override
  String get folders_unavailable => '이 설치에서는 폴더를 선택할 수 없습니다';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return '서명 서비스가 Mangayomi를 $signed(으)로 서명했지만 앱 자체의 ID는 $bundle입니다. iOS는 두 ID가 일치할 때만 앱이 폴더와 파일을 제자리에서 열 수 있게 하므로, 여기서는 폴더를 선택할 수 없고 파일 앱에서 Mangayomi로 책을 열 수도 없습니다. 대신 책을 Mangayomi 전용 폴더(파일 › 나의 iPhone › Mangayomi › local)에 넣으세요. Mangayomi가 알아서 읽습니다. 가져오기로도 추가할 수 있습니다.';
  }

  @override
  String get show_in_files => '파일 앱에서 보기';

  @override
  String get remove_from_library => '보관함에서 제거';

  @override
  String get delete_file_everywhere => '모든 기기에서 파일 삭제';

  @override
  String get delete_files => '파일 삭제';

  @override
  String local_files_not_deleted(String titles) {
    return '일부 파일을 삭제하지 못해 다음 작품은 라이브러리에 남아 있습니다: $titles';
  }

  @override
  String get keep_on_this_device => '이 기기에 보관';

  @override
  String get also_delete_downloads => '다운로드한 파일도 삭제';

  @override
  String get backup_restored => '백업을 복원했습니다';

  @override
  String get app_lock_turned_off_no_passcode =>
      '앱 잠금이 해제되었습니다. 이 기기에 잠금 해제에 쓸 암호나 생체 인증이 더 이상 없습니다.';

  @override
  String get photos_access_denied =>
      'Mangayomi가 사진에 추가할 수 없습니다. 설정 > 개인정보 보호 및 보안 > 사진에서 허용하세요.';

  @override
  String get picture_not_saved => '사진을 저장할 수 없습니다';

  @override
  String get picture_not_available => '그림이 아직 불러와지지 않았습니다';

  @override
  String get downloads_stay_where_they_are =>
      '지금까지 다운로드한 항목은 원래 폴더에 남습니다. 폴더가 있는 한 앱은 그곳에서 계속 찾고 삭제할 수 있습니다. 새 다운로드는 새 폴더에 저장됩니다.';

  @override
  String get mark_previous_as_read => '이전 항목을 읽음으로 표시';

  @override
  String get already_downloaded_or_queued => '이미 다운로드했거나 대기열에 있습니다';

  @override
  String get download_deleted => '다운로드를 삭제했습니다';

  @override
  String get no_chapters => '챕터가 없습니다';

  @override
  String get no_episodes => '에피소드가 없습니다';

  @override
  String get no_chapters_match_filters => '필터와 일치하는 항목이 없습니다';

  @override
  String get clear_filters => '필터 지우기';

  @override
  String get pull_to_refresh_chapters => '아래로 당겨 소스에서 다시 가져옵니다.';

  @override
  String get sync_server_unreachable =>
      '동기화 서버에 연결할 수 없거나 Mangayomi 동기화 서버가 아닙니다. 주소와 연결을 확인하세요.';

  @override
  String get sync_sign_in_again => '동기화 세션이 종료되었습니다. 설정 > 동기화에서 다시 로그인하세요.';

  @override
  String get device_sync_invite_failed =>
      '페어링을 열 수 없습니다. 이 기기가 호스트인지 확인한 후 다시 시도하세요.';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker을(를) 업데이트할 수 없습니다. 앱을 열거나 네트워크가 돌아오면 다시 보냅니다.';
  }

  @override
  String get tracker_not_sent_yet =>
      '진행 상황을 아직 보내지 못했습니다. 앱을 열거나 네트워크가 돌아오면 다시 보냅니다';

  @override
  String tracker_login_failed(String tracker) {
    return '$tracker에 로그인할 수 없습니다. 다시 시도하세요.';
  }

  @override
  String get shelf_search_results => '검색 결과';

  @override
  String get shelf_continue_watching_series => '시청 중인 시리즈';

  @override
  String get shelf_continue_watching_movies => '시청 중인 영화';

  @override
  String get shelf_watchlist_series => '관심 시리즈';

  @override
  String get shelf_watchlist_movies => '관심 영화';

  @override
  String get shelf_trending_series => '급상승 시리즈';

  @override
  String get shelf_trending_movies => '급상승 영화';

  @override
  String get shelf_popular_series => '인기 시리즈';

  @override
  String get shelf_popular_movies => '인기 영화';

  @override
  String get shelf_top_series => '역대 최고 시리즈';

  @override
  String get shelf_top_movies => '역대 최고 영화';

  @override
  String get shelf_airing_series => '방영 중인 시리즈';

  @override
  String get shelf_airing_anime => '방영 중인 애니메이션';

  @override
  String get shelf_popular_anime => '인기 애니메이션';

  @override
  String get shelf_upcoming_anime => '방영 예정 애니메이션';

  @override
  String get shelf_latest_anime => '최신 애니메이션';

  @override
  String get shelf_best_rated_anime => '평점 높은 애니메이션';

  @override
  String get shelf_trending_anime => '급상승 애니메이션';

  @override
  String get shelf_continue_reading => '읽는 중';

  @override
  String get shelf_popular_manga => '인기 만화';

  @override
  String get shelf_top_manga => '최고 만화';

  @override
  String get shelf_top_manhwa => '최고 웹툰';

  @override
  String get shelf_top_manhua => '최고 중국 만화';

  @override
  String get shelf_upcoming_manga => '출간 예정 만화';

  @override
  String get shelf_trending_manga => '급상승 만화';

  @override
  String get shelf_latest_manga => '최신 만화';

  @override
  String get shelf_best_rated_manga => '평점 높은 만화';

  @override
  String repositories_not_read(String names) {
    return '읽을 수 없음: $names';
  }

  @override
  String extensions_updated(String names) {
    return '확장 프로그램 업데이트됨: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return '업데이트할 수 없음: $names';
  }

  @override
  String get pull_to_refresh_extensions => '아래로 당겨 저장소를 다시 읽습니다.';

  @override
  String get check_for_extension_updates_subtitle =>
      '앱을 열 때 저장소를 읽습니다. 확장 프로그램 탭에서 아래로 당기면 지금 읽습니다.';

  @override
  String get mihon_runtime => 'Mihon 확장 프로그램 런타임';

  @override
  String get mihon_runtime_ios_description =>
      '이 기기에서 Mihon(Java) 확장 프로그램을 실행합니다. 이 빌드에서는 완전하지 않아 Mihon 확장 프로그램이 작동하지 않을 수 있습니다. 다른 확장 프로그램에는 필요하지 않습니다.';

  @override
  String get android_proxy_description =>
      '선택 사항: M-Extension-Server를 실행하는 기기의 주소로, Mihon 확장 프로그램을 그곳에서 실행합니다.';

  @override
  String get delete_cookies_message => '앱에서 이 소스의 웹사이트에서 로그아웃됩니다.';

  @override
  String get uninstall_extension_detail =>
      '설정과 로그인 정보가 삭제됩니다. 라이브러리의 작품은 남습니다.';

  @override
  String get needs_page_tap_zones => '페이지 탭 영역을 켜야 사용할 수 있습니다.';

  @override
  String get auto_library_update_when =>
      '앱을 열거나 다시 돌아올 때 이 시간이 지났으면 라이브러리의 새 챕터를 확인합니다. 앱이 닫혀 있는 동안에는 실행되지 않습니다.';

  @override
  String get user_agent_reset_hint => '비워 두면 기본값으로 돌아갑니다.';

  @override
  String get paused => '일시 정지됨';

  @override
  String get queued => '대기 중';

  @override
  String get download_empty_chapter => '소스가 빈 챕터를 보냈습니다';

  @override
  String get drag_to_reorder => '끌어서 순서 변경';

  @override
  String get delete_all_downloads => '모든 다운로드 삭제';

  @override
  String get delete_all_downloads_message =>
      '이 기기에 다운로드한 모든 챕터와 에피소드가 삭제되고 다운로드 대기열도 비워집니다. 라이브러리의 작품은 남습니다.';

  @override
  String get downloads_deleted => '다운로드를 삭제했습니다';

  @override
  String get local_folders_read => '로컬 폴더를 다시 읽었습니다';

  @override
  String local_folder_overlap(String name) {
    return '이미 추가된 \"$name\"과(와) 겹칩니다.';
  }

  @override
  String local_folder_access_restored(String name) {
    return '\"$name\"에 대한 접근을 복구했습니다.';
  }

  @override
  String get local_folder_cant_reach => '접근할 수 없음';

  @override
  String get local_folder_access_lost => '접근 권한을 잃음';

  @override
  String get local_folder_repick => '다시 선택';

  @override
  String get local_folder_change_location => '위치 변경';

  @override
  String get remove_local_folder => '폴더 제거';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개',
    );
    return '파일은 그대로 남습니다. 폴더를 다시 추가할 때까지 $_temp0가 숨겨집니다.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => '전체';

  @override
  String get local_empty_no_folder => '아직 폴더가 없습니다';

  @override
  String get local_empty_no_folder_msg =>
      '책, 만화, 애니메이션이 들어 있는 폴더를 추가하거나 파일 앱에서 파일을 여세요.';

  @override
  String get local_empty_no_titles => '폴더에서 아무것도 찾지 못했습니다';

  @override
  String get local_formats_novel =>
      'EPUB 파일을 읽습니다. 파일 하나 또는 작품별 폴더로 두세요. MOBI, AZW3, FB2는 지원하지 않습니다.';

  @override
  String get local_formats_manga =>
      '각 작품은 챕터가 들어 있는 폴더입니다. 이미지 폴더 또는 CBZ, ZIP, CBT, TAR 파일. 이미지는 JPG, PNG, WebP입니다.';

  @override
  String get local_formats_anime =>
      '각 작품은 동영상 파일이 들어 있는 폴더입니다. MP4, MKV, MOV, AVI, FLV, WMV, MPEG.';

  @override
  String get local_book_in_icloud => '이 책은 아직 iCloud에 있고 이 기기에는 없습니다.';

  @override
  String get local_book_in_icloud_short => 'iCloud에 있음';

  @override
  String get local_book_cant_read => '읽을 수 없음';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name을(를) 읽을 수 없습니다: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    return '폴더 $folders개에 작품 $titles개';
  }

  @override
  String get local_source_empty => '아직 찾은 항목이 없습니다';

  @override
  String get local_title_gone => '이 작품은 더 이상 폴더에 없습니다.';

  @override
  String local_folder_name_used(String name) {
    return '\"$name\"이라는 폴더가 이미 있습니다.';
  }

  @override
  String get local_folder_name_invalid => '이름에 / 또는 \\ 를 쓸 수 없습니다';

  @override
  String get resolve_challenge => '인증 해결';

  @override
  String get resolve_cloudflare_challenge => 'Cloudflare 인증 해결';

  @override
  String get details => '자세히';

  @override
  String get sync_server_unsupported =>
      '동기화 서버가 응답했지만 이 버전의 앱과 동기화할 수 있는 서버가 아닙니다. 주소를 확인하거나 서버를 업데이트하세요.';

  @override
  String get sync_pair_again =>
      '호스트가 더 이상 이 기기를 인식하지 않습니다. 설정 > 동기화에서 이 기기를 호스트와 다시 페어링하세요.';

  @override
  String get book_copy => '복사';

  @override
  String get book_highlight => '하이라이트';

  @override
  String get book_note => '메모';

  @override
  String get book_go_to_note => '주석으로 이동';

  @override
  String get book_copied => '복사됨';

  @override
  String book_cannot_open(String message) {
    return '이 책을 열 수 없습니다: $message';
  }

  @override
  String get book_cannot_open_now => '지금은 이 책을 열 수 없습니다.';

  @override
  String get book_format_not_supported =>
      '이 기기의 리더는 EPUB 책만 열 수 있습니다. 이 책을 EPUB으로 변환한 뒤 읽어 주세요.';

  @override
  String get book_back => '돌아가기';

  @override
  String book_back_to_page(String page) {
    return '$page쪽으로 돌아가기';
  }

  @override
  String get book_contents => '목차';

  @override
  String get book_bookmarks => '책갈피';

  @override
  String get book_highlights => '하이라이트';

  @override
  String get book_look => '테마 및 설정';

  @override
  String book_page_of(String current, String total) {
    return '$current / $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return '$total장 중 $current장';
  }

  @override
  String book_minutes_left(int count) {
    return '이 장 $count분 남음';
  }

  @override
  String book_pages_left(int count) {
    return '이 장 $count쪽 남음';
  }

  @override
  String book_time_left_book(String time) {
    return '책 $time 남음';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get book_status_cycle => '다른 진행 정보 보기';

  @override
  String get book_highlight_deleted => '하이라이트를 삭제했습니다';

  @override
  String get book_bookmark_removed => '책갈피를 삭제했습니다';

  @override
  String get book_incognito_not_saved => '시크릿 모드: 하이라이트와 메모는 저장되지 않습니다.';

  @override
  String get book_underline => '밑줄';

  @override
  String get book_color_yellow => '노란색';

  @override
  String get book_color_green => '초록색';

  @override
  String get book_color_blue => '파란색';

  @override
  String get book_color_pink => '분홍색';

  @override
  String get book_color_purple => '보라색';

  @override
  String get book_search_previous => '이전 결과';

  @override
  String get book_search_next => '다음 결과';

  @override
  String book_search_position(int current, int total) {
    return '$total개 중 $current번째';
  }

  @override
  String get book_settings_reset => '설정을 초기화했습니다';

  @override
  String get vocabulary_no_match => '일치하는 단어가 없습니다.';

  @override
  String get vocabulary_deleted => '단어를 삭제했습니다';

  @override
  String get book_export => '내보내기';

  @override
  String get book_no_bookmarks => '아직 책갈피가 없습니다. 위쪽의 책갈피를 탭해 페이지를 표시하세요.';

  @override
  String get book_no_highlights =>
      '아직 하이라이트가 없습니다. 텍스트를 선택해 하이라이트하거나 메모를 추가하세요.';

  @override
  String get book_search_hint => '이 책에서 검색';

  @override
  String book_go_to_page(String page) {
    return '$page쪽으로 이동';
  }

  @override
  String book_search_count(int count) {
    return '결과 $count개';
  }

  @override
  String get book_ios_dictionary => 'iOS 사전';

  @override
  String get book_translate_into => '번역할 언어';

  @override
  String get book_second_language => '제2 언어';

  @override
  String book_second_language_for(String language) {
    return '이미 $language인 글에 사용';
  }

  @override
  String get book_lookup => '찾아보기';

  @override
  String get book_device_language => '기기 언어';

  @override
  String get book_lookup_speak => '읽어 주기';

  @override
  String get book_lookup_save => '단어장에 저장';

  @override
  String get book_lookup_saved => '단어장에 저장했습니다';

  @override
  String get book_lookup_known => '이미 저장한 단어';

  @override
  String get book_lookup_saved_empty => '뜻 없이 저장했습니다';

  @override
  String get book_lookup_removed => '단어장에서 삭제했습니다';

  @override
  String get book_lookup_try_part => '일부를 찾아보기:';

  @override
  String book_lookup_needs_download(String languages) {
    return '$languages 번역에는 한 번 다운로드가 필요하며, 이후에는 오프라인으로 작동합니다.';
  }

  @override
  String get book_lookup_download => '다운로드';

  @override
  String book_lookup_downloading(String languages) {
    return '이 기기에서 $languages 번역을 준비하는 중';
  }

  @override
  String book_lookup_same(String language) {
    return '이미 $language입니다. 번역할 제2 언어를 고르세요.';
  }

  @override
  String get book_lookup_search_languages => '언어 검색';

  @override
  String get book_lookup_on_device => '이 기기';

  @override
  String get book_lookup_recent => '최근';

  @override
  String get book_lookup_all => '모든 언어';

  @override
  String get book_chapter_slow => '이 챕터를 불러오는 데 시간이 너무 오래 걸립니다.';

  @override
  String get book_lookup_instant => '길게 누른 단어의 카드 바로 열기';

  @override
  String get book_lookup_edge => '카드 위치';

  @override
  String get book_lookup_auto => '자동';

  @override
  String get book_lookup_top => '위';

  @override
  String get book_lookup_bottom => '아래';

  @override
  String get book_lookup_to_top => '카드를 위로 이동';

  @override
  String get book_lookup_to_bottom => '카드를 아래로 이동';

  @override
  String get book_lookup_in_sentence => '이 문장에서';

  @override
  String get book_lookup_remove => '단어장에서 삭제';

  @override
  String get book_translate => '번역';

  @override
  String get book_dictionary => '사전';

  @override
  String get book_translator => '번역기';

  @override
  String get book_lookup_translation => '번역';

  @override
  String get book_lookup_back => '뒤로';

  @override
  String get book_pronunciation => '발음';

  @override
  String book_lookup_similar(String words) {
    return '유의어: $words';
  }

  @override
  String book_lookup_instead(String chosen, String used) {
    return '$chosen에 연결할 수 없어 $used의 결과입니다.';
  }

  @override
  String book_lookup_no_entry(String word) {
    return '어떤 사전에도 “$word”이(가) 없습니다.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return '$dictionary에 “$word” 항목이 없습니다.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary에 연결할 수 없습니다. 연결을 확인하세요.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary에서 요청을 거부했습니다.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary에서 응답했지만 내용을 읽을 수 없습니다.';
  }

  @override
  String get book_offline_missing => '오프라인 사전이 아직 이 기기에 없습니다.';

  @override
  String book_lookup_phrase(String phrase) {
    return '$phrase 찾아보기';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name에는 키가 필요합니다. 찾아보기 설정의 번역기에서 입력하세요.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name이(가) 키를 거부했습니다$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: 요청이 너무 많거나 한도를 다 썼습니다$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name에 연결할 수 없습니다.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name이(가) 제때 응답하지 않았습니다.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name은(는) $languages을(를) 번역할 수 없습니다.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name이(가) 이것을 번역하지 못했습니다$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return '$name로 시도';
  }

  @override
  String get book_lookup_not_saved => '저장하지 못했습니다.';

  @override
  String get book_dictionary_cambridge_zh => '케임브리지 영중';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge 영중';

  @override
  String get book_dictionaries_bilingual => '영중';

  @override
  String get book_dictionaries_english => '영영';

  @override
  String get book_dictionaries_note =>
      '사전에 연결할 수 없으면 다운로드한 오프라인 사전을, iPhone에서는 iOS 사전도 사용합니다.';

  @override
  String get book_dictionary_about_youdao => '중국어 뜻과 콜린스 영어 정의';

  @override
  String get book_dictionary_about_bing => '중국어 뜻과 영어 정의, 예문';

  @override
  String get book_dictionary_about_cambridge_zh => '케임브리지 학습 사전의 뜻과 중국어';

  @override
  String get book_dictionary_about_offline => '기기의 ECDICT: 연결 없이 작동';

  @override
  String get book_dictionary_about_cambridge => '학습자용 정의, 가이드워드와 CEFR 등급';

  @override
  String get book_dictionary_about_oxford => '옥스퍼드 고급 학습자 사전';

  @override
  String get book_dictionary_about_longman => '롱맨 현대 영어 사전';

  @override
  String get book_dictionary_about_google => 'Oxford Languages의 짧은 정의와 동의어';

  @override
  String get book_dictionary_about_vocabulary => '단어에 대한 친절한 설명과 뜻';

  @override
  String get book_dictionary_en => '영어 사전';

  @override
  String get book_dictionary_zh => '중국어 사전';

  @override
  String get book_dictionaries_note_zh => '선택한 사전에 없는 단어는 다른 사전에서 위에서부터 찾습니다.';

  @override
  String get book_dictionary_about_apple => '이 iPhone의 설정 > 일반 > 사전에서 켠 사전';

  @override
  String get book_dictionary_about_guifan => '중국어 뜻풀이와 예문, 영어 뜻 포함';

  @override
  String get book_dictionary_about_moedict => '대만 교육부 사전: 옛말도 인용문과 함께';

  @override
  String get book_dictionary_about_hanying => '중국어 단어의 영어 뜻과 예문';

  @override
  String get book_dictionary_about_cedict =>
      '연결 없이 쓰는 중국어 단어의 영어 뜻: CC-CEDICT(CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => '바이두 백과사전: 인물, 장소, 사건';

  @override
  String get book_dictionary_about_wiktionary => '영어 뜻풀이';

  @override
  String get book_lookup_google => 'Google에서 검색';

  @override
  String get book_translator_apple => 'Apple 번역';

  @override
  String get book_translator_ai => 'AI 모델';

  @override
  String get book_translator_about_google => '무료, 키 필요 없음';

  @override
  String get book_translator_about_apple => '이 iPhone에서 번역: 텍스트가 기기 밖으로 나가지 않음';

  @override
  String get book_translator_about_deepl => '내 DeepL API 키, 무료 플랜은 월 50만 자';

  @override
  String get book_translator_about_azure =>
      '내 Azure Translator 키, 무료 등급은 월 200만 자';

  @override
  String get book_translator_about_ai =>
      'OpenAI 호환 모델: 주소, 모델, 키. 이 문장에서의 뜻도 알려 줌';

  @override
  String get book_translator_key => '키';

  @override
  String get book_translator_region => '지역';

  @override
  String get book_translator_url => 'API 주소';

  @override
  String get book_translator_model => '모델';

  @override
  String get book_translator_keys_stay =>
      '키는 이 기기의 보안 저장소에 있으며 동기화되거나 백업되지 않습니다.';

  @override
  String get book_translator_show_key => '키 보기';

  @override
  String get book_translator_hide_key => '키 숨기기';

  @override
  String get book_translator_key_failed =>
      '키를 이 기기에 저장하지 못했습니다. 앱을 닫기 전까지는 사용할 수 있습니다.';

  @override
  String get book_form_possessive => '소유격';

  @override
  String get book_form_plural => '복수형';

  @override
  String get book_form_past => '과거형';

  @override
  String get book_form_past_participle => '과거분사';

  @override
  String get book_form_ing => '현재분사';

  @override
  String get book_form_third => '3인칭 단수';

  @override
  String get book_form_comparative => '비교급';

  @override
  String get book_form_superlative => '최상급';

  @override
  String book_form_of(String kinds, String base) {
    return '$base의 $kinds';
  }

  @override
  String book_form_of_unknown(String base) {
    return '$base의 변화형';
  }

  @override
  String get book_lookup_apple_model => 'Apple Intelligence';

  @override
  String get book_lookup_more => '더 보기';

  @override
  String get book_lookup_less => '접기';

  @override
  String get book_offline_dictionary => '오프라인 사전';

  @override
  String book_offline_delete_msg(String size) {
    return '오프라인 사전을 삭제할까요? 다시 쓰려면 다운로드해야 합니다($size).';
  }

  @override
  String get book_offline_delete_failed => '사전을 삭제하지 못했습니다.';

  @override
  String book_offline_download(String size) {
    return '다운로드 ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return '다운로드 중… $percent%';
  }

  @override
  String get book_offline_failed => '사전을 다운로드하지 못했습니다.';

  @override
  String get book_search_all_chapters => '모든 챕터 검색';

  @override
  String get book_search_opened_only => '지금까지 연 챕터만 검색했습니다. 나머지는 소스에서 가져옵니다.';

  @override
  String get vocabulary => '단어장';

  @override
  String get vocabulary_empty => '책의 찾아보기 카드에서 저장한 단어가 여기에 표시됩니다.';

  @override
  String get vocabulary_go_to_place => '해당 위치로';

  @override
  String get vocabulary_book_gone => '그 책은 더 이상 라이브러리에 없습니다.';

  @override
  String get vocabulary_all_books => '모든 책';

  @override
  String vocabulary_delete_words(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '단어 $count개를 삭제할까요?',
    );
    return '$_temp0';
  }

  @override
  String get anki_add => 'Anki에 추가';

  @override
  String get anki_export => 'Anki용으로 내보내기';

  @override
  String get anki_added => 'Anki에 추가했습니다';

  @override
  String get anki_connect_missing => 'AnkiConnect 애드온이 있는 Anki를 연 다음 추가하세요.';

  @override
  String get anki_mobile_missing => '카드를 추가하려면 AnkiMobile을 설치하세요.';

  @override
  String anki_failed(String error) {
    return 'Anki가 카드를 받지 않았습니다: $error';
  }

  @override
  String get anki_settings => 'Anki 카드';

  @override
  String get anki_deck => '덱';

  @override
  String get anki_note_type => '노트 유형';

  @override
  String get anki_front_field => '앞면 필드';

  @override
  String get anki_back_field => '뒷면 필드';

  @override
  String get anki_profile => 'AnkiMobile 프로필(선택)';

  @override
  String local_scan_failed(String error) {
    return '책 폴더를 읽지 못했습니다: $error';
  }

  @override
  String library_save_failed(String reason) {
    return '라이브러리를 저장하지 못했습니다: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '책 $count권이 아직 iCloud에 있습니다. Wi-Fi에 연결되거나 열 때 챕터를 불러옵니다',
      one: '책 1권이 아직 iCloud에 있습니다. Wi-Fi에 연결되거나 열 때 챕터를 불러옵니다',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names을(를) 읽을 수 없습니다: 손상되었거나 DRM으로 보호되어 있습니다';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names을(를) 열 수 없습니다: 폴더가 옮겨졌거나 드라이브 또는 iCloud 접근이 끊겼을 수 있습니다';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names을(를) 열 수 없습니다: 폴더에 더 이상 접근할 수 없습니다. 다시 선택하세요.';
  }

  @override
  String get book_note_hint => '메모 추가';

  @override
  String get book_finished => '끝까지 읽었습니다';

  @override
  String book_next(String name) {
    return '다음: $name';
  }

  @override
  String get book_theme_auto => '자동';

  @override
  String get book_theme_white => '화이트';

  @override
  String get book_theme_paper => '종이';

  @override
  String get book_theme_calm => '차분함';

  @override
  String get book_theme_focus => '집중';

  @override
  String get book_theme_quiet => '조용함';

  @override
  String get book_theme_night => '야간';

  @override
  String get book_theme_custom => '사용자 지정';

  @override
  String get book_font => '글꼴';

  @override
  String get book_font_original => '원본';

  @override
  String get book_font_zh => '중국어 책의 글꼴';

  @override
  String book_font_delete_msg(String size) {
    return '이 글꼴을 삭제할까요? 다시 쓰려면 다운로드해야 합니다($size).';
  }

  @override
  String get book_font_failed => '글꼴을 다운로드하지 못했습니다.';

  @override
  String get book_view => '보기';

  @override
  String get book_view_books => '책 보기';

  @override
  String get book_view_web => '웹소설 보기';

  @override
  String get book_view_pages => '페이지';

  @override
  String get book_view_scroll => '스크롤';

  @override
  String get book_stop_at_chapter_ends => '장 끝에서 멈추기';

  @override
  String get book_page_turn => '페이지 넘김';

  @override
  String get book_turn_slide => '슬라이드';

  @override
  String get book_turn_curl => '말림';

  @override
  String get book_turn_fade => '페이드';

  @override
  String get book_turn_none => '없음';

  @override
  String get book_two_pages => '넓은 화면에서 두 쪽 보기';

  @override
  String get book_taps => '탭';

  @override
  String get book_taps_margins => '양옆으로 넘김';

  @override
  String get book_taps_forward => '양쪽 다음 쪽';

  @override
  String get book_taps_none => '컨트롤만';

  @override
  String get book_layout => '레이아웃';

  @override
  String get book_line_spacing => '줄 간격';

  @override
  String get book_as_book => '원본';

  @override
  String get book_margins => '여백';

  @override
  String get book_line_length => '줄 길이';

  @override
  String get book_character_spacing => '자간';

  @override
  String get book_word_spacing => '단어 간격';

  @override
  String get book_paragraphs => '문단';

  @override
  String get book_paragraphs_indent => '들여쓰기';

  @override
  String get book_paragraphs_spaced => '문단 간격';

  @override
  String get book_justify => '양쪽 정렬';

  @override
  String get book_hyphenate => '하이픈 넣기';

  @override
  String get book_bold => '굵은 텍스트';

  @override
  String get book_publisher_styles => '책 디자인';

  @override
  String get book_horizontal_text => '가로쓰기';

  @override
  String get book_line_guide => '줄 안내선';

  @override
  String get book_status_line => '상태 표시줄';

  @override
  String get book_show_page => '쪽 번호';

  @override
  String get book_show_place => '쪽 또는 장 번호';

  @override
  String get book_show_pages_left => '장의 남은 쪽';

  @override
  String get book_show_time_left => '장의 남은 시간';

  @override
  String get book_show_percent => '책 진행률';

  @override
  String get book_read_aloud => '소리 내어 읽기';

  @override
  String get book_nothing_to_read => '여기에는 읽어 줄 내용이 없습니다';

  @override
  String get book_sleep_timer => '취침 타이머';

  @override
  String get book_sleep_off => '끔';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes분';
  }

  @override
  String get book_sleep_chapter_end => '장 끝까지';

  @override
  String get sleep_episode_end => '에피소드 끝까지';

  @override
  String get sleep_timer_paused => '취침 타이머로 일시정지됨';

  @override
  String get tts_back_to_voice => '읽고 있는 곳으로 돌아가기';

  @override
  String get tts_voice_automatic => '자동';

  @override
  String get tts_voice_system => '시스템 음성';

  @override
  String get book_voice => '음성';

  @override
  String get book_voice_premium => '프리미엄';

  @override
  String get book_voice_enhanced => '향상됨';

  @override
  String get book_voice_download => '더 좋은 Apple 음성 받기';

  @override
  String get book_voice_download_how =>
      'Mangayomi가 아닌 iOS의 ‘설정’ 앱(회색 톱니바퀴)을 열고 ‘음성’을 검색한 다음 언어를 골라 ‘향상됨’이나 ‘프리미엄’이 붙은 음성을 다운로드하세요. 그러면 여기에 표시됩니다.';

  @override
  String get speech_rules => '발음 규칙';

  @override
  String get speech_rules_empty =>
      '규칙은 음성이 읽기 전에 이름, 단어 또는 읽는 법을 원하는 발음으로 바꿔 줍니다.';

  @override
  String get speech_rule_add => '규칙 추가';

  @override
  String get speech_rule_edit => '규칙 편집';

  @override
  String get speech_rule_find => '찾기';

  @override
  String get speech_rule_replace => '대신 읽기';

  @override
  String get speech_rule_regex => '정규식';

  @override
  String get speech_rule_sample => '예문';

  @override
  String get speech_rule_silent => '읽지 않음';

  @override
  String speech_rule_sounds(String text) {
    return '읽는 소리: $text';
  }

  @override
  String get speech_rule_deleted => '규칙을 삭제했습니다';

  @override
  String get removed_from_library => '보관함에서 삭제했습니다';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개를 읽음으로 표시했습니다',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작품 $count개를 읽지 않음으로 표시했습니다',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => '이 카테고리에는 아직 작품이 없습니다';

  @override
  String get empty_category_hint => '보관함에서 작품을 길게 눌러 선택한 다음 카테고리를 설정하세요.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '작품 $titles개에 새 챕터 $chapters개',
      zero: '새 챕터가 없습니다',
    );
    return '$_temp0';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '업데이트 설정에 따라 작품 $count개를 건너뛰었습니다',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => '업데이트 오류를 지웠습니다';

  @override
  String get scale_type_fill_screen => '화면 채우기';

  @override
  String get scale_type_shrink => '축소만';

  @override
  String get danmaku_outline_thin => '얇게';

  @override
  String get danmaku_outline_thick => '굵게';

  @override
  String get danmaku_no_limit => '제한 없음';

  @override
  String get danmaku_white => '모두 흰색';

  @override
  String get reload_chapter => '챕터 다시 불러오기';

  @override
  String get downloads_disk_full => '저장 공간이 부족하여 다운로드를 일시 정지했습니다.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '챕터 $count개를 대기열에 추가했습니다. 다운로드가 일시 정지되어 있습니다.',
      one: '챕터 1개를 대기열에 추가했습니다. 다운로드가 일시 정지되어 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String last_backup(String when) {
    return '마지막 백업: $when';
  }

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    return '현재 보관함에는 만화 $manga개, 애니메이션 $anime개, 소설 $novels개가 있습니다.';
  }

  @override
  String get device_sync_leave_message =>
      '이곳이나 그곳에서 아무것도 삭제되지 않습니다. 그동안 여기에서 삭제한 항목은 이 기기가 다시 참여하면 돌아옵니다.';

  @override
  String get download_video_quality => '동영상 화질';

  @override
  String get download_video_quality_subtitle =>
      '소스가 여러 동영상을 제공할 때 에피소드 다운로드에서 고르는 동영상입니다.';

  @override
  String get download_video_first => '소스의 첫 번째';

  @override
  String get download_video_best => '최고 화질';

  @override
  String get download_video_smallest => '최소 용량';

  @override
  String get keep_screen_on_while_downloading => '다운로드 중 화면 켜 두기';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'iPhone에서는 화면이 잠기면 곧 다운로드가 멈춥니다.';

  @override
  String get default_category => '기본 카테고리';

  @override
  String get default_category_description => '보관함에 작품을 추가할 때 넣을 카테고리';

  @override
  String get default_category_ask => '항상 묻기';

  @override
  String get default_category_none => '카테고리 없음';

  @override
  String added_to_category(String name) {
    return '$name에 추가했습니다';
  }

  @override
  String get change => '변경';

  @override
  String get mark_all_as_read => '모두 읽음으로 표시';

  @override
  String get marked_as_read => '읽음으로 표시했습니다';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '만화만',
      'anime': '애니메이션만',
      'other': '만화와 애니메이션만',
    });
    return '이 백업을 현재 보관함에 병합할지, $_temp0 덮어쓸지 선택하세요.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '만화를',
      'anime': '애니메이션을',
      'other': '만화와 애니메이션을',
    });
    return '현재 $_temp0 모두 삭제하고 이 백업으로 덮어씁니다. 나머지는 그대로입니다.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '만화를',
      'anime': '애니메이션을',
      'other': '만화와 애니메이션을',
    });
    return '$_temp0 덮어쓸 준비가 되었습니다';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '만화',
      'anime': '애니메이션',
      'other': '만화와 애니메이션',
    });
    return '이 작업은 현재 $_temp0 시리즈 $currentCount개를 삭제하고 백업에 있는 $backupCount개의 시리즈로 덮어씁니다. 로컬 도서를 포함해 나머지는 그대로입니다. 롤백을 통해서만 되돌릴 수 있습니다.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': '만화를',
      'anime': '애니메이션을',
      'other': '만화와 애니메이션을',
    });
    return '$_temp0 백업에 있는 $count개의 시리즈로 덮어썼습니다.';
  }

  @override
  String get skip_intro_length => '건너뛰기 길이';

  @override
  String get danmaku_delay => '탄막 시간 조정';

  @override
  String get danmaku_delay_hint =>
      '탄막이 너무 빠르면 +, 너무 늦으면 - 로 맞추세요. 이 작품에만 저장됩니다.';

  @override
  String get fullscreen_phone_info => '읽는 동안 시계와 배터리 표시를 숨깁니다.';
}
