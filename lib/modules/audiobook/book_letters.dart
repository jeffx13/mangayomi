import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_fonts.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/own_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The letters chosen for books, for text the app draws itself: a font's
/// family and what stands in for letters it lacks.
typedef BookFamily = ({String? family, List<String> fallback});

const _serif = ['Georgia', 'Times New Roman', 'Noto Serif'];

/// Fonts the reader's page has as files of its own, which are not the app's.
const _ofThePage = {
  'Literata': ['literata-latin-wght', 'literata-latin-ext-wght'],
  'Lexend': ['lexend-latin-wght', 'lexend-latin-ext-wght'],
  'Atkinson Hyperlegible': [
    'atkinson-hyperlegible-latin-400',
    'atkinson-hyperlegible-latin-ext-400',
  ],
};

Future<String?> _loaded(String family, Future<ByteData> Function() read) async {
  try {
    await (FontLoader(family)..addFont(read())).load();
    return family;
  } catch (_) {
    // A format only the page reads.
    return null;
  }
}

/// [font] is what the options hold: an id of [chineseFonts] or one's own for
/// [chinese] text, else a CSS list of [bookFonts] or one's own.
Future<BookFamily> _family(String font, {required bool chinese}) async {
  final present = OwnFonts.present(font);
  if (OwnFonts.fileOf(present) case final file?) {
    return (family: await OwnFonts.family(file), fallback: _serif);
  }
  if (chinese) {
    final chosen = chineseFonts.where((f) => f.id == present).firstOrNull;
    if (chosen?.file case final download?) {
      final file = await download.file;
      final family = await file.exists()
          ? await _loaded(
              'book-${chosen!.id}',
              () async => ByteData.sublistView(await file.readAsBytes()),
            )
          : null;
      return (family: family, fallback: const <String>[]);
    }
    return (
      family: present == 'heiti' ? 'PingFang SC' : null,
      fallback: const <String>[],
    );
  }
  final name = BookFont('', present).family;
  if (_ofThePage[name] case final files?) {
    final [latin, extended] = [
      for (final file in files)
        await _loaded(
          'book-$file',
          () => rootBundle.load('assets/reader/fonts/$file-normal.woff2'),
        ),
    ];
    return (family: latin, fallback: [?extended, ..._serif]);
  }
  return switch (name) {
    'system-ui' => (family: null, fallback: const <String>[]),
    'ui-serif' => (family: null, fallback: _serif),
    _ => (family: name, fallback: _serif),
  };
}

final _bookFamilyProvider = FutureProvider.family<BookFamily, (String, bool)>(
  (ref, asked) => _family(asked.$1, chinese: asked.$2),
);

/// The style of a book's text on a dark page, at [size] before the book's own
/// size is taken.
TextStyle bookLetters(
  WidgetRef ref, {
  required bool chinese,
  double size = 21,
}) {
  final o = ref.watch(bookReaderOptionsProvider);
  final font = chinese ? o.fontZh : o.font;
  // Until it is read, and for a book's own letters, a serif.
  final (:family, :fallback) =
      ref.watch(_bookFamilyProvider((font, chinese))).value ??
      (family: null, fallback: _serif);
  final scaled = size * o.fontSize / 100;
  return TextStyle(
    fontFamily: family ?? (fallback.isEmpty ? null : fallback.first),
    fontFamilyFallback: fallback,
    fontSize: scaled,
    height: o.lineHeight > 0 ? o.lineHeight : 1.35,
    letterSpacing: o.letterSpacing * scaled,
    wordSpacing: o.wordSpacing * scaled,
    fontWeight: o.bold ? FontWeight.w600 : FontWeight.w400,
    color: Colors.white,
  );
}
