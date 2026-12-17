import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/services/local_books/local_file_classifier.dart'
    show isBookFile;
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/utils/rescan_local_library.dart';
import 'package:mangayomi/modules/novel/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/novel/book_reader/book_curl.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/novel/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_scrubber.dart';
import 'package:mangayomi/modules/novel/book_reader/book_links.dart';
import 'package:mangayomi/modules/novel/book_reader/book_place.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';
import 'package:mangayomi/modules/novel/book_reader/book_speech.dart';
import 'package:mangayomi/modules/novel/book_reader/section_text.dart';
import 'package:mangayomi/modules/more/download_queue/download_ahead.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel/utils/chapter_finished.dart';
import 'package:mangayomi/modules/novel/utils/reading_time.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/read_aloud.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/services/web_chapter_html.dart'
    show rewriteImageSources;
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/extensions/others.dart' show FileFormatter;
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_identity.dart'
    show fileStamp, folderOf;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mangayomi/services/keep_awake.dart';

part 'book_reader_chrome.dart';
part 'book_reader_notes.dart';
part 'book_reader_speech.dart';

/// Where the next reader opened on that chapter should start: a saved
/// word's position, set by Vocabulary's Go to place.
({int chapterId, String cfi})? pendingBookPlace;

/// The reader for books (EPUB, Kindle, FB2) and web novels: foliate-js in a
/// WebView, with its page served by [BookServer] (`assets/reader`). The page
/// renders the book and the UI around its text; this widget draws the rest.
/// Linux has no WebView and keeps the old reader.
class BookReaderView extends ConsumerStatefulWidget {
  const BookReaderView({super.key, required this.chapterId});

  final int chapterId;

  @override
  ConsumerState<BookReaderView> createState() => BookReaderState();
}

/// What the page reports about the book once it is open.
class BookInfo {
  BookInfo(Map<String, dynamic> m)
    : toc = (m['toc'] as List? ?? const []).cast<Map>(),
      ticks = ticksIn(m),
      sectionIds = (m['sectionIds'] as List? ?? const []).cast<String>(),
      sectionHrefs = (m['sectionHrefs'] as List? ?? const []).cast<String>(),
      linear = (m['linear'] as List? ?? const []).cast<bool>(),
      starts = [
        for (final f in (m['starts'] as List? ?? const []).cast<num>())
          f.toDouble(),
      ],
      title = m['title'] as String? ?? '',
      language = m['language'] as String? ?? '',
      chinese = m['chinese'] == true,
      lastPage = m['lastPage'] as String?,
      rtl = m['dir'] == 'rtl',
      fixed = m['fixedLayout'] == true;

  final List<Map> toc;

  /// The contents down to the second level, placed along the book.
  List<BookTick> ticks;
  final List<String> sectionIds;

  /// Each section's path in the book file, empty where it has none.
  final List<String> sectionHrefs;

  /// Whether each section is in the reading order (notes are not).
  final List<bool> linear;

  /// Where each section starts, as a fraction of the book, then its end.
  final List<double> starts;
  final String title;

  /// The language the book declares: a BCP 47 tag, und or empty.
  final String language;

  /// Whether it is Chinese, whatever it declares.
  final bool chinese;
  final String? lastPage;
  final bool rtl;

  /// Whether its pages are laid out fixed, like a picture book's.
  final bool fixed;
}

