import 'package:go_router/go_router.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/migration/mass_migration_destination_screen.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/language.dart';

/// Moves [titles], all of one source, to another: one through Migrate, more as
/// a mass migration. Done once the flow is left.
Future<void> moveTitles(BuildContext context, List<Manga> titles) {
  final first = titles.first;
  if (titles.length == 1) return context.push('/migrate', extra: first);
  return Navigator.push(
    context,
    createRoute(
      name: massMigrationRoute,
      page: MassMigrationPreviewScreen(
        sourceGroup: MassMigrationSourceGroup(
          sourceName: first.source!,
          lang: first.lang ?? '',
          sourceId: first.sourceId,
          itemType: first.itemType,
          items: titles,
        ),
      ),
    ),
  );
}

class MassMigrationPreviewScreen extends StatefulWidget {
  const MassMigrationPreviewScreen({required this.sourceGroup, super.key});

  final MassMigrationSourceGroup sourceGroup;

  @override
  State<MassMigrationPreviewScreen> createState() =>
      _MassMigrationPreviewScreenState();
}

class _MassMigrationPreviewScreenState
    extends State<MassMigrationPreviewScreen> {
  late final Set<int> _selected = {
    for (var i = 0; i < widget.sourceGroup.items.length; i++) i,
  };

  // Anchor for range selection: long-pressing an entry selects everything
  // between the last tapped entry and it (inclusive).
  int? _anchor;

  void _toggle(int index) {
    setState(() {
      if (!_selected.remove(index)) _selected.add(index);
      _anchor = index;
    });
  }

  void _selectRange(int index) {
    final anchor = _anchor;
    if (anchor == null) {
      _toggle(index);
      return;
    }
    setState(() {
      final start = anchor < index ? anchor : index;
      final end = anchor < index ? index : anchor;
      for (var i = start; i <= end; i++) {
        _selected.add(i);
      }
      _anchor = index;
    });
  }

  void _setAll(bool selectAll) {
    setState(() {
      _selected.clear();
      if (selectAll) {
        _selected.addAll([
          for (var i = 0; i < widget.sourceGroup.items.length; i++) i,
        ]);
      }
      _anchor = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sourceGroup = widget.sourceGroup;
    final total = sourceGroup.items.length;
    final allSelected = _selected.length == total;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mass_migration_preview_items),
        actions: [
          IconButton(
            tooltip: allSelected
                ? l10n.deselect_all
                : MaterialLocalizations.of(context).selectAllButtonLabel,
            onPressed: total == 0 ? null : () => _setAll(!allSelected),
            icon: Icon(
              allSelected
                  ? Symbols.deselect_rounded
                  : Symbols.select_all_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: MassMigrationSourceIcon(source: sourceGroup.source),
            title: Text(sourceGroup.sourceName),
            subtitle: Text(
              [
                if ((sourceGroup.lang ?? '').isNotEmpty)
                  languageName(context, sourceGroup.lang!),
                l10n.n_selected(_selected.length),
              ].join(' · '),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: sourceGroup.items.length,
              itemBuilder: (context, index) {
                final manga = sourceGroup.items[index];
                final selected = _selected.contains(index);
                final by = [
                  if ((manga.author ?? '').trim().isNotEmpty) manga.author!,
                  if ((manga.artist ?? '').trim().isNotEmpty) manga.artist!,
                ].join(' · ');
                final count = countOfChapters(
                  l10n,
                  sourceGroup.itemType,
                  manga.chapters.length,
                );
                // A tap picks, a long press picks the range from the last one.
                return Column(
                  children: [
                    ShioriListRow(
                      leading: MassMigrationCover(
                        libraryItem: manga,
                        source: sourceGroup.source,
                      ),
                      title: manga.name ?? l10n.mass_migration_unknown_title,
                      // Whole: titles that begin alike differ at the end.
                      titleMaxLines: 10,
                      // A line of its own, or a long name would cut it off.
                      subtitle: by.isEmpty ? count : by,
                      detail: by.isEmpty ? null : count,
                      selected: selected,
                      onTap: () => _toggle(index),
                      onLongPress: () => _selectRange(index),
                      onSecondaryTap: () => _selectRange(index),
                      trailing: selected
                          ? const Padding(
                              padding: EdgeInsets.all(ShioriSpace.s12),
                              child: Icon(
                                Symbols.check_circle_rounded,
                                fill: 1,
                              ),
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ShioriSpace.s16,
                      ),
                      child: MassMigrationChapterSection(
                        title: sourceGroup.itemType == ItemType.anime
                            ? l10n.episodes
                            : l10n.chapters,
                        itemType: sourceGroup.itemType,
                        chapters: [
                          for (final chapter in manga.chapters)
                            chapter.name ?? l10n.unknown,
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: SizedBox(
              width: double.infinity,
              child: ShioriButton(
                expand: true,
                label: l10n.mass_migration_select_destination_source,
                onPressed: _selected.isEmpty
                    ? null
                    : () {
                        final selectedItems = [
                          for (var i = 0; i < sourceGroup.items.length; i++)
                            if (_selected.contains(i)) sourceGroup.items[i],
                        ];
                        final filtered = MassMigrationSourceGroup(
                          sourceName: sourceGroup.sourceName,
                          itemType: sourceGroup.itemType,
                          items: selectedItems,
                          source: sourceGroup.source,
                          lang: sourceGroup.lang,
                          sourceId: sourceGroup.sourceId,
                        );
                        Navigator.push(
                          context,
                          createRoute(
                            name: massMigrationRoute,
                            page: MassMigrationDestinationScreen(
                              sourceGroup: filtered,
                            ),
                          ),
                        );
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
