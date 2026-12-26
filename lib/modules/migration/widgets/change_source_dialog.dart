import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/source_code_errors.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// Shows what a source lists for a title, beside what one has, and asks.
/// [onConfirm] takes the dialog's own context, to close it with; one that
/// throws leaves it open to try again.
Future<void> showSourceCompareDialog(
  BuildContext context, {
  required Manga manga,
  required Source source,
  required List<MManga> results,
  required String title,
  required String confirmLabel,
  required Future<void> Function(
    BuildContext dialog,
    MManga picked,
    MManga preview,
  )
  onConfirm,

  /// Compares with what one has, and warns of what goes with it.
  bool compare = true,

  /// An empty list can't be moved to.
  bool needsChapters = true,
}) => showDialog<void>(
  context: context,
  builder: (_) => _CompareDialog(
    manga: manga,
    source: source,
    results: results,
    title: title,
    confirmLabel: confirmLabel,
    onConfirm: onConfirm,
    compare: compare,
    needsChapters: needsChapters,
  ),
);

class _CompareDialog extends ConsumerStatefulWidget {
  const _CompareDialog({
    required this.manga,
    required this.source,
    required this.results,
    required this.title,
    required this.confirmLabel,
    required this.onConfirm,
    required this.compare,
    required this.needsChapters,
  });

  final Manga manga;
  final Source source;
  final List<MManga> results;
  final String title;
  final String confirmLabel;
  final Future<void> Function(BuildContext, MManga, MManga) onConfirm;
  final bool compare;
  final bool needsChapters;

  @override
  ConsumerState<_CompareDialog> createState() => _CompareDialogState();
}

class _CompareDialogState extends ConsumerState<_CompareDialog> {
  late MManga _picked = widget.results.first;

  /// Kept: working it out reads every chapter of the title.
  final _lost = Expando<int>();

  /// True from the first tap on the confirm button until its work ends.
  bool _busy = false;

  Future<void> _confirm(MManga preview) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onConfirm(context, _picked, preview);
    } catch (e, s) {
      toastError(e, stack: s, source: 'migrate');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickAnother() async {
    final l10n = context.l10n;
    final picked = await showShioriChoice<MManga>(
      context,
      title: l10n.mass_migration_choose_another_result,
      selected: _picked,
      options: [
        for (final result in widget.results)
          ShioriChoice(
            result,
            result.name ?? l10n.mass_migration_unknown_title,
            subtitle: [
              if ((result.author ?? '').trim().isNotEmpty) result.author!,
              if ((result.artist ?? '').trim().isNotEmpty) result.artist!,
            ].join(' · '),
          ),
      ],
    );
    if (picked != null && mounted) setState(() => _picked = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = getDetailProvider(url: _picked.link!, source: widget.source);
    final preview = ref.watch(detail);
    ref.listen(detail, (_, next) {
      if (next case AsyncError(:final error, :final stackTrace)) {
        SourceCodeErrors.report(widget.source, 'Detail', error, stackTrace);
      }
    });
    return ShioriDialog(
      title: widget.title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s12,
        children: [
          Text(
            _picked.name ?? l10n.mass_migration_unknown_title,
            style: context.shiori.text.row.copyWith(
              color: context.shiori.color.fg,
            ),
          ),
          if (widget.compare && hasDownloadsToLose(widget.manga))
            Text(l10n.migrate_deletes_downloads(1)),
          if (widget.compare)
            if (preview case AsyncData(value: final preview)) ...[
              Text(_compared(preview), style: context.shiori.caption),
              if (_marksLost(preview) case final lost when lost > 0)
                Text(
                  l10n.migrate_loses_marks(
                    countOfChapters(l10n, widget.manga.itemType, lost),
                  ),
                ),
            ],
          switch (preview) {
            AsyncData(value: final preview) => _chapterList(preview),
            AsyncError(:final error) => ErrorState(
              compact: true,
              detail: error,
              onRetry: () => ref.invalidate(detail),
            ),
            _ => const SizedBox(
              height: 120,
              child: Center(child: ShioriLoading.inline()),
            ),
          },
          if (widget.results.length > 1)
            ShioriButton.quiet(
              label: l10n.mass_migration_choose_another_result,
              onPressed: _busy ? null : _pickAnother,
            ),
        ],
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ShioriButton(
          label: widget.confirmLabel,
          onPressed: _busy
              ? null
              : switch (preview) {
                  AsyncData(value: final preview)
                      when !widget.needsChapters ||
                          (preview.chapters?.isNotEmpty ?? false) =>
                    () => _confirm(preview),
                  _ => null,
                },
        ),
      ],
    );
  }

  int _marksLost(MManga preview) =>
      _lost[preview] ??= marksLeftBehind(widget.manga, widget.source, preview);

  String _compared(MManga preview) {
    final l10n = context.l10n;
    final theirs = preview.chapters ?? const [];
    final fetched = fetchedDates(theirs.map((c) => c.dateUpload));
    final dates = [
      for (final chapter in theirs)
        if (!fetched.contains(chapter.dateUpload))
          ?int.tryParse(chapter.dateUpload ?? ''),
    ];
    final count = countOfChapters(l10n, widget.manga.itemType, theirs.length);
    final mine = widget.manga.chaptersInOrder();
    final readTo = mine.lastIndexWhere((c) => c.isRead ?? false) + 1;
    return [
      dates.isEmpty
          ? l10n.migrate_theirs(count)
          : l10n.migrate_theirs_newest(
              count,
              dateFormat('${dates.max}', ref: ref, context: context),
            ),
      readTo == 0
          ? l10n.migrate_yours(mine.length)
          : l10n.migrate_yours_read(mine.length, readTo),
    ].join(' ');
  }

  Widget _chapterList(MManga preview) {
    final l10n = context.l10n;
    final chapters = preview.chapters;
    if (chapters == null) {
      return Text(countOfChapters(l10n, widget.manga.itemType, 0));
    }
    final fetched = fetchedDates(chapters.map((c) => c.dateUpload));
    return SizedBox(
      height: context.height(0.4),
      width: context.width(1),
      child: CustomScrollView(
        slivers: [
          SuperSliverList.builder(
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              final date =
                  (chapter.dateUpload?.isNotEmpty ?? false) &&
                      !fetched.contains(chapter.dateUpload)
                  ? dateFormat(chapter.dateUpload!, ref: ref, context: context)
                  : '';
              final facts = [
                if (date.isNotEmpty) date,
                if (chapter.scanlator?.isNotEmpty ?? false) chapter.scanlator!,
              ].join(' · ');
              // At the dialog's own edge, where a list's row stands further in.
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.name!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.shiori.text.row.copyWith(
                        color: context.shiori.color.fg,
                      ),
                    ),
                    if (facts.isNotEmpty)
                      Text(facts, style: context.shiori.caption),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
