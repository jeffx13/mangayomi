import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/title/widgets/related_cards.dart';
import 'package:mangayomi/modules/title/widgets/related_format.dart';
import 'package:mangayomi/modules/title/widgets/related_order.dart';
import 'package:mangayomi/modules/widgets/about_title_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/fetch_watch_order.dart';
import 'package:mangayomi/services/discovery/library_titles.dart';
import 'package:mangayomi/services/discovery/media_catalog_resolver.dart';
import 'package:mangayomi/services/discovery/media_lookup_context.dart';
import 'package:mangayomi/services/discovery/recommendation.dart';
import 'package:mangayomi/services/discovery/related_titles.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/discovery/western_watch_order.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Relations of a title's own line, which "In order" lists.
const _ofTheOrder = {
  'SEQUEL',
  'PREQUEL',
  'PARENT',
  'SIDE_STORY',
  'SPIN_OFF',
  'ALTERNATIVE',
  'ALTERNATIVE_SETTING',
  'ALTERNATIVE_VERSION',
  'SUMMARY',
  'FULL_STORY',
  'COMPILATION',
};

class _Part<T> {
  T? value;
  Object? error;
  bool loading = true;

  /// Which request the answer must come from.
  int run = 0;
}

/// A part shows only when it has something.
class RelatedScreen extends StatefulWidget {
  const RelatedScreen({super.key, required this.mangaId});

  final int mangaId;

  @override
  State<RelatedScreen> createState() => _RelatedScreenState();
}

class _RelatedScreenState extends State<RelatedScreen> {
  late final Manga? _manga = mangaRepository.findById(widget.mangaId);
  late final List<Track> _tracks = trackRepository.getAllByMangaId(
    widget.mangaId,
  );
  late final MediaLookupContext _media = MediaLookupContext.fromManga(
    _manga!,
    tracks: _tracks,
  );

  final _planner = WesternWatchOrderPlanner();
  final _resolver = MediaCatalogResolver();
  final _order = _Part<WatchOrderPlan?>();
  final _same = _Part<List<RelatedTitle>>();
  final _like = _Part<List<RecommendationResult>>();

  String? _source;

  final _currentRow = GlobalKey();
  bool _anchored = false;

  @override
  void initState() {
    super.initState();
    if (_manga == null) return;
    _loadOrder();
    _loadSame();
    _loadLike();
  }

  void _loadOrder() => _load(_order, () async {
    final run = _order.run;
    final plan = await fetchWatchOrderForMedia(
      _media,
      selectedSourceKey: _source,
      planner: _planner,
      catalogResolver: _resolver,
    );
    final listed = sequelTrack(_tracks);
    if (plan == null || listed == null || _media.itemType != ItemType.anime) {
      return plan;
    }
    // The list's site can take long: an order there is shows meanwhile.
    if (mounted && run == _order.run && _isOrder(plan)) {
      setState(
        () => _order
          ..value = plan
          ..loading = false,
      );
    }
    return withListedSequels(plan, listed);
  });

  void _loadSame() =>
      _load(_same, () => fetchRelatedTitles(_media.title, _media.itemType));

  void _loadLike() => _load(
    _like,
    () => getRecommendations(_media, catalogResolver: _resolver),
  );

  Future<void> _load<T>(_Part<T> part, Future<T> Function() ask) async {
    final run = ++part.run;
    part
      ..loading = true
      ..error = null;
    try {
      final value = await ask();
      if (!mounted || run != part.run) return;
      setState(
        () => part
          ..value = value
          ..loading = false,
      );
    } catch (error) {
      if (!mounted || run != part.run) return;
      setState(
        () => part
          ..error = error
          ..loading = false,
      );
    }
  }

  void _retry(VoidCallback load) {
    ServiceAvailability.forget();
    load();
    setState(() {});
  }

  /// Whether [plan] has anything besides the title it was opened from.
  static bool _isOrder(WatchOrderPlan plan) =>
      plan.partial ||
      plan.items.any((item) => item.role != WatchOrderRole.current);

  bool get _hasOrder {
    final plan = _order.value;
    return !_order.loading &&
        _order.error == null &&
        plan != null &&
        _isOrder(plan);
  }

  /// The failure every part ran into, to be said once; null otherwise.
  Object? get _allFailedAlike {
    final errors = [_order.error, _same.error, _like.error];
    if (errors.any((error) => error == null)) return null;
    final words = {for (final error in errors) failureInWords(error!)};
    return words.length == 1 ? errors.first : null;
  }

