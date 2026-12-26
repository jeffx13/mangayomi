import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/lines/word_at.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_keys_rows.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/find_subtitles/trouble_words.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/services/subtitles/subhd_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The languages a search can be asked in, by the app's codes.
const _languageCodes = [
  'zh-Hans', 'zh-Hant', 'en', 'ja', 'ko', 'es', 'fr', 'de', 'it', 'pt', //
  'ru', 'ar', 'hi', 'id', 'th', 'tr', 'vi', 'fa', 'pl', 'nl',
];

/// What a name of a language is said as, the Chinese scripts apart.
String subtitleLanguageName(BuildContext context, String code) =>
    switch (code) {
      'zh-Hans' => '简体中文',
      'zh-Hant' => '繁體中文',
      '?' => '',
      _ => languageName(context, code),
    };

/// Where the panel stands.
enum _Page { files, titles, episodes, languages, second }

/// Under the picture: the subtitle files of the episode playing, to be put on
/// the first or the second line over the running video.
class FindSubtitlesPanel extends ConsumerStatefulWidget {
  const FindSubtitlesPanel({
    super.key,
    required this.episode,
    required this.isLocal,
    required this.player,
    required this.lines,
    required this.onFirst,
    this.second = false,
  });

  final Chapter episode;
  final bool isLocal;
  final Player player;
  final PlayerLines lines;

  /// Puts a file on the first line, or takes it away.
  final Future<void> Function(SubtitleTrack track) onFirst;

  /// Opens at the choice of the second line.
  final bool second;

  @override
  ConsumerState<FindSubtitlesPanel> createState() => _FindSubtitlesPanelState();
}

class _FindSubtitlesPanelState extends ConsumerState<FindSubtitlesPanel> {
  late var _page = widget.second ? _Page.second : _Page.files;
  late final _field = TextEditingController(
    text: widget.episode.manga.value?.name?.trim() ?? '',
  );
  late final _cinemeta = Cinemeta(ref.read(subtitleNetProvider));
  var _options = SubtitleOptions.read();

  SubtitleSearch? _search;
  EpisodeQuery? _playing;
  List<CinemetaTitle>? _titles;
  CinemetaTitle? _title;
  List<CinemetaEpisode>? _episodes;
  bool _loading = false;
  String? _error;
  int _request = 0;
  VoidCallback? _again;

  /// The row and the line a file is being fetched for.
  SubtitleHit? _tapped;
  int _line = 1;

  List<LineTrack> _tracks = const [];
  StreamSubscription<Track>? _trackChanges;

  final _scroll = ScrollController();
  final _list = ListController();

