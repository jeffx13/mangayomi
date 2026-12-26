import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_reload.dart';
import 'package:mangayomi/modules/manga_reader/words/bubble_words.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';

import '../../support/test_paths.dart';

void main() {
  test('a point of the view and one of the picture name the same spot, '
      'however the page lies', () {
    for (final rotation in [0, 90, 180, 270]) {
      // A right half of a split page, zoomed and moved.
      final view = PictureView(
        drawn: const Rect.fromLTWH(-50, 30, 600, 900),
        region: rotation % 180 == 0
            ? const Rect.fromLTWH(1000, 0, 200, 300)
            : const Rect.fromLTWH(1000, 0, 300, 200),
        rotation: rotation,
      );
      const area = Rect.fromLTWH(1020, 40, 10, 20);
      final shown = view.toView(area);
      final back = view.toPicture(shown.center);
      expect(back.dx, closeTo(area.center.dx, 0.01), reason: '$rotation');
      expect(back.dy, closeTo(area.center.dy, 0.01), reason: '$rotation');
      expect(view.scale, 3);
    }
  });

  test('a page fitted into a box stands where the picture shows it', () {
    final view = PictureView.fitted(
      BoxFit.contain,
      box: const Size(400, 400),
      region: const Rect.fromLTWH(0, 0, 100, 200),
    );
    expect(view.drawn, const Rect.fromLTWH(100, 0, 200, 400));
  });

  test('a word is found by the spaces, or by who knows the language', () async {
    Future<String?> segment(String text, int at) async => '約束';
    Future<String?> none(String text, int at) async => null;
    Future<String> word(
      String text,
      int at,
      Future<String?> Function(String, int) by,
    ) async {
      final (start, end) = (await wordIn(text, at, segment: by))!;
      return text.substring(start, end);
    }

    expect(await word("I don't know.", 4, none), "don't");
    // A finger on the space or the stop takes the word beside it.
    expect(await word('Wait, here', 4, none), 'Wait');
    expect(await word('約束だから', 1, segment), '約束');
    expect(await word('約束だから', 1, none), '束');
    expect(await wordIn('…', 0, segment: none), isNull);
  });

  test('lettering in capitals reads as written text, and keeps its length', () {
    const shouted = 'WAIT. I\'LL GO, AS I SAID!';
    expect(asWritten(shouted), 'Wait. I\'ll go, as I said!');
    expect(asWritten(shouted).length, shouted.length);
    expect(asWritten('Only THIS is loud'), 'Only THIS is loud');
  });

  test('a translation takes its bubble\'s color and the room inside it', () {
    // A gray bubble of 60 by 40 on black, its letters in the middle.
    const width = 100, height = 80;
    final rgba = Uint8List(width * height * 4);
    void fill(Rect area, int shade) {
      for (var y = area.top.toInt(); y < area.bottom; y++) {
        for (var x = area.left.toInt(); x < area.right; x++) {
          rgba.fillRange((y * width + x) * 4, (y * width + x) * 4 + 3, shade);
        }
      }
    }

    const bubble = Rect.fromLTWH(20, 20, 60, 40);
    const letters = Rect.fromLTWH(38, 34, 24, 12);
    fill(bubble, 200);
    fill(letters, 0);
    final (:ground, :room) = groundOf(rgba, width, height, letters);
    expect((ground.r * 255).round(), 200);
    expect(room.width, greaterThan(letters.width + 8));
    expect(bubble.expandToInclude(room), bubble);
  });

  test('a page loaded again takes its place in the download\'s archive', () {
    final path = '${testFolder().path}/chapter.cbz';
    final zip = ZipFileEncoder()..create(path);
    for (final (name, byte) in [('002.jpg', 2), ('001.jpg', 1)]) {
      zip.addArchiveFile(ArchiveFile.noCompress(name, 1, [byte]));
    }
    zip.addArchiveFile(ArchiveFile.noCompress('ComicInfo.xml', 1, [9]));
    zip.closeSync();

    replaceInArchive((path, 1, Uint8List.fromList([7])));

    final files = ZipDecoder().decodeBytes(File(path).readAsBytesSync()).files;
    expect(
      {for (final file in files) file.name: file.content.single},
      {'002.jpg': 7, '001.jpg': 1, 'ComicInfo.xml': 9},
    );
  });

  test('the page replaced in an archive is the one the reader counts', () {
    final folder = Directory.systemTemp.createTempSync('reload');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/chapter.cbz';
    final zip = ZipFileEncoder()..create(path);
    zip.addArchiveFile(ArchiveFile.noCompress('10.jpg', 1, [1]));
    zip.addArchiveFile(ArchiveFile.noCompress('2.jpeg', 1, [2]));
    zip.closeSync();

    replaceInArchive((path, 0, Uint8List.fromList([7])));

    final files = ZipDecoder().decodeBytes(File(path).readAsBytesSync()).files;
    expect(
      {for (final file in files) file.name: file.content.single},
      {'10.jpg': 1, '2.jpeg': 7},
    );
  });
}
