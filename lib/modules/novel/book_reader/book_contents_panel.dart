import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_view.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

enum BookPanelTab { contents, bookmarks, highlights, search }

/// A whole-book search, updated as results come in.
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

  /// Whether every chapter was searched; a web novel's search first covers
  /// only the loaded ones.
  final bool all;
  final List<({String label, List<BookSearchHit> hits})> sections;

  /// Every section label and hit, flattened for the list; each hit comes with
  /// its number, for the search bar. Grown in place by [add] so a streamed
  /// section costs only its own hits.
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

  /// Adds a section's results from the page's `searchResults` message.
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

/// Shows the open book's contents, bookmarks, highlights and search.
void showBookContents(
  BuildContext context, {
  required BookPanelTab tab,
  required BookReaderState reader,
  required BookInfo info,
  String? currentHref,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.88,
      // The keyboard covers the sheet's foot: keep the results above it.
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: DefaultTabController(
          length: BookPanelTab.values.length,
          initialIndex: tab.index,
          child: Column(
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.center,
                tabs: [
                  Tab(text: context.l10n.book_contents),
                  Tab(text: context.l10n.book_bookmarks),
                  Tab(text: context.l10n.book_highlights),
                  Tab(text: context.l10n.search),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _Contents(
                      reader: reader,
                      info: info,
                      currentHref: currentHref,
                    ),
                    _Notes(reader: reader, bookmarks: true),
                    _Notes(reader: reader, bookmarks: false),
                    _Search(
                      reader: reader,
                      // Not over the results one comes back to.
                      autofocus:
                          tab == BookPanelTab.search &&
                          reader.searchResults.value.query.isEmpty,
                      pages: info.lastPage != null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The nested table of contents, with the current chapter marked.
class _Contents extends StatefulWidget {
  const _Contents({required this.reader, required this.info, this.currentHref});
  final BookReaderState reader;
  final BookInfo info;
  final String? currentHref;

  @override
  State<_Contents> createState() => _ContentsState();
}

class _ContentsState extends State<_Contents> {
  final _collapsed = <String>{};

  List<(Map item, int depth, String key)> get _rows {
    final rows = <(Map, int, String)>[];
    void walk(List<Map> items, int depth, String prefix) {
      for (final (i, item) in items.indexed) {
        final key = '$prefix$i';
        rows.add((item, depth, key));
        final sub = (item['subitems'] as List?)?.cast<Map>();
        if (sub != null && !_collapsed.contains(key)) {
          walk(sub, depth + 1, '$key.');
        }
      }
    }

    walk(widget.info.toc, 0, '');
    return rows;
  }

  final _scroll = ScrollController();

  /// Scrolls to the current chapter. Rows can wrap to two lines and grow
  /// with the system text size, so their heights aren't known in advance.
  final _list = ListController();

  @override
  void initState() {
    super.initState();
    final i = _rows.indexWhere((r) => r.$1['href'] == widget.currentHref);
    if (i > 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_list.isAttached) return;
        _list.jumpToItem(index: i, scrollController: _scroll, alignment: 0.2);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final scheme = Theme.of(context).colorScheme;
    return SuperListView.builder(
      controller: _scroll,
      listController: _list,
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final (item, depth, key) = rows[i];
        final current = item['href'] == widget.currentHref;
        final hasSub = (item['subitems'] as List?)?.isNotEmpty == true;
        return ListTile(
          contentPadding: EdgeInsetsDirectional.only(
            start: 16.0 + depth * 20,
            end: 8,
          ),
          selected: current,
          title: Text(
            '${item['label']}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: depth == 0 || current
                  ? FontWeight.w600
                  : FontWeight.normal,
              fontSize: depth == 0 ? 15 : 14,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item['page'] != null)
                Text(
                  '${item['page']}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              if (hasSub)
                IconButton(
                  tooltip: _collapsed.contains(key)
                      ? MaterialLocalizations.of(context).collapsedIconTapHint
                      : MaterialLocalizations.of(context).expandedIconTapHint,
                  icon: Icon(
                    _collapsed.contains(key)
                        ? Symbols.expand_more_rounded
                        : Symbols.expand_less_rounded,
                  ),
                  onPressed: () => setState(() {
                    if (!_collapsed.remove(key)) _collapsed.add(key);
                  }),
                ),
            ],
          ),
          onTap: () {
            final href = item['href'];
            if (href is! String || href.isEmpty) {
              if (hasSub) {
                setState(() {
                  if (!_collapsed.remove(key)) _collapsed.add(key);
                });
              }
              return;
            }
            Navigator.pop(context);
            unawaited(widget.reader.jump('goTo', [href]));
          },
        );
      },
    );
  }
}

/// Bookmarks or highlights, in book order; highlights export as Markdown.
class _Notes extends StatefulWidget {
  const _Notes({required this.reader, required this.bookmarks});
  final BookReaderState reader;
  final bool bookmarks;

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  /// Deleted while the panel is open, so each can be put back.
  final _removed = <String, (BookAnnotation, int)>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reader = widget.reader;
    // In book order: by chapter, then by place in it.
    final notes =
        [
          for (final n in reader.annotations)
            if (n.$1.isBookmark == widget.bookmarks) n,
          ..._removed.values,
        ]..sort(
          (a, b) => a.$2 != b.$2
              ? a.$2.compareTo(b.$2)
              : compareCfi(a.$1.cfi, b.$1.cfi),
        );
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            widget.bookmarks ? l10n.book_no_bookmarks : l10n.book_no_highlights,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        if (!widget.bookmarks)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Builder(
              builder: (context) => TextButton.icon(
                icon: const Icon(Symbols.ios_share_rounded),
                label: Text(l10n.book_export),
                onPressed: () => _export(context, [
                  for (final n in notes)
                    if (!_removed.containsKey(n.$1.id)) n,
                ]),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: notes.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final (note, index) = notes[i];
              if (_removed.containsKey(note.id)) {
                return ListTile(
                  title: Text(
                    widget.bookmarks
                        ? l10n.book_bookmark_removed
                        : l10n.book_highlight_deleted,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  trailing: TextButton(
                    onPressed: () => setState(() {
                      _removed.remove(note.id);
                      reader.restoreAnnotation({
                        ...note.toJson(),
                        'index': index,
                      });
                    }),
                    child: Text(l10n.undo),
                  ),
                );
              }
              return ListTile(
                leading: widget.bookmarks
                    ? const Icon(Symbols.bookmark_rounded, fill: 1)
                    : Container(
                        width: 4,
                        height: 40,
                        color: _color(note.color),
                      ),
                title: Text(
                  note.text.isEmpty ? '…' : note.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    if (note.note.isNotEmpty) note.note,
                    reader.rowName(index),
                  ].join('\n'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Symbols.delete_rounded),
                  onPressed: () => setState(() {
                    reader.removeAnnotation(note, index);
                    _removed[note.id] = (note, index);
                  }),
                ),
                onTap: () {
                  Navigator.pop(context);
                  unawaited(reader.goToAnnotation(note, index));
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _export(
    BuildContext context,
    List<(BookAnnotation, int)> notes,
  ) async {
    final reader = widget.reader;
    final title = reader.bookTitle;
    final out = StringBuffer('# $title\n');
    int? last;
    for (final (note, index) in notes) {
      if (index != last) out.write('\n## ${reader.rowName(index)}\n');
      last = index;
      out.write('\n> ${note.text.replaceAll('\n', '\n> ')}\n');
      if (note.note.isNotEmpty) out.write('\n${note.note}\n');
    }
    final box = context.findRenderObject() as RenderBox?;
    await shareOrCopy(
      ShareParams(
        text: out.toString(),
        subject: title,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

Color _color(String name) =>
    highlightColors[name] ?? highlightColors['yellow']!;

/// Whole-book search, with results in context as they arrive, and going to
/// a page number.
class _Search extends StatefulWidget {
  const _Search({
    required this.reader,
    required this.autofocus,
    required this.pages,
  });
  final BookReaderState reader;
  final bool autofocus;

  /// Whether the book has print page numbers, which a roman numeral can be.
  final bool pages;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  late final _field = TextEditingController(
    text: widget.reader.searchResults.value.query,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reader = widget.reader;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _field,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.book_search_hint,
              prefixIcon: const Icon(Symbols.search_rounded),
              suffixIcon: IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                icon: const Icon(Symbols.close_rounded),
                onPressed: () {
                  _field.clear();
                  reader.clearSearch();
                  setState(() {});
                },
              ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (q) {
              if (q.trim().isNotEmpty) reader.search(q.trim());
            },
          ),
        ),
        // A page number: a location's, or else a print page's numeral.
        if (RegExp(r'^\s*\d+\s*$').hasMatch(_field.text) ||
            (widget.pages &&
                RegExp(
                  r'^\s*(?=[mdclxvi])m*(cm|cd|d?c{0,3})(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})\s*$',
                  caseSensitive: false,
                ).hasMatch(_field.text)))
          ListTile(
            leading: const Icon(Symbols.find_in_page_rounded),
            title: Text(l10n.book_go_to_page(_field.text.trim())),
            onTap: () {
              Navigator.pop(context);
              unawaited(reader.jump('goToPage', [_field.text.trim()]));
            },
          ),
        Expanded(
          child: ValueListenableBuilder<BookSearch>(
            valueListenable: reader.searchResults,
            builder: (context, search, _) {
              if (search.query.isEmpty) return const SizedBox.shrink();
              final entries = search.entries;
              final head = <Widget>[
                if (!search.done)
                  LinearProgressIndicator(value: search.progress),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    l10n.book_search_count(search.count),
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (search.done && !search.all)
                  ListTile(
                    leading: const Icon(Symbols.manage_search_rounded),
                    title: Text(l10n.book_search_all_chapters),
                    subtitle: Text(l10n.book_search_opened_only),
                    onTap: () => reader.search(search.query, all: true),
                  ),
              ];
              return ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: head.length + entries.length,
                itemBuilder: (context, i) {
                  if (i < head.length) return head[i];
                  final entry = entries[i - head.length];
                  if (entry is String) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        entry,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    );
                  }
                  final (hit, number) = entry as (BookSearchHit, int);
                  return ListTile(
                    dense: true,
                    title: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: hit.pre),
                          TextSpan(
                            text: hit.match,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: scheme.primary,
                            ),
                          ),
                          TextSpan(text: hit.post),
                        ],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      reader.showHit(number, first: true);
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
