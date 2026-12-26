// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get library => 'Libreria';

  @override
  String get updates => 'Aggiornamenti';

  @override
  String get history => 'Cronologia';

  @override
  String get browse => 'Sfoglia';

  @override
  String get more => 'Altro';

  @override
  String get show_more => 'Mostra di più';

  @override
  String get show_less => 'Mostra meno';

  @override
  String get open_random_entry => 'Apri un titolo a caso';

  @override
  String get import => 'Importa';

  @override
  String get open_video_files => 'Apri file video';

  @override
  String get filter => 'Filtro';

  @override
  String get ignore_filters => 'Ignora filtri';

  @override
  String get downloaded => 'Scaricato';

  @override
  String get unread => 'Non letto';

  @override
  String get unwatched => 'Non guardato';

  @override
  String get started => 'Iniziato';

  @override
  String get bookmarked => 'Con segnalibro';

  @override
  String get sort => 'Ordina';

  @override
  String get alphabetically => 'Alfabeticamente';

  @override
  String get last_read => 'Ultima lettura';

  @override
  String get last_watched => 'Ultima visione';

  @override
  String get last_update_check => 'Ultimo controllo aggiornamenti';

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
          'Stai eliminando $count $entryTypePlural: sono tutti quelli di questo titolo nella libreria.',
      one:
          'Stai eliminando l\'unico $entryType di questo titolo presente nella libreria.',
    );
    return '$_temp0\nVerrà rimosso dalla libreria anche il titolo.\n\nNota: i file non verranno eliminati.';
  }

  @override
  String get chapter => 'capitolo';

  @override
  String get episode => 'episodio';

  @override
  String get unread_count => 'Conteggio non letti';

  @override
  String get unwatched_count => 'Conteggio non guardati';

  @override
  String get latest_chapter => 'Ultimo capitolo';

  @override
  String get latest_episode => 'Ultimo episodio';

  @override
  String get date_added => 'Data aggiunta';

  @override
  String get display => 'Visualizza';

  @override
  String get display_mode => 'Modalità visualizzazione';

  @override
  String get compact_grid => 'Griglia compatta';

  @override
  String get compression_level => 'Livello di compressione';

  @override
  String compression_info(Object level) {
    return 'Maggiore è la compressione, minore sarà lo spazio occupato dal backup, ma richiederà più CPU. Predefinito: $level';
  }

  @override
  String get comfortable_grid => 'Griglia confortevole';

  @override
  String get cover_only_grid => 'Griglia solo copertina';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Distintivi';

  @override
  String get downloaded_chapters => 'Capitoli scaricati';

  @override
  String get downloaded_episodes => 'Episodi scaricati';

  @override
  String get language => 'Lingua';

  @override
  String get tabs => 'Schede';

  @override
  String get show_category_tabs => 'Mostra schede categoria';

  @override
  String get show_numbers_of_items => 'Mostra numeri degli elementi';

  @override
  String get other => 'Altro';

  @override
  String get show_continue_reading_buttons =>
      'Mostra pulsanti «Continua a leggere»';

  @override
  String get show_continue_watching_buttons =>
      'Mostra pulsanti continua a guardare';

  @override
  String get empty_library => 'Libreria vuota';

  @override
  String get search => 'Cerca';

  @override
  String get no_recent_updates => 'Nessun aggiornamento recente';

  @override
  String get remove_everything => 'Rimuovi tutto';

  @override
  String get read_again => 'Rileggi';

  @override
  String get watch_again => 'Riguarda';

  @override
  String remove_history_msg(String tab) {
    return 'Rimuovere la cronologia della scheda $tab? Le altre schede conservano la loro.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Rimuovere gli aggiornamenti della scheda $tab? Le altre schede conservano i loro.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Fine';

  @override
  String get cancel => 'Annulla';

  @override
  String get remove => 'Rimuovi';

  @override
  String get last_used => 'Ultimo usato';

  @override
  String get pinned => 'Fissato';

  @override
  String get sources => 'Fonti';

  @override
  String get install => 'Installa';

  @override
  String get update => 'Aggiorna';

  @override
  String update_named(String name) {
    return 'Aggiorna $name';
  }

  @override
  String get latest => 'Più recente';

  @override
  String get extensions => 'Estensioni';

  @override
  String get no_extension_repositories =>
      'Ancora nessun repository di estensioni';

  @override
  String get add_repository => 'Aggiungi repository';

  @override
  String get no_extensions_listed => 'Nessuna estensione da mostrare';

  @override
  String get manage_repositories => 'Repository';

  @override
  String get migrate => 'Cambia fonte';

  @override
  String get mass_migration_title => 'Cambia fonte per tutti';

  @override
  String get mass_migration_leave_title => 'Interrompere il cambio di fonte?';

  @override
  String get mass_migration_leave_msg =>
      'I titoli già cambiati restano così; gli altri restano come sono.';

  @override
  String get mass_migration_preview_items => 'Scegli i titoli';

  @override
  String get mass_migration_destination_source => 'Nuova fonte';

  @override
  String get mass_migration_no_library_items => 'Nessun titolo nella libreria';

  @override
  String get mass_migration_no_destination_sources =>
      'Nessun’altra fonte installata.';

  @override
  String get mass_migration_installed => 'Installato';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli',
      one: '1 titolo',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Scegli la nuova fonte';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Ricerca corrispondenze in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Titolo $current di $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Corrispondenze trovate finora: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Nessuna corrispondenza: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Rivedi corrispondenze per $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Corrispondenze trovate: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Nessuna corrispondenza: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Da cambiare: $count';
  }

  @override
  String get mass_migration_finish_review => 'Termina revisione';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Cambia fonte a $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Passaggio a $source';
  }

  @override
  String get mass_migration_no_items_selected => 'Nessun titolo selezionato.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Cambio del titolo $current di $total';
  }

  @override
  String get mass_migration_complete => 'Fonti cambiate';

  @override
  String get mass_migration_complete_success_message =>
      'Tutti i titoli selezionati hanno la nuova fonte.';

  @override
  String get mass_migration_complete_partial_message =>
      'Fatto, ma alcuni titoli sono ancora da controllare.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Elaborati';

  @override
  String get mass_migration_matched => 'Corrispondenti';

  @override
  String get mass_migration_migrated => 'Cambiati';

  @override
  String get mass_migration_skipped => 'Saltati';

  @override
  String get mass_migration_failed => 'Falliti';

  @override
  String get mass_migration_failed_items => 'Titoli non riusciti';

  @override
  String get mass_migration_exit => 'Fine';

  @override
  String get mass_migration_no_destination_match =>
      'Nessuna corrispondenza nella destinazione';

  @override
  String get mass_migration_no_destination_chapters =>
      'La nuova fonte non ha capitoli, quindi non si può cambiare la fonte di questo titolo.';

  @override
  String get mass_migration_no_destination_episodes =>
      'La nuova fonte non ha episodi, quindi non si può cambiare la fonte di questo titolo.';

  @override
  String mass_migration_query(Object query) {
    return 'Query: $query';
  }

  @override
  String get mass_migration_skip => 'Salta';

  @override
  String get mass_migration_loading => 'Caricamento...';

  @override
  String get loading => 'Caricamento';

  @override
  String get mass_migration_choose_another_result =>
      'Scegli un altro risultato';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'E altri $count...';
  }

  @override
  String get mass_migration_unknown_title => 'Titolo sconosciuto';

  @override
  String get mass_migration_unknown_match => 'Corrispondenza sconosciuta';

  @override
  String get mass_migration_unknown_source => 'Fonte sconosciuta';

  @override
  String get migrate_confirm => 'Cambiare fonte?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, il più recente: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Ne hai $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Ne hai $count; ultimo letto: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambiando fonte si eliminano i download dei vecchi titoli.',
      one: 'Cambiando fonte si eliminano i download del vecchio titolo.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Segnalibri, evidenziazioni e note di $chapters non presenti lì andranno persi.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episodi $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Capitoli $first–$last';
  }

  @override
  String get clean_database => 'Pulire il database';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x voci rimosse',
      one: '1 voce rimossa',
    );
    return 'Database pulito! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Rimuove i titoli che non sono nella libreria, con la loro cronologia. I file locali restano.';

  @override
  String get incognito_mode => 'Modalità Incognito';

  @override
  String get incognito_mode_description => 'Sospende la cronologia di lettura';

  @override
  String mode_turned_off(String mode) {
    return 'Disattivato: $mode';
  }

  @override
  String get downloaded_only => 'Solo scaricati';

  @override
  String get downloaded_only_description =>
      'Mostra solo i titoli scaricati nella libreria';

  @override
  String get download_queue => 'Coda di download';

  @override
  String get categories => 'Categorie';

  @override
  String get statistics => 'Statistiche';

  @override
  String get stats_days => 'Giorni';

  @override
  String get stats_week => 'Settimana';

  @override
  String get stats_month => 'Mese';

  @override
  String get stats_year => 'Anno';

  @override
  String get stats_this_week => 'Questa settimana';

  @override
  String get stats_week_figure => 'questa settimana';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Questo mese';

  @override
  String get stats_this_year => 'Quest’anno';

  @override
  String get stats_in_a_row => 'di fila';

  @override
  String get stats_words_saved => 'parole salvate';

  @override
  String get stats_minutes_a_day => 'Minuti al giorno';

  @override
  String get stats_hours_a_month => 'Ore al mese';

  @override
  String stats_counted_since(String date) {
    return 'Conteggio dal $date. Di prima non si sa nulla.';
  }

  @override
  String get stats_nothing => 'Nulla di letto o guardato';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString caratteri',
      one: '$countString carattere',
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
      other: '$countString parole',
      one: '$countString parola',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiolibro';

  @override
  String get settings => 'Impostazioni';

  @override
  String get about => 'Informazioni';

  @override
  String get open_source_licenses => 'Licenze open source';

  @override
  String get open_source_licenses_subtitle =>
      'I pacchetti con cui è realizzato Tabiyomi e le relative licenze';

  @override
  String get open_source_licenses_empty =>
      'Nessuna informazione sulle licenze disponibile.';

  @override
  String get help => 'Aiuto';

  @override
  String get no_downloads => 'Nessun download';

  @override
  String get edit_categories => 'Modifica categorie';

  @override
  String get add => 'Aggiungi';

  @override
  String get add_category => 'Aggiungi categoria';

  @override
  String get update_these_titles => 'Aggiorna questi titoli';

  @override
  String get show_in_the_library => 'Mostra nella libreria';

  @override
  String get all_categories => 'Tutte le categorie';

  @override
  String get all_categories_hint => 'Ordina, aggiungi, elimina';

  @override
  String category_hidden(String name) {
    return '“$name” nascosta';
  }

  @override
  String get name => 'Nome';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      'Una categoria con questo nome esiste già!';

  @override
  String get delete_category => 'Elimina categoria';

  @override
  String delete_category_msg(Object name) {
    return 'Vuoi eliminare la categoria $name?';
  }

  @override
  String get rename_category => 'Rinomina categoria';

  @override
  String get general => 'Generale';

  @override
  String get app_language => 'Lingua app';

  @override
  String get default_subtitle_language => 'Lingua predefinita dei sottotitoli';

  @override
  String get appearance => 'Aspetto';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modalità scura';

  @override
  String get follow_system_theme => 'Come il dispositivo';

  @override
  String get on => 'Attivo';

  @override
  String get off => 'Disattivo';

  @override
  String get pure_black_dark_mode => 'Nero puro';

  @override
  String get tint_surfaces_with_palette => 'Colora gli sfondi';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colora anche sfondi, schede e barre, non solo i pulsanti';

  @override
  String get timestamp => 'Date';

  @override
  String get relative_timestamp => 'Date relative';

  @override
  String get relative_timestamp_short => 'Breve (Oggi, Ieri)';

  @override
  String get relative_timestamp_long => 'Lungo (3 giorni fa)';

  @override
  String get date_format => 'Formato data';

  @override
  String get reader => 'Lettore';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get reader_subtitle => 'Schermo, pagine, controlli, capitoli';

  @override
  String get reading_mode_vertical => 'Verticale';

  @override
  String get reading_mode_left_to_right => 'Da sinistra a destra';

  @override
  String get reading_mode_right_to_left => 'Da destra a sinistra';

  @override
  String get reading_mode_vertical_continuous => 'Verticale continuo';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed => 'Velocità animazione doppio tocco';

  @override
  String get double_tap => 'Doppio tocco';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Vignetta per vignetta';

  @override
  String get sharpen_pages => 'Rendi nitide le pagine sfocate';

  @override
  String get normal => 'Normale';

  @override
  String get fast => 'Veloce';

  @override
  String get no_animation => 'Nessuna animazione';

  @override
  String get animate_page_transitions => 'Anima transizioni pagina';

  @override
  String get crop_borders => 'Taglia bordi';

  @override
  String get downloads => 'Download';

  @override
  String get download_location => 'Posizione download';

  @override
  String get custom_location => 'Posizione personalizzata';

  @override
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'Su iPad',
      'other': 'Su iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Solo con Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Salva come archivio CBZ';

  @override
  String get delete_download_after_reading =>
      'Elimina download dopo lettura o visione';

  @override
  String get delete_after_reading_slot => 'Quale capitolo o episodio eliminare';

  @override
  String get delete_after_reading_last => 'Quello appena letto o visto';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capitoli o episodi prima',
      one: '1 capitolo o episodio prima',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Conservando alcuni capitoli o episodi finiti puoi tornarci offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Elimina anche quelli con segnalibro';

  @override
  String get auto_download => 'Download automatico';

  @override
  String get download_new_chapters => 'Scarica nuovi capitoli';

  @override
  String get download_new_chapters_subtitle =>
      'Dopo un aggiornamento della libreria, accoda i nuovi capitoli non letti delle serie già in libreria';

  @override
  String get download_new_chapters_included => 'Solo queste categorie';

  @override
  String get download_new_chapters_excluded => 'Tranne queste categorie';

  @override
  String get download_new_chapters_all_categories => 'Tutte le categorie';

  @override
  String get download_ahead => 'Scarica in anticipo durante la lettura';

  @override
  String get download_ahead_subtitle =>
      'Mentre leggi un capitolo scaricato di una serie in libreria, scarica i successivi non letti.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Prossimi $n capitoli',
      one: 'Capitolo successivo',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching =>
      'Scarica in anticipo durante la visione';

  @override
  String get download_ahead_watching_subtitle =>
      'Mentre guardi un episodio scaricato di una serie in libreria, scarica i successivi non visti.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Prossimi $n episodi',
      one: 'Episodio successivo',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Download simultanei';

  @override
  String get only_include_pinned_sources => 'Includi solo fonti fissate';

  @override
  String get nsfw_sources => 'Fonti NSFW (18+)';

  @override
  String get nsfw_sources_show => 'Mostra nelle liste di fonti ed estensioni';

  @override
  String get nsfw_sources_info =>
      'Ciò non impedisce che estensioni non ufficiali o potenzialmente contrassegnate in modo errato mostrino contenuti NSFW (18+) all\'interno dell\'app';

  @override
  String get version => 'Versione';

  @override
  String get check_for_update => 'Controlla aggiornamenti';

  @override
  String get release_notes => 'Note di versione';

  @override
  String get logs_on => 'Abilita registrazione';

  @override
  String get share_app_logs => 'Condividi i log dell\'app';

  @override
  String get no_app_logs => 'Nessun file logs.txt disponibile!';

  @override
  String get failed => 'Fallito!';

  @override
  String n_days_ago(Object days) {
    return '$days giorni fa';
  }

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get a_week_ago => 'Una settimana fa';

  @override
  String get next_week => 'Prossima settimana';

  @override
  String get add_to_library => 'Aggiungi alla libreria';

  @override
  String get completed => 'Completato';

  @override
  String get ongoing => 'In corso';

  @override
  String get on_hiatus => 'In pausa';

  @override
  String get canceled => 'Annullato';

  @override
  String get publishing_finished => 'Pubblicazione completata';

  @override
  String get unknown => 'Sconosciuto';

  @override
  String get error => 'Errore';

  @override
  String error_with_message(Object error) {
    return 'Errore: $error';
  }

  @override
  String get no_pages_available => 'Errore: nessuna pagina disponibile';

  @override
  String get set_categories => 'Imposta categorie';

  @override
  String get edit => 'Modifica';

  @override
  String get in_library => 'Nella libreria';

  @override
  String get filter_scanlator_groups => 'Filtra gruppi scanlator';

  @override
  String get reset => 'Reset';

  @override
  String get source_title => 'Titolo della fonte';

  @override
  String get create_extension => 'Crea estensione';

  @override
  String get developer_mode => 'Modalità sviluppatore';

  @override
  String get developer_mode_subtitle =>
      'Mostra gli strumenti di sviluppo per estensioni (crea estensione, modifica codice)';

  @override
  String get choose_extension_language => 'Scegli lingua dell\'estensione';

  @override
  String get lang => 'Lingua';

  @override
  String get base_url => 'URL di base';

  @override
  String get api_url_optional => 'URL dell\'API (facoltativo)';

  @override
  String get icon_url => 'URL dell\'icona';

  @override
  String get source_icon_url => 'URL dell\'icona della fonte';

  @override
  String get notes => 'Note';

  @override
  String get extension_name_example => 'es: mioAnime';

  @override
  String get language_code_example => 'es: it';

  @override
  String get base_url_example => 'es: https://esempio.it';

  @override
  String get api_url_example => 'es: https://api.esempio.it';

  @override
  String get extension_notes_example =>
      'es: questa estensione richiede l\'accesso';

  @override
  String get type => 'Tipo';

  @override
  String get target => 'Destinazione';

  @override
  String get source_type_single => 'Singola';

  @override
  String get source_type_multi => 'Multipla';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilato LNReader';

  @override
  String get source_created_successfully => 'Fonte creata';

  @override
  String get source_updated_successfully => 'Fonte aggiornata';

  @override
  String get source_already_exists => 'La fonte esiste già';

  @override
  String get error_when_creating_source =>
      'Errore durante la creazione della fonte';

  @override
  String get error_when_updating_source =>
      'Errore durante l\'aggiornamento della fonte';

  @override
  String get cookies_deleted => 'Cookie eliminati!';

  @override
  String get delete_all_cookies => 'Elimina tutti i cookie';

  @override
  String get chapter_number => 'Numero del capitolo';

  @override
  String get episode_number => 'Numero dell\'episodio';

  @override
  String get share => 'Condividi';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capitoli',
      one: '1 capitolo',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count capitoli',
      one: 'Manca 1 capitolo',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Nessuna descrizione';

  @override
  String get resume => 'Riprendi';

  @override
  String get read => 'Leggi';

  @override
  String get watch => 'Guarda';

  @override
  String get popular => 'Popolare';

  @override
  String get open_in_browser => 'Apri nel browser';

  @override
  String get clear_cookie => 'Cancella cookie';

  @override
  String get show_page_number => 'Mostra numero di pagina';

  @override
  String get from_library => 'Dalla libreria';

  @override
  String get downloaded_chapter => 'Capitolo scaricato';

  @override
  String get all_pages => 'Tutte le pagine';

  @override
  String page(Object page) {
    return 'Pagina $page';
  }

  @override
  String get global_search => 'Cerca in tutte le fonti';

  @override
  String get color_blend_level => 'Intensità della tinta';

  @override
  String get accent_from_covers => 'Colori dalle copertine';

  @override
  String get accent_from_covers_subtitle =>
      'Pulsanti e link di un titolo prendono il colore della sua copertina';

  @override
  String get own_color => 'Colore personale';

  @override
  String get own_color_hue => 'Tonalità';

  @override
  String get own_color_lightness => 'Luminosità';

  @override
  String get own_color_hex => 'Codice esadecimale';

  @override
  String get own_color_hex_help => 'Sei caratteri, 0-9 e A-F.';

  @override
  String get own_color_use => 'Usa colore';

  @override
  String get app_icon => 'Icona';

  @override
  String get app_icon_failed => 'Impossibile cambiare l\'icona';

  @override
  String get color_persimmon => 'Cachi';

  @override
  String get color_pine => 'Pino';

  @override
  String current(Object char) {
    return 'Corrente $char';
  }

  @override
  String finished(Object char) {
    return 'Finito $char';
  }

  @override
  String next(Object char) {
    return 'Prossimo $char';
  }

  @override
  String previous(Object char) {
    return 'Precedente $char';
  }

  @override
  String get no_result => 'Nessun risultato';

  @override
  String settings_search_none(String query) {
    return 'Nessuna impostazione trovata per “$query”';
  }

  @override
  String get send => 'Invia';

  @override
  String get delete => 'Elimina';

  @override
  String get start_downloading => 'Inizia a scaricare ora';

  @override
  String get retry => 'Riprova';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'Impossibile scaricare $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Scaricati: $done; non riusciti: $failed';
  }

  @override
  String get waiting_for_wifi => 'In attesa del Wi-Fi';

  @override
  String get waiting_for_network => 'In attesa della rete';

  @override
  String get downloads_wait_for_network =>
      'Nessuna connessione. I download riprendono quando torna.';

  @override
  String get download_no_video =>
      'La fonte non ha restituito video scaricabili';

  @override
  String get download_source_timeout => 'La fonte non ha risposto in tempo';

  @override
  String get cancel_all_downloads => 'Annulla tutti i download';

  @override
  String get cancel_all_downloads_msg =>
      'Annullare tutti i download in coda? Quanto salvato finora viene eliminato.';

  @override
  String get clear_failed_downloads => 'Rimuovi non riusciti';

  @override
  String get clear_failed_downloads_msg =>
      'Rimuovere dalla coda i download non riusciti?';

  @override
  String update_check_failed(String reason) {
    return 'Impossibile cercare aggiornamenti: $reason';
  }

  @override
  String get retry_failed => 'Riprova non riusciti';

  @override
  String get backup_created => 'Backup creato';

  @override
  String backup_failed(String reason) {
    return 'Backup non riuscito: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Questo file non è un backup che l\'app può ripristinare.';

  @override
  String restore_failed(String reason) {
    return 'Impossibile ripristinare: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Backup ripristinato, ma non ancora sincronizzato: $reason\nLa prossima sincronizzazione lo invia.';
  }

  @override
  String get add_chapters => 'Aggiungi capitoli';

  @override
  String get delete_chapters => 'Eliminare dalla libreria?';

  @override
  String get local_chapters_files_stay =>
      'I file non vengono eliminati, quindi una nuova scansione può farli ricomparire.';

  @override
  String get default0 => 'Predefinito';

  @override
  String get total_chapters => 'Totale capitoli';

  @override
  String get total_episodes => 'Episodi totali';

  @override
  String get import_files => 'File';

  @override
  String get split_epub_chapters => 'Dividi in capitoli';

  @override
  String get split_epub_chapters_description =>
      'Importa ogni capitolo EPUB come voce separata';

  @override
  String get dont_split_epub_chapters => 'Non dividere';

  @override
  String get nothing_read_recently => 'Niente letto di recente';

  @override
  String get nothing_watched_recently => 'Niente guardato di recente';

  @override
  String get status => 'Stato';

  @override
  String get not_started => 'Non iniziato';

  @override
  String get score => 'Punteggio';

  @override
  String get start_date => 'Data di inizio';

  @override
  String get finish_date => 'Data di fine';

  @override
  String get reading => 'In lettura';

  @override
  String get on_hold => 'In attesa';

  @override
  String get dropped => 'Abbandonato';

  @override
  String get plan_to_read => 'Da leggere';

  @override
  String get re_reading => 'Rilettura';

  @override
  String get chapters => 'Capitoli';

  @override
  String get add_tracker => 'Aggiungi tracciamento';

  @override
  String get one_tracker => '1 tracker';

  @override
  String n_tracker(Object n) {
    return '$n tracker';
  }

  @override
  String get tracking => 'Tracciamento';

  @override
  String get syncing => 'Sincronizzazione';

  @override
  String get sync_starting => 'Avvio della sincronizzazione...';

  @override
  String get sync_finished => 'Sincronizzazione terminata';

  @override
  String get sync_pair_anew => 'Associa di nuovo';

  @override
  String get sync_unpaired => 'Non più associato';

  @override
  String get sync_away_help =>
      'Tieni entrambi sulla stessa rete o su Tailscale.';

  @override
  String get sync_away => 'Host non raggiungibile';

  @override
  String get sync_with_this_device => 'Con l’host di questo dispositivo';

  @override
  String sync_with_host(String server) {
    return 'Con l’host su $server';
  }

  @override
  String get sync_never => 'Non ancora sincronizzato';

  @override
  String sync_last(String when) {
    return 'Ultima sincronizzazione: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Sincronizzato alle $time';
  }

  @override
  String get sync_failed => 'Sincronizzazione fallita';

  @override
  String get sync_restore_in_progress =>
      'Sincronizzazione saltata — ripristino in corso';

  @override
  String sync_progress_percent(Object percent) {
    return 'Sincronizzazione in corso… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Sincronizzazione in corso…';

  @override
  String get sync_button_sync => 'Sincronizza ora';

  @override
  String get sync_button_upload => 'Solo carica';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'L’host prende la libreria di questo $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'I dati di questo dispositivo sovrascriveranno quelli dell’host per tutto ciò che ha anche lui. Nulla viene eliminato sull’host.';

  @override
  String get sync_button_download => 'Solo scarica';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'Questo $_temp0 riceve tutto dall’host';
  }

  @override
  String get sync_button_download_info =>
      'Scarica tutto dall’host. Nulla viene eliminato su questo dispositivo.';

  @override
  String get sync_status_unauthorized => 'Associa di nuovo con l’host.';

  @override
  String get sync_on => 'Sincronizza da sé';

  @override
  String get sync_auto => 'Anche con l\'app aperta';

  @override
  String get sync_once => 'Una volta, in una sola direzione';

  @override
  String get sync_devices => 'Dispositivi';

  @override
  String get sync_when_info => 'All’apertura, all’uscita e al ritorno nell’app';

  @override
  String get sync_auto_off => 'Disattivato';

  @override
  String get sync_auto_5_minutes => 'Ogni 5 minuti';

  @override
  String get sync_auto_10_minutes => 'Ogni 10 minuti';

  @override
  String get sync_auto_30_minutes => 'Ogni 30 minuti';

  @override
  String get sync_auto_1_hour => 'Ogni ora';

  @override
  String get sync_auto_3_hours => 'Ogni 3 ore';

  @override
  String get sync_auto_6_hours => 'Ogni 6 ore';

  @override
  String get sync_auto_12_hours => 'Ogni 12 ore';

  @override
  String get description => 'Descrizione';

  @override
  String get reorder_navigation => 'Personalizza navigazione';

  @override
  String get reorder_navigation_description =>
      'Riorganizza e regola ogni navigazione in base alle tue esigenze';

  @override
  String get nav_always_shown => 'Sempre visibile';

  @override
  String get nav_not_shown => 'Non nella barra';

  @override
  String nav_shown_as(String name) {
    return 'Nella barra come $name';
  }

  @override
  String get nav_order_help =>
      'Trascina per cambiare l’ordine. Libreria e Attività prendono il nome di una parte quando è l’unica attiva.';

  @override
  String get tab_bar => 'Barra delle schede';

  @override
  String get tab_bar_glass => 'Vetro';

  @override
  String get tab_bar_plain => 'Semplice';

  @override
  String get tab_bar_small => 'Piccola';

  @override
  String get show_updates_badge => 'Mostra un badge per i nuovi capitoli';

  @override
  String get show_updates_badge_description =>
      'Conta i capitoli trovati dall\'ultima apertura di Aggiornamenti';

  @override
  String get full_screen_player => 'Usa schermo intero';

  @override
  String episode_progress(Object n) {
    return 'a $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episodi',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count episodi',
      one: 'Manca 1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Fonti Manga';

  @override
  String get anime_sources => 'Fonti Anime';

  @override
  String get novel_sources => 'Fonti romanzi';

  @override
  String get anime_extensions => 'Estensioni Anime';

  @override
  String get manga_extensions => 'Estensioni Manga';

  @override
  String get novel_extensions => 'Estensioni romanzi';

  @override
  String get extension_settings => 'Impostazioni estensione';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Romanzo';

  @override
  String get library_no_category_exist => 'Non hai ancora nessuna categoria';

  @override
  String get watching => 'In visione';

  @override
  String get plan_to_watch => 'Da guardare';

  @override
  String get re_watching => 'Rivisualizzazione';

  @override
  String get episodes => 'Episodi';

  @override
  String get download => 'Scarica';

  @override
  String get upload => 'Carica';

  @override
  String get new_update_available => 'Nuovo aggiornamento disponibile';

  @override
  String get searching_for_updates => 'Ricerca aggiornamenti in corso...';

  @override
  String get no_new_updates_available =>
      'Nessun nuovo aggiornamento disponibile';

  @override
  String get uninstall => 'Disinstalla';

  @override
  String uninstall_extension(Object ext) {
    return 'Disinstallare estensione $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Tocca due volte per cercare in tutti i $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Mostra suggerimento ricerca con doppio tocco';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Mostra un suggerimento sulla scheda Libreria spiegando che il doppio tocco apre la ricerca globale';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" è già nella tua libreria tramite $source.';
  }

  @override
  String get add_anyway => 'Aggiungi comunque';

  @override
  String get extension_detail => 'Dettagli estensione';

  @override
  String get scale_type => 'Tipo di scala';

  @override
  String get scale_type_fit_screen => 'Adatta allo schermo';

  @override
  String get scale_type_stretch => 'Riempi';

  @override
  String get scale_type_fit_width => 'Adatta alla larghezza';

  @override
  String get scale_type_fit_height => 'Adatta all\'altezza';

  @override
  String get scale_type_original_size => 'Dimensione originale';

  @override
  String get page_preload_amount => 'Pagine precaricate';

  @override
  String get page_preload_amount_subtitle =>
      'Il numero di pagine da precaricare durante la lettura. Valori più alti risultano in un\'esperienza di lettura più fluida, a costo di un maggiore uso di cache e di rete.';

  @override
  String get image_loading_error => 'Questa immagine non può essere caricata';

  @override
  String get page_error_no_connection => 'Nessuna connessione';

  @override
  String get page_error_busy => 'Il server è occupato';

  @override
  String get page_error_not_found => 'Pagina non trovata';

  @override
  String get add_episodes => 'Aggiungi episodi';

  @override
  String get video_quality => 'Qualità';

  @override
  String get video_subtitle => 'Sottotitolo';

  @override
  String get check_for_extension_updates => 'Verifica aggiornamenti estensione';

  @override
  String get auto_extensions_updates =>
      'Aggiornamenti automatici delle estensioni';

  @override
  String get check_for_app_updates =>
      'Controlla gli aggiornamenti dell\'app all\'avvio';

  @override
  String get reading_mode => 'Modalità di lettura';

  @override
  String get custom_filter => 'Filtro personalizzato';

  @override
  String get background_from_page => 'Dalla pagina';

  @override
  String get background_from_page_hint =>
      'Le pagine prendono il colore dei propri bordi; le strisce restano nere';

  @override
  String get background_color => 'Colore di sfondo';

  @override
  String get white => 'Bianco';

  @override
  String get black => 'Nero';

  @override
  String get grey => 'Grigio';

  @override
  String get automaic => 'Automatico';

  @override
  String get load_more => 'Carica altri';

  @override
  String get cancel_all_for_this_series => 'Annulla tutto per questo titolo';

  @override
  String get move_to_top => 'Sposta in cima';

  @override
  String get move_series_to_top => 'Sposta il titolo in cima';

  @override
  String get move_to_bottom => 'Sposta in fondo';

  @override
  String get move_series_to_bottom => 'Sposta il titolo in fondo';

  @override
  String get login => 'Accedi';

  @override
  String login_into(Object tracker) {
    return 'Accedi a $tracker';
  }

  @override
  String get email_adress => 'Indirizzo email';

  @override
  String get wrong_email_or_password => 'Email o password errati';

  @override
  String get password => 'Password';

  @override
  String log_out_from(Object tracker) {
    return 'Esci da $tracker?';
  }

  @override
  String get log_out => 'Esci';

  @override
  String get update_pending => 'Aggiornamento in attesa';

  @override
  String get update_all => 'Aggiorna tutto';

  @override
  String get backup_and_restore => 'Backup e ripristino';

  @override
  String get create_backup => 'Crea backup';

  @override
  String get backup_now_without_keys => 'Tutto tranne chiavi e accessi';

  @override
  String get backup_now_all => 'Tutto, con chiavi e accessi';

  @override
  String get back_up_now => 'Fai il backup ora';

  @override
  String get restore_backup => 'Ripristina backup';

  @override
  String get encrypt_backups => 'Crittografa backup';

  @override
  String get encrypt_backups_info =>
      'Proteggi i backup con password tramite crittografia AES';

  @override
  String get no_secure_storage => 'Nessuna memoria protetta trovata';

  @override
  String get no_keyring_warning =>
      'Questo sistema non dispone di un servizio portachiavi (es. gnome-keyring o kwallet su Linux), quindi la password non può essere salvata in sicurezza.\n\nSalvarla non crittografata nel database locale dell\'app?';

  @override
  String get backup_store_unencrypted => 'Salva senza crittografia';

  @override
  String get enter_backup_password => 'Inserisci la password del backup';

  @override
  String get incorrect_password_try_again => 'Password non corretta, riprova.';

  @override
  String get set_backup_password => 'Crea password per il backup';

  @override
  String get confirm_password => 'Conferma password';

  @override
  String get passwords_do_not_match => 'Le password non coincidono';

  @override
  String get password_required_to_restore =>
      'È necessaria una password per ripristinare questo backup.';

  @override
  String get backup_frequency => 'Frequenza di backup';

  @override
  String get backup_location => 'Posizione del backup';

  @override
  String get backup_and_restore_warning_info =>
      'È consigliabile conservare copie dei backup in altri luoghi';

  @override
  String get every_6_hours => 'Ogni 6 ore';

  @override
  String get every_12_hours => 'Ogni 12 ore';

  @override
  String get daily => 'Giornaliero';

  @override
  String get every_2_days => 'Ogni 2 giorni';

  @override
  String get weekly => 'Settimanale';

  @override
  String get restore_sync_question_title => 'Sincronizzare questo ripristino?';

  @override
  String get restore_sync_question_message_replace =>
      'Questo dispositivo si sincronizza con gli altri tuoi dispositivi. Caricare ora la libreria ripristinata? Il contenuto del backup sostituisce quello che hanno; i titoli che non contiene restano lì. Altrimenti non viene caricato nulla.';

  @override
  String get restore_sync_question_message_merge =>
      'Questo dispositivo si sincronizza con gli altri tuoi dispositivi. Sincronizzare ora le modifiche di questo ripristino? I loro dati più recenti vengono conservati. Altrimenti saliranno alla prossima sincronizzazione.';

  @override
  String get restore_sync_question_skip => 'Non ora';

  @override
  String get restore_sync_question_confirm => 'Sì, sincronizza';

  @override
  String get restore_sync_disabled_question_title =>
      'La sincronizzazione è disattivata';

  @override
  String get restore_sync_disabled_question_message =>
      'La sincronizzazione è spenta. Riattivarla e caricare i dati ripristinati?';

  @override
  String get restore_sync_question_reenable => 'Sì, riattiva e sincronizza';

  @override
  String get restore_sync_question_keep_disabled => 'Mantieni disattivata';

  @override
  String get restore_sync_uploading =>
      'Sincronizzazione dei dati ripristinati…';

  @override
  String get restore_sync_upload_success => 'Dati ripristinati sincronizzati';

  @override
  String get services => 'Servizi';

  @override
  String get tracking_warning_info =>
      'Ciò che leggi o guardi viene inviato a questi siti. Collega un titolo con Monitoraggio nella sua pagina.';

  @override
  String get use_page_tap_zones => 'Tocca i lati per voltare pagina';

  @override
  String get manage_trackers => 'Gestisci tracker';

  @override
  String get restore => 'Ripristina';

  @override
  String get restore_here => 'Ripristina qui';

  @override
  String get save_as => 'Salva con nome';

  @override
  String get backups => 'Backup';

  @override
  String get by_name => 'Per nome';

  @override
  String get chapter_order => 'Ordine dei capitoli';

  @override
  String get sort_in_order => 'In ordine';

  @override
  String get sort_by_date => 'Per data';

  @override
  String get sort_by_group => 'Per gruppo';

  @override
  String get sort_first_to_last => 'Dal primo all\'ultimo';

  @override
  String get sort_last_to_first => 'Dall\'ultimo al primo';

  @override
  String get sort_oldest_first => 'Prima i meno recenti';

  @override
  String get sort_newest_first => 'Prima i più recenti';

  @override
  String get sort_a_to_z => 'Dalla A alla Z';

  @override
  String get sort_z_to_a => 'Dalla Z alla A';

  @override
  String get use_for_all_manga => 'Usa per tutti i manga';

  @override
  String get use_for_all_novels => 'Usa per tutti i romanzi';

  @override
  String get use_for_all_anime => 'Usa per tutti gli anime';

  @override
  String get default_order_changed => 'Ordine predefinito cambiato';

  @override
  String get installed => 'Installato';

  @override
  String get auto_scroll => 'Scorrimento automatico';

  @override
  String get auto_scroll_continuous_only =>
      'Solo leggendo in modalità continua';

  @override
  String get video_audio => 'Audio';

  @override
  String get player => 'Player';

  @override
  String get markEpisodeAsSeenSetting =>
      'In quale momento contrassegnare l\'episodio come visto';

  @override
  String get mark_duplicate_chapters_read =>
      'Contrassegna i numeri di capitoli duplicati come letti';

  @override
  String get skip_read_chapters => 'Salta capitoli letti';

  @override
  String get skip_read_chapters_subtitle =>
      'Il capitolo successivo e quello precedente saltano quelli già letti.';

  @override
  String get skip_filtered_chapters => 'Salta capitoli filtrati';

  @override
  String get skip_duplicate_chapters => 'Salta capitoli duplicati';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Leggi una copia per ogni numero di capitolo, preferibilmente dallo stesso scanlator.';

  @override
  String get default_playback_speed_length => 'Velocità predefinita';

  @override
  String get updateProgressAfterReading =>
      'Aggiorna il progresso dopo aver letto';

  @override
  String get no_sources_installed => 'Nessuna fonte installata!';

  @override
  String get show_extensions => 'Mostra estensioni';

  @override
  String get skip_back_forward_by => 'Salto indietro e avanti';

  @override
  String get skip_back_forward_by_info =>
      'Nel player, sul blocco schermo e nella lettura ad alta voce';

  @override
  String get enable_auto_skip => 'Salta automaticamente';

  @override
  String get aniskip_button_timeout => 'Il pulsante Salta resta per';

  @override
  String get skip_opening => 'Salta apertura';

  @override
  String get skip_ending => 'Salta finale';

  @override
  String get skip_recap => 'Salta riassunto';

  @override
  String get openings_endings => 'Opening ed ending';

  @override
  String get enable_auto_skip_info =>
      'Se disattivato, compare un pulsante Salta';

  @override
  String get aniskip_about => 'Tempi segnati dagli spettatori, per molti anime';

  @override
  String get aniskip_searching => 'Ricerca di questo episodio…';

  @override
  String get aniskip_no_times => 'Nessun tempo per questo episodio';

  @override
  String get aniskip_no_show => 'Serie non trovata';

  @override
  String get aniskip_failed => 'AniSkip non raggiungibile';

  @override
  String get aniskip_show => 'Serie';

  @override
  String get own_skip_times => 'Tempi propri della serie';

  @override
  String get own_skip_times_info => 'Usati dove AniSkip non ne ha.';

  @override
  String get skip_button_jumps => 'Il pulsante Salta avanza di';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Riassunto';

  @override
  String get skip_starts_at => 'Inizia a';

  @override
  String get skip_ending_too_long =>
      'Non saltato: l\'ending deve durare meno di metà episodio';

  @override
  String get skip_ending_too_long_file =>
      'Non saltato: l\'ending deve durare meno di metà file';

  @override
  String get opening_skipped => 'Opening saltato';

  @override
  String get ending_skipped => 'Ending saltato';

  @override
  String get recap_skipped => 'Riassunto saltato';

  @override
  String get fullscreen => 'Schermo intero';

  @override
  String get fullscreen_wayland_info =>
      'Su Wayland, non applicato all\'apertura: passare la finestra a schermo intero può bloccare l\'app (un bug di Flutter)';

  @override
  String get update_library => 'Aggiorna libreria';

  @override
  String get update_category => 'Aggiorna categoria';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · non riusciti: $failed',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running =>
      'È già in corso un aggiornamento della libreria';

  @override
  String get next_chapter => 'Capitolo successivo';

  @override
  String get next_5_chapters => 'Prossimi 5 capitoli';

  @override
  String get next_10_chapters => 'Prossimi 10 capitoli';

  @override
  String get next_25_chapters => 'Prossimi 25 capitoli';

  @override
  String get all_chapters => 'Tutti i capitoli';

  @override
  String get next_episode => 'Prossimo episodio';

  @override
  String get next_5_episodes => 'Prossimi 5 episodi';

  @override
  String get next_10_episodes => 'Prossimi 10 episodi';

  @override
  String get next_25_episodes => 'Prossimi 25 episodi';

  @override
  String get all_episodes => 'Tutti gli episodi';

  @override
  String get cover_saved => 'Copertina salvata';

  @override
  String get cover_save_failed => 'Impossibile salvare la copertina';

  @override
  String get cover_share_failed => 'Impossibile condividere la copertina';

  @override
  String get set_as_cover => 'Imposta come copertina';

  @override
  String get use_this_as_cover_art => 'Usare questo come copertina?';

  @override
  String get save => 'Salva';

  @override
  String get picture_saved => 'Immagine salvata';

  @override
  String get picture_saved_to_photos => 'Immagine salvata in Foto';

  @override
  String get cover_updated => 'Copertina aggiornata';

  @override
  String get cover_removed => 'Copertina rimossa';

  @override
  String cover_too_large(String size) {
    return 'L\'immagine di copertina supera i 5 MB ($size MB), quindi è stata saltata.';
  }

  @override
  String get all => 'Tutti';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” nascosta · tieni premuto OK su “Tutti” per mostrarla';
  }

  @override
  String get tv_no_hidden_categories => 'Nessuna categoria nascosta';

  @override
  String get include_subtitles => 'Includi sottotitoli';

  @override
  String get blend_mode_default => 'Predefinito';

  @override
  String get blend_mode_multiply => 'Moltiplicare';

  @override
  String get blend_mode_screen => 'Schermo';

  @override
  String get blend_mode_overlay => 'Sovrapposizione';

  @override
  String get blend_mode_colorDodge => 'Schiarire colore';

  @override
  String get blend_mode_lighten => 'Schiarire';

  @override
  String get blend_mode_colorBurn => 'Bruciare colore';

  @override
  String get blend_mode_darken => 'Scurire';

  @override
  String get blend_mode_difference => 'Differenza';

  @override
  String get blend_mode_saturation => 'Saturazione';

  @override
  String get blend_mode_softLight => 'Luce soffusa';

  @override
  String get blend_mode_plus => 'Più';

  @override
  String get blend_mode_exclusion => 'Esclusione';

  @override
  String get custom_color_filter => 'Filtro colore personalizzato';

  @override
  String get color_filter_blend_mode =>
      'Modalità di miscelazione del filtro colore';

  @override
  String get enable_all => 'Abilita tutto';

  @override
  String get disable_all => 'Disabilita tutto';

  @override
  String get font => 'Font';

  @override
  String font_download_failed(String name) {
    return 'Impossibile scaricare il font $name';
  }

  @override
  String get color => 'Colore';

  @override
  String get font_size => 'Dimensione font';

  @override
  String get text => 'Testo';

  @override
  String get border => 'Bordo';

  @override
  String get background => 'Sfondo';

  @override
  String get no_subtite_warning_message =>
      'Non ha effetto perché non ci sono tracce sottotitoli in questo video';

  @override
  String get grid_size => 'Dimensione griglia';

  @override
  String n_per_row(Object n) {
    return '$n per riga';
  }

  @override
  String get horizontal_continious => 'Orizzontale continuo';

  @override
  String get edit_code => 'Modifica codice';

  @override
  String get subtitles_on_by_default => 'Attiva i sottotitoli';

  @override
  String get subtitles_on_by_default_info =>
      'Se disattivato, gli episodi iniziano senza sottotitoli finché non scegli una traccia';

  @override
  String get use_libass => 'Sottotitoli con stile (ASS)';

  @override
  String get use_libass_info =>
      'Disegna i sottotitoli con i loro font, colori e posizioni. Se disattivato, sono tutti testo semplice nel tuo stile.';

  @override
  String get override_ass_subtitles => 'Usa il mio stile dei sottotitoli';

  @override
  String get override_ass_subtitles_info =>
      'Applica le tue dimensioni e i tuoi colori a tutti i sottotitoli, ASS compresi. Se disattivato, usano lo stile predefinito';

  @override
  String get torrent_stream => 'Streaming Torrent';

  @override
  String get add_torrent => 'Aggiungi torrent';

  @override
  String get enter_torrent_hint_text => 'Link magnet o URL del file torrent';

  @override
  String get torrent_url => 'URL del torrent';

  @override
  String get or => 'O';

  @override
  String get advanced => 'Avanzate';

  @override
  String n_hour_ago(Object hour) {
    return '$hour ora fa';
  }

  @override
  String n_hours_ago(Object hours) {
    return '$hours ore fa';
  }

  @override
  String n_minute_ago(Object minute) {
    return '$minute minuto fa';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return '$minutes minuti fa';
  }

  @override
  String n_day_ago(Object day) {
    return '$day giorno fa';
  }

  @override
  String get now => 'adesso';

  @override
  String get storage => 'Archiviazione';

  @override
  String get cache_cleared => 'Cache cancellata';

  @override
  String get clear_cache => 'Svuota cache';

  @override
  String get backup_source_accounts_info =>
      'Gli account inseriti nelle impostazioni di una fonte vengono salvati solo se il backup ha una password';

  @override
  String get backup_keys_and_sign_ins => 'Chiavi e accessi';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Tracker, cookie e chiavi di traduttore, IA e voce';

  @override
  String get backup_keys_locked_note =>
      'Il file è protetto da password. Senza, nessuno può aprirlo.';

  @override
  String get backup_lock_title => 'Proteggi questo backup';

  @override
  String get backup_lock_info =>
      'Senza questa password nessuno può aprire il file, neanche per recuperare la tua libreria. Conservala al sicuro.';

  @override
  String get backup_use_saved_password => 'Usa la mia password di backup';

  @override
  String get backup_creating => 'Creazione del backup…';

  @override
  String get backup_opening => 'Apertura del backup…';

  @override
  String get backup_locked_keys_info =>
      'Questo backup contiene chiavi e accessi. Inserisci la password con cui è stato protetto.';

  @override
  String get backup_damaged =>
      'Questo file di backup è danneggiato o incompleto.';

  @override
  String get backup_holds => 'Questo backup contiene:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accessi',
      one: '1 accesso',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chiavi',
      one: '1 chiave',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookie di $count siti',
      one: 'Cookie di 1 sito',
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
      other: 'i cookie di $count siti',
      one: 'i cookie di 1 sito',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Questo dispositivo ne ha di diversi per: $names.';
  }

  @override
  String get backup_keep_device => 'Tieni quelli attuali';

  @override
  String get backup_use_file => 'Usa quelli del backup';

  @override
  String get backup_came_along => 'Ripristinati:';

  @override
  String get backup_nothing_came => 'Nessun accesso o chiave è cambiato.';

  @override
  String get backup_by_hand =>
      'Da fare ancora a mano: associare di nuovo la sincronizzazione se la usi; riscaricare o importare capitoli, episodi e libri; e configurare il lettore di libri, le cui impostazioni restano su ciascun dispositivo.';

  @override
  String get backup_keys_not_saved =>
      'Non è stato possibile salvare alcune chiavi o accessi su questo dispositivo. Inseriscili di nuovo in Impostazioni.';

  @override
  String get backup_password_missing =>
      'la password manca su questo dispositivo. Impostala di nuovo in \"Backup e sincronizzazione\".';

  @override
  String get create => 'Crea';

  @override
  String get downloads_are_limited_to_wifi =>
      'I download sono limitati solo al Wi-Fi';

  @override
  String get android_proxy_server =>
      'Server proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Ottieni il server di sincronizzazione qui';

  @override
  String get undefined => 'Non definito';

  @override
  String get remove_extensions_repo => 'Rimuovi URL del repository';

  @override
  String get url_cannot_be_empty => 'L\'URL non può essere vuoto';

  @override
  String get repo_url => 'Indirizzo del repository';

  @override
  String get invalid_url_format => 'Formato URL non valido';

  @override
  String get repo_url_hint =>
      'L\'indice di un repository o l\'indirizzo del suo sito';

  @override
  String get invalid_repo_source => 'Fonte non valida: rimuovila';

  @override
  String get clear_all_sources => 'Cancella tutte le fonti';

  @override
  String get clear_all_sources_msg =>
      'Rimuove tutte le fonti, comprese le estensioni installate';

  @override
  String get clear_all_sources_confirm =>
      'Vengono cancellate tutte le fonti, comprese le estensioni installate e quelle scritte nell\'editor di codice. L\'operazione non può essere annullata. Continuare?';

  @override
  String get sources_cleared => 'Fonti cancellate!';

  @override
  String get repo_added => 'Repository delle fonti aggiunto!';

  @override
  String get repo_already_exists => 'Il repository esiste già!';

  @override
  String get add_repo => 'Aggiungere repository?';

  @override
  String get add_repo_sources_to_add =>
      'Elenchi di estensioni che verranno aggiunti:';

  @override
  String get add_repo_warning =>
      'Le estensioni di questi repository vengono eseguite nell\'app. Aggiungi solo repository di cui ti fidi.';

  @override
  String get genre_search_library => 'Cerca genere nella libreria';

  @override
  String get genre_search_source => 'Sfoglia nella fonte';

  @override
  String get source_not_added => 'La fonte non è installata';

  @override
  String get chapter_has_no_text => 'Questo capitolo non ha testo.';

  @override
  String get load_own_subtitles => 'Carica i tuoi sottotitoli...';

  @override
  String get search_subtitles => 'Cerca sottotitoli online...';

  @override
  String get find_subtitles => 'Trova sottotitoli';

  @override
  String get subtitle_fits => 'Adatto a questo video';

  @override
  String get subtitle_hearing => 'per non udenti';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Prima riga';

  @override
  String get subtitle_second_line => 'Seconda riga';

  @override
  String get subtitle_by_itself =>
      'Cerca in automatico i sottotitoli dell’episodio successivo';

  @override
  String get subtitle_word_timeout => 'nessuna risposta';

  @override
  String get subtitle_word_limit => 'limite';

  @override
  String get subtitle_word_refused => 'rifiutato';

  @override
  String get subtitle_word_unreachable => 'offline';

  @override
  String get subtitle_word_key => 'chiave rifiutata';

  @override
  String get subtitle_switch_off => 'Disattiva';

  @override
  String get subtitle_switch_on => 'Attiva';

  @override
  String get subtitle_add_key => 'Aggiungi chiave';

  @override
  String get subtitle_change_key => 'Cambia chiave';

  @override
  String get subtitle_keys => 'Chiavi per le fonti di sottotitoli';

  @override
  String get subtitle_key_added => 'Aggiunta';

  @override
  String get subtitle_key_missing => 'Non aggiunta';

  @override
  String get subtitle_key_unchecked =>
      'Salvata, ma ora non è stato possibile verificarla';

  @override
  String get subtitle_key => 'Chiave';

  @override
  String get subtitle_second_delay => 'Ritardo della seconda riga';

  @override
  String get learning_line_back => 'Riga precedente';

  @override
  String get learning_line_again => 'Di nuovo';

  @override
  String get learning_line_next => 'Riga successiva';

  @override
  String get learning_hold_to_see => 'Tieni premuto per vedere la riga';

  @override
  String get learning_all_lines => 'Tutte le righe';

  @override
  String get learning_search_lines => 'Cerca nelle righe';

  @override
  String get learning_timing => 'Sincronia';

  @override
  String get learning_tap_heard => 'Tocca la riga che senti';

  @override
  String get learning_tap_heard_info =>
      'Il video continua. I sottotitoli si spostano perché questa riga arrivi ora.';

  @override
  String learning_later(String seconds) {
    return 'Ora $seconds s più tardi rispetto al file';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Ora $seconds s prima rispetto al file';
  }

  @override
  String get learning_lines_so_far =>
      'Questo sottotitolo è nel file video, quindi le righe compaiono man mano';

  @override
  String get learning_lines_pictures =>
      'Questi sottotitoli sono immagini e non si possono elencare';

  @override
  String get learning_lines_none => 'Nessun sottotitolo attivo';

  @override
  String get learning_no_words => 'Nessuna parola trovata lì';

  @override
  String get learning_read_failed => 'Impossibile leggere l\'immagine';

  @override
  String extension_notes(Object notes) {
    return 'Note: $notes';
  }

  @override
  String get unsupported_repo =>
      'Questo repository non è un indice di estensioni supportato.';

  @override
  String get adding_repo => 'Aggiunta del repository...';

  @override
  String get repo_unreachable =>
      'Impossibile raggiungere il repository. Controlla la connessione.';

  @override
  String get end_of_chapter => 'Fine del capitolo';

  @override
  String get chapter_completed => 'Capitolo completato';

  @override
  String get continue_to_next_chapter =>
      'Continua per leggere il capitolo successivo';

  @override
  String get no_next_chapter => 'Nessun capitolo successivo';

  @override
  String get nothing_to_resume => 'Ancora niente da riprendere';

  @override
  String get you_have_finished_reading => 'Hai finito di leggere';

  @override
  String get return_to_the_list_of_chapters =>
      'Ritorna all\'elenco dei capitoli';

  @override
  String get read_next => 'Leggi il successivo';

  @override
  String get watch_next => 'Guarda il successivo';

  @override
  String count_left(int count) {
    return 'Rimanenti: $count';
  }

  @override
  String percent_left(int percent) {
    return '$percent% rimanente';
  }

  @override
  String n_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scaricati',
      one: '$count scaricato',
    );
    return '$_temp0';
  }

  @override
  String n_unread(int count) {
    return '$count da leggere';
  }

  @override
  String n_unwatched(int count) {
    return '$count da vedere';
  }

  @override
  String get hwdec => 'Decodificatore hardware';

  @override
  String get enable_hardware_accel => 'Accelerazione hardware';

  @override
  String get enable_hardware_accel_info =>
      'Cambiala se i video scattano, mostrano difetti o si bloccano';

  @override
  String get track_library_navigate => 'Mostra nella libreria';

  @override
  String get track_library_add_confirm =>
      'Aggiungere questo titolo alla tua libreria?';

  @override
  String get tracker_not_signed_in =>
      'Accesso non eseguito. Accedi in Impostazioni > Tracciamento.';

  @override
  String tracker_linked(String tracker) {
    return 'Collegato a $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Segna $range come letti';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Segna $range come visti';
  }

  @override
  String get tracker_unlink => 'Scollega';

  @override
  String get tracker_not_on_list => 'Non è nella tua lista';

  @override
  String get tracker_checking => 'Controllo della tua lista…';

  @override
  String get tracker_check_failed => 'Impossibile controllare la tua lista';

  @override
  String tracker_add_as(String tracker) {
    return 'Aggiungi a $tracker come';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Sei all\'episodio $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Sei al capitolo $number';
  }

  @override
  String get tracker_is_this_it => 'È questo?';

  @override
  String get tracker_link_it => 'Sì, collega';

  @override
  String get tracker_search_another => 'Cercane un altro';

  @override
  String get tracker_finished => 'Completato';

  @override
  String get format_ona => 'Serie web';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'Serie TV';

  @override
  String get format_special => 'Speciale';

  @override
  String get format_music => 'Video musicale';

  @override
  String get format_one_shot => 'One shot';

  @override
  String get format_light_novel => 'Light novel';

  @override
  String get tracker_airing => 'In onda';

  @override
  String get tracker_not_out => 'Non ancora uscito';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired di $count episodi';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Apri su $tracker';
  }

  @override
  String get tracker_stop_info => 'La tua lista sul sito resta com\'è';

  @override
  String get tracker_remove_from_list => 'Rimuovi dalla mia lista';

  @override
  String get tracker_remove_info => 'Elimina dal sito stato, punteggio e date';

  @override
  String tracker_removed(String tracker) {
    return 'Rimosso dalla tua lista $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Impossibile rimuoverlo dalla tua lista $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Tracciamento su $tracker interrotto';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'La stagione $number è una voce a sé su $tracker';
  }

  @override
  String get tracker_link => 'Collega';

  @override
  String tracker_link_season(int number) {
    return 'Collega la stagione $number';
  }

  @override
  String get tracker_link_all => 'Sì, collegale tutte';

  @override
  String get tracker_link_all_seasons => 'Collega tutte le stagioni';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Le stagioni su $tracker non corrispondono agli episodi presenti qui';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'Le stagioni su $tracker non sono state caricate';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries voci',
      one: '1 voce',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episodi',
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
    return 'Il tuo $here è il numero $number di $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Il tuo $here è il numero $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Segna le $count precedenti come completate',
      one: 'Segna la precedente come completata',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Qui hai guardato fino al $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre stagioni',
      one: '1 altra stagione',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return 'Da $first a $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Inizia dall\'episodio $number';
  }

  @override
  String get tracker_begins_title => 'Inizia dall’episodio';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stagioni successive',
      one: '1 stagione successiva',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stagioni precedenti',
      one: '1 stagione precedente',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Serie e film';

  @override
  String get track_library_switch => 'Passa a un altro tracker';

  @override
  String get go_back => 'Indietro';

  @override
  String get enable_discord_rpc => 'Attiva Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Nascondi Discord RPC in modalità Incognito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Mostra capitolo corrente su Discord (richiede riavvio)';

  @override
  String get rpc_show_title => 'Mostra titolo corrente su Discord';

  @override
  String get rpc_show_cover_image =>
      'Mostra immagine di copertina corrente su Discord';

  @override
  String get enable_mpv => 'Attiva shader / script mpv';

  @override
  String get custom_buttons_need_mpv =>
      'I pulsanti personalizzati funzionano solo con questa opzione attiva. Tocca per aprire Avanzate.';

  @override
  String get mpv_info => 'Supporta script .js in mpv/scripts/';

  @override
  String get mpv_redownload => 'Ripristina file di mpv';

  @override
  String get mpv_redownload_info =>
      'Sostituisce i vecchi file di configurazione con quelli nuovi';

  @override
  String get mpv_download =>
      'mpv ha bisogno dei suoi file di configurazione. Aggiungerli ora?';

  @override
  String get mpv_reset_message =>
      'Sostituisce mpv.conf, input.conf, gli shader e gli script con quelli inclusi nell\'app. Le tue modifiche andranno perse.';

  @override
  String get mpv_config_ready => 'I file di configurazione di mpv sono pronti';

  @override
  String get mpv_config_folder_failed =>
      'Impossibile aprire la cartella di mpv. Controlla che l\'app possa usare l\'archiviazione.';

  @override
  String get custom_buttons => 'Pulsanti personalizzati';

  @override
  String get custom_buttons_info =>
      'Esegui codice Lua con pulsanti personalizzati. Aggiungi solo codice di cui ti fidi';

  @override
  String get custom_buttons_edit => 'Modifica pulsanti personalizzati';

  @override
  String get custom_buttons_add => 'Aggiungi pulsante personalizzato';

  @override
  String get custom_buttons_added => 'Pulsante personalizzato aggiunto!';

  @override
  String get custom_buttons_delete => 'Elimina pulsante personalizzato';

  @override
  String get custom_buttons_text => 'Testo del pulsante';

  @override
  String get custom_buttons_text_req => 'Testo del pulsante richiesto';

  @override
  String get custom_buttons_js_code => 'Codice Lua';

  @override
  String get custom_buttons_js_code_req => 'Il codice Lua è obbligatorio';

  @override
  String get custom_buttons_js_code_long => 'Codice Lua (pressione prolungata)';

  @override
  String get custom_buttons_startup => 'Codice Lua (all\'avvio)';

  @override
  String get custom_buttons_add_warning =>
      'Questo pulsante esegue il codice Lua qui sotto nel player video, che può accedere ai tuoi file ed eseguire programmi. Aggiungilo solo se ti fidi della provenienza di questo link.';

  @override
  String get enable_gpu_next => 'Attiva gpu-next (solo Android)';

  @override
  String get enable_gpu_next_info => 'Un nuovo motore di rendering video';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Nessuno';

  @override
  String get use_yuv420p => 'Usa formato pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Può risolvere schermi neri su alcuni codec video, può anche migliorare le prestazioni a scapito della qualità';

  @override
  String get audio_preferred_languages => 'Lingue preferite';

  @override
  String get audio_languages_help =>
      'Un video con più tracce audio parte con la prima di queste lingue che possiede.';

  @override
  String get enable_audio_pitch_correction =>
      'Attiva correzione intonazione audio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Impedisce all\'audio di diventare acuto a velocità più elevate e grave a velocità più basse';

  @override
  String get audio_channels => 'Canali audio';

  @override
  String get audio_channels_auto => 'Automatico';

  @override
  String get audio_channels_auto_safe => 'Automatico (sicuro)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stereo';

  @override
  String get audio_channels_reverse_stereo => 'Stereo invertito';

  @override
  String get volume_boost_cap => 'Limite amplificazione volume';

  @override
  String get subtitle_delay => 'Ritardo';

  @override
  String get subtitle_timing => 'Sincronizzazione dei sottotitoli';

  @override
  String get timing => 'Sincronizzazione';

  @override
  String get audio_delay => 'Ritardo audio';

  @override
  String get audio_delay_subtitle =>
      'Fa suonare l\'audio più tardi (positivo) o prima (negativo) dell\'immagine. Viene mantenuto da un episodio al successivo.';

  @override
  String get subtitle_speed => 'Velocità';

  @override
  String get tracks => 'Tracce';

  @override
  String get playback_speed => 'Velocità di riproduzione';

  @override
  String get shaders => 'Shader';

  @override
  String get stats_toggle => 'Mostra/nascondi statistiche';

  @override
  String stats_page(int page) {
    return 'Pagina statistiche $page';
  }

  @override
  String get clear_shaders => 'Rimuovi shader';

  @override
  String get video_fit => 'Adatta';

  @override
  String get calendar_info =>
      'Le date vengono dalla fonte, da Bangumi o da AniList. Se non ne danno, la data è stimata dalle uscite precedenti.';

  @override
  String in_n_day(Object days) {
    return 'tra $days giorno';
  }

  @override
  String in_n_days(Object days) {
    return 'tra $days giorni';
  }

  @override
  String get clear_library => 'Cancella libreria';

  @override
  String get clear_library_desc =>
      'Scegli di cancellare tutte le voci di manga, anime e/o romanzi';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name di $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Collezione Trakt ufficiale: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Collezione Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Stagioni di $title';
  }

  @override
  String get watch_order_select_source => 'Fonte dell\'ordine';

  @override
  String get watch_order_incomplete => 'Potrebbero mancare alcuni titoli';

  @override
  String watch_order_season(int number) {
    return 'Stagione $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episodio $number';
  }

  @override
  String get local_folder_structure => 'Struttura di una cartella locale';

  @override
  String get local_folder => 'Cartelle locali';

  @override
  String get add_local_folder => 'Aggiungi cartella locale';

  @override
  String get rescan_local_folder => 'Rianalizza tutte le cartelle locali ora';

  @override
  String get clear_local_library => 'Svuota libreria locale';

  @override
  String get clear_local_library_desc =>
      'Rimuovi cartelle locali e archivi dalla libreria';

  @override
  String get clear_local_library_msg =>
      'Vengono rimosse dalla libreria le voci di cartelle e archivi locali. I titoli delle cartelle conservano i progressi di lettura e non vengono aggiunti di nuovo dalla scansione successiva. I titoli importati vengono eliminati insieme alle copie dei file conservate dall\'app; i file nelle tue cartelle restano.';

  @override
  String get custom => 'Personalizzato';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Creazione CBZ non riuscita: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Errore durante la lettura della copertina: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Errore durante la lettura dei metadati: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Errore lettura copertina capitolo: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Errore lettura copertina archivio: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Errore recupero libreria locale: $error';
  }

  @override
  String get export_metadata => 'Esporta metadati';

  @override
  String get exported => 'Esportato';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Esportazione metadati non riuscita: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Impossibile avviare il server Webview per Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Controllo di Cloudflare. Aggiungi un URL di bypass in Impostazioni > Fonti.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token di $tracker scaduto';
  }

  @override
  String get video_list_empty => 'La lista dei video è vuota';

  @override
  String get video_ended_early => 'Il video è terminato in anticipo';

  @override
  String get show_controls => 'Mostra controlli';

  @override
  String get hide_controls => 'Nascondi controlli';

  @override
  String could_not_launch_url(Object url) {
    return 'Impossibile aprire $url';
  }

  @override
  String get text_align => 'Allineamento testo';

  @override
  String get text_align_left => 'Allinea a sinistra';

  @override
  String get text_align_center => 'Allinea al centro';

  @override
  String get text_align_right => 'Allinea a destra';

  @override
  String get text_align_justify => 'Giustifica';

  @override
  String get line_height => 'Altezza linea';

  @override
  String get show_scroll_percentage => 'Mostra percentuale di scorrimento';

  @override
  String get remove_extra_paragraph_spacing =>
      'Rimuovi spaziatura extra tra paragrafi';

  @override
  String select_label_color(Object label) {
    return 'Seleziona colore $label';
  }

  @override
  String get default_user_agent => 'Agente predefinito';

  @override
  String get forceLandscapeMode => 'Forza modalità paesaggio';

  @override
  String get remember_player_volume => 'Ricorda volume';

  @override
  String get picture_in_picture => 'Picture in Picture';

  @override
  String get pip_on_leave => 'Picture in Picture all\'uscita';

  @override
  String get pip_on_leave_info =>
      'Andando alla schermata Home il video continua in una piccola finestra';

  @override
  String get keep_audio_in_background => 'Audio in background';

  @override
  String get keep_audio_in_background_info =>
      'Se blocchi il telefono o esci dall\'app senza Picture in Picture, l\'audio continua e si controlla dal blocco schermo. Se disattivato, il video si ferma finché non torni.';

  @override
  String get remember_player_volume_subtitle =>
      'Ogni episodio inizia con il volume con cui è terminato il precedente';

  @override
  String get remember_player_brightness => 'Ricorda luminosità';

  @override
  String get dns_over_https => 'DNS su HTTPS (DoH)';

  @override
  String get dns_provider => 'Provider DNS';

  @override
  String get tracked => 'Tracciato';

  @override
  String get auth_unlock_msg => 'Autenticati per sbloccare Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi è bloccato';

  @override
  String get authenticating => 'Autenticazione in corso...';

  @override
  String get lock => 'Blocca';

  @override
  String get unlock => 'Sblocca';

  @override
  String get reader_locked_hint =>
      'Schermo bloccato. Tieni premuto, poi tocca il lucchetto per sbloccare.';

  @override
  String get security => 'Sicurezza';

  @override
  String get auth_to_change_security_setting =>
      'Autenticati per modificare le impostazioni di sicurezza';

  @override
  String get auth_locked_out =>
      'Troppi tentativi. Attendi un momento o sblocca prima il dispositivo con il codice.';

  @override
  String get auth_failed => 'Impossibile verificare la tua identità. Riprova.';

  @override
  String get app_lock => 'Blocco app';

  @override
  String get app_lock_delay => 'Blocca dopo';

  @override
  String get app_lock_delay_immediately => 'Uscita dall\'app';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min di inattività';
  }

  @override
  String get app_lock_delay_launch_only => 'Solo all\'avvio dell\'app';

  @override
  String get secure_screen => 'Schermo protetto';

  @override
  String get secure_screen_subtitle =>
      'Nasconde l’app nel selettore delle app.';

  @override
  String get secure_screen_subtitle_android =>
      'Nasconde l’app nel selettore delle app, negli screenshot e nelle registrazioni dello schermo.';

  @override
  String get secure_screen_never => 'Mai';

  @override
  String get secure_screen_incognito => 'In modalità incognito';

  @override
  String get secure_screen_always => 'Sempre';

  @override
  String get background_work => 'Attività in background';

  @override
  String get background_work_in_progress => 'In corso…';

  @override
  String get background_downloading => 'Download in corso';

  @override
  String get background_updating_library => 'Aggiornamento libreria';

  @override
  String get background_restoring => 'Ripristino backup';

  @override
  String get background_syncing => 'Sincronizzazione';

  @override
  String get background_casting => 'Trasmissione alla TV';

  @override
  String get background_cancel_downloads => 'Annulla download';

  @override
  String get background_stop_update => 'Interrompi aggiornamento';

  @override
  String get hide_notification_content => 'Nascondi contenuto notifiche';

  @override
  String get hide_notification_content_subtitle =>
      'Le notifiche indicano cosa sta facendo l\'app senza nominare serie o capitoli';

  @override
  String get require_biometric_or_device_credential =>
      'Richiede l\'autenticazione biometrica o le credenziali del dispositivo per aprire l\'app';

  @override
  String get biometric_or_device_credential_not_available =>
      'L\'autenticazione biometrica non è disponibile su questo dispositivo';

  @override
  String get app_lock_description =>
      'Richiede lo sblocco all\'apertura dell\'app e quando ci torni dopo il tempo impostato.';

  @override
  String get keep_screen_on => 'Mantieni lo schermo acceso';

  @override
  String get webtoon_side_padding => 'Spaziatura laterale Webtoon';

  @override
  String get show_page_gaps => 'Mostra spazi tra pagine';

  @override
  String get invert_colors => 'Colori invertiti';

  @override
  String get grayscale => 'Scala di grigi';

  @override
  String get brightness => 'Luminosità';

  @override
  String get video_filters => 'Filtri video';

  @override
  String get video_filter_contrast => 'Contrasto';

  @override
  String get video_filter_saturation => 'Saturazione';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Tonalità';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Contrasto';

  @override
  String get saturation => 'Saturazione';

  @override
  String get navigation_layout => 'Layout di navigazione';

  @override
  String get nav_layout_default => 'Predefinito';

  @override
  String get nav_layout_l_shaped => 'A forma di L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Bordo';

  @override
  String get nav_layout_right_and_left => 'Destra e sinistra';

  @override
  String get nav_layout_disabled => 'Disabilitato';

  @override
  String get color_enhancements => 'Miglioramenti dei colori';

  @override
  String get total => 'Totale';

  @override
  String get mean_per_title => 'Media per titolo';

  @override
  String get completion_rate => 'Tasso di completamento';

  @override
  String get watching_time => 'Tempo di visione';

  @override
  String get reading_time => 'Tempo di lettura';

  @override
  String duration_days(int count) {
    return '$count g';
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
  String get read_percentage => 'Percentuale di lettura';

  @override
  String get watched_percentage => 'Percentuale di visione';

  @override
  String get entries => 'Titoli';

  @override
  String get android_proxy_server_mihon => 'Server Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Scarica e configura il server proxy necessario per utilizzare le estensioni Mihon';

  @override
  String get mihon_proxy_server => 'Server proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Scarica il pacchetto server proxy prima di usare le estensioni Mihon. Include JRE e JAR del server.';

  @override
  String get checking_files => 'Controllo file';

  @override
  String get files_installed => 'File installati';

  @override
  String get files_missing => 'File mancanti';

  @override
  String get update_files => 'Aggiorna file';

  @override
  String get up_to_date => 'Aggiornato';

  @override
  String get detect_files_in_selected_folder =>
      'Rileva file nella cartella selezionata';

  @override
  String get preparing_download => 'Preparazione download...';

  @override
  String get install_location => 'Posizione installazione';

  @override
  String get jre_executable => 'Eseguibile JRE';

  @override
  String get extension_server_jar => 'JAR server estensioni';

  @override
  String get installed_version => 'Versione installata';

  @override
  String get latest_version => 'Ultima versione';

  @override
  String get set_proxy_address => 'Imposta indirizzo proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'Nessuna nuova versione del server proxy disponibile.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Impossibile verificare gli aggiornamenti del server proxy.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'Il pacchetto scaricato non contiene i file previsti.';

  @override
  String get extension_server_files_ready =>
      'File del server estensioni pronti.';

  @override
  String get select_extension_server_folder =>
      'Seleziona cartella del server estensioni';

  @override
  String get selected_folder_does_not_exist =>
      'La cartella selezionata non esiste.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Nessun file trovato nella cartella selezionata.';

  @override
  String get extension_server_files_linked =>
      'File del server estensioni collegati.';

  @override
  String get extension_server_action_failed =>
      'Non ha funzionato. Controlla la connessione e che la cartella sia scrivibile, poi riprova.';

  @override
  String get proxy_server_ip_hint =>
      'IP del server (es. 10.0.0.5 o https://example.com)';

  @override
  String get not_configured => 'Non configurato';

  @override
  String get stop => 'Ferma';

  @override
  String get webview => 'Vista web';

  @override
  String get website => 'Sito web';

  @override
  String get sort_and_display => 'Ordine e visualizzazione';

  @override
  String get groups => 'Gruppi';

  @override
  String go_to_number(String number) {
    return 'Vai al n. $number';
  }

  @override
  String get go_to_chapter => 'Vai al capitolo';

  @override
  String get go_to_episode => 'Vai all’episodio';

  @override
  String get number_word => 'Numero';

  @override
  String get go => 'Vai';

  @override
  String get not_installed => 'non installata';

  @override
  String get read_more => 'Altro';

  @override
  String get read_less => 'Meno';

  @override
  String get tts => 'Da testo a voce';

  @override
  String get tts_speed => 'Velocità';

  @override
  String get tts_pitch => 'Tonalità';

  @override
  String get tts_read_on => 'Continua nel capitolo successivo';

  @override
  String get tts_language => 'Lingua';

  @override
  String get tts_stop => 'Ferma';

  @override
  String get tts_play => 'Riproduci';

  @override
  String get tts_pause => 'Pausa';

  @override
  String get tts_previous => 'Frase precedente';

  @override
  String get tts_next => 'Frase successiva';

  @override
  String tts_error(String message) {
    return 'Lettura ad alta voce non riuscita: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Scarica il dizionario per i significati ($size)';
  }

  @override
  String get story_so_far => 'La storia fin qui';

  @override
  String get bar_story => 'Storia';

  @override
  String get story_who => 'Chi è?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Fino al capitolo $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'visto la prima volta nel capitolo $chapter';
  }

  @override
  String get story_up_to_page => 'Fino a questa pagina';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Letto $weeks settimane fa',
      one: 'Letto 1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Tutti i punti';

  @override
  String get story_ask_more => 'Chiedi ancora';

  @override
  String get story_longer => 'Più lungo';

  @override
  String get story_nothing =>
      'Non c’è testo su cui basarsi fino a questa pagina';

  @override
  String story_sent(String service) {
    return '$service riceve parti del libro fino a questa pagina, titolo e autore e le tue domande.';
  }

  @override
  String get story_sent_free =>
      'Google può usare ciò che inviano le chiavi gratuite per migliorare i suoi prodotti.';

  @override
  String get tts_dialogue_voice => 'Voce per i dialoghi';

  @override
  String get tts_dialogue_voice_info =>
      'Un’altra voce per ciò che è tra virgolette';

  @override
  String get tts_dialogue_voice_off => 'Una sola voce legge tutto';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragrafo $current di $total';
  }

  @override
  String get tts_default => 'Predefinito';

  @override
  String get tts_azure => 'Voci Azure';

  @override
  String get tts_azure_about =>
      'Voci naturali, come Ava, Andrew, 晓晓 e 云希, con una tua chiave gratuita';

  @override
  String get tts_azure_key => 'Chiave vocale';

  @override
  String get tts_azure_region => 'Area';

  @override
  String get tts_azure_check => 'Verifica';

  @override
  String tts_azure_ok(int count) {
    return 'La chiave funziona: $count voci disponibili.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Questo mese: $used di 500.000 caratteri gratuiti';
  }

  @override
  String get tts_azure_help =>
      'Crea una risorsa Voce nel portale di Azure; il livello gratuito F0 copre 500.000 caratteri al mese.';

  @override
  String tts_azure_fallback(String message) {
    return 'La voce di Azure non è disponibile, quindi continua quella di sistema: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech ha rifiutato la chiave. Controlla la chiave e l\'area.';

  @override
  String get azure_fail_refused =>
      'Azure Speech ha rifiutato la richiesta: la chiave, l\'area o i caratteri gratuiti del mese.';

  @override
  String get azure_fail_limit =>
      'Raggiunta la quota o il limite di frequenza di Azure Speech.';

  @override
  String get azure_fail_voice =>
      'Azure Speech non ha accettato la richiesta; controlla che la voce esista in quest\'area.';

  @override
  String get azure_fail_timeout =>
      'Azure Speech ha impiegato troppo a rispondere.';

  @override
  String get azure_fail_network =>
      'Impossibile raggiungere Azure Speech. Controlla la connessione e l\'area.';

  @override
  String azure_fail_other(String reason) {
    return 'Errore di Azure Speech: $reason';
  }

  @override
  String get azure_fail_list =>
      'Azure Speech ha inviato un elenco illeggibile.';

  @override
  String get azure_fail_no_audio => 'Azure Speech non ha inviato alcun audio.';

  @override
  String get azure_fail_key_removed =>
      'La chiave di Azure Speech è stata rimossa.';

  @override
  String get tts_fail_refused => 'Il sistema non ha accettato il testo.';

  @override
  String get tts_fail_no_voice =>
      'Su questo dispositivo non è installata nessuna voce.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Impossibile salvare l\'audio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Impossibile leggere l\'audio.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Impossibile riprodurre l\'audio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Nessuna immagine nella cartella: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Nessuna immagine nell\'archivio: $path';
  }

  @override
  String get book_not_a_book => 'Non è un file di libro';

  @override
  String get book_no_package => 'Manca il documento del pacchetto';

  @override
  String book_part_unreadable(String part) {
    return '$part non è leggibile';
  }

  @override
  String image_not_loaded(String name) {
    return 'Immagine non caricata: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Non rimpicciolire le strisce lunghe';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Doppio tocco per zoomare Webtoon';

  @override
  String get navigate_to_pan => 'Scorri le pagine ingrandite';

  @override
  String get navigate_to_pan_subtitle =>
      'Voltando pagina, prima si scorre quella ingrandita';

  @override
  String get split_wide_pages => 'Dividi pagine doppie';

  @override
  String get dual_page_invert => 'Inverti le mezze pagine tagliate';

  @override
  String get dual_page_rotate_to_fit => 'Ruota per adattare';

  @override
  String get dual_page_rotate_to_fit_invert =>
      'Inverti la direzione di rotazione';

  @override
  String get double_page_single_first_page => 'Prima pagina singola';

  @override
  String get double_page_single_first_page_subtitle =>
      'Mostra la prima pagina da sola nella modalità a doppia pagina';

  @override
  String get double_page_auto => 'Doppia pagina automatica';

  @override
  String get double_page_auto_subtitle =>
      'Passa automaticamente alla modalità doppia pagina in orizzontale';

  @override
  String get landscape_zoom => 'Zoom automatico in orizzontale';

  @override
  String get zoom_start_position => 'Posizione iniziale dello zoom';

  @override
  String get zoom_start_left => 'Sinistra';

  @override
  String get zoom_start_right => 'Destra';

  @override
  String get zoom_start_center => 'Centro';

  @override
  String get tapping_inversion => 'Inversione del tocco';

  @override
  String get tapping_inversion_none => 'Nessuna';

  @override
  String get tapping_inversion_horizontal => 'Orizzontale';

  @override
  String get tapping_inversion_vertical => 'Verticale';

  @override
  String get tapping_inversion_both => 'Entrambi';

  @override
  String get flash_on_page_change => 'Flash al cambio pagina';

  @override
  String get flash_on_page_change_subtitle =>
      'Assistente anti-ritenzione AMOLED';

  @override
  String get flash_color => 'Colore del flash';

  @override
  String get flash_color_black => 'Nero';

  @override
  String get flash_color_white => 'Bianco';

  @override
  String get flash_color_white_black => 'Bianco e Nero';

  @override
  String get show_navigation_overlay_on_start =>
      'Mostra le zone di tocco all\'apertura';

  @override
  String get reader_hide_threshold => 'Scorrimento che nasconde i controlli';

  @override
  String get reader_hide_threshold_highest => 'Molto breve (5 px)';

  @override
  String get reader_hide_threshold_high => 'Breve (13 px)';

  @override
  String get reader_hide_threshold_low => 'Lungo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Molto lungo (47 px)';

  @override
  String get error_no_pages_available => 'Errore: nessuna pagina disponibile';

  @override
  String get app_ui_scale => 'Dimensione testo';

  @override
  String get app_ui_scale_subtitle =>
      'Ingrandisce o riduce testi, pulsanti e icone';

  @override
  String get allow_concurrent_downloads => 'Consenti download simultanei';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Scarica da più fonti insieme. Ogni fonte dà comunque un capitolo alla volta.';

  @override
  String get download_delay => 'Ritardo di download';

  @override
  String get download_delay_subtitle =>
      'Disattivato. Aggiunge un\'attesa casuale tra i capitoli per non sovraccaricare le fonti.';

  @override
  String get save_search => 'Salva ricerca';

  @override
  String get saved_searches => 'Ricerche salvate';

  @override
  String get enter_search_to_save_first =>
      'Inserisci una ricerca da salvare per prima';

  @override
  String get no_saved_searches =>
      'Ancora nessuna ricerca salvata per questa fonte.\nEsegui una ricerca, poi scegli \"Salva ricerca\".';

  @override
  String get source => 'Fonte';

  @override
  String get something_went_wrong => 'Qualcosa è andato storto';

  @override
  String get failed_offline => 'Nessuna connessione a Internet';

  @override
  String get failed_offline_advice =>
      'Si caricherà da solo quando tornerà la connessione.';

  @override
  String failed_not_answering(String name) {
    return '$name non risponde';
  }

  @override
  String get failed_not_answering_advice =>
      'Potrebbe essere momentaneamente fuori servizio. Su questo dispositivo è tutto a posto.';

  @override
  String get startup_failed => 'Tabiyomi non è riuscito ad avviarsi';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti senza risultati',
      one: '1 fonte senza risultati',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti non caricate',
      one: '1 fonte non caricata',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return 'Hanno risposto $done su $total';
  }

  @override
  String get no_titles_match => 'Nessun titolo corrisponde';

  @override
  String get search_by_hand => 'Cerca a mano';

  @override
  String get change_try_another_name => 'Prova un altro nome';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti hanno trovato altri titoli',
      one: '1 fonte ha trovato altri titoli',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name e altre $count stanno ancora cercando';
  }

  @override
  String change_searching_one(String name) {
    return '$name sta ancora cercando';
  }

  @override
  String change_newest(String date) {
    return 'ultimo: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list e $last';
  }

  @override
  String change_only(String ranges) {
    return 'Solo $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Manca l’episodio $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Manca il capitolo $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Ha il tuo episodio $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Ha il tuo capitolo $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Sei all’episodio $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Sei al capitolo $number';
  }

  @override
  String get import_mode_title => 'Come importare il backup?';

  @override
  String get import_mode_message =>
      'Scegli se unire questo backup alla libreria attuale o sostituirla completamente.';

  @override
  String get import_mode_keep_existing => 'Unisci';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Aggiunge le serie nuove e aggiorna quelle corrispondenti. Nulla viene rimosso dalla libreria, e impostazioni ed estensioni restano come sono.';

  @override
  String get import_mode_replace => 'Sostituisci';

  @override
  String get import_mode_replace_subtitle =>
      'Elimina l\'intera libreria attuale e la sostituisce con il backup';

  @override
  String get replace_summary_title => 'Pronto a sostituire la libreria';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Viene eliminata tutta la libreria attuale ($currentCount serie) e sostituita con $backupCount serie di questo backup. Si può annullare solo tornando allo stato precedente.';
  }

  @override
  String get replace_summary_confirm => 'Sostituisci';

  @override
  String replace_result_message(Object count) {
    return 'Libreria sostituita con $count serie dal backup.';
  }

  @override
  String get category_conflict_title => 'Categorie esistenti trovate';

  @override
  String get category_conflict_message =>
      'Il backup contiene categorie che hai già. Quelle spuntate accolgono i suoi titoli; i titoli delle altre arrivano senza categoria.';

  @override
  String get source_conflict_title => 'Fonti non trovate';

  @override
  String get source_conflict_message =>
      'Queste fonti del backup non corrispondono a nessuna estensione installata. Mantieni il nome originale (importate senza una fonte funzionante) o migra a un\'estensione installata per poter aggiornare le serie.';

  @override
  String get source_conflict_keep => 'Mantieni nome originale';

  @override
  String get import_summary_title => 'Pronto per l\'importazione';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: 'verranno aggiunti $newChapters nuovi capitoli',
      one: 'verrà aggiunto 1 nuovo capitolo',
    );
    return 'Serie nuove: $newSeries; serie esistenti da aggiornare: $updatedSeries; $_temp0. Nulla di ciò che è già in libreria verrà rimosso.';
  }

  @override
  String get import_summary_confirm => 'Importa';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels romanzi',
      one: '1 romanzo',
    );
    return '$manga manga, $anime anime, $_temp0 in questo backup.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri locali',
      one: '1 libro locale',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri locali',
      one: '1 libro locale',
    );
    return '$_temp0; cartelle non configurate qui: $folders.';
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
      other: 'aggiunti $newChapters nuovi capitoli',
      one: 'aggiunto 1 nuovo capitolo',
    );
    return 'Serie nuove importate: $newSeries; esistenti aggiornate: $updatedSeries; $_temp0.';
  }

  @override
  String get roll_back => 'Ripristina stato precedente';

  @override
  String get roll_back_confirm_message =>
      'Ripristina la libreria allo snapshot precedente a questa modifica.';

  @override
  String get restore_without_safety_copy_title => 'Nessuna copia di sicurezza';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Impossibile salvare la libreria attuale ($reason), quindi questo ripristino non si potrà annullare. Ripristinare comunque?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Ripristina comunque';

  @override
  String get roll_back_done => 'Ripristinato allo snapshot precedente.';

  @override
  String get roll_back_undo_description => 'Prima di tornare indietro';

  @override
  String get restoring_backup => 'Ripristino libreria in corso…';

  @override
  String get roll_back_last_change => 'Annulla ultima modifica';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Snapshot: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Modifiche recenti ripristinabili: $count';
  }

  @override
  String get delete_source_title => 'Elimina una fonte e i suoi titoli';

  @override
  String get delete_source_subtitle =>
      'Scegli una fonte e rimuovi dalla libreria tutti i suoi titoli, con capitoli, download, cronologia e tracciamento';

  @override
  String get delete_source_pick_title => 'Scegli la fonte da eliminare';

  @override
  String get delete_source_empty => 'Nessuna fonte trovata nella libreria.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Eliminare $sourceName?';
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
      other: '$chapterCount capitoli',
      one: '1 capitolo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount voci di cronologia',
      one: '1 voce di cronologia',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount voci di aggiornamento',
      one: '1 voce di aggiornamento',
    );
    return 'Vengono eliminati definitivamente $mangaCount titoli, $_temp0, $_temp1 e $_temp2. I collegamenti di tracciamento restano. Si può annullare solo tornando allo stato precedente.';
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
      other: '$chapterCount episodi',
      one: '1 episodio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount voci di cronologia',
      one: '1 voce di cronologia',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount voci di aggiornamento',
      one: '1 voce di aggiornamento',
    );
    return 'Vengono eliminati definitivamente $mangaCount titoli, $_temp0, $_temp1 e $_temp2. I collegamenti di tracciamento restano. Si può annullare solo tornando allo stato precedente.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Rimuovi anche l\'estensione installata';

  @override
  String get delete_source_keep_history => 'Conserva cronologia di lettura';

  @override
  String get delete_source_keep_downloads => 'Conserva record dei download';

  @override
  String get delete_source_button => 'Elimina';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Eliminati $mangaCount titoli da $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Impossibile eliminare la fonte: $reason';
  }

  @override
  String get merge_manga_title => 'Unisci titoli duplicati';

  @override
  String get merge_manga_subtitle =>
      'Trova i titoli con lo stesso nome in una stessa fonte, come dopo aver unito due fonti, e li riunisce in uno';

  @override
  String get merge_manga_none_found =>
      'Nessun probabile titolo duplicato trovato.';

  @override
  String get merge_manga_pick_title => 'Possibili titoli duplicati';

  @override
  String get merge_manga_choose_primary_title =>
      'In quale voce unire le altre?';

  @override
  String get merge_manga_choose_primary_message =>
      'Gli altri vengono uniti a quello che scegli.';

  @override
  String get merge_manga_button => 'Unisci';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uniti $count titoli duplicati in $mangaName.',
      one: 'Unito $count titolo duplicato in $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Impossibile unire i titoli: $reason';
  }

  @override
  String get merge_preview_title => 'Conferma unione';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'Capitoli trovati nelle altre voci: $totalChapters. I duplicati ($duplicateChapters) verranno scartati (tenendo la copia con i progressi di lettura); ne verranno aggiunti $keptChapters. Verranno scartati anche i collegamenti di tracciamento duplicati: $duplicateTracks.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return 'Episodi trovati nelle altre voci: $totalChapters. I duplicati ($duplicateChapters) verranno scartati (tenendo la copia con i progressi di visione); ne verranno aggiunti $keptChapters. Verranno scartati anche i collegamenti di tracciamento duplicati: $duplicateTracks.';
  }

  @override
  String get memory_overlay => 'Mostra utilizzo memoria';

  @override
  String get memory_overlay_subtitle =>
      'Lettura in tempo reale della memoria utilizzata dall\'app. Per misurare sul dispositivo invece di tirare a indovinare: osservalo durante lo scorrimento della libreria o la lettura di un capitolo.';

  @override
  String get error_reports => 'Segnalazioni errori';

  @override
  String get error_reports_subtitle =>
      'Errori rilevati dall\'app e modalità di segnalazione';

  @override
  String get error_reports_empty => 'Nessun errore riscontrato';

  @override
  String get error_reports_empty_hint =>
      'Gli errori intercettati dall\'app vengono conservati qui, così puoi segnalarli.';

  @override
  String get error_reports_likely_cause => 'Causa probabile';

  @override
  String get error_cause_browser_check =>
      'La fonte è protetta da Cloudflare e la verifica non è stata superata. Di solito basta aprire una volta la fonte nel browser integrato.';

  @override
  String get error_cause_network =>
      'L\'app non è riuscita ad accedere alla rete o la fonte non era raggiungibile.';

  @override
  String get error_cause_timeout =>
      'Una richiesta ha impiegato troppo a ricevere risposta.';

  @override
  String get error_cause_certificate =>
      'Non è stato possibile stabilire la connessione sicura con la fonte.';

  @override
  String get error_cause_nested_write =>
      'Una scrittura nel database è stata eseguita dentro un\'altra. È un bug dell\'app, non qualcosa che hai fatto tu.';

  @override
  String get error_cause_database => 'Il database ha rifiutato un\'operazione.';

  @override
  String get error_cause_file =>
      'Non è stato possibile leggere o scrivere un file, spesso per un permesso di archiviazione.';

  @override
  String get error_cause_image =>
      'Non è stato possibile caricare un\'immagine. La fonte potrebbe richiedere header che l\'estensione non sta inviando, oppure il link potrebbe essere scaduto.';

  @override
  String get error_cause_unsupported =>
      'Qualcosa che l\'app ha richiesto non è implementato su questa piattaforma.';

  @override
  String get error_cause_assumption =>
      'L\'app ha dato per scontato che ci fosse qualcosa che invece non c\'era. È un bug dell\'app.';

  @override
  String get error_reports_report => 'Segnala su GitHub';

  @override
  String get error_reports_copy => 'Copia';

  @override
  String get error_reports_copied => 'Copiato negli appunti';

  @override
  String get clear => 'Cancella';

  @override
  String get error_reports_extension_failure =>
      'Questo errore proviene da un\'estensione, non da Tabiyomi. Le estensioni sono sviluppate e mantenute da chi gestisce il repository da cui hai installato questa fonte, quindi la correzione deve essere fatta lì. Il nome della fonte e ciò che stavi aprendo sono dettagli utili da fornire.';

  @override
  String get error_reports_already_reported => 'Già segnalato';

  @override
  String get error_reports_expected_failure =>
      'Questo problema è solitamente dovuto alla fonte o alla rete piuttosto che all\'app: un link scaduto, un server non disponibile o una connessione interrotta. Vale la pena segnalarlo solo se continua a verificarsi su una fonte che altrove funziona.';

  @override
  String get share_unavailable_copied =>
      'Condivisione non disponibile, copiato negli appunti.';

  @override
  String get onboarding_title => 'Benvenuto in Tabiyomi';

  @override
  String get onboarding_language_title => 'Scegli la tua lingua';

  @override
  String get onboarding_language_body =>
      'Tabiyomi viene mostrato in questa lingua. Puoi cambiarla più tardi in Aspetto.';

  @override
  String get onboarding_libraries_body =>
      'Scegli cosa leggi e guardi. Il resto rimane nascosto e puoi cambiarlo in seguito in Aspetto.';

  @override
  String get onboarding_next => 'Avanti';

  @override
  String get onboarding_restore => 'Ripristina backup';

  @override
  String get onboarding_pair => 'Associa a un altro dispositivo';

  @override
  String get onboarding_coming_from => 'Usi già Tabiyomi, Mangayomi o Mihon?';

  @override
  String get onboarding_open_files => 'Apri file';

  @override
  String get onboarding_local_folder => 'Aggiungi cartella';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartelle già configurate',
      one: '1 cartella già configurata',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime e romanzi vanno bene. Ogni titolo finisce nella libreria giusta in base al contenuto.';

  @override
  String get onboarding_local_scanning => 'Scansione cartella';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli trovati',
      one: '1 titolo trovato',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Rimuovi cartella';

  @override
  String get onboarding_local_in_downloads =>
      'Questa è la cartella dei download dell\'app. Aggiungendola si crea una seconda copia locale di una libreria che l\'app gestisce già.';

  @override
  String get onboarding_local_empty =>
      'Nessun elemento trovato. Scegli la cartella che contiene le cartelle dei manga, non un singolo manga.';

  @override
  String get onboarding_repo_failed =>
      'Impossibile leggere il repository. Controlla l\'indirizzo e la connessione.';

  @override
  String get onboarding_repo_title => 'Aggiungi una fonte';

  @override
  String get onboarding_body =>
      'Tabiyomi non ha fonti proprie. Aggiungi un repository con il suo indirizzo o apri i file che hai.';

  @override
  String get onboarding_add => 'Aggiungi repository';

  @override
  String get onboarding_skip => 'Salta per ora';

  @override
  String get onboarding_continue => 'Continua';

  @override
  String get onboarding_later =>
      'Puoi aggiungerne uno più tardi in Impostazioni, in Fonti.';

  @override
  String get onboarding_replay => 'Mostra schermata di benvenuto';

  @override
  String get onboarding_replay_subtitle =>
      'Riapre la schermata di prima configurazione';

  @override
  String global_search_no_sources(String itemType) {
    return 'Nessuna fonte di $itemType installata.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Aggiungi un repository in Sfoglia, quindi installa la relativa estensione.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti',
      one: '1 fonte',
    );
    return 'Hai $_temp0 per questo, ma vengono cercate solo quelle fissate.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fissane una o disattiva “Includi solo fonti fissate” in Impostazioni > Fonti.';

  @override
  String get global_search_all_nsfw =>
      'Tutte le fonti disponibili per questo sono contrassegnate come NSFW e sono nascoste.';

  @override
  String get global_search_all_nsfw_hint =>
      'Attiva le fonti NSFW in Impostazioni > Fonti per cercarci.';

  @override
  String get related_titles => 'Correlati';

  @override
  String get related_none =>
      'Nessun titolo correlato trovato per questa opera.';

  @override
  String get related_in_order => 'In ordine';

  @override
  String get related_same_story => 'La stessa storia';

  @override
  String get related_if_you_like => 'Se ti piace questo';

  @override
  String get related_you_are_here => 'Sei qui';

  @override
  String get related_in_your_library => 'nella tua libreria';

  @override
  String get related_seen => 'visto';

  @override
  String get related_read => 'letto';

  @override
  String related_n_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visti',
      one: '$count visto',
    );
    return '$_temp0';
  }

  @override
  String related_n_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letti',
      one: '$count letto',
    );
    return '$_temp0';
  }

  @override
  String get relation_sequel => 'Sequel';

  @override
  String get relation_prequel => 'Prequel';

  @override
  String get relation_parent => 'Storia principale';

  @override
  String get relation_side_story => 'Storia secondaria';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versione alternativa';

  @override
  String get auto_library_update => 'Aggiornamenti automatici libreria';

  @override
  String get auto_library_update_never => 'Mai';

  @override
  String get auto_library_update_12_hours => 'Ogni 12 ore';

  @override
  String get auto_library_update_daily => 'Giornalmente';

  @override
  String get auto_library_update_2_days => 'Ogni 2 giorni';

  @override
  String get auto_library_update_weekly => 'Settimanalmente';

  @override
  String get auto_library_update_wifi_only => 'Solo con Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Aggiornamenti automatici e controlli in background aspettano il Wi-Fi';

  @override
  String get library_update_restrictions => 'Salta durante l\'aggiornamento';

  @override
  String get library_update_skip_ended =>
      'Concluse, con tutti gli episodi o capitoli qui';

  @override
  String get library_update_skip_unread => 'Serie con capitoli non letti';

  @override
  String get library_update_skip_not_started => 'Serie non iniziate';

  @override
  String get library_update_restrictions_subtitle =>
      'Vale per ogni aggiornamento della libreria. Anche le categorie impostate per saltare gli aggiornamenti vengono escluse quando si aggiorna l\'intera libreria. Un titolo concluso viene comunque controllato una volta al mese.';

  @override
  String get library_update_restrictions_none => 'Nessuno';

  @override
  String get padding => 'Spaziatura';

  @override
  String get page_mode => 'Modalità pagina';

  @override
  String get single_page => 'Pagina singola';

  @override
  String get double_page => 'Doppia pagina';

  @override
  String get speed => 'Velocità';

  @override
  String get speed_slider => 'Cursore della velocità';

  @override
  String get speed_step => 'Passo';

  @override
  String get speed_slowest => 'Più lenta';

  @override
  String get speed_fastest => 'Più veloce';

  @override
  String get player_sleep => 'Timer';

  @override
  String sound_chapter_of(int current, int total) {
    return 'capitolo $current di $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Restano $left di $total';
  }

  @override
  String get sound_text_add => 'Aggiungi il testo';

  @override
  String get sound_text_none => 'Ancora nessun testo';

  @override
  String get sound_text_none_hint =>
      'Un file di sottotitoli con lo stesso nome accanto all\'audio viene preso da sé.';

  @override
  String get sound_text_back => 'Torna alla voce';

  @override
  String get sound_text_bad => 'Nessun testo trovato in quel file';

  @override
  String get sound_text_show => 'Mostra il testo';

  @override
  String get sound_text_cover => 'Mostra la copertina';

  @override
  String get sound_text_replace => 'Sostituisci il testo';

  @override
  String get sound_text_remove => 'Rimuovi il testo';

  @override
  String get sound_from_files => 'Da File';

  @override
  String get sound_listen_elsewhere =>
      'Un iPhone o un Mac con la versione 26 o successiva può ascoltare con un EPUB o TXT del libro.';

  @override
  String get sound_listen_download => 'Scarica prima l’audio per ascoltarlo';

  @override
  String get sound_listening_this => 'Ascolto di questo capitolo';

  @override
  String sound_listening(int percent) {
    return 'Ascolto in corso · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Preparazione della lingua · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% ascoltato';
  }

  @override
  String get sound_listen_go_on => 'Continua ad ascoltare';

  @override
  String get sound_listen_stop => 'Interrompi l’ascolto';

  @override
  String get sound_listen_no_match =>
      'Le parole del libro non sono state trovate in questo audio';

  @override
  String get sound_listen_system => 'Questo dispositivo non può ascoltare';

  @override
  String get sound_listen_language =>
      'Questo dispositivo non può ascoltare nella lingua del libro';

  @override
  String get sound_listen_model_failed => 'Impossibile scaricare la lingua';

  @override
  String get sound_listen_sound => 'Impossibile leggere l’audio di questo file';

  @override
  String get sound_listen_book_bad => 'Impossibile leggere quel libro';

  @override
  String get sound_listen_no_books =>
      'Nessun libro EPUB o TXT nella libreria o nella cartella locale';

  @override
  String get background_listening => 'Ascolto di un libro';

  @override
  String get sound_position => 'Posizione';

  @override
  String sound_left_in_book(String time) {
    return '$time alla fine del libro';
  }

  @override
  String sound_left_in_file(String time) {
    return '$time alla fine di questo file';
  }

  @override
  String get more_settings => 'Altre impostazioni';

  @override
  String get player_skip => 'Salta';

  @override
  String get player_full => 'Intero';

  @override
  String get theme_dark => 'Scuro';

  @override
  String get theme_light => 'Chiaro';

  @override
  String get theme_black => 'Nero';

  @override
  String get theme_sepia => 'Seppia';

  @override
  String get decrease => 'Diminuisci';

  @override
  String get increase => 'Aumenta';

  @override
  String get chapter_swipe_actions => 'Azioni di scorrimento capitolo';

  @override
  String get chapter_swipe_start => 'Scorri verso destra';

  @override
  String get chapter_swipe_end => 'Scorri verso sinistra';

  @override
  String get chapter_swipe_toggle_bookmark => 'Attiva/disattiva segnalibro';

  @override
  String get chapter_swipe_toggle_read => 'Segna come letto/non letto';

  @override
  String get chapter_swipe_download => 'Scarica';

  @override
  String get chapter_swipe_disabled => 'Disabilitato';

  @override
  String get update_errors => 'Errori di aggiornamento';

  @override
  String get no_update_errors => 'Nessun errore di aggiornamento';

  @override
  String get clear_all => 'Cancella tutto';

  @override
  String get dismiss => 'Ignora';

  @override
  String get previous_episode => 'Episodio precedente';

  @override
  String get clear_logs => 'Cancella i log';

  @override
  String get bold => 'Grassetto';

  @override
  String get italic => 'Corsivo';

  @override
  String get color_yellow => 'Giallo';

  @override
  String get color_cyan => 'Ciano';

  @override
  String get color_green => 'Verde';

  @override
  String get color_orange => 'Arancione';

  @override
  String get continue_watching => 'Continua a guardare';

  @override
  String get search_your_anime => 'Cerca nei tuoi anime';

  @override
  String get category => 'Categoria';

  @override
  String get hidden_categories => 'Categorie nascoste';

  @override
  String get new_category => 'Nuova categoria';

  @override
  String get local => 'Locale';

  @override
  String get tv_home_rows => 'Righe';

  @override
  String get genre_rows => 'Righe per genere';

  @override
  String get share_backup_file => 'Condividi il backup di Tabiyomi';

  @override
  String get close => 'Chiudi';

  @override
  String get cloudflare_bypass_proxy => 'Proxy per aggirare Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH personalizzato';

  @override
  String get custom_doh_url_helper =>
      'Un indirizzo https di un server DNS-over-HTTPS, come https://example.com/dns-query';

  @override
  String get anime_only_tv_layout => 'Layout TV solo anime';

  @override
  String get anime_only_beta => 'Solo anime (beta)';

  @override
  String get tv_home_beta => 'Home TV (beta)';

  @override
  String get tv_player_beta => 'Player TV (beta)';

  @override
  String get mark_as_read => 'Segna come letto';

  @override
  String get mark_as_unread => 'Segna come non letto';

  @override
  String get mark_as_seen => 'Segna come visto';

  @override
  String get mark_as_unseen => 'Segna come non visto';

  @override
  String get mark_previous_as_seen => 'Segna precedenti come visti';

  @override
  String get mark_all_as_seen => 'Segna tutti come visti';

  @override
  String get marked_as_unread => 'Segnato come non letto';

  @override
  String get marked_as_seen => 'Segnato come visto';

  @override
  String get marked_as_unseen => 'Segnato come non visto';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli segnati come visti',
      one: '1 titolo segnato come visto',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli segnati come non visti',
      one: '1 titolo segnato come non visto',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Segnalibro';

  @override
  String get remove_bookmark => 'Rimuovi segnalibro';

  @override
  String get previous_chapter => 'Capitolo precedente';

  @override
  String get pin => 'Fissa';

  @override
  String get unpin => 'Non fissare più';

  @override
  String get go_forward => 'Avanti';

  @override
  String get invert_selection => 'Inverti selezione';

  @override
  String get select_between => 'Seleziona tra';

  @override
  String get show_password => 'Mostra password';

  @override
  String get hide_password => 'Nascondi password';

  @override
  String get always_on_top => 'Sempre in primo piano';

  @override
  String get mute => 'Disattiva audio';

  @override
  String get unmute => 'Attiva audio';

  @override
  String get exit_fullscreen => 'Esci da schermo intero';

  @override
  String get play => 'Riproduci';

  @override
  String get pause => 'Pausa';

  @override
  String get switch_tracker => 'Cambia tracker';

  @override
  String get rename => 'Rinomina';

  @override
  String get show_category => 'Mostra categoria';

  @override
  String get hide_category => 'Nascondi categoria';

  @override
  String get skip_updates => 'Salta durante l\'aggiornamento della libreria';

  @override
  String get show_repository => 'Mostra repository';

  @override
  String get hide_repository => 'Nascondi repository';

  @override
  String get repository_not_answering => 'non risponde';

  @override
  String get repositories_note =>
      'Basta un indirizzo: tutto ciò che offre per manga, anime e romanzi compare in Sfoglia';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornamenti',
      one: '1 aggiornamento',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Mostra';

  @override
  String get set_as_default => 'Imposta come predefinito';

  @override
  String get change_display_mode => 'Cambia modalità di visualizzazione';

  @override
  String get activity => 'Attività';

  @override
  String get continue_reading => 'Continua';

  @override
  String get show_continue_shelf => 'Mostra ciò che stai leggendo';

  @override
  String get show_active_filters => 'Mostra filtri attivi';

  @override
  String get excluded => 'Escluso';

  @override
  String get remove_filter => 'Rimuovi filtro';

  @override
  String get current_chapter => 'Capitolo attuale';

  @override
  String get current_episode => 'Episodio attuale';

  @override
  String get series => 'Serie';

  @override
  String get chapters_read => 'Capitoli letti';

  @override
  String get read_or_seen => 'Letti o visti';

  @override
  String get time_spent => 'Tempo trascorso';

  @override
  String get search_settings => 'Cerca impostazioni';

  @override
  String get settings_changed_lately => 'Modificate di recente';

  @override
  String reading_mode_for(String name) {
    return 'Modalità di lettura per $name';
  }

  @override
  String get use_default => 'Usa la predefinita';

  @override
  String default_manga_is(String name) {
    return 'Predefinita per manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Predefinita per strisce lunghe: $name';
  }

  @override
  String get set_default_manga => 'Imposta per i manga';

  @override
  String get set_default_strip => 'Imposta per le strisce lunghe';

  @override
  String get is_default_manga => 'È la predefinita per i manga';

  @override
  String get is_default_strip => 'È la predefinita per le strisce lunghe';

  @override
  String get reading_mode_manga => 'Modalità di lettura dei manga';

  @override
  String get reading_mode_strips => 'Modalità per strisce lunghe';

  @override
  String get reading_mode_strips_info =>
      'Per webtoon, manhwa e altri con pagine molto alte';

  @override
  String get page_options => 'Opzioni pagina';

  @override
  String get page_layout => 'Layout di pagina e zoom';

  @override
  String get all_reader_settings => 'Tutte le impostazioni del lettore';

  @override
  String get undo => 'Annulla';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rimossi dalla cronologia',
      one: 'Rimosso dalla cronologia',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Vedi';

  @override
  String get page_color_white => 'Bianco';

  @override
  String get page_color_black => 'Nero';

  @override
  String get page_color_night => 'Notte';

  @override
  String get page_color_sepia => 'Seppia';

  @override
  String get page_color_coffee => 'Caffè';

  @override
  String get page_color_silver => 'Argento';

  @override
  String get page_color_graphite => 'Grafite';

  @override
  String get page_color_mist => 'Nebbia';

  @override
  String get page_color_paper => 'Carta';

  @override
  String get page_color_sky => 'Cielo';

  @override
  String get page_color_mint => 'Menta';

  @override
  String get page_color_honey => 'Miele';

  @override
  String next_episode_in(int seconds) {
    return 'Prossimo episodio tra $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Resta su questo episodio';

  @override
  String get got_it => 'Ho capito';

  @override
  String get gesture_brightness =>
      'Scorri su o giù a sinistra per la luminosità';

  @override
  String get gesture_volume => 'Scorri su o giù a destra per il volume';

  @override
  String get gesture_double_tap_skip =>
      'Tocca due volte un lato per tornare indietro o andare avanti';

  @override
  String get gesture_drag_seek => 'Trascina di lato per muoverti nel video';

  @override
  String get gesture_long_press_speed => 'Tieni premuto per accelerare';

  @override
  String get tap_to_continue => 'Tocca ovunque per continuare';

  @override
  String get empty_library_hint =>
      'Trova un titolo in Esplora e aggiungilo alla libreria.';

  @override
  String get resume_all_downloads => 'Riprendi tutti i download';

  @override
  String get download_failed => 'Non riuscito';

  @override
  String get download_subtitles_missing => 'Sottotitoli non scaricati';

  @override
  String get download_danmaku_missing => 'Danmaku non scaricati';

  @override
  String get download_extras_missing => 'Sottotitoli e danmaku non scaricati';

  @override
  String get download_all => 'Scarica tutto';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capitoli in coda',
      one: '1 capitolo in coda',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodi in coda',
      one: '1 episodio in coda',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titoli',
      one: '1 titolo',
    );
    return '$chapters di $_temp0 in coda';
  }

  @override
  String n_selected(int count) {
    return 'Selezionati: $count';
  }

  @override
  String get settings_appearance_summary =>
      'Tema, tavolozza, navigazione, carattere';

  @override
  String get settings_novel_reader_summary =>
      'Font, controlli, voce, dizionario';

  @override
  String get learning => 'Apprendimento';

  @override
  String get settings_learning_summary => 'Parole in video, manga e libri';

  @override
  String get learning_videos => 'Video';

  @override
  String get learning_tap_word => 'Tocca una parola';

  @override
  String get learning_tap_word_info =>
      'In un sottotitolo; il video intanto aspetta';

  @override
  String get learning_line_buttons => 'Pulsanti delle battute';

  @override
  String get learning_line_buttons_info =>
      'Battuta precedente, di nuovo e successiva, nella barra';

  @override
  String get learning_hidden_line => 'Battuta nascosta';

  @override
  String get learning_hidden_line_info => 'Coperta finché non la tieni premuta';

  @override
  String get learning_second_subtitle => 'Secondo sottotitolo';

  @override
  String get learning_plain_subtitles => 'Togli i nomi e i [suoni]';

  @override
  String get learning_hold_bubble => 'Tieni premuta una nuvoletta';

  @override
  String get learning_hold_bubble_info => 'Legge le parole e apre la scheda';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens ne legge le parole, quindi riceve la pagina';

  @override
  String get learning_picture_reader => 'Le parole le legge';

  @override
  String get learning_picture_reader_info =>
      'A Google Lens viene inviata l’immagine';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Questo iPhone',
      'ipad': 'Questo iPad',
      'computer': 'Questo computer',
      'other': 'Questo dispositivo',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Libri';

  @override
  String get learning_hard_words => 'Significato sopra le parole difficili';

  @override
  String get learning_hard_words_info =>
      'Per le parole inglesi più rare di quelle che conosci';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Oltre le $countString parole più comuni';
  }

  @override
  String get learning_story => 'Chi è, la storia fin qui';

  @override
  String get learning_story_info =>
      'Chiede alla tua IA, solo fino alla tua pagina';

  @override
  String get learning_words => 'Parole';

  @override
  String get settings_player_summary =>
      'Riproduzione, sottotitoli, audio, Danmaku';

  @override
  String get settings_downloads_summary => 'Posizione, cartelle locali, spazio';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu e altri';

  @override
  String get settings_browse_summary => 'Estensioni, repository, rete';

  @override
  String get settings_security_summary => 'Blocco app, schermo protetto';

  @override
  String get settings_about_summary =>
      'Versione, aggiornamenti, segnalazioni di errori';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min rimanenti';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Non ancora caricati: $names. Apri un titolo per caricarlo.';
  }

  @override
  String get group_playback => 'Riproduzione';

  @override
  String get group_subtitles => 'Sottotitoli';

  @override
  String get group_screen => 'Schermo';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n s';
  }

  @override
  String get group_network => 'Rete';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Inserisci un URL che inizi con $scheme';
  }

  @override
  String get group_cleanup => 'Pulizia';

  @override
  String remove_entries_confirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rimuovere $n titoli e la loro cronologia? Non si può annullare.',
      one: 'Rimuovere $n titolo e la sua cronologia? Non si può annullare.',
    );
    return '$_temp0';
  }

  @override
  String get group_library_maintenance => 'Manutenzione della libreria';

  @override
  String get group_diagnostics => 'Diagnostica';

  @override
  String get update_no_notes => 'Nessuna nota di rilascio.';

  @override
  String update_download_failed(String error) {
    return 'Download non riuscito: $error';
  }

  @override
  String get update_network_error => 'Errore di rete durante il download.';

  @override
  String get update_write_failed => 'Impossibile scrivere il file APK.';

  @override
  String get update_installed_version => 'Installata';

  @override
  String get update_new_version => 'Nuova versione';

  @override
  String update_published(String date) {
    return 'Pubblicata il $date';
  }

  @override
  String get update_pre_release => 'Versione preliminare';

  @override
  String get update_notes_features => 'Novità';

  @override
  String get update_notes_fixes => 'Correzioni';

  @override
  String get update_notes_other => 'Miglioramenti';

  @override
  String get update_hint_install =>
      'L\'app scarica l\'aggiornamento, poi Android ti chiede di confermare l\'installazione. La tua libreria resta invariata.';

  @override
  String get update_hint_browser =>
      'La pagina della versione si apre nel browser: scarica da lì il file per il tuo sistema, poi installalo.';

  @override
  String get update_hint_ios =>
      'La pagina della versione si apre nel browser: scarica da lì il file .ipa, poi firmalo e installalo.';

  @override
  String get update_downloading => 'Download in corso…';

  @override
  String get update_installing => 'Apertura del programma di installazione…';

  @override
  String get update_install_failed =>
      'Impossibile aprire il programma di installazione.';

  @override
  String get update_browser_failed => 'Impossibile aprire il browser.';

  @override
  String get deselect_all => 'Deseleziona tutto';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli non aggiornati',
      one: '$count titolo non aggiornato',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Crescente';

  @override
  String get sort_descending => 'Decrescente';

  @override
  String get not_downloaded => 'Non scaricato';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli tracciati',
      one: '$count titolo tracciato',
      zero: 'Nulla ancora tracciato',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Nessun tracker collegato';

  @override
  String get no_tracker_connected_message =>
      'Qui vedi le tue liste di AniList, MyAnimeList o Kitsu.';

  @override
  String get edit_metadata => 'Modifica metadati';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti',
      one: '1 fonte',
      zero: 'Nessuna fonte',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Attivo: il player pensato per il telecomando della TV. Disattivo: il player originale.';

  @override
  String get anime_only_beta_subtitle =>
      'Nasconde manga e romanzi in tutta l\'app. Disattiva per mostrare tutto.';

  @override
  String download_queue_start_failed(String error) {
    return 'Impossibile avviare la coda di download: $error';
  }

  @override
  String get group_interface => 'Interfaccia';

  @override
  String get group_navigation => 'Navigazione';

  @override
  String get tv_home_beta_subtitle =>
      'Una home anime a righe (continua, nuovi episodi, categorie) invece della griglia';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Indirizzo FlareSolverr o Byparr facoltativo';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Un endpoint FlareSolverr o Byparr. Lascia vuoto per disattivarlo.';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Precedente';

  @override
  String get tap_zone_next => 'Successivo';

  @override
  String get back_to_series => 'Torna alla serie';

  @override
  String get keyboard_shortcuts => 'Scorciatoie da tastiera';

  @override
  String get shortcut_previous_page => 'Pagina precedente';

  @override
  String get shortcut_next_page => 'Pagina successiva';

  @override
  String get shortcut_toggle_bars => 'Mostra o nascondi le barre';

  @override
  String get shortcut_zoom_in => 'Ingrandisci';

  @override
  String get shortcut_zoom_out => 'Riduci';

  @override
  String get shortcut_zoom_reset => 'Adatta la pagina';

  @override
  String get shortcut_wheel_zoom => 'Zoom con il mouse';

  @override
  String get mouse_wheel => 'Rotella';

  @override
  String get shortcut_leave => 'Esci dal lettore';

  @override
  String get shortcut_show => 'Mostra queste scorciatoie';

  @override
  String get color_red => 'Rosso';

  @override
  String get color_blue => 'Blu';

  @override
  String get color_opacity => 'Opacità';

  @override
  String get volume_keys_paging => 'Volta pagina con i tasti del volume';

  @override
  String get volume_keys_paging_ios =>
      'Il volume resta a metà durante la lettura, così entrambi i tasti funzionano, e torna com\'era quando esci.';

  @override
  String get volume_keys_inverted => 'Inverti i tasti del volume';

  @override
  String get reader_orientation => 'Orientamento dello schermo';

  @override
  String get orientation_free => 'Segui il dispositivo';

  @override
  String get orientation_portrait => 'Verticale';

  @override
  String get orientation_landscape => 'Orizzontale';

  @override
  String get screen_brightness => 'Luminosità dello schermo';

  @override
  String get screen_brightness_system => 'Segue il sistema';

  @override
  String get shortcut_play_pause => 'Riproduci o metti in pausa';

  @override
  String shortcut_seek_back(int n) {
    return 'Indietro di $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Avanti di $n s';
  }

  @override
  String get shortcut_volume_up => 'Alza il volume';

  @override
  String get shortcut_volume_down => 'Abbassa il volume';

  @override
  String get shortcut_mute => 'Disattiva o attiva l\'audio';

  @override
  String shortcut_skip_intro(int n) {
    return 'Salta l\'intro ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Fotogramma precedente';

  @override
  String get shortcut_next_frame => 'Fotogramma successivo';

  @override
  String get shortcut_shaders => 'Shader Anime4K';

  @override
  String get shortcut_shaders_off => 'Shader disattivati';

  @override
  String get autoplay_next =>
      'Riproduci automaticamente l\'episodio successivo';

  @override
  String get autoplay_next_file =>
      'Riproduci automaticamente il file successivo';

  @override
  String get autoplay_next_file_info => 'Negli audiolibri';

  @override
  String get next_file => 'File successivo';

  @override
  String get previous_file => 'File precedente';

  @override
  String next_file_in(int seconds) {
    return 'Prossimo file tra $seconds s';
  }

  @override
  String get stay_on_this_file => 'Resta su questo file';

  @override
  String get sleep_file_end => 'Fine del file';

  @override
  String get file_ended_early => 'Il file è terminato in anticipo';

  @override
  String get audio_track => 'Traccia audio';

  @override
  String track_number(int number) {
    return 'Traccia $number';
  }

  @override
  String skip_time(String time) {
    return 'Salta $time';
  }

  @override
  String get back_and_forward => 'Indietro e avanti';

  @override
  String cast_unplayable_file(String device) {
    return '$device non è riuscito a riprodurre questo file';
  }

  @override
  String cast_play_on(String device) {
    return 'Riproduci su $device';
  }

  @override
  String get subtitle_preview_sample => 'Il viaggio continua.';

  @override
  String get text_style => 'Stile';

  @override
  String get code_editor => 'Editor di codice';

  @override
  String get code_view_code => 'Codice';

  @override
  String get code_view_test => 'Prova';

  @override
  String get code_view_console => 'Console';

  @override
  String get code_function => 'Funzione';

  @override
  String get code_page => 'Pagina';

  @override
  String get code_query => 'Ricerca';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Esegui';

  @override
  String get code_executing => 'Esecuzione…';

  @override
  String get code_no_result => 'Ancora nessun risultato';

  @override
  String get code_no_result_message =>
      'Esegui una funzione per vedere cosa restituisce.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'Ancora nessun log';

  @override
  String get tv_empty_anime_library => 'La tua libreria anime è vuota';

  @override
  String get tv_empty_anime_library_hint =>
      'Aggiungi anime da Sfoglia per riempire la home';

  @override
  String get browse_anime => 'Sfoglia anime';

  @override
  String get no_episodes_yet => 'Ancora nessun episodio';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Obsoleta';

  @override
  String get group_reading => 'Lettura';

  @override
  String get group_reading_watching => 'Lettura e visione';

  @override
  String get novel_reader => 'Lettore di romanzi';

  @override
  String get all_languages => 'Tutte le lingue';

  @override
  String get read_count => 'Letti';

  @override
  String get watched_count => 'Visti';

  @override
  String get heard_count => 'Ascoltato';

  @override
  String get unheard => 'Da ascoltare';

  @override
  String get source_code_error_title =>
      'Il codice di questa fonte non è stato eseguito';

  @override
  String source_code_error_failed(String what) {
    return '$what non riuscito: la schermata usa un valore di riserva per poter continuare';
  }

  @override
  String get copy_error => 'Copia';

  @override
  String get error_copied => 'Errore copiato';

  @override
  String get no_categories_yet => 'Ancora nessuna categoria';

  @override
  String get no_categories_yet_message =>
      'Raggruppa la libreria in categorie che nomini e ordini tu.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Riassegna i tasti del lettore e del player';

  @override
  String get shortcut_reset_all => 'Ripristina tutte le scorciatoie';

  @override
  String get shortcut_press_key =>
      'Premi un tasto per sostituire quelli attuali…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Già usato da: $action';
  }

  @override
  String get external_browser => 'Apri i link esterni con';

  @override
  String get system_default => 'Predefinito di sistema';

  @override
  String get no_browsers_detected => 'Nessun browser rilevato';

  @override
  String get on_this_device => 'Su questo dispositivo';

  @override
  String get local_tracking => 'Traccia su questo dispositivo';

  @override
  String get local_tracking_desc =>
      'Conserva qui stato, progressi, punteggio e date di ogni serie, senza account. Non viene inviato nulla. Disattivandolo, i dati salvati restano.';

  @override
  String get track_add_one => 'Uno in più';

  @override
  String get track_change_match => 'Collega un\'altra voce';

  @override
  String get track_remove => 'Interrompi tracciamento qui';

  @override
  String get track_remove_local_msg =>
      'Stato, progressi, punteggio e date verranno eliminati da questo dispositivo';

  @override
  String update_from_repo(String repo) {
    return 'Da $repo';
  }

  @override
  String get update_from_other_repo => 'Aggiornare da un altro repository?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name è stata installata da $origin. La versione $version proviene da $other: una volta installata, $name riceverà gli aggiornamenti da $other. Continua solo se ti fidi di quel repository.';
  }

  @override
  String get update_all_foreign =>
      'Alcuni aggiornamenti provengono da un altro repository';

  @override
  String get update_all_foreign_msg =>
      'Dopo l\'aggiornamento, queste estensioni riceveranno gli aggiornamenti dal nuovo repository. Includile solo se ti fidi.';

  @override
  String get update_all_skip_foreign => 'Solo dal proprio repository';

  @override
  String get device_sync => 'Sincronizza tra i tuoi dispositivi';

  @override
  String get device_sync_host_section => 'Questo dispositivo come host';

  @override
  String get device_sync_host =>
      'Ospita la sincronizzazione su questo dispositivo';

  @override
  String get device_sync_host_info =>
      'Gli altri tuoi dispositivi si sincronizzano con questo tramite la rete locale o Tailscale, in modo cifrato e solo dopo l\'associazione. Tieni l\'app aperta su questo dispositivo perché possano sincronizzarsi.';

  @override
  String device_sync_host_running(String port) {
    return 'In ascolto sulla porta $port';
  }

  @override
  String device_sync_host_elsewhere(String taken, String port) {
    return 'La porta $taken è in uso, quindi per ora l\'host è in ascolto sulla $port. I dispositivi associati lo ritroveranno quando tornerà sulla $taken.';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Impossibile avviare l\'host: $error';
  }

  @override
  String get device_sync_add_device => 'Aggiungi un dispositivo';

  @override
  String get device_sync_paired_devices => 'Dispositivi associati';

  @override
  String get device_sync_no_paired => 'Nessun dispositivo ancora associato';

  @override
  String device_sync_paired_on(String date) {
    return 'Associato il $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Questo dispositivo smette subito di accettarlo. Potrà associarsi di nuovo in seguito con un nuovo codice QR.';

  @override
  String get device_sync_join_section => 'Unisciti a un host';

  @override
  String get device_sync_join_info =>
      'Associati al dispositivo che ospita la sincronizzazione o a un tuo server di sincronizzazione. Un dispositivo mostra il suo codice QR in Aggiungi un dispositivo.';

  @override
  String get device_sync_scan => 'Scansiona il codice QR dell\'host';

  @override
  String get device_sync_paste => 'Incolla un link di associazione';

  @override
  String get device_sync_link => 'Link di associazione';

  @override
  String get device_sync_link_invalid => 'Questo non è un link di associazione';

  @override
  String get device_sync_pair => 'Associa';

  @override
  String get device_sync_link_title => 'Associare a questo dispositivo?';

  @override
  String device_sync_link_message(String host) {
    return 'La libreria, la cronologia e le impostazioni verranno condivise con $host. Associa solo un dispositivo tuo.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'La sincronizzazione non funziona dal $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, pagina $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, pagina $page di $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, letto';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, visto';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, successivo: $next';
  }

  @override
  String n_new(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi',
      one: '$count nuovo',
    );
    return '$_temp0';
  }

  @override
  String next_named(String name) {
    return 'successivo: $name';
  }

  @override
  String get upcoming => 'In arrivo';

  @override
  String get tomorrow => 'Domani';

  @override
  String get upcoming_episode => 'Nuovo episodio';

  @override
  String get upcoming_chapter => 'Nuovo capitolo';

  @override
  String release_out_not_at(String source) {
    return 'Uscito, non ancora su $source';
  }

  @override
  String get release_looking => 'Ricerca in corso…';

  @override
  String get release_not_there => 'Non c\'è ancora';

  @override
  String get release_there => 'C\'è';

  @override
  String get release_other_sources => 'Altre fonti';

  @override
  String get release_no_other_source => 'Nessun’altra fonte ce l’ha';

  @override
  String get nothing_upcoming => 'Ancora nulla di previsto';

  @override
  String get nothing_that_day => 'Niente in questo giorno';

  @override
  String get show_all_days => 'Mostra tutti i giorni';

  @override
  String get no_fixed_day => 'Nessun giorno fisso';

  @override
  String get no_dates_known => 'Ancora nessuna data nota';

  @override
  String get around_this_day => 'intorno a questo giorno';

  @override
  String last_on(String date) {
    return 'ultima volta: $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first e $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Circa ogni $n giorni',
      one: 'Circa ogni giorno',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Circa ogni $n settimane',
      one: 'Circa ogni settimana',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Circa ogni $n mesi',
      one: 'Circa ogni mese',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Quando escono i nuovi episodi';

  @override
  String get when_new_chapters => 'Quando escono i nuovi capitoli';

  @override
  String get release_worked_out => 'Calcolato dall\'app';

  @override
  String release_weekly(String day) {
    return 'ogni $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days alle $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, secondo $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Secondo $source.';
  }

  @override
  String release_calendar(String name) {
    return 'il calendario di $name';
  }

  @override
  String release_next(String list) {
    return 'Prossimi: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number il $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, stimato dagli ultimi $count episodi. $kept sono usciti quel giorno';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, stimato dagli ultimi $count capitoli. $kept sono usciti quel giorno';
  }

  @override
  String get release_chosen => 'Nei giorni che scelgo';

  @override
  String get release_none => 'Non uscirà altro';

  @override
  String get release_none_info =>
      'Esce da “In arrivo” e non si cercano più novità';

  @override
  String get release_time => 'Ora';

  @override
  String get release_any_time => 'Qualsiasi';

  @override
  String get release_how_often => 'Frequenza';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ogni $n settimane',
      one: 'Ogni settimana',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Ogni $n settimane di $day';
  }

  @override
  String release_every_month(int n) {
    return 'Il giorno $n di ogni mese';
  }

  @override
  String release_about(String time) {
    return 'verso le $time';
  }

  @override
  String get release_seems_over => 'Non si prevede altro';

  @override
  String get device_sync_pairing =>
      'Associazione in corso… accetta questo dispositivo sull\'host';

  @override
  String get device_sync_paired => 'Associato all\'host';

  @override
  String get device_sync_wrong_code =>
      'Codice errato. Mostra un nuovo codice QR sull\'host e riprova.';

  @override
  String get device_sync_refused =>
      'L\'host ha rifiutato questo dispositivo, oppure il codice è scaduto.';

  @override
  String get device_sync_closed =>
      'L\'host non accetta nuovi dispositivi al momento. Mostra un nuovo codice QR sull\'host e riprova.';

  @override
  String get device_sync_closed_by_codes =>
      'L\'associazione è stata chiusa dopo cinque codici errati.';

  @override
  String get device_sync_code_expired => 'Questo codice è scaduto.';

  @override
  String get device_sync_new_code => 'Nuovo codice';

  @override
  String get device_sync_unreachable =>
      'Impossibile raggiungere l\'host. Entrambi i dispositivi devono essere sulla stessa rete.';

  @override
  String get device_sync_invite_info =>
      'Sull\'altro dispositivo apri Impostazioni → Backup e sincronizzazione → Sincronizzazione → Associa a un dispositivo o server e scansiona questo codice, o incolla il link. Vale una volta, per 5 minuti.';

  @override
  String get device_sync_copy_link => 'Copia link';

  @override
  String get device_sync_link_copied => 'Link copiato';

  @override
  String get device_sync_no_network =>
      'Questo dispositivo non è su una rete locale, quindi nessun altro dispositivo può raggiungerlo.';

  @override
  String get device_sync_allow_title => 'Consentire questo dispositivo?';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» vuole sincronizzarsi con questo dispositivo. Consentilo solo se è tuo.';
  }

  @override
  String get device_sync_allow => 'Consenti';

  @override
  String get device_sync_deny => 'Rifiuta';

  @override
  String get device_sync_switch_title =>
      'Cambiare con cosa si sincronizza questo dispositivo?';

  @override
  String device_sync_switch_message(String server) {
    return 'Questo dispositivo smette di sincronizzarsi con $server. Non viene eliminato nulla, né qui né lì.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Sincronizzato con l\'host su $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Sincronizzato con l\'host di questo dispositivo';

  @override
  String get device_sync_leave => 'Interrompi la sincronizzazione con l\'host';

  @override
  String get stop_syncing => 'Smetti di sincronizzare';

  @override
  String get device_sync_stop_host_title => 'Smettere di ospitare?';

  @override
  String get stop_hosting => 'Smetti di fare da host';

  @override
  String get device_sync_stop_host_message =>
      'Gli altri tuoi dispositivi non potranno sincronizzarsi finché non sarà riattivato. Ciò che l\'host ha memorizzato resta su questo dispositivo.';

  @override
  String get device_sync_scan_hint =>
      'Inquadra il codice QR sull\'host con la fotocamera';

  @override
  String get device_sync_no_camera => 'Qui non si può usare la fotocamera';

  @override
  String get device_sync_camera_off => 'Accesso alla fotocamera disattivato';

  @override
  String sync_refused(String what) {
    return 'La sincronizzazione è stata rifiutata a causa di $what. Aggiorna Tabiyomi e il server di sincronizzazione, poi riprova.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Questi elementi sono troppo lunghi da sincronizzare e sono stati esclusi: $items';
  }

  @override
  String get missing_chapters_title => 'Capitoli mancanti';

  @override
  String get missing_episodes_title => 'Episodi mancanti';

  @override
  String get missing_chapters_info =>
      'Nessun capitolo di questa serie porta questi numeri. La fonte potrebbe non averli, o averli numerati diversamente.';

  @override
  String get missing_episodes_info =>
      'Nessun episodio di questa serie porta questi numeri. La fonte potrebbe non averli, o averli numerati diversamente.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano i capitoli $numbers',
      one: 'Manca il capitolo $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Il capitolo successivo è $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avvisa dei capitoli mancanti';

  @override
  String get warn_missing_chapters_subtitle =>
      'Prima di passare al capitolo successivo, indica quali numeri di capitolo salta.';

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'Impossibile caricare i commenti. Tocca per riprovare.';

  @override
  String get show_danmaku => 'Mostra danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Commenti a scorrimento, dalla fonte o da altri siti';

  @override
  String get danmaku_outline => 'Contorno';

  @override
  String get danmaku_outline_none => 'Nessuno';

  @override
  String get danmaku_size => 'Dimensione';

  @override
  String get danmaku_area => 'Area';

  @override
  String get danmaku_density => 'Densità';

  @override
  String get danmaku_hide_spam => 'Nascondi spam';

  @override
  String get danmaku_hide_types => 'Nascondi tipi di commento';

  @override
  String get danmaku_scrolling => 'Scorrevoli';

  @override
  String get danmaku_top => 'In alto';

  @override
  String get danmaku_bottom => 'In basso';

  @override
  String get danmaku_repeats => 'Ripetuti';

  @override
  String get include_danmaku => 'Includi danmaku';

  @override
  String get downloading_file => 'Download del file…';

  @override
  String get file_not_downloaded =>
      'Impossibile scaricare il file. Controlla la connessione e riprova.';

  @override
  String book_file_missing(String folder) {
    return 'Il file non è in “$folder”: è stato spostato, rinominato o eliminato.';
  }

  @override
  String local_title_missing(String folder) {
    return 'I suoi file non sono in “$folder”: sono stati spostati, rinominati o eliminati. I progressi restano.';
  }

  @override
  String get local_missing_badge => 'Mancante';

  @override
  String get add_new_books_to => 'Aggiungi nuovi libri in';

  @override
  String get keep_books_downloaded_tip =>
      'I libri in iCloud Drive possono essere rimossi da questo dispositivo per liberare spazio e riscaricati all\'apertura. Per tenerli qui, in File tieni premuta la cartella e scegli Mantieni download.';

  @override
  String book_not_added(String folder) {
    return '“$folder” non è raggiungibile, quindi non è stato aggiunto nulla. Scegli di nuovo la cartella in Impostazioni, Download e archiviazione.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Non su questo dispositivo: la cartella “$folder” non è configurata qui. Aggiungi la cartella che la contiene e si aprirà.';
  }

  @override
  String get book_still_downloading =>
      'iCloud sta ancora scaricando il file. Riprova tra un momento.';

  @override
  String get local_icloud_download_failed =>
      'iCloud non è riuscito a scaricare questo libro. Controlla la connessione e riprova.';

  @override
  String book_downloading(String name, String size) {
    return 'Download di $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Download di $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'I libri $format non sono supportati: $message';
  }

  @override
  String get set_up_folders => 'Configura cartelle';

  @override
  String get repick_folder => 'Scegli di nuovo la cartella';

  @override
  String book_already_there(String names) {
    return 'Già nella cartella dei libri: $names';
  }

  @override
  String get import_volumes_title => 'Volumi di un unico titolo?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Questi $count file sembrano volumi di “$name”. Aggiungili come un solo titolo o tienili come libri separati.';
  }

  @override
  String get import_volumes_one => 'Un titolo';

  @override
  String get import_volumes_separate => 'Libri separati';

  @override
  String delete_local_files_msg(String files) {
    return '$files viene eliminato dalla sua cartella. Sparisce da tutti i dispositivi che la condividono, e l\'operazione non può essere annullata.';
  }

  @override
  String get added_to_library => 'Aggiunto alla libreria';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri aggiunti',
      one: '1 libro aggiunto',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Aggiunta di $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'Impossibile aprire $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'Nel selettore, entra nella cartella che vuoi e tocca Apri';

  @override
  String get folders_unavailable =>
      'In questa installazione non si possono scegliere cartelle';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Il tuo servizio di firma ha firmato Tabiyomi come $signed, ma l\'ID dell\'app è $bundle. iOS consente di aprire cartelle e file sul posto solo se i due coincidono, quindi qui non si possono scegliere cartelle e l\'apertura di un libro da File con Tabiyomi non riesce. Metti i libri nella cartella di Tabiyomi (File › Su iPhone › Tabiyomi › local), che l\'app legge da sé, oppure aggiungili con Importa.';
  }

  @override
  String get show_in_files => 'Mostra in File';

  @override
  String get remove_from_library => 'Rimuovi dalla libreria';

  @override
  String get delete_file_everywhere => 'Elimina ovunque';

  @override
  String local_files_not_deleted(String titles) {
    return 'Impossibile eliminare alcuni file, quindi questi restano in libreria: $titles';
  }

  @override
  String get keep_on_this_device => 'Tieni su questo dispositivo';

  @override
  String get also_delete_downloads => 'Elimina anche i file scaricati';

  @override
  String get backup_restored => 'Backup ripristinato';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Il blocco app è disattivato: questo dispositivo non ha più un codice o una biometria con cui sbloccarla.';

  @override
  String get photos_access_denied =>
      'Tabiyomi non può aggiungere a Foto. Consentilo in Impostazioni > Privacy e sicurezza > Foto.';

  @override
  String get picture_not_saved => 'Impossibile salvare l\'immagine';

  @override
  String get picture_not_available => 'L\'immagine non è ancora caricata';

  @override
  String get downloads_stay_where_they_are =>
      'I download fatti finora restano nella loro cartella. L\'app continua a trovarli ed eliminarli lì finché la cartella esiste. I nuovi vanno nella nuova cartella.';

  @override
  String get mark_previous_as_read => 'Segna precedenti come letti';

  @override
  String get already_downloaded_or_queued => 'Già scaricato o in coda';

  @override
  String get no_unread_to_download => 'Niente di non letto da scaricare';

  @override
  String get no_unwatched_to_download => 'Niente di non visto da scaricare';

  @override
  String get no_chapters => 'Nessun capitolo';

  @override
  String get no_episodes => 'Nessun episodio';

  @override
  String get no_chapters_match_filters => 'Nessun risultato con questi filtri';

  @override
  String get clear_filters => 'Rimuovi filtri';

  @override
  String get pull_to_refresh_chapters =>
      'Trascina verso il basso per interrogare di nuovo la fonte.';

  @override
  String get device_sync_invite_failed =>
      'Impossibile avviare l\'associazione. Assicurati che questo dispositivo sia l\'host e riprova.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Impossibile aggiornare $tracker. Verrà reinviato all\'apertura dell\'app o al ritorno della rete.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progressi non ancora inviati: verranno reinviati all\'apertura dell\'app o al ritorno della rete';

  @override
  String tracker_login_failed(String tracker) {
    return 'Impossibile accedere a $tracker. Riprova.';
  }

  @override
  String get shelf_search_results => 'Risultati di ricerca';

  @override
  String get shelf_continue_watching_series => 'Continua a guardare serie';

  @override
  String get shelf_continue_watching_movies => 'Continua a guardare film';

  @override
  String get shelf_watchlist_series => 'Serie da vedere';

  @override
  String get shelf_watchlist_movies => 'Film da vedere';

  @override
  String get shelf_trending_series => 'Serie di tendenza';

  @override
  String get shelf_trending_movies => 'Film di tendenza';

  @override
  String get shelf_popular_series => 'Serie popolari';

  @override
  String get shelf_popular_movies => 'Film popolari';

  @override
  String get shelf_top_series => 'Migliori serie di sempre';

  @override
  String get shelf_top_movies => 'Migliori film di sempre';

  @override
  String get shelf_airing_series => 'Serie in onda';

  @override
  String get shelf_airing_anime => 'Anime in onda';

  @override
  String get shelf_popular_anime => 'Anime popolari';

  @override
  String get shelf_upcoming_anime => 'Anime in arrivo';

  @override
  String get shelf_latest_anime => 'Anime più recenti';

  @override
  String get shelf_best_rated_anime => 'Anime più votati';

  @override
  String get shelf_trending_anime => 'Anime di tendenza';

  @override
  String get shelf_continue_reading => 'Continua a leggere';

  @override
  String get shelf_popular_manga => 'Manga popolari';

  @override
  String get shelf_top_manga => 'Migliori manga';

  @override
  String get shelf_top_manhwa => 'Migliori manhwa';

  @override
  String get shelf_top_manhua => 'Migliori manhua';

  @override
  String get shelf_upcoming_manga => 'Manga in arrivo';

  @override
  String get shelf_trending_manga => 'Manga di tendenza';

  @override
  String get shelf_latest_manga => 'Manga più recenti';

  @override
  String get shelf_best_rated_manga => 'Manga più votati';

  @override
  String get shelf_trending_novels => 'Romanzi di tendenza';

  @override
  String get shelf_popular_novels => 'Romanzi popolari';

  @override
  String get shelf_best_rated => 'I più votati';

  @override
  String get shelf_most_read => 'I più letti';

  @override
  String repositories_not_read(String names) {
    return 'Impossibile leggere: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Estensioni aggiornate: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Impossibile aggiornare: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Trascina verso il basso per rileggere i repository.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Legge i repository all\'apertura dell\'app. Trascina verso il basso nella scheda Estensioni per leggerli subito.';

  @override
  String get android_proxy_description =>
      'Facoltativo: l\'indirizzo di un dispositivo con M-Extension-Server, per eseguirvi le estensioni Mihon.';

  @override
  String get delete_cookies_message =>
      'Verrai disconnesso dal sito di questa fonte nell\'app.';

  @override
  String get uninstall_extension_detail =>
      'Le sue impostazioni e i suoi accessi vengono rimossi. I titoli in libreria restano.';

  @override
  String get needs_page_tap_zones =>
      'Attiva “Tocca i lati per voltare pagina” per usare questa opzione.';

  @override
  String get auto_library_update_when =>
      'Cerca nuovi capitoli nella libreria quando apri l\'app o ci torni, se è passato questo tempo. Non viene mai eseguito ad app chiusa.';

  @override
  String get user_agent_reset_hint =>
      'Lascia vuoto per tornare al predefinito.';

  @override
  String get paused => 'In pausa';

  @override
  String get queued => 'In coda';

  @override
  String get download_empty_chapter => 'La fonte ha inviato un capitolo vuoto';

  @override
  String get drag_to_reorder => 'Trascina per riordinare';

  @override
  String get bar_mark_read => 'Letto';

  @override
  String get bar_mark_unread => 'Non letto';

  @override
  String get bar_mark_seen => 'Visto';

  @override
  String get bar_mark_unseen => 'Non visto';

  @override
  String get bar_mark_previous => 'Precedenti';

  @override
  String get bar_unbookmark => 'Togli segno';

  @override
  String get bar_buttons_title => 'Pulsanti della barra';

  @override
  String get bar_buttons_help =>
      'Trascina per cambiare l\'ordine. Ciò che è disattivato resta in ⋮ in alto.';

  @override
  String get bar_buttons_help_player =>
      'Trascina per cambiare l\'ordine. Ciò che è disattivato resta nelle impostazioni.';

  @override
  String get bar_buttons_help_remote =>
      'Usa le frecce per cambiare l\'ordine. Ciò che è disattivato resta in ⋮ in alto.';

  @override
  String get bar_names => 'Nomi sotto i pulsanti';

  @override
  String get bar_names_info => 'Nei lettori e nel player';

  @override
  String get bar_always_there => 'sempre visibile';

  @override
  String get bar_pages => 'Pagine';

  @override
  String get bar_mode => 'Modalità';

  @override
  String get bar_crop => 'Taglia';

  @override
  String get bar_double => 'Doppia';

  @override
  String get bar_save_page => 'Salva la pagina';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Leggi da $group';
  }

  @override
  String get reader_read_copy => 'Leggi l\'altra copia';

  @override
  String get delete_all_downloads => 'Elimina tutti i download';

  @override
  String get delete_all_downloads_message =>
      'Tutti i capitoli e gli episodi scaricati vengono eliminati da questo dispositivo e la coda viene svuotata. I titoli restano in libreria.';

  @override
  String get downloads_deleted => 'Download eliminati';

  @override
  String get local_folders_read => 'Cartelle locali rilette';

  @override
  String local_folder_overlap(String name) {
    return 'Si sovrappone a $name, già aggiunta.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Accesso a $name ripristinato.';
  }

  @override
  String get local_folder_cant_reach => 'Non raggiungibile';

  @override
  String get local_folder_access_lost => 'Accesso perso';

  @override
  String get local_folder_repick => 'Scegli di nuovo';

  @override
  String get local_folder_change_location => 'Cambia posizione';

  @override
  String get remove_local_folder => 'Rimuovi cartella';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli restano nascosti',
      one: '1 titolo resta nascosto',
      zero: 'Nessun titolo viene nascosto',
    );
    return 'I file restano dove sono. $_temp0 finché non aggiungi di nuovo la cartella.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli',
      one: '1 titolo',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Tutte';

  @override
  String get local_empty_no_folder => 'Ancora nessuna cartella';

  @override
  String get local_empty_no_folder_msg =>
      'Aggiungi una cartella con i tuoi libri, manga o anime, oppure apri un file da File.';

  @override
  String get local_empty_no_titles => 'Nessun contenuto trovato nelle cartelle';

  @override
  String get local_formats_novel =>
      'I libri si leggono da file EPUB, MOBI, AZW3, FB2 e TXT: uno da solo o una cartella per titolo.';

  @override
  String get local_formats_novel_no_web =>
      'I libri si leggono da file EPUB e TXT: uno da solo o una cartella per titolo. MOBI, AZW3 e FB2 non sono supportati.';

  @override
  String get local_formats_manga =>
      'Ogni titolo è una cartella di capitoli: cartelle di immagini o file CBZ, ZIP, CBT e TAR. Le immagini sono JPG, PNG e WebP.';

  @override
  String get local_formats_anime =>
      'Ogni titolo è una cartella di file video (MP4, MKV, MOV, AVI, FLV, WMV o MPEG) o audio. Anche un audiolibro in un solo file (M4B, MP3, M4A, AAC, OGG, Opus o FLAC) può stare da solo.';

  @override
  String get local_book_in_icloud =>
      'Questo libro è ancora in iCloud e non è ancora su questo dispositivo.';

  @override
  String get local_book_in_icloud_short => 'In iCloud';

  @override
  String get local_book_cant_read => 'Illeggibile';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Impossibile leggere $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titoli',
      one: '1 titolo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders cartelle',
      one: '1 cartella',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get local_source_empty => 'Ancora niente';

  @override
  String get local_title_gone => 'Quel titolo non è più nelle tue cartelle.';

  @override
  String local_folder_name_used(String name) {
    return 'Esiste già una cartella di nome $name.';
  }

  @override
  String get local_folder_name_invalid => 'Il nome non può contenere / o \\';

  @override
  String get details => 'Dettagli';

  @override
  String get sync_pair_again =>
      'L\'host non riconosce più questo dispositivo. Associalo di nuovo in Impostazioni > Backup e sincronizzazione.';

  @override
  String get book_copy => 'Copia';

  @override
  String get book_highlight => 'Evidenzia';

  @override
  String get book_note => 'Nota';

  @override
  String get book_go_to_note => 'Vai alla nota';

  @override
  String get book_copied => 'Copiato';

  @override
  String get book_lookup_copy_text => 'Copia il testo selezionato';

  @override
  String book_cannot_open(String message) {
    return 'Impossibile aprire questo libro: $message';
  }

  @override
  String get book_cannot_open_now =>
      'Al momento non si può aprire questo libro.';

  @override
  String get book_format_not_supported =>
      'Il lettore di questo dispositivo apre solo libri EPUB e TXT. Converti questo libro in EPUB per leggerlo qui.';

  @override
  String get book_back => 'Indietro';

  @override
  String book_back_to_page(String page) {
    return 'Torna a pagina $page';
  }

  @override
  String get book_back_to_timer => 'Torna dove è partito il timer';

  @override
  String get bar_listen => 'Ascolta';

  @override
  String get bar_rotate => 'Ruota';

  @override
  String get bar_scroll => 'Scorri';

  @override
  String book_page(String page) {
    return 'Pagina $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Cap. $number';
  }

  @override
  String get book_contents => 'Indice';

  @override
  String get book_bookmarks => 'Segnalibri';

  @override
  String get book_highlights => 'Evidenziazioni';

  @override
  String get book_look => 'Temi e impostazioni';

  @override
  String book_page_of(String current, String total) {
    return '$current di $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Capitolo $current di $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count min alla fine del capitolo';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine alla fine del capitolo',
      one: '1 pagina alla fine del capitolo',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return '$time alla fine del libro';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Mostra altro avanzamento';

  @override
  String get book_highlight_deleted => 'Evidenziazione eliminata';

  @override
  String get book_bookmark_removed => 'Segnalibro rimosso';

  @override
  String get book_incognito_not_saved =>
      'Incognito: evidenziazioni e note non vengono salvate.';

  @override
  String get book_underline => 'Sottolinea';

  @override
  String get book_color_yellow => 'Giallo';

  @override
  String get book_color_green => 'Verde';

  @override
  String get book_color_blue => 'Blu';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Viola';

  @override
  String get book_search_previous => 'Risultato precedente';

  @override
  String get book_search_next => 'Risultato successivo';

  @override
  String book_search_position(int current, int total) {
    return '$current di $total';
  }

  @override
  String get book_settings_reset => 'Impostazioni ripristinate';

  @override
  String get vocabulary_no_match => 'Nessuna parola salvata corrisponde';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole eliminate',
      one: 'Parola eliminata',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Esporta';

  @override
  String get book_no_bookmarks =>
      'Ancora nessun segnalibro. Tocca il segnalibro in alto per segnare una pagina.';

  @override
  String get book_no_highlights =>
      'Ancora nessuna evidenziazione. Seleziona del testo per evidenziarlo o aggiungere una nota.';

  @override
  String get book_search_hint => 'Cerca in questo libro';

  @override
  String book_go_to_page(String page) {
    return 'Vai a pagina $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Vai al capitolo $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '1 risultato',
      zero: 'Nessun risultato',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Dizionario iOS';

  @override
  String get book_translate_into => 'Traduci in';

  @override
  String get book_second_language => 'Seconda lingua';

  @override
  String book_second_language_for(String language) {
    return 'Per testi già in $language';
  }

  @override
  String get book_lookup => 'Cerca';

  @override
  String get book_device_language => 'Lingua del dispositivo';

  @override
  String get book_lookup_speak => 'Pronuncia';

  @override
  String get book_lookup_save => 'Salva nel Vocabolario';

  @override
  String get book_lookup_saved => 'Salvata nel Vocabolario';

  @override
  String get book_lookup_known => 'Già salvata';

  @override
  String get book_lookup_saved_empty => 'Salvata senza significato';

  @override
  String get book_lookup_removed => 'Rimossa dal Vocabolario';

  @override
  String get book_lookup_try_part => 'Cercane una parte:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Per tradurre $languages serve un download iniziale, poi funziona offline.';
  }

  @override
  String get book_lookup_download => 'Scarica';

  @override
  String book_lookup_downloading(String languages) {
    return 'Preparazione di $languages per la traduzione su questo dispositivo';
  }

  @override
  String book_lookup_same(String language) {
    return 'È già in $language. Scegli una seconda lingua in cui tradurlo.';
  }

  @override
  String get book_lookup_search_languages => 'Cerca lingue';

  @override
  String get book_lookup_on_device => 'Su questo dispositivo';

  @override
  String get book_lookup_recent => 'Recenti';

  @override
  String get book_lookup_all => 'Tutte le lingue';

  @override
  String get book_chapter_slow =>
      'Il caricamento di questo capitolo sta richiedendo troppo.';

  @override
  String get book_lookup_instant =>
      'Apri subito la scheda di una parola tenuta premuta';

  @override
  String get book_lookup_edge => 'Posizione della scheda';

  @override
  String get book_lookup_auto => 'Automatica';

  @override
  String get book_lookup_top => 'In alto';

  @override
  String get book_lookup_bottom => 'In basso';

  @override
  String get book_lookup_to_top => 'Sposta la scheda in alto';

  @override
  String get book_lookup_to_bottom => 'Sposta la scheda in basso';

  @override
  String get book_lookup_in_sentence => 'In questa frase';

  @override
  String get book_lookup_ask_meaning => 'Chiedi all\'IA cosa significa qui';

  @override
  String get book_lookup_find => 'Cerca in questo libro';

  @override
  String get book_lookup_remove => 'Rimuovi dal Vocabolario';

  @override
  String get book_translate => 'Traduci';

  @override
  String get book_dictionary => 'Dizionario';

  @override
  String get book_translator => 'Traduttore';

  @override
  String get book_lookup_translation => 'Traduzione';

  @override
  String get book_lookup_back => 'Indietro';

  @override
  String get book_pronunciation => 'Pronuncia';

  @override
  String book_lookup_similar(String words) {
    return 'Simili: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Nessun dizionario ha “$word”.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Nessuna voce per “$word” in $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'Impossibile raggiungere $dictionary. Controlla la connessione.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary ha rifiutato la richiesta.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary ha risposto, ma la risposta è illeggibile.';
  }

  @override
  String get book_offline_missing =>
      'Il dizionario offline non è ancora su questo dispositivo.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Cerca $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name richiede la tua chiave: aggiungila in Traduttore, nelle impostazioni di ricerca.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name ha rifiutato la chiave$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: troppe richieste o quota esaurita$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'Impossibile raggiungere $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name non ha risposto in tempo.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name non può tradurre $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name non è riuscito a tradurre$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Prova $name';
  }

  @override
  String get book_lookup_not_saved => 'Impossibile salvare la parola.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge inglese–cinese';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingue';

  @override
  String get book_dictionary_about_bing => 'Bilingue, con esempi';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingue, per studenti';

  @override
  String get book_dictionary_about_offline => 'Offline, bilingue';

  @override
  String get book_dictionary_about_cambridge => 'Per studenti, con livelli';

  @override
  String get book_dictionary_about_oxford => 'Per studenti';

  @override
  String get book_dictionary_about_longman => 'Per studenti';

  @override
  String get book_dictionary_about_google => 'Definizioni brevi e sinonimi';

  @override
  String get book_dictionary_about_vocabulary => 'Spiegato con parole semplici';

  @override
  String get book_dictionary_en => 'Dizionario per l\'inglese';

  @override
  String get book_dictionary_zh => 'Dizionario per il cinese';

  @override
  String get book_dictionaries => 'Dizionari';

  @override
  String get book_dictionary_other => 'Dizionario per le altre lingue';

  @override
  String get book_dictionaries_order_note =>
      'Risponde il primo attivo. Se non ha la voce o è irraggiungibile, subentrano gli altri, in quest\'ordine.';

  @override
  String get book_offline_state_missing => 'Non scaricato';

  @override
  String get book_lookup_card_settings => 'La scheda';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Non in $dictionary. Da $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why Da $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Nessuna risposta da $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Tutti i dizionari per questa parola sono disattivati.';

  @override
  String get book_lookup_did_you_mean => 'Forse cercavi:';

  @override
  String get book_dictionary_about_apple =>
      'Di Apple, si attiva nelle Impostazioni di iOS';

  @override
  String get book_dictionary_about_guifan => 'Cinese standard, con inglese';

  @override
  String get book_dictionary_about_moedict => 'Di Taiwan, anche parole antiche';

  @override
  String get book_dictionary_about_hanying => 'Bilingue';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, bilingue · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enciclopedia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratuito, molte lingue';

  @override
  String get book_lookup_google => 'Cerca su Google';

  @override
  String get book_translator_apple => 'Traduttore Apple';

  @override
  String get book_translator_ai => 'Modello IA';

  @override
  String get book_translator_about_google => 'Gratuito, senza chiave';

  @override
  String get book_translator_about_apple =>
      'Su questo iPhone: il testo resta qui';

  @override
  String get book_translator_about_deepl =>
      'La tua chiave API DeepL; il piano gratuito offre 500.000 caratteri al mese';

  @override
  String get book_translator_about_azure =>
      'La tua chiave Azure Translator; il livello gratuito offre 2 milioni di caratteri al mese';

  @override
  String get book_translator_about_ai =>
      'Il servizio usato da Chiedi all\'IA; dice anche cosa significa qui la parola';

  @override
  String get book_translator_key => 'Chiave';

  @override
  String get book_translator_region => 'Area';

  @override
  String get book_translator_url => 'Indirizzo API';

  @override
  String get book_translator_model => 'Modello';

  @override
  String get book_translator_keys_stay =>
      'Le chiavi restano nell\'archivio sicuro del dispositivo. Non vengono sincronizzate, e solo un backup protetto da password può contenerle.';

  @override
  String get book_translator_show_key => 'Mostra chiave';

  @override
  String get book_translator_hide_key => 'Nascondi chiave';

  @override
  String get book_translator_key_failed =>
      'Impossibile conservare la chiave su questo dispositivo. Vale fino alla chiusura dell\'app.';

  @override
  String get book_form_possessive => 'possessivo';

  @override
  String get book_form_plural => 'plurale';

  @override
  String get book_form_past => 'passato';

  @override
  String get book_form_past_participle => 'participio passato';

  @override
  String get book_form_ing => 'participio presente';

  @override
  String get book_form_third => 'terza persona singolare';

  @override
  String get book_form_comparative => 'comparativo';

  @override
  String get book_form_superlative => 'superlativo';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds di $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Una forma di $base';
  }

  @override
  String get book_lookup_more => 'Altro';

  @override
  String get book_lookup_less => 'Meno';

  @override
  String get book_offline_dictionary => 'Dizionario offline';

  @override
  String book_offline_delete_msg(String size) {
    return 'Eliminare il dizionario offline? Per usarlo andrà scaricato di nuovo ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'Impossibile eliminare il dizionario.';

  @override
  String book_offline_download(String size) {
    return 'Scarica ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Download… $percent%';
  }

  @override
  String get book_offline_failed => 'Impossibile scaricare il dizionario.';

  @override
  String get book_auto_slower => 'Più lento';

  @override
  String get book_auto_faster => 'Più veloce';

  @override
  String book_auto_wpm(int words) {
    return '$words ppm';
  }

  @override
  String get book_translate_paragraphs => 'Traduzione sotto i paragrafi';

  @override
  String get book_translate_paragraphs_about =>
      'Con il traduttore scelto per cercare le parole';

  @override
  String get book_search_all_chapters => 'Cerca in tutti i capitoli';

  @override
  String get book_search_opened_only =>
      'Sono stati cercati solo i capitoli scaricati o già aperti; gli altri vengono presi dalla fonte';

  @override
  String get book_pictures => 'Immagini';

  @override
  String book_picture_number(int number) {
    return 'Immagine $number';
  }

  @override
  String get book_no_pictures => 'Nessuna immagine in questo libro.';

  @override
  String get book_no_pictures_opened =>
      'Nessuna immagine nei capitoli aperti finora.';

  @override
  String get book_pictures_all_chapters => 'Cerca in tutti i capitoli';

  @override
  String get book_pictures_opened_only =>
      'Sono stati controllati solo i capitoli aperti finora; gli altri vengono richiesti alla fonte';

  @override
  String get book_show_in_book => 'Mostra nel libro';

  @override
  String get vocabulary => 'Vocabolario';

  @override
  String get vocabulary_empty =>
      'Qui compaiono le parole che salvi dalla scheda di un libro.';

  @override
  String get vocabulary_go_to_place => 'Vai al punto';

  @override
  String get vocabulary_book_gone => 'Quel libro non è più nella tua libreria.';

  @override
  String get vocabulary_all_books => 'Tutti i libri';

  @override
  String get vocabulary_review => 'Ripassa';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole oggi',
      one: '1 parola oggi',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Niente da ripassare';

  @override
  String vocabulary_review_waits(String when) {
    return 'Niente da ripassare · prossimo ripasso: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Prossimo ripasso: $when';
  }

  @override
  String get vocabulary_when_later => 'più tardi oggi';

  @override
  String get vocabulary_when_tomorrow => 'domani';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ne restano $count oggi',
      one: 'Ne resta 1 oggi',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Mostra la risposta';

  @override
  String get review_again => 'Ripeti';

  @override
  String get review_hard => 'Difficile';

  @override
  String get review_good => 'Bene';

  @override
  String get review_easy => 'Facile';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Per oggi hai finito';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole ripassate',
      one: '1 parola ripassata',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Altre dieci';

  @override
  String get anki_add => 'Aggiungi ad Anki';

  @override
  String get anki_export => 'Esporta per Anki';

  @override
  String get anki_added => 'Aggiunta ad Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invia $count parole nuove',
      one: 'Invia 1 parola nuova',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole inviate ad Anki',
      one: '1 parola inviata ad Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Aggiornata in Anki';

  @override
  String get anki_connect_missing =>
      'Apri Anki con il componente aggiuntivo AnkiConnect per aggiungere carte.';

  @override
  String get anki_mobile_missing => 'Installa AnkiMobile per aggiungere carte.';

  @override
  String anki_failed(String error) {
    return 'Anki non ha accettato la carta: $error';
  }

  @override
  String get anki_settings => 'Carte Anki';

  @override
  String get anki_button => 'Scheda con un tocco';

  @override
  String get anki_button_info =>
      'Un pulsante sulla scheda della parola la aggiunge subito ad Anki';

  @override
  String get anki_word_audio => 'Audio della parola';

  @override
  String get anki_picture => 'Immagine';

  @override
  String get anki_deck => 'Mazzo';

  @override
  String get anki_note_type => 'Tipo di nota';

  @override
  String get anki_front_field => 'Campo del fronte';

  @override
  String get anki_back_field => 'Campo del retro';

  @override
  String get anki_profile => 'Profilo AnkiMobile (facoltativo)';

  @override
  String local_scan_failed(String error) {
    return 'Impossibile leggere la cartella dei libri: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Impossibile salvare la libreria: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count libri sono ancora in iCloud: i capitoli arrivano con il Wi-Fi o quando li apri',
      one: '1 libro è ancora in iCloud: i capitoli arrivano con il Wi-Fi o quando lo apri',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Impossibile leggere $names: file danneggiato o protetto da DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Impossibile aprire $names: la cartella potrebbe essere stata spostata, o manca l\'accesso all\'unità o a iCloud';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Impossibile aprire $names: la cartella non è più accessibile. Sceglila di nuovo.';
  }

  @override
  String get book_note_hint => 'Aggiungi una nota';

  @override
  String get book_finished => 'Sei arrivato alla fine';

  @override
  String book_next(String name) {
    return 'Successivo: $name';
  }

  @override
  String get book_theme_auto => 'Automatico';

  @override
  String get book_theme_white => 'Bianco';

  @override
  String get book_theme_paper => 'Carta';

  @override
  String get book_theme_calm => 'Calmo';

  @override
  String get book_theme_focus => 'Concentrazione';

  @override
  String get book_theme_quiet => 'Quiete';

  @override
  String get book_theme_night => 'Notte';

  @override
  String get book_theme_custom => 'Personalizzato';

  @override
  String get book_font => 'Font';

  @override
  String get book_font_original => 'Originale';

  @override
  String get book_font_zh => 'Font per libri in cinese';

  @override
  String book_font_delete_msg(String size) {
    return 'Eliminare questo font? Per usarlo andrà scaricato di nuovo ($size).';
  }

  @override
  String get book_font_failed => 'Impossibile scaricare il font.';

  @override
  String get book_view => 'Vista';

  @override
  String get book_view_books => 'Vista dei libri';

  @override
  String get book_view_web => 'Vista dei romanzi web';

  @override
  String get book_view_pages => 'Pagine';

  @override
  String get book_view_scroll => 'Scorrimento';

  @override
  String get book_stop_at_chapter_ends => 'Fermati a fine capitolo';

  @override
  String get book_page_turn => 'Cambio pagina';

  @override
  String get book_turn_slide => 'Scorrimento';

  @override
  String get book_turn_curl => 'Arricciatura';

  @override
  String get book_turn_fade => 'Dissolvenza';

  @override
  String get book_turn_none => 'Nessuno';

  @override
  String get book_two_pages => 'Due pagine affiancate su schermo largo';

  @override
  String get book_taps => 'Tocchi';

  @override
  String get book_taps_margins => 'Margini per voltare';

  @override
  String get book_taps_forward => 'Entrambi avanti';

  @override
  String get book_taps_none => 'Solo controlli';

  @override
  String get book_layout => 'Layout';

  @override
  String get book_line_spacing => 'Interlinea';

  @override
  String get book_as_book => 'Del libro';

  @override
  String get book_margins => 'Margini';

  @override
  String get book_line_length => 'Lunghezza riga';

  @override
  String get book_character_spacing => 'Spaziatura caratteri';

  @override
  String get book_word_spacing => 'Spaziatura parole';

  @override
  String get book_paragraphs => 'Paragrafi';

  @override
  String get book_paragraphs_indent => 'Con rientro';

  @override
  String get book_paragraphs_spaced => 'Spaziati';

  @override
  String get book_justify => 'Giustifica testo';

  @override
  String get book_hyphenate => 'Sillabazione';

  @override
  String get book_bold => 'Testo in grassetto';

  @override
  String get book_publisher_styles => 'Stile del libro';

  @override
  String get book_horizontal_text => 'Testo orizzontale';

  @override
  String get book_vertical_text => 'Scrittura verticale';

  @override
  String get book_marks => 'Segni';

  @override
  String get book_no_marks =>
      'Ancora niente di segnato. Tocca il segnalibro in alto o seleziona del testo per evidenziarlo.';

  @override
  String get book_no_notes =>
      'Ancora nessuna nota. Seleziona del testo per aggiungerne una.';

  @override
  String book_note_line(String note) {
    return 'Nota: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'pagina $page di $total';
  }

  @override
  String get book_other_buttons => 'Altri pulsanti';

  @override
  String get book_jump_title => 'Vai a';

  @override
  String get book_jump_page => 'Pagina';

  @override
  String get book_jump_chapter => 'Capitolo';

  @override
  String get book_jump_percent => 'Percentuale';

  @override
  String get book_line_guide => 'Guida di riga';

  @override
  String get book_status_line => 'Riga di stato';

  @override
  String get book_show_page => 'Numero di pagina';

  @override
  String get book_show_place => 'Numero di pagina o capitolo';

  @override
  String get book_show_pages_left => 'Pagine rimaste nel capitolo';

  @override
  String get book_show_time_left => 'Tempo rimasto nel capitolo';

  @override
  String get book_show_percent => 'Percentuale del libro';

  @override
  String get book_read_aloud => 'Leggi ad alta voce';

  @override
  String get book_nothing_to_read =>
      'Qui non c\'è nulla da leggere ad alta voce';

  @override
  String get book_sleep_timer => 'Timer di spegnimento';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fine del capitolo';

  @override
  String get sleep_episode_end => 'Fine dell\'episodio';

  @override
  String get sleep_timer_paused => 'In pausa per il timer di spegnimento';

  @override
  String sleep_timer_again(String length) {
    return 'Timer reimpostato: $length';
  }

  @override
  String get sleep_time_left => 'Tempo rimanente';

  @override
  String get sleep_set_for => 'Impostato su';

  @override
  String get sleep_stops_at => 'Si ferma alle';

  @override
  String sleep_stops_at_time(String time) {
    return 'Si ferma alle $time';
  }

  @override
  String get sleep_or_at_end => 'O ferma alla fine';

  @override
  String get sleep_this_chapter => 'di questo capitolo';

  @override
  String get sleep_this_file => 'di questo file';

  @override
  String get sleep_this_episode => 'di questo episodio';

  @override
  String get sleep_the_book => 'del libro';

  @override
  String get sleep_whole_book => 'tutto il libro';

  @override
  String sleep_in(String time) {
    return 'tra $time';
  }

  @override
  String get tts_back_to_voice => 'Torna al testo letto';

  @override
  String get tts_voice_automatic => 'Automatica';

  @override
  String get tts_voice_system => 'La voce del sistema';

  @override
  String get book_voice => 'Voce';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Migliorata';

  @override
  String get book_voice_download => 'Scarica una voce Apple migliore';

  @override
  String get book_voice_download_how =>
      'Esci da Tabiyomi e apri le Impostazioni di iOS (l\'ingranaggio grigio), poi Accessibilità › Leggi e pronuncia › Voci. Scegli la lingua e scarica una voce indicata come Migliorata o Premium. Comparirà qui.';

  @override
  String get speech_rules => 'Regole di pronuncia';

  @override
  String get speech_rules_empty =>
      'Una regola sostituisce un nome, una parola o una lettura con il modo in cui deve suonare, prima che qualsiasi voce la legga.';

  @override
  String get speech_rule_add => 'Aggiungi regola';

  @override
  String get speech_rule_edit => 'Modifica regola';

  @override
  String get speech_rule_find => 'Trova';

  @override
  String get speech_rule_replace => 'Pronuncia invece';

  @override
  String get speech_rule_regex => 'Espressione regolare';

  @override
  String get speech_rule_sample => 'Frase di esempio';

  @override
  String get speech_rule_silent => 'Non pronunciato';

  @override
  String speech_rule_sounds(String text) {
    return 'Si pronuncia: $text';
  }

  @override
  String get speech_rule_deleted => 'Regola eliminata';

  @override
  String get removed_from_library => 'Rimosso dalla libreria';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli rimossi dalla libreria',
      one: '1 titolo rimosso dalla libreria',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Rimosso dalla libreria, compresi i file importati';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli segnati come letti',
      one: '1 titolo segnato come letto',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli segnati come non letti',
      one: '1 titolo segnato come non letto',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Ancora niente in questa categoria';

  @override
  String get empty_category_hint =>
      'Tieni premuto un titolo in libreria per selezionarlo, poi imposta le sue categorie.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titoli',
      one: '1 titolo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters nuovi capitoli in $_temp0',
      one: '1 nuovo capitolo',
      zero: 'Nessun nuovo capitolo',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titoli',
      one: '1 titolo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters nuovi episodi in $_temp0',
      one: '1 nuovo episodio',
      zero: 'Nessun nuovo episodio',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli saltati per le impostazioni di aggiornamento',
      one: '1 titolo saltato per le impostazioni di aggiornamento',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Errori di aggiornamento cancellati';

  @override
  String get scale_type_fill_screen => 'Riempi schermo';

  @override
  String get scale_type_shrink => 'Solo riduci';

  @override
  String get danmaku_outline_thin => 'Sottile';

  @override
  String get danmaku_outline_thick => 'Spesso';

  @override
  String get danmaku_no_outline => 'Senza contorno';

  @override
  String get player_finding_video => 'Ricerca del video';

  @override
  String get player_other_servers => 'Prova un altro server';

  @override
  String get player_release_to_cancel => 'Rilascia per annullare';

  @override
  String get player_video_failed => 'Questo video non si è caricato';

  @override
  String player_video_failed_from(String source) {
    return 'Il video da $source non si è caricato';
  }

  @override
  String get danmaku_no_limit => 'Nessun limite';

  @override
  String get danmaku_white => 'Tutti in bianco';

  @override
  String get reload_chapter => 'Ricarica capitolo';

  @override
  String get downloads_disk_full =>
      'Spazio insufficiente. I download sono in pausa.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capitoli in coda. I download sono in pausa.',
      one: '1 capitolo in coda. I download sono in pausa.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodi in coda. I download sono in pausa.',
      one: '1 episodio in coda. I download sono in pausa.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Ultimo backup';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels romanzi',
      one: '1 romanzo',
    );
    return '$manga manga, $anime anime, $_temp0 ora in libreria.';
  }

  @override
  String get device_sync_leave_message =>
      'Non viene eliminato nulla, né qui né lì. Ciò che elimini qui nel frattempo ricompare se questo dispositivo si unisce di nuovo.';

  @override
  String get sync_between_devices => 'Tra i tuoi dispositivi';

  @override
  String get sync_through_storage => 'Tramite un tuo spazio di archiviazione';

  @override
  String get sync_pair_with => 'Associa a un dispositivo o server';

  @override
  String get sync_pair_with_summary =>
      'Scansiona il suo codice o incolla il link';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'Lascia che altri si associno a questo $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Conserva la libreria finché l\'app è aperta';

  @override
  String get webdav_summary => 'Nextcloud, un NAS, il tuo server';

  @override
  String get webdav_address => 'Indirizzo';

  @override
  String get webdav_address_invalid => 'Questo non è un indirizzo';

  @override
  String get webdav_change => 'Cambia indirizzo';

  @override
  String get webdav_connect => 'Connetti';

  @override
  String sync_with_name(String name) {
    return 'Con $name';
  }

  @override
  String get sync_other_way => 'Sincronizza in un altro modo';

  @override
  String get sync_stop_storage_message =>
      'Non viene eliminato nulla, né qui né nell\'archivio.';

  @override
  String get storage_away => 'Archivio non raggiungibile';

  @override
  String get storage_away_help => 'Controlla la connessione e l\'indirizzo.';

  @override
  String get storage_certificate =>
      'Questo dispositivo non si fida del suo certificato.';

  @override
  String get storage_sign_in => 'Nome o password errati.';

  @override
  String get storage_forbidden => 'Questo account non può salvare file lì.';

  @override
  String get storage_not_found => 'A questo indirizzo non c\'è nulla.';

  @override
  String get storage_not_webdav => 'Questo indirizzo non risponde come WebDAV.';

  @override
  String get storage_conflict =>
      'L\'archivio non ha potuto mettere lì il file. Controlla l\'indirizzo.';

  @override
  String get storage_locked =>
      'Un file nell\'archivio è bloccato. Riprova più tardi.';

  @override
  String get storage_full => 'L\'archivio è pieno.';

  @override
  String get storage_other => 'L\'archivio ha risposto con un errore.';

  @override
  String storage_file_damaged(String device) {
    return 'Un file di $device nell\'archivio è danneggiato ed è stato saltato.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device ha un Tabiyomi più recente. Aggiorna questo per ricevere ciò che invia.';
  }

  @override
  String get storage_device_unnamed => 'Un altro dispositivo';

  @override
  String get storage_devices_none =>
      'Nessun dispositivo ha ancora sincronizzato qui';

  @override
  String get storage_forget_message =>
      'I suoi file vengono rimossi dall\'archivio. Ciò che ha sincronizzato resta sui tuoi dispositivi.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'Gli altri dispositivi prendono la libreria di questo $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'Questo $_temp0 riceve tutto dagli altri dispositivi';
  }

  @override
  String get sync_upload_storage_info =>
      'I dati di questo dispositivo sovrascriveranno quelli degli altri per ciò che hanno anche loro. Lì non viene eliminato nulla.';

  @override
  String get sync_download_storage_info =>
      'Scarica tutto dall\'archivio. Su questo dispositivo non viene eliminato nulla.';

  @override
  String get storage_forget_unnamed => 'Rimuovere l\'altro dispositivo?';

  @override
  String get download_video_quality => 'Qualità video';

  @override
  String get download_video_quality_subtitle =>
      'Quale video si scarica per un episodio quando la fonte ne offre diversi.';

  @override
  String get download_video_first => 'Il primo della fonte';

  @override
  String get download_video_best => 'Migliore';

  @override
  String get download_video_smallest => 'Più leggero';

  @override
  String get keep_screen_on_while_downloading =>
      'Schermo acceso durante i download';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Da iOS 26, i download che avvii continuano a schermo bloccato; gli altri si fermano poco dopo';

  @override
  String get default_category => 'Categoria predefinita';

  @override
  String get default_category_description =>
      'Dove va un titolo quando lo aggiungi alla libreria';

  @override
  String get default_category_ask => 'Chiedi sempre';

  @override
  String get default_category_none => 'Nessuna categoria';

  @override
  String added_to_category(String name) {
    return 'Aggiunto a $name';
  }

  @override
  String get change => 'Cambia';

  @override
  String get mark_all_as_read => 'Segna tutti come letti';

  @override
  String get marked_as_read => 'Segnato come letto';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga e anime',
    });
    return 'Unisci questo backup alla libreria oppure sostituisci i tuoi $_temp0 con il backup.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga e anime',
    });
    return 'Elimina i tuoi $_temp0 e mette al loro posto quelli di questo backup. Tutto il resto resta com\'è.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga e anime',
    });
    return 'Pronto a sostituire i tuoi $_temp0';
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
      'other': 'manga e anime',
    });
    return 'Vengono eliminati i tuoi $_temp0 ($currentCount serie) e sostituiti con $backupCount serie di questo backup. Tutto il resto resta com\'è, libri locali compresi. Si può annullare solo tornando allo stato precedente.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'manga',
      'anime': 'anime',
      'other': 'manga e anime',
    });
    return 'I tuoi $_temp0 sono stati sostituiti con $count serie del backup.';
  }

  @override
  String get skip_intro_length => 'Durata del salto';

  @override
  String get danmaku_delay => 'Ritardo commenti';

  @override
  String get danmaku_delay_hint =>
      'Per commenti che arrivano troppo presto (+) o troppo tardi (-). Vale per questa serie.';

  @override
  String get fullscreen_phone_info =>
      'Nasconde orologio e batteria durante la lettura.';

  @override
  String get restore_kotatsu_warning =>
      'Sostituisce i tuoi manga e le loro categorie con quelli del backup. Anime, romanzi e libri locali restano. Capitoli e progressi di lettura non vengono trasferiti.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti non sono installate: $names',
      one: '1 fonte non è installata: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Chiedi all\'IA';

  @override
  String get ask_grammar => 'Grammatica';

  @override
  String get ask_simpler => 'Più semplice';

  @override
  String get ask_background => 'Contesto';

  @override
  String get ask_field_hint => 'Fai la tua domanda';

  @override
  String get ask_send => 'Invia';

  @override
  String get ask_stop => 'Interrompi';

  @override
  String get ask_thinking => 'Sto pensando…';

  @override
  String ask_asking(String service) {
    return 'Chiedo a $service…';
  }

  @override
  String get ask_this_iphone => 'Questo iPhone';

  @override
  String get ask_my_computer => 'Il mio computer';

  @override
  String get ask_other_address => 'Altro indirizzo';

  @override
  String ask_stood_in(String problem) {
    return '$problem Ha risposto invece questo iPhone.';
  }

  @override
  String get ask_settings => 'Impostazioni di Chiedi all\'IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service non ha ancora una chiave.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service richiede un indirizzo e un modello.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service non ha accettato la chiave.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'Il credito dell\'account $service è esaurito.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service ha raggiunto il suo limite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count token al minuto',
      'tokens_day': '$count token al giorno',
      'requests_day': '$count richieste al giorno',
      'other': '$count richieste al minuto',
    });
    return '$service concede a questo modello $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Riprende da solo tra $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Riprova tra $time.';
  }

  @override
  String get ask_limit_try_later => 'Riprova più tardi.';

  @override
  String get ask_other_model => 'Altro modello';

  @override
  String get ask_other_translator => 'Altro traduttore';

  @override
  String ask_fail_network(String service) {
    return '$service non è raggiungibile. Controlla la connessione.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service ha impiegato troppo a rispondere.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service ha bloccato questa domanda.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service non può rispondere con $model. Scegli un altro modello.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model richiede un account $service a pagamento. Scegli un altro modello.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'La tua chiave $service non può usare $model. Scegli un altro modello.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'È troppo lungo per $service. Prova una selezione più breve.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service ha dei problemi. Riprova più tardi.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service non ha inviato risposta.';
  }

  @override
  String get ask_fail_cut =>
      'La risposta è stata troncata al limite di lunghezza.';

  @override
  String get ask_stopped => 'Interrotto.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service non è riuscito a rispondere: $detail';
  }

  @override
  String get ask_device_off =>
      'Attiva Apple Intelligence nelle Impostazioni di iPhone per usarne il modello.';

  @override
  String get ask_device_downloading =>
      'iPhone sta ancora scaricando il modello.';

  @override
  String get ask_device_ineligible =>
      'Questo iPhone non può eseguire il modello di Apple.';

  @override
  String get ask_device_old => 'Il modello di Apple richiede iOS 26.';

  @override
  String get ask_device_language =>
      'Il modello di questo iPhone non parla questa lingua.';

  @override
  String get ask_device_about => 'Gratuito e offline; nulla esce da iPhone';

  @override
  String get ask_keyless_note => 'Gratis senza chiave: 2 domande al minuto.';

  @override
  String ask_sent(String service) {
    return '$service riceve la selezione, la frase e il paragrafo, titolo e autore del libro e le tue domande.';
  }

  @override
  String get ask_sent_device => 'Tutto resta su questo iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google riceve la selezione, la frase e il paragrafo, titolo e autore del libro e le tue domande, e può usare ciò che inviano le chiavi gratuite per migliorare i suoi prodotti.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter passa la selezione, la frase e il paragrafo, titolo e autore del libro e le tue domande all\'azienda che esegue il modello.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud riceve la selezione, la frase e il paragrafo, titolo e autore del libro e le tue domande. Dichiara di non conservarne nulla.';

  @override
  String get ask_sent_own =>
      'La selezione, la frase e il paragrafo, titolo e autore del libro e le tue domande vanno all\'indirizzo che hai scritto.';

  @override
  String get ask_none => 'Nessuno configurato';

  @override
  String get ask_group_paid => 'A pagamento';

  @override
  String get ask_group_own => 'I tuoi';

  @override
  String get ask_key_optional => 'Chiave (se richiesta)';

  @override
  String get ask_get_key => 'Ottieni una chiave';

  @override
  String get ask_choose_model => 'Scegli dall\'elenco del servizio';

  @override
  String get ask_no_models => 'Nessun modello in elenco.';

  @override
  String get ask_models_works => 'Funzionano';

  @override
  String get ask_models_untried => 'Non ancora controllati';

  @override
  String get ask_models_fail => 'Non funziona';

  @override
  String get ask_models_check => 'Controlla';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Controlla tutti e $count',
      one: 'Controlla',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Controllo, $done di $total';
  }

  @override
  String get ask_models_patience => 'Tempo massimo per risposta';

  @override
  String get ask_models_patience_about =>
      'I modelli più lenti finiscono in «Non funziona».';

  @override
  String get ask_models_check_about =>
      'Il controllo fa a ciascun modello una breve domanda.';

  @override
  String get ask_model_credit => 'Richiede credito';

  @override
  String get ask_model_access => 'Non disponibile con la tua chiave';

  @override
  String get ask_model_unfit => 'Non risponde alle domande';

  @override
  String get ask_model_free => 'Gratis';

  @override
  String ask_model_slow(int seconds) {
    return 'Ha impiegato più di $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'oltre $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score su 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score su 100';
  }

  @override
  String get ask_sort_both => 'Migliori';

  @override
  String get ask_sort_fast => 'Più veloci';

  @override
  String get ask_sort_smart => 'Più intelligenti';

  @override
  String get ask_scores_from =>
      'Più intelligenti: quanti modelli su 100 batte nei voti alla cieca di Arena. ≈ ricavato da età e prezzo.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model sta pensando da $seconds s.';
  }

  @override
  String get ask_testing => 'Prova in corso…';

  @override
  String get ask_answer_in => 'Rispondi in';

  @override
  String get ask_save_note => 'Salva come nota della parola';

  @override
  String get ask_note_saved => 'Salvata nella nota della parola';

  @override
  String book_lookup_all_senses(int count) {
    return 'Mostra tutti i $count significati';
  }

  @override
  String get book_lookup_examples => 'Esempi';

  @override
  String get book_lookup_has_none => 'nessuna voce';

  @override
  String get book_lookup_no_reply => 'nessuna risposta';

  @override
  String get book_lookup_arrange => 'Organizza dizionari…';

  @override
  String get book_lookup_wants_key => 'serve una chiave';

  @override
  String get book_lookup_keys_languages => 'Chiavi e lingue…';

  @override
  String get ask_meaning => 'Significato qui';

  @override
  String get ask_examples => 'Esempi';

  @override
  String ask_about(String text) {
    return 'Fai una domanda su “$text”';
  }

  @override
  String get ask_again => 'Chiedi di nuovo';

  @override
  String get ask_listen => 'Ascolta';

  @override
  String get ask_device_stand_in =>
      'Usa questo iPhone quando il servizio non risponde';

  @override
  String get ask_who => 'Chi deve rispondere?';

  @override
  String get ask_own_key => 'Con la tua chiave';

  @override
  String get ask_own_key_about =>
      'Gemini e Groq sono gratis, oppure ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Aggiungi o modifica…';

  @override
  String get ask_who_answers => 'Chi risponde';

  @override
  String get ask_ready => 'Pronto';

  @override
  String get ask_not_ready => 'Serve una chiave';

  @override
  String get ask_add_service => 'Aggiungi un servizio';

  @override
  String get ask_add_service_about => 'Gratuiti, a pagamento, il tuo computer';

  @override
  String get ask_answers => 'Risposte';

  @override
  String get ask_language => 'Lingua';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Libro';

  @override
  String get ask_length => 'Lunghezza';

  @override
  String get ask_length_short => 'Brevi';

  @override
  String get ask_length_long => 'Lunghe';

  @override
  String get ask_at_once => 'Chiedi subito il significato';

  @override
  String get ask_at_once_about => 'Appena si apre Chiedi all\'IA';

  @override
  String get ask_questions_on_card => 'Domande sulla scheda';

  @override
  String get ask_own_question => 'La tua domanda';

  @override
  String get ask_own_question_hint => 'Da dove viene questa parola?';

  @override
  String ask_use_service(String service) {
    return 'Usa $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Rimuovi $service';
  }

  @override
  String get ask_suggested => 'Consigliato';

  @override
  String ask_works(String service, String seconds) {
    return 'Funziona. $service ha risposto in $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Ottieni una chiave gratis';

  @override
  String get ask_with_free_key => 'Con una chiave gratuita';

  @override
  String get ask_no_key_about => 'Senza chiave, 2 domande al minuto';

  @override
  String get ask_group_free_all => 'Gratis';

  @override
  String get ask_translator_needs => 'Scegli un servizio per tradurre con esso';

  @override
  String ask_removed(String service) {
    return '$service rimosso';
  }

  @override
  String get manga_reader => 'Lettore manga';

  @override
  String get downloads_and_storage => 'Download e archiviazione';

  @override
  String get backup_and_sync => 'Backup e sincronizzazione';

  @override
  String get group_files_sources => 'File e fonti';

  @override
  String get settings_tab_backup => 'Backup';

  @override
  String get settings_tab_pages => 'Pagine';

  @override
  String get settings_tab_controls => 'Controlli';

  @override
  String get settings_tab_page => 'Pagina';

  @override
  String get settings_tab_controls_screen => 'Controlli e schermo';

  @override
  String get settings_library_summary => 'Aggiornamenti, categorie';

  @override
  String get settings_backup_summary =>
      'Backup, sincronizzazione tra dispositivi';

  @override
  String get settings_voice_per_language => 'Scelta per ogni lingua';

  @override
  String settings_needs_on(String name) {
    return 'Compare quando “$name” è attiva';
  }

  @override
  String settings_needs_off(String name) {
    return 'Compare quando “$name” è disattivata';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Compare quando “$name” è “$value”';
  }

  @override
  String get settings_needs_dark => 'Compare con un tema scuro';

  @override
  String get settings_needs_categories => 'Compare quando ci sono categorie';

  @override
  String get discard_changes => 'Scartare le modifiche?';

  @override
  String get discard => 'Scarta';

  @override
  String get settings_needs_change =>
      'Compare dopo una modifica della libreria che si può annullare';

  @override
  String get flash_frequency => 'Frequenza del lampo';

  @override
  String get flash_length => 'Durata del lampo';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ogni $n pagine',
      one: 'Ogni pagina',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Decodifica video';

  @override
  String get group_scripts => 'Script';

  @override
  String get subtitle_appearance => 'Aspetto dei sottotitoli';

  @override
  String chapter_numbered(int number) {
    return 'Capitolo $number';
  }

  @override
  String get add_files => 'Aggiungi file';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return '$time rimanenti';
  }

  @override
  String get downloads_by_title_info =>
      'Vedi quanto occupa ogni titolo ed elimina capitoli o episodi';

  @override
  String get free_space => 'Libera spazio';

  @override
  String get delete_read_downloads => 'Elimina letti e visti';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count download',
      one: '1 download',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count download eliminati',
      one: 'Download eliminato',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Prima i più grandi';

  @override
  String page_of(int page, int total) {
    return 'Pagina $page di $total';
  }

  @override
  String get unfinished => 'Non finiti';

  @override
  String get source_check_title => 'Controlla le mie fonti';

  @override
  String get source_check_subtitle =>
      'Chiede la prima pagina a ogni fonte installata';

  @override
  String get source_check_start => 'Controlla di nuovo';

  @override
  String get source_check_stop => 'Interrompi';

  @override
  String source_check_progress(int done, int total) {
    return 'Controllo: hanno risposto $done di $total';
  }

  @override
  String source_check_last(String when) {
    return 'Ultimo controllo: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti richiedono attenzione',
      one: '1 fonte richiede attenzione',
      zero: 'Tutte le fonti che hanno risposto funzionano',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'In attesa';

  @override
  String get source_check_asking => 'Controllo';

  @override
  String get source_check_unchecked => 'Non controllata';

  @override
  String get source_check_works => 'Funziona';

  @override
  String source_check_slow(int seconds) {
    return 'Funziona, ma lentamente ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Ha risposto senza titoli';

  @override
  String get source_problem_browser => 'Richiede una verifica nel browser';

  @override
  String get source_problem_refused => 'Il sito ha rifiutato la richiesta';

  @override
  String get source_problem_busy => 'Troppe richieste: aspetta un po\'';

  @override
  String get source_problem_page_missing =>
      'Pagina non trovata: il sito potrebbe essersi spostato';

  @override
  String get source_problem_site_not_found => 'Indirizzo del sito non trovato';

  @override
  String get source_problem_no_connection => 'Connessione non riuscita';

  @override
  String get source_problem_site_down => 'Il sito ha problemi';

  @override
  String get source_problem_timed_out => 'Nessuna risposta in tempo';

  @override
  String get source_problem_extension => 'Errore nell\'estensione';

  @override
  String get source_check_open_web => 'Apri nella vista web';

  @override
  String get source_check_hide => 'Nascondi fonte';

  @override
  String source_hidden(String name) {
    return '$name è nascosta. Il filtro di Sfoglia la mostra di nuovo.';
  }

  @override
  String get sourceless_title => 'Titoli senza fonte';

  @override
  String get sourceless_none => 'Ogni titolo in libreria ha la sua fonte';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli',
      one: '1 titolo',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Installala';

  @override
  String get sourceless_installing => 'Installazione';

  @override
  String get missing_sources_title => 'La tua libreria è tornata';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga',
      one: '1 manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
      one: '1 anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count romanzi',
      one: '1 romanzo',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Per aprirsi hanno bisogno di $count fonti:',
      one: 'Per aprirsi hanno bisogno di una fonte:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Installa $count fonti',
      one: 'Installa 1 fonte',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Installazione $index di $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonti installate',
      one: '1 fonte installata',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Installa $name';
  }

  @override
  String extension_installed(String name) {
    return '$name installata';
  }

  @override
  String get open => 'Apri';

  @override
  String get later => 'Più tardi';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titoli hanno una fonte che nessuno dei tuoi repository offre. Si trovano in “Titoli senza fonte”.',
      one: '1 titolo ha una fonte che nessuno dei tuoi repository offre. Si trova in “Titoli senza fonte”.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first e $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second e $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titoli richiedono le loro fonti. Aggiungi i repository da cui provengono.',
      one: '1 titolo richiede la sua fonte. Aggiungi il repository da cui proviene.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count fonti.',
      one: 'Manca 1 fonte.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli non si aprono ancora.',
      one: '1 titolo non si apre ancora.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Cerca in tutte le fonti';

  @override
  String get discover => 'Scopri';

  @override
  String get filter_languages => 'Filtra lingue';

  @override
  String get own_files => 'I tuoi file';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'Su questo $_temp0';
  }

  @override
  String get shelf_this_season => 'Questa stagione';

  @override
  String get source_advice_browser =>
      'Aprila nella vista web, supera la verifica e riprova.';

  @override
  String site_check_title(String site) {
    return '$site vuole sapere che sei una persona';
  }

  @override
  String get site_check_advice =>
      'Supera il controllo una volta, poi questa pagina si carica da sola.';

  @override
  String get site_check_open => 'Apri il controllo';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titoli lo aspettano',
      one: '1 titolo lo aspetta',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Aprila nella vista web: potrebbe richiedere una verifica o l\'accesso.';

  @override
  String get source_advice_busy => 'Aspetta qualche minuto e riprova.';

  @override
  String get source_advice_page_missing =>
      'Controlla l\'indirizzo della fonte nelle sue impostazioni o aggiorna l\'estensione.';

  @override
  String get source_advice_site_not_found =>
      'Controlla la connessione e l\'indirizzo della fonte nelle sue impostazioni.';

  @override
  String get source_advice_no_connection =>
      'Controlla la connessione e riprova.';

  @override
  String get source_advice_site_down => 'Riprova più tardi.';

  @override
  String get source_advice_timed_out =>
      'Riprova, o aprila nella vista web per vedere se il sito è raggiungibile.';

  @override
  String get source_advice_extension =>
      'Cerca un aggiornamento dell\'estensione.';

  @override
  String source_scrambles_pages(String name) {
    return '$name rimescola le immagini delle pagine e richiede un passaggio che questa app non esegue';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'dati immagine',
      'zip': 'voce ZIP',
      'other': 'testo',
    });
    return '$name restituisce pagine che questa app non può ancora mostrare ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Il server estensioni ha risposto HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'Il server estensioni non ha inviato nulla (HTTP $status). Controlla che sia in esecuzione in Impostazioni > Sfoglia > Server estensioni.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Impossibile leggere la risposta del server estensioni (HTTP $status)';
  }

  @override
  String get episode_details => 'Dettagli episodio';

  @override
  String get web_episode_info => 'Titoli e immagini degli episodi dal web';

  @override
  String get web_episode_info_info =>
      'Anche i giorni di uscita, i segni filler e i voti. Invia il nome del titolo ad AniList e AniZip, e uno in cinese a Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'L\'episodio $number va in onda $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'L\'episodio $number va in onda oggi, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'L\'episodio $number va in onda domani, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Nuovo capitolo previsto intorno a $day';
  }

  @override
  String get chapter_expected_today => 'Nuovo capitolo previsto oggi';

  @override
  String get chapter_expected_tomorrow => 'Nuovo capitolo previsto domani';

  @override
  String next_release(String day) {
    return 'Prossima uscita: $day';
  }

  @override
  String get next_release_today => 'Prossima uscita: oggi';

  @override
  String get next_release_tomorrow => 'Prossima uscita: domani';

  @override
  String episode_expected(String day) {
    return 'Nuovo episodio previsto intorno a $day';
  }

  @override
  String get episode_expected_today => 'Nuovo episodio previsto oggi';

  @override
  String get episode_expected_tomorrow => 'Nuovo episodio previsto domani';

  @override
  String get blur_unwatched_pictures =>
      'Sfoca immagini degli episodi non visti';

  @override
  String get blur_unwatched_pictures_info => 'Quella del prossimo resta nitida';

  @override
  String get stall_title => 'Il caricamento è lento';

  @override
  String get no_internet => 'Senza Internet';

  @override
  String get lock_stream_ended => 'Lo streaming si è interrotto';

  @override
  String get lock_file_gone => 'Il file non c’è più';

  @override
  String get lock_sound_taken => 'Un’altra app ha preso l’audio';

  @override
  String try_server(String server) {
    return 'Prova $server';
  }

  @override
  String get keep_waiting => 'Continua ad aspettare';

  @override
  String get load_again => 'Ricarica';

  @override
  String get reader_translate_page => 'Traduci la pagina';

  @override
  String get reader_show_original => 'Mostra l’originale';

  @override
  String get reader_translating => 'Traduzione…';

  @override
  String get reader_reading_page => 'Lettura della pagina';

  @override
  String reader_words_unread(String name) {
    return '$name non è riuscito a leggere la pagina.';
  }

  @override
  String get reader_load_page_again => 'Ricarica questa pagina';

  @override
  String get reader_load_again_failed =>
      'Impossibile ricaricare questa pagina.';

  @override
  String get reader_go_to_page => 'Vai alla pagina';

  @override
  String get torrent_waiting => 'In attesa del torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peer',
      one: '1 peer',
      zero: 'Ancora nessun peer',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% scaricato';
  }

  @override
  String get torrent_no_peers => 'Nessun peer ha risposto per questo torrent';

  @override
  String get scrub_pictures => 'Anteprime durante lo scorrimento';

  @override
  String get scrub_pictures_info =>
      'Mostra il fotogramma fino a cui trascini sulla barra; carica un po\' di più dello streaming';

  @override
  String get skip_stream_ads => 'Salta le pubblicità negli stream';

  @override
  String get skip_stream_ads_info =>
      'Toglie le pubblicità inserite in un video, durante la riproduzione e il download';

  @override
  String subtitle_key_refused(String source) {
    return '$source: chiave rifiutata';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: limite raggiunto';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: nessuna risposta';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: non raggiungibile';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: richiesta rifiutata';
  }

  @override
  String get subtitle_broken => 'Impossibile aprire';

  @override
  String get subtitle_fragment => 'Solo poche righe';

  @override
  String get subtitle_other_language => 'In un\'altra lingua';

  @override
  String subtitle_loaded(String source) {
    return 'Sottotitolo caricato: $source';
  }

  @override
  String get cast => 'Trasmetti a una TV';

  @override
  String get cast_searching => 'Ricerca di TV…';

  @override
  String get cast_none_found =>
      'Nessun Chromecast o Google TV trovato. La TV deve essere sulla stessa rete Wi-Fi.';

  @override
  String get cast_local_network =>
      'Tabiyomi richiede anche che Rete locale sia attiva in Impostazioni.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Scegli una Apple TV o una TV AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Riproduci il video su $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Connessione a $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Riconnessione a $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Caricamento su $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'In riproduzione su $device';
  }

  @override
  String get cast_stop => 'Interrompi trasmissione';

  @override
  String get cast_volume => 'Volume TV';

  @override
  String get cast_torrent => 'I torrent non si possono riprodurre su una TV.';

  @override
  String get cast_separate_audio =>
      'Questo audio è un file separato, che una TV non può riprodurre insieme. Scegli l\'audio del video per trasmettere.';

  @override
  String cast_format(String device, String format) {
    return '$device non può riprodurre video $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device non può riprodurre audio $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Impossibile connettersi a $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device non è riuscito a riprodurre questo video';
  }

  @override
  String cast_lost(String device) {
    return 'Connessione con $device persa. Potrebbe essere ancora in riproduzione.';
  }

  @override
  String cast_ended(String device) {
    return 'Trasmissione a $device terminata';
  }

  @override
  String cast_sound_only(String device) {
    return '$device riproduce solo audio';
  }

  @override
  String get cast_no_network => 'Connettiti a una rete Wi-Fi per trasmettere';

  @override
  String get backup_copy_to_sync =>
      'Copia i backup automatici sul computer di sincronizzazione';

  @override
  String get backup_copy_never => 'Nessun backup ancora copiato';

  @override
  String backup_copy_last(String when, String size) {
    return 'Ultima copia: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'L\'ultimo backup era troppo grande per il computer di sincronizzazione (limite $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Aggiorna il computer di sincronizzazione per conservarvi i backup';

  @override
  String get backup_copy_needs_auto => 'I backup automatici sono disattivati';

  @override
  String get settings_needs_sync_computer =>
      'Compare dopo l\'associazione a un computer di sincronizzazione';

  @override
  String get settings_needs_paired =>
      'Compare quando questo dispositivo è associato';

  @override
  String get sync_backups_title => 'Sul computer di sincronizzazione';

  @override
  String get sync_backups_loading => 'Ricerca dei backup…';

  @override
  String get sync_backups_none => 'Ancora nessun backup lì';

  @override
  String get sync_backups_unreachable =>
      'Impossibile raggiungere il computer di sincronizzazione';

  @override
  String sync_backups_this_device(String name) {
    return '$name (questo dispositivo)';
  }

  @override
  String get sync_backups_downloading => 'Download del backup';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done di $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Impossibile scaricare il backup: $error';
  }

  @override
  String get sync_backups_gone =>
      'Quel backup non è più sul computer di sincronizzazione';

  @override
  String get device_sync_backups_section => 'Backup conservati qui';

  @override
  String get device_sync_backups_info =>
      'I dispositivi associati copiano qui il loro backup automatico più recente. Si conservano gli ultimi cinque di ogni dispositivo.';

  @override
  String get device_sync_backup_delete_title => 'Eliminare questo backup?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computer',
      'other': 'dispositivo',
    });
    return 'La copia del backup di $name ($when) viene rimossa da questo $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Avvisa dei nuovi capitoli';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Controlla qualche volta al giorno, quando $system lo consente, e invia una sola notifica silenziosa per nuovi capitoli ed episodi.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Le notifiche di Tabiyomi sono disattivate. Consentile nelle Impostazioni di $system, sotto Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'L\'aggiornamento app in background è disattivato nelle Impostazioni di iOS, quindi ad app chiusa non si cerca nulla.';

  @override
  String get notify_new_chapters_restricted =>
      'Android limita l\'uso della batteria di Tabiyomi, quindi ad app chiusa non si cerca nulla.';

  @override
  String get open_settings => 'Apri Impostazioni';

  @override
  String get turn_on => 'Attiva';

  @override
  String get not_now => 'Non ora';

  @override
  String get new_chapters_title => 'Nuovi capitoli';

  @override
  String get new_episodes_title => 'Nuovi episodi';

  @override
  String get new_chapters_and_episodes_title => 'Nuovi capitoli ed episodi';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count titoli',
      one: 'In 1 titolo',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications =>
      'Disattiva notifiche per questo titolo';

  @override
  String get unmute_title_notifications => 'Attiva notifiche per questo titolo';

  @override
  String tv_hidden_categories(String all) {
    return 'Tutti i titoli sono in una categoria nascosta.\nTieni premuto OK su “$all” per mostrarne una.';
  }

  @override
  String get tv_no_match => 'Nessun anime corrispondente';

  @override
  String tv_no_match_in(String category) {
    return 'Nessun anime corrispondente in “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'Nessun anime corrisponde ai filtri attuali.\nModificali con il pulsante accanto alla ricerca.';

  @override
  String get recently_added => 'Aggiunti di recente';

  @override
  String get tv_category_empty =>
      'Ancora nessun anime in questa categoria.\nAggiungi titoli dalla pagina dei dettagli di un titolo.';

  @override
  String tv_resume_at(String time) {
    return 'a $time';
  }

  @override
  String tv_new_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi',
      one: '$count nuovo',
    );
    return '$_temp0';
  }

  @override
  String get decoder_auto_hardware => 'Automatico (hardware)';

  @override
  String get decoder_software => 'Software (senza hardware)';

  @override
  String source_has_episode(String number) {
    return 'Ha l’episodio $number';
  }

  @override
  String get source_not_there => 'Non c’è';

  @override
  String get source_no_answer => 'Non ha risposto';

  @override
  String get source_playing_now => 'In riproduzione';

  @override
  String back_to_source(String source) {
    return 'Torna a $source';
  }

  @override
  String get no_other_source_installed => 'Nessun’altra fonte installata';

  @override
  String get auto_server => 'Cambia server da solo';

  @override
  String get auto_server_info => 'Dopo un errore o 20 secondi senza immagine';

  @override
  String player_trying_server(String server) {
    return 'Provo $server';
  }

  @override
  String get stream_stats => 'Dati del flusso';

  @override
  String get stream_stats_info =>
      'Dimensioni, codec, velocità e fotogrammi persi sul video';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s in anticipo';
  }

  @override
  String stats_dropped(int count) {
    return '$count persi';
  }

  @override
  String get mobile_data_quality => 'Qualità massima con dati mobili';

  @override
  String get mobile_data_as_given => 'Come la dà la fonte';

  @override
  String get frame_back => 'Fotogramma precedente';

  @override
  String get frame_forward => 'Fotogramma successivo';

  @override
  String get skip_mark_start => 'Inizia qui';

  @override
  String get skip_mark_end => 'Finisce qui';

  @override
  String skip_mark_at(String time) {
    return 'Immagine a $time';
  }

  @override
  String get skip_left_after => 'Video che resta dopo l’ending';

  @override
  String get frame => 'Fotogramma';

  @override
  String get unread_only => 'Solo non letti';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rimossi dagli Aggiornamenti',
      one: 'Rimosso dagli Aggiornamenti',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Non ancora controllato';

  @override
  String get checked_just_now => 'Controllato proprio ora';

  @override
  String checked_when(String when) {
    return 'Controllato: $when';
  }

  @override
  String get checked_yesterday => 'Controllato ieri';

  @override
  String n_failed(int count) {
    return '$count non riusciti';
  }

  @override
  String get check_now => 'Controlla ora';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episodi',
      'other': 'capitoli',
    });
    return 'Avvisami dei nuovi $_temp0';
  }

  @override
  String get install_the_source => 'Installa la fonte';

  @override
  String get change_source => 'Cambia fonte';

  @override
  String get source_not_installed => 'La fonte non è installata';

  @override
  String get show_original => 'Mostra originale';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown di $count';
  }

  @override
  String get description_not_loaded => 'Impossibile caricare la descrizione';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Riprova $count fonti',
      one: 'Riprova 1 fonte',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source non è installata';
  }

  @override
  String get no_downloads_hint =>
      'Qui compare ciò che scarichi per leggere o guardare offline.';

  @override
  String get delete_watched_downloads => 'Elimina ciò che è visto';

  @override
  String get delete_read_only_downloads => 'Elimina ciò che è letto';

  @override
  String done_of_total(String done, String total) {
    return '$done di $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Non configurato';

  @override
  String get not_synced_yet => 'Non ancora sincronizzato';

  @override
  String synced_with(String time, String host) {
    return '$time con $host';
  }

  @override
  String n_left(int count) {
    return '$count rimasti';
  }

  @override
  String n_today(int count) {
    return '$count oggi';
  }

  @override
  String get titles_tile => 'Titoli';

  @override
  String get remove_from_continue => 'Rimuovi da Continua';

  @override
  String get removed_from_continue => 'Rimosso da Continua';

  @override
  String get title_page => 'Pagina del titolo';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimuovi $count titoli',
      one: 'Rimuovi $count titolo',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Cerca in tutte le fonti $kind';
  }

  @override
  String get search_extensions => 'Cerca estensioni';

  @override
  String get reset_filters => 'Reimposta filtri';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine rimaste',
      one: '1 pagina rimasta',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilingue';

  @override
  String get speech_rules_none => 'Ancora nessuna regola';

  @override
  String get not_on_this_device => 'Non su questo dispositivo';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'La cartella “$folder” non è configurata qui. Aggiungi la cartella che la contiene e si aprirà.';
  }

  @override
  String get cannot_open_title => 'Impossibile aprire';

  @override
  String get book_cannot_open_title => 'Impossibile aprire questo libro';

  @override
  String get book_tab_look => 'Aspetto';

  @override
  String get book_tab_words => 'Parole';

  @override
  String get book_by_day => 'Di giorno';

  @override
  String get book_at_night => 'Di notte';

  @override
  String get book_all_books => 'Tutti i libri';

  @override
  String get book_this_book => 'Questo libro';

  @override
  String get book_own_look => 'Questo libro ha un aspetto proprio';

  @override
  String get book_use_all_books => 'Usa l\'aspetto di tutti i libri';

  @override
  String get book_font_add => 'Aggiungi un carattere';

  @override
  String get book_font_not_one => 'Quel file non è un carattere';

  @override
  String get book_font_remove_msg =>
      'Rimuovere questo carattere dall\'app? Il file di origine resta.';

  @override
  String get book_is_finished => 'Finito';

  @override
  String get books_finished => 'Libri finiti';

  @override
  String get book_mark_finished => 'Segna come finito';

  @override
  String get book_mark_not_finished => 'Segna come non finito';

  @override
  String get book_marked_finished => 'Segnato come finito';

  @override
  String get book_marked_not_finished => 'Segnato come non finito';

  @override
  String get book_search_again => 'Cerca di nuovo';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capitoli non sono scaricati',
      one: '1 capitolo non è scaricato',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capitoli non caricati',
      one: '1 capitolo non caricato',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Anche i libri';

  @override
  String get books_wifi_only => 'Libri solo con Wi-Fi';

  @override
  String get books_too_summary => 'I file dei tuoi libri locali (EPUB e testo)';

  @override
  String books_in_storage(int count, String size) {
    return '$count file · $size; gli altri dispositivi ne scaricano uno quando lo apri';
  }

  @override
  String get books_title => 'Libri nel tuo spazio';

  @override
  String get books_none => 'Nessun libro nel tuo spazio';

  @override
  String books_fetch_all(int count) {
    return 'Scarica tutto ($count)';
  }

  @override
  String get books_fetch => 'Scarica';

  @override
  String books_fetching(int done, int total) {
    return 'Scaricamento $done di $total';
  }

  @override
  String get books_remove => 'Rimuovi dallo spazio';

  @override
  String get books_remove_message =>
      'Viene rimosso dal tuo spazio. I file sui dispositivi restano.';

  @override
  String get books_keep_title => 'Anche nel tuo spazio';

  @override
  String books_keep_message(String name) {
    return '“$name” resta nel tuo spazio. Rimuoverlo anche da lì?';
  }

  @override
  String get books_keep => 'Lascialo lì';

  @override
  String get books_not_in_library => 'Non è nella tua libreria';

  @override
  String get book_in_storage_badge => 'Nel tuo spazio';

  @override
  String get book_in_storage =>
      'Non è su questo dispositivo. Aprendolo viene scaricato dal tuo spazio.';

  @override
  String get drive_summary => 'Accedi con Google';

  @override
  String get drive_sign_in_again => 'Accedi di nuovo';

  @override
  String get drive_signed_out =>
      'Google non accetta più questo accesso. Accedi di nuovo.';

  @override
  String get drive_busy => 'Google chiede di rallentare. Riprova tra poco.';

  @override
  String get drive_not_signed_in => 'L’accesso non è stato completato';

  @override
  String get drive_waiting => 'Completa l’accesso nel browser, poi torna qui.';

  @override
  String get drive_done_page =>
      'Accesso eseguito. Puoi chiudere questa pagina.';

  @override
  String place_on_device(String place, String device) {
    return '$place sul tuo $device';
  }

  @override
  String place_on_other(String place) {
    return '$place sull’altro tuo dispositivo';
  }

  @override
  String get place_go => 'Vai lì';

  @override
  String place_back(String place) {
    return 'Torna a $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count file · $size';
  }

  @override
  String get book_dictionary_ja => 'Dizionario per il giapponese';

  @override
  String get dictionary_other_languages => 'Altri';

  @override
  String dictionary_own_about(String size) {
    return 'Tuo · offline · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Tuo · frequenza delle parole · $size';
  }

  @override
  String get dictionary_add => 'Aggiungi un dizionario';

  @override
  String get dictionary_add_about => 'Un file Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Aggiunta in corso… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name aggiunto';
  }

  @override
  String dictionary_removed(String name) {
    return '$name rimosso';
  }

  @override
  String get dictionary_not_zip => 'Non è un file .zip.';

  @override
  String get dictionary_no_index =>
      'Non è un dizionario Yomitan: manca index.json.';

  @override
  String get dictionary_format => 'Questo formato Yomitan non è supportato.';

  @override
  String get dictionary_empty =>
      'Questo dizionario non ha parole né frequenze.';

  @override
  String get dictionary_broken => 'Il file è danneggiato.';

  @override
  String get dictionary_not_added => 'Impossibile aggiungere il dizionario.';

  @override
  String get dictionary_anki_deck => 'Mazzo Anki';

  @override
  String get dictionary_ranks => 'Quanto è comune una parola';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Cerca una parola';

  @override
  String get dictionary_recent => 'Cercate di recente';

  @override
  String get dictionary_recent_none => 'Le parole che cerchi compaiono qui';

  @override
  String get dictionary_cleared => 'Elenco svuotato';

  @override
  String get download_limits => 'Limiti';

  @override
  String get download_room => 'Spazio per i download';

  @override
  String get download_room_desc =>
      'Il download anticipato e automatico si ferma qui';

  @override
  String get download_hours_only => 'Solo in certe ore';

  @override
  String get download_hours_only_desc =>
      'Ciò che va in coda da solo le aspetta; ciò che avvii tu parte subito';

  @override
  String get download_hours_from => 'Dalle';

  @override
  String get download_hours_to => 'Alle';

  @override
  String get waiting_for_room => 'In attesa di spazio';

  @override
  String waiting_until(String time) {
    return 'In attesa fino alle $time';
  }

  @override
  String get download_room_full => 'I download sono al limite';

  @override
  String download_room_full_ask(String size) {
    return 'Occupano $size o più. Scaricare comunque?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attendono',
      one: '1 attende',
    );
    return 'I download hanno raggiunto $size. $_temp0 spazio.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attendono',
      one: '1 attende',
    );
    return 'Ciò che va in coda da solo parte dalle $from alle $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Alza il limite';

  @override
  String get download_now => 'Scarica ora';

  @override
  String get tracker_volumes => 'Volumi';

  @override
  String get bangumi_token => 'Token di accesso';

  @override
  String get bangumi_token_how =>
      'Crea un token di accesso sulla pagina di Bangumi, copialo e incollalo qui. Scade al massimo dopo un anno.';

  @override
  String get bangumi_token_open => 'Apri la pagina dei token di Bangumi';

  @override
  String get bangumi_token_refused => 'Bangumi non ha accettato questo token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Il tuo token Bangumi scade tra $days giorni',
      one: 'Il tuo token Bangumi scade tra 1 giorno',
      zero: 'Il tuo token Bangumi scade oggi',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Nuovo token';

  @override
  String tracker_dropped_at(int number) {
    return 'Abbandonato al $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episodio $number contato';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Capitolo $number contato';
  }

  @override
  String get tracker_nothing_to_count => 'Già contato fino alla fine';

  @override
  String get danmaku_find => 'Cerca danmaku';

  @override
  String get danmaku_other_sites => 'Altri siti';

  @override
  String danmaku_comments_count(String count) {
    return '$count commenti';
  }

  @override
  String get danmaku_from_source => 'Dalla fonte';

  @override
  String get danmaku_from_other_sites => 'Danmaku da altri siti';

  @override
  String get danmaku_searching => 'Ricerca in corso';

  @override
  String get danmaku_not_there => 'Non c’è';

  @override
  String get danmaku_choose => 'Scegli';

  @override
  String get danmaku_use_it => 'Usalo';

  @override
  String danmaku_no_answer(String site) {
    return '$site non ha risposto';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Dura $theirs, questo video $ours';
  }

  @override
  String get danmaku_unsure_season => 'Non sicuro: forse un’altra stagione';

  @override
  String danmaku_unsure_name(String name) {
    return 'Non sicuro: trovato come $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show c’è, ma non questo episodio';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Questo video dura $length';
  }

  @override
  String get danmaku_choose_show => 'scegli la serie';

  @override
  String get danmaku_choose_episode => 'scegli l’episodio';

  @override
  String get danmaku_choice_stays =>
      'La scelta resta per questa serie, gli episodi successivi seguono da soli.';

  @override
  String get danmaku_search_again => 'Cerca di nuovo da sé';

  @override
  String next_in(int seconds) {
    return 'Prossimo tra $seconds s';
  }
}
