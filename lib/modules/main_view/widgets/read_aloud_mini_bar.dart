import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart'
    show resolveCoverImage;
import 'package:mangayomi/modules/manga/detail/providers/isar_providers.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/read_aloud.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What is read aloud with its book closed: the chapter and the book, with
/// play or pause and close; a tap opens the book where the voice is. Nothing
/// while the book's reader is open, which has the voice's controls.
class ReadAloudMiniBar extends ConsumerWidget {
  const ReadAloudMiniBar({super.key, this.lowest = false});

  /// Whether no other bar is below it, which would keep clear of the bottom
  /// of the screen.
  final bool lowest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(readAloudProvider);
    if (now == null || now.open) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final tts = NovelTtsService.instance;
    final manga = now.book.manga;
    ref.listen(getMangaDetailStreamProvider(mangaId: manga.id!), (_, title) {
      // Deleted while it is read.
      if (title case AsyncData(value: null)) unawaited(tts.stop());
    });
    final bar = Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s12,
        ShioriSpace.s4,
        ShioriSpace.s12,
        ShioriSpace.s8,
      ),
      child: Material(
        color: c.ink3,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              unawaited(now.row.pushToReaderView(context, ignoreIsRead: true)),
          child: ListenableBuilder(
            listenable: tts,
            builder: (context, _) {
              final playing = tts.state == TtsState.playing;
              final total = tts.paragraphs.length;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(ShioriSpace.s8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            ShioriShape.cover,
                          ),
                          child: Image(
                            image: resolveCoverImage(manga, ref),
                            width: 32,
                            height: 48,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) => SizedBox(
                              width: 32,
                              height: 48,
                              child: Icon(
                                Symbols.headphones_rounded,
                                color: c.fgMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: ShioriSpace.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                now.row.name ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.text.row,
                              ),
                              Text(
                                manga.name ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.caption,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: playing ? l10n.tts_pause : l10n.tts_play,
                          iconSize: 28,
                          onPressed: () => unawaited(tts.toggle()),
                          icon: Icon(
                            playing
                                ? Symbols.pause_rounded
                                : Symbols.play_arrow_rounded,
                            fill: 1,
                            color: c.accentInk,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.tts_stop,
                          onPressed: () => unawaited(tts.stop()),
                          icon: const Icon(Symbols.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : (tts.currentIndex + 1) / total,
                    minHeight: 2,
                    color: c.accentInk,
                    backgroundColor: Colors.transparent,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    return lowest ? SafeArea(top: false, child: bar) : bar;
  }
}
