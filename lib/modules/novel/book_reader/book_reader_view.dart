import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/novel/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/novel/book_reader/book_lookup.dart';
import 'package:mangayomi/modules/novel/book_reader/book_lookup_card.dart';
import 'package:mangayomi/modules/novel/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_scrubber.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';
import 'package:mangayomi/modules/novel/book_reader/book_speech.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/tts_player_bar.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;
import 'package:mangayomi/services/local_folders.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/epub_structure.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/local_directory_access.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// The reader for books (EPUB, Kindle, FB2) and web novels: foliate-js in a
/// WebView, its page served by [BookServer] (`assets/reader`). The page
/// draws the book and what follows its text; this draws the rest. Linux has
/// no WebView and keeps the old reader.
/// Where the next reader opened on that chapter starts: a saved word's
/// place, from the Vocabulary's Go to place.
({int chapterId, String cfi})? pendingBookPlace;

class BookReaderView extends ConsumerStatefulWidget {
  const BookReaderView({super.key, required this.chapterId});

  final int chapterId;

  @override
  ConsumerState<BookReaderView> createState() => BookReaderState();
}

/// What the page reports of the book once it is open.
class BookInfo {
  BookInfo(Map<String, dynamic> m)
    : toc = (m['toc'] as List? ?? const []).cast<Map>(),
      ticks = [
        for (final t in (m['ticks'] as List? ?? const []).cast<Map>())
          ((t['f'] as num).toDouble(), (t['depth'] as num?)?.toInt() ?? 0),
      ],
      sectionIds = (m['sectionIds'] as List? ?? const []).cast<String>(),
      sectionHrefs = (m['sectionHrefs'] as List? ?? const []).cast<String>(),
      linear = (m['linear'] as List? ?? const []).cast<bool>(),
      title = m['title'] as String? ?? '',
      lastPage = m['lastPage'] as String?,
      rtl = m['dir'] == 'rtl';

  final List<Map> toc;
  final List<(double, int)> ticks;
  final List<String> sectionIds;

  /// Each section's path in the book file.
  final List<String> sectionHrefs;

  /// Whether each section is in the reading order (notes are not).
  final List<bool> linear;
  final String title;
  final String? lastPage;
  final bool rtl;
}

