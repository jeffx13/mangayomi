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
  String get more => 'Ещё';

  @override
  String get show_more => 'Показать больше';

  @override
  String get show_less => 'Показать меньше';

  @override
  String get open_random_entry => 'Открыть случайный тайтл';

  @override
  String get import => 'Импорт';

  @override
  String get open_video_files => 'Открыть видеофайлы';

  @override
  String get filter => 'Фильтр';

  @override
  String get ignore_filters => 'Игнорировать фильтры';

  @override
  String get downloaded => 'Загружено';

  @override
  String get unread => 'Непрочитанное';

  @override
  String get unwatched => 'Непросмотренное';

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
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Вы удаляете из библиотеки всё, что есть у этого тайтла ($entryTypePlural: $count).',
      many:
          'Вы удаляете из библиотеки всё, что есть у этого тайтла ($entryTypePlural: $count).',
      few:
          'Вы удаляете из библиотеки всё, что есть у этого тайтла ($entryTypePlural: $count).',
      one:
          'Вы удаляете из библиотеки всё, что есть у этого тайтла: $count $entryType.',
    );
    return '$_temp0\nСам тайтл тоже будет убран из вашей библиотеки.\n\nПримечание: сами файлы не будут удалены.';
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
  String get read_again => 'Читать снова';

  @override
  String get watch_again => 'Смотреть снова';

  @override
  String remove_history_msg(String tab) {
    return 'Удалить историю вкладки $tab? Истории других вкладок останутся.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Удалить обновления вкладки $tab? Обновления других вкладок останутся.';
  }

  @override
  String get ok => 'ОК';

  @override
  String get done => 'Готово';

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
  String update_named(String name) {
    return 'Обновить $name';
  }

  @override
  String get latest => 'Последнее';

  @override
  String get extensions => 'Расширения';

  @override
  String get no_extension_repositories => 'Пока нет репозитория расширений';

  @override
  String get add_repository => 'Добавить репозиторий';

  @override
  String get no_extensions_listed => 'Нет расширений для показа';

  @override
  String get manage_repositories => 'Репозитории';

  @override
  String get migrate => 'Сменить источник';

  @override
  String get mass_migration_title => 'Сменить источник для всех';

  @override
  String get mass_migration_leave_title => 'Прекратить смену источников?';

  @override
  String get mass_migration_leave_msg =>
      'Уже сменившие источник тайтлы останутся так, остальные — как были.';

  @override
  String get mass_migration_preview_items => 'Выберите тайтлы';

  @override
  String get mass_migration_destination_source => 'Новый источник';

  @override
  String get mass_migration_no_library_items => 'В библиотеке нет тайтлов';

  @override
  String get mass_migration_no_destination_sources =>
      'Других установленных источников нет.';

  @override
  String get mass_migration_installed => 'Установлено';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла',
      many: '$count тайтлов',
      few: '$count тайтла',
      one: '$count тайтл',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Выберите новый источник';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Поиск совпадений в $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Тайтл $current из $total';
  }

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
    return 'Выбрано для смены: $count';
  }

  @override
  String get mass_migration_finish_review => 'Завершить просмотр';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Сменить источник у $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Перенос в $source';
  }

  @override
  String get mass_migration_no_items_selected => 'Тайтлы не выбраны.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Меняется тайтл $current из $total';
  }

  @override
  String get mass_migration_complete => 'Источники сменены';

  @override
  String get mass_migration_complete_success_message =>
      'У всех выбранных тайтлов новый источник.';

  @override
  String get mass_migration_complete_partial_message =>
      'Готово, но несколько тайтлов ещё требуют внимания.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Обработано';

  @override
  String get mass_migration_matched => 'Совпало';

  @override
  String get mass_migration_migrated => 'Сменено';

  @override
  String get mass_migration_skipped => 'Пропущено';

  @override
  String get mass_migration_failed => 'Ошибка';

  @override
  String get mass_migration_failed_items => 'Не удалось';

  @override
  String get mass_migration_exit => 'Готово';

  @override
  String get mass_migration_no_destination_match =>
      'Совпадений в источнике назначения не найдено';

  @override
  String get mass_migration_no_destination_chapters =>
      'В новом источнике нет глав, поэтому сменить источник тайтла нельзя.';

  @override
  String get mass_migration_no_destination_episodes =>
      'В новом источнике нет эпизодов, поэтому сменить источник тайтла нельзя.';

  @override
  String mass_migration_query(Object query) {
    return 'Запрос: $query';
  }

  @override
  String get mass_migration_skip => 'Пропустить';

  @override
  String get mass_migration_loading => 'Загрузка...';

  @override
  String get loading => 'Загрузка';

  @override
  String get mass_migration_choose_another_result => 'Выбрать другой результат';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'И ещё $count...';
  }

  @override
  String get mass_migration_unknown_title => 'Неизвестное название';

  @override
  String get mass_migration_unknown_match => 'Неизвестное совпадение';

  @override
  String get mass_migration_unknown_source => 'Неизвестный источник';

  @override
  String get migrate_confirm => 'Сменить источник?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, последний выход — $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'У вас: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'У вас: $count, прочитано до $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'При смене источника загрузки старых тайтлов удаляются.',
      one: 'При смене источника загрузки старого тайтла удаляются.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Закладки, выделения и заметки ($chapters), которых там нет, будут потеряны.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Эпизоды $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Главы $first–$last';
  }

  @override
  String get clean_database => 'Очистить базу данных';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x',
      many: '$x',
      few: '$x',
      one: '$x',
    );
    return 'База данных очищена! Удалено записей: $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Удаляет тайтлы, которых нет в библиотеке, вместе с их историей. Локальные файлы остаются.';

  @override
  String get incognito_mode => 'Режим инкогнито';

  @override
  String get incognito_mode_description =>
      'Приостанавливает запись истории чтения';

  @override
  String mode_turned_off(String mode) {
    return '$mode: выключено';
  }

  @override
  String get downloaded_only => 'Только загруженные';

  @override
  String get downloaded_only_description =>
      'Показывать в библиотеке только скачанные тайтлы';

  @override
  String get download_queue => 'Очередь загрузки';

  @override
  String get categories => 'Категории';

  @override
  String get statistics => 'Статистика';

  @override
  String get stats_days => 'Дни';

  @override
  String get stats_week => 'Неделя';

  @override
  String get stats_month => 'Месяц';

  @override
  String get stats_year => 'Год';

  @override
  String get stats_this_week => 'На этой неделе';

  @override
  String get stats_week_figure => 'за неделю';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'В этом месяце';

  @override
  String get stats_this_year => 'В этом году';

  @override
  String get stats_in_a_row => 'подряд';

  @override
  String get stats_words_saved => 'слов сохранено';

  @override
  String get stats_minutes_a_day => 'Минут в день';

  @override
  String get stats_hours_a_month => 'Часов в месяц';

  @override
  String stats_counted_since(String date) {
    return 'Считается с $date. О том, что было раньше, ничего не известно.';
  }

  @override
  String get stats_nothing => 'Ничего не прочитано и не просмотрено';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString знака',
      many: '$countString знаков',
      few: '$countString знака',
      one: '$countString знак',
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
      other: '$countString слова',
      many: '$countString слов',
      few: '$countString слова',
      one: '$countString слово',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Аудиокнига';

  @override
  String get settings => 'Настройки';

  @override
  String get about => 'О приложении';

  @override
  String get open_source_licenses => 'Лицензии открытого ПО';

  @override
  String get open_source_licenses_subtitle =>
      'Пакеты, на которых построен Tabiyomi, и их лицензии';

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
  String get update_these_titles => 'Обновлять эти тайтлы';

  @override
  String get show_in_the_library => 'Показывать в библиотеке';

  @override
  String get all_categories => 'Все категории';

  @override
  String get all_categories_hint => 'Порядок, добавление, удаление';

  @override
  String category_hidden(String name) {
    return 'Категория «$name» скрыта';
  }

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
  String get dark_mode => 'Тёмный режим';

  @override
  String get follow_system_theme => 'Как на устройстве';

  @override
  String get on => 'Включено';

  @override
  String get off => 'Выключено';

  @override
  String get pure_black_dark_mode => 'Чистый чёрный';

  @override
  String get tint_surfaces_with_palette => 'Тонировать фон';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Окрашивает не только кнопки, но и фон, карточки и панели';

  @override
  String get timestamp => 'Даты';

  @override
  String get relative_timestamp => 'Относительные даты';

  @override
  String get relative_timestamp_short => 'Краткая (Сегодня, Вчера)';

  @override
  String get relative_timestamp_long => 'Длинная (3 дня назад)';

  @override
  String get date_format => 'Формат даты';

  @override
  String get reader => 'Читалка';

  @override
  String get refresh => 'Обновить';

  @override
  String get reader_subtitle => 'Вид, страницы, управление, главы';

  @override
  String get reading_mode_vertical => 'Вертикальный';

  @override
  String get reading_mode_left_to_right => 'Слева направо';

  @override
  String get reading_mode_right_to_left => 'Справа налево';

  @override
  String get reading_mode_vertical_continuous => 'Вертикальная лента';

  @override
  String get reading_mode_webtoon => 'Вебтун';

  @override
  String get double_tap_animation_speed => 'Скорость анимации двойного касания';

  @override
  String get double_tap => 'Двойное касание';

  @override
  String get zoom => 'Увеличение';

  @override
  String get panel_by_panel => 'По кадрам';

  @override
  String get sharpen_pages => 'Повышать резкость нечётких страниц';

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
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'На iPad',
      'other': 'На iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Только по Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Сохранить как архив CBZ';

  @override
  String get delete_download_after_reading =>
      'Удалять загрузку после чтения или просмотра';

  @override
  String get delete_after_reading_slot => 'Какую главу или эпизод удалять';

  @override
  String get delete_after_reading_last =>
      'Только что прочитанную или просмотренную';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'На $n главы или эпизода назад',
      many: 'На $n глав или эпизодов назад',
      few: 'На $n главы или эпизода назад',
      one: 'На $n главу или эпизод назад',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Если оставить несколько законченных глав или эпизодов, к ним можно вернуться без сети.';

  @override
  String get delete_bookmarked_after_reading =>
      'Удалять и главы с эпизодами из закладок';

  @override
  String get auto_download => 'Автозагрузка';

  @override
  String get download_new_chapters => 'Загружать новые главы';

  @override
  String get download_new_chapters_subtitle =>
      'После обновления библиотеки ставить в очередь новые непрочитанные главы тайтлов, которые уже есть в библиотеке';

  @override
  String get download_new_chapters_included => 'Только эти категории';

  @override
  String get download_new_chapters_excluded => 'Кроме этих категорий';

  @override
  String get download_new_chapters_all_categories => 'Все категории';

  @override
  String get download_ahead => 'Загружать вперёд во время чтения';

  @override
  String get download_ahead_subtitle =>
      'Во время чтения загруженной главы тайтла из библиотеки загружать следующие непрочитанные главы.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Следующие главы: $n',
      many: 'Следующие главы: $n',
      few: 'Следующие главы: $n',
      one: 'Следующие главы: $n',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Загружать вперёд при просмотре';

  @override
  String get download_ahead_watching_subtitle =>
      'Во время просмотра загруженного эпизода сериала из библиотеки загружаются следующие непросмотренные.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Следующие эпизоды: $n',
      many: 'Следующие эпизоды: $n',
      few: 'Следующие эпизоды: $n',
      one: 'Следующие эпизоды: $n',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Одновременные загрузки';

  @override
  String get only_include_pinned_sources =>
      'Включать только закрепленные источники';

  @override
  String get nsfw_sources => 'Источники NSFW (18+)';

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
  String get release_notes => 'Что нового';

  @override
  String get logs_on => 'Включить ведение журнала';

  @override
  String get share_app_logs => 'Поделиться журналами приложения';

  @override
  String get no_app_logs => 'Файла logs.txt нет!';

  @override
  String get failed => 'Не удалось!';

  @override
  String n_days_ago(Object days) {
    return '$days дн. назад';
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
  String get source_type_single => 'Один сайт';

  @override
  String get source_type_multi => 'Несколько сайтов';

  @override
  String get source_type_torrent => 'Торрент';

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
  String get source_updated_successfully => 'Источник обновлён';

  @override
  String get source_already_exists => 'Источник уже существует';

  @override
  String get error_when_creating_source => 'Ошибка при создании источника';

  @override
  String get error_when_updating_source => 'Ошибка при обновлении источника';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n главы',
      many: '$n глав',
      few: '$n главы',
      one: '$n глава',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает $count глав',
      many: 'Не хватает $count глав',
      few: 'Не хватает $count глав',
      one: 'Не хватает $count главы',
    );
    return '$_temp0';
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
  String get all_pages => 'Все страницы';

  @override
  String page(Object page) {
    return 'Страница $page';
  }

  @override
  String get global_search => 'Искать во всех источниках';

  @override
  String get color_blend_level => 'Сила тонировки';

  @override
  String get accent_from_covers => 'Цвета из обложек';

  @override
  String get accent_from_covers_subtitle =>
      'Кнопки и ссылки тайтла берут цвет его обложки';

  @override
  String get own_color => 'Свой цвет';

  @override
  String get own_color_hue => 'Оттенок';

  @override
  String get own_color_lightness => 'Яркость';

  @override
  String get own_color_hex => 'Hex-код';

  @override
  String get own_color_hex_help => 'Шесть символов: 0–9 и A–F.';

  @override
  String get own_color_use => 'Применить цвет';

  @override
  String get app_icon => 'Значок';

  @override
  String get app_icon_failed => 'Не удалось сменить значок';

  @override
  String get color_persimmon => 'Хурма';

  @override
  String get color_pine => 'Сосна';

  @override
  String current(Object char) {
    return 'Текущий $char';
  }

  @override
  String finished(Object char) {
    return 'Завершённый $char';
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
  String settings_search_none(String query) {
    return 'Нет настроек по запросу «$query»';
  }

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
    return 'Не удалось загрузить $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Загружено: $done, с ошибкой: $failed';
  }

  @override
  String get waiting_for_wifi => 'Ожидание Wi-Fi';

  @override
  String get waiting_for_network => 'Ожидание сети';

  @override
  String get downloads_wait_for_network =>
      'Нет соединения. Загрузки продолжатся, когда оно появится.';

  @override
  String get download_no_video => 'Источник не вернул видео для загрузки';

  @override
  String get download_source_timeout => 'Источник не ответил вовремя';

  @override
  String get cancel_all_downloads => 'Отменить все загрузки';

  @override
  String get cancel_all_downloads_msg =>
      'Отменить все загрузки в очереди? Уже сохранённое будет удалено.';

  @override
  String get clear_failed_downloads => 'Убрать неудачные';

  @override
  String get clear_failed_downloads_msg =>
      'Убрать неудачные загрузки из очереди?';

  @override
  String update_check_failed(String reason) {
    return 'Не удалось проверить обновления: $reason';
  }

  @override
  String get retry_failed => 'Повторить неудачные';

  @override
  String get backup_created => 'Резервная копия создана';

  @override
  String backup_failed(String reason) {
    return 'Ошибка резервного копирования: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Этот файл не является резервной копией, которую может восстановить приложение.';

  @override
  String restore_failed(String reason) {
    return 'Не удалось восстановить: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Копия восстановлена, но ещё не синхронизирована: $reason\nСледующая синхронизация её отправит.';
  }

  @override
  String get add_chapters => 'Добавить главы';

  @override
  String get delete_chapters => 'Удалить из библиотеки?';

  @override
  String get local_chapters_files_stay =>
      'Сами файлы не удаляются, поэтому повторное сканирование может их вернуть.';

  @override
  String get default0 => 'По умолчанию';

  @override
  String get total_chapters => 'Всего глав';

  @override
  String get total_episodes => 'Общее количество эпизодов';

  @override
  String get import_files => 'Файлы';

  @override
  String get split_epub_chapters => 'Разделить на главы';

  @override
  String get split_epub_chapters_description =>
      'Импортировать каждую главу EPUB как отдельную запись';

  @override
  String get dont_split_epub_chapters => 'Не разделять';

  @override
  String get nothing_read_recently => 'Недавно ничего не читалось';

  @override
  String get nothing_watched_recently => 'Недавно ничего не смотрели';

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
  String get reading => 'Читаю';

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
  String get sync_starting => 'Начало синхронизации...';

  @override
  String get sync_finished => 'Синхронизация завершена';

  @override
  String get sync_pair_anew => 'Связать заново';

  @override
  String get sync_unpaired => 'Связь разорвана';

  @override
  String get sync_away_help => 'Держите оба в одной сети или в Tailscale.';

  @override
  String get sync_away => 'Хост недоступен';

  @override
  String get sync_with_this_device => 'С хостом этого устройства';

  @override
  String sync_with_host(String server) {
    return 'С хостом $server';
  }

  @override
  String get sync_never => 'Ещё не синхронизировано';

  @override
  String sync_last(String when) {
    return 'Последняя синхронизация: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Синхронизировано в $time';
  }

  @override
  String get sync_failed => 'Не удалось синхронизировать';

  @override
  String get sync_restore_in_progress =>
      'Синхронизация пропущена — идёт восстановление';

  @override
  String sync_progress_percent(Object percent) {
    return 'Синхронизация… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Синхронизация…';

  @override
  String get sync_button_sync => 'Синхронизировать';

  @override
  String get sync_button_upload => 'Только выгрузить';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютера',
      'other': 'устройства',
    });
    return 'Хост перенимает библиотеку этого $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Данные этого устройства заменят данные хоста во всём, что есть и там. На хосте ничего не удаляется.';

  @override
  String get sync_button_download => 'Только загрузить';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютер',
      'other': 'устройство',
    });
    return 'Этот $_temp0 получает всё от хоста';
  }

  @override
  String get sync_button_download_info =>
      'Забирает всё с хоста. На этом устройстве ничего не удаляется.';

  @override
  String get sync_status_unauthorized => 'Свяжите с хостом заново.';

  @override
  String get sync_on => 'Синхронизировать само';

  @override
  String get sync_auto => 'Также пока приложение открыто';

  @override
  String get sync_once => 'Один раз, в одну сторону';

  @override
  String get sync_devices => 'Устройства';

  @override
  String get sync_when_info =>
      'При открытии приложения, выходе из него и возвращении';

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
  String get description => 'Описание';

  @override
  String get reorder_navigation => 'Настроить навигацию';

  @override
  String get reorder_navigation_description =>
      'Перестройте и настройте каждую навигацию в соответствии с вашими потребностями';

  @override
  String get nav_always_shown => 'Всегда показывается';

  @override
  String get nav_not_shown => 'Нет на панели';

  @override
  String nav_shown_as(String name) {
    return 'На панели как «$name»';
  }

  @override
  String get nav_order_help =>
      'Перетащите, чтобы изменить порядок. «Библиотека» и «Активность» называются по разделу, если включён только он.';

  @override
  String get tab_bar => 'Панель вкладок';

  @override
  String get tab_bar_glass => 'Стеклянная';

  @override
  String get tab_bar_plain => 'Обычная';

  @override
  String get tab_bar_small => 'Маленькая';

  @override
  String get show_updates_badge => 'Показывать значок новых глав';

  @override
  String get show_updates_badge_description =>
      'Считает главы, найденные с момента последнего открытия раздела обновлений';

  @override
  String get full_screen_player => 'Использовать полноэкранный режим';

  @override
  String episode_progress(Object n) {
    return 'на $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n эпизода',
      many: '$n эпизодов',
      few: '$n эпизода',
      one: '$n эпизод',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает $count эпизодов',
      many: 'Не хватает $count эпизодов',
      few: 'Не хватает $count эпизодов',
      one: 'Не хватает $count эпизода',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Источники манги';

  @override
  String get anime_sources => 'Источники аниме';

  @override
  String get novel_sources => 'Источники ранобэ';

  @override
  String get anime_extensions => 'Расширения аниме';

  @override
  String get manga_extensions => 'Расширения манги';

  @override
  String get novel_extensions => 'Расширения ранобэ';

  @override
  String get extension_settings => 'Настройки расширения';

  @override
  String get anime => 'Аниме';

  @override
  String get manga => 'Манга';

  @override
  String get novel => 'Ранобэ';

  @override
  String get library_no_category_exist => 'У вас ещё нет категорий';

  @override
  String get watching => 'Смотрю';

  @override
  String get plan_to_watch => 'Планирую посмотреть';

  @override
  String get re_watching => 'Пересмотр';

  @override
  String get episodes => 'Эпизоды';

  @override
  String get download => 'Загрузить';

  @override
  String get upload => 'Отправить';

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
    return 'Дважды коснитесь, чтобы искать везде: $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Подсказка о поиске двойным касанием';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Показывать подсказку во вкладке «Библиотека» о том, что двойное касание открывает глобальный поиск';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" уже в вашей библиотеке из $source.';
  }

  @override
  String get add_anyway => 'Всё равно добавить';

  @override
  String get extension_detail => 'О расширении';

  @override
  String get scale_type => 'Тип масштабирования';

  @override
  String get scale_type_fit_screen => 'По размеру экрана';

  @override
  String get scale_type_stretch => 'Заполнить';

  @override
  String get scale_type_fit_width => 'По ширине';

  @override
  String get scale_type_fit_height => 'По высоте';

  @override
  String get scale_type_original_size => 'Оригинальный размер';

  @override
  String get page_preload_amount => 'Страниц загружать заранее';

  @override
  String get page_preload_amount_subtitle =>
      'Количество страниц для предварительной загрузки при чтении. Большие значения обеспечивают более плавное чтение, но требуют больше кэша и сетевого трафика.';

  @override
  String get image_loading_error => 'Это изображение не удалось загрузить';

  @override
  String get page_error_no_connection => 'Нет соединения';

  @override
  String get page_error_busy => 'Сервер перегружен';

  @override
  String get page_error_not_found => 'Страница не найдена';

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
  String get check_for_app_updates =>
      'Проверять обновления приложения при запуске';

  @override
  String get reading_mode => 'Режим чтения';

  @override
  String get custom_filter => 'Свой фильтр';

  @override
  String get background_from_page => 'По странице';

  @override
  String get background_from_page_hint =>
      'Страницы берут цвет своих краёв; ленты остаются чёрными';

  @override
  String get background_color => 'Цвет фона';

  @override
  String get white => 'Белый';

  @override
  String get black => 'Чёрный';

  @override
  String get grey => 'Серый';

  @override
  String get automaic => 'Автоматический';

  @override
  String get load_more => 'Загрузить ещё';

  @override
  String get cancel_all_for_this_series => 'Отменить всё для этого тайтла';

  @override
  String get move_to_top => 'Переместить в начало';

  @override
  String get move_series_to_top => 'Переместить тайтл наверх';

  @override
  String get move_to_bottom => 'Переместить в конец';

  @override
  String get move_series_to_bottom => 'Переместить тайтл вниз';

  @override
  String get login => 'Войти';

  @override
  String login_into(Object tracker) {
    return 'Войти в $tracker';
  }

  @override
  String get email_adress => 'Адрес электронной почты';

  @override
  String get wrong_email_or_password => 'Неверный e-mail или пароль';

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
  String get backup_now_without_keys => 'Всё, кроме ключей и входов';

  @override
  String get backup_now_all => 'Всё, с ключами и входами';

  @override
  String get back_up_now => 'Создать копию';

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
      'В системе нет службы связки ключей (напр. gnome-keyring или kwallet в Linux), пароль не может быть сохранён безопасно.\n\nСохранить в незашифрованном виде в базе данных приложения? Его сможет прочитать любой, у кого есть доступ к данным приложения на этом устройстве.';

  @override
  String get backup_store_unencrypted => 'Сохранить без шифрования';

  @override
  String get enter_backup_password => 'Введите пароль резервной копии';

  @override
  String get incorrect_password_try_again =>
      'Неверный пароль, попробуйте ещё раз.';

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
      'Держите копии резервных копий и в других местах';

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
  String get restore_sync_question_title => 'Синхронизировать восстановление?';

  @override
  String get restore_sync_question_message_replace =>
      'Это устройство синхронизируется с другими вашими устройствами. Отправить восстановленную библиотеку сейчас? То, что есть в резервной копии, заменит данные на них; тайтлы, которых в ней нет, останутся там. Иначе ничего не отправится.';

  @override
  String get restore_sync_question_message_merge =>
      'Это устройство синхронизируется с другими вашими устройствами. Синхронизировать изменения этого восстановления сейчас? Более новые данные на них сохранятся. Иначе изменения отправятся при следующей синхронизации.';

  @override
  String get restore_sync_question_skip => 'Не сейчас';

  @override
  String get restore_sync_question_confirm => 'Да, синхронизировать';

  @override
  String get restore_sync_disabled_question_title => 'Синхронизация отключена';

  @override
  String get restore_sync_disabled_question_message =>
      'Синхронизация выключена. Включить её и отправить восстановленные данные?';

  @override
  String get restore_sync_question_reenable =>
      'Да, включить и синхронизировать';

  @override
  String get restore_sync_question_keep_disabled => 'Оставить отключённой';

  @override
  String get restore_sync_uploading => 'Синхронизация восстановленных данных…';

  @override
  String get restore_sync_upload_success =>
      'Восстановленные данные синхронизированы';

  @override
  String get services => 'Сервисы';

  @override
  String get tracking_warning_info =>
      'То, что вы читаете или смотрите, отправляется на эти сайты. Привяжите тайтл через «Трекинг» на его странице.';

  @override
  String get use_page_tap_zones => 'Листать касанием по краям';

  @override
  String get manage_trackers => 'Управление трекерами';

  @override
  String get restore => 'Восстановить';

  @override
  String get restore_here => 'Восстановить здесь';

  @override
  String get save_as => 'Сохранить как';

  @override
  String get backups => 'Резервные копии';

  @override
  String get by_name => 'По имени';

  @override
  String get chapter_order => 'Порядок глав';

  @override
  String get sort_in_order => 'По порядку';

  @override
  String get sort_by_date => 'По дате';

  @override
  String get sort_by_group => 'По группе';

  @override
  String get sort_first_to_last => 'От первой к последней';

  @override
  String get sort_last_to_first => 'От последней к первой';

  @override
  String get sort_oldest_first => 'Сначала старые';

  @override
  String get sort_newest_first => 'Сначала новые';

  @override
  String get sort_a_to_z => 'От А до Я';

  @override
  String get sort_z_to_a => 'От Я до А';

  @override
  String get use_for_all_manga => 'Для всей манги';

  @override
  String get use_for_all_novels => 'Для всех ранобэ';

  @override
  String get use_for_all_anime => 'Для всего аниме';

  @override
  String get default_order_changed => 'Порядок по умолчанию изменён';

  @override
  String get installed => 'Установлено';

  @override
  String get auto_scroll => 'Автопрокрутка';

  @override
  String get auto_scroll_continuous_only =>
      'Только при чтении в непрерывном режиме';

  @override
  String get video_audio => 'Аудио';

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
  String get default_playback_speed_length => 'Скорость по умолчанию';

  @override
  String get updateProgressAfterReading => 'Обновить прогресс после чтения';

  @override
  String get no_sources_installed => 'Источники не установлены!';

  @override
  String get show_extensions => 'Показать расширения';

  @override
  String get skip_back_forward_by => 'Перемотка назад и вперёд на';

  @override
  String get skip_back_forward_by_info =>
      'В плеере, на экране блокировки и при чтении вслух';

  @override
  String get enable_auto_skip => 'Пропускать автоматически';

  @override
  String get aniskip_button_timeout => 'Кнопка пропуска видна';

  @override
  String get skip_opening => 'Пропустить опенинг';

  @override
  String get skip_ending => 'Пропустить эндинг';

  @override
  String get skip_recap => 'Пропустить повтор';

  @override
  String get openings_endings => 'Опенинги и эндинги';

  @override
  String get enable_auto_skip_info =>
      'Если выключено, показывается кнопка «Пропустить»';

  @override
  String get aniskip_about => 'Время, отмеченное зрителями, для многих аниме';

  @override
  String get aniskip_searching => 'Ищем этот эпизод…';

  @override
  String get aniskip_no_times => 'Нет времени для этого эпизода';

  @override
  String get aniskip_no_show => 'Сериал не найден';

  @override
  String get aniskip_failed => 'AniSkip недоступен';

  @override
  String get aniskip_show => 'Сериал';

  @override
  String get own_skip_times => 'Своё время этого сериала';

  @override
  String get own_skip_times_info => 'Используется там, где в AniSkip его нет.';

  @override
  String get skip_button_jumps => 'Кнопка «Пропустить» перематывает на';

  @override
  String get skip_part_opening => 'Опенинг';

  @override
  String get skip_part_ending => 'Эндинг';

  @override
  String get skip_part_recap => 'Повтор';

  @override
  String get skip_starts_at => 'Начало';

  @override
  String get skip_ending_too_long =>
      'Не пропущено: эндинг должен быть короче половины эпизода';

  @override
  String get skip_ending_too_long_file =>
      'Не пропущено: эндинг должен быть короче половины файла';

  @override
  String get opening_skipped => 'Опенинг пропущен';

  @override
  String get ending_skipped => 'Эндинг пропущен';

  @override
  String get recap_skipped => 'Повтор пропущен';

  @override
  String get fullscreen => 'Полноэкранный режим';

  @override
  String get fullscreen_wayland_info =>
      'В Wayland не применяется при открытии: перевод окна в полноэкранный режим может заморозить приложение (ошибка Flutter)';

  @override
  String get update_library => 'Обновить библиотеку';

  @override
  String get update_category => 'Обновить категорию';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · ошибок: $failed',
      many: ' · ошибок: $failed',
      few: ' · ошибок: $failed',
      one: ' · ошибок: $failed',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'Библиотека уже обновляется';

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
  String get cover_save_failed => 'Не удалось сохранить обложку';

  @override
  String get cover_share_failed => 'Не удалось поделиться обложкой';

  @override
  String get set_as_cover => 'Установить как обложку';

  @override
  String get use_this_as_cover_art => 'Использовать это как обложку?';

  @override
  String get save => 'Сохранить';

  @override
  String get picture_saved => 'Изображение сохранено';

  @override
  String get picture_saved_to_photos => 'Изображение сохранено в «Фото»';

  @override
  String get cover_updated => 'Обложка обновлена';

  @override
  String get cover_removed => 'Обложка удалена';

  @override
  String cover_too_large(String size) {
    return 'Обложка больше 5 МБ ($size МБ), поэтому пропущена.';
  }

  @override
  String get all => 'Все';

  @override
  String tv_category_hidden(Object name) {
    return '«$name» скрыта · чтобы вернуть, удерживайте OK на «Все»';
  }

  @override
  String get tv_no_hidden_categories => 'Нет скрытых категорий';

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
  String get custom_color_filter => 'Свой цветной фильтр';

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
    return 'Не удалось загрузить шрифт $name';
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
  String get horizontal_continious => 'Горизонтальная лента';

  @override
  String get edit_code => 'Редактировать код';

  @override
  String get subtitles_on_by_default => 'Включать субтитры';

  @override
  String get subtitles_on_by_default_info =>
      'Если выключено, эпизоды начинаются без субтитров, пока вы не выберете дорожку';

  @override
  String get use_libass => 'Оформленные субтитры (ASS)';

  @override
  String get use_libass_info =>
      'Рисует субтитры их шрифтами, цветами и на их местах. Если выключено, это простой текст в вашем стиле.';

  @override
  String get override_ass_subtitles => 'Использовать мой стиль субтитров';

  @override
  String get override_ass_subtitles_info =>
      'Применяет ваш размер и цвета ко всем субтитрам, включая ASS. Если выключено, субтитры используют свой стиль';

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
  String get advanced => 'Дополнительно';

  @override
  String n_hour_ago(Object hour) {
    return '$hour час назад';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours ч назад';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute минуту назад';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes мин назад';
  }

  @override
  String n_day_ago(Object day) {
    return '$day день назад';
  }

  @override
  String get now => 'сейчас';

  @override
  String get storage => 'Хранилище';

  @override
  String get cache_cleared => 'Кэш очищен';

  @override
  String get clear_cache => 'Очистить кэш';

  @override
  String get backup_source_accounts_info =>
      'Учётные записи, введённые в настройках источника, сохраняются, только если у резервной копии есть пароль';

  @override
  String get backup_keys_and_sign_ins => 'Ключи и входы';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Трекеры, cookie, ключи переводчика, ИИ и озвучки';

  @override
  String get backup_keys_locked_note =>
      'Файл защищён паролем. Без этого пароля его никто не откроет.';

  @override
  String get backup_lock_title => 'Защитить копию паролем';

  @override
  String get backup_lock_info =>
      'Без этого пароля файл никто не откроет, даже чтобы вернуть вашу библиотеку. Сохраните его в надёжном месте.';

  @override
  String get backup_use_saved_password => 'Мой пароль резервных копий';

  @override
  String get backup_creating => 'Создание резервной копии…';

  @override
  String get backup_opening => 'Открытие резервной копии…';

  @override
  String get backup_locked_keys_info =>
      'В этой копии есть ключи и входы. Введите пароль, которым она защищена.';

  @override
  String get backup_damaged =>
      'Этот файл резервной копии повреждён или неполон.';

  @override
  String get backup_holds => 'В этой копии:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count входа',
      many: '$count входов',
      few: '$count входа',
      one: '$count вход',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ключа',
      many: '$count ключей',
      few: '$count ключа',
      one: '$count ключ',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookie для $count сайтов',
      many: 'Cookie для $count сайтов',
      few: 'Cookie для $count сайтов',
      one: 'Cookie для $count сайта',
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
      other: 'cookie $count сайтов',
      many: 'cookie $count сайтов',
      few: 'cookie $count сайтов',
      one: 'cookie $count сайта',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'На этом устройстве другие для: $names.';
  }

  @override
  String get backup_keep_device => 'Оставить на устройстве';

  @override
  String get backup_use_file => 'Взять из копии';

  @override
  String get backup_came_along => 'Восстановлено:';

  @override
  String get backup_nothing_came => 'Входы и ключи не менялись.';

  @override
  String get backup_by_hand =>
      'Осталось сделать вручную: заново выполнить сопряжение для синхронизации, если вы ею пользуетесь; снова загрузить или импортировать главы, эпизоды и книги; настроить читалку книг — её настройки каждое устройство хранит само.';

  @override
  String get backup_keys_not_saved =>
      'Некоторые ключи или входы не удалось сохранить на этом устройстве. Введите их снова в Настройках.';

  @override
  String get backup_password_missing =>
      'на этом устройстве нет пароля. Задайте его снова в разделе «Резервные копии и синхронизация».';

  @override
  String get create => 'Создать';

  @override
  String get downloads_are_limited_to_wifi =>
      'Загрузки ограничены только Wi-Fi';

  @override
  String get android_proxy_server =>
      'Прокси-сервер Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Получить сервер синхронизации здесь';

  @override
  String get undefined => 'Не определено';

  @override
  String get remove_extensions_repo => 'Удалить URL репозитория';

  @override
  String get url_cannot_be_empty => 'URL не может быть пустым';

  @override
  String get repo_url => 'Адрес репозитория';

  @override
  String get invalid_url_format => 'Неверный формат URL';

  @override
  String get repo_url_hint => 'Адрес репозитория или сайта';

  @override
  String get invalid_repo_source => 'Неверный источник — удалите его';

  @override
  String get clear_all_sources => 'Очистить все источники';

  @override
  String get clear_all_sources_msg =>
      'Удаляет все источники, включая установленные расширения';

  @override
  String get clear_all_sources_confirm =>
      'Будут удалены все источники, включая установленные расширения и написанные вами в редакторе кода. Это нельзя отменить. Продолжить?';

  @override
  String get sources_cleared => 'Источники удалены!';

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
  String get genre_search_source => 'Открыть в источнике';

  @override
  String get source_not_added => 'Источник не установлен';

  @override
  String get chapter_has_no_text => 'В этой главе нет текста.';

  @override
  String get load_own_subtitles => 'Загрузить свои собственные субтитры...';

  @override
  String get search_subtitles => 'Искать субтитры онлайн...';

  @override
  String get find_subtitles => 'Найти субтитры';

  @override
  String get subtitle_fits => 'Подходит к этому видео';

  @override
  String get subtitle_hearing => 'для слабослышащих';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Первая строка';

  @override
  String get subtitle_second_line => 'Вторая строка';

  @override
  String get subtitle_by_itself =>
      'Автоматически искать субтитры следующего эпизода';

  @override
  String get subtitle_word_timeout => 'нет ответа';

  @override
  String get subtitle_word_limit => 'лимит';

  @override
  String get subtitle_word_refused => 'отказано';

  @override
  String get subtitle_word_unreachable => 'нет сети';

  @override
  String get subtitle_word_key => 'ключ отклонён';

  @override
  String get subtitle_switch_off => 'Отключить';

  @override
  String get subtitle_switch_on => 'Включить';

  @override
  String get subtitle_add_key => 'Добавить ключ';

  @override
  String get subtitle_change_key => 'Изменить ключ';

  @override
  String get subtitle_keys => 'Ключи источников субтитров';

  @override
  String get subtitle_key_added => 'Добавлен';

  @override
  String get subtitle_key_missing => 'Не добавлен';

  @override
  String get subtitle_key_unchecked =>
      'Сохранён, но сейчас проверить не удалось';

  @override
  String get subtitle_key => 'Ключ';

  @override
  String get subtitle_second_delay => 'Задержка второй строки';

  @override
  String get learning_line_back => 'Предыдущая реплика';

  @override
  String get learning_line_again => 'Ещё раз';

  @override
  String get learning_line_next => 'Следующая реплика';

  @override
  String get learning_hold_to_see => 'Удерживайте, чтобы увидеть реплику';

  @override
  String get learning_all_lines => 'Все реплики';

  @override
  String get learning_search_lines => 'Поиск по репликам';

  @override
  String get learning_timing => 'Синхронизация';

  @override
  String get learning_tap_heard => 'Нажмите на реплику, которую слышите';

  @override
  String get learning_tap_heard_info =>
      'Видео идёт дальше. Субтитры сдвигаются так, чтобы эта реплика звучала сейчас.';

  @override
  String learning_later(String seconds) {
    return 'Сейчас на $seconds с позже, чем в файле';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Сейчас на $seconds с раньше, чем в файле';
  }

  @override
  String get learning_lines_so_far =>
      'Эти субтитры внутри видеофайла, поэтому реплики появляются по мере проигрывания';

  @override
  String get learning_lines_pictures =>
      'Эти субтитры — картинки, список составить нельзя';

  @override
  String get learning_lines_none => 'Субтитры не включены';

  @override
  String get learning_no_words => 'Здесь слов не найдено';

  @override
  String get learning_read_failed => 'Не удалось прочитать картинку';

  @override
  String extension_notes(Object notes) {
    return 'Примечания: $notes';
  }

  @override
  String get unsupported_repo =>
      'Этот репозиторий не является поддерживаемым индексом расширений.';

  @override
  String get adding_repo => 'Добавление репозитория...';

  @override
  String get repo_unreachable =>
      'Репозиторий недоступен. Проверьте соединение.';

  @override
  String get end_of_chapter => 'Конец главы';

  @override
  String get chapter_completed => 'Глава завершена';

  @override
  String get continue_to_next_chapter =>
      'Продолжайте, чтобы читать следующую главу';

  @override
  String get no_next_chapter => 'Нет следующей главы';

  @override
  String get nothing_to_resume => 'Пока нечего продолжать';

  @override
  String get you_have_finished_reading => 'Вы закончили чтение';

  @override
  String get return_to_the_list_of_chapters => 'Вернуться к списку глав';

  @override
  String get read_next => 'Читать дальше';

  @override
  String get watch_next => 'Смотреть дальше';

  @override
  String count_left(int count) {
    return 'Осталось: $count';
  }

  @override
  String percent_left(int percent) {
    return 'Осталось $percent%';
  }

  @override
  String n_downloaded(int count) {
    return 'Загружено: $count';
  }

  @override
  String n_unread(int count) {
    return 'Непрочитано: $count';
  }

  @override
  String n_unwatched(int count) {
    return 'Не просмотрено: $count';
  }

  @override
  String get hwdec => 'Аппаратный декодер';

  @override
  String get enable_hardware_accel => 'Аппаратное ускорение';

  @override
  String get enable_hardware_accel_info =>
      'Переключите, если видео дёргается, искажается или вылетает';

  @override
  String get track_library_navigate => 'Показать в библиотеке';

  @override
  String get track_library_add_confirm => 'Добавить этот тайтл в библиотеку?';

  @override
  String get tracker_not_signed_in =>
      'Вход не выполнен. Войдите в Настройки > Отслеживание.';

  @override
  String tracker_linked(String tracker) {
    return 'Привязано к $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Отметить $range прочитанными';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Отметить $range просмотренными';
  }

  @override
  String get tracker_unlink => 'Отвязать';

  @override
  String get tracker_not_on_list => 'Нет в вашем списке';

  @override
  String get tracker_checking => 'Проверка вашего списка…';

  @override
  String get tracker_check_failed => 'Не удалось проверить ваш список';

  @override
  String tracker_add_as(String tracker) {
    return 'Добавить в $tracker со статусом';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Вы на эпизоде $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Вы на главе $number';
  }

  @override
  String get tracker_is_this_it => 'Это то, что нужно?';

  @override
  String get tracker_link_it => 'Да, привязать';

  @override
  String get tracker_search_another => 'Искать другое';

  @override
  String get tracker_finished => 'Завершено';

  @override
  String get format_ona => 'Веб-сериал';

  @override
  String get format_movie => 'Фильм';

  @override
  String get format_tv => 'Телесериал';

  @override
  String get format_special => 'Спецвыпуск';

  @override
  String get format_music => 'Музыкальный клип';

  @override
  String get format_one_shot => 'Ваншот';

  @override
  String get format_light_novel => 'Ранобэ';

  @override
  String get tracker_airing => 'Выходит';

  @override
  String get tracker_not_out => 'Ещё не вышло';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired из $count эпизодов';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Открыть в $tracker';
  }

  @override
  String get tracker_stop_info => 'Ваш список на сайте не изменится';

  @override
  String get tracker_remove_from_list => 'Удалить из моего списка';

  @override
  String get tracker_remove_info => 'Удалит там статус, оценку и даты';

  @override
  String tracker_removed(String tracker) {
    return 'Удалено из вашего списка в $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Не удалось удалить из вашего списка в $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Отслеживание в $tracker прекращено';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'Сезон $number в $tracker — отдельная запись';
  }

  @override
  String get tracker_link => 'Привязать';

  @override
  String tracker_link_season(int number) {
    return 'Привязать сезон $number';
  }

  @override
  String get tracker_link_all => 'Да, привязать все';

  @override
  String get tracker_link_all_seasons => 'Привязать все сезоны';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Сезоны на $tracker не сходятся с эпизодами здесь';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'Сезоны на $tracker не загрузились';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries записи',
      many: '$entries записей',
      few: '$entries записи',
      one: '$entries запись',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes эпизода',
      many: '$episodes эпизодов',
      few: '$episodes эпизода',
      one: '$episodes эпизод',
    );
    return '$tracker · $_temp0, $_temp1';
  }

  @override
  String tracker_your_number_of(
    String kind,
    int here,
    int number,
    String season,
  ) {
    return 'Ваш $here-й — это $number-й из «$season»';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Ваш $here-й здесь $number-й';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отметить $count предыдущих как завершённые',
      many: 'Отметить $count предыдущих как завершённые',
      few: 'Отметить $count предыдущих как завершённые',
      one: 'Отметить $count предыдущий как завершённый',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Здесь вы посмотрели до $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count других сезона',
      many: '$count других сезонов',
      few: '$count других сезона',
      one: '$count другой сезон',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first–$last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Начинается с эпизода $number';
  }

  @override
  String get tracker_begins_title => 'Начинается с эпизода';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count следующих сезона',
      many: '$count следующих сезонов',
      few: '$count следующих сезона',
      one: '$count следующий сезон',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предыдущих сезона',
      many: '$count предыдущих сезонов',
      few: '$count предыдущих сезона',
      one: '$count предыдущий сезон',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Сериалы и фильмы';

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
  String get rpc_show_title => 'Показывать название текущего тайтла в Discord';

  @override
  String get rpc_show_cover_image =>
      'Показывать текущее изображение обложки в Discord';

  @override
  String get enable_mpv => 'Включить шейдеры / скрипты mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Свои кнопки работают, только пока это включено. Нажмите, чтобы открыть «Дополнительно».';

  @override
  String get mpv_info => 'Поддерживает скрипты .js в mpv/scripts/';

  @override
  String get mpv_redownload => 'Восстановить файлы mpv';

  @override
  String get mpv_redownload_info => 'Заменяет старые файлы конфигурации новыми';

  @override
  String get mpv_download => 'mpv нужны файлы настроек. Добавить их сейчас?';

  @override
  String get mpv_reset_message =>
      'mpv.conf, input.conf, шейдеры и скрипты будут заменены поставляемыми с приложением. Ваши изменения в них пропадут.';

  @override
  String get mpv_config_ready => 'Файлы конфигурации MPV готовы';

  @override
  String get mpv_config_folder_failed =>
      'Не удалось открыть папку mpv. Проверьте, разрешён ли приложению доступ к памяти.';

  @override
  String get custom_buttons => 'Свои кнопки';

  @override
  String get custom_buttons_info =>
      'Запуск кода Lua своими кнопками. Добавляйте только код, которому доверяете';

  @override
  String get custom_buttons_edit => 'Свои кнопки';

  @override
  String get custom_buttons_add => 'Добавить кнопку';

  @override
  String get custom_buttons_added => 'Кнопка добавлена!';

  @override
  String get custom_buttons_delete => 'Удалить кнопку';

  @override
  String get custom_buttons_text => 'Текст кнопки';

  @override
  String get custom_buttons_text_req => 'Требуется текст кнопки';

  @override
  String get custom_buttons_js_code => 'Код Lua';

  @override
  String get custom_buttons_js_code_req => 'Нужен код Lua';

  @override
  String get custom_buttons_js_code_long => 'Код Lua (при долгом нажатии)';

  @override
  String get custom_buttons_startup => 'Код Lua (при запуске)';

  @override
  String get custom_buttons_add_warning =>
      'Эта кнопка выполняет код Lua ниже в видеоплеере, а он может получить доступ к вашим файлам и запускать программы. Добавляйте её, только если доверяете источнику этой ссылки.';

  @override
  String get enable_gpu_next => 'Включить gpu-next (только Android)';

  @override
  String get enable_gpu_next_info => 'Новый движок рендеринга видео';

  @override
  String get debanding => 'Устранение полос';

  @override
  String get debanding_none => 'Нет';

  @override
  String get use_yuv420p => 'Использовать формат пикселей YUV420P';

  @override
  String get use_yuv420p_info =>
      'Может исправить чёрные экраны на некоторых видеокодеках, также может улучшить производительность за счет качества';

  @override
  String get audio_preferred_languages => 'Предпочитаемые языки';

  @override
  String get audio_languages_help =>
      'Видео с несколькими аудиодорожками начинается с первого из этих языков, который в нём есть.';

  @override
  String get enable_audio_pitch_correction =>
      'Включить коррекцию высоты тона аудио';

  @override
  String get enable_audio_pitch_correction_info =>
      'Предотвращает высокий тон аудио на более высоких скоростях и низкий на более низких скоростях';

  @override
  String get audio_channels => 'Аудиоканалы';

  @override
  String get audio_channels_auto => 'Авто';

  @override
  String get audio_channels_auto_safe => 'Авто (безопасно)';

  @override
  String get audio_channels_mono => 'Моно';

  @override
  String get audio_channels_stereo => 'Стерео';

  @override
  String get audio_channels_reverse_stereo => 'Стерео наоборот';

  @override
  String get volume_boost_cap => 'Предел усиления громкости';

  @override
  String get subtitle_delay => 'Задержка';

  @override
  String get subtitle_timing => 'Синхронизация субтитров';

  @override
  String get timing => 'Синхронизация';

  @override
  String get audio_delay => 'Задержка звука';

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
  String get stats_toggle => 'Статистика вкл/выкл';

  @override
  String stats_page(int page) {
    return 'Страница статистики $page';
  }

  @override
  String get clear_shaders => 'Убрать шейдеры';

  @override
  String get video_fit => 'Масштабирование';

  @override
  String get calendar_info =>
      'Даты берутся из источника, Bangumi или AniList. Если они их не называют, дата рассчитана по прошлым выпускам.';

  @override
  String in_n_day(Object days) {
    return 'через $days день';
  }

  @override
  String in_n_days(Object days) {
    return 'через $days дн.';
  }

  @override
  String get clear_library => 'Очистить библиотеку';

  @override
  String get clear_library_desc =>
      'Выберите очистку всех записей манги, аниме и/или ранобэ';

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
  String get watch_order_incomplete => 'Некоторых тайтлов может не хватать';

  @override
  String watch_order_season(int number) {
    return 'Сезон $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Эпизод $number';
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
      'Удалить локальные папки и архивы из библиотеки';

  @override
  String get clear_local_library_msg =>
      'Локальные папки и архивы будут удалены из библиотеки. Прогресс чтения тайтлов из папок сохраняется, и следующее сканирование не добавит их снова. Импортированные тайтлы удаляются вместе с копиями их файлов, хранящимися в приложении; файлы в ваших папках останутся.';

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
      'Проверка Cloudflare. Добавьте URL обхода в Настройки > Источники.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Срок действия токена $tracker истёк';
  }

  @override
  String get video_list_empty => 'Список видео пуст';

  @override
  String get video_ended_early => 'Видео закончилось раньше времени';

  @override
  String get show_controls => 'Показать управление';

  @override
  String get hide_controls => 'Скрыть управление';

  @override
  String could_not_launch_url(Object url) {
    return 'Не удалось открыть $url';
  }

  @override
  String get text_align => 'Выравнивание текста';

  @override
  String get text_align_left => 'По левому краю';

  @override
  String get text_align_center => 'По центру';

  @override
  String get text_align_right => 'По правому краю';

  @override
  String get text_align_justify => 'По ширине';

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
  String get forceLandscapeMode => 'Принудительный альбомный режим';

  @override
  String get remember_player_volume => 'Запоминать громкость';

  @override
  String get picture_in_picture => 'Картинка в картинке';

  @override
  String get pip_on_leave => 'Картинка в картинке при выходе';

  @override
  String get pip_on_leave_info =>
      'При переходе на экран «Домой» видео продолжается в маленьком окне';

  @override
  String get keep_audio_in_background => 'Звук в фоне';

  @override
  String get keep_audio_in_background_info =>
      'Когда вы блокируете телефон или уходите из приложения без «картинки в картинке», звук продолжается и управляется с экрана блокировки. Если выключено, видео ждёт вашего возвращения на паузе.';

  @override
  String get remember_player_volume_subtitle =>
      'Начинать каждый эпизод с громкости, на которой закончился предыдущий';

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
      'Аутентифицируйтесь, чтобы разблокировать Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi заблокирован';

  @override
  String get authenticating => 'Идёт аутентификация...';

  @override
  String get lock => 'Блокировка';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get reader_locked_hint =>
      'Экран заблокирован. Удерживайте, затем коснитесь замка, чтобы разблокировать.';

  @override
  String get security => 'Безопасность';

  @override
  String get auth_to_change_security_setting =>
      'Аутентифицируйтесь, чтобы изменить настройки безопасности';

  @override
  String get auth_locked_out =>
      'Слишком много попыток. Подождите или сначала разблокируйте устройство код-паролем.';

  @override
  String get auth_failed =>
      'Не удалось подтвердить, что это вы. Попробуйте ещё раз.';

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
      'Скрывает приложение в переключателе приложений.';

  @override
  String get secure_screen_subtitle_android =>
      'Скрывает приложение в переключателе приложений, на снимках и записях экрана.';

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
  String get background_casting => 'Трансляция на телевизор';

  @override
  String get background_cancel_downloads => 'Отменить загрузки';

  @override
  String get background_stop_update => 'Остановить обновление';

  @override
  String get hide_notification_content => 'Скрывать содержимое уведомлений';

  @override
  String get hide_notification_content_subtitle =>
      'В уведомлениях показывается, что делает приложение, без названий тайтлов и глав';

  @override
  String get require_biometric_or_device_credential =>
      'Требуется биометрическая аутентификация или учётные данные устройства для открытия приложения';

  @override
  String get biometric_or_device_credential_not_available =>
      'Биометрическая аутентификация недоступна на этом устройстве';

  @override
  String get app_lock_description =>
      'Запрашивает разблокировку при открытии приложения и при возвращении в него после заданной задержки.';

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
  String get mean_per_title => 'Среднее на тайтл';

  @override
  String get completion_rate => 'Процент завершения';

  @override
  String get watching_time => 'Время просмотра';

  @override
  String get reading_time => 'Время чтения';

  @override
  String duration_days(int count) {
    return '$count д';
  }

  @override
  String duration_hours(int count) {
    return '$count ч';
  }

  @override
  String duration_minutes(int count) {
    return '$count мин';
  }

  @override
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes мин $seconds с';
  }

  @override
  String get read_percentage => 'Процент прочитанного';

  @override
  String get watched_percentage => 'Процент просмотренного';

  @override
  String get entries => 'Тайтлы';

  @override
  String get android_proxy_server_mihon => 'Android прокси-сервер (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Загрузите и настройте прокси-сервер, необходимый для использования расширений Mihon';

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
  String get up_to_date => 'Актуальная версия';

  @override
  String get detect_files_in_selected_folder =>
      'Обнаружить файлы в выбранной папке';

  @override
  String get preparing_download => 'Подготовка к загрузке...';

  @override
  String get install_location => 'Место установки';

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
      'Не получилось. Проверьте соединение и доступ к папке на запись, затем попробуйте снова.';

  @override
  String get proxy_server_ip_hint =>
      'IP-адрес сервера (например, 10.0.0.5 или https://example.com)';

  @override
  String get not_configured => 'Не настроено';

  @override
  String get stop => 'Остановить';

  @override
  String get webview => 'Веб-просмотр';

  @override
  String get website => 'Сайт';

  @override
  String get sort_and_display => 'Сортировка и отображение';

  @override
  String get groups => 'Группы';

  @override
  String go_to_number(String number) {
    return 'Перейти к № $number';
  }

  @override
  String get go_to_chapter => 'Перейти к главе';

  @override
  String get go_to_episode => 'Перейти к эпизоду';

  @override
  String get number_word => 'Номер';

  @override
  String get go => 'Перейти';

  @override
  String get not_installed => 'не установлен';

  @override
  String get read_more => 'Ещё';

  @override
  String get read_less => 'Свернуть';

  @override
  String get tts => 'Преобразование текста в речь';

  @override
  String get tts_speed => 'Скорость';

  @override
  String get tts_pitch => 'Высота тона';

  @override
  String get tts_read_on => 'Читать и следующую главу';

  @override
  String get tts_language => 'Язык';

  @override
  String get tts_stop => 'Остановить';

  @override
  String get tts_play => 'Воспроизвести';

  @override
  String get tts_pause => 'Пауза';

  @override
  String get tts_previous => 'Предыдущее предложение';

  @override
  String get tts_next => 'Следующее предложение';

  @override
  String tts_error(String message) {
    return 'Не удалось прочитать вслух: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Скачать словарь для значений слов ($size)';
  }

  @override
  String get story_so_far => 'Что было раньше';

  @override
  String get bar_story => 'Сюжет';

  @override
  String get story_who => 'Кто это?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'До главы $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'впервые в главе $chapter';
  }

  @override
  String get story_up_to_page => 'До этой страницы';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Читали $weeks недели назад',
      many: 'Читали $weeks недель назад',
      few: 'Читали $weeks недели назад',
      one: 'Читали $weeks неделю назад',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Все места';

  @override
  String get story_ask_more => 'Спросить ещё';

  @override
  String get story_longer => 'Подробнее';

  @override
  String get story_nothing =>
      'До этой страницы нет текста, на который можно опереться';

  @override
  String story_sent(String service) {
    return '$service получает части книги до этой страницы, её название и автора и ваши вопросы.';
  }

  @override
  String get story_sent_free =>
      'Google может использовать отправленное с бесплатными ключами для улучшения своих продуктов.';

  @override
  String get tts_dialogue_voice => 'Голос для диалогов';

  @override
  String get tts_dialogue_voice_info =>
      'Другой голос для того, что стоит в кавычках';

  @override
  String get tts_dialogue_voice_off => 'Всё читает один голос';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Абзац $current из $total';
  }

  @override
  String get tts_default => 'По умолчанию';

  @override
  String get tts_azure => 'Голоса Azure';

  @override
  String get tts_azure_about =>
      'Естественные голоса, такие как Ava, Andrew, 晓晓 и 云希, с вашим бесплатным ключом';

  @override
  String get tts_azure_key => 'Ключ Speech';

  @override
  String get tts_azure_region => 'Регион';

  @override
  String get tts_azure_check => 'Проверить';

  @override
  String tts_azure_ok(int count) {
    return 'Ключ работает, доступно голосов: $count.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'В этом месяце: $used из 500 000 бесплатных символов';
  }

  @override
  String get tts_azure_help =>
      'Создайте ресурс Speech на портале Azure; бесплатный уровень F0 даёт 500 000 символов в месяц.';

  @override
  String tts_azure_fallback(String message) {
    return 'Голос Azure недоступен, читает системный: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech отклонил ключ. Проверьте ключ и регион.';

  @override
  String get azure_fail_refused =>
      'Azure Speech отклонил запрос: дело в ключе, регионе или бесплатных символах за месяц.';

  @override
  String get azure_fail_limit =>
      'Достигнута квота или ограничение частоты запросов Azure Speech.';

  @override
  String get azure_fail_voice =>
      'Azure Speech не принял запрос; проверьте, есть ли этот голос в данном регионе.';

  @override
  String get azure_fail_timeout => 'Истекло время ожидания Azure Speech.';

  @override
  String get azure_fail_network =>
      'Не удалось связаться с Azure Speech. Проверьте соединение и регион.';

  @override
  String azure_fail_other(String reason) {
    return 'Ошибка Azure Speech: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech прислал нечитаемый список.';

  @override
  String get azure_fail_no_audio => 'Azure Speech не прислал звук.';

  @override
  String get azure_fail_key_removed => 'Ключ Azure Speech удалён.';

  @override
  String get tts_fail_refused => 'Система не приняла текст.';

  @override
  String get tts_fail_no_voice =>
      'На этом устройстве не установлен ни один голос.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Не удалось сохранить звук: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Не удалось прочитать звуковой файл.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Не удалось воспроизвести звук: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'В папке нет изображений: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'В архиве нет изображений: $path';
  }

  @override
  String get book_not_a_book => 'Это не файл книги';

  @override
  String get book_no_package => 'Нет документа пакета';

  @override
  String book_part_unreadable(String part) {
    return 'Не удалось прочитать $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Изображение не загружено: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Не уменьшать длинные ленты';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Двойное касание для масштабирования Webtoon';

  @override
  String get navigate_to_pan => 'Сдвигать увеличенную страницу';

  @override
  String get navigate_to_pan_subtitle =>
      'Перелистывание сначала двигает по увеличенной странице';

  @override
  String get split_wide_pages => 'Разделять двойные страницы';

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
  String get tapping_inversion_both => 'Обе';

  @override
  String get flash_on_page_change => 'Вспышка при смене страницы';

  @override
  String get flash_on_page_change_subtitle =>
      'Помощник против выгорания AMOLED';

  @override
  String get flash_color => 'Цвет вспышки';

  @override
  String get flash_color_black => 'Чёрный';

  @override
  String get flash_color_white => 'Белый';

  @override
  String get flash_color_white_black => 'Белый и Чёрный';

  @override
  String get show_navigation_overlay_on_start =>
      'Показывать зоны касания при запуске';

  @override
  String get reader_hide_threshold => 'Прокрутка, скрывающая панели';

  @override
  String get reader_hide_threshold_highest => 'Самая короткая (5 px)';

  @override
  String get reader_hide_threshold_high => 'Короткая (13 px)';

  @override
  String get reader_hide_threshold_low => 'Длинная (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Самая длинная (47 px)';

  @override
  String get error_no_pages_available => 'Ошибка: нет доступных страниц';

  @override
  String get app_ui_scale => 'Размер текста';

  @override
  String get app_ui_scale_subtitle =>
      'Увеличивает или уменьшает текст, кнопки и значки';

  @override
  String get allow_concurrent_downloads => 'Разрешить одновременные загрузки';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Загрузка сразу из нескольких источников. Каждый источник по-прежнему отдаёт по одной главе.';

  @override
  String get download_delay => 'Задержка загрузки';

  @override
  String get download_delay_subtitle =>
      'Выключена. Добавляет между главами паузу случайной длины, чтобы меньше нагружать источники.';

  @override
  String get save_search => 'Сохранить поиск';

  @override
  String get saved_searches => 'Сохранённые поиски';

  @override
  String get enter_search_to_save_first =>
      'Сначала введите поиск для сохранения';

  @override
  String get no_saved_searches =>
      'Для этого источника ещё нет сохранённых поисков.\nВыполните поиск, а затем выберите \"Сохранить поиск\".';

  @override
  String get source => 'Источник';

  @override
  String get something_went_wrong => 'Что-то пошло не так';

  @override
  String get failed_offline => 'Нет подключения к интернету';

  @override
  String get failed_offline_advice =>
      'Всё загрузится само, когда подключение восстановится.';

  @override
  String failed_not_answering(String name) {
    return '$name не отвечает';
  }

  @override
  String get failed_not_answering_advice =>
      'Возможно, сайт ненадолго недоступен. На этом устройстве всё в порядке.';

  @override
  String get startup_failed => 'Tabiyomi не удалось завершить запуск';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источника без результатов',
      many: '$count источников без результатов',
      few: '$count источника без результатов',
      one: '$count источник без результатов',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источника не загрузились',
      many: '$count источников не загрузились',
      few: '$count источника не загрузились',
      one: '$count источник не загрузился',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return 'Ответили $done из $total';
  }

  @override
  String get no_titles_match => 'Подходящих тайтлов нет';

  @override
  String get search_by_hand => 'Искать вручную';

  @override
  String get change_try_another_name => 'Попробуйте другое название';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источника нашли другие тайтлы',
      many: '$count источников нашли другие тайтлы',
      few: '$count источника нашли другие тайтлы',
      one: '$count источник нашёл другие тайтлы',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name и ещё $count ищут';
  }

  @override
  String change_searching_one(String name) {
    return '$name ещё ищет';
  }

  @override
  String change_newest(String date) {
    return 'последнее: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list и $last';
  }

  @override
  String change_only(String ranges) {
    return 'Только $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Нет эпизода $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Нет главы $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Есть ваш эпизод $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Есть ваша глава $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Вы на эпизоде $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Вы на главе $number';
  }

  @override
  String get import_mode_title => 'Как импортировать данные?';

  @override
  String get import_mode_message =>
      'Выберите: объединить резервную копию с текущей библиотекой или полностью заменить её.';

  @override
  String get import_mode_keep_existing => 'Объединить';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Добавляет новые тайтлы и обновляет совпадающие. Из вашей библиотеки ничего не удаляется, настройки и расширения остаются как есть.';

  @override
  String get import_mode_replace => 'Заменить';

  @override
  String get import_mode_replace_subtitle =>
      'Удаляет текущую библиотеку и заменяет её резервной копией';

  @override
  String get replace_summary_title => 'Готово к замене библиотеки';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Текущая библиотека будет удалена целиком (тайтлов: $currentCount) и заменена тайтлами из копии: $backupCount. Отменить можно только откатом.';
  }

  @override
  String get replace_summary_confirm => 'Заменить';

  @override
  String replace_result_message(Object count) {
    return 'Библиотека заменена. Тайтлов из копии: $count.';
  }

  @override
  String get category_conflict_title => 'Найдены существующие категории';

  @override
  String get category_conflict_message =>
      'В копии есть категории, которые у вас уже есть. Отмеченные примут её тайтлы; тайтлы остальных добавятся без категории.';

  @override
  String get source_conflict_title => 'Источники не найдены';

  @override
  String get source_conflict_message =>
      'Эти источники из копии не соответствуют ни одному установленному расширению. Сохраните исходное название (импорт без рабочего источника) или перенесите на установленное расширение, чтобы тайтлы обновлялись.';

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
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters',
      many: '$newChapters',
      few: '$newChapters',
      one: '$newChapters',
    );
    return 'Будет добавлено новых тайтлов: $newSeries, обновлено имеющихся: $updatedSeries, добавлено новых глав: $_temp0. Из библиотеки ничего не удалится.';
  }

  @override
  String get import_summary_confirm => 'Импортировать';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels',
      many: '$novels',
      few: '$novels',
      one: '$novels',
    );
    return 'В этой копии: манга — $manga, аниме — $anime, ранобэ — $_temp0.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Локальных книг: $_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Локальных книг: $_temp0; папки, не настроенные здесь: $folders.';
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
      other: '$newChapters',
      many: '$newChapters',
      few: '$newChapters',
      one: '$newChapters',
    );
    return 'Импортировано новых тайтлов: $newSeries, обновлено: $updatedSeries, добавлено новых глав: $_temp0.';
  }

  @override
  String get roll_back => 'Откатить';

  @override
  String get roll_back_confirm_message =>
      'Восстанавливает библиотеку до момента перед этим изменением.';

  @override
  String get restore_without_safety_copy_title => 'Нет страховочной копии';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Не удалось сохранить текущую библиотеку ($reason), поэтому это восстановление нельзя будет отменить. Всё равно восстановить?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Всё равно восстановить';

  @override
  String get roll_back_done => 'Выполнен откат к предыдущему снимку.';

  @override
  String get roll_back_undo_description => 'До отката';

  @override
  String get restoring_backup => 'Восстановление библиотеки…';

  @override
  String get roll_back_last_change => 'Откатить последнее изменение';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Снимок: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Доступно для отката изменений: $count';
  }

  @override
  String get delete_source_title => 'Удалить источник и его тайтлы';

  @override
  String get delete_source_subtitle =>
      'Выберите источник и уберите из библиотеки все его тайтлы вместе с главами, загрузками, историей и отслеживанием';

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
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount главы',
      many: '$chapterCount глав',
      few: '$chapterCount главы',
      one: '$chapterCount глава',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount записи истории',
      many: '$historyCount записей истории',
      few: '$historyCount записи истории',
      one: '$historyCount запись истории',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount записи обновлений',
      many: '$updateCount записей обновлений',
      few: '$updateCount записи обновлений',
      one: '$updateCount запись обновлений',
    );
    return 'Будут безвозвратно удалены: тайтлы — $mangaCount, $_temp0, $_temp1 и $_temp2. Связи с трекерами сохраняются. Отменить можно только откатом.';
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
      other: '$chapterCount эпизода',
      many: '$chapterCount эпизодов',
      few: '$chapterCount эпизода',
      one: '$chapterCount эпизод',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount записи истории',
      many: '$historyCount записей истории',
      few: '$historyCount записи истории',
      one: '$historyCount запись истории',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount записи обновлений',
      many: '$updateCount записей обновлений',
      few: '$updateCount записи обновлений',
      one: '$updateCount запись обновлений',
    );
    return 'Будут безвозвратно удалены: тайтлы — $mangaCount, $_temp0, $_temp1 и $_temp2. Связи с трекерами сохраняются. Отменить можно только откатом.';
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
    return 'Из $sourceName удалено тайтлов: $mangaCount.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Не удалось удалить источник: $reason';
  }

  @override
  String get merge_manga_title => 'Объединить дубликаты тайтлов';

  @override
  String get merge_manga_subtitle =>
      'Находит тайтлы с одинаковым названием в одном источнике, например после объединения двух источников, и сливает их в один';

  @override
  String get merge_manga_none_found => 'Вероятных дубликатов не найдено.';

  @override
  String get merge_manga_pick_title => 'Возможные дубликаты';

  @override
  String get merge_manga_choose_primary_title =>
      'В какой тайтл объединить остальные?';

  @override
  String get merge_manga_choose_primary_message =>
      'Остальные вольются в тот, который вы выберете.';

  @override
  String get merge_manga_button => 'Объединить';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    return 'Дубликатов объединено в «$mangaName»: $count.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Не удалось объединить тайтлы: $reason';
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
    return 'В других записях найдено глав: $totalChapters. Дубликаты ($duplicateChapters) будут отброшены (остаётся копия с прогрессом чтения), добавлено будет: $keptChapters. Также отбросятся повторные связи с трекерами: $duplicateTracks.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'В других записях найдено эпизодов: $totalChapters. Дубликаты ($duplicateChapters) будут отброшены (остаётся копия с прогрессом просмотра), добавлено будет: $keptChapters. Также отбросятся повторные связи с трекерами: $duplicateTracks.';
  }

  @override
  String get memory_overlay => 'Показывать использование памяти';

  @override
  String get memory_overlay_subtitle =>
      'Индикатор использования памяти приложением в реальном времени. Для точного измерения на устройстве: наблюдайте за ним во время прокрутки библиотеки или чтения главы.';

  @override
  String get error_reports => 'Отчёты об ошибках';

  @override
  String get error_reports_subtitle =>
      'Ошибки, зафиксированные приложением, и способ их отправки';

  @override
  String get error_reports_empty => 'Пока ничего не сломалось';

  @override
  String get error_reports_empty_hint =>
      'Ошибки, перехваченные приложением, сохраняются здесь, чтобы о них можно было сообщить.';

  @override
  String get error_reports_likely_cause => 'Вероятная причина';

  @override
  String get error_cause_browser_check =>
      'Источник защищён Cloudflare, и проверка не пройдена. Обычно помогает один раз открыть источник во встроенном браузере.';

  @override
  String get error_cause_network =>
      'Приложение не смогло подключиться к сети, или источник был недоступен.';

  @override
  String get error_cause_timeout =>
      'Ответ на запрос занял слишком много времени.';

  @override
  String get error_cause_certificate =>
      'Не удалось установить защищённое соединение с источником.';

  @override
  String get error_cause_nested_write =>
      'Одна запись в базу данных выполнялась внутри другой. Это ошибка приложения, а не ваша.';

  @override
  String get error_cause_database => 'База данных отклонила операцию.';

  @override
  String get error_cause_file =>
      'Не удалось прочитать или записать файл. Часто причина в разрешении на доступ к памяти.';

  @override
  String get error_cause_image =>
      'Не удалось загрузить изображение. Возможно, источнику нужны заголовки, которые расширение не отправляет, или срок действия ссылки истёк.';

  @override
  String get error_cause_unsupported =>
      'То, что запросило приложение, не реализовано на этой платформе.';

  @override
  String get error_cause_assumption =>
      'Приложение ожидало найти то, чего на месте не оказалось. Это ошибка приложения.';

  @override
  String get error_reports_report => 'Сообщить на GitHub';

  @override
  String get error_reports_copy => 'Копировать';

  @override
  String get error_reports_copied => 'Скопировано в буфер обмена';

  @override
  String get clear => 'Очистить';

  @override
  String get error_reports_extension_failure =>
      'Эта ошибка вызвана расширением, а не Tabiyomi. Расширения разрабатываются и поддерживаются владельцами репозитория, из которого был установлен источник. Название источника и открываемый контент помогут им исправить проблему.';

  @override
  String get error_reports_already_reported => 'Уже отправлено';

  @override
  String get error_reports_expected_failure =>
      'Обычно это проблема на стороне источника или сети, а не приложения: истекшая ссылка, сбой сервера или обрыв соединения. Имеет смысл сообщать, только если ошибка повторяется на источнике, работающем в других местах.';

  @override
  String get share_unavailable_copied =>
      'Отправка недоступна, скопировано в буфер обмена.';

  @override
  String get onboarding_title => 'Добро пожаловать в Tabiyomi';

  @override
  String get onboarding_language_title => 'Выберите язык';

  @override
  String get onboarding_language_body =>
      'Tabiyomi отображается на этом языке. Его можно изменить позже в разделе «Внешний вид».';

  @override
  String get onboarding_libraries_body =>
      'Выберите, что вы читаете и смотрите. Остальное будет скрыто, это можно изменить позже в разделе «Внешний вид».';

  @override
  String get onboarding_next => 'Далее';

  @override
  String get onboarding_restore => 'Восстановить резервную копию';

  @override
  String get onboarding_pair => 'Сопрячь с другим устройством';

  @override
  String get onboarding_coming_from =>
      'Уже пользуетесь Tabiyomi, Mangayomi или Mihon?';

  @override
  String get onboarding_open_files => 'Открыть файлы';

  @override
  String get onboarding_local_folder => 'Добавить папку';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уже настроено $count папки',
      many: 'Уже настроено $count папок',
      few: 'Уже настроены $count папки',
      one: 'Уже настроена $count папка',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Поддерживаются манга, аниме и ранобэ. Каждый тайтл попадёт в нужную библиотеку по своему содержимому.';

  @override
  String get onboarding_local_scanning => 'Сканирование папки';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count тайтла',
      many: 'Найдено $count тайтлов',
      few: 'Найдено $count тайтла',
      one: 'Найден $count тайтл',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Удалить эту папку';

  @override
  String get onboarding_local_in_downloads =>
      'Это папка загрузок приложения. Если добавить её, появится вторая, локальная копия библиотеки, которой приложение уже управляет.';

  @override
  String get onboarding_local_empty =>
      'Ничего не найдено. Выберите папку, в которой лежат папки с мангой, а не саму папку одной манги.';

  @override
  String get onboarding_repo_failed =>
      'Не удалось прочитать репозиторий. Проверьте адрес и соединение.';

  @override
  String get onboarding_repo_title => 'Добавить источник';

  @override
  String get onboarding_body =>
      'У Tabiyomi нет своих источников. Добавьте репозиторий по адресу или откройте свои файлы.';

  @override
  String get onboarding_add => 'Добавить репозиторий';

  @override
  String get onboarding_skip => 'Пропустить';

  @override
  String get onboarding_continue => 'Продолжить';

  @override
  String get onboarding_later =>
      'Добавить его можно позже в Настройках, в разделе «Источники».';

  @override
  String get onboarding_replay => 'Показать экран приветствия';

  @override
  String get onboarding_replay_subtitle =>
      'Повторно открывает экран начальной настройки';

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
      other: '$count источника',
      many: '$count источников',
      few: '$count источника',
      one: '$count источник',
    );
    return 'У вас $_temp0 для этого, но поиск идёт только по закреплённым.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Закрепите один или отключите «Включать только закрепленные источники» в Настройки > Источники.';

  @override
  String get global_search_all_nsfw =>
      'Все источники для этого помечены как NSFW и скрыты.';

  @override
  String get global_search_all_nsfw_hint =>
      'Включите источники NSFW в Настройки > Источники, чтобы искать по ним.';

  @override
  String get related_titles => 'Связанное';

  @override
  String get related_none => 'Связанных произведений не найдено.';

  @override
  String get related_in_order => 'По порядку';

  @override
  String get related_same_story => 'Та же история';

  @override
  String get related_if_you_like => 'Если вам это нравится';

  @override
  String get related_you_are_here => 'Вы здесь';

  @override
  String get related_in_your_library => 'в вашей библиотеке';

  @override
  String get related_seen => 'просмотрено';

  @override
  String get related_read => 'прочитано';

  @override
  String related_n_seen(int count) {
    return 'просмотрено: $count';
  }

  @override
  String related_n_read(int count) {
    return 'прочитано: $count';
  }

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
      'Автообновления и фоновые проверки ждут Wi-Fi';

  @override
  String get library_update_restrictions => 'Пропускать при обновлении';

  @override
  String get library_update_skip_ended =>
      'Завершены, и все эпизоды или главы здесь';

  @override
  String get library_update_skip_unread => 'Тайтлы с непрочитанными главами';

  @override
  String get library_update_skip_not_started => 'Тайтлы, которые не начаты';

  @override
  String get library_update_restrictions_subtitle =>
      'Применяется при каждом обновлении библиотеки. Категории с отключёнными обновлениями также исключаются при обновлении всей библиотеки. Завершённое произведение всё равно проверяется раз в месяц.';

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
  String get speed_slider => 'Ползунок скорости';

  @override
  String get speed_step => 'Шаг';

  @override
  String get speed_slowest => 'Самая низкая';

  @override
  String get speed_fastest => 'Самая высокая';

  @override
  String get player_sleep => 'Таймер';

  @override
  String sound_chapter_of(int current, int total) {
    return 'глава $current из $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Осталось $left из $total';
  }

  @override
  String get sound_text_add => 'Добавить текст';

  @override
  String get sound_text_none => 'Текста пока нет';

  @override
  String get sound_text_none_hint =>
      'Файл субтитров с тем же именем рядом со звуком берётся сам.';

  @override
  String get sound_text_back => 'К голосу';

  @override
  String get sound_text_bad => 'В этом файле текст не найден';

  @override
  String get sound_text_show => 'Показать текст';

  @override
  String get sound_text_cover => 'Показать обложку';

  @override
  String get sound_text_replace => 'Заменить текст';

  @override
  String get sound_text_remove => 'Убрать текст';

  @override
  String get sound_from_files => 'Из «Файлов»';

  @override
  String get sound_listen_elsewhere =>
      'iPhone или Mac с версией 26 и новее может слушать вместе с EPUB или TXT книги.';

  @override
  String get sound_listen_download =>
      'Сначала скачайте аудио, чтобы прослушать его';

  @override
  String get sound_listening_this => 'Прослушивается эта глава';

  @override
  String sound_listening(int percent) {
    return 'Прослушивание · $percent %';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Подготовка языка · $percent %';
  }

  @override
  String sound_listened(int percent) {
    return 'Прослушано $percent %';
  }

  @override
  String get sound_listen_go_on => 'Продолжить прослушивание';

  @override
  String get sound_listen_stop => 'Остановить прослушивание';

  @override
  String get sound_listen_no_match => 'Слова книги не найдены в этой записи';

  @override
  String get sound_listen_system => 'Это устройство не может слушать';

  @override
  String get sound_listen_language =>
      'Это устройство не может слушать на языке книги';

  @override
  String get sound_listen_model_failed => 'Не удалось загрузить язык';

  @override
  String get sound_listen_sound => 'Не удалось прочитать звук этого файла';

  @override
  String get sound_listen_book_bad => 'Не удалось прочитать эту книгу';

  @override
  String get sound_listen_no_books =>
      'В библиотеке и локальной папке нет книг EPUB или TXT';

  @override
  String get background_listening => 'Прослушивается книга';

  @override
  String get sound_position => 'Позиция';

  @override
  String sound_left_in_book(String time) {
    return 'В книге осталось $time';
  }

  @override
  String sound_left_in_file(String time) {
    return 'В этом файле осталось $time';
  }

  @override
  String get more_settings => 'Другие настройки';

  @override
  String get player_skip => 'Пропустить';

  @override
  String get player_full => 'Весь экран';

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
  String get chapter_swipe_download => 'Загрузить';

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
  String get share_backup_file => 'Поделиться резервной копией Tabiyomi';

  @override
  String get close => 'Закрыть';

  @override
  String get cloudflare_bypass_proxy => 'Прокси для обхода Cloudflare';

  @override
  String get custom_doh_url => 'Свой URL DoH';

  @override
  String get custom_doh_url_helper =>
      'https-адрес сервера DNS-over-HTTPS, например https://example.com/dns-query';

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
  String get mark_previous_as_seen => 'Отметить предыдущие просмотренными';

  @override
  String get mark_all_as_seen => 'Отметить всё просмотренным';

  @override
  String get marked_as_unread => 'Отмечено непрочитанным';

  @override
  String get marked_as_seen => 'Отмечено просмотренным';

  @override
  String get marked_as_unseen => 'Отмечено непросмотренным';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла отмечены просмотренными',
      many: '$count тайтлов отмечены просмотренными',
      few: '$count тайтла отмечены просмотренными',
      one: '$count тайтл отмечен просмотренным',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла отмечены непросмотренными',
      many: '$count тайтлов отмечены непросмотренными',
      few: '$count тайтла отмечены непросмотренными',
      one: '$count тайтл отмечен непросмотренным',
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
  String get unpin => 'Открепить';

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
  String get repository_not_answering => 'не отвечает';

  @override
  String get repositories_note =>
      'Достаточно одного адреса: всё, что по нему есть для манги, аниме и ранобэ, появится в «Обзоре»';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обновления',
      many: '$count обновлений',
      few: '$count обновления',
      one: '$count обновление',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Показать';

  @override
  String get set_as_default => 'Сделать по умолчанию';

  @override
  String get change_display_mode => 'Сменить режим отображения';

  @override
  String get activity => 'Активность';

  @override
  String get continue_reading => 'Продолжить';

  @override
  String get show_continue_shelf => 'Показывать ряд «Продолжить»';

  @override
  String get show_active_filters => 'Показывать активные фильтры';

  @override
  String get excluded => 'Исключено';

  @override
  String get remove_filter => 'Убрать фильтр';

  @override
  String get current_chapter => 'Текущая глава';

  @override
  String get current_episode => 'Текущий эпизод';

  @override
  String get series => 'Тайтлы';

  @override
  String get chapters_read => 'Прочитано глав';

  @override
  String get read_or_seen => 'Прочитано и просмотрено';

  @override
  String get time_spent => 'Затраченное время';

  @override
  String get search_settings => 'Поиск настроек';

  @override
  String get settings_changed_lately => 'Недавно изменённые';

  @override
  String reading_mode_for(String name) {
    return 'Режим чтения для «$name»';
  }

  @override
  String get use_default => 'Использовать по умолчанию';

  @override
  String default_manga_is(String name) {
    return 'По умолчанию для манги: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'По умолчанию для длинных лент: $name';
  }

  @override
  String get set_default_manga => 'Сделать основным для манги';

  @override
  String get set_default_strip => 'Сделать основным для лент';

  @override
  String get is_default_manga => 'Это режим по умолчанию для манги';

  @override
  String get is_default_strip => 'Это режим по умолчанию для длинных лент';

  @override
  String get reading_mode_manga => 'Режим чтения манги';

  @override
  String get reading_mode_strips => 'Режим чтения длинных лент';

  @override
  String get reading_mode_strips_info =>
      'Для вебтунов, манхвы и других с очень высокими страницами';

  @override
  String get page_options => 'Действия со страницей';

  @override
  String get page_layout => 'Макет страницы и масштаб';

  @override
  String get all_reader_settings => 'Все настройки читалки';

  @override
  String get undo => 'Отменить';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено из истории: $count',
      many: 'Удалено из истории: $count',
      few: 'Удалено из истории: $count',
      one: 'Удалено из истории: $count',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Посмотреть';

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
      'Найдите тайтл в разделе «Обзор» и добавьте его в библиотеку.';

  @override
  String get resume_all_downloads => 'Возобновить все загрузки';

  @override
  String get download_failed => 'Ошибка';

  @override
  String get download_subtitles_missing => 'Субтитры не получены';

  @override
  String get download_danmaku_missing => 'Danmaku не получены';

  @override
  String get download_extras_missing => 'Субтитры и danmaku не получены';

  @override
  String get download_all => 'Загрузить всё';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count главы в очереди',
      many: '$count глав в очереди',
      few: '$count главы в очереди',
      one: '$count глава в очереди',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count эпизода в очереди',
      many: '$count эпизодов в очереди',
      few: '$count эпизода в очереди',
      one: '$count эпизод в очереди',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтла',
      many: '$titles тайтлов',
      few: '$titles тайтлов',
      one: '$titles тайтла',
    );
    return 'В очереди: $chapters из $_temp0';
  }

  @override
  String n_selected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get settings_appearance_summary => 'Тема, палитра, навигация, шрифт';

  @override
  String get settings_novel_reader_summary =>
      'Шрифт, управление, озвучка, словарь';

  @override
  String get learning => 'Обучение';

  @override
  String get settings_learning_summary => 'Слова в видео, манге и книгах';

  @override
  String get learning_videos => 'Видео';

  @override
  String get learning_tap_word => 'Нажать на слово';

  @override
  String get learning_tap_word_info => 'В субтитрах; видео пока подождёт';

  @override
  String get learning_line_buttons => 'Кнопки реплик';

  @override
  String get learning_line_buttons_info =>
      'Реплика назад, ещё раз и следующая, на панели';

  @override
  String get learning_hidden_line => 'Скрытая реплика';

  @override
  String get learning_hidden_line_info => 'Закрыта, пока вы её не удержите';

  @override
  String get learning_second_subtitle => 'Вторые субтитры';

  @override
  String get learning_plain_subtitles => 'Убрать имена и [звуки]';

  @override
  String get learning_hold_bubble => 'Удержать облачко';

  @override
  String get learning_hold_bubble_info => 'Читает слова и открывает карточку';

  @override
  String get learning_hold_bubble_google =>
      'Слова читает Google Объектив, поэтому страница отправляется туда';

  @override
  String get learning_picture_reader => 'Слова читает';

  @override
  String get learning_picture_reader_info =>
      'В Google Объектив отправляется изображение';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Этот iPhone',
      'ipad': 'Этот iPad',
      'computer': 'Этот компьютер',
      'other': 'Это устройство',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Книги';

  @override
  String get learning_hard_words => 'Значение над трудными словами';

  @override
  String get learning_hard_words_info =>
      'Для английских слов реже тех, что вы знаете';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'За пределами $countString самых частых слов';
  }

  @override
  String get learning_story => 'Кто это, что было раньше';

  @override
  String get learning_story_info =>
      'Спрашивает ваш ИИ, только до вашей страницы';

  @override
  String get learning_words => 'Слова';

  @override
  String get settings_player_summary =>
      'Воспроизведение, субтитры, звук, Данмаку';

  @override
  String get settings_downloads_summary =>
      'Расположение, локальные папки, память';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu и другие';

  @override
  String get settings_browse_summary => 'Расширения, репозитории, сеть';

  @override
  String get settings_security_summary =>
      'Блокировка приложения, защита экрана';

  @override
  String get settings_about_summary => 'Версия, обновления, отчёты об ошибках';

  @override
  String minutes_left(int minutes) {
    return '≈ осталось $minutes мин';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Ещё не подгружены: $names. Откройте тайтл, чтобы подгрузить его.';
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
  String seconds_short(num n) {
    return '$n с';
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Убрать тайтлов: $n вместе с историей? Отменить это нельзя.',
      one: 'Убрать тайтлов: $n вместе с историей? Отменить это нельзя.',
    );
    return '$_temp0';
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
      'Страница релиза откроется в браузере: скачайте там файл .ipa, затем подпишите и установите его.';

  @override
  String get update_downloading => 'Загрузка…';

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
      other: 'Не удалось обновить тайтлов: $count',
      one: 'Не удалось обновить тайтлов: $count',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'По возрастанию';

  @override
  String get sort_descending => 'По убыванию';

  @override
  String get not_downloaded => 'Не загружено';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отслеживается тайтлов: $count',
      one: 'Отслеживается тайтлов: $count',
      zero: 'Пока ничего не отслеживается',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Трекер не подключён';

  @override
  String get no_tracker_connected_message =>
      'Здесь видны ваши списки AniList, MyAnimeList или Kitsu.';

  @override
  String get edit_metadata => 'Изменить метаданные';

  @override
  String get group_app => 'Приложение';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источника',
      many: '$count источников',
      few: '$count источника',
      one: '$count источник',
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
  String get tap_zone_menu => 'Меню';

  @override
  String get tap_zone_previous => 'Назад';

  @override
  String get tap_zone_next => 'Далее';

  @override
  String get back_to_series => 'Назад к тайтлу';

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
  String get autoplay_next => 'Автовоспроизведение следующего эпизода';

  @override
  String get autoplay_next_file => 'Автовоспроизведение следующего файла';

  @override
  String get autoplay_next_file_info => 'В аудиокнигах';

  @override
  String get next_file => 'Следующий файл';

  @override
  String get previous_file => 'Предыдущий файл';

  @override
  String next_file_in(int seconds) {
    return 'Следующий файл через $seconds с';
  }

  @override
  String get stay_on_this_file => 'Остаться на этом файле';

  @override
  String get sleep_file_end => 'Конец файла';

  @override
  String get file_ended_early => 'Файл оборвался раньше времени';

  @override
  String get audio_track => 'Аудиодорожка';

  @override
  String track_number(int number) {
    return 'Дорожка $number';
  }

  @override
  String skip_time(String time) {
    return 'Пропустить $time';
  }

  @override
  String get back_and_forward => 'Назад и вперёд';

  @override
  String cast_unplayable_file(String device) {
    return 'На $device не удалось воспроизвести этот файл';
  }

  @override
  String cast_play_on(String device) {
    return 'Воспроизвести на $device';
  }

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
  String get trailer => 'Трейлер';

  @override
  String get obsolete => 'Устарело';

  @override
  String get group_reading => 'Чтение';

  @override
  String get group_reading_watching => 'Чтение и просмотр';

  @override
  String get novel_reader => 'Читалка ранобэ';

  @override
  String get all_languages => 'Все языки';

  @override
  String get read_count => 'Прочитано';

  @override
  String get watched_count => 'Просмотрено';

  @override
  String get heard_count => 'Прослушано';

  @override
  String get unheard => 'Не прослушано';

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
  String get shortcut_press_key => 'Нажмите клавишу вместо нынешних…';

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
      'Хранит здесь статус, прогресс, оценку и даты каждого тайтла без учётной записи. Ничего никуда не отправляется. При отключении сохранённые данные остаются.';

  @override
  String get track_add_one => 'Ещё один';

  @override
  String get track_change_match => 'Привязать другую запись';

  @override
  String get track_remove => 'Не отслеживать здесь';

  @override
  String get track_remove_local_msg =>
      'Статус, прогресс, оценка и даты будут удалены с этого устройства';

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
  String device_sync_host_elsewhere(String taken, String port) {
    return 'Порт $taken занят, поэтому хост пока прослушивает порт $port. Сопряжённые устройства снова найдут его, когда он вернётся на порт $taken.';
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
      'Выполните сопряжение с устройством, на котором работает хост синхронизации, или со своим сервером синхронизации. Устройство показывает свой QR-код в разделе «Добавить устройство».';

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
  String get device_sync_link_title =>
      'Выполнить сопряжение с этим устройством?';

  @override
  String device_sync_link_message(String host) {
    return 'Ваша библиотека, история и настройки станут общими с $host. Выполняйте сопряжение только со своим устройством.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'Синхронизация не работает с $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, стр. $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, стр. $page из $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, прочитано';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, просмотрено';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, далее: $next';
  }

  @override
  String n_new(int count) {
    return 'новых: $count';
  }

  @override
  String next_named(String name) {
    return 'далее: $name';
  }

  @override
  String get upcoming => 'Скоро';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get upcoming_episode => 'Новый эпизод';

  @override
  String get upcoming_chapter => 'Новая глава';

  @override
  String release_out_not_at(String source) {
    return 'Вышло, в $source пока нет';
  }

  @override
  String get release_looking => 'Поиск…';

  @override
  String get release_not_there => 'Пока нет';

  @override
  String get release_there => 'Есть';

  @override
  String get release_other_sources => 'Другие источники';

  @override
  String get release_no_other_source => 'Ни в одном другом источнике нет';

  @override
  String get nothing_upcoming => 'Пока ничего не ожидается';

  @override
  String get nothing_that_day => 'В этот день ничего нет';

  @override
  String get show_all_days => 'Показать все дни';

  @override
  String get no_fixed_day => 'Без постоянного дня';

  @override
  String get no_dates_known => 'Даты пока неизвестны';

  @override
  String get around_this_day => 'примерно в этот день';

  @override
  String last_on(String date) {
    return 'последний раз — $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first и $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Примерно раз в $n дня',
      many: 'Примерно раз в $n дней',
      few: 'Примерно раз в $n дня',
      one: 'Примерно каждый день',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Примерно раз в $n недели',
      many: 'Примерно раз в $n недель',
      few: 'Примерно раз в $n недели',
      one: 'Примерно раз в неделю',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Примерно раз в $n месяца',
      many: 'Примерно раз в $n месяцев',
      few: 'Примерно раз в $n месяца',
      one: 'Примерно раз в $n месяц',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Когда выходят новые эпизоды';

  @override
  String get when_new_chapters => 'Когда выходят новые главы';

  @override
  String get release_worked_out => 'Определяет приложение';

  @override
  String release_weekly(String day) {
    return 'еженедельно: $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days в $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, по данным: $source.';
  }

  @override
  String release_from_only(String source) {
    return 'По данным: $source.';
  }

  @override
  String release_calendar(String name) {
    return 'календарь $name';
  }

  @override
  String release_next(String list) {
    return 'Далее: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number: $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count последним эпизодам',
      many: '$count последним эпизодам',
      few: '$count последним эпизодам',
      one: '$count последнему эпизоду',
    );
    return '$when, прогноз по $_temp0. Вовремя вышли: $kept';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count последним главам',
      many: '$count последним главам',
      few: '$count последним главам',
      one: '$count последней главе',
    );
    return '$when, прогноз по $_temp0. Вовремя вышли: $kept';
  }

  @override
  String get release_chosen => 'По выбранным мной дням';

  @override
  String get release_none => 'Больше ничего не выйдет';

  @override
  String get release_none_info =>
      'Убирается из «Скоро», новинки больше не запрашиваются';

  @override
  String get release_time => 'Время';

  @override
  String get release_any_time => 'Любое время';

  @override
  String get release_how_often => 'Как часто';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Раз в $n недели',
      many: 'Раз в $n недель',
      few: 'Раз в $n недели',
      one: 'Каждую неделю',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Раз в $n недели: $day',
      many: 'Раз в $n недель: $day',
      few: 'Раз в $n недели: $day',
      one: 'Раз в $n неделю: $day',
    );
    return '$_temp0';
  }

  @override
  String release_every_month(int n) {
    return 'Каждый месяц $n-го числа';
  }

  @override
  String release_about(String time) {
    return 'около $time';
  }

  @override
  String get release_seems_over => 'Новых не ожидается';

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
  String get device_sync_closed =>
      'Хост сейчас не принимает новые устройства. Покажите новый QR-код на хосте и повторите попытку.';

  @override
  String get device_sync_closed_by_codes =>
      'Сопряжение закрыто после пяти неверных кодов.';

  @override
  String get device_sync_code_expired => 'Срок действия кода истёк.';

  @override
  String get device_sync_new_code => 'Новый код';

  @override
  String get device_sync_unreachable =>
      'Не удалось связаться с хостом. Оба устройства должны быть в одной сети.';

  @override
  String get device_sync_invite_info =>
      'На другом устройстве откройте Настройки → Резервные копии и синхронизация → Синхронизация → Сопрячь с устройством или сервером и отсканируйте этот код или вставьте ссылку. Она действует один раз, 5 минут.';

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
  String get stop_syncing => 'Прекратить синхронизацию';

  @override
  String get device_sync_stop_host_title => 'Остановить хост?';

  @override
  String get stop_hosting => 'Прекратить быть хостом';

  @override
  String get device_sync_stop_host_message =>
      'Другие ваши устройства не смогут синхронизироваться, пока он снова не будет включён. Данные, сохранённые хостом, остаются на этом устройстве.';

  @override
  String get device_sync_scan_hint => 'Наведите камеру на QR-код на хосте';

  @override
  String get device_sync_no_camera => 'Камеру здесь использовать нельзя';

  @override
  String get device_sync_camera_off => 'Нет доступа к камере';

  @override
  String sync_refused(String what) {
    return 'Синхронизация отклонена из-за $what. Обновите Tabiyomi и сервер синхронизации, затем повторите попытку.';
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
      'Ни одна глава этого тайтла не имеет этих номеров. Возможно, их нет в источнике или они пронумерованы иначе.';

  @override
  String get missing_episodes_info =>
      'Ни один эпизод этого тайтла не имеет этих номеров. Возможно, их нет в источнике или они пронумерованы иначе.';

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
  String get danmaku => 'Данмаку';

  @override
  String get danmaku_failed =>
      'Комментарии не загрузились. Нажмите, чтобы повторить.';

  @override
  String get show_danmaku => 'Показывать данмаку';

  @override
  String get show_danmaku_subtitle =>
      'Бегущие комментарии из источника или с других сайтов';

  @override
  String get danmaku_outline => 'Обводка';

  @override
  String get danmaku_outline_none => 'Нет';

  @override
  String get danmaku_size => 'Размер';

  @override
  String get danmaku_area => 'Область';

  @override
  String get danmaku_density => 'Плотность';

  @override
  String get danmaku_hide_spam => 'Скрывать спам';

  @override
  String get danmaku_hide_types => 'Скрывать типы комментариев';

  @override
  String get danmaku_scrolling => 'Бегущие';

  @override
  String get danmaku_top => 'Сверху';

  @override
  String get danmaku_bottom => 'Снизу';

  @override
  String get danmaku_repeats => 'Повторы';

  @override
  String get include_danmaku => 'Загружать данмаку';

  @override
  String get downloading_file => 'Загрузка файла…';

  @override
  String get file_not_downloaded =>
      'Не удалось загрузить файл. Проверьте соединение и попробуйте снова.';

  @override
  String book_file_missing(String folder) {
    return 'Файла нет в «$folder»: он перемещён, переименован или удалён.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Файлов нет в «$folder»: они перемещены, переименованы или удалены. Прогресс сохранён.';
  }

  @override
  String get local_missing_badge => 'Нет файла';

  @override
  String get add_new_books_to => 'Новые книги добавлять в';

  @override
  String get keep_books_downloaded_tip =>
      'Книги в iCloud Drive могут удаляться с устройства для экономии места и загружаться снова при открытии. Чтобы оставить их здесь, в «Файлах» удерживайте папку и выберите «Оставить загруженным».';

  @override
  String book_not_added(String folder) {
    return 'Папка «$folder» недоступна, поэтому ничего не добавлено. Выберите её снова в Настройках, «Загрузки и память».';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Нет на этом устройстве: папка «$folder» здесь не настроена. Добавьте папку, в которой она лежит, и всё откроется.';
  }

  @override
  String get book_still_downloading =>
      'iCloud ещё загружает файл. Попробуйте чуть позже.';

  @override
  String get local_icloud_download_failed =>
      'iCloud не смог загрузить эту книгу. Проверьте соединение и попробуйте снова.';

  @override
  String book_downloading(String name, String size) {
    return 'Загрузка $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Загрузка $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Книги $format не поддерживаются: $message';
  }

  @override
  String get set_up_folders => 'Настроить папки';

  @override
  String get repick_folder => 'Выбрать папку заново';

  @override
  String book_already_there(String names) {
    return 'Уже есть в папке книг: $names';
  }

  @override
  String get import_volumes_title => 'Тома одного тайтла?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Эти файлы ($count) похожи на тома «$name». Добавить их одним тайтлом или оставить отдельными книгами?';
  }

  @override
  String get import_volumes_one => 'Один тайтл';

  @override
  String get import_volumes_separate => 'Отдельные книги';

  @override
  String delete_local_files_msg(String files) {
    return 'Будет удалено из папки: $files. Это удаление затронет все устройства с общей папкой, и его нельзя отменить.';
  }

  @override
  String get added_to_library => 'Добавлено в библиотеку';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count книги',
      many: 'Добавлено $count книг',
      few: 'Добавлено $count книги',
      one: 'Добавлена $count книга',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Добавление $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'Не удалось открыть $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'В окне выбора зайдите в нужную папку и нажмите «Открыть»';

  @override
  String get folders_unavailable => 'В этой установке нельзя выбирать папки';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Ваш сервис подписи подписал Tabiyomi как $signed, а собственный идентификатор приложения — $bundle. iOS разрешает приложению открывать папки и файлы на месте, только когда они совпадают, поэтому здесь нельзя выбрать папку, а открытие книги из «Файлов» в Tabiyomi не работает. Положите книги в собственную папку Tabiyomi («Файлы» › «На iPhone» › Tabiyomi › local) — приложение читает её само — или добавьте их через «Импорт».';
  }

  @override
  String get show_in_files => 'Показать в «Файлах»';

  @override
  String get remove_from_library => 'Убрать из библиотеки';

  @override
  String get delete_file_everywhere => 'Удалить файл везде';

  @override
  String local_files_not_deleted(String titles) {
    return 'Некоторые файлы не удалось удалить, поэтому они остаются в библиотеке: $titles';
  }

  @override
  String get keep_on_this_device => 'Оставить на этом устройстве';

  @override
  String get also_delete_downloads => 'Удалить и загруженные файлы';

  @override
  String get backup_restored => 'Резервная копия восстановлена';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Блокировка приложения выключена: на устройстве больше нет код-пароля или биометрии.';

  @override
  String get photos_access_denied =>
      'Tabiyomi не может добавлять в «Фото». Разрешите в Настройках > «Конфиденциальность и безопасность» > «Фото».';

  @override
  String get picture_not_saved => 'Не удалось сохранить изображение';

  @override
  String get picture_not_available => 'Изображение ещё не загрузилось';

  @override
  String get downloads_stay_where_they_are =>
      'Прежние загрузки остаются в своей папке. Пока она существует, приложение находит и удаляет их там. Новые загрузки идут в новую папку.';

  @override
  String get mark_previous_as_read => 'Отметить предыдущие прочитанными';

  @override
  String get already_downloaded_or_queued => 'Уже загружено или в очереди';

  @override
  String get no_unread_to_download => 'Нет непрочитанного для загрузки';

  @override
  String get no_unwatched_to_download => 'Нет непросмотренного для загрузки';

  @override
  String get no_chapters => 'Нет глав';

  @override
  String get no_episodes => 'Нет эпизодов';

  @override
  String get no_chapters_match_filters => 'Под фильтры ничего не подходит';

  @override
  String get clear_filters => 'Сбросить фильтры';

  @override
  String get pull_to_refresh_chapters =>
      'Потяните вниз, чтобы снова запросить источник.';

  @override
  String get device_sync_invite_failed =>
      'Не удалось начать сопряжение. Убедитесь, что это устройство — хост, и повторите.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Не удалось обновить $tracker. Отправим снова, когда откроется приложение или вернётся сеть.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Прогресс ещё не отправлен: отправим при открытии приложения или возвращении сети';

  @override
  String tracker_login_failed(String tracker) {
    return 'Не удалось войти в $tracker. Попробуйте ещё раз.';
  }

  @override
  String get shelf_search_results => 'Результаты поиска';

  @override
  String get shelf_continue_watching_series => 'Продолжить просмотр: сериалы';

  @override
  String get shelf_continue_watching_movies => 'Продолжить просмотр: фильмы';

  @override
  String get shelf_watchlist_series => 'Буду смотреть: сериалы';

  @override
  String get shelf_watchlist_movies => 'Буду смотреть: фильмы';

  @override
  String get shelf_trending_series => 'Сериалы в тренде';

  @override
  String get shelf_trending_movies => 'Фильмы в тренде';

  @override
  String get shelf_popular_series => 'Популярные сериалы';

  @override
  String get shelf_popular_movies => 'Популярные фильмы';

  @override
  String get shelf_top_series => 'Лучшие сериалы всех времён';

  @override
  String get shelf_top_movies => 'Лучшие фильмы всех времён';

  @override
  String get shelf_airing_series => 'Выходящие сериалы';

  @override
  String get shelf_airing_anime => 'Выходящее аниме';

  @override
  String get shelf_popular_anime => 'Популярное аниме';

  @override
  String get shelf_upcoming_anime => 'Скоро: аниме';

  @override
  String get shelf_latest_anime => 'Новинки аниме';

  @override
  String get shelf_best_rated_anime => 'Аниме с лучшими оценками';

  @override
  String get shelf_trending_anime => 'Аниме в тренде';

  @override
  String get shelf_continue_reading => 'Продолжить чтение';

  @override
  String get shelf_popular_manga => 'Популярная манга';

  @override
  String get shelf_top_manga => 'Лучшая манга';

  @override
  String get shelf_top_manhwa => 'Лучшая манхва';

  @override
  String get shelf_top_manhua => 'Лучшие маньхуа';

  @override
  String get shelf_upcoming_manga => 'Скоро: манга';

  @override
  String get shelf_trending_manga => 'Манга в тренде';

  @override
  String get shelf_latest_manga => 'Новинки манги';

  @override
  String get shelf_best_rated_manga => 'Манга с лучшими оценками';

  @override
  String get shelf_trending_novels => 'Ранобэ в тренде';

  @override
  String get shelf_popular_novels => 'Популярные ранобэ';

  @override
  String get shelf_best_rated => 'С лучшими оценками';

  @override
  String get shelf_most_read => 'Самое читаемое';

  @override
  String repositories_not_read(String names) {
    return 'Не удалось прочитать: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Обновлены расширения: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Не удалось обновить: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Потяните вниз, чтобы снова прочитать репозитории.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Читает репозитории при открытии приложения. Потяните вниз на вкладке «Расширения», чтобы прочитать сейчас.';

  @override
  String get android_proxy_description =>
      'Необязательно: адрес устройства с M-Extension-Server, чтобы запускать там расширения Mihon.';

  @override
  String get delete_cookies_message =>
      'Это выполнит выход с сайта этого источника в приложении.';

  @override
  String get uninstall_extension_detail =>
      'Его настройки и входы будут удалены. Тайтлы в библиотеке останутся.';

  @override
  String get needs_page_tap_zones =>
      'Включите «Листать касанием по краям», чтобы пользоваться этим.';

  @override
  String get auto_library_update_when =>
      'Проверяет библиотеку на новые главы, когда приложение открывают или возвращаются в него и прошло указанное время. Пока приложение закрыто, проверка не идёт.';

  @override
  String get user_agent_reset_hint =>
      'Оставьте пустым, чтобы вернуть значение по умолчанию.';

  @override
  String get paused => 'На паузе';

  @override
  String get queued => 'В очереди';

  @override
  String get download_empty_chapter => 'Источник прислал пустую главу';

  @override
  String get drag_to_reorder => 'Перетащите, чтобы изменить порядок';

  @override
  String get bar_mark_read => 'Прочитано';

  @override
  String get bar_mark_unread => 'Не прочитано';

  @override
  String get bar_mark_seen => 'Просмотрено';

  @override
  String get bar_mark_unseen => 'Не смотрено';

  @override
  String get bar_mark_previous => 'Предыдущие';

  @override
  String get bar_unbookmark => 'Убрать';

  @override
  String get bar_buttons_title => 'Кнопки на панели';

  @override
  String get bar_buttons_help =>
      'Перетаскивайте, чтобы изменить порядок. Выключенное остаётся в ⋮ вверху.';

  @override
  String get bar_buttons_help_player =>
      'Перетаскивайте, чтобы изменить порядок. Выключенное остаётся в настройках.';

  @override
  String get bar_buttons_help_remote =>
      'Меняйте порядок стрелками. Выключенное остаётся в ⋮ вверху.';

  @override
  String get bar_names => 'Подписи под кнопками';

  @override
  String get bar_names_info => 'В читалках и плеере';

  @override
  String get bar_always_there => 'всегда на месте';

  @override
  String get bar_pages => 'Страницы';

  @override
  String get bar_mode => 'Режим';

  @override
  String get bar_crop => 'Обрезать';

  @override
  String get bar_double => 'Разворот';

  @override
  String get bar_save_page => 'Сохранить страницу';

  @override
  String get bar_web => 'Веб';

  @override
  String reader_read_from(String group) {
    return 'Читать перевод $group';
  }

  @override
  String get reader_read_copy => 'Читать другую копию';

  @override
  String get delete_all_downloads => 'Удалить все загрузки';

  @override
  String get delete_all_downloads_message =>
      'Все загруженные главы и эпизоды удалятся с устройства, очередь загрузок очистится. Тайтлы останутся в библиотеке.';

  @override
  String get downloads_deleted => 'Загрузки удалены';

  @override
  String get local_folders_read => 'Локальные папки перечитаны';

  @override
  String local_folder_overlap(String name) {
    return 'Пересекается с уже добавленной папкой $name.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Доступ к $name восстановлен.';
  }

  @override
  String get local_folder_cant_reach => 'Недоступна';

  @override
  String get local_folder_access_lost => 'Доступ потерян';

  @override
  String get local_folder_repick => 'Выбрать заново';

  @override
  String get local_folder_change_location => 'Изменить расположение';

  @override
  String get remove_local_folder => 'Убрать папку';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будут скрыты $count тайтла, пока папку не добавят снова.',
      many: 'Будут скрыты $count тайтлов, пока папку не добавят снова.',
      few: 'Будут скрыты $count тайтла, пока папку не добавят снова.',
      one: 'Будет скрыт $count тайтл, пока папку не добавят снова.',
      zero: 'Ни один тайтл не будет скрыт.',
    );
    return 'Ваши файлы останутся на месте. $_temp0';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла',
      many: '$count тайтлов',
      few: '$count тайтла',
      one: '$count тайтл',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Все';

  @override
  String get local_empty_no_folder => 'Пока нет папок';

  @override
  String get local_empty_no_folder_msg =>
      'Добавьте папку с книгами, мангой или аниме или откройте файл из «Файлов».';

  @override
  String get local_empty_no_titles => 'В ваших папках ничего не найдено';

  @override
  String get local_formats_novel =>
      'Книги читаются из файлов EPUB, MOBI, AZW3, FB2 и TXT: по одному или папкой на каждое название.';

  @override
  String get local_formats_novel_no_web =>
      'Книги читаются из файлов EPUB и TXT: по одному или папкой на каждое название. MOBI, AZW3 и FB2 не поддерживаются.';

  @override
  String get local_formats_manga =>
      'Каждый тайтл — папка с главами: папки с картинками или файлы CBZ, ZIP, CBT и TAR. Картинки — JPG, PNG и WebP.';

  @override
  String get local_formats_anime =>
      'Каждый тайтл — папка с видеофайлами (MP4, MKV, MOV, AVI, FLV, WMV или MPEG) или аудиофайлами. Аудиокнига одним файлом (M4B, MP3, M4A, AAC, OGG, Opus или FLAC) может лежать и отдельно.';

  @override
  String get local_book_in_icloud =>
      'Эта книга ещё в iCloud, на устройстве её пока нет.';

  @override
  String get local_book_in_icloud_short => 'В iCloud';

  @override
  String get local_book_cant_read => 'Не читается';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Не удалось прочитать $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтла',
      many: '$titles тайтлов',
      few: '$titles тайтла',
      one: '$titles тайтл',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders папках',
      many: '$folders папках',
      few: '$folders папках',
      one: '$folders папке',
    );
    return '$_temp0 в $_temp1';
  }

  @override
  String get local_source_empty => 'Пока ничего не найдено';

  @override
  String get local_title_gone => 'Этого тайтла больше нет в ваших папках.';

  @override
  String local_folder_name_used(String name) {
    return 'Папка с именем $name уже есть.';
  }

  @override
  String get local_folder_name_invalid => 'В имени не может быть / или \\';

  @override
  String get details => 'Подробнее';

  @override
  String get sync_pair_again =>
      'Хост больше не знает это устройство. Выполните сопряжение заново в Настройки > Резервные копии и синхронизация.';

  @override
  String get book_copy => 'Копировать';

  @override
  String get book_highlight => 'Выделить';

  @override
  String get book_note => 'Заметка';

  @override
  String get book_go_to_note => 'К заметке';

  @override
  String get book_copied => 'Скопировано';

  @override
  String get book_lookup_copy_text => 'Копировать выделенный текст';

  @override
  String book_cannot_open(String message) {
    return 'Не удаётся открыть книгу: $message';
  }

  @override
  String get book_cannot_open_now => 'Сейчас книгу не удаётся открыть.';

  @override
  String get book_format_not_supported =>
      'Читалка на этом устройстве открывает только книги EPUB и TXT. Преобразуйте книгу в EPUB, чтобы читать её здесь.';

  @override
  String get book_back => 'Назад';

  @override
  String book_back_to_page(String page) {
    return 'Назад на стр. $page';
  }

  @override
  String get book_back_to_timer => 'Вернуться к месту запуска таймера';

  @override
  String get bar_listen => 'Слушать';

  @override
  String get bar_rotate => 'Повернуть';

  @override
  String get bar_scroll => 'Прокрутка';

  @override
  String book_page(String page) {
    return 'Стр. $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Гл. $number';
  }

  @override
  String get book_contents => 'Содержание';

  @override
  String get book_bookmarks => 'Закладки';

  @override
  String get book_highlights => 'Выделения';

  @override
  String get book_look => 'Темы и настройки';

  @override
  String book_page_of(String current, String total) {
    return '$current из $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Глава $current из $total';
  }

  @override
  String book_minutes_left(int count) {
    return 'До конца главы $count мин';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В главе осталось $count страницы',
      many: 'В главе осталось $count страниц',
      few: 'В главе осталось $count страницы',
      one: 'В главе осталась $count страница',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'До конца книги $time';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get book_status_cycle => 'Показать другой прогресс';

  @override
  String get book_highlight_deleted => 'Выделение удалено';

  @override
  String get book_bookmark_removed => 'Закладка удалена';

  @override
  String get book_incognito_not_saved =>
      'Инкогнито: выделения и заметки не сохраняются.';

  @override
  String get book_underline => 'Подчеркнуть';

  @override
  String get book_color_yellow => 'Жёлтый';

  @override
  String get book_color_green => 'Зелёный';

  @override
  String get book_color_blue => 'Синий';

  @override
  String get book_color_pink => 'Розовый';

  @override
  String get book_color_purple => 'Фиолетовый';

  @override
  String get book_search_previous => 'Предыдущий результат';

  @override
  String get book_search_next => 'Следующий результат';

  @override
  String book_search_position(int current, int total) {
    return '$current из $total';
  }

  @override
  String get book_settings_reset => 'Настройки сброшены';

  @override
  String get vocabulary_no_match => 'Подходящих сохранённых слов нет';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова удалено',
      many: '$count слов удалено',
      few: '$count слова удалены',
      one: '$count слово удалено',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Экспорт';

  @override
  String get book_no_bookmarks =>
      'Закладок пока нет. Нажмите на закладку вверху, чтобы отметить страницу.';

  @override
  String get book_no_highlights =>
      'Выделений пока нет. Выделите текст, чтобы отметить его или добавить заметку.';

  @override
  String get book_search_hint => 'Искать в этой книге';

  @override
  String book_go_to_page(String page) {
    return 'Перейти на стр. $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Перейти к главе $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count результата',
      many: '$count результатов',
      few: '$count результата',
      one: '$count результат',
      zero: 'Нет результатов',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Словарь iOS';

  @override
  String get book_translate_into => 'Переводить на';

  @override
  String get book_second_language => 'Второй язык';

  @override
  String book_second_language_for(String language) {
    return 'Для текста, уже написанного на $language';
  }

  @override
  String get book_lookup => 'Найти';

  @override
  String get book_device_language => 'Язык устройства';

  @override
  String get book_lookup_speak => 'Произнести';

  @override
  String get book_lookup_save => 'Сохранить в словарик';

  @override
  String get book_lookup_saved => 'Сохранено в словарик';

  @override
  String get book_lookup_known => 'Уже сохранено';

  @override
  String get book_lookup_saved_empty => 'Сохранено без значения';

  @override
  String get book_lookup_removed => 'Убрано из словарика';

  @override
  String get book_lookup_try_part => 'Найти часть:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Для перевода ($languages) нужна разовая загрузка, потом работает без сети.';
  }

  @override
  String get book_lookup_download => 'Загрузить';

  @override
  String book_lookup_downloading(String languages) {
    return 'Подготовка перевода на этом устройстве: $languages';
  }

  @override
  String book_lookup_same(String language) {
    return 'Это уже $language. Выберите второй язык для перевода.';
  }

  @override
  String get book_lookup_search_languages => 'Поиск языка';

  @override
  String get book_lookup_on_device => 'На этом устройстве';

  @override
  String get book_lookup_recent => 'Недавние';

  @override
  String get book_lookup_all => 'Все языки';

  @override
  String get book_chapter_slow => 'Эта глава загружается слишком долго.';

  @override
  String get book_lookup_instant =>
      'Сразу открывать карточку удержанного слова';

  @override
  String get book_lookup_edge => 'Положение карточки';

  @override
  String get book_lookup_auto => 'Авто';

  @override
  String get book_lookup_top => 'Сверху';

  @override
  String get book_lookup_bottom => 'Снизу';

  @override
  String get book_lookup_to_top => 'Переместить карточку вверх';

  @override
  String get book_lookup_to_bottom => 'Переместить карточку вниз';

  @override
  String get book_lookup_in_sentence => 'В этом предложении';

  @override
  String get book_lookup_ask_meaning => 'Спросить ИИ о значении здесь';

  @override
  String get book_lookup_find => 'Найти в этой книге';

  @override
  String get book_lookup_remove => 'Убрать из словарика';

  @override
  String get book_translate => 'Перевести';

  @override
  String get book_dictionary => 'Словарь';

  @override
  String get book_translator => 'Переводчик';

  @override
  String get book_lookup_translation => 'Перевод';

  @override
  String get book_lookup_back => 'Назад';

  @override
  String get book_pronunciation => 'Произношение';

  @override
  String book_lookup_similar(String words) {
    return 'Похожие: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Ни в одном словаре нет «$word».';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Нет статьи «$word» в $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary недоступен. Проверьте соединение.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary отклонил запрос.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary ответил, но ответ не удалось прочитать.';
  }

  @override
  String get book_offline_missing =>
      'Офлайн-словаря на этом устройстве ещё нет.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Найти «$phrase»';
  }

  @override
  String book_lookup_needs_key(String name) {
    return 'Для $name нужен ваш ключ: добавьте его в настройках словаря, раздел «Переводчик».';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name не принял ключ$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: слишком много запросов или квота исчерпана$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'Не удалось связаться с $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name не ответил вовремя.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name не переводит: $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name не смог это перевести$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Попробовать $name';
  }

  @override
  String get book_lookup_not_saved => 'Не удалось сохранить слово.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge англо-китайский';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Двуязычный';

  @override
  String get book_dictionary_about_bing => 'Двуязычный, с примерами';

  @override
  String get book_dictionary_about_cambridge_zh => 'Двуязычный, для изучающих';

  @override
  String get book_dictionary_about_offline => 'Офлайн, двуязычный';

  @override
  String get book_dictionary_about_cambridge => 'Для изучающих, с уровнями';

  @override
  String get book_dictionary_about_oxford => 'Для изучающих';

  @override
  String get book_dictionary_about_longman => 'Для изучающих';

  @override
  String get book_dictionary_about_google => 'Краткие определения и синонимы';

  @override
  String get book_dictionary_about_vocabulary => 'Объяснения простыми словами';

  @override
  String get book_dictionary_en => 'Словарь для английского';

  @override
  String get book_dictionary_zh => 'Словарь для китайского';

  @override
  String get book_dictionaries => 'Словари';

  @override
  String get book_dictionary_other => 'Словарь для других языков';

  @override
  String get book_dictionaries_order_note =>
      'Отвечает первый включённый. Если в нём нет статьи или он недоступен, подключаются остальные по порядку.';

  @override
  String get book_offline_state_missing => 'Не загружен';

  @override
  String get book_lookup_card_settings => 'Карточка';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Нет в $dictionary. Из $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why Из $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Нет ответа от: $dictionaries.';
  }

  @override
  String get book_lookup_none_on => 'Все словари для этого слова выключены.';

  @override
  String get book_lookup_did_you_mean => 'Возможно, вы имели в виду:';

  @override
  String get book_dictionary_about_apple =>
      'От Apple, включённые в настройках iOS';

  @override
  String get book_dictionary_about_guifan =>
      'Нормативный китайский, с английским';

  @override
  String get book_dictionary_about_moedict =>
      'Тайваньский, есть и старые слова';

  @override
  String get book_dictionary_about_hanying => 'Двуязычный';

  @override
  String get book_dictionary_about_cedict =>
      'Офлайн, двуязычный · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Энциклопедия';

  @override
  String get book_dictionary_about_wiktionary => 'Свободный, много языков';

  @override
  String get book_lookup_google => 'Искать в Google';

  @override
  String get book_translator_apple => 'Apple Переводчик';

  @override
  String get book_translator_ai => 'Модель ИИ';

  @override
  String get book_translator_about_google => 'Бесплатно, ключ не нужен';

  @override
  String get book_translator_about_apple =>
      'На этом iPhone: текст остаётся на нём';

  @override
  String get book_translator_about_deepl =>
      'Ваш API-ключ DeepL; бесплатный тариф даёт 500 000 символов в месяц';

  @override
  String get book_translator_about_azure =>
      'Ваш ключ Azure Translator; бесплатный уровень даёт 2 миллиона символов в месяц';

  @override
  String get book_translator_about_ai =>
      'Сервис из «Спросить ИИ»; он же объясняет значение слова здесь';

  @override
  String get book_translator_key => 'Ключ';

  @override
  String get book_translator_region => 'Регион';

  @override
  String get book_translator_url => 'Адрес API';

  @override
  String get book_translator_model => 'Модель';

  @override
  String get book_translator_keys_stay =>
      'Ключи хранятся в защищённом хранилище устройства. Они не синхронизируются, а перенести их может только копия с паролем.';

  @override
  String get book_translator_show_key => 'Показать ключ';

  @override
  String get book_translator_hide_key => 'Скрыть ключ';

  @override
  String get book_translator_key_failed =>
      'Не удалось сохранить ключ на устройстве. Он действует, пока приложение не закрыто.';

  @override
  String get book_form_possessive => 'притяжательная форма';

  @override
  String get book_form_plural => 'множественное число';

  @override
  String get book_form_past => 'прошедшее время';

  @override
  String get book_form_past_participle => 'причастие прошедшего времени';

  @override
  String get book_form_ing => 'причастие настоящего времени';

  @override
  String get book_form_third => '3-е лицо единственного числа';

  @override
  String get book_form_comparative => 'сравнительная степень';

  @override
  String get book_form_superlative => 'превосходная степень';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds от $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Форма слова $base';
  }

  @override
  String get book_lookup_more => 'Ещё';

  @override
  String get book_lookup_less => 'Свернуть';

  @override
  String get book_offline_dictionary => 'Офлайн-словарь';

  @override
  String book_offline_delete_msg(String size) {
    return 'Удалить офлайн-словарь? Чтобы пользоваться им, придётся загрузить снова ($size).';
  }

  @override
  String get book_offline_delete_failed => 'Не удалось удалить словарь.';

  @override
  String book_offline_download(String size) {
    return 'Загрузить ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Загрузка… $percent%';
  }

  @override
  String get book_offline_failed => 'Не удалось загрузить словарь.';

  @override
  String get book_auto_slower => 'Медленнее';

  @override
  String get book_auto_faster => 'Быстрее';

  @override
  String book_auto_wpm(int words) {
    return '$words сл/мин';
  }

  @override
  String get book_translate_paragraphs => 'Перевод под абзацами';

  @override
  String get book_translate_paragraphs_about =>
      'Переводчиком, выбранным для поиска слов';

  @override
  String get book_search_all_chapters => 'Искать во всех главах';

  @override
  String get book_search_opened_only =>
      'Поиск прошёл только по скачанным и открытым главам; остальные загружаются из источника';

  @override
  String get book_pictures => 'Изображения';

  @override
  String book_picture_number(int number) {
    return 'Изображение $number';
  }

  @override
  String get book_no_pictures => 'В этой книге нет изображений.';

  @override
  String get book_no_pictures_opened => 'В открытых главах изображений нет.';

  @override
  String get book_pictures_all_chapters => 'Смотреть во всех главах';

  @override
  String get book_pictures_opened_only =>
      'Просмотрены только открытые главы; остальные загружаются из источника';

  @override
  String get book_show_in_book => 'Показать в книге';

  @override
  String get vocabulary => 'Словарик';

  @override
  String get vocabulary_empty =>
      'Здесь появятся слова, сохранённые из карточки словаря в книге.';

  @override
  String get vocabulary_go_to_place => 'К месту в книге';

  @override
  String get vocabulary_book_gone =>
      'Этой книги больше нет в вашей библиотеке.';

  @override
  String get vocabulary_all_books => 'Все книги';

  @override
  String get vocabulary_review => 'Повторить';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова на сегодня',
      many: '$count слов на сегодня',
      few: '$count слова на сегодня',
      one: '$count слово на сегодня',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Повторять нечего';

  @override
  String vocabulary_review_waits(String when) {
    return 'Повторять нечего · следующее: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Следующее: $when';
  }

  @override
  String get vocabulary_when_later => 'сегодня позже';

  @override
  String get vocabulary_when_tomorrow => 'завтра';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На сегодня осталось: $count',
      many: 'На сегодня осталось: $count',
      few: 'На сегодня осталось: $count',
      one: 'На сегодня осталось: $count',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Показать ответ';

  @override
  String get review_again => 'Снова';

  @override
  String get review_hard => 'Трудно';

  @override
  String get review_good => 'Хорошо';

  @override
  String get review_easy => 'Легко';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'На сегодня всё';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Повторено $count слова',
      many: 'Повторено $count слов',
      few: 'Повторено $count слова',
      one: 'Повторено $count слово',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Ещё десять';

  @override
  String get anki_add => 'Добавить в Anki';

  @override
  String get anki_export => 'Экспорт для Anki';

  @override
  String get anki_added => 'Добавлено в Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправить $count новых слова',
      many: 'Отправить $count новых слов',
      few: 'Отправить $count новых слова',
      one: 'Отправить $count новое слово',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В Anki отправлено $count слова',
      many: 'В Anki отправлено $count слов',
      few: 'В Anki отправлено $count слова',
      one: 'В Anki отправлено $count слово',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Обновлено в Anki';

  @override
  String get anki_connect_missing =>
      'Откройте Anki с дополнением AnkiConnect, чтобы добавлять карточки.';

  @override
  String get anki_mobile_missing =>
      'Установите AnkiMobile, чтобы добавлять карточки.';

  @override
  String anki_failed(String error) {
    return 'Anki не принял карточку: $error';
  }

  @override
  String get anki_settings => 'Карточки Anki';

  @override
  String get anki_button => 'Карточка в одно касание';

  @override
  String get anki_button_info =>
      'Кнопка на карточке слова сразу добавляет его в Anki';

  @override
  String get anki_word_audio => 'Произношение слова';

  @override
  String get anki_picture => 'Картинка';

  @override
  String get anki_deck => 'Колода';

  @override
  String get anki_note_type => 'Тип записи';

  @override
  String get anki_front_field => 'Поле лицевой стороны';

  @override
  String get anki_back_field => 'Поле оборотной стороны';

  @override
  String get anki_profile => 'Профиль AnkiMobile (необязательно)';

  @override
  String local_scan_failed(String error) {
    return 'Не удалось прочитать папку книг: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Не удалось сохранить библиотеку: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count книги ещё в iCloud: их главы появятся по Wi-Fi или когда вы их откроете',
      many:
          '$count книг ещё в iCloud: их главы появятся по Wi-Fi или когда вы их откроете',
      few:
          '$count книги ещё в iCloud: их главы появятся по Wi-Fi или когда вы их откроете',
      one:
          '$count книга ещё в iCloud: её главы появятся по Wi-Fi или когда вы её откроете',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Не удалось прочитать $names: повреждены или защищены DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Не удалось открыть $names: папка могла переместиться, или пропал доступ к диску или iCloud';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Не удаётся открыть $names: папка больше недоступна. Выберите её снова.';
  }

  @override
  String get book_note_hint => 'Добавить заметку';

  @override
  String get book_finished => 'Вы дошли до конца';

  @override
  String book_next(String name) {
    return 'Далее: $name';
  }

  @override
  String get book_theme_auto => 'Авто';

  @override
  String get book_theme_white => 'Белая';

  @override
  String get book_theme_paper => 'Бумага';

  @override
  String get book_theme_calm => 'Спокойная';

  @override
  String get book_theme_focus => 'Фокус';

  @override
  String get book_theme_quiet => 'Тихая';

  @override
  String get book_theme_night => 'Ночь';

  @override
  String get book_theme_custom => 'Своя';

  @override
  String get book_font => 'Шрифт';

  @override
  String get book_font_original => 'Оригинал';

  @override
  String get book_font_zh => 'Шрифт для китайских книг';

  @override
  String book_font_delete_msg(String size) {
    return 'Удалить этот шрифт? Чтобы пользоваться им, придётся загрузить снова ($size).';
  }

  @override
  String get book_font_failed => 'Не удалось загрузить шрифт.';

  @override
  String get book_view => 'Вид';

  @override
  String get book_view_books => 'Вид книг';

  @override
  String get book_view_web => 'Вид веб-ранобэ';

  @override
  String get book_view_pages => 'Страницы';

  @override
  String get book_view_scroll => 'Прокрутка';

  @override
  String get book_stop_at_chapter_ends => 'Останавливаться в конце глав';

  @override
  String get book_page_turn => 'Перелистывание';

  @override
  String get book_turn_slide => 'Сдвиг';

  @override
  String get book_turn_curl => 'Загиб';

  @override
  String get book_turn_fade => 'Растворение';

  @override
  String get book_turn_none => 'Нет';

  @override
  String get book_two_pages => 'Две страницы рядом на широком экране';

  @override
  String get book_taps => 'Касания';

  @override
  String get book_taps_margins => 'Листают поля';

  @override
  String get book_taps_forward => 'Обе вперёд';

  @override
  String get book_taps_none => 'Только меню';

  @override
  String get book_layout => 'Макет';

  @override
  String get book_line_spacing => 'Межстрочный интервал';

  @override
  String get book_as_book => 'Как в книге';

  @override
  String get book_margins => 'Поля';

  @override
  String get book_line_length => 'Длина строки';

  @override
  String get book_character_spacing => 'Интервал между буквами';

  @override
  String get book_word_spacing => 'Интервал между словами';

  @override
  String get book_paragraphs => 'Абзацы';

  @override
  String get book_paragraphs_indent => 'С отступом';

  @override
  String get book_paragraphs_spaced => 'С промежутком';

  @override
  String get book_justify => 'Выравнивать по ширине';

  @override
  String get book_hyphenate => 'Перенос слов';

  @override
  String get book_bold => 'Жирный текст';

  @override
  String get book_publisher_styles => 'Оформление книги';

  @override
  String get book_horizontal_text => 'Горизонтальный текст';

  @override
  String get book_vertical_text => 'Вертикальное письмо';

  @override
  String get book_marks => 'Пометки';

  @override
  String get book_no_marks =>
      'Пока ничего не отмечено. Нажмите на закладку вверху или выделите текст.';

  @override
  String get book_no_notes =>
      'Заметок пока нет. Выделите текст, чтобы добавить.';

  @override
  String book_note_line(String note) {
    return 'Заметка: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'страница $page из $total';
  }

  @override
  String get book_other_buttons => 'Другие кнопки';

  @override
  String get book_jump_title => 'Перейти';

  @override
  String get book_jump_page => 'Страница';

  @override
  String get book_jump_chapter => 'Глава';

  @override
  String get book_jump_percent => 'Проценты';

  @override
  String get book_line_guide => 'Линейка для строки';

  @override
  String get book_status_line => 'Строка состояния';

  @override
  String get book_show_page => 'Номер страницы';

  @override
  String get book_show_place => 'Номер страницы или главы';

  @override
  String get book_show_pages_left => 'Осталось страниц в главе';

  @override
  String get book_show_time_left => 'Осталось времени в главе';

  @override
  String get book_show_percent => 'Процент книги';

  @override
  String get book_read_aloud => 'Читать вслух';

  @override
  String get book_nothing_to_read => 'Здесь нечего читать вслух';

  @override
  String get book_sleep_timer => 'Таймер сна';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes мин';
  }

  @override
  String get book_sleep_chapter_end => 'Конец главы';

  @override
  String get sleep_episode_end => 'Конец эпизода';

  @override
  String get sleep_timer_paused => 'Пауза по таймеру сна';

  @override
  String sleep_timer_again(String length) {
    return 'Таймер сна запущен снова: $length';
  }

  @override
  String get sleep_time_left => 'Осталось';

  @override
  String get sleep_set_for => 'Задано';

  @override
  String get sleep_stops_at => 'Остановится в';

  @override
  String sleep_stops_at_time(String time) {
    return 'Остановится в $time';
  }

  @override
  String get sleep_or_at_end => 'Или остановить в конце';

  @override
  String get sleep_this_chapter => 'этой главы';

  @override
  String get sleep_this_file => 'этого файла';

  @override
  String get sleep_this_episode => 'этого эпизода';

  @override
  String get sleep_the_book => 'книги';

  @override
  String get sleep_whole_book => 'вся книга';

  @override
  String sleep_in(String time) {
    return 'через $time';
  }

  @override
  String get tts_back_to_voice => 'К озвучиваемому тексту';

  @override
  String get tts_voice_automatic => 'Автоматически';

  @override
  String get tts_voice_system => 'Голос системы';

  @override
  String get book_voice => 'Голос';

  @override
  String get book_voice_premium => 'Премиум';

  @override
  String get book_voice_enhanced => 'Улучшенный';

  @override
  String get book_voice_download => 'Получить голос Apple получше';

  @override
  String get book_voice_download_how =>
      'Выйдите из Tabiyomi и откройте Настройки iOS (серая шестерёнка), затем «Универсальный доступ» › «Чтение и речь» › «Голоса». Выберите язык и загрузите голос с пометкой «Улучшенный» или «Премиум». Он появится здесь.';

  @override
  String get speech_rules => 'Правила произношения';

  @override
  String get speech_rules_empty =>
      'Правило заменяет имя, слово или чтение на то, как оно должно звучать, до того как его прочтёт голос.';

  @override
  String get speech_rule_add => 'Добавить правило';

  @override
  String get speech_rule_edit => 'Изменить правило';

  @override
  String get speech_rule_find => 'Найти';

  @override
  String get speech_rule_replace => 'Произносить как';

  @override
  String get speech_rule_regex => 'Регулярное выражение';

  @override
  String get speech_rule_sample => 'Пример предложения';

  @override
  String get speech_rule_silent => 'Не произносится';

  @override
  String speech_rule_sounds(String text) {
    return 'Произносится: $text';
  }

  @override
  String get speech_rule_deleted => 'Правило удалено';

  @override
  String get removed_from_library => 'Удалено из библиотеки';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла удалены из библиотеки',
      many: '$count тайтлов удалены из библиотеки',
      few: '$count тайтла удалены из библиотеки',
      one: '$count тайтл удалён из библиотеки',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Удалено из библиотеки вместе с импортированными файлами';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла отмечены прочитанными',
      many: '$count тайтлов отмечены прочитанными',
      few: '$count тайтла отмечены прочитанными',
      one: '$count тайтл отмечен прочитанным',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла отмечены непрочитанными',
      many: '$count тайтлов отмечены непрочитанными',
      few: '$count тайтла отмечены непрочитанными',
      one: '$count тайтл отмечен непрочитанным',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'В этой категории пока пусто';

  @override
  String get empty_category_hint =>
      'Удерживайте тайтл в библиотеке, чтобы выбрать его, затем задайте категории.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp2 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp3 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp4 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters новой главы в $_temp0',
      many: '$chapters новых глав в $_temp1',
      few: '$chapters новые главы в $_temp2',
      one: '$chapters новая глава в $_temp3',
      zero: 'Нет новых глав',
    );
    return '$_temp4';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp1 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp2 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp3 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles тайтлах',
      many: '$titles тайтлах',
      few: '$titles тайтлах',
      one: '$titles тайтле',
    );
    String _temp4 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters нового эпизода в $_temp0',
      many: '$chapters новых эпизодов в $_temp1',
      few: '$chapters новых эпизода в $_temp2',
      one: '$chapters новый эпизод в $_temp3',
      zero: 'Нет новых эпизодов',
    );
    return '$_temp4';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла пропущены по настройкам обновления',
      many: '$count тайтлов пропущены по настройкам обновления',
      few: '$count тайтла пропущены по настройкам обновления',
      one: '$count тайтл пропущен по настройкам обновления',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Ошибки обновления очищены';

  @override
  String get scale_type_fill_screen => 'Заполнить экран';

  @override
  String get scale_type_shrink => 'Только уменьшать';

  @override
  String get danmaku_outline_thin => 'Тонкая';

  @override
  String get danmaku_outline_thick => 'Толстая';

  @override
  String get danmaku_no_outline => 'Без обводки';

  @override
  String get player_finding_video => 'Поиск видео';

  @override
  String get player_other_servers => 'Попробовать другой сервер';

  @override
  String get player_release_to_cancel => 'Отпустите для отмены';

  @override
  String get player_video_failed => 'Это видео не загрузилось';

  @override
  String player_video_failed_from(String source) {
    return 'Видео из $source не загрузилось';
  }

  @override
  String get danmaku_no_limit => 'Без ограничения';

  @override
  String get danmaku_white => 'Всё белым';

  @override
  String get reload_chapter => 'Перезагрузить главу';

  @override
  String get downloads_disk_full =>
      'Не хватает места. Загрузки приостановлены.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count главы в очереди. Загрузки приостановлены.',
      many: '$count глав в очереди. Загрузки приостановлены.',
      few: '$count главы в очереди. Загрузки приостановлены.',
      one: '$count глава в очереди. Загрузки приостановлены.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count эпизода в очереди. Загрузки приостановлены.',
      many: '$count эпизодов в очереди. Загрузки приостановлены.',
      few: '$count эпизода в очереди. Загрузки приостановлены.',
      one: '$count эпизод в очереди. Загрузки приостановлены.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Последняя копия';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels',
      many: '$novels',
      few: '$novels',
      one: '$novels',
    );
    return 'Сейчас в библиотеке: манга — $manga, аниме — $anime, ранобэ — $_temp0.';
  }

  @override
  String get device_sync_leave_message =>
      'Ничего не удаляется ни здесь, ни там. То, что вы удалите здесь за это время, вернётся, если устройство снова подключится.';

  @override
  String get sync_between_devices => 'Между вашими устройствами';

  @override
  String get sync_through_storage => 'Через ваше хранилище';

  @override
  String get sync_pair_with => 'Сопрячь с устройством или сервером';

  @override
  String get sync_pair_with_summary => 'Отсканируйте код или вставьте ссылку';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютером',
      'other': 'устройством',
    });
    return 'Разрешить сопряжение с этим $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Хранит библиотеку, пока приложение открыто';

  @override
  String get webdav_summary => 'Nextcloud, NAS, ваш сервер';

  @override
  String get webdav_address => 'Адрес';

  @override
  String get webdav_address_invalid => 'Это не адрес';

  @override
  String get webdav_change => 'Изменить адрес';

  @override
  String get webdav_connect => 'Подключить';

  @override
  String sync_with_name(String name) {
    return 'Через $name';
  }

  @override
  String get sync_other_way => 'Синхронизировать иначе';

  @override
  String get sync_stop_storage_message =>
      'Ничего не удаляется ни здесь, ни в хранилище.';

  @override
  String get storage_away => 'Хранилище недоступно';

  @override
  String get storage_away_help => 'Проверьте соединение и адрес.';

  @override
  String get storage_certificate =>
      'Это устройство не доверяет его сертификату.';

  @override
  String get storage_sign_in => 'Неверное имя или пароль.';

  @override
  String get storage_forbidden =>
      'С этой учётной записью туда нельзя сохранять файлы.';

  @override
  String get storage_not_found => 'По этому адресу ничего нет.';

  @override
  String get storage_not_webdav => 'Этот адрес не отвечает как WebDAV.';

  @override
  String get storage_conflict =>
      'Хранилище не смогло положить туда файл. Проверьте адрес.';

  @override
  String get storage_locked =>
      'Файл в хранилище заблокирован. Повторите позже.';

  @override
  String get storage_full => 'Хранилище заполнено.';

  @override
  String get storage_other => 'Хранилище ответило ошибкой.';

  @override
  String storage_file_damaged(String device) {
    return 'Файл от $device в хранилище повреждён и пропущен.';
  }

  @override
  String storage_file_newer(String device) {
    return 'На $device более новый Tabiyomi. Обновите это устройство, чтобы принимать от него данные.';
  }

  @override
  String get storage_device_unnamed => 'Другое устройство';

  @override
  String get storage_devices_none =>
      'Здесь ещё не синхронизировалось ни одно устройство';

  @override
  String get storage_forget_message =>
      'Его файлы будут удалены из хранилища. Всё, что оно синхронизировало, останется на ваших устройствах.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютера',
      'other': 'устройства',
    });
    return 'Другие устройства перенимают библиотеку с этого $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютер',
      'other': 'устройство',
    });
    return 'Этот $_temp0 получает всё с других устройств';
  }

  @override
  String get sync_upload_storage_info =>
      'Данные этого устройства заменят совпадающие данные на других. Там ничего не удаляется.';

  @override
  String get sync_download_storage_info =>
      'Загружает всё из хранилища. На этом устройстве ничего не удаляется.';

  @override
  String get storage_forget_unnamed => 'Удалить другое устройство?';

  @override
  String get download_video_quality => 'Качество видео';

  @override
  String get download_video_quality_subtitle =>
      'Какое видео берёт загрузка эпизода, когда у источника их несколько.';

  @override
  String get download_video_first => 'Первое у источника';

  @override
  String get download_video_best => 'Лучшее';

  @override
  String get download_video_smallest => 'Наименьшее';

  @override
  String get keep_screen_on_while_downloading => 'Не гасить экран при загрузке';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Начиная с iOS 26 запущенные вами загрузки продолжаются при заблокированном экране; остальные вскоре останавливаются';

  @override
  String get default_category => 'Категория по умолчанию';

  @override
  String get default_category_description =>
      'Куда попадает тайтл при добавлении в библиотеку';

  @override
  String get default_category_ask => 'Всегда спрашивать';

  @override
  String get default_category_none => 'Без категории';

  @override
  String added_to_category(String name) {
    return 'Добавлено в «$name»';
  }

  @override
  String get change => 'Изменить';

  @override
  String get mark_all_as_read => 'Отметить всё прочитанным';

  @override
  String get marked_as_read => 'Отмечено прочитанным';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'вашу мангу',
      'anime': 'ваше аниме',
      'other': 'ваши мангу и аниме',
    });
    return 'Объединить копию с библиотекой или заменить ею $_temp0?';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'вашу мангу',
      'anime': 'ваше аниме',
      'other': 'ваши мангу и аниме',
    });
    return 'Удаляет $_temp0 и ставит на их место то, что в копии. Всё остальное остаётся.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'манга',
      'anime': 'аниме',
      'other': 'манга и аниме',
    });
    return 'Готово к замене: $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'ваша манга',
      'anime': 'ваше аниме',
      'other': 'ваши манга и аниме',
    });
    return 'Будут удалены $_temp0 (тайтлов: $currentCount), а вместо них добавлены тайтлы из копии: $backupCount. Всё остальное, включая локальные книги, остаётся. Отменить можно только откатом.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'манга',
      'anime': 'аниме',
      'other': 'манга и аниме',
    });
    return 'Заменено: $_temp0. Тайтлов из копии: $count.';
  }

  @override
  String get skip_intro_length => 'Длина пропуска';

  @override
  String get danmaku_delay => 'Задержка комментариев';

  @override
  String get danmaku_delay_hint =>
      'Для комментариев, что появляются слишком рано (+) или поздно (-). Запоминается для этого сериала.';

  @override
  String get fullscreen_phone_info =>
      'Скрывает часы и батарею во время чтения.';

  @override
  String get restore_kotatsu_warning =>
      'Ваша манга и её категории будут заменены теми, что в копии. Аниме, ранобэ и локальные книги останутся. Главы и прогресс чтения не переносятся.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не установлены $count источника: $names',
      many: 'Не установлено $count источников: $names',
      few: 'Не установлены $count источника: $names',
      one: 'Не установлен $count источник: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Спросить ИИ';

  @override
  String get ask_grammar => 'Грамматика';

  @override
  String get ask_simpler => 'Проще';

  @override
  String get ask_background => 'Контекст';

  @override
  String get ask_field_hint => 'Задайте свой вопрос';

  @override
  String get ask_send => 'Отправить';

  @override
  String get ask_stop => 'Стоп';

  @override
  String get ask_thinking => 'Думает…';

  @override
  String ask_asking(String service) {
    return 'Спрашиваем $service…';
  }

  @override
  String get ask_this_iphone => 'Этот iPhone';

  @override
  String get ask_my_computer => 'Мой компьютер';

  @override
  String get ask_other_address => 'Другой адрес';

  @override
  String ask_stood_in(String problem) {
    return '$problem Вместо этого ответил этот iPhone.';
  }

  @override
  String get ask_settings => 'Настройки ИИ';

  @override
  String ask_fail_no_key(String service) {
    return 'У $service ещё нет ключа.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return 'Для $service нужны адрес и модель.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service не принял ключ.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'На счёте $service закончились средства.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service: лимит исчерпан.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count токенов в минуту',
      'tokens_day': '$count токенов в день',
      'requests_day': '$count запросов в день',
      'other': '$count запросов в минуту',
    });
    return '$service даёт этой модели $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Продолжится само через $seconds с.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Повторите через $time.';
  }

  @override
  String get ask_limit_try_later => 'Повторите позже.';

  @override
  String get ask_other_model => 'Другая модель';

  @override
  String get ask_other_translator => 'Другой переводчик';

  @override
  String ask_fail_network(String service) {
    return '$service недоступен. Проверьте соединение.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service отвечал слишком долго.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service заблокировал этот вопрос.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service не может ответить с помощью $model. Выберите другую модель.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return 'Для $model нужен платный аккаунт $service. Выберите другую модель.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Ваш ключ $service не даёт доступа к $model. Выберите другую модель.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Слишком длинно для $service. Выделите меньше.';
  }

  @override
  String ask_fail_server(String service) {
    return 'Сбой на стороне $service. Попробуйте позже.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service не прислал ответа.';
  }

  @override
  String get ask_fail_cut => 'Ответ обрезан по ограничению длины.';

  @override
  String get ask_stopped => 'Остановлено.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service не смог ответить: $detail';
  }

  @override
  String get ask_device_off =>
      'Включите Apple Intelligence в настройках iPhone, чтобы пользоваться его моделью.';

  @override
  String get ask_device_downloading => 'iPhone ещё загружает свою модель.';

  @override
  String get ask_device_ineligible =>
      'Этот iPhone не может запускать модель Apple.';

  @override
  String get ask_device_old => 'Модели Apple нужна iOS 26.';

  @override
  String get ask_device_language =>
      'Модель этого iPhone не говорит на этом языке.';

  @override
  String get ask_device_about =>
      'Бесплатно и без сети; ничего не покидает iPhone';

  @override
  String get ask_keyless_note => 'Бесплатно без ключа: 2 вопроса в минуту.';

  @override
  String ask_sent(String service) {
    return '$service получает выделенное, его предложение и абзац, название и автора книги и ваши вопросы.';
  }

  @override
  String get ask_sent_device => 'Всё остаётся на этом iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google получает выделенное, его предложение и абзац, название и автора книги и ваши вопросы и может использовать отправленное с бесплатными ключами для улучшения своих продуктов.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter передаёт выделенное, его предложение и абзац, название и автора книги и ваши вопросы компании, запускающей модель.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud получает выделенное, его предложение и абзац, название и автора книги и ваши вопросы. По его словам, ничего из этого не хранится.';

  @override
  String get ask_sent_own =>
      'Выделенное, его предложение и абзац, название и автор книги и ваши вопросы отправляются на введённый вами адрес.';

  @override
  String get ask_none => 'Не настроено';

  @override
  String get ask_group_paid => 'Платные';

  @override
  String get ask_group_own => 'Свои';

  @override
  String get ask_key_optional => 'Ключ (если требуется)';

  @override
  String get ask_get_key => 'Получить ключ';

  @override
  String get ask_choose_model => 'Выбрать из списка сервиса';

  @override
  String get ask_no_models => 'Моделей в списке нет.';

  @override
  String get ask_models_works => 'Работают';

  @override
  String get ask_models_untried => 'Ещё не проверены';

  @override
  String get ask_models_fail => 'Не работают';

  @override
  String get ask_models_check => 'Проверить';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Проверить все ($count)',
      one: 'Проверить ($count)',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Проверка, $done из $total';
  }

  @override
  String get ask_models_patience => 'Предел ожидания ответа';

  @override
  String get ask_models_patience_about =>
      'Более медленные модели попадают в раздел «Не работают».';

  @override
  String get ask_models_check_about =>
      'Проверка задаёт каждой модели один короткий вопрос.';

  @override
  String get ask_model_credit => 'Нужны средства на счёте';

  @override
  String get ask_model_access => 'Недоступна для вашего ключа';

  @override
  String get ask_model_unfit => 'Не отвечает на вопросы';

  @override
  String get ask_model_free => 'Бесплатно';

  @override
  String ask_model_slow(int seconds) {
    return 'Дольше $seconds с';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds с';
  }

  @override
  String ask_model_over(int seconds) {
    return 'более $seconds с';
  }

  @override
  String ask_model_score(int score) {
    return '$score из 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score из 100';
  }

  @override
  String get ask_sort_both => 'Лучшие';

  @override
  String get ask_sort_fast => 'Быстрые';

  @override
  String get ask_sort_smart => 'Самые умные';

  @override
  String get ask_scores_from =>
      'Самые умные: сколько из 100 моделей она обходит в слепых голосованиях Arena. ≈ рассчитано по возрасту и цене.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model думает уже $seconds с.';
  }

  @override
  String get ask_testing => 'Проверка…';

  @override
  String get ask_answer_in => 'Язык ответа';

  @override
  String get ask_save_note => 'Сохранить как заметку к слову';

  @override
  String get ask_note_saved => 'Сохранено в заметке к слову';

  @override
  String book_lookup_all_senses(int count) {
    return 'Показать все значения ($count)';
  }

  @override
  String get book_lookup_examples => 'Примеры';

  @override
  String get book_lookup_has_none => 'нет статьи';

  @override
  String get book_lookup_no_reply => 'нет ответа';

  @override
  String get book_lookup_arrange => 'Упорядочить словари…';

  @override
  String get book_lookup_wants_key => 'нужен ключ';

  @override
  String get book_lookup_keys_languages => 'Ключи и языки…';

  @override
  String get ask_meaning => 'Значение здесь';

  @override
  String get ask_examples => 'Примеры';

  @override
  String ask_about(String text) {
    return 'Спросите про «$text»';
  }

  @override
  String get ask_again => 'Спросить снова';

  @override
  String get ask_listen => 'Прослушать';

  @override
  String get ask_device_stand_in =>
      'Использовать этот iPhone, когда сервис не отвечает';

  @override
  String get ask_who => 'Кто должен отвечать?';

  @override
  String get ask_own_key => 'Со своим ключом';

  @override
  String get ask_own_key_about =>
      'Gemini и Groq бесплатны, или ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Добавить или изменить…';

  @override
  String get ask_who_answers => 'Кто отвечает';

  @override
  String get ask_ready => 'Готов';

  @override
  String get ask_not_ready => 'Нужен ключ';

  @override
  String get ask_add_service => 'Добавить сервис';

  @override
  String get ask_add_service_about => 'Бесплатные, платные, ваш компьютер';

  @override
  String get ask_answers => 'Ответы';

  @override
  String get ask_language => 'Язык';

  @override
  String get ask_language_app => 'Приложение';

  @override
  String get ask_language_book => 'Книга';

  @override
  String get ask_length => 'Длина';

  @override
  String get ask_length_short => 'Краткие';

  @override
  String get ask_length_long => 'Подробные';

  @override
  String get ask_at_once => 'Сразу спрашивать значение';

  @override
  String get ask_at_once_about => 'Как только открыта вкладка «Спросить ИИ»';

  @override
  String get ask_questions_on_card => 'Вопросы на карточке';

  @override
  String get ask_own_question => 'Свой вопрос';

  @override
  String get ask_own_question_hint => 'Откуда произошло это слово?';

  @override
  String ask_use_service(String service) {
    return 'Использовать $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Удалить $service';
  }

  @override
  String get ask_suggested => 'Рекомендуем';

  @override
  String ask_works(String service, String seconds) {
    return 'Работает. $service: ответ за $seconds с.';
  }

  @override
  String get ask_get_free_key => 'Получить бесплатный ключ';

  @override
  String get ask_with_free_key => 'С бесплатным ключом';

  @override
  String get ask_no_key_about => 'Без ключа, 2 вопроса в минуту';

  @override
  String get ask_group_free_all => 'Бесплатные';

  @override
  String get ask_translator_needs => 'Выберите сервис для перевода';

  @override
  String ask_removed(String service) {
    return 'Сервис $service удалён';
  }

  @override
  String get manga_reader => 'Читалка манги';

  @override
  String get downloads_and_storage => 'Загрузки и память';

  @override
  String get backup_and_sync => 'Резервные копии и синхронизация';

  @override
  String get group_files_sources => 'Файлы и источники';

  @override
  String get settings_tab_backup => 'Копии';

  @override
  String get settings_tab_pages => 'Страницы';

  @override
  String get settings_tab_controls => 'Управление';

  @override
  String get settings_tab_page => 'Страница';

  @override
  String get settings_tab_controls_screen => 'Управление и экран';

  @override
  String get settings_library_summary => 'Обновления, категории';

  @override
  String get settings_backup_summary => 'Копии, синхронизация устройств';

  @override
  String get settings_voice_per_language => 'Выбирается для каждого языка';

  @override
  String settings_needs_on(String name) {
    return 'Видно, когда «$name» включено';
  }

  @override
  String settings_needs_off(String name) {
    return 'Видно, когда «$name» выключено';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Видно, когда «$name» — «$value»';
  }

  @override
  String get settings_needs_dark => 'Видно в тёмной теме';

  @override
  String get settings_needs_categories => 'Видно, когда есть категории';

  @override
  String get discard_changes => 'Отменить изменения?';

  @override
  String get discard => 'Не сохранять';

  @override
  String get settings_needs_change =>
      'Видно после изменения библиотеки, которое можно отменить';

  @override
  String get flash_frequency => 'Частота вспышек';

  @override
  String get flash_length => 'Длительность вспышки';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Каждые $n страницы',
      many: 'Каждые $n страниц',
      few: 'Каждые $n страницы',
      one: 'Каждую $n страницу',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n мс';
  }

  @override
  String get video_decoding => 'Декодирование видео';

  @override
  String get group_scripts => 'Скрипты';

  @override
  String get subtitle_appearance => 'Вид субтитров';

  @override
  String chapter_numbered(int number) {
    return 'Глава $number';
  }

  @override
  String get add_files => 'Добавить файлы';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n файла',
      many: '$n файлов',
      few: '$n файла',
      one: '$n файл',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Осталось $time';
  }

  @override
  String get downloads_by_title_info =>
      'Сколько занимает каждый тайтл; удаление глав и эпизодов';

  @override
  String get free_space => 'Освободить место';

  @override
  String get delete_read_downloads => 'Удалить прочитанное и просмотренное';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count загрузки',
      many: '$count загрузок',
      few: '$count загрузки',
      one: '$count загрузка',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count загрузки',
      many: 'Удалено $count загрузок',
      few: 'Удалены $count загрузки',
      one: 'Удалена $count загрузка',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Сначала крупные';

  @override
  String page_of(int page, int total) {
    return 'Стр. $page из $total';
  }

  @override
  String get unfinished => 'Незаконченные';

  @override
  String get source_check_title => 'Проверить источники';

  @override
  String get source_check_subtitle =>
      'Запросить первую страницу у каждого установленного источника';

  @override
  String get source_check_start => 'Проверить снова';

  @override
  String get source_check_stop => 'Стоп';

  @override
  String source_check_progress(int done, int total) {
    return 'Проверка: ответили $done из $total';
  }

  @override
  String source_check_last(String when) {
    return 'Последняя проверка: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count источника требуют внимания',
      many: '$count источников требуют внимания',
      few: '$count источника требуют внимания',
      one: '$count источник требует внимания',
      zero: 'Все ответившие источники работают',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Ожидает';

  @override
  String get source_check_asking => 'Проверяется';

  @override
  String get source_check_unchecked => 'Не проверен';

  @override
  String get source_check_works => 'Работает';

  @override
  String source_check_slow(int seconds) {
    return 'Работает, но медленно ($seconds с)';
  }

  @override
  String get source_problem_empty => 'Ответ без тайтлов';

  @override
  String get source_problem_browser => 'Нужна проверка в браузере';

  @override
  String get source_problem_refused => 'Сайт отклонил запрос';

  @override
  String get source_problem_busy => 'Слишком много запросов: подождите';

  @override
  String get source_problem_page_missing =>
      'Страница не найдена: сайт мог переехать';

  @override
  String get source_problem_site_not_found => 'Адрес сайта не найден';

  @override
  String get source_problem_no_connection => 'Не удалось подключиться';

  @override
  String get source_problem_site_down => 'Проблемы на сайте';

  @override
  String get source_problem_timed_out => 'Нет ответа вовремя';

  @override
  String get source_problem_extension => 'Ошибка в расширении';

  @override
  String get source_check_open_web => 'Открыть в веб-окне';

  @override
  String get source_check_hide => 'Скрыть источник';

  @override
  String source_hidden(String name) {
    return '$name скрыт. Фильтр в «Обзоре» покажет его снова.';
  }

  @override
  String get sourceless_title => 'Тайтлы без источника';

  @override
  String get sourceless_none => 'У всех тайтлов библиотеки есть источник';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла',
      many: '$count тайтлов',
      few: '$count тайтла',
      one: '$count тайтл',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Установить';

  @override
  String get sourceless_installing => 'Установка';

  @override
  String get missing_sources_title => 'Ваша библиотека вернулась';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count манги',
      many: '$count манг',
      few: '$count манги',
      one: '$count манга',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аниме',
      many: '$count аниме',
      few: '$count аниме',
      one: '$count аниме',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ранобэ',
      many: '$count ранобэ',
      few: '$count ранобэ',
      one: '$count ранобэ',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Чтобы они открывались, нужны $count источника:',
      many: 'Чтобы они открывались, нужно $count источников:',
      few: 'Чтобы они открывались, нужны $count источника:',
      one: 'Чтобы они открывались, нужен $count источник:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Установить $count источника',
      many: 'Установить $count источников',
      few: 'Установить $count источника',
      one: 'Установить $count источник',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Установка $index из $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Установлено $count источника',
      many: 'Установлено $count источников',
      few: 'Установлено $count источника',
      one: 'Установлен $count источник',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Установить $name';
  }

  @override
  String extension_installed(String name) {
    return '$name: установлено';
  }

  @override
  String get open => 'Открыть';

  @override
  String get later => 'Позже';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'У $count тайтлов источники, которых нет ни в одном из ваших репозиториев. Они в разделе «Тайтлы без источника».',
      many:
          'У $count тайтлов источники, которых нет ни в одном из ваших репозиториев. Они в разделе «Тайтлы без источника».',
      few:
          'У $count тайтлов источники, которых нет ни в одном из ваших репозиториев. Они в разделе «Тайтлы без источника».',
      one:
          'У $count тайтла источник, которого нет ни в одном из ваших репозиториев. Он в разделе «Тайтлы без источника».',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first и $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second и $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count тайтлам нужны свои источники. Добавьте репозитории, из которых они взяты.',
      many:
          '$count тайтлам нужны свои источники. Добавьте репозитории, из которых они взяты.',
      few:
          '$count тайтлам нужны свои источники. Добавьте репозитории, из которых они взяты.',
      one:
          '$count тайтлу нужен свой источник. Добавьте репозиторий, из которого он взят.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает $count источников.',
      many: 'Не хватает $count источников.',
      few: 'Не хватает $count источников.',
      one: 'Не хватает $count источника.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тайтла пока не открываются.',
      many: '$count тайтлов пока не открываются.',
      few: '$count тайтла пока не открываются.',
      one: '$count тайтл пока не открывается.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Искать во всех источниках';

  @override
  String get discover => 'Интересное';

  @override
  String get filter_languages => 'Фильтр языков';

  @override
  String get own_files => 'Свои файлы';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютере',
      'other': 'устройстве',
    });
    return 'На этом $_temp0';
  }

  @override
  String get shelf_this_season => 'Этот сезон';

  @override
  String get source_advice_browser =>
      'Откройте в веб-окне, пройдите проверку и попробуйте снова.';

  @override
  String site_check_title(String site) {
    return '$site хочет убедиться, что вы человек';
  }

  @override
  String get site_check_advice =>
      'Пройдите проверку один раз, и страница загрузится сама.';

  @override
  String get site_check_open => 'Открыть проверку';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count произведения ждут этого',
      many: '$count произведений ждут этого',
      few: '$count произведения ждут этого',
      one: '$count произведение ждёт этого',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Откройте в веб-окне: возможно, нужна проверка или вход.';

  @override
  String get source_advice_busy =>
      'Подождите несколько минут и попробуйте снова.';

  @override
  String get source_advice_page_missing =>
      'Проверьте адрес в настройках источника или обновите расширение.';

  @override
  String get source_advice_site_not_found =>
      'Проверьте соединение и адрес в настройках источника.';

  @override
  String get source_advice_no_connection =>
      'Проверьте соединение и попробуйте снова.';

  @override
  String get source_advice_site_down => 'Попробуйте позже.';

  @override
  String get source_advice_timed_out =>
      'Попробуйте снова или откройте в веб-окне, чтобы узнать, работает ли сайт.';

  @override
  String get source_advice_extension => 'Поищите обновление расширения.';

  @override
  String source_scrambles_pages(String name) {
    return '$name перемешивает изображения страниц и требует шага, который это приложение не выполняет';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'данные изображения',
      'zip': 'запись ZIP',
      'other': 'текст',
    });
    return '$name возвращает страницы, которые это приложение пока не может показать ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Сервер расширений ответил HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'Сервер расширений ничего не прислал (HTTP $status). Проверьте, что он запущен: Настройки > Обзор > Сервер расширений.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Не удалось прочитать ответ сервера расширений (HTTP $status)';
  }

  @override
  String get episode_details => 'Об эпизоде';

  @override
  String get web_episode_info => 'Названия и кадры эпизодов из сети';

  @override
  String get web_episode_info_info =>
      'Также дни выхода, пометки филлеров и оценки. Отправляет название в AniList и AniZip, а китайское — в Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Эпизод $number выйдет $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Эпизод $number выйдет сегодня, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Эпизод $number выйдет завтра, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Новая глава ориентировочно: $day';
  }

  @override
  String get chapter_expected_today => 'Новая глава ожидается сегодня';

  @override
  String get chapter_expected_tomorrow => 'Новая глава ожидается завтра';

  @override
  String next_release(String day) {
    return 'Следующий выход: $day';
  }

  @override
  String get next_release_today => 'Следующий выход: сегодня';

  @override
  String get next_release_tomorrow => 'Следующий выход: завтра';

  @override
  String episode_expected(String day) {
    return 'Новый эпизод ориентировочно: $day';
  }

  @override
  String get episode_expected_today => 'Новый эпизод ожидается сегодня';

  @override
  String get episode_expected_tomorrow => 'Новый эпизод ожидается завтра';

  @override
  String get blur_unwatched_pictures =>
      'Размывать кадры непросмотренных эпизодов';

  @override
  String get blur_unwatched_pictures_info => 'Следующий остаётся чётким';

  @override
  String get stall_title => 'Загрузка затянулась';

  @override
  String get no_internet => 'Нет интернета';

  @override
  String get lock_stream_ended => 'Трансляция прервалась';

  @override
  String get lock_file_gone => 'Файла больше нет';

  @override
  String get lock_sound_taken => 'Звук занят другим приложением';

  @override
  String try_server(String server) {
    return 'Попробовать $server';
  }

  @override
  String get keep_waiting => 'Ждать дальше';

  @override
  String get load_again => 'Загрузить заново';

  @override
  String get reader_translate_page => 'Перевести страницу';

  @override
  String get reader_show_original => 'Показать оригинал';

  @override
  String get reader_translating => 'Перевод…';

  @override
  String get reader_reading_page => 'Чтение страницы';

  @override
  String reader_words_unread(String name) {
    return '$name: не удалось прочитать страницу.';
  }

  @override
  String get reader_load_page_again => 'Загрузить эту страницу заново';

  @override
  String get reader_load_again_failed =>
      'Не удалось загрузить эту страницу заново.';

  @override
  String get reader_go_to_page => 'Перейти на страницу';

  @override
  String get torrent_waiting => 'Ожидание торрента';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n пира',
      many: '$n пиров',
      few: '$n пира',
      one: '$n пир',
      zero: 'Пиров пока нет',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return 'Загружено $percent%';
  }

  @override
  String get torrent_no_peers => 'Ни один пир этого торрента не ответил';

  @override
  String get scrub_pictures => 'Кадры при перемотке';

  @override
  String get scrub_pictures_info =>
      'Показывает кадр под пальцем на шкале; загружает чуть больше потока';

  @override
  String get skip_stream_ads => 'Пропускать рекламу в потоках';

  @override
  String get skip_stream_ads_info =>
      'Убирает вставленную в видео рекламу при воспроизведении и загрузке';

  @override
  String subtitle_key_refused(String source) {
    return '$source: ключ отклонён';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: достигнут лимит';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: нет ответа';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: не удаётся подключиться';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: в запросе отказано';
  }

  @override
  String get subtitle_broken => 'Не удалось открыть';

  @override
  String get subtitle_fragment => 'Всего несколько строк';

  @override
  String get subtitle_other_language => 'На другом языке';

  @override
  String subtitle_loaded(String source) {
    return 'Субтитры загружены: $source';
  }

  @override
  String get cast => 'Транслировать на ТВ';

  @override
  String get cast_searching => 'Поиск телевизоров…';

  @override
  String get cast_none_found =>
      'Chromecast и Google TV не найдены. Телевизор должен быть в той же сети Wi-Fi.';

  @override
  String get cast_local_network =>
      'Для Tabiyomi в Настройках также должна быть включена «Локальная сеть».';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Выберите Apple TV или телевизор с AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Воспроизвести видео на $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Подключение к $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Повторное подключение к $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Загрузка на $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Воспроизводится на $device';
  }

  @override
  String get cast_stop => 'Остановить трансляцию';

  @override
  String get cast_volume => 'Громкость ТВ';

  @override
  String get cast_torrent => 'Торренты нельзя воспроизвести на телевизоре.';

  @override
  String get cast_separate_audio =>
      'Этот звук — отдельный файл, телевизор не может играть его вместе с видео. Для трансляции выберите звук самого видео.';

  @override
  String cast_format(String device, String format) {
    return '$device не воспроизводит видео $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device не воспроизводит звук $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Не удалось подключиться к $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device не смог воспроизвести это видео';
  }

  @override
  String cast_lost(String device) {
    return 'Связь с $device потеряна. Возможно, там ещё играет.';
  }

  @override
  String cast_ended(String device) {
    return 'Трансляция на $device завершена';
  }

  @override
  String cast_sound_only(String device) {
    return '$device воспроизводит только звук';
  }

  @override
  String get cast_no_network => 'Подключитесь к Wi-Fi, чтобы транслировать';

  @override
  String get backup_copy_to_sync =>
      'Копировать автокопии на компьютер синхронизации';

  @override
  String get backup_copy_never => 'Копии ещё не отправлялись';

  @override
  String backup_copy_last(String when, String size) {
    return 'Последняя копия: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'Последняя копия слишком велика для компьютера синхронизации (лимит $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Обновите компьютер синхронизации, чтобы хранить там копии';

  @override
  String get backup_copy_needs_auto => 'Автокопирование выключено';

  @override
  String get settings_needs_sync_computer =>
      'Видно при сопряжении с компьютером синхронизации';

  @override
  String get settings_needs_paired =>
      'Появится, когда устройство будет связано';

  @override
  String get sync_backups_title => 'На компьютере синхронизации';

  @override
  String get sync_backups_loading => 'Поиск копий…';

  @override
  String get sync_backups_none => 'Там пока нет копий';

  @override
  String get sync_backups_unreachable => 'Компьютер синхронизации недоступен';

  @override
  String sync_backups_this_device(String name) {
    return '$name (это устройство)';
  }

  @override
  String get sync_backups_downloading => 'Загрузка копии';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done из $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Не удалось загрузить копию: $error';
  }

  @override
  String get sync_backups_gone =>
      'Этой копии больше нет на компьютере синхронизации';

  @override
  String get device_sync_backups_section => 'Копии, хранящиеся здесь';

  @override
  String get device_sync_backups_info =>
      'Сопряжённые устройства копируют сюда свою новейшую автокопию. Хранятся пять последних от каждого.';

  @override
  String get device_sync_backup_delete_title => 'Удалить эту копию?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'компьютера',
      'other': 'устройства',
    });
    return 'Копия резервной копии $name ($when) удаляется с этого $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Уведомлять о новых главах';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Проверяет несколько раз в день, когда позволяет $system, и присылает одно тихое уведомление о новых главах и эпизодах.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Уведомления для Tabiyomi выключены. Разрешите их в настройках $system, в разделе Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      '«Обновление контента» в настройках iOS выключено, поэтому при закрытом приложении ничего не ищется.';

  @override
  String get notify_new_chapters_restricted =>
      'Android ограничивает расход заряда для Tabiyomi, поэтому при закрытом приложении ничего не ищется.';

  @override
  String get open_settings => 'Открыть Настройки';

  @override
  String get turn_on => 'Включить';

  @override
  String get not_now => 'Не сейчас';

  @override
  String get new_chapters_title => 'Новые главы';

  @override
  String get new_episodes_title => 'Новые эпизоды';

  @override
  String get new_chapters_and_episodes_title => 'Новые главы и эпизоды';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count тайтлах',
      many: 'В $count тайтлах',
      few: 'В $count тайтлах',
      one: 'В $count тайтле',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Выключить уведомления о тайтле';

  @override
  String get unmute_title_notifications => 'Включить уведомления о тайтле';

  @override
  String tv_hidden_categories(String all) {
    return 'Все тайтлы находятся в скрытых категориях.\nУдерживайте OK на «$all», чтобы вернуть одну из них.';
  }

  @override
  String get tv_no_match => 'Нет подходящих аниме';

  @override
  String tv_no_match_in(String category) {
    return 'Нет подходящих аниме в категории «$category»';
  }

  @override
  String get tv_filters_match_none =>
      'Под текущие фильтры не подходит ни одно аниме.\nИзмените их кнопкой рядом с поиском.';

  @override
  String get recently_added => 'Недавно добавленные';

  @override
  String get tv_category_empty =>
      'В этой категории пока нет аниме.\nДобавляйте в неё тайтлы со страницы тайтла.';

  @override
  String tv_resume_at(String time) {
    return 'с $time';
  }

  @override
  String tv_new_count(int count) {
    return 'новых: $count';
  }

  @override
  String get decoder_auto_hardware => 'Авто (аппаратный)';

  @override
  String get decoder_software => 'Программный (без аппаратного)';

  @override
  String source_has_episode(String number) {
    return 'Есть эпизод $number';
  }

  @override
  String get source_not_there => 'Там нет';

  @override
  String get source_no_answer => 'Не ответил';

  @override
  String get source_playing_now => 'Сейчас идёт';

  @override
  String back_to_source(String source) {
    return 'Вернуться к $source';
  }

  @override
  String get no_other_source_installed => 'Других источников не установлено';

  @override
  String get auto_server => 'Сам менять сервер';

  @override
  String get auto_server_info => 'После сбоя или 20 секунд без картинки';

  @override
  String player_trying_server(String server) {
    return 'Пробуем $server';
  }

  @override
  String get stream_stats => 'Сведения о потоке';

  @override
  String get stream_stats_info =>
      'Размер, кодек, скорость и пропущенные кадры поверх видео';

  @override
  String stats_ahead(int seconds) {
    return '$seconds с вперёд';
  }

  @override
  String stats_dropped(int count) {
    return 'пропущено: $count';
  }

  @override
  String get mobile_data_quality => 'Лучшее качество по мобильной сети';

  @override
  String get mobile_data_as_given => 'Как даёт источник';

  @override
  String get frame_back => 'Предыдущий кадр';

  @override
  String get frame_forward => 'Следующий кадр';

  @override
  String get skip_mark_start => 'Начало здесь';

  @override
  String get skip_mark_end => 'Конец здесь';

  @override
  String skip_mark_at(String time) {
    return 'Кадр на $time';
  }

  @override
  String get skip_left_after => 'Остаётся после эндинга';

  @override
  String get frame => 'Кадр';

  @override
  String get unread_only => 'Только непрочитанные';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано из обновлений: $count',
      one: 'Убрано из обновлений ($count)',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Ещё не проверялось';

  @override
  String get checked_just_now => 'Проверено только что';

  @override
  String checked_when(String when) {
    return 'Проверено: $when';
  }

  @override
  String get checked_yesterday => 'Проверено вчера';

  @override
  String n_failed(int count) {
    return 'Ошибок: $count';
  }

  @override
  String get check_now => 'Проверить';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'эпизодах',
      'other': 'главах',
    });
    return 'Сообщать о новых $_temp0';
  }

  @override
  String get install_the_source => 'Установить источник';

  @override
  String get change_source => 'Сменить источник';

  @override
  String get source_not_installed => 'Источник не установлен';

  @override
  String get show_original => 'Показать оригинал';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown из $count';
  }

  @override
  String get description_not_loaded => 'Не удалось загрузить описание';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Повторить $count источника',
      many: 'Повторить $count источников',
      few: 'Повторить $count источника',
      one: 'Повторить $count источник',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return 'Источник $source не установлен';
  }

  @override
  String get no_downloads_hint =>
      'Здесь появится то, что вы скачаете для чтения или просмотра без сети.';

  @override
  String get delete_watched_downloads => 'Удалить просмотренное';

  @override
  String get delete_read_only_downloads => 'Удалить прочитанное';

  @override
  String done_of_total(String done, String total) {
    return '$done из $total';
  }

  @override
  String per_second(String size) {
    return '$size/с';
  }

  @override
  String get not_set_up => 'Не настроено';

  @override
  String get not_synced_yet => 'Ещё не синхронизировано';

  @override
  String synced_with(String time, String host) {
    return '$time, с $host';
  }

  @override
  String n_left(int count) {
    return 'Осталось: $count';
  }

  @override
  String n_today(int count) {
    return 'Сегодня: $count';
  }

  @override
  String get titles_tile => 'Тайтлы';

  @override
  String get remove_from_continue => 'Убрать из «Продолжить»';

  @override
  String get removed_from_continue => 'Убрано из «Продолжить»';

  @override
  String get title_page => 'Страница тайтла';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрать тайтлов: $count',
      one: 'Убрать тайтлов: $count',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Искать во всех источниках: $kind';
  }

  @override
  String get search_extensions => 'Поиск расширений';

  @override
  String get reset_filters => 'Сбросить фильтры';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count страниц',
      few: 'Осталось $count страницы',
      one: 'Осталась $count страница',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Двуязычный';

  @override
  String get speech_rules_none => 'Правил пока нет';

  @override
  String get not_on_this_device => 'Нет на этом устройстве';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'Папка «$folder» здесь не настроена. Добавьте папку, в которой она находится, и книга откроется.';
  }

  @override
  String get cannot_open_title => 'Не удаётся открыть';

  @override
  String get book_cannot_open_title => 'Не удаётся открыть эту книгу';

  @override
  String get book_tab_look => 'Вид';

  @override
  String get book_tab_words => 'Слова';

  @override
  String get book_by_day => 'Днём';

  @override
  String get book_at_night => 'Ночью';

  @override
  String get book_all_books => 'Все книги';

  @override
  String get book_this_book => 'Эта книга';

  @override
  String get book_own_look => 'У этой книги свой вид';

  @override
  String get book_use_all_books => 'Взять вид всех книг';

  @override
  String get book_font_add => 'Добавить шрифт';

  @override
  String get book_font_not_one => 'Этот файл не является шрифтом';

  @override
  String get book_font_remove_msg =>
      'Удалить этот шрифт из приложения? Исходный файл останется.';

  @override
  String get book_is_finished => 'Прочитано';

  @override
  String get books_finished => 'Прочитанные книги';

  @override
  String get book_mark_finished => 'Отметить прочитанной';

  @override
  String get book_mark_not_finished => 'Отметить непрочитанной';

  @override
  String get book_marked_finished => 'Отмечена прочитанной';

  @override
  String get book_marked_not_finished => 'Отмечена непрочитанной';

  @override
  String get book_search_again => 'Искать снова';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count глав не скачано',
      few: '$count главы не скачаны',
      one: '$count глава не скачана',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count главы не загрузились',
      many: '$count глав не загрузились',
      few: '$count главы не загрузились',
      one: '$count глава не загрузилась',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Книги тоже';

  @override
  String get books_wifi_only => 'Книги только по Wi-Fi';

  @override
  String get books_too_summary => 'Файлы ваших локальных книг (EPUB и текст)';

  @override
  String books_in_storage(int count, String size) {
    return 'Файлов: $count · $size; другие устройства скачивают файл при открытии';
  }

  @override
  String get books_title => 'Книги в вашем хранилище';

  @override
  String get books_none => 'В хранилище нет книг';

  @override
  String books_fetch_all(int count) {
    return 'Скачать все ($count)';
  }

  @override
  String get books_fetch => 'Скачать';

  @override
  String books_fetching(int done, int total) {
    return 'Скачивание $done из $total';
  }

  @override
  String get books_remove => 'Удалить из хранилища';

  @override
  String get books_remove_message =>
      'Файл будет удалён из хранилища. Файлы на устройствах останутся.';

  @override
  String get books_keep_title => 'Есть и в хранилище';

  @override
  String books_keep_message(String name) {
    return '«$name» остаётся в хранилище. Удалить и оттуда?';
  }

  @override
  String get books_keep => 'Оставить там';

  @override
  String get books_not_in_library => 'Нет в вашей библиотеке';

  @override
  String get book_in_storage_badge => 'В хранилище';

  @override
  String get book_in_storage =>
      'Нет на этом устройстве. При открытии будет скачано из хранилища.';

  @override
  String get drive_summary => 'Войти через Google';

  @override
  String get drive_sign_in_again => 'Войти снова';

  @override
  String get drive_signed_out =>
      'Google больше не принимает этот вход. Войдите снова.';

  @override
  String get drive_busy => 'Google просит не спешить. Попробуйте чуть позже.';

  @override
  String get drive_not_signed_in => 'Вход не завершён';

  @override
  String get drive_waiting => 'Завершите вход в браузере и вернитесь.';

  @override
  String get drive_done_page => 'Вход выполнен. Эту страницу можно закрыть.';

  @override
  String place_on_device(String place, String device) {
    return '$place на устройстве $device';
  }

  @override
  String place_on_other(String place) {
    return '$place на другом вашем устройстве';
  }

  @override
  String get place_go => 'Перейти';

  @override
  String place_back(String place) {
    return 'Назад к: $place';
  }

  @override
  String books_count(int count, String size) {
    return 'Файлов: $count · $size';
  }

  @override
  String get book_dictionary_ja => 'Словарь японского';

  @override
  String get dictionary_other_languages => 'Другие';

  @override
  String dictionary_own_about(String size) {
    return 'Ваш · без сети · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Ваш · частотность слов · $size';
  }

  @override
  String get dictionary_add => 'Добавить словарь';

  @override
  String get dictionary_add_about => 'Файл Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Добавление… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return 'Добавлено: $name';
  }

  @override
  String dictionary_removed(String name) {
    return 'Удалено: $name';
  }

  @override
  String get dictionary_not_zip => 'Это не файл .zip.';

  @override
  String get dictionary_no_index => 'Это не словарь Yomitan: нет index.json.';

  @override
  String get dictionary_format => 'Этот формат Yomitan не поддерживается.';

  @override
  String get dictionary_empty => 'В этом словаре нет ни слов, ни частот.';

  @override
  String get dictionary_broken => 'Файл повреждён.';

  @override
  String get dictionary_not_added => 'Не удалось добавить словарь.';

  @override
  String get dictionary_anki_deck => 'Колода Anki';

  @override
  String get dictionary_ranks => 'Насколько слово употребительно';

  @override
  String lookup_top_words(String count) {
    return 'Топ $count';
  }

  @override
  String get dictionary_look_up => 'Найти слово';

  @override
  String get dictionary_recent => 'Недавно искали';

  @override
  String get dictionary_recent_none => 'Здесь появятся слова, которые вы ищете';

  @override
  String get dictionary_cleared => 'Список очищен';

  @override
  String get download_limits => 'Ограничения';

  @override
  String get download_room => 'Место для загрузок';

  @override
  String get download_room_desc =>
      'Загрузка наперёд и автоматическая останавливается здесь';

  @override
  String get download_hours_only => 'Только в определённые часы';

  @override
  String get download_hours_only_desc =>
      'То, что встаёт в очередь само, ждёт этих часов; запущенное вами идёт сразу';

  @override
  String get download_hours_from => 'С';

  @override
  String get download_hours_to => 'До';

  @override
  String get waiting_for_room => 'Ждёт места';

  @override
  String waiting_until(String time) {
    return 'Ждёт до $time';
  }

  @override
  String get download_room_full => 'Загрузки достигли предела';

  @override
  String download_room_full_ask(String size) {
    return 'Они занимают $size или больше. Всё равно загрузить?';
  }

  @override
  String download_room_reached(String size, int count) {
    return 'Загрузки достигли $size. Ждут места: $count.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    return 'То, что встаёт в очередь само, начинается с $from до $to. Ждут: $count.';
  }

  @override
  String get download_room_raise => 'Поднять предел';

  @override
  String get download_now => 'Загрузить сейчас';

  @override
  String get tracker_volumes => 'Тома';

  @override
  String get bangumi_token => 'Токен доступа';

  @override
  String get bangumi_token_how =>
      'Создайте токен доступа на странице Bangumi, скопируйте и вставьте сюда. Он действует не дольше года.';

  @override
  String get bangumi_token_open => 'Открыть страницу токенов Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi не принял этот токен';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Дней до окончания токена Bangumi: $days',
      zero: 'Ваш токен Bangumi истекает сегодня',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Новый токен';

  @override
  String tracker_dropped_at(int number) {
    return 'Брошено на $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Засчитан эпизод $number';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Засчитана глава $number';
  }

  @override
  String get tracker_nothing_to_count => 'Уже засчитано до конца';

  @override
  String get danmaku_find => 'Найти данмаку';

  @override
  String get danmaku_other_sites => 'Другие сайты';

  @override
  String danmaku_comments_count(String count) {
    return 'Комментариев: $count';
  }

  @override
  String get danmaku_from_source => 'Из источника';

  @override
  String get danmaku_from_other_sites => 'Данмаку с других сайтов';

  @override
  String get danmaku_searching => 'Поиск';

  @override
  String get danmaku_not_there => 'Там нет';

  @override
  String get danmaku_choose => 'Выбрать';

  @override
  String get danmaku_use_it => 'Взять';

  @override
  String danmaku_no_answer(String site) {
    return '$site не отвечает';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Длина $theirs, это видео $ours';
  }

  @override
  String get danmaku_unsure_season => 'Не точно: возможно, другой сезон';

  @override
  String danmaku_unsure_name(String name) {
    return 'Не точно: найдено как $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show есть, но этой серии нет';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Длина этого видео $length';
  }

  @override
  String get danmaku_choose_show => 'выберите тайтл';

  @override
  String get danmaku_choose_episode => 'выберите эпизод';

  @override
  String get danmaku_choice_stays =>
      'Выбор сохраняется для этого тайтла, следующие эпизоды подбираются сами.';

  @override
  String get danmaku_search_again => 'Искать снова автоматически';

  @override
  String next_in(int seconds) {
    return 'Следующее через $seconds с';
  }
}
