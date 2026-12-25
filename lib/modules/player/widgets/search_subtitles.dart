import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/fetch_subtitles.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;
import 'package:super_sliver_list/super_sliver_list.dart';

class SubtitlesWidgetSearch extends ConsumerStatefulWidget {
  final Chapter chapter;
  final bool isLocal;
  const SubtitlesWidgetSearch({
    required this.chapter,
    required this.isLocal,
    super.key,
  });

  @override
  ConsumerState<SubtitlesWidgetSearch> createState() =>
      _SubtitlesWidgetSearchState();
}

class _SubtitlesWidgetSearchState extends ConsumerState<SubtitlesWidgetSearch> {
  late final _controller = TextEditingController(
    text: widget.chapter.manga.value?.name?.trim() ?? "",
  );
  List<ImdbTitle> titles = [];
  List<ImdbEpisode>? episodes;
  List<ImdbSubtitle>? subtitles;
  bool _isLoading = true;
  String? _errorMsg;

  final _scroll = ScrollController();
  final _list = ListController();

  /// The row of [episodes] that is playing, where it could be told.
  int? _playing;

  /// Above this many subtitles each language stands under its name.
  static const _headedFrom = 9;

  @override
  initState() {
    super.initState();
    // After the first frame, so the sheet is up before the network is.
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  int _request = 0;

  /// A reply to an older request is dropped: [load] stores only while
  /// `current()` holds.
  Future<void> _run(Future<void> Function(bool Function() current) load) async {
    final id = ++_request;
    bool current() => id == _request;
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      await load(current);
    } catch (e) {
      if (current()) _errorMsg = e.toString();
    }
    if (mounted && current()) setState(() => _isLoading = false);
  }

  /// Searches the titles again, from the field.
  Future<void> _search() => _run((current) async {
    final found = await fetchImdbTitles(_controller.text.trim());
    if (!current()) return;
    subtitles = null;
    episodes = null;
    _playing = null;
    titles = found;
  });

  /// Where the episode playing stands among [episodes].
  int? _playingIn(List<ImdbEpisode> episodes) {
    final title = widget.chapter.manga.value?.name ?? '';
    final recognition = ChapterRecognition();
    final (_, number) = recognition.seasonAndNumberOf(title, widget.chapter);
    // A source that counts its episodes says no season with the number.
    final (season, _) = recognition.rawSeasonAndNumber(
      title,
      widget.chapter.name ?? '',
    );
    return imdbEpisodeAt(
      episodes,
      season > 0 ? season : showKey(title).season,
      number,
    );
  }

  /// Goes down a level: a title's episodes (or its subtitles when it has
  /// none), an episode's subtitles. A title opens at the episode playing.
  Future<void> _open(int index) => _run((current) async {
    if (episodes != null) {
      final found = await fetchImdbSubtitles(episodes![index].id);
      if (current()) subtitles = found;
    } else {
      final id = titles[index].id;
      final eps = await fetchImdbEpisodes(id);
      if (!current()) return;
      episodes = eps;
      _playing = eps == null ? null : _playingIn(eps);
      final at = _playing;
      if (eps == null || eps.isEmpty || at != null) {
        final found = await fetchImdbSubtitles(at == null ? id : eps![at].id);
        if (current()) subtitles = found;
      }
    }
  });

