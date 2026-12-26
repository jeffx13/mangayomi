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
  String get updates => 'Updates';

  @override
  String get history => 'Verlauf';

  @override
  String get browse => 'Durchsuchen';

  @override
  String get more => 'Mehr';

  @override
  String get show_more => 'Mehr anzeigen';

  @override
  String get show_less => 'Weniger anzeigen';

  @override
  String get open_random_entry => 'Zufälligen Titel öffnen';

  @override
  String get import => 'Importieren';

  @override
  String get open_video_files => 'Videodateien öffnen';

  @override
  String get filter => 'Filter';

  @override
  String get ignore_filters => 'Filter ignorieren';

  @override
  String get downloaded => 'Heruntergeladen';

  @override
  String get unread => 'Ungelesen';

  @override
  String get unwatched => 'Ungesehen';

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
  String get last_update_check => 'Letzte Update-Prüfung';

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
          'Du löschst alle $count $entryTypePlural dieses Titels aus der Bibliothek.',
      one:
          'Du löschst alles, was von diesem Titel in der Bibliothek ist: 1 $entryType.',
    );
    return '$_temp0\nDadurch wird auch der Titel aus deiner Bibliothek entfernt.\n\nHinweis: Die Dateien selbst werden nicht gelöscht.';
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
  String get compact_grid => 'Kompaktes Raster';

  @override
  String get compression_level => 'Kompressionsstufe';

  @override
  String compression_info(Object level) {
    return 'Je höher die Kompression, desto weniger Platz nimmt die Backup-Datei ein, benötigt aber mehr CPU. Standard: $level';
  }

  @override
  String get comfortable_grid => 'Komfortables Raster';

  @override
  String get cover_only_grid => 'Nur-Cover-Raster';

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
  String get tabs => 'Tabs';

  @override
  String get show_category_tabs => 'Kategorietabs anzeigen';

  @override
  String get show_numbers_of_items => 'Anzahl der Einträge anzeigen';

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
  String get no_recent_updates => 'Keine neuen Updates';

  @override
  String get remove_everything => 'Alles entfernen';

  @override
  String get read_again => 'Erneut lesen';

  @override
  String get watch_again => 'Erneut ansehen';

  @override
  String remove_history_msg(String tab) {
    return 'Verlauf im Tab $tab entfernen? Die anderen Tabs behalten ihren.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Updates im Tab $tab entfernen? Die anderen Tabs behalten ihre.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Fertig';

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
  String update_named(String name) {
    return '$name aktualisieren';
  }

  @override
  String get latest => 'Neueste';

  @override
  String get extensions => 'Erweiterungen';

  @override
  String get no_extension_repositories => 'Noch kein Erweiterungs-Repository';

  @override
  String get add_repository => 'Repository hinzufügen';

  @override
  String get no_extensions_listed => 'Keine Erweiterung vorhanden';

  @override
  String get manage_repositories => 'Repositorys';

  @override
  String get migrate => 'Quelle wechseln';

  @override
  String get mass_migration_title => 'Quelle für alle wechseln';

  @override
  String get mass_migration_leave_title => 'Quellenwechsel abbrechen?';

  @override
  String get mass_migration_leave_msg =>
      'Bereits gewechselte Titel bleiben so, die übrigen bleiben unverändert.';

  @override
  String get mass_migration_preview_items => 'Titel auswählen';

  @override
  String get mass_migration_destination_source => 'Neue Quelle';

  @override
  String get mass_migration_no_library_items =>
      'Keine Titel in deiner Bibliothek';

  @override
  String get mass_migration_no_destination_sources =>
      'Keine anderen Quellen installiert.';

  @override
  String get mass_migration_installed => 'Installiert';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Neue Quelle wählen';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Suche Übereinstimmungen in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Titel $current von $total';
  }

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
    return 'Zum Wechseln: $count';
  }

  @override
  String get mass_migration_finish_review => 'Überprüfung abschließen';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Quelle von $count wechseln';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Wechsel zu $source';
  }

  @override
  String get mass_migration_no_items_selected => 'Keine Titel ausgewählt.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Titel $current von $total wird gewechselt';
  }

  @override
  String get mass_migration_complete => 'Quellen gewechselt';

  @override
  String get mass_migration_complete_success_message =>
      'Alle ausgewählten Titel haben ihre neue Quelle.';

  @override
  String get mass_migration_complete_partial_message =>
      'Fertig, aber ein paar Titel musst du noch ansehen.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Verarbeitet';

  @override
  String get mass_migration_matched => 'Übereinstimmend';

  @override
  String get mass_migration_migrated => 'Gewechselt';

  @override
  String get mass_migration_skipped => 'Übersprungen';

  @override
  String get mass_migration_failed => 'Fehlgeschlagen';

  @override
  String get mass_migration_failed_items => 'Fehlgeschlagene Titel';

  @override
  String get mass_migration_exit => 'Fertig';

  @override
  String get mass_migration_no_destination_match =>
      'Keine Ziel-Übereinstimmung gefunden';

  @override
  String get mass_migration_no_destination_chapters =>
      'Die neue Quelle hat keine Kapitel, daher kann die Quelle dieses Titels nicht gewechselt werden.';

  @override
  String get mass_migration_no_destination_episodes =>
      'Die neue Quelle hat keine Episoden, daher kann die Quelle dieses Titels nicht gewechselt werden.';

  @override
  String mass_migration_query(Object query) {
    return 'Abfrage: $query';
  }

  @override
  String get mass_migration_skip => 'Überspringen';

  @override
  String get mass_migration_loading => 'Lade...';

  @override
  String get loading => 'Wird geladen';

  @override
  String get mass_migration_choose_another_result => 'Anderes Ergebnis wählen';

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
  String get migrate_confirm => 'Quelle wechseln?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, zuletzt: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Bei dir: $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Bei dir: $count, gelesen bis $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Beim Quellenwechsel werden die Downloads der alten Titel gelöscht.',
      one:
          'Beim Quellenwechsel werden die Downloads des alten Titels gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Lesezeichen, Markierungen und Notizen von $chapters, die dort fehlen, gehen verloren.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episoden $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Kapitel $first–$last';
  }

  @override
  String get clean_database => 'Datenbank säubern';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x Einträge',
      one: '1 Eintrag',
    );
    return 'Datenbank bereinigt! $_temp0 entfernt';
  }

  @override
  String get clean_database_desc =>
      'Entfernt Titel, die nicht in der Bibliothek sind, samt ihrem Verlauf. Lokale Dateien bleiben.';

  @override
  String get incognito_mode => 'Inkognito-Modus';

  @override
  String get incognito_mode_description => 'Pausiert den Leseverlauf';

  @override
  String mode_turned_off(String mode) {
    return '$mode: ausgeschaltet';
  }

  @override
  String get downloaded_only => 'Nur Downloads';

  @override
  String get downloaded_only_description =>
      'Nur heruntergeladene Titel in deiner Bibliothek anzeigen';

  @override
  String get download_queue => 'Download-Warteschlange';

  @override
  String get categories => 'Kategorien';

  @override
  String get statistics => 'Statistiken';

  @override
  String get stats_days => 'Tage';

  @override
  String get stats_week => 'Woche';

  @override
  String get stats_month => 'Monat';

  @override
  String get stats_year => 'Jahr';

  @override
  String get stats_this_week => 'Diese Woche';

  @override
  String get stats_week_figure => 'diese Woche';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Diesen Monat';

  @override
  String get stats_this_year => 'Dieses Jahr';

  @override
  String get stats_in_a_row => 'in Folge';

  @override
  String get stats_words_saved => 'Wörter gespeichert';

  @override
  String get stats_minutes_a_day => 'Minuten pro Tag';

  @override
  String get stats_hours_a_month => 'Stunden pro Monat';

  @override
  String stats_counted_since(String date) {
    return 'Gezählt seit $date. Von davor ist nichts bekannt.';
  }

  @override
  String get stats_nothing => 'Nichts gelesen oder angesehen';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Zeichen',
      one: '$countString Zeichen',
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
      other: '$countString Wörter',
      one: '$countString Wort',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Hörbuch';

  @override
  String get settings => 'Einstellungen';

  @override
  String get about => 'Über';

  @override
  String get open_source_licenses => 'Open-Source-Lizenzen';

  @override
  String get open_source_licenses_subtitle =>
      'Die Pakete, mit denen Tabiyomi erstellt wurde, und ihre Lizenzen';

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
  String get update_these_titles => 'Diese Titel aktualisieren';

  @override
  String get show_in_the_library => 'In der Bibliothek zeigen';

  @override
  String get all_categories => 'Alle Kategorien';

  @override
  String get all_categories_hint => 'Sortieren, hinzufügen, löschen';

  @override
  String category_hidden(String name) {
    return '„$name“ ausgeblendet';
  }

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
  String get default_subtitle_language => 'Standardsprache für Untertitel';

  @override
  String get appearance => 'Aussehen';

  @override
  String get theme => 'Design';

  @override
  String get dark_mode => 'Dunkler Modus';

  @override
  String get follow_system_theme => 'Wie das Gerät';

  @override
  String get on => 'An';

  @override
  String get off => 'Aus';

  @override
  String get pure_black_dark_mode => 'Reines Schwarz';

  @override
  String get tint_surfaces_with_palette => 'Hintergründe tönen';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Färbt auch Hintergründe, Karten und Leisten, nicht nur Tasten';

  @override
  String get timestamp => 'Datumsangaben';

  @override
  String get relative_timestamp => 'Relative Daten';

  @override
  String get relative_timestamp_short => 'Kurz (Heute, Gestern)';

  @override
  String get relative_timestamp_long => 'Lang (vor 3 Tagen)';

  @override
  String get date_format => 'Datumsformat';

  @override
  String get reader => 'Reader';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get reader_subtitle => 'Anzeige, Seiten, Bedienung, Kapitel';

  @override
  String get reading_mode_vertical => 'Vertikal';

  @override
  String get reading_mode_left_to_right => 'Links nach Rechts';

  @override
  String get reading_mode_right_to_left => 'Rechts nach Links';

  @override
  String get reading_mode_vertical_continuous => 'Vertikal fortlaufend';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Doppel-Tipp-Animationsgeschwindigkeit';

  @override
  String get double_tap => 'Doppeltippen';

  @override
  String get zoom => 'Zoomen';

  @override
  String get panel_by_panel => 'Bild für Bild';

  @override
  String get sharpen_pages => 'Unscharfe Seiten schärfen';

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
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'Auf meinem iPad',
      'other': 'Auf meinem iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Nur über WLAN';

  @override
  String get save_as_cbz_archive => 'Als CBZ-Archiv speichern';

  @override
  String get delete_download_after_reading =>
      'Download nach Lesen oder Ansehen löschen';

  @override
  String get delete_after_reading_slot =>
      'Welches Kapitel / welche Episode löschen';

  @override
  String get delete_after_reading_last => 'Das gerade gelesene/gesehene';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kapitel/Episoden zurück',
      one: '1 Kapitel/Episode zurück',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Behältst du ein paar fertige Kapitel oder Episoden, kannst du offline zu ihnen zurückkehren.';

  @override
  String get delete_bookmarked_after_reading =>
      'Auch Kapitel/Episoden mit Lesezeichen löschen';

  @override
  String get auto_download => 'Automatischer Download';

  @override
  String get download_new_chapters => 'Neue Kapitel herunterladen';

  @override
  String get download_new_chapters_subtitle =>
      'Nach einer Bibliotheksaktualisierung werden die neuen ungelesenen Kapitel von Serien aus der Bibliothek zum Download vorgemerkt';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nächste $n Kapitel',
      one: 'Nächstes Kapitel',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Beim Ansehen vorausladen';

  @override
  String get download_ahead_watching_subtitle =>
      'Wenn du eine geladene Episode einer Serie aus der Bibliothek ansiehst, werden die nächsten ungesehenen geladen.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nächste $n Episoden',
      one: 'Nächste Episode',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Gleichzeitige Downloads';

  @override
  String get only_include_pinned_sources => 'Nur fixierte Quellen einbeziehen';

  @override
  String get nsfw_sources => 'NSFW-Quellen (18+)';

  @override
  String get nsfw_sources_show => 'In Quellen- und Erweiterungslisten anzeigen';

  @override
  String get nsfw_sources_info =>
      'Dies verhindert nicht, dass inoffizielle oder möglicherweise falsch gekennzeichnete Erweiterungen NSFW (18+) Inhalte in der App anzeigen';

  @override
  String get version => 'Version';

  @override
  String get check_for_update => 'Nach Updates suchen';

  @override
  String get release_notes => 'Versionshinweise';

  @override
  String get logs_on => 'Protokollierung aktivieren';

  @override
  String get share_app_logs => 'App-Protokolle teilen';

  @override
  String get no_app_logs => 'Keine logs.txt vorhanden!';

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
  String get completed => 'Abgeschlossen';

  @override
  String get ongoing => 'Laufend';

  @override
  String get on_hiatus => 'Pausiert';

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
  String get source_icon_url => 'Icon-URL der Quelle';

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
  String get source_type_single => 'Einzeln';

  @override
  String get source_type_multi => 'Mehrere';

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
  String get source_updated_successfully => 'Quelle aktualisiert';

  @override
  String get source_already_exists => 'Quelle existiert bereits';

  @override
  String get error_when_creating_source => 'Fehler beim Erstellen der Quelle';

  @override
  String get error_when_updating_source =>
      'Fehler beim Aktualisieren der Quelle';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kapitel',
      one: '1 Kapitel',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel fehlen',
      one: '1 Kapitel fehlt',
    );
    return '$_temp0';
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
  String get all_pages => 'Alle Seiten';

  @override
  String page(Object page) {
    return 'Seite $page';
  }

  @override
  String get global_search => 'Alle Quellen durchsuchen';

  @override
  String get color_blend_level => 'Tönungsstärke';

  @override
  String get accent_from_covers => 'Farben vom Cover';

  @override
  String get accent_from_covers_subtitle =>
      'Tasten und Links eines Titels übernehmen die Farbe seines Covers';

  @override
  String get own_color => 'Eigene Farbe';

  @override
  String get own_color_hue => 'Farbton';

  @override
  String get own_color_lightness => 'Helligkeit';

  @override
  String get own_color_hex => 'Hex-Code';

  @override
  String get own_color_hex_help => 'Sechs Zeichen, 0-9 und A-F.';

  @override
  String get own_color_use => 'Farbe verwenden';

  @override
  String get app_icon => 'App-Symbol';

  @override
  String get app_icon_failed => 'Das Symbol konnte nicht geändert werden';

  @override
  String get color_persimmon => 'Kaki';

  @override
  String get color_pine => 'Kiefer';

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
  String settings_search_none(String query) {
    return 'Keine Einstellung zu „$query“ gefunden';
  }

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
    return '$chapter konnte nicht geladen werden: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return '$done heruntergeladen, $failed fehlgeschlagen';
  }

  @override
  String get waiting_for_wifi => 'Warten auf WLAN';

  @override
  String get waiting_for_network => 'Warten auf Netzwerk';

  @override
  String get downloads_wait_for_network =>
      'Keine Verbindung. Downloads werden fortgesetzt, sobald sie zurück ist.';

  @override
  String get download_no_video => 'Die Quelle lieferte kein ladbares Video';

  @override
  String get download_source_timeout =>
      'Die Quelle hat nicht rechtzeitig geantwortet';

  @override
  String get cancel_all_downloads => 'Alle Downloads abbrechen';

  @override
  String get cancel_all_downloads_msg =>
      'Alle Downloads in der Warteschlange abbrechen? Das bisher Geladene wird gelöscht.';

  @override
  String get clear_failed_downloads => 'Fehlgeschlagene löschen';

  @override
  String get clear_failed_downloads_msg =>
      'Fehlgeschlagene Downloads aus der Warteschlange entfernen?';

  @override
  String update_check_failed(String reason) {
    return 'Suche nach Updates fehlgeschlagen: $reason';
  }

  @override
  String get retry_failed => 'Fehlgeschlagene wiederholen';

  @override
  String get backup_created => 'Backup erstellt';

  @override
  String backup_failed(String reason) {
    return 'Backup fehlgeschlagen: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Diese Datei ist kein Backup, das die App wiederherstellen kann.';

  @override
  String restore_failed(String reason) {
    return 'Wiederherstellung fehlgeschlagen: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Backup wiederhergestellt, aber noch nicht synchronisiert: $reason\nDie nächste Synchronisierung schickt es.';
  }

  @override
  String get add_chapters => 'Kapitel hinzufügen';

  @override
  String get delete_chapters => 'Aus der Bibliothek löschen?';

  @override
  String get local_chapters_files_stay =>
      'Die Dateien selbst werden nicht gelöscht, ein erneuter Scan kann sie also zurückholen.';

  @override
  String get default0 => 'Standard';

  @override
  String get total_chapters => 'Gesamtkapitel';

  @override
  String get total_episodes => 'Gesamtepisoden';

  @override
  String get import_files => 'Dateien';

  @override
  String get split_epub_chapters => 'In Kapitel aufteilen';

  @override
  String get split_epub_chapters_description =>
      'Jedes EPUB-Kapitel als separaten Eintrag importieren';

  @override
  String get dont_split_epub_chapters => 'Nicht aufteilen';

  @override
  String get nothing_read_recently => 'Kürzlich nichts gelesen';

  @override
  String get nothing_watched_recently => 'Zuletzt nichts angesehen';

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
  String get reading => 'Wird gelesen';

  @override
  String get on_hold => 'Zurückgestellt';

  @override
  String get dropped => 'Abgebrochen';

  @override
  String get plan_to_read => 'Geplant';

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
  String get sync_starting => 'Synchronisierung wird gestartet...';

  @override
  String get sync_finished => 'Synchronisierung abgeschlossen';

  @override
  String get sync_pair_anew => 'Neu koppeln';

  @override
  String get sync_unpaired => 'Nicht mehr gekoppelt';

  @override
  String get sync_away_help =>
      'Beide im selben Netzwerk oder in Tailscale lassen.';

  @override
  String get sync_away => 'Host nicht erreichbar';

  @override
  String get sync_with_this_device => 'Mit dem Host dieses Geräts';

  @override
  String sync_with_host(String server) {
    return 'Mit dem Host unter $server';
  }

  @override
  String get sync_never => 'Noch nicht synchronisiert';

  @override
  String sync_last(String when) {
    return 'Letzte Synchronisierung: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Synchronisiert um $time';
  }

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
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'Computer',
      'other': 'Gerät',
    });
    return 'Der Host übernimmt die Bibliothek von diesem $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Die Daten dieses Geräts überschreiben auf dem Host alles, was er auch hat. Auf dem Host wird nichts gelöscht.';

  @override
  String get sync_button_download => 'Nur herunterladen';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'System',
      'other': 'Gerät',
    });
    return 'Dieses $_temp0 bekommt alles vom Host';
  }

  @override
  String get sync_button_download_info =>
      'Holt alles vom Host. Auf diesem Gerät wird nichts gelöscht.';

  @override
  String get sync_status_unauthorized => 'Erneut mit dem Host koppeln.';

  @override
  String get sync_on => 'Von selbst synchronisieren';

  @override
  String get sync_auto => 'Auch während die App offen ist';

  @override
  String get sync_once => 'Einmalig, in eine Richtung';

  @override
  String get sync_devices => 'Geräte';

  @override
  String get sync_when_info =>
      'Beim Öffnen, Verlassen und Zurückkehren zur App';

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
  String get description => 'Beschreibung';

  @override
  String get reorder_navigation => 'Navigation anpassen';

  @override
  String get reorder_navigation_description =>
      'Ordne die Navigation nach deinen Wünschen und blende Einträge ein oder aus';

  @override
  String get nav_always_shown => 'Immer sichtbar';

  @override
  String get nav_not_shown => 'Nicht in der Leiste';

  @override
  String nav_shown_as(String name) {
    return 'In der Leiste als $name';
  }

  @override
  String get nav_order_help =>
      'Zum Ändern der Reihenfolge ziehen. Bibliothek und Aktivität heißen wie ein Teil, wenn nur dieser an ist.';

  @override
  String get tab_bar => 'Tab-Leiste';

  @override
  String get tab_bar_glass => 'Glas';

  @override
  String get tab_bar_plain => 'Schlicht';

  @override
  String get tab_bar_small => 'Klein';

  @override
  String get show_updates_badge => 'Badge für neue Kapitel anzeigen';

  @override
  String get show_updates_badge_description =>
      'Zählt die Kapitel, die seit dem letzten Öffnen von Updates gefunden wurden';

  @override
  String get full_screen_player => 'Vollbildmodus aktivieren';

  @override
  String episode_progress(Object n) {
    return 'bei $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Episoden',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden fehlen',
      one: '1 Episode fehlt',
    );
    return '$_temp0';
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
  String get watching => 'Wird angesehen';

  @override
  String get plan_to_watch => 'Geplant';

  @override
  String get re_watching => 'Erneutes Schauen';

  @override
  String get episodes => 'Episoden';

  @override
  String get download => 'Herunterladen';

  @override
  String get upload => 'Hochladen';

  @override
  String get new_update_available => 'Neues Update verfügbar';

  @override
  String get searching_for_updates => 'Suche nach Updates...';

  @override
  String get no_new_updates_available => 'Keine neuen Updates verfügbar';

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
      'Einen Tooltip auf dem Tab „Bibliothek“ anzeigen, der erklärt, dass Doppeltippen die globale Suche öffnet';

  @override
  String already_in_library(Object source, Object title) {
    return '„$title“ ist bereits über $source in deiner Bibliothek.';
  }

  @override
  String get add_anyway => 'Trotzdem hinzufügen';

  @override
  String get extension_detail => 'Erweiterungsdetails';

  @override
  String get scale_type => 'Skalierungstyp';

  @override
  String get scale_type_fit_screen => 'An Bildschirm anpassen';

  @override
  String get scale_type_stretch => 'Ausfüllen';

  @override
  String get scale_type_fit_width => 'Breite anpassen';

  @override
  String get scale_type_fit_height => 'Höhe anpassen';

  @override
  String get scale_type_original_size => 'Originalgröße';

  @override
  String get page_preload_amount => 'Vorab geladene Seiten';

  @override
  String get page_preload_amount_subtitle =>
      'Die Anzahl der Seiten, die beim Lesen vorgeladen werden. Höhere Werte resultieren in einem flüssigeren Leseerlebnis, verbrauchen jedoch mehr Speicherplatz und Netzwerkressourcen.';

  @override
  String get image_loading_error => 'Dieses Bild konnte nicht geladen werden';

  @override
  String get page_error_no_connection => 'Keine Verbindung';

  @override
  String get page_error_busy => 'Der Server ist ausgelastet';

  @override
  String get page_error_not_found => 'Seite nicht gefunden';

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
  String get check_for_app_updates => 'Beim Start nach App-Updates suchen';

  @override
  String get reading_mode => 'Lesemodus';

  @override
  String get custom_filter => 'Benutzerdefinierter Filter';

  @override
  String get background_from_page => 'Von der Seite';

  @override
  String get background_from_page_hint =>
      'Seiten übernehmen die Farbe ihrer Ränder; Streifen bleiben schwarz';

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
  String get cancel_all_for_this_series => 'Alle für diesen Titel abbrechen';

  @override
  String get move_to_top => 'Nach oben verschieben';

  @override
  String get move_series_to_top => 'Titel nach oben verschieben';

  @override
  String get move_to_bottom => 'Nach unten verschieben';

  @override
  String get move_series_to_bottom => 'Titel nach unten verschieben';

  @override
  String get login => 'Anmelden';

  @override
  String login_into(Object tracker) {
    return 'Bei $tracker anmelden';
  }

  @override
  String get email_adress => 'E-Mail-Adresse';

  @override
  String get wrong_email_or_password => 'Falsche E-Mail oder falsches Passwort';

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
  String get backup_now_without_keys =>
      'Alles außer Schlüsseln und Anmeldungen';

  @override
  String get backup_now_all => 'Alles, mit Schlüsseln und Anmeldungen';

  @override
  String get back_up_now => 'Jetzt sichern';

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
  String get backup_store_unencrypted => 'Unverschlüsselt speichern';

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
  String get backup_frequency => 'Backup-Häufigkeit';

  @override
  String get backup_location => 'Backup-Speicherort';

  @override
  String get backup_and_restore_warning_info =>
      'Du solltest Kopien der Backups auch an anderen Orten aufbewahren';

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
  String get restore_sync_question_title =>
      'Diese Wiederherstellung synchronisieren?';

  @override
  String get restore_sync_question_message_replace =>
      'Dieses Gerät synchronisiert mit deinen anderen Geräten. Die wiederhergestellte Bibliothek jetzt hochladen? Was das Backup enthält, ersetzt den Stand dort; Titel, die darin fehlen, bleiben dort. Sonst wird nichts hochgeladen.';

  @override
  String get restore_sync_question_message_merge =>
      'Dieses Gerät synchronisiert mit deinen anderen Geräten. Die Änderungen dieser Wiederherstellung jetzt synchronisieren? Neuere Daten dort bleiben erhalten. Sonst folgen sie bei der nächsten Synchronisierung.';

  @override
  String get restore_sync_question_skip => 'Nicht jetzt';

  @override
  String get restore_sync_question_confirm => 'Ja, synchronisieren';

  @override
  String get restore_sync_disabled_question_title =>
      'Synchronisation ist derzeit deaktiviert';

  @override
  String get restore_sync_disabled_question_message =>
      'Die Synchronisierung ist ausgeschaltet. Wieder einschalten und die wiederhergestellten Daten hochladen?';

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
      'Wiederhergestellte Daten synchronisiert';

  @override
  String get services => 'Dienste';

  @override
  String get tracking_warning_info =>
      'Was du liest oder ansiehst, wird an diese Seiten gesendet. Verknüpfe einen Titel über Tracking auf seiner Seite.';

  @override
  String get use_page_tap_zones => 'Zum Blättern an die Seiten tippen';

  @override
  String get manage_trackers => 'Tracker verwalten';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get restore_here => 'Hier wiederherstellen';

  @override
  String get save_as => 'Speichern unter';

  @override
  String get backups => 'Backups';

  @override
  String get by_name => 'Nach Name';

  @override
  String get chapter_order => 'Kapitelreihenfolge';

  @override
  String get sort_in_order => 'Der Reihe nach';

  @override
  String get sort_by_date => 'Nach Datum';

  @override
  String get sort_by_group => 'Nach Gruppe';

  @override
  String get sort_first_to_last => 'Erste zuerst';

  @override
  String get sort_last_to_first => 'Letzte zuerst';

  @override
  String get sort_oldest_first => 'Älteste zuerst';

  @override
  String get sort_newest_first => 'Neueste zuerst';

  @override
  String get sort_a_to_z => 'A bis Z';

  @override
  String get sort_z_to_a => 'Z bis A';

  @override
  String get use_for_all_manga => 'Für alle Manga verwenden';

  @override
  String get use_for_all_novels => 'Für alle Novels verwenden';

  @override
  String get use_for_all_anime => 'Für alle Anime verwenden';

  @override
  String get default_order_changed => 'Standardreihenfolge geändert';

  @override
  String get installed => 'Installiert';

  @override
  String get auto_scroll => 'Automatisches Scrollen';

  @override
  String get auto_scroll_continuous_only =>
      'Nur beim Lesen im fortlaufenden Modus';

  @override
  String get video_audio => 'Audio';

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
  String get default_playback_speed_length => 'Standard-Wiedergabetempo';

  @override
  String get updateProgressAfterReading =>
      'Fortschritt nach dem Lesen aktualisieren';

  @override
  String get no_sources_installed => 'Keine Quellen installiert!';

  @override
  String get show_extensions => 'Erweiterungen anzeigen';

  @override
  String get skip_back_forward_by => 'Vor- und Zurückspringen um';

  @override
  String get skip_back_forward_by_info =>
      'Im Player, auf dem Sperrbildschirm und beim Vorlesen';

  @override
  String get enable_auto_skip => 'Automatisch überspringen';

  @override
  String get aniskip_button_timeout => 'Überspringen-Taste bleibt für';

  @override
  String get skip_opening => 'Opening überspringen';

  @override
  String get skip_ending => 'Ending überspringen';

  @override
  String get skip_recap => 'Rückblick überspringen';

  @override
  String get openings_endings => 'Openings und Endings';

  @override
  String get enable_auto_skip_info =>
      'Aus zeigt stattdessen eine Überspringen-Taste';

  @override
  String get aniskip_about => 'Von Zuschauern markierte Zeiten für viele Anime';

  @override
  String get aniskip_searching => 'Diese Episode wird gesucht…';

  @override
  String get aniskip_no_times => 'Keine Zeiten für diese Episode';

  @override
  String get aniskip_no_show => 'Serie nicht gefunden';

  @override
  String get aniskip_failed => 'AniSkip war nicht erreichbar';

  @override
  String get aniskip_show => 'Serie';

  @override
  String get own_skip_times => 'Eigene Zeiten dieser Serie';

  @override
  String get own_skip_times_info => 'Gelten, wo AniSkip keine hat.';

  @override
  String get skip_button_jumps => 'Überspringen-Taste springt';

  @override
  String get skip_part_opening => 'Opening';

  @override
  String get skip_part_ending => 'Ending';

  @override
  String get skip_part_recap => 'Rückblick';

  @override
  String get skip_starts_at => 'Beginnt bei';

  @override
  String get skip_ending_too_long =>
      'Nicht übersprungen: Ein Ending muss kürzer als die halbe Episode sein';

  @override
  String get skip_ending_too_long_file =>
      'Nicht übersprungen: Ein Ending muss kürzer als die halbe Datei sein';

  @override
  String get opening_skipped => 'Opening übersprungen';

  @override
  String get ending_skipped => 'Ending übersprungen';

  @override
  String get recap_skipped => 'Rückblick übersprungen';

  @override
  String get fullscreen => 'Vollbild';

  @override
  String get fullscreen_wayland_info =>
      'Unter Wayland beim Öffnen nicht angewendet: Das Umschalten des Fensters in den Vollbildmodus kann die App einfrieren (ein Flutter-Fehler)';

  @override
  String get update_library => 'Bibliothek aktualisieren';

  @override
  String get update_category => 'Kategorie aktualisieren';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed fehlgeschlagen',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running =>
      'Die Bibliothek wird bereits aktualisiert';

  @override
  String get next_chapter => 'Nächstes Kapitel';

  @override
  String get next_5_chapters => 'Nächste 5 Kapitel';

  @override
  String get next_10_chapters => 'Nächste 10 Kapitel';

  @override
  String get next_25_chapters => 'Nächste 25 Kapitel';

  @override
  String get all_chapters => 'Alle Kapitel';

  @override
  String get next_episode => 'Nächste Episode';

  @override
  String get next_5_episodes => 'Nächste 5 Episoden';

  @override
  String get next_10_episodes => 'Nächste 10 Episoden';

  @override
  String get next_25_episodes => 'Nächste 25 Episoden';

  @override
  String get all_episodes => 'Alle Episoden';

  @override
  String get cover_saved => 'Cover gespeichert';

  @override
  String get cover_save_failed => 'Cover konnte nicht gesichert werden';

  @override
  String get cover_share_failed => 'Cover konnte nicht geteilt werden';

  @override
  String get set_as_cover => 'Als Cover festlegen';

  @override
  String get use_this_as_cover_art => 'Dies als Cover verwenden?';

  @override
  String get save => 'Speichern';

  @override
  String get picture_saved => 'Bild gespeichert';

  @override
  String get picture_saved_to_photos => 'Bild in Fotos gesichert';

  @override
  String get cover_updated => 'Cover aktualisiert';

  @override
  String get cover_removed => 'Cover entfernt';

  @override
  String cover_too_large(String size) {
    return 'Das Coverbild ist größer als 5 MB ($size MB) und wurde übersprungen.';
  }

  @override
  String get all => 'Alle';

  @override
  String tv_category_hidden(Object name) {
    return '„$name“ ausgeblendet · zum Einblenden OK auf „Alle“ halten';
  }

  @override
  String get tv_no_hidden_categories => 'Keine ausgeblendeten Kategorien';

  @override
  String get include_subtitles => 'Mit Untertiteln speichern';

  @override
  String get blend_mode_default => 'Standard';

  @override
  String get blend_mode_multiply => 'Multiplizieren';

  @override
  String get blend_mode_screen => 'Negativ multiplizieren';

  @override
  String get blend_mode_overlay => 'Überlagern';

  @override
  String get blend_mode_colorDodge => 'Farbig abwedeln';

  @override
  String get blend_mode_lighten => 'Aufhellen';

  @override
  String get blend_mode_colorBurn => 'Farbig nachbelichten';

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
    return 'Schrift $name konnte nicht geladen werden';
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
  String get horizontal_continious => 'Horizontal fortlaufend';

  @override
  String get edit_code => 'Code bearbeiten';

  @override
  String get subtitles_on_by_default => 'Untertitel einschalten';

  @override
  String get subtitles_on_by_default_info =>
      'Wenn aus, starten Episoden ohne Untertitel, bis du eine Spur auswählst';

  @override
  String get use_libass => 'Gestaltete Untertitel (ASS)';

  @override
  String get use_libass_info =>
      'Zeigt Untertitel mit eigenen Schriften, Farben und Positionen. Aus sind alle schlichter Text in deinem Stil.';

  @override
  String get override_ass_subtitles => 'Meinen Untertitelstil verwenden';

  @override
  String get override_ass_subtitles_info =>
      'Wendet deine Größe und Farben auf alle Untertitel an, auch ASS. Wenn aus, gilt ihr eigener Stil';

  @override
  String get torrent_stream => 'Torrent-Stream';

  @override
  String get add_torrent => 'Torrent hinzufügen';

  @override
  String get enter_torrent_hint_text => 'Magnet- oder Torrent-URL eingeben';

  @override
  String get torrent_url => 'Torrent-URL';

  @override
  String get or => 'ODER';

  @override
  String get advanced => 'Erweitert';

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
  String get storage => 'Speicher';

  @override
  String get cache_cleared => 'Cache gelöscht';

  @override
  String get clear_cache => 'Cache leeren';

  @override
  String get backup_source_accounts_info =>
      'In den Einstellungen einer Quelle eingetippte Konten werden nur gesichert, wenn das Backup ein Passwort hat';

  @override
  String get backup_keys_and_sign_ins => 'Schlüssel und Anmeldungen';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Tracker, Cookies und Schlüssel für Übersetzer, KI und Sprache';

  @override
  String get backup_keys_locked_note =>
      'Die Datei ist mit einem Passwort gesperrt. Ohne das Passwort kann sie niemand öffnen.';

  @override
  String get backup_lock_title => 'Backup sperren';

  @override
  String get backup_lock_info =>
      'Ohne dieses Passwort kann niemand die Datei öffnen, nicht einmal um deine Bibliothek zurückzuholen. Bewahre es gut auf.';

  @override
  String get backup_use_saved_password => 'Mein Backup-Passwort verwenden';

  @override
  String get backup_creating => 'Backup wird erstellt…';

  @override
  String get backup_opening => 'Backup wird geöffnet…';

  @override
  String get backup_locked_keys_info =>
      'Dieses Backup enthält Schlüssel und Anmeldungen. Gib das Passwort ein, mit dem es gesperrt wurde.';

  @override
  String get backup_damaged =>
      'Diese Backup-Datei ist beschädigt oder unvollständig.';

  @override
  String get backup_holds => 'Dieses Backup enthält:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anmeldungen',
      one: '1 Anmeldung',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schlüssel',
      one: '1 Schlüssel',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookies für $count Websites',
      one: 'Cookies für 1 Website',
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
      other: 'die Cookies von $count Websites',
      one: 'die Cookies von 1 Website',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Dieses Gerät hat andere für: $names.';
  }

  @override
  String get backup_keep_device => 'Vom Gerät behalten';

  @override
  String get backup_use_file => 'Aus dem Backup nehmen';

  @override
  String get backup_came_along => 'Wiederhergestellt:';

  @override
  String get backup_nothing_came =>
      'Keine Anmeldungen oder Schlüssel wurden geändert.';

  @override
  String get backup_by_hand =>
      'Noch von Hand zu tun: für die Synchronisierung neu koppeln, falls du sie nutzt; Kapitel, Episoden und Bücher erneut laden oder importieren; und den Buch-Reader einrichten, dessen Einstellungen jedes Gerät selbst behält.';

  @override
  String get backup_keys_not_saved =>
      'Einige Schlüssel oder Anmeldungen konnten auf diesem Gerät nicht gesichert werden. Gib sie in den Einstellungen erneut ein.';

  @override
  String get backup_password_missing =>
      'Das Passwort fehlt auf diesem Gerät. Leg es unter „Sichern und Synchronisieren“ neu fest.';

  @override
  String get create => 'Erstellen';

  @override
  String get downloads_are_limited_to_wifi =>
      'Downloads sind nur über WLAN verfügbar';

  @override
  String get android_proxy_server => 'Android-Proxyserver (M-Extension-Server)';

  @override
  String get get_sync_server => 'Sync-Server hier holen';

  @override
  String get undefined => 'Nicht definiert';

  @override
  String get remove_extensions_repo => 'Repository-Link entfernen';

  @override
  String get url_cannot_be_empty => 'URL darf nicht leer sein';

  @override
  String get repo_url => 'Repository-Adresse';

  @override
  String get invalid_url_format => 'Ungültiges URL-Format';

  @override
  String get repo_url_hint =>
      'Ein Repository-Index oder die Adresse seiner Website';

  @override
  String get invalid_repo_source => 'Ungültige Quelle – bitte entfernen';

  @override
  String get clear_all_sources => 'Alle Quellen löschen';

  @override
  String get clear_all_sources_msg =>
      'Entfernt alle Quellen, auch installierte Erweiterungen';

  @override
  String get clear_all_sources_confirm =>
      'Dies löscht alle Quellen, auch installierte Erweiterungen und selbst im Code-Editor geschriebene. Das lässt sich nicht rückgängig machen. Fortfahren?';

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
  String get genre_search_library => 'Genre in der Bibliothek suchen';

  @override
  String get genre_search_source => 'In der Quelle suchen';

  @override
  String get source_not_added => 'Die Quelle ist nicht installiert';

  @override
  String get chapter_has_no_text => 'Dieses Kapitel enthält keinen Text.';

  @override
  String get load_own_subtitles => 'Eigene Untertitel laden...';

  @override
  String get search_subtitles => 'Untertitel online suchen...';

  @override
  String get find_subtitles => 'Untertitel finden';

  @override
  String get subtitle_fits => 'Passt zu diesem Video';

  @override
  String get subtitle_hearing => 'für Hörgeschädigte';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Erste Zeile';

  @override
  String get subtitle_second_line => 'Zweite Zeile';

  @override
  String get subtitle_by_itself =>
      'Untertitel der nächsten Episode selbst suchen';

  @override
  String get subtitle_word_timeout => 'keine Antwort';

  @override
  String get subtitle_word_limit => 'Limit';

  @override
  String get subtitle_word_refused => 'abgelehnt';

  @override
  String get subtitle_word_unreachable => 'offline';

  @override
  String get subtitle_word_key => 'Schlüssel abgelehnt';

  @override
  String get subtitle_switch_off => 'Ausschalten';

  @override
  String get subtitle_switch_on => 'Einschalten';

  @override
  String get subtitle_add_key => 'Schlüssel hinzufügen';

  @override
  String get subtitle_change_key => 'Schlüssel ändern';

  @override
  String get subtitle_keys => 'Schlüssel für Untertitelquellen';

  @override
  String get subtitle_key_added => 'Hinzugefügt';

  @override
  String get subtitle_key_missing => 'Nicht hinzugefügt';

  @override
  String get subtitle_key_unchecked =>
      'Gespeichert, konnte aber gerade nicht geprüft werden';

  @override
  String get subtitle_key => 'Schlüssel';

  @override
  String get subtitle_second_delay => 'Verzögerung der zweiten Zeile';

  @override
  String get learning_line_back => 'Vorige Zeile';

  @override
  String get learning_line_again => 'Nochmal';

  @override
  String get learning_line_next => 'Nächste Zeile';

  @override
  String get learning_hold_to_see => 'Halten, um die Zeile zu sehen';

  @override
  String get learning_all_lines => 'Alle Zeilen';

  @override
  String get learning_search_lines => 'Zeilen durchsuchen';

  @override
  String get learning_timing => 'Timing';

  @override
  String get learning_tap_heard => 'Tippe die Zeile an, die du hörst';

  @override
  String get learning_tap_heard_info =>
      'Das Video läuft weiter. Die Untertitel werden verschoben, sodass diese Zeile jetzt kommt.';

  @override
  String learning_later(String seconds) {
    return 'Jetzt $seconds s später als in der Datei';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Jetzt $seconds s früher als in der Datei';
  }

  @override
  String get learning_lines_so_far =>
      'Diese Untertitel stecken in der Videodatei, ihre Zeilen erscheinen hier beim Abspielen';

  @override
  String get learning_lines_pictures =>
      'Diese Untertitel sind Bilder und lassen sich nicht auflisten';

  @override
  String get learning_lines_none => 'Kein Untertitel ist an';

  @override
  String get learning_no_words => 'Dort wurden keine Wörter gefunden';

  @override
  String get learning_read_failed => 'Das Bild konnte nicht gelesen werden';

  @override
  String extension_notes(Object notes) {
    return 'Hinweis: $notes';
  }

  @override
  String get unsupported_repo =>
      'Dieses Repository ist kein unterstützter Erweiterungsindex.';

  @override
  String get adding_repo => 'Repository wird hinzugefügt...';

  @override
  String get repo_unreachable =>
      'Repository nicht erreichbar. Prüfe deine Verbindung.';

  @override
  String get end_of_chapter => 'Ende des Kapitels';

  @override
  String get chapter_completed => 'Kapitel abgeschlossen';

  @override
  String get continue_to_next_chapter =>
      'Weiterwischen für das nächste Kapitel';

  @override
  String get no_next_chapter => 'Kein nächstes Kapitel';

  @override
  String get nothing_to_resume => 'Noch nichts zum Fortsetzen';

  @override
  String get you_have_finished_reading => 'Du hast alles gelesen';

  @override
  String get return_to_the_list_of_chapters => 'Zurück zur Kapitelliste';

  @override
  String get read_next => 'Als Nächstes lesen';

  @override
  String get watch_next => 'Als Nächstes ansehen';

  @override
  String count_left(int count) {
    return 'Noch $count';
  }

  @override
  String percent_left(int percent) {
    return 'Noch $percent %';
  }

  @override
  String n_downloaded(int count) {
    return '$count heruntergeladen';
  }

  @override
  String n_unread(int count) {
    return '$count ungelesen';
  }

  @override
  String n_unwatched(int count) {
    return '$count ungesehen';
  }

  @override
  String get hwdec => 'Hardware Decoder';

  @override
  String get enable_hardware_accel => 'Hardware-Beschleunigung';

  @override
  String get enable_hardware_accel_info =>
      'Umschalten, wenn Videos ruckeln, Fehler zeigen oder abstürzen';

  @override
  String get track_library_navigate => 'In Bibliothek zeigen';

  @override
  String get track_library_add_confirm =>
      'Diesen Titel zu deiner Bibliothek hinzufügen?';

  @override
  String get tracker_not_signed_in =>
      'Nicht angemeldet. Melde dich unter Einstellungen > Tracking an.';

  @override
  String tracker_linked(String tracker) {
    return 'Mit $tracker verknüpft';
  }

  @override
  String mark_range_as_read(String range) {
    return '$range als gelesen markieren';
  }

  @override
  String mark_range_as_watched(String range) {
    return '$range als gesehen markieren';
  }

  @override
  String get tracker_unlink => 'Verknüpfung lösen';

  @override
  String get tracker_not_on_list => 'Nicht auf deiner Liste';

  @override
  String get tracker_checking => 'Deine Liste wird geprüft…';

  @override
  String get tracker_check_failed => 'Liste konnte nicht geprüft werden';

  @override
  String tracker_add_as(String tracker) {
    return 'Zu $tracker hinzufügen als';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Du bist bei Episode $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Du bist bei Kapitel $number';
  }

  @override
  String get tracker_is_this_it => 'Ist es das?';

  @override
  String get tracker_link_it => 'Ja, verknüpfen';

  @override
  String get tracker_search_another => 'Anderen suchen';

  @override
  String get tracker_finished => 'Abgeschlossen';

  @override
  String get format_ona => 'Webserie';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'Fernsehserie';

  @override
  String get format_special => 'Special';

  @override
  String get format_music => 'Musikvideo';

  @override
  String get format_one_shot => 'One-Shot';

  @override
  String get format_light_novel => 'Light Novel';

  @override
  String get tracker_airing => 'Läuft';

  @override
  String get tracker_not_out => 'Noch nicht erschienen';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired von $count Episoden';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Auf $tracker öffnen';
  }

  @override
  String get tracker_stop_info => 'Deine Liste dort bleibt unverändert';

  @override
  String get tracker_remove_from_list => 'Aus meiner Liste entfernen';

  @override
  String get tracker_remove_info =>
      'Löscht dort Status, Bewertung und Datumsangaben';

  @override
  String tracker_removed(String tracker) {
    return 'Aus deiner $tracker-Liste entfernt';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Konnte nicht aus deiner $tracker-Liste entfernt werden';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Tracking auf $tracker beendet';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'Staffel $number ist auf $tracker ein eigener Eintrag';
  }

  @override
  String get tracker_link => 'Verknüpfen';

  @override
  String tracker_link_season(int number) {
    return 'Staffel $number verknüpfen';
  }

  @override
  String get tracker_link_all => 'Ja, alle verknüpfen';

  @override
  String get tracker_link_all_seasons => 'Alle Staffeln verknüpfen';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Die Staffeln auf $tracker passen nicht zu den Episoden hier';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'Die Staffeln auf $tracker wurden nicht geladen';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries Einträge',
      one: '1 Eintrag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes Episoden',
      one: '1 Episode',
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
    return 'Deine $here ist Nummer $number von $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Deine $here ist Nummer $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count davor als abgeschlossen markieren',
      one: 'Das davor als abgeschlossen markieren',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Du hast hier bis $number gesehen';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Staffeln',
      one: '1 weitere Staffel',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first bis $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Beginnt bei Episode $number';
  }

  @override
  String get tracker_begins_title => 'Beginnt bei Episode';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spätere Staffeln',
      one: '1 spätere Staffel',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frühere Staffeln',
      one: '1 frühere Staffel',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Serien und Filme';

  @override
  String get track_library_switch => 'Zu einem anderen Tracker wechseln';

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
      'Eigene Tasten laufen nur, wenn dies an ist. Zum Öffnen von Erweitert tippen.';

  @override
  String get mpv_info => 'Unterstützt .js-Skripte unter mpv/scripts/';

  @override
  String get mpv_redownload => 'mpv-Dateien wiederherstellen';

  @override
  String get mpv_redownload_info =>
      'Ersetzt die alten Konfigurationsdateien durch neue';

  @override
  String get mpv_download =>
      'mpv braucht seine Konfigurationsdateien. Jetzt hinzufügen?';

  @override
  String get mpv_reset_message =>
      'Dies ersetzt mpv.conf, input.conf, die Shader und Skripte durch die der App. Deine Änderungen daran gehen verloren.';

  @override
  String get mpv_config_ready => 'Die MPV-Konfigurationsdateien sind bereit';

  @override
  String get mpv_config_folder_failed =>
      'Der mpv-Ordner konnte nicht geöffnet werden. Prüfe, ob die App den Speicher nutzen darf.';

  @override
  String get custom_buttons => 'Eigene Tasten';

  @override
  String get custom_buttons_info =>
      'Lua-Code über eigene Tasten ausführen. Füge nur Code hinzu, dem du vertraust';

  @override
  String get custom_buttons_edit => 'Eigene Tasten bearbeiten';

  @override
  String get custom_buttons_add => 'Eigene Taste hinzufügen';

  @override
  String get custom_buttons_added => 'Eigene Taste hinzugefügt!';

  @override
  String get custom_buttons_delete => 'Eigene Taste löschen';

  @override
  String get custom_buttons_text => 'Text der Taste';

  @override
  String get custom_buttons_text_req => 'Text der Taste erforderlich';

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
      'Diese Taste führt den folgenden Lua-Code im Videoplayer aus, der auf deine Dateien zugreifen und Programme starten kann. Füge sie nur hinzu, wenn du der Herkunft dieses Links vertraust.';

  @override
  String get enable_gpu_next => 'gpu-next aktivieren (nur Android)';

  @override
  String get enable_gpu_next_info => 'Eine neue Video-Rendering-Engine';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Keines';

  @override
  String get use_yuv420p => 'YUV420P-Pixelformat verwenden';

  @override
  String get use_yuv420p_info =>
      'Kann schwarze Bildschirme bei einigen Video-Codecs beheben, kann auch die Leistung auf Kosten der Qualität verbessern';

  @override
  String get audio_preferred_languages => 'Bevorzugte Sprachen';

  @override
  String get audio_languages_help =>
      'Ein Video mit mehreren Tonspuren startet mit der ersten dieser Sprachen, die es hat.';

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
  String get audio_channels_auto_safe => 'Auto (sicher)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stereo';

  @override
  String get audio_channels_reverse_stereo => 'Stereo vertauscht';

  @override
  String get volume_boost_cap => 'Lautstärkeverstärkungsgrenze';

  @override
  String get subtitle_delay => 'Verzögerung';

  @override
  String get subtitle_timing => 'Untertitel-Timing';

  @override
  String get timing => 'Timing';

  @override
  String get audio_delay => 'Audioverzögerung';

  @override
  String get audio_delay_subtitle =>
      'Spielt den Ton später (positiv) oder früher (negativ) als das Bild ab. Der Wert bleibt von einer Episode zur nächsten erhalten.';

  @override
  String get subtitle_speed => 'Geschwindigkeit';

  @override
  String get tracks => 'Spuren';

  @override
  String get playback_speed => 'Wiedergabetempo';

  @override
  String get shaders => 'Shader';

  @override
  String get stats_toggle => 'Statistiken ein/aus';

  @override
  String stats_page(int page) {
    return 'Statistikseite $page';
  }

  @override
  String get clear_shaders => 'Shader entfernen';

  @override
  String get video_fit => 'Anpassen';

  @override
  String get calendar_info =>
      'Die Termine stammen von der Quelle, von Bangumi oder AniList. Wo keine einen nennt, ist der Termin aus früheren Veröffentlichungen geschätzt.';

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
  String get watch_order_incomplete => 'Vielleicht fehlen einige Titel';

  @override
  String watch_order_season(int number) {
    return 'Staffel $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episode $number';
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
      'Lokale Ordner- und Archiveinträge aus der Bibliothek entfernen';

  @override
  String get clear_local_library_msg =>
      'Dadurch werden lokale Ordner- und Archiveinträge aus der Bibliothek entfernt. Titel aus Ordnern behalten ihren Lesefortschritt und kommen beim nächsten Scan nicht zurück. Importierte Titel werden mitsamt den Kopien ihrer Dateien in der App gelöscht; Dateien in deinen Ordnern bleiben erhalten.';

  @override
  String get custom => 'Benutzerdefiniert';

  @override
  String failed_to_create_cbz(Object error) {
    return 'CBZ konnte nicht erstellt werden: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Fehler beim Lesen des Covers: $error';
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
      'Cloudflare-Prüfung. Füge unter Einstellungen > Quellen eine Umgehungs-URL hinzu.';

  @override
  String tracker_token_expired(Object tracker) {
    return '$tracker-Token abgelaufen';
  }

  @override
  String get video_list_empty => 'Videoliste ist leer';

  @override
  String get video_ended_early => 'Das Video endete vorzeitig';

  @override
  String get show_controls => 'Steuerung anzeigen';

  @override
  String get hide_controls => 'Steuerung ausblenden';

  @override
  String could_not_launch_url(Object url) {
    return '$url konnte nicht geöffnet werden';
  }

  @override
  String get text_align => 'Textausrichtung';

  @override
  String get text_align_left => 'Linksbündig';

  @override
  String get text_align_center => 'Zentriert';

  @override
  String get text_align_right => 'Rechtsbündig';

  @override
  String get text_align_justify => 'Blocksatz';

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
  String get default_user_agent => 'Standard-User-Agent';

  @override
  String get forceLandscapeMode => 'Querformat erzwingen';

  @override
  String get remember_player_volume => 'Lautstärke merken';

  @override
  String get picture_in_picture => 'Bild-in-Bild';

  @override
  String get pip_on_leave => 'Bild-in-Bild beim Verlassen der App';

  @override
  String get pip_on_leave_info =>
      'Beim Wechsel zum Home-Bildschirm läuft das Video in einem kleinen Fenster weiter';

  @override
  String get keep_audio_in_background => 'Ton im Hintergrund weiter abspielen';

  @override
  String get keep_audio_in_background_info =>
      'Wenn du das Telefon sperrst oder die App ohne Bild-in-Bild verlässt, läuft der Ton weiter und lässt sich über den Sperrbildschirm steuern. Aus pausiert das Video, bis du zurückkommst.';

  @override
  String get remember_player_volume_subtitle =>
      'Jede Episode startet mit der Lautstärke, bei der die letzte Episode beendet wurde';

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
      'Authentifiziere dich, um Tabiyomi zu entsperren';

  @override
  String get app_locked => 'Tabiyomi ist gesperrt';

  @override
  String get authenticating => 'Authentifizierung läuft...';

  @override
  String get lock => 'Sperren';

  @override
  String get unlock => 'Entsperren';

  @override
  String get reader_locked_hint =>
      'Bildschirm gesperrt. Gedrückt halten, dann zum Entsperren auf das Schloss tippen.';

  @override
  String get security => 'Sicherheit';

  @override
  String get auth_to_change_security_setting =>
      'Authentifiziere dich, um die Sicherheitseinstellungen zu ändern';

  @override
  String get auth_locked_out =>
      'Zu viele Versuche. Warte kurz oder entsperre dein Gerät zuerst mit dem Code.';

  @override
  String get auth_failed =>
      'Deine Identität konnte nicht bestätigt werden. Versuche es erneut.';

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
      'Blendet die App in der App-Übersicht aus.';

  @override
  String get secure_screen_subtitle_android =>
      'Blendet die App in der App-Übersicht, in Screenshots und Bildschirmaufnahmen aus.';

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
  String get background_casting => 'Wird auf einen Fernseher gestreamt';

  @override
  String get background_cancel_downloads => 'Downloads abbrechen';

  @override
  String get background_stop_update => 'Aktualisierung beenden';

  @override
  String get hide_notification_content => 'Benachrichtigungsinhalte ausblenden';

  @override
  String get hide_notification_content_subtitle =>
      'Benachrichtigungen zeigen an, was die App gerade tut, ohne Serien oder Kapitel zu nennen';

  @override
  String get require_biometric_or_device_credential =>
      'Biometrische Authentifizierung oder Geräteanmeldedaten erforderlich, um die App zu öffnen';

  @override
  String get biometric_or_device_credential_not_available =>
      'Biometrische Authentifizierung auf diesem Gerät nicht verfügbar';

  @override
  String get app_lock_description =>
      'Verlangt das Entsperren, wenn du die App öffnest und wenn du nach der eingestellten Verzögerung zurückkehrst.';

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
  String get watching_time => 'Sehdauer';

  @override
  String get reading_time => 'Lesezeit';

  @override
  String duration_days(int count) {
    return '$count T';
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
  String get read_percentage => 'Gelesen (Prozent)';

  @override
  String get watched_percentage => 'Gesehen (Prozent)';

  @override
  String get entries => 'Titel';

  @override
  String get android_proxy_server_mihon => 'Android-Proxyserver (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Lade den für Mihon-Erweiterungen nötigen Proxyserver herunter und richte ihn ein';

  @override
  String get mihon_proxy_server => 'Mihon-Proxyserver';

  @override
  String get extension_server_intro_with_jre =>
      'Lade das Proxyserver-Paket herunter, bevor du Mihon-Erweiterungen nutzt. Es enthält die JRE und die JAR des Erweiterungsservers.';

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
  String get extension_server_jar => 'Erweiterungsserver-JAR';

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
  String get downloaded_bundle_missing_expected_files =>
      'Das heruntergeladene Bundle enthält nicht die erwarteten Dateien.';

  @override
  String get extension_server_files_ready =>
      'Die Dateien des Erweiterungsservers sind bereit.';

  @override
  String get select_extension_server_folder =>
      'Ordner des Erweiterungsservers wählen';

  @override
  String get selected_folder_does_not_exist =>
      'Der gewählte Ordner existiert nicht.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Keine Dateien des Erweiterungsservers im gewählten Ordner gefunden.';

  @override
  String get extension_server_files_linked =>
      'Die Dateien des Erweiterungsservers wurden verknüpft.';

  @override
  String get extension_server_action_failed =>
      'Das hat nicht geklappt. Prüfe die Verbindung und ob der Ordner beschreibbar ist, und versuche es erneut.';

  @override
  String get proxy_server_ip_hint =>
      'Server-IP (z.B. 10.0.0.5 oder https://example.com)';

  @override
  String get not_configured => 'Nicht konfiguriert';

  @override
  String get stop => 'Stoppen';

  @override
  String get webview => 'Webansicht';

  @override
  String get website => 'Website';

  @override
  String get sort_and_display => 'Sortierung und Anzeige';

  @override
  String get groups => 'Gruppen';

  @override
  String go_to_number(String number) {
    return 'Zu Nr. $number';
  }

  @override
  String get go_to_chapter => 'Zum Kapitel springen';

  @override
  String get go_to_episode => 'Zur Episode springen';

  @override
  String get number_word => 'Nummer';

  @override
  String get go => 'Los';

  @override
  String get not_installed => 'nicht installiert';

  @override
  String get read_more => 'Mehr';

  @override
  String get read_less => 'Weniger';

  @override
  String get tts => 'Text-to-Speech';

  @override
  String get tts_speed => 'Geschwindigkeit';

  @override
  String get tts_pitch => 'Tonhöhe';

  @override
  String get tts_read_on => 'Ins nächste Kapitel weiterlesen';

  @override
  String get tts_language => 'Sprache';

  @override
  String get tts_stop => 'Stopp';

  @override
  String get tts_play => 'Abspielen';

  @override
  String get tts_pause => 'Pause';

  @override
  String get tts_previous => 'Vorheriger Satz';

  @override
  String get tts_next => 'Nächster Satz';

  @override
  String tts_error(String message) {
    return 'Vorlesen fehlgeschlagen: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Wörterbuch für Wortbedeutungen laden ($size)';
  }

  @override
  String get story_so_far => 'Was bisher geschah';

  @override
  String get bar_story => 'Handlung';

  @override
  String get story_who => 'Wer ist das?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Bis Kapitel $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'erstmals in Kapitel $chapter';
  }

  @override
  String get story_up_to_page => 'Bis zu dieser Seite';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Zuletzt vor $weeks Wochen gelesen',
      one: 'Zuletzt vor 1 Woche gelesen',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Alle Stellen';

  @override
  String get story_ask_more => 'Weiterfragen';

  @override
  String get story_longer => 'Länger';

  @override
  String get story_nothing =>
      'Bis zu dieser Seite gibt es keinen Text, auf den man sich stützen kann';

  @override
  String story_sent(String service) {
    return '$service erhält Teile des Buchs bis zu dieser Seite, Titel und Autor und deine Fragen.';
  }

  @override
  String get story_sent_free =>
      'Google darf das mit Gratisschlüsseln Gesendete zur Verbesserung seiner Produkte nutzen.';

  @override
  String get tts_dialogue_voice => 'Stimme für Dialoge';

  @override
  String get tts_dialogue_voice_info =>
      'Eine andere Stimme für das, was in Anführungszeichen steht';

  @override
  String get tts_dialogue_voice_off => 'Eine Stimme liest alles';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Absatz $current von $total';
  }

  @override
  String get tts_default => 'Standard';

  @override
  String get tts_azure => 'Azure-Stimmen';

  @override
  String get tts_azure_about =>
      'Natürliche Stimmen wie Ava, Andrew, 晓晓 und 云希, mit eigenem kostenlosem Schlüssel';

  @override
  String get tts_azure_key => 'Sprachschlüssel';

  @override
  String get tts_azure_region => 'Region';

  @override
  String get tts_azure_check => 'Prüfen';

  @override
  String tts_azure_ok(int count) {
    return 'Der Schlüssel funktioniert: $count Stimmen verfügbar.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Diesen Monat: $used von 500.000 Gratiszeichen';
  }

  @override
  String get tts_azure_help =>
      'Erstelle im Azure-Portal eine Speech-Ressource; ihre kostenlose F0-Stufe umfasst 500.000 Zeichen pro Monat.';

  @override
  String tts_azure_fallback(String message) {
    return 'Azures Stimme ist nicht verfügbar, daher liest die Systemstimme weiter: $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech hat den Schlüssel abgelehnt. Prüfe den Schlüssel und die Region.';

  @override
  String get azure_fail_refused =>
      'Azure Speech hat die Anfrage abgelehnt: wegen des Schlüssels, der Region oder der Gratiszeichen des Monats.';

  @override
  String get azure_fail_limit =>
      'Kontingent oder Anfragelimit von Azure Speech erreicht.';

  @override
  String get azure_fail_voice =>
      'Azure Speech hat die Anfrage nicht angenommen; prüfe, ob es die Stimme in dieser Region gibt.';

  @override
  String get azure_fail_timeout => 'Zeitüberschreitung bei Azure Speech.';

  @override
  String get azure_fail_network =>
      'Azure Speech ist nicht erreichbar. Prüfe die Verbindung und die Region.';

  @override
  String azure_fail_other(String reason) {
    return 'Fehler bei Azure Speech: $reason';
  }

  @override
  String get azure_fail_list =>
      'Azure Speech hat eine unlesbare Liste gesendet.';

  @override
  String get azure_fail_no_audio => 'Azure Speech hat keinen Ton gesendet.';

  @override
  String get azure_fail_key_removed =>
      'Der Schlüssel für Azure Speech wurde entfernt.';

  @override
  String get tts_fail_refused => 'Das System hat den Text nicht angenommen.';

  @override
  String get tts_fail_no_voice =>
      'Auf diesem Gerät ist keine Stimme installiert.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Der Ton konnte nicht gespeichert werden: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Der Ton konnte nicht gelesen werden.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Der Ton konnte nicht abgespielt werden: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Keine Bilder im Ordner: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Keine Bilder im Archiv: $path';
  }

  @override
  String get book_not_a_book => 'Keine Buchdatei';

  @override
  String get book_no_package => 'Paketdokument fehlt';

  @override
  String book_part_unreadable(String part) {
    return '$part ist nicht lesbar';
  }

  @override
  String image_not_loaded(String name) {
    return 'Bild nicht geladen: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Kein Herauszoomen in Langstreifen';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Webtoon-Doppeltippen zum Zoomen';

  @override
  String get navigate_to_pan => 'Vor dem Blättern Seite verschieben';

  @override
  String get navigate_to_pan_subtitle =>
      'Beim Blättern wird zuerst über die vergrößerte Seite gefahren';

  @override
  String get split_wide_pages => 'Doppelseiten aufteilen';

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
  String get show_navigation_overlay_on_start =>
      'Tippzonen beim Start anzeigen';

  @override
  String get reader_hide_threshold => 'Scrollweg zum Ausblenden der Leiste';

  @override
  String get reader_hide_threshold_highest => 'Sehr kurz (5 px)';

  @override
  String get reader_hide_threshold_high => 'Kurz (13 px)';

  @override
  String get reader_hide_threshold_low => 'Lang (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Sehr lang (47 px)';

  @override
  String get error_no_pages_available => 'Fehler: Keine Seiten verfügbar';

  @override
  String get app_ui_scale => 'Textgröße';

  @override
  String get app_ui_scale_subtitle =>
      'Macht Text, Tasten und Symbole größer oder kleiner';

  @override
  String get allow_concurrent_downloads => 'Gleichzeitige Downloads erlauben';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Von mehreren Quellen gleichzeitig laden. Jede Quelle lädt weiterhin ein Kapitel nach dem anderen.';

  @override
  String get download_delay => 'Download-Verzögerung';

  @override
  String get download_delay_subtitle =>
      'Aus. Eine zufällig schwankende Pause zwischen den Kapiteln schont die Quellen.';

  @override
  String get save_search => 'Suche speichern';

  @override
  String get saved_searches => 'Gespeicherte Suchen';

  @override
  String get enter_search_to_save_first =>
      'Gib zuerst eine Suche ein, um sie zu speichern';

  @override
  String get no_saved_searches =>
      'Für diese Quelle gibt es noch keine gespeicherten Suchen.\nStarte eine Suche und wähle dann „Suche speichern“.';

  @override
  String get source => 'Quelle';

  @override
  String get something_went_wrong => 'Etwas ist schiefgelaufen';

  @override
  String get failed_offline => 'Keine Internetverbindung';

  @override
  String get failed_offline_advice =>
      'Das lädt von selbst, sobald du wieder verbunden bist.';

  @override
  String failed_not_answering(String name) {
    return '$name antwortet nicht';
  }

  @override
  String get failed_not_answering_advice =>
      'Vielleicht ist die Seite kurz nicht erreichbar. Auf diesem Gerät ist alles in Ordnung.';

  @override
  String get startup_failed => 'Tabiyomi konnte nicht gestartet werden';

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
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen wurden nicht geladen',
      one: '1 Quelle wurde nicht geladen',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done von $total haben geantwortet';
  }

  @override
  String get no_titles_match => 'Keine passenden Titel';

  @override
  String get search_by_hand => 'Selbst suchen';

  @override
  String get change_try_another_name => 'Versuche einen anderen Namen';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen fanden andere Titel',
      one: '1 Quelle fand andere Titel',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name und $count weitere suchen noch';
  }

  @override
  String change_searching_one(String name) {
    return '$name sucht noch';
  }

  @override
  String change_newest(String date) {
    return 'zuletzt: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list und $last';
  }

  @override
  String change_only(String ranges) {
    return 'Nur $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Episode $number fehlt';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Kapitel $number fehlt';
  }

  @override
  String change_has_episode(String number) {
    return 'Hat deine Episode $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Hat dein Kapitel $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Du bist bei Episode $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Du bist bei Kapitel $number';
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
      'Fügt neue Serien hinzu und aktualisiert passende. Nichts aus deiner Bibliothek wird entfernt, Einstellungen und Erweiterungen bleiben, wie sie sind.';

  @override
  String get import_mode_replace => 'Ersetzen';

  @override
  String get import_mode_replace_subtitle =>
      'Löscht die aktuelle Bibliothek und ersetzt sie durch das Backup';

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
    return 'Bibliothek durch die aus dem Backup ersetzt. Serien: $count.';
  }

  @override
  String get category_conflict_title => 'Bestehende Kategorien gefunden';

  @override
  String get category_conflict_message =>
      'Das Backup enthält Kategorien, die es in deiner Bibliothek schon gibt. Angehakte nehmen die Titel des Backups auf; Titel der anderen kommen ohne Kategorie dazu.';

  @override
  String get source_conflict_title => 'Quellen nicht gefunden';

  @override
  String get source_conflict_message =>
      'Diese Quellen aus dem Backup passen zu keiner installierten Erweiterung. Behalte den ursprünglichen Namen (Import ohne funktionierende Quelle) oder migriere zu einer installierten Erweiterung, damit die Serien aktualisiert werden können.';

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
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters neue Kapitel',
      one: '1 neues Kapitel',
    );
    return '$newSeries neue Serien, $updatedSeries vorhandene Serien werden aktualisiert und $_temp0 hinzugefügt. Nichts aus deiner Bibliothek wird entfernt.';
  }

  @override
  String get import_summary_confirm => 'Importieren';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels Novels',
      one: '1 Novel',
    );
    return '$manga Manga, $anime Anime, $_temp0 in diesem Backup.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lokale Bücher',
      one: '1 lokales Buch',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lokale Bücher',
      one: '1 lokales Buch',
    );
    return '$_temp0; hier nicht eingerichtete Ordner: $folders.';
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
      other: '$newChapters neue Kapitel',
      one: '1 neues Kapitel',
    );
    return '$newSeries neue Serien importiert, $updatedSeries vorhandene aktualisiert, $_temp0 hinzugefügt.';
  }

  @override
  String get roll_back => 'Zurücksetzen';

  @override
  String get roll_back_confirm_message =>
      'Stellt die Bibliothek auf den Sicherheits-Schnappschuss vor dieser Änderung zurück.';

  @override
  String get restore_without_safety_copy_title => 'Keine Sicherheitskopie';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Deine jetzige Bibliothek konnte nicht gesichert werden ($reason), diese Wiederherstellung lässt sich also nicht zurücknehmen. Trotzdem wiederherstellen?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Trotzdem fortfahren';

  @override
  String get roll_back_done => 'Auf vorherigen Zustand zurückgesetzt.';

  @override
  String get roll_back_undo_description => 'Vor dem Zurücksetzen';

  @override
  String get restoring_backup => 'Bibliothek wird wiederhergestellt…';

  @override
  String get roll_back_last_change => 'Letzte Änderung rückgängig machen';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Schnappschuss: $date – $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Letzte Änderungen zum Zurücksetzen: $count';
  }

  @override
  String get delete_source_title => 'Quelle samt Titeln löschen';

  @override
  String get delete_source_subtitle =>
      'Wähle eine Quelle und entferne all ihre Titel aus deiner Bibliothek, samt Kapiteln, Downloads, Verlauf und Tracking';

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
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount Kapitel',
      one: '1 Kapitel',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount Verlaufseinträge',
      one: '1 Verlaufseintrag',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount Update-Einträge',
      one: '1 Update-Eintrag',
    );
    return 'Dies löscht endgültig $mangaCount Titel, $_temp0, $_temp1 und $_temp2. Tracking-Verknüpfungen bleiben. Rückgängig geht nur durch Zurücksetzen.';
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
      other: '$chapterCount Episoden',
      one: '1 Episode',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount Verlaufseinträge',
      one: '1 Verlaufseintrag',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount Update-Einträge',
      one: '1 Update-Eintrag',
    );
    return 'Dies löscht endgültig $mangaCount Titel, $_temp0, $_temp1 und $_temp2. Tracking-Verknüpfungen bleiben. Rückgängig geht nur durch Zurücksetzen.';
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
    return '$mangaCount Titel von $sourceName gelöscht.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Quelle konnte nicht gelöscht werden: $reason';
  }

  @override
  String get merge_manga_title => 'Doppelte Titel zusammenführen';

  @override
  String get merge_manga_subtitle =>
      'Findet gleichnamige Titel unter derselben Quelle, etwa nach dem Zusammenführen zweier Quellen, und vereint sie zu einem';

  @override
  String get merge_manga_none_found =>
      'Keine wahrscheinlichen Duplikate gefunden.';

  @override
  String get merge_manga_pick_title => 'Mögliche doppelte Titel';

  @override
  String get merge_manga_choose_primary_title =>
      'In welchen Eintrag soll zusammengeführt werden?';

  @override
  String get merge_manga_choose_primary_message =>
      'Die anderen gehen in dem auf, den du wählst.';

  @override
  String get merge_manga_button => 'Zusammenführen';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doppelte Titel in $mangaName zusammengeführt.',
      one: '$count doppelter Titel in $mangaName zusammengeführt.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Titel konnten nicht zusammengeführt werden: $reason';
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
    return '$totalChapters Kapitel in den anderen Einträgen gefunden. $duplicateChapters sind Duplikate und werden verworfen (die Kopie mit Lesefortschritt bleibt), $keptChapters werden hinzugefügt. $duplicateTracks doppelte Tracking-Verknüpfung(en) werden ebenfalls verworfen.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters Episoden in den anderen Einträgen gefunden. $duplicateChapters sind Duplikate und werden verworfen (die Kopie mit Wiedergabefortschritt bleibt), $keptChapters werden hinzugefügt. $duplicateTracks doppelte Tracking-Verknüpfung(en) werden ebenfalls verworfen.';
  }

  @override
  String get memory_overlay => 'Speichernutzung anzeigen';

  @override
  String get memory_overlay_subtitle =>
      'Zeigt live, wie viel Speicher die App belegt. Zum Messen auf dem Gerät: beim Scrollen in der Bibliothek oder beim Lesen beobachten.';

  @override
  String get error_reports => 'Fehlerberichte';

  @override
  String get error_reports_subtitle =>
      'Aufgetretene Fehler und Möglichkeit zur Meldung';

  @override
  String get error_reports_empty => 'Keine Fehler aufgetreten';

  @override
  String get error_reports_empty_hint =>
      'Fehler, die die App abfängt, werden hier aufbewahrt, damit du sie melden kannst.';

  @override
  String get error_reports_likely_cause => 'Wahrscheinliche Ursache';

  @override
  String get error_cause_browser_check =>
      'Die Quelle liegt hinter Cloudflare, und die Prüfung wurde nicht bestanden. Meist hilft es, die Quelle einmal im integrierten Browser zu öffnen.';

  @override
  String get error_cause_network =>
      'Die App konnte das Netzwerk nicht erreichen, oder die Quelle war nicht erreichbar.';

  @override
  String get error_cause_timeout =>
      'Die Antwort auf eine Anfrage hat zu lange gedauert.';

  @override
  String get error_cause_certificate =>
      'Die sichere Verbindung zur Quelle konnte nicht hergestellt werden.';

  @override
  String get error_cause_nested_write =>
      'Ein Schreibvorgang in der Datenbank lief innerhalb eines anderen. Das ist ein Fehler der App, nicht deiner.';

  @override
  String get error_cause_database =>
      'Die Datenbank hat einen Vorgang abgelehnt.';

  @override
  String get error_cause_file =>
      'Eine Datei konnte nicht gelesen oder geschrieben werden, oft wegen einer Speicherberechtigung.';

  @override
  String get error_cause_image =>
      'Ein Bild konnte nicht geladen werden. Vielleicht braucht die Quelle Header, die die Erweiterung nicht sendet, oder der Link ist abgelaufen.';

  @override
  String get error_cause_unsupported =>
      'Etwas, das die App angefordert hat, ist auf dieser Plattform nicht umgesetzt.';

  @override
  String get error_cause_assumption =>
      'Die App ging davon aus, dass etwas vorhanden ist, aber es fehlte. Das ist ein Fehler der App.';

  @override
  String get error_reports_report => 'Auf GitHub melden';

  @override
  String get error_reports_copy => 'Kopieren';

  @override
  String get error_reports_copied => 'In die Zwischenablage kopiert';

  @override
  String get clear => 'Löschen';

  @override
  String get error_reports_extension_failure =>
      'Dies wurde durch eine Erweiterung verursacht, nicht durch Tabiyomi. Erweiterungen werden von den Betreibern des Repositories gewartet, aus dem diese Quelle installiert wurde. Der Quellenname und die geöffnete Seite sind hilfreiche Details für einen Fehlerbericht.';

  @override
  String get error_reports_already_reported => 'Bereits gemeldet';

  @override
  String get error_reports_expected_failure =>
      'Dies liegt normalerweise an der Quelle oder am Netzwerk und nicht an der App: ein abgelaufener Link, ein Serverausfall oder ein Verbindungsabbruch. Sollte nur gemeldet werden, wenn es bei einer ansonsten funktionierenden Quelle dauerhaft auftritt.';

  @override
  String get share_unavailable_copied =>
      'Teilen nicht verfügbar, in Zwischenablage kopiert.';

  @override
  String get onboarding_title => 'Willkommen bei Tabiyomi';

  @override
  String get onboarding_language_title => 'Wähle deine Sprache';

  @override
  String get onboarding_language_body =>
      'Tabiyomi wird in dieser Sprache angezeigt. Du kannst sie später unter Aussehen ändern.';

  @override
  String get onboarding_libraries_body =>
      'Wähle, was du liest und ansiehst. Der Rest bleibt ausgeblendet; du kannst das später unter „Darstellung“ ändern.';

  @override
  String get onboarding_next => 'Weiter';

  @override
  String get onboarding_restore => 'Backup wiederherstellen';

  @override
  String get onboarding_pair => 'Mit anderem Gerät koppeln';

  @override
  String get onboarding_coming_from =>
      'Nutzt du schon Tabiyomi, Mangayomi oder Mihon?';

  @override
  String get onboarding_open_files => 'Dateien öffnen';

  @override
  String get onboarding_local_folder => 'Ordner hinzufügen';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ordner bereits eingerichtet',
      one: '1 Ordner bereits eingerichtet',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, Anime und Novels werden unterstützt. Jeder Titel kommt je nach Inhalt in die passende Bibliothek.';

  @override
  String get onboarding_local_scanning => 'Ordner wird durchsucht';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel gefunden',
      one: '1 Titel gefunden',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Ordner entfernen';

  @override
  String get onboarding_local_in_downloads =>
      'Dies ist der Download-Ordner der App. Fügst du ihn hinzu, entsteht eine zweite, lokale Kopie einer Bibliothek, die die App schon verwaltet.';

  @override
  String get onboarding_local_empty =>
      'Nichts gefunden. Wähle den übergeordneten Ordner.';

  @override
  String get onboarding_repo_failed =>
      'Repository konnte nicht geladen werden. Prüfe die Adresse und deine Verbindung.';

  @override
  String get onboarding_repo_title => 'Quelle hinzufügen';

  @override
  String get onboarding_body =>
      'Tabiyomi hat keine eigenen Quellen. Füge ein Repository über seine Adresse hinzu oder öffne eigene Dateien.';

  @override
  String get onboarding_add => 'Repository hinzufügen';

  @override
  String get onboarding_skip => 'Jetzt überspringen';

  @override
  String get onboarding_continue => 'Fortfahren';

  @override
  String get onboarding_later =>
      'Du kannst später eines in den Einstellungen unter Quellen hinzufügen.';

  @override
  String get onboarding_replay => 'Willkommensbildschirm anzeigen';

  @override
  String get onboarding_replay_subtitle =>
      'Öffnet den Einrichtungsbildschirm erneut';

  @override
  String global_search_no_sources(String itemType) {
    return 'Keine $itemType-Quellen installiert.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Füge unter Durchsuchen ein Repository hinzu und installiere daraus eine Erweiterung.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen',
      one: '1 Quelle',
    );
    return 'Du hast dafür $_temp0, durchsucht werden aber nur fixierte.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fixiere eine oder schalte „Nur fixierte Quellen einbeziehen“ unter Einstellungen > Quellen aus.';

  @override
  String get global_search_all_nsfw =>
      'Alle deine Quellen hierfür sind als NSFW markiert und ausgeblendet.';

  @override
  String get global_search_all_nsfw_hint =>
      'Aktiviere NSFW-Quellen unter Einstellungen > Quellen, um sie zu durchsuchen.';

  @override
  String get related_titles => 'Verwandt';

  @override
  String get related_none =>
      'Keine verwandten Titel für diesen Eintrag gefunden.';

  @override
  String get related_in_order => 'Der Reihe nach';

  @override
  String get related_same_story => 'Dieselbe Geschichte';

  @override
  String get related_if_you_like => 'Wenn dir das gefällt';

  @override
  String get related_you_are_here => 'Du bist hier';

  @override
  String get related_in_your_library => 'in deiner Bibliothek';

  @override
  String get related_seen => 'gesehen';

  @override
  String get related_read => 'gelesen';

  @override
  String related_n_seen(int count) {
    return '$count gesehen';
  }

  @override
  String related_n_read(int count) {
    return '$count gelesen';
  }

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
      'Automatische Updates und Hintergrundprüfungen warten auf WLAN';

  @override
  String get library_update_restrictions => 'Beim Aktualisieren überspringen';

  @override
  String get library_update_skip_ended =>
      'Abgeschlossen, mit allen Episoden oder Kapiteln hier';

  @override
  String get library_update_skip_unread => 'Serien mit ungelesenen Kapiteln';

  @override
  String get library_update_skip_not_started => 'Nicht begonnene Serien';

  @override
  String get library_update_restrictions_subtitle =>
      'Gilt für jede Bibliotheksaktualisierung. Kategorien, für die Aktualisierungen übersprungen werden, bleiben auch bei der Aktualisierung der gesamten Bibliothek ausgeschlossen. Ein abgeschlossener Titel wird trotzdem einmal im Monat geprüft.';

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
  String get speed => 'Tempo';

  @override
  String get speed_slider => 'Temporegler';

  @override
  String get speed_step => 'Schritt';

  @override
  String get speed_slowest => 'Langsamste';

  @override
  String get speed_fastest => 'Schnellste';

  @override
  String get player_sleep => 'Timer';

  @override
  String sound_chapter_of(int current, int total) {
    return 'Kapitel $current von $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Noch $left von $total';
  }

  @override
  String get sound_text_add => 'Text hinzufügen';

  @override
  String get sound_text_none => 'Noch kein Text';

  @override
  String get sound_text_none_hint =>
      'Eine Untertiteldatei mit gleichem Namen neben der Tondatei wird von selbst genommen.';

  @override
  String get sound_text_back => 'Zurück zur Stimme';

  @override
  String get sound_text_bad => 'Kein Text in dieser Datei gefunden';

  @override
  String get sound_text_show => 'Text anzeigen';

  @override
  String get sound_text_cover => 'Cover anzeigen';

  @override
  String get sound_text_replace => 'Text ersetzen';

  @override
  String get sound_text_remove => 'Text entfernen';

  @override
  String get sound_from_files => 'Aus „Dateien“';

  @override
  String get sound_listen_elsewhere =>
      'Ein iPhone oder ein Mac ab Version 26 kann zu einem EPUB oder TXT des Buchs zuhören.';

  @override
  String get sound_listen_download =>
      'Lade zuerst den Ton herunter, um ihn anzuhören';

  @override
  String get sound_listening_this => 'Dieses Kapitel wird angehört';

  @override
  String sound_listening(int percent) {
    return 'Wird angehört · $percent %';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Sprache wird vorbereitet · $percent %';
  }

  @override
  String sound_listened(int percent) {
    return '$percent % angehört';
  }

  @override
  String get sound_listen_go_on => 'Weiter zuhören';

  @override
  String get sound_listen_stop => 'Zuhören beenden';

  @override
  String get sound_listen_no_match =>
      'Die Wörter des Buchs wurden in diesem Ton nicht gefunden';

  @override
  String get sound_listen_system => 'Dieses Gerät kann nicht zuhören';

  @override
  String get sound_listen_language =>
      'Dieses Gerät kann in der Sprache des Buchs nicht zuhören';

  @override
  String get sound_listen_model_failed =>
      'Die Sprache konnte nicht geladen werden';

  @override
  String get sound_listen_sound =>
      'Der Ton dieser Datei konnte nicht gelesen werden';

  @override
  String get sound_listen_book_bad => 'Dieses Buch konnte nicht gelesen werden';

  @override
  String get sound_listen_no_books =>
      'Kein EPUB- oder TXT-Buch in der Bibliothek oder im lokalen Ordner';

  @override
  String get background_listening => 'Ein Buch wird angehört';

  @override
  String get sound_position => 'Position';

  @override
  String sound_left_in_book(String time) {
    return 'Noch $time im Buch';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Noch $time in dieser Datei';
  }

  @override
  String get more_settings => 'Weitere Einstellungen';

  @override
  String get player_skip => 'Überspringen';

  @override
  String get player_full => 'Vollbild';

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
  String get update_errors => 'Update-Fehler';

  @override
  String get no_update_errors => 'Keine Update-Fehler';

  @override
  String get clear_all => 'Alle löschen';

  @override
  String get dismiss => 'Schließen';

  @override
  String get previous_episode => 'Vorherige Episode';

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
  String get share_backup_file => 'Tabiyomi-Backup teilen';

  @override
  String get close => 'Schließen';

  @override
  String get cloudflare_bypass_proxy => 'Proxy zur Cloudflare-Umgehung';

  @override
  String get custom_doh_url => 'Eigene DoH-URL';

  @override
  String get custom_doh_url_helper =>
      'Eine https-Adresse eines DNS-over-HTTPS-Servers, z. B. https://example.com/dns-query';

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
  String get mark_previous_as_seen => 'Vorherige als gesehen markieren';

  @override
  String get mark_all_as_seen => 'Alle als gesehen markieren';

  @override
  String get marked_as_unread => 'Als ungelesen markiert';

  @override
  String get marked_as_seen => 'Als gesehen markiert';

  @override
  String get marked_as_unseen => 'Als ungesehen markiert';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel als gesehen markiert',
      one: '1 Titel als gesehen markiert',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel als ungesehen markiert',
      one: '1 Titel als ungesehen markiert',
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
  String get pin => 'Fixieren';

  @override
  String get unpin => 'Lösen';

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
  String get repository_not_answering => 'antwortet nicht';

  @override
  String get repositories_note =>
      'Eine Adresse genügt: Was sie für Manga, Anime und Novels hat, erscheint unter „Durchsuchen“';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates',
      one: '1 Update',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Anzeigen';

  @override
  String get set_as_default => 'Als Standard festlegen';

  @override
  String get change_display_mode => 'Anzeigemodus ändern';

  @override
  String get activity => 'Aktivität';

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
  String get current_episode => 'Aktuelle Episode';

  @override
  String get series => 'Serien';

  @override
  String get chapters_read => 'Gelesene Kapitel';

  @override
  String get read_or_seen => 'Gelesen/gesehen';

  @override
  String get time_spent => 'Verbrachte Zeit';

  @override
  String get search_settings => 'Einstellungen durchsuchen';

  @override
  String get settings_changed_lately => 'Zuletzt geändert';

  @override
  String reading_mode_for(String name) {
    return 'Lesemodus für $name';
  }

  @override
  String get use_default => 'Standard verwenden';

  @override
  String default_manga_is(String name) {
    return 'Standard für Manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Standard für Langstreifen: $name';
  }

  @override
  String get set_default_manga => 'Als Standard für Manga festlegen';

  @override
  String get set_default_strip => 'Als Standard für Langstreifen';

  @override
  String get is_default_manga => 'Dies ist der Standard für Manga';

  @override
  String get is_default_strip => 'Dies ist der Standard für Langstreifen';

  @override
  String get reading_mode_manga => 'Lesemodus für Manga';

  @override
  String get reading_mode_strips => 'Lesemodus für Langstreifen';

  @override
  String get reading_mode_strips_info =>
      'Für Webtoons, Manhwa und andere mit sehr hohen Seiten';

  @override
  String get page_options => 'Seitenoptionen';

  @override
  String get page_layout => 'Seitenlayout und Zoom';

  @override
  String get all_reader_settings => 'Alle Reader-Einstellungen';

  @override
  String get undo => 'Rückgängig';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aus dem Verlauf entfernt',
      one: 'Aus dem Verlauf entfernt',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Ansehen';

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
    return 'Nächste Episode in $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Bei dieser Episode bleiben';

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
      'Finde unter Durchsuchen einen Titel und füge ihn deiner Bibliothek hinzu.';

  @override
  String get resume_all_downloads => 'Alle Downloads fortsetzen';

  @override
  String get download_failed => 'Fehlgeschlagen';

  @override
  String get download_subtitles_missing => 'Untertitel nicht geladen';

  @override
  String get download_danmaku_missing => 'Danmaku nicht geladen';

  @override
  String get download_extras_missing => 'Untertitel und Danmaku nicht geladen';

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
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden in der Warteschlange',
      one: '1 Episode in der Warteschlange',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles Titeln',
      one: '1 Titel',
    );
    return '$chapters aus $_temp0 eingereiht';
  }

  @override
  String n_selected(int count) {
    return '$count ausgewählt';
  }

  @override
  String get settings_appearance_summary =>
      'Design, Palette, Navigation, Schrift';

  @override
  String get settings_novel_reader_summary =>
      'Schrift, Bedienung, Vorlesen, Nachschlagen';

  @override
  String get learning => 'Lernen';

  @override
  String get settings_learning_summary => 'Wörter in Videos, Manga und Büchern';

  @override
  String get learning_videos => 'Videos';

  @override
  String get learning_tap_word => 'Wort antippen';

  @override
  String get learning_tap_word_info =>
      'In einem Untertitel; das Video wartet solange';

  @override
  String get learning_line_buttons => 'Satztasten';

  @override
  String get learning_line_buttons_info =>
      'Satz zurück, noch mal und nächster Satz, in der Leiste';

  @override
  String get learning_hidden_line => 'Verdeckter Satz';

  @override
  String get learning_hidden_line_info =>
      'Verdeckt, bis du ihn gedrückt hältst';

  @override
  String get learning_second_subtitle => 'Zweiter Untertitel';

  @override
  String get learning_plain_subtitles => 'Namen und [Geräusche] weglassen';

  @override
  String get learning_hold_bubble => 'Sprechblase halten';

  @override
  String get learning_hold_bubble_info =>
      'Liest ihre Wörter und öffnet die Karte';

  @override
  String get learning_hold_bubble_google =>
      'Google Lens liest ihre Wörter, dafür wird die Seite dorthin gesendet';

  @override
  String get learning_picture_reader => 'Wörter liest';

  @override
  String get learning_picture_reader_info =>
      'An Google Lens wird das Bild gesendet';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Dieses iPhone',
      'ipad': 'Dieses iPad',
      'computer': 'Dieser Computer',
      'other': 'Dieses Gerät',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Bücher';

  @override
  String get learning_hard_words => 'Bedeutung über schweren Wörtern';

  @override
  String get learning_hard_words_info =>
      'Für englische Wörter, die seltener sind als die, die du kennst';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Jenseits der $countString häufigsten Wörter';
  }

  @override
  String get learning_story => 'Wer ist das, was bisher geschah';

  @override
  String get learning_story_info => 'Fragt deine KI, nur bis zu deiner Seite';

  @override
  String get learning_words => 'Wörter';

  @override
  String get settings_player_summary =>
      'Wiedergabe, Untertitel, Audio, Danmaku';

  @override
  String get settings_downloads_summary =>
      'Speicherort, lokale Ordner, Speicher';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu und mehr';

  @override
  String get settings_browse_summary => 'Erweiterungen, Repositorys, Netzwerk';

  @override
  String get settings_security_summary => 'App-Sperre, sicherer Bildschirm';

  @override
  String get settings_about_summary => 'Version, Updates, Fehlerberichte';

  @override
  String minutes_left(int minutes) {
    return '≈ noch $minutes Min.';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Noch nicht geladen: $names. Öffne einen Titel, um ihn zu laden.';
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
  String seconds_short(num n) {
    return '$n s';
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Titel samt Verlauf entfernen? Das lässt sich nicht rückgängig machen.',
      one:
          '$n Titel samt Verlauf entfernen? Das lässt sich nicht rückgängig machen.',
    );
    return '$_temp0';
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
      'Die Release-Seite öffnet sich im Browser: Lade dort die .ipa-Datei, signiere und installiere sie.';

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
      other: '$count Titel konnten nicht aktualisiert werden',
      one: '$count Titel konnte nicht aktualisiert werden',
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
      other: '$count Titel getrackt',
      one: '$count Titel getrackt',
      zero: 'Noch nichts getrackt',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Kein Tracker verbunden';

  @override
  String get no_tracker_connected_message =>
      'Sieh hier deine Listen von AniList, MyAnimeList oder Kitsu.';

  @override
  String get edit_metadata => 'Metadaten bearbeiten';

  @override
  String get group_app => 'App';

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
      'Manga und Novels in der ganzen App ausblenden. Ausschalten, um alles zu zeigen.';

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
      'Eine Anime-Startseite in Reihen (Weiterschauen, neue Episoden, Kategorien) statt des flachen Rasters';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Optionale FlareSolverr- oder Byparr-Adresse';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Ein FlareSolverr- oder Byparr-Endpunkt. Leer lassen, um ihn auszuschalten.';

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
  String get shortcut_leave => 'Reader verlassen';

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
  String get autoplay_next => 'Nächste Episode automatisch abspielen';

  @override
  String get autoplay_next_file => 'Nächste Datei automatisch abspielen';

  @override
  String get autoplay_next_file_info => 'In Hörbüchern';

  @override
  String get next_file => 'Nächste Datei';

  @override
  String get previous_file => 'Vorherige Datei';

  @override
  String next_file_in(int seconds) {
    return 'Nächste Datei in $seconds s';
  }

  @override
  String get stay_on_this_file => 'Bei dieser Datei bleiben';

  @override
  String get sleep_file_end => 'Ende der Datei';

  @override
  String get file_ended_early => 'Die Datei endete vorzeitig';

  @override
  String get audio_track => 'Audiospur';

  @override
  String track_number(int number) {
    return 'Spur $number';
  }

  @override
  String skip_time(String time) {
    return '$time überspringen';
  }

  @override
  String get back_and_forward => 'Vor- und Zurückspringen';

  @override
  String cast_unplayable_file(String device) {
    return '$device konnte diese Datei nicht abspielen';
  }

  @override
  String cast_play_on(String device) {
    return 'Auf $device abspielen';
  }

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
  String get no_episodes_yet => 'Noch keine Episoden';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Veraltet';

  @override
  String get group_reading => 'Lesen';

  @override
  String get group_reading_watching => 'Lesen und Schauen';

  @override
  String get novel_reader => 'Novel-Reader';

  @override
  String get all_languages => 'Alle Sprachen';

  @override
  String get read_count => 'Gelesen';

  @override
  String get watched_count => 'Gesehen';

  @override
  String get heard_count => 'Gehört';

  @override
  String get unheard => 'Ungehört';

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
      'Tasten für Reader und Player neu belegen';

  @override
  String get shortcut_reset_all => 'Alle Tastenkürzel zurücksetzen';

  @override
  String get shortcut_press_key =>
      'Taste drücken, um die jetzigen zu ersetzen…';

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
  String get track_change_match => 'Anderen Eintrag verknüpfen';

  @override
  String get track_remove => 'Hier nicht mehr verfolgen';

  @override
  String get track_remove_local_msg =>
      'Status, Fortschritt, Bewertung und Daten werden von diesem Gerät gelöscht';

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
  String get device_sync => 'Geräte synchronisieren';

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
  String device_sync_host_elsewhere(String taken, String port) {
    return 'Port $taken ist belegt, daher lauscht der Host vorerst auf Port $port. Gekoppelte Geräte finden ihn wieder, sobald er zurück auf $taken ist.';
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
      'Kopple mit dem Gerät, das die Synchronisierung hostet, oder mit einem eigenen Sync-Server. Ein Gerät zeigt seinen QR-Code unter „Gerät hinzufügen“.';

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
  String get device_sync_link_title => 'Mit diesem Gerät koppeln?';

  @override
  String device_sync_link_message(String host) {
    return 'Deine Bibliothek, dein Verlauf und deine Einstellungen werden mit $host geteilt. Kopple nur mit einem eigenen Gerät.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'Sync klappt seit $date nicht mehr';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, Seite $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, Seite $page von $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, gelesen';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, gesehen';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, als Nächstes: $next';
  }

  @override
  String n_new(int count) {
    return '$count neu';
  }

  @override
  String next_named(String name) {
    return 'als Nächstes: $name';
  }

  @override
  String get upcoming => 'Demnächst';

  @override
  String get tomorrow => 'Morgen';

  @override
  String get upcoming_episode => 'Neue Episode';

  @override
  String get upcoming_chapter => 'Neues Kapitel';

  @override
  String release_out_not_at(String source) {
    return 'Erschienen, noch nicht bei $source';
  }

  @override
  String get release_looking => 'Suche läuft…';

  @override
  String get release_not_there => 'Noch nicht da';

  @override
  String get release_there => 'Ist da';

  @override
  String get release_other_sources => 'Andere Quellen';

  @override
  String get release_no_other_source => 'Keine andere Quelle hat es';

  @override
  String get nothing_upcoming => 'Noch nichts erwartet';

  @override
  String get nothing_that_day => 'Nichts an diesem Tag';

  @override
  String get show_all_days => 'Alle Tage anzeigen';

  @override
  String get no_fixed_day => 'Kein fester Tag';

  @override
  String get no_dates_known => 'Noch keine Termine bekannt';

  @override
  String get around_this_day => 'etwa an diesem Tag';

  @override
  String last_on(String date) {
    return 'zuletzt am $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first und $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Etwa alle $n Tage',
      one: 'Etwa jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Etwa alle $n Wochen',
      one: 'Etwa jede Woche',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Etwa alle $n Monate',
      one: 'Etwa jeden Monat',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Wann neue Episoden kommen';

  @override
  String get when_new_chapters => 'Wann neue Kapitel kommen';

  @override
  String get release_worked_out => 'Von der App ermittelt';

  @override
  String release_weekly(String day) {
    return '${day}s';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days um $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, laut $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Laut $source.';
  }

  @override
  String release_calendar(String name) {
    return 'dem Kalender von $name';
  }

  @override
  String release_next(String list) {
    return 'Als Nächstes: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number am $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'den letzten $count Episoden',
      one: 'der letzten $count Episode',
    );
    return '$when, geschätzt aus $_temp0. $kept davon kamen an dem Tag';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'den letzten $count Kapiteln',
      one: 'dem letzten $count Kapitel',
    );
    return '$when, geschätzt aus $_temp0. $kept davon kamen an dem Tag';
  }

  @override
  String get release_chosen => 'An Tagen, die ich wähle';

  @override
  String get release_none => 'Es kommt nichts mehr';

  @override
  String get release_none_info =>
      'Verschwindet aus „Demnächst“, Neues wird nicht mehr gesucht';

  @override
  String get release_time => 'Uhrzeit';

  @override
  String get release_any_time => 'Beliebig';

  @override
  String get release_how_often => 'Wie oft';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Wochen',
      one: 'Jede Woche',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Alle $n Wochen am $day';
  }

  @override
  String release_every_month(int n) {
    return 'Jeden Monat am $n.';
  }

  @override
  String release_about(String time) {
    return 'gegen $time';
  }

  @override
  String get release_seems_over => 'Nichts mehr erwartet';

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
  String get device_sync_closed =>
      'Der Host nimmt gerade keine neuen Geräte an. Zeige auf dem Host einen neuen QR-Code an und versuche es erneut.';

  @override
  String get device_sync_closed_by_codes =>
      'Das Koppeln wurde nach fünf falschen Codes beendet.';

  @override
  String get device_sync_code_expired => 'Dieser Code ist abgelaufen.';

  @override
  String get device_sync_new_code => 'Neuer Code';

  @override
  String get device_sync_unreachable =>
      'Host nicht erreichbar. Beide Geräte müssen im selben Netzwerk sein.';

  @override
  String get device_sync_invite_info =>
      'Öffne auf dem anderen Gerät Einstellungen → Sichern und Synchronisieren → Synchronisierung → Mit Gerät oder Server koppeln und scanne diesen Code oder füge den Link ein. Er gilt einmal, 5 Minuten lang.';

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
  String get stop_syncing => 'Synchronisierung beenden';

  @override
  String get device_sync_stop_host_title => 'Hosten beenden?';

  @override
  String get stop_hosting => 'Hosten beenden';

  @override
  String get device_sync_stop_host_message =>
      'Deine anderen Geräte können erst wieder synchronisieren, wenn er wieder läuft. Was der Host gespeichert hat, bleibt auf diesem Gerät.';

  @override
  String get device_sync_scan_hint =>
      'Richte die Kamera auf den QR-Code des Hosts';

  @override
  String get device_sync_no_camera =>
      'Die Kamera kann hier nicht verwendet werden';

  @override
  String get device_sync_camera_off => 'Kein Zugriff auf die Kamera';

  @override
  String sync_refused(String what) {
    return 'Die Synchronisierung wurde wegen $what abgelehnt. Aktualisiere Tabiyomi und den Sync-Server und versuche es dann erneut.';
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
  String get missing_episodes_info =>
      'Keine Episode dieser Serie trägt diese Nummern. Die Quelle hat sie vielleicht nicht oder hat sie anders nummeriert.';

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
  String get danmaku_failed =>
      'Kommentare konnten nicht geladen werden. Zum Wiederholen tippen.';

  @override
  String get show_danmaku => 'Danmaku anzeigen';

  @override
  String get show_danmaku_subtitle =>
      'Laufkommentare von der Quelle oder anderen Seiten';

  @override
  String get danmaku_outline => 'Kontur';

  @override
  String get danmaku_outline_none => 'Keine';

  @override
  String get danmaku_size => 'Größe';

  @override
  String get danmaku_area => 'Bereich';

  @override
  String get danmaku_density => 'Dichte';

  @override
  String get danmaku_hide_spam => 'Spam ausblenden';

  @override
  String get danmaku_hide_types => 'Kommentartypen ausblenden';

  @override
  String get danmaku_scrolling => 'Laufend';

  @override
  String get danmaku_top => 'Oben';

  @override
  String get danmaku_bottom => 'Unten';

  @override
  String get danmaku_repeats => 'Wiederholungen';

  @override
  String get include_danmaku => 'Danmaku mitladen';

  @override
  String get downloading_file => 'Datei wird geladen…';

  @override
  String get file_not_downloaded =>
      'Die Datei konnte nicht geladen werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String book_file_missing(String folder) {
    return 'Die Datei ist nicht in „$folder“: Sie wurde verschoben, umbenannt oder gelöscht.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Die Dateien sind nicht in „$folder“: Sie wurden verschoben, umbenannt oder gelöscht. Dein Fortschritt bleibt erhalten.';
  }

  @override
  String get local_missing_badge => 'Fehlt';

  @override
  String get add_new_books_to => 'Neue Bücher ablegen in';

  @override
  String get keep_books_downloaded_tip =>
      'Bücher in iCloud Drive können zum Platzsparen vom Gerät entfernt und beim Öffnen neu geladen werden. Um sie hier zu behalten, halte in Dateien den Ordner gedrückt und wähle „Geladen behalten“.';

  @override
  String book_not_added(String folder) {
    return '„$folder“ ist nicht erreichbar, daher wurde nichts hinzugefügt. Wähle den Ordner unter Einstellungen, Downloads und Speicher erneut.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Nicht auf diesem Gerät: Der Ordner „$folder“ ist hier nicht eingerichtet. Füge den übergeordneten Ordner hinzu, dann öffnet es sich.';
  }

  @override
  String get book_still_downloading =>
      'iCloud lädt die Datei noch. Versuche es gleich noch einmal.';

  @override
  String get local_icloud_download_failed =>
      'iCloud konnte dieses Buch nicht laden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String book_downloading(String name, String size) {
    return '$name wird geladen ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return '$name wird geladen…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return '$format-Bücher werden nicht unterstützt: $message';
  }

  @override
  String get set_up_folders => 'Ordner einrichten';

  @override
  String get repick_folder => 'Ordner neu wählen';

  @override
  String book_already_there(String names) {
    return 'Schon in deinem Bücherordner: $names';
  }

  @override
  String get import_volumes_title => 'Bände eines Titels?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Diese $count Dateien sehen wie Bände von „$name“ aus. Als einen Titel hinzufügen oder als einzelne Bücher behalten?';
  }

  @override
  String get import_volumes_one => 'Ein Titel';

  @override
  String get import_volumes_separate => 'Einzelne Bücher';

  @override
  String delete_local_files_msg(String files) {
    return '$files wird aus seinem Ordner gelöscht. Damit ist es auf allen Geräten weg, die den Ordner teilen, und das lässt sich nicht rückgängig machen.';
  }

  @override
  String get added_to_library => 'Zur Bibliothek hinzugefügt';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bücher hinzugefügt',
      one: '1 Buch hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return '$name wird hinzugefügt…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return '$name konnte nicht geöffnet werden: $reason';
  }

  @override
  String get pick_folder_hint =>
      'Öffne in der Auswahl den gewünschten Ordner und tippe auf Öffnen';

  @override
  String get folders_unavailable => 'In dieser Installation keine Ordnerwahl';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Dein Signierdienst hat Tabiyomi als $signed signiert, die eigene ID der App ist aber $bundle. iOS erlaubt das direkte Öffnen von Ordnern und Dateien nur, wenn beide übereinstimmen. Daher lassen sich hier keine Ordner wählen, und das Öffnen eines Buchs aus Dateien mit Tabiyomi schlägt fehl. Lege deine Bücher stattdessen in Tabiyomis eigenen Ordner (Dateien › Auf meinem iPhone › Tabiyomi › local), den die App selbst liest, oder füge sie mit Importieren hinzu.';
  }

  @override
  String get show_in_files => 'In Dateien zeigen';

  @override
  String get remove_from_library => 'Aus Bibliothek entfernen';

  @override
  String get delete_file_everywhere => 'Datei überall löschen';

  @override
  String local_files_not_deleted(String titles) {
    return 'Einige Dateien konnten nicht gelöscht werden, daher bleiben diese in der Bibliothek: $titles';
  }

  @override
  String get keep_on_this_device => 'Auf diesem Gerät behalten';

  @override
  String get also_delete_downloads => 'Auch geladene Dateien löschen';

  @override
  String get backup_restored => 'Backup wiederhergestellt';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Die App-Sperre ist aus: Dieses Gerät hat keinen Code und keine Biometrie zum Entsperren mehr.';

  @override
  String get photos_access_denied =>
      'Tabiyomi darf nichts zu Fotos hinzufügen. Erlaube es unter Einstellungen > Datenschutz & Sicherheit > Fotos.';

  @override
  String get picture_not_saved => 'Das Bild konnte nicht gesichert werden';

  @override
  String get picture_not_available => 'Das Bild ist noch nicht geladen';

  @override
  String get downloads_stay_where_they_are =>
      'Bisherige Downloads bleiben in ihrem Ordner. Die App findet und löscht sie dort weiterhin, solange der Ordner existiert. Neue Downloads kommen in den neuen Ordner.';

  @override
  String get mark_previous_as_read => 'Vorherige als gelesen markieren';

  @override
  String get already_downloaded_or_queued =>
      'Schon geladen oder in der Warteschlange';

  @override
  String get no_unread_to_download => 'Nichts Ungelesenes zum Herunterladen';

  @override
  String get no_unwatched_to_download => 'Nichts Ungesehenes zum Herunterladen';

  @override
  String get no_chapters => 'Keine Kapitel';

  @override
  String get no_episodes => 'Keine Episoden';

  @override
  String get no_chapters_match_filters => 'Nichts passt zu den Filtern';

  @override
  String get clear_filters => 'Filter zurücksetzen';

  @override
  String get pull_to_refresh_chapters =>
      'Zum erneuten Abrufen der Quelle nach unten ziehen.';

  @override
  String get device_sync_invite_failed =>
      'Koppeln konnte nicht geöffnet werden. Stelle sicher, dass dieses Gerät der Host ist, und versuche es erneut.';

  @override
  String tracker_update_pending(String tracker) {
    return '$tracker konnte nicht aktualisiert werden. Es wird erneut gesendet, wenn die App öffnet oder das Netz zurück ist.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Fortschritt noch nicht gesendet: folgt, wenn die App öffnet oder das Netz zurück ist';

  @override
  String tracker_login_failed(String tracker) {
    return 'Anmeldung bei $tracker fehlgeschlagen. Versuche es erneut.';
  }

  @override
  String get shelf_search_results => 'Suchergebnisse';

  @override
  String get shelf_continue_watching_series => 'Serien weiterschauen';

  @override
  String get shelf_continue_watching_movies => 'Filme weiterschauen';

  @override
  String get shelf_watchlist_series => 'Gemerkte Serien';

  @override
  String get shelf_watchlist_movies => 'Gemerkte Filme';

  @override
  String get shelf_trending_series => 'Angesagte Serien';

  @override
  String get shelf_trending_movies => 'Angesagte Filme';

  @override
  String get shelf_popular_series => 'Beliebte Serien';

  @override
  String get shelf_popular_movies => 'Beliebte Filme';

  @override
  String get shelf_top_series => 'Beste Serien aller Zeiten';

  @override
  String get shelf_top_movies => 'Beste Filme aller Zeiten';

  @override
  String get shelf_airing_series => 'Laufende Serien';

  @override
  String get shelf_airing_anime => 'Laufende Anime';

  @override
  String get shelf_popular_anime => 'Beliebte Anime';

  @override
  String get shelf_upcoming_anime => 'Kommende Anime';

  @override
  String get shelf_latest_anime => 'Neueste Anime';

  @override
  String get shelf_best_rated_anime => 'Bestbewertete Anime';

  @override
  String get shelf_trending_anime => 'Angesagte Anime';

  @override
  String get shelf_continue_reading => 'Weiterlesen';

  @override
  String get shelf_popular_manga => 'Beliebte Manga';

  @override
  String get shelf_top_manga => 'Top-Manga';

  @override
  String get shelf_top_manhwa => 'Top-Manhwa';

  @override
  String get shelf_top_manhua => 'Top-Manhua';

  @override
  String get shelf_upcoming_manga => 'Kommende Manga';

  @override
  String get shelf_trending_manga => 'Angesagte Manga';

  @override
  String get shelf_latest_manga => 'Neueste Manga';

  @override
  String get shelf_best_rated_manga => 'Bestbewertete Manga';

  @override
  String get shelf_trending_novels => 'Angesagte Novels';

  @override
  String get shelf_popular_novels => 'Beliebte Novels';

  @override
  String get shelf_best_rated => 'Am besten bewertet';

  @override
  String get shelf_most_read => 'Meistgelesen';

  @override
  String repositories_not_read(String names) {
    return 'Nicht lesbar: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Erweiterungen aktualisiert: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Nicht aktualisiert: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Zum erneuten Lesen der Repositorys nach unten ziehen.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Liest die Repositorys beim App-Start. Im Tab Erweiterungen nach unten ziehen, um sie jetzt zu lesen.';

  @override
  String get android_proxy_description =>
      'Optional: die Adresse eines Geräts mit M-Extension-Server, um dort Mihon-Erweiterungen auszuführen.';

  @override
  String get delete_cookies_message =>
      'Dies meldet dich von der Website dieser Quelle in der App ab.';

  @override
  String get uninstall_extension_detail =>
      'Ihre Einstellungen und Anmeldungen werden entfernt. Titel in deiner Bibliothek bleiben.';

  @override
  String get needs_page_tap_zones =>
      'Aktiviere dafür „Zum Blättern an die Seiten tippen“.';

  @override
  String get auto_library_update_when =>
      'Sucht beim Öffnen oder Zurückkehren nach neuen Kapiteln, sobald so viel Zeit vergangen ist. Läuft nie, während die App geschlossen ist.';

  @override
  String get user_agent_reset_hint => 'Leer lassen für den Standard.';

  @override
  String get paused => 'Pausiert';

  @override
  String get queued => 'In Warteschlange';

  @override
  String get download_empty_chapter =>
      'Die Quelle hat ein leeres Kapitel gesendet';

  @override
  String get drag_to_reorder => 'Zum Sortieren ziehen';

  @override
  String get bar_mark_read => 'Gelesen';

  @override
  String get bar_mark_unread => 'Ungelesen';

  @override
  String get bar_mark_seen => 'Gesehen';

  @override
  String get bar_mark_unseen => 'Ungesehen';

  @override
  String get bar_mark_previous => 'Vorherige';

  @override
  String get bar_unbookmark => 'Entmarkieren';

  @override
  String get bar_buttons_title => 'Tasten in der Leiste';

  @override
  String get bar_buttons_help =>
      'Zum Umsortieren ziehen. Was aus ist, bleibt oben unter ⋮.';

  @override
  String get bar_buttons_help_player =>
      'Zum Umsortieren ziehen. Was aus ist, bleibt in den Einstellungen.';

  @override
  String get bar_buttons_help_remote =>
      'Mit den Pfeilen umsortieren. Was aus ist, bleibt oben unter ⋮.';

  @override
  String get bar_names => 'Namen unter den Tasten';

  @override
  String get bar_names_info => 'In den Readern und im Player';

  @override
  String get bar_always_there => 'immer da';

  @override
  String get bar_pages => 'Seiten';

  @override
  String get bar_mode => 'Modus';

  @override
  String get bar_crop => 'Zuschnitt';

  @override
  String get bar_double => 'Doppelt';

  @override
  String get bar_save_page => 'Seite speichern';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Von $group lesen';
  }

  @override
  String get reader_read_copy => 'Andere Version lesen';

  @override
  String get delete_all_downloads => 'Alle Downloads löschen';

  @override
  String get delete_all_downloads_message =>
      'Alle geladenen Kapitel und Episoden werden von diesem Gerät gelöscht und die Warteschlange geleert. Titel bleiben in deiner Bibliothek.';

  @override
  String get downloads_deleted => 'Downloads gelöscht';

  @override
  String get local_folders_read => 'Lokale Ordner neu eingelesen';

  @override
  String local_folder_overlap(String name) {
    return 'Dies überschneidet sich mit $name, das schon hinzugefügt ist.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Zugriff auf $name wiederhergestellt.';
  }

  @override
  String get local_folder_cant_reach => 'Nicht erreichbar';

  @override
  String get local_folder_access_lost => 'Zugriff verloren';

  @override
  String get local_folder_repick => 'Neu wählen';

  @override
  String get local_folder_change_location => 'Speicherort ändern';

  @override
  String get remove_local_folder => 'Ordner entfernen';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel werden',
      one: '1 Titel wird',
      zero: 'Keine Titel werden',
    );
    return 'Deine Dateien bleiben, wo sie sind. $_temp0 ausgeblendet, bis der Ordner wieder hinzugefügt wird.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Alle';

  @override
  String get local_empty_no_folder => 'Noch keine Ordner';

  @override
  String get local_empty_no_folder_msg =>
      'Füge einen Ordner mit deinen Büchern, Manga oder Anime hinzu oder öffne eine Datei aus Dateien.';

  @override
  String get local_empty_no_titles => 'Nichts in deinen Ordnern gefunden';

  @override
  String get local_formats_novel =>
      'Bücher werden aus EPUB-, MOBI-, AZW3-, FB2- und TXT-Dateien gelesen: einzeln oder ein Ordner je Titel.';

  @override
  String get local_formats_novel_no_web =>
      'Bücher werden aus EPUB- und TXT-Dateien gelesen: einzeln oder ein Ordner je Titel. MOBI, AZW3 und FB2 werden nicht unterstützt.';

  @override
  String get local_formats_manga =>
      'Jeder Titel ist ein Ordner mit Kapiteln: Bilderordner oder CBZ-, ZIP-, CBT- und TAR-Dateien. Bilder sind JPG, PNG und WebP.';

  @override
  String get local_formats_anime =>
      'Jeder Titel ist ein Ordner mit Videodateien (MP4, MKV, MOV, AVI, FLV, WMV oder MPEG) oder Audiodateien. Ein Hörbuch in einer Datei (M4B, MP3, M4A, AAC, OGG, Opus oder FLAC) kann auch allein stehen.';

  @override
  String get local_book_in_icloud =>
      'Dieses Buch ist noch in iCloud und noch nicht auf diesem Gerät.';

  @override
  String get local_book_in_icloud_short => 'In iCloud';

  @override
  String get local_book_cant_read => 'Nicht lesbar';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return '$name konnte nicht gelesen werden: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles Titel',
      one: '1 Titel',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders Ordnern',
      one: '1 Ordner',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get local_source_empty => 'Noch nichts gefunden';

  @override
  String get local_title_gone =>
      'Dieser Titel ist nicht mehr in deinen Ordnern.';

  @override
  String local_folder_name_used(String name) {
    return 'Ein Ordner heißt schon $name.';
  }

  @override
  String get local_folder_name_invalid =>
      'Ein Name darf weder / noch \\ enthalten';

  @override
  String get details => 'Details';

  @override
  String get sync_pair_again =>
      'Der Host kennt dieses Gerät nicht mehr. Kopple es unter Einstellungen > Sichern und Synchronisieren erneut mit dem Host.';

  @override
  String get book_copy => 'Kopieren';

  @override
  String get book_highlight => 'Markieren';

  @override
  String get book_note => 'Notiz';

  @override
  String get book_go_to_note => 'Zur Notiz';

  @override
  String get book_copied => 'Kopiert';

  @override
  String get book_lookup_copy_text => 'Ausgewählten Text kopieren';

  @override
  String book_cannot_open(String message) {
    return 'Dieses Buch kann nicht geöffnet werden: $message';
  }

  @override
  String get book_cannot_open_now =>
      'Dieses Buch kann gerade nicht geöffnet werden.';

  @override
  String get book_format_not_supported =>
      'Der Reader dieses Geräts kann nur EPUB- und TXT-Bücher öffnen. Wandle dieses Buch in EPUB um, um es hier zu lesen.';

  @override
  String get book_back => 'Zurück';

  @override
  String book_back_to_page(String page) {
    return 'Zurück zu Seite $page';
  }

  @override
  String get book_back_to_timer => 'Zurück zum Start des Timers';

  @override
  String get bar_listen => 'Vorlesen';

  @override
  String get bar_rotate => 'Drehen';

  @override
  String get bar_scroll => 'Scrollen';

  @override
  String book_page(String page) {
    return 'Seite $page';
  }

  @override
  String book_chapter_short(String number) {
    return 'Kap. $number';
  }

  @override
  String get book_contents => 'Inhalt';

  @override
  String get book_bookmarks => 'Lesezeichen';

  @override
  String get book_highlights => 'Markierungen';

  @override
  String get book_look => 'Themen & Einstellungen';

  @override
  String book_page_of(String current, String total) {
    return '$current von $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Kapitel $current von $total';
  }

  @override
  String book_minutes_left(int count) {
    return 'Noch $count Min. im Kapitel';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Seiten im Kapitel',
      one: 'Noch 1 Seite im Kapitel',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'Noch $time im Buch';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Anderen Fortschritt zeigen';

  @override
  String get book_highlight_deleted => 'Markierung gelöscht';

  @override
  String get book_bookmark_removed => 'Lesezeichen entfernt';

  @override
  String get book_incognito_not_saved =>
      'Inkognito: Markierungen und Notizen werden nicht gesichert.';

  @override
  String get book_underline => 'Unterstreichen';

  @override
  String get book_color_yellow => 'Gelb';

  @override
  String get book_color_green => 'Grün';

  @override
  String get book_color_blue => 'Blau';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Lila';

  @override
  String get book_search_previous => 'Voriger Treffer';

  @override
  String get book_search_next => 'Nächster Treffer';

  @override
  String book_search_position(int current, int total) {
    return '$current von $total';
  }

  @override
  String get book_settings_reset => 'Einstellungen zurückgesetzt';

  @override
  String get vocabulary_no_match => 'Keine gespeicherten Wörter passen';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter gelöscht',
      one: 'Wort gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exportieren';

  @override
  String get book_no_bookmarks =>
      'Noch keine Lesezeichen. Tippe oben auf das Lesezeichen, um eine Seite zu merken.';

  @override
  String get book_no_highlights =>
      'Noch keine Markierungen. Wähle Text aus, um ihn zu markieren oder eine Notiz hinzuzufügen.';

  @override
  String get book_search_hint => 'In diesem Buch suchen';

  @override
  String book_go_to_page(String page) {
    return 'Zu Seite $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Zu Kapitel $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer',
      one: '1 Treffer',
      zero: 'Keine Treffer',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'iOS-Wörterbuch';

  @override
  String get book_translate_into => 'Übersetzen in';

  @override
  String get book_second_language => 'Zweite Sprache';

  @override
  String book_second_language_for(String language) {
    return 'Für Text, der schon $language ist';
  }

  @override
  String get book_lookup => 'Nachschlagen';

  @override
  String get book_device_language => 'Gerätesprache';

  @override
  String get book_lookup_speak => 'Aussprechen';

  @override
  String get book_lookup_save => 'Im Vokabular speichern';

  @override
  String get book_lookup_saved => 'Im Vokabular gespeichert';

  @override
  String get book_lookup_known => 'Schon gespeichert';

  @override
  String get book_lookup_saved_empty => 'Ohne Bedeutung gespeichert';

  @override
  String get book_lookup_removed => 'Aus dem Vokabular entfernt';

  @override
  String get book_lookup_try_part => 'Teil davon nachschlagen:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Das Übersetzen von $languages braucht einen einmaligen Download und geht dann offline.';
  }

  @override
  String get book_lookup_download => 'Laden';

  @override
  String book_lookup_downloading(String languages) {
    return '$languages wird zum Übersetzen auf diesem Gerät vorbereitet';
  }

  @override
  String book_lookup_same(String language) {
    return 'Das ist schon $language. Wähle eine zweite Sprache zum Übersetzen.';
  }

  @override
  String get book_lookup_search_languages => 'Sprachen suchen';

  @override
  String get book_lookup_on_device => 'Auf diesem Gerät';

  @override
  String get book_lookup_recent => 'Zuletzt';

  @override
  String get book_lookup_all => 'Alle Sprachen';

  @override
  String get book_chapter_slow => 'Das Laden dieses Kapitels dauert zu lange.';

  @override
  String get book_lookup_instant => 'Karte beim langen Drücken sofort öffnen';

  @override
  String get book_lookup_edge => 'Kartenposition';

  @override
  String get book_lookup_auto => 'Auto';

  @override
  String get book_lookup_top => 'Oben';

  @override
  String get book_lookup_bottom => 'Unten';

  @override
  String get book_lookup_to_top => 'Karte nach oben';

  @override
  String get book_lookup_to_bottom => 'Karte nach unten';

  @override
  String get book_lookup_in_sentence => 'In diesem Satz';

  @override
  String get book_lookup_ask_meaning => 'KI nach der Bedeutung hier fragen';

  @override
  String get book_lookup_find => 'In diesem Buch suchen';

  @override
  String get book_lookup_remove => 'Aus Vokabular entfernen';

  @override
  String get book_translate => 'Übersetzen';

  @override
  String get book_dictionary => 'Wörterbuch';

  @override
  String get book_translator => 'Übersetzer';

  @override
  String get book_lookup_translation => 'Übersetzung';

  @override
  String get book_lookup_back => 'Zurück';

  @override
  String get book_pronunciation => 'Aussprache';

  @override
  String book_lookup_similar(String words) {
    return 'Ähnlich: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Kein Wörterbuch enthält „$word“.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Kein Eintrag für „$word“ in $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary war nicht erreichbar. Prüfe deine Verbindung.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary hat die Anfrage abgelehnt.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary hat geantwortet, aber die Antwort war nicht lesbar.';
  }

  @override
  String get book_offline_missing =>
      'Das Offline-Wörterbuch ist noch nicht auf diesem Gerät.';

  @override
  String book_lookup_phrase(String phrase) {
    return '$phrase nachschlagen';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name braucht deinen Schlüssel: Trage ihn in den Nachschlage-Einstellungen unter Übersetzer ein.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name hat den Schlüssel abgelehnt$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: zu viele Anfragen oder Kontingent aufgebraucht$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name war nicht erreichbar.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name hat nicht rechtzeitig geantwortet.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name kann $languages nicht übersetzen.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name konnte das nicht übersetzen$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return '$name versuchen';
  }

  @override
  String get book_lookup_not_saved => 'Wort konnte nicht gespeichert werden.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge Englisch–Chinesisch';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Zweisprachig';

  @override
  String get book_dictionary_about_bing => 'Zweisprachig, mit Beispielen';

  @override
  String get book_dictionary_about_cambridge_zh => 'Zweisprachig, für Lernende';

  @override
  String get book_dictionary_about_offline => 'Offline, zweisprachig';

  @override
  String get book_dictionary_about_cambridge => 'Für Lernende, mit Stufen';

  @override
  String get book_dictionary_about_oxford => 'Für Lernende';

  @override
  String get book_dictionary_about_longman => 'Für Lernende';

  @override
  String get book_dictionary_about_google => 'Kurze Definitionen und Synonyme';

  @override
  String get book_dictionary_about_vocabulary => 'Einfach erklärt';

  @override
  String get book_dictionary_en => 'Wörterbuch für Englisch';

  @override
  String get book_dictionary_zh => 'Wörterbuch für Chinesisch';

  @override
  String get book_dictionaries => 'Wörterbücher';

  @override
  String get book_dictionary_other => 'Wörterbuch für andere Sprachen';

  @override
  String get book_dictionaries_order_note =>
      'Das erste aktivierte antwortet. Hat es keinen Eintrag oder ist nicht erreichbar, springen die anderen in dieser Reihenfolge ein.';

  @override
  String get book_offline_state_missing => 'Nicht geladen';

  @override
  String get book_lookup_card_settings => 'Die Karte';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Nicht in $dictionary. Aus $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why Aus $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Keine Antwort von $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Alle Wörterbücher für dieses Wort sind ausgeschaltet.';

  @override
  String get book_lookup_did_you_mean => 'Meintest du:';

  @override
  String get book_dictionary_about_apple =>
      'Von Apple, in den iOS-Einstellungen aktiviert';

  @override
  String get book_dictionary_about_guifan => 'Standardchinesisch, mit Englisch';

  @override
  String get book_dictionary_about_moedict => 'Aus Taiwan, auch ältere Wörter';

  @override
  String get book_dictionary_about_hanying => 'Zweisprachig';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, zweisprachig · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enzyklopädie';

  @override
  String get book_dictionary_about_wiktionary => 'Frei, viele Sprachen';

  @override
  String get book_lookup_google => 'Bei Google suchen';

  @override
  String get book_translator_apple => 'Apple Übersetzen';

  @override
  String get book_translator_ai => 'KI-Modell';

  @override
  String get book_translator_about_google => 'Kostenlos, ohne Schlüssel';

  @override
  String get book_translator_about_apple =>
      'Auf diesem iPhone: Der Text bleibt darauf';

  @override
  String get book_translator_about_deepl =>
      'Dein DeepL-API-Schlüssel; der Gratistarif bietet 500.000 Zeichen pro Monat';

  @override
  String get book_translator_about_azure =>
      'Dein Azure-Translator-Schlüssel; die Gratisstufe bietet 2 Millionen Zeichen pro Monat';

  @override
  String get book_translator_about_ai =>
      'Der Dienst von KI fragen; er sagt auch, was das Wort hier bedeutet';

  @override
  String get book_translator_key => 'Schlüssel';

  @override
  String get book_translator_region => 'Region';

  @override
  String get book_translator_url => 'API-Adresse';

  @override
  String get book_translator_model => 'Modell';

  @override
  String get book_translator_keys_stay =>
      'Schlüssel bleiben im sicheren Speicher dieses Geräts. Sie werden nicht synchronisiert, und nur ein passwortgesperrtes Backup kann sie mitnehmen.';

  @override
  String get book_translator_show_key => 'Schlüssel zeigen';

  @override
  String get book_translator_hide_key => 'Schlüssel verbergen';

  @override
  String get book_translator_key_failed =>
      'Der Schlüssel konnte nicht gespeichert werden. Er gilt, bis die App geschlossen wird.';

  @override
  String get book_form_possessive => 'Possessiv';

  @override
  String get book_form_plural => 'Plural';

  @override
  String get book_form_past => 'Vergangenheit';

  @override
  String get book_form_past_participle => 'Partizip II';

  @override
  String get book_form_ing => 'Partizip I';

  @override
  String get book_form_third => '3. Person Singular';

  @override
  String get book_form_comparative => 'Komparativ';

  @override
  String get book_form_superlative => 'Superlativ';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds von $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Eine Form von $base';
  }

  @override
  String get book_lookup_more => 'Mehr';

  @override
  String get book_lookup_less => 'Weniger';

  @override
  String get book_offline_dictionary => 'Offline-Wörterbuch';

  @override
  String book_offline_delete_msg(String size) {
    return 'Offline-Wörterbuch löschen? Zur Nutzung muss es neu geladen werden ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'Wörterbuch konnte nicht gelöscht werden.';

  @override
  String book_offline_download(String size) {
    return 'Laden ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Wird geladen… $percent %';
  }

  @override
  String get book_offline_failed => 'Wörterbuch konnte nicht geladen werden.';

  @override
  String get book_auto_slower => 'Langsamer';

  @override
  String get book_auto_faster => 'Schneller';

  @override
  String book_auto_wpm(int words) {
    return '$words W/min';
  }

  @override
  String get book_translate_paragraphs => 'Übersetzung unter Absätzen';

  @override
  String get book_translate_paragraphs_about =>
      'Mit dem zum Nachschlagen gewählten Übersetzer';

  @override
  String get book_search_all_chapters => 'Alle Kapitel durchsuchen';

  @override
  String get book_search_opened_only =>
      'Nur heruntergeladene und geöffnete Kapitel wurden durchsucht; die übrigen werden von der Quelle geladen';

  @override
  String get book_pictures => 'Bilder';

  @override
  String book_picture_number(int number) {
    return 'Bild $number';
  }

  @override
  String get book_no_pictures => 'Keine Bilder in diesem Buch.';

  @override
  String get book_no_pictures_opened =>
      'Keine Bilder in den bisher geöffneten Kapiteln.';

  @override
  String get book_pictures_all_chapters => 'In allen Kapiteln suchen';

  @override
  String get book_pictures_opened_only =>
      'Nur bereits geöffnete Kapitel wurden durchgesehen; die übrigen werden von der Quelle geholt';

  @override
  String get book_show_in_book => 'Im Buch zeigen';

  @override
  String get vocabulary => 'Vokabular';

  @override
  String get vocabulary_empty =>
      'Wörter, die du aus der Nachschlagekarte eines Buchs speicherst, erscheinen hier.';

  @override
  String get vocabulary_go_to_place => 'Zur Stelle';

  @override
  String get vocabulary_book_gone =>
      'Dieses Buch ist nicht mehr in deiner Bibliothek.';

  @override
  String get vocabulary_all_books => 'Alle Bücher';

  @override
  String get vocabulary_review => 'Wiederholen';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter heute',
      one: '1 Wort heute',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nichts fällig';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nichts fällig · als Nächstes $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Als Nächstes $when';
  }

  @override
  String get vocabulary_when_later => 'später heute';

  @override
  String get vocabulary_when_tomorrow => 'morgen';

  @override
  String vocabulary_when_day(String day) {
    return 'am $day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute noch $count',
      one: 'Heute noch 1',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Antwort anzeigen';

  @override
  String get review_again => 'Nochmal';

  @override
  String get review_hard => 'Schwer';

  @override
  String get review_good => 'Gut';

  @override
  String get review_easy => 'Einfach';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Für heute fertig';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter wiederholt',
      one: '1 Wort wiederholt',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Zehn weitere';

  @override
  String get anki_add => 'Zu Anki hinzufügen';

  @override
  String get anki_export => 'Für Anki exportieren';

  @override
  String get anki_added => 'Zu Anki hinzugefügt';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Wörter senden',
      one: '1 neues Wort senden',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter an Anki gesendet',
      one: '1 Wort an Anki gesendet',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'In Anki aktualisiert';

  @override
  String get anki_connect_missing =>
      'Öffne Anki mit dem Add-on AnkiConnect, um Karten hinzuzufügen.';

  @override
  String get anki_mobile_missing =>
      'Installiere AnkiMobile, um Karten hinzuzufügen.';

  @override
  String anki_failed(String error) {
    return 'Anki hat die Karte nicht angenommen: $error';
  }

  @override
  String get anki_settings => 'Anki-Karten';

  @override
  String get anki_button => 'Karte mit einem Tipp';

  @override
  String get anki_button_info =>
      'Eine Taste auf der Wortkarte fügt sie sofort zu Anki hinzu';

  @override
  String get anki_word_audio => 'Wortaussprache';

  @override
  String get anki_picture => 'Bild';

  @override
  String get anki_deck => 'Stapel';

  @override
  String get anki_note_type => 'Notiztyp';

  @override
  String get anki_front_field => 'Feld Vorderseite';

  @override
  String get anki_back_field => 'Feld Rückseite';

  @override
  String get anki_profile => 'AnkiMobile-Profil (optional)';

  @override
  String local_scan_failed(String error) {
    return 'Dein Bücherordner konnte nicht gelesen werden: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Deine Bibliothek konnte nicht gesichert werden: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Bücher sind noch in iCloud: Ihre Kapitel kommen über WLAN oder wenn du sie öffnest',
      one: '1 Buch ist noch in iCloud: Seine Kapitel kommen über WLAN oder wenn du es öffnest',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return '$names nicht lesbar: beschädigt oder mit DRM gesperrt';
  }

  @override
  String local_folders_unreachable(String names) {
    return '$names nicht zu öffnen: Der Ordner wurde vielleicht verschoben, oder sein Laufwerk oder iCloud-Zugriff fehlt';
  }

  @override
  String local_folder_unreachable(String names) {
    return '$names kann nicht geöffnet werden: Der Ordner ist nicht mehr zugänglich. Wähle ihn neu.';
  }

  @override
  String get book_note_hint => 'Notiz hinzufügen';

  @override
  String get book_finished => 'Du bist am Ende';

  @override
  String book_next(String name) {
    return 'Weiter: $name';
  }

  @override
  String get book_theme_auto => 'Auto';

  @override
  String get book_theme_white => 'Weiß';

  @override
  String get book_theme_paper => 'Papier';

  @override
  String get book_theme_calm => 'Ruhe';

  @override
  String get book_theme_focus => 'Fokus';

  @override
  String get book_theme_quiet => 'Stille';

  @override
  String get book_theme_night => 'Nacht';

  @override
  String get book_theme_custom => 'Eigenes';

  @override
  String get book_font => 'Schrift';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Schrift für chinesische Bücher';

  @override
  String book_font_delete_msg(String size) {
    return 'Diese Schrift löschen? Zur Nutzung muss sie neu geladen werden ($size).';
  }

  @override
  String get book_font_failed => 'Schrift konnte nicht geladen werden.';

  @override
  String get book_view => 'Ansicht';

  @override
  String get book_view_books => 'Ansicht für Bücher';

  @override
  String get book_view_web => 'Ansicht für Webnovels';

  @override
  String get book_view_pages => 'Seiten';

  @override
  String get book_view_scroll => 'Scrollen';

  @override
  String get book_stop_at_chapter_ends => 'An Kapitelenden anhalten';

  @override
  String get book_page_turn => 'Seitenwechsel';

  @override
  String get book_turn_slide => 'Schieben';

  @override
  String get book_turn_curl => 'Umblättern';

  @override
  String get book_turn_fade => 'Überblenden';

  @override
  String get book_turn_none => 'Ohne';

  @override
  String get book_two_pages => 'Zwei Seiten nebeneinander, wenn breit';

  @override
  String get book_taps => 'Antippen';

  @override
  String get book_taps_margins => 'Ränder blättern';

  @override
  String get book_taps_forward => 'Beide vorwärts';

  @override
  String get book_taps_none => 'Nur Bedienung';

  @override
  String get book_layout => 'Layout';

  @override
  String get book_line_spacing => 'Zeilenabstand';

  @override
  String get book_as_book => 'Wie Buch';

  @override
  String get book_margins => 'Ränder';

  @override
  String get book_line_length => 'Zeilenlänge';

  @override
  String get book_character_spacing => 'Zeichenabstand';

  @override
  String get book_word_spacing => 'Wortabstand';

  @override
  String get book_paragraphs => 'Absätze';

  @override
  String get book_paragraphs_indent => 'Eingerückt';

  @override
  String get book_paragraphs_spaced => 'Mit Abstand';

  @override
  String get book_justify => 'Blocksatz';

  @override
  String get book_hyphenate => 'Silbentrennung';

  @override
  String get book_bold => 'Fetter Text';

  @override
  String get book_publisher_styles => 'Buchgestaltung';

  @override
  String get book_horizontal_text => 'Waagerechter Text';

  @override
  String get book_vertical_text => 'Vertikale Schrift';

  @override
  String get book_marks => 'Markierungen';

  @override
  String get book_no_marks =>
      'Noch nichts markiert. Tippe oben auf das Lesezeichen oder markiere Text zum Hervorheben.';

  @override
  String get book_no_notes =>
      'Noch keine Notizen. Markiere Text, um eine hinzuzufügen.';

  @override
  String book_note_line(String note) {
    return 'Notiz: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String get book_other_buttons => 'Weitere Tasten';

  @override
  String get book_jump_title => 'Gehe zu';

  @override
  String get book_jump_page => 'Seite';

  @override
  String get book_jump_chapter => 'Kapitel';

  @override
  String get book_jump_percent => 'Prozent';

  @override
  String get book_line_guide => 'Zeilenlineal';

  @override
  String get book_status_line => 'Statuszeile';

  @override
  String get book_show_page => 'Seitenzahl';

  @override
  String get book_show_place => 'Seiten- oder Kapitelnummer';

  @override
  String get book_show_pages_left => 'Restliche Seiten im Kapitel';

  @override
  String get book_show_time_left => 'Restzeit im Kapitel';

  @override
  String get book_show_percent => 'Prozent des Buchs';

  @override
  String get book_read_aloud => 'Vorlesen';

  @override
  String get book_nothing_to_read => 'Hier gibt es nichts vorzulesen';

  @override
  String get book_sleep_timer => 'Sleeptimer';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Ende des Kapitels';

  @override
  String get sleep_episode_end => 'Ende der Episode';

  @override
  String get sleep_timer_paused => 'Vom Sleeptimer pausiert';

  @override
  String sleep_timer_again(String length) {
    return 'Sleeptimer neu gestellt: $length';
  }

  @override
  String get sleep_time_left => 'Restzeit';

  @override
  String get sleep_set_for => 'Eingestellt';

  @override
  String get sleep_stops_at => 'Stoppt um';

  @override
  String sleep_stops_at_time(String time) {
    return 'Stoppt um $time';
  }

  @override
  String get sleep_or_at_end => 'Oder stoppen am Ende';

  @override
  String get sleep_this_chapter => 'dieses Kapitels';

  @override
  String get sleep_this_file => 'dieser Datei';

  @override
  String get sleep_this_episode => 'dieser Episode';

  @override
  String get sleep_the_book => 'des Buchs';

  @override
  String get sleep_whole_book => 'das ganze Buch';

  @override
  String sleep_in(String time) {
    return 'in $time';
  }

  @override
  String get tts_back_to_voice => 'Zurück zum Vorgelesenen';

  @override
  String get tts_voice_automatic => 'Automatisch';

  @override
  String get tts_voice_system => 'Die Systemstimme';

  @override
  String get book_voice => 'Stimme';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Erweitert';

  @override
  String get book_voice_download => 'Bessere Apple-Stimme laden';

  @override
  String get book_voice_download_how =>
      'Verlasse Tabiyomi und öffne die Einstellungen von iOS (graues Zahnrad), dann Bedienungshilfen › Lesen & Sprechen › Stimmen. Wähle die Sprache und lade eine als „Erweitert“ oder „Premium“ markierte Stimme. Sie erscheint dann hier.';

  @override
  String get speech_rules => 'Ausspracheregeln';

  @override
  String get speech_rules_empty =>
      'Eine Regel ersetzt einen Namen, ein Wort oder eine Lesung durch die gewünschte Aussprache, bevor eine Stimme sie liest.';

  @override
  String get speech_rule_add => 'Regel hinzufügen';

  @override
  String get speech_rule_edit => 'Regel bearbeiten';

  @override
  String get speech_rule_find => 'Suchen';

  @override
  String get speech_rule_replace => 'Stattdessen sagen';

  @override
  String get speech_rule_regex => 'Regulärer Ausdruck';

  @override
  String get speech_rule_sample => 'Beispielsatz';

  @override
  String get speech_rule_silent => 'Nicht gesprochen';

  @override
  String speech_rule_sounds(String text) {
    return 'Gesprochen als: $text';
  }

  @override
  String get speech_rule_deleted => 'Regel gelöscht';

  @override
  String get removed_from_library => 'Aus Bibliothek entfernt';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel aus Bibliothek entfernt',
      one: '1 Titel aus Bibliothek entfernt',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Aus Bibliothek entfernt, importierte Dateien auch';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel als gelesen markiert',
      one: '1 Titel als gelesen markiert',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel als ungelesen markiert',
      one: '1 Titel als ungelesen markiert',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Noch nichts in dieser Kategorie';

  @override
  String get empty_category_hint =>
      'Halte einen Titel in der Bibliothek gedrückt, um ihn auszuwählen, und lege dann seine Kategorien fest.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles Titeln',
      one: '1 Titel',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters neue Kapitel in $_temp0',
      one: '1 neues Kapitel',
      zero: 'Keine neuen Kapitel',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles Titeln',
      one: '1 Titel',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters neue Episoden in $_temp0',
      one: '1 neue Episode',
      zero: 'Keine neuen Episoden',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel durch deine Update-Einstellungen übersprungen',
      one: '1 Titel durch deine Update-Einstellungen übersprungen',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Update-Fehler gelöscht';

  @override
  String get scale_type_fill_screen => 'Bildschirm füllen';

  @override
  String get scale_type_shrink => 'Nur verkleinern';

  @override
  String get danmaku_outline_thin => 'Dünn';

  @override
  String get danmaku_outline_thick => 'Dick';

  @override
  String get danmaku_no_outline => 'Keine Kontur';

  @override
  String get player_finding_video => 'Video wird gesucht';

  @override
  String get player_other_servers => 'Anderen Server versuchen';

  @override
  String get player_release_to_cancel => 'Loslassen zum Abbrechen';

  @override
  String get player_video_failed => 'Dieses Video wurde nicht geladen';

  @override
  String player_video_failed_from(String source) {
    return 'Das Video von $source wurde nicht geladen';
  }

  @override
  String get danmaku_no_limit => 'Kein Limit';

  @override
  String get danmaku_white => 'Alles in Weiß';

  @override
  String get reload_chapter => 'Kapitel neu laden';

  @override
  String get downloads_disk_full =>
      'Nicht genug Speicherplatz. Downloads sind pausiert.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel in der Warteschlange. Downloads sind pausiert.',
      one: '1 Kapitel in der Warteschlange. Downloads sind pausiert.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden in der Warteschlange. Downloads sind pausiert.',
      one: '1 Episode in der Warteschlange. Downloads sind pausiert.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Letztes Backup';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels Novels',
      one: '1 Novel',
    );
    return 'Jetzt in deiner Bibliothek: $manga Manga, $anime Anime, $_temp0.';
  }

  @override
  String get device_sync_leave_message =>
      'Nichts wird gelöscht, weder hier noch dort. Was du inzwischen hier löschst, kommt zurück, wenn dieses Gerät wieder beitritt.';

  @override
  String get sync_between_devices => 'Zwischen deinen Geräten';

  @override
  String get sync_through_storage => 'Über einen eigenen Speicher';

  @override
  String get sync_pair_with => 'Mit Gerät oder Server koppeln';

  @override
  String get sync_pair_with_summary => 'Code scannen oder Link einfügen';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'Computer',
      'other': 'Gerät',
    });
    return 'Andere mit diesem $_temp0 koppeln lassen';
  }

  @override
  String get sync_let_others_summary =>
      'Er hält die Bibliothek, solange die App offen ist';

  @override
  String get webdav_summary => 'Nextcloud, ein NAS, dein eigener Server';

  @override
  String get webdav_address => 'Adresse';

  @override
  String get webdav_address_invalid => 'Das ist keine Adresse';

  @override
  String get webdav_change => 'Adresse ändern';

  @override
  String get webdav_connect => 'Verbinden';

  @override
  String sync_with_name(String name) {
    return 'Mit $name';
  }

  @override
  String get sync_other_way => 'Anders synchronisieren';

  @override
  String get sync_stop_storage_message =>
      'Nichts wird gelöscht, weder hier noch im Speicher.';

  @override
  String get storage_away => 'Speicher nicht erreichbar';

  @override
  String get storage_away_help => 'Prüfe die Verbindung und die Adresse.';

  @override
  String get storage_certificate =>
      'Dieses Gerät vertraut seinem Zertifikat nicht.';

  @override
  String get storage_sign_in => 'Falscher Name oder falsches Passwort.';

  @override
  String get storage_forbidden =>
      'Diese Anmeldung darf dort keine Dateien ablegen.';

  @override
  String get storage_not_found => 'Unter dieser Adresse gibt es nichts.';

  @override
  String get storage_not_webdav => 'Diese Adresse antwortet nicht als WebDAV.';

  @override
  String get storage_conflict =>
      'Der Speicher konnte die Datei dort nicht ablegen. Prüfe die Adresse.';

  @override
  String get storage_locked =>
      'Eine Datei im Speicher ist gesperrt. Versuch es später erneut.';

  @override
  String get storage_full => 'Der Speicher ist voll.';

  @override
  String get storage_other => 'Der Speicher hat mit einem Fehler geantwortet.';

  @override
  String storage_file_damaged(String device) {
    return 'Eine Datei von $device im Speicher ist beschädigt und wurde ausgelassen.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device hat ein neueres Tabiyomi. Aktualisiere dieses Gerät, um zu übernehmen, was es sendet.';
  }

  @override
  String get storage_device_unnamed => 'Ein anderes Gerät';

  @override
  String get storage_devices_none => 'Noch kein Gerät hat hier synchronisiert';

  @override
  String get storage_forget_message =>
      'Seine Dateien werden aus dem Speicher entfernt. Was es synchronisiert hat, bleibt auf deinen Geräten.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhones',
      'ipad': 'iPads',
      'computer': 'Computers',
      'other': 'Geräts',
    });
    return 'Deine anderen Geräte übernehmen die Bibliothek dieses $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'System',
      'other': 'Gerät',
    });
    return 'Dieses $_temp0 bekommt alles von deinen anderen Geräten';
  }

  @override
  String get sync_upload_storage_info =>
      'Die Daten dieses Geräts überschreiben die deiner anderen Geräte, wo beide etwas haben. Dort wird nichts gelöscht.';

  @override
  String get sync_download_storage_info =>
      'Holt alles aus dem Speicher. Auf diesem Gerät wird nichts gelöscht.';

  @override
  String get storage_forget_unnamed => 'Das andere Gerät entfernen?';

  @override
  String get download_video_quality => 'Videoqualität';

  @override
  String get download_video_quality_subtitle =>
      'Welches Video ein Episoden-Download nimmt, wenn die Quelle mehrere bietet.';

  @override
  String get download_video_first => 'Erstes der Quelle';

  @override
  String get download_video_best => 'Beste';

  @override
  String get download_video_smallest => 'Kleinste';

  @override
  String get keep_screen_on_while_downloading =>
      'Bildschirm beim Laden anlassen';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'Ab iOS 26 laufen von dir gestartete Downloads bei gesperrtem Bildschirm weiter; andere stoppen kurz danach';

  @override
  String get default_category => 'Standardkategorie';

  @override
  String get default_category_description =>
      'Wohin ein Titel kommt, wenn du ihn zur Bibliothek hinzufügst';

  @override
  String get default_category_ask => 'Immer fragen';

  @override
  String get default_category_none => 'Keine Kategorie';

  @override
  String added_to_category(String name) {
    return 'Zu $name hinzugefügt';
  }

  @override
  String get change => 'Ändern';

  @override
  String get mark_all_as_read => 'Alle als gelesen markieren';

  @override
  String get marked_as_read => 'Als gelesen markiert';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Manga',
      'anime': 'Anime',
      'other': 'Manga und Anime',
    });
    return 'Dieses Backup mit deiner Bibliothek zusammenführen oder deine $_temp0 damit ersetzen.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Manga',
      'anime': 'Anime',
      'other': 'Manga und Anime',
    });
    return 'Löscht deine $_temp0 und setzt die aus diesem Backup an ihre Stelle. Alles andere bleibt, wie es ist.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Manga',
      'anime': 'Anime',
      'other': 'Manga und Anime',
    });
    return 'Bereit, deine $_temp0 zu ersetzen';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Manga',
      'anime': 'Anime',
      'other': 'Manga und Anime',
    });
    return 'Dies löscht deine $_temp0 ($currentCount Serien) und ersetzt sie durch $backupCount Serien aus diesem Backup. Alles andere bleibt, auch lokale Bücher. Rückgängig geht nur durch Zurücksetzen.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Manga',
      'anime': 'Anime',
      'other': 'Manga und Anime',
    });
    return 'Deine $_temp0 durch die aus dem Backup ersetzt. Serien: $count.';
  }

  @override
  String get skip_intro_length => 'Sprunglänge';

  @override
  String get danmaku_delay => 'Verzögerung';

  @override
  String get danmaku_delay_hint =>
      'Für Kommentare, die zu früh (+) oder zu spät (-) kommen. Wird für diese Serie gespeichert.';

  @override
  String get fullscreen_phone_info =>
      'Blendet beim Lesen Uhr und Batterie aus.';

  @override
  String get restore_kotatsu_warning =>
      'Dies ersetzt deine Manga und ihre Kategorien durch die aus dem Backup. Anime, Novels und lokale Bücher bleiben. Kapitel und Lesefortschritt werden nicht übernommen.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen sind nicht installiert: $names',
      one: '1 Quelle ist nicht installiert: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'KI fragen';

  @override
  String get ask_grammar => 'Grammatik';

  @override
  String get ask_simpler => 'Einfacher';

  @override
  String get ask_background => 'Hintergrund';

  @override
  String get ask_field_hint => 'Stell eine eigene Frage';

  @override
  String get ask_send => 'Senden';

  @override
  String get ask_stop => 'Stopp';

  @override
  String get ask_thinking => 'Denkt nach…';

  @override
  String ask_asking(String service) {
    return '$service wird gefragt…';
  }

  @override
  String get ask_this_iphone => 'Dieses iPhone';

  @override
  String get ask_my_computer => 'Mein Computer';

  @override
  String get ask_other_address => 'Andere Adresse';

  @override
  String ask_stood_in(String problem) {
    return '$problem Stattdessen hat dieses iPhone geantwortet.';
  }

  @override
  String get ask_settings => 'KI-Einstellungen';

  @override
  String ask_fail_no_key(String service) {
    return '$service hat noch keinen Schlüssel.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service braucht eine Adresse und ein Modell.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service hat den Schlüssel nicht akzeptiert.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'Das $service-Konto hat kein Guthaben mehr.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service hat sein Limit erreicht.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count Token pro Minute',
      'tokens_day': '$count Token pro Tag',
      'requests_day': '$count Anfragen pro Tag',
      'other': '$count Anfragen pro Minute',
    });
    return '$service erlaubt diesem Modell $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Geht in $seconds s von selbst weiter.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Versuche es in $time noch einmal.';
  }

  @override
  String get ask_limit_try_later => 'Versuche es später noch einmal.';

  @override
  String get ask_other_model => 'Anderes Modell';

  @override
  String get ask_other_translator => 'Anderer Übersetzer';

  @override
  String ask_fail_network(String service) {
    return '$service ist nicht erreichbar. Prüfe die Verbindung.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service hat zu lange gebraucht.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service hat diese Frage blockiert.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service kann mit $model nicht antworten. Wähle ein anderes Modell.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model gibt es nur mit einem bezahlten $service-Konto. Wähle ein anderes Modell.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Dein $service-Schlüssel darf $model nicht verwenden. Wähle ein anderes Modell.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'Das ist zu lang für $service. Versuche eine kürzere Auswahl.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service hat selbst ein Problem. Versuche es später erneut.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service hat keine Antwort gesendet.';
  }

  @override
  String get ask_fail_cut =>
      'Die Antwort wurde an ihrer Längengrenze abgeschnitten.';

  @override
  String get ask_stopped => 'Gestoppt.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service konnte nicht antworten: $detail';
  }

  @override
  String get ask_device_off =>
      'Aktiviere Apple Intelligence in den iPhone-Einstellungen, um sein Modell zu nutzen.';

  @override
  String get ask_device_downloading => 'Das iPhone lädt sein Modell noch.';

  @override
  String get ask_device_ineligible =>
      'Dieses iPhone kann Apples Modell nicht ausführen.';

  @override
  String get ask_device_old => 'Apples Modell braucht iOS 26.';

  @override
  String get ask_device_language =>
      'Das Modell dieses iPhones spricht diese Sprache nicht.';

  @override
  String get ask_device_about =>
      'Kostenlos und offline; nichts verlässt das iPhone';

  @override
  String get ask_keyless_note =>
      'Ohne Schlüssel kostenlos: 2 Fragen pro Minute.';

  @override
  String ask_sent(String service) {
    return '$service erhält die Auswahl, ihren Satz und Absatz, Titel und Autor des Buchs und deine Fragen.';
  }

  @override
  String get ask_sent_device => 'Alles bleibt auf diesem iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google erhält die Auswahl, ihren Satz und Absatz, Titel und Autor des Buchs und deine Fragen und darf das mit Gratisschlüsseln Gesendete zur Verbesserung seiner Produkte nutzen.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter gibt die Auswahl, ihren Satz und Absatz, Titel und Autor des Buchs und deine Fragen an das Unternehmen weiter, das das Modell betreibt.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud erhält die Auswahl, ihren Satz und Absatz, Titel und Autor des Buchs und deine Fragen. Laut eigener Angabe speichert es nichts davon.';

  @override
  String get ask_sent_own =>
      'Die Auswahl, ihr Satz und Absatz, Titel und Autor des Buchs und deine Fragen gehen an die eingegebene Adresse.';

  @override
  String get ask_none => 'Keiner eingerichtet';

  @override
  String get ask_group_paid => 'Kostenpflichtig';

  @override
  String get ask_group_own => 'Eigener';

  @override
  String get ask_key_optional => 'Schlüssel (falls verlangt)';

  @override
  String get ask_get_key => 'Schlüssel holen';

  @override
  String get ask_choose_model => 'Aus der Liste des Dienstes wählen';

  @override
  String get ask_no_models => 'Keine Modelle gelistet.';

  @override
  String get ask_models_works => 'Funktioniert';

  @override
  String get ask_models_untried => 'Noch nicht geprüft';

  @override
  String get ask_models_fail => 'Funktioniert nicht';

  @override
  String get ask_models_check => 'Prüfen';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count prüfen',
      one: 'Prüfen',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Prüfung läuft, $done von $total';
  }

  @override
  String get ask_models_patience => 'Zeitlimit für eine Antwort';

  @override
  String get ask_models_patience_about =>
      'Langsamere Modelle stehen unter „Funktioniert nicht“.';

  @override
  String get ask_models_check_about =>
      'Die Prüfung stellt jedem Modell eine kurze Frage.';

  @override
  String get ask_model_credit => 'Braucht Guthaben';

  @override
  String get ask_model_access => 'Für deinen Schlüssel nicht freigegeben';

  @override
  String get ask_model_unfit => 'Beantwortet keine Fragen';

  @override
  String get ask_model_free => 'Kostenlos';

  @override
  String ask_model_slow(int seconds) {
    return 'Brauchte länger als $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'über $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score von 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score von 100';
  }

  @override
  String get ask_sort_both => 'Beste';

  @override
  String get ask_sort_fast => 'Schnellste';

  @override
  String get ask_sort_smart => 'Klügste';

  @override
  String get ask_scores_from =>
      'Klügste: wie viele von 100 Modellen es in Arenas Blindabstimmungen schlägt. ≈ aus Alter und Preis errechnet.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model denkt seit $seconds s nach.';
  }

  @override
  String get ask_testing => 'Wird getestet…';

  @override
  String get ask_answer_in => 'Antwortsprache';

  @override
  String get ask_save_note => 'Als Notiz zum Wort speichern';

  @override
  String get ask_note_saved => 'Als Notiz zum Wort gespeichert';

  @override
  String book_lookup_all_senses(int count) {
    return 'Alle $count Bedeutungen zeigen';
  }

  @override
  String get book_lookup_examples => 'Beispiele';

  @override
  String get book_lookup_has_none => 'kein Eintrag';

  @override
  String get book_lookup_no_reply => 'keine Antwort';

  @override
  String get book_lookup_arrange => 'Wörterbücher anordnen…';

  @override
  String get book_lookup_wants_key => 'braucht Schlüssel';

  @override
  String get book_lookup_keys_languages => 'Schlüssel und Sprachen…';

  @override
  String get ask_meaning => 'Bedeutung hier';

  @override
  String get ask_examples => 'Beispiele';

  @override
  String ask_about(String text) {
    return 'Frage zu „$text“';
  }

  @override
  String get ask_again => 'Erneut fragen';

  @override
  String get ask_listen => 'Anhören';

  @override
  String get ask_device_stand_in =>
      'Dieses iPhone nutzen, wenn der Dienst nicht antwortet';

  @override
  String get ask_who => 'Wer soll antworten?';

  @override
  String get ask_own_key => 'Mit eigenem Schlüssel';

  @override
  String get ask_own_key_about =>
      'Gemini und Groq sind kostenlos, oder ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Hinzufügen oder ändern…';

  @override
  String get ask_who_answers => 'Wer antwortet';

  @override
  String get ask_ready => 'Bereit';

  @override
  String get ask_not_ready => 'Braucht Schlüssel';

  @override
  String get ask_add_service => 'Dienst hinzufügen';

  @override
  String get ask_add_service_about =>
      'Kostenlose, kostenpflichtige, dein eigener Computer';

  @override
  String get ask_answers => 'Antworten';

  @override
  String get ask_language => 'Sprache';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Buch';

  @override
  String get ask_length => 'Länge';

  @override
  String get ask_length_short => 'Kurz';

  @override
  String get ask_length_long => 'Länger';

  @override
  String get ask_at_once => 'Sofort nach der Bedeutung fragen';

  @override
  String get ask_at_once_about => 'Sobald „KI fragen“ geöffnet wird';

  @override
  String get ask_questions_on_card => 'Fragen auf der Karte';

  @override
  String get ask_own_question => 'Eigene Frage';

  @override
  String get ask_own_question_hint => 'Woher kommt dieses Wort?';

  @override
  String ask_use_service(String service) {
    return '$service verwenden';
  }

  @override
  String ask_remove_service(String service) {
    return '$service entfernen';
  }

  @override
  String get ask_suggested => 'Empfohlen';

  @override
  String ask_works(String service, String seconds) {
    return 'Funktioniert. $service hat in $seconds s geantwortet.';
  }

  @override
  String get ask_get_free_key => 'Kostenlosen Schlüssel holen';

  @override
  String get ask_with_free_key => 'Mit kostenlosem Schlüssel';

  @override
  String get ask_no_key_about => 'Ohne Schlüssel, 2 Fragen pro Minute';

  @override
  String get ask_group_free_all => 'Kostenlos';

  @override
  String get ask_translator_needs => 'Wähle einen Dienst zum Übersetzen';

  @override
  String ask_removed(String service) {
    return '$service entfernt';
  }

  @override
  String get manga_reader => 'Manga-Reader';

  @override
  String get downloads_and_storage => 'Downloads und Speicher';

  @override
  String get backup_and_sync => 'Sichern und Synchronisieren';

  @override
  String get group_files_sources => 'Dateien und Quellen';

  @override
  String get settings_tab_backup => 'Backup';

  @override
  String get settings_tab_pages => 'Seiten';

  @override
  String get settings_tab_controls => 'Bedienung';

  @override
  String get settings_tab_page => 'Seite';

  @override
  String get settings_tab_controls_screen => 'Bedienung und Bildschirm';

  @override
  String get settings_library_summary => 'Updates, Kategorien';

  @override
  String get settings_backup_summary => 'Backups, Sync zwischen Geräten';

  @override
  String get settings_voice_per_language => 'Je Sprache gewählt';

  @override
  String settings_needs_on(String name) {
    return 'Sichtbar, wenn „$name“ an ist';
  }

  @override
  String settings_needs_off(String name) {
    return 'Sichtbar, wenn „$name“ aus ist';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Sichtbar, wenn „$name“ auf „$value“ steht';
  }

  @override
  String get settings_needs_dark => 'Sichtbar in dunklem Design';

  @override
  String get settings_needs_categories => 'Sichtbar, sobald es Kategorien gibt';

  @override
  String get discard_changes => 'Änderungen verwerfen?';

  @override
  String get discard => 'Verwerfen';

  @override
  String get settings_needs_change =>
      'Sichtbar nach einer rücknehmbaren Bibliotheksänderung';

  @override
  String get flash_frequency => 'Blinkhäufigkeit';

  @override
  String get flash_length => 'Blinkdauer';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Seiten',
      one: 'Jede Seite',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Videodekodierung';

  @override
  String get group_scripts => 'Skripte';

  @override
  String get subtitle_appearance => 'Untertiteldarstellung';

  @override
  String chapter_numbered(int number) {
    return 'Kapitel $number';
  }

  @override
  String get add_files => 'Dateien hinzufügen';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Noch $time';
  }

  @override
  String get downloads_by_title_info =>
      'Zeigt, was jeder Titel belegt, und löscht Kapitel oder Episoden';

  @override
  String get free_space => 'Platz schaffen';

  @override
  String get delete_read_downloads => 'Gelesenes und Gesehenes löschen';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Downloads',
      one: '1 Download',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Downloads gelöscht',
      one: 'Download gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Größte zuerst';

  @override
  String page_of(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String get unfinished => 'Unvollendet';

  @override
  String get source_check_title => 'Meine Quellen prüfen';

  @override
  String get source_check_subtitle =>
      'Fragt jede installierte Quelle nach ihrer ersten Seite';

  @override
  String get source_check_start => 'Erneut prüfen';

  @override
  String get source_check_stop => 'Stopp';

  @override
  String source_check_progress(int done, int total) {
    return 'Prüfung: $done von $total haben geantwortet';
  }

  @override
  String source_check_last(String when) {
    return 'Zuletzt geprüft: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen brauchen Aufmerksamkeit',
      one: '1 Quelle braucht Aufmerksamkeit',
      zero: 'Jede antwortende Quelle funktioniert',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Wartet';

  @override
  String get source_check_asking => 'Wird geprüft';

  @override
  String get source_check_unchecked => 'Nicht geprüft';

  @override
  String get source_check_works => 'Funktioniert';

  @override
  String source_check_slow(int seconds) {
    return 'Funktioniert, aber langsam ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Antwort ohne Titel';

  @override
  String get source_problem_browser => 'Prüfung im Browser nötig';

  @override
  String get source_problem_refused => 'Die Website hat die Anfrage abgelehnt';

  @override
  String get source_problem_busy => 'Zu oft gefragt: kurz warten';

  @override
  String get source_problem_page_missing =>
      'Seite nicht gefunden: Website evtl. umgezogen';

  @override
  String get source_problem_site_not_found =>
      'Adresse der Website nicht gefunden';

  @override
  String get source_problem_no_connection => 'Keine Verbindung möglich';

  @override
  String get source_problem_site_down => 'Die Website hat Probleme';

  @override
  String get source_problem_timed_out => 'Keine Antwort in der Zeit';

  @override
  String get source_problem_extension => 'Fehler in der Erweiterung';

  @override
  String get source_check_open_web => 'In Webansicht öffnen';

  @override
  String get source_check_hide => 'Quelle ausblenden';

  @override
  String source_hidden(String name) {
    return '$name ist ausgeblendet. Der Filter unter Durchsuchen zeigt sie wieder.';
  }

  @override
  String get sourceless_title => 'Titel ohne Quelle';

  @override
  String get sourceless_none =>
      'Jeder Titel in deiner Bibliothek hat seine Quelle';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Installieren';

  @override
  String get sourceless_installing => 'Wird installiert';

  @override
  String get missing_sources_title => 'Deine Bibliothek ist wieder da';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Manga',
      one: '1 Manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anime',
      one: '1 Anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Novels',
      one: '1 Novel',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zum Öffnen brauchen sie $count Quellen:',
      one: 'Zum Öffnen brauchen sie eine Quelle:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen installieren',
      one: '1 Quelle installieren',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return '$index von $count wird installiert';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen installiert',
      one: '1 Quelle installiert',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return '$name installieren';
  }

  @override
  String extension_installed(String name) {
    return '$name installiert';
  }

  @override
  String get open => 'Öffnen';

  @override
  String get later => 'Später';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Titel haben eine Quelle, die keines deiner Repositorys anbietet. Sie stehen unter „Titel ohne Quelle“.',
      one: '1 Titel hat eine Quelle, die keines deiner Repositorys anbietet. Er steht unter „Titel ohne Quelle“.',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first und $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second und $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Titel brauchen ihre Quellen. Füge die Repositorys hinzu, aus denen sie stammen.',
      one: '1 Titel braucht seine Quelle. Füge das Repository hinzu, aus dem sie stammt.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen fehlen.',
      one: '1 Quelle fehlt.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel lassen sich noch nicht öffnen.',
      one: '1 Titel lässt sich noch nicht öffnen.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Alle Quellen durchsuchen';

  @override
  String get discover => 'Entdecken';

  @override
  String get filter_languages => 'Sprachen filtern';

  @override
  String get own_files => 'Eigene Dateien';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'Computer',
      'other': 'Gerät',
    });
    return 'Auf diesem $_temp0';
  }

  @override
  String get shelf_this_season => 'Diese Season';

  @override
  String get source_advice_browser =>
      'Öffne sie in der Webansicht, bestehe die Prüfung und versuche es erneut.';

  @override
  String site_check_title(String site) {
    return '$site möchte wissen, dass du ein Mensch bist';
  }

  @override
  String get site_check_advice =>
      'Bestehe die Prüfung einmal, dann lädt diese Seite von selbst.';

  @override
  String get site_check_open => 'Prüfung öffnen';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel warten darauf',
      one: '1 Titel wartet darauf',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Öffne sie in der Webansicht: Vielleicht will sie eine Prüfung oder Anmeldung.';

  @override
  String get source_advice_busy =>
      'Warte ein paar Minuten und versuche es erneut.';

  @override
  String get source_advice_page_missing =>
      'Prüfe die Adresse in den Quelleneinstellungen oder aktualisiere die Erweiterung.';

  @override
  String get source_advice_site_not_found =>
      'Prüfe deine Verbindung und die Adresse in den Quelleneinstellungen.';

  @override
  String get source_advice_no_connection =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get source_advice_site_down => 'Versuche es später erneut.';

  @override
  String get source_advice_timed_out =>
      'Versuche es erneut oder prüfe in der Webansicht, ob die Website läuft.';

  @override
  String get source_advice_extension =>
      'Suche nach einem Update der Erweiterung.';

  @override
  String source_scrambles_pages(String name) {
    return '$name verwürfelt seine Seitenbilder und braucht einen Schritt, den diese App nicht ausführt';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'Bilddaten',
      'zip': 'ZIP-Eintrag',
      'other': 'Text',
    });
    return '$name liefert Seiten, die diese App noch nicht anzeigen kann ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Der Erweiterungsserver hat mit HTTP $status geantwortet';
  }

  @override
  String extension_server_silent(int status) {
    return 'Der Erweiterungsserver hat nichts gesendet (HTTP $status). Prüfe unter Einstellungen > Durchsuchen > Erweiterungsserver, ob er läuft.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Die Antwort des Erweiterungsservers konnte nicht gelesen werden (HTTP $status)';
  }

  @override
  String get episode_details => 'Episodendetails';

  @override
  String get web_episode_info => 'Episodentitel und -bilder aus dem Web';

  @override
  String get web_episode_info_info =>
      'Auch Erscheinungstage, Filler-Markierungen und Wertungen. Sendet den Namen des Titels an AniList und AniZip, einen chinesischen an Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Episode $number läuft $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Episode $number läuft heute, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Episode $number läuft morgen, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Neues Kapitel erwartet: ca. $day';
  }

  @override
  String get chapter_expected_today => 'Neues Kapitel heute erwartet';

  @override
  String get chapter_expected_tomorrow => 'Neues Kapitel morgen erwartet';

  @override
  String next_release(String day) {
    return 'Nächstes Release: $day';
  }

  @override
  String get next_release_today => 'Nächstes Release: heute';

  @override
  String get next_release_tomorrow => 'Nächstes Release: morgen';

  @override
  String episode_expected(String day) {
    return 'Neue Episode etwa am $day erwartet';
  }

  @override
  String get episode_expected_today => 'Neue Episode heute erwartet';

  @override
  String get episode_expected_tomorrow => 'Neue Episode morgen erwartet';

  @override
  String get blur_unwatched_pictures =>
      'Bilder ungesehener Episoden weichzeichnen';

  @override
  String get blur_unwatched_pictures_info => 'Die nächste bleibt scharf';

  @override
  String get stall_title => 'Das Laden dauert lange';

  @override
  String get no_internet => 'Kein Internet';

  @override
  String get lock_stream_ended => 'Der Stream ist abgebrochen';

  @override
  String get lock_file_gone => 'Die Datei ist nicht mehr da';

  @override
  String get lock_sound_taken => 'Eine andere App hat den Ton übernommen';

  @override
  String try_server(String server) {
    return '$server versuchen';
  }

  @override
  String get keep_waiting => 'Weiter warten';

  @override
  String get load_again => 'Neu laden';

  @override
  String get reader_translate_page => 'Seite übersetzen';

  @override
  String get reader_show_original => 'Original anzeigen';

  @override
  String get reader_translating => 'Wird übersetzt…';

  @override
  String get reader_reading_page => 'Seite wird gelesen';

  @override
  String reader_words_unread(String name) {
    return '$name konnte die Seite nicht lesen.';
  }

  @override
  String get reader_load_page_again => 'Diese Seite neu laden';

  @override
  String get reader_load_again_failed =>
      'Diese Seite konnte nicht neu geladen werden.';

  @override
  String get reader_go_to_page => 'Zu Seite gehen';

  @override
  String get torrent_waiting => 'Warten auf den Torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Peers',
      one: '1 Peer',
      zero: 'Noch keine Peers',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent % geladen';
  }

  @override
  String get torrent_no_peers => 'Kein Peer hat für diesen Torrent geantwortet';

  @override
  String get scrub_pictures => 'Vorschaubilder beim Spulen';

  @override
  String get scrub_pictures_info =>
      'Zeigt das Bild an der gezogenen Stelle; lädt etwas mehr vom Stream';

  @override
  String get skip_stream_ads => 'Werbung in Streams überspringen';

  @override
  String get skip_stream_ads_info =>
      'Lässt in ein Video eingefügte Werbung beim Abspielen und Herunterladen weg';

  @override
  String subtitle_key_refused(String source) {
    return '$source: Schlüssel abgelehnt';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: Limit erreicht';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: keine Antwort';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: nicht erreichbar';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: abgelehnt';
  }

  @override
  String get subtitle_broken => 'Konnte nicht geöffnet werden';

  @override
  String get subtitle_fragment => 'Nur wenige Zeilen';

  @override
  String get subtitle_other_language => 'In einer anderen Sprache';

  @override
  String subtitle_loaded(String source) {
    return 'Untertitel geladen: $source';
  }

  @override
  String get cast => 'Auf Fernseher streamen';

  @override
  String get cast_searching => 'Fernseher werden gesucht…';

  @override
  String get cast_none_found =>
      'Kein Chromecast oder Google TV gefunden. Der Fernseher muss im selben WLAN sein.';

  @override
  String get cast_local_network =>
      'Für Tabiyomi muss in den Einstellungen außerdem „Lokales Netzwerk“ aktiviert sein.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Apple TV oder AirPlay-Fernseher wählen';

  @override
  String cast_airplay_play(String device) {
    return 'Video auf $device abspielen';
  }

  @override
  String cast_connecting(String device) {
    return 'Verbinden mit $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Erneutes Verbinden mit $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Wird auf $device geladen…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Wiedergabe auf $device';
  }

  @override
  String get cast_stop => 'Streamen beenden';

  @override
  String get cast_volume => 'TV-Lautstärke';

  @override
  String get cast_torrent => 'Torrents laufen nicht auf einem Fernseher.';

  @override
  String get cast_separate_audio =>
      'Dieser Ton ist eine eigene Datei, die ein Fernseher nicht mitspielen kann. Wähle zum Streamen den Ton des Videos.';

  @override
  String cast_format(String device, String format) {
    return '$device kann $format-Video nicht abspielen.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device kann $format-Ton nicht abspielen.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Verbindung zu $device nicht möglich';
  }

  @override
  String cast_unplayable(String device) {
    return '$device konnte dieses Video nicht abspielen';
  }

  @override
  String cast_lost(String device) {
    return 'Verbindung zu $device verloren. Vielleicht läuft es dort noch.';
  }

  @override
  String cast_ended(String device) {
    return 'Streamen auf $device beendet';
  }

  @override
  String cast_sound_only(String device) {
    return '$device spielt nur Ton ab';
  }

  @override
  String get cast_no_network => 'Zum Streamen mit einem WLAN verbinden';

  @override
  String get backup_copy_to_sync =>
      'Automatische Backups auf Sync-Computer kopieren';

  @override
  String get backup_copy_never => 'Noch kein Backup kopiert';

  @override
  String backup_copy_last(String when, String size) {
    return 'Letzte Kopie: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'Das letzte Backup war zu groß für den Sync-Computer (Limit $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Aktualisiere den Sync-Computer, um Backups dort zu behalten';

  @override
  String get backup_copy_needs_auto => 'Automatische Backups sind aus';

  @override
  String get settings_needs_sync_computer =>
      'Sichtbar bei Kopplung mit einem Sync-Computer';

  @override
  String get settings_needs_paired =>
      'Erscheint, sobald dieses Gerät gekoppelt ist';

  @override
  String get sync_backups_title => 'Auf deinem Sync-Computer';

  @override
  String get sync_backups_loading => 'Backups werden gesucht…';

  @override
  String get sync_backups_none => 'Dort noch keine Backups';

  @override
  String get sync_backups_unreachable => 'Sync-Computer nicht erreichbar';

  @override
  String sync_backups_this_device(String name) {
    return '$name (dieses Gerät)';
  }

  @override
  String get sync_backups_downloading => 'Backup wird geladen';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done von $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Backup konnte nicht geladen werden: $error';
  }

  @override
  String get sync_backups_gone =>
      'Dieses Backup ist nicht mehr auf dem Sync-Computer';

  @override
  String get device_sync_backups_section => 'Hier abgelegte Backups';

  @override
  String get device_sync_backups_info =>
      'Gekoppelte Geräte kopieren ihr neuestes automatisches Backup hierher. Von jedem Gerät bleiben die letzten fünf.';

  @override
  String get device_sync_backup_delete_title => 'Dieses Backup löschen?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'Computer',
      'other': 'Gerät',
    });
    return 'Die Kopie des Backups von $name ($when) wird von diesem $_temp0 entfernt.';
  }

  @override
  String get notify_new_chapters => 'Über neue Kapitel benachrichtigen';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Prüft ein paarmal am Tag, wenn $system es erlaubt, und sendet eine stille Mitteilung zu neuen Kapiteln und Episoden.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Mitteilungen sind für Tabiyomi aus. Erlaube sie in den $system-Einstellungen unter Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'Die Hintergrundaktualisierung ist in den iOS-Einstellungen aus, daher wird bei geschlossener App nichts gesucht.';

  @override
  String get notify_new_chapters_restricted =>
      'Android schränkt die Akkunutzung von Tabiyomi ein, daher wird bei geschlossener App nichts gesucht.';

  @override
  String get open_settings => 'Einstellungen öffnen';

  @override
  String get turn_on => 'Aktivieren';

  @override
  String get not_now => 'Nicht jetzt';

  @override
  String get new_chapters_title => 'Neue Kapitel';

  @override
  String get new_episodes_title => 'Neue Episoden';

  @override
  String get new_chapters_and_episodes_title => 'Neue Kapitel und Episoden';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Titeln',
      one: 'In 1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications =>
      'Mitteilungen für diesen Titel ausschalten';

  @override
  String get unmute_title_notifications =>
      'Mitteilungen für diesen Titel einschalten';

  @override
  String tv_hidden_categories(String all) {
    return 'Alle Titel liegen in ausgeblendeten Kategorien.\nHalte OK auf „$all“, um eine einzublenden.';
  }

  @override
  String get tv_no_match => 'Kein passender Anime';

  @override
  String tv_no_match_in(String category) {
    return 'Kein passender Anime in „$category“';
  }

  @override
  String get tv_filters_match_none =>
      'Kein Anime passt zu den aktuellen Filtern.\nÄndere sie mit der Taste neben der Suche.';

  @override
  String get recently_added => 'Kürzlich hinzugefügt';

  @override
  String get tv_category_empty =>
      'Noch kein Anime in dieser Kategorie.\nFüge Titel über die Detailseite eines Titels hinzu.';

  @override
  String tv_resume_at(String time) {
    return 'bei $time';
  }

  @override
  String tv_new_count(int count) {
    return '$count neu';
  }

  @override
  String get decoder_auto_hardware => 'Auto (Hardware)';

  @override
  String get decoder_software => 'Software (ohne Hardware)';

  @override
  String source_has_episode(String number) {
    return 'Hat Episode $number';
  }

  @override
  String get source_not_there => 'Nicht vorhanden';

  @override
  String get source_no_answer => 'Keine Antwort';

  @override
  String get source_playing_now => 'Läuft gerade';

  @override
  String back_to_source(String source) {
    return 'Zurück zu $source';
  }

  @override
  String get no_other_source_installed => 'Keine andere Quelle installiert';

  @override
  String get auto_server => 'Selbst den Server wechseln';

  @override
  String get auto_server_info => 'Nach einem Fehler oder 20 Sekunden ohne Bild';

  @override
  String player_trying_server(String server) {
    return 'Versuche $server';
  }

  @override
  String get stream_stats => 'Stream-Infos';

  @override
  String get stream_stats_info =>
      'Größe, Codec, Tempo und verlorene Bilder über dem Video';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s im Voraus';
  }

  @override
  String stats_dropped(int count) {
    return '$count verloren';
  }

  @override
  String get mobile_data_quality => 'Höchste Qualität bei mobilen Daten';

  @override
  String get mobile_data_as_given => 'Wie die Quelle sie liefert';

  @override
  String get frame_back => 'Voriges Bild';

  @override
  String get frame_forward => 'Nächstes Bild';

  @override
  String get skip_mark_start => 'Beginnt hier';

  @override
  String get skip_mark_end => 'Endet hier';

  @override
  String skip_mark_at(String time) {
    return 'Bild bei $time';
  }

  @override
  String get skip_left_after => 'Übrig nach dem Ending';

  @override
  String get frame => 'Bild';

  @override
  String get unread_only => 'Nur ungelesene';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aus Updates entfernt',
      one: 'Aus Updates entfernt',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Noch nicht geprüft';

  @override
  String get checked_just_now => 'Gerade geprüft';

  @override
  String checked_when(String when) {
    return 'Geprüft: $when';
  }

  @override
  String get checked_yesterday => 'Gestern geprüft';

  @override
  String n_failed(int count) {
    return '$count fehlgeschlagen';
  }

  @override
  String get check_now => 'Jetzt prüfen';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'Episoden',
      'other': 'Kapitel',
    });
    return 'Über neue $_temp0 informieren';
  }

  @override
  String get install_the_source => 'Quelle installieren';

  @override
  String get change_source => 'Quelle wechseln';

  @override
  String get source_not_installed => 'Die Quelle ist nicht installiert';

  @override
  String get show_original => 'Original zeigen';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown von $count';
  }

  @override
  String get description_not_loaded =>
      'Beschreibung konnte nicht geladen werden';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quellen erneut versuchen',
      one: '1 Quelle erneut versuchen',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source ist nicht installiert';
  }

  @override
  String get no_downloads_hint =>
      'Was du zum Lesen oder Ansehen ohne Netz herunterlädst, erscheint hier.';

  @override
  String get delete_watched_downloads => 'Gesehenes löschen';

  @override
  String get delete_read_only_downloads => 'Gelesenes löschen';

  @override
  String done_of_total(String done, String total) {
    return '$done von $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Nicht eingerichtet';

  @override
  String get not_synced_yet => 'Noch nicht synchronisiert';

  @override
  String synced_with(String time, String host) {
    return '$time mit $host';
  }

  @override
  String n_left(int count) {
    return '$count übrig';
  }

  @override
  String n_today(int count) {
    return '$count heute';
  }

  @override
  String get titles_tile => 'Titel';

  @override
  String get remove_from_continue => 'Aus „Fortsetzen“ entfernen';

  @override
  String get removed_from_continue => 'Aus „Fortsetzen“ entfernt';

  @override
  String get title_page => 'Titelseite';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel entfernen',
      one: '$count Titel entfernen',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Alle $kind-Quellen durchsuchen';
  }

  @override
  String get search_extensions => 'Erweiterungen suchen';

  @override
  String get reset_filters => 'Filter zurücksetzen';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten übrig',
      one: '1 Seite übrig',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Zweisprachig';

  @override
  String get speech_rules_none => 'Noch keine Regeln';

  @override
  String get not_on_this_device => 'Nicht auf diesem Gerät';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'Der Ordner „$folder“ ist hier nicht eingerichtet. Füge den Ordner hinzu, in dem er liegt, dann lässt es sich öffnen.';
  }

  @override
  String get cannot_open_title => 'Kann nicht geöffnet werden';

  @override
  String get book_cannot_open_title => 'Dieses Buch kann nicht geöffnet werden';

  @override
  String get book_tab_look => 'Aussehen';

  @override
  String get book_tab_words => 'Wörter';

  @override
  String get book_by_day => 'Tagsüber';

  @override
  String get book_at_night => 'Nachts';

  @override
  String get book_all_books => 'Alle Bücher';

  @override
  String get book_this_book => 'Dieses Buch';

  @override
  String get book_own_look => 'Dieses Buch hat ein eigenes Aussehen';

  @override
  String get book_use_all_books => 'Aussehen aller Bücher verwenden';

  @override
  String get book_font_add => 'Schriftart hinzufügen';

  @override
  String get book_font_not_one => 'Diese Datei ist keine Schriftart';

  @override
  String get book_font_remove_msg =>
      'Diese Schriftart aus der App entfernen? Die ursprüngliche Datei bleibt.';

  @override
  String get book_is_finished => 'Ausgelesen';

  @override
  String get books_finished => 'Ausgelesene Bücher';

  @override
  String get book_mark_finished => 'Als ausgelesen markieren';

  @override
  String get book_mark_not_finished => 'Als nicht ausgelesen markieren';

  @override
  String get book_marked_finished => 'Als ausgelesen markiert';

  @override
  String get book_marked_not_finished => 'Als nicht ausgelesen markiert';

  @override
  String get book_search_again => 'Erneut suchen';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel sind nicht heruntergeladen',
      one: '1 Kapitel ist nicht heruntergeladen',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapitel wurden nicht geladen',
      one: '1 Kapitel wurde nicht geladen',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Bücher auch';

  @override
  String get books_wifi_only => 'Bücher nur über WLAN';

  @override
  String get books_too_summary =>
      'Die Dateien deiner lokalen Bücher (EPUB und Text)';

  @override
  String books_in_storage(int count, String size) {
    return '$count Dateien · $size; andere Geräte laden eine beim Öffnen';
  }

  @override
  String get books_title => 'Bücher in deinem Speicher';

  @override
  String get books_none => 'Keine Bücher in deinem Speicher';

  @override
  String books_fetch_all(int count) {
    return 'Alle laden ($count)';
  }

  @override
  String get books_fetch => 'Laden';

  @override
  String books_fetching(int done, int total) {
    return 'Lade $done von $total';
  }

  @override
  String get books_remove => 'Aus dem Speicher entfernen';

  @override
  String get books_remove_message =>
      'Es wird aus deinem Speicher entfernt. Dateien auf deinen Geräten bleiben.';

  @override
  String get books_keep_title => 'Auch in deinem Speicher';

  @override
  String books_keep_message(String name) {
    return '„$name“ bleibt in deinem Speicher. Auch dort entfernen?';
  }

  @override
  String get books_keep => 'Dort behalten';

  @override
  String get books_not_in_library => 'Nicht in deiner Bibliothek';

  @override
  String get book_in_storage_badge => 'In deinem Speicher';

  @override
  String get book_in_storage =>
      'Nicht auf diesem Gerät. Beim Öffnen wird es aus deinem Speicher geladen.';

  @override
  String get drive_summary => 'Mit Google anmelden';

  @override
  String get drive_sign_in_again => 'Erneut anmelden';

  @override
  String get drive_signed_out =>
      'Google akzeptiert diese Anmeldung nicht mehr. Melde dich erneut an.';

  @override
  String get drive_busy =>
      'Google bittet um weniger Anfragen. Versuche es später noch einmal.';

  @override
  String get drive_not_signed_in => 'Die Anmeldung wurde nicht abgeschlossen';

  @override
  String get drive_waiting =>
      'Schließe die Anmeldung im Browser ab und komm zurück.';

  @override
  String get drive_done_page => 'Angemeldet. Du kannst diese Seite schließen.';

  @override
  String place_on_device(String place, String device) {
    return '$place auf deinem Gerät $device';
  }

  @override
  String place_on_other(String place) {
    return '$place auf deinem anderen Gerät';
  }

  @override
  String get place_go => 'Dorthin';

  @override
  String place_back(String place) {
    return 'Zurück zu $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count Dateien · $size';
  }

  @override
  String get book_dictionary_ja => 'Wörterbuch für Japanisch';

  @override
  String get dictionary_other_languages => 'Andere';

  @override
  String dictionary_own_about(String size) {
    return 'Eigenes · offline · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Eigenes · Worthäufigkeit · $size';
  }

  @override
  String get dictionary_add => 'Wörterbuch hinzufügen';

  @override
  String get dictionary_add_about => 'Eine Yomitan-Datei (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Wird hinzugefügt… $percent %';
  }

  @override
  String dictionary_added(String name) {
    return '$name hinzugefügt';
  }

  @override
  String dictionary_removed(String name) {
    return '$name entfernt';
  }

  @override
  String get dictionary_not_zip => 'Das ist keine .zip-Datei.';

  @override
  String get dictionary_no_index =>
      'Kein Yomitan-Wörterbuch: index.json fehlt.';

  @override
  String get dictionary_format =>
      'Dieses Yomitan-Format wird nicht unterstützt.';

  @override
  String get dictionary_empty =>
      'Dieses Wörterbuch hat keine Wörter oder Häufigkeiten.';

  @override
  String get dictionary_broken => 'Die Datei ist beschädigt.';

  @override
  String get dictionary_not_added =>
      'Das Wörterbuch konnte nicht hinzugefügt werden.';

  @override
  String get dictionary_anki_deck => 'Anki-Stapel';

  @override
  String get dictionary_ranks => 'Wie häufig ein Wort ist';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Wort nachschlagen';

  @override
  String get dictionary_recent => 'Zuletzt nachgeschlagen';

  @override
  String get dictionary_recent_none => 'Nachgeschlagene Wörter erscheinen hier';

  @override
  String get dictionary_cleared => 'Liste geleert';

  @override
  String get download_limits => 'Grenzen';

  @override
  String get download_room => 'Platz für Downloads';

  @override
  String get download_room_desc =>
      'Vorausladen und automatisches Herunterladen hören hier auf';

  @override
  String get download_hours_only => 'Nur zu bestimmten Zeiten';

  @override
  String get download_hours_only_desc =>
      'Automatisch Eingereihtes wartet darauf; was du selbst startest, läuft sofort';

  @override
  String get download_hours_from => 'Von';

  @override
  String get download_hours_to => 'Bis';

  @override
  String get waiting_for_room => 'Wartet auf Platz';

  @override
  String waiting_until(String time) {
    return 'Wartet bis $time';
  }

  @override
  String get download_room_full => 'Die Downloads sind an ihrer Grenze';

  @override
  String download_room_full_ask(String size) {
    return 'Sie belegen $size oder mehr. Trotzdem herunterladen?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '1 wartet',
    );
    return 'Die Downloads haben $size erreicht. $_temp0 auf Platz.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '1 wartet',
    );
    return 'Automatisch Eingereihtes startet von $from bis $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Grenze anheben';

  @override
  String get download_now => 'Jetzt herunterladen';

  @override
  String get tracker_volumes => 'Bände';

  @override
  String get bangumi_token => 'Zugriffstoken';

  @override
  String get bangumi_token_how =>
      'Erstelle auf der Seite von Bangumi ein Zugriffstoken, kopiere es und füge es hier ein. Es läuft spätestens nach einem Jahr ab.';

  @override
  String get bangumi_token_open => 'Token-Seite von Bangumi öffnen';

  @override
  String get bangumi_token_refused =>
      'Bangumi hat dieses Token nicht angenommen';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dein Bangumi-Token läuft in $days Tagen ab',
      one: 'Dein Bangumi-Token läuft in 1 Tag ab',
      zero: 'Dein Bangumi-Token läuft heute ab',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Neues Token';

  @override
  String tracker_dropped_at(int number) {
    return 'Bei $number abgebrochen';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episode $number gezählt';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Kapitel $number gezählt';
  }

  @override
  String get tracker_nothing_to_count => 'Schon bis zum Ende gezählt';

  @override
  String get danmaku_find => 'Danmaku suchen';

  @override
  String get danmaku_other_sites => 'Andere Seiten';

  @override
  String danmaku_comments_count(String count) {
    return '$count Kommentare';
  }

  @override
  String get danmaku_from_source => 'Von der Quelle';

  @override
  String get danmaku_from_other_sites => 'Danmaku von anderen Seiten';

  @override
  String get danmaku_searching => 'Wird gesucht';

  @override
  String get danmaku_not_there => 'Nicht vorhanden';

  @override
  String get danmaku_choose => 'Wählen';

  @override
  String get danmaku_use_it => 'Verwenden';

  @override
  String danmaku_no_answer(String site) {
    return '$site hat nicht geantwortet';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return '$theirs lang, dieses Video $ours';
  }

  @override
  String get danmaku_unsure_season =>
      'Unsicher: vielleicht eine andere Staffel';

  @override
  String danmaku_unsure_name(String name) {
    return 'Unsicher: als $name gefunden';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show gibt es, aber nicht diese Episode';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Dieses Video ist $length lang';
  }

  @override
  String get danmaku_choose_show => 'Serie wählen';

  @override
  String get danmaku_choose_episode => 'Episode wählen';

  @override
  String get danmaku_choice_stays =>
      'Die Wahl bleibt für diese Serie, die nächsten Episoden folgen von selbst.';

  @override
  String get danmaku_search_again => 'Wieder selbst suchen';

  @override
  String next_in(int seconds) {
    return 'Weiter in $seconds s';
  }
}
