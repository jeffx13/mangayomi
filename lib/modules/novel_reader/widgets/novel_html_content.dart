import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_html/flutter_html.dart';
import 'package:html/dom.dart' as dom;
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/novel_reader/utils/epub_image_path.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:mangayomi/utils/extensions/dom_extensions.dart';
import 'package:shiori/shiori.dart';

Color parseNovelColor(String hex, {Color? fallback}) {
  try {
    String hexColor = hex.trim().replaceAll('#', '');
    if (hexColor.length == 6) {
      return Color(int.parse('FF$hexColor', radix: 16));
    } else if (hexColor.length == 8) {
      return Color(int.parse(hexColor, radix: 16));
    }
  } catch (_) {}
  // shiori: the book's own styles, set against whatever page colour the reader chose
  return fallback ?? Colors.grey;
}

TextAlign getNovelTextAlign(NovelTextAlign textAlign) {
  switch (textAlign) {
    case NovelTextAlign.left:
      return TextAlign.left;
    case NovelTextAlign.center:
      return TextAlign.center;
    case NovelTextAlign.right:
      return TextAlign.right;
    case NovelTextAlign.block:
      return TextAlign.justify;
  }
}

/// Renders styled HTML content for the novel reader, including EPUB embedded
/// images and TTS paragraph/word highlighting.
class NovelHtmlContent extends StatelessWidget {
  final String htmlData;
  final NovelTextLook look;

  /// Whether [htmlData] has the voice's paragraph and word marked.
  final bool marked;
  final EpubNovel? epubBook;

  /// The source's headers for a web chapter's pictures.
  final Map<String, String>? imageHeaders;

  /// The height every picture gets, on a page that has to know it before the
  /// picture is there; null gives each the height it has.
  final double? pictureHeight;

  /// Leaves the pictures' places empty: to measure the text around them.
  final bool drawsPictures;

  const NovelHtmlContent({
    super.key,
    required this.htmlData,
    required this.look,
    required this.marked,
    required this.epubBook,
    this.imageHeaders,
    this.pictureHeight,
    this.drawsPictures = true,
  });

  @override
  Widget build(BuildContext context) {
    final (
      :fontSize,
      :lineHeight,
      :padding,
      :fontFamily,
      :removeExtraSpacing,
      :textAlign,
      :textColor,
      :backgroundColor,
    ) = look;
    return Html(
      data: htmlData,
      style: {
        "body": Style(
          fontFamily: fontFamily,
          fontSize: FontSize(fontSize.toDouble()),
          color: textColor,
          backgroundColor: backgroundColor,
          margin: Margins.zero,
          padding: HtmlPaddings.all(padding.toDouble()),
          lineHeight: LineHeight(lineHeight),
          textAlign: textAlign,
        ),
        "p": Style(
          fontFamily: fontFamily,
          margin: removeExtraSpacing
              ? Margins.only(bottom: 4)
              : Margins.only(bottom: 8),
          fontSize: FontSize(fontSize.toDouble()),
          lineHeight: LineHeight(lineHeight),
          textAlign: textAlign,
        ),
        "div": Style(
          fontFamily: fontFamily,
          fontSize: FontSize(fontSize.toDouble()),
          lineHeight: LineHeight(lineHeight),
          textAlign: textAlign,
        ),
        "span": Style(
          fontFamily: fontFamily,
          fontSize: FontSize(fontSize.toDouble()),
          lineHeight: LineHeight(lineHeight),
        ),
        "h1, h2, h3, h4, h5, h6": Style(
          fontFamily: fontFamily,
          color: textColor,
          lineHeight: LineHeight(lineHeight),
          textAlign: textAlign,
        ),
        "a": Style(
          // shiori: the book's own styles, set against whatever page colour the reader chose
          color: Colors.blue,
          textDecoration: TextDecoration.underline,
        ),
        "img": Style(width: Width(100, Unit.percent), height: Height.auto()),
        "blockquote": Style(
          // shiori: the book's own styles, set against whatever page colour the reader chose
          border: const Border(left: BorderSide(color: Colors.grey, width: 4)),
          padding: HtmlPaddings.only(left: 15),
          margin: Margins.symmetric(vertical: 10),
          fontStyle: FontStyle.italic,
        ),
        "pre, code": Style(
          // shiori: the book's own styles, set against whatever page colour the reader chose
          backgroundColor: Colors.grey.withValues(alpha: 0.2),
          padding: HtmlPaddings.all(8),
          fontFamily: 'monospace',
        ),
        "hr": Style(margin: Margins.symmetric(vertical: 20)),
        if (marked)
          "[data-tts-active]": Style(
            backgroundColor: context.shiori.color.accentInk.withValues(
              alpha: 0.10,
            ),
            border: Border(
              left: BorderSide(color: context.shiori.color.accentInk, width: 3),
            ),
            padding: HtmlPaddings.only(left: 8),
          ),
        if (marked)
          "[data-tts-word]": Style(
            backgroundColor: context.shiori.color.accentInk.withValues(
              alpha: 0.35,
            ),
            textDecoration: TextDecoration.underline,
            textDecorationColor: context.shiori.color.accentInk,
          ),
      },
      extensions: [
        TagExtension(
          tagsToExtend: epubBook != null ? {"img", "source"} : {"img"},
          builder: (extensionContext) {
            final element = extensionContext.node as dom.Element;
            return _buildCustomWidgets(context, element) ??
                const SizedBox.shrink();
          },
        ),
        TagExtension(
          tagsToExtend: {"table"},
          builder: (extensionContext) => _table(
            extensionContext.node as dom.Element,
            extensionContext.style?.generateTextStyle(),
          ),
        ),
      ],
      onLinkTap: (url, attributes, element) {
        // A relative or anchor link points inside the book, not at a page.
        if (url == null || !url.startsWith(RegExp(r'https?://'))) return;
        ExternalBrowser.open(url);
      },
    );
  }

