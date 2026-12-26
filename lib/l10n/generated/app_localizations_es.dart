// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get library => 'Biblioteca';

  @override
  String get updates => 'Actualizaciones';

  @override
  String get history => 'Historial';

  @override
  String get browse => 'Explorar';

  @override
  String get more => 'Más';

  @override
  String get show_more => 'Mostrar más';

  @override
  String get show_less => 'Mostrar menos';

  @override
  String get open_random_entry => 'Abrir un título al azar';

  @override
  String get import => 'Importar';

  @override
  String get open_video_files => 'Abrir archivos de vídeo';

  @override
  String get filter => 'Filtrar';

  @override
  String get ignore_filters => 'Ignorar filtros';

  @override
  String get downloaded => 'Descargado';

  @override
  String get unread => 'Sin leer';

  @override
  String get unwatched => 'No visto';

  @override
  String get started => 'Comenzado';

  @override
  String get bookmarked => 'Marcado';

  @override
  String get sort => 'Ordenar';

  @override
  String get alphabetically => 'Alfabéticamente';

  @override
  String get last_read => 'Última lectura';

  @override
  String get last_watched => 'Visto por última vez';

  @override
  String get last_update_check => 'Última verificación de actualización';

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
          'Vas a eliminar los $count $entryTypePlural de este título en la biblioteca.',
      one:
          'Vas a eliminar el único $entryType de este título en la biblioteca.',
    );
    return '$_temp0\nEl título también se quitará de tu biblioteca.\n\nNota: los archivos no se eliminarán.';
  }

  @override
  String get chapter => 'capítulo';

  @override
  String get episode => 'episodio';

  @override
  String get unread_count => 'Cuenta de no leídos';

  @override
  String get unwatched_count => 'Número de no vistos';

  @override
  String get latest_chapter => 'Último capítulo';

  @override
  String get latest_episode => 'Último episodio';

  @override
  String get date_added => 'Fecha añadida';

  @override
  String get display => 'Mostrar';

  @override
  String get display_mode => 'Modo de visualización';

  @override
  String get compact_grid => 'Cuadrícula compacta';

  @override
  String get compression_level => 'Nivel de compresión';

  @override
  String compression_info(Object level) {
    return 'Cuanta más compresión, menos espacio ocupa la copia de seguridad, pero más CPU consume. Predeterminado: $level';
  }

  @override
  String get comfortable_grid => 'Cuadrícula cómoda';

  @override
  String get cover_only_grid => 'Cuadrícula solo de portadas';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Insignias';

  @override
  String get downloaded_chapters => 'Capítulos descargados';

  @override
  String get downloaded_episodes => 'Episodios descargados';

  @override
  String get language => 'Idioma';

  @override
  String get tabs => 'Pestañas';

  @override
  String get show_category_tabs => 'Mostrar pestañas de categoría';

  @override
  String get show_numbers_of_items => 'Mostrar números de ítems';

  @override
  String get other => 'Otro';

  @override
  String get show_continue_reading_buttons =>
      'Mostrar botones de continuar leyendo';

  @override
  String get show_continue_watching_buttons =>
      'Mostrar botones de continuar viendo';

  @override
  String get empty_library => 'Biblioteca vacía';

  @override
  String get search => 'Buscar';

  @override
  String get no_recent_updates => 'No hay actualizaciones recientes';

  @override
  String get remove_everything => 'Eliminar todo';

  @override
  String get read_again => 'Volver a leer';

  @override
  String get watch_again => 'Volver a ver';

  @override
  String remove_history_msg(String tab) {
    return '¿Eliminar el historial de la pestaña $tab? Las demás pestañas conservan el suyo.';
  }

  @override
  String remove_updates_msg(String tab) {
    return '¿Eliminar las actualizaciones de la pestaña $tab? Las demás pestañas conservan las suyas.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Listo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get remove => 'Eliminar';

  @override
  String get last_used => 'Último usado';

  @override
  String get pinned => 'Fijado';

  @override
  String get sources => 'Fuentes';

  @override
  String get install => 'Instalar';

  @override
  String get update => 'Actualizar';

  @override
  String update_named(String name) {
    return 'Actualizar $name';
  }

  @override
  String get latest => 'Último';

  @override
  String get extensions => 'Extensiones';

  @override
  String get no_extension_repositories =>
      'Aún no hay repositorios de extensiones';

  @override
  String get add_repository => 'Añadir repositorio';

  @override
  String get no_extensions_listed => 'No hay extensiones que mostrar';

  @override
  String get manage_repositories => 'Repositorios';

  @override
  String get migrate => 'Cambiar fuente';

  @override
  String get mass_migration_title => 'Cambiar la fuente de todos';

  @override
  String get mass_migration_leave_title => '¿Dejar de cambiar fuentes?';

  @override
  String get mass_migration_leave_msg =>
      'Los títulos ya cambiados se quedan así; el resto sigue como está.';

  @override
  String get mass_migration_preview_items => 'Elegir títulos';

  @override
  String get mass_migration_destination_source => 'Nueva fuente';

  @override
  String get mass_migration_no_library_items =>
      'No hay títulos en tu biblioteca';

  @override
  String get mass_migration_no_destination_sources =>
      'No hay otras fuentes instaladas.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Elige la nueva fuente';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Buscando coincidencias en $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Título $current de $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Coincidencias hasta ahora: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Sin coincidencia: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Revisar coincidencias de $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Coincidencias encontradas: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Sin coincidencias: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Seleccionados para cambiar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisión';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Cambiar la fuente de $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Cambiando a $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'No hay títulos seleccionados.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Cambiando el título $current de $total';
  }

  @override
  String get mass_migration_complete => 'Fuentes cambiadas';

  @override
  String get mass_migration_complete_success_message =>
      'Todos los títulos seleccionados tienen su nueva fuente.';

  @override
  String get mass_migration_complete_partial_message =>
      'Listo, pero algunos títulos aún necesitan revisión.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Procesado';

  @override
  String get mass_migration_matched => 'Coincidente';

  @override
  String get mass_migration_migrated => 'Cambiados';

  @override
  String get mass_migration_skipped => 'Omitido';

  @override
  String get mass_migration_failed => 'Fallido';

  @override
  String get mass_migration_failed_items => 'Títulos con errores';

  @override
  String get mass_migration_exit => 'Listo';

  @override
  String get mass_migration_no_destination_match =>
      'No se encontró coincidencia en el destino';

  @override
  String get mass_migration_no_destination_chapters =>
      'La nueva fuente no tiene capítulos, así que no se puede cambiar la fuente de este título.';

  @override
  String get mass_migration_no_destination_episodes =>
      'La nueva fuente no tiene episodios, así que no se puede cambiar la fuente de este título.';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Omitir';

  @override
  String get mass_migration_loading => 'Cargando...';

  @override
  String get loading => 'Cargando';

  @override
  String get mass_migration_choose_another_result => 'Elegir otro resultado';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Y $count más...';
  }

  @override
  String get mass_migration_unknown_title => 'Título desconocido';

  @override
  String get mass_migration_unknown_match => 'Coincidencia desconocida';

  @override
  String get mass_migration_unknown_source => 'Fuente desconocida';

  @override
  String get migrate_confirm => '¿Cambiar la fuente?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, el más reciente: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Tienes $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Tienes $count; último leído: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Al cambiar la fuente se borran las descargas de los títulos anteriores.',
      one: 'Al cambiar la fuente se borran las descargas del título anterior.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Se perderán los marcadores, resaltados y notas de $chapters que no aparecen allí.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episodios $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Capítulos $first–$last';
  }

  @override
  String get clean_database => 'Limpiar base de datos';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entradas eliminadas',
      one: '1 entrada eliminada',
    );
    return '¡Base de datos limpiada! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Quita los títulos que no están en la biblioteca, con su historial. Los archivos locales se conservan.';

  @override
  String get incognito_mode => 'Modo incógnito';

  @override
  String get incognito_mode_description => 'Pausa el historial de lectura';

  @override
  String mode_turned_off(String mode) {
    return 'Desactivado: $mode';
  }

  @override
  String get downloaded_only => 'Solo descargados';

  @override
  String get downloaded_only_description =>
      'Mostrar solo los títulos descargados de la biblioteca';

  @override
  String get download_queue => 'Cola de descarga';

  @override
  String get categories => 'Categorías';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get stats_days => 'Días';

  @override
  String get stats_week => 'Semana';

  @override
  String get stats_month => 'Mes';

  @override
  String get stats_year => 'Año';

  @override
  String get stats_this_week => 'Esta semana';

  @override
  String get stats_week_figure => 'esta semana';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Este mes';

  @override
  String get stats_this_year => 'Este año';

  @override
  String get stats_in_a_row => 'seguidos';

  @override
  String get stats_words_saved => 'palabras guardadas';

  @override
  String get stats_minutes_a_day => 'Minutos al día';

  @override
  String get stats_hours_a_month => 'Horas al mes';

  @override
  String stats_counted_since(String date) {
    return 'Contado desde el $date. No se sabe nada de antes.';
  }

  @override
  String get stats_nothing => 'Nada leído ni visto';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString caracteres',
      one: '$countString carácter',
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
      other: '$countString palabras',
      one: '$countString palabra',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiolibro';

  @override
  String get settings => 'Ajustes';

  @override
  String get about => 'Acerca de';

  @override
  String get open_source_licenses => 'Licencias de código abierto';

  @override
  String get open_source_licenses_subtitle =>
      'Los paquetes con los que se ha creado Tabiyomi y sus licencias';

  @override
  String get open_source_licenses_empty =>
      'No hay información de licencias disponible.';

  @override
  String get help => 'Ayuda';

  @override
  String get no_downloads => 'Sin descargas';

  @override
  String get edit_categories => 'Editar categorías';

  @override
  String get add => 'Añadir';

  @override
  String get add_category => 'Añadir categoría';

  @override
  String get update_these_titles => 'Actualizar estos títulos';

  @override
  String get show_in_the_library => 'Mostrar en la biblioteca';

  @override
  String get all_categories => 'Todas las categorías';

  @override
  String get all_categories_hint => 'Ordenar, añadir, eliminar';

  @override
  String category_hidden(String name) {
    return '“$name” oculta';
  }

  @override
  String get name => 'Nombre';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      '¡Ya existe una categoría con este nombre!';

  @override
  String get delete_category => 'Eliminar categoría';

  @override
  String delete_category_msg(Object name) {
    return '¿Deseas eliminar la categoría $name?';
  }

  @override
  String get rename_category => 'Renombrar categoría';

  @override
  String get general => 'General';

  @override
  String get app_language => 'Idioma de la app';

  @override
  String get default_subtitle_language => 'Idioma predeterminado de subtítulos';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modo oscuro';

  @override
  String get follow_system_theme => 'Según el dispositivo';

  @override
  String get on => 'Activado';

  @override
  String get off => 'Desactivado';

  @override
  String get pure_black_dark_mode => 'Negro puro';

  @override
  String get tint_surfaces_with_palette => 'Teñir fondos';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colorea también fondos, tarjetas y barras, no solo los botones';

  @override
  String get timestamp => 'Fechas';

  @override
  String get relative_timestamp => 'Fechas relativas';

  @override
  String get relative_timestamp_short => 'Corto (Hoy, Ayer)';

  @override
  String get relative_timestamp_long => 'Largo (hace 3 días)';

  @override
  String get date_format => 'Formato de fecha';

  @override
  String get reader => 'Lector';

  @override
  String get refresh => 'Actualizar';

  @override
  String get reader_subtitle => 'Pantalla, páginas, controles, capítulos';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'De izquierda a derecha';

  @override
  String get reading_mode_right_to_left => 'De derecha a izquierda';

  @override
  String get reading_mode_vertical_continuous => 'Vertical continuo';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Velocidad de animación de doble toque';

  @override
  String get double_tap => 'Doble toque';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Viñeta a viñeta';

  @override
  String get sharpen_pages => 'Enfocar páginas borrosas';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Rápido';

  @override
  String get no_animation => 'Sin animación';

  @override
  String get animate_page_transitions => 'Animar transiciones de página';

  @override
  String get crop_borders => 'Recortar bordes';

  @override
  String get downloads => 'Descargas';

  @override
  String get download_location => 'Ubicación de descarga';

  @override
  String get custom_location => 'Ubicación personalizada';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'En mi iPad',
      'other': 'En mi iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Solo con Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Guardar como archivo CBZ';

  @override
  String get delete_download_after_reading =>
      'Eliminar descarga tras leer o ver';

  @override
  String get delete_after_reading_slot => 'Qué capítulo o episodio eliminar';

  @override
  String get delete_after_reading_last => 'El que se acaba de leer o ver';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos o episodios atrás',
      one: '1 capítulo o episodio atrás',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Conservar algunos capítulos o episodios terminados permite volver a ellos sin conexión.';

  @override
  String get delete_bookmarked_after_reading => 'Eliminar también los marcados';

  @override
  String get auto_download => 'Descarga automática';

  @override
  String get download_new_chapters => 'Descargar capítulos nuevos';

  @override
  String get download_new_chapters_subtitle =>
      'Tras actualizar la biblioteca, añade a la cola los capítulos nuevos sin leer de las series que ya están en ella';

  @override
  String get download_new_chapters_included => 'Solo estas categorías';

  @override
  String get download_new_chapters_excluded => 'Excepto estas categorías';

  @override
  String get download_new_chapters_all_categories => 'Todas las categorías';

  @override
  String get download_ahead => 'Descargar por adelantado mientras lees';

  @override
  String get download_ahead_subtitle =>
      'Al leer un capítulo descargado de una serie de la biblioteca, descarga los siguientes capítulos sin leer.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Los $n capítulos siguientes',
      one: 'El siguiente capítulo',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Descargar por adelantado al ver';

  @override
  String get download_ahead_watching_subtitle =>
      'Mientras ves un episodio descargado de una serie de la biblioteca, descarga los siguientes que no hayas visto.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Los $n episodios siguientes',
      one: 'El siguiente episodio',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Descargas simultáneas';

  @override
  String get only_include_pinned_sources => 'Incluir solo fuentes fijadas';

  @override
  String get nsfw_sources => 'Fuentes NSFW (+18)';

  @override
  String get nsfw_sources_show => 'Mostrar en listas de fuentes y extensiones';

  @override
  String get nsfw_sources_info =>
      'Esto no evita que extensiones no oficiales o potencialmente mal etiquetadas muestren contenido NSFW (18+) dentro de la app';

  @override
  String get version => 'Versión';

  @override
  String get check_for_update => 'Buscar actualizaciones';

  @override
  String get release_notes => 'Notas de la versión';

  @override
  String get logs_on => 'Activar registro';

  @override
  String get share_app_logs => 'Compartir registros de la aplicación';

  @override
  String get no_app_logs => '¡No hay ningún logs.txt!';

  @override
  String get failed => '¡Fallido!';

  @override
  String n_days_ago(Object days) {
    return 'hace $days días';
  }

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get a_week_ago => 'Hace una semana';

  @override
  String get next_week => 'La próxima semana';

  @override
  String get add_to_library => 'Añadir a la biblioteca';

  @override
  String get completed => 'Completado';

  @override
  String get ongoing => 'En curso';

  @override
  String get on_hiatus => 'En pausa';

  @override
  String get canceled => 'Cancelado';

  @override
  String get publishing_finished => 'Publicación finalizada';

  @override
  String get unknown => 'Desconocido';

  @override
  String get error => 'Error';

  @override
  String error_with_message(Object error) {
    return 'Error: $error';
  }

  @override
  String get no_pages_available => 'Error: no hay páginas disponibles';

  @override
  String get set_categories => 'Establecer categorías';

  @override
  String get edit => 'Editar';

  @override
  String get in_library => 'En la biblioteca';

  @override
  String get filter_scanlator_groups => 'Filtrar grupos de scanlation';

  @override
  String get reset => 'Restablecer';

  @override
  String get source_title => 'Título de fuente';

  @override
  String get create_extension => 'Crear extensión';

  @override
  String get developer_mode => 'Modo desarrollador';

  @override
  String get developer_mode_subtitle =>
      'Mostrar herramientas de desarrollador de extensiones (crear extensión, editar código)';

  @override
  String get choose_extension_language => 'Elegir idioma de la extensión';

  @override
  String get lang => 'Idioma';

  @override
  String get base_url => 'URL base';

  @override
  String get api_url_optional => 'URL de la API (opcional)';

  @override
  String get icon_url => 'URL del icono';

  @override
  String get source_icon_url => 'URL del icono de la fuente';

  @override
  String get notes => 'Notas';

  @override
  String get extension_name_example => 'ej: miAnime';

  @override
  String get language_code_example => 'ej: es';

  @override
  String get base_url_example => 'ej: https://ejemplo.com';

  @override
  String get api_url_example => 'ej: https://api.ejemplo.com';

  @override
  String get extension_notes_example =>
      'ej: esta extensión requiere inicio de sesión';

  @override
  String get type => 'Tipo';

  @override
  String get target => 'Destino';

  @override
  String get source_type_single => 'Única';

  @override
  String get source_type_multi => 'Múltiple';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado de LNReader';

  @override
  String get source_created_successfully => 'Fuente creada con éxito';

  @override
  String get source_updated_successfully => 'Fuente actualizada';

  @override
  String get source_already_exists => 'La fuente ya existe';

  @override
  String get error_when_creating_source => 'Error al crear la fuente';

  @override
  String get error_when_updating_source => 'Error al actualizar la fuente';

  @override
  String get cookies_deleted => '¡Cookies eliminadas!';

  @override
  String get delete_all_cookies => 'Eliminar todas las cookies';

  @override
  String get chapter_number => 'Número de capítulo';

  @override
  String get episode_number => 'Número de episodio';

  @override
  String get share => 'Compartir';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count capítulos',
      one: 'Falta 1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Sin descripción';

  @override
  String get resume => 'Reanudar';

  @override
  String get read => 'Leer';

  @override
  String get watch => 'Ver';

  @override
  String get popular => 'Popular';

  @override
  String get open_in_browser => 'Abrir en navegador';

  @override
  String get clear_cookie => 'Limpiar cookie';

  @override
  String get show_page_number => 'Mostrar número de página';

  @override
  String get from_library => 'Desde la biblioteca';

  @override
  String get downloaded_chapter => 'Capítulo descargado';

  @override
  String get all_pages => 'Todas las páginas';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Buscar en todas las fuentes';

  @override
  String get color_blend_level => 'Intensidad del tinte';

  @override
  String get accent_from_covers => 'Colores de las portadas';

  @override
  String get accent_from_covers_subtitle =>
      'Los botones y enlaces de un título toman el color de su portada';

  @override
  String get own_color => 'Color propio';

  @override
  String get own_color_hue => 'Tono';

  @override
  String get own_color_lightness => 'Luminosidad';

  @override
  String get own_color_hex => 'Código hexadecimal';

  @override
  String get own_color_hex_help => 'Seis caracteres, 0-9 y A-F.';

  @override
  String get own_color_use => 'Usar color';

  @override
  String get app_icon => 'Icono';

  @override
  String get app_icon_failed => 'No se ha podido cambiar el icono';

  @override
  String get color_persimmon => 'Caqui';

  @override
  String get color_pine => 'Pino';

  @override
  String current(Object char) {
    return 'Actual $char';
  }

  @override
  String finished(Object char) {
    return 'Terminado $char';
  }

  @override
  String next(Object char) {
    return 'Siguiente $char';
  }

  @override
  String previous(Object char) {
    return 'Anterior $char';
  }

  @override
  String get no_result => 'Sin resultados';

  @override
  String settings_search_none(String query) {
    return 'No hay ningún ajuste para «$query»';
  }

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Eliminar';

  @override
  String get start_downloading => 'Comenzar a descargar ahora';

  @override
  String get retry => 'Reintentar';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'No se ha podido descargar $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Descargados: $done; con error: $failed';
  }

  @override
  String get waiting_for_wifi => 'Esperando Wi-Fi';

  @override
  String get waiting_for_network => 'Esperando conexión';

  @override
  String get downloads_wait_for_network =>
      'Sin conexión. Las descargas continuarán cuando vuelva.';

  @override
  String get download_no_video =>
      'La fuente no ha devuelto ningún vídeo descargable';

  @override
  String get download_source_timeout => 'La fuente no ha respondido a tiempo';

  @override
  String get cancel_all_downloads => 'Cancelar todas las descargas';

  @override
  String get cancel_all_downloads_msg =>
      '¿Cancelar todas las descargas de la cola? Lo descargado hasta ahora se elimina.';

  @override
  String get clear_failed_downloads => 'Quitar fallidas';

  @override
  String get clear_failed_downloads_msg =>
      '¿Quitar de la cola las descargas fallidas?';

  @override
  String update_check_failed(String reason) {
    return 'No se han podido buscar actualizaciones: $reason';
  }

  @override
  String get retry_failed => 'Reintentar fallidas';

  @override
  String get backup_created => 'Copia de seguridad creada';

  @override
  String backup_failed(String reason) {
    return 'Error en la copia de seguridad: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Este archivo no es una copia de seguridad que la app pueda restaurar.';

  @override
  String restore_failed(String reason) {
    return 'No se ha podido restaurar: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Copia restaurada, pero aún sin sincronizar: $reason\nLa próxima sincronización la envía.';
  }

  @override
  String get add_chapters => 'Añadir capítulos';

  @override
  String get delete_chapters => '¿Eliminar de la biblioteca?';

  @override
  String get local_chapters_files_stay =>
      'Los archivos no se eliminan, así que al volver a explorar las carpetas pueden reaparecer.';

  @override
  String get default0 => 'Predeterminado';

  @override
  String get total_chapters => 'Capítulos totales';

  @override
  String get total_episodes => 'Total de episodios';

  @override
  String get import_files => 'Archivos';

  @override
  String get split_epub_chapters => 'Dividir en capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como una entrada separada';

  @override
  String get dont_split_epub_chapters => 'No dividir';

  @override
  String get nothing_read_recently => 'Nada leído recientemente';

  @override
  String get nothing_watched_recently => 'No has visto nada últimamente';

  @override
  String get status => 'Estado';

  @override
  String get not_started => 'No iniciado';

  @override
  String get score => 'Puntuación';

  @override
  String get start_date => 'Fecha de inicio';

  @override
  String get finish_date => 'Fecha de finalización';

  @override
  String get reading => 'Leyendo';

  @override
  String get on_hold => 'En espera';

  @override
  String get dropped => 'Abandonado';

  @override
  String get plan_to_read => 'Planear leer';

  @override
  String get re_reading => 'Releyendo';

  @override
  String get chapters => 'Capítulos';

  @override
  String get add_tracker => 'Añadir seguimiento';

  @override
  String get one_tracker => '1 seguimiento';

  @override
  String n_tracker(Object n) {
    return '$n seguimientos';
  }

  @override
  String get tracking => 'Seguimiento';

  @override
  String get syncing => 'Sincronizar';

  @override
  String get sync_starting => 'Empezando la sincronización...';

  @override
  String get sync_finished => 'Sincronización finalizada';

  @override
  String get sync_pair_anew => 'Volver a emparejar';

  @override
  String get sync_unpaired => 'Ya no está emparejado';

  @override
  String get sync_away_help => 'Mantén ambos en la misma red o en Tailscale.';

  @override
  String get sync_away => 'No se puede acceder al anfitrión';

  @override
  String get sync_with_this_device => 'Con el anfitrión de este dispositivo';

  @override
  String sync_with_host(String server) {
    return 'Con el anfitrión en $server';
  }

  @override
  String get sync_never => 'Aún sin sincronizar';

  @override
  String sync_last(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Sincronizado a las $time';
  }

  @override
  String get sync_failed => 'Error de sincronización';

  @override
  String get sync_restore_in_progress =>
      'Sincronización omitida: restauración en curso';

  @override
  String sync_progress_percent(Object percent) {
    return 'Sincronizando… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Sincronizando…';

  @override
  String get sync_button_sync => 'Sincronizar ahora';

  @override
  String get sync_button_upload => 'Solo subir';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'El anfitrión toma la biblioteca de este $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Los datos de este dispositivo sobrescribirán los del anfitrión en todo lo que él también tenga. No se borra nada en el anfitrión.';

  @override
  String get sync_button_download => 'Solo descargar';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recibe todo del anfitrión';
  }

  @override
  String get sync_button_download_info =>
      'Trae todo desde el anfitrión. No se borra nada en este dispositivo.';

  @override
  String get sync_status_unauthorized => 'Vuelve a emparejar con el anfitrión.';

  @override
  String get sync_on => 'Sincronizar solo';

  @override
  String get sync_auto => 'También con la app abierta';

  @override
  String get sync_once => 'Una vez, en una dirección';

  @override
  String get sync_devices => 'Dispositivos';

  @override
  String get sync_when_info => 'Al abrir la app, al salir y al volver';

  @override
  String get sync_auto_off => 'Desactivado';

  @override
  String get sync_auto_5_minutes => 'Cada 5 minutos';

  @override
  String get sync_auto_10_minutes => 'Cada 10 minutos';

  @override
  String get sync_auto_30_minutes => 'Cada 30 minutos';

  @override
  String get sync_auto_1_hour => 'Cada 1 hora';

  @override
  String get sync_auto_3_hours => 'Cada 3 horas';

  @override
  String get sync_auto_6_hours => 'Cada 6 horas';

  @override
  String get sync_auto_12_hours => 'Cada 12 horas';

  @override
  String get description => 'Descripción';

  @override
  String get reorder_navigation => 'Personalizar navegación';

  @override
  String get reorder_navigation_description =>
      'Reordena y ajusta cada navegación según tus necesidades';

  @override
  String get nav_always_shown => 'Siempre visible';

  @override
  String get nav_not_shown => 'No está en la barra';

  @override
  String nav_shown_as(String name) {
    return 'En la barra como $name';
  }

  @override
  String get nav_order_help =>
      'Arrastra para cambiar el orden. Biblioteca y Actividad toman el nombre de una parte cuando es la única activada.';

  @override
  String get tab_bar => 'Barra de pestañas';

  @override
  String get tab_bar_glass => 'Cristal';

  @override
  String get tab_bar_plain => 'Sencilla';

  @override
  String get tab_bar_small => 'Pequeña';

  @override
  String get show_updates_badge => 'Mostrar insignia de capítulos nuevos';

  @override
  String get show_updates_badge_description =>
      'Cuenta los capítulos encontrados desde la última vez que abriste Actualizaciones';

  @override
  String get full_screen_player => 'Usar pantalla completa';

  @override
  String episode_progress(Object n) {
    return 'en $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count episodios',
      one: 'Falta 1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Fuentes de manga';

  @override
  String get anime_sources => 'Fuentes de anime';

  @override
  String get novel_sources => 'Fuentes de novelas';

  @override
  String get anime_extensions => 'Extensiones de anime';

  @override
  String get manga_extensions => 'Extensiones de manga';

  @override
  String get novel_extensions => 'Extensiones de novelas';

  @override
  String get extension_settings => 'Ajustes de la extensión';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novela';

  @override
  String get library_no_category_exist => 'Aún no tienes ninguna categoría';

  @override
  String get watching => 'Viendo';

  @override
  String get plan_to_watch => 'Planear ver';

  @override
  String get re_watching => 'Reviendo';

  @override
  String get episodes => 'Episodios';

  @override
  String get download => 'Descargar';

  @override
  String get upload => 'Subir';

  @override
  String get new_update_available => 'Nueva actualización disponible';

  @override
  String get searching_for_updates => 'Buscando actualizaciones...';

  @override
  String get no_new_updates_available =>
      'No hay nuevas actualizaciones disponibles';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String uninstall_extension(Object ext) {
    return '¿Desinstalar extensión $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Toca dos veces para buscar todo en $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Mostrar sugerencia de búsqueda por doble toque';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Muestra un cuadro de información en la pestaña Biblioteca explicando que tocar dos veces abre la búsqueda global';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" ya está en tu biblioteca a través de $source.';
  }

  @override
  String get add_anyway => 'Añadir de todos modos';

  @override
  String get extension_detail => 'Detalles de la extensión';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar a pantalla';

  @override
  String get scale_type_stretch => 'Llenar';

  @override
  String get scale_type_fit_width => 'Ajustar al ancho';

  @override
  String get scale_type_fit_height => 'Ajustar al alto';

  @override
  String get scale_type_original_size => 'Tamaño original';

  @override
  String get page_preload_amount => 'Páginas precargadas';

  @override
  String get page_preload_amount_subtitle =>
      'La cantidad de páginas a precargar al leer. Valores más altos resultarán en una experiencia de lectura más fluida, a costa de un mayor uso de caché y red.';

  @override
  String get image_loading_error => 'Esta imagen no pudo cargarse';

  @override
  String get page_error_no_connection => 'Sin conexión';

  @override
  String get page_error_busy => 'El servidor está ocupado';

  @override
  String get page_error_not_found => 'Página no encontrada';

  @override
  String get add_episodes => 'Añadir episodios';

  @override
  String get video_quality => 'Calidad';

  @override
  String get video_subtitle => 'Subtítulo';

  @override
  String get check_for_extension_updates =>
      'Buscar actualizaciones de extensión';

  @override
  String get auto_extensions_updates =>
      'Actualizaciones automáticas de extensión';

  @override
  String get check_for_app_updates =>
      'Buscar actualizaciones de la aplicación al iniciar';

  @override
  String get reading_mode => 'Modo de lectura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_from_page => 'De la página';

  @override
  String get background_from_page_hint =>
      'Las páginas toman el color de sus bordes; las tiras se quedan en negro';

  @override
  String get background_color => 'Color de fondo';

  @override
  String get white => 'Blanco';

  @override
  String get black => 'Negro';

  @override
  String get grey => 'Gris';

  @override
  String get automaic => 'Automático';

  @override
  String get load_more => 'Cargar más';

  @override
  String get cancel_all_for_this_series => 'Cancelar todo de este título';

  @override
  String get move_to_top => 'Mover arriba del todo';

  @override
  String get move_series_to_top => 'Mover el título arriba';

  @override
  String get move_to_bottom => 'Mover abajo del todo';

  @override
  String get move_series_to_bottom => 'Mover el título abajo';

  @override
  String get login => 'Iniciar sesión';

  @override
  String login_into(Object tracker) {
    return 'Iniciar sesión en $tracker';
  }

  @override
  String get email_adress => 'Dirección de correo electrónico';

  @override
  String get wrong_email_or_password => 'Correo o contraseña incorrectos';

  @override
  String get password => 'Contraseña';

  @override
  String log_out_from(Object tracker) {
    return '¿Cerrar sesión de $tracker?';
  }

  @override
  String get log_out => 'Cerrar sesión';

  @override
  String get update_pending => 'Actualización pendiente';

  @override
  String get update_all => 'Actualizar todo';

  @override
  String get backup_and_restore => 'Copia de seguridad y restauración';

  @override
  String get create_backup => 'Crear copia de seguridad';

  @override
  String get backup_now_without_keys => 'Todo menos claves y sesiones';

  @override
  String get backup_now_all => 'Todo, con claves y sesiones';

  @override
  String get back_up_now => 'Hacer copia ahora';

  @override
  String get restore_backup => 'Restaurar copia de seguridad';

  @override
  String get encrypt_backups => 'Cifrar copias de seguridad';

  @override
  String get encrypt_backups_info =>
      'Proteger copias de seguridad con contraseña mediante cifrado AES';

  @override
  String get no_secure_storage => 'No se encontró almacenamiento seguro';

  @override
  String get no_keyring_warning =>
      'Este sistema no dispone de un servicio de llavero (ej. gnome-keyring o kwallet en Linux), por lo que la contraseña no se puede guardar de forma segura.\n\n¿Guardarla sin cifrar en la base de datos local de la aplicación? Cualquiera con acceso a los datos de la app podrá leerla.';

  @override
  String get backup_store_unencrypted => 'Guardar sin cifrar';

  @override
  String get enter_backup_password =>
      'Introduce la contraseña de la copia de seguridad';

  @override
  String get incorrect_password_try_again =>
      'Contraseña incorrecta, inténtalo de nuevo.';

  @override
  String get set_backup_password => 'Crear contraseña de copia de seguridad';

  @override
  String get confirm_password => 'Confirmar contraseña';

  @override
  String get passwords_do_not_match => 'Las contraseñas no coinciden';

  @override
  String get password_required_to_restore =>
      'Se requiere una contraseña para restaurar esta copia de seguridad.';

  @override
  String get backup_frequency => 'Frecuencia de las copias';

  @override
  String get backup_location => 'Ubicación de las copias';

  @override
  String get backup_and_restore_warning_info =>
      'Deberías guardar copias de seguridad también en otros lugares';

  @override
  String get every_6_hours => 'Cada 6 horas';

  @override
  String get every_12_hours => 'Cada 12 horas';

  @override
  String get daily => 'Diario';

  @override
  String get every_2_days => 'Cada 2 días';

  @override
  String get weekly => 'Semanal';

  @override
  String get restore_sync_question_title => '¿Sincronizar esta restauración?';

  @override
  String get restore_sync_question_message_replace =>
      'Este dispositivo se sincroniza con tus otros dispositivos. ¿Subir ahora la biblioteca restaurada? El contenido de la copia de seguridad reemplaza lo que tienen; los títulos que no incluya se conservan allí. Si no, no se sube nada.';

  @override
  String get restore_sync_question_message_merge =>
      'Este dispositivo se sincroniza con tus otros dispositivos. ¿Sincronizar ahora los cambios de esta restauración? Se conservan los datos más recientes que tengan. Si no, se subirán en la próxima sincronización.';

  @override
  String get restore_sync_question_skip => 'Ahora no';

  @override
  String get restore_sync_question_confirm => 'Sí, sincronizar';

  @override
  String get restore_sync_disabled_question_title =>
      'La sincronización está desactivada';

  @override
  String get restore_sync_disabled_question_message =>
      'La sincronización está apagada. ¿Activarla de nuevo y subir los datos restaurados?';

  @override
  String get restore_sync_question_reenable => 'Sí, reactivar y sincronizar';

  @override
  String get restore_sync_question_keep_disabled => 'Mantener desactivada';

  @override
  String get restore_sync_uploading => 'Sincronizando los datos restaurados…';

  @override
  String get restore_sync_upload_success => 'Datos restaurados sincronizados';

  @override
  String get services => 'Servicios';

  @override
  String get tracking_warning_info =>
      'Lo que lees o ves se envía a estos sitios. Vincula un título con Seguimiento en su página.';

  @override
  String get use_page_tap_zones => 'Tocar los lados pasa página';

  @override
  String get manage_trackers => 'Gestionar servicios de seguimiento';

  @override
  String get restore => 'Restaurar';

  @override
  String get restore_here => 'Restaurar aquí';

  @override
  String get save_as => 'Guardar como';

  @override
  String get backups => 'Copias de seguridad';

  @override
  String get by_name => 'Por nombre';

  @override
  String get chapter_order => 'Orden de capítulos';

  @override
  String get sort_in_order => 'En orden';

  @override
  String get sort_by_date => 'Por fecha';

  @override
  String get sort_by_group => 'Por grupo';

  @override
  String get sort_first_to_last => 'Del primero al último';

  @override
  String get sort_last_to_first => 'Del último al primero';

  @override
  String get sort_oldest_first => 'Más antiguos primero';

  @override
  String get sort_newest_first => 'Más recientes primero';

  @override
  String get sort_a_to_z => 'De la A a la Z';

  @override
  String get sort_z_to_a => 'De la Z a la A';

  @override
  String get use_for_all_manga => 'Usar en todos los mangas';

  @override
  String get use_for_all_novels => 'Usar en todas las novelas';

  @override
  String get use_for_all_anime => 'Usar en todos los animes';

  @override
  String get default_order_changed => 'Orden predeterminado cambiado';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Desplazamiento automático';

  @override
  String get auto_scroll_continuous_only => 'Solo al leer en modo continuo';

  @override
  String get video_audio => 'Audio';

  @override
  String get player => 'Reproductor';

  @override
  String get markEpisodeAsSeenSetting =>
      'En qué punto marcar el episodio como visto';

  @override
  String get mark_duplicate_chapters_read =>
      'Marcar números de capítulos duplicados como leídos';

  @override
  String get skip_read_chapters => 'Omitir capítulos leídos';

  @override
  String get skip_read_chapters_subtitle =>
      'Los botones de capítulo siguiente y anterior saltan los que ya has leído.';

  @override
  String get skip_filtered_chapters => 'Omitir capítulos filtrados';

  @override
  String get skip_duplicate_chapters => 'Omitir capítulos duplicados';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Lee una copia de cada número de capítulo, de la misma scanlator cuando la haya.';

  @override
  String get default_playback_speed_length => 'Velocidad predeterminada';

  @override
  String get updateProgressAfterReading =>
      'Actualizar el progreso después de leer';

  @override
  String get no_sources_installed => '¡No hay fuentes instaladas!';

  @override
  String get show_extensions => 'Mostrar extensiones';

  @override
  String get skip_back_forward_by => 'Retroceder y avanzar';

  @override
  String get skip_back_forward_by_info =>
      'En el reproductor, la pantalla de bloqueo y la lectura en voz alta';

  @override
  String get enable_auto_skip => 'Saltar automáticamente';

  @override
  String get aniskip_button_timeout => 'El botón Saltar se queda';

  @override
  String get skip_opening => 'Saltar opening';

  @override
  String get skip_ending => 'Saltar ending';

  @override
  String get skip_recap => 'Saltar resumen';

  @override
  String get openings_endings => 'Openings y endings';

  @override
  String get enable_auto_skip_info =>
      'Si está desactivado, aparece un botón Saltar';

  @override
  String get aniskip_about =>
      'Tiempos marcados por espectadores, para muchos animes';

  @override
  String get aniskip_searching => 'Buscando este episodio…';

  @override
  String get aniskip_no_times => 'No hay tiempos para este episodio';

  @override
  String get aniskip_no_show => 'Serie no encontrada';

  @override
  String get aniskip_failed => 'No se ha podido conectar con AniSkip';

  @override
  String get aniskip_show => 'Serie';

  @override
  String get own_skip_times => 'Tiempos propios de la serie';

  @override
  String get own_skip_times_info => 'Se usan cuando AniSkip no tiene tiempos.';

  @override
  String get skip_button_jumps => 'El botón Saltar avanza';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Resumen';

  @override
  String get skip_starts_at => 'Empieza en';

  @override
  String get skip_ending_too_long =>
      'No se salta: el ending debe durar menos de la mitad del episodio';

  @override
  String get skip_ending_too_long_file =>
      'No se salta: el ending debe durar menos de la mitad del archivo';

  @override
  String get opening_skipped => 'Opening saltado';

  @override
  String get ending_skipped => 'Ending saltado';

  @override
  String get recap_skipped => 'Resumen saltado';

  @override
  String get fullscreen => 'Pantalla completa';

  @override
  String get fullscreen_wayland_info =>
      'En Wayland, no se aplica al abrir: poner la ventana en pantalla completa puede congelar la app (un error de Flutter)';

  @override
  String get update_library => 'Actualizar biblioteca';

  @override
  String get update_category => 'Actualizar categoría';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed con error',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'La biblioteca ya se está actualizando';

  @override
  String get next_chapter => 'Próximo capítulo';

  @override
  String get next_5_chapters => 'Próximos 5 capítulos';

  @override
  String get next_10_chapters => 'Próximos 10 capítulos';

  @override
  String get next_25_chapters => 'Próximos 25 capítulos';

  @override
  String get all_chapters => 'Todos los capítulos';

  @override
  String get next_episode => 'Siguiente episodio';

  @override
  String get next_5_episodes => 'Siguientes 5 episodios';

  @override
  String get next_10_episodes => 'Siguientes 10 episodios';

  @override
  String get next_25_episodes => 'Siguientes 25 episodios';

  @override
  String get all_episodes => 'Todos los episodios';

  @override
  String get cover_saved => 'Portada guardada';

  @override
  String get cover_save_failed => 'No se ha podido guardar la portada';

  @override
  String get cover_share_failed => 'No se ha podido compartir la portada';

  @override
  String get set_as_cover => 'Establecer como portada';

  @override
  String get use_this_as_cover_art => '¿Usar esto como portada?';

  @override
  String get save => 'Guardar';

  @override
  String get picture_saved => 'Imagen guardada';

  @override
  String get picture_saved_to_photos => 'Imagen guardada en Fotos';

  @override
  String get cover_updated => 'Portada actualizada';

  @override
  String get cover_removed => 'Portada eliminada';

  @override
  String cover_too_large(String size) {
    return 'La imagen de portada supera los 5 MB ($size MB), así que se ha omitido.';
  }

  @override
  String get all => 'Todo';

  @override
  String tv_category_hidden(Object name) {
    return '«$name» oculta · mantén pulsado OK en «Todo» para mostrarla';
  }

  @override
  String get tv_no_hidden_categories => 'No hay categorías ocultas';

  @override
  String get include_subtitles => 'Incluir subtítulos';

  @override
  String get blend_mode_default => 'Por defecto';

  @override
  String get blend_mode_multiply => 'Multiplicar';

  @override
  String get blend_mode_screen => 'Pantalla';

  @override
  String get blend_mode_overlay => 'Superponer';

  @override
  String get blend_mode_colorDodge => 'Sobreexponer color';

  @override
  String get blend_mode_lighten => 'Aclarar';

  @override
  String get blend_mode_colorBurn => 'Quemadura de color';

  @override
  String get blend_mode_darken => 'Oscurecer';

  @override
  String get blend_mode_difference => 'Diferencia';

  @override
  String get blend_mode_saturation => 'Saturación';

  @override
  String get blend_mode_softLight => 'Luz suave';

  @override
  String get blend_mode_plus => 'Más';

  @override
  String get blend_mode_exclusion => 'Exclusión';

  @override
  String get custom_color_filter => 'Filtro de color personalizado';

  @override
  String get color_filter_blend_mode => 'Modo de mezcla de filtro de color';

  @override
  String get enable_all => 'Activar todo';

  @override
  String get disable_all => 'Desactivar todo';

  @override
  String get font => 'Fuente';

  @override
  String font_download_failed(String name) {
    return 'No se ha podido descargar la fuente $name';
  }

  @override
  String get color => 'Color';

  @override
  String get font_size => 'Tamaño de fuente';

  @override
  String get text => 'Texto';

  @override
  String get border => 'Borde';

  @override
  String get background => 'Fondo';

  @override
  String get no_subtite_warning_message =>
      'No tiene efecto porque no hay pistas de subtítulos en este vídeo';

  @override
  String get grid_size => 'Tamaño de la cuadrícula';

  @override
  String n_per_row(Object n) {
    return '$n por fila';
  }

  @override
  String get horizontal_continious => 'Horizontal continuo';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Activar subtítulos';

  @override
  String get subtitles_on_by_default_info =>
      'Si está desactivado, los episodios empiezan sin subtítulos hasta que elijas una pista';

  @override
  String get use_libass => 'Subtítulos con estilo (ASS)';

  @override
  String get use_libass_info =>
      'Muestra los subtítulos con sus fuentes, colores y posiciones. Si está desactivado, todos son texto simple con tu estilo.';

  @override
  String get override_ass_subtitles => 'Usar mi estilo de subtítulos';

  @override
  String get override_ass_subtitles_info =>
      'Aplica tu tamaño y colores a todos los subtítulos, incluidos los ASS. Si está desactivado, usan su estilo predeterminado';

  @override
  String get torrent_stream => 'Transmisión de torrent';

  @override
  String get add_torrent => 'Añadir torrent';

  @override
  String get enter_torrent_hint_text =>
      'Enlace magnet o URL de archivo torrent';

  @override
  String get torrent_url => 'URL del torrent';

  @override
  String get or => 'O';

  @override
  String get advanced => 'Avanzado';

  @override
  String n_hour_ago(Object hour) {
    return 'hace $hour hora';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'hace $hours horas';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'hace $minute minuto';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'hace $minutes minutos';
  }

  @override
  String n_day_ago(Object day) {
    return 'hace $day día';
  }

  @override
  String get now => 'ahora';

  @override
  String get storage => 'Almacenamiento';

  @override
  String get cache_cleared => 'Caché borrada';

  @override
  String get clear_cache => 'Borrar caché';

  @override
  String get backup_source_accounts_info =>
      'Las cuentas escritas en los ajustes de una fuente solo se guardan si la copia de seguridad tiene contraseña';

  @override
  String get backup_keys_and_sign_ins => 'Claves y sesiones';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Servicios de seguimiento, cookies y claves de traductor, IA y voz';

  @override
  String get backup_keys_locked_note =>
      'El archivo está protegido con contraseña. Nadie puede abrirlo sin ella.';

  @override
  String get backup_lock_title => 'Proteger esta copia';

  @override
  String get backup_lock_info =>
      'Nadie puede abrir el archivo sin esta contraseña, ni siquiera para recuperar tu biblioteca. Guárdala en un lugar seguro.';

  @override
  String get backup_use_saved_password => 'Usar mi contraseña de copias';

  @override
  String get backup_creating => 'Creando la copia de seguridad…';

  @override
  String get backup_opening => 'Abriendo la copia de seguridad…';

  @override
  String get backup_locked_keys_info =>
      'Esta copia contiene claves y sesiones. Introduce la contraseña con la que se protegió.';

  @override
  String get backup_damaged =>
      'Este archivo de copia de seguridad está dañado o incompleto.';

  @override
  String get backup_holds => 'Esta copia contiene:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count claves',
      one: '1 clave',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookies de $count sitios',
      one: 'Cookies de 1 sitio',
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
      other: 'las cookies de $count sitios',
      one: 'las cookies de 1 sitio',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Este dispositivo tiene datos distintos para: $names.';
  }

  @override
  String get backup_keep_device => 'Conservar las de aquí';

  @override
  String get backup_use_file => 'Usar las de la copia';

  @override
  String get backup_came_along => 'Restaurado:';

  @override
  String get backup_nothing_came =>
      'No se ha cambiado ninguna sesión ni clave.';

  @override
  String get backup_by_hand =>
      'Queda por hacer a mano: volver a vincular la sincronización si la usas; volver a descargar o importar tus capítulos, episodios y libros; y configurar el lector de libros, cuyos ajustes guarda cada dispositivo.';

  @override
  String get backup_keys_not_saved =>
      'No se han podido guardar algunas claves o sesiones en este dispositivo. Vuelve a introducirlas en Ajustes.';

  @override
  String get backup_password_missing =>
      'falta la contraseña en este dispositivo. Vuelve a crearla en «Copias y sincronización».';

  @override
  String get create => 'Crear';

  @override
  String get downloads_are_limited_to_wifi =>
      'Las descargas están limitadas solo a Wi-Fi';

  @override
  String get android_proxy_server =>
      'Servidor proxy de Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obtener servidor de sincronización aquí';

  @override
  String get undefined => 'Indefinido';

  @override
  String get remove_extensions_repo => 'Eliminar URL del repositorio';

  @override
  String get url_cannot_be_empty => 'La URL no puede estar vacía';

  @override
  String get repo_url => 'Dirección del repositorio';

  @override
  String get invalid_url_format => 'Formato de URL no válido';

  @override
  String get repo_url_hint =>
      'Índice de un repositorio o dirección de su sitio';

  @override
  String get invalid_repo_source => 'Fuente no válida: quítala';

  @override
  String get clear_all_sources => 'Borrar todas las fuentes';

  @override
  String get clear_all_sources_msg =>
      'Quita todas las fuentes, incluidas las extensiones instaladas';

  @override
  String get clear_all_sources_confirm =>
      'Se borrarán todas las fuentes, incluidas las extensiones instaladas y las que hayas escrito en el editor de código. No se puede deshacer. ¿Continuar?';

  @override
  String get sources_cleared => '¡Fuentes borradas!';

  @override
  String get repo_added => '¡Repositorio de fuentes añadido!';

  @override
  String get repo_already_exists => '¡El repositorio ya existe!';

  @override
  String get add_repo => '¿Añadir repositorio?';

  @override
  String get add_repo_sources_to_add =>
      'Listas de extensiones que se añadirán:';

  @override
  String get add_repo_warning =>
      'Las extensiones de estos repositorios se ejecutan dentro de la app. Añade solo repositorios de confianza.';

  @override
  String get genre_search_library => 'Buscar género en la biblioteca';

  @override
  String get genre_search_source => 'Explorar en la fuente';

  @override
  String get source_not_added => 'La fuente no está instalada';

  @override
  String get chapter_has_no_text => 'Este capítulo no tiene texto.';

  @override
  String get load_own_subtitles => 'Cargar tus propios subtítulos...';

  @override
  String get search_subtitles => 'Buscar subtítulos en línea...';

  @override
  String get find_subtitles => 'Buscar subtítulos';

  @override
  String get subtitle_fits => 'Coincide con este vídeo';

  @override
  String get subtitle_hearing => 'para personas sordas';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Primera línea';

  @override
  String get subtitle_second_line => 'Segunda línea';

  @override
  String get subtitle_by_itself =>
      'Buscar automáticamente los subtítulos del siguiente episodio';

  @override
  String get subtitle_word_timeout => 'sin respuesta';

  @override
  String get subtitle_word_limit => 'límite';

  @override
  String get subtitle_word_refused => 'rechazado';

  @override
  String get subtitle_word_unreachable => 'sin conexión';

  @override
  String get subtitle_word_key => 'clave rechazada';

  @override
  String get subtitle_switch_off => 'Desactivar';

  @override
  String get subtitle_switch_on => 'Activar';

  @override
  String get subtitle_add_key => 'Añadir clave';

  @override
  String get subtitle_change_key => 'Cambiar clave';

  @override
  String get subtitle_keys => 'Claves de las fuentes de subtítulos';

  @override
  String get subtitle_key_added => 'Añadida';

  @override
  String get subtitle_key_missing => 'Sin añadir';

  @override
  String get subtitle_key_unchecked =>
      'Guardada, pero ahora no se pudo comprobar';

  @override
  String get subtitle_key => 'Clave';

  @override
  String get subtitle_second_delay => 'Retraso de la segunda línea';

  @override
  String get learning_line_back => 'Línea anterior';

  @override
  String get learning_line_again => 'Otra vez';

  @override
  String get learning_line_next => 'Línea siguiente';

  @override
  String get learning_hold_to_see => 'Mantén pulsado para ver la línea';

  @override
  String get learning_all_lines => 'Todas las líneas';

  @override
  String get learning_search_lines => 'Buscar en las líneas';

  @override
  String get learning_timing => 'Sincronía';

  @override
  String get learning_tap_heard => 'Toca la línea que oyes';

  @override
  String get learning_tap_heard_info =>
      'El vídeo sigue. Los subtítulos se desplazan para que esta línea salga ahora.';

  @override
  String learning_later(String seconds) {
    return 'Ahora $seconds s más tarde que en el archivo';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Ahora $seconds s antes que en el archivo';
  }

  @override
  String get learning_lines_so_far =>
      'Este subtítulo está dentro del vídeo, así que sus líneas aparecen a medida que suenan';

  @override
  String get learning_lines_pictures =>
      'Estos subtítulos son imágenes y no se pueden listar';

  @override
  String get learning_lines_none => 'No hay subtítulos activados';

  @override
  String get learning_no_words => 'No se encontraron palabras ahí';

  @override
  String get learning_read_failed => 'No se pudo leer la imagen';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositorio no es un índice de extensiones compatible.';

  @override
  String get adding_repo => 'Añadiendo el repositorio...';

  @override
  String get repo_unreachable =>
      'No se ha podido acceder al repositorio. Comprueba tu conexión.';

  @override
  String get end_of_chapter => 'Fin del capítulo';

  @override
  String get chapter_completed => 'Capítulo completado';

  @override
  String get continue_to_next_chapter =>
      'Sigue para leer el siguiente capítulo';

  @override
  String get no_next_chapter => 'No hay siguiente capítulo';

  @override
  String get nothing_to_resume => 'Aún no hay nada que reanudar';

  @override
  String get you_have_finished_reading => 'Has terminado de leer';

  @override
  String get return_to_the_list_of_chapters =>
      'Regresar a la lista de capítulos';

  @override
  String get read_next => 'Leer siguiente';

  @override
  String get watch_next => 'Ver siguiente';

  @override
  String count_left(int count) {
    return 'Quedan $count';
  }

  @override
  String percent_left(int percent) {
    return 'Queda un $percent%';
  }

  @override
  String n_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargados',
      one: '$count descargado',
    );
    return '$_temp0';
  }

  @override
  String n_unread(int count) {
    return '$count sin leer';
  }

  @override
  String n_unwatched(int count) {
    return '$count sin ver';
  }

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleración de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Cámbialo si los vídeos van a tirones, muestran fallos o se cierran';

  @override
  String get track_library_navigate => 'Mostrar en la biblioteca';

  @override
  String get track_library_add_confirm =>
      '¿Añadir este título a tu biblioteca?';

  @override
  String get tracker_not_signed_in =>
      'Sin sesión iniciada. Inicia sesión en Ajustes > Seguimiento.';

  @override
  String tracker_linked(String tracker) {
    return 'Vinculado a $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Marcar $range como leídos';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Marcar $range como vistos';
  }

  @override
  String get tracker_unlink => 'Desvincular';

  @override
  String get tracker_not_on_list => 'No está en tu lista';

  @override
  String get tracker_checking => 'Consultando tu lista…';

  @override
  String get tracker_check_failed => 'No se ha podido consultar tu lista';

  @override
  String tracker_add_as(String tracker) {
    return 'Añadir a $tracker como';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Vas por el episodio $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Vas por el capítulo $number';
  }

  @override
  String get tracker_is_this_it => '¿Es este?';

  @override
  String get tracker_link_it => 'Sí, vincular';

  @override
  String get tracker_search_another => 'Buscar otro';

  @override
  String get tracker_finished => 'Completado';

  @override
  String get format_ona => 'Serie web';

  @override
  String get format_movie => 'Película';

  @override
  String get format_tv => 'Serie de TV';

  @override
  String get format_special => 'Especial';

  @override
  String get format_music => 'Vídeo musical';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Novela ligera';

  @override
  String get tracker_airing => 'En emisión';

  @override
  String get tracker_not_out => 'Aún no estrenado';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired de $count episodios';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Abrir en $tracker';
  }

  @override
  String get tracker_stop_info => 'Tu lista en el sitio se queda como está';

  @override
  String get tracker_remove_from_list => 'Quitar de mi lista';

  @override
  String get tracker_remove_info => 'Borra allí estado, puntuación y fechas';

  @override
  String tracker_removed(String tracker) {
    return 'Quitado de tu lista de $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'No se ha podido quitar de tu lista de $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Se ha dejado de seguir en $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'La temporada $number tiene su propia entrada en $tracker';
  }

  @override
  String get tracker_link => 'Vincular';

  @override
  String tracker_link_season(int number) {
    return 'Vincular la temporada $number';
  }

  @override
  String get tracker_link_all => 'Sí, vincularlas todas';

  @override
  String get tracker_link_all_seasons => 'Vincular todas las temporadas';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Las temporadas de $tracker no coinciden con los episodios de aquí';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'No se han cargado las temporadas de $tracker';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entradas',
      one: '1 entrada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episodios',
      one: '1 episodio',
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
    return 'Tu $here es el número $number de $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Tu $here es el número $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar las $count anteriores como completadas',
      one: 'Marcar la anterior como completada',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Aquí has visto hasta el $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas más',
      one: '1 temporada más',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first a $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Empieza en el episodio $number';
  }

  @override
  String get tracker_begins_title => 'Empieza en el episodio';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas posteriores',
      one: '1 temporada posterior',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas anteriores',
      one: '1 temporada anterior',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Series y películas';

  @override
  String get track_library_switch => 'Cambiar a otro servicio de seguimiento';

  @override
  String get go_back => 'Volver';

  @override
  String get enable_discord_rpc => 'Activar Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Ocultar Discord RPC en modo Incógnito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Mostrar capítulo actual en Discord (requiere reinicio)';

  @override
  String get rpc_show_title => 'Mostrar título actual en Discord';

  @override
  String get rpc_show_cover_image =>
      'Mostrar imagen de portada actual en Discord';

  @override
  String get enable_mpv => 'Activar shaders / scripts de mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Los botones personalizados solo funcionan con esto activado. Toca para abrir Avanzado.';

  @override
  String get mpv_info => 'Soporta scripts .js en mpv/scripts/';

  @override
  String get mpv_redownload => 'Restaurar archivos de mpv';

  @override
  String get mpv_redownload_info =>
      'Sustituye los archivos de configuración antiguos por otros nuevos';

  @override
  String get mpv_download =>
      'mpv necesita sus archivos de configuración. ¿Añadirlos ahora?';

  @override
  String get mpv_reset_message =>
      'Sustituye mpv.conf, input.conf, los shaders y los scripts por los que vienen con la app. Se perderán tus cambios.';

  @override
  String get mpv_config_ready =>
      'Los archivos de configuración de mpv están listos';

  @override
  String get mpv_config_folder_failed =>
      'No se ha podido abrir la carpeta de mpv. Comprueba que la app puede usar el almacenamiento.';

  @override
  String get custom_buttons => 'Botones personalizados';

  @override
  String get custom_buttons_info =>
      'Ejecuta código Lua con botones personalizados. Añade solo código en el que confíes';

  @override
  String get custom_buttons_edit => 'Editar botones personalizados';

  @override
  String get custom_buttons_add => 'Añadir botón personalizado';

  @override
  String get custom_buttons_added => '¡Botón personalizado añadido!';

  @override
  String get custom_buttons_delete => 'Eliminar botón personalizado';

  @override
  String get custom_buttons_text => 'Texto del botón';

  @override
  String get custom_buttons_text_req => 'Texto del botón requerido';

  @override
  String get custom_buttons_js_code => 'Código Lua';

  @override
  String get custom_buttons_js_code_req => 'El código Lua es obligatorio';

  @override
  String get custom_buttons_js_code_long => 'Código Lua (al mantener pulsado)';

  @override
  String get custom_buttons_startup => 'Código Lua (al iniciar)';

  @override
  String get custom_buttons_add_warning =>
      'Este botón ejecuta el código Lua de abajo en el reproductor, que puede acceder a tus archivos y ejecutar programas. Añádelo solo si confías en el origen de este enlace.';

  @override
  String get enable_gpu_next => 'Activar gpu-next (solo Android)';

  @override
  String get enable_gpu_next_info => 'Un nuevo motor de renderizado de vídeo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Ninguno';

  @override
  String get use_yuv420p => 'Usar formato de píxeles YUV420P';

  @override
  String get use_yuv420p_info =>
      'Puede solucionar pantallas negras en algunos códecs de vídeo, también puede mejorar el rendimiento a costa de la calidad';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_languages_help =>
      'Un vídeo con varias pistas de audio empieza con el primero de estos idiomas que tenga.';

  @override
  String get enable_audio_pitch_correction =>
      'Activar corrección de tono de audio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Evita que el audio se vuelva agudo a velocidades más rápidas y grave a velocidades más lentas';

  @override
  String get audio_channels => 'Canales de audio';

  @override
  String get audio_channels_auto => 'Automático';

  @override
  String get audio_channels_auto_safe => 'Automático (seguro)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Estéreo';

  @override
  String get audio_channels_reverse_stereo => 'Estéreo invertido';

  @override
  String get volume_boost_cap => 'Límite de amplificación de volumen';

  @override
  String get subtitle_delay => 'Retraso';

  @override
  String get subtitle_timing => 'Sincronización de subtítulos';

  @override
  String get timing => 'Sincronización';

  @override
  String get audio_delay => 'Retraso del audio';

  @override
  String get audio_delay_subtitle =>
      'Reproduce el sonido más tarde (positivo) o más pronto (negativo) que la imagen. Se mantiene de un episodio al siguiente.';

  @override
  String get subtitle_speed => 'Velocidad';

  @override
  String get tracks => 'Pistas';

  @override
  String get playback_speed => 'Velocidad de reproducción';

  @override
  String get shaders => 'Shaders';

  @override
  String get stats_toggle => 'Mostrar/ocultar estadísticas';

  @override
  String stats_page(int page) {
    return 'Página de estadísticas $page';
  }

  @override
  String get clear_shaders => 'Quitar shaders';

  @override
  String get video_fit => 'Ajuste';

  @override
  String get calendar_info =>
      'Las fechas vienen de la fuente, de Bangumi o de AniList. Si no dan ninguna, la fecha se estima a partir de publicaciones anteriores.';

  @override
  String in_n_day(Object days) {
    return 'en $days día';
  }

  @override
  String in_n_days(Object days) {
    return 'en $days días';
  }

  @override
  String get clear_library => 'Limpiar biblioteca';

  @override
  String get clear_library_desc =>
      'Elige borrar todas las entradas de manga, anime y/o novela';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name de $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Colección oficial de Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Colección de Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Temporadas de $title';
  }

  @override
  String get watch_order_select_source => 'Fuente del orden';

  @override
  String get watch_order_incomplete => 'Puede que falten algunos títulos';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episodio $number';
  }

  @override
  String get local_folder_structure => 'Estructura de una carpeta local';

  @override
  String get local_folder => 'Carpetas locales';

  @override
  String get add_local_folder => 'Añadir carpeta local';

  @override
  String get rescan_local_folder =>
      'Reescanear todas las carpetas locales ahora';

  @override
  String get clear_local_library => 'Limpiar biblioteca local';

  @override
  String get clear_local_library_desc =>
      'Quita de la biblioteca las entradas de carpetas y archivos locales';

  @override
  String get clear_local_library_msg =>
      'Esto quita de tu biblioteca las entradas de carpetas y archivos locales. Los títulos de carpetas conservan su progreso de lectura y el siguiente análisis no los vuelve a añadir. Los títulos importados se borran junto con las copias que la app guarda de sus archivos; los archivos de tus carpetas se conservan.';

  @override
  String get custom => 'Personalizado';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Error al crear CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Error al leer imagen de portada: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Error al leer metadatos: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Error al leer portada del capítulo: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Error al leer portada del archivo: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Error al obtener biblioteca local: $error';
  }

  @override
  String get export_metadata => 'Exportar metadatos';

  @override
  String get exported => 'Exportado';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Error al exportar metadatos: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'No se pudo iniciar el servidor Webview de resolución de Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Comprobación de Cloudflare. Añade una URL de bypass en Ajustes > Fuentes.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirado';
  }

  @override
  String get video_list_empty => 'La lista de vídeos está vacía';

  @override
  String get video_ended_early => 'El vídeo ha terminado antes de tiempo';

  @override
  String get show_controls => 'Mostrar controles';

  @override
  String get hide_controls => 'Ocultar controles';

  @override
  String could_not_launch_url(Object url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get text_align => 'Alineación del texto';

  @override
  String get text_align_left => 'Alinear a la izquierda';

  @override
  String get text_align_center => 'Centrar';

  @override
  String get text_align_right => 'Alinear a la derecha';

  @override
  String get text_align_justify => 'Justificar';

  @override
  String get line_height => 'Altura de línea';

  @override
  String get show_scroll_percentage => 'Mostrar porcentaje de desplazamiento';

  @override
  String get remove_extra_paragraph_spacing =>
      'Eliminar espaciado extra de párrafos';

  @override
  String select_label_color(Object label) {
    return 'Seleccionar color de $label';
  }

  @override
  String get default_user_agent => 'Agente de usuario predeterminado';

  @override
  String get forceLandscapeMode => 'Forzar modo horizontal';

  @override
  String get remember_player_volume => 'Recordar volumen';

  @override
  String get picture_in_picture => 'Imagen dentro de imagen';

  @override
  String get pip_on_leave => 'Imagen dentro de imagen al salir';

  @override
  String get pip_on_leave_info =>
      'Al ir a la pantalla de inicio, el vídeo sigue en una ventana pequeña';

  @override
  String get keep_audio_in_background => 'Audio en segundo plano';

  @override
  String get keep_audio_in_background_info =>
      'Al bloquear el teléfono o salir de la app sin imagen dentro de imagen, el sonido sigue y se controla desde la pantalla de bloqueo. Si está desactivado, el vídeo se pausa hasta que vuelvas.';

  @override
  String get remember_player_volume_subtitle =>
      'Empieza cada episodio con el volumen con el que terminó el anterior';

  @override
  String get remember_player_brightness => 'Recordar brillo';

  @override
  String get dns_over_https => 'DNS sobre HTTPS (DoH)';

  @override
  String get dns_provider => 'Proveedor DNS';

  @override
  String get tracked => 'En seguimiento';

  @override
  String get auth_unlock_msg => 'Autentifícate para desbloquear Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi está bloqueado';

  @override
  String get authenticating => 'Autenticando...';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get reader_locked_hint =>
      'Pantalla bloqueada. Mantén pulsado y toca el candado para desbloquear.';

  @override
  String get security => 'Seguridad';

  @override
  String get auth_to_change_security_setting =>
      'Autentícate para cambiar los ajustes de seguridad';

  @override
  String get auth_locked_out =>
      'Demasiados intentos. Espera un momento o desbloquea antes el dispositivo con su código.';

  @override
  String get auth_failed =>
      'No se ha podido verificar tu identidad. Inténtalo de nuevo.';

  @override
  String get app_lock => 'Bloqueo de aplicación';

  @override
  String get app_lock_delay => 'Bloquear después de';

  @override
  String get app_lock_delay_immediately => 'Salir de la aplicación';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min fuera';
  }

  @override
  String get app_lock_delay_launch_only => 'Solo al iniciar la aplicación';

  @override
  String get secure_screen => 'Pantalla segura';

  @override
  String get secure_screen_subtitle => 'Oculta la app en el selector de apps.';

  @override
  String get secure_screen_subtitle_android =>
      'Oculta la app en el selector de apps, en capturas y en grabaciones de pantalla.';

  @override
  String get secure_screen_never => 'Nunca';

  @override
  String get secure_screen_incognito => 'En modo incógnito';

  @override
  String get secure_screen_always => 'Siempre';

  @override
  String get background_work => 'Tareas en segundo plano';

  @override
  String get background_work_in_progress => 'Trabajando…';

  @override
  String get background_downloading => 'Descargando';

  @override
  String get background_updating_library => 'Actualizando biblioteca';

  @override
  String get background_restoring => 'Restaurando copia de seguridad';

  @override
  String get background_syncing => 'Sincronizando';

  @override
  String get background_casting => 'Enviando a un televisor';

  @override
  String get background_cancel_downloads => 'Cancelar descargas';

  @override
  String get background_stop_update => 'Detener actualización';

  @override
  String get hide_notification_content =>
      'Ocultar contenido de las notificaciones';

  @override
  String get hide_notification_content_subtitle =>
      'Las notificaciones indican lo que hace la aplicación sin mencionar series ni capítulos';

  @override
  String get require_biometric_or_device_credential =>
      'Se requiere autenticación biométrica o credenciales del dispositivo para abrir la aplicación';

  @override
  String get biometric_or_device_credential_not_available =>
      'La autenticación biométrica no está disponible en este dispositivo';

  @override
  String get app_lock_description =>
      'Pide desbloquear al abrir la app y al volver a ella pasado el tiempo que elijas.';

  @override
  String get keep_screen_on => 'Mantener pantalla encendida';

  @override
  String get webtoon_side_padding => 'Relleno lateral de Webtoon';

  @override
  String get show_page_gaps => 'Mostrar espacios entre páginas';

  @override
  String get invert_colors => 'Invertir colores';

  @override
  String get grayscale => 'Escala de grises';

  @override
  String get brightness => 'Brillo';

  @override
  String get video_filters => 'Filtros de vídeo';

  @override
  String get video_filter_contrast => 'Contraste';

  @override
  String get video_filter_saturation => 'Saturación';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Tono';

  @override
  String get volume => 'Volumen';

  @override
  String get contrast => 'Contraste';

  @override
  String get saturation => 'Saturación';

  @override
  String get navigation_layout => 'Diseño de navegación';

  @override
  String get nav_layout_default => 'Predeterminado';

  @override
  String get nav_layout_l_shaped => 'Forma de L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Borde';

  @override
  String get nav_layout_right_and_left => 'Derecha e izquierda';

  @override
  String get nav_layout_disabled => 'Desactivado';

  @override
  String get color_enhancements => 'Mejoras de color';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Promedio por título';

  @override
  String get completion_rate => 'Tasa de finalización';

  @override
  String get watching_time => 'Tiempo dedicado (Anime)';

  @override
  String get reading_time => 'Tiempo dedicado (Manga)';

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
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get read_percentage => 'Porcentaje de lectura';

  @override
  String get watched_percentage => 'Porcentaje visto';

  @override
  String get entries => 'Títulos';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Descarga y configura el servidor proxy necesario para usar las extensiones de Mihon';

  @override
  String get mihon_proxy_server => 'Servidor proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Descarga el paquete del servidor proxy antes de usar extensiones Mihon. El paquete incluye JRE y el archivo JAR del servidor.';

  @override
  String get checking_files => 'Comprobando archivos';

  @override
  String get files_installed => 'Archivos instalados';

  @override
  String get files_missing => 'Archivos faltantes';

  @override
  String get update_files => 'Actualizar archivos';

  @override
  String get up_to_date => 'Actualizado';

  @override
  String get detect_files_in_selected_folder =>
      'Detectar archivos en la carpeta seleccionada';

  @override
  String get preparing_download => 'Preparando descarga...';

  @override
  String get install_location => 'Ubicación de instalación';

  @override
  String get jre_executable => 'Ejecutable JRE';

  @override
  String get extension_server_jar => 'JAR de servidor de extensiones';

  @override
  String get installed_version => 'Versión instalada';

  @override
  String get latest_version => 'Última versión';

  @override
  String get set_proxy_address => 'Establecer dirección proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'No hay una versión más reciente del servidor proxy disponible.';

  @override
  String get could_not_check_proxy_server_updates =>
      'No se pudo comprobar si hay actualizaciones del servidor proxy.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'El paquete descargado no contiene los archivos esperados.';

  @override
  String get extension_server_files_ready =>
      'Archivos del servidor de extensiones listos.';

  @override
  String get select_extension_server_folder =>
      'Seleccionar carpeta del servidor de extensiones';

  @override
  String get selected_folder_does_not_exist =>
      'La carpeta seleccionada no existe.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'No se encontraron archivos en la carpeta seleccionada.';

  @override
  String get extension_server_files_linked =>
      'Archivos del servidor vinculados.';

  @override
  String get extension_server_action_failed =>
      'No ha funcionado. Comprueba tu conexión y que se pueda escribir en la carpeta, e inténtalo de nuevo.';

  @override
  String get proxy_server_ip_hint =>
      'IP del servidor (ej: 10.0.0.5 o https://example.com)';

  @override
  String get not_configured => 'No configurado';

  @override
  String get stop => 'Detener';

  @override
  String get webview => 'Vista web';

  @override
  String get website => 'Sitio web';

  @override
  String get sort_and_display => 'Orden y visualización';

  @override
  String get groups => 'Grupos';

  @override
  String go_to_number(String number) {
    return 'Ir al $number';
  }

  @override
  String get go_to_chapter => 'Ir al capítulo';

  @override
  String get go_to_episode => 'Ir al episodio';

  @override
  String get number_word => 'Número';

  @override
  String get go => 'Ir';

  @override
  String get not_installed => 'no instalada';

  @override
  String get read_more => 'Más';

  @override
  String get read_less => 'Menos';

  @override
  String get tts => 'Texto a voz';

  @override
  String get tts_speed => 'Velocidad';

  @override
  String get tts_pitch => 'Tono';

  @override
  String get tts_read_on => 'Seguir con el capítulo siguiente';

  @override
  String get tts_language => 'Idioma';

  @override
  String get tts_stop => 'Detener';

  @override
  String get tts_play => 'Reproducir';

  @override
  String get tts_pause => 'Pausa';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Siguiente frase';

  @override
  String tts_error(String message) {
    return 'Error al leer en voz alta: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Descargar el diccionario para los significados ($size)';
  }

  @override
  String get story_so_far => 'La historia hasta ahora';

  @override
  String get bar_story => 'Historia';

  @override
  String get story_who => '¿Quién es?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Hasta el capítulo $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'aparece por primera vez en el capítulo $chapter';
  }

  @override
  String get story_up_to_page => 'Hasta esta página';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Leído hace $weeks semanas',
      one: 'Leído hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Todos los lugares';

  @override
  String get story_ask_more => 'Preguntar más';

  @override
  String get story_longer => 'Más largo';

  @override
  String get story_nothing => 'No hay texto en que basarse hasta esta página';

  @override
  String story_sent(String service) {
    return '$service recibe partes del libro hasta esta página, su título y autor, y tus preguntas.';
  }

  @override
  String get story_sent_free =>
      'Google puede usar lo que envían las claves gratuitas para mejorar sus productos.';

  @override
  String get tts_dialogue_voice => 'Voz para los diálogos';

  @override
  String get tts_dialogue_voice_info =>
      'Otra voz para lo que va entre comillas';

  @override
  String get tts_dialogue_voice_off => 'Una sola voz lo lee todo';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Párrafo $current de $total';
  }

  @override
  String get tts_default => 'Predeterminado';

  @override
  String get tts_azure => 'Voces de Azure';

  @override
  String get tts_azure_about =>
      'Voces naturales, como Ava, Andrew, 晓晓 y 云希, con tu propia clave gratuita';

  @override
  String get tts_azure_key => 'Clave de voz';

  @override
  String get tts_azure_region => 'Región';

  @override
  String get tts_azure_check => 'Comprobar';

  @override
  String tts_azure_ok(int count) {
    return 'La clave funciona: hay $count voces disponibles.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Este mes: $used de 500.000 caracteres gratis';
  }

  @override
  String get tts_azure_help =>
      'Crea un recurso de Voz en el portal de Azure; su nivel gratuito F0 cubre 500.000 caracteres al mes.';

  @override
  String tts_azure_fallback(String message) {
    return 'La voz de Azure no está disponible, así que sigue la del sistema: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech ha rechazado la clave. Comprueba la clave y la región.';

  @override
  String get azure_fail_refused =>
      'Azure Speech ha rechazado la solicitud: la clave, la región o los caracteres gratis del mes.';

  @override
  String get azure_fail_limit =>
      'Se ha alcanzado la cuota o el límite de frecuencia de Azure Speech.';

  @override
  String get azure_fail_voice =>
      'Azure Speech no ha aceptado la solicitud; comprueba que la voz existe en esta región.';

  @override
  String get azure_fail_timeout =>
      'Azure Speech ha tardado demasiado en responder.';

  @override
  String get azure_fail_network =>
      'No se ha podido conectar con Azure Speech. Comprueba la conexión y la región.';

  @override
  String azure_fail_other(String reason) {
    return 'Error de Azure Speech: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech ha enviado una lista ilegible.';

  @override
  String get azure_fail_no_audio => 'Azure Speech no ha enviado audio.';

  @override
  String get azure_fail_key_removed =>
      'Se ha quitado la clave de Azure Speech.';

  @override
  String get tts_fail_refused => 'El sistema no ha aceptado el texto.';

  @override
  String get tts_fail_no_voice =>
      'No hay ninguna voz instalada en este dispositivo.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'No se ha podido guardar el audio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'No se ha podido leer el audio.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'No se ha podido reproducir el audio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'No hay imágenes en la carpeta: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'No hay imágenes en el archivo: $path';
  }

  @override
  String get book_not_a_book => 'No es un archivo de libro';

  @override
  String get book_no_package => 'Falta el documento del paquete';

  @override
  String book_part_unreadable(String part) {
    return 'No se puede leer $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Imagen no cargada: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'No alejar en tiras largas';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Doble toque para zoom en Webtoon';

  @override
  String get navigate_to_pan => 'Recorrer páginas ampliadas';

  @override
  String get navigate_to_pan_subtitle =>
      'Al pasar página, primero se recorre la página ampliada';

  @override
  String get split_wide_pages => 'Dividir páginas dobles';

  @override
  String get dual_page_invert => 'Invertir mitad de páginas cortadas';

  @override
  String get dual_page_rotate_to_fit => 'Rotar para ajustar';

  @override
  String get dual_page_rotate_to_fit_invert => 'Invertir dirección de rotación';

  @override
  String get double_page_single_first_page => 'Primera página individual';

  @override
  String get double_page_single_first_page_subtitle =>
      'Mostrar la primera página sola en el modo de doble página';

  @override
  String get double_page_auto => 'Doble página automática';

  @override
  String get double_page_auto_subtitle =>
      'Cambiar automáticamente al modo de doble página en horizontal';

  @override
  String get landscape_zoom => 'Zoom automático en horizontal';

  @override
  String get zoom_start_position => 'Posición inicial del zoom';

  @override
  String get zoom_start_left => 'Izquierda';

  @override
  String get zoom_start_right => 'Derecha';

  @override
  String get zoom_start_center => 'Centro';

  @override
  String get tapping_inversion => 'Inversión de toque';

  @override
  String get tapping_inversion_none => 'Ninguno';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertical';

  @override
  String get tapping_inversion_both => 'Ambos';

  @override
  String get flash_on_page_change => 'Destello al cambiar de página';

  @override
  String get flash_on_page_change_subtitle => 'Asistente anti-retención AMOLED';

  @override
  String get flash_color => 'Color del destello';

  @override
  String get flash_color_black => 'Negro';

  @override
  String get flash_color_white => 'Blanco';

  @override
  String get flash_color_white_black => 'Blanco y Negro';

  @override
  String get show_navigation_overlay_on_start =>
      'Mostrar zonas táctiles al abrir';

  @override
  String get reader_hide_threshold => 'Desplazamiento que oculta los controles';

  @override
  String get reader_hide_threshold_highest => 'Muy corto (5 px)';

  @override
  String get reader_hide_threshold_high => 'Corto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Largo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Muy largo (47 px)';

  @override
  String get error_no_pages_available => 'Error: no hay páginas disponibles';

  @override
  String get app_ui_scale => 'Tamaño del texto';

  @override
  String get app_ui_scale_subtitle =>
      'Agranda o reduce textos, botones e iconos';

  @override
  String get allow_concurrent_downloads => 'Permitir descargas concurrentes';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Descarga de varias fuentes a la vez. Cada fuente sigue dando un capítulo cada vez.';

  @override
  String get download_delay => 'Retraso de descarga';

  @override
  String get download_delay_subtitle =>
      'Desactivado. Añade una espera con variación aleatoria entre capítulos para no saturar las fuentes.';

  @override
  String get save_search => 'Guardar búsqueda';

  @override
  String get saved_searches => 'Búsquedas guardadas';

  @override
  String get enter_search_to_save_first =>
      'Introduce primero una búsqueda para guardarla';

  @override
  String get no_saved_searches =>
      'Aún no hay búsquedas guardadas para esta fuente.\nHaz una búsqueda y elige \"Guardar búsqueda\".';

  @override
  String get source => 'Fuente';

  @override
  String get something_went_wrong => 'Algo salió mal';

  @override
  String get failed_offline => 'Sin conexión a Internet';

  @override
  String get failed_offline_advice =>
      'Se cargará automáticamente cuando vuelvas a tener conexión.';

  @override
  String failed_not_answering(String name) {
    return '$name no responde';
  }

  @override
  String get failed_not_answering_advice =>
      'Puede que esté caído un momento. En este dispositivo no hay ningún problema.';

  @override
  String get startup_failed => 'Tabiyomi no pudo completar el inicio';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes sin resultados',
      one: '1 fuente sin resultados',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes no se cargaron',
      one: '1 fuente no se cargó',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done de $total han respondido';
  }

  @override
  String get no_titles_match => 'Ningún título coincide';

  @override
  String get search_by_hand => 'Buscar a mano';

  @override
  String get change_try_another_name => 'Prueba con otro nombre';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes encontraron otros títulos',
      one: '1 fuente encontró otros títulos',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name y $count más siguen buscando';
  }

  @override
  String change_searching_one(String name) {
    return '$name sigue buscando';
  }

  @override
  String change_newest(String date) {
    return 'el más nuevo: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list y $last';
  }

  @override
  String change_only(String ranges) {
    return 'Solo $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Sin episodio $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Sin capítulo $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Tiene tu episodio $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Tiene tu capítulo $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Vas por el episodio $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Vas por el capítulo $number';
  }

  @override
  String get import_mode_title => '¿Cómo importar esto?';

  @override
  String get import_mode_message =>
      'Elige si deseas fusionar esta copia de seguridad en tu biblioteca actual o reemplazar toda tu biblioteca con ella.';

  @override
  String get import_mode_keep_existing => 'Combinar';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Añade series nuevas y actualiza las coincidentes. No se quita nada de tu biblioteca, y tus ajustes y extensiones se quedan como están.';

  @override
  String get import_mode_replace => 'Reemplazar';

  @override
  String get import_mode_replace_subtitle =>
      'Elimina toda tu biblioteca actual y la reemplaza con esta copia de seguridad';

  @override
  String get replace_summary_title => 'Listo para reemplazar tu biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Esto eliminará toda tu biblioteca actual ($currentCount series) y la reemplazará con $backupCount series de esta copia. Solo se puede deshacer restaurando un estado anterior.';
  }

  @override
  String get replace_summary_confirm => 'Reemplazar';

  @override
  String replace_result_message(Object count) {
    return 'Se reemplazó tu biblioteca por la de la copia de seguridad. Series: $count.';
  }

  @override
  String get category_conflict_title => 'Categorías existentes encontradas';

  @override
  String get category_conflict_message =>
      'La copia contiene categorías que ya tienes. Las marcadas reciben sus títulos; los títulos de las demás entran sin categoría.';

  @override
  String get source_conflict_title => 'Fuentes no encontradas';

  @override
  String get source_conflict_message =>
      'Estas fuentes de la copia no coinciden con ninguna extensión instalada. Conserva el nombre original o migra a una extensión instalada para permitir actualizaciones.';

  @override
  String get source_conflict_keep =>
      'Mantener nombre original (sin fuente activa)';

  @override
  String get import_summary_title => 'Listo para importar';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: 'se añadirán $newChapters capítulos nuevos',
      one: 'se añadirá 1 capítulo nuevo',
    );
    return 'Series nuevas: $newSeries; series existentes que se actualizarán: $updatedSeries; $_temp0. No se quitará nada de lo que ya está en tu biblioteca.';
  }

  @override
  String get import_summary_confirm => 'Importar';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novelas',
      one: '1 novela',
    );
    return '$manga manga, $anime anime y $_temp0 en esta copia.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros locales',
      one: '1 libro local',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros locales',
      one: '1 libro local',
    );
    return '$_temp0; carpetas sin configurar aquí: $folders.';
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
      other: '$newChapters capítulos nuevos añadidos',
      one: '1 capítulo nuevo añadido',
    );
    return 'Series nuevas importadas: $newSeries; existentes actualizadas: $updatedSeries; $_temp0.';
  }

  @override
  String get roll_back => 'Revertir cambios';

  @override
  String get roll_back_confirm_message =>
      'Esto restaura tu biblioteca a la instantánea de seguridad tomada justo antes de este cambio, deshaciendo todo lo realizado.';

  @override
  String get restore_without_safety_copy_title =>
      'Sin copia de seguridad previa';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'No se ha podido guardar tu biblioteca actual ($reason), así que esta restauración no se puede revertir. ¿Restaurar igualmente?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restaurar igualmente';

  @override
  String get roll_back_done => 'Revertido a la instantánea previa al cambio.';

  @override
  String get roll_back_undo_description => 'Antes de revertir';

  @override
  String get restoring_backup => 'Restaurando tu biblioteca…';

  @override
  String get roll_back_last_change => 'Revertir último cambio';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantánea: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Cambios recientes que se pueden revertir: $count';
  }

  @override
  String get delete_source_title => 'Eliminar fuente y sus títulos';

  @override
  String get delete_source_subtitle =>
      'Elige una fuente y quita de tu biblioteca todos sus títulos, con sus capítulos, descargas, historial y seguimiento';

  @override
  String get delete_source_pick_title => 'Elige una fuente para eliminar';

  @override
  String get delete_source_empty =>
      'No se encontraron fuentes en tu biblioteca.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '¿Eliminar $sourceName?';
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
      other: '$chapterCount capítulos',
      one: '1 capítulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas del historial',
      one: '1 entrada del historial',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de actualizaciones',
      one: '1 entrada de actualizaciones',
    );
    return 'Se eliminarán permanentemente $mangaCount títulos, $_temp0, $_temp1 y $_temp2. Los vínculos de seguimiento se conservan. Solo se puede deshacer revirtiendo.';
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
      other: '$chapterCount episodios',
      one: '1 episodio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas del historial',
      one: '1 entrada del historial',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de actualizaciones',
      one: '1 entrada de actualizaciones',
    );
    return 'Se eliminarán permanentemente $mangaCount títulos, $_temp0, $_temp1 y $_temp2. Los vínculos de seguimiento se conservan. Solo se puede deshacer revirtiendo.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Eliminar también la extensión instalada';

  @override
  String get delete_source_keep_history => 'Conservar historial de lectura';

  @override
  String get delete_source_keep_downloads => 'Conservar registros de descargas';

  @override
  String get delete_source_button => 'Eliminar';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Se han eliminado $mangaCount títulos de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'No se ha podido eliminar la fuente: $reason';
  }

  @override
  String get merge_manga_title => 'Combinar títulos duplicados';

  @override
  String get merge_manga_subtitle =>
      'Busca títulos con el mismo nombre en una misma fuente, como los que quedan al combinar dos fuentes, y los une en uno';

  @override
  String get merge_manga_none_found =>
      'No se han encontrado títulos que parezcan duplicados.';

  @override
  String get merge_manga_pick_title => 'Posibles títulos duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      '¿En cuál deben combinarse los demás?';

  @override
  String get merge_manga_choose_primary_message =>
      'Los demás se combinan en el que elijas.';

  @override
  String get merge_manga_button => 'Combinar';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han combinado $count títulos duplicados en $mangaName.',
      one: 'Se ha combinado $count título duplicado en $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'No se han podido combinar los títulos: $reason';
  }

  @override
  String get merge_preview_title => 'Confirmar combinación';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters capítulos encontrados en las otras entradas. $duplicateChapters son duplicados y se descartarán (manteniendo la copia con progreso); $keptChapters se añadirán. $duplicateTracks enlace(s) de seguimiento duplicados también se descartarán.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episodios encontrados en las otras entradas. $duplicateChapters son duplicados y se descartarán (manteniendo la copia con progreso de visualización); $keptChapters se añadirán. $duplicateTracks enlace(s) de seguimiento duplicados también se descartarán.';
  }

  @override
  String get memory_overlay => 'Mostrar uso de memoria';

  @override
  String get memory_overlay_subtitle =>
      'Lectura en vivo del consumo de memoria de la app. Para medir en el dispositivo en lugar de adivinar: obsérvalo al desplazarte por la biblioteca o leer un capítulo.';

  @override
  String get error_reports => 'Informes de errores';

  @override
  String get error_reports_subtitle =>
      'Errores detectados por la app y forma de notificarlos';

  @override
  String get error_reports_empty => 'Todo funciona correctamente';

  @override
  String get error_reports_empty_hint =>
      'Los errores detectados se guardan aquí para que puedas informarlos.';

  @override
  String get error_reports_likely_cause => 'Causa probable';

  @override
  String get error_cause_browser_check =>
      'La fuente está protegida por Cloudflare y no se ha superado la comprobación. Abrir la fuente una vez en el navegador integrado suele solucionarlo.';

  @override
  String get error_cause_network =>
      'La app no ha podido conectarse a la red o no se ha podido acceder a la fuente.';

  @override
  String get error_cause_timeout =>
      'Una solicitud ha tardado demasiado en recibir respuesta.';

  @override
  String get error_cause_certificate =>
      'No se ha podido establecer la conexión segura con la fuente.';

  @override
  String get error_cause_nested_write =>
      'Se ha ejecutado una escritura en la base de datos dentro de otra. Es un error de la app, no algo que hayas hecho tú.';

  @override
  String get error_cause_database =>
      'La base de datos ha rechazado una operación.';

  @override
  String get error_cause_file =>
      'No se ha podido leer o escribir un archivo, a menudo por un permiso de almacenamiento.';

  @override
  String get error_cause_image =>
      'No se ha podido cargar una imagen. Puede que la fuente necesite cabeceras que la extensión no está enviando, o que el enlace haya expirado.';

  @override
  String get error_cause_unsupported =>
      'Algo que la app ha pedido no está implementado en esta plataforma.';

  @override
  String get error_cause_assumption =>
      'La app ha dado por hecho que había algo que no estaba. Es un error de la app.';

  @override
  String get error_reports_report => 'Informar en GitHub';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado al portapapeles';

  @override
  String get clear => 'Limpiar';

  @override
  String get error_reports_extension_failure =>
      'Esto proviene de una extensión, no de Tabiyomi. Las extensiones las desarrollan y mantienen quienes administran el repositorio desde el que instalaste esta fuente, así que la solución debe llegar de allí. El nombre de la fuente y lo que estabas abriendo son los detalles útiles que puedes darles.';

  @override
  String get error_reports_already_reported => 'Ya reportado';

  @override
  String get error_reports_expected_failure =>
      'Esto suele deberse a la fuente o a la red más que a la app: un enlace expirado, un servidor caído o una desconexión. Solo vale la pena reportarlo si sigue sucediendo en una fuente que funciona en otros lugares.';

  @override
  String get share_unavailable_copied =>
      'La función de compartir no está disponible en esta plataforma, por lo que se copió al portapapeles.';

  @override
  String get onboarding_title => 'Bienvenido a Tabiyomi';

  @override
  String get onboarding_language_title => 'Elige tu idioma';

  @override
  String get onboarding_language_body =>
      'Tabiyomi se muestra en este idioma. Puedes cambiarlo más tarde en Apariencia.';

  @override
  String get onboarding_libraries_body =>
      'Elige lo que lees y ves. Lo demás queda oculto y puedes cambiarlo después en Apariencia.';

  @override
  String get onboarding_next => 'Siguiente';

  @override
  String get onboarding_restore => 'Restaurar una copia de seguridad';

  @override
  String get onboarding_pair => 'Vincular con otro dispositivo';

  @override
  String get onboarding_coming_from => '¿Ya usas Tabiyomi, Mangayomi o Mihon?';

  @override
  String get onboarding_open_files => 'Abrir archivos';

  @override
  String get onboarding_local_folder => 'Añadir una carpeta';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas ya configuradas',
      one: '1 carpeta ya configurada',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime y novelas son compatibles. Cada título irá a la biblioteca correcta según su contenido.';

  @override
  String get onboarding_local_scanning => 'Escaneando la carpeta';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos encontrados',
      one: '1 título encontrado',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Eliminar esa carpeta';

  @override
  String get onboarding_local_in_downloads =>
      'Esa es la carpeta de descargas de la app. Añadirla crea una segunda copia local de una biblioteca que la app ya gestiona.';

  @override
  String get onboarding_local_empty =>
      'No se encontró nada. Elige la carpeta que contiene tus carpetas de manga, no un manga individual.';

  @override
  String get onboarding_repo_failed =>
      'No se pudo leer ese repositorio. Comprueba la dirección y tu conexión.';

  @override
  String get onboarding_repo_title => 'Añadir una fuente';

  @override
  String get onboarding_body =>
      'Tabiyomi no tiene fuentes propias. Añade un repositorio por su dirección o abre archivos que ya tengas.';

  @override
  String get onboarding_add => 'Añadir repositorio';

  @override
  String get onboarding_skip => 'Omitir por ahora';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Puedes añadir una más tarde en Ajustes, en Fuentes.';

  @override
  String get onboarding_replay => 'Mostrar pantalla de bienvenida';

  @override
  String get onboarding_replay_subtitle =>
      'Vuelve a abrir la pantalla de bienvenida inicial';

  @override
  String global_search_no_sources(String itemType) {
    return 'No hay fuentes de $itemType instaladas.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Añade un repositorio en Explorar e instala una extensión para él.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes',
      one: '1 fuente',
    );
    return 'Tienes $_temp0 para esto, pero solo se buscan las fijadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fija alguna o desactiva «Incluir solo fuentes fijadas» en Ajustes > Fuentes.';

  @override
  String get global_search_all_nsfw =>
      'Todas tus fuentes para esto están marcadas como NSFW y están ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Activa las fuentes NSFW en Ajustes > Fuentes para buscar en ellas.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'No se encontraron títulos relacionados para esta obra.';

  @override
  String get related_in_order => 'En orden';

  @override
  String get related_same_story => 'La misma historia';

  @override
  String get related_if_you_like => 'Si te gusta esto';

  @override
  String get related_you_are_here => 'Estás aquí';

  @override
  String get related_in_your_library => 'en tu biblioteca';

  @override
  String get related_seen => 'visto';

  @override
  String get related_read => 'leído';

  @override
  String related_n_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vistos',
      one: '$count visto',
    );
    return '$_temp0';
  }

  @override
  String related_n_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leídos',
      one: '$count leído',
    );
    return '$_temp0';
  }

  @override
  String get relation_sequel => 'Secuela';

  @override
  String get relation_prequel => 'Precuela';

  @override
  String get relation_parent => 'Historia principal';

  @override
  String get relation_side_story => 'Historia paralela';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versión alternativa';

  @override
  String get auto_library_update => 'Actualizaciones automáticas de biblioteca';

  @override
  String get auto_library_update_never => 'Nunca';

  @override
  String get auto_library_update_12_hours => 'Cada 12 horas';

  @override
  String get auto_library_update_daily => 'Diariamente';

  @override
  String get auto_library_update_2_days => 'Cada 2 días';

  @override
  String get auto_library_update_weekly => 'Semanalmente';

  @override
  String get auto_library_update_wifi_only => 'Solo con Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Las actualizaciones automáticas y en segundo plano esperan a que haya Wi-Fi';

  @override
  String get library_update_restrictions => 'Omitir al actualizar';

  @override
  String get library_update_skip_ended =>
      'Terminadas, con todos los episodios o capítulos aquí';

  @override
  String get library_update_skip_unread => 'Series con capítulos sin leer';

  @override
  String get library_update_skip_not_started => 'Series sin empezar';

  @override
  String get library_update_restrictions_subtitle =>
      'Se aplica a todas las actualizaciones de la biblioteca. Las categorías configuradas para omitir actualizaciones también se excluyen al actualizar toda la biblioteca. Un título terminado se sigue revisando una vez al mes.';

  @override
  String get library_update_restrictions_none => 'Ninguna';

  @override
  String get padding => 'Espaciado';

  @override
  String get page_mode => 'Modo de página';

  @override
  String get single_page => 'Página única';

  @override
  String get double_page => 'Doble página';

  @override
  String get speed => 'Velocidad';

  @override
  String get speed_slider => 'Control de velocidad';

  @override
  String get speed_step => 'Paso';

  @override
  String get speed_slowest => 'Más lenta';

  @override
  String get speed_fastest => 'Más rápida';

  @override
  String get player_sleep => 'Temporizador';

  @override
  String sound_chapter_of(int current, int total) {
    return 'capítulo $current de $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Quedan $left de $total';
  }

  @override
  String get sound_text_add => 'Añadir el texto';

  @override
  String get sound_text_none => 'Todavía no hay texto';

  @override
  String get sound_text_none_hint =>
      'Un archivo de subtítulos con el mismo nombre junto al audio se toma solo.';

  @override
  String get sound_text_back => 'Volver a la voz';

  @override
  String get sound_text_bad => 'No se ha encontrado texto en ese archivo';

  @override
  String get sound_text_show => 'Mostrar el texto';

  @override
  String get sound_text_cover => 'Mostrar la portada';

  @override
  String get sound_text_replace => 'Cambiar el texto';

  @override
  String get sound_text_remove => 'Quitar el texto';

  @override
  String get sound_from_files => 'Desde Archivos';

  @override
  String get sound_listen_elsewhere =>
      'Un iPhone o un Mac con la versión 26 o posterior puede escuchar con un EPUB o TXT del libro.';

  @override
  String get sound_listen_download =>
      'Descarga primero el audio para escucharlo';

  @override
  String get sound_listening_this => 'Escuchando este capítulo';

  @override
  String sound_listening(int percent) {
    return 'Escuchando · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Preparando el idioma · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% escuchado';
  }

  @override
  String get sound_listen_go_on => 'Seguir escuchando';

  @override
  String get sound_listen_stop => 'Dejar de escuchar';

  @override
  String get sound_listen_no_match =>
      'No se encontraron las palabras del libro en este audio';

  @override
  String get sound_listen_system => 'Este dispositivo no puede escuchar';

  @override
  String get sound_listen_language =>
      'Este dispositivo no puede escuchar en el idioma del libro';

  @override
  String get sound_listen_model_failed => 'No se pudo obtener el idioma';

  @override
  String get sound_listen_sound => 'No se pudo leer el sonido de este archivo';

  @override
  String get sound_listen_book_bad => 'No se pudo leer ese libro';

  @override
  String get sound_listen_no_books =>
      'No hay ningún libro EPUB o TXT en la biblioteca ni en la carpeta local';

  @override
  String get background_listening => 'Escuchando un libro';

  @override
  String get sound_position => 'Posición';

  @override
  String sound_left_in_book(String time) {
    return '$time para acabar el libro';
  }

  @override
  String sound_left_in_file(String time) {
    return '$time para acabar este archivo';
  }

  @override
  String get more_settings => 'Más ajustes';

  @override
  String get player_skip => 'Saltar';

  @override
  String get player_full => 'Completa';

  @override
  String get theme_dark => 'Oscuro';

  @override
  String get theme_light => 'Claro';

  @override
  String get theme_black => 'Negro';

  @override
  String get theme_sepia => 'Sepia';

  @override
  String get decrease => 'Disminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get chapter_swipe_actions => 'Acciones al deslizar capítulo';

  @override
  String get chapter_swipe_start => 'Deslizar a la derecha';

  @override
  String get chapter_swipe_end => 'Deslizar a la izquierda';

  @override
  String get chapter_swipe_toggle_bookmark => 'Alternar marcador';

  @override
  String get chapter_swipe_toggle_read => 'Marcar leído/no leído';

  @override
  String get chapter_swipe_download => 'Descargar';

  @override
  String get chapter_swipe_disabled => 'Desactivado';

  @override
  String get update_errors => 'Errores de actualización';

  @override
  String get no_update_errors => 'Sin errores de actualización';

  @override
  String get clear_all => 'Borrar todo';

  @override
  String get dismiss => 'Descartar';

  @override
  String get previous_episode => 'Episodio anterior';

  @override
  String get clear_logs => 'Borrar registros';

  @override
  String get bold => 'Negrita';

  @override
  String get italic => 'Cursiva';

  @override
  String get color_yellow => 'Amarillo';

  @override
  String get color_cyan => 'Cian';

  @override
  String get color_green => 'Verde';

  @override
  String get color_orange => 'Naranja';

  @override
  String get continue_watching => 'Seguir viendo';

  @override
  String get search_your_anime => 'Buscar en tus animes';

  @override
  String get category => 'Categoría';

  @override
  String get hidden_categories => 'Categorías ocultas';

  @override
  String get new_category => 'Nueva categoría';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Filas';

  @override
  String get genre_rows => 'Filas por género';

  @override
  String get share_backup_file => 'Compartir copia de seguridad de Tabiyomi';

  @override
  String get close => 'Cerrar';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para evitar Cloudflare';

  @override
  String get custom_doh_url => 'URL de DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Una dirección https de un servidor DNS-over-HTTPS, como https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Diseño de TV solo anime';

  @override
  String get anime_only_beta => 'Solo anime (beta)';

  @override
  String get tv_home_beta => 'Inicio de TV (beta)';

  @override
  String get tv_player_beta => 'Reproductor de TV (beta)';

  @override
  String get mark_as_read => 'Marcar como leído';

  @override
  String get mark_as_unread => 'Marcar como no leído';

  @override
  String get mark_as_seen => 'Marcar como visto';

  @override
  String get mark_as_unseen => 'Marcar como no visto';

  @override
  String get mark_previous_as_seen => 'Marcar anteriores como vistos';

  @override
  String get mark_all_as_seen => 'Marcar todo como visto';

  @override
  String get marked_as_unread => 'Marcado como no leído';

  @override
  String get marked_as_seen => 'Marcado como visto';

  @override
  String get marked_as_unseen => 'Marcado como no visto';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como vistos',
      one: '1 título marcado como visto',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como no vistos',
      one: '1 título marcado como no visto',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Marcador';

  @override
  String get remove_bookmark => 'Quitar marcador';

  @override
  String get previous_chapter => 'Capítulo anterior';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get go_forward => 'Avanzar';

  @override
  String get invert_selection => 'Invertir selección';

  @override
  String get select_between => 'Seleccionar entre';

  @override
  String get show_password => 'Mostrar contraseña';

  @override
  String get hide_password => 'Ocultar contraseña';

  @override
  String get always_on_top => 'Siempre visible';

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Activar sonido';

  @override
  String get exit_fullscreen => 'Salir de pantalla completa';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausa';

  @override
  String get switch_tracker => 'Cambiar de servicio';

  @override
  String get rename => 'Renombrar';

  @override
  String get show_category => 'Mostrar categoría';

  @override
  String get hide_category => 'Ocultar categoría';

  @override
  String get skip_updates => 'Omitir al actualizar la biblioteca';

  @override
  String get show_repository => 'Mostrar repositorio';

  @override
  String get hide_repository => 'Ocultar repositorio';

  @override
  String get repository_not_answering => 'no responde';

  @override
  String get repositories_note =>
      'Basta con una dirección: todo lo que tenga de manga, anime y novelas aparece en Explorar';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones',
      one: '1 actualización',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get set_as_default => 'Establecer como predeterminado';

  @override
  String get change_display_mode => 'Cambiar modo de visualización';

  @override
  String get activity => 'Actividad';

  @override
  String get continue_reading => 'Continuar';

  @override
  String get show_continue_shelf => 'Mostrar lo que estás leyendo';

  @override
  String get show_active_filters => 'Mostrar filtros activos';

  @override
  String get excluded => 'Excluido';

  @override
  String get remove_filter => 'Quitar filtro';

  @override
  String get current_chapter => 'Capítulo actual';

  @override
  String get current_episode => 'Episodio actual';

  @override
  String get series => 'Series';

  @override
  String get chapters_read => 'Capítulos leídos';

  @override
  String get read_or_seen => 'Leídos o vistos';

  @override
  String get time_spent => 'Tiempo dedicado';

  @override
  String get search_settings => 'Buscar ajustes';

  @override
  String get settings_changed_lately => 'Cambiados hace poco';

  @override
  String reading_mode_for(String name) {
    return 'Modo de lectura para $name';
  }

  @override
  String get use_default => 'Usar el predeterminado';

  @override
  String default_manga_is(String name) {
    return 'Predeterminado para manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Predeterminado para tiras largas: $name';
  }

  @override
  String get set_default_manga => 'Usar por defecto en manga';

  @override
  String get set_default_strip => 'Usar por defecto en tiras largas';

  @override
  String get is_default_manga => 'Es el predeterminado para manga';

  @override
  String get is_default_strip => 'Es el predeterminado para tiras largas';

  @override
  String get reading_mode_manga => 'Modo de lectura del manga';

  @override
  String get reading_mode_strips => 'Modo de lectura de tiras largas';

  @override
  String get reading_mode_strips_info =>
      'Para webtoons, manhwa y otros con páginas muy altas';

  @override
  String get page_options => 'Opciones de página';

  @override
  String get page_layout => 'Diseño de página y zoom';

  @override
  String get all_reader_settings => 'Todos los ajustes del lector';

  @override
  String get undo => 'Deshacer';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eliminados del historial',
      one: 'Eliminado del historial',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Ver';

  @override
  String get page_color_white => 'Blanco';

  @override
  String get page_color_black => 'Negro';

  @override
  String get page_color_night => 'Noche';

  @override
  String get page_color_sepia => 'Sepia';

  @override
  String get page_color_coffee => 'Café';

  @override
  String get page_color_silver => 'Plata';

  @override
  String get page_color_graphite => 'Grafito';

  @override
  String get page_color_mist => 'Niebla';

  @override
  String get page_color_paper => 'Papel';

  @override
  String get page_color_sky => 'Cielo';

  @override
  String get page_color_mint => 'Menta';

  @override
  String get page_color_honey => 'Miel';

  @override
  String next_episode_in(int seconds) {
    return 'Siguiente episodio en $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Quedarse en este episodio';

  @override
  String get got_it => 'Entendido';

  @override
  String get gesture_brightness =>
      'Desliza arriba o abajo a la izquierda para el brillo';

  @override
  String get gesture_volume =>
      'Desliza arriba o abajo a la derecha para el volumen';

  @override
  String get gesture_double_tap_skip =>
      'Toca dos veces un lado para retroceder o avanzar';

  @override
  String get gesture_drag_seek => 'Arrastra de lado para moverte por el vídeo';

  @override
  String get gesture_long_press_speed => 'Mantén pulsado para acelerar';

  @override
  String get tap_to_continue => 'Toca en cualquier lugar para continuar';

  @override
  String get empty_library_hint =>
      'Busca un título en Explorar y añádelo a tu biblioteca.';

  @override
  String get resume_all_downloads => 'Reanudar todas las descargas';

  @override
  String get download_failed => 'Error';

  @override
  String get download_subtitles_missing => 'Subtítulos no descargados';

  @override
  String get download_danmaku_missing => 'Danmaku no descargado';

  @override
  String get download_extras_missing => 'Subtítulos y danmaku no descargados';

  @override
  String get download_all => 'Descargar todo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos en cola',
      one: '1 capítulo en cola',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios en cola',
      one: '1 episodio en cola',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    return '$chapters de $_temp0 en cola';
  }

  @override
  String n_selected(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String get settings_appearance_summary =>
      'Tema, paleta, navegación, tipografía';

  @override
  String get settings_novel_reader_summary =>
      'Fuente, controles, voz, diccionario';

  @override
  String get learning => 'Aprendizaje';

  @override
  String get settings_learning_summary => 'Palabras en vídeos, manga y libros';

  @override
  String get learning_videos => 'Vídeos';

  @override
  String get learning_tap_word => 'Tocar una palabra';

  @override
  String get learning_tap_word_info =>
      'En un subtítulo; el vídeo espera mientras tanto';

  @override
  String get learning_line_buttons => 'Botones de frase';

  @override
  String get learning_line_buttons_info =>
      'Frase anterior, repetir y siguiente, en la barra';

  @override
  String get learning_hidden_line => 'Frase oculta';

  @override
  String get learning_hidden_line_info =>
      'Tapada hasta que la mantienes pulsada';

  @override
  String get learning_second_subtitle => 'Segundo subtítulo';

  @override
  String get learning_plain_subtitles => 'Quitar nombres y [sonidos]';

  @override
  String get learning_hold_bubble => 'Mantener pulsado un bocadillo';

  @override
  String get learning_hold_bubble_info => 'Lee sus palabras y abre la tarjeta';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens lee sus palabras, por lo que se le envía la página';

  @override
  String get learning_picture_reader => 'Las palabras las lee';

  @override
  String get learning_picture_reader_info =>
      'A Google Lens se le envía la imagen';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Este iPhone',
      'ipad': 'Este iPad',
      'computer': 'Este ordenador',
      'other': 'Este dispositivo',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Libros';

  @override
  String get learning_hard_words => 'Significado sobre las palabras difíciles';

  @override
  String get learning_hard_words_info =>
      'Para palabras inglesas más raras que las que conoces';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Más allá de las $countString palabras más comunes';
  }

  @override
  String get learning_story => 'Quién es, la historia hasta ahora';

  @override
  String get learning_story_info => 'Pregunta a tu IA, solo hasta tu página';

  @override
  String get learning_words => 'Palabras';

  @override
  String get settings_player_summary =>
      'Reproducción, subtítulos, audio, Danmaku';

  @override
  String get settings_downloads_summary =>
      'Ubicación, carpetas locales, almacenamiento';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu y más';

  @override
  String get settings_browse_summary => 'Extensiones, repositorios, red';

  @override
  String get settings_security_summary => 'Bloqueo de la app, pantalla segura';

  @override
  String get settings_about_summary =>
      'Versión, actualizaciones, informes de errores';

  @override
  String minutes_left(int minutes) {
    return '≈ quedan $minutes min';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Aún sin cargar: $names. Abre un título para cargarlo.';
  }

  @override
  String get group_playback => 'Reproducción';

  @override
  String get group_subtitles => 'Subtítulos';

  @override
  String get group_screen => 'Pantalla';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n s';
  }

  @override
  String get group_network => 'Red';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Introduce una URL que empiece por $scheme';
  }

  @override
  String get group_cleanup => 'Limpieza';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Quitar $n títulos y su historial? No se puede deshacer.',
      one: '¿Quitar $n título y su historial? No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Mantenimiento de la biblioteca';

  @override
  String get group_diagnostics => 'Diagnóstico';

  @override
  String get update_no_notes => 'Sin notas de la versión.';

  @override
  String update_download_failed(String error) {
    return 'Error en la descarga: $error';
  }

  @override
  String get update_network_error => 'Error de red durante la descarga.';

  @override
  String get update_write_failed => 'No se pudo escribir el archivo APK.';

  @override
  String get update_installed_version => 'Instalada';

  @override
  String get update_new_version => 'Nueva versión';

  @override
  String update_published(String date) {
    return 'Publicada el $date';
  }

  @override
  String get update_pre_release => 'Versión preliminar';

  @override
  String get update_notes_features => 'Novedades';

  @override
  String get update_notes_fixes => 'Correcciones';

  @override
  String get update_notes_other => 'Mejoras';

  @override
  String get update_hint_install =>
      'La aplicación descarga la actualización y luego Android te pide confirmar la instalación. Tu biblioteca no cambia.';

  @override
  String get update_hint_browser =>
      'La página de la versión se abre en tu navegador: descarga allí el archivo para tu sistema y luego instálalo.';

  @override
  String get update_hint_ios =>
      'La página de la versión se abre en el navegador: descarga de ahí el archivo .ipa, fírmalo e instálalo.';

  @override
  String get update_downloading => 'Descargando…';

  @override
  String get update_installing => 'Abriendo el instalador…';

  @override
  String get update_install_failed => 'No se pudo abrir el instalador.';

  @override
  String get update_browser_failed => 'No se pudo abrir el navegador.';

  @override
  String get deselect_all => 'Deseleccionar todo';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron actualizar $count títulos',
      one: 'No se pudo actualizar $count título',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Ascendente';

  @override
  String get sort_descending => 'Descendente';

  @override
  String get not_downloaded => 'No descargado';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos en seguimiento',
      one: '$count título en seguimiento',
      zero: 'Aún no hay seguimiento',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Ningún servicio conectado';

  @override
  String get no_tracker_connected_message =>
      'Ve aquí tus listas de AniList, MyAnimeList o Kitsu.';

  @override
  String get edit_metadata => 'Editar metadatos';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes',
      one: '1 fuente',
      zero: 'Sin fuentes',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Activado: el reproductor pensado para el mando de la TV. Desactivado: el reproductor original.';

  @override
  String get anime_only_beta_subtitle =>
      'Oculta manga y novelas en toda la app. Desactívalo para mostrarlo todo.';

  @override
  String download_queue_start_failed(String error) {
    return 'No se pudo iniciar la cola de descargas: $error';
  }

  @override
  String get group_interface => 'Interfaz';

  @override
  String get group_navigation => 'Navegación';

  @override
  String get tv_home_beta_subtitle =>
      'Un inicio de anime en filas (seguir viendo, nuevos episodios, categorías) en lugar de la cuadrícula';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Dirección opcional de FlareSolverr o Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Un endpoint de FlareSolverr o Byparr. Déjalo vacío para desactivarlo.';

  @override
  String get tap_zone_menu => 'Menú';

  @override
  String get tap_zone_previous => 'Anterior';

  @override
  String get tap_zone_next => 'Siguiente';

  @override
  String get back_to_series => 'Volver a la serie';

  @override
  String get keyboard_shortcuts => 'Atajos de teclado';

  @override
  String get shortcut_previous_page => 'Página anterior';

  @override
  String get shortcut_next_page => 'Página siguiente';

  @override
  String get shortcut_toggle_bars => 'Mostrar u ocultar las barras';

  @override
  String get shortcut_zoom_in => 'Acercar';

  @override
  String get shortcut_zoom_out => 'Alejar';

  @override
  String get shortcut_zoom_reset => 'Ajustar la página';

  @override
  String get shortcut_wheel_zoom => 'Zoom con el ratón';

  @override
  String get mouse_wheel => 'Rueda';

  @override
  String get shortcut_leave => 'Salir del lector';

  @override
  String get shortcut_show => 'Mostrar estos atajos';

  @override
  String get color_red => 'Rojo';

  @override
  String get color_blue => 'Azul';

  @override
  String get color_opacity => 'Opacidad';

  @override
  String get volume_keys_paging => 'Pasar páginas con los botones de volumen';

  @override
  String get volume_keys_paging_ios =>
      'El volumen se mantiene a la mitad mientras lees, para que funcionen ambos botones, y vuelve a como estaba al salir.';

  @override
  String get volume_keys_inverted => 'Invertir los botones de volumen';

  @override
  String get reader_orientation => 'Orientación de la pantalla';

  @override
  String get orientation_free => 'Seguir al dispositivo';

  @override
  String get orientation_portrait => 'Vertical';

  @override
  String get orientation_landscape => 'Horizontal';

  @override
  String get screen_brightness => 'Brillo de la pantalla';

  @override
  String get screen_brightness_system => 'Sigue al sistema';

  @override
  String get shortcut_play_pause => 'Reproducir o pausar';

  @override
  String shortcut_seek_back(int n) {
    return 'Retroceder $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Avanzar $n s';
  }

  @override
  String get shortcut_volume_up => 'Subir volumen';

  @override
  String get shortcut_volume_down => 'Bajar volumen';

  @override
  String get shortcut_mute => 'Silenciar o activar sonido';

  @override
  String shortcut_skip_intro(int n) {
    return 'Saltar la intro ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Fotograma anterior';

  @override
  String get shortcut_next_frame => 'Fotograma siguiente';

  @override
  String get shortcut_shaders => 'Shaders Anime4K';

  @override
  String get shortcut_shaders_off => 'Shaders desactivados';

  @override
  String get autoplay_next =>
      'Reproducir el siguiente episodio automáticamente';

  @override
  String get autoplay_next_file =>
      'Reproducir el siguiente archivo automáticamente';

  @override
  String get autoplay_next_file_info => 'En los audiolibros';

  @override
  String get next_file => 'Siguiente archivo';

  @override
  String get previous_file => 'Archivo anterior';

  @override
  String next_file_in(int seconds) {
    return 'Siguiente archivo en $seconds s';
  }

  @override
  String get stay_on_this_file => 'Seguir en este archivo';

  @override
  String get sleep_file_end => 'Fin del archivo';

  @override
  String get file_ended_early => 'El archivo ha terminado antes de tiempo';

  @override
  String get audio_track => 'Pista de audio';

  @override
  String track_number(int number) {
    return 'Pista $number';
  }

  @override
  String skip_time(String time) {
    return 'Saltar $time';
  }

  @override
  String get back_and_forward => 'Retroceder y avanzar';

  @override
  String cast_unplayable_file(String device) {
    return '$device no ha podido reproducir este archivo';
  }

  @override
  String cast_play_on(String device) {
    return 'Reproducir en $device';
  }

  @override
  String get subtitle_preview_sample => 'El viaje continúa.';

  @override
  String get text_style => 'Estilo';

  @override
  String get code_editor => 'Editor de código';

  @override
  String get code_view_code => 'Código';

  @override
  String get code_view_test => 'Probar';

  @override
  String get code_view_console => 'Consola';

  @override
  String get code_function => 'Función';

  @override
  String get code_page => 'Página';

  @override
  String get code_query => 'Búsqueda';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Ejecutar';

  @override
  String get code_executing => 'Ejecutando…';

  @override
  String get code_no_result => 'Aún no hay resultado';

  @override
  String get code_no_result_message =>
      'Ejecuta una función para ver lo que devuelve.';

  @override
  String get code_console => 'Consola';

  @override
  String get code_no_logs => 'Aún no hay registros';

  @override
  String get tv_empty_anime_library => 'Tu biblioteca de anime está vacía';

  @override
  String get tv_empty_anime_library_hint =>
      'Añade anime desde Explorar para llenar tu inicio';

  @override
  String get browse_anime => 'Explorar anime';

  @override
  String get no_episodes_yet => 'Aún no hay episodios';

  @override
  String get filler => 'Relleno';

  @override
  String get trailer => 'Tráiler';

  @override
  String get obsolete => 'Obsoleta';

  @override
  String get group_reading => 'Lectura';

  @override
  String get group_reading_watching => 'Lectura y visionado';

  @override
  String get novel_reader => 'Lector de novelas';

  @override
  String get all_languages => 'Todos los idiomas';

  @override
  String get read_count => 'Leídos';

  @override
  String get watched_count => 'Vistos';

  @override
  String get heard_count => 'Escuchado';

  @override
  String get unheard => 'Sin escuchar';

  @override
  String get source_code_error_title =>
      'El código de esta fuente no se ejecutó';

  @override
  String source_code_error_failed(String what) {
    return 'Falló $what: la pantalla usa un valor de reserva para que se pueda seguir';
  }

  @override
  String get copy_error => 'Copiar';

  @override
  String get error_copied => 'Error copiado';

  @override
  String get no_categories_yet => 'Aún no hay categorías';

  @override
  String get no_categories_yet_message =>
      'Agrupa tu biblioteca en categorías que tú mismo nombras y ordenas.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Cambia las teclas del lector y del reproductor';

  @override
  String get shortcut_reset_all => 'Restablecer todos los atajos';

  @override
  String get shortcut_press_key =>
      'Pulsa una tecla para sustituir las actuales…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Ya la usa: $action';
  }

  @override
  String get external_browser => 'Abrir enlaces externos con';

  @override
  String get system_default => 'Predeterminado del sistema';

  @override
  String get no_browsers_detected => 'No se detectaron navegadores';

  @override
  String get on_this_device => 'En este dispositivo';

  @override
  String get local_tracking => 'Seguimiento en este dispositivo';

  @override
  String get local_tracking_desc =>
      'Guarda aquí el estado, el progreso, la puntuación y las fechas de cada serie, sin cuenta. No se envía nada. Al desactivarlo se conserva lo guardado.';

  @override
  String get track_add_one => 'Uno más';

  @override
  String get track_change_match => 'Vincular otra entrada';

  @override
  String get track_remove => 'Dejar de seguir aquí';

  @override
  String get track_remove_local_msg =>
      'Su estado, progreso, puntuación y fechas se eliminarán de este dispositivo';

  @override
  String update_from_repo(String repo) {
    return 'De $repo';
  }

  @override
  String get update_from_other_repo => '¿Actualizar desde otro repositorio?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name se instaló desde $origin. La versión $version viene de $other: una vez instalada, $name recibirá sus actualizaciones de $other. Continúa solo si confías en ese repositorio.';
  }

  @override
  String get update_all_foreign =>
      'Algunas actualizaciones vienen de otro repositorio';

  @override
  String get update_all_foreign_msg =>
      'Una vez actualizadas, estas extensiones recibirán sus actualizaciones del nuevo repositorio. Inclúyelas solo si confías en él.';

  @override
  String get update_all_skip_foreign => 'Solo desde su propio repositorio';

  @override
  String get device_sync => 'Sincronizar entre tus dispositivos';

  @override
  String get device_sync_host_section => 'Este dispositivo como anfitrión';

  @override
  String get device_sync_host => 'Alojar la sincronización en este dispositivo';

  @override
  String get device_sync_host_info =>
      'Tus otros dispositivos se sincronizan con este a través de tu red local o Tailscale, de forma cifrada y solo una vez vinculados. Mantén la app abierta en este dispositivo para que puedan sincronizarse.';

  @override
  String device_sync_host_running(String port) {
    return 'Escuchando en el puerto $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'El puerto $taken está en uso, así que por ahora el anfitrión escucha en el $port. Los dispositivos vinculados volverán a encontrarlo cuando vuelva al $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'No se pudo iniciar el anfitrión: $error';
  }

  @override
  String get device_sync_add_device => 'Añadir un dispositivo';

  @override
  String get device_sync_paired_devices => 'Dispositivos vinculados';

  @override
  String get device_sync_no_paired => 'Aún no hay dispositivos vinculados';

  @override
  String device_sync_paired_on(String date) {
    return 'Vinculado el $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Este dispositivo deja de aceptarlo de inmediato. Podrá vincularse de nuevo más tarde con un nuevo código QR.';

  @override
  String get device_sync_join_section => 'Unirse a un anfitrión';

  @override
  String get device_sync_join_info =>
      'Vincúlate con el dispositivo que aloja la sincronización o con un servidor de sincronización propio. Un dispositivo muestra su código QR en Añadir un dispositivo.';

  @override
  String get device_sync_scan => 'Escanear el código QR del anfitrión';

  @override
  String get device_sync_paste => 'Pegar un enlace de vinculación';

  @override
  String get device_sync_link => 'Enlace de vinculación';

  @override
  String get device_sync_link_invalid => 'Esto no es un enlace de vinculación';

  @override
  String get device_sync_pair => 'Vincular';

  @override
  String get device_sync_link_title => '¿Vincular con este dispositivo?';

  @override
  String device_sync_link_message(String host) {
    return 'Tu biblioteca, tu historial y tus ajustes se compartirán con $host. Vincula solo con un dispositivo tuyo.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'La sincronización no funciona desde el $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, página $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, página $page de $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, leído';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, visto';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, siguiente: $next';
  }

  @override
  String n_new(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String next_named(String name) {
    return 'siguiente: $name';
  }

  @override
  String get upcoming => 'Próximamente';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get upcoming_episode => 'Episodio nuevo';

  @override
  String get upcoming_chapter => 'Capítulo nuevo';

  @override
  String release_out_not_at(String source) {
    return 'Ya salió, aún no está en $source';
  }

  @override
  String get release_looking => 'Buscando…';

  @override
  String get release_not_there => 'Todavía no está';

  @override
  String get release_there => 'Ya está';

  @override
  String get release_other_sources => 'Otras fuentes';

  @override
  String get release_no_other_source => 'Ninguna otra fuente lo tiene';

  @override
  String get nothing_upcoming => 'Aún no hay nada previsto';

  @override
  String get nothing_that_day => 'Nada este día';

  @override
  String get show_all_days => 'Mostrar todos los días';

  @override
  String get no_fixed_day => 'Sin día fijo';

  @override
  String get no_dates_known => 'Aún no se conocen fechas';

  @override
  String get around_this_day => 'hacia este día';

  @override
  String last_on(String date) {
    return 'el último, el $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first y $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n días aprox.',
      one: 'Cada día aprox.',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n semanas aprox.',
      one: 'Cada semana aprox.',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n meses aprox.',
      one: 'Cada mes aprox.',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Cuándo salen episodios nuevos';

  @override
  String get when_new_chapters => 'Cuándo salen capítulos nuevos';

  @override
  String get release_worked_out => 'Los calcula la app';

  @override
  String release_weekly(String day) {
    return 'cada $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days a las $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, según $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Según $source.';
  }

  @override
  String release_calendar(String name) {
    return 'el calendario de $name';
  }

  @override
  String release_next(String list) {
    return 'Próximos: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number el $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, según sus últimos $count episodios. $kept llegaron ese día';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, según sus últimos $count capítulos. $kept llegaron ese día';
  }

  @override
  String get release_chosen => 'Los días que yo elija';

  @override
  String get release_none => 'No saldrá nada más';

  @override
  String get release_none_info =>
      'Sale de Próximamente y ya no se buscan novedades';

  @override
  String get release_time => 'Hora';

  @override
  String get release_any_time => 'A cualquier hora';

  @override
  String get release_how_often => 'Frecuencia';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Cada $n semanas, el $day';
  }

  @override
  String release_every_month(int n) {
    return 'Cada mes, el día $n';
  }

  @override
  String release_about(String time) {
    return 'aprox. $time';
  }

  @override
  String get release_seems_over => 'No se espera nada más';

  @override
  String get device_sync_pairing =>
      'Vinculando… acepta este dispositivo en el anfitrión';

  @override
  String get device_sync_paired => 'Vinculado con el anfitrión';

  @override
  String get device_sync_wrong_code =>
      'Código incorrecto. Muestra un nuevo código QR en el anfitrión y vuelve a intentarlo.';

  @override
  String get device_sync_refused =>
      'El anfitrión rechazó este dispositivo o el código caducó.';

  @override
  String get device_sync_closed =>
      'El anfitrión no acepta dispositivos nuevos ahora. Muestra un nuevo código QR en el anfitrión y vuelve a intentarlo.';

  @override
  String get device_sync_closed_by_codes =>
      'La vinculación se cerró tras cinco códigos incorrectos.';

  @override
  String get device_sync_code_expired => 'Este código ha caducado.';

  @override
  String get device_sync_new_code => 'Nuevo código';

  @override
  String get device_sync_unreachable =>
      'No se pudo contactar con el anfitrión. Ambos dispositivos deben estar en la misma red.';

  @override
  String get device_sync_invite_info =>
      'En el otro dispositivo, abre Ajustes → Copias y sincronización → Sincronizar → Vincular con un dispositivo o servidor y escanea este código o pega el enlace. Sirve una vez, durante 5 minutos.';

  @override
  String get device_sync_copy_link => 'Copiar enlace';

  @override
  String get device_sync_link_copied => 'Enlace copiado';

  @override
  String get device_sync_no_network =>
      'Este dispositivo no está en una red local, así que ningún otro dispositivo puede contactarlo.';

  @override
  String get device_sync_allow_title => '¿Permitir este dispositivo?';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» quiere sincronizarse con este dispositivo. Permítelo solo si es tuyo.';
  }

  @override
  String get device_sync_allow => 'Permitir';

  @override
  String get device_sync_deny => 'Denegar';

  @override
  String get device_sync_switch_title =>
      '¿Cambiar con qué se sincroniza este dispositivo?';

  @override
  String device_sync_switch_message(String server) {
    return 'Este dispositivo deja de sincronizarse con $server. No se borra nada, ni aquí ni allí.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Sincronizado con el anfitrión en $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Sincronizado con el anfitrión de este dispositivo';

  @override
  String get device_sync_leave => 'Dejar de sincronizar con el anfitrión';

  @override
  String get stop_syncing => 'Dejar de sincronizar';

  @override
  String get device_sync_stop_host_title => '¿Dejar de alojar?';

  @override
  String get stop_hosting => 'Dejar de ser anfitrión';

  @override
  String get device_sync_stop_host_message =>
      'Tus otros dispositivos no podrán sincronizarse hasta que vuelva a activarse. Lo que el anfitrión guardó se queda en este dispositivo.';

  @override
  String get device_sync_scan_hint =>
      'Apunta la cámara al código QR del anfitrión';

  @override
  String get device_sync_no_camera => 'Aquí no se puede usar la cámara';

  @override
  String get device_sync_camera_off => 'El acceso a la cámara está desactivado';

  @override
  String sync_refused(String what) {
    return 'La sincronización se rechazó por $what. Actualiza Tabiyomi y el servidor de sincronización y vuelve a intentarlo.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Estos elementos son demasiado largos para sincronizarse y se omitieron: $items';
  }

  @override
  String get missing_chapters_title => 'Capítulos faltantes';

  @override
  String get missing_episodes_title => 'Episodios faltantes';

  @override
  String get missing_chapters_info =>
      'Ningún capítulo de esta serie lleva estos números. Puede que la fuente no los tenga o que los haya numerado de otra forma.';

  @override
  String get missing_episodes_info =>
      'Ningún episodio de esta serie lleva estos números. Puede que la fuente no los tenga o que los haya numerado de otra forma.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan los capítulos $numbers',
      one: 'Falta el capítulo $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'El siguiente capítulo es $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avisar de capítulos faltantes';

  @override
  String get warn_missing_chapters_subtitle =>
      'Antes de pasar al siguiente capítulo, indicar qué números de capítulo se salta.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'No se han podido cargar los comentarios. Toca para reintentar.';

  @override
  String get show_danmaku => 'Mostrar danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Comentarios flotantes de la fuente o de otros sitios';

  @override
  String get danmaku_outline => 'Contorno';

  @override
  String get danmaku_outline_none => 'Ninguno';

  @override
  String get danmaku_size => 'Tamaño';

  @override
  String get danmaku_area => 'Área';

  @override
  String get danmaku_density => 'Densidad';

  @override
  String get danmaku_hide_spam => 'Ocultar spam';

  @override
  String get danmaku_hide_types => 'Ocultar tipos de comentario';

  @override
  String get danmaku_scrolling => 'Desplazables';

  @override
  String get danmaku_top => 'Arriba';

  @override
  String get danmaku_bottom => 'Abajo';

  @override
  String get danmaku_repeats => 'Repetidos';

  @override
  String get include_danmaku => 'Incluir danmaku';

  @override
  String get downloading_file => 'Descargando el archivo…';

  @override
  String get file_not_downloaded =>
      'No se ha podido descargar el archivo. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String book_file_missing(String folder) {
    return 'El archivo no está en «$folder»: se ha movido, renombrado o eliminado.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Sus archivos no están en «$folder»: se han movido, renombrado o eliminado. Tu progreso se conserva.';
  }

  @override
  String get local_missing_badge => 'Falta';

  @override
  String get add_new_books_to => 'Añadir libros nuevos a';

  @override
  String get keep_books_downloaded_tip =>
      'Los libros de iCloud Drive pueden quitarse de este dispositivo para ahorrar espacio y volver a descargarse al abrirlos. Para tenerlos aquí, en Archivos mantén pulsada la carpeta y elige Mantener descargado.';

  @override
  String book_not_added(String folder) {
    return 'No se puede acceder a «$folder», así que no se ha añadido nada. Vuelve a elegir la carpeta en Ajustes, Descargas y almacenamiento.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'No está en este dispositivo: la carpeta «$folder» no está configurada aquí. Añade la carpeta que la contiene y se abrirá.';
  }

  @override
  String get book_still_downloading =>
      'iCloud aún está descargando el archivo. Inténtalo de nuevo en un momento.';

  @override
  String get local_icloud_download_failed =>
      'iCloud no ha podido descargar este libro. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String book_downloading(String name, String size) {
    return 'Descargando $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Descargando $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Los libros $format no son compatibles: $message';
  }

  @override
  String get set_up_folders => 'Configurar carpetas';

  @override
  String get repick_folder => 'Volver a elegir carpeta';

  @override
  String book_already_there(String names) {
    return 'Ya está en tu carpeta de libros: $names';
  }

  @override
  String get import_volumes_title => '¿Tomos de un mismo título?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Estos $count archivos parecen tomos de «$name». Añádelos como un solo título o déjalos como libros separados.';
  }

  @override
  String get import_volumes_one => 'Un título';

  @override
  String get import_volumes_separate => 'Libros separados';

  @override
  String delete_local_files_msg(String files) {
    return '$files se eliminará de su carpeta. Desaparecerá en todos los dispositivos que la compartan y no se puede deshacer.';
  }

  @override
  String get added_to_library => 'Añadido a la biblioteca';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros añadidos',
      one: '1 libro añadido',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Añadiendo $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'No se ha podido abrir $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'En el selector, entra en la carpeta que quieras y toca Abrir';

  @override
  String get folders_unavailable =>
      'En esta instalación no se pueden elegir carpetas';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Tu servicio de firma firmó Tabiyomi como $signed, pero el ID de la app es $bundle. iOS solo permite abrir carpetas y archivos en su sitio si ambos coinciden, así que aquí no se pueden elegir carpetas y falla abrir un libro con Tabiyomi desde Archivos. Guarda los libros en la carpeta de Tabiyomi (Archivos › En mi iPhone › Tabiyomi › local), que la app lee sola, o añádelos con Importar.';
  }

  @override
  String get show_in_files => 'Mostrar en Archivos';

  @override
  String get remove_from_library => 'Quitar de la biblioteca';

  @override
  String get delete_file_everywhere => 'Eliminar en todas partes';

  @override
  String local_files_not_deleted(String titles) {
    return 'No se han podido eliminar algunos archivos, así que estos siguen en la biblioteca: $titles';
  }

  @override
  String get keep_on_this_device => 'Mantener en este dispositivo';

  @override
  String get also_delete_downloads => 'Eliminar también sus descargas';

  @override
  String get backup_restored => 'Copia de seguridad restaurada';

  @override
  String get app_lock_turned_off_no_passcode =>
      'El bloqueo de la app está desactivado: este dispositivo ya no tiene código ni biometría para desbloquearla.';

  @override
  String get photos_access_denied =>
      'Tabiyomi no puede añadir a Fotos. Permítelo en Ajustes > Privacidad y seguridad > Fotos.';

  @override
  String get picture_not_saved => 'No se ha podido guardar la imagen';

  @override
  String get picture_not_available => 'La imagen aún no se ha cargado';

  @override
  String get downloads_stay_where_they_are =>
      'Las descargas hechas hasta ahora se quedan en su carpeta. La app las sigue encontrando y eliminando allí mientras exista. Las nuevas irán a la carpeta nueva.';

  @override
  String get mark_previous_as_read => 'Marcar anteriores como leídos';

  @override
  String get already_downloaded_or_queued => 'Ya descargado o en cola';

  @override
  String get no_unread_to_download => 'No hay nada sin leer que descargar';

  @override
  String get no_unwatched_to_download => 'No hay nada sin ver que descargar';

  @override
  String get no_chapters => 'No hay capítulos';

  @override
  String get no_episodes => 'No hay episodios';

  @override
  String get no_chapters_match_filters => 'Nada coincide con los filtros';

  @override
  String get clear_filters => 'Quitar filtros';

  @override
  String get pull_to_refresh_chapters =>
      'Desliza hacia abajo para volver a consultar la fuente.';

  @override
  String get device_sync_invite_failed =>
      'No se ha podido abrir la vinculación. Asegúrate de que este dispositivo es el anfitrión e inténtalo de nuevo.';

  @override
  String tracker_update_pending(String tracker) {
    return 'No se ha podido actualizar $tracker. Se volverá a enviar al abrir la app o al volver la conexión.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progreso aún sin enviar: se reenviará al abrir la app o al volver la conexión';

  @override
  String tracker_login_failed(String tracker) {
    return 'No se ha podido iniciar sesión en $tracker. Inténtalo de nuevo.';
  }

  @override
  String get shelf_search_results => 'Resultados de búsqueda';

  @override
  String get shelf_continue_watching_series => 'Seguir viendo series';

  @override
  String get shelf_continue_watching_movies => 'Seguir viendo películas';

  @override
  String get shelf_watchlist_series => 'Series por ver';

  @override
  String get shelf_watchlist_movies => 'Películas por ver';

  @override
  String get shelf_trending_series => 'Series en tendencia';

  @override
  String get shelf_trending_movies => 'Películas en tendencia';

  @override
  String get shelf_popular_series => 'Series populares';

  @override
  String get shelf_popular_movies => 'Películas populares';

  @override
  String get shelf_top_series => 'Mejores series de la historia';

  @override
  String get shelf_top_movies => 'Mejores películas de la historia';

  @override
  String get shelf_airing_series => 'Series en emisión';

  @override
  String get shelf_airing_anime => 'Anime en emisión';

  @override
  String get shelf_popular_anime => 'Anime popular';

  @override
  String get shelf_upcoming_anime => 'Próximos animes';

  @override
  String get shelf_latest_anime => 'Anime más reciente';

  @override
  String get shelf_best_rated_anime => 'Anime mejor valorado';

  @override
  String get shelf_trending_anime => 'Anime en tendencia';

  @override
  String get shelf_continue_reading => 'Seguir leyendo';

  @override
  String get shelf_popular_manga => 'Manga popular';

  @override
  String get shelf_top_manga => 'Mejores mangas';

  @override
  String get shelf_top_manhwa => 'Mejores manhwas';

  @override
  String get shelf_top_manhua => 'Mejores manhuas';

  @override
  String get shelf_upcoming_manga => 'Próximos mangas';

  @override
  String get shelf_trending_manga => 'Manga en tendencia';

  @override
  String get shelf_latest_manga => 'Manga más reciente';

  @override
  String get shelf_best_rated_manga => 'Manga mejor valorado';

  @override
  String get shelf_trending_novels => 'Novelas en tendencia';

  @override
  String get shelf_popular_novels => 'Novelas populares';

  @override
  String get shelf_best_rated => 'Mejor valoradas';

  @override
  String get shelf_most_read => 'Más leídas';

  @override
  String repositories_not_read(String names) {
    return 'No se han podido leer: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Extensiones actualizadas: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'No se han podido actualizar: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Desliza hacia abajo para volver a leer los repositorios.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Lee los repositorios al abrir la app. Desliza hacia abajo en la pestaña Extensiones para leerlos ahora.';

  @override
  String get android_proxy_description =>
      'Opcional: la dirección de un dispositivo con M-Extension-Server, para ejecutar en él extensiones de Mihon.';

  @override
  String get delete_cookies_message =>
      'Cerrará tu sesión en el sitio web de esta fuente dentro de la app.';

  @override
  String get uninstall_extension_detail =>
      'Se eliminan sus ajustes y sesiones. Los títulos de tu biblioteca se quedan.';

  @override
  String get needs_page_tap_zones =>
      'Activa «Tocar los lados pasa página» para usar esto.';

  @override
  String get auto_library_update_when =>
      'Busca capítulos nuevos en tu biblioteca al abrir la app o volver a ella, cuando ha pasado este tiempo. Nunca se ejecuta con la app cerrada.';

  @override
  String get user_agent_reset_hint =>
      'Déjalo vacío para volver al predeterminado.';

  @override
  String get paused => 'En pausa';

  @override
  String get queued => 'En cola';

  @override
  String get download_empty_chapter => 'La fuente ha enviado un capítulo vacío';

  @override
  String get drag_to_reorder => 'Arrastra para reordenar';

  @override
  String get bar_mark_read => 'Leído';

  @override
  String get bar_mark_unread => 'No leído';

  @override
  String get bar_mark_seen => 'Visto';

  @override
  String get bar_mark_unseen => 'No visto';

  @override
  String get bar_mark_previous => 'Anteriores';

  @override
  String get bar_unbookmark => 'Desmarcar';

  @override
  String get bar_buttons_title => 'Botones de la barra';

  @override
  String get bar_buttons_help =>
      'Arrastra para cambiar el orden. Lo desactivado queda en ⋮, arriba.';

  @override
  String get bar_buttons_help_player =>
      'Arrastra para cambiar el orden. Lo desactivado queda en Ajustes.';

  @override
  String get bar_buttons_help_remote =>
      'Usa las flechas para cambiar el orden. Lo desactivado queda en ⋮, arriba.';

  @override
  String get bar_names => 'Nombres bajo los botones';

  @override
  String get bar_names_info => 'En los lectores y el reproductor';

  @override
  String get bar_always_there => 'siempre visible';

  @override
  String get bar_pages => 'Páginas';

  @override
  String get bar_mode => 'Modo';

  @override
  String get bar_crop => 'Recortar';

  @override
  String get bar_double => 'Doble';

  @override
  String get bar_save_page => 'Guardar la página';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Leer de $group';
  }

  @override
  String get reader_read_copy => 'Leer la otra copia';

  @override
  String get delete_all_downloads => 'Eliminar todas las descargas';

  @override
  String get delete_all_downloads_message =>
      'Se eliminan de este dispositivo todos los capítulos y episodios descargados y se vacía la cola. Los títulos siguen en tu biblioteca.';

  @override
  String get downloads_deleted => 'Descargas eliminadas';

  @override
  String get local_folders_read => 'Carpetas locales leídas de nuevo';

  @override
  String local_folder_overlap(String name) {
    return 'Se solapa con $name, que ya está añadida.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Acceso a $name recuperado.';
  }

  @override
  String get local_folder_cant_reach => 'Sin acceso';

  @override
  String get local_folder_access_lost => 'Acceso perdido';

  @override
  String get local_folder_repick => 'Volver a elegir';

  @override
  String get local_folder_change_location => 'Cambiar ubicación';

  @override
  String get remove_local_folder => 'Quitar carpeta';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos quedan ocultos',
      one: '1 título queda oculto',
      zero: 'No se oculta ningún título',
    );
    return 'Tus archivos se quedan donde están. $_temp0 hasta que vuelvas a añadir la carpeta.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Todas';

  @override
  String get local_empty_no_folder => 'Aún no hay carpetas';

  @override
  String get local_empty_no_folder_msg =>
      'Añade una carpeta con tus libros, manga o anime, o abre un archivo desde Archivos.';

  @override
  String get local_empty_no_titles =>
      'No se ha encontrado nada en tus carpetas';

  @override
  String get local_formats_novel =>
      'Los libros se leen desde archivos EPUB, MOBI, AZW3, FB2 y TXT: uno suelto o una carpeta por título.';

  @override
  String get local_formats_novel_no_web =>
      'Los libros se leen desde archivos EPUB y TXT: uno suelto o una carpeta por título. MOBI, AZW3 y FB2 no son compatibles.';

  @override
  String get local_formats_manga =>
      'Cada título es una carpeta de capítulos: carpetas de imágenes o archivos CBZ, ZIP, CBT y TAR. Las imágenes son JPG, PNG y WebP.';

  @override
  String get local_formats_anime =>
      'Cada título es una carpeta de archivos de vídeo (MP4, MKV, MOV, AVI, FLV, WMV o MPEG) o de audio. Un audiolibro en un solo archivo (M4B, MP3, M4A, AAC, OGG, Opus o FLAC) también puede ir suelto.';

  @override
  String get local_book_in_icloud =>
      'Este libro sigue en iCloud y aún no está en este dispositivo.';

  @override
  String get local_book_in_icloud_short => 'En iCloud';

  @override
  String get local_book_cant_read => 'No se puede leer';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'No se ha podido leer $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders carpetas',
      one: '1 carpeta',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String get local_source_empty => 'Aún no se ha encontrado nada';

  @override
  String get local_title_gone => 'Ese título ya no está en tus carpetas.';

  @override
  String local_folder_name_used(String name) {
    return 'Ya hay una carpeta llamada $name.';
  }

  @override
  String get local_folder_name_invalid => 'El nombre no puede contener / ni \\';

  @override
  String get details => 'Detalles';

  @override
  String get sync_pair_again =>
      'El anfitrión ya no reconoce este dispositivo. Vuelve a vincularlo en Ajustes > Copias y sincronización.';

  @override
  String get book_copy => 'Copiar';

  @override
  String get book_highlight => 'Resaltar';

  @override
  String get book_note => 'Nota';

  @override
  String get book_go_to_note => 'Ir a la nota';

  @override
  String get book_copied => 'Copiado';

  @override
  String get book_lookup_copy_text => 'Copiar el texto seleccionado';

  @override
  String book_cannot_open(String message) {
    return 'No se puede abrir este libro: $message';
  }

  @override
  String get book_cannot_open_now =>
      'No se puede abrir este libro ahora mismo.';

  @override
  String get book_format_not_supported =>
      'El lector de este dispositivo solo abre libros EPUB y TXT. Convierte este libro a EPUB para leerlo aquí.';

  @override
  String get book_back => 'Atrás';

  @override
  String book_back_to_page(String page) {
    return 'Volver a la página $page';
  }

  @override
  String get book_back_to_timer => 'Volver adonde empezó el temporizador';

  @override
  String get bar_listen => 'Escuchar';

  @override
  String get bar_rotate => 'Girar';

  @override
  String get bar_scroll => 'Desplazar';

  @override
  String book_page(String page) {
    return 'Página $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Cap. $number';
  }

  @override
  String get book_contents => 'Índice';

  @override
  String get book_bookmarks => 'Marcadores';

  @override
  String get book_highlights => 'Destacados';

  @override
  String get book_look => 'Temas y ajustes';

  @override
  String book_page_of(String current, String total) {
    return '$current de $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Capítulo $current de $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count min para acabar el capítulo';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count páginas del capítulo',
      one: 'Queda 1 página del capítulo',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time para acabar el libro';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Mostrar otro progreso';

  @override
  String get book_highlight_deleted => 'Destacado eliminado';

  @override
  String get book_bookmark_removed => 'Marcador eliminado';

  @override
  String get book_incognito_not_saved =>
      'Incógnito: los destacados y las notas no se guardan.';

  @override
  String get book_underline => 'Subrayar';

  @override
  String get book_color_yellow => 'Amarillo';

  @override
  String get book_color_green => 'Verde';

  @override
  String get book_color_blue => 'Azul';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Morado';

  @override
  String get book_search_previous => 'Resultado anterior';

  @override
  String get book_search_next => 'Resultado siguiente';

  @override
  String book_search_position(int current, int total) {
    return '$current de $total';
  }

  @override
  String get book_settings_reset => 'Ajustes restablecidos';

  @override
  String get vocabulary_no_match => 'Ninguna palabra guardada coincide';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras eliminadas',
      one: 'Palabra eliminada',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exportar';

  @override
  String get book_no_bookmarks =>
      'Aún no hay marcadores. Toca el marcador de arriba para marcar una página.';

  @override
  String get book_no_highlights =>
      'Aún no hay destacados. Selecciona texto para resaltarlo o añadir una nota.';

  @override
  String get book_search_hint => 'Buscar en este libro';

  @override
  String book_go_to_page(String page) {
    return 'Ir a la página $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Ir al capítulo $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Diccionario de iOS';

  @override
  String get book_translate_into => 'Traducir al';

  @override
  String get book_second_language => 'Segundo idioma';

  @override
  String book_second_language_for(String language) {
    return 'Para texto que ya está en $language';
  }

  @override
  String get book_lookup => 'Buscar';

  @override
  String get book_device_language => 'Idioma del dispositivo';

  @override
  String get book_lookup_speak => 'Pronunciar';

  @override
  String get book_lookup_save => 'Guardar en Vocabulario';

  @override
  String get book_lookup_saved => 'Guardada en Vocabulario';

  @override
  String get book_lookup_known => 'Ya estaba guardada';

  @override
  String get book_lookup_saved_empty => 'Guardada sin significado';

  @override
  String get book_lookup_removed => 'Eliminada de Vocabulario';

  @override
  String get book_lookup_try_part => 'Buscar una parte:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Traducir $languages requiere descargar algo una vez; después funciona sin conexión.';
  }

  @override
  String get book_lookup_download => 'Descargar';

  @override
  String book_lookup_downloading(String languages) {
    return 'Preparando $languages para traducir en este dispositivo';
  }

  @override
  String book_lookup_same(String language) {
    return 'Ya está en $language. Elige un segundo idioma al que traducirlo.';
  }

  @override
  String get book_lookup_search_languages => 'Buscar idiomas';

  @override
  String get book_lookup_on_device => 'En este dispositivo';

  @override
  String get book_lookup_recent => 'Recientes';

  @override
  String get book_lookup_all => 'Todos los idiomas';

  @override
  String get book_chapter_slow =>
      'Este capítulo está tardando demasiado en cargarse.';

  @override
  String get book_lookup_instant =>
      'Abrir la ficha al mantener pulsada una palabra';

  @override
  String get book_lookup_edge => 'Posición de la ficha';

  @override
  String get book_lookup_auto => 'Automática';

  @override
  String get book_lookup_top => 'Arriba';

  @override
  String get book_lookup_bottom => 'Abajo';

  @override
  String get book_lookup_to_top => 'Mover la ficha arriba';

  @override
  String get book_lookup_to_bottom => 'Mover la ficha abajo';

  @override
  String get book_lookup_in_sentence => 'En esta frase';

  @override
  String get book_lookup_ask_meaning => 'Preguntar a la IA qué significa aquí';

  @override
  String get book_lookup_find => 'Buscar en este libro';

  @override
  String get book_lookup_remove => 'Eliminar de Vocabulario';

  @override
  String get book_translate => 'Traducir';

  @override
  String get book_dictionary => 'Diccionario';

  @override
  String get book_translator => 'Traductor';

  @override
  String get book_lookup_translation => 'Traducción';

  @override
  String get book_lookup_back => 'Atrás';

  @override
  String get book_pronunciation => 'Pronunciación';

  @override
  String book_lookup_similar(String words) {
    return 'Similares: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Ningún diccionario tiene «$word».';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'No hay entrada para «$word» en $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'No se ha podido conectar con $dictionary. Comprueba tu conexión.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary ha rechazado la solicitud.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary ha respondido, pero no se ha podido leer la respuesta.';
  }

  @override
  String get book_offline_missing =>
      'El diccionario sin conexión aún no está en este dispositivo.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Buscar $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name necesita tu clave: añádela en Traductor, en los ajustes de búsqueda.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name ha rechazado la clave$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: demasiadas solicitudes o cuota agotada$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'No se ha podido conectar con $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name no ha respondido a tiempo.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name no puede traducir $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name no ha podido traducir esto$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Probar $name';
  }

  @override
  String get book_lookup_not_saved => 'No se ha podido guardar la palabra.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge inglés–chino';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingüe';

  @override
  String get book_dictionary_about_bing => 'Bilingüe, con ejemplos';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingüe, para estudiantes';

  @override
  String get book_dictionary_about_offline => 'Sin conexión, bilingüe';

  @override
  String get book_dictionary_about_cambridge => 'Para estudiantes, con niveles';

  @override
  String get book_dictionary_about_oxford => 'Para estudiantes';

  @override
  String get book_dictionary_about_longman => 'Para estudiantes';

  @override
  String get book_dictionary_about_google => 'Definiciones breves y sinónimos';

  @override
  String get book_dictionary_about_vocabulary =>
      'Explicado con palabras sencillas';

  @override
  String get book_dictionary_en => 'Diccionario para inglés';

  @override
  String get book_dictionary_zh => 'Diccionario para chino';

  @override
  String get book_dictionaries => 'Diccionarios';

  @override
  String get book_dictionary_other => 'Diccionario para otros idiomas';

  @override
  String get book_dictionaries_order_note =>
      'Responde el primero que esté activado. Si no tiene entrada o no hay conexión con él, lo sustituyen los demás, en este orden.';

  @override
  String get book_offline_state_missing => 'No descargado';

  @override
  String get book_lookup_card_settings => 'La ficha';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'No está en $dictionary. De $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why De $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Sin respuesta de $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Todos los diccionarios para esta palabra están desactivados.';

  @override
  String get book_lookup_did_you_mean => 'Quizás quisiste decir:';

  @override
  String get book_dictionary_about_apple =>
      'De Apple, se activa en Ajustes de iOS';

  @override
  String get book_dictionary_about_guifan => 'Chino estándar, con inglés';

  @override
  String get book_dictionary_about_moedict =>
      'De Taiwán, también palabras antiguas';

  @override
  String get book_dictionary_about_hanying => 'Bilingüe';

  @override
  String get book_dictionary_about_cedict =>
      'Sin conexión, bilingüe · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enciclopedia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratis, muchos idiomas';

  @override
  String get book_lookup_google => 'Buscar en Google';

  @override
  String get book_translator_apple => 'Traductor de Apple';

  @override
  String get book_translator_ai => 'Modelo de IA';

  @override
  String get book_translator_about_google => 'Gratis, sin clave';

  @override
  String get book_translator_about_apple =>
      'En este iPhone: el texto no sale de él';

  @override
  String get book_translator_about_deepl =>
      'Tu clave de API de DeepL; el plan gratuito ofrece 500.000 caracteres al mes';

  @override
  String get book_translator_about_azure =>
      'Tu clave de Azure Translator; el nivel gratuito ofrece 2 millones de caracteres al mes';

  @override
  String get book_translator_about_ai =>
      'El servicio que usa Preguntar a la IA; también dice qué significa aquí la palabra';

  @override
  String get book_translator_key => 'Clave';

  @override
  String get book_translator_region => 'Región';

  @override
  String get book_translator_url => 'Dirección de la API';

  @override
  String get book_translator_model => 'Modelo';

  @override
  String get book_translator_keys_stay =>
      'Las claves se quedan en el almacenamiento seguro del dispositivo. No se sincronizan, y solo puede incluirlas una copia protegida con contraseña.';

  @override
  String get book_translator_show_key => 'Mostrar clave';

  @override
  String get book_translator_hide_key => 'Ocultar clave';

  @override
  String get book_translator_key_failed =>
      'No se ha podido guardar la clave en este dispositivo. Funcionará hasta que se cierre la app.';

  @override
  String get book_form_possessive => 'posesivo';

  @override
  String get book_form_plural => 'plural';

  @override
  String get book_form_past => 'pasado';

  @override
  String get book_form_past_participle => 'participio pasado';

  @override
  String get book_form_ing => 'participio presente';

  @override
  String get book_form_third => 'tercera persona del singular';

  @override
  String get book_form_comparative => 'comparativo';

  @override
  String get book_form_superlative => 'superlativo';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds de $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Una forma de $base';
  }

  @override
  String get book_lookup_more => 'Más';

  @override
  String get book_lookup_less => 'Menos';

  @override
  String get book_offline_dictionary => 'Diccionario sin conexión';

  @override
  String book_offline_delete_msg(String size) {
    return '¿Eliminar el diccionario sin conexión? Para usarlo habrá que descargarlo de nuevo ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'No se ha podido eliminar el diccionario.';

  @override
  String book_offline_download(String size) {
    return 'Descargar ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Descargando… $percent%';
  }

  @override
  String get book_offline_failed => 'No se ha podido descargar el diccionario.';

  @override
  String get book_auto_slower => 'Más lento';

  @override
  String get book_auto_faster => 'Más rápido';

  @override
  String book_auto_wpm(int words) {
    return '$words ppm';
  }

  @override
  String get book_translate_paragraphs => 'Traducción bajo los párrafos';

  @override
  String get book_translate_paragraphs_about =>
      'Con el traductor elegido para buscar palabras';

  @override
  String get book_search_all_chapters => 'Buscar en todos los capítulos';

  @override
  String get book_search_opened_only =>
      'Solo se buscó en los capítulos descargados o ya abiertos; los demás se obtienen de la fuente';

  @override
  String get book_pictures => 'Imágenes';

  @override
  String book_picture_number(int number) {
    return 'Imagen $number';
  }

  @override
  String get book_no_pictures => 'Este libro no tiene imágenes.';

  @override
  String get book_no_pictures_opened =>
      'No hay imágenes en los capítulos abiertos hasta ahora.';

  @override
  String get book_pictures_all_chapters => 'Mirar en todos los capítulos';

  @override
  String get book_pictures_opened_only =>
      'Solo se han mirado los capítulos abiertos hasta ahora; el resto se pide a la fuente';

  @override
  String get book_show_in_book => 'Ver en el libro';

  @override
  String get vocabulary => 'Vocabulario';

  @override
  String get vocabulary_empty =>
      'Aquí aparecen las palabras que guardes desde la ficha de un libro.';

  @override
  String get vocabulary_go_to_place => 'Ir al pasaje';

  @override
  String get vocabulary_book_gone => 'Ese libro ya no está en tu biblioteca.';

  @override
  String get vocabulary_all_books => 'Todos los libros';

  @override
  String get vocabulary_review => 'Repasar';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras hoy',
      one: '1 palabra hoy',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nada pendiente';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nada pendiente · próximo repaso: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Próximo repaso: $when';
  }

  @override
  String get vocabulary_when_later => 'hoy más tarde';

  @override
  String get vocabulary_when_tomorrow => 'mañana';

  @override
  String vocabulary_when_day(String day) {
    return 'el $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count hoy',
      one: 'Queda 1 hoy',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Mostrar la respuesta';

  @override
  String get review_again => 'Otra vez';

  @override
  String get review_hard => 'Difícil';

  @override
  String get review_good => 'Bien';

  @override
  String get review_easy => 'Fácil';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Listo por hoy';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras repasadas',
      one: '1 palabra repasada',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Diez más';

  @override
  String get anki_add => 'Añadir a Anki';

  @override
  String get anki_export => 'Exportar para Anki';

  @override
  String get anki_added => 'Añadida a Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count palabras nuevas',
      one: 'Enviar 1 palabra nueva',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras enviadas a Anki',
      one: '1 palabra enviada a Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Actualizada en Anki';

  @override
  String get anki_connect_missing =>
      'Abre Anki con el complemento AnkiConnect para añadir tarjetas.';

  @override
  String get anki_mobile_missing => 'Instala AnkiMobile para añadir tarjetas.';

  @override
  String anki_failed(String error) {
    return 'Anki no ha aceptado la tarjeta: $error';
  }

  @override
  String get anki_settings => 'Tarjetas de Anki';

  @override
  String get anki_button => 'Tarjeta con un toque';

  @override
  String get anki_button_info =>
      'Un botón en la tarjeta de la palabra la añade a Anki al momento';

  @override
  String get anki_word_audio => 'Audio de la palabra';

  @override
  String get anki_picture => 'Imagen';

  @override
  String get anki_deck => 'Mazo';

  @override
  String get anki_note_type => 'Tipo de nota';

  @override
  String get anki_front_field => 'Campo del anverso';

  @override
  String get anki_back_field => 'Campo del reverso';

  @override
  String get anki_profile => 'Perfil de AnkiMobile (opcional)';

  @override
  String local_scan_failed(String error) {
    return 'No se ha podido leer tu carpeta de libros: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'No se ha podido guardar tu biblioteca: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count libros siguen en iCloud: sus capítulos llegan con Wi-Fi o al abrirlos',
      one: '1 libro sigue en iCloud: sus capítulos llegan con Wi-Fi o al abrirlo',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'No se ha podido leer $names: está dañado o protegido con DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'No se ha podido abrir $names: puede que la carpeta se haya movido o que ya no haya acceso a su unidad o a iCloud';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'No se puede abrir $names: ya no se puede acceder a la carpeta. Vuelve a elegirla.';
  }

  @override
  String get book_note_hint => 'Añadir una nota';

  @override
  String get book_finished => 'Has llegado al final';

  @override
  String book_next(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get book_theme_auto => 'Automático';

  @override
  String get book_theme_white => 'Blanco';

  @override
  String get book_theme_paper => 'Papel';

  @override
  String get book_theme_calm => 'Calma';

  @override
  String get book_theme_focus => 'Concentración';

  @override
  String get book_theme_quiet => 'Silencio';

  @override
  String get book_theme_night => 'Noche';

  @override
  String get book_theme_custom => 'Personalizado';

  @override
  String get book_font => 'Fuente';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Fuente para libros en chino';

  @override
  String book_font_delete_msg(String size) {
    return '¿Eliminar esta fuente? Para usarla habrá que descargarla de nuevo ($size).';
  }

  @override
  String get book_font_failed => 'No se ha podido descargar la fuente.';

  @override
  String get book_view => 'Vista';

  @override
  String get book_view_books => 'Vista de libros';

  @override
  String get book_view_web => 'Vista de novelas web';

  @override
  String get book_view_pages => 'Páginas';

  @override
  String get book_view_scroll => 'Desplazamiento';

  @override
  String get book_stop_at_chapter_ends => 'Parar al final del capítulo';

  @override
  String get book_page_turn => 'Paso de página';

  @override
  String get book_turn_slide => 'Deslizar';

  @override
  String get book_turn_curl => 'Curvar';

  @override
  String get book_turn_fade => 'Fundido';

  @override
  String get book_turn_none => 'Ninguno';

  @override
  String get book_two_pages => 'Dos páginas si hay anchura';

  @override
  String get book_taps => 'Toques';

  @override
  String get book_taps_margins => 'Márgenes pasan';

  @override
  String get book_taps_forward => 'Ambos avanzan';

  @override
  String get book_taps_none => 'Solo controles';

  @override
  String get book_layout => 'Diseño';

  @override
  String get book_line_spacing => 'Interlineado';

  @override
  String get book_as_book => 'Del libro';

  @override
  String get book_margins => 'Márgenes';

  @override
  String get book_line_length => 'Longitud de línea';

  @override
  String get book_character_spacing => 'Espacio entre letras';

  @override
  String get book_word_spacing => 'Espacio entre palabras';

  @override
  String get book_paragraphs => 'Párrafos';

  @override
  String get book_paragraphs_indent => 'Con sangría';

  @override
  String get book_paragraphs_spaced => 'Separados';

  @override
  String get book_justify => 'Justificar texto';

  @override
  String get book_hyphenate => 'Partir palabras';

  @override
  String get book_bold => 'Texto en negrita';

  @override
  String get book_publisher_styles => 'Diseño del libro';

  @override
  String get book_horizontal_text => 'Texto horizontal';

  @override
  String get book_vertical_text => 'Escritura vertical';

  @override
  String get book_marks => 'Marcas';

  @override
  String get book_no_marks =>
      'Aún no hay nada marcado. Toca el marcador de arriba o selecciona texto para resaltarlo.';

  @override
  String get book_no_notes =>
      'Aún no hay notas. Selecciona texto para añadir una.';

  @override
  String book_note_line(String note) {
    return 'Nota: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'página $page de $total';
  }

  @override
  String get book_other_buttons => 'Otros botones';

  @override
  String get book_jump_title => 'Ir a';

  @override
  String get book_jump_page => 'Página';

  @override
  String get book_jump_chapter => 'Capítulo';

  @override
  String get book_jump_percent => 'Porcentaje';

  @override
  String get book_line_guide => 'Guía de línea';

  @override
  String get book_status_line => 'Línea de estado';

  @override
  String get book_show_page => 'Número de página';

  @override
  String get book_show_place => 'Número de página o capítulo';

  @override
  String get book_show_pages_left => 'Páginas restantes del capítulo';

  @override
  String get book_show_time_left => 'Tiempo restante del capítulo';

  @override
  String get book_show_percent => 'Porcentaje del libro';

  @override
  String get book_read_aloud => 'Leer en voz alta';

  @override
  String get book_nothing_to_read => 'Aquí no hay nada que leer en voz alta';

  @override
  String get book_sleep_timer => 'Temporizador';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fin del capítulo';

  @override
  String get sleep_episode_end => 'Fin del episodio';

  @override
  String get sleep_timer_paused => 'Pausado por el temporizador';

  @override
  String sleep_timer_again(String length) {
    return 'Temporizador reiniciado: $length';
  }

  @override
  String get sleep_time_left => 'Tiempo restante';

  @override
  String get sleep_set_for => 'Programado';

  @override
  String get sleep_stops_at => 'Se detiene a las';

  @override
  String sleep_stops_at_time(String time) {
    return 'Se detiene a las $time';
  }

  @override
  String get sleep_or_at_end => 'O detener al final';

  @override
  String get sleep_this_chapter => 'de este capítulo';

  @override
  String get sleep_this_file => 'de este archivo';

  @override
  String get sleep_this_episode => 'de este episodio';

  @override
  String get sleep_the_book => 'del libro';

  @override
  String get sleep_whole_book => 'todo el libro';

  @override
  String sleep_in(String time) {
    return 'en $time';
  }

  @override
  String get tts_back_to_voice => 'Volver a lo que se está leyendo';

  @override
  String get tts_voice_automatic => 'Automática';

  @override
  String get tts_voice_system => 'La voz del sistema';

  @override
  String get book_voice => 'Voz';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Mejorada';

  @override
  String get book_voice_download => 'Conseguir una voz de Apple mejor';

  @override
  String get book_voice_download_how =>
      'Sal de Tabiyomi y abre Ajustes de iOS (el engranaje gris), después Accesibilidad › Leer y pronunciar › Voces. Elige el idioma y descarga una voz marcada como Mejorada o Premium. Luego aparecerá aquí.';

  @override
  String get speech_rules => 'Reglas de pronunciación';

  @override
  String get speech_rules_empty =>
      'Una regla sustituye un nombre, palabra o lectura por cómo debe sonar, antes de que lo lea cualquier voz.';

  @override
  String get speech_rule_add => 'Añadir regla';

  @override
  String get speech_rule_edit => 'Editar regla';

  @override
  String get speech_rule_find => 'Buscar';

  @override
  String get speech_rule_replace => 'Decir en su lugar';

  @override
  String get speech_rule_regex => 'Expresión regular';

  @override
  String get speech_rule_sample => 'Frase de ejemplo';

  @override
  String get speech_rule_silent => 'No se pronuncia';

  @override
  String speech_rule_sounds(String text) {
    return 'Se pronuncia: $text';
  }

  @override
  String get speech_rule_deleted => 'Regla eliminada';

  @override
  String get removed_from_library => 'Quitado de la biblioteca';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos quitados de la biblioteca',
      one: '1 título quitado de la biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Quitado de la biblioteca, archivos importados incluidos';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como leídos',
      one: '1 título marcado como leído',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como no leídos',
      one: '1 título marcado como no leído',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Aún no hay nada en esta categoría';

  @override
  String get empty_category_hint =>
      'Mantén pulsado un título en la biblioteca para seleccionarlo y asigna sus categorías.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos nuevos en $_temp0',
      one: '1 capítulo nuevo',
      zero: 'No hay capítulos nuevos',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters episodios nuevos en $_temp0',
      one: '1 episodio nuevo',
      zero: 'No hay episodios nuevos',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos omitidos según tus ajustes de actualización',
      one: '1 título omitido según tus ajustes de actualización',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Errores de actualización borrados';

  @override
  String get scale_type_fill_screen => 'Llenar pantalla';

  @override
  String get scale_type_shrink => 'Solo reducir';

  @override
  String get danmaku_outline_thin => 'Fino';

  @override
  String get danmaku_outline_thick => 'Grueso';

  @override
  String get danmaku_no_outline => 'Sin contorno';

  @override
  String get player_finding_video => 'Buscando el vídeo';

  @override
  String get player_other_servers => 'Probar otro servidor';

  @override
  String get player_release_to_cancel => 'Suelta para cancelar';

  @override
  String get player_video_failed => 'Este vídeo no se ha cargado';

  @override
  String player_video_failed_from(String source) {
    return 'El vídeo de $source no se ha cargado';
  }

  @override
  String get danmaku_no_limit => 'Sin límite';

  @override
  String get danmaku_white => 'Todos en blanco';

  @override
  String get reload_chapter => 'Recargar capítulo';

  @override
  String get downloads_disk_full =>
      'No hay suficiente espacio. Las descargas están en pausa.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos en cola. Las descargas están en pausa.',
      one: '1 capítulo en cola. Las descargas están en pausa.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios en cola. Las descargas están en pausa.',
      one: '1 episodio en cola. Las descargas están en pausa.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Última copia';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novelas',
      one: '1 novela',
    );
    return '$manga manga, $anime anime y $_temp0 en tu biblioteca ahora.';
  }

  @override
  String get device_sync_leave_message =>
      'No se elimina nada, ni aquí ni allí. Lo que elimines aquí entretanto volverá si este dispositivo se une de nuevo.';

  @override
  String get sync_between_devices => 'Entre tus dispositivos';

  @override
  String get sync_through_storage => 'Con un almacenamiento tuyo';

  @override
  String get sync_pair_with => 'Vincular con un dispositivo o servidor';

  @override
  String get sync_pair_with_summary => 'Escanea su código o pega su enlace';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'Dejar que otros se vinculen con este $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Guarda la biblioteca mientras la app está abierta';

  @override
  String get webdav_summary => 'Nextcloud, un NAS, tu propio servidor';

  @override
  String get webdav_address => 'Dirección';

  @override
  String get webdav_address_invalid => 'Esto no es una dirección';

  @override
  String get webdav_change => 'Cambiar la dirección';

  @override
  String get webdav_connect => 'Conectar';

  @override
  String sync_with_name(String name) {
    return 'Con $name';
  }

  @override
  String get sync_other_way => 'Sincronizar de otra forma';

  @override
  String get sync_stop_storage_message =>
      'No se borra nada, ni aquí ni en el almacenamiento.';

  @override
  String get storage_away => 'No se puede acceder al almacenamiento';

  @override
  String get storage_away_help => 'Comprueba la conexión y la dirección.';

  @override
  String get storage_certificate =>
      'Este dispositivo no confía en su certificado.';

  @override
  String get storage_sign_in => 'Nombre o contraseña incorrectos.';

  @override
  String get storage_forbidden => 'Esta cuenta no puede guardar archivos ahí.';

  @override
  String get storage_not_found => 'No hay nada en esta dirección.';

  @override
  String get storage_not_webdav => 'Esta dirección no responde como WebDAV.';

  @override
  String get storage_conflict =>
      'El almacenamiento no pudo dejar ahí el archivo. Comprueba la dirección.';

  @override
  String get storage_locked =>
      'Un archivo del almacenamiento está bloqueado. Inténtalo más tarde.';

  @override
  String get storage_full => 'El almacenamiento está lleno.';

  @override
  String get storage_other => 'El almacenamiento respondió con un error.';

  @override
  String storage_file_damaged(String device) {
    return 'Un archivo de $device en el almacenamiento está dañado y se ha omitido.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device tiene un Tabiyomi más nuevo. Actualiza este para recibir lo que envía.';
  }

  @override
  String get storage_device_unnamed => 'Otro dispositivo';

  @override
  String get storage_devices_none =>
      'Ningún dispositivo se ha sincronizado aquí todavía';

  @override
  String get storage_forget_message =>
      'Sus archivos se quitan del almacenamiento. Lo que sincronizó se queda en tus dispositivos.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'Tus otros dispositivos adoptan la biblioteca de este $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recibe todo de tus otros dispositivos';
  }

  @override
  String get sync_upload_storage_info =>
      'Los datos de este dispositivo sobrescribirán los de los otros en lo que también tengan. Allí no se borra nada.';

  @override
  String get sync_download_storage_info =>
      'Trae todo desde el almacenamiento. En este dispositivo no se borra nada.';

  @override
  String get storage_forget_unnamed => '¿Quitar el otro dispositivo?';

  @override
  String get download_video_quality => 'Calidad de vídeo';

  @override
  String get download_video_quality_subtitle =>
      'Qué vídeo se descarga de un episodio cuando la fuente ofrece varios.';

  @override
  String get download_video_first => 'El primero de la fuente';

  @override
  String get download_video_best => 'La mejor';

  @override
  String get download_video_smallest => 'La más ligera';

  @override
  String get keep_screen_on_while_downloading =>
      'Pantalla encendida al descargar';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Desde iOS 26, las descargas que inicias continúan con la pantalla bloqueada; las demás se detienen poco después';

  @override
  String get default_category => 'Categoría predeterminada';

  @override
  String get default_category_description =>
      'Adónde va un título al añadirlo a la biblioteca';

  @override
  String get default_category_ask => 'Preguntar siempre';

  @override
  String get default_category_none => 'Sin categoría';

  @override
  String added_to_category(String name) {
    return 'Añadido a $name';
  }

  @override
  String get change => 'Cambiar';

  @override
  String get mark_all_as_read => 'Marcar todo como leído';

  @override
  String get marked_as_read => 'Marcado como leído';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Combina esta copia con tu biblioteca o sustituye tus $_temp0 por ella.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Elimina tus $_temp0 y pone en su lugar los de esta copia. Todo lo demás queda como está.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Listo para reemplazar tus $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Se eliminan tus $_temp0 ($currentCount series) y se sustituyen por $backupCount series de esta copia. Todo lo demás queda como está, libros locales incluidos. Solo se puede deshacer revirtiendo.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Se han reemplazado tus $_temp0 por los de la copia. Series: $count.';
  }

  @override
  String get skip_intro_length => 'Duración del salto';

  @override
  String get danmaku_delay => 'Retraso de comentarios';

  @override
  String get danmaku_delay_hint =>
      'Para comentarios que llegan antes (+) o después (-) de tiempo. Se guarda para esta serie.';

  @override
  String get fullscreen_phone_info =>
      'Oculta el reloj y la batería mientras lees.';

  @override
  String get restore_kotatsu_warning =>
      'Sustituye tus mangas y sus categorías por los de la copia. El anime, las novelas y los libros locales se quedan. No se trasladan los capítulos ni el progreso de lectura.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes no están instaladas: $names',
      one: '1 fuente no está instalada: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Preguntar a la IA';

  @override
  String get ask_grammar => 'Gramática';

  @override
  String get ask_simpler => 'Más sencillo';

  @override
  String get ask_background => 'Contexto';

  @override
  String get ask_field_hint => 'Haz tu propia pregunta';

  @override
  String get ask_send => 'Enviar';

  @override
  String get ask_stop => 'Detener';

  @override
  String get ask_thinking => 'Pensando…';

  @override
  String ask_asking(String service) {
    return 'Preguntando a $service…';
  }

  @override
  String get ask_this_iphone => 'Este iPhone';

  @override
  String get ask_my_computer => 'Mi ordenador';

  @override
  String get ask_other_address => 'Otra dirección';

  @override
  String ask_stood_in(String problem) {
    return '$problem Ha respondido este iPhone.';
  }

  @override
  String get ask_settings => 'Ajustes de Preguntar a la IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service aún no tiene clave.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service necesita una dirección y un modelo.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service no ha aceptado la clave.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'La cuenta de $service no tiene saldo.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service ha alcanzado su límite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count tokens por minuto',
      'tokens_day': '$count tokens al día',
      'requests_day': '$count solicitudes al día',
      'other': '$count solicitudes por minuto',
    });
    return '$service permite a este modelo $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Sigue solo en $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Inténtalo de nuevo en $time.';
  }

  @override
  String get ask_limit_try_later => 'Inténtalo de nuevo más tarde.';

  @override
  String get ask_other_model => 'Otro modelo';

  @override
  String get ask_other_translator => 'Otro traductor';

  @override
  String ask_fail_network(String service) {
    return 'No se puede conectar con $service. Comprueba la conexión.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service ha tardado demasiado en responder.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service ha bloqueado esta pregunta.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service no puede responder con $model. Elige otro modelo.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model necesita una cuenta de pago de $service. Elige otro modelo.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Tu clave de $service no puede usar $model. Elige otro modelo.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Esto es demasiado largo para $service. Prueba con una selección más corta.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service está teniendo problemas. Inténtalo más tarde.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service no ha enviado respuesta.';
  }

  @override
  String get ask_fail_cut =>
      'La respuesta se ha cortado al llegar a su límite de longitud.';

  @override
  String get ask_stopped => 'Detenido.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service no ha podido responder: $detail';
  }

  @override
  String get ask_device_off =>
      'Activa Apple Intelligence en Ajustes del iPhone para usar su modelo.';

  @override
  String get ask_device_downloading =>
      'El iPhone aún está descargando su modelo.';

  @override
  String get ask_device_ineligible =>
      'Este iPhone no puede ejecutar el modelo de Apple.';

  @override
  String get ask_device_old => 'El modelo de Apple requiere iOS 26.';

  @override
  String get ask_device_language =>
      'El modelo de este iPhone no habla este idioma.';

  @override
  String get ask_device_about => 'Gratis y sin conexión; nada sale del iPhone';

  @override
  String get ask_keyless_note => 'Gratis sin clave: 2 preguntas por minuto.';

  @override
  String ask_sent(String service) {
    return '$service recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas.';
  }

  @override
  String get ask_sent_device => 'Todo se queda en este iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas, y puede usar lo que envían las claves gratuitas para mejorar sus productos.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter pasa la selección, su frase y párrafo, el título y autor del libro, y tus preguntas a la empresa que ejecuta el modelo.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas. Dice que no guarda nada de ello.';

  @override
  String get ask_sent_own =>
      'La selección, su frase y párrafo, el título y autor del libro, y tus preguntas van a la dirección que has escrito.';

  @override
  String get ask_none => 'Ninguno configurado';

  @override
  String get ask_group_paid => 'De pago';

  @override
  String get ask_group_own => 'Los tuyos';

  @override
  String get ask_key_optional => 'Clave (si la pide)';

  @override
  String get ask_get_key => 'Obtener clave';

  @override
  String get ask_choose_model => 'Elegir de la lista del servicio';

  @override
  String get ask_no_models => 'No hay modelos en la lista.';

  @override
  String get ask_models_works => 'Funcionan';

  @override
  String get ask_models_untried => 'Sin comprobar';

  @override
  String get ask_models_fail => 'No funciona';

  @override
  String get ask_models_check => 'Comprobar';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comprobar los $count',
      one: 'Comprobar',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Comprobando, $done de $total';
  }

  @override
  String get ask_models_patience => 'Tiempo límite por respuesta';

  @override
  String get ask_models_patience_about =>
      'Los modelos más lentos pasan a «No funciona».';

  @override
  String get ask_models_check_about =>
      'La comprobación hace a cada modelo una pregunta breve.';

  @override
  String get ask_model_credit => 'Necesita saldo';

  @override
  String get ask_model_access => 'No disponible con tu clave';

  @override
  String get ask_model_unfit => 'No responde preguntas';

  @override
  String get ask_model_free => 'Gratis';

  @override
  String ask_model_slow(int seconds) {
    return 'Tardó más de $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'más de $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score de 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score de 100';
  }

  @override
  String get ask_sort_both => 'Mejores';

  @override
  String get ask_sort_fast => 'Más rápidos';

  @override
  String get ask_sort_smart => 'Más listos';

  @override
  String get ask_scores_from =>
      'Más listos: a cuántos de cada 100 modelos supera en las votaciones a ciegas de Arena. ≈ calculado por su antigüedad y precio.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model lleva $seconds s pensando.';
  }

  @override
  String get ask_testing => 'Probando…';

  @override
  String get ask_answer_in => 'Responder en';

  @override
  String get ask_save_note => 'Guardar como nota de la palabra';

  @override
  String get ask_note_saved => 'Guardado en la nota de la palabra';

  @override
  String book_lookup_all_senses(int count) {
    return 'Ver las $count acepciones';
  }

  @override
  String get book_lookup_examples => 'Ejemplos';

  @override
  String get book_lookup_has_none => 'sin entrada';

  @override
  String get book_lookup_no_reply => 'sin respuesta';

  @override
  String get book_lookup_arrange => 'Organizar diccionarios…';

  @override
  String get book_lookup_wants_key => 'requiere clave';

  @override
  String get book_lookup_keys_languages => 'Claves e idiomas…';

  @override
  String get ask_meaning => 'Significado aquí';

  @override
  String get ask_examples => 'Ejemplos';

  @override
  String ask_about(String text) {
    return 'Pregunta sobre «$text»';
  }

  @override
  String get ask_again => 'Preguntar otra vez';

  @override
  String get ask_listen => 'Escuchar';

  @override
  String get ask_device_stand_in =>
      'Usar este iPhone cuando el servicio no responda';

  @override
  String get ask_who => '¿Quién debe responder?';

  @override
  String get ask_own_key => 'Con tu propia clave';

  @override
  String get ask_own_key_about =>
      'Gemini y Groq son gratis; o ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Añadir o cambiar…';

  @override
  String get ask_who_answers => 'Quién responde';

  @override
  String get ask_ready => 'Listo';

  @override
  String get ask_not_ready => 'Falta la clave';

  @override
  String get ask_add_service => 'Añadir un servicio';

  @override
  String get ask_add_service_about => 'Gratuitos, de pago, tu propio ordenador';

  @override
  String get ask_answers => 'Respuestas';

  @override
  String get ask_language => 'Idioma';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Libro';

  @override
  String get ask_length => 'Extensión';

  @override
  String get ask_length_short => 'Corta';

  @override
  String get ask_length_long => 'Larga';

  @override
  String get ask_at_once => 'Preguntar el significado al momento';

  @override
  String get ask_at_once_about => 'En cuanto se abre Preguntar a la IA';

  @override
  String get ask_questions_on_card => 'Preguntas en la ficha';

  @override
  String get ask_own_question => 'Tu propia pregunta';

  @override
  String get ask_own_question_hint => '¿De dónde viene esta palabra?';

  @override
  String ask_use_service(String service) {
    return 'Usar $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Quitar $service';
  }

  @override
  String get ask_suggested => 'Recomendado';

  @override
  String ask_works(String service, String seconds) {
    return 'Funciona. $service ha respondido en $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Obtener clave gratis';

  @override
  String get ask_with_free_key => 'Con una clave gratuita';

  @override
  String get ask_no_key_about => 'Sin clave, 2 preguntas por minuto';

  @override
  String get ask_group_free_all => 'Gratis';

  @override
  String get ask_translator_needs => 'Elige un servicio para traducir con él';

  @override
  String ask_removed(String service) {
    return 'Se ha quitado $service';
  }

  @override
  String get manga_reader => 'Lector de manga';

  @override
  String get downloads_and_storage => 'Descargas y almacenamiento';

  @override
  String get backup_and_sync => 'Copias y sincronización';

  @override
  String get group_files_sources => 'Archivos y fuentes';

  @override
  String get settings_tab_backup => 'Copias';

  @override
  String get settings_tab_pages => 'Páginas';

  @override
  String get settings_tab_controls => 'Controles';

  @override
  String get settings_tab_page => 'Página';

  @override
  String get settings_tab_controls_screen => 'Controles y pantalla';

  @override
  String get settings_library_summary => 'Actualizaciones, categorías';

  @override
  String get settings_backup_summary =>
      'Copias, sincronización entre dispositivos';

  @override
  String get settings_voice_per_language => 'Se elige para cada idioma';

  @override
  String settings_needs_on(String name) {
    return 'Aparece cuando «$name» está activado';
  }

  @override
  String settings_needs_off(String name) {
    return 'Aparece cuando «$name» está desactivado';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Aparece cuando «$name» es «$value»';
  }

  @override
  String get settings_needs_dark => 'Aparece con un tema oscuro';

  @override
  String get settings_needs_categories => 'Aparece cuando hay categorías';

  @override
  String get discard_changes => '¿Descartar los cambios?';

  @override
  String get discard => 'Descartar';

  @override
  String get settings_needs_change =>
      'Aparece tras un cambio en la biblioteca que se puede deshacer';

  @override
  String get flash_frequency => 'Frecuencia del destello';

  @override
  String get flash_length => 'Duración del destello';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n páginas',
      one: 'Cada página',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Decodificación de vídeo';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Aspecto de los subtítulos';

  @override
  String chapter_numbered(int number) {
    return 'Capítulo $number';
  }

  @override
  String get add_files => 'Añadir archivos';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Quedan $time';
  }

  @override
  String get downloads_by_title_info =>
      'Ver cuánto ocupa cada título y eliminar capítulos o episodios';

  @override
  String get free_space => 'Liberar espacio';

  @override
  String get delete_read_downloads => 'Eliminar lo leído y visto';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas',
      one: '1 descarga',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas eliminadas',
      one: 'Descarga eliminada',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Más grandes primero';

  @override
  String page_of(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get unfinished => 'Sin terminar';

  @override
  String get source_check_title => 'Comprobar mis fuentes';

  @override
  String get source_check_subtitle =>
      'Pide la primera página a cada fuente instalada';

  @override
  String get source_check_start => 'Comprobar de nuevo';

  @override
  String get source_check_stop => 'Detener';

  @override
  String source_check_progress(int done, int total) {
    return 'Comprobando: han respondido $done de $total';
  }

  @override
  String source_check_last(String when) {
    return 'Última comprobación: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes necesitan atención',
      one: '1 fuente necesita atención',
      zero: 'Todas las fuentes que han respondido funcionan',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'En espera';

  @override
  String get source_check_asking => 'Comprobando';

  @override
  String get source_check_unchecked => 'Sin comprobar';

  @override
  String get source_check_works => 'Funciona';

  @override
  String source_check_slow(int seconds) {
    return 'Funciona, pero lenta ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Ha respondido sin títulos';

  @override
  String get source_problem_browser => 'Pide una comprobación en el navegador';

  @override
  String get source_problem_refused => 'El sitio ha rechazado la solicitud';

  @override
  String get source_problem_busy => 'Demasiadas solicitudes: espera un poco';

  @override
  String get source_problem_page_missing =>
      'Página no encontrada: el sitio puede haberse movido';

  @override
  String get source_problem_site_not_found =>
      'No se ha encontrado la dirección del sitio';

  @override
  String get source_problem_no_connection => 'No se ha podido conectar';

  @override
  String get source_problem_site_down => 'El sitio tiene problemas';

  @override
  String get source_problem_timed_out => 'Sin respuesta a tiempo';

  @override
  String get source_problem_extension => 'Error en la extensión';

  @override
  String get source_check_open_web => 'Abrir en vista web';

  @override
  String get source_check_hide => 'Ocultar fuente';

  @override
  String source_hidden(String name) {
    return '$name está oculta. El filtro de Explorar la vuelve a mostrar.';
  }

  @override
  String get sourceless_title => 'Títulos sin fuente';

  @override
  String get sourceless_none =>
      'Todos los títulos de tu biblioteca tienen su fuente';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Instalarla';

  @override
  String get sourceless_installing => 'Instalando';

  @override
  String get missing_sources_title => 'Tu biblioteca ha vuelto';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mangas',
      one: '1 manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animes',
      one: '1 anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novelas',
      one: '1 novela',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para abrirse necesitan $count fuentes:',
      one: 'Para abrirse necesitan una fuente:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Instalar $count fuentes',
      one: 'Instalar 1 fuente',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Instalando $index de $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes instaladas',
      one: '1 fuente instalada',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Instalar $name';
  }

  @override
  String extension_installed(String name) {
    return '$name instalada';
  }

  @override
  String get open => 'Abrir';

  @override
  String get later => 'Más tarde';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos tienen una fuente que ninguno de tus repositorios ofrece. Están en «Títulos sin fuente».',
      one: '1 título tiene una fuente que ninguno de tus repositorios ofrece. Está en «Títulos sin fuente».',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first y $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second y $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos necesitan sus fuentes. Añade los repositorios de los que vienen.',
      one: '1 título necesita su fuente. Añade el repositorio del que viene.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count fuentes.',
      one: 'Falta 1 fuente.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos aún no se abren.',
      one: '1 título aún no se abre.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Buscar en todas las fuentes';

  @override
  String get discover => 'Descubrir';

  @override
  String get filter_languages => 'Filtrar idiomas';

  @override
  String get own_files => 'Tus archivos';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'En este $_temp0';
  }

  @override
  String get shelf_this_season => 'Esta temporada';

  @override
  String get source_advice_browser =>
      'Ábrela en la vista web, pasa la comprobación e inténtalo de nuevo.';

  @override
  String site_check_title(String site) {
    return '$site quiere saber que eres humano';
  }

  @override
  String get site_check_advice =>
      'Pasa su comprobación una vez y esta página se cargará sola.';

  @override
  String get site_check_open => 'Abrir la comprobación';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos lo esperan',
      one: '1 título lo espera',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Ábrela en la vista web: puede pedir una comprobación o iniciar sesión.';

  @override
  String get source_advice_busy => 'Espera unos minutos e inténtalo de nuevo.';

  @override
  String get source_advice_page_missing =>
      'Comprueba la dirección de la fuente en sus ajustes o actualiza la extensión.';

  @override
  String get source_advice_site_not_found =>
      'Comprueba tu conexión y la dirección de la fuente en sus ajustes.';

  @override
  String get source_advice_no_connection =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get source_advice_site_down => 'Inténtalo más tarde.';

  @override
  String get source_advice_timed_out =>
      'Inténtalo de nuevo o ábrela en la vista web para ver si el sitio funciona.';

  @override
  String get source_advice_extension =>
      'Busca una actualización de la extensión.';

  @override
  String source_scrambles_pages(String name) {
    return '$name desordena las imágenes de sus páginas y necesita un paso que esta aplicación no ejecuta';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'datos de imagen',
      'zip': 'entrada de ZIP',
      'other': 'texto',
    });
    return '$name devuelve páginas que esta aplicación todavía no puede mostrar ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'El servidor de extensiones respondió HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'El servidor de extensiones no envió nada (HTTP $status). Comprueba que esté en marcha en Ajustes > Explorar > Servidor de extensiones.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'No se pudo leer la respuesta del servidor de extensiones (HTTP $status)';
  }

  @override
  String get episode_details => 'Detalles del episodio';

  @override
  String get web_episode_info => 'Títulos e imágenes de episodios de la web';

  @override
  String get web_episode_info_info =>
      'También días de estreno, marcas de relleno y puntuaciones. Envía el nombre del título a AniList y AniZip, y uno en chino a Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'El episodio $number se emite el $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'El episodio $number se emite hoy, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'El episodio $number se emite mañana, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Capítulo nuevo previsto hacia el $day';
  }

  @override
  String get chapter_expected_today => 'Capítulo nuevo previsto hoy';

  @override
  String get chapter_expected_tomorrow => 'Capítulo nuevo previsto mañana';

  @override
  String next_release(String day) {
    return 'Próximo lanzamiento: $day';
  }

  @override
  String get next_release_today => 'Próximo lanzamiento: hoy';

  @override
  String get next_release_tomorrow => 'Próximo lanzamiento: mañana';

  @override
  String episode_expected(String day) {
    return 'Episodio nuevo previsto hacia el $day';
  }

  @override
  String get episode_expected_today => 'Episodio nuevo previsto hoy';

  @override
  String get episode_expected_tomorrow => 'Episodio nuevo previsto mañana';

  @override
  String get blur_unwatched_pictures =>
      'Difuminar imágenes de episodios no vistos';

  @override
  String get blur_unwatched_pictures_info => 'La del siguiente se ve nítida';

  @override
  String get stall_title => 'La carga está tardando';

  @override
  String get no_internet => 'Sin Internet';

  @override
  String get lock_stream_ended => 'La transmisión se cortó';

  @override
  String get lock_file_gone => 'El archivo ya no está';

  @override
  String get lock_sound_taken => 'Otra app tomó el sonido';

  @override
  String try_server(String server) {
    return 'Probar $server';
  }

  @override
  String get keep_waiting => 'Seguir esperando';

  @override
  String get load_again => 'Volver a cargar';

  @override
  String get reader_translate_page => 'Traducir la página';

  @override
  String get reader_show_original => 'Mostrar el original';

  @override
  String get reader_translating => 'Traduciendo…';

  @override
  String get reader_reading_page => 'Leyendo la página';

  @override
  String reader_words_unread(String name) {
    return '$name no pudo leer la página.';
  }

  @override
  String get reader_load_page_again => 'Volver a cargar esta página';

  @override
  String get reader_load_again_failed =>
      'No se pudo volver a cargar esta página.';

  @override
  String get reader_go_to_page => 'Ir a la página';

  @override
  String get torrent_waiting => 'Esperando al torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pares',
      one: '1 par',
      zero: 'Aún sin pares',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% descargado';
  }

  @override
  String get torrent_no_peers => 'Ningún par ha respondido para este torrent';

  @override
  String get scrub_pictures => 'Imágenes al avanzar';

  @override
  String get scrub_pictures_info =>
      'Muestra el fotograma al que arrastras en la barra; carga algo más de la transmisión';

  @override
  String get skip_stream_ads => 'Saltar anuncios en las emisiones';

  @override
  String get skip_stream_ads_info =>
      'Quita los anuncios insertados en un vídeo, al reproducir y al descargar';

  @override
  String subtitle_key_refused(String source) {
    return '$source: clave rechazada';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: límite alcanzado';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: sin respuesta';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: no se puede conectar';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: solicitud rechazada';
  }

  @override
  String get subtitle_broken => 'No se pudo abrir';

  @override
  String get subtitle_fragment => 'Solo unas pocas líneas';

  @override
  String get subtitle_other_language => 'Está en otro idioma';

  @override
  String subtitle_loaded(String source) {
    return 'Subtítulo cargado: $source';
  }

  @override
  String get cast => 'Enviar a un televisor';

  @override
  String get cast_searching => 'Buscando televisores…';

  @override
  String get cast_none_found =>
      'No se ha encontrado ningún Chromecast ni Google TV. El televisor tiene que estar en la misma red Wi-Fi.';

  @override
  String get cast_local_network =>
      'Tabiyomi también necesita que Red local esté activada en Ajustes.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint =>
      'Elige un Apple TV o un televisor con AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Reproducir el vídeo en $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Conectando con $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Reconectando con $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Cargando en $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Reproduciendo en $device';
  }

  @override
  String get cast_stop => 'Dejar de enviar';

  @override
  String get cast_volume => 'Volumen del televisor';

  @override
  String get cast_torrent =>
      'Los torrents no se pueden reproducir en un televisor.';

  @override
  String get cast_separate_audio =>
      'Este sonido es un archivo aparte, que un televisor no puede reproducir a la vez. Elige el sonido propio del vídeo para enviarlo.';

  @override
  String cast_format(String device, String format) {
    return '$device no puede reproducir vídeo $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device no puede reproducir sonido $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'No se ha podido conectar con $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device no ha podido reproducir este vídeo';
  }

  @override
  String cast_lost(String device) {
    return 'Se ha perdido la conexión con $device. Puede que siga reproduciendo.';
  }

  @override
  String cast_ended(String device) {
    return 'Ha terminado el envío a $device';
  }

  @override
  String cast_sound_only(String device) {
    return '$device solo reproduce sonido';
  }

  @override
  String get cast_no_network => 'Conéctate a una red Wi-Fi para enviar';

  @override
  String get backup_copy_to_sync =>
      'Copiar las copias automáticas al ordenador de sincronización';

  @override
  String get backup_copy_never => 'Aún no se ha copiado ninguna';

  @override
  String backup_copy_last(String when, String size) {
    return 'Última copia: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'La última copia era demasiado grande para el ordenador de sincronización (límite: $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Actualiza el ordenador de sincronización para guardar copias en él';

  @override
  String get backup_copy_needs_auto =>
      'Las copias automáticas están desactivadas';

  @override
  String get settings_needs_sync_computer =>
      'Aparece al vincular un ordenador de sincronización';

  @override
  String get settings_needs_paired =>
      'Aparece cuando este dispositivo esté emparejado';

  @override
  String get sync_backups_title => 'En tu ordenador de sincronización';

  @override
  String get sync_backups_loading => 'Buscando copias…';

  @override
  String get sync_backups_none => 'Aún no hay copias allí';

  @override
  String get sync_backups_unreachable =>
      'No se ha podido conectar con el ordenador de sincronización';

  @override
  String sync_backups_this_device(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get sync_backups_downloading => 'Descargando la copia';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done de $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'No se ha podido descargar la copia: $error';
  }

  @override
  String get sync_backups_gone =>
      'Esa copia ya no está en el ordenador de sincronización';

  @override
  String get device_sync_backups_section => 'Copias guardadas aquí';

  @override
  String get device_sync_backups_info =>
      'Los dispositivos vinculados copian aquí su copia automática más reciente. Se conservan las cinco últimas de cada uno.';

  @override
  String get device_sync_backup_delete_title => '¿Eliminar esta copia?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'La copia de seguridad de $name ($when) se quita de este $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Avisar de capítulos nuevos';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Comprueba varias veces al día, cuando $system lo permite, y envía una notificación silenciosa con los capítulos y episodios nuevos.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Las notificaciones de Tabiyomi están desactivadas. Permítelas en Ajustes de $system, en Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'La actualización en segundo plano está desactivada en Ajustes de iOS, así que no se busca nada con la app cerrada.';

  @override
  String get notify_new_chapters_restricted =>
      'Android limita el uso de batería de Tabiyomi, así que no se busca nada con la app cerrada.';

  @override
  String get open_settings => 'Abrir Ajustes';

  @override
  String get turn_on => 'Activar';

  @override
  String get not_now => 'Ahora no';

  @override
  String get new_chapters_title => 'Capítulos nuevos';

  @override
  String get new_episodes_title => 'Episodios nuevos';

  @override
  String get new_chapters_and_episodes_title => 'Capítulos y episodios nuevos';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count títulos',
      one: 'En 1 título',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Desactivar avisos de este título';

  @override
  String get unmute_title_notifications => 'Activar avisos de este título';

  @override
  String tv_hidden_categories(String all) {
    return 'Todos los títulos están en una categoría oculta.\nMantén pulsado OK en «$all» para mostrar una.';
  }

  @override
  String get tv_no_match => 'Ningún anime coincide';

  @override
  String tv_no_match_in(String category) {
    return 'Ningún anime coincide en «$category»';
  }

  @override
  String get tv_filters_match_none =>
      'Ningún anime coincide con los filtros actuales.\nCámbialos con el botón junto a la búsqueda.';

  @override
  String get recently_added => 'Añadidos recientemente';

  @override
  String get tv_category_empty =>
      'Aún no hay anime en esta categoría.\nAñade títulos desde la página de detalles de un título.';

  @override
  String tv_resume_at(String time) {
    return 'en $time';
  }

  @override
  String tv_new_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String get decoder_auto_hardware => 'Automático (hardware)';

  @override
  String get decoder_software => 'Software (sin hardware)';

  @override
  String source_has_episode(String number) {
    return 'Tiene el episodio $number';
  }

  @override
  String get source_not_there => 'No está';

  @override
  String get source_no_answer => 'No respondió';

  @override
  String get source_playing_now => 'Reproduciendo ahora';

  @override
  String back_to_source(String source) {
    return 'Volver a $source';
  }

  @override
  String get no_other_source_installed => 'No hay otra fuente instalada';

  @override
  String get auto_server => 'Cambiar de servidor solo';

  @override
  String get auto_server_info => 'Tras un fallo o 20 segundos sin imagen';

  @override
  String player_trying_server(String server) {
    return 'Probando $server';
  }

  @override
  String get stream_stats => 'Datos de la transmisión';

  @override
  String get stream_stats_info =>
      'Tamaño, códec, velocidad y fotogramas perdidos sobre el vídeo';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s por delante';
  }

  @override
  String stats_dropped(int count) {
    return '$count perdidos';
  }

  @override
  String get mobile_data_quality => 'Calidad máxima con datos móviles';

  @override
  String get mobile_data_as_given => 'La que dé la fuente';

  @override
  String get frame_back => 'Fotograma anterior';

  @override
  String get frame_forward => 'Fotograma siguiente';

  @override
  String get skip_mark_start => 'Empieza aquí';

  @override
  String get skip_mark_end => 'Termina aquí';

  @override
  String skip_mark_at(String time) {
    return 'Imagen en $time';
  }

  @override
  String get skip_left_after => 'Vídeo que queda tras el ending';

  @override
  String get frame => 'Fotograma';

  @override
  String get unread_only => 'Solo no leídos';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quitados de Novedades',
      one: 'Quitado de Novedades',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Aún no se ha comprobado';

  @override
  String get checked_just_now => 'Comprobado ahora mismo';

  @override
  String checked_when(String when) {
    return 'Comprobado: $when';
  }

  @override
  String get checked_yesterday => 'Comprobado ayer';

  @override
  String n_failed(int count) {
    return '$count con error';
  }

  @override
  String get check_now => 'Comprobar ahora';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episodios nuevos',
      'other': 'capítulos nuevos',
    });
    return 'Avisarme de $_temp0';
  }

  @override
  String get install_the_source => 'Instalar la fuente';

  @override
  String get change_source => 'Cambiar de fuente';

  @override
  String get source_not_installed => 'La fuente no está instalada';

  @override
  String get show_original => 'Mostrar original';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown de $count';
  }

  @override
  String get description_not_loaded => 'No se pudo cargar la descripción';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reintentar $count fuentes',
      one: 'Reintentar 1 fuente',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source no está instalada';
  }

  @override
  String get no_downloads_hint =>
      'Aquí aparece lo que descargues para leer o ver sin conexión.';

  @override
  String get delete_watched_downloads => 'Eliminar lo visto';

  @override
  String get delete_read_only_downloads => 'Eliminar lo leído';

  @override
  String done_of_total(String done, String total) {
    return '$done de $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Sin configurar';

  @override
  String get not_synced_yet => 'Aún sin sincronizar';

  @override
  String synced_with(String time, String host) {
    return '$time con $host';
  }

  @override
  String n_left(int count) {
    return 'Faltan $count';
  }

  @override
  String n_today(int count) {
    return '$count hoy';
  }

  @override
  String get titles_tile => 'Títulos';

  @override
  String get remove_from_continue => 'Quitar de Continuar';

  @override
  String get removed_from_continue => 'Quitado de Continuar';

  @override
  String get title_page => 'Página del título';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitar $count títulos',
      one: 'Quitar $count título',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Buscar en todas las fuentes de $kind';
  }

  @override
  String get search_extensions => 'Buscar extensiones';

  @override
  String get reset_filters => 'Restablecer filtros';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count páginas',
      one: 'Queda 1 página',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilingüe';

  @override
  String get speech_rules_none => 'Aún no hay reglas';

  @override
  String get not_on_this_device => 'No está en este dispositivo';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'La carpeta «$folder» no está configurada aquí. Añade la carpeta en la que está y se abrirá.';
  }

  @override
  String get cannot_open_title => 'No se puede abrir';

  @override
  String get book_cannot_open_title => 'No se puede abrir este libro';

  @override
  String get book_tab_look => 'Aspecto';

  @override
  String get book_tab_words => 'Palabras';

  @override
  String get book_by_day => 'De día';

  @override
  String get book_at_night => 'De noche';

  @override
  String get book_all_books => 'Todos los libros';

  @override
  String get book_this_book => 'Este libro';

  @override
  String get book_own_look => 'Este libro tiene su propio aspecto';

  @override
  String get book_use_all_books => 'Usar el aspecto de todos los libros';

  @override
  String get book_font_add => 'Añadir una fuente';

  @override
  String get book_font_not_one => 'Ese archivo no es una fuente';

  @override
  String get book_font_remove_msg =>
      '¿Quitar esta fuente de la app? El archivo original se conserva.';

  @override
  String get book_is_finished => 'Terminado';

  @override
  String get books_finished => 'Libros terminados';

  @override
  String get book_mark_finished => 'Marcar como terminado';

  @override
  String get book_mark_not_finished => 'Marcar como no terminado';

  @override
  String get book_marked_finished => 'Marcado como terminado';

  @override
  String get book_marked_not_finished => 'Marcado como no terminado';

  @override
  String get book_search_again => 'Buscar de nuevo';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos no están descargados',
      one: '1 capítulo no está descargado',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos no se cargaron',
      one: '1 capítulo no se cargó',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'También los libros';

  @override
  String get books_wifi_only => 'Libros solo con Wi-Fi';

  @override
  String get books_too_summary =>
      'Los archivos de tus libros locales (EPUB y texto)';

  @override
  String books_in_storage(int count, String size) {
    return '$count archivos · $size; los otros dispositivos descargan uno al abrirlo';
  }

  @override
  String get books_title => 'Libros en tu almacenamiento';

  @override
  String get books_none => 'No hay libros en tu almacenamiento';

  @override
  String books_fetch_all(int count) {
    return 'Descargar todo ($count)';
  }

  @override
  String get books_fetch => 'Descargar';

  @override
  String books_fetching(int done, int total) {
    return 'Descargando $done de $total';
  }

  @override
  String get books_remove => 'Quitar del almacenamiento';

  @override
  String get books_remove_message =>
      'Se quita de tu almacenamiento. Los archivos de tus dispositivos se quedan.';

  @override
  String get books_keep_title => 'También en tu almacenamiento';

  @override
  String books_keep_message(String name) {
    return '«$name» sigue en tu almacenamiento. ¿Quitarlo también de allí?';
  }

  @override
  String get books_keep => 'Dejarlo allí';

  @override
  String get books_not_in_library => 'No está en tu biblioteca';

  @override
  String get book_in_storage_badge => 'En tu almacenamiento';

  @override
  String get book_in_storage =>
      'No está en este dispositivo. Al abrirlo se descarga de tu almacenamiento.';

  @override
  String get drive_summary => 'Iniciar sesión con Google';

  @override
  String get drive_sign_in_again => 'Iniciar sesión de nuevo';

  @override
  String get drive_signed_out =>
      'Google ya no acepta este inicio de sesión. Inicia sesión de nuevo.';

  @override
  String get drive_busy =>
      'Google pide ir más despacio. Inténtalo dentro de un rato.';

  @override
  String get drive_not_signed_in => 'El inicio de sesión no terminó';

  @override
  String get drive_waiting =>
      'Termina de iniciar sesión en el navegador y vuelve.';

  @override
  String get drive_done_page => 'Sesión iniciada. Puedes cerrar esta página.';

  @override
  String place_on_device(String place, String device) {
    return '$place en tu $device';
  }

  @override
  String place_on_other(String place) {
    return '$place en tu otro dispositivo';
  }

  @override
  String get place_go => 'Ir allí';

  @override
  String place_back(String place) {
    return 'Volver a $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count archivos · $size';
  }

  @override
  String get book_dictionary_ja => 'Diccionario de japonés';

  @override
  String get dictionary_other_languages => 'Otros';

  @override
  String dictionary_own_about(String size) {
    return 'Tuyo · sin conexión · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Tuyo · frecuencia de las palabras · $size';
  }

  @override
  String get dictionary_add => 'Añadir un diccionario';

  @override
  String get dictionary_add_about => 'Un archivo de Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Añadiendo… $percent %';
  }

  @override
  String dictionary_added(String name) {
    return '$name añadido';
  }

  @override
  String dictionary_removed(String name) {
    return '$name eliminado';
  }

  @override
  String get dictionary_not_zip => 'Eso no es un archivo .zip.';

  @override
  String get dictionary_no_index =>
      'No es un diccionario de Yomitan: falta index.json.';

  @override
  String get dictionary_format => 'Este formato de Yomitan no es compatible.';

  @override
  String get dictionary_empty =>
      'Este diccionario no tiene palabras ni frecuencias.';

  @override
  String get dictionary_broken => 'El archivo está dañado.';

  @override
  String get dictionary_not_added => 'No se pudo añadir el diccionario.';

  @override
  String get dictionary_anki_deck => 'Mazo de Anki';

  @override
  String get dictionary_ranks => 'Lo común que es una palabra';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Busca una palabra';

  @override
  String get dictionary_recent => 'Buscado hace poco';

  @override
  String get dictionary_recent_none => 'Aquí aparecen las palabras que busques';

  @override
  String get dictionary_cleared => 'Lista borrada';

  @override
  String get download_limits => 'Límites';

  @override
  String get download_room => 'Espacio para descargas';

  @override
  String get download_room_desc =>
      'La descarga anticipada y automática se detiene aquí';

  @override
  String get download_hours_only => 'Solo a ciertas horas';

  @override
  String get download_hours_only_desc =>
      'Lo que se pone en cola solo espera a esas horas; lo que inicias tú empieza al momento';

  @override
  String get download_hours_from => 'Desde';

  @override
  String get download_hours_to => 'Hasta';

  @override
  String get waiting_for_room => 'Esperando espacio';

  @override
  String waiting_until(String time) {
    return 'Esperando hasta las $time';
  }

  @override
  String get download_room_full => 'Las descargas están en su límite';

  @override
  String download_room_full_ask(String size) {
    return 'Ocupan $size o más. ¿Descargar de todos modos?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperan',
      one: '1 espera',
    );
    return 'Las descargas llegaron a $size. $_temp0 espacio.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperan',
      one: '1 espera',
    );
    return 'Lo que se pone en cola solo empieza de $from a $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Subir el límite';

  @override
  String get download_now => 'Descargar ahora';

  @override
  String get tracker_volumes => 'Volúmenes';

  @override
  String get bangumi_token => 'Token de acceso';

  @override
  String get bangumi_token_how =>
      'Crea un token de acceso en la página de Bangumi, cópialo y pégalo aquí. Caduca en un año como máximo.';

  @override
  String get bangumi_token_open => 'Abrir la página de tokens de Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi no aceptó este token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tu token de Bangumi caduca en $days días',
      one: 'Tu token de Bangumi caduca en 1 día',
      zero: 'Tu token de Bangumi caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Nuevo token';

  @override
  String tracker_dropped_at(int number) {
    return 'Abandonado en el $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episodio $number contado';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Capítulo $number contado';
  }

  @override
  String get tracker_nothing_to_count => 'Ya está contado hasta el final';

  @override
  String get danmaku_find => 'Buscar danmaku';

  @override
  String get danmaku_other_sites => 'Otros sitios';

  @override
  String danmaku_comments_count(String count) {
    return '$count comentarios';
  }

  @override
  String get danmaku_from_source => 'De la fuente';

  @override
  String get danmaku_from_other_sites => 'Danmaku de otros sitios';

  @override
  String get danmaku_searching => 'Buscando';

  @override
  String get danmaku_not_there => 'No está';

  @override
  String get danmaku_choose => 'Elegir';

  @override
  String get danmaku_use_it => 'Usarlo';

  @override
  String danmaku_no_answer(String site) {
    return '$site no respondió';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Dura $theirs, este vídeo $ours';
  }

  @override
  String get danmaku_unsure_season => 'Sin certeza: puede ser otra temporada';

  @override
  String danmaku_unsure_name(String name) {
    return 'Sin certeza: encontrado como $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show está, pero no este episodio';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Este vídeo dura $length';
  }

  @override
  String get danmaku_choose_show => 'elige la serie';

  @override
  String get danmaku_choose_episode => 'elige el episodio';

  @override
  String get danmaku_choice_stays =>
      'Tu elección se mantiene para esta serie; los siguientes episodios la siguen solos.';

  @override
  String get danmaku_search_again => 'Volver a buscar solo';

  @override
  String next_in(int seconds) {
    return 'Siguiente en $seconds s';
  }
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');

  @override
  String get library => 'Biblioteca';

  @override
  String get updates => 'Actualizaciones';

  @override
  String get history => 'Historial';

  @override
  String get browse => 'Explorar';

  @override
  String get more => 'Más';

  @override
  String get show_more => 'Mostrar más';

  @override
  String get show_less => 'Mostrar menos';

  @override
  String get open_random_entry => 'Abrir un título al azar';

  @override
  String get import => 'Importar';

  @override
  String get open_video_files => 'Abrir archivos de video';

  @override
  String get filter => 'Filtrar';

  @override
  String get ignore_filters => 'Ignorar filtros';

  @override
  String get downloaded => 'Descargado';

  @override
  String get unread => 'Sin leer';

  @override
  String get unwatched => 'No visto';

  @override
  String get started => 'Comenzado';

  @override
  String get bookmarked => 'Marcado';

  @override
  String get sort => 'Ordenar';

  @override
  String get alphabetically => 'Alfabéticamente';

  @override
  String get last_read => 'Última lectura';

  @override
  String get last_watched => 'Visto por última vez';

  @override
  String get last_update_check => 'Última verificación de actualización';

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
          'Vas a eliminar los $count $entryTypePlural de este título en la biblioteca.',
      one:
          'Vas a eliminar el único $entryType de este título en la biblioteca.',
    );
    return '$_temp0\nEl título también se quitará de tu biblioteca.\n\nNota: los archivos no se eliminarán.';
  }

  @override
  String get chapter => 'capítulo';

  @override
  String get episode => 'episodio';

  @override
  String get unread_count => 'Cuenta de no leídos';

  @override
  String get unwatched_count => 'Número de no vistos';

  @override
  String get latest_chapter => 'Último capítulo';

  @override
  String get latest_episode => 'Último episodio';

  @override
  String get date_added => 'Fecha agregada';

  @override
  String get display => 'Mostrar';

  @override
  String get display_mode => 'Modo de visualización';

  @override
  String get compact_grid => 'Cuadrícula compacta';

  @override
  String get compression_level => 'Nivel de compresión';

  @override
  String compression_info(Object level) {
    return 'Cuanta más compresión, menos espacio ocupa la copia de seguridad, pero más CPU consume. Predeterminado: $level';
  }

  @override
  String get comfortable_grid => 'Cuadrícula cómoda';

  @override
  String get cover_only_grid => 'Cuadrícula solo de portadas';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Insignias';

  @override
  String get downloaded_chapters => 'Capítulos descargados';

  @override
  String get downloaded_episodes => 'Episodios descargados';

  @override
  String get language => 'Idioma';

  @override
  String get tabs => 'Pestañas';

  @override
  String get show_category_tabs => 'Mostrar pestañas de categoría';

  @override
  String get show_numbers_of_items => 'Mostrar números de ítems';

  @override
  String get other => 'Otro';

  @override
  String get show_continue_reading_buttons =>
      'Mostrar botones de continuar leyendo';

  @override
  String get show_continue_watching_buttons =>
      'Mostrar botones de continuar viendo';

  @override
  String get empty_library => 'Biblioteca vacía';

  @override
  String get search => 'Buscar';

  @override
  String get no_recent_updates => 'No hay actualizaciones recientes';

  @override
  String get remove_everything => 'Eliminar todo';

  @override
  String get read_again => 'Volver a leer';

  @override
  String get watch_again => 'Volver a ver';

  @override
  String remove_history_msg(String tab) {
    return '¿Eliminar el historial de la pestaña $tab? Las demás pestañas conservan el suyo.';
  }

  @override
  String remove_updates_msg(String tab) {
    return '¿Eliminar las actualizaciones de la pestaña $tab? Las demás pestañas conservan las suyas.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Listo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get remove => 'Eliminar';

  @override
  String get last_used => 'Último usado';

  @override
  String get pinned => 'Fijado';

  @override
  String get sources => 'Fuentes';

  @override
  String get install => 'Instalar';

  @override
  String get update => 'Actualizar';

  @override
  String update_named(String name) {
    return 'Actualizar $name';
  }

  @override
  String get latest => 'Último';

  @override
  String get extensions => 'Extensiones';

  @override
  String get no_extension_repositories =>
      'Aún no hay repositorios de extensiones';

  @override
  String get add_repository => 'Agregar repositorio';

  @override
  String get no_extensions_listed => 'No hay extensiones que mostrar';

  @override
  String get manage_repositories => 'Repositorios';

  @override
  String get migrate => 'Cambiar fuente';

  @override
  String get mass_migration_title => 'Cambiar la fuente de todos';

  @override
  String get mass_migration_leave_title => '¿Dejar de cambiar fuentes?';

  @override
  String get mass_migration_leave_msg =>
      'Los títulos ya cambiados se quedan así; el resto sigue como está.';

  @override
  String get mass_migration_preview_items => 'Elegir títulos';

  @override
  String get mass_migration_destination_source => 'Nueva fuente';

  @override
  String get mass_migration_no_library_items =>
      'No hay títulos en tu biblioteca';

  @override
  String get mass_migration_no_destination_sources =>
      'No hay otras fuentes instaladas.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Elige la nueva fuente';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Buscando coincidencias en $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Título $current de $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Coincidencias hasta ahora: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Sin coincidencia: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Revisar coincidencias de $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Coincidencias encontradas: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Sin coincidencias: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Seleccionados para cambiar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisión';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Cambiar la fuente de $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Cambiando a $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'No hay títulos seleccionados.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Cambiando el título $current de $total';
  }

  @override
  String get mass_migration_complete => 'Fuentes cambiadas';

  @override
  String get mass_migration_complete_success_message =>
      'Todos los títulos seleccionados tienen su nueva fuente.';

  @override
  String get mass_migration_complete_partial_message =>
      'Listo, pero algunos títulos aún necesitan revisión.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Procesado';

  @override
  String get mass_migration_matched => 'Coincidente';

  @override
  String get mass_migration_migrated => 'Cambiados';

  @override
  String get mass_migration_skipped => 'Omitido';

  @override
  String get mass_migration_failed => 'Fallido';

  @override
  String get mass_migration_failed_items => 'Títulos con errores';

  @override
  String get mass_migration_exit => 'Listo';

  @override
  String get mass_migration_no_destination_match =>
      'No se encontró coincidencia en el destino';

  @override
  String get mass_migration_no_destination_chapters =>
      'La nueva fuente no tiene capítulos, así que no se puede cambiar la fuente de este título.';

  @override
  String get mass_migration_no_destination_episodes =>
      'La nueva fuente no tiene episodios, así que no se puede cambiar la fuente de este título.';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Omitir';

  @override
  String get mass_migration_loading => 'Cargando...';

  @override
  String get loading => 'Cargando';

  @override
  String get mass_migration_choose_another_result => 'Elegir otro resultado';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Y $count más...';
  }

  @override
  String get mass_migration_unknown_title => 'Título desconocido';

  @override
  String get mass_migration_unknown_match => 'Coincidencia desconocida';

  @override
  String get mass_migration_unknown_source => 'Fuente desconocida';

  @override
  String get migrate_confirm => '¿Cambiar la fuente?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, el más reciente: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Tienes $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Tienes $count; último leído: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Al cambiar la fuente se eliminan las descargas de los títulos anteriores.',
      one:
          'Al cambiar la fuente se eliminan las descargas del título anterior.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Se perderán los marcadores, resaltados y notas de $chapters que no aparecen allí.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episodios $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Capítulos $first–$last';
  }

  @override
  String get clean_database => 'Limpiar base de datos';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entradas eliminadas',
      one: '1 entrada eliminada',
    );
    return '¡Base de datos limpiada! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Quita los títulos que no están en la biblioteca, con su historial. Los archivos locales se conservan.';

  @override
  String get incognito_mode => 'Modo incógnito';

  @override
  String get incognito_mode_description => 'Pausa el historial de lectura';

  @override
  String mode_turned_off(String mode) {
    return 'Desactivado: $mode';
  }

  @override
  String get downloaded_only => 'Solo descargados';

  @override
  String get downloaded_only_description =>
      'Mostrar solo los títulos descargados de la biblioteca';

  @override
  String get download_queue => 'Cola de descarga';

  @override
  String get categories => 'Categorías';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get stats_days => 'Días';

  @override
  String get stats_week => 'Semana';

  @override
  String get stats_month => 'Mes';

  @override
  String get stats_year => 'Año';

  @override
  String get stats_this_week => 'Esta semana';

  @override
  String get stats_week_figure => 'esta semana';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Este mes';

  @override
  String get stats_this_year => 'Este año';

  @override
  String get stats_in_a_row => 'seguidos';

  @override
  String get stats_words_saved => 'palabras guardadas';

  @override
  String get stats_minutes_a_day => 'Minutos al día';

  @override
  String get stats_hours_a_month => 'Horas al mes';

  @override
  String stats_counted_since(String date) {
    return 'Contado desde el $date. No se sabe nada de antes.';
  }

  @override
  String get stats_nothing => 'Nada leído ni visto';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString caracteres',
      one: '$countString carácter',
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
      other: '$countString palabras',
      one: '$countString palabra',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiolibro';

  @override
  String get settings => 'Configuración';

  @override
  String get about => 'Acerca de';

  @override
  String get open_source_licenses => 'Licencias de código abierto';

  @override
  String get open_source_licenses_subtitle =>
      'Los paquetes con los que se creó Tabiyomi y sus licencias';

  @override
  String get open_source_licenses_empty =>
      'No hay información de licencias disponible.';

  @override
  String get help => 'Ayuda';

  @override
  String get no_downloads => 'Sin descargas';

  @override
  String get edit_categories => 'Editar categorías';

  @override
  String get add => 'Agregar';

  @override
  String get add_category => 'Agregar categoría';

  @override
  String get update_these_titles => 'Actualizar estos títulos';

  @override
  String get show_in_the_library => 'Mostrar en la biblioteca';

  @override
  String get all_categories => 'Todas las categorías';

  @override
  String get all_categories_hint => 'Ordenar, agregar, eliminar';

  @override
  String category_hidden(String name) {
    return '“$name” oculta';
  }

  @override
  String get name => 'Nombre';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      '¡Ya existe una categoría con este nombre!';

  @override
  String get delete_category => 'Eliminar categoría';

  @override
  String delete_category_msg(Object name) {
    return '¿Deseas eliminar la categoría $name?';
  }

  @override
  String get rename_category => 'Renombrar categoría';

  @override
  String get general => 'General';

  @override
  String get app_language => 'Idioma de la app';

  @override
  String get default_subtitle_language => 'Idioma predeterminado de subtítulos';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modo oscuro';

  @override
  String get follow_system_theme => 'Según el dispositivo';

  @override
  String get on => 'Activado';

  @override
  String get off => 'Desactivado';

  @override
  String get pure_black_dark_mode => 'Negro puro';

  @override
  String get tint_surfaces_with_palette => 'Teñir fondos';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colorea también fondos, tarjetas y barras, no solo los botones';

  @override
  String get timestamp => 'Fechas';

  @override
  String get relative_timestamp => 'Fechas relativas';

  @override
  String get relative_timestamp_short => 'Corto (Hoy, Ayer)';

  @override
  String get relative_timestamp_long => 'Largo (hace 3 días)';

  @override
  String get date_format => 'Formato de fecha';

  @override
  String get reader => 'Lector';

  @override
  String get refresh => 'Actualizar';

  @override
  String get reader_subtitle => 'Pantalla, páginas, controles, capítulos';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'De izquierda a derecha';

  @override
  String get reading_mode_right_to_left => 'De derecha a izquierda';

  @override
  String get reading_mode_vertical_continuous => 'Vertical continuo';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Velocidad de animación de doble toque';

  @override
  String get double_tap => 'Doble toque';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Viñeta por viñeta';

  @override
  String get sharpen_pages => 'Enfocar páginas borrosas';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Rápido';

  @override
  String get no_animation => 'Sin animación';

  @override
  String get animate_page_transitions => 'Animar transiciones de página';

  @override
  String get crop_borders => 'Recortar bordes';

  @override
  String get downloads => 'Descargas';

  @override
  String get download_location => 'Ubicación de descarga';

  @override
  String get custom_location => 'Ubicación personalizada';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'En mi iPad',
      'other': 'En mi iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Solo con Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Guardar como archivo CBZ';

  @override
  String get delete_download_after_reading =>
      'Eliminar descarga tras leer o ver';

  @override
  String get delete_after_reading_slot => 'Qué capítulo o episodio eliminar';

  @override
  String get delete_after_reading_last => 'El que se acaba de leer o ver';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos o episodios atrás',
      one: '1 capítulo o episodio atrás',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Conservar algunos capítulos o episodios terminados permite volver a ellos sin conexión.';

  @override
  String get delete_bookmarked_after_reading => 'Eliminar también los marcados';

  @override
  String get auto_download => 'Descarga automática';

  @override
  String get download_new_chapters => 'Descargar capítulos nuevos';

  @override
  String get download_new_chapters_subtitle =>
      'Después de actualizar la biblioteca, pone en cola los capítulos nuevos sin leer de las series que ya están en la biblioteca';

  @override
  String get download_new_chapters_included => 'Solo estas categorías';

  @override
  String get download_new_chapters_excluded => 'Excepto estas categorías';

  @override
  String get download_new_chapters_all_categories => 'Todas las categorías';

  @override
  String get download_ahead => 'Descargar por adelantado mientras lees';

  @override
  String get download_ahead_subtitle =>
      'Mientras lees un capítulo descargado de una serie de la biblioteca, descarga los siguientes sin leer.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Los $n capítulos siguientes',
      one: 'El siguiente capítulo',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Descargar por adelantado al ver';

  @override
  String get download_ahead_watching_subtitle =>
      'Mientras ves un episodio descargado de una serie de la biblioteca, descarga los siguientes que no hayas visto.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Los $n episodios siguientes',
      one: 'El siguiente episodio',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Descargas simultáneas';

  @override
  String get only_include_pinned_sources => 'Incluir solo fuentes fijadas';

  @override
  String get nsfw_sources => 'Fuentes NSFW (+18)';

  @override
  String get nsfw_sources_show => 'Mostrar en listas de fuentes y extensiones';

  @override
  String get nsfw_sources_info =>
      'Esto no evita que extensiones no oficiales o potencialmente mal etiquetadas muestren contenido NSFW (18+) dentro de la app';

  @override
  String get version => 'Versión';

  @override
  String get check_for_update => 'Buscar actualizaciones';

  @override
  String get release_notes => 'Notas de la versión';

  @override
  String get logs_on => 'Habilitar registro';

  @override
  String get share_app_logs => 'Compartir registros de la aplicación';

  @override
  String get no_app_logs => '¡No hay ningún logs.txt!';

  @override
  String get failed => '¡Fallido!';

  @override
  String n_days_ago(Object days) {
    return 'hace $days días';
  }

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get a_week_ago => 'Hace una semana';

  @override
  String get next_week => 'La próxima semana';

  @override
  String get add_to_library => 'Agregar a la biblioteca';

  @override
  String get completed => 'Completado';

  @override
  String get ongoing => 'En curso';

  @override
  String get on_hiatus => 'En pausa';

  @override
  String get canceled => 'Cancelado';

  @override
  String get publishing_finished => 'Publicación finalizada';

  @override
  String get unknown => 'Desconocido';

  @override
  String get error => 'Error';

  @override
  String error_with_message(Object error) {
    return 'Error: $error';
  }

  @override
  String get no_pages_available => 'Error: no hay páginas disponibles';

  @override
  String get set_categories => 'Establecer categorías';

  @override
  String get edit => 'Editar';

  @override
  String get in_library => 'En la biblioteca';

  @override
  String get filter_scanlator_groups => 'Filtrar grupos de scanlation';

  @override
  String get reset => 'Restablecer';

  @override
  String get source_title => 'Título de fuente';

  @override
  String get create_extension => 'Crear extensión';

  @override
  String get developer_mode => 'Modo desarrollador';

  @override
  String get developer_mode_subtitle =>
      'Mostrar herramientas de desarrollador de extensiones (crear extensión, editar código)';

  @override
  String get choose_extension_language => 'Elegir idioma de la extensión';

  @override
  String get lang => 'Idioma';

  @override
  String get base_url => 'URL base';

  @override
  String get api_url_optional => 'URL de la API (opcional)';

  @override
  String get icon_url => 'URL del icono';

  @override
  String get source_icon_url => 'URL del icono de la fuente';

  @override
  String get notes => 'Notas';

  @override
  String get extension_name_example => 'ej: miAnime';

  @override
  String get language_code_example => 'ej: es';

  @override
  String get base_url_example => 'ej: https://ejemplo.com';

  @override
  String get api_url_example => 'ej: https://api.ejemplo.com';

  @override
  String get extension_notes_example =>
      'ej: esta extensión requiere inicio de sesión';

  @override
  String get type => 'Tipo';

  @override
  String get target => 'Destino';

  @override
  String get source_type_single => 'Única';

  @override
  String get source_type_multi => 'Múltiple';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado de LNReader';

  @override
  String get source_created_successfully => 'Fuente creada con éxito';

  @override
  String get source_updated_successfully => 'Fuente actualizada';

  @override
  String get source_already_exists => 'La fuente ya existe';

  @override
  String get error_when_creating_source => 'Error al crear la fuente';

  @override
  String get error_when_updating_source => 'Error al actualizar la fuente';

  @override
  String get cookies_deleted => '¡Cookies eliminadas!';

  @override
  String get delete_all_cookies => 'Eliminar todas las cookies';

  @override
  String get chapter_number => 'Número de capítulo';

  @override
  String get episode_number => 'Número de episodio';

  @override
  String get share => 'Compartir';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count capítulos',
      one: 'Falta 1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Sin descripción';

  @override
  String get resume => 'Reanudar';

  @override
  String get read => 'Leer';

  @override
  String get watch => 'Ver';

  @override
  String get popular => 'Popular';

  @override
  String get open_in_browser => 'Abrir en navegador';

  @override
  String get clear_cookie => 'Limpiar cookie';

  @override
  String get show_page_number => 'Mostrar número de página';

  @override
  String get from_library => 'Desde la biblioteca';

  @override
  String get downloaded_chapter => 'Capítulo descargado';

  @override
  String get all_pages => 'Todas las páginas';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Buscar en todas las fuentes';

  @override
  String get color_blend_level => 'Intensidad del tinte';

  @override
  String get accent_from_covers => 'Colores de las portadas';

  @override
  String get accent_from_covers_subtitle =>
      'Los botones y enlaces de un título toman el color de su portada';

  @override
  String get own_color => 'Color propio';

  @override
  String get own_color_hue => 'Tono';

  @override
  String get own_color_lightness => 'Luminosidad';

  @override
  String get own_color_hex => 'Código hexadecimal';

  @override
  String get own_color_hex_help => 'Seis caracteres, 0-9 y A-F.';

  @override
  String get own_color_use => 'Usar color';

  @override
  String get app_icon => 'Icono';

  @override
  String get app_icon_failed => 'No se pudo cambiar el icono';

  @override
  String get color_persimmon => 'Caqui';

  @override
  String get color_pine => 'Pino';

  @override
  String current(Object char) {
    return 'Actual $char';
  }

  @override
  String finished(Object char) {
    return 'Terminado $char';
  }

  @override
  String next(Object char) {
    return 'Siguiente $char';
  }

  @override
  String previous(Object char) {
    return 'Anterior $char';
  }

  @override
  String get no_result => 'Sin resultados';

  @override
  String settings_search_none(String query) {
    return 'No hay ningún ajuste para «$query»';
  }

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Eliminar';

  @override
  String get start_downloading => 'Comenzar a descargar ahora';

  @override
  String get retry => 'Reintentar';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'No se pudo descargar $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Descargados: $done; con error: $failed';
  }

  @override
  String get waiting_for_wifi => 'Esperando Wi-Fi';

  @override
  String get waiting_for_network => 'Esperando conexión';

  @override
  String get downloads_wait_for_network =>
      'Sin conexión. Las descargas continuarán cuando vuelva.';

  @override
  String get download_no_video =>
      'La fuente no devolvió ningún video descargable';

  @override
  String get download_source_timeout => 'La fuente no respondió a tiempo';

  @override
  String get cancel_all_downloads => 'Cancelar todas las descargas';

  @override
  String get cancel_all_downloads_msg =>
      '¿Cancelar todas las descargas de la cola? Lo descargado hasta ahora se elimina.';

  @override
  String get clear_failed_downloads => 'Quitar fallidas';

  @override
  String get clear_failed_downloads_msg =>
      '¿Quitar de la cola las descargas fallidas?';

  @override
  String update_check_failed(String reason) {
    return 'No se pudieron buscar actualizaciones: $reason';
  }

  @override
  String get retry_failed => 'Reintentar fallidas';

  @override
  String get backup_created => 'Copia de seguridad creada';

  @override
  String backup_failed(String reason) {
    return 'Error en la copia de seguridad: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Este archivo no es una copia de seguridad que la app pueda restaurar.';

  @override
  String restore_failed(String reason) {
    return 'No se pudo restaurar: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Copia restaurada, pero aún sin sincronizar: $reason\nLa próxima sincronización la envía.';
  }

  @override
  String get add_chapters => 'Agregar capítulos';

  @override
  String get delete_chapters => '¿Eliminar de la biblioteca?';

  @override
  String get local_chapters_files_stay =>
      'Los archivos no se eliminan, así que al volver a explorar las carpetas pueden reaparecer.';

  @override
  String get default0 => 'Predeterminado';

  @override
  String get total_chapters => 'Capítulos totales';

  @override
  String get total_episodes => 'Total de episodios';

  @override
  String get import_files => 'Archivos';

  @override
  String get split_epub_chapters => 'Dividir en capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como una entrada separada';

  @override
  String get dont_split_epub_chapters => 'No dividir';

  @override
  String get nothing_read_recently => 'Nada leído recientemente';

  @override
  String get nothing_watched_recently => 'No has visto nada recientemente';

  @override
  String get status => 'Estado';

  @override
  String get not_started => 'No iniciado';

  @override
  String get score => 'Puntuación';

  @override
  String get start_date => 'Fecha de inicio';

  @override
  String get finish_date => 'Fecha de finalización';

  @override
  String get reading => 'Leyendo';

  @override
  String get on_hold => 'En espera';

  @override
  String get dropped => 'Abandonado';

  @override
  String get plan_to_read => 'Planear leer';

  @override
  String get re_reading => 'Releyendo';

  @override
  String get chapters => 'Capítulos';

  @override
  String get add_tracker => 'Agregar seguimiento';

  @override
  String get one_tracker => '1 seguimiento';

  @override
  String n_tracker(Object n) {
    return '$n seguimientos';
  }

  @override
  String get tracking => 'Seguimiento';

  @override
  String get syncing => 'Sincronizar';

  @override
  String get sync_starting => 'Empezando la sincronización...';

  @override
  String get sync_finished => 'Sincronización finalizada';

  @override
  String get sync_pair_anew => 'Volver a emparejar';

  @override
  String get sync_unpaired => 'Ya no está emparejado';

  @override
  String get sync_away_help => 'Mantén ambos en la misma red o en Tailscale.';

  @override
  String get sync_away => 'No se puede acceder al anfitrión';

  @override
  String get sync_with_this_device => 'Con el anfitrión de este dispositivo';

  @override
  String sync_with_host(String server) {
    return 'Con el anfitrión en $server';
  }

  @override
  String get sync_never => 'Aún sin sincronizar';

  @override
  String sync_last(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Sincronizado a las $time';
  }

  @override
  String get sync_failed => 'Error de sincronización';

  @override
  String get sync_restore_in_progress =>
      'Sincronización omitida: restauración en curso';

  @override
  String sync_progress_percent(Object percent) {
    return 'Sincronizando… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Sincronizando…';

  @override
  String get sync_button_sync => 'Sincronizar ahora';

  @override
  String get sync_button_upload => 'Solo subir';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computadora',
      'other': 'dispositivo',
    });
    return 'El anfitrión toma la biblioteca de este $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Los datos de este dispositivo sobrescribirán los del anfitrión en todo lo que él también tenga. No se borra nada en el anfitrión.';

  @override
  String get sync_button_download => 'Solo descargar';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computadora',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recibe todo del anfitrión';
  }

  @override
  String get sync_button_download_info =>
      'Trae todo desde el anfitrión. No se borra nada en este dispositivo.';

  @override
  String get sync_status_unauthorized => 'Vuelve a emparejar con el anfitrión.';

  @override
  String get sync_on => 'Sincronizar solo';

  @override
  String get sync_auto => 'También con la app abierta';

  @override
  String get sync_once => 'Una vez, en una dirección';

  @override
  String get sync_devices => 'Dispositivos';

  @override
  String get sync_when_info => 'Al abrir la app, al salir y al volver';

  @override
  String get sync_auto_off => 'Desactivado';

  @override
  String get sync_auto_5_minutes => 'Cada 5 minutos';

  @override
  String get sync_auto_10_minutes => 'Cada 10 minutos';

  @override
  String get sync_auto_30_minutes => 'Cada 30 minutos';

  @override
  String get sync_auto_1_hour => 'Cada 1 hora';

  @override
  String get sync_auto_3_hours => 'Cada 3 horas';

  @override
  String get sync_auto_6_hours => 'Cada 6 horas';

  @override
  String get sync_auto_12_hours => 'Cada 12 horas';

  @override
  String get description => 'Descripción';

  @override
  String get reorder_navigation => 'Personalizar navegación';

  @override
  String get reorder_navigation_description =>
      'Reordena y ajusta cada navegación según tus necesidades';

  @override
  String get nav_always_shown => 'Siempre visible';

  @override
  String get nav_not_shown => 'No está en la barra';

  @override
  String nav_shown_as(String name) {
    return 'En la barra como $name';
  }

  @override
  String get nav_order_help =>
      'Arrastra para cambiar el orden. Biblioteca y Actividad toman el nombre de una parte cuando es la única activada.';

  @override
  String get tab_bar => 'Barra de pestañas';

  @override
  String get tab_bar_glass => 'Vidrio';

  @override
  String get tab_bar_plain => 'Sencilla';

  @override
  String get tab_bar_small => 'Pequeña';

  @override
  String get show_updates_badge => 'Mostrar insignia de capítulos nuevos';

  @override
  String get show_updates_badge_description =>
      'Cuenta los capítulos encontrados desde la última vez que abriste Actualizaciones';

  @override
  String get full_screen_player => 'Usar pantalla completa';

  @override
  String episode_progress(Object n) {
    return 'en $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count episodios',
      one: 'Falta 1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Fuentes de manga';

  @override
  String get anime_sources => 'Fuentes de anime';

  @override
  String get novel_sources => 'Fuentes de novelas';

  @override
  String get anime_extensions => 'Extensiones de anime';

  @override
  String get manga_extensions => 'Extensiones de manga';

  @override
  String get novel_extensions => 'Extensiones de novelas';

  @override
  String get extension_settings => 'Configuración de la extensión';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novela';

  @override
  String get library_no_category_exist => 'Aún no tienes ninguna categoría';

  @override
  String get watching => 'Viendo';

  @override
  String get plan_to_watch => 'Planear ver';

  @override
  String get re_watching => 'Reviendo';

  @override
  String get episodes => 'Episodios';

  @override
  String get download => 'Descargar';

  @override
  String get upload => 'Subir';

  @override
  String get new_update_available => 'Nueva actualización disponible';

  @override
  String get searching_for_updates => 'Buscando actualizaciones...';

  @override
  String get no_new_updates_available =>
      'No hay nuevas actualizaciones disponibles';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String uninstall_extension(Object ext) {
    return '¿Desinstalar extensión $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Toca dos veces para buscar en todo $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Mostrar sugerencia de búsqueda por doble toque';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Muestra una sugerencia en la pestaña Biblioteca explicando que tocar dos veces abre la búsqueda global';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" ya está en tu biblioteca desde $source.';
  }

  @override
  String get add_anyway => 'Agregar de todos modos';

  @override
  String get extension_detail => 'Detalles de la extensión';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar a pantalla';

  @override
  String get scale_type_stretch => 'Llenar';

  @override
  String get scale_type_fit_width => 'Ajustar al ancho';

  @override
  String get scale_type_fit_height => 'Ajustar al alto';

  @override
  String get scale_type_original_size => 'Tamaño original';

  @override
  String get page_preload_amount => 'Páginas precargadas';

  @override
  String get page_preload_amount_subtitle =>
      'La cantidad de páginas a precargar al leer. Valores más altos resultarán en una experiencia de lectura más fluida, a costa de un mayor uso de caché y red.';

  @override
  String get image_loading_error => 'Esta imagen no pudo cargarse';

  @override
  String get page_error_no_connection => 'Sin conexión';

  @override
  String get page_error_busy => 'El servidor está ocupado';

  @override
  String get page_error_not_found => 'Página no encontrada';

  @override
  String get add_episodes => 'Agregar episodios';

  @override
  String get video_quality => 'Calidad';

  @override
  String get video_subtitle => 'Subtítulo';

  @override
  String get check_for_extension_updates =>
      'Buscar actualizaciones de extensión';

  @override
  String get auto_extensions_updates =>
      'Actualizaciones automáticas de extensión';

  @override
  String get check_for_app_updates =>
      'Buscar actualizaciones de la app al iniciar';

  @override
  String get reading_mode => 'Modo de lectura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_from_page => 'De la página';

  @override
  String get background_from_page_hint =>
      'Las páginas toman el color de sus bordes; las tiras se quedan en negro';

  @override
  String get background_color => 'Color de fondo';

  @override
  String get white => 'Blanco';

  @override
  String get black => 'Negro';

  @override
  String get grey => 'Gris';

  @override
  String get automaic => 'Automático';

  @override
  String get load_more => 'Cargar más';

  @override
  String get cancel_all_for_this_series => 'Cancelar todo de este título';

  @override
  String get move_to_top => 'Mover arriba del todo';

  @override
  String get move_series_to_top => 'Mover el título arriba';

  @override
  String get move_to_bottom => 'Mover abajo del todo';

  @override
  String get move_series_to_bottom => 'Mover el título abajo';

  @override
  String get login => 'Iniciar sesión';

  @override
  String login_into(Object tracker) {
    return 'Iniciar sesión en $tracker';
  }

  @override
  String get email_adress => 'Dirección de correo electrónico';

  @override
  String get wrong_email_or_password => 'Correo o contraseña incorrectos';

  @override
  String get password => 'Contraseña';

  @override
  String log_out_from(Object tracker) {
    return '¿Cerrar sesión de $tracker?';
  }

  @override
  String get log_out => 'Cerrar sesión';

  @override
  String get update_pending => 'Actualización pendiente';

  @override
  String get update_all => 'Actualizar todo';

  @override
  String get backup_and_restore => 'Copia de seguridad y restauración';

  @override
  String get create_backup => 'Crear copia de seguridad';

  @override
  String get backup_now_without_keys => 'Todo menos claves e inicios de sesión';

  @override
  String get backup_now_all => 'Todo, con claves e inicios de sesión';

  @override
  String get back_up_now => 'Hacer copia ahora';

  @override
  String get restore_backup => 'Restaurar copia de seguridad';

  @override
  String get encrypt_backups => 'Cifrar copias de seguridad';

  @override
  String get encrypt_backups_info =>
      'Proteger copias de seguridad con contraseña mediante cifrado AES';

  @override
  String get no_secure_storage => 'No se encontró almacenamiento seguro';

  @override
  String get no_keyring_warning =>
      'Este sistema no dispone de un servicio de llavero (ej. gnome-keyring o kwallet en Linux), por lo que la contraseña no se puede guardar de forma segura.\n\n¿Guardarla sin cifrar en la base de datos local de la aplicación? Cualquiera con acceso a los datos de la app podrá leerla.';

  @override
  String get backup_store_unencrypted => 'Guardar sin cifrar';

  @override
  String get enter_backup_password =>
      'Introduce la contraseña de la copia de seguridad';

  @override
  String get incorrect_password_try_again =>
      'Contraseña incorrecta, inténtalo de nuevo.';

  @override
  String get set_backup_password => 'Crear contraseña de copia de seguridad';

  @override
  String get confirm_password => 'Confirmar contraseña';

  @override
  String get passwords_do_not_match => 'Las contraseñas no coinciden';

  @override
  String get password_required_to_restore =>
      'Se requiere una contraseña para restaurar esta copia de seguridad.';

  @override
  String get backup_frequency => 'Frecuencia de las copias';

  @override
  String get backup_location => 'Ubicación de las copias';

  @override
  String get backup_and_restore_warning_info =>
      'Deberías guardar copias de seguridad también en otros lugares';

  @override
  String get every_6_hours => 'Cada 6 horas';

  @override
  String get every_12_hours => 'Cada 12 horas';

  @override
  String get daily => 'Diariamente';

  @override
  String get every_2_days => 'Cada 2 días';

  @override
  String get weekly => 'Semanalmente';

  @override
  String get restore_sync_question_title => '¿Sincronizar esta restauración?';

  @override
  String get restore_sync_question_message_replace =>
      'Este dispositivo se sincroniza con tus otros dispositivos. ¿Subir ahora la biblioteca restaurada? El contenido de la copia de seguridad reemplaza lo que tienen; los títulos que no incluya se conservan allí. Si no, no se sube nada.';

  @override
  String get restore_sync_question_message_merge =>
      'Este dispositivo se sincroniza con tus otros dispositivos. ¿Sincronizar ahora los cambios de esta restauración? Se conservan los datos más recientes que tengan. Si no, se subirán en la próxima sincronización.';

  @override
  String get restore_sync_question_skip => 'Ahora no';

  @override
  String get restore_sync_question_confirm => 'Sí, sincronizar';

  @override
  String get restore_sync_disabled_question_title =>
      'La sincronización está desactivada';

  @override
  String get restore_sync_disabled_question_message =>
      'La sincronización está apagada. ¿Activarla de nuevo y subir los datos restaurados?';

  @override
  String get restore_sync_question_reenable => 'Sí, reactivar y sincronizar';

  @override
  String get restore_sync_question_keep_disabled => 'Mantener desactivada';

  @override
  String get restore_sync_uploading => 'Sincronizando los datos restaurados…';

  @override
  String get restore_sync_upload_success => 'Datos restaurados sincronizados';

  @override
  String get services => 'Servicios';

  @override
  String get tracking_warning_info =>
      'Lo que lees o ves se envía a estos sitios. Vincula un título con Seguimiento en su página.';

  @override
  String get use_page_tap_zones => 'Tocar los lados pasa página';

  @override
  String get manage_trackers => 'Gestionar servicios de seguimiento';

  @override
  String get restore => 'Restaurar';

  @override
  String get restore_here => 'Restaurar aquí';

  @override
  String get save_as => 'Guardar como';

  @override
  String get backups => 'Copias de seguridad';

  @override
  String get by_name => 'Por nombre';

  @override
  String get chapter_order => 'Orden de capítulos';

  @override
  String get sort_in_order => 'En orden';

  @override
  String get sort_by_date => 'Por fecha';

  @override
  String get sort_by_group => 'Por grupo';

  @override
  String get sort_first_to_last => 'Del primero al último';

  @override
  String get sort_last_to_first => 'Del último al primero';

  @override
  String get sort_oldest_first => 'Más antiguos primero';

  @override
  String get sort_newest_first => 'Más recientes primero';

  @override
  String get sort_a_to_z => 'De la A a la Z';

  @override
  String get sort_z_to_a => 'De la Z a la A';

  @override
  String get use_for_all_manga => 'Usar en todos los mangas';

  @override
  String get use_for_all_novels => 'Usar en todas las novelas';

  @override
  String get use_for_all_anime => 'Usar en todos los animes';

  @override
  String get default_order_changed => 'Orden predeterminado cambiado';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Desplazamiento automático';

  @override
  String get auto_scroll_continuous_only => 'Solo al leer en modo continuo';

  @override
  String get video_audio => 'Audio';

  @override
  String get player => 'Reproductor';

  @override
  String get markEpisodeAsSeenSetting =>
      'En qué momento marcar el episodio como visto';

  @override
  String get mark_duplicate_chapters_read =>
      'Marcar números de capítulos duplicados como leídos';

  @override
  String get skip_read_chapters => 'Omitir capítulos leídos';

  @override
  String get skip_read_chapters_subtitle =>
      'Los botones de capítulo siguiente y anterior pasan por encima de los que ya leíste.';

  @override
  String get skip_filtered_chapters => 'Omitir capítulos filtrados';

  @override
  String get skip_duplicate_chapters => 'Omitir capítulos duplicados';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Lee una copia de cada número de capítulo, del mismo scanlator cuando hay uno.';

  @override
  String get default_playback_speed_length => 'Velocidad predeterminada';

  @override
  String get updateProgressAfterReading =>
      'Actualizar el progreso después de leer';

  @override
  String get no_sources_installed => '¡No hay fuentes instaladas!';

  @override
  String get show_extensions => 'Mostrar extensiones';

  @override
  String get skip_back_forward_by => 'Retroceder y avanzar';

  @override
  String get skip_back_forward_by_info =>
      'En el reproductor, la pantalla de bloqueo y la lectura en voz alta';

  @override
  String get enable_auto_skip => 'Saltar automáticamente';

  @override
  String get aniskip_button_timeout => 'El botón Saltar se queda';

  @override
  String get skip_opening => 'Saltar opening';

  @override
  String get skip_ending => 'Saltar ending';

  @override
  String get skip_recap => 'Saltar resumen';

  @override
  String get openings_endings => 'Openings y endings';

  @override
  String get enable_auto_skip_info =>
      'Si está desactivado, aparece un botón Saltar';

  @override
  String get aniskip_about =>
      'Tiempos marcados por espectadores, para muchos animes';

  @override
  String get aniskip_searching => 'Buscando este episodio…';

  @override
  String get aniskip_no_times => 'No hay tiempos para este episodio';

  @override
  String get aniskip_no_show => 'Serie no encontrada';

  @override
  String get aniskip_failed => 'No se pudo conectar con AniSkip';

  @override
  String get aniskip_show => 'Serie';

  @override
  String get own_skip_times => 'Tiempos propios de la serie';

  @override
  String get own_skip_times_info => 'Se usan cuando AniSkip no tiene tiempos.';

  @override
  String get skip_button_jumps => 'El botón Saltar avanza';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Resumen';

  @override
  String get skip_starts_at => 'Empieza en';

  @override
  String get skip_ending_too_long =>
      'No se salta: el ending debe durar menos de la mitad del episodio';

  @override
  String get skip_ending_too_long_file =>
      'No se salta: el ending debe durar menos de la mitad del archivo';

  @override
  String get opening_skipped => 'Opening saltado';

  @override
  String get ending_skipped => 'Ending saltado';

  @override
  String get recap_skipped => 'Resumen saltado';

  @override
  String get fullscreen => 'Pantalla completa';

  @override
  String get fullscreen_wayland_info =>
      'En Wayland, no se aplica al abrir: poner la ventana en pantalla completa puede congelar la app (un error de Flutter)';

  @override
  String get update_library => 'Actualizar biblioteca';

  @override
  String get update_category => 'Actualizar categoría';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed con error',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running => 'La biblioteca ya se está actualizando';

  @override
  String get next_chapter => 'Siguiente capítulo';

  @override
  String get next_5_chapters => 'Siguientes 5 capítulos';

  @override
  String get next_10_chapters => 'Siguientes 10 capítulos';

  @override
  String get next_25_chapters => 'Siguientes 25 capítulos';

  @override
  String get all_chapters => 'Todos los capítulos';

  @override
  String get next_episode => 'Siguiente episodio';

  @override
  String get next_5_episodes => 'Siguientes 5 episodios';

  @override
  String get next_10_episodes => 'Siguientes 10 episodios';

  @override
  String get next_25_episodes => 'Siguientes 25 episodios';

  @override
  String get all_episodes => 'Todos los episodios';

  @override
  String get cover_saved => 'Portada guardada';

  @override
  String get cover_save_failed => 'No se pudo guardar la portada';

  @override
  String get cover_share_failed => 'No se pudo compartir la portada';

  @override
  String get set_as_cover => 'Establecer como portada';

  @override
  String get use_this_as_cover_art => '¿Usar esto como portada?';

  @override
  String get save => 'Guardar';

  @override
  String get picture_saved => 'Imagen guardada';

  @override
  String get picture_saved_to_photos => 'Imagen guardada en Fotos';

  @override
  String get cover_updated => 'Portada actualizada';

  @override
  String get cover_removed => 'Portada eliminada';

  @override
  String cover_too_large(String size) {
    return 'La imagen de portada supera los 5 MB ($size MB), así que se omitió.';
  }

  @override
  String get all => 'Todo';

  @override
  String tv_category_hidden(Object name) {
    return '«$name» oculta · mantén presionado OK en «Todo» para mostrarla';
  }

  @override
  String get tv_no_hidden_categories => 'No hay categorías ocultas';

  @override
  String get include_subtitles => 'Incluir subtítulos';

  @override
  String get blend_mode_default => 'Por defecto';

  @override
  String get blend_mode_multiply => 'Multiplicar';

  @override
  String get blend_mode_screen => 'Pantalla';

  @override
  String get blend_mode_overlay => 'Superponer';

  @override
  String get blend_mode_colorDodge => 'Sobreexponer color';

  @override
  String get blend_mode_lighten => 'Iluminar';

  @override
  String get blend_mode_colorBurn => 'Quemar color';

  @override
  String get blend_mode_darken => 'Oscurecer';

  @override
  String get blend_mode_difference => 'Diferencia';

  @override
  String get blend_mode_saturation => 'Saturación';

  @override
  String get blend_mode_softLight => 'Luz suave';

  @override
  String get blend_mode_plus => 'Más';

  @override
  String get blend_mode_exclusion => 'Exclusión';

  @override
  String get custom_color_filter => 'Filtro de color personalizado';

  @override
  String get color_filter_blend_mode => 'Modo de mezcla del filtro de color';

  @override
  String get enable_all => 'Activar todo';

  @override
  String get disable_all => 'Desactivar todo';

  @override
  String get font => 'Fuente';

  @override
  String font_download_failed(String name) {
    return 'No se pudo descargar la fuente $name';
  }

  @override
  String get color => 'Color';

  @override
  String get font_size => 'Tamaño de fuente';

  @override
  String get text => 'Texto';

  @override
  String get border => 'Borde';

  @override
  String get background => 'Fondo';

  @override
  String get no_subtite_warning_message =>
      'No tiene efecto porque no hay pistas de subtítulos en este video';

  @override
  String get grid_size => 'Tamaño de la cuadrícula';

  @override
  String n_per_row(Object n) {
    return '$n por fila';
  }

  @override
  String get horizontal_continious => 'Horizontal continuo';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Activar subtítulos';

  @override
  String get subtitles_on_by_default_info =>
      'Si está desactivado, los episodios empiezan sin subtítulos hasta que elijas una pista';

  @override
  String get use_libass => 'Subtítulos con estilo (ASS)';

  @override
  String get use_libass_info =>
      'Muestra los subtítulos con sus fuentes, colores y posiciones. Si está desactivado, todos son texto simple con tu estilo.';

  @override
  String get override_ass_subtitles => 'Usar mi estilo de subtítulos';

  @override
  String get override_ass_subtitles_info =>
      'Aplica tu tamaño y colores a todos los subtítulos, incluidos los ASS. Si está desactivado, usan su estilo predeterminado';

  @override
  String get torrent_stream => 'Transmisión de torrent';

  @override
  String get add_torrent => 'Agregar torrent';

  @override
  String get enter_torrent_hint_text =>
      'Enlace magnet o URL de archivo torrent';

  @override
  String get torrent_url => 'URL del torrent';

  @override
  String get or => 'O';

  @override
  String get advanced => 'Avanzado';

  @override
  String n_hour_ago(Object hour) {
    return 'Hace $hour hora';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'Hace $hours horas';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'Hace $minute minuto';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'Hace $minutes minutos';
  }

  @override
  String n_day_ago(Object day) {
    return 'Hace $day día';
  }

  @override
  String get now => 'ahora';

  @override
  String get storage => 'Almacenamiento';

  @override
  String get cache_cleared => 'Caché borrada';

  @override
  String get clear_cache => 'Borrar caché';

  @override
  String get backup_source_accounts_info =>
      'Las cuentas escritas en la configuración de una fuente solo se guardan si la copia de seguridad tiene contraseña';

  @override
  String get backup_keys_and_sign_ins => 'Claves y sesiones';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Servicios de seguimiento, cookies y claves de traductor, IA y voz';

  @override
  String get backup_keys_locked_note =>
      'El archivo está protegido con contraseña. Nadie puede abrirlo sin ella.';

  @override
  String get backup_lock_title => 'Proteger esta copia';

  @override
  String get backup_lock_info =>
      'Nadie puede abrir el archivo sin esta contraseña, ni siquiera para recuperar tu biblioteca. Guárdala en un lugar seguro.';

  @override
  String get backup_use_saved_password => 'Usar mi contraseña de copias';

  @override
  String get backup_creating => 'Creando la copia de seguridad…';

  @override
  String get backup_opening => 'Abriendo la copia de seguridad…';

  @override
  String get backup_locked_keys_info =>
      'Esta copia contiene claves y sesiones. Ingresa la contraseña con la que se protegió.';

  @override
  String get backup_damaged =>
      'Este archivo de copia de seguridad está dañado o incompleto.';

  @override
  String get backup_holds => 'Esta copia contiene:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count claves',
      one: '1 clave',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookies de $count sitios',
      one: 'Cookies de 1 sitio',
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
      other: 'las cookies de $count sitios',
      one: 'las cookies de 1 sitio',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Este dispositivo tiene datos distintos para: $names.';
  }

  @override
  String get backup_keep_device => 'Conservar las de aquí';

  @override
  String get backup_use_file => 'Usar las de la copia';

  @override
  String get backup_came_along => 'Restaurado:';

  @override
  String get backup_nothing_came => 'No se cambió ninguna sesión ni clave.';

  @override
  String get backup_by_hand =>
      'Queda por hacer a mano: volver a vincular la sincronización si la usas; volver a descargar o importar tus capítulos, episodios y libros; y configurar el lector de libros, cuya configuración guarda cada dispositivo.';

  @override
  String get backup_keys_not_saved =>
      'No se pudieron guardar algunas claves o sesiones en este dispositivo. Vuelve a ingresarlas en Configuración.';

  @override
  String get backup_password_missing =>
      'falta la contraseña en este dispositivo. Vuelve a crearla en \"Copias y sincronización\".';

  @override
  String get create => 'Crear';

  @override
  String get downloads_are_limited_to_wifi =>
      'Las descargas están limitadas solo a Wi-Fi';

  @override
  String get android_proxy_server =>
      'Servidor proxy de Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obtener servidor de sincronización aquí';

  @override
  String get undefined => 'Indefinido';

  @override
  String get remove_extensions_repo => 'Eliminar URL del repositorio';

  @override
  String get url_cannot_be_empty => 'La URL no puede estar vacía';

  @override
  String get repo_url => 'Dirección del repositorio';

  @override
  String get invalid_url_format => 'Formato de URL no válido';

  @override
  String get repo_url_hint =>
      'Índice de un repositorio o dirección de su sitio';

  @override
  String get invalid_repo_source => 'Fuente no válida: quítala';

  @override
  String get clear_all_sources => 'Borrar todas las fuentes';

  @override
  String get clear_all_sources_msg =>
      'Quita todas las fuentes, incluidas las extensiones instaladas';

  @override
  String get clear_all_sources_confirm =>
      'Se borrarán todas las fuentes, incluidas las extensiones instaladas y las que hayas escrito en el editor de código. No se puede deshacer. ¿Continuar?';

  @override
  String get sources_cleared => '¡Fuentes borradas!';

  @override
  String get repo_added => '¡Repositorio de fuentes agregado!';

  @override
  String get repo_already_exists => '¡El repositorio ya existe!';

  @override
  String get add_repo => '¿Agregar repositorio?';

  @override
  String get add_repo_sources_to_add =>
      'Listas de extensiones que se agregarán:';

  @override
  String get add_repo_warning =>
      'Las extensiones de estos repositorios se ejecutan dentro de la app. Agrega solo repositorios en los que confíes.';

  @override
  String get genre_search_library => 'Buscar género en la biblioteca';

  @override
  String get genre_search_source => 'Explorar en la fuente';

  @override
  String get source_not_added => 'La fuente no está instalada';

  @override
  String get chapter_has_no_text => 'Este capítulo no tiene texto.';

  @override
  String get load_own_subtitles => 'Cargar tus propios subtítulos...';

  @override
  String get search_subtitles => 'Buscar subtítulos en línea...';

  @override
  String get find_subtitles => 'Buscar subtítulos';

  @override
  String get subtitle_fits => 'Coincide con este video';

  @override
  String get subtitle_hearing => 'para personas sordas';

  @override
  String get subtitle_first_line => 'Primera línea';

  @override
  String get subtitle_second_line => 'Segunda línea';

  @override
  String get subtitle_by_itself =>
      'Buscar automáticamente los subtítulos del siguiente episodio';

  @override
  String get subtitle_word_timeout => 'sin respuesta';

  @override
  String get subtitle_word_limit => 'límite';

  @override
  String get subtitle_word_refused => 'rechazado';

  @override
  String get subtitle_word_unreachable => 'sin conexión';

  @override
  String get subtitle_word_key => 'clave rechazada';

  @override
  String get subtitle_switch_off => 'Desactivar';

  @override
  String get subtitle_switch_on => 'Activar';

  @override
  String get subtitle_add_key => 'Agregar clave';

  @override
  String get subtitle_change_key => 'Cambiar clave';

  @override
  String get subtitle_keys => 'Claves de las fuentes de subtítulos';

  @override
  String get subtitle_key_added => 'Agregada';

  @override
  String get subtitle_key_missing => 'Sin agregar';

  @override
  String get subtitle_key_unchecked =>
      'Guardada, pero ahora no se pudo comprobar';

  @override
  String get subtitle_key => 'Clave';

  @override
  String get subtitle_second_delay => 'Retraso de la segunda línea';

  @override
  String get learning_line_back => 'Línea anterior';

  @override
  String get learning_line_again => 'Otra vez';

  @override
  String get learning_line_next => 'Línea siguiente';

  @override
  String get learning_hold_to_see => 'Mantén presionado para ver la línea';

  @override
  String get learning_all_lines => 'Todas las líneas';

  @override
  String get learning_search_lines => 'Buscar en las líneas';

  @override
  String get learning_timing => 'Sincronización';

  @override
  String get learning_tap_heard => 'Toca la línea que escuchas';

  @override
  String get learning_tap_heard_info =>
      'El video sigue. Los subtítulos se desplazan para que esta línea salga ahora.';

  @override
  String learning_later(String seconds) {
    return 'Ahora $seconds s más tarde que en el archivo';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Ahora $seconds s antes que en el archivo';
  }

  @override
  String get learning_lines_so_far =>
      'Este subtítulo está dentro del video, así que sus líneas aparecen a medida que suenan';

  @override
  String get learning_lines_pictures =>
      'Estos subtítulos son imágenes y no se pueden listar';

  @override
  String get learning_lines_none => 'No hay subtítulos activados';

  @override
  String get learning_no_words => 'No se encontraron palabras ahí';

  @override
  String get learning_read_failed => 'No se pudo leer la imagen';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositorio no es un índice de extensiones compatible.';

  @override
  String get adding_repo => 'Agregando el repositorio...';

  @override
  String get repo_unreachable =>
      'No se pudo acceder al repositorio. Comprueba tu conexión.';

  @override
  String get end_of_chapter => 'Fin del capítulo';

  @override
  String get chapter_completed => 'Capítulo completado';

  @override
  String get continue_to_next_chapter =>
      'Sigue para leer el siguiente capítulo';

  @override
  String get no_next_chapter => 'No hay siguiente capítulo';

  @override
  String get nothing_to_resume => 'Aún no hay nada que reanudar';

  @override
  String get you_have_finished_reading => 'Has terminado de leer';

  @override
  String get return_to_the_list_of_chapters =>
      'Regresar a la lista de capítulos';

  @override
  String get read_next => 'Leer siguiente';

  @override
  String get watch_next => 'Ver siguiente';

  @override
  String count_left(int count) {
    return 'Quedan $count';
  }

  @override
  String percent_left(int percent) {
    return 'Queda un $percent%';
  }

  @override
  String n_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargados',
      one: '$count descargado',
    );
    return '$_temp0';
  }

  @override
  String n_unread(int count) {
    return '$count sin leer';
  }

  @override
  String n_unwatched(int count) {
    return '$count sin ver';
  }

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleración de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Cámbialo si los videos se traban, muestran fallos o se cierran';

  @override
  String get track_library_navigate => 'Mostrar en la biblioteca';

  @override
  String get track_library_add_confirm =>
      '¿Agregar este título a tu biblioteca?';

  @override
  String get tracker_not_signed_in =>
      'Sin sesión iniciada. Inicia sesión en Configuración > Seguimiento.';

  @override
  String tracker_linked(String tracker) {
    return 'Vinculado a $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Marcar $range como leídos';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Marcar $range como vistos';
  }

  @override
  String get tracker_unlink => 'Desvincular';

  @override
  String get tracker_not_on_list => 'No está en tu lista';

  @override
  String get tracker_checking => 'Consultando tu lista…';

  @override
  String get tracker_check_failed => 'No se pudo consultar tu lista';

  @override
  String tracker_add_as(String tracker) {
    return 'Agregar a $tracker como';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Vas en el episodio $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Vas en el capítulo $number';
  }

  @override
  String get tracker_is_this_it => '¿Es este?';

  @override
  String get tracker_link_it => 'Sí, vincular';

  @override
  String get tracker_search_another => 'Buscar otro';

  @override
  String get tracker_finished => 'Completado';

  @override
  String get format_ona => 'Serie web';

  @override
  String get format_movie => 'Película';

  @override
  String get format_tv => 'Serie de TV';

  @override
  String get format_special => 'Especial';

  @override
  String get format_music => 'Video musical';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Novela ligera';

  @override
  String get tracker_airing => 'En emisión';

  @override
  String get tracker_not_out => 'Aún no estrenado';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired de $count episodios';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Abrir en $tracker';
  }

  @override
  String get tracker_stop_info => 'Tu lista en el sitio se queda como está';

  @override
  String get tracker_remove_from_list => 'Quitar de mi lista';

  @override
  String get tracker_remove_info => 'Borra allí estado, puntuación y fechas';

  @override
  String tracker_removed(String tracker) {
    return 'Quitado de tu lista de $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'No se pudo quitar de tu lista de $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Se dejó de seguir en $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'La temporada $number tiene su propia entrada en $tracker';
  }

  @override
  String get tracker_link => 'Vincular';

  @override
  String tracker_link_season(int number) {
    return 'Vincular la temporada $number';
  }

  @override
  String get tracker_link_all => 'Sí, vincularlas todas';

  @override
  String get tracker_link_all_seasons => 'Vincular todas las temporadas';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Las temporadas de $tracker no coinciden con los episodios de aquí';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'No se cargaron las temporadas de $tracker';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entradas',
      one: '1 entrada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episodios',
      one: '1 episodio',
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
    return 'Tu $here es el número $number de $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Tu $here es el número $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar las $count anteriores como completadas',
      one: 'Marcar la anterior como completada',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Aquí has visto hasta el $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas más',
      one: '1 temporada más',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first a $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Empieza en el episodio $number';
  }

  @override
  String get tracker_begins_title => 'Empieza en el episodio';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas posteriores',
      one: '1 temporada posterior',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas anteriores',
      one: '1 temporada anterior',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Series y películas';

  @override
  String get track_library_switch => 'Cambiar a otro servicio de seguimiento';

  @override
  String get go_back => 'Volver';

  @override
  String get enable_discord_rpc => 'Activar Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Ocultar Discord RPC en modo Incógnito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Mostrar capítulo actual en Discord (requiere reinicio)';

  @override
  String get rpc_show_title => 'Mostrar título actual en Discord';

  @override
  String get rpc_show_cover_image =>
      'Mostrar imagen de portada actual en Discord';

  @override
  String get enable_mpv => 'Activar shaders / scripts de mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Los botones personalizados solo funcionan con esto activado. Toca para abrir Avanzado.';

  @override
  String get mpv_info => 'Soporta scripts .js en mpv/scripts/';

  @override
  String get mpv_redownload => 'Restaurar archivos de mpv';

  @override
  String get mpv_redownload_info =>
      'Sustituye los archivos de configuración antiguos por otros nuevos';

  @override
  String get mpv_download =>
      'mpv necesita sus archivos de configuración. ¿Agregarlos ahora?';

  @override
  String get mpv_reset_message =>
      'Sustituye mpv.conf, input.conf, los shaders y los scripts por los que vienen con la app. Se perderán tus cambios.';

  @override
  String get mpv_config_ready =>
      'Los archivos de configuración de mpv están listos';

  @override
  String get mpv_config_folder_failed =>
      'No se pudo abrir la carpeta de mpv. Comprueba que la app puede usar el almacenamiento.';

  @override
  String get custom_buttons => 'Botones personalizados';

  @override
  String get custom_buttons_info =>
      'Ejecuta código Lua con botones personalizados. Agrega solo código en el que confíes';

  @override
  String get custom_buttons_edit => 'Editar botones personalizados';

  @override
  String get custom_buttons_add => 'Agregar botón personalizado';

  @override
  String get custom_buttons_added => '¡Botón personalizado agregado!';

  @override
  String get custom_buttons_delete => 'Eliminar botón personalizado';

  @override
  String get custom_buttons_text => 'Texto del botón';

  @override
  String get custom_buttons_text_req => 'Texto del botón requerido';

  @override
  String get custom_buttons_js_code => 'Código Lua';

  @override
  String get custom_buttons_js_code_req => 'El código Lua es obligatorio';

  @override
  String get custom_buttons_js_code_long =>
      'Código Lua (al mantener presionado)';

  @override
  String get custom_buttons_startup => 'Código Lua (al iniciar)';

  @override
  String get custom_buttons_add_warning =>
      'Este botón ejecuta el código Lua de abajo en el reproductor de video, que puede acceder a tus archivos y ejecutar programas. Agrégalo solo si confías en el origen de este enlace.';

  @override
  String get enable_gpu_next => 'Activar gpu-next (solo Android)';

  @override
  String get enable_gpu_next_info => 'Un nuevo motor de renderizado de video';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Ninguno';

  @override
  String get use_yuv420p => 'Usar formato de píxeles YUV420P';

  @override
  String get use_yuv420p_info =>
      'Puede solucionar pantallas negras en algunos códecs de video, también puede mejorar el rendimiento a costa de la calidad';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_languages_help =>
      'Un video con varias pistas de audio empieza con el primero de estos idiomas que tenga.';

  @override
  String get enable_audio_pitch_correction =>
      'Activar corrección de tono de audio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Evita que el audio se vuelva agudo a velocidades más rápidas y grave a velocidades más lentas';

  @override
  String get audio_channels => 'Canales de audio';

  @override
  String get audio_channels_auto => 'Automático';

  @override
  String get audio_channels_auto_safe => 'Automático (seguro)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Estéreo';

  @override
  String get audio_channels_reverse_stereo => 'Estéreo invertido';

  @override
  String get volume_boost_cap => 'Límite de amplificación de volumen';

  @override
  String get subtitle_delay => 'Retraso';

  @override
  String get subtitle_timing => 'Sincronización de subtítulos';

  @override
  String get timing => 'Sincronización';

  @override
  String get audio_delay => 'Retraso de audio';

  @override
  String get audio_delay_subtitle =>
      'Reproduce el sonido más tarde (positivo) o más temprano (negativo) que la imagen. Se mantiene de un episodio al siguiente.';

  @override
  String get subtitle_speed => 'Velocidad';

  @override
  String get tracks => 'Pistas';

  @override
  String get playback_speed => 'Velocidad de reproducción';

  @override
  String get shaders => 'Shaders';

  @override
  String get stats_toggle => 'Mostrar/ocultar estadísticas';

  @override
  String stats_page(int page) {
    return 'Página de estadísticas $page';
  }

  @override
  String get clear_shaders => 'Quitar shaders';

  @override
  String get video_fit => 'Ajuste';

  @override
  String get calendar_info =>
      'Las fechas vienen de la fuente, de Bangumi o de AniList. Si no dan ninguna, la fecha se estima a partir de publicaciones anteriores.';

  @override
  String in_n_day(Object days) {
    return 'en $days día';
  }

  @override
  String in_n_days(Object days) {
    return 'en $days días';
  }

  @override
  String get clear_library => 'Limpiar biblioteca';

  @override
  String get clear_library_desc =>
      'Elige borrar todas las entradas de manga, anime y/o novela';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name de $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Colección oficial de Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Colección de Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Temporadas de $title';
  }

  @override
  String get watch_order_select_source => 'Fuente del orden';

  @override
  String get watch_order_incomplete => 'Puede que falten algunos títulos';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episodio $number';
  }

  @override
  String get local_folder_structure => 'Estructura de una carpeta local';

  @override
  String get local_folder => 'Carpetas locales';

  @override
  String get add_local_folder => 'Agregar carpeta local';

  @override
  String get rescan_local_folder =>
      'Reescanear todas las carpetas locales ahora';

  @override
  String get clear_local_library => 'Limpiar biblioteca local';

  @override
  String get clear_local_library_desc =>
      'Quita de la biblioteca las entradas de carpetas y archivos locales';

  @override
  String get clear_local_library_msg =>
      'Esto quita de tu biblioteca las entradas de carpetas y archivos locales. Los títulos de carpetas conservan su progreso de lectura y el siguiente análisis no los vuelve a agregar. Los títulos importados se borran junto con las copias que la app guarda de sus archivos; los archivos de tus carpetas se conservan.';

  @override
  String get custom => 'Personalizado';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Error al crear CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Error al leer imagen de portada: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Error al leer metadatos: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Error al leer portada del capítulo: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Error al leer portada del archivo: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Error al obtener biblioteca local: $error';
  }

  @override
  String get export_metadata => 'Exportar metadatos';

  @override
  String get exported => 'Exportado';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Error al exportar metadatos: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'No se pudo iniciar el servidor Webview de resolución de Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Comprobación de Cloudflare. Agrega una URL de bypass en Configuración > Fuentes.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirado';
  }

  @override
  String get video_list_empty => 'La lista de videos está vacía';

  @override
  String get video_ended_early => 'El video terminó antes de tiempo';

  @override
  String get show_controls => 'Mostrar controles';

  @override
  String get hide_controls => 'Ocultar controles';

  @override
  String could_not_launch_url(Object url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get text_align => 'Alineación del texto';

  @override
  String get text_align_left => 'Alinear a la izquierda';

  @override
  String get text_align_center => 'Centrar';

  @override
  String get text_align_right => 'Alinear a la derecha';

  @override
  String get text_align_justify => 'Justificar';

  @override
  String get line_height => 'Altura de línea';

  @override
  String get show_scroll_percentage => 'Mostrar porcentaje de desplazamiento';

  @override
  String get remove_extra_paragraph_spacing =>
      'Eliminar espaciado extra de párrafos';

  @override
  String select_label_color(Object label) {
    return 'Seleccionar color de $label';
  }

  @override
  String get default_user_agent => 'Agente de usuario predeterminado';

  @override
  String get forceLandscapeMode => 'Forzar modo horizontal';

  @override
  String get remember_player_volume => 'Recordar volumen';

  @override
  String get picture_in_picture => 'Pantalla en pantalla';

  @override
  String get pip_on_leave => 'Pantalla en pantalla al salir';

  @override
  String get pip_on_leave_info =>
      'Al ir a la pantalla de inicio, el video sigue en una ventana pequeña';

  @override
  String get keep_audio_in_background => 'Audio en segundo plano';

  @override
  String get keep_audio_in_background_info =>
      'Al bloquear el teléfono o salir de la app sin pantalla en pantalla, el sonido sigue y se controla desde la pantalla de bloqueo. Si está desactivado, el video se pausa hasta que vuelvas.';

  @override
  String get remember_player_volume_subtitle =>
      'Empieza cada episodio con el volumen con el que terminó el anterior';

  @override
  String get remember_player_brightness => 'Recordar brillo';

  @override
  String get dns_over_https => 'DNS sobre HTTPS (DoH)';

  @override
  String get dns_provider => 'Proveedor DNS';

  @override
  String get tracked => 'En seguimiento';

  @override
  String get auth_unlock_msg => 'Autentifícate para desbloquear Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi está bloqueado';

  @override
  String get authenticating => 'Autenticando...';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get reader_locked_hint =>
      'Pantalla bloqueada. Mantén presionado y toca el candado para desbloquear.';

  @override
  String get security => 'Seguridad';

  @override
  String get auth_to_change_security_setting =>
      'Autentícate para cambiar la configuración de seguridad';

  @override
  String get auth_locked_out =>
      'Demasiados intentos. Espera un momento o desbloquea antes el dispositivo con su código.';

  @override
  String get auth_failed =>
      'No se pudo verificar tu identidad. Inténtalo de nuevo.';

  @override
  String get app_lock => 'Bloqueo de aplicación';

  @override
  String get app_lock_delay => 'Bloquear después de';

  @override
  String get app_lock_delay_immediately => 'Salir de la app';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min fuera';
  }

  @override
  String get app_lock_delay_launch_only => 'Solo al abrir la app';

  @override
  String get secure_screen => 'Pantalla segura';

  @override
  String get secure_screen_subtitle => 'Oculta la app en el selector de apps.';

  @override
  String get secure_screen_subtitle_android =>
      'Oculta la app en el selector de apps, en capturas y en grabaciones de pantalla.';

  @override
  String get secure_screen_never => 'Nunca';

  @override
  String get secure_screen_incognito => 'En modo incógnito';

  @override
  String get secure_screen_always => 'Siempre';

  @override
  String get background_work => 'Trabajo en segundo plano';

  @override
  String get background_work_in_progress => 'Trabajando…';

  @override
  String get background_downloading => 'Descargando';

  @override
  String get background_updating_library => 'Actualizando biblioteca';

  @override
  String get background_restoring => 'Restaurando copia de seguridad';

  @override
  String get background_syncing => 'Sincronizando';

  @override
  String get background_casting => 'Transmitiendo a una TV';

  @override
  String get background_cancel_downloads => 'Cancelar descargas';

  @override
  String get background_stop_update => 'Detener actualización';

  @override
  String get hide_notification_content => 'Ocultar contenido de notificaciones';

  @override
  String get hide_notification_content_subtitle =>
      'Las notificaciones indican lo que hace la app sin nombrar series ni capítulos';

  @override
  String get require_biometric_or_device_credential =>
      'Se requiere autenticación biométrica o credenciales del dispositivo para abrir la aplicación';

  @override
  String get biometric_or_device_credential_not_available =>
      'La autenticación biométrica no está disponible en este dispositivo';

  @override
  String get app_lock_description =>
      'Cuando el bloqueo de aplicación está habilitado, se te pedirá que te autentiques\ncada vez que abras la aplicación o regreses desde el fondo.';

  @override
  String get keep_screen_on => 'Mantener pantalla encendida';

  @override
  String get webtoon_side_padding => 'Relleno lateral de Webtoon';

  @override
  String get show_page_gaps => 'Mostrar espacios entre páginas';

  @override
  String get invert_colors => 'Invertir colores';

  @override
  String get grayscale => 'Escala de grises';

  @override
  String get brightness => 'Brillo';

  @override
  String get video_filters => 'Filtros de video';

  @override
  String get video_filter_contrast => 'Contraste';

  @override
  String get video_filter_saturation => 'Saturación';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Tono';

  @override
  String get volume => 'Volumen';

  @override
  String get contrast => 'Contraste';

  @override
  String get saturation => 'Saturación';

  @override
  String get navigation_layout => 'Diseño de navegación';

  @override
  String get nav_layout_default => 'Predeterminado';

  @override
  String get nav_layout_l_shaped => 'Forma de L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Borde';

  @override
  String get nav_layout_right_and_left => 'Derecha e izquierda';

  @override
  String get nav_layout_disabled => 'Desactivado';

  @override
  String get color_enhancements => 'Mejoras de color';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Promedio por título';

  @override
  String get completion_rate => 'Tasa de finalización';

  @override
  String get watching_time => 'Tiempo dedicado (Anime)';

  @override
  String get reading_time => 'Tiempo dedicado (Manga)';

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
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get read_percentage => 'Porcentaje de lectura';

  @override
  String get watched_percentage => 'Porcentaje visto';

  @override
  String get entries => 'Títulos';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Descarga y configura el servidor proxy necesario para usar las extensiones de Mihon';

  @override
  String get mihon_proxy_server => 'Servidor proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Descarga el paquete del servidor proxy antes de usar extensiones Mihon. El paquete incluye JRE y el archivo JAR del servidor.';

  @override
  String get checking_files => 'Comprobando archivos';

  @override
  String get files_installed => 'Archivos instalados';

  @override
  String get files_missing => 'Archivos faltantes';

  @override
  String get update_files => 'Actualizar archivos';

  @override
  String get up_to_date => 'Actualizado';

  @override
  String get detect_files_in_selected_folder =>
      'Detectar archivos en la carpeta seleccionada';

  @override
  String get preparing_download => 'Preparando descarga...';

  @override
  String get install_location => 'Ubicación de instalación';

  @override
  String get jre_executable => 'Ejecutable JRE';

  @override
  String get extension_server_jar => 'JAR de servidor de extensiones';

  @override
  String get installed_version => 'Versión instalada';

  @override
  String get latest_version => 'Última versión';

  @override
  String get set_proxy_address => 'Establecer dirección proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'No hay una versión más reciente del servidor proxy disponible.';

  @override
  String get could_not_check_proxy_server_updates =>
      'No se pudo comprobar si hay actualizaciones del servidor proxy.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'El paquete descargado no contiene los archivos esperados.';

  @override
  String get extension_server_files_ready =>
      'Archivos del servidor de extensiones listos.';

  @override
  String get select_extension_server_folder =>
      'Seleccionar carpeta del servidor de extensiones';

  @override
  String get selected_folder_does_not_exist =>
      'La carpeta seleccionada no existe.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'No se encontraron archivos en la carpeta seleccionada.';

  @override
  String get extension_server_files_linked =>
      'Archivos del servidor vinculados.';

  @override
  String get extension_server_action_failed =>
      'No funcionó. Comprueba tu conexión y que se pueda escribir en la carpeta, e inténtalo de nuevo.';

  @override
  String get proxy_server_ip_hint =>
      'IP del servidor (ej: 10.0.0.5 o https://example.com)';

  @override
  String get not_configured => 'No configurado';

  @override
  String get stop => 'Detener';

  @override
  String get webview => 'Vista web';

  @override
  String get website => 'Sitio web';

  @override
  String get sort_and_display => 'Orden y visualización';

  @override
  String get groups => 'Grupos';

  @override
  String go_to_number(String number) {
    return 'Ir al $number';
  }

  @override
  String get go_to_chapter => 'Ir al capítulo';

  @override
  String get go_to_episode => 'Ir al episodio';

  @override
  String get number_word => 'Número';

  @override
  String get go => 'Ir';

  @override
  String get not_installed => 'no instalada';

  @override
  String get read_more => 'Más';

  @override
  String get read_less => 'Menos';

  @override
  String get tts => 'Texto a voz';

  @override
  String get tts_speed => 'Velocidad';

  @override
  String get tts_pitch => 'Tono';

  @override
  String get tts_read_on => 'Seguir con el capítulo siguiente';

  @override
  String get tts_language => 'Idioma';

  @override
  String get tts_stop => 'Detener';

  @override
  String get tts_play => 'Reproducir';

  @override
  String get tts_pause => 'Pausar';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Siguiente frase';

  @override
  String tts_error(String message) {
    return 'Error al leer en voz alta: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Descargar el diccionario para los significados ($size)';
  }

  @override
  String get story_so_far => 'La historia hasta ahora';

  @override
  String get bar_story => 'Historia';

  @override
  String get story_who => '¿Quién es?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Hasta el capítulo $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'aparece por primera vez en el capítulo $chapter';
  }

  @override
  String get story_up_to_page => 'Hasta esta página';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Leído hace $weeks semanas',
      one: 'Leído hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Todos los lugares';

  @override
  String get story_ask_more => 'Preguntar más';

  @override
  String get story_longer => 'Más largo';

  @override
  String get story_nothing => 'No hay texto en que basarse hasta esta página';

  @override
  String story_sent(String service) {
    return '$service recibe partes del libro hasta esta página, su título y autor, y tus preguntas.';
  }

  @override
  String get story_sent_free =>
      'Google puede usar lo que envían las claves gratuitas para mejorar sus productos.';

  @override
  String get tts_dialogue_voice => 'Voz para los diálogos';

  @override
  String get tts_dialogue_voice_info =>
      'Otra voz para lo que va entre comillas';

  @override
  String get tts_dialogue_voice_off => 'Una sola voz lee todo';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Párrafo $current de $total';
  }

  @override
  String get tts_default => 'Predeterminado';

  @override
  String get tts_azure => 'Voces de Azure';

  @override
  String get tts_azure_about =>
      'Voces naturales, como Ava, Andrew, 晓晓 y 云希, con tu propia clave gratuita';

  @override
  String get tts_azure_key => 'Clave de voz';

  @override
  String get tts_azure_region => 'Región';

  @override
  String get tts_azure_check => 'Comprobar';

  @override
  String tts_azure_ok(int count) {
    return 'La clave funciona: hay $count voces disponibles.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Este mes: $used de 500.000 caracteres gratis';
  }

  @override
  String get tts_azure_help =>
      'Crea un recurso de Voz en el portal de Azure; su nivel gratuito F0 cubre 500.000 caracteres al mes.';

  @override
  String tts_azure_fallback(String message) {
    return 'La voz de Azure no está disponible, así que sigue la del sistema: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech rechazó la clave. Comprueba la clave y la región.';

  @override
  String get azure_fail_refused =>
      'Azure Speech rechazó la solicitud: la clave, la región o los caracteres gratis del mes.';

  @override
  String get azure_fail_limit =>
      'Se alcanzó la cuota o el límite de frecuencia de Azure Speech.';

  @override
  String get azure_fail_voice =>
      'Azure Speech no aceptó la solicitud; comprueba que la voz exista en esta región.';

  @override
  String get azure_fail_timeout => 'Azure Speech tardó demasiado en responder.';

  @override
  String get azure_fail_network =>
      'No se pudo conectar con Azure Speech. Comprueba la conexión y la región.';

  @override
  String azure_fail_other(String reason) {
    return 'Error de Azure Speech: $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech envió una lista ilegible.';

  @override
  String get azure_fail_no_audio => 'Azure Speech no envió audio.';

  @override
  String get azure_fail_key_removed => 'Se quitó la clave de Azure Speech.';

  @override
  String get tts_fail_refused => 'El sistema no aceptó el texto.';

  @override
  String get tts_fail_no_voice =>
      'No hay ninguna voz instalada en este dispositivo.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'No se pudo guardar el audio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'No se pudo leer el audio.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'No se pudo reproducir el audio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'No hay imágenes en la carpeta: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'No hay imágenes en el archivo: $path';
  }

  @override
  String get book_not_a_book => 'No es un archivo de libro';

  @override
  String get book_no_package => 'Falta el documento del paquete';

  @override
  String book_part_unreadable(String part) {
    return 'No se puede leer $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Imagen no cargada: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'No alejar en tiras largas';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Doble toque para zoom en Webtoon';

  @override
  String get navigate_to_pan => 'Recorrer páginas ampliadas';

  @override
  String get navigate_to_pan_subtitle =>
      'Al pasar página, primero se recorre la página ampliada';

  @override
  String get split_wide_pages => 'Dividir páginas dobles';

  @override
  String get dual_page_invert => 'Invertir mitad de páginas cortadas';

  @override
  String get dual_page_rotate_to_fit => 'Rotar para ajustar';

  @override
  String get dual_page_rotate_to_fit_invert => 'Invertir dirección de rotación';

  @override
  String get double_page_single_first_page => 'Primera página individual';

  @override
  String get double_page_single_first_page_subtitle =>
      'Mostrar la primera página sola en el modo de doble página';

  @override
  String get double_page_auto => 'Doble página automática';

  @override
  String get double_page_auto_subtitle =>
      'Cambiar automáticamente al modo de doble página en horizontal';

  @override
  String get landscape_zoom => 'Zoom automático en horizontal';

  @override
  String get zoom_start_position => 'Posición inicial del zoom';

  @override
  String get zoom_start_left => 'Izquierda';

  @override
  String get zoom_start_right => 'Derecha';

  @override
  String get zoom_start_center => 'Centro';

  @override
  String get tapping_inversion => 'Inversión de toque';

  @override
  String get tapping_inversion_none => 'Ninguno';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertical';

  @override
  String get tapping_inversion_both => 'Ambos';

  @override
  String get flash_on_page_change => 'Destello al cambiar de página';

  @override
  String get flash_on_page_change_subtitle => 'Asistente anti-retención AMOLED';

  @override
  String get flash_color => 'Color del destello';

  @override
  String get flash_color_black => 'Negro';

  @override
  String get flash_color_white => 'Blanco';

  @override
  String get flash_color_white_black => 'Blanco y Negro';

  @override
  String get show_navigation_overlay_on_start =>
      'Mostrar zonas táctiles al abrir';

  @override
  String get reader_hide_threshold => 'Desplazamiento que oculta los controles';

  @override
  String get reader_hide_threshold_highest => 'Muy corto (5 px)';

  @override
  String get reader_hide_threshold_high => 'Corto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Largo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Muy largo (47 px)';

  @override
  String get error_no_pages_available => 'Error: no hay páginas disponibles';

  @override
  String get app_ui_scale => 'Tamaño del texto';

  @override
  String get app_ui_scale_subtitle =>
      'Agranda o reduce textos, botones e iconos';

  @override
  String get allow_concurrent_downloads => 'Permitir descargas concurrentes';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Descarga de varias fuentes a la vez. Cada fuente sigue dando un capítulo cada vez.';

  @override
  String get download_delay => 'Retraso de descarga';

  @override
  String get download_delay_subtitle =>
      'Desactivado. Agrega una espera con variación aleatoria entre capítulos para no saturar las fuentes.';

  @override
  String get save_search => 'Guardar búsqueda';

  @override
  String get saved_searches => 'Búsquedas guardadas';

  @override
  String get enter_search_to_save_first =>
      'Ingresa primero una búsqueda para guardarla';

  @override
  String get no_saved_searches =>
      'Aún no hay búsquedas guardadas para esta fuente.\nHaz una búsqueda y elige \"Guardar búsqueda\".';

  @override
  String get source => 'Fuente';

  @override
  String get something_went_wrong => 'Algo salió mal';

  @override
  String get failed_offline => 'Sin conexión a Internet';

  @override
  String get failed_offline_advice =>
      'Se cargará automáticamente cuando vuelvas a tener conexión.';

  @override
  String failed_not_answering(String name) {
    return '$name no responde';
  }

  @override
  String get failed_not_answering_advice =>
      'Puede que esté caído por un momento. En este dispositivo no hay ningún problema.';

  @override
  String get startup_failed => 'Tabiyomi no pudo completar el inicio';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes sin resultados',
      one: '1 fuente sin resultados',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes no se cargaron',
      one: '1 fuente no se cargó',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done de $total han respondido';
  }

  @override
  String get no_titles_match => 'Ningún título coincide';

  @override
  String get search_by_hand => 'Buscar a mano';

  @override
  String get change_try_another_name => 'Prueba con otro nombre';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes encontraron otros títulos',
      one: '1 fuente encontró otros títulos',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name y $count más siguen buscando';
  }

  @override
  String change_searching_one(String name) {
    return '$name sigue buscando';
  }

  @override
  String change_newest(String date) {
    return 'el más nuevo: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list y $last';
  }

  @override
  String change_only(String ranges) {
    return 'Solo $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Sin episodio $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Sin capítulo $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Tiene tu episodio $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Tiene tu capítulo $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Vas por el episodio $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Vas por el capítulo $number';
  }

  @override
  String get import_mode_title => '¿Cómo importar esto?';

  @override
  String get import_mode_message =>
      'Elige si deseas fusionar esta copia de seguridad en tu biblioteca actual o reemplazar toda tu biblioteca con ella.';

  @override
  String get import_mode_keep_existing => 'Combinar';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Agrega series nuevas y actualiza las coincidentes. No se quita nada de tu biblioteca, y tu configuración y extensiones se quedan como están.';

  @override
  String get import_mode_replace => 'Reemplazar';

  @override
  String get import_mode_replace_subtitle =>
      'Elimina toda tu biblioteca actual y la reemplaza con esta copia de seguridad';

  @override
  String get replace_summary_title => 'Listo para reemplazar tu biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Esto eliminará toda tu biblioteca actual ($currentCount series) y la reemplazará con $backupCount series de esta copia. Solo se puede deshacer restaurando un estado anterior.';
  }

  @override
  String get replace_summary_confirm => 'Reemplazar';

  @override
  String replace_result_message(Object count) {
    return 'Se reemplazó tu biblioteca por la de la copia de seguridad. Series: $count.';
  }

  @override
  String get category_conflict_title => 'Categorías existentes encontradas';

  @override
  String get category_conflict_message =>
      'La copia contiene categorías que ya tienes. Las marcadas reciben sus títulos; los títulos de las demás entran sin categoría.';

  @override
  String get source_conflict_title => 'Fuentes no encontradas';

  @override
  String get source_conflict_message =>
      'Estas fuentes de la copia no coinciden con ninguna extensión instalada. Conserva el nombre original o migra a una extensión instalada para permitir actualizaciones.';

  @override
  String get source_conflict_keep =>
      'Mantener nombre original (sin fuente activa)';

  @override
  String get import_summary_title => 'Listo para importar';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: 'se agregarán $newChapters capítulos nuevos',
      one: 'se agregará 1 capítulo nuevo',
    );
    return 'Series nuevas: $newSeries; series existentes que se actualizarán: $updatedSeries; $_temp0. No se quitará nada de lo que ya está en tu biblioteca.';
  }

  @override
  String get import_summary_confirm => 'Importar';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novelas',
      one: '1 novela',
    );
    return '$manga manga, $anime anime y $_temp0 en esta copia.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros locales',
      one: '1 libro local',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros locales',
      one: '1 libro local',
    );
    return '$_temp0; carpetas sin configurar aquí: $folders.';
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
      other: '$newChapters capítulos nuevos agregados',
      one: '1 capítulo nuevo agregado',
    );
    return 'Series nuevas importadas: $newSeries; existentes actualizadas: $updatedSeries; $_temp0.';
  }

  @override
  String get roll_back => 'Revertir cambios';

  @override
  String get roll_back_confirm_message =>
      'Esto restaura tu biblioteca a la instantánea de seguridad tomada justo antes de este cambio, deshaciendo todo lo realizado.';

  @override
  String get restore_without_safety_copy_title =>
      'Sin copia de seguridad previa';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'No se pudo guardar tu biblioteca actual ($reason), así que esta restauración no se puede revertir. ¿Restaurar igualmente?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restaurar igualmente';

  @override
  String get roll_back_done => 'Revertido a la instantánea previa al cambio.';

  @override
  String get roll_back_undo_description => 'Antes de revertir';

  @override
  String get restoring_backup => 'Restaurando tu biblioteca…';

  @override
  String get roll_back_last_change => 'Revertir último cambio';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantánea: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Cambios recientes que se pueden revertir: $count';
  }

  @override
  String get delete_source_title => 'Eliminar fuente y sus títulos';

  @override
  String get delete_source_subtitle =>
      'Elige una fuente y quita de tu biblioteca todos sus títulos, con sus capítulos, descargas, historial y seguimiento';

  @override
  String get delete_source_pick_title => 'Elige una fuente para eliminar';

  @override
  String get delete_source_empty =>
      'No se encontraron fuentes en tu biblioteca.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '¿Eliminar $sourceName?';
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
      other: '$chapterCount capítulos',
      one: '1 capítulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas del historial',
      one: '1 entrada del historial',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de actualizaciones',
      one: '1 entrada de actualizaciones',
    );
    return 'Se eliminarán permanentemente $mangaCount títulos, $_temp0, $_temp1 y $_temp2. Los vínculos de seguimiento se conservan. Solo se puede deshacer revirtiendo.';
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
      other: '$chapterCount episodios',
      one: '1 episodio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas del historial',
      one: '1 entrada del historial',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de actualizaciones',
      one: '1 entrada de actualizaciones',
    );
    return 'Se eliminarán permanentemente $mangaCount títulos, $_temp0, $_temp1 y $_temp2. Los vínculos de seguimiento se conservan. Solo se puede deshacer revirtiendo.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Eliminar también la extensión instalada';

  @override
  String get delete_source_keep_history => 'Conservar historial de lectura';

  @override
  String get delete_source_keep_downloads => 'Conservar registros de descargas';

  @override
  String get delete_source_button => 'Eliminar';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Se eliminaron $mangaCount títulos de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'No se pudo eliminar la fuente: $reason';
  }

  @override
  String get merge_manga_title => 'Combinar títulos duplicados';

  @override
  String get merge_manga_subtitle =>
      'Busca títulos con el mismo nombre en una misma fuente, como los que quedan al combinar dos fuentes, y los une en uno';

  @override
  String get merge_manga_none_found =>
      'No se encontraron títulos que parezcan duplicados.';

  @override
  String get merge_manga_pick_title => 'Posibles títulos duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      '¿En cuál deben combinarse los demás?';

  @override
  String get merge_manga_choose_primary_message =>
      'Los demás se combinan en el que elijas.';

  @override
  String get merge_manga_button => 'Combinar';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se combinaron $count títulos duplicados en $mangaName.',
      one: 'Se combinó $count título duplicado en $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'No se pudieron combinar los títulos: $reason';
  }

  @override
  String get merge_preview_title => 'Confirmar combinación';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters capítulos encontrados en las otras entradas. $duplicateChapters son duplicados y se descartarán (manteniendo la copia con progreso); $keptChapters se agregarán. $duplicateTracks enlace(s) de seguimiento duplicados también se descartarán.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episodios encontrados en las otras entradas. $duplicateChapters son duplicados y se descartarán (manteniendo la copia con progreso de visualización); $keptChapters se agregarán. $duplicateTracks enlace(s) de seguimiento duplicados también se descartarán.';
  }

  @override
  String get memory_overlay => 'Mostrar uso de memoria';

  @override
  String get memory_overlay_subtitle =>
      'Lectura en vivo del consumo de memoria de la app. Para medir en el dispositivo en lugar de adivinar: obsérvalo al desplazarte por la biblioteca o leer un capítulo.';

  @override
  String get error_reports => 'Informes de errores';

  @override
  String get error_reports_subtitle =>
      'Errores detectados por la app y forma de notificarlos';

  @override
  String get error_reports_empty => 'Todo funciona correctamente';

  @override
  String get error_reports_empty_hint =>
      'Los errores detectados se guardan aquí para que puedas informarlos.';

  @override
  String get error_reports_likely_cause => 'Causa probable';

  @override
  String get error_cause_browser_check =>
      'La fuente está protegida por Cloudflare y no se superó la comprobación. Abrir la fuente una vez en el navegador integrado suele solucionarlo.';

  @override
  String get error_cause_network =>
      'La app no pudo conectarse a la red o no se pudo acceder a la fuente.';

  @override
  String get error_cause_timeout =>
      'Una solicitud tardó demasiado en recibir respuesta.';

  @override
  String get error_cause_certificate =>
      'No se pudo establecer la conexión segura con la fuente.';

  @override
  String get error_cause_nested_write =>
      'Se ejecutó una escritura en la base de datos dentro de otra. Es un error de la app, no algo que hayas hecho tú.';

  @override
  String get error_cause_database => 'La base de datos rechazó una operación.';

  @override
  String get error_cause_file =>
      'No se pudo leer o escribir un archivo, a menudo por un permiso de almacenamiento.';

  @override
  String get error_cause_image =>
      'No se pudo cargar una imagen. Puede que la fuente necesite encabezados que la extensión no está enviando, o que el enlace haya expirado.';

  @override
  String get error_cause_unsupported =>
      'Algo que la app pidió no está implementado en esta plataforma.';

  @override
  String get error_cause_assumption =>
      'La app dio por hecho que había algo que no estaba. Es un error de la app.';

  @override
  String get error_reports_report => 'Informar en GitHub';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado al portapapeles';

  @override
  String get clear => 'Limpiar';

  @override
  String get error_reports_extension_failure =>
      'Esto proviene de una extensión, no de Tabiyomi. Las extensiones las desarrollan y mantienen quienes administran el repositorio desde el que instalaste esta fuente, así que la solución debe llegar de allí. El nombre de la fuente y lo que estabas abriendo son los detalles útiles que puedes darles.';

  @override
  String get error_reports_already_reported => 'Ya reportado';

  @override
  String get error_reports_expected_failure =>
      'Esto suele deberse a la fuente o a la red más que a la app: un enlace expirado, un servidor caído o una desconexión. Solo vale la pena reportarlo si sigue sucediendo en una fuente que funciona en otros lugares.';

  @override
  String get share_unavailable_copied =>
      'La función de compartir no está disponible en esta plataforma, por lo que se copió al portapapeles.';

  @override
  String get onboarding_title => 'Bienvenido a Tabiyomi';

  @override
  String get onboarding_language_title => 'Elige tu idioma';

  @override
  String get onboarding_language_body =>
      'Tabiyomi se muestra en este idioma. Puedes cambiarlo más tarde en Apariencia.';

  @override
  String get onboarding_libraries_body =>
      'Elige lo que lees y ves. Lo demás queda oculto y puedes cambiarlo después en Apariencia.';

  @override
  String get onboarding_next => 'Siguiente';

  @override
  String get onboarding_restore => 'Restaurar una copia de seguridad';

  @override
  String get onboarding_pair => 'Vincular con otro dispositivo';

  @override
  String get onboarding_coming_from => '¿Ya usas Tabiyomi, Mangayomi o Mihon?';

  @override
  String get onboarding_open_files => 'Abrir archivos';

  @override
  String get onboarding_local_folder => 'Agregar una carpeta';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas ya configuradas',
      one: '1 carpeta ya configurada',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime y novelas son compatibles. Cada título irá a la biblioteca correcta según su contenido.';

  @override
  String get onboarding_local_scanning => 'Escaneando la carpeta';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos encontrados',
      one: '1 título encontrado',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Eliminar esa carpeta';

  @override
  String get onboarding_local_in_downloads =>
      'Esa es la carpeta de descargas de la app. Agregarla crea una segunda copia local de una biblioteca que la app ya gestiona.';

  @override
  String get onboarding_local_empty =>
      'No se encontró nada. Elige la carpeta que contiene tus carpetas de manga, no un manga individual.';

  @override
  String get onboarding_repo_failed =>
      'No se pudo leer ese repositorio. Comprueba la dirección y tu conexión.';

  @override
  String get onboarding_repo_title => 'Agregar una fuente';

  @override
  String get onboarding_body =>
      'Tabiyomi no tiene fuentes propias. Agrega un repositorio con su dirección o abre archivos que ya tengas.';

  @override
  String get onboarding_add => 'Agregar repositorio';

  @override
  String get onboarding_skip => 'Omitir por ahora';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Puedes agregar una más tarde en Configuración, en Fuentes.';

  @override
  String get onboarding_replay => 'Mostrar pantalla de bienvenida';

  @override
  String get onboarding_replay_subtitle =>
      'Vuelve a abrir la pantalla de bienvenida inicial';

  @override
  String global_search_no_sources(String itemType) {
    return 'No hay fuentes de $itemType instaladas.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Agrega un repositorio en Explorar e instala una extensión para él.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes',
      one: '1 fuente',
    );
    return 'Tienes $_temp0 para esto, pero solo se buscan las fijadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fija alguna o desactiva «Incluir solo fuentes fijadas» en Configuración > Fuentes.';

  @override
  String get global_search_all_nsfw =>
      'Todas tus fuentes para esto están marcadas como NSFW y están ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Activa las fuentes NSFW en Configuración > Fuentes para buscar en ellas.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'No se encontraron títulos relacionados para esta obra.';

  @override
  String get related_in_order => 'En orden';

  @override
  String get related_same_story => 'La misma historia';

  @override
  String get related_if_you_like => 'Si te gusta esto';

  @override
  String get related_you_are_here => 'Estás aquí';

  @override
  String get related_in_your_library => 'en tu biblioteca';

  @override
  String get related_seen => 'visto';

  @override
  String get related_read => 'leído';

  @override
  String related_n_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vistos',
      one: '$count visto',
    );
    return '$_temp0';
  }

  @override
  String related_n_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leídos',
      one: '$count leído',
    );
    return '$_temp0';
  }

  @override
  String get relation_sequel => 'Secuela';

  @override
  String get relation_prequel => 'Precuela';

  @override
  String get relation_parent => 'Historia principal';

  @override
  String get relation_side_story => 'Historia paralela';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versión alternativa';

  @override
  String get auto_library_update => 'Actualizaciones automáticas de biblioteca';

  @override
  String get auto_library_update_never => 'Nunca';

  @override
  String get auto_library_update_12_hours => 'Cada 12 horas';

  @override
  String get auto_library_update_daily => 'Diariamente';

  @override
  String get auto_library_update_2_days => 'Cada 2 días';

  @override
  String get auto_library_update_weekly => 'Semanalmente';

  @override
  String get auto_library_update_wifi_only => 'Solo con Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Las actualizaciones automáticas y en segundo plano esperan a que haya Wi-Fi';

  @override
  String get library_update_restrictions => 'Omitir al actualizar';

  @override
  String get library_update_skip_ended =>
      'Terminadas, con todos los episodios o capítulos aquí';

  @override
  String get library_update_skip_unread => 'Series con capítulos sin leer';

  @override
  String get library_update_skip_not_started => 'Series no iniciadas';

  @override
  String get library_update_restrictions_subtitle =>
      'Se aplica a cada actualización de la biblioteca. Las categorías configuradas para omitir actualizaciones también se excluyen cuando se actualiza toda la biblioteca. Un título terminado se sigue revisando una vez al mes.';

  @override
  String get library_update_restrictions_none => 'Ninguna';

  @override
  String get padding => 'Espaciado';

  @override
  String get page_mode => 'Modo de página';

  @override
  String get single_page => 'Página única';

  @override
  String get double_page => 'Doble página';

  @override
  String get speed => 'Velocidad';

  @override
  String get speed_slider => 'Control de velocidad';

  @override
  String get speed_step => 'Paso';

  @override
  String get speed_slowest => 'Más lenta';

  @override
  String get speed_fastest => 'Más rápida';

  @override
  String get player_sleep => 'Temporizador';

  @override
  String sound_chapter_of(int current, int total) {
    return 'capítulo $current de $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Quedan $left de $total';
  }

  @override
  String get sound_text_add => 'Agregar el texto';

  @override
  String get sound_text_none => 'Todavía no hay texto';

  @override
  String get sound_text_none_hint =>
      'Un archivo de subtítulos con el mismo nombre junto al audio se toma solo.';

  @override
  String get sound_text_back => 'Volver a la voz';

  @override
  String get sound_text_bad => 'No se encontró texto en ese archivo';

  @override
  String get sound_text_show => 'Mostrar el texto';

  @override
  String get sound_text_cover => 'Mostrar la portada';

  @override
  String get sound_text_replace => 'Cambiar el texto';

  @override
  String get sound_text_remove => 'Quitar el texto';

  @override
  String get sound_from_files => 'Desde Archivos';

  @override
  String get sound_listen_elsewhere =>
      'Un iPhone o un Mac con la versión 26 o posterior puede escuchar con un EPUB o TXT del libro.';

  @override
  String get sound_listen_download =>
      'Descarga primero el audio para escucharlo';

  @override
  String get sound_listening_this => 'Escuchando este capítulo';

  @override
  String sound_listening(int percent) {
    return 'Escuchando · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Preparando el idioma · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% escuchado';
  }

  @override
  String get sound_listen_go_on => 'Seguir escuchando';

  @override
  String get sound_listen_stop => 'Dejar de escuchar';

  @override
  String get sound_listen_no_match =>
      'No se encontraron las palabras del libro en este audio';

  @override
  String get sound_listen_system => 'Este dispositivo no puede escuchar';

  @override
  String get sound_listen_language =>
      'Este dispositivo no puede escuchar en el idioma del libro';

  @override
  String get sound_listen_model_failed => 'No se pudo obtener el idioma';

  @override
  String get sound_listen_sound => 'No se pudo leer el sonido de este archivo';

  @override
  String get sound_listen_book_bad => 'No se pudo leer ese libro';

  @override
  String get sound_listen_no_books =>
      'No hay ningún libro EPUB o TXT en la biblioteca ni en la carpeta local';

  @override
  String get background_listening => 'Escuchando un libro';

  @override
  String get sound_position => 'Posición';

  @override
  String sound_left_in_book(String time) {
    return '$time para acabar el libro';
  }

  @override
  String sound_left_in_file(String time) {
    return '$time para acabar este archivo';
  }

  @override
  String get more_settings => 'Más configuración';

  @override
  String get player_skip => 'Saltar';

  @override
  String get player_full => 'Completa';

  @override
  String get theme_dark => 'Oscuro';

  @override
  String get theme_light => 'Claro';

  @override
  String get theme_black => 'Negro';

  @override
  String get theme_sepia => 'Sepia';

  @override
  String get decrease => 'Disminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get chapter_swipe_actions => 'Acciones al deslizar capítulo';

  @override
  String get chapter_swipe_start => 'Deslizar a la derecha';

  @override
  String get chapter_swipe_end => 'Deslizar a la izquierda';

  @override
  String get chapter_swipe_toggle_bookmark => 'Alternar marcador';

  @override
  String get chapter_swipe_toggle_read => 'Marcar leído/no leído';

  @override
  String get chapter_swipe_download => 'Descargar';

  @override
  String get chapter_swipe_disabled => 'Desactivado';

  @override
  String get update_errors => 'Errores de actualización';

  @override
  String get no_update_errors => 'Sin errores de actualización';

  @override
  String get clear_all => 'Borrar todo';

  @override
  String get dismiss => 'Descartar';

  @override
  String get previous_episode => 'Episodio anterior';

  @override
  String get clear_logs => 'Borrar registros';

  @override
  String get bold => 'Negrita';

  @override
  String get italic => 'Cursiva';

  @override
  String get color_yellow => 'Amarillo';

  @override
  String get color_cyan => 'Cian';

  @override
  String get color_green => 'Verde';

  @override
  String get color_orange => 'Naranja';

  @override
  String get continue_watching => 'Seguir viendo';

  @override
  String get search_your_anime => 'Busca en tus animes';

  @override
  String get category => 'Categoría';

  @override
  String get hidden_categories => 'Categorías ocultas';

  @override
  String get new_category => 'Nueva categoría';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Filas';

  @override
  String get genre_rows => 'Filas por género';

  @override
  String get share_backup_file =>
      'Compartir archivo de copia de seguridad de Tabiyomi';

  @override
  String get close => 'Cerrar';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para evitar Cloudflare';

  @override
  String get custom_doh_url => 'URL de DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Una dirección https de un servidor DNS-over-HTTPS, como https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Diseño de TV solo de anime';

  @override
  String get anime_only_beta => 'Solo anime (beta)';

  @override
  String get tv_home_beta => 'Inicio para TV (beta)';

  @override
  String get tv_player_beta => 'Reproductor para TV (beta)';

  @override
  String get mark_as_read => 'Marcar como leído';

  @override
  String get mark_as_unread => 'Marcar como no leído';

  @override
  String get mark_as_seen => 'Marcar como visto';

  @override
  String get mark_as_unseen => 'Marcar como no visto';

  @override
  String get mark_previous_as_seen => 'Marcar anteriores como vistos';

  @override
  String get mark_all_as_seen => 'Marcar todo como visto';

  @override
  String get marked_as_unread => 'Marcado como no leído';

  @override
  String get marked_as_seen => 'Marcado como visto';

  @override
  String get marked_as_unseen => 'Marcado como no visto';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como vistos',
      one: '1 título marcado como visto',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como no vistos',
      one: '1 título marcado como no visto',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Marcar';

  @override
  String get remove_bookmark => 'Quitar marca';

  @override
  String get previous_chapter => 'Capítulo anterior';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get go_forward => 'Avanzar';

  @override
  String get invert_selection => 'Invertir selección';

  @override
  String get select_between => 'Seleccionar entre';

  @override
  String get show_password => 'Mostrar contraseña';

  @override
  String get hide_password => 'Ocultar contraseña';

  @override
  String get always_on_top => 'Siempre encima';

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Activar sonido';

  @override
  String get exit_fullscreen => 'Salir de pantalla completa';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausar';

  @override
  String get switch_tracker => 'Cambiar de servicio';

  @override
  String get rename => 'Renombrar';

  @override
  String get show_category => 'Mostrar categoría';

  @override
  String get hide_category => 'Ocultar categoría';

  @override
  String get skip_updates => 'Omitir al actualizar la biblioteca';

  @override
  String get show_repository => 'Mostrar repositorio';

  @override
  String get hide_repository => 'Ocultar repositorio';

  @override
  String get repository_not_answering => 'no responde';

  @override
  String get repositories_note =>
      'Basta con una dirección: todo lo que tenga de manga, anime y novelas aparece en Explorar';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones',
      one: '1 actualización',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get set_as_default => 'Establecer como predeterminado';

  @override
  String get change_display_mode => 'Cambiar modo de visualización';

  @override
  String get activity => 'Actividad';

  @override
  String get continue_reading => 'Continuar';

  @override
  String get show_continue_shelf => 'Mostrar lo que estás leyendo';

  @override
  String get show_active_filters => 'Mostrar filtros activos';

  @override
  String get excluded => 'Excluido';

  @override
  String get remove_filter => 'Quitar filtro';

  @override
  String get current_chapter => 'Capítulo actual';

  @override
  String get current_episode => 'Episodio actual';

  @override
  String get series => 'Series';

  @override
  String get chapters_read => 'Capítulos leídos';

  @override
  String get read_or_seen => 'Leídos o vistos';

  @override
  String get time_spent => 'Tiempo dedicado';

  @override
  String get search_settings => 'Buscar en la configuración';

  @override
  String get settings_changed_lately => 'Cambiados hace poco';

  @override
  String reading_mode_for(String name) {
    return 'Modo de lectura para $name';
  }

  @override
  String get use_default => 'Usar el predeterminado';

  @override
  String default_manga_is(String name) {
    return 'Predeterminado para manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Predeterminado para tiras largas: $name';
  }

  @override
  String get set_default_manga => 'Usar por defecto en manga';

  @override
  String get set_default_strip => 'Usar por defecto en tiras largas';

  @override
  String get is_default_manga => 'Es el predeterminado para manga';

  @override
  String get is_default_strip => 'Es el predeterminado para tiras largas';

  @override
  String get reading_mode_manga => 'Modo de lectura del manga';

  @override
  String get reading_mode_strips => 'Modo de lectura de tiras largas';

  @override
  String get reading_mode_strips_info =>
      'Para webtoons, manhwa y otros con páginas muy altas';

  @override
  String get page_options => 'Opciones de página';

  @override
  String get page_layout => 'Diseño de página y zoom';

  @override
  String get all_reader_settings => 'Toda la configuración del lector';

  @override
  String get undo => 'Deshacer';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eliminados del historial',
      one: 'Eliminado del historial',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Ver';

  @override
  String get page_color_white => 'Blanco';

  @override
  String get page_color_black => 'Negro';

  @override
  String get page_color_night => 'Noche';

  @override
  String get page_color_sepia => 'Sepia';

  @override
  String get page_color_coffee => 'Café';

  @override
  String get page_color_silver => 'Plata';

  @override
  String get page_color_graphite => 'Grafito';

  @override
  String get page_color_mist => 'Neblina';

  @override
  String get page_color_paper => 'Papel';

  @override
  String get page_color_sky => 'Cielo';

  @override
  String get page_color_mint => 'Menta';

  @override
  String get page_color_honey => 'Miel';

  @override
  String next_episode_in(int seconds) {
    return 'Siguiente episodio en $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Quedarse en este episodio';

  @override
  String get got_it => 'Entendido';

  @override
  String get gesture_brightness =>
      'Desliza hacia arriba o abajo a la izquierda para cambiar el brillo';

  @override
  String get gesture_volume =>
      'Desliza hacia arriba o abajo a la derecha para cambiar el volumen';

  @override
  String get gesture_double_tap_skip =>
      'Toca dos veces un lado para retroceder o avanzar';

  @override
  String get gesture_drag_seek =>
      'Arrastra hacia los lados para moverte por el video';

  @override
  String get gesture_long_press_speed => 'Mantén presionado para acelerar';

  @override
  String get tap_to_continue => 'Toca en cualquier lugar para continuar';

  @override
  String get empty_library_hint =>
      'Busca un título en Explorar y añádelo a tu biblioteca.';

  @override
  String get resume_all_downloads => 'Reanudar todas las descargas';

  @override
  String get download_failed => 'Falló';

  @override
  String get download_subtitles_missing => 'Subtítulos no descargados';

  @override
  String get download_danmaku_missing => 'Danmaku no descargado';

  @override
  String get download_extras_missing => 'Subtítulos y danmaku no descargados';

  @override
  String get download_all => 'Descargar todo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos en cola',
      one: '1 capítulo en cola',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios en cola',
      one: '1 episodio en cola',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    return '$chapters de $_temp0 en cola';
  }

  @override
  String n_selected(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String get settings_appearance_summary =>
      'Tema, paleta, navegación, tipografía';

  @override
  String get settings_novel_reader_summary =>
      'Fuente, controles, voz, diccionario';

  @override
  String get learning => 'Aprendizaje';

  @override
  String get settings_learning_summary => 'Palabras en videos, manga y libros';

  @override
  String get learning_videos => 'Videos';

  @override
  String get learning_tap_word => 'Tocar una palabra';

  @override
  String get learning_tap_word_info =>
      'En un subtítulo; el video espera mientras tanto';

  @override
  String get learning_line_buttons => 'Botones de frase';

  @override
  String get learning_line_buttons_info =>
      'Frase anterior, repetir y siguiente, en la barra';

  @override
  String get learning_hidden_line => 'Frase oculta';

  @override
  String get learning_hidden_line_info =>
      'Tapada hasta que la mantienes presionada';

  @override
  String get learning_second_subtitle => 'Segundo subtítulo';

  @override
  String get learning_plain_subtitles => 'Quitar nombres y [sonidos]';

  @override
  String get learning_hold_bubble => 'Mantener presionado un globo';

  @override
  String get learning_hold_bubble_info => 'Lee sus palabras y abre la tarjeta';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens lee sus palabras, por lo que se le envía la página';

  @override
  String get learning_picture_reader => 'Las palabras las lee';

  @override
  String get learning_picture_reader_info =>
      'A Google Lens se le envía la imagen';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Este iPhone',
      'ipad': 'Este iPad',
      'computer': 'Esta computadora',
      'other': 'Este dispositivo',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Libros';

  @override
  String get learning_hard_words => 'Significado sobre las palabras difíciles';

  @override
  String get learning_hard_words_info =>
      'Para palabras en inglés más raras que las que conoces';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Más allá de las $countString palabras más comunes';
  }

  @override
  String get learning_story => 'Quién es, la historia hasta ahora';

  @override
  String get learning_story_info => 'Pregunta a tu IA, solo hasta tu página';

  @override
  String get learning_words => 'Palabras';

  @override
  String get settings_player_summary =>
      'Reproducción, subtítulos, audio, Danmaku';

  @override
  String get settings_downloads_summary =>
      'Ubicación, carpetas locales, almacenamiento';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu y más';

  @override
  String get settings_browse_summary => 'Extensiones, repositorios, red';

  @override
  String get settings_security_summary => 'Bloqueo de la app, pantalla segura';

  @override
  String get settings_about_summary =>
      'Versión, actualizaciones, reportes de errores';

  @override
  String minutes_left(int minutes) {
    return '≈ quedan $minutes min';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Aún sin cargar: $names. Abre un título para cargarlo.';
  }

  @override
  String get group_playback => 'Reproducción';

  @override
  String get group_subtitles => 'Subtítulos';

  @override
  String get group_screen => 'Pantalla';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n s';
  }

  @override
  String get group_network => 'Red';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Escribe una URL que empiece con $scheme';
  }

  @override
  String get group_cleanup => 'Limpieza';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Quitar $n títulos y su historial? No se puede deshacer.',
      one: '¿Quitar $n título y su historial? No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Mantenimiento de la biblioteca';

  @override
  String get group_diagnostics => 'Diagnóstico';

  @override
  String get update_no_notes => 'No hay notas de la versión.';

  @override
  String update_download_failed(String error) {
    return 'Falló la descarga: $error';
  }

  @override
  String get update_network_error => 'Error de red al descargar.';

  @override
  String get update_write_failed => 'No se pudo escribir el archivo APK.';

  @override
  String get update_installed_version => 'Instalada';

  @override
  String get update_new_version => 'Nueva versión';

  @override
  String update_published(String date) {
    return 'Publicada el $date';
  }

  @override
  String get update_pre_release => 'Versión preliminar';

  @override
  String get update_notes_features => 'Novedades';

  @override
  String get update_notes_fixes => 'Correcciones';

  @override
  String get update_notes_other => 'Mejoras';

  @override
  String get update_hint_install =>
      'La aplicación descarga la actualización y luego Android te pide confirmar la instalación. Tu biblioteca no cambia.';

  @override
  String get update_hint_browser =>
      'La página de la versión se abre en tu navegador: descarga allí el archivo para tu sistema y luego instálalo.';

  @override
  String get update_hint_ios =>
      'La página de la versión se abre en el navegador: descarga de ahí el archivo .ipa, fírmalo e instálalo.';

  @override
  String get update_downloading => 'Descargando…';

  @override
  String get update_installing => 'Abriendo el instalador…';

  @override
  String get update_install_failed => 'No se pudo abrir el instalador.';

  @override
  String get update_browser_failed => 'No se pudo abrir el navegador.';

  @override
  String get deselect_all => 'Deseleccionar todo';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron actualizar $count títulos',
      one: 'No se pudo actualizar $count título',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Ascendente';

  @override
  String get sort_descending => 'Descendente';

  @override
  String get not_downloaded => 'No descargado';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos en seguimiento',
      one: '$count título en seguimiento',
      zero: 'Aún no hay seguimiento',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Ningún servicio conectado';

  @override
  String get no_tracker_connected_message =>
      'Ve aquí tus listas de AniList, MyAnimeList o Kitsu.';

  @override
  String get edit_metadata => 'Editar metadatos';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes',
      one: '1 fuente',
      zero: 'Sin fuentes',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Activado: el reproductor hecho para el control remoto de TV. Desactivado: el reproductor original.';

  @override
  String get anime_only_beta_subtitle =>
      'Oculta manga y novelas en toda la app. Desactiva para mostrar todo.';

  @override
  String download_queue_start_failed(String error) {
    return 'No se pudo iniciar la cola de descargas: $error';
  }

  @override
  String get group_interface => 'Interfaz';

  @override
  String get group_navigation => 'Navegación';

  @override
  String get tv_home_beta_subtitle =>
      'Un inicio de anime en filas (continuar, episodios nuevos, categorías) en lugar de la cuadrícula plana';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Dirección de FlareSolverr o Byparr (opcional)';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Un endpoint de FlareSolverr o Byparr. Déjalo vacío para desactivarlo.';

  @override
  String get tap_zone_menu => 'Menú';

  @override
  String get tap_zone_previous => 'Anterior';

  @override
  String get tap_zone_next => 'Siguiente';

  @override
  String get back_to_series => 'Volver a la serie';

  @override
  String get keyboard_shortcuts => 'Atajos de teclado';

  @override
  String get shortcut_previous_page => 'Página anterior';

  @override
  String get shortcut_next_page => 'Página siguiente';

  @override
  String get shortcut_toggle_bars => 'Mostrar u ocultar las barras';

  @override
  String get shortcut_zoom_in => 'Acercar';

  @override
  String get shortcut_zoom_out => 'Alejar';

  @override
  String get shortcut_zoom_reset => 'Ajustar la página';

  @override
  String get shortcut_wheel_zoom => 'Zoom con el mouse';

  @override
  String get mouse_wheel => 'Rueda';

  @override
  String get shortcut_leave => 'Salir del lector';

  @override
  String get shortcut_show => 'Mostrar estos atajos';

  @override
  String get color_red => 'Rojo';

  @override
  String get color_blue => 'Azul';

  @override
  String get color_opacity => 'Opacidad';

  @override
  String get volume_keys_paging => 'Pasar páginas con los botones de volumen';

  @override
  String get volume_keys_paging_ios =>
      'El volumen se mantiene a la mitad mientras lees, para que funcionen ambos botones, y vuelve a como estaba al salir.';

  @override
  String get volume_keys_inverted => 'Invertir los botones de volumen';

  @override
  String get reader_orientation => 'Orientación de la pantalla';

  @override
  String get orientation_free => 'Seguir al dispositivo';

  @override
  String get orientation_portrait => 'Vertical';

  @override
  String get orientation_landscape => 'Horizontal';

  @override
  String get screen_brightness => 'Brillo de la pantalla';

  @override
  String get screen_brightness_system => 'Sigue al sistema';

  @override
  String get shortcut_play_pause => 'Reproducir o pausar';

  @override
  String shortcut_seek_back(int n) {
    return 'Atrás $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Adelante $n s';
  }

  @override
  String get shortcut_volume_up => 'Subir volumen';

  @override
  String get shortcut_volume_down => 'Bajar volumen';

  @override
  String get shortcut_mute => 'Silenciar o activar sonido';

  @override
  String shortcut_skip_intro(int n) {
    return 'Saltar la intro ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Cuadro anterior';

  @override
  String get shortcut_next_frame => 'Cuadro siguiente';

  @override
  String get shortcut_shaders => 'Shaders Anime4K';

  @override
  String get shortcut_shaders_off => 'Shaders desactivados';

  @override
  String get autoplay_next =>
      'Reproducir el siguiente episodio automáticamente';

  @override
  String get autoplay_next_file =>
      'Reproducir el siguiente archivo automáticamente';

  @override
  String get autoplay_next_file_info => 'En los audiolibros';

  @override
  String get next_file => 'Siguiente archivo';

  @override
  String get previous_file => 'Archivo anterior';

  @override
  String next_file_in(int seconds) {
    return 'Siguiente archivo en $seconds s';
  }

  @override
  String get stay_on_this_file => 'Seguir en este archivo';

  @override
  String get sleep_file_end => 'Fin del archivo';

  @override
  String get file_ended_early => 'El archivo terminó antes de tiempo';

  @override
  String get audio_track => 'Pista de audio';

  @override
  String track_number(int number) {
    return 'Pista $number';
  }

  @override
  String skip_time(String time) {
    return 'Saltar $time';
  }

  @override
  String get back_and_forward => 'Retroceder y avanzar';

  @override
  String cast_unplayable_file(String device) {
    return '$device no pudo reproducir este archivo';
  }

  @override
  String cast_play_on(String device) {
    return 'Reproducir en $device';
  }

  @override
  String get subtitle_preview_sample => 'El viaje continúa.';

  @override
  String get text_style => 'Estilo';

  @override
  String get code_editor => 'Editor de código';

  @override
  String get code_view_code => 'Código';

  @override
  String get code_view_test => 'Prueba';

  @override
  String get code_view_console => 'Consola';

  @override
  String get code_function => 'Función';

  @override
  String get code_page => 'Página';

  @override
  String get code_query => 'Consulta';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Ejecutar';

  @override
  String get code_executing => 'Ejecutando…';

  @override
  String get code_no_result => 'Sin resultado todavía';

  @override
  String get code_no_result_message =>
      'Ejecuta una función para ver lo que devuelve.';

  @override
  String get code_console => 'Consola';

  @override
  String get code_no_logs => 'Sin registros todavía';

  @override
  String get tv_empty_anime_library => 'Tu biblioteca de anime está vacía';

  @override
  String get tv_empty_anime_library_hint =>
      'Agrega anime desde Explorar para llenar tu inicio';

  @override
  String get browse_anime => 'Explorar anime';

  @override
  String get no_episodes_yet => 'Todavía no hay episodios';

  @override
  String get filler => 'Relleno';

  @override
  String get trailer => 'Tráiler';

  @override
  String get obsolete => 'Obsoleto';

  @override
  String get group_reading => 'Lectura';

  @override
  String get group_reading_watching => 'Lectura y reproducción';

  @override
  String get novel_reader => 'Lector de novelas';

  @override
  String get all_languages => 'Todos los idiomas';

  @override
  String get read_count => 'Leídos';

  @override
  String get watched_count => 'Vistos';

  @override
  String get heard_count => 'Escuchado';

  @override
  String get unheard => 'Sin escuchar';

  @override
  String get source_code_error_title =>
      'El código de esta fuente no se ejecutó';

  @override
  String source_code_error_failed(String what) {
    return '$what falló: la pantalla volvió a una versión básica para que puedas seguir';
  }

  @override
  String get copy_error => 'Copiar';

  @override
  String get error_copied => 'Error copiado';

  @override
  String get no_categories_yet => 'Todavía no hay categorías';

  @override
  String get no_categories_yet_message =>
      'Agrupa tu biblioteca en categorías que nombres y ordenes tú.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Cambia las teclas del lector y del reproductor';

  @override
  String get shortcut_reset_all => 'Restablecer todos los atajos';

  @override
  String get shortcut_press_key =>
      'Presiona una tecla para sustituir las actuales…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Ya la usa: $action';
  }

  @override
  String get external_browser => 'Abrir enlaces externos con';

  @override
  String get system_default => 'Predeterminado del sistema';

  @override
  String get no_browsers_detected => 'No se detectaron navegadores';

  @override
  String get on_this_device => 'En este dispositivo';

  @override
  String get local_tracking => 'Seguimiento en este dispositivo';

  @override
  String get local_tracking_desc =>
      'Guarda aquí el estado, el progreso, la puntuación y las fechas de cada serie, sin cuenta. No se envía nada. Al desactivarlo se conserva lo guardado.';

  @override
  String get track_add_one => 'Uno más';

  @override
  String get track_change_match => 'Vincular otra entrada';

  @override
  String get track_remove => 'Dejar de seguir aquí';

  @override
  String get track_remove_local_msg =>
      'Su estado, progreso, puntuación y fechas se eliminarán de este dispositivo';

  @override
  String update_from_repo(String repo) {
    return 'De $repo';
  }

  @override
  String get update_from_other_repo => '¿Actualizar desde otro repositorio?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name se instaló desde $origin. La versión $version viene de $other: una vez instalada, $name recibirá sus actualizaciones de $other. Continúa solo si confías en ese repositorio.';
  }

  @override
  String get update_all_foreign =>
      'Algunas actualizaciones vienen de otro repositorio';

  @override
  String get update_all_foreign_msg =>
      'Una vez actualizadas, estas extensiones recibirán sus actualizaciones del nuevo repositorio. Inclúyelas solo si confías en él.';

  @override
  String get update_all_skip_foreign => 'Solo desde su propio repositorio';

  @override
  String get device_sync => 'Sincronizar entre tus dispositivos';

  @override
  String get device_sync_host_section => 'Este dispositivo como anfitrión';

  @override
  String get device_sync_host => 'Alojar la sincronización en este dispositivo';

  @override
  String get device_sync_host_info =>
      'Tus otros dispositivos se sincronizan con este a través de tu red local o Tailscale, de forma cifrada y solo una vez vinculados. Mantén la app abierta en este dispositivo para que puedan sincronizarse.';

  @override
  String device_sync_host_running(String port) {
    return 'Escuchando en el puerto $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'El puerto $taken está en uso, así que por ahora el anfitrión escucha en el $port. Los dispositivos vinculados volverán a encontrarlo cuando vuelva al $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'No se pudo iniciar el anfitrión: $error';
  }

  @override
  String get device_sync_add_device => 'Agregar un dispositivo';

  @override
  String get device_sync_paired_devices => 'Dispositivos vinculados';

  @override
  String get device_sync_no_paired => 'Aún no hay dispositivos vinculados';

  @override
  String device_sync_paired_on(String date) {
    return 'Vinculado el $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Este dispositivo deja de aceptarlo de inmediato. Podrá vincularse de nuevo más tarde con un nuevo código QR.';

  @override
  String get device_sync_join_section => 'Unirse a un anfitrión';

  @override
  String get device_sync_join_info =>
      'Vincúlate con el dispositivo que aloja la sincronización o con un servidor de sincronización propio. Un dispositivo muestra su código QR en Agregar un dispositivo.';

  @override
  String get device_sync_scan => 'Escanear el código QR del anfitrión';

  @override
  String get device_sync_paste => 'Pegar un enlace de vinculación';

  @override
  String get device_sync_link => 'Enlace de vinculación';

  @override
  String get device_sync_link_invalid => 'Esto no es un enlace de vinculación';

  @override
  String get device_sync_pair => 'Vincular';

  @override
  String get device_sync_link_title => '¿Vincular con este dispositivo?';

  @override
  String device_sync_link_message(String host) {
    return 'Tu biblioteca, tu historial y tu configuración se compartirán con $host. Vincula solo con un dispositivo tuyo.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'La sincronización no funciona desde el $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, página $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, página $page de $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, leído';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, visto';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, siguiente: $next';
  }

  @override
  String n_new(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String next_named(String name) {
    return 'siguiente: $name';
  }

  @override
  String get upcoming => 'Próximamente';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get upcoming_episode => 'Episodio nuevo';

  @override
  String get upcoming_chapter => 'Capítulo nuevo';

  @override
  String release_out_not_at(String source) {
    return 'Ya salió, todavía no está en $source';
  }

  @override
  String get release_looking => 'Buscando…';

  @override
  String get release_not_there => 'Todavía no está';

  @override
  String get release_there => 'Ya está';

  @override
  String get release_other_sources => 'Otras fuentes';

  @override
  String get release_no_other_source => 'Ninguna otra fuente lo tiene';

  @override
  String get nothing_upcoming => 'Aún no hay nada previsto';

  @override
  String get nothing_that_day => 'Nada este día';

  @override
  String get show_all_days => 'Mostrar todos los días';

  @override
  String get no_fixed_day => 'Sin día fijo';

  @override
  String get no_dates_known => 'Aún no se conocen fechas';

  @override
  String get around_this_day => 'alrededor de este día';

  @override
  String last_on(String date) {
    return 'el último, el $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first y $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n días aprox.',
      one: 'Cada día aprox.',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n semanas aprox.',
      one: 'Cada semana aprox.',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n meses aprox.',
      one: 'Cada mes aprox.',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Cuándo salen episodios nuevos';

  @override
  String get when_new_chapters => 'Cuándo salen capítulos nuevos';

  @override
  String get release_worked_out => 'Los calcula la app';

  @override
  String release_weekly(String day) {
    return 'cada $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days a las $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, según $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Según $source.';
  }

  @override
  String release_calendar(String name) {
    return 'el calendario de $name';
  }

  @override
  String release_next(String list) {
    return 'Próximos: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number el $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, según sus últimos $count episodios. $kept llegaron ese día';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, según sus últimos $count capítulos. $kept llegaron ese día';
  }

  @override
  String get release_chosen => 'Los días que yo elija';

  @override
  String get release_none => 'No saldrá nada más';

  @override
  String get release_none_info =>
      'Sale de Próximamente y ya no se buscan novedades';

  @override
  String get release_time => 'Hora';

  @override
  String get release_any_time => 'A cualquier hora';

  @override
  String get release_how_often => 'Frecuencia';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Cada $n semanas, el $day';
  }

  @override
  String release_every_month(int n) {
    return 'Cada mes, el día $n';
  }

  @override
  String release_about(String time) {
    return 'aprox. $time';
  }

  @override
  String get release_seems_over => 'No se espera nada más';

  @override
  String get device_sync_pairing =>
      'Vinculando… acepta este dispositivo en el anfitrión';

  @override
  String get device_sync_paired => 'Vinculado con el anfitrión';

  @override
  String get device_sync_wrong_code =>
      'Código incorrecto. Muestra un nuevo código QR en el anfitrión y vuelve a intentarlo.';

  @override
  String get device_sync_refused =>
      'El anfitrión rechazó este dispositivo o el código venció.';

  @override
  String get device_sync_closed =>
      'El anfitrión no acepta dispositivos nuevos ahora. Muestra un nuevo código QR en el anfitrión y vuelve a intentarlo.';

  @override
  String get device_sync_closed_by_codes =>
      'La vinculación se cerró después de cinco códigos incorrectos.';

  @override
  String get device_sync_code_expired => 'Este código venció.';

  @override
  String get device_sync_new_code => 'Nuevo código';

  @override
  String get device_sync_unreachable =>
      'No se pudo contactar con el anfitrión. Ambos dispositivos deben estar en la misma red.';

  @override
  String get device_sync_invite_info =>
      'En el otro dispositivo, abre Configuración → Copias y sincronización → Sincronizar → Vincular con un dispositivo o servidor y escanea este código o pega el enlace. Sirve una vez, durante 5 minutos.';

  @override
  String get device_sync_copy_link => 'Copiar enlace';

  @override
  String get device_sync_link_copied => 'Enlace copiado';

  @override
  String get device_sync_no_network =>
      'Este dispositivo no está en una red local, así que ningún otro dispositivo puede contactarlo.';

  @override
  String get device_sync_allow_title => '¿Permitir este dispositivo?';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» quiere sincronizarse con este dispositivo. Permítelo solo si es tuyo.';
  }

  @override
  String get device_sync_allow => 'Permitir';

  @override
  String get device_sync_deny => 'Denegar';

  @override
  String get device_sync_switch_title =>
      '¿Cambiar con qué se sincroniza este dispositivo?';

  @override
  String device_sync_switch_message(String server) {
    return 'Este dispositivo deja de sincronizarse con $server. No se borra nada, ni aquí ni allí.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Sincronizado con el anfitrión en $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Sincronizado con el anfitrión de este dispositivo';

  @override
  String get device_sync_leave => 'Dejar de sincronizar con el anfitrión';

  @override
  String get stop_syncing => 'Dejar de sincronizar';

  @override
  String get device_sync_stop_host_title => '¿Dejar de alojar?';

  @override
  String get stop_hosting => 'Dejar de ser anfitrión';

  @override
  String get device_sync_stop_host_message =>
      'Tus otros dispositivos no podrán sincronizarse hasta que vuelva a activarse. Lo que el anfitrión guardó se queda en este dispositivo.';

  @override
  String get device_sync_scan_hint =>
      'Apunta la cámara al código QR del anfitrión';

  @override
  String get device_sync_no_camera => 'Aquí no se puede usar la cámara';

  @override
  String get device_sync_camera_off => 'El acceso a la cámara está desactivado';

  @override
  String sync_refused(String what) {
    return 'La sincronización se rechazó por $what. Actualiza Tabiyomi y el servidor de sincronización y vuelve a intentarlo.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Estos elementos son demasiado largos para sincronizarse y se omitieron: $items';
  }

  @override
  String get missing_chapters_title => 'Capítulos faltantes';

  @override
  String get missing_episodes_title => 'Episodios faltantes';

  @override
  String get missing_chapters_info =>
      'Ningún capítulo de esta serie lleva estos números. Puede que la fuente no los tenga o que los haya numerado de otra forma.';

  @override
  String get missing_episodes_info =>
      'Ningún episodio de esta serie lleva estos números. Puede que la fuente no los tenga o que los haya numerado de otra forma.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan los capítulos $numbers',
      one: 'Falta el capítulo $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'El siguiente capítulo es $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avisar sobre capítulos faltantes';

  @override
  String get warn_missing_chapters_subtitle =>
      'Antes de pasar al siguiente capítulo, indicar qué números de capítulo se salta.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'No se pudieron cargar los comentarios. Toca para reintentar.';

  @override
  String get show_danmaku => 'Mostrar danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Comentarios flotantes de la fuente o de otros sitios';

  @override
  String get danmaku_outline => 'Contorno';

  @override
  String get danmaku_outline_none => 'Ninguno';

  @override
  String get danmaku_size => 'Tamaño';

  @override
  String get danmaku_area => 'Área';

  @override
  String get danmaku_density => 'Densidad';

  @override
  String get danmaku_hide_spam => 'Ocultar spam';

  @override
  String get danmaku_hide_types => 'Ocultar tipos de comentario';

  @override
  String get danmaku_scrolling => 'Desplazables';

  @override
  String get danmaku_top => 'Arriba';

  @override
  String get danmaku_bottom => 'Abajo';

  @override
  String get danmaku_repeats => 'Repetidos';

  @override
  String get include_danmaku => 'Incluir danmaku';

  @override
  String get downloading_file => 'Descargando el archivo…';

  @override
  String get file_not_downloaded =>
      'No se pudo descargar el archivo. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String book_file_missing(String folder) {
    return 'El archivo no está en «$folder»: se movió, cambió de nombre o se eliminó.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Sus archivos no están en «$folder»: se movieron, cambiaron de nombre o se eliminaron. Tu progreso se conserva.';
  }

  @override
  String get local_missing_badge => 'Falta';

  @override
  String get add_new_books_to => 'Agregar libros nuevos a';

  @override
  String get keep_books_downloaded_tip =>
      'Los libros de iCloud Drive pueden quitarse de este dispositivo para ahorrar espacio y volver a descargarse al abrirlos. Para tenerlos aquí, en Archivos mantén presionada la carpeta y elige Mantener descargado.';

  @override
  String book_not_added(String folder) {
    return 'No se puede acceder a «$folder», así que no se agregó nada. Vuelve a elegir la carpeta en Configuración, Descargas y almacenamiento.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'No está en este dispositivo: la carpeta «$folder» no está configurada aquí. Agrega la carpeta que la contiene y se abrirá.';
  }

  @override
  String get book_still_downloading =>
      'iCloud aún está descargando el archivo. Inténtalo de nuevo en un momento.';

  @override
  String get local_icloud_download_failed =>
      'iCloud no pudo descargar este libro. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String book_downloading(String name, String size) {
    return 'Descargando $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Descargando $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Los libros $format no son compatibles: $message';
  }

  @override
  String get set_up_folders => 'Configurar carpetas';

  @override
  String get repick_folder => 'Volver a elegir carpeta';

  @override
  String book_already_there(String names) {
    return 'Ya está en tu carpeta de libros: $names';
  }

  @override
  String get import_volumes_title => '¿Tomos de un mismo título?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Estos $count archivos parecen tomos de «$name». Agrégalos como un solo título o déjalos como libros separados.';
  }

  @override
  String get import_volumes_one => 'Un título';

  @override
  String get import_volumes_separate => 'Libros separados';

  @override
  String delete_local_files_msg(String files) {
    return '$files se eliminará de su carpeta. Desaparecerá en todos los dispositivos que la compartan y no se puede deshacer.';
  }

  @override
  String get added_to_library => 'Agregado a la biblioteca';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros agregados',
      one: '1 libro agregado',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Agregando $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'No se pudo abrir $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'En el selector, entra en la carpeta que quieras y toca Abrir';

  @override
  String get folders_unavailable =>
      'En esta instalación no se pueden elegir carpetas';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Tu servicio de firma firmó Tabiyomi como $signed, pero el ID de la app es $bundle. iOS solo permite abrir carpetas y archivos en su lugar si ambos coinciden, así que aquí no se pueden elegir carpetas y falla abrir un libro con Tabiyomi desde Archivos. Guarda los libros en la carpeta de Tabiyomi (Archivos › En mi iPhone › Tabiyomi › local), que la app lee sola, o agrégalos con Importar.';
  }

  @override
  String get show_in_files => 'Mostrar en Archivos';

  @override
  String get remove_from_library => 'Quitar de la biblioteca';

  @override
  String get delete_file_everywhere => 'Eliminar en todas partes';

  @override
  String local_files_not_deleted(String titles) {
    return 'No se pudieron eliminar algunos archivos, así que estos siguen en la biblioteca: $titles';
  }

  @override
  String get keep_on_this_device => 'Mantener en este dispositivo';

  @override
  String get also_delete_downloads => 'Eliminar también sus descargas';

  @override
  String get backup_restored => 'Copia de seguridad restaurada';

  @override
  String get app_lock_turned_off_no_passcode =>
      'El bloqueo de la app está desactivado: este dispositivo ya no tiene código ni biometría para desbloquearla.';

  @override
  String get photos_access_denied =>
      'Tabiyomi no puede agregar a Fotos. Permítelo en Configuración > Privacidad y seguridad > Fotos.';

  @override
  String get picture_not_saved => 'No se pudo guardar la imagen';

  @override
  String get picture_not_available => 'La imagen aún no termina de cargar';

  @override
  String get downloads_stay_where_they_are =>
      'Las descargas hechas hasta ahora se quedan en su carpeta. La app las sigue encontrando y eliminando allí mientras exista. Las nuevas irán a la carpeta nueva.';

  @override
  String get mark_previous_as_read => 'Marcar anteriores como leídos';

  @override
  String get already_downloaded_or_queued => 'Ya descargado o en cola';

  @override
  String get no_unread_to_download => 'No hay nada sin leer que descargar';

  @override
  String get no_unwatched_to_download => 'No hay nada sin ver que descargar';

  @override
  String get no_chapters => 'No hay capítulos';

  @override
  String get no_episodes => 'No hay episodios';

  @override
  String get no_chapters_match_filters => 'Nada coincide con los filtros';

  @override
  String get clear_filters => 'Quitar filtros';

  @override
  String get pull_to_refresh_chapters =>
      'Desliza hacia abajo para volver a consultar la fuente.';

  @override
  String get device_sync_invite_failed =>
      'No se pudo abrir la vinculación. Asegúrate de que este dispositivo es el anfitrión e inténtalo de nuevo.';

  @override
  String tracker_update_pending(String tracker) {
    return 'No se pudo actualizar $tracker. Se volverá a enviar al abrir la app o al volver la conexión.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progreso aún sin enviar: se reenviará al abrir la app o al volver la conexión';

  @override
  String tracker_login_failed(String tracker) {
    return 'No se pudo iniciar sesión en $tracker. Inténtalo de nuevo.';
  }

  @override
  String get shelf_search_results => 'Resultados de búsqueda';

  @override
  String get shelf_continue_watching_series => 'Seguir viendo series';

  @override
  String get shelf_continue_watching_movies => 'Seguir viendo películas';

  @override
  String get shelf_watchlist_series => 'Series por ver';

  @override
  String get shelf_watchlist_movies => 'Películas por ver';

  @override
  String get shelf_trending_series => 'Series en tendencia';

  @override
  String get shelf_trending_movies => 'Películas en tendencia';

  @override
  String get shelf_popular_series => 'Series populares';

  @override
  String get shelf_popular_movies => 'Películas populares';

  @override
  String get shelf_top_series => 'Mejores series de la historia';

  @override
  String get shelf_top_movies => 'Mejores películas de la historia';

  @override
  String get shelf_airing_series => 'Series en emisión';

  @override
  String get shelf_airing_anime => 'Anime en emisión';

  @override
  String get shelf_popular_anime => 'Anime popular';

  @override
  String get shelf_upcoming_anime => 'Próximos animes';

  @override
  String get shelf_latest_anime => 'Anime más reciente';

  @override
  String get shelf_best_rated_anime => 'Anime mejor valorado';

  @override
  String get shelf_trending_anime => 'Anime en tendencia';

  @override
  String get shelf_continue_reading => 'Seguir leyendo';

  @override
  String get shelf_popular_manga => 'Manga popular';

  @override
  String get shelf_top_manga => 'Mejores mangas';

  @override
  String get shelf_top_manhwa => 'Mejores manhwas';

  @override
  String get shelf_top_manhua => 'Mejores manhuas';

  @override
  String get shelf_upcoming_manga => 'Próximos mangas';

  @override
  String get shelf_trending_manga => 'Manga en tendencia';

  @override
  String get shelf_latest_manga => 'Manga más reciente';

  @override
  String get shelf_best_rated_manga => 'Manga mejor valorado';

  @override
  String get shelf_trending_novels => 'Novelas en tendencia';

  @override
  String get shelf_popular_novels => 'Novelas populares';

  @override
  String get shelf_best_rated => 'Mejor valoradas';

  @override
  String get shelf_most_read => 'Más leídas';

  @override
  String repositories_not_read(String names) {
    return 'No se pudieron leer: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Extensiones actualizadas: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'No se pudieron actualizar: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Desliza hacia abajo para volver a leer los repositorios.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Lee los repositorios al abrir la app. Desliza hacia abajo en la pestaña Extensiones para leerlos ahora.';

  @override
  String get android_proxy_description =>
      'Opcional: la dirección de un dispositivo con M-Extension-Server, para ejecutar en él extensiones de Mihon.';

  @override
  String get delete_cookies_message =>
      'Cerrará tu sesión en el sitio web de esta fuente dentro de la app.';

  @override
  String get uninstall_extension_detail =>
      'Se eliminan su configuración y sesiones. Los títulos de tu biblioteca se quedan.';

  @override
  String get needs_page_tap_zones =>
      'Activa «Tocar los lados pasa página» para usar esto.';

  @override
  String get auto_library_update_when =>
      'Busca capítulos nuevos en tu biblioteca al abrir la app o volver a ella, cuando ha pasado este tiempo. Nunca se ejecuta con la app cerrada.';

  @override
  String get user_agent_reset_hint =>
      'Déjalo vacío para volver al predeterminado.';

  @override
  String get paused => 'En pausa';

  @override
  String get queued => 'En cola';

  @override
  String get download_empty_chapter => 'La fuente envió un capítulo vacío';

  @override
  String get drag_to_reorder => 'Arrastra para reordenar';

  @override
  String get bar_mark_read => 'Leído';

  @override
  String get bar_mark_unread => 'No leído';

  @override
  String get bar_mark_seen => 'Visto';

  @override
  String get bar_mark_unseen => 'No visto';

  @override
  String get bar_mark_previous => 'Anteriores';

  @override
  String get bar_unbookmark => 'Desmarcar';

  @override
  String get bar_buttons_title => 'Botones de la barra';

  @override
  String get bar_buttons_help =>
      'Arrastra para cambiar el orden. Lo desactivado queda en ⋮, arriba.';

  @override
  String get bar_buttons_help_player =>
      'Arrastra para cambiar el orden. Lo desactivado queda en Configuración.';

  @override
  String get bar_buttons_help_remote =>
      'Usa las flechas para cambiar el orden. Lo desactivado queda en ⋮, arriba.';

  @override
  String get bar_names => 'Nombres bajo los botones';

  @override
  String get bar_names_info => 'En los lectores y el reproductor';

  @override
  String get bar_always_there => 'siempre visible';

  @override
  String get bar_pages => 'Páginas';

  @override
  String get bar_mode => 'Modo';

  @override
  String get bar_crop => 'Recortar';

  @override
  String get bar_double => 'Doble';

  @override
  String get bar_save_page => 'Guardar la página';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Leer de $group';
  }

  @override
  String get reader_read_copy => 'Leer la otra copia';

  @override
  String get delete_all_downloads => 'Eliminar todas las descargas';

  @override
  String get delete_all_downloads_message =>
      'Se eliminan de este dispositivo todos los capítulos y episodios descargados y se vacía la cola. Los títulos siguen en tu biblioteca.';

  @override
  String get downloads_deleted => 'Descargas eliminadas';

  @override
  String get local_folders_read => 'Carpetas locales leídas de nuevo';

  @override
  String local_folder_overlap(String name) {
    return 'Se superpone con $name, que ya está agregada.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Acceso a $name recuperado.';
  }

  @override
  String get local_folder_cant_reach => 'Sin acceso';

  @override
  String get local_folder_access_lost => 'Acceso perdido';

  @override
  String get local_folder_repick => 'Volver a elegir';

  @override
  String get local_folder_change_location => 'Cambiar ubicación';

  @override
  String get remove_local_folder => 'Quitar carpeta';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos quedan ocultos',
      one: '1 título queda oculto',
      zero: 'No se oculta ningún título',
    );
    return 'Tus archivos se quedan donde están. $_temp0 hasta que vuelvas a agregar la carpeta.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Todas';

  @override
  String get local_empty_no_folder => 'Aún no hay carpetas';

  @override
  String get local_empty_no_folder_msg =>
      'Agrega una carpeta con tus libros, manga o anime, o abre un archivo desde Archivos.';

  @override
  String get local_empty_no_titles => 'No se encontró nada en tus carpetas';

  @override
  String get local_formats_novel =>
      'Los libros se leen desde archivos EPUB, MOBI, AZW3, FB2 y TXT: uno suelto o una carpeta por título.';

  @override
  String get local_formats_novel_no_web =>
      'Los libros se leen desde archivos EPUB y TXT: uno suelto o una carpeta por título. MOBI, AZW3 y FB2 no son compatibles.';

  @override
  String get local_formats_manga =>
      'Cada título es una carpeta de capítulos: carpetas de imágenes o archivos CBZ, ZIP, CBT y TAR. Las imágenes son JPG, PNG y WebP.';

  @override
  String get local_formats_anime =>
      'Cada título es una carpeta de archivos de video (MP4, MKV, MOV, AVI, FLV, WMV o MPEG) o de audio. Un audiolibro en un solo archivo (M4B, MP3, M4A, AAC, OGG, Opus o FLAC) también puede ir suelto.';

  @override
  String get local_book_in_icloud =>
      'Este libro sigue en iCloud y aún no está en este dispositivo.';

  @override
  String get local_book_in_icloud_short => 'En iCloud';

  @override
  String get local_book_cant_read => 'No se puede leer';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'No se pudo leer $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders carpetas',
      one: '1 carpeta',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String get local_source_empty => 'Aún no se ha encontrado nada';

  @override
  String get local_title_gone => 'Ese título ya no está en tus carpetas.';

  @override
  String local_folder_name_used(String name) {
    return 'Ya hay una carpeta llamada $name.';
  }

  @override
  String get local_folder_name_invalid => 'El nombre no puede contener / ni \\';

  @override
  String get details => 'Detalles';

  @override
  String get sync_pair_again =>
      'El anfitrión ya no reconoce este dispositivo. Vuelve a vincularlo en Configuración > Copias y sincronización.';

  @override
  String get book_copy => 'Copiar';

  @override
  String get book_highlight => 'Resaltar';

  @override
  String get book_note => 'Nota';

  @override
  String get book_go_to_note => 'Ir a la nota';

  @override
  String get book_copied => 'Copiado';

  @override
  String get book_lookup_copy_text => 'Copiar el texto seleccionado';

  @override
  String book_cannot_open(String message) {
    return 'No se puede abrir este libro: $message';
  }

  @override
  String get book_cannot_open_now =>
      'No se puede abrir este libro ahora mismo.';

  @override
  String get book_format_not_supported =>
      'El lector de este dispositivo solo abre libros EPUB y TXT. Convierte este libro a EPUB para leerlo aquí.';

  @override
  String get book_back => 'Atrás';

  @override
  String book_back_to_page(String page) {
    return 'Volver a la página $page';
  }

  @override
  String get book_back_to_timer => 'Volver adonde empezó el temporizador';

  @override
  String get bar_listen => 'Escuchar';

  @override
  String get bar_rotate => 'Girar';

  @override
  String get bar_scroll => 'Desplazar';

  @override
  String book_page(String page) {
    return 'Página $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Cap. $number';
  }

  @override
  String get book_contents => 'Índice';

  @override
  String get book_bookmarks => 'Marcadores';

  @override
  String get book_highlights => 'Destacados';

  @override
  String get book_look => 'Temas y configuración';

  @override
  String book_page_of(String current, String total) {
    return '$current de $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Capítulo $current de $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count min para acabar el capítulo';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count páginas del capítulo',
      one: 'Queda 1 página del capítulo',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time para acabar el libro';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Mostrar otro progreso';

  @override
  String get book_highlight_deleted => 'Destacado eliminado';

  @override
  String get book_bookmark_removed => 'Marcador eliminado';

  @override
  String get book_incognito_not_saved =>
      'Incógnito: los destacados y las notas no se guardan.';

  @override
  String get book_underline => 'Subrayar';

  @override
  String get book_color_yellow => 'Amarillo';

  @override
  String get book_color_green => 'Verde';

  @override
  String get book_color_blue => 'Azul';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Morado';

  @override
  String get book_search_previous => 'Resultado anterior';

  @override
  String get book_search_next => 'Resultado siguiente';

  @override
  String book_search_position(int current, int total) {
    return '$current de $total';
  }

  @override
  String get book_settings_reset => 'Configuración restablecida';

  @override
  String get vocabulary_no_match => 'Ninguna palabra guardada coincide';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras eliminadas',
      one: 'Palabra eliminada',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exportar';

  @override
  String get book_no_bookmarks =>
      'Aún no hay marcadores. Toca el marcador de arriba para marcar una página.';

  @override
  String get book_no_highlights =>
      'Aún no hay destacados. Selecciona texto para resaltarlo o agregar una nota.';

  @override
  String get book_search_hint => 'Buscar en este libro';

  @override
  String book_go_to_page(String page) {
    return 'Ir a la página $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Ir al capítulo $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Diccionario de iOS';

  @override
  String get book_translate_into => 'Traducir al';

  @override
  String get book_second_language => 'Segundo idioma';

  @override
  String book_second_language_for(String language) {
    return 'Para texto que ya está en $language';
  }

  @override
  String get book_lookup => 'Buscar';

  @override
  String get book_device_language => 'Idioma del dispositivo';

  @override
  String get book_lookup_speak => 'Pronunciar';

  @override
  String get book_lookup_save => 'Guardar en Vocabulario';

  @override
  String get book_lookup_saved => 'Guardada en Vocabulario';

  @override
  String get book_lookup_known => 'Ya estaba guardada';

  @override
  String get book_lookup_saved_empty => 'Guardada sin significado';

  @override
  String get book_lookup_removed => 'Eliminada de Vocabulario';

  @override
  String get book_lookup_try_part => 'Buscar una parte:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Traducir $languages requiere descargar algo una vez; después funciona sin conexión.';
  }

  @override
  String get book_lookup_download => 'Descargar';

  @override
  String book_lookup_downloading(String languages) {
    return 'Preparando $languages para traducir en este dispositivo';
  }

  @override
  String book_lookup_same(String language) {
    return 'Ya está en $language. Elige un segundo idioma al que traducirlo.';
  }

  @override
  String get book_lookup_search_languages => 'Buscar idiomas';

  @override
  String get book_lookup_on_device => 'En este dispositivo';

  @override
  String get book_lookup_recent => 'Recientes';

  @override
  String get book_lookup_all => 'Todos los idiomas';

  @override
  String get book_chapter_slow =>
      'Este capítulo está tardando demasiado en cargarse.';

  @override
  String get book_lookup_instant =>
      'Abrir la tarjeta al mantener presionada una palabra';

  @override
  String get book_lookup_edge => 'Posición de la tarjeta';

  @override
  String get book_lookup_auto => 'Automática';

  @override
  String get book_lookup_top => 'Arriba';

  @override
  String get book_lookup_bottom => 'Abajo';

  @override
  String get book_lookup_to_top => 'Mover la tarjeta arriba';

  @override
  String get book_lookup_to_bottom => 'Mover la tarjeta abajo';

  @override
  String get book_lookup_in_sentence => 'En esta frase';

  @override
  String get book_lookup_ask_meaning => 'Preguntar a la IA qué significa aquí';

  @override
  String get book_lookup_find => 'Buscar en este libro';

  @override
  String get book_lookup_remove => 'Eliminar de Vocabulario';

  @override
  String get book_translate => 'Traducir';

  @override
  String get book_dictionary => 'Diccionario';

  @override
  String get book_translator => 'Traductor';

  @override
  String get book_lookup_translation => 'Traducción';

  @override
  String get book_lookup_back => 'Atrás';

  @override
  String get book_pronunciation => 'Pronunciación';

  @override
  String book_lookup_similar(String words) {
    return 'Similares: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Ningún diccionario tiene «$word».';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'No hay entrada para «$word» en $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'No se pudo conectar con $dictionary. Comprueba tu conexión.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary rechazó la solicitud.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary respondió, pero no se pudo leer la respuesta.';
  }

  @override
  String get book_offline_missing =>
      'El diccionario sin conexión aún no está en este dispositivo.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Buscar $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name necesita tu clave: agrégala en Traductor, en la configuración de búsqueda.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name rechazó la clave$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: demasiadas solicitudes o cuota agotada$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'No se pudo conectar con $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name no respondió a tiempo.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name no puede traducir $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name no pudo traducir esto$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Probar $name';
  }

  @override
  String get book_lookup_not_saved => 'No se pudo guardar la palabra.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge inglés–chino';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingüe';

  @override
  String get book_dictionary_about_bing => 'Bilingüe, con ejemplos';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingüe, para estudiantes';

  @override
  String get book_dictionary_about_offline => 'Sin conexión, bilingüe';

  @override
  String get book_dictionary_about_cambridge => 'Para estudiantes, con niveles';

  @override
  String get book_dictionary_about_oxford => 'Para estudiantes';

  @override
  String get book_dictionary_about_longman => 'Para estudiantes';

  @override
  String get book_dictionary_about_google => 'Definiciones breves y sinónimos';

  @override
  String get book_dictionary_about_vocabulary =>
      'Explicado con palabras sencillas';

  @override
  String get book_dictionary_en => 'Diccionario para inglés';

  @override
  String get book_dictionary_zh => 'Diccionario para chino';

  @override
  String get book_dictionaries => 'Diccionarios';

  @override
  String get book_dictionary_other => 'Diccionario para otros idiomas';

  @override
  String get book_dictionaries_order_note =>
      'Responde el primero que esté activado. Si no tiene entrada o no hay conexión con él, lo sustituyen los demás, en este orden.';

  @override
  String get book_offline_state_missing => 'No descargado';

  @override
  String get book_lookup_card_settings => 'La tarjeta';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'No está en $dictionary. De $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why De $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Sin respuesta de $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Todos los diccionarios para esta palabra están desactivados.';

  @override
  String get book_lookup_did_you_mean => 'Quizás quisiste decir:';

  @override
  String get book_dictionary_about_apple =>
      'De Apple, se activa en Configuración de iOS';

  @override
  String get book_dictionary_about_guifan => 'Chino estándar, con inglés';

  @override
  String get book_dictionary_about_moedict =>
      'De Taiwán, también palabras antiguas';

  @override
  String get book_dictionary_about_hanying => 'Bilingüe';

  @override
  String get book_dictionary_about_cedict =>
      'Sin conexión, bilingüe · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enciclopedia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratis, muchos idiomas';

  @override
  String get book_lookup_google => 'Buscar en Google';

  @override
  String get book_translator_apple => 'Traductor de Apple';

  @override
  String get book_translator_ai => 'Modelo de IA';

  @override
  String get book_translator_about_google => 'Gratis, sin clave';

  @override
  String get book_translator_about_apple =>
      'En este iPhone: el texto no sale de él';

  @override
  String get book_translator_about_deepl =>
      'Tu clave de API de DeepL; el plan gratuito ofrece 500.000 caracteres al mes';

  @override
  String get book_translator_about_azure =>
      'Tu clave de Azure Translator; el nivel gratuito ofrece 2 millones de caracteres al mes';

  @override
  String get book_translator_about_ai =>
      'El servicio que usa Preguntar a la IA; también dice qué significa aquí la palabra';

  @override
  String get book_translator_key => 'Clave';

  @override
  String get book_translator_region => 'Región';

  @override
  String get book_translator_url => 'Dirección de la API';

  @override
  String get book_translator_model => 'Modelo';

  @override
  String get book_translator_keys_stay =>
      'Las claves se quedan en el almacenamiento seguro del dispositivo. No se sincronizan, y solo puede incluirlas una copia protegida con contraseña.';

  @override
  String get book_translator_show_key => 'Mostrar clave';

  @override
  String get book_translator_hide_key => 'Ocultar clave';

  @override
  String get book_translator_key_failed =>
      'No se pudo guardar la clave en este dispositivo. Funcionará hasta que se cierre la app.';

  @override
  String get book_form_possessive => 'posesivo';

  @override
  String get book_form_plural => 'plural';

  @override
  String get book_form_past => 'pasado';

  @override
  String get book_form_past_participle => 'participio pasado';

  @override
  String get book_form_ing => 'participio presente';

  @override
  String get book_form_third => 'tercera persona del singular';

  @override
  String get book_form_comparative => 'comparativo';

  @override
  String get book_form_superlative => 'superlativo';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds de $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Una forma de $base';
  }

  @override
  String get book_lookup_more => 'Más';

  @override
  String get book_lookup_less => 'Menos';

  @override
  String get book_offline_dictionary => 'Diccionario sin conexión';

  @override
  String book_offline_delete_msg(String size) {
    return '¿Eliminar el diccionario sin conexión? Para usarlo habrá que descargarlo de nuevo ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'No se pudo eliminar el diccionario.';

  @override
  String book_offline_download(String size) {
    return 'Descargar ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Descargando… $percent%';
  }

  @override
  String get book_offline_failed => 'No se pudo descargar el diccionario.';

  @override
  String get book_auto_slower => 'Más lento';

  @override
  String get book_auto_faster => 'Más rápido';

  @override
  String book_auto_wpm(int words) {
    return '$words ppm';
  }

  @override
  String get book_translate_paragraphs => 'Traducción bajo los párrafos';

  @override
  String get book_translate_paragraphs_about =>
      'Con el traductor elegido para buscar palabras';

  @override
  String get book_search_all_chapters => 'Buscar en todos los capítulos';

  @override
  String get book_search_opened_only =>
      'Solo se buscó en los capítulos descargados o ya abiertos; los demás se obtienen de la fuente';

  @override
  String get book_pictures => 'Imágenes';

  @override
  String book_picture_number(int number) {
    return 'Imagen $number';
  }

  @override
  String get book_no_pictures => 'Este libro no tiene imágenes.';

  @override
  String get book_no_pictures_opened =>
      'No hay imágenes en los capítulos abiertos hasta ahora.';

  @override
  String get book_pictures_all_chapters => 'Revisar todos los capítulos';

  @override
  String get book_pictures_opened_only =>
      'Solo se revisaron los capítulos abiertos hasta ahora; el resto se pide a la fuente';

  @override
  String get book_show_in_book => 'Ver en el libro';

  @override
  String get vocabulary => 'Vocabulario';

  @override
  String get vocabulary_empty =>
      'Aquí aparecen las palabras que guardes desde la tarjeta de un libro.';

  @override
  String get vocabulary_go_to_place => 'Ir al pasaje';

  @override
  String get vocabulary_book_gone => 'Ese libro ya no está en tu biblioteca.';

  @override
  String get vocabulary_all_books => 'Todos los libros';

  @override
  String get vocabulary_review => 'Repasar';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras hoy',
      one: '1 palabra hoy',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nada pendiente';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nada pendiente · próximo repaso: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Próximo repaso: $when';
  }

  @override
  String get vocabulary_when_later => 'hoy más tarde';

  @override
  String get vocabulary_when_tomorrow => 'mañana';

  @override
  String vocabulary_when_day(String day) {
    return 'el $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count hoy',
      one: 'Queda 1 hoy',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Mostrar la respuesta';

  @override
  String get review_again => 'Otra vez';

  @override
  String get review_hard => 'Difícil';

  @override
  String get review_good => 'Bien';

  @override
  String get review_easy => 'Fácil';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Listo por hoy';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras repasadas',
      one: '1 palabra repasada',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Diez más';

  @override
  String get anki_add => 'Agregar a Anki';

  @override
  String get anki_export => 'Exportar para Anki';

  @override
  String get anki_added => 'Agregada a Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count palabras nuevas',
      one: 'Enviar 1 palabra nueva',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras enviadas a Anki',
      one: '1 palabra enviada a Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Actualizada en Anki';

  @override
  String get anki_connect_missing =>
      'Abre Anki con el complemento AnkiConnect para agregar tarjetas.';

  @override
  String get anki_mobile_missing => 'Instala AnkiMobile para agregar tarjetas.';

  @override
  String anki_failed(String error) {
    return 'Anki no aceptó la tarjeta: $error';
  }

  @override
  String get anki_settings => 'Tarjetas de Anki';

  @override
  String get anki_button => 'Tarjeta con un toque';

  @override
  String get anki_button_info =>
      'Un botón en la tarjeta de la palabra la añade a Anki al momento';

  @override
  String get anki_word_audio => 'Audio de la palabra';

  @override
  String get anki_picture => 'Imagen';

  @override
  String get anki_deck => 'Mazo';

  @override
  String get anki_note_type => 'Tipo de nota';

  @override
  String get anki_front_field => 'Campo del anverso';

  @override
  String get anki_back_field => 'Campo del reverso';

  @override
  String get anki_profile => 'Perfil de AnkiMobile (opcional)';

  @override
  String local_scan_failed(String error) {
    return 'No se pudo leer tu carpeta de libros: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'No se pudo guardar tu biblioteca: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count libros siguen en iCloud: sus capítulos llegan con Wi-Fi o al abrirlos',
      one: '1 libro sigue en iCloud: sus capítulos llegan con Wi-Fi o al abrirlo',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'No se pudo leer $names: está dañado o protegido con DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'No se pudo abrir $names: puede que la carpeta se haya movido o que ya no haya acceso a su unidad o a iCloud';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'No se puede abrir $names: ya no se puede acceder a la carpeta. Vuelve a elegirla.';
  }

  @override
  String get book_note_hint => 'Agregar una nota';

  @override
  String get book_finished => 'Has llegado al final';

  @override
  String book_next(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get book_theme_auto => 'Automático';

  @override
  String get book_theme_white => 'Blanco';

  @override
  String get book_theme_paper => 'Papel';

  @override
  String get book_theme_calm => 'Calma';

  @override
  String get book_theme_focus => 'Concentración';

  @override
  String get book_theme_quiet => 'Silencio';

  @override
  String get book_theme_night => 'Noche';

  @override
  String get book_theme_custom => 'Personalizado';

  @override
  String get book_font => 'Fuente';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Fuente para libros en chino';

  @override
  String book_font_delete_msg(String size) {
    return '¿Eliminar esta fuente? Para usarla habrá que descargarla de nuevo ($size).';
  }

  @override
  String get book_font_failed => 'No se pudo descargar la fuente.';

  @override
  String get book_view => 'Vista';

  @override
  String get book_view_books => 'Vista de libros';

  @override
  String get book_view_web => 'Vista de novelas web';

  @override
  String get book_view_pages => 'Páginas';

  @override
  String get book_view_scroll => 'Desplazamiento';

  @override
  String get book_stop_at_chapter_ends => 'Parar al final del capítulo';

  @override
  String get book_page_turn => 'Paso de página';

  @override
  String get book_turn_slide => 'Deslizar';

  @override
  String get book_turn_curl => 'Curvar';

  @override
  String get book_turn_fade => 'Fundido';

  @override
  String get book_turn_none => 'Ninguno';

  @override
  String get book_two_pages => 'Dos páginas si hay anchura';

  @override
  String get book_taps => 'Toques';

  @override
  String get book_taps_margins => 'Márgenes pasan';

  @override
  String get book_taps_forward => 'Ambos avanzan';

  @override
  String get book_taps_none => 'Solo controles';

  @override
  String get book_layout => 'Diseño';

  @override
  String get book_line_spacing => 'Interlineado';

  @override
  String get book_as_book => 'Del libro';

  @override
  String get book_margins => 'Márgenes';

  @override
  String get book_line_length => 'Longitud de línea';

  @override
  String get book_character_spacing => 'Espacio entre letras';

  @override
  String get book_word_spacing => 'Espacio entre palabras';

  @override
  String get book_paragraphs => 'Párrafos';

  @override
  String get book_paragraphs_indent => 'Con sangría';

  @override
  String get book_paragraphs_spaced => 'Separados';

  @override
  String get book_justify => 'Justificar texto';

  @override
  String get book_hyphenate => 'Partir palabras';

  @override
  String get book_bold => 'Texto en negrita';

  @override
  String get book_publisher_styles => 'Diseño del libro';

  @override
  String get book_horizontal_text => 'Texto horizontal';

  @override
  String get book_vertical_text => 'Escritura vertical';

  @override
  String get book_marks => 'Marcas';

  @override
  String get book_no_marks =>
      'Todavía no hay nada marcado. Toca el marcador de arriba o selecciona texto para resaltarlo.';

  @override
  String get book_no_notes =>
      'Todavía no hay notas. Selecciona texto para agregar una.';

  @override
  String book_note_line(String note) {
    return 'Nota: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'página $page de $total';
  }

  @override
  String get book_other_buttons => 'Otros botones';

  @override
  String get book_jump_title => 'Ir a';

  @override
  String get book_jump_page => 'Página';

  @override
  String get book_jump_chapter => 'Capítulo';

  @override
  String get book_jump_percent => 'Porcentaje';

  @override
  String get book_line_guide => 'Guía de línea';

  @override
  String get book_status_line => 'Línea de estado';

  @override
  String get book_show_page => 'Número de página';

  @override
  String get book_show_place => 'Número de página o capítulo';

  @override
  String get book_show_pages_left => 'Páginas restantes del capítulo';

  @override
  String get book_show_time_left => 'Tiempo restante del capítulo';

  @override
  String get book_show_percent => 'Porcentaje del libro';

  @override
  String get book_read_aloud => 'Leer en voz alta';

  @override
  String get book_nothing_to_read => 'Aquí no hay nada que leer en voz alta';

  @override
  String get book_sleep_timer => 'Temporizador';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fin del capítulo';

  @override
  String get sleep_episode_end => 'Fin del episodio';

  @override
  String get sleep_timer_paused => 'Pausado por el temporizador';

  @override
  String sleep_timer_again(String length) {
    return 'Temporizador reiniciado: $length';
  }

  @override
  String get sleep_time_left => 'Tiempo restante';

  @override
  String get sleep_set_for => 'Programado';

  @override
  String get sleep_stops_at => 'Se detiene a las';

  @override
  String sleep_stops_at_time(String time) {
    return 'Se detiene a las $time';
  }

  @override
  String get sleep_or_at_end => 'O detener al final';

  @override
  String get sleep_this_chapter => 'de este capítulo';

  @override
  String get sleep_this_file => 'de este archivo';

  @override
  String get sleep_this_episode => 'de este episodio';

  @override
  String get sleep_the_book => 'del libro';

  @override
  String get sleep_whole_book => 'todo el libro';

  @override
  String sleep_in(String time) {
    return 'en $time';
  }

  @override
  String get tts_back_to_voice => 'Volver a lo que se está leyendo';

  @override
  String get tts_voice_automatic => 'Automática';

  @override
  String get tts_voice_system => 'La voz del sistema';

  @override
  String get book_voice => 'Voz';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Mejorada';

  @override
  String get book_voice_download => 'Conseguir una voz de Apple mejor';

  @override
  String get book_voice_download_how =>
      'Sal de Tabiyomi y abre Configuración de iOS (el engranaje gris) y luego Accesibilidad › Leer y pronunciar › Voces. Elige el idioma y descarga una voz marcada como Mejorada o Premium. Luego aparecerá aquí.';

  @override
  String get speech_rules => 'Reglas de pronunciación';

  @override
  String get speech_rules_empty =>
      'Una regla sustituye un nombre, palabra o lectura por cómo debe sonar, antes de que lo lea cualquier voz.';

  @override
  String get speech_rule_add => 'Agregar regla';

  @override
  String get speech_rule_edit => 'Editar regla';

  @override
  String get speech_rule_find => 'Buscar';

  @override
  String get speech_rule_replace => 'Decir en su lugar';

  @override
  String get speech_rule_regex => 'Expresión regular';

  @override
  String get speech_rule_sample => 'Frase de ejemplo';

  @override
  String get speech_rule_silent => 'No se pronuncia';

  @override
  String speech_rule_sounds(String text) {
    return 'Se pronuncia: $text';
  }

  @override
  String get speech_rule_deleted => 'Regla eliminada';

  @override
  String get removed_from_library => 'Quitado de la biblioteca';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos quitados de la biblioteca',
      one: '1 título quitado de la biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Quitado de la biblioteca, archivos importados incluidos';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como leídos',
      one: '1 título marcado como leído',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como no leídos',
      one: '1 título marcado como no leído',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Aún no hay nada en esta categoría';

  @override
  String get empty_category_hint =>
      'Mantén presionado un título en la biblioteca para seleccionarlo y asigna sus categorías.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos nuevos en $_temp0',
      one: '1 capítulo nuevo',
      zero: 'No hay capítulos nuevos',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '1 título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters episodios nuevos en $_temp0',
      one: '1 episodio nuevo',
      zero: 'No hay episodios nuevos',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos omitidos según tu configuración de actualización',
      one: '1 título omitido según tu configuración de actualización',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Errores de actualización borrados';

  @override
  String get scale_type_fill_screen => 'Llenar pantalla';

  @override
  String get scale_type_shrink => 'Solo reducir';

  @override
  String get danmaku_outline_thin => 'Fino';

  @override
  String get danmaku_outline_thick => 'Grueso';

  @override
  String get danmaku_no_outline => 'Sin contorno';

  @override
  String get player_finding_video => 'Buscando el video';

  @override
  String get player_other_servers => 'Probar otro servidor';

  @override
  String get player_release_to_cancel => 'Suelta para cancelar';

  @override
  String get player_video_failed => 'Este video no se cargó';

  @override
  String player_video_failed_from(String source) {
    return 'El video de $source no se cargó';
  }

  @override
  String get danmaku_no_limit => 'Sin límite';

  @override
  String get danmaku_white => 'Todos en blanco';

  @override
  String get reload_chapter => 'Recargar capítulo';

  @override
  String get downloads_disk_full =>
      'No hay suficiente espacio. Las descargas están en pausa.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos en cola. Las descargas están en pausa.',
      one: '1 capítulo en cola. Las descargas están en pausa.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios en cola. Las descargas están en pausa.',
      one: '1 episodio en cola. Las descargas están en pausa.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Última copia';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novelas',
      one: '1 novela',
    );
    return '$manga manga, $anime anime y $_temp0 en tu biblioteca ahora.';
  }

  @override
  String get device_sync_leave_message =>
      'No se elimina nada, ni aquí ni allí. Lo que elimines aquí entretanto volverá si este dispositivo se une de nuevo.';

  @override
  String get sync_between_devices => 'Entre tus dispositivos';

  @override
  String get sync_through_storage => 'Con un almacenamiento tuyo';

  @override
  String get sync_pair_with => 'Vincular con un dispositivo o servidor';

  @override
  String get sync_pair_with_summary => 'Escanea su código o pega su enlace';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'equipo',
      'other': 'dispositivo',
    });
    return 'Permitir que otros se vinculen con este $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Guarda la biblioteca mientras la app está abierta';

  @override
  String get webdav_summary => 'Nextcloud, un NAS, tu propio servidor';

  @override
  String get webdav_address => 'Dirección';

  @override
  String get webdav_address_invalid => 'Esto no es una dirección';

  @override
  String get webdav_change => 'Cambiar la dirección';

  @override
  String get webdav_connect => 'Conectar';

  @override
  String sync_with_name(String name) {
    return 'Con $name';
  }

  @override
  String get sync_other_way => 'Sincronizar de otra forma';

  @override
  String get sync_stop_storage_message =>
      'No se borra nada, ni aquí ni en el almacenamiento.';

  @override
  String get storage_away => 'No se puede acceder al almacenamiento';

  @override
  String get storage_away_help => 'Comprueba la conexión y la dirección.';

  @override
  String get storage_certificate =>
      'Este dispositivo no confía en su certificado.';

  @override
  String get storage_sign_in => 'Nombre o contraseña incorrectos.';

  @override
  String get storage_forbidden => 'Esta cuenta no puede guardar archivos ahí.';

  @override
  String get storage_not_found => 'No hay nada en esta dirección.';

  @override
  String get storage_not_webdav => 'Esta dirección no responde como WebDAV.';

  @override
  String get storage_conflict =>
      'El almacenamiento no pudo dejar ahí el archivo. Comprueba la dirección.';

  @override
  String get storage_locked =>
      'Un archivo del almacenamiento está bloqueado. Inténtalo más tarde.';

  @override
  String get storage_full => 'El almacenamiento está lleno.';

  @override
  String get storage_other => 'El almacenamiento respondió con un error.';

  @override
  String storage_file_damaged(String device) {
    return 'Un archivo de $device en el almacenamiento está dañado y se ha omitido.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device tiene un Tabiyomi más nuevo. Actualiza este para recibir lo que envía.';
  }

  @override
  String get storage_device_unnamed => 'Otro dispositivo';

  @override
  String get storage_devices_none =>
      'Ningún dispositivo se ha sincronizado aquí todavía';

  @override
  String get storage_forget_message =>
      'Sus archivos se quitan del almacenamiento. Lo que sincronizó se queda en tus dispositivos.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordenador',
      'other': 'dispositivo',
    });
    return 'Tus otros dispositivos adoptan la biblioteca de este $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computadora',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recibe todo de tus otros dispositivos';
  }

  @override
  String get sync_upload_storage_info =>
      'Los datos de este dispositivo sobrescribirán los de los otros en lo que también tengan. Allí no se borra nada.';

  @override
  String get sync_download_storage_info =>
      'Trae todo desde el almacenamiento. En este dispositivo no se borra nada.';

  @override
  String get storage_forget_unnamed => '¿Quitar el otro dispositivo?';

  @override
  String get download_video_quality => 'Calidad de video';

  @override
  String get download_video_quality_subtitle =>
      'Qué video se descarga de un episodio cuando la fuente ofrece varios.';

  @override
  String get download_video_first => 'El primero de la fuente';

  @override
  String get download_video_best => 'La mejor';

  @override
  String get download_video_smallest => 'La más ligera';

  @override
  String get keep_screen_on_while_downloading =>
      'Pantalla encendida al descargar';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Desde iOS 26, las descargas que inicias continúan con la pantalla bloqueada; las demás se detienen poco después';

  @override
  String get default_category => 'Categoría predeterminada';

  @override
  String get default_category_description =>
      'Adónde va un título al agregarlo a la biblioteca';

  @override
  String get default_category_ask => 'Preguntar siempre';

  @override
  String get default_category_none => 'Sin categoría';

  @override
  String added_to_category(String name) {
    return 'Agregado a $name';
  }

  @override
  String get change => 'Cambiar';

  @override
  String get mark_all_as_read => 'Marcar todo como leído';

  @override
  String get marked_as_read => 'Marcado como leído';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Combina esta copia con tu biblioteca o sustituye tus $_temp0 por ella.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Elimina tus $_temp0 y pone en su lugar los de esta copia. Todo lo demás queda como está.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Listo para reemplazar tus $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Se eliminan tus $_temp0 ($currentCount series) y se sustituyen por $backupCount series de esta copia. Todo lo demás queda como está, libros locales incluidos. Solo se puede deshacer revirtiendo.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'mangas',
      'anime': 'animes',
      'other': 'mangas y animes',
    });
    return 'Se reemplazaron tus $_temp0 por los de la copia. Series: $count.';
  }

  @override
  String get skip_intro_length => 'Duración del salto';

  @override
  String get danmaku_delay => 'Retraso de comentarios';

  @override
  String get danmaku_delay_hint =>
      'Para comentarios que llegan antes (+) o después (-) de tiempo. Se guarda para esta serie.';

  @override
  String get fullscreen_phone_info =>
      'Oculta el reloj y la batería mientras lees.';

  @override
  String get restore_kotatsu_warning =>
      'Sustituye tus mangas y sus categorías por los de la copia. El anime, las novelas y los libros locales se quedan. No se trasladan los capítulos ni el progreso de lectura.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes no están instaladas: $names',
      one: '1 fuente no está instalada: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Preguntar a la IA';

  @override
  String get ask_grammar => 'Gramática';

  @override
  String get ask_simpler => 'Más sencillo';

  @override
  String get ask_background => 'Contexto';

  @override
  String get ask_field_hint => 'Haz tu propia pregunta';

  @override
  String get ask_send => 'Enviar';

  @override
  String get ask_stop => 'Detener';

  @override
  String get ask_thinking => 'Pensando…';

  @override
  String ask_asking(String service) {
    return 'Preguntando a $service…';
  }

  @override
  String get ask_this_iphone => 'Este iPhone';

  @override
  String get ask_my_computer => 'Mi computadora';

  @override
  String get ask_other_address => 'Otra dirección';

  @override
  String ask_stood_in(String problem) {
    return '$problem Respondió este iPhone.';
  }

  @override
  String get ask_settings => 'Configuración de Preguntar a la IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service aún no tiene clave.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service necesita una dirección y un modelo.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service no aceptó la clave.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'La cuenta de $service no tiene saldo.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service alcanzó su límite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count tokens por minuto',
      'tokens_day': '$count tokens por día',
      'requests_day': '$count solicitudes por día',
      'other': '$count solicitudes por minuto',
    });
    return '$service le permite a este modelo $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Sigue solo en $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Vuelve a intentarlo en $time.';
  }

  @override
  String get ask_limit_try_later => 'Vuelve a intentarlo más tarde.';

  @override
  String get ask_other_model => 'Otro modelo';

  @override
  String get ask_other_translator => 'Otro traductor';

  @override
  String ask_fail_network(String service) {
    return 'No se puede conectar con $service. Comprueba la conexión.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service tardó demasiado en responder.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service bloqueó esta pregunta.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service no puede responder con $model. Elige otro modelo.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model necesita una cuenta de pago de $service. Elige otro modelo.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Tu clave de $service no puede usar $model. Elige otro modelo.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Esto es demasiado largo para $service. Prueba con una selección más corta.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service está teniendo problemas. Inténtalo más tarde.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service no envió respuesta.';
  }

  @override
  String get ask_fail_cut =>
      'La respuesta se cortó al llegar a su límite de longitud.';

  @override
  String get ask_stopped => 'Detenido.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service no pudo responder: $detail';
  }

  @override
  String get ask_device_off =>
      'Activa Apple Intelligence en Configuración del iPhone para usar su modelo.';

  @override
  String get ask_device_downloading =>
      'El iPhone aún está descargando su modelo.';

  @override
  String get ask_device_ineligible =>
      'Este iPhone no puede ejecutar el modelo de Apple.';

  @override
  String get ask_device_old => 'El modelo de Apple requiere iOS 26.';

  @override
  String get ask_device_language =>
      'El modelo de este iPhone no habla este idioma.';

  @override
  String get ask_device_about => 'Gratis y sin conexión; nada sale del iPhone';

  @override
  String get ask_keyless_note => 'Gratis sin clave: 2 preguntas por minuto.';

  @override
  String ask_sent(String service) {
    return '$service recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas.';
  }

  @override
  String get ask_sent_device => 'Todo se queda en este iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas, y puede usar lo que envían las claves gratuitas para mejorar sus productos.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter pasa la selección, su frase y párrafo, el título y autor del libro, y tus preguntas a la empresa que ejecuta el modelo.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud recibe la selección, su frase y párrafo, el título y autor del libro, y tus preguntas. Dice que no guarda nada de ello.';

  @override
  String get ask_sent_own =>
      'La selección, su frase y párrafo, el título y autor del libro, y tus preguntas van a la dirección que escribiste.';

  @override
  String get ask_none => 'Ninguno configurado';

  @override
  String get ask_group_paid => 'De paga';

  @override
  String get ask_group_own => 'Los tuyos';

  @override
  String get ask_key_optional => 'Clave (si la pide)';

  @override
  String get ask_get_key => 'Obtener clave';

  @override
  String get ask_choose_model => 'Elegir de la lista del servicio';

  @override
  String get ask_no_models => 'No hay modelos en la lista.';

  @override
  String get ask_models_works => 'Funcionan';

  @override
  String get ask_models_untried => 'Sin comprobar';

  @override
  String get ask_models_fail => 'No funciona';

  @override
  String get ask_models_check => 'Comprobar';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comprobar los $count',
      one: 'Comprobar',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Comprobando, $done de $total';
  }

  @override
  String get ask_models_patience => 'Tiempo límite por respuesta';

  @override
  String get ask_models_patience_about =>
      'Los modelos más lentos pasan a “No funciona”.';

  @override
  String get ask_models_check_about =>
      'La comprobación hace a cada modelo una pregunta breve.';

  @override
  String get ask_model_credit => 'Necesita saldo';

  @override
  String get ask_model_access => 'No disponible con tu clave';

  @override
  String get ask_model_unfit => 'No responde preguntas';

  @override
  String get ask_model_free => 'Gratis';

  @override
  String ask_model_slow(int seconds) {
    return 'Tardó más de $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'más de $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score de 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score de 100';
  }

  @override
  String get ask_sort_both => 'Mejores';

  @override
  String get ask_sort_fast => 'Más rápidos';

  @override
  String get ask_sort_smart => 'Más listos';

  @override
  String get ask_scores_from =>
      'Más listos: a cuántos de cada 100 modelos supera en las votaciones a ciegas de Arena. ≈ calculado por su antigüedad y precio.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model lleva $seconds s pensando.';
  }

  @override
  String get ask_testing => 'Probando…';

  @override
  String get ask_answer_in => 'Responder en';

  @override
  String get ask_save_note => 'Guardar como nota de la palabra';

  @override
  String get ask_note_saved => 'Guardado en la nota de la palabra';

  @override
  String book_lookup_all_senses(int count) {
    return 'Ver las $count acepciones';
  }

  @override
  String get book_lookup_examples => 'Ejemplos';

  @override
  String get book_lookup_has_none => 'sin entrada';

  @override
  String get book_lookup_no_reply => 'sin respuesta';

  @override
  String get book_lookup_arrange => 'Organizar diccionarios…';

  @override
  String get book_lookup_wants_key => 'requiere clave';

  @override
  String get book_lookup_keys_languages => 'Claves e idiomas…';

  @override
  String get ask_meaning => 'Significado aquí';

  @override
  String get ask_examples => 'Ejemplos';

  @override
  String ask_about(String text) {
    return 'Pregunta sobre “$text”';
  }

  @override
  String get ask_again => 'Preguntar de nuevo';

  @override
  String get ask_listen => 'Escuchar';

  @override
  String get ask_device_stand_in =>
      'Usar este iPhone cuando el servicio no responda';

  @override
  String get ask_who => '¿Quién debe responder?';

  @override
  String get ask_own_key => 'Con tu propia clave';

  @override
  String get ask_own_key_about =>
      'Gemini y Groq son gratis; o ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Agregar o cambiar…';

  @override
  String get ask_who_answers => 'Quién responde';

  @override
  String get ask_ready => 'Listo';

  @override
  String get ask_not_ready => 'Falta la clave';

  @override
  String get ask_add_service => 'Agregar un servicio';

  @override
  String get ask_add_service_about =>
      'Gratuitos, de paga, tu propia computadora';

  @override
  String get ask_answers => 'Respuestas';

  @override
  String get ask_language => 'Idioma';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Libro';

  @override
  String get ask_length => 'Extensión';

  @override
  String get ask_length_short => 'Corta';

  @override
  String get ask_length_long => 'Larga';

  @override
  String get ask_at_once => 'Preguntar el significado al instante';

  @override
  String get ask_at_once_about => 'En cuanto se abre Preguntar a la IA';

  @override
  String get ask_questions_on_card => 'Preguntas en la tarjeta';

  @override
  String get ask_own_question => 'Tu propia pregunta';

  @override
  String get ask_own_question_hint => '¿De dónde viene esta palabra?';

  @override
  String ask_use_service(String service) {
    return 'Usar $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Quitar $service';
  }

  @override
  String get ask_suggested => 'Recomendado';

  @override
  String ask_works(String service, String seconds) {
    return 'Funciona. $service respondió en $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Obtener clave gratis';

  @override
  String get ask_with_free_key => 'Con una clave gratuita';

  @override
  String get ask_no_key_about => 'Sin clave, 2 preguntas por minuto';

  @override
  String get ask_group_free_all => 'Gratis';

  @override
  String get ask_translator_needs => 'Elige un servicio para traducir con él';

  @override
  String ask_removed(String service) {
    return 'Se quitó $service';
  }

  @override
  String get manga_reader => 'Lector de manga';

  @override
  String get downloads_and_storage => 'Descargas y almacenamiento';

  @override
  String get backup_and_sync => 'Copias y sincronización';

  @override
  String get group_files_sources => 'Archivos y fuentes';

  @override
  String get settings_tab_backup => 'Copias';

  @override
  String get settings_tab_pages => 'Páginas';

  @override
  String get settings_tab_controls => 'Controles';

  @override
  String get settings_tab_page => 'Página';

  @override
  String get settings_tab_controls_screen => 'Controles y pantalla';

  @override
  String get settings_library_summary => 'Actualizaciones, categorías';

  @override
  String get settings_backup_summary =>
      'Copias, sincronización entre dispositivos';

  @override
  String get settings_voice_per_language => 'Se elige para cada idioma';

  @override
  String settings_needs_on(String name) {
    return 'Aparece cuando «$name» está activado';
  }

  @override
  String settings_needs_off(String name) {
    return 'Aparece cuando «$name» está desactivado';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Aparece cuando «$name» es «$value»';
  }

  @override
  String get settings_needs_dark => 'Aparece con un tema oscuro';

  @override
  String get settings_needs_categories => 'Aparece cuando hay categorías';

  @override
  String get discard_changes => '¿Descartar los cambios?';

  @override
  String get discard => 'Descartar';

  @override
  String get settings_needs_change =>
      'Aparece tras un cambio en la biblioteca que se puede deshacer';

  @override
  String get flash_frequency => 'Frecuencia del destello';

  @override
  String get flash_length => 'Duración del destello';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cada $n páginas',
      one: 'Cada página',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Decodificación de video';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Aspecto de los subtítulos';

  @override
  String chapter_numbered(int number) {
    return 'Capítulo $number';
  }

  @override
  String get add_files => 'Agregar archivos';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Quedan $time';
  }

  @override
  String get downloads_by_title_info =>
      'Ver cuánto ocupa cada título y eliminar capítulos o episodios';

  @override
  String get free_space => 'Liberar espacio';

  @override
  String get delete_read_downloads => 'Eliminar lo leído y visto';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas',
      one: '1 descarga',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas eliminadas',
      one: 'Descarga eliminada',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Más grandes primero';

  @override
  String page_of(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get unfinished => 'Sin terminar';

  @override
  String get source_check_title => 'Comprobar mis fuentes';

  @override
  String get source_check_subtitle =>
      'Pide la primera página a cada fuente instalada';

  @override
  String get source_check_start => 'Comprobar de nuevo';

  @override
  String get source_check_stop => 'Detener';

  @override
  String source_check_progress(int done, int total) {
    return 'Comprobando: respondieron $done de $total';
  }

  @override
  String source_check_last(String when) {
    return 'Última comprobación: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes necesitan atención',
      one: '1 fuente necesita atención',
      zero: 'Todas las fuentes que respondieron funcionan',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'En espera';

  @override
  String get source_check_asking => 'Comprobando';

  @override
  String get source_check_unchecked => 'Sin comprobar';

  @override
  String get source_check_works => 'Funciona';

  @override
  String source_check_slow(int seconds) {
    return 'Funciona, pero lenta ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Respondió sin títulos';

  @override
  String get source_problem_browser => 'Pide una comprobación en el navegador';

  @override
  String get source_problem_refused => 'El sitio rechazó la solicitud';

  @override
  String get source_problem_busy => 'Demasiadas solicitudes: espera un poco';

  @override
  String get source_problem_page_missing =>
      'Página no encontrada: el sitio puede haberse movido';

  @override
  String get source_problem_site_not_found =>
      'No se encontró la dirección del sitio';

  @override
  String get source_problem_no_connection => 'No se pudo conectar';

  @override
  String get source_problem_site_down => 'El sitio tiene problemas';

  @override
  String get source_problem_timed_out => 'Sin respuesta a tiempo';

  @override
  String get source_problem_extension => 'Error en la extensión';

  @override
  String get source_check_open_web => 'Abrir en vista web';

  @override
  String get source_check_hide => 'Ocultar fuente';

  @override
  String source_hidden(String name) {
    return '$name está oculta. El filtro de Explorar la vuelve a mostrar.';
  }

  @override
  String get sourceless_title => 'Títulos sin fuente';

  @override
  String get sourceless_none =>
      'Todos los títulos de tu biblioteca tienen su fuente';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Instalarla';

  @override
  String get sourceless_installing => 'Instalando';

  @override
  String get missing_sources_title => 'Tu biblioteca volvió';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mangas',
      one: '1 manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animes',
      one: '1 anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novelas',
      one: '1 novela',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para abrirse necesitan $count fuentes:',
      one: 'Para abrirse necesitan una fuente:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Instalar $count fuentes',
      one: 'Instalar 1 fuente',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Instalando $index de $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes instaladas',
      one: '1 fuente instalada',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Instalar $name';
  }

  @override
  String extension_installed(String name) {
    return '$name instalada';
  }

  @override
  String get open => 'Abrir';

  @override
  String get later => 'Más tarde';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos tienen una fuente que ninguno de tus repositorios ofrece. Están en «Títulos sin fuente».',
      one: '1 título tiene una fuente que ninguno de tus repositorios ofrece. Está en «Títulos sin fuente».',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first y $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second y $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos necesitan sus fuentes. Agrega los repositorios de los que vienen.',
      one: '1 título necesita su fuente. Agrega el repositorio del que viene.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count fuentes.',
      one: 'Falta 1 fuente.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos aún no se abren.',
      one: '1 título aún no se abre.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Buscar en todas las fuentes';

  @override
  String get discover => 'Descubrir';

  @override
  String get filter_languages => 'Filtrar idiomas';

  @override
  String get own_files => 'Tus archivos';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'este iPhone',
      'ipad': 'este iPad',
      'computer': 'esta computadora',
      'other': 'este dispositivo',
    });
    return 'En $_temp0';
  }

  @override
  String get shelf_this_season => 'Esta temporada';

  @override
  String get source_advice_browser =>
      'Ábrela en la vista web, pasa la comprobación e inténtalo de nuevo.';

  @override
  String site_check_title(String site) {
    return '$site quiere saber que eres humano';
  }

  @override
  String get site_check_advice =>
      'Pasa su comprobación una vez y esta página se cargará sola.';

  @override
  String get site_check_open => 'Abrir la comprobación';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos lo esperan',
      one: '1 título lo espera',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Ábrela en la vista web: puede pedir una comprobación o iniciar sesión.';

  @override
  String get source_advice_busy => 'Espera unos minutos e inténtalo de nuevo.';

  @override
  String get source_advice_page_missing =>
      'Comprueba la dirección de la fuente en su configuración o actualiza la extensión.';

  @override
  String get source_advice_site_not_found =>
      'Comprueba tu conexión y la dirección de la fuente en su configuración.';

  @override
  String get source_advice_no_connection =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get source_advice_site_down => 'Inténtalo más tarde.';

  @override
  String get source_advice_timed_out =>
      'Inténtalo de nuevo o ábrela en la vista web para ver si el sitio funciona.';

  @override
  String get source_advice_extension =>
      'Busca una actualización de la extensión.';

  @override
  String source_scrambles_pages(String name) {
    return '$name desordena las imágenes de sus páginas y necesita un paso que esta aplicación no ejecuta';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'datos de imagen',
      'zip': 'entrada de ZIP',
      'other': 'texto',
    });
    return '$name devuelve páginas que esta aplicación todavía no puede mostrar ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'El servidor de extensiones respondió HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'El servidor de extensiones no envió nada (HTTP $status). Verifica que esté en funcionamiento en Configuración > Explorar > Servidor de extensiones.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'No se pudo leer la respuesta del servidor de extensiones (HTTP $status)';
  }

  @override
  String get episode_details => 'Detalles del episodio';

  @override
  String get web_episode_info => 'Títulos e imágenes de episodios de la web';

  @override
  String get web_episode_info_info =>
      'También días de estreno, marcas de relleno y puntuaciones. Envía el nombre del título a AniList y AniZip, y uno en chino a Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'El episodio $number se emite el $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'El episodio $number se emite hoy, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'El episodio $number se emite mañana, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Capítulo nuevo previsto hacia el $day';
  }

  @override
  String get chapter_expected_today => 'Capítulo nuevo previsto hoy';

  @override
  String get chapter_expected_tomorrow => 'Capítulo nuevo previsto mañana';

  @override
  String next_release(String day) {
    return 'Próximo lanzamiento: $day';
  }

  @override
  String get next_release_today => 'Próximo lanzamiento: hoy';

  @override
  String get next_release_tomorrow => 'Próximo lanzamiento: mañana';

  @override
  String episode_expected(String day) {
    return 'Episodio nuevo previsto hacia el $day';
  }

  @override
  String get episode_expected_today => 'Episodio nuevo previsto hoy';

  @override
  String get episode_expected_tomorrow => 'Episodio nuevo previsto mañana';

  @override
  String get blur_unwatched_pictures =>
      'Difuminar imágenes de episodios no vistos';

  @override
  String get blur_unwatched_pictures_info => 'La del siguiente se ve nítida';

  @override
  String get stall_title => 'La carga está tardando';

  @override
  String get no_internet => 'Sin Internet';

  @override
  String get lock_stream_ended => 'La transmisión se cortó';

  @override
  String get lock_file_gone => 'El archivo ya no está';

  @override
  String get lock_sound_taken => 'Otra app tomó el sonido';

  @override
  String try_server(String server) {
    return 'Probar $server';
  }

  @override
  String get keep_waiting => 'Seguir esperando';

  @override
  String get load_again => 'Volver a cargar';

  @override
  String get reader_translate_page => 'Traducir la página';

  @override
  String get reader_show_original => 'Mostrar el original';

  @override
  String get reader_translating => 'Traduciendo…';

  @override
  String get reader_reading_page => 'Leyendo la página';

  @override
  String reader_words_unread(String name) {
    return '$name no pudo leer la página.';
  }

  @override
  String get reader_load_page_again => 'Volver a cargar esta página';

  @override
  String get reader_load_again_failed =>
      'No se pudo volver a cargar esta página.';

  @override
  String get reader_go_to_page => 'Ir a la página';

  @override
  String get torrent_waiting => 'Esperando al torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pares',
      one: '1 par',
      zero: 'Aún sin pares',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% descargado';
  }

  @override
  String get torrent_no_peers => 'Ningún par respondió para este torrent';

  @override
  String get scrub_pictures => 'Imágenes al avanzar';

  @override
  String get scrub_pictures_info =>
      'Muestra el fotograma al que arrastras en la barra; carga algo más de la transmisión';

  @override
  String get skip_stream_ads => 'Saltar anuncios en las transmisiones';

  @override
  String get skip_stream_ads_info =>
      'Quita los anuncios insertados en un vídeo, al reproducir y al descargar';

  @override
  String subtitle_key_refused(String source) {
    return '$source: clave rechazada';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: límite alcanzado';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: sin respuesta';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: no se puede conectar';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: solicitud rechazada';
  }

  @override
  String get subtitle_broken => 'No se pudo abrir';

  @override
  String get subtitle_fragment => 'Solo unas pocas líneas';

  @override
  String get subtitle_other_language => 'Está en otro idioma';

  @override
  String subtitle_loaded(String source) {
    return 'Subtítulo cargado: $source';
  }

  @override
  String get cast => 'Transmitir a una TV';

  @override
  String get cast_searching => 'Buscando TV…';

  @override
  String get cast_none_found =>
      'No se encontró ningún Chromecast ni Google TV. La TV tiene que estar en la misma red Wi-Fi.';

  @override
  String get cast_local_network =>
      'Tabiyomi también necesita que Red local esté activada en Configuración.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Elige un Apple TV o una TV con AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Reproducir el video en $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Conectando con $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Reconectando con $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Cargando en $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Reproduciendo en $device';
  }

  @override
  String get cast_stop => 'Dejar de transmitir';

  @override
  String get cast_volume => 'Volumen de la TV';

  @override
  String get cast_torrent => 'Los torrents no se pueden reproducir en una TV.';

  @override
  String get cast_separate_audio =>
      'Este sonido es un archivo aparte, que una TV no puede reproducir a la vez. Elige el sonido propio del video para transmitirlo.';

  @override
  String cast_format(String device, String format) {
    return '$device no puede reproducir video $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device no puede reproducir sonido $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'No se pudo conectar con $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device no pudo reproducir este video';
  }

  @override
  String cast_lost(String device) {
    return 'Se perdió la conexión con $device. Puede que siga reproduciendo.';
  }

  @override
  String cast_ended(String device) {
    return 'Terminó la transmisión a $device';
  }

  @override
  String cast_sound_only(String device) {
    return '$device solo reproduce sonido';
  }

  @override
  String get cast_no_network => 'Conéctate a una red Wi-Fi para transmitir';

  @override
  String get backup_copy_to_sync =>
      'Copiar las copias automáticas a la computadora de sincronización';

  @override
  String get backup_copy_never => 'Aún no se ha copiado ninguna';

  @override
  String backup_copy_last(String when, String size) {
    return 'Última copia: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'La última copia era demasiado grande para la computadora de sincronización (límite: $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Actualiza la computadora de sincronización para guardar copias en ella';

  @override
  String get backup_copy_needs_auto =>
      'Las copias automáticas están desactivadas';

  @override
  String get settings_needs_sync_computer =>
      'Aparece al vincular una computadora de sincronización';

  @override
  String get settings_needs_paired =>
      'Aparece cuando este dispositivo esté emparejado';

  @override
  String get sync_backups_title => 'En tu computadora de sincronización';

  @override
  String get sync_backups_loading => 'Buscando copias…';

  @override
  String get sync_backups_none => 'Aún no hay copias allí';

  @override
  String get sync_backups_unreachable =>
      'No se pudo conectar con la computadora de sincronización';

  @override
  String sync_backups_this_device(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get sync_backups_downloading => 'Descargando la copia';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done de $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'No se pudo descargar la copia: $error';
  }

  @override
  String get sync_backups_gone =>
      'Esa copia ya no está en la computadora de sincronización';

  @override
  String get device_sync_backups_section => 'Copias guardadas aquí';

  @override
  String get device_sync_backups_info =>
      'Los dispositivos vinculados copian aquí su copia automática más reciente. Se conservan las cinco últimas de cada uno.';

  @override
  String get device_sync_backup_delete_title => '¿Eliminar esta copia?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computadora',
      'other': 'dispositivo',
    });
    return 'La copia de seguridad de $name ($when) se quita de este $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Avisar de capítulos nuevos';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Comprueba varias veces al día, cuando $system lo permite, y envía una notificación silenciosa con los capítulos y episodios nuevos.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Las notificaciones de Tabiyomi están desactivadas. Permítelas en Configuración de $system, en Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'La actualización en segundo plano está desactivada en Configuración de iOS, así que no se busca nada con la app cerrada.';

  @override
  String get notify_new_chapters_restricted =>
      'Android limita el uso de batería de Tabiyomi, así que no se busca nada con la app cerrada.';

  @override
  String get open_settings => 'Abrir Configuración';

  @override
  String get turn_on => 'Activar';

  @override
  String get not_now => 'Ahora no';

  @override
  String get new_chapters_title => 'Capítulos nuevos';

  @override
  String get new_episodes_title => 'Episodios nuevos';

  @override
  String get new_chapters_and_episodes_title => 'Capítulos y episodios nuevos';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count títulos',
      one: 'En 1 título',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Desactivar avisos de este título';

  @override
  String get unmute_title_notifications => 'Activar avisos de este título';

  @override
  String tv_hidden_categories(String all) {
    return 'Todos los títulos están en una categoría oculta.\nMantén presionado OK en «$all» para mostrar una.';
  }

  @override
  String get tv_no_match => 'Ningún anime coincide';

  @override
  String tv_no_match_in(String category) {
    return 'Ningún anime coincide en «$category»';
  }

  @override
  String get tv_filters_match_none =>
      'Ningún anime coincide con los filtros actuales.\nCámbialos con el botón junto a la búsqueda.';

  @override
  String get recently_added => 'Agregados recientemente';

  @override
  String get tv_category_empty =>
      'Aún no hay anime en esta categoría.\nAgrega títulos desde la página de detalles de un título.';

  @override
  String tv_resume_at(String time) {
    return 'en $time';
  }

  @override
  String tv_new_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String get decoder_auto_hardware => 'Automático (hardware)';

  @override
  String get decoder_software => 'Software (sin hardware)';

  @override
  String source_has_episode(String number) {
    return 'Tiene el episodio $number';
  }

  @override
  String get source_not_there => 'No está';

  @override
  String get source_no_answer => 'No respondió';

  @override
  String get source_playing_now => 'Reproduciendo ahora';

  @override
  String back_to_source(String source) {
    return 'Volver a $source';
  }

  @override
  String get no_other_source_installed => 'No hay otra fuente instalada';

  @override
  String get auto_server => 'Cambiar de servidor solo';

  @override
  String get auto_server_info =>
      'Después de una falla o 20 segundos sin imagen';

  @override
  String player_trying_server(String server) {
    return 'Probando $server';
  }

  @override
  String get stream_stats => 'Datos de la transmisión';

  @override
  String get stream_stats_info =>
      'Tamaño, códec, velocidad y cuadros perdidos sobre el video';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s por delante';
  }

  @override
  String stats_dropped(int count) {
    return '$count perdidos';
  }

  @override
  String get mobile_data_quality => 'Calidad máxima con datos móviles';

  @override
  String get mobile_data_as_given => 'La que dé la fuente';

  @override
  String get frame_back => 'Cuadro anterior';

  @override
  String get frame_forward => 'Cuadro siguiente';

  @override
  String get skip_mark_start => 'Empieza aquí';

  @override
  String get skip_mark_end => 'Termina aquí';

  @override
  String skip_mark_at(String time) {
    return 'Imagen en $time';
  }

  @override
  String get skip_left_after => 'Video que queda tras el ending';

  @override
  String get frame => 'Cuadro';

  @override
  String get unread_only => 'Solo no leídos';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quitados de Novedades',
      one: 'Quitado de Novedades',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Aún no se ha comprobado';

  @override
  String get checked_just_now => 'Comprobado ahora mismo';

  @override
  String checked_when(String when) {
    return 'Comprobado: $when';
  }

  @override
  String get checked_yesterday => 'Comprobado ayer';

  @override
  String n_failed(int count) {
    return '$count con error';
  }

  @override
  String get check_now => 'Comprobar ahora';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episodios nuevos',
      'other': 'capítulos nuevos',
    });
    return 'Avisarme de $_temp0';
  }

  @override
  String get install_the_source => 'Instalar la fuente';

  @override
  String get change_source => 'Cambiar de fuente';

  @override
  String get source_not_installed => 'La fuente no está instalada';

  @override
  String get show_original => 'Mostrar original';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown de $count';
  }

  @override
  String get description_not_loaded => 'No se pudo cargar la descripción';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reintentar $count fuentes',
      one: 'Reintentar 1 fuente',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source no está instalada';
  }

  @override
  String get no_downloads_hint =>
      'Aquí aparece lo que descargues para leer o ver sin conexión.';

  @override
  String get delete_watched_downloads => 'Eliminar lo visto';

  @override
  String get delete_read_only_downloads => 'Eliminar lo leído';

  @override
  String done_of_total(String done, String total) {
    return '$done de $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Sin configurar';

  @override
  String get not_synced_yet => 'Aún sin sincronizar';

  @override
  String synced_with(String time, String host) {
    return '$time con $host';
  }

  @override
  String n_left(int count) {
    return 'Faltan $count';
  }

  @override
  String n_today(int count) {
    return '$count hoy';
  }

  @override
  String get titles_tile => 'Títulos';

  @override
  String get remove_from_continue => 'Quitar de Continuar';

  @override
  String get removed_from_continue => 'Quitado de Continuar';

  @override
  String get title_page => 'Página del título';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitar $count títulos',
      one: 'Quitar $count título',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Buscar en todas las fuentes de $kind';
  }

  @override
  String get search_extensions => 'Buscar extensiones';

  @override
  String get reset_filters => 'Restablecer filtros';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count páginas',
      one: 'Queda 1 página',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilingüe';

  @override
  String get speech_rules_none => 'Aún no hay reglas';

  @override
  String get not_on_this_device => 'No está en este dispositivo';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'La carpeta «$folder» no está configurada aquí. Añade la carpeta en la que está y se abrirá.';
  }

  @override
  String get cannot_open_title => 'No se puede abrir';

  @override
  String get book_cannot_open_title => 'No se puede abrir este libro';

  @override
  String get book_tab_look => 'Aspecto';

  @override
  String get book_tab_words => 'Palabras';

  @override
  String get book_by_day => 'De día';

  @override
  String get book_at_night => 'De noche';

  @override
  String get book_all_books => 'Todos los libros';

  @override
  String get book_this_book => 'Este libro';

  @override
  String get book_own_look => 'Este libro tiene su propio aspecto';

  @override
  String get book_use_all_books => 'Usar el aspecto de todos los libros';

  @override
  String get book_font_add => 'Añadir una fuente';

  @override
  String get book_font_not_one => 'Ese archivo no es una fuente';

  @override
  String get book_font_remove_msg =>
      '¿Quitar esta fuente de la app? El archivo original se conserva.';

  @override
  String get book_is_finished => 'Terminado';

  @override
  String get books_finished => 'Libros terminados';

  @override
  String get book_mark_finished => 'Marcar como terminado';

  @override
  String get book_mark_not_finished => 'Marcar como no terminado';

  @override
  String get book_marked_finished => 'Marcado como terminado';

  @override
  String get book_marked_not_finished => 'Marcado como no terminado';

  @override
  String get book_search_again => 'Buscar de nuevo';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos no están descargados',
      one: '1 capítulo no está descargado',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos no se cargaron',
      one: '1 capítulo no se cargó',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'También los libros';

  @override
  String get books_wifi_only => 'Libros solo con Wi-Fi';

  @override
  String get books_too_summary =>
      'Los archivos de tus libros locales (EPUB y texto)';

  @override
  String books_in_storage(int count, String size) {
    return '$count archivos · $size; los otros dispositivos descargan uno al abrirlo';
  }

  @override
  String get books_title => 'Libros en tu almacenamiento';

  @override
  String get books_none => 'No hay libros en tu almacenamiento';

  @override
  String books_fetch_all(int count) {
    return 'Descargar todo ($count)';
  }

  @override
  String get books_fetch => 'Descargar';

  @override
  String books_fetching(int done, int total) {
    return 'Descargando $done de $total';
  }

  @override
  String get books_remove => 'Quitar del almacenamiento';

  @override
  String get books_remove_message =>
      'Se quita de tu almacenamiento. Los archivos de tus dispositivos se quedan.';

  @override
  String get books_keep_title => 'También en tu almacenamiento';

  @override
  String books_keep_message(String name) {
    return '«$name» sigue en tu almacenamiento. ¿Quitarlo también de allí?';
  }

  @override
  String get books_keep => 'Dejarlo allí';

  @override
  String get books_not_in_library => 'No está en tu biblioteca';

  @override
  String get book_in_storage_badge => 'En tu almacenamiento';

  @override
  String get book_in_storage =>
      'No está en este dispositivo. Al abrirlo se descarga de tu almacenamiento.';

  @override
  String get drive_summary => 'Iniciar sesión con Google';

  @override
  String get drive_sign_in_again => 'Iniciar sesión de nuevo';

  @override
  String get drive_signed_out =>
      'Google ya no acepta este inicio de sesión. Inicia sesión de nuevo.';

  @override
  String get drive_busy =>
      'Google pide ir más despacio. Inténtalo dentro de un rato.';

  @override
  String get drive_not_signed_in => 'El inicio de sesión no terminó';

  @override
  String get drive_waiting =>
      'Termina de iniciar sesión en el navegador y vuelve.';

  @override
  String get drive_done_page => 'Sesión iniciada. Puedes cerrar esta página.';

  @override
  String place_on_device(String place, String device) {
    return '$place en tu $device';
  }

  @override
  String place_on_other(String place) {
    return '$place en tu otro dispositivo';
  }

  @override
  String get place_go => 'Ir allí';

  @override
  String place_back(String place) {
    return 'Volver a $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count archivos · $size';
  }

  @override
  String get book_dictionary_ja => 'Diccionario de japonés';

  @override
  String get dictionary_other_languages => 'Otros';

  @override
  String dictionary_own_about(String size) {
    return 'Tuyo · sin conexión · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Tuyo · frecuencia de las palabras · $size';
  }

  @override
  String get dictionary_add => 'Añadir un diccionario';

  @override
  String get dictionary_add_about => 'Un archivo de Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Añadiendo… $percent %';
  }

  @override
  String dictionary_added(String name) {
    return '$name añadido';
  }

  @override
  String dictionary_removed(String name) {
    return '$name eliminado';
  }

  @override
  String get dictionary_not_zip => 'Eso no es un archivo .zip.';

  @override
  String get dictionary_no_index =>
      'No es un diccionario de Yomitan: falta index.json.';

  @override
  String get dictionary_format => 'Este formato de Yomitan no es compatible.';

  @override
  String get dictionary_empty =>
      'Este diccionario no tiene palabras ni frecuencias.';

  @override
  String get dictionary_broken => 'El archivo está dañado.';

  @override
  String get dictionary_not_added => 'No se pudo añadir el diccionario.';

  @override
  String get dictionary_anki_deck => 'Mazo de Anki';

  @override
  String get dictionary_ranks => 'Lo común que es una palabra';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Busca una palabra';

  @override
  String get dictionary_recent => 'Buscado hace poco';

  @override
  String get dictionary_recent_none => 'Aquí aparecen las palabras que busques';

  @override
  String get dictionary_cleared => 'Lista borrada';

  @override
  String get download_limits => 'Límites';

  @override
  String get download_room => 'Espacio para descargas';

  @override
  String get download_room_desc =>
      'La descarga anticipada y automática se detiene aquí';

  @override
  String get download_hours_only => 'Solo a ciertas horas';

  @override
  String get download_hours_only_desc =>
      'Lo que se pone en cola solo espera a esas horas; lo que inicias tú empieza al momento';

  @override
  String get download_hours_from => 'Desde';

  @override
  String get download_hours_to => 'Hasta';

  @override
  String get waiting_for_room => 'Esperando espacio';

  @override
  String waiting_until(String time) {
    return 'Esperando hasta las $time';
  }

  @override
  String get download_room_full => 'Las descargas están en su límite';

  @override
  String download_room_full_ask(String size) {
    return 'Ocupan $size o más. ¿Descargar de todos modos?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperan',
      one: '1 espera',
    );
    return 'Las descargas llegaron a $size. $_temp0 espacio.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperan',
      one: '1 espera',
    );
    return 'Lo que se pone en cola solo empieza de $from a $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Subir el límite';

  @override
  String get download_now => 'Descargar ahora';

  @override
  String get tracker_volumes => 'Volúmenes';

  @override
  String get bangumi_token => 'Token de acceso';

  @override
  String get bangumi_token_how =>
      'Crea un token de acceso en la página de Bangumi, cópialo y pégalo aquí. Caduca en un año como máximo.';

  @override
  String get bangumi_token_open => 'Abrir la página de tokens de Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi no aceptó este token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tu token de Bangumi caduca en $days días',
      one: 'Tu token de Bangumi caduca en 1 día',
      zero: 'Tu token de Bangumi caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Nuevo token';

  @override
  String tracker_dropped_at(int number) {
    return 'Abandonado en el $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episodio $number contado';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Capítulo $number contado';
  }

  @override
  String get tracker_nothing_to_count => 'Ya está contado hasta el final';

  @override
  String get danmaku_find => 'Buscar danmaku';

  @override
  String get danmaku_other_sites => 'Otros sitios';

  @override
  String danmaku_comments_count(String count) {
    return '$count comentarios';
  }

  @override
  String get danmaku_from_source => 'De la fuente';

  @override
  String get danmaku_from_other_sites => 'Danmaku de otros sitios';

  @override
  String get danmaku_searching => 'Buscando';

  @override
  String get danmaku_not_there => 'No está';

  @override
  String get danmaku_choose => 'Elegir';

  @override
  String get danmaku_use_it => 'Usarlo';

  @override
  String danmaku_no_answer(String site) {
    return '$site no respondió';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Dura $theirs, este video $ours';
  }

  @override
  String get danmaku_unsure_season => 'Sin certeza: puede ser otra temporada';

  @override
  String danmaku_unsure_name(String name) {
    return 'Sin certeza: encontrado como $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show está, pero no este episodio';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Este video dura $length';
  }

  @override
  String get danmaku_choose_show => 'elige la serie';

  @override
  String get danmaku_choose_episode => 'elige el episodio';

  @override
  String get danmaku_choice_stays =>
      'Tu elección se mantiene para esta serie; los siguientes episodios la siguen solos.';

  @override
  String get danmaku_search_again => 'Volver a buscar solo';

  @override
  String next_in(int seconds) {
    return 'Siguiente en $seconds s';
  }
}
