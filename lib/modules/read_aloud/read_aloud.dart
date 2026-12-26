import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/section_text.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/modules/read_aloud/spoken.dart';
import 'package:mangayomi/modules/novel_reader/utils/chapter_finished.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:mangayomi/modules/read_aloud/spoken.dart';

part 'read_aloud.g.dart';

/// Whether the app is off the screen, where iOS holds a web page's calls back.
bool get appIsHidden => switch (WidgetsBinding.instance.lifecycleState) {
  AppLifecycleState.paused ||
  AppLifecycleState.hidden ||
  AppLifecycleState.detached => true,
  _ => false,
};

/// Read aloud from the reader that starts it: with that closed or the phone
/// locked, this keeps the place, history and time in its stead.
@Riverpod(keepAlive: true)
class ReadAloud extends _$ReadAloud {
  static NovelTtsService get _tts => NovelTtsService.instance;

  OpenReader? _reader;
  VoiceLeft? _left;

  /// Chapters the voice finished, whose place stays at their start.
  final _finished = <int>{};

  /// Counts while the voice reads.
  final sleeper = SleepTimer();

  /// Where the voice was as the timer was last set.
  HeardPlace? _setAt;

  /// When it stops, as the lock screen has it.
  DateTime? _saidStop;

  HeardPlace? stoppedAt;
  ProviderSubscription<BookReaderOptions>? _options;
  ProviderSubscription<int>? _skip;
  bool _fellBack = false; // and has said so
  final _listened = Stopwatch(); // while no reader on the screen counts it
  final _sinceKept = Stopwatch()..start();

