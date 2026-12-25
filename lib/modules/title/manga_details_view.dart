import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/title/widgets/detail_header_action.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/modules/title/manga_detail_view.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/upcoming/release_days_sheet.dart';
import 'package:mangayomi/modules/widgets/next_release_line.dart';
import 'package:mangayomi/modules/title/widgets/creator_names.dart';
import 'package:mangayomi/modules/widgets/cover_theme.dart';
import 'package:mangayomi/services/library_removal.dart';

class MangaDetailsView extends ConsumerStatefulWidget {
  final Manga manga;
  final bool sourceExist;
  final Function(bool) checkForUpdate;

  final Widget? instead;
  const MangaDetailsView({
    super.key,
    required this.sourceExist,
    required this.manga,
    required this.checkForUpdate,
    this.instead,
  });

  @override
  ConsumerState<MangaDetailsView> createState() => _MangaDetailsViewState();
}

class _MangaDetailsViewState extends ConsumerState<MangaDetailsView> {
  @override
  Widget build(BuildContext context) => CoverTheme(
    manga: widget.manga,
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    bool? isLocalArchive = widget.manga.isLocalArchive ?? false;
    return Scaffold(
      body: MangaDetailView(
        titleDescription: Builder(
          builder: (context) {
            final tokens = context.shiori;
            final meta = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
            final manga = widget.manga;
            final state = [
              if (manga.status != Status.unknown)
                getMangaStatusName(manga.status, context),
              if (!isLocalArchive)
                '${manga.source!} (${manga.lang!.toUpperCase()})',
            ].join(' · ');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CreatorNames(manga: manga),
                if (state.isNotEmpty)
                  Row(
                    spacing: ShioriSpace.s4,
                    children: [
                      Flexible(child: Text(state, style: meta)),
                      if (!isLocalArchive && !widget.sourceExist)
                        Icon(
                          Symbols.warning_rounded,
                          color: tokens.color.offline.foreground,
                          size: tokens.scaled(14),
                        ),
                    ],
                  ),
                NextReleaseLine(
                  manga: manga,
                  icon: false,
                  otherwise: (outlook) => manga.getsNothingMore
                      ? l10n.release_none
                      : outlook.over
                      ? null
                      : howOftenItComes(context, outlook),
                  onTap: () => showReleaseDays(context, manga),
                ),
              ],
            );
          },
        ),
        action: widget.manga.favorite!
            ? DetailHeaderAction(
                icon: Symbols.favorite_rounded,
                label: l10n.in_library,
                active: true,
                onPressed: () {
                  unawaited(removeTitles([widget.manga]));
                  // It goes with the title, and Undo stays over the next page.
                  if (widget.manga.isImported && context.canPop()) {
                    context.pop();
                  }
                },
                onLongPress: () => showCategorySelectionDialog(
                  context: context,
                  ref: ref,
                  itemType: widget.manga.itemType,
                  singleManga: widget.manga,
                ),
              )
            : DetailHeaderAction(
                icon: Symbols.favorite_rounded,
                label: l10n.add_to_library,
                onPressed: () => addToLibraryFlow(
                  context,
                  ref,
                  widget.manga,
                  onMigrated: () => Navigator.pop(context),
                ),
              ),
        instead: widget.instead,
        manga: widget.manga,
        sourceExist: widget.sourceExist,
        checkForUpdate: widget.checkForUpdate,
        itemType: widget.manga.itemType,
      ),
    );
  }
}
