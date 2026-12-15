part of 'book_reader_view.dart';

/// Read aloud for the book reader, split out of book_reader_view.dart for
/// length. [NovelTtsService] holds what is read and where; the reader starts
/// it, hands it the next section and shows its place on the page.
extension _ReadAloud on BookReaderState {
  static final _tts = NovelTtsService.instance;

  /// Reads aloud from the top of the page.
  Future<void> _readAloud() async {
    final at = await _askPage('textAt');
    final index = (at?['index'] as num?)?.toInt() ?? -1;
    await _readFrom(
      index >= 0 ? index : (_at?['index'] as num?)?.toInt(),
      '${at?['before'] ?? ''}',
      '${at?['after'] ?? ''}',
    );
  }

  /// Reads aloud from the word at the place in section [index] with [before]
  /// before it and [after] after it; from the next section with text when this
  /// one has none left (a cover, a last page of pictures).
  Future<void> _readFrom(int? index, String before, String after) async {
    if (index == null) return;
    final ask = ++_speechAsk;
    final from = after.isEmpty && before.isNotEmpty
        ? _nextSection(index)
        : index;
    final (int, SectionText)? found;
    try {
      found = from == null
          ? null
          : await firstReadable(from, _nextSection, _speechOf);
    } catch (e) {
      if (mounted && ask == _speechAsk) _speechFailed('$e');
      return;
    }
    if (!mounted || ask != _speechAsk) return;
    if (found == null) {
      botToast(context.l10n.book_nothing_to_read, second: 3);
      return;
    }
    final (at, text) = found;
    final (index: paragraph, :offset) = at == index
        ? text.placeOf(before, after)
        : (index: 0, offset: 0);
    final declared = (_web ? _manga.lang : _info?.language) ?? '';
    _speechLanguage =
        // A source's lang may be all; a book's, und.
        !const {'', 'und', 'mul', 'all'}.contains(declared)
        ? declared
        : ref.read(ttsLanguageStateProvider) ??
              guessLanguage(text.paragraphs.take(30).join('\n'));
    _listenToSpeech();
    unawaited(_call('ttsClear'));
    _tts
      ..onEnd = _readOn
      ..setLanguage(_speechLanguage)
      ..setSpeed(ref.read(ttsSpeechRateStateProvider))
      ..setPitch(ref.read(ttsPitchStateProvider));
    _speechOptions(ref.read(bookReaderOptionsProvider));
    _setState(() => _chrome = false);
    await _tts.start(
      SpeechPart(
        text.paragraphs,
        index: paragraph,
        offset: wordStartAt(text.paragraphs[paragraph], offset),
        id: (at, text),
      ),
    );
    await _keepPageText(at);
  }

  void _speechFailed(String message) =>
      botToast(context.l10n.tts_error(message), second: 3);

  void _speechOptions(BookReaderOptions o) => _tts
    ..setVoices(o.voices)
    ..setRules(o.speechRules);

  void _listenToSpeech() {
    if (_speechEvents.isNotEmpty) return;
    _tts.addListener(_onSpeech);
    _speechEvents.addAll([
      _tts.paragraphIndexStream.listen((i) => _markSpoken(i)),
      _tts.wordProgressStream.listen(
        (w) => _markSpoken(w.paragraphIndex, w.startOffset, w.endOffset),
      ),
      _tts.errorStream.listen((message) {
        if (mounted) _speechFailed(message);
      }),
    ]);
  }

  /// Leaves the voice, when the reader closes.
  void _leaveSpeech() {
    _sleepTimer?.cancel();
    if (_speechEvents.isEmpty) return;
    _tts
      ..removeListener(_onSpeech)
      ..onEnd = null;
    for (final s in _speechEvents) {
      unawaited(s.cancel());
    }
    if (_speaking != null) unawaited(_tts.stop());
  }

  /// Follows the voice into another text, or out when it stops.
  void _onSpeech() {
    if (!mounted) return;
    final (section, text) = switch (_tts.part?.id) {
      (final int section, final SectionText text) => (section, text),
      _ => (null, null),
    };
    if (identical(text, _speechText)) return;
    _spokenAt = null;
    _setState(() {
      _speaking = section;
      _speechText = text;
      if (section == null) _sleep = 0;
    });
    if (section == null) {
      _sleepTimer?.cancel();
      unawaited(_call('ttsClear'));
      return;
    }
    _describeSpeech(section);
    // The next chapter, so the voice does not wait for it.
    if (_web) {
      if (_nextSection(section) case final next?) _webText(next).ignore();
    }
  }

