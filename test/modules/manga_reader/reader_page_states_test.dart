import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

UChapDataPreload _page() =>
    UChapDataPreload(null, null, null, null, 0, null, 0);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: testTheme(brightness: Brightness.dark),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // A white reader background, where the old white text vanished.
      home: ColoredBox(color: Colors.white, child: child),
    ),
  );

  testWidgets('loading says how far it has come once it knows', (tester) async {
    await pump(
      tester,
      const ReaderPageLoading(progress: 0.42, delay: Duration.zero),
    );
    await tester.pumpAndSettle();
    expect(find.text('42%'), findsOneWidget);

    await pump(
      tester,
      const ReaderPageLoading(progress: 0, delay: Duration.zero),
    );
    await tester.pump();
    expect(find.byType(ShioriOverlayLabel), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a page that loads quickly never shows the ring', (tester) async {
    await pump(tester, const ReaderPageLoading(progress: 0));
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(
      ReaderPageLoading.defaultDelay - const Duration(milliseconds: 1),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Loaded: the caller puts the page in its place.
    await pump(tester, const SizedBox.shrink());
    await tester.pump(ReaderPageLoading.defaultDelay);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a page that takes longer shows the ring, progress kept', (
    tester,
  ) async {
    await pump(tester, const ReaderPageLoading(progress: 0));
    await tester.pump(ReaderPageLoading.defaultDelay);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Bytes arriving rebuild the same ring rather than starting over.
    await pump(tester, const ReaderPageLoading(progress: 0.5));
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('a failed page says so on its own card, and retries', (
    tester,
  ) async {
    var retried = false;
    await pump(
      tester,
      ReaderPageError(page: _page(), onRetry: () => retried = true),
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ReaderPageError)),
    )!;
    expect(find.text(l10n.image_loading_error), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text(l10n.image_loading_error),
        matching: find.byType(Material),
      ),
      findsWidgets,
    );
    await tester.tap(find.text(l10n.retry));
    expect(retried, isTrue);
  });

  testWidgets('a failed page says why', (tester) async {
    final page = _page()
      ..fail(const PageLoadError(PageFailure.busy, status: 429));
    await pump(tester, ReaderPageError(page: page, onRetry: () {}));
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ReaderPageError)),
    )!;
    expect(find.text(l10n.page_error_busy), findsOneWidget);
  });

  testWidgets('failing again, it offers to fetch the chapter anew', (
    tester,
  ) async {
    UChapDataPreload? reloaded;
    var retried = 0;
    final page = _page();
    Future<void> show({void Function(UChapDataPreload)? reload}) => pump(
      tester,
      ReaderPageRecovery(
        recover: (_, _, _) async => false,
        retry: (_) => retried++,
        reload: reload,
        child: ReaderPageError(key: UniqueKey(), page: page, onRetry: () {}),
      ),
    );

    await show(reload: (page) => reloaded = page);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ReaderPageError)),
    )!;
    expect(find.text(l10n.reload_chapter), findsNothing);
    await tester.tap(find.text(l10n.retry));
    // The reader retries, the pages around this one with it.
    expect(retried, 1);

    await show(reload: (page) => reloaded = page);
    await tester.tap(find.text(l10n.reload_chapter));
    expect(reloaded, same(page));

    // A local title has no links to fetch.
    await show();
    expect(find.text(l10n.reload_chapter), findsNothing);
  });
}
