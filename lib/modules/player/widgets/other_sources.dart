import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/services/source_matches.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Whether another source could have [episode]: it is not a file of one's own.
bool hasOtherSources(Chapter episode) {
  final manga = episode.manga.value;
  return manga != null &&
      manga.itemType == ItemType.anime &&
      !(manga.isLocalArchive ?? false);
}

/// The title whose episodes [manga]'s are played for: itself, or the one of
/// the library another source was picked for.
Manga homeTitle(Manga manga) {
  final opened = mangaRepository.findById(manga.id!) ?? manga;
  final picked = SeriesPicks.homeOf(opened.id);
  return mangaRepository.stoodFor(opened) ??
      (picked == null ? null : mangaRepository.findById(picked)) ??
      opened;
}

/// Which of [rows], listed under [title], is [episode] of [episodeTitle]: by
/// its season and number, or the only one of a title that has one.
Chapter? sameEpisode(
  Chapter episode,
  String episodeTitle,
  String title,
  List<Chapter> rows,
) {
  final recognition = ChapterRecognition();
  final shown = [
    for (final row in rows)
      if (!ChapterRecognition.namesTrailer(
        title,
        row.name ?? '',
        row.scanlator ?? '',
      ))
        row,
  ];
  if (recognition.seasonAndNumberOf(episodeTitle, episode).$2 == null) {
    final alone =
        chapterRepository.getAllByMangaId(episode.mangaId ?? -1).length == 1;
    return alone && shown.length == 1 ? shown.single : null;
  }
  return recognition
      .sameAs(episode, episodeTitle, title, shown, seasons: true)
      .firstOrNull;
}

/// The other sources of the episode playing, under the picture: which have
/// it, and a tap plays it there from the same place.
class OtherSources extends ConsumerStatefulWidget {
  const OtherSources({
    super.key,
    required this.episode,
    required this.failed,
    required this.at,
    required this.onOpen,
  });

  final Chapter episode;

  /// Whether the source it is from gave no video.
  final bool failed;

  /// Where the viewer is in it.
  final Duration Function() at;
  final void Function(Chapter episode) onOpen;

  @override
  ConsumerState<OtherSources> createState() => _OtherSourcesState();
}

class _OtherSourcesState extends ConsumerState<OtherSources> {
  late final Manga _playing = widget.episode.manga.value!;
  late final Manga _home = homeTitle(_playing);

  late final _sources = otherSourcesOf(ref, _home);
  late final _search = SourceMatches(
    ref: ref,
    manga: _home,
    sources: [
      for (final source in _sources)
        if (!_plays(source)) source,
    ],
  );

  /// The row being opened; 0 for the way back.
  int? _opening;

  bool get _elsewhere => _playing.id != _home.id;
  bool _plays(Source source) => _elsewhere && source.id == _playing.sourceId;

  @override
  void initState() {
    super.initState();
    _search
      ..search()
      ..addListener(() => setState(() {}));
  }

  Chapter? _episodeIn(String title, List<Chapter> rows) =>
      sameEpisode(widget.episode, _playing.name ?? '', title, rows);

  bool _has(SourceMatch match) =>
      match.sure &&
      _episodeIn(match.title.name ?? '', [
            for (final c in match.detail?.chapters ?? const [])
              Chapter(
                mangaId: null,
                name: c.name ?? '',
                scanlator: c.scanlator ?? '',
                number: c.number,
              ),
          ]) !=
          null;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(int row, Future<Manga> Function() title) async {
    if (_opening != null) return;
    setState(() => _opening = row);
    try {
      final from = await title();
      final home = from.id == _home.id;
      final picks = SeriesPicks.of(_home.id);
      // Going back stands even where it has not got this one yet.
      if (home) picks.elsewhere = null;
      final episode = _episodeIn(
        from.name ?? '',
        await chaptersNow(ref, from.id!),
      );
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (episode == null) {
        botToast(context.l10n.release_not_there);
      } else {
        if (!home) picks.elsewhere = from.id;
        AnimePlayerSessionMixin.startsAt = (episode.id!, widget.at());
        Navigator.pop(context);
        widget.onOpen(episode);
        return;
      }
    } catch (error) {
      if (mounted) botToast(failureInWords(error));
    }
    if (mounted) setState(() => _opening = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final number = ChapterRecognition()
        .seasonAndNumberOf(_playing.name ?? '', widget.episode)
        .$2;
    final has = number == null
        ? l10n.release_there
        : l10n.source_has_episode(
            number == number.roundToDouble() ? '${number.round()}' : '$number',
          );
    return PicturePanel(
      title: l10n.release_other_sources,
      children: [
        if (_elsewhere)
          ShioriListRow(
            leading: MassMigrationSourceIcon(
              source: getSource(
                _home.lang ?? '',
                _home.source ?? '',
                _home.sourceId,
                installedOnly: true,
              ),
            ),
            title: l10n.back_to_source(_home.source ?? ''),
            titleMaxLines: 2,
            trailing: _opening == 0
                ? const ShioriLoading.inline()
                : const Icon(Symbols.undo_rounded),
            onTap: () => unawaited(_open(0, () async => _home)),
          ),
        for (final source in _sources) _row(context, source, has),
        if (_sources.isEmpty)
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: Text(
              l10n.no_other_source_installed,
              style: context.shiori.text.meta,
            ),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, Source source, String has) {
    final l10n = context.l10n;
    bool same(Source other) => other.id == source.id;
    final playing = _plays(source);
    final match = _search.found.where((m) => same(m.source)).firstOrNull;
    final there = match != null && _has(match) ? match : null;
    final looking = _search.searching.any(same);
    final silent = _search.failed.any((f) => same(f.$1));
    return ShioriListRow(
      key: ValueKey(source.id),
      leading: MassMigrationSourceIcon(source: source),
      title: source.name ?? '',
      titleMaxLines: 2,
      subtitle: playing
          ? widget.failed
                ? l10n.player_video_failed
                : l10n.source_playing_now
          : looking
          ? l10n.release_looking
          : silent
          ? l10n.source_no_answer
          : there != null
          ? has
          : l10n.source_not_there,
      dimmed: !playing && !looking && !silent && there == null,
      trailing: playing
          ? widget.failed
                ? null
                : const Icon(Symbols.check_rounded)
          : looking || _opening == source.id
          ? const ShioriLoading.inline()
          : silent
          ? ShioriButton.quiet(
              label: l10n.retry,
              onPressed: () => _search.retry(source),
            )
          : there != null
          ? const Icon(Symbols.play_arrow_rounded)
          : null,
      onTap: there == null
          ? null
          : () => unawaited(_open(source.id!, () => there.store(_home))),
    );
  }
}
