import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/title/audio_length.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Chapter file({int? seconds, int? at, bool read = false}) => Chapter(
    mangaId: 1,
    name: 'File',
    duration: seconds == null ? null : '${seconds * 1000}',
    lastPageRead: at == null ? '' : '${at * 1000}',
    isRead: read,
  );

  test('a title\'s length is that of its files, else how many they are', () {
    expect(
      audioTitleLength(l10n, [file(seconds: 3600), file(seconds: 1230)]),
      '1 h 21 min',
    );
    expect(audioTitleLength(l10n, [file(seconds: 7200)]), '2 h');
    expect(audioTitleLength(l10n, [file(seconds: 20)]), '1 min');
    expect(audioTitleLength(l10n, [file(seconds: 60), file()]), '2 files');
  });

  test('a file says what is left once begun and not finished', () {
    expect(audioFileMeta(l10n, file(seconds: 5400)), ['1 h 30 min']);
    expect(audioFileMeta(l10n, file(seconds: 5400, at: 1800)), [
      '1 h 30 min',
      '1 h left',
    ]);
    expect(audioFileMeta(l10n, file(seconds: 5400, at: 1800, read: true)), [
      '1 h 30 min',
    ]);
    expect(audioFileMeta(l10n, file(at: 1800)), isNull);
  });
}
