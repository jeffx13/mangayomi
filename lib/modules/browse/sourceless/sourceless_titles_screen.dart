import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/modules/migration/mass_migration_preview_screen.dart';
import 'package:mangayomi/modules/widgets/deferred_cover_image.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The library titles whose source is not installed: install it where a
/// repository offers it, else move them to another.
class SourcelessTitlesScreen extends ConsumerStatefulWidget {
  const SourcelessTitlesScreen({super.key});

  @override
  ConsumerState<SourcelessTitlesScreen> createState() =>
      _SourcelessTitlesScreenState();
}

class _SourcelessTitlesScreenState
    extends ConsumerState<SourcelessTitlesScreen> {
  final installed = sourceRepository.watchInstalled();

  /// Opens [route], and looks again once it is left: its titles may have moved.
  Future<void> _visit(Future<void> Function() route) async {
    await route();
    if (mounted) setState(() {});
  }

  Future<void> _move(Manga manga) => _visit(() => moveTitles(context, [manga]));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sourceless_title)),
      body: StreamBuilder(
        stream: installed,
        builder: (context, _) {
          final groups = sourcelessGroups();
          if (groups.isEmpty) {
            return ShioriEmptyState(
              mood: ShioriMood.asleep,
              title: l10n.sourceless_none,
            );
          }
          final missing = [for (final m in missingSources(groups)) m.source];
          final rows = <Object>[
            // One has its own button.
            if (missing.length > 1) missing,
            for (final group in groups) ...[group, ...group.titles],
          ];
          // A row moves its title alone only where the group's button does not
          // already do just that.
          final movable = {
            for (final group in groups)
              if (group.offer == null && group.titles.length > 1)
                for (final title in group.titles) title.id,
          };
          return ListView.builder(
            padding: pageInsets(context),
            itemCount: rows.length,
            itemBuilder: (context, i) => switch (rows[i]) {
              final SourcelessGroup group => _header(group),
              final Manga manga => _title(manga, movable.contains(manga.id)),
              final List<Source> offers => Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShioriSpace.s16,
                  ShioriSpace.s8,
                  ShioriSpace.s16,
                  0,
                ),
                child: InstallSourcesButton(
                  key: const ValueKey('install all'),
                  sources: offers,
                  expand: true,
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          );
        },
      ),
    );
  }

  Widget _header(SourcelessGroup group) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final offer = group.offer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s24,
        ShioriSpace.s16,
        ShioriSpace.s8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s4,
        children: [
          Semantics(
            header: true,
            child: Text(group.source, style: tokens.text.section),
          ),
          Text(
            [
              group.itemType.localized(l10n),
              if (group.lang.isNotEmpty)
                languageName(context, group.lang.toLowerCase()),
              l10n.sourceless_count(group.titles.length),
            ].join(' · '),
            style: tokens.caption,
          ),
          Padding(
            padding: const EdgeInsets.only(top: ShioriSpace.s4),
            child: offer == null
                ? ShioriButton.secondary(
                    label: group.titles.length == 1
                        ? l10n.sourceless_find
                        : l10n.sourceless_find_all,
                    icon: Symbols.swap_horiz_rounded,
                    onPressed: () =>
                        _visit(() => moveTitles(context, group.titles)),
                  )
                : InstallSourcesButton(
                    key: ValueKey(offer.id),
                    sources: [offer],
                    label: l10n.sourceless_install,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _title(Manga manga, bool movable) {
    const height = 56.0;
    return ShioriListRow(
      leading: ShioriThumbnail(
        height: height,
        child: DeferredCoverImage(
          width: height * coverAspect,
          height: height,
          builder: (context) => Image(
            image: resolveCoverImage(manga, ref, line: true),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
      title: manga.name ?? '',
      titleMaxLines: 3,
      onTap: () =>
          _visit(() => context.push('/manga-reader/detail', extra: manga.id)),
      trailing: movable
          ? IconButton(
              tooltip: context.l10n.sourceless_find,
              icon: const Icon(Symbols.swap_horiz_rounded),
              onPressed: () => _move(manga),
            )
          : null,
    );
  }
}
