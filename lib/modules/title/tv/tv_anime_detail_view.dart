import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/title/audio_length.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/modules/title/tv/widgets/tv_detail_episodes_panel.dart';
import 'package:mangayomi/modules/title/tv/widgets/tv_detail_left_info.dart';
import 'package:mangayomi/modules/title/tv/widgets/tv_detail_top_bar.dart';
import 'package:mangayomi/modules/title/widgets/tracking_menu.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/services/library_removal.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';

/// The TV's anime title page, driven by the remote.
class TvAnimeDetailView extends ConsumerStatefulWidget {
  const TvAnimeDetailView({super.key, required this.manga});

  final Manga manga;

  @override
  ConsumerState<TvAnimeDetailView> createState() => _TvAnimeDetailViewState();
}

class _TvAnimeDetailViewState extends ConsumerState<TvAnimeDetailView> {
  static const _actionCount = 8;
  late final List<FocusNode> _actionFocus;
  final _rootFocus = FocusNode(debugLabel: 'tvDetailRoot');
  final _topBarFocus = FocusNode(debugLabel: 'tvDetailTopBar');
  // Back from the episodes, the same action rather than Continue.
  int _lastAction = 0;
  bool _refreshing = false;
  bool _installing = false;

  @override
  void initState() {
    super.initState();
    _actionFocus = List.generate(
      _actionCount,
      (i) => FocusNode(debugLabel: 'tvDetailAction$i'),
    );
    for (var i = 0; i < _actionFocus.length; i++) {
      final node = _actionFocus[i];
      node.addListener(() {
        if (node.hasFocus) _lastAction = i;
      });
    }
  }

  @override
  void dispose() {
    for (final node in _actionFocus) {
      node.dispose();
    }
    _rootFocus.dispose();
    _topBarFocus.dispose();
    super.dispose();
  }

  // Some Fire TV remotes send `goBack` as a key, which would be swallowed.
  KeyEventResult _onKeyBack(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      final k = event.logicalKey;
      if (k == LogicalKeyboardKey.goBack ||
          k == LogicalKeyboardKey.escape ||
          k == LogicalKeyboardKey.browserBack ||
          k == LogicalKeyboardKey.gameButtonB) {
        Navigator.maybePop(context);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await ref.read(
        updateMangaDetailProvider(mangaId: manga.id, isInit: false).future,
      );
    } catch (_) {}
    if (mounted) setState(() => _refreshing = false);
  }

  Future<void> _install(Source source) async {
    if (_installing) return;
    setState(() => _installing = true);
    final failed = await installSources([
      source,
    ], androidProxyServer: ref.read(androidProxyServerStateProvider));
    for (final (_, error, stack) in failed) {
      toastError(error, stack: stack, source: 'install missing sources');
    }
    if (!mounted) return;
    setState(() => _installing = false);
    if (failed.isEmpty) await _refresh();
  }

  Manga get manga => widget.manga;

