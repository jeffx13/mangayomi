import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class BookContentsTab extends StatefulWidget {
  const BookContentsTab({
    super.key,
    required this.book,
    required this.moves,
    this.currentHref,
  });
  final OpenBook book;
  final BookWayBack moves;
  final String? currentHref;

  @override
  State<BookContentsTab> createState() => _ContentsState();
}

class _ContentsState extends State<BookContentsTab> {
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

    walk(widget.book.info!.toc, 0, '');
    return rows;
  }

  final _scroll = ScrollController();

  /// Rows wrap and grow with the system text size, so heights aren't known ahead.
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
    // Named by the numbers in the entries' names, or else by their places.
    final ranges = chapterRanges(widget.book.title, [
      for (final (item, _, _) in rows)
        Chapter(mangaId: null, name: '${item['label']}'),
    ], ascending: true);
    final list = SuperListView.builder(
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
            unawaited(widget.moves.jump('goTo', [href]));
          },
        );
      },
    );
    return Column(
      children: [
        if (ranges.isNotEmpty)
          ChapterRangeChips(
            ranges: ranges,
            onSelected: (start) => _list.jumpToItem(
              index: start,
              scrollController: _scroll,
              alignment: 0,
            ),
          ),
        Expanded(child: list),
      ],
    );
  }
}
