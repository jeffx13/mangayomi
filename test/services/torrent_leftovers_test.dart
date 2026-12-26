import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/torrent_server.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../support/test_db.dart';
import '../support/test_paths.dart';

void main() {
  test('what an ended run left of torrents goes at the next start', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    useTestFolders();
    final db = await openTestDb();
    db.writeTxnSync(() => db.settings.putSync(Settings()));
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    final folder = (await StorageProvider().getBtDirectory())!;
    final left = File('${folder.path}/Show/1.mkv')..createSync(recursive: true);

    await MTorrentServer().sweepLeftovers();

    expect(left.existsSync(), isFalse);
    expect(folder.existsSync(), isTrue);
  });
}
