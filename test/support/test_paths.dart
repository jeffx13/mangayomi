import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// A folder for the test's files, which goes with it.
Directory testFolder() {
  final folder = Directory.systemTemp.createTempSync('tabiyomi-test-');
  addTearDown(() {
    try {
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows keeps a picture's file while its decoder still holds it.
    }
  });
  return folder;
}

/// Has the app keep its files in a [testFolder], which it returns: the
/// documents in it, and `support`, `cache` and `tmp` below it.
Directory useTestFolders() {
  final root = testFolder();
  final before = PathProviderPlatform.instance;
  PathProviderPlatform.instance = _TestPaths(root.path);
  addTearDown(() => PathProviderPlatform.instance = before);
  return root;
}

class _TestPaths extends PathProviderPlatform {
  _TestPaths(this.root);

  final String root;

  Future<String> _folder(String name) async =>
      (Directory(p.join(root, name))..createSync(recursive: true)).path;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
  @override
  Future<String?> getApplicationSupportPath() => _folder('support');
  @override
  Future<String?> getApplicationCachePath() => _folder('cache');
  @override
  Future<String?> getTemporaryPath() => _folder('tmp');
}
