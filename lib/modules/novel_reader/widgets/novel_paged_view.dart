import 'dart:math' as math;

import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_voice.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_html_content.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class NovelPagedView extends StatelessWidget {
  const NovelPagedView({
    super.key,
    required this.pages,
    required this.html,
    required this.look,
    required this.endPage,
    required this.marked,
    required this.marks,
    required this.epubBook,
    required this.imageHeaders,
  });

  final NovelPages pages;
  final String html;
  final NovelTextLook look;

  /// After the last page, leading to the next chapter; null when the book
  /// reads straight on.
  final Widget? endPage;

  /// Whether the voice's paragraph and word are marked.
  final bool marked;
  final NovelSpokenMarks marks;
  final EpubNovel? epubBook;
  final Map<String, String>? imageHeaders;

  Widget _page(String page, double pictureHeight) => ClipRect(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: NovelHtmlContent(
        htmlData: marked
            ? highlightNumberedHtml(
                page,
                marks.paragraph,
                wordStart: marks.wordStart,
                wordEnd: marks.wordEnd,
              )
            : page,
        look: look,
        marked: marked,
        epubBook: epubBook,
        imageHeaders: imageHeaders,
        pictureHeight: pictureHeight,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDouble = pages.isDouble;
        final size = Size(
          isDouble ? (constraints.maxWidth - 1.0) / 2 : constraints.maxWidth,
          constraints.maxHeight,
        );
        final pagination = pages.layout(context, html, size, look);
        final picture = pages.pictureHeight(size, look);
        final count = isDouble ? pagination.spreadCount : pagination.pageCount;
        return Container(
          color: look.backgroundColor,
          child: PageView.builder(
            controller: pages.controller,
            itemCount: count + (endPage == null ? 0 : 1),
            // The end page counts as the last page.
            onPageChanged: (index) =>
                pages.turned(index.clamp(0, math.max(0, count - 1))),
            itemBuilder: (context, index) {
              if (index >= count) return endPage!;
              if (!isDouble) {
                return _page(pagination.pageForIndex(index), picture);
              }
              final right = pagination.rightPageForSpread(index);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _page(pagination.leftPageForSpread(index), picture),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 0.5,
                    color: context.shiori.color.hairline,
                  ),
                  Expanded(
                    child: right != null
                        ? _page(right, picture)
                        : Container(color: look.backgroundColor),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
