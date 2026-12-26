import 'package:mangayomi/modules/lookup/page_lookup.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What the words of the pages lay over the whole reader: the card, the sign
/// at a finger that waits and the one for a page being translated.
class PageWordsLayer extends StatelessWidget {
  const PageWordsLayer({super.key, required this.words});

  final PageWords words;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return ListenableBuilder(
      listenable: Listenable.merge([words, words.waiting, words.busy]),
      builder: (context, _) {
        final shown = words.shown;
        final finger = words.waiting.value;
        return Stack(
          children: [
            if (shown != null) ...[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => words.tap(details.globalPosition),
                ),
              ),
              PageLookupCard(lookup: shown.lookup, onClose: words.close),
            ],
            if (finger != null)
              Positioned(
                // Above the finger, which would hide it.
                left: finger.dx - ShioriSpace.s16,
                top: finger.dy - ShioriSpace.s48 - ShioriSpace.s8,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.color.ink1,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(ShioriSpace.s8),
                      child: SizedBox.square(
                        dimension: ShioriSpace.s16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: context.l10n.reader_reading_page,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (PageWords.translating && words.busy.value > 0)
              Positioned(
                left: 0,
                right: 0,
                top:
                    MediaQuery.viewPaddingOf(context).top + ShioriSpace.s48 * 2,
                child: IgnorePointer(
                  child: Center(
                    child: ShioriOverlayLabel(context.l10n.reader_translating),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
