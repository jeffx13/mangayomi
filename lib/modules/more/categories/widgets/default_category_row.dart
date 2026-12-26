import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:shiori/shiori.dart';

/// Where a new title of [itemType] goes: asked each time, nowhere or one of
/// [categories].
class DefaultCategoryRow extends StatelessWidget {
  const DefaultCategoryRow({
    super.key,
    required this.itemType,
    required this.settings,
    required this.categories,
    required this.title,
    this.description,
  });

  final ItemType itemType;
  final Settings settings;
  final List<Category> categories;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chosen = defaultCategoryId(settings, itemType);
    final ordered = [...categories]
      ..sort((a, b) => (a.pos ?? 0).compareTo(b.pos ?? 0));
    return ShioriValueRow<int>(
      title: title,
      description: description,
      // -1 stands for asking; a category that is gone asks again.
      value: chosen == 0 || categories.any((c) => c.id == chosen)
          ? chosen ?? -1
          : -1,
      options: [
        ShioriChoice(-1, l10n.default_category_ask),
        ShioriChoice(0, l10n.default_category_none),
        for (final c in ordered) ShioriChoice(c.id!, c.name!),
      ],
      onChanged: (id) => settingsRepository.update(
        (s) => setDefaultCategoryId(s, itemType, id == -1 ? null : id),
      ),
    );
  }
}
