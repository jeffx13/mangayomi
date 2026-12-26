import 'package:flutter/painting.dart';
import 'package:shiori/shiori.dart' show ShioriColors;

// shiori-file: the page's themes and highlights, which the page paints with

/// As the page draws them (annotations.js).
const highlightColors = {
  'yellow': Color(0xFFFFD60A),
  'green': Color(0xFF30D158),
  'blue': Color(0xFF64B5FF),
  'pink': Color(0xFFFF6FAE),
  'purple': Color(0xFFBF8CFF),
};

/// A color scheme for the book reader's page.
class BookTheme {
  const BookTheme(this.id, this.bg, this.fg, this.link, {this.dark = false});
  final String id;
  final Color bg;
  final Color fg;
  final Color link;
  final bool dark;

  Color get faint {
    for (var alpha = 0.55; alpha < 1; alpha += 0.05) {
      final c = Color.alphaBlend(fg.withValues(alpha: alpha), bg);
      if (ShioriColors.contrast(c, bg) >= 4.5) return c;
    }
    return fg;
  }
}

Color customLinkColor(Color bg, Color fg) {
  const light = Color(0xFF64B5FF), dark = Color(0xFF1A64C8);
  final best =
      ShioriColors.contrast(light, bg) >= ShioriColors.contrast(dark, bg)
      ? light
      : dark;
  return ShioriColors.contrast(best, bg) >= 4.5 ? best : fg;
}

const bookThemes = [
  BookTheme('white', Color(0xFFFFFFFF), Color(0xFF1C1C1E), Color(0xFF1A64C8)),
  BookTheme('paper', Color(0xFFF8F1E3), Color(0xFF4F321C), Color(0xFF8A5A2B)),
  BookTheme('calm', Color(0xFFF1E5C9), Color(0xFF3B3026), Color(0xFF7A4E1D)),
  BookTheme('focus', Color(0xFFFFFCF0), Color(0xFF262626), Color(0xFF2B5D9E)),
  BookTheme(
    'quiet',
    Color(0xFF4A4A4D),
    Color(0xFFE8E8E8),
    Color(0xFF9CCAFF),
    dark: true,
  ),
  BookTheme(
    'night',
    Color(0xFF000000),
    Color(0xFFD0D0D0),
    Color(0xFF64B5FF),
    dark: true,
  ),
];
