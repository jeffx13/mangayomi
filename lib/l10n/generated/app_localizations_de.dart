// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get library => 'Bibliothek';

  @override
  String get updates => 'Aktualisierungen';

  @override
  String get history => 'Verlauf';

  @override
  String get browse => 'Durchsuchen';

  @override
  String get more => 'Mehr';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'Zufälligen Eintrag öffnen';

  @override
  String get import => 'Importieren';

  @override
  String get filter => 'Filter';

  @override
  String get ignore_filters => 'Filter ignorieren';

  @override
  String get downloaded => 'Heruntergeladen';

  @override
  String get unread => 'Ungelesen';

  @override
  String get unwatched => 'Nicht angeschaut';

  @override
  String get started => 'Begonnen';

  @override
  String get bookmarked => 'Markiert';

  @override
  String get sort => 'Sortieren';

  @override
  String get alphabetically => 'Alphabetisch';

  @override
  String get last_read => 'Zuletzt gelesen';

  @override
  String get last_watched => 'Zuletzt angeschaut';

  @override
  String get last_update_check => 'Letzte Aktualisierungsprüfung';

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
          'Du löschst alle $count $entryTypePlural dieses ${mediaType}s aus deiner Bibliothek.',
      one:
          'Du löschst das einzige $entryType dieses ${mediaType}s aus deiner Bibliothek.',
    );
    return '$_temp0\nDadurch wird auch der ganze $mediaType aus deiner Bibliothek entfernt.\n\nHinweis: Die Dateien selbst werden nicht gelöscht.';
  }

  @override
  String get chapter => 'Kapitel';

  @override
  String get episode => 'Episode';

  @override
  String get unread_count => 'Ungelesene Anzahl';

  @override
  String get unwatched_count => 'Ungesehene Anzahl';

  @override
  String get latest_chapter => 'Letztes Kapitel';

  @override
  String get latest_episode => 'Letzte Episode';

  @override
  String get date_added => 'Hinzugefügt am';

  @override
  String get display => 'Anzeige';

  @override
  String get display_mode => 'Anzeigemodus';

  @override
  String get compact_grid => 'Kompaktes Gitter';

  @override
  String get compression_level => 'Kompressionsstufe';

  @override
  String compression_info(Object level) {
    return 'Je höher die Kompression, desto weniger Platz nimmt die Backup-Datei ein, benötigt aber mehr CPU. Standard: $level';
  }

  @override
  String get comfortable_grid => 'Bequemes Gitter';

  @override
  String get cover_only_grid => 'Nur-Cover-Gitter';

  @override
  String get list => 'Liste';

  @override
  String get badges => 'Abzeichen';

  @override
  String get downloaded_chapters => 'Heruntergeladene Kapitel';

  @override
  String get downloaded_episodes => 'Heruntergeladene Episoden';

  @override
  String get language => 'Sprache';

  @override
  String get local_source => 'Lokale Quelle';

  @override
  String get tabs => 'Tabs';

  @override
  String get show_category_tabs => 'Kategorietabs anzeigen';

  @override
  String get show_numbers_of_items => 'Artikelanzahl anzeigen';

  @override
  String get other => 'Andere';

  @override
  String get show_continue_reading_buttons => 'Weiterlesen-Buttons anzeigen';

  @override
  String get show_continue_watching_buttons => 'Weiterschauen-Buttons anzeigen';

  @override
  String get empty_library => 'Leere Bibliothek';

  @override
  String get search => 'Suche';

  @override
  String get no_recent_updates => 'Keine kürzlichen Aktualisierungen';

  @override
  String get remove_everything => 'Alles entfernen';

  @override
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'Das wird das Lesedatum dieses Kapitels entfernen. Bist du dir sicher?';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get remove => 'Entfernen';

  @override
  String get last_used => 'Zuletzt verwendet';

  @override
  String get pinned => 'Fixiert';

  @override
  String get sources => 'Quellen';

  @override
  String get install => 'Installieren';

  @override
  String get update => 'Aktualisieren';

  @override
  String get latest => 'Neueste';

  @override
  String get extensions => 'Erweiterungen';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'Migrieren';

  @override
  String get mass_migration_title => 'Massenmigration';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'Vorschau';

  @override
  String get mass_migration_destination_source => 'Zielquelle';

  @override
  String get mass_migration_no_library_items =>
      'Keine Bibliothekseinträge für die Massenmigration verfügbar.';

  @override
  String get mass_migration_no_destination_sources =>
      'Keine installierten Zielquellen verfügbar.';

  @override
  String get mass_migration_installed => 'Installiert';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Zielquelle auswählen';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Suche Übereinstimmungen in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Verarbeite Eintrag $current von $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Warte 2 Sekunden vor dem nächsten Eintrag...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Warte 2 Sekunden vor der nächsten Migration...';

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Bisher übereinstimmend: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Keine Übereinstimmung: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Übereinstimmungen für $source überprüfen';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Gefundene Übereinstimmungen: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Keine Übereinstimmungen: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Zur Migration ausgewählt: $count';
  }

  @override
  String get mass_migration_finish_review => 'Überprüfung abschließen';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Ausgewählte Einträge migrieren ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Ausgewählte Einträge nach $source migrieren';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Keine Einträge zur Migration ausgewählt.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migriere Eintrag $current von $total';
  }

  @override
  String get mass_migration_complete => 'Massenmigration abgeschlossen';

  @override
  String get mass_migration_complete_success_message =>
      'Alle ausgewählten Einträge wurden erfolgreich verarbeitet.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migration abgeschlossen, aber einige Einträge erfordern manuelle Aufmerksamkeit.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Verarbeitet';

  @override
  String get mass_migration_matched => 'Übereinstimmend';

  @override
  String get mass_migration_migrated => 'Migriert';

  @override
  String get mass_migration_skipped => 'Übersprungen';

  @override
  String get mass_migration_failed => 'Fehlgeschlagen';

  @override
  String get mass_migration_failed_items => 'Fehlgeschlagene Einträge';

  @override
  String get mass_migration_exit => 'Massenmigration verlassen';

  @override
  String get mass_migration_no_destination_match =>
      'Keine Ziel-Übereinstimmung gefunden';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'Abfrage: $query';
  }

  @override
  String get mass_migration_skip => 'Überspringen';

  @override
  String get mass_migration_loading => 'Lade...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'Anderes Ergebnis wählen';

  @override
  String get mass_migration_source_chapters => 'Quellkapitel';

  @override
  String get mass_migration_destination_chapters => 'Zielkapitel';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel',
      one: '1 Kapitel',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellkapitel',
      one: '1 Quellkapitel',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zielkapitel',
      one: '1 Zielkapitel',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'Keine Kapitel gefunden.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Und $count weitere...';
  }

  @override
  String get mass_migration_unknown_title => 'Unbekannter Titel';

  @override
  String get mass_migration_unknown_match => 'Unbekannte Übereinstimmung';

  @override
  String get mass_migration_unknown_source => 'Unbekannte Quelle';

  @override
  String get mass_migration_unknown_chapter => 'Unbekanntes Kapitel';

  @override
  String get migrate_confirm => 'Zu einer anderen Erweiterung migrieren';

  @override
  String get clean_database => 'Datenbank säubern';

  @override
  String cleaned_database(num x) {
    return 'Datenbank wurde gesäubert! $x Einträge gelöscht';
  }

  @override
  String get clean_database_desc =>
      'Diese Aktion löscht alle Einträge, die nicht im Bibliothek sind!';

  @override
  String get incognito_mode => 'Inkognito-Modus';

  @override
  String get incognito_mode_description => 'Pausiert den Leseverlauf';

  @override
  String get downloaded_only => 'Nur heruntergeladene';

  @override
  String get downloaded_only_description =>
      'Nur heruntergeladene Einträge in deiner Bibliothek anzeigen';

  @override
  String get download_queue => 'Download-Warteschlange';

  @override
  String get categories => 'Kategorien';

  @override
  String get statistics => 'Statistiken';

  @override
  String get settings => 'Einstellungen';

  @override
  String get about => 'Über';

  @override
  String get open_source_licenses => 'Open-Source-Lizenzen';

  @override
  String get open_source_licenses_subtitle =>
      'Die Pakete, mit denen Mangayomi erstellt wurde, und ihre Lizenzen';

  @override
  String get open_source_licenses_empty =>
      'Es sind keine Lizenzinformationen verfügbar.';

  @override
  String get help => 'Hilfe';

  @override
  String get no_downloads => 'Keine Downloads';

  @override
  String get edit_categories => 'Kategorien bearbeiten';

  @override
  String get add => 'Hinzufügen';

  @override
  String get add_category => 'Kategorie hinzufügen';

  @override
  String get name => 'Name';

  @override
  String label_value(Object label, Object value) {
    return '$label: $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      'Eine Kategorie mit diesem Namen existiert bereits!';

  @override
  String get delete_category => 'Kategorie löschen';

  @override
  String delete_category_msg(Object name) {
    return 'Möchtest du die Kategorie $name wirklich löschen?';
  }

  @override
  String get rename_category => 'Kategorie umbenennen';

  @override
  String get general => 'Allgemein';

  @override
  String get app_language => 'App-Sprache';

  @override
  String get default_subtitle_language => 'Standard Untertitel-Sprache';

  @override
  String get appearance => 'Aussehen';

  @override
  String get theme => 'Thema';

  @override
  String get dark_mode => 'Dunkler Modus';

  @override
  String get follow_system_theme => 'System Hell/Dunkel-Modus folgen';

  @override
  String get on => 'An';

  @override
  String get off => 'Aus';

  @override
  String get pure_black_dark_mode => 'Rein schwarzer Dunkler Modus';

  @override
  String get tint_surfaces_with_palette =>
      'Oberflächen mit der Palette einfärben';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Färbt Hintergründe, Karten und Leisten mit der gewählten Palette ein, wie früher. Aus bleiben sie neutral und die Palette färbt nur die Akzentfarbe.';

  @override
  String get timestamp => 'Zeitstempel';

  @override
  String get relative_timestamp => 'Relativer Zeitstempel';

  @override
  String get relative_timestamp_short => 'Kurz (Heute, Gestern)';

  @override
  String get relative_timestamp_long => 'Lang (Kurz+, vor n Tagen)';

  @override
  String get date_format => 'Datumsformat';

  @override
  String get reader => 'Reader';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get reader_subtitle => 'Lesemodus, Anzeige, Navigation';

  @override
  String get default_reading_mode => 'Standard-Lesemodus';

  @override
  String get reading_mode_vertical => 'Vertikal';

  @override
  String get reading_mode_left_to_right => 'Links nach Rechts';

  @override
  String get reading_mode_right_to_left => 'Rechts nach Links';

  @override
  String get reading_mode_vertical_continuous => 'Vertikal kontinuierlich';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Doppel-Tipp-Animationsgeschwindigkeit';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Schnell';

  @override
  String get no_animation => 'Keine Animation';

  @override
  String get animate_page_transitions => 'Seitenübergänge animieren';

  @override
  String get crop_borders => 'Ränder beschneiden';

  @override
  String get downloads => 'Downloads';

  @override
  String get download_location => 'Download-Ort';

  @override
  String get custom_location => 'Benutzerdefinierter Ort';

  @override
  String get only_on_wifi => 'Nur über WLAN';

  @override
  String get save_as_cbz_archive => 'Als CBZ-Archiv speichern';

  @override
  String get delete_download_after_reading => 'Download nach dem Lesen löschen';

  @override
  String get delete_after_reading_slot => 'Welches Kapitel löschen';

  @override
  String get delete_after_reading_last => 'Das gerade gelesene Kapitel';

  @override
  String delete_after_reading_nth(int n) {
    return '$n Kapitel zurück';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Wenn Sie einige gelesene Kapitel behalten, können Sie sie auch offline wieder öffnen.';

  @override
  String get delete_bookmarked_after_reading =>
      'Auch Kapitel mit Lesezeichen löschen';

  @override
  String get auto_download => 'Automatischer Download';

  @override
  String get download_new_chapters => 'Neue Kapitel herunterladen';

  @override
  String get download_new_chapters_subtitle =>
      'Nach einer Bibliotheksaktualisierung werden die neuen ungelesenen Kapitel von Serien aus der Bibliothek zum Download vorgemerkt.';

  @override
  String get download_new_chapters_included => 'Nur diese Kategorien';

  @override
  String get download_new_chapters_excluded => 'Außer diesen Kategorien';

  @override
  String get download_new_chapters_all_categories => 'Alle Kategorien';

  @override
  String get download_ahead => 'Beim Lesen vorausladen';

  @override
  String get download_ahead_subtitle =>
      'Beim Lesen eines heruntergeladenen Kapitels einer Serie aus der Bibliothek werden die nächsten ungelesenen Kapitel heruntergeladen.';

  @override
  String download_ahead_count(int n) {
    return 'Nächste $n Kapitel';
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
  String get concurrent_downloads => 'Gleichzeitige Downloads';

  @override
  String get only_include_pinned_sources => 'Nur fixierte Quellen einbeziehen';

  @override
  String get nsfw_sources => 'NSFW (+18) Quellen';

  @override
  String get nsfw_sources_show => 'In Quellen- und Erweiterungslisten anzeigen';

  @override
  String get nsfw_sources_info =>
      'Dies verhindert nicht, dass inoffizielle oder möglicherweise falsch gekennzeichnete Erweiterungen NSFW (18+) Inhalte in der App anzeigen';

  @override
  String get version => 'Version';

  @override
  String get check_for_update => 'Auf Aktualisierung prüfen';

  @override
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'Protokollierung aktivieren';

  @override
  String get share_app_logs => 'App-Protokolle teilen';

  @override
  String get no_app_logs => 'Keine log.txt Datei verfügbar!';

  @override
  String get failed => 'Fehlgeschlagen!';

  @override
  String n_days_ago(Object days) {
    return 'Vor $days Tagen';
  }

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get a_week_ago => 'Vor einer Woche';

  @override
  String get next_week => 'Nächste Woche';

  @override
  String get add_to_library => 'Zur Bibliothek hinzufügen';

  @override
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get ongoing => 'Laufend';

  @override
  String get on_hiatus => 'In Pause';

  @override
  String get canceled => 'Abgebrochen';

  @override
  String get publishing_finished => 'Veröffentlichung abgeschlossen';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get error => 'Fehler';

  @override
  String error_with_message(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get no_pages_available => 'Fehler: keine Seiten verfügbar';

  @override
  String get set_categories => 'Kategorien festlegen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get in_library => 'In der Bibliothek';

  @override
  String get filter_scanlator_groups => 'Scanlator-Gruppen filtern';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get by_chapter_number => 'Nach Kapitelnummer';

  @override
  String get by_episode_number => 'Nach Episodennummer';

  @override
  String get by_upload_date => 'Nach Upload-Datum';

  @override
  String get source_title => 'Quellentitel';

  @override
  String get create_extension => 'Erweiterung erstellen';

  @override
  String get developer_mode => 'Entwicklermodus';

  @override
  String get developer_mode_subtitle =>
      'Entwicklerwerkzeuge für Erweiterungen anzeigen (Erweiterung erstellen, Code bearbeiten)';

  @override
  String get choose_extension_language => 'Sprache der Erweiterung wählen';

  @override
  String get lang => 'Sprache';

  @override
  String get base_url => 'Basis-URL';

  @override
  String get api_url_optional => 'API-URL (optional)';

  @override
  String get icon_url => 'Icon-URL';

  @override
  String get source_icon_url => 'Quell-Icon-URL';

  @override
  String get notes => 'Hinweise';

  @override
  String get extension_name_example => 'z. B.: meinAnime';

  @override
  String get language_code_example => 'z. B.: de';

  @override
  String get base_url_example => 'z. B.: https://beispiel.de';

  @override
  String get api_url_example => 'z. B.: https://api.beispiel.de';

  @override
  String get extension_notes_example =>
      'z. B.: Diese Erweiterung erfordert eine Anmeldung';

  @override
  String get type => 'Typ';

  @override
  String get target => 'Ziel';

  @override
  String get source_type_single => 'einzeln';

  @override
  String get source_type_multi => 'mehrfach';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'LNReader kompiliertes JS';

  @override
  String get source_created_successfully => 'Quelle erfolgreich erstellt';

  @override
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'Quelle existiert bereits';

  @override
  String get error_when_creating_source => 'Fehler beim Erstellen der Quelle';

  @override
  String get error_when_updating_source => 'Error when updating source';

  @override
  String get cookies_deleted => 'Cookies gelöscht!';

  @override
  String get delete_all_cookies => 'Alle Cookies löschen';

  @override
  String get chapter_number => 'Kapitelnummer';

  @override
  String get episode_number => 'Episodennummer';

  @override
  String get share => 'Teilen';

  @override
  String n_chapters(num n) {
    return '$n Kapitel';
  }

  @override
  String missing_chapters(num count) {
    return '$count fehlende Kapitel';
  }

  @override
  String get no_description => 'Keine Beschreibung';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get read => 'Lesen';

  @override
  String get watch => 'Anschauen';

  @override
  String get popular => 'Beliebt';

  @override
  String get open_in_browser => 'Im Browser öffnen';

  @override
  String get clear_cookie => 'Cookie löschen';

  @override
  String get show_page_number => 'Seitenzahl anzeigen';

  @override
  String get from_library => 'Aus der Bibliothek';

  @override
  String get downloaded_chapter => 'Heruntergeladenes Kapitel';

  @override
  String page(Object page) {
    return 'Seite $page';
  }

  @override
  String get global_search => 'Globale Suche';

  @override
  String get color_blend_level => 'Farbmischungsstufe';

  @override
  String current(Object char) {
    return 'Aktuell $char';
  }

  @override
  String finished(Object char) {
    return 'Fertig $char';
  }

  @override
  String next(Object char) {
    return 'Nächste $char';
  }

  @override
  String previous(Object char) {
    return 'Vorherige $char';
  }

  @override
  String get no_result => 'Kein Ergebnis';

  @override
  String get send => 'Senden';

  @override
  String get delete => 'Löschen';

  @override
  String get start_downloading => 'Jetzt mit dem Herunterladen beginnen';

  @override
  String get retry => 'Erneut versuchen';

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
  String get add_chapters => 'Kapitel hinzufügen';

  @override
  String get delete_chapters => 'Kapitel löschen?';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'Standard';

  @override
  String get total_chapters => 'Gesamtkapitel';

  @override
  String get total_episodes => 'Gesamtepisoden';

  @override
  String get import_local_file => 'Lokale Datei importieren';

  @override
  String get import_files => 'Dateien';

  @override
  String get split_epub_chapters => 'In Kapitel aufteilen';

  @override
  String get split_epub_chapters_description =>
      'Jedes EPUB-Kapitel als separaten Eintrag importieren';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'Kürzlich nichts gelesen';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

  @override
  String get status => 'Status';

  @override
  String get not_started => 'Nicht begonnen';

  @override
  String get score => 'Bewertung';

  @override
  String get start_date => 'Startdatum';

  @override
  String get finish_date => 'Enddatum';

  @override
  String get reading => 'Lesend';

  @override
  String get on_hold => 'In Warteschleife';

  @override
  String get dropped => 'Abgebrochen';

  @override
  String get plan_to_read => 'Geplant zu lesen';

  @override
  String get re_reading => 'Wiederlesen';

  @override
  String get chapters => 'Kapitel';

  @override
  String get add_tracker => 'Tracker hinzufügen';

  @override
  String get one_tracker => '1 Tracker';

  @override
  String n_tracker(Object n) {
    return '$n Tracker';
  }

  @override
  String get tracking => 'Tracking';

  @override
  String get syncing => 'Synchronisierung';

  @override
  String get sync_logged => 'Login erfolgreich!';

  @override
  String get syncing_subtitle =>
      'Synchronisiere deinen Fortschritt über deine Geräte mithilfe eines selbstgehosteten Servers.';

  @override
  String get last_sync => 'Letzte Synchronisierung um: ';

  @override
  String get sync_login_browser => 'Im Browser anmelden';

  @override
  String get sync_server => 'Sync Server IP Adresse / Domain';

  @override
  String get sync_starting => 'Sync gestartet...';

  @override
  String get sync_finished => 'Sync erfolgreich abgeschlossen!';

  @override
  String get sync_failed => 'Sync fehlgeschlagen!';

  @override
  String get sync_restore_in_progress =>
      'Synchronisierung übersprungen – Wiederherstellung läuft';

  @override
  String sync_progress_percent(Object percent) {
    return 'Synchronisierung… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Synchronisierung…';

  @override
  String get sync_button_sync => 'Jetzt synchronisieren';

  @override
  String get sync_button_upload => 'Nur hochladen';

  @override
  String get sync_button_upload_info =>
      'Dieser Vorgang ersetzt die Remote-Daten vollständig durch die lokalen Daten!';

  @override
  String get sync_button_download => 'Nur herunterladen';

  @override
  String get sync_button_download_info =>
      'Dieser Vorgang ersetzt die lokalen Daten vollständig durch die Remote-Daten!';

  @override
  String get sync_status_not_configured => 'Nicht verbunden';

  @override
  String get sync_status_checking => 'Verbindung wird überprüft...';

  @override
  String get sync_status_connected => 'Verbunden';

  @override
  String get sync_status_unauthorized =>
      'Sitzung abgelaufen, bitte erneut anmelden';

  @override
  String get sync_status_unreachable => 'Server nicht erreichbar';

  @override
  String get sync_section_general => 'Allgemein';

  @override
  String get sync_on => 'Sync aktivieren';

  @override
  String get sync_auto => 'Auto Sync';

  @override
  String get sync_auto_warning =>
      'Auto Sync ist derzeit ein experimentelles Feature!';

  @override
  String get sync_auto_off => 'Aus';

  @override
  String get sync_auto_5_minutes => 'Alle 5 Minuten';

  @override
  String get sync_auto_10_minutes => 'Alle 10 Minuten';

  @override
  String get sync_auto_30_minutes => 'Alle 30 Minuten';

  @override
  String get sync_auto_1_hour => 'Jede Stunde';

  @override
  String get sync_auto_3_hours => 'Alle 3 Stunden';

  @override
  String get sync_auto_6_hours => 'Alle 6 Stunden';

  @override
  String get sync_auto_12_hours => 'Alle 12 Stunden';

  @override
  String get dialog_confirm => 'Fortfahren';

  @override
  String get description => 'Beschreibung';

  @override
  String get reorder_navigation => 'Navigation anpassen';

  @override
  String get reorder_navigation_description =>
      'Du kannst die Anordnung und Sichbarheit der Navigation für dich selber anpassen.';

  @override
  String get floating_navigation_bar => 'Schwebende Navigationsleiste';

  @override
  String get floating_navigation_bar_description =>
      'Eine schwebende Kapsel statt der fest angedockten Navigationsleiste.';

  @override
  String get show_updates_badge =>
      'Badge auf dem Aktualisierungen-Symbol anzeigen';

  @override
  String get show_updates_badge_description =>
      'Zählt die Kapitel, die seit dem letzten Öffnen von Aktualisierungen gefunden wurden.';

  @override
  String get full_screen_player => 'Vollbildmodus aktivieren';

  @override
  String get full_screen_player_info =>
      'Vollbildmodus in Videos automatisch aktivieren.';

  @override
  String episode_progress(Object n) {
    return 'Fortschritt: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n Episoden';
  }

  @override
  String missing_episodes(num count) {
    return '$count fehlende Episoden';
  }

  @override
  String get manga_sources => 'Manga-Quellen';

  @override
  String get anime_sources => 'Anime-Quellen';

  @override
  String get novel_sources => 'Novel-Quellen';

  @override
  String get anime_extensions => 'Anime-Erweiterungen';

  @override
  String get manga_extensions => 'Manga-Erweiterungen';

  @override
  String get novel_extensions => 'Novel-Erweiterungen';

  @override
  String get extension_settings => 'Erweiterungseinstellungen';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'Du hast noch keine Kategorien';

  @override
  String get watching => 'Am Schauen';

  @override
  String get plan_to_watch => 'Plan zu schauen';

  @override
  String get re_watching => 'Erneutes Schauen';

  @override
  String get episodes => 'Episoden';

  @override
  String get download => 'Herunterladen';

  @override
  String get new_update_available => 'Neue Aktualisierung verfügbar';

  @override
  String get searching_for_updates => 'Suche nach Aktualisierungen...';

  @override
  String get no_new_updates_available =>
      'Keine neuen Aktualisierungen verfügbar';

  @override
  String get uninstall => 'Deinstallieren';

  @override
  String uninstall_extension(Object ext) {
    return 'Erweiterung $ext deinstallieren?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Doppeltippen, um alle $type zu durchsuchen';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Suchtipp für Doppeltippen anzeigen';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Einen Tooltip auf den Reitern Manga/Anime/Roman anzeigen, der erklärt, dass ein Doppeltippen die globale Suche öffnet.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" ist bereits über $source in Ihrer Bibliothek.';
  }

  @override
  String get add_anyway => 'Trotzdem hinzufügen';

  @override
  String get extension_detail => 'Erweiterungsdetail';

  @override
  String get scale_type => 'Skalierungstyp';

  @override
  String get scale_type_fit_screen => 'An Bildschirm anpassen';

  @override
  String get scale_type_stretch => 'Strecken';

  @override
  String get scale_type_fit_width => 'Breite anpassen';

  @override
  String get scale_type_fit_height => 'Höhe anpassen';

  @override
  String get scale_type_original_size => 'Originalgröße';

  @override
  String get scale_type_smart_fit => 'Intelligente Anpassung';

  @override
  String get page_preload_amount => 'Seitenvorlademenge';

  @override
  String get page_preload_amount_subtitle =>
      'Die Anzahl der Seiten, die beim Lesen vorgeladen werden. Höhere Werte resultieren in einem flüssigeren Leseerlebnis, verbrauchen jedoch mehr Speicherplatz und Netzwerkressourcen.';

  @override
  String get image_loading_error => 'Dieses Bild konnte nicht geladen werden';

  @override
  String get add_episodes => 'Episoden hinzufügen';

  @override
  String get video_quality => 'Qualität';

  @override
  String get video_subtitle => 'Untertitel';

  @override
  String get check_for_extension_updates => 'Nach Erweiterungsupdates suchen';

  @override
  String get auto_extensions_updates =>
      'Erweiterungen automatisch aktualisieren';

  @override
  String get auto_extensions_updates_subtitle =>
      'Aktualisiert die Erweiterung automatisch, wenn eine neue Version verfügbar ist.';

  @override
  String get check_for_app_updates => 'Beim Start nach App-Updates suchen';

  @override
  String get reading_mode => 'Lesemodus';

  @override
  String get custom_filter => 'Benutzerdefinierter Filter';

  @override
  String get background_color => 'Hintergrundfarbe';

  @override
  String get white => 'Weiß';

  @override
  String get black => 'Schwarz';

  @override
  String get grey => 'Grau';

  @override
  String get automaic => 'Automatisch';

  @override
  String get load_more => 'Mehr laden';

  @override
  String get cancel_all_for_this_series => 'Alle für diese Serie abbrechen';

  @override
  String get move_to_top => 'Nach oben verschieben';

  @override
  String get move_series_to_top => 'Serie nach oben verschieben';

  @override
  String get move_to_bottom => 'Nach unten verschieben';

  @override
  String get move_series_to_bottom => 'Serie nach unten verschieben';

  @override
  String get login => 'Anmelden';

  @override
  String login_into(Object tracker) {
    return 'Anmelden bei $tracker';
  }

  @override
  String get email_adress => 'E-Mail-Adresse';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

  @override
  String get password => 'Passwort';

  @override
  String log_out_from(Object tracker) {
    return 'Abmelden von $tracker?';
  }

  @override
  String get log_out => 'Abmelden';

  @override
  String get update_pending => 'Aktualisierung ausstehend';

  @override
  String get update_all => 'Alle aktualisieren';

  @override
  String get backup_and_restore => 'Sichern und Wiederherstellen';

  @override
  String get create_backup => 'Backup erstellen';

  @override
  String get restore_backup => 'Backup wiederherstellen';

  @override
  String get encrypt_backups => 'Backups verschlüsseln';

  @override
  String get encrypt_backups_info =>
      'Backups mittels AES Verfahren verschlüsseln';

  @override
  String get no_secure_storage => 'Keinen geschützten Speicher gefunden';

  @override
  String get no_keyring_warning =>
      'Auf diesem System ist kein Schlüsselbund verfügbar (z. B. gnome-keyring oder KWallet unter Linux), daher kann das Passwort nicht sicher gespeichert werden.\n\nSoll es stattdessen unverschlüsselt in der lokalen App-Datenbank gespeichert werden? Jeder, der Zugriff auf die App-Daten dieses Geräts hat, könnte es lesen.';

  @override
  String get enter_backup_password => 'Backup-Passwort eingeben';

  @override
  String get incorrect_password_try_again =>
      'Falsches Passwort, versuche es erneut.';

  @override
  String get set_backup_password => 'Backup-Passwort festlegen';

  @override
  String get confirm_password => 'Passwort bestätigen';

  @override
  String get passwords_do_not_match => 'Passwörter stimmen nicht überein';

  @override
  String get password_required_to_restore =>
      'Zum Wiederherstellen dieses Backups ist ein Passwort erforderlich.';

  @override
  String get backup_frequency => 'Sicherungshäufigkeit';

  @override
  String get backup_location => 'Sicherungsort';

  @override
  String get backup_and_restore_warning_info =>
      'Du solltest Kopien der Sicherungen auch an anderen Orten aufbewahren';

  @override
  String get library_entries => 'Bibliothekseinträge';

  @override
  String get chapters_and_episode => 'Kapitel und Episode';

  @override
  String get every_6_hours => 'Alle 6 Stunden';

  @override
  String get every_12_hours => 'Alle 12 Stunden';

  @override
  String get daily => 'Täglich';

  @override
  String get every_2_days => 'Alle 2 Tage';

  @override
  String get weekly => 'Wöchentlich';

  @override
  String get restore_backup_warning_title =>
      'Das Wiederherstellen einer Sicherung überschreibt alle vorhandenen Daten.\n\nFortfahren mit der Wiederherstellung?';

  @override
  String get restore_sync_question_title =>
      'Diese Wiederherstellung synchronisieren?';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Ja, synchronisieren';

  @override
  String get restore_sync_disabled_question_title =>
      'Synchronisation ist derzeit deaktiviert';

  @override
  String get restore_sync_disabled_question_message =>
      'Synchronisation ist ausgeschaltet. Wieder aktivieren und Daten auf den Server hochladen?';

  @override
  String get restore_sync_question_reenable =>
      'Ja, reaktivieren und synchronisieren';

  @override
  String get restore_sync_question_keep_disabled => 'Deaktiviert lassen';

  @override
  String get restore_sync_uploading =>
      'Wiederhergestellte Daten werden synchronisiert…';

  @override
  String get restore_sync_upload_success =>
      'Wiederhergestellte Daten erfolgreich synchronisiert';

  @override
  String get services => 'Dienste';

  @override
  String get tracking_warning_info =>
      'Einweg-Synchronisierung zum Aktualisieren des Kapitelfortschritts in Tracking-Diensten. Richte das Tracking für einzelne Einträge über deren Tracking-Schaltfläche ein.';

  @override
  String get use_page_tap_zones => 'Seiten-Tippzonen verwenden';

  @override
  String get manage_trackers => 'Tracker verwalten';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get backups => 'Sicherungen';

  @override
  String get by_scanlator => 'Nach Scanlator';

  @override
  String get by_name => 'Nach Name';

  @override
  String get installed => 'Installiert';

  @override
  String get auto_scroll => 'Automatisches Scrollen';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'Audio';

  @override
  String get video_audio_info =>
      'Bevorzugte Sprachen, Tonhöhenkorrektur, Audiokanäle';

  @override
  String get player => 'Player';

  @override
  String get markEpisodeAsSeenSetting =>
      'Zu welchem Zeitpunkt die Episode als gesehen markieren';

  @override
  String get mark_duplicate_chapters_read =>
      'Doppelte Kapitelnummern als gelesen markieren';

  @override
  String get skip_read_chapters => 'Gelesene Kapitel überspringen';

  @override
  String get skip_read_chapters_subtitle =>
      'Das nächste und das vorherige Kapitel überspringen bereits gelesene Kapitel.';

  @override
  String get skip_filtered_chapters => 'Gefilterte Kapitel überspringen';

  @override
  String get skip_duplicate_chapters => 'Doppelte Kapitel überspringen';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Von jeder Kapitelnummer wird nur eine Version gelesen, möglichst von derselben Scanlator-Gruppe.';

  @override
  String get default_skip_intro_length =>
      'Standardlänge für Intro überspringen';

  @override
  String get default_playback_speed_length =>
      'Standardlänge für Wiedergabegeschwindigkeit';

  @override
  String get updateProgressAfterReading =>
      'Fortschritt nach dem Lesen aktualisieren';

  @override
  String get no_sources_installed => 'Keine Quellen installiert!';

  @override
  String get show_extensions => 'Erweiterungen anzeigen';

  @override
  String get default_skip_forward_skip_length =>
      'Standardmäßige Länge des Vorwärtsspringens';

  @override
  String get enable_auto_skip => 'Automatisches Überspringen aktivieren';

  @override
  String get aniskip_button_timeout => 'Timeout für Taste';

  @override
  String get skip_opening => 'Opening überspringen';

  @override
  String get skip_ending => 'Ending überspringen';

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
  String get fullscreen => 'Vollbild';

  @override
  String get fullscreen_wayland_info =>
      'Unter Wayland beim Öffnen nicht angewendet: Das Umschalten des Fensters in den Vollbildmodus kann die App einfrieren (ein Flutter-Fehler).';

  @override
  String get update_library => 'Bibliothek aktualisieren';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'Bibliothek wird aktualisiert ($cur / $max) - Fehlgeschlagen: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

  @override
  String get next_chapter => 'Nächstes Kapitel';

  @override
  String get next_5_chapters => 'Nächsten 5 Kapitel';

  @override
  String get next_10_chapters => 'Nächsten 10 Kapitel';

  @override
  String get next_25_chapters => 'Nächsten 25 Kapitel';

  @override
  String get all_chapters => 'Alle Kapitel';

  @override
  String get next_episode => 'Nächste Episode';

  @override
  String get next_5_episodes => 'Nächsten 5 Episoden';

  @override
  String get next_10_episodes => 'Nächsten 10 Episoden';

  @override
  String get next_25_episodes => 'Nächsten 25 Episoden';

  @override
  String get all_episodes => 'Alle Episoden';

  @override
  String get cover_saved => 'Titelbild gespeichert';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'Als Titelbild festlegen';

  @override
  String get use_this_as_cover_art => 'Dies als Titelbild verwenden?';

  @override
  String get save => 'Speichern';

  @override
  String get picture_saved => 'Bild gespeichert';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'Cover aktualisiert';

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
  String get include_subtitles => 'Mit Untertiteln speichern';

  @override
  String get blend_mode_default => 'Standard';

  @override
  String get blend_mode_multiply => 'Multiplizieren';

  @override
  String get blend_mode_screen => 'Bildschirm';

  @override
  String get blend_mode_overlay => 'Überlagern';

  @override
  String get blend_mode_colorDodge => 'Farbüberlagerung';

  @override
  String get blend_mode_lighten => 'Aufhellen';

  @override
  String get blend_mode_colorBurn => 'Farbverbrennung';

  @override
  String get blend_mode_darken => 'Abdunkeln';

  @override
  String get blend_mode_difference => 'Differenz';

  @override
  String get blend_mode_saturation => 'Sättigung';

  @override
  String get blend_mode_softLight => 'Weiches Licht';

  @override
  String get blend_mode_plus => 'Plus';

  @override
  String get blend_mode_exclusion => 'Ausschluss';

  @override
  String get custom_color_filter => 'Benutzerdefinierter Farbfilter';

  @override
  String get color_filter_blend_mode => 'Farbfilter-Mischmodus';

  @override
  String get enable_all => 'Alle aktivieren';

  @override
  String get disable_all => 'Alle deaktivieren';

  @override
  String get font => 'Schriftart';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'Farbe';

  @override
  String get font_size => 'Schriftgröße';

  @override
  String get text => 'Text';

  @override
  String get border => 'Rand';

  @override
  String get background => 'Hintergrund';

  @override
  String get no_subtite_warning_message =>
      'Hat keine Wirkung, da in diesem Video keine Untertitelspuren vorhanden sind';

  @override
  String get grid_size => 'Rastergröße';

  @override
  String n_per_row(Object n) {
    return '$n pro Zeile';
  }

  @override
  String get horizontal_continious => 'Horizontal kontinuierlich';

  @override
  String get edit_code => 'Code bearbeiten';

  @override
  String get subtitles_on_by_default => 'Untertitel einschalten';

  @override
  String get subtitles_on_by_default_info =>
      'Wenn aus, starten Episoden ohne Untertitel, bis du eine Spur auswählst.';

  @override
  String get use_libass => 'Libass aktivieren';

  @override
  String get use_libass_info =>
      'Libass-basierte Untertitel-Wiedergabe für natives Backend verwenden.';

  @override
  String get override_ass_subtitles => 'Meinen Untertitelstil verwenden';

  @override
  String get override_ass_subtitles_info =>
      'Wendet deine Größe und Farben auf alle Untertitel an, auch ASS. Wenn aus, verwenden Untertitel ihren Standardstil';

  @override
  String get torrent_stream => 'Torrent-Stream';

  @override
  String get add_torrent => 'Torrent hinzufügen';

  @override
  String get enter_torrent_hint_text =>
      'Magnet- oder Torrent-Datei-URL eingeben';

  @override
  String get torrent_url => 'Torrent-URL';

  @override
  String get or => 'ODER';

  @override
  String get advanced => 'Erweitert';

  @override
  String get advanced_info => 'mpv-Konfiguration';

  @override
  String n_hour_ago(Object hour) {
    return 'Vor $hour Stunde';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'Vor $hours Stunden';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'Vor $minute Minute';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'Vor $minutes Minuten';
  }

  @override
  String n_day_ago(Object day) {
    return 'Vor $day Tag';
  }

  @override
  String get now => 'jetzt';

  @override
  String library_last_updated(Object lastUpdated) {
    return 'Bibliothek zuletzt am $lastUpdated aktualisiert.';
  }

  @override
  String get data_and_storage => 'Daten und Speicher';

  @override
  String get download_location_info => 'Wird für Kapitel-Downloads verwendet';

  @override
  String get storage => 'Speicher';

  @override
  String get clear_chapter_and_episode_cache =>
      'Kapitel- und Episoden-Cache löschen';

  @override
  String get cache_cleared => 'Cache gelöscht';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Kapitel-/Episoden-Cache beim Start der App löschen';

  @override
  String get app_settings => 'App-Einstellungen';

  @override
  String get sources_settings => 'Quellen-Einstellungen';

  @override
  String get include_sensitive_settings =>
      'Sensible Einstellungen einbeziehen (z. B. Tracker-Login-Tokens)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'Erstellen';

  @override
  String get downloads_are_limited_to_wifi =>
      'Downloads sind nur über WLAN verfügbar';

  @override
  String get recommendations => 'Empfehlungen';

  @override
  String get manga_extensions_repo => 'Manga-Erweiterungs-Repository';

  @override
  String get anime_extensions_repo => 'Anime-Erweiterungs-Repository';

  @override
  String get novel_extensions_repo => 'Roman-Erweiterungs-Repository';

  @override
  String get android_proxy_server =>
      'Android Proxy Server (M-Extension-Server)';

  @override
  String get get_sync_server => 'Sync-Server hier holen';

  @override
  String get undefined => 'Nicht definiert';

  @override
  String get empty_extensions_repo =>
      'Du hast derzeit keinen Repository-Link hier';

  @override
  String get add_extensions_repo => 'Repository-Link hinzufügen';

  @override
  String get remove_extensions_repo => 'Repository-Link entfernen';

  @override
  String get manage_manga_repo_urls => 'Manga-Repository-URLs verwalten';

  @override
  String get manage_anime_repo_urls => 'Anime-Repository-URLs verwalten';

  @override
  String get manage_novel_repo_urls => 'Roman-Repository-URLs verwalten';

  @override
  String get url_cannot_be_empty => 'URL darf nicht leer sein';

  @override
  String get repo_url => 'Repository-URL';

  @override
  String get invalid_url_format => 'Ungültiges URL-Format';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'Alle Quellen löschen';

  @override
  String get clear_all_sources_msg =>
      'Dies wird alle Quellen der Anwendung vollständig löschen.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

  @override
  String get sources_cleared => 'Quellen gelöscht!';

  @override
  String get repo_added => 'Erweiterungs-Repository hinzugefügt!';

  @override
  String get repo_already_exists => 'Repository existiert bereits!';

  @override
  String get add_repo => 'Repository hinzufügen?';

  @override
  String get add_repo_sources_to_add =>
      'Diese Erweiterungslisten werden hinzugefügt:';

  @override
  String get add_repo_warning =>
      'Erweiterungen aus diesen Repositorys laufen in der App. Füge nur Repositorys hinzu, denen du vertraust.';

  @override
  String get genre_search_library => 'Genre im Bibliothek suchen';

  @override
  String get genre_search_source => 'Zur Erweiterung navigieren';

  @override
  String get source_not_added => 'Die Erweiterung ist nicht installiert!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Deine eigene Untertiteln laden...';

  @override
  String get search_subtitles => 'Untertitel online suchen...';

  @override
  String extension_notes(Object notes) {
    return 'Hinweis: $notes';
  }

  @override
  String get unsupported_repo =>
      'Dieses Repository ist kein unterstützter Erweiterungsindex.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'Ende des Kapitels';

  @override
  String get chapter_completed => 'Kapitel abgeschlossen';

  @override
  String get continue_to_next_chapter =>
      'Scrolle weiter, um an das nächste Kapitel zu gelangen';

  @override
  String get no_next_chapter => 'Keine weiteren Kapiteln';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'Du hast es fertig gelesen';

  @override
  String get return_to_the_list_of_chapters =>
      'Gehe zur Auflistung der Kapiteln';

  @override
  String get hwdec => 'Hardware Decoder';

  @override
  String get enable_hardware_accel => 'Hardware-Beschleunigung';

  @override
  String get enable_hardware_accel_info =>
      'Aktivieren/Deaktivieren, wenn Bugs oder Abstürze auftreten';

  @override
  String get track_library_navigate => 'Zum vorhandenen lokalen Eintrag gehen';

  @override
  String get track_library_add => 'Zur lokalen Bibliothek hinzufügen';

  @override
  String get track_library_add_confirm =>
      'Eintrag zur lokalen Bibliothek hinzufügen';

  @override
  String get track_library_not_logged =>
      'Du musst dich zuerst beim entsprechenden Tracker anmelden, bevor du diese Funktion nutzen kannst!';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

  @override
  String get track_library_switch => 'Zu einen anderen Tracker wechseln';

  @override
  String get go_back => 'Zurück';

  @override
  String get enable_discord_rpc => 'Discord RPC aktivieren';

  @override
  String get hide_discord_rpc_incognito =>
      'Discord RPC im Inkognito-Modus ausblenden';

  @override
  String get rpc_show_reading_watching_progress =>
      'Aktuelles Kapitel in Discord anzeigen (erfordert Neustart)';

  @override
  String get rpc_show_title => 'Aktuellen Titel in Discord anzeigen';

  @override
  String get rpc_show_cover_image => 'Aktuelles Cover-Bild in Discord anzeigen';

  @override
  String get enable_mpv => 'mpv Shader / Skripte aktivieren';

  @override
  String get custom_buttons_need_mpv =>
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'Unterstützt .js-Skripte unter mpv/scripts/';

  @override
  String get mpv_redownload => 'mpv-Konfigurationsdateien erneut herunterladen';

  @override
  String get mpv_redownload_info =>
      'Ersetzt alte Konfigurationsdateien durch neue!';

  @override
  String get mpv_download =>
      'MPV-Konfigurationsdateien sind erforderlich!\nJetzt herunterladen?';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'Benutzerdefinierte Schaltflächen';

  @override
  String get custom_buttons_info =>
      'Lua-Code mit benutzerdefinierten Schaltflächen ausführen';

  @override
  String get custom_buttons_edit =>
      'Benutzerdefinierte Schaltflächen bearbeiten';

  @override
  String get custom_buttons_add => 'Benutzerdefinierte Schaltfläche hinzufügen';

  @override
  String get custom_buttons_added =>
      'Benutzerdefinierte Schaltfläche hinzugefügt!';

  @override
  String get custom_buttons_delete => 'Benutzerdefinierte Schaltfläche löschen';

  @override
  String get custom_buttons_text => 'Schaltflächentext';

  @override
  String get custom_buttons_text_req => 'Schaltflächentext erforderlich';

  @override
  String get custom_buttons_js_code => 'Lua-Code';

  @override
  String get custom_buttons_js_code_req => 'Lua-Code erforderlich';

  @override
  String get custom_buttons_js_code_long => 'Lua-Code (bei langem Drücken)';

  @override
  String get custom_buttons_startup => 'Lua-Code (beim Start)';

  @override
  String get custom_buttons_add_warning =>
      'Diese Schaltfläche führt den folgenden Lua-Code im Videoplayer aus, der auf deine Dateien zugreifen und Programme starten kann. Füge sie nur hinzu, wenn du der Herkunft dieses Links vertraust.';

  @override
  String get decoder => 'Decoder';

  @override
  String get decoder_info => 'Hardware-Dekodierung, Pixelformat, Debanding';

  @override
  String get enable_gpu_next => 'gpu-next aktivieren (nur Android)';

  @override
  String get enable_gpu_next_info => 'Eine neue Video-Rendering-Engine';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'YUV420P-Pixelformat verwenden';

  @override
  String get use_yuv420p_info =>
      'Kann schwarze Bildschirme bei einigen Video-Codecs beheben, kann auch die Leistung auf Kosten der Qualität verbessern';

  @override
  String get audio_preferred_languages => 'Bevorzugte Sprachen';

  @override
  String get audio_preferred_languages_info =>
      'Audiosprache(n), die standardmäßig bei einem Video mit mehreren Audiostreams ausgewählt werden, 2/3-Buchstaben-Sprachcodes (z.B.: de, en, fr). Mehrere Werte können durch Komma getrennt werden.';

  @override
  String get enable_audio_pitch_correction =>
      'Audio-Tonhöhenkorrektur aktivieren';

  @override
  String get enable_audio_pitch_correction_info =>
      'Verhindert, dass der Ton bei höheren Geschwindigkeiten hoch und bei niedrigeren Geschwindigkeiten tief wird';

  @override
  String get audio_channels => 'Audiokanäle';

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
  String get volume_boost_cap => 'Lautstärkeverstärkungsgrenze';

  @override
  String get internal_player => 'Interner Player';

  @override
  String get internal_player_info => 'Fortschritt, Steuerung, Ausrichtung';

  @override
  String get subtitle_delay_text => 'Untertitelverzögerung';

  @override
  String get subtitle_delay => 'Verzögerung (ms)';

  @override
  String get audio_delay => 'Audioverzögerung (ms)';

  @override
  String get audio_delay_subtitle =>
      'Spielt den Ton später (positiv) oder früher (negativ) als das Bild ab. Der Wert bleibt von einer Episode zur nächsten erhalten.';

  @override
  String get subtitle_speed => 'Geschwindigkeit';

  @override
  String get tracks => 'Spuren';

  @override
  String get playback_speed => 'Wiedergabegeschwindigkeit';

  @override
  String get shaders => 'Shader';

  @override
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'Anpassen';

  @override
  String get calendar => 'Kalender';

  @override
  String get calendar_no_data => 'Noch keine Daten.';

  @override
  String get calendar_info =>
      'Der Kalender kann das nächste Kapitel-Upload nur auf Basis der älteren Uploads vorhersagen. Einige Daten sind möglicherweise nicht zu 100% genau!';

  @override
  String in_n_day(Object days) {
    return 'in $days Tag';
  }

  @override
  String in_n_days(Object days) {
    return 'in $days Tagen';
  }

  @override
  String get clear_library => 'Bibliothek leeren';

  @override
  String get clear_library_desc =>
      'Wähle, ob alle Manga-, Anime- und/oder Novel-Einträge gelöscht werden sollen';

  @override
  String get watch_order => 'Anzeigereihenfolge';

  @override
  String get watch_order_role_current => 'Aktuell';

  @override
  String get watch_order_role_previous => 'Vorherige';

  @override
  String get watch_order_role_next => 'Nächste';

  @override
  String get watch_order_source_release_order => 'Erscheinungsreihenfolge';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name von $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Offizielle Trakt-Sammlung: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Trakt-Sammlung: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Staffeln von $title';
  }

  @override
  String get watch_order_select_source => 'Quelle der Reihenfolge';

  @override
  String watch_order_season(int number) {
    return 'Staffel $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Folge $number';
  }

  @override
  String get sequels => 'Fortsetzungen';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Bewertung $rating';
  }

  @override
  String get local_folder_structure => 'Struktur eines lokalen Ordners';

  @override
  String get local_folder => 'Lokale Ordner';

  @override
  String get add_local_folder => 'Lokalen Ordner hinzufügen';

  @override
  String get rescan_local_folder => 'Alle lokalen Ordner jetzt neu scannen';

  @override
  String get clear_local_library => 'Lokale Bibliothek leeren';

  @override
  String get clear_local_library_desc =>
      'Lokale Ordner- und Archiveinträge aus der Bibliothek entfernen.';

  @override
  String get clear_local_library_msg =>
      'Dadurch werden lokale Ordner- und Archiveinträge aus der Bibliothek entfernt. Dateien auf dem Speicher werden nicht gelöscht.';

  @override
  String get custom => 'Benutzerdefiniert';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ konnte nicht erstellt werden: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Fehler beim Lesen des Titelbilds: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Fehler beim Lesen der Metadaten: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Fehler beim Lesen des Kapitel-Covers: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Fehler beim Lesen des Archiv-Covers: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Fehler beim Laden der lokalen Bibliothek: $error';
  }

  @override
  String get export_metadata => 'Metadaten exportieren';

  @override
  String get exported => 'Exportiert';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Fehler beim Exportieren der Metadaten: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Cloudflare Resolution Webview Server konnte nicht gestartet werden.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker-Token abgelaufen';
  }

  @override
  String get video_list_empty => 'Videoliste ist leer';

  @override
  String could_not_launch_url(Object url) {
    return '$url konnte nicht geöffnet werden';
  }

  @override
  String get text_align => 'Textausrichtung';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

  @override
  String get line_height => 'Zeilenhöhe';

  @override
  String get show_scroll_percentage => 'Scroll-Prozentsatz anzeigen';

  @override
  String get remove_extra_paragraph_spacing =>
      'Zusätzlichen Absatzabstand entfernen';

  @override
  String select_label_color(Object label) {
    return 'Farbe für $label auswählen';
  }

  @override
  String get default_user_agent => 'Standardbenutzer-Agent';

  @override
  String get forceLandscapeMode => 'Landschaftsmodus erzwingen';

  @override
  String get forceLandscapeModeSubtitle =>
      'Erzwingt, dass der Player die Landschaftsorientierung verwendet.';

  @override
  String get remember_player_volume => 'Lautstärke merken';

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
      'Jede Episode startet mit der Lautstärke, bei der die letzte Episode beendet wurde.';

  @override
  String get remember_player_brightness => 'Helligkeit merken';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'DNS-Anbieter';

  @override
  String get tracked => 'Verfolgt';

  @override
  String get auth_unlock_msg =>
      'Authentifizieren Sie sich, um Mangayomi freizuschalten';

  @override
  String get app_locked => 'Mangayomi ist gesperrt';

  @override
  String get authenticating => 'Authentifizierung läuft...';

  @override
  String get lock => 'Sperren';

  @override
  String get unlock => 'Entsperren';

  @override
  String get security => 'Sicherheit';

  @override
  String get auth_to_change_security_setting =>
      'Authentifizieren Sie sich, um die Sicherheitseinstellungen zu ändern';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

  @override
  String get app_lock => 'App-Sperre';

  @override
  String get app_lock_delay => 'Sperren nach';

  @override
  String get app_lock_delay_immediately => 'Verlassen der App';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n Min. Abwesenheit';
  }

  @override
  String get app_lock_delay_launch_only => 'Nur beim Start der App';

  @override
  String get secure_screen => 'Sicherer Bildschirm';

  @override
  String get secure_screen_subtitle =>
      'Blendet die App in der App-Übersicht aus und verhindert auf Android Screenshots und Bildschirmaufnahmen.';

  @override
  String get secure_screen_never => 'Nie';

  @override
  String get secure_screen_incognito => 'Im Inkognito-Modus';

  @override
  String get secure_screen_always => 'Immer';

  @override
  String get background_work => 'Hintergrundaktivität';

  @override
  String get background_work_in_progress => 'Läuft…';

  @override
  String get background_downloading => 'Wird heruntergeladen';

  @override
  String get background_updating_library => 'Bibliothek wird aktualisiert';

  @override
  String get background_restoring => 'Backup wird wiederhergestellt';

  @override
  String get background_syncing => 'Synchronisierung läuft';

  @override
  String get background_cancel_downloads => 'Downloads abbrechen';

  @override
  String get background_stop_update => 'Aktualisierung beenden';

  @override
  String get hide_notification_content => 'Benachrichtigungsinhalte ausblenden';

  @override
  String get hide_notification_content_subtitle =>
      'Benachrichtigungen zeigen an, was die App gerade tut, ohne Serien oder Kapitel zu nennen.';

  @override
  String get require_biometric_or_device_credential =>
      'Biometrische Authentifizierung oder Geräteanmeldedaten erforderlich, um die App zu öffnen';

  @override
  String get biometric_or_device_credential_not_available =>
      'Biometrische Authentifizierung auf diesem Gerät nicht verfügbar';

  @override
  String get app_lock_description =>
      'Wenn die App-Sperre aktiviert ist, werden Sie aufgefordert, sich zu authentifizieren\njedes Mal, wenn Sie die App öffnen oder von der Hintergrund zurückkehren.';

  @override
  String get keep_screen_on => 'Bildschirm bleibt an';

  @override
  String get webtoon_side_padding => 'Webtoon-Seitenabstand';

  @override
  String get show_page_gaps => 'Seitenlücken anzeigen';

  @override
  String get invert_colors => 'Farben invertieren';

  @override
  String get grayscale => 'Graustufen';

  @override
  String get brightness => 'Helligkeit';

  @override
  String get video_filters => 'Videofilter';

  @override
  String get video_filter_contrast => 'Kontrast';

  @override
  String get video_filter_saturation => 'Sättigung';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Farbton';

  @override
  String get volume => 'Lautstärke';

  @override
  String get contrast => 'Kontrast';

  @override
  String get saturation => 'Sättigung';

  @override
  String get navigation_layout => 'Navigations-Layout';

  @override
  String get nav_layout_default => 'Standard';

  @override
  String get nav_layout_l_shaped => 'L-förmig';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Kante';

  @override
  String get nav_layout_right_and_left => 'Rechts und Links';

  @override
  String get nav_layout_disabled => 'Deaktiviert';

  @override
  String get color_enhancements => 'Farbverbesserungen';

  @override
  String get total => 'Gesamt';

  @override
  String get mean_per_title => 'Mittelwert pro Titel';

  @override
  String get completion_rate => 'Abschlussrate';

  @override
  String get watching_time => 'Gesamtzeit (Video)';

  @override
  String get reading_time => 'Gesamtzeit (Manga)';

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
  String get read_percentage => 'Gelesen (Prozent)';

  @override
  String get entries => 'Einträge';

  @override
  String get android_proxy_server_mihon => 'Android Proxy Server (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Laden Sie den für die Nutzung von Mihon-Erweiterungen erforderlichen Proxy-Server herunter und konfigurieren Sie ihn.';

  @override
  String get mihon_proxy_server => 'Mihon Proxy Server';

  @override
  String get extension_server_intro_with_jre =>
      'Laden Sie das Proxy-Server-Bundle herunter, bevor Sie Mihon-Erweiterungen verwenden. Das Bundle enthält das JRE und die Extension Server JAR.';

  @override
  String get checking_files => 'Dateien werden geprüft';

  @override
  String get files_installed => 'Dateien installiert';

  @override
  String get files_missing => 'Dateien fehlen';

  @override
  String get update_files => 'Dateien aktualisieren';

  @override
  String get up_to_date => 'Aktuell';

  @override
  String get detect_files_in_selected_folder =>
      'Dateien im gewählten Ordner suchen';

  @override
  String get preparing_download => 'Download wird vorbereitet...';

  @override
  String get install_location => 'Installationsort';

  @override
  String get jre_executable => 'JRE-Programmdatei';

  @override
  String get extension_server_jar => 'Extension Server JAR';

  @override
  String get installed_version => 'Installierte Version';

  @override
  String get latest_version => 'Neueste Version';

  @override
  String get set_proxy_address => 'Proxy-Adresse festlegen';

  @override
  String get no_newer_proxy_server_release_available =>
      'Keine neuere Proxy-Server-Version verfügbar.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Proxy-Server-Updates konnten nicht überprüft werden.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      'Kein Extension Server Bundle für diese Plattform verfügbar.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'Das heruntergeladene Bundle enthält nicht die erwarteten Dateien.';

  @override
  String get extension_server_files_ready =>
      'Extension Server-Dateien sind bereit.';

  @override
  String get select_extension_server_folder => 'Extension Server-Ordner wählen';

  @override
  String get selected_folder_does_not_exist =>
      'Der gewählte Ordner existiert nicht.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Keine Extension Server-Dateien im gewählten Ordner gefunden.';

  @override
  String get extension_server_files_linked =>
      'Extension Server-Dateien wurden verknüpft.';

  @override
  String get extension_server_action_failed =>
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'Server-IP (z.B. 10.0.0.5 oder https://example.com)';

  @override
  String get not_configured => 'Nicht konfiguriert';

  @override
  String get start_server_on_launch => 'Server beim Start starten';

  @override
  String get runtime_status => 'Laufzeitstatus';

  @override
  String get running => 'Läuft';

  @override
  String get stopped => 'Angehalten';

  @override
  String get start => 'Starten';

  @override
  String get stop => 'Stoppen';

  @override
  String get webview => 'Webview';

  @override
  String get tts => 'Text-to-Speech';

  @override
  String get tts_speed => 'Geschwindigkeit';

  @override
  String get tts_pitch => 'Tonhöhe';

  @override
  String get tts_read_on => 'Read on into the next chapter';

  @override
  String get tts_language => 'Sprache';

  @override
  String get tts_stop => 'Stopp';

  @override
  String get tts_play => 'Wiedergabe';

  @override
  String get tts_pause => 'Pause';

  @override
  String get tts_previous => 'Vorheriger Satz';

  @override
  String get tts_next => 'Nächster Satz';

  @override
  String tts_error(String message) {
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Absatz $current von $total';
  }

  @override
  String get tts_default => 'Standard';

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
  String get webtoon_disable_zoom_out => 'Webtoon-Herauszoomen deaktivieren';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Webtoon-Doppeltippen zum Zoomen';

  @override
  String get navigate_to_pan => 'Navigieren zum Schwenken';

  @override
  String get navigate_to_pan_subtitle =>
      'Gezoomtes Bild vor dem Umblättern verschieben';

  @override
  String get split_wide_pages => 'Doppelseiten aufteilen';

  @override
  String get split_tall_images => 'Hohe Bilder teilen';

  @override
  String get split_tall_images_subtitle =>
      'Webtoon: Sehr hohe Bilder werden in Abschnitten angezeigt, die einzeln dekodiert werden, um weniger Speicher zu benötigen. Nicht zusammen mit dem Zuschneiden von Rändern verwenden.';

  @override
  String get dual_page_invert => 'Geschnittene Seitenhälften umkehren';

  @override
  String get dual_page_rotate_to_fit => 'Zum Einpassen drehen';

  @override
  String get dual_page_rotate_to_fit_invert => 'Drehrichtung umkehren';

  @override
  String get double_page_single_first_page => 'Erste Seite einzeln';

  @override
  String get double_page_single_first_page_subtitle =>
      'Erste Seite im Doppelseitenmodus einzeln anzeigen';

  @override
  String get double_page_auto => 'Automatische Doppelseite';

  @override
  String get double_page_auto_subtitle =>
      'Im Querformat automatisch in den Doppelseitenmodus wechseln';

  @override
  String get landscape_zoom => 'Automatischer Querformat-Zoom';

  @override
  String get zoom_start_position => 'Zoom-Startposition';

  @override
  String get zoom_start_left => 'Links';

  @override
  String get zoom_start_right => 'Rechts';

  @override
  String get zoom_start_center => 'Mitte';

  @override
  String get tapping_inversion => 'Tipp-Invertierung';

  @override
  String get tapping_inversion_none => 'Keine';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertikal';

  @override
  String get tapping_inversion_both => 'Beide';

  @override
  String get flash_on_page_change => 'Blinken bei Seitenwechsel';

  @override
  String get flash_on_page_change_subtitle => 'AMOLED-Einbrennschutz-Assistent';

  @override
  String get flash_color => 'Blinkfarbe';

  @override
  String get flash_color_black => 'Schwarz';

  @override
  String get flash_color_white => 'Weiß';

  @override
  String get flash_color_white_black => 'Weiß & Schwarz';

  @override
  String flash_interval(String n) {
    return 'Blinkintervall: $n Seiten';
  }

  @override
  String flash_duration(String n) {
    return 'Blinkdauer: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Navigations-Overlay beim Start anzeigen';

  @override
  String get reader_hide_threshold => 'Schwellenwert zum Ausblenden des Lesers';

  @override
  String get reader_hide_threshold_highest => 'Am höchsten (5 px)';

  @override
  String get reader_hide_threshold_high => 'Hoch (13 px)';

  @override
  String get reader_hide_threshold_low => 'Niedrig (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Am niedrigsten (47 px)';

  @override
  String get error_no_pages_available => 'Fehler: Keine Seiten verfügbar';

  @override
  String get app_ui_scale => 'Schnittstellenskalierung';

  @override
  String get app_ui_scale_subtitle =>
      'Passen Sie die Schnittstelle Ihrer Bildschirmgröße und Betrachtungsentfernung an.';

  @override
  String get allow_concurrent_downloads => 'Gleichzeitige Downloads erlauben';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Laden Sie gleichzeitig von verschiedenen Quellen herunter. Eine einzelne Quelle lädt immer noch ein Kapitel auf einmal herunter, um nicht überfordert zu werden. Deaktivieren Sie diese Option, um überall einzeln herunterzuladen.';

  @override
  String get download_delay => 'Download-Verzögerung';

  @override
  String get download_delay_subtitle =>
      'Aus. Fügen Sie zwischen den Kapiteln eine Wartezeit mit zufälliger Jitter hinzu, um Quellen sanfter zu behandeln.';

  @override
  String get save_search => 'Suche speichern';

  @override
  String get saved_searches => 'Gespeicherte Suchen';

  @override
  String get enter_search_to_save_first =>
      'Geben Sie zuerst eine Suche ein, um sie zu speichern';

  @override
  String get no_saved_searches =>
      'Für diese Quelle gibt es noch keine gespeicherten Suchen.\nFühren Sie eine Suche durch und wählen Sie dann \"Suche speichern\".';

  @override
  String get source => 'Quelle';

  @override
  String get something_went_wrong => 'Etwas ist schiefgelaufen';

  @override
  String get startup_failed => 'Mangayomi konnte nicht gestartet werden';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen ohne Ergebnisse',
      one: '1 Quelle ohne Ergebnisse',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => 'Wie soll importiert werden?';

  @override
  String get import_mode_message =>
      'Wähle, ob das Backup in die aktuelle Bibliothek zusammengeführt oder die gesamte Bibliothek ersetzt werden soll.';

  @override
  String get import_mode_keep_existing => 'Zusammenführen';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Fügt neue Serien hinzu und aktualisiert vorhandene. Es wird nichts gelöscht.';

  @override
  String get import_mode_replace => 'Ersetzen';

  @override
  String get import_mode_replace_subtitle =>
      'Löscht die aktuelle Bibliothek und ersetzt sie durch das Backup.';

  @override
  String get replace_summary_title => 'Bereit zum Ersetzen der Bibliothek';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Dies löscht die gesamte aktuelle Bibliothek ($currentCount Serien) und ersetzt sie durch $backupCount Serien. Dies kann nur durch ein Rollback rückgängig gemacht werden.';
  }

  @override
  String get replace_summary_confirm => 'Ersetzen';

  @override
  String replace_result_message(Object count) {
    return 'Bibliothek durch $count Serien aus dem Backup ersetzt.';
  }

  @override
  String get category_conflict_title => 'Bestehende Kategorien gefunden';

  @override
  String get category_conflict_message =>
      'Das Backup enthält Kategorien, die bereits existieren. Zusammenführen oder löschen?';

  @override
  String get source_conflict_title => 'Quellen nicht gefunden';

  @override
  String get source_conflict_message =>
      'Einige Quellen stimmen mit keiner installierten Erweiterung überein.';

  @override
  String get source_conflict_keep => 'Ursprünglichen Namen behalten';

  @override
  String get import_summary_title => 'Bereit zum Importieren';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '$newSeries neue Serien, $updatedSeries aktualisierte Serien und $newChapters neue Kapitel werden hinzugefügt.';
  }

  @override
  String get import_summary_confirm => 'Importieren';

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
    return '$newSeries neue Serien importiert, $updatedSeries aktualisiert, $newChapters neue Kapitel hinzugefügt.';
  }

  @override
  String get roll_back => 'Zurücksetzen';

  @override
  String get roll_back_confirm_message =>
      'Stellt die Bibliothek auf den Sicherheits-Schnappschuss vor dieser Änderung zurück.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'Auf vorherigen Zustand zurückgesetzt.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'Bibliothek wird wiederhergestellt…';

  @override
  String get roll_back_last_change => 'Letzte Änderung rückgängig machen';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Schnappschuss vom $date – $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count verfügbare Änderungen zum Zurücksetzen';
  }

  @override
  String get delete_source_title => 'Quelle und deren Manga löschen';

  @override
  String get delete_source_subtitle =>
      'Entfernt alle Einträge einer Quelle samt Kapiteln, Downloads und Verlauf.';

  @override
  String get delete_source_pick_title => 'Zu löschende Quelle wählen';

  @override
  String get delete_source_empty => 'Keine Quellen in der Bibliothek gefunden.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return '$sourceName löschen?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return 'Löscht $mangaCount Manga, $chapterCount Kapitel, $historyCount Verlaufseinträge und $updateCount Updates.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Installierte Erweiterung ebenfalls entfernen';

  @override
  String get delete_source_keep_history => 'Leseverlauf behalten';

  @override
  String get delete_source_keep_downloads => 'Downloads behalten';

  @override
  String get delete_source_button => 'Löschen';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$mangaCount Manga von $sourceName gelöscht.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Doppelte Manga zusammenführen';

  @override
  String get merge_manga_subtitle =>
      'Findet gleiche Titel unter derselben Quelle und führt sie zusammen.';

  @override
  String get merge_manga_none_found => 'Keine doppelten Manga gefunden.';

  @override
  String get merge_manga_pick_title => 'Mögliche Duplikate';

  @override
  String get merge_manga_choose_primary_title =>
      'In welchen Eintrag soll zusammengeführt werden?';

  @override
  String get merge_manga_choose_primary_message =>
      'Kapitel, Verlauf und Tracking werden in den gewählten Eintrag übernommen.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel',
      one: '1 Kapitel',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Zusammenführen';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return '$count Duplikate in $mangaName zusammengeführt.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
  }

  @override
  String get merge_preview_title => 'Zusammenführung bestätigen';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters Kapitel gefunden. $duplicateChapters Duplikate werden verworfen, $keptChapters hinzugefügt.';
  }

  @override
  String get memory_overlay => 'Speichernutzung anzeigen';

  @override
  String get memory_overlay_subtitle =>
      'Live-Anzeige der Speicherauslastung der App. Zum Messen auf dem Gerät: beobachten Sie die Anzeige beim Scrollen in der Bibliothek oder Lesen eines Kapitels.';

  @override
  String get error_reports => 'Fehlerberichte';

  @override
  String get error_reports_subtitle =>
      'Aufgetretene Fehler und Möglichkeit zur Meldung';

  @override
  String get error_reports_empty => 'Keine Fehler aufgetreten.';

  @override
  String get error_reports_likely_cause => 'Wahrscheinliche Ursache';

  @override
  String get error_reports_report => 'Auf GitHub melden';

  @override
  String get error_reports_banner_action => 'Anzeigen';

  @override
  String get error_reports_copy => 'Kopieren';

  @override
  String get error_reports_copied => 'In die Zwischenablage kopiert';

  @override
  String get error_reports_clear => 'Löschen';

  @override
  String get error_reports_extension_failure =>
      'Dies wurde durch eine Erweiterung verursacht, nicht durch Mangayomi. Erweiterungen werden von den Betreibern des Repositories gewartet, aus dem diese Quelle installiert wurde. Der Quellenname und die geöffnete Seite sind hilfreiche Details für einen Fehlerbericht.';

  @override
  String get error_reports_already_reported => 'Bereits gemeldet';

  @override
  String get error_reports_expected_failure =>
      'Dies liegt normalerweise an der Quelle oder am Netzwerk und nicht an der App: ein abgelaufener Link, ein Serverausfall oder ein Verbindungsabbruch. Sollte nur gemeldet werden, wenn es bei einer ansonsten funktionierenden Quelle dauerhaft auftritt.';

  @override
  String get share_unavailable_copied =>
      'Teilen nicht verfügbar, in Zwischenablage kopiert.';

  @override
  String get onboarding_title => 'Willkommen bei Mangayomi';

  @override
  String get onboarding_language_title => 'Wähle deine Sprache';

  @override
  String get onboarding_language_body =>
      'Mangayomi wird in dieser Sprache angezeigt. Du kannst sie später unter Erscheinungsbild ändern.';

  @override
  String get onboarding_nav_grouped_body =>
      'Behalte für jede Bibliothek einen Tab oder fasse sie unter einem Bibliothek-Tab zusammen, mit Aktualisierungen und Verlauf unter einem Aktivität-Tab.';

  @override
  String get onboarding_nav_grouped => 'Gruppierte Tabs';

  @override
  String get onboarding_nav_grouped_inside =>
      'Jeder gruppierte Tab wird oben auf seinem Bildschirm umgeschaltet';

  @override
  String get onboarding_libraries_body =>
      'Wähle aus, was du lesen und ansehen möchtest.';

  @override
  String get onboarding_nav_title => 'Deine Bibliotheken';

  @override
  String get onboarding_nav_split => 'Getrennte Tabs';

  @override
  String get onboarding_next => 'Weiter';

  @override
  String get onboarding_restore => 'Backup wiederherstellen';

  @override
  String get onboarding_or_local => 'Oder vorhandene Dateien nutzen';

  @override
  String get onboarding_local_folder => 'Ordner hinzufügen';

  @override
  String onboarding_local_existing(num count) {
    return '$count Ordner bereits eingerichtet';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, Anime und Novels werden unterstützt.';

  @override
  String get onboarding_local_scanning => 'Ordner wird durchsucht';

  @override
  String onboarding_local_found(num count) {
    return '$count Titel gefunden';
  }

  @override
  String get onboarding_local_remove => 'Ordner entfernen';

  @override
  String get onboarding_local_in_downloads =>
      'Dies ist der Download-Ordner der App.';

  @override
  String get onboarding_local_empty =>
      'Nichts gefunden. Wähle den übergeordneten Ordner.';

  @override
  String get onboarding_repo_failed =>
      'Repository konnte nicht geladen werden.';

  @override
  String get onboarding_repo_title => 'Quelle hinzufügen';

  @override
  String get onboarding_body =>
      'Füge ein Repository hinzu, um Erweiterungen zu installieren.';

  @override
  String get onboarding_add => 'Repository hinzufügen';

  @override
  String get onboarding_skip => 'Jetzt überspringen';

  @override
  String get onboarding_continue => 'Fortfahren';

  @override
  String get onboarding_later =>
      'Kann später unter Einstellungen > Durchsuchen hinzugefügt werden.';

  @override
  String get onboarding_replay => 'Willkommensbildschirm anzeigen';

  @override
  String get onboarding_replay_subtitle =>
      'Öffnet den Einrichtungsbildschirm erneut.';

  @override
  String get missing_source_check_title => 'Auf fehlende Quellen prüfen';

  @override
  String get missing_source_check_subtitle =>
      'Findet Einträge, deren Erweiterung nicht installiert ist.';

  @override
  String get missing_source_check_none_found =>
      'Alle Quellen der Bibliothek sind installiert.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen fehlen',
      one: '1 Quelle fehlt',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return 'Keine $itemType-Quellen installiert.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Fügen Sie unter Durchsuchen ein Repository hinzu und installieren Sie eine Erweiterung dafür.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen',
      one: '1 Quelle',
    );
    return 'Sie haben $_temp0 hierfür, aber es werden nur angepinnte Quellen durchsucht.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Pinnen Sie eine Quelle an oder deaktivieren Sie \"Nur angepinnte Quellen einbeziehen\" in den Durchsuchen-Einstellungen.';

  @override
  String get global_search_all_nsfw =>
      'Alle Ihre Quellen hierfür sind als NSFW markiert und ausgeblendet.';

  @override
  String get global_search_all_nsfw_hint =>
      'Aktivieren Sie NSFW-Quellen in den Durchsuchen-Einstellungen, um sie zu durchsuchen.';

  @override
  String get missing_source_check_result_message =>
      'Diese Einträge verweisen auf nicht installierte Quellen. Tippe auf einen Eintrag zur Migration oder installiere die Erweiterung.';

  @override
  String get related_titles => 'Verwandt';

  @override
  String get related_none =>
      'Keine verwandten Titel für diesen Eintrag gefunden.';

  @override
  String get relation_adaptation => 'Adaption';

  @override
  String get relation_sequel => 'Fortsetzung';

  @override
  String get relation_prequel => 'Prequel';

  @override
  String get relation_parent => 'Hauptgeschichte';

  @override
  String get relation_side_story => 'Nebengeschichte';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Alternative Version';

  @override
  String get auto_library_update => 'Automatische Bibliotheksaktualisierungen';

  @override
  String get auto_library_update_never => 'Nie';

  @override
  String get auto_library_update_12_hours => 'Alle 12 Stunden';

  @override
  String get auto_library_update_daily => 'Täglich';

  @override
  String get auto_library_update_2_days => 'Alle 2 Tage';

  @override
  String get auto_library_update_weekly => 'Wöchentlich';

  @override
  String get auto_library_update_wifi_only => 'Nur über WLAN';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Geplante Aktualisierung bei mobiler Datenverbindung überspringen.';

  @override
  String get library_update_restrictions => 'Beim Aktualisieren überspringen';

  @override
  String get library_update_skip_completed => 'Abgeschlossene Serien';

  @override
  String get library_update_skip_unread => 'Serien mit ungelesenen Kapiteln';

  @override
  String get library_update_skip_not_started => 'Nicht begonnene Serien';

  @override
  String get library_update_restrictions_subtitle =>
      'Gilt für jede Bibliotheksaktualisierung. Kategorien, für die Aktualisierungen übersprungen werden, bleiben auch bei der Aktualisierung der gesamten Bibliothek ausgeschlossen.';

  @override
  String get library_update_restrictions_none => 'Keine';

  @override
  String get padding => 'Abstand';

  @override
  String get page_mode => 'Seitenmodus';

  @override
  String get single_page => 'Einzelseite';

  @override
  String get double_page => 'Doppelseite';

  @override
  String get speed => 'Geschwindigkeit';

  @override
  String get theme_dark => 'Dunkel';

  @override
  String get theme_light => 'Hell';

  @override
  String get theme_black => 'Schwarz';

  @override
  String get theme_sepia => 'Sepia';

  @override
  String get decrease => 'Verringern';

  @override
  String get increase => 'Erhöhen';

  @override
  String get chapter_swipe_actions => 'Wischaktionen für Kapitel';

  @override
  String get chapter_swipe_start => 'Nach rechts wischen';

  @override
  String get chapter_swipe_end => 'Nach links wischen';

  @override
  String get chapter_swipe_toggle_bookmark => 'Lesezeichen umschalten';

  @override
  String get chapter_swipe_toggle_read => 'Gelesen/Ungelesen umschalten';

  @override
  String get chapter_swipe_download => 'Herunterladen';

  @override
  String get chapter_swipe_disabled => 'Deaktiviert';

  @override
  String get update_errors => 'Aktualisierungsfehler';

  @override
  String get no_update_errors => 'Keine Aktualisierungsfehler';

  @override
  String get clear_all => 'Alle löschen';

  @override
  String get dismiss => 'Schließen';

  @override
  String get previous_episode => 'Vorherige Folge';

  @override
  String get clear_logs => 'Protokolle löschen';

  @override
  String get bold => 'Fett';

  @override
  String get italic => 'Kursiv';

  @override
  String get color_yellow => 'Gelb';

  @override
  String get color_cyan => 'Cyan';

  @override
  String get color_green => 'Grün';

  @override
  String get color_orange => 'Orange';

  @override
  String get continue_watching => 'Weiterschauen';

  @override
  String get search_your_anime => 'Deine Anime durchsuchen';

  @override
  String get category => 'Kategorie';

  @override
  String get hidden_categories => 'Ausgeblendete Kategorien';

  @override
  String get new_category => 'Neue Kategorie';

  @override
  String get local => 'Lokal';

  @override
  String get tv_home_rows => 'Reihen';

  @override
  String get genre_rows => 'Genre-Reihen';

  @override
  String get share_backup_file => 'Mangayomi-Sicherung teilen';

  @override
  String get close => 'Schließen';

  @override
  String get migrate_source => 'Quelle migrieren';

  @override
  String get cloudflare_bypass_proxy => 'Proxy zur Cloudflare-Umgehung';

  @override
  String get custom_doh_url => 'Eigene DoH-URL';

  @override
  String get custom_doh_url_helper => 'Muss ein https-DoH-Endpunkt (JSON) sein';

  @override
  String get anime_only_tv_layout => 'TV-Layout nur für Anime';

  @override
  String get anime_only_beta => 'Nur Anime (Beta)';

  @override
  String get tv_home_beta => 'TV-Startseite (Beta)';

  @override
  String get tv_player_beta => 'TV-Player (Beta)';

  @override
  String get mark_as_read => 'Als gelesen markieren';

  @override
  String get mark_as_unread => 'Als ungelesen markieren';

  @override
  String get mark_as_seen => 'Als gesehen markieren';

  @override
  String get mark_as_unseen => 'Als ungesehen markieren';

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
  String get bookmark => 'Lesezeichen';

  @override
  String get remove_bookmark => 'Lesezeichen entfernen';

  @override
  String get previous_chapter => 'Vorheriges Kapitel';

  @override
  String get pin => 'Anheften';

  @override
  String get unpin => 'Unpin';

  @override
  String get go_forward => 'Vorwärts';

  @override
  String get invert_selection => 'Auswahl umkehren';

  @override
  String get select_between => 'Dazwischen auswählen';

  @override
  String get show_password => 'Passwort anzeigen';

  @override
  String get hide_password => 'Passwort verbergen';

  @override
  String get always_on_top => 'Immer im Vordergrund';

  @override
  String get mute => 'Stummschalten';

  @override
  String get unmute => 'Ton an';

  @override
  String get exit_fullscreen => 'Vollbild beenden';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get switch_tracker => 'Tracker wechseln';

  @override
  String get rename => 'Umbenennen';

  @override
  String get show_category => 'Kategorie anzeigen';

  @override
  String get hide_category => 'Kategorie ausblenden';

  @override
  String get skip_updates => 'Beim Aktualisieren der Bibliothek überspringen';

  @override
  String get show_repository => 'Repository anzeigen';

  @override
  String get hide_repository => 'Repository ausblenden';

  @override
  String get set_as_default => 'Als Standard festlegen';

  @override
  String get change_display_mode => 'Anzeigemodus ändern';

  @override
  String get back_to_results => 'Zurück zu den Ergebnissen';

  @override
  String get activity => 'Aktivität';

  @override
  String get group_nav_destinations => 'Navigation gruppieren';

  @override
  String get group_nav_destinations_subtitle =>
      'Ein Bibliothek-Tab mit Umschalter für Manga, Anime und Romane und ein Aktivität-Tab für Neuigkeiten und Verlauf';

  @override
  String get continue_reading => 'Weiter';

  @override
  String get show_continue_shelf => 'Zeigen, was du gerade liest';

  @override
  String get show_active_filters => 'Aktive Filter anzeigen';

  @override
  String get excluded => 'Ausgeschlossen';

  @override
  String get remove_filter => 'Filter entfernen';

  @override
  String get current_chapter => 'Aktuelles Kapitel';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'Serie';

  @override
  String get chapters_read => 'Gelesene Kapitel';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'Einstellungen durchsuchen';

  @override
  String get search_settings_hint =>
      'Gib den Namen einer Einstellung oder ein Wort aus ihrer Beschreibung ein';

  @override
  String reading_mode_for(String name) {
    return 'Lesemodus für $name';
  }

  @override
  String default_is(String name) {
    return 'Standard: $name';
  }

  @override
  String get use_default => 'Standard verwenden';

  @override
  String get is_the_default => 'Das ist dein Standard-Lesemodus';

  @override
  String get page_layout => 'Seitenlayout und Zoom';

  @override
  String get reader_section_mode_summary =>
      'Standardmodus, Skalierung, Hintergrund, Vorladen, Vollbild';

  @override
  String get reader_section_layout_summary =>
      'Breite Seiten, Doppelseiten, Zoom im Querformat';

  @override
  String get reader_section_navigation_summary =>
      'Tippzonen, Layout, Menü ausblenden, Seitenblitz';

  @override
  String get reader_section_swipe_summary =>
      'Was ein Wischen über ein Kapitel in einer Liste bewirkt';

  @override
  String get all_reader_settings => 'Alle Lesereinstellungen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get removed_from_history => 'Aus dem Verlauf entfernt';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Kapitel',
      one: '1 neues Kapitel',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => 'Weiß';

  @override
  String get page_color_black => 'Schwarz';

  @override
  String get page_color_night => 'Nacht';

  @override
  String get page_color_sepia => 'Sepia';

  @override
  String get page_color_coffee => 'Kaffee';

  @override
  String get page_color_silver => 'Silber';

  @override
  String get page_color_graphite => 'Graphit';

  @override
  String get page_color_mist => 'Nebel';

  @override
  String get page_color_paper => 'Papier';

  @override
  String get page_color_sky => 'Himmel';

  @override
  String get page_color_mint => 'Minze';

  @override
  String get page_color_honey => 'Honig';

  @override
  String next_episode_in(int seconds) {
    return 'Nächste Folge in $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Bei dieser Folge bleiben';

  @override
  String get got_it => 'Verstanden';

  @override
  String get gesture_brightness =>
      'Links nach oben oder unten wischen für die Helligkeit';

  @override
  String get gesture_volume =>
      'Rechts nach oben oder unten wischen für die Lautstärke';

  @override
  String get gesture_double_tap_skip =>
      'Doppelt auf eine Seite tippen, um zurück- oder vorzuspringen';

  @override
  String get gesture_drag_seek => 'Seitwärts ziehen, um im Video zu springen';

  @override
  String get gesture_long_press_speed => 'Gedrückt halten zum Beschleunigen';

  @override
  String get tap_to_continue => 'Irgendwo tippen, um fortzufahren';

  @override
  String get empty_library_hint =>
      'Finde eine Serie unter Durchsuchen und füge sie deiner Bibliothek hinzu.';

  @override
  String get more_filters => 'Weitere Filter';

  @override
  String get resume_all_downloads => 'Alle Downloads fortsetzen';

  @override
  String get download_failed => 'Fehlgeschlagen';

  @override
  String get download_all => 'Alle herunterladen';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel in der Warteschlange',
      one: '1 Kapitel in der Warteschlange',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return '$count ausgewählt';
  }

  @override
  String get settings_general_summary =>
      'Sprache, Bibliotheksaktualisierungen, Netzwerk';

  @override
  String get settings_appearance_summary =>
      'Design, Palette, Navigation, Schrift';

  @override
  String get settings_novel_reader_summary => 'Schrift, Seitenfarbe, Vorlesen';

  @override
  String get settings_player_summary =>
      'Wiedergabe, Untertitel, Audio, Decoder';

  @override
  String get settings_downloads_summary =>
      'Speicherort, nur WLAN, gleichzeitige Downloads';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu und mehr';

  @override
  String get settings_syncing_summary =>
      'Halte deinen Fortschritt auf deinem eigenen Server synchron';

  @override
  String get settings_browse_summary => 'Erweiterungen, Repositorys, Quellen';

  @override
  String get settings_security_summary => 'App-Sperre';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary => 'Version, Updates, Fehlerberichte';

  @override
  String minutes_left(int minutes) {
    return '≈ noch $minutes Min.';
  }

  @override
  String get group_playback => 'Wiedergabe';

  @override
  String get group_subtitles => 'Untertitel';

  @override
  String get group_screen => 'Bildschirm';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Unbekannter Sprachcode: $codes';
  }

  @override
  String get group_network => 'Netzwerk';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Gib eine URL ein, die mit $scheme beginnt';
  }

  @override
  String get group_cleanup => 'Aufräumen';

  @override
  String remove_entries_confirm(int n) {
    return '$n Einträge und ihren Verlauf entfernen? Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get group_library_maintenance => 'Bibliothekspflege';

  @override
  String get group_diagnostics => 'Diagnose';

  @override
  String get update_no_notes => 'Keine Versionshinweise.';

  @override
  String update_download_failed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get update_network_error => 'Netzwerkfehler beim Herunterladen.';

  @override
  String get update_write_failed =>
      'Die APK-Datei konnte nicht geschrieben werden.';

  @override
  String get update_later => 'Später';

  @override
  String get update_installed_version => 'Installiert';

  @override
  String get update_new_version => 'Neue Version';

  @override
  String update_published(String date) {
    return 'Veröffentlicht am $date';
  }

  @override
  String get update_pre_release => 'Vorabversion';

  @override
  String get update_notes_features => 'Neu';

  @override
  String get update_notes_fixes => 'Fehlerbehebungen';

  @override
  String get update_notes_other => 'Verbesserungen';

  @override
  String get update_hint_install =>
      'Die App lädt das Update herunter, dann bittet Android dich, die Installation zu bestätigen. Deine Bibliothek bleibt unverändert.';

  @override
  String get update_hint_browser =>
      'Die Versionsseite öffnet sich im Browser: Lade dort die Datei für dein System herunter und installiere sie.';

  @override
  String get update_hint_ios =>
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

  @override
  String get update_downloading => 'Wird heruntergeladen…';

  @override
  String get update_installing => 'Installationsprogramm wird geöffnet…';

  @override
  String get update_install_failed =>
      'Das Installationsprogramm konnte nicht geöffnet werden.';

  @override
  String get update_browser_failed =>
      'Der Browser konnte nicht geöffnet werden.';

  @override
  String get deselect_all => 'Auswahl aufheben';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge konnten nicht aktualisiert werden',
      one: '1 Eintrag konnte nicht aktualisiert werden',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Aufsteigend';

  @override
  String get sort_descending => 'Absteigend';

  @override
  String get not_downloaded => 'Nicht heruntergeladen';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge getrackt',
      one: '1 Eintrag getrackt',
      zero: 'Noch nichts getrackt',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Kein Tracker verbunden';

  @override
  String get no_tracker_connected_message =>
      'Melde dich unter Einstellungen › Tracking bei einem Dienst an, um seine Listen hier zu sehen.';

  @override
  String get edit_metadata => 'Metadaten bearbeiten';

  @override
  String get group_modes => 'Modi';

  @override
  String get group_app => 'App';

  @override
  String get group_sources_services => 'Quellen und Dienste';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen',
      one: '1 Quelle',
      zero: 'Keine Quellen',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'An: der Player für die TV-Fernbedienung. Aus: der ursprüngliche Player.';

  @override
  String get anime_only_beta_subtitle =>
      'Manga und Romane in der ganzen App ausblenden. Ausschalten, um alles zu zeigen.';

  @override
  String download_queue_start_failed(String error) {
    return 'Die Download-Warteschlange konnte nicht gestartet werden: $error';
  }

  @override
  String get group_interface => 'Oberfläche';

  @override
  String get group_navigation => 'Navigation';

  @override
  String get tv_home_beta_subtitle =>
      'Eine Anime-Startseite in Reihen (Weiterschauen, neue Folgen, Kategorien) statt des flachen Rasters';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Optionale FlareSolverr- oder Byparr-Adresse';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Ein FlareSolverr- oder Byparr-Endpunkt. Leer lassen, um ihn auszuschalten.';

  @override
  String get group_explore => 'Entdecken';

  @override
  String get explore_recommendations_subtitle => 'Titel wie dieser';

  @override
  String get explore_related_subtitle =>
      'Adaptionen, Spin-offs und andere Fassungen';

  @override
  String get explore_watch_order_subtitle =>
      'Die Reihenfolge, um die ganze Geschichte zu sehen';

  @override
  String get explore_sequels_subtitle => 'Was danach kommt, von deinem Tracker';

  @override
  String get tap_zone_menu => 'Menü';

  @override
  String get tap_zone_previous => 'Zurück';

  @override
  String get tap_zone_next => 'Weiter';

  @override
  String get back_to_series => 'Zurück zur Serie';

  @override
  String get keyboard_shortcuts => 'Tastenkürzel';

  @override
  String get shortcut_previous_page => 'Vorherige Seite';

  @override
  String get shortcut_next_page => 'Nächste Seite';

  @override
  String get shortcut_toggle_bars => 'Leisten ein- oder ausblenden';

  @override
  String get shortcut_zoom_in => 'Vergrößern';

  @override
  String get shortcut_zoom_out => 'Verkleinern';

  @override
  String get shortcut_zoom_reset => 'Seite einpassen';

  @override
  String get shortcut_wheel_zoom => 'Mit der Maus zoomen';

  @override
  String get mouse_wheel => 'Mausrad';

  @override
  String get shortcut_leave => 'Leser verlassen';

  @override
  String get shortcut_show => 'Diese Kürzel anzeigen';

  @override
  String get color_red => 'Rot';

  @override
  String get color_blue => 'Blau';

  @override
  String get color_opacity => 'Deckkraft';

  @override
  String get volume_keys_paging => 'Mit den Lautstärketasten blättern';

  @override
  String get volume_keys_paging_ios =>
      'Die Lautstärke wird beim Lesen auf halb gehalten, damit beide Tasten funktionieren, und beim Verlassen wiederhergestellt.';

  @override
  String get volume_keys_inverted => 'Lautstärketasten umkehren';

  @override
  String get reader_orientation => 'Bildschirmausrichtung';

  @override
  String get orientation_free => 'Dem Gerät folgen';

  @override
  String get orientation_portrait => 'Hochformat';

  @override
  String get orientation_landscape => 'Querformat';

  @override
  String get screen_brightness => 'Bildschirmhelligkeit';

  @override
  String get screen_brightness_system => 'Folgt dem System';

  @override
  String get shortcut_play_pause => 'Abspielen oder pausieren';

  @override
  String shortcut_seek_back(int n) {
    return '$n s zurück';
  }

  @override
  String shortcut_seek_forward(int n) {
    return '$n s vor';
  }

  @override
  String get shortcut_volume_up => 'Lauter';

  @override
  String get shortcut_volume_down => 'Leiser';

  @override
  String get shortcut_mute => 'Stumm oder Ton an';

  @override
  String shortcut_skip_intro(int n) {
    return 'Intro überspringen ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Vorheriges Bild';

  @override
  String get shortcut_next_frame => 'Nächstes Bild';

  @override
  String get shortcut_shaders => 'Anime4K-Shader';

  @override
  String get shortcut_shaders_off => 'Shader aus';

  @override
  String get autoplay_next => 'Nächste Folge automatisch abspielen';

  @override
  String get subtitle_preview_sample => 'Die Reise geht weiter.';

  @override
  String get text_style => 'Stil';

  @override
  String get code_editor => 'Code-Editor';

  @override
  String get code_view_code => 'Code';

  @override
  String get code_view_test => 'Test';

  @override
  String get code_view_console => 'Konsole';

  @override
  String get code_function => 'Funktion';

  @override
  String get code_page => 'Seite';

  @override
  String get code_query => 'Suchbegriff';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Ausführen';

  @override
  String get code_executing => 'Wird ausgeführt…';

  @override
  String get code_no_result => 'Noch kein Ergebnis';

  @override
  String get code_no_result_message =>
      'Führe eine Funktion aus, um zu sehen, was sie zurückgibt.';

  @override
  String get code_console => 'Konsole';

  @override
  String get code_no_logs => 'Noch keine Protokolle';

  @override
  String get tv_empty_anime_library => 'Deine Anime-Bibliothek ist leer';

  @override
  String get tv_empty_anime_library_hint =>
      'Füge Anime unter Durchsuchen hinzu, um deine Startseite zu füllen';

  @override
  String get browse_anime => 'Anime durchsuchen';

  @override
  String get no_episodes_yet => 'Noch keine Folgen';

  @override
  String get filler => 'Filler';

  @override
  String get obsolete => 'Veraltet';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Tage',
      one: 'Jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'Keine Schätzung';

  @override
  String get group_reading => 'Lesen';

  @override
  String get group_reading_watching => 'Lesen und Schauen';

  @override
  String get novel_reader => 'Romanleser';

  @override
  String get all_languages => 'Alle Sprachen';

  @override
  String get calendar_format_month => 'Monat';

  @override
  String get calendar_format_two_weeks => '2 Wochen';

  @override
  String get calendar_format_week => 'Woche';

  @override
  String get read_count => 'Gelesen';

  @override
  String get watched_count => 'Gesehen';

  @override
  String get source_code_error_title => 'Der Code dieser Quelle lief nicht';

  @override
  String source_code_error_failed(String what) {
    return '$what fehlgeschlagen: Der Bildschirm nutzt einen Ersatz, damit es weitergeht';
  }

  @override
  String get copy_error => 'Kopieren';

  @override
  String get error_copied => 'Fehler kopiert';

  @override
  String get no_categories_yet => 'Noch keine Kategorien';

  @override
  String get no_categories_yet_message =>
      'Ordne deine Bibliothek in Kategorien, die du selbst benennst und sortierst.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Tasten des Lesers und des Players neu belegen';

  @override
  String get shortcut_reset_all => 'Alle Tastenkürzel zurücksetzen';

  @override
  String get shortcut_press_key => 'Drücke eine Taste…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Bereits belegt durch: $action';
  }

  @override
  String get external_browser => 'Externe Links öffnen mit';

  @override
  String get system_default => 'Systemstandard';

  @override
  String get no_browsers_detected => 'Keine Browser gefunden';

  @override
  String get on_this_device => 'Auf diesem Gerät';

  @override
  String get local_tracking => 'Auf diesem Gerät verfolgen';

  @override
  String get local_tracking_desc =>
      'Speichert Status, Fortschritt, Bewertung und Daten jeder Serie hier, ohne Konto. Es wird nichts übertragen. Beim Ausschalten bleibt alles Gespeicherte erhalten.';

  @override
  String get track_add_one => 'Eins mehr';

  @override
  String get track_change_match => 'Zuordnung ändern';

  @override
  String get track_remove => 'Nicht mehr verfolgen';

  @override
  String get track_remove_local_msg =>
      'Status, Fortschritt, Bewertung und Daten werden von diesem Gerät gelöscht.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'Der Eintrag bleibt auf $tracker bestehen: Hier wird nur die Verknüpfung mit dieser Serie entfernt.';
  }

  @override
  String update_from_repo(String repo) {
    return 'Von $repo';
  }

  @override
  String get update_from_other_repo =>
      'Aus einem anderen Repository aktualisieren?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name wurde aus $origin installiert. Version $version stammt aus $other: Nach der Installation bezieht $name seine Updates aus $other. Fahre nur fort, wenn du diesem Repository vertraust.';
  }

  @override
  String get update_all_foreign =>
      'Einige Updates stammen aus einem anderen Repository';

  @override
  String get update_all_foreign_msg =>
      'Nach dem Update beziehen diese Erweiterungen ihre Updates aus dem neuen Repository. Schließe sie nur ein, wenn du ihm vertraust.';

  @override
  String get update_all_skip_foreign => 'Nur aus dem eigenen Repository';

  @override
  String get device_sync => 'Zwischen deinen Geräten synchronisieren';

  @override
  String get device_sync_summary =>
      'Kein Server nötig: Eines deiner Geräte ist der Host, die anderen koppeln sich damit';

  @override
  String get device_sync_host_section => 'Dieses Gerät als Host';

  @override
  String get device_sync_host => 'Synchronisierung auf diesem Gerät hosten';

  @override
  String get device_sync_host_info =>
      'Deine anderen Geräte synchronisieren sich über dein lokales Netzwerk oder Tailscale mit diesem, verschlüsselt und erst nach dem Koppeln. Lass die App auf diesem Gerät geöffnet, damit sie synchronisieren können.';

  @override
  String device_sync_host_running(String port) {
    return 'Lauscht auf Port $port';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Host konnte nicht gestartet werden: $error';
  }

  @override
  String get device_sync_add_device => 'Gerät hinzufügen';

  @override
  String get device_sync_paired_devices => 'Gekoppelte Geräte';

  @override
  String get device_sync_no_paired => 'Noch kein Gerät gekoppelt';

  @override
  String device_sync_paired_on(String date) {
    return 'Gekoppelt am $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return '$name entfernen?';
  }

  @override
  String get device_sync_forget_message =>
      'Dieses Gerät akzeptiert es ab sofort nicht mehr. Es kann sich später mit einem neuen QR-Code wieder koppeln.';

  @override
  String get device_sync_join_section => 'Einem Host beitreten';

  @override
  String get device_sync_join_info =>
      'Kopple dich mit dem Gerät, das die Synchronisierung hostet. Seinen QR-Code findest du dort unter „Gerät hinzufügen“.';

  @override
  String get device_sync_scan => 'QR-Code des Hosts scannen';

  @override
  String get device_sync_paste => 'Kopplungslink einfügen';

  @override
  String get device_sync_link => 'Kopplungslink';

  @override
  String get device_sync_link_invalid => 'Das ist kein Kopplungslink';

  @override
  String get device_sync_pair => 'Koppeln';

  @override
  String get device_sync_pairing =>
      'Kopplung … akzeptiere dieses Gerät auf dem Host';

  @override
  String get device_sync_paired => 'Mit dem Host gekoppelt';

  @override
  String get device_sync_wrong_code =>
      'Falscher Code. Zeige auf dem Host einen neuen QR-Code an und versuche es erneut.';

  @override
  String get device_sync_refused =>
      'Der Host hat dieses Gerät abgelehnt, oder der Code ist abgelaufen.';

  @override
  String get device_sync_unreachable =>
      'Host nicht erreichbar. Beide Geräte müssen im selben Netzwerk sein.';

  @override
  String get device_sync_invite_info =>
      'Öffne auf dem anderen Gerät Einstellungen → Synchronisierung → Zwischen deinen Geräten synchronisieren und scanne diesen Code oder füge den Link ein. Er funktioniert einmal, 5 Minuten lang.';

  @override
  String get device_sync_copy_link => 'Link kopieren';

  @override
  String get device_sync_link_copied => 'Link kopiert';

  @override
  String get device_sync_no_network =>
      'Dieses Gerät ist in keinem lokalen Netzwerk, daher kann kein anderes Gerät es erreichen.';

  @override
  String get device_sync_allow_title => 'Dieses Gerät zulassen?';

  @override
  String device_sync_allow_message(String name) {
    return '„$name“ möchte sich mit diesem Gerät synchronisieren. Lass es nur zu, wenn es dir gehört.';
  }

  @override
  String get device_sync_allow => 'Zulassen';

  @override
  String get device_sync_deny => 'Ablehnen';

  @override
  String get device_sync_switch_title =>
      'Ändern, womit dieses Gerät synchronisiert?';

  @override
  String device_sync_switch_message(String server) {
    return 'Dieses Gerät synchronisiert sich nicht mehr mit $server. Nichts wird gelöscht, weder hier noch dort.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Synchronisiert mit dem Host unter $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Synchronisiert mit dem Host dieses Geräts';

  @override
  String get device_sync_leave => 'Synchronisierung mit dem Host beenden';

  @override
  String get device_sync_stop_host_title => 'Hosten beenden?';

  @override
  String get device_sync_stop_host_message =>
      'Deine anderen Geräte können erst wieder synchronisieren, wenn er wieder läuft. Was der Host gespeichert hat, bleibt auf diesem Gerät.';

  @override
  String get device_sync_scan_hint =>
      'Richte die Kamera auf den QR-Code des Hosts';

  @override
  String sync_refused(String what) {
    return 'Die Synchronisierung wurde wegen $what abgelehnt. Aktualisiere Mangayomi und den Sync-Server und versuche es dann erneut.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Diese Elemente sind zu lang zum Synchronisieren und wurden ausgelassen: $items';
  }

  @override
  String get missing_chapters_title => 'Fehlende Kapitel';

  @override
  String get missing_episodes_title => 'Fehlende Episoden';

  @override
  String get missing_chapters_info =>
      'Kein Kapitel dieser Serie trägt diese Nummern. Die Quelle hat sie vielleicht nicht oder hat sie anders nummeriert.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kapitel $numbers fehlen',
      one: 'Kapitel $numbers fehlt',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Das nächste Kapitel ist $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Vor fehlenden Kapiteln warnen';

  @override
  String get warn_missing_chapters_subtitle =>
      'Vor dem Wechsel zum nächsten Kapitel anzeigen, welche Kapitelnummern übersprungen werden.';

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
