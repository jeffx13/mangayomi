import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/chapter_filter_list_tile_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// 0 none, 1 all, 3 some; a tap cycles some, all, none, all.
int bulkCategoryTileType({
  required int titlesWith,
  required int titles,
  required bool touched,
  required bool chosen,
}) {
  if (touched) return chosen ? 1 : 0;
  if (titlesWith == 0) return 0;
  return titlesWith == titles ? 1 : 3;
}

Future<void> showCategorySelectionDialog({
  required BuildContext context,
  required WidgetRef ref,
  required ItemType itemType,
  Manga? singleManga,
  List<Manga>? bulkMangas,
}) {
  assert(
    (singleManga != null) ^ (bulkMangas != null),
    "Provide either singleManga or bulkMangas, not both.",
  );
  final l10n = l10nLocalizations(context)!;
  final bool isBulk = bulkMangas != null;
  final bool isFavorite = !isBulk && (singleManga!.favorite ?? false);
  // A title added again starts with the categories it had.
  final categoryIds = [...?singleManga?.categories];
  // Only the categories tapped change; each title keeps its others.
  final touched = <int>{};
  return showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => ShioriDialog(
        title: l10n.set_categories,
        content: SizedBox(
          width: double.maxFinite,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: context.height(0.55)),
            child: StreamBuilder(
              stream: categoryRepository.watchByItemType(itemType),
              builder: (context, snapshot) {
                final empty = ShioriEmptyState(
                  mood: ShioriMood.smiling,
                  title: l10n.library_no_category_exist,
                  compact: true,
                );
                if (!snapshot.hasData || snapshot.data!.isEmpty) return empty;
                var entries = (snapshot.data!
                  ..sort((a, b) => (a.pos ?? 0).compareTo(b.pos ?? 0)));
                if (isFavorite || isBulk) {
                  entries = entries.where((e) => !(e.hide ?? false)).toList();
                }
                if (entries.isEmpty) return empty;
                return SuperListView.builder(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final category = entries[index];
                    if (!isBulk) {
                      final isSelected = categoryIds.contains(category.id);
                      return Padding(
                        key: ValueKey(category.id),
                        padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
                        child: ListTileChapterFilter(
                          label: category.name!,
                          onTap: () {
                            setState(() {
                              isSelected
                                  ? categoryIds.remove(category.id)
                                  : categoryIds.add(category.id!);
                            });
                          },
                          type: isSelected ? 1 : 0,
                        ),
                      );
                    }
                    final type = bulkCategoryTileType(
                      titlesWith: bulkMangas
                          .where(
                            (m) => m.categories?.contains(category.id) ?? false,
                          )
                          .length,
                      titles: bulkMangas.length,
                      touched: touched.contains(category.id),
                      chosen: categoryIds.contains(category.id),
                    );
                    return Padding(
                      key: ValueKey(category.id),
                      padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
                      child: ListTileChapterFilter(
                        label: category.name!,
                        type: type,
                        onTap: () => setState(() {
                          touched.add(category.id!);
                          if (type == 1) {
                            categoryIds.remove(category.id);
                          } else {
                            categoryIds.add(category.id!);
                          }
                        }),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        actions: [
          ShioriButton.quiet(
            icon: Symbols.edit_rounded,
            label: l10n.edit,
            // The dialog stays, to list a category made there on the way back.
            onPressed: () => context.push(
              "/categories",
              extra: (
                true,
                itemType == ItemType.manga
                    ? 0
                    : itemType == ItemType.anime
                    ? 1
                    : 2,
              ),
            ),
          ),
          ShioriButton.quiet(
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          ShioriButton(
            label: l10n.ok,
            onPressed: () {
              // One deleted through Edit is no longer anyone's.
              final existing = {
                for (final c in categoryRepository.getByItemType(itemType))
                  c.id,
              };
              categoryIds.retainWhere(existing.contains);
              if (isBulk) {
                final now = DateTime.now().millisecondsSinceEpoch;
                final changed = <Manga>[];
                // Read again, as Edit may have taken a category from them.
                for (var manga in mangaRepository.getAllByIds([
                  for (final m in bulkMangas) m.id!,
                ]).nonNulls) {
                  final before = manga.categories ?? const <int>[];
                  final after = {
                    ...before.where((id) => !touched.contains(id)),
                    ...categoryIds.where(touched.contains),
                  };
                  if (after.length == before.toSet().length &&
                      after.containsAll(before)) {
                    continue;
                  }
                  changed.add(
                    manga
                      ..categories = after.toList()
                      ..updatedAt = now,
                  );
                }
                mangaRepository.putAll(changed);
                ref.read(mangasListStateProvider.notifier).clear();
                ref.read(isLongPressedStateProvider.notifier).update(false);
              } else {
                if (!isFavorite) {
                  singleManga!.favorite = true;
                  singleManga.dateAdded = DateTime.now().millisecondsSinceEpoch;
                }
                singleManga.categories = categoryIds;
                // Onto the row as it is now: it may have loaded since.
                final stored = mangaRepository.findById(singleManga.id!);
                final saved = stored == null
                    ? singleManga
                    : (stored
                        ..favorite = true
                        ..dateAdded = singleManga.dateAdded
                        ..categories = categoryIds);
                unawaited(
                  mangaRepository
                      .save(saved)
                      .then((_) => linkBySourceIds([saved])),
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}
