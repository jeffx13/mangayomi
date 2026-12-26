import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_find.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

/// A site with two shows of 200 episodes, whose whole lists wait for [rest].
class _Site extends DanmakuPlatform {
  _Site() : super(ServiceNet());

  final rest = Completer<void>();

  @override
  DanmakuSite get site => DanmakuSite.tencent;

  @override
  List<String> get hosts => const [];

  @override
  Future<List<DanmakuShow>> search(String name) async => [
    for (final title in ['凡人修仙传', '凡人修仙传 重制版'])
      DanmakuShow(site: site, id: title, title: title, kind: '动漫'),
  ];

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    if (around == null) await rest.future;
    return [
      for (
        var n = around == null ? 1 : 91;
        n <= (around == null ? 200 : 120);
        n++
      )
        DanmakuEpisode(number: n, id: '${show.id} $n', seconds: 1300),
    ];
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async => [
    DanmakuPart(0, seconds, () async => const [Danmaku(1, 'first!')]),
  ];
}

void main() {
  setUp(openTestDb);

  testWidgets('a site opens on its episodes with the one taken in sight, and '
      'another one or another show is a tap away', (tester) async {
    useScreen(tester, const Size(393, 852));
    final chapter = Chapter(mangaId: 1, name: '第105集')
      ..manga.value = testManga(id: 1, name: '凡人修仙传');
    final site = _Site();
    late final DanmakuSearch search;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          danmakuSearchFactoryProvider.overrideWithValue(
            (_) => search = DanmakuSearch(
              query: () async =>
                  const EpisodeQuery(names: ['凡人修仙传'], episode: 105),
              platforms: [site],
            ),
          ),
        ],
        child: shotApp(Material(child: DanmakuFind(episode: chapter))),
      ),
    );
    await settle(tester);
    int? taken() => search.results.single.episode?.number;
    // The tick stands in the row of the number.
    void ticked(String number) => expect(
      tester.getCenter(find.byIcon(Symbols.check_rounded)).dy,
      moreOrLessEquals(tester.getCenter(find.text(number)).dy, epsilon: 2),
    );

    await tester.tap(find.text('Tencent Video'));
    await settle(tester);
    expect(taken(), 105);
    ticked('105');
    final place = tester.getTopLeft(find.text('105'));
    site.rest.complete();
    await settle(tester);
    expect(tester.getTopLeft(find.text('105')), place);

    await tester.tap(find.text('107'));
    await settle(tester);
    expect(taken(), 107);
    ticked('107');

    // The show it is leads back to its episodes.
    await tester.tap(find.text('Change'));
    await settle(tester);
    await tester.tap(
      find.descendant(of: find.byType(ListView), matching: find.text('凡人修仙传')),
    );
    await settle(tester);
    expect(taken(), 107);
    ticked('107');

    await tester.tap(find.text('Change'));
    await settle(tester);
    await tester.tap(find.text('凡人修仙传 重制版'));
    await settle(tester);
    expect(search.results.single.show!.title, '凡人修仙传 重制版');
    expect(taken(), 105);
    ticked('105');

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('凡人修仙传 重制版 · E105 · 21:40'), findsOneWidget);
  });
}
