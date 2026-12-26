import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/modules/widgets/tracker_logo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/modules/title/widgets/tracker_card_menu.dart';
import 'package:mangayomi/modules/title/widgets/tracker_pickers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// A title that is only linked says so, with a button that adds it.
class TrackerWidget extends ConsumerStatefulWidget {
  final ItemType itemType;
  final Track trackRes;
  final int mangaId;
  final int syncId;

  /// In a list of one tracker's entries: no logo, no other match to pick.
  final bool hide;

  final int? season;

  /// Another season of the title that has no entry linked yet.
  final int? unlinkedSeason;

  /// In the place of the tracker's name and the entry's title.
  final String? headline;
  final String? line;

  /// The look at the tracker's list that is under way for several cards.
  final Future<void>? looked;

  /// The entry is one of a show's seasons.
  final bool allSeasons;

  /// The title's episode the entry begins at, and what changes it.
  final ({int episode, VoidCallback pick})? begins;

  /// Given where the entry is one of a show's several that are not linked.
  final VoidCallback? onLinkAll;
  const TrackerWidget({
    super.key,
    required this.itemType,
    required this.syncId,
    required this.trackRes,
    required this.mangaId,
    this.hide = false,
    this.season,
    this.unlinkedSeason,
    this.headline,
    this.line,
    this.looked,
    this.allSeasons = false,
    this.begins,
    this.onLinkAll,
  });

  @override
  ConsumerState<TrackerWidget> createState() => _TrackerWidgetState();
}

class _TrackerWidgetState extends ConsumerState<TrackerWidget> {
  bool _asking = false;
  bool _failed = false;

  late final _shown = ref.read(trackerSyncProvider.notifier).cardsShown;

  @override
  initState() {
    super.initState();
    _shown.add(widget.syncId);
    _ask();
  }

  @override
  void dispose() {
    _shown.remove(widget.syncId);
    super.dispose();
  }

  Future<void> _ask({bool again = false}) async {
    _asking = true;
    // Yield to microtask queue so initState completes before async work
    await Future(() {});
    if (!mounted) return;
    setState(() => _failed = false);
    try {
      final looked = again ? null : widget.looked;
      await (looked ?? _sync.look(_track, widget.itemType));
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker card');
      _failed = true;
    }
    if (mounted) setState(() => _asking = false);
  }

  Track get _track => widget.trackRes;
  String get _tracker => trackInfos(widget.syncId).$2;

  TrackerSync get _sync => ref.read(trackerSyncProvider.notifier);

  TrackState _notifier([Track? track]) => ref.read(
    trackStateProvider(
      track: track ?? _track,
      itemType: widget.itemType,
      widgetRef: ref,
    ).notifier,
  );