  /// flutter_html shows nothing of a table.
  Widget _table(dom.Element table, TextStyle? style) {
    final rows = [
      for (final row in table.querySelectorAll('tr'))
        row.children
            .where((cell) => cell.localName == 'td' || cell.localName == 'th')
            .toList(),
    ];
    final columns = rows.fold(0, (most, row) => math.max(most, row.length));
    if (columns == 0) return const SizedBox.shrink();
    // shiori: the book's own styles, set against whatever page colour the reader chose
    const line = Colors.grey;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Table(
        border: TableBorder.all(color: line, width: 0.5),
        children: [
          for (final row in rows)
            TableRow(
              children: [
                for (var i = 0; i < columns; i++)
                  if (i >= row.length)
                    const SizedBox.shrink()
                  else
                    Padding(
                      padding: const EdgeInsets.all(ShioriSpace.s8),
                      child: Text(
                        row[i].text.trim(),
                        style: row[i].localName == 'th'
                            ? style?.copyWith(fontWeight: FontWeight.bold)
                            : style,
                      ),
                    ),
              ],
            ),
        ],
      ),
    );
  }

  Widget? _buildCustomWidgets(BuildContext context, dom.Element element) {
    if (element.localName != "img" || element.getSrc == null) return null;
    final src = element.getSrc!;
    final fileName = src.split("/").last;
    final book = epubBook;
    final ImageProvider? provider;
    if (book == null) {
      provider = CustomExtendedNetworkImageProvider(src, headers: imageHeaders);
    } else {
      final name = matchEpubImage([for (final i in book.images) i.name], src);
      final image = book.images.where((i) => i.name == name).firstOrNull;
      provider = image == null ? null : MemoryImage(image.content);
    }
    Widget missing(BuildContext context) => Container(
      padding: const EdgeInsets.all(ShioriSpace.s8),
      color: context.shiori.color.error.background,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Symbols.broken_image_rounded,
            color: context.shiori.color.error.foreground,
          ),
          const SizedBox(width: ShioriSpace.s8),
          Flexible(
            child: Text(
              context.l10n.image_not_loaded(fileName),
              style: TextStyle(color: context.shiori.color.error.foreground),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: SizedBox(
        height: pictureHeight,
        child: !drawsPictures
            ? null
            : provider == null
            ? missing(context)
            : widgets.Image(
                errorBuilder: (context, error, stackTrace) => missing(context),
                fit: BoxFit.contain,
                image: provider,
              ),
      ),
    );
  }
}
