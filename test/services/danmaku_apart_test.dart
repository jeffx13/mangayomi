import 'dart:io';

import 'package:flutter_qjs/quickjs/ffi.dart' show runtimeOpaques;
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/utils/log/log.dart';

void main() {
  late Directory dir;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('mangayomi-danmaku-');
    isar = await StorageProvider().initDB(dir.path);
  });

  tearDownAll(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<List<Danmaku>> ask(String body) {
    isar.writeTxnSync(
      () => isar.sources.putSync(
        Source()
          ..id = 1
          ..name = 'Comments'
          ..sourceCodeLanguage = SourceCodeLanguage.javascript
          ..sourceCode =
              'class DefaultExtension extends MProvider {'
              ' async getDanmaku(url) { $body } }',
      ),
    );
    return getIsolateService.get(
      serviceType: 'getDanmaku',
      url: '/ep1',
      source: isar.sources.getSync(1),
    );
  }

  test("a source's comments are read away from the app's own thread", () async {
    // A tracker checked since the app started stays so: one that is marked
    // again shows as signed out until the next start.
    isar.writeTxnSync(
      () => isar.trackPreferences.putSync(
        TrackPreference(syncId: 2, refreshing: false),
      ),
    );

    final answer = ask("return [{time: 1.5, text: url}, 'broken'];");
    expect(runtimeOpaques, isEmpty);

    final comments = await answer;
    expect([for (final d in comments) (d.time, d.text)], [(1.5, '/ep1')]);
    expect(runtimeOpaques, isEmpty);
    expect(
      Logger.logs.map((l) => l.$2),
      contains(contains('1 malformed danmaku entries')),
    );
    // The app's own database is still open.
    expect(isar.sources.countSync(), 1);
    expect(isar.trackPreferences.getSync(2)!.refreshing, false);
  });

  test('a source that fails says why', () async {
    await expectLater(
      ask("throw new Error('site changed');"),
      throwsA(predicate((e) => '$e'.contains('site changed'))),
    );
  });
}
