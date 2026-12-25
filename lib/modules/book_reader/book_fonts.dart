import 'package:mangayomi/services/downloaded_file.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// A font: [css] is what the page sets; `original` keeps the book's own.
class BookFont {
  const BookFont(this.label, this.css);
  final String label;
  final String css;

  String? get family => css == 'original'
      ? null
      : css.split(',').first.replaceAll('"', '').trim();
}

final List<BookFont> bookFonts = [
  const BookFont('Original', 'original'),
  if (isApple) ...const [
    BookFont('New York', 'ui-serif, "New York", Georgia, serif'),
    BookFont('Georgia', 'Georgia, serif'),
    BookFont('Palatino', 'Palatino, "Palatino Linotype", serif'),
    BookFont('Charter', 'Charter, "Bitstream Charter", serif'),
    BookFont('Iowan Old Style', '"Iowan Old Style", serif'),
    BookFont('San Francisco', 'system-ui, -apple-system, sans-serif'),
    BookFont('Avenir Next', '"Avenir Next", Avenir, sans-serif'),
    BookFont('Helvetica Neue', '"Helvetica Neue", Helvetica, sans-serif'),
  ] else if (isWindows) ...const [
    BookFont('Georgia', 'Georgia, serif'),
    BookFont('Cambria', 'Cambria, serif'),
    BookFont('Palatino Linotype', '"Palatino Linotype", Palatino, serif'),
    BookFont('Segoe UI', '"Segoe UI", system-ui, sans-serif'),
  ] else ...const [
    BookFont('Noto Serif', '"Noto Serif", serif'),
    BookFont('Roboto', 'Roboto, system-ui, sans-serif'),
  ],
  const BookFont('Literata', '"Literata", serif'),
  const BookFont('Lexend', '"Lexend", sans-serif'),
  const BookFont(
    'Atkinson Hyperlegible',
    '"Atkinson Hyperlegible", sans-serif',
  ),
  const BookFont('OpenDyslexic', '"OpenDyslexic", sans-serif'),
];

class ChineseFont {
  const ChineseFont(this.id, this.label, [this.file]);

  /// The page's name for it (chineseFaces in assets/reader/styles.js).
  final String id;
  final String label;

  /// Downloaded when the font is first picked; null for one that is there.
  final DownloadedFile? file;
}

/// OFL 1.1, from their makers: an iPhone has neither.
final chineseFonts = [
  const ChineseFont('original', 'Original'),
  const ChineseFont('heiti', '黑体'),
  ChineseFont(
    'song',
    '宋体',
    DownloadedFile(
      'fonts/NotoSerifSC-Regular.otf',
      'https://raw.githubusercontent.com/notofonts/noto-cjk/Serif2.003/Serif/SubsetOTF/SC/NotoSerifSC-Regular.otf',
      11625800,
    ),
  ),
  ChineseFont(
    'kai',
    '楷体',
    DownloadedFile(
      'fonts/LXGWWenKaiLite-Regular.ttf',
      'https://github.com/lxgw/LxgwWenKai-Lite/releases/download/v1.530/LXGWWenKaiLite-Regular.ttf',
      13949472,
    ),
  ),
];
