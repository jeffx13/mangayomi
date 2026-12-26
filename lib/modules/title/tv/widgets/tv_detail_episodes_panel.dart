import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import 'package:mangayomi/modules/title/tv/widgets/tv_key_utils.dart';

class TvDetailEpisodesPanel extends StatefulWidget {
  const TvDetailEpisodesPanel({
    super.key,
    required this.heading,
    required this.title,
    required this.episodes,
    required this.resumeId,
    required this.loading,
    required this.onExitLeft,
    required this.onOpen,
    this.nameOf,
    this.filler = const {},
  });

  /// How much there is: how many episodes, or how long an audiobook is.
  final String heading;

  /// The series' name, which the parts of a long list are told apart with.
  final String title;
  final List<Chapter> episodes;
  final int? resumeId;
  final bool loading;
  final VoidCallback onExitLeft;
  final ValueChanged<Chapter> onOpen;

  /// Null for the name its source gives.
  final String Function(Chapter)? nameOf;

  /// Ids of the episodes a filler list says are filler.
  final Set<int> filler;

  @override
  State<TvDetailEpisodesPanel> createState() => _TvDetailEpisodesPanelState();
}

class _TvDetailEpisodesPanelState extends State<TvDetailEpisodesPanel> {
  final _scroll = ScrollController();
  final _list = ListController();

  @override
  void dispose() {
    _list.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final episodes = widget.episodes;
    final loading = widget.loading;
    final accent = context.shiori.color.accentInk;
    final ranges = chapterRanges(widget.title, episodes, ascending: true);
    // No panel or divider: both columns read as one screen.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text(
            widget.heading,
            style: TextStyle(
              fontSize: ShioriType.reference.section.fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (ranges.isNotEmpty)
          ChapterRangeChips(
            ranges: ranges,
            onSelected: (start) => _list.jumpToItem(
              index: start,
              scrollController: _scroll,
              alignment: 0,
            ),
          ),
        Expanded(
          child: loading
              ? const SizedBox.shrink()
              : episodes.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.no_episodes_yet,
                    style: TextStyle(color: context.shiori.color.fgMuted),
                  ),
                )
              : FocusTraversalGroup(
                  child: CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 6, bottom: 28),
                        sliver: SuperSliverList.builder(
                          listController: _list,
                          itemCount: episodes.length,
                          itemBuilder: (context, i) {
                            final ep = episodes[i];
                            return TvDetailEpisodeRow(
                              accent: accent,
                              episode: ep,
                              name: widget.nameOf?.call(ep) ?? ep.name ?? '',
                              filler: widget.filler.contains(ep.id),
                              index: i,
                              isResume:
                                  ep.id != null && ep.id == widget.resumeId,
                              onOpen: () => widget.onOpen(ep),
                              onExitLeft: widget.onExitLeft,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class TvDetailEpisodeRow extends StatefulWidget {
  const TvDetailEpisodeRow({
    super.key,
    required this.accent,
    required this.episode,
    required this.index,
    required this.isResume,
    required this.onOpen,
    required this.onExitLeft,
    required this.name,
    this.filler = false,
  });

  final Color accent;
  final Chapter episode;
  final String name;
  final bool filler;
  final int index;
  final bool isResume;
  final VoidCallback onOpen;
  final VoidCallback onExitLeft;

  @override
  State<TvDetailEpisodeRow> createState() => _TvDetailEpisodeRowState();
}

class _TvDetailEpisodeRowState extends State<TvDetailEpisodeRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ep = widget.episode;
    final watched = ep.isRead ?? false;
    final trailer = ep.isTrailer ?? false;
    final mark = trailer
        ? context.l10n.trailer
        : widget.filler || (ep.isFiller ?? false)
        ? context.l10n.filler
        : null;
    // What the player found, in milliseconds, or a source's own words.
    final length = int.tryParse(ep.duration ?? '');
    final duration = length == null
        ? ep.duration ?? ''
        : length < 1000
        ? ''
        : listeningTime(context.l10n, Duration(milliseconds: length));
    final name = trailer
        ? ChapterRecognition.withoutTrailerMark(widget.name)
        : widget.name.trim();
    final title = name.isEmpty
        ? context.l10n.watch_order_episode(widget.index + 1)
        : name;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent || event is KeyRepeatEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            widget.onExitLeft();
            return KeyEventResult.handled;
          }
        }
        if (event is KeyDownEvent && isTvSelectKey(event.logicalKey)) {
          widget.onOpen();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onOpen,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: _focused
                ? widget.accent.withValues(alpha: Alphas.accentTint)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(ShioriShape.card),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 34,
                margin: const EdgeInsetsDirectional.only(end: 12),
                decoration: BoxDecoration(
                  color: watched
                      ? context.shiori.color.fgMuted.withValues(alpha: 0.3)
                      : widget.accent,
                  borderRadius: BorderRadius.circular(ShioriShape.card),
                ),
              ),
              // The title already says "Episode N".
              if (widget.isResume) ...[
                Icon(
                  Symbols.play_arrow_rounded,
                  fill: 1,
                  color: widget.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: watched ? context.shiori.color.fgMuted : null,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (mark != null)
                Container(
                  margin: const EdgeInsetsDirectional.only(start: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(ShioriShape.badge),
                    border: Border.all(color: context.shiori.color.fgMuted),
                  ),
                  child: Text(
                    shioriUpperCase(context, mark),
                    style: TextStyle(
                      fontSize: ShioriType.reference.meta.fontSize,
                      color: context.shiori.color.fgMuted,
                    ),
                  ),
                ),
              if (duration.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text(
                  duration,
                  style: TextStyle(
                    fontSize: ShioriType.reference.meta.fontSize,
                    color: context.shiori.color.fgMuted,
                  ),
                ),
              ],
              if (watched && !trailer)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Icon(
                    Symbols.check_circle_rounded,
                    fill: 1,
                    size: 16,
                    color: context.shiori.color.fgMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
