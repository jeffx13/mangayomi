import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/audio_tags.dart';
import 'package:path/path.dart' as p;

import 'audio_files.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('audio_tags'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<AudioTags> read(
    String name,
    List<int> bytes, {
    bool picture = true,
  }) async {
    final file = File(p.join(dir.path, name))..writeAsBytesSync(bytes);
    return readAudioTags(file, picture: picture);
  }

  test('reads an m4b whose moov follows the sound', () async {
    final tags = await read(
      'a.m4b',
      m4a(
        title: 'Chapter one',
        album: '潮の音',
        artist: 'A Narrator',
        albumArtist: 'An Author',
        description: 'Short',
        longDescription: 'The whole of it',
        track: 3,
        disc: 2,
        cover: [0xff, 0xd8, 0xff, 1, 2, 3],
        seconds: 3600,
        utf16: {'\u00a9alb'},
        sound: 1 << 20,
      ),
    );

    expect(tags.title, 'Chapter one');
    expect(tags.album, '潮の音');
    expect(tags.artist, 'A Narrator');
    expect(tags.albumArtist, 'An Author');
    expect(tags.description, 'The whole of it');
    expect(tags.track, 3);
    expect(tags.disc, 2);
    expect(tags.picture, [0xff, 0xd8, 0xff, 1, 2, 3]);
    expect(tags.duration, const Duration(hours: 1));
  });

  test('reads a 64-bit size and a QuickTime meta', () async {
    final tags = await read(
      'a.m4a',
      m4a(title: 'Old', quickTime: true, longSize: true),
    );

    expect(tags.title, 'Old');
  });

  test('leaves the picture where it is when not asked for', () async {
    final tags = await read(
      'a.m4a',
      m4a(title: 'A', cover: [1, 2, 3]),
      picture: false,
    );

    expect(tags.title, 'A');
    expect(tags.picture, isNull);
  });

  test('reads ID3v2.3 in UTF-16 with a cover and a comment', () async {
    final tags = await read('a.mp3', [
      ...id3([
        frame('TIT2', utf16Text('第一章')),
        frame('TALB', utf16Text('潮の音', bigEndian: true)),
        frame('TPE1', latinText('An Author')),
        frame('TRCK', latinText('4/12')),
        frame('TPOS', latinText('1/2')),
        frame('COMM', comment('iTunNORM', ' 000')),
        frame('COMM', comment('', 'About it')),
        frame('APIC', apic(4, [9, 9])),
        frame('APIC', apic(3, [0xff, 0xd8, 7])),
      ]),
      ...mp3Frames(seconds: 2),
    ]);

    expect(tags.title, '第一章');
    expect(tags.album, '潮の音');
    expect(tags.artist, 'An Author');
    expect(tags.track, 4);
    expect(tags.disc, 1);
    expect(tags.description, 'About it');
    expect(tags.picture, [0xff, 0xd8, 7]);
  });

  test('reads ID3v2.4 and 2.2, and UTF-8 that calls itself Latin-1', () async {
    final four = await read(
      'four.mp3',
      id3([
        frame('TIT2', [3, ...utf8.encode('é' * 100), 0], version: 4),
        frame('TALB', [0, ...utf8.encode('Été')], version: 4),
      ], version: 4),
    );
    final two = await read(
      'two.mp3',
      id3([
        frame('TT2', latinText('Old'), version: 2),
        frame('TRK', latinText('7'), version: 2),
      ], version: 2),
    );

    expect(four.title, 'é' * 100);
    expect(four.album, 'Été');
    expect(two.title, 'Old');
    expect(two.track, 7);
  });

  test('undoes unsynchronisation', () async {
    final frames = frame('APIC', apic(3, [0xff, 0xe0, 1]));
    // A zero goes after every 0xFF in the tag as it is stored.
    final stored = [
      for (final byte in frames) ...[byte, if (byte == 0xff) 0],
    ];
    final tags = await read('a.mp3', id3([stored], flags: 0x80));

    expect(tags.picture, [0xff, 0xe0, 1]);
  });

  test('times an mp3 by its frame count, else by its bitrate', () async {
    final constant = await read('cbr.mp3', mp3Frames(seconds: 10));
    final variable = await read('vbr.mp3', mp3Frames(xingFrames: 3828));

    expect(constant.duration!.inSeconds, 10);
    expect(variable.duration!.inSeconds, 99);
  });

  test('a broken file gives what could be read', () async {
    final whole = m4a(title: 'Kept', album: 'Lost', seconds: 5);
    final cut = await read('cut.m4a', whole.sublist(0, whole.length - 6));
    expect(cut.title, 'Kept');
    expect(cut.album, isNull);

    final huge = BytesBuilder()
      ..add(box('ftyp', ascii.encode('M4A ')))
      ..add([0, 0, 0, 1, ...ascii.encode('moov')])
      ..add([0x7f, ...List.filled(7, 0xff)])
      ..add([0, 0, 0, 3, 1, 2, 3, 4]);
    expect((await read('huge.m4a', huge.takeBytes())).title, isNull);

    final noise = [for (var i = 0; i < 4096; i++) (i * 37 + 11) % 256];
    for (final (name, bytes) in [
      ('noise.mp3', noise),
      ('noise.m4b', [0, 0, 0, 8, ...ascii.encode('ftyp'), ...noise]),
      ('tag.mp3', [...ascii.encode('ID3'), 3, 0, 0x40, 0, 0, 0x7f, 0x7f, 1]),
      (
        'frame.mp3',
        id3([
          ascii.encode('TIT2'),
          [0xff, 0xff, 0xff, 0xff, 0, 0],
        ]),
      ),
      ('empty.mp3', <int>[]),
    ]) {
      await expectLater(read(name, bytes), completes, reason: name);
    }
  });

  test('reads the chapters inside a file', () async {
    List<int> u32(int v) => [
      v >> 24 & 255,
      v >> 16 & 255,
      v >> 8 & 255,
      v & 255,
    ];
    // Nero's list, with times in units of 100 ns.
    final listed = await read('a.m4b', [
      ...box('ftyp', ascii.encode('M4A ')),
      ...box(
        'moov',
        box(
          'udta',
          box('chpl', [
            1,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            2,
            ...u32(0),
            ...u32(0),
            3,
            ...ascii.encode('One'),
            ...u32(0),
            ...u32(600000000),
            3,
            ...ascii.encode('Two'),
          ]),
        ),
      ),
    ]);
    expect(listed.chapters, [('One', 0), ('Two', 60000)]);

    // Apple's: a track of text the sound's track names, one sample each.
    final samples = [
      ...[0, 5],
      ...ascii.encode('First'),
      ...[0, 6],
      ...ascii.encode('Second'),
    ];
    final start = box('ftyp', ascii.encode('M4A ')).length + 8;
    List<int> trak(int id, List<int> more) => box('trak', [
      ...box('tkhd', [
        ...List.filled(12, 0),
        ...u32(id),
        ...List.filled(68, 0),
      ]),
      ...more,
    ]);
    final tracked = await read('b.m4b', [
      ...box('ftyp', ascii.encode('M4A ')),
      ...box('mdat', samples),
      ...box('moov', [
        ...trak(1, box('tref', box('chap', u32(2)))),
        ...trak(
          2,
          box('mdia', [
            ...box('mdhd', [
              ...List.filled(12, 0),
              ...u32(1000),
              ...List.filled(8, 0),
            ]),
            ...box(
              'minf',
              box('stbl', [
                ...box('stts', [
                  ...u32(0),
                  ...u32(1),
                  ...u32(2),
                  ...u32(90000),
                ]),
                ...box('stsz', [
                  ...u32(0),
                  ...u32(0),
                  ...u32(2),
                  ...u32(7),
                  ...u32(8),
                ]),
                ...box('stsc', [
                  ...u32(0),
                  ...u32(1),
                  ...u32(1),
                  ...u32(2),
                  ...u32(1),
                ]),
                ...box('stco', [...u32(0), ...u32(1), ...u32(start)]),
              ]),
            ),
          ]),
        ),
      ]),
    ]);
    expect(tracked.chapters, [('First', 0), ('Second', 90000)]);

    List<int> chapter(String id, int at, String title) => frame('CHAP', [
      ...ascii.encode(id),
      0,
      ...u32(at),
      ...u32(at + 1),
      ...u32(0),
      ...u32(0),
      ...frame('TIT2', latinText(title)),
    ]);
    final tagged = await read(
      'c.mp3',
      id3([chapter('b', 5000, 'Later'), chapter('a', 0, 'Sooner')]),
    );
    expect(tagged.chapters, [('Sooner', 0), ('Later', 5000)]);
  });
}
