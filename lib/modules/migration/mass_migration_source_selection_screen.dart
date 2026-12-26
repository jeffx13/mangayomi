import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/migration/mass_migration_preview_screen.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:go_router/go_router.dart';

class MassMigrationSourceSelectionScreen extends StatelessWidget {
  const MassMigrationSourceSelectionScreen({
    required this.itemType,
    this.prioritizedManga,
    this.selectedMangas,
    super.key,
  });

  /// Which library to group. The screen lists every source in it.
  final ItemType itemType;

  /// Optional: the manga the user came from, whose source floats to the top.
  /// Null when opened library-wide (e.g. from More) rather than from a manga.
  final Manga? prioritizedManga;

  /// Optional: specific mangas selected by the user to migrate.
  final List<Manga>? selectedMangas;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sourceGroups = buildMassMigrationSourceGroups(
      itemType: itemType,
      prioritizedManga: prioritizedManga,
      selectedMangas: selectedMangas,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mass_migration_title)),
      body: sourceGroups.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: l10n.mass_migration_no_library_items,
              compact: true,
              actionLabel: l10n.browse,
              onAction: () => context.go('/browse'),
            )
          : ListView.separated(
              padding: pageInsets(context),
              itemCount: sourceGroups.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final sourceGroup = sourceGroups[index];
                void open() => Navigator.push(
                  context,
                  createRoute(
                    name: massMigrationRoute,
                    page: MassMigrationPreviewScreen(sourceGroup: sourceGroup),
                  ),
                );
                Widget row(VoidCallback? onTap) => ShioriSettingRow(
                  leading: MassMigrationSourceIcon(source: sourceGroup.source),
                  title: sourceGroup.sourceName,
                  subtitle: [
                    if ((sourceGroup.lang ?? '').isNotEmpty)
                      languageName(context, sourceGroup.lang!),
                    l10n.mass_migration_item_count(sourceGroup.count),
                  ].join(' · '),
                  arrow: true,
                  onTap: onTap,
                );
                if (isTv) {
                  return TvListRow(
                    children: [
                      Expanded(
                        child: TvRowButton(
                          autofocus: index == 0,
                          onTap: open,
                          child: row(null),
                        ),
                      ),
                    ],
                  );
                }
                return row(open);
              },
            ),
    );
  }
}
