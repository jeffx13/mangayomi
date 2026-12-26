import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/change_source_screen.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_match.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_applying_phase.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_matching_phase.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_resolved_item_card.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_summary_phase.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';

enum _MassMigrationPhase { matching, review, applying, summary }

class MassMigrationRunnerScreen extends ConsumerStatefulWidget {
  const MassMigrationRunnerScreen({
    required this.sourceGroup,
    required this.destinationSource,
    super.key,
  });

  final MassMigrationSourceGroup sourceGroup;
  final Source destinationSource;

  @override
  ConsumerState<MassMigrationRunnerScreen> createState() =>
      _MassMigrationRunnerScreenState();
}

class _MassMigrationRunnerScreenState
    extends ConsumerState<MassMigrationRunnerScreen> {
  _MassMigrationPhase _phase = _MassMigrationPhase.matching;
  int _currentIndex = 0;
  int _migratedCount = 0;
  int _skippedCount = 0;
  final List<String> _failedItems = [];
  final Set<int> _loadingCandidateIndexes = {};
  final List<MassMigrationResolvedItem> _resolvedItems = [];

  /// The ids of the titles whose downloads migrating them deletes.
  final Set<int?> _withDownloads = {};

  /// The chapters each match would lose notes of.
  final _lost = Expando<int>();

  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    // A locked phone would stop the matching.
    KeepAwake.hold(this);
    unawaited(_processAllItems());
  }

  @override
  void dispose() {
    KeepAwake.release(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy =
        _phase == _MassMigrationPhase.matching ||
        _phase == _MassMigrationPhase.applying;
    final done = _phase == _MassMigrationPhase.summary;
    // The review's matches, and those picked by hand, are only here.
    final reviewing =
        _phase == _MassMigrationPhase.review && _resolvedItems.isNotEmpty;
    return PopScope(
      canPop: !busy && !reviewing && !done,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // The pages before this one still list the titles just moved.
        if (done) return _exitMassMigrationFlow();
        final navigator = Navigator.of(context);
        final leave = await showShioriConfirm(
          context,
          title: l10n.mass_migration_leave_title,
          message: l10n.mass_migration_leave_msg,
          confirmLabel: l10n.stop,
          cancelLabel: l10n.cancel,
          destructive: true,
        );
        if (leave && mounted) navigator.pop();
      },
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mass_migration_title)),
      body: switch (_phase) {
        _MassMigrationPhase.matching => MassMigrationMatchingPhase(
          sourceGroup: widget.sourceGroup,
          destinationSource: widget.destinationSource,
          currentIndex: _currentIndex,
          resolvedItems: _resolvedItems,
        ),
        _MassMigrationPhase.review => _buildReviewPhase(context),
        _MassMigrationPhase.applying => MassMigrationApplyingPhase(
          destinationSource: widget.destinationSource,
          sourceGroup: widget.sourceGroup,
          selectedItems: _resolvedItems
              .where((item) => item.shouldMigrate)
              .toList(),
          currentIndex: _currentIndex,
        ),
        _MassMigrationPhase.summary => MassMigrationSummaryPhase(
          sourceGroup: widget.sourceGroup,
          destinationSource: widget.destinationSource,
          resolvedItems: _resolvedItems,
          migratedCount: _migratedCount,
          skippedCount: _skippedCount,
          failedItems: _failedItems,
          onExit: _exitMassMigrationFlow,
        ),
      },
    );
  }

  Widget _buildReviewPhase(BuildContext context) {
    final l10n = context.l10n;
    final matchedCount = _resolvedItems.where((item) => item.hasMatch).length;
    final selectedCount = _resolvedItems
        .where((item) => item.shouldMigrate)
        .length;
    final failedCount = _resolvedItems
        .where((item) => item.errorMessage != null)
        .length;
    final noMatchCount = _resolvedItems
        .where((item) => !item.hasMatch && item.errorMessage == null)
        .length;
    final marksLost = _resolvedItems
        .where((item) => item.shouldMigrate)
        .fold(0, (sum, item) => sum + _marksLost(item));
    final losingDownloads = _resolvedItems
        .where(
          (item) =>
              item.shouldMigrate && _withDownloads.contains(item.sourceItem.id),
        )
        .length;

    // Scrolls with the list: with large text it would leave the list no room.
    final head = Padding(
      padding: const EdgeInsets.all(ShioriSpace.s16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MassMigrationSourceIcon(source: widget.destinationSource),
                  const SizedBox(width: ShioriSpace.s12),
                  Expanded(
                    child: Text(
                      l10n.mass_migration_review_matches(
                        widget.destinationSource.name ?? '',
                      ),
                      style: context.shiori.text.section.copyWith(
                        color: context.shiori.color.fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ShioriSpace.s12),
              Text(
                l10n.mass_migration_found_matches(matchedCount),
                style: context.shiori.caption,
              ),
              Text(
                l10n.mass_migration_no_matches(noMatchCount),
                style: context.shiori.caption,
              ),
              Text(
                l10n.mass_migration_selected_to_migrate(selectedCount),
                style: context.shiori.caption,
              ),
              if (losingDownloads > 0)
                Text(
                  l10n.migrate_deletes_downloads(losingDownloads),
                  style: context.shiori.caption.copyWith(
                    color: context.shiori.color.error.foreground,
                  ),
                ),
              if (marksLost > 0)
                Text(
                  l10n.migrate_loses_marks(
                    countOfChapters(
                      l10n,
                      widget.sourceGroup.itemType,
                      marksLost,
                    ),
                  ),
                  style: context.shiori.caption.copyWith(
                    color: context.shiori.color.error.foreground,
                  ),
                ),
              if (failedCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: ShioriSpace.s8),
                  child: ShioriButton.secondary(
                    label: _retrying
                        ? l10n.mass_migration_loading
                        : l10n.retry_failed,
                    onPressed: _retrying ? null : _retryFailed,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: ShioriSpace.s16),
            itemCount: _resolvedItems.length + 1,
            itemBuilder: (context, row) {
              if (row == 0) return head;
              final index = row - 1;
              final item = _resolvedItems[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                  vertical: ShioriSpace.s8,
                ),
                child: MassMigrationResolvedItemCard(
                  item: item,
                  sourceGroup: widget.sourceGroup,
                  destinationSource: widget.destinationSource,
                  isLoadingCandidate: _loadingCandidateIndexes.contains(index),
                  onShouldMigrateChanged: (v) => _updateShouldMigrate(index, v),
                  onPickAnotherCandidate: () => _pickAnotherCandidate(index),
                  onSearchByHand: () => _searchByHand(index),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: SizedBox(
            width: double.infinity,
            child: ShioriButton(
              expand: true,
              onPressed: _retrying ? null : _startMigration,
              label: selectedCount == 0
                  ? l10n.mass_migration_finish_review
                  : l10n.mass_migration_migrate_selected(selectedCount),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _processAllItems() async {
    final items = widget.sourceGroup.items;
    final matched = List<MassMigrationResolvedItem?>.filled(items.length, null);
    await _match(items, (i, item) {
      matched[i] = item;
      _resolvedItems
        ..clear()
        ..addAll(matched.nonNulls);
    });

    if (!mounted) return;
    KeepAwake.release(this);
    setState(() {
      _phase = _MassMigrationPhase.review;
      _currentIndex = 0;
    });
  }

  Future<void> _retryFailed() async {
    final failed = [
      for (final (i, item) in _resolvedItems.indexed)
        if (item.errorMessage != null) i,
    ];
    setState(() => _retrying = true);
    KeepAwake.hold(this);
    await _match([for (final i in failed) _resolvedItems[i].sourceItem], (
      i,
      item,
    ) {
      // Unless picked by hand meanwhile.
      if (_resolvedItems[failed[i]].errorMessage != null) {
        _resolvedItems[failed[i]] = item;
      }
    });
    if (!mounted) return;
    KeepAwake.release(this);
    setState(() => _retrying = false);
  }

  /// Hands [found] the match of each of [titles] as it comes.
  Future<void> _match(
    List<Manga> titles,
    void Function(int index, MassMigrationResolvedItem item) found,
  ) async {
    var next = 0;
    Future<void> work() async {
      while (mounted && next < titles.length) {
        final i = next++;
        setState(() {
          _currentIndex = i;
        });
        final manga = titles[i];
        if (hasDownloadsToLose(manga)) _withDownloads.add(manga.id);
        final item = await resolveMassMigrationItem(
          ref: ref,
          manga: manga,
          destinationSource: widget.destinationSource,
        );
        if (!mounted) return;
        setState(() => found(i, item));
      }
    }

    // Two titles at once: a source is asked for no more than that.
    await Future.wait([work(), work()]);
  }

  int _marksLost(MassMigrationResolvedItem item) =>
      _lost[item] ??= marksLeftBehind(
        item.sourceItem,
        item.destination ?? widget.destinationSource,
        item.destinationPreview!,
      );

  void _updateShouldMigrate(int index, bool shouldMigrate) {
    setState(() {
      _resolvedItems[index] = _resolvedItems[index].copyWith(
        shouldMigrate: shouldMigrate && _resolvedItems[index].canMigrate,
      );
    });
  }

  Future<void> _pickAnotherCandidate(int index) async {
    final item = _resolvedItems[index];
    final l10n = context.l10n;
    final selected = await showShioriChoice<MManga>(
      context,
      title: l10n.mass_migration_choose_another_result,
      selected: item.selectedCandidate,
      options: [
        for (final candidate in item.searchResult.candidates)
          ShioriChoice(
            candidate,
            candidate.name ?? l10n.mass_migration_unknown_title,
            subtitle: [
              if ((candidate.author ?? '').trim().isNotEmpty) candidate.author!,
              if ((candidate.artist ?? '').trim().isNotEmpty) candidate.artist!,
            ].join(' · '),
          ),
      ],
    );

    if (selected == null || !mounted) return;

    setState(() {
      _loadingCandidateIndexes.add(index);
    });

    try {
      final preview = await ref.read(
        getDetailProvider(
          url: selected.link!,
          source: widget.destinationSource,
        ).future,
      );
      if (!mounted) return;
      setState(() {
        _resolvedItems[index] = item.copyWith(
          selectedCandidate: selected,
          destinationPreview: preview,
          errorMessage: null,
          shouldMigrate: true,
          keepErrorMessage: false,
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _resolvedItems[index] = item.copyWith(
          selectedCandidate: selected,
          destinationPreview: null,
          errorMessage: failureInWords(error),
          shouldMigrate: false,
          keepDestinationPreview: false,
          keepErrorMessage: false,
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingCandidateIndexes.remove(index);
        });
      }
    }
  }

  /// The list to compare, for one title; what is picked there is moved with
  /// the others.
  Future<void> _searchByHand(int index) async {
    final item = _resolvedItems[index];
    final picked = await Navigator.of(context).push<PickedSource>(
      MaterialPageRoute(
        builder: (_) => ChangeSourceScreen(manga: item.sourceItem, pick: true),
      ),
    );
    if (picked == null || !mounted) return;
    if (hasDownloadsToLose(item.sourceItem)) {
      _withDownloads.add(item.sourceItem.id);
    }
    setState(() {
      _resolvedItems[index] = MassMigrationResolvedItem(
        sourceItem: item.sourceItem,
        searchResult: item.searchResult,
        destination: picked.source,
        selectedCandidate: picked.title,
        destinationPreview: picked.preview,
        shouldMigrate: picked.preview.chapters?.isNotEmpty ?? false,
      );
    });
  }

  Future<void> _startMigration() async {
    final selectedItems = _resolvedItems
        .where((item) => item.shouldMigrate)
        .toList();
    if (selectedItems.isEmpty) {
      setState(() {
        _skippedCount = widget.sourceGroup.items.length;
        _phase = _MassMigrationPhase.summary;
      });
      return;
    }

    setState(() {
      _phase = _MassMigrationPhase.applying;
      _migratedCount = 0;
      _skippedCount = widget.sourceGroup.items.length - selectedItems.length;
      _failedItems.clear();
      _currentIndex = 0;
    });
    KeepAwake.hold(this);

    for (var i = 0; i < selectedItems.length; i++) {
      final item = selectedItems[i];
      if (!mounted) return;
      setState(() {
        _currentIndex = i;
      });

      try {
        await migrateLibraryItem(
          ref: ref,
          oldManga: item.sourceItem,
          selectedManga: item.selectedCandidate!,
          preview: item.destinationPreview!,
          destinationSource: item.destination ?? widget.destinationSource,
        );
        if (!mounted) return;
        setState(() {
          _migratedCount += 1;
        });
      } catch (error, stackTrace) {
        recordError(
          error,
          stack: stackTrace,
          source: 'migrating ${item.sourceItem.name}',
        );
        if (!mounted) return;
        setState(() {
          _failedItems.add(
            item.sourceItem.name ?? context.l10n.mass_migration_unknown_title,
          );
        });
      }
    }

    if (!mounted) return;
    KeepAwake.release(this);
    setState(() {
      _phase = _MassMigrationPhase.summary;
    });
  }

  /// Back to the page the migration was started from, however many of its own
  /// pages lie between.
  void _exitMassMigrationFlow() {
    Navigator.of(context)
        .popUntil((route) => route.settings.name != massMigrationRoute);
  }
}
