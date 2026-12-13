import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_rules.dart';

void main() {
  group('takesBackupFavorite', () {
    bool takes({
      bool backup = true,
      bool existing = false,
      int backupAt = 0,
      int existingAt = 0,
      bool isLocal = false,
    }) => takesBackupFavorite(
      backupFavorite: backup,
      existingFavorite: existing,
      backupUpdatedAt: backupAt,
      existingUpdatedAt: existingAt,
      isLocal: isLocal,
    );

    test('a title the user took out stays out of an older backup', () {
      expect(takes(existingAt: 50, backupAt: 10), isFalse);
      expect(takes(existingAt: 50, backupAt: 90), isTrue);
    });

    test('a row nobody touched takes the backup\'s favorite', () {
      expect(takes(), isTrue);
    });

    test('a local title outside the library never joins by a restore', () {
      expect(takes(isLocal: true), isFalse);
      expect(takes(isLocal: true, backupAt: 90, existingAt: 50), isFalse);
    });
  });

  // The stamp that follows a changed row must not put an older read state
  // ahead of progress made elsewhere.
  test('merged highlights bring the read marks of either row along', () {
    final note = BookAnnotation(
      id: 'n1',
      cfi: 'epubcfi(/6/2)',
      created: 1,
      updated: 1,
    );
    final existing = Chapter(mangaId: 1, name: 'One')..updatedAt = 100;
    final incoming = Chapter(mangaId: 1, name: 'One')
      ..updatedAt = 10
      ..isRead = true
      ..position = '{"f":0.9}'
      ..annotations = encodeAnnotations([note]);

    expect(reconcileChapterReadingState(existing, incoming), isTrue);
    expect(existing.annotations, isNot(isEmpty));
    expect(existing.isRead, isTrue);
    expect(existing.position, '{"f":0.9}');
  });

  test('an older row with nothing new changes nothing', () {
    final existing = Chapter(mangaId: 1, name: 'One')..updatedAt = 100;
    final incoming = Chapter(mangaId: 1, name: 'One')
      ..updatedAt = 10
      ..isRead = true;
    expect(reconcileChapterReadingState(existing, incoming), isFalse);
    expect(existing.isRead, isFalse);
  });
}
