import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/modules/library/widgets/active_filter_chips.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

class _On extends ActiveFilterChipsState {
  @override
  bool build() => true;
}

class _Off extends ActiveFilterChipsState {
  @override
  bool build() => false;
}

void main() {
  testWidgets('turned off, the chips render nothing', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activeFilterChipsProvider.overrideWith(_Off.new)],
        child: MaterialApp(
          home: Scaffold(body: ActiveFilterChips(kinds: [ItemType.manga])),
        ),
      ),
    );
    expect(find.byType(InputChip), findsNothing);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets(
    'a picked source without titles filters nothing and has no chip',
    (tester) async {
      late WidgetRef ref;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeFilterChipsProvider.overrideWith(_On.new),
            libraryPickedSourcesStateProvider(itemType: ItemType.manga)
                .overrideWithBuild((_, _) => ['Gone']),
            librarySourceIdsProvider(itemType: ItemType.manga)
                .overrideWithValue(const []),
            for (final filter in LibraryFilter.values)
              libraryFilterStateProvider(
                itemType: ItemType.manga,
                filter: filter,
              ).overrideWithBuild((_, _) => 0),
          ],
          child: testApp(
            Scaffold(
              body: Consumer(
                builder: (_, r, _) {
                  ref = r;
                  return const ActiveFilterChips(kinds: [ItemType.manga]);
                },
              ),
            ),
          ),
        ),
      );
      expect(find.byType(InputChip), findsNothing);
      expect(libraryIsFiltered(ref, ItemType.manga), isFalse);
    },
  );
}
