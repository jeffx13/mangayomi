import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Brings a page's file to the disk, as the reader's own loading does.
typedef PageFetch = Future<void> Function(UChapDataPreload page);

/// Opens every page of the chapter over the reader; a tap goes to that page.
/// [pages] holds one entry per page, [shown] the numbers on screen, from 0.
Future<void> showPageGrid(
  BuildContext context, {
  required List<UChapDataPreload> pages,
  required Set<int> shown,
  required bool rtl,
  required bool strip,
  required PageFetch fetch,
  required ValueChanged<int> onPick,
}) => showReaderPanel(
  context,
  title: context.l10n.all_pages,
  child: Builder(
    builder: (panel) => PageGrid(
      pages: pages,
      shown: shown,
      rtl: rtl,
      strip: strip,
      fetch: fetch,
      onPick: (number) {
        Navigator.pop(panel);
        onPick(number);
      },
    ),
  ),
);

/// A thumbnail for each page, numbered, those on screen marked and in view.
class PageGrid extends StatefulWidget {
  const PageGrid({
    super.key,
    required this.pages,
    required this.shown,
    required this.rtl,
    required this.strip,
    required this.fetch,
    required this.onPick,
  });

  final List<UChapDataPreload> pages;
  final Set<int> shown;

  /// Reads right to left, so the grid fills that way too.
  final bool rtl;

  /// Pages of a strip, far taller than a thumbnail, which shows their top.
  final bool strip;

  final PageFetch fetch;
  final ValueChanged<int> onPick;

  @override
  State<PageGrid> createState() => _PageGridState();
}

class _PageGridState extends State<PageGrid> {
  late final _queue = _FetchQueue(widget.fetch);
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = ShioriSpace.s8;
        const side = ShioriSpace.s16;
        final width = constraints.maxWidth - side * 2;
        final columns = (width / 110).floor().clamp(3, 8);
        final cell = (width - gap * (columns - 1)) / columns;
        final height = cell / coverAspect;
        final bottom = MediaQuery.paddingOf(context).bottom + side;
        final rows = (widget.pages.length / columns).ceil();
        final content = rows * (height + gap) - gap + ShioriSpace.s4 + bottom;
        final extent = min(content, constraints.maxHeight);
        final current = widget.pages.indexWhere(
          (page) => widget.shown.contains(page.index),
        );
        final row = max(current, 0) ~/ columns;
        _controller ??= ScrollController(
          // Its row in the middle, as far as the ends allow.
          initialScrollOffset: (row * (height + gap) - (extent - height) / 2)
              .clamp(0.0, max(0.0, content - extent)),
        );
        final decodeWidth =
            (cell * min(MediaQuery.devicePixelRatioOf(context), 2)).round();
        return SizedBox(
          height: extent,
          child: Scrollbar(
            controller: _controller,
            child: Directionality(
              textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: GridView.builder(
                controller: _controller,
                padding: EdgeInsets.fromLTRB(
                  side,
                  ShioriSpace.s4,
                  side,
                  bottom,
                ),
                // A row ahead, so only what is about to be seen loads.
                scrollCacheExtent: ScrollCacheExtent.pixels(height + gap),
                addAutomaticKeepAlives: false,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  mainAxisExtent: height,
                ),
                itemCount: widget.pages.length,
                itemBuilder: (context, i) {
                  final page = widget.pages[i];
                  final number = page.index!;
                  return _Thumbnail(
                    key: ValueKey(page.widgetKey),
                    page: page,
                    shown: widget.shown.contains(number),
                    top: widget.strip,
                    decodeWidth: decodeWidth,
                    queue: _queue,
                    onTap: () => widget.onPick(number),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Hands the page loader a few pages at a time, those whose thumbnail is still
/// about, in the order they came up.
class _FetchQueue {
  _FetchQueue(this.fetch);

  final PageFetch fetch;
  final _waiting = <(State, UChapDataPreload, Completer<void>)>[];
  var _running = 0;

  Future<void> ask(State asker, UChapDataPreload page) {
    final done = Completer<void>();
    _waiting.add((asker, page, done));
    _next();
    return done.future;
  }

  void _next() {
    while (_running < 3 && _waiting.isNotEmpty) {
      final (asker, page, done) = _waiting.removeAt(0);
      if (!asker.mounted) continue;
      _running++;
      fetch(page).whenComplete(() {
        _running--;
        done.complete();
        _next();
      });
    }
  }
}

class _Thumbnail extends ConsumerStatefulWidget {
  const _Thumbnail({
    super.key,
    required this.page,
    required this.shown,
    required this.top,
    required this.decodeWidth,
    required this.queue,
    required this.onTap,
  });

  final UChapDataPreload page;
  final bool shown;
  final bool top;
  final int decodeWidth;
  final _FetchQueue queue;
  final VoidCallback onTap;

  @override
  ConsumerState<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends ConsumerState<_Thumbnail> {
  /// The page's file, once it is on the disk.
  String? _path;

  @override
  void initState() {
    super.initState();
    _find();
  }

  Future<String?> _onDisk() async {
    final path = await widget.page.getLocalFilePath;
    return path != null && await File(path).exists() ? path : null;
  }

  Future<void> _find() async {
    var path = await _onDisk();
    if (path == null) {
      if (!mounted) return;
      await widget.queue.ask(this, widget.page);
      if (!mounted) return;
      path = await _onDisk();
    }
    if (mounted && path != null) setState(() => _path = path);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final number = '${widget.page.index! + 1}';
    final radius = BorderRadius.circular(ShioriShape.cover);
    final waiting = Center(
      child: Text(
        number,
        style: tokens.text.section.copyWith(color: tokens.color.fgMuted),
      ),
    );
    final path = _path;
    // A source's page is read through its own provider, which converts what
    // the platform can't decode.
    final image = path == null
        ? null
        : widget.page.isLocale == true
        ? FileImage(File(path))
        : widget.page.getImageProvider(ref, false);
    return Semantics(
      button: true,
      selected: widget.shown,
      label: context.l10n.page(number),
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Material(
        color: tokens.color.ink2,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image == null)
                waiting
              else
                Image(
                  image: ResizeImage(image, width: widget.decodeWidth),
                  fit: widget.top ? BoxFit.fitWidth : BoxFit.contain,
                  alignment: widget.top
                      ? Alignment.topCenter
                      : Alignment.center,
                  gaplessPlayback: true,
                  frameBuilder: (context, child, frame, sync) =>
                      frame == null && !sync
                      ? waiting
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            child,
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: ShioriSpace.s4,
                              child: Center(
                                child: widget.shown
                                    ? _Current(number)
                                    : ShioriOverlayLabel(number),
                              ),
                            ),
                          ],
                        ),
                  errorBuilder: (_, _, _) => waiting,
                ),
              if (widget.shown)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: tokens.color.accent, width: 4),
                      borderRadius: radius,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The number of a page on screen, filled in the accent.
class _Current extends StatelessWidget {
  const _Current(this.number);

  final String number;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.color.accent,
        borderRadius: BorderRadius.circular(ShioriShape.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s12,
          vertical: ShioriSpace.s4,
        ),
        child: Text(
          number,
          style: tokens.text.row.copyWith(
            color: tokens.color.onAccent,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
