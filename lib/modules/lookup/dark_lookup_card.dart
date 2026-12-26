import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The word card over a page that is dark, a player's, which is told how much
/// of its foot the card takes.
class DarkLookupCard extends ConsumerStatefulWidget {
  const DarkLookupCard({
    super.key,
    required this.lookup,
    required this.onClose,
    required this.onRoom,
  });

  final ValueListenable<BookLookup?> lookup;
  final VoidCallback onClose;
  final ValueChanged<double> onRoom;

  @override
  ConsumerState<DarkLookupCard> createState() => _DarkLookupCardState();
}

class _DarkLookupCardState extends ConsumerState<DarkLookupCard> {
  double _taken = 0;

  void _take(double height) {
    if (height == _taken) return;
    _taken = height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRoom(height);
    });
  }

  @override
  Widget build(BuildContext context) {
    final edge = ref.watch(
      bookReaderOptionsProvider.select((o) => o.lookupEdge),
    );
    final colors = context.shiori.color;
    final screen = MediaQuery.sizeOf(context).height;
    // As tall as the card rests.
    final large = math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
    final height = math.max(
      screen * 0.4,
      math.min(260.0 * large, screen * 0.85),
    );
    return ValueListenableBuilder(
      valueListenable: widget.lookup,
      builder: (context, lookup, _) {
        _take(lookup == null || edge == 'top' ? 0 : height);
        return PopScope(
          canPop: lookup == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) widget.onClose();
          },
          child: lookup == null
              ? const SizedBox.shrink()
              : BookLookupCard(
                  lookup: lookup,
                  colors: BookTheme(
                    'night',
                    colors.ink1,
                    colors.fg,
                    colors.accentInk,
                    dark: true,
                  ),
                  onClose: widget.onClose,
                ),
        );
      },
    );
  }
}