  /// The same story in other forms: what "In order" lists is left out of it.
  List<RelatedTitle> get _otherForms => [
    for (final related in _same.value ?? const <RelatedTitle>[])
      if (!((_order.loading || _hasOrder) &&
          related.itemType == _media.itemType &&
          _ofTheOrder.contains(related.relation)))
        related,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final manga = _manga;
    if (manga == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.related_titles)),
        body: _nothing(l10n),
      );
    }
    // Read anew each time: a title may have been added from a search.
    final library = LibraryTitles();
    final parts = [
      ..._orderPart(library, l10n),
      ..._samePart(library, l10n),
      ..._likePart(library, l10n),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.related_titles)),
      body: SingleChildScrollView(
        padding:
            pageInsets(context) +
            const EdgeInsets.only(bottom: ShioriSpace.s16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpace.s16,
                    vertical: ShioriSpace.s4,
                  ),
                  child: Text(
                    manga.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.shiori.text.body.copyWith(
                      color: context.shiori.color.fgMuted,
                    ),
                  ),
                ),
                if (_allFailedAlike case final error?)
                  ErrorState(
                    detail: error,
                    onRetry: () => _retry(() {
                      _loadOrder();
                      _loadSame();
                      _loadLike();
                    }),
                  )
                else ...[
                  ...parts,
                  if (parts.isEmpty) _nothing(l10n),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nothing(AppLocalizations l10n) => ShioriEmptyState(
    mood: ShioriMood.smiling,
    title: l10n.related_none,
    compact: true,
    actionLabel: l10n.creator_search_all,
    onAction: () => context.push(
      '/globalSearch',
      extra: (withoutDub(_manga?.name ?? ''), _manga!.itemType),
    ),
  );

  Widget get _loading => const Padding(
    padding: EdgeInsets.all(ShioriSpace.s16),
    child: Center(child: ShioriLoading.inline()),
  );

  Widget _header(String title) =>
      ShioriSectionHeader(title: title, overline: true);

  Widget _line(String message, VoidCallback load) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      ShioriSpace.s16,
      0,
      ShioriSpace.s8,
      0,
    ),
    child: Row(
      spacing: ShioriSpace.s8,
      children: [
        Expanded(
          child: Text(
            message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.shiori.caption,
          ),
        ),
        ShioriButton.quiet(
          label: context.l10n.retry,
          onPressed: () => _retry(load),
        ),
      ],
    ),
  );

  List<Widget> _orderPart(LibraryTitles library, AppLocalizations l10n) {
    final header = _header(l10n.related_in_order);
    if (_order.loading) return [_loading];
    if (_order.error case final error?) {
      return [header, _line(failureInWords(error), _loadOrder)];
    }
    if (!_hasOrder) return const [];
    final plan = _order.value!;
    _anchorOnCurrent();
    final here = plan.items.any((item) => item.role == WatchOrderRole.current);
    return [
      header,
      if (plan.source.kind != WatchOrderSourceKind.animeReleaseOrder)
        WatchOrderSourceSelector(
          plan: plan,
          title: _media.title,
          onChosen: (key) {
            _source = key;
            _retry(_loadOrder);
          },
        ),
      if (plan.partial) _line(l10n.watch_order_incomplete, _loadOrder),
      for (final (i, item) in plan.items.indexed)
        WatchOrderRow(
          key: ValueKey(item.key),
          item: item,
          fromType: _media.itemType,
          fromId: widget.mangaId,
          fromKey: _currentRow,
          library: library,
          first: i == 0 && !here,
          onOpen: _open,
        ),
    ];
  }

  /// Once: the start of a long franchise hides where one is in it.
  void _anchorOnCurrent() {
    if (_anchored) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _currentRow.currentContext;
      if (_anchored || row == null) return;
      final position = Scrollable.maybeOf(row)?.position;
      if (position == null || !position.hasContentDimensions) return;
      _anchored = true;
      if (position.pixels == 0) {
        Scrollable.ensureVisible(row, alignment: 0.3);
      }
    });
  }

  List<Widget> _samePart(LibraryTitles library, AppLocalizations l10n) {
    final header = _header(l10n.related_same_story);
    if (_same.loading) return [_loading];
    if (_same.error case final error?) {
      return [header, _line(failureInWords(error), _loadSame)];
    }
    final found = _otherForms;
    if (found.isEmpty) return const [];
    final title = showKey(_media.title);
    return [
      header,
      RelatedCards([
        for (final (i, related) in found.indexed)
          () {
            final held = library.find(
              related.itemType,
              ids: related.ids,
              names: [
                related.title,
                related.names.english,
                related.names.native,
              ],
            );
            return RelatedCard(
              image: related.coverImage,
              title: relatedForm(l10n, related),
              subtitle: held != null
                  ? l10n.related_in_your_library
                  : showKey(related.title) != title
                  ? related.title
                  : related.relation.startsWith('ALTERNATIVE')
                  ? l10n.relation_alternative
                  : null,
              autofocus: i == 0 && !_hasOrder,
              onTap: () => _open(
                held,
                type: related.itemType,
                query: related.title,
                names: related.names,
              ),
            );
          }(),
      ]),
    ];
  }

  List<Widget> _likePart(LibraryTitles library, AppLocalizations l10n) {
    final header = _header(l10n.related_if_you_like);
    if (_like.loading) return [_loading];
    if (_like.error case final error?) {
      return [header, _line(failureInWords(error), _loadLike)];
    }
    final found = _like.value ?? const <RecommendationResult>[];
    if (found.isEmpty) return const [];
    return [
      header,
      RelatedCards([
        for (final (i, like) in found.indexed)
          () {
            final type = like.searchTarget.itemType;
            final held = library.find(
              type,
              ids: like.catalogIds,
              names: [like.titleEnglish, like.titleRomaji, like.titleNative],
            );
            return RelatedCard(
              image: like.imgURLs.firstOrNull,
              title: like.title,
              subtitle: held != null ? l10n.related_in_your_library : null,
              autofocus: i == 0 && !_hasOrder && _otherForms.isEmpty,
              onTap: () async {
                if (held == null) {
                  final search = await showAboutTitleSheet(
                    context,
                    title: like.title,
                    cover: like.imgURLs.firstOrNull,
                    facts: titleFactsOf(like),
                  );
                  if (!search || !mounted) return;
                }
                await _open(
                  held,
                  type: type,
                  query: like.searchTarget.query,
                  names: TitleNames(
                    english: like.titleEnglish,
                    native: like.titleNative,
                  ),
                );
              },
            );
          }(),
      ]),
    ];
  }

  Future<void> _open(
    int? held, {
    required ItemType type,
    required String query,
    required TitleNames names,
  }) async {
    if (held != null) {
      await context.push('/manga-reader/detail', extra: held);
    } else {
      await context.push(
        '/findTitle',
        extra: (SearchTarget(query: query, itemType: type), names),
      );
    }
    if (mounted) setState(() {});
  }
}
