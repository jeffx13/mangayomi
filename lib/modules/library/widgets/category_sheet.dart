import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/categories/widgets/custom_textfield.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What a held category's name in the library offers; without a [category] it
/// is Default, which can only be found among the others.
Future<void> showCategorySheet(
  BuildContext context, {
  required ItemType itemType,
  required Category? category,
  required VoidCallback onHide,
}) {
  final l10n = context.l10n;
  return showShioriSheet<void>(
    context,
    title: category?.name ?? l10n.default0,
    builder: (sheet) => StatefulBuilder(
      builder: (_, setState) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (category != null) ...[
            ShioriSettingRow(
              icon: Symbols.edit_rounded,
              title: l10n.rename,
              onTap: () {
                Navigator.pop(sheet);
                renameCategory(context, category);
              },
            ),
            ShioriSwitchRow(
              icon: Symbols.update_rounded,
              title: l10n.update_these_titles,
              value: category.shouldUpdate ?? true,
              onChanged: (on) {
                setState(() => category.shouldUpdate = on);
                categoryRepository.save(category);
              },
            ),
            ShioriSwitchRow(
              icon: Symbols.visibility_rounded,
              title: l10n.show_in_the_library,
              value: true,
              onChanged: (_) {
                Navigator.pop(sheet);
                onHide();
              },
            ),
          ],
          ShioriSettingRow(
            icon: Symbols.reorder_rounded,
            title: l10n.all_categories,
            subtitle: l10n.all_categories_hint,
            arrow: true,
            onTap: () {
              Navigator.pop(sheet);
              context.push('/categories', extra: (true, itemType.index));
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> renameCategory(BuildContext context, Category category) async {
  final name = await promptCategoryName(
    context,
    title: context.l10n.rename_category,
    confirmLabel: context.l10n.rename,
    existing: categoryRepository.getByItemType(category.forItemType),
    initial: category.name,
  );
  if (name == null) return;
  await categoryRepository.save(category..name = name);
}

Future<void> addCategory(BuildContext context, ItemType itemType) async {
  final name = await promptCategoryName(
    context,
    title: context.l10n.add_category,
    confirmLabel: context.l10n.add,
    existing: categoryRepository.getByItemType(itemType),
  );
  if (name == null) return;
  await categoryRepository.create(
    Category(
      forItemType: itemType,
      name: name,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ),
  );
}
