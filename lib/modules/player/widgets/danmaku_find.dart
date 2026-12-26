import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// [count] comments as the app's language writes numbers.
String commentCount(BuildContext context, int count) =>
    NumberFormat.decimalPattern(context.l10n.localeName).format(count);

String _time(int seconds) => clockTime(Duration(seconds: seconds));

/// What [episode] of [show] is called besides its number.
String _nameOf(DanmakuEpisode episode, DanmakuShow show) {
  final name = ShowIssue.withoutShow(plainText(episode.title), show.title);
  final number = episode.number;
  return number == null
      ? name
      : name.replaceFirst(
          RegExp(
            '^第?\\s*0*$number(?:\\s*[集话話回]|(?![\\p{L}\\p{N}]))[\\s:：·—-]*',
            unicode: true,
          ),
          '',
        );
}

/// The episode's comments on other sites: a row for each with what it has, and
/// a tap further the show it was found in, with its episodes: the one taken is
/// ticked, and another one or another show is a tap away.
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

  /// The site that is open, and the show whose episodes are listed; [_choosing]
  /// while its shows are.
  DanmakuSite? _site;
  DanmakuShow? _show;
  bool _choosing = false;

  /// Whether the show was just picked, and none of its episodes yet.
  bool _guess = false;

  /// Whether the episode's number is being picked.
  bool _numbers = false;

  AsyncValue<List<DanmakuShow>> _shows = const AsyncLoading();
  AsyncValue<List<DanmakuEpisode>> _episodes = const AsyncLoading();

  /// What was typed over the name, asked of the other sites too once a show
  /// of it is picked.
  String? _typed;

  DanmakuSearch get _search => ref.read(danmakuSearchProvider(widget.episode));

  DanmakuResult? _resultOf(DanmakuSite site) =>
      _search.results.where((r) => r.site == site).firstOrNull;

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

  void _open(DanmakuSite site) {
    _typed = null;
    _site = site;
    final show = _resultOf(site)?.show;
    if (show == null) {
      _choose();
    } else {
      unawaited(_list(show));
    }
  }

  void _choose() {
    setState(() {
      _choosing = true;
      _guess = false;
    });
    unawaited(_findShows());
  }

  /// From its site's shows to the episodes of the one that was open.
  void _toEpisodes() => setState(() {
    _choosing = false;
    _typed = null;
  });

  Future<void> _findShows() async {
    final search = _search, site = _site!, typed = _typed;
    setState(() => _shows = const AsyncLoading());
    final shows = await AsyncValue.guard(
      () => search.shows(site, typed ?? search.name),
    );
    if (!mounted || _site != site || _typed != typed) return;
    setState(() => _shows = shows);
  }

  /// Lists the episodes of [show], and where it was just [picked] takes the one
  /// that is surely this episode.
  Future<void> _list(DanmakuShow show, {bool picked = false}) async {
    final search = _search;
    bool left() => !mounted || _show != show;
    setState(() {
      _show = show;
      _choosing = false;
      _guess = picked;
      _episodes = const AsyncLoading();
    });
    try {
      await for (final list in search.episodesOf(show)) {
        if (left()) return;
        setState(() => _episodes = AsyncData(list));
        if (!_guess) continue;
        if (search.fitting(show, list) case final episode?) {
          _pick(show, episode);
        }
      }
    } catch (error, stack) {
      if (!left()) setState(() => _episodes = AsyncError(error, stack));
    }
  }

  void _pick(DanmakuShow show, DanmakuEpisode episode) {
    _guess = false;
    _search.pick(show, episode, typed: _typed);
    _typed = null;
  }

  void _toSites() => setState(() {
    _site = null;
    _show = null;
    _choosing = false;
    _numbers = false;
    _typed = null;
  });

  void _submit(String text) {
    if (_site == null) {
      _search.searchAs(text);
      return;
    }
    _typed = text.trim().isEmpty ? null : text.trim();
    unawaited(_findShows());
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
        final site = _site, show = _show;
        if (site == null) return _sites(search);
        return _choosing || show == null
            ? _showList(search, site)
            : _episodeList(search, show);
      },
    );
  }

  /// The name asked for, and [numbered] the episode.
  Widget _asked(DanmakuSearch search, {bool numbered = false}) {
    final tokens = context.shiori;
    final number = numbered ? search.episode : null;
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
        _asked(search, numbered: true),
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
    void open() => _open(site);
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
          said: _found(search, result!),
          // A number in front would move behind the name, right to left.
          saidDirection: TextDirection.ltr,
          count: result.count,
          on: result.on,
          onSwitch: (on) => search.setOn(site, on),
          onTap: open,
        );
      // The very episode, in another cut.
      case DanmakuState.unsure when result!.doubt == DanmakuDoubt.length:
        return _SiteRow(
          name: name,
          said: _found(search, result),
          saidDirection: TextDirection.ltr,
          onSwitch: (_) => search.use(site),
          onTap: open,
        );
      case DanmakuState.unsure:
        return _SiteRow(
          name: name,
          said: _doubt(result!),
          doubt: true,
          action: button(l10n.danmaku_use_it, () => search.use(site)),
          onTap: open,
        );
      case DanmakuState.notFound:
        return _SiteRow(
          name: name,
          said: switch (result!.show) {
            final show? => l10n.danmaku_lacks_episode(show.title),
            null => l10n.danmaku_not_there,
          },
          muted: true,
          action: button(l10n.danmaku_choose, open),
          onTap: open,
        );
      case DanmakuState.refused || DanmakuState.unreachable:
        return _SiteRow(
          name: name,
          said: l10n.danmaku_no_answer(name),
          muted: true,
          action: button(l10n.retry, () => search.retry(site)),
          onTap: open,
        );
    }
  }

  /// What a site has: the show where it is called otherwise, the episode, and
  /// its length, with this video's where they differ.
  String _found(DanmakuSearch search, DanmakuResult result) {
    final episode = result.episode!, show = result.show!;
    final ours = search.videoSeconds, theirs = result.seconds;
    final title = _nameOf(episode, show);
    final number = episode.number;
    return [
      if (!search.isCalled(show.title) || number == null && title.isEmpty)
        show.title,
      if (number != null) 'E$number',
      if (title.isNotEmpty) title,
      if (theirs > 0)
        ours > 0 && !search.fits(episode)
            ? context.l10n.danmaku_unsure_length(_time(theirs), _time(ours))
            : _time(theirs),
    ].join(' · ');
  }

  /// What speaks against what a site offers.
  String _doubt(DanmakuResult result) {
    final l10n = context.l10n;
    return switch (result.doubt) {
      DanmakuDoubt.season =>
        '${result.show!.title} · ${l10n.danmaku_unsure_season}',
      DanmakuDoubt.issue => l10n.danmaku_unsure_name(
        plainText(result.episode!.title),
      ),
      _ => l10n.danmaku_unsure_name(result.show?.title ?? ''),
    };
  }

  /// What a list of its own shows while it is on its way, or when it did not
  /// come or is empty.
  Widget _listOf<T>(
    AsyncValue<List<T>> list,
    VoidCallback onRetry,
    Widget Function(List<T> list) build,
  ) => switch (list) {
    AsyncData(value: final list) when list.isEmpty => ShioriEmptyState(
      mood: ShioriMood.searching,
      title: context.l10n.no_result,
      compact: true,
    ),
    AsyncData(value: final list) => build(list),
    AsyncError(:final error) => ErrorState(
      detail: '$error',
      onRetry: onRetry,
      compact: true,
    ),
    _ => const ShioriLoading(),
  };

  Widget _showList(DanmakuSearch search, DanmakuSite site) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final result = _resultOf(site);
    return PicturePanel(
      title: site.label,
      note: l10n.danmaku_choose_show,
      onBack: _show == null ? _toSites : _toEpisodes,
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
                itemBuilder: (context, i) {
                  final show = shows[i];
                  final chosen = show.id == _show?.id;
                  return _showRow(
                    show,
                    chosen: chosen,
                    trailing: chosen
                        ? Icon(
                            Symbols.check_rounded,
                            color: tokens.color.accentInk,
                          )
                        : Icon(
                            Symbols.chevron_right_rounded,
                            color: tokens.color.fgMuted,
                          ),
                    onTap: chosen
                        ? _toEpisodes
                        : () => _list(show, picked: true),
                  );
                },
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

  /// A show with its picture, and what [trailing] does with it.
  Widget _showRow(
    DanmakuShow show, {
    required Widget trailing,
    required VoidCallback onTap,
    bool chosen = false,
  }) {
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
    return Semantics(
      selected: chosen,
      child: InkWell(
        onTap: onTap,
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
                      style: tokens.text.row.copyWith(
                        color: tokens.color.fg,
                        fontWeight: chosen ? FontWeight.w700 : null,
                      ),
                    ),
                    if (about.isNotEmpty) Text(about, style: tokens.caption),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }

  /// The show and its episodes: the one taken ticked and in sight, or what is
  /// nearest to this one.
  Widget _episodeList(DanmakuSearch search, DanmakuShow show) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final result = _resultOf(show.site);
    final here = result?.show?.id == show.id;
    final taken = here && result?.state != DanmakuState.unsure
        ? result?.episode?.id
        : null;
    final offered = here ? result?.episode?.id : null;
    final count = result?.count ?? 0;
    final note = [
      if (taken == null && here && result?.state == DanmakuState.unsure)
        if (result!.doubt != DanmakuDoubt.length) _doubt(result),
      if (taken == null && here && result?.state == DanmakuState.notFound)
        l10n.danmaku_lacks_episode(show.title),
      if (here &&
          (result?.state == DanmakuState.refused ||
              result?.state == DanmakuState.unreachable))
        l10n.danmaku_no_answer(show.site.label),
      if (taken == null && search.videoSeconds > 0)
        l10n.danmaku_video_length(_time(search.videoSeconds)),
    ];
    return PicturePanel(
      title: show.site.label,
      note: taken == null
          ? l10n.danmaku_choose_episode
          : count == 0 && result?.state != DanmakuState.found
          ? null
          : l10n.danmaku_comments_count(commentCount(context, count)),
      onBack: _toSites,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _showRow(
            show,
            trailing: ShioriButton.quiet(
              label: l10n.change,
              onPressed: _choose,
            ),
            onTap: _choose,
          ),
          if (note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                0,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: Text(note.join('\n'), style: tokens.caption),
            ),
          const Divider(height: 1),
          Expanded(
            child: _listOf<DanmakuEpisode>(
              _episodes,
              () => unawaited(_list(show, picked: _guess)),
              (episodes) => _EpisodeRows(
                key: ValueKey(show.id),
                episodes: episodes,
                show: show,
                taken: taken,
                from: switch (episodes.indexWhere((e) => e.id == offered)) {
                  -1 => search.nearestTo(episodes),
                  final at => at,
                },
                fits: search.fits,
                onTap: (episode) => _pick(show, episode),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

/// The episodes of a show, opened at [from]: of a series by their numbers, a
/// line each; of a variety show by what they are called and their day.
class _EpisodeRows extends ConsumerStatefulWidget {
  const _EpisodeRows({
    super.key,
    required this.episodes,
    required this.show,
    required this.taken,
    required this.from,
    required this.fits,
    required this.onTap,
  });

  final List<DanmakuEpisode> episodes;
  final DanmakuShow show;
  final String? taken;
  final int from;

  /// Whether an episode is as long as this video.
  final bool Function(DanmakuEpisode) fits;
  final ValueChanged<DanmakuEpisode> onTap;

  @override
  ConsumerState<_EpisodeRows> createState() => _EpisodeRowsState();
}

class _EpisodeRowsState extends ConsumerState<_EpisodeRows> {
  ScrollController? _scroll;
  double _extent = 0;

  /// Where the row that stood at the top goes, once more came in before it.
  int? _top;

  @override
  void didUpdateWidget(_EpisodeRows old) {
    super.didUpdateWidget(old);
    if (identical(old.episodes, widget.episodes)) return;
    final position = _scroll?.positions.firstOrNull;
    if (position == null || old.episodes.isEmpty) return;
    // Pulled past its end it stands outside of them.
    final top = (position.pixels / _extent).round().clamp(
      0,
      old.episodes.length - 1,
    );
    final id = old.episodes[top].id;
    final now = widget.episodes.indexWhere((e) => e.id == id);
    if (now >= 0) _top = now;
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final episodes = widget.episodes;
    final numbered = widget.show.numbers(episodes);
    final tokens = context.shiori;
    double line(TextStyle style) =>
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.5;
    _extent = max(
      tokens.scaled(numbered ? 44 : 56),
      line(tokens.text.row) +
          (numbered ? 0 : line(tokens.caption)) +
          ShioriSpace.s12,
    );
    if (_top case final top?) {
      _scroll?.positions.firstOrNull?.correctPixels(top * _extent);
      _top = null;
    }
    // Of a series every episode is as long, which tells nothing.
    final alike = {
      for (final e in episodes)
        if (widget.fits(e)) e.id,
    };
    final telling = alike.length * 4 <= episodes.length;
    return LayoutBuilder(
      builder: (context, box) {
        final most = max(0.0, episodes.length * _extent - box.maxHeight);
        return ListView.builder(
          controller: _scroll ??= ScrollController(
            initialScrollOffset: ((widget.from - 1) * _extent).clamp(0, most),
            keepScrollOffset: false,
          ),
          padding: EdgeInsets.zero,
          itemExtent: _extent,
          itemCount: episodes.length,
          itemBuilder: (context, i) => _row(
            episodes[i],
            numbered: numbered,
            alike: telling && alike.contains(episodes[i].id),
          ),
        );
      },
    );
  }

  Widget _row(
    DanmakuEpisode episode, {
    required bool numbered,
    required bool alike,
  }) {
    final tokens = context.shiori;
    final chosen = episode.id == widget.taken;
    final name = _nameOf(episode, widget.show);
    final number = episode.number;
    final title = tokens.text.row.copyWith(
      color: tokens.color.fg,
      fontWeight: chosen ? FontWeight.w700 : null,
    );
    final check = Icon(
      Symbols.check_rounded,
      size: tokens.scaled(15),
      color: tokens.color.accentInk,
    );
    final length = episode.seconds > 0 ? _time(episode.seconds) : '';
    return Semantics(
      selected: chosen,
      child: InkWell(
        onTap: () => widget.onTap(episode),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              if (numbered || number != null)
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: tokens.scaled(32)),
                  child: Text(
                    '${number ?? ''}',
                    style: title.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        textDirection: directionOf(name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: title,
                      ),
                    if (!numbered)
                      Text.rich(
                        TextSpan(
                          children: [
                            if (alike && !chosen) ...[
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: ShioriSpace.s4,
                                  ),
                                  child: check,
                                ),
                              ),
                              TextSpan(
                                text: '${context.l10n.subtitle_fits} · ',
                              ),
                            ],
                            TextSpan(
                              text: [
                                if (episode.day case final day?)
                                  dateFormat(
                                    null,
                                    stringDate: '$day',
                                    useRelativeTimesTamps: false,
                                    ref: ref,
                                    context: context,
                                  ),
                                if (length.isNotEmpty) length,
                              ].join(' · '),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption,
                      ),
                  ],
                ),
              ),
              if (numbered) Text(length, style: tokens.caption),
              if (chosen)
                Icon(Symbols.check_rounded, color: tokens.color.accentInk),
            ],
          ),
        ),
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