  @override
  void initState() {
    super.initState();
    widget.lines.addListener(_redraw);
    _trackChanges = widget.player.stream.track.listen((_) => _redraw());
    if (widget.second) unawaited(_readTracks());
    // After the first frame, so the panel is up before the network is.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final playing = await episodeQueryOf(widget.episode);
      if (!mounted) return;
      _playing = playing;
      if (_page == _Page.second) return;
      // Without a number to go by, the episodes are offered.
      if (playing.film || playing.episode != null) return _open(playing);
      await _showEpisodes();
    });
  }

  @override
  void dispose() {
    widget.lines.removeListener(_redraw);
    _trackChanges?.cancel();
    _search?.dispose();
    _field.dispose();
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  /// Searches every source for [episode].
  void _open(EpisodeQuery episode, {EpisodeQuery? playing, String? imdb}) {
    _search?.dispose();
    final search = ref.read(subtitleSearchProvider)(
      episode,
      playing: playing,
      length: widget.player.state.duration,
      imdb: imdb,
      options: _options,
    )..addListener(_redraw);
    search.openPage = _openPage;
    setState(() {
      _search = search;
      _page = _Page.files;
      _loading = false;
      _error = null;
    });
    unawaited(search.search());
  }

  /// The page a file is had on, with the video waiting behind it.
  Future<Uri?> _openPage(SubtitleHit hit) async {
    final player = widget.player;
    final playing = player.state.playing;
    if (playing) await player.pause();
    if (!mounted) return null;
    final given = await context.push<Object>(
      '/mangawebview',
      extra: {
        'url': '${hit.url}',
        'title': hit.source.label,
        'take': SubhdSource.script,
      },
    );
    if (playing) unawaited(player.play());
    return given is String ? Uri.tryParse(given) : null;
  }

  Future<void> _run(Future<void> Function(bool Function() current) load) async {
    _again = () => unawaited(_run(load));
    final id = ++_request;
    bool current() => mounted && id == _request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await load(current);
    } catch (e) {
      if (current()) _error = e.toString();
    }
    if (current()) setState(() => _loading = false);
  }

  Future<List<CinemetaTitle>> _searched() async {
    final name = _field.text.trim();
    final found = await Future.wait([
      _cinemeta.search(name, film: false),
      _cinemeta.search(name, film: true),
    ]);
    return [...found[0], ...found[1]];
  }

  /// Searches the titles, from the field.
  Future<void> _searchTitles() {
    _page = _Page.titles;
    _titles = null;
    return _run((current) async {
      final found = await _searched();
      if (current()) _titles = found;
    });
  }

  /// The playing show's episodes, at the one playing.
  Future<void> _showEpisodes() {
    _page = _Page.episodes;
    _episodes = null;
    return _run((current) async {
      final playing = _playing!;
      var title = _title ?? _search?.show;
      title ??= await _cinemeta.find(playing);
      if (!current()) return;
      if (title == null || title.film) {
        final found = await _searched();
        if (!current()) return;
        _titles = found;
        _page = _Page.titles;
        return;
      }
      final episodes = await _cinemeta.episodes(title.imdb);
      if (!current()) return;
      _title = title;
      _episodes = episodes;
      final at = episodes.indexWhere(_isPlaying);
      if (at < 0) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _list.isAttached) {
          _list.jumpToItem(index: at, scrollController: _scroll, alignment: .3);
        }
      });
    });
  }

  bool _isPlaying(CinemetaEpisode episode) {
    final asked = _search?.episode ?? _playing;
    return episode.season == asked?.season && episode.episode == asked?.episode;
  }

  Future<void> _pickTitle(CinemetaTitle title) async {
    _title = title;
    if (title.film) return _openPicked(title, 1, null);
    _page = _Page.episodes;
    _episodes = null;
    await _run((current) async {
      final found = await _cinemeta.episodes(title.imdb);
      if (current()) _episodes = found;
    });
  }

  void _openPicked(CinemetaTitle title, int season, int? episode) => _open(
    EpisodeQuery(
      names: [title.name],
      season: season,
      episode: episode,
      film: title.film,
      seriesId: _playing?.seriesId,
      fileName: _playing?.fileName ?? '',
    ),
    playing: _playing,
    imdb: title.imdb,
  );

  void _back() {
    _request++;
    setState(() {
      _loading = false;
      _error = null;
      _page = _Page.files;
    });
    final search = _search;
    if (search == null && _playing != null) _open(_playing!);
  }

  // The first line and the second.

  static String _label(SubtitleHit hit) => '${hit.source.label} · ${hit.name}';

  bool _onFirst(SubtitleHit hit) =>
      widget.player.state.track.subtitle.title == _label(hit);
  bool _onSecond(SubtitleHit hit) => widget.lines.second?.title == _label(hit);

  Future<void> _put(SubtitleHit hit, int line) async {
    final search = _search!;
    if (line == 1 && _onFirst(hit)) return widget.onFirst(SubtitleTrack.no());
    if (line == 2 && _onSecond(hit)) return widget.lines.pickSecond(null);
    setState(() {
      _tapped = hit;
      _line = line;
    });
    final file = await search.take(hit, second: line == 2);
    if (!mounted || _tapped != hit || _line != line) return;
    setState(() => _tapped = null);
    if (file == null) return;
    widget.lines.known[file.title] = file.lines;
    final track = SubtitleTrack.uri(
      file.path,
      title: file.title,
      language: file.language,
    );
    await (line == 2 ? widget.lines.addSecond(track) : widget.onFirst(track));
  }

  Future<void> _download(SubtitleHit hit) async {
    botToast(context.l10n.started);
    try {
      final file = await _search!.fetch(hit);
      if (file == null) {
        if (mounted) botToast(context.l10n.failed);
        return;
      }
      final storage = StorageProvider();
      final chapter = widget.episode;
      final archive = chapter.archivePath?.isNotEmpty ?? false
          ? await resolveLocalArchivePath(chapter.archivePath!)
          : null;
      final local = archive != null && chapter.manga.value?.source == 'local';
      // Where the player looks for them: next to a local file or a download.
      final directory = local
          ? '${(await storage.getMangaChapterDirectory(chapter, mangaMainDirectory: Directory(path.dirname(archive))))!.path}_subtitles'
          : (await downloadedSubtitlesDirectory(chapter)).path;
      // "en.srt", then "en 2.ass": a second file in the same language
      // overwrites nothing, and each keeps its own format.
      final name = file.language == '?' ? 'Subtitle' : file.language;
      final extension = path.extension(file.path);
      var target = File(path.join(directory, '$name$extension'));
      for (var n = 2; await target.exists(); n++) {
        target = File(path.join(directory, '$name $n$extension'));
      }
      await target.parent.create(recursive: true);
      await File(file.path).copy(target.path);
      if (mounted) {
        botToast(context.l10n.finished(path.basename(target.path)));
      }
    } catch (e) {
      AppLogger.log(
        'Failed to download subtitle: $e',
        logLevel: LogLevel.error,
      );
      if (mounted) botToast(context.l10n.failed);
    }
  }

  // Languages.

  void _setLanguages(List<String> languages) {
    // None chosen would be the usual ones again.
    if (languages.isEmpty) return;
    _options = _options.copyWith(chosen: languages);
    unawaited(_options.save());
    final search = _search;
    if (search == null) return setState(() {});
    final page = _page;
    _open(search.episode, imdb: search.imdb);
    if (page == _Page.languages) setState(() => _page = page);
  }

  void _toggle(String code) {
    final wanted = _options.languages;
    _setLanguages(
      wanted.contains(code)
          ? [
              for (final language in wanted)
                if (language != code) language,
            ]
          : [...wanted, code],
    );
  }

  // Sources.

  Future<void> _source(SubtitleSourceStatus status) async {
    final l10n = context.l10n;
    final source = status.source;
    final off = status.state == SubtitleSourceState.off;
    final failure = status.failure;
    final picked = await showShioriChoice<String>(
      context,
      title: source.label,
      message: switch (failure?.trouble) {
        null => null,
        // Without a key to blame, a refusal is only that.
        ServiceTrouble.keyRefused when source.key != null =>
          l10n.subtitle_key_refused(source.label),
        ServiceTrouble.limit => l10n.subtitle_limit_reached(source.label),
        ServiceTrouble.timeout => l10n.subtitle_no_answer(source.label),
        ServiceTrouble.unreachable => l10n.subtitle_unreachable(source.label),
        _ => l10n.subtitle_refused(source.label),
      },
      options: [
        if (status.state == SubtitleSourceState.failed ||
            status.state == SubtitleSourceState.done)
          ShioriChoice('retry', l10n.retry),
        if (status.state != SubtitleSourceState.needsKey)
          ShioriChoice(
            'switch',
            off ? l10n.subtitle_switch_on : l10n.subtitle_switch_off,
          ),
        if (source.key != null)
          ShioriChoice(
            'key',
            status.state == SubtitleSourceState.needsKey
                ? l10n.subtitle_add_key
                : l10n.subtitle_change_key,
          ),
      ],
    );
    final search = _search;
    if (!mounted || search == null) return;
    switch (picked) {
      case 'retry':
        await search.retry(source);
      case 'switch':
        await search.setOn(source, off);
        _options = search.options;
      case 'key':
        if (await showSubtitleKeySheet(context, source) && mounted) {
          await search.search();
        }
    }
  }

  // The second line's choice.

  Future<void> _readTracks() async {
    final tracks = await widget.lines.choices();
    if (mounted) setState(() => _tracks = tracks);
  }

  Future<void> _ownFile() async {
    final file = await FilePicker.pickFile(
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    if (file == null || !mounted) return;
    await widget.lines.addSecond(
      SubtitleTrack.uri(file.path!, title: file.name),
    );
    await _readTracks();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final root = widget.second ? _Page.second : _Page.files;
    return SizedBox(
      height: double.infinity,
      child: PicturePanel(
        title: switch (_page) {
          _Page.second => l10n.learning_second_subtitle,
          _Page.languages => l10n.language,
          _ => l10n.find_subtitles,
        },
        onBack: _page == root
            ? null
            : () => _page == _Page.files && widget.second
                  ? setState(() => _page = _Page.second)
                  : _back(),
        body: switch (_page) {
          _Page.files => _files(),
          _Page.titles => _listOf(_titles, _titleRow),
          _Page.episodes => _listOf(_episodes, _episodeRow),
          _Page.languages => _languagePage(),
          _Page.second => _secondPage(),
        },
      ),
    );
  }

  EdgeInsets get _foot => const EdgeInsets.only(bottom: ShioriSpace.s8);

  Widget _listOf<T>(List<T>? items, Widget Function(T item) row) {
    if (_loading || items == null && _error == null) {
      return const ShioriLoading();
    }
    if (_error != null) {
      return SingleChildScrollView(
        child: ShioriEmptyState(
          mood: ShioriMood.searching,
          title: context.l10n.failed,
          message: _error,
          actionLabel: context.l10n.retry,
          onAction: _again,
          compact: true,
        ),
      );
    }
    if (items!.isEmpty) return _nothing;
    return SuperListView.builder(
      controller: _scroll,
      listController: _list,
      padding: _foot,
      itemCount: items.length,
      itemBuilder: (_, index) => row(items[index]),
    );
  }

  Widget get _nothing => SingleChildScrollView(
    child: ShioriEmptyState(
      mood: ShioriMood.searching,
      title: context.l10n.no_result,
      compact: true,
    ),
  );

  Widget _titleRow(CinemetaTitle title) {
    final tokens = context.shiori;
    return ShioriListRow(
      leading: ShioriThumbnail(
        height: tokens.scaled(56),
        child: title.poster == null
            ? Icon(Symbols.movie_rounded, color: tokens.color.fgMuted)
            : Image(
                image: CustomExtendedNetworkImageProvider(title.poster!),
                fit: BoxFit.cover,
              ),
      ),
      title: title.name,
      titleMaxLines: 2,
      subtitle: title.years,
      onTap: () => _pickTitle(title),
    );
  }

  Widget _episodeRow(CinemetaEpisode episode) => ShioriListRow(
    title: episode.name,
    titleMaxLines: 2,
    subtitle: 'S${episode.season} · E${episode.episode}',
    selected: _isPlaying(episode),
    onTap: () => _openPicked(_title!, episode.season, episode.episode),
  );

  Widget _languagePage() {
    final wanted = _options.languages;
    return ListView(
      padding: _foot,
      children: [
        for (final code in _languageCodes)
          CheckboxListTile(
            title: Text(subtitleLanguageName(context, code)),
            value: wanted.contains(code),
            onChanged: (_) => _toggle(code),
          ),
      ],
    );
  }

  Widget _secondPage() {
    final l10n = context.l10n;
    final on = widget.lines.second;
    Widget row(String title, bool selected, VoidCallback onTap) =>
        SettingsOptionRow(label: title, selected: selected, onTap: onTap);
    return ListView(
      padding: _foot,
      children: [
        row(l10n.off, on == null, () => widget.lines.pickSecond(null)),
        for (final track in _tracks)
          row(
            subtitleTrackLabel(
              SubtitleTrack(track.id ?? '', track.title, track.language),
            ),
            on != null &&
                (track.id == on.id ||
                    track.title != null && track.title == on.title),
            () => widget.lines.pickSecond(
              SubtitleTrack(
                track.id ?? track.file!,
                track.title,
                track.language,
              ),
              id: track.id,
            ),
          ),
        SettingsActionRow(
          label: l10n.load_own_subtitles,
          icon: Symbols.file_open_rounded,
          onTap: _ownFile,
        ),
        SettingsActionRow(
          label: l10n.search_subtitles,
          icon: Symbols.search_rounded,
          onTap: () {
            setState(() => _page = _Page.files);
            final playing = _playing;
            if (_search != null || playing == null) return;
            if (playing.film || playing.episode != null) return _open(playing);
            unawaited(_showEpisodes());
          },
        ),
      ],
    );
  }

  Widget _files() {
    final search = _search;
    final top = [_asked(), _chips(), if (search != null) _sources(search)];
    if (search == null) {
      return ListView(
        padding: _foot,
        children: [
          ...top,
          const SizedBox(height: 160, child: ShioriLoading()),
        ],
      );
    }
    final wanted = [...search.languages];
    final found = [
      for (final language in wanted)
        ...search.hits.where((h) => h.language == language),
      ...search.hits.where((h) => !wanted.contains(h.language)),
    ];
    final lastOfAssrt = found.lastIndexWhere(
      (h) => h.source == SubtitleSourceId.assrt,
    );
    final working = search.sources.isEmpty || search.searching;
    final failed = search.sources
        .where((s) => s.state == SubtitleSourceState.failed)
        .length;
    final answered = search.sources.any(
      (s) => s.state == SubtitleSourceState.done,
    );
    // Each language's name, as a String, before its first file.
    final rows = <Object>[
      for (final (i, hit) in found.indexed) ...[
        if (i == 0 || found[i - 1].language != hit.language)
          subtitleLanguageName(context, hit.language),
        hit,
        // assrt asks that its name stands where its results show.
        if (i == lastOfAssrt) const _Assrt(),
      ],
    ];
    return NotificationListener<ScrollStartNotification>(
      onNotification: (_) {
        search.freeze();
        return false;
      },
      child: ListView.builder(
        padding: _foot,
        itemCount: top.length + (rows.isEmpty ? 1 : rows.length) + 1,
        itemBuilder: (context, index) {
          if (index < top.length) return top[index];
          final i = index - top.length;
          if (rows.isEmpty) {
            if (i > 0) return _retryAll(search, failed, working);
            if (working) {
              return const SizedBox(height: 160, child: ShioriLoading());
            }
            return failed > 0 && !answered
                ? ShioriEmptyState(
                    mood: ShioriMood.worried,
                    title: context.l10n.sources_not_loaded(failed),
                    compact: true,
                  )
                : ShioriEmptyState(
                    mood: ShioriMood.searching,
                    title: context.l10n.no_result,
                    compact: true,
                  );
          }
          if (i == rows.length) return _byItself();
          return switch (rows[i]) {
            final SubtitleHit hit => _row(search, hit),
            final String head => _Head(head),
            final other => other as Widget,
          };
        },
      ),
    );
  }

  Widget _retryAll(SubtitleSearch search, int failed, bool working) => Column(
    children: [
      if (failed > 0 && !working)
        TextButton(
          onPressed: () => _open(search.episode, imdb: search.imdb),
          child: Text(context.l10n.retry),
        ),
      _byItself(),
    ],
  );

  /// What is searched for: the name can be typed over, the episode picked.
  Widget _asked() {
    final search = _search;
    final asked = search?.episode ?? _playing;
    final place = asked == null || asked.film
        ? null
        : asked.episode == null
        ? context.l10n.episodes
        : 'S${asked.season} · E${asked.episode}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s4,
        ShioriSpace.s16,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final field = ShioriSearchField(
            controller: _field,
            hint: context.l10n.search,
            onSubmitted: (_) => _searchTitles(),
          );
          if (place == null) return field;
          final button = ShioriButton(
            label: place,
            variant: ShioriButtonVariant.secondary,
            icon: Symbols.expand_more_rounded,
            iconAtEnd: true,
            onPressed: () {
              if (asked!.title == _playing?.title) _title = null;
              unawaited(_showEpisodes());
            },
          );
          // Beside a button, narrow or large text leaves a name no room.
          final large = MediaQuery.textScalerOf(context).scale(16) / 16;
          return box.maxWidth < 300 * large
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ShioriSpace.s8,
                  children: [field, button],
                )
              : Row(
                  spacing: ShioriSpace.s8,
                  children: [
                    Expanded(child: field),
                    button,
                  ],
                );
        },
      ),
    );
  }

  /// One's own language first, then the usual ones and what else was chosen.
  Widget _chips() {
    final wanted = _options.languages;
    final shown = {
      ...wanted.take(1),
      'zh-Hans',
      'zh-Hant',
      'en',
      'ja',
      ...wanted,
    };
    return _Line(
      children: [
        for (final code in shown)
          FilterChip(
            label: Text(switch (code) {
              'zh-Hans' => '简体',
              'zh-Hant' => '繁體',
              _ => subtitleLanguageName(context, code),
            }),
            selected: wanted.contains(code),
            onSelected: (_) => _toggle(code),
          ),
        ActionChip(
          avatar: const Icon(Symbols.add_rounded),
          label: Text(context.l10n.more),
          onPressed: () => setState(() => _page = _Page.languages),
        ),
      ],
    );
  }

  Widget _sources(SubtitleSearch search) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    Widget said(SubtitleSourceStatus status) => switch (status.state) {
      SubtitleSourceState.searching => SizedBox.square(
        dimension: tokens.scaled(12),
        child: const CircularProgressIndicator(strokeWidth: 2),
      ),
      SubtitleSourceState.done => Text(
        '${status.count}',
        style: tokens.caption.copyWith(
          color: tokens.color.fg,
          fontWeight: FontWeight.w700,
        ),
      ),
      SubtitleSourceState.failed => Text(
        troubleWord(l10n, status.failure!.trouble),
        style: tokens.caption.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
      SubtitleSourceState.off => Text(l10n.off, style: tokens.caption),
      SubtitleSourceState.needsKey => Icon(
        Symbols.key_rounded,
        size: tokens.scaled(14),
        color: tokens.color.fgMuted,
        semanticLabel: l10n.subtitle_add_key,
      ),
    };
    return _Line(
      spacing: ShioriSpace.s4,
      margin: ShioriSpace.s8,
      children: [
        // Those that answer before those that wait for a key.
        for (final status in [
          ...search.sources.where(
            (s) => s.state != SubtitleSourceState.needsKey,
          ),
          ...search.sources.where(
            (s) => s.state == SubtitleSourceState.needsKey,
          ),
        ])
          TextButton(
            onPressed: () => _source(status),
            style: TextButton.styleFrom(
              minimumSize: Size(0, tokens.scaled(40)),
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s4,
              children: [
                Text(status.source.label, style: tokens.caption),
                said(status),
              ],
            ),
          ),
      ],
    );
  }

  Widget _byItself() {
    final asked = _search?.episode;
    if (asked == null || asked.film) return const SizedBox.shrink();
    void set(bool on) {
      setState(() => _options = _options.copyWith(byItself: on));
      // A source switched on or off saves the search's own.
      _search?.options = _options;
      unawaited(_options.save());
    }

    return MergeSemantics(
      child: InkWell(
        onTap: () => set(!_options.byItself),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ShioriSpace.s16,
            vertical: ShioriSpace.s4,
          ),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              Expanded(
                child: Text(
                  context.l10n.subtitle_by_itself,
                  style: context.shiori.caption,
                ),
              ),
              ExcludeFocus(
                child: Switch(value: _options.byItself, onChanged: set),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A file: its name, whether it fits, where it is from, and the two lines.
  Widget _row(SubtitleSearch search, SubtitleHit hit) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final first = _onFirst(hit), second = _onSecond(hit);
    final fits = hit.sameRelease || hit.lengthFits;
    final length = hit.lengthMs;
    final about = [
      if (fits) l10n.subtitle_fits,
      hit.source.label,
      hit.note,
      hit.format.toUpperCase(),
      if (length != null)
        '${length ~/ 60000}:${(length ~/ 1000 % 60).toString().padLeft(2, '0')}',
      if (hit.hearingImpaired) l10n.subtitle_hearing,
      if (hit.onPage) l10n.subtitle_on_page,
    ].where((s) => s.isNotEmpty).join(' · ');
    final problem = switch (hit.problem) {
      SubtitleProblem.broken => l10n.subtitle_broken,
      SubtitleProblem.fragment => l10n.subtitle_fragment,
      SubtitleProblem.otherLanguage => l10n.subtitle_other_language,
      null => null,
    };
    Widget line(int n, bool on) => IconButton(
      tooltip: n == 1 ? l10n.subtitle_first_line : l10n.subtitle_second_line,
      isSelected: on,
      onPressed: () => _put(hit, n),
      style: IconButton.styleFrom(
        backgroundColor: on ? tokens.color.accent : tokens.color.ink3,
        foregroundColor: on ? tokens.color.onAccent : tokens.color.fg,
      ),
      icon: _tapped == hit && _line == n
          ? const SizedBox.square(
              dimension: ShioriSpace.s16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              '$n',
              textScaler: TextScaler.noScaling,
              style: tokens.text.row.copyWith(
                color: on ? tokens.color.onAccent : tokens.color.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
    return Material(
      color: first || second
          ? tokens.color.chosen.withValues(alpha: Alphas.secondary)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _put(hit, 1),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ShioriSpace.s16,
            ShioriSpace.s8,
            ShioriSpace.s12,
            ShioriSpace.s8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hit.name,
                      textDirection: directionOf(hit.name),
                      textAlign: Directionality.of(context) == TextDirection.rtl
                          ? TextAlign.right
                          : TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.text.row.copyWith(
                        color: tokens.color.fg,
                        fontWeight: first || second ? FontWeight.w700 : null,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          if (fits)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: ShioriSpace.s4,
                                ),
                                child: Icon(
                                  Symbols.check_rounded,
                                  size: tokens.scaled(15),
                                  color: tokens.color.accentInk,
                                ),
                              ),
                            ),
                          TextSpan(text: about),
                          if (problem != null)
                            TextSpan(
                              text: ' · $problem',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                        ],
                      ),
                      style: tokens.caption,
                    ),
                  ],
                ),
              ),
              if (widget.isLocal)
                IconButton(
                  tooltip: l10n.download,
                  onPressed: () => _download(hit),
                  icon: const Icon(Symbols.download_rounded),
                ),
              line(1, first),
              line(2, second),
            ],
          ),
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ShioriSpace.s16,
      ShioriSpace.s12,
      ShioriSpace.s16,
      ShioriSpace.s4,
    ),
    child: Semantics(
      header: true,
      child: Text(
        words,
        style: context.shiori.text.meta.copyWith(
          color: context.shiori.color.fgMuted,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Assrt extends StatelessWidget {
  const _Assrt();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
    child: Text('字幕服务由assrt.net提供', style: context.shiori.caption),
  );
}

/// A row that moves sideways where it is wider than the panel.
class _Line extends StatelessWidget {
  const _Line({
    required this.children,
    this.spacing = ShioriSpace.s8,
    this.margin = ShioriSpace.s16,
  });

  final List<Widget> children;
  final double spacing;
  final double margin;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.fromLTRB(margin, ShioriSpace.s8, margin, 0),
    child: Row(spacing: spacing, children: children),
  );
}
