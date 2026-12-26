import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/title/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:shiori/shiori.dart';

ImageProvider _cover(Manga manga) => manga.customCoverImage != null
    ? customCoverThumbnail(manga)
    : coverProvider(
        toImgUrl(manga.customCoverFromTracker ?? manga.imageUrl ?? ''),
        cacheMaxAge: const Duration(days: 7),
      );

/// Opens the title's page; a long press adds it to the library or takes it
/// out, as on any Browse page.
Future<void> _toggleLibrary(WidgetRef ref, BuildContext context, Manga manga) =>
    pushToMangaReaderDetail(
      ref: ref,
      context: context,
      archiveId: manga.id,
      lang: '',
      source: 'local',
      sourceId: null,
      itemType: manga.itemType,
      addToFavourite: true,
    );

/// The round button that adds a title to the library where it stands.
class _AddButton extends ConsumerWidget {
  const _AddButton({required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final size = tokens.scaled(32);
    return Semantics(
      button: true,
      label: context.l10n.add_to_library,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => addToLibraryFlow(context, ref, manga),
        child: SizedBox.square(
          dimension: size < tokens.density.minTarget
              ? tokens.density.minTarget
              : size,
          child: Center(
            child: Material(
              color: tokens.color.accent,
              shape: const CircleBorder(),
              child: SizedBox.square(
                dimension: size,
                child: Icon(
                  Symbols.add_rounded,
                  size: size * 0.6,
                  color: tokens.color.onAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A local title on the Local page: its cover, its name, the mark when it is
/// in the library and a button to add it when it is not.
class LocalTitleCard extends ConsumerWidget {
  const LocalTitleCard({
    super.key,
    required this.manga,
    required this.isComfortableGrid,
    this.autofocus = false,
  });

  final Manga manga;
  final bool isComfortableGrid;
  final bool autofocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inLibrary = manga.favorite ?? false;
    final name = manga.name ?? '';
    final image = _cover(manga);
    return CoverFlight(
      mangaId: manga.id,
      image: image,
      builder: (context, fly, leaving) => CoverViewWidget(
        fly: fly,
        autofocus: autofocus,
        isComfortableGrid: isComfortableGrid,
        image: image,
        bottomTextWidget: BottomTextWidget(
          maxLines: 1,
          text: name,
          isComfortableGrid: true,
        ),
        onTap: () {
          leaving();
          context.push('/manga-reader/detail', extra: manga.id);
        },
        onLongPress: () => _toggleLibrary(ref, context, manga),
        onSecondaryTap: () => _toggleLibrary(ref, context, manga),
        children: [
          Container(color: inLibrary ? inLibraryVeil : null),
          if (inLibrary)
            const PositionedDirectional(
              top: ShioriSpace.s4,
              start: ShioriSpace.s4,
              child: InLibraryBadge(),
            ),
          if (!isComfortableGrid)
            BottomTextWidget(text: name, endInset: inLibrary ? 0 : 40),
          if (!inLibrary)
            PositionedDirectional(
              bottom: 2,
              end: 2,
              child: _AddButton(manga: manga),
            ),
        ],
      ),
    );
  }
}

/// A local title as a row of the list display.
class LocalTitleTile extends ConsumerWidget {
  const LocalTitleTile({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inLibrary = manga.favorite ?? false;
    final image = _cover(manga);
    final tile = CoverFlight(
      mangaId: manga.id,
      image: image,
      builder: (context, fly, leaving) => ListTile(
        onTap: () {
          leaving();
          context.push('/manga-reader/detail', extra: manga.id);
        },
        onLongPress: () => _toggleLibrary(ref, context, manga),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(ShioriShape.cover),
          child: fly(
            Image(height: 55, width: 40, fit: BoxFit.cover, image: image),
          ),
        ),
        title: Text(manga.name ?? '', maxLines: 2),
        trailing: inLibrary ? const InLibraryBadge() : _AddButton(manga: manga),
      ),
    );
    return GestureDetector(
      onSecondaryTap: () => _toggleLibrary(ref, context, manga),
      child: tile,
    );
  }
}

/// A book the scan found but could not read: greyed, laid out as the
/// grid's other cards, with why under its icon; a tap tells more.
class UnreadableCard extends StatelessWidget {
  const UnreadableCard({
    super.key,
    required this.name,
    required this.reason,
    required this.isComfortableGrid,
    required this.onTap,
  });

  final String name;
  final UnreadableReason reason;
  final bool isComfortableGrid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final box = ColoredBox(
      color: tokens.color.ink2,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ShioriSpace.s4,
            children: [
              Icon(
                reason == UnreadableReason.notDownloaded
                    ? Symbols.cloud_download_rounded
                    : Symbols.error_rounded,
                color: tokens.color.fgMuted,
                size: tokens.scaled(32),
              ),
              Text(
                unreadableReasonLabel(context, reason),
                style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
    return Opacity(
      opacity: 0.55,
      child: CoverViewWidget(
        onTap: onTap,
        isComfortableGrid: isComfortableGrid,
        bottomTextWidget: BottomTextWidget(
          maxLines: 1,
          text: name,
          isComfortableGrid: true,
        ),
        children: [
          // Without an image the comfortable card lays its children out in a
          // column, the compact one stacks them.
          if (isComfortableGrid)
            Expanded(child: box)
          else ...[
            SizedBox.expand(child: box),
            BottomTextWidget(text: name),
          ],
        ],
      ),
    );
  }
}

/// Why an unreadable book is greyed, in a few words.
String unreadableReasonLabel(BuildContext context, UnreadableReason reason) =>
    reason == UnreadableReason.notDownloaded
    ? context.l10n.local_book_in_icloud_short
    : context.l10n.local_book_cant_read;
