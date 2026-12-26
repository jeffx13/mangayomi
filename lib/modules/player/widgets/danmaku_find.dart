import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// [count] comments as the app's language writes numbers.
String commentCount(BuildContext context, int count) =>
    NumberFormat.decimalPattern(context.l10n.localeName).format(count);

String _time(int seconds) => clockTime(Duration(seconds: seconds));

/// The episode's comments on other sites: a row for each, with what it has,
/// and by hand another show or episode.
class DanmakuFind extends ConsumerStatefulWidget {
  const DanmakuFind({super.key, required this.episode, this.onBack});

  final Chapter episode;

  /// Set where it was a tap further in.
  final VoidCallback? onBack;

  @override
  ConsumerState<DanmakuFind> createState() => _DanmakuFindState();
}

class _DanmakuFindState extends ConsumerState<DanmakuFind> {
  final _name = TextEditingController();
  final _focus = FocusNode();

  /// The site whose shows are offered, and the show whose episodes are.
  DanmakuSite? _site;
  DanmakuShow? _show;

  /// Whether the episode's number is being picked.
  bool _numbers = false;

  Future<List<DanmakuShow>>? _shows;

  /// The show's episodes, where none fits by its number.
  Future<List<DanmakuEpisode>>? _episodes;

  /// What was typed over the name, asked of the other sites too once a show
  /// of it is picked.
  String? _typed;

  DanmakuSearch get _search => ref.read(danmakuSearchProvider(widget.episode));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _search.start();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _choose(DanmakuSite site) {
    _typed = null;
    setState(() => _site = site);
    _findShows();
  }

  void _findShows() {
    final search = _search;
    // Its failure is shown in the list's place, which listens a frame later.
    final shows = search.shows(_site!, _typed ?? search.name)..ignore();
    setState(() {
      _shows = shows;
    });
  }

  Future<void> _pickShow(DanmakuShow show) async {
    final search = _search;
    final episodes = search.episodesOf(show);
    setState(() {
      _show = show;
      _episodes = episodes;
    });
    final List<DanmakuEpisode> list;
    try {
      list = await episodes;
    } catch (_) {
      // Shown in the list's place.
      return;
    }
    if (!mounted || _show != show) return;
    if (search.fitting(show, list) case final episode?) _pick(show, episode);
  }

  void _pick(DanmakuShow show, DanmakuEpisode episode) {
    _search.pick(show, episode, typed: _typed);
    _toSites();
  }

  void _toSites() => setState(() {
    _site = null;
    _show = null;
    _numbers = false;
    _typed = null;
  });

  void _submit(String text) {
    if (_site == null) {
      _search.searchAs(text);
      return;
    }
    _typed = text.trim().isEmpty ? null : text.trim();
    _show = null;
    _findShows();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(danmakuSearchProvider(widget.episode));
    return ListenableBuilder(
      listenable: search,
      builder: (context, _) {
        final name = _typed ?? search.name;
        if (!_focus.hasFocus && _name.text != name) _name.text = name;
        if (_numbers) return _numberPicker(search);
        final site = _site;
        if (site == null) return _sites(search);
        final show = _show;
        return show == null
            ? _showList(search, site)
            : _episodeList(search, show);
      },
    );
  }

