import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/player/anime_player_view.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/plays_on.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What [ListeningBar] stands for: a [book] in the player or a [voice] that
/// goes on with its page closed, or what an earlier run of the app left, which
/// is neither.
typedef Listening = ({
  Chapter row,
  Manga manga,
  PlaysOn? book,
  NovelTtsService? voice,
});

/// Null while the page of what is heard, with its own controls, is open.
final listeningProvider = Provider.autoDispose<Listening?>((ref) {
  for (final told in [playsOn, playerOpen]) {
    told.addListener(ref.invalidateSelf);
    ref.onDispose(() => told.removeListener(ref.invalidateSelf));
  }
  if (playsOn.value case final book?) {
    final row = book.episode;
    return (row: row, manga: row.manga.value!, book: book, voice: null);
  }
  final read = ref.watch(readAloudProvider);
  if (read != null) {
    return read.open
        ? null
        : (
            row: read.row,
            manga: read.book.manga,
            book: null,
            voice: NovelTtsService.instance,
          );
  }
  final last = ref.watch(listeningMemoryProvider).last;
  if (last == null || playerOpen.value) return null;
  final row = chapterRepository.findByIdSync(last.chapterId);
  row?.manga.loadSync();
  final manga = row?.manga.value;
  if (row == null || manga == null) return null;
  return (row: row, manga: manga, book: null, voice: null);
});

/// The small bar of what is heard with its page closed; after the app was
/// closed it stays, paused.
class ListeningBar extends ConsumerWidget {
  const ListeningBar({super.key, this.lowest = false});

  /// Whether no other bar is below it, which would keep clear of the bottom
  /// of the screen.
  final bool lowest;

  /// Opens the book where the voice was, and with [play] reads on.
  Future<void> _resumeVoice(
    BuildContext context,
    WidgetRef ref,
    Chapter chapter, {
    required bool play,
  }) async {
    final last = ref.read(listeningMemoryProvider).last;
    if (last != null) pendingReadAloud = (heard: last, play: play);
    try {
      await chapter.pushToReaderView(context, ignoreIsRead: true);
    } finally {
      pendingReadAloud = null; // the reader this opened took it, or none does
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(listeningProvider);
    if (shown == null) return const SizedBox.shrink();
    final (:row, :manga, :book, :voice) = shown;
    final ofPlayer = manga.itemType == ItemType.anime;
    void stop() {
      if (voice != null) return unawaited(voice.stop());
      book?.end();
      ref.read(listeningMemoryProvider.notifier).keepLast(null);
    }

    ref.listen(getMangaDetailStreamProvider(mangaId: manga.id!), (_, title) {
      // Deleted while it is heard; a player sees to that itself.
      if (title case AsyncData(value: null) when book == null) stop();
    });
    return ListenableBuilder(
      listenable: Listenable.merge([book, voice]),
      builder: (context, _) {
        final file = book?.episode ?? row;
        final paragraphs = voice?.paragraphs.length ?? 0;
        return _Bar(
          manga: manga,
          name: book?.part ?? nameOfChapter(file, manga, context.l10n),
          below: book?.notice ?? manga.name ?? '',
          progress: switch ((book, voice)) {
            (final book?, _) => book.progress,
            (_, final voice?) when paragraphs > 0 =>
              (voice.currentIndex + 1) / paragraphs,
            _ => ofPlayer ? _leftAt(row) : null,
          },
          playing: book?.playing ?? voice?.state == TtsState.playing,
          loading: book?.loading ?? false,
          lowest: lowest,
          skips: ofPlayer,
          onSkip: book == null || book.loading ? null : book.skipBack,
          onToggle: () {
            if (book != null) return book.toggle();
            if (voice != null) return unawaited(voice.toggle());
            if (ofPlayer) return KeptPlayer.play(row);
            unawaited(_resumeVoice(context, ref, row, play: true));
          },
          onOpen: () => unawaited(switch ((book, voice)) {
            // Whatever became of its source: the file is here.
            (_?, _) => context.push<void>('/animePlayerView', extra: file.id!),
            (_, null) when !ofPlayer => _resumeVoice(
              context,
              ref,
              row,
              play: false,
            ),
            _ => file.pushToReaderView(context, ignoreIsRead: true),
          }),
          onStop: stop,
        );
      },
    );
  }
}

/// How far [file] was heard as the app was closed.
double? _leftAt(Chapter file) {
  final length = int.tryParse(file.duration ?? '') ?? 0;
  return length > 0 ? keptPlaceOf(file).inMilliseconds / length : null;
}

/// How the bar looks, whatever is heard.
class _Bar extends ConsumerWidget {
  const _Bar({
    required this.manga,
    required this.name,
    required this.below,
    required this.progress,
    required this.playing,
    required this.loading,
    required this.lowest,
    required this.skips,
    required this.onSkip,
    required this.onToggle,
    required this.onOpen,
    required this.onStop,
  });

