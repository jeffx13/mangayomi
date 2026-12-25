import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/services/local_books/local_identity.dart'
    show folderOf;
import 'package:mangayomi/services/local_books/local_titles.dart';

/// Opens [source]'s Popular page, or its Latest, and marks it the last used.
void openSource(
  BuildContext context,
  Source source,
  ItemType itemType, {
  required bool latest,
}) {
  final isLocal = source.name == "local" && source.lang == "";
  if (!isLocal) sourceRepository.markLastUsed(itemType, source.id);
  context.push('/mangaHome', extra: (source, latest));
}

class SourceListTile extends StatelessWidget {
  final ItemType itemType;
  final Source source;

  bool get isLocal => source.name == "local" && source.lang == "";

  const SourceListTile({
    super.key,
    required this.source,
    required this.itemType,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) => ListTile(
        onTap: () => openSource(context, source, itemType, latest: false),
        // Two lines take no heed of the theme's row height.
        minVerticalPadding: ShioriSpace.s12,
        contentPadding: const EdgeInsetsDirectional.only(
          start: ShioriSpace.s16,
          // The pin's own room reaches under the head's last button.
          end: ShioriSpace.s4,
        ),
        leading: SourceIcon(
          iconUrl: source.iconUrl,
          fallback: isLocal
              ? Symbols.folder_rounded
              : Symbols.extension_rounded,
        ),
        subtitle: isLocal
            ? LocalSourceSummary(itemType: itemType)
            : SourceMeta(source: source),
        title: Text(isLocal ? context.l10n.own_files : source.name!),
        // As wide as its actions: a longer word for "Latest" in another
        // language is not cut. The files' page sorts by latest itself.
        trailing: isLocal
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (source.supportLatest ?? true)
                    ShioriButton.quiet(
                      label: context.l10n.latest,
                      onPressed: () =>
                          openSource(context, source, itemType, latest: true),
                    ),
                  IconButton(
                    padding: const EdgeInsets.all(0),
                    onPressed: () {
                      sourceRepository.save(
                        source..isPinned = !source.isPinned!,
                      );
                    },
                    tooltip: source.isPinned!
                        ? context.l10n.unpin
                        : context.l10n.pin,
                    icon: Icon(
                      Symbols.push_pin_rounded,
                      fill: source.isPinned! ? 1 : 0,
                      color: source.isPinned!
                          ? context.shiori.color.fg
                          : context.shiori.color.fgMuted,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// TV: the source, Latest and Pin as three buttons the remote moves between.
class TvSourceRow extends StatelessWidget {
  final Source source;
  final ItemType itemType;
  final FocusNode? sourceNode;
  final FocusNode? latestNode;
  final FocusNode? pinNode;

  const TvSourceRow({
    super.key,
    required this.source,
    required this.itemType,
    this.sourceNode,
    this.latestNode,
    this.pinNode,
  });

  bool get isLocal => source.name == "local" && source.lang == "";

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) => TvListRow(
        children: [
          Expanded(
            child: TvRowButton(
              focusNode: sourceNode,
              onTap: () => openSource(context, source, itemType, latest: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                  vertical: ShioriSpace.s8,
                ),
                child: Row(
                  children: [
                    SourceIcon(iconUrl: source.iconUrl),
                    const SizedBox(width: ShioriSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isLocal ? context.l10n.own_files : source.name!,
                            style: context.shiori.text.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isLocal)
                            LocalSourceSummary(itemType: itemType)
                          else
                            SourceMeta(source: source),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (source.supportLatest ?? true) ...[
            const SizedBox(width: ShioriSpace.s8),
            TvRowButton(
              focusNode: latestNode,
              onTap: () => openSource(context, source, itemType, latest: true),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                  vertical: ShioriSpace.s12,
                ),
                child: Text(
                  context.l10n.latest,
                  style: TextStyle(color: context.shiori.color.fg),
                ),
              ),
            ),
          ],
          if (!isLocal) ...[
            const SizedBox(width: ShioriSpace.s8),
            TvRowButton(
              focusNode: pinNode,
              onTap: () {
                sourceRepository.save(source..isPinned = !source.isPinned!);
              },
              child: Padding(
                padding: const EdgeInsets.all(ShioriSpace.s12),
                child: Icon(
                  Symbols.push_pin_rounded,
                  semanticLabel: source.isPinned!
                      ? context.l10n.unpin
                      : context.l10n.pin,
                  fill: source.isPinned! ? 1 : 0,
                  color: source.isPinned!
                      ? context.shiori.color.accentInk
                      : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A source's or an extension's icon, on a quiet tile while it loads or
/// when it has none.
class SourceIcon extends StatelessWidget {
  const SourceIcon({
    super.key,
    required this.iconUrl,
    this.size = 37,
    this.fallback = Symbols.extension_rounded,
  });

  final String? iconUrl;

  /// The glyph where there is no picture.
  final IconData fallback;

  /// The side of the tile: a list row's by default, larger on a detail page.
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(child: Icon(fallback, size: size * 0.6));
    final url = iconUrl ?? '';
    return Container(
      height: size,
      width: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.shiori.color.ink2,
        borderRadius: BorderRadius.circular(ShioriShape.cover),
      ),
      child: url.isEmpty
          ? placeholder
          : cachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              width: size,
              height: size,
              errorWidget: placeholder,
              useCustomNetworkImage: false,
            ),
    );
  }
}

/// A source's language, and an NSFW badge when it carries one.
class SourceMeta extends StatelessWidget {
  const SourceMeta({super.key, required this.source});

  final Source source;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Row(
      spacing: ShioriSpace.s4,
      children: [
        Flexible(
          child: Text(
            languageName(context, source.lang!.toLowerCase()),
            style: tokens.caption,
          ),
        ),
        if (source.isNsfw ?? false)
          EntryBadgeChip(label: 'NSFW', tone: tokens.color.error),
      ],
    );
  }
}

/// How much the Local source holds: its titles and the folders they are in.
class LocalSourceSummary extends ConsumerWidget {
  const LocalSourceSummary({super.key, required this.itemType});

  final ItemType itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final titles = ref.watch(localListedProvider(itemType)).value ?? const [];
    final folders = {for (final m in titles) folderOf(m.link ?? '')}.length;
    return Text(
      titles.isEmpty
          ? l10n.local_source_empty
          : l10n.local_source_summary(titles.length, folders),
      style: context.shiori.caption,
    );
  }
}
