import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/manga/detail/widgets/detail_header_action.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/modules/manga/detail/manga_detail_view.dart';
import 'package:mangayomi/modules/manga/detail/add_to_library.dart';
import 'package:mangayomi/modules/library/widgets/library_dialogs.dart';

class MangaDetailsView extends ConsumerStatefulWidget {
  final Manga manga;
  final bool sourceExist;
  final Function(bool) checkForUpdate;
  const MangaDetailsView({
    super.key,
    required this.sourceExist,
    required this.manga,
    required this.checkForUpdate,
  });

  @override
  ConsumerState<MangaDetailsView> createState() => _MangaDetailsViewState();
}

class _MangaDetailsViewState extends ConsumerState<MangaDetailsView> {
  Size measureText(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.size;
  }

  double calculateDynamicButtonWidth(
    String text,
    TextStyle textStyle,
    double padding,
  ) {
    final textSize = measureText(text, textStyle);
    return textSize.width + padding;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    bool? isLocalArchive = widget.manga.isLocalArchive ?? false;
    return Scaffold(
      body: MangaDetailView(
        titleDescription: Builder(
          builder: (context) {
            final tokens = context.shiori;
            final meta = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
            final iconSize = tokens.scaled(14);
            return Padding(
              padding: const EdgeInsets.only(top: ShioriSpace.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ShioriSpace.s4,
                    children: [
                      Icon(
                        Symbols.person_rounded,
                        size: iconSize,
                        color: tokens.color.fgMuted,
                      ),
                      Text(
                        (widget.manga.author ?? '').isEmpty
                            ? l10n.unknown
                            : widget.manga.author!,
                        style: tokens.text.row.copyWith(color: tokens.color.fg),
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ShioriSpace.s4,
                    children: [
                      Icon(
                        getMangaStatusIcon(widget.manga.status),
                        size: iconSize,
                        color: tokens.color.fgMuted,
                      ),
                      Text(
                        [
                          getMangaStatusName(widget.manga.status, context),
                          if (!isLocalArchive)
                            '${widget.manga.source!} (${widget.manga.lang!.toUpperCase()})',
                        ].join(' · '),
                        style: meta,
                      ),
                      // The source is no longer installed.
                      if (!isLocalArchive && !widget.sourceExist)
                        Icon(
                          Symbols.warning_rounded,
                          color: tokens.color.offline.foreground,
                          size: iconSize,
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        action: widget.manga.favorite!
            ? DetailHeaderAction(
                icon: Symbols.favorite_rounded,
                label: l10n.in_library,
                active: true,
                onPressed: () async {
                  final model = widget.manga;
                  // A local book can be removed along with its file.
                  if (model.source == 'local') {
                    final deleteFile = await askRemoveLocalTitle(
                      context,
                      model,
                    );
                    if (deleteFile == null) return;
                    final removed = await removeLocalTitle(
                      model,
                      deleteFile: deleteFile,
                    );
                    if (deleteFile && removed && context.mounted) {
                      Navigator.pop(context);
                    }
                    return;
                  }
                  model.favorite = false;
                  model.dateAdded = 0;
                  await mangaRepository.save(model);
                },
                // As in Mihon: a tap takes it out, a long press keeps it and
                // changes its categories.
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
        manga: widget.manga,
        sourceExist: widget.sourceExist,
        checkForUpdate: widget.checkForUpdate,
        itemType: widget.manga.itemType,
      ),
    );
  }
}
