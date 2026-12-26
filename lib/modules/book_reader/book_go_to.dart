import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/widgets/go_to_field.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// A page (a web novel's chapter) or a percentage typed, which is gone to with
/// the way back offered.
void showBookGoTo(
  BuildContext context, {
  required OpenBook book,
  required BookWayBack moves,
  required Map<String, dynamic>? at,
}) => unawaited(
  showShioriSheet<void>(
    context,
    title: context.l10n.book_jump_title,
    useRootNavigator: false,
    builder: (_) => BookGoTo(book: book, moves: moves, at: at),
  ),
);

class BookGoTo extends StatefulWidget {
  const BookGoTo({
    super.key,
    required this.book,
    required this.moves,
    required this.at,
  });

  final OpenBook book;
  final BookWayBack moves;

  /// The page's last relocate message.
  final Map<String, dynamic>? at;

  @override
  State<BookGoTo> createState() => _GoToState();
}

class _GoToState extends State<BookGoTo> {
  var _percent = false;

  /// The pages the book prints, or counts; a web novel counts chapters.
  String get _last =>
      widget.book.webChapters?.toString() ??
      widget.book.info?.lastPage ??
      '${(widget.at?['location'] as Map?)?['total'] ?? ''}';

  /// What the page is told.
  (String, Object)? _place(String typed) {
    if (_percent || typed.endsWith('%')) {
      final n = double.tryParse(
        typed.replaceAll('%', '').replaceAll(',', '.').trim(),
      );
      return n == null || n < 0 || n > 100 ? null : ('goToFraction', n / 100);
    }
    final n = int.tryParse(typed);
    final last = int.tryParse(_last);
    if (n != null && (n < 1 || last != null && n > last)) return null;
    if (widget.book.web) return n == null ? null : ('goTo', '${n - 1}');
    // A printed page need not be a number.
    final printed = widget.book.info?.lastPage != null;
    if (typed.isEmpty || n == null && !printed) return null;
    return ('goToPage', typed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final web = widget.book.web;
    return GoToField<(String, Object)>(
      // The other of the two starts empty.
      key: ValueKey(_percent),
      label: _percent
          ? '0 – 100'
          : _last.isEmpty
          ? null
          : '1 – $_last',
      suffix: _percent ? '%' : null,
      // Roman page numbers are letters.
      keyboard: !_percent && !web && widget.book.info?.lastPage != null
          ? TextInputType.text
          : TextInputType.number,
      read: _place,
      onGo: (place) {
        Navigator.pop(context);
        unawaited(widget.moves.jump(place.$1, [place.$2]));
      },
      above: ShioriSegmentedControl<bool>(
        segments: [
          ShioriSegment(
            value: false,
            label: web ? l10n.book_jump_chapter : l10n.book_jump_page,
          ),
          ShioriSegment(value: true, label: l10n.book_jump_percent),
        ],
        selected: _percent,
        onSelected: (v) => setState(() => _percent = v),
      ),
    );
  }
}
