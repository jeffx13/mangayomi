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
    List<({String label, List<BookSearchHit> hits})>? sections,
    List<Object>? entries,
    this.count = 0,
  }) : sections = sections ?? [],
       entries = entries ?? [];

  final String query;
  final double progress;
  final bool done;

  /// A web novel's first search covers only the loaded chapters.
  final bool all;
  final List<({String label, List<BookSearchHit> hits})> sections;

  /// Grown in place, so a streamed section costs only its own hits.
  final List<Object> entries;
  final int count;

  BookSearch copyWith({double? progress, bool? done, bool? all}) => BookSearch(
    query: query,
    progress: progress ?? this.progress,
    done: done ?? this.done,
    all: all ?? this.all,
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
  });

  final List<({String cfi, Uint8List thumb})> items;
  final double progress;
  final bool done;

  /// A web novel's loaded chapters come first.
  final bool all;

  BookPictures copyWith({
    List<({String cfi, Uint8List thumb})>? items,
    double? progress,
    bool? done,
    bool? all,
  }) => BookPictures(
    items: items ?? this.items,
    progress: progress ?? this.progress,
    done: done ?? this.done,
    all: all ?? this.all,
  );
}

class BookFinds {
  BookFinds(this.page, {required this.onShow, required this.changed});

  final BookPage page;

  final void Function(String cfi) onShow;
  final VoidCallback changed;

  final searchResults = ValueNotifier<BookSearch>(BookSearch());

  final pictures = ValueNotifier<BookPictures?>(null);

  int? hitShown;

  /// A web novel's other chapters are fetched one request each, so only for [all].
  void search(String query, {bool all = false}) {
    searchResults.value = BookSearch(query: query);
    hitShown = null;
    changed();
    unawaited(page.call('search', [query, all]));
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
