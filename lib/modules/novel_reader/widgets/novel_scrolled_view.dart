import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/novel_voice.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_html_content.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:material_ui/material_ui.dart';

class NovelScrolledView extends StatelessWidget {
  const NovelScrolledView({
    super.key,
    required this.place,
    required this.html,
    required this.look,
    required this.endPage,
    required this.marked,
    required this.marks,
    required this.epubBook,
    required this.imageHeaders,
    required this.onTap,
  });

  final NovelPlace place;
  final String html;
  final NovelTextLook look;

  /// After the text, leading to the next chapter; null when the book reads
  /// straight on.
  final Widget? endPage;

  /// Whether the voice's paragraph and word are marked.
  final bool marked;
  final NovelSpokenMarks marks;
  final EpubNovel? epubBook;
  final Map<String, String>? imageHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: place.scrollController,
      interactive: true,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: CustomScrollView(
          controller: place.scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: NovelHtmlContent(
                htmlData: marked
                    ? highlightHtml(
                        html,
                        marks.paragraph,
                        wordStart: marks.wordStart,
                        wordEnd: marks.wordEnd,
                      ).$1
                    : html,
                look: look,
                marked: marked,
                epubBook: epubBook,
                imageHeaders: imageHeaders,
              ),
            ),
            if (endPage != null)
              SliverToBoxAdapter(
                child: SizedBox(height: place.endPageExtent, child: endPage),
              ),
          ],
        ),
      ),
    );
  }
}
