import 'package:mangayomi/modules/library/providers/library_pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:shiori/shiori.dart';

class OtherKindMatches extends ConsumerWidget {
  const OtherKindMatches({super.key, required this.page, required this.onOpen});

  final LibraryPage page;
  final ValueChanged<ItemType> onOpen;

  int _matches(WidgetRef ref, ItemType kind) => ref.watch(
    libraryPageProvider((
      kind: kind,
      tab: page.tab,
      query: page.query,
      ignoreFilters: page.ignoreFilters,
    )).select((titles) => titles.value?.length ?? 0),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final found = [
      for (final kind in ref.watch(visibleKindsProvider))
        if (kind != page.kind) (kind, _matches(ref, kind)),
    ].where((e) => e.$2 > 0);
    if (found.isEmpty) return const SizedBox.shrink();
    return Padding(
      // With the button's own, the words start on the page's margin.
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s4),
      child: Wrap(
        children: [
          for (final (kind, count) in found)
            ShioriButton.quiet(
              icon: Symbols.arrow_forward_rounded,
              label: l10n.n_in_kind(count, kind.localized(l10n)),
              onPressed: () => onOpen(kind),
            ),
        ],
      ),
    );
  }
}
