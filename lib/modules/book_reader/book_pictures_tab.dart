import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_search_tab.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class BookPicturesTab extends ConsumerStatefulWidget {
  const BookPicturesTab({
    super.key,
    required this.book,
    required this.finds,
    required this.moves,
  });
  final String book;
  final BookFinds finds;
  final BookWayBack moves;

  @override
  ConsumerState<BookPicturesTab> createState() => _PicturesState();
}

class _PicturesState extends ConsumerState<BookPicturesTab> {
  @override
  void initState() {
    super.initState();
    widget.finds.findPictures();
  }

  Future<void> _open(int n, String cfi) async {
    final data = await widget.finds.wholePicture(n);
    if (!mounted) return;
    if (data == null) {
      botToast(context.l10n.image_loading_error);
      return;
    }
    final navigator = Navigator.of(context);
    showBookImage(
      context,
      data,
      ref.read(bookReaderOptionsProvider).forBook(widget.book).colors,
      onShowInBook: () {
        // The viewer, then this panel.
        navigator
          ..pop()
          ..pop();
        unawaited(widget.moves.look('goTo', [cfi]));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<BookPictures?>(
      valueListenable: widget.finds.pictures,
      builder: (context, found, _) {
        final items = found?.items ?? const [];
        final done = found?.done ?? false;
        final unread = done && !found!.all;
        return CustomScrollView(
          slivers: [
            if (!done)
              SliverToBoxAdapter(
                child: LinearProgressIndicator(value: found?.progress),
              ),
            if (unread)
              SliverToBoxAdapter(
                child: ListTile(
                  leading: const Icon(Symbols.manage_search_rounded),
                  title: Text(l10n.book_pictures_all_chapters),
                  subtitle: Text(l10n.book_pictures_opened_only),
                  onTap: () => widget.finds.findPictures(all: true),
                ),
              ),
            if (done && found!.failed.isNotEmpty)
              SliverToBoxAdapter(
                child: ChaptersNotLoaded(
                  found.failed,
                  onRetry: () => widget.finds.findPictures(all: true),
                ),
              ),
            if (done && items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    unread
                        ? l10n.book_no_pictures_opened
                        : l10n.book_no_pictures,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 140,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) => Semantics(
                  button: true,
                  label: l10n.book_picture_number(i + 1),
                  child: Material(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(ShioriShape.cover),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _open(i, items[i].cfi),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.memory(
                          items[i].thumb,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
