import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_match.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Looks for [number] of [manga], in its source and then in the others.
Future<void> showFindEpisode(BuildContext context, Manga manga, int number) =>
    showShioriSheet<void>(
      context,
      title: manga.name,
      builder: (_) => _FindEpisode(manga, number, page: context),
    );

/// Sources searched at once.
const _atOnce = 3;

/// Where [number] is among the rows, extras, trailers and earlier seasons apart.
int? _placeOf(
  String title,
  int number,
  List<({String name, String badge, double? number})> rows,
) {
  final recognition = ChapterRecognition();
  final read = [
    for (final row in rows)
      row.number != null
          ? (0, row.number)
          : recognition.rawSeasonAndNumber(title, row.name),
  ];
  final latest = read.fold(0, (most, row) => max(most, row.$1));
  for (final (i, (season, found)) in read.indexed) {
    final (:name, :badge, number: _) = rows[i];
    if (found == number &&
        (season == 0 || season == latest) &&
        !ChapterRecognition.namesSpecial(title, name) &&
        !ChapterRecognition.namesTrailer(title, name, badge)) {
      return i;
    }
  }
  return null;
}

/// A source that has the title, and whether it has the episode.
typedef _Found = ({Source source, MManga title, bool has});

class _FindEpisode extends ConsumerStatefulWidget {
  const _FindEpisode(this.manga, this.number, {required this.page});

  final Manga manga;
  final int number;

  /// The page under the sheet, which the player is opened from.
  final BuildContext page;

  @override
  ConsumerState<_FindEpisode> createState() => _FindEpisodeState();
}

class _FindEpisodeState extends ConsumerState<_FindEpisode> {
  bool _asking = true;
  Chapter? _own;
  String? _failure;

  final _found = <_Found>[];
  bool _searching = true;

  /// Whether any source was heard from, and what one that was not said.
  bool _heard = false;
  String? _unheard;

  /// The source whose episode is being opened.
  int? _opening;

  Manga get _manga => widget.manga;

