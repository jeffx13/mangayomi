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
  String get show_more => 'Mostrar mais';

  @override
  String get show_less => 'Mostrar menos';

  @override
  String get open_random_entry => 'Abrir um título aleatório';

  @override
  String get import => 'Importar';

  @override
  String get open_video_files => 'Abrir ficheiros de vídeo';

  @override
  String get filter => 'Filtro';

  @override
  String get ignore_filters => 'Ignorar filtros';

  @override
  String get downloaded => 'Transferidos';

  @override
  String get unread => 'Não lidos';

  @override
  String get unwatched => 'Não visto';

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
  String get last_watched => 'Último visto';

  @override
  String get last_update_check => 'Última verificação de atualização';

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
          'Vai eliminar todos os $count $entryTypePlural deste título na biblioteca.',
      one: 'Vai eliminar o único $entryType deste título na biblioteca.',
    );
    return '$_temp0\nO título também será removido da sua biblioteca.\n\nNota: os ficheiros não serão eliminados.';
  }

  @override
  String get chapter => 'capítulo';

  @override
  String get episode => 'episódio';

  @override
  String get unread_count => 'Contagem de não lidos';

  @override
  String get unwatched_count => 'Contagem de não vistos';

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
  String get compact_grid => 'Grelha compacta';

  @override
  String get compression_level => 'Nível de compressão';

  @override
  String compression_info(Object level) {
    return 'Quanto maior a compressão, menos espaço o ficheiro de backup ocupa, mas utiliza mais CPU. Padrão: $level';
  }

  @override
  String get comfortable_grid => 'Grelha confortável';

  @override
  String get cover_only_grid => 'Grelha apenas de capas';

  @override
  String get list => 'Lista';

  @override
  String get badges => 'Distintivos';

  @override
  String get downloaded_chapters => 'Capítulos transferidos';

  @override
  String get downloaded_episodes => 'Episódios transferidos';

  @override
  String get language => 'Idioma';

  @override
  String get tabs => 'Separadores';

  @override
  String get show_category_tabs => 'Mostrar separadores de categorias';

  @override
  String get show_numbers_of_items => 'Mostrar números de itens';

  @override
  String get other => 'Outro';

  @override
  String get show_continue_reading_buttons =>
      'Mostrar botões de continuar a ler';

  @override
  String get show_continue_watching_buttons =>
      'Mostrar botões de continuar a ver';

  @override
  String get empty_library => 'Biblioteca vazia';

  @override
  String get search => 'Pesquisar';

  @override
  String get no_recent_updates => 'Sem atualizações recentes';

  @override
  String get remove_everything => 'Remover tudo';

  @override
  String get read_again => 'Ler de novo';

  @override
  String get watch_again => 'Ver de novo';

  @override
  String remove_history_msg(String tab) {
    return 'Remover o histórico do separador $tab? Os outros separadores mantêm o seu.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remover as atualizações do separador $tab? Os outros separadores mantêm as suas.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Concluído';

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
  String update_named(String name) {
    return 'Atualizar $name';
  }

  @override
  String get latest => 'Mais recente';

  @override
  String get extensions => 'Extensões';

  @override
  String get no_extension_repositories =>
      'Ainda não há repositórios de extensões';

  @override
  String get add_repository => 'Adicionar repositório';

  @override
  String get no_extensions_listed => 'Não há extensões para mostrar';

  @override
  String get manage_repositories => 'Repositórios';

  @override
  String get migrate => 'Mudar de fonte';

  @override
  String get mass_migration_title => 'Mudar a fonte de todos';

  @override
  String get mass_migration_leave_title => 'Parar de mudar fontes?';

  @override
  String get mass_migration_leave_msg =>
      'Os títulos já mudados ficam assim; os restantes ficam como estão.';

  @override
  String get mass_migration_preview_items => 'Escolher títulos';

  @override
  String get mass_migration_destination_source => 'Nova fonte';

  @override
  String get mass_migration_no_library_items => 'Sem títulos na biblioteca';

  @override
  String get mass_migration_no_destination_sources =>
      'Não há outras fontes instaladas.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Escolha a nova fonte';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'A procurar correspondências em $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Título $current de $total';
  }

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
    return 'Rever correspondências de $source';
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
    return 'Selecionados para mudar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisão';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Mudar a fonte de $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'A mudar para $source';
  }

  @override
  String get mass_migration_no_items_selected => 'Nenhum título selecionado.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'A mudar o título $current de $total';
  }

  @override
  String get mass_migration_complete => 'Fontes mudadas';

  @override
  String get mass_migration_complete_success_message =>
      'Todos os títulos selecionados têm a nova fonte.';

  @override
  String get mass_migration_complete_partial_message =>
      'Concluído, mas alguns títulos ainda precisam de atenção.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processado';

  @override
  String get mass_migration_matched => 'Correspondido';

  @override
  String get mass_migration_migrated => 'Mudados';

  @override
  String get mass_migration_skipped => 'Saltado';

  @override
  String get mass_migration_failed => 'Falhou';

  @override
  String get mass_migration_failed_items => 'Títulos que falharam';

  @override
  String get mass_migration_exit => 'Concluído';

  @override
  String get mass_migration_no_destination_match =>
      'Nenhuma correspondência de destino encontrada';

  @override
  String get mass_migration_no_destination_chapters =>
      'A nova fonte não tem capítulos, por isso não se pode mudar a fonte deste título.';

  @override
  String get mass_migration_no_destination_episodes =>
      'A nova fonte não tem episódios, por isso não se pode mudar a fonte deste título.';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Saltar';

  @override
  String get mass_migration_loading => 'A carregar...';

  @override
  String get loading => 'A carregar';

  @override
  String get mass_migration_choose_another_result => 'Escolher outro resultado';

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
  String get migrate_confirm => 'Mudar de fonte?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, o mais recente: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Tem $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Tem $count; último lido: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mudar de fonte apaga as transferências dos títulos antigos.',
      one: 'Mudar de fonte apaga as transferências do título antigo.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Os marcadores, destaques e notas de $chapters que não constam lá serão perdidos.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episódios $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Capítulos $first–$last';
  }

  @override
  String get clean_database => 'Limpar banco de dados';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entradas removidas',
      one: '$x entrada removida',
    );
    return 'Base de dados limpa! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Remove os títulos que não estão na biblioteca, com o respetivo histórico. Os ficheiros locais mantêm-se.';

  @override
  String get incognito_mode => 'Modo Incógnito';

  @override
  String get incognito_mode_description => 'Pausa o histórico de leitura';

  @override
  String mode_turned_off(String mode) {
    return 'Desativado: $mode';
  }

  @override
  String get downloaded_only => 'Apenas transferidos';

  @override
  String get downloaded_only_description =>
      'Mostrar somente os títulos baixados na biblioteca';

  @override
  String get download_queue => 'Fila de download';

  @override
  String get categories => 'Categorias';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get stats_days => 'Dias';

  @override
  String get stats_week => 'Semana';

  @override
  String get stats_month => 'Mês';

  @override
  String get stats_year => 'Ano';

  @override
  String get stats_this_week => 'Esta semana';

  @override
  String get stats_week_figure => 'esta semana';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Este mês';

  @override
  String get stats_this_year => 'Este ano';

  @override
  String get stats_in_a_row => 'seguidos';

  @override
  String get stats_words_saved => 'palavras guardadas';

  @override
  String get stats_minutes_a_day => 'Minutos por dia';

  @override
  String get stats_hours_a_month => 'Horas por mês';

  @override
  String stats_counted_since(String date) {
    return 'Contado desde $date. Nada anterior é conhecido.';
  }

  @override
  String get stats_nothing => 'Nada lido nem visto';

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
      other: '$countString palavras',
      one: '$countString palavra',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiolivro';

  @override
  String get settings => 'Definições';

  @override
  String get about => 'Sobre';

  @override
  String get open_source_licenses => 'Licenças de código aberto';

  @override
  String get open_source_licenses_subtitle =>
      'Os pacotes com que o Tabiyomi é construído e as respetivas licenças';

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
  String get update_these_titles => 'Atualizar estes títulos';

  @override
  String get show_in_the_library => 'Mostrar na biblioteca';

  @override
  String get all_categories => 'Todas as categorias';

  @override
  String get all_categories_hint => 'Ordenar, adicionar, eliminar';

  @override
  String category_hidden(String name) {
    return '“$name” ocultada';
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
      'Uma categoria com este nome já existe!';

  @override
  String get delete_category => 'Eliminar Categoria';

  @override
  String delete_category_msg(Object name) {
    return 'Deseja eliminar a categoria $name?';
  }

  @override
  String get rename_category => 'Renomear Categoria';

  @override
  String get general => 'Geral';

  @override
  String get app_language => 'Idioma da aplicação';

  @override
  String get default_subtitle_language => 'Idioma padrão das legendas';

  @override
  String get appearance => 'Aparência';

  @override
  String get theme => 'Tema';

  @override
  String get dark_mode => 'Modo escuro';

  @override
  String get follow_system_theme => 'Seguir o dispositivo';

  @override
  String get on => 'Ligado';

  @override
  String get off => 'Desligado';

  @override
  String get pure_black_dark_mode => 'Preto puro';

  @override
  String get tint_surfaces_with_palette => 'Colorir fundos';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Também colore fundos, cartões e barras, não só os botões';

  @override
  String get timestamp => 'Datas';

  @override
  String get relative_timestamp => 'Datas relativas';

  @override
  String get relative_timestamp_short => 'Curto (Hoje, Ontem)';

  @override
  String get relative_timestamp_long => 'Longo (há 3 dias)';

  @override
  String get date_format => 'Formato de data';

  @override
  String get reader => 'Leitor';

  @override
  String get refresh => 'Atualizar';

  @override
  String get reader_subtitle => 'Apresentação, páginas, controlos, capítulos';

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
  String get double_tap => 'Toque duplo';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Vinheta a vinheta';

  @override
  String get sharpen_pages => 'Melhorar a nitidez de páginas desfocadas';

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
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'No meu iPad',
      'other': 'No meu iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Apenas com Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Guardar como ficheiro CBZ';

  @override
  String get delete_download_after_reading =>
      'Eliminar download após ler ou ver';

  @override
  String get delete_after_reading_slot => 'Que capítulo ou episódio eliminar';

  @override
  String get delete_after_reading_last => 'O que acabou de ler ou ver';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos ou episódios atrás',
      one: '$n capítulo ou episódio atrás',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Manter alguns capítulos ou episódios terminados permite voltar a eles offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Eliminar também capítulos e episódios marcados';

  @override
  String get auto_download => 'Download automático';

  @override
  String get download_new_chapters => 'Transferir novos capítulos';

  @override
  String get download_new_chapters_subtitle =>
      'Após uma atualização da biblioteca, colocar na fila os novos capítulos não lidos das séries já na biblioteca';

  @override
  String get download_new_chapters_included => 'Apenas estas categorias';

  @override
  String get download_new_chapters_excluded => 'Exceto estas categorias';

  @override
  String get download_new_chapters_all_categories => 'Todas as categorias';

  @override
  String get download_ahead => 'Transferir antecipadamente ao ler';

  @override
  String get download_ahead_subtitle =>
      'Ao ler um capítulo transferido de uma série da biblioteca, transferir os próximos não lidos.';

  @override
  String download_ahead_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Próximos $n capítulos',
      one: 'Capítulo seguinte',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Transferir antecipadamente ao ver';

  @override
  String get download_ahead_watching_subtitle =>
      'Ao ver um episódio transferido de uma série da biblioteca, transferir os próximos não vistos.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Próximos $n episódios',
      one: 'Episódio seguinte',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Downloads simultâneos';

  @override
  String get only_include_pinned_sources => 'Incluir apenas fontes fixadas';

  @override
  String get nsfw_sources => 'Fontes NSFW (18+)';

  @override
  String get nsfw_sources_show => 'Mostrar em listas de fontes e extensões';

  @override
  String get nsfw_sources_info =>
      'Isso não impede que extensões não oficiais ou potencialmente marcadas incorretamente mostrem conteúdo NSFW (18+) dentro da aplicação';

  @override
  String get version => 'Versão';

  @override
  String get check_for_update => 'Verificar atualização';

  @override
  String get release_notes => 'Notas de versão';

  @override
  String get logs_on => 'Ativar registo';

  @override
  String get share_app_logs => 'Partilhar logs da aplicação';

  @override
  String get no_app_logs => 'Não há nenhum logs.txt disponível!';

  @override
  String get failed => 'Falhou!';

  @override
  String n_days_ago(Object days) {
    return 'há $days dias';
  }

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get a_week_ago => 'Há uma semana';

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
  String get filter_scanlator_groups => 'Filtrar grupos de scanlators';

  @override
  String get reset => 'Redefinir';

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
  String get source_type_single => 'Única';

  @override
  String get source_type_multi => 'Múltipla';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado do LNReader';

  @override
  String get source_created_successfully => 'Fonte criada com sucesso';

  @override
  String get source_updated_successfully => 'Fonte atualizada com êxito';

  @override
  String get source_already_exists => 'A fonte já existe';

  @override
  String get error_when_creating_source => 'Erro ao criar fonte';

  @override
  String get error_when_updating_source => 'Erro ao atualizar a fonte';

  @override
  String get cookies_deleted => 'Cookies eliminados!';

  @override
  String get delete_all_cookies => 'Eliminar todos os cookies';

  @override
  String get chapter_number => 'Número do capítulo';

  @override
  String get episode_number => 'Número do episódio';

  @override
  String get share => 'Partilhar';

  @override
  String n_chapters(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos',
      one: '$n capítulo',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count capítulos',
      one: 'Falta $count capítulo',
    );
    return '$_temp0';
  }

  @override
  String get no_description => 'Sem descrição';

  @override
  String get resume => 'Continuar';

  @override
  String get read => 'Ler';

  @override
  String get watch => 'Ver';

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
  String get downloaded_chapter => 'Capítulo transferido';

  @override
  String get all_pages => 'Todas as páginas';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Pesquisar em todas as fontes';

  @override
  String get color_blend_level => 'Intensidade da cor';

  @override
  String get accent_from_covers => 'Cores das capas';

  @override
  String get accent_from_covers_subtitle =>
      'Os botões e ligações de um título assumem a cor da capa';

  @override
  String get own_color => 'Cor própria';

  @override
  String get own_color_hue => 'Matiz';

  @override
  String get own_color_lightness => 'Luminosidade';

  @override
  String get own_color_hex => 'Código hex';

  @override
  String get own_color_hex_help => 'Seis caracteres, 0-9 e A-F.';

  @override
  String get own_color_use => 'Usar cor';

  @override
  String get app_icon => 'Ícone';

  @override
  String get app_icon_failed => 'Não foi possível mudar o ícone';

  @override
  String get color_persimmon => 'Dióspiro';

  @override
  String get color_pine => 'Pinho';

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
  String settings_search_none(String query) {
    return 'Nenhuma definição encontrada para “$query”';
  }

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Eliminar';

  @override
  String get start_downloading => 'Iniciar download agora';

  @override
  String get retry => 'Tentar novamente';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'Não foi possível transferir $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Transferidos: $done; com falha: $failed';
  }

  @override
  String get waiting_for_wifi => 'A aguardar Wi-Fi';

  @override
  String get waiting_for_network => 'A aguardar rede';

  @override
  String get downloads_wait_for_network =>
      'Sem ligação. Os downloads continuam quando voltar.';

  @override
  String get download_no_video =>
      'A fonte não devolveu nenhum vídeo que se possa transferir';

  @override
  String get download_source_timeout => 'A fonte não respondeu a tempo';

  @override
  String get cancel_all_downloads => 'Cancelar todos os downloads';

  @override
  String get cancel_all_downloads_msg =>
      'Cancelar todos os downloads na fila? O que já guardaram é eliminado.';

  @override
  String get clear_failed_downloads => 'Limpar falhados';

  @override
  String get clear_failed_downloads_msg =>
      'Remover da fila os downloads falhados?';

  @override
  String update_check_failed(String reason) {
    return 'Não foi possível procurar atualizações: $reason';
  }

  @override
  String get retry_failed => 'Repetir falhados';

  @override
  String get backup_created => 'Backup criado';

  @override
  String backup_failed(String reason) {
    return 'O backup falhou: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Este ficheiro não é um backup que a aplicação consiga restaurar.';

  @override
  String restore_failed(String reason) {
    return 'Não foi possível restaurar: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Backup restaurado, mas ainda não sincronizado: $reason\nA próxima sincronização envia-o.';
  }

  @override
  String get add_chapters => 'Adicionar Capítulos';

  @override
  String get delete_chapters => 'Eliminar da biblioteca?';

  @override
  String get local_chapters_files_stay =>
      'Os ficheiros em si não são eliminados, por isso uma nova análise pode recuperá-los.';

  @override
  String get default0 => 'Padrão';

  @override
  String get total_chapters => 'Total de Capítulos';

  @override
  String get total_episodes => 'Total de episódios';

  @override
  String get import_files => 'Ficheiros';

  @override
  String get split_epub_chapters => 'Dividir em capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como uma entrada separada';

  @override
  String get dont_split_epub_chapters => 'Não dividir';

  @override
  String get nothing_read_recently => 'Nada lido recentemente';

  @override
  String get nothing_watched_recently => 'Nada visto recentemente';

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
  String get reading => 'A ler';

  @override
  String get on_hold => 'Em espera';

  @override
  String get dropped => 'Abandonado';

  @override
  String get plan_to_read => 'Planear ler';

  @override
  String get re_reading => 'A reler';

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
  String get syncing => 'Sincronizar';

  @override
  String get sync_starting => 'A iniciar a sincronização...';

  @override
  String get sync_finished => 'Sincronização concluída';

  @override
  String get sync_pair_anew => 'Emparelhar de novo';

  @override
  String get sync_unpaired => 'Já não está emparelhado';

  @override
  String get sync_away_help => 'Mantenha ambos na mesma rede ou no Tailscale.';

  @override
  String get sync_away => 'Anfitrião inacessível';

  @override
  String get sync_with_this_device => 'Com o anfitrião deste dispositivo';

  @override
  String sync_with_host(String server) {
    return 'Com o anfitrião em $server';
  }

  @override
  String get sync_never => 'Ainda não sincronizado';

  @override
  String sync_last(String when) {
    return 'Última sincronização: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Sincronizado às $time';
  }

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
  String get sync_button_sync => 'Sincronizar agora';

  @override
  String get sync_button_upload => 'Apenas enviar';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'O anfitrião fica com a biblioteca deste $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Os dados deste dispositivo substituem os do anfitrião em tudo o que ele também tiver. Nada é eliminado no anfitrião.';

  @override
  String get sync_button_download => 'Apenas transferir';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recebe tudo do anfitrião';
  }

  @override
  String get sync_button_download_info =>
      'Obtém tudo do anfitrião. Nada é eliminado neste dispositivo.';

  @override
  String get sync_status_unauthorized => 'Emparelhe de novo com o anfitrião.';

  @override
  String get sync_on => 'Sincronizar sozinho';

  @override
  String get sync_auto => 'Também com a aplicação aberta';

  @override
  String get sync_once => 'Uma vez, num só sentido';

  @override
  String get sync_devices => 'Dispositivos';

  @override
  String get sync_when_info => 'Ao abrir, sair e voltar à aplicação';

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
  String get description => 'Descrição';

  @override
  String get reorder_navigation => 'Personalizar navegação';

  @override
  String get reorder_navigation_description =>
      'Reorganize e ajuste cada navegação conforme suas necessidades';

  @override
  String get nav_always_shown => 'Sempre visível';

  @override
  String get nav_not_shown => 'Fora da barra';

  @override
  String nav_shown_as(String name) {
    return 'Na barra como $name';
  }

  @override
  String get nav_order_help =>
      'Arraste para mudar a ordem. Biblioteca e Atividade usam o nome de uma parte quando só essa está ligada.';

  @override
  String get tab_bar => 'Barra de separadores';

  @override
  String get tab_bar_glass => 'Vidro';

  @override
  String get tab_bar_plain => 'Simples';

  @override
  String get tab_bar_small => 'Pequena';

  @override
  String get show_updates_badge => 'Mostrar emblema de capítulos novos';

  @override
  String get show_updates_badge_description =>
      'Conta os capítulos encontrados desde a última vez que abriu Atualizações';

  @override
  String get full_screen_player => 'Usar ecrã inteiro';

  @override
  String episode_progress(Object n) {
    return 'em $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episódios',
      one: '$n episódio',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count episódios',
      one: 'Falta $count episódio',
    );
    return '$_temp0';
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
  String get extension_settings => 'Definições de extensão';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get novel => 'Novel';

  @override
  String get library_no_category_exist => 'Ainda não tem categorias';

  @override
  String get watching => 'A ver';

  @override
  String get plan_to_watch => 'Planear ver';

  @override
  String get re_watching => 'A rever';

  @override
  String get episodes => 'Episódios';

  @override
  String get download => 'Transferir';

  @override
  String get upload => 'Enviar';

  @override
  String get new_update_available => 'Nova atualização disponível';

  @override
  String get searching_for_updates => 'A procurar atualizações...';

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
      'Mostra uma dica no separador Biblioteca a explicar que o toque duplo abre a pesquisa global';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" já está na sua biblioteca através de $source.';
  }

  @override
  String get add_anyway => 'Adicionar mesmo assim';

  @override
  String get extension_detail => 'Detalhes da extensão';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar ao ecrã';

  @override
  String get scale_type_stretch => 'Preencher';

  @override
  String get scale_type_fit_width => 'Ajustar à largura';

  @override
  String get scale_type_fit_height => 'Ajustar à altura';

  @override
  String get scale_type_original_size => 'Tamanho original';

  @override
  String get page_preload_amount => 'Páginas carregadas antecipadamente';

  @override
  String get page_preload_amount_subtitle =>
      'Quantas páginas carregar antecipadamente durante a leitura. Valores mais altos tornam a leitura mais fluida, mas gastam mais cache e rede.';

  @override
  String get image_loading_error => 'Esta imagem não pôde ser carregada';

  @override
  String get page_error_no_connection => 'Sem ligação';

  @override
  String get page_error_busy => 'O servidor está ocupado';

  @override
  String get page_error_not_found => 'Página não encontrada';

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
  String get check_for_app_updates =>
      'Verificar atualizações da aplicação ao iniciar';

  @override
  String get reading_mode => 'Modo de leitura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_from_page => 'Da página';

  @override
  String get background_from_page_hint =>
      'As páginas assumem a cor das próprias margens; as tiras ficam a preto';

  @override
  String get background_color => 'Cor de fundo';

  @override
  String get white => 'Branco';

  @override
  String get black => 'Preto';

  @override
  String get grey => 'Cinzento';

  @override
  String get automaic => 'Automático';

  @override
  String get load_more => 'Carregar mais';

  @override
  String get cancel_all_for_this_series => 'Cancelar tudo deste título';

  @override
  String get move_to_top => 'Mover para o topo';

  @override
  String get move_series_to_top => 'Mover título para o início';

  @override
  String get move_to_bottom => 'Mover para o fim';

  @override
  String get move_series_to_bottom => 'Mover título para o fim';

  @override
  String get login => 'Iniciar sessão';

  @override
  String login_into(Object tracker) {
    return 'Iniciar sessão em $tracker';
  }

  @override
  String get email_adress => 'Endereço de Email';

  @override
  String get wrong_email_or_password => 'Email ou palavra-passe incorretos';

  @override
  String get password => 'Palavra-passe';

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
  String get backup_now_without_keys => 'Tudo exceto chaves e sessões';

  @override
  String get backup_now_all => 'Tudo, com chaves e sessões';

  @override
  String get back_up_now => 'Fazer cópia agora';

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
  String get backup_store_unencrypted => 'Guardar sem encriptação';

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
      'Deve guardar cópias dos backups também noutros locais';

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
  String get restore_sync_question_title => 'Sincronizar este restauro?';

  @override
  String get restore_sync_question_message_replace =>
      'Este dispositivo sincroniza com os seus outros dispositivos. Enviar agora a biblioteca restaurada? O conteúdo do backup substitui o que eles têm; os títulos que não incluir continuam lá. Caso contrário, nada é enviado.';

  @override
  String get restore_sync_question_message_merge =>
      'Este dispositivo sincroniza com os seus outros dispositivos. Sincronizar agora as alterações deste restauro? Os dados mais recentes que eles tenham mantêm-se. Caso contrário, seguem na próxima sincronização.';

  @override
  String get restore_sync_question_skip => 'Agora não';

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
  String get restore_sync_uploading => 'A sincronizar os dados restaurados…';

  @override
  String get restore_sync_upload_success => 'Dados restaurados sincronizados';

  @override
  String get services => 'Serviços';

  @override
  String get tracking_warning_info =>
      'O que lê ou vê é enviado para estes sites. Associe um título com Rastreio na página dele.';

  @override
  String get use_page_tap_zones => 'Tocar nos lados para virar a página';

  @override
  String get manage_trackers => 'Gerir rastreadores';

  @override
  String get restore => 'Restaurar';

  @override
  String get restore_here => 'Restaurar aqui';

  @override
  String get save_as => 'Guardar como';

  @override
  String get backups => 'Backups';

  @override
  String get by_name => 'Por nome';

  @override
  String get chapter_order => 'Ordem dos capítulos';

  @override
  String get sort_in_order => 'Por ordem';

  @override
  String get sort_by_date => 'Por data';

  @override
  String get sort_by_group => 'Por grupo';

  @override
  String get sort_first_to_last => 'Do primeiro ao último';

  @override
  String get sort_last_to_first => 'Do último ao primeiro';

  @override
  String get sort_oldest_first => 'Mais antigos primeiro';

  @override
  String get sort_newest_first => 'Mais recentes primeiro';

  @override
  String get sort_a_to_z => 'A a Z';

  @override
  String get sort_z_to_a => 'Z a A';

  @override
  String get use_for_all_manga => 'Usar em todos os mangas';

  @override
  String get use_for_all_novels => 'Usar em todas as novels';

  @override
  String get use_for_all_anime => 'Usar em todos os animes';

  @override
  String get default_order_changed => 'Ordem predefinida alterada';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Auto rolagem';

  @override
  String get auto_scroll_continuous_only =>
      'Apenas na leitura em modo contínuo';

  @override
  String get video_audio => 'Áudio';

  @override
  String get player => 'Player';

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
  String get default_playback_speed_length =>
      'Velocidade de reprodução predefinida';

  @override
  String get updateProgressAfterReading => 'Atualizar progresso após a leitura';

  @override
  String get no_sources_installed => 'Nenhuma fonte instalada!';

  @override
  String get show_extensions => 'mostrar extensões';

  @override
  String get skip_back_forward_by => 'Saltar para trás e para a frente';

  @override
  String get skip_back_forward_by_info =>
      'No player, no ecrã bloqueado e na leitura em voz alta';

  @override
  String get enable_auto_skip => 'Saltar automaticamente';

  @override
  String get aniskip_button_timeout => 'O botão Saltar fica durante';

  @override
  String get skip_opening => 'Saltar abertura';

  @override
  String get skip_ending => 'Saltar encerramento';

  @override
  String get skip_recap => 'Saltar resumo';

  @override
  String get openings_endings => 'Aberturas e encerramentos';

  @override
  String get enable_auto_skip_info => 'Desativado, é mostrado um botão Saltar';

  @override
  String get aniskip_about =>
      'Tempos marcados por espectadores, para muitos animes';

  @override
  String get aniskip_searching => 'A procurar este episódio…';

  @override
  String get aniskip_no_times => 'Sem tempos para este episódio';

  @override
  String get aniskip_no_show => 'Série não encontrada';

  @override
  String get aniskip_failed => 'Não foi possível contactar o AniSkip';

  @override
  String get aniskip_show => 'Série';

  @override
  String get own_skip_times => 'Tempos próprios desta série';

  @override
  String get own_skip_times_info => 'Usados onde o AniSkip não tem.';

  @override
  String get skip_button_jumps => 'O botão Saltar avança';

  @override
  String get skip_part_opening => 'Abertura';

  @override
  String get skip_part_ending => 'Encerramento';

  @override
  String get skip_part_recap => 'Resumo';

  @override
  String get skip_starts_at => 'Começa em';

  @override
  String get skip_ending_too_long =>
      'Não saltado: um encerramento tem de durar menos de metade do episódio';

  @override
  String get skip_ending_too_long_file =>
      'Não saltado: um encerramento tem de durar menos de metade do ficheiro';

  @override
  String get opening_skipped => 'Abertura saltada';

  @override
  String get ending_skipped => 'Encerramento saltado';

  @override
  String get recap_skipped => 'Resumo saltado';

  @override
  String get fullscreen => 'Ecrã inteiro';

  @override
  String get fullscreen_wayland_info =>
      'No Wayland, não é aplicado ao abrir: pôr a janela em ecrã inteiro pode bloquear a aplicação (um erro do Flutter)';

  @override
  String get update_library => 'Atualizar biblioteca';

  @override
  String get update_category => 'Atualizar categoria';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · com falha: $failed',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running =>
      'Já está a decorrer uma atualização da biblioteca';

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
  String get cover_saved => 'Capa guardada';

  @override
  String get cover_save_failed => 'Não foi possível guardar a capa';

  @override
  String get cover_share_failed => 'Não foi possível partilhar a capa';

  @override
  String get set_as_cover => 'Definir como capa';

  @override
  String get use_this_as_cover_art => 'Usar isto como capa?';

  @override
  String get save => 'Guardar';

  @override
  String get picture_saved => 'Imagem guardada';

  @override
  String get picture_saved_to_photos => 'Imagem guardada em Fotografias';

  @override
  String get cover_updated => 'Capa atualizada';

  @override
  String get cover_removed => 'Capa removida';

  @override
  String cover_too_large(String size) {
    return 'A imagem da capa tem mais de 5 MB ($size MB), por isso foi ignorada.';
  }

  @override
  String get all => 'Todas';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” ocultada · mantenha OK em “Todas” para voltar a mostrar';
  }

  @override
  String get tv_no_hidden_categories => 'Não há categorias ocultas';

  @override
  String get include_subtitles => 'Incluir legendas';

  @override
  String get blend_mode_default => 'Padrão';

  @override
  String get blend_mode_multiply => 'Multiplicar';

  @override
  String get blend_mode_screen => 'Ecrã';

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
    return 'Não foi possível transferir o tipo de letra $name';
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
  String get grid_size => 'Tamanho da grelha';

  @override
  String n_per_row(Object n) {
    return '$n por linha';
  }

  @override
  String get horizontal_continious => 'Horizontal contínuo';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Ativar legendas';

  @override
  String get subtitles_on_by_default_info =>
      'Se desativado, os episódios começam sem legendas até escolher uma faixa';

  @override
  String get use_libass => 'Legendas com estilo (ASS)';

  @override
  String get use_libass_info =>
      'Desenha as legendas com os seus tipos de letra, cores e posições. Desativado, são todas texto simples no seu estilo.';

  @override
  String get override_ass_subtitles => 'Usar o meu estilo de legendas';

  @override
  String get override_ass_subtitles_info =>
      'Aplica o seu tamanho e cores a todas as legendas, incluindo ASS. Desativado, as legendas usam o estilo predefinido';

  @override
  String get torrent_stream => 'Stream de Torrent';

  @override
  String get add_torrent => 'Adicionar torrent';

  @override
  String get enter_torrent_hint_text =>
      'Introduza o URL do magnet ou do ficheiro torrent';

  @override
  String get torrent_url => 'URL do torrent';

  @override
  String get or => 'OU';

  @override
  String get advanced => 'Avançado';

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
  String get storage => 'Armazenamento';

  @override
  String get cache_cleared => 'Cache limpo';

  @override
  String get clear_cache => 'Limpar cache';

  @override
  String get backup_source_accounts_info =>
      'As contas introduzidas nas definições de uma fonte só são guardadas se o backup tiver palavra-passe';

  @override
  String get backup_keys_and_sign_ins => 'Chaves e sessões';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Rastreadores, cookies e chaves de tradutor, IA e voz';

  @override
  String get backup_keys_locked_note =>
      'O ficheiro é protegido por palavra-passe. Ninguém o consegue abrir sem ela.';

  @override
  String get backup_lock_title => 'Proteger este backup';

  @override
  String get backup_lock_info =>
      'Ninguém consegue abrir o ficheiro sem esta palavra-passe, nem sequer para recuperar a sua biblioteca. Guarde-a num local seguro.';

  @override
  String get backup_use_saved_password =>
      'Usar a minha palavra-passe de backup';

  @override
  String get backup_creating => 'A criar o backup…';

  @override
  String get backup_opening => 'A abrir o backup…';

  @override
  String get backup_locked_keys_info =>
      'Este backup contém chaves e sessões. Introduza a palavra-passe com que foi protegido.';

  @override
  String get backup_damaged =>
      'Este ficheiro de backup está danificado ou incompleto.';

  @override
  String get backup_holds => 'Este backup contém:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '$count sessão',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chaves',
      one: '$count chave',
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
    return '$what: $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'os cookies de $count sites',
      one: 'os cookies de $count site',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Este dispositivo tem outros para: $names.';
  }

  @override
  String get backup_keep_device => 'Manter os deste dispositivo';

  @override
  String get backup_use_file => 'Usar os do backup';

  @override
  String get backup_came_along => 'Restaurado:';

  @override
  String get backup_nothing_came => 'Nenhuma sessão ou chave foi alterada.';

  @override
  String get backup_by_hand =>
      'Falta fazer manualmente: voltar a emparelhar a sincronização, se a usa; transferir ou importar de novo os capítulos, episódios e livros; e configurar o leitor de livros, cujas definições cada dispositivo guarda para si.';

  @override
  String get backup_keys_not_saved =>
      'Não foi possível guardar algumas chaves ou sessões neste dispositivo. Introduza-as de novo nas Definições.';

  @override
  String get backup_password_missing =>
      'a palavra-passe não está neste dispositivo. Defina-a de novo em «Backup e sincronização».';

  @override
  String get create => 'Criar';

  @override
  String get downloads_are_limited_to_wifi =>
      'Os downloads estão limitados apenas ao Wi-Fi';

  @override
  String get android_proxy_server =>
      'Servidor proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obter servidor de sincronização aqui';

  @override
  String get undefined => 'Indefinido';

  @override
  String get remove_extensions_repo => 'Remover URL do repositório';

  @override
  String get url_cannot_be_empty => 'A URL não pode estar vazia';

  @override
  String get repo_url => 'Endereço do repositório';

  @override
  String get invalid_url_format => 'Formato de URL inválido';

  @override
  String get repo_url_hint =>
      'O índice de um repositório ou o endereço do site';

  @override
  String get invalid_repo_source => 'Fonte inválida - remova-a';

  @override
  String get clear_all_sources => 'Limpar todas as fontes';

  @override
  String get clear_all_sources_msg =>
      'Isso limpará completamente todas as fontes da aplicação';

  @override
  String get clear_all_sources_confirm =>
      'Isto apaga todas as fontes, incluindo as extensões instaladas e as que escreveu no editor de código. Não é possível anular. Continuar?';

  @override
  String get sources_cleared => 'Fontes apagadas!';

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
      'As extensões destes repositórios são executadas dentro da aplicação. Adicione apenas repositórios em que confia.';

  @override
  String get genre_search_library => 'Pesquisar género na biblioteca';

  @override
  String get genre_search_source => 'Explorar na fonte';

  @override
  String get source_not_added => 'A fonte não está instalada';

  @override
  String get chapter_has_no_text => 'Este capítulo não tem texto.';

  @override
  String get load_own_subtitles => 'Carregar suas próprias legendas...';

  @override
  String get search_subtitles => 'Pesquisar legendas online...';

  @override
  String get find_subtitles => 'Encontrar legendas';

  @override
  String get subtitle_fits => 'Serve neste vídeo';

  @override
  String get subtitle_hearing => 'para surdos';

  @override
  String get subtitle_on_page => 'opens the site\'s page';

  @override
  String get subtitle_first_line => 'Primeira linha';

  @override
  String get subtitle_second_line => 'Segunda linha';

  @override
  String get subtitle_by_itself =>
      'Procurar automaticamente as legendas do episódio seguinte';

  @override
  String get subtitle_word_timeout => 'sem resposta';

  @override
  String get subtitle_word_limit => 'limite';

  @override
  String get subtitle_word_refused => 'recusado';

  @override
  String get subtitle_word_unreachable => 'sem ligação';

  @override
  String get subtitle_word_key => 'chave recusada';

  @override
  String get subtitle_switch_off => 'Desativar';

  @override
  String get subtitle_switch_on => 'Ativar';

  @override
  String get subtitle_add_key => 'Adicionar chave';

  @override
  String get subtitle_change_key => 'Mudar chave';

  @override
  String get subtitle_keys => 'Chaves das fontes de legendas';

  @override
  String get subtitle_key_added => 'Adicionada';

  @override
  String get subtitle_key_missing => 'Não adicionada';

  @override
  String get subtitle_key_unchecked =>
      'Guardada, mas não foi possível verificá-la agora';

  @override
  String get subtitle_key => 'Chave';

  @override
  String get subtitle_second_delay => 'Atraso da segunda linha';

  @override
  String get learning_line_back => 'Linha anterior';

  @override
  String get learning_line_again => 'Outra vez';

  @override
  String get learning_line_next => 'Linha seguinte';

  @override
  String get learning_hold_to_see => 'Mantenha premido para ver a linha';

  @override
  String get learning_all_lines => 'Todas as linhas';

  @override
  String get learning_search_lines => 'Procurar nas linhas';

  @override
  String get learning_timing => 'Sincronia';

  @override
  String get learning_tap_heard => 'Toque na linha que ouve';

  @override
  String get learning_tap_heard_info =>
      'O vídeo continua. As legendas são deslocadas para que esta linha venha agora.';

  @override
  String learning_later(String seconds) {
    return 'Agora $seconds s mais tarde do que no ficheiro';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Agora $seconds s mais cedo do que no ficheiro';
  }

  @override
  String get learning_lines_so_far =>
      'Esta legenda está dentro do vídeo, por isso as linhas aparecem à medida que passam';

  @override
  String get learning_lines_pictures =>
      'Estas legendas são imagens e não podem ser listadas';

  @override
  String get learning_lines_none => 'Nenhuma legenda ativa';

  @override
  String get learning_no_words => 'Não se encontraram palavras aí';

  @override
  String get learning_read_failed => 'Não foi possível ler a imagem';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositório não é um índice de extensões suportado.';

  @override
  String get adding_repo => 'A adicionar o repositório...';

  @override
  String get repo_unreachable =>
      'Não foi possível contactar o repositório. Verifique a ligação.';

  @override
  String get end_of_chapter => 'Fim do capítulo';

  @override
  String get chapter_completed => 'Capítulo concluído';

  @override
  String get continue_to_next_chapter =>
      'Continue para ler o capítulo seguinte';

  @override
  String get no_next_chapter => 'Nenhum próximo capítulo';

  @override
  String get nothing_to_resume => 'Ainda não há nada para retomar';

  @override
  String get you_have_finished_reading => 'Você terminou de ler';

  @override
  String get return_to_the_list_of_chapters => 'Retornar à lista de capítulos';

  @override
  String get read_next => 'A ler a seguir';

  @override
  String get watch_next => 'A ver a seguir';

  @override
  String count_left(int count) {
    return 'Faltam: $count';
  }

  @override
  String percent_left(int percent) {
    return 'Falta $percent%';
  }

  @override
  String n_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transferidos',
      one: '$count transferido',
    );
    return '$_temp0';
  }

  @override
  String n_unread(int count) {
    return '$count por ler';
  }

  @override
  String n_unwatched(int count) {
    return '$count por ver';
  }

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleração de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Altere se os vídeos engasgarem, tiverem falhas ou a aplicação falhar';

  @override
  String get track_library_navigate => 'Mostrar na biblioteca';

  @override
  String get track_library_add_confirm =>
      'Adicionar este título à sua biblioteca?';

  @override
  String get tracker_not_signed_in =>
      'Sessão não iniciada. Inicie-a em Definições > Rastreamento.';

  @override
  String tracker_linked(String tracker) {
    return 'Ligado a $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Marcar $range como lidos';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Marcar $range como vistos';
  }

  @override
  String get tracker_unlink => 'Desvincular';

  @override
  String get tracker_not_on_list => 'Não está na sua lista';

  @override
  String get tracker_checking => 'A verificar a sua lista…';

  @override
  String get tracker_check_failed => 'Não foi possível verificar a sua lista';

  @override
  String tracker_add_as(String tracker) {
    return 'Adicionar a $tracker como';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Está no episódio $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Está no capítulo $number';
  }

  @override
  String get tracker_is_this_it => 'É este?';

  @override
  String get tracker_link_it => 'Sim, ligar';

  @override
  String get tracker_search_another => 'Procurar outro';

  @override
  String get tracker_finished => 'Concluído';

  @override
  String get format_ona => 'Série web';

  @override
  String get format_movie => 'Filme';

  @override
  String get format_tv => 'Série de TV';

  @override
  String get format_special => 'Especial';

  @override
  String get format_music => 'Videoclipe';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Light novel';

  @override
  String get tracker_airing => 'Em exibição';

  @override
  String get tracker_not_out => 'Ainda não lançado';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired de $count episódios';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Abrir em $tracker';
  }

  @override
  String get tracker_stop_info => 'A sua lista no site fica como está';

  @override
  String get tracker_remove_from_list => 'Remover da minha lista';

  @override
  String get tracker_remove_info =>
      'Elimina lá o estado, a pontuação e as datas';

  @override
  String tracker_removed(String tracker) {
    return 'Removido da sua lista de $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Não foi possível remover da sua lista de $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Deixou de acompanhar em $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'A temporada $number tem uma entrada própria em $tracker';
  }

  @override
  String get tracker_link => 'Ligar';

  @override
  String tracker_link_season(int number) {
    return 'Ligar a temporada $number';
  }

  @override
  String get tracker_link_all => 'Sim, ligar todas';

  @override
  String get tracker_link_all_seasons => 'Ligar todas as temporadas';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'As temporadas no $tracker não correspondem aos episódios que há aqui';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'As temporadas no $tracker não foram carregadas';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entradas',
      one: '$entries entrada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episódios',
      one: '$episodes episódio',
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
    return 'O seu $here é o número $number de $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'O seu $here é o número $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar as $count anteriores como concluídas',
      one: 'Marcar a anterior como concluída',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Aqui viu até ao $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outras temporadas',
      one: '$count outra temporada',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first a $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Começa no episódio $number';
  }

  @override
  String get tracker_begins_title => 'Começa no episódio';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas posteriores',
      one: '$count temporada posterior',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas anteriores',
      one: '$count temporada anterior',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Séries e filmes';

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
      'Os botões personalizados só funcionam com isto ativado. Toque para abrir Avançado.';

  @override
  String get mpv_info => 'Suporta scripts .js em mpv/scripts/';

  @override
  String get mpv_redownload => 'Repor ficheiros do mpv';

  @override
  String get mpv_redownload_info =>
      'Substitui os ficheiros de configuração antigos por novos';

  @override
  String get mpv_download =>
      'O mpv precisa dos seus ficheiros de configuração. Adicioná-los agora?';

  @override
  String get mpv_reset_message =>
      'Isto substitui mpv.conf, input.conf, os shaders e os scripts pelos que vêm com a aplicação. As suas alterações perdem-se.';

  @override
  String get mpv_config_ready =>
      'Os ficheiros de configuração do mpv estão prontos';

  @override
  String get mpv_config_folder_failed =>
      'Não foi possível abrir a pasta do mpv. Verifique se a aplicação pode usar o armazenamento.';

  @override
  String get custom_buttons => 'Botões personalizados';

  @override
  String get custom_buttons_info =>
      'Execute código Lua com botões personalizados. Adicione apenas código em que confia';

  @override
  String get custom_buttons_edit => 'Editar botões personalizados';

  @override
  String get custom_buttons_add => 'Adicionar botão personalizado';

  @override
  String get custom_buttons_added => 'Botão personalizado adicionado!';

  @override
  String get custom_buttons_delete => 'Eliminar botão personalizado';

  @override
  String get custom_buttons_text => 'Texto do botão';

  @override
  String get custom_buttons_text_req => 'Texto do botão obrigatório';

  @override
  String get custom_buttons_js_code => 'Código Lua';

  @override
  String get custom_buttons_js_code_req => 'Código Lua obrigatório';

  @override
  String get custom_buttons_js_code_long => 'Código Lua (ao manter premido)';

  @override
  String get custom_buttons_startup => 'Código Lua (no arranque)';

  @override
  String get custom_buttons_add_warning =>
      'Este botão executa o código Lua abaixo no player de vídeo, que pode aceder aos seus ficheiros e executar programas. Adicione-o só se confiar na origem desta ligação.';

  @override
  String get enable_gpu_next => 'Ativar gpu-next (apenas Android)';

  @override
  String get enable_gpu_next_info =>
      'Um novo mecanismo de renderização de vídeo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Nenhum';

  @override
  String get use_yuv420p => 'Usar formato de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Pode corrigir ecrãs pretos em alguns codecs de vídeo, também pode melhorar o desempenho às custas da qualidade';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_languages_help =>
      'Um vídeo com várias faixas de áudio começa com o primeiro destes idiomas que tiver.';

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
  String get audio_channels_auto_safe => 'Auto (seguro)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Estéreo';

  @override
  String get audio_channels_reverse_stereo => 'Estéreo invertido';

  @override
  String get volume_boost_cap => 'Limite de amplificação de volume';

  @override
  String get subtitle_delay => 'Atraso';

  @override
  String get subtitle_timing => 'Sincronização das legendas';

  @override
  String get timing => 'Sincronização';

  @override
  String get audio_delay => 'Atraso do áudio';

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
  String get stats_toggle => 'Mostrar/ocultar estatísticas';

  @override
  String stats_page(int page) {
    return 'Página de estatísticas $page';
  }

  @override
  String get clear_shaders => 'Remover shaders';

  @override
  String get video_fit => 'Ajustar';

  @override
  String get calendar_info =>
      'As datas vêm da fonte, do Bangumi ou do AniList. Quando não informam nenhuma, a data é estimada com base em lançamentos anteriores.';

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
  String get watch_order_incomplete => 'Podem faltar alguns títulos';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episódio $number';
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
      'Remover pastas e ficheiros locais da biblioteca';

  @override
  String get clear_local_library_msg =>
      'Isto removerá as pastas e ficheiros da biblioteca. Os títulos das pastas mantêm o progresso de leitura e não voltam na próxima análise. Os títulos importados são apagados juntamente com as cópias dos seus ficheiros guardadas pela aplicação; os ficheiros das suas pastas mantêm-se.';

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
    return 'Erro ao ler capa do ficheiro: $error';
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
      'Verificação da Cloudflare. Adicione um URL de contorno em Definições > Fontes.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirou';
  }

  @override
  String get video_list_empty => 'A lista de vídeos está vazia';

  @override
  String get video_ended_early => 'O vídeo terminou antes do tempo';

  @override
  String get show_controls => 'Mostrar controlos';

  @override
  String get hide_controls => 'Ocultar controlos';

  @override
  String could_not_launch_url(Object url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get text_align => 'Alinhamento do texto';

  @override
  String get text_align_left => 'Alinhar à esquerda';

  @override
  String get text_align_center => 'Centrar';

  @override
  String get text_align_right => 'Alinhar à direita';

  @override
  String get text_align_justify => 'Justificar';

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
  String get remember_player_volume => 'Memorizar volume';

  @override
  String get picture_in_picture => 'Imagem na imagem';

  @override
  String get pip_on_leave => 'Imagem na imagem ao sair da aplicação';

  @override
  String get pip_on_leave_info =>
      'Ao ir para o ecrã principal, o vídeo continua numa janela pequena';

  @override
  String get keep_audio_in_background => 'Continuar o áudio em segundo plano';

  @override
  String get keep_audio_in_background_info =>
      'Quando bloqueia o telemóvel ou sai da aplicação sem imagem na imagem, o som continua e o ecrã bloqueado controla-o. Desativado, o vídeo fica em pausa até voltar.';

  @override
  String get remember_player_volume_subtitle =>
      'Iniciar cada episódio com o volume em que o anterior terminou';

  @override
  String get remember_player_brightness => 'Memorizar brilho';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Provedor DNS';

  @override
  String get tracked => 'Rastreado';

  @override
  String get auth_unlock_msg => 'Autentique-se para desbloquear Tabiyomi';

  @override
  String get app_locked => 'Tabiyomi está bloqueado';

  @override
  String get authenticating => 'A autenticar...';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get reader_locked_hint =>
      'Ecrã bloqueado. Toque sem soltar e depois toque no cadeado para desbloquear.';

  @override
  String get security => 'Segurança';

  @override
  String get auth_to_change_security_setting =>
      'Autentique-se para alterar as definições de segurança';

  @override
  String get auth_locked_out =>
      'Demasiadas tentativas. Aguarde um momento ou desbloqueie primeiro o dispositivo com o código.';

  @override
  String get auth_failed =>
      'Não foi possível confirmar a sua identidade. Tente novamente.';

  @override
  String get app_lock => 'Bloqueio da aplicação';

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
      'Oculta a aplicação no seletor de aplicações.';

  @override
  String get secure_screen_subtitle_android =>
      'Oculta a aplicação no seletor de aplicações, em capturas e gravações de ecrã.';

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
  String get background_downloading => 'A transferir';

  @override
  String get background_updating_library => 'A atualizar a biblioteca';

  @override
  String get background_restoring => 'A restaurar backup';

  @override
  String get background_syncing => 'A sincronizar';

  @override
  String get background_casting => 'A transmitir para uma TV';

  @override
  String get background_cancel_downloads => 'Cancelar downloads';

  @override
  String get background_stop_update => 'Parar atualização';

  @override
  String get hide_notification_content => 'Ocultar conteúdo das notificações';

  @override
  String get hide_notification_content_subtitle =>
      'As notificações indicam o que a aplicação está a fazer, sem mencionar séries ou capítulos';

  @override
  String get require_biometric_or_device_credential =>
      'Requer autenticação biométrica ou credenciais do dispositivo para abrir a aplicação';

  @override
  String get biometric_or_device_credential_not_available =>
      'A autenticação biométrica não está disponível neste dispositivo';

  @override
  String get app_lock_description =>
      'Pede para desbloquear ao abrir a aplicação e ao voltar a ela depois do tempo definido.';

  @override
  String get keep_screen_on => 'Manter o ecrã ligado';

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
  String get nav_layout_disabled => 'Desativado';

  @override
  String get color_enhancements => 'Aprimoramentos de cor';

  @override
  String get total => 'Total';

  @override
  String get mean_per_title => 'Média por título';

  @override
  String get completion_rate => 'Taxa de conclusão';

  @override
  String get watching_time => 'Tempo de visualização';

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
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get read_percentage => 'Percentual de leitura';

  @override
  String get watched_percentage => 'Percentual visto';

  @override
  String get entries => 'Títulos';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Transfira e configure o servidor proxy necessário para usar extensões Mihon';

  @override
  String get mihon_proxy_server => 'Servidor proxy Mihon';

  @override
  String get extension_server_intro_with_jre =>
      'Transfira o pacote do servidor proxy antes de usar as extensões Mihon. Inclui JRE e JAR do servidor.';

  @override
  String get checking_files => 'A verificar ficheiros';

  @override
  String get files_installed => 'Ficheiros instalados';

  @override
  String get files_missing => 'Ficheiros em falta';

  @override
  String get update_files => 'Atualizar ficheiros';

  @override
  String get up_to_date => 'Atualizado';

  @override
  String get detect_files_in_selected_folder =>
      'Detetar ficheiros na pasta selecionada';

  @override
  String get preparing_download => 'A preparar o download...';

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
  String get downloaded_bundle_missing_expected_files =>
      'O pacote transferido não contém os ficheiros esperados.';

  @override
  String get extension_server_files_ready =>
      'Ficheiros do servidor de extensões prontos.';

  @override
  String get select_extension_server_folder =>
      'Selecionar pasta do servidor de extensões';

  @override
  String get selected_folder_does_not_exist =>
      'A pasta selecionada não existe.';

  @override
  String get no_extension_server_files_found_in_selected_folder =>
      'Nenhum ficheiro encontrado na pasta selecionada.';

  @override
  String get extension_server_files_linked =>
      'Ficheiros do servidor vinculados.';

  @override
  String get extension_server_action_failed =>
      'Não resultou. Verifique a ligação e se é possível escrever na pasta e tente novamente.';

  @override
  String get proxy_server_ip_hint =>
      'IP do servidor (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Não configurado';

  @override
  String get stop => 'Parar';

  @override
  String get webview => 'Vista web';

  @override
  String get website => 'Site';

  @override
  String get sort_and_display => 'Ordem e exibição';

  @override
  String get groups => 'Grupos';

  @override
  String go_to_number(String number) {
    return 'Ir para o $number';
  }

  @override
  String get go_to_chapter => 'Ir para o capítulo';

  @override
  String get go_to_episode => 'Ir para o episódio';

  @override
  String get number_word => 'Número';

  @override
  String get go => 'Ir';

  @override
  String get not_installed => 'não instalada';

  @override
  String get read_more => 'Mais';

  @override
  String get read_less => 'Menos';

  @override
  String get tts => 'Conversão de texto em fala';

  @override
  String get tts_speed => 'Velocidade';

  @override
  String get tts_pitch => 'Tom';

  @override
  String get tts_read_on => 'Continuar a ler no capítulo seguinte';

  @override
  String get tts_language => 'Idioma';

  @override
  String get tts_stop => 'Parar';

  @override
  String get tts_play => 'Reproduzir';

  @override
  String get tts_pause => 'Pausar';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Próxima frase';

  @override
  String tts_error(String message) {
    return 'A leitura em voz alta falhou: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Baixar o dicionário para os significados ($size)';
  }

  @override
  String get story_so_far => 'A história até aqui';

  @override
  String get bar_story => 'História';

  @override
  String get story_who => 'Quem é?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Até o capítulo $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'aparece pela primeira vez no capítulo $chapter';
  }

  @override
  String get story_up_to_page => 'Até esta página';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Lido há $weeks semanas',
      one: 'Lido há $weeks semana',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Todos os trechos';

  @override
  String get story_ask_more => 'Perguntar mais';

  @override
  String get story_longer => 'Mais longo';

  @override
  String get story_nothing => 'Não há texto em que se basear até esta página';

  @override
  String story_sent(String service) {
    return '$service recebe partes do livro até esta página, o título e o autor, e as suas perguntas.';
  }

  @override
  String get story_sent_free =>
      'A Google pode usar o que as chaves gratuitas enviam para melhorar os seus produtos.';

  @override
  String get tts_dialogue_voice => 'Voz dos diálogos';

  @override
  String get tts_dialogue_voice_info => 'Outra voz para o que está entre aspas';

  @override
  String get tts_dialogue_voice_off => 'Uma só voz lê tudo';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Parágrafo $current de $total';
  }

  @override
  String get tts_default => 'Padrão';

  @override
  String get tts_azure => 'Vozes do Azure';

  @override
  String get tts_azure_about =>
      'Vozes naturais, como Ava, Andrew, 晓晓 e 云希, com uma chave gratuita sua';

  @override
  String get tts_azure_key => 'Chave de voz';

  @override
  String get tts_azure_region => 'Região';

  @override
  String get tts_azure_check => 'Verificar';

  @override
  String tts_azure_ok(int count) {
    return 'A chave funciona: há $count vozes disponíveis.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Este mês: $used de 500 000 caracteres gratuitos';
  }

  @override
  String get tts_azure_help =>
      'Crie um recurso Speech no portal do Azure; o nível gratuito F0 inclui 500 000 caracteres por mês.';

  @override
  String tts_azure_fallback(String message) {
    return 'A voz do Azure não está disponível, por isso continua a do sistema: $message';
  }

  @override
  String get azure_fail_key =>
      'O Azure Speech recusou a chave. Verifique a chave e a região.';

  @override
  String get azure_fail_refused =>
      'O Azure Speech recusou o pedido: a chave, a região ou os caracteres gratuitos do mês.';

  @override
  String get azure_fail_limit =>
      'Foi atingida a quota ou o limite de frequência do Azure Speech.';

  @override
  String get azure_fail_voice =>
      'O Azure Speech não aceitou o pedido; verifique se a voz existe nesta região.';

  @override
  String get azure_fail_timeout =>
      'O Azure Speech demorou demasiado a responder.';

  @override
  String get azure_fail_network =>
      'Não foi possível contactar o Azure Speech. Verifique a ligação e a região.';

  @override
  String azure_fail_other(String reason) {
    return 'O Azure Speech falhou: $reason';
  }

  @override
  String get azure_fail_list => 'O Azure Speech enviou uma lista ilegível.';

  @override
  String get azure_fail_no_audio => 'O Azure Speech não enviou áudio.';

  @override
  String get azure_fail_key_removed => 'A chave do Azure Speech foi removida.';

  @override
  String get tts_fail_refused => 'O sistema não aceitou o texto.';

  @override
  String get tts_fail_no_voice =>
      'Não há nenhuma voz instalada neste dispositivo.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Não foi possível guardar o áudio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Não foi possível ler o áudio.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Não foi possível reproduzir o áudio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Nenhuma imagem na pasta: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Nenhuma imagem no ficheiro: $path';
  }

  @override
  String get book_not_a_book => 'Não é um ficheiro de livro';

  @override
  String get book_no_package => 'Falta o documento do pacote';

  @override
  String book_part_unreadable(String part) {
    return 'Não é possível ler $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Imagem não carregada: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Sem reduzir o zoom em tiras longas';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Toque duplo para zoom no Webtoon';

  @override
  String get navigate_to_pan => 'Percorrer páginas ampliadas antes de virar';

  @override
  String get navigate_to_pan_subtitle =>
      'Virar a página percorre primeiro a página ampliada';

  @override
  String get split_wide_pages => 'Dividir páginas duplas';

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
  String get show_navigation_overlay_on_start =>
      'Mostrar zonas de navegação ao iniciar';

  @override
  String get reader_hide_threshold => 'Deslocamento que oculta os controlos';

  @override
  String get reader_hide_threshold_highest => 'Mínimo (5 px)';

  @override
  String get reader_hide_threshold_high => 'Curto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Longo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Máximo (47 px)';

  @override
  String get error_no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get app_ui_scale => 'Tamanho do texto';

  @override
  String get app_ui_scale_subtitle =>
      'Aumenta ou reduz o texto, os botões e os ícones';

  @override
  String get allow_concurrent_downloads => 'Permitir downloads simultâneos';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Transferir de várias fontes ao mesmo tempo. Cada fonte continua a receber um capítulo de cada vez.';

  @override
  String get download_delay => 'Atraso de download';

  @override
  String get download_delay_subtitle =>
      'Desativado. Adicione uma espera com jitter aleatório entre os capítulos para ser mais gentil nas fontes.';

  @override
  String get save_search => 'Guardar pesquisa';

  @override
  String get saved_searches => 'Pesquisas guardadas';

  @override
  String get enter_search_to_save_first =>
      'Digite uma pesquisa para guardar primeiro';

  @override
  String get no_saved_searches =>
      'Nenhuma pesquisa guardada para esta fonte ainda.\nExecute uma pesquisa e escolha \"Guardar pesquisa\".';

  @override
  String get source => 'Fonte';

  @override
  String get something_went_wrong => 'Algo correu mal';

  @override
  String get failed_offline => 'Sem ligação à Internet';

  @override
  String get failed_offline_advice =>
      'Isto carrega sozinho quando voltar a ter ligação.';

  @override
  String failed_not_answering(String name) {
    return '$name não está a responder';
  }

  @override
  String get failed_not_answering_advice =>
      'Pode estar em baixo por momentos. Não há nenhum problema neste dispositivo.';

  @override
  String get startup_failed =>
      'Tabiyomi não conseguiu concluir a inicialização';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes sem resultados',
      one: '$count fonte sem resultados',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes não foram carregadas',
      one: '$count fonte não foi carregada',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return 'Responderam $done de $total';
  }

  @override
  String get no_titles_match => 'Nenhum título corresponde';

  @override
  String get search_by_hand => 'Procurar à mão';

  @override
  String get change_try_another_name => 'Tente outro nome';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes encontraram outros títulos',
      one: '$count fonte encontrou outros títulos',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name e mais $count ainda a procurar';
  }

  @override
  String change_searching_one(String name) {
    return '$name ainda a procurar';
  }

  @override
  String change_newest(String date) {
    return 'mais recente: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list e $last';
  }

  @override
  String change_only(String ranges) {
    return 'Apenas $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Sem o episódio $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Sem o capítulo $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Tem o seu episódio $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Tem o seu capítulo $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Está no episódio $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Está no capítulo $number';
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
      'Adiciona séries novas e atualiza as correspondentes. Nada é removido da biblioteca atual, e as definições e extensões ficam como estão.';

  @override
  String get import_mode_replace => 'Substituir';

  @override
  String get import_mode_replace_subtitle =>
      'Apaga a biblioteca atual e substitui-a por esta cópia';

  @override
  String get replace_summary_title => 'Pronto para substituir a biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Isto apaga toda a sua biblioteca atual ($currentCount séries) e substitui-a por $backupCount séries desta cópia. Só é possível desfazer revertendo.';
  }

  @override
  String get replace_summary_confirm => 'Substituir';

  @override
  String replace_result_message(Object count) {
    return 'Biblioteca substituída pela da cópia de segurança. Séries: $count.';
  }

  @override
  String get category_conflict_title => 'Categorias existentes encontradas';

  @override
  String get category_conflict_message =>
      'O backup tem categorias que já existem na biblioteca. As marcadas recebem os títulos dele; os títulos das outras entram sem categoria.';

  @override
  String get source_conflict_title => 'Fontes não encontradas';

  @override
  String get source_conflict_message =>
      'Estas fontes do backup não correspondem a nenhuma extensão instalada. Mantenha o nome original (importado sem fonte funcional) ou migre para uma extensão instalada, para que as séries possam ser atualizadas.';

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
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters capítulos novos serão adicionados',
      one: '$newChapters capítulo novo será adicionado',
    );
    return '$newSeries séries novas, $updatedSeries séries existentes serão atualizadas e $_temp0. Nada que já esteja na biblioteca será removido.';
  }

  @override
  String get import_summary_confirm => 'Importar';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '$novels novel',
    );
    return '$manga manga, $anime anime, $_temp0 neste backup.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros locais',
      one: '$count livro local',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros locais',
      one: '$count livro local',
    );
    return '$_temp0; pastas não configuradas aqui: $folders.';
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
      other: 'adicionados $newChapters capítulos novos',
      one: 'adicionado $newChapters capítulo novo',
    );
    return 'Importadas $newSeries séries novas, atualizadas $updatedSeries existentes, $_temp0.';
  }

  @override
  String get roll_back => 'Reverter';

  @override
  String get roll_back_confirm_message =>
      'Restaura a biblioteca para a cópia de segurança efetuada antes desta alteração.';

  @override
  String get restore_without_safety_copy_title => 'Sem cópia de segurança';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Não foi possível guardar a biblioteca atual ($reason), por isso não será possível reverter este restauro. Restaurar mesmo assim?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restaurar mesmo assim';

  @override
  String get roll_back_done => 'Revertido para o estado anterior.';

  @override
  String get roll_back_undo_description => 'Antes de reverter';

  @override
  String get restoring_backup => 'A restaurar a biblioteca…';

  @override
  String get roll_back_last_change => 'Reverter última alteração';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Instantâneo: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Alterações recentes que pode reverter: $count';
  }

  @override
  String get delete_source_title => 'Eliminar uma fonte e os seus títulos';

  @override
  String get delete_source_subtitle =>
      'Escolha uma fonte e remova todos os títulos dela na biblioteca, com os capítulos, downloads, histórico e rastreamento';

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
    String _temp0 = intl.Intl.pluralLogic(
      chapterCount,
      locale: localeName,
      other: '$chapterCount capítulos',
      one: '$chapterCount capítulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas do histórico',
      one: '$historyCount entrada do histórico',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de atualizações',
      one: '$updateCount entrada de atualizações',
    );
    return 'Isto elimina permanentemente $mangaCount títulos, $_temp0, $_temp1 e $_temp2. As ligações de rastreamento mantêm-se. Só é possível anular revertendo.';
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
      other: '$chapterCount episódios',
      one: '$chapterCount episódio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas do histórico',
      one: '$historyCount entrada do histórico',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de atualizações',
      one: '$updateCount entrada de atualizações',
    );
    return 'Isto elimina permanentemente $mangaCount títulos, $_temp0, $_temp1 e $_temp2. As ligações de rastreamento mantêm-se. Só é possível anular revertendo.';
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
    return 'Eliminados $mangaCount títulos de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Não foi possível eliminar a fonte: $reason';
  }

  @override
  String get merge_manga_title => 'Unir títulos duplicados';

  @override
  String get merge_manga_subtitle =>
      'Encontra títulos com o mesmo nome numa fonte, como depois de unir duas fontes, e junta-os num só';

  @override
  String get merge_manga_none_found =>
      'Não foram encontrados títulos provavelmente duplicados.';

  @override
  String get merge_manga_pick_title => 'Possíveis títulos duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      'Em qual entrada devem os outros fundir-se?';

  @override
  String get merge_manga_choose_primary_message =>
      'Os outros são unidos ao que escolher.';

  @override
  String get merge_manga_button => 'Fundir';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unidos $count títulos duplicados em $mangaName.',
      one: 'Unido $count título duplicado em $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Não foi possível unir os títulos: $reason';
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
    return '$totalChapters capítulos encontrados nas outras entradas. $duplicateChapters são duplicados e serão descartados (mantém-se a cópia com progresso de leitura); $keptChapters serão adicionados. $duplicateTracks ligações de rastreamento duplicadas também serão descartadas.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episódios encontrados nas outras entradas. $duplicateChapters são duplicados e serão descartados (mantém-se a cópia com progresso de visualização); $keptChapters serão adicionados. $duplicateTracks ligações de rastreamento duplicadas também serão descartadas.';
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
  String get error_reports_empty => 'Nenhum erro registado';

  @override
  String get error_reports_empty_hint =>
      'Os erros que a app deteta ficam guardados aqui para os poder comunicar.';

  @override
  String get error_reports_likely_cause => 'Causa provável';

  @override
  String get error_cause_browser_check =>
      'A fonte está protegida pela Cloudflare e a verificação não foi superada. Abrir a fonte uma vez no navegador integrado costuma resolver.';

  @override
  String get error_cause_network =>
      'A aplicação não conseguiu aceder à rede ou a fonte estava inacessível.';

  @override
  String get error_cause_timeout =>
      'Um pedido demorou demasiado a obter resposta.';

  @override
  String get error_cause_certificate =>
      'Não foi possível estabelecer a ligação segura à fonte.';

  @override
  String get error_cause_nested_write =>
      'Foi executada uma escrita na base de dados dentro de outra. É um erro da aplicação, não algo que tenha feito.';

  @override
  String get error_cause_database => 'A base de dados recusou uma operação.';

  @override
  String get error_cause_file =>
      'Não foi possível ler ou escrever um ficheiro, muitas vezes devido a uma permissão de armazenamento.';

  @override
  String get error_cause_image =>
      'Não foi possível carregar uma imagem. A fonte pode precisar de cabeçalhos que a extensão não está a enviar, ou a hiperligação pode ter expirado.';

  @override
  String get error_cause_unsupported =>
      'Algo que a aplicação pediu não está implementado nesta plataforma.';

  @override
  String get error_cause_assumption =>
      'A aplicação presumiu que existia algo que não existia. É um erro da aplicação.';

  @override
  String get error_reports_report => 'Reportar no GitHub';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado para a área de transferência';

  @override
  String get clear => 'Limpar';

  @override
  String get error_reports_extension_failure =>
      'Isto veio de uma extensão, não do Tabiyomi. As extensões são escritas e mantidas por quem gere o repositório a partir do qual instalou esta fonte, pelo que a correção tem de ser feita lá. O nome da fonte e o que estava a abrir são detalhes úteis para lhes fornecer.';

  @override
  String get error_reports_already_reported => 'Já reportado';

  @override
  String get error_reports_expected_failure =>
      'Geralmente é da fonte ou da rede e não da aplicação: uma hiperligação que expirou, um servidor em baixo ou uma ligação que caiu. Vale a pena reportar apenas se continuar a acontecer numa fonte que funciona noutros locais.';

  @override
  String get share_unavailable_copied =>
      'Partilha indisponível, copiado para a área de transferência.';

  @override
  String get onboarding_title => 'Bem-vindo ao Tabiyomi';

  @override
  String get onboarding_language_title => 'Escolha o seu idioma';

  @override
  String get onboarding_language_body =>
      'O Tabiyomi é mostrado neste idioma. Pode alterá-lo mais tarde em Aparência.';

  @override
  String get onboarding_libraries_body =>
      'Escolha o que lê e vê. O resto fica oculto e pode mudá-lo mais tarde em Aspeto.';

  @override
  String get onboarding_next => 'Seguinte';

  @override
  String get onboarding_restore => 'Restaurar cópia de segurança';

  @override
  String get onboarding_pair => 'Emparelhar com outro dispositivo';

  @override
  String get onboarding_coming_from =>
      'Já usa o Tabiyomi, o Mangayomi ou o Mihon?';

  @override
  String get onboarding_open_files => 'Abrir ficheiros';

  @override
  String get onboarding_local_folder => 'Adicionar pasta';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas já configuradas',
      one: '$count pasta já configurada',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Manga, anime e novels são suportados. Cada título vai para a biblioteca certa conforme o seu conteúdo.';

  @override
  String get onboarding_local_scanning => 'A analisar pasta';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos encontrados',
      one: '$count título encontrado',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Remover pasta';

  @override
  String get onboarding_local_in_downloads =>
      'Esta é a pasta de transferências da app. Adicioná-la cria uma segunda cópia local de uma biblioteca que a app já gere.';

  @override
  String get onboarding_local_empty =>
      'Nada encontrado. Escolha a pasta que contém as pastas de manga, não um único manga.';

  @override
  String get onboarding_repo_failed =>
      'Não foi possível ler o repositório. Verifique o endereço e a sua ligação.';

  @override
  String get onboarding_repo_title => 'Adicionar fonte';

  @override
  String get onboarding_body =>
      'O Tabiyomi não tem fontes próprias. Adicione um repositório pelo endereço ou abra ficheiros que já tenha.';

  @override
  String get onboarding_add => 'Adicionar repositório';

  @override
  String get onboarding_skip => 'Ignorar por agora';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Pode adicionar um mais tarde nas Definições, em Fontes.';

  @override
  String get onboarding_replay => 'Mostrar ecrã de boas-vindas';

  @override
  String get onboarding_replay_subtitle =>
      'Abre novamente o ecrã inicial de configuração';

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
      one: '$count fonte',
    );
    return 'Tem $_temp0 para isto, mas só as fixadas são pesquisadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fixe uma ou desative \"Incluir apenas fontes fixadas\" em Definições > Fontes.';

  @override
  String get global_search_all_nsfw =>
      'Todas as fontes para isto estão marcadas como NSFW e estão ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Ative as fontes NSFW em Definições > Fontes para as pesquisar.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'Nenhum título relacionado encontrado para esta obra.';

  @override
  String get related_in_order => 'Por ordem';

  @override
  String get related_same_story => 'A mesma história';

  @override
  String get related_if_you_like => 'Se gosta deste';

  @override
  String get related_you_are_here => 'Está aqui';

  @override
  String get related_in_your_library => 'na sua biblioteca';

  @override
  String get related_seen => 'visto';

  @override
  String get related_read => 'lido';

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
      other: '$count lidos',
      one: '$count lido',
    );
    return '$_temp0';
  }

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
  String get auto_library_update_wifi_only => 'Apenas com Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'As atualizações automáticas e as verificações em segundo plano aguardam por Wi-Fi';

  @override
  String get library_update_restrictions => 'Ignorar ao atualizar';

  @override
  String get library_update_skip_ended =>
      'Terminadas, com todos os episódios ou capítulos aqui';

  @override
  String get library_update_skip_unread => 'Séries com capítulos não lidos';

  @override
  String get library_update_skip_not_started => 'Séries não iniciadas';

  @override
  String get library_update_restrictions_subtitle =>
      'Aplica-se a todas as atualizações da biblioteca. As categorias definidas para ignorar atualizações também ficam de fora quando se atualiza a biblioteca inteira. Um título terminado continua a ser verificado uma vez por mês.';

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
  String get speed_slider => 'Controlo da velocidade';

  @override
  String get speed_step => 'Passo';

  @override
  String get speed_slowest => 'Mais lenta';

  @override
  String get speed_fastest => 'Mais rápida';

  @override
  String get player_sleep => 'Temporizador';

  @override
  String sound_chapter_of(int current, int total) {
    return 'capítulo $current de $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Faltam $left de $total';
  }

  @override
  String get sound_text_add => 'Adicionar o texto';

  @override
  String get sound_text_none => 'Ainda não há texto';

  @override
  String get sound_text_none_hint =>
      'Um ficheiro de legendas com o mesmo nome junto ao áudio é usado automaticamente.';

  @override
  String get sound_text_back => 'Voltar à voz';

  @override
  String get sound_text_bad => 'Não foi encontrado texto nesse ficheiro';

  @override
  String get sound_text_show => 'Mostrar o texto';

  @override
  String get sound_text_cover => 'Mostrar a capa';

  @override
  String get sound_text_replace => 'Substituir o texto';

  @override
  String get sound_text_remove => 'Remover o texto';

  @override
  String get sound_from_files => 'Dos Ficheiros';

  @override
  String get sound_listen_elsewhere =>
      'Um iPhone ou Mac com a versão 26 ou posterior pode ouvir com um EPUB ou TXT do livro.';

  @override
  String get sound_listen_download => 'Transfira primeiro o áudio para o ouvir';

  @override
  String get sound_listening_this => 'A ouvir este capítulo';

  @override
  String sound_listening(int percent) {
    return 'A ouvir · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'A preparar o idioma · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% ouvido';
  }

  @override
  String get sound_listen_go_on => 'Continuar a ouvir';

  @override
  String get sound_listen_stop => 'Parar de ouvir';

  @override
  String get sound_listen_no_match =>
      'As palavras do livro não foram encontradas neste áudio';

  @override
  String get sound_listen_system => 'Este dispositivo não consegue ouvir';

  @override
  String get sound_listen_language =>
      'Este dispositivo não consegue ouvir no idioma do livro';

  @override
  String get sound_listen_model_failed => 'Não foi possível obter o idioma';

  @override
  String get sound_listen_sound => 'Não foi possível ler o som deste ficheiro';

  @override
  String get sound_listen_book_bad => 'Não foi possível ler esse livro';

  @override
  String get sound_listen_no_books =>
      'Não há livros EPUB ou TXT na biblioteca nem na pasta local';

  @override
  String get background_listening => 'A ouvir um livro';

  @override
  String get sound_position => 'Posição';

  @override
  String sound_left_in_book(String time) {
    return 'Faltam $time no livro';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Faltam $time neste ficheiro';
  }

  @override
  String get more_settings => 'Mais definições';

  @override
  String get player_skip => 'Saltar';

  @override
  String get player_full => 'Ecrã inteiro';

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
  String get clear_logs => 'Limpar registos';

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
  String get continue_watching => 'Continuar a ver';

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
  String get genre_rows => 'Fileiras por género';

  @override
  String get share_backup_file => 'Partilhar backup do Tabiyomi';

  @override
  String get close => 'Fechar';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para contornar o Cloudflare';

  @override
  String get custom_doh_url => 'URL de DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Um endereço https de um servidor DNS-over-HTTPS, como https://example.com/dns-query';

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
  String get mark_previous_as_seen => 'Marcar anteriores como vistos';

  @override
  String get mark_all_as_seen => 'Marcar tudo como visto';

  @override
  String get marked_as_unread => 'Marcado como não lido';

  @override
  String get marked_as_seen => 'Marcado como visto';

  @override
  String get marked_as_unseen => 'Marcado como não visto';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como vistos',
      one: '$count título marcado como visto',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como não vistos',
      one: '$count título marcado como não visto',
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
  String get unpin => 'Desafixar';

  @override
  String get go_forward => 'Avançar';

  @override
  String get invert_selection => 'Inverter seleção';

  @override
  String get select_between => 'Selecionar entre';

  @override
  String get show_password => 'Mostrar palavra-passe';

  @override
  String get hide_password => 'Ocultar palavra-passe';

  @override
  String get always_on_top => 'Sempre no topo';

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Ativar som';

  @override
  String get exit_fullscreen => 'Sair do ecrã inteiro';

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
  String get skip_updates => 'Saltar ao atualizar a biblioteca';

  @override
  String get show_repository => 'Mostrar repositório';

  @override
  String get hide_repository => 'Ocultar repositório';

  @override
  String get repository_not_answering => 'sem resposta';

  @override
  String get repositories_note =>
      'Basta um endereço: tudo o que tiver para manga, anime e novels aparece em Navegar';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações',
      one: '$count atualização',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get set_as_default => 'Definir como padrão';

  @override
  String get change_display_mode => 'Mudar modo de exibição';

  @override
  String get activity => 'Atividade';

  @override
  String get continue_reading => 'Continuar';

  @override
  String get show_continue_shelf => 'Mostrar o que está a ler';

  @override
  String get show_active_filters => 'Mostrar filtros ativos';

  @override
  String get excluded => 'Excluído';

  @override
  String get remove_filter => 'Remover filtro';

  @override
  String get current_chapter => 'Capítulo atual';

  @override
  String get current_episode => 'Episódio atual';

  @override
  String get series => 'Séries';

  @override
  String get chapters_read => 'Capítulos lidos';

  @override
  String get read_or_seen => 'Lidos ou vistos';

  @override
  String get time_spent => 'Tempo gasto';

  @override
  String get search_settings => 'Pesquisar definições';

  @override
  String get settings_changed_lately => 'Alteradas há pouco';

  @override
  String reading_mode_for(String name) {
    return 'Modo de leitura para $name';
  }

  @override
  String get use_default => 'Usar o padrão';

  @override
  String default_manga_is(String name) {
    return 'Predefinição para manga: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Predefinição para tiras longas: $name';
  }

  @override
  String get set_default_manga => 'Predefinir para manga';

  @override
  String get set_default_strip => 'Predefinir para tiras longas';

  @override
  String get is_default_manga => 'Esta é a predefinição para manga';

  @override
  String get is_default_strip => 'Esta é a predefinição para tiras longas';

  @override
  String get reading_mode_manga => 'Modo de leitura para manga';

  @override
  String get reading_mode_strips => 'Modo de leitura para tiras longas';

  @override
  String get reading_mode_strips_info =>
      'Para webtoons, manhwa e outros com páginas muito altas';

  @override
  String get page_options => 'Opções da página';

  @override
  String get page_layout => 'Layout da página e zoom';

  @override
  String get all_reader_settings => 'Todas as definições do leitor';

  @override
  String get undo => 'Desfazer';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removidos do histórico',
      one: 'Removido do histórico',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Ver';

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
  String get gesture_long_press_speed => 'Mantenha premido para acelerar';

  @override
  String get tap_to_continue => 'Toque em qualquer lugar para continuar';

  @override
  String get empty_library_hint =>
      'Encontre um título em Explorar e adicione à sua biblioteca.';

  @override
  String get resume_all_downloads => 'Retomar todos os downloads';

  @override
  String get download_failed => 'Falhou';

  @override
  String get download_subtitles_missing => 'Legendas não obtidas';

  @override
  String get download_danmaku_missing => 'Danmaku não obtido';

  @override
  String get download_extras_missing => 'Legendas e danmaku não obtidos';

  @override
  String get download_all => 'Transferir tudo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila',
      one: '$count capítulo na fila',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios na fila',
      one: '$count episódio na fila',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    return '$chapters de $_temp0 na fila';
  }

  @override
  String n_selected(int count) {
    return 'Selecionados: $count';
  }

  @override
  String get settings_appearance_summary => 'Tema, paleta, navegação, fonte';

  @override
  String get settings_novel_reader_summary =>
      'Tipo de letra, controlos, voz alta, pesquisa';

  @override
  String get learning => 'Aprendizagem';

  @override
  String get settings_learning_summary => 'Palavras em vídeos, manga e livros';

  @override
  String get learning_videos => 'Vídeos';

  @override
  String get learning_tap_word => 'Tocar numa palavra';

  @override
  String get learning_tap_word_info =>
      'Numa legenda; o vídeo espera entretanto';

  @override
  String get learning_line_buttons => 'Botões de fala';

  @override
  String get learning_line_buttons_info =>
      'Fala anterior, repetir e seguinte, na barra';

  @override
  String get learning_hidden_line => 'Fala oculta';

  @override
  String get learning_hidden_line_info => 'Tapada até a manter premida';

  @override
  String get learning_second_subtitle => 'Segunda legenda';

  @override
  String get learning_plain_subtitles => 'Retirar nomes e [sons]';

  @override
  String get learning_hold_bubble => 'Manter premido um balão';

  @override
  String get learning_hold_bubble_info => 'Lê as palavras e abre o cartão';

  @override
  String get learning_hold_bubble_google =>
      'O Google Lens lê as palavras, por isso recebe a página';

  @override
  String get learning_picture_reader => 'As palavras são lidas por';

  @override
  String get learning_picture_reader_info =>
      'A imagem é enviada ao Google Lens';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Este iPhone',
      'ipad': 'Este iPad',
      'computer': 'Este computador',
      'other': 'Este dispositivo',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Livros';

  @override
  String get learning_hard_words => 'Significado sobre as palavras difíceis';

  @override
  String get learning_hard_words_info =>
      'Para palavras inglesas mais raras do que as que conhece';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Além das $countString palavras mais comuns';
  }

  @override
  String get learning_story => 'Quem é, a história até aqui';

  @override
  String get learning_story_info => 'Pergunta à sua IA, só até à sua página';

  @override
  String get learning_words => 'Palavras';

  @override
  String get settings_player_summary => 'Reprodução, legendas, áudio, Danmaku';

  @override
  String get settings_downloads_summary =>
      'Local, pastas locais, armazenamento';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu e mais';

  @override
  String get settings_browse_summary => 'Extensões, repositórios, rede';

  @override
  String get settings_security_summary => 'Bloqueio da aplicação, ecrã seguro';

  @override
  String get settings_about_summary =>
      'Versão, atualizações, relatórios de erro';

  @override
  String minutes_left(int minutes) {
    return '≈ faltam $minutes min';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Ainda não carregados: $names. Abra um título para o carregar.';
  }

  @override
  String get group_playback => 'Reprodução';

  @override
  String get group_subtitles => 'Legendas';

  @override
  String get group_screen => 'Ecrã';

  @override
  String get aniskip => 'AniSkip';

  @override
  String seconds_short(num n) {
    return '$n s';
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Remover $n títulos e seus históricos? Não dá para desfazer.',
      one: 'Remover $n título e seu histórico? Não dá para desfazer.',
    );
    return '$_temp0';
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
  String get update_write_failed => 'Não foi possível gravar o ficheiro APK.';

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
      'A página da versão abre no navegador: transfira aí o ficheiro .ipa e depois assine-o e instale-o.';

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
      other: '$count títulos não puderam ser atualizados',
      one: '$count título não pôde ser atualizado',
    );
    return '$_temp0';
  }

  @override
  String get sort_ascending => 'Crescente';

  @override
  String get sort_descending => 'Decrescente';

  @override
  String get not_downloaded => 'Não transferido';

  @override
  String n_tracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos acompanhados',
      one: '$count título acompanhado',
      zero: 'Nada acompanhado ainda',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Nenhum tracker conectado';

  @override
  String get no_tracker_connected_message =>
      'Veja aqui as suas listas do AniList, MyAnimeList ou Kitsu.';

  @override
  String get edit_metadata => 'Editar metadados';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '$count fonte',
      zero: 'Sem fontes',
    );
    return '$_temp0';
  }

  @override
  String get tv_player_beta_subtitle =>
      'Ligado: o player feito para o comando da TV. Desligado: o player original.';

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
      'Um início de anime em fileiras (continuar, novos episódios, categorias) em vez da grelha';

  @override
  String get cloudflare_bypass_proxy_hint =>
      'Endereço opcional do FlareSolverr ou Byparr';

  @override
  String get cloudflare_bypass_proxy_message =>
      'Um endpoint do FlareSolverr ou Byparr. Deixe vazio para desligar.';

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
  String get reader_orientation => 'Orientação do ecrã';

  @override
  String get orientation_free => 'Seguir o dispositivo';

  @override
  String get orientation_portrait => 'Retrato';

  @override
  String get orientation_landscape => 'Paisagem';

  @override
  String get screen_brightness => 'Brilho do ecrã';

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
    return 'Saltar a abertura ($n s)';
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
  String get autoplay_next_file =>
      'Reproduzir o próximo ficheiro automaticamente';

  @override
  String get autoplay_next_file_info => 'Nos audiolivros';

  @override
  String get next_file => 'Próximo ficheiro';

  @override
  String get previous_file => 'Ficheiro anterior';

  @override
  String next_file_in(int seconds) {
    return 'Próximo ficheiro em $seconds s';
  }

  @override
  String get stay_on_this_file => 'Ficar neste ficheiro';

  @override
  String get sleep_file_end => 'Fim do ficheiro';

  @override
  String get file_ended_early => 'O ficheiro terminou antes do tempo';

  @override
  String get audio_track => 'Faixa de áudio';

  @override
  String track_number(int number) {
    return 'Faixa $number';
  }

  @override
  String skip_time(String time) {
    return 'Saltar $time';
  }

  @override
  String get back_and_forward => 'Recuar e avançar';

  @override
  String cast_unplayable_file(String device) {
    return '$device não conseguiu reproduzir este ficheiro';
  }

  @override
  String cast_play_on(String device) {
    return 'Reproduzir em $device';
  }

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
  String get code_executing => 'A executar…';

  @override
  String get code_no_result => 'Ainda sem resultado';

  @override
  String get code_no_result_message =>
      'Execute uma função para ver o que ela retorna.';

  @override
  String get code_console => 'Console';

  @override
  String get code_no_logs => 'Ainda sem registos';

  @override
  String get tv_empty_anime_library => 'A sua biblioteca de anime está vazia';

  @override
  String get tv_empty_anime_library_hint =>
      'Adicione anime em Navegar para preencher o início';

  @override
  String get browse_anime => 'Explorar anime';

  @override
  String get no_episodes_yet => 'Ainda sem episódios';

  @override
  String get filler => 'Filler';

  @override
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Obsoleta';

  @override
  String get group_reading => 'Leitura';

  @override
  String get group_reading_watching => 'Leitura e exibição';

  @override
  String get novel_reader => 'Leitor de novels';

  @override
  String get all_languages => 'Todos os idiomas';

  @override
  String get read_count => 'Lidos';

  @override
  String get watched_count => 'Vistos';

  @override
  String get heard_count => 'Ouvido';

  @override
  String get unheard => 'Não ouvido';

  @override
  String get source_code_error_title => 'O código desta fonte não rodou';

  @override
  String source_code_error_failed(String what) {
    return '$what falhou: o ecrã usou um valor reserva para continuar';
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
  String get shortcut_press_key => 'Prima uma tecla para substituir as atuais…';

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
  String get track_change_match => 'Ligar outra entrada';

  @override
  String get track_remove => 'Deixar de acompanhar aqui';

  @override
  String get track_remove_local_msg =>
      'O estado, o progresso, a pontuação e as datas serão eliminados deste dispositivo';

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
  String device_sync_host_elsewhere(String taken, String port) {
    return 'A porta $taken está em uso, por isso o anfitrião escuta na $port por agora. Os dispositivos emparelhados voltam a encontrá-lo quando regressar à $taken.';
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
      'Emparelhe com o dispositivo que aloja a sincronização ou com um servidor de sincronização próprio. Um dispositivo mostra o seu código QR em Adicionar um dispositivo.';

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
  String get device_sync_link_title => 'Emparelhar com este dispositivo?';

  @override
  String device_sync_link_message(String host) {
    return 'A sua biblioteca, o histórico e as definições serão partilhados com $host. Emparelhe apenas com um dispositivo seu.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'A sincronização não funciona desde $date';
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
    return '$chapter, lido';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, visto';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, a seguir: $next';
  }

  @override
  String n_new(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos',
      one: '$count novo',
    );
    return '$_temp0';
  }

  @override
  String next_named(String name) {
    return 'a seguir: $name';
  }

  @override
  String get upcoming => 'Em breve';

  @override
  String get tomorrow => 'Amanhã';

  @override
  String get upcoming_episode => 'Episódio novo';

  @override
  String get upcoming_chapter => 'Capítulo novo';

  @override
  String release_out_not_at(String source) {
    return 'Já saiu, ainda não está em $source';
  }

  @override
  String get release_looking => 'A procurar…';

  @override
  String get release_not_there => 'Ainda não está lá';

  @override
  String get release_there => 'Está lá';

  @override
  String get release_other_sources => 'Outras fontes';

  @override
  String get release_no_other_source => 'Nenhuma outra fonte tem';

  @override
  String get nothing_upcoming => 'Ainda não há nada previsto';

  @override
  String get nothing_that_day => 'Nada neste dia';

  @override
  String get show_all_days => 'Mostrar todos os dias';

  @override
  String get no_fixed_day => 'Sem dia fixo';

  @override
  String get no_dates_known => 'Ainda não há datas conhecidas';

  @override
  String get around_this_day => 'por volta deste dia';

  @override
  String last_on(String date) {
    return 'o último a $date';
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
      other: 'Aproximadamente a cada $n dias',
      one: 'Aproximadamente todos os dias',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aproximadamente a cada $n semanas',
      one: 'Aproximadamente todas as semanas',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aproximadamente a cada $n meses',
      one: 'Aproximadamente todos os meses',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Quando saem novos episódios';

  @override
  String get when_new_chapters => 'Quando saem novos capítulos';

  @override
  String get release_worked_out => 'Calculado pela aplicação';

  @override
  String release_weekly(String day) {
    return 'cada $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days às $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, segundo $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Segundo $source.';
  }

  @override
  String release_calendar(String name) {
    return 'o calendário do $name';
  }

  @override
  String release_next(String list) {
    return 'A seguir: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number a $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, estimativa a partir dos últimos $count episódios. $kept saíram no dia';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, estimativa a partir dos últimos $count capítulos. $kept saíram no dia';
  }

  @override
  String get release_chosen => 'Nos dias que eu escolher';

  @override
  String get release_none => 'Não vai sair mais nada';

  @override
  String get release_none_info =>
      'Sai de «Em breve» e já não se procuram novidades';

  @override
  String get release_time => 'Hora';

  @override
  String get release_any_time => 'A qualquer hora';

  @override
  String get release_how_often => 'Frequência';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n semanas',
      one: 'Todas as semanas',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'A cada $n semanas: $day';
  }

  @override
  String release_every_month(int n) {
    return 'Todos os meses no dia $n';
  }

  @override
  String release_about(String time) {
    return 'aprox. $time';
  }

  @override
  String get release_seems_over => 'Não se espera mais nada';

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
  String get device_sync_closed =>
      'O anfitrião não está a aceitar novos dispositivos. Mostre um novo código QR no anfitrião e tente novamente.';

  @override
  String get device_sync_closed_by_codes =>
      'O emparelhamento foi fechado após cinco códigos errados.';

  @override
  String get device_sync_code_expired => 'Este código expirou.';

  @override
  String get device_sync_new_code => 'Novo código';

  @override
  String get device_sync_unreachable =>
      'Não foi possível contactar o anfitrião. Os dois dispositivos têm de estar na mesma rede.';

  @override
  String get device_sync_invite_info =>
      'No outro dispositivo, abra Definições → Backup e sincronização → Sincronizar → Emparelhar com um dispositivo ou servidor e leia este código, ou cole a ligação. Funciona uma vez, durante 5 minutos.';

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
  String get stop_syncing => 'Parar de sincronizar';

  @override
  String get device_sync_stop_host_title => 'Parar de alojar?';

  @override
  String get stop_hosting => 'Parar de alojar';

  @override
  String get device_sync_stop_host_message =>
      'Os seus outros dispositivos não conseguem sincronizar até que volte a estar ativo. O que o anfitrião guardou fica neste dispositivo.';

  @override
  String get device_sync_scan_hint =>
      'Aponte a câmara para o código QR do anfitrião';

  @override
  String get device_sync_no_camera => 'Não é possível usar a câmara aqui';

  @override
  String get device_sync_camera_off => 'O acesso à câmara está desligado';

  @override
  String sync_refused(String what) {
    return 'A sincronização foi recusada por causa de $what. Atualize o Tabiyomi e o servidor de sincronização e tente novamente.';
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
  String get missing_episodes_info =>
      'Nenhum episódio desta série tem estes números. A fonte pode não os ter, ou pode tê-los numerado de outra forma.';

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
  String get danmaku_failed =>
      'Falha ao carregar os comentários. Toque para tentar novamente.';

  @override
  String get show_danmaku => 'Mostrar danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Comentários flutuantes da fonte ou de outros sites';

  @override
  String get danmaku_outline => 'Contorno';

  @override
  String get danmaku_outline_none => 'Nenhum';

  @override
  String get danmaku_size => 'Tamanho';

  @override
  String get danmaku_area => 'Área';

  @override
  String get danmaku_density => 'Densidade';

  @override
  String get danmaku_hide_spam => 'Ocultar spam';

  @override
  String get danmaku_hide_types => 'Ocultar tipos de comentário';

  @override
  String get danmaku_scrolling => 'Deslizantes';

  @override
  String get danmaku_top => 'Superiores';

  @override
  String get danmaku_bottom => 'Inferiores';

  @override
  String get danmaku_repeats => 'Repetidos';

  @override
  String get include_danmaku => 'Incluir danmaku';

  @override
  String get downloading_file => 'A transferir o ficheiro…';

  @override
  String get file_not_downloaded =>
      'Não foi possível transferir o ficheiro. Verifique a ligação e tente novamente.';

  @override
  String book_file_missing(String folder) {
    return 'O ficheiro não está em “$folder”: foi movido, renomeado ou eliminado.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Os ficheiros não estão em “$folder”: foram movidos, renomeados ou eliminados. O seu progresso mantém-se.';
  }

  @override
  String get local_missing_badge => 'Em falta';

  @override
  String get add_new_books_to => 'Adicionar livros novos a';

  @override
  String get keep_books_downloaded_tip =>
      'Os livros no iCloud Drive podem ser removidos deste dispositivo para poupar espaço e são transferidos de novo ao abrir. Para os manter aqui, na app Ficheiros toque sem soltar na pasta e escolha Manter transferido.';

  @override
  String book_not_added(String folder) {
    return 'Não é possível aceder a “$folder”, por isso nada foi adicionado. Escolha a pasta de novo em Definições, Downloads e armazenamento.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Não está neste dispositivo: a pasta “$folder” não está configurada aqui. Adicione a pasta onde está e o livro abre.';
  }

  @override
  String get book_still_downloading =>
      'O iCloud ainda está a transferir o ficheiro. Tente novamente daqui a pouco.';

  @override
  String get local_icloud_download_failed =>
      'O iCloud não conseguiu transferir este livro. Verifique a ligação e tente novamente.';

  @override
  String book_downloading(String name, String size) {
    return 'A transferir $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'A transferir $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Os livros $format não são suportados: $message';
  }

  @override
  String get set_up_folders => 'Configurar pastas';

  @override
  String get repick_folder => 'Escolher pasta de novo';

  @override
  String book_already_there(String names) {
    return 'Já está na pasta de livros: $names';
  }

  @override
  String get import_volumes_title => 'Volumes de um só título?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Estes $count ficheiros parecem volumes de “$name”. Adicione-os como um só título ou mantenha-os como livros separados.';
  }

  @override
  String get import_volumes_one => 'Um só título';

  @override
  String get import_volumes_separate => 'Livros separados';

  @override
  String delete_local_files_msg(String files) {
    return '$files é eliminado da respetiva pasta. Desaparece em todos os dispositivos que partilham a pasta e não é possível anular.';
  }

  @override
  String get added_to_library => 'Adicionado à biblioteca';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros adicionados',
      one: '$count livro adicionado',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'A adicionar $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'Não foi possível abrir $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'No seletor, entre na pasta que pretende e toque em Abrir';

  @override
  String get folders_unavailable =>
      'Nesta instalação não é possível escolher pastas';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'O seu serviço de assinatura assinou o Tabiyomi como $signed, mas o ID da própria aplicação é $bundle. O iOS só deixa uma aplicação abrir pastas e ficheiros no local quando os dois coincidem, por isso aqui não é possível escolher pastas e abrir um livro da app Ficheiros com o Tabiyomi falha. Em alternativa, coloque os livros na pasta do próprio Tabiyomi (Ficheiros › No meu iPhone › Tabiyomi › local), que ele lê sozinho, ou adicione-os com Importar.';
  }

  @override
  String get show_in_files => 'Mostrar em Ficheiros';

  @override
  String get remove_from_library => 'Remover da biblioteca';

  @override
  String get delete_file_everywhere => 'Eliminar ficheiro em todo o lado';

  @override
  String local_files_not_deleted(String titles) {
    return 'Não foi possível eliminar alguns ficheiros, por isso estes ficam na biblioteca: $titles';
  }

  @override
  String get keep_on_this_device => 'Manter neste dispositivo';

  @override
  String get also_delete_downloads =>
      'Eliminar também os ficheiros transferidos';

  @override
  String get backup_restored => 'Backup restaurado';

  @override
  String get app_lock_turned_off_no_passcode =>
      'O bloqueio da aplicação está desativado: este dispositivo já não tem código nem biometria para o desbloquear.';

  @override
  String get photos_access_denied =>
      'O Tabiyomi não pode adicionar a Fotografias. Permita-o em Definições > Privacidade e segurança > Fotografias.';

  @override
  String get picture_not_saved => 'Não foi possível guardar a imagem';

  @override
  String get picture_not_available => 'A imagem ainda não carregou';

  @override
  String get downloads_stay_where_they_are =>
      'Os downloads já feitos ficam na pasta onde estão. A aplicação continua a encontrá-los e eliminá-los lá enquanto a pasta existir. Os novos vão para a pasta nova.';

  @override
  String get mark_previous_as_read => 'Marcar anteriores como lidos';

  @override
  String get already_downloaded_or_queued => 'Já transferido ou na fila';

  @override
  String get no_unread_to_download => 'Nada por ler para transferir';

  @override
  String get no_unwatched_to_download => 'Nada por ver para transferir';

  @override
  String get no_chapters => 'Sem capítulos';

  @override
  String get no_episodes => 'Sem episódios';

  @override
  String get no_chapters_match_filters => 'Nada corresponde aos filtros';

  @override
  String get clear_filters => 'Limpar filtros';

  @override
  String get pull_to_refresh_chapters =>
      'Puxe para baixo para voltar a consultar a fonte.';

  @override
  String get device_sync_invite_failed =>
      'Não foi possível abrir o emparelhamento. Confirme que este dispositivo é o anfitrião e tente novamente.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Não foi possível atualizar $tracker. É reenviado quando a aplicação abrir ou a rede voltar.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progresso ainda não enviado: é reenviado quando a aplicação abrir ou a rede voltar';

  @override
  String tracker_login_failed(String tracker) {
    return 'Não foi possível iniciar sessão em $tracker. Tente novamente.';
  }

  @override
  String get shelf_search_results => 'Resultados da pesquisa';

  @override
  String get shelf_continue_watching_series => 'Continuar a ver séries';

  @override
  String get shelf_continue_watching_movies => 'Continuar a ver filmes';

  @override
  String get shelf_watchlist_series => 'Séries para ver';

  @override
  String get shelf_watchlist_movies => 'Filmes para ver';

  @override
  String get shelf_trending_series => 'Séries em alta';

  @override
  String get shelf_trending_movies => 'Filmes em alta';

  @override
  String get shelf_popular_series => 'Séries populares';

  @override
  String get shelf_popular_movies => 'Filmes populares';

  @override
  String get shelf_top_series => 'Melhores séries de sempre';

  @override
  String get shelf_top_movies => 'Melhores filmes de sempre';

  @override
  String get shelf_airing_series => 'Séries em exibição';

  @override
  String get shelf_airing_anime => 'Anime em exibição';

  @override
  String get shelf_popular_anime => 'Anime popular';

  @override
  String get shelf_upcoming_anime => 'Anime a estrear';

  @override
  String get shelf_latest_anime => 'Anime mais recente';

  @override
  String get shelf_best_rated_anime => 'Anime mais bem avaliado';

  @override
  String get shelf_trending_anime => 'Anime em alta';

  @override
  String get shelf_continue_reading => 'Continuar a ler';

  @override
  String get shelf_popular_manga => 'Manga popular';

  @override
  String get shelf_top_manga => 'Melhores manga';

  @override
  String get shelf_top_manhwa => 'Melhores manhwa';

  @override
  String get shelf_top_manhua => 'Melhores manhua';

  @override
  String get shelf_upcoming_manga => 'Manga a estrear';

  @override
  String get shelf_trending_manga => 'Manga em alta';

  @override
  String get shelf_latest_manga => 'Manga mais recente';

  @override
  String get shelf_best_rated_manga => 'Manga mais bem avaliado';

  @override
  String get shelf_trending_novels => 'Novels em alta';

  @override
  String get shelf_popular_novels => 'Novels populares';

  @override
  String get shelf_best_rated => 'Mais bem avaliadas';

  @override
  String get shelf_most_read => 'Mais lidas';

  @override
  String repositories_not_read(String names) {
    return 'Não foi possível ler: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Extensões atualizadas: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Não foi possível atualizar: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Puxe para baixo para ler os repositórios de novo.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Lê os repositórios ao abrir a aplicação. Puxe para baixo no separador Extensões para os ler agora.';

  @override
  String get android_proxy_description =>
      'Opcional: o endereço de um dispositivo com o M-Extension-Server, para aí executar extensões do Mihon.';

  @override
  String get delete_cookies_message =>
      'Isto termina a sua sessão no site desta fonte dentro da aplicação.';

  @override
  String get uninstall_extension_detail =>
      'As definições e sessões da extensão são removidas. Os títulos na biblioteca mantêm-se.';

  @override
  String get needs_page_tap_zones =>
      'Ative “Tocar nos lados para virar a página” para usar isto.';

  @override
  String get auto_library_update_when =>
      'Procura capítulos novos na biblioteca quando a aplicação abre ou regressa, depois de passado este tempo. Nunca corre com a aplicação fechada.';

  @override
  String get user_agent_reset_hint => 'Deixe vazio para voltar à predefinição.';

  @override
  String get paused => 'Em pausa';

  @override
  String get queued => 'Na fila';

  @override
  String get download_empty_chapter => 'A fonte enviou um capítulo vazio';

  @override
  String get drag_to_reorder => 'Arraste para reordenar';

  @override
  String get bar_mark_read => 'Lido';

  @override
  String get bar_mark_unread => 'Não lido';

  @override
  String get bar_mark_seen => 'Visto';

  @override
  String get bar_mark_unseen => 'Não visto';

  @override
  String get bar_mark_previous => 'Anteriores';

  @override
  String get bar_unbookmark => 'Desmarcar';

  @override
  String get bar_buttons_title => 'Botões da barra';

  @override
  String get bar_buttons_help =>
      'Arraste para mudar a ordem. O que estiver desativado fica em ⋮, no topo.';

  @override
  String get bar_buttons_help_player =>
      'Arraste para mudar a ordem. O que estiver desativado fica nas definições.';

  @override
  String get bar_buttons_help_remote =>
      'Use as setas para mudar a ordem. O que estiver desativado fica em ⋮, no topo.';

  @override
  String get bar_names => 'Nomes por baixo dos botões';

  @override
  String get bar_names_info => 'Nos leitores e no player';

  @override
  String get bar_always_there => 'sempre visível';

  @override
  String get bar_pages => 'Páginas';

  @override
  String get bar_mode => 'Modo';

  @override
  String get bar_crop => 'Cortar';

  @override
  String get bar_double => 'Dupla';

  @override
  String get bar_save_page => 'Guardar a página';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Ler de $group';
  }

  @override
  String get reader_read_copy => 'Ler a outra cópia';

  @override
  String get delete_all_downloads => 'Eliminar todos os downloads';

  @override
  String get delete_all_downloads_message =>
      'Todos os capítulos e episódios transferidos são eliminados deste dispositivo e a fila de download é esvaziada. Os títulos ficam na biblioteca.';

  @override
  String get downloads_deleted => 'Downloads eliminados';

  @override
  String get local_folders_read => 'Pastas locais lidas de novo';

  @override
  String local_folder_overlap(String name) {
    return 'Sobrepõe-se a $name, que já foi adicionada.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Acesso a $name restabelecido.';
  }

  @override
  String get local_folder_cant_reach => 'Inacessível';

  @override
  String get local_folder_access_lost => 'Acesso perdido';

  @override
  String get local_folder_repick => 'Escolher de novo';

  @override
  String get local_folder_change_location => 'Mudar local';

  @override
  String get remove_local_folder => 'Remover pasta';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ficam ocultos',
      one: '$count título fica oculto',
      zero: 'Nenhum título fica oculto',
    );
    return 'Os ficheiros ficam onde estão. $_temp0 até a pasta voltar a ser adicionada.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Todas';

  @override
  String get local_empty_no_folder => 'Ainda não há pastas';

  @override
  String get local_empty_no_folder_msg =>
      'Adicione uma pasta com os seus livros, manga ou anime, ou abra um ficheiro a partir de Ficheiros.';

  @override
  String get local_empty_no_titles => 'Nada encontrado nas pastas';

  @override
  String get local_formats_novel =>
      'Os livros são lidos de ficheiros EPUB, MOBI, AZW3, FB2 e TXT: um só ou uma pasta por título.';

  @override
  String get local_formats_novel_no_web =>
      'Os livros são lidos de ficheiros EPUB e TXT: um só ou uma pasta por título. MOBI, AZW3 e FB2 não são suportados.';

  @override
  String get local_formats_manga =>
      'Cada título é uma pasta de capítulos: pastas de imagens ou ficheiros CBZ, ZIP, CBT e TAR. As imagens são JPG, PNG e WebP.';

  @override
  String get local_formats_anime =>
      'Cada título é uma pasta de ficheiros de vídeo (MP4, MKV, MOV, AVI, FLV, WMV ou MPEG) ou de áudio. Um audiolivro num só ficheiro (M4B, MP3, M4A, AAC, OGG, Opus ou FLAC) também pode estar sozinho.';

  @override
  String get local_book_in_icloud =>
      'Este livro ainda está no iCloud e não está neste dispositivo.';

  @override
  String get local_book_in_icloud_short => 'No iCloud';

  @override
  String get local_book_cant_read => 'Ilegível';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Não foi possível ler $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders pastas',
      one: '$folders pasta',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String get local_source_empty => 'Ainda nada encontrado';

  @override
  String get local_title_gone => 'Esse título já não está nas suas pastas.';

  @override
  String local_folder_name_used(String name) {
    return 'Já existe uma pasta chamada $name.';
  }

  @override
  String get local_folder_name_invalid => 'Um nome não pode conter / nem \\';

  @override
  String get details => 'Detalhes';

  @override
  String get sync_pair_again =>
      'O anfitrião já não conhece este dispositivo. Emparelhe-o de novo com o anfitrião em Definições > Backup e sincronização.';

  @override
  String get book_copy => 'Copiar';

  @override
  String get book_highlight => 'Destacar';

  @override
  String get book_note => 'Nota';

  @override
  String get book_go_to_note => 'Ir para a nota';

  @override
  String get book_copied => 'Copiado';

  @override
  String get book_lookup_copy_text => 'Copiar o texto selecionado';

  @override
  String book_cannot_open(String message) {
    return 'Não é possível abrir este livro: $message';
  }

  @override
  String get book_cannot_open_now =>
      'Não é possível abrir este livro neste momento.';

  @override
  String get book_format_not_supported =>
      'O leitor deste dispositivo só abre livros EPUB e TXT. Converta este livro para EPUB para o ler aqui.';

  @override
  String get book_back => 'Voltar';

  @override
  String book_back_to_page(String page) {
    return 'Voltar à página $page';
  }

  @override
  String get book_back_to_timer =>
      'Voltar ao ponto onde o temporizador começou';

  @override
  String get bar_listen => 'Ouvir';

  @override
  String get bar_rotate => 'Rodar';

  @override
  String get bar_scroll => 'Deslizar';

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
  String get book_highlights => 'Destaques';

  @override
  String get book_look => 'Temas e definições';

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
    return 'Faltam $count min no capítulo';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count páginas no capítulo',
      one: 'Falta $count página no capítulo',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'Faltam $time no livro';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Mostrar outro progresso';

  @override
  String get book_highlight_deleted => 'Destaque eliminado';

  @override
  String get book_bookmark_removed => 'Marcador removido';

  @override
  String get book_incognito_not_saved =>
      'Incógnito: os destaques e as notas não são guardados.';

  @override
  String get book_underline => 'Sublinhar';

  @override
  String get book_color_yellow => 'Amarelo';

  @override
  String get book_color_green => 'Verde';

  @override
  String get book_color_blue => 'Azul';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Roxo';

  @override
  String get book_search_previous => 'Resultado anterior';

  @override
  String get book_search_next => 'Resultado seguinte';

  @override
  String book_search_position(int current, int total) {
    return '$current de $total';
  }

  @override
  String get book_settings_reset => 'Definições repostas';

  @override
  String get vocabulary_no_match => 'Nenhuma palavra guardada corresponde';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras eliminadas',
      one: 'Palavra eliminada',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exportar';

  @override
  String get book_no_bookmarks =>
      'Ainda não há marcadores. Toque no marcador no topo para marcar uma página.';

  @override
  String get book_no_highlights =>
      'Ainda não há destaques. Selecione texto para o destacar ou adicionar uma nota.';

  @override
  String get book_search_hint => 'Pesquisar neste livro';

  @override
  String book_go_to_page(String page) {
    return 'Ir para a página $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Ir para o capítulo $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '$count resultado',
      zero: 'Sem resultados',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Dicionário do iOS';

  @override
  String get book_translate_into => 'Traduzir para';

  @override
  String get book_second_language => 'Segundo idioma';

  @override
  String book_second_language_for(String language) {
    return 'Para texto já em $language';
  }

  @override
  String get book_lookup => 'Procurar';

  @override
  String get book_device_language => 'Idioma do dispositivo';

  @override
  String get book_lookup_speak => 'Pronunciar';

  @override
  String get book_lookup_save => 'Guardar no Vocabulário';

  @override
  String get book_lookup_saved => 'Guardada no Vocabulário';

  @override
  String get book_lookup_known => 'Já guardada';

  @override
  String get book_lookup_saved_empty => 'Guardada sem significado';

  @override
  String get book_lookup_removed => 'Removida do Vocabulário';

  @override
  String get book_lookup_try_part => 'Procurar só uma parte:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Traduzir $languages exige um download único; depois funciona offline.';
  }

  @override
  String get book_lookup_download => 'Transferir';

  @override
  String book_lookup_downloading(String languages) {
    return 'A preparar $languages para traduzir neste dispositivo';
  }

  @override
  String book_lookup_same(String language) {
    return 'Isto já está em $language. Escolha um segundo idioma para o qual traduzir.';
  }

  @override
  String get book_lookup_search_languages => 'Pesquisar idiomas';

  @override
  String get book_lookup_on_device => 'Neste dispositivo';

  @override
  String get book_lookup_recent => 'Recentes';

  @override
  String get book_lookup_all => 'Todos os idiomas';

  @override
  String get book_chapter_slow =>
      'Este capítulo está a demorar demasiado a carregar.';

  @override
  String get book_lookup_instant => 'Abrir logo o cartão da palavra premida';

  @override
  String get book_lookup_edge => 'Posição do cartão';

  @override
  String get book_lookup_auto => 'Auto';

  @override
  String get book_lookup_top => 'Em cima';

  @override
  String get book_lookup_bottom => 'Em baixo';

  @override
  String get book_lookup_to_top => 'Mover o cartão para cima';

  @override
  String get book_lookup_to_bottom => 'Mover o cartão para baixo';

  @override
  String get book_lookup_in_sentence => 'Nesta frase';

  @override
  String get book_lookup_ask_meaning => 'Perguntar à IA o que significa aqui';

  @override
  String get book_lookup_find => 'Pesquisar neste livro';

  @override
  String get book_lookup_remove => 'Remover do Vocabulário';

  @override
  String get book_translate => 'Traduzir';

  @override
  String get book_dictionary => 'Dicionário';

  @override
  String get book_translator => 'Tradutor';

  @override
  String get book_lookup_translation => 'Tradução';

  @override
  String get book_lookup_back => 'Voltar';

  @override
  String get book_pronunciation => 'Pronúncia';

  @override
  String book_lookup_similar(String words) {
    return 'Semelhantes: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Nenhum dicionário tem “$word”.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Sem entrada para “$word” em $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'Não foi possível contactar $dictionary. Verifique a ligação.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary recusou o pedido.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary respondeu, mas não foi possível ler a resposta.';
  }

  @override
  String get book_offline_missing =>
      'O dicionário offline ainda não está neste dispositivo.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Procurar $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name precisa da sua chave: adicione-a em Tradutor nas definições de pesquisa.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name recusou a chave$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: demasiados pedidos ou quota esgotada$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'Não foi possível contactar $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name não respondeu a tempo.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name não consegue traduzir $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name não conseguiu traduzir isto$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Experimentar $name';
  }

  @override
  String get book_lookup_not_saved => 'Não foi possível guardar a palavra.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge Inglês–Chinês';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilingue';

  @override
  String get book_dictionary_about_bing => 'Bilingue, com exemplos';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilingue, para estudantes';

  @override
  String get book_dictionary_about_offline => 'Offline, bilingue';

  @override
  String get book_dictionary_about_cambridge => 'Para estudantes, com níveis';

  @override
  String get book_dictionary_about_oxford => 'Para estudantes';

  @override
  String get book_dictionary_about_longman => 'Para estudantes';

  @override
  String get book_dictionary_about_google => 'Definições curtas e sinónimos';

  @override
  String get book_dictionary_about_vocabulary =>
      'Explicado em palavras simples';

  @override
  String get book_dictionary_en => 'Dicionário de inglês';

  @override
  String get book_dictionary_zh => 'Dicionário de chinês';

  @override
  String get book_dictionaries => 'Dicionários';

  @override
  String get book_dictionary_other => 'Dicionário de outros idiomas';

  @override
  String get book_dictionaries_order_note =>
      'Responde o primeiro que estiver ativado. Quando não tem entrada ou não é possível contactá-lo, os outros substituem-no, por esta ordem.';

  @override
  String get book_offline_state_missing => 'Não transferido';

  @override
  String get book_lookup_card_settings => 'O cartão';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Não está em $dictionary. De $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why De $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Sem resposta de $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Todos os dicionários para esta palavra estão desativados.';

  @override
  String get book_lookup_did_you_mean => 'Quis dizer:';

  @override
  String get book_dictionary_about_apple =>
      'Da Apple, ativados nas Definições do iOS';

  @override
  String get book_dictionary_about_guifan => 'Chinês padrão, com inglês';

  @override
  String get book_dictionary_about_moedict =>
      'De Taiwan, inclui palavras antigas';

  @override
  String get book_dictionary_about_hanying => 'Bilingue';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, bilingue · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enciclopédia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratuito, muitos idiomas';

  @override
  String get book_lookup_google => 'Pesquisar no Google';

  @override
  String get book_translator_apple => 'Tradutor da Apple';

  @override
  String get book_translator_ai => 'Modelo de IA';

  @override
  String get book_translator_about_google => 'Gratuito, sem chave';

  @override
  String get book_translator_about_apple =>
      'Neste iPhone: o texto não sai dele';

  @override
  String get book_translator_about_deepl =>
      'A sua chave da API DeepL; o plano gratuito dá 500 000 caracteres por mês';

  @override
  String get book_translator_about_azure =>
      'A sua chave do Azure Translator; o nível gratuito dá 2 milhões de caracteres por mês';

  @override
  String get book_translator_about_ai =>
      'O serviço que o Perguntar à IA usa; também diz o que a palavra significa aqui';

  @override
  String get book_translator_key => 'Chave';

  @override
  String get book_translator_region => 'Região';

  @override
  String get book_translator_url => 'Endereço da API';

  @override
  String get book_translator_model => 'Modelo';

  @override
  String get book_translator_keys_stay =>
      'As chaves ficam no armazenamento seguro deste dispositivo. Não são sincronizadas e só um backup protegido por palavra-passe as pode incluir.';

  @override
  String get book_translator_show_key => 'Mostrar chave';

  @override
  String get book_translator_hide_key => 'Ocultar chave';

  @override
  String get book_translator_key_failed =>
      'Não foi possível guardar a chave neste dispositivo. Funciona até a aplicação fechar.';

  @override
  String get book_form_possessive => 'possessivo';

  @override
  String get book_form_plural => 'plural';

  @override
  String get book_form_past => 'pretérito';

  @override
  String get book_form_past_participle => 'particípio passado';

  @override
  String get book_form_ing => 'particípio presente';

  @override
  String get book_form_third => 'terceira pessoa do singular';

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
    return 'Uma forma de $base';
  }

  @override
  String get book_lookup_more => 'Mais';

  @override
  String get book_lookup_less => 'Menos';

  @override
  String get book_offline_dictionary => 'Dicionário offline';

  @override
  String book_offline_delete_msg(String size) {
    return 'Eliminar o dicionário offline? Terá de o transferir de novo para o usar ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'Não foi possível eliminar o dicionário.';

  @override
  String book_offline_download(String size) {
    return 'Transferir ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'A transferir… $percent%';
  }

  @override
  String get book_offline_failed => 'Não foi possível transferir o dicionário.';

  @override
  String get book_auto_slower => 'Mais lento';

  @override
  String get book_auto_faster => 'Mais rápido';

  @override
  String book_auto_wpm(int words) {
    return '$words ppm';
  }

  @override
  String get book_translate_paragraphs => 'Tradução sob os parágrafos';

  @override
  String get book_translate_paragraphs_about =>
      'Com o tradutor escolhido para procurar palavras';

  @override
  String get book_search_all_chapters => 'Pesquisar todos os capítulos';

  @override
  String get book_search_opened_only =>
      'Só foram pesquisados os capítulos transferidos ou já abertos; os restantes são obtidos da fonte';

  @override
  String get book_pictures => 'Imagens';

  @override
  String book_picture_number(int number) {
    return 'Imagem $number';
  }

  @override
  String get book_no_pictures => 'Este livro não tem imagens.';

  @override
  String get book_no_pictures_opened =>
      'Não há imagens nos capítulos abertos até agora.';

  @override
  String get book_pictures_all_chapters => 'Procurar em todos os capítulos';

  @override
  String get book_pictures_opened_only =>
      'Só foram vistos os capítulos já abertos; os restantes são obtidos da fonte';

  @override
  String get book_show_in_book => 'Mostrar no livro';

  @override
  String get vocabulary => 'Vocabulário';

  @override
  String get vocabulary_empty =>
      'As palavras que guardar no cartão de um livro aparecem aqui.';

  @override
  String get vocabulary_go_to_place => 'Ir para o local';

  @override
  String get vocabulary_book_gone =>
      'Esse livro já não está na sua biblioteca.';

  @override
  String get vocabulary_all_books => 'Todos os livros';

  @override
  String get vocabulary_review => 'Rever';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras hoje',
      one: '$count palavra hoje',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nada para rever';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nada para rever · próxima revisão: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Próxima revisão: $when';
  }

  @override
  String get vocabulary_when_later => 'hoje mais tarde';

  @override
  String get vocabulary_when_tomorrow => 'amanhã';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count hoje',
      one: 'Resta $count hoje',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Mostrar a resposta';

  @override
  String get review_again => 'Repetir';

  @override
  String get review_hard => 'Difícil';

  @override
  String get review_good => 'Bom';

  @override
  String get review_easy => 'Fácil';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Concluído por hoje';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras revistas',
      one: '$count palavra revista',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Mais dez';

  @override
  String get anki_add => 'Adicionar ao Anki';

  @override
  String get anki_export => 'Exportar para o Anki';

  @override
  String get anki_added => 'Adicionado ao Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count palavras novas',
      one: 'Enviar $count palavra nova',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras enviadas para o Anki',
      one: '$count palavra enviada para o Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Atualizado no Anki';

  @override
  String get anki_connect_missing =>
      'Abra o Anki com o suplemento AnkiConnect para adicionar cartões.';

  @override
  String get anki_mobile_missing =>
      'Instale o AnkiMobile para adicionar cartões.';

  @override
  String anki_failed(String error) {
    return 'O Anki não aceitou o cartão: $error';
  }

  @override
  String get anki_settings => 'Cartões do Anki';

  @override
  String get anki_button => 'Cartão com um toque';

  @override
  String get anki_button_info =>
      'Um botão no cartão da palavra adiciona-a logo ao Anki';

  @override
  String get anki_word_audio => 'Áudio da palavra';

  @override
  String get anki_picture => 'Imagem';

  @override
  String get anki_deck => 'Baralho';

  @override
  String get anki_note_type => 'Tipo de nota';

  @override
  String get anki_front_field => 'Campo da frente';

  @override
  String get anki_back_field => 'Campo do verso';

  @override
  String get anki_profile => 'Perfil do AnkiMobile (opcional)';

  @override
  String local_scan_failed(String error) {
    return 'Não foi possível ler a pasta de livros: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Não foi possível guardar a biblioteca: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count livros ainda estão no iCloud: os capítulos chegam com Wi-Fi ou quando os abrir',
      one:
          '$count livro ainda está no iCloud: os capítulos chegam com Wi-Fi ou quando o abrir',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Não foi possível ler $names: danificados ou protegidos por DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Não foi possível abrir $names: a pasta pode ter sido movida ou perdeu-se o acesso à unidade ou ao iCloud';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Não é possível abrir $names: a pasta já não está acessível. Escolha-a de novo.';
  }

  @override
  String get book_note_hint => 'Adicionar uma nota';

  @override
  String get book_finished => 'Chegou ao fim';

  @override
  String book_next(String name) {
    return 'Seguinte: $name';
  }

  @override
  String get book_theme_auto => 'Auto';

  @override
  String get book_theme_white => 'Branco';

  @override
  String get book_theme_paper => 'Papel';

  @override
  String get book_theme_calm => 'Calmo';

  @override
  String get book_theme_focus => 'Foco';

  @override
  String get book_theme_quiet => 'Suave';

  @override
  String get book_theme_night => 'Noite';

  @override
  String get book_theme_custom => 'Personalizado';

  @override
  String get book_font => 'Tipo de letra';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Tipo de letra para livros chineses';

  @override
  String book_font_delete_msg(String size) {
    return 'Eliminar este tipo de letra? Terá de o transferir de novo para o usar ($size).';
  }

  @override
  String get book_font_failed => 'Não foi possível transferir o tipo de letra.';

  @override
  String get book_view => 'Vista';

  @override
  String get book_view_books => 'Vista dos livros';

  @override
  String get book_view_web => 'Vista das web novels';

  @override
  String get book_view_pages => 'Páginas';

  @override
  String get book_view_scroll => 'Deslizar';

  @override
  String get book_stop_at_chapter_ends => 'Parar no fim dos capítulos';

  @override
  String get book_page_turn => 'Virar página';

  @override
  String get book_turn_slide => 'Deslizar';

  @override
  String get book_turn_curl => 'Enrolar';

  @override
  String get book_turn_fade => 'Desvanecer';

  @override
  String get book_turn_none => 'Nenhuma';

  @override
  String get book_two_pages => 'Duas páginas lado a lado em ecrã largo';

  @override
  String get book_taps => 'Toques';

  @override
  String get book_taps_margins => 'Margens viram';

  @override
  String get book_taps_forward => 'Ambos avançam';

  @override
  String get book_taps_none => 'Só controlos';

  @override
  String get book_layout => 'Disposição';

  @override
  String get book_line_spacing => 'Espaço entre linhas';

  @override
  String get book_as_book => 'Do livro';

  @override
  String get book_margins => 'Margens';

  @override
  String get book_line_length => 'Largura da linha';

  @override
  String get book_character_spacing => 'Espaço entre letras';

  @override
  String get book_word_spacing => 'Espaço entre palavras';

  @override
  String get book_paragraphs => 'Parágrafos';

  @override
  String get book_paragraphs_indent => 'Indentados';

  @override
  String get book_paragraphs_spaced => 'Espaçados';

  @override
  String get book_justify => 'Justificar texto';

  @override
  String get book_hyphenate => 'Hifenização';

  @override
  String get book_bold => 'Texto a negrito';

  @override
  String get book_publisher_styles => 'Estilo do livro';

  @override
  String get book_horizontal_text => 'Texto horizontal';

  @override
  String get book_vertical_text => 'Escrita vertical';

  @override
  String get book_marks => 'Marcas';

  @override
  String get book_no_marks =>
      'Ainda não há nada marcado. Toque no marcador em cima ou selecione texto para o realçar.';

  @override
  String get book_no_notes =>
      'Ainda não há notas. Selecione texto para adicionar uma.';

  @override
  String book_note_line(String note) {
    return 'Nota: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'página $page de $total';
  }

  @override
  String get book_other_buttons => 'Outros botões';

  @override
  String get book_jump_title => 'Ir para';

  @override
  String get book_jump_page => 'Página';

  @override
  String get book_jump_chapter => 'Capítulo';

  @override
  String get book_jump_percent => 'Percentagem';

  @override
  String get book_line_guide => 'Guia de linha';

  @override
  String get book_status_line => 'Barra de estado';

  @override
  String get book_show_page => 'Número da página';

  @override
  String get book_show_place => 'Número da página ou capítulo';

  @override
  String get book_show_pages_left => 'Páginas que faltam no capítulo';

  @override
  String get book_show_time_left => 'Tempo que falta no capítulo';

  @override
  String get book_show_percent => 'Percentagem do livro';

  @override
  String get book_read_aloud => 'Ler em voz alta';

  @override
  String get book_nothing_to_read => 'Não há nada para ler em voz alta aqui';

  @override
  String get book_sleep_timer => 'Temporizador';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fim do capítulo';

  @override
  String get sleep_episode_end => 'Fim do episódio';

  @override
  String get sleep_timer_paused => 'Em pausa pelo temporizador';

  @override
  String sleep_timer_again(String length) {
    return 'Temporizador reiniciado: $length';
  }

  @override
  String get sleep_time_left => 'Tempo restante';

  @override
  String get sleep_set_for => 'Definido para';

  @override
  String get sleep_stops_at => 'Para às';

  @override
  String sleep_stops_at_time(String time) {
    return 'Para às $time';
  }

  @override
  String get sleep_or_at_end => 'Ou parar no fim';

  @override
  String get sleep_this_chapter => 'deste capítulo';

  @override
  String get sleep_this_file => 'deste ficheiro';

  @override
  String get sleep_this_episode => 'deste episódio';

  @override
  String get sleep_the_book => 'do livro';

  @override
  String get sleep_whole_book => 'todo o livro';

  @override
  String sleep_in(String time) {
    return 'em $time';
  }

  @override
  String get tts_back_to_voice => 'Voltar ao texto falado';

  @override
  String get tts_voice_automatic => 'Automática';

  @override
  String get tts_voice_system => 'A voz do sistema';

  @override
  String get book_voice => 'Voz';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Melhorada';

  @override
  String get book_voice_download => 'Obter uma voz Apple melhor';

  @override
  String get book_voice_download_how =>
      'Saia do Tabiyomi e abra as Definições do iOS (a roda dentada cinzenta), depois Acessibilidade › Ler e falar › Vozes. Escolha o idioma e transfira uma voz marcada como Melhorada ou Premium. Passa a aparecer aqui.';

  @override
  String get speech_rules => 'Regras de pronúncia';

  @override
  String get speech_rules_empty =>
      'Uma regra substitui um nome, palavra ou leitura pela forma como deve soar, antes de qualquer voz o ler.';

  @override
  String get speech_rule_add => 'Adicionar regra';

  @override
  String get speech_rule_edit => 'Editar regra';

  @override
  String get speech_rule_find => 'Procurar';

  @override
  String get speech_rule_replace => 'Dizer em vez disso';

  @override
  String get speech_rule_regex => 'Expressão regular';

  @override
  String get speech_rule_sample => 'Frase de exemplo';

  @override
  String get speech_rule_silent => 'Não é dito';

  @override
  String speech_rule_sounds(String text) {
    return 'Dito como: $text';
  }

  @override
  String get speech_rule_deleted => 'Regra eliminada';

  @override
  String get removed_from_library => 'Removido da biblioteca';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos removidos da biblioteca',
      one: '$count título removido da biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Removido da biblioteca, incluindo os ficheiros importados';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como lidos',
      one: '$count título marcado como lido',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como não lidos',
      one: '$count título marcado como não lido',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Ainda não há nada nesta categoria';

  @override
  String get empty_category_hint =>
      'Mantenha premido um título na biblioteca para o selecionar e defina as categorias.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos novos em $_temp0',
      one: '$chapters capítulo novo',
      zero: 'Sem capítulos novos',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters episódios novos em $_temp0',
      one: '$chapters episódio novo',
      zero: 'Sem episódios novos',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ignorados pelas definições de atualização',
      one: '$count título ignorado pelas definições de atualização',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Erros de atualização limpos';

  @override
  String get scale_type_fill_screen => 'Preencher ecrã';

  @override
  String get scale_type_shrink => 'Apenas reduzir';

  @override
  String get danmaku_outline_thin => 'Fino';

  @override
  String get danmaku_outline_thick => 'Grosso';

  @override
  String get danmaku_no_outline => 'Sem contorno';

  @override
  String get player_finding_video => 'A procurar o vídeo';

  @override
  String get player_other_servers => 'Experimentar outro servidor';

  @override
  String get player_release_to_cancel => 'Largue para cancelar';

  @override
  String get player_video_failed => 'Este vídeo não foi carregado';

  @override
  String player_video_failed_from(String source) {
    return 'O vídeo de $source não foi carregado';
  }

  @override
  String get danmaku_no_limit => 'Sem limite';

  @override
  String get danmaku_white => 'Tudo a branco';

  @override
  String get reload_chapter => 'Recarregar capítulo';

  @override
  String get downloads_disk_full =>
      'Armazenamento insuficiente. Os downloads estão em pausa.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila. Os downloads estão em pausa.',
      one: '$count capítulo na fila. Os downloads estão em pausa.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios na fila. Os downloads estão em pausa.',
      one: '$count episódio na fila. Os downloads estão em pausa.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Último backup';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '$novels novel',
    );
    return '$manga manga, $anime anime, $_temp0 na biblioteca agora.';
  }

  @override
  String get device_sync_leave_message =>
      'Nada é eliminado, nem aqui nem lá. O que eliminar aqui entretanto volta se este dispositivo aderir de novo.';

  @override
  String get sync_between_devices => 'Entre os seus dispositivos';

  @override
  String get sync_through_storage => 'Através de um armazenamento seu';

  @override
  String get sync_pair_with => 'Emparelhar com um dispositivo ou servidor';

  @override
  String get sync_pair_with_summary => 'Leia o código ou cole a ligação';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Deixar outros emparelharem com este $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Guarda a biblioteca enquanto a aplicação está aberta';

  @override
  String get webdav_summary => 'Nextcloud, um NAS, o seu próprio servidor';

  @override
  String get webdav_address => 'Endereço';

  @override
  String get webdav_address_invalid => 'Isto não é um endereço';

  @override
  String get webdav_change => 'Mudar o endereço';

  @override
  String get webdav_connect => 'Ligar';

  @override
  String sync_with_name(String name) {
    return 'Com $name';
  }

  @override
  String get sync_other_way => 'Sincronizar de outra forma';

  @override
  String get sync_stop_storage_message =>
      'Nada é eliminado, nem aqui nem no armazenamento.';

  @override
  String get storage_away => 'Armazenamento inacessível';

  @override
  String get storage_away_help => 'Verifique a ligação e o endereço.';

  @override
  String get storage_certificate =>
      'Este dispositivo não confia no certificado.';

  @override
  String get storage_sign_in => 'Nome ou palavra-passe errados.';

  @override
  String get storage_forbidden => 'Esta conta não pode guardar ficheiros aí.';

  @override
  String get storage_not_found => 'Não há nada neste endereço.';

  @override
  String get storage_not_webdav => 'Este endereço não responde como WebDAV.';

  @override
  String get storage_conflict =>
      'O armazenamento não conseguiu colocar aí o ficheiro. Verifique o endereço.';

  @override
  String get storage_locked =>
      'Um ficheiro do armazenamento está bloqueado. Tente mais tarde.';

  @override
  String get storage_full => 'O armazenamento está cheio.';

  @override
  String get storage_other => 'O armazenamento respondeu com um erro.';

  @override
  String storage_file_damaged(String device) {
    return 'Um ficheiro de $device no armazenamento está danificado e foi ignorado.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device tem um Tabiyomi mais recente. Atualize este para receber o que ele envia.';
  }

  @override
  String get storage_device_unnamed => 'Outro dispositivo';

  @override
  String get storage_devices_none =>
      'Ainda nenhum dispositivo sincronizou aqui';

  @override
  String get storage_forget_message =>
      'Os ficheiros dele são removidos do armazenamento. O que ele sincronizou fica nos seus dispositivos.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Os seus outros dispositivos ficam com a biblioteca deste $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recebe tudo dos outros dispositivos';
  }

  @override
  String get sync_upload_storage_info =>
      'Os dados deste dispositivo substituem os dos outros naquilo que também têm. Nada é eliminado lá.';

  @override
  String get sync_download_storage_info =>
      'Obtém tudo do armazenamento. Nada é eliminado neste dispositivo.';

  @override
  String get storage_forget_unnamed => 'Remover o outro dispositivo?';

  @override
  String get download_video_quality => 'Qualidade do vídeo';

  @override
  String get download_video_quality_subtitle =>
      'Que vídeo é transferido para um episódio quando a fonte oferece vários.';

  @override
  String get download_video_first => 'O primeiro da fonte';

  @override
  String get download_video_best => 'Melhor';

  @override
  String get download_video_smallest => 'Menor';

  @override
  String get keep_screen_on_while_downloading =>
      'Manter o ecrã ligado ao transferir';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'A partir do iOS 26, os downloads que iniciar continuam com o ecrã bloqueado; os outros param pouco depois';

  @override
  String get default_category => 'Categoria predefinida';

  @override
  String get default_category_description =>
      'Para onde vai um título quando o adiciona à biblioteca';

  @override
  String get default_category_ask => 'Perguntar sempre';

  @override
  String get default_category_none => 'Sem categoria';

  @override
  String added_to_category(String name) {
    return 'Adicionado a $name';
  }

  @override
  String get change => 'Alterar';

  @override
  String get mark_all_as_read => 'Marcar tudo como lido';

  @override
  String get marked_as_read => 'Marcado como lido';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'o seu manga',
      'anime': 'o seu anime',
      'other': 'o seu manga e anime',
    });
    return 'Junte este backup à biblioteca ou substitua $_temp0 por ele.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'o seu manga',
      'anime': 'o seu anime',
      'other': 'o seu manga e anime',
    });
    return 'Elimina $_temp0 e coloca os deste backup no lugar. Tudo o resto fica como está.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'o seu manga',
      'anime': 'o seu anime',
      'other': 'o seu manga e anime',
    });
    return 'Pronto para substituir $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'o seu manga',
      'anime': 'o seu anime',
      'other': 'o seu manga e anime',
    });
    return 'Isto elimina $_temp0 ($currentCount séries) e substitui por $backupCount séries deste backup. Tudo o resto fica como está, incluindo os livros locais. Só é possível anular revertendo.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'o seu manga',
      'anime': 'o seu anime',
      'other': 'o seu manga e anime',
    });
    return 'Substituímos $_temp0 pelo da cópia de segurança. Séries: $count.';
  }

  @override
  String get skip_intro_length => 'Duração do salto';

  @override
  String get danmaku_delay => 'Atraso dos comentários';

  @override
  String get danmaku_delay_hint =>
      'Para comentários que chegam cedo (+) ou tarde (-) demais. Guardado para esta série.';

  @override
  String get fullscreen_phone_info =>
      'Oculta o relógio e a bateria durante a leitura.';

  @override
  String get restore_kotatsu_warning =>
      'Isto substitui o seu manga e as respetivas categorias pelos do backup. Anime, novels e livros locais mantêm-se. Os capítulos e o progresso de leitura não são transferidos.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes não estão instaladas: $names',
      one: '$count fonte não está instalada: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Perguntar à IA';

  @override
  String get ask_grammar => 'Gramática';

  @override
  String get ask_simpler => 'Mais simples';

  @override
  String get ask_background => 'Contexto';

  @override
  String get ask_field_hint => 'Faça a sua pergunta';

  @override
  String get ask_send => 'Enviar';

  @override
  String get ask_stop => 'Parar';

  @override
  String get ask_thinking => 'A pensar…';

  @override
  String ask_asking(String service) {
    return 'A perguntar a $service…';
  }

  @override
  String get ask_this_iphone => 'Este iPhone';

  @override
  String get ask_my_computer => 'O meu computador';

  @override
  String get ask_other_address => 'Outro endereço';

  @override
  String ask_stood_in(String problem) {
    return '$problem Respondeu este iPhone.';
  }

  @override
  String get ask_settings => 'Definições do Perguntar à IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service ainda não tem chave.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service precisa de um endereço e de um modelo.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service não aceitou a chave.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'A conta $service não tem crédito.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service atingiu o seu limite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count tokens por minuto',
      'tokens_day': '$count tokens por dia',
      'requests_day': '$count pedidos por dia',
      'other': '$count pedidos por minuto',
    });
    return '$service permite a este modelo $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Continua sozinho em $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Tente de novo em $time.';
  }

  @override
  String get ask_limit_try_later => 'Tente de novo mais tarde.';

  @override
  String get ask_other_model => 'Outro modelo';

  @override
  String get ask_other_translator => 'Outro tradutor';

  @override
  String ask_fail_network(String service) {
    return 'Não é possível contactar $service. Verifique a ligação.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service demorou demasiado a responder.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service bloqueou esta pergunta.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service não consegue responder com $model. Escolha outro modelo.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model precisa de uma conta $service paga. Escolha outro modelo.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'A sua chave $service não pode usar $model. Escolha outro modelo.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'É demasiado longo para $service. Tente uma seleção mais curta.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service está com um problema. Tente mais tarde.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service não enviou resposta.';
  }

  @override
  String get ask_fail_cut => 'A resposta foi cortada no limite de comprimento.';

  @override
  String get ask_stopped => 'Interrompido.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service não conseguiu responder: $detail';
  }

  @override
  String get ask_device_off =>
      'Ative a Apple Intelligence nas Definições do iPhone para usar o modelo.';

  @override
  String get ask_device_downloading =>
      'O iPhone ainda está a transferir o modelo.';

  @override
  String get ask_device_ineligible =>
      'Este iPhone não consegue executar o modelo da Apple.';

  @override
  String get ask_device_old => 'O modelo da Apple requer o iOS 26.';

  @override
  String get ask_device_language =>
      'O modelo deste iPhone não fala este idioma.';

  @override
  String get ask_device_about => 'Gratuito e offline; nada sai do iPhone';

  @override
  String get ask_keyless_note => 'Grátis sem chave: 2 perguntas por minuto.';

  @override
  String ask_sent(String service) {
    return '$service recebe a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas.';
  }

  @override
  String get ask_sent_device => 'Tudo fica neste iPhone.';

  @override
  String get ask_sent_gemini =>
      'A Google recebe a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas, e pode usar o que as chaves gratuitas enviam para melhorar os seus produtos.';

  @override
  String get ask_sent_openrouter =>
      'O OpenRouter passa a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas à empresa que executa o modelo.';

  @override
  String get ask_sent_ovh =>
      'A OVHcloud recebe a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas. Afirma que não guarda nada.';

  @override
  String get ask_sent_own =>
      'A seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas vão para o endereço que escreveu.';

  @override
  String get ask_none => 'Nenhum configurado';

  @override
  String get ask_group_paid => 'Pagos';

  @override
  String get ask_group_own => 'Os seus';

  @override
  String get ask_key_optional => 'Chave (se a pedir)';

  @override
  String get ask_get_key => 'Obter chave';

  @override
  String get ask_choose_model => 'Escolher da lista do serviço';

  @override
  String get ask_no_models => 'Nenhum modelo listado.';

  @override
  String get ask_models_works => 'Funcionam';

  @override
  String get ask_models_untried => 'Por verificar';

  @override
  String get ask_models_fail => 'Não funciona';

  @override
  String get ask_models_check => 'Verificar';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verificar os $count',
      one: 'Verificar',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'A verificar, $done de $total';
  }

  @override
  String get ask_models_patience => 'Tempo limite por resposta';

  @override
  String get ask_models_patience_about =>
      'Os modelos mais lentos passam para «Não funciona».';

  @override
  String get ask_models_check_about =>
      'A verificação faz uma pergunta curta a cada modelo.';

  @override
  String get ask_model_credit => 'Precisa de crédito';

  @override
  String get ask_model_access => 'Não disponível com a sua chave';

  @override
  String get ask_model_unfit => 'Não responde a perguntas';

  @override
  String get ask_model_free => 'Grátis';

  @override
  String ask_model_slow(int seconds) {
    return 'Demorou mais de $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'mais de $seconds s';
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
  String get ask_sort_both => 'Melhores';

  @override
  String get ask_sort_fast => 'Mais rápidos';

  @override
  String get ask_sort_smart => 'Mais inteligentes';

  @override
  String get ask_scores_from =>
      'Mais inteligentes: quantos de 100 modelos vence nas votações às cegas da Arena. ≈ calculado pela idade e pelo preço.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model está a pensar há $seconds s.';
  }

  @override
  String get ask_testing => 'A testar…';

  @override
  String get ask_answer_in => 'Responder em';

  @override
  String get ask_save_note => 'Guardar como nota da palavra';

  @override
  String get ask_note_saved => 'Guardado na nota da palavra';

  @override
  String book_lookup_all_senses(int count) {
    return 'Mostrar os $count significados';
  }

  @override
  String get book_lookup_examples => 'Exemplos';

  @override
  String get book_lookup_has_none => 'sem entrada';

  @override
  String get book_lookup_no_reply => 'sem resposta';

  @override
  String get book_lookup_arrange => 'Organizar dicionários…';

  @override
  String get book_lookup_wants_key => 'requer chave';

  @override
  String get book_lookup_keys_languages => 'Chaves e idiomas…';

  @override
  String get ask_meaning => 'Significado aqui';

  @override
  String get ask_examples => 'Exemplos';

  @override
  String ask_about(String text) {
    return 'Pergunte sobre «$text»';
  }

  @override
  String get ask_again => 'Perguntar de novo';

  @override
  String get ask_listen => 'Ouvir';

  @override
  String get ask_device_stand_in =>
      'Usar este iPhone quando o serviço não responder';

  @override
  String get ask_who => 'Quem deve responder?';

  @override
  String get ask_own_key => 'Com a sua chave';

  @override
  String get ask_own_key_about =>
      'O Gemini e o Groq são grátis, ou ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Adicionar ou alterar…';

  @override
  String get ask_who_answers => 'Quem responde';

  @override
  String get ask_ready => 'Pronto';

  @override
  String get ask_not_ready => 'Falta a chave';

  @override
  String get ask_add_service => 'Adicionar um serviço';

  @override
  String get ask_add_service_about =>
      'Gratuitos, pagos, o seu próprio computador';

  @override
  String get ask_answers => 'Respostas';

  @override
  String get ask_language => 'Idioma';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Livro';

  @override
  String get ask_length => 'Comprimento';

  @override
  String get ask_length_short => 'Curtas';

  @override
  String get ask_length_long => 'Longas';

  @override
  String get ask_at_once => 'Perguntar logo o significado';

  @override
  String get ask_at_once_about => 'Assim que Perguntar à IA abrir';

  @override
  String get ask_questions_on_card => 'Perguntas no cartão';

  @override
  String get ask_own_question => 'A sua própria pergunta';

  @override
  String get ask_own_question_hint => 'De onde vem esta palavra?';

  @override
  String ask_use_service(String service) {
    return 'Usar $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Remover $service';
  }

  @override
  String get ask_suggested => 'Sugerido';

  @override
  String ask_works(String service, String seconds) {
    return 'Funciona. $service respondeu em $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Obter chave grátis';

  @override
  String get ask_with_free_key => 'Com uma chave gratuita';

  @override
  String get ask_no_key_about => 'Sem chave, 2 perguntas por minuto';

  @override
  String get ask_group_free_all => 'Grátis';

  @override
  String get ask_translator_needs => 'Escolha um serviço para traduzir com ele';

  @override
  String ask_removed(String service) {
    return '$service removido';
  }

  @override
  String get manga_reader => 'Leitor de manga';

  @override
  String get downloads_and_storage => 'Downloads e armazenamento';

  @override
  String get backup_and_sync => 'Backup e sincronização';

  @override
  String get group_files_sources => 'Ficheiros e fontes';

  @override
  String get settings_tab_backup => 'Backup';

  @override
  String get settings_tab_pages => 'Páginas';

  @override
  String get settings_tab_controls => 'Controlos';

  @override
  String get settings_tab_page => 'Página';

  @override
  String get settings_tab_controls_screen => 'Controlos e ecrã';

  @override
  String get settings_library_summary => 'Atualizações, categorias';

  @override
  String get settings_backup_summary =>
      'Backups, sincronização de dispositivos';

  @override
  String get settings_voice_per_language => 'Escolhida para cada idioma';

  @override
  String settings_needs_on(String name) {
    return 'Aparece quando “$name” está ativado';
  }

  @override
  String settings_needs_off(String name) {
    return 'Aparece quando “$name” está desativado';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Aparece quando “$name” é “$value”';
  }

  @override
  String get settings_needs_dark => 'Aparece num tema escuro';

  @override
  String get settings_needs_categories => 'Aparece quando houver categorias';

  @override
  String get discard_changes => 'Descartar alterações?';

  @override
  String get discard => 'Descartar';

  @override
  String get settings_needs_change =>
      'Aparece após uma alteração da biblioteca que possa anular';

  @override
  String get flash_frequency => 'Frequência do flash';

  @override
  String get flash_length => 'Duração do flash';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n páginas',
      one: 'A cada página',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Descodificação de vídeo';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Aspeto das legendas';

  @override
  String chapter_numbered(int number) {
    return 'Capítulo $number';
  }

  @override
  String get add_files => 'Adicionar ficheiros';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ficheiros',
      one: '$n ficheiro',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Faltam $time';
  }

  @override
  String get downloads_by_title_info =>
      'Veja o que cada título ocupa e elimine capítulos ou episódios';

  @override
  String get free_space => 'Libertar espaço';

  @override
  String get delete_read_downloads => 'Eliminar o que já foi lido e visto';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '$count download',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads eliminados',
      one: 'Download eliminado',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Maiores primeiro';

  @override
  String page_of(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get unfinished => 'Por terminar';

  @override
  String get source_check_title => 'Verificar as minhas fontes';

  @override
  String get source_check_subtitle =>
      'Pede a primeira página a cada fonte instalada';

  @override
  String get source_check_start => 'Verificar de novo';

  @override
  String get source_check_stop => 'Parar';

  @override
  String source_check_progress(int done, int total) {
    return 'A verificar: $done de $total responderam';
  }

  @override
  String source_check_last(String when) {
    return 'Última verificação: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes precisam de atenção',
      one: '$count fonte precisa de atenção',
      zero: 'Todas as fontes que responderam funcionam',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'A aguardar';

  @override
  String get source_check_asking => 'A verificar';

  @override
  String get source_check_unchecked => 'Não verificada';

  @override
  String get source_check_works => 'Funciona';

  @override
  String source_check_slow(int seconds) {
    return 'Funciona, mas devagar ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Respondeu sem títulos';

  @override
  String get source_problem_browser => 'Requer verificação no navegador';

  @override
  String get source_problem_refused => 'O site recusou o pedido';

  @override
  String get source_problem_busy => 'Demasiados pedidos: aguarde um pouco';

  @override
  String get source_problem_page_missing =>
      'Página não encontrada: o site pode ter mudado';

  @override
  String get source_problem_site_not_found =>
      'O endereço do site não foi encontrado';

  @override
  String get source_problem_no_connection => 'Não foi possível ligar';

  @override
  String get source_problem_site_down => 'O site está com problemas';

  @override
  String get source_problem_timed_out => 'Sem resposta a tempo';

  @override
  String get source_problem_extension => 'Erro na extensão';

  @override
  String get source_check_open_web => 'Abrir na vista Web';

  @override
  String get source_check_hide => 'Ocultar fonte';

  @override
  String source_hidden(String name) {
    return '$name está oculta. O filtro de Navegar volta a mostrá-la.';
  }

  @override
  String get sourceless_title => 'Títulos sem fonte';

  @override
  String get sourceless_none =>
      'Todos os títulos da biblioteca têm a sua fonte';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Instalar';

  @override
  String get sourceless_installing => 'A instalar';

  @override
  String get missing_sources_title => 'A sua biblioteca está de volta';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manga',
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
      other: '$count novels',
      one: '$count novel',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Precisam de $count fontes para abrir:',
      one: 'Precisam de uma fonte para abrir:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Instalar $count fontes',
      one: 'Instalar $count fonte',
    );
    return '$_temp0';
  }

  @override
  String installing_n_of(int index, int count) {
    return 'A instalar $index de $count';
  }

  @override
  String sources_installed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes instaladas',
      one: '$count fonte instalada',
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
  String get later => 'Mais tarde';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos têm uma fonte que nenhum dos seus repositórios disponibiliza. Estão em “Títulos sem fonte”.',
      one:
          '$count título tem uma fonte que nenhum dos seus repositórios disponibiliza. Está em “Títulos sem fonte”.',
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
          '$count títulos precisam das respetivas fontes. Adicione os repositórios de onde vêm.',
      one:
          '$count título precisa da respetiva fonte. Adicione o repositório de onde vem.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count fontes.',
      one: 'Falta $count fonte.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ainda não abrem.',
      one: '$count título ainda não abre.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Pesquisar em todas as fontes';

  @override
  String get discover => 'Descobrir';

  @override
  String get filter_languages => 'Filtrar idiomas';

  @override
  String get own_files => 'Os seus ficheiros';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Neste $_temp0';
  }

  @override
  String get shelf_this_season => 'Esta temporada';

  @override
  String get source_advice_browser =>
      'Abra na vista Web, passe a verificação e tente novamente.';

  @override
  String site_check_title(String site) {
    return '$site quer saber se é humano';
  }

  @override
  String get site_check_advice =>
      'Passe na verificação uma vez e esta página carrega sozinha.';

  @override
  String get site_check_open => 'Abrir a verificação';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos à espera',
      one: '$count título à espera',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Abra na vista Web: pode exigir uma verificação ou início de sessão.';

  @override
  String get source_advice_busy => 'Aguarde alguns minutos e tente novamente.';

  @override
  String get source_advice_page_missing =>
      'Verifique o endereço da fonte nas definições dela ou atualize a extensão.';

  @override
  String get source_advice_site_not_found =>
      'Verifique a ligação e o endereço da fonte nas definições dela.';

  @override
  String get source_advice_no_connection =>
      'Verifique a ligação e tente novamente.';

  @override
  String get source_advice_site_down => 'Tente mais tarde.';

  @override
  String get source_advice_timed_out =>
      'Tente novamente ou abra na vista Web para ver se o site está disponível.';

  @override
  String get source_advice_extension => 'Procure uma atualização da extensão.';

  @override
  String source_scrambles_pages(String name) {
    return '$name baralha as imagens das páginas e precisa de um passo que esta aplicação não executa';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'dados de imagem',
      'zip': 'entrada ZIP',
      'other': 'texto',
    });
    return '$name devolve páginas que esta aplicação ainda não consegue mostrar ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'O servidor de extensões respondeu HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'O servidor de extensões não enviou nada (HTTP $status). Verifique se está a funcionar em Definições > Navegar > Servidor de extensões.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Não foi possível ler a resposta do servidor de extensões (HTTP $status)';
  }

  @override
  String get episode_details => 'Detalhes dos episódios';

  @override
  String get web_episode_info => 'Títulos e imagens de episódios da Web';

  @override
  String get web_episode_info_info =>
      'Também os dias de lançamento, as marcas de filler e as pontuações. Envia o nome do título ao AniList e ao AniZip, e um nome chinês ao Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Episódio $number: estreia $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Episódio $number: estreia hoje, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Episódio $number: estreia amanhã, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Capítulo novo previsto para $day';
  }

  @override
  String get chapter_expected_today => 'Capítulo novo previsto para hoje';

  @override
  String get chapter_expected_tomorrow => 'Capítulo novo previsto para amanhã';

  @override
  String next_release(String day) {
    return 'Próximo lançamento: $day';
  }

  @override
  String get next_release_today => 'Próximo lançamento: hoje';

  @override
  String get next_release_tomorrow => 'Próximo lançamento: amanhã';

  @override
  String episode_expected(String day) {
    return 'Episódio novo previsto para $day';
  }

  @override
  String get episode_expected_today => 'Episódio novo previsto para hoje';

  @override
  String get episode_expected_tomorrow => 'Episódio novo previsto para amanhã';

  @override
  String get blur_unwatched_pictures =>
      'Desfocar imagens de episódios não vistos';

  @override
  String get blur_unwatched_pictures_info => 'A do seguinte fica nítida';

  @override
  String get stall_title => 'O carregamento está a demorar';

  @override
  String get no_internet => 'Sem Internet';

  @override
  String get lock_stream_ended => 'A transmissão foi interrompida';

  @override
  String get lock_file_gone => 'O ficheiro já não existe';

  @override
  String get lock_sound_taken => 'Outra app ficou com o som';

  @override
  String try_server(String server) {
    return 'Experimentar $server';
  }

  @override
  String get keep_waiting => 'Continuar à espera';

  @override
  String get load_again => 'Carregar de novo';

  @override
  String get reader_translate_page => 'Traduzir a página';

  @override
  String get reader_show_original => 'Mostrar o original';

  @override
  String get reader_translating => 'A traduzir…';

  @override
  String get reader_reading_page => 'A ler a página';

  @override
  String reader_words_unread(String name) {
    return '$name não conseguiu ler a página.';
  }

  @override
  String get reader_load_page_again => 'Carregar esta página de novo';

  @override
  String get reader_load_again_failed =>
      'Não foi possível carregar esta página de novo.';

  @override
  String get reader_go_to_page => 'Ir para a página';

  @override
  String get torrent_waiting => 'A aguardar o torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peers',
      one: '$n peer',
      zero: 'Ainda sem peers',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% transferido';
  }

  @override
  String get torrent_no_peers => 'Nenhum peer respondeu para este torrent';

  @override
  String get scrub_pictures => 'Imagens ao percorrer o vídeo';

  @override
  String get scrub_pictures_info =>
      'Mostra o fotograma para onde arrasta na barra de tempo; carrega um pouco mais do stream';

  @override
  String get skip_stream_ads => 'Saltar anúncios nas transmissões';

  @override
  String get skip_stream_ads_info =>
      'Retira os anúncios inseridos num vídeo, ao reproduzir e ao transferir';

  @override
  String subtitle_key_refused(String source) {
    return '$source: chave recusada';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: limite atingido';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: sem resposta';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: inacessível';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: pedido recusado';
  }

  @override
  String get subtitle_broken => 'Não foi possível abrir';

  @override
  String get subtitle_fragment => 'Apenas algumas linhas';

  @override
  String get subtitle_other_language => 'Noutro idioma';

  @override
  String subtitle_loaded(String source) {
    return 'Legenda carregada: $source';
  }

  @override
  String get cast => 'Transmitir para uma TV';

  @override
  String get cast_searching => 'A procurar TVs…';

  @override
  String get cast_none_found =>
      'Não foi encontrado nenhum Chromecast nem Google TV. A TV tem de estar na mesma rede Wi-Fi.';

  @override
  String get cast_local_network =>
      'O Tabiyomi também precisa que a opção Rede local esteja ativada nas Definições.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Escolha uma Apple TV ou TV com AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Reproduzir o vídeo em $device';
  }

  @override
  String cast_connecting(String device) {
    return 'A ligar a $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'A religar a $device…';
  }

  @override
  String cast_loading(String device) {
    return 'A carregar em $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'A reproduzir em $device';
  }

  @override
  String get cast_stop => 'Parar transmissão';

  @override
  String get cast_volume => 'Volume da TV';

  @override
  String get cast_torrent => 'Não é possível reproduzir torrents numa TV.';

  @override
  String get cast_separate_audio =>
      'Este som é um ficheiro à parte, que uma TV não consegue reproduzir em simultâneo. Escolha o som do próprio vídeo para transmitir.';

  @override
  String cast_format(String device, String format) {
    return '$device não consegue reproduzir vídeo $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device não consegue reproduzir som $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Não foi possível ligar a $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device não conseguiu reproduzir este vídeo';
  }

  @override
  String cast_lost(String device) {
    return 'Perdeu-se a ligação a $device. Pode ainda estar a reproduzir.';
  }

  @override
  String cast_ended(String device) {
    return 'A transmissão para $device terminou';
  }

  @override
  String cast_sound_only(String device) {
    return '$device só reproduz som';
  }

  @override
  String get cast_no_network => 'Ligue-se a uma rede Wi-Fi para transmitir';

  @override
  String get backup_copy_to_sync =>
      'Copiar backups automáticos para o computador de sincronização';

  @override
  String get backup_copy_never => 'Ainda nenhum backup copiado';

  @override
  String backup_copy_last(String when, String size) {
    return 'Última cópia: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'O último backup era demasiado grande para o computador de sincronização (limite $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Atualize o computador de sincronização para lá guardar backups';

  @override
  String get backup_copy_needs_auto =>
      'Os backups automáticos estão desativados';

  @override
  String get settings_needs_sync_computer =>
      'Aparece quando emparelhado com um computador de sincronização';

  @override
  String get settings_needs_paired =>
      'Aparece quando este dispositivo estiver emparelhado';

  @override
  String get sync_backups_title => 'No computador de sincronização';

  @override
  String get sync_backups_loading => 'A procurar backups…';

  @override
  String get sync_backups_none => 'Ainda não há lá backups';

  @override
  String get sync_backups_unreachable =>
      'Não foi possível contactar o computador de sincronização';

  @override
  String sync_backups_this_device(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get sync_backups_downloading => 'A transferir o backup';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done de $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Não foi possível transferir o backup: $error';
  }

  @override
  String get sync_backups_gone =>
      'Esse backup já não está no computador de sincronização';

  @override
  String get device_sync_backups_section => 'Backups guardados aqui';

  @override
  String get device_sync_backups_info =>
      'Os dispositivos emparelhados copiam para aqui o backup automático mais recente. Guardam-se os últimos cinco de cada dispositivo.';

  @override
  String get device_sync_backup_delete_title => 'Eliminar este backup?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'A cópia da segurança de $name ($when) é removida deste $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Notificar capítulos novos';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Verifica algumas vezes por dia, quando o $system permite, e envia uma notificação silenciosa sobre capítulos e episódios novos.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'As notificações do Tabiyomi estão desativadas. Permita-as nas Definições do $system, em Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'A atualização em segundo plano está desativada nas Definições do iOS, por isso nada é procurado com a aplicação fechada.';

  @override
  String get notify_new_chapters_restricted =>
      'O Android limita a utilização da bateria pelo Tabiyomi, por isso nada é procurado com a aplicação fechada.';

  @override
  String get open_settings => 'Abrir Definições';

  @override
  String get turn_on => 'Ativar';

  @override
  String get not_now => 'Agora não';

  @override
  String get new_chapters_title => 'Capítulos novos';

  @override
  String get new_episodes_title => 'Episódios novos';

  @override
  String get new_chapters_and_episodes_title => 'Capítulos e episódios novos';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count títulos',
      one: 'Em $count título',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Desativar notificações deste título';

  @override
  String get unmute_title_notifications => 'Ativar notificações deste título';

  @override
  String tv_hidden_categories(String all) {
    return 'Todos os títulos estão numa categoria oculta.\nMantenha OK premido em “$all” para voltar a mostrar uma.';
  }

  @override
  String get tv_no_match => 'Nenhum anime correspondente';

  @override
  String tv_no_match_in(String category) {
    return 'Nenhum anime correspondente em “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'Nenhum anime corresponde aos filtros atuais.\nAltere-os no botão ao lado da pesquisa.';

  @override
  String get recently_added => 'Adicionados recentemente';

  @override
  String get tv_category_empty =>
      'Ainda não há anime nesta categoria.\nAdicione títulos a partir da página de detalhes de um título.';

  @override
  String tv_resume_at(String time) {
    return 'em $time';
  }

  @override
  String tv_new_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos',
      one: '$count novo',
    );
    return '$_temp0';
  }

  @override
  String get decoder_auto_hardware => 'Automático (hardware)';

  @override
  String get decoder_software => 'Software (sem hardware)';

  @override
  String source_has_episode(String number) {
    return 'Tem o episódio $number';
  }

  @override
  String get source_not_there => 'Não está lá';

  @override
  String get source_no_answer => 'Não respondeu';

  @override
  String get source_playing_now => 'A reproduzir';

  @override
  String back_to_source(String source) {
    return 'Voltar a $source';
  }

  @override
  String get no_other_source_installed => 'Nenhuma outra fonte instalada';

  @override
  String get auto_server => 'Mudar de servidor sozinho';

  @override
  String get auto_server_info => 'Após uma falha ou 20 segundos sem imagem';

  @override
  String player_trying_server(String server) {
    return 'A tentar $server';
  }

  @override
  String get stream_stats => 'Dados da transmissão';

  @override
  String get stream_stats_info =>
      'Tamanho, codec, velocidade e fotogramas perdidos sobre o vídeo';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s à frente';
  }

  @override
  String stats_dropped(int count) {
    return '$count perdidos';
  }

  @override
  String get mobile_data_quality => 'Qualidade máxima com dados móveis';

  @override
  String get mobile_data_as_given => 'A que a fonte der';

  @override
  String get frame_back => 'Fotograma anterior';

  @override
  String get frame_forward => 'Fotograma seguinte';

  @override
  String get skip_mark_start => 'Começa aqui';

  @override
  String get skip_mark_end => 'Acaba aqui';

  @override
  String skip_mark_at(String time) {
    return 'Imagem em $time';
  }

  @override
  String get skip_left_after => 'Vídeo que sobra depois do encerramento';

  @override
  String get frame => 'Fotograma';

  @override
  String get unread_only => 'Somente não lidos';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removidos das Atualizações',
      one: 'Removido das Atualizações',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Ainda não verificado';

  @override
  String get checked_just_now => 'Verificado agora mesmo';

  @override
  String checked_when(String when) {
    return 'Verificado: $when';
  }

  @override
  String get checked_yesterday => 'Verificado ontem';

  @override
  String n_failed(int count) {
    return '$count com falha';
  }

  @override
  String get check_now => 'Verificar agora';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episódios novos',
      'other': 'capítulos novos',
    });
    return 'Avisar sobre $_temp0';
  }

  @override
  String get install_the_source => 'Instalar a fonte';

  @override
  String get change_source => 'Trocar de fonte';

  @override
  String get source_not_installed => 'A fonte não está instalada';

  @override
  String get show_original => 'Mostrar original';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown de $count';
  }

  @override
  String get description_not_loaded => 'Não foi possível carregar a descrição';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tentar novamente $count fontes',
      one: 'Tentar novamente $count fonte',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source não está instalada';
  }

  @override
  String get no_downloads_hint =>
      'O que você baixar para ler ou assistir sem internet aparece aqui.';

  @override
  String get delete_watched_downloads => 'Excluir o que foi assistido';

  @override
  String get delete_read_only_downloads => 'Excluir o que foi lido';

  @override
  String done_of_total(String done, String total) {
    return '$done de $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Não configurado';

  @override
  String get not_synced_yet => 'Ainda não sincronizado';

  @override
  String synced_with(String time, String host) {
    return '$time com $host';
  }

  @override
  String n_left(int count) {
    return 'Faltam $count';
  }

  @override
  String n_today(int count) {
    return '$count hoje';
  }

  @override
  String get titles_tile => 'Títulos';

  @override
  String get remove_from_continue => 'Remover de Continuar';

  @override
  String get removed_from_continue => 'Removido de Continuar';

  @override
  String get title_page => 'Página do título';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remover $count títulos',
      one: 'Remover $count título',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Pesquisar em todas as fontes de $kind';
  }

  @override
  String get search_extensions => 'Procurar extensões';

  @override
  String get reset_filters => 'Redefinir filtros';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas restantes',
      one: '$count página restante',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilingue';

  @override
  String get speech_rules_none => 'Ainda não há regras';

  @override
  String get not_on_this_device => 'Não está neste dispositivo';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'A pasta “$folder” não está configurada aqui. Adicione a pasta onde está e abrirá.';
  }

  @override
  String get cannot_open_title => 'Não é possível abrir';

  @override
  String get book_cannot_open_title => 'Não é possível abrir este livro';

  @override
  String get book_tab_look => 'Aspeto';

  @override
  String get book_tab_words => 'Palavras';

  @override
  String get book_by_day => 'De dia';

  @override
  String get book_at_night => 'À noite';

  @override
  String get book_all_books => 'Todos os livros';

  @override
  String get book_this_book => 'Este livro';

  @override
  String get book_own_look => 'Este livro tem um aspeto próprio';

  @override
  String get book_use_all_books => 'Usar o aspeto de todos os livros';

  @override
  String get book_font_add => 'Adicionar um tipo de letra';

  @override
  String get book_font_not_one => 'Esse ficheiro não é um tipo de letra';

  @override
  String get book_font_remove_msg =>
      'Remover este tipo de letra da app? O ficheiro original mantém-se.';

  @override
  String get book_is_finished => 'Terminado';

  @override
  String get books_finished => 'Livros terminados';

  @override
  String get book_mark_finished => 'Marcar como terminado';

  @override
  String get book_mark_not_finished => 'Marcar como não terminado';

  @override
  String get book_marked_finished => 'Marcado como terminado';

  @override
  String get book_marked_not_finished => 'Marcado como não terminado';

  @override
  String get book_search_again => 'Pesquisar de novo';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos não foram transferidos',
      one: '$count capítulo não foi transferido',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos não foram carregados',
      one: '$count capítulo não foi carregado',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Os livros também';

  @override
  String get books_wifi_only => 'Livros só com Wi-Fi';

  @override
  String get books_too_summary =>
      'Os ficheiros dos seus livros locais (EPUB e texto)';

  @override
  String books_in_storage(int count, String size) {
    return '$count ficheiros · $size; os outros dispositivos obtêm um ao abri-lo';
  }

  @override
  String get books_title => 'Livros no seu armazenamento';

  @override
  String get books_none => 'Não há livros no seu armazenamento';

  @override
  String books_fetch_all(int count) {
    return 'Obter tudo ($count)';
  }

  @override
  String get books_fetch => 'Obter';

  @override
  String books_fetching(int done, int total) {
    return 'A obter $done de $total';
  }

  @override
  String get books_remove => 'Remover do armazenamento';

  @override
  String get books_remove_message =>
      'É removido do seu armazenamento. Os ficheiros nos dispositivos ficam.';

  @override
  String get books_keep_title => 'Também no seu armazenamento';

  @override
  String books_keep_message(String name) {
    return '“$name” continua no seu armazenamento. Remover também de lá?';
  }

  @override
  String get books_keep => 'Manter lá';

  @override
  String get books_not_in_library => 'Não está na sua biblioteca';

  @override
  String get book_in_storage_badge => 'No seu armazenamento';

  @override
  String get book_in_storage =>
      'Não está neste dispositivo. Ao abri-lo, é obtido do seu armazenamento.';

  @override
  String get drive_summary => 'Iniciar sessão com o Google';

  @override
  String get drive_sign_in_again => 'Iniciar sessão novamente';

  @override
  String get drive_signed_out =>
      'O Google já não aceita este início de sessão. Inicie sessão novamente.';

  @override
  String get drive_busy => 'O Google pede para abrandar. Tente daqui a pouco.';

  @override
  String get drive_not_signed_in => 'O início de sessão não terminou';

  @override
  String get drive_waiting =>
      'Termine o início de sessão no navegador e volte.';

  @override
  String get drive_done_page => 'Sessão iniciada. Pode fechar esta página.';

  @override
  String place_on_device(String place, String device) {
    return '$place no seu $device';
  }

  @override
  String place_on_other(String place) {
    return '$place no seu outro dispositivo';
  }

  @override
  String get place_go => 'Ir para lá';

  @override
  String place_back(String place) {
    return 'Voltar a $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count ficheiros · $size';
  }

  @override
  String get book_dictionary_ja => 'Dicionário de japonês';

  @override
  String get dictionary_other_languages => 'Outros';

  @override
  String dictionary_own_about(String size) {
    return 'Seu · offline · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Seu · frequência das palavras · $size';
  }

  @override
  String get dictionary_add => 'Adicionar um dicionário';

  @override
  String get dictionary_add_about => 'Um arquivo Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Adicionando… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name adicionado';
  }

  @override
  String dictionary_removed(String name) {
    return '$name removido';
  }

  @override
  String get dictionary_not_zip => 'Isso não é um arquivo .zip.';

  @override
  String get dictionary_no_index =>
      'Não é um dicionário Yomitan: falta o index.json.';

  @override
  String get dictionary_format => 'Este formato Yomitan não é suportado.';

  @override
  String get dictionary_empty =>
      'Este dicionário não tem palavras nem frequências.';

  @override
  String get dictionary_broken => 'O arquivo está danificado.';

  @override
  String get dictionary_not_added => 'Não foi possível adicionar o dicionário.';

  @override
  String get dictionary_anki_deck => 'Baralho do Anki';

  @override
  String get dictionary_ranks => 'Quão comum é uma palavra';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Procurar uma palavra';

  @override
  String get dictionary_recent => 'Procuradas recentemente';

  @override
  String get dictionary_recent_none =>
      'As palavras que você procurar aparecem aqui';

  @override
  String get dictionary_cleared => 'Lista limpa';

  @override
  String get download_limits => 'Limites';

  @override
  String get download_room => 'Espaço para downloads';

  @override
  String get download_room_desc =>
      'O download antecipado e automático para aqui';

  @override
  String get download_hours_only => 'Só em certas horas';

  @override
  String get download_hours_only_desc =>
      'O que entra na fila sozinho espera por elas; o que você inicia vai na hora';

  @override
  String get download_hours_from => 'Das';

  @override
  String get download_hours_to => 'Até';

  @override
  String get waiting_for_room => 'Aguardando espaço';

  @override
  String waiting_until(String time) {
    return 'Aguardando até $time';
  }

  @override
  String get download_room_full => 'Os downloads estão no limite';

  @override
  String download_room_full_ask(String size) {
    return 'Eles ocupam $size ou mais. Baixar mesmo assim?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aguardam',
      one: '$count aguarda',
    );
    return 'Os downloads chegaram a $size. $_temp0 espaço.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aguardam',
      one: '$count aguarda',
    );
    return 'O que entra na fila sozinho começa das $from às $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Aumentar o limite';

  @override
  String get download_now => 'Baixar agora';

  @override
  String get tracker_volumes => 'Volumes';

  @override
  String get bangumi_token => 'Token de acesso';

  @override
  String get bangumi_token_how =>
      'Crie um token de acesso na página do Bangumi, copie e cole aqui. Ele expira em no máximo um ano.';

  @override
  String get bangumi_token_open => 'Abrir a página de tokens do Bangumi';

  @override
  String get bangumi_token_refused => 'O Bangumi não aceitou este token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seu token do Bangumi expira em $days dias',
      one: 'Seu token do Bangumi expira em $days dia',
      zero: 'Seu token do Bangumi expira hoje',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Novo token';

  @override
  String tracker_dropped_at(int number) {
    return 'Abandonado no $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episódio $number contado';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Capítulo $number contado';
  }

  @override
  String get tracker_nothing_to_count => 'Já contado até o fim';

  @override
  String get danmaku_find => 'Procurar danmaku';

  @override
  String get danmaku_other_sites => 'Outros sites';

  @override
  String danmaku_comments_count(String count) {
    return '$count comentários';
  }

  @override
  String get danmaku_from_source => 'Da fonte';

  @override
  String get danmaku_from_other_sites => 'Danmaku de outros sites';

  @override
  String get danmaku_searching => 'A procurar';

  @override
  String get danmaku_not_there => 'Não está lá';

  @override
  String get danmaku_choose => 'Escolher';

  @override
  String get danmaku_use_it => 'Usar';

  @override
  String danmaku_no_answer(String site) {
    return '$site não respondeu';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Dura $theirs, este vídeo $ours';
  }

  @override
  String get danmaku_unsure_season => 'Incerto: pode ser outra temporada';

  @override
  String danmaku_unsure_name(String name) {
    return 'Incerto: encontrado como $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show existe, mas não este episódio';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Este vídeo dura $length';
  }

  @override
  String get danmaku_choose_show => 'escolha a série';

  @override
  String get danmaku_choose_episode => 'escolha o episódio';

  @override
  String get danmaku_choice_stays =>
      'A escolha fica para esta série, os episódios seguintes acompanham sozinhos.';

  @override
  String get danmaku_search_again => 'Voltar a procurar sozinho';

  @override
  String next_in(int seconds) {
    return 'Seguinte em $seconds s';
  }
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
  String get show_more => 'Mostrar mais';

  @override
  String get show_less => 'Mostrar menos';

  @override
  String get open_random_entry => 'Abrir um título aleatório';

  @override
  String get import => 'Importar';

  @override
  String get open_video_files => 'Abrir arquivos de vídeo';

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
  String delete_last_entries_warning(
    num count,
    Object entryType,
    Object entryTypePlural,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Você vai excluir todos os $count $entryTypePlural deste título na biblioteca.',
      one: 'Você vai excluir o único $entryType deste título na biblioteca.',
    );
    return '$_temp0\nO título também será removido da sua biblioteca.\n\nObservação: os arquivos não serão excluídos.';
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
  String get read_again => 'Ler de novo';

  @override
  String get watch_again => 'Assistir de novo';

  @override
  String remove_history_msg(String tab) {
    return 'Remover o histórico da aba $tab? As outras abas mantêm o delas.';
  }

  @override
  String remove_updates_msg(String tab) {
    return 'Remover as atualizações da aba $tab? As outras abas mantêm as delas.';
  }

  @override
  String get ok => 'OK';

  @override
  String get done => 'Concluído';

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
  String update_named(String name) {
    return 'Atualizar $name';
  }

  @override
  String get latest => 'Mais recente';

  @override
  String get extensions => 'Extensões';

  @override
  String get no_extension_repositories =>
      'Ainda não há repositórios de extensões';

  @override
  String get add_repository => 'Adicionar repositório';

  @override
  String get no_extensions_listed => 'Não há extensões para mostrar';

  @override
  String get manage_repositories => 'Repositórios';

  @override
  String get migrate => 'Trocar de fonte';

  @override
  String get mass_migration_title => 'Trocar a fonte de todos';

  @override
  String get mass_migration_leave_title => 'Parar de trocar fontes?';

  @override
  String get mass_migration_leave_msg =>
      'Os títulos já trocados continuam assim; o resto fica como está.';

  @override
  String get mass_migration_preview_items => 'Escolher títulos';

  @override
  String get mass_migration_destination_source => 'Nova fonte';

  @override
  String get mass_migration_no_library_items => 'Nenhum título na biblioteca';

  @override
  String get mass_migration_no_destination_sources =>
      'Nenhuma outra fonte instalada.';

  @override
  String get mass_migration_installed => 'Instalado';

  @override
  String mass_migration_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get mass_migration_select_destination_source => 'Escolha a nova fonte';

  @override
  String mass_migration_finding_matches(Object source, Object language) {
    return 'Buscando correspondências em $source · $language';
  }

  @override
  String mass_migration_processing_item(int current, int total) {
    return 'Título $current de $total';
  }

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
    return 'Selecionados para trocar: $count';
  }

  @override
  String get mass_migration_finish_review => 'Finalizar revisão';

  @override
  String mass_migration_migrate_selected(int count) {
    return 'Trocar a fonte de $count';
  }

  @override
  String mass_migration_migrating_selected(Object source) {
    return 'Trocando para $source';
  }

  @override
  String get mass_migration_no_items_selected => 'Nenhum título selecionado.';

  @override
  String mass_migration_migrating_item(int current, int total) {
    return 'Trocando o título $current de $total';
  }

  @override
  String get mass_migration_complete => 'Fontes trocadas';

  @override
  String get mass_migration_complete_success_message =>
      'Todos os títulos selecionados estão com a nova fonte.';

  @override
  String get mass_migration_complete_partial_message =>
      'Concluído, mas alguns títulos ainda precisam de atenção.';

  @override
  String mass_migration_route_summary(Object source, Object destination) {
    return '$source → $destination';
  }

  @override
  String get mass_migration_processed => 'Processado';

  @override
  String get mass_migration_matched => 'Correspondido';

  @override
  String get mass_migration_migrated => 'Trocados';

  @override
  String get mass_migration_skipped => 'Pulado';

  @override
  String get mass_migration_failed => 'Falhou';

  @override
  String get mass_migration_failed_items => 'Títulos com falha';

  @override
  String get mass_migration_exit => 'Concluído';

  @override
  String get mass_migration_no_destination_match =>
      'Nenhuma correspondência de destino encontrada';

  @override
  String get mass_migration_no_destination_chapters =>
      'A nova fonte não tem capítulos, então não dá para trocar a fonte deste título.';

  @override
  String get mass_migration_no_destination_episodes =>
      'A nova fonte não tem episódios, então não dá para trocar a fonte deste título.';

  @override
  String mass_migration_query(Object query) {
    return 'Consulta: $query';
  }

  @override
  String get mass_migration_skip => 'Pular';

  @override
  String get mass_migration_loading => 'Carregando...';

  @override
  String get loading => 'Carregando';

  @override
  String get mass_migration_choose_another_result => 'Escolher outro resultado';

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
  String get migrate_confirm => 'Trocar de fonte?';

  @override
  String migrate_theirs(String chapters) {
    return '$chapters.';
  }

  @override
  String migrate_theirs_newest(String chapters, String date) {
    return '$chapters, o mais recente: $date.';
  }

  @override
  String migrate_yours(int count) {
    return 'Você tem $count.';
  }

  @override
  String migrate_yours_read(int count, int place) {
    return 'Você tem $count; último lido: $place.';
  }

  @override
  String migrate_deletes_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trocar de fonte apaga os downloads dos títulos antigos.',
      one: 'Trocar de fonte apaga os downloads do título antigo.',
    );
    return '$_temp0';
  }

  @override
  String migrate_loses_marks(String chapters) {
    return 'Os marcadores, destaques e notas de $chapters que não estão lá serão perdidos.';
  }

  @override
  String upcoming_episodes(int first, int last) {
    return 'Episódios $first–$last';
  }

  @override
  String upcoming_chapters(int first, int last) {
    return 'Capítulos $first–$last';
  }

  @override
  String get clean_database => 'Limpar banco de dados';

  @override
  String cleaned_database(num x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x entradas removidas',
      one: '$x entrada removida',
    );
    return 'Base de dados limpa! $_temp0';
  }

  @override
  String get clean_database_desc =>
      'Remove os títulos que não estão na biblioteca, junto com o histórico. Os arquivos locais continuam.';

  @override
  String get incognito_mode => 'Modo Incógnito';

  @override
  String get incognito_mode_description => 'Pausa o histórico de leitura';

  @override
  String mode_turned_off(String mode) {
    return 'Desativado: $mode';
  }

  @override
  String get downloaded_only => 'Apenas baixados';

  @override
  String get downloaded_only_description =>
      'Mostrar somente os títulos baixados na biblioteca';

  @override
  String get download_queue => 'Fila de Download';

  @override
  String get categories => 'Categorias';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get stats_days => 'Dias';

  @override
  String get stats_week => 'Semana';

  @override
  String get stats_month => 'Mês';

  @override
  String get stats_year => 'Ano';

  @override
  String get stats_this_week => 'Esta semana';

  @override
  String get stats_week_figure => 'esta semana';

  @override
  String stats_day_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get stats_this_month => 'Este mês';

  @override
  String get stats_this_year => 'Este ano';

  @override
  String get stats_in_a_row => 'seguidos';

  @override
  String get stats_words_saved => 'palavras salvas';

  @override
  String get stats_minutes_a_day => 'Minutos por dia';

  @override
  String get stats_hours_a_month => 'Horas por mês';

  @override
  String stats_counted_since(String date) {
    return 'Contado desde $date. Nada de antes é conhecido.';
  }

  @override
  String get stats_nothing => 'Nada lido nem assistido';

  @override
  String stats_characters(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString caracteres',
      one: '$countString caractere',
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
      other: '$countString palavras',
      one: '$countString palavra',
    );
    return '$_temp0';
  }

  @override
  String get audiobook => 'Audiolivro';

  @override
  String get settings => 'Configurações';

  @override
  String get about => 'Sobre';

  @override
  String get open_source_licenses => 'Licenças de código aberto';

  @override
  String get open_source_licenses_subtitle =>
      'Os pacotes com que o Tabiyomi foi criado e suas licenças';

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
  String get update_these_titles => 'Atualizar estes títulos';

  @override
  String get show_in_the_library => 'Mostrar na biblioteca';

  @override
  String get all_categories => 'Todas as categorias';

  @override
  String get all_categories_hint => 'Ordenar, adicionar, excluir';

  @override
  String category_hidden(String name) {
    return '“$name” ocultada';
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
      'Uma categoria com este nome já existe!';

  @override
  String get delete_category => 'Excluir categoria';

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
  String get follow_system_theme => 'Seguir o dispositivo';

  @override
  String get on => 'Ligado';

  @override
  String get off => 'Desligado';

  @override
  String get pure_black_dark_mode => 'Preto puro';

  @override
  String get tint_surfaces_with_palette => 'Colorir fundos';

  @override
  String get tint_surfaces_with_palette_subtitle =>
      'Também colore fundos, cartões e barras, não só os botões';

  @override
  String get timestamp => 'Datas';

  @override
  String get relative_timestamp => 'Datas relativas';

  @override
  String get relative_timestamp_short => 'Curto (Hoje, Ontem)';

  @override
  String get relative_timestamp_long => 'Longo (há 3 dias)';

  @override
  String get date_format => 'Formato de data';

  @override
  String get reader => 'Leitor';

  @override
  String get refresh => 'Atualizar';

  @override
  String get reader_subtitle => 'Exibição, páginas, controles, capítulos';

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
  String get double_tap => 'Toque duplo';

  @override
  String get zoom => 'Zoom';

  @override
  String get panel_by_panel => 'Quadro a quadro';

  @override
  String get sharpen_pages => 'Dar nitidez a páginas borradas';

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
  String on_my_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'ipad': 'No meu iPad',
      'other': 'No meu iPhone',
    });
    return '$_temp0';
  }

  @override
  String get only_on_wifi => 'Somente no Wi-Fi';

  @override
  String get save_as_cbz_archive => 'Salvar como arquivo CBZ';

  @override
  String get delete_download_after_reading =>
      'Excluir download após ler ou assistir';

  @override
  String get delete_after_reading_slot => 'Qual capítulo ou episódio excluir';

  @override
  String get delete_after_reading_last => 'O que acabou de ler ou assistir';

  @override
  String delete_after_reading_nth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos ou episódios atrás',
      one: '$n capítulo ou episódio atrás',
    );
    return '$_temp0';
  }

  @override
  String get delete_after_reading_slot_subtitle =>
      'Manter alguns capítulos ou episódios terminados permite voltar a eles offline.';

  @override
  String get delete_bookmarked_after_reading =>
      'Excluir também capítulos e episódios marcados';

  @override
  String get auto_download => 'Download automático';

  @override
  String get download_new_chapters => 'Baixar novos capítulos';

  @override
  String get download_new_chapters_subtitle =>
      'Após uma atualização da biblioteca, enfileirar os novos capítulos não lidos das séries já na biblioteca';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Próximos $n capítulos',
      one: 'Próximo capítulo',
    );
    return '$_temp0';
  }

  @override
  String get download_ahead_watching => 'Baixar antecipadamente ao assistir';

  @override
  String get download_ahead_watching_subtitle =>
      'Ao assistir a um episódio baixado de uma série da biblioteca, baixar os próximos não assistidos.';

  @override
  String download_ahead_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Próximos $n episódios',
      one: 'Próximo episódio',
    );
    return '$_temp0';
  }

  @override
  String get concurrent_downloads => 'Downloads simultâneos';

  @override
  String get only_include_pinned_sources => 'Incluir apenas fontes fixadas';

  @override
  String get nsfw_sources => 'Fontes NSFW (18+)';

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
  String get release_notes => 'Notas de versão';

  @override
  String get logs_on => 'Ativar registro';

  @override
  String get share_app_logs => 'Compartilhar logs do aplicativo';

  @override
  String get no_app_logs => 'Não há nenhum logs.txt disponível!';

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
  String get source_type_single => 'Única';

  @override
  String get source_type_multi => 'Múltipla';

  @override
  String get source_type_torrent => 'Torrent';

  @override
  String get source_language_dart => 'Dart';

  @override
  String get source_language_javascript => 'JavaScript';

  @override
  String get source_language_lnreader_compiled_js => 'JS compilado do LNReader';

  @override
  String get source_created_successfully => 'Fonte criada com sucesso';

  @override
  String get source_updated_successfully => 'Fonte atualizada com sucesso';

  @override
  String get source_already_exists => 'A fonte já existe';

  @override
  String get error_when_creating_source => 'Erro ao criar fonte';

  @override
  String get error_when_updating_source => 'Erro ao atualizar a fonte';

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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos',
      one: '$n capítulo',
    );
    return '$_temp0';
  }

  @override
  String missing_chapters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count capítulos',
      one: 'Falta $count capítulo',
    );
    return '$_temp0';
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
  String get all_pages => 'Todas as páginas';

  @override
  String page(Object page) {
    return 'Página $page';
  }

  @override
  String get global_search => 'Pesquisar em todas as fontes';

  @override
  String get color_blend_level => 'Intensidade da cor';

  @override
  String get accent_from_covers => 'Cores das capas';

  @override
  String get accent_from_covers_subtitle =>
      'Os botões e links de um título assumem a cor da capa';

  @override
  String get own_color => 'Cor própria';

  @override
  String get own_color_hue => 'Matiz';

  @override
  String get own_color_lightness => 'Luminosidade';

  @override
  String get own_color_hex => 'Código hex';

  @override
  String get own_color_hex_help => 'Seis caracteres, 0-9 e A-F.';

  @override
  String get own_color_use => 'Usar cor';

  @override
  String get app_icon => 'Ícone';

  @override
  String get app_icon_failed => 'Não foi possível mudar o ícone';

  @override
  String get color_persimmon => 'Caqui';

  @override
  String get color_pine => 'Pinho';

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
  String settings_search_none(String query) {
    return 'Nenhum ajuste encontrado para “$query”';
  }

  @override
  String get send => 'Enviar';

  @override
  String get delete => 'Excluir';

  @override
  String get start_downloading => 'Começar a baixar agora';

  @override
  String get retry => 'Tentar novamente';

  @override
  String download_failed_for(String chapter, String reason) {
    return 'Não foi possível baixar $chapter: $reason';
  }

  @override
  String downloads_done_and_failed(int done, int failed) {
    return 'Baixados: $done; com falha: $failed';
  }

  @override
  String get waiting_for_wifi => 'Aguardando Wi-Fi';

  @override
  String get waiting_for_network => 'Aguardando a rede';

  @override
  String get downloads_wait_for_network =>
      'Sem conexão. Os downloads continuam quando ela voltar.';

  @override
  String get download_no_video =>
      'A fonte não retornou nenhum vídeo que possa ser baixado';

  @override
  String get download_source_timeout => 'A fonte não respondeu a tempo';

  @override
  String get cancel_all_downloads => 'Cancelar todos os downloads';

  @override
  String get cancel_all_downloads_msg =>
      'Cancelar todos os downloads na fila? O que eles já salvaram será excluído.';

  @override
  String get clear_failed_downloads => 'Limpar falhas';

  @override
  String get clear_failed_downloads_msg =>
      'Remover da fila os downloads que falharam?';

  @override
  String update_check_failed(String reason) {
    return 'Não foi possível procurar atualizações: $reason';
  }

  @override
  String get retry_failed => 'Tentar falhas de novo';

  @override
  String get backup_created => 'Backup criado';

  @override
  String backup_failed(String reason) {
    return 'O backup falhou: $reason';
  }

  @override
  String get backup_unrecognized =>
      'Este arquivo não é um backup que o app consiga restaurar.';

  @override
  String restore_failed(String reason) {
    return 'Não foi possível restaurar: $reason';
  }

  @override
  String restore_sync_push_failed(String reason) {
    return 'Backup restaurado, mas ainda não sincronizado: $reason\nA próxima sincronização o enviará.';
  }

  @override
  String get add_chapters => 'Adicionar Capítulos';

  @override
  String get delete_chapters => 'Excluir da biblioteca?';

  @override
  String get local_chapters_files_stay =>
      'Os arquivos em si não são excluídos, por isso uma nova análise pode recuperá-los.';

  @override
  String get default0 => 'Padrão';

  @override
  String get total_chapters => 'Total de Capítulos';

  @override
  String get total_episodes => 'Total de episódios';

  @override
  String get import_files => 'Arquivos';

  @override
  String get split_epub_chapters => 'Dividir em capítulos';

  @override
  String get split_epub_chapters_description =>
      'Importar cada capítulo EPUB como uma entrada separada';

  @override
  String get dont_split_epub_chapters => 'Não dividir';

  @override
  String get nothing_read_recently => 'Nada lido recentemente';

  @override
  String get nothing_watched_recently => 'Nada assistido recentemente';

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
  String get tracking => 'Rastreamento';

  @override
  String get syncing => 'Sincronizar';

  @override
  String get sync_starting => 'Iniciando a sincronização...';

  @override
  String get sync_finished => 'Sincronização concluída';

  @override
  String get sync_pair_anew => 'Parear de novo';

  @override
  String get sync_unpaired => 'Não está mais pareado';

  @override
  String get sync_away_help =>
      'Mantenha os dois na mesma rede ou no Tailscale.';

  @override
  String get sync_away => 'Host inacessível';

  @override
  String get sync_with_this_device => 'Com o host deste dispositivo';

  @override
  String sync_with_host(String server) {
    return 'Com o host em $server';
  }

  @override
  String get sync_never => 'Ainda não sincronizado';

  @override
  String sync_last(String when) {
    return 'Última sincronização: $when';
  }

  @override
  String sync_synced_at(String time) {
    return 'Sincronizado às $time';
  }

  @override
  String get sync_failed => 'Falha na sincronização';

  @override
  String get sync_restore_in_progress =>
      'Sincronização ignorada: restauração em andamento';

  @override
  String sync_progress_percent(Object percent) {
    return 'Sincronizando… $percent%';
  }

  @override
  String get sync_progress_indeterminate => 'Sincronizando…';

  @override
  String get sync_button_sync => 'Sincronizar agora';

  @override
  String get sync_button_upload => 'Apenas enviar';

  @override
  String sync_upload_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'O host assume a biblioteca deste $_temp0';
  }

  @override
  String get sync_button_upload_info =>
      'Os dados deste dispositivo substituem os do host em tudo o que ele também tiver. Nada é excluído no host.';

  @override
  String get sync_button_download => 'Apenas baixar';

  @override
  String sync_download_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Este $_temp0 recebe tudo do host';
  }

  @override
  String get sync_button_download_info =>
      'Traz tudo do host. Nada é excluído neste dispositivo.';

  @override
  String get sync_status_unauthorized => 'Pareie com o host de novo.';

  @override
  String get sync_on => 'Sincronizar sozinho';

  @override
  String get sync_auto => 'Também com o app aberto';

  @override
  String get sync_once => 'Uma vez, em um só sentido';

  @override
  String get sync_devices => 'Dispositivos';

  @override
  String get sync_when_info => 'Ao abrir, sair e voltar ao app';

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
  String get description => 'Descrição';

  @override
  String get reorder_navigation => 'Personalizar navegação';

  @override
  String get reorder_navigation_description =>
      'Reorganize e ajuste cada navegação conforme suas necessidades';

  @override
  String get nav_always_shown => 'Sempre visível';

  @override
  String get nav_not_shown => 'Fora da barra';

  @override
  String nav_shown_as(String name) {
    return 'Na barra como $name';
  }

  @override
  String get nav_order_help =>
      'Arraste para mudar a ordem. Biblioteca e Atividade usam o nome de uma parte quando só ela está ligada.';

  @override
  String get tab_bar => 'Barra de abas';

  @override
  String get tab_bar_glass => 'Vidro';

  @override
  String get tab_bar_plain => 'Simples';

  @override
  String get tab_bar_small => 'Pequena';

  @override
  String get show_updates_badge => 'Mostrar selo de capítulos novos';

  @override
  String get show_updates_badge_description =>
      'Conta os capítulos encontrados desde a última vez que você abriu Atualizações';

  @override
  String get full_screen_player => 'Usar tela cheia';

  @override
  String episode_progress(Object n) {
    return 'em $n';
  }

  @override
  String n_episodes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episódios',
      one: '$n episódio',
    );
    return '$_temp0';
  }

  @override
  String missing_episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count episódios',
      one: 'Falta $count episódio',
    );
    return '$_temp0';
  }

  @override
  String get manga_sources => 'Fontes de mangá';

  @override
  String get anime_sources => 'Fontes de Anime';

  @override
  String get novel_sources => 'Fontes de novels';

  @override
  String get anime_extensions => 'Extensões de Anime';

  @override
  String get manga_extensions => 'Extensões de mangá';

  @override
  String get novel_extensions => 'Extensões de novels';

  @override
  String get extension_settings => 'Configurações de extensão';

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Mangá';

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
  String get upload => 'Enviar';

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
      'Mostra uma dica na aba Biblioteca explicando que o toque duplo abre a pesquisa global';

  @override
  String already_in_library(Object source, Object title) {
    return '\"$title\" já está na sua biblioteca através de $source.';
  }

  @override
  String get add_anyway => 'Adicionar mesmo assim';

  @override
  String get extension_detail => 'Detalhes da extensão';

  @override
  String get scale_type => 'Tipo de escala';

  @override
  String get scale_type_fit_screen => 'Ajustar à tela';

  @override
  String get scale_type_stretch => 'Preencher';

  @override
  String get scale_type_fit_width => 'Ajustar à largura';

  @override
  String get scale_type_fit_height => 'Ajustar à altura';

  @override
  String get scale_type_original_size => 'Tamanho original';

  @override
  String get page_preload_amount => 'Páginas carregadas antecipadamente';

  @override
  String get page_preload_amount_subtitle =>
      'A quantidade de páginas a ser pré-carregada durante a leitura. Valores maiores resultarão em uma experiência de leitura mais suave, ao custo de maior uso de cache e rede.';

  @override
  String get image_loading_error => 'Esta imagem não pôde ser carregada';

  @override
  String get page_error_no_connection => 'Sem conexão';

  @override
  String get page_error_busy => 'O servidor está ocupado';

  @override
  String get page_error_not_found => 'Página não encontrada';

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
  String get check_for_app_updates =>
      'Verificar atualizações do app na inicialização';

  @override
  String get reading_mode => 'Modo de leitura';

  @override
  String get custom_filter => 'Filtro personalizado';

  @override
  String get background_from_page => 'Da página';

  @override
  String get background_from_page_hint =>
      'As páginas assumem a cor das próprias bordas; as tiras ficam em preto';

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
  String get cancel_all_for_this_series => 'Cancelar tudo deste título';

  @override
  String get move_to_top => 'Mover para o topo';

  @override
  String get move_series_to_top => 'Mover título para o início';

  @override
  String get move_to_bottom => 'Mover para o final';

  @override
  String get move_series_to_bottom => 'Mover título para o fim';

  @override
  String get login => 'Entrar';

  @override
  String login_into(Object tracker) {
    return 'Entrar no $tracker';
  }

  @override
  String get email_adress => 'Endereço de email';

  @override
  String get wrong_email_or_password => 'E-mail ou senha incorretos';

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
  String get backup_now_without_keys => 'Tudo menos chaves e logins';

  @override
  String get backup_now_all => 'Tudo, com chaves e logins';

  @override
  String get back_up_now => 'Fazer backup agora';

  @override
  String get restore_backup => 'Restaurar backup';

  @override
  String get encrypt_backups => 'Criptografar backups';

  @override
  String get encrypt_backups_info =>
      'Proteger arquivos de backup com senha usando criptografia AES';

  @override
  String get no_secure_storage => 'Armazenamento seguro não encontrado';

  @override
  String get no_keyring_warning =>
      'Este sistema não tem um serviço de chaveiro (ex.: gnome-keyring ou kwallet no Linux), então a senha não pode ser armazenada com segurança.\n\nArmazená-la sem criptografia no banco de dados local do app? Qualquer pessoa com acesso aos dados do app neste dispositivo poderá lê-la.';

  @override
  String get backup_store_unencrypted => 'Salvar sem criptografia';

  @override
  String get enter_backup_password => 'Digite a senha do backup';

  @override
  String get incorrect_password_try_again =>
      'Senha incorreta, tente novamente.';

  @override
  String get set_backup_password => 'Criar senha do backup';

  @override
  String get confirm_password => 'Confirmar senha';

  @override
  String get passwords_do_not_match => 'As senhas não coincidem';

  @override
  String get password_required_to_restore =>
      'É necessária uma senha para restaurar este backup.';

  @override
  String get backup_frequency => 'Frequência de backup';

  @override
  String get backup_location => 'Localização do backup';

  @override
  String get backup_and_restore_warning_info =>
      'Você deve manter cópias dos backups em outros locais também';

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
  String get restore_sync_question_title => 'Sincronizar esta restauração?';

  @override
  String get restore_sync_question_message_replace =>
      'Este dispositivo sincroniza com seus outros dispositivos. Enviar a biblioteca restaurada agora? O que está no backup substitui o que eles têm; os títulos que não estiverem nele continuam lá. Caso contrário, nada é enviado.';

  @override
  String get restore_sync_question_message_merge =>
      'Este dispositivo sincroniza com seus outros dispositivos. Sincronizar agora as alterações desta restauração? Os dados mais recentes deles são mantidos. Caso contrário, elas vão na próxima sincronização.';

  @override
  String get restore_sync_question_skip => 'Agora não';

  @override
  String get restore_sync_question_confirm => 'Sim, sincronizar';

  @override
  String get restore_sync_disabled_question_title =>
      'A sincronização está desativada';

  @override
  String get restore_sync_disabled_question_message =>
      'A sincronização está desativada. Ativar de novo e enviar os dados restaurados?';

  @override
  String get restore_sync_question_reenable => 'Sim, reativar e sincronizar';

  @override
  String get restore_sync_question_keep_disabled => 'Manter desativada';

  @override
  String get restore_sync_uploading => 'Sincronizando os dados restaurados…';

  @override
  String get restore_sync_upload_success => 'Dados restaurados sincronizados';

  @override
  String get services => 'Serviços';

  @override
  String get tracking_warning_info =>
      'O que você lê ou assiste é enviado a esses sites. Vincule um título com Rastreamento na página dele.';

  @override
  String get use_page_tap_zones => 'Tocar nas laterais para virar a página';

  @override
  String get manage_trackers => 'Gerenciar rastreadores';

  @override
  String get restore => 'Restaurar';

  @override
  String get restore_here => 'Restaurar aqui';

  @override
  String get save_as => 'Salvar como';

  @override
  String get backups => 'Backups';

  @override
  String get by_name => 'Por nome';

  @override
  String get chapter_order => 'Ordem dos capítulos';

  @override
  String get sort_in_order => 'Em ordem';

  @override
  String get sort_by_date => 'Por data';

  @override
  String get sort_by_group => 'Por grupo';

  @override
  String get sort_first_to_last => 'Do primeiro ao último';

  @override
  String get sort_last_to_first => 'Do último ao primeiro';

  @override
  String get sort_oldest_first => 'Mais antigos primeiro';

  @override
  String get sort_newest_first => 'Mais recentes primeiro';

  @override
  String get sort_a_to_z => 'A a Z';

  @override
  String get sort_z_to_a => 'Z a A';

  @override
  String get use_for_all_manga => 'Usar em todos os mangás';

  @override
  String get use_for_all_novels => 'Usar em todas as novels';

  @override
  String get use_for_all_anime => 'Usar em todos os animes';

  @override
  String get default_order_changed => 'Ordem padrão alterada';

  @override
  String get installed => 'Instalado';

  @override
  String get auto_scroll => 'Rolagem automática';

  @override
  String get auto_scroll_continuous_only =>
      'Apenas na leitura em modo contínuo';

  @override
  String get video_audio => 'Áudio';

  @override
  String get player => 'Player';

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
  String get default_playback_speed_length => 'Velocidade de reprodução padrão';

  @override
  String get updateProgressAfterReading =>
      'Atualize o progresso após a leitura';

  @override
  String get no_sources_installed => 'Nenhuma fonte instalada!';

  @override
  String get show_extensions => 'Mostrar extensões';

  @override
  String get skip_back_forward_by => 'Voltar e avançar';

  @override
  String get skip_back_forward_by_info =>
      'No player, na tela bloqueada e na leitura em voz alta';

  @override
  String get enable_auto_skip => 'Pular automaticamente';

  @override
  String get aniskip_button_timeout => 'O botão Pular fica por';

  @override
  String get skip_opening => 'Pular abertura';

  @override
  String get skip_ending => 'Pular encerramento';

  @override
  String get skip_recap => 'Pular resumo';

  @override
  String get openings_endings => 'Aberturas e encerramentos';

  @override
  String get enable_auto_skip_info => 'Desativado, mostra um botão Pular';

  @override
  String get aniskip_about =>
      'Tempos marcados por espectadores, para muitos animes';

  @override
  String get aniskip_searching => 'Procurando este episódio…';

  @override
  String get aniskip_no_times => 'Sem tempos para este episódio';

  @override
  String get aniskip_no_show => 'Série não encontrada';

  @override
  String get aniskip_failed => 'Não foi possível acessar o AniSkip';

  @override
  String get aniskip_show => 'Série';

  @override
  String get own_skip_times => 'Tempos próprios desta série';

  @override
  String get own_skip_times_info => 'Usados onde o AniSkip não tiver.';

  @override
  String get skip_button_jumps => 'O botão Pular avança';

  @override
  String get skip_part_opening => 'Abertura';

  @override
  String get skip_part_ending => 'Encerramento';

  @override
  String get skip_part_recap => 'Resumo';

  @override
  String get skip_starts_at => 'Começa em';

  @override
  String get skip_ending_too_long =>
      'Não pulado: um encerramento precisa durar menos da metade do episódio';

  @override
  String get skip_ending_too_long_file =>
      'Não pulado: o encerramento precisa durar menos da metade do arquivo';

  @override
  String get opening_skipped => 'Abertura pulada';

  @override
  String get ending_skipped => 'Encerramento pulado';

  @override
  String get recap_skipped => 'Resumo pulado';

  @override
  String get fullscreen => 'Tela cheia';

  @override
  String get fullscreen_wayland_info =>
      'No Wayland, não é aplicado ao abrir: colocar a janela em tela cheia pode travar o app (um bug do Flutter)';

  @override
  String get update_library => 'Atualizar biblioteca';

  @override
  String get update_category => 'Atualizar categoria';

  @override
  String library_update_progress(Object cur, num failed, Object max) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: ' · $failed com falha',
      zero: '',
    );
    return '$cur / $max$_temp0';
  }

  @override
  String get library_update_running =>
      'Uma atualização da biblioteca já está em andamento';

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
  String get cover_save_failed => 'Não foi possível salvar a capa';

  @override
  String get cover_share_failed => 'Não foi possível compartilhar a capa';

  @override
  String get set_as_cover => 'Definir como capa';

  @override
  String get use_this_as_cover_art => 'Usar isso como arte de capa?';

  @override
  String get save => 'Salvar';

  @override
  String get picture_saved => 'Foto salva';

  @override
  String get picture_saved_to_photos => 'Imagem salva em Fotos';

  @override
  String get cover_updated => 'Capa atualizada';

  @override
  String get cover_removed => 'Capa removida';

  @override
  String cover_too_large(String size) {
    return 'A imagem da capa tem mais de 5 MB ($size MB), por isso foi ignorada.';
  }

  @override
  String get all => 'Todas';

  @override
  String tv_category_hidden(Object name) {
    return '“$name” ocultada · segure OK em “Todas” para mostrar de novo';
  }

  @override
  String get tv_no_hidden_categories => 'Não há categorias ocultas';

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
  String font_download_failed(String name) {
    return 'Não foi possível baixar a fonte $name';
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
      'Não tem efeito porque não há faixas de legenda neste vídeo';

  @override
  String get grid_size => 'Tamanho da grade';

  @override
  String n_per_row(Object n) {
    return '$n por linha';
  }

  @override
  String get horizontal_continious => 'Horizontal contínuo';

  @override
  String get edit_code => 'Editar código';

  @override
  String get subtitles_on_by_default => 'Ativar legendas';

  @override
  String get subtitles_on_by_default_info =>
      'Se desativado, os episódios começam sem legendas até você escolher uma faixa';

  @override
  String get use_libass => 'Legendas com estilo (ASS)';

  @override
  String get use_libass_info =>
      'Desenha as legendas com as próprias fontes, cores e posições. Desativado, todas são texto simples no seu estilo.';

  @override
  String get override_ass_subtitles => 'Usar meu estilo de legendas';

  @override
  String get override_ass_subtitles_info =>
      'Aplica seu tamanho e cores a todas as legendas, incluindo ASS. Desativado, as legendas usam o estilo padrão';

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
  String get storage => 'Armazenamento';

  @override
  String get cache_cleared => 'Cache limpo';

  @override
  String get clear_cache => 'Limpar cache';

  @override
  String get backup_source_accounts_info =>
      'As contas digitadas nas configurações de uma fonte só são salvas se o backup tiver senha';

  @override
  String get backup_keys_and_sign_ins => 'Chaves e logins';

  @override
  String get backup_keys_and_sign_ins_info =>
      'Rastreadores, cookies e chaves de tradutor, IA e voz';

  @override
  String get backup_keys_locked_note =>
      'O arquivo é protegido por senha. Ninguém o consegue abrir sem ela.';

  @override
  String get backup_lock_title => 'Proteger este backup';

  @override
  String get backup_lock_info =>
      'Ninguém consegue abrir o arquivo sem esta senha, nem mesmo para recuperar sua biblioteca. Guarde-a em um lugar seguro.';

  @override
  String get backup_use_saved_password => 'Usar a minha senha de backup';

  @override
  String get backup_creating => 'Criando o backup…';

  @override
  String get backup_opening => 'Abrindo o backup…';

  @override
  String get backup_locked_keys_info =>
      'Este backup contém chaves e logins. Digite a senha com que ele foi protegido.';

  @override
  String get backup_damaged =>
      'Este arquivo de backup está danificado ou incompleto.';

  @override
  String get backup_holds => 'Este backup contém:';

  @override
  String backup_sign_ins_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logins',
      one: '$count login',
    );
    return '$_temp0';
  }

  @override
  String backup_keys_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chaves',
      one: '$count chave',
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
    return '$what: $names';
  }

  @override
  String backup_cookies_of_sites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'os cookies de $count sites',
      one: 'os cookies de $count site',
    );
    return '$_temp0';
  }

  @override
  String backup_differs(String names) {
    return 'Este dispositivo tem outros para: $names.';
  }

  @override
  String get backup_keep_device => 'Manter os deste dispositivo';

  @override
  String get backup_use_file => 'Usar os do backup';

  @override
  String get backup_came_along => 'Restaurado:';

  @override
  String get backup_nothing_came => 'Nenhum login ou chave foi alterado.';

  @override
  String get backup_by_hand =>
      'Ainda falta fazer manualmente: parear de novo a sincronização, se você usa; baixar ou importar novamente seus capítulos, episódios e livros; e configurar o leitor de livros, cujas configurações cada dispositivo salva para si.';

  @override
  String get backup_keys_not_saved =>
      'Não foi possível salvar algumas chaves ou logins neste dispositivo. Digite-os de novo nas Configurações.';

  @override
  String get backup_password_missing =>
      'a senha não está neste dispositivo. Defina-a de novo em \"Backup e sincronização\".';

  @override
  String get create => 'Criar';

  @override
  String get downloads_are_limited_to_wifi =>
      'Os downloads estão limitados apenas ao Wi-Fi';

  @override
  String get android_proxy_server =>
      'Servidor proxy Android (M-Extension-Server)';

  @override
  String get get_sync_server => 'Obter servidor de sincronização aqui';

  @override
  String get undefined => 'Indefinido';

  @override
  String get remove_extensions_repo => 'Remover URL do repositório';

  @override
  String get url_cannot_be_empty => 'A URL não pode estar vazia';

  @override
  String get repo_url => 'Endereço do repositório';

  @override
  String get invalid_url_format => 'Formato de URL inválido';

  @override
  String get repo_url_hint =>
      'O índice de um repositório ou o endereço do site';

  @override
  String get invalid_repo_source => 'Fonte inválida - remova-a';

  @override
  String get clear_all_sources => 'Limpar todas as fontes';

  @override
  String get clear_all_sources_msg =>
      'Isso limpará completamente todas as fontes do aplicativo';

  @override
  String get clear_all_sources_confirm =>
      'Isso apaga todas as fontes, incluindo as extensões instaladas e as que você escreveu no editor de código. Não é possível desfazer. Continuar?';

  @override
  String get sources_cleared => 'Fontes apagadas!';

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
  String get source_not_added => 'A fonte não está instalada';

  @override
  String get chapter_has_no_text => 'Este capítulo não tem texto.';

  @override
  String get load_own_subtitles => 'Carregar suas próprias legendas...';

  @override
  String get search_subtitles => 'Pesquisar legendas online...';

  @override
  String get find_subtitles => 'Buscar legendas';

  @override
  String get subtitle_fits => 'Combina com este vídeo';

  @override
  String get subtitle_hearing => 'para surdos';

  @override
  String get subtitle_first_line => 'Primeira linha';

  @override
  String get subtitle_second_line => 'Segunda linha';

  @override
  String get subtitle_by_itself =>
      'Buscar automaticamente as legendas do próximo episódio';

  @override
  String get subtitle_word_timeout => 'sem resposta';

  @override
  String get subtitle_word_limit => 'limite';

  @override
  String get subtitle_word_refused => 'recusado';

  @override
  String get subtitle_word_unreachable => 'offline';

  @override
  String get subtitle_word_key => 'chave recusada';

  @override
  String get subtitle_switch_off => 'Desativar';

  @override
  String get subtitle_switch_on => 'Ativar';

  @override
  String get subtitle_add_key => 'Adicionar chave';

  @override
  String get subtitle_change_key => 'Trocar chave';

  @override
  String get subtitle_keys => 'Chaves das fontes de legendas';

  @override
  String get subtitle_key_added => 'Adicionada';

  @override
  String get subtitle_key_missing => 'Não adicionada';

  @override
  String get subtitle_key_unchecked =>
      'Salva, mas não foi possível verificar agora';

  @override
  String get subtitle_key => 'Chave';

  @override
  String get subtitle_second_delay => 'Atraso da segunda linha';

  @override
  String get learning_line_back => 'Linha anterior';

  @override
  String get learning_line_again => 'De novo';

  @override
  String get learning_line_next => 'Próxima linha';

  @override
  String get learning_hold_to_see => 'Segure para ver a linha';

  @override
  String get learning_all_lines => 'Todas as linhas';

  @override
  String get learning_search_lines => 'Buscar nas linhas';

  @override
  String get learning_timing => 'Sincronia';

  @override
  String get learning_tap_heard => 'Toque na linha que você ouve';

  @override
  String get learning_tap_heard_info =>
      'O vídeo continua. As legendas são deslocadas para que esta linha venha agora.';

  @override
  String learning_later(String seconds) {
    return 'Agora $seconds s mais tarde que no arquivo';
  }

  @override
  String learning_earlier(String seconds) {
    return 'Agora $seconds s mais cedo que no arquivo';
  }

  @override
  String get learning_lines_so_far =>
      'Esta legenda está dentro do vídeo, então as linhas aparecem conforme tocam';

  @override
  String get learning_lines_pictures =>
      'Estas legendas são imagens e não podem ser listadas';

  @override
  String get learning_lines_none => 'Nenhuma legenda ativada';

  @override
  String get learning_no_words => 'Nenhuma palavra encontrada aí';

  @override
  String get learning_read_failed => 'Não foi possível ler a imagem';

  @override
  String extension_notes(Object notes) {
    return 'Notas: $notes';
  }

  @override
  String get unsupported_repo =>
      'Este repositório não é um índice de extensões compatível.';

  @override
  String get adding_repo => 'Adicionando o repositório...';

  @override
  String get repo_unreachable =>
      'Não foi possível acessar o repositório. Verifique a conexão.';

  @override
  String get end_of_chapter => 'Fim do capítulo';

  @override
  String get chapter_completed => 'Capítulo concluído';

  @override
  String get continue_to_next_chapter => 'Continue para ler o próximo capítulo';

  @override
  String get no_next_chapter => 'Nenhum próximo capítulo';

  @override
  String get nothing_to_resume => 'Ainda não há nada para continuar';

  @override
  String get you_have_finished_reading => 'Você terminou de ler';

  @override
  String get return_to_the_list_of_chapters => 'Retornar à lista de capítulos';

  @override
  String get read_next => 'Ler em seguida';

  @override
  String get watch_next => 'Assistir em seguida';

  @override
  String count_left(int count) {
    return 'Faltam: $count';
  }

  @override
  String percent_left(int percent) {
    return 'Falta $percent%';
  }

  @override
  String n_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baixados',
      one: '$count baixado',
    );
    return '$_temp0';
  }

  @override
  String n_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não lidos',
      one: '$count não lido',
    );
    return '$_temp0';
  }

  @override
  String n_unwatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não assistidos',
      one: '$count não assistido',
    );
    return '$_temp0';
  }

  @override
  String get hwdec => 'Decodificador de hardware';

  @override
  String get enable_hardware_accel => 'Aceleração de hardware';

  @override
  String get enable_hardware_accel_info =>
      'Mude se os vídeos travarem, tiverem falhas ou o app fechar sozinho';

  @override
  String get track_library_navigate => 'Mostrar na biblioteca';

  @override
  String get track_library_add_confirm =>
      'Adicionar este título à sua biblioteca?';

  @override
  String get tracker_not_signed_in =>
      'Sem login. Faça login em Configurações > Rastreamento.';

  @override
  String tracker_linked(String tracker) {
    return 'Vinculado ao $tracker';
  }

  @override
  String mark_range_as_read(String range) {
    return 'Marcar $range como lidos';
  }

  @override
  String mark_range_as_watched(String range) {
    return 'Marcar $range como vistos';
  }

  @override
  String get tracker_unlink => 'Desvincular';

  @override
  String get tracker_not_on_list => 'Não está na sua lista';

  @override
  String get tracker_checking => 'Verificando sua lista…';

  @override
  String get tracker_check_failed => 'Não foi possível verificar sua lista';

  @override
  String tracker_add_as(String tracker) {
    return 'Adicionar ao $tracker como';
  }

  @override
  String tracker_at_episode(int number) {
    return 'Você está no episódio $number';
  }

  @override
  String tracker_at_chapter(int number) {
    return 'Você está no capítulo $number';
  }

  @override
  String get tracker_is_this_it => 'É esse?';

  @override
  String get tracker_link_it => 'Sim, vincular';

  @override
  String get tracker_search_another => 'Buscar outro';

  @override
  String get tracker_finished => 'Concluído';

  @override
  String get format_ona => 'Série web';

  @override
  String get format_movie => 'Filme';

  @override
  String get format_tv => 'Série de TV';

  @override
  String get format_special => 'Especial';

  @override
  String get format_music => 'Videoclipe';

  @override
  String get format_one_shot => 'One-shot';

  @override
  String get format_light_novel => 'Light novel';

  @override
  String get tracker_airing => 'Em exibição';

  @override
  String get tracker_not_out => 'Ainda não lançado';

  @override
  String tracker_aired_of(int aired, int count) {
    return '$aired de $count episódios';
  }

  @override
  String tracker_open_on(String tracker) {
    return 'Abrir no $tracker';
  }

  @override
  String get tracker_stop_info => 'Sua lista no site continua como está';

  @override
  String get tracker_remove_from_list => 'Remover da minha lista';

  @override
  String get tracker_remove_info =>
      'Exclui lá o status, a pontuação e as datas';

  @override
  String tracker_removed(String tracker) {
    return 'Removido da sua lista do $tracker';
  }

  @override
  String tracker_remove_failed(String tracker) {
    return 'Não foi possível remover da sua lista do $tracker';
  }

  @override
  String tracker_stopped(String tracker) {
    return 'Você parou de acompanhar no $tracker';
  }

  @override
  String tracker_season_entry(int number, String tracker) {
    return 'A temporada $number tem uma entrada própria no $tracker';
  }

  @override
  String get tracker_link => 'Vincular';

  @override
  String tracker_link_season(int number) {
    return 'Vincular a temporada $number';
  }

  @override
  String get tracker_link_all => 'Sim, vincular todas';

  @override
  String get tracker_link_all_seasons => 'Vincular todas as temporadas';

  @override
  String tracker_seasons_do_not_fit(String tracker) {
    return 'As temporadas no $tracker não batem com os episódios daqui';
  }

  @override
  String tracker_seasons_not_loaded(String tracker) {
    return 'As temporadas no $tracker não carregaram';
  }

  @override
  String tracker_season_entries(String tracker, int entries, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entradas',
      one: '$entries entrada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes episódios',
      one: '$episodes episódio',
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
    return 'Seu $here é o número $number de $season';
  }

  @override
  String tracker_your_number(String kind, int here, int number) {
    return 'Seu $here é o número $number';
  }

  @override
  String tracker_mark_before(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar as $count anteriores como concluídas',
      one: 'Marcar a anterior como concluída',
    );
    return '$_temp0';
  }

  @override
  String tracker_watched_up_to(int number) {
    return 'Aqui você assistiu até o $number';
  }

  @override
  String tracker_other_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outras temporadas',
      one: '$count outra temporada',
    );
    return '$_temp0';
  }

  @override
  String tracker_episode_range(int first, int last) {
    return '$first a $last';
  }

  @override
  String tracker_begins_at(int number) {
    return 'Começa no episódio $number';
  }

  @override
  String get tracker_begins_title => 'Começa no episódio';

  @override
  String tracker_later_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas posteriores',
      one: '$count temporada posterior',
    );
    return '$_temp0';
  }

  @override
  String tracker_earlier_seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas anteriores',
      one: '$count temporada anterior',
    );
    return '$_temp0';
  }

  @override
  String get tracker_tab_series_movies => 'Séries e filmes';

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
      'Os botões personalizados só funcionam com isto ativado. Toque para abrir Avançado.';

  @override
  String get mpv_info => 'Suporta scripts .js em mpv/scripts/';

  @override
  String get mpv_redownload => 'Restaurar arquivos do mpv';

  @override
  String get mpv_redownload_info =>
      'Substitui os arquivos de configuração antigos por novos';

  @override
  String get mpv_download =>
      'O mpv precisa dos arquivos de configuração dele. Adicionar agora?';

  @override
  String get mpv_reset_message =>
      'Isso substitui mpv.conf, input.conf, os shaders e os scripts pelos que vêm com o app. Suas alterações serão perdidas.';

  @override
  String get mpv_config_ready =>
      'Os arquivos de configuração do mpv estão prontos';

  @override
  String get mpv_config_folder_failed =>
      'Não foi possível abrir a pasta do mpv. Verifique se o app pode usar o armazenamento.';

  @override
  String get custom_buttons => 'Botões personalizados';

  @override
  String get custom_buttons_info =>
      'Execute código Lua com botões personalizados. Adicione apenas código em que confia';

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
  String get custom_buttons_js_code => 'Código Lua';

  @override
  String get custom_buttons_js_code_req => 'Código Lua obrigatório';

  @override
  String get custom_buttons_js_code_long => 'Código Lua (ao tocar e segurar)';

  @override
  String get custom_buttons_startup => 'Código Lua (na inicialização)';

  @override
  String get custom_buttons_add_warning =>
      'Este botão executa o código Lua abaixo no player de vídeo, que pode acessar seus arquivos e executar programas. Adicione-o apenas se confiar na origem deste link.';

  @override
  String get enable_gpu_next => 'Ativar gpu-next (apenas Android)';

  @override
  String get enable_gpu_next_info =>
      'Um novo mecanismo de renderização de vídeo';

  @override
  String get debanding => 'Debanding';

  @override
  String get debanding_none => 'Nenhum';

  @override
  String get use_yuv420p => 'Usar formato de pixel YUV420P';

  @override
  String get use_yuv420p_info =>
      'Pode corrigir telas pretas em alguns codecs de vídeo, também pode melhorar o desempenho às custas da qualidade';

  @override
  String get audio_preferred_languages => 'Idiomas preferidos';

  @override
  String get audio_languages_help =>
      'Um vídeo com várias faixas de áudio começa com o primeiro destes idiomas que tiver.';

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
  String get audio_channels_auto_safe => 'Auto (seguro)';

  @override
  String get audio_channels_mono => 'Mono';

  @override
  String get audio_channels_stereo => 'Estéreo';

  @override
  String get audio_channels_reverse_stereo => 'Estéreo invertido';

  @override
  String get volume_boost_cap => 'Limite de amplificação de volume';

  @override
  String get subtitle_delay => 'Atraso';

  @override
  String get subtitle_timing => 'Sincronia das legendas';

  @override
  String get timing => 'Sincronia';

  @override
  String get audio_delay => 'Atraso de áudio';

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
  String get stats_toggle => 'Mostrar/ocultar estatísticas';

  @override
  String stats_page(int page) {
    return 'Página de estatísticas $page';
  }

  @override
  String get clear_shaders => 'Remover shaders';

  @override
  String get video_fit => 'Ajustar';

  @override
  String get calendar_info =>
      'As datas vêm da fonte, do Bangumi ou do AniList. Quando não informam nenhuma, a data é estimada com base em lançamentos anteriores.';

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
      'Escolha limpar todas as entradas de mangá, anime e/ou novel';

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
  String get watch_order_incomplete => 'Alguns títulos podem estar faltando';

  @override
  String watch_order_season(int number) {
    return 'Temporada $number';
  }

  @override
  String watch_order_episode(int number) {
    return 'Episódio $number';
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
      'Remover pastas e arquivos locais da biblioteca';

  @override
  String get clear_local_library_msg =>
      'Isto removerá as pastas e arquivos da biblioteca. Os títulos das pastas mantêm o progresso de leitura e não voltam na próxima varredura. Os títulos importados são apagados junto com as cópias dos seus arquivos guardadas pelo app; os arquivos das suas pastas permanecem.';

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
      'Verificação da Cloudflare. Adicione um URL de contorno em Configurações > Fontes.';

  @override
  String tracker_token_expired(Object tracker) {
    return 'Token de $tracker expirou';
  }

  @override
  String get video_list_empty => 'A lista de vídeos está vazia';

  @override
  String get video_ended_early => 'O vídeo terminou antes da hora';

  @override
  String get show_controls => 'Mostrar controles';

  @override
  String get hide_controls => 'Ocultar controles';

  @override
  String could_not_launch_url(Object url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get text_align => 'Alinhamento do texto';

  @override
  String get text_align_left => 'Alinhar à esquerda';

  @override
  String get text_align_center => 'Centralizar';

  @override
  String get text_align_right => 'Alinhar à direita';

  @override
  String get text_align_justify => 'Justificar';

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
  String get remember_player_volume => 'Lembrar volume';

  @override
  String get picture_in_picture => 'Imagem em imagem';

  @override
  String get pip_on_leave => 'Imagem em imagem ao sair do app';

  @override
  String get pip_on_leave_info =>
      'Ao ir para a tela de início, o vídeo continua em uma janela pequena';

  @override
  String get keep_audio_in_background => 'Continuar o áudio em segundo plano';

  @override
  String get keep_audio_in_background_info =>
      'Quando você bloqueia o celular ou sai do app sem imagem em imagem, o som continua e a tela bloqueada o controla. Desativado, o vídeo pausa até você voltar.';

  @override
  String get remember_player_volume_subtitle =>
      'Iniciar cada episódio no volume em que o anterior terminou';

  @override
  String get remember_player_brightness => 'Lembrar brilho';

  @override
  String get dns_over_https => 'DNS-over-HTTPS (DoH)';

  @override
  String get dns_provider => 'Provedor DNS';

  @override
  String get tracked => 'Rastreado';

  @override
  String get auth_unlock_msg => 'Autentique-se para desbloquear Tabiyomi';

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
      'Tela bloqueada. Toque e segure, depois toque no cadeado para desbloquear.';

  @override
  String get security => 'Segurança';

  @override
  String get auth_to_change_security_setting =>
      'Autentique-se para alterar as configurações de segurança';

  @override
  String get auth_locked_out =>
      'Muitas tentativas. Aguarde um momento ou desbloqueie primeiro o dispositivo com o código.';

  @override
  String get auth_failed =>
      'Não foi possível confirmar a sua identidade. Tente novamente.';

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
  String get secure_screen_subtitle => 'Oculta o app no alternador de apps.';

  @override
  String get secure_screen_subtitle_android =>
      'Oculta o app no alternador de apps, em capturas e gravações de tela.';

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
  String get background_casting => 'Transmitindo para uma TV';

  @override
  String get background_cancel_downloads => 'Cancelar downloads';

  @override
  String get background_stop_update => 'Parar atualização';

  @override
  String get hide_notification_content => 'Ocultar conteúdo das notificações';

  @override
  String get hide_notification_content_subtitle =>
      'As notificações mostram o que o app está fazendo, sem citar séries ou capítulos';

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
  String get nav_layout_disabled => 'Desativado';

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
  String minutes_seconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get read_percentage => 'Percentual de leitura';

  @override
  String get watched_percentage => 'Percentual assistido';

  @override
  String get entries => 'Títulos';

  @override
  String get android_proxy_server_mihon => 'Servidor Proxy Android (Mihon)';

  @override
  String get android_proxy_server_mihon_description =>
      'Baixe e configure o servidor proxy necessário para usar extensões Mihon';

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
      'Não deu certo. Verifique a conexão e se é possível gravar na pasta e tente novamente.';

  @override
  String get proxy_server_ip_hint =>
      'IP do servidor (ex: 10.0.0.5 ou https://example.com)';

  @override
  String get not_configured => 'Não configurado';

  @override
  String get stop => 'Parar';

  @override
  String get webview => 'Visualização web';

  @override
  String get website => 'Site';

  @override
  String get sort_and_display => 'Ordem e exibição';

  @override
  String get groups => 'Grupos';

  @override
  String go_to_number(String number) {
    return 'Ir para o $number';
  }

  @override
  String get go_to_chapter => 'Ir para o capítulo';

  @override
  String get go_to_episode => 'Ir para o episódio';

  @override
  String get number_word => 'Número';

  @override
  String get go => 'Ir';

  @override
  String get not_installed => 'não instalada';

  @override
  String get read_more => 'Mais';

  @override
  String get read_less => 'Menos';

  @override
  String get tts => 'Conversão de texto em fala';

  @override
  String get tts_speed => 'Velocidade';

  @override
  String get tts_pitch => 'Tom';

  @override
  String get tts_read_on => 'Continuar lendo no próximo capítulo';

  @override
  String get tts_language => 'Linguagem';

  @override
  String get tts_stop => 'Parar';

  @override
  String get tts_play => 'Reproduzir';

  @override
  String get tts_pause => 'Pausar';

  @override
  String get tts_previous => 'Frase anterior';

  @override
  String get tts_next => 'Próxima frase';

  @override
  String tts_error(String message) {
    return 'A leitura em voz alta falhou: $message';
  }

  @override
  String book_gloss_download(String size) {
    return 'Baixar o dicionário para os significados ($size)';
  }

  @override
  String get story_so_far => 'A história até aqui';

  @override
  String get bar_story => 'História';

  @override
  String get story_who => 'Quem é?';

  @override
  String story_up_to_chapter(String chapter) {
    return 'Até o capítulo $chapter';
  }

  @override
  String story_first_seen(String chapter) {
    return 'aparece pela primeira vez no capítulo $chapter';
  }

  @override
  String get story_up_to_page => 'Até esta página';

  @override
  String story_last_read(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Lido há $weeks semanas',
      one: 'Lido há $weeks semana',
    );
    return '$_temp0';
  }

  @override
  String get story_all_places => 'Todos os trechos';

  @override
  String get story_ask_more => 'Perguntar mais';

  @override
  String get story_longer => 'Mais longo';

  @override
  String get story_nothing => 'Não há texto em que se basear até esta página';

  @override
  String story_sent(String service) {
    return '$service recebe partes do livro até esta página, o título e o autor, e suas perguntas.';
  }

  @override
  String get story_sent_free =>
      'O Google pode usar o que as chaves gratuitas enviam para melhorar seus produtos.';

  @override
  String get tts_dialogue_voice => 'Voz dos diálogos';

  @override
  String get tts_dialogue_voice_info => 'Outra voz para o que está entre aspas';

  @override
  String get tts_dialogue_voice_off => 'Uma só voz lê tudo';

  @override
  String tts_paragraph_progress(Object current, Object total) {
    return 'Parágrafo $current de $total';
  }

  @override
  String get tts_default => 'Padrão';

  @override
  String get tts_azure => 'Vozes do Azure';

  @override
  String get tts_azure_about =>
      'Vozes naturais, como Ava, Andrew, 晓晓 e 云希, com uma chave gratuita sua';

  @override
  String get tts_azure_key => 'Chave de voz';

  @override
  String get tts_azure_region => 'Região';

  @override
  String get tts_azure_check => 'Verificar';

  @override
  String tts_azure_ok(int count) {
    return 'A chave funciona: há $count vozes disponíveis.';
  }

  @override
  String tts_azure_usage(String used) {
    return 'Este mês: $used de 500 000 caracteres gratuitos';
  }

  @override
  String get tts_azure_help =>
      'Crie um recurso Speech no portal do Azure; o nível gratuito F0 inclui 500 000 caracteres por mês.';

  @override
  String tts_azure_fallback(String message) {
    return 'A voz do Azure não está disponível, por isso continua a do sistema: $message';
  }

  @override
  String get azure_fail_key =>
      'O Azure Speech recusou a chave. Verifique a chave e a região.';

  @override
  String get azure_fail_refused =>
      'O Azure Speech recusou a solicitação: a chave, a região ou os caracteres gratuitos do mês.';

  @override
  String get azure_fail_limit =>
      'A cota ou o limite de frequência do Azure Speech foi atingido.';

  @override
  String get azure_fail_voice =>
      'O Azure Speech não aceitou a solicitação; verifique se a voz existe nesta região.';

  @override
  String get azure_fail_timeout =>
      'O Azure Speech demorou demais para responder.';

  @override
  String get azure_fail_network =>
      'Não foi possível acessar o Azure Speech. Verifique a conexão e a região.';

  @override
  String azure_fail_other(String reason) {
    return 'O Azure Speech falhou: $reason';
  }

  @override
  String get azure_fail_list => 'O Azure Speech enviou uma lista ilegível.';

  @override
  String get azure_fail_no_audio => 'O Azure Speech não enviou áudio.';

  @override
  String get azure_fail_key_removed => 'A chave do Azure Speech foi removida.';

  @override
  String get tts_fail_refused => 'O sistema não aceitou o texto.';

  @override
  String get tts_fail_no_voice =>
      'Nenhuma voz está instalada neste dispositivo.';

  @override
  String tts_fail_keep_audio(String reason) {
    return 'Não foi possível salvar o áudio: $reason';
  }

  @override
  String get tts_fail_read_audio => 'Não foi possível ler o áudio.';

  @override
  String tts_fail_play_audio(String reason) {
    return 'Não foi possível reproduzir o áudio: $reason';
  }

  @override
  String no_images_in_folder(String path) {
    return 'Nenhuma imagem na pasta: $path';
  }

  @override
  String no_images_in_archive(String path) {
    return 'Nenhuma imagem no arquivo: $path';
  }

  @override
  String get book_not_a_book => 'Não é um arquivo de livro';

  @override
  String get book_no_package => 'Falta o documento do pacote';

  @override
  String book_part_unreadable(String part) {
    return 'Não é possível ler $part';
  }

  @override
  String image_not_loaded(String name) {
    return 'Imagem não carregada: $name';
  }

  @override
  String get webtoon_disable_zoom_out => 'Sem reduzir o zoom em tiras longas';

  @override
  String get webtoon_double_tap_zoom_enabled =>
      'Toque duplo para zoom no Webtoon';

  @override
  String get navigate_to_pan => 'Percorrer páginas ampliadas antes de virar';

  @override
  String get navigate_to_pan_subtitle =>
      'Virar a página percorre primeiro a página ampliada';

  @override
  String get split_wide_pages => 'Dividir páginas duplas';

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
  String get show_navigation_overlay_on_start =>
      'Mostrar zonas de navegação ao iniciar';

  @override
  String get reader_hide_threshold => 'Deslocamento que oculta os controles';

  @override
  String get reader_hide_threshold_highest => 'Mínimo (5 px)';

  @override
  String get reader_hide_threshold_high => 'Curto (13 px)';

  @override
  String get reader_hide_threshold_low => 'Longo (31 px)';

  @override
  String get reader_hide_threshold_lowest => 'Máximo (47 px)';

  @override
  String get error_no_pages_available => 'Erro: nenhuma página disponível';

  @override
  String get app_ui_scale => 'Tamanho do texto';

  @override
  String get app_ui_scale_subtitle =>
      'Aumenta ou reduz o texto, os botões e os ícones';

  @override
  String get allow_concurrent_downloads => 'Permitir downloads simultâneos';

  @override
  String get allow_concurrent_downloads_subtitle =>
      'Baixar de várias fontes ao mesmo tempo. Cada fonte continua recebendo um capítulo por vez.';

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
  String get something_went_wrong => 'Algo deu errado';

  @override
  String get failed_offline => 'Sem conexão com a internet';

  @override
  String get failed_offline_advice =>
      'Isto carrega sozinho quando você se conectar de novo.';

  @override
  String failed_not_answering(String name) {
    return '$name não está respondendo';
  }

  @override
  String get failed_not_answering_advice =>
      'Pode estar fora do ar por um momento. Não há nada de errado neste dispositivo.';

  @override
  String get startup_failed =>
      'Tabiyomi não conseguiu concluir a inicialização';

  @override
  String sources_with_no_results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes sem resultados',
      one: '$count fonte sem resultados',
    );
    return '$_temp0';
  }

  @override
  String sources_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes não carregaram',
      one: '$count fonte não carregou',
    );
    return '$_temp0';
  }

  @override
  String sources_answered(int done, int total) {
    return '$done de $total responderam';
  }

  @override
  String get no_titles_match => 'Nenhum título corresponde';

  @override
  String get search_by_hand => 'Procurar manualmente';

  @override
  String get change_try_another_name => 'Tente outro nome';

  @override
  String change_other_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes acharam outros títulos',
      one: '$count fonte achou outros títulos',
    );
    return '$_temp0';
  }

  @override
  String change_searching(String name, int count) {
    return '$name e mais $count ainda procurando';
  }

  @override
  String change_searching_one(String name) {
    return '$name ainda procurando';
  }

  @override
  String change_newest(String date) {
    return 'mais novo: $date';
  }

  @override
  String change_and(String list, String last) {
    return '$list e $last';
  }

  @override
  String change_only(String ranges) {
    return 'Só $ranges';
  }

  @override
  String change_lacks_episode(String number) {
    return 'Sem o episódio $number';
  }

  @override
  String change_lacks_chapter(String number) {
    return 'Sem o capítulo $number';
  }

  @override
  String change_has_episode(String number) {
    return 'Tem o seu episódio $number';
  }

  @override
  String change_has_chapter(String number) {
    return 'Tem o seu capítulo $number';
  }

  @override
  String change_at_episode(String number) {
    return 'Você está no episódio $number';
  }

  @override
  String change_at_chapter(String number) {
    return 'Você está no capítulo $number';
  }

  @override
  String get import_mode_title => 'Como deseja importar?';

  @override
  String get import_mode_message =>
      'Escolha mesclar este backup à biblioteca atual ou substituir a biblioteca inteira por ele.';

  @override
  String get import_mode_keep_existing => 'Mesclar';

  @override
  String get import_mode_keep_existing_subtitle =>
      'Adiciona séries novas e atualiza as correspondentes. Nada é removido da biblioteca atual, e as configurações e extensões ficam como estão.';

  @override
  String get import_mode_replace => 'Substituir';

  @override
  String get import_mode_replace_subtitle =>
      'Exclui toda a biblioteca atual e a substitui por este backup';

  @override
  String get replace_summary_title => 'Pronto para substituir sua biblioteca';

  @override
  String replace_summary_message(Object currentCount, Object backupCount) {
    return 'Isso exclui toda a biblioteca atual ($currentCount séries) e a substitui por $backupCount séries deste backup. Só é possível desfazer revertendo.';
  }

  @override
  String get replace_summary_confirm => 'Substituir';

  @override
  String replace_result_message(Object count) {
    return 'Biblioteca substituída pela do backup. Séries: $count.';
  }

  @override
  String get category_conflict_title => 'Categorias existentes encontradas';

  @override
  String get category_conflict_message =>
      'O backup tem categorias que você já tem. As marcadas recebem os títulos dele; os títulos das outras entram sem categoria.';

  @override
  String get source_conflict_title => 'Fontes não encontradas';

  @override
  String get source_conflict_message =>
      'Estas fontes do backup não correspondem a nenhuma extensão instalada. Mantenha o nome original (importado sem uma fonte funcionando) ou migre para uma extensão instalada, para que as séries possam ser atualizadas.';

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
    String _temp0 = intl.Intl.pluralLogic(
      newChapters,
      locale: localeName,
      other: '$newChapters capítulos novos serão adicionados',
      one: '$newChapters capítulo novo será adicionado',
    );
    return '$newSeries séries novas, $updatedSeries séries existentes serão atualizadas e $_temp0. Nada que já esteja na biblioteca será removido.';
  }

  @override
  String get import_summary_confirm => 'Importar';

  @override
  String restore_preview_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '$novels novel',
    );
    return '$manga mangá, $anime anime, $_temp0 neste backup.';
  }

  @override
  String restore_preview_local_books(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros locais',
      one: '$count livro local',
    );
    return '$_temp0.';
  }

  @override
  String restore_preview_local_folders(num count, Object folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros locais',
      one: '$count livro local',
    );
    return '$_temp0; pastas não configuradas aqui: $folders.';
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
      other: 'adicionados $newChapters capítulos novos',
      one: 'adicionado $newChapters capítulo novo',
    );
    return 'Importadas $newSeries séries novas, atualizadas $updatedSeries existentes, $_temp0.';
  }

  @override
  String get roll_back => 'Reverter';

  @override
  String get roll_back_confirm_message =>
      'Restaura a biblioteca para o ponto de segurança salvo logo antes desta alteração, desfazendo tudo o que ela fez.';

  @override
  String get restore_without_safety_copy_title => 'Sem cópia de segurança';

  @override
  String restore_without_safety_copy_message(String reason) {
    return 'Não foi possível salvar a biblioteca atual ($reason), então esta restauração não poderá ser revertida. Restaurar mesmo assim?';
  }

  @override
  String get restore_without_safety_copy_confirm => 'Restaurar mesmo assim';

  @override
  String get roll_back_done => 'Revertido para o estado anterior.';

  @override
  String get roll_back_undo_description => 'Antes de reverter';

  @override
  String get restoring_backup => 'Restaurando sua biblioteca…';

  @override
  String get roll_back_last_change => 'Reverter última alteração';

  @override
  String roll_back_last_change_subtitle(Object date, Object description) {
    return 'Ponto de restauração: $date — $description';
  }

  @override
  String roll_back_available_count(Object count) {
    return 'Alterações recentes que você pode reverter: $count';
  }

  @override
  String get delete_source_title => 'Excluir uma fonte e os seus títulos';

  @override
  String get delete_source_subtitle =>
      'Escolha uma fonte e remova todos os títulos dela na biblioteca, com os capítulos, downloads, histórico e rastreamento';

  @override
  String get delete_source_pick_title => 'Escolha uma fonte para excluir';

  @override
  String get delete_source_empty => 'Nenhuma fonte encontrada na biblioteca.';

  @override
  String delete_source_confirm_title(Object sourceName) {
    return 'Excluir $sourceName?';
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
      one: '$chapterCount capítulo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas do histórico',
      one: '$historyCount entrada do histórico',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de atualizações',
      one: '$updateCount entrada de atualizações',
    );
    return 'Isso exclui permanentemente $mangaCount títulos, $_temp0, $_temp1 e $_temp2. Os vínculos de rastreamento são mantidos. Só é possível desfazer revertendo.';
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
      other: '$chapterCount episódios',
      one: '$chapterCount episódio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      historyCount,
      locale: localeName,
      other: '$historyCount entradas do histórico',
      one: '$historyCount entrada do histórico',
    );
    String _temp2 = intl.Intl.pluralLogic(
      updateCount,
      locale: localeName,
      other: '$updateCount entradas de atualizações',
      one: '$updateCount entrada de atualizações',
    );
    return 'Isso exclui permanentemente $mangaCount títulos, $_temp0, $_temp1 e $_temp2. Os vínculos de rastreamento são mantidos. Só é possível desfazer revertendo.';
  }

  @override
  String get delete_source_also_remove_extension =>
      'Remover também a extensão instalada';

  @override
  String get delete_source_keep_history => 'Manter histórico de leitura';

  @override
  String get delete_source_keep_downloads => 'Manter registros de downloads';

  @override
  String get delete_source_button => 'Excluir';

  @override
  String delete_source_result_message(Object mangaCount, Object sourceName) {
    return 'Excluídos $mangaCount títulos de $sourceName.';
  }

  @override
  String delete_source_failed(String reason) {
    return 'Não foi possível excluir a fonte: $reason';
  }

  @override
  String get merge_manga_title => 'Unir títulos duplicados';

  @override
  String get merge_manga_subtitle =>
      'Encontra títulos com o mesmo nome em uma fonte, como depois de mesclar duas fontes, e os junta em um só';

  @override
  String get merge_manga_none_found =>
      'Não foram encontrados títulos provavelmente duplicados.';

  @override
  String get merge_manga_pick_title => 'Possíveis títulos duplicados';

  @override
  String get merge_manga_choose_primary_title =>
      'Em qual os outros devem ser mesclados?';

  @override
  String get merge_manga_choose_primary_message =>
      'Os outros são mesclados no que você escolher.';

  @override
  String get merge_manga_button => 'Mesclar';

  @override
  String merge_manga_result_message(num count, Object mangaName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unidos $count títulos duplicados em $mangaName.',
      one: 'Unido $count título duplicado em $mangaName.',
    );
    return '$_temp0';
  }

  @override
  String merge_manga_failed(String reason) {
    return 'Não foi possível unir os títulos: $reason';
  }

  @override
  String get merge_preview_title => 'Confirmar mesclagem';

  @override
  String merge_manga_preview_message(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters capítulos encontrados nas outras entradas. $duplicateChapters são duplicados e serão descartados (fica a cópia com progresso de leitura); $keptChapters serão adicionados. $duplicateTracks vínculos de rastreamento duplicados também serão descartados.';
  }

  @override
  String merge_manga_preview_message_episodes(
    Object totalChapters,
    Object duplicateChapters,
    Object keptChapters,
    Object duplicateTracks,
  ) {
    return '$totalChapters episódios encontrados nas outras entradas. $duplicateChapters são duplicados e serão descartados (fica a cópia com progresso de visualização); $keptChapters serão adicionados. $duplicateTracks vínculos de rastreamento duplicados também serão descartados.';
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
      'Erros detectados pelo app e uma forma de relatá-los';

  @override
  String get error_reports_empty => 'Nenhum erro registrado';

  @override
  String get error_reports_empty_hint =>
      'Os erros que o app captura ficam guardados aqui para que você possa relatá-los.';

  @override
  String get error_reports_likely_cause => 'Causa provável';

  @override
  String get error_cause_browser_check =>
      'A fonte está protegida pela Cloudflare e a verificação não passou. Abrir a fonte uma vez no navegador integrado geralmente resolve.';

  @override
  String get error_cause_network =>
      'O app não conseguiu acessar a rede ou a fonte estava inacessível.';

  @override
  String get error_cause_timeout =>
      'Uma solicitação demorou demais para ser respondida.';

  @override
  String get error_cause_certificate =>
      'Não foi possível estabelecer a conexão segura com a fonte.';

  @override
  String get error_cause_nested_write =>
      'Uma gravação no banco de dados foi executada dentro de outra. É um bug do app, não algo que você fez.';

  @override
  String get error_cause_database => 'O banco de dados recusou uma operação.';

  @override
  String get error_cause_file =>
      'Não foi possível ler ou gravar um arquivo, muitas vezes por causa de uma permissão de armazenamento.';

  @override
  String get error_cause_image =>
      'Não foi possível carregar uma imagem. A fonte pode precisar de cabeçalhos que a extensão não está enviando, ou o link pode ter expirado.';

  @override
  String get error_cause_unsupported =>
      'Algo que o app pediu não está implementado nesta plataforma.';

  @override
  String get error_cause_assumption =>
      'O app presumiu que havia algo que não estava lá. É um bug do app.';

  @override
  String get error_reports_report => 'Relatar no GitHub';

  @override
  String get error_reports_copy => 'Copiar';

  @override
  String get error_reports_copied => 'Copiado para a área de transferência';

  @override
  String get clear => 'Limpar';

  @override
  String get error_reports_extension_failure =>
      'Isto veio de uma extensão, não do Tabiyomi. As extensões são escritas e mantidas por quem gerencia o repositório de onde você instalou esta fonte, portanto a correção deve ser feita lá. O nome da fonte e o que você estava abrindo são detalhes úteis para enviar a eles.';

  @override
  String get error_reports_already_reported => 'Já relatado';

  @override
  String get error_reports_expected_failure =>
      'Geralmente é causado pela fonte ou rede e não pelo aplicativo: um link expirado, um servidor fora do ar ou uma queda de conexão. Vale a pena reportar apenas se continuar acontecendo em uma fonte que funciona em outros lugares.';

  @override
  String get share_unavailable_copied =>
      'O compartilhamento não está disponível nesta plataforma, então foi copiado para a área de transferência.';

  @override
  String get onboarding_title => 'Bem-vindo ao Tabiyomi';

  @override
  String get onboarding_language_title => 'Escolha seu idioma';

  @override
  String get onboarding_language_body =>
      'O Tabiyomi será exibido neste idioma. Você pode alterá-lo depois em Aparência.';

  @override
  String get onboarding_libraries_body =>
      'Escolha o que você lê e assiste. O resto fica oculto, e você pode mudar depois em Aparência.';

  @override
  String get onboarding_next => 'Avançar';

  @override
  String get onboarding_restore => 'Restaurar um backup';

  @override
  String get onboarding_pair => 'Parear com outro dispositivo';

  @override
  String get onboarding_coming_from =>
      'Você já usa o Tabiyomi, o Mangayomi ou o Mihon?';

  @override
  String get onboarding_open_files => 'Abrir arquivos';

  @override
  String get onboarding_local_folder => 'Adicionar pasta';

  @override
  String onboarding_local_existing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pastas já configuradas',
      one: '$count pasta já configurada',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_any_type =>
      'Mangá, anime e novels funcionam. Cada título vai para a biblioteca certa conforme o conteúdo.';

  @override
  String get onboarding_local_scanning => 'Analisando a pasta';

  @override
  String onboarding_local_found(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos encontrados',
      one: '$count título encontrado',
    );
    return '$_temp0';
  }

  @override
  String get onboarding_local_remove => 'Remover pasta';

  @override
  String get onboarding_local_in_downloads =>
      'Essa é a pasta de downloads do app. Adicioná-la cria uma segunda cópia local de uma biblioteca que o app já gerencia.';

  @override
  String get onboarding_local_empty =>
      'Nada encontrado. Escolha a pasta que contém as pastas de mangás, não um único mangá.';

  @override
  String get onboarding_repo_failed =>
      'Não foi possível ler o repositório. Verifique o endereço e sua conexão.';

  @override
  String get onboarding_repo_title => 'Adicionar fonte';

  @override
  String get onboarding_body =>
      'O Tabiyomi não tem fontes próprias. Adicione um repositório pelo endereço ou abra arquivos que já tenha.';

  @override
  String get onboarding_add => 'Adicionar repositório';

  @override
  String get onboarding_skip => 'Pular por enquanto';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_later =>
      'Pode adicionar um mais tarde nas Configurações, em Fontes.';

  @override
  String get onboarding_replay => 'Mostrar tela de boas-vindas';

  @override
  String get onboarding_replay_subtitle =>
      'Abre de novo a primeira tela, a que uma instalação nova mostra';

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
      one: '$count fonte',
    );
    return 'Você tem $_temp0 para isto, mas só as fixadas são pesquisadas.';
  }

  @override
  String get global_search_only_pinned_hint =>
      'Fixe uma ou desative \"Incluir apenas fontes fixadas\" em Configurações > Fontes.';

  @override
  String get global_search_all_nsfw =>
      'Todas as suas fontes para isto estão marcadas como NSFW e estão ocultas.';

  @override
  String get global_search_all_nsfw_hint =>
      'Ative as fontes NSFW em Configurações > Fontes para as pesquisar.';

  @override
  String get related_titles => 'Relacionados';

  @override
  String get related_none =>
      'Nenhum título relacionado encontrado para esta obra.';

  @override
  String get related_in_order => 'Em ordem';

  @override
  String get related_same_story => 'A mesma história';

  @override
  String get related_if_you_like => 'Se você gosta deste';

  @override
  String get related_you_are_here => 'Você está aqui';

  @override
  String get related_in_your_library => 'na sua biblioteca';

  @override
  String get related_seen => 'assistido';

  @override
  String get related_read => 'lido';

  @override
  String related_n_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assistidos',
      one: '$count assistido',
    );
    return '$_temp0';
  }

  @override
  String related_n_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lidos',
      one: '$count lido',
    );
    return '$_temp0';
  }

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
  String get auto_library_update_wifi_only => 'Somente no Wi-Fi';

  @override
  String get auto_library_update_wifi_only_subtitle =>
      'As atualizações automáticas e as verificações em segundo plano aguardam por Wi-Fi';

  @override
  String get library_update_restrictions => 'Pular ao atualizar';

  @override
  String get library_update_skip_ended =>
      'Encerradas, com todos os episódios ou capítulos aqui';

  @override
  String get library_update_skip_unread => 'Séries com capítulos não lidos';

  @override
  String get library_update_skip_not_started => 'Séries não iniciadas';

  @override
  String get library_update_restrictions_subtitle =>
      'Aplica-se a todas as atualizações da biblioteca. Categorias configuradas para pular atualizações também são deixadas de fora quando toda a biblioteca é atualizada. Um título encerrado ainda é verificado uma vez por mês.';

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
  String get speed_slider => 'Controle de velocidade';

  @override
  String get speed_step => 'Passo';

  @override
  String get speed_slowest => 'Mais lenta';

  @override
  String get speed_fastest => 'Mais rápida';

  @override
  String get player_sleep => 'Temporizador';

  @override
  String sound_chapter_of(int current, int total) {
    return 'capítulo $current de $total';
  }

  @override
  String audio_left_of_total(String left, String total) {
    return 'Faltam $left de $total';
  }

  @override
  String get sound_text_add => 'Adicionar o texto';

  @override
  String get sound_text_none => 'Ainda não há texto';

  @override
  String get sound_text_none_hint =>
      'Um arquivo de legendas com o mesmo nome ao lado do áudio é usado automaticamente.';

  @override
  String get sound_text_back => 'Voltar à voz';

  @override
  String get sound_text_bad => 'Nenhum texto encontrado nesse arquivo';

  @override
  String get sound_text_show => 'Mostrar o texto';

  @override
  String get sound_text_cover => 'Mostrar a capa';

  @override
  String get sound_text_replace => 'Substituir o texto';

  @override
  String get sound_text_remove => 'Remover o texto';

  @override
  String get sound_from_files => 'Do app Arquivos';

  @override
  String get sound_listen_elsewhere =>
      'Um iPhone ou Mac com a versão 26 ou posterior pode ouvir com um EPUB ou TXT do livro.';

  @override
  String get sound_listen_download => 'Baixe o áudio primeiro para ouvi-lo';

  @override
  String get sound_listening_this => 'Ouvindo este capítulo';

  @override
  String sound_listening(int percent) {
    return 'Ouvindo · $percent%';
  }

  @override
  String sound_listen_model(int percent) {
    return 'Preparando o idioma · $percent%';
  }

  @override
  String sound_listened(int percent) {
    return '$percent% ouvido';
  }

  @override
  String get sound_listen_go_on => 'Continuar ouvindo';

  @override
  String get sound_listen_stop => 'Parar de ouvir';

  @override
  String get sound_listen_no_match =>
      'As palavras do livro não foram encontradas neste áudio';

  @override
  String get sound_listen_system => 'Este aparelho não consegue ouvir';

  @override
  String get sound_listen_language =>
      'Este aparelho não consegue ouvir no idioma do livro';

  @override
  String get sound_listen_model_failed => 'Não foi possível obter o idioma';

  @override
  String get sound_listen_sound => 'Não foi possível ler o som deste arquivo';

  @override
  String get sound_listen_book_bad => 'Não foi possível ler esse livro';

  @override
  String get sound_listen_no_books =>
      'Não há livros EPUB ou TXT na biblioteca nem na pasta local';

  @override
  String get background_listening => 'Ouvindo um livro';

  @override
  String get sound_position => 'Posição';

  @override
  String sound_left_in_book(String time) {
    return 'Faltam $time no livro';
  }

  @override
  String sound_left_in_file(String time) {
    return 'Faltam $time neste arquivo';
  }

  @override
  String get more_settings => 'Mais configurações';

  @override
  String get player_skip => 'Pular';

  @override
  String get player_full => 'Tela cheia';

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
  String get share_backup_file => 'Compartilhar arquivo de backup do Tabiyomi';

  @override
  String get close => 'Fechar';

  @override
  String get cloudflare_bypass_proxy => 'Proxy para contornar Cloudflare';

  @override
  String get custom_doh_url => 'URL DoH personalizada';

  @override
  String get custom_doh_url_helper =>
      'Um endereço https de um servidor DNS-over-HTTPS, como https://example.com/dns-query';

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
  String get mark_previous_as_seen => 'Marcar anteriores como assistidos';

  @override
  String get mark_all_as_seen => 'Marcar tudo como assistido';

  @override
  String get marked_as_unread => 'Marcado como não lido';

  @override
  String get marked_as_seen => 'Marcado como assistido';

  @override
  String get marked_as_unseen => 'Marcado como não assistido';

  @override
  String titles_marked_seen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como assistidos',
      one: '$count título marcado como assistido',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como não assistidos',
      one: '$count título marcado como não assistido',
    );
    return '$_temp0';
  }

  @override
  String get bookmark => 'Marcar';

  @override
  String get remove_bookmark => 'Remover marcação';

  @override
  String get previous_chapter => 'Capítulo anterior';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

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
  String get repository_not_answering => 'sem resposta';

  @override
  String get repositories_note =>
      'Um endereço basta: o que ele tiver de mangá, anime e novels aparece em Procurar';

  @override
  String n_updates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações',
      one: '$count atualização',
    );
    return '$_temp0';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get set_as_default => 'Definir como padrão';

  @override
  String get change_display_mode => 'Alterar modo de exibição';

  @override
  String get activity => 'Atividade';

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
  String get current_episode => 'Episódio atual';

  @override
  String get series => 'Séries';

  @override
  String get chapters_read => 'Capítulos lidos';

  @override
  String get read_or_seen => 'Lidos ou assistidos';

  @override
  String get time_spent => 'Tempo gasto';

  @override
  String get search_settings => 'Pesquisar configurações';

  @override
  String get settings_changed_lately => 'Alterados há pouco';

  @override
  String reading_mode_for(String name) {
    return 'Modo de leitura para $name';
  }

  @override
  String get use_default => 'Usar o padrão';

  @override
  String default_manga_is(String name) {
    return 'Padrão para mangá: $name';
  }

  @override
  String default_strip_is(String name) {
    return 'Padrão para tiras longas: $name';
  }

  @override
  String get set_default_manga => 'Definir como padrão para mangá';

  @override
  String get set_default_strip => 'Usar como padrão em tiras longas';

  @override
  String get is_default_manga => 'Este é o padrão para mangá';

  @override
  String get is_default_strip => 'Este é o padrão para tiras longas';

  @override
  String get reading_mode_manga => 'Modo de leitura para mangá';

  @override
  String get reading_mode_strips => 'Modo de leitura para tiras longas';

  @override
  String get reading_mode_strips_info =>
      'Para webtoons, manhwa e outros com páginas muito altas';

  @override
  String get page_options => 'Opções da página';

  @override
  String get page_layout => 'Layout de página e zoom';

  @override
  String get all_reader_settings => 'Todas as configurações do leitor';

  @override
  String get undo => 'Desfazer';

  @override
  String history_lines_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removidos do histórico',
      one: 'Removido do histórico',
    );
    return '$_temp0';
  }

  @override
  String get view => 'Ver';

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
      'Encontre um título em Explorar e adicione à sua biblioteca.';

  @override
  String get resume_all_downloads => 'Retomar todos os downloads';

  @override
  String get download_failed => 'Falhou';

  @override
  String get download_subtitles_missing => 'Legendas não baixadas';

  @override
  String get download_danmaku_missing => 'Danmaku não baixado';

  @override
  String get download_extras_missing => 'Legendas e danmaku não baixados';

  @override
  String get download_all => 'Baixar tudo';

  @override
  String n_chapters_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila',
      one: '$count capítulo na fila',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios na fila',
      one: '$count episódio na fila',
    );
    return '$_temp0';
  }

  @override
  String queued_of_titles(String chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    return '$chapters de $_temp0 na fila';
  }

  @override
  String n_selected(int count) {
    return 'Selecionados: $count';
  }

  @override
  String get settings_appearance_summary =>
      'Tema, paleta, navegação, tipografia';

  @override
  String get settings_novel_reader_summary =>
      'Fonte, controles, voz alta, pesquisa';

  @override
  String get learning => 'Aprendizado';

  @override
  String get settings_learning_summary => 'Palavras em vídeos, mangás e livros';

  @override
  String get learning_videos => 'Vídeos';

  @override
  String get learning_tap_word => 'Tocar em uma palavra';

  @override
  String get learning_tap_word_info =>
      'Em uma legenda; o vídeo espera enquanto isso';

  @override
  String get learning_line_buttons => 'Botões de fala';

  @override
  String get learning_line_buttons_info =>
      'Fala anterior, repetir e próxima, na barra';

  @override
  String get learning_hidden_line => 'Fala oculta';

  @override
  String get learning_hidden_line_info => 'Coberta até você segurar';

  @override
  String get learning_second_subtitle => 'Segunda legenda';

  @override
  String get learning_plain_subtitles => 'Tirar nomes e [sons]';

  @override
  String get learning_hold_bubble => 'Segurar um balão';

  @override
  String get learning_hold_bubble_info => 'Lê as palavras e abre o cartão';

  @override
  String get learning_hold_bubble_google =>
      'O Google Lens lê as palavras, por isso recebe a página';

  @override
  String get learning_picture_reader => 'As palavras são lidas por';

  @override
  String get learning_picture_reader_info =>
      'A imagem é enviada ao Google Lens';

  @override
  String learning_this_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'Este iPhone',
      'ipad': 'Este iPad',
      'computer': 'Este computador',
      'other': 'Este dispositivo',
    });
    return '$_temp0';
  }

  @override
  String get learning_books => 'Livros';

  @override
  String get learning_hard_words => 'Significado sobre as palavras difíceis';

  @override
  String get learning_hard_words_info =>
      'Para palavras em inglês mais raras do que as que você conhece';

  @override
  String learning_hard_words_beyond(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Além das $countString palavras mais comuns';
  }

  @override
  String get learning_story => 'Quem é, a história até aqui';

  @override
  String get learning_story_info => 'Pergunta à sua IA, só até a sua página';

  @override
  String get learning_words => 'Palavras';

  @override
  String get settings_player_summary => 'Reprodução, legendas, áudio, Danmaku';

  @override
  String get settings_downloads_summary =>
      'Local, pastas locais, armazenamento';

  @override
  String get settings_tracking_summary => 'MyAnimeList, AniList, Kitsu e mais';

  @override
  String get settings_browse_summary => 'Extensões, repositórios, rede';

  @override
  String get settings_security_summary => 'Bloqueio do app, tela segura';

  @override
  String get settings_about_summary =>
      'Versão, atualizações, relatórios de erro';

  @override
  String minutes_left(int minutes) {
    return '≈ $minutes min restantes';
  }

  @override
  String downloads_not_loaded(String names) {
    return 'Ainda não carregados: $names. Abra um título para carregá-lo.';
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
  String seconds_short(num n) {
    return '$n s';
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Remover $n títulos e seus históricos? Não dá para desfazer.',
      one: 'Remover $n título e seu histórico? Não dá para desfazer.',
    );
    return '$_temp0';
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
  String get update_hint_ios =>
      'A página da versão abre no navegador: baixe o arquivo .ipa de lá, depois assine e instale.';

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
      other: '$count títulos não puderam ser atualizados',
      one: '$count título não pôde ser atualizado',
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
      other: '$count títulos acompanhados',
      one: '$count título acompanhado',
      zero: 'Nada acompanhado ainda',
    );
    return '$_temp0';
  }

  @override
  String get no_tracker_connected => 'Nenhum rastreador conectado';

  @override
  String get no_tracker_connected_message =>
      'Veja aqui suas listas do AniList, MyAnimeList ou Kitsu.';

  @override
  String get edit_metadata => 'Editar metadados';

  @override
  String get group_app => 'App';

  @override
  String n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes',
      one: '$count fonte',
      zero: 'Sem fontes',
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
  String get autoplay_next_file => 'Reproduzir próximo arquivo automaticamente';

  @override
  String get autoplay_next_file_info => 'Nos audiolivros';

  @override
  String get next_file => 'Próximo arquivo';

  @override
  String get previous_file => 'Arquivo anterior';

  @override
  String next_file_in(int seconds) {
    return 'Próximo arquivo em $seconds s';
  }

  @override
  String get stay_on_this_file => 'Ficar neste arquivo';

  @override
  String get sleep_file_end => 'Fim do arquivo';

  @override
  String get file_ended_early => 'O arquivo terminou antes da hora';

  @override
  String get audio_track => 'Faixa de áudio';

  @override
  String track_number(int number) {
    return 'Faixa $number';
  }

  @override
  String skip_time(String time) {
    return 'Pular $time';
  }

  @override
  String get back_and_forward => 'Voltar e avançar';

  @override
  String cast_unplayable_file(String device) {
    return '$device não conseguiu reproduzir este arquivo';
  }

  @override
  String cast_play_on(String device) {
    return 'Reproduzir em $device';
  }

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
  String get trailer => 'Trailer';

  @override
  String get obsolete => 'Obsoleto';

  @override
  String get group_reading => 'Leitura';

  @override
  String get group_reading_watching => 'Leitura e exibição';

  @override
  String get novel_reader => 'Leitor de novels';

  @override
  String get all_languages => 'Todos os idiomas';

  @override
  String get read_count => 'Lidos';

  @override
  String get watched_count => 'Assistidos';

  @override
  String get heard_count => 'Ouvido';

  @override
  String get unheard => 'Não ouvido';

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
  String get shortcut_press_key =>
      'Pressione uma tecla para substituir as atuais…';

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
  String get track_change_match => 'Vincular outra entrada';

  @override
  String get track_remove => 'Parar de acompanhar aqui';

  @override
  String get track_remove_local_msg =>
      'O status, o progresso, a nota e as datas serão excluídos deste dispositivo';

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
  String device_sync_host_elsewhere(String taken, String port) {
    return 'A porta $taken está em uso, então por enquanto o host escuta na $port. Os dispositivos pareados voltam a encontrá-lo quando ele voltar para a $taken.';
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
      'Pareie com o dispositivo que hospeda a sincronização ou com um servidor de sincronização seu. Um dispositivo mostra o QR code dele em Adicionar um dispositivo.';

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
  String get device_sync_link_title => 'Parear com este dispositivo?';

  @override
  String device_sync_link_message(String host) {
    return 'Sua biblioteca, histórico e configurações serão compartilhados com $host. Pareie só com um dispositivo seu.';
  }

  @override
  String history_sync_trouble(String date) {
    return 'A sincronização não funciona desde $date';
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
    return '$chapter, lido';
  }

  @override
  String history_line_watched(String chapter) {
    return '$chapter, assistido';
  }

  @override
  String history_line_next(String chapter, String next) {
    return '$chapter, próximo: $next';
  }

  @override
  String n_new(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos',
      one: '$count novo',
    );
    return '$_temp0';
  }

  @override
  String next_named(String name) {
    return 'próximo: $name';
  }

  @override
  String get upcoming => 'Em breve';

  @override
  String get tomorrow => 'Amanhã';

  @override
  String get upcoming_episode => 'Episódio novo';

  @override
  String get upcoming_chapter => 'Capítulo novo';

  @override
  String release_out_not_at(String source) {
    return 'Já saiu, ainda não está em $source';
  }

  @override
  String get release_looking => 'Procurando…';

  @override
  String get release_not_there => 'Ainda não está lá';

  @override
  String get release_there => 'Está lá';

  @override
  String get release_other_sources => 'Outras fontes';

  @override
  String get release_no_other_source => 'Nenhuma outra fonte tem';

  @override
  String get nothing_upcoming => 'Ainda não há nada previsto';

  @override
  String get nothing_that_day => 'Nada neste dia';

  @override
  String get show_all_days => 'Mostrar todos os dias';

  @override
  String get no_fixed_day => 'Sem dia fixo';

  @override
  String get no_dates_known => 'Ainda não há datas conhecidas';

  @override
  String get around_this_day => 'por volta deste dia';

  @override
  String last_on(String date) {
    return 'o último em $date';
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
      other: 'Mais ou menos a cada $n dias',
      one: 'Mais ou menos todo dia',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais ou menos a cada $n semanas',
      one: 'Mais ou menos toda semana',
    );
    return '$_temp0';
  }

  @override
  String about_every_n_months(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais ou menos a cada $n meses',
      one: 'Mais ou menos todo mês',
    );
    return '$_temp0';
  }

  @override
  String get when_new_episodes => 'Quando saem novos episódios';

  @override
  String get when_new_chapters => 'Quando saem novos capítulos';

  @override
  String get release_worked_out => 'Calculado pelo app';

  @override
  String release_weekly(String day) {
    return 'cada $day';
  }

  @override
  String release_at_time(String days, String time) {
    return '$days às $time';
  }

  @override
  String release_from(String when, String source) {
    return '$when, segundo $source.';
  }

  @override
  String release_from_only(String source) {
    return 'Segundo $source.';
  }

  @override
  String release_calendar(String name) {
    return 'o calendário do $name';
  }

  @override
  String release_next(String list) {
    return 'A seguir: $list';
  }

  @override
  String release_number_on(int number, String date) {
    return '$number em $date';
  }

  @override
  String release_guessed_episodes(String when, int kept, int count) {
    return '$when, estimativa com base nos últimos $count episódios. $kept saíram no dia';
  }

  @override
  String release_guessed_chapters(String when, int kept, int count) {
    return '$when, estimativa com base nos últimos $count capítulos. $kept saíram no dia';
  }

  @override
  String get release_chosen => 'Nos dias que eu escolher';

  @override
  String get release_none => 'Não vai sair mais nada';

  @override
  String get release_none_info =>
      'Sai de “Em breve” e não busca mais novidades';

  @override
  String get release_time => 'Horário';

  @override
  String get release_any_time => 'Qualquer horário';

  @override
  String get release_how_often => 'Frequência';

  @override
  String every_n_weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n semanas',
      one: 'Toda semana',
    );
    return '$_temp0';
  }

  @override
  String release_every_weeks(int n, String day) {
    return 'A cada $n semanas: $day';
  }

  @override
  String release_every_month(int n) {
    return 'Todo mês no dia $n';
  }

  @override
  String release_about(String time) {
    return 'aprox. $time';
  }

  @override
  String get release_seems_over => 'Não se espera mais nada';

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
  String get device_sync_closed =>
      'O host não está aceitando novos dispositivos agora. Mostre um novo QR code no host e tente novamente.';

  @override
  String get device_sync_closed_by_codes =>
      'O pareamento foi encerrado após cinco códigos errados.';

  @override
  String get device_sync_code_expired => 'Este código expirou.';

  @override
  String get device_sync_new_code => 'Novo código';

  @override
  String get device_sync_unreachable =>
      'Não foi possível alcançar o host. Os dois dispositivos precisam estar na mesma rede.';

  @override
  String get device_sync_invite_info =>
      'No outro dispositivo, abra Configurações → Backup e sincronização → Sincronizar → Parear com um aparelho ou servidor e escaneie este código, ou cole o link. Ele funciona uma vez, por 5 minutos.';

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
  String get stop_syncing => 'Parar de sincronizar';

  @override
  String get device_sync_stop_host_title => 'Parar de hospedar?';

  @override
  String get stop_hosting => 'Parar de hospedar';

  @override
  String get device_sync_stop_host_message =>
      'Seus outros dispositivos não conseguem sincronizar até ele voltar. O que o host guardou continua neste dispositivo.';

  @override
  String get device_sync_scan_hint => 'Aponte a câmera para o QR code do host';

  @override
  String get device_sync_no_camera => 'Não é possível usar a câmera aqui';

  @override
  String get device_sync_camera_off => 'O acesso à câmera está desativado';

  @override
  String sync_refused(String what) {
    return 'A sincronização foi recusada por causa de $what. Atualize o Tabiyomi e o servidor de sincronização e tente novamente.';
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
  String get missing_episodes_info =>
      'Nenhum episódio desta série tem estes números. A fonte pode não tê-los, ou pode tê-los numerado de outra forma.';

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

  @override
  String get danmaku => 'Danmaku';

  @override
  String get danmaku_failed =>
      'Falha ao carregar os comentários. Toque para tentar novamente.';

  @override
  String get show_danmaku => 'Mostrar danmaku';

  @override
  String get show_danmaku_subtitle =>
      'Comentários flutuantes da fonte ou de outros sites';

  @override
  String get danmaku_outline => 'Contorno';

  @override
  String get danmaku_outline_none => 'Nenhum';

  @override
  String get danmaku_size => 'Tamanho';

  @override
  String get danmaku_area => 'Área';

  @override
  String get danmaku_density => 'Densidade';

  @override
  String get danmaku_hide_spam => 'Ocultar spam';

  @override
  String get danmaku_hide_types => 'Ocultar tipos de comentário';

  @override
  String get danmaku_scrolling => 'Deslizantes';

  @override
  String get danmaku_top => 'Superiores';

  @override
  String get danmaku_bottom => 'Inferiores';

  @override
  String get danmaku_repeats => 'Repetidos';

  @override
  String get include_danmaku => 'Incluir danmaku';

  @override
  String get downloading_file => 'Baixando o arquivo…';

  @override
  String get file_not_downloaded =>
      'Não foi possível baixar o arquivo. Verifique a conexão e tente novamente.';

  @override
  String book_file_missing(String folder) {
    return 'O arquivo não está em “$folder”: foi movido, renomeado ou excluído.';
  }

  @override
  String local_title_missing(String folder) {
    return 'Os arquivos não estão em “$folder”: foram movidos, renomeados ou excluídos. Seu progresso está salvo.';
  }

  @override
  String get local_missing_badge => 'Ausente';

  @override
  String get add_new_books_to => 'Adicionar livros novos a';

  @override
  String get keep_books_downloaded_tip =>
      'Os livros no iCloud Drive podem ser removidos deste dispositivo para liberar espaço e são baixados de novo ao abrir. Para mantê-los aqui, no app Arquivos toque e segure a pasta e escolha Manter Baixado.';

  @override
  String book_not_added(String folder) {
    return 'Não é possível acessar “$folder”, por isso nada foi adicionado. Escolha a pasta de novo em Configurações, Downloads e armazenamento.';
  }

  @override
  String book_folder_not_set_up(String folder) {
    return 'Não está neste dispositivo: a pasta “$folder” não está configurada aqui. Adicione a pasta onde está e o livro abre.';
  }

  @override
  String get book_still_downloading =>
      'O iCloud ainda está baixando o arquivo. Tente novamente daqui a pouco.';

  @override
  String get local_icloud_download_failed =>
      'O iCloud não conseguiu baixar este livro. Verifique a conexão e tente novamente.';

  @override
  String book_downloading(String name, String size) {
    return 'Baixando $name ($size)…';
  }

  @override
  String book_downloading_name(String name) {
    return 'Baixando $name…';
  }

  @override
  String book_format_unsupported(String format, String message) {
    return 'Os livros $format não são suportados: $message';
  }

  @override
  String get set_up_folders => 'Configurar pastas';

  @override
  String get repick_folder => 'Escolher pasta de novo';

  @override
  String book_already_there(String names) {
    return 'Já está na pasta de livros: $names';
  }

  @override
  String get import_volumes_title => 'Volumes de um só título?';

  @override
  String import_volumes_msg(int count, String name) {
    return 'Estes $count arquivos parecem volumes de “$name”. Adicione-os como um só título ou mantenha-os como livros separados.';
  }

  @override
  String get import_volumes_one => 'Um só título';

  @override
  String get import_volumes_separate => 'Livros separados';

  @override
  String delete_local_files_msg(String files) {
    return '$files é excluído da pasta. Desaparece em todos os dispositivos que compartilham a pasta e não é possível desfazer.';
  }

  @override
  String get added_to_library => 'Adicionado à biblioteca';

  @override
  String books_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livros adicionados',
      one: '$count livro adicionado',
    );
    return '$_temp0';
  }

  @override
  String adding_book(String name) {
    return 'Adicionando $name…';
  }

  @override
  String book_open_failed(String name, String reason) {
    return 'Não foi possível abrir $name: $reason';
  }

  @override
  String get pick_folder_hint =>
      'No seletor, entre na pasta que pretende e toque em Abrir';

  @override
  String get folders_unavailable =>
      'Nesta instalação não é possível escolher pastas';

  @override
  String folders_unavailable_why(String signed, String bundle) {
    return 'O seu serviço de assinatura assinou o Tabiyomi como $signed, mas o ID do próprio app é $bundle. O iOS só deixa um app abrir pastas e arquivos no local quando os dois coincidem, por isso aqui não é possível escolher pastas e abrir um livro do app Arquivos com o Tabiyomi falha. Em alternativa, coloque os livros na pasta do próprio Tabiyomi (Arquivos › No meu iPhone › Tabiyomi › local), que ele lê sozinho, ou adicione-os com Importar.';
  }

  @override
  String get show_in_files => 'Mostrar em Arquivos';

  @override
  String get remove_from_library => 'Remover da biblioteca';

  @override
  String get delete_file_everywhere => 'Excluir arquivo em todo o lado';

  @override
  String local_files_not_deleted(String titles) {
    return 'Não foi possível excluir alguns arquivos, por isso estes ficam na biblioteca: $titles';
  }

  @override
  String get keep_on_this_device => 'Manter neste dispositivo';

  @override
  String get also_delete_downloads => 'Excluir também os arquivos baixados';

  @override
  String get backup_restored => 'Backup restaurado';

  @override
  String get app_lock_turned_off_no_passcode =>
      'O bloqueio do app está desativado: este dispositivo não tem mais código nem biometria para desbloqueá-lo.';

  @override
  String get photos_access_denied =>
      'O Tabiyomi não pode adicionar a Fotos. Permita em Ajustes > Privacidade e Segurança > Fotos.';

  @override
  String get picture_not_saved => 'Não foi possível salvar a imagem';

  @override
  String get picture_not_available => 'A imagem ainda não carregou';

  @override
  String get downloads_stay_where_they_are =>
      'Os downloads já feitos ficam na pasta onde estão. O app continua a encontrá-los e excluí-los lá enquanto a pasta existir. Os novos vão para a pasta nova.';

  @override
  String get mark_previous_as_read => 'Marcar anteriores como lidos';

  @override
  String get already_downloaded_or_queued => 'Já baixado ou na fila';

  @override
  String get no_unread_to_download => 'Nada não lido para baixar';

  @override
  String get no_unwatched_to_download => 'Nada não assistido para baixar';

  @override
  String get no_chapters => 'Sem capítulos';

  @override
  String get no_episodes => 'Sem episódios';

  @override
  String get no_chapters_match_filters => 'Nada corresponde aos filtros';

  @override
  String get clear_filters => 'Limpar filtros';

  @override
  String get pull_to_refresh_chapters =>
      'Puxe para baixo para consultar a fonte novamente.';

  @override
  String get device_sync_invite_failed =>
      'Não foi possível abrir o pareamento. Verifique se este dispositivo é o host e tente novamente.';

  @override
  String tracker_update_pending(String tracker) {
    return 'Não foi possível atualizar $tracker. É reenviado quando o app abrir ou a rede voltar.';
  }

  @override
  String get tracker_not_sent_yet =>
      'Progresso ainda não enviado: é reenviado quando o app abrir ou a rede voltar';

  @override
  String tracker_login_failed(String tracker) {
    return 'Não foi possível fazer login no $tracker. Tente novamente.';
  }

  @override
  String get shelf_search_results => 'Resultados da pesquisa';

  @override
  String get shelf_continue_watching_series => 'Continuar assistindo a séries';

  @override
  String get shelf_continue_watching_movies => 'Continuar assistindo a filmes';

  @override
  String get shelf_watchlist_series => 'Séries para assistir';

  @override
  String get shelf_watchlist_movies => 'Filmes para assistir';

  @override
  String get shelf_trending_series => 'Séries em alta';

  @override
  String get shelf_trending_movies => 'Filmes em alta';

  @override
  String get shelf_popular_series => 'Séries populares';

  @override
  String get shelf_popular_movies => 'Filmes populares';

  @override
  String get shelf_top_series => 'Melhores séries de sempre';

  @override
  String get shelf_top_movies => 'Melhores filmes de sempre';

  @override
  String get shelf_airing_series => 'Séries em exibição';

  @override
  String get shelf_airing_anime => 'Animes em exibição';

  @override
  String get shelf_popular_anime => 'Animes populares';

  @override
  String get shelf_upcoming_anime => 'Animes que vão estrear';

  @override
  String get shelf_latest_anime => 'Animes mais recentes';

  @override
  String get shelf_best_rated_anime => 'Animes mais bem avaliados';

  @override
  String get shelf_trending_anime => 'Animes em alta';

  @override
  String get shelf_continue_reading => 'Continuar lendo';

  @override
  String get shelf_popular_manga => 'Mangás populares';

  @override
  String get shelf_top_manga => 'Melhores mangás';

  @override
  String get shelf_top_manhwa => 'Melhores manhwas';

  @override
  String get shelf_top_manhua => 'Melhores manhuas';

  @override
  String get shelf_upcoming_manga => 'Mangás que vão estrear';

  @override
  String get shelf_trending_manga => 'Mangás em alta';

  @override
  String get shelf_latest_manga => 'Mangás mais recentes';

  @override
  String get shelf_best_rated_manga => 'Mangás mais bem avaliados';

  @override
  String get shelf_trending_novels => 'Novels em alta';

  @override
  String get shelf_popular_novels => 'Novels populares';

  @override
  String get shelf_best_rated => 'Mais bem avaliadas';

  @override
  String get shelf_most_read => 'Mais lidas';

  @override
  String repositories_not_read(String names) {
    return 'Não foi possível ler: $names';
  }

  @override
  String extensions_updated(String names) {
    return 'Extensões atualizadas: $names';
  }

  @override
  String extensions_not_updated(String names) {
    return 'Não foi possível atualizar: $names';
  }

  @override
  String get pull_to_refresh_extensions =>
      'Puxe para baixo para ler os repositórios de novo.';

  @override
  String get check_for_extension_updates_subtitle =>
      'Lê os repositórios ao abrir o app. Puxe para baixo na aba Extensões para lê-los agora.';

  @override
  String get android_proxy_description =>
      'Opcional: o endereço de um dispositivo com o M-Extension-Server, para executar extensões do Mihon nele.';

  @override
  String get delete_cookies_message =>
      'Isso encerra sua sessão no site desta fonte dentro do app.';

  @override
  String get uninstall_extension_detail =>
      'As configurações e os logins da extensão são removidos. Os títulos na biblioteca continuam.';

  @override
  String get needs_page_tap_zones =>
      'Ative “Tocar nas laterais para virar a página” para usar isto.';

  @override
  String get auto_library_update_when =>
      'Procura capítulos novos na biblioteca quando o app abre ou volta, depois de passado este tempo. Nunca é executado com o app fechado.';

  @override
  String get user_agent_reset_hint => 'Deixe vazio para voltar ao padrão.';

  @override
  String get paused => 'Em pausa';

  @override
  String get queued => 'Na fila';

  @override
  String get download_empty_chapter => 'A fonte enviou um capítulo vazio';

  @override
  String get drag_to_reorder => 'Arraste para reordenar';

  @override
  String get bar_mark_read => 'Lido';

  @override
  String get bar_mark_unread => 'Não lido';

  @override
  String get bar_mark_seen => 'Visto';

  @override
  String get bar_mark_unseen => 'Não visto';

  @override
  String get bar_mark_previous => 'Anteriores';

  @override
  String get bar_unbookmark => 'Desmarcar';

  @override
  String get bar_buttons_title => 'Botões da barra';

  @override
  String get bar_buttons_help =>
      'Arraste para mudar a ordem. O que estiver desativado continua em ⋮, no topo.';

  @override
  String get bar_buttons_help_player =>
      'Arraste para mudar a ordem. O que estiver desativado continua nas configurações.';

  @override
  String get bar_buttons_help_remote =>
      'Use as setas para mudar a ordem. O que estiver desativado continua em ⋮, no topo.';

  @override
  String get bar_names => 'Nomes abaixo dos botões';

  @override
  String get bar_names_info => 'Nos leitores e no player';

  @override
  String get bar_always_there => 'sempre visível';

  @override
  String get bar_pages => 'Páginas';

  @override
  String get bar_mode => 'Modo';

  @override
  String get bar_crop => 'Cortar';

  @override
  String get bar_double => 'Dupla';

  @override
  String get bar_save_page => 'Salvar a página';

  @override
  String get bar_web => 'Web';

  @override
  String reader_read_from(String group) {
    return 'Ler de $group';
  }

  @override
  String get reader_read_copy => 'Ler a outra cópia';

  @override
  String get delete_all_downloads => 'Excluir todos os downloads';

  @override
  String get delete_all_downloads_message =>
      'Todos os capítulos e episódios baixados são excluídos deste dispositivo e a fila de download é esvaziada. Os títulos ficam na biblioteca.';

  @override
  String get downloads_deleted => 'Downloads excluídos';

  @override
  String get local_folders_read => 'Pastas locais lidas de novo';

  @override
  String local_folder_overlap(String name) {
    return 'Sobrepõe-se a $name, que já foi adicionada.';
  }

  @override
  String local_folder_access_restored(String name) {
    return 'Acesso a $name restabelecido.';
  }

  @override
  String get local_folder_cant_reach => 'Inacessível';

  @override
  String get local_folder_access_lost => 'Acesso perdido';

  @override
  String get local_folder_repick => 'Escolher de novo';

  @override
  String get local_folder_change_location => 'Mudar local';

  @override
  String get remove_local_folder => 'Remover pasta';

  @override
  String remove_local_folder_confirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ficam ocultos',
      one: '$count título fica oculto',
      zero: 'Nenhum título fica oculto',
    );
    return 'Os arquivos ficam onde estão. $_temp0 até a pasta voltar a ser adicionada.';
  }

  @override
  String local_folder_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get local_folders_all => 'Todas';

  @override
  String get local_empty_no_folder => 'Ainda não há pastas';

  @override
  String get local_empty_no_folder_msg =>
      'Adicione uma pasta com seus livros, mangás ou animes, ou abra um arquivo pelo app Arquivos.';

  @override
  String get local_empty_no_titles => 'Nada encontrado nas pastas';

  @override
  String get local_formats_novel =>
      'Os livros são lidos de arquivos EPUB, MOBI, AZW3, FB2 e TXT: um só ou uma pasta por título.';

  @override
  String get local_formats_novel_no_web =>
      'Os livros são lidos de arquivos EPUB e TXT: um só ou uma pasta por título. MOBI, AZW3 e FB2 não são compatíveis.';

  @override
  String get local_formats_manga =>
      'Cada título é uma pasta de capítulos: pastas de imagens ou arquivos CBZ, ZIP, CBT e TAR. As imagens são JPG, PNG e WebP.';

  @override
  String get local_formats_anime =>
      'Cada título é uma pasta de arquivos de vídeo (MP4, MKV, MOV, AVI, FLV, WMV ou MPEG) ou de áudio. Um audiolivro em um único arquivo (M4B, MP3, M4A, AAC, OGG, Opus ou FLAC) também pode ficar sozinho.';

  @override
  String get local_book_in_icloud =>
      'Este livro ainda está no iCloud e não está neste dispositivo.';

  @override
  String get local_book_in_icloud_short => 'No iCloud';

  @override
  String get local_book_cant_read => 'Ilegível';

  @override
  String local_book_unreadable_error(Object name, Object error) {
    return 'Não foi possível ler $name: $error';
  }

  @override
  String local_source_summary(int titles, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders pastas',
      one: '$folders pasta',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String get local_source_empty => 'Nada encontrado ainda';

  @override
  String get local_title_gone => 'Esse título não está mais nas suas pastas.';

  @override
  String local_folder_name_used(String name) {
    return 'Já existe uma pasta chamada $name.';
  }

  @override
  String get local_folder_name_invalid => 'Um nome não pode conter / nem \\';

  @override
  String get details => 'Detalhes';

  @override
  String get sync_pair_again =>
      'O host não reconhece mais este dispositivo. Pareie-o de novo com o host em Configurações > Backup e sincronização.';

  @override
  String get book_copy => 'Copiar';

  @override
  String get book_highlight => 'Destacar';

  @override
  String get book_note => 'Nota';

  @override
  String get book_go_to_note => 'Ir para a nota';

  @override
  String get book_copied => 'Copiado';

  @override
  String get book_lookup_copy_text => 'Copiar o texto selecionado';

  @override
  String book_cannot_open(String message) {
    return 'Não é possível abrir este livro: $message';
  }

  @override
  String get book_cannot_open_now =>
      'Não é possível abrir este livro neste momento.';

  @override
  String get book_format_not_supported =>
      'O leitor deste dispositivo só abre livros EPUB e TXT. Converta este livro para EPUB para lê-lo aqui.';

  @override
  String get book_back => 'Voltar';

  @override
  String book_back_to_page(String page) {
    return 'Voltar à página $page';
  }

  @override
  String get book_back_to_timer => 'Voltar para onde o temporizador começou';

  @override
  String get bar_listen => 'Ouvir';

  @override
  String get bar_rotate => 'Girar';

  @override
  String get bar_scroll => 'Rolar';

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
  String get book_highlights => 'Destaques';

  @override
  String get book_look => 'Temas e configurações';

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
    return 'Faltam $count min no capítulo';
  }

  @override
  String book_pages_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count páginas no capítulo',
      one: 'Falta $count página no capítulo',
    );
    return '$_temp0';
  }

  @override
  String book_time_left_book(String time) {
    return 'Faltam $time no livro';
  }

  @override
  String book_hours_minutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get book_status_cycle => 'Mostrar outro progresso';

  @override
  String get book_highlight_deleted => 'Destaque excluído';

  @override
  String get book_bookmark_removed => 'Marcador removido';

  @override
  String get book_incognito_not_saved =>
      'Incógnito: os destaques e as notas não são salvos.';

  @override
  String get book_underline => 'Sublinhar';

  @override
  String get book_color_yellow => 'Amarelo';

  @override
  String get book_color_green => 'Verde';

  @override
  String get book_color_blue => 'Azul';

  @override
  String get book_color_pink => 'Rosa';

  @override
  String get book_color_purple => 'Roxo';

  @override
  String get book_search_previous => 'Resultado anterior';

  @override
  String get book_search_next => 'Próximo resultado';

  @override
  String book_search_position(int current, int total) {
    return '$current de $total';
  }

  @override
  String get book_settings_reset => 'Configurações redefinidas';

  @override
  String get vocabulary_no_match => 'Nenhuma palavra salva corresponde';

  @override
  String vocabulary_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras excluídas',
      one: 'Palavra excluída',
    );
    return '$_temp0';
  }

  @override
  String get book_export => 'Exportar';

  @override
  String get book_no_bookmarks =>
      'Ainda não há marcadores. Toque no marcador no topo para marcar uma página.';

  @override
  String get book_no_highlights =>
      'Ainda não há destaques. Selecione texto para o destacar ou adicionar uma nota.';

  @override
  String get book_search_hint => 'Pesquisar neste livro';

  @override
  String book_go_to_page(String page) {
    return 'Ir para a página $page';
  }

  @override
  String book_go_to_chapter(String number) {
    return 'Ir para o capítulo $number';
  }

  @override
  String book_search_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '$count resultado',
      zero: 'Sem resultados',
    );
    return '$_temp0';
  }

  @override
  String get book_ios_dictionary => 'Dicionário do iOS';

  @override
  String get book_translate_into => 'Traduzir para';

  @override
  String get book_second_language => 'Segundo idioma';

  @override
  String book_second_language_for(String language) {
    return 'Para texto já em $language';
  }

  @override
  String get book_lookup => 'Procurar';

  @override
  String get book_device_language => 'Idioma do dispositivo';

  @override
  String get book_lookup_speak => 'Pronunciar';

  @override
  String get book_lookup_save => 'Salvar no Vocabulário';

  @override
  String get book_lookup_saved => 'Salva no Vocabulário';

  @override
  String get book_lookup_known => 'Já salva';

  @override
  String get book_lookup_saved_empty => 'Salva sem significado';

  @override
  String get book_lookup_removed => 'Removida do Vocabulário';

  @override
  String get book_lookup_try_part => 'Procurar só uma parte:';

  @override
  String book_lookup_needs_download(String languages) {
    return 'Traduzir $languages exige um download único; depois funciona offline.';
  }

  @override
  String get book_lookup_download => 'Baixar';

  @override
  String book_lookup_downloading(String languages) {
    return 'Preparando $languages para traduzir neste dispositivo';
  }

  @override
  String book_lookup_same(String language) {
    return 'Isso já está em $language. Escolha um segundo idioma para o qual traduzir.';
  }

  @override
  String get book_lookup_search_languages => 'Pesquisar idiomas';

  @override
  String get book_lookup_on_device => 'Neste dispositivo';

  @override
  String get book_lookup_recent => 'Recentes';

  @override
  String get book_lookup_all => 'Todos os idiomas';

  @override
  String get book_chapter_slow =>
      'Este capítulo está demorando demais para carregar.';

  @override
  String get book_lookup_instant =>
      'Abrir na hora o cartão da palavra pressionada';

  @override
  String get book_lookup_edge => 'Posição do cartão';

  @override
  String get book_lookup_auto => 'Auto';

  @override
  String get book_lookup_top => 'No topo';

  @override
  String get book_lookup_bottom => 'Embaixo';

  @override
  String get book_lookup_to_top => 'Mover o cartão para cima';

  @override
  String get book_lookup_to_bottom => 'Mover o cartão para baixo';

  @override
  String get book_lookup_in_sentence => 'Nesta frase';

  @override
  String get book_lookup_ask_meaning => 'Perguntar à IA o que significa aqui';

  @override
  String get book_lookup_find => 'Pesquisar neste livro';

  @override
  String get book_lookup_remove => 'Remover do Vocabulário';

  @override
  String get book_translate => 'Traduzir';

  @override
  String get book_dictionary => 'Dicionário';

  @override
  String get book_translator => 'Tradutor';

  @override
  String get book_lookup_translation => 'Tradução';

  @override
  String get book_lookup_back => 'Voltar';

  @override
  String get book_pronunciation => 'Pronúncia';

  @override
  String book_lookup_similar(String words) {
    return 'Semelhantes: $words';
  }

  @override
  String book_lookup_no_entry(String word) {
    return 'Nenhum dicionário tem “$word”.';
  }

  @override
  String book_lookup_no_entry_in(String word, String dictionary) {
    return 'Nenhum verbete para “$word” em $dictionary.';
  }

  @override
  String book_lookup_unreachable(String dictionary) {
    return 'Não foi possível acessar $dictionary. Verifique a conexão.';
  }

  @override
  String book_lookup_blocked(String dictionary) {
    return '$dictionary recusou a solicitação.';
  }

  @override
  String book_lookup_unreadable(String dictionary) {
    return '$dictionary respondeu, mas não foi possível ler a resposta.';
  }

  @override
  String get book_offline_missing =>
      'O dicionário offline ainda não está neste dispositivo.';

  @override
  String book_lookup_phrase(String phrase) {
    return 'Procurar $phrase';
  }

  @override
  String book_lookup_needs_key(String name) {
    return '$name precisa da sua chave: adicione-a em Tradutor nas configurações de pesquisa.';
  }

  @override
  String book_lookup_key_refused(String name, String detail) {
    return '$name recusou a chave$detail.';
  }

  @override
  String book_lookup_quota(String name, String detail) {
    return '$name: muitas solicitações ou cota esgotada$detail.';
  }

  @override
  String book_lookup_cannot_reach(String name) {
    return 'Não foi possível acessar $name.';
  }

  @override
  String book_lookup_timeout(String name) {
    return '$name não respondeu a tempo.';
  }

  @override
  String book_lookup_cannot_translate(String name, String languages) {
    return '$name não consegue traduzir $languages.';
  }

  @override
  String book_lookup_translate_error(String name, String detail) {
    return '$name não conseguiu traduzir isto$detail.';
  }

  @override
  String book_lookup_try(String name) {
    return 'Experimentar $name';
  }

  @override
  String get book_lookup_not_saved => 'Não foi possível salvar a palavra.';

  @override
  String get book_dictionary_cambridge_zh => 'Cambridge Inglês–Chinês';

  @override
  String get book_dictionary_cambridge_zh_short => 'Cambridge EN–ZH';

  @override
  String get book_dictionary_about_youdao => 'Bilíngue';

  @override
  String get book_dictionary_about_bing => 'Bilíngue, com exemplos';

  @override
  String get book_dictionary_about_cambridge_zh => 'Bilíngue, para estudantes';

  @override
  String get book_dictionary_about_offline => 'Offline, bilíngue';

  @override
  String get book_dictionary_about_cambridge => 'Para estudantes, com níveis';

  @override
  String get book_dictionary_about_oxford => 'Para estudantes';

  @override
  String get book_dictionary_about_longman => 'Para estudantes';

  @override
  String get book_dictionary_about_google => 'Definições curtas e sinônimos';

  @override
  String get book_dictionary_about_vocabulary =>
      'Explicado em palavras simples';

  @override
  String get book_dictionary_en => 'Dicionário de inglês';

  @override
  String get book_dictionary_zh => 'Dicionário de chinês';

  @override
  String get book_dictionaries => 'Dicionários';

  @override
  String get book_dictionary_other => 'Dicionário de outros idiomas';

  @override
  String get book_dictionaries_order_note =>
      'Responde o primeiro que estiver ativado. Quando ele não tem o verbete ou não pode ser acessado, os outros o substituem, nesta ordem.';

  @override
  String get book_offline_state_missing => 'Não baixado';

  @override
  String get book_lookup_card_settings => 'O cartão';

  @override
  String book_lookup_not_in(String dictionary, String other) {
    return 'Não está em $dictionary. De $other:';
  }

  @override
  String book_lookup_from(String why, String dictionary) {
    return '$why De $dictionary:';
  }

  @override
  String book_lookup_no_answer(String dictionaries) {
    return 'Sem resposta de $dictionaries.';
  }

  @override
  String get book_lookup_none_on =>
      'Todos os dicionários para esta palavra estão desativados.';

  @override
  String get book_lookup_did_you_mean => 'Quis dizer:';

  @override
  String get book_dictionary_about_apple =>
      'Da Apple, ativados nos Ajustes do iOS';

  @override
  String get book_dictionary_about_guifan => 'Chinês padrão, com inglês';

  @override
  String get book_dictionary_about_moedict =>
      'De Taiwan, inclui palavras antigas';

  @override
  String get book_dictionary_about_hanying => 'Bilíngue';

  @override
  String get book_dictionary_about_cedict =>
      'Offline, bilíngue · CC-CEDICT (CC BY-SA 4.0)';

  @override
  String get book_dictionary_about_baike => 'Enciclopédia';

  @override
  String get book_dictionary_about_wiktionary => 'Gratuito, muitos idiomas';

  @override
  String get book_lookup_google => 'Pesquisar no Google';

  @override
  String get book_translator_apple => 'Tradutor da Apple';

  @override
  String get book_translator_ai => 'Modelo de IA';

  @override
  String get book_translator_about_google => 'Gratuito, sem chave';

  @override
  String get book_translator_about_apple =>
      'Neste iPhone: o texto não sai dele';

  @override
  String get book_translator_about_deepl =>
      'A sua chave da API DeepL; o plano gratuito dá 500 000 caracteres por mês';

  @override
  String get book_translator_about_azure =>
      'A sua chave do Azure Translator; o nível gratuito dá 2 milhões de caracteres por mês';

  @override
  String get book_translator_about_ai =>
      'O serviço que o Perguntar à IA usa; também diz o que a palavra significa aqui';

  @override
  String get book_translator_key => 'Chave';

  @override
  String get book_translator_region => 'Região';

  @override
  String get book_translator_url => 'Endereço da API';

  @override
  String get book_translator_model => 'Modelo';

  @override
  String get book_translator_keys_stay =>
      'As chaves ficam no armazenamento seguro deste dispositivo. Não são sincronizadas e só um backup protegido por senha as pode incluir.';

  @override
  String get book_translator_show_key => 'Mostrar chave';

  @override
  String get book_translator_hide_key => 'Ocultar chave';

  @override
  String get book_translator_key_failed =>
      'Não foi possível salvar a chave neste dispositivo. Funciona até o app fechar.';

  @override
  String get book_form_possessive => 'possessivo';

  @override
  String get book_form_plural => 'plural';

  @override
  String get book_form_past => 'pretérito';

  @override
  String get book_form_past_participle => 'particípio passado';

  @override
  String get book_form_ing => 'particípio presente';

  @override
  String get book_form_third => 'terceira pessoa do singular';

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
    return 'Uma forma de $base';
  }

  @override
  String get book_lookup_more => 'Mais';

  @override
  String get book_lookup_less => 'Menos';

  @override
  String get book_offline_dictionary => 'Dicionário offline';

  @override
  String book_offline_delete_msg(String size) {
    return 'Excluir o dicionário offline? Será preciso baixá-lo de novo para usar ($size).';
  }

  @override
  String get book_offline_delete_failed =>
      'Não foi possível excluir o dicionário.';

  @override
  String book_offline_download(String size) {
    return 'Baixar ($size)';
  }

  @override
  String book_offline_downloading(int percent) {
    return 'Baixando… $percent%';
  }

  @override
  String get book_offline_failed => 'Não foi possível baixar o dicionário.';

  @override
  String get book_auto_slower => 'Mais lento';

  @override
  String get book_auto_faster => 'Mais rápido';

  @override
  String book_auto_wpm(int words) {
    return '$words ppm';
  }

  @override
  String get book_translate_paragraphs => 'Tradução sob os parágrafos';

  @override
  String get book_translate_paragraphs_about =>
      'Com o tradutor escolhido para procurar palavras';

  @override
  String get book_search_all_chapters => 'Pesquisar todos os capítulos';

  @override
  String get book_search_opened_only =>
      'Só foram pesquisados os capítulos baixados ou já abertos; os demais são buscados na fonte';

  @override
  String get book_pictures => 'Imagens';

  @override
  String book_picture_number(int number) {
    return 'Imagem $number';
  }

  @override
  String get book_no_pictures => 'Este livro não tem imagens.';

  @override
  String get book_no_pictures_opened =>
      'Não há imagens nos capítulos abertos até agora.';

  @override
  String get book_pictures_all_chapters => 'Procurar em todos os capítulos';

  @override
  String get book_pictures_opened_only =>
      'Só foram vistos os capítulos já abertos; os demais são obtidos da fonte';

  @override
  String get book_show_in_book => 'Mostrar no livro';

  @override
  String get vocabulary => 'Vocabulário';

  @override
  String get vocabulary_empty =>
      'As palavras que salvar no cartão de um livro aparecem aqui.';

  @override
  String get vocabulary_go_to_place => 'Ir para o local';

  @override
  String get vocabulary_book_gone =>
      'Esse livro não está mais na sua biblioteca.';

  @override
  String get vocabulary_all_books => 'Todos os livros';

  @override
  String get vocabulary_review => 'Revisar';

  @override
  String vocabulary_review_today(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras hoje',
      one: '$count palavra hoje',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_nothing => 'Nada para revisar';

  @override
  String vocabulary_review_waits(String when) {
    return 'Nada para revisar · próxima revisão: $when';
  }

  @override
  String vocabulary_review_next(String when) {
    return 'Próxima revisão: $when';
  }

  @override
  String get vocabulary_when_later => 'mais tarde hoje';

  @override
  String get vocabulary_when_tomorrow => 'amanhã';

  @override
  String vocabulary_when_day(String day) {
    return '$day';
  }

  @override
  String vocabulary_review_left(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count hoje',
      one: 'Falta $count hoje',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_show => 'Mostrar a resposta';

  @override
  String get review_again => 'De novo';

  @override
  String get review_hard => 'Difícil';

  @override
  String get review_good => 'Bom';

  @override
  String get review_easy => 'Fácil';

  @override
  String review_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_done => 'Concluído por hoje';

  @override
  String vocabulary_review_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras revisadas',
      one: '$count palavra revisada',
    );
    return '$_temp0';
  }

  @override
  String get vocabulary_review_more => 'Mais dez';

  @override
  String get anki_add => 'Adicionar ao Anki';

  @override
  String get anki_export => 'Exportar para o Anki';

  @override
  String get anki_added => 'Adicionado ao Anki';

  @override
  String anki_send(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count palavras novas',
      one: 'Enviar $count palavra nova',
    );
    return '$_temp0';
  }

  @override
  String anki_sent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras enviadas para o Anki',
      one: '$count palavra enviada para o Anki',
    );
    return '$_temp0';
  }

  @override
  String get anki_updated => 'Atualizado no Anki';

  @override
  String get anki_connect_missing =>
      'Abra o Anki com o suplemento AnkiConnect para adicionar cartões.';

  @override
  String get anki_mobile_missing =>
      'Instale o AnkiMobile para adicionar cartões.';

  @override
  String anki_failed(String error) {
    return 'O Anki não aceitou o cartão: $error';
  }

  @override
  String get anki_settings => 'Cartões do Anki';

  @override
  String get anki_button => 'Cartão com um toque';

  @override
  String get anki_button_info =>
      'Um botão no cartão da palavra o adiciona ao Anki na hora';

  @override
  String get anki_word_audio => 'Áudio da palavra';

  @override
  String get anki_picture => 'Imagem';

  @override
  String get anki_deck => 'Baralho';

  @override
  String get anki_note_type => 'Tipo de nota';

  @override
  String get anki_front_field => 'Campo da frente';

  @override
  String get anki_back_field => 'Campo do verso';

  @override
  String get anki_profile => 'Perfil do AnkiMobile (opcional)';

  @override
  String local_scan_failed(String error) {
    return 'Não foi possível ler a pasta de livros: $error';
  }

  @override
  String library_save_failed(String reason) {
    return 'Não foi possível salvar a biblioteca: $reason';
  }

  @override
  String local_icloud_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count livros ainda estão no iCloud: os capítulos chegam com Wi-Fi ou quando os abrir',
      one:
          '$count livro ainda está no iCloud: os capítulos chegam com Wi-Fi ou quando o abrir',
    );
    return '$_temp0';
  }

  @override
  String local_books_unreadable(String names) {
    return 'Não foi possível ler $names: danificados ou protegidos por DRM';
  }

  @override
  String local_folders_unreachable(String names) {
    return 'Não foi possível abrir $names: a pasta pode ter sido movida, ou o acesso à unidade ou ao iCloud foi perdido';
  }

  @override
  String local_folder_unreachable(String names) {
    return 'Não é possível abrir $names: a pasta não está mais acessível. Escolha-a de novo.';
  }

  @override
  String get book_note_hint => 'Adicionar uma nota';

  @override
  String get book_finished => 'Chegou ao fim';

  @override
  String book_next(String name) {
    return 'Próximo: $name';
  }

  @override
  String get book_theme_auto => 'Auto';

  @override
  String get book_theme_white => 'Branco';

  @override
  String get book_theme_paper => 'Papel';

  @override
  String get book_theme_calm => 'Calmo';

  @override
  String get book_theme_focus => 'Foco';

  @override
  String get book_theme_quiet => 'Suave';

  @override
  String get book_theme_night => 'Noite';

  @override
  String get book_theme_custom => 'Personalizado';

  @override
  String get book_font => 'Fonte';

  @override
  String get book_font_original => 'Original';

  @override
  String get book_font_zh => 'Fonte para livros chineses';

  @override
  String book_font_delete_msg(String size) {
    return 'Excluir esta fonte? Será preciso baixá-la de novo para usar ($size).';
  }

  @override
  String get book_font_failed => 'Não foi possível baixar a fonte.';

  @override
  String get book_view => 'Visualização';

  @override
  String get book_view_books => 'Visualização de livros';

  @override
  String get book_view_web => 'Visualização de web novels';

  @override
  String get book_view_pages => 'Páginas';

  @override
  String get book_view_scroll => 'Rolagem';

  @override
  String get book_stop_at_chapter_ends => 'Parar no fim dos capítulos';

  @override
  String get book_page_turn => 'Virar página';

  @override
  String get book_turn_slide => 'Deslizar';

  @override
  String get book_turn_curl => 'Enrolar';

  @override
  String get book_turn_fade => 'Desvanecer';

  @override
  String get book_turn_none => 'Nenhuma';

  @override
  String get book_two_pages => 'Duas páginas lado a lado em tela larga';

  @override
  String get book_taps => 'Toques';

  @override
  String get book_taps_margins => 'Margens viram';

  @override
  String get book_taps_forward => 'Ambos avançam';

  @override
  String get book_taps_none => 'Só controles';

  @override
  String get book_layout => 'Disposição';

  @override
  String get book_line_spacing => 'Espaço entre linhas';

  @override
  String get book_as_book => 'Do livro';

  @override
  String get book_margins => 'Margens';

  @override
  String get book_line_length => 'Largura da linha';

  @override
  String get book_character_spacing => 'Espaço entre letras';

  @override
  String get book_word_spacing => 'Espaço entre palavras';

  @override
  String get book_paragraphs => 'Parágrafos';

  @override
  String get book_paragraphs_indent => 'Com recuo';

  @override
  String get book_paragraphs_spaced => 'Espaçados';

  @override
  String get book_justify => 'Justificar texto';

  @override
  String get book_hyphenate => 'Hifenização';

  @override
  String get book_bold => 'Texto em negrito';

  @override
  String get book_publisher_styles => 'Estilo do livro';

  @override
  String get book_horizontal_text => 'Texto horizontal';

  @override
  String get book_vertical_text => 'Escrita vertical';

  @override
  String get book_marks => 'Marcações';

  @override
  String get book_no_marks =>
      'Nada marcado ainda. Toque no marcador no topo ou selecione um texto para destacá-lo.';

  @override
  String get book_no_notes =>
      'Nenhuma nota ainda. Selecione um texto para adicionar uma.';

  @override
  String book_note_line(String note) {
    return 'Nota: $note';
  }

  @override
  String book_page_in_chapter(int page, int total) {
    return 'página $page de $total';
  }

  @override
  String get book_other_buttons => 'Outros botões';

  @override
  String get book_jump_title => 'Ir para';

  @override
  String get book_jump_page => 'Página';

  @override
  String get book_jump_chapter => 'Capítulo';

  @override
  String get book_jump_percent => 'Porcentagem';

  @override
  String get book_line_guide => 'Guia de linha';

  @override
  String get book_status_line => 'Barra de status';

  @override
  String get book_show_page => 'Número da página';

  @override
  String get book_show_place => 'Número da página ou capítulo';

  @override
  String get book_show_pages_left => 'Páginas que faltam no capítulo';

  @override
  String get book_show_time_left => 'Tempo que falta no capítulo';

  @override
  String get book_show_percent => 'Porcentagem do livro';

  @override
  String get book_read_aloud => 'Ler em voz alta';

  @override
  String get book_nothing_to_read => 'Não há nada para ler em voz alta aqui';

  @override
  String get book_sleep_timer => 'Temporizador';

  @override
  String book_sleep_in(int minutes) {
    return '$minutes min';
  }

  @override
  String get book_sleep_chapter_end => 'Fim do capítulo';

  @override
  String get sleep_episode_end => 'Fim do episódio';

  @override
  String get sleep_timer_paused => 'Em pausa pelo temporizador';

  @override
  String sleep_timer_again(String length) {
    return 'Temporizador reiniciado: $length';
  }

  @override
  String get sleep_time_left => 'Tempo restante';

  @override
  String get sleep_set_for => 'Definido para';

  @override
  String get sleep_stops_at => 'Para às';

  @override
  String sleep_stops_at_time(String time) {
    return 'Para às $time';
  }

  @override
  String get sleep_or_at_end => 'Ou parar no fim';

  @override
  String get sleep_this_chapter => 'deste capítulo';

  @override
  String get sleep_this_file => 'deste arquivo';

  @override
  String get sleep_this_episode => 'deste episódio';

  @override
  String get sleep_the_book => 'do livro';

  @override
  String get sleep_whole_book => 'o livro todo';

  @override
  String sleep_in(String time) {
    return 'em $time';
  }

  @override
  String get tts_back_to_voice => 'Voltar ao texto falado';

  @override
  String get tts_voice_automatic => 'Automática';

  @override
  String get tts_voice_system => 'A voz do sistema';

  @override
  String get book_voice => 'Voz';

  @override
  String get book_voice_premium => 'Premium';

  @override
  String get book_voice_enhanced => 'Melhorada';

  @override
  String get book_voice_download => 'Obter uma voz Apple melhor';

  @override
  String get book_voice_download_how =>
      'Saia do Tabiyomi e abra os Ajustes do iOS (a engrenagem cinza), depois Acessibilidade › Ler e Falar › Vozes. Escolha o idioma e baixe uma voz marcada como Melhorada ou Premium. Ela passa a aparecer aqui.';

  @override
  String get speech_rules => 'Regras de pronúncia';

  @override
  String get speech_rules_empty =>
      'Uma regra substitui um nome, palavra ou leitura pela forma como deve soar, antes de qualquer voz o ler.';

  @override
  String get speech_rule_add => 'Adicionar regra';

  @override
  String get speech_rule_edit => 'Editar regra';

  @override
  String get speech_rule_find => 'Procurar';

  @override
  String get speech_rule_replace => 'Dizer em vez disso';

  @override
  String get speech_rule_regex => 'Expressão regular';

  @override
  String get speech_rule_sample => 'Frase de exemplo';

  @override
  String get speech_rule_silent => 'Não é dito';

  @override
  String speech_rule_sounds(String text) {
    return 'Dito como: $text';
  }

  @override
  String get speech_rule_deleted => 'Regra excluída';

  @override
  String get removed_from_library => 'Removido da biblioteca';

  @override
  String titles_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos removidos da biblioteca',
      one: '$count título removido da biblioteca',
    );
    return '$_temp0';
  }

  @override
  String get removed_with_imported_files =>
      'Removido da biblioteca, incluindo os arquivos importados';

  @override
  String titles_marked_read(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como lidos',
      one: '$count título marcado como lido',
    );
    return '$_temp0';
  }

  @override
  String titles_marked_unread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos marcados como não lidos',
      one: '$count título marcado como não lido',
    );
    return '$_temp0';
  }

  @override
  String get empty_category => 'Ainda não há nada nesta categoria';

  @override
  String get empty_category_hint =>
      'Toque e segure um título na biblioteca para selecioná-lo e defina as categorias.';

  @override
  String library_update_found(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters capítulos novos em $_temp0',
      one: '$chapters capítulo novo',
      zero: 'Sem capítulos novos',
    );
    return '$_temp1';
  }

  @override
  String library_update_found_episodes(int chapters, int titles) {
    String _temp0 = intl.Intl.pluralLogic(
      titles,
      locale: localeName,
      other: '$titles títulos',
      one: '$titles título',
    );
    String _temp1 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters episódios novos em $_temp0',
      one: '$chapters episódio novo',
      zero: 'Sem episódios novos',
    );
    return '$_temp1';
  }

  @override
  String library_update_skipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ignorados pelas configurações de atualização',
      one: '$count título ignorado pelas configurações de atualização',
    );
    return '$_temp0';
  }

  @override
  String get update_errors_cleared => 'Erros de atualização limpos';

  @override
  String get scale_type_fill_screen => 'Preencher a tela';

  @override
  String get scale_type_shrink => 'Apenas reduzir';

  @override
  String get danmaku_outline_thin => 'Fino';

  @override
  String get danmaku_outline_thick => 'Grosso';

  @override
  String get danmaku_no_outline => 'Sem contorno';

  @override
  String get player_finding_video => 'Procurando o vídeo';

  @override
  String get player_other_servers => 'Tentar outro servidor';

  @override
  String get player_release_to_cancel => 'Solte para cancelar';

  @override
  String get player_video_failed => 'Este vídeo não carregou';

  @override
  String player_video_failed_from(String source) {
    return 'O vídeo de $source não carregou';
  }

  @override
  String get danmaku_no_limit => 'Sem limite';

  @override
  String get danmaku_white => 'Tudo em branco';

  @override
  String get reload_chapter => 'Recarregar capítulo';

  @override
  String get downloads_disk_full =>
      'Armazenamento insuficiente. Os downloads estão em pausa.';

  @override
  String n_chapters_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos na fila. Os downloads estão em pausa.',
      one: '$count capítulo na fila. Os downloads estão em pausa.',
    );
    return '$_temp0';
  }

  @override
  String n_episodes_queued_paused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios na fila. Os downloads estão em pausa.',
      one: '$count episódio na fila. Os downloads estão em pausa.',
    );
    return '$_temp0';
  }

  @override
  String get last_backup => 'Último backup';

  @override
  String replace_summary_current_kinds(Object manga, Object anime, num novels) {
    String _temp0 = intl.Intl.pluralLogic(
      novels,
      locale: localeName,
      other: '$novels novels',
      one: '$novels novel',
    );
    return '$manga mangá, $anime anime, $_temp0 na biblioteca agora.';
  }

  @override
  String get device_sync_leave_message =>
      'Nada é excluído, nem aqui nem lá. O que você excluir aqui nesse meio-tempo volta se este dispositivo entrar de novo.';

  @override
  String get sync_between_devices => 'Entre seus aparelhos';

  @override
  String get sync_through_storage => 'Por um armazenamento seu';

  @override
  String get sync_pair_with => 'Parear com um aparelho ou servidor';

  @override
  String get sync_pair_with_summary => 'Escaneie o código ou cole o link';

  @override
  String sync_let_others(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'aparelho',
    });
    return 'Deixar outros parearem com este $_temp0';
  }

  @override
  String get sync_let_others_summary =>
      'Guarda a biblioteca enquanto o app está aberto';

  @override
  String get webdav_summary => 'Nextcloud, um NAS, seu próprio servidor';

  @override
  String get webdav_address => 'Endereço';

  @override
  String get webdav_address_invalid => 'Isso não é um endereço';

  @override
  String get webdav_change => 'Mudar o endereço';

  @override
  String get webdav_connect => 'Conectar';

  @override
  String sync_with_name(String name) {
    return 'Com $name';
  }

  @override
  String get sync_other_way => 'Sincronizar de outro jeito';

  @override
  String get sync_stop_storage_message =>
      'Nada é apagado, nem aqui nem no armazenamento.';

  @override
  String get storage_away => 'Armazenamento inacessível';

  @override
  String get storage_away_help => 'Verifique a conexão e o endereço.';

  @override
  String get storage_certificate => 'Este aparelho não confia no certificado.';

  @override
  String get storage_sign_in => 'Nome ou senha errados.';

  @override
  String get storage_forbidden => 'Esta conta não pode guardar arquivos aí.';

  @override
  String get storage_not_found => 'Não há nada neste endereço.';

  @override
  String get storage_not_webdav => 'Este endereço não responde como WebDAV.';

  @override
  String get storage_conflict =>
      'O armazenamento não conseguiu colocar o arquivo aí. Verifique o endereço.';

  @override
  String get storage_locked =>
      'Um arquivo do armazenamento está bloqueado. Tente mais tarde.';

  @override
  String get storage_full => 'O armazenamento está cheio.';

  @override
  String get storage_other => 'O armazenamento respondeu com um erro.';

  @override
  String storage_file_damaged(String device) {
    return 'Um arquivo de $device no armazenamento está danificado e foi deixado de fora.';
  }

  @override
  String storage_file_newer(String device) {
    return '$device tem um Tabiyomi mais novo. Atualize este para receber o que ele envia.';
  }

  @override
  String get storage_device_unnamed => 'Outro aparelho';

  @override
  String get storage_devices_none =>
      'Nenhum dispositivo sincronizou aqui ainda';

  @override
  String get storage_forget_message =>
      'Os arquivos dele são removidos do armazenamento. O que ele sincronizou fica nos seus aparelhos.';

  @override
  String sync_upload_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'aparelho',
    });
    return 'Seus outros aparelhos ficam com a biblioteca deste $_temp0';
  }

  @override
  String sync_download_storage_what(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'aparelho',
    });
    return 'Este $_temp0 recebe tudo dos outros aparelhos';
  }

  @override
  String get sync_upload_storage_info =>
      'Os dados deste aparelho substituem os dos outros no que eles também têm. Nada é apagado lá.';

  @override
  String get sync_download_storage_info =>
      'Traz tudo do armazenamento. Nada é apagado neste aparelho.';

  @override
  String get storage_forget_unnamed => 'Remover o outro aparelho?';

  @override
  String get download_video_quality => 'Qualidade do vídeo';

  @override
  String get download_video_quality_subtitle =>
      'Que vídeo é baixado para um episódio quando a fonte oferece vários.';

  @override
  String get download_video_first => 'O primeiro da fonte';

  @override
  String get download_video_best => 'Melhor';

  @override
  String get download_video_smallest => 'Menor';

  @override
  String get keep_screen_on_while_downloading =>
      'Manter a tela ligada ao baixar';

  @override
  String get keep_screen_on_while_downloading_subtitle =>
      'A partir do iOS 26, os downloads que você inicia continuam com a tela bloqueada; os outros param pouco depois';

  @override
  String get default_category => 'Categoria padrão';

  @override
  String get default_category_description =>
      'Para onde vai um título quando o adiciona à biblioteca';

  @override
  String get default_category_ask => 'Perguntar sempre';

  @override
  String get default_category_none => 'Sem categoria';

  @override
  String added_to_category(String name) {
    return 'Adicionado a $name';
  }

  @override
  String get change => 'Alterar';

  @override
  String get mark_all_as_read => 'Marcar tudo como lido';

  @override
  String get marked_as_read => 'Marcado como lido';

  @override
  String import_mode_message_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'seus mangás',
      'anime': 'seus animes',
      'other': 'seus mangás e animes',
    });
    return 'Mescle este backup à biblioteca ou substitua $_temp0 por ele.';
  }

  @override
  String import_mode_replace_subtitle_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'seus mangás',
      'anime': 'seus animes',
      'other': 'seus mangás e animes',
    });
    return 'Exclui $_temp0 e coloca no lugar os deste backup. Todo o resto fica como está.';
  }

  @override
  String replace_summary_title_kinds(String kinds) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'seus mangás',
      'anime': 'seus animes',
      'other': 'seus mangás e animes',
    });
    return 'Pronto para substituir $_temp0';
  }

  @override
  String replace_summary_message_kinds(
    String kinds,
    int currentCount,
    int backupCount,
  ) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'seus mangás',
      'anime': 'seus animes',
      'other': 'seus mangás e animes',
    });
    return 'Isso exclui $_temp0 ($currentCount séries) e coloca no lugar $backupCount séries deste backup. Todo o resto fica como está, incluindo os livros locais. Só é possível desfazer revertendo.';
  }

  @override
  String replace_result_message_kinds(String kinds, int count) {
    String _temp0 = intl.Intl.selectLogic(kinds, {
      'manga': 'seus mangás',
      'anime': 'seus animes',
      'other': 'seus mangás e animes',
    });
    return 'Substituímos $_temp0 pelos do backup. Séries: $count.';
  }

  @override
  String get skip_intro_length => 'Duração do salto';

  @override
  String get danmaku_delay => 'Atraso dos comentários';

  @override
  String get danmaku_delay_hint =>
      'Para comentários que chegam cedo (+) ou tarde (-) demais. Salvo para esta série.';

  @override
  String get fullscreen_phone_info =>
      'Oculta o relógio e a bateria durante a leitura.';

  @override
  String get restore_kotatsu_warning =>
      'Isso substitui seus mangás e as categorias deles pelos do backup. Animes, novels e livros locais continuam. Os capítulos e o progresso de leitura não são transferidos.';

  @override
  String restore_missing_extensions(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes não estão instaladas: $names',
      one: '$count fonte não está instalada: $names',
    );
    return '$_temp0';
  }

  @override
  String get ask_ai => 'Perguntar à IA';

  @override
  String get ask_grammar => 'Gramática';

  @override
  String get ask_simpler => 'Mais simples';

  @override
  String get ask_background => 'Contexto';

  @override
  String get ask_field_hint => 'Faça a sua pergunta';

  @override
  String get ask_send => 'Enviar';

  @override
  String get ask_stop => 'Parar';

  @override
  String get ask_thinking => 'Pensando…';

  @override
  String ask_asking(String service) {
    return 'Perguntando ao $service…';
  }

  @override
  String get ask_this_iphone => 'Este iPhone';

  @override
  String get ask_my_computer => 'O meu computador';

  @override
  String get ask_other_address => 'Outro endereço';

  @override
  String ask_stood_in(String problem) {
    return '$problem Este iPhone respondeu no lugar.';
  }

  @override
  String get ask_settings => 'Configurações do Perguntar à IA';

  @override
  String ask_fail_no_key(String service) {
    return '$service ainda não tem chave.';
  }

  @override
  String ask_fail_incomplete(String service) {
    return '$service precisa de um endereço e de um modelo.';
  }

  @override
  String ask_fail_key(String service) {
    return '$service não aceitou a chave.';
  }

  @override
  String ask_fail_credit(String service) {
    return 'A conta $service não tem crédito.';
  }

  @override
  String ask_limit_reached(String service) {
    return '$service atingiu o limite.';
  }

  @override
  String ask_limit_of(String service, String what, String count) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'tokens_minute': '$count tokens por minuto',
      'tokens_day': '$count tokens por dia',
      'requests_day': '$count solicitações por dia',
      'other': '$count solicitações por minuto',
    });
    return '$service permite a este modelo $_temp0.';
  }

  @override
  String ask_limit_goes_on(int seconds) {
    return 'Continua sozinho em $seconds s.';
  }

  @override
  String ask_limit_try_in(String time) {
    return 'Tente de novo em $time.';
  }

  @override
  String get ask_limit_try_later => 'Tente de novo mais tarde.';

  @override
  String get ask_other_model => 'Outro modelo';

  @override
  String get ask_other_translator => 'Outro tradutor';

  @override
  String ask_fail_network(String service) {
    return 'Não é possível acessar $service. Verifique a conexão.';
  }

  @override
  String ask_fail_timeout(String service) {
    return '$service demorou demais para responder.';
  }

  @override
  String ask_fail_blocked(String service) {
    return '$service bloqueou esta pergunta.';
  }

  @override
  String ask_fail_model(String service, String model) {
    return '$service não consegue responder com $model. Escolha outro modelo.';
  }

  @override
  String ask_fail_plan(String service, String model) {
    return '$model precisa de uma conta $service paga. Escolha outro modelo.';
  }

  @override
  String ask_fail_access(String service, String model) {
    return 'Sua chave $service não pode usar $model. Escolha outro modelo.';
  }

  @override
  String ask_fail_too_long(String service) {
    return 'É longo demais para $service. Tente uma seleção mais curta.';
  }

  @override
  String ask_fail_server(String service) {
    return '$service está com um problema. Tente mais tarde.';
  }

  @override
  String ask_fail_empty(String service) {
    return '$service não enviou resposta.';
  }

  @override
  String get ask_fail_cut => 'A resposta foi cortada no limite de comprimento.';

  @override
  String get ask_stopped => 'Interrompido.';

  @override
  String ask_fail_error(String service, String detail) {
    return '$service não conseguiu responder: $detail';
  }

  @override
  String get ask_device_off =>
      'Ative a Apple Intelligence nos Ajustes do iPhone para usar o modelo.';

  @override
  String get ask_device_downloading => 'O iPhone ainda está baixando o modelo.';

  @override
  String get ask_device_ineligible =>
      'Este iPhone não consegue executar o modelo da Apple.';

  @override
  String get ask_device_old => 'O modelo da Apple requer o iOS 26.';

  @override
  String get ask_device_language =>
      'O modelo deste iPhone não fala este idioma.';

  @override
  String get ask_device_about => 'Gratuito e offline; nada sai do iPhone';

  @override
  String get ask_keyless_note => 'Grátis sem chave: 2 perguntas por minuto.';

  @override
  String ask_sent(String service) {
    return '$service recebe a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas.';
  }

  @override
  String get ask_sent_device => 'Tudo fica neste iPhone.';

  @override
  String get ask_sent_gemini =>
      'A Google recebe a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas, e pode usar o que as chaves gratuitas enviam para melhorar os seus produtos.';

  @override
  String get ask_sent_openrouter =>
      'O OpenRouter passa a seleção, a frase e o parágrafo, o título e o autor do livro e as suas perguntas à empresa que executa o modelo.';

  @override
  String get ask_sent_ovh =>
      'A OVHcloud recebe a seleção, a frase e o parágrafo, o título e o autor do livro e suas perguntas. Ela afirma que não armazena nada.';

  @override
  String get ask_sent_own =>
      'A seleção, a frase e o parágrafo, o título e o autor do livro e suas perguntas vão para o endereço que você digitou.';

  @override
  String get ask_none => 'Nenhum configurado';

  @override
  String get ask_group_paid => 'Pagos';

  @override
  String get ask_group_own => 'Os seus';

  @override
  String get ask_key_optional => 'Chave (se pedir)';

  @override
  String get ask_get_key => 'Obter chave';

  @override
  String get ask_choose_model => 'Escolher da lista do serviço';

  @override
  String get ask_no_models => 'Nenhum modelo listado.';

  @override
  String get ask_models_works => 'Funcionam';

  @override
  String get ask_models_untried => 'Ainda não verificados';

  @override
  String get ask_models_fail => 'Não funciona';

  @override
  String get ask_models_check => 'Verificar';

  @override
  String ask_models_check_all(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verificar todos os $count',
      one: 'Verificar',
    );
    return '$_temp0';
  }

  @override
  String ask_models_checking(int done, int total) {
    return 'Verificando, $done de $total';
  }

  @override
  String get ask_models_patience => 'Tempo limite por resposta';

  @override
  String get ask_models_patience_about =>
      'Modelos mais lentos vão para “Não funciona”.';

  @override
  String get ask_models_check_about =>
      'A verificação faz uma pergunta curta a cada modelo.';

  @override
  String get ask_model_credit => 'Precisa de crédito';

  @override
  String get ask_model_access => 'Não disponível com sua chave';

  @override
  String get ask_model_unfit => 'Não responde a perguntas';

  @override
  String get ask_model_free => 'Grátis';

  @override
  String ask_model_slow(int seconds) {
    return 'Demorou mais de $seconds s';
  }

  @override
  String ask_model_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String ask_model_over(int seconds) {
    return 'mais de $seconds s';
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
  String get ask_sort_both => 'Melhores';

  @override
  String get ask_sort_fast => 'Mais rápidos';

  @override
  String get ask_sort_smart => 'Mais inteligentes';

  @override
  String get ask_scores_from =>
      'Mais inteligentes: quantos de 100 modelos ele vence nas votações às cegas da Arena. ≈ calculado pela idade e pelo preço.';

  @override
  String ask_thinking_for(String model, int seconds) {
    return '$model está pensando há $seconds s.';
  }

  @override
  String get ask_testing => 'Testando…';

  @override
  String get ask_answer_in => 'Responder em';

  @override
  String get ask_save_note => 'Salvar como nota da palavra';

  @override
  String get ask_note_saved => 'Salvo na nota da palavra';

  @override
  String book_lookup_all_senses(int count) {
    return 'Mostrar os $count significados';
  }

  @override
  String get book_lookup_examples => 'Exemplos';

  @override
  String get book_lookup_has_none => 'sem verbete';

  @override
  String get book_lookup_no_reply => 'sem resposta';

  @override
  String get book_lookup_arrange => 'Organizar dicionários…';

  @override
  String get book_lookup_wants_key => 'requer chave';

  @override
  String get book_lookup_keys_languages => 'Chaves e idiomas…';

  @override
  String get ask_meaning => 'Significado aqui';

  @override
  String get ask_examples => 'Exemplos';

  @override
  String ask_about(String text) {
    return 'Pergunte sobre “$text”';
  }

  @override
  String get ask_again => 'Perguntar de novo';

  @override
  String get ask_listen => 'Ouvir';

  @override
  String get ask_device_stand_in =>
      'Usar este iPhone quando o serviço não responder';

  @override
  String get ask_who => 'Quem deve responder?';

  @override
  String get ask_own_key => 'Com a sua chave';

  @override
  String get ask_own_key_about =>
      'Gemini e Groq são grátis, ou ChatGPT, Claude, DeepSeek…';

  @override
  String get ask_add_or_change => 'Adicionar ou alterar…';

  @override
  String get ask_who_answers => 'Quem responde';

  @override
  String get ask_ready => 'Pronto';

  @override
  String get ask_not_ready => 'Falta a chave';

  @override
  String get ask_add_service => 'Adicionar um serviço';

  @override
  String get ask_add_service_about =>
      'Gratuitos, pagos, o seu próprio computador';

  @override
  String get ask_answers => 'Respostas';

  @override
  String get ask_language => 'Idioma';

  @override
  String get ask_language_app => 'App';

  @override
  String get ask_language_book => 'Livro';

  @override
  String get ask_length => 'Tamanho';

  @override
  String get ask_length_short => 'Curtas';

  @override
  String get ask_length_long => 'Longas';

  @override
  String get ask_at_once => 'Perguntar o significado na hora';

  @override
  String get ask_at_once_about => 'Assim que Perguntar à IA abrir';

  @override
  String get ask_questions_on_card => 'Perguntas no cartão';

  @override
  String get ask_own_question => 'Sua própria pergunta';

  @override
  String get ask_own_question_hint => 'De onde vem esta palavra?';

  @override
  String ask_use_service(String service) {
    return 'Usar $service';
  }

  @override
  String ask_remove_service(String service) {
    return 'Remover $service';
  }

  @override
  String get ask_suggested => 'Sugerido';

  @override
  String ask_works(String service, String seconds) {
    return 'Funcionou. $service respondeu em $seconds s.';
  }

  @override
  String get ask_get_free_key => 'Obter chave grátis';

  @override
  String get ask_with_free_key => 'Com uma chave gratuita';

  @override
  String get ask_no_key_about => 'Sem chave, 2 perguntas por minuto';

  @override
  String get ask_group_free_all => 'Grátis';

  @override
  String get ask_translator_needs => 'Escolha um serviço para traduzir com ele';

  @override
  String ask_removed(String service) {
    return '$service removido';
  }

  @override
  String get manga_reader => 'Leitor de mangá';

  @override
  String get downloads_and_storage => 'Downloads e armazenamento';

  @override
  String get backup_and_sync => 'Backup e sincronização';

  @override
  String get group_files_sources => 'Arquivos e fontes';

  @override
  String get settings_tab_backup => 'Backup';

  @override
  String get settings_tab_pages => 'Páginas';

  @override
  String get settings_tab_controls => 'Controles';

  @override
  String get settings_tab_page => 'Página';

  @override
  String get settings_tab_controls_screen => 'Controles e tela';

  @override
  String get settings_library_summary => 'Atualizações, categorias';

  @override
  String get settings_backup_summary =>
      'Backups, sincronização de dispositivos';

  @override
  String get settings_voice_per_language => 'Escolhida para cada idioma';

  @override
  String settings_needs_on(String name) {
    return 'Aparece quando “$name” está ativado';
  }

  @override
  String settings_needs_off(String name) {
    return 'Aparece quando “$name” está desativado';
  }

  @override
  String settings_needs_value(String name, String value) {
    return 'Aparece quando “$name” é “$value”';
  }

  @override
  String get settings_needs_dark => 'Aparece em um tema escuro';

  @override
  String get settings_needs_categories => 'Aparece quando houver categorias';

  @override
  String get discard_changes => 'Descartar alterações?';

  @override
  String get discard => 'Descartar';

  @override
  String get settings_needs_change =>
      'Aparece após uma alteração da biblioteca que possa ser desfeita';

  @override
  String get flash_frequency => 'Frequência do flash';

  @override
  String get flash_length => 'Duração do flash';

  @override
  String every_n_pages(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A cada $n páginas',
      one: 'A cada página',
    );
    return '$_temp0';
  }

  @override
  String n_milliseconds(int n) {
    return '$n ms';
  }

  @override
  String get video_decoding => 'Decodificação de vídeo';

  @override
  String get group_scripts => 'Scripts';

  @override
  String get subtitle_appearance => 'Aparência das legendas';

  @override
  String chapter_numbered(int number) {
    return 'Capítulo $number';
  }

  @override
  String get add_files => 'Adicionar arquivos';

  @override
  String n_files(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n arquivos',
      one: '$n arquivo',
    );
    return '$_temp0';
  }

  @override
  String audio_time_left(String time) {
    return 'Faltam $time';
  }

  @override
  String get downloads_by_title_info =>
      'Veja o que cada título ocupa e exclua capítulos ou episódios';

  @override
  String get free_space => 'Liberar espaço';

  @override
  String get delete_read_downloads => 'Excluir o que já foi lido e assistido';

  @override
  String n_downloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '$count download',
    );
    return '$_temp0';
  }

  @override
  String n_downloads_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads excluídos',
      one: 'Download excluído',
    );
    return '$_temp0';
  }

  @override
  String get sort_largest_first => 'Maiores primeiro';

  @override
  String page_of(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get unfinished => 'Não concluídos';

  @override
  String get source_check_title => 'Verificar as minhas fontes';

  @override
  String get source_check_subtitle =>
      'Pede a primeira página a cada fonte instalada';

  @override
  String get source_check_start => 'Verificar de novo';

  @override
  String get source_check_stop => 'Parar';

  @override
  String source_check_progress(int done, int total) {
    return 'Verificando: $done de $total responderam';
  }

  @override
  String source_check_last(String when) {
    return 'Última verificação: $when';
  }

  @override
  String source_check_attention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes precisam de atenção',
      one: '$count fonte precisa de atenção',
      zero: 'Todas as fontes que responderam funcionam',
    );
    return '$_temp0';
  }

  @override
  String get source_check_waiting => 'Aguardando';

  @override
  String get source_check_asking => 'Verificando';

  @override
  String get source_check_unchecked => 'Não verificada';

  @override
  String get source_check_works => 'Funciona';

  @override
  String source_check_slow(int seconds) {
    return 'Funciona, mas devagar ($seconds s)';
  }

  @override
  String get source_problem_empty => 'Respondeu sem títulos';

  @override
  String get source_problem_browser => 'Requer verificação no navegador';

  @override
  String get source_problem_refused => 'O site recusou a solicitação';

  @override
  String get source_problem_busy => 'Muitas solicitações: aguarde um pouco';

  @override
  String get source_problem_page_missing =>
      'Página não encontrada: o site pode ter mudado';

  @override
  String get source_problem_site_not_found =>
      'O endereço do site não foi encontrado';

  @override
  String get source_problem_no_connection => 'Não foi possível conectar';

  @override
  String get source_problem_site_down => 'O site está com problemas';

  @override
  String get source_problem_timed_out => 'Sem resposta a tempo';

  @override
  String get source_problem_extension => 'Erro na extensão';

  @override
  String get source_check_open_web => 'Abrir na visualização Web';

  @override
  String get source_check_hide => 'Ocultar fonte';

  @override
  String source_hidden(String name) {
    return '$name está oculta. O filtro de Procurar a mostra de novo.';
  }

  @override
  String get sourceless_title => 'Títulos sem fonte';

  @override
  String get sourceless_none =>
      'Todos os títulos da biblioteca têm a sua fonte';

  @override
  String sourceless_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '$count título',
    );
    return '$_temp0';
  }

  @override
  String get sourceless_install => 'Instalar';

  @override
  String get sourceless_installing => 'Instalando';

  @override
  String get missing_sources_title => 'Sua biblioteca voltou';

  @override
  String n_manga(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mangás',
      one: '$count mangá',
    );
    return '$_temp0';
  }

  @override
  String n_anime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animes',
      one: '$count anime',
    );
    return '$_temp0';
  }

  @override
  String n_novels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novels',
      one: '$count novel',
    );
    return '$_temp0';
  }

  @override
  String need_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Precisam de $count fontes para abrir:',
      one: 'Precisam de uma fonte para abrir:',
    );
    return '$_temp0';
  }

  @override
  String install_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Instalar $count fontes',
      one: 'Instalar $count fonte',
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
      other: '$count fontes instaladas',
      one: '$count fonte instalada',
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
  String get later => 'Mais tarde';

  @override
  String missing_sources_unoffered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count títulos têm uma fonte que nenhum dos seus repositórios oferece. Eles estão em “Títulos sem fonte”.',
      one:
          '$count título tem uma fonte que nenhum dos seus repositórios oferece. Ele está em “Títulos sem fonte”.',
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
          '$count títulos precisam das suas fontes. Adicione os repositórios de onde vêm.',
      one:
          '$count título precisa da sua fonte. Adicione o repositório de onde vem.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count fontes.',
      one: 'Falta $count fonte.',
    );
    return '$_temp0';
  }

  @override
  String missing_sources_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ainda não abrem.',
      one: '$count título ainda não abre.',
    );
    return '$_temp0';
  }

  @override
  String get creator_search_all => 'Pesquisar em todas as fontes';

  @override
  String get discover => 'Descobrir';

  @override
  String get filter_languages => 'Filtrar idiomas';

  @override
  String get own_files => 'Seus arquivos';

  @override
  String sources_on_device(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'Neste $_temp0';
  }

  @override
  String get shelf_this_season => 'Esta temporada';

  @override
  String get source_advice_browser =>
      'Abra na visualização Web, passe pela verificação e tente novamente.';

  @override
  String site_check_title(String site) {
    return '$site quer saber se você é humano';
  }

  @override
  String get site_check_advice =>
      'Passe pela verificação uma vez e esta página carrega sozinha.';

  @override
  String get site_check_open => 'Abrir a verificação';

  @override
  String site_check_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos aguardando',
      one: '$count título aguardando',
    );
    return '$_temp0';
  }

  @override
  String get source_advice_refused =>
      'Abra na visualização Web: o site pode exigir uma verificação ou login.';

  @override
  String get source_advice_busy => 'Aguarde alguns minutos e tente novamente.';

  @override
  String get source_advice_page_missing =>
      'Verifique o endereço da fonte nas configurações dela ou atualize a extensão.';

  @override
  String get source_advice_site_not_found =>
      'Verifique a conexão e o endereço da fonte nas configurações dela.';

  @override
  String get source_advice_no_connection =>
      'Verifique a conexão e tente novamente.';

  @override
  String get source_advice_site_down => 'Tente mais tarde.';

  @override
  String get source_advice_timed_out =>
      'Tente novamente ou abra na visualização Web para ver se o site está no ar.';

  @override
  String get source_advice_extension => 'Procure uma atualização da extensão.';

  @override
  String source_scrambles_pages(String name) {
    return '$name embaralha as imagens das páginas e precisa de uma etapa que este aplicativo não executa';
  }

  @override
  String source_pages_not_pictures(String name, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'image': 'dados de imagem',
      'zip': 'entrada ZIP',
      'other': 'texto',
    });
    return '$name retorna páginas que este aplicativo ainda não consegue mostrar ($_temp0)';
  }

  @override
  String extension_server_answered(int status) {
    return 'O servidor de extensões respondeu HTTP $status';
  }

  @override
  String extension_server_silent(int status) {
    return 'O servidor de extensões não enviou nada (HTTP $status). Verifique se ele está em execução em Configurações > Procurar > Servidor de extensões.';
  }

  @override
  String extension_server_unreadable(int status) {
    return 'Não foi possível ler a resposta do servidor de extensões (HTTP $status)';
  }

  @override
  String get episode_details => 'Detalhes dos episódios';

  @override
  String get web_episode_info => 'Títulos e imagens de episódios da Web';

  @override
  String get web_episode_info_info =>
      'Também os dias de lançamento, as marcas de filler e as notas. Envia o nome do título ao AniList e ao AniZip, e um nome chinês ao Bangumi.';

  @override
  String episode_airs(int number, String day, String time) {
    return 'Episódio $number: estreia $day, $time';
  }

  @override
  String episode_airs_today(int number, String time) {
    return 'Episódio $number: estreia hoje, $time';
  }

  @override
  String episode_airs_tomorrow(int number, String time) {
    return 'Episódio $number: estreia amanhã, $time';
  }

  @override
  String chapter_expected(String day) {
    return 'Capítulo novo previsto para $day';
  }

  @override
  String get chapter_expected_today => 'Capítulo novo previsto para hoje';

  @override
  String get chapter_expected_tomorrow => 'Capítulo novo previsto para amanhã';

  @override
  String next_release(String day) {
    return 'Próximo lançamento: $day';
  }

  @override
  String get next_release_today => 'Próximo lançamento: hoje';

  @override
  String get next_release_tomorrow => 'Próximo lançamento: amanhã';

  @override
  String episode_expected(String day) {
    return 'Episódio novo previsto para $day';
  }

  @override
  String get episode_expected_today => 'Episódio novo previsto para hoje';

  @override
  String get episode_expected_tomorrow => 'Episódio novo previsto para amanhã';

  @override
  String get blur_unwatched_pictures =>
      'Desfocar imagens de episódios não assistidos';

  @override
  String get blur_unwatched_pictures_info => 'A do próximo fica nítida';

  @override
  String get stall_title => 'O carregamento está demorando';

  @override
  String get no_internet => 'Sem internet';

  @override
  String get lock_stream_ended => 'A transmissão caiu';

  @override
  String get lock_file_gone => 'O arquivo não existe mais';

  @override
  String get lock_sound_taken => 'Outro app ficou com o som';

  @override
  String try_server(String server) {
    return 'Experimentar $server';
  }

  @override
  String get keep_waiting => 'Continuar esperando';

  @override
  String get load_again => 'Carregar de novo';

  @override
  String get reader_translate_page => 'Traduzir a página';

  @override
  String get reader_show_original => 'Mostrar o original';

  @override
  String get reader_translating => 'Traduzindo…';

  @override
  String get reader_reading_page => 'Lendo a página';

  @override
  String reader_words_unread(String name) {
    return '$name não conseguiu ler a página.';
  }

  @override
  String get reader_load_page_again => 'Carregar esta página de novo';

  @override
  String get reader_load_again_failed =>
      'Não foi possível carregar esta página de novo.';

  @override
  String get reader_go_to_page => 'Ir para a página';

  @override
  String get torrent_waiting => 'Aguardando o torrent';

  @override
  String torrent_peers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n peers',
      one: '$n peer',
      zero: 'Ainda sem peers',
    );
    return '$_temp0';
  }

  @override
  String torrent_downloaded(int percent) {
    return '$percent% baixado';
  }

  @override
  String get torrent_no_peers => 'Nenhum peer respondeu para este torrent';

  @override
  String get scrub_pictures => 'Imagens ao percorrer o vídeo';

  @override
  String get scrub_pictures_info =>
      'Mostra o quadro para onde você arrasta na linha do tempo; carrega um pouco mais do stream';

  @override
  String get skip_stream_ads => 'Pular anúncios nas transmissões';

  @override
  String get skip_stream_ads_info =>
      'Remove os anúncios inseridos em um vídeo, ao reproduzir e ao baixar';

  @override
  String subtitle_key_refused(String source) {
    return '$source: chave recusada';
  }

  @override
  String subtitle_limit_reached(String source) {
    return '$source: limite atingido';
  }

  @override
  String subtitle_no_answer(String source) {
    return '$source: sem resposta';
  }

  @override
  String subtitle_unreachable(String source) {
    return '$source: não foi possível conectar';
  }

  @override
  String subtitle_refused(String source) {
    return '$source: pedido recusado';
  }

  @override
  String get subtitle_broken => 'Não foi possível abrir';

  @override
  String get subtitle_fragment => 'Só algumas linhas';

  @override
  String get subtitle_other_language => 'Em outro idioma';

  @override
  String subtitle_loaded(String source) {
    return 'Legenda carregada: $source';
  }

  @override
  String get cast => 'Transmitir para uma TV';

  @override
  String get cast_searching => 'Procurando TVs…';

  @override
  String get cast_none_found =>
      'Nenhum Chromecast ou Google TV encontrado. A TV precisa estar na mesma rede Wi-Fi.';

  @override
  String get cast_local_network =>
      'O Tabiyomi também precisa que Rede Local esteja ativada em Ajustes.';

  @override
  String get cast_airplay => 'AirPlay';

  @override
  String get cast_airplay_hint => 'Escolha uma Apple TV ou TV com AirPlay';

  @override
  String cast_airplay_play(String device) {
    return 'Reproduzir o vídeo em $device';
  }

  @override
  String cast_connecting(String device) {
    return 'Conectando a $device…';
  }

  @override
  String cast_reconnecting(String device) {
    return 'Reconectando a $device…';
  }

  @override
  String cast_loading(String device) {
    return 'Carregando em $device…';
  }

  @override
  String cast_playing_on(String device) {
    return 'Reproduzindo em $device';
  }

  @override
  String get cast_stop => 'Parar transmissão';

  @override
  String get cast_volume => 'Volume da TV';

  @override
  String get cast_torrent => 'Não é possível reproduzir torrents em uma TV.';

  @override
  String get cast_separate_audio =>
      'Este som é um arquivo à parte, que uma TV não consegue reproduzir junto. Escolha o som do próprio vídeo para transmitir.';

  @override
  String cast_format(String device, String format) {
    return '$device não consegue reproduzir vídeo $format.';
  }

  @override
  String cast_format_sound(String device, String format) {
    return '$device não consegue reproduzir som $format.';
  }

  @override
  String cast_unreachable(String device) {
    return 'Não foi possível conectar a $device';
  }

  @override
  String cast_unplayable(String device) {
    return '$device não conseguiu reproduzir este vídeo';
  }

  @override
  String cast_lost(String device) {
    return 'A conexão com $device foi perdida. O vídeo pode ainda estar sendo reproduzido.';
  }

  @override
  String cast_ended(String device) {
    return 'A transmissão para $device terminou';
  }

  @override
  String cast_sound_only(String device) {
    return '$device só reproduz som';
  }

  @override
  String get cast_no_network => 'Conecte-se a uma rede Wi-Fi para transmitir';

  @override
  String get backup_copy_to_sync =>
      'Copiar backups automáticos para o computador de sincronização';

  @override
  String get backup_copy_never => 'Ainda nenhum backup copiado';

  @override
  String backup_copy_last(String when, String size) {
    return 'Última cópia: $when · $size';
  }

  @override
  String backup_copy_too_large(String size) {
    return 'O último backup era grande demais para o computador de sincronização (limite $size)';
  }

  @override
  String get backup_copy_update_host =>
      'Atualize o computador de sincronização para salvar backups nele';

  @override
  String get backup_copy_needs_auto =>
      'Os backups automáticos estão desativados';

  @override
  String get settings_needs_sync_computer =>
      'Aparece quando pareado com um computador de sincronização';

  @override
  String get settings_needs_paired =>
      'Aparece quando este dispositivo estiver pareado';

  @override
  String get sync_backups_title => 'No computador de sincronização';

  @override
  String get sync_backups_loading => 'Procurando backups…';

  @override
  String get sync_backups_none => 'Ainda não há backups lá';

  @override
  String get sync_backups_unreachable =>
      'Não foi possível acessar o computador de sincronização';

  @override
  String sync_backups_this_device(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get sync_backups_downloading => 'Baixando o backup';

  @override
  String sync_backups_download_progress(String done, String total) {
    return '$done de $total';
  }

  @override
  String sync_backups_download_failed(String error) {
    return 'Não foi possível baixar o backup: $error';
  }

  @override
  String get sync_backups_gone =>
      'Esse backup não está mais no computador de sincronização';

  @override
  String get device_sync_backups_section => 'Backups salvos aqui';

  @override
  String get device_sync_backups_info =>
      'Os dispositivos pareados copiam para cá o backup automático mais recente. Os últimos cinco de cada dispositivo são mantidos.';

  @override
  String get device_sync_backup_delete_title => 'Excluir este backup?';

  @override
  String device_sync_backup_delete_message(
    String name,
    String when,
    String device,
  ) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'iphone': 'iPhone',
      'ipad': 'iPad',
      'computer': 'computador',
      'other': 'dispositivo',
    });
    return 'A cópia do backup de $name ($when) é removida deste $_temp0.';
  }

  @override
  String get notify_new_chapters => 'Notificar capítulos novos';

  @override
  String notify_new_chapters_subtitle(String system) {
    return 'Verifica algumas vezes por dia, quando o $system permite, e envia uma notificação silenciosa sobre capítulos e episódios novos.';
  }

  @override
  String notify_new_chapters_refused(String system) {
    return 'As notificações do Tabiyomi estão desativadas. Permita-as nos Ajustes do $system, em Tabiyomi.';
  }

  @override
  String get notify_new_chapters_no_refresh =>
      'A Atualização em 2º Plano está desativada nos Ajustes do iOS, por isso nada é procurado com o app fechado.';

  @override
  String get notify_new_chapters_restricted =>
      'O Android limita o uso da bateria pelo Tabiyomi, por isso nada é procurado com o app fechado.';

  @override
  String get open_settings => 'Abrir Ajustes';

  @override
  String get turn_on => 'Ativar';

  @override
  String get not_now => 'Agora não';

  @override
  String get new_chapters_title => 'Capítulos novos';

  @override
  String get new_episodes_title => 'Episódios novos';

  @override
  String get new_chapters_and_episodes_title => 'Capítulos e episódios novos';

  @override
  String new_in_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count títulos',
      one: 'Em $count título',
    );
    return '$_temp0';
  }

  @override
  String get mute_title_notifications => 'Desativar notificações deste título';

  @override
  String get unmute_title_notifications => 'Ativar notificações deste título';

  @override
  String tv_hidden_categories(String all) {
    return 'Todos os títulos estão em uma categoria oculta.\nSegure OK em “$all” para mostrar uma de novo.';
  }

  @override
  String get tv_no_match => 'Nenhum anime correspondente';

  @override
  String tv_no_match_in(String category) {
    return 'Nenhum anime correspondente em “$category”';
  }

  @override
  String get tv_filters_match_none =>
      'Nenhum anime corresponde aos filtros atuais.\nMude os filtros no botão ao lado da pesquisa.';

  @override
  String get recently_added => 'Adicionados recentemente';

  @override
  String get tv_category_empty =>
      'Ainda não há anime nesta categoria.\nAdicione títulos a ela pela página de detalhes de um título.';

  @override
  String tv_resume_at(String time) {
    return 'em $time';
  }

  @override
  String tv_new_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos',
      one: '$count novo',
    );
    return '$_temp0';
  }

  @override
  String get decoder_auto_hardware => 'Automático (hardware)';

  @override
  String get decoder_software => 'Software (sem hardware)';

  @override
  String source_has_episode(String number) {
    return 'Tem o episódio $number';
  }

  @override
  String get source_not_there => 'Não está lá';

  @override
  String get source_no_answer => 'Não respondeu';

  @override
  String get source_playing_now => 'Reproduzindo agora';

  @override
  String back_to_source(String source) {
    return 'Voltar para $source';
  }

  @override
  String get no_other_source_installed => 'Nenhuma outra fonte instalada';

  @override
  String get auto_server => 'Trocar de servidor sozinho';

  @override
  String get auto_server_info => 'Após uma falha ou 20 segundos sem imagem';

  @override
  String player_trying_server(String server) {
    return 'Tentando $server';
  }

  @override
  String get stream_stats => 'Dados da transmissão';

  @override
  String get stream_stats_info =>
      'Tamanho, codec, velocidade e quadros perdidos sobre o vídeo';

  @override
  String stats_ahead(int seconds) {
    return '$seconds s à frente';
  }

  @override
  String stats_dropped(int count) {
    return '$count perdidos';
  }

  @override
  String get mobile_data_quality => 'Qualidade máxima em dados móveis';

  @override
  String get mobile_data_as_given => 'A que a fonte der';

  @override
  String get frame_back => 'Quadro anterior';

  @override
  String get frame_forward => 'Próximo quadro';

  @override
  String get skip_mark_start => 'Começa aqui';

  @override
  String get skip_mark_end => 'Termina aqui';

  @override
  String skip_mark_at(String time) {
    return 'Imagem em $time';
  }

  @override
  String get skip_left_after => 'Vídeo que sobra depois do encerramento';

  @override
  String get frame => 'Quadro';

  @override
  String get unread_only => 'Somente não lidos';

  @override
  String updates_removed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removidos das Atualizações',
      one: 'Removido das Atualizações',
    );
    return '$_temp0';
  }

  @override
  String get not_checked_yet => 'Ainda não verificado';

  @override
  String get checked_just_now => 'Verificado agora mesmo';

  @override
  String checked_when(String when) {
    return 'Verificado: $when';
  }

  @override
  String get checked_yesterday => 'Verificado ontem';

  @override
  String n_failed(int count) {
    return '$count com falha';
  }

  @override
  String get check_now => 'Verificar agora';

  @override
  String new_chapters_offer_line(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'anime': 'episódios novos',
      'other': 'capítulos novos',
    });
    return 'Avisar sobre $_temp0';
  }

  @override
  String get install_the_source => 'Instalar a fonte';

  @override
  String get change_source => 'Trocar de fonte';

  @override
  String get source_not_installed => 'A fonte não está instalada';

  @override
  String get show_original => 'Mostrar original';

  @override
  String shown_of_all(int shown, int count) {
    return '$shown de $count';
  }

  @override
  String get description_not_loaded => 'Não foi possível carregar a descrição';

  @override
  String retry_n_sources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tentar de novo $count fontes',
      one: 'Tentar de novo $count fonte',
    );
    return '$_temp0';
  }

  @override
  String source_not_installed_named(String source) {
    return '$source não está instalada';
  }

  @override
  String get no_downloads_hint =>
      'O que você baixar para ler ou assistir sem internet aparece aqui.';

  @override
  String get delete_watched_downloads => 'Excluir o que foi assistido';

  @override
  String get delete_read_only_downloads => 'Excluir o que foi lido';

  @override
  String done_of_total(String done, String total) {
    return '$done de $total';
  }

  @override
  String per_second(String size) {
    return '$size/s';
  }

  @override
  String get not_set_up => 'Não configurado';

  @override
  String get not_synced_yet => 'Ainda não sincronizado';

  @override
  String synced_with(String time, String host) {
    return '$time com $host';
  }

  @override
  String n_left(int count) {
    return 'Faltam $count';
  }

  @override
  String n_today(int count) {
    return '$count hoje';
  }

  @override
  String get titles_tile => 'Títulos';

  @override
  String get remove_from_continue => 'Remover de Continuar';

  @override
  String get removed_from_continue => 'Removido de Continuar';

  @override
  String get title_page => 'Página do título';

  @override
  String remove_n_titles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remover $count títulos',
      one: 'Remover $count título',
    );
    return '$_temp0';
  }

  @override
  String search_all_kind_sources(String kind) {
    return 'Pesquisar em todas as fontes de $kind';
  }

  @override
  String get search_extensions => 'Buscar extensões';

  @override
  String get reset_filters => 'Redefinir filtros';

  @override
  String pages_left_short(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas restantes',
      one: '$count página restante',
    );
    return '$_temp0';
  }

  @override
  String get book_bilingual => 'Bilíngue';

  @override
  String get speech_rules_none => 'Ainda não há regras';

  @override
  String get not_on_this_device => 'Não está neste dispositivo';

  @override
  String folder_not_set_up_advice(String folder) {
    return 'A pasta “$folder” não está configurada aqui. Adicione a pasta onde ela está e ele abrirá.';
  }

  @override
  String get cannot_open_title => 'Não é possível abrir';

  @override
  String get book_cannot_open_title => 'Não é possível abrir este livro';

  @override
  String get book_tab_look => 'Aparência';

  @override
  String get book_tab_words => 'Palavras';

  @override
  String get book_by_day => 'De dia';

  @override
  String get book_at_night => 'À noite';

  @override
  String get book_all_books => 'Todos os livros';

  @override
  String get book_this_book => 'Este livro';

  @override
  String get book_own_look => 'Este livro tem aparência própria';

  @override
  String get book_use_all_books => 'Usar a aparência de todos os livros';

  @override
  String get book_font_add => 'Adicionar uma fonte';

  @override
  String get book_font_not_one => 'Esse arquivo não é uma fonte';

  @override
  String get book_font_remove_msg =>
      'Remover esta fonte do app? O arquivo original permanece.';

  @override
  String get book_is_finished => 'Concluído';

  @override
  String get books_finished => 'Livros concluídos';

  @override
  String get book_mark_finished => 'Marcar como concluído';

  @override
  String get book_mark_not_finished => 'Marcar como não concluído';

  @override
  String get book_marked_finished => 'Marcado como concluído';

  @override
  String get book_marked_not_finished => 'Marcado como não concluído';

  @override
  String get book_search_again => 'Pesquisar de novo';

  @override
  String book_search_not_downloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos não foram baixados',
      one: '$count capítulo não foi baixado',
    );
    return '$_temp0';
  }

  @override
  String book_chapters_not_loaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos não carregaram',
      one: '$count capítulo não carregou',
    );
    return '$_temp0';
  }

  @override
  String get books_too => 'Os livros também';

  @override
  String get books_wifi_only => 'Livros só no Wi-Fi';

  @override
  String get books_too_summary =>
      'Os arquivos dos seus livros locais (EPUB e texto)';

  @override
  String books_in_storage(int count, String size) {
    return '$count arquivos · $size; os outros dispositivos baixam um ao abrir';
  }

  @override
  String get books_title => 'Livros no seu armazenamento';

  @override
  String get books_none => 'Nenhum livro no seu armazenamento';

  @override
  String books_fetch_all(int count) {
    return 'Baixar tudo ($count)';
  }

  @override
  String get books_fetch => 'Baixar';

  @override
  String books_fetching(int done, int total) {
    return 'Baixando $done de $total';
  }

  @override
  String get books_remove => 'Remover do armazenamento';

  @override
  String get books_remove_message =>
      'Ele é removido do seu armazenamento. Os arquivos nos dispositivos ficam.';

  @override
  String get books_keep_title => 'Também no seu armazenamento';

  @override
  String books_keep_message(String name) {
    return '“$name” continua no seu armazenamento. Remover de lá também?';
  }

  @override
  String get books_keep => 'Manter lá';

  @override
  String get books_not_in_library => 'Não está na sua biblioteca';

  @override
  String get book_in_storage_badge => 'No seu armazenamento';

  @override
  String get book_in_storage =>
      'Não está neste dispositivo. Ao abrir, é baixado do seu armazenamento.';

  @override
  String get drive_summary => 'Entrar com o Google';

  @override
  String get drive_sign_in_again => 'Entrar novamente';

  @override
  String get drive_signed_out =>
      'O Google não aceita mais este login. Entre novamente.';

  @override
  String get drive_busy =>
      'O Google pede para ir mais devagar. Tente daqui a pouco.';

  @override
  String get drive_not_signed_in => 'O login não foi concluído';

  @override
  String get drive_waiting => 'Termine o login no navegador e volte.';

  @override
  String get drive_done_page => 'Login feito. Você pode fechar esta página.';

  @override
  String place_on_device(String place, String device) {
    return '$place no seu $device';
  }

  @override
  String place_on_other(String place) {
    return '$place no seu outro dispositivo';
  }

  @override
  String get place_go => 'Ir para lá';

  @override
  String place_back(String place) {
    return 'Voltar para $place';
  }

  @override
  String books_count(int count, String size) {
    return '$count arquivos · $size';
  }

  @override
  String get book_dictionary_ja => 'Dicionário de japonês';

  @override
  String get dictionary_other_languages => 'Outros';

  @override
  String dictionary_own_about(String size) {
    return 'Seu · offline · $size';
  }

  @override
  String dictionary_own_ranks(String size) {
    return 'Seu · frequência das palavras · $size';
  }

  @override
  String get dictionary_add => 'Adicionar um dicionário';

  @override
  String get dictionary_add_about => 'Um arquivo Yomitan (.zip)';

  @override
  String dictionary_adding(int percent) {
    return 'Adicionando… $percent%';
  }

  @override
  String dictionary_added(String name) {
    return '$name adicionado';
  }

  @override
  String dictionary_removed(String name) {
    return '$name removido';
  }

  @override
  String get dictionary_not_zip => 'Isso não é um arquivo .zip.';

  @override
  String get dictionary_no_index =>
      'Não é um dicionário Yomitan: falta o index.json.';

  @override
  String get dictionary_format => 'Este formato Yomitan não é suportado.';

  @override
  String get dictionary_empty =>
      'Este dicionário não tem palavras nem frequências.';

  @override
  String get dictionary_broken => 'O arquivo está danificado.';

  @override
  String get dictionary_not_added => 'Não foi possível adicionar o dicionário.';

  @override
  String get dictionary_anki_deck => 'Baralho do Anki';

  @override
  String get dictionary_ranks => 'Quão comum é uma palavra';

  @override
  String lookup_top_words(String count) {
    return 'Top $count';
  }

  @override
  String get dictionary_look_up => 'Procurar uma palavra';

  @override
  String get dictionary_recent => 'Procuradas recentemente';

  @override
  String get dictionary_recent_none =>
      'As palavras que você procurar aparecem aqui';

  @override
  String get dictionary_cleared => 'Lista limpa';

  @override
  String get download_limits => 'Limites';

  @override
  String get download_room => 'Espaço para downloads';

  @override
  String get download_room_desc =>
      'O download antecipado e automático para aqui';

  @override
  String get download_hours_only => 'Só em certas horas';

  @override
  String get download_hours_only_desc =>
      'O que entra na fila sozinho espera por elas; o que você inicia vai na hora';

  @override
  String get download_hours_from => 'Das';

  @override
  String get download_hours_to => 'Até';

  @override
  String get waiting_for_room => 'Aguardando espaço';

  @override
  String waiting_until(String time) {
    return 'Aguardando até $time';
  }

  @override
  String get download_room_full => 'Os downloads estão no limite';

  @override
  String download_room_full_ask(String size) {
    return 'Eles ocupam $size ou mais. Baixar mesmo assim?';
  }

  @override
  String download_room_reached(String size, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aguardam',
      one: '$count aguarda',
    );
    return 'Os downloads chegaram a $size. $_temp0 espaço.';
  }

  @override
  String download_hours_waiting(String from, String to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aguardam',
      one: '$count aguarda',
    );
    return 'O que entra na fila sozinho começa das $from às $to. $_temp0.';
  }

  @override
  String get download_room_raise => 'Aumentar o limite';

  @override
  String get download_now => 'Baixar agora';

  @override
  String get tracker_volumes => 'Volumes';

  @override
  String get bangumi_token => 'Token de acesso';

  @override
  String get bangumi_token_how =>
      'Crie um token de acesso na página do Bangumi, copie e cole aqui. Ele expira em no máximo um ano.';

  @override
  String get bangumi_token_open => 'Abrir a página de tokens do Bangumi';

  @override
  String get bangumi_token_refused => 'O Bangumi não aceitou este token';

  @override
  String bangumi_token_runs_out(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seu token do Bangumi expira em $days dias',
      one: 'Seu token do Bangumi expira em $days dia',
      zero: 'Seu token do Bangumi expira hoje',
    );
    return '$_temp0';
  }

  @override
  String get bangumi_new_token => 'Novo token';

  @override
  String tracker_dropped_at(int number) {
    return 'Abandonado no $number';
  }

  @override
  String tracker_counted_episode(int number) {
    return 'Episódio $number contado';
  }

  @override
  String tracker_counted_chapter(int number) {
    return 'Capítulo $number contado';
  }

  @override
  String get tracker_nothing_to_count => 'Já contado até o fim';

  @override
  String get danmaku_find => 'Procurar danmaku';

  @override
  String get danmaku_other_sites => 'Outros sites';

  @override
  String danmaku_comments_count(String count) {
    return '$count comentários';
  }

  @override
  String get danmaku_from_source => 'Da fonte';

  @override
  String get danmaku_from_other_sites => 'Danmaku de outros sites';

  @override
  String get danmaku_searching => 'Procurando';

  @override
  String get danmaku_not_there => 'Não está lá';

  @override
  String get danmaku_choose => 'Escolher';

  @override
  String get danmaku_use_it => 'Usar';

  @override
  String danmaku_no_answer(String site) {
    return '$site não respondeu';
  }

  @override
  String danmaku_unsure_length(String theirs, String ours) {
    return 'Dura $theirs, este vídeo $ours';
  }

  @override
  String get danmaku_unsure_season => 'Incerto: pode ser outra temporada';

  @override
  String danmaku_unsure_name(String name) {
    return 'Incerto: encontrado como $name';
  }

  @override
  String danmaku_lacks_episode(String show) {
    return '$show está lá, mas não este episódio';
  }

  @override
  String danmaku_video_length(String length) {
    return 'Este vídeo dura $length';
  }

  @override
  String get danmaku_choose_show => 'escolha a série';

  @override
  String get danmaku_choose_episode => 'escolha o episódio';

  @override
  String get danmaku_choice_stays =>
      'A escolha vale para esta série, os próximos episódios acompanham sozinhos.';

  @override
  String get danmaku_search_again => 'Procurar sozinho de novo';

  @override
  String next_in(int seconds) {
    return 'Próximo em $seconds s';
  }
}
