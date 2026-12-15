part of 'book_reader_view.dart';

/// The bars over the page, the status line, the search bar and the marks on
/// the page, split out of book_reader_view.dart for length.
extension _Chrome on BookReaderState {
  /// The bottom bar's height above the safe area, and a little more; its
  /// scrubber label grows with the system text size.
  double _barHeight() =>
      84 +
      MediaQuery.textScalerOf(context)
              .scale(context.shiori.text.meta.fontSize ?? 12) *
          1.4;

  /// Keeps the status text where a bar of [BookReaderState._edge] centers it
  /// inside the taller touch area.
  static const double _statusLift = 8;

  Widget _runningHead(TextStyle style) {
    final label =
        (_at?['toc'] as Map?)?['label'] as String? ?? _info?.title ?? '';
    return Center(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  /// A ribbon in the corner while the page is bookmarked.
  Widget _ribbon(BookTheme colors, EdgeInsets pad) => Positioned(
    top: pad.top + 4,
    right: pad.right + 14,
    child: IgnorePointer(
      child: Icon(
        Symbols.bookmark_rounded,
        fill: 1,
        size: 22,
        color: colors.link,
        semanticLabel: context.l10n.bookmark,
      ),
    ),
  );

  /// Minutes left at the reader's pace, from foliate's [minutes] at its
  /// default 1600 characters a minute; null until known.
  int? _minutes(Object? minutes, BookReaderOptions options) {
    if (minutes is! num) return null;
    final pace = options.pace > 0 ? options.pace : 1600;
    final m = (minutes * 1600 / pace).ceil();
    return m > 0 ? m : null;
  }

  /// What the status line's right side can show, as the Aa panel allows,
  /// each with what it says now.
  List<(String, String)> _progress(BookReaderOptions options) {
    final at = _at;
    if (at == null) return const [];
    final l10n = context.l10n;
    final time = at['time'] as Map?;
    final chapter = _minutes(time?['section'], options);
    final book = _minutes(time?['total'], options);
    final left = (at['pagesLeft'] as num?)?.toInt();
    return [
      if (options.showTimeLeft && chapter != null)
        ('chapter', l10n.book_minutes_left(chapter)),
      if (options.showTimeLeft && book != null)
        (
          'book',
          l10n.book_time_left_book(
            book < 60
                ? l10n.book_sleep_in(book)
                : l10n.book_hours_minutes(book ~/ 60, book % 60),
          ),
        ),
      if (options.showPagesLeft && left != null && left > 0)
        ('pages', l10n.book_pages_left(left)),
      if (options.showPercent)
        ('percent', '${(((at['fraction'] as num?) ?? 0) * 100).floor()}%'),
    ];
  }

  /// The status line: the page on the left; on the right the progress the
  /// reader picked, which a tap moves on to the next.
  Widget _statusLine(BookReaderOptions options, TextStyle style) {
    final at = _at;
    if (at == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final location = at['location'] as Map?;
    final print = at['printPage'] as String?;
    final last = _info?.lastPage;
    final page = print != null && last != null
        ? l10n.book_page_of(print, last)
        : location == null
        ? ''
        : l10n.book_page_of(
            '${(location['current'] as num).toInt() + 1}',
            '${location['total']}',
          );
    final shown = _progress(options);
    final i = shown.indexWhere((p) => p.$1 == options.statusShows);
    final current = shown.isEmpty ? null : shown[i < 0 ? 0 : i];
    // Both sides take their share, so the right one ends at the edge.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (options.showPage)
          Expanded(
            flex: 2,
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.only(bottom: _statusLift),
                child: Text(
                  page,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ),
          ),
        if (current != null)
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              // Nothing to cycle: taps go on to the page.
              child: IgnorePointer(
                ignoring: shown.length < 2,
                child: Semantics(
                  button: shown.length > 1,
                  hint: shown.length > 1 ? l10n.book_status_cycle : null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      final next =
                          shown[(shown.indexOf(current) + 1) % shown.length];
                      ref
                          .read(bookReaderOptionsProvider.notifier)
                          .set((o) => o.statusShows = next.$1);
                    },
                    // The text and a margin before it, so the rest of the
                    // line still turns the page.
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 24),
                      child: SizedBox(
                        height: BookReaderState._statusHit,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          widthFactor: 1,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: _statusLift),
                            child: Text(
                              current.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _topBar(BookTheme colors, EdgeInsets pad) {
    final shown = _chrome || !_ready;
    final l10n = context.l10n;
    final bookmark = _at?['bookmark'] != null;
    PopupMenuItem<VoidCallback> item(
      IconData icon,
      String label,
      VoidCallback action,
    ) => PopupMenuItem(
      value: action,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(label),
      ),
    );
    return AnimatedPositioned(
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: shown ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      top: shown ? 0 : -(pad.top + 56),
      left: 0,
      right: 0,
      child: Material(
        color: colors.bg,
        elevation: _chrome ? 2 : 0,
        child: Padding(
          padding: EdgeInsets.only(
            top: pad.top,
            left: pad.left,
            right: pad.right,
          ),
          child: SizedBox(
            height: 56,
            child: IconTheme(
              data: IconThemeData(color: colors.fg),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(Symbols.arrow_back_rounded),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      bookTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.shiori.text.section.copyWith(
                        color: colors.fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_ready) ...[
                    IconButton(
                      tooltip: l10n.book_contents,
                      icon: const Icon(Symbols.format_list_bulleted_rounded),
                      onPressed: () => _openContents(BookPanelTab.contents),
                    ),
                    IconButton(
                      tooltip: l10n.book_look,
                      icon: const Icon(Symbols.text_format_rounded),
                      onPressed: () {
                        _setState(() => _chrome = false);
                        showBookOptions(context, web: _web);
                      },
                    ),
                    IconButton(
                      tooltip: l10n.bookmark,
                      icon: Icon(
                        Symbols.bookmark_rounded,
                        fill: bookmark ? 1 : 0,
                      ),
                      onPressed: () => unawaited(_call('toggleBookmark')),
                    ),
                  ],
                  // Search, read aloud and the rest, so the title fits.
                  PopupMenuButton<VoidCallback>(
                    tooltip: MaterialLocalizations.of(context)
                        .moreButtonTooltip,
                    icon: const Icon(Symbols.more_horiz_rounded),
                    onSelected: (action) => action(),
                    itemBuilder: (context) => [
                      if (_ready) ...[
                        item(
                          Symbols.search_rounded,
                          l10n.search,
                          () => _openContents(BookPanelTab.search),
                        ),
                        if (NovelTtsService.instance.isSupported)
                          item(
                            Symbols.headphones_rounded,
                            l10n.book_read_aloud,
                            () {
                              _setState(() => _chrome = false);
                              unawaited(_readAloud());
                            },
                          ),
                      ],
                      if (_web)
                        item(Symbols.public_rounded, l10n.webview, _openWebView)
                      else
                        item(
                          Symbols.info_rounded,
                          l10n.details,
                          () => unawaited(
                            _coveredBy(
                              context.push(
                                '/manga-reader/detail',
                                extra: _manga.id,
                              ),
                            ),
                          ),
                        ),
                      if (isDesktop)
                        item(
                          Symbols.fullscreen_rounded,
                          l10n.fullscreen,
                          () => unawaited(setFullScreen()),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The start of the chapter [step] chapters away, as a fraction of the
  /// book: back from inside a chapter goes to its start first.
  double? _chapterStart(int step) {
    final f = (_at?['fraction'] as num?)?.toDouble();
    final starts = {
      0.0,
      for (final t in _info?.ticks ?? const []) t.$1,
    }.toList()..sort();
    if (f == null) return null;
    var i = starts.lastIndexWhere((s) => s <= f + 1e-4);
    if (step > 0) {
      i += step;
    } else if (f - starts[i] < 1e-3) {
      i += step;
    }
    return i >= 0 && i < starts.length ? starts[i] : null;
  }

  Widget _bottomBar(BookTheme colors, EdgeInsets pad) {
    final l10n = context.l10n;
    final rtl = _info?.rtl ?? false;
    final back = _chapterStart(-1), on = _chapterStart(1);
    return AnimatedPositioned(
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: _chrome ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      bottom: _chrome ? 0 : -(pad.bottom + _barHeight()),
      left: 0,
      right: 0,
      child: Material(
        color: colors.bg,
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            pad.left + 4,
            8,
            pad.right + 4,
            pad.bottom + 8,
          ),
          child: IconTheme(
            data: IconThemeData(color: colors.fg),
            // A right-to-left book goes back on the right.
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.previous_chapter,
                    icon: Icon(
                      rtl
                          ? Symbols.skip_next_rounded
                          : Symbols.skip_previous_rounded,
                      fill: 1,
                    ),
                    onPressed: back == null
                        ? null
                        : () => unawaited(jump('goToFraction', [back])),
                  ),
                  Expanded(
                    child: BookScrubber(
                      at: _at,
                      ticks: _info?.ticks ?? const [],
                      rtl: rtl,
                      colors: colors,
                      onJump: (v) => unawaited(jump('goToFraction', [v])),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.next_chapter,
                    icon: Icon(
                      rtl
                          ? Symbols.skip_previous_rounded
                          : Symbols.skip_next_rounded,
                      fill: 1,
                    ),
                    onPressed: on == null
                        ? null
                        : () => unawaited(jump('goToFraction', [on])),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Above the status line, or the bottom bar while it shows: the way back
  /// from a jump, the search bar and read aloud, one above the other.
  Widget _bottomStack(BookTheme colors, EdgeInsets pad) {
    final up = _chrome && _ready;
    return AnimatedPositioned(
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: up ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      left: pad.left,
      right: pad.right,
      bottom: pad.bottom + (up ? _barHeight() : BookReaderState._edge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_backTo != null) _backChip(colors),
          if (_searchAt != null)
            ValueListenableBuilder<BookSearch>(
              valueListenable: searchResults,
              builder: (context, search, _) => _searchBar(colors, search),
            ),
          if (_speaking != null)
            KeyedSubtree(key: _speechKey, child: _speechPanel()),
        ],
      ),
    );
  }

  Widget _backChip(BookTheme colors) {
    final (cfi, label) = _backTo!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InputChip(
        avatar: Icon(Symbols.undo_rounded, size: 18, color: colors.fg),
        label: Text(label, style: TextStyle(color: colors.fg)),
        backgroundColor: Color.alphaBlend(
          colors.fg.withValues(alpha: 0.08),
          colors.bg,
        ),
        deleteIconColor: colors.fg,
        onPressed: () {
          _setState(() => _backTo = null);
          unawaited(_call('goTo', [cfi]));
        },
        onDeleted: () => _setState(() => _backTo = null),
      ),
    );
  }

  /// The result shown, a step to the ones before and after it, and the
  /// query, which opens the results.
  Widget _searchBar(BookTheme colors, BookSearch search) {
    final at = _searchAt ?? 0;
    final total = search.count;
    final l10n = context.l10n;
    if (total == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: Color.alphaBlend(colors.fg.withValues(alpha: 0.08), colors.bg),
        shape: const StadiumBorder(),
        child: IconTheme(
          data: IconThemeData(color: colors.fg),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.book_search_previous,
                icon: const Icon(Symbols.keyboard_arrow_up_rounded),
                onPressed: at > 0 ? () => showHit(at - 1) : null,
              ),
              Text(
                l10n.book_search_position(at + 1, total),
                style: TextStyle(color: colors.fg),
              ),
              IconButton(
                tooltip: l10n.book_search_next,
                icon: const Icon(Symbols.keyboard_arrow_down_rounded),
                onPressed: at + 1 < total ? () => showHit(at + 1) : null,
              ),
              Expanded(
                child: InkWell(
                  onTap: () => _openContents(BookPanelTab.search),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '“${search.query}”',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.fg),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Symbols.close_rounded),
                onPressed: clearSearch,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _speechPanel() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BookSpeechControls(
        sleep: _sleep,
        onSleep: _setSleep,
        language: _speechLanguage,
      ),
      TtsPlayerBar(
        key: ValueKey((_speaking, _speechRun)),
        htmlContent: _speechHtml,
        language: _speechLanguage,
        startParagraph: () => _speechFrom,
        onParagraphChanged: (i) {
          final paragraphs = NovelTtsService.instance.paragraphs;
          if (i >= 0 && i < paragraphs.length) {
            unawaited(_call('ttsMark', [paragraphs[i]]));
          }
        },
        onClose: () {
          // The first close is the voice stopping at the section's end, which
          // _readOn is handling; later ones are the user's Stop.
          if (_readingOn) {
            _readingOn = false;
          } else {
            _stopSpeech();
          }
        },
      ),
    ],
  );

  /// Measures read aloud's panel, which the page then keeps its text above.
  void _measureSpeech() {
    if (!mounted) return;
    final h = _speaking == null
        ? 0.0
        : _speechKey.currentContext?.size?.height ?? 0.0;
    if ((h - _speechHeight).abs() < 1) return;
    _speechHeight = h;
    _sendOptions();
  }
}
