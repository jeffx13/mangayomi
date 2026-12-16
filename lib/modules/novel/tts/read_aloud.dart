import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/section_text.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/sentences.dart';
import 'package:mangayomi/modules/novel/utils/chapter_finished.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'read_aloud.g.dart';

/// The sleep timer value for stopping at the end of the chapter; other
/// values are minutes, and 0 is off.
const sleepAtChapterEnd = -1;

/// Whether the app is off the screen, where iOS holds a web page's calls back.
bool get appIsHidden => switch (WidgetsBinding.instance.lifecycleState) {
  AppLifecycleState.paused ||
  AppLifecycleState.hidden ||
  AppLifecycleState.detached => true,
  _ => false,
};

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
    this.sleep = 0,
    this.open = false,
  });

  final SpokenBook book;
  final int section;
  final SectionText text;
  final String language;

  /// Minutes until the voice stops, 0 or [sleepAtChapterEnd].
  final int sleep;

  /// Whether the book's reader is open, which has the voice's controls.
  final bool open;

  Chapter get row => book.rows[section];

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

  Spoken copyWith({SpokenBook? book, int? section, int? sleep, bool? open}) =>
      Spoken(
        book ?? this.book,
        section ?? this.section,
        text,
        language: language,
        sleep: sleep ?? this.sleep,
        open: open ?? this.open,
      );

  /// This as [anew] has it: the same book opened by another reader, whose
  /// chapters may have changed. Null when it is another book, or without it.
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

/// Read aloud, from the reader that starts it to the end of the book. With the
/// reader closed or the phone locked the voice reads on, and this keeps the
/// place, the history and the time that the reader otherwise would.
@Riverpod(keepAlive: true)
class ReadAloud extends _$ReadAloud {
  static NovelTtsService get _tts => NovelTtsService.instance;

  OpenReader? _reader;

  /// Chapters the voice finished, whose place stays at their start.
  final _finished = <int>{};
  Timer? _sleepTimer;
  ProviderSubscription<BookReaderOptions>? _options;
  bool _fellBack = false; // and has said so
  final _listened = Stopwatch(); // while no reader on the screen counts it
  final _sinceKept = Stopwatch()..start();

  @override
  Spoken? build() {
    final tts = _tts..addListener(_follow);
    final lifecycle = AppLifecycleListener(onStateChange: (_) => _count());
    final events = [
      tts.paragraphIndexStream.listen((_) => _moved()),
      tts.wordProgressStream.listen((_) => _moved()),
      tts.errorStream.listen((message) {
        botToast(localizedMessage((l10n) => l10n.tts_error(message)));
      }),
      tts.fallbackStream.listen((message) {
        if (_fellBack) return;
        _fellBack = true;
        botToast(localizedMessage((l10n) => l10n.tts_azure_fallback(message)));
      }),
    ];
    ref.onDispose(() {
      tts.removeListener(_follow);
      lifecycle.dispose();
      _sleepTimer?.cancel();
      for (final e in events) {
        unawaited(e.cancel());
      }
    });
    return null;
  }

  /// Reads [book] aloud from its [section], whose text is [text], at the
  /// character [offset] of [paragraph]. [reader] is told each chapter the
  /// voice finishes, until [detach].
  Future<void> start(
    SpokenBook book,
    int section,
    SectionText text, {
    required int paragraph,
    required int offset,
    required OpenReader reader,
  }) {
    keepPlace(); // in what was read until now
    final was = state;
    if (was != null) _record(was.row);
    final sleep = was?.within(book)?.sleep ?? 0;
    if (sleep == 0) _sleepTimer?.cancel();
    _reader = reader;
    _finished.clear();
    _fellBack = false;
    _options ??= ref.listen(
      bookReaderOptionsProvider,
      fireImmediately: true,
      (_, o) => _tts
        ..setVoices(o.voices)
        ..setRules(o.speechRules),
    );
    final language =
        // A source's lang may be all; a book's, und.
        !const {'', 'und', 'mul', 'all'}.contains(book.language)
        ? book.language
        : ref.read(ttsLanguageStateProvider) ??
              guessLanguage(text.paragraphs.take(30).join('\n'));
    final next = Spoken(
      book,
      section,
      text,
      language: language,
      sleep: sleep,
      open: true,
    );
    _enter(next);
    _tts
      ..onEnd = _readOn
      ..setLanguage(language)
      ..setSpeed(ref.read(ttsSpeechRateStateProvider))
      ..setPitch(ref.read(ttsPitchStateProvider));
    return _tts.start(
      next.part(
        paragraph: paragraph,
        offset: wordStartAt(text.paragraphs[paragraph], offset),
      ),
    );
  }

