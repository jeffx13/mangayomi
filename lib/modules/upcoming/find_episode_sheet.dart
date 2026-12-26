import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/services/source_matches.dart';
import 'package:mangayomi/modules/migration/widgets/source_match_row.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/source_failure.dart';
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

  /// The source whose episode is being opened.
  int? _opening;

  Manga get _manga => widget.manga;

  late final Source? _source = getSource(
    _manga.lang ?? '',
    _manga.source ?? '',
    _manga.sourceId,
    installedOnly: true,
  );

  late final _others = SourceMatches(
    ref: ref,
    manga: _manga,
    sources: otherSourcesOf(ref, _manga),
    place: (season: 0, number: widget.number.toDouble()),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_askOwn());
    _others.search();
  }

  @override
  void dispose() {
    _others.dispose();
    super.dispose();
  }

  Future<Chapter?> _episodeOf(int mangaId) async {
    final chapters = await chaptersNow(ref, mangaId);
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

  /// A title of another source is stored as one looked at, never added.
  Future<void> _openFrom(SourceMatch found) async {
    if (_opening != null) return;
    setState(() => _opening = found.source.id);
    try {
      final stored = await found.store(_manga);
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

  /// The other sources that have the title, best first, then those that did
  /// not answer.
  List<Widget> _otherRows(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final found = [
      for (final match in _others.found)
        if (match.sure) match,
    ]..sort(compareSourceMatches);
    return [
      for (final match in found)
        SourceMatchRow(
          key: ValueKey(match.source.id),
          source: match.source,
          title: match.title,
          lines: [
            countOfChapters(l10n, _manga.itemType, match.chapters!.count),
          ],
          has: match.chapters!.has,
          verdict: match.chapters!.has
              ? l10n.release_there
              : l10n.release_not_there,
          busy: _opening == match.source.id,
          onTap: match.chapters!.has ? () => _openFrom(match) : null,
        ),
      if (_others.searching.isNotEmpty)
        const Padding(
          padding: EdgeInsets.all(ShioriSpace.s16),
          child: Center(child: ShioriLoading.inline()),
        ),
      for (final (source, error) in _others.failed)
        AfterSiteCheck(
          url: checkOf(error),
          again: () => _others.retry(source),
          child: ShioriListRow(
            key: ValueKey('failed ${source.id}'),
            title: l10n.failed_not_answering(source.name ?? ''),
            titleMaxLines: 2,
            subtitle: failureInWords(error),
            trailing: ShioriButton.quiet(
              label: l10n.retry,
              onPressed: () => _others.retry(source),
            ),
          ),
        ),
      if (_others.searching.isEmpty && _others.failed.isEmpty && found.isEmpty)
        Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Text(l10n.release_no_other_source, style: tokens.text.meta),
        ),
    ];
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
        ListenableBuilder(
          listenable: _others,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _otherRows(context),
          ),
        ),
      ],
    );
  }
}
