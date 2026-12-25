import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/active_filter_chips.dart';
import 'package:material_ui/material_ui.dart';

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
          home: Scaffold(body: ActiveFilterChips(itemType: ItemType.manga)),
        ),
      ),
    );
    expect(find.byType(InputChip), findsNothing);
    expect(find.byType(ListView), findsNothing);
  });
}
