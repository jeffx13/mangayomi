import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/library_cleanup_rows.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

void main() {
  late Directory directory;
  const paths = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() async {
    directory = testFolder();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, (_) async => directory.path);
    await openTestDb();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, null);
  });

  testWidgets('clearing the local library takes the copies of what it '
      'forgets', (tester) async {
    // An import is forgotten; a folder's title keeps its record, and with it
    // the volumes added to it.
    Manga title(int id, String source) => Manga(
      id: id,
      source: source,
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: '',
      link: 'Books/$id',
      name: 'Title $id',
      status: Status.unknown,
      description: '',
      sourceId: null,
      isLocalArchive: true,
      favorite: true,
    );
    isar.writeTxnSync(
      () => isar.mangas.putAllSync([title(1, 'archive'), title(2, 'local')]),
    );
    final base = Platform.isIOS ? directory.path : '${directory.path}/Tabiyomi';
    File copy(int id) => File('$base/imports/$id/volume.cbz');
    for (final id in [1, 2]) {
      copy(id).createSync(recursive: true);
    }

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: LibraryCleanupRows()),
        ),
      ),
    );
    await tester.tap(find.text('Clear local library'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Remove'));
      for (var i = 0; i < 100 && copy(1).existsSync(); i++) {
        await tester.pump(const Duration(milliseconds: 20));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    BotToast.cleanAll();
    await tester.pumpAndSettle();

    expect(isar.mangas.where().idProperty().findAllSync(), [2]);
    expect(copy(1).existsSync(), isFalse);
    expect(copy(2).existsSync(), isTrue);
  });
}