  /// Has [reader], which opened [book], told of the chapters the voice
  /// finishes in it. False when the voice is not in this book.
  bool attach(SpokenBook book, OpenReader reader) {
    final here = state?.within(book);
    if (here == null) return false;
    state = here.copyWith(open: true);
    _reader = reader;
    _count();
    return true;
  }

  /// [reader] closed; the voice reads on.
  void detach(OpenReader reader) {
    if (_reader != reader) return;
    _reader = null;
    _count();
    // Later: a widget being disposed of may not have others drawn again.
    scheduleMicrotask(() {
      if (_reader == null) state = state?.copyWith(open: false);
    });
  }

  /// Stops reading after [minutes] more of it, counting down while the voice
  /// reads.
  void setSleep(int minutes) {
    _sleepTimer?.cancel();
    state = state?.copyWith(sleep: minutes);
    if (minutes <= 0) return;
    const step = Duration(seconds: 10);
    var left = Duration(minutes: minutes);
    _sleepTimer = Timer.periodic(step, (_) {
      if (_tts.state != TtsState.playing) return;
      left -= step;
      if (left <= Duration.zero) {
        unawaited(_tts.stop());
        return;
      }
      final shown = (left.inSeconds / 60).ceil();
      if (shown != state?.sleep) state = state?.copyWith(sleep: shown);
    });
  }

  void _enter(Spoken next) {
    final was = state;
    state = next;
    if (!_watched && next.row.id != was?.row.id) {
      _record(next.row, always: true);
    }
    _describe(next);
    unawaited(_readyNext(next));
  }

  /// Fetches the text to be read after [now], so the voice does not wait for
  /// it, and lets a cloud voice make the start of it.
  Future<void> _readyNext(Spoken now) async {
    final Spoken(:book, :section, :language) = now;
    final next = book.after(section);
    try {
      final found = next == null
          ? null
          : await firstReadable(next, book.after, book.textOf);
      if (!identical(state?.text, now.text)) return;
      _tts.ahead = found == null
          ? null
          : Spoken(book, found.$1, found.$2, language: language).part();
    } catch (_) {
      // Asked for again at the end of this one.
    }
  }

  /// Follows the voice into another text, or out when it stops.
  void _follow() {
    final now = state;
    if (_tts.part?.id case final Spoken part) {
      if (!identical(part.text, now?.text)) {
        _enter(part.copyWith(sleep: now?.sleep, open: now?.open));
      }
    } else if (now != null) {
      keepPlace();
      _record(now.row);
      _sleepTimer?.cancel();
      _options?.close();
      _options = null;
      state = null;
      if (_reader == null) unawaited(PendingDownloadDeletions.flush());
    }
    _count();
    if (_tts.state == TtsState.paused) keepPlace();
  }