class BookReaderState extends ConsumerState<BookReaderView>
    with WidgetsBindingObserver {
  late final NovelReaderController _controller;
  ProviderSubscription<Object?>? _controllerHold;

  // Kept for dispose, where ref no longer answers.
  late final BookReaderOptionsNotifier _options;
  late final ReadAloud _voice;
  late final Chapter _opened = _controller.chapter;
  late final Manga _manga = _opened.manga.value!;

  /// Whether this is a web novel, whose chapters are the sections, rather
  /// than a book file.
  late final bool _web =
      (_opened.archivePath ?? '').isEmpty && _manga.isLocalArchive != true;
  late final String _bookId = '${_opened.id}-${identityHashCode(this)}';

  /// Where a web chapter's pictures are fetched, once the server is up.
  String? _picturesAt;

  /// The book's rows in reading order: a book file's chapters, or every
  /// chapter of a web novel.
  List<Chapter> _rows = const [];
  BookServer? _server;
  String? _bookUrl;
  InAppWebViewController? _page;
  String? _failure;

  /// What keeps a local book from opening, with [_failure] its message.
  LocalFileProblem? _problem;

  /// The file being downloaded from iCloud, with its size when known.
  ({String path, int? size})? _downloading;
  bool _cancelled = false;
  bool _ready = false;
  bool _chrome = false;

  /// Whether a picture is being pinched over the page: what is drawn around
  /// the page steps aside.
  bool _pinching = false;
  BookInfo? _info;
  BookLookup? _lookup;

  /// The page curl the app draws over the page (iOS, Android).
  final _curl = GlobalKey<BookCurlState>();

  /// Counts lookups and closes, so a slow answer about Apple's dictionary
  /// can't act on a lookup that has ended.
  int _lookupSeq = 0;

  /// The chapter each section belongs to: its own, or the previous one.
  List<Chapter> _rowOfSection = const [];

  /// The page's last relocate message.
  Map<String, dynamic>? _at;
  Chapter? _row;
  Chapter? _historyRow;

  /// Where a jump (contents, search, a link, the scrubber) came from, and
  /// the pages turned since, which retire it after a few.
  (String cfi, String label)? _backTo;
  int _backMoves = 0;

  /// The search result the search bar is on, while it shows.
  int? _searchAt;

  /// Whether a footnote's card is open in the page.
  bool _footnote = false;
  bool _toldIncognito = false;

  /// The search bar and read aloud's, with their height, which the page keeps
  /// its text above.
  final _panelsKey = GlobalKey();
  double _panelsHeight = 0;

  /// The Undo for a deleted highlight, closed with the reader.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _undoBar;
  Timer? _saveTimer;
  final _stopwatch = Stopwatch();
  int? _discordSession;
  ({DateTime at, double f})? _paceFrom;

  final searchResults = ValueNotifier<BookSearch>(BookSearch());

  /// The EPUB's path, to read a section's text aloud.
  String? _epubPath;

  late final _webTexts = _WebTexts(
    ProviderScope.containerOf(context, listen: false),
  );
  late final _pageTexts = _PageTexts((i) => _askPage('sectionHtml', [i]));
  late final OpenReader _asReader = (finish: _markRead, shown: () => _row);

  /// Counts the asks to read aloud, so only the last one still loading starts.
  int _speechAsk = 0;

  /// Whether the page was turned away from the voice, or opened elsewhere.
  bool _voiceAway = false;

  /// Whether another screen covers the reader.
  bool _covered = false;
  late final List<StreamSubscription<Object>> _speechEvents;

  @override
  void initState() {
    super.initState();
    final controller = novelReaderControllerProvider(
      chapter: chapterRepository.getById(widget.chapterId),
    );
    // Listened to so its hold on the chapter lasts while the reader is open.
    _controllerHold = ref.listenManual(controller, (_, _) {});
    _controller = ref.read(controller.notifier);
    _options = ref.read(bookReaderOptionsProvider.notifier);
    _voice = ref.read(readAloudProvider.notifier);
    if (!_opened.manga.isLoaded) _opened.manga.loadSync();
    WidgetsBinding.instance.addObserver(this);
    _stopwatch.start();
    if (ref.read(keepScreenOnReaderStateProvider)) {
      KeepAwake.hold(KeepAwake.reading);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _volumeKeys();
      applyReaderOrientation(ref.read(readerOrientationStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
      downloadAhead(ref, _opened);
    });
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    }
    _discordSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, _opened);
    final tts = NovelTtsService.instance;
    _speechEvents = [
      tts.paragraphIndexStream.listen((_) => _showSpoken()),
      tts.wordProgressStream.listen((_) => _showSpoken()),
      tts.stateStream.listen((_) => _volumeKeys()),
    ];
    ref.listenManual(readAloudProvider, (_, now) {
      if (now == null) unawaited(_call('ttsClear'));
    });
    // Not once the page asks for it: its own loading takes a while.
    if (_web) _webTexts.of(_opened).ignore();
    unawaited(_prepare());
  }

  final _pageDeaths = <DateTime>[];

  /// Reloads a page the system killed, unless it keeps dying: a book too big
  /// for memory would reload forever.
  void _pageGone(InAppWebViewController controller) {
    final now = DateTime.now();
    _pageDeaths
      ..removeWhere((t) => now.difference(t) > const Duration(minutes: 1))
      ..add(now);
    if (!mounted) return;
    if (_pageDeaths.length < 3) {
      setState(() => _ready = false);
      _awaitReady();
      return unawaited(controller.reload());
    }
    setState(() => _failure = context.l10n.book_cannot_open_now);
  }

  /// The page's own 'ready' message, which a page that failed to load never
  /// sends.
  Timer? _readyTimer;

  /// Gives the page half a minute from here: a slow device may need longer in
  /// all, so each step of the load starts it over.
  void _awaitReady() {
    _readyTimer?.cancel();
    _readyTimer = Timer(
      const Duration(seconds: 30),
      // iOS holds the page still while the app is away.
      () => appIsHidden ? _awaitReady() : _loadFailed('no ready message'),
    );
  }

  void _loadFailed(String why) {
    if (_ready || _failure != null || !mounted) return;
    _readyTimer?.cancel();
    AppLogger.log('book reader: page load: $why', logLevel: LogLevel.error);
    setState(() => _failure = context.l10n.book_cannot_open_now);
  }

  /// Starts again with a new server, page and web view: the old server may
  /// be gone.
  void _retry() {
    _pageDeaths.clear();
    _sentOptions = null;
    _readyTimer?.cancel();
    _cancelled = false;
    setState(() {
      _failure = null;
      _problem = null;
      _downloading = null;
      _ready = false;
      _server = null;
      _page = null;
    });
    unawaited(_prepare());
  }

  Future<void> _prepare() async {
    try {
      final server = await BookServer.instance;
      if (_web) {
        _rows = _manga.getChapterListForReading(current: _opened);
      } else if ((_opened.archivePath ?? '').isEmpty) {
        // A book that came by sync, whose file this device has not found.
        setState(() {
          _problem = LocalFileProblem.folderNotSetUp;
          _failure = context.l10n.book_folder_not_set_up(
            folderOf(_manga.link ?? ''),
          );
        });
        return;
      } else {
        final located = await openLocalFile(
          _opened.archivePath!,
          onSlow: (path, size) {
            if (mounted && !_cancelled) {
              setState(() => _downloading = (path: path, size: size));
            }
          },
        );
        if (_cancelled || !mounted) return;
        final problem = located.problem;
        if (problem != null) {
          setState(() {
            _downloading = null;
            _problem = problem;
            _failure = localFileProblemMessage(
              context.l10n,
              problem,
              located.folder,
            );
          });
          return;
        }
        final path = located.path;
        // A file replaced since the scan has other sections than its rows.
        if (fileChangedSinceScan(_opened.fileStamp, await _stampOf(path))) {
          await rescanLocalLibrary(ref);
        }
        _rows =
            chapterRepository
                .getAllByMangaId(_manga.id)
                .where((c) => c.archivePath == _opened.archivePath)
                .toList()
              ..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));
        if (!mounted) return; // gone meanwhile: nothing would unregister it
        _bookUrl = server.register(_bookId, File(path));
        if (path.toLowerCase().endsWith('.epub')) _epubPath = path;
      }
      if (_web) _picturesAt = server.registerPictures(_bookId, _picture);
      if (_rows.isEmpty) _rows = [_opened];
      if (mounted) {
        setState(() {
          _downloading = null;
          _server = server;
        });
      }
    } catch (e, st) {
      AppLogger.log('book reader: $e\n$st', logLevel: LogLevel.error);
      if (mounted) {
        setState(() => _failure = context.l10n.book_cannot_open_now);
      }
    }
  }

  Future<String> _stampOf(String path) async {
    try {
      final stat = await File(path).stat();
      return fileStamp(stat.size, stat.modified.millisecondsSinceEpoch);
    } catch (_) {
      return '';
    }
  }

  /// Gives up waiting for the download and leaves the reader.
  void _cancelDownload() {
    final path = _downloading?.path;
    _cancelled = true;
    if (path != null) unawaited(LocalDirectoryAccess.cancelDownload(path));
    context.pop();
  }

  Future<void> _openFolderSettings() async {
    await _coveredBy(context.push('/downloads'));
    if (mounted) _retry();
  }

  Future<void> _removeFromLibrary() async {
    await mangaRepository.save(
      _manga
        ..favorite = false
        ..dateAdded = 0,
    );
    if (mounted) context.pop();
  }

  /// The message and what can be done about it, when the book can't open.
  Widget _failureView(BookTheme colors) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _failure!,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.fg),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                if (_problem == LocalFileProblem.folderNotSetUp)
                  TextButton(
                    onPressed: _openFolderSettings,
                    child: Text(l10n.set_up_folders),
                  ),
                if (_problem == LocalFileProblem.folderUnreachable)
                  TextButton(
                    onPressed: _openFolderSettings,
                    child: Text(l10n.repick_folder),
                  ),
                if (_problem == LocalFileProblem.missing) ...[
                  if (_manga.favorite == true)
                    TextButton(
                      onPressed: _removeFromLibrary,
                      child: Text(l10n.remove_from_library),
                    ),
                  TextButton(
                    onPressed: () => unawaited(
                      _coveredBy(
                        context.push('/manga-reader/detail', extra: _manga.id),
                      ),
                    ),
                    child: Text(l10n.details),
                  ),
                ],
                TextButton(onPressed: _retry, child: Text(l10n.retry)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The spinner, with the download's name and size and a way out when the
  /// book is coming from iCloud.
  Widget _loadingView(BookTheme colors) {
    final l10n = context.l10n;
    final download = _downloading;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: colors.faint),
          if (download != null) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                download.size == null
                    ? l10n.book_downloading_name(p.basename(download.path))
                    : l10n.book_downloading(
                        p.basename(download.path),
                        download.size!.formattedFileSize(),
                      ),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.fg),
              ),
            ),
            TextButton(onPressed: _cancelDownload, child: Text(l10n.cancel)),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // The page
  // -------------------------------------------------------------------------

  void _hideChrome() {
    if (_chrome) setState(() => _chrome = false);
  }

  void _closeLookup() {
    _lookupSeq++;
    _showLookup(null);
    unawaited(_call('endLookup'));
  }

  /// Opens or closes the lookup card; the voice waits for it to close.
  void _showLookup(BookLookup? lookup) {
    setState(() => _lookup = lookup);
    final voice = NovelTtsService.instance;
    lookup == null ? voice.goOn() : voice.wait();
  }

  /// The options the page was last sent, as JSON.
  String? _sentOptions;
  Timer? _metricsTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce Motion, among others, changes what the page is told: the app's
    // curl is off with it (_appCurl).
    _sendOptions();
  }

  /// Sends the options to the page only when they changed. Each change lays
  /// the book out again, so repeats (app-only options, rebuilds, a keyboard
  /// animating) are skipped.
  void _sendOptions() {
    if (!_ready || !mounted) return;
    final options = _pageOptions();
    final json = jsonEncode(options);
    if (json == _sentOptions) return;
    _sentOptions = json;
    unawaited(_call('setOptions', [options]));
    _curl.currentState?.changed();
  }

  /// Whether the app draws the page curl, over a capture of the page: on
  /// iOS and Android, for pages that reflow, unless the system asks for
  /// less motion. The page script decides the same (appCurl in reader.js).
  bool _appCurl(BookReaderOptions o) =>
      appCurl &&
      o.pageTurn == 'curl' &&
      o.view(_web) != 'scrolled' &&
      _info?.fixed != true &&
      !ShioriMotion.reducedOf(context);

  /// The web view as it shows now, for the curl: at twice the page's
  /// resolution at most, which is plenty for a page in motion.
  Future<ui.Image?> _capturePage() async {
    final page = _page;
    if (page == null || !mounted) return null;
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.devicePixelRatioOf(context);
    try {
      final bytes = await page.takeScreenshot(
        screenshotConfiguration: ScreenshotConfiguration(
          compressFormat: CompressFormat.JPEG,
          quality: 90,
          snapshotWidth: width * (scale > 2 ? 2 / scale : 1),
        ),
      );
      if (bytes == null) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } catch (e) {
      AppLogger.log('book reader: capture: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  /// Turns the page at once, under the curl; whether there was one.
  Future<bool> _turnNow(bool forward) async {
    try {
      final result = await _page?.callAsyncJavaScript(
        functionBody: 'return await globalThis.reader.turnNow(forward)',
        arguments: {'forward': forward},
      );
      return result?.value == true;
    } catch (e) {
      AppLogger.log('book reader: turn: $e', logLevel: LogLevel.warning);
      return false;
    }
  }

  /// Calls the page and waits for its answer.
  Future<dynamic> _askPage(String name, [List<Object?> args = const []]) async {
    try {
      final result = await _page?.callAsyncJavaScript(
        functionBody: 'return await globalThis.reader[name](...args)',
        arguments: {'name': name, 'args': args},
      );
      return result?.value;
    } catch (e) {
      AppLogger.log('book reader: $name: $e', logLevel: LogLevel.warning);
      return null;
    }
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
    // Safe areas without the keyboard, which only ever covers a sheet.
    final pad = MediaQuery.viewPaddingOf(context);
    final l10n = context.l10n;
    return {
      ...ref.read(bookReaderOptionsProvider).forPage(web: _web),
      'nativeCurl': _appCurl(ref.read(bookReaderOptionsProvider)),
      'reducedMotion': ShioriMotion.reducedOf(context),
      // Scaled by the system text size.
      'fontSize':
          (ref.read(bookReaderOptionsProvider).fontSize *
                  MediaQuery.textScalerOf(context).scale(16) /
                  16)
              .round(),
      'insets': {
        'top': pad.top + _edge,
        'bottom': pad.bottom + _edge + _panelsHeight,
        'left': pad.left,
        'right': pad.right,
      },
      'labels': {
        'copy': l10n.book_copy,
        'lookup': l10n.book_lookup,
        'translate': l10n.book_translate,
        'highlight': l10n.book_highlight,
        'note': l10n.book_note,
        'delete': l10n.delete,
        'goToNote': l10n.book_go_to_note,
        'retry': l10n.retry,
        'slow': l10n.book_chapter_slow,
        'close': l10n.close,
        'underline': l10n.book_underline,
        if (NovelTtsService.instance.isSupported)
          'readAloud': l10n.book_read_aloud,
        'colors': {
          'yellow': l10n.book_color_yellow,
          'green': l10n.book_color_green,
          'blue': l10n.book_color_blue,
          'pink': l10n.book_color_pink,
          'purple': l10n.book_color_purple,
        },
      },
    };
  }

  /// Where to open: see [openingPlace].
  Map<String, dynamic> _openingPlace() {
    final row = _at == null ? _opened : _row ?? _opened;
    String? pending;
    if (pendingBookPlace case (:final chapterId, :final cfi)
        when chapterId == row.id) {
      pendingBookPlace = null;
      pending = cfi;
    }
    // On the chapter being read aloud, where the voice is.
    final voice = ref.read(readAloudProvider)?.row.id == row.id
        ? ref.read(readAloudProvider.notifier).place
        : null;
    if (_at == null) _voiceAway = voice == null || pending != null;
    return openingPlace(
      at: _at,
      pendingCfi: pending,
      index: _rows.indexWhere((r) => r.id == row.id),
      section: row.url ?? '',
      web: _web,
      saved: voice ?? _positionOf(row),
      lastPageRead: row.lastPageRead,
      fresh: !_rows.any(
        (r) =>
            r.isRead == true ||
            r.position != null ||
            (double.tryParse(r.lastPageRead ?? '') ?? 0) > 0,
      ),
    );
  }

  Future<void> _open() async {
    final place = _openingPlace();
    final annotations = [
      for (final (i, row) in _rows.indexed)
        for (final a in decodeAnnotations(row.annotations))
          if (!a.deleted) {...a.toJson(), 'index': i},
    ];
    final options = _pageOptions();
    _sentOptions = jsonEncode(options);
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
        'options': options,
      },
    ]);
  }

  /// Handles every message from the page; the return value is its reply.
  Future<Object?> _onMessage(List<dynamic> args) async {
    if (args.isEmpty || args.first is! Map || !mounted) return null;
    final m = Map<String, dynamic>.from(args.first as Map);
    // What the page looks like changed: the curl captures it again.
    // (Not chrome or edgeTap: the app's bars are not in the page.)
    if (const {
      'relocate',
      'annotation',
      'menu',
      'footnote',
      'lookup',
      'lookupClose',
    }.contains(m['type'])) {
      _curl.currentState?.changed();
    }
    switch (m['type']) {
      case 'curl':
        _curl.currentState?.onMessage(m);
      case 'ready':
        _readyTimer?.cancel();
        _resetOverlays();
        unawaited(_open());
      case 'opened':
        _onOpened(m);
      case 'ticks':
        setState(() => _info?.ticks = ticksIn(m));
      case 'failed':
        final format = unsupportedBookFormat(_opened.archivePath ?? '');
        setState(
          () => _failure = format == null
              ? context.l10n.book_cannot_open('${m['message']}')
              : context.l10n.book_format_unsupported(format, '${m['message']}'),
        );
      case 'relocate':
        _onRelocate(m);
      case 'chrome':
        setState(() => _chrome = !_chrome);
      case 'menu' || 'edgeTap':
        _hideChrome();
      case 'pinch':
        setState(() {
          _pinching = m['on'] == true;
          if (_pinching) _chrome = false;
        });
      case 'footnote':
        _footnote = m['open'] == true;
        setState(() {});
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
        if (uri != null && opensOutsideApp(uri)) {
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
        }
      case 'jumped':
        _setBack({
          'cfi': m['cfi'],
          if (m['page'] != null) 'printPage': '${m['page']}',
        });
      case 'image':
        final url = m['url'] as String?;
        // Only a web chapter's pictures are fetched; a book file's stay inside it.
        final data = url == null
            ? base64Decode('${m['data']}')
            : _web
            ? await _picture(url)
            : null;
        if (data != null && mounted) {
          showBookImage(
            context,
            data,
            ref.read(bookReaderOptionsProvider).colors,
            from: switch (m['at']) {
              {'scale': final num scale, 'x': final num x, 'y': final num y} =>
                (
                  center: Offset(x.toDouble(), y.toDouble()),
                  scale: scale.toDouble(),
                ),
              _ => null,
            },
          );
        }
      case 'copy':
        await Clipboard.setData(ClipboardData(text: '${m['text']}'));
        if (mounted) botToast(context.l10n.book_copied, second: 2);
      case 'lookup':
        final seq = ++_lookupSeq;
        final lookup = BookLookup.fromPage(
          m,
          manga: _manga,
          row: _rowAt((m['index'] as num?)?.toInt()),
        );
        if (lookup.term.isEmpty) return null;
        // The dictionary side, with iOS Dictionary chosen, may be Apple's.
        if (ref.read(bookReaderOptionsProvider).lookupSide == 'dictionary' &&
            await appleDictionaryFirst(ref, lookup)) {
          if (seq == _lookupSeq && mounted) {
            _showLookup(null);
            unawaited(_call('endLookup'));
            unawaited(lookupChannel<void>('showDefinition', lookup.term));
          }
        } else if (seq == _lookupSeq && mounted) {
          _showLookup(lookup);
        }
      case 'lookupClose':
        _lookupSeq++;
        _showLookup(null);
      case 'readFrom':
        unawaited(
          _readFrom(
            (m['index'] as num?)?.toInt(),
            '${m['before'] ?? ''}',
            '${m['after'] ?? ''}',
          ),
        );
      case 'ttsAway':
        setState(() => _voiceAway = m['away'] == true);
      case 'prefetch':
        final o = ref.read(bookReaderOptionsProvider);
        prefetchLookup(
          '${m['text'] ?? ''}',
          '${m['context'] ?? ''}',
          '${m['lang'] ?? ''}',
          o,
          translateTarget(o),
          at: (m['contextAt'] as num?)?.toInt(),
        );
      case 'note':
        await _editNote(Map<String, dynamic>.from(m['annotation'] as Map));
      case 'highlightStyle':
        ref
            .read(bookReaderOptionsProvider.notifier)
            .set(
              (o) => o
                ..highlightColor = '${m['color'] ?? o.highlightColor}'
                ..highlightUnderline = m['underline'] == true,
            );
      case 'annotation':
        final a = Map<String, dynamic>.from(m['annotation'] as Map);
        _storeAnnotation(a);
        if (m['op'] == 'delete' && a['kind'] == 'highlight') _offerUndo(a);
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
          all: m['all'] != false,
        );
      case 'section':
        return _sectionHtml((m['index'] as num).toInt());
      case 'error':
        AppLogger.log(
          'book reader page: ${m['message']}\n${m['stack'] ?? ''}',
          logLevel: LogLevel.error,
        );
      case 'stall':
        // Also in the device log on iOS, which can be read over USB.
        final line = '[book reader] page busy ${m['ms']} ms after ${m['last']}';
        AppLogger.log(line, logLevel: LogLevel.warning);
        unawaited(lookupChannel<void>('log', line));
    }
    return null;
  }

  /// Drops what the page showed before it was loaded again: it has none of
  /// these now.
  void _resetOverlays() {
    _lookupSeq++;
    searchResults.value = BookSearch();
    setState(() {
      _footnote = false;
      _pinching = false;
      _searchAt = null;
      _backTo = null;
    });
    _showLookup(null);
    _curl.currentState?.changed();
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
    // Sections before the first chapter (a cover) count as the first chapter.
    setState(() {
      _info = info;
      _rowOfSection = rows;
      _ready = true;
    });
    unawaited(_takeDetails(info.title, '${m['author'] ?? ''}'));
    _meetVoice();
    _sendOptions(); // the phone may have been turned meanwhile
    // CI's simulator run looks for this line to know the book it passed in
    // opened (Dart can't read environment variables on iOS).
    if (kDebugMode) {
      debugPrint(
        '[book reader] opened "${info.title}": ${info.sectionIds.length} '
        'sections; ${_rows.map((r) => r.name).join(' | ')}',
      );
    }
  }

  /// Saves a Kindle or FB2 book's title, author and cover, which only the
  /// page can read.
  Future<void> _takeDetails(String title, String author) async {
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
    // Fill in only what the title lacks, on the title as stored now (a scan or
    // a sync may have changed it).
    final manga = _manga.id == null
        ? null
        : mangaRepository.findById(_manga.id!);
    if (manga == null) return;
    var changed = false;
    // A book on its own in the folder that the scan named after its file.
    final link = manga.link ?? '';
    if (title.isNotEmpty &&
        isBookFile(link) &&
        manga.name == p.basenameWithoutExtension(link)) {
      manga.name = title;
      changed = true;
    }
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

  /// Opens the chapter at its source, to pass a site check or sign in before
  /// retrying.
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
    await _coveredBy(
      context.push(
        '/mangawebview',
        extra: {
          'url': url,
          'sourceId': source.id.toString(),
          'title': row.name ?? '',
        },
      ),
    );
    if (mounted) unawaited(_call('retry'));
  }

  Chapter _rowAt(int? index) =>
      index != null && index >= 0 && index < _rowOfSection.length
      ? _rowOfSection[index]
      : _row ?? _opened;

  /// Why the page moved, when it was by reading on rather than by a jump or a
  /// new layout.
  static const _reading = {'page', 'scroll', 'snap'};

  void _onRelocate(Map<String, dynamic> m) {
    final index = (m['index'] as num?)?.toInt();
    final row = _rowAt(index);
    final from = _row;
    final reading = _reading.contains(m['reason']);
    if (from != null && row.id != from.id) _save(); // the place it leaves
    // A chapter that did not load has not been read.
    if (from != null &&
        reading &&
        row.id != from.id &&
        _at?['failed'] != true) {
      final i = _rows.indexWhere((r) => r.id == from.id);
      if (i >= 0 && i + 1 < _rows.length && _rows[i + 1].id == row.id) {
        _markRead(from);
      }
    }
    // Its last screen finishes it too, unless a turn back came upon it.
    final ahead = _fractionOf(m) > _fractionOf(_at);
    if (reading &&
        (m['atEnd'] == true || m['sectionEnd'] == true && ahead) &&
        m['failed'] != true) {
      _markRead(row);
    }
    if (reading && row.id != from?.id) downloadAhead(ref, row);
    if (reading) _learnPace(m);
    setState(() {
      _at = m;
      _row = row;
      if (!reading) return;
      _chrome = false;
      // Read on a few pages and the way back is no longer wanted.
      if (_backTo != null && ++_backMoves > 3) _backTo = null;
    });
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), _save);
  }

  static double _fractionOf(Map<String, dynamic>? m) =>
      (m?['fraction'] as num?)?.toDouble() ?? 0;

  /// Estimates the reading pace from progress between page turns.
  void _learnPace(Map<String, dynamic> m) {
    final f = _fractionOf(m);
    final total = ((m['location'] as Map?)?['total'] as num?)?.toDouble() ?? 0;
    final now = DateTime.now();
    final from = _paceFrom;
    _paceFrom = (at: now, f: f);
    if (from == null || total <= 0) return;
    final options = ref.read(bookReaderOptionsProvider);
    // Kept in memory; saved with the position on leaving.
    options.pace = learnPace(
      options.pace,
      (f - from.f) * total * 1500,
      now.difference(from.at).inMilliseconds / 1000,
    );
  }

  /// Chapters finished in this viewing: their position stays at the start.
  final _finished = <int>{};

  /// Marks [row] read and puts its position back at the start, so it opens
  /// from the beginning next time; its position is not saved again until
  /// the reader is opened anew.
  void _markRead(Chapter row) {
    final id = row.id;
    if (_controller.incognitoMode || id == null) return;
    _finished.add(id);
    finishChapter(ref, row, web: _web);
  }

  Map<String, dynamic>? _positionOf(Chapter row) {
    try {
      return jsonDecode(row.position ?? '') as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Saves the position on its chapter: the exact spot, the fraction of the
  /// book, the print page and, for older versions, the fraction of the
  /// chapter's own section. A chapter that did not load keeps the one it has.
  void _save() {
    _saveTimer?.cancel();
    final at = _at;
    final row = _row;
    if (at == null || row == null || _controller.incognitoMode) return;
    if (at['failed'] == true) return;
    if (_historyRow?.id != row.id) {
      _historyRow = row;
      unawaited(_controller.setHistoryUpdate(of: row));
    }
    final cfi = at['stored'] ?? at['cfi'];
    if (cfi is! String || cfi.isEmpty || _finished.contains(row.id)) return;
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
    writeChapter(row, (c) {
      c.position = position;
      if (own && c.isRead != true) c.lastPageRead = sectionAt;
    });
  }

  /// Whether the end-of-book sheet is showing, so turning past the end again
  /// doesn't open another.
  bool _ending = false;

  void _onEnd() {
    if (_at?['failed'] != true) _markRead(_rows.last);
    if (!mounted || _ending) return;
    _ending = true;
    // A chapter that came while this one was read.
    Chapter? newer() {
      final now = mangaRepository.findById(_manga.id!);
      final all = now?.getChapterListForReading(current: _rows.last) ?? [];
      return all.skipWhile((c) => c.id != _rows.last.id).skip(1).firstOrNull;
    }

    unawaited(
      showBookEnd(
        context,
        next: _web ? newer() : nextBookAfter(_rows, _opened, _manga.id),
        onNext: (next) {
          ReaderChapterNavigation.markNavigatingToChapter();
          context.pushReplacement('/novelReaderView', extra: next.id);
        },
      ).whenComplete(() => _ending = false),
    );
  }

  /// A web chapter's image, which the page can't fetch itself: through the
  /// app's image cache and client, with the source's headers.
  Future<Uint8List?> _picture(String url) async {
    final manga = _manga;
    try {
      return await CustomExtendedNetworkImageProvider(
        url,
        headers: _web
            ? ref.read(
                headersProvider(
                  source: manga.source!,
                  lang: manga.lang!,
                  sourceId: manga.sourceId,
                ),
              )
            : null,
        timeLimit: const Duration(seconds: 20),
        printError: false,
      ).getNetworkImageData();
    } catch (e) {
      AppLogger.log('book reader: picture: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  Future<String> _sectionHtml(int index) async {
    final row = _rows[index];
    final text = await _webTexts.of(row);
    final pictures = _picturesAt;
    // Through the app, which sends the source's headers; a downloaded
    // chapter's pictures are inline already.
    final html = pictures == null
        ? text
        : await rewriteImageSources(text, (src) async {
            final scheme = Uri.tryParse(src)?.scheme;
            return scheme == 'http' || scheme == 'https'
                ? '$pictures${Uri.encodeQueryComponent(src)}'
                : null;
          });
    final title = const HtmlEscape().convert(row.name ?? '');
    return '<!DOCTYPE html><html><head><meta charset="utf-8"><title>$title</title></head><body>$html</body></html>';
  }

  // -------------------------------------------------------------------------
  // Highlights, notes, bookmarks
  // -------------------------------------------------------------------------

  /// Puts back a deleted annotation, in the chapter (or section) at
  /// [a]'s index.
  void restoreAnnotation(Map<String, dynamic> a) {
    if (!mounted) return;
    final back = {
      ...a,
      'deleted': false,
      'updated': DateTime.now().millisecondsSinceEpoch,
    };
    _storeAnnotation(back);
    unawaited(_call('addAnnotation', [back]));
  }

  String get bookTitle =>
      _info?.title.isNotEmpty == true ? _info!.title : _manga.name ?? '';

  String rowName(int index) =>
      index >= 0 && index < _rows.length ? _rows[index].name ?? '' : '';

  /// All highlights and bookmarks not deleted, with their chapter's index.
  List<(BookAnnotation, int)> get annotations => [
    for (final (i, row) in _rows.indexed)
      for (final a in decodeAnnotations(row.annotations))
        if (!a.deleted) (a, i),
  ];

  // -------------------------------------------------------------------------
  // Moving about
  // -------------------------------------------------------------------------

  String _hereLabel(Map<String, dynamic> at) {
    final current = ((at['location'] as Map?)?['current'] as num?)?.toInt();
    final page = at['printPage'] ?? (current == null ? null : current + 1);
    return page == null
        ? context.l10n.book_back
        : context.l10n.book_back_to_page('$page');
  }

  void _setBack(Map<String, dynamic> from) {
    final cfi = from['cfi'];
    if (cfi is String) {
      setState(() {
        _backTo = (cfi, _hereLabel(from));
        _backMoves = 0;
      });
    }
  }

  /// Jumps (contents, search, bookmarks, the scrubber) remember where they
  /// came from.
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

  /// Searches the book. For a web novel only the loaded chapters are searched
  /// unless [all] is set; the rest are fetched from the source, one request
  /// each.
  void search(String query, {bool all = false}) {
    searchResults.value = BookSearch(query: query);
    setState(() => _searchAt = null);
    unawaited(_call('search', [query, all]));
  }

  void clearSearch() {
    searchResults.value = BookSearch();
    setState(() => _searchAt = null);
    unawaited(_call('clearSearch'));
  }

  /// Goes to search result [i] and shows the search bar; the [first] from
  /// the results remembers the way back.
  void showHit(int i, {bool first = false}) {
    final hits = [for (final s in searchResults.value.sections) ...s.hits];
    if (i < 0 || i >= hits.length) return;
    setState(() {
      _searchAt = i;
      _chrome = false;
    });
    final cfi = hits[i].cfi;
    unawaited(first ? jump('showHit', [cfi]) : _call('showHit', [cfi]));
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
      jump('goToStored', [a.cfi, index, a.id]);

  /// Runs [push] with the volume keys and brightness back to the system's
  /// while another screen covers the reader.
  Future<void> _coveredBy(Future<Object?> push) async {
    _covered = true;
    _volumeKeys();
    applyReaderScreenBrightness(-1);
    await push;
    if (!mounted) return;
    _covered = false;
    _volumeKeys();
    applyReaderScreenBrightness(ref.read(readerScreenBrightnessStateProvider));
  }

  /// Has the volume buttons turn the pages, where the setting says so. They
  /// change the volume while the voice reads, or only waits for the lookup
  /// card, and under another screen or app.
  void _volumeKeys() {
    final voice = NovelTtsService.instance;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (voice.state == TtsState.playing ||
        voice.waiting ||
        _covered ||
        lifecycle != null && lifecycle != AppLifecycleState.resumed ||
        !ref.read(volumeKeysPagingStateProvider)) {
      VolumeKeys.disable();
      return;
    }
    VolumeKeys.enable((up) {
      if (!mounted) return;
      final inverted = ref.read(volumeKeysInvertedStateProvider);
      final forward = inverted ? up : !up;
      if (_curl.currentState case final curl?) {
        curl.turnPage(forward: forward, rtl: _info?.rtl ?? false);
      } else {
        unawaited(_call(forward ? 'next' : 'prev'));
      }
    });
  }

  // -------------------------------------------------------------------------
  // Lifecycle
  // -------------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final keepOn = ref.read(keepScreenOnReaderStateProvider);
    _volumeKeys();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopwatch.stop();
      if (keepOn) KeepAwake.release(KeepAwake.reading);
      // iOS may kill the app in the background, without calling dispose.
      _addReadingTime();
      _save();
      _saveOptions();
      applyReaderScreenBrightness(-1);
    } else if (state == AppLifecycleState.resumed) {
      _stopwatch.start();
      if (keepOn) KeepAwake.hold(KeepAwake.reading);
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
      _showSpoken();
      if (_readyTimer?.isActive ?? false) _awaitReady();
      if (_web) unawaited(_call('retry'));
    }
  }

  @override
  void didChangeMetrics() {
    // Rotation or window resizing moves the safe areas the page avoids. An
    // animation (the keyboard) reports every frame, so only the last counts.
    _metricsTimer?.cancel();
    _metricsTimer = Timer(const Duration(milliseconds: 150), _sendOptions);
  }

  @override
  void didChangePlatformBrightness() {
    // The Auto theme follows the system's light or dark mode.
    if (ref.read(bookReaderOptionsProvider).theme != 'auto') return;
    setState(() {});
    _sendOptions();
  }

  /// Adds the time read since the last call to the history, with the current
  /// chapter, or the last one that did load; [always] writes the chapter even
  /// with no time to add.
  void _addReadingTime({bool always = false}) {
    final seconds = _stopwatch.elapsed.inSeconds;
    if (seconds == 0 && !always) return;
    _stopwatch.reset(); // running or not, it stays so
    final row = (_at?['failed'] == true ? _historyRow : _row) ?? _opened;
    // The only history write: one from _save at the same time made two rows.
    _historyRow = row;
    unawaited(_controller.setHistoryUpdate(elapsedSeconds: seconds, of: row));
  }

  /// setState for the read-aloud extension (book_reader_speech.dart), which
  /// can't call the protected original.
  void _setState(VoidCallback change) => setState(change);

  /// Saves the reading pace learned in this session.
  void _saveOptions() => _options.persist();

  @override
  void dispose() {
    _stopwatch.stop();
    _controllerHold?.close();
    _metricsTimer?.cancel();
    _readyTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _addReadingTime(always: true);
    _save();
    _saveOptions();
    // After the save above, which may be what marks this chapter read.
    unawaited(PendingDownloadDeletions.flush());
    _server?.unregister(_bookId);
    searchResults.dispose();
    for (final e in _speechEvents) {
      unawaited(e.cancel());
    }
    _pageTexts.close();
    NovelTtsService.instance.goOn();
    _voice.detach(_asReader);
    _undoBar?.close();
    // On a switch to another book the new reader already owns volume keys,
    // orientation, brightness and the system bars.
    final switching = ReaderChapterNavigation.consume();
    if (!switching) {
      VolumeKeys.disable();
      releaseReaderOrientation();
      applyReaderScreenBrightness(-1);
      if (isDesktop) {
        setFullScreen(value: false);
      } else {
        restoreSystemUI();
      }
    }
    final session = _discordSession;
    if (session != null) unawaited(discordRpc?.endReaderSession(session));
    if (!switching) KeepAwake.release(KeepAwake.reading);
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Drawing
  // -------------------------------------------------------------------------

  static const double _edge = 30;
  static const double _statusHit = 44;

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(bookReaderOptionsProvider);
    ref.listen(bookReaderOptionsProvider, (_, _) => _sendOptions());
    ref.watch(readAloudProvider); // for _spoken
    // The Aa panel's brightness, as it is dragged.
    ref.listen(
      readerScreenBrightnessStateProvider,
      (_, v) => applyReaderScreenBrightness(v),
    );
    ref.listen(fullScreenReaderStateProvider, (_, on) {
      if (isDesktop) return;
      on
          ? SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive)
          : restoreSystemUI();
    });
    final colors = options.colors;
    final pad = MediaQuery.viewPaddingOf(context);
    final server = _server;
    final faint = colors.faint;
    final text = context.shiori.text.meta.copyWith(color: faint, height: 1.2);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measurePanels());
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // Back closes the lookup card, a footnote and the search bar first.
      child: PopScope(
        canPop: _lookup == null && !_footnote && _searchAt == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_lookup != null) return _closeLookup();
          if (_footnote) {
            setState(() => _footnote = false);
            unawaited(_call('hideMenu'));
            return;
          }
          clearSearch();
        },
        child: Scaffold(
          backgroundColor: colors.bg,
          body: Stack(
            children: [
              if (server != null && _failure == null)
                Positioned.fill(child: _webView(server)),
              // Touches go through to the page, which reports its drags.
              if (server != null && _failure == null && _appCurl(options))
                Positioned.fill(
                  child: IgnorePointer(
                    child: BookCurl(
                      key: _curl,
                      paper: colors.bg,
                      capture: _capturePage,
                      turn: _turnNow,
                    ),
                  ),
                ),
              if (!_ready && _failure == null) _loadingView(colors),
              if (_failure != null) _failureView(colors),
              if (_ready && !_chrome && !_pinching)
                Positioned(
                  top: pad.top,
                  left: pad.left + 44,
                  right: pad.right + 44,
                  height: _edge,
                  child: IgnorePointer(child: _runningHead(text)),
                ),
              if (_ready && !_chrome && !_pinching && _at?['bookmark'] != null)
                _ribbon(colors, pad),
              if (_ready && !_pinching)
                Positioned(
                  bottom: pad.bottom,
                  left: pad.left + 20,
                  right: pad.right + 20,
                  height: _statusHit,
                  child: _statusLine(options, text),
                ),
              _topBar(colors, pad),
              if (_ready) _bottomBar(colors, pad),
              _bottomStack(colors, pad),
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
      _awaitReady();
      controller.addJavaScriptHandler(
        handlerName: 'reader',
        callback: _onMessage,
      );
    },
    onProgressChanged: (controller, progress) {
      if (_readyTimer?.isActive ?? false) _awaitReady();
    },
    shouldOverrideUrlLoading: (controller, action) async {
      final url = action.request.url?.toString() ?? '';
      // Only the reader's page and its frames load here; other URLs open
      // outside the app.
      final ours = server.page(web: _web);
      if (url.startsWith('${ours.scheme}://${ours.host}:${ours.port}/') ||
          url.startsWith('blob:') ||
          url.startsWith('about:') ||
          url.startsWith('data:')) {
        return NavigationActionPolicy.ALLOW;
      }
      // A frame embedded in a book (a video) stays empty; only a top-level
      // navigation is a link the reader followed.
      final uri = Uri.tryParse(url);
      if (uri != null && action.isForMainFrame && opensOutsideApp(uri)) {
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
    onReceivedError: (controller, request, error) {
      if (request.isForMainFrame ?? true) _loadFailed(error.description);
    },
    onReceivedHttpError: (controller, request, response) {
      if (request.isForMainFrame ?? true) {
        _loadFailed('HTTP ${response.statusCode}');
      }
    },
    // The system killed the page to free memory: reload it at the same place.
    onWebContentProcessDidTerminate: _pageGone,
    onRenderProcessGone: (controller, detail) => _pageGone(controller),
  );
}
