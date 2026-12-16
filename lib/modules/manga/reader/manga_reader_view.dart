import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/modules/manga/reader/reader_view.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final chapterData = ref.watch(mangaReaderProvider(chapterId));
    // The chapter as stored, for the bar and the web view link while its pages
    // haven't loaded.
    final stored = chapterRepository.findByIdSync(chapterId);
    Future<void> retry() async {
      final chapter = await chapterRepository.findById(chapterId);
      if (chapter != null) {
        await ChapterCache().expire(chapter);
        ref.invalidate(getChapterPagesProvider(chapter: chapter));
      }
      ref.invalidate(mangaReaderProvider(chapterId));
    }

    // The source's own page for the chapter, where a reader can see why it
    // returns nothing; local archives have none.
    final webView =
        stored == null || (stored.manga.value?.isLocalArchive ?? true)
        ? null
        : buildWebViewData(stored);
    void openWebView() => context.push("/mangawebview", extra: webView);

    if (chapterData.isRefreshing || chapterData.isReloading) {
      return scaffoldWith(context, ref, stored, const ProgressCenter());
    }
    return chapterData.when(
      loading: () => scaffoldWith(context, ref, stored, const ProgressCenter()),
      error: (error, _) {
        if (chapterData.isRefreshing || chapterData.isReloading) {
          return scaffoldWith(context, ref, stored, const ProgressCenter());
        }
        final manga = stored?.manga.value;
        if (error is SourceNotInstalled && manga != null) {
          // Retrying cannot install the extension: offer to move the series
          // to a source that is.
          return scaffoldWith(
            context,
            ref,
            stored,
            ErrorState(
              message: l10n.source_not_added,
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
          return scaffoldWith(
            context,
            ref,
            stored,
            ErrorState(
              message: '$error',
              onRetry: retry,
              secondaryLabel: folders,
              secondaryIcon: Symbols.folder_open_rounded,
              onSecondary: folders == null
                  ? null
                  : () async {
                      await context.push('/downloads');
                      if (context.mounted) await retry();
                    },
            ),
          );
        }
        return scaffoldWith(
          context,
          ref,
          stored,
          ErrorState(
            detail: error.toString(),
            onRetry: retry,
            secondaryLabel: webView == null ? null : l10n.webview,
            secondaryIcon: Symbols.public_rounded,
            onSecondary: webView == null ? null : openWebView,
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
              onRetry: retry,
              secondaryLabel: webView == null ? null : l10n.webview,
              secondaryIcon: Symbols.public_rounded,
              onSecondary: webView == null ? null : openWebView,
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
        if (didPop) releaseReaderScreen();
      },
      child: Scaffold(
        backgroundColor: context.shiori.color.ink0,
        appBar: AppBar(
          titleSpacing: 0,
          centerTitle: false,
          title: ChapterBarTitle(chapter: chapter),
          // scaffoldWith is only the loading / error / no-pages states, whose
          // bodies have nothing focusable. Without this the d-pad has no starting
          // point on TV and cannot even reach the back button. IconButton, not
          // BackButton, because only IconButton takes autofocus.
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            autofocus: isTv,
            icon: const BackButtonIcon(),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: body,
      ),
    );
  }
}
