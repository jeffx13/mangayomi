import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/source/widget/mangas_card_selector.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// Popular, Latest and Filter, over a source's list.
class SourceListTabs extends StatelessWidget {
  const SourceListTabs({
    super.key,
    required this.selected,
    required this.hasLatest,
    required this.hasFilters,
    required this.onSelected,
  });

  /// 0 for Popular, 1 for Latest, 2 for Filter.
  final int selected;
  final bool hasLatest;
  final bool hasFilters;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = [
      (Symbols.local_fire_department_rounded, l10n.popular),
      (Symbols.schedule_rounded, l10n.latest),
      (Symbols.filter_list_rounded, l10n.filter),
    ];
    return Column(
      children: [
        SizedBox(
          width: context.width(1),
          height: selectorRowHeight(context),
          child: SuperListView.builder(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            // With each chip's own 8, they start on the page's margin.
            padding: const EdgeInsetsDirectional.only(
              start: ShioriSpace.s8,
              end: ShioriSpace.s16,
            ),
            itemCount: types.length,
            itemBuilder: (context, index) {
              if (!hasFilters && index == 2) {
                return const SizedBox.shrink();
              }
              if (!hasLatest && index == 1) {
                return const SizedBox.shrink();
              }
              return MangasCardSelector(
                icon: types[index].$1,
                selected: selected == index,
                text: types[index].$2,
                onPressed: () => onSelected(index),
              );
            },
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
