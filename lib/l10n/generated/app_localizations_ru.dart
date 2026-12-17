// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get library => 'Библиотека';

  @override
  String get updates => 'Обновления';

  @override
  String get history => 'История';

  @override
  String get browse => 'Обзор';

  @override
  String get more => 'Еще';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'Открыть случайную запись';

  @override
  String get import => 'Импорт';

  @override
  String get filter => 'Фильтр';

  @override
  String get ignore_filters => 'Игнорировать фильтры';

  @override
  String get downloaded => 'Загружено';

  @override
  String get unread => 'Непрочитанное';

  @override
  String get unwatched => 'Непросмотренный';

  @override
  String get started => 'Начато';

  @override
  String get bookmarked => 'В закладках';

  @override
  String get sort => 'Сортировать';

  @override
  String get alphabetically => 'По алфавиту';

  @override
  String get last_read => 'Последнее чтение';

  @override
  String get last_watched => 'Последний просмотр';

  @override
  String get last_update_check => 'Последняя проверка обновлений';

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
          'Ты удаляешь все $count $entryTypePlural этого $mediaType из библиотеки.',
      one:
          'Ты удаляешь единственный $entryType этого $mediaType из библиотеки.',
    );
    return '$_temp0\nЭто также удалит весь $mediaType из твоей библиотеки.\n\nПримечание: Сами файлы удалены не будут.';
  }

  @override
  String get chapter => 'глава';

  @override
  String get episode => 'эпизод';

  @override
  String get unread_count => 'Количество непрочитанных';

  @override
  String get unwatched_count => 'Количество непросмотренных';

  @override
  String get latest_chapter => 'Последняя глава';

  @override
  String get latest_episode => 'Последний эпизод';

  @override
  String get date_added => 'Дата добавления';

  @override
  String get display => 'Отображение';

  @override
  String get display_mode => 'Режим отображения';

  @override
  String get compact_grid => 'Компактная сетка';

  @override
  String get compression_level => 'Уровень сжатия';

  @override
  String compression_info(Object level) {
    return 'Чем выше степень сжатия, тем меньше места занимает файл резервной копии, но используется больше ресурсов процессора. По умолчанию: $level';
  }

  @override
  String get comfortable_grid => 'Комфортная сетка';

  @override
  String get cover_only_grid => 'Только обложки';

  @override
  String get list => 'Список';

  @override
  String get badges => 'Значки';

  @override
  String get downloaded_chapters => 'Загруженные главы';

  @override
  String get downloaded_episodes => 'Загруженные эпизоды';

  @override
  String get language => 'Язык';

  @override
  String get local_source => 'Локальный источник';

  @override
  String get tabs => 'Вкладки';

  @override
  String get show_category_tabs => 'Показать вкладки категорий';

  @override
  String get show_numbers_of_items => 'Показать количество элементов';

  @override
  String get other => 'Другое';

  @override
  String get show_continue_reading_buttons =>
      'Показать кнопки продолжения чтения';

  @override
  String get show_continue_watching_buttons =>
      'Показать кнопки продолжения просмотра';

  @override
  String get empty_library => 'Пустая библиотека';

  @override
  String get search => 'Поиск';

  @override
  String get no_recent_updates => 'Нет недавних обновлений';

  @override
  String get remove_everything => 'Удалить все';

  @override
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'Это удалит дату чтения этой главы. Вы уверены?';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Отмена';

  @override
  String get remove => 'Удалить';

  @override
  String get last_used => 'Последнее использование';

  @override
  String get pinned => 'Закреплено';

  @override
  String get sources => 'Источники';

  @override
  String get install => 'Установить';

  @override
  String get update => 'Обновить';

  @override
  String get latest => 'Последнее';

  @override
  String get extensions => 'Расширения';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'Перенести';

  @override
  String get mass_migration_title => 'Массовая миграция';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'Предпросмотр элементов';

  @override
  String get mass_migration_destination_source => 'Исходный код назначения';

  @override
  String get mass_migration_no_library_items =>
      'Нет элементов библиотеки, доступных для массовой миграции.';

  @override
  String get mass_migration_no_destination_sources =>
      'Нет установленных источников назначения.';

  @override
  String get mass_migration_installed => 'Установлено';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Выберите источник назначения';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Поиск совпадений в $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Обработка элемента $current из $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Ожидание 2 секунд перед следующим элементом...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Ожидание 2 секунд перед следующей миграцией...';

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Найдено совпадений: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Нет совпадений: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Просмотр совпадений для $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Найдено совпадений: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Нет совпадений: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Выбрано для миграции: $count';
  }

  @override
  String get mass_migration_finish_review => 'Завершить просмотр';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Миграция выбранных элементов ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Миграция выбранных элементов в $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Элементы для миграции не выбраны.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Миграция элемента $current из $total';
  }

  @override
  String get mass_migration_complete => 'Массовая миграция завершена';

  @override
  String get mass_migration_complete_success_message =>
      'Все выбранные элементы были успешно обработаны.';

  @override
  String get mass_migration_complete_partial_message =>
      'Миграция завершена, но некоторые элементы все еще требуют ручного вмешательства.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Обработано';

  @override
  String get mass_migration_matched => 'Совпало';

  @override
  String get mass_migration_migrated => 'Перенесено';

  @override
  String get mass_migration_skipped => 'Пропущено';

  @override
  String get mass_migration_failed => 'Ошибка';

  @override
  String get mass_migration_failed_items => 'Проблемные элементы';

  @override
  String get mass_migration_exit => 'Выйти из массовой миграции';

  @override
  String get mass_migration_no_destination_match =>
      'Совпадений в источнике назначения не найдено';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'Запрос: $query';
  }

  @override
  String get mass_migration_skip => 'Пропустить';

  @override
  String get mass_migration_loading => 'Загрузка...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'Выбрать другой результат';

  @override
  String get mass_migration_source_chapters => 'Главы источника';

  @override
  String get mass_migration_destination_chapters => 'Главы назначения';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count глав',
      many: '$count глав',
      few: '$count главы',
      one: '$count глава',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count глав источника',
      many: '$count глав источника',
      few: '$count главы источника',
      one: '$count глава источника',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count глав назначения',
      many: '$count глав назначения',
      few: '$count главы назначения',
      one: '$count глава назначения',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'Главы не найдены.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'И еще $count...';
  }

  @override
  String get mass_migration_unknown_title => 'Неизвестное название';

  @override
  String get mass_migration_unknown_match => 'Неизвестное совпадение';

  @override
  String get mass_migration_unknown_source => 'Неизвестный источник';

  @override
  String get mass_migration_unknown_chapter => 'Неизвестная глава';

  @override
  String get migrate_confirm => 'Перенести на другой источник';

  @override
  String get clean_database => 'Очистить базу данных';

  @override
  String cleaned_database(num x) {
    return 'База данных очищена! Удалено $x записей';
  }

  @override
  String get clean_database_desc =>
      'Это удалит все элементы, которые не добавлены в библиотеку!';

  @override
  String get incognito_mode => 'Инкогнито режим';

  @override
  String get incognito_mode_description => 'Пауза в истории чтения';

  @override
  String get downloaded_only => 'Только загруженные';

  @override
  String get downloaded_only_description =>
      'Показывать только загруженные записи в вашей библиотеке';

  @override
  String get download_queue => 'Очередь загрузки';

  @override
  String get categories => 'Категории';

  @override
  String get statistics => 'Статистика';

  @override
  String get settings => 'Настройки';

  @override
  String get about => 'О приложении';

  @override
  String get open_source_licenses => 'Лицензии открытого ПО';

  @override
  String get open_source_licenses_subtitle =>
      'Пакеты, на которых построен Mangayomi, и их лицензии';

  @override
  String get open_source_licenses_empty => 'Информация о лицензиях недоступна.';

  @override
  String get help => 'Помощь';

  @override
  String get no_downloads => 'Нет загрузок';

  @override
  String get edit_categories => 'Изменить категории';

  @override
  String get add => 'Добавить';

  @override
  String get add_category => 'Добавить категорию';

  @override
  String get name => 'Имя';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      'Категория с этим именем уже существует!';

  @override
  String get delete_category => 'Удалить категорию';

  @override
  String delete_category_msg(Object name) {
    return 'Вы хотите удалить категорию $name?';
  }

  @override
  String get rename_category => 'Переименовать категорию';

  @override
  String get general => 'Общее';

  @override
  String get app_language => 'Язык приложения';

  @override
  String get default_subtitle_language => 'Язык субтитров по умолчанию';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get theme => 'Тема';

  @override
  String get dark_mode => 'Темный режим';

  @override
  String get follow_system_theme => 'Следовать системной теме';

  @override
  String get on => 'Включено';

  @override
  String get off => 'Выключено';

  @override
  String get pure_black_dark_mode => 'Чисто черный темный режим';

  @override
  String get tint_surfaces_with_palette => 'Окрашивать поверхности палитрой';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Окрашивает фоны, карточки и панели в выбранную палитру, как раньше. Если выключено, они остаются нейтральными, а палитра окрашивает только акцент.';

  @override
  String get timestamp => 'Временная метка';

  @override
  String get relative_timestamp => 'Относительная временная метка';

  @override
  String get relative_timestamp_short => 'Краткая (Сегодня, Вчера)';

  @override
  String get relative_timestamp_long => 'Длинная (Краткая+, n дней назад)';

  @override
  String get date_format => 'Формат даты';

  @override
  String get reader => 'Читатель';

  @override
  String get refresh => 'Обновить';

  @override
  String get reader_subtitle => 'Режим чтения, отображение, навигация';

  @override
  String get default_reading_mode => 'Режим чтения по умолчанию';

  @override
  String get reading_mode_vertical => 'Вертикальный';

  @override
  String get reading_mode_left_to_right => 'Слева направо';

  @override
  String get reading_mode_right_to_left => 'Справа налево';

  @override
  String get reading_mode_vertical_continuous => 'Вертикальный непрерывный';

  @override
  String get reading_mode_webtoon => 'Вебтун';

  @override
  String get double_tap_animation_speed => 'Скорость анимации двойного касания';

  @override
  String get normal => 'Обычная';

  @override
  String get fast => 'Быстрая';

  @override
  String get no_animation => 'Без анимации';

  @override
  String get animate_page_transitions =>
      'Анимированные переходы между страницами';

  @override
  String get crop_borders => 'Обрезать края';

  @override
  String get downloads => 'Загрузки';

  @override
  String get download_location => 'Место загрузки';

  @override
  String get custom_location => 'Пользовательское место';

  @override
  String get only_on_wifi => 'Только по Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Сохранить как архив CBZ';

  @override
  String get delete_download_after_reading => 'Удалять загрузку после чтения';

  @override
  String get delete_after_reading_slot => 'Какую главу удалять';

  @override
  String get delete_after_reading_last => 'Только что прочитанная глава';

  @override
  String delete_after_reading_nth(int n) {
    return 'На $n глав назад';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Сохранение нескольких прочитанных глав позволяет возвращаться к ним без интернета.';

  @override
  String get delete_bookmarked_after_reading =>
      'Также удалять главы из закладок';

  @override
  String get auto_download => 'Автозагрузка';

  @override
  String get download_new_chapters => 'Загружать новые главы';

  @override
  String get download_new_chapters_subtitle =>
      'После обновления библиотеки ставить в очередь новые непрочитанные главы серий, которые уже есть в библиотеке.';

  @override
  String get download_new_chapters_included => 'Только эти категории';

  @override
  String get download_new_chapters_excluded => 'Кроме этих категорий';

  @override
  String get download_new_chapters_all_categories => 'Все категории';

  @override
  String get download_ahead => 'Загружать вперед во время чтения';

  @override
  String get download_ahead_subtitle =>
      'Во время чтения загруженной главы серии из библиотеки загружать следующие непрочитанные главы.';

  @override
  String download_ahead_count(int n) {
    return 'Следующие $n глав';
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
  String get concurrent_downloads => 'Одновременные загрузки';

  @override
  String get only_include_pinned_sources =>
      'Включать только закрепленные источники';

  @override
  String get nsfw_sources => 'Источники NSFW (+18)';

  @override
  String get nsfw_sources_show =>
      'Показывать в списках источников и расширений';

  @override
  String get nsfw_sources_info =>
      'Это не предотвращает появление контента NSFW (18+) в приложении от неофициальных или неправильно помеченных расширений';

  @override
  String get version => 'Версия';

  @override
  String get check_for_update => 'Проверить обновления';

  @override
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'Включить ведение журнала';

  @override
  String get share_app_logs => 'Поделиться журналами приложения';

  @override
  String get no_app_logs => 'Файл log.txt недоступен!';

  @override
  String get failed => 'Не удалось!';

  @override
  String n_days_ago(Object days) {
    return '$days дней назад';
  }

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get a_week_ago => 'Неделю назад';

  @override
  String get next_week => 'На следующей неделе';

  @override
  String get add_to_library => 'Добавить в библиотеку';

  @override
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

  @override
  String get completed => 'Завершено';

  @override
  String get ongoing => 'В процессе';

  @override
  String get on_hiatus => 'На паузе';

  @override
  String get canceled => 'Отменено';

  @override
  String get publishing_finished => 'Публикация завершена';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get error => 'Ошибка';

  @override
  String error_with_message(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get no_pages_available => 'Ошибка: нет доступных страниц';

  @override
  String get set_categories => 'Установить категории';

  @override
  String get edit => 'Редактировать';

  @override
  String get in_library => 'В библиотеке';

  @override
  String get filter_scanlator_groups => 'Фильтр групп переводчиков';

  @override
  String get reset => 'Сброс';

  @override
  String get by_chapter_number => 'По номеру главы';

  @override
  String get by_episode_number => 'По номеру эпизода';

  @override
  String get by_upload_date => 'По дате загрузки';

  @override
  String get source_title => 'Название источника';

  @override
  String get create_extension => 'Создать расширение';

  @override
  String get developer_mode => 'Режим разработчика';

  @override
  String get developer_mode_subtitle =>
      'Показывать инструменты разработчика расширений (создание расширения, редактирование кода)';

  @override
  String get choose_extension_language => 'Выберите язык расширения';

  @override
  String get lang => 'Язык';

  @override
  String get base_url => 'Базовый URL';

  @override
  String get api_url_optional => 'URL API (необязательно)';

  @override
  String get icon_url => 'URL значка';

  @override
  String get source_icon_url => 'URL значка источника';

  @override
  String get notes => 'Примечания';

  @override
  String get extension_name_example => 'напр.: myAnime';

  @override
  String get language_code_example => 'напр.: ru';

  @override
  String get base_url_example => 'напр.: https://example.com';

  @override
  String get api_url_example => 'напр.: https://api.example.com';

  @override
  String get extension_notes_example =>
      'напр.: для этого расширения требуется вход';

  @override
  String get type => 'Тип';

  @override
  String get target => 'Цель';

  @override
  String get source_type_single => 'одиночный';

  @override
  String get source_type_multi => 'множественный';

  @override
  String get source_type_torrent => 'торрент';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js =>
      'Скомпилированный JS LNReader';

  @override
  String get source_created_successfully => 'Источник успешно создан';

  @override
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'Источник уже существует';

  @override
  String get error_when_creating_source => 'Ошибка при создании источника';

  @override
  String get error_when_updating_source => 'Error when updating source';

  @override
  String get cookies_deleted => 'Файлы cookie удалены!';

  @override
  String get delete_all_cookies => 'Удалить все cookie';

  @override
  String get chapter_number => 'Номер главы';

  @override
  String get episode_number => 'Номер эпизода';

  @override
  String get share => 'Поделиться';

  @override
  String n_chapters(num n) {
    return '$n глав';
  }

  @override
  String missing_chapters(num count) {
    return 'Отсутствует глав: $count';
  }

  @override
  String get no_description => 'Нет описания';

  @override
  String get resume => 'Продолжить';

  @override
  String get read => 'Читать';

  @override
  String get watch => 'Смотреть';

  @override
  String get popular => 'Популярное';

  @override
  String get open_in_browser => 'Открыть в браузере';

  @override
  String get clear_cookie => 'Очистить cookie';

  @override
  String get show_page_number => 'Показать номер страницы';

  @override
  String get from_library => 'Из библиотеки';

  @override
  String get downloaded_chapter => 'Загруженная глава';

  @override
  String page(Object page) {
    return 'Страница $page';
  }

  @override
  String get global_search => 'Глобальный поиск';

  @override
  String get color_blend_level => 'Уровень смешивания цветов';

  @override
  String current(Object char) {
    return 'Текущий $char';
  }

  @override
  String finished(Object char) {
    return 'Завершенный $char';
  }

  @override
  String next(Object char) {
    return 'Следующий $char';
  }

  @override
  String previous(Object char) {
    return 'Предыдущий $char';
  }

  @override
  String get no_result => 'Нет результатов';

  @override
  String get send => 'Отправить';

  @override
  String get delete => 'Удалить';

  @override
  String get start_downloading => 'Начать загрузку сейчас';

  @override
  String get retry => 'Повторить';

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
  String get add_chapters => 'Добавить главы';

  @override
  String get delete_chapters => 'Удалить главу?';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'По умолчанию';

  @override
  String get total_chapters => 'Всего глав';

  @override
  String get total_episodes => 'Общее количество эпизодов';

  @override
  String get import_local_file => 'Импортировать локальный файл';

  @override
  String get import_files => 'Файлы';

  @override
  String get split_epub_chapters => 'Разделить на главы';

  @override
  String get split_epub_chapters_description =>
      'Импортировать каждую главу EPUB как отдельную запись';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'Недавно ничего не читалось';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

  @override
  String get status => 'Статус';

  @override
  String get not_started => 'Не начато';

  @override
  String get score => 'Оценка';

  @override
  String get start_date => 'Дата начала';

  @override
  String get finish_date => 'Дата окончания';

  @override
  String get reading => 'Чтение';

  @override
  String get on_hold => 'На паузе';

  @override
  String get dropped => 'Брошено';

  @override
  String get plan_to_read => 'Планирую прочитать';

  @override
  String get re_reading => 'Перечитывание';

  @override
  String get chapters => 'Главы';

  @override
  String get add_tracker => 'Добавить трекер';

  @override
  String get one_tracker => '1 трекер';

  @override
  String n_tracker(Object n) {
    return '$n трекеров';
  }

  @override
  String get tracking => 'Отслеживание';

  @override
  String get syncing => 'Синхронизация';

  @override
  String get sync_logged => 'Вход выполнен успешно';

  @override
  String get syncing_subtitle =>
      'Синхронизируйте свой прогресс на нескольких устройствах через собственный сервер.';

  @override
  String get last_sync => 'Последняя синхронизация: ';

  @override
  String get sync_login_browser => 'Войти через браузер';

  @override
  String get sync_server => 'Адрес сервера синхронизации';

  @override
  String get sync_starting => 'Начало синхронизации...';

  @override
  String get sync_finished => 'Синхронизация завершена';

  @override
  String get sync_failed => 'Не удалось синхронизировать';

  @override
  String get sync_restore_in_progress =>
      'Синхронизация пропущена — идет восстановление';

  @override
  String sync_progress_percent(Object percent) {
    return 'Синхронизация… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Синхронизация…';

  @override
  String get sync_button_sync => 'Синхронизировать прогресс';

  @override
  String get sync_button_upload => 'Только выгрузить';

  @override
  String get sync_button_upload_info =>
      'Эта операция полностью заменит удаленные данные локальными данными!';

  @override
  String get sync_button_download => 'Только загрузить';

  @override
  String get sync_button_download_info =>
      'Эта операция полностью заменит локальные данные удаленными данными!';

  @override
  String get sync_status_not_configured => 'Не подключено';

  @override
  String get sync_status_checking => 'Проверка соединения...';

  @override
  String get sync_status_connected => 'Подключено';

  @override
  String get sync_status_unauthorized => 'Сессия истекла, войдите снова';

  @override
  String get sync_status_unreachable => 'Сервер недоступен';

  @override
  String get sync_section_general => 'Общие';

  @override
  String get sync_on => 'Включить синхронизацию';

  @override
  String get sync_auto => 'Автосинхронизация';

  @override
  String get sync_auto_warning =>
      'Автосинхронизация в настоящее время является экспериментальной функцией!';

  @override
  String get sync_auto_off => 'Выключено';

  @override
  String get sync_auto_5_minutes => 'Каждые 5 минут';

  @override
  String get sync_auto_10_minutes => 'Каждые 10 минут';

  @override
  String get sync_auto_30_minutes => 'Каждые 30 минут';

  @override
  String get sync_auto_1_hour => 'Каждый час';

  @override
  String get sync_auto_3_hours => 'Каждые 3 часа';

  @override
  String get sync_auto_6_hours => 'Каждые 6 часов';

  @override
  String get sync_auto_12_hours => 'Каждые 12 часов';

  @override
  String get dialog_confirm => 'Подтвердить';

  @override
  String get description => 'Описание';

  @override
  String get reorder_navigation => 'Настроить навигацию';

  @override
  String get reorder_navigation_description =>
      'Перестройте и настройте каждую навигацию в соответствии с вашими потребностями.';

  @override
  String get floating_navigation_bar => 'Плавающая панель навигации';

  @override
  String get floating_navigation_bar_description =>
      'Плавающая капсула вместо обычной закреплённой панели навигации.';

  @override
  String get show_updates_badge => 'Показывать значок на иконке обновлений';

  @override
  String get show_updates_badge_description =>
      'Считает главы, найденные с момента последнего открытия раздела обновлений.';

  @override
  String get full_screen_player => 'Использовать полноэкранный режим';

  @override
  String get full_screen_player_info =>
      'Автоматически использовать полноэкранный режим при воспроизведении видео.';

  @override
  String episode_progress(Object n) {
    return 'Прогресс: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n эпизодов';
  }

  @override
  String missing_episodes(num count) {
    return 'Отсутствует эпизодов: $count';
  }

  @override
  String get manga_sources => 'Источники манги';

  @override
  String get anime_sources => 'Источники аниме';

  @override
  String get novel_sources => 'Источники романов';

  @override
  String get anime_extensions => 'Расширения аниме';

  @override
  String get manga_extensions => 'Расширения манги';

  @override
  String get novel_extensions => 'Расширения для романов';

  @override
  String get extension_settings => 'Настройки расширения';

  @override
  String get anime => 'Аниме';

  @override
  String get manga => 'Манга';

  @override
  String get novel => 'Роман';

  @override
  String get library_no_category_exist => 'У вас еще нет категорий';

  @override
  String get watching => 'Смотрят';

  @override
  String get plan_to_watch => 'Планируют смотреть';

  @override
  String get re_watching => 'Пересмотр';

  @override
  String get episodes => 'Эпизоды';

  @override
  String get download => 'Скачать';

  @override
  String get new_update_available => 'Доступно новое обновление';

  @override
  String get searching_for_updates => 'Поиск обновлений...';

  @override
  String get no_new_updates_available => 'Новых обновлений нет';

  @override
  String get uninstall => 'Удалить';

  @override
  String uninstall_extension(Object ext) {
    return 'Удалить расширение $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Дважды коснитесь для поиска по всем $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Подсказка о поиске двойным касанием';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Показывать подсказку во вкладках Манга/Аниме/Новеллы о том, что двойное нажатие открывает глобальный поиск.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" уже в вашей библиотеке из $source.';
  }

  @override
  String get add_anyway => 'Всё равно добавить';

  @override
  String get extension_detail => 'Подробности расширения';

  @override
  String get scale_type => 'Тип масштабирования';

  @override
  String get scale_type_fit_screen => 'По размеру экрана';

  @override
  String get scale_type_stretch => 'Растягивание';

  @override
  String get scale_type_fit_width => 'По ширине';

  @override
  String get scale_type_fit_height => 'По высоте';

  @override
  String get scale_type_original_size => 'Оригинальный размер';

  @override
  String get scale_type_smart_fit => 'Умное подгонка';

  @override
  String get page_preload_amount => 'Количество предзагружаемых страниц';

  @override
  String get page_preload_amount_subtitle =>
      'Количество страниц для предварительной загрузки при чтении. Большие значения обеспечивают более плавное чтение, но требуют больше кэша и сетевого трафика.';

  @override
  String get image_loading_error => 'Это изображение не удалось загрузить';

  @override
  String get add_episodes => 'Добавить эпизоды';

  @override
  String get video_quality => 'Качество';

  @override
  String get video_subtitle => 'Субтитры';

  @override
  String get check_for_extension_updates => 'Проверить обновления расширений';

  @override
  String get auto_extensions_updates => 'Автоматические обновления расширений';

  @override
  String get auto_extensions_updates_subtitle =>
      'Автоматически обновлять расширение при появлении новой версии.';

  @override
  String get check_for_app_updates =>
      'Проверять обновления приложения при запуске';

  @override
  String get reading_mode => 'Режим чтения';

  @override
  String get custom_filter => 'Пользовательский фильтр';

  @override
  String get background_color => 'Цвет фона';

  @override
  String get white => 'Белый';

  @override
  String get black => 'Черный';

  @override
  String get grey => 'Серый';

  @override
  String get automaic => 'Автоматический';

  @override
  String get load_more => 'Загрузить еще';

  @override
  String get cancel_all_for_this_series => 'Отменить все для этой серии';

  @override
  String get move_to_top => 'Переместить в начало';

  @override
  String get move_series_to_top => 'Переместить серию в начало';

  @override
  String get move_to_bottom => 'Переместить в конец';

  @override
  String get move_series_to_bottom => 'Переместить серию в конец';

  @override
  String get login => 'Вход';

  @override
  String login_into(Object tracker) {
    return 'Войти в $tracker';
  }

  @override
  String get email_adress => 'Адрес электронной почты';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

  @override
  String get password => 'Пароль';

  @override
  String log_out_from(Object tracker) {
    return 'Выйти из $tracker?';
  }

  @override
  String get log_out => 'Выйти';

  @override
  String get update_pending => 'Ожидается обновление';

  @override
  String get update_all => 'Обновить все';

  @override
  String get backup_and_restore => 'Резервное копирование и восстановление';

  @override
  String get create_backup => 'Создать резервную копию';

  @override
  String get restore_backup => 'Восстановить из резервной копии';

  @override
  String get encrypt_backups => 'Шифровать резервные копии';

  @override
  String get encrypt_backups_info =>
      'Защитить резервные копии паролем с использованием шифрования AES';

  @override
  String get no_secure_storage => 'Безопасное хранилище не найдено';

  @override
  String get no_keyring_warning =>
      'В системе нет службы связки ключей (напр. gnome-keyring или kwallet в Linux), пароль не может быть сохранен безопасно.\n\nСохранить в незашифрованном виде в базе данных приложения?';

  @override
  String get enter_backup_password => 'Введите пароль резервной копии';

  @override
  String get incorrect_password_try_again =>
      'Неверный пароль, попробуйте еще раз.';

  @override
  String get set_backup_password => 'Установить пароль резервной копии';

  @override
  String get confirm_password => 'Подтвердите пароль';

  @override
  String get passwords_do_not_match => 'Пароли не совпадают';

  @override
  String get password_required_to_restore =>
      'Для восстановления резервной копии требуется пароль.';

  @override
  String get backup_frequency => 'Частота создания резервных копий';

  @override
  String get backup_location => 'Место хранения резервных копий';

  @override
  String get backup_and_restore_warning_info =>
      'Следует хранить копии резервных копий в других местах';

  @override
  String get library_entries => 'Записи библиотеки';

  @override
  String get chapters_and_episode => 'Главы и эпизоды';

  @override
  String get every_6_hours => 'Каждые 6 часов';

  @override
  String get every_12_hours => 'Каждые 12 часов';

  @override
  String get daily => 'Ежедневно';

  @override
  String get every_2_days => 'Каждые 2 дня';

  @override
  String get weekly => 'Еженедельно';

  @override
  String get restore_backup_warning_title =>
      'Восстановление резервной копии перезапишет все существующие данные.\n\nПродолжить восстановление?';

  @override
  String get restore_sync_question_title => 'Синхронизировать восстановление?';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Да, синхронизировать';

  @override
  String get restore_sync_disabled_question_title => 'Синхронизация отключена';

  @override
  String get restore_sync_disabled_question_message =>
      'Синхронизация выключена. Включить ее и загрузить восстановленные данные на сервер?';

  @override
  String get restore_sync_question_reenable =>
      'Да, включить и синхронизировать';

  @override
  String get restore_sync_question_keep_disabled => 'Оставить отключенной';

  @override
  String get restore_sync_uploading =>
      'Синхронизация восстановленных данных с сервером…';

  @override
  String get restore_sync_upload_success =>
      'Восстановленные данные синхронизированы с сервером';

  @override
  String get services => 'Сервисы';

  @override
  String get tracking_warning_info =>
      'Односторонняя синхронизация для обновления прогресса чтения в службах отслеживания. Настройте отслеживание для отдельных записей из их кнопки отслеживания.';

  @override
  String get use_page_tap_zones => 'Использовать зоны касания страницы';

  @override
  String get manage_trackers => 'Управление трекерами';

  @override
  String get restore => 'Восстановить';

  @override
  String get backups => 'Резервные копии';

  @override
  String get by_scanlator => 'По сканлейтору';

  @override
  String get by_name => 'По имени';

  @override
  String get installed => 'Установлено';

  @override
  String get auto_scroll => 'Автопрокрутка';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'Аудио';

  @override
  String get video_audio_info =>
      'Предпочитаемые языки, коррекция высоты тона, аудиоканалы';

  @override
  String get player => 'Плеер';

  @override
  String get markEpisodeAsSeenSetting =>
      'В какой момент отметить эпизод как просмотренный';

  @override
  String get mark_duplicate_chapters_read =>
      'Отметить повторяющиеся номера глав как прочитанные';

  @override
  String get skip_read_chapters => 'Пропускать прочитанные главы';

  @override
  String get skip_read_chapters_subtitle =>
      'Переход к следующей и предыдущей главе пропускает уже прочитанные.';

  @override
  String get skip_filtered_chapters => 'Пропускать отфильтрованные главы';

  @override
  String get skip_duplicate_chapters => 'Пропускать дубликаты глав';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Читать одну копию каждой главы с одним номером, по возможности от той же группы переводчиков.';

  @override
  String get default_skip_intro_length =>
      'Стандартная длина пропуска вступления';

  @override
  String get default_playback_speed_length =>
      'Стандартная длина скорости воспроизведения';

  @override
  String get updateProgressAfterReading => 'Обновить прогресс после чтения';

  @override
  String get no_sources_installed => 'Источники не установлены!';

  @override
  String get show_extensions => 'Показать расширения';

  @override
  String get default_skip_forward_skip_length =>
      'Длина пропуска вперед по умолчанию';

  @override
  String get enable_auto_skip => 'Включить автоматическое пропускание';

  @override
  String get aniskip_button_timeout => 'Тайм-аут кнопки';

  @override
  String get skip_opening => 'Пропустить вступление';

  @override
  String get skip_ending => 'Пропустить концовку';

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
  String get fullscreen => 'Полноэкранный режим';

  @override
  String get fullscreen_wayland_info =>
      'В Wayland не применяется при открытии: перевод окна в полноэкранный режим может заморозить приложение (ошибка Flutter).';

  @override
  String get update_library => 'Обновить библиотеку';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'Обновление библиотеки ($cur / $max) - Не удалось: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

  @override
  String get next_chapter => 'Следующая глава';

  @override
  String get next_5_chapters => 'Следующие 5 глав';

  @override
  String get next_10_chapters => 'Следующие 10 глав';

  @override
  String get next_25_chapters => 'Следующие 25 глав';

  @override
  String get all_chapters => 'Все главы';

  @override
  String get next_episode => 'Следующий эпизод';

  @override
  String get next_5_episodes => 'Следующие 5 эпизодов';

  @override
  String get next_10_episodes => 'Следующие 10 эпизодов';

  @override
  String get next_25_episodes => 'Следующие 25 эпизодов';

  @override
  String get all_episodes => 'Все эпизоды';

  @override
  String get cover_saved => 'Обложка сохранена';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'Установить как обложку';

  @override
  String get use_this_as_cover_art => 'Использовать это как обложку?';

  @override
  String get save => 'Сохранить';

  @override
  String get picture_saved => 'Изображение сохранено';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'Обложка обновлена';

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
  String get include_subtitles => 'Включить субтитры';

  @override
  String get blend_mode_default => 'По умолчанию';

  @override
  String get blend_mode_multiply => 'Умножение';

  @override
  String get blend_mode_screen => 'Экран';

  @override
  String get blend_mode_overlay => 'Наложение';

  @override
  String get blend_mode_colorDodge => 'Увеличение яркости';

  @override
  String get blend_mode_lighten => 'Осветление';

  @override
  String get blend_mode_colorBurn => 'Уменьшение яркости';

  @override
  String get blend_mode_darken => 'Затемнение';

  @override
  String get blend_mode_difference => 'Разность';

  @override
  String get blend_mode_saturation => 'Насыщенность';

  @override
  String get blend_mode_softLight => 'Мягкое свечение';

  @override
  String get blend_mode_plus => 'Плюс';

  @override
  String get blend_mode_exclusion => 'Исключение';

  @override
  String get custom_color_filter => 'Пользовательский цветной фильтр';

  @override
  String get color_filter_blend_mode => 'Режим смешивания цветового фильтра';

  @override
  String get enable_all => 'Включить все';

  @override
  String get disable_all => 'Отключить все';

  @override
  String get font => 'Шрифт';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'Цвет';

  @override
  String get font_size => 'Размер шрифта';

  @override
  String get text => 'Текст';

  @override
  String get border => 'Граница';

  @override
  String get background => 'Фон';

  @override
  String get no_subtite_warning_message =>
      'Не имеет эффекта, потому что в этом видео нет субтитров';

  @override
  String get grid_size => 'Размер сетки';

  @override
  String n_per_row(Object n) {
    return '$n в ряд';
  }

  @override
  String get horizontal_continious => 'Горизонтальное непрерывное';

  @override
  String get edit_code => 'Редактировать код';

  @override
  String get subtitles_on_by_default => 'Включать субтитры';

  @override
  String get subtitles_on_by_default_info =>
      'Если выключено, эпизоды начинаются без субтитров, пока вы не выберете дорожку.';

  @override
  String get use_libass => 'Включить libass';

  @override
  String get use_libass_info =>
      'Используйте рендеринг субтитров на основе libass для нативного бэкенда.';

  @override
  String get override_ass_subtitles => 'Использовать мой стиль субтитров';

  @override
  String get override_ass_subtitles_info =>
      'Применяет ваш размер и цвета ко всем субтитрам, включая ASS. Если выключено, субтитры используют стиль по умолчанию';

  @override
  String get torrent_stream => 'Торрент-стрим';

  @override
  String get add_torrent => 'Добавить торрент';

  @override
  String get enter_torrent_hint_text =>
      'Введите magnet-ссылку или URL торрент-файла';

  @override
  String get torrent_url => 'URL торрента';

  @override
  String get or => 'ИЛИ';

  @override
  String get advanced => 'Продвинутые';

  @override
  String get advanced_info => 'Конфигурация mpv';

  @override
  String n_hour_ago(Object hour) {
    return '$hour час назад';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours часов назад';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute минуту назад';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes минут назад';
  }

  @override
  String n_day_ago(Object day) {
    return '$day день назад';
  }

  @override
  String get now => 'сейчас';

  @override
  String library_last_updated(Object lastUpdated) {
    return 'Библиотека обновлена: $lastUpdated';
  }

  @override
  String get data_and_storage => 'Данные и хранилище';

  @override
  String get download_location_info => 'Используется для скачивания глав';

  @override
  String get storage => 'Хранилище';

  @override
  String get clear_chapter_and_episode_cache => 'Очистить кэш глав и эпизодов';

  @override
  String get cache_cleared => 'Кэш очищен';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Очистить кэш глав/эпизодов при запуске приложения';

  @override
  String get app_settings => 'Настройки приложения';

  @override
  String get sources_settings => 'Настройки источников';

  @override
  String get include_sensitive_settings =>
      'Включить чувствительные настройки (например, токены для входа в трекер)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'Создать';

  @override
  String get downloads_are_limited_to_wifi =>
      'Загрузки ограничены только Wi-Fi';

  @override
  String get recommendations => 'Рекомендации';

  @override
  String get manga_extensions_repo => 'Репозиторий расширений манги';

  @override
  String get anime_extensions_repo => 'Репозиторий расширений аниме';

  @override
  String get novel_extensions_repo => 'Репозиторий расширений новелл';

  @override
  String get android_proxy_server =>
      'Прокси-сервер Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Получить сервер синхронизации здесь';

  @override
  String get undefined => 'Не определено';

  @override
  String get empty_extensions_repo => 'У вас здесь нет URL-адресов репозитория';

  @override
  String get add_extensions_repo => 'Добавить URL репозитория';

  @override
  String get remove_extensions_repo => 'Удалить URL репозитория';

  @override
  String get manage_manga_repo_urls =>
      'Управление URL-адресами репозитория манги';

  @override
  String get manage_anime_repo_urls =>
      'Управление URL-адресами репозитория аниме';

  @override
  String get manage_novel_repo_urls =>
      'Управление URL-адресами репозитория новелл';

  @override
  String get url_cannot_be_empty => 'URL не может быть пустым';

  @override
  String get repo_url => 'URL репозитория';

  @override
  String get invalid_url_format => 'Неверный формат URL';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'Очистить все источники';

  @override
  String get clear_all_sources_msg =>
      'Это полностью очистит все источники приложения.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

  @override
  String get sources_cleared => 'Источники очищены!';

  @override
  String get repo_added => 'Репозиторий источников добавлен!';

  @override
  String get repo_already_exists => 'Репозиторий уже существует!';

  @override
  String get add_repo => 'Добавить репозиторий?';

  @override
  String get add_repo_sources_to_add => 'Будут добавлены списки расширений:';

  @override
  String get add_repo_warning =>
      'Расширения из этих репозиториев выполняются внутри приложения. Добавляйте только репозитории, которым доверяете.';

  @override
  String get genre_search_library => 'Поиск жанра в библиотеке';

  @override
  String get genre_search_source => 'Просмотр в источнике';

  @override
  String get source_not_added => 'Источник не установлен!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Загрузить свои собственные субтитры...';

  @override
  String get search_subtitles => 'Искать субтитры онлайн...';

  @override
  String extension_notes(Object notes) {
    return 'Примечания: $notes';
  }

  @override
  String get unsupported_repo =>
      'Этот репозиторий не является поддерживаемым индексом расширений.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'Конец главы';

  @override
  String get chapter_completed => 'Глава завершена';

  @override
  String get continue_to_next_chapter =>
      'Продолжайте прокручивать, чтобы прочитать следующую главу';

  @override
  String get no_next_chapter => 'Нет следующей главы';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'Вы закончили чтение';

  @override
  String get return_to_the_list_of_chapters => 'Вернуться к списку глав';

  @override
  String get hwdec => 'Аппаратный декодер';

  @override
  String get enable_hardware_accel => 'Аппаратное ускорение';

  @override
  String get enable_hardware_accel_info =>
      'Включите/выключите, если возникают ошибки или сбои';

  @override
  String get track_library_navigate =>
      'Перейти к существующей локальной записи';

  @override
  String get track_library_add => 'Добавить в локальную библиотеку';

  @override
  String get track_library_add_confirm =>
      'Добавить отслеживаемый элемент в локальную библиотеку';

  @override
  String get track_library_not_logged =>
      'Войдите в соответствующий трекер, чтобы использовать эту функцию!';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

  @override
  String get track_library_switch => 'Переключиться на другой трекер';

  @override
  String get go_back => 'Назад';

  @override
  String get enable_discord_rpc => 'Включить Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Скрыть Discord RPC в режиме Инкогнито';

  @override
  String get rpc_show_reading_watching_progress =>
      'Показывать текущую главу в Discord (требуется перезапуск)';

  @override
  String get rpc_show_title => 'Показывать текущий заголовок в Discord';

  @override
  String get rpc_show_cover_image =>
      'Показывать текущее изображение обложки в Discord';

  @override
  String get enable_mpv => 'Включить шейдеры / скрипты mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'Поддерживает скрипты .js в mpv/scripts/';

  @override
  String get mpv_redownload => 'Перезагрузить файлы конфигурации mpv';

  @override
  String get mpv_redownload_info =>
      'Заменяет старые файлы конфигурации на новые!';

  @override
  String get mpv_download =>
      'Требуются файлы конфигурации MPV!\nЗагрузить сейчас?';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'Пользовательские кнопки';

  @override
  String get custom_buttons_info =>
      'Выполнить код lua с пользовательскими кнопками';

  @override
  String get custom_buttons_edit => 'Редактировать пользовательские кнопки';

  @override
  String get custom_buttons_add => 'Добавить пользовательскую кнопку';

  @override
  String get custom_buttons_added => 'Пользовательская кнопка добавлена!';

  @override
  String get custom_buttons_delete => 'Удалить пользовательскую кнопку';

  @override
  String get custom_buttons_text => 'Текст кнопки';

  @override
  String get custom_buttons_text_req => 'Требуется текст кнопки';

  @override
  String get custom_buttons_js_code => 'Код lua';

  @override
  String get custom_buttons_js_code_req => 'Требуется код lua';

  @override
  String get custom_buttons_js_code_long => 'Код lua (при долгом нажатии)';

  @override
  String get custom_buttons_startup => 'Код lua (при запуске)';

  @override
  String get custom_buttons_add_warning =>
      'Эта кнопка выполняет код Lua ниже в видеоплеере, а он может получить доступ к вашим файлам и запускать программы. Добавляйте её, только если доверяете источнику этой ссылки.';

  @override
  String get decoder => 'Декодер';

  @override
  String get decoder_info =>
      'Аппаратное декодирование, формат пикселей, устранение полос';

  @override
  String get enable_gpu_next => 'Включить gpu-next (только Android)';

  @override
  String get enable_gpu_next_info => 'Новый движок рендеринга видео';

  @override
  String get debanding => 'Устранение полос';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'Использовать формат пикселей YUV420P';

  @override
  String get use_yuv420p_info =>
      'Может исправить черные экраны на некоторых видеокодеках, также может улучшить производительность за счет качества';

  @override
  String get audio_preferred_languages => 'Предпочитаемые языки';

  @override
  String get audio_preferred_languages_info =>
      'Аудиоязык(и) для выбора по умолчанию на видео с несколькими аудиопотоками, 2/3-буквенные коды языков (например: ru, en, de). Несколько значений могут быть разделены запятой.';

  @override
  String get enable_audio_pitch_correction =>
      'Включить коррекцию высоты тона аудио';

  @override
  String get enable_audio_pitch_correction_info =>
      'Предотвращает высокий тон аудио на более высоких скоростях и низкий на более низких скоростях';

  @override
  String get audio_channels => 'Аудиоканалы';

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
  String get volume_boost_cap => 'Предел усиления громкости';

  @override
  String get internal_player => 'Внутренний плеер';

  @override
  String get internal_player_info =>
      'Прогресс, элементы управления, ориентация';

  @override
  String get subtitle_delay_text => 'Задержка субтитров';

  @override
  String get subtitle_delay => 'Задержка (мс)';

  @override
  String get audio_delay => 'Задержка звука (мс)';

  @override
  String get audio_delay_subtitle =>
      'Воспроизводит звук позже (положительное значение) или раньше (отрицательное значение), чем изображение. Сохраняется от одного эпизода к следующему.';

  @override
  String get subtitle_speed => 'Скорость';

  @override
  String get tracks => 'Дорожки';

  @override
  String get playback_speed => 'Скорость воспроизведения';

  @override
  String get shaders => 'Шейдеры';

  @override
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'Масштабирование';

  @override
  String get calendar => 'Календарь';

  @override
  String get calendar_no_data => 'Пока нет данных.';

  @override
  String get calendar_info =>
      'Календарь может предсказать следующую загрузку главы только на основе предыдущих загрузок. Некоторые данные могут быть неточными на 100%!';

  @override
  String in_n_day(Object days) {
    return 'через $days день';
  }

  @override
  String in_n_days(Object days) {
    return 'через $days дней';
  }

  @override
  String get clear_library => 'Очистить библиотеку';

  @override
  String get clear_library_desc =>
      'Выберите очистку всех записей манги, аниме и/или новелл';

  @override
  String get watch_order => 'Порядок просмотра';

  @override
  String get watch_order_role_current => 'Текущий';

  @override
  String get watch_order_role_previous => 'Предыдущий';

  @override
  String get watch_order_role_next => 'Следующий';

  @override
  String get watch_order_source_release_order => 'Порядок выхода';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name от $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Официальная коллекция Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Коллекция Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Сезоны «$title»';
  }

  @override
  String get watch_order_select_source => 'Источник порядка';

  @override
  String watch_order_season(int number) {
    return 'Сезон $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Эпизод $number';
  }

  @override
  String get sequels => 'Продолжения';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Оценка $rating';
  }

  @override
  String get local_folder_structure => 'Структура локальной папки';

  @override
  String get local_folder => 'Локальные папки';

  @override
  String get add_local_folder => 'Добавить локальную папку';

  @override
  String get rescan_local_folder =>
      'Пересканировать все локальные папки сейчас';

  @override
  String get clear_local_library => 'Очистить локальную библиотеку';

  @override
  String get clear_local_library_desc =>
      'Удалить локальные папки и архивы из библиотеки.';

  @override
  String get clear_local_library_msg =>
      'Локальные папки и архивы будут удалены из библиотеки. Файлы на диске останутся нетронутыми.';

  @override
  String get custom => 'Пользовательский';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Не удалось создать CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Ошибка чтения обложки: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Ошибка чтения метаданных: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Ошибка чтения обложки главы: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Ошибка чтения обложки архива: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Ошибка получения локальной библиотеки: $error';
  }

  @override
  String get export_metadata => 'Экспортировать метаданные';

  @override
  String get exported => 'Экспортировано';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Ошибка экспорта метаданных: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Не удалось запустить сервер разрешения Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return 'Срок действия токена $tracker истек';
  }

  @override
  String get video_list_empty => 'Список видео пуст';

  @override
  String could_not_launch_url(Object url) {
    return 'Не удалось открыть $url';
  }

  @override
  String get text_align => 'Выравнивание текста';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

  @override
  String get line_height => 'Высота строки';

  @override
  String get show_scroll_percentage => 'Показывать процент прокрутки';

  @override
  String get remove_extra_paragraph_spacing =>
      'Удалить дополнительный интервал между параграфами';

  @override
  String select_label_color(Object label) {
    return 'Выбрать цвет $label';
  }

  @override
  String get default_user_agent => 'Агент пользователя по умолчанию';

  @override
  String get forceLandscapeMode => 'Принудительно переднй режим';

  @override
  String get forceLandscapeModeSubtitle =>
      'Принудительно использовать ландшафтную ориентацию плеера.';

  @override
  String get remember_player_volume => 'Запоминать громкость';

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
      'Начинать каждый эпизод с громкости, на которой закончился предыдущий.';

  @override
  String get remember_player_brightness => 'Запоминать яркость';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Поставщик DNS';

  @override
  String get tracked => 'Отслеживается';

  @override
  String get auth_unlock_msg =>
      'Аутентифицируйтесь, чтобы разблокировать Mangayomi';

  @override
  String get app_locked => 'Mangayomi заблокирован';

  @override
  String get authenticating => 'Идет аутентификация...';

  @override
  String get lock => 'Заблокировать';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get security => 'Безопасность';

  @override
  String get auth_to_change_security_setting =>
      'Аутентифицируйтесь, чтобы изменить настройки безопасности';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

  @override
  String get app_lock => 'Блокировка приложения';

  @override
  String get app_lock_delay => 'Блокировать через';

  @override
  String get app_lock_delay_immediately => 'Выход из приложения';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n мин. вне приложения';
  }

  @override
  String get app_lock_delay_launch_only => 'Только при запуске приложения';

  @override
  String get secure_screen => 'Защита экрана';

  @override
  String get secure_screen_subtitle =>
      'Скрывать приложение в переключателе приложений, а на Android также от скриншотов и записи экрана.';

  @override
  String get secure_screen_never => 'Никогда';

  @override
  String get secure_screen_incognito => 'В режиме инкогнито';

  @override
  String get secure_screen_always => 'Всегда';

  @override
  String get background_work => 'Фоновые задачи';

  @override
  String get background_work_in_progress => 'Выполняется…';

  @override
  String get background_downloading => 'Загрузка';

  @override
  String get background_updating_library => 'Обновление библиотеки';

  @override
  String get background_restoring => 'Восстановление резервной копии';

  @override
  String get background_syncing => 'Синхронизация';

  @override
  String get background_cancel_downloads => 'Отменить загрузки';

  @override
  String get background_stop_update => 'Остановить обновление';

  @override
  String get hide_notification_content => 'Скрывать содержимое уведомлений';

  @override
  String get hide_notification_content_subtitle =>
      'В уведомлениях показывается, что делает приложение, без названий серий и глав.';

  @override
  String get require_biometric_or_device_credential =>
      'Требуется биометрическая аутентификация или учетные данные устройства для открытия приложения';

  @override
  String get biometric_or_device_credential_not_available =>
      'Биометрическая аутентификация недоступна на этом устройстве';

  @override
  String get app_lock_description =>
      'Когда блокировка приложения включена, вам будет предложено пройти аутентификацию\nкаждый раз, когда вы открываете приложение или возвращаетесь из фона.';

  @override
  String get keep_screen_on => 'Держать экран включённым';

  @override
  String get webtoon_side_padding => 'Боковой отступ Webtoon';

  @override
  String get show_page_gaps => 'Показывать пробелы между страницами';

  @override
  String get invert_colors => 'Инвертировать цвета';

  @override
  String get grayscale => 'Оттенки серого';

  @override
  String get brightness => 'Яркость';

  @override
  String get video_filters => 'Видеофильтры';

  @override
  String get video_filter_contrast => 'Контраст';

  @override
  String get video_filter_saturation => 'Насыщенность';

  @override
  String get video_filter_gamma => 'Гамма';

  @override
  String get video_filter_hue => 'Оттенок';

  @override
  String get volume => 'Громкость';

  @override
  String get contrast => 'Контраст';

  @override
  String get saturation => 'Насыщенность';

  @override
  String get navigation_layout => 'Макет навигации';

  @override
  String get nav_layout_default => 'По умолчанию';

  @override
  String get nav_layout_l_shaped => 'L-образный';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Краевой';

  @override
  String get nav_layout_right_and_left => 'Справа и слева';

  @override
  String get nav_layout_disabled => 'Отключена';

  @override
  String get color_enhancements => 'Улучшение цвета';

  @override
  String get total => 'Всего';

  @override
  String get mean_per_title => 'Среднее на название';

  @override
  String get completion_rate => 'Процент завершения';

  @override
  String get watching_time => 'Время просмотра';

  @override
  String get reading_time => 'Время чтения';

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
  String get read_percentage => 'Процент прочитанного';

  @override
  String get entries => 'Записи';

  @override
  String get android_proxy_server_mihon => 'Android прокси-сервер (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Загрузите и настройте прокси-сервер, необходимый для использования расширений Mihon.';

  @override
  String get mihon_proxy_server => 'Прокси-сервер Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Загрузите пакет прокси-сервера перед использованием расширений Mihon. Пакет включает в себя JRE и JAR-файл сервера расширений.';

  @override
  String get checking_files => 'Проверка файлов';

  @override
  String get files_installed => 'Файлы установлены';

  @override
  String get files_missing => 'Файлы отсутствуют';

  @override
  String get update_files => 'Обновить файлы';

  @override
  String get up_to_date => 'Обновлено';

  @override
  String get detect_files_in_selected_folder =>
      'Обнаружить файлы в выбранной папке';

  @override
  String get preparing_download => 'Подготовка к загрузке...';

  @override
  String get install_location => 'Месть установки';

  @override
  String get jre_executable => 'Исполняемый файл JRE';

  @override
  String get extension_server_jar => 'JAR сервера расширений';

  @override
  String get installed_version => 'Установленная версия';

  @override
  String get latest_version => 'Последняя версия';

  @override
  String get set_proxy_address => 'Установить адрес прокси';

  @override
  String get no_newer_proxy_server_release_available =>
      'Нет доступных новых версий прокси-сервера.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Не удалось проверить обновления прокси-сервера.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      'Для этой платформы нет доступного пакета сервера расширений.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'Загруженный пакет не содержит ожидаемых файлов.';

  @override
  String get extension_server_files_ready => 'Файлы сервера расширений готовы.';

  @override
  String get select_extension_server_folder =>
      'Выберите папку сервера расширений';

  @override
  String get selected_folder_does_not_exist => 'Выбранная папка не существует.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Файлы сервера расширений в выбранной папке не найдены.';

  @override
  String get extension_server_files_linked =>
      'Файлы сервера расширений привязаны.';

  @override
  String get extension_server_action_failed =>
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'IP-адрес сервера (например, 10.0.0.5 или https://example.com)';

  @override
  String get not_configured => 'Не настроено';

  @override
  String get start_server_on_launch => 'Запускать сервер при старте';

  @override
  String get runtime_status => 'Состояние среды';

  @override
  String get running => 'Работает';

  @override
  String get stopped => 'Остановлен';

  @override
  String get start => 'Запустить';

  @override
  String get stop => 'Остановить';

  @override
  String get webview => 'Веб-просмотр';

  @override
  String get tts => 'Преобразование текста в речь';

  @override
  String get tts_speed => 'Скорость';

  @override
  String get tts_pitch => 'Высота тона';

  @override
  String get tts_read_on => 'Read on into the next chapter';

  @override
  String get tts_language => 'Язык';

  @override
  String get tts_stop => 'Остановить';

  @override
  String get tts_play => 'Воспроизведение';

  @override
  String get tts_pause => 'Пауза';

  @override
  String get tts_previous => 'Предыдущее предложение';

  @override
  String get tts_next => 'Следующее предложение';

  @override
  String tts_error(String message) {
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Абзац $current из $total';
  }

  @override
  String get tts_default => 'По умолчанию';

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
  String get webtoon_disable_zoom_out =>
      'Отключить уменьшение масштаба Webtoon';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Двойное касание для масштабирования Webtoon';

  @override
  String get navigate_to_pan => 'Навигация перетаскиванием';

  @override
  String get navigate_to_pan_subtitle =>
      'Сначала сдвигать увеличенное изображение перед сменой страницы';

  @override
  String get split_wide_pages => 'Разделять двойные страницы';

  @override
  String get split_tall_images => 'Разделять высокие изображения';

  @override
  String get split_tall_images_subtitle =>
      'Вебтун: показывать очень высокие изображения частями, декодируя по одной, чтобы использовать меньше памяти. Не работает с опцией «Обрезать края».';

  @override
  String get dual_page_invert => 'Инвертировать разделенные половины страниц';

  @override
  String get dual_page_rotate_to_fit => 'Поворачивать для соответствия';

  @override
  String get dual_page_rotate_to_fit_invert => 'Обратное направление вращения';

  @override
  String get double_page_single_first_page => 'Первая страница отдельно';

  @override
  String get double_page_single_first_page_subtitle =>
      'Отображать первую страницу отдельно в двухстраничном режиме';

  @override
  String get double_page_auto => 'Автоматический двухстраничный режим';

  @override
  String get double_page_auto_subtitle =>
      'Автоматически переключаться на двухстраничный режим в альбомной ориентации';

  @override
  String get landscape_zoom => 'Автоматическое масштабирование в альбоме';

  @override
  String get zoom_start_position => 'Начальная позиция масштабирования';

  @override
  String get zoom_start_left => 'Слева';

  @override
  String get zoom_start_right => 'Справа';

  @override
  String get zoom_start_center => 'По центру';

  @override
  String get tapping_inversion => 'Инверсия касаний';

  @override
  String get tapping_inversion_none => 'Нет';

  @override
  String get tapping_inversion_horizontal => 'По горизонтали';

  @override
  String get tapping_inversion_vertical => 'По вертикали';

  @override
  String get tapping_inversion_both => 'Оба';

  @override
  String get flash_on_page_change => 'Вспышка при смене страницы';

  @override
  String get flash_on_page_change_subtitle =>
      'Помощник против выгорания AMOLED';

  @override
  String get flash_color => 'Цвет вспышки';

  @override
  String get flash_color_black => 'Черный';

  @override
  String get flash_color_white => 'Белый';

  @override
  String get flash_color_white_black => 'Белый и Черный';

  @override
  String flash_interval(String n) {
    return 'Интервал вспышки: $n страниц';
  }

  @override
  String flash_duration(String n) {
    return 'Длительность вспышки: $n мс';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Показывать навигационную панель при запуске';

  @override
  String get reader_hide_threshold => 'Порог скрытия интерфейса';

  @override
  String get reader_hide_threshold_highest => 'Самый высокий (5 px)';

  @override
  String get reader_hide_threshold_high => 'Высокий (13 px)';

  @override
  String get reader_hide_threshold_low => 'Низкий (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Самый низкий (47 px)';

  @override
  String get error_no_pages_available => 'Ошибка: нет доступных страниц';

  @override
  String get app_ui_scale => 'Масштаб интерфейса';

  @override
  String get app_ui_scale_subtitle =>
      'Сделайте интерфейс больше или меньше в соответствии с вашим экраном и расстоянием просмотра.';

  @override
  String get allow_concurrent_downloads => 'Разрешить одновременные загрузки';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Загружайте из разных источников одновременно. Один источник по-прежнему загружает одну главу за раз, чтобы не перегружать. Отключите, чтобы загружать по одному везде.';

  @override
  String get download_delay => 'Задержка загрузки';

  @override
  String get download_delay_subtitle =>
      'Выключен. Добавьте ожидание со случайной дрожью между главами, чтобы быть мягче к источникам.';

  @override
  String get save_search => 'Сохранить поиск';

  @override
  String get saved_searches => 'Сохраненные поиски';

  @override
  String get enter_search_to_save_first =>
      'Сначала введите поиск для сохранения';

  @override
  String get no_saved_searches =>
      'Для этого источника еще нет сохраненных поисков.\nВыполните поиск, а затем выберите \"Сохранить поиск\".';

  @override
  String get source => 'Источник';

  @override
  String get something_went_wrong => 'Что-то пошло не так';

  @override
  String get startup_failed => 'Mangayomi не удалось завершить запуск';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источников без результатов',
      few: '$count источника без результатов',
      one: '1 источник без результатов',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => 'Как импортировать данные?';

  @override
  String get import_mode_message =>
      'Выберите: объединить резервную копию с текущей библиотекой или полностью заменить ее.';

  @override
  String get import_mode_keep_existing => 'Объединить';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Добавляет новые тайтлы и обновляет существующие. Ничего не удаляется.';

  @override
  String get import_mode_replace => 'Заменить';

  @override
  String get import_mode_replace_subtitle =>
      'Удаляет текущую библиотеку и заменяет ее резервной копией.';

  @override
  String get replace_summary_title => 'Готово к замене библиотеки';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Это удалит текущую библиотеку ($currentCount тайтлов) и заменит ее на $backupCount тайтлов из копии.';
  }

  @override
  String get replace_summary_confirm => 'Заменить';

  @override
  String replace_result_message(Object count) {
    return 'Библиотека заменена на $count тайтлов из копии.';
  }

  @override
  String get category_conflict_title => 'Найдены существующие категории';

  @override
  String get category_conflict_message =>
      'Резервная копия содержит категории, которые уже существуют в библиотеке.';

  @override
  String get source_conflict_title => 'Источники не найдены';

  @override
  String get source_conflict_message =>
      'Некоторые источники не соответствуют установленным расширениям.';

  @override
  String get source_conflict_keep => 'Сохранить исходное название';

  @override
  String get import_summary_title => 'Готово к импорту';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return 'Новых тайтлов: $newSeries, обновлено: $updatedSeries, добавлено глав: $newChapters.';
  }

  @override
  String get import_summary_confirm => 'Импортировать';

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
    return 'Импортировано $newSeries новых тайтлов, обновлено $updatedSeries, добавлено $newChapters глав.';
  }

  @override
  String get roll_back => 'Откатить';

  @override
  String get roll_back_confirm_message =>
      'Восстанавливает библиотеку до момента перед этим изменением.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'Выполнен откат к предыдущему снимку.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'Восстановление библиотеки…';

  @override
  String get roll_back_last_change => 'Откатить последнее изменение';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Снимок от $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Доступно для отката изменений: $count';
  }

  @override
  String get delete_source_title => 'Удалить источник и его мангу';

  @override
  String get delete_source_subtitle =>
      'Удаляет из библиотеки все тайтлы источника с главами, загрузками и историей.';

  @override
  String get delete_source_pick_title => 'Выберите источник для удаления';

  @override
  String get delete_source_empty => 'Источники в библиотеке не найдены.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Удалить $sourceName?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return 'Это безвозвратно удалит $mangaCount тайтлов, $chapterCount глав, $historyCount записей истории.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Также удалить установленное расширение';

  @override
  String get delete_source_keep_history => 'Сохранить историю чтения';

  @override
  String get delete_source_keep_downloads => 'Сохранить записи загрузок';

  @override
  String get delete_source_button => 'Удалить';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Удалено $mangaCount тайтлов из $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Объединить дубликаты манги';

  @override
  String get merge_manga_subtitle =>
      'Находит мангу с одинаковыми названиями в одном источнике и объединяет их.';

  @override
  String get merge_manga_none_found => 'Дубликаты манги не найдены.';

  @override
  String get merge_manga_pick_title => 'Возможные дубликаты';

  @override
  String get merge_manga_choose_primary_title =>
      'В какой тайтл объединить остальные?';

  @override
  String get merge_manga_choose_primary_message =>
      'Главы, история и трекинг будут перенесены в выбранный тайтл.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count глав',
      few: '$count главы',
      one: '1 глава',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Объединить';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'Объединено $count дубликатов в $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
  }

  @override
  String get merge_preview_title => 'Подтверждение объединения';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'Найдено глав: $totalChapters. Дубликатов: $duplicateChapters, будет добавлено: $keptChapters.';
  }

  @override
  String get memory_overlay => 'Показывать использование памяти';

  @override
  String get memory_overlay_subtitle =>
      'Индикатор использования памяти приложением в реальном времени. Для точного измерения на устройстве: наблюдайте за ним во время прокрутки библиотеки или чтения главы.';

  @override
  String get error_reports => 'Отчеты об ошибках';

  @override
  String get error_reports_subtitle =>
      'Ошибки, зафиксированные приложением, и способ их отправки';

  @override
  String get error_reports_empty => 'Ошибок нет.';

  @override
  String get error_reports_likely_cause => 'Вероятная причина';

  @override
  String get error_reports_report => 'Сообщить на GitHub';

  @override
  String get error_reports_banner_action => 'Посмотреть';

  @override
  String get error_reports_copy => 'Копировать';

  @override
  String get error_reports_copied => 'Скопировано в буфер обмена';

  @override
  String get error_reports_clear => 'Очистить';

  @override
  String get error_reports_extension_failure =>
      'Эта ошибка вызвана расширением, а не Mangayomi. Расширения разрабатываются и поддерживаются владельцами репозитория, из которого был установлен источник. Название источника и открываемый контент помогут им исправить проблему.';

  @override
  String get error_reports_already_reported => 'Уже отправлено';

  @override
  String get error_reports_expected_failure =>
      'Обычно это проблема на стороне источника или сети, а не приложения: истекшая ссылка, сбой сервера или обрыв соединения. Имеет смысл сообщать, только если ошибка повторяется на источнике, работающем в других местах.';

  @override
  String get share_unavailable_copied =>
      'Отправка недоступна, скопировано в буфер обмена.';

  @override
  String get onboarding_title => 'Добро пожаловать в Mangayomi';

  @override
  String get onboarding_language_title => 'Выберите язык';

  @override
  String get onboarding_language_body =>
      'Mangayomi отображается на этом языке. Его можно изменить позже в разделе «Оформление».';

  @override
  String get onboarding_nav_grouped_body =>
      'Оставьте по вкладке для каждой библиотеки или объедините их в одну вкладку «Библиотека», а «Обновления» и «История» — в одну вкладку «Активность».';

  @override
  String get onboarding_nav_grouped => 'Сгруппированные вкладки';

  @override
  String get onboarding_nav_grouped_inside =>
      'Каждая сгруппированная вкладка переключается в верхней части своего экрана';

  @override
  String get onboarding_libraries_body =>
      'Выберите, что вы читаете и смотрите.';

  @override
  String get onboarding_nav_title => 'Ваши библиотеки';

  @override
  String get onboarding_nav_split => 'Отдельные вкладки';

  @override
  String get onboarding_next => 'Далее';

  @override
  String get onboarding_restore => 'Восстановить резервную копию';

  @override
  String get onboarding_or_local => 'Или используйте имеющиеся файлы';

  @override
  String get onboarding_local_folder => 'Добавить папку';

  @override
  String onboarding_local_existing(num count) {
    return 'Настроено папок: $count';
  }

  @override
  String get onboarding_local_any_type =>
      'Поддерживаются манга, аниме и новеллы.';

  @override
  String get onboarding_local_scanning => 'Сканирование папки';

  @override
  String onboarding_local_found(num count) {
    return 'Найдено тайтлов: $count';
  }

  @override
  String get onboarding_local_remove => 'Удалить эту папку';

  @override
  String get onboarding_local_in_downloads => 'Это папка загрузок приложения.';

  @override
  String get onboarding_local_empty =>
      'Ничего не найдено. Выберите родительскую папку.';

  @override
  String get onboarding_repo_failed => 'Не удалось прочитать репозиторий.';

  @override
  String get onboarding_repo_title => 'Добавить источник';

  @override
  String get onboarding_body =>
      'Добавьте репозиторий, чтобы устанавливать расширения.';

  @override
  String get onboarding_add => 'Добавить репозиторий';

  @override
  String get onboarding_skip => 'Пропустить';

  @override
  String get onboarding_continue => 'Продолжить';

  @override
  String get onboarding_later =>
      'Вы можете добавить его позже в Настройки > Обзор.';

  @override
  String get onboarding_replay => 'Показать экран приветствия';

  @override
  String get onboarding_replay_subtitle =>
      'Повторно открывает экран начальной настройки.';

  @override
  String get missing_source_check_title => 'Проверка отсутствующих источников';

  @override
  String get missing_source_check_subtitle =>
      'Поиск тайтлов, чьи расширения не установлены.';

  @override
  String get missing_source_check_none_found =>
      'Источники для всех тайтлов установлены.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отсутствуют $count источников',
      few: 'Отсутствуют $count источника',
      one: 'Отсутствует 1 источник',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return 'Источники $itemType не установлены.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Добавьте репозиторий в разделе «Обзор», затем установите для него расширение.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источников',
      few: '$count источника',
      one: '1 источник',
    );
    return 'У вас $_temp0 для этого, но поиск выполняется только по закрепленным.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Закрепите источник или отключите «Только закрепленные источники» в настройках обзора.';

  @override
  String get global_search_all_nsfw =>
      'Все источники для этого помечены как NSFW и скрыты.';

  @override
  String get global_search_all_nsfw_hint =>
      'Включите источники NSFW в настройках обзора для поиска по ним.';

  @override
  String get missing_source_check_result_message =>
      'Эти тайтлы привязаны к неустановленным источникам. Нажмите для миграции или установите расширение.';

  @override
  String get related_titles => 'Связанное';

  @override
  String get related_none => 'Связанных произведений не найдено.';

  @override
  String get relation_adaptation => 'Адаптация';

  @override
  String get relation_sequel => 'Продолжение';

  @override
  String get relation_prequel => 'Предыстория';

  @override
  String get relation_parent => 'Основная история';

  @override
  String get relation_side_story => 'Ответвление сюжета';

  @override
  String get relation_spin_off => 'Спин-офф';

  @override
  String get relation_alternative => 'Альтернативная версия';

  @override
  String get auto_library_update => 'Автообновление библиотеки';

  @override
  String get auto_library_update_never => 'Никогда';

  @override
  String get auto_library_update_12_hours => 'Каждые 12 часов';

  @override
  String get auto_library_update_daily => 'Ежедневно';

  @override
  String get auto_library_update_2_days => 'Каждые 2 дня';

  @override
  String get auto_library_update_weekly => 'Еженедельно';

  @override
  String get auto_library_update_wifi_only => 'Только по Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Пропускать запланированное обновление при использовании мобильных данных.';

  @override
  String get library_update_restrictions => 'Пропускать при обновлении';

  @override
  String get library_update_skip_completed => 'Завершенные серии';

  @override
  String get library_update_skip_unread => 'Серии с непрочитанными главами';

  @override
  String get library_update_skip_not_started => 'Серии, которые не начаты';

  @override
  String get library_update_restrictions_subtitle =>
      'Применяется при каждом обновлении библиотеки. Категории с отключенными обновлениями также исключаются при обновлении всей библиотеки.';

  @override
  String get library_update_restrictions_none => 'Нет';

  @override
  String get padding => 'Отступ';

  @override
  String get page_mode => 'Режим страниц';

  @override
  String get single_page => 'Одиночная страница';

  @override
  String get double_page => 'Две страницы';

  @override
  String get speed => 'Скорость';

  @override
  String get theme_dark => 'Тёмная';

  @override
  String get theme_light => 'Светлая';

  @override
  String get theme_black => 'Чёрная';

  @override
  String get theme_sepia => 'Сепия';

  @override
  String get decrease => 'Уменьшить';

  @override
  String get increase => 'Увеличить';

  @override
  String get chapter_swipe_actions => 'Действия при свайпе главы';

  @override
  String get chapter_swipe_start => 'Свайп вправо';

  @override
  String get chapter_swipe_end => 'Свайп влево';

  @override
  String get chapter_swipe_toggle_bookmark => 'Закладка';

  @override
  String get chapter_swipe_toggle_read => 'Прочитано/Не прочитано';

  @override
  String get chapter_swipe_download => 'Скачать';

  @override
  String get chapter_swipe_disabled => 'Отключено';

  @override
  String get update_errors => 'Ошибки обновления';

  @override
  String get no_update_errors => 'Ошибок обновления нет';

  @override
  String get clear_all => 'Очистить всё';

  @override
  String get dismiss => 'Скрыть';

  @override
  String get previous_episode => 'Предыдущий эпизод';

  @override
  String get clear_logs => 'Очистить журнал';

  @override
  String get bold => 'Жирный';

  @override
  String get italic => 'Курсив';

  @override
  String get color_yellow => 'Жёлтый';

  @override
  String get color_cyan => 'Голубой';

  @override
  String get color_green => 'Зелёный';

  @override
  String get color_orange => 'Оранжевый';

  @override
  String get continue_watching => 'Продолжить просмотр';

  @override
  String get search_your_anime => 'Поиск по вашему аниме';

  @override
  String get category => 'Категория';

  @override
  String get hidden_categories => 'Скрытые категории';

  @override
  String get new_category => 'Новая категория';

  @override
  String get local => 'Локальные';

  @override
  String get tv_home_rows => 'Ряды';

  @override
  String get genre_rows => 'Ряды по жанрам';

  @override
  String get share_backup_file => 'Поделиться резервной копией Mangayomi';

  @override
  String get close => 'Закрыть';

  @override
  String get migrate_source => 'Перенести источник';

  @override
  String get cloudflare_bypass_proxy => 'Прокси для обхода Cloudflare';

  @override
  String get custom_doh_url => 'Свой URL DoH';

  @override
  String get custom_doh_url_helper => 'Должен быть https-адрес DoH (JSON)';

  @override
  String get anime_only_tv_layout => 'ТВ-интерфейс только для аниме';

  @override
  String get anime_only_beta => 'Только аниме (бета)';

  @override
  String get tv_home_beta => 'Главная для ТВ (бета)';

  @override
  String get tv_player_beta => 'Плеер для ТВ (бета)';

  @override
  String get mark_as_read => 'Отметить прочитанным';

  @override
  String get mark_as_unread => 'Отметить непрочитанным';

  @override
  String get mark_as_seen => 'Отметить просмотренным';

  @override
  String get mark_as_unseen => 'Отметить непросмотренным';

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
  String get bookmark => 'Закладка';

  @override
  String get remove_bookmark => 'Убрать закладку';

  @override
  String get previous_chapter => 'Предыдущая глава';

  @override
  String get pin => 'Закрепить';

  @override
  String get unpin => 'Unpin';

  @override
  String get go_forward => 'Вперёд';

  @override
  String get invert_selection => 'Инвертировать выбор';

  @override
  String get select_between => 'Выбрать между';

  @override
  String get show_password => 'Показать пароль';

  @override
  String get hide_password => 'Скрыть пароль';

  @override
  String get always_on_top => 'Поверх всех окон';

  @override
  String get mute => 'Без звука';

  @override
  String get unmute => 'Включить звук';

  @override
  String get exit_fullscreen => 'Выйти из полноэкранного режима';

  @override
  String get play => 'Воспроизвести';

  @override
  String get pause => 'Пауза';

  @override
  String get switch_tracker => 'Сменить трекер';

  @override
  String get rename => 'Переименовать';

  @override
  String get show_category => 'Показать категорию';

  @override
  String get hide_category => 'Скрыть категорию';

  @override
  String get skip_updates => 'Пропускать при обновлении библиотеки';

  @override
  String get show_repository => 'Показать репозиторий';

  @override
  String get hide_repository => 'Скрыть репозиторий';

  @override
  String get set_as_default => 'Сделать по умолчанию';

  @override
  String get change_display_mode => 'Сменить режим отображения';

  @override
  String get back_to_results => 'Назад к результатам';

  @override
  String get activity => 'Активность';

  @override
  String get group_nav_destinations => 'Группировать навигацию';

  @override
  String get group_nav_destinations_subtitle =>
      'Одна вкладка «Библиотека» с переключателем манги, аниме и ранобэ и одна вкладка «Активность» для обновлений и истории';

  @override
  String get continue_reading => 'Продолжить';

  @override
  String get show_continue_shelf => 'Показывать, что вы читаете';

  @override
  String get show_active_filters => 'Показывать активные фильтры';

  @override
  String get excluded => 'Исключено';

  @override
  String get remove_filter => 'Убрать фильтр';

  @override
  String get current_chapter => 'Текущая глава';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'Серия';

  @override
  String get chapters_read => 'Прочитано глав';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'Поиск настроек';

  @override
  String get search_settings_hint =>
      'Введите название настройки или слово из её описания';

  @override
  String reading_mode_for(String name) {
    return 'Режим чтения для «$name»';
  }

  @override
  String default_is(String name) {
    return 'По умолчанию: $name';
  }

  @override
  String get use_default => 'Использовать по умолчанию';

  @override
  String get is_the_default => 'Это ваш режим чтения по умолчанию';

  @override
  String get page_layout => 'Макет страницы и масштаб';

  @override
  String get reader_section_mode_summary =>
      'Режим по умолчанию, масштаб, фон, предзагрузка, полный экран';

  @override
  String get reader_section_layout_summary =>
      'Широкие страницы, разворот, масштаб в альбомной ориентации';

  @override
  String get reader_section_navigation_summary =>
      'Зоны нажатия, раскладка, скрытие меню, вспышка страницы';

  @override
  String get reader_section_swipe_summary =>
      'Что делает свайп по главе в списке';

  @override
  String get all_reader_settings => 'Все настройки читалки';

  @override
  String get undo => 'Отменить';

  @override
  String get removed_from_history => 'Удалено из истории';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Новых глав: $count',
      one: '1 новая глава',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => 'Белый';

  @override
  String get page_color_black => 'Чёрный';

  @override
  String get page_color_night => 'Ночь';

  @override
  String get page_color_sepia => 'Сепия';

  @override
  String get page_color_coffee => 'Кофе';

  @override
  String get page_color_silver => 'Серебро';

  @override
  String get page_color_graphite => 'Графит';

  @override
  String get page_color_mist => 'Туман';

  @override
  String get page_color_paper => 'Бумага';

  @override
  String get page_color_sky => 'Небо';

  @override
  String get page_color_mint => 'Мята';

  @override
  String get page_color_honey => 'Мёд';

  @override
  String next_episode_in(int seconds) {
    return 'Следующий эпизод через $seconds с';
  }

  @override
  String get stay_on_this_episode => 'Остаться на этом эпизоде';

  @override
  String get got_it => 'Понятно';

  @override
  String get gesture_brightness =>
      'Проведите вверх или вниз слева, чтобы изменить яркость';

  @override
  String get gesture_volume =>
      'Проведите вверх или вниз справа, чтобы изменить громкость';

  @override
  String get gesture_double_tap_skip =>
      'Дважды коснитесь стороны, чтобы перемотать назад или вперёд';

  @override
  String get gesture_drag_seek => 'Проведите вбок, чтобы перемещаться по видео';

  @override
  String get gesture_long_press_speed => 'Нажмите и удерживайте для ускорения';

  @override
  String get tap_to_continue => 'Коснитесь в любом месте, чтобы продолжить';

  @override
  String get empty_library_hint =>
      'Найдите серию в разделе «Обзор» и добавьте её в библиотеку.';

  @override
  String get more_filters => 'Другие фильтры';

  @override
  String get resume_all_downloads => 'Возобновить все загрузки';

  @override
  String get download_failed => 'Ошибка';

  @override
  String get download_all => 'Скачать всё';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Глав в очереди: $count',
      one: '1 глава в очереди',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get settings_general_summary => 'Язык, обновления библиотеки, сеть';

  @override
  String get settings_appearance_summary => 'Тема, палитра, навигация, шрифт';

  @override
  String get settings_novel_reader_summary =>
      'Шрифт, цвет страницы, озвучивание';

  @override
  String get settings_player_summary =>
      'Воспроизведение, субтитры, звук, декодер';

  @override
  String get settings_downloads_summary =>
      'Расположение, только Wi-Fi, одновременные загрузки';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu и другие';

  @override
  String get settings_syncing_summary =>
      'Синхронизируйте прогресс на своём сервере';

  @override
  String get settings_browse_summary => 'Расширения, репозитории, источники';

  @override
  String get settings_security_summary => 'Блокировка приложения';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary => 'Версия, обновления, отчёты об ошибках';

  @override
  String minutes_left(int minutes) {
    return '≈ осталось $minutes мин';
  }

  @override
  String get group_playback => 'Воспроизведение';

  @override
  String get group_subtitles => 'Субтитры';

  @override
  String get group_screen => 'Экран';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n с';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Неизвестный код языка: $codes';
  }

  @override
  String get group_network => 'Сеть';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Введите URL, начинающийся с $scheme';
  }

  @override
  String get group_cleanup => 'Очистка';

  @override
  String remove_entries_confirm(int n) {
    return 'Удалить записи ($n) и их историю? Это нельзя отменить.';
  }

  @override
  String get group_library_maintenance => 'Обслуживание библиотеки';

  @override
  String get group_diagnostics => 'Диагностика';

  @override
  String get update_no_notes => 'Нет примечаний к выпуску.';

  @override
  String update_download_failed(String error) {
    return 'Ошибка загрузки: $error';
  }

  @override
  String get update_network_error => 'Ошибка сети при загрузке.';

  @override
  String get update_write_failed => 'Не удалось записать файл APK.';

  @override
  String get update_later => 'Позже';

  @override
  String get update_installed_version => 'Установлена';

  @override
  String get update_new_version => 'Новая версия';

  @override
  String update_published(String date) {
    return 'Опубликована $date';
  }

  @override
  String get update_pre_release => 'Предварительная версия';

  @override
  String get update_notes_features => 'Новое';

  @override
  String get update_notes_fixes => 'Исправления';

  @override
  String get update_notes_other => 'Улучшения';

  @override
  String get update_hint_install =>
      'Приложение скачает обновление, затем Android попросит подтвердить установку. Ваша библиотека останется без изменений.';

  @override
  String get update_hint_browser =>
      'Страница версии откроется в браузере: скачайте там файл для вашей системы и установите его.';

  @override
  String get update_hint_ios =>
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

  @override
  String get update_downloading => 'Скачивание…';

  @override
  String get update_installing => 'Открытие установщика…';

  @override
  String get update_install_failed => 'Не удалось открыть установщик.';

  @override
  String get update_browser_failed => 'Не удалось открыть браузер.';

  @override
  String get deselect_all => 'Снять выделение';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось обновить записей: $count',
      one: 'Не удалось обновить 1 запись',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'По возрастанию';

  @override
  String get sort_descending => 'По убыванию';

  @override
  String get not_downloaded => 'Не скачано';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отслеживается записей: $count',
      one: 'Отслеживается 1 запись',
      zero: 'Пока ничего не отслеживается',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Трекер не подключён';

  @override
  String get no_tracker_connected_message =>
      'Войдите в сервис в разделе Настройки › Отслеживание, чтобы видеть здесь его списки.';

  @override
  String get edit_metadata => 'Изменить метаданные';

  @override
  String get group_modes => 'Режимы';

  @override
  String get group_app => 'Приложение';

  @override
  String get group_sources_services => 'Источники и сервисы';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Источников: $count',
      one: '1 источник',
      zero: 'Нет источников',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Вкл.: плеер для пульта ТВ. Выкл.: исходный плеер.';

  @override
  String get anime_only_beta_subtitle =>
      'Скрыть мангу и ранобэ во всём приложении. Выключите, чтобы показать всё.';

  @override
  String download_queue_start_failed(String error) {
    return 'Не удалось запустить очередь загрузок: $error';
  }

  @override
  String get group_interface => 'Интерфейс';

  @override
  String get group_navigation => 'Навигация';

  @override
  String get tv_home_beta_subtitle =>
      'Главная аниме в виде рядов (продолжить, новые эпизоды, категории) вместо сетки';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Необязательный адрес FlareSolverr или Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Адрес FlareSolverr или Byparr. Оставьте пустым, чтобы выключить.';

  @override
  String get group_explore => 'Обзор';

  @override
  String get explore_recommendations_subtitle => 'Похожие тайтлы';

  @override
  String get explore_related_subtitle => 'Адаптации, спин-оффы и другие версии';

  @override
  String get explore_watch_order_subtitle => 'Порядок просмотра всей истории';

  @override
  String get explore_sequels_subtitle => 'Что дальше, по данным вашего трекера';

  @override
  String get tap_zone_menu => 'Меню';

  @override
  String get tap_zone_previous => 'Назад';

  @override
  String get tap_zone_next => 'Далее';

  @override
  String get back_to_series => 'Назад к серии';

  @override
  String get keyboard_shortcuts => 'Сочетания клавиш';

  @override
  String get shortcut_previous_page => 'Предыдущая страница';

  @override
  String get shortcut_next_page => 'Следующая страница';

  @override
  String get shortcut_toggle_bars => 'Показать или скрыть панели';

  @override
  String get shortcut_zoom_in => 'Увеличить';

  @override
  String get shortcut_zoom_out => 'Уменьшить';

  @override
  String get shortcut_zoom_reset => 'Вписать страницу';

  @override
  String get shortcut_wheel_zoom => 'Масштаб мышью';

  @override
  String get mouse_wheel => 'Колесо';

  @override
  String get shortcut_leave => 'Выйти из читалки';

  @override
  String get shortcut_show => 'Показать эти сочетания';

  @override
  String get color_red => 'Красный';

  @override
  String get color_blue => 'Синий';

  @override
  String get color_opacity => 'Непрозрачность';

  @override
  String get volume_keys_paging => 'Листать кнопками громкости';

  @override
  String get volume_keys_paging_ios =>
      'Во время чтения громкость держится на середине, чтобы работали обе кнопки, и возвращается к прежней при выходе.';

  @override
  String get volume_keys_inverted => 'Поменять кнопки громкости местами';

  @override
  String get reader_orientation => 'Ориентация экрана';

  @override
  String get orientation_free => 'Как на устройстве';

  @override
  String get orientation_portrait => 'Книжная';

  @override
  String get orientation_landscape => 'Альбомная';

  @override
  String get screen_brightness => 'Яркость экрана';

  @override
  String get screen_brightness_system => 'Как в системе';

  @override
  String get shortcut_play_pause => 'Воспроизведение или пауза';

  @override
  String shortcut_seek_back(int n) {
    return 'Назад на $n с';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Вперёд на $n с';
  }

  @override
  String get shortcut_volume_up => 'Громче';

  @override
  String get shortcut_volume_down => 'Тише';

  @override
  String get shortcut_mute => 'Выключить или включить звук';

  @override
  String shortcut_skip_intro(int n) {
    return 'Пропустить опенинг ($n с)';
  }

  @override
  String get shortcut_previous_frame => 'Предыдущий кадр';

  @override
  String get shortcut_next_frame => 'Следующий кадр';

  @override
  String get shortcut_shaders => 'Шейдеры Anime4K';

  @override
  String get shortcut_shaders_off => 'Шейдеры выкл.';

  @override
  String get autoplay_next => 'Автовоспроизведение следующей серии';

  @override
  String get subtitle_preview_sample => 'Путешествие продолжается.';

  @override
  String get text_style => 'Стиль';

  @override
  String get code_editor => 'Редактор кода';

  @override
  String get code_view_code => 'Код';

  @override
  String get code_view_test => 'Тест';

  @override
  String get code_view_console => 'Консоль';

  @override
  String get code_function => 'Функция';

  @override
  String get code_page => 'Страница';

  @override
  String get code_query => 'Запрос';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Запустить';

  @override
  String get code_executing => 'Выполняется…';

  @override
  String get code_no_result => 'Пока нет результата';

  @override
  String get code_no_result_message =>
      'Запустите функцию, чтобы увидеть, что она возвращает.';

  @override
  String get code_console => 'Консоль';

  @override
  String get code_no_logs => 'Пока нет записей';

  @override
  String get tv_empty_anime_library => 'Ваша библиотека аниме пуста';

  @override
  String get tv_empty_anime_library_hint =>
      'Добавьте аниме из раздела «Обзор», чтобы заполнить главную';

  @override
  String get browse_anime => 'Обзор аниме';

  @override
  String get no_episodes_yet => 'Пока нет эпизодов';

  @override
  String get filler => 'Филлер';

  @override
  String get obsolete => 'Устарело';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Раз в $n дн.',
      one: 'Каждый день',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'Нет оценки';

  @override
  String get group_reading => 'Чтение';

  @override
  String get group_reading_watching => 'Чтение и просмотр';

  @override
  String get novel_reader => 'Читалка ранобэ';

  @override
  String get all_languages => 'Все языки';

  @override
  String get calendar_format_month => 'Месяц';

  @override
  String get calendar_format_two_weeks => '2 недели';

  @override
  String get calendar_format_week => 'Неделя';

  @override
  String get read_count => 'Прочитано';

  @override
  String get watched_count => 'Просмотрено';

  @override
  String get source_code_error_title => 'Код этого источника не выполнился';

  @override
  String source_code_error_failed(String what) {
    return 'Сбой: $what. Экран использует запасной вариант, чтобы можно было продолжить';
  }

  @override
  String get copy_error => 'Копировать';

  @override
  String get error_copied => 'Ошибка скопирована';

  @override
  String get no_categories_yet => 'Категорий пока нет';

  @override
  String get no_categories_yet_message =>
      'Разложите библиотеку по категориям, которые вы сами называете и упорядочиваете.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Переназначить клавиши читалки и плеера';

  @override
  String get shortcut_reset_all => 'Сбросить все сочетания';

  @override
  String get shortcut_press_key => 'Нажмите клавишу…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Уже используется: $action';
  }

  @override
  String get external_browser => 'Открывать внешние ссылки в';

  @override
  String get system_default => 'Системный по умолчанию';

  @override
  String get no_browsers_detected => 'Браузеры не найдены';

  @override
  String get on_this_device => 'На этом устройстве';

  @override
  String get local_tracking => 'Отслеживать на этом устройстве';

  @override
  String get local_tracking_desc =>
      'Хранит здесь статус, прогресс, оценку и даты каждой серии без учётной записи. Ничего никуда не отправляется. При отключении сохранённые данные остаются.';

  @override
  String get track_add_one => 'Ещё один';

  @override
  String get track_change_match => 'Изменить совпадение';

  @override
  String get track_remove => 'Прекратить отслеживание';

  @override
  String get track_remove_local_msg =>
      'Статус, прогресс, оценка и даты будут удалены с этого устройства.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'Запись останется на $tracker: здесь удаляется только её связь с этой серией.';
  }

  @override
  String update_from_repo(String repo) {
    return 'Из $repo';
  }

  @override
  String get update_from_other_repo => 'Обновить из другого репозитория?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name установлено из $origin. Версия $version поступает из $other: после установки $name будет получать обновления из $other. Продолжайте, только если доверяете этому репозиторию.';
  }

  @override
  String get update_all_foreign =>
      'Некоторые обновления поступают из другого репозитория';

  @override
  String get update_all_foreign_msg =>
      'После обновления эти расширения будут получать обновления из нового репозитория. Включайте их, только если доверяете ему.';

  @override
  String get update_all_skip_foreign => 'Только из собственного репозитория';

  @override
  String get device_sync => 'Синхронизация между вашими устройствами';

  @override
  String get device_sync_summary =>
      'Сервер не нужен: одно из ваших устройств становится хостом, остальные сопрягаются с ним';

  @override
  String get device_sync_host_section => 'Это устройство как хост';

  @override
  String get device_sync_host =>
      'Запустить хост синхронизации на этом устройстве';

  @override
  String get device_sync_host_info =>
      'Другие ваши устройства синхронизируются с этим через локальную сеть или Tailscale, с шифрованием и только после сопряжения. Держите приложение открытым на этом устройстве, чтобы они могли синхронизироваться.';

  @override
  String device_sync_host_running(String port) {
    return 'Прослушивается порт $port';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Не удалось запустить хост: $error';
  }

  @override
  String get device_sync_add_device => 'Добавить устройство';

  @override
  String get device_sync_paired_devices => 'Сопряжённые устройства';

  @override
  String get device_sync_no_paired => 'Пока нет сопряжённых устройств';

  @override
  String device_sync_paired_on(String date) {
    return 'Сопряжено $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Удалить $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Это устройство сразу перестанет его принимать. Позже его можно снова сопрячь с новым QR-кодом.';

  @override
  String get device_sync_join_section => 'Подключиться к хосту';

  @override
  String get device_sync_join_info =>
      'Выполните сопряжение с устройством, на котором работает хост синхронизации. Его QR-код находится в разделе «Добавить устройство» на том устройстве.';

  @override
  String get device_sync_scan => 'Сканировать QR-код хоста';

  @override
  String get device_sync_paste => 'Вставить ссылку для сопряжения';

  @override
  String get device_sync_link => 'Ссылка для сопряжения';

  @override
  String get device_sync_link_invalid => 'Это не ссылка для сопряжения';

  @override
  String get device_sync_pair => 'Сопрячь';

  @override
  String get device_sync_pairing =>
      'Сопряжение… подтвердите это устройство на хосте';

  @override
  String get device_sync_paired => 'Сопряжено с хостом';

  @override
  String get device_sync_wrong_code =>
      'Неверный код. Покажите новый QR-код на хосте и повторите попытку.';

  @override
  String get device_sync_refused =>
      'Хост отклонил это устройство, или срок действия кода истёк.';

  @override
  String get device_sync_unreachable =>
      'Не удалось связаться с хостом. Оба устройства должны быть в одной сети.';

  @override
  String get device_sync_invite_info =>
      'На другом устройстве откройте Настройки → Синхронизация → Синхронизация между вашими устройствами и отсканируйте этот код или вставьте ссылку. Она действует один раз, в течение 5 минут.';

  @override
  String get device_sync_copy_link => 'Копировать ссылку';

  @override
  String get device_sync_link_copied => 'Ссылка скопирована';

  @override
  String get device_sync_no_network =>
      'Это устройство не подключено к локальной сети, поэтому другие устройства не могут с ним связаться.';

  @override
  String get device_sync_allow_title => 'Разрешить это устройство?';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» хочет синхронизироваться с этим устройством. Разрешайте, только если оно ваше.';
  }

  @override
  String get device_sync_allow => 'Разрешить';

  @override
  String get device_sync_deny => 'Отклонить';

  @override
  String get device_sync_switch_title =>
      'Изменить, с чем синхронизируется это устройство?';

  @override
  String device_sync_switch_message(String server) {
    return 'Это устройство перестанет синхронизироваться с $server. Ничего не удаляется ни здесь, ни там.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Синхронизировано с хостом $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Синхронизировано с хостом этого устройства';

  @override
  String get device_sync_leave => 'Прекратить синхронизацию с хостом';

  @override
  String get device_sync_stop_host_title => 'Остановить хост?';

  @override
  String get device_sync_stop_host_message =>
      'Другие ваши устройства не смогут синхронизироваться, пока он снова не будет включён. Данные, сохранённые хостом, остаются на этом устройстве.';

  @override
  String get device_sync_scan_hint => 'Наведите камеру на QR-код на хосте';

  @override
  String sync_refused(String what) {
    return 'Синхронизация отклонена из-за $what. Обновите Mangayomi и сервер синхронизации, затем повторите попытку.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Эти элементы слишком длинные для синхронизации и были пропущены: $items';
  }

  @override
  String get missing_chapters_title => 'Отсутствующие главы';

  @override
  String get missing_episodes_title => 'Отсутствующие эпизоды';

  @override
  String get missing_chapters_info =>
      'Ни одна глава этой серии не имеет этих номеров. Возможно, их нет в источнике или они пронумерованы иначе.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отсутствуют главы $numbers',
      one: 'Отсутствует глава $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Следующая глава — $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Предупреждать об отсутствующих главах';

  @override
  String get warn_missing_chapters_subtitle =>
      'Перед переходом к следующей главе сообщать, какие номера глав пропускаются.';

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