  @override
  Widget build(BuildContext context) {
    // The sync read spares the first frame a flash.
    final chaptersAsync = ref.watch(
      getChaptersStreamProvider(mangaId: manga.id!),
    );
    final hasLive = chaptersAsync.asData != null;
    // The chapters link is lazy.
    try {
      manga.chapters.loadSync();
    } catch (_) {}
    final episodes = manga.getFilteredChapters();
    final resume =
        resumeTargetFor(
          manga,
          incognito: ref.watch(incognitoModeStateProvider),
        ) ??
        firstUnreadChapterFor(manga);
    final counted = withoutTrailers(episodes);
    final watched = counted.where((c) => c.isRead ?? false).length;
    final cover = resolveCoverImage(manga, ref);
    final web = ref.watch(episodeMatchProvider(manga.id!));
    final byNumber = ref.watch(
      chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
    );
    final bg = context.shiori.color.ink0;
    final l10n = context.l10n;
    final offer = lacksSource(manga) ? offeredSourceOf(manga) : null;
    final length = isAudioTitle(manga)
        ? audioTitleLength(l10n, manga.chapters)
        : l10n.n_episodes(counted.length);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only on the current route, or each rebuild steals focus from the one
      // on top, and only where nothing below has it.
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
      if (mounted && isCurrent && !_rootFocus.hasFocus && !messageHasFocus()) {
        _actionFocus[_lastAction].requestFocus();
      }
    });

    return Focus(
      focusNode: _rootFocus,
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKeyBack,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Image(image: cover, fit: BoxFit.cover),
            ),
            // Dark enough for text on any cover: both columns read as one.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    bg,
                    bg.withValues(alpha: 0.9),
                    bg.withValues(alpha: 0.82),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  TvDetailTopBar(
                    topBarFocus: _topBarFocus,
                    refreshing: _refreshing,
                    onBack: () => Navigator.maybePop(context),
                    onRefresh: _refresh,
                    onDown: () => _actionFocus[_lastAction].requestFocus(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(48, 0, 48, 48),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: TvDetailLeftInfo(
                              manga: manga,
                              cover: cover,
                              length: length,
                              watched: watched,
                              resume: resume,
                              actionFocus: _actionFocus,
                              install: offer == null
                                  ? null
                                  : (
                                      label: _installing
                                          ? l10n.sourceless_installing
                                          : l10n.install_named(
                                              offer.name ?? '',
                                            ),
                                      onPressed: () => _install(offer),
                                    ),
                              onPlay: () => resume?.pushToReaderView(
                                context,
                                ignoreIsRead: true,
                              ),
                              onToggleLibrary: _toggleLibrary,
                              onCategories: _setCategories,
                              onTracking: _openTracking,
                              onBrowser: _openInBrowser,
                              onRelated: () =>
                                  context.push('/related', extra: manga.id),
                              onMigrate: () =>
                                  context.push('/migrate', extra: manga),
                              // Seeded: this manga's source floats to the top.
                              onMassMigrate: () => context.push(
                                '/massMigration',
                                extra: (manga.itemType, manga),
                              ),
                              onExitUp: () => _topBarFocus.requestFocus(),
                            ),
                          ),
                          Expanded(
                            child: TvDetailEpisodesPanel(
                              heading: length,
                              title: manga.name ?? '',
                              episodes: episodes,
                              resumeId: resume?.id,
                              loading: !hasLive && episodes.isEmpty,
                              onExitLeft: () =>
                                  _actionFocus[_lastAction].requestFocus(),
                              filler: ref
                                  .watch(chapterFactsProvider(manga.id!))
                                  .filler,
                              onOpen: (c) => c.pushToReaderView(
                                context,
                                ignoreIsRead: true,
                              ),
                              nameOf: (c) => chapterDisplayName(
                                c,
                                manga,
                                l10n,
                                byNumber: byNumber,
                                web: web?.byChapter[c.id],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleLibrary() {
    final model = manga;
    // As on the other title pages: with Undo, and an imported copy goes.
    if (model.favorite ?? false) {
      unawaited(removeTitles([model]));
      if (model.isImported && context.canPop()) context.pop();
      return;
    }
    putInLibrary(model);
    mangaRepository.save(model);
    _linkFound(model);
    setState(() {});
  }

  // Choosing categories adds a title too.
  Future<void> _setCategories() async {
    final model = manga;
    final held = model.favorite ?? false;
    await showCategorySelectionDialog(
      context: context,
      ref: ref,
      itemType: model.itemType,
      singleManga: model,
    );
    if (mounted && !held && (model.favorite ?? false)) _linkFound(model);
  }

  void _linkFound(Manga model) {
    final container = ProviderScope.containerOf(context, listen: false);
    unawaited(
      ref
          .read(trackerLinksProvider)
          .linkFound(
            model,
            offer: (link) => markReadOffer(container, model, link),
          )
          .then((_) => linkBySourceIds([model])),
    );
  }

  /// With no tracker signed in, the settings rather than an empty sheet.
  void _openTracking() {
    final entries = trackRepository.getAllPreferences();
    if (entries.isEmpty) {
      context.push('/track');
      return;
    }
    openTrackingMenu(context: context, manga: manga, entries: entries);
  }

  void _openInBrowser() {
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    if (source == null || manga.link == null) return;
    context.push(
      '/mangawebview',
      extra: {
        'url': '${source.baseUrl}${manga.link!.getUrlWithoutDomain}',
        'sourceId': source.id.toString(),
        'title': manga.name!,
      },
    );
  }
}
