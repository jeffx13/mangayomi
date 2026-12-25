import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:shiori/shiori.dart';

List<String> creatorNames(String? text) => [
  for (final name in (text ?? '').split(
    // "Name, Inc." is one name.
    RegExp(r'[;、，]|,(?!\s*(?:inc|ltd|llc|co)\b)', caseSensitive: false),
  ))
    if (name.trim().isNotEmpty) name.trim(),
];

/// Past two lines, "+37" stands for the rest.
class CreatorNames extends ConsumerStatefulWidget {
  const CreatorNames({super.key, required this.manga});

  final Manga manga;

  @override
  ConsumerState<CreatorNames> createState() => _CreatorNamesState();
}

class _CreatorNamesState extends ConsumerState<CreatorNames> {
  static const _lines = 2;
  static const _minWidth = 44.0;

  bool _all = false;

  Manga get manga => widget.manga;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final style = tokens.text.body.copyWith(color: tokens.color.fg);
    final bold = style.copyWith(fontWeight: FontWeight.w700);
    final authors = creatorNames(manga.author);
    final known = {for (final name in authors) name.toLowerCase()};
    final names = [
      for (final name in authors) (name, false),
      for (final name in creatorNames(manga.artist))
        if (known.add(name.toLowerCase())) (name, true),
    ];
    if (names.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final sizes = [
          for (final (name, _) in names) _size(context, name, style, width),
        ];
        final long = _linesOf(sizes, width) > _lines;
        var shown = names.length;
        if (long && !_all) {
          do {
            shown--;
          } while (shown > 0 &&
              _linesOf([
                    ...sizes.take(shown),
                    _size(context, '+${names.length - shown}', bold, width),
                  ], width) >
                  _lines);
        }
        final rest = names.length - math.max(shown, 1);
        // Not even the first name fits: it is cut to leave room for the rest.
        final cut = shown == 0;
        final room = cut && rest > 0
            ? width - _size(context, '+$rest', bold, width).$1 - ShioriSpace.s12
            : width;
        return Wrap(
          spacing: ShioriSpace.s12,
          crossAxisAlignment: cut
              ? WrapCrossAlignment.end
              : WrapCrossAlignment.start,
          children: [
            for (final (name, artist) in names.take(math.max(shown, 1)))
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(room, 0)),
                child: _name(context, name, style, artist, cut: cut),
              ),
            if (long && _all)
              _fold(context.l10n.show_less, bold)
            else if (rest > 0 && long)
              _fold('+$rest', bold),
          ],
        );
      },
    );
  }

  (double, int) _size(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    var drawn = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      drawn = drawn.copyWith(fontWeight: FontWeight.bold);
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: drawn),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    var wide = painter.width;
    var lines = 1;
    if (wide > width) {
      painter.layout(maxWidth: width);
      lines = painter.computeLineMetrics().length;
      wide = width;
    }
    painter.dispose();
    return (math.max(wide, _minWidth), lines);
  }

  int _linesOf(List<(double, int)> sizes, double width) {
    var total = 0;
    var used = 0.0;
    var tall = 0;
    for (final (wide, lines) in sizes) {
      if (tall > 0 && used + ShioriSpace.s12 + wide <= width) {
        used += ShioriSpace.s12 + wide;
        tall = math.max(tall, lines);
      } else {
        total += tall;
        used = wide;
        tall = lines;
      }
    }
    return total + tall;
  }

  Widget _fold(String label, TextStyle style) =>
      _tappable(label, style, onTap: () => setState(() => _all = !_all));

  Future<void> _copy(BuildContext context, String name) async {
    await Clipboard.setData(ClipboardData(text: name));
    if (context.mounted) {
      botToast(context.l10n.error_reports_copied, second: 2);
    }
  }

  Widget _name(
    BuildContext context,
    String name,
    TextStyle style,
    bool artist, {
    required bool cut,
  }) => _tappable(
    name,
    style,
    maxLines: cut ? _lines : null,
    onTap: () => _open(context, name, artist),
    onCopy: () => _copy(context, name),
  );

  Widget _tappable(
    String text,
    TextStyle style, {
    required VoidCallback onTap,
    VoidCallback? onCopy,
    int? maxLines,
  }) => InkWell(
    borderRadius: BorderRadius.circular(ShioriShape.badge),
    onTap: onTap,
    onLongPress: onCopy,
    onSecondaryTap: onCopy,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: _minWidth, minHeight: 32),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          style: style,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
        ),
      ),
    ),
  );

  /// A source that can't list a name's works leaves the search of all.
  void _open(BuildContext context, String name, bool artist) {
    final source = (manga.isLocalArchive ?? false)
        ? null
        : getSource(
            manga.lang ?? '',
            manga.source ?? '',
            manga.sourceId,
            installedOnly: true,
          );
    if (source == null) {
      context.push('/globalSearch', extra: (name, manga.itemType));
      return;
    }
    // This page stays under the next one, whose bars the selection would take.
    ref.read(isLongPressedStateProvider.notifier).update(false);
    ref.read(chaptersListStateProvider.notifier).clear();
    context.push('/mangaHomeCreator', extra: (source, name, artist));
  }
}
