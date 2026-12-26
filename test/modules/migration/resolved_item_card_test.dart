import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_resolved_item_card.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/titles.dart';

const _longTitle =
    'The Reincarnated Swordmaster Who Became the Strongest Villainess in '
    'Another World';

void main() {
  for (final width in [320.0, 360.0]) {
    testWidgets('a long title still reads on a ${width.toInt()} dp phone', (
      tester,
    ) async {
      useScreen(tester, Size(width, 900));

      final old = Manga(
        source: 'Old',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/old',
        name: _longTitle,
        status: Status.ongoing,
        description: '',
        sourceId: null,
      );
      final match = MManga(name: '$_longTitle (Official)', link: '/new');
      await tester.pumpWidget(
        ProviderScope(
          child: testApp(
            Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(ShioriSpace.s16),
                child: MassMigrationResolvedItemCard(
                  item: MassMigrationResolvedItem(
                    sourceItem: old,
                    searchResult: MassMigrationSearchResult(
                      candidates: [
                        match,
                        MManga(name: 'Other', link: '/o'),
                      ],
                      selected: match,
                      usedQuery: 'Swordmaster',
                    ),
                    selectedCandidate: match,
                    destinationPreview: MManga(
                      chapters: [MChapter(name: 'Chapter 1', url: '/1')],
                    ),
                    shouldMigrate: true,
                  ),
                  sourceGroup: MassMigrationSourceGroup(
                    sourceName: 'Old',
                    itemType: ItemType.manga,
                    items: [old],
                  ),
                  destinationSource: Source(name: '', lang: ''),
                  isLoadingCandidate: false,
                  onShouldMigrateChanged: (_) {},
                  onPickAnotherCandidate: () {},
                  onSearchByHand: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      // Each title gets about half the card, not what two covers leave.
      expect(tester.getSize(find.text(_longTitle)).width, greaterThan(100));
      // The choice spans the card, wide enough for its two labels.
      final choice = find.byType(ShioriSegmentedControl<bool>);
      expect(tester.getSize(choice).width, greaterThan(width - 80));
      final l10n = AppLocalizations.of(tester.element(choice))!;
      expect(find.text(l10n.change), findsOneWidget);
      expect(
        tester.getSize(find.text(l10n.change)).width,
        lessThan(tester.getSize(choice).width / 2),
      );
    });
  }

  testWidgets('an anime counts episodes, from the one source to the other', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 900));
    final old = testManga(id: 1, name: 'Show', itemType: ItemType.anime);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: SingleChildScrollView(
              child: MassMigrationResolvedItemCard(
                item: MassMigrationResolvedItem(
                  sourceItem: old,
                  searchResult: const MassMigrationSearchResult(candidates: []),
                  selectedCandidate: MManga(name: 'Show', link: '/new'),
                  destinationPreview: MManga(chapters: []),
                ),
                sourceGroup: MassMigrationSourceGroup(
                  sourceName: 'Old source',
                  itemType: ItemType.anime,
                  items: [old],
                ),
                destinationSource: Source(name: 'New source', lang: 'en'),
                isLoadingCandidate: false,
                onShouldMigrateChanged: (_) {},
                onPickAnotherCandidate: () {},
                onSearchByHand: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('0 episodes → 0 episodes'), findsOneWidget);
    expect(
      find.text(
        "The new source lists no episodes, so this title's source can't be changed.",
      ),
      findsOneWidget,
    );
    final theirs = find.textContaining('Old source · 0');
    await tester.ensureVisible(theirs);
    await tester.tap(theirs);
    await tester.pumpAndSettle();
    expect(find.text('No episodes'), findsOneWidget);
    expect(find.textContaining('New source · 0'), findsOneWidget);
  });
}
