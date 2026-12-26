import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/modules/widgets/next_release_line.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_interactive_region.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/reader/read_next.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Titles to read after [after] and when its next one is due, or nothing.
class ReadNextRow extends ConsumerStatefulWidget {
  const ReadNextRow({
    super.key,
    required this.after,
    this.onOpen,
    this.frame,
    this.maxWidth = 432,
    this.margin = ShioriSpace.s24,
  });

  final Manga after;

  /// Opens a chapter picked from the row, in place of a reader doing it.
  final ValueChanged<Chapter>? onOpen;

  /// Put round what is shown, once there is something to show.
  final Widget Function(Widget content)? frame;

  final double maxWidth;

  /// What the page keeps at either side of it.
  final double margin;

  @override
  ConsumerState<ReadNextRow> createState() => _ReadNextRowState();
}

class _ReadNextRowState extends ConsumerState<ReadNextRow> {
  late final Future<List<ReadNext>> _found = _find();

  Future<List<ReadNext>> _find() async {
    final incognito = ref.read(incognitoModeStateProvider);
    final offline = await isOffline();
    final settings = settingsRepository.current;
    return findReadNext(
      widget.after,
      incognito: incognito,
      offline: offline,
      leftOf: (manga) => unreadAmount(manga, settings),
    );
  }

  void _open(Chapter chapter) {
    if (widget.onOpen case final open?) return open(chapter);
    ReaderChapterNavigation.markNavigatingToChapter();
    pushReplacementMangaReaderView(context: context, chapter: chapter);
  }

  @override
  Widget build(BuildContext context) {
    final due = ref.outlook(widget.after).next;
    return FutureBuilder(
      future: _found,
      builder: (context, snapshot) {
        // The due date waits for the row, so that both appear at once.
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final found = snapshot.data ?? const <ReadNext>[];
        if (found.isEmpty && due == null) return const SizedBox.shrink();
        final content = _content(context, found, due);
        return widget.frame?.call(content) ?? content;
      },
    );
  }

  Widget _content(BuildContext context, List<ReadNext> found, Release? due) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final anime = widget.after.itemType == ItemType.anime;
    const gap = ShioriSpace.s12;
    // As many as fit side by side: a row to scroll would take the swipes
    // that turn the page.
    final width = math.min(
      widget.maxWidth,
      MediaQuery.sizeOf(context).width - widget.margin * 2,
    );
    // Wider under larger text, so the count still fits its line.
    final least =
        tokens.scaled(96) *
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
    final count = math.max(1, (width + gap) ~/ (least + gap));
    // A full row is as wide as what stands above it.
    final cover = found.length < count
        ? least
        : (width - gap * (count - 1)) / count;
    final muted = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: ShioriSpace.s12,
      children: [
        if (found.isNotEmpty) ...[
          ShioriGroupLabel(
            anime ? l10n.watch_next : l10n.read_next,
            maxLines: 2,
            color: tokens.color.fgMuted,
            textAlign: TextAlign.center,
          ),
          // Its taps are its own, not the page's turning ones.
          ReaderInteractiveRegion(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                for (final next in found.take(count))
                  _tile(context, next, cover),
              ],
            ),
          ),
        ],
        if (due != null)
          Text(
            nextReleaseText(context, ref, due, widget.after.itemType),
            textAlign: TextAlign.center,
            style: muted,
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, ReadNext next, double width) {
    final l10n = context.l10n;
    final left = isBookTitle(next.manga)
        ? next.left >= 100
              ? l10n.not_started
              : l10n.percent_left(next.left)
        : l10n.count_left(next.left);
    return MergeSemantics(
      child: Semantics(
        value: left,
        child: CoverTile(
          width: width,
          image: resolveCoverImage(next.manga, ref),
          title: next.manga.name ?? '',
          subtitle: left,
          onTap: () => _open(next.chapter),
        ),
      ),
    );
  }
}