  /// What the voice goes on to at the end of a section; null stops it. Marks
  /// the chapter read when no more of it can be read aloud; there the sleep
  /// timer and the read-on setting may stop the voice, but not after ⏭, which
  /// asks for the next chapter.
  Future<SpeechPart?> _readOn(bool skipped) async {
    final now = state;
    if (now == null) return null;
    final Spoken(:book, row: chapter) = now;
    final stops =
        !skipped &&
        (now.sleep == sleepAtChapterEnd || !ref.read(ttsReadOnStateProvider));
    int? inChapter(int section) => switch (book.after(section)) {
      final next? when book.rows[next].id == chapter.id => next,
      _ => null,
    };
    SpeechPart part(int section, SectionText text) {
      final next = Spoken(book, section, text, language: now.language);
      // A reader opened meanwhile has the book anew.
      return (next.within(state?.book ?? book) ?? next).part();
    }

    var end = now.section;
    if (inChapter(end) case final next?) {
      if (await firstReadable(next, inChapter, book.textOf)
          case (final at, final text)?) {
        // A book whose contents name no chapters: each section is one.
        final sections = stops && book.rows.every((r) => r.id == chapter.id);
        return sections ? null : part(at, text);
      }
    }
    for (int? i = end; i != null; i = inChapter(i)) {
      end = i;
    }
    if (!identical(state?.text, now.text)) return null; // stopped meanwhile
    _finish(book, chapter);
    final next = book.after(end);
    if (stops || next == null) return null;
    final found = await firstReadable(next, book.after, book.textOf);
    if (!identical(state?.text, now.text)) return null;
    // Chapters passed over, with nothing to read aloud.
    final at = found?.$1;
    final ahead = at == null ? null : book.rows[at].id;
    for (int? i = next; i != null && i != at; i = book.after(i)) {
      if (book.rows[i].id != ahead) _finish(book, book.rows[i]);
    }
    return found == null ? null : part(found.$1, found.$2);
  }

  void _finish(SpokenBook book, Chapter row) {
    if (row.id case final id?) _finished.add(id);
    if (_reader case final reader?) return reader.finish(row);
    if (!book.incognito) finishChapter(ref, row, web: book.web);
  }

  /// Whether the book's reader is on the screen.
  bool get _watched => _reader != null && !appIsHidden;

  void _moved() {
    if (_sinceKept.elapsed > const Duration(seconds: 10)) keepPlace();
  }

  /// Saves the voice's place on its chapter, unless that is the one the reader
  /// on the screen shows.
  void keepPlace() {
    final now = state;
    final place = this.place;
    if (now == null || place == null) return;
    if (_watched && _reader!.shown()?.id == now.row.id) return;
    if (now.book.incognito || _finished.contains(now.row.id)) return;
    _sinceKept.reset();
    final own = now.book.web || now.book.sectionIds[now.section] == now.row.url;
    writeChapter(now.row, (c) {
      c.position = jsonEncode(place);
      if (own && c.isRead != true) c.lastPageRead = '${place['at']}';
    });
  }

  /// Where the voice is, as a chapter's saved position, which openingPlace
  /// reads: the section, how far into it and into the book, and the text
  /// there, which the page looks for.
  Map<String, dynamic>? get place {
    final now = state;
    if (now == null) return null;
    final Spoken(:book, :section, :text) = now;
    final at = text.around(_tts.currentIndex, _tts.position);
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

  /// Counts the time listened to with no reader on the screen.
  void _count() {
    if (_tts.state == TtsState.playing && !_watched) {
      _listened.start();
    } else if (_listened.isRunning) {
      _listened.stop();
      if (state case final now?) _record(now.row);
    }
  }

  /// Adds the time listened to to the title's history, with the chapter;
  /// [always] writes the chapter even with no time to add.
  void _record(Chapter row, {bool always = false}) {
    final seconds = _listened.elapsed.inSeconds;
    if (seconds == 0 && !always) return;
    _listened.reset(); // running or not, it stays so
    if (state?.book.incognito ?? false) return;
    unawaited(
      ref
          .read(novelReaderControllerProvider(chapter: row).notifier)
          .setHistoryUpdate(elapsedSeconds: seconds, of: row),
    );
  }

  /// Sets the lock screen's Now Playing info: chapter, book and cover.
  void _describe(Spoken now) {
    final manga = now.book.manga;
    _tts.describe(
      title: now.row.name ?? '',
      artist: manga.name,
      artworkKey: 'title-${manga.id}',
      artwork: () => NowPlaying.coverOf(
        manga,
        headers: !now.book.web
            ? null
            : ref.read(
                headersProvider(
                  source: manga.source!,
                  lang: manga.lang!,
                  sourceId: manga.sourceId,
                ),
              ),
      ),
    );
  }
}
