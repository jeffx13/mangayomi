// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get library => 'Biblioteca';

  @override
  String get updates => 'Atualizações';

  @override
  String get history => 'Histórico';

  @override
  String get browse => 'Navegar';

  @override
  String get more => 'Mais';

  @override
  String get show_more => 'Show more';

  @override
  String get show_less => 'Show less';

  @override
  String get open_random_entry => 'Abrir entrada aleatória';

  @override
  String get import => 'Importar';

  @override
  String get filter => 'Filtro';

  @override
  String get ignore_filters => 'Ignorar filtros';

  @override
  String get downloaded => 'Baixados';

  @override
  String get unread => 'Não lidos';

  @override
  String get unwatched => 'Não assistido';

  @override
  String get started => 'Iniciados';

  @override
  String get bookmarked => 'Marcados';

  @override
  String get sort => 'Ordenar';

  @override
  String get alphabetically => 'Alfabeticamente';

  @override
  String get last_read => 'Última leitura';

  @override
  String get last_watched => 'Último assistido';

  @override
  String get last_update_check => 'Última verificação de atualização';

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
          'Estás a eliminar todos os $count $entryTypePlural deste $mediaType da tua biblioteca.',
      one:
          'Estás a eliminar o único $entryType deste $mediaType da tua biblioteca.',
    );
    return '$_temp0\nIsto vai também remover todo o $mediaType da tua biblioteca.\n\nNota: Os ficheiros em si não vão ser eliminados.';
  }

  @override
  String get chapter => 'capítulo';

  @override
  String get episode => 'episódio';

  @override
  String get unread_count => 'Contagem de não lidos';

  @override
  String get unwatched_count => 'Contagem não assistidos';

  @override
  String get latest_chapter => 'Último capítulo';

  @override
  String get latest_episode => 'Último episódio';

  @override
  String get date_added => 'Data de adição';

  @override
  String get display => 'Exibir';

  @override
  String get display_mode => 'Modo de exibição';

  @override
  String get compact_grid => 'Grade compacta';

  @override
  String get compression_level => 'Nível de compressão';

  @override
  String compression_info(Object level) {
    return 'Quanto maior a compressão, menos espaço o arquivo de backup ocupa, mas utiliza mais CPU. Padrão: $level';
  }

  @override
  String get comfortable_grid => 'Grade confortável';

  @override
  String get cover_only_grid => 'Grade apenas de capas';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Distintivos';

  @override
  String get downloaded_chapters => 'Capítulos baixados';

  @override
  String get downloaded_episodes => 'Episódios baixados';

  @override
  String get language => 'Idioma';

  @override
  String get local_source => 'Fonte local';

  @override
  String get tabs => 'Abas';

  @override
  String get show_category_tabs => 'Mostrar abas de categoria';

  @override
  String get show_numbers_of_items => 'Mostrar números de itens';

  @override
  String get other => 'Outro';

  @override
  String get show_continue_reading_buttons =>
      'Mostrar botões de continuar lendo';

  @override
  String get show_continue_watching_buttons =>
      'Mostrar botões para continuar assistindo';

  @override
  String get empty_library => 'Biblioteca vazia';

  @override
  String get search => 'Pesquisar';

  @override
  String get no_recent_updates => 'Sem atualizações recentes';

  @override
  String get remove_everything => 'Remover tudo';

  @override
  String get read_again => 'Read again';

  @override
  String get watch_again => 'Watch again';

  @override
  String remove_history_msg(String tab) {
    return 'Isso removerá a data de leitura deste capítulo. Tem certeza?';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remove the updates of the $tab tab? The other tabs keep theirs.';
  }

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get remove => 'Remover';

  @override
  String get last_used => 'Último usado';

  @override
  String get pinned => 'Fixado';

  @override
  String get sources => 'Fontes';

  @override
  String get install => 'Instalar';

  @override
  String get update => 'Atualizar';

  @override
  String get latest => 'Mais recente';

  @override
  String get extensions => 'Extensões';

  @override
  String get no_extension_repositories => 'No extension repository yet';

  @override
  String get add_repository => 'Add repository';

  @override
  String get no_extensions_listed => 'No extension to show';

  @override
  String get manage_repositories => 'Repositories';

  @override
  String get migrate => 'Migrar';

  @override
  String get mass_migration_title => 'Migração em massa';

  @override
  String get mass_migration_leave_title => 'Stop the migration?';

  @override
  String get mass_migration_leave_msg =>
      'Titles already migrated stay migrated; the rest stay where they are.';

  @override
  String get mass_migration_preview_items => 'Visualizar itens';

  @override
  String get mass_migration_destination_source => 'Fonte de destino';

  @override
  String get mass_migration_no_library_items =>
      'Nenhum item da biblioteca disponível para migração em massa.';

  @override
  String get mass_migration_no_destination_sources =>
      'Nenhuma fonte de destino instalada disponível.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Selecionar fonte de destino';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Buscando correspondências em $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Processando item $current de $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Aguardando 2 segundos antes do próximo item...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Aguardando 2 segundos antes da próxima migração...';

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Correspondidos até agora: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Sem correspondência: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Revisar correspondências de $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Correspondências encontradas: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Sem correspondências: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Selecionados para migrar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisão';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Migrar itens selecionados ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Migrando itens selecionados para $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Nenhum item selecionado para migração.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migrando item $current de $total';
  }

  @override
  String get mass_migration_complete => 'Migração em massa concluída';

  @override
  String get mass_migration_complete_success_message =>
      'Todos os itens selecionados foram processados com sucesso.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migração finalizada com alguns itens que ainda requerem atenção manual.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processado';

  @override
  String get mass_migration_matched => 'Correspondido';

  @override
  String get mass_migration_migrated => 'Migrado';

  @override
  String get mass_migration_skipped => 'Pulado';

  @override
  String get mass_migration_failed => 'Falhou';

  @override
  String get mass_migration_failed_items => 'Itens com Falha';

  @override
  String get mass_migration_exit => 'Sair da Migração em Massa';

  @override
  String get mass_migration_no_destination_match =>
      'Nenhuma correspondência de destino encontrada';

  @override
  String get mass_migration_no_destination_chapters =>
      'The destination lists no chapters, so this title can\'t be migrated.';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Pular';

  @override
  String get mass_migration_loading => 'Carregando...';

  @override
  String get loading => 'Loading';

  @override
  String get mass_migration_choose_another_result => 'Escolher outro resultado';

  @override
  String get mass_migration_source_chapters => 'Capítulos de origem';

  @override
  String get mass_migration_destination_chapters => 'Capítulos de destino';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos de origem',
      one: '1 capítulo de origem',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos de destino',
      one: '1 capítulo de destino',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'Nenhum capítulo encontrado.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'E mais $count...';
  }

  @override
  String get mass_migration_unknown_title => 'Título desconhecido';

  @override
  String get mass_migration_unknown_match => 'Correspondência desconhecida';

  @override
  String get mass_migration_unknown_source => 'Fonte desconhecida';

  @override
  String get mass_migration_unknown_chapter => 'Capítulo desconhecido';

  @override
  String get migrate_confirm => 'Migrar para outra fonte';

  @override
  String get clean_database => 'Limpar banco de dados';

  @override
  String cleaned_database(num x) {
    return 'Banco de dados limpo! $x entradas removidas';
  }

  @override
  String get clean_database_desc =>
      'Isso removerá todos os itens que não foram adicionados à biblioteca!';

  @override
  String get incognito_mode => 'Modo Incógnito';

  @override
  String get incognito_mode_description => 'Pausa o histórico de leitura';

  @override
  String get downloaded_only => 'Apenas baixados';

  @override
  String get downloaded_only_description =>
      'Mostrar apenas entradas baixadas na sua biblioteca';

  @override
  String get download_queue => 'Fila de download';

  @override
  String get categories => 'Categorias';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get settings => 'Configurações';

  @override
  String get about => 'Sobre';

  @override
  String get open_source_licenses => 'Licenças de código aberto';

  @override
  String get open_source_licenses_subtitle =>
      'Os pacotes com que o Mangayomi é construído e as respetivas licenças';

  @override
  String get open_source_licenses_empty =>
      'Não há informação de licenças disponível.';

  @override
  String get help => 'Ajuda';

  @override
  String get no_downloads => 'Sem downloads';

  @override
  String get edit_categories => 'Editar Categorias';

  @override
  String get add => 'Adicionar';

  @override
  String get add_category => 'Adicionar Categoria';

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
      'Uma categoria com este nome já existe!';

  @override
  String get delete_category => 'Excluir Categoria';

  @override
  String delete_category_msg(Object name) {
    return 'Deseja excluir a categoria $name?';
  }

  @override
  String get rename_category => 'Renomear Categoria';

  @override
  String get general => 'Geral';

  @override
  String get app_language => 'Idioma do aplicativo';

  @override
  String get default_subtitle_language => 'Idioma padrão das legendas';

  @override
  String get appearance => 'Aparência';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modo escuro';

  @override
  String get follow_system_theme => 'Seguir o tema do sistema';

  @override
  String get on => 'Ligado';

  @override
  String get off => 'Desligado';

  @override
  String get pure_black_dark_mode => 'Modo escuro preto puro';

  @override
  String get tint_surfaces_with_palette => 'Tingir as superfícies com a paleta';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colore fundos, cartões e barras com a paleta escolhida, como antes. Desligado, ficam neutros e a paleta só colore o destaque.';

  @override
  String get timestamp => 'Carimbo de data/hora';

  @override
  String get relative_timestamp => 'Carimbo de data/hora relativo';

  @override
  String get relative_timestamp_short => 'Curto (Hoje, Ontem)';

  @override
  String get relative_timestamp_long => 'Longo (Curto+, n dias atrás)';

  @override
  String get date_format => 'Formato de data';

  @override
  String get reader => 'Leitor';

  @override
  String get refresh => 'Atualizar';

  @override
  String get reader_subtitle => 'Modo de leitura, exibição, navegação';

  @override
  String get default_reading_mode => 'Modo de leitura padrão';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'Da esquerda para a direita';

  @override
  String get reading_mode_right_to_left => 'Da direita para a esquerda';

  @override
  String get reading_mode_vertical_continuous => 'Vertical contínuo';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Velocidade da animação de duplo toque';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Rápido';

  @override
  String get no_animation => 'Sem animação';

  @override
  String get animate_page_transitions => 'Animar transições de página';

  @override
  String get crop_borders => 'Cortar bordas';

  @override
  String get downloads => 'Downloads';

  @override
  String get download_location => 'Local de download';

  @override
  String get custom_location => 'Local personalizado';

  @override
  String get only_on_wifi => 'Somente em wifi';

  @override
  String get save_as_cbz_archive => 'Salvar como arquivo CBZ';

  @override
  String get delete_download_after_reading => 'Excluir download após a leitura';

  @override
  String get delete_after_reading_slot => 'Eliminar qual capítulo';

  @override
  String get delete_after_reading_last => 'O capítulo acabado de ler';

  @override
  String delete_after_reading_nth(int n) {
    return '$n capítulos atrás';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Manter alguns capítulos lidos permite voltar a eles offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Eliminar também os capítulos marcados';

  @override
  String get auto_download => 'Download automático';

  @override
  String get download_new_chapters => 'Baixar novos capítulos';

  @override
  String get download_new_chapters_subtitle =>
      'Após uma atualização da biblioteca, colocar na fila os novos capítulos não lidos das séries já na biblioteca.';

  @override
  String get download_new_chapters_included => 'Apenas estas categorias';

  @override
  String get download_new_chapters_excluded => 'Exceto estas categorias';

  @override
  String get download_new_chapters_all_categories => 'Todas as categorias';

  @override
  String get download_ahead => 'Baixar antecipadamente ao ler';

  @override
  String get download_ahead_subtitle =>
      'Ao ler um capítulo baixado de uma série da biblioteca, baixar os próximos não lidos.';

  @override
  String download_ahead_count(int n) {
    return 'Próximos $n capítulos';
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
  String get concurrent_downloads => 'Downloads simultâneos';

  @override
  String get only_include_pinned_sources => 'Incluir apenas fontes fixadas';

  @override
  String get nsfw_sources => 'Fontes NSFW (+18)';

  @override
  String get nsfw_sources_show => 'Mostrar em listas de fontes e extensões';

  @override
  String get nsfw_sources_info =>
      'Isso não impede que extensões não oficiais ou potencialmente marcadas incorretamente mostrem conteúdo NSFW (18+) dentro do aplicativo';

  @override
  String get version => 'Versão';

  @override
  String get check_for_update => 'Verificar atualização';

  @override
  String get release_notes => 'Release notes';

  @override
  String get logs_on => 'Ativar registro';

  @override
  String get share_app_logs => 'Compartilhar logs do aplicativo';

  @override
  String get no_app_logs => 'Nenhum arquivo log.txt disponível!';

  @override
  String get failed => 'Falhou!';

  @override
  String n_days_ago(Object days) {
    return '$days dias atrás';
  }

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get a_week_ago => 'Uma semana atrás';

  @override
  String get next_week => 'Próxima semana';

  @override
  String get add_to_library => 'Adicionar à biblioteca';

  @override
  String get remove_from_library_msg =>
      'Take it out of the library? What you read and downloaded stays.';

  @override
  String get completed => 'Concluído';

  @override
  String get ongoing => 'Em andamento';

  @override
  String get on_hiatus => 'Em hiato';

  @override
  String get canceled => 'Cancelado';

  @override
  String get publishing_finished => 'Publicação concluída';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get error => 'Erro';

  @override
  String error_with_message(Object error) {
    return 'Erro: $error';
  }

  @override
  String get no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get set_categories => 'Definir categorias';

  @override
  String get edit => 'Editar';

  @override
  String get in_library => 'Na biblioteca';

  @override
  String get filter_scanlator_groups => 'Filtrar grupos de scanlators';

  @override
  String get reset => 'Redefinir';

  @override
  String get by_chapter_number => 'Por número do capítulo';

  @override
  String get by_episode_number => 'Por número do episódio';

  @override
  String get by_upload_date => 'Por data de upload';

  @override
  String get source_title => 'Título da fonte';

  @override
  String get create_extension => 'Criar extensão';

  @override
  String get developer_mode => 'Modo de programador';

  @override
  String get developer_mode_subtitle =>
      'Mostrar ferramentas de programador de extensões (criar extensão, editar código)';

  @override
  String get choose_extension_language => 'Escolher idioma da extensão';

  @override
  String get lang => 'Idioma';

  @override
  String get base_url => 'URL base';

  @override
  String get api_url_optional => 'URL da API (opcional)';

  @override
  String get icon_url => 'URL do ícone';

  @override
  String get source_icon_url => 'URL do ícone da fonte';

  @override
  String get notes => 'Notas';

  @override
  String get extension_name_example => 'ex: meuAnime';

  @override
  String get language_code_example => 'ex: pt';

  @override
  String get base_url_example => 'ex: https://exemplo.com';

  @override
  String get api_url_example => 'ex: https://api.exemplo.com';

  @override
  String get extension_notes_example => 'ex: esta extensão requer login';

  @override
  String get type => 'Tipo';

  @override
  String get target => 'Destino';

  @override
  String get source_type_single => 'única';

  @override
  String get source_type_multi => 'múltipla';

  @override
  String get source_type_torrent => 'torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado do LNReader';

  @override
  String get source_created_successfully => 'Fonte criada com sucesso';

  @override
  String get source_updated_successfully => 'Source updated successfully';

  @override
  String get source_already_exists => 'A fonte já existe';

  @override
  String get error_when_creating_source => 'Erro ao criar fonte';

  @override
  String get error_when_updating_source => 'Error when updating source';

  @override
  String get cookies_deleted => 'Cookies eliminados!';

  @override
  String get delete_all_cookies => 'Eliminar todos os cookies';

  @override
  String get chapter_number => 'Número do capítulo';

  @override
  String get episode_number => 'Número do episódio';

  @override
  String get share => 'Compartilhar';

  @override
  String n_chapters(num n) {
    return '$n capítulos';
  }

  @override
  String missing_chapters(num count) {
    return 'Faltam $count capítulos';
  }

  @override
  String get no_description => 'Sem descrição';

  @override
  String get resume => 'Continuar';

  @override
  String get read => 'Ler';

  @override
  String get watch => 'Assistir';

  @override
  String get popular => 'Popular';

  @override
  String get open_in_browser => 'Abrir no navegador';

  @override
  String get clear_cookie => 'Limpar cookie';

  @override
  String get show_page_number => 'Mostrar número da página';

  @override
  String get from_library => 'Da biblioteca';

  @override
  String get downloaded_chapter => 'Capítulo baixado';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Pesquisa global';

  @override
  String get color_blend_level => 'Nível de mistura de cores';

  @override
  String current(Object char) {
    return 'Atual $char';
  }

  @override
  String finished(Object char) {
    return 'Finalizado $char';
  }

  @override
  String next(Object char) {
    return 'Próximo $char';
  }

  @override
  String previous(Object char) {
    return 'Anterior $char';
  }

  @override
  String get no_result => 'Sem resultados';

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Excluir';

  @override
  String get start_downloading => 'Iniciar download agora';

  @override
  String get retry => 'Tentar novamente';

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
  String get add_chapters => 'Adicionar Capítulos';

  @override
  String get delete_chapters => 'Excluir Capítulo?';

  @override
  String get local_chapters_files_stay =>
      'The files themselves will not be deleted, so a rescan can bring them back.';

  @override
  String get default0 => 'Padrão';

  @override
  String get total_chapters => 'Total de Capítulos';

  @override
  String get total_episodes => 'Total de episódios';

  @override
  String get import_local_file => 'Importar Arquivo Local';

  @override
  String get import_files => 'Arquivos';

  @override
  String get split_epub_chapters => 'Dividir em capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como uma entrada separada';

  @override
  String get dont_split_epub_chapters => 'Don\'t split';

  @override
  String get nothing_read_recently => 'Nada lido recentemente';

  @override
  String get nothing_watched_recently => 'Nothing watched recently';

  @override
  String get status => 'Status';

  @override
  String get not_started => 'Não iniciado';

  @override
  String get score => 'Pontuação';

  @override
  String get start_date => 'Data de início';

  @override
  String get finish_date => 'Data de conclusão';

  @override
  String get reading => 'Lendo';

  @override
  String get on_hold => 'Em espera';

  @override
  String get dropped => 'Abandonado';

  @override
  String get plan_to_read => 'Planejar para ler';

  @override
  String get re_reading => 'Relendo';

  @override
  String get chapters => 'Capítulos';

  @override
  String get add_tracker => 'Adicionar rastreamento';

  @override
  String get one_tracker => '1 rastreador';

  @override
  String n_tracker(Object n) {
    return '$n rastreadores';
  }

  @override
  String get tracking => 'Rastreamento';

  @override
  String get syncing => 'Sincronizando';

  @override
  String get sync_logged => 'Login bem-sucedido';

  @override
  String get syncing_subtitle =>
      'Sincroniza o teu progresso em vários dispositivos através de um servidor auto-hospedado.';

  @override
  String get last_sync => 'Última sincronização às: ';

  @override
  String get sync_login_browser => 'Iniciar sessão com o navegador';

  @override
  String get sync_server => 'Endereço do servidor de sincronização';

  @override
  String get sync_starting => 'Iniciar a sincronização...';

  @override
  String get sync_finished => 'Sincronização concluída';

  @override
  String get sync_failed => 'A sincronização falhou';

  @override
  String get sync_restore_in_progress =>
      'Sincronização ignorada — restauro em curso';

  @override
  String sync_progress_percent(Object percent) {
    return 'A sincronizar… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'A sincronizar…';

  @override
  String get sync_button_sync => 'Sincronizar progresso';

  @override
  String get sync_button_upload => 'Apenas enviar';

  @override
  String get sync_button_upload_info =>
      'Esta operação substituirá completamente os dados remotos pelos dados locais!';

  @override
  String get sync_button_download => 'Apenas baixar';

  @override
  String get sync_button_download_info =>
      'Esta operação substituirá completamente os dados locais pelos dados remotos!';

  @override
  String get sync_status_not_configured => 'Não conectado';

  @override
  String get sync_status_checking => 'A verificar ligação...';

  @override
  String get sync_status_connected => 'Conectado';

  @override
  String get sync_status_unauthorized =>
      'Sessão expirada, inicie sessão novamente';

  @override
  String get sync_status_unreachable => 'Servidor inacessível';

  @override
  String get sync_section_general => 'Geral';

  @override
  String get sync_on => 'Ativar sincronização';

  @override
  String get sync_auto => 'Sincronização automática';

  @override
  String get sync_auto_warning =>
      'A sincronização automática é atualmente um recurso experimental!';

  @override
  String get sync_auto_off => 'Desativado';

  @override
  String get sync_auto_5_minutes => 'A cada 5 minutos';

  @override
  String get sync_auto_10_minutes => 'A cada 10 minutos';

  @override
  String get sync_auto_30_minutes => 'A cada 30 minutos';

  @override
  String get sync_auto_1_hour => 'A cada 1 hora';

  @override
  String get sync_auto_3_hours => 'A cada 3 horas';

  @override
  String get sync_auto_6_hours => 'A cada 6 horas';

  @override
  String get sync_auto_12_hours => 'A cada 12 horas';

  @override
  String get dialog_confirm => 'Confirmar';

  @override
  String get description => 'Descrição';

  @override
  String get reorder_navigation => 'Personalizar navegação';

  @override
  String get reorder_navigation_description =>
      'Reorganize e ajuste cada navegação conforme suas necessidades.';

  @override
  String get floating_navigation_bar => 'Barra de navegação flutuante';

  @override
  String get floating_navigation_bar_description =>
      'Uma cápsula flutuante em vez da barra de navegação fixa.';

  @override
  String get show_updates_badge => 'Mostrar emblema no ícone de Atualizações';

  @override
  String get show_updates_badge_description =>
      'Conta os capítulos encontrados desde a última vez que abriu Atualizações.';

  @override
  String get full_screen_player => 'Usar tela cheia';

  @override
  String get full_screen_player_info =>
      'Usar automaticamente tela cheia ao reproduzir um vídeo.';

  @override
  String episode_progress(Object n) {
    return 'Progresso: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n episódios';
  }

  @override
  String missing_episodes(num count) {
    return 'Faltam $count episódios';
  }

  @override
  String get manga_sources => 'Fontes de Manga';

  @override
  String get anime_sources => 'Fontes de Anime';

  @override
  String get novel_sources => 'Fontes de novels';

  @override
  String get anime_extensions => 'Extensões de Anime';

  @override
  String get manga_extensions => 'Extensões de Manga';

  @override
  String get novel_extensions => 'Extensões de novels';

  @override
  String get extension_settings => 'Configurações de extensão';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'Você ainda não tem categorias';

  @override
  String get watching => 'Assistindo';

  @override
  String get plan_to_watch => 'Planejar para assistir';

  @override
  String get re_watching => 'Reassistindo';

  @override
  String get episodes => 'Episódios';

  @override
  String get download => 'Baixar';

  @override
  String get new_update_available => 'Nova atualização disponível';

  @override
  String get searching_for_updates => 'Procurando por atualizações...';

  @override
  String get no_new_updates_available => 'Sem novas atualizações disponíveis';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String uninstall_extension(Object ext) {
    return 'Desinstalar a extensão $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Toque duas vezes para pesquisar todos os $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Mostrar dica de pesquisa por toque duplo';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Mostra uma dica nos destinos Manga/Anime/Novela explicando que o toque duplo abre a pesquisa global.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" já está na sua biblioteca através de $source.';
  }

  @override
  String get add_anyway => 'Adicionar mesmo assim';

  @override
  String get extension_detail => 'Detalhe da extensão';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar à tela';

  @override
  String get scale_type_stretch => 'Esticar';

  @override
  String get scale_type_fit_width => 'Ajustar à largura';

  @override
  String get scale_type_fit_height => 'Ajustar à altura';

  @override
  String get scale_type_original_size => 'Tamanho original';

  @override
  String get scale_type_smart_fit => 'Ajuste inteligente';

  @override
  String get page_preload_amount => 'Quantidade de páginas a pré-carregar';

  @override
  String get page_preload_amount_subtitle =>
      'A quantidade de páginas a serem pré-carregadas durante a leitura. Valores mais altos resultarão em uma experiência de leitura mais suave, mas aumentam o uso de cache e rede.';

  @override
  String get image_loading_error => 'Esta imagem não pôde ser carregada';

  @override
  String get add_episodes => 'Adicionar Episódios';

  @override
  String get video_quality => 'Qualidade';

  @override
  String get video_subtitle => 'Legenda';

  @override
  String get check_for_extension_updates =>
      'Verificar atualizações de extensão';

  @override
  String get auto_extensions_updates => 'Atualizações automáticas de extensões';

  @override
  String get auto_extensions_updates_subtitle =>
      'Atualizará automaticamente a extensão quando uma nova versão estiver disponível.';

  @override
  String get check_for_app_updates =>
      'Verificar atualizações da aplicação ao iniciar';

  @override
  String get reading_mode => 'Modo de leitura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_color => 'Cor de fundo';

  @override
  String get white => 'Branco';

  @override
  String get black => 'Preto';

  @override
  String get grey => 'Cinza';

  @override
  String get automaic => 'Automático';

  @override
  String get load_more => 'Carregar mais';

  @override
  String get cancel_all_for_this_series => 'Cancelar tudo para esta série';

  @override
  String get move_to_top => 'Mover para o topo';

  @override
  String get move_series_to_top => 'Mover série para o topo';

  @override
  String get move_to_bottom => 'Mover para o fim';

  @override
  String get move_series_to_bottom => 'Mover série para o fim';

  @override
  String get login => 'Entrar';

  @override
  String login_into(Object tracker) {
    return 'Entrar em $tracker';
  }

  @override
  String get email_adress => 'Endereço de Email';

  @override
  String get wrong_email_or_password => 'Wrong email or password';

  @override
  String get password => 'Senha';

  @override
  String log_out_from(Object tracker) {
    return 'Sair de $tracker?';
  }

  @override
  String get log_out => 'Sair';

  @override
  String get update_pending => 'Atualização pendente';

  @override
  String get update_all => 'Atualizar tudo';

  @override
  String get backup_and_restore => 'Backup e restauração';

  @override
  String get create_backup => 'Criar backup';

  @override
  String get restore_backup => 'Restaurar backup';

  @override
  String get encrypt_backups => 'Encriptar cópias de segurança';

  @override
  String get encrypt_backups_info =>
      'Proteger cópias com palavra-passe através de encriptação AES';

  @override
  String get no_secure_storage => 'Armazenamento seguro não encontrado';

  @override
  String get no_keyring_warning =>
      'Este sistema não possui serviço de porta-chaves (ex. gnome-keyring ou kwallet no Linux), pelo que a palavra-passe não pode ser guardada com segurança.\n\nGuardar sem encriptação na base de dados local?';

  @override
  String get enter_backup_password => 'Introduza a palavra-passe da cópia';

  @override
  String get incorrect_password_try_again =>
      'Palavra-passe incorreta, tente novamente.';

  @override
  String get set_backup_password => 'Criar palavra-passe para a cópia';

  @override
  String get confirm_password => 'Confirmar palavra-passe';

  @override
  String get passwords_do_not_match => 'As palavras-passe não coincidem';

  @override
  String get password_required_to_restore =>
      'É necessária uma palavra-passe para restaurar esta cópia.';

  @override
  String get backup_frequency => 'Frequência de backup';

  @override
  String get backup_location => 'Local de backup';

  @override
  String get backup_and_restore_warning_info =>
      'Você deve manter cópias dos backups em outros lugares também';

  @override
  String get library_entries => 'Entradas da biblioteca';

  @override
  String get chapters_and_episode => 'Capítulos e episódios';

  @override
  String get every_6_hours => 'A cada 6 horas';

  @override
  String get every_12_hours => 'A cada 12 horas';

  @override
  String get daily => 'Diariamente';

  @override
  String get every_2_days => 'A cada 2 dias';

  @override
  String get weekly => 'Semanalmente';

  @override
  String get restore_backup_warning_title =>
      'Restaurar um backup sobrescreverá todos os dados existentes.\n\nContinuar restaurando?';

  @override
  String get restore_sync_question_title => 'Sincronizar este restauro?';

  @override
  String get restore_sync_question_message_replace =>
      'This device is connected to a sync server. Upload this restored library to it now? It will overwrite what your other devices have. If not, nothing is uploaded.';

  @override
  String get restore_sync_question_message_merge =>
      'This device is connected to a sync server. Sync the changes this restore made now? Newer data on the server and your other devices is kept. If not, they go up with the next sync.';

  @override
  String get restore_sync_question_skip => 'Not now';

  @override
  String get restore_sync_question_confirm => 'Sim, sincronizar';

  @override
  String get restore_sync_disabled_question_title =>
      'A sincronização está desativada';

  @override
  String get restore_sync_disabled_question_message =>
      'A sincronização está desligada. Pretende ligá-la e enviar os dados restaurados?';

  @override
  String get restore_sync_question_reenable => 'Sim, reativar e sincronizar';

  @override
  String get restore_sync_question_keep_disabled => 'Manter desativada';

  @override
  String get restore_sync_uploading =>
      'A sincronizar dados restaurados com o servidor…';

  @override
  String get restore_sync_upload_success =>
      'Dados restaurados sincronizados com o servidor';

  @override
  String get services => 'Serviços';

  @override
  String get tracking_warning_info =>
      'Sincronização unidirecional para atualizar o progresso do capítulo em serviços de rastreamento. Configure o rastreamento para entradas individuais a partir de seu botão de rastreamento.';

  @override
  String get use_page_tap_zones => 'Usar zonas de toque de página';

  @override
  String get manage_trackers => 'Gerenciar rastreadores';

  @override
  String get restore => 'Restaurar';

  @override
  String get backups => 'Backups';

  @override
  String get by_scanlator => 'Por scanlator';

  @override
  String get by_name => 'Por nome';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Auto rolagem';

  @override
  String get auto_scroll_continuous_only =>
      'Only while reading in continuous mode';

  @override
  String get chapter_load_offline_hint =>
      'Can\'t reach the source. Downloaded chapters can be read offline.';

  @override
  String get video_audio => 'Áudio';

  @override
  String get video_audio_info =>
      'Idiomas preferidos, correção de tom, canais de áudio';

  @override
  String get player => 'Jogador';

  @override
  String get markEpisodeAsSeenSetting =>
      'Em que ponto marcar o episódio como visto';

  @override
  String get mark_duplicate_chapters_read =>
      'Marcar números de capítulos duplicados como lidos';

  @override
  String get skip_read_chapters => 'Ignorar capítulos lidos';

  @override
  String get skip_read_chapters_subtitle =>
      'O capítulo seguinte e o anterior saltam os que já foram lidos.';

  @override
  String get skip_filtered_chapters => 'Ignorar capítulos filtrados';

  @override
  String get skip_duplicate_chapters => 'Ignorar capítulos duplicados';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Ler uma cópia de cada número de capítulo, da mesma scanlator sempre que houver.';

  @override
  String get default_skip_intro_length =>
      'Duração padrão para pular a introdução';

  @override
  String get default_playback_speed_length =>
      'Duração padrão da velocidade de reprodução';

  @override
  String get updateProgressAfterReading => 'Atualizar progresso após a leitura';

  @override
  String get no_sources_installed => 'Nenhuma fonte instalada!';

  @override
  String get show_extensions => 'mostrar extensões';

  @override
  String get default_skip_forward_skip_length =>
      'Comprimento padrão do salto para frente';

  @override
  String get enable_auto_skip => 'Ativar auto skip';

  @override
  String get aniskip_button_timeout => 'Tempo limite do botão';

  @override
  String get skip_opening => 'Pular abertura';

  @override
  String get skip_ending => 'Pular encerramento';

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
  String get fullscreen => 'Tela cheia';

  @override
  String get fullscreen_wayland_info =>
      'No Wayland, não é aplicado ao abrir: pôr a janela em ecrã inteiro pode bloquear a aplicação (um erro do Flutter).';

  @override
  String get update_library => 'Atualizar biblioteca';

  @override
  String get update_category => 'Update category';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'Atualizando biblioteca ($cur / $max) - Falha: $failed';
  }

  @override
  String get library_update_running => 'A library update is already running';

  @override
  String get next_chapter => 'Próximo capítulo';

  @override
  String get next_5_chapters => 'Próximos 5 capítulos';

  @override
  String get next_10_chapters => 'Próximos 10 capítulos';

  @override
  String get next_25_chapters => 'Próximos 25 capítulos';

  @override
  String get all_chapters => 'Todos os capítulos';

  @override
  String get next_episode => 'Próximo episódio';

  @override
  String get next_5_episodes => 'Próximos 5 episódios';

  @override
  String get next_10_episodes => 'Próximos 10 episódios';

  @override
  String get next_25_episodes => 'Próximos 25 episódios';

  @override
  String get all_episodes => 'Todos os episódios';

  @override
  String get cover_saved => 'Capa salva';

  @override
  String get cover_save_failed => 'Could not save the cover';

  @override
  String get cover_share_failed => 'Could not share the cover';

  @override
  String get set_as_cover => 'Definir como capa';

  @override
  String get use_this_as_cover_art => 'Usar isso como arte de capa?';

  @override
  String get save => 'Salvar';

  @override
  String get picture_saved => 'Imagem salva';

  @override
  String get picture_saved_to_photos => 'Picture saved to Photos';

  @override
  String get cover_updated => 'Capa atualizada';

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
  String get include_subtitles => 'Incluir legendas';

  @override
  String get blend_mode_default => 'Padrão';

  @override
  String get blend_mode_multiply => 'Multiplicar';

  @override
  String get blend_mode_screen => 'Tela';

  @override
  String get blend_mode_overlay => 'Sobreposição';

  @override
  String get blend_mode_colorDodge => 'Dodge de Cor';

  @override
  String get blend_mode_lighten => 'Clarear';

  @override
  String get blend_mode_colorBurn => 'Queimar Cor';

  @override
  String get blend_mode_darken => 'Escurecer';

  @override
  String get blend_mode_difference => 'Diferença';

  @override
  String get blend_mode_saturation => 'Saturação';

  @override
  String get blend_mode_softLight => 'Luz Suave';

  @override
  String get blend_mode_plus => 'Mais';

  @override
  String get blend_mode_exclusion => 'Exclusão';

  @override
  String get custom_color_filter => 'Filtro de cor personalizado';

  @override
  String get color_filter_blend_mode => 'Modo de mistura do filtro de cor';

  @override
  String get enable_all => 'Ativar tudo';

  @override
  String get disable_all => 'Desativar tudo';

  @override
  String get font => 'Tipo de letra';

  @override
  String font_download_failed(String name) {
    return 'Could not download the font $name';
  }

  @override
  String get color => 'Cor';

  @override
  String get font_size => 'Tamanho da fonte';

  @override
  String get text => 'Texto';

  @override
  String get border => 'Borda';

  @override
  String get background => 'Fundo';

  @override
  String get no_subtite_warning_message =>
      'Não tem efeito porque não há faixas de legendas neste vídeo';

  @override
  String get grid_size => 'Tamanho da grade';

  @override
  String n_per_row(Object n) {
    return '$n por linha';
  }

  @override
  String get horizontal_continious => 'Contínuo horizontal';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Ativar legendas';

  @override
  String get subtitles_on_by_default_info =>
      'Se desativado, os episódios começam sem legendas até escolher uma faixa.';

  @override
  String get use_libass => 'Ativar libass';

  @override
  String get use_libass_info =>
      'Usar renderização de legendas baseada em libass para backend nativo.';

  @override
  String get override_ass_subtitles => 'Usar o meu estilo de legendas';

  @override
  String get override_ass_subtitles_info =>
      'Aplica o seu tamanho e cores a todas as legendas, incluindo ASS. Se desativado, as legendas usam o estilo predefinido';

  @override
  String get torrent_stream => 'Stream de Torrent';

  @override
  String get add_torrent => 'Adicionar torrent';

  @override
  String get enter_torrent_hint_text =>
      'Insira o URL do arquivo magnet ou torrent';

  @override
  String get torrent_url => 'URL do torrent';

  @override
  String get or => 'OU';

  @override
  String get advanced => 'Avançado';

  @override
  String get advanced_info => 'Configuração mpv';

  @override
  String n_hour_ago(Object hour) {
    return 'há $hour hora';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'há $hours horas';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'há $minute minuto';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'há $minutes minutos';
  }

  @override
  String n_day_ago(Object day) {
    return 'há $day dia';
  }

  @override
  String get now => 'agora';

  @override
  String library_last_updated(Object lastUpdated) {
    return 'Biblioteca última atualização: $lastUpdated';
  }

  @override
  String get data_and_storage => 'Dados e armazenamento';

  @override
  String get download_location_info => 'Usado para downloads de capítulos';

  @override
  String get storage => 'Armazenamento';

  @override
  String get clear_chapter_and_episode_cache =>
      'Limpar cache de capítulos e episódios';

  @override
  String get cache_cleared => 'Cache limpo';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Limpar cache de capítulo/episódio ao iniciar o aplicativo';

  @override
  String get app_settings => 'Configurações do aplicativo';

  @override
  String get sources_settings => 'Configurações de fontes';

  @override
  String get include_sensitive_settings =>
      'Incluir configurações sensíveis (ex: tokens de login do tracker)';

  @override
  String get backup_tokens_unencrypted_note =>
      'Tracker logins are saved in this backup as readable text. Turn on Encrypt backups to protect them.';

  @override
  String get create => 'Criar';

  @override
  String get downloads_are_limited_to_wifi =>
      'Os downloads estão limitados apenas ao Wi-Fi';

  @override
  String get recommendations => 'Recomendações';

  @override
  String get manga_extensions_repo => 'Repositório de extensões de mangás';

  @override
  String get anime_extensions_repo => 'Repositório de extensões de animes';

  @override
  String get novel_extensions_repo => 'Repositório de extensões de romances';

  @override
  String get android_proxy_server =>
      'Servidor proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obter servidor de sincronização aqui';

  @override
  String get undefined => 'Indefinido';

  @override
  String get empty_extensions_repo =>
      'Você não tem nenhum URL de repositório aqui';

  @override
  String get add_extensions_repo => 'Adicionar URL do repositório';

  @override
  String get remove_extensions_repo => 'Remover URL do repositório';

  @override
  String get manage_manga_repo_urls =>
      'Gerenciar URLs do repositório de mangás';

  @override
  String get manage_anime_repo_urls =>
      'Gerenciar URLs do repositório de animes';

  @override
  String get manage_novel_repo_urls =>
      'Gerenciar URLs do repositório de romances';

  @override
  String get url_cannot_be_empty => 'A URL não pode estar vazia';

  @override
  String get repo_url => 'URL do repositório';

  @override
  String get invalid_url_format => 'Formato de URL inválido';

  @override
  String get repo_url_hint => 'A repository index or its site address';

  @override
  String get invalid_repo_source => 'Invalid source - remove it';

  @override
  String get clear_all_sources => 'Limpar todas as fontes';

  @override
  String get clear_all_sources_msg =>
      'Isso limpará completamente todas as fontes do aplicativo.';

  @override
  String get clear_all_sources_confirm =>
      'This erases every source, including installed extensions and any you wrote in the code editor. This cannot be undone. Continue?';

  @override
  String get sources_cleared => 'Fontes limpas!';

  @override
  String get repo_added => 'Repositório de fontes adicionado!';

  @override
  String get repo_already_exists => 'O repositório já existe!';

  @override
  String get add_repo => 'Adicionar repositório?';

  @override
  String get add_repo_sources_to_add =>
      'Listas de extensões que serão adicionadas:';

  @override
  String get add_repo_warning =>
      'As extensões destes repositórios rodam dentro do app. Adicione só repositórios em que você confia.';

  @override
  String get genre_search_library => 'Pesquisar gênero na biblioteca';

  @override
  String get genre_search_source => 'Explorar na fonte';

  @override
  String get source_not_added => 'A fonte não está instalada!';

  @override
  String get chapter_has_no_text => 'This chapter has no text.';

  @override
  String get load_own_subtitles => 'Carregar suas próprias legendas...';

  @override
  String get search_subtitles => 'Pesquisar legendas online...';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositório não é um índice de extensões suportado.';

  @override
  String get adding_repo => 'Adding the repository...';

  @override
  String get repo_unreachable =>
      'Could not reach the repository. Check your connection.';

  @override
  String get end_of_chapter => 'Fim do capítulo';

  @override
  String get chapter_completed => 'Capítulo concluído';

  @override
  String get continue_to_next_chapter =>
      'Continue rolando para ler o próximo capítulo';

  @override
  String get no_next_chapter => 'Nenhum próximo capítulo';

  @override
  String get nothing_to_resume => 'Nothing to resume yet';

  @override
  String get you_have_finished_reading => 'Você terminou de ler';

  @override
  String get return_to_the_list_of_chapters => 'Retornar à lista de capítulos';

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleração de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Ative/desative se estiver enfrentando bugs ou travamentos';

  @override
  String get track_library_navigate => 'Ir para entrada local existente';

  @override
  String get track_library_add => 'Adicionar à biblioteca local';

  @override
  String get track_library_add_confirm =>
      'Adicionar item rastreado à biblioteca local';

  @override
  String get track_library_not_logged =>
      'Faça login no rastreador correspondente para usar este recurso!';

  @override
  String get tracker_not_signed_in =>
      'Not signed in. Sign in under Settings > Tracking.';

  @override
  String get tracker_tab_series_movies => 'Series and movies';

  @override
  String get track_library_switch => 'Mudar para outro rastreador';

  @override
  String get go_back => 'Voltar';

  @override
  String get enable_discord_rpc => 'Ativar Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Ocultar Discord RPC no modo Incógnito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Mostrar capítulo atual no Discord (requer reinicialização)';

  @override
  String get rpc_show_title => 'Mostrar título atual no Discord';

  @override
  String get rpc_show_cover_image => 'Mostrar imagem de capa atual no Discord';

  @override
  String get enable_mpv => 'Ativar shaders / scripts mpv';

  @override
  String get custom_buttons_need_mpv =>
      'Custom buttons run only while this is on. Tap to open Advanced.';

  @override
  String get mpv_info => 'Suporta scripts .js em mpv/scripts/';

  @override
  String get mpv_redownload => 'Baixar novamente arquivos de configuração mpv';

  @override
  String get mpv_redownload_info =>
      'Substitui arquivos de configuração antigos por novos!';

  @override
  String get mpv_download =>
      'Arquivos de configuração MPV são necessários!\nBaixar agora?';

  @override
  String get mpv_reset_message =>
      'This replaces mpv.conf, input.conf, the shaders and the scripts with the ones that ship with the app. Your changes to them are lost.';

  @override
  String get mpv_config_ready => 'MPV config files are ready';

  @override
  String get mpv_config_folder_failed =>
      'Could not open the mpv folder. Check that the app may use storage.';

  @override
  String get custom_buttons => 'Botões personalizados';

  @override
  String get custom_buttons_info =>
      'Executar código lua com botões personalizados';

  @override
  String get custom_buttons_edit => 'Editar botões personalizados';

  @override
  String get custom_buttons_add => 'Adicionar botão personalizado';

  @override
  String get custom_buttons_added => 'Botão personalizado adicionado!';

  @override
  String get custom_buttons_delete => 'Excluir botão personalizado';

  @override
  String get custom_buttons_text => 'Texto do botão';

  @override
  String get custom_buttons_text_req => 'Texto do botão obrigatório';

  @override
  String get custom_buttons_js_code => 'Código lua';

  @override
  String get custom_buttons_js_code_req => 'Código lua obrigatório';

  @override
  String get custom_buttons_js_code_long =>
      'Código lua (em pressionamento longo)';

  @override
  String get custom_buttons_startup => 'Código lua (na inicialização)';

  @override
  String get custom_buttons_add_warning =>
      'Este botão executa o código Lua abaixo no player de vídeo, que pode acessar seus arquivos e executar programas. Adicione-o só se confiar na origem deste link.';

  @override
  String get decoder => 'Decodificador';

  @override
  String get decoder_info =>
      'Decodificação de hardware, formato de pixel, debanding';

  @override
  String get enable_gpu_next => 'Ativar gpu-next (apenas Android)';

  @override
  String get enable_gpu_next_info =>
      'Um novo mecanismo de renderização de vídeo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'None';

  @override
  String get use_yuv420p => 'Usar formato de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Pode corrigir telas pretas em alguns codecs de vídeo, também pode melhorar o desempenho às custas da qualidade';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_preferred_languages_info =>
      'Idioma(s) de áudio para selecionar por padrão em um vídeo com múltiplos fluxos de áudio, códigos de idioma de 2/3 letras (ex: pt, en, es). Múltiplos valores podem ser delimitados por vírgula.';

  @override
  String get enable_audio_pitch_correction => 'Ativar correção de tom de áudio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Impede que o áudio fique agudo em velocidades mais rápidas e grave em velocidades mais lentas';

  @override
  String get audio_channels => 'Canais de áudio';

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
  String get volume_boost_cap => 'Limite de amplificação de volume';

  @override
  String get internal_player => 'Reprodutor interno';

  @override
  String get internal_player_info => 'Progresso, controles, orientação';

  @override
  String get subtitle_delay_text => 'Atraso de legendas';

  @override
  String get subtitle_delay => 'Atraso (ms)';

  @override
  String get audio_delay => 'Atraso do áudio (ms)';

  @override
  String get audio_delay_subtitle =>
      'Reproduz o som mais tarde (positivo) ou mais cedo (negativo) do que a imagem. Mantém-se de um episódio para o seguinte.';

  @override
  String get subtitle_speed => 'Velocidade';

  @override
  String get tracks => 'Faixas';

  @override
  String get playback_speed => 'Velocidade de reprodução';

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
  String get video_fit => 'Ajustar';

  @override
  String get calendar => 'Calendário';

  @override
  String get calendar_no_data => 'Ainda não há dados.';

  @override
  String get calendar_info =>
      'O calendário só pode prever o próximo upload de capítulo com base nos uploads anteriores. Alguns dados podem não ser 100% precisos!';

  @override
  String in_n_day(Object days) {
    return 'em $days dia';
  }

  @override
  String in_n_days(Object days) {
    return 'em $days dias';
  }

  @override
  String get clear_library => 'Limpar biblioteca';

  @override
  String get clear_library_desc =>
      'Escolha limpar todas as entradas de manga, anime e/ou novel';

  @override
  String get watch_order => 'Ordem de visualização';

  @override
  String get watch_order_role_current => 'Atual';

  @override
  String get watch_order_role_previous => 'Anterior';

  @override
  String get watch_order_role_next => 'Próximo';

  @override
  String get watch_order_source_release_order => 'Ordem de lançamento';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name por $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Coleção oficial do Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Coleção do Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Temporadas de $title';
  }

  @override
  String get watch_order_select_source => 'Fonte da ordem';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episódio $number';
  }

  @override
  String get sequels => 'Sequências';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Nota $rating';
  }

  @override
  String get local_folder_structure => 'Estrutura de uma pasta local';

  @override
  String get local_folder => 'Pastas locais';

  @override
  String get add_local_folder => 'Adicionar pasta local';

  @override
  String get rescan_local_folder => 'Reescanear todas as pastas locais agora';

  @override
  String get clear_local_library => 'Limpar biblioteca local';

  @override
  String get clear_local_library_desc =>
      'Remover pastas e arquivos locais da biblioteca.';

  @override
  String get clear_local_library_msg =>
      'Isto removerá as pastas e arquivos da biblioteca sem apagar ficheiros do disco.';

  @override
  String get custom => 'Personalizado';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Falha ao criar CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Erro ao ler capa: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Erro ao ler metadados: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Erro ao ler capa do capítulo: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Erro ao ler capa do arquivo: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Erro ao obter biblioteca local: $error';
  }

  @override
  String get export_metadata => 'Exportar metadados';

  @override
  String get exported => 'Exportado';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Falha ao exportar metadados: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Não foi possível iniciar o servidor Webview para Cloudflare.';

  @override
  String get cloudflare_add_bypass_url =>
      'Cloudflare check. Add a bypass URL in Settings > General.';

  @override
  String cloudflare_verification_required(int code) {
    return 'Cloudflare verification required (HTTP $code)';
  }

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirou';
  }

  @override
  String get video_list_empty => 'A lista de vídeos está vazia';

  @override
  String could_not_launch_url(Object url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get text_align => 'Alinhamento do texto';

  @override
  String get text_align_left => 'Align left';

  @override
  String get text_align_center => 'Align center';

  @override
  String get text_align_right => 'Align right';

  @override
  String get text_align_justify => 'Justify';

  @override
  String get line_height => 'Altura da linha';

  @override
  String get show_scroll_percentage => 'Mostrar porcentagem de rolagem';

  @override
  String get remove_extra_paragraph_spacing =>
      'Remover espaçamento extra de parágrafos';

  @override
  String select_label_color(Object label) {
    return 'Selecionar cor de $label';
  }

  @override
  String get default_user_agent => 'Agente do usuário padrão';

  @override
  String get forceLandscapeMode => 'Forçar modo paisagem';

  @override
  String get forceLandscapeModeSubtitle =>
      'Força o player a usar a orientação de paisagem.';

  @override
  String get remember_player_volume => 'Memorizar volume';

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
      'Iniciar cada episódio com o volume em que o anterior terminou.';

  @override
  String get remember_player_brightness => 'Memorizar brilho';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Provedor DNS';

  @override
  String get tracked => 'Rastreado';

  @override
  String get auth_unlock_msg => 'Autentique-se para desbloquear Mangayomi';

  @override
  String get app_locked => 'Mangayomi está bloqueado';

  @override
  String get authenticating => 'Autenticando...';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get security => 'Segurança';

  @override
  String get auth_to_change_security_setting =>
      'Autentique-se para alterar as configurações de segurança';

  @override
  String get auth_locked_out =>
      'Too many attempts. Wait a moment, or unlock your device with its passcode first.';

  @override
  String get auth_failed => 'Couldn\'t verify it\'s you. Try again.';

  @override
  String get app_lock => 'Bloqueio do aplicativo';

  @override
  String get app_lock_delay => 'Bloquear após';

  @override
  String get app_lock_delay_immediately => 'Sair da aplicação';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min fora';
  }

  @override
  String get app_lock_delay_launch_only => 'Apenas ao iniciar a aplicação';

  @override
  String get secure_screen => 'Ecrã seguro';

  @override
  String get secure_screen_subtitle =>
      'Ocultar a aplicação no seletor de aplicações e, no Android, das capturas e gravações de ecrã.';

  @override
  String get secure_screen_never => 'Nunca';

  @override
  String get secure_screen_incognito => 'No modo incógnito';

  @override
  String get secure_screen_always => 'Sempre';

  @override
  String get background_work => 'Trabalho em segundo plano';

  @override
  String get background_work_in_progress => 'A trabalhar…';

  @override
  String get background_downloading => 'A baixar';

  @override
  String get background_updating_library => 'A atualizar a biblioteca';

  @override
  String get background_restoring => 'A restaurar backup';

  @override
  String get background_syncing => 'A sincronizar';

  @override
  String get background_cancel_downloads => 'Cancelar downloads';

  @override
  String get background_stop_update => 'Parar atualização';

  @override
  String get hide_notification_content => 'Ocultar conteúdo das notificações';

  @override
  String get hide_notification_content_subtitle =>
      'As notificações indicam o que a aplicação está a fazer, sem mencionar séries ou capítulos.';

  @override
  String get require_biometric_or_device_credential =>
      'Requer autenticação biométrica ou credenciais do dispositivo para abrir o aplicativo';

  @override
  String get biometric_or_device_credential_not_available =>
      'A autenticação biométrica não está disponível neste dispositivo';

  @override
  String get app_lock_description =>
      'Quando o bloqueio do aplicativo está ativado, você será solicitado a se autenticar\na cada vez que você abrir o aplicativo ou retornar do fundo.';

  @override
  String get keep_screen_on => 'Manter a tela ligada';

  @override
  String get webtoon_side_padding => 'Espaçamento lateral da Webtoon';

  @override
  String get show_page_gaps => 'Mostrar espaços de página';

  @override
  String get invert_colors => 'Inverter cores';

  @override
  String get grayscale => 'Escala de cinzas';

  @override
  String get brightness => 'Brilho';

  @override
  String get video_filters => 'Filtros de vídeo';

  @override
  String get video_filter_contrast => 'Contraste';

  @override
  String get video_filter_saturation => 'Saturação';

  @override
  String get video_filter_gamma => 'Gama';

  @override
  String get video_filter_hue => 'Matiz';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Contraste';

  @override
  String get saturation => 'Saturação';

  @override
  String get navigation_layout => 'Layout de navegação';

  @override
  String get nav_layout_default => 'Padrão';

  @override
  String get nav_layout_l_shaped => 'Em forma de L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Borda';

  @override
  String get nav_layout_right_and_left => 'Direita e esquerda';

  @override
  String get nav_layout_disabled => 'Desabilitado';

  @override
  String get color_enhancements => 'Aprimoramentos de cor';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Média por título';

  @override
  String get completion_rate => 'Taxa de conclusão';

  @override
  String get watching_time => 'Tempo assistido';

  @override
  String get reading_time => 'Tempo de leitura';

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
  String get read_percentage => 'Percentual de leitura';

  @override
  String get entries => 'Entradas';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Baixe e configure o servidor proxy necessário para usar extensões Mihon.';

  @override
  String get mihon_proxy_server => 'Servidor proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Baixe o pacote do servidor proxy antes de usar as extensões Mihon. Inclui JRE e JAR do servidor.';

  @override
  String get checking_files => 'Verificando arquivos';

  @override
  String get files_installed => 'Arquivos instalados';

  @override
  String get files_missing => 'Arquivos faltando';

  @override
  String get update_files => 'Atualizar arquivos';

  @override
  String get up_to_date => 'Atualizado';

  @override
  String get detect_files_in_selected_folder =>
      'Detectar arquivos na pasta selecionada';

  @override
  String get preparing_download => 'Preparando download...';

  @override
  String get install_location => 'Local de instalação';

  @override
  String get jre_executable => 'Executável JRE';

  @override
  String get extension_server_jar => 'JAR do servidor de extensões';

  @override
  String get installed_version => 'Versão instalada';

  @override
  String get latest_version => 'Versão mais recente';

  @override
  String get set_proxy_address => 'Definir endereço do proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'Nenhuma versão mais recente do servidor proxy disponível.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Não foi possível verificar atualizações do servidor proxy.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      'Nenhum pacote de servidor de extensões disponível para esta plataforma.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'O pacote baixado não contém os arquivos esperados.';

  @override
  String get extension_server_files_ready =>
      'Arquivos do servidor de extensões prontos.';

  @override
  String get select_extension_server_folder =>
      'Selecionar pasta do servidor de extensões';

  @override
  String get selected_folder_does_not_exist =>
      'A pasta selecionada não existe.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Nenhum arquivo encontrado na pasta selecionada.';

  @override
  String get extension_server_files_linked =>
      'Arquivos do servidor vinculados.';

  @override
  String get extension_server_action_failed =>
      'That did not work. Check your connection and that the folder is writable, then try again.';

  @override
  String get proxy_server_ip_hint =>
      'IP do servidor (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Não configurado';

  @override
  String get start_server_on_launch => 'Iniciar servidor ao arrancar';

  @override
  String get runtime_status => 'Estado do runtime';

  @override
  String get running => 'Em execução';

  @override
  String get stopped => 'Parado';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Parar';

  @override
  String get webview => 'Webview';

  @override
  String get tts => 'Conversão de texto em fala';

  @override
  String get tts_speed => 'Velocidade';

  @override
  String get tts_pitch => 'Tom';

  @override
  String get tts_read_on => 'Read on into the next chapter';

  @override
  String get tts_language => 'Linguagem';

  @override
  String get tts_stop => 'Parar';

  @override
  String get tts_play => 'Reproduzir';

  @override
  String get tts_pause => 'Pausa';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Próxima frase';

  @override
  String tts_error(String message) {
    return 'Read aloud failed: $message';
  }

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Parágrafo $current de $total';
  }

  @override
  String get tts_default => 'Padrão';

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
  String get webtoon_disable_zoom_out => 'Desativar zoom out do Webtoon';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Toque duplo para zoom no Webtoon';

  @override
  String get navigate_to_pan => 'Navegar para arrastar';

  @override
  String get navigate_to_pan_subtitle =>
      'Mover a imagem ampliada antes de mudar de página';

  @override
  String get split_wide_pages => 'Dividir páginas duplas';

  @override
  String get split_tall_images => 'Dividir imagens altas';

  @override
  String get split_tall_images_subtitle =>
      'Webtoon: mostra imagens muito altas em fatias, descodificadas uma de cada vez, para usar menos memória. Não com Recortar margens.';

  @override
  String get dual_page_invert => 'Inverter metades de páginas cortadas';

  @override
  String get dual_page_rotate_to_fit => 'Rotacionar para caber';

  @override
  String get dual_page_rotate_to_fit_invert => 'Inverter direção de rotação';

  @override
  String get double_page_single_first_page => 'Primeira página individual';

  @override
  String get double_page_single_first_page_subtitle =>
      'Mostrar a primeira página sozinha no modo de página dupla';

  @override
  String get double_page_auto => 'Página dupla automática';

  @override
  String get double_page_auto_subtitle =>
      'Mudar automaticamente para modo de página dupla em paisagem';

  @override
  String get landscape_zoom => 'Zoom automático em modo paisagem';

  @override
  String get zoom_start_position => 'Posição inicial do zoom';

  @override
  String get zoom_start_left => 'Esquerda';

  @override
  String get zoom_start_right => 'Direita';

  @override
  String get zoom_start_center => 'Centro';

  @override
  String get tapping_inversion => 'Inversão de toque';

  @override
  String get tapping_inversion_none => 'Nenhum';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertical';

  @override
  String get tapping_inversion_both => 'Ambos';

  @override
  String get flash_on_page_change => 'Piscar ao mudar de página';

  @override
  String get flash_on_page_change_subtitle => 'Assistente anti-retenção AMOLED';

  @override
  String get flash_color => 'Cor do flash';

  @override
  String get flash_color_black => 'Preto';

  @override
  String get flash_color_white => 'Branco';

  @override
  String get flash_color_white_black => 'Branco e Preto';

  @override
  String flash_interval(String n) {
    return 'Intervalo do flash: $n páginas';
  }

  @override
  String flash_duration(String n) {
    return 'Duração do flash: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Mostrar sobreposição de navegação ao iniciar';

  @override
  String get reader_hide_threshold => 'Limite de ocultação do leitor';

  @override
  String get reader_hide_threshold_highest => 'Mais alto (5 px)';

  @override
  String get reader_hide_threshold_high => 'Alto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Baixo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Mais baixo (47 px)';

  @override
  String get error_no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get app_ui_scale => 'Escala de interface';

  @override
  String get app_ui_scale_subtitle =>
      'Torne a interface maior ou menor para se adequar à sua tela e distância de visualização.';

  @override
  String get allow_concurrent_downloads => 'Permitir downloads simultâneos';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Baixe de diferentes fontes ao mesmo tempo. Uma única fonte ainda baixa um capítulo por vez para que não seja sobrecarregada. Desative para fazer download um por vez em todos os lugares.';

  @override
  String get download_delay => 'Atraso de download';

  @override
  String get download_delay_subtitle =>
      'Desativado. Adicione uma espera com jitter aleatório entre os capítulos para ser mais gentil nas fontes.';

  @override
  String get save_search => 'Salvar pesquisa';

  @override
  String get saved_searches => 'Pesquisas salvas';

  @override
  String get enter_search_to_save_first =>
      'Digite uma pesquisa para salvar primeiro';

  @override
  String get no_saved_searches =>
      'Nenhuma pesquisa salva para esta fonte ainda.\nExecute uma pesquisa e escolha \"Salvar pesquisa\".';

  @override
  String get source => 'Fonte';

  @override
  String get something_went_wrong => 'Algo correu mal';

  @override
  String get startup_failed =>
      'Mangayomi não conseguiu concluir a inicialização';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes sem resultados',
      one: '1 fonte sem resultados',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => 'Como deseja importar?';

  @override
  String get import_mode_message =>
      'Escolha se pretende fundir esta cópia com a biblioteca atual ou substituir tudo.';

  @override
  String get import_mode_keep_existing => 'Fundir';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Adiciona novas séries e atualiza existentes. Nada será removido.';

  @override
  String get import_mode_replace => 'Substituir';

  @override
  String get import_mode_replace_subtitle =>
      'Apaga a biblioteca atual e substitui-a por esta cópia.';

  @override
  String get replace_summary_title => 'Pronto para substituir a biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Isto apagará $currentCount séries e substituirá por $backupCount séries desta cópia.';
  }

  @override
  String get replace_summary_confirm => 'Substituir';

  @override
  String replace_result_message(Object count) {
    return 'Biblioteca substituída por $count séries da cópia.';
  }

  @override
  String get category_conflict_title => 'Categorias existentes encontradas';

  @override
  String get category_conflict_message =>
      'A cópia contém categorias que já existem na biblioteca.';

  @override
  String get source_conflict_title => 'Fontes não encontradas';

  @override
  String get source_conflict_message =>
      'Algumas fontes não correspondem a extensões instaladas.';

  @override
  String get source_conflict_keep => 'Manter nome original';

  @override
  String get import_summary_title => 'Pronto para importar';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '$newSeries novas séries, $updatedSeries séries atualizadas e $newChapters novos capítulos.';
  }

  @override
  String get import_summary_confirm => 'Importar';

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
    return 'Importadas $newSeries novas séries, $updatedSeries atualizadas, $newChapters novos capítulos adicionados.';
  }

  @override
  String get roll_back => 'Reverter';

  @override
  String get roll_back_confirm_message =>
      'Restaura a biblioteca para a cópia de segurança efetuada antes desta alteração.';

  @override
  String get restore_without_safety_copy_title => 'No safety copy';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Your current library couldn\'t be saved ($reason), so this restore can\'t be rolled back. Restore anyway?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restore anyway';

  @override
  String get roll_back_done => 'Revertido para o estado anterior.';

  @override
  String get roll_back_undo_description => 'Before rolling back';

  @override
  String get restoring_backup => 'A restaurar a biblioteca…';

  @override
  String get roll_back_last_change => 'Reverter última alteração';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantâneo de $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count alterações recentes disponíveis para reverter';
  }

  @override
  String get delete_source_title => 'Eliminar fonte e os seus mangas';

  @override
  String get delete_source_subtitle =>
      'Remove todos os mangas de uma fonte juntamente com capítulos, transferências e histórico.';

  @override
  String get delete_source_pick_title => 'Escolher fonte para eliminar';

  @override
  String get delete_source_empty => 'Nenhuma fonte encontrada na biblioteca.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Eliminar $sourceName?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return 'Elimina permanentemente $mangaCount mangas, $chapterCount capítulos, $historyCount entradas de histórico.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Remover também a extensão instalada';

  @override
  String get delete_source_keep_history => 'Manter histórico de leitura';

  @override
  String get delete_source_keep_downloads =>
      'Manter registos de transferências';

  @override
  String get delete_source_button => 'Eliminar';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Eliminados $mangaCount mangas de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Couldn\'t delete the source: $reason';
  }

  @override
  String get merge_manga_title => 'Fundir mangas duplicados';

  @override
  String get merge_manga_subtitle =>
      'Encontra mangas com títulos idênticos sob a mesma fonte e junta-os.';

  @override
  String get merge_manga_none_found => 'Nenhum manga duplicado encontrado.';

  @override
  String get merge_manga_pick_title => 'Possíveis duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      'Em qual entrada devem os outros fundir-se?';

  @override
  String get merge_manga_choose_primary_message =>
      'Capítulos, histórico e rastreio serão integrados na entrada escolhida.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Fundir';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'Fundidos $count mangas duplicados em $mangaName.';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Couldn\'t merge the manga: $reason';
  }

  @override
  String get merge_preview_title => 'Confirmar fusão';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters capítulos encontrados. $duplicateChapters duplicados serão ignorados, $keptChapters serão adicionados.';
  }

  @override
  String get memory_overlay => 'Mostrar uso de memória';

  @override
  String get memory_overlay_subtitle =>
      'Leitura em direto da memória ocupada pela aplicação. Para medir no dispositivo em vez de adivinhar: observe enquanto percorre a biblioteca ou lê um capítulo.';

  @override
  String get error_reports => 'Relatórios de erros';

  @override
  String get error_reports_subtitle =>
      'Erros detetados pela app e forma de os reportar';

  @override
  String get error_reports_empty => 'Nenhum erro registado.';

  @override
  String get error_reports_likely_cause => 'Causa provável';

  @override
  String get error_reports_report => 'Reportar no GitHub';

  @override
  String get error_reports_banner_action => 'Ver';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado para a área de transferência';

  @override
  String get error_reports_clear => 'Limpar';

  @override
  String get error_reports_extension_failure =>
      'Isto veio de uma extensão, não do Mangayomi. As extensões são escritas e mantidas por quem gere o repositório a partir do qual instalou esta fonte, pelo que a correção tem de ser feita lá. O nome da fonte e o que estava a abrir são detalhes úteis para lhes fornecer.';

  @override
  String get error_reports_already_reported => 'Já reportado';

  @override
  String get error_reports_expected_failure =>
      'Geralmente é da fonte ou da rede e não da aplicação: uma hiperligação que expirou, um servidor em baixo ou uma ligação que caiu. Vale a pena reportar apenas se continuar a acontecer numa fonte que funciona noutros locais.';

  @override
  String get share_unavailable_copied =>
      'Partilha indisponível, copiado para a área de transferência.';

  @override
  String get onboarding_title => 'Bem-vindo ao Mangayomi';

  @override
  String get onboarding_language_title => 'Escolha o seu idioma';

  @override
  String get onboarding_language_body =>
      'O Mangayomi é mostrado neste idioma. Pode alterá-lo mais tarde em Aparência.';

  @override
  String get onboarding_nav_grouped_body =>
      'Mantenha um separador para cada biblioteca, ou agrupe-as num único separador Biblioteca, com Atualizações e Histórico num único separador Atividade.';

  @override
  String get onboarding_nav_grouped => 'Separadores agrupados';

  @override
  String get onboarding_nav_grouped_inside =>
      'Cada separador agrupado muda a partir do topo do seu ecrã';

  @override
  String get onboarding_libraries_body =>
      'Escolha o que pretende ler e assistir.';

  @override
  String get onboarding_nav_title => 'As suas bibliotecas';

  @override
  String get onboarding_nav_split => 'Separadores individuais';

  @override
  String get onboarding_next => 'Seguinte';

  @override
  String get onboarding_restore => 'Restaurar cópia de segurança';

  @override
  String get onboarding_or_local => 'Ou utilize ficheiros existentes';

  @override
  String get onboarding_local_folder => 'Adicionar pasta';

  @override
  String onboarding_local_existing(num count) {
    return '$count pastas configuradas';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime e novel são suportados.';

  @override
  String get onboarding_local_scanning => 'A analisar pasta';

  @override
  String onboarding_local_found(num count) {
    return '$count títulos encontrados';
  }

  @override
  String get onboarding_local_remove => 'Remover pasta';

  @override
  String get onboarding_local_in_downloads =>
      'Esta é a pasta de transferências da app.';

  @override
  String get onboarding_local_empty =>
      'Nada encontrado. Escolha a pasta principal.';

  @override
  String get onboarding_repo_failed => 'Não foi possível ler o repositório.';

  @override
  String get onboarding_repo_title => 'Adicionar fonte';

  @override
  String get onboarding_body =>
      'Adicione um repositório para disponibilizar extensões.';

  @override
  String get onboarding_add => 'Adicionar repositório';

  @override
  String get onboarding_skip => 'Ignorar por agora';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Pode adicionar mais tarde em Definições > Explorar.';

  @override
  String get onboarding_replay => 'Mostrar ecrã de boas-vindas';

  @override
  String get onboarding_replay_subtitle =>
      'Abre novamente o ecrã inicial de configuração.';

  @override
  String get missing_source_check_title => 'Verificar fontes em falta';

  @override
  String get missing_source_check_subtitle =>
      'Encontra entradas cuja extensão não está instalada.';

  @override
  String get missing_source_check_none_found =>
      'Todas as fontes da biblioteca estão instalada.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count fontes',
      one: 'Falta 1 fonte',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return 'Nenhuma fonte de $itemType instalada.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Adicione um repositório em Navegar e, em seguida, instale uma extensão correspondente.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '1 fonte',
    );
    return 'Tem $_temp0 para isto, mas apenas as fixadas são pesquisadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fixe uma fonte ou desative \"Apenas incluir fontes fixadas\" nas definições de Navegar.';

  @override
  String get global_search_all_nsfw =>
      'Todas as fontes para isto estão marcadas como NSFW e estão ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Ative as fontes NSFW nas definições de Navegar para pesquisar nas mesmas.';

  @override
  String get missing_source_check_result_message =>
      'Estas entradas apontam para fontes não instaladas. Toque para migrar ou instale a extensão.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'Nenhum título relacionado encontrado para esta obra.';

  @override
  String get relation_adaptation => 'Adaptação';

  @override
  String get relation_sequel => 'Sequela';

  @override
  String get relation_prequel => 'Prequela';

  @override
  String get relation_parent => 'História principal';

  @override
  String get relation_side_story => 'História paralela';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versão alternativa';

  @override
  String get auto_library_update => 'Atualizações automáticas da biblioteca';

  @override
  String get auto_library_update_never => 'Nunca';

  @override
  String get auto_library_update_12_hours => 'A cada 12 horas';

  @override
  String get auto_library_update_daily => 'Diariamente';

  @override
  String get auto_library_update_2_days => 'A cada 2 dias';

  @override
  String get auto_library_update_weekly => 'Semanalmente';

  @override
  String get auto_library_update_wifi_only => 'Apenas por Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Ignorar a atualização agendada quando estiver em dados móveis.';

  @override
  String get library_update_restrictions => 'Ignorar ao atualizar';

  @override
  String get library_update_skip_completed => 'Séries concluídas';

  @override
  String get library_update_skip_unread => 'Séries com capítulos não lidos';

  @override
  String get library_update_skip_not_started => 'Séries não iniciadas';

  @override
  String get library_update_restrictions_subtitle =>
      'Aplica-se a todas as atualizações da biblioteca. As categorias definidas para ignorar atualizações também ficam de fora quando se atualiza a biblioteca inteira.';

  @override
  String get library_update_restrictions_none => 'Nenhum';

  @override
  String get padding => 'Espaçamento';

  @override
  String get page_mode => 'Modo de página';

  @override
  String get single_page => 'Página única';

  @override
  String get double_page => 'Página dupla';

  @override
  String get speed => 'Velocidade';

  @override
  String get theme_dark => 'Escuro';

  @override
  String get theme_light => 'Claro';

  @override
  String get theme_black => 'Preto';

  @override
  String get theme_sepia => 'Sépia';

  @override
  String get decrease => 'Diminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get chapter_swipe_actions => 'Ações de deslize de capítulo';

  @override
  String get chapter_swipe_start => 'Deslizar para a direita';

  @override
  String get chapter_swipe_end => 'Deslizar para a esquerda';

  @override
  String get chapter_swipe_toggle_bookmark => 'Alternar marcador';

  @override
  String get chapter_swipe_toggle_read => 'Alternar lido';

  @override
  String get chapter_swipe_download => 'Transferir';

  @override
  String get chapter_swipe_disabled => 'Desativado';

  @override
  String get update_errors => 'Erros de atualização';

  @override
  String get no_update_errors => 'Nenhum erro de atualização';

  @override
  String get clear_all => 'Limpar tudo';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get previous_episode => 'Episódio anterior';

  @override
  String get clear_logs => 'Limpar registros';

  @override
  String get bold => 'Negrito';

  @override
  String get italic => 'Itálico';

  @override
  String get color_yellow => 'Amarelo';

  @override
  String get color_cyan => 'Ciano';

  @override
  String get color_green => 'Verde';

  @override
  String get color_orange => 'Laranja';

  @override
  String get continue_watching => 'Continuar assistindo';

  @override
  String get search_your_anime => 'Pesquisar seus animes';

  @override
  String get category => 'Categoria';

  @override
  String get hidden_categories => 'Categorias ocultas';

  @override
  String get new_category => 'Nova categoria';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Fileiras';

  @override
  String get genre_rows => 'Fileiras por gênero';

  @override
  String get share_backup_file => 'Compartilhar backup do Mangayomi';

  @override
  String get close => 'Fechar';

  @override
  String get migrate_source => 'Migrar fonte';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para contornar o Cloudflare';

  @override
  String get custom_doh_url => 'URL de DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Deve ser um endpoint DoH (JSON) em https';

  @override
  String get anime_only_tv_layout => 'Layout de TV só para anime';

  @override
  String get anime_only_beta => 'Só anime (beta)';

  @override
  String get tv_home_beta => 'Início da TV (beta)';

  @override
  String get tv_player_beta => 'Player de TV (beta)';

  @override
  String get mark_as_read => 'Marcar como lido';

  @override
  String get mark_as_unread => 'Marcar como não lido';

  @override
  String get mark_as_seen => 'Marcar como visto';

  @override
  String get mark_as_unseen => 'Marcar como não visto';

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
  String get bookmark => 'Marcador';

  @override
  String get remove_bookmark => 'Remover marcador';

  @override
  String get previous_chapter => 'Capítulo anterior';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Unpin';

  @override
  String get go_forward => 'Avançar';

  @override
  String get invert_selection => 'Inverter seleção';

  @override
  String get select_between => 'Selecionar entre';

  @override
  String get show_password => 'Mostrar senha';

  @override
  String get hide_password => 'Ocultar senha';

  @override
  String get always_on_top => 'Sempre no topo';

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Ativar som';

  @override
  String get exit_fullscreen => 'Sair da tela cheia';

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausar';

  @override
  String get switch_tracker => 'Trocar de tracker';

  @override
  String get rename => 'Renomear';

  @override
  String get show_category => 'Mostrar categoria';

  @override
  String get hide_category => 'Ocultar categoria';

  @override
  String get skip_updates => 'Pular ao atualizar a biblioteca';

  @override
  String get show_repository => 'Mostrar repositório';

  @override
  String get hide_repository => 'Ocultar repositório';

  @override
  String get set_as_default => 'Definir como padrão';

  @override
  String get change_display_mode => 'Mudar modo de exibição';

  @override
  String get back_to_results => 'Voltar aos resultados';

  @override
  String get activity => 'Atividade';

  @override
  String get group_nav_destinations => 'Agrupar a navegação';

  @override
  String get group_nav_destinations_subtitle =>
      'Uma aba Biblioteca com seletor de mangá, anime e novels, e uma aba Atividade para novidades e histórico';

  @override
  String get continue_reading => 'Continuar';

  @override
  String get show_continue_shelf => 'Mostrar o que você está lendo';

  @override
  String get show_active_filters => 'Mostrar filtros ativos';

  @override
  String get excluded => 'Excluído';

  @override
  String get remove_filter => 'Remover filtro';

  @override
  String get current_chapter => 'Capítulo atual';

  @override
  String get current_episode => 'Current episode';

  @override
  String get series => 'Série';

  @override
  String get chapters_read => 'Capítulos lidos';

  @override
  String get read_or_seen => 'Read or seen';

  @override
  String get time_spent => 'Time spent';

  @override
  String get search_settings => 'Pesquisar configurações';

  @override
  String get search_settings_hint =>
      'Digite o nome de uma configuração ou uma palavra da descrição';

  @override
  String reading_mode_for(String name) {
    return 'Modo de leitura para $name';
  }

  @override
  String default_is(String name) {
    return 'Padrão: $name';
  }

  @override
  String get use_default => 'Usar o padrão';

  @override
  String get is_the_default => 'Este é o seu modo de leitura padrão';

  @override
  String get page_layout => 'Layout da página e zoom';

  @override
  String get reader_section_mode_summary =>
      'Modo padrão, escala, fundo, pré-carregamento, tela cheia';

  @override
  String get reader_section_layout_summary =>
      'Páginas largas, páginas duplas, zoom na horizontal';

  @override
  String get reader_section_navigation_summary =>
      'Zonas de toque, layout, ocultar o menu, flash da página';

  @override
  String get reader_section_swipe_summary =>
      'O que deslizar um capítulo faz numa lista';

  @override
  String get all_reader_settings => 'Todas as configurações do leitor';

  @override
  String get undo => 'Desfazer';

  @override
  String get removed_from_history => 'Removido do histórico';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos novos',
      one: '1 capítulo novo',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => 'Branco';

  @override
  String get page_color_black => 'Preto';

  @override
  String get page_color_night => 'Noite';

  @override
  String get page_color_sepia => 'Sépia';

  @override
  String get page_color_coffee => 'Café';

  @override
  String get page_color_silver => 'Prata';

  @override
  String get page_color_graphite => 'Grafite';

  @override
  String get page_color_mist => 'Névoa';

  @override
  String get page_color_paper => 'Papel';

  @override
  String get page_color_sky => 'Céu';

  @override
  String get page_color_mint => 'Menta';

  @override
  String get page_color_honey => 'Mel';

  @override
  String next_episode_in(int seconds) {
    return 'Próximo episódio em $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Ficar neste episódio';

  @override
  String get got_it => 'Entendi';

  @override
  String get gesture_brightness =>
      'Deslize para cima ou para baixo à esquerda para o brilho';

  @override
  String get gesture_volume =>
      'Deslize para cima ou para baixo à direita para o volume';

  @override
  String get gesture_double_tap_skip =>
      'Toque duas vezes num lado para voltar ou avançar';

  @override
  String get gesture_drag_seek => 'Arraste para o lado para percorrer o vídeo';

  @override
  String get gesture_long_press_speed => 'Mantenha pressionado para acelerar';

  @override
  String get tap_to_continue => 'Toque em qualquer lugar para continuar';

  @override
  String get empty_library_hint =>
      'Encontre uma série em Explorar e adicione-a à sua biblioteca.';

  @override
  String get more_filters => 'Mais filtros';

  @override
  String get resume_all_downloads => 'Retomar todos os downloads';

  @override
  String get download_failed => 'Falhou';

  @override
  String get download_all => 'Baixar tudo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila',
      one: '1 capítulo na fila',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return '$count selecionados';
  }

  @override
  String get settings_general_summary =>
      'Idioma, atualizações da biblioteca, rede';

  @override
  String get settings_appearance_summary => 'Tema, paleta, navegação, fonte';

  @override
  String get settings_novel_reader_summary =>
      'Fonte, cor da página, leitura em voz alta';

  @override
  String get settings_player_summary =>
      'Reprodução, legendas, áudio, decodificador';

  @override
  String get settings_downloads_summary =>
      'Local, só Wi-Fi, downloads simultâneos';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu e mais';

  @override
  String get settings_syncing_summary =>
      'Mantenha seu progresso sincronizado no seu próprio servidor';

  @override
  String get settings_browse_summary => 'Extensões, repositórios, fontes';

  @override
  String get settings_security_summary => 'Bloqueio do app';

  @override
  String get settings_data_summary => 'Backups, library maintenance, cache';

  @override
  String get settings_about_summary =>
      'Versão, atualizações, relatórios de erro';

  @override
  String minutes_left(int minutes) {
    return '≈ faltam $minutes min';
  }

  @override
  String get group_playback => 'Reprodução';

  @override
  String get group_subtitles => 'Legendas';

  @override
  String get group_screen => 'Tela';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Código de idioma desconhecido: $codes';
  }

  @override
  String get group_network => 'Rede';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Digite uma URL que comece com $scheme';
  }

  @override
  String get group_cleanup => 'Limpeza';

  @override
  String remove_entries_confirm(int n) {
    return 'Remover $n entradas e o histórico delas? Isso não pode ser desfeito.';
  }

  @override
  String get group_library_maintenance => 'Manutenção da biblioteca';

  @override
  String get group_diagnostics => 'Diagnóstico';

  @override
  String get update_no_notes => 'Sem notas de versão.';

  @override
  String update_download_failed(String error) {
    return 'Falha no download: $error';
  }

  @override
  String get update_network_error => 'Erro de rede durante o download.';

  @override
  String get update_write_failed => 'Não foi possível gravar o arquivo APK.';

  @override
  String get update_later => 'Mais tarde';

  @override
  String get update_installed_version => 'Instalada';

  @override
  String get update_new_version => 'Nova versão';

  @override
  String update_published(String date) {
    return 'Publicada em $date';
  }

  @override
  String get update_pre_release => 'Pré-lançamento';

  @override
  String get update_notes_features => 'Novidades';

  @override
  String get update_notes_fixes => 'Correções';

  @override
  String get update_notes_other => 'Melhorias';

  @override
  String get update_hint_install =>
      'A aplicação transfere a atualização e depois o Android pede-lhe para confirmar a instalação. A sua biblioteca fica como está.';

  @override
  String get update_hint_browser =>
      'A página da versão abre-se no navegador: transfira aí o ficheiro para o seu sistema e depois instale-o.';

  @override
  String get update_hint_ios =>
      'The release page opens in your browser: download the .ipa file from there, then sign and install it.';

  @override
  String get update_downloading => 'A transferir…';

  @override
  String get update_installing => 'A abrir o instalador…';

  @override
  String get update_install_failed => 'Não foi possível abrir o instalador.';

  @override
  String get update_browser_failed => 'Não foi possível abrir o navegador.';

  @override
  String get deselect_all => 'Desmarcar tudo';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível atualizar $count entradas',
      one: 'Não foi possível atualizar 1 entrada',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Crescente';

  @override
  String get sort_descending => 'Decrescente';

  @override
  String get not_downloaded => 'Não baixado';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas rastreadas',
      one: '1 entrada rastreada',
      zero: 'Nada rastreado ainda',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Nenhum tracker conectado';

  @override
  String get no_tracker_connected_message =>
      'Entre num serviço em Configurações › Rastreamento para ver as listas dele aqui.';

  @override
  String get edit_metadata => 'Editar metadados';

  @override
  String get group_modes => 'Modos';

  @override
  String get group_app => 'App';

  @override
  String get group_sources_services => 'Fontes e serviços';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '1 fonte',
      zero: 'Nenhuma fonte',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Ligado: o player feito para o controle da TV. Desligado: o player original.';

  @override
  String get anime_only_beta_subtitle =>
      'Oculta mangá e novels em todo o app. Desligue para mostrar tudo.';

  @override
  String download_queue_start_failed(String error) {
    return 'Não foi possível iniciar a fila de downloads: $error';
  }

  @override
  String get group_interface => 'Interface';

  @override
  String get group_navigation => 'Navegação';

  @override
  String get tv_home_beta_subtitle =>
      'Um início de anime em fileiras (continuar, novos episódios, categorias) em vez da grade';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Endereço opcional do FlareSolverr ou Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Um endpoint do FlareSolverr ou Byparr. Deixe vazio para desligar.';

  @override
  String get group_explore => 'Explorar';

  @override
  String get explore_recommendations_subtitle => 'Títulos como este';

  @override
  String get explore_related_subtitle =>
      'Adaptações, spin-offs e outras versões';

  @override
  String get explore_watch_order_subtitle =>
      'A ordem para assistir a história toda';

  @override
  String get explore_sequels_subtitle => 'O que vem depois, pelo seu tracker';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Anterior';

  @override
  String get tap_zone_next => 'Próximo';

  @override
  String get back_to_series => 'Voltar à série';

  @override
  String get keyboard_shortcuts => 'Atalhos de teclado';

  @override
  String get shortcut_previous_page => 'Página anterior';

  @override
  String get shortcut_next_page => 'Próxima página';

  @override
  String get shortcut_toggle_bars => 'Mostrar ou ocultar as barras';

  @override
  String get shortcut_zoom_in => 'Aumentar zoom';

  @override
  String get shortcut_zoom_out => 'Diminuir zoom';

  @override
  String get shortcut_zoom_reset => 'Ajustar a página';

  @override
  String get shortcut_wheel_zoom => 'Zoom com o rato';

  @override
  String get mouse_wheel => 'Roda';

  @override
  String get shortcut_leave => 'Sair do leitor';

  @override
  String get shortcut_show => 'Mostrar estes atalhos';

  @override
  String get color_red => 'Vermelho';

  @override
  String get color_blue => 'Azul';

  @override
  String get color_opacity => 'Opacidade';

  @override
  String get volume_keys_paging => 'Virar páginas com os botões de volume';

  @override
  String get volume_keys_paging_ios =>
      'O volume fica na metade durante a leitura, para os dois botões funcionarem, e volta ao que era quando você sai.';

  @override
  String get volume_keys_inverted => 'Inverter os botões de volume';

  @override
  String get reader_orientation => 'Orientação da tela';

  @override
  String get orientation_free => 'Seguir o dispositivo';

  @override
  String get orientation_portrait => 'Retrato';

  @override
  String get orientation_landscape => 'Paisagem';

  @override
  String get screen_brightness => 'Brilho da tela';

  @override
  String get screen_brightness_system => 'Segue o sistema';

  @override
  String get shortcut_play_pause => 'Reproduzir ou pausar';

  @override
  String shortcut_seek_back(int n) {
    return 'Voltar $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Avançar $n s';
  }

  @override
  String get shortcut_volume_up => 'Aumentar volume';

  @override
  String get shortcut_volume_down => 'Diminuir volume';

  @override
  String get shortcut_mute => 'Silenciar ou ativar som';

  @override
  String shortcut_skip_intro(int n) {
    return 'Pular a abertura ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Quadro anterior';

  @override
  String get shortcut_next_frame => 'Próximo quadro';

  @override
  String get shortcut_shaders => 'Shaders Anime4K';

  @override
  String get shortcut_shaders_off => 'Shaders desligados';

  @override
  String get autoplay_next => 'Reproduzir o próximo episódio automaticamente';

  @override
  String get subtitle_preview_sample => 'A jornada continua.';

  @override
  String get text_style => 'Estilo';

  @override
  String get code_editor => 'Editor de código';

  @override
  String get code_view_code => 'Código';

  @override
  String get code_view_test => 'Testar';

  @override
  String get code_view_console => 'Console';

  @override
  String get code_function => 'Função';

  @override
  String get code_page => 'Página';

  @override
  String get code_query => 'Pesquisa';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Executar';

  @override
  String get code_executing => 'Executando…';

  @override
  String get code_no_result => 'Ainda sem resultado';

  @override
  String get code_no_result_message =>
      'Execute uma função para ver o que ela retorna.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'Ainda sem registros';

  @override
  String get tv_empty_anime_library => 'Sua biblioteca de anime está vazia';

  @override
  String get tv_empty_anime_library_hint =>
      'Adicione animes pelo Explorar para preencher seu início';

  @override
  String get browse_anime => 'Explorar animes';

  @override
  String get no_episodes_yet => 'Ainda sem episódios';

  @override
  String get filler => 'Filler';

  @override
  String get obsolete => 'Obsoleta';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n dias',
      one: 'Todo dia',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'Sem estimativa';

  @override
  String get group_reading => 'Leitura';

  @override
  String get group_reading_watching => 'Leitura e exibição';

  @override
  String get novel_reader => 'Leitor de novels';

  @override
  String get all_languages => 'Todos os idiomas';

  @override
  String get calendar_format_month => 'Mês';

  @override
  String get calendar_format_two_weeks => '2 semanas';

  @override
  String get calendar_format_week => 'Semana';

  @override
  String get read_count => 'Lidos';

  @override
  String get watched_count => 'Assistidos';

  @override
  String get source_code_error_title => 'O código desta fonte não rodou';

  @override
  String source_code_error_failed(String what) {
    return '$what falhou: a tela usou um valor reserva para continuar';
  }

  @override
  String get copy_error => 'Copiar';

  @override
  String get error_copied => 'Erro copiado';

  @override
  String get no_categories_yet => 'Ainda não há categorias';

  @override
  String get no_categories_yet_message =>
      'Agrupe sua biblioteca em categorias que você mesmo nomeia e ordena.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Reatribuir as teclas do leitor e do reprodutor';

  @override
  String get shortcut_reset_all => 'Repor todos os atalhos';

  @override
  String get shortcut_press_key => 'Prima uma tecla…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Já usada por: $action';
  }

  @override
  String get external_browser => 'Abrir ligações externas com';

  @override
  String get system_default => 'Predefinição do sistema';

  @override
  String get no_browsers_detected => 'Nenhum navegador detetado';

  @override
  String get on_this_device => 'Neste dispositivo';

  @override
  String get local_tracking => 'Acompanhar neste dispositivo';

  @override
  String get local_tracking_desc =>
      'Guarda aqui o estado, o progresso, a pontuação e as datas de cada série, sem conta. Nada é enviado. Ao desativar, o que está guardado é mantido.';

  @override
  String get track_add_one => 'Mais um';

  @override
  String get track_change_match => 'Alterar correspondência';

  @override
  String get track_remove => 'Deixar de acompanhar';

  @override
  String get track_remove_local_msg =>
      'O estado, o progresso, a pontuação e as datas serão eliminados deste dispositivo.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'A entrada permanece em $tracker: aqui apenas é removida a ligação a esta série.';
  }

  @override
  String update_from_repo(String repo) {
    return 'De $repo';
  }

  @override
  String get update_from_other_repo =>
      'Atualizar a partir de outro repositório?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name foi instalada a partir de $origin. A versão $version vem de $other: depois de instalada, $name recebe as atualizações de $other. Continue apenas se confiar nesse repositório.';
  }

  @override
  String get update_all_foreign =>
      'Algumas atualizações vêm de outro repositório';

  @override
  String get update_all_foreign_msg =>
      'Depois de atualizadas, estas extensões recebem as atualizações do novo repositório. Inclua-as apenas se confiar nele.';

  @override
  String get update_all_skip_foreign => 'Apenas do próprio repositório';

  @override
  String get device_sync => 'Sincronizar entre os seus dispositivos';

  @override
  String get device_sync_summary =>
      'Sem servidor: um dos seus dispositivos é o anfitrião, os outros emparelham-se com ele';

  @override
  String get device_sync_host_section => 'Este dispositivo como anfitrião';

  @override
  String get device_sync_host => 'Alojar a sincronização neste dispositivo';

  @override
  String get device_sync_host_info =>
      'Os seus outros dispositivos sincronizam-se com este pela sua rede local ou Tailscale, de forma cifrada e só depois de emparelhados. Mantenha a aplicação aberta neste dispositivo para que possam sincronizar.';

  @override
  String device_sync_host_running(String port) {
    return 'A escutar na porta $port';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Não foi possível iniciar o anfitrião: $error';
  }

  @override
  String get device_sync_add_device => 'Adicionar um dispositivo';

  @override
  String get device_sync_paired_devices => 'Dispositivos emparelhados';

  @override
  String get device_sync_no_paired => 'Ainda nenhum dispositivo emparelhado';

  @override
  String device_sync_paired_on(String date) {
    return 'Emparelhado a $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Remover $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Este dispositivo deixa de o aceitar imediatamente. Pode voltar a emparelhar mais tarde com um novo código QR.';

  @override
  String get device_sync_join_section => 'Juntar-se a um anfitrião';

  @override
  String get device_sync_join_info =>
      'Emparelhe com o dispositivo que aloja a sincronização. O código QR dele está em Adicionar um dispositivo, nesse dispositivo.';

  @override
  String get device_sync_scan => 'Ler o código QR do anfitrião';

  @override
  String get device_sync_paste => 'Colar uma ligação de emparelhamento';

  @override
  String get device_sync_link => 'Ligação de emparelhamento';

  @override
  String get device_sync_link_invalid =>
      'Isto não é uma ligação de emparelhamento';

  @override
  String get device_sync_pair => 'Emparelhar';

  @override
  String get device_sync_pairing =>
      'A emparelhar… aceite este dispositivo no anfitrião';

  @override
  String get device_sync_paired => 'Emparelhado com o anfitrião';

  @override
  String get device_sync_wrong_code =>
      'Código errado. Mostre um novo código QR no anfitrião e tente novamente.';

  @override
  String get device_sync_refused =>
      'O anfitrião recusou este dispositivo, ou o código expirou.';

  @override
  String get device_sync_unreachable =>
      'Não foi possível contactar o anfitrião. Os dois dispositivos têm de estar na mesma rede.';

  @override
  String get device_sync_invite_info =>
      'No outro dispositivo, abra Configurações → Sincronização → Sincronizar entre os seus dispositivos e leia este código, ou cole a ligação. Funciona uma vez, durante 5 minutos.';

  @override
  String get device_sync_copy_link => 'Copiar ligação';

  @override
  String get device_sync_link_copied => 'Ligação copiada';

  @override
  String get device_sync_no_network =>
      'Este dispositivo não está numa rede local, por isso nenhum outro dispositivo o consegue contactar.';

  @override
  String get device_sync_allow_title => 'Permitir este dispositivo?';

  @override
  String device_sync_allow_message(String name) {
    return '«$name» quer sincronizar com este dispositivo. Permita apenas se for seu.';
  }

  @override
  String get device_sync_allow => 'Permitir';

  @override
  String get device_sync_deny => 'Recusar';

  @override
  String get device_sync_switch_title =>
      'Mudar aquilo com que este dispositivo sincroniza?';

  @override
  String device_sync_switch_message(String server) {
    return 'Este dispositivo deixa de sincronizar com $server. Nada é apagado, nem aqui nem lá.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Sincronizado com o anfitrião em $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Sincronizado com o anfitrião deste dispositivo';

  @override
  String get device_sync_leave => 'Parar de sincronizar com o anfitrião';

  @override
  String get device_sync_stop_host_title => 'Parar de alojar?';

  @override
  String get device_sync_stop_host_message =>
      'Os seus outros dispositivos não conseguem sincronizar até que volte a estar ativo. O que o anfitrião guardou fica neste dispositivo.';

  @override
  String get device_sync_scan_hint =>
      'Aponte a câmara para o código QR do anfitrião';

  @override
  String sync_refused(String what) {
    return 'A sincronização foi recusada por causa de $what. Atualize o Mangayomi e o servidor de sincronização e tente novamente.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Estes itens são demasiado longos para sincronizar e foram deixados de fora: $items';
  }

  @override
  String get missing_chapters_title => 'Capítulos em falta';

  @override
  String get missing_episodes_title => 'Episódios em falta';

  @override
  String get missing_chapters_info =>
      'Nenhum capítulo desta série tem estes números. A fonte pode não os ter, ou pode tê-los numerado de outra forma.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam os capítulos $numbers',
      one: 'Falta o capítulo $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'O capítulo seguinte é $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avisar sobre capítulos em falta';

  @override
  String get warn_missing_chapters_subtitle =>
      'Antes de passar ao capítulo seguinte, indicar que números de capítulo salta.';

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

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get library => 'Biblioteca';

  @override
  String get updates => 'Atualizações';

  @override
  String get history => 'Histórico';

  @override
  String get browse => 'Procurar';

  @override
  String get more => 'Mais';

  @override
  String get open_random_entry => 'Abrir entrada aleatória';

  @override
  String get import => 'Importar';

  @override
  String get filter => 'Filtro';

  @override
  String get ignore_filters => 'Ignorar filtros';

  @override
  String get downloaded => 'Baixado';

  @override
  String get unread => 'Não lido';

  @override
  String get unwatched => 'Não assistido';

  @override
  String get started => 'Iniciado';

  @override
  String get bookmarked => 'Marcado';

  @override
  String get sort => 'Ordenar';

  @override
  String get alphabetically => 'Alfabeticamente';

  @override
  String get last_read => 'Última leitura';

  @override
  String get last_watched => 'Último assistido';

  @override
  String get last_update_check => 'Última verificação de atualização';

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
          'Você está deletando todos os $count $entryTypePlural deste $mediaType da sua biblioteca.',
      one:
          'Você está deletando o único $entryType deste $mediaType da sua biblioteca.',
    );
    return '$_temp0\nIsso também vai remover todo o $mediaType da sua biblioteca.\n\nObs: Os arquivos em si não serão deletados.';
  }

  @override
  String get chapter => 'capítulo';

  @override
  String get episode => 'episódio';

  @override
  String get unread_count => 'Contagem de não lidos';

  @override
  String get unwatched_count => 'Contagem não assistidos';

  @override
  String get latest_chapter => 'Último capítulo';

  @override
  String get latest_episode => 'Último episódio';

  @override
  String get date_added => 'Data adicionada';

  @override
  String get display => 'Exibir';

  @override
  String get display_mode => 'Modo de exibição';

  @override
  String get compact_grid => 'Grade compacta';

  @override
  String get compression_level => 'Nível de compressão';

  @override
  String compression_info(Object level) {
    return 'Quanto maior a compressão, menos espaço o arquivo de backup ocupa, mas utiliza mais CPU. Padrão: $level';
  }

  @override
  String get comfortable_grid => 'Grade confortável';

  @override
  String get cover_only_grid => 'Grade somente de capas';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Distintivos';

  @override
  String get downloaded_chapters => 'Capítulos baixados';

  @override
  String get downloaded_episodes => 'Episódios baixados';

  @override
  String get language => 'Idioma';

  @override
  String get local_source => 'Fonte local';

  @override
  String get tabs => 'Abas';

  @override
  String get show_category_tabs => 'Mostrar abas de categoria';

  @override
  String get show_numbers_of_items => 'Mostrar números dos itens';

  @override
  String get other => 'Outro';

  @override
  String get show_continue_reading_buttons =>
      'Mostrar botões de continuar lendo';

  @override
  String get show_continue_watching_buttons =>
      'Mostrar botões para continuar assistindo';

  @override
  String get empty_library => 'Biblioteca vazia';

  @override
  String get search => 'Buscar';

  @override
  String get no_recent_updates => 'Sem atualizações recentes';

  @override
  String get remove_everything => 'Remover tudo';

  @override
  String remove_history_msg(String tab) {
    return 'Isso removerá a data de leitura deste capítulo. Tem certeza?';
  }

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get remove => 'Remover';

  @override
  String get last_used => 'Último Usado';

  @override
  String get pinned => 'Fixado';

  @override
  String get sources => 'Fontes';

  @override
  String get install => 'Instalar';

  @override
  String get update => 'Atualizar';

  @override
  String get latest => 'Mais recente';

  @override
  String get extensions => 'Extensões';

  @override
  String get migrate => 'Migrar';

  @override
  String get mass_migration_title => 'Migração em massa';

  @override
  String get mass_migration_preview_items => 'Visualizar itens';

  @override
  String get mass_migration_destination_source => 'Fonte de destino';

  @override
  String get mass_migration_no_library_items =>
      'Nenhum item da biblioteca disponível para migração em massa.';

  @override
  String get mass_migration_no_destination_sources =>
      'Nenhuma fonte de destino instalada disponível.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source =>
      'Selecionar fonte de destino';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Buscando correspondências em $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Processando item $current de $total';
  }

  @override
  String get mass_migration_waiting_next_item =>
      'Aguardando 2 segundos antes do próximo item...';

  @override
  String get mass_migration_waiting_next_migration =>
      'Aguardando 2 segundos antes da próxima migração...';

  @override
  String mass_migration_matched_so_far(int count) {
    return 'Correspondidos até agora: $count';
  }

  @override
  String mass_migration_no_match_count(int count) {
    return 'Sem correspondência: $count';
  }

  @override
  String mass_migration_review_matches(Object source) {
    return 'Revisar correspondências de $source';
  }

  @override
  String mass_migration_found_matches(int count) {
    return 'Correspondências encontradas: $count';
  }

  @override
  String mass_migration_no_matches(int count) {
    return 'Sem correspondências: $count';
  }

  @override
  String mass_migration_selected_to_migrate(int count) {
    return 'Selecionados para migrar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisão';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Migrar itens selecionados ($count)';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Migrando itens selecionados para $source';
  }

  @override
  String get mass_migration_no_items_selected =>
      'Nenhum item selecionado para migração.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Migrando item $current de $total';
  }

  @override
  String get mass_migration_complete => 'Migração em massa concluída';

  @override
  String get mass_migration_complete_success_message =>
      'Todos os itens selecionados foram processados com sucesso.';

  @override
  String get mass_migration_complete_partial_message =>
      'Migração finalizada com alguns itens que ainda requerem atenção manual.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processado';

  @override
  String get mass_migration_matched => 'Correspondido';

  @override
  String get mass_migration_migrated => 'Migrado';

  @override
  String get mass_migration_skipped => 'Pulado';

  @override
  String get mass_migration_failed => 'Falhou';

  @override
  String get mass_migration_failed_items => 'Itens com Falha';

  @override
  String get mass_migration_exit => 'Sair da Migração em Massa';

  @override
  String get mass_migration_no_destination_match =>
      'Nenhuma correspondência de destino encontrada';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Pular';

  @override
  String get mass_migration_loading => 'Carregando...';

  @override
  String get mass_migration_choose_another_result => 'Escolher outro resultado';

  @override
  String get mass_migration_source_chapters => 'Capítulos de origem';

  @override
  String get mass_migration_destination_chapters => 'Capítulos de destino';

  @override
  String mass_migration_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_source_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos de origem',
      one: '1 capítulo de origem',
    );
    return '$_temp0';
  }

  @override
  String mass_migration_destination_chapter_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos de destino',
      one: '1 capítulo de destino',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_no_chapters_found => 'Nenhum capítulo encontrado.';

  @override
  String mass_migration_and_more_chapters(int count) {
    return 'E mais $count...';
  }

  @override
  String get mass_migration_unknown_title => 'Título desconhecido';

  @override
  String get mass_migration_unknown_match => 'Correspondência desconhecida';

  @override
  String get mass_migration_unknown_source => 'Fonte desconhecida';

  @override
  String get mass_migration_unknown_chapter => 'Capítulo desconhecido';

  @override
  String get migrate_confirm => 'Migrar para outra fonte';

  @override
  String get clean_database => 'Limpar banco de dados';

  @override
  String cleaned_database(num x) {
    return 'Banco de dados limpo! $x entradas removidas';
  }

  @override
  String get clean_database_desc =>
      'Isso removerá todos os itens que não foram adicionados à biblioteca!';

  @override
  String get incognito_mode => 'Modo Incógnito';

  @override
  String get incognito_mode_description => 'Pausa o histórico de leitura';

  @override
  String get downloaded_only => 'Apenas baixados';

  @override
  String get downloaded_only_description =>
      'Mostrar apenas entradas baixadas na sua biblioteca';

  @override
  String get download_queue => 'Fila de Download';

  @override
  String get categories => 'Categorias';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get settings => 'Configurações';

  @override
  String get about => 'Sobre';

  @override
  String get open_source_licenses => 'Licenças de código aberto';

  @override
  String get open_source_licenses_subtitle =>
      'Os pacotes com que o Mangayomi foi criado e suas licenças';

  @override
  String get open_source_licenses_empty =>
      'Nenhuma informação de licença disponível.';

  @override
  String get help => 'Ajuda';

  @override
  String get no_downloads => 'Sem Downloads';

  @override
  String get edit_categories => 'Editar Categorias';

  @override
  String get add => 'Adicionar';

  @override
  String get add_category => 'Adicionar Categoria';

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
      'Uma categoria com este nome já existe!';

  @override
  String get delete_category => 'Deletar Categoria';

  @override
  String delete_category_msg(Object name) {
    return 'Você deseja deletar a categoria $name?';
  }

  @override
  String get rename_category => 'Renomear Categoria';

  @override
  String get general => 'Geral';

  @override
  String get app_language => 'Idioma do aplicativo';

  @override
  String get default_subtitle_language => 'Idioma padrão das legendas';

  @override
  String get appearance => 'Aparência';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modo escuro';

  @override
  String get follow_system_theme => 'Seguir o tema do sistema';

  @override
  String get on => 'Ligado';

  @override
  String get off => 'Desligado';

  @override
  String get pure_black_dark_mode => 'Modo escuro preto puro';

  @override
  String get tint_surfaces_with_palette => 'Colorir superfícies com a paleta';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Colore fundos, cartões e barras com a paleta escolhida, como antes. Desativado, eles ficam neutros e a paleta colore apenas o destaque.';

  @override
  String get timestamp => 'Carimbo de data/hora';

  @override
  String get relative_timestamp => 'Carimbo de data/hora relativo';

  @override
  String get relative_timestamp_short => 'Curto (Hoje, Ontem)';

  @override
  String get relative_timestamp_long => 'Longo (Curto+, n dias atrás)';

  @override
  String get date_format => 'Formato de data';

  @override
  String get reader => 'Leitor';

  @override
  String get refresh => 'Atualizar';

  @override
  String get reader_subtitle => 'Modo de leitura, exibição, navegação';

  @override
  String get default_reading_mode => 'Modo de leitura padrão';

  @override
  String get reading_mode_vertical => 'Vertical';

  @override
  String get reading_mode_left_to_right => 'Da esquerda para a direita';

  @override
  String get reading_mode_right_to_left => 'Da direita para a esquerda';

  @override
  String get reading_mode_vertical_continuous => 'Vertical contínuo';

  @override
  String get reading_mode_webtoon => 'Webtoon';

  @override
  String get double_tap_animation_speed =>
      'Velocidade da animação de duplo toque';

  @override
  String get normal => 'Normal';

  @override
  String get fast => 'Rápido';

  @override
  String get no_animation => 'Sem animação';

  @override
  String get animate_page_transitions => 'Animar transições de página';

  @override
  String get crop_borders => 'Cortar bordas';

  @override
  String get downloads => 'Downloads';

  @override
  String get download_location => 'Localização do download';

  @override
  String get custom_location => 'Localização personalizada';

  @override
  String get only_on_wifi => 'Somente no wifi';

  @override
  String get save_as_cbz_archive => 'Salvar como arquivo CBZ';

  @override
  String get delete_download_after_reading => 'Excluir download após a leitura';

  @override
  String get delete_after_reading_slot => 'Excluir qual capítulo';

  @override
  String get delete_after_reading_last => 'O capítulo que acabou de ler';

  @override
  String delete_after_reading_nth(int n) {
    return '$n capítulos atrás';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Manter alguns capítulos lidos permite voltar a eles offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Excluir também os capítulos marcados';

  @override
  String get auto_download => 'Download automático';

  @override
  String get download_new_chapters => 'Baixar novos capítulos';

  @override
  String get download_new_chapters_subtitle =>
      'Após uma atualização da biblioteca, enfileirar os novos capítulos não lidos das séries já na biblioteca.';

  @override
  String get download_new_chapters_included => 'Somente estas categorias';

  @override
  String get download_new_chapters_excluded => 'Exceto estas categorias';

  @override
  String get download_new_chapters_all_categories => 'Todas as categorias';

  @override
  String get download_ahead => 'Baixar antecipadamente durante a leitura';

  @override
  String get download_ahead_subtitle =>
      'Ao ler um capítulo baixado de uma série da biblioteca, baixar os próximos não lidos.';

  @override
  String download_ahead_count(int n) {
    return 'Próximos $n capítulos';
  }

  @override
  String get concurrent_downloads => 'Downloads simultâneos';

  @override
  String get only_include_pinned_sources => 'Incluir apenas fontes fixadas';

  @override
  String get nsfw_sources => 'Fontes NSFW (+18)';

  @override
  String get nsfw_sources_show => 'Mostrar nas listas de fontes e extensões';

  @override
  String get nsfw_sources_info =>
      'Isso não impede que extensões não oficiais ou potencialmente marcadas incorretamente exibam conteúdo NSFW (18+) dentro do aplicativo';

  @override
  String get version => 'Versão';

  @override
  String get check_for_update => 'Verificar atualização';

  @override
  String get logs_on => 'Ativar registro';

  @override
  String get share_app_logs => 'Compartilhar logs do aplicativo';

  @override
  String get no_app_logs => 'Nenhum arquivo log.txt disponível!';

  @override
  String get failed => 'Falhou!';

  @override
  String n_days_ago(Object days) {
    return '$days dias atrás';
  }

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get a_week_ago => 'Uma semana atrás';

  @override
  String get next_week => 'Próxima semana';

  @override
  String get add_to_library => 'Adicionar à biblioteca';

  @override
  String get completed => 'Concluído';

  @override
  String get ongoing => 'Em andamento';

  @override
  String get on_hiatus => 'Em hiato';

  @override
  String get canceled => 'Cancelado';

  @override
  String get publishing_finished => 'Publicação concluída';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get error => 'Erro';

  @override
  String error_with_message(Object error) {
    return 'Erro: $error';
  }

  @override
  String get no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get set_categories => 'Definir categorias';

  @override
  String get edit => 'Editar';

  @override
  String get in_library => 'Na biblioteca';

  @override
  String get filter_scanlator_groups => 'Filtrar grupos de scanlator';

  @override
  String get reset => 'Redefinir';

  @override
  String get by_chapter_number => 'Por número de capítulo';

  @override
  String get by_episode_number => 'Por número do episódio';

  @override
  String get by_upload_date => 'Por data de upload';

  @override
  String get source_title => 'Título da fonte';

  @override
  String get create_extension => 'Criar extensão';

  @override
  String get developer_mode => 'Modo desenvolvedor';

  @override
  String get developer_mode_subtitle =>
      'Mostrar ferramentas de desenvolvedor de extensões (criar extensão, editar código)';

  @override
  String get choose_extension_language => 'Escolher idioma da extensão';

  @override
  String get lang => 'Idioma';

  @override
  String get base_url => 'URL base';

  @override
  String get api_url_optional => 'URL da API (opcional)';

  @override
  String get icon_url => 'URL do ícone';

  @override
  String get source_icon_url => 'URL do ícone da fonte';

  @override
  String get notes => 'Notas';

  @override
  String get extension_name_example => 'ex: meuAnime';

  @override
  String get language_code_example => 'ex: pt';

  @override
  String get base_url_example => 'ex: https://exemplo.com';

  @override
  String get api_url_example => 'ex: https://api.exemplo.com';

  @override
  String get extension_notes_example => 'ex: esta extensão requer login';

  @override
  String get type => 'Tipo';

  @override
  String get target => 'Destino';

  @override
  String get source_type_single => 'única';

  @override
  String get source_type_multi => 'múltipla';

  @override
  String get source_type_torrent => 'torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado do LNReader';

  @override
  String get source_created_successfully => 'Fonte criada com sucesso';

  @override
  String get source_already_exists => 'A fonte já existe';

  @override
  String get error_when_creating_source => 'Erro ao criar fonte';

  @override
  String get cookies_deleted => 'Cookies eliminados!';

  @override
  String get delete_all_cookies => 'Eliminar todos os cookies';

  @override
  String get chapter_number => 'Número do capítulo';

  @override
  String get episode_number => 'Número do episódio';

  @override
  String get share => 'Compartilhar';

  @override
  String n_chapters(num n) {
    return '$n capítulos';
  }

  @override
  String missing_chapters(num count) {
    return 'Faltam $count capítulos';
  }

  @override
  String get no_description => 'Sem descrição';

  @override
  String get resume => 'Continuar';

  @override
  String get read => 'Ler';

  @override
  String get watch => 'Assistir';

  @override
  String get popular => 'Popular';

  @override
  String get open_in_browser => 'Abrir no navegador';

  @override
  String get clear_cookie => 'Limpar cookie';

  @override
  String get show_page_number => 'Mostrar número da página';

  @override
  String get from_library => 'Da biblioteca';

  @override
  String get downloaded_chapter => 'Capítulo baixado';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Pesquisa global';

  @override
  String get color_blend_level => 'Nível de mistura de cor';

  @override
  String current(Object char) {
    return 'Atual $char';
  }

  @override
  String finished(Object char) {
    return 'Concluído $char';
  }

  @override
  String next(Object char) {
    return 'Próximo $char';
  }

  @override
  String previous(Object char) {
    return 'Anterior $char';
  }

  @override
  String get no_result => 'Sem resultados';

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Deletar';

  @override
  String get start_downloading => 'Começar a baixar agora';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get add_chapters => 'Adicionar Capítulos';

  @override
  String get delete_chapters => 'Deletar Capítulo?';

  @override
  String get default0 => 'Padrão';

  @override
  String get total_chapters => 'Total de Capítulos';

  @override
  String get total_episodes => 'Total de episódios';

  @override
  String get import_local_file => 'Importar arquivo local';

  @override
  String get import_files => 'Arquivos';

  @override
  String get split_epub_chapters => 'Dividir em capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como uma entrada separada';

  @override
  String get nothing_read_recently => 'Nada lido recentemente';

  @override
  String get status => 'Status';

  @override
  String get not_started => 'Não iniciado';

  @override
  String get score => 'Pontuação';

  @override
  String get start_date => 'Data de início';

  @override
  String get finish_date => 'Data de conclusão';

  @override
  String get reading => 'Lendo';

  @override
  String get on_hold => 'Em espera';

  @override
  String get dropped => 'Desistido';

  @override
  String get plan_to_read => 'Planejando ler';

  @override
  String get re_reading => 'Relendo';

  @override
  String get chapters => 'Capítulos';

  @override
  String get add_tracker => 'Adicionar rastreador';

  @override
  String get one_tracker => '1 rastreador';

  @override
  String n_tracker(Object n) {
    return '$n rastreadores';
  }

  @override
  String get tracking => 'Rastreando';

  @override
  String get syncing => 'Sincronizar';

  @override
  String get sync_logged => 'Login bem-sucedido';

  @override
  String get syncing_subtitle =>
      'Sincronize seu progresso em vários dispositivos por meio de um servidor auto-hospedado.';

  @override
  String get last_sync => 'Última sincronização às: ';

  @override
  String get sync_login_browser => 'Entrar com o navegador';

  @override
  String get sync_server => 'Endereço do servidor de sincronização';

  @override
  String get sync_starting => 'Iniciando a sincronização...';

  @override
  String get sync_finished => 'Sincronização concluída';

  @override
  String get sync_failed => 'Falha na sincronização';

  @override
  String get sync_restore_in_progress =>
      'Sincronização ignorada — restauro em curso';

  @override
  String sync_progress_percent(Object percent) {
    return 'Sincronizando… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Sincronizando…';

  @override
  String get sync_button_sync => 'Sincronizar progresso';

  @override
  String get sync_button_upload => 'Apenas enviar';

  @override
  String get sync_button_upload_info =>
      'Esta operação substituirá completamente os dados remotos pelos dados locais!';

  @override
  String get sync_button_download => 'Apenas baixar';

  @override
  String get sync_button_download_info =>
      'Esta operação substituirá completamente os dados locais pelos dados remotos!';

  @override
  String get sync_status_not_configured => 'Não conectado';

  @override
  String get sync_status_checking => 'A verificar ligação...';

  @override
  String get sync_status_connected => 'Conectado';

  @override
  String get sync_status_unauthorized =>
      'Sessão expirada, inicie sessão novamente';

  @override
  String get sync_status_unreachable => 'Servidor inacessível';

  @override
  String get sync_section_general => 'Geral';

  @override
  String get sync_on => 'Ativar sincronização';

  @override
  String get sync_auto => 'Sincronização automática';

  @override
  String get sync_auto_warning =>
      'A sincronização automática é atualmente um recurso experimental!';

  @override
  String get sync_auto_off => 'Desativado';

  @override
  String get sync_auto_5_minutes => 'A cada 5 minutos';

  @override
  String get sync_auto_10_minutes => 'A cada 10 minutos';

  @override
  String get sync_auto_30_minutes => 'A cada 30 minutos';

  @override
  String get sync_auto_1_hour => 'A cada 1 hora';

  @override
  String get sync_auto_3_hours => 'A cada 3 horas';

  @override
  String get sync_auto_6_hours => 'A cada 6 horas';

  @override
  String get sync_auto_12_hours => 'A cada 12 horas';

  @override
  String get dialog_confirm => 'Confirmar';

  @override
  String get description => 'Descrição';

  @override
  String get reorder_navigation => 'Personalizar navegação';

  @override
  String get reorder_navigation_description =>
      'Reorganize e ajuste cada navegação conforme suas necessidades.';

  @override
  String get floating_navigation_bar => 'Barra de navegação flutuante';

  @override
  String get floating_navigation_bar_description =>
      'Usar uma cápsula flutuante em vez da barra de navegação padrão fixa.';

  @override
  String get show_updates_badge => 'Mostrar selo no ícone de Atualizações';

  @override
  String get show_updates_badge_description =>
      'Conta os capítulos encontrados desde a última vez que você abriu Atualizações.';

  @override
  String get full_screen_player => 'Usar tela cheia';

  @override
  String get full_screen_player_info =>
      'Usar automaticamente tela cheia ao reproduzir um vídeo.';

  @override
  String episode_progress(Object n) {
    return 'Progresso: $n';
  }

  @override
  String n_episodes(int n) {
    return '$n episódios';
  }

  @override
  String missing_episodes(num count) {
    return 'Faltam $count episódios';
  }

  @override
  String get manga_sources => 'Fontes de Manga';

  @override
  String get anime_sources => 'Fontes de Anime';

  @override
  String get novel_sources => 'Fontes de novels';

  @override
  String get anime_extensions => 'Extensões de Anime';

  @override
  String get manga_extensions => 'Extensões de Manga';

  @override
  String get novel_extensions => 'Extensões de novels';

  @override
  String get extension_settings => 'Configurações de extensão';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'Você ainda não tem categorias';

  @override
  String get watching => 'Assistindo';

  @override
  String get plan_to_watch => 'Planejando assistir';

  @override
  String get re_watching => 'Reassistindo';

  @override
  String get episodes => 'Episódios';

  @override
  String get download => 'Baixar';

  @override
  String get new_update_available => 'Nova atualização disponível';

  @override
  String get searching_for_updates => 'Procurando atualizações...';

  @override
  String get no_new_updates_available => 'Sem novas atualizações disponíveis';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String uninstall_extension(Object ext) {
    return 'Desinstalar a extensão $ext?';
  }

  @override
  String double_tap_search_hint(Object type) {
    return 'Toque duas vezes para pesquisar todos os $type';
  }

  @override
  String get show_nav_double_tap_tooltip =>
      'Mostrar dica de pesquisa por toque duplo';

  @override
  String get show_nav_double_tap_tooltip_subtitle =>
      'Mostra uma dica nos destinos Mangá/Anime/Novel explicando que o toque duplo abre a pesquisa global.';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" já está na sua biblioteca através de $source.';
  }

  @override
  String get add_anyway => 'Adicionar mesmo assim';

  @override
  String get extension_detail => 'Detalhe da extensão';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar à tela';

  @override
  String get scale_type_stretch => 'Esticar';

  @override
  String get scale_type_fit_width => 'Ajustar à largura';

  @override
  String get scale_type_fit_height => 'Ajustar à altura';

  @override
  String get scale_type_original_size => 'Tamanho original';

  @override
  String get scale_type_smart_fit => 'Ajuste inteligente';

  @override
  String get page_preload_amount => 'Quantidade de páginas a pré-carregar';

  @override
  String get page_preload_amount_subtitle =>
      'A quantidade de páginas a ser pré-carregada durante a leitura. Valores maiores resultarão em uma experiência de leitura mais suave, ao custo de maior uso de cache e rede.';

  @override
  String get image_loading_error => 'Esta imagem não pôde ser carregada';

  @override
  String get add_episodes => 'Adicionar Episódios';

  @override
  String get video_quality => 'Qualidade';

  @override
  String get video_subtitle => 'Legenda';

  @override
  String get check_for_extension_updates =>
      'Verificar atualizações de extensões';

  @override
  String get auto_extensions_updates => 'Atualizações automáticas de extensões';

  @override
  String get auto_extensions_updates_subtitle =>
      'Atualizará automaticamente a extensão quando uma nova versão estiver disponível.';

  @override
  String get check_for_app_updates =>
      'Verificar atualizações do app na inicialização';

  @override
  String get reading_mode => 'Modo de leitura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_color => 'Cor de fundo';

  @override
  String get white => 'Branco';

  @override
  String get black => 'Preto';

  @override
  String get grey => 'Cinza';

  @override
  String get automaic => 'Automático';

  @override
  String get load_more => 'Carregar mais';

  @override
  String get cancel_all_for_this_series => 'Cancelar tudo para esta série';

  @override
  String get move_to_top => 'Mover para o topo';

  @override
  String get move_series_to_top => 'Mover série para o topo';

  @override
  String get move_to_bottom => 'Mover para o final';

  @override
  String get move_series_to_bottom => 'Mover série para o final';

  @override
  String get login => 'Entrar';

  @override
  String login_into(Object tracker) {
    return 'Entrar no $tracker';
  }

  @override
  String get email_adress => 'Endereço de email';

  @override
  String get password => 'Senha';

  @override
  String log_out_from(Object tracker) {
    return 'Sair do $tracker?';
  }

  @override
  String get log_out => 'Sair';

  @override
  String get update_pending => 'Atualização pendente';

  @override
  String get update_all => 'Atualizar tudo';

  @override
  String get backup_and_restore => 'Backup e restauração';

  @override
  String get create_backup => 'Criar backup';

  @override
  String get restore_backup => 'Restaurar backup';

  @override
  String get encrypt_backups => 'Encriptar cópias de segurança';

  @override
  String get encrypt_backups_info =>
      'Proteger cópias com palavra-passe através de encriptação AES';

  @override
  String get no_secure_storage => 'Armazenamento seguro não encontrado';

  @override
  String get no_keyring_warning =>
      'Este sistema não possui serviço de porta-chaves (ex. gnome-keyring ou kwallet no Linux), pelo que a palavra-passe não pode ser guardada com segurança.\n\nGuardar sem encriptação na base de dados local?';

  @override
  String get enter_backup_password => 'Introduza a palavra-passe da cópia';

  @override
  String get incorrect_password_try_again =>
      'Palavra-passe incorreta, tente novamente.';

  @override
  String get set_backup_password => 'Criar palavra-passe para a cópia';

  @override
  String get confirm_password => 'Confirmar palavra-passe';

  @override
  String get passwords_do_not_match => 'As palavras-passe não coincidem';

  @override
  String get password_required_to_restore =>
      'É necessária uma palavra-passe para restaurar esta cópia.';

  @override
  String get backup_frequency => 'Frequência de backup';

  @override
  String get backup_location => 'Localização do backup';

  @override
  String get backup_and_restore_warning_info =>
      'Você deve manter cópias dos backups em outros locais também';

  @override
  String get library_entries => 'Entradas da biblioteca';

  @override
  String get chapters_and_episode => 'Capítulos e episódios';

  @override
  String get every_6_hours => 'A cada 6 horas';

  @override
  String get every_12_hours => 'A cada 12 horas';

  @override
  String get daily => 'Diariamente';

  @override
  String get every_2_days => 'A cada 2 dias';

  @override
  String get weekly => 'Semanalmente';

  @override
  String get restore_backup_warning_title =>
      'Restaurar um backup irá sobrescrever todos os dados existentes.\n\nContinuar restaurando?';

  @override
  String get restore_sync_question_title => 'Sincronizar este restauro?';

  @override
  String get restore_sync_question_confirm => 'Sim, sincronizar';

  @override
  String get restore_sync_disabled_question_title =>
      'A sincronização está desativada';

  @override
  String get restore_sync_disabled_question_message =>
      'A sincronização está desligada. Pretende ligá-la e enviar os dados restaurados?';

  @override
  String get restore_sync_question_reenable => 'Sim, reativar e sincronizar';

  @override
  String get restore_sync_question_keep_disabled => 'Manter desativada';

  @override
  String get restore_sync_uploading =>
      'A sincronizar dados restaurados com o servidor…';

  @override
  String get restore_sync_upload_success =>
      'Dados restaurados sincronizados com o servidor';

  @override
  String get services => 'Serviços';

  @override
  String get tracking_warning_info =>
      'Sincronização unidirecional para atualizar o progresso do capítulo em serviços de rastreamento. Configure o rastreamento para entradas individuais a partir do botão de rastreamento.';

  @override
  String get use_page_tap_zones => 'Usar zonas de toque da página';

  @override
  String get manage_trackers => 'Gerenciar rastreadores';

  @override
  String get restore => 'Restaurar';

  @override
  String get backups => 'Backups';

  @override
  String get by_scanlator => 'Por scanlator';

  @override
  String get by_name => 'Por nome';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Rolagem automática';

  @override
  String get video_audio => 'Áudio';

  @override
  String get video_audio_info =>
      'Idiomas preferidos, correção de tom, canais de áudio';

  @override
  String get player => 'Jogador';

  @override
  String get markEpisodeAsSeenSetting =>
      'Em que ponto marcar o episódio como visto';

  @override
  String get mark_duplicate_chapters_read =>
      'Marcar números de capítulos duplicados como lidos';

  @override
  String get skip_read_chapters => 'Pular capítulos lidos';

  @override
  String get skip_read_chapters_subtitle =>
      'Os botões de próximo e anterior capítulo ignoram os já lidos.';

  @override
  String get skip_filtered_chapters => 'Pular capítulos filtrados';

  @override
  String get skip_duplicate_chapters => 'Pular capítulos duplicados';

  @override
  String get skip_duplicate_chapters_subtitle =>
      'Ler uma cópia de cada número de capítulo, da mesma scanlator quando houver uma.';

  @override
  String get default_skip_intro_length =>
      'Duração padrão para pular a introdução';

  @override
  String get default_playback_speed_length =>
      'Duração padrão da velocidade de reprodução';

  @override
  String get updateProgressAfterReading =>
      'Atualize o progresso após a leitura';

  @override
  String get no_sources_installed => 'Nenhuma fonte instalada!';

  @override
  String get show_extensions => 'Mostrar extensões';

  @override
  String get default_skip_forward_skip_length =>
      'Comprimento padrão do salto para frente';

  @override
  String get enable_auto_skip => 'Habilitar auto skip';

  @override
  String get aniskip_button_timeout => 'Timeout do botão';

  @override
  String get skip_opening => 'Pular abertura';

  @override
  String get skip_ending => 'Pular encerramento';

  @override
  String get fullscreen => 'Tela cheia';

  @override
  String get fullscreen_wayland_info =>
      'No Wayland, não é aplicado ao abrir: colocar a janela em tela cheia pode travar o app (um bug do Flutter).';

  @override
  String get update_library => 'Atualizar biblioteca';

  @override
  String updating_library(Object cur, num failed, Object max) {
    return 'Atualizando biblioteca ($cur / $max) - Falha: $failed';
  }

  @override
  String get next_chapter => 'Próximo capítulo';

  @override
  String get next_5_chapters => 'Próximos 5 capítulos';

  @override
  String get next_10_chapters => 'Próximos 10 capítulos';

  @override
  String get next_25_chapters => 'Próximos 25 capítulos';

  @override
  String get all_chapters => 'Todos os capítulos';

  @override
  String get next_episode => 'Próximo episódio';

  @override
  String get next_5_episodes => 'Próximos 5 episódios';

  @override
  String get next_10_episodes => 'Próximos 10 episódios';

  @override
  String get next_25_episodes => 'Próximos 25 episódios';

  @override
  String get all_episodes => 'Todos os episódios';

  @override
  String get cover_saved => 'Capa salva';

  @override
  String get set_as_cover => 'Definir como capa';

  @override
  String get use_this_as_cover_art => 'Usar isso como arte de capa?';

  @override
  String get save => 'Salvar';

  @override
  String get picture_saved => 'Foto salva';

  @override
  String get cover_updated => 'Capa atualizada';

  @override
  String get include_subtitles => 'Incluir legendas';

  @override
  String get blend_mode_default => 'Padrão';

  @override
  String get blend_mode_multiply => 'Multiplicar';

  @override
  String get blend_mode_screen => 'Tela';

  @override
  String get blend_mode_overlay => 'Sobrepor';

  @override
  String get blend_mode_colorDodge => 'Desvio de cor';

  @override
  String get blend_mode_lighten => 'Clarear';

  @override
  String get blend_mode_colorBurn => 'Queimar cor';

  @override
  String get blend_mode_darken => 'Escurecer';

  @override
  String get blend_mode_difference => 'Diferença';

  @override
  String get blend_mode_saturation => 'Saturação';

  @override
  String get blend_mode_softLight => 'Luz suave';

  @override
  String get blend_mode_plus => 'Mais';

  @override
  String get blend_mode_exclusion => 'Exclusão';

  @override
  String get custom_color_filter => 'Filtro de cor personalizado';

  @override
  String get color_filter_blend_mode => 'Modo de mistura de filtro de cor';

  @override
  String get enable_all => 'Ativar todos';

  @override
  String get disable_all => 'Desativar todos';

  @override
  String get font => 'Fonte';

  @override
  String get color => 'Cor';

  @override
  String get font_size => 'Tamanho da fonte';

  @override
  String get text => 'Texto';

  @override
  String get border => 'Borda';

  @override
  String get background => 'Fundo';

  @override
  String get no_subtite_warning_message =>
      'Não tem efeito porque não há faixas de legenda neste vídeo';

  @override
  String get grid_size => 'Tamanho da grade';

  @override
  String n_per_row(Object n) {
    return '$n por linha';
  }

  @override
  String get horizontal_continious => 'Contínuo horizontal';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Ativar legendas';

  @override
  String get subtitles_on_by_default_info =>
      'Se desativado, os episódios começam sem legendas até você escolher uma faixa.';

  @override
  String get use_libass => 'Ativar libass';

  @override
  String get use_libass_info =>
      'Use a renderização de legendas baseada em libass para o backend nativo.';

  @override
  String get override_ass_subtitles => 'Usar meu estilo de legendas';

  @override
  String get override_ass_subtitles_info =>
      'Aplica seu tamanho e cores a todas as legendas, incluindo ASS. Se desativado, as legendas usam o estilo padrão';

  @override
  String get torrent_stream => 'Transmissão de Torrent';

  @override
  String get add_torrent => 'Adicionar torrent';

  @override
  String get enter_torrent_hint_text =>
      'Digite o URL do magnet ou do arquivo torrent';

  @override
  String get torrent_url => 'URL do torrent';

  @override
  String get or => 'OU';

  @override
  String get advanced => 'Avançado';

  @override
  String get advanced_info => 'Configuração mpv';

  @override
  String n_hour_ago(Object hour) {
    return 'há $hour hora';
  }

  @override
  String n_hours_ago(Object hours) {
    return 'há $hours horas';
  }

  @override
  String n_minute_ago(Object minute) {
    return 'há $minute minuto';
  }

  @override
  String n_minutes_ago(Object minutes) {
    return 'há $minutes minutos';
  }

  @override
  String n_day_ago(Object day) {
    return 'há $day dia';
  }

  @override
  String get now => 'agora';

  @override
  String library_last_updated(Object lastUpdated) {
    return 'Biblioteca atualizada pela última vez: $lastUpdated';
  }

  @override
  String get data_and_storage => 'Dados e armazenamento';

  @override
  String get download_location_info => 'Usado para downloads de capítulos';

  @override
  String get storage => 'Armazenamento';

  @override
  String get clear_chapter_and_episode_cache =>
      'Limpar cache de capítulos e episódios';

  @override
  String get cache_cleared => 'Cache limpo';

  @override
  String get clear_chapter_or_episode_cache_on_app_launch =>
      'Limpar cache de capítulos/episódios ao iniciar o aplicativo';

  @override
  String get app_settings => 'Configurações do aplicativo';

  @override
  String get sources_settings => 'Configurações de fontes';

  @override
  String get include_sensitive_settings =>
      'Incluir configurações sensíveis (ex.: tokens de login de rastreadores)';

  @override
  String get create => 'Criar';

  @override
  String get downloads_are_limited_to_wifi =>
      'Os downloads estão limitados apenas ao Wi-Fi';

  @override
  String get recommendations => 'Recomendações';

  @override
  String get manga_extensions_repo => 'Repositório de extensões de mangás';

  @override
  String get anime_extensions_repo => 'Repositório de extensões de animes';

  @override
  String get novel_extensions_repo => 'Repositório de extensões de romances';

  @override
  String get android_proxy_server =>
      'Servidor proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obter servidor de sincronização aqui';

  @override
  String get undefined => 'Indefinido';

  @override
  String get empty_extensions_repo =>
      'Você não tem nenhum URL de repositório aqui';

  @override
  String get add_extensions_repo => 'Adicionar URL do repositório';

  @override
  String get remove_extensions_repo => 'Remover URL do repositório';

  @override
  String get manage_manga_repo_urls =>
      'Gerenciar URLs do repositório de mangás';

  @override
  String get manage_anime_repo_urls =>
      'Gerenciar URLs do repositório de animes';

  @override
  String get manage_novel_repo_urls =>
      'Gerenciar URLs do repositório de romances';

  @override
  String get url_cannot_be_empty => 'A URL não pode estar vazia';

  @override
  String get repo_url => 'URL do repositório';

  @override
  String get invalid_url_format => 'Formato de URL inválido';

  @override
  String get clear_all_sources => 'Limpar todas as fontes';

  @override
  String get clear_all_sources_msg =>
      'Isso limpará completamente todas as fontes do aplicativo.';

  @override
  String get sources_cleared => 'Fontes limpas!';

  @override
  String get repo_added => 'Repositório de fontes adicionado!';

  @override
  String get repo_already_exists => 'O repositório já existe!';

  @override
  String get add_repo => 'Adicionar repositório?';

  @override
  String get add_repo_sources_to_add =>
      'Listas de extensões que serão adicionadas:';

  @override
  String get add_repo_warning =>
      'Extensões desses repositórios são executadas dentro do app. Adicione apenas repositórios em que você confia.';

  @override
  String get genre_search_library => 'Pesquisar gênero na biblioteca';

  @override
  String get genre_search_source => 'Explorar na fonte';

  @override
  String get source_not_added => 'A fonte não está instalada!';

  @override
  String get load_own_subtitles => 'Carregar suas próprias legendas...';

  @override
  String get search_subtitles => 'Pesquisar legendas online...';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositório não é um índice de extensões compatível.';

  @override
  String get end_of_chapter => 'Fim do capítulo';

  @override
  String get chapter_completed => 'Capítulo concluído';

  @override
  String get continue_to_next_chapter =>
      'Continue rolando para ler o próximo capítulo';

  @override
  String get no_next_chapter => 'Nenhum próximo capítulo';

  @override
  String get you_have_finished_reading => 'Você terminou de ler';

  @override
  String get return_to_the_list_of_chapters => 'Retornar à lista de capítulos';

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleração de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Ative/desative se estiver enfrentando bugs ou travamentos';

  @override
  String get track_library_navigate => 'Ir para entrada local existente';

  @override
  String get track_library_add => 'Adicionar à biblioteca local';

  @override
  String get track_library_add_confirm =>
      'Adicionar item rastreado à biblioteca local';

  @override
  String get track_library_not_logged =>
      'Faça login no rastreador correspondente para usar este recurso!';

  @override
  String get track_library_switch => 'Mudar para outro rastreador';

  @override
  String get go_back => 'Voltar';

  @override
  String get enable_discord_rpc => 'Ativar Discord RPC';

  @override
  String get hide_discord_rpc_incognito =>
      'Ocultar Discord RPC no modo Incógnito';

  @override
  String get rpc_show_reading_watching_progress =>
      'Mostrar capítulo atual no Discord (requer reinicialização)';

  @override
  String get rpc_show_title => 'Mostrar título atual no Discord';

  @override
  String get rpc_show_cover_image => 'Mostrar imagem de capa atual no Discord';

  @override
  String get enable_mpv => 'Ativar shaders / scripts mpv';

  @override
  String get mpv_info => 'Suporta scripts .js em mpv/scripts/';

  @override
  String get mpv_redownload => 'Baixar novamente arquivos de configuração mpv';

  @override
  String get mpv_redownload_info =>
      'Substitui arquivos de configuração antigos por novos!';

  @override
  String get mpv_download =>
      'Arquivos de configuração MPV são necessários!\nBaixar agora?';

  @override
  String get custom_buttons => 'Botões personalizados';

  @override
  String get custom_buttons_info =>
      'Executar código lua com botões personalizados';

  @override
  String get custom_buttons_edit => 'Editar botões personalizados';

  @override
  String get custom_buttons_add => 'Adicionar botão personalizado';

  @override
  String get custom_buttons_added => 'Botão personalizado adicionado!';

  @override
  String get custom_buttons_delete => 'Excluir botão personalizado';

  @override
  String get custom_buttons_text => 'Texto do botão';

  @override
  String get custom_buttons_text_req => 'Texto do botão obrigatório';

  @override
  String get custom_buttons_js_code => 'Código lua';

  @override
  String get custom_buttons_js_code_req => 'Código lua obrigatório';

  @override
  String get custom_buttons_js_code_long =>
      'Código lua (em pressionamento longo)';

  @override
  String get custom_buttons_startup => 'Código lua (na inicialização)';

  @override
  String get custom_buttons_add_warning =>
      'Este botão executa o código Lua abaixo no player de vídeo, que pode acessar seus arquivos e executar programas. Adicione-o apenas se confiar na origem deste link.';

  @override
  String get decoder => 'Decodificador';

  @override
  String get decoder_info =>
      'Decodificação de hardware, formato de pixel, debanding';

  @override
  String get enable_gpu_next => 'Ativar gpu-next (apenas Android)';

  @override
  String get enable_gpu_next_info =>
      'Um novo mecanismo de renderização de vídeo';

  @override
  String get debanding => 'Debanding';

  @override
  String get use_yuv420p => 'Usar formato de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Pode corrigir telas pretas em alguns codecs de vídeo, também pode melhorar o desempenho às custas da qualidade';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_preferred_languages_info =>
      'Idioma(s) de áudio para selecionar por padrão em um vídeo com múltiplos fluxos de áudio, códigos de idioma de 2/3 letras (ex: pt, en, es). Múltiplos valores podem ser delimitados por vírgula.';

  @override
  String get enable_audio_pitch_correction => 'Ativar correção de tom de áudio';

  @override
  String get enable_audio_pitch_correction_info =>
      'Impede que o áudio fique agudo em velocidades mais rápidas e grave em velocidades mais lentas';

  @override
  String get audio_channels => 'Canais de áudio';

  @override
  String get volume_boost_cap => 'Limite de amplificação de volume';

  @override
  String get internal_player => 'Reprodutor interno';

  @override
  String get internal_player_info => 'Progresso, controles, orientação';

  @override
  String get subtitle_delay_text => 'Atraso de legendas';

  @override
  String get subtitle_delay => 'Atraso (ms)';

  @override
  String get audio_delay => 'Atraso de áudio (ms)';

  @override
  String get audio_delay_subtitle =>
      'Reproduz o som mais tarde (positivo) ou mais cedo (negativo) que a imagem. Mantido de um episódio para o outro.';

  @override
  String get subtitle_speed => 'Velocidade';

  @override
  String get tracks => 'Faixas';

  @override
  String get playback_speed => 'Velocidade de reprodução';

  @override
  String get shaders => 'Shaders';

  @override
  String get video_fit => 'Ajustar';

  @override
  String get calendar => 'Calendário';

  @override
  String get calendar_no_data => 'Ainda não há dados.';

  @override
  String get calendar_info =>
      'O calendário só pode prever o próximo upload de capítulo com base nos uploads anteriores. Alguns dados podem não ser 100% precisos!';

  @override
  String in_n_day(Object days) {
    return 'em $days dia';
  }

  @override
  String in_n_days(Object days) {
    return 'em $days dias';
  }

  @override
  String get clear_library => 'Limpar biblioteca';

  @override
  String get clear_library_desc =>
      'Escolha limpar todas as entradas de manga, anime e/ou novel';

  @override
  String get watch_order => 'Ordem de visualização';

  @override
  String get watch_order_role_current => 'Atual';

  @override
  String get watch_order_role_previous => 'Anterior';

  @override
  String get watch_order_role_next => 'Próximo';

  @override
  String get watch_order_source_release_order => 'Ordem de lançamento';

  @override
  String watch_order_source_community_list(String name, String author) {
    return '$name por $author';
  }

  @override
  String watch_order_source_official_collection(String name) {
    return 'Coleção oficial do Trakt: $name';
  }

  @override
  String watch_order_source_trakt_collection(String name) {
    return 'Coleção do Trakt: $name';
  }

  @override
  String watch_order_source_seasons(String title) {
    return 'Temporadas de $title';
  }

  @override
  String get watch_order_select_source => 'Fonte da ordem';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episódio $number';
  }

  @override
  String get sequels => 'Sequências';

  @override
  String recommendation_rating_accessibility(String rating) {
    return 'Avaliação $rating';
  }

  @override
  String get local_folder_structure => 'Estrutura de uma pasta local';

  @override
  String get local_folder => 'Pastas locais';

  @override
  String get add_local_folder => 'Adicionar pasta local';

  @override
  String get rescan_local_folder => 'Reescanear todas as pastas locais agora';

  @override
  String get clear_local_library => 'Limpar biblioteca local';

  @override
  String get clear_local_library_desc =>
      'Remover pastas e arquivos locais da biblioteca.';

  @override
  String get clear_local_library_msg =>
      'Isto removerá as pastas e arquivos da biblioteca sem apagar ficheiros do disco.';

  @override
  String get custom => 'Personalizado';

  @override
  String failed_to_create_cbz(Object error) {
    return 'Falha ao criar CBZ: $error';
  }

  @override
  String error_reading_cover_image(Object error) {
    return 'Erro ao ler capa: $error';
  }

  @override
  String error_reading_metadata(Object error) {
    return 'Erro ao ler metadados: $error';
  }

  @override
  String error_reading_chapter_cover_image(Object error) {
    return 'Erro ao ler capa do capítulo: $error';
  }

  @override
  String error_reading_archive_cover_image(Object error) {
    return 'Erro ao ler capa do arquivo: $error';
  }

  @override
  String error_getting_local_library(Object error) {
    return 'Erro ao obter biblioteca local: $error';
  }

  @override
  String get export_metadata => 'Exportar metadados';

  @override
  String get exported => 'Exportado';

  @override
  String failed_to_export_metadata(Object error) {
    return 'Falha ao exportar metadados: $error';
  }

  @override
  String get cloudflare_resolution_webview_server_start_failed =>
      'Não foi possível iniciar o servidor Webview para Cloudflare.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirou';
  }

  @override
  String get video_list_empty => 'A lista de vídeos está vazia';

  @override
  String could_not_launch_url(Object url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get text_align => 'Alinhamento do texto';

  @override
  String get line_height => 'Altura da linha';

  @override
  String get show_scroll_percentage => 'Mostrar porcentagem de rolagem';

  @override
  String get remove_extra_paragraph_spacing =>
      'Remover espaçamento extra de parágrafos';

  @override
  String select_label_color(Object label) {
    return 'Selecionar cor de $label';
  }

  @override
  String get default_user_agent => 'Agente do usuário padrão';

  @override
  String get forceLandscapeMode => 'Forçar modo paisagem';

  @override
  String get forceLandscapeModeSubtitle =>
      'Força o player a usar a orientação de paisagem.';

  @override
  String get remember_player_volume => 'Lembrar volume';

  @override
  String get remember_player_volume_subtitle =>
      'Iniciar cada episódio no volume em que o anterior terminou.';

  @override
  String get remember_player_brightness => 'Lembrar brilho';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Provedor DNS';

  @override
  String get tracked => 'Rastreado';

  @override
  String get auth_unlock_msg => 'Autentique-se para desbloquear Mangayomi';

  @override
  String get app_locked => 'Mangayomi está bloqueado';

  @override
  String get authenticating => 'Autenticando...';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get security => 'Segurança';

  @override
  String get auth_to_change_security_setting =>
      'Autentique-se para alterar as configurações de segurança';

  @override
  String get app_lock => 'Bloqueio do aplicativo';

  @override
  String get app_lock_delay => 'Bloquear após';

  @override
  String get app_lock_delay_immediately => 'Sair do app';

  @override
  String app_lock_delay_minutes(int n) {
    return '$n min fora';
  }

  @override
  String get app_lock_delay_launch_only => 'Somente ao iniciar o app';

  @override
  String get secure_screen => 'Tela segura';

  @override
  String get secure_screen_subtitle =>
      'Oculta o app no seletor de apps e, no Android, de capturas de tela e gravações de tela.';

  @override
  String get secure_screen_never => 'Nunca';

  @override
  String get secure_screen_incognito => 'No modo anônimo';

  @override
  String get secure_screen_always => 'Sempre';

  @override
  String get background_work => 'Trabalho em segundo plano';

  @override
  String get background_work_in_progress => 'Trabalhando…';

  @override
  String get background_downloading => 'Baixando';

  @override
  String get background_updating_library => 'Atualizando biblioteca';

  @override
  String get background_restoring => 'Restaurando backup';

  @override
  String get background_syncing => 'Sincronizando';

  @override
  String get background_cancel_downloads => 'Cancelar downloads';

  @override
  String get background_stop_update => 'Parar atualização';

  @override
  String get hide_notification_content => 'Ocultar conteúdo das notificações';

  @override
  String get hide_notification_content_subtitle =>
      'As notificações mostram o que o app está fazendo, sem citar séries ou capítulos.';

  @override
  String get require_biometric_or_device_credential =>
      'Requer autenticação biométrica ou credenciais do dispositivo para abrir o aplicativo';

  @override
  String get biometric_or_device_credential_not_available =>
      'A autenticação biométrica não está disponível neste dispositivo';

  @override
  String get app_lock_description =>
      'Quando o bloqueio do aplicativo está ativado, você será solicitado a se autenticar\na cada vez que você abrir o aplicativo ou retornar do fundo.';

  @override
  String get keep_screen_on => 'Manter a tela ligada';

  @override
  String get webtoon_side_padding => 'Espaçamento lateral da Webtoon';

  @override
  String get show_page_gaps => 'Mostrar espaços de página';

  @override
  String get invert_colors => 'Inverter cores';

  @override
  String get grayscale => 'Escala de cinzas';

  @override
  String get brightness => 'Brilho';

  @override
  String get video_filters => 'Filtros de vídeo';

  @override
  String get video_filter_contrast => 'Contraste';

  @override
  String get video_filter_saturation => 'Saturação';

  @override
  String get video_filter_gamma => 'Gama';

  @override
  String get video_filter_hue => 'Matiz';

  @override
  String get volume => 'Volume';

  @override
  String get contrast => 'Contraste';

  @override
  String get saturation => 'Saturação';

  @override
  String get navigation_layout => 'Layout de navegação';

  @override
  String get nav_layout_default => 'Padrão';

  @override
  String get nav_layout_l_shaped => 'Em forma de L';

  @override
  String get nav_layout_kindle => 'Kindle';

  @override
  String get nav_layout_edge => 'Borda';

  @override
  String get nav_layout_right_and_left => 'Direita e esquerda';

  @override
  String get nav_layout_disabled => 'Desabilitado';

  @override
  String get color_enhancements => 'Aprimoramentos de cor';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Média por título';

  @override
  String get completion_rate => 'Taxa de conclusão';

  @override
  String get watching_time => 'Tempo assistido';

  @override
  String get reading_time => 'Tempo de leitura';

  @override
  String get read_percentage => 'Percentual de leitura';

  @override
  String get entries => 'Entradas';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Baixe e configure o servidor proxy necessário para usar extensões Mihon.';

  @override
  String get mihon_proxy_server => 'Servidor proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Baixe o pacote do servidor proxy antes de usar as extensões Mihon. Inclui JRE e JAR do servidor.';

  @override
  String get checking_files => 'Verificando arquivos';

  @override
  String get files_installed => 'Arquivos instalados';

  @override
  String get files_missing => 'Arquivos faltando';

  @override
  String get update_files => 'Atualizar arquivos';

  @override
  String get up_to_date => 'Atualizado';

  @override
  String get detect_files_in_selected_folder =>
      'Detectar arquivos na pasta selecionada';

  @override
  String get preparing_download => 'Preparando download...';

  @override
  String get install_location => 'Local de instalação';

  @override
  String get jre_executable => 'Executável JRE';

  @override
  String get extension_server_jar => 'JAR do servidor de extensões';

  @override
  String get installed_version => 'Versão instalada';

  @override
  String get latest_version => 'Versão mais recente';

  @override
  String get set_proxy_address => 'Definir endereço do proxy';

  @override
  String get no_newer_proxy_server_release_available =>
      'Nenhuma versão mais recente do servidor proxy disponível.';

  @override
  String get could_not_check_proxy_server_updates =>
      'Não foi possível verificar atualizações do servidor proxy.';

  @override
  String get no_extension_server_bundle_available_for_this_platform =>
      'Nenhum pacote de servidor de extensões disponível para esta plataforma.';

  @override
  String get downloaded_bundle_missing_expected_files =>
      'O pacote baixado não contém os arquivos esperados.';

  @override
  String get extension_server_files_ready =>
      'Arquivos do servidor de extensões prontos.';

  @override
  String get select_extension_server_folder =>
      'Selecionar pasta do servidor de extensões';

  @override
  String get selected_folder_does_not_exist =>
      'A pasta selecionada não existe.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Nenhum arquivo encontrado na pasta selecionada.';

  @override
  String get extension_server_files_linked =>
      'Arquivos do servidor vinculados.';

  @override
  String get proxy_server_ip_hint =>
      'IP do servidor (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Não configurado';

  @override
  String get start_server_on_launch => 'Iniciar servidor ao arrancar';

  @override
  String get runtime_status => 'Estado do runtime';

  @override
  String get running => 'Em execução';

  @override
  String get stopped => 'Parado';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Parar';

  @override
  String get webview => 'Webview';

  @override
  String get tts => 'Conversão de texto em fala';

  @override
  String get tts_speed => 'Velocidade';

  @override
  String get tts_pitch => 'Tom';

  @override
  String get tts_language => 'Linguagem';

  @override
  String get tts_stop => 'Parar';

  @override
  String get tts_play => 'Reproduzir';

  @override
  String get tts_pause => 'Pausa';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Próxima frase';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Parágrafo $current de $total';
  }

  @override
  String get tts_default => 'Padrão';

  @override
  String get webtoon_disable_zoom_out => 'Desativar zoom out do Webtoon';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Toque duplo para zoom no Webtoon';

  @override
  String get navigate_to_pan => 'Navegar para arrastar';

  @override
  String get navigate_to_pan_subtitle =>
      'Mover a imagem ampliada antes de mudar de página';

  @override
  String get split_wide_pages => 'Dividir páginas duplas';

  @override
  String get split_tall_images => 'Dividir imagens altas';

  @override
  String get split_tall_images_subtitle =>
      'Webtoon: mostra imagens muito altas em fatias, decodificadas uma por vez, para usar menos memória. Não funciona com Cortar bordas.';

  @override
  String get dual_page_invert => 'Inverter metades de páginas cortadas';

  @override
  String get dual_page_rotate_to_fit => 'Rotacionar para caber';

  @override
  String get dual_page_rotate_to_fit_invert => 'Inverter direção de rotação';

  @override
  String get double_page_single_first_page => 'Primeira página individual';

  @override
  String get double_page_single_first_page_subtitle =>
      'Exibir a primeira página sozinha no modo de página dupla';

  @override
  String get double_page_auto => 'Página dupla automática';

  @override
  String get double_page_auto_subtitle =>
      'Mudar automaticamente para modo de página dupla em paisagem';

  @override
  String get landscape_zoom => 'Zoom automático em modo paisagem';

  @override
  String get zoom_start_position => 'Posição inicial do zoom';

  @override
  String get zoom_start_left => 'Esquerda';

  @override
  String get zoom_start_right => 'Direita';

  @override
  String get zoom_start_center => 'Centro';

  @override
  String get tapping_inversion => 'Inversão de toque';

  @override
  String get tapping_inversion_none => 'Nenhum';

  @override
  String get tapping_inversion_horizontal => 'Horizontal';

  @override
  String get tapping_inversion_vertical => 'Vertical';

  @override
  String get tapping_inversion_both => 'Ambos';

  @override
  String get flash_on_page_change => 'Piscar ao mudar de página';

  @override
  String get flash_on_page_change_subtitle => 'Assistente anti-retenção AMOLED';

  @override
  String get flash_color => 'Cor do flash';

  @override
  String get flash_color_black => 'Preto';

  @override
  String get flash_color_white => 'Branco';

  @override
  String get flash_color_white_black => 'Branco e Preto';

  @override
  String flash_interval(String n) {
    return 'Intervalo do flash: $n páginas';
  }

  @override
  String flash_duration(String n) {
    return 'Duração do flash: $n ms';
  }

  @override
  String get show_navigation_overlay_on_start =>
      'Mostrar sobreposição de navegação ao iniciar';

  @override
  String get reader_hide_threshold => 'Limite de ocultação do leitor';

  @override
  String get reader_hide_threshold_highest => 'Mais alto (5 px)';

  @override
  String get reader_hide_threshold_high => 'Alto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Baixo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Mais baixo (47 px)';

  @override
  String get error_no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get app_ui_scale => 'Escala de interface';

  @override
  String get app_ui_scale_subtitle =>
      'Torne a interface maior ou menor para se adequar à sua tela e distância de visualização.';

  @override
  String get allow_concurrent_downloads => 'Permitir downloads simultâneos';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Baixe de diferentes fontes ao mesmo tempo. Uma única fonte ainda baixa um capítulo por vez para que não seja sobrecarregada. Desative para fazer download um por vez em todos os lugares.';

  @override
  String get download_delay => 'Atraso de download';

  @override
  String get download_delay_subtitle =>
      'Desativado. Adicione uma espera com jitter aleatório entre os capítulos para ser mais gentil nas fontes.';

  @override
  String get save_search => 'Salvar pesquisa';

  @override
  String get saved_searches => 'Pesquisas salvas';

  @override
  String get enter_search_to_save_first =>
      'Digite uma pesquisa para salvar primeiro';

  @override
  String get no_saved_searches =>
      'Nenhuma pesquisa salva para esta fonte ainda.\nExecute uma pesquisa e escolha \"Salvar pesquisa\".';

  @override
  String get source => 'Fonte';

  @override
  String get something_went_wrong => 'Algo correu mal';

  @override
  String get startup_failed =>
      'Mangayomi não conseguiu concluir a inicialização';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes sem resultados',
      one: '1 fonte sem resultados',
    );
    return '$_temp0';
  }

  @override
  String get import_mode_title => 'Como deseja importar?';

  @override
  String get import_mode_message =>
      'Escolha se pretende fundir esta cópia com a biblioteca atual ou substituir tudo.';

  @override
  String get import_mode_keep_existing => 'Fundir';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Adiciona novas séries e atualiza existentes. Nada será removido.';

  @override
  String get import_mode_replace => 'Substituir';

  @override
  String get import_mode_replace_subtitle =>
      'Apaga a biblioteca atual e substitui-a por esta cópia.';

  @override
  String get replace_summary_title => 'Pronto para substituir a biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Isto apagará $currentCount séries e substituirá por $backupCount séries desta cópia.';
  }

  @override
  String get replace_summary_confirm => 'Substituir';

  @override
  String replace_result_message(Object count) {
    return 'Biblioteca substituída por $count séries da cópia.';
  }

  @override
  String get category_conflict_title => 'Categorias existentes encontradas';

  @override
  String get category_conflict_message =>
      'A cópia contém categorias que já existem na biblioteca.';

  @override
  String get source_conflict_title => 'Fontes não encontradas';

  @override
  String get source_conflict_message =>
      'Algumas fontes não correspondem a extensões instaladas.';

  @override
  String get source_conflict_keep => 'Manter nome original';

  @override
  String get import_summary_title => 'Pronto para importar';

  @override
  String import_summary_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return '$newSeries novas séries, $updatedSeries séries atualizadas e $newChapters novos capítulos.';
  }

  @override
  String get import_summary_confirm => 'Importar';

  @override
  String import_result_message(
    Object newSeries,
    Object updatedSeries,
    num newChapters,
  ) {
    return 'Importadas $newSeries novas séries, $updatedSeries atualizadas, $newChapters novos capítulos adicionados.';
  }

  @override
  String get roll_back => 'Reverter';

  @override
  String get roll_back_confirm_message =>
      'Restaura a biblioteca para a cópia de segurança efetuada antes desta alteração.';

  @override
  String get roll_back_done => 'Revertido para o estado anterior.';

  @override
  String get restoring_backup => 'A restaurar a biblioteca…';

  @override
  String get roll_back_last_change => 'Reverter última alteração';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantâneo de $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return '$count alterações recentes disponíveis para reverter';
  }

  @override
  String get delete_source_title => 'Eliminar fonte e os seus mangas';

  @override
  String get delete_source_subtitle =>
      'Remove todos os mangas de uma fonte juntamente com capítulos, transferências e histórico.';

  @override
  String get delete_source_pick_title => 'Escolher fonte para eliminar';

  @override
  String get delete_source_empty => 'Nenhuma fonte encontrada na biblioteca.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Eliminar $sourceName?';
  }

  @override
  String delete_source_confirm_message(
    Object mangaCount,
    num chapterCount,
    num historyCount,
    num updateCount,
  ) {
    return 'Elimina permanentemente $mangaCount mangas, $chapterCount capítulos, $historyCount entradas de histórico.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Remover também a extensão instalada';

  @override
  String get delete_source_keep_history => 'Manter histórico de leitura';

  @override
  String get delete_source_keep_downloads =>
      'Manter registos de transferências';

  @override
  String get delete_source_button => 'Eliminar';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Eliminados $mangaCount mangas de $sourceName.';
  }

  @override
  String get merge_manga_title => 'Fundir mangas duplicados';

  @override
  String get merge_manga_subtitle =>
      'Encontra mangas com títulos idênticos sob a mesma fonte e junta-os.';

  @override
  String get merge_manga_none_found => 'Nenhum manga duplicado encontrado.';

  @override
  String get merge_manga_pick_title => 'Possíveis duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      'Em qual entrada devem os outros fundir-se?';

  @override
  String get merge_manga_choose_primary_message =>
      'Capítulos, histórico e rastreio serão integrados na entrada escolhida.';

  @override
  String merge_manga_chapters_subtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String get merge_manga_button => 'Fundir';

  @override
  String merge_manga_result_message(Object count, Object mangaName) {
    return 'Fundidos $count mangas duplicados em $mangaName.';
  }

  @override
  String get merge_preview_title => 'Confirmar fusão';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters capítulos encontrados. $duplicateChapters duplicados serão ignorados, $keptChapters serão adicionados.';
  }

  @override
  String get memory_overlay => 'Mostrar uso de memória';

  @override
  String get memory_overlay_subtitle =>
      'Leitura em tempo real da memória ocupada pelo aplicativo. Para medir no dispositivo em vez de adivinhar: observe enquanto navega pela biblioteca ou lê um capítulo.';

  @override
  String get error_reports => 'Relatórios de erros';

  @override
  String get error_reports_subtitle =>
      'Erros detetados pela app e forma de os reportar';

  @override
  String get error_reports_empty => 'Nenhum erro registado.';

  @override
  String get error_reports_likely_cause => 'Causa provável';

  @override
  String get error_reports_report => 'Reportar no GitHub';

  @override
  String get error_reports_banner_action => 'Ver';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado para a área de transferência';

  @override
  String get error_reports_clear => 'Limpar';

  @override
  String get error_reports_extension_failure =>
      'Isto veio de uma extensão, não do Mangayomi. As extensões são escritas e mantidas por quem gerencia o repositório de onde você instalou esta fonte, portanto a correção deve ser feita lá. O nome da fonte e o que você estava abrindo são detalhes úteis para enviar a eles.';

  @override
  String get error_reports_already_reported => 'Já reportado';

  @override
  String get error_reports_expected_failure =>
      'Geralmente é causado pela fonte ou rede e não pelo aplicativo: um link expirado, um servidor fora do ar ou uma queda de conexão. Vale a pena reportar apenas se continuar acontecendo em uma fonte que funciona em outros lugares.';

  @override
  String get share_unavailable_copied =>
      'Partilha indisponível, copiado para a área de transferência.';

  @override
  String get onboarding_title => 'Bem-vindo ao Mangayomi';

  @override
  String get onboarding_language_title => 'Escolha seu idioma';

  @override
  String get onboarding_language_body =>
      'O Mangayomi será exibido neste idioma. Você pode alterá-lo depois em Aparência.';

  @override
  String get onboarding_nav_grouped_body =>
      'Mantenha uma aba para cada biblioteca ou agrupe-as em uma única aba Biblioteca, com Atualizações e Histórico em uma aba Atividade.';

  @override
  String get onboarding_nav_grouped => 'Abas agrupadas';

  @override
  String get onboarding_nav_grouped_inside =>
      'Cada aba agrupada alterna pelo topo da sua tela';

  @override
  String get onboarding_libraries_body =>
      'Escolha o que pretende ler e assistir.';

  @override
  String get onboarding_nav_title => 'As suas bibliotecas';

  @override
  String get onboarding_nav_split => 'Separadores individuais';

  @override
  String get onboarding_next => 'Seguinte';

  @override
  String get onboarding_restore => 'Restaurar cópia de segurança';

  @override
  String get onboarding_or_local => 'Ou utilize ficheiros existentes';

  @override
  String get onboarding_local_folder => 'Adicionar pasta';

  @override
  String onboarding_local_existing(num count) {
    return '$count pastas configuradas';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime e novel são suportados.';

  @override
  String get onboarding_local_scanning => 'A analisar pasta';

  @override
  String onboarding_local_found(num count) {
    return '$count títulos encontrados';
  }

  @override
  String get onboarding_local_remove => 'Remover pasta';

  @override
  String get onboarding_local_in_downloads =>
      'Esta é a pasta de transferências da app.';

  @override
  String get onboarding_local_empty =>
      'Nada encontrado. Escolha a pasta principal.';

  @override
  String get onboarding_repo_failed => 'Não foi possível ler o repositório.';

  @override
  String get onboarding_repo_title => 'Adicionar fonte';

  @override
  String get onboarding_body =>
      'Adicione um repositório para disponibilizar extensões.';

  @override
  String get onboarding_add => 'Adicionar repositório';

  @override
  String get onboarding_skip => 'Ignorar por agora';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Pode adicionar mais tarde em Definições > Explorar.';

  @override
  String get onboarding_replay => 'Mostrar ecrã de boas-vindas';

  @override
  String get onboarding_replay_subtitle =>
      'Abre novamente o ecrã inicial de configuração.';

  @override
  String get missing_source_check_title => 'Verificar fontes em falta';

  @override
  String get missing_source_check_subtitle =>
      'Encontra entradas cuja extensão não está instalada.';

  @override
  String get missing_source_check_none_found =>
      'Todas as fontes da biblioteca estão instalada.';

  @override
  String missing_source_check_result_title(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count fontes',
      one: 'Falta 1 fonte',
    );
    return '$_temp0';
  }

  @override
  String global_search_no_sources(String itemType) {
    return 'Nenhuma fonte de $itemType instalada.';
  }

  @override
  String get global_search_no_sources_hint =>
      'Adicione um repositório em Procurar e, em seguida, instale uma extensão correspondente.';

  @override
  String global_search_only_pinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '1 fonte',
    );
    return 'Você tem $_temp0 para isto, mas apenas as fixadas são pesquisadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fixe uma fonte ou desative \"Apenas incluir fontes fixadas\" nas configurações de Procurar.';

  @override
  String get global_search_all_nsfw =>
      'Todas as suas fontes para isto estão marcadas como NSFW e estão ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Ative as fontes NSFW nas configurações de Procurar para pesquisar nelas.';

  @override
  String get missing_source_check_result_message =>
      'Estas entradas apontam para fontes não instaladas. Toque para migrar ou instale a extensão.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'Nenhum título relacionado encontrado para esta obra.';

  @override
  String get relation_adaptation => 'Adaptação';

  @override
  String get relation_sequel => 'Sequência';

  @override
  String get relation_prequel => 'Prequência';

  @override
  String get relation_parent => 'História principal';

  @override
  String get relation_side_story => 'História paralela';

  @override
  String get relation_spin_off => 'Spin-off';

  @override
  String get relation_alternative => 'Versão alternativa';

  @override
  String get auto_library_update => 'Atualizações automáticas da biblioteca';

  @override
  String get auto_library_update_never => 'Nunca';

  @override
  String get auto_library_update_12_hours => 'A cada 12 horas';

  @override
  String get auto_library_update_daily => 'Diariamente';

  @override
  String get auto_library_update_2_days => 'A cada 2 dias';

  @override
  String get auto_library_update_weekly => 'Semanalmente';

  @override
  String get auto_library_update_wifi_only => 'Apenas no Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'Ignorar a atualização agendada quando estiver em dados móveis.';

  @override
  String get library_update_restrictions => 'Pular ao atualizar';

  @override
  String get library_update_skip_completed => 'Séries concluídas';

  @override
  String get library_update_skip_unread => 'Séries com capítulos não lidos';

  @override
  String get library_update_skip_not_started => 'Séries não iniciadas';

  @override
  String get library_update_restrictions_subtitle =>
      'Aplica-se a todas as atualizações da biblioteca. Categorias configuradas para pular atualizações também são deixadas de fora quando toda a biblioteca é atualizada.';

  @override
  String get library_update_restrictions_none => 'Nenhum';

  @override
  String get padding => 'Espaçamento';

  @override
  String get page_mode => 'Modo de página';

  @override
  String get single_page => 'Página única';

  @override
  String get double_page => 'Página dupla';

  @override
  String get speed => 'Velocidade';

  @override
  String get theme_dark => 'Escuro';

  @override
  String get theme_light => 'Claro';

  @override
  String get theme_black => 'Preto';

  @override
  String get theme_sepia => 'Sépia';

  @override
  String get decrease => 'Diminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get chapter_swipe_actions => 'Ações de deslize de capítulo';

  @override
  String get chapter_swipe_start => 'Deslizar para a direita';

  @override
  String get chapter_swipe_end => 'Deslizar para a esquerda';

  @override
  String get chapter_swipe_toggle_bookmark => 'Alternar marcador';

  @override
  String get chapter_swipe_toggle_read => 'Alternar lido';

  @override
  String get chapter_swipe_download => 'Baixar';

  @override
  String get chapter_swipe_disabled => 'Desativado';

  @override
  String get update_errors => 'Erros de atualização';

  @override
  String get no_update_errors => 'Nenhum erro de atualização';

  @override
  String get clear_all => 'Limpar tudo';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get previous_episode => 'Episódio anterior';

  @override
  String get clear_logs => 'Limpar registros';

  @override
  String get bold => 'Negrito';

  @override
  String get italic => 'Itálico';

  @override
  String get color_yellow => 'Amarelo';

  @override
  String get color_cyan => 'Ciano';

  @override
  String get color_green => 'Verde';

  @override
  String get color_orange => 'Laranja';

  @override
  String get continue_watching => 'Continuar assistindo';

  @override
  String get search_your_anime => 'Pesquisar seus animes';

  @override
  String get category => 'Categoria';

  @override
  String get hidden_categories => 'Categorias ocultas';

  @override
  String get new_category => 'Nova categoria';

  @override
  String get local => 'Local';

  @override
  String get tv_home_rows => 'Linhas';

  @override
  String get genre_rows => 'Linhas de gênero';

  @override
  String get share_backup_file => 'Compartilhar arquivo de backup do Mangayomi';

  @override
  String get close => 'Fechar';

  @override
  String get migrate_source => 'Migrar fonte';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para contornar Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Deve ser um endpoint DoH (JSON) em https';

  @override
  String get anime_only_tv_layout => 'Layout de TV somente com animes';

  @override
  String get anime_only_beta => 'Somente animes (beta)';

  @override
  String get tv_home_beta => 'Início para TV (beta)';

  @override
  String get tv_player_beta => 'Player para TV (beta)';

  @override
  String get mark_as_read => 'Marcar como lido';

  @override
  String get mark_as_unread => 'Marcar como não lido';

  @override
  String get mark_as_seen => 'Marcar como visto';

  @override
  String get mark_as_unseen => 'Marcar como não visto';

  @override
  String get bookmark => 'Marcar';

  @override
  String get remove_bookmark => 'Remover marcação';

  @override
  String get previous_chapter => 'Capítulo anterior';

  @override
  String get pin => 'Fixar';

  @override
  String get go_forward => 'Avançar';

  @override
  String get invert_selection => 'Inverter seleção';

  @override
  String get select_between => 'Selecionar entre';

  @override
  String get show_password => 'Mostrar senha';

  @override
  String get hide_password => 'Ocultar senha';

  @override
  String get always_on_top => 'Sempre no topo';

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Ativar som';

  @override
  String get exit_fullscreen => 'Sair da tela cheia';

  @override
  String get play => 'Reproduzir';

  @override
  String get pause => 'Pausar';

  @override
  String get switch_tracker => 'Trocar rastreador';

  @override
  String get rename => 'Renomear';

  @override
  String get show_category => 'Mostrar categoria';

  @override
  String get hide_category => 'Ocultar categoria';

  @override
  String get skip_updates => 'Pular ao atualizar a biblioteca';

  @override
  String get show_repository => 'Mostrar repositório';

  @override
  String get hide_repository => 'Ocultar repositório';

  @override
  String get set_as_default => 'Definir como padrão';

  @override
  String get change_display_mode => 'Alterar modo de exibição';

  @override
  String get back_to_results => 'Voltar aos resultados';

  @override
  String get activity => 'Atividade';

  @override
  String get group_nav_destinations => 'Agrupar a navegação';

  @override
  String get group_nav_destinations_subtitle =>
      'Uma aba Biblioteca com um alternador para mangás, animes e novels, e uma aba Atividade para atualizações e histórico';

  @override
  String get continue_reading => 'Continuar';

  @override
  String get show_continue_shelf => 'Mostrar o que você está lendo';

  @override
  String get show_active_filters => 'Mostrar filtros ativos';

  @override
  String get excluded => 'Excluído';

  @override
  String get remove_filter => 'Remover filtro';

  @override
  String get current_chapter => 'Capítulo atual';

  @override
  String get series => 'Série';

  @override
  String get chapters_read => 'Capítulos lidos';

  @override
  String get search_settings => 'Pesquisar configurações';

  @override
  String get search_settings_hint =>
      'Digite o nome de uma configuração ou uma palavra da descrição';

  @override
  String reading_mode_for(String name) {
    return 'Modo de leitura para $name';
  }

  @override
  String default_is(String name) {
    return 'Padrão: $name';
  }

  @override
  String get use_default => 'Usar o padrão';

  @override
  String get is_the_default => 'Este é o seu modo de leitura padrão';

  @override
  String get page_layout => 'Layout de página e zoom';

  @override
  String get reader_section_mode_summary =>
      'Modo padrão, escala, fundo, pré-carregamento, tela cheia';

  @override
  String get reader_section_layout_summary =>
      'Páginas largas, páginas duplas, zoom em paisagem';

  @override
  String get reader_section_navigation_summary =>
      'Zonas de toque, layout, ocultar menu, flash de página';

  @override
  String get reader_section_swipe_summary =>
      'O que deslizar um capítulo faz em uma lista';

  @override
  String get all_reader_settings => 'Todas as configurações do leitor';

  @override
  String get undo => 'Desfazer';

  @override
  String get removed_from_history => 'Removido do histórico';

  @override
  String n_new_chapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos capítulos',
      one: '1 novo capítulo',
    );
    return '$_temp0';
  }

  @override
  String get page_color_white => 'Branco';

  @override
  String get page_color_black => 'Preto';

  @override
  String get page_color_night => 'Noite';

  @override
  String get page_color_sepia => 'Sépia';

  @override
  String get page_color_coffee => 'Café';

  @override
  String get page_color_silver => 'Prata';

  @override
  String get page_color_graphite => 'Grafite';

  @override
  String get page_color_mist => 'Névoa';

  @override
  String get page_color_paper => 'Papel';

  @override
  String get page_color_sky => 'Céu';

  @override
  String get page_color_mint => 'Menta';

  @override
  String get page_color_honey => 'Mel';

  @override
  String next_episode_in(int seconds) {
    return 'Próximo episódio em $seconds s';
  }

  @override
  String get stay_on_this_episode => 'Continuar neste episódio';

  @override
  String get got_it => 'Entendi';

  @override
  String get gesture_brightness =>
      'Deslize para cima ou para baixo à esquerda para ajustar o brilho';

  @override
  String get gesture_volume =>
      'Deslize para cima ou para baixo à direita para ajustar o volume';

  @override
  String get gesture_double_tap_skip =>
      'Toque duas vezes em um lado para voltar ou avançar';

  @override
  String get gesture_drag_seek =>
      'Arraste para os lados para navegar pelo vídeo';

  @override
  String get gesture_long_press_speed => 'Pressione e segure para acelerar';

  @override
  String get tap_to_continue => 'Toque em qualquer lugar para continuar';

  @override
  String get empty_library_hint =>
      'Encontre uma série em Procurar e adicione-a à sua biblioteca.';

  @override
  String get more_filters => 'Mais filtros';

  @override
  String get resume_all_downloads => 'Retomar todos os downloads';

  @override
  String get download_failed => 'Falhou';

  @override
  String get download_all => 'Baixar tudo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila',
      one: '1 capítulo na fila',
    );
    return '$_temp0';
  }

  @override
  String n_selected(int count) {
    return '$count selecionado(s)';
  }

  @override
  String get settings_general_summary =>
      'Idioma, atualizações da biblioteca, rede';

  @override
  String get settings_appearance_summary =>
      'Tema, paleta, navegação, tipografia';

  @override
  String get settings_novel_reader_summary =>
      'Fonte, cor da página, conversão de texto em fala';

  @override
  String get settings_player_summary =>
      'Reprodução, legendas, áudio, decodificador';

  @override
  String get settings_downloads_summary =>
      'Local, somente Wi-Fi, downloads simultâneos';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu e mais';

  @override
  String get settings_syncing_summary =>
      'Mantenha seu progresso sincronizado no seu próprio servidor';

  @override
  String get settings_browse_summary => 'Extensões, repositórios, fontes';

  @override
  String get settings_security_summary => 'Bloqueio do app';

  @override
  String get settings_about_summary =>
      'Versão, atualizações, relatórios de erro';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min restantes';
  }

  @override
  String get group_playback => 'Reprodução';

  @override
  String get group_subtitles => 'Legendas';

  @override
  String get group_screen => 'Tela';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(int n) {
    return '$n s';
  }

  @override
  String unknown_language_codes(String codes) {
    return 'Código de idioma desconhecido: $codes';
  }

  @override
  String get group_network => 'Rede';

  @override
  String get group_discord => 'Discord';

  @override
  String invalid_url(String scheme) {
    return 'Digite uma URL começando com $scheme';
  }

  @override
  String get group_cleanup => 'Limpeza';

  @override
  String remove_entries_confirm(int n) {
    return 'Remover $n entradas e o histórico delas? Isso não pode ser desfeito.';
  }

  @override
  String get group_library_maintenance => 'Manutenção da biblioteca';

  @override
  String get group_diagnostics => 'Diagnóstico';

  @override
  String get update_no_notes => 'Sem notas de versão.';

  @override
  String update_download_failed(String error) {
    return 'Falha no download: $error';
  }

  @override
  String get update_network_error => 'Erro de rede durante o download.';

  @override
  String get update_write_failed => 'Não foi possível gravar o arquivo APK.';

  @override
  String get update_later => 'Mais tarde';

  @override
  String get update_installed_version => 'Instalada';

  @override
  String get update_new_version => 'Nova versão';

  @override
  String update_published(String date) {
    return 'Publicada em $date';
  }

  @override
  String get update_pre_release => 'Pré-lançamento';

  @override
  String get update_notes_features => 'Novidades';

  @override
  String get update_notes_fixes => 'Correções';

  @override
  String get update_notes_other => 'Melhorias';

  @override
  String get update_hint_install =>
      'O app baixa a atualização e depois o Android pede para você confirmar a instalação. Sua biblioteca continua como está.';

  @override
  String get update_hint_browser =>
      'A página da versão abre no navegador: baixe lá o arquivo para o seu sistema e depois instale-o.';

  @override
  String get update_downloading => 'Baixando…';

  @override
  String get update_installing => 'Abrindo o instalador…';

  @override
  String get update_install_failed => 'Não foi possível abrir o instalador.';

  @override
  String get update_browser_failed => 'Não foi possível abrir o navegador.';

  @override
  String get deselect_all => 'Desmarcar tudo';

  @override
  String update_failed_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas não puderam ser atualizadas',
      one: '1 entrada não pôde ser atualizada',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Crescente';

  @override
  String get sort_descending => 'Decrescente';

  @override
  String get not_downloaded => 'Não baixado';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas rastreadas',
      one: '1 entrada rastreada',
      zero: 'Nada rastreado ainda',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Nenhum rastreador conectado';

  @override
  String get no_tracker_connected_message =>
      'Faça login em um serviço em Configurações › Rastreamento para ver suas listas aqui.';

  @override
  String get edit_metadata => 'Editar metadados';

  @override
  String get group_modes => 'Modos';

  @override
  String get group_app => 'App';

  @override
  String get group_sources_services => 'Fontes e serviços';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '1 fonte',
      zero: 'Nenhuma fonte',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Ativado: o player feito para o controle remoto da TV. Desativado: o player original.';

  @override
  String get anime_only_beta_subtitle =>
      'Oculta mangás e novels em todo o app. Desative para mostrar tudo.';

  @override
  String download_queue_start_failed(String error) {
    return 'Não foi possível iniciar a fila de downloads: $error';
  }

  @override
  String get group_interface => 'Interface';

  @override
  String get group_navigation => 'Navegação';

  @override
  String get tv_home_beta_subtitle =>
      'Um início de animes em linhas (continuar, novos episódios, categorias) em vez da grade simples';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Endereço opcional do FlareSolverr ou Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Um endpoint do FlareSolverr ou Byparr. Deixe vazio para desativar.';

  @override
  String get group_explore => 'Explorar';

  @override
  String get explore_recommendations_subtitle => 'Títulos parecidos com este';

  @override
  String get explore_related_subtitle =>
      'Adaptações, spin-offs e outras versões';

  @override
  String get explore_watch_order_subtitle =>
      'A ordem para assistir a história inteira';

  @override
  String get explore_sequels_subtitle =>
      'O que vem depois, segundo seu rastreador';

  @override
  String get tap_zone_menu => 'Menu';

  @override
  String get tap_zone_previous => 'Anterior';

  @override
  String get tap_zone_next => 'Próximo';

  @override
  String get back_to_series => 'Voltar para a série';

  @override
  String get keyboard_shortcuts => 'Atalhos de teclado';

  @override
  String get shortcut_previous_page => 'Página anterior';

  @override
  String get shortcut_next_page => 'Próxima página';

  @override
  String get shortcut_toggle_bars => 'Mostrar ou ocultar as barras';

  @override
  String get shortcut_zoom_in => 'Aumentar zoom';

  @override
  String get shortcut_zoom_out => 'Diminuir zoom';

  @override
  String get shortcut_zoom_reset => 'Ajustar à página';

  @override
  String get shortcut_wheel_zoom => 'Zoom com o mouse';

  @override
  String get mouse_wheel => 'Roda';

  @override
  String get shortcut_leave => 'Sair do leitor';

  @override
  String get shortcut_show => 'Mostrar estes atalhos';

  @override
  String get color_red => 'Vermelho';

  @override
  String get color_blue => 'Azul';

  @override
  String get color_opacity => 'Opacidade';

  @override
  String get volume_keys_paging => 'Virar páginas com os botões de volume';

  @override
  String get volume_keys_paging_ios =>
      'O volume fica em metade durante a leitura, para que os dois botões funcionem, e volta ao que era ao sair.';

  @override
  String get volume_keys_inverted => 'Inverter os botões de volume';

  @override
  String get reader_orientation => 'Orientação da tela';

  @override
  String get orientation_free => 'Seguir o dispositivo';

  @override
  String get orientation_portrait => 'Retrato';

  @override
  String get orientation_landscape => 'Paisagem';

  @override
  String get screen_brightness => 'Brilho da tela';

  @override
  String get screen_brightness_system => 'Segue o sistema';

  @override
  String get shortcut_play_pause => 'Reproduzir ou pausar';

  @override
  String shortcut_seek_back(int n) {
    return 'Voltar $n s';
  }

  @override
  String shortcut_seek_forward(int n) {
    return 'Avançar $n s';
  }

  @override
  String get shortcut_volume_up => 'Aumentar volume';

  @override
  String get shortcut_volume_down => 'Diminuir volume';

  @override
  String get shortcut_mute => 'Silenciar ou ativar som';

  @override
  String shortcut_skip_intro(int n) {
    return 'Pular a abertura ($n s)';
  }

  @override
  String get shortcut_previous_frame => 'Quadro anterior';

  @override
  String get shortcut_next_frame => 'Próximo quadro';

  @override
  String get shortcut_shaders => 'Shaders Anime4K';

  @override
  String get shortcut_shaders_off => 'Shaders desativados';

  @override
  String get autoplay_next => 'Reproduzir próximo episódio automaticamente';

  @override
  String get subtitle_preview_sample => 'A jornada continua.';

  @override
  String get text_style => 'Estilo';

  @override
  String get code_editor => 'Editor de código';

  @override
  String get code_view_code => 'Código';

  @override
  String get code_view_test => 'Teste';

  @override
  String get code_view_console => 'Console';

  @override
  String get code_function => 'Função';

  @override
  String get code_page => 'Página';

  @override
  String get code_query => 'Consulta';

  @override
  String get code_url => 'URL';

  @override
  String get code_html => 'HTML';

  @override
  String get code_execute => 'Executar';

  @override
  String get code_executing => 'Executando…';

  @override
  String get code_no_result => 'Nenhum resultado ainda';

  @override
  String get code_no_result_message =>
      'Execute uma função para ver o que ela retorna.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'Nenhum registro ainda';

  @override
  String get tv_empty_anime_library => 'Sua biblioteca de animes está vazia';

  @override
  String get tv_empty_anime_library_hint =>
      'Adicione animes em Procurar para preencher o início';

  @override
  String get browse_anime => 'Procurar animes';

  @override
  String get no_episodes_yet => 'Nenhum episódio ainda';

  @override
  String get filler => 'Filler';

  @override
  String get obsolete => 'Obsoleto';

  @override
  String every_n_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n dias',
      one: 'Todo dia',
    );
    return '$_temp0';
  }

  @override
  String get update_interval_unknown => 'Sem estimativa';

  @override
  String get group_reading => 'Leitura';

  @override
  String get group_reading_watching => 'Leitura e exibição';

  @override
  String get novel_reader => 'Leitor de novels';

  @override
  String get all_languages => 'Todos os idiomas';

  @override
  String get calendar_format_month => 'Mês';

  @override
  String get calendar_format_two_weeks => '2 semanas';

  @override
  String get calendar_format_week => 'Semana';

  @override
  String get read_count => 'Lidos';

  @override
  String get watched_count => 'Assistidos';

  @override
  String get source_code_error_title =>
      'O código desta fonte não foi executado';

  @override
  String source_code_error_failed(String what) {
    return '$what falhou: a tela voltou ao padrão para que os leitores possam continuar';
  }

  @override
  String get copy_error => 'Copiar';

  @override
  String get error_copied => 'Erro copiado';

  @override
  String get no_categories_yet => 'Nenhuma categoria ainda';

  @override
  String get no_categories_yet_message =>
      'Agrupe sua biblioteca em categorias que você nomeia e ordena.';

  @override
  String get settings_keyboard_shortcuts_summary =>
      'Reatribuir as teclas do leitor e do player';

  @override
  String get shortcut_reset_all => 'Redefinir todos os atalhos';

  @override
  String get shortcut_press_key => 'Pressione uma tecla…';

  @override
  String shortcut_key_in_use(String action) {
    return 'Já usada por: $action';
  }

  @override
  String get external_browser => 'Abrir links externos com';

  @override
  String get system_default => 'Padrão do sistema';

  @override
  String get no_browsers_detected => 'Nenhum navegador detectado';

  @override
  String get on_this_device => 'Neste dispositivo';

  @override
  String get local_tracking => 'Acompanhar neste dispositivo';

  @override
  String get local_tracking_desc =>
      'Guarda aqui o status, o progresso, a nota e as datas de cada série, sem conta. Nada é enviado. Ao desativar, o que está guardado é mantido.';

  @override
  String get track_add_one => 'Mais um';

  @override
  String get track_change_match => 'Alterar correspondência';

  @override
  String get track_remove => 'Parar de acompanhar';

  @override
  String get track_remove_local_msg =>
      'O status, o progresso, a nota e as datas serão excluídos deste dispositivo.';

  @override
  String track_remove_online_msg(String tracker) {
    return 'A entrada continua em $tracker: aqui só é removido o vínculo com esta série.';
  }

  @override
  String update_from_repo(String repo) {
    return 'De $repo';
  }

  @override
  String get update_from_other_repo => 'Atualizar de outro repositório?';

  @override
  String update_from_other_repo_msg(
    String name,
    String origin,
    String version,
    String other,
  ) {
    return '$name foi instalada de $origin. A versão $version vem de $other: depois de instalada, $name recebe as atualizações de $other. Continue só se você confia nesse repositório.';
  }

  @override
  String get update_all_foreign =>
      'Algumas atualizações vêm de outro repositório';

  @override
  String get update_all_foreign_msg =>
      'Depois de atualizadas, essas extensões recebem as atualizações do novo repositório. Inclua-as só se você confia nele.';

  @override
  String get update_all_skip_foreign => 'Só do próprio repositório';

  @override
  String get device_sync => 'Sincronizar entre seus dispositivos';

  @override
  String get device_sync_summary =>
      'Sem servidor: um dos seus dispositivos é o host, os outros se pareiam com ele';

  @override
  String get device_sync_host_section => 'Este dispositivo como host';

  @override
  String get device_sync_host => 'Hospedar a sincronização neste dispositivo';

  @override
  String get device_sync_host_info =>
      'Seus outros dispositivos sincronizam com este pela sua rede local ou Tailscale, com criptografia e só depois de pareados. Mantenha o app aberto neste dispositivo para que eles possam sincronizar.';

  @override
  String device_sync_host_running(String port) {
    return 'Escutando na porta $port';
  }

  @override
  String device_sync_host_failed(String error) {
    return 'Não foi possível iniciar o host: $error';
  }

  @override
  String get device_sync_add_device => 'Adicionar um dispositivo';

  @override
  String get device_sync_paired_devices => 'Dispositivos pareados';

  @override
  String get device_sync_no_paired => 'Nenhum dispositivo pareado ainda';

  @override
  String device_sync_paired_on(String date) {
    return 'Pareado em $date';
  }

  @override
  String device_sync_forget_title(String name) {
    return 'Remover $name?';
  }

  @override
  String get device_sync_forget_message =>
      'Este dispositivo deixa de aceitá-lo imediatamente. Ele pode parear de novo depois com um novo QR code.';

  @override
  String get device_sync_join_section => 'Entrar em um host';

  @override
  String get device_sync_join_info =>
      'Pareie com o dispositivo que hospeda a sincronização. O QR code dele fica em Adicionar um dispositivo, naquele dispositivo.';

  @override
  String get device_sync_scan => 'Escanear o QR code do host';

  @override
  String get device_sync_paste => 'Colar um link de pareamento';

  @override
  String get device_sync_link => 'Link de pareamento';

  @override
  String get device_sync_link_invalid => 'Isto não é um link de pareamento';

  @override
  String get device_sync_pair => 'Parear';

  @override
  String get device_sync_pairing => 'Pareando… aceite este dispositivo no host';

  @override
  String get device_sync_paired => 'Pareado com o host';

  @override
  String get device_sync_wrong_code =>
      'Código errado. Mostre um novo QR code no host e tente novamente.';

  @override
  String get device_sync_refused =>
      'O host recusou este dispositivo, ou o código expirou.';

  @override
  String get device_sync_unreachable =>
      'Não foi possível alcançar o host. Os dois dispositivos precisam estar na mesma rede.';

  @override
  String get device_sync_invite_info =>
      'No outro dispositivo, abra Configurações → Sincronização → Sincronizar entre seus dispositivos e escaneie este código, ou cole o link. Ele funciona uma vez, por 5 minutos.';

  @override
  String get device_sync_copy_link => 'Copiar link';

  @override
  String get device_sync_link_copied => 'Link copiado';

  @override
  String get device_sync_no_network =>
      'Este dispositivo não está em uma rede local, então nenhum outro dispositivo consegue alcançá-lo.';

  @override
  String get device_sync_allow_title => 'Permitir este dispositivo?';

  @override
  String device_sync_allow_message(String name) {
    return '“$name” quer sincronizar com este dispositivo. Permita só se ele for seu.';
  }

  @override
  String get device_sync_allow => 'Permitir';

  @override
  String get device_sync_deny => 'Negar';

  @override
  String get device_sync_switch_title =>
      'Mudar com o que este dispositivo sincroniza?';

  @override
  String device_sync_switch_message(String server) {
    return 'Este dispositivo deixa de sincronizar com $server. Nada é apagado, nem aqui nem lá.';
  }

  @override
  String device_sync_with_host(String server) {
    return 'Sincronizado com o host em $server';
  }

  @override
  String get device_sync_with_this_device =>
      'Sincronizado com o host deste dispositivo';

  @override
  String get device_sync_leave => 'Parar de sincronizar com o host';

  @override
  String get device_sync_stop_host_title => 'Parar de hospedar?';

  @override
  String get device_sync_stop_host_message =>
      'Seus outros dispositivos não conseguem sincronizar até ele voltar. O que o host guardou continua neste dispositivo.';

  @override
  String get device_sync_scan_hint => 'Aponte a câmera para o QR code do host';

  @override
  String sync_refused(String what) {
    return 'A sincronização foi recusada por causa de $what. Atualize o Mangayomi e o servidor de sincronização e tente novamente.';
  }

  @override
  String sync_rows_not_sent(String items) {
    return 'Estes itens são longos demais para sincronizar e ficaram de fora: $items';
  }

  @override
  String get missing_chapters_title => 'Capítulos faltando';

  @override
  String get missing_episodes_title => 'Episódios faltando';

  @override
  String get missing_chapters_info =>
      'Nenhum capítulo desta série tem estes números. A fonte pode não tê-los, ou pode tê-los numerado de outra forma.';

  @override
  String missing_chapters_skipped(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam os capítulos $numbers',
      one: 'Falta o capítulo $numbers',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters_skipped_message(String chapter) {
    return 'O próximo capítulo é $chapter.';
  }

  @override
  String get warn_missing_chapters => 'Avisar sobre capítulos faltando';

  @override
  String get warn_missing_chapters_subtitle =>
      'Antes de ir para o próximo capítulo, dizer quais números de capítulo ele pula.';
}
