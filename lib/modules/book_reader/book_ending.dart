import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// A web novel's source may have a next chapter since it was last asked.
class BookEnding {
  BookEnding(this.book, this.keeper, this.context, this.ref);

  final OpenBook book;
  final BookKeeper keeper;
  final BuildContext context;
  final WidgetRef ref;

  /// So turning past the end again opens no second sheet.
  bool _showing = false;

  Future<void>? _asked;

  /// Silent: offline there is just no next chapter to offer.
  Future<void> askForNewer() => _asked ??= () async {
    try {
      await ref.read(
        updateMangaDetailProvider(
          mangaId: book.manga.id,
          isInit: false,
          showToast: false,
        ).future,
      );
    } catch (e) {
      AppLogger.log('book reader: newer: $e', logLevel: LogLevel.warning);
    }
  }();

  void show() {
    final last = book.rows.last;
    if (keeper.at?['failed'] != true && keeper.visit == null) {
      keeper.markRead(last);
    }
    if (!context.mounted || _showing) return;
    _showing = true;
    Chapter? newer() {
      final now = mangaRepository.findById(book.manga.id!);
      final all = now?.getChapterListForReading(current: book.rows.last) ?? [];
      return all
          .skipWhile((c) => c.id != book.rows.last.id)
          .skip(1)
          .firstOrNull;
    }

    final next = book.web
        ? newer()
        : nextBookAfter(book.rows, book.opened, book.manga.id);
    unawaited(
      showBookEnd(
        context,
        title: book.manga,
        next: next,
        // The sheet does not wait for the source's answer.
        coming: book.web && next == null
            ? askForNewer().then((_) => newer())
            : null,
        onNext: (next) {
          ReaderChapterNavigation.markNavigatingToChapter();
          context.pushReplacement('/novelReaderView', extra: next.id);
        },
      ).whenComplete(() => _showing = false),
    );
  }
}
