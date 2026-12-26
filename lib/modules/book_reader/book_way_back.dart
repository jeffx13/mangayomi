import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

typedef BookBack = ({String label, VoidCallback go, VoidCallback? gone});

/// A jump remembers where it came from; a saved place is only looked at.
class BookWayBack {
  BookWayBack(
    this.book,
    this.keeper,
    this.page,
    this.context,
    this.ref, {
    required this.changed,
  });

  final OpenBook book;
  final BookKeeper keeper;
  final BookPage page;
  final BuildContext context;
  final WidgetRef ref;
  final VoidCallback changed;

  BookBack? back;

  /// The pages turned since it was, which retire it after a few.
  int _moves = 0;

  void _offer(BookBack offered) {
    back = offered;
    _moves = 0;
  }

  String _hereLabel(Map<String, dynamic> at) {
    final current = ((at['location'] as Map?)?['current'] as num?)?.toInt();
    final number = at['printPage'] ?? (current == null ? null : current + 1);
    return number == null
        ? context.l10n.book_back
        : context.l10n.book_back_to_page('$number');
  }

  void offer(Map<String, dynamic> from) {
    final cfi = from['cfi'];
    if (cfi is! String) return;
    _offer((
      label: _hereLabel(from),
      go: () {
        keeper.visit?.over = true;
        unawaited(page.call('goTo', [cfi]));
      },
      gone: null,
    ));
    changed();
  }

  Future<void> jump(String name, List<Object?> args) async {
    final at = keeper.at;
    keeper.visit?.over = true;
    keeper.stoppedAt = null;
    if (at != null) offer(at);
    await page.call(name, args);
  }

  /// The place being read stays kept until this one has been read on.
  Future<void> look(String name, List<Object?> args) async {
    keeper.stoppedAt = null;
    if (keeper.visit case final visit?) {
      visit
        ..read = 0
        ..over = false;
    } else if (keeper.at case final at?) {
      keeper.save(); // where one reads
      keeper.visit = LookedPlace(
        at['failed'] == true ? keeper.historyRow : keeper.row,
      );
      offer(at);
    }
    await page.call(name, args);
  }

  Future<void> lookAt(BookAnnotation a, int index) =>
      look('goToStored', [a.cfi, index, a.id]);

  String? get pageCfi => keeper.at?['cfi'] as String?;

  /// A scrolled page reports every pause, so its reports can't count.
  static double _screens(Map<String, dynamic>? from, Map<String, dynamic> to) {
    if (from == null) return 0;
    final a = (from['index'] as num?)?.toInt() ?? 0;
    final b = (to['index'] as num?)?.toInt() ?? 0;
    if (a != b) return (b - a).sign.toDouble();
    final moved =
        ((to['sectionFraction'] as num?)?.toDouble() ?? 0) -
        ((from['sectionFraction'] as num?)?.toDouble() ?? 0);
    // How much of the section one screen holds.
    final screen = (to['share'] as num?)?.toDouble() ?? 0;
    return screen > 0 ? moved / screen : moved.sign;
  }

  /// Before the keeper takes [m].
  void follow(Map<String, dynamic> m) {
    final visit = keeper.visit;
    if (visit == null) return;
    if (BookKeeper.reading.contains(m['reason'])) {
      visit.read += _screens(keeper.at, m);
    }
    if (visit.over) {
      keeper.visit = null;
    } else if (visit.read >= 2.9) {
      // Three screens read on: this is where one reads now.
      keeper.visit = null;
      back = null;
    } else if ((visit.needsChip, visit.from) case (true, final from?)) {
      visit.needsChip = false;
      _offer((
        label: _readingLabel(from, m),
        go: () => _goToReading(from),
        gone: null,
      ));
    }
  }

  void turned() {
    if (keeper.visit == null && back != null && ++_moves > 3) drop();
  }

  String _readingLabel(Chapter from, Map<String, dynamic> at) {
    final saved = keeper.positionOf(from);
    final total = ((at['location'] as Map?)?['total'] as num?)?.toInt();
    final f = (saved?['f'] as num?)?.toDouble();
    final number =
        saved?['page'] ??
        (total == null || f == null ? null : (f * total).floor() + 1);
    return number == null
        ? context.l10n.book_back
        : context.l10n.book_back_to_page('$number');
  }

  void _goToReading(Chapter from) {
    final index = book.rows.indexWhere((r) => r.id == from.id);
    if (index < 0) {
      // Another book of the title.
      ReaderChapterNavigation.markNavigatingToChapter();
      context.pushReplacement('/novelReaderView', extra: from.id);
      return;
    }
    keeper.visit?.over = true;
    var place = openingPlace(
      at: null,
      pendingCfi: null,
      index: index,
      section: from.url ?? '',
      web: book.web,
      saved: keeper.positionOf(from),
      lastPageRead: from.lastPageRead,
      fresh: false,
    );
    if (place.isEmpty) place = {'section': book.web ? '$index' : from.url};
    unawaited(page.call('showPlace', [place]));
  }

  void offerTimerStart() {
    if (!context.mounted ||
        book.info == null ||
        back != null ||
        keeper.visit != null) {
      return;
    }
    final slept = ref.read(listeningMemoryProvider).slept;
    final index = book.rows.indexWhere((r) => r.id == slept?.chapterId);
    if (slept == null || index < 0) return;
    final memory = ref.read(listeningMemoryProvider.notifier);
    void forget() => memory.keepSlept(null);
    _offer((
      label: context.l10n.book_back_to_timer,
      go: () {
        forget();
        keeper.stoppedAt = slept; // Read aloud starts there too
        final place = openingPlace(
          at: null,
          pendingCfi: null,
          index: index,
          section: book.rows[index].url ?? '',
          web: book.web,
          saved: slept.place,
          lastPageRead: null,
          fresh: false,
        );
        unawaited(page.call('showPlace', [place]));
      },
      gone: forget,
    ));
    changed();
  }

  void forgetTimerStart() {
    if (back?.gone == null) return;
    back = null;
    changed();
  }

  void drop() {
    back?.gone?.call();
    back = null;
    changed();
  }

  void take() {
    final go = back?.go;
    back = null;
    changed();
    go?.call();
  }

  void reset() {
    back = null;
    final visit = keeper.visit;
    visit?.needsChip = visit.from != null;
  }
}
