import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/novel_voice.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_paged_view.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_scrolled_view.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:material_ui/material_ui.dart';

/// The chapter's text, scrolled or in pages, set as chosen and marked where
/// the voice is.
class NovelTextArea extends ConsumerWidget {
  const NovelTextArea({
    super.key,
    required this.html,
    required this.epubBook,
    required this.imageHeaders,
    required this.place,
    required this.pages,
    required this.voice,
    required this.paged,
    required this.endPage,
    required this.onTap,
    required this.onRestored,
  });

  final String html;
  final EpubNovel? epubBook;
  final Map<String, String>? imageHeaders;
  final NovelPlace place;
  final NovelPages pages;
  final NovelVoice voice;
  final bool paged;

  /// Leads to the next chapter; null when the book reads straight on.
  final Widget? endPage;
  final VoidCallback onTap;

  /// The saved place of a scrolled chapter is shown.
  final VoidCallback onRestored;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    voice.textArrived();
    if (!paged) place.restoreScroll(onRestored);
    final look = watchNovelTextLook(ref);
    return ValueListenableBuilder(
      valueListenable: voice.marks,
      builder: (context, marks, _) {
        final marked = voice.shown && marks.paragraph >= 0;
        return paged
            ? NovelPagedView(
                pages: pages,
                html: html,
                look: look,
                endPage: endPage,
                marked: marked,
                marks: marks,
                epubBook: epubBook,
                imageHeaders: imageHeaders,
              )
            : NovelScrolledView(
                place: place,
                html: html,
                look: look,
                endPage: endPage,
                marked: marked,
                marks: marks,
                epubBook: epubBook,
                imageHeaders: imageHeaders,
                onTap: onTap,
              );
      },
    );
  }
}
