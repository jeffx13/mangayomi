import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/title/detail_overflow_actions.dart';
import 'package:mangayomi/modules/title/manga_details_view.dart';
import 'package:mangayomi/services/ended_titles.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/library/utils/rescan_local_library.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/new_chapters/turns.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/utils.dart';

final _askedOnOpen = Provider((_) => <int, int>{});

class MangaReaderDetail extends ConsumerStatefulWidget {
  final int mangaId;
  const MangaReaderDetail({super.key, required this.mangaId});

  @override
  ConsumerState<MangaReaderDetail> createState() => _MangaReaderDetailState();
}

class _MangaReaderDetailState extends ConsumerState<MangaReaderDetail> {
  bool _isLoading = false;

  /// The cover that was tapped, and the row as read then: the page is drawn
  /// with it in the first frame, which the cover flies into.
  ({Object tag, ImageProvider? image})? _flight;
  Manga? _atOpening;

  bool _pulling = false;

  /// Why the title still has no chapter.
  Object? _failure;

  bool _hadManga = false;
  bool? _hadSource;

  /// Outlives the page, which may be left while a load runs.
  late final ProviderContainer _container;

  VoidCallback? _leaveCheck;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    final manga = mangaRepository.findById(widget.mangaId);
    _isLoading = manga != null && _neverHad(manga);
    _flight = takeCoverFlight(widget.mangaId);
    _atOpening = manga;
    _open();
  }

  @override
  void dispose() {
    _leaveCheck?.call();
    super.dispose();
  }

  bool _neverHad(Manga manga) =>
      !(manga.isLocalArchive ?? false) &&
      (manga.neverLoaded || chapterRepository.countByMangaId(manga.id) == 0);

  /// Loads a title without a list, and looks for new chapters of one with.
  Future<void> _open() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final manga = mangaRepository.findById(widget.mangaId);
    if (manga == null) return;
    if (_neverHad(manga)) {
      await _load(manga, isInit: true);
    } else {
      await _lookQuietly(manga);
    }
  }

  Future<void> _fetch({required bool isInit, required bool showToast}) async {
    final provider = updateMangaDetailProvider(
      mangaId: widget.mangaId,
      isInit: isInit,
      showToast: showToast,
    );
    _container.invalidate(provider);
    final loading = _container.listen(provider.future, (_, _) {});
    try {
      await loading.read();
    } finally {
      loading.close();
    }
  }

  /// The TV's anime page has no place for a load or a failure.
  bool _listsItself(Manga manga) => isTv && manga.itemType == ItemType.anime;

  /// Without chapters a failure shows in their place, else in a message.
  Future<void> _load(Manga manga, {required bool isInit}) async {
    final inPlace =
        !_listsItself(manga) &&
        chapterRepository.countByMangaId(widget.mangaId) == 0;
    setState(() {
      _isLoading = true;
      _failure = null;
    });
    try {
      await _fetch(isInit: isInit, showToast: !inPlace);
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'updateMangaDetail');
      _failure = e;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _lookQuietly(Manga manga) async {
    if ((manga.isLocalArchive ?? false) ||
        !sourceRepository.hasSourceOf(manga)) {
      return;
    }
    final asked = ref.read(_askedOnOpen);
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!dueOnOpen(
      manga,
      asked: asked[widget.mangaId] ?? 0,
      now: now,
      ended: () => hasEndedInFull(manga),
    )) {
      return;
    }
    asked[widget.mangaId] = now;
    try {
      await _fetch(isInit: false, showToast: false);
    } catch (e, stack) {
      if (checkOf(e) case final check?) {
        _leaveCheck = siteChecks.waitFor(
          check,
          () => _load(manga, isInit: false),
          who: widget.mangaId,
        );
      }
      recordError(
        e,
        stack: stack,
        source: 'updateMangaDetail',
        level: LogLevel.warning,
      );
    }
  }

  Future<void> _refresh(Manga manga, {required bool sourceExist}) async {
    if (manga.isLocalArchive ?? false) {
      if (_isLoading) return;
      setState(() => _isLoading = true);
      await rescanLocalLibrary(ref);
      if (mounted) setState(() => _isLoading = false);
    } else if (!sourceExist) {
      botToast(context.l10n.source_not_installed_named(manga.source ?? ''));
    } else if (!_isLoading) {
      await _load(manga, isInit: false);
    }
  }

  Widget _failed(Manga manga) {
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    void retry() {
      if (mounted) _load(manga, isInit: true);
    }

    return ErrorState(
      key: ObjectKey(_failure),
      compact: true,
      who: source?.name,
      detail: _failure,
      onRetry: retry,
      action: updateSourceAction(source, onUpdated: retry),
      secondaryLabel: context.l10n.webview,
      secondaryIcon: Symbols.public_rounded,
      // Past a site's check in the browser, the list is asked for again.
      onSecondary: () async {
        await openTitleWebsite(context, manga);
        retry();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var manga = ref.watch(
      getMangaDetailStreamProvider(mangaId: widget.mangaId),
    );
    if (manga.isLoading && !manga.hasValue && _atOpening != null) {
      manga = AsyncData(_atOpening);
    }
    final page = Scaffold(
      body: manga.when(
        data: (manga) {
          if (manga == null) {
            // The title was deleted while its page was open.
            if (_hadManga) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && context.canPop()) context.pop();
              });
            }
            return const ShioriLoading();
          }
          _hadManga = true;
          return StreamBuilder<bool>(
            initialData: sourceRepository.hasSourceOf(manga),
            stream: sourceRepository.watchHasSourceOf(manga),
            builder: (context, snapshot) {
              final sourceExist = snapshot.data!;
              // Installed from this page: the title loads without a pull.
              if (_hadSource == false && sourceExist) _open();
              _hadSource = sourceExist;
              final listed =
                  chapterRepository.countByMangaId(widget.mangaId) > 0;
              return RefreshIndicator(
                onRefresh: () async {
                  _pulling = true;
                  await _refresh(manga, sourceExist: sourceExist);
                  _pulling = false;
                },
                child: Stack(
                  children: [
                    MangaDetailsView(
                      manga: manga,
                      sourceExist: sourceExist,
                      checkForUpdate: (value) =>
                          _refresh(manga, sourceExist: sourceExist),
                      instead: _isLoading
                          ? const ShioriLoading()
                          : _failure != null
                          ? _failed(manga)
                          : null,
                    ),
                    // Over a list; an empty one says so in its place.
                    if (_isLoading &&
                        !_pulling &&
                        (listed || _listsItself(manga)))
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: EdgeInsets.only(top: ShioriSpace.s32),
                          child: Center(child: RefreshProgressIndicator()),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
        error: (Object error, StackTrace stackTrace) {
          return ErrorState(detail: error);
        },
        loading: () {
          return const ShioriLoading();
        },
      ),
    );
    return CoverFlightScope(flight: _flight, child: page);
  }
}
