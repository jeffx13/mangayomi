import 'dart:async';

import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/lines/word_at.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/services/subtitles/plain_subtitle.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The first subtitle's lines under the picture, running along with it. A tap
/// goes to a line; in Timing it says that the line is heard now.
class LinesPanel extends ConsumerStatefulWidget {
  const LinesPanel({
    super.key,
    required this.lines,
    required this.delay,
    required this.onBack,
  });

  final PlayerLines lines;

  /// The subtitles' delay in milliseconds, which the player hands to mpv.
  final TextEditingController delay;
  final VoidCallback onBack;

  @override
  ConsumerState<LinesPanel> createState() => _LinesPanelState();
}

class _LinesPanelState extends ConsumerState<LinesPanel> {
  final _list = ListController();
  final _scroll = ScrollController();
  final _query = TextEditingController();
  late final List<StreamSubscription<Object?>> _watching;

  FirstLines? _got;
  bool _timing = false;

  /// The delay Timing was entered with, for Undo, once a line was tapped.
  String? _before;

  /// The line being said, among those listed.
  int _now = -1;

  /// Whether the list has yet to be brought to it.
  bool _find = true;

  PlayerLines get lines => widget.lines;

  @override
  void initState() {
    super.initState();
    lines.addListener(_load);
    lines.heard.addListener(_load);
    widget.delay.addListener(_changed);
    _watching = [
      lines.player.stream.position.listen((_) => _changed()),
      lines.player.stream.track.listen((_) => _load()),
    ];
    _load();
  }

  @override
  void dispose() {
    lines.removeListener(_load);
    lines.heard.removeListener(_load);
    widget.delay.removeListener(_changed);
    for (final watched in _watching) {
      watched.cancel();
    }
    _list.dispose();
    _scroll.dispose();
    _query.dispose();
    super.dispose();
  }

  int _reads = 0;

