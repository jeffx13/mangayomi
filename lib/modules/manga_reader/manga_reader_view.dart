import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/modules/manga_reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga_reader/managers/screen_hold.dart';
import 'package:mangayomi/modules/manga_reader/reader_view.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:shiori/shiori.dart';

/// The manga reader's route: the chapter's pages once loaded, and until
/// then the loading, error and no-pages states.
class MangaReaderView extends ConsumerStatefulWidget {
  final int chapterId;
  const MangaReaderView({super.key, required this.chapterId});

  @override
  ConsumerState<MangaReaderView> createState() => _MangaReaderViewState();
}

class _MangaReaderViewState extends ConsumerState<MangaReaderView> {
  int get chapterId => widget.chapterId;

  final bool _atEnd = ReaderChapterNavigation.consumeOpenAt() == 1;

  /// What failed since the reader was opened: two copies would lead only to
  /// each other.
  static final _failed = <int>{};

  late final StreamSubscription<void> _connection;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _connection = connectionBack.listen(
      (_) => _retryFailed(),
      onError: (Object _) {},
    );
    _lifecycle = AppLifecycleListener(onResume: _retryFailed);
  }

  @override
  void dispose() {
    unawaited(_connection.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  /// Opens the chapter anew if it failed, as one without network does.
  void _retryFailed() {
    final data = ref.read(mangaReaderProvider(chapterId));
    if (data.hasError && !data.isLoading) unawaited(_retry());
  }

  Future<void> _retry() async {
    final chapter = await chapterRepository.findById(chapterId);
    if (chapter != null) {
      await ChapterCache().expire(chapter);
      if (!mounted) return;
      ref.invalidate(getChapterPagesProvider(chapter: chapter));
    }
    if (mounted) ref.invalidate(mangaReaderProvider(chapterId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final chapterData = ref.watch(mangaReaderProvider(chapterId));
    // The chapter as stored, for the bar and the web view link while its pages
    // haven't loaded.
    final stored = chapterRepository.findByIdSync(chapterId);
    // The source's own page for the chapter, where a reader can see why it
    // returns nothing; local archives have none.
    final webView =
        stored == null || (stored.manga.value?.isLocalArchive ?? true)
        ? null
        : buildWebViewData(stored);
    // Back from the site's page, which may have passed its check.
    Future<void> openWebView() async {
      await context.push("/mangawebview", extra: webView);
      if (mounted) await _retry();
    }

    Widget? updateAction() {
      final manga = stored?.manga.value;
      if (manga == null || (manga.isLocalArchive ?? false)) return null;
      return updateSourceAction(
        getSource(
          manga.lang!,
          manga.source!,
          manga.sourceId,
          installedOnly: true,
        ),
        onUpdated: () {
          if (context.mounted) _retry();
        },
      );
    }

    if (chapterData.isRefreshing || chapterData.isReloading) {
      return scaffoldWith(context, ref, stored, const ShioriLoading());
    }
    Widget? anotherWay(Chapter? failed) {
      final way = failed == null ? null : _wayPast(failed);
      if (way == null) return null;
      final group = way.copy?.scanlator?.trim() ?? '';
      return ShioriButton.quiet(
        label: way.copy == null
            ? l10n.next_chapter
            : group.isEmpty
            ? l10n.reader_read_copy
            : l10n.reader_read_from(group),
        icon: way.copy == null
            ? Symbols.skip_next_rounded
            : Symbols.swap_horiz_rounded,
        // A group's name takes a second line rather than being cut.
        maxLines: 2,
        onPressed: () {
          ReaderChapterNavigation.markNavigatingToChapter();
          pushReplacementMangaReaderView(
            context: context,
            chapter: way.copy ?? way.next!,
          );
        },
      );
    }

    return chapterData.when(
      loading: () => scaffoldWith(context, ref, stored, const ShioriLoading()),
      error: (error, _) {
        if (chapterData.isRefreshing || chapterData.isReloading) {
          return scaffoldWith(context, ref, stored, const ShioriLoading());
        }
        final manga = stored?.manga.value;
        if (error is SourceNotInstalled && manga != null) {
          // Retrying cannot install the extension: offer to install it, or to
          // move the series to a source that is.
          final offer = offeredSourceOf(manga);
          return scaffoldWith(
            context,
            ref,
            stored,
            ErrorState(
              message: l10n.source_not_added,
              action: offer == null
                  ? null
                  : InstallSourcesButton(
                      sources: [offer],
                      label: l10n.install_named(offer.name ?? ''),
                      autofocus: isTv,
                      onDone: (installed) {
                        if (installed && context.mounted) _retry();
                      },
                    ),
              secondaryLabel: l10n.migrate,
              secondaryIcon: Symbols.swap_horiz_rounded,
              onSecondary: () => context.push('/migrate', extra: manga),
            ),
          );
        }
        if (error is LocalFileUnavailable) {
          final folders = switch (error.problem) {
            LocalFileProblem.folderNotSetUp => l10n.set_up_folders,
            LocalFileProblem.folderUnreachable => l10n.repick_folder,
            _ => null,
          };
          final (title, advice) = localFileProblemWords(
            l10n,
            error.problem,
            error.folder,
          );
          return scaffoldWith(
            context,
            ref,
            stored,
            ErrorState(
              message: title,
              advice: advice,
              // Setting the folder up is what helps, and tries again itself.
              onRetry: folders == null ? _retry : null,
              action: folders == null
                  ? null
                  : ShioriButton(
                      label: folders,
                      autofocus: isTv,
                      onPressed: () async {
                        await context.push(
                          '/downloads',
                          extra: const SettingsTarget(
                            tab: SettingsTab.localFolders,
                          ),
                        );
                        if (context.mounted) await _retry();
                      },
                    ),
            ),
          );
        }
        return scaffoldWith(
          context,
          ref,
          stored,
          ErrorState(
            who: manga?.source,
            detail: error,
            action: updateAction(),
            onRetry: _retry,
            secondaryLabel: webView == null ? null : l10n.webview,
            secondaryIcon: Symbols.public_rounded,
            onSecondary: webView == null ? null : openWebView,
            more: anotherWay(stored),
          ),
        );
      },
      data: (data) {
        final chapter = data.chapter;
        final model = data.pages;

        if (model.pageUrls.isEmpty) {
          // No pages is a failure like any other: say so, and offer to retry or
          // to open the source's page.
          return scaffoldWith(
            context,
            ref,
            chapter,
            ErrorState(
              message: l10n.error_no_pages_available,
              action: updateAction(),
              onRetry: _retry,
              secondaryLabel: webView == null ? null : l10n.webview,
              secondaryIcon: Symbols.public_rounded,
              onSecondary: webView == null ? null : openWebView,
              more: anotherWay(chapter),
            ),
          );
        }

        return MangaChapterPageGallery(
          chapter: chapter,
          chapterUrlModel: model,
          atEnd: _atEnd,
        );
      },
    );
  }

  /// Past a chapter that will not load: another group's copy of it, else the
  /// chapter after it.
  ({Chapter? copy, Chapter? next})? _wayPast(Chapter failed) {
    final manga = failed.manga.value;
    if (manga == null) return null;
    _failed.add(failed.id!);
    final copy = manga
        .copiesOf([failed])
        .firstWhereOrNull((c) => !_failed.contains(c.id));
    if (copy != null) return (copy: copy, next: null);
    final list = manga.getChapterListForReading(current: failed);
    final at = list.indexWhere((c) => c.id == failed.id);
    if (at < 0 || at + 1 >= list.length) return null;
    return (copy: null, next: list[at + 1]);
  }

  /// The loading, error and no-pages states, under a bar showing which
  /// chapter is opening, like the reader's own top bar.
  Widget scaffoldWith(
    BuildContext context,
    WidgetRef ref,
    Chapter? chapter,
    Widget body,
  ) {
    // A chapter switch leaves the previous reader's screen state held for this
    // route; backing out before the pages load must give it back.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        releaseReaderScreen();
        ReaderController.forgetFinished();
        _failed.clear();
      },
      // Locked, a stray tap between chapters closes nothing.
      child: IgnorePointer(
        ignoring: readerLock.locked.value && body is ShioriLoading,
        child: Scaffold(
          backgroundColor: context.shiori.color.ink0,
          appBar: AppBar(
            titleSpacing: 0,
            centerTitle: false,
            title: Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s16),
              child: ChapterBarTitle(chapter: chapter),
            ),
            // An IconButton takes autofocus: on a TV these states have nothing else to.
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              autofocus: isTv,
              icon: const BackButtonIcon(),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: body,
        ),
      ),
    );
  }
}