  Future<void> _save(void Function(Track track) change) =>
      _sync.change(_track, widget.itemType, change);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final isManga = widget.itemType != ItemType.anime;
    final status = toTrackStatus(_track.status, widget.itemType, widget.syncId);
    final read = _track.lastChapterRead ?? 0;
    final total = _track.totalChapter ?? 0;
    final score = _track.score ?? 0;
    final canAdvance =
        status != TrackStatus.completed && (total == 0 || read < total);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ink1,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        border: Border.all(color: c.hairline, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s8,
          children: [
            Padding(
              // The dots' target ends at the card's edge, the dots where all
              // under them does.
              padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s12),
              child: _header(context),
            ),
            for (final part in [
              if (widget.onLinkAll case final linkAll?)
                ShioriButton.secondary(
                  label: l10n.tracker_link_all_seasons,
                  onPressed: linkAll,
                ),
              if (!_track.onList) _notListed(context),
              if (_track.onList)
                Row(
                  spacing: ShioriSpace.s8,
                  children: [
                    Expanded(
                      child: _Cell(
                        icon: _statusIcon(status),
                        iconColor: status == TrackStatus.completed
                            ? c.completed.foreground
                            : c.accentInk,
                        label: l10n.status,
                        value: getTrackStatus(status, context),
                        onTap: _pickStatus,
                      ),
                    ),
                    Expanded(
                      child: _Cell(
                        icon: Symbols.star_rounded,
                        label: l10n.score,
                        value: score > 0 ? _scoreLabel(score) : null,
                        onTap: _pickScore,
                      ),
                    ),
                  ],
                ),
              if (_track.onList)
                _Cell(
                  icon: isManga
                      ? Symbols.auto_stories_rounded
                      : Symbols.play_circle_rounded,
                  label: isManga ? l10n.chapters : l10n.episodes,
                  value: read == 0 && total == 0
                      ? l10n.not_started
                      : total > 0
                      ? _of(read, total)
                      : '$read',
                  onTap: _pickProgress,
                  trailing: canAdvance
                      ? IconButton(
                          tooltip: l10n.track_add_one,
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(
                            foregroundColor: c.fg,
                            backgroundColor: c.ink3,
                          ),
                          onPressed: () =>
                              _sync.advance(_track, widget.itemType),
                          icon: const Icon(Symbols.add_rounded),
                        )
                      : null,
                  footer: total > 0
                      ? ShioriProgressBar(
                          value: read / total,
                          height: 4,
                          color: status == TrackStatus.completed
                              ? c.completed.foreground
                              : null,
                        )
                      : null,
                ),
              if (_track.onList &&
                  isManga &&
                  widget.syncId == TrackerProviders.bangumi.syncId)
                _Cell(
                  icon: Symbols.library_books_rounded,
                  label: l10n.tracker_volumes,
                  value: switch ((
                    _track.volumes ?? 0,
                    _track.totalVolumes ?? 0,
                  )) {
                    (0, 0) => null,
                    (final read, 0) => '$read',
                    (final read, final all) => _of(read, all),
                  },
                  onTap: _pickVolumes,
                ),
              if (_track.onList &&
                  (TrackerProviders.of(widget.syncId)?.hasDates ?? true))
                Row(
                  spacing: ShioriSpace.s8,
                  children: [
                    Expanded(
                      child: _dateCell(
                        context,
                        icon: Symbols.event_rounded,
                        label: l10n.start_date,
                        value: _track.startedReadingDate,
                        onPicked: (date) =>
                            _save((t) => t.startedReadingDate = date),
                      ),
                    ),
                    Expanded(
                      child: _dateCell(
                        context,
                        icon: Symbols.flag_rounded,
                        label: l10n.finish_date,
                        value: _track.finishedReadingDate,
                        onPicked: (date) =>
                            _save((t) => t.finishedReadingDate = date),
                      ),
                    ),
                  ],
                ),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                ),
                child: part,
              ),
          ],
        ),
      ),
    );
  }

  Widget _notListed(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    return Material(
      color: tokens.color.ink2,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.density.rowHeight),
        child: Padding(
          // The button brings its own space beside its word.
          padding: EdgeInsetsDirectional.only(
            start: ShioriSpace.s12,
            end: _asking ? ShioriSpace.s12 : 0,
          ),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              Expanded(
                child: Text(
                  _asking
                      ? l10n.tracker_checking
                      : _failed
                      ? l10n.tracker_check_failed
                      : l10n.tracker_not_on_list,
                  style: tokens.text.row.copyWith(color: tokens.color.fg),
                ),
              ),
              if (_asking)
                const ShioriLoading.inline()
              else
                ShioriButton.quiet(
                  label: _failed ? l10n.retry : l10n.add,
                  onPressed: _failed ? () => _ask(again: true) : _add,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final tokens = context.shiori;
    final title = _track.title ?? '';
    // In one tracker's own list the entries are told apart by their titles.
    final name = switch (widget.season) {
      null => _tracker,
      final season => '$_tracker · ${context.l10n.watch_order_season(season)}',
    };
    final (head, line) = widget.hide
        ? (title, _tracker)
        : (widget.headline ?? name, widget.line ?? title);
    final waits =
        (_track.pendingSync ?? false) &&
        !ref.watch(trackerSyncProvider).contains(_track.id);
    return Row(
      spacing: ShioriSpace.s12,
      children: [
        if (!widget.hide) TrackerLogo(syncId: widget.syncId, size: 40),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                head,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.text.card.copyWith(color: tokens.color.fg),
              ),
              Text(
                line,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
              ),
              if (waits)
                Text(
                  context.l10n.tracker_not_sent_yet,
                  style: tokens.text.meta.copyWith(
                    color: tokens.color.offline.foreground,
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
          icon: const Icon(Symbols.more_vert_rounded),
          onPressed: _more,
        ),
      ],
    );
  }

  Future<void> _more() => showTrackerCardMenu(
    context,
    sync: _sync,
    links: ref.read(trackerLinksProvider),
    track: () => _track,
    syncId: widget.syncId,
    itemType: widget.itemType,
    mangaId: widget.mangaId,
    inOwnList: widget.hide,
    unlinkedSeason: widget.unlinkedSeason,
    begins: widget.begins,
    allSeasons: widget.allSeasons,
  );

  Future<void> _add() async {
    final manga = mangaRepository.findById(widget.mangaId);
    final at = manga == null ? 0 : TitleSeasons.of(manga).readOn(_track);
    final sync = _sync;
    final track = _track;
    final picked = await pickListingStatus(
      context,
      tracker: _tracker,
      itemType: widget.itemType,
      offered: _notifier().getStatusList(),
      at: at,
    );
    if (picked != null) await sync.add(track, widget.itemType, picked, at);
  }

  Widget _dateCell(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int? value,
    required ValueChanged<int> onPicked,
  }) {
    final isSet = value != null && value > 0;
    return _Cell(
      icon: icon,
      label: label,
      value: isSet
          ? dateFormat(
              value.toString(),
              ref: ref,
              useRelativeTimesTamps: false,
              context: context,
            )
          : null,
      onTap: () async {
        final date = await pickTrackDate(
          context,
          ref,
          label: label,
          selected: value,
        );
        if (date != null) onPicked(date);
      },
    );
  }

  /// AniList's own formats say their scale.
  String _scoreLabel(int score) {
    final notifier = _notifier();
    return notifier.getScoreMaxValue() == 10
        ? '$score / 10'
        : notifier.displayScore(score);
  }

  Future<void> _pickStatus() async {
    final picked = await pickTrackStatus(
      context,
      selected: toTrackStatus(_track.status, widget.itemType, widget.syncId),
      offered: _notifier().getStatusList(),
    );
    if (picked != null) {
      await _save(
        (t) => setStatus(t, picked, DateTime.now().millisecondsSinceEpoch),
      );
    }
  }

  Future<void> _pickScore() async {
    final picked = await pickTrackScore(
      context,
      selected: _track.score,
      tracker: _notifier(),
    );
    if (picked != null) await _save((t) => t.score = picked);
  }

  Future<void> _pickVolumes() async {
    final value = await pickTrackVolumes(context, track: _track);
    if (value != null) await _save((t) => t.volumes = value);
  }

  Future<void> _pickProgress() async {
    final value = await pickTrackProgress(
      context,
      track: _track,
      itemType: widget.itemType,
    );
    if (value != null) {
      await _sync.setProgress(_track, widget.itemType, value);
    }
  }
}

