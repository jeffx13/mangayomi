import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/models/book_annotation.dart';

class BookSearchTab extends StatefulWidget {
  const BookSearchTab({
    super.key,
    required this.finds,
    required this.moves,
    required this.chapters,
    required this.autofocus,
    required this.pages,
  });
  final BookFinds finds;
  final BookWayBack moves;

  final int? chapters;
  final bool autofocus;

  /// A roman numeral can be a print page number.
  final bool pages;

  @override
  State<BookSearchTab> createState() => _SearchState();
}

class _SearchState extends State<BookSearchTab> {
  late final _field = TextEditingController(
    text: widget.finds.searchResults.value.query,
  );
  final _scroll = ScrollController();
  final _list = ListController();

  /// The search already scrolled into place, by us or by the person.
  String? _placed;

  @override
  void dispose() {
    _field.dispose();
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  void _place(String query, int index) {
    _placed = query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_list.isAttached) return;
      _list.jumpToItem(index: index, scrollController: _scroll, alignment: 0.3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finds = widget.finds;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: ShioriSearchField(
            controller: _field,
            autofocus: widget.autofocus,
            hint: l10n.book_search_hint,
            onChanged: (q) {
              if (q.isEmpty) finds.clearSearch();
              setState(() {});
            },
            onSubmitted: (q) {
              if (q.trim().isNotEmpty) finds.search(q.trim());
            },
          ),
        ),
        if (widget.chapters case final chapters?)
          // A web novel has no pages; its chapters are counted.
          if (int.tryParse(_field.text.trim()) case final n?
              when n >= 1 && n <= chapters)
            ListTile(
              leading: const Icon(Symbols.find_in_page_rounded),
              title: Text(l10n.book_go_to_chapter('$n')),
              onTap: () {
                Navigator.pop(context);
                unawaited(widget.moves.jump('goTo', ['${n - 1}']));
              },
            ),
        if (widget.chapters == null &&
            (RegExp(r'^\s*\d+\s*$').hasMatch(_field.text) ||
                widget.pages &&
                    RegExp(
                      r'^\s*(?=[mdclxvi])m*(cm|cd|d?c{0,3})(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})\s*$',
                      caseSensitive: false,
                    ).hasMatch(_field.text)))
          ListTile(
            leading: const Icon(Symbols.find_in_page_rounded),
            title: Text(l10n.book_go_to_page(_field.text.trim())),
            onTap: () {
              Navigator.pop(context);
              unawaited(widget.moves.jump('goToPage', [_field.text.trim()]));
            },
          ),
        Expanded(
          child: ValueListenableBuilder<BookSearch>(
            valueListenable: finds.searchResults,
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
                    onTap: () => finds.search(search.query, all: true),
                  ),
              ];
              final at = widget.moves.pageCfi;
              int? here;
              var before = -1;
              var shown = -1;
              for (final (i, entry) in entries.indexed) {
                if (entry case (final BookSearchHit hit, final int number)) {
                  if (number == finds.hitShown) shown = i;
                  if (at != null && compareCfi(hit.cfi, at) < 0) {
                    before = i;
                  } else {
                    here ??= i > 0 && entries[i - 1] is String ? i - 1 : i;
                  }
                }
              }
              if (before < 0) {
                here = null;
              } else {
                here ??= entries.length;
              }
              final target = shown < 0 ? before : shown;
              if (search.done && target >= 0 && _placed != search.query) {
                _place(search.query, head.length + target);
              }
              final divider = Divider(
                height: ShioriSpace.s8,
                thickness: 1,
                color: context.shiori.color.accentInk,
              );
              Widget row(int i) {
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
                  selected: number == finds.hitShown,
                  title: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: hit.pre),
                        TextSpan(
                          text: hit.match,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: hit.post),
                      ],
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    finds.showHit(number);
                  },
                );
              }

              return NotificationListener<UserScrollNotification>(
                onNotification: (_) {
                  _placed = search.query;
                  return false;
                },
                child: SuperListView.builder(
                  controller: _scroll,
                  listController: _list,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: head.length + entries.length,
                  itemBuilder: (context, i) {
                    final entry = i - head.length;
                    final last = i == head.length + entries.length - 1;
                    return entry == here || last && here == entries.length
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: entry == here
                                ? [divider, row(i)]
                                : [row(i), divider],
                          )
                        : row(i);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
