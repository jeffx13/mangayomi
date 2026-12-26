import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/title/widgets/chapter_sort_labels.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:shiori/shiori.dart';

class ChapterOrderSettings extends StatelessWidget {
  const ChapterOrderSettings(this.types, {super.key});

  final List<ItemType> types;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<Settings>(
      initialData: settingsRepository.current,
      stream: settingsRepository.watch(),
      builder: (context, snapshot) => ShioriSettingsGroup(
        title: l10n.chapter_order,
        children: [
          for (final type in types) _row(context, snapshot.data!, type),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Settings settings, ItemType itemType) {
    final l10n = context.l10n;
    final sort = defaultChapterSort(settings, itemType);
    return ShioriValueRow<(ChapterSortBy, bool)>(
      title: itemType.localized(l10n),
      value: (
        ChapterSortBy.values.elementAtOrNull(sort.index!) ??
            ChapterSortBy.order,
        sort.reverse!,
      ),
      options: [
        for (final by in const [
          ChapterSortBy.order,
          ChapterSortBy.date,
          ChapterSortBy.name,
          ChapterSortBy.group,
        ])
          for (final ascending in const [true, false])
            ShioriChoice(
              (by, ascending),
              '${by.label(l10n)} · '
              '${by.direction(l10n, ascending: ascending)}',
            ),
      ],
      onChanged: (picked) => settingsRepository.update(
        (s) => storeChapterSortDefault(
          s,
          itemType,
          SortChapter(index: picked.$1.index, reverse: picked.$2),
        ),
      ),
    );
  }
}
