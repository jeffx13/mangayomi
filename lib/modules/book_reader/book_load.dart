import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/book_reader/book_server.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/book_reader/own_fonts.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart' show appIsHidden;
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart'
    show localScanProvider;
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/txt_book.dart';
import 'package:mangayomi/services/sync/storage/book_files.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart'
    show fileStamp, folderOf;
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/log/logger.dart';

class BookLoad {
  BookLoad(this.book, this.ref, {required this.changed});

  final OpenBook book;
  final WidgetRef ref;
  final VoidCallback changed;

  BookServer? server;

  String? url;

  /// The headline of why the book can't be shown, what to do under it, and
  /// the cause behind Details.
  String Function(AppLocalizations l10n)? failure;
  String Function(AppLocalizations l10n)? advice;
  String? cause;

  LocalFileProblem? problem;

  /// The file being downloaded from iCloud, with its size when known.
  ({String path, int? size})? downloading;

  /// How much of a book from one's storage is in, when it says.
  double? fetched;
  final _callOff = Completer<void>();

  bool ready = false;

  bool _cancelled = false;
  bool _closed = false;
  late final String _id = '${book.opened.id}-${identityHashCode(this)}';

  Future<void> prepare() async {
    try {
      final server = await BookServer.instance;
      try {
        await OwnFonts.load();
      } catch (e) {
        AppLogger.log('book reader: own fonts: $e');
      }
      final opened = book.opened;
      if (book.web) {
        book.rows = book.manga.getChapterListForReading(current: opened);
      } else if ((opened.archivePath ?? '').isEmpty) {
        // A title that came by sync, whose file this device has not found.
        final folder = folderOf(book.manga.link ?? '');
        _unavailable(LocalFileProblem.folderNotSetUp, folder);
        return;
      } else {
        if (!await _fromStorage(opened)) return;
        final located = await openLocalFile(
          opened.archivePath!,
          onSlow: (path, size) {
            if (_closed || _cancelled) return;
            downloading = (path: path, size: size);
            changed();
          },
        );
        if (_cancelled || _closed) return;
        final found = located.problem;
        if (found != null) {
          downloading = null;
          _unavailable(found, located.folder);
          return;
        }
        final path = located.path;
        // A replaced file has other sections; other finds are not this book's.
        final stamp = await _stampOf(path);
        if (_closed) return;
        if (fileChangedSinceScan(opened.fileStamp, stamp)) {
          await ref.read(localScanProvider)();
        }
        book.rows =
            chapterRepository
                .getAllByMangaId(book.manga.id)
                .where((c) => c.archivePath == opened.archivePath)
                .toList()
              ..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));
        if (_closed) return; // gone meanwhile: nothing would unregister it
        // A text file is read as the EPUB made of it.
        final file = await asEpub(path);
        if (_closed) return;
        url = server.register(_id, File(file));
        if (isEpubFile(file)) book.epubPath = file;
      }
      if (_closed) return; // nothing would unregister the pictures
      if (book.web) book.picturesAt = server.registerPictures(_id, picture);
      if (book.rows.isEmpty) book.rows = [opened];
      downloading = null;
      this.server = server;
      changed();
    } catch (e, st) {
      AppLogger.log('book reader: $e\n$st', logLevel: LogLevel.error);
      if (!_closed) _fail();
    }
  }

  /// Fetches the book's file when only the storage synced through has it;
  /// false when that did not work out.
  Future<bool> _fromStorage(Chapter opened) async {
    final books = ref.read(bookFilesProvider.notifier);
    final away = await books.awayBook(opened.archivePath!);
    if (away == null) return true;
    if (_closed || _cancelled) return false;
    downloading = (path: away.path, size: away.size);
    changed();
    try {
      await books.fetch(
        away,
        onProgress: (got, total) {
          final part = got / (total ?? away.size).clamp(1, 1 << 62);
          // A step a percent: not a frame for every packet.
          if (_closed || part - (fetched ?? 0) < 0.01 && part < 1) return;
          fetched = part;
          changed();
        },
        cancel: _callOff.future,
      );
    } on StorageCancelled {
      return false;
    } catch (error, stack) {
      AppLogger.log('book reader: $error\n$stack', logLevel: LogLevel.warning);
      if (_closed) return false;
      downloading = null;
      final problem = BookFiles.problemOf(error);
      failure = (l10n) => l10n.book_cannot_open_title;
      advice = (l10n) => problem == BookFilesState.away
          ? l10n.storage_away
          : storageProblemText(l10n, problem);
      changed();
      return false;
    }
    // Reading the folders may have moved it to the one it lies in here.
    final now = chapterRepository.findByIdSync(opened.id!);
    opened
      ..archivePath = now?.archivePath ?? opened.archivePath
      ..fileStamp = now?.fileStamp;
    downloading = null;
    return !_closed;
  }

  void _unavailable(LocalFileProblem found, String folder) {
    problem = found;
    failure = (l10n) => localFileProblemWords(l10n, found, folder).$1;
    advice = (l10n) => localFileProblemWords(l10n, found, folder).$2;
    changed();
  }

  Future<String> _stampOf(String path) async {
    try {
      final stat = await File(path).stat();
      return fileStamp(stat.size, stat.modified.millisecondsSinceEpoch);
    } catch (_) {
      return '';
    }
  }

  /// The page can't send a source's headers itself.
  Future<Uint8List?> picture(String url) async {
    final manga = book.manga;
    try {
      return await CustomExtendedNetworkImageProvider(
        url,
        headers: book.web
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

  void cancelDownload() {
    final path = downloading?.path;
    _cancelled = true;
    if (!_callOff.isCompleted) _callOff.complete();
    if (path != null) unawaited(LocalDirectoryAccess.cancelDownload(path));
  }

  /// The old server may be gone.
  void retry() {
    _deaths.clear();
    stopWaiting();
    _cancelled = false;
    failure = null;
    advice = null;
    cause = null;
    problem = null;
    downloading = null;
    fetched = null;
    ready = false;
    server = null;
    changed();
    unawaited(prepare());
  }

  void _fail() {
    failure = (l10n) => l10n.book_cannot_open_now;
    changed();
  }

  void pageFailed(String why) {
    final format = unsupportedBookFormat(book.opened.archivePath ?? '');
    failure = (l10n) => l10n.book_cannot_open_title;
    if (format == null) {
      cause = why;
    } else {
      advice = (l10n) => l10n.book_format_unsupported(format, why);
    }
    changed();
  }

  /// A page that failed to load never sends 'ready'.
  Timer? _readyTimer;

  /// A slow device may need longer in all, so each step of the load starts it over.
  void awaitReady() {
    stopWaiting();
    _readyTimer = Timer(
      const Duration(seconds: 30),
      // iOS holds the page still while the app is away.
      () => appIsHidden ? awaitReady() : loadFailed('no ready message'),
    );
  }

  bool get waiting => _readyTimer?.isActive ?? false;

  void stopWaiting() => _readyTimer?.cancel();

  void loadFailed(String why) {
    if (ready || failure != null || _closed) return;
    stopWaiting();
    AppLogger.log('book reader: page load: $why', logLevel: LogLevel.error);
    _fail();
  }

  final _deaths = <DateTime>[];

  /// A book too big for memory would reload forever.
  void pageGone(InAppWebViewController controller) {
    final now = DateTime.now();
    _deaths
      ..removeWhere((t) => now.difference(t) > const Duration(minutes: 1))
      ..add(now);
    if (_closed) return;
    if (_deaths.length < 3) {
      ready = false;
      changed();
      awaitReady();
      unawaited(controller.reload());
      return;
    }
    _fail();
  }

  void close() {
    _closed = true;
    stopWaiting();
    server?.unregister(_id);
  }
}
