import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('local_resolver_test');
  });

  tearDown(() => temp.delete(recursive: true));

  test('normalizePath uses single forward slashes', () {
    expect(normalizePath(r'a\b//c\\d'), 'a/b/c/d');
  });

  test(
    'a folder that exists resolves to itself, non-ASCII names included',
    () async {
      final dir = await Directory(p.join(temp.path, '漫画 ライブラリ')).create();
      final resolved = await resolveLocalDirectoryPath(
        dir.path,
        logContext: 'test',
      );
      expect(resolved.path, dir.path);
      expect(resolved.probe.exists, isTrue);
    },
  );

  test('a missing folder is reported missing, with its parent found', () async {
    final missing = p.join(temp.path, 'moved');
    final resolved = await resolveLocalDirectoryPath(
      missing,
      logContext: 'test',
    );
    expect(resolved.probe.exists, isFalse);
    expect(resolved.probe.parentExists, isTrue);
  });

  test(
    'a listing that throws is reported, and an empty folder is not',
    () async {
      final errors = <Object>[];
      final empty = await listLocalDirectory(
        temp,
        logContext: 'test',
        onError: errors.add,
      );
      expect(empty, isEmpty);
      expect(errors, isEmpty);

      final gone = await listLocalDirectory(
        Directory(p.join(temp.path, 'gone')),
        logContext: 'test',
        onError: errors.add,
      );
      expect(gone, isEmpty);
      expect(errors, hasLength(1));
    },
  );
}