  final Manga manga;

  /// What plays, and in the line [below] of which book, or why it does not.
  final String name, below;
  final double? progress;
  final bool playing, loading, lowest;

  /// A voice goes back by its sentences, on its own page.
  final bool skips;

  /// Null while there is no player to go back in.
  final VoidCallback? onSkip;
  final VoidCallback onToggle, onOpen, onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = ref.watch(tabBarStyleProvider) == TabBarStyle.glass;
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final cover = ClipRRect(
      borderRadius: BorderRadius.circular(ShioriShape.cover),
      child: Image(
        image: resolveCoverImage(manga, ref, line: true),
        width: 28,
        height: 40,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox(
          width: 28,
          height: 40,
          child: Icon(Symbols.headphones_rounded, color: c.fgMuted),
        ),
      ),
    );
    final line = LinearProgressIndicator(
      value: progress ?? 0,
      minHeight: 2,
      color: c.accentInk,
      // A track, or the start of a book is a stray dash.
      backgroundColor: c.hairline,
    );
    final row = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        // Clear of the capsule's round end.
        glass ? ShioriSpace.s16 : ShioriSpace.s12,
        ShioriSpace.s8,
        ShioriSpace.s4,
        ShioriSpace.s8,
      ),
      child: Row(
        children: [
          cover,
          const SizedBox(width: ShioriSpace.s12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.text.row,
                ),
                Text(
                  below,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // Over glass only the foreground is sure to read.
                  style: glass
                      ? tokens.caption.copyWith(color: c.fg)
                      : tokens.caption,
                ),
              ],
            ),
          ),
          if (skips)
            Consumer(
              builder: (_, ref, _) {
                final seconds = ref.watch(
                  defaultDoubleTapToSkipLengthStateProvider,
                );
                return IconButton(
                  tooltip: l10n.shortcut_seek_back(seconds),
                  color: c.fg,
                  onPressed: onSkip,
                  icon: SkipSecondsIcon(seconds: seconds, forward: false),
                );
              },
            ),
          IconButton(
            tooltip: playing ? l10n.tts_pause : l10n.tts_play,
            iconSize: 28,
            color: c.fg,
            onPressed: onToggle,
            icon: loading
                ? const SizedBox.square(
                    dimension: 28,
                    child: ShioriLoading.inline(),
                  )
                : Icon(
                    playing
                        ? Symbols.pause_rounded
                        : Symbols.play_arrow_rounded,
                    fill: 1,
                  ),
          ),
          IconButton(
            tooltip: l10n.tts_stop,
            color: c.fg,
            onPressed: onStop,
            icon: const Icon(Symbols.close_rounded),
          ),
        ],
      ),
    );
    final body = InkWell(
      onTap: onOpen,
      child: glass
          ? Stack(
              children: [
                row,
                // Along the capsule's flat lower edge.
                Positioned(
                  left: ShioriSpace.s32,
                  right: ShioriSpace.s32,
                  bottom: 2,
                  child: line,
                ),
              ],
            )
          : Column(mainAxisSize: MainAxisSize.min, children: [line, row]),
    );
    return MessagesAbove(
      lowest: lowest,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: tabNameMaxScale,
        child: glass
            ? SafeArea(
                top: false,
                bottom: false,
                child: Builder(
                  builder: (context) => Padding(
                    // Lowest, it keeps a little air to the last row above.
                    padding: EdgeInsets.fromLTRB(
                      tabCapsuleMargin,
                      lowest ? ShioriSpace.s8 : 0,
                      tabCapsuleMargin,
                      lowest ? tabCapsuleGap(context) : ShioriSpace.s8,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: tabCapsuleMaxWidth,
                        ),
                        child: ShioriGlass(
                          radius: ShioriShape.pill,
                          child: Material(
                            type: MaterialType.transparency,
                            child: body,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : Material(
                color: c.ink1,
                child: SafeArea(top: false, bottom: lowest, child: body),
              ),
      ),
    );
  }
}
