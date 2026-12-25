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
  String get show_more => 'Voir plus';

  @override
  String get show_less => 'Voir moins';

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
  String get last_read => 'Dernière lecture';

  @override
  String get last_watched => 'Dernièrement regardé';

  @override
  String get last_update_check => 'Dernière recherche de mises à jour';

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
          'Vous supprimez de la bibliothèque tout ce que compte ce titre ($entryTypePlural : $count).',
      one: 'Vous supprimez de la bibliothèque le seul $entryType de ce titre.',
    );
    return '$_temp0\nLe titre sera aussi retiré de votre bibliothèque.\n\nRemarque : les fichiers eux-mêmes ne seront pas supprimés.';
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
  String get date_added => 'Date d\'ajout';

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
  String get no_recent_updates => 'Aucune nouveauté récente';

  @override
  String get remove_everything => 'Tout retirer';

  @override
  String get read_again => 'Relire';

  @override
  String get watch_again => 'Revoir';

  @override
  String remove_history_msg(String tab) {
    return 'Supprimer l\'historique de l\'onglet $tab ? Les autres onglets gardent le leur.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Supprimer les nouveautés de l\'onglet $tab ? Les autres onglets gardent les leurs.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Terminé';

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
  String update_named(String name) {
    return 'Mettre à jour $name';
  }

  @override
  String get latest => 'Récents';

  @override
  String get extensions => 'Extensions';

  @override
  String get no_extension_repositories =>
      'Aucun dépôt d\'extensions pour l\'instant';

  @override
  String get add_repository => 'Ajouter un dépôt';

  @override
  String get no_extensions_listed => 'Aucune extension à afficher';

  @override
  String get manage_repositories => 'Dépôts';

  @override
  String get migrate => 'Migrer';

  @override
  String get mass_migration_title => 'Migration en masse';

  @override
  String get mass_migration_leave_title => 'Arrêter la migration ?';

  @override
  String get mass_migration_leave_msg =>
      'Les titres déjà migrés le restent ; les autres restent où ils sont.';

  @override
  String get mass_migration_preview_items => 'Aperçu des éléments';

  @override
  String get mass_migration_destination_source => 'Source de destination';

  @override
  String get mass_migration_no_library_items =>
      'Aucun élément de la bibliothèque à migrer en masse.';

  @override
  String get mass_migration_no_destination_sources =>
      'Aucune source de destination installée.';

  @override
  String get mass_migration_installed => 'Installées';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Choisir la source de destination';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Recherche de correspondances dans $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Traitement de l\'élément $current sur $total';
  }

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Correspondances jusqu\'ici : $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Sans correspondance : $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Vérifier les correspondances pour $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Correspondances trouvées : $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Sans correspondance : $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Sélectionnés pour la migration : $count';
  }

  @override
  String get mass_migration_finish_review => 'Terminer la vérification';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Migrer la sélection ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Migration de la sélection vers $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Aucun élément sélectionné pour la migration.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migration de l\'élément $current sur $total';
  }

  @override
  String get mass_migration_complete => 'Migration en masse terminée';

  @override
  String get mass_migration_complete_success_message =>
      'Tous les éléments sélectionnés ont été traités.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migration terminée, mais quelques éléments demandent encore une intervention.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Traités';

  @override
  String get mass_migration_matched => 'Trouvés';

  @override
  String get mass_migration_migrated => 'Migrés';

  @override
  String get mass_migration_skipped => 'Passés';

  @override
  String get mass_migration_failed => 'Échecs';

  @override
  String get mass_migration_failed_items => 'Éléments en échec';

  @override
  String get mass_migration_exit => 'Quitter la migration en masse';

  @override
  String get mass_migration_no_destination_match =>
      'Aucune correspondance trouvée';

  @override
  String get mass_migration_no_destination_chapters =>
      'La destination ne liste aucun chapitre, ce titre ne peut donc pas être migré.';

  @override
  String get mass_migration_no_destination_episodes =>
      'La destination ne liste aucun épisode, ce titre ne peut donc pas être migré.';

  @override
  String mass_migration_query(Object query) {
    return 'Recherche : $query';
  }

  @override
  String get mass_migration_skip => 'Passer';

  @override
  String get mass_migration_loading => 'Chargement…';

  @override
  String get loading => 'Chargement';

  @override
  String get mass_migration_choose_another_result =>
      'Choisir un autre résultat';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'Et $count de plus…';
  }

  @override
  String get mass_migration_unknown_title => 'Titre inconnu';

  @override
  String get mass_migration_unknown_match => 'Correspondance inconnue';

  @override
  String get mass_migration_unknown_source => 'Source inconnue';

  @override
  String get migrate_confirm => 'Migrer vers une autre source';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, le plus récent le $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Chez vous : $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Chez vous : $count, lu jusqu\'au $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La migration supprime les téléchargements des anciens titres.',
      one: 'La migration supprime les téléchargements de l\'ancien titre.',
    );
    return '$_temp0';
  }

  @override
  String get clean_database => 'Nettoyer la base de données';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entrées supprimées',
      one: '$x entrée supprimée',
    );
    return 'Base de données nettoyée ! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Supprime les titres absents de la bibliothèque, avec leur historique. Les fichiers locaux restent.';

  @override
  String get incognito_mode => 'Mode navigation privée';

  @override
  String get incognito_mode_description => 'Suspend l\'historique de lecture';

  @override
  String mode_turned_off(String mode) {
    return '$mode : désactivé';
  }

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
      'Les packages utilisés par Tabiyomi et leurs licences';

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
  String get delete_category => 'Supprimer la catégorie';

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
  String get follow_system_theme => 'Comme l\'appareil';

  @override
  String get on => 'Activé';

  @override
  String get off => 'Désactivé';

  @override
  String get pure_black_dark_mode => 'Noir pur';

  @override
  String get tint_surfaces_with_palette => 'Teinter les fonds';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colore aussi les fonds, les cartes et les barres, pas seulement les boutons.';

  @override
  String get timestamp => 'Dates';

  @override
  String get relative_timestamp => 'Dates relatives';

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
  String get reader_subtitle => 'Affichage, pages, commandes, chapitres';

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
      'Vitesse d\'animation du double appui';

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
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'Sur mon iPad',
      'other': 'Sur mon iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Uniquement en Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Enregistrer comme archive CBZ';

  @override
  String get delete_download_after_reading =>
      'Supprimer après lecture ou visionnage';

  @override
  String get delete_after_reading_slot => 'Chapitre ou épisode à supprimer';

  @override
  String get delete_after_reading_last => 'Celui qui vient d\'être lu ou vu';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapitres ou épisodes en arrière',
      one: '$n chapitre ou épisode en arrière',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Garder quelques chapitres ou épisodes terminés permet d\'y revenir hors ligne.';

  @override
  String get delete_bookmarked_after_reading =>
      'Supprimer aussi les chapitres et épisodes marqués';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapitres suivants',
      one: 'Chapitre suivant',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Télécharger à l\'avance en regardant';

  @override
  String get download_ahead_watching_subtitle =>
      'En regardant un épisode téléchargé d\'une série de la bibliothèque, télécharger les suivants non vus.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n épisodes suivants',
      one: 'Épisode suivant',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Téléchargements simultanés';

  @override
  String get only_include_pinned_sources =>
      'N\'inclure que les sources épinglées';

  @override
  String get nsfw_sources => 'Sources NSFW (18+)';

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
  String get release_notes => 'Notes de version';

  @override
  String get logs_on => 'Activer la journalisation';

  @override
  String get share_app_logs => 'Partager les journaux de l\'application';

  @override
  String get no_app_logs => 'Aucun fichier logs.txt disponible !';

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
  String get unknown => 'Inconnu';

  @override
  String get error => 'Erreur';

  @override
  String error_with_message(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get no_pages_available => 'Erreur : aucune page disponible';

  @override
  String get set_categories => 'Définir les catégories';

  @override
  String get edit => 'Modifier';

  @override
  String get in_library => 'Dans la bibliothèque';

  @override
  String get filter_scanlator_groups => 'Filtrer les groupes de traducteurs';

  @override
  String get reset => 'Réinitialiser';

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
  String get api_url_optional => 'URL de l\'API (facultatif)';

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
  String get source_type_single => 'Unique';

  @override
  String get source_type_multi => 'Multiple';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilé LNReader';

  @override
  String get source_created_successfully => 'Source créée avec succès';

  @override
  String get source_updated_successfully => 'Source mise à jour';

  @override
  String get source_already_exists => 'La source existe déjà';

  @override
  String get error_when_creating_source =>
      'Erreur lors de la création de la source';

  @override
  String get error_when_updating_source =>
      'Erreur lors de la mise à jour de la source';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapitres',
      one: '$n chapitre',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres manquants',
      one: '$count chapitre manquant',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Aucune description';

  @override
  String get resume => 'Reprendre';

  @override
  String get read => 'Lire';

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
  String get downloaded_chapter => 'Chapitre téléchargé';

  @override
  String get all_pages => 'Toutes les pages';

  @override
  String page(Object page) {
    return 'Page $page';
  }

  @override
  String get global_search => 'Recherche globale';

  @override
  String get color_blend_level => 'Intensité de la teinte';

  @override
  String get accent_from_covers => 'Couleurs des couvertures';

  @override
  String get accent_from_covers_subtitle =>
      'Les boutons et les liens d\'un titre prennent la couleur de sa couverture.';

  @override
  String get own_color => 'Couleur perso';

  @override
  String get own_color_hue => 'Teinte';

  @override
  String get own_color_lightness => 'Luminosité';

  @override
  String get own_color_hex => 'Code hexadécimal';

  @override
  String get own_color_hex_help => 'Six caractères, de 0 à 9 et de A à F.';

  @override
  String get own_color_use => 'Utiliser la couleur';

  @override
  String get app_icon => 'Icône';

  @override
  String get app_icon_failed => 'Impossible de changer l\'icône';

  @override
  String get color_persimmon => 'Kaki';

  @override
  String get color_pine => 'Pin';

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
    return 'Impossible de télécharger $chapter : $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Téléchargés : $done, échecs : $failed';
  }

  @override
  String get waiting_for_wifi => 'En attente du Wi-Fi';

  @override
  String get waiting_for_network => 'En attente du réseau';

  @override
  String get downloads_wait_for_network =>
      'Pas de connexion. Les téléchargements reprendront à son retour.';

  @override
  String get download_no_video =>
      'La source n\'a renvoyé aucune vidéo téléchargeable';

  @override
  String get download_source_timeout => 'La source n\'a pas répondu à temps';

  @override
  String get cancel_all_downloads => 'Annuler tous les téléchargements';

  @override
  String get cancel_all_downloads_msg =>
      'Annuler tous les téléchargements de la file ? Ce qu\'ils ont déjà enregistré sera supprimé.';

  @override
  String get clear_failed_downloads => 'Effacer les échecs';

  @override
  String get clear_failed_downloads_msg =>
      'Retirer de la file les téléchargements échoués ?';

  @override
  String update_check_failed(String reason) {
    return 'Impossible de rechercher des mises à jour : $reason';
  }

  @override
  String get retry_failed => 'Relancer les échecs';

  @override
  String get backup_created => 'Sauvegarde créée';

  @override
  String backup_failed(String reason) {
    return 'Échec de la sauvegarde : $reason';
  }

  @override
  String get backup_unrecognized =>
      'Ce fichier n\'est pas une sauvegarde que l\'app peut restaurer.';

  @override
  String restore_failed(String reason) {
    return 'Impossible de restaurer : $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Sauvegarde restaurée, mais pas envoyée au serveur de synchronisation ($reason). Le serveur garde les anciennes données jusqu\'à la prochaine synchronisation réussie.';
  }

  @override
  String get add_chapters => 'Ajouter des chapitres';

  @override
  String get delete_chapters => 'Supprimer de la bibliothèque ?';

  @override
  String get local_chapters_files_stay =>
      'Les fichiers eux-mêmes ne seront pas supprimés : une nouvelle analyse peut les faire réapparaître.';

  @override
  String get default0 => 'Par défaut';

  @override
  String get total_chapters => 'Nombre de chapitres';

  @override
  String get total_episodes => 'Total des épisodes';

  @override
  String get import_files => 'Fichiers';

  @override
  String get split_epub_chapters => 'Diviser en chapitres';

  @override
  String get split_epub_chapters_description =>
      'Importer chaque chapitre EPUB comme une entrée séparée';

  @override
  String get dont_split_epub_chapters => 'Ne pas découper';

  @override
  String get nothing_read_recently => 'Rien de lu récemment';

  @override
  String get nothing_watched_recently => 'Rien regardé récemment';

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
  String get last_sync => 'Dernière synchro';

  @override
  String get sync_starting => 'Démarrage de la synchronisation…';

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
      'Les données de cet appareil écrasent celles du serveur pour tout ce qu\'il a aussi. Rien n\'est supprimé sur le serveur.';

  @override
  String get sync_button_download => 'Télécharger uniquement';

  @override
  String get sync_button_download_info =>
      'Récupère tout depuis le serveur. Rien n\'est supprimé sur cet appareil.';

  @override
  String get sync_status_not_configured => 'Non connecté';

  @override
  String get sync_status_checking => 'Vérification de la connexion...';

  @override
  String get sync_status_connected => 'Connecté';

  @override
  String get sync_status_unauthorized =>
      'N\'est plus appairé. Appairez de nouveau avec l\'hôte.';

  @override
  String get sync_status_unreachable => 'Serveur inaccessible';

  @override
  String get sync_section_general => 'Général';

  @override
  String get sync_on => 'Activer la synchronisation';

  @override
  String get sync_auto => 'Aussi quand l\'application est ouverte';

  @override
  String get sync_when_info =>
      'Quand la synchronisation est activée, elle a lieu à l\'ouverture de l\'application, quand vous la quittez et quand vous y revenez.';

  @override
  String get sync_auto_off => 'Désactivé';

  @override
  String get sync_auto_5_minutes => 'Toutes les 5 minutes';

  @override
  String get sync_auto_10_minutes => 'Toutes les 10 minutes';

  @override
  String get sync_auto_30_minutes => 'Toutes les 30 minutes';

  @override
  String get sync_auto_1_hour => 'Toutes les heures';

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
  String get tab_bar => 'Barre d\'onglets';

  @override
  String get tab_bar_glass => 'Verre';

  @override
  String get tab_bar_plain => 'Simple';

  @override
  String get tab_bar_small => 'Petite';

  @override
  String get show_updates_badge => 'Afficher un badge sur l\'icône Nouveautés';

  @override
  String get show_updates_badge_description =>
      'Compte les chapitres trouvés depuis votre dernière ouverture des Nouveautés.';

  @override
  String get full_screen_player => 'Utiliser le mode plein écran';

  @override
  String episode_progress(Object n) {
    return 'Progression : $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n épisodes',
      one: '$n épisode',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes manquants',
      one: '$count épisode manquant',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Sources des mangas';

  @override
  String get anime_sources => 'Sources d\'anime';

  @override
  String get novel_sources => 'Sources de romans';

  @override
  String get anime_extensions => 'Extensions d\'anime';

  @override
  String get manga_extensions => 'Extensions des mangas';

  @override
  String get novel_extensions => 'Extensions de romans';

  @override
  String get extension_settings => 'Paramètres de l\'extension';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Roman';

  @override
  String get library_no_category_exist =>
      'Vous n\'avez pas encore de catégories';

  @override
  String get watching => 'En cours';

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
  String get searching_for_updates => 'Recherche de mises à jour…';

  @override
  String get no_new_updates_available => 'Aucune mise à jour disponible';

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
      'Afficher une info-bulle sur l\'onglet Bibliothèque expliquant qu\'un double appui ouvre la recherche globale.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" est déjà dans votre bibliothèque via $source.';
  }

  @override
  String get add_anyway => 'Ajouter quand même';

  @override
  String get extension_detail => 'Détails de l\'extension';

  @override
  String get scale_type => 'Type de mise à l\'échelle';

  @override
  String get scale_type_fit_screen => 'Adapter à l\'écran';

  @override
  String get scale_type_stretch => 'Remplir';

  @override
  String get scale_type_fit_width => 'Adapter à la largeur';

  @override
  String get scale_type_fit_height => 'Adapter à la hauteur';

  @override
  String get scale_type_original_size => 'Taille originale';

  @override
  String get page_preload_amount => 'Pages chargées à l\'avance';

  @override
  String get page_preload_amount_subtitle =>
      'Le nombre de pages à précharger pendant la lecture. De plus grandes valeurs rendront la lecture plus fluide au coût d\'un plus grand cache et d\'une plus grande utilisation de données.';

  @override
  String get image_loading_error => 'L\'image n\'a pas pu être chargée';

  @override
  String get page_error_no_connection => 'Pas de connexion';

  @override
  String get page_error_busy => 'Le serveur est surchargé';

  @override
  String get page_error_not_found => 'Page introuvable';

  @override
  String get add_episodes => 'Ajouter des épisodes';

  @override
  String get video_quality => 'Qualité';

  @override
  String get video_subtitle => 'Sous-titre';

  @override
  String get check_for_extension_updates =>
      'Rechercher des mises à jour d\'extensions';

  @override
  String get auto_extensions_updates => 'Mises à jour auto des extensions';

  @override
  String get check_for_app_updates =>
      'Vérifier les mises à jour de l\'application au démarrage';

  @override
  String get reading_mode => 'Mode de lecture';

  @override
  String get custom_filter => 'Filtre personnalisé';

  @override
  String get background_from_page => 'Selon la page';

  @override
  String get background_from_page_hint =>
      'Les pages prennent la couleur de leurs bords ; les bandes restent noires';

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
  String get cancel_all_for_this_series => 'Tout annuler pour cette série';

  @override
  String get move_to_top => 'Déplacer en haut';

  @override
  String get move_series_to_top => 'Déplacer la série en haut';

  @override
  String get move_to_bottom => 'Déplacer en bas';

  @override
  String get move_series_to_bottom => 'Déplacer la série en bas';

  @override
  String get login => 'Se connecter';

  @override
  String login_into(Object tracker) {
    return 'Se connecter à $tracker';
  }

  @override
  String get email_adress => 'Adresse e-mail';

  @override
  String get wrong_email_or_password => 'E-mail ou mot de passe incorrect';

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
  String get backup_store_unencrypted => 'Enregistrer sans chiffrement';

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
  String get restore_sync_question_title => 'Synchroniser cette restauration ?';

  @override
  String get restore_sync_question_message_replace =>
      'Cet appareil est relié à un serveur de synchronisation. Y envoyer maintenant la bibliothèque restaurée ? Le contenu de la sauvegarde remplace la copie du serveur ; les titres qui n\'y figurent pas restent sur vos autres appareils. Sinon, rien n\'est envoyé.';

  @override
  String get restore_sync_question_message_merge =>
      'Cet appareil est relié à un serveur de synchronisation. Synchroniser maintenant les changements de cette restauration ? Les données plus récentes du serveur et de vos autres appareils sont conservées. Sinon, ils partiront à la prochaine synchronisation.';

  @override
  String get restore_sync_question_skip => 'Pas maintenant';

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
  String get use_page_tap_zones => 'Toucher les côtés pour tourner la page';

  @override
  String get manage_trackers => 'Gérer les suivis';

  @override
  String get restore => 'Restaurer';

  @override
  String get restore_here => 'Restaurer ici';

  @override
  String get save_as => 'Enregistrer sous';

  @override
  String get backups => 'Sauvegardes';

  @override
  String get by_name => 'Par nom';

  @override
  String get chapter_order => 'Ordre des chapitres';

  @override
  String get sort_in_order => 'Dans l\'ordre';

  @override
  String get sort_by_date => 'Par date';

  @override
  String get sort_by_group => 'Par groupe';

  @override
  String get sort_first_to_last => 'Du premier au dernier';

  @override
  String get sort_last_to_first => 'Du dernier au premier';

  @override
  String get sort_oldest_first => 'Plus anciens d\'abord';

  @override
  String get sort_newest_first => 'Plus récents d\'abord';

  @override
  String get sort_a_to_z => 'De A à Z';

  @override
  String get sort_z_to_a => 'De Z à A';

  @override
  String get use_for_all_manga => 'Utiliser pour tous les mangas';

  @override
  String get use_for_all_novels => 'Utiliser pour tous les romans';

  @override
  String get use_for_all_anime => 'Utiliser pour tous les anime';

  @override
  String get default_order_changed => 'Ordre par défaut modifié';

  @override
  String get installed => 'Installé';

  @override
  String get auto_scroll => 'Défilement automatique';

  @override
  String get auto_scroll_continuous_only => 'Uniquement en lecture continue';

  @override
  String get video_audio => 'Audio';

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
  String get default_skip_intro_length => 'Durée par défaut du saut d\'intro';

  @override
  String get default_playback_speed_length => 'Vitesse de lecture par défaut';

  @override
  String get updateProgressAfterReading =>
      'Synchroniser la progression après lecture';

  @override
  String get no_sources_installed => 'Aucune source installée !';

  @override
  String get show_extensions => 'Afficher les extensions';

  @override
  String get skip_back_forward_by => 'Sauts en arrière et en avant';

  @override
  String get skip_back_forward_by_info =>
      'Dans le lecteur, sur l\'écran verrouillé et en lecture à voix haute';

  @override
  String get enable_auto_skip => 'Passer automatiquement';

  @override
  String get aniskip_button_timeout => 'Délai du bouton';

  @override
  String get skip_opening => 'Passer le générique de début';

  @override
  String get skip_ending => 'Passer le générique de fin';

  @override
  String get skip_recap => 'Passer le résumé';

  @override
  String get openings_endings => 'Génériques de début et de fin';

  @override
  String get enable_auto_skip_info =>
      'Désactivé, un bouton Passer s\'affiche à la place.';

  @override
  String get aniskip_info =>
      'AniSkip connaît les minutages de nombreux anime, notés par des spectateurs et trouvés d\'après le titre de la série. Quand il n\'en a pas, ceux de la série sont utilisés : définissez-les pendant le visionnage, dans les paramètres du lecteur.';

  @override
  String get aniskip_about =>
      'Minutages notés par des spectateurs, pour de nombreux anime.';

  @override
  String get aniskip_searching => 'Recherche de cet épisode…';

  @override
  String get aniskip_no_times => 'Aucun minutage pour cet épisode';

  @override
  String get aniskip_no_show => 'Série introuvable';

  @override
  String get aniskip_failed => 'AniSkip est injoignable';

  @override
  String get aniskip_show => 'Série';

  @override
  String get own_skip_times => 'Minutages propres à la série';

  @override
  String get own_skip_times_info => 'Utilisés quand AniSkip n\'en a pas.';

  @override
  String get skip_button_jumps => 'Le bouton Passer avance de';

  @override
  String get skip_part_opening => 'Générique de début';

  @override
  String get skip_part_ending => 'Générique de fin';

  @override
  String get skip_part_recap => 'Résumé';

  @override
  String get skip_starts_at => 'Commence à';

  @override
  String skip_starts_here(String time) {
    return 'Commence ici ($time)';
  }

  @override
  String get skip_ending_too_long =>
      'Non passé : un générique de fin doit durer moins de la moitié de l\'épisode';

  @override
  String get skip_ending_too_long_file =>
      'Non passé : un générique de fin doit durer moins de la moitié du fichier';

  @override
  String get opening_skipped => 'Générique de début passé';

  @override
  String get ending_skipped => 'Générique de fin passé';

  @override
  String get recap_skipped => 'Résumé passé';

  @override
  String get fullscreen => 'Plein écran';

  @override
  String get fullscreen_wayland_info =>
      'Sous Wayland, non appliqué à l\'ouverture : passer la fenêtre en plein écran peut figer l\'application (bug de Flutter).';

  @override
  String get update_library => 'Mettre à jour la bibliothèque';

  @override
  String get update_category => 'Actualiser la catégorie';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · Échecs : $failed',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running =>
      'Une mise à jour de la bibliothèque est déjà en cours';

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
  String get cover_save_failed => 'Impossible d\'enregistrer la couverture';

  @override
  String get cover_share_failed => 'Impossible de partager la couverture';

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
  String get picture_saved_to_photos => 'Image enregistrée dans Photos';

  @override
  String get cover_updated => 'Couverture mise à jour';

  @override
  String get cover_removed => 'Couverture supprimée';

  @override
  String cover_too_large(String size) {
    return 'L\'image de couverture dépasse 5 Mo ($size Mo), elle a donc été ignorée.';
  }

  @override
  String get all => 'Tout';

  @override
  String tv_category_hidden(Object name) {
    return '« $name » masquée · maintenez OK sur « Tout » pour la réafficher';
  }

  @override
  String get tv_no_hidden_categories => 'Aucune catégorie masquée';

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
    return 'Impossible de télécharger la police $name';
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
  String get use_libass => 'Sous-titres stylés (ASS)';

  @override
  String get use_libass_info =>
      'Affiche les sous-titres avec leurs propres polices, couleurs et positions. Désactivé, ils sont tous en texte simple, dans votre style.';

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
      'Saisissez un lien magnet ou l\'URL d\'un fichier torrent';

  @override
  String get torrent_url => 'URL du torrent';

  @override
  String get or => 'OU';

  @override
  String get advanced => 'Avancé';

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
  String get storage => 'Stockage';

  @override
  String get cache_cleared => 'Cache effacé';

  @override
  String get clear_cache => 'Vider le cache';

  @override
  String get backup_source_accounts_info =>
      'Les comptes saisis dans les réglages d\'une source ne sont enregistrés que si la sauvegarde a un mot de passe';

  @override
  String get backup_keys_and_sign_ins => 'Clés et connexions';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Trackers, cookies et clés de traduction, d\'IA et de voix';

  @override
  String get backup_keys_locked_note =>
      'Le fichier est protégé par un mot de passe. Personne ne peut l\'ouvrir sans lui.';

  @override
  String get backup_lock_title => 'Protéger cette sauvegarde';

  @override
  String get backup_lock_info =>
      'Personne ne peut ouvrir le fichier sans ce mot de passe, pas même pour récupérer votre bibliothèque. Conservez-le en lieu sûr.';

  @override
  String get backup_use_saved_password =>
      'Utiliser mon mot de passe de sauvegarde';

  @override
  String get backup_creating => 'Création de la sauvegarde…';

  @override
  String get backup_opening => 'Ouverture de la sauvegarde…';

  @override
  String get backup_locked_keys_info =>
      'Cette sauvegarde contient des clés et des connexions. Saisissez le mot de passe qui la protège.';

  @override
  String get backup_damaged =>
      'Ce fichier de sauvegarde est endommagé ou incomplet.';

  @override
  String get backup_holds => 'Cette sauvegarde contient :';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connexions',
      one: '$count connexion',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clés',
      one: '$count clé',
    );
    return '$_temp0';
  }

  @override
  String backup_cookie_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cookies de $count sites',
      one: 'Cookies de $count site',
    );
    return '$_temp0';
  }

  @override
  String backup_list_line(String what, String names) {
    return '$what : $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les cookies de $count sites',
      one: 'les cookies de $count site',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Cet appareil en a d\'autres pour : $names.';
  }

  @override
  String get backup_keep_device => 'Garder ceux de l\'appareil';

  @override
  String get backup_use_file => 'Prendre ceux de la sauvegarde';

  @override
  String get backup_came_along => 'Restauré :';

  @override
  String get backup_nothing_came =>
      'Aucune connexion ni clé n\'a été modifiée.';

  @override
  String get backup_by_hand =>
      'Reste à faire à la main : associer de nouveau la synchronisation si vous l\'utilisez ; télécharger ou importer de nouveau vos chapitres, épisodes et livres ; et régler le lecteur de livres, dont chaque appareil garde ses propres paramètres.';

  @override
  String get backup_keys_not_saved =>
      'Certaines clés ou connexions n\'ont pas pu être enregistrées sur cet appareil. Saisissez-les de nouveau dans les Paramètres.';

  @override
  String get backup_password_missing =>
      'le mot de passe manque sur cet appareil. Définissez-le de nouveau dans « Sauvegarde et synchronisation ».';

  @override
  String get create => 'Créer';

  @override
  String get downloads_are_limited_to_wifi =>
      'Les téléchargements sont limités au Wi-Fi uniquement';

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
  String get url_cannot_be_empty => 'L\'URL ne peut pas être vide';

  @override
  String get repo_url => 'URL du dépôt';

  @override
  String get invalid_url_format => 'Format d\'URL invalide';

  @override
  String get repo_url_hint => 'L\'index d\'un dépôt ou l\'adresse de son site';

  @override
  String get invalid_repo_source => 'Source non valide : supprimez-la';

  @override
  String get clear_all_sources => 'Effacer toutes les sources';

  @override
  String get clear_all_sources_msg =>
      'Cela effacera complètement toutes les sources de l\'application.';

  @override
  String get clear_all_sources_confirm =>
      'Ceci efface toutes les sources, y compris les extensions installées et celles écrites dans l\'éditeur de code. Cette action est irréversible. Continuer ?';

  @override
  String get sources_cleared => 'Sources effacées !';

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
  String get chapter_has_no_text => 'Ce chapitre n\'a pas de texte.';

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
  String get adding_repo => 'Ajout du dépôt...';

  @override
  String get repo_unreachable => 'Dépôt injoignable. Vérifiez votre connexion.';

  @override
  String get end_of_chapter => 'Fin du chapitre';

  @override
  String get chapter_completed => 'Chapitre terminé';

  @override
  String get continue_to_next_chapter =>
      'Continuez pour lire le chapitre suivant';

  @override
  String get no_next_chapter => 'Pas de prochain chapitre';

  @override
  String get nothing_to_resume => 'Rien à reprendre pour l\'instant';

  @override
  String get you_have_finished_reading => 'Vous avez terminé la lecture';

  @override
  String get return_to_the_list_of_chapters =>
      'Retournez à la liste des chapitres';

  @override
  String get read_next => 'À lire ensuite';

  @override
  String get watch_next => 'À voir ensuite';

  @override
  String count_left(int count) {
    return 'Restants : $count';
  }

  @override
  String percent_left(int percent) {
    return 'Reste $percent %';
  }

  @override
  String n_downloaded(int count) {
    return 'Téléchargés : $count';
  }

  @override
  String n_unread(int count) {
    return 'Non lus : $count';
  }

  @override
  String n_unwatched(int count) {
    return 'Non vus : $count';
  }

  @override
  String get hwdec => 'Décodeur matériel';

  @override
  String get enable_hardware_accel => 'Accélération matérielle';

  @override
  String get enable_hardware_accel_info =>
      'Changez-le si les vidéos saccadent, ont des défauts ou font planter l\'app';

  @override
  String get track_library_navigate => 'Voir dans la bibliothèque';

  @override
  String get track_library_add_confirm =>
      'Ajouter ce titre à votre bibliothèque ?';

  @override
  String get tracker_not_signed_in =>
      'Non connecté. Connectez-vous dans Paramètres > Suivi.';

  @override
  String tracker_linked(String tracker) {
    return 'Lié à $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Marquer $range comme lus';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Marquer $range comme vus';
  }

  @override
  String get tracker_unlink => 'Dissocier';

  @override
  String get tracker_not_on_list => 'Pas dans votre liste';

  @override
  String get tracker_checking => 'Vérification de votre liste…';

  @override
  String get tracker_check_failed => 'Impossible de vérifier votre liste';

  @override
  String tracker_add_as(String tracker) {
    return 'Ajouter à $tracker comme';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Vous en êtes à l\'épisode $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Vous en êtes au chapitre $number';
  }

  @override
  String get tracker_is_this_it => 'Est-ce le bon ?';

  @override
  String get tracker_link_it => 'Oui, lier';

  @override
  String get tracker_search_another => 'En chercher un autre';

  @override
  String get tracker_finished => 'Terminé';

  @override
  String get format_ona => 'Série web';

  @override
  String get format_movie => 'Film';

  @override
  String get format_tv => 'Série TV';

  @override
  String get format_special => 'Épisode spécial';

  @override
  String get format_music => 'Clip musical';

  @override
  String get format_one_shot => 'One shot';

  @override
  String get format_light_novel => 'Light novel';

  @override
  String get tracker_airing => 'En cours de diffusion';

  @override
  String get tracker_not_out => 'Pas encore sorti';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired épisodes sur $count';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Ouvrir sur $tracker';
  }

  @override
  String get tracker_stop_info => 'Votre liste sur le site reste telle quelle';

  @override
  String get tracker_remove_from_list => 'Retirer de ma liste';

  @override
  String get tracker_remove_info =>
      'Supprime sur le site le statut, la note et les dates';

  @override
  String tracker_removed(String tracker) {
    return 'Retiré de votre liste $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Impossible de le retirer de votre liste $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Suivi sur $tracker arrêté';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'La saison $number a sa propre entrée sur $tracker';
  }

  @override
  String get tracker_link => 'Lier';

  @override
  String tracker_link_season(int number) {
    return 'Lier la saison $number';
  }

  @override
  String get tracker_link_all => 'Oui, tout lier';

  @override
  String get tracker_link_all_seasons => 'Lier toutes les saisons';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'Les saisons sur $tracker ne correspondent pas aux épisodes présents ici';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries fiches',
      one: '1 fiche',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes épisodes',
      one: '1 épisode',
    );
    return '$tracker · $_temp0, $_temp1';
  }

  @override
  String tracker_your_number_of(int here, int number, String season) {
    return 'Votre $here est le numéro $number de $season';
  }

  @override
  String tracker_your_number(int here, int number) {
    return 'Votre $here est le numéro $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marquer les $count précédentes comme terminées',
      one: 'Marquer la précédente comme terminée',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Vous avez regardé jusqu\'au $number ici';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres saisons',
      one: '1 autre saison',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first à $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Commence à l\'épisode $number';
  }

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saisons suivantes',
      one: '1 saison suivante',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saisons précédentes',
      one: '1 saison précédente',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Séries et films';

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
      'Les boutons personnalisés ne fonctionnent que si cette option est activée. Touchez pour ouvrir Avancé.';

  @override
  String get mpv_info => 'Supporte les scripts .js sous mpv/scripts/';

  @override
  String get mpv_redownload => 'Restaurer les fichiers mpv';

  @override
  String get mpv_redownload_info =>
      'Remplace les anciens fichiers de configuration par des neufs';

  @override
  String get mpv_download =>
      'mpv a besoin de ses fichiers de configuration. Les ajouter maintenant ?';

  @override
  String get mpv_reset_message =>
      'Ceci remplace mpv.conf, input.conf, les shaders et les scripts par ceux fournis avec l\'app. Vos modifications seront perdues.';

  @override
  String get mpv_config_ready => 'Les fichiers de configuration mpv sont prêts';

  @override
  String get mpv_config_folder_failed =>
      'Impossible d\'ouvrir le dossier mpv. Vérifiez que l\'app a accès au stockage.';

  @override
  String get custom_buttons => 'Boutons personnalisés';

  @override
  String get custom_buttons_info =>
      'Exécutez du code Lua avec des boutons personnalisés. N\'ajoutez que du code de confiance';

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
  String get custom_buttons_js_code => 'Code Lua';

  @override
  String get custom_buttons_js_code_req => 'Code Lua requis';

  @override
  String get custom_buttons_js_code_long => 'Code Lua (à l\'appui long)';

  @override
  String get custom_buttons_startup => 'Code Lua (au démarrage)';

  @override
  String get custom_buttons_add_warning =>
      'Ce bouton exécute le code Lua ci-dessous dans le lecteur vidéo, qui peut accéder à vos fichiers et lancer des programmes. Ne l\'ajoutez que si vous faites confiance à la source de ce lien.';

  @override
  String get enable_gpu_next => 'Activer gpu-next (Android uniquement)';

  @override
  String get enable_gpu_next_info => 'Un nouveau moteur de rendu vidéo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Aucun';

  @override
  String get use_yuv420p => 'Utiliser le format de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Peut corriger les écrans noirs sur certains codecs vidéo, peut également améliorer les performances au détriment de la qualité';

  @override
  String get audio_preferred_languages => 'Langues préférées';

  @override
  String get audio_preferred_languages_info =>
      'Langues audio à choisir par défaut pour une vidéo à plusieurs pistes audio. Les codes de deux ou trois lettres fonctionnent (par exemple en, de, fr). Séparez-les par des virgules.';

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
  String get audio_channels_auto_safe => 'Auto (sûr)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Stéréo';

  @override
  String get audio_channels_reverse_stereo => 'Stéréo inversée';

  @override
  String get volume_boost_cap => 'Limite d\'amplification du volume';

  @override
  String get subtitle_delay => 'Délai';

  @override
  String get subtitle_timing => 'Synchronisation des sous-titres';

  @override
  String get timing => 'Synchronisation';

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
  String get stats_toggle => 'Afficher/masquer les statistiques';

  @override
  String stats_page(int page) {
    return 'Page de statistiques $page';
  }

  @override
  String get clear_shaders => 'Retirer les shaders';

  @override
  String get video_fit => 'Ajustement';

  @override
  String get calendar_info =>
      'Les dates viennent de la source ou d\'AniList. Quand elles n\'en donnent pas, la date est estimée d\'après les sorties précédentes.';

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
  String get watch_order_incomplete => 'Il manque peut-être des titres';

  @override
  String watch_order_season(int number) {
    return 'Saison $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Épisode $number';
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
      'Cela supprimera les dossiers locaux et les archives de votre bibliothèque. Les titres des dossiers gardent leur progression de lecture et la prochaine analyse ne les rajoute pas. Les titres importés sont supprimés avec les copies de leurs fichiers conservées par l\'application ; les fichiers de vos dossiers sont conservés.';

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
      'Vérification Cloudflare. Ajoutez une URL de contournement dans Paramètres > Sources.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Jeton $tracker expiré';
  }

  @override
  String get video_list_empty => 'La liste des vidéos est vide';

  @override
  String get video_ended_early => 'La vidéo s\'est arrêtée avant la fin';

  @override
  String get show_controls => 'Afficher les commandes';

  @override
  String get hide_controls => 'Masquer les commandes';

  @override
  String could_not_launch_url(Object url) {
    return 'Impossible d\'ouvrir $url';
  }

  @override
  String get text_align => 'Alignement du texte';

  @override
  String get text_align_left => 'Aligner à gauche';

  @override
  String get text_align_center => 'Centrer';

  @override
  String get text_align_right => 'Aligner à droite';

  @override
  String get text_align_justify => 'Justifier';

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
  String get remember_player_volume => 'Retenir le volume';

  @override
  String get picture_in_picture => 'Image dans l\'image';

  @override
  String get pip_on_leave => 'Image dans l\'image en quittant l\'app';

  @override
  String get pip_on_leave_info =>
      'Quand vous revenez à l\'écran d\'accueil, la vidéo continue dans une petite fenêtre.';

  @override
  String get keep_audio_in_background => 'Continuer le son en arrière-plan';

  @override
  String get keep_audio_in_background_info =>
      'Quand vous verrouillez le téléphone ou quittez l\'app sans image dans l\'image, le son continue et se contrôle depuis l\'écran verrouillé. Désactivé, la vidéo reste en pause jusqu\'à votre retour.';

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
  String get auth_unlock_msg => 'Authentifiez-vous pour déverrouiller Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi est verrouillé';

  @override
  String get authenticating => 'Authentification en cours...';

  @override
  String get lock => 'Verrouiller';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get reader_locked_hint =>
      'Écran verrouillé. Maintenez le doigt, puis touchez le cadenas pour déverrouiller.';

  @override
  String get security => 'Sécurité';

  @override
  String get auth_to_change_security_setting =>
      'Authentifiez-vous pour modifier les paramètres de sécurité';

  @override
  String get auth_locked_out =>
      'Trop de tentatives. Patientez un instant, ou déverrouillez d\'abord votre appareil avec son code.';

  @override
  String get auth_failed => 'Impossible de vérifier votre identité. Réessayez.';

  @override
  String get app_lock => 'Verrouillage de l\'application';

  @override
  String get app_lock_delay => 'Verrouiller après';

  @override
  String get app_lock_delay_immediately => 'En quittant l\'app';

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
  String get background_casting => 'Cast vers un téléviseur';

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
      'Demande le déverrouillage à l\'ouverture de l\'app, et au retour après le délai choisi.';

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
  String get nav_layout_default => 'Par défaut';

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
    return '$count j';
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
  String get read_percentage => 'Pourcentage lu';

  @override
  String get watched_percentage => 'Pourcentage vu';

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
      'Téléchargez le lot du serveur proxy avant d\'utiliser les extensions Mihon. Il contient le JRE et le JAR du serveur d\'extensions.';

  @override
  String get checking_files => 'Vérification des fichiers';

  @override
  String get files_installed => 'Fichiers installés';

  @override
  String get files_missing => 'Fichiers manquants';

  @override
  String get update_files => 'Mettre à jour les fichiers';

  @override
  String get up_to_date => 'À jour';

  @override
  String get detect_files_in_selected_folder =>
      'Détecter les fichiers du dossier choisi';

  @override
  String get preparing_download => 'Préparation du téléchargement…';

  @override
  String get install_location => 'Emplacement d\'installation';

  @override
  String get jre_executable => 'Exécutable JRE';

  @override
  String get extension_server_jar => 'JAR du serveur d\'extensions';

  @override
  String get installed_version => 'Version installée';

  @override
  String get latest_version => 'Dernière version';

  @override
  String get set_proxy_address => 'Définir l\'adresse du proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'Aucune nouvelle version du serveur proxy disponible.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Impossible de vérifier les mises à jour du serveur proxy.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'Le lot téléchargé ne contient pas les fichiers attendus.';

  @override
  String get extension_server_files_ready =>
      'Les fichiers du serveur d\'extensions sont prêts.';

  @override
  String get select_extension_server_folder =>
      'Choisir le dossier du serveur d\'extensions';

  @override
  String get selected_folder_does_not_exist =>
      'Le dossier choisi n\'existe pas.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Aucun fichier du serveur d\'extensions dans le dossier choisi.';

  @override
  String get extension_server_files_linked =>
      'Les fichiers du serveur d\'extensions ont été associés.';

  @override
  String get extension_server_action_failed =>
      'Cela n\'a pas marché. Vérifiez votre connexion et que le dossier est accessible en écriture, puis réessayez.';

  @override
  String get proxy_server_ip_hint =>
      'IP du serveur (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Non configuré';

  @override
  String get stop => 'Arrêter';

  @override
  String get webview => 'Vue web';

  @override
  String get website => 'Site web';

  @override
  String get sort_and_display => 'Tri et affichage';

  @override
  String get groups => 'Groupes';

  @override
  String go_to_number(String number) {
    return 'Aller au n° $number';
  }

  @override
  String get read_more => 'Plus';

  @override
  String get read_less => 'Moins';

  @override
  String get tts => 'Synthèse vocale';

  @override
  String get tts_speed => 'Vitesse';

  @override
  String get tts_pitch => 'Tonalité';

  @override
  String get tts_read_on => 'Poursuivre au chapitre suivant';

  @override
  String get tts_language => 'Langue';

  @override
  String get tts_stop => 'Arrêter';

  @override
  String get tts_play => 'Lecture';

  @override
  String get tts_pause => 'Pause';

  @override
  String get tts_previous => 'Phrase précédente';

  @override
  String get tts_next => 'Phrase suivante';

  @override
  String tts_error(String message) {
    return 'Échec de la lecture à voix haute : $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Paragraphe $current sur $total';
  }

  @override
  String get tts_default => 'Par défaut';

  @override
  String get tts_azure => 'Voix Azure';

  @override
  String get tts_azure_about =>
      'Des voix naturelles, comme Ava, Andrew, 晓晓 et 云希, avec votre propre clé gratuite';

  @override
  String get tts_azure_key => 'Clé vocale';

  @override
  String get tts_azure_region => 'Région';

  @override
  String get tts_azure_check => 'Vérifier';

  @override
  String tts_azure_ok(int count) {
    return 'La clé fonctionne : $count voix disponibles.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Ce mois-ci : $used caractères gratuits sur 500 000';
  }

  @override
  String get tts_azure_help =>
      'Créez une ressource Speech sur le portail Azure ; son niveau gratuit F0 couvre 500 000 caractères par mois.';

  @override
  String tts_azure_fallback(String message) {
    return 'La voix Azure est indisponible, celle du système prend le relais : $message';
  }

  @override
  String get azure_fail_key =>
      'Azure Speech a refusé la clé. Vérifiez la clé et la région.';

  @override
  String get azure_fail_refused =>
      'Azure Speech a refusé la demande : la clé, la région ou les caractères gratuits du mois.';

  @override
  String get azure_fail_limit =>
      'Quota ou limite de débit d\'Azure Speech atteint.';

  @override
  String get azure_fail_voice =>
      'Azure Speech n\'a pas accepté la demande ; vérifiez que la voix existe dans cette région.';

  @override
  String get azure_fail_timeout => 'Azure Speech n\'a pas répondu à temps.';

  @override
  String get azure_fail_network =>
      'Impossible de joindre Azure Speech. Vérifiez la connexion et la région.';

  @override
  String azure_fail_other(String reason) {
    return 'Échec d\'Azure Speech : $reason';
  }

  @override
  String get azure_fail_list => 'Azure Speech a envoyé une liste illisible.';

  @override
  String get azure_fail_no_audio => 'Azure Speech n\'a envoyé aucun son.';

  @override
  String get azure_fail_key_removed => 'La clé Azure Speech a été supprimée.';

  @override
  String get tts_fail_refused => 'Le système n\'a pas accepté le texte.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Impossible d\'enregistrer le son : $reason';
  }

  @override
  String get tts_fail_read_audio => 'Le fichier son est illisible.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Impossible de lire le son : $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Aucune image dans le dossier : $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Aucune image dans l\'archive : $path';
  }

  @override
  String get book_not_a_book => 'Ce fichier n\'est pas un livre';

  @override
  String get book_no_package => 'Document de package manquant';

  @override
  String book_part_unreadable(String part) {
    return '$part est illisible';
  }

  @override
  String image_not_loaded(String name) {
    return 'Image non chargée : $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Pas de zoom arrière en bandes';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Double-tap pour zoomer Webtoon';

  @override
  String get navigate_to_pan => 'Parcourir la page zoomée avant de tourner';

  @override
  String get navigate_to_pan_subtitle =>
      'Tourner la page fait d\'abord défiler la page zoomée';

  @override
  String get split_wide_pages => 'Découper les pages doubles';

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
  String get tapping_inversion => 'Inversion des zones tactiles';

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
  String get show_navigation_overlay_on_start =>
      'Montrer les zones tactiles au démarrage';

  @override
  String get reader_hide_threshold => 'Défilement qui masque les commandes';

  @override
  String get reader_hide_threshold_highest => 'Très court (5 px)';

  @override
  String get reader_hide_threshold_high => 'Court (13 px)';

  @override
  String get reader_hide_threshold_low => 'Long (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Très long (47 px)';

  @override
  String get error_no_pages_available => 'Erreur : aucune page disponible';

  @override
  String get app_ui_scale => 'Taille du texte';

  @override
  String get app_ui_scale_subtitle =>
      'Agrandit ou réduit le texte, les boutons et les icônes.';

  @override
  String get allow_concurrent_downloads =>
      'Autoriser les téléchargements simultanés';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Télécharger depuis plusieurs sources à la fois. Chaque source ne donne toujours qu\'un chapitre à la fois.';

  @override
  String get download_delay => 'Délai de téléchargement';

  @override
  String get download_delay_subtitle =>
      'Désactivé. Ajoutez une attente de durée un peu aléatoire entre les chapitres pour ménager les sources.';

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
  String get failed_offline => 'Aucune connexion Internet';

  @override
  String get failed_offline_advice =>
      'Le chargement reprendra tout seul une fois la connexion rétablie.';

  @override
  String failed_not_answering(String name) {
    return '$name ne répond pas';
  }

  @override
  String get failed_not_answering_advice =>
      'Le site est peut-être momentanément indisponible. Tout va bien sur cet appareil.';

  @override
  String get startup_failed => 'Tabiyomi n\'a pas pu terminer son démarrage';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources sans résultat',
      one: '$count source sans résultat',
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
      'Ajoute les nouvelles séries et met à jour celles qui correspondent. Rien n\'est retiré de votre bibliothèque actuelle, et vos paramètres et extensions restent tels quels.';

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
    return 'Bibliothèque remplacée par celle de la sauvegarde. Séries : $count.';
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
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters nouveaux chapitres seront ajoutés',
      one: '$newChapters nouveau chapitre sera ajouté',
    );
    return 'Nouvelles séries : $newSeries, séries existantes à mettre à jour : $updatedSeries, et $_temp0. Rien de ce qui est déjà dans votre bibliothèque ne sera supprimé.';
  }

  @override
  String get import_summary_confirm => 'Importer';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels romans',
      one: '$novels roman',
    );
    return 'Mangas : $manga, anime : $anime, $_temp0 dans cette sauvegarde.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livres locaux',
      one: '$count livre local',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livres locaux',
      one: '$count livre local',
    );
    return '$_temp0 ; dossiers non configurés ici : $folders.';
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
      other: '$newChapters nouveaux chapitres ajoutés',
      one: '$newChapters nouveau chapitre ajouté',
    );
    return 'Séries importées : $newSeries, mises à jour : $updatedSeries, $_temp0.';
  }

  @override
  String get roll_back => 'Restaurer l\'état précédent';

  @override
  String get roll_back_confirm_message =>
      'Cela restaure votre bibliothèque à l\'instantané de sécurité pris juste avant cette modification, annulant tout ce qui vient d\'être fait.';

  @override
  String get restore_without_safety_copy_title => 'Aucune copie de sécurité';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Votre bibliothèque actuelle n\'a pas pu être enregistrée ($reason), cette restauration ne pourra donc pas être annulée. Restaurer quand même ?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restaurer quand même';

  @override
  String get roll_back_done =>
      'Retour effectué à l\'instantané précédant la modification.';

  @override
  String get roll_back_undo_description => 'Avant le retour en arrière';

  @override
  String get restoring_backup => 'Restauration de votre bibliothèque…';

  @override
  String get roll_back_last_change => 'Annuler la dernière modification';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantané : $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Modifications récentes à restaurer : $count';
  }

  @override
  String get delete_source_title => 'Supprimer une source et ses titres';

  @override
  String get delete_source_subtitle =>
      'Choisissez une source et retirez tous ses titres de votre bibliothèque, avec leurs chapitres, téléchargements, historique et suivi.';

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
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount chapitres',
      one: '$chapterCount chapitre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entrées d\'historique',
      one: '$historyCount entrée d\'historique',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entrées de nouveautés',
      one: '$updateCount entrée de nouveautés',
    );
    return 'Ceci supprime définitivement $mangaCount titres, $_temp0, $_temp1 et $_temp2. Les liens de suivi sont conservés. Seul un retour en arrière permet d\'annuler.';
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
      other: '$chapterCount épisodes',
      one: '$chapterCount épisode',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entrées d\'historique',
      one: '$historyCount entrée d\'historique',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entrées de nouveautés',
      one: '$updateCount entrée de nouveautés',
    );
    return 'Ceci supprime définitivement $mangaCount titres, $_temp0, $_temp1 et $_temp2. Les liens de suivi sont conservés. Seul un retour en arrière permet d\'annuler.';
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
    return '$mangaCount titres supprimés de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Impossible de supprimer la source : $reason';
  }

  @override
  String get merge_manga_title => 'Fusionner les titres en double';

  @override
  String get merge_manga_subtitle =>
      'Trouve les titres de même nom sous une même source, comme après la fusion de deux sources, et les réunit en un seul.';

  @override
  String get merge_manga_none_found => 'Aucun doublon probable trouvé.';

  @override
  String get merge_manga_pick_title => 'Doublons possibles';

  @override
  String get merge_manga_choose_primary_title =>
      'Dans lequel les autres doivent-ils être fusionnés ?';

  @override
  String get merge_manga_choose_primary_message =>
      'Les autres sont fondus dans celui que vous choisissez.';

  @override
  String get merge_manga_button => 'Fusionner';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres en double fusionnés dans $mangaName.',
      one: '$count titre en double fusionné dans $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Impossible de fusionner les titres : $reason';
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
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters épisodes trouvés dans les autres entrées. $duplicateChapters sont des doublons et seront ignorés (en gardant la copie avec progression de visionnage) ; $keptChapters seront ajoutés. $duplicateTracks lien(s) de suivi en double seront également ignorés.';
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
  String get error_cause_browser_check =>
      'La source est protégée par Cloudflare et la vérification a échoué. Ouvrir une fois la source dans le navigateur intégré suffit généralement.';

  @override
  String get error_cause_network =>
      'L\'application n\'a pas pu accéder au réseau, ou la source était injoignable.';

  @override
  String get error_cause_timeout =>
      'Une demande a mis trop de temps à recevoir une réponse.';

  @override
  String get error_cause_certificate =>
      'La connexion sécurisée à la source n\'a pas pu être établie.';

  @override
  String get error_cause_nested_write =>
      'Une écriture dans la base de données s\'est exécutée à l\'intérieur d\'une autre. C\'est un bug de l\'application, vous n\'y êtes pour rien.';

  @override
  String get error_cause_database =>
      'La base de données a rejeté une opération.';

  @override
  String get error_cause_file =>
      'Un fichier n\'a pas pu être lu ou écrit, souvent à cause d\'une autorisation de stockage.';

  @override
  String get error_cause_image =>
      'Une image n\'a pas pu être chargée. La source exige peut-être des en-têtes que l\'extension n\'envoie pas, ou le lien a expiré.';

  @override
  String get error_cause_unsupported =>
      'Une fonction demandée par l\'application n\'est pas implémentée sur cette plateforme.';

  @override
  String get error_cause_assumption =>
      'L\'application s\'attendait à trouver un élément qui n\'était pas là. C\'est un bug de l\'application.';

  @override
  String get error_reports_report => 'Signaler sur GitHub';

  @override
  String get error_reports_banner_action => 'Voir';

  @override
  String get error_reports_copy => 'Copier';

  @override
  String get error_reports_copied => 'Copié dans le presse-papiers';

  @override
  String get clear => 'Effacer';

  @override
  String get error_reports_extension_failure =>
      'Ceci provient d\'une extension et non de Tabiyomi. Les extensions sont développées et maintenues par les gestionnaires du dépôt depuis lequel vous avez installé cette source, la correction doit donc y être apportée. Le nom de la source et ce que vous ouvriez sont des détails utiles à leur fournir.';

  @override
  String get error_reports_already_reported => 'Déjà signalé';

  @override
  String get error_reports_expected_failure =>
      'Ceci est généralement dû à la source ou au réseau plutôt qu\'à l\'application : un lien expiré, un serveur indisponible ou une coupure de connexion. À ne signaler que si le problème persiste sur une source qui fonctionne par ailleurs.';

  @override
  String get share_unavailable_copied =>
      'Le partage n\'est pas disponible sur cette plateforme, le lien a donc été copié dans le presse-papiers.';

  @override
  String get onboarding_title => 'Bienvenue sur Tabiyomi';

  @override
  String get onboarding_language_title => 'Choisissez votre langue';

  @override
  String get onboarding_language_body =>
      'Tabiyomi s\'affiche dans cette langue. Vous pourrez la changer plus tard dans Apparence.';

  @override
  String get onboarding_libraries_body =>
      'Choisissez ce que vous lisez et regardez. Les éléments que vous laissez de côté n\'apparaîtront pas dans la barre de navigation, vous pourrez modifier cela plus tard dans Apparence.';

  @override
  String get onboarding_next => 'Suivant';

  @override
  String get onboarding_restore => 'Restaurer une sauvegarde';

  @override
  String get onboarding_pair => 'Appairer avec un autre appareil';

  @override
  String get onboarding_coming_from =>
      'Vous utilisez déjà Tabiyomi, Mangayomi ou Mihon ?';

  @override
  String get onboarding_open_files => 'Ouvrir des fichiers';

  @override
  String get onboarding_local_folder => 'Ajouter un dossier';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers déjà configurés',
      one: '$count dossier déjà configuré',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime et romans fonctionnent tous. Chaque titre est placé dans la bonne bibliothèque selon son contenu.';

  @override
  String get onboarding_local_scanning => 'Analyse du dossier en cours';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres trouvés',
      one: '$count titre trouvé',
    );
    return '$_temp0';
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
      'Tabiyomi n\'a aucune source propre. Ajoutez un dépôt par son adresse, ou ouvrez des fichiers que vous avez.';

  @override
  String get onboarding_add => 'Ajouter un dépôt';

  @override
  String get onboarding_skip => 'Ignorer pour l\'instant';

  @override
  String get onboarding_continue => 'Continuer';

  @override
  String get onboarding_later =>
      'Vous pourrez en ajouter un plus tard dans les Paramètres, sous Sources.';

  @override
  String get onboarding_replay => 'Afficher l\'écran de bienvenue';

  @override
  String get onboarding_replay_subtitle =>
      'Ouvre à nouveau l\'écran du premier lancement, celui sur lequel démarre une nouvelle installation.';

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
      one: '$count source',
    );
    return 'Vous avez $_temp0 pour ceci, mais la recherche ne porte que sur les sources épinglées.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Épinglez-en une, ou désactivez « N\'inclure que les sources épinglées » dans Paramètres > Sources.';

  @override
  String get global_search_all_nsfw =>
      'Toutes les sources dont vous disposez pour ceci sont marquées NSFW et sont masquées.';

  @override
  String get global_search_all_nsfw_hint =>
      'Activez les sources NSFW dans Paramètres > Sources pour les inclure dans la recherche.';

  @override
  String get related_titles => 'Titres associés';

  @override
  String get related_none =>
      'Aucun titre associé n\'a été trouvé pour cette œuvre.';

  @override
  String get related_in_order => 'Dans l\'ordre';

  @override
  String get related_same_story => 'La même histoire';

  @override
  String get related_if_you_like => 'Si vous aimez ce titre';

  @override
  String get related_you_are_here => 'vous êtes ici';

  @override
  String get related_in_your_library => 'dans votre bibliothèque';

  @override
  String get related_seen => 'vu';

  @override
  String get related_read => 'lu';

  @override
  String related_n_seen(int count) {
    return 'vus : $count';
  }

  @override
  String related_n_read(int count) {
    return 'lus : $count';
  }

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
      'Les mises à jour automatiques et les vérifications en arrière-plan attendent le Wi-Fi.';

  @override
  String get library_update_restrictions => 'Ignorer lors des mises à jour';

  @override
  String get library_update_skip_ended =>
      'Terminées, avec tous les épisodes ou chapitres ici';

  @override
  String get library_update_skip_unread => 'Séries avec des chapitres non lus';

  @override
  String get library_update_skip_not_started => 'Séries non commencées';

  @override
  String get library_update_restrictions_subtitle =>
      'S\'applique à chaque mise à jour. Les catégories réglées pour ignorer les mises à jour sont aussi exclues quand toute la bibliothèque est mise à jour. Un titre terminé est tout de même vérifié une fois par mois.';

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
  String get speed_slider => 'Curseur de vitesse';

  @override
  String get speed_step => 'Pas';

  @override
  String get speed_slowest => 'La plus lente';

  @override
  String get speed_fastest => 'La plus rapide';

  @override
  String get player_sleep => 'Minuteur';

  @override
  String sound_chapter_of(int current, int total) {
    return 'chapitre $current sur $total';
  }

  @override
  String get sound_position => 'Position';

  @override
  String sound_left_in_book(String time) {
    return 'Encore $time dans le livre';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Encore $time dans ce fichier';
  }

  @override
  String get more_settings => 'Plus de réglages';

  @override
  String get subtitle_look => 'Apparence des sous-titres';

  @override
  String get player_skip => 'Passer';

  @override
  String get player_full => 'Plein écran';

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
  String get share_backup_file => 'Partager le fichier de sauvegarde Tabiyomi';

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
      'Adresse https d\'un serveur DNS-over-HTTPS, par exemple https://example.com/dns-query';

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
  String get mark_previous_as_seen => 'Marquer les précédents comme vus';

  @override
  String get mark_all_as_seen => 'Tout marquer comme vu';

  @override
  String get marked_as_unread => 'Marqué comme non lu';

  @override
  String get marked_as_seen => 'Marqué comme vu';

  @override
  String get marked_as_unseen => 'Marqué comme non vu';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres marqués comme vus',
      one: '$count titre marqué comme vu',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres marqués comme non vus',
      one: '$count titre marqué comme non vu',
    );
    return '$_temp0';
  }

  @override
  String delete_downloads_question(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer ces $count téléchargements ?',
      one: 'Supprimer ce téléchargement ?',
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
  String get unpin => 'Désépingler';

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
  String get repository_not_answering => 'ne répond pas';

  @override
  String get repositories_note =>
      'Une seule adresse suffit : tout ce qu\'elle propose pour les mangas, les anime et les romans apparaît dans Explorer.';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour',
      one: '$count mise à jour',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Afficher';

  @override
  String get set_as_default => 'Définir par défaut';

  @override
  String get change_display_mode => 'Changer le mode d\'affichage';

  @override
  String get back_to_results => 'Retour aux résultats';

  @override
  String get activity => 'Activité';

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
  String get current_episode => 'Épisode en cours';

  @override
  String get series => 'Séries';

  @override
  String get chapters_read => 'Chapitres lus';

  @override
  String get read_or_seen => 'Lus ou vus';

  @override
  String get time_spent => 'Temps passé';

  @override
  String get search_settings => 'Chercher un réglage';

  @override
  String reading_mode_for(String name) {
    return 'Sens de lecture pour $name';
  }

  @override
  String get use_default => 'Utiliser la valeur par défaut';

  @override
  String default_manga_is(String name) {
    return 'Par défaut pour les mangas : $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Par défaut pour les bandes longues : $name';
  }

  @override
  String get set_default_manga => 'Par défaut pour les mangas';

  @override
  String get set_default_strip => 'Par défaut pour les bandes longues';

  @override
  String get is_default_manga => 'C\'est le réglage par défaut pour les mangas';

  @override
  String get is_default_strip =>
      'C\'est le réglage par défaut pour les bandes longues';

  @override
  String get reading_mode_manga => 'Mode de lecture des mangas';

  @override
  String get reading_mode_strips => 'Mode de lecture des bandes longues';

  @override
  String get reading_mode_strips_info =>
      'Pour les webtoons, manhwas et autres titres aux pages très hautes';

  @override
  String get page_options => 'Options de la page';

  @override
  String get page_layout => 'Mise en page et zoom';

  @override
  String get all_reader_settings => 'Tous les réglages du lecteur';

  @override
  String get undo => 'Annuler';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retirés de l\'historique',
      one: 'Retiré de l\'historique',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Voir';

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
      'Trouvez une série dans Explorer et ajoutez-la à votre bibliothèque.';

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
      one: '$count chapitre en file',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes en file',
      one: '$count épisode en file',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '$count sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get settings_appearance_summary =>
      'Thème, palette, navigation, police';

  @override
  String get settings_novel_reader_summary =>
      'Police, commandes, voix haute, recherche';

  @override
  String get settings_player_summary =>
      'Lecture, sous-titres, audio, commentaires';

  @override
  String get settings_downloads_summary =>
      'Emplacement, dossiers locaux, stockage';

  @override
  String get settings_tracking_summary =>
      'MyAnimeList, AniList, Kitsu et d\'autres';

  @override
  String get settings_browse_summary => 'Extensions, dépôts, réseau';

  @override
  String get settings_security_summary => 'Verrouillage, écran sécurisé';

  @override
  String get settings_about_summary =>
      'Version, mises à jour, rapports d\'erreur';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min restantes';
  }

  @override
  String n_in_kind(int count, String kind) {
    return '$kind : $count';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Pas encore chargés : $names. Ouvrez un titre pour le charger.';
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
  String seconds_short(num n) {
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Retirer $n entrées et leur historique ? C\'est irréversible.',
      one: 'Retirer $n entrée et son historique ? C\'est irréversible.',
    );
    return '$_temp0';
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
      'La page de la version s\'ouvre dans votre navigateur : téléchargez-y le fichier .ipa, puis signez-le et installez-le.';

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
      one: '$count entrée n\'a pas pu être mise à jour',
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
      other: '$count entrées suivies',
      one: '$count entrée suivie',
      zero: 'Rien de suivi pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Aucun tracker connecté';

  @override
  String get no_tracker_connected_message =>
      'Connectez-vous à un service dans Paramètres › Suivi pour voir ses listes ici.';

  @override
  String get edit_metadata => 'Modifier les métadonnées';

  @override
  String get group_modes => 'Modes';

  @override
  String get group_app => 'Application';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '$count source',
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
  String get autoplay_next_file => 'Lecture automatique du fichier suivant';

  @override
  String get autoplay_next_file_info => 'Dans les livres audio';

  @override
  String get next_file => 'Fichier suivant';

  @override
  String get previous_file => 'Fichier précédent';

  @override
  String next_file_in(int seconds) {
    return 'Fichier suivant dans $seconds s';
  }

  @override
  String get stay_on_this_file => 'Rester sur ce fichier';

  @override
  String get sleep_file_end => 'Fin du fichier';

  @override
  String get file_ended_early => 'Le fichier s\'est arrêté avant la fin';

  @override
  String get audio_track => 'Piste audio';

  @override
  String track_number(int number) {
    return 'Piste $number';
  }

  @override
  String get opening_and_ending => 'Génériques de début et de fin';

  @override
  String skip_time(String time) {
    return 'Passer $time';
  }

  @override
  String get back_and_forward => 'Retour et avance';

  @override
  String cast_unplayable_file(String device) {
    return '$device n\'a pas pu lire ce fichier';
  }

  @override
  String cast_play_on(String device) {
    return 'Lire sur $device';
  }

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
      'Ajoutez des anime depuis Explorer pour remplir votre accueil';

  @override
  String get browse_anime => 'Explorer les anime';

  @override
  String get no_episodes_yet => 'Pas encore d\'épisodes';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Bande-annonce';

  @override
  String get obsolete => 'Obsolète';

  @override
  String get group_reading => 'Lecture';

  @override
  String get group_reading_watching => 'Lecture et visionnage';

  @override
  String get novel_reader => 'Lecteur de romans';

  @override
  String get all_languages => 'Toutes les langues';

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
      'Réattribuer les touches du lecteur et du lecteur vidéo';

  @override
  String get shortcut_reset_all => 'Réinitialiser tous les raccourcis';

  @override
  String get shortcut_press_key =>
      'Appuyez sur une touche pour remplacer les actuelles…';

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
  String get track_change_match => 'Lier une autre entrée';

  @override
  String get track_remove => 'Arrêter le suivi ici';

  @override
  String get track_remove_local_msg =>
      'Son statut, sa progression, sa note et ses dates sont supprimés de cet appareil.';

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
  String device_sync_host_elsewhere(String taken, String port) {
    return 'Le port $taken est occupé : l\'hôte écoute pour l\'instant sur le port $port. Les appareils appairés le retrouveront quand il sera revenu sur le $taken.';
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
      'Appairez avec l\'appareil qui héberge la synchro, ou avec votre propre serveur de synchronisation. Un appareil affiche son QR code sous Ajouter un appareil.';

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
  String get device_sync_link_title => 'Appairer avec cet appareil ?';

  @override
  String device_sync_link_message(String host) {
    return 'Votre bibliothèque, votre historique et vos réglages seront partagés avec $host. N\'appairez qu\'avec un appareil à vous.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'La synchro ne fonctionne plus depuis le $date';
  }

  @override
  String history_line(String chapter, String progress) {
    return '$chapter, $progress';
  }

  @override
  String history_line_page(String chapter, int page) {
    return '$chapter, page $page';
  }

  @override
  String history_line_page_of(String chapter, int page, int total) {
    return '$chapter, page $page sur $total';
  }

  @override
  String history_line_read(String chapter) {
    return '$chapter, lu';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, vu';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, suivant : $next';
  }

  @override
  String n_new(int count) {
    return 'nouveaux : $count';
  }

  @override
  String next_named(String name) {
    return 'suivant : $name';
  }

  @override
  String get upcoming => 'À venir';

  @override
  String get tomorrow => 'Demain';

  @override
  String get upcoming_episode => 'Nouvel épisode';

  @override
  String get upcoming_chapter => 'Nouveau chapitre';

  @override
  String release_out_not_at(String source) {
    return 'Sorti, pas encore sur $source';
  }

  @override
  String get release_looking => 'Recherche…';

  @override
  String get release_not_there => 'Pas encore là';

  @override
  String get release_there => 'Il est là';

  @override
  String get release_other_sources => 'Autres sources';

  @override
  String get release_no_other_source => 'Aucune autre source ne l’a';

  @override
  String get nothing_upcoming => 'Rien d\'attendu pour le moment';

  @override
  String get nothing_that_day => 'Rien ce jour-là';

  @override
  String get show_all_days => 'Afficher tous les jours';

  @override
  String get no_fixed_day => 'Pas de jour fixe';

  @override
  String get no_dates_known => 'Aucune date connue pour l\'instant';

  @override
  String get around_this_day => 'vers ce jour-là';

  @override
  String last_on(String date) {
    return 'dernière fois le $date';
  }

  @override
  String with_comma(String first, String second) {
    return '$first, $second';
  }

  @override
  String with_and(String first, String second) {
    return '$first et $second';
  }

  @override
  String about_every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Environ tous les $n jours',
      one: 'Environ chaque jour',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Environ toutes les $n semaines',
      one: 'Environ chaque semaine',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Environ tous les $n mois',
      one: 'Environ chaque mois',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Quand sortent les nouveaux épisodes';

  @override
  String get when_new_chapters => 'Quand sortent les nouveaux chapitres';

  @override
  String get release_worked_out => 'Calculé par l\'app';

  @override
  String release_weekly(String day) {
    return 'le $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days à $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, d\'après $source.';
  }

  @override
  String release_from_only(String source) {
    return 'D\'après $source.';
  }

  @override
  String release_calendar(String name) {
    return 'le calendrier de $name';
  }

  @override
  String release_next(String list) {
    return 'À venir : $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number le $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, estimation d\'après ses $count derniers épisodes. $kept d\'entre eux sont sortis ce jour-là';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, estimation d\'après ses $count derniers chapitres. $kept d\'entre eux sont sortis ce jour-là';
  }

  @override
  String get release_chosen => 'Les jours que je choisis';

  @override
  String get release_none => 'Plus rien à venir';

  @override
  String get release_none_info =>
      'Quitte « À venir » : les nouveautés ne sont plus recherchées';

  @override
  String get release_time => 'Heure';

  @override
  String get release_any_time => 'N\'importe quand';

  @override
  String get release_how_often => 'Fréquence';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Toutes les $n semaines',
      one: 'Chaque semaine',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'Toutes les $n semaines, le $day';
  }

  @override
  String release_every_month(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Le $n de chaque mois',
      one: 'Le 1er de chaque mois',
    );
    return '$_temp0';
  }

  @override
  String release_about(String time) {
    return 'vers $time';
  }

  @override
  String get release_seems_over => 'Plus rien d\'attendu';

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
  String get device_sync_closed =>
      'L\'hôte n\'accepte pas de nouveaux appareils pour le moment. Affichez un nouveau QR code sur l\'hôte et réessayez.';

  @override
  String get device_sync_closed_by_codes =>
      'L\'association a été fermée après cinq codes incorrects.';

  @override
  String get device_sync_new_code => 'Nouveau code';

  @override
  String get device_sync_unreachable =>
      'Impossible de joindre l\'hôte. Les deux appareils doivent être sur le même réseau.';

  @override
  String get device_sync_invite_info =>
      'Sur l\'autre appareil, ouvrez Paramètres → Sauvegarde et synchronisation → Synchroniser entre vos appareils et scannez ce code, ou collez le lien. Il fonctionne une fois, pendant 5 minutes.';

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
  String get device_sync_no_camera => 'La caméra ne peut pas être utilisée ici';

  @override
  String sync_refused(String what) {
    return 'La synchronisation a été refusée à cause de $what. Mettez à jour Tabiyomi et le serveur de synchronisation, puis réessayez.';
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
  String get missing_episodes_info =>
      'Aucun épisode de cette série ne porte ces numéros. La source ne les a peut-être pas, ou les a numérotés autrement.';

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
  String get danmaku_failed =>
      'Échec du chargement des commentaires. Touchez pour réessayer.';

  @override
  String get show_danmaku => 'Afficher les danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Commentaires défilants, quand la source en a';

  @override
  String get danmaku_outline => 'Contour';

  @override
  String get danmaku_outline_none => 'Aucun';

  @override
  String get danmaku_size => 'Taille';

  @override
  String get danmaku_area => 'Zone';

  @override
  String get danmaku_density => 'Densité';

  @override
  String get danmaku_hide_spam => 'Masquer le spam';

  @override
  String get danmaku_hide_types => 'Masquer des types de commentaires';

  @override
  String get danmaku_scrolling => 'Défilants';

  @override
  String get danmaku_top => 'En haut';

  @override
  String get danmaku_bottom => 'En bas';

  @override
  String get danmaku_repeats => 'Répétés';

  @override
  String get include_danmaku => 'Inclure les danmaku';

  @override
  String get downloading_file => 'Téléchargement du fichier…';

  @override
  String get file_not_downloaded =>
      'Le fichier n\'a pas pu être téléchargé. Vérifiez la connexion et réessayez.';

  @override
  String book_file_missing(String folder) {
    return 'Le fichier n\'est pas dans « $folder » : il a été déplacé, renommé ou supprimé.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Ses fichiers ne sont pas dans « $folder » : ils ont été déplacés, renommés ou supprimés. Votre progression est conservée.';
  }

  @override
  String get local_missing_badge => 'Introuvable';

  @override
  String get add_new_books_to => 'Ajouter les nouveaux livres à';

  @override
  String get keep_books_downloaded_tip =>
      'Les livres d\'iCloud Drive peuvent être retirés de cet appareil pour gagner de la place et sont retéléchargés à l\'ouverture. Pour les garder ici, dans Fichiers, touchez longuement le dossier et choisissez Garder téléchargé.';

  @override
  String book_not_added(String folder) {
    return '« $folder » est inaccessible, rien n\'a donc été ajouté. Choisissez de nouveau le dossier dans Paramètres, Téléchargements et stockage.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Absent de cet appareil : le dossier « $folder » n\'est pas configuré ici. Ajoutez le dossier qui le contient et il s\'ouvrira.';
  }

  @override
  String get book_still_downloading =>
      'iCloud télécharge encore le fichier. Réessayez dans un instant.';

  @override
  String get local_icloud_download_failed =>
      'iCloud n\'a pas pu télécharger ce livre. Vérifiez la connexion et réessayez.';

  @override
  String book_downloading(String name, String size) {
    return 'Téléchargement de $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Téléchargement de $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Les livres $format ne sont pas pris en charge : $message';
  }

  @override
  String get set_up_folders => 'Configurer les dossiers';

  @override
  String get repick_folder => 'Rechoisir le dossier';

  @override
  String book_already_there(String names) {
    return 'Déjà dans votre dossier de livres : $names';
  }

  @override
  String get import_volumes_title => 'Les tomes d\'un même titre ?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Ces $count fichiers semblent être des tomes de « $name ». Ajoutez-les comme un seul titre, ou gardez-les comme des livres séparés.';
  }

  @override
  String get import_volumes_one => 'Un seul titre';

  @override
  String get import_volumes_separate => 'Livres séparés';

  @override
  String delete_local_files_msg(String files) {
    return '$files est supprimé de son dossier. Il disparaît de tous les appareils qui partagent ce dossier, et c\'est irréversible.';
  }

  @override
  String get added_to_library => 'Ajouté à la bibliothèque';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livres ajoutés',
      one: '$count livre ajouté',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Ajout de $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'Impossible d\'ouvrir $name : $reason';
  }

  @override
  String get pick_folder_hint =>
      'Dans le sélecteur, entrez dans le dossier voulu, puis touchez Ouvrir.';

  @override
  String get folders_unavailable =>
      'Cette installation ne permet pas de choisir des dossiers';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'Votre service de signature a signé Tabiyomi en tant que $signed, alors que l\'identifiant propre à l\'app est $bundle. iOS ne laisse une app ouvrir des dossiers et fichiers sur place que si les deux concordent : ici, impossible de choisir des dossiers, et ouvrir un livre depuis Fichiers avec Tabiyomi échoue. Mettez plutôt vos livres dans le dossier de Tabiyomi (Fichiers › Sur mon iPhone › Tabiyomi › local), qu\'il lit tout seul, ou ajoutez-les avec Importer.';
  }

  @override
  String get show_in_files => 'Afficher dans Fichiers';

  @override
  String get remove_from_library => 'Retirer de la bibliothèque';

  @override
  String get delete_file_everywhere => 'Supprimer le fichier partout';

  @override
  String local_files_not_deleted(String titles) {
    return 'Certains fichiers n\'ont pas pu être supprimés, ceux-ci restent donc dans la bibliothèque : $titles';
  }

  @override
  String get keep_on_this_device => 'Garder sur cet appareil';

  @override
  String get also_delete_downloads =>
      'Supprimer aussi les fichiers téléchargés';

  @override
  String get backup_restored => 'Sauvegarde restaurée';

  @override
  String get app_lock_turned_off_no_passcode =>
      'Le verrouillage de l\'app est désactivé : cet appareil n\'a plus de code ni de biométrie pour la déverrouiller.';

  @override
  String get photos_access_denied =>
      'Tabiyomi n\'a pas le droit d\'ajouter à Photos. Autorisez-le dans Réglages > Confidentialité et sécurité > Photos.';

  @override
  String get picture_not_saved => 'Impossible d\'enregistrer l\'image';

  @override
  String get picture_not_available => 'L\'image n\'est pas encore chargée';

  @override
  String get downloads_stay_where_they_are =>
      'Les téléchargements déjà faits restent dans leur dossier. L\'app les y trouve et les supprime tant que le dossier existe. Les nouveaux vont dans le nouveau dossier.';

  @override
  String get mark_previous_as_read => 'Marquer les précédents comme lus';

  @override
  String get already_downloaded_or_queued =>
      'Déjà téléchargé ou en file d\'attente';

  @override
  String get no_unread_to_download => 'Rien de non lu à télécharger';

  @override
  String get no_unwatched_to_download => 'Rien de non vu à télécharger';

  @override
  String get no_chapters => 'Aucun chapitre';

  @override
  String get no_episodes => 'Aucun épisode';

  @override
  String get no_chapters_match_filters => 'Rien ne correspond aux filtres';

  @override
  String get clear_filters => 'Effacer les filtres';

  @override
  String get pull_to_refresh_chapters =>
      'Tirez vers le bas pour interroger de nouveau la source.';

  @override
  String get device_sync_invite_failed =>
      'Impossible d\'ouvrir l\'association. Vérifiez que cet appareil est l\'hôte, puis réessayez.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Impossible de mettre à jour $tracker. Un nouvel envoi aura lieu à l\'ouverture de l\'app ou au retour du réseau.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progression pas encore envoyée : nouvel envoi à l\'ouverture de l\'app ou au retour du réseau';

  @override
  String tracker_login_failed(String tracker) {
    return 'Impossible de se connecter à $tracker. Réessayez.';
  }

  @override
  String get shelf_search_results => 'Résultats de recherche';

  @override
  String get shelf_continue_watching_series => 'Reprendre les séries';

  @override
  String get shelf_continue_watching_movies => 'Reprendre les films';

  @override
  String get shelf_watchlist_series => 'Séries à voir';

  @override
  String get shelf_watchlist_movies => 'Films à voir';

  @override
  String get shelf_trending_series => 'Séries tendance';

  @override
  String get shelf_trending_movies => 'Films tendance';

  @override
  String get shelf_popular_series => 'Séries populaires';

  @override
  String get shelf_popular_movies => 'Films populaires';

  @override
  String get shelf_top_series => 'Meilleures séries de tous les temps';

  @override
  String get shelf_top_movies => 'Meilleurs films de tous les temps';

  @override
  String get shelf_airing_series => 'Séries en cours de diffusion';

  @override
  String get shelf_airing_anime => 'Anime en cours de diffusion';

  @override
  String get shelf_popular_anime => 'Anime populaires';

  @override
  String get shelf_upcoming_anime => 'Anime à venir';

  @override
  String get shelf_latest_anime => 'Derniers anime';

  @override
  String get shelf_best_rated_anime => 'Anime les mieux notés';

  @override
  String get shelf_trending_anime => 'Anime tendance';

  @override
  String get shelf_continue_reading => 'Reprendre la lecture';

  @override
  String get shelf_popular_manga => 'Mangas populaires';

  @override
  String get shelf_top_manga => 'Meilleurs mangas';

  @override
  String get shelf_top_manhwa => 'Meilleurs manhwas';

  @override
  String get shelf_top_manhua => 'Meilleurs manhuas';

  @override
  String get shelf_upcoming_manga => 'Mangas à venir';

  @override
  String get shelf_trending_manga => 'Mangas tendance';

  @override
  String get shelf_latest_manga => 'Derniers mangas';

  @override
  String get shelf_best_rated_manga => 'Mangas les mieux notés';

  @override
  String get shelf_trending_novels => 'Romans tendance';

  @override
  String get shelf_popular_novels => 'Romans populaires';

  @override
  String get shelf_best_rated => 'Les mieux notés';

  @override
  String get shelf_most_read => 'Les plus lus';

  @override
  String repositories_not_read(String names) {
    return 'Lecture impossible : $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Extensions mises à jour : $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Mise à jour impossible : $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Tirez vers le bas pour relire les dépôts.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Lit les dépôts à l\'ouverture de l\'app. Tirez vers le bas dans l\'onglet Extensions pour les lire maintenant.';

  @override
  String get android_proxy_description =>
      'Facultatif : l\'adresse d\'un appareil qui exécute M-Extension-Server, pour y lancer les extensions Mihon.';

  @override
  String get delete_cookies_message =>
      'Ceci vous déconnecte du site de cette source dans l\'app.';

  @override
  String get uninstall_extension_detail =>
      'Ses paramètres et connexions sont supprimés. Les titres de votre bibliothèque restent.';

  @override
  String get needs_page_tap_zones =>
      'Activez « Toucher les côtés pour tourner la page » pour l\'utiliser.';

  @override
  String get auto_library_update_when =>
      'Cherche de nouveaux chapitres dans la bibliothèque à l\'ouverture ou au retour dans l\'app, une fois ce délai écoulé. Ne s\'exécute jamais quand l\'app est fermée.';

  @override
  String get user_agent_reset_hint =>
      'Laissez vide pour revenir à la valeur par défaut.';

  @override
  String get paused => 'En pause';

  @override
  String get queued => 'En attente';

  @override
  String get download_empty_chapter => 'La source a envoyé un chapitre vide';

  @override
  String get drag_to_reorder => 'Faites glisser pour réorganiser';

  @override
  String get bar_mark_read => 'Lu';

  @override
  String get bar_mark_unread => 'Non lu';

  @override
  String get bar_mark_seen => 'Vu';

  @override
  String get bar_mark_unseen => 'Non vu';

  @override
  String get bar_mark_previous => 'Précédents';

  @override
  String get bar_unbookmark => 'Retirer';

  @override
  String get bar_buttons_title => 'Boutons de la barre';

  @override
  String get bar_buttons_help =>
      'Faites glisser pour changer l\'ordre. Ce qui est désactivé reste dans ⋮ en haut.';

  @override
  String get bar_buttons_help_player =>
      'Faites glisser pour changer l\'ordre. Ce qui est désactivé reste dans les paramètres.';

  @override
  String get bar_buttons_help_remote =>
      'Changez l\'ordre avec les flèches. Ce qui est désactivé reste dans ⋮ en haut.';

  @override
  String get bar_names => 'Noms sous les boutons';

  @override
  String get bar_names_info => 'Dans les lecteurs, y compris le lecteur vidéo';

  @override
  String get bar_always_there => 'toujours affiché';

  @override
  String get bar_pages => 'Pages';

  @override
  String get bar_mode => 'Mode';

  @override
  String get bar_crop => 'Rogner';

  @override
  String get bar_double => 'Double';

  @override
  String get bar_save_page => 'Enregistrer la page';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Lire chez $group';
  }

  @override
  String get reader_read_copy => 'Lire l\'autre copie';

  @override
  String get delete_all_downloads => 'Supprimer tous les téléchargements';

  @override
  String get delete_all_downloads_message =>
      'Tous les chapitres et épisodes téléchargés sont supprimés de cet appareil, et la file de téléchargement est vidée. Les titres restent dans votre bibliothèque.';

  @override
  String get downloads_deleted => 'Téléchargements supprimés';

  @override
  String get local_folders_read => 'Dossiers locaux relus';

  @override
  String local_folder_overlap(String name) {
    return 'Chevauche $name, déjà ajouté.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Accès à $name rétabli.';
  }

  @override
  String get local_folder_cant_reach => 'Inaccessible';

  @override
  String get local_folder_access_lost => 'Accès perdu';

  @override
  String get local_folder_repick => 'Rechoisir';

  @override
  String get local_folder_change_location => 'Changer d\'emplacement';

  @override
  String get remove_local_folder => 'Retirer le dossier';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres sont masqués',
      one: '$count titre est masqué',
      zero: 'Aucun titre n\'est masqué',
    );
    return 'Vos fichiers restent où ils sont. $_temp0 jusqu\'à ce que le dossier soit de nouveau ajouté.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '$count titre',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Tous';

  @override
  String get local_empty_no_folder => 'Aucun dossier pour l\'instant';

  @override
  String get local_empty_no_folder_msg =>
      'Ajoutez un dossier contenant vos livres, mangas ou anime, ou ouvrez un fichier depuis Fichiers.';

  @override
  String get local_empty_no_titles => 'Rien trouvé dans vos dossiers';

  @override
  String get local_formats_novel =>
      'Les livres sont lus depuis des fichiers EPUB : un seul, ou un dossier par titre. MOBI, AZW3 et FB2 ne sont pas pris en charge.';

  @override
  String get local_formats_manga =>
      'Chaque titre est un dossier de chapitres : des dossiers d\'images, ou des fichiers CBZ, ZIP, CBT et TAR. Les images sont en JPG, PNG et WebP.';

  @override
  String get local_formats_anime =>
      'Chaque titre est un dossier de fichiers vidéo (MP4, MKV, MOV, AVI, FLV, WMV ou MPEG) ou audio. Un livre audio en un seul fichier (M4B, MP3, M4A, AAC, OGG, Opus ou FLAC) peut aussi être seul.';

  @override
  String get local_book_in_icloud =>
      'Ce livre est encore dans iCloud et pas sur cet appareil.';

  @override
  String get local_book_in_icloud_short => 'Dans iCloud';

  @override
  String get local_book_cant_read => 'Illisible';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Impossible de lire $name : $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titres',
      one: '$titles titre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders dossiers',
      one: '$folders dossier',
    );
    return '$_temp0 dans $_temp1';
  }

  @override
  String get local_source_empty => 'Rien trouvé pour l\'instant';

  @override
  String get local_title_gone => 'Ce titre n\'est plus dans vos dossiers.';

  @override
  String local_folder_name_used(String name) {
    return 'Un dossier s\'appelle déjà $name.';
  }

  @override
  String get local_folder_name_invalid => 'Un nom ne peut pas contenir / ni \\';

  @override
  String get details => 'Détails';

  @override
  String get sync_pair_again =>
      'L\'hôte ne reconnaît plus cet appareil. Associez-le de nouveau à l\'hôte dans Paramètres > Sauvegarde et synchronisation.';

  @override
  String get book_copy => 'Copier';

  @override
  String get book_highlight => 'Surligner';

  @override
  String get book_note => 'Note';

  @override
  String get book_go_to_note => 'Aller à la note';

  @override
  String get book_copied => 'Copié';

  @override
  String get book_lookup_copy_text => 'Copier le texte sélectionné';

  @override
  String book_cannot_open(String message) {
    return 'Impossible d\'ouvrir ce livre : $message';
  }

  @override
  String get book_cannot_open_now =>
      'Impossible d\'ouvrir ce livre pour le moment.';

  @override
  String get book_format_not_supported =>
      'Le lecteur de cet appareil n\'ouvre que les livres EPUB. Convertissez ce livre en EPUB pour le lire ici.';

  @override
  String get book_back => 'Retour';

  @override
  String book_back_to_page(String page) {
    return 'Retour à la page $page';
  }

  @override
  String get book_back_to_timer => 'Revenir au début du minuteur';

  @override
  String get bar_listen => 'Écouter';

  @override
  String get bar_rotate => 'Pivoter';

  @override
  String get bar_scroll => 'Défiler';

  @override
  String book_page(String page) {
    return 'Page $page';
  }

  @override
  String book_left(int count) {
    return 'Encore $count';
  }

  @override
  String book_chapter_short(String number) {
    return 'Ch. $number';
  }

  @override
  String get book_contents => 'Sommaire';

  @override
  String get book_bookmarks => 'Signets';

  @override
  String get book_highlights => 'Surlignages';

  @override
  String get book_look => 'Thèmes et réglages';

  @override
  String book_page_of(String current, String total) {
    return '$current sur $total';
  }

  @override
  String book_chapter_of(String current, String total) {
    return 'Chapitre $current sur $total';
  }

  @override
  String book_minutes_left(int count) {
    return '$count min restantes dans le chapitre';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages restantes dans le chapitre',
      one: '$count page restante dans le chapitre',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'Encore $time dans le livre';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Afficher une autre progression';

  @override
  String get book_highlight_deleted => 'Surlignage supprimé';

  @override
  String get book_bookmark_removed => 'Signet retiré';

  @override
  String get book_incognito_not_saved =>
      'Navigation privée : les surlignages et les notes ne sont pas enregistrés.';

  @override
  String get book_underline => 'Souligner';

  @override
  String get book_color_yellow => 'Jaune';

  @override
  String get book_color_green => 'Vert';

  @override
  String get book_color_blue => 'Bleu';

  @override
  String get book_color_pink => 'Rose';

  @override
  String get book_color_purple => 'Violet';

  @override
  String get book_search_previous => 'Résultat précédent';

  @override
  String get book_search_next => 'Résultat suivant';

  @override
  String book_search_position(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get book_settings_reset => 'Réglages réinitialisés';

  @override
  String get vocabulary_no_match => 'Aucun mot enregistré ne correspond.';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots supprimés',
      one: 'Mot supprimé',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exporter';

  @override
  String get book_no_bookmarks =>
      'Aucun signet pour l\'instant. Touchez le signet en haut pour marquer une page.';

  @override
  String get book_no_highlights =>
      'Aucun surlignage pour l\'instant. Sélectionnez du texte pour le surligner ou ajouter une note.';

  @override
  String get book_search_hint => 'Rechercher dans ce livre';

  @override
  String book_go_to_page(String page) {
    return 'Aller à la page $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Aller au chapitre $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Dictionnaire iOS';

  @override
  String get book_translate_into => 'Traduire en';

  @override
  String get book_second_language => 'Seconde langue';

  @override
  String book_second_language_for(String language) {
    return 'Pour les textes déjà en $language';
  }

  @override
  String get book_lookup => 'Chercher';

  @override
  String get book_device_language => 'Langue de l\'appareil';

  @override
  String get book_lookup_speak => 'Prononcer';

  @override
  String get book_lookup_save => 'Ajouter au vocabulaire';

  @override
  String get book_lookup_saved => 'Ajouté au vocabulaire';

  @override
  String get book_lookup_known => 'Déjà enregistré';

  @override
  String get book_lookup_saved_empty => 'Enregistré sans définition';

  @override
  String get book_lookup_removed => 'Retiré du vocabulaire';

  @override
  String get book_lookup_try_part => 'Chercher une partie :';

  @override
  String book_lookup_needs_download(String languages) {
    return 'La traduction $languages demande un seul téléchargement, puis fonctionne hors ligne.';
  }

  @override
  String get book_lookup_download => 'Télécharger';

  @override
  String book_lookup_downloading(String languages) {
    return 'Préparation sur cet appareil de la traduction $languages';
  }

  @override
  String book_lookup_same(String language) {
    return 'C\'est déjà en $language. Choisissez une seconde langue vers laquelle traduire.';
  }

  @override
  String get book_lookup_search_languages => 'Rechercher une langue';

  @override
  String get book_lookup_on_device => 'Sur cet appareil';

  @override
  String get book_lookup_recent => 'Récentes';

  @override
  String get book_lookup_all => 'Toutes les langues';

  @override
  String get book_chapter_slow => 'Ce chapitre met trop de temps à charger.';

  @override
  String get book_lookup_instant =>
      'Ouvrir aussitôt la fiche d\'un mot maintenu';

  @override
  String get book_lookup_edge => 'Position de la fiche';

  @override
  String get book_lookup_auto => 'Auto';

  @override
  String get book_lookup_top => 'En haut';

  @override
  String get book_lookup_bottom => 'En bas';

  @override
  String get book_lookup_to_top => 'Placer la fiche en haut';

  @override
  String get book_lookup_to_bottom => 'Placer la fiche en bas';

  @override
  String get book_lookup_in_sentence => 'Dans cette phrase';

  @override
  String get book_lookup_ask_meaning => 'Demander à l\'IA le sens ici';

  @override
  String get book_lookup_find => 'Chercher dans ce livre';

  @override
  String get book_lookup_remove => 'Retirer du vocabulaire';

  @override
  String get book_translate => 'Traduire';

  @override
  String get book_dictionary => 'Dictionnaire';

  @override
  String get book_translator => 'Traducteur';

  @override
  String get book_lookup_translation => 'Traduction';

  @override
  String get book_lookup_back => 'Retour';

  @override
  String get book_pronunciation => 'Prononciation';

  @override
  String book_lookup_similar(String words) {
    return 'Proches : $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Aucun dictionnaire ne contient « $word ».';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Aucune entrée pour « $word » dans $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return '$dictionary est injoignable. Vérifiez votre connexion.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary a refusé la demande.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary a répondu, mais sa réponse est illisible.';
  }

  @override
  String get book_offline_missing =>
      'Le dictionnaire hors ligne n\'est pas encore sur cet appareil.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Chercher $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name a besoin de votre clé : ajoutez-la sous Traducteur dans les réglages de recherche.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name a refusé la clé$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name : trop de demandes, ou quota épuisé$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return '$name est injoignable.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name n\'a pas répondu à temps.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name ne peut pas traduire $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name n\'a pas pu traduire ceci$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Essayer $name';
  }

  @override
  String get book_lookup_not_saved => 'Impossible d\'enregistrer le mot.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge anglais-chinois';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingue';

  @override
  String get book_dictionary_about_bing => 'Bilingue, avec exemples';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingue, pour apprenants';

  @override
  String get book_dictionary_about_offline => 'Hors ligne, bilingue';

  @override
  String get book_dictionary_about_cambridge => 'Pour apprenants, avec niveaux';

  @override
  String get book_dictionary_about_oxford => 'Pour apprenants';

  @override
  String get book_dictionary_about_longman => 'Pour apprenants';

  @override
  String get book_dictionary_about_google => 'Définitions courtes et synonymes';

  @override
  String get book_dictionary_about_vocabulary =>
      'Expliqué avec des mots simples';

  @override
  String get book_dictionary_en => 'Dictionnaire pour l\'anglais';

  @override
  String get book_dictionary_zh => 'Dictionnaire pour le chinois';

  @override
  String get book_dictionaries => 'Dictionnaires';

  @override
  String get book_dictionary_other => 'Dictionnaire pour les autres langues';

  @override
  String get book_dictionaries_order_note =>
      'Le premier activé répond. S\'il n\'a pas d\'entrée ou est injoignable, les autres prennent le relais, dans cet ordre.';

  @override
  String get book_offline_state_missing => 'Non téléchargé';

  @override
  String get book_lookup_card_settings => 'La fiche';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Absent de $dictionary. D\'après $other :';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why D\'après $dictionary :';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Aucune réponse de $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Tous les dictionnaires pour ce mot sont désactivés.';

  @override
  String get book_lookup_did_you_mean => 'Vouliez-vous dire :';

  @override
  String get book_dictionary_about_apple =>
      'Ceux d\'Apple, activés dans les Réglages d\'iOS';

  @override
  String get book_dictionary_about_guifan => 'Chinois standard, avec anglais';

  @override
  String get book_dictionary_about_moedict =>
      'De Taïwan, avec des mots anciens';

  @override
  String get book_dictionary_about_hanying => 'Bilingue';

  @override
  String get book_dictionary_about_cedict =>
      'Hors ligne, bilingue · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Encyclopédie';

  @override
  String get book_dictionary_about_wiktionary => 'Libre, nombreuses langues';

  @override
  String get book_lookup_google => 'Rechercher sur Google';

  @override
  String get book_translator_apple => 'Apple Traduction';

  @override
  String get book_translator_ai => 'Modèle d\'IA';

  @override
  String get book_translator_about_google => 'Gratuit, sans clé';

  @override
  String get book_translator_about_apple =>
      'Sur cet iPhone : le texte n\'en sort pas';

  @override
  String get book_translator_about_deepl =>
      'Votre clé d\'API DeepL ; l\'offre gratuite donne 500 000 caractères par mois';

  @override
  String get book_translator_about_azure =>
      'Votre clé Azure Translator ; le niveau gratuit donne 2 millions de caractères par mois';

  @override
  String get book_translator_about_ai =>
      'Le service utilisé par Demander à l\'IA ; il dit aussi ce que le mot signifie ici';

  @override
  String get book_translator_key => 'Clé';

  @override
  String get book_translator_region => 'Région';

  @override
  String get book_translator_url => 'Adresse de l\'API';

  @override
  String get book_translator_model => 'Modèle';

  @override
  String get book_translator_keys_stay =>
      'Les clés restent dans le stockage sécurisé de cet appareil. Elles ne sont pas synchronisées, et seule une sauvegarde protégée par mot de passe peut les emporter.';

  @override
  String get book_translator_show_key => 'Afficher la clé';

  @override
  String get book_translator_hide_key => 'Masquer la clé';

  @override
  String get book_translator_key_failed =>
      'Impossible de stocker la clé sur cet appareil. Elle fonctionne jusqu\'à la fermeture de l\'app.';

  @override
  String get book_form_possessive => 'possessif';

  @override
  String get book_form_plural => 'pluriel';

  @override
  String get book_form_past => 'prétérit';

  @override
  String get book_form_past_participle => 'participe passé';

  @override
  String get book_form_ing => 'participe présent';

  @override
  String get book_form_third => 'troisième personne du singulier';

  @override
  String get book_form_comparative => 'comparatif';

  @override
  String get book_form_superlative => 'superlatif';

  @override
  String book_form_of(String kinds, String base) {
    return '$kinds de $base';
  }

  @override
  String book_form_of_unknown(String base) {
    return 'Une forme de $base';
  }

  @override
  String get book_lookup_more => 'Plus';

  @override
  String get book_lookup_less => 'Moins';

  @override
  String get book_offline_dictionary => 'Dictionnaire hors ligne';

  @override
  String book_offline_delete_msg(String size) {
    return 'Supprimer le dictionnaire hors ligne ? Il faudra le retélécharger pour l\'utiliser ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'Impossible de supprimer le dictionnaire.';

  @override
  String book_offline_download(String size) {
    return 'Télécharger ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Téléchargement… $percent %';
  }

  @override
  String get book_offline_failed =>
      'Impossible de télécharger le dictionnaire.';

  @override
  String get book_auto_slower => 'Plus lent';

  @override
  String get book_auto_faster => 'Plus rapide';

  @override
  String book_auto_wpm(int words) {
    return '$words mots/min';
  }

  @override
  String get book_translate_paragraphs => 'Traduction sous les paragraphes';

  @override
  String get book_translate_paragraphs_about =>
      'Avec le traducteur choisi pour chercher les mots';

  @override
  String get book_search_all_chapters => 'Chercher dans tous les chapitres';

  @override
  String get book_search_opened_only =>
      'Seuls les chapitres déjà ouverts ont été fouillés ; les autres sont récupérés depuis la source.';

  @override
  String get book_pictures => 'Images';

  @override
  String book_picture_number(int number) {
    return 'Image $number';
  }

  @override
  String get book_no_pictures => 'Aucune image dans ce livre.';

  @override
  String get book_no_pictures_opened =>
      'Aucune image dans les chapitres ouverts jusqu\'ici.';

  @override
  String get book_pictures_all_chapters => 'Chercher dans tous les chapitres';

  @override
  String get book_pictures_opened_only =>
      'Seuls les chapitres déjà ouverts ont été parcourus ; les autres sont récupérés depuis la source.';

  @override
  String get book_show_in_book => 'Voir dans le livre';

  @override
  String get vocabulary => 'Vocabulaire';

  @override
  String get vocabulary_empty =>
      'Les mots enregistrés depuis la fiche d\'un livre apparaissent ici.';

  @override
  String get vocabulary_go_to_place => 'Aller au passage';

  @override
  String get vocabulary_book_gone =>
      'Ce livre n\'est plus dans votre bibliothèque.';

  @override
  String get vocabulary_all_books => 'Tous les livres';

  @override
  String get vocabulary_review => 'Réviser';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots aujourd\'hui',
      one: '$count mot aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Rien à réviser';

  @override
  String vocabulary_review_waits(String when) {
    return 'Rien à réviser · ensuite $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Prochaine révision $when';
  }

  @override
  String get vocabulary_when_later => 'plus tard aujourd\'hui';

  @override
  String get vocabulary_when_tomorrow => 'demain';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count aujourd\'hui',
      one: 'Encore $count aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Afficher la réponse';

  @override
  String get review_again => 'À revoir';

  @override
  String get review_hard => 'Difficile';

  @override
  String get review_good => 'Correct';

  @override
  String get review_easy => 'Facile';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Terminé pour aujourd\'hui';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots révisés',
      one: '$count mot révisé',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Dix de plus';

  @override
  String get anki_add => 'Ajouter à Anki';

  @override
  String get anki_export => 'Exporter pour Anki';

  @override
  String get anki_added => 'Ajouté à Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer $count nouveaux mots',
      one: 'Envoyer $count nouveau mot',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots envoyés à Anki',
      one: '$count mot envoyé à Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Mis à jour dans Anki';

  @override
  String get anki_connect_missing =>
      'Ouvrez Anki avec le module AnkiConnect pour ajouter des cartes.';

  @override
  String get anki_mobile_missing =>
      'Installez AnkiMobile pour ajouter des cartes.';

  @override
  String anki_failed(String error) {
    return 'Anki n\'a pas accepté la carte : $error';
  }

  @override
  String get anki_settings => 'Cartes Anki';

  @override
  String get anki_deck => 'Paquet';

  @override
  String get anki_note_type => 'Type de note';

  @override
  String get anki_front_field => 'Champ du recto';

  @override
  String get anki_back_field => 'Champ du verso';

  @override
  String get anki_profile => 'Profil AnkiMobile (facultatif)';

  @override
  String local_scan_failed(String error) {
    return 'Impossible de lire votre dossier de livres : $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Impossible d\'enregistrer votre bibliothèque : $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count livres sont encore dans iCloud : leurs chapitres arrivent en Wi-Fi, ou quand vous les ouvrez',
      one:
          '$count livre est encore dans iCloud : ses chapitres arrivent en Wi-Fi, ou quand vous l\'ouvrez',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Impossible de lire $names : endommagé ou protégé par DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Impossible d\'ouvrir $names : le dossier a peut-être été déplacé, ou l\'accès à son disque ou à iCloud est perdu';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Impossible d\'ouvrir $names : le dossier n\'est plus accessible. Choisissez-le de nouveau.';
  }

  @override
  String get book_note_hint => 'Ajouter une note';

  @override
  String get book_finished => 'Vous êtes à la fin';

  @override
  String book_next(String name) {
    return 'Suivant : $name';
  }

  @override
  String get book_theme_auto => 'Auto';

  @override
  String get book_theme_white => 'Blanc';

  @override
  String get book_theme_paper => 'Papier';

  @override
  String get book_theme_calm => 'Calme';

  @override
  String get book_theme_focus => 'Concentration';

  @override
  String get book_theme_quiet => 'Doux';

  @override
  String get book_theme_night => 'Nuit';

  @override
  String get book_theme_custom => 'Personnalisé';

  @override
  String get book_font => 'Police';

  @override
  String get book_font_original => 'Originale';

  @override
  String get book_font_zh => 'Police des livres chinois';

  @override
  String book_font_delete_msg(String size) {
    return 'Supprimer cette police ? Il faudra la retélécharger pour l\'utiliser ($size).';
  }

  @override
  String get book_font_failed => 'Impossible de télécharger la police.';

  @override
  String get book_view => 'Affichage';

  @override
  String get book_view_books => 'Affichage des livres';

  @override
  String get book_view_web => 'Affichage des romans web';

  @override
  String get book_view_pages => 'Pages';

  @override
  String get book_view_scroll => 'Défilement';

  @override
  String get book_stop_at_chapter_ends => 'S\'arrêter en fin de chapitre';

  @override
  String get book_page_turn => 'Tourner la page';

  @override
  String get book_turn_slide => 'Glissement';

  @override
  String get book_turn_curl => 'Courbure';

  @override
  String get book_turn_fade => 'Fondu';

  @override
  String get book_turn_none => 'Aucune';

  @override
  String get book_two_pages => 'Deux pages côte à côte en écran large';

  @override
  String get book_taps => 'Touchers';

  @override
  String get book_taps_margins => 'Marges : tourner';

  @override
  String get book_taps_forward => 'Les deux avancent';

  @override
  String get book_taps_none => 'Commandes seules';

  @override
  String get book_layout => 'Mise en page';

  @override
  String get book_line_spacing => 'Interligne';

  @override
  String get book_as_book => 'Du livre';

  @override
  String get book_margins => 'Marges';

  @override
  String get book_line_length => 'Longueur des lignes';

  @override
  String get book_character_spacing => 'Espacement des lettres';

  @override
  String get book_word_spacing => 'Espacement des mots';

  @override
  String get book_paragraphs => 'Paragraphes';

  @override
  String get book_paragraphs_indent => 'Avec retrait';

  @override
  String get book_paragraphs_spaced => 'Espacés';

  @override
  String get book_justify => 'Justifier le texte';

  @override
  String get book_hyphenate => 'Césure';

  @override
  String get book_bold => 'Texte en gras';

  @override
  String get book_publisher_styles => 'Style du livre';

  @override
  String get book_horizontal_text => 'Texte horizontal';

  @override
  String get book_line_guide => 'Guide de lecture';

  @override
  String get book_status_line => 'Ligne d\'état';

  @override
  String get book_show_page => 'Numéro de page';

  @override
  String get book_show_place => 'Numéro de page ou de chapitre';

  @override
  String get book_show_pages_left => 'Pages restantes du chapitre';

  @override
  String get book_show_time_left => 'Temps restant du chapitre';

  @override
  String get book_show_percent => 'Pourcentage du livre';

  @override
  String get book_read_aloud => 'Lire à voix haute';

  @override
  String get book_nothing_to_read => 'Rien à lire à voix haute ici';

  @override
  String get book_sleep_timer => 'Minuteur de veille';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fin du chapitre';

  @override
  String get sleep_episode_end => 'Fin de l\'épisode';

  @override
  String get sleep_timer_paused => 'Mis en pause par le minuteur';

  @override
  String sleep_timer_again(String length) {
    return 'Minuteur de veille relancé : $length';
  }

  @override
  String get sleep_time_left => 'Temps restant';

  @override
  String get sleep_set_for => 'Réglé sur';

  @override
  String get sleep_stops_at => 'Arrêt à';

  @override
  String sleep_stops_at_time(String time) {
    return 'S\'arrête à $time';
  }

  @override
  String get sleep_or_at_end => 'Ou s\'arrêter à la fin';

  @override
  String get sleep_this_chapter => 'de ce chapitre';

  @override
  String get sleep_this_file => 'de ce fichier';

  @override
  String get sleep_this_episode => 'de cet épisode';

  @override
  String get sleep_the_book => 'du livre';

  @override
  String get sleep_whole_book => 'tout le livre';

  @override
  String sleep_in(String time) {
    return 'dans $time';
  }

  @override
  String get tts_back_to_voice => 'Revenir au texte lu';

  @override
  String get tts_voice_automatic => 'Automatique';

  @override
  String get tts_voice_system => 'La voix du système';

  @override
  String get book_voice => 'Voix';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Améliorée';

  @override
  String get book_voice_download => 'Obtenir une meilleure voix Apple';

  @override
  String get book_voice_download_how =>
      'Quittez Tabiyomi et ouvrez l\'app Réglages d\'iOS (l\'engrenage gris), puis Accessibilité › Lire et énoncer › Voix. Choisissez la langue et téléchargez une voix marquée Améliorée ou Premium. Elle apparaîtra ensuite ici.';

  @override
  String get speech_rules => 'Règles de prononciation';

  @override
  String get speech_rules_empty =>
      'Une règle remplace un nom, un mot ou une lecture par la façon dont il doit sonner, avant qu\'une voix ne le lise.';

  @override
  String get speech_rule_add => 'Ajouter une règle';

  @override
  String get speech_rule_edit => 'Modifier la règle';

  @override
  String get speech_rule_find => 'Rechercher';

  @override
  String get speech_rule_replace => 'Dire à la place';

  @override
  String get speech_rule_regex => 'Expression régulière';

  @override
  String get speech_rule_sample => 'Phrase d\'exemple';

  @override
  String get speech_rule_silent => 'Non prononcé';

  @override
  String speech_rule_sounds(String text) {
    return 'Prononcé : $text';
  }

  @override
  String get speech_rule_deleted => 'Règle supprimée';

  @override
  String get removed_from_library => 'Retiré de la bibliothèque';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres retirés de la bibliothèque',
      one: '$count titre retiré de la bibliothèque',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Retiré de la bibliothèque, fichiers importés compris';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres marqués comme lus',
      one: '$count titre marqué comme lu',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres marqués comme non lus',
      one: '$count titre marqué comme non lu',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Rien dans cette catégorie pour l\'instant';

  @override
  String get empty_category_hint =>
      'Maintenez le doigt sur un titre de la bibliothèque pour le sélectionner, puis définissez ses catégories.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titres',
      one: '$titles titre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters nouveaux chapitres dans $_temp0',
      one: '$chapters nouveau chapitre',
      zero: 'Aucun nouveau chapitre',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles titres',
      one: '$titles titre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters nouveaux épisodes dans $_temp0',
      one: '$chapters nouvel épisode',
      zero: 'Aucun nouvel épisode',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres ignorés selon vos réglages de mise à jour',
      one: '$count titre ignoré selon vos réglages de mise à jour',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Erreurs de mise à jour effacées';

  @override
  String get scale_type_fill_screen => 'Remplir l\'écran';

  @override
  String get scale_type_shrink => 'Réduire seulement';

  @override
  String get danmaku_outline_thin => 'Fin';

  @override
  String get danmaku_outline_thick => 'Épais';

  @override
  String get danmaku_no_limit => 'Sans limite';

  @override
  String get danmaku_white => 'Tout en blanc';

  @override
  String get reload_chapter => 'Recharger le chapitre';

  @override
  String get downloads_disk_full =>
      'Espace insuffisant. Les téléchargements sont en pause.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres en file. Les téléchargements sont en pause.',
      one: '$count chapitre en file. Les téléchargements sont en pause.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes en file. Les téléchargements sont en pause.',
      one: '$count épisode en file. Les téléchargements sont en pause.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Dernière sauvegarde';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels romans',
      one: '$novels roman',
    );
    return 'Mangas : $manga, anime : $anime, $_temp0 dans votre bibliothèque actuellement.';
  }

  @override
  String get device_sync_leave_message =>
      'Rien n\'est supprimé, ni ici ni là-bas. Ce que vous supprimez ici entre-temps reviendra si vous associez de nouveau cet appareil.';

  @override
  String get download_video_quality => 'Qualité vidéo';

  @override
  String get download_video_quality_subtitle =>
      'La vidéo choisie pour télécharger un épisode quand la source en propose plusieurs.';

  @override
  String get download_video_first => 'La première de la source';

  @override
  String get download_video_best => 'La meilleure';

  @override
  String get download_video_smallest => 'La plus légère';

  @override
  String get keep_screen_on_while_downloading =>
      'Écran allumé pendant le téléchargement';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'À partir d\'iOS 26, les téléchargements que vous lancez continuent écran verrouillé ; les autres s\'arrêtent peu après.';

  @override
  String get default_category => 'Catégorie par défaut';

  @override
  String get default_category_description =>
      'Où va un titre quand vous l\'ajoutez à la bibliothèque';

  @override
  String get default_category_ask => 'Toujours demander';

  @override
  String get default_category_none => 'Aucune catégorie';

  @override
  String added_to_category(String name) {
    return 'Ajouté à $name';
  }

  @override
  String get change => 'Modifier';

  @override
  String get mark_all_as_read => 'Tout marquer comme lu';

  @override
  String get marked_as_read => 'Marqué comme lu';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'vos mangas',
      'anime': 'vos anime',
      'other': 'vos mangas et anime',
    });
    return 'Fusionnez cette sauvegarde avec votre bibliothèque, ou remplacez $_temp0 par son contenu.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'vos mangas',
      'anime': 'vos anime',
      'other': 'vos mangas et anime',
    });
    return 'Supprime $_temp0 et met à la place ceux de cette sauvegarde. Tout le reste est inchangé.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'vos mangas',
      'anime': 'vos anime',
      'other': 'vos mangas et anime',
    });
    return 'Prêt à remplacer $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'vos mangas',
      'anime': 'vos anime',
      'other': 'vos mangas et anime',
    });
    return 'Ceci supprime $_temp0 (séries : $currentCount) et les remplace par les séries de cette sauvegarde ($backupCount). Tout le reste est inchangé, livres locaux compris. Seul un retour en arrière permet d\'annuler.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'Vos mangas ont été remplacés',
      'anime': 'Vos anime ont été remplacés',
      'other': 'Vos mangas et anime ont été remplacés',
    });
    return '$_temp0 par les séries de la sauvegarde ($count).';
  }

  @override
  String get skip_intro_length => 'Durée du saut';

  @override
  String get danmaku_delay => 'Décalage des commentaires';

  @override
  String get danmaku_delay_hint =>
      'Pour les commentaires en avance (+) ou en retard (-). Conservé pour cette série.';

  @override
  String get fullscreen_phone_info =>
      'Masque l\'heure et la batterie pendant la lecture.';

  @override
  String get restore_kotatsu_warning =>
      'Ceci remplace vos mangas et leurs catégories par ceux de la sauvegarde. Les anime, romans et livres locaux restent. Les chapitres et la progression de lecture ne sont pas repris.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources ne sont pas installées : $names',
      one: '$count source n\'est pas installée : $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Demander à l\'IA';

  @override
  String get ask_grammar => 'Grammaire';

  @override
  String get ask_simpler => 'Plus simple';

  @override
  String get ask_background => 'Contexte';

  @override
  String get ask_field_hint => 'Posez votre question';

  @override
  String get ask_send => 'Envoyer';

  @override
  String get ask_stop => 'Arrêter';

  @override
  String get ask_thinking => 'Réflexion…';

  @override
  String ask_asking(String service) {
    return 'Question envoyée à $service…';
  }

  @override
  String get ask_this_iphone => 'Cet iPhone';

  @override
  String get ask_my_computer => 'Mon ordinateur';

  @override
  String get ask_other_address => 'Autre adresse';

  @override
  String ask_stood_in(String problem) {
    return '$problem Cet iPhone a répondu à la place.';
  }

  @override
  String get ask_settings => 'Réglages de Demander à l\'IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service n\'a pas encore de clé.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service a besoin d\'une adresse et d\'un modèle.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service n\'a pas accepté la clé.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'Le compte $service n\'a plus de crédit.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service a atteint sa limite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count jetons par minute',
      'tokens_day': '$count jetons par jour',
      'requests_day': '$count requêtes par jour',
      'other': '$count requêtes par minute',
    });
    return '$service accorde à ce modèle $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Reprend tout seul dans $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Réessayez dans $time.';
  }

  @override
  String get ask_limit_try_later => 'Réessayez plus tard.';

  @override
  String get ask_other_model => 'Autre modèle';

  @override
  String get ask_other_translator => 'Autre traducteur';

  @override
  String ask_fail_network(String service) {
    return '$service est injoignable. Vérifiez la connexion.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service a mis trop de temps à répondre.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service a bloqué cette question.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service ne peut pas répondre avec $model. Choisissez un autre modèle.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model demande un compte $service payant. Choisissez un autre modèle.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Votre clé $service ne donne pas accès à $model. Choisissez un autre modèle.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'C\'est trop long pour $service. Essayez une sélection plus courte.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service a un problème de son côté. Réessayez plus tard.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service n\'a envoyé aucune réponse.';
  }

  @override
  String get ask_fail_cut => 'La réponse a été coupée à sa limite de longueur.';

  @override
  String get ask_stopped => 'Arrêté.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service n\'a pas pu répondre : $detail';
  }

  @override
  String get ask_device_off =>
      'Activez Apple Intelligence dans les Réglages de l\'iPhone pour utiliser son modèle.';

  @override
  String get ask_device_downloading =>
      'L\'iPhone télécharge encore son modèle.';

  @override
  String get ask_device_ineligible =>
      'Cet iPhone ne peut pas exécuter le modèle d\'Apple.';

  @override
  String get ask_device_old => 'Le modèle d\'Apple nécessite iOS 26.';

  @override
  String get ask_device_language =>
      'Le modèle de cet iPhone ne parle pas cette langue.';

  @override
  String get ask_device_about =>
      'Gratuit et hors ligne ; rien ne sort de l\'iPhone';

  @override
  String get ask_keyless_note => 'Gratuit sans clé : 2 questions par minute.';

  @override
  String ask_sent(String service) {
    return '$service reçoit la sélection, sa phrase et son paragraphe, le titre et l\'auteur du livre, et vos questions.';
  }

  @override
  String get ask_sent_device => 'Tout reste sur cet iPhone.';

  @override
  String get ask_sent_gemini =>
      'Google reçoit la sélection, sa phrase et son paragraphe, le titre et l\'auteur du livre, et vos questions, et peut utiliser ce qu\'envoient les clés gratuites pour améliorer ses produits.';

  @override
  String get ask_sent_openrouter =>
      'OpenRouter transmet la sélection, sa phrase et son paragraphe, le titre et l\'auteur du livre, et vos questions à l\'entreprise qui fait tourner le modèle.';

  @override
  String get ask_sent_ovh =>
      'OVHcloud reçoit la sélection, sa phrase et son paragraphe, le titre et l\'auteur du livre, et vos questions. Elle indique n\'en conserver aucune.';

  @override
  String get ask_sent_own =>
      'La sélection, sa phrase et son paragraphe, le titre et l\'auteur du livre, et vos questions partent à l\'adresse que vous avez saisie.';

  @override
  String get ask_none => 'Aucun configuré';

  @override
  String get ask_group_paid => 'Payants';

  @override
  String get ask_group_own => 'Les vôtres';

  @override
  String get ask_key_optional => 'Clé (si elle est demandée)';

  @override
  String get ask_get_key => 'Obtenir une clé';

  @override
  String get ask_paste => 'Coller';

  @override
  String get ask_choose_model => 'Choisir dans la liste du service';

  @override
  String get ask_no_models => 'Aucun modèle listé.';

  @override
  String get ask_models_works => 'Fonctionnent';

  @override
  String get ask_models_untried => 'Pas encore vérifiés';

  @override
  String get ask_models_fail => 'Ne fonctionne pas';

  @override
  String get ask_models_check => 'Vérifier';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vérifier les $count',
      one: 'Vérifier',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Vérification, $done sur $total';
  }

  @override
  String get ask_models_patience => 'Délai maximal par réponse';

  @override
  String get ask_models_patience_about =>
      'Les modèles plus lents passent sous « Ne fonctionne pas ».';

  @override
  String get ask_models_check_about =>
      'La vérification pose une courte question à chaque modèle.';

  @override
  String get ask_model_credit => 'Demande du crédit';

  @override
  String get ask_model_access => 'Non accessible avec votre clé';

  @override
  String get ask_model_unfit => 'Ne répond pas aux questions';

  @override
  String get ask_model_free => 'Gratuit';

  @override
  String ask_model_slow(int seconds) {
    return 'A mis plus de $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'plus de $seconds s';
  }

  @override
  String ask_model_score(int score) {
    return '$score sur 100';
  }

  @override
  String ask_model_score_about(int score) {
    return '≈$score sur 100';
  }

  @override
  String get ask_sort_both => 'Meilleurs';

  @override
  String get ask_sort_fast => 'Plus rapides';

  @override
  String get ask_sort_smart => 'Plus intelligents';

  @override
  String get ask_scores_from =>
      'Plus intelligents : combien de modèles sur 100 il bat dans les votes à l\'aveugle d\'Arena. ≈ estimé d\'après son âge et son prix.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model réfléchit depuis $seconds s.';
  }

  @override
  String get ask_testing => 'Test en cours…';

  @override
  String get ask_answer_in => 'Répondre en';

  @override
  String get ask_save_note => 'Enregistrer comme note du mot';

  @override
  String get ask_note_saved => 'Ajouté à la note du mot';

  @override
  String book_lookup_all_senses(int count) {
    return 'Voir les $count sens';
  }

  @override
  String get book_lookup_examples => 'Exemples';

  @override
  String get book_lookup_has_none => 'aucune entrée';

  @override
  String get book_lookup_no_reply => 'sans réponse';

  @override
  String get book_lookup_arrange => 'Organiser les dictionnaires…';

  @override
  String get book_lookup_wants_key => 'clé requise';

  @override
  String get book_lookup_keys_languages => 'Clés et langues…';

  @override
  String get ask_meaning => 'Sens ici';

  @override
  String get ask_examples => 'Exemples';

  @override
  String ask_about(String text) {
    return 'Une question sur « $text »';
  }

  @override
  String get ask_again => 'Redemander';

  @override
  String get ask_listen => 'Écouter';

  @override
  String get ask_device_stand_in =>
      'Utiliser cet iPhone quand le service ne répond pas';

  @override
  String get ask_who => 'Qui doit répondre ?';

  @override
  String get ask_own_key => 'Avec votre clé';

  @override
  String get ask_own_key_about =>
      'Gemini et Groq sont gratuits, ou ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Ajouter ou modifier…';

  @override
  String get ask_who_answers => 'Qui répond';

  @override
  String get ask_ready => 'Prêt';

  @override
  String get ask_not_ready => 'Clé requise';

  @override
  String get ask_add_service => 'Ajouter un service';

  @override
  String get ask_add_service_about =>
      'Gratuits, payants, votre propre ordinateur';

  @override
  String get ask_answers => 'Réponses';

  @override
  String get ask_language => 'Langue';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Livre';

  @override
  String get ask_length => 'Longueur';

  @override
  String get ask_length_short => 'Courtes';

  @override
  String get ask_length_long => 'Longues';

  @override
  String get ask_at_once => 'Demander le sens tout de suite';

  @override
  String get ask_at_once_about => 'Dès l\'ouverture de Demander à l\'IA';

  @override
  String get ask_questions_on_card => 'Questions sur la fiche';

  @override
  String get ask_own_question => 'Votre propre question';

  @override
  String get ask_own_question_hint => 'D\'où vient ce mot ?';

  @override
  String ask_use_service(String service) {
    return 'Utiliser $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Retirer $service';
  }

  @override
  String get ask_suggested => 'Conseillé';

  @override
  String ask_works(String service, String seconds) {
    return 'Ça marche. $service a répondu en $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Obtenir une clé gratuite';

  @override
  String get ask_with_free_key => 'Avec une clé gratuite';

  @override
  String get ask_no_key_about => 'Sans clé, 2 questions par minute';

  @override
  String get ask_group_free_all => 'Gratuits';

  @override
  String get ask_translator_needs =>
      'Choisissez un service pour traduire avec lui';

  @override
  String ask_removed(String service) {
    return '$service retiré';
  }

  @override
  String get manga_reader => 'Lecteur de mangas';

  @override
  String get downloads_and_storage => 'Téléchargements et stockage';

  @override
  String get backup_and_sync => 'Sauvegarde et synchronisation';

  @override
  String get group_files_sources => 'Fichiers et sources';

  @override
  String get settings_tab_backup => 'Sauvegarde';

  @override
  String get settings_tab_pages => 'Pages';

  @override
  String get settings_tab_controls => 'Commandes';

  @override
  String get settings_tab_page => 'Page';

  @override
  String get settings_tab_controls_screen => 'Commandes et écran';

  @override
  String get settings_tab_comments => 'Commentaires';

  @override
  String get settings_library_summary => 'Mises à jour, catégories';

  @override
  String get settings_backup_summary => 'Sauvegardes, synchro entre appareils';

  @override
  String get settings_voice_per_language => 'Choisie pour chaque langue';

  @override
  String settings_needs_on(String name) {
    return 'Visible quand « $name » est activé';
  }

  @override
  String settings_needs_off(String name) {
    return 'Visible quand « $name » est désactivé';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Visible quand « $name » vaut « $value »';
  }

  @override
  String get settings_needs_dark => 'Visible avec un thème sombre';

  @override
  String get settings_needs_categories =>
      'Visible dès qu\'il y a des catégories';

  @override
  String get discard_changes => 'Abandonner les modifications ?';

  @override
  String get discard => 'Abandonner';

  @override
  String get settings_needs_change =>
      'Visible après une modification de la bibliothèque qu\'on peut annuler';

  @override
  String get flash_frequency => 'Fréquence du flash';

  @override
  String get flash_length => 'Durée du flash';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Toutes les $n pages',
      one: 'À chaque page',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Décodage vidéo';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Apparence des sous-titres';

  @override
  String chapter_numbered(int number) {
    return 'Chapitre $number';
  }

  @override
  String get add_files => 'Ajouter des fichiers';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fichiers',
      one: '$n fichier',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Encore $time';
  }

  @override
  String get downloads_by_title => 'Téléchargements par titre';

  @override
  String get downloads_by_title_info =>
      'Voir la place prise par chaque titre et supprimer des chapitres ou des épisodes';

  @override
  String downloads_on_device(String device, int count, String size) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordinateur',
      'other': 'appareil',
    });
    return 'Sur cet $_temp0 : $count · $size';
  }

  @override
  String get free_space => 'Libérer de l\'espace';

  @override
  String get delete_read_downloads => 'Supprimer ce qui est lu et vu';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements',
      one: '$count téléchargement',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements supprimés',
      one: 'Téléchargement supprimé',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Plus volumineux d\'abord';

  @override
  String page_of(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String get unfinished => 'Non terminés';

  @override
  String get source_check_title => 'Vérifier mes sources';

  @override
  String get source_check_subtitle =>
      'Demande sa première page à chaque source installée';

  @override
  String get source_check_start => 'Vérifier à nouveau';

  @override
  String get source_check_stop => 'Arrêter';

  @override
  String source_check_progress(int done, int total) {
    return 'Vérification : réponses $done/$total';
  }

  @override
  String source_check_last(String when) {
    return 'Dernière vérification : $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources demandent votre attention',
      one: '$count source demande votre attention',
      zero: 'Toutes les sources qui ont répondu fonctionnent',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'En attente';

  @override
  String get source_check_asking => 'Vérification';

  @override
  String get source_check_unchecked => 'Non vérifiée';

  @override
  String get source_check_works => 'Fonctionne';

  @override
  String source_check_slow(int seconds) {
    return 'Fonctionne, mais lentement ($seconds s)';
  }

  @override
  String get source_problem_empty => 'A répondu sans aucun titre';

  @override
  String get source_problem_browser =>
      'Vérification à faire dans le navigateur';

  @override
  String get source_problem_refused => 'Le site a refusé la demande';

  @override
  String get source_problem_busy => 'Trop de demandes : patientez un peu';

  @override
  String get source_problem_page_missing =>
      'Page introuvable : le site a peut-être changé';

  @override
  String get source_problem_site_not_found =>
      'L\'adresse du site est introuvable';

  @override
  String get source_problem_no_connection => 'Connexion impossible';

  @override
  String get source_problem_site_down => 'Le site rencontre des problèmes';

  @override
  String get source_problem_timed_out => 'Pas de réponse à temps';

  @override
  String get source_problem_extension => 'Erreur dans l\'extension';

  @override
  String get source_check_open_web => 'Ouvrir dans la vue Web';

  @override
  String get source_check_hide => 'Masquer la source';

  @override
  String get move_titles => 'Déplacer les titres';

  @override
  String source_hidden(String name) {
    return '$name est masquée. Le filtre d\'Explorer permet de la réafficher.';
  }

  @override
  String get sourceless_title => 'Titres sans source';

  @override
  String get sourceless_none =>
      'Tous les titres de votre bibliothèque ont leur source';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '$count titre',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_find => 'Trouver une autre source';

  @override
  String get sourceless_find_all => 'Trouver une source pour tous';

  @override
  String get sourceless_install => 'Installer';

  @override
  String get sourceless_installing => 'Installation';

  @override
  String get missing_sources_title => 'Votre bibliothèque est de retour';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mangas',
      one: '$count manga',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
      one: '$count anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count romans',
      one: '$count roman',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il leur faut $count sources pour s\'ouvrir :',
      one: 'Il leur faut une source pour s\'ouvrir :',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Installer $count sources',
      one: 'Installer $count source',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'Installation $index sur $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources installées',
      one: '$count source installée',
    );
    return '$_temp0';
  }

  @override
  String install_named(String name) {
    return 'Installer $name';
  }

  @override
  String extension_installed(String name) {
    return '$name installée';
  }

  @override
  String get open => 'Ouvrir';

  @override
  String get later => 'Plus tard';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titres ont une source qu\'aucun de vos dépôts ne propose. Ils se trouvent sous « Titres sans source ».',
      one:
          '$count titre a une source qu\'aucun de vos dépôts ne propose. Il se trouve sous « Titres sans source ».',
    );
    return '$_temp0';
  }

  @override
  String restored_one(Object first) {
    return '$first.';
  }

  @override
  String restored_two(Object first, Object second) {
    return '$first et $second.';
  }

  @override
  String restored_three(Object first, Object second, Object third) {
    return '$first, $second et $third.';
  }

  @override
  String sources_need_repository(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titres ont besoin de leurs sources. Ajoutez les dépôts dont elles proviennent.',
      one:
          '$count titre a besoin de sa source. Ajoutez le dépôt dont elle provient.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il manque $count sources.',
      one: 'Il manque $count source.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres ne s\'ouvrent pas encore.',
      one: '$count titre ne s\'ouvre pas encore.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Chercher dans toutes les sources';

  @override
  String get discover => 'Découvrir';

  @override
  String get filter_languages => 'Filtrer les langues';

  @override
  String get own_files => 'Vos fichiers';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'ordinateur',
      'other': 'appareil',
    });
    return 'Sur cet $_temp0';
  }

  @override
  String get shelf_this_season => 'Cette saison';

  @override
  String get source_advice_browser =>
      'Ouvrez-la dans la vue Web, passez la vérification, puis réessayez.';

  @override
  String site_check_title(String site) {
    return '$site veut savoir si vous êtes humain';
  }

  @override
  String get site_check_advice =>
      'Passez sa vérification une fois, puis cette page se charge toute seule.';

  @override
  String get site_check_open => 'Ouvrir la vérification';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres l\'attendent',
      one: '1 titre l\'attend',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Ouvrez-la dans la vue Web : une vérification ou une connexion est peut-être demandée.';

  @override
  String get source_advice_busy =>
      'Patientez quelques minutes, puis réessayez.';

  @override
  String get source_advice_page_missing =>
      'Vérifiez l\'adresse de la source dans ses paramètres, ou mettez l\'extension à jour.';

  @override
  String get source_advice_site_not_found =>
      'Vérifiez votre connexion et l\'adresse de la source dans ses paramètres.';

  @override
  String get source_advice_no_connection =>
      'Vérifiez votre connexion, puis réessayez.';

  @override
  String get source_advice_site_down => 'Réessayez plus tard.';

  @override
  String get source_advice_timed_out =>
      'Réessayez, ou ouvrez-la dans la vue Web pour voir si le site est en ligne.';

  @override
  String get source_advice_extension =>
      'Cherchez une mise à jour de l\'extension.';

  @override
  String source_scrambles_pages(String name) {
    return '$name mélange les images de ses pages et demande une étape que cette application n\'exécute pas';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'données d\'image',
      'zip': 'entrée ZIP',
      'other': 'texte',
    });
    return '$name renvoie des pages que cette application ne sait pas encore afficher ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'Le serveur d\'extensions a répondu HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'Le serveur d\'extensions n\'a rien envoyé (HTTP $status). Vérifiez qu\'il fonctionne dans Paramètres > Explorer > Serveur d\'extensions.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'La réponse du serveur d\'extensions est illisible (HTTP $status)';
  }

  @override
  String get episode_details => 'Détails des épisodes';

  @override
  String get web_episode_info => 'Titres et images d\'épisodes du Web';

  @override
  String get web_episode_info_info =>
      'Aussi les jours de sortie et les marques filler. Envoie le nom de la série à AniList et AniZip, et un nom chinois à Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Épisode $number diffusé $day à $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Épisode $number diffusé aujourd\'hui à $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Épisode $number diffusé demain à $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Nouveau chapitre attendu vers $day';
  }

  @override
  String get chapter_expected_today => 'Nouveau chapitre attendu aujourd\'hui';

  @override
  String get chapter_expected_tomorrow => 'Nouveau chapitre attendu demain';

  @override
  String next_release(String day) {
    return 'Prochaine sortie : $day';
  }

  @override
  String get next_release_today => 'Prochaine sortie : aujourd\'hui';

  @override
  String get next_release_tomorrow => 'Prochaine sortie : demain';

  @override
  String episode_expected(String day) {
    return 'Nouvel épisode attendu vers $day';
  }

  @override
  String get episode_expected_today => 'Nouvel épisode attendu aujourd\'hui';

  @override
  String get episode_expected_tomorrow => 'Nouvel épisode attendu demain';

  @override
  String get blur_unwatched_pictures =>
      'Flouter les images des épisodes non vus';

  @override
  String get blur_unwatched_pictures_info => 'Celle du prochain reste nette.';

  @override
  String get stall_title => 'Le chargement est long';

  @override
  String get no_internet => 'Pas d\'Internet';

  @override
  String try_server(String server) {
    return 'Essayer $server';
  }

  @override
  String get keep_waiting => 'Attendre encore';

  @override
  String get load_again => 'Recharger';

  @override
  String get torrent_waiting => 'En attente du torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pairs',
      one: '$n pair',
      zero: 'Aucun pair pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent % téléchargé';
  }

  @override
  String get torrent_no_peers => 'Aucun pair n\'a répondu pour ce torrent';

  @override
  String get scrub_pictures => 'Aperçus pendant la recherche';

  @override
  String get scrub_pictures_info =>
      'Montre l\'image visée sur la barre de temps ; charge un peu plus d\'un flux';

  @override
  String get cast => 'Caster sur un téléviseur';

  @override
  String get cast_searching => 'Recherche de téléviseurs…';

  @override
  String get cast_none_found =>
      'Aucun Chromecast ni Google TV trouvé. Le téléviseur doit être sur le même réseau Wi-Fi.';

  @override
  String get cast_local_network =>
      'Dans Réglages, « Réseau local » doit aussi être activé pour Tabiyomi.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint =>
      'Choisissez une Apple TV ou un téléviseur AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Lire la vidéo sur $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Connexion à $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Reconnexion à $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Chargement sur $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Lecture sur $device';
  }

  @override
  String get cast_stop => 'Arrêter de caster';

  @override
  String get cast_volume => 'Volume du téléviseur';

  @override
  String get cast_torrent =>
      'Les torrents ne peuvent pas être lus sur un téléviseur.';

  @override
  String get cast_separate_audio =>
      'Ce son est un fichier à part, qu\'un téléviseur ne peut pas lire en même temps. Choisissez le son de la vidéo pour caster.';

  @override
  String cast_format(String device, String format) {
    return '$device ne peut pas lire la vidéo $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device ne peut pas lire le son $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Impossible de se connecter à $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device n\'a pas pu lire cette vidéo';
  }

  @override
  String cast_lost(String device) {
    return 'Connexion à $device perdue. La lecture continue peut-être.';
  }

  @override
  String cast_ended(String device) {
    return 'Le cast sur $device est terminé';
  }

  @override
  String cast_sound_only(String device) {
    return '$device ne lit que le son';
  }

  @override
  String get cast_no_network => 'Connectez-vous à un réseau Wi-Fi pour caster';

  @override
  String get backup_copy_to_sync =>
      'Copier les sauvegardes auto sur l\'ordinateur de synchro';

  @override
  String get backup_copy_never => 'Aucune sauvegarde copiée pour l\'instant';

  @override
  String backup_copy_last(String when, String size) {
    return 'Dernière copie : $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'La dernière sauvegarde était trop volumineuse pour l\'ordinateur de synchronisation (limite : $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Mettez à jour l\'ordinateur de synchronisation pour y conserver des sauvegardes';

  @override
  String get backup_copy_needs_auto =>
      'Les sauvegardes automatiques sont désactivées';

  @override
  String get settings_needs_sync_computer =>
      'Visible une fois associé à un ordinateur de synchronisation';

  @override
  String get sync_backups_title => 'Sur votre ordinateur de synchro';

  @override
  String get sync_backups_loading => 'Recherche des sauvegardes…';

  @override
  String get sync_backups_none => 'Aucune sauvegarde là-bas pour l\'instant';

  @override
  String get sync_backups_unreachable =>
      'Ordinateur de synchronisation injoignable';

  @override
  String sync_backups_this_device(String name) {
    return '$name (cet appareil)';
  }

  @override
  String get sync_backups_downloading => 'Téléchargement de la sauvegarde';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done sur $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Impossible de télécharger la sauvegarde : $error';
  }

  @override
  String get sync_backups_gone =>
      'Cette sauvegarde n\'est plus sur l\'ordinateur de synchronisation';

  @override
  String get device_sync_backups_section => 'Sauvegardes conservées ici';

  @override
  String get device_sync_backups_info =>
      'Les appareils associés copient ici leur dernière sauvegarde automatique. Les cinq dernières de chaque appareil sont conservées.';

  @override
  String get device_sync_backup_delete_title => 'Supprimer cette sauvegarde ?';

  @override
  String device_sync_backup_delete_message(String name, String when) {
    return 'La copie de la sauvegarde de $name ($when) est supprimée de cet ordinateur.';
  }

  @override
  String get notify_new_chapters => 'Notifications de nouveaux chapitres';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Vérifie quelques fois par jour, quand $system le permet, et envoie une notification discrète pour les nouveaux chapitres et épisodes.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'Les notifications sont désactivées pour Tabiyomi. Autorisez-les dans les Réglages d\'$system, sous Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'L\'actualisation en arrière-plan est désactivée dans les Réglages d\'iOS : rien n\'est recherché quand l\'app est fermée.';

  @override
  String get notify_new_chapters_restricted =>
      'Android limite l\'utilisation de la batterie par Tabiyomi : rien n\'est recherché quand l\'app est fermée.';

  @override
  String get notify_new_chapters_offer =>
      'Recevoir une notification quand votre bibliothèque a de nouveaux chapitres ou épisodes ?';

  @override
  String get open_settings => 'Ouvrir les réglages';

  @override
  String get turn_on => 'Activer';

  @override
  String get not_now => 'Plus tard';

  @override
  String get new_chapters_title => 'Nouveaux chapitres';

  @override
  String get new_episodes_title => 'Nouveaux épisodes';

  @override
  String get new_chapters_and_episodes_title =>
      'Nouveaux chapitres et épisodes';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count titres',
      one: 'Dans $count titre',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications =>
      'Désactiver les notifications de ce titre';

  @override
  String get unmute_title_notifications =>
      'Activer les notifications de ce titre';

  @override
  String tv_hidden_categories(String all) {
    return 'Tous les titres sont dans des catégories masquées.\nMaintenez OK sur « $all » pour en réafficher une.';
  }

  @override
  String get tv_no_match => 'Aucun anime correspondant';

  @override
  String tv_no_match_in(String category) {
    return 'Aucun anime correspondant dans « $category »';
  }

  @override
  String get tv_filters_match_none =>
      'Aucun anime ne correspond aux filtres actuels.\nModifiez-les avec le bouton à côté de la recherche.';

  @override
  String get recently_added => 'Ajoutés récemment';

  @override
  String get tv_category_empty =>
      'Aucun anime dans cette catégorie pour l\'instant.\nAjoutez-y des titres depuis la page de détails d\'un titre.';

  @override
  String tv_resume_at(String time) {
    return 'à $time';
  }

  @override
  String tv_new_count(int count) {
    return 'nouveaux : $count';
  }

  @override
  String get decoder_auto_hardware => 'Auto (matériel)';

  @override
  String get decoder_software => 'Logiciel (sans matériel)';
}
