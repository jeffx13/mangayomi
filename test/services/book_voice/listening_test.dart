import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/book_voice/heard_text.dart';
import 'package:mangayomi/services/book_voice/listening.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:path/path.dart' as p;

import '../../support/test_db.dart';
import '../../support/titles.dart';

String _word(int sentence, int word) =>
    '${String.fromCharCode(97 + sentence ~/ 20)}'
    '${String.fromCharCode(97 + sentence % 20)}'
    '${String.fromCharCode(97 + word)}x';

/// Forty sentences, five seconds each, of words no other one has.
final _book = [
  for (var i = 0; i < 40; i++)
    (text: [for (var w = 0; w < 6; w++) _word(i, w)].join(' '), paragraph: 0),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a book is listened to once, from where one is, and keeps what was '
      'heard when stopped; a file iCloud holds comes in its turn', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final db = await openTestDb();
    final folder = Directory.systemTemp.createTempSync('listening');
    addTearDown(() => folder.deleteSync(recursive: true));
    BookVoice.instance.directory = folder;
    addTearDown(() => BookVoice.instance.directory = null);
    final sound = File(p.join(folder.path, 'book.m4b'))..writeAsStringSync('');

    final manga = testManga(
      id: 1,
      itemType: ItemType.anime,
      source: 'local',
      isLocalArchive: true,
    );
    Chapter of(int id, String path, String duration) => Chapter(
      id: id,
      mangaId: 1,
      name: p.basename(path),
      url: path,
      archivePath: path,
      duration: duration,
    )..manga.value = manga;
    final file = of(1, sound.path, '200000');
    final held = of(2, p.join(folder.path, 'held.m4b'), '50000');
    LocalDirectoryAccess.notDownloaded.add(
      await resolveLocalArchivePath(held.archivePath!),
    );
    addTearDown(LocalDirectoryAccess.notDownloaded.clear);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (final each in [file, held]) {
        db.chapters.putSync(each);
        each.manga.saveSync();
      }
    });
    BookVoice.instance.keepMarks({
      file: const [('One', 0), ('Two', 100000)],
    });

    final asked = <(double, double)>[];
    var hold = Completer<void>();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(HeardText.channel, (call) async {
      if (call.method == 'languages') return ['en-US'];
      if (call.method == 'stop') {
        if (!hold.isCompleted) {
          hold.completeError(PlatformException(code: 'stopped'));
        }
        return null;
      }
      if (call.method != 'hear') return null;
      final from = call.arguments['from'] as double;
      final to = call.arguments['to'] as double;
      asked.add((from, to));
      if (asked.length == 1) File(held.archivePath!).writeAsStringSync('');
      // The third stretch is held until it is stopped.
      if (asked.length == 3) await hold.future;
      await messenger.handlePlatformMessage(
        HeardText.channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('heard', {
            'path': call.arguments['path'],
            'pieces': [
              for (var i = from ~/ 5; i < to ~/ 5; i++)
                for (var w = 0; w < 6; w++)
                  {
                    'text': _word(i, w),
                    'from': i * 5 + w * 0.7,
                    'to': i * 5 + w * 0.7 + 0.5,
                  },
            ],
          }),
        ),
        (_) {},
      );
      return to;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(HeardText.channel, null),
    );

    BookVoice.instance.keepBook(1, (
      name: 'The book',
      language: 'en-US',
      sentences: _book,
    ));
    final listening = BookListening.instance;
    // From the second chapter, where one is.
    final run = listening.start(file, place: const Duration(seconds: 150));
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 500 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(done(), isTrue);
    }

    await until(() => asked.length == 3);
    expect(asked, [(100.0, 200.0), (0.0, 50.0), (0.0, 100.0)]);
    expect(BookVoice.instance.text(held).text!.sentences, hasLength(10));
    var text = BookVoice.instance.text(file).text!;
    expect(text.source, 'The book');
    expect(text.sentences.first.text, _book[20].text);
    expect(text.sentences.first.start, 100000);
    expect(BookVoice.instance.listened(1), 0.6);

    listening.stop();
    await run;
    expect(listening.title, isNull);
    expect(listening.fault(1), isNull);
    expect(BookVoice.instance.stopped(1), isTrue);

    // Read anew, as after a restart: only what was not heard is asked for.
    BookVoice.instance.directory = folder;
    hold = Completer<void>();
    await listening.start(file);
    expect(asked.skip(3), [(0.0, 100.0)]);
    text = BookVoice.instance.text(file).text!;
    expect(text.sentences, hasLength(40));
    expect(text.sentences[7].start, 35000);
    expect(BookVoice.instance.listened(1), 1);
    expect(File(p.join(folder.path, '1.words.json')).readAsStringSync(), '{}');

    // Renamed in Files, the file keeps its text and what was heard of it.
    final renamed = of(1, p.join(folder.path, 'renamed.m4b'), '200000');
    BookVoice.instance.moved(1, file.archivePath!, renamed.archivePath!);
    BookVoice.instance.directory = folder;
    expect(BookVoice.instance.text(renamed).text!.sentences, hasLength(40));
    expect(BookVoice.instance.spans(renamed), [(0, 200000)]);

    // Another book in its place takes the texts made of this one along.
    BookVoice.instance.keepBook(1, null);
    expect(BookVoice.instance.text(file).text, isNull);
    expect(BookVoice.instance.listened(1), 0);
  });

  test('the language listened in is the book\'s, in the nearest the device '
      'has', () {
    const has = ['en-GB', 'en-US', 'zh-CN', 'zh-TW', 'fr-CA'];
    expect(listeningLanguage(has, 'en'), 'en-US');
    expect(listeningLanguage(has, 'en-GB'), 'en-GB');
    expect(listeningLanguage(has, 'zh'), 'zh-CN');
    expect(listeningLanguage(has, 'zh', traditional: true), 'zh-TW');
    expect(listeningLanguage(has, 'fr'), 'fr-CA');
    expect(listeningLanguage(has, 'de'), isNull);
  });
}
