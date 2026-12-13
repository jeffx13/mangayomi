// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  test('clearing archive pages leaves the rest of the temp folder', () async {
    final temp = Directory.systemTemp.createTempSync('archive-pages-');
    final previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TempPaths(temp.path);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      temp.deleteSync(recursive: true);
    });
    final page = File(p.join(temp.path, 'archive_pages', 'abc', '1.jpg'))
      ..createSync(recursive: true);
    final other = File(p.join(temp.path, 'cacheimage', 'x'))
      ..createSync(recursive: true);

    await clearArchivePages();

    expect(page.existsSync(), isFalse);
    expect(Directory(p.join(temp.path, 'archive_pages')).existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    await clearArchivePages();
  });
}