class BookReaderState extends ConsumerState<BookReaderView>
    with WidgetsBindingObserver {
  late final NovelReaderController _controller;
  late final Chapter _opened = _controller.chapter;
  late final Manga _manga = _opened.manga.value!;

  /// A web novel, its chapters the sections, rather than a book file.
  late final bool _web = (_opened.archivePath ?? '').isEmpty;
  late final String _bookId = '${_opened.id}-${identityHashCode(this)}';

  /// The book's rows in reading order: a book file's chapters, or every
  /// chapter of a web novel.
  List<Chapter> _rows = const [];
  BookServer? _server;
  String? _bookUrl;
  InAppWebViewController? _page;
  String? _failure;
  bool _ready = false;
  bool _chrome = false;
  BookInfo? _info;
  BookLookup? _lookup;

  /// The row each section belongs to: its own, or the one before it.
  List<Chapter> _rowOfSection = const [];

  /// The page's last relocate.
  Map<String, dynamic>? _at;
  Chapter? _row;
  Chapter? _historyRow;

  /// Where a jump (contents, search, a link, the scrubber) came from.
  (String cfi, String label)? _backTo;
  Timer? _saveTimer;
  final _stopwatch = Stopwatch();
  int? _discordSession;
  ({DateTime at, double f})? _paceFrom;

  final searchResults = ValueNotifier<BookSearch>(const BookSearch());

  /// The EPUB's path, for the text of a section read aloud.
  String? _epubPath;

  /// The section read aloud, its markup, and the paragraph it starts at.
  int? _speaking;
  String _speechHtml = '';
  int _speechFrom = 0;

  /// Going on to the next section: the voice stopping is not the end.
  bool _readingOn = false;
  int _sleep = 0;
  Timer? _sleepTimer;
  StreamSubscription<bool>? _speechDone;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(
      novelReaderControllerProvider(
        chapter: chapterRepository.getById(widget.chapterId),
      ).notifier,
    );
    if (!_opened.manga.isLoaded) _opened.manga.loadSync();
    WidgetsBinding.instance.addObserver(this);
    _stopwatch.start();
    if (ref.read(keepScreenOnReaderStateProvider)) WakelockPlus.enable();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _volumeKeys(ref.read(volumeKeysPagingStateProvider));
      applyReaderOrientation(ref.read(readerOrientationStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
    });
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    }
    _discordSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, _opened);
    unawaited(_prepare());
  }

  Future<void> _prepare() async {
    try {
      final server = await BookServer.instance;
      if (_web) {
        _rows = _manga.getChapterListForReading(current: _opened);
      } else {
        _rows =
            chapterRepository
                .getAllByMangaId(_manga.id)
                .where((c) => c.archivePath == _opened.archivePath)
                .toList()
              ..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));
        final path = await resolveLocalArchivePath(_opened.archivePath!);
        final onDevice = await bringLocalFile(path);
        if (!onDevice || !File(path).existsSync()) {
          final away = LocalDirectoryAccess.notDownloaded.contains(path);
          if (mounted) {
            setState(
              () => _failure = away
                  ? context.l10n.file_not_downloaded
                  : context.l10n.book_file_missing,
            );
          }
          return;
        }
        _bookUrl = server.register(_bookId, File(path));
        if (path.toLowerCase().endsWith('.epub')) _epubPath = path;
      }
      if (_rows.isEmpty) _rows = [_opened];
      if (mounted) setState(() => _server = server);
    } catch (e, st) {
      AppLogger.log('book reader: $e\n$st', logLevel: LogLevel.error);
      if (mounted) setState(() => _failure = '$e');
    }
  }

  // -------------------------------------------------------------------------
  // The page
  // -------------------------------------------------------------------------

  void _closeLookup() {
    setState(() => _lookup = null);
    unawaited(_call('endLookup'));
  }

  Future<void> _call(String name, [List<Object?> args = const []]) async {
    final page = _page;
    if (page == null) return;
    final list = args.map(jsonEncode).join(',');
    try {
      await page.evaluateJavascript(source: 'globalThis.reader?.$name($list)');
    } catch (e) {
      AppLogger.log('book reader: $name: $e', logLevel: LogLevel.warning);
    }
  }

  Map<String, dynamic> _pageOptions() {
    final pad = MediaQuery.paddingOf(context);
    final l10n = context.l10n;
    return {
      ...ref.read(bookReaderOptionsProvider).forPage(web: _web),
      // the size starts from the system's text size
      'fontSize':
          (ref.read(bookReaderOptionsProvider).fontSize *
                  MediaQuery.textScalerOf(context).scale(16) /
                  16)
              .round(),
      'insets': {
        'top': pad.top + _edge,
        'bottom': pad.bottom + _edge,
        'left': pad.left,
        'right': pad.right,
      },
      'labels': {
        'copy': l10n.book_copy,
        'define': l10n.book_define,
        'translate': l10n.book_translate,
        'highlight': l10n.book_highlight,
        'note': l10n.book_note,
        'delete': l10n.delete,
        'goToNote': l10n.book_go_to_note,
        'close': l10n.close,
      },
    };
  }

  /// The opening place: where the page was (after a reload), this row's
  /// saved place, its old section share, or the book's text start.
  Map<String, dynamic> _openingPlace() {
    final at = _at;
    if (at != null) {
      return {'cfi': at['stored'] ?? at['cfi'], 'index': at['index']};
    }
    final row = _opened;
    final index = _rows.indexWhere((r) => r.id == row.id);
    if (pendingBookPlace case (:final chapterId, :final cfi)
        when chapterId == row.id) {
      pendingBookPlace = null;
      return {'cfi': cfi, 'index': index};
    }
    final section = _web ? '$index' : row.url ?? '';
    final saved = _positionOf(row);
    if (saved?['cfi'] case final String cfi when cfi.isNotEmpty) {
      return {'cfi': cfi, 'index': index};
    }
    // carried over from a section the old index made a row of its own
    if (saved?['section'] case final String s when s.isNotEmpty && !_web) {
      return {'section': s, 'fraction': (saved?['at'] as num?) ?? 0};
    }
    final f = double.tryParse(row.lastPageRead ?? '') ?? 0;
    if (section.isNotEmpty && f > 0 && f < 1) {
      return {'section': section, 'fraction': f};
    }
    final fresh = !_rows.any(
      (r) =>
          r.isRead == true ||
          r.position != null ||
          (double.tryParse(r.lastPageRead ?? '') ?? 0) > 0,
    );
    if (_web || section.isEmpty || (fresh && index <= 0)) {
      return _web && index > 0 ? {'section': section} : {};
    }
    return {'section': section};
  }

  Future<void> _open() async {
    final place = _openingPlace();
    final annotations = [
      for (final (i, row) in _rows.indexed)
        for (final a in decodeAnnotations(row.annotations))
          if (!a.deleted) {...a.toJson(), 'index': i},
    ];
    await _call('open', [
      {
        if (_web) ...{
          'sections': [
            for (final r in _rows) {'title': r.name ?? ''},
          ],
          'title': _manga.name ?? '',
          'language': _manga.lang ?? '',
        } else
          'url': _bookUrl,
        'position': place.isEmpty ? null : place,
        'textStart': place.isEmpty,
        'annotations': annotations,
        'options': _pageOptions(),
      },
    ]);
  }

  /// Everything the page tells the app; what it returns goes back to it.
  Future<Object?> _onMessage(List<dynamic> args) async {
    if (args.isEmpty || args.first is! Map || !mounted) return null;
    final m = Map<String, dynamic>.from(args.first as Map);
    switch (m['type']) {
      case 'ready':
        unawaited(_open());
      case 'opened':
        _onOpened(m);
      case 'failed':
        setState(
          () => _failure = context.l10n.book_cannot_open('${m['message']}'),
        );
      case 'relocate':
        _onRelocate(m);
      case 'chrome':
        setState(() => _chrome = !_chrome);
      case 'escape':
        if (_lookup != null) {
          _closeLookup();
        } else if (_chrome) {
          setState(() => _chrome = false);
        } else if (mounted) {
          context.pop();
        }
      case 'end':
        _onEnd();
      case 'search':
        _openContents(BookPanelTab.search);
      case 'external':
        final uri = Uri.tryParse('${m['href']}');
        if (uri != null) {
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
        }
      case 'jumped':
        final at = _at;
        if (at != null) _setBack(at);
      case 'image':
        final data = base64Decode('${m['data']}');
        if (mounted) showBookImage(context, data);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: '${m['text']}'));
        if (mounted) botToast(context.l10n.book_copied, second: 2);
      case 'define' || 'translate' || 'lookup':
        final lookup = BookLookup.fromPage(
          m,
          manga: _manga,
          row: _rowAt((m['index'] as num?)?.toInt()),
          side: const {
            'define': LookupSide.meaning,
            'translate': LookupSide.translation,
          }[m['type']],
        );
        if (m['type'] == 'define' && await appleDictionaryFirst(ref, lookup)) {
          unawaited(_call('endLookup'));
        } else if (mounted) {
          setState(() => _lookup = lookup);
        }
      case 'lookupClose':
        setState(() => _lookup = null);
      case 'note':
        await _editNote(Map<String, dynamic>.from(m['annotation'] as Map));
      case 'annotation':
        _storeAnnotation(Map<String, dynamic>.from(m['annotation'] as Map));
      case 'searchProgress':
        searchResults.value = searchResults.value.copyWith(
          progress: (m['progress'] as num?)?.toDouble(),
        );
      case 'searchResults':
        searchResults.value = searchResults.value.add(m);
      case 'searchDone':
        searchResults.value = searchResults.value.copyWith(
          done: true,
          progress: 1,
        );
      case 'section':
        return _sectionHtml((m['index'] as num).toInt());
      case 'error':
        AppLogger.log(
          'book reader page: ${m['message']}\n${m['stack'] ?? ''}',
          logLevel: LogLevel.error,
        );
    }
    return null;
  }

  void _onOpened(Map<String, dynamic> m) {
    final info = BookInfo(m);
    final byUrl = {for (final r in _rows) r.url: r};
    var current = _rows.first;
    final rows = <Chapter>[];
    for (final (i, id) in info.sectionIds.indexed) {
      current = _web
          ? _rows[i.clamp(0, _rows.length - 1)]
          : byUrl[id] ?? current;
      rows.add(current);
    }
    // the sections before the first chapter (a cover) count as the first
    setState(() {
      _info = info;
      _rowOfSection = rows;
      _ready = true;
    });
    unawaited(_takeDetails('${m['author'] ?? ''}'));
    // CI's simulator run looks for this line, to know the book it handed in
    // opened here (Dart sees no environment variables on iOS)
    if (kDebugMode) {
      debugPrint(
        '[book reader] opened "${info.title}": ${info.sectionIds.length} '
        'sections; ${_rows.map((r) => r.name).join(' | ')}',
      );
    }
  }

  /// A Kindle or FB2 book's author and cover, which only the page reads.
  Future<void> _takeDetails(String author) async {
    if (_web || _epubPath != null) return;
    List<int>? cover;
    if (_manga.customCoverImage == null) {
      try {
        final result = await _page?.callAsyncJavaScript(
          functionBody: 'return await globalThis.reader.details()',
        );
        final data = (result?.value as Map?)?['cover'];
        if (data is String && data.isNotEmpty) cover = base64Decode(data);
      } catch (e) {
        AppLogger.log('book reader: cover: $e', logLevel: LogLevel.warning);
      }
    }
    // onto the title as stored now (a scan or a sync may have changed it),
    // where it has none
    final manga = _manga.id == null
        ? null
        : mangaRepository.findById(_manga.id!);
    if (manga == null) return;
    var changed = false;
    if ((manga.author ?? '').isEmpty && author.isNotEmpty) {
      manga.author = author;
      changed = true;
    }
    if (manga.customCoverImage == null && cover != null) {
      manga.customCoverImage = cover;
      changed = true;
    }
    if (changed) await mangaRepository.save(manga);
  }

  /// The chapter's page at its source, to pass a site's check or sign in
  /// before Retry.
  Future<void> _openWebView() async {
    final row = _row ?? _opened;
    final source = getSource(
      _manga.lang!,
      _manga.source!,
      _manga.sourceId,
      installedOnly: true,
    );
    if (source == null || row.url == null) return;
    final url = row.url!.startsWith('/')
        ? '${source.baseUrl}/${row.url!}'
        : row.url!;
    await context.push(
      '/mangawebview',
      extra: {
        'url': url,
        'sourceId': source.id.toString(),
        'title': row.name ?? '',
      },
    );
    if (mounted) unawaited(_call('retry'));
  }

  Chapter _rowAt(int? index) =>
      index != null && index >= 0 && index < _rowOfSection.length
      ? _rowOfSection[index]
      : _row ?? _opened;

  static const _reading = {'page', 'scroll', 'snap', 'container-scroll'};

  void _onRelocate(Map<String, dynamic> m) {
    final index = (m['index'] as num?)?.toInt();
    final row = _rowAt(index);
    final from = _row;
    final reading = _reading.contains(m['reason']);
    if (from != null && row.id != from.id) _save(); // the place it leaves
    if (from != null && reading && row.id != from.id) {
      final i = _rows.indexWhere((r) => r.id == from.id);
      if (i >= 0 && i + 1 < _rows.length && _rows[i + 1].id == row.id) {
        _markRead(from);
      }
    }
    if (reading && m['atEnd'] == true) _markRead(row);
    if (reading) _learnPace(m);
    setState(() {
      _at = m;
      _row = row;
    });
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), _save);
  }

  /// Reading pace from the share of the book read between page turns.
  void _learnPace(Map<String, dynamic> m) {
    final f = (m['fraction'] as num?)?.toDouble() ?? 0;
    final total = ((m['location'] as Map?)?['total'] as num?)?.toDouble() ?? 0;
    final now = DateTime.now();
    final from = _paceFrom;
    _paceFrom = (at: now, f: f);
    if (from == null || total <= 0) return;
    final seconds = now.difference(from.at).inMilliseconds / 1000;
    final bytes = (f - from.f) * total * 1500;
    if (seconds < 3 || seconds > 600 || bytes <= 0 || bytes > 20000) return;
    final sample = bytes / seconds * 60;
    final options = ref.read(bookReaderOptionsProvider);
    final pace = options.pace <= 0 ? sample : options.pace * 0.9 + sample * 0.1;
    // ponytail: kept in memory here, written with the place on leaving
    options.pace = pace;
  }

  void _markRead(Chapter row) {
    if (_controller.incognitoMode || row.isRead == true) return;
    _write(
      row,
      (c) => c
        ..isRead = true
        ..lastPageRead = '1',
    );
    row.updateTrackChapterRead(ref);
  }

  /// Rows this reader wrote that the write queue has not stored yet.
  final _queued = <int, Chapter>{};

  /// [change] made to [row] as stored now, which the reader's copy then
  /// takes: the library scan or a sync may have changed the row since the
  /// reader read it, or removed it, and then nothing is written.
  void _write(Chapter row, void Function(Chapter c) change) {
    final id = row.id;
    // a write still queued is built on: the store, read again, would undo it
    final stored = id == null
        ? null
        : _queued[id] ?? chapterRepository.findByIdSync(id);
    if (stored == null) return;
    change(stored);
    _queued[id!] = stored;
    unawaited(
      chapterRepository.save(stored).whenComplete(() {
        if (identical(_queued[id], stored)) _queued.remove(id);
      }),
    );
    row
      ..isRead = stored.isRead
      ..isBookmarked = stored.isBookmarked
      ..lastPageRead = stored.lastPageRead
      ..position = stored.position
      ..annotations = stored.annotations;
  }

  Map<String, dynamic>? _positionOf(Chapter row) {
    try {
      return jsonDecode(row.position ?? '') as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Keeps the place on its row: the exact spot, the share of the book, the
  /// print page, and for older versions the share of the row's own section.
  void _save() {
    _saveTimer?.cancel();
    final at = _at;
    final row = _row;
    if (at == null || row == null || _controller.incognitoMode) return;
    final cfi = at['stored'] ?? at['cfi'];
    if (cfi is! String || cfi.isEmpty) return;
    final position = jsonEncode({
      'cfi': cfi,
      'f': at['fraction'],
      if (at['printPage'] != null) 'page': at['printPage'],
    });
    final index = (at['index'] as num?)?.toInt() ?? -1;
    final own =
        _web ||
        (index >= 0 &&
            index < (_info?.sectionIds.length ?? 0) &&
            _info!.sectionIds[index] == row.url);
    final sectionAt = '${(at['sectionFraction'] as num?)?.toDouble() ?? 0}';
    _write(row, (c) {
      c.position = position;
      if (own && c.isRead != true) c.lastPageRead = sectionAt;
    });
    if (_historyRow?.id != row.id) {
      _historyRow = row;
      unawaited(_controller.setHistoryUpdate(of: row));
    }
  }

  void _onEnd() {
    final last = _rows.last;
    _markRead(last);
    if (!mounted) return;
    showBookEnd(
      context,
      next: _web ? null : nextBookAfter(_rows, _opened, _manga.id),
      onNext: (next) =>
          context.pushReplacement('/novelReaderView', extra: next.id),
    );
  }

  Future<String> _sectionHtml(int index) async {
    final row = _rows[index];
    final (html, _) = await ref.read(
      getHtmlContentProvider(chapter: row).future,
    );
    final title = const HtmlEscape().convert(row.name ?? '');
    return '<!DOCTYPE html><html><head><meta charset="utf-8"><title>$title</title></head><body>$html</body></html>';
  }

  // -------------------------------------------------------------------------
  // Highlights, notes, bookmarks
  // -------------------------------------------------------------------------

  void _storeAnnotation(Map<String, dynamic> a) {
    if (_controller.incognitoMode) return;
    final note = BookAnnotation.fromJson(a);
    // a change stays with the row that holds it: the index that comes with
    // it is a section, or the panel's row, and a book's rows are not its
    // sections; only a new one is placed by its section
    final row =
        _rows.firstWhereOrNull(
          (r) => decodeAnnotations(r.annotations).any((x) => x.id == note.id),
        ) ??
        _rowAt((a['index'] as num?)?.toInt());
    _write(row, (c) {
      final list = decodeAnnotations(c.annotations)
        ..removeWhere((x) => x.id == note.id);
      c.annotations = encodeAnnotations([...list, note]);
    });
    setState(() {});
  }

  Future<void> _editNote(Map<String, dynamic> a) async {
    final text = await editBookNote(
      context,
      text: '${a['text'] ?? ''}',
      note: '${a['note'] ?? ''}',
    );
    if (text == null) return;
    final next = {
      ...a,
      'note': text,
      'updated': DateTime.now().millisecondsSinceEpoch,
    };
    _storeAnnotation(next);
    await _call('addAnnotation', [next]);
  }

  String get bookTitle =>
      _info?.title.isNotEmpty == true ? _info!.title : _manga.name ?? '';

  String rowName(int index) =>
      index >= 0 && index < _rows.length ? _rows[index].name ?? '' : '';

  /// Every live highlight and bookmark, with its row's place in the book.
  List<(BookAnnotation, int)> get annotations => [
    for (final (i, row) in _rows.indexed)
      for (final a in decodeAnnotations(row.annotations))
        if (!a.deleted) (a, i),
  ];

  // -------------------------------------------------------------------------
  // Moving about
  // -------------------------------------------------------------------------

  String _hereLabel(Map<String, dynamic> at) {
    final page =
        at['printPage'] ??
        ((at['location'] as Map?)?['current'] as num?)?.toInt();
    return page == null
        ? context.l10n.book_back
        : context.l10n.book_back_to_page('$page');
  }

  void _setBack(Map<String, dynamic> from) {
    final cfi = from['cfi'];
    if (cfi is String) setState(() => _backTo = (cfi, _hereLabel(from)));
  }

  /// Jumps (contents, search, bookmarks, the scrubber) keep a way back.
  Future<void> jump(String name, List<Object?> args) async {
    final at = _at;
    if (at != null) _setBack(at);
    await _call(name, args);
  }

  void _openContents(BookPanelTab tab) {
    final info = _info;
    if (info == null) return;
    setState(() => _chrome = false);
    showBookContents(
      context,
      tab: tab,
      reader: this,
      info: info,
      currentHref: (_at?['toc'] as Map?)?['href'] as String?,
    );
  }

  void search(String query) {
    searchResults.value = BookSearch(query: query);
    unawaited(_call('search', [query]));
  }

  void clearSearch() {
    searchResults.value = const BookSearch();
    unawaited(_call('clearSearch'));
  }

  void removeAnnotation(BookAnnotation a, int index) {
    _storeAnnotation({
      ...a
          .copyWith(
            deleted: true,
            updated: DateTime.now().millisecondsSinceEpoch,
          )
          .toJson(),
      'index': index,
    });
    unawaited(_call('removeAnnotation', [a.id]));
  }

  Future<void> goToAnnotation(BookAnnotation a, int index) =>
      jump('goToStored', [a.cfi, index]);

  void _volumeKeys(bool on) {
    if (!on) {
      VolumeKeys.disable();
      return;
    }
    VolumeKeys.enable((up) {
      if (!mounted) return;
      final inverted = ref.read(volumeKeysInvertedStateProvider);
      unawaited(_call((inverted ? up : !up) ? 'next' : 'prev'));
    });
  }

  // -------------------------------------------------------------------------
  // Read aloud
  // -------------------------------------------------------------------------

  /// Reads aloud from the paragraph at the top of the page.
  Future<void> _readAloud() async {
    final index = (_at?['index'] as num?)?.toInt();
    if (index == null) return;
    final html = await _speechOf(index);
    if (html == null || !mounted) return;
    final visible = await _page?.evaluateJavascript(
      source: 'globalThis.reader?.visibleText()',
    );
    final paragraphs = NovelTtsService.instance.extractParagraphs(html);
    final voice = ref.read(bookReaderOptionsProvider).voice;
    if (voice.isNotEmpty) {
      await NovelTtsService.instance.setVoice(
        Map<String, String>.from(jsonDecode(voice) as Map),
      );
    }
    if (!mounted) return;
    _speechDone ??= NovelTtsService.instance.chapterDoneStream.listen(_readOn);
    _describeSpeech(index);
    setState(() {
      _chrome = false;
      _speaking = index;
      _speechHtml = html;
      _speechFrom = paragraphOf(paragraphs, '${visible ?? ''}');
    });
  }

  /// A section's text to read: from the EPUB, the web chapter, or (for
  /// other books) the page.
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

  /// A section read to its end: on to the next, unless the sleep timer or
  /// the read-on setting says stop.
  Future<void> _readOn(bool skipped) async {
    final from = _speaking;
    if (from == null || !mounted) return;
    _readingOn = true;
    try {
      if (_sleep == sleepAtChapterEnd ||
          (!skipped && !ref.read(ttsReadOnStateProvider))) {
        _stopSpeech();
        return;
      }
      final next = _nextSection(from);
      final html = next == null ? null : await _speechOf(next);
      if (next == null || html == null || !mounted) {
        _stopSpeech();
        return;
      }
      _describeSpeech(next);
      setState(() {
        _speaking = next;
        _speechHtml = html;
        _speechFrom = 0;
      });
      unawaited(_call('goTo', [next]));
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
      setState(() {
        _speaking = null;
        _sleep = 0;
      });
    }
  }

  void _setSleep(int minutes) {
    _sleepTimer?.cancel();
    setState(() => _sleep = minutes);
    if (minutes > 0) {
      _sleepTimer = Timer(Duration(minutes: minutes), _stopSpeech);
    }
  }

  /// The lock screen's card: the chapter, the book, its cover.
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

  // -------------------------------------------------------------------------
  // Lifecycle
  // -------------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final keepOn = ref.read(keepScreenOnReaderStateProvider);
    if (state == AppLifecycleState.inactive) VolumeKeys.disable();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopwatch.stop();
      if (keepOn) WakelockPlus.disable();
      _save(); // iOS may end the app while it is away
      _saveOptions();
      VolumeKeys.disable();
      applyReaderScreenBrightness(-1);
    } else if (state == AppLifecycleState.resumed) {
      _stopwatch.start();
      if (keepOn) WakelockPlus.enable();
      _volumeKeys(ref.read(volumeKeysPagingStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
    }
  }

  @override
  void didChangeMetrics() {
    // a rotation or a resized window moves the safe areas the page avoids
    if (_ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_call('setOptions', [_pageOptions()]));
      });
    }
  }

  @override
  void didChangePlatformBrightness() {
    // the Auto theme follows the system's light and dark
    if (ref.read(bookReaderOptionsProvider).theme != 'auto') return;
    setState(() {});
    if (_ready) unawaited(_call('setOptions', [_pageOptions()]));
  }

  void _saveOptions() {
    final pace = ref.read(bookReaderOptionsProvider).pace;
    ref.read(bookReaderOptionsProvider.notifier).set((o) => o.pace = pace);
  }

  @override
  void dispose() {
    _stopwatch.stop();
    WidgetsBinding.instance.removeObserver(this);
    final row = _row ?? _opened;
    _historyRow = row; // one history write below: two at once made two rows
    _save();
    _saveOptions();
    unawaited(
      _controller.setHistoryUpdate(
        elapsedSeconds: _stopwatch.elapsed.inSeconds,
        of: row,
      ),
    );
    _server?.unregister(_bookId);
    searchResults.dispose();
    _speechDone?.cancel();
    _sleepTimer?.cancel();
    if (_speaking != null) unawaited(NovelTtsService.instance.stop());
    VolumeKeys.disable();
    releaseReaderOrientation();
    applyReaderScreenBrightness(-1);
    if (isDesktop) {
      setFullScreen(value: false);
    } else {
      restoreSystemUI();
    }
    final session = _discordSession;
    if (session != null) unawaited(discordRpc?.endReaderSession(session));
    WakelockPlus.disable();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Drawing
  // -------------------------------------------------------------------------

  static const double _edge = 30;

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(bookReaderOptionsProvider);
    ref.listen(bookReaderOptionsProvider, (_, _) {
      if (_ready) unawaited(_call('setOptions', [_pageOptions()]));
    });
    final colors = options.colors;
    final pad = MediaQuery.paddingOf(context);
    final server = _server;
    final faint = colors.fg.withValues(alpha: 0.55);
    final text = context.shiori.text.meta.copyWith(color: faint, height: 1.2);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // Back closes the lookup card first
      child: PopScope(
        canPop: _lookup == null,
        onPopInvokedWithResult: (didPop, _) => didPop ? null : _closeLookup(),
        child: Scaffold(
          backgroundColor: colors.bg,
          body: Stack(
            children: [
              if (server != null && _failure == null)
                Positioned.fill(child: _webView(server)),
              if (!_ready && _failure == null)
                Center(child: CircularProgressIndicator(color: faint)),
              if (_failure != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      _failure!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.fg),
                    ),
                  ),
                ),
              if (_ready && !_chrome)
                Positioned(
                  top: pad.top,
                  left: pad.left + 24,
                  right: pad.right + 24,
                  height: _edge,
                  child: IgnorePointer(child: _runningHead(text)),
                ),
              if (_ready)
                Positioned(
                  bottom: pad.bottom,
                  left: pad.left + 20,
                  right: pad.right + 20,
                  height: _edge,
                  child: IgnorePointer(child: _statusLine(options, text)),
                ),
              if (_speaking != null)
                Positioned(
                  left: pad.left,
                  right: pad.right,
                  bottom: pad.bottom + _edge,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BookSpeechControls(
                        sleep: _sleep,
                        onSleep: _setSleep,
                        language: _manga.lang ?? '',
                      ),
                      TtsPlayerBar(
                        key: ValueKey(_speaking),
                        htmlContent: _speechHtml,
                        startParagraph: () => _speechFrom,
                        onParagraphChanged: (i) {
                          final paragraphs =
                              NovelTtsService.instance.paragraphs;
                          if (i >= 0 && i < paragraphs.length) {
                            unawaited(_call('ttsMark', [paragraphs[i]]));
                          }
                        },
                        onClose: () {
                          if (!_readingOn) _stopSpeech();
                        },
                      ),
                    ],
                  ),
                ),
              _topBar(colors, pad),
              if (_ready) _bottomBar(colors, pad),
              if (_backTo != null) _backChip(colors, pad),
              if (_lookup case final l?)
                BookLookupCard(
                  lookup: l,
                  colors: colors,
                  onClose: _closeLookup,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _webView(BookServer server) => InAppWebView(
    webViewEnvironment: webViewEnvironment,
    initialUrlRequest: URLRequest(url: server.page(web: _web)),
    initialSettings: InAppWebViewSettings(
      isInspectable: kDebugMode,
      transparentBackground: true,
      disableContextMenu: true,
      supportZoom: false,
      builtInZoomControls: false,
      textZoom: 100,
      verticalScrollBarEnabled: false,
      horizontalScrollBarEnabled: false,
      disallowOverScroll: true,
      allowsLinkPreview: false,
      allowsBackForwardNavigationGestures: false,
      useShouldOverrideUrlLoading: true,
      mediaPlaybackRequiresUserGesture: true,
    ),
    contextMenu: ContextMenu(
      settings: ContextMenuSettings(hideDefaultSystemContextMenuItems: true),
    ),
    onWebViewCreated: (controller) {
      _page = controller;
      controller.addJavaScriptHandler(
        handlerName: 'reader',
        callback: _onMessage,
      );
    },
    shouldOverrideUrlLoading: (controller, action) async {
      final url = action.request.url?.toString() ?? '';
      // the page and the frames it makes; anything else opens outside
      final ours = server.page(web: _web);
      if (url.startsWith('${ours.scheme}://${ours.host}:${ours.port}/') ||
          url.startsWith('blob:') ||
          url.startsWith('about:') ||
          url.startsWith('data:')) {
        return NavigationActionPolicy.ALLOW;
      }
      // a frame a book embeds (a video) stays empty; only a page-wide
      // navigation is a link the reader followed
      final uri = Uri.tryParse(url);
      if (uri != null && action.isForMainFrame) {
        unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
      }
      return NavigationActionPolicy.CANCEL;
    },
    onConsoleMessage: (controller, message) {
      if (message.messageLevel == ConsoleMessageLevel.ERROR) {
        AppLogger.log(
          'book reader page: ${message.message}',
          logLevel: LogLevel.warning,
        );
      }
    },
    // the system ended the page to free memory: load it again, where it was
    onWebContentProcessDidTerminate: (controller) => controller.reload(),
    onRenderProcessGone: (controller, detail) => controller.reload(),
  );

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

  /// Page x of y, pages and time left in the chapter, the share of the book.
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
    final left = (at['pagesLeft'] as num?)?.toInt();
    final minutes = _minutesLeft(at, options);
    final right = [
      if (options.showTimeLeft && minutes != null)
        l10n.book_minutes_left(minutes),
      if (options.showPagesLeft && left != null && left > 0)
        l10n.book_pages_left(left),
      if (options.showPercent)
        '${(((at['fraction'] as num?) ?? 0) * 100).floor()}%',
    ].join(' · ');
    return Row(
      children: [
        if (options.showPage)
          Flexible(
            child: Text(
              page,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        const Spacer(),
        Flexible(
          flex: 3,
          child: Text(
            right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }

  /// Minutes left in the chapter at the reader's pace, once known.
  int? _minutesLeft(Map<String, dynamic> at, BookReaderOptions options) {
    final section = ((at['time'] as Map?)?['section'] as num?)?.toDouble();
    if (section == null) return null;
    // foliate counts 1600 characters a minute
    final pace = options.pace > 0 ? options.pace : 1600;
    final minutes = (section * 1600 / pace).ceil();
    return minutes > 0 ? minutes : null;
  }

  Widget _topBar(BookTheme colors, EdgeInsets pad) {
    final shown = _chrome || !_ready;
    final l10n = context.l10n;
    final bookmark = _at?['bookmark'] != null;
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
                    icon: const Icon(Icons.arrow_back),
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
                      icon: const Icon(Icons.format_list_bulleted),
                      onPressed: () => _openContents(BookPanelTab.contents),
                    ),
                    IconButton(
                      tooltip: l10n.search,
                      icon: const Icon(Icons.search),
                      onPressed: () => _openContents(BookPanelTab.search),
                    ),
                    if (NovelTtsService.instance.isSupported)
                      IconButton(
                        tooltip: l10n.book_read_aloud,
                        icon: const Icon(Icons.headphones_outlined),
                        onPressed: () {
                          setState(() => _chrome = false);
                          unawaited(_readAloud());
                        },
                      ),
                    IconButton(
                      tooltip: l10n.book_look,
                      icon: const Icon(Icons.text_format),
                      onPressed: () {
                        setState(() => _chrome = false);
                        showBookOptions(context, web: _web);
                      },
                    ),
                    IconButton(
                      tooltip: l10n.bookmark,
                      icon: Icon(
                        bookmark ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      onPressed: () => unawaited(_call('toggleBookmark')),
                    ),
                  ],
                  if (isDesktop)
                    IconButton(
                      tooltip: l10n.fullscreen,
                      icon: const Icon(Icons.fullscreen),
                      onPressed: () => unawaited(setFullScreen()),
                    ),
                  if (_web)
                    IconButton(
                      tooltip: l10n.webview,
                      icon: const Icon(Icons.public),
                      onPressed: _openWebView,
                    ),
                  if (!_web)
                    IconButton(
                      tooltip: l10n.details,
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => context.push(
                        '/manga-reader/detail',
                        extra: _manga.id,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BookTheme colors, EdgeInsets pad) => AnimatedPositioned(
    duration: ShioriMotion.of(context, ShioriMotion.enter),
    curve: _chrome ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
    bottom: _chrome ? 0 : -(pad.bottom + 96),
    left: 0,
    right: 0,
    child: Material(
      color: colors.bg,
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          pad.left + 16,
          8,
          pad.right + 16,
          pad.bottom + 8,
        ),
        child: BookScrubber(
          at: _at,
          ticks: _info?.ticks ?? const [],
          rtl: _info?.rtl ?? false,
          colors: colors,
          onJump: (v) => unawaited(jump('goToFraction', [v])),
        ),
      ),
    ),
  );

  Widget _backChip(BookTheme colors, EdgeInsets pad) {
    final (cfi, label) = _backTo!;
    return Positioned(
      bottom: pad.bottom + (_chrome ? 112 : _edge + 12),
      left: 0,
      right: 0,
      child: Center(
        child: ActionChip(
          avatar: Icon(Icons.undo, size: 18, color: colors.fg),
          label: Text(label, style: TextStyle(color: colors.fg)),
          backgroundColor: Color.alphaBlend(
            colors.fg.withValues(alpha: 0.08),
            colors.bg,
          ),
          onPressed: () {
            setState(() => _backTo = null);
            unawaited(_call('goTo', [cfi]));
          },
        ),
      ),
    );
  }
}