IconData _statusIcon(TrackStatus status) => switch (status) {
  TrackStatus.reading => Symbols.auto_stories_rounded,
  TrackStatus.watching => Symbols.play_circle_rounded,
  TrackStatus.completed => Symbols.check_circle_rounded,
  TrackStatus.onHold => Symbols.pause_circle_rounded,
  TrackStatus.dropped => Symbols.cancel_rounded,
  TrackStatus.planToRead || TrackStatus.planToWatch => Symbols.schedule_rounded,
  TrackStatus.reReading || TrackStatus.reWatching => Symbols.replay_rounded,
};

/// Read from the left in every language, as its digits are.
String _of(int read, int total) => '\u2066$read / $total\u2069';

class _Cell extends StatelessWidget {
  const _Cell({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.iconColor,
    this.trailing,
    this.footer,
  });

  final IconData icon;
  final Color? iconColor;
  final String label;
  final String? value;
  final VoidCallback onTap;

  final Widget? trailing;

  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Material(
      color: c.ink2,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tokens.density.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s12,
              vertical: ShioriSpace.s8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: ShioriSpace.s4,
                        children: [
                          Row(
                            spacing: ShioriSpace.s4,
                            children: [
                              Icon(
                                icon,
                                size: tokens.scaled(16),
                                fill: 1,
                                color: iconColor ?? c.fgMuted,
                              ),
                              Flexible(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.text.meta.copyWith(
                                    color: c.fgMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            value ?? '–',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.text.row.copyWith(
                              color: value == null ? c.fgMuted : c.fg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
