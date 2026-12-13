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
  late Directory temp;
  setUp(() {
    temp = Directory.systemTemp.createTempSync('archive-pages-');
    final previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TempPaths(temp.path);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      temp.deleteSync(recursive: true);
    });
  });

  File file(String path) =>
      File(p.join(temp.path, path))..createSync(recursive: true);

  test("the last run's pages go, and nothing else in temp", () async {
    final last = file('archive_pages/live/abc/1.jpg');
    final older = file('archive_pages/xyz/2.jpg'); // an earlier layout
    final other = file('cacheimage/x');

    await setAsideArchivePages();
    await clearArchivePages();

    expect(last.existsSync(), isFalse);
    expect(older.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    await clearArchivePages();
  });

  test('pages unpacked after launch survive the clearing', () async {
    file('archive_pages/live/abc/1.jpg');
    await setAsideArchivePages();
    // A book opened from Files while the clearing runs.
    final opened = file('archive_pages/live/def/1.jpg');

    await clearArchivePages();

    expect(opened.existsSync(), isTrue);
  });
}
