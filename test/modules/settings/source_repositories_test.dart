import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/settings/browse/source_repositories.dart';

import '../../support/test_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    Map<ItemType, ({int sources, int updates})> counts = const {},
    Set<String> unanswered = const {},
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          for (final type in ItemType.values) ...[
            extensionsRepoStateProvider(type).overrideWith(_GitHubRepos.new),
            repoSourceCountsProvider(type)
                .overrideWith((ref) => Stream.value({_url: ?counts[type]})),
          ],
          unansweredReposProvider.overrideWithBuild((_, _) => unanswered),
        ],
        child: testApp(SourceRepositories()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an address every library lists is one row', (tester) async {
    await pump(tester);

    expect(find.text('Curated extensions'), findsOneWidget);
  });

  testWidgets('says what a repository brings, and that it does not answer', (
    tester,
  ) async {
    await pump(
      tester,
      counts: {
        ItemType.manga: (sources: 3, updates: 0),
        ItemType.anime: (sources: 21, updates: 1),
      },
      unanswered: {_url},
    );

    expect(
      find.text('Anime 21 · Manga 3 · 1 update · not answering'),
      findsOneWidget,
    );
  });

  testWidgets('Add takes a web address no library has yet', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Add repository'));
    await tester.pumpAndSettle();

    bool canAdd() =>
        tester
            .widget<ShioriButton>(find.widgetWithText(ShioriButton, 'Add'))
            .onPressed !=
        null;
    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextFormField), text);
      await tester.pump();
    }

    expect(canAdd(), isFalse);
    await type('example.com/index.json');
    expect(canAdd(), isFalse);
    expect(find.text('Invalid URL format'), findsOneWidget);
    await type(_url);
    expect(canAdd(), isFalse);
    expect(find.text('Repository already exists!'), findsOneWidget);
    await type('https://example.com/index.json');
    expect(canAdd(), isTrue);
  });
}

const _url =
    'https://raw.githubusercontent.com/example/extensions/main/anime_index.json';

class _GitHubRepos extends ExtensionsRepoState {
  @override
  List<Repo> build(ItemType itemType) => [
    Repo(name: 'Curated extensions', jsonUrl: _url),
  ];
}