  bool get _hidden => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.paused ||
    AppLifecycleState.hidden ||
    AppLifecycleState.detached => true,
    _ => false,
  };

  void _markSpoken(int paragraph, [int start = -1, int end = -1]) {
    if (paragraph >= (_speechText?.paragraphs.length ?? 0)) return;
    _spokenAt = (paragraph, start, end);
    _showSpoken();
  }

  /// Has the page mark the paragraph being read and the word in it, and go
  /// there, unless the reader turned away from the voice. Not while the app is
  /// hidden: iOS holds a hidden page's calls back, to run them all on return.
  void _showSpoken() {
    final text = _speechText;
    final at = _spokenAt;
    if (text == null || at == null || _hidden) return;
    final (paragraph, start, end) = at;
    final (from, before) = text.placeIn(paragraph);
    unawaited(
      _call('ttsMark', [
        _speaking,
        text.paragraphs[paragraph],
        from,
        before,
        start,
        end,
      ]),
    );
  }

  /// The EPUB's entry that holds section [index], or null where only the page
  /// can read the book.
  String? _hrefOf(int index) {
    final hrefs = _info?.sectionHrefs ?? const [];
    final href = _epubPath != null && index < hrefs.length ? hrefs[index] : '';
    return href.isEmpty ? null : href;
  }

  /// The text of a section to read aloud: from the web chapter, the EPUB, or
  /// the page for other books. Throws when it can't be had: taken for a book
  /// with nothing more to say, its chapters would all be marked read.
  Future<String?> _speechOf(int index) async {
    if (_web) return _webText(index);
    final unreadable = localizedMessage((l10n) => l10n.book_cannot_open_now);
    final href = _hrefOf(index);
    if (href == null) {
      final html = _pageText[index] ?? await _askPage('sectionHtml', [index]);
      return html as String? ?? (throw unreadable);
    }
    try {
      return await readEpubEntryTextInIsolate(_epubPath!, href);
    } catch (e) {
      AppLogger.log('book reader: read aloud: $e', logLevel: LogLevel.warning);
      throw unreadable;
    }
  }

  /// Takes the text after section [from] from the page, where only the page
  /// has it: iOS stops the page, and not the voice, when the phone is locked.
  Future<void> _keepPageText(int from) async {
    if (_web) return;
    for (
      int? i = _nextSection(from);
      i != null && mounted && _speaking != null;
      i = _nextSection(i)
    ) {
      if (_hrefOf(i) != null || _pageText.containsKey(i)) continue;
      final html = await _askPage('sectionHtml', [i]);
      if (html is String) _pageText[i] = html;
    }
  }

  /// What the voice goes on to at the end of a section; null stops it. Marks
  /// the chapter read when it ended, where the sleep timer and the read-on
  /// setting may stop the voice, but not after ⏭, which asks for the next.
  Future<SpeechPart?> _readOn(bool skipped) async {
    final from = _speaking;
    if (from == null || !mounted) return null;
    final next = _nextSection(from);
    final finished = _rowAt(from);
    final ended =
        next == null ||
        _rowAt(next).id != finished.id ||
        // A book whose contents name no chapters: each section is one.
        _rows.length == 1;
    if (ended) {
      if (next == null || _rowAt(next).id != finished.id) _markRead(finished);
      if (!skipped &&
          (_sleep == sleepAtChapterEnd || !ref.read(ttsReadOnStateProvider))) {
        return null;
      }
    }
    final found = next == null
        ? null
        : await firstReadable(next, _nextSection, _speechOf);
    if (found == null) return null;
    final (at, text) = found;
    // Chapters passed over, with nothing to read aloud.
    for (int? i = next; i != null && i < at; i = _nextSection(i)) {
      final row = _rowAt(i);
      if (row.id != finished.id && row.id != _rowAt(at).id) _markRead(row);
    }
    return SpeechPart(text.paragraphs, id: (at, text));
  }

  int? _nextSection(int from) {
    final linear = _info?.linear ?? const [];
    final count = _web ? _rows.length : linear.length;
    for (var i = from + 1; i < count; i++) {
      if (_web || linear[i]) return i;
    }
    return null;
  }

  /// Stops reading in [minutes], counting down on the timer's button.
  void _setSleep(int minutes) {
    _sleepTimer?.cancel();
    _setState(() => _sleep = minutes);
    if (minutes <= 0) return;
    final end = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      final left = end.difference(DateTime.now());
      if (left <= Duration.zero) {
        unawaited(_tts.stop());
        return;
      }
      final shown = (left.inSeconds / 60).ceil();
      if (shown != _sleep && mounted) _setState(() => _sleep = shown);
    });
  }

  /// Sets the lock screen's Now Playing info: chapter, book and cover.
  void _describeSpeech(int index) {
    final manga = _manga;
    _tts.describe(
      title: _rowAt(index).name ?? '',
      artist: manga.name,
      artworkKey: 'title-${manga.id}',
      artwork: () => NowPlaying.coverOf(
        manga,
        headers: _web && mounted
            ? ref.read(
                headersProvider(
                  source: manga.source!,
                  lang: manga.lang!,
                  sourceId: manga.sourceId,
                ),
              )
            : null,
      ),
    );
  }
}
