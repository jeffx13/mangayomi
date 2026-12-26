import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';

class BookSearch {
  BookSearch({
    this.query = '',
    this.progress = 0,
    this.done = false,
    this.all = true,
    this.missing = const [],
    this.failed = const [],
    this.upTo,
    List<({String label, List<BookSearchHit> hits})>? sections,
    List<Object>? entries,
    this.count = 0,
  }) : sections = sections ?? [],
       entries = entries ?? [];

  final String query;
  final double progress;
  final bool done;

  /// A web novel's first search covers only the chapters loaded or downloaded.
  final bool all;

  /// The chapters of a web novel that weren't on the device, from 0.
  final List<int> missing;

  /// Those the source did not give, from 0.
  final List<int> failed;

  /// The page the search stops at, as the page's `pageEnd` gives it.
  final Map<String, dynamic>? upTo;
  final List<({String label, List<BookSearchHit> hits})> sections;

  /// Grown in place, so a streamed section costs only its own hits.
  final List<Object> entries;
  final int count;

  BookSearch copyWith({
    double? progress,
    bool? done,
    bool? all,
    List<int>? failed,
  }) => BookSearch(
    query: query,
    progress: progress ?? this.progress,
    done: done ?? this.done,
    all: all ?? this.all,
    missing: missing,
    failed: failed ?? this.failed,
    upTo: upTo,
    sections: sections,
    entries: entries,
    count: count,
  );

  BookSearch add(Map<String, dynamic> m) {
    if (m['query'] != query) return this;
    final hits = [
      for (final item in (m['items'] as List? ?? const []).cast<Map>())
        BookSearchHit(
          '${item['cfi']}',
          '${(item['excerpt'] as Map?)?['pre'] ?? ''}',
          '${(item['excerpt'] as Map?)?['match'] ?? ''}',
          '${(item['excerpt'] as Map?)?['post'] ?? ''}',
        ),
    ];
    final label = '${m['label'] ?? ''}';
    sections.add((label: label, hits: hits));
    entries.add(label);
    var n = count;
    for (final hit in hits) {
      entries.add((hit, n++));
    }
    return BookSearch(
      query: query,
      progress: progress,
      done: done,
      all: all,
      missing: missing,
      failed: failed,
      upTo: upTo,
      sections: sections,
      entries: entries,
      count: n,
    );
  }
}

class BookSearchHit {
  const BookSearchHit(this.cfi, this.pre, this.match, this.post);
  final String cfi;
  final String pre;
  final String match;
  final String post;
}

class BookPictures {
  const BookPictures({
    this.items = const [],
    this.progress = 0,
    this.done = false,
    this.all = true,
    this.failed = const [],
  });

  final List<({String cfi, Uint8List thumb})> items;
  final double progress;
  final bool done;

  /// A web novel's loaded chapters come first.
  final bool all;

  /// The chapters the source did not give, from 0.
  final List<int> failed;

  BookPictures copyWith({
    List<({String cfi, Uint8List thumb})>? items,
    double? progress,
    bool? done,
    bool? all,
    List<int>? failed,
  }) => BookPictures(
    items: items ?? this.items,
    progress: progress ?? this.progress,
    done: done ?? this.done,
    all: all ?? this.all,
    failed: failed ?? this.failed,
  );
}

class BookFinds {
  BookFinds(
    this.page, {
    required this.onShow,
    required this.changed,
    this.downloaded,
    this.download = _none,
  });

  final BookPage page;

  /// A web novel's chapters on the device and how many there are; null for a
  /// book file, whose every section is here.
  final ({Set<int> here, int count})? Function()? downloaded;

  /// Queues these chapters' downloads.
  final void Function(List<int> chapters) download;

  static void _none(List<int> chapters) {}

  final void Function(String cfi) onShow;
  final VoidCallback changed;

  final searchResults = ValueNotifier<BookSearch>(BookSearch());

  final pictures = ValueNotifier<BookPictures?>(null);

  int? hitShown;

  /// A web novel's other chapters are fetched one request each, so only for [all].
  void search(String query, {bool all = false, Map<String, dynamic>? upTo}) {
    final web = downloaded?.call();
    final missing = [
      if (web != null)
        for (var i = 0; i < web.count; i++)
          if (!web.here.contains(i) &&
              (upTo == null || i <= (upTo['index'] as num)))
            i,
    ];
    // With all of them here, nothing is left to ask the source for.
    final every = all || web != null && missing.isEmpty;
    searchResults.value = BookSearch(
      query: query,
      missing: every ? const [] : missing,
      upTo: upTo,
    );
    hitShown = null;
    changed();
    unawaited(
      page.call('search', [
        query,
        every,
        if (upTo != null || web != null && web.here.isNotEmpty) [...?web?.here],
        ?upTo,
      ]),
    );
  }

  void clearSearch() {
    searchResults.value = BookSearch();
    hitShown = null;
    changed();
    unawaited(page.call('clearSearch'));
  }

  void showHit(int i) {
    final hits = [for (final s in searchResults.value.sections) ...s.hits];
    if (i < 0 || i >= hits.length) return;
    hitShown = i;
    changed();
    onShow(hits[i].cfi);
  }

  void findPictures({bool all = false}) {
    final found = pictures.value;
    // A look under way goes on, and a look through everything stands.
    if (found != null && (!found.done || !all && found.all)) return;
    pictures.value = const BookPictures();
    unawaited(page.call('pictures', [all]));
  }

  Future<Uint8List?> wholePicture(int n) async {
    final data = await page.ask('picture', [n]);
    return data is String ? base64Decode(data) : null;
  }

  void heard(Map<String, dynamic> m) {
    final progress = (m['progress'] as num?)?.toDouble();
    final failed = (m['failed'] as List?)?.cast<int>();
    switch (m['type']) {
      case 'searchProgress':
        searchResults.value = searchResults.value.copyWith(progress: progress);
      case 'searchResults':
        searchResults.value = searchResults.value.add(m);
      case 'searchDone':
        searchResults.value = searchResults.value.copyWith(
          done: true,
          progress: 1,
          all: m['all'] != false,
          failed: failed,
        );
      case 'picture':
        pictures.value = pictures.value?.copyWith(
          items: [
            ...pictures.value!.items,
            (cfi: '${m['cfi']}', thumb: base64Decode('${m['thumb']}')),
          ],
        );
      case 'pictureProgress':
        pictures.value = pictures.value?.copyWith(progress: progress);
      case 'picturesDone':
        pictures.value = pictures.value?.copyWith(
          done: true,
          all: m['all'] != false,
          failed: failed,
        );
    }
  }

  void reset() {
    searchResults.value = BookSearch();
    pictures.value = null;
    hitShown = null;
  }

  void dispose() {
    searchResults.dispose();
    pictures.dispose();
  }
}
