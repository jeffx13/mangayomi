import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/downloads_page.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;

  setUp(() async {
    useTestFolders();
    db = await openTestDb();
    final title = testManga(id: 1, name: 'Queued', sourceId: 1);
    db.writeTxnSync(() {
      db.mangas.putSync(title);
      for (final id in [1, 2]) {
        final chapter = Chapter(id: id, mangaId: 1, name: 'Chapter $id')
          ..manga.value = title;
        db.chapters.putSync(chapter);
        db.downloads.putSync(
          Download(
            id: id,
            succeeded: 0,
            failed: id == 1 ? 1 : 0,
            total: 100,
            isDownload: false,
            isStartDownload: id != 1,
          )..chapter.value = chapter,
        );
      }
    });
  });

  testWidgets('a failed download is retried from its row, and all cancelled', (
    tester,
  ) async {
    final started = <int>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          downloadChapterProvider.overrideWith((ref, args) async {
            started.add(args.chapter.id!);
          }),
        ],
        child: testApp(const DownloadsPage()),
      ),
    );
    final retry = find.byTooltip('Retry');
    await pumpUntil(tester, () => retry.evaluate().isNotEmpty);
    final material = MaterialLocalizations.of(
      tester.element(find.byType(DownloadsPage)),
    );
    Finder menus(Type within) => find.descendant(
      of: find.byType(within),
      matching: find.byTooltip(material.moreButtonTooltip),
    );

    // Only the failed row has it.
    await tester.tap(retry);
    await pumpUntil(tester, () => started.isNotEmpty, what: 'the retry');
    expect(started, [1]);

    await tester.tap(menus(AppBar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel all downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel all downloads').last);
    await pumpUntil(tester, () => db.downloads.countSync() == 0);
    // What an unfinished download left is deleted a second later.
    await tester.pump(const Duration(seconds: 2));
    await unmountAndClose(tester, db);
  });

  testWidgets('a download holding a slot with no share yet is downloading', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: testApp(const DownloadsPage())),
    );
    final waiting = find.text('Queued');
    await pumpUntil(tester, () => waiting.evaluate().isNotEmpty);

    // Granted on the test's clock, so pumped rather than awaited.
    unawaited(
      DownloadGate.instance.acquire(
        id: 2,
        sourceKey: 'demo',
        maxConcurrent: 1,
        delaySeconds: 0,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(waiting, findsNothing);

    DownloadGate.instance.release('demo');
    await tester.pump();
    expect(waiting, findsOneWidget);
  });
}