  @override
  Spoken? build() {
    final tts = _tts..addListener(_follow);
    sleeper
      ..attach(
        this,
        plays: () => _tts.state == TtsState.playing,
        asleep: _fellAsleep,
      )
      ..addListener(_sayStop);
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
      sleeper
        ..removeListener(_sayStop)
        ..detach(this);
      for (final e in events) {
        unawaited(e.cancel());
      }
    });
    return null;
  }

  /// [reader] is told each chapter finished, and [left] where it stopped
  /// unseen, until [detach].
  Future<void> start(
    SpokenBook book,
    int section,
    SectionText text, {
    required int paragraph,
    required int offset,
    required OpenReader reader,
    VoiceLeft? left,
  }) {
    keepPlace(); // in what was read until now
    final was = state;
    if (was != null) _record(was.row);
    if (sleeper.value != null && was?.within(book) == null) sleeper.set(null);
    _reader = reader;
    _left = left;
    _finished.clear();
    _fellBack = false;
    _options ??= ref.listen(
      bookReaderOptionsProvider,
      fireImmediately: true,
      (_, o) => _tts
        ..setVoices(o.voices, o.dialogueVoices)
        ..setRules(o.speechRules),
    );
    _skip ??= ref.listen(
      defaultDoubleTapToSkipLengthStateProvider,
      fireImmediately: true,
      (_, seconds) => _tts.setSkipAmount(Duration(seconds: seconds)),
    );
    final language =
        // A source's lang may be all; a book's, und.
        !const {'', 'und', 'mul', 'all'}.contains(book.language)
        ? book.language
        : ref.read(ttsLanguageStateProvider) ??
              guessLanguage(text.paragraphs.take(30).join('\n'));
    final next = Spoken(book, section, text, language: language, open: true);
    _enter(next);
    _tts
      ..onEnd = _readOn
      ..setLanguage(language)
      ..setSpeed(ref.read(ttsSpeechRateStateProvider))
      ..setPitch(ref.read(ttsPitchStateProvider));
    final started = _tts.start(
      next.part(
        paragraph: paragraph,
        offset: wordStartAt(text.paragraphs[paragraph], offset),
      ),
    );
    _remember();
    return started;
  }

  Chapter? get row => state?.row;

  HeardPlace? get _heard {
    final now = state;
    final place = this.place;
    final id = now?.row.id;
    return now == null || now.book.incognito || place == null || id == null
        ? null
        : (chapterId: id, place: place);
  }

  ListeningMemoryNotifier get _memory =>
      ref.read(listeningMemoryProvider.notifier);

  /// Keeps where the voice is for the next start of the app.
  void _remember() {
    if (_heard case final at?) _memory.keepLast(at);
  }

  /// Has [reader], which opened [book], told of the chapters the voice
  /// finishes in it. False when the voice is not in this book.
  bool attach(SpokenBook book, OpenReader reader, {VoiceLeft? left}) {
    final here = state?.within(book);
    if (here == null) return false;
    state = here.copyWith(open: true);
    _reader = reader;
    _left = left;
    _count();
    return true;
  }

  /// [reader] closed; the voice reads on.
  void detach(OpenReader reader) {
    if (_reader != reader) return;
    _reader = null;
    _left = null;
    _count();
    // Later: a widget being disposed of may not have others drawn again.
    scheduleMicrotask(() {
      if (ref.mounted && _reader == null) {
        state = state?.copyWith(open: false);
      }
    });
  }

  /// Has the voice pause after [sleep] more of it.
  void setSleep(Sleep? sleep) {
    sleeper.set(sleep);
    if (sleep == null) return;
    _followSleep();
    _setAt = _heard;
    _memory.keepSlept(null); // a new night
  }

  /// The ends there are to wait for: that of the chapter.
  List<SleepStop> sleepStops() {
    final now = state;
    if (now == null) return const [];
    final (length, left) = _chapterLasts(now);
    return [
      localizedMessage(
        (l10n) => (
          end: SleepEnd.chapter,
          name: l10n.sleep_this_chapter,
          said: l10n.n_chapters(1),
          place: null,
          length: length,
          left: left,
        ),
      ),
    ];
  }

  /// How long the voice takes over the chapter, all of it and what is left.
  (Duration, Duration) _chapterLasts(Spoken now) {
    final (all, left) = now.toSay(_tts.currentIndex, _tts.position);
    Duration lasts(double length) =>
        Duration(seconds: (length / _tts.pace).ceil());
    return (lasts(all), lasts(left));
  }

  /// Keeps how far off the chapter's end is, where that is waited for.
  void _followSleep() {
    final now = state;
    if (now == null || !sleeper.atAnEnd) return;
    final (length, left) = _chapterLasts(now);
    sleeper.follow(length: length, left: left);
  }

  /// The timer ran out: pauses, and keeps where it was set.
  void _fellAsleep() {
    unawaited(_tts.pause());
    _memory.keepSlept(_setAt);
  }

  /// The lock screen says when the timer stops the voice; paused, that moves
  /// on.
  void _sayStop() {
    final now = state;
    if (now != null && _stopsAt != _saidStop) _describe(now);
  }

  DateTime? get _stopsAt =>
      _tts.state == TtsState.playing ? sleeper.stopsAt : null;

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
      // A web novel's chapters heard are kept like those read.
      if (book.web && !book.incognito) {
        for (final i in [section, ?found?.$1]) {
          await ChapterCache().keepText(book.rows[i], (await book.textOf(i))!);
        }
      }
    } catch (_) {
      // Asked for again at the end of this one.
    }
  }

  /// Follows the voice into another text, or out when it stops.
  void _follow() {
    final now = state;
    if (_tts.part?.id case final Spoken part) {
      if (!identical(part.text, now?.text)) {
        _enter(part.copyWith(open: now?.open));
        _remember();
      }
    } else if (now != null) {
      stoppedAt = _heard;
      keepPlace();
      _memory.forget(now.row.id!); // stopped, so no bar at the next start
      // A reader off the screen was not told where the voice went.
      if (_left case final left? when appIsHidden) {
        if (place case final place?) left(now.row, place);
      }
      _record(now.row);
      sleeper.set(null);
      _options?.close();
      _options = null;
      _skip?.close();
      _skip = null;
      state = null;
      if (_reader == null) unawaited(PendingDownloadDeletions.flush());
    }
    _count();
    if (_tts.state == TtsState.paused) keepPlace();
    if (_tts.state == TtsState.playing) _sleepAgain();
    _sayStop();
  }

  void _sleepAgain() {
    final sleep = sleeper.again();
    if (sleep == null) return;
    setSleep(sleep);
    botToast(
      localizedMessage(
        (l10n) => l10n.sleep_timer_again(
          sleep.end == null
              ? listeningTime(l10n, sleep.length!)
              : l10n.n_chapters(1),
        ),
      ),
    );
  }

  /// Null stops. Marks a chapter read once no more of it can be read; there
  /// read-on off stops and the chapter-end timer pauses, but not after ⏭.
  Future<SpeechPart?> _readOn(bool skipped) async {
    final now = state;
    if (now == null) return null;
    final Spoken(:book, row: chapter) = now;
    final sleeps = !skipped && sleeper.atAnEnd;
    final stops = !skipped && !sleeps && !ref.read(ttsReadOnStateProvider);
    int? inChapter(int section) => switch (book.after(section)) {
      final next? when book.rows[next].id == chapter.id => next,
      _ => null,
    };
    SpeechPart part(int section, SectionText text) {
      final next = Spoken(book, section, text, language: now.language);
      // A reader opened meanwhile has the book anew.
      return (next.within(state?.book ?? book) ?? next).part();
    }

    // Paused at the start of the next one, with the timer done.
    SpeechPart asleep(SpeechPart next) {
      sleeper.fallAsleep();
      return next;
    }

    var end = now.section;
    if (inChapter(end) case final next?) {
      if (await firstReadable(next, inChapter, book.textOf)
          case (final at, final text)?) {
        // A book whose contents name no chapters: each section is one.
        final sections =
            (stops || sleeps) && book.rows.every((r) => r.id == chapter.id);
        if (!sections) return part(at, text);
        return sleeps ? asleep(part(at, text)) : null;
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
    if (found == null) return null;
    final following = part(found.$1, found.$2);
    return sleeps ? asleep(following) : following;
  }

  void _finish(SpokenBook book, Chapter row) {
    if (row.id case final id?) _finished.add(id);
    if (_reader case final reader?) return reader.finish(row);
    if (!book.incognito) finishChapter(ref, row, web: book.web);
  }

  bool get _watched => _reader != null && !appIsHidden;

  void _moved() {
    _followSleep();
    if (_sinceKept.elapsed > const Duration(seconds: 10)) keepPlace();
  }

  /// Saves the voice's place on its chapter, unless that is the one the reader
  /// on the screen shows.
  void keepPlace() {
    final now = state;
    final place = this.place;
    if (now == null || place == null) return;
    _remember();
    if (_watched && _reader!.shown()?.id == now.row.id) return;
    if (now.book.incognito || _finished.contains(now.row.id)) return;
    _sinceKept.reset();
    final own = now.book.web || now.book.sectionIds[now.section] == now.row.url;
    final later = own
        ? null
        : fractionInLaterFile(
            now.row,
            section: now.section,
            at: place['f'] as double,
            rows: now.book.rows,
            sectionIds: now.book.sectionIds,
            starts: now.book.starts,
          );
    writeChapter(now.row, (c) {
      c.position = jsonEncode(place);
      if (own) keepFraction(c, place['at'] as double);
      if (later != null && c.isRead == true) keepFraction(c, later);
    });
  }

  /// Where the voice is, as a chapter's saved position.
  Map<String, dynamic>? get place =>
      state?.placeAt(_tts.currentIndex, _tts.position);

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

  void _describe(Spoken now) {
    final manga = now.book.manga;
    _saidStop = _stopsAt;
    _tts.lockScreen.describe(
      title: now.row.name ?? '',
      artist: withStop(manga.name, _saidStop),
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