  /// The name and the episode asked for.
  Widget _asked(DanmakuSearch search) {
    final tokens = context.shiori;
    final number = search.episode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s4,
        ShioriSpace.s16,
        ShioriSpace.s8,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s8,
          children: [
            Expanded(
              child: ShioriSearchField(
                controller: _name,
                focusNode: _focus,
                hint: context.l10n.search,
                onSubmitted: _submit,
              ),
            ),
            if (number != null && !search.film)
              Material(
                color: tokens.color.fg.withValues(alpha: Alphas.tint),
                borderRadius: BorderRadius.circular(ShioriShape.card),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _numbers = true),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ShioriSpace.s12,
                      end: ShioriSpace.s8,
                    ),
                    child: Row(
                      spacing: ShioriSpace.s4,
                      children: [
                        Text(
                          'E$number',
                          textDirection: TextDirection.ltr,
                          style: tokens.text.body.copyWith(
                            color: tokens.color.fg,
                          ),
                        ),
                        Icon(
                          Symbols.expand_more_rounded,
                          color: tokens.color.fgMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sites(DanmakuSearch search) {
    final l10n = context.l10n;
    final own =
        ref.watch(getDanmakuProvider(episode: widget.episode)).value ??
        const <Danmaku>[];
    final total =
        ref.watch(episodeDanmakuProvider(widget.episode)).value?.length ?? 0;
    final results = {for (final r in search.results) r.site: r};
    return PicturePanel(
      title: l10n.danmaku_find,
      note: total == 0
          ? null
          : l10n.danmaku_comments_count(commentCount(context, total)),
      onBack: widget.onBack,
      children: [
        _asked(search),
        if (own.isNotEmpty)
          _SiteRow(
            name: widget.episode.manga.value?.source ?? '',
            said: l10n.danmaku_from_source,
            count: own.length,
            on: search.ownOn,
            onSwitch: (on) => search.ownOn = on,
          ),
        for (final platform in search.platforms)
          _siteRow(search, platform.site, results[platform.site]),
      ],
    );
  }

  Widget _siteRow(
    DanmakuSearch search,
    DanmakuSite site,
    DanmakuResult? result,
  ) {
    final l10n = context.l10n;
    Widget button(String label, VoidCallback onPressed) => TextButton(
      style: TextButton.styleFrom(foregroundColor: context.shiori.color.fg),
      onPressed: onPressed,
      child: Text(label),
    );
    final name = site.label;
    switch (result?.state) {
      case null || DanmakuState.searching:
        return _SiteRow(
          name: name,
          said: l10n.danmaku_searching,
          waiting: true,
        );
      case DanmakuState.found:
        return _SiteRow(
          name: name,
          said: _episodeLine(result!),
          // A number in front would move behind the name, right to left.
          saidDirection: TextDirection.ltr,
          count: result.count,
          on: result.on,
          onSwitch: (on) => search.setOn(site, on),
          onTap: () => _choose(site),
        );
      case DanmakuState.unsure:
        return _SiteRow(
          name: name,
          said: _doubt(search, result!),
          doubt: true,
          action: button(l10n.danmaku_use_it, () => search.use(site)),
          onTap: () => _choose(site),
        );
      case DanmakuState.notFound:
        return _SiteRow(
          name: name,
          said: l10n.danmaku_not_there,
          muted: true,
          action: button(l10n.danmaku_choose, () => _choose(site)),
          onTap: () => _choose(site),
        );
      case DanmakuState.refused || DanmakuState.unreachable:
        return _SiteRow(
          name: name,
          said: l10n.danmaku_no_answer(name),
          muted: true,
          action: button(l10n.retry, () => search.retry(site)),
          onTap: () => _choose(site),
        );
    }
  }

  String _episodeLine(DanmakuResult result) {
    final episode = result.episode!;
    final title = plainText(episode.title);
    final number = episode.number;
    final said = title.isEmpty
        ? 'E${number ?? 1}'
        : number == null || title.contains('$number')
        ? title
        : '$number $title';
    return [said, if (result.seconds > 0) _time(result.seconds)].join(' · ');
  }

  String _doubt(DanmakuSearch search, DanmakuResult result) {
    final l10n = context.l10n;
    return switch (result.doubt) {
      DanmakuDoubt.length => l10n.danmaku_unsure_length(
        _time(result.seconds),
        _time(search.videoSeconds),
      ),
      DanmakuDoubt.season => l10n.danmaku_unsure_season,
      DanmakuDoubt.issue => l10n.danmaku_unsure_name(
        plainText(result.episode!.title),
      ),
      DanmakuDoubt.name ||
      null => l10n.danmaku_unsure_name(result.show?.title ?? ''),
    };
  }

  /// What a list of its own shows while it is on its way, or when it did not
  /// come or is empty.
  Widget _listOf<T>(
    Future<List<T>>? future,
    VoidCallback onRetry,
    Widget Function(List<T> list) build,
  ) => FutureBuilder<List<T>>(
    future: future,
    builder: (context, found) {
      if (found.connectionState != ConnectionState.done) {
        return const ShioriLoading();
      }
      if (found.hasError) {
        return ErrorState(
          detail: '${found.error}',
          onRetry: onRetry,
          compact: true,
        );
      }
      final list = found.data!;
      if (list.isEmpty) {
        return ShioriEmptyState(
          mood: ShioriMood.searching,
          title: context.l10n.no_result,
          compact: true,
        );
      }
      return build(list);
    },
  );

  Widget _showList(DanmakuSearch search, DanmakuSite site) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final result = search.results.where((r) => r.site == site).firstOrNull;
    return PicturePanel(
      title: site.label,
      note: l10n.danmaku_choose_show,
      onBack: _toSites,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _asked(search),
          Flexible(
            child: _listOf<DanmakuShow>(
              _shows,
              _findShows,
              (shows) => ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: shows.length,
                itemBuilder: (context, i) => _showRow(shows[i]),
              ),
            ),
          ),
          if (result != null && result.picked)
            ShioriListRow(
              leading: const Icon(Symbols.restart_alt_rounded),
              title: l10n.danmaku_search_again,
              onTap: () {
                search.forget(site);
                _toSites();
              },
            ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s12,
              ShioriSpace.s16,
              ShioriSpace.s12,
            ),
            child: Text(l10n.danmaku_choice_stays, style: tokens.caption),
          ),
        ],
      ),
    );
  }

  Widget _showRow(DanmakuShow show) {
    final tokens = context.shiori;
    // Youku names the year and the kind in one.
    final about = show.kind.contains('·')
        ? show.kind
        : [
            if (show.year != null) '${show.year}',
            if (show.kind.isNotEmpty) show.kind,
            if (show.episodeCount case final n? when n > 0)
              context.l10n.n_episodes(n),
          ].join(' · ');
    return InkWell(
      onTap: () => _pickShow(show),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16,
          vertical: ShioriSpace.s8,
        ),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            ShioriThumbnail(
              height: tokens.scaled(56),
              child: show.cover.isEmpty
                  ? Icon(Symbols.movie_rounded, color: tokens.color.fgMuted)
                  : Image(
                      image: CustomExtendedNetworkImageProvider(show.cover),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => Icon(
                        Symbols.movie_rounded,
                        color: tokens.color.fgMuted,
                      ),
                    ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    show.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.row.copyWith(color: tokens.color.fg),
                  ),
                  if (about.isNotEmpty) Text(about, style: tokens.caption),
                ],
              ),
            ),
            Icon(Symbols.chevron_right_rounded, color: tokens.color.fgMuted),
          ],
        ),
      ),
    );
  }

  Widget _episodeList(DanmakuSearch search, DanmakuShow show) => PicturePanel(
    title: show.title,
    note: context.l10n.danmaku_choose_episode,
    onBack: () => setState(() => _show = null),
    body: _listOf<DanmakuEpisode>(
      _episodes,
      () => _pickShow(show),
      (episodes) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
        itemCount: episodes.length,
        itemBuilder: (context, i) {
          final episode = episodes[i];
          final title = plainText(episode.title);
          final number = 'E${episode.number ?? i + 1}';
          return ShioriListRow(
            title: title.isEmpty ? number : title,
            subtitle: [
              if (title.isNotEmpty && episode.number != null) number,
              if (episode.day case final day?)
                dateFormat(
                  null,
                  stringDate: '$day',
                  useRelativeTimesTamps: false,
                  ref: ref,
                  context: context,
                ),
              if (episode.seconds > 0) _time(episode.seconds),
            ].join(' · '),
            onTap: () => _pick(show, episode),
          );
        },
      ),
    ),
  );

  Widget _numberPicker(DanmakuSearch search) {
    final current = search.episode ?? 1;
    var last = current + 24;
    for (final result in search.results) {
      final count = result.show?.episodeCount ?? 0;
      if (count > last) last = count;
    }
    final tokens = context.shiori;
    final extent = tokens.scaled(48);
    const width = 72.0;
    return PicturePanel(
      title: context.l10n.episodes,
      onBack: () => setState(() => _numbers = false),
      body: LayoutBuilder(
        builder: (context, box) {
          final across = ((box.maxWidth - ShioriSpace.s16) / width).ceil();
          final row = (current - 1) ~/ across;
          return GridView.builder(
            controller: ScrollController(
              initialScrollOffset: row < 2 ? 0 : (row - 1) * extent,
              keepScrollOffset: false,
            ),
            shrinkWrap: true,
            padding: const EdgeInsets.all(ShioriSpace.s8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: across,
              mainAxisExtent: extent,
            ),
            itemCount: last,
            itemBuilder: (context, i) {
              final number = i + 1;
              return Semantics(
                selected: number == current,
                child: Material(
                  color: number == current
                      ? tokens.color.chosen
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(ShioriShape.card),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    autofocus: number == current,
                    onTap: () {
                      search.askFor(number);
                      _toSites();
                    },
                    child: Center(
                      child: Text(
                        '$number',
                        style: tokens.text.row.copyWith(color: tokens.color.fg),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// A site, what it has, and what can be done about that.
class _SiteRow extends StatelessWidget {
  const _SiteRow({
    required this.name,
    required this.said,
    this.count,
    this.on = false,
    this.onSwitch,
    this.action,
    this.onTap,
    this.waiting = false,
    this.doubt = false,
    this.muted = false,
    this.saidDirection,
  });

  final String name, said;
  final TextDirection? saidDirection;
  final int? count;
  final bool on, waiting, doubt, muted;
  final ValueChanged<bool>? onSwitch;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final dim = muted || onSwitch != null && !on;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.scaled(60)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ShioriSpace.s16,
            ShioriSpace.s4,
            ShioriSpace.s12,
            ShioriSpace.s4,
          ),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.text.row.copyWith(
                        color: dim ? tokens.color.fgMuted : tokens.color.fg,
                      ),
                    ),
                    Text(
                      said,
                      textDirection: saidDirection,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: doubt
                          ? tokens.caption.copyWith(
                              color: tokens.color.offline.foreground,
                            )
                          : tokens.caption,
                    ),
                  ],
                ),
              ),
              if (count != null)
                Text(
                  commentCount(context, count!),
                  style: tokens.text.meta.copyWith(
                    color: tokens.color.fg,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              if (waiting)
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: ShioriSpace.s16),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ?action,
              if (onSwitch != null)
                Semantics(
                  label: name,
                  child: Switch(value: on, onChanged: onSwitch),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
