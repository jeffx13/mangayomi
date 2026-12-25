import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';

/// Keeps the reader's failed pages from staying so: those it comes near are
/// tried again, and a chapter whose links stopped working gets new ones.
class PageRecovery {
  PageRecovery({
    required this.pages,
    required this.listPages,
    required this.onRenewed,
    this.now = DateTime.now,
  });

  final List<UChapDataPreload> Function() pages;

  /// Asks the source for a chapter's pages anew.
  final Future<GetChapterPagesModel> Function(Chapter chapter) listPages;

  /// Called once pages have new links, and awaited: their views are rebuilt.
  final Future<void> Function() onRenewed;

  final DateTime Function() now;

  /// How long a failed page a little further on is left alone.
  static const approachWait = Duration(seconds: 10);

  /// Older than this, links may be what a page that does not come fails on.
  static const linkLifetime = Duration(minutes: 10);

  /// How often a chapter's links are renewed unasked.
  static const renewalWait = Duration(minutes: 2);

  final _renewing = <int?, Future<bool>>{};
  final _renewedAt = <int?, DateTime>{};

  /// Whether [page], which failed on [url], is to be loaded again at once: its
  /// chapter has new links.
  Future<bool> recover(
    UChapDataPreload page,
    PageLoadError error,
    String? url,
  ) async {
    page.fail(error, now());
    final listedAt = page.chapterUrlModel?.listedAt;
    final old = listedAt != null && now().difference(listedAt) > linkLifetime;
    if (!error.linkDead && !(error.retryable && old)) return false;
    await renew(page.chapter!);
    return page.pageUrl?.url != url;
  }

  /// Puts new links in the pages of [chapter]; false when that changed none.
  /// Not [asked] for, it happens only so often.
  Future<bool> renew(Chapter chapter, {bool asked = false}) {
    final id = chapter.id;
    if (_renewing[id] case final running?) return running;
    final last = _renewedAt[id];
    if (!asked && last != null && now().difference(last) < renewalWait) {
      return Future.value(false);
    }
    _renewedAt[id] = now();
    return _renewing[id] = _renew(chapter).whenComplete(() {
      _renewing.remove(id);
    });
  }

  Future<bool> _renew(Chapter chapter) async {
    final own = [
      for (final page in pages())
        if (!page.isTransitionPage && page.chapter?.id == chapter.id) page,
    ];
    final model = own.firstOrNull?.chapterUrlModel;
    if (model == null) return false;
    final GetChapterPagesModel fresh;
    try {
      // A file already here stays the page's picture, whatever its new link.
      for (final page in own) {
        page.resolvedFilePath ??= await page.getLocalFilePath;
      }
      fresh = await listPages(chapter);
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'reader_page_links');
      return false;
    }
    // Other pages than before: only reading the chapter anew takes them.
    final links = fresh.pageUrls;
    if (links.length != model.pageUrls.length) return false;
    bool same(PageUrl? a, PageUrl b) =>
        a?.url == b.url && mapEquals(a?.headers, b.headers);
    var changed = false;
    for (final page in own) {
      final link = links[page.index!];
      if (same(page.pageUrl, link)) continue;
      changed = true;
      page.pageUrl = link;
    }
    model.pageUrls.setAll(0, links);
    model.listedAt = fresh.listedAt;
    if (changed) await onRenewed();
    return changed;
  }

  /// The pages from one before [read] to three after it, with their places.
  Iterable<(int, UChapDataPreload)> _near(int read) sync* {
    final all = pages();
    for (var i = max(0, read - 1); i <= read + 3 && i < all.length; i++) {
      yield (i, all[i]);
    }
  }

  /// Whether [page] may be fetched ahead: not one that just failed.
  bool mayFetch(UChapDataPreload page) {
    final error = page.failure;
    return error == null ||
        error.reason != PageFailure.other && _waited(page, approachWait);
  }

  bool _waited(UChapDataPreload page, Duration wait) =>
      now().difference(page.failedAt!) >= wait;

  /// Tries again the failed pages around the one at [read]: those left long
  /// enough and, having just [arrived] there, those within one page of it.
  void approach(int read, {bool arrived = true}) {
    for (final (i, page) in _near(read)) {
      final error = page.failure;
      if (error == null || error.reason == PageFailure.other) continue;
      if (arrived && (i - read).abs() <= 1 || _waited(page, approachWait)) {
        page.loadAgain();
      }
    }
  }

  /// Tries again every failed page around [read] that may yet come, as when
  /// the app is back in front.
  void wake(int read) {
    for (final (_, page) in _near(read)) {
      final error = page.failure;
      if (error != null && error.reason != PageFailure.other) page.loadAgain();
    }
  }

  /// Retry on [page]'s card: it and the failed pages around [read] load again,
  /// with new links where theirs no longer work.
  Future<void> retry(UChapDataPreload page, int read) async {
    final again = {
      page,
      for (final (_, near) in _near(read))
        if (near.failure != null) near,
    };
    final dead = {
      for (final page in again)
        if (page.failure?.linkDead ?? false) page.chapter!,
    };
    for (final chapter in dead) {
      await renew(chapter, asked: true);
    }
    for (final page in again) {
      page.loadAgain();
    }
  }

  /// New links for the chapter in place; false when it has to be opened anew.
  Future<bool> reload(UChapDataPreload page) async {
    final chapter = page.chapter!;
    if (!await renew(chapter, asked: true)) return false;
    for (final page in pages()) {
      if (page.failure != null && page.chapter?.id == chapter.id) {
        page.loadAgain();
      }
    }
    return true;
  }
}
