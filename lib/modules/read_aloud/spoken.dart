import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/book_reader/section_text.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/modules/read_aloud/speech_part.dart';

/// All the voice needs of a book to read on in it with its reader closed.
class SpokenBook {
  const SpokenBook({
    required this.manga,
    required this.web,
    required this.rows,
    required this.sectionIds,
    required this.linear,
    required this.starts,
    required this.language,
    required this.incognito,
    required this.textOf,
  });

  final Manga manga;

  /// Whether it is a web novel, whose sections are its chapters.
  final bool web;

  /// The chapter each section belongs to.
  final List<Chapter> rows;
  final List<String> sectionIds;

  /// Whether each section is in the reading order (notes are not).
  final List<bool> linear;

  /// Where each section starts, as a fraction of the book, then its end.
  final List<double> starts;

  /// The language it declares: a BCP 47 tag, und, a source's all, or empty.
  final String language;

  /// Opened in incognito mode: nothing read of it is kept.
  final bool incognito;

  /// The text of a section, as HTML, or null where it has none; throws when a
  /// web chapter does not load.
  final Future<String?> Function(int section) textOf;

  /// The section after [section] in the reading order.
  int? after(int section) {
    for (var i = section + 1; i < rows.length; i++) {
      if (linear[i]) return i;
    }
    return null;
  }
}

/// What is read aloud: [section] of [book], in [language].
class Spoken {
  const Spoken(
    this.book,
    this.section,
    this.text, {
    required this.language,
    this.open = false,
  });

  final SpokenBook book;
  final int section;
  final SectionText text;
  final String language;

  /// Whether the book's reader is open, which has the voice's controls.
  final bool open;

  Chapter get row => book.rows[section];

  /// As openingPlace reads it: the section, how far into it and the book, and
  /// the text there, which the page looks for.
  Map<String, dynamic> placeAt(int paragraph, int offset) {
    final at = text.around(paragraph, offset);
    final share = at.start / text.text.length;
    final from = book.starts[section];
    return {
      'section': book.web ? '' : book.sectionIds[section],
      'at': share,
      'f': from + (book.starts[section + 1] - from) * share,
      'start': at.start,
      'before': at.before,
      'after': at.after,
    };
  }

  /// This as the voice's service takes it, to read from [paragraph]'s
  /// character [offset] on.
  SpeechPart part({int paragraph = 0, int offset = 0}) => SpeechPart(
    text.paragraphs,
    index: paragraph,
    offset: offset,
    id: this,
    scope: book.web
        ? 'chapter ${row.id}'
        : '${row.archivePath} ${book.sectionIds[section]}',
  );

  /// What there is to say of the chapter, all of it and from [paragraph]'s
  /// character [offset] on, as [speechLength] counts. Its other sections count
  /// by their share of the book, their texts not being loaded.
  (double all, double left) toSay(int paragraph, int offset) {
    final texts = text.paragraphs;
    var whole = 0, before = 0;
    for (final (i, words) in texts.indexed) {
      final length = speechLength(words);
      whole += length;
      if (i < paragraph) before += length;
      if (i == paragraph) before += speechLength(words, 0, offset);
    }
    final SpokenBook(:rows, :starts) = book;
    var (first, next) = (section, section + 1);
    // Where the contents name no chapters, each section is one.
    if (!rows.every((r) => r.id == row.id)) {
      while (first > 0 && rows[first - 1].id == row.id) {
        first--;
      }
      while (next < rows.length && rows[next].id == row.id) {
        next++;
      }
    }
    final share = starts[section + 1] - starts[section];
    final each = share > 0 ? whole / share : 0.0;
    final after = (starts[next] - starts[section + 1]) * each;
    return (
      whole + after + (starts[section] - starts[first]) * each,
      whole - before + after,
    );
  }

  Spoken copyWith({SpokenBook? book, int? section, bool? open}) => Spoken(
    book ?? this.book,
    section ?? this.section,
    text,
    language: language,
    open: open ?? this.open,
  );

  /// This as the same book opened anew has it, its chapters perhaps changed;
  /// null for another book or without the section.
  Spoken? within(SpokenBook anew) {
    final same =
        anew.manga.id == book.manga.id &&
        (anew.web || anew.rows.firstOrNull?.archivePath == row.archivePath);
    final at = !same
        ? -1
        : anew.web
        ? anew.rows.indexWhere((r) => r.id == row.id)
        : anew.sectionIds.indexOf(book.sectionIds[section]);
    return at < 0 ? null : copyWith(book: anew, section: at);
  }
}

/// The reader that has the voice's book open: what it does with a chapter the
/// voice finished, and the chapter it shows, whose place it keeps itself.
typedef OpenReader = ({
  void Function(Chapter finished) finish,
  Chapter? Function() shown,
});

/// What a reader does when the voice stops at [place] in [row] while the app is
/// away, where its page was not told.
typedef VoiceLeft = void Function(Chapter row, Map<String, dynamic> place);