  /// Back up a level, to the episodes or the titles.
  void _back() {
    setState(() {
      _errorMsg = null;
      if (subtitles != null) {
        subtitles = null;
      } else {
        episodes = null;
      }
    });
    final at = _playing;
    if (at == null || episodes == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _list.isAttached) {
        _list.jumpToItem(index: at, scrollController: _scroll, alignment: 0.3);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final found = subtitles == null
        ? null
        : subtitlesByLanguage(
            subtitles!,
            Localizations.localeOf(context).languageCode,
          );
    // Each language's name, as a String, before its first subtitle.
    final rows = <Object>[
      if (found != null)
        for (final (i, subtitle) in found.indexed) ...[
          if (found.length >= _headedFrom &&
              subtitle.languageName.isNotEmpty &&
              (i == 0 || found[i - 1].languageName != subtitle.languageName))
            subtitle.languageName,
          subtitle,
        ],
    ];
    final count = found != null
        ? rows.length
        : episodes?.length ?? titles.length;
    final Widget body;
    if (_isLoading) {
      body = const ShioriLoading();
    } else if (_errorMsg != null) {
      body = ErrorState(detail: _errorMsg, onRetry: _search);
    } else if (count == 0) {
      body = ShioriEmptyState(
        mood: ShioriMood.searching,
        title: l10n.no_result,
        compact: true,
      );
    } else {
      body = SuperListView.builder(
        controller: _scroll,
        listController: _list,
        shrinkWrap: true,
        padding: EdgeInsets.only(
          bottom: ShioriSpace.s16 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: count,
        itemBuilder: (context, index) => found != null
            ? switch (rows[index]) {
                final ImdbSubtitle subtitle => _subtitleRow(context, subtitle),
                final language => SettingsSectionLabel(language as String),
              }
            : episodes != null
            ? _episodeRow(context, episodes![index], index)
            : _titleRow(context, titles[index], index),
      );
    }
    return AnimatedSize(
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      curve: ShioriMotion.standardCurve,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ShioriSpace.s8,
                0,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: Row(
                spacing: ShioriSpace.s4,
                children: [
                  if (subtitles != null || episodes != null)
                    IconButton(
                      tooltip: l10n.back_to_results,
                      onPressed: _back,
                      icon: const BackButtonIcon(),
                    )
                  else
                    const SizedBox(width: ShioriSpace.s8),
                  Expanded(
                    child: ShioriSearchField(
                      controller: _controller,
                      hint: l10n.search,
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: body is SuperListView
                  ? body
                  : SizedBox(height: context.shiori.scaled(240), child: body),
            ),
          ],
        ),
      ),
    );
  }

  /// A title: its poster, its name, its rating and its years.
  Widget _titleRow(BuildContext context, ImdbTitle title, int index) {
    final tokens = context.shiori;
    final years = [title.startYear, title.endYear].whereType<int>().join(' – ');
    final meta = [
      if (title.aggregateRating != null)
        '★ ${title.aggregateRating!.toStringAsFixed(1)}${title.voteCount == null ? '' : ' (${title.voteCount})'}',
      if (years.isNotEmpty) years,
    ].join(' · ');
    return InkWell(
      onTap: () => _open(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16,
          vertical: ShioriSpace.s8,
        ),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            ShioriThumbnail(
              height: tokens.scaled(72),
              child: title.primaryImage == null
                  ? Icon(Symbols.movie_rounded, color: tokens.color.fgMuted)
                  : Image(
                      image: CustomExtendedNetworkImageProvider(
                        title.primaryImage!,
                      ),
                      fit: BoxFit.cover,
                    ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title.primaryTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.row.copyWith(
                      color: tokens.color.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (meta.isNotEmpty) Text(meta, style: tokens.caption),
                ],
              ),
            ),
            Icon(Symbols.chevron_forward_rounded, color: tokens.color.fgMuted),
          ],
        ),
      ),
    );
  }

  /// An episode: "S1E2", then its title.
  Widget _episodeRow(BuildContext context, ImdbEpisode episode, int index) {
    return ShioriListRow(
      title: episode.title,
      subtitle: 'S${episode.season}E${episode.episode}',
      selected: index == _playing,
      trailing: Icon(
        Symbols.chevron_forward_rounded,
        color: context.shiori.color.fgMuted,
      ),
      onTap: () => _open(index),
    );
  }

  /// A subtitle file: its name, its language, format and encoding, and a
  /// download for a local episode.
  Widget _subtitleRow(BuildContext context, ImdbSubtitle subtitle) {
    final meta = [
      subtitle.displayLang,
      subtitle.format?.toUpperCase(),
      subtitle.encoding,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    return ShioriListRow(
      title: subtitle.name ?? subtitle.displayLang ?? '',
      titleMaxLines: 2,
      subtitle: meta.isEmpty ? null : meta,
      trailing: widget.isLocal
          ? IconButton(
              tooltip: context.l10n.download,
              onPressed: () => _downloadSubtitle(subtitle),
              icon: const Icon(Symbols.download_rounded),
            )
          : null,
      onTap: () => Navigator.pop(context, subtitle),
    );
  }

  Future<void> _downloadSubtitle(ImdbSubtitle subtitle) async {
    botToast(context.l10n.started);
    try {
      final storageProvider = StorageProvider();
      final resolvedArchivePath =
          widget.chapter.archivePath?.isNotEmpty ?? false
          ? await resolveLocalArchivePath(widget.chapter.archivePath!)
          : null;
      final local =
          resolvedArchivePath != null &&
          widget.chapter.manga.value?.source == "local";
      // Where the player looks for them: next to a local file or a download.
      final subtitlesDirectory = local
          ? '${(await storageProvider.getMangaChapterDirectory(widget.chapter, mangaMainDirectory: Directory(path.dirname(resolvedArchivePath))))!.path}_subtitles'
          : (await downloadedSubtitlesDirectory(widget.chapter)).path;
      // "English.srt", then "English 2.ass": a second subtitle in the same
      // language overwrites nothing, and each keeps its own format.
      final name = (subtitle.language ?? 'Subtitle').replaceAll(
        RegExp(r'[\\/:*?"<>|]'),
        '_',
      );
      final format = (subtitle.format ?? '').toLowerCase().replaceAll(
        RegExp('[^a-z0-9]'),
        '',
      );
      final extension = format.isEmpty ? 'srt' : format;
      var subtitleFile = File(
        path.join(subtitlesDirectory, '$name.$extension'),
      );
      for (var n = 2; await subtitleFile.exists(); n++) {
        subtitleFile = File(
          path.join(subtitlesDirectory, '$name $n.$extension'),
        );
      }
      final client = MClient.httpClient(settings: MClient.downloadSettings);
      final response = await _withRetry(
        () => client.get(Uri.parse(subtitle.url ?? '')),
      );
      if (response.statusCode != 200) {
        AppLogger.log(
          'Warning: Failed to download subtitle file: ${subtitle.language}',
        );
        if (mounted) botToast(context.l10n.failed);
        return;
      }
      AppLogger.log('Subtitle file downloaded: ${subtitle.language}');
      // Created only after the download succeeds; an empty one was listed as a
      // broken track.
      await subtitleFile.parent.create(recursive: true);
      await subtitleFile.writeAsBytes(response.bodyBytes);
      if (mounted) {
        botToast(context.l10n.finished(path.basename(subtitleFile.path)));
      }
    } catch (e) {
      AppLogger.log("Failed to download subtitle:", logLevel: LogLevel.error);
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      if (mounted) {
        botToast(context.l10n.failed);
      }
    }
  }

  Future<T> _withRetry<T>(Future<T> Function() operation) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await operation().timeout(const Duration(seconds: 30));
      } catch (e) {
        if (attempts >= 3) {
          AppLogger.log("Request retries failed", logLevel: LogLevel.error);
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 300 * attempts));
      }
    }
  }
}

/// Opens the subtitle search for [chapter]; resolves to the subtitle
/// picked, or null.
Future<ImdbSubtitle?> subtitlesSearchraggableMenu(
  BuildContext context, {
  required Chapter chapter,
  required bool isLocal,
}) {
  return showShioriSheet<ImdbSubtitle>(
    context,
    title: context.l10n.group_subtitles,
    scrollable: false,
    builder: (_) => SubtitlesWidgetSearch(chapter: chapter, isLocal: isLocal),
  );
}