  late final Source? _source = getSource(
    _manga.lang ?? '',
    _manga.source ?? '',
    _manga.sourceId,
    installedOnly: true,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_askOwn());
    unawaited(_searchOthers());
  }

  Future<Chapter?> _episodeOf(int mangaId) async {
    await ref.read(
      updateMangaDetailProvider(
        mangaId: mangaId,
        isInit: false,
        showToast: false,
      ).future,
    );
    final chapters = chapterRepository.getAllByMangaId(mangaId);
    final at = _placeOf(_manga.name ?? '', widget.number, [
      for (final c in chapters)
        (name: c.name ?? '', badge: c.scanlator ?? '', number: c.number),
    ]);
    return at == null ? null : chapters[at];
  }

  Future<void> _askOwn() async {
    setState(() {
      _asking = true;
      _failure = null;
    });
    try {
      if (_source == null) {
        throw localizedMessage((l) => l.source_not_added);
      }
      final chapter = await _episodeOf(_manga.id!);
      if (mounted) _own = chapter;
    } catch (error) {
      if (mounted) _failure = failureInWords(error);
    }
    if (mounted) setState(() => _asking = false);
  }

  Future<void> _searchOthers() async {
    final adult = ref.read(showNSFWStateProvider);
    final sources = [
      for (final source in sourceRepository.getUsableByItemType(
        _manga.itemType,
      ))
        if (source.lang == _manga.lang &&
            source.id != _source?.id &&
            (adult || !(source.isNsfw ?? false)) &&
            !(source.isLocal ?? false))
          source,
    ].iterator;
    Future<void> worker() async {
      while (mounted && sources.moveNext()) {
        final found = await _lookIn(sources.current);
        if (mounted && found != null) setState(() => _found.add(found));
      }
    }

    await Future.wait([for (var i = 0; i < _atOnce; i++) worker()]);
    if (mounted) setState(() => _searching = false);
  }

  /// Null where [source] does not have the title, or does not answer.
  Future<_Found?> _lookIn(Source source) async {
    try {
      final match = await findBestMassMigrationMatch(
        ref: ref,
        manga: _manga,
        destinationSource: source,
      );
      _heard = true;
      final title = match.selected;
      if (title == null ||
          match.selectedScore < massMigrationPreselectScore ||
          showKey(title.name ?? '').season !=
              showKey(_manga.name ?? '').season ||
          !mounted) {
        return null;
      }
      final detail = await ref.read(
        getDetailProvider(url: title.link!, source: source).future,
      );
      final at = _placeOf(_manga.name ?? '', widget.number, [
        for (final c in detail.chapters ?? const [])
          (name: c.name ?? '', badge: c.scanlator ?? '', number: c.number),
      ]);
      return (source: source, title: title, has: at != null);
    } catch (error) {
      if (mounted) _unheard = failureInWords(error);
      return null;
    }
  }

  /// A title of another source is stored as one looked at, never added.
  Future<void> _openFrom(_Found found) async {
    if (_opening != null) return;
    setState(() => _opening = found.source.id);
    try {
      final (:source, :title, has: _) = found;
      final stored = await mangaRepository.findOrCreate(
        Manga(
          imageUrl: title.imageUrl,
          name: title.name!.trim(),
          genre: title.genre?.map((e) => e.toString()).toList() ?? [],
          author: title.author ?? '',
          status: title.status ?? Status.unknown,
          description: title.description ?? '',
          link: title.link,
          source: source.name,
          lang: source.lang,
          lastUpdate: 0,
          itemType: source.itemType,
          artist: title.artist ?? '',
          sourceId: source.id,
        ),
        lang: source.lang!,
      );
      final chapter = await _episodeOf(stored.id!);
      if (chapter != null) return _open(chapter);
    } catch (error) {
      if (mounted) botToast(failureInWords(error));
    }
    if (mounted) setState(() => _opening = null);
  }

  void _open(Chapter chapter) {
    // One closed is still mounted as it leaves, and would pop the page.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.pop(context);
    final page = widget.page;
    if (page.mounted) {
      unawaited(pushMangaReaderView(context: page, chapter: chapter));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final own = _own;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
          child: Text(
            _manga.itemType == ItemType.anime
                ? l10n.watch_order_episode(widget.number)
                : l10n.chapter_numbered(widget.number),
            style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
          ),
        ),
        ShioriListRow(
          leading: MassMigrationSourceIcon(source: _source),
          title: _manga.source ?? '',
          subtitle: _asking
              ? l10n.release_looking
              : _failure ??
                    (own == null ? l10n.release_not_there : l10n.release_there),
          trailing: _asking
              ? const ShioriLoading.inline()
              : own == null
              ? null
              : const Icon(Symbols.play_arrow_rounded),
          // Where it is not there, a tap asks again.
          onTap: _asking
              ? null
              : own == null
              ? _askOwn
              : () => _open(own),
        ),
        ShioriSectionHeader(overline: true, title: l10n.release_other_sources),
        for (final found in _found)
          ShioriListRow(
            key: ValueKey(found.source.id),
            leading: MassMigrationSourceIcon(source: found.source),
            title: found.source.name ?? '',
            subtitle: _opening == found.source.id
                ? l10n.release_looking
                : found.has
                ? l10n.release_there
                : l10n.release_not_there,
            trailing: _opening == found.source.id
                ? const ShioriLoading.inline()
                : found.has
                ? const Icon(Symbols.play_arrow_rounded)
                : null,
            dimmed: !found.has,
            onTap: found.has ? () => _openFrom(found) : null,
          ),
        if (_searching)
          const Padding(
            padding: EdgeInsets.all(ShioriSpace.s16),
            child: Center(child: ShioriLoading.inline()),
          )
        else if (_found.isEmpty)
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: Text(
              (_heard ? null : _unheard) ?? l10n.release_no_other_source,
              style: tokens.text.meta,
            ),
          ),
      ],
    );
  }
}
