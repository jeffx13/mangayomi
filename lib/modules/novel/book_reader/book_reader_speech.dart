part of 'book_reader_view.dart';

/// Read aloud for the book reader, split out of book_reader_view.dart for
/// length. [ReadAloud] reads on and holds where the voice is; the reader
/// starts it and shows its place on the page.
extension _ReadAloud on BookReaderState {
  /// What the voice reads, while it is in this reader's book.
  Spoken? get _spoken {
    final now = ref.read(readAloudProvider);
    return now != null && identical(now.book.rows, _rowOfSection) ? now : null;
  }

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
    // Not on from its old place, as the lookup card closes.
    if (NovelTtsService.instance.waiting) {
      unawaited(NovelTtsService.instance.pause());
    }
    final ask = ++_speechAsk;
    final book = _spokenBook();
    final from = after.isEmpty && before.isNotEmpty ? book.after(index) : index;
    final (int, SectionText)? found;
    try {
      found = from == null
          ? null
          : await firstReadable(from, book.after, book.textOf);
    } catch (e) {
      if (mounted && ask == _speechAsk) {
        botToast(context.l10n.tts_error('$e'), second: 3);
      }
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
    unawaited(_call('ttsClear'));
    _setState(() => _chrome = false);
    unawaited(
      ref
          .read(readAloudProvider.notifier)
          .start(
            book,
            at,
            text,
            paragraph: paragraph,
            offset: offset,
            reader: _asReader,
          ),
    );
    await _keepPageTexts();
  }

  /// The book as the voice needs it. It outlives the reader, so it must not
  /// hold on to it: the closures below take what they use.
  SpokenBook _spokenBook() {
    final info = _info!;
    final rows = _rowOfSection;
    final chapters = _webTexts;
    final page = _pageTexts;
    final path = _epubPath;
    final hrefs = info.sectionHrefs;
    return SpokenBook(
      manga: _manga,
      web: _web,
      rows: rows,
      sectionIds: info.sectionIds,
      linear: info.linear,
      starts: info.starts,
      language: (_web ? _manga.lang : info.language) ?? '',
      incognito: _controller.incognitoMode,
      textOf: _web
          ? (i) => chapters.of(rows[i])
          : (i) => path == null || hrefs[i].isEmpty
                ? page.of(i)
                : _epubText(path, hrefs[i]),
    );
  }

  /// Takes the text ahead of the voice from the page, where only the page has
  /// it: iOS stops the page, and not the voice, when the phone is locked, and
  /// the page goes with the reader.
  Future<void> _keepPageTexts() async {
    final now = _spoken;
    if (now == null || _web) return;
    for (
      int? i = now.book.after(now.section);
      i != null && mounted && _spoken != null;
      i = now.book.after(i)
    ) {
      if (_epubPath != null && _info!.sectionHrefs[i].isNotEmpty) continue;
      try {
        await _pageTexts.of(i);
      } catch (_) {
        return; // asked for again when the voice gets there
      }
    }
  }

  /// Takes over from the reader that had the voice's book open before, or
  /// leaves the voice be when it is in another book.
  void _meetVoice() {
    final voice = ref.read(readAloudProvider.notifier);
    if (!voice.attach(_spokenBook(), _asReader)) {
      _voiceAway = false;
      return;
    }
    if (_voiceAway) unawaited(_call('ttsLeave'));
    _showSpoken();
    unawaited(_keepPageTexts());
  }

  /// Has the page mark the paragraph being read and the word in it, and go
  /// there, unless the reader turned away from the voice. Not while the app is
  /// hidden: iOS holds a hidden page's calls back, to run them all on return.
  void _showSpoken() {
    final now = _spoken;
    if (now == null || appIsHidden) return;
    final at = NovelTtsService.instance.spoken;
    final (from, before) = now.text.placeIn(at.paragraphIndex);
    unawaited(
      _call('ttsMark', [
        now.section,
        now.text.paragraphs[at.paragraphIndex],
        from,
        before,
        at.startOffset,
        at.endOffset,
      ]),
    );
  }
}

/// A web novel's chapters as their source gives them, the last few kept: the
/// page and the voice ask for the same ones.
class _WebTexts {
  _WebTexts(this._providers);

  /// The app's own, not the reader's ref: the voice outlives the reader.
  final ProviderContainer _providers;
  final _last = <int, Future<String>>{};

  Future<String> of(Chapter row) {
    final id = row.id!;
    if (_last[id] case final loading?) return loading;
    if (_last.length > 3) _last.remove(_last.keys.first);
    final text = _last[id] = _providers
        .read(getHtmlContentProvider(chapter: row).future)
        .then((content) => content.$1);
    // One that failed is asked for again.
    text.then(
      (_) {},
      onError: (_) {
        _last.remove(id);
      },
    );
    return text;
  }
}

/// Section texts only the reader's page can read (Kindle, FB2), kept for the
/// voice to read on once the page is gone.
class _PageTexts {
  _PageTexts(this._ask);

  Future<dynamic> Function(int section)? _ask;
  final _kept = <int, String>{};

  Future<String> of(int section) async {
    if (_kept[section] case final text?) return text;
    // Empty where there is nothing to read; no answer is a page that is gone.
    final text = await _ask?.call(section) as String?;
    if (text == null) {
      throw localizedMessage((l10n) => l10n.book_cannot_open_now);
    }
    return _kept[section] = text;
  }

  void close() => _ask = null;
}

/// The text of an EPUB's entry [href], or null. A file that can't be read
/// throws: taken for a book with nothing more to say, its chapters would all
/// be marked read.
Future<String?> _epubText(String path, String href) async {
  try {
    return await readEpubEntryTextInIsolate(path, href);
  } catch (e) {
    AppLogger.log('book reader: read aloud: $e', logLevel: LogLevel.warning);
    throw localizedMessage((l10n) => l10n.book_cannot_open_now);
  }
}
