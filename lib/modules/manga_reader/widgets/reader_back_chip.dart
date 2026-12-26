import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Where a jump through a chapter left from, counted from 0: kept until more
/// than three pages are turned.
class WayBack extends ValueNotifier<int?> {
  WayBack() : super(null);

  int _turns = 0;
  int? _seen;

  /// A jump from page [from] to [to], [shown] being the page it came to. One
  /// of a page or two is no jump.
  void jumped({required int from, required int to, required int shown}) {
    if ((to - from).abs() <= 2) return;
    _turns = 0;
    _seen = shown;
    value = from;
  }

  /// The way back to [from] from a page [shown] that was opened by itself,
  /// however near.
  void offer(int from, {required int shown}) {
    if (from == shown) return;
    _turns = 0;
    _seen = shown;
    value = from;
  }

  void shows(int page) {
    if (value == null || page == _seen) return;
    _seen = page;
    if (++_turns > 3) value = null;
  }

  void drop() => value = null;
}

/// The way back while there is one: over the bars while they are up, else over
/// the page number.
class ReaderWayBack extends ConsumerWidget {
  const ReaderWayBack({
    super.key,
    required this.wayBack,
    required this.dragged,
    required this.barsShown,
    required this.onBack,
  });

  final WayBack wayBack;

  /// The page under the slider while it is dragged, which shows there instead.
  final ValueListenable<int?> dragged;
  final bool barsShown;
  final ValueChanged<int> onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(barNamesProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([wayBack, dragged]),
      builder: (context, _) {
        final back = wayBack.value;
        if (back == null || dragged.value != null || readerLock.locked.value) {
          return const SizedBox.shrink();
        }
        final low = max(
          MediaQuery.viewPaddingOf(context).bottom,
          MediaQuery.systemGestureInsetsOf(context).bottom,
        );
        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: barsShown
                  ? ReaderBottomBar.heightAbove(context, names: names)
                  : low + ShioriSpace.s48,
            ),
            child: ReaderBackChip(
              page: back + 1,
              onBack: () {
                wayBack.drop();
                onBack(back);
              },
              onClose: wayBack.drop,
            ),
          ),
        );
      },
    );
  }
}

/// The way back after a jump through a chapter, as the book reader has it.
class ReaderBackChip extends StatelessWidget {
  const ReaderBackChip({
    super.key,
    required this.page,
    required this.onBack,
    required this.onClose,
  });

  /// The number of the page jumped from, counted from 1.
  final int page;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    return InputChip(
      avatar: Icon(Symbols.undo_rounded, color: c.fg),
      label: Text(
        context.l10n.book_back_to_page('$page'),
        style: TextStyle(color: c.fg),
      ),
      backgroundColor: c.ink1,
      deleteIconColor: c.fg,
      onPressed: onBack,
      onDeleted: onClose,
    );
  }
}
