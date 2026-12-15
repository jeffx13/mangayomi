part of 'book_reader_view.dart';

/// Read aloud for the book reader, split out of book_reader_view.dart for
/// length.
extension _ReadAloud on BookReaderState {
  /// Reads aloud from the paragraph at the top of the page, or from the next
  /// section with text when this one has none (a cover, a title page).
  Future<void> _readAloud() async {
    final index = (_at?['index'] as num?)?.toInt();
    if (index == null) return;
    final found = await firstReadable(index, _nextSection, _speechOf);
    if (!mounted) return;
    if (found == null) {
      botToast(context.l10n.book_nothing_to_read, second: 3);
      return;
    }
    final (at, html, paragraphs) = found;
    final declared = (_web ? _manga.lang : _info?.language) ?? '';
    // A source's lang may be all; a book's, und.
    final language = !const {'', 'und', 'mul', 'all'}.contains(declared)
        ? declared
        : ref.read(ttsLanguageStateProvider) ??
              guessLanguage(paragraphs.take(30).join('\n'));
    final visible = at == index
        ? await _page?.evaluateJavascript(
            source: 'globalThis.reader?.visibleText()',
          )
        : null;
    final voice = ref.read(bookReaderOptionsProvider).voice;
    if (voice.isNotEmpty) {
      await NovelTtsService.instance.setVoice(
        Map<String, String>.from(jsonDecode(voice) as Map),
      );
    }
    if (!mounted) return;
    _speechDone ??= NovelTtsService.instance.chapterDoneStream.listen(_readOn);
    _describeSpeech(at);
    _setState(() {
      _chrome = false;
      _speaking = at;
      _speechRun++;
      _speechHtml = html;
      _speechLanguage = language;
      _speechFrom = paragraphOf(
        paragraphs,
        '${visible?['text'] ?? ''}',
        before: (visible?['before'] as num?)?.toInt() ?? 0,
      );
    });
    if (at != index) unawaited(_call('goTo', [at]));
  }

  /// The text of a section to read aloud: from the EPUB, the web chapter, or
  /// the page for other books.
  Future<String?> _speechOf(int index) async {
    try {
      final epub = _epubPath;
      final href = index < (_info?.sectionHrefs.length ?? 0)
          ? _info!.sectionHrefs[index]
          : '';
      final String? html;
      if (_web) {
        html = await _sectionHtml(index);
      } else if (epub != null && href.isNotEmpty) {
        html = await readEpubEntryTextInIsolate(epub, href);
      } else {
        html =
            (await _page?.callAsyncJavaScript(
                  functionBody:
                      'return await globalThis.reader.sectionHtml(index)',
                  arguments: {'index': index},
                ))?.value
                as String?;
      }
      return html == null || html.isEmpty ? null : speakableHtml(html);
    } catch (e) {
      AppLogger.log('book reader: read aloud: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  /// Called when a section has been read to the end: marks its chapter read
  /// and moves on to the next section, unless the sleep timer or the read-on
  /// setting says to stop.
  Future<void> _readOn(bool skipped) async {
    final from = _speaking;
    if (from == null || !mounted) return;
    _readingOn = true;
    try {
      final next = _nextSection(from);
      final finished = _rowAt(from);
      if (next == null || _rowAt(next).id != finished.id) _markRead(finished);
      if (_sleep == sleepAtChapterEnd ||
          (!skipped && !ref.read(ttsReadOnStateProvider))) {
        _stopSpeech();
        return;
      }
      final found = next == null
          ? null
          : await firstReadable(next, _nextSection, _speechOf);
      // Stopped, or the sleep timer ran out, while the next section loaded.
      if (_speaking != from || !mounted) return;
      if (found == null) {
        _stopSpeech();
        return;
      }
      final (at, html, _) = found;
      _describeSpeech(at);
      _setState(() {
        _speaking = at;
        _speechHtml = html;
        _speechFrom = 0;
      });
      unawaited(_call('goTo', [at]));
    } finally {
      _readingOn = false;
    }
  }

  int? _nextSection(int from) {
    final linear = _info?.linear ?? const [];
    final count = _web ? _rows.length : linear.length;
    for (var i = from + 1; i < count; i++) {
      if (_web || linear[i]) return i;
    }
    return null;
  }

  void _stopSpeech() {
    if (_speaking == null) return;
    _sleepTimer?.cancel();
    unawaited(NovelTtsService.instance.stop());
    unawaited(_call('ttsClear'));
    if (mounted) {
      _setState(() {
        _speaking = null;
        _sleep = 0;
      });
    }
  }

  /// Stops reading in [minutes], counting down on the timer's chip.
  void _setSleep(int minutes) {
    _sleepTimer?.cancel();
    _setState(() => _sleep = minutes);
    if (minutes <= 0) return;
    final end = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      final left = end.difference(DateTime.now());
      if (left <= Duration.zero) return _stopSpeech();
      final shown = (left.inSeconds / 60).ceil();
      if (shown != _sleep) _setState(() => _sleep = shown);
    });
  }

  /// Sets the lock screen's Now Playing info: chapter, book and cover.
  void _describeSpeech(int index) {
    final manga = _manga;
    NovelTtsService.instance.describe(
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
