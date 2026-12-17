// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get library => 'Bibliothèque';

  @override
  String get updates => 'Nouveautés';

  @override
  String get history => 'Historique';

  @override
  String get browse => 'Explorer';

  @override
  String get more => 'Plus';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'Ouvrir une entrée au hasard';

  @override
  String get import => 'Importer';

  @override
  String get filter => 'Filtre';

  @override
  String get ignore_filters => 'Ignorer les filtres';

  @override
  String get downloaded => 'Téléchargé';

  @override
  String get unread => 'Non lus';

  @override
  String get unwatched => 'Non regardé';

  @override
  String get started => 'Commencé';

  @override
  String get bookmarked => 'Signets';

  @override
  String get sort => 'Trier';

  @override
  String get alphabetically => 'Alphabétiquement';

  @override
  String get last_read => 'Dernier lu';

  @override
  String get last_watched => 'Dernièrement regardé';

  @override
  String get last_update_check => 'Dernière mise à jour';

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
          'Tu es en train de supprimer les $count $entryTypePlural de ce $mediaType de ta bibliothèque.',
      one:
          'Tu es en train de supprimer le seul $entryType de ce $mediaType de ta bibliothèque.',
    );
    return '$_temp0\nÇa va aussi supprimer tout le $mediaType de ta bibliothèque.\n\nNote : Les fichiers ne seront pas supprimés.';
  }

  @override
  String get chapter => 'chapitre';

  @override
  String get episode => 'épisode';

  @override
  String get unread_count => 'Nombre de non-lus';

  @override
  String get unwatched_count => 'Nombre non vu';

  @override
  String get latest_chapter => 'Dernier chapitre';

  @override
  String get latest_episode => 'Dernier épisode';

  @override
  String get date_added => 'Date ajoutée';

  @override
  String get display => 'Affichage';

  @override
  String get display_mode => 'Mode d\'affichage';

  @override
  String get compact_grid => 'Grille compacte';

  @override
  String get compression_level => 'Niveau de compression';

  @override
  String compression_info(Object level) {
    return 'La compression plus élevée = moins d\'espace mais plus d\'utilisation CPU. Par défaut : $level';
  }

  @override
  String get comfortable_grid => 'Grille espacée';

  @override
  String get cover_only_grid => 'Grille avec seulement la couverture';

  @override
  String get list => 'Liste';

  @override
  String get badges => 'Badges';

  @override
  String get downloaded_chapters => 'Chapitres téléchargés';

  @override
  String get downloaded_episodes => 'Épisodes téléchargés';

  @override
  String get language => 'Langue';

  @override
  String get local_source => 'Source locale';

  @override
  String get tabs => 'Onglets';

  @override
  String get show_category_tabs => 'Afficher les onglets des catégories';

  @override
  String get show_numbers_of_items => 'Afficher le nombre d’entrées';

  @override
  String get other => 'Autre';

  @override
  String get show_continue_reading_buttons =>
      'Afficher le bouton Continuer la lecture';

  @override
  String get show_continue_watching_buttons =>
      'Afficher les boutons de reprise';

  @override
  String get empty_library => 'Votre bibliothèque est vide';

  @override
  String get search => 'Rechercher';

  @override
  String get no_recent_updates => 'Aucune mise à jour disponible';

  @override
  String get remove_everything => 'Tout retirer';

  @override
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'Ceci enlèvera la date de lecture de ce chapitre. Êtes-vous sûr(e) ?';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuler';

  @override
  String get remove => 'Supprimer';

  @override
  String get last_used => 'Dernière utilisée';

  @override
  String get pinned => 'Épinglé';

  @override
  String get sources => 'Sources';

  @override
  String get install => 'Installer';

  @override
  String get update => 'Mettre à jour';

  @override
  String get latest => 'Récents';

  @override
  String get extensions => 'Extensions';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'Migrer';

  @override
  String get mass_migration_title => 'Migration massive';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'Aperçu des éléments';

  @override
  String get mass_migration_destination_source => 'Destination source';

  @override
  String get mass_migration_no_library_items =>
      'No library items are available for mass migration.';

  @override
  String get mass_migration_no_destination_sources =>
      'No installed destination sources are available.';

  @override
  String get mass_migration_installed => 'Installed';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Select destination source';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Finding matches in $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Processing item $current of $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Waiting 2 seconds before the next item...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Waiting 2 seconds before the next migration...';

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Matched so far: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'No match: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Review matches for $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Found matches: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'No matches: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Selected to migrate: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finish review';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Migrate selected items ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Migrating selected items to $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'No items selected for migration.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migrating item $current of $total';
  }

  @override
  String get mass_migration_complete => 'Mass migration complete';

  @override
  String get mass_migration_complete_success_message =>
      'All selected items were processed successfully.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migration finished with a few items that still need manual attention.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processed';

  @override
  String get mass_migration_matched => 'Matched';

  @override
  String get mass_migration_migrated => 'Migrated';

  @override
  String get mass_migration_skipped => 'Skipped';

  @override
  String get mass_migration_failed => 'Failed';

  @override
  String get mass_migration_failed_items => 'Failed Items';

  @override
  String get mass_migration_exit => 'Exit Mass Migration';

  @override
  String get mass_migration_no_destination_match =>
      'No destination match found';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'Query: $query';
  }

  @override
  String get mass_migration_skip => 'Skip';

  @override
  String get mass_migration_loading => 'Loading...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'Choose another result';

  @override
  String get mass_migration_source_chapters => 'Source chapters';

  @override
  String get mass_migration_destination_chapters => 'Destination chapters';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count source chapters',
      one: '1 source chapter',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destination chapters',
      one: '1 destination chapter',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'No chapters found.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'And $count more...';
  }

  @override
  String get mass_migration_unknown_title => 'Unknown title';

  @override
  String get mass_migration_unknown_match => 'Unknown match';

  @override
  String get mass_migration_unknown_source => 'Unknown source';

  @override
  String get mass_migration_unknown_chapter => 'Unknown chapter';

  @override
  String get migrate_confirm => 'Migrer vers une autre source';

  @override
  String get clean_database => 'Nettoyer la base de données';

  @override
  String cleaned_database(num x) {
    return 'Base de données nettoyée ! $x entrées supprimées';
  }

  @override
  String get clean_database_desc =>
      'Cela supprimera tous les éléments qui ne sont pas ajoutés à la bibliothèque !';

  @override
  String get incognito_mode => 'Mode navigation privée';

  @override
  String get incognito_mode_description => 'Suspend l\'historique de lecture';

  @override
  String get downloaded_only => 'Téléchargés uniquement';

  @override
  String get downloaded_only_description =>
      'Afficher uniquement les entrées téléchargées dans votre bibliothèque';

  @override
  String get download_queue => 'File de téléchargement';

  @override
  String get categories => 'Catégories';

  @override
  String get statistics => 'Statistiques';

  @override
  String get settings => 'Paramètres';

  @override
  String get about => 'À propos';

  @override
  String get open_source_licenses => 'Licences open source';

  @override
  String get open_source_licenses_subtitle =>
      'Les packages utilisés par Mangayomi et leurs licences';

  @override
  String get open_source_licenses_empty =>
      'Aucune information de licence n\'est disponible.';

  @override
  String get help => 'Aide';

  @override
  String get no_downloads => 'Aucun téléchargement en cours';

  @override
  String get edit_categories => 'Modifier les catégories';

  @override
  String get add => 'Ajouter';

  @override
  String get add_category => 'Ajouter une catégorie';

  @override
  String get name => 'Nom';

  @override
  String label_value(Object label, Object value) {
    return '$label : $value';
  }

  @override
  String get url => 'URL';

  @override
  String get add_category_error_exist =>
      'Une catégorie avec ce nom existe déjà !';

  @override
  String get delete_category => 'Effacer catégorie';

  @override
  String delete_category_msg(Object name) {
    return 'Souhaitez-vous supprimer la catégorie $name?';
  }

  @override
  String get rename_category => 'Renommer la catégorie';

  @override
  String get general => 'Général';

  @override
  String get app_language => 'Langue de l\'application';

  @override
  String get default_subtitle_language => 'Langue des sous-titres par défaut';

  @override
  String get appearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get dark_mode => 'Mode sombre';

  @override
  String get follow_system_theme => 'Suivre le thème du système';

  @override
  String get on => 'Activé';

  @override
  String get off => 'Désactivé';

  @override
  String get pure_black_dark_mode => 'Mode noir pur';

  @override
  String get tint_surfaces_with_palette =>
      'Teinter les surfaces avec la palette';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colore les fonds, les cartes et les barres avec la palette choisie, comme avant. Désactivé, ils restent neutres et la palette ne colore que l\'accent.';

  @override
  String get timestamp => 'Horodatage';

  @override
  String get relative_timestamp => 'Horodatages relatifs';

  @override
  String get relative_timestamp_short => 'Court (Aujourd\'hui, Hier)';

  @override
  String get relative_timestamp_long => 'Long (Court+, il y a n jours)';

  @override
  String get date_format => 'Format de date';

  @override
  String get reader => 'Lecteur';

  @override
  String get refresh => 'Actualiser';

  @override
  String get reader_subtitle => 'Mode de lecture, affichage, navigation';

  @override
  String get default_reading_mode => 'Mode de lecture par défaut';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'De gauche à droite';

  @override
  String get reading_mode_right_to_left => 'De droite à gauche';

  @override
  String get reading_mode_vertical_continuous => 'Vertical continu';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Vitesse d\'animation du double-clic';

  @override
  String get normal => 'Normale';

  @override
  String get fast => 'Rapide';

  @override
  String get no_animation => 'Sans animation';

  @override
  String get animate_page_transitions => 'Activer les transitions';

  @override
  String get crop_borders => 'Rogner les bordures';

  @override
  String get downloads => 'Téléchargements';

  @override
  String get download_location => 'Répertoire de téléchargement';

  @override
  String get custom_location => 'Répertoire personnalisé';

  @override
  String get only_on_wifi => 'Uniquement en Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Enregistrer comme archive CBZ';

  @override
  String get delete_download_after_reading => 'Supprimer après la lecture';

  @override
  String get delete_after_reading_slot => 'Chapitre à supprimer';

  @override
  String get delete_after_reading_last => 'Le chapitre qui vient d\'être lu';

  @override
  String delete_after_reading_nth(int n) {
    return '$n chapitres en arrière';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Garder quelques chapitres lus permet d\'y revenir hors ligne.';

  @override
  String get delete_bookmarked_after_reading =>
      'Supprimer aussi les chapitres marqués';

  @override
  String get auto_download => 'Téléchargement automatique';

  @override
  String get download_new_chapters => 'Télécharger les nouveaux chapitres';

  @override
  String get download_new_chapters_subtitle =>
      'Après une mise à jour de la bibliothèque, ajoute à la file les nouveaux chapitres non lus des séries déjà présentes.';

  @override
  String get download_new_chapters_included => 'Seulement ces catégories';

  @override
  String get download_new_chapters_excluded => 'Sauf ces catégories';

  @override
  String get download_new_chapters_all_categories => 'Toutes les catégories';

  @override
  String get download_ahead => 'Télécharger en avance pendant la lecture';

  @override
  String get download_ahead_subtitle =>
      'Pendant la lecture d\'un chapitre téléchargé d\'une série de la bibliothèque, télécharge les suivants non lus.';

  @override
  String download_ahead_count(int n) {
    return '$n chapitres suivants';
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
  String get concurrent_downloads => 'Téléchargements simultanés';

  @override
  String get only_include_pinned_sources =>
      'N\'inclure que les sources épinglées';

  @override
  String get nsfw_sources => 'Contenu +18';

  @override
  String get nsfw_sources_show =>
      'Afficher dans les listes de sources et d\'extensions';

  @override
  String get nsfw_sources_info =>
      'Ceci n\'empêche pas les extensions non officielles ou potentiellement mal signalées de diffuser du contenu +18 dans l\'application.';

  @override
  String get version => 'Version';

  @override
  String get check_for_update => 'Rechercher des mises à jour';

  @override
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'Activer la journalisation';

  @override
  String get share_app_logs => 'Partager les journaux de l\'application';

  @override
  String get no_app_logs => 'Aucun fichier log.txt disponible !';

  @override
  String get failed => 'Échoué !';

  @override
  String n_days_ago(Object days) {
    return 'Il y a $days jours';
  }

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get a_week_ago => 'Il y a une semaine';

  @override
  String get next_week => 'La semaine prochaine';

  @override
  String get add_to_library => 'Ajouter à la bibliothèque';

  @override
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

  @override
  String get completed => 'Terminé';

  @override
  String get ongoing => 'En cours';

  @override
  String get on_hiatus => 'En pause';

  @override
  String get canceled => 'Annulé';

  @override
  String get publishing_finished => 'Publication terminée';

  @override
  String get unknown => 'Inconnue';

  @override
  String get error => 'Erreur';

  @override
  String error_with_message(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get no_pages_available => 'Erreur : aucune page disponible';

  @override
  String get set_categories => 'Ajouter une catégorie';

  @override
  String get edit => 'Modifier';

  @override
  String get in_library => 'Dans la bibliothèque';

  @override
  String get filter_scanlator_groups => 'Filtrer les groupes des traducteurs';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get by_chapter_number => 'Par numéro de chapitre';

  @override
  String get by_episode_number => 'Par numéro d\'épisode';

  @override
  String get by_upload_date => 'Par date de téléversement';

  @override
  String get source_title => 'Titre de la source';

  @override
  String get create_extension => 'Créer une extension';

  @override
  String get developer_mode => 'Mode développeur';

  @override
  String get developer_mode_subtitle =>
      'Afficher les options pour créer une extension et modifier le code';

  @override
  String get choose_extension_language => 'Choisir la langue de l\'extension';

  @override
  String get lang => 'Langue';

  @override
  String get base_url => 'URL de base';

  @override
  String get api_url_optional => 'URL de l\'API (optionnel)';

  @override
  String get icon_url => 'URL de l\'icône';

  @override
  String get source_icon_url => 'URL de l\'icône de la source';

  @override
  String get notes => 'Remarques';

  @override
  String get extension_name_example => 'ex : monAnime';

  @override
  String get language_code_example => 'ex : fr';

  @override
  String get base_url_example => 'ex : https://exemple.com';

  @override
  String get api_url_example => 'ex : https://api.exemple.com';

  @override
  String get extension_notes_example =>
      'ex : cette extension nécessite une connexion';

  @override
  String get type => 'Type';

  @override
  String get target => 'Cible';

  @override
  String get source_type_single => 'unique';

  @override
  String get source_type_multi => 'multiple';

  @override
  String get source_type_torrent => 'torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilé LNReader';

  @override
  String get source_created_successfully => 'Source créée avec succès';

  @override
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'La source existe déjà';

  @override
  String get error_when_creating_source =>
      'Erreur lors de la création de la source';

  @override
  String get error_when_updating_source => 'Error when updating source';

  @override
  String get cookies_deleted => 'Cookies supprimés !';

  @override
  String get delete_all_cookies => 'Supprimer tous les cookies';

  @override
  String get chapter_number => 'Numéro de chapitre';

  @override
  String get episode_number => 'Numéro d\'épisode';

  @override
  String get share => 'Partager';

  @override
  String n_chapters(num n) {
    return '$n chapitres';
  }

  @override
  String missing_chapters(num count) {
    return '$count chapitres manquants';
  }

  @override
  String get no_description => 'Aucune description';

  @override
  String get resume => 'Reprendre';

  @override
  String get read => 'Commencer';

  @override
  String get watch => 'Regarder';

  @override
  String get popular => 'Populaire';

  @override
  String get open_in_browser => 'Ouvrir dans le navigateur';

  @override
  String get clear_cookie => 'Effacer les cookies';

  @override
  String get show_page_number => 'Afficher le numéro des pages';

  @override
  String get from_library => 'De la bibliothèque';

  @override
  String get downloaded_chapter => 'Chapitres téléchargés';

  @override
  String page(Object page) {
    return 'Page $page';
  }

  @override
  String get global_search => 'Recherche globale';

  @override
  String get color_blend_level => 'Niveau de mélange des couleurs';

  @override
  String current(Object char) {
    return 'En cours $char';
  }

  @override
  String finished(Object char) {
    return 'Terminé $char';
  }

  @override
  String next(Object char) {
    return 'Suivant $char';
  }

  @override
  String previous(Object char) {
    return 'Précédent $char';
  }

  @override
  String get no_result => 'Aucun résultat';

  @override
  String get send => 'Envoyer';

  @override
  String get delete => 'Supprimer';

  @override
  String get start_downloading => 'Commencer à télécharger';

  @override
  String get retry => 'Réessayer';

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
  String get add_chapters => 'Ajouter des chapitres';

  @override
  String get delete_chapters => 'Supprimer le chapitre ?';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'défaut';

  @override
  String get total_chapters => 'Nombre de chapitres';

  @override
  String get total_episodes => 'Total des épisodes';

  @override
  String get import_local_file => 'Importer des fichiers';

  @override
  String get import_files => 'Fichiers';

  @override
  String get split_epub_chapters => 'Diviser en chapitres';

  @override
  String get split_epub_chapters_description =>
      'Importer chaque chapitre EPUB comme une entrée séparée';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'Rien de lu recemment';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

  @override
  String get status => 'Statut';

  @override
  String get not_started => 'Pas commencé';

  @override
  String get score => 'Note';

  @override
  String get start_date => 'Date de début';

  @override
  String get finish_date => 'Date de fin';

  @override
  String get reading => 'En cours';

  @override
  String get on_hold => 'En pause';

  @override
  String get dropped => 'Abandonné';

  @override
  String get plan_to_read => 'À lire';

  @override
  String get re_reading => 'Relecture';

  @override
  String get chapters => 'Chapitres';

  @override
  String get add_tracker => 'Ajouter le suivi';

  @override
  String get one_tracker => 'Suivi par 1 service';

  @override
  String n_tracker(Object n) {
    return 'Suivi par $n services';
  }

  @override
  String get tracking => 'Suivi';

  @override
  String get syncing => 'Synchronisation';

  @override
  String get sync_logged => 'Connexion réussie';

  @override
  String get syncing_subtitle =>
      'Synchronisez votre progression sur plusieurs appareils via un serveur auto-hébergé.';

  @override
  String get last_sync => 'Dernière synchronisation à : ';

  @override
  String get sync_login_browser => 'Se connecter avec le navigateur';

  @override
  String get sync_server => 'Adresse du serveur de synchronisation';

  @override
  String get sync_starting => 'Synchronisation de départ...';

  @override
  String get sync_finished => 'Synchronisation terminée';

  @override
  String get sync_failed => 'Échec de la synchronisation';

  @override
  String get sync_restore_in_progress =>
      'Synchronisation ignorée — restauration en cours';

  @override
  String sync_progress_percent(Object percent) {
    return 'Synchronisation… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Synchronisation…';

  @override
  String get sync_button_sync => 'Synchroniser la progression';

  @override
  String get sync_button_upload => 'Téléverser uniquement';

  @override
  String get sync_button_upload_info =>
      'Cette opération remplacera complètement les données distantes par les données locales !';

  @override
  String get sync_button_download => 'Télécharger uniquement';

  @override
  String get sync_button_download_info =>
      'Cette opération remplacera complètement les données locales par les données distantes !';

  @override
  String get sync_status_not_configured => 'Non connecté';

  @override
  String get sync_status_checking => 'Vérification de la connexion...';

  @override
  String get sync_status_connected => 'Connecté';

  @override
  String get sync_status_unauthorized =>
      'Session expirée, veuillez vous reconnecter';

  @override
  String get sync_status_unreachable => 'Serveur inaccessible';

  @override
  String get sync_section_general => 'Général';

  @override
  String get sync_on => 'Activer la synchronisation';

  @override
  String get sync_auto => 'Synchronisation automatique';

  @override
  String get sync_auto_warning =>
      'La synchronisation automatique est actuellement une fonctionnalité expérimentale !';

  @override
  String get sync_auto_off => 'Désactivé';

  @override
  String get sync_auto_5_minutes => 'Toutes les 5 minutes';

  @override
  String get sync_auto_10_minutes => 'Toutes les 10 minutes';

  @override
  String get sync_auto_30_minutes => 'Toutes les 30 minutes';

  @override
  String get sync_auto_1_hour => 'Toutes les 1 heure';

  @override
  String get sync_auto_3_hours => 'Toutes les 3 heures';

  @override
  String get sync_auto_6_hours => 'Toutes les 6 heures';

  @override
  String get sync_auto_12_hours => 'Toutes les 12 heures';

  @override
  String get dialog_confirm => 'Confirmer';

  @override
  String get description => 'Description';

  @override
  String get reorder_navigation => 'Personnaliser la navigation';

  @override
  String get reorder_navigation_description =>
      'Réorganisez et ajustez chaque navigation selon vos besoins.';

  @override
  String get floating_navigation_bar => 'Barre de navigation flottante';

  @override
  String get floating_navigation_bar_description =>
      'Une capsule flottante à la place de la barre de navigation fixée en bas.';

  @override
  String get show_updates_badge =>
      'Afficher un badge sur l\'icône Mises à jour';

  @override
  String get show_updates_badge_description =>
      'Compte les chapitres trouvés depuis votre dernière ouverture de Mises à jour.';

  @override
  String get full_screen_player => 'Utiliser le mode plein écran';

  @override
  String get full_screen_player_info =>
      'Utiliser automatiquement le mode plein écran lors de la lecture d\'une vidéo.';

  @override
  String episode_progress(Object n) {
    return 'Progression: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n épisodes';
  }

  @override
  String missing_episodes(num count) {
    return '$count épisodes manquants';
  }

  @override
  String get manga_sources => 'Sources des mangas';

  @override
  String get anime_sources => 'Sources d\'animés';

  @override
  String get novel_sources => 'Sources de romans';

  @override
  String get anime_extensions => 'Extensions d\'animés';

  @override
  String get manga_extensions => 'Extensions des mangas';

  @override
  String get novel_extensions => 'Extensions de romans';

  @override
  String get extension_settings => 'Paramètres de l\'extension';

  @override
  String get anime => 'Animé';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Roman';

  @override
  String get library_no_category_exist =>
      'Vous n\'avez pas encore de catégories';

  @override
  String get watching => 'En lecture';

  @override
  String get plan_to_watch => 'À regarder';

  @override
  String get re_watching => 'Revisionnage';

  @override
  String get episodes => 'Épisodes';

  @override
  String get download => 'Télécharger';

  @override
  String get new_update_available => 'Une nouvelle version est disponible';

  @override
  String get searching_for_updates => 'Vérification des mise à jours';

  @override
  String get no_new_updates_available => 'Aucune mise à jours disponible';

  @override
  String get uninstall => 'Désinstaller';

  @override
  String uninstall_extension(Object ext) {
    return 'Désinstaller l\'extension $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Appuyez deux fois pour rechercher tous les $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Afficher l\'astuce de recherche par double appui';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Afficher une info-bulle sur les onglets Manga/Anime/Roman expliquant qu\'un double appui ouvre la recherche globale.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" est déjà dans votre bibliothèque via $source.';
  }

  @override
  String get add_anyway => 'Ajouter quand même';

  @override
  String get extension_detail => 'Informations de l\'extension';

  @override
  String get scale_type => 'Type de mise à l\'échelle';

  @override
  String get scale_type_fit_screen => 'Adapter à l\'écran';

  @override
  String get scale_type_stretch => 'Étirer';

  @override
  String get scale_type_fit_width => 'Adapter à la largeur';

  @override
  String get scale_type_fit_height => 'Adapter à la hauteur';

  @override
  String get scale_type_original_size => 'Taille originale';

  @override
  String get scale_type_smart_fit => 'Adaptation intelligente';

  @override
  String get page_preload_amount => 'Nombre de pages à précharger';

  @override
  String get page_preload_amount_subtitle =>
      'Le nombre de pages à précharger pendant la lecture. De plus grandes valeurs rendront la lecture plus fluide au coût d\'un plus grand cache et d\'une plus grande utilisation de données.';

  @override
  String get image_loading_error => 'L\'image n\'a pas pu être chargée';

  @override
  String get add_episodes => 'Ajouter Épisodes';

  @override
  String get video_quality => 'Qualité';

  @override
  String get video_subtitle => 'Sous-titre';

  @override
  String get check_for_extension_updates =>
      'Vérifier les mise à jour d\'extensions';

  @override
  String get auto_extensions_updates => 'Mises à jour auto des extensions';

  @override
  String get auto_extensions_updates_subtitle =>
      'Mettra automatiquement à jour l\'extension lorsqu\'une nouvelle version est disponible.';

  @override
  String get check_for_app_updates =>
      'Vérifier les mises à jour de l\'application au démarrage';

  @override
  String get reading_mode => 'Mode de lecture';

  @override
  String get custom_filter => 'Filtre personnalisé';

  @override
  String get background_color => 'Couleur de fond';

  @override
  String get white => 'Blanc';

  @override
  String get black => 'Noir';

  @override
  String get grey => 'Gris';

  @override
  String get automaic => 'Automatique';

  @override
  String get load_more => 'Charger plus';

  @override
  String get cancel_all_for_this_series => 'Tout annuler pour cette serie';

  @override
  String get move_to_top => 'Déplacer en haut';

  @override
  String get move_series_to_top => 'Déplacer la série en haut';

  @override
  String get move_to_bottom => 'Déplacer en bas';

  @override
  String get move_series_to_bottom => 'Déplacer la série en bas';

  @override
  String get login => 'Connexion';

  @override
  String login_into(Object tracker) {
    return 'Connexion à $tracker';
  }

  @override
  String get email_adress => 'Adresse couriel';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

  @override
  String get password => 'Mot de passe';

  @override
  String log_out_from(Object tracker) {
    return 'Se déconnecter de $tracker ?';
  }

  @override
  String get log_out => 'Se déconnecter';

  @override
  String get update_pending => 'Mises à jour en attente';

  @override
  String get update_all => 'Tout mettre à jour';

  @override
  String get backup_and_restore => 'Sauvegarder et restaurer';

  @override
  String get create_backup => 'Créer une sauvegarde';

  @override
  String get restore_backup => 'Restaurer une sauvegarde';

  @override
  String get encrypt_backups => 'Chiffrer les sauvegardes';

  @override
  String get encrypt_backups_info =>
      'Protéger les sauvegardes par mot de passe avec le chiffrement AES';

  @override
  String get no_secure_storage => 'Aucun stockage sécurisé trouvé';

  @override
  String get no_keyring_warning =>
      'Ce système ne dispose pas d\'un service de trousseau de clés (ex. gnome-keyring ou kwallet sur Linux), le mot de passe ne peut donc pas être stocké de façon sécurisée.\n\nLe stocker en clair dans la base de données locale de l\'application ? Toute personne ayant accès aux données de l\'application pourra le lire.';

  @override
  String get enter_backup_password => 'Entrer le mot de passe de la sauvegarde';

  @override
  String get incorrect_password_try_again =>
      'Mot de passe incorrect, réessayez.';

  @override
  String get set_backup_password => 'Définir le mot de passe de sauvegarde';

  @override
  String get confirm_password => 'Confirmer le mot de passe';

  @override
  String get passwords_do_not_match => 'Les mots de passe ne correspondent pas';

  @override
  String get password_required_to_restore =>
      'Un mot de passe est requis pour restaurer cette sauvegarde.';

  @override
  String get backup_frequency => 'Fréquence de sauvegarde';

  @override
  String get backup_location => 'Dossier de sauvegarde';

  @override
  String get backup_and_restore_warning_info =>
      'Vous devez également conserver des copies des sauvegardes à d\'autres endroits';

  @override
  String get library_entries => 'Entrées de la bibliothèque';

  @override
  String get chapters_and_episode => 'Chapitres et épisodes';

  @override
  String get every_6_hours => 'Toutes les 6 heures';

  @override
  String get every_12_hours => 'Toutes les 12 heures';

  @override
  String get daily => 'Tous les jours';

  @override
  String get every_2_days => 'Tous les 2 jours';

  @override
  String get weekly => 'Chaque semaine';

  @override
  String get restore_backup_warning_title =>
      'La restauration d\'une sauvegarde écrasera toutes les données existantes.\n\nContinuer la restauration ?';

  @override
  String get restore_sync_question_title => 'Synchroniser cette restauration ?';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Oui, synchroniser';

  @override
  String get restore_sync_disabled_question_title =>
      'La synchronisation est actuellement désactivée';

  @override
  String get restore_sync_disabled_question_message =>
      'La synchronisation est coupée. La réactiver et envoyer ces données restaurées sur votre serveur ?';

  @override
  String get restore_sync_question_reenable => 'Oui, réactiver et synchroniser';

  @override
  String get restore_sync_question_keep_disabled => 'Laisser désactivée';

  @override
  String get restore_sync_uploading =>
      'Synchronisation des données restaurées vers le serveur…';

  @override
  String get restore_sync_upload_success =>
      'Données restaurées synchronisées avec le serveur';

  @override
  String get services => 'Services';

  @override
  String get tracking_warning_info =>
      'Synchronisation à sens unique pour mettre à jour la progression du chapitre dans les services de suivi. Configurez le suivi des entrées individuelles à partir de leur bouton de suivi.';

  @override
  String get use_page_tap_zones => 'Utiliser les zones tactiles';

  @override
  String get manage_trackers => 'Gérer les suivis';

  @override
  String get restore => 'Restaurer';

  @override
  String get backups => 'Sauvegardes';

  @override
  String get by_scanlator => 'Par traducteur';

  @override
  String get by_name => 'Par nom';

  @override
  String get installed => 'Installé';

  @override
  String get auto_scroll => 'Défilement automatique';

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
      'Langues préférées, correction de la hauteur tonale, canaux audio';

  @override
  String get player => 'Lecteur vidéo';

  @override
  String get markEpisodeAsSeenSetting =>
      'À quel moment marquer l\'épisode comme vu';

  @override
  String get mark_duplicate_chapters_read =>
      'Marquer les numéros de chapitres en double comme lus';

  @override
  String get skip_read_chapters => 'Passer les chapitres lus';

  @override
  String get skip_read_chapters_subtitle =>
      'Les chapitres suivant et précédent passent ceux déjà lus.';

  @override
  String get skip_filtered_chapters => 'Passer les chapitres filtrés';

  @override
  String get skip_duplicate_chapters => 'Passer les chapitres en double';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Lire une seule copie de chaque numéro de chapitre, du même scanlateur quand il y en a une.';

  @override
  String get default_skip_intro_length =>
      'Longueur par défaut du passage de l\'intro';

  @override
  String get default_playback_speed_length =>
      'Longueur par défaut de la vitesse de lecture';

  @override
  String get updateProgressAfterReading =>
      'Synchroniser la progression après lecture';

  @override
  String get no_sources_installed => 'Aucune source installée !';

  @override
  String get show_extensions => 'Afficher les extensions';

  @override
  String get default_skip_forward_skip_length => 'Longueur de saut par défaut';

  @override
  String get enable_auto_skip => 'Activer le saut automatique';

  @override
  String get aniskip_button_timeout => 'Délai du bouton';

  @override
  String get skip_opening => 'Passer l\'opening';

  @override
  String get skip_ending => 'Passer l\'ending';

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
  String get fullscreen => 'Plein écran';

  @override
  String get fullscreen_wayland_info =>
      'Sous Wayland, non appliqué à l\'ouverture : passer la fenêtre en plein écran peut figer l\'application (bug de Flutter).';

  @override
  String get update_library => 'Mettre à jour la bibliothèque';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'Mise à jour de la bibliothèque ($cur / $max) - Échec: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

  @override
  String get next_chapter => 'Chapitre suivant';

  @override
  String get next_5_chapters => '5 chapitres suivants';

  @override
  String get next_10_chapters => '10 chapitres suivants';

  @override
  String get next_25_chapters => '25 chapitres suivants';

  @override
  String get all_chapters => 'Tous les chapitres';

  @override
  String get next_episode => 'Épisode suivant';

  @override
  String get next_5_episodes => '5 épisodes suivants';

  @override
  String get next_10_episodes => '10 épisodes suivants';

  @override
  String get next_25_episodes => '25 épisodes suivants';

  @override
  String get all_episodes => 'Tous les épisodes';

  @override
  String get cover_saved => 'Couverture enregistrée';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'Définir comme couverture';

  @override
  String get use_this_as_cover_art =>
      'Utiliser ceci comme illustration de couverture ?';

  @override
  String get save => 'Enregistrer';

  @override
  String get picture_saved => 'Image enregistrée';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'Couverture mise à jour';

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
  String get include_subtitles => 'Inclure les sous-titres';

  @override
  String get blend_mode_default => 'Par défaut';

  @override
  String get blend_mode_multiply => 'Multiplier';

  @override
  String get blend_mode_screen => 'Écran';

  @override
  String get blend_mode_overlay => 'Incrustation';

  @override
  String get blend_mode_colorDodge => 'Densité Couleur';

  @override
  String get blend_mode_lighten => 'Éclaircir';

  @override
  String get blend_mode_colorBurn => 'Incandescence';

  @override
  String get blend_mode_darken => 'Assombrir';

  @override
  String get blend_mode_difference => 'Différence';

  @override
  String get blend_mode_saturation => 'Saturation';

  @override
  String get blend_mode_softLight => 'Lumière Douce';

  @override
  String get blend_mode_plus => 'Ajout';

  @override
  String get blend_mode_exclusion => 'Exclusion';

  @override
  String get custom_color_filter => 'Filtre de couleur personnalisé';

  @override
  String get color_filter_blend_mode => 'Mode de fusion du filtre de couleur';

  @override
  String get enable_all => 'Activer tout';

  @override
  String get disable_all => 'Désactiver tout';

  @override
  String get font => 'Police';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'Couleur';

  @override
  String get font_size => 'Taille de police';

  @override
  String get text => 'Texte';

  @override
  String get border => 'Bordure';

  @override
  String get background => 'Arrière-plan';

  @override
  String get no_subtite_warning_message =>
      'N\'a aucun effet car il n\'y a pas de pistes de sous-titres dans cette vidéo';

  @override
  String get grid_size => 'Taille de la grille';

  @override
  String n_per_row(Object n) {
    return '$n par ligne';
  }

  @override
  String get horizontal_continious => 'Horizontal continu';

  @override
  String get edit_code => 'Modifier le code';

  @override
  String get subtitles_on_by_default => 'Activer les sous-titres';

  @override
  String get subtitles_on_by_default_info =>
      'Désactivé, les épisodes démarrent sans sous-titres tant que vous n\'en choisissez pas.';

  @override
  String get use_libass => 'Activer libass';

  @override
  String get use_libass_info =>
      'Utilisez le rendu des sous-titres basé sur libass pour le backend natif.';

  @override
  String get override_ass_subtitles => 'Utiliser mon style de sous-titres';

  @override
  String get override_ass_subtitles_info =>
      'Applique votre taille et vos couleurs à tous les sous-titres, ASS compris. Désactivé, les sous-titres gardent leur style par défaut';

  @override
  String get torrent_stream => 'Flux Torrent';

  @override
  String get add_torrent => 'Ajouter un torrent';

  @override
  String get enter_torrent_hint_text =>
      'Entrez l\'URL du fichier magnet ou torrent';

  @override
  String get torrent_url => 'URL du torrent';

  @override
  String get or => 'OU';

  @override
  String get advanced => 'Avancé';

  @override
  String get advanced_info => 'Configuration mpv';

  @override
  String n_hour_ago(Object hour) {
    return 'Il y a $hour heure';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'Il y a $hours heures';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'Il y a $minute minute';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'Il y a $minutes minutes';
  }

  @override
  String n_day_ago(Object day) {
    return 'Il y a $day jour';
  }

  @override
  String get now => 'maintenant';

  @override
  String library_last_updated(Object lastUpdated) {
    return 'Dernière mise à jour de la bibliothèque : $lastUpdated';
  }

  @override
  String get data_and_storage => 'Données et stockage';

  @override
  String get download_location_info =>
      'Utilisé pour les téléchargements de chapitres';

  @override
  String get storage => 'Stockage';

  @override
  String get clear_chapter_and_episode_cache =>
      'Effacer le cache des chapitres et épisodes';

  @override
  String get cache_cleared => 'Cache effacé';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Effacer le cache des chapitres/épisodes au lancement de l\'application';

  @override
  String get app_settings => 'Paramètres de l\'application';

  @override
  String get sources_settings => 'Paramètres des sources';

  @override
  String get include_sensitive_settings =>
      'Inclure les paramètres sensibles (par ex., jetons de connexion des traceurs)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'Créer';

  @override
  String get downloads_are_limited_to_wifi =>
      'Les téléchargements sont limités au Wi-Fi uniquement';

  @override
  String get recommendations => 'Recommandations';

  @override
  String get manga_extensions_repo => 'Dépôt d\'extensions de mangas';

  @override
  String get anime_extensions_repo => 'Dépôt d\'extensions d\'anime';

  @override
  String get novel_extensions_repo => 'Dépôt d\'extensions de romans';

  @override
  String get android_proxy_server =>
      'Serveur proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obtenir le serveur de synchronisation ici';

  @override
  String get undefined => 'Indéfini';

  @override
  String get empty_extensions_repo => 'Vous n\'avez aucune URL de dépôt ici';

  @override
  String get add_extensions_repo => 'Ajouter une URL de dépôt';

  @override
  String get remove_extensions_repo => 'Supprimer l\'URL du dépôt';

  @override
  String get manage_manga_repo_urls => 'Gérer les URL du dépôt de mangas';

  @override
  String get manage_anime_repo_urls => 'Gérer les URL du dépôt d\'anime';

  @override
  String get manage_novel_repo_urls => 'Gérer les URL du dépôt de romans';

  @override
  String get url_cannot_be_empty => 'L\'URL ne peut pas être vide';

  @override
  String get repo_url => 'URL du dépôt';

  @override
  String get invalid_url_format => 'Format d\'URL invalide';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'Effacer toutes les sources';

  @override
  String get clear_all_sources_msg =>
      'Cela effacera complètement toutes les sources de l\'application.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

  @override
  String get sources_cleared => 'Sources effacées !';

  @override
  String get repo_added => 'Dépôt de sources ajouté !';

  @override
  String get repo_already_exists => 'Le dépôt existe déjà !';

  @override
  String get add_repo => 'Ajouter un dépôt ?';

  @override
  String get add_repo_sources_to_add =>
      'Listes d\'extensions qui seront ajoutées :';

  @override
  String get add_repo_warning =>
      'Les extensions de ces dépôts s\'exécutent dans l\'application. N\'ajoutez que des dépôts de confiance.';

  @override
  String get genre_search_library => 'Rechercher un genre dans la bibliothèque';

  @override
  String get genre_search_source => 'Explorer dans la source';

  @override
  String get source_not_added => 'La source n\'est pas installée !';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Charger vos propres sous-titres...';

  @override
  String get search_subtitles => 'Rechercher des sous-titres en ligne...';

  @override
  String extension_notes(Object notes) {
    return 'Notes : $notes';
  }

  @override
  String get unsupported_repo =>
      'Ce dépôt n\'est pas un index d\'extensions pris en charge.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'Fin du chapitre';

  @override
  String get chapter_completed => 'Chapitre terminé';

  @override
  String get continue_to_next_chapter =>
      'Continuez à faire défiler pour lire le chapitre suivant';

  @override
  String get no_next_chapter => 'Pas de prochain chapitre';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'Vous avez terminé la lecture';

  @override
  String get return_to_the_list_of_chapters =>
      'Retournez à la liste des chapitres';

  @override
  String get hwdec => 'Décodeur matériel';

  @override
  String get enable_hardware_accel => 'Accélération matérielle';

  @override
  String get enable_hardware_accel_info =>
      'Activez/désactivez si vous rencontrez des bugs ou des plantages';

  @override
  String get track_library_navigate => 'Accéder à l\'entrée locale existante';

  @override
  String get track_library_add => 'Ajouter à la bibliothèque locale';

  @override
  String get track_library_add_confirm =>
      'Ajouter l\'élément suivi à la bibliothèque locale';

  @override
  String get track_library_not_logged =>
      'Connectez-vous au tracker correspondant pour utiliser cette fonctionnalité !';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

  @override
  String get track_library_switch => 'Changer pour un autre tracker';

  @override
  String get go_back => 'Retour';

  @override
  String get enable_discord_rpc => 'Activer Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Masquer Discord RPC en mode Incognito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Afficher le chapitre actuel dans Discord (nécessite un redémarrage)';

  @override
  String get rpc_show_title => 'Afficher le titre actuel dans Discord';

  @override
  String get rpc_show_cover_image =>
      'Afficher l\'image de couverture actuelle dans Discord';

  @override
  String get enable_mpv => 'Activer les shaders / scripts mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'Supporte les scripts .js sous mpv/scripts/';

  @override
  String get mpv_redownload =>
      'Retélécharger les fichiers de configuration mpv';

  @override
  String get mpv_redownload_info =>
      'Remplace les anciens fichiers de configuration par les nouveaux !';

  @override
  String get mpv_download =>
      'Les fichiers de configuration MPV sont requis !\nTélécharger maintenant ?';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'Boutons personnalisés';

  @override
  String get custom_buttons_info =>
      'Exécuter du code lua avec des boutons personnalisés';

  @override
  String get custom_buttons_edit => 'Modifier les boutons personnalisés';

  @override
  String get custom_buttons_add => 'Ajouter un bouton personnalisé';

  @override
  String get custom_buttons_added => 'Bouton personnalisé ajouté !';

  @override
  String get custom_buttons_delete => 'Supprimer le bouton personnalisé';

  @override
  String get custom_buttons_text => 'Texte du bouton';

  @override
  String get custom_buttons_text_req => 'Texte du bouton requis';

  @override
  String get custom_buttons_js_code => 'Code lua';

  @override
  String get custom_buttons_js_code_req => 'Code lua requis';

  @override
  String get custom_buttons_js_code_long => 'Code lua (sur appui long)';

  @override
  String get custom_buttons_startup => 'Code lua (au démarrage)';

  @override
  String get custom_buttons_add_warning =>
      'Ce bouton exécute le code Lua ci-dessous dans le lecteur vidéo, qui peut accéder à vos fichiers et lancer des programmes. Ne l\'ajoutez que si vous faites confiance à la source de ce lien.';

  @override
  String get decoder => 'Décodeur';

  @override
  String get decoder_info => 'Décodage matériel, format de pixel, debanding';

  @override
  String get enable_gpu_next => 'Activer gpu-next (Android uniquement)';

  @override
  String get enable_gpu_next_info => 'Un nouveau moteur de rendu vidéo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'Utiliser le format de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Peut corriger les écrans noirs sur certains codecs vidéo, peut également améliorer les performances au détriment de la qualité';

  @override
  String get audio_preferred_languages => 'Langues préférées';

  @override
  String get audio_preferred_languages_info =>
      'Langue(s) audio à sélectionner par défaut sur une vidéo avec plusieurs flux audio, codes de langue à 2/3 lettres (par exemple : fr, en, de). Plusieurs valeurs peuvent être délimitées par une virgule.';

  @override
  String get enable_audio_pitch_correction =>
      'Activer la correction de hauteur tonale audio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Empêche l\'audio de devenir aigu à des vitesses plus rapides et grave à des vitesses plus lentes';

  @override
  String get audio_channels => 'Canaux audio';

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
  String get volume_boost_cap => 'Limite d\'amplification du volume';

  @override
  String get internal_player => 'Lecteur interne';

  @override
  String get internal_player_info => 'Progression, contrôles, orientation';

  @override
  String get subtitle_delay_text => 'Délai des sous-titres';

  @override
  String get subtitle_delay => 'Délai (ms)';

  @override
  String get audio_delay => 'Décalage audio (ms)';

  @override
  String get audio_delay_subtitle =>
      'Joue le son plus tard (positif) ou plus tôt (négatif) que l\'image. Conservé d\'un épisode à l\'autre.';

  @override
  String get subtitle_speed => 'Vitesse';

  @override
  String get tracks => 'Pistes';

  @override
  String get playback_speed => 'Vitesse de lecture';

  @override
  String get shaders => 'Shaders';

  @override
  String get stats_toggle => 'Toggle statistics';

  @override
  String stats_page(int page) {
    return 'Statistics page $page';
  }

  @override
  String get clear_shaders => 'Clear shaders';

  @override
  String get video_fit => 'Ajustement';

  @override
  String get calendar => 'Calendrier';

  @override
  String get calendar_no_data => 'Aucune donnée pour l\'instant.';

  @override
  String get calendar_info =>
      'Le calendrier ne peut prédire le prochain téléversement de chapitre que sur la base des téléversements précédents. Certaines données peuvent ne pas être précises à 100% !';

  @override
  String in_n_day(Object days) {
    return 'dans $days jour';
  }

  @override
  String in_n_days(Object days) {
    return 'dans $days jours';
  }

  @override
  String get clear_library => 'Vider la bibliothèque';

  @override
  String get clear_library_desc =>
      'Choisissez d\'effacer toutes les entrées manga, anime et/ou roman';

  @override
  String get watch_order => 'Ordre de visionnage';

  @override
  String get watch_order_role_current => 'Actuel';

  @override
  String get watch_order_role_previous => 'Précédent';

  @override
  String get watch_order_role_next => 'Suivant';

  @override
  String get watch_order_source_release_order => 'Ordre de sortie';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name par $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Collection Trakt officielle : $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Collection Trakt : $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Saisons de $title';
  }

  @override
  String get watch_order_select_source => 'Source de l\'ordre';

  @override
  String watch_order_season(int number) {
    return 'Saison $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Épisode $number';
  }

  @override
  String get sequels => 'Suites';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Note $rating';
  }

  @override
  String get local_folder_structure => 'Structure d\'un dossier local';

  @override
  String get local_folder => 'Dossiers locaux';

  @override
  String get add_local_folder => 'Ajouter un dossier local';

  @override
  String get rescan_local_folder =>
      'Réanalyser tous les dossiers locaux maintenant';

  @override
  String get clear_local_library => 'Vider la bibliothèque locale';

  @override
  String get clear_local_library_desc =>
      'Supprimer les dossiers locaux et les archives de la bibliothèque.';

  @override
  String get clear_local_library_msg =>
      'Cela supprimera les dossiers locaux et les archives de votre bibliothèque. Les fichiers sur le disque ne seront pas supprimés.';

  @override
  String get custom => 'Personnalisé';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Échec de la création du CBZ : $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Erreur de lecture de l\'image de couverture : $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Erreur de lecture des métadonnées : $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Erreur de lecture de la couverture du chapitre : $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Erreur de lecture de la couverture de l\'archive : $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Erreur lors de la récupération de la bibliothèque locale : $error';
  }

  @override
  String get export_metadata => 'Exporter les métadonnées';

  @override
  String get exported => 'Exporté';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Échec de l\'exportation des métadonnées : $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Impossible de démarrer le serveur Webview de résolution Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return 'Jeton $tracker expiré';
  }

  @override
  String get video_list_empty => 'La liste des vidéos est vide';

  @override
  String could_not_launch_url(Object url) {
    return 'Impossible d\'ouvrir $url';
  }

  @override
  String get text_align => 'Alignement du texte';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

  @override
  String get line_height => 'Hauteur de ligne';

  @override
  String get show_scroll_percentage => 'Afficher le pourcentage de défilement';

  @override
  String get remove_extra_paragraph_spacing =>
      'Supprimer l\'espacement supplémentaire des paragraphes';

  @override
  String select_label_color(Object label) {
    return 'Sélectionner la couleur $label';
  }

  @override
  String get default_user_agent => 'Agent utilisateur par défaut';

  @override
  String get forceLandscapeMode => 'Forcer le mode paysage';

  @override
  String get forceLandscapeModeSubtitle =>
      'Forcer le lecteur à utiliser l\'orientation paysage.';

  @override
  String get remember_player_volume => 'Retenir le volume';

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
      'Commence chaque épisode au volume de fin du précédent.';

  @override
  String get remember_player_brightness => 'Retenir la luminosité';

  @override
  String get dns_over_https => 'DNS-sur-HTTPS (DoH)';

  @override
  String get dns_provider => 'Fournisseur DNS';

  @override
  String get tracked => 'Suivi';

  @override
  String get auth_unlock_msg =>
      'Authentifiez-vous pour déverrouiller Mangayomi';

  @override
  String get app_locked => 'Mangayomi est verrouillé';

  @override
  String get authenticating => 'Authentification en cours...';

  @override
  String get lock => 'Verrouiller';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get security => 'Sécurité';

  @override
  String get auth_to_change_security_setting =>
      'Authentifiez-vous pour modifier les paramètres de sécurité';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

  @override
  String get app_lock => 'Verrouillage de l\'application';

  @override
  String get app_lock_delay => 'Verrouiller après';

  @override
  String get app_lock_delay_immediately => 'Avoir quitté l\'app';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min d\'absence';
  }

  @override
  String get app_lock_delay_launch_only => 'Seulement au démarrage de l\'app';

  @override
  String get secure_screen => 'Écran sécurisé';

  @override
  String get secure_screen_subtitle =>
      'Masque l\'app dans le sélecteur d\'apps et, sur Android, des captures et enregistrements d\'écran.';

  @override
  String get secure_screen_never => 'Jamais';

  @override
  String get secure_screen_incognito => 'En navigation privée';

  @override
  String get secure_screen_always => 'Toujours';

  @override
  String get background_work => 'Tâches en arrière-plan';

  @override
  String get background_work_in_progress => 'En cours…';

  @override
  String get background_downloading => 'Téléchargement';

  @override
  String get background_updating_library => 'Mise à jour de la bibliothèque';

  @override
  String get background_restoring => 'Restauration de la sauvegarde';

  @override
  String get background_syncing => 'Synchronisation';

  @override
  String get background_cancel_downloads => 'Annuler les téléchargements';

  @override
  String get background_stop_update => 'Arrêter la mise à jour';

  @override
  String get hide_notification_content =>
      'Masquer le contenu des notifications';

  @override
  String get hide_notification_content_subtitle =>
      'Les notifications disent ce que fait l\'app sans nommer les séries ni les chapitres.';

  @override
  String get require_biometric_or_device_credential =>
      'Exiger l\'authentification biométrique ou les identifiants de l\'appareil pour ouvrir l\'application';

  @override
  String get biometric_or_device_credential_not_available =>
      'L\'authentification biométrique n\'est pas disponible sur cet appareil';

  @override
  String get app_lock_description =>
      'Lorsque le verrouillage de l\'application est activé, vous serez invité à vous authentifier chaque fois que vous ouvrez l\'application ou que vous la restaurez à partir de l\'arrière-plan.';

  @override
  String get keep_screen_on => 'Garder l\'écran allumé';

  @override
  String get webtoon_side_padding => 'Remplissage latéral Webtoon';

  @override
  String get show_page_gaps => 'Afficher les écarts entre les pages';

  @override
  String get invert_colors => 'Inverser les couleurs';

  @override
  String get grayscale => 'Niveaux de gris';

  @override
  String get brightness => 'Luminosité';

  @override
  String get video_filters => 'Filtres vidéo';

  @override
  String get video_filter_contrast => 'Contraste';

  @override
  String get video_filter_saturation => 'Saturation';

  @override
  String get video_filter_gamma => 'Gamma';

  @override
  String get video_filter_hue => 'Teinte';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Contraste';

  @override
  String get saturation => 'Saturation';

  @override
  String get navigation_layout => 'Disposition de navigation';

  @override
  String get nav_layout_default => 'Défaut';

  @override
  String get nav_layout_l_shaped => 'En forme de L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Bord';

  @override
  String get nav_layout_right_and_left => 'Droite et gauche';

  @override
  String get nav_layout_disabled => 'Désactivé';

  @override
  String get color_enhancements => 'Améliorations des couleurs';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Moyenne par titre';

  @override
  String get completion_rate => 'Taux d\'achèvement';

  @override
  String get watching_time => 'Temps de visionnage';

  @override
  String get reading_time => 'Temps de lecture';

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
  String get read_percentage => 'Pourcentage lu';

  @override
  String get entries => 'Entrées';

  @override
  String get android_proxy_server_mihon => 'Serveur proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Téléchargez et configurez le serveur proxy requis pour utiliser les extensions Mihon.';

  @override
  String get mihon_proxy_server => 'Serveur proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Download the proxy server bundle before using Mihon extensions. The bundle includes the JRE and extension server JAR.';

  @override
  String get checking_files => 'Checking files';

  @override
  String get files_installed => 'Files installed';

  @override
  String get files_missing => 'Files missing';

  @override
  String get update_files => 'Update files';

  @override
  String get up_to_date => 'Up to date';

  @override
  String get detect_files_in_selected_folder =>
      'Detect files in selected folder';

  @override
  String get preparing_download => 'Preparing download...';

  @override
  String get install_location => 'Install location';

  @override
  String get jre_executable => 'JRE executable';

  @override
  String get extension_server_jar => 'Extension server JAR';

  @override
  String get installed_version => 'Installed version';

  @override
  String get latest_version => 'Latest version';

  @override
  String get set_proxy_address => 'Set proxy address';

  @override
  String get no_newer_proxy_server_release_available =>
      'Aucune nouvelle version du serveur proxy disponible.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Impossible de vérifier les mises à jour du serveur proxy.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      'No extension server bundle is available for this platform.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'The downloaded bundle does not contain the expected files.';

  @override
  String get extension_server_files_ready =>
      'Extension server files are ready.';

  @override
  String get select_extension_server_folder => 'Select extension server folder';

  @override
  String get selected_folder_does_not_exist =>
      'The selected folder does not exist.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'No extension server files were found in the selected folder.';

  @override
  String get extension_server_files_linked =>
      'Extension server files were linked.';

  @override
  String get extension_server_action_failed =>
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'IP du serveur (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Not configured';

  @override
  String get start_server_on_launch => 'Démarrer le serveur au lancement';

  @override
  String get runtime_status => 'État du runtime';

  @override
  String get running => 'En cours d\'exécution';

  @override
  String get stopped => 'Arrêté';

  @override
  String get start => 'Démarrer';

  @override
  String get stop => 'Arrêter';

  @override
  String get webview => 'Webview';

  @override
  String get tts => 'Synthèse vocale';

  @override
  String get tts_speed => 'Vitesse';

  @override
  String get tts_pitch => 'Tonalité';

  @override
  String get tts_read_on => 'Read on into the next chapter';

  @override
  String get tts_language => 'Langue';

  @override
  String get tts_stop => 'Arrêter';

  @override
  String get tts_play => 'Lire';

  @override
  String get tts_pause => 'Pause';

  @override
  String get tts_previous => 'Phrase précédente';

  @override
  String get tts_next => 'Phrase suivante';

  @override
  String tts_error(String message) {
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragraphe $current sur $total';
  }

  @override
  String get tts_default => 'Par défaut';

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
  String get webtoon_disable_zoom_out => 'Désactiver le zoom arrière Webtoon';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Double-tap pour zoomer Webtoon';

  @override
  String get navigate_to_pan => 'Naviguer vers le panoramique';

  @override
  String get navigate_to_pan_subtitle =>
      'Déplace d\'abord l\'image zoomée avant de tourner la page';

  @override
  String get split_wide_pages => 'Découper les pages doubles';

  @override
  String get split_tall_images => 'Découper les images hautes';

  @override
  String get split_tall_images_subtitle =>
      'Webtoon : affiche les images très hautes en tranches, décodées une à une, pour utiliser moins de mémoire. Pas avec le recadrage des bords.';

  @override
  String get dual_page_invert => 'Inverser les demi-pages découpées';

  @override
  String get dual_page_rotate_to_fit => 'Faire pivoter pour adapter';

  @override
  String get dual_page_rotate_to_fit_invert => 'Inverser le sens de rotation';

  @override
  String get double_page_single_first_page => 'Première page seule';

  @override
  String get double_page_single_first_page_subtitle =>
      'Afficher la première page isolée en mode double page';

  @override
  String get double_page_auto => 'Double page automatique';

  @override
  String get double_page_auto_subtitle =>
      'Passer automatiquement en mode double page en mode paysage';

  @override
  String get landscape_zoom => 'Zoom paysage automatique';

  @override
  String get zoom_start_position => 'Position de départ du zoom';

  @override
  String get zoom_start_left => 'Gauche';

  @override
  String get zoom_start_right => 'Droite';

  @override
  String get zoom_start_center => 'Centre';

  @override
  String get tapping_inversion => 'Inversion du tap';

  @override
  String get tapping_inversion_none => 'Aucune';

  @override
  String get tapping_inversion_horizontal => 'Horizontale';

  @override
  String get tapping_inversion_vertical => 'Verticale';

  @override
  String get tapping_inversion_both => 'Les deux';

  @override
  String get flash_on_page_change => 'Flash au changement de page';

  @override
  String get flash_on_page_change_subtitle => 'Assistant anti-rétention AMOLED';

  @override
  String get flash_color => 'Couleur du flash';

  @override
  String get flash_color_black => 'Noir';

  @override
  String get flash_color_white => 'Blanc';

  @override
  String get flash_color_white_black => 'Blanc & Noir';

  @override
  String flash_interval(String n) {
    return 'Intervalle de flash : $n pages';
  }

  @override
  String flash_duration(String n) {
    return 'Durée de flash : $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Afficher les zones de navigation au démarrage';

  @override
  String get reader_hide_threshold => 'Seuil de masquage de l\'interface';

  @override
  String get reader_hide_threshold_highest => 'Le plus sensible (5 px)';

  @override
  String get reader_hide_threshold_high => 'Sensible (13 px)';

  @override
  String get reader_hide_threshold_low => 'Faible (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Le moins sensible (47 px)';

  @override
  String get error_no_pages_available => 'Erreur : aucune page disponible';

  @override
  String get app_ui_scale => 'Échelle de l\'interface';

  @override
  String get app_ui_scale_subtitle =>
      'Rendez l\'interface plus grande ou plus petite pour adapter votre écran et votre distance de visionnage.';

  @override
  String get allow_concurrent_downloads =>
      'Autoriser les téléchargements simultanés';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Télécharger à partir de différentes sources en même temps. Une seule source télécharge encore un chapitre à la fois pour qu\'elle ne soit pas surchargée. Désactivez pour télécharger un à la fois partout.';

  @override
  String get download_delay => 'Délai de téléchargement';

  @override
  String get download_delay_subtitle =>
      'Désactivé. Ajouter une attente avec un dégradé aléatoire entre les chapitres pour être plus doux sur les sources.';

  @override
  String get save_search => 'Enregistrer la recherche';

  @override
  String get saved_searches => 'Recherches enregistrées';

  @override
  String get enter_search_to_save_first =>
      'Entrez une recherche à enregistrer en premier';

  @override
  String get no_saved_searches =>
      'Aucune recherche enregistrée pour cette source pour le moment.\nEffectuez une recherche, puis choisissez \"Enregistrer la recherche\".';

  @override
  String get source => 'Source';

  @override
  String get something_went_wrong => 'Une erreur est survenue';

  @override
  String get startup_failed => 'Mangayomi n\'a pas pu terminer son démarrage';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources sans résultat',
      one: '1 source sans résultat',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => 'Comment effectuer l\'importation ?';

  @override
  String get import_mode_message =>
      'Choisissez de fusionner cette sauvegarde avec votre bibliothèque actuelle ou de remplacer toute votre bibliothèque par celle-ci.';

  @override
  String get import_mode_keep_existing => 'Fusionner';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Ajoute les nouvelles séries et met à jour celles correspondantes. Rien n\'est supprimé de votre bibliothèque actuelle.';

  @override
  String get import_mode_replace => 'Remplacer';

  @override
  String get import_mode_replace_subtitle =>
      'Supprime toute votre bibliothèque actuelle et la remplace par cette sauvegarde.';

  @override
  String get replace_summary_title => 'Prêt à remplacer votre bibliothèque';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Cela supprimera l\'intégralité de votre bibliothèque actuelle ($currentCount séries) et la remplacera par $backupCount séries de cette sauvegarde. Cette action ne peut être annulée que par une restauration précédente.';
  }

  @override
  String get replace_summary_confirm => 'Remplacer';

  @override
  String replace_result_message(Object count) {
    return 'Bibliothèque remplacée par $count séries de cette sauvegarde.';
  }

  @override
  String get category_conflict_title => 'Catégories existantes trouvées';

  @override
  String get category_conflict_message =>
      'La sauvegarde contient des catégories qui existent déjà dans votre bibliothèque. Conserver pour fusionner les séries entrantes dans la catégorie existante, ou supprimer pour laisser ces séries sans catégorie.';

  @override
  String get source_conflict_title => 'Sources introuvables';

  @override
  String get source_conflict_message =>
      'Ces sources de sauvegarde ne correspondent à aucune extension installée. Conserver le nom original (importé sans source active), ou migrer vers une extension installée pour permettre les mises à jour.';

  @override
  String get source_conflict_keep =>
      'Conserver le nom original (aucune source active)';

  @override
  String get import_summary_title => 'Prêt à importer';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '$newSeries nouvelles séries, $updatedSeries séries existantes seront mises à jour, et $newChapters nouveaux chapitres seront ajoutés. Rien dans votre bibliothèque actuelle ne sera supprimé.';
  }

  @override
  String get import_summary_confirm => 'Importer';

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
    return '$newSeries nouvelles séries importées, $updatedSeries existantes mises à jour, $newChapters nouveaux chapitres ajoutés.';
  }

  @override
  String get roll_back => 'Restaurer l\'état précédent';

  @override
  String get roll_back_confirm_message =>
      'Cela restaure votre bibliothèque à l\'instantané de sécurité pris juste avant cette modification, annulant tout ce qui vient d\'être fait.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done =>
      'Retour effectué à l\'instantané précédant la modification.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'Restauration de votre bibliothèque…';

  @override
  String get roll_back_last_change => 'Annuler la dernière modification';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantané du $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count modifications récentes disponibles pour restauration';
  }

  @override
  String get delete_source_title => 'Supprimer une source et ses mangas';

  @override
  String get delete_source_subtitle =>
      'Choisissez une source et supprimez tous ses mangas de votre bibliothèque, ainsi que leurs chapitres, téléchargements, historique et suivi.';

  @override
  String get delete_source_pick_title => 'Choisir une source à supprimer';

  @override
  String get delete_source_empty =>
      'Aucune source trouvée dans votre bibliothèque.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Supprimer $sourceName ?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return 'Cela supprimera définitivement $mangaCount mangas, $chapterCount chapitres, $historyCount entrées d\'historique et $updateCount entrées de mise à jour. Les liens de suivi sont conservés. Cette action est irréversible sauf en cas de restauration.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Supprimer également l\'extension installée';

  @override
  String get delete_source_keep_history => 'Conserver l\'historique de lecture';

  @override
  String get delete_source_keep_downloads =>
      'Conserver les enregistrements de téléchargement';

  @override
  String get delete_source_button => 'Supprimer';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return '$mangaCount mangas supprimés de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Fusionner les mangas en double';

  @override
  String get merge_manga_subtitle =>
      'Recherche les mangas ayant des titres identiques sous la même source (par exemple après avoir fusionné des sources en double) et les regroupe en un seul, sans rien supprimer de ce que vous souhaitez conserver.';

  @override
  String get merge_manga_none_found =>
      'Aucun manga en double potentiel trouvé.';

  @override
  String get merge_manga_pick_title => 'Mangas en double possibles';

  @override
  String get merge_manga_choose_primary_title =>
      'Dans lequel les autres doivent-ils être fusionnés ?';

  @override
  String get merge_manga_choose_primary_message =>
      'Les chapitres, l\'historique et le suivi des autres entrées seront intégrés à celle que vous choisissez — rien n\'est supprimé.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Fusionner';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return '$count mangas en double fusionnés dans $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
  }

  @override
  String get merge_preview_title => 'Confirmer la fusion';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters chapitres trouvés dans les autres entrées. $duplicateChapters sont des doublons et seront ignorés (en gardant la copie avec progression de lecture) ; $keptChapters seront ajoutés. $duplicateTracks lien(s) de suivi en double seront également ignorés.';
  }

  @override
  String get memory_overlay => 'Afficher l\'utilisation de la mémoire';

  @override
  String get memory_overlay_subtitle =>
      'Affichage en direct de ce que l\'application conserve en mémoire. Pour mesurer sur l\'appareil au lieu de deviner : observez pendant le défilement de la bibliothèque ou la lecture d\'un chapitre.';

  @override
  String get error_reports => 'Rapports d\'erreur';

  @override
  String get error_reports_subtitle =>
      'Erreurs interceptées par l\'application et moyen de les signaler';

  @override
  String get error_reports_empty =>
      'Aucun problème rencontré. Les erreurs interceptées par l\'application sont conservées ici afin que vous puissiez les signaler.';

  @override
  String get error_reports_likely_cause => 'Cause probable';

  @override
  String get error_reports_report => 'Signaler sur GitHub';

  @override
  String get error_reports_banner_action => 'Voir';

  @override
  String get error_reports_copy => 'Copier';

  @override
  String get error_reports_copied => 'Copié dans le presse-papiers';

  @override
  String get error_reports_clear => 'Effacer';

  @override
  String get error_reports_extension_failure =>
      'Ceci provient d\'une extension et non de Mangayomi. Les extensions sont développées et maintenues par les gestionnaires du dépôt depuis lequel vous avez installé cette source, la correction doit donc y être apportée. Le nom de la source et ce que vous ouvriez sont des détails utiles à leur fournir.';

  @override
  String get error_reports_already_reported => 'Déjà signalé';

  @override
  String get error_reports_expected_failure =>
      'Ceci est généralement dû à la source ou au réseau plutôt qu\'à l\'application : un lien expiré, un serveur indisponible ou une coupure de connexion. À ne signaler que si le problème persiste sur une source qui fonctionne par ailleurs.';

  @override
  String get share_unavailable_copied =>
      'Le partage n\'est pas disponible sur cette plateforme, le lien a donc été copié dans le presse-papiers.';

  @override
  String get onboarding_title => 'Bienvenue sur Mangayomi';

  @override
  String get onboarding_language_title => 'Choisissez votre langue';

  @override
  String get onboarding_language_body =>
      'Mangayomi s\'affiche dans cette langue. Vous pourrez la changer plus tard dans Apparence.';

  @override
  String get onboarding_nav_grouped_body =>
      'Gardez un onglet par bibliothèque, ou regroupez-les derrière un seul onglet Bibliothèque, avec Mises à jour et Historique derrière un seul onglet Activité.';

  @override
  String get onboarding_nav_grouped => 'Onglets regroupés';

  @override
  String get onboarding_nav_grouped_inside =>
      'Chaque onglet regroupé se change depuis le haut de son écran';

  @override
  String get onboarding_libraries_body =>
      'Choisissez ce que vous lisez et regardez. Les éléments que vous laissez de côté n\'apparaîtront pas dans la barre de navigation, vous pourrez modifier cela plus tard dans Apparence.';

  @override
  String get onboarding_nav_title => 'Vos bibliothèques';

  @override
  String get onboarding_nav_split => 'Un onglet par catégorie';

  @override
  String get onboarding_next => 'Suivant';

  @override
  String get onboarding_restore => 'Restaurer une sauvegarde';

  @override
  String get onboarding_or_local =>
      'Ou utilisez les fichiers que vous avez déjà';

  @override
  String get onboarding_local_folder => 'Ajouter un dossier';

  @override
  String onboarding_local_existing(num count) {
    return '$count dossiers déjà configurés';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime et romans fonctionnent tous. Chaque titre est placé dans la bonne bibliothèque selon son contenu.';

  @override
  String get onboarding_local_scanning => 'Analyse du dossier en cours';

  @override
  String onboarding_local_found(num count) {
    return '$count titres trouvés';
  }

  @override
  String get onboarding_local_remove => 'Supprimer ce dossier';

  @override
  String get onboarding_local_in_downloads =>
      'C\'est le dossier des téléchargements de l\'application. L\'ajouter crée une seconde copie locale d\'une bibliothèque déjà gérée par l\'application.';

  @override
  String get onboarding_local_empty =>
      'Rien trouvé. Choisissez le dossier qui contient vos dossiers de mangas, pas un manga individuel.';

  @override
  String get onboarding_repo_failed =>
      'Impossible de lire ce dépôt. Vérifiez l\'adresse et votre connexion.';

  @override
  String get onboarding_repo_title => 'Ajouter une source';

  @override
  String get onboarding_body =>
      'Mangayomi ne contient aucune source intégrée. Ajoutez un dépôt pour rendre ses extensions disponibles à l\'installation et à l\'exploration.';

  @override
  String get onboarding_add => 'Ajouter un dépôt';

  @override
  String get onboarding_skip => 'Ignorer pour l\'instant';

  @override
  String get onboarding_continue => 'Continuer';

  @override
  String get onboarding_later =>
      'Vous pourrez en ajouter plus tard dans Paramètres > Explorer.';

  @override
  String get onboarding_replay => 'Afficher l\'écran de bienvenue';

  @override
  String get onboarding_replay_subtitle =>
      'Ouvre à nouveau l\'écran du premier lancement, celui sur lequel démarre une nouvelle installation.';

  @override
  String get missing_source_check_title => 'Vérifier les sources manquantes';

  @override
  String get missing_source_check_subtitle =>
      'Trouver les entrées dont l\'extension n\'est pas installée — restaurer une sauvegarde peut laisser des entrées pointant vers une source jamais installée sur cet appareil.';

  @override
  String get missing_source_check_none_found =>
      'La source de chaque entrée de la bibliothèque est installée.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources manquantes',
      one: '1 source manquante',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return 'Aucune source $itemType n\'est installée.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Ajoutez un dépôt dans Explorer, puis installez une extension correspondante.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return 'Vous avez $_temp0 pour ceci, mais seules les sources épinglées sont recherchées.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Épinglez-en une, ou désactivez « Inclure uniquement les sources épinglées » dans les paramètres d\'exploration.';

  @override
  String get global_search_all_nsfw =>
      'Toutes les sources dont vous disposez pour ceci sont marquées NSFW et sont masquées.';

  @override
  String get global_search_all_nsfw_hint =>
      'Activez les sources NSFW dans les paramètres d\'exploration pour les rechercher.';

  @override
  String get missing_source_check_result_message =>
      'Ces entrées de bibliothèque pointent vers une source non installée sur cet appareil. Touchez-en une pour la migrer vers une source installée, installez l\'extension correspondante ou utilisez « Supprimer une source et ses mangas » pour les retirer.';

  @override
  String get related_titles => 'Titres associés';

  @override
  String get related_none =>
      'Aucun titre associé n\'a été trouvé pour cette œuvre.';

  @override
  String get relation_adaptation => 'Adaptation';

  @override
  String get relation_sequel => 'Suite';

  @override
  String get relation_prequel => 'Préquelle';

  @override
  String get relation_parent => 'Histoire principale';

  @override
  String get relation_side_story => 'Histoire parallèle';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Version alternative';

  @override
  String get auto_library_update =>
      'Mises à jour automatiques de la bibliothèque';

  @override
  String get auto_library_update_never => 'Jamais';

  @override
  String get auto_library_update_12_hours => 'Toutes les 12 heures';

  @override
  String get auto_library_update_daily => 'Quotidiennement';

  @override
  String get auto_library_update_2_days => 'Tous les 2 jours';

  @override
  String get auto_library_update_weekly => 'Hebdomadairement';

  @override
  String get auto_library_update_wifi_only => 'Uniquement en Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Ignorer la mise à jour planifiée lors de l\'utilisation des données mobiles.';

  @override
  String get library_update_restrictions => 'Ignorer lors des mises à jour';

  @override
  String get library_update_skip_completed => 'Séries terminées';

  @override
  String get library_update_skip_unread => 'Séries avec des chapitres non lus';

  @override
  String get library_update_skip_not_started => 'Séries non commencées';

  @override
  String get library_update_restrictions_subtitle =>
      'S\'applique à chaque mise à jour. Les catégories réglées pour ignorer les mises à jour sont aussi exclues quand toute la bibliothèque est mise à jour.';

  @override
  String get library_update_restrictions_none => 'Aucune';

  @override
  String get padding => 'Espacement';

  @override
  String get page_mode => 'Mode de page';

  @override
  String get single_page => 'Page simple';

  @override
  String get double_page => 'Double page';

  @override
  String get speed => 'Vitesse';

  @override
  String get theme_dark => 'Sombre';

  @override
  String get theme_light => 'Clair';

  @override
  String get theme_black => 'Noir';

  @override
  String get theme_sepia => 'Sépia';

  @override
  String get decrease => 'Diminuer';

  @override
  String get increase => 'Augmenter';

  @override
  String get chapter_swipe_actions => 'Actions de glissement de chapitre';

  @override
  String get chapter_swipe_start => 'Glisser vers la droite';

  @override
  String get chapter_swipe_end => 'Glisser vers la gauche';

  @override
  String get chapter_swipe_toggle_bookmark => 'Basculer le signet';

  @override
  String get chapter_swipe_toggle_read => 'Marquer lu/non lu';

  @override
  String get chapter_swipe_download => 'Télécharger';

  @override
  String get chapter_swipe_disabled => 'Désactivé';

  @override
  String get update_errors => 'Erreurs de mise à jour';

  @override
  String get no_update_errors => 'Aucune erreur de mise à jour';

  @override
  String get clear_all => 'Tout effacer';

  @override
  String get dismiss => 'Ignorer';

  @override
  String get previous_episode => 'Épisode précédent';

  @override
  String get clear_logs => 'Effacer les journaux';

  @override
  String get bold => 'Gras';

  @override
  String get italic => 'Italique';

  @override
  String get color_yellow => 'Jaune';

  @override
  String get color_cyan => 'Cyan';

  @override
  String get color_green => 'Vert';

  @override
  String get color_orange => 'Orange';

  @override
  String get continue_watching => 'Continuer à regarder';

  @override
  String get search_your_anime => 'Rechercher dans vos animes';

  @override
  String get category => 'Catégorie';

  @override
  String get hidden_categories => 'Catégories masquées';

  @override
  String get new_category => 'Nouvelle catégorie';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Rangées';

  @override
  String get genre_rows => 'Rangées par genre';

  @override
  String get share_backup_file => 'Partager le fichier de sauvegarde Mangayomi';

  @override
  String get close => 'Fermer';

  @override
  String get migrate_source => 'Migrer la source';

  @override
  String get cloudflare_bypass_proxy => 'Proxy de contournement Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH personnalisée';

  @override
  String get custom_doh_url_helper =>
      'Doit être un point d\'accès DoH (JSON) en https';

  @override
  String get anime_only_tv_layout => 'Disposition TV anime uniquement';

  @override
  String get anime_only_beta => 'Anime uniquement (bêta)';

  @override
  String get tv_home_beta => 'Accueil TV (bêta)';

  @override
  String get tv_player_beta => 'Lecteur TV (bêta)';

  @override
  String get mark_as_read => 'Marquer comme lu';

  @override
  String get mark_as_unread => 'Marquer comme non lu';

  @override
  String get mark_as_seen => 'Marquer comme vu';

  @override
  String get mark_as_unseen => 'Marquer comme non vu';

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
  String get bookmark => 'Ajouter un signet';

  @override
  String get remove_bookmark => 'Retirer le signet';

  @override
  String get previous_chapter => 'Chapitre précédent';

  @override
  String get pin => 'Épingler';

  @override
  String get unpin => 'Unpin';

  @override
  String get go_forward => 'Avancer';

  @override
  String get invert_selection => 'Inverser la sélection';

  @override
  String get select_between => 'Sélectionner l\'intervalle';

  @override
  String get show_password => 'Afficher le mot de passe';

  @override
  String get hide_password => 'Masquer le mot de passe';

  @override
  String get always_on_top => 'Toujours au premier plan';

  @override
  String get mute => 'Couper le son';

  @override
  String get unmute => 'Rétablir le son';

  @override
  String get exit_fullscreen => 'Quitter le plein écran';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get switch_tracker => 'Changer de service de suivi';

  @override
  String get rename => 'Renommer';

  @override
  String get show_category => 'Afficher la catégorie';

  @override
  String get hide_category => 'Masquer la catégorie';

  @override
  String get skip_updates => 'Ignorer lors de la mise à jour';

  @override
  String get show_repository => 'Afficher le dépôt';

  @override
  String get hide_repository => 'Masquer le dépôt';

  @override
  String get set_as_default => 'Définir par défaut';

  @override
  String get change_display_mode => 'Changer le mode d\'affichage';

  @override
  String get back_to_results => 'Retour aux résultats';

  @override
  String get activity => 'Activité';

  @override
  String get group_nav_destinations => 'Regrouper la navigation';

  @override
  String get group_nav_destinations_subtitle =>
      'Un onglet Bibliothèque avec un sélecteur manga, anime et romans, et un onglet Activité pour les nouveautés et l\'historique';

  @override
  String get continue_reading => 'Reprendre';

  @override
  String get show_continue_shelf => 'Afficher les lectures en cours';

  @override
  String get show_active_filters => 'Afficher les filtres actifs';

  @override
  String get excluded => 'Exclu';

  @override
  String get remove_filter => 'Retirer le filtre';

  @override
  String get current_chapter => 'Chapitre en cours';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'Séries';

  @override
  String get chapters_read => 'Chapitres lus';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'Chercher un réglage';

  @override
  String get search_settings_hint =>
      'Tapez le nom d\'un réglage, ou un mot de sa description';

  @override
  String reading_mode_for(String name) {
    return 'Sens de lecture pour $name';
  }

  @override
  String default_is(String name) {
    return 'Par défaut : $name';
  }

  @override
  String get use_default => 'Utiliser le défaut';

  @override
  String get is_the_default => 'C\'est votre sens de lecture par défaut';

  @override
  String get page_layout => 'Mise en page et zoom';

  @override
  String get reader_section_mode_summary =>
      'Mode par défaut, échelle, fond, préchargement, plein écran';

  @override
  String get reader_section_layout_summary =>
      'Pages larges, doubles pages, zoom en paysage';

  @override
  String get reader_section_navigation_summary =>
      'Zones de tap, disposition, masquage du menu, flash';

  @override
  String get reader_section_swipe_summary =>
      'Ce que fait un glissé sur un chapitre dans une liste';

  @override
  String get all_reader_settings => 'Tous les réglages du lecteur';

  @override
  String get undo => 'Annuler';

  @override
  String get removed_from_history => 'Retiré de l\'historique';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres',
      one: '1 nouveau chapitre',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => 'Blanc';

  @override
  String get page_color_black => 'Noir';

  @override
  String get page_color_night => 'Nuit';

  @override
  String get page_color_sepia => 'Sépia';

  @override
  String get page_color_coffee => 'Café';

  @override
  String get page_color_silver => 'Argent';

  @override
  String get page_color_graphite => 'Graphite';

  @override
  String get page_color_mist => 'Brume';

  @override
  String get page_color_paper => 'Papier';

  @override
  String get page_color_sky => 'Ciel';

  @override
  String get page_color_mint => 'Menthe';

  @override
  String get page_color_honey => 'Miel';

  @override
  String next_episode_in(int seconds) {
    return 'Épisode suivant dans $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Rester sur cet épisode';

  @override
  String get got_it => 'Compris';

  @override
  String get gesture_brightness =>
      'Glissez à gauche vers le haut ou le bas pour la luminosité';

  @override
  String get gesture_volume =>
      'Glissez à droite vers le haut ou le bas pour le volume';

  @override
  String get gesture_double_tap_skip =>
      'Touchez deux fois un côté pour reculer ou avancer';

  @override
  String get gesture_drag_seek =>
      'Glissez de côté pour vous déplacer dans la vidéo';

  @override
  String get gesture_long_press_speed => 'Maintenez appuyé pour accélérer';

  @override
  String get tap_to_continue => 'Touchez n\'importe où pour continuer';

  @override
  String get empty_library_hint =>
      'Trouvez une série dans Parcourir et ajoutez-la à votre bibliothèque.';

  @override
  String get more_filters => 'Plus de filtres';

  @override
  String get resume_all_downloads => 'Reprendre tous les téléchargements';

  @override
  String get download_failed => 'Échec';

  @override
  String get download_all => 'Tout télécharger';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres en file',
      one: '1 chapitre en file',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get settings_general_summary =>
      'Langue, mises à jour de la bibliothèque, réseau';

  @override
  String get settings_appearance_summary =>
      'Thème, palette, navigation, police';

  @override
  String get settings_novel_reader_summary =>
      'Police, couleur de page, lecture à voix haute';

  @override
  String get settings_player_summary => 'Lecture, sous-titres, audio, décodeur';

  @override
  String get settings_downloads_summary =>
      'Emplacement, Wi-Fi uniquement, téléchargements simultanés';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu et d\'autres';

  @override
  String get settings_syncing_summary =>
      'Gardez votre progression à jour sur votre propre serveur';

  @override
  String get settings_browse_summary => 'Extensions, dépôts, sources';

  @override
  String get settings_security_summary => 'Verrouillage de l\'app';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary =>
      'Version, mises à jour, rapports d\'erreur';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min restantes';
  }

  @override
  String get group_playback => 'Lecture';

  @override
  String get group_subtitles => 'Sous-titres';

  @override
  String get group_screen => 'Écran';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Code de langue inconnu : $codes';
  }

  @override
  String get group_network => 'Réseau';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Saisissez une URL commençant par $scheme';
  }

  @override
  String get group_cleanup => 'Nettoyage';

  @override
  String remove_entries_confirm(int n) {
    return 'Supprimer $n entrées et leur historique ? C\'est irréversible.';
  }

  @override
  String get group_library_maintenance => 'Entretien de la bibliothèque';

  @override
  String get group_diagnostics => 'Diagnostic';

  @override
  String get update_no_notes => 'Aucune note de version fournie.';

  @override
  String update_download_failed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get update_network_error => 'Erreur réseau lors du téléchargement.';

  @override
  String get update_write_failed =>
      'Erreur lors de l\'écriture du fichier APK.';

  @override
  String get update_later => 'Plus tard';

  @override
  String get update_installed_version => 'Installée';

  @override
  String get update_new_version => 'Nouvelle version';

  @override
  String update_published(String date) {
    return 'Publiée le $date';
  }

  @override
  String get update_pre_release => 'Pré-version';

  @override
  String get update_notes_features => 'Nouveautés';

  @override
  String get update_notes_fixes => 'Corrections';

  @override
  String get update_notes_other => 'Améliorations';

  @override
  String get update_hint_install =>
      'L\'application télécharge la mise à jour, puis Android vous demande de confirmer l\'installation. Votre bibliothèque reste intacte.';

  @override
  String get update_hint_browser =>
      'La page de la version s\'ouvre dans votre navigateur : téléchargez-y le fichier pour votre système, puis installez-le.';

  @override
  String get update_hint_ios =>
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

  @override
  String get update_downloading => 'Téléchargement…';

  @override
  String get update_installing => 'Ouverture de l\'installateur…';

  @override
  String get update_install_failed => 'Impossible d\'ouvrir l\'installateur.';

  @override
  String get update_browser_failed => 'Impossible d\'ouvrir le navigateur.';

  @override
  String get deselect_all => 'Tout désélectionner';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées n\'ont pas pu être mises à jour',
      one: '1 entrée n\'a pas pu être mise à jour',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Croissant';

  @override
  String get sort_descending => 'Décroissant';

  @override
  String get not_downloaded => 'Pas téléchargé';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres suivis',
      one: '1 titre suivi',
      zero: 'Rien de suivi pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Aucun tracker connecté';

  @override
  String get no_tracker_connected_message =>
      'Connectez-vous à un service dans Réglages › Suivi pour voir ses listes ici.';

  @override
  String get edit_metadata => 'Modifier les métadonnées';

  @override
  String get group_modes => 'Modes';

  @override
  String get group_app => 'Application';

  @override
  String get group_sources_services => 'Sources et services';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
      zero: 'Aucune source',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Activé : le lecteur pensé pour la télécommande. Désactivé : le lecteur d\'origine.';

  @override
  String get anime_only_beta_subtitle =>
      'Masque les mangas et les romans dans toute l\'application. Désactivez pour tout afficher.';

  @override
  String download_queue_start_failed(String error) {
    return 'Impossible de lancer la file de téléchargement : $error';
  }

  @override
  String get group_interface => 'Interface';

  @override
  String get group_navigation => 'Navigation';

  @override
  String get tv_home_beta_subtitle =>
      'Un accueil anime en rangées (reprendre, nouveaux épisodes, catégories) au lieu de la grille';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Adresse FlareSolverr ou Byparr, facultative';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Un point d\'accès FlareSolverr ou Byparr. Laissez vide pour le désactiver.';

  @override
  String get group_explore => 'Explorer';

  @override
  String get explore_recommendations_subtitle =>
      'Des titres qui lui ressemblent';

  @override
  String get explore_related_subtitle =>
      'Ses adaptations, dérivés et autres versions';

  @override
  String get explore_watch_order_subtitle =>
      'L\'ordre dans lequel regarder toute l\'histoire';

  @override
  String get explore_sequels_subtitle =>
      'Ce qui vient après, depuis votre tracker';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Précédente';

  @override
  String get tap_zone_next => 'Suivante';

  @override
  String get back_to_series => 'Retour à la série';

  @override
  String get keyboard_shortcuts => 'Raccourcis clavier';

  @override
  String get shortcut_previous_page => 'Page précédente';

  @override
  String get shortcut_next_page => 'Page suivante';

  @override
  String get shortcut_toggle_bars => 'Afficher ou masquer les barres';

  @override
  String get shortcut_zoom_in => 'Zoomer';

  @override
  String get shortcut_zoom_out => 'Dézoomer';

  @override
  String get shortcut_zoom_reset => 'Ajuster la page';

  @override
  String get shortcut_wheel_zoom => 'Zoomer à la souris';

  @override
  String get mouse_wheel => 'Molette';

  @override
  String get shortcut_leave => 'Quitter le lecteur';

  @override
  String get shortcut_show => 'Afficher ces raccourcis';

  @override
  String get color_red => 'Rouge';

  @override
  String get color_blue => 'Bleu';

  @override
  String get color_opacity => 'Opacité';

  @override
  String get volume_keys_paging =>
      'Tourner les pages avec les boutons de volume';

  @override
  String get volume_keys_paging_ios =>
      'Le volume est maintenu à mi-niveau pendant la lecture, pour que les deux boutons fonctionnent, et revient comme avant quand vous quittez.';

  @override
  String get volume_keys_inverted => 'Inverser les boutons de volume';

  @override
  String get reader_orientation => 'Orientation de l\'écran';

  @override
  String get orientation_free => 'Suivre l\'appareil';

  @override
  String get orientation_portrait => 'Portrait';

  @override
  String get orientation_landscape => 'Paysage';

  @override
  String get screen_brightness => 'Luminosité de l\'écran';

  @override
  String get screen_brightness_system => 'Suit le système';

  @override
  String get shortcut_play_pause => 'Lecture ou pause';

  @override
  String shortcut_seek_back(int n) {
    return 'Reculer de $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Avancer de $n s';
  }

  @override
  String get shortcut_volume_up => 'Monter le volume';

  @override
  String get shortcut_volume_down => 'Baisser le volume';

  @override
  String get shortcut_mute => 'Couper ou remettre le son';

  @override
  String shortcut_skip_intro(int n) {
    return 'Passer l\'intro ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Image précédente';

  @override
  String get shortcut_next_frame => 'Image suivante';

  @override
  String get shortcut_shaders => 'Shaders Anime4K';

  @override
  String get shortcut_shaders_off => 'Couper les shaders';

  @override
  String get autoplay_next => 'Lecture automatique de l\'épisode suivant';

  @override
  String get subtitle_preview_sample => 'Le voyage continue.';

  @override
  String get text_style => 'Style';

  @override
  String get code_editor => 'Éditeur de code';

  @override
  String get code_view_code => 'Code';

  @override
  String get code_view_test => 'Tester';

  @override
  String get code_view_console => 'Console';

  @override
  String get code_function => 'Fonction';

  @override
  String get code_page => 'Page';

  @override
  String get code_query => 'Recherche';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Exécuter';

  @override
  String get code_executing => 'Exécution…';

  @override
  String get code_no_result => 'Pas encore de résultat';

  @override
  String get code_no_result_message =>
      'Exécutez une fonction pour voir ce qu\'elle renvoie.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'Aucun journal pour l\'instant';

  @override
  String get tv_empty_anime_library => 'Votre bibliothèque d\'anime est vide';

  @override
  String get tv_empty_anime_library_hint =>
      'Ajoutez des anime depuis Parcourir pour remplir votre accueil';

  @override
  String get browse_anime => 'Parcourir les anime';

  @override
  String get no_episodes_yet => 'Pas encore d\'épisodes';

  @override
  String get filler => 'Filler';

  @override
  String get obsolete => 'Obsolète';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tous les $n jours',
      one: 'Tous les jours',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'Pas d\'estimation';

  @override
  String get group_reading => 'Lecture';

  @override
  String get group_reading_watching => 'Lecture et visionnage';

  @override
  String get novel_reader => 'Lecteur de romans';

  @override
  String get all_languages => 'Toutes les langues';

  @override
  String get calendar_format_month => 'Mois';

  @override
  String get calendar_format_two_weeks => '2 semaines';

  @override
  String get calendar_format_week => 'Semaine';

  @override
  String get read_count => 'Lus';

  @override
  String get watched_count => 'Vus';

  @override
  String get source_code_error_title =>
      'Le code de cette source ne s\'exécute pas';

  @override
  String source_code_error_failed(String what) {
    return 'Échec de $what : l\'écran se rabat pour que la lecture continue';
  }

  @override
  String get copy_error => 'Copier';

  @override
  String get error_copied => 'Erreur copiée';

  @override
  String get no_categories_yet => 'Aucune catégorie pour l\'instant';

  @override
  String get no_categories_yet_message =>
      'Rangez votre bibliothèque dans des catégories que vous nommez et ordonnez vous-même.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Réattribuer les touches du lecteur et du player';

  @override
  String get shortcut_reset_all => 'Réinitialiser tous les raccourcis';

  @override
  String get shortcut_press_key => 'Appuyez sur une touche…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Déjà utilisée par : $action';
  }

  @override
  String get external_browser => 'Ouvrir les liens externes avec';

  @override
  String get system_default => 'Par défaut du système';

  @override
  String get no_browsers_detected => 'Aucun navigateur détecté';

  @override
  String get on_this_device => 'Sur cet appareil';

  @override
  String get local_tracking => 'Suivre sur cet appareil';

  @override
  String get local_tracking_desc =>
      'Garde ici le statut, la progression, la note et les dates de chaque série, sans compte. Rien n\'est envoyé nulle part. Le désactiver conserve ce qu\'il contient.';

  @override
  String get track_add_one => 'Un de plus';

  @override
  String get track_change_match => 'Changer la correspondance';

  @override
  String get track_remove => 'Arrêter le suivi';

  @override
  String get track_remove_local_msg =>
      'Son statut, sa progression, sa note et ses dates sont supprimés de cet appareil.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'L\'entrée reste sur $tracker : seul son lien avec cette série est retiré ici.';
  }

  @override
  String update_from_repo(String repo) {
    return 'Depuis $repo';
  }

  @override
  String get update_from_other_repo => 'Mettre à jour depuis un autre dépôt ?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name a été installée depuis $origin. La version $version vient de $other : une fois installée, $name prendra ses mises à jour sur $other. Ne continuez que si vous faites confiance à ce dépôt.';
  }

  @override
  String get update_all_foreign =>
      'Certaines mises à jour viennent d\'un autre dépôt';

  @override
  String get update_all_foreign_msg =>
      'Une fois mises à jour, ces extensions prendront leurs mises à jour sur le nouveau dépôt. Ne les incluez que si vous lui faites confiance.';

  @override
  String get update_all_skip_foreign => 'Seulement depuis leur dépôt';

  @override
  String get device_sync => 'Synchroniser entre vos appareils';

  @override
  String get device_sync_summary =>
      'Sans serveur : un de vos appareils sert d\'hôte, les autres s\'y appairent';

  @override
  String get device_sync_host_section => 'Cet appareil comme hôte';

  @override
  String get device_sync_host => 'Héberger la synchro sur cet appareil';

  @override
  String get device_sync_host_info =>
      'Vos autres appareils se synchronisent avec celui-ci sur votre réseau local ou Tailscale, de façon chiffrée, et seulement une fois appairés. Gardez l\'application ouverte sur cet appareil pour qu\'ils puissent se synchroniser.';

  @override
  String device_sync_host_running(String port) {
    return 'À l\'écoute sur le port $port';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Impossible de démarrer l\'hôte : $error';
  }

  @override
  String get device_sync_add_device => 'Ajouter un appareil';

  @override
  String get device_sync_paired_devices => 'Appareils appairés';

  @override
  String get device_sync_no_paired => 'Aucun appareil appairé';

  @override
  String device_sync_paired_on(String date) {
    return 'Appairé le $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get device_sync_forget_message =>
      'Cet appareil cesse aussitôt de l\'accepter. Il pourra s\'appairer de nouveau avec un nouveau QR code.';

  @override
  String get device_sync_join_section => 'Rejoindre un hôte';

  @override
  String get device_sync_join_info =>
      'Appairez-vous avec l\'appareil qui héberge la synchro. Son QR code se trouve sous Ajouter un appareil sur cet appareil.';

  @override
  String get device_sync_scan => 'Scanner le QR code de l\'hôte';

  @override
  String get device_sync_paste => 'Coller un lien d\'appairage';

  @override
  String get device_sync_link => 'Lien d\'appairage';

  @override
  String get device_sync_link_invalid => 'Ce n\'est pas un lien d\'appairage';

  @override
  String get device_sync_pair => 'Appairer';

  @override
  String get device_sync_pairing =>
      'Appairage… acceptez cet appareil sur l\'hôte';

  @override
  String get device_sync_paired => 'Appairé avec l\'hôte';

  @override
  String get device_sync_wrong_code =>
      'Code incorrect. Affichez un nouveau QR code sur l\'hôte et réessayez.';

  @override
  String get device_sync_refused =>
      'L\'hôte a refusé cet appareil, ou le code a expiré.';

  @override
  String get device_sync_unreachable =>
      'Impossible de joindre l\'hôte. Les deux appareils doivent être sur le même réseau.';

  @override
  String get device_sync_invite_info =>
      'Sur l\'autre appareil, ouvrez Paramètres → Synchronisation → Synchroniser entre vos appareils et scannez ce code, ou collez le lien. Il fonctionne une fois, pendant 5 minutes.';

  @override
  String get device_sync_copy_link => 'Copier le lien';

  @override
  String get device_sync_link_copied => 'Lien copié';

  @override
  String get device_sync_no_network =>
      'Cet appareil n\'est sur aucun réseau local : aucun autre appareil ne peut le joindre.';

  @override
  String get device_sync_allow_title => 'Autoriser cet appareil ?';

  @override
  String device_sync_allow_message(String name) {
    return '« $name » veut se synchroniser avec cet appareil. N\'acceptez que s\'il vous appartient.';
  }

  @override
  String get device_sync_allow => 'Autoriser';

  @override
  String get device_sync_deny => 'Refuser';

  @override
  String get device_sync_switch_title =>
      'Changer la cible de synchronisation ?';

  @override
  String device_sync_switch_message(String server) {
    return 'Cet appareil cesse de se synchroniser avec $server. Rien n\'est supprimé, ni ici ni là-bas.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Synchronisé avec l\'hôte $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Synchronisé avec l\'hôte de cet appareil';

  @override
  String get device_sync_leave => 'Arrêter la synchro avec l\'hôte';

  @override
  String get device_sync_stop_host_title => 'Arrêter d\'héberger ?';

  @override
  String get device_sync_stop_host_message =>
      'Vos autres appareils ne pourront plus se synchroniser tant qu\'il est arrêté. Ce que l\'hôte a stocké reste sur cet appareil.';

  @override
  String get device_sync_scan_hint => 'Visez le QR code affiché sur l\'hôte';

  @override
  String sync_refused(String what) {
    return 'La synchronisation a été refusée à cause de $what. Mettez à jour Mangayomi et le serveur de synchronisation, puis réessayez.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Ces éléments sont trop longs pour être synchronisés et ont été laissés de côté : $items';
  }

  @override
  String get missing_chapters_title => 'Chapitres manquants';

  @override
  String get missing_episodes_title => 'Épisodes manquants';

  @override
  String get missing_chapters_info =>
      'Aucun chapitre de cette série ne porte ces numéros. La source ne les a peut-être pas, ou les a numérotés autrement.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les chapitres $numbers manquent',
      one: 'Le chapitre $numbers manque',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'Le chapitre suivant est $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avertir des chapitres manquants';

  @override
  String get warn_missing_chapters_subtitle =>
      'Avant de passer au chapitre suivant, dire quels numéros de chapitre il saute.';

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
