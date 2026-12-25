import 'package:google_fonts/google_fonts.dart';

class NovelReaderFontOption {
  final String label;
  final String? key;
  const NovelReaderFontOption(this.label, this.key);
}

const novelReaderFontOptions = [
  NovelReaderFontOption('Default', null),
  NovelReaderFontOption('OpenDyslexic', 'OpenDyslexic'),
  NovelReaderFontOption('Lexend', 'Lexend'),
  NovelReaderFontOption('Atkinson Hyperlegible', 'AtkinsonHyperlegible'),
];

String? resolveNovelFontFamily(String? key) {
  switch (key) {
    case 'OpenDyslexic':
      return 'OpenDyslexic';
    case 'Lexend':
      return GoogleFonts.lexend().fontFamily;
    case 'AtkinsonHyperlegible':
      return GoogleFonts.atkinsonHyperlegible().fontFamily;
    default:
      return null;
  }
}