  Future<void> _load() async {
    final read = ++_reads;
    final got = await lines.firstLines();
    if (mounted && read == _reads) setState(() => _got = got);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  List<(SubtitleLine, String)> _shown = const [];
  Object? _shownFor;

  /// What is listed: the lines with words, those the search finds. Kept, as
  /// the position redraws the list many times a second.
  List<(SubtitleLine, String)> _listed(bool plain) {
    final sought = _timing ? '' : _query.text.trim().toLowerCase();
    final asked = (_got?.lines, plain, sought);
    if (asked == _shownFor) return _shown;
    _shownFor = asked;
    return _shown = [
      for (final line in _got?.lines ?? const <SubtitleLine>[])
        if ((plain ? plainSubtitle(line.text) : line.text).replaceAll('\n', ' ')
            case final text
            when text.isNotEmpty && text.toLowerCase().contains(sought))
          (line, text),
    ];
  }

  /// Keeps the line being said in sight, unless one has scrolled away from it
  /// or is about to tap one in Timing.
  void _follow(int now) {
    if (now == _now && !_find) return;
    final was = _now;
    _now = now;
    if (now < 0 || _query.text.isNotEmpty || _timing && !_find) return;
    final find = _find;
    _find = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_list.isAttached || now >= _list.numberOfItems) return;
      final seen = _list.visibleRange;
      if (!find && seen != null && (was < seen.$1 || was > seen.$2)) return;
      _list.jumpToItem(index: now, scrollController: _scroll, alignment: 0.4);
    });
  }

  void _tap(SubtitleLine line) {
    if (!_timing) {
      unawaited(lines.player.seek(lines.timeInVideo(line.start)));
      return;
    }
    _before ??= widget.delay.text;
    // Later by as far as it is from coming now.
    final late = lines.player.state.position - lines.timeInVideo(line.start);
    widget.delay.text =
        '${(lines.picks.subDelayMs ?? 0) + late.inMilliseconds}';
  }

  void _turn(bool timing) => setState(() {
    _timing = timing;
    _before = null;
    _find = true;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final plain = ref.watch(learningProvider.select((o) => o.plainSubtitles));
    final got = _got;
    final listed = _listed(plain);
    final at = lines.player.state.position;
    _follow(
      listed.lastIndexWhere(
        // A seek lands a hair before the line it went to.
        (l) => lines.timeInVideo(l.$1.start) <= at + ShioriMotion.fast,
      ),
    );
    final said = switch (got?.found) {
      LinesFound.none => l10n.learning_lines_none,
      LinesFound.pictures => l10n.learning_lines_pictures,
      LinesFound.soFar => l10n.learning_lines_so_far,
      _ => null,
    };
    final delay = lines.picks.subDelayMs ?? 0;
    final seconds = (delay.abs() / 1000).toStringAsFixed(1);
    Widget caption(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s8,
      ),
      child: Text(text, style: tokens.caption.copyWith(color: color)),
    );

    return PicturePanel(
      title: _timing ? l10n.learning_tap_heard : l10n.learning_all_lines,
      note: _timing || listed.isEmpty ? null : '${listed.length}',
      onBack: _timing ? () => _turn(false) : widget.onBack,
      trailing: _timing || listed.isEmpty
          ? null
          : TextButton(
              style: TextButton.styleFrom(foregroundColor: tokens.color.fg),
              onPressed: () => _turn(true),
              child: Text(l10n.learning_timing),
            ),
      body: got == null
          ? const ShioriLoading()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_timing)
                  caption(
                    l10n.learning_tap_heard_info,
                    color: tokens.color.fgMuted,
                  )
                else if (got.lines.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s16,
                      vertical: ShioriSpace.s8,
                    ),
                    child: ShioriSearchField(
                      hint: l10n.learning_search_lines,
                      controller: _query,
                      onChanged: (_) => setState(() {}),
                      onCleared: () => setState(() => _find = true),
                    ),
                  ),
                if (said != null && got.lines.isNotEmpty)
                  caption(said, color: tokens.color.fgMuted),
                Expanded(
                  child: listed.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            child: ShioriEmptyState(
                              mood: ShioriMood.searching,
                              title: got.lines.isEmpty && said != null
                                  ? said
                                  : l10n.no_result,
                              compact: true,
                            ),
                          ),
                        )
                      : SuperListView.builder(
                          listController: _list,
                          controller: _scroll,
                          padding: const EdgeInsets.only(
                            bottom: ShioriSpace.s8,
                          ),
                          itemCount: listed.length,
                          itemBuilder: (context, i) => _Line(
                            at: lines.timeInVideo(listed[i].$1.start),
                            of: lines.player.state.duration,
                            text: listed[i].$2,
                            now: i == _now,
                            onTap: () => _tap(listed[i].$1),
                          ),
                        ),
                ),
                if (_timing && delay != 0)
                  Row(
                    children: [
                      Expanded(
                        child: caption(
                          delay > 0
                              ? l10n.learning_later(seconds)
                              : l10n.learning_earlier(seconds),
                          color: tokens.color.fg,
                        ),
                      ),
                      if (_before case final before?)
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: tokens.color.fg,
                          ),
                          onPressed: () => setState(() {
                            widget.delay.text = before;
                            _before = null;
                          }),
                          child: Text(l10n.undo),
                        ),
                    ],
                  ),
              ],
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.at,
    required this.of,
    required this.text,
    required this.now,
    required this.onTap,
  });

  final Duration at;
  final Duration of;
  final String text;
  final bool now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final time = at.isNegative ? Duration.zero : at;
    return Semantics(
      selected: now,
      child: Material(
        color: now ? tokens.color.chosen : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: ShioriSpace.s12,
              children: [
                Text(
                  time.label(reference: of),
                  style: tokens.caption.copyWith(
                    color: tokens.color.fgMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Expanded(
                  child: Text(
                    text,
                    textDirection: directionOf(text),
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    style: tokens.text.row.copyWith(
                      color: tokens.color.fg,
                      fontWeight: now ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
