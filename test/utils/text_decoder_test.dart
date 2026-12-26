import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/text_decoder.dart';

/// "第一章 起风\n　　他走了。" as GB18030, and its traditional form as Big5.
const _gb = [
  0xb5, 0xda, 0xd2, 0xbb, 0xd5, 0xc2, 0x20, 0xc6, 0xf0, 0xb7, 0xe7, 0x0a, //
  0xa1, 0xa1, 0xa1, 0xa1, 0xcb, 0xfb, 0xd7, 0xdf, 0xc1, 0xcb, 0xa1, 0xa3,
];
const _big5 = [0xa7, 0x41, 0xad, 0xcc, 0xa8, 0xd3, 0xa4, 0x46, 0xa1, 0x43];
const _sjis = [
  0x82, 0xb1, 0x82, 0xea, 0x82, 0xcd, 0x96, 0x7b, 0x82, 0xc5, 0x82, 0xb7, //
];

void main() {
  test('text is read in the encoding it was written in', () {
    Uint8List bytes(List<int> b) => Uint8List.fromList(b);
    expect(decodeText(bytes(_gb)), '第一章 起风\n　　他走了。');
    expect(decodeText(bytes(_big5)), '你們來了。');
    expect(decodeText(bytes(_sjis)), 'これは本です');
    expect(decodeText(bytes(utf8.encode('\ufeffcafé'))), 'café');
    expect(decodeText(bytes([0xff, 0xfe, 0x60, 0x4f])), '你');
    // Four bytes, and four beyond the first plane.
    expect(
      decodeText(
        bytes([..._gb, 0x81, 0x39, 0xef, 0x30, 0x95, 0x32, 0x82, 0x36]),
      ),
      endsWith('\u3401𠀀'),
    );
  });

  test('a stray zero byte does not make a text UTF-16', () {
    final text = [for (var i = 0; i < 100; i++) ..._gb, 0, 0x0a];
    expect(decodeText(Uint8List.fromList(text)), startsWith('第一章 起风'));
    // Without its mark, UTF-16 is still told by where its zeros are.
    final utf16 = [0x2c, 0x7b, 0x0a, 0x00, 0x60, 0x4f];
    expect(decodeText(Uint8List.fromList(utf16)), '第\n你');
  });

  test('a line of a subtitle is enough to tell', () {
    String said(String bytes) => decodeText(base64.decode(bytes));
    expect(
      said('ztLDx7XEyrG85LW9wcujrMTjzqrKssO0u7nU2tXiwO+jvw=='),
      '我们的时间到了，你为什么还在这里？',
    );
    expect(
      said('p9qtzKq6rsm2oajspEahQadBrLCksLvywdmmYrNvuMyhSA=='),
      '我們的時間到了，你為什麼還在這裡？',
    );
    expect(
      said('grGC6oLNg2WDWINngsyOmpaLgsWCt4FCgqCC6IKqgsaCpIFC'),
      'これはテストの字幕です。ありがとう。',
    );
  });

  test('what is neither is read as Windows-1252', () {
    expect(decodeText([0x63, 0x61, 0x66, 0xE9]), 'café');
    // «L’été déjà là» …
    final french = [
      for (var i = 0; i < 30; i++) ...[
        ...'L'.codeUnits, 0x92, 0xE9, ...'t'.codeUnits, 0xE9, 0x20, //
        ...'d'.codeUnits, 0xE9, ...'j'.codeUnits, 0xE0, 0x20, 0x85, 0x0a,
      ],
    ];
    expect(decodeText(french), startsWith('L’été déjà …\n'));
  });

  test('a bad byte in a UTF-8 text does not make it another one', () {
    final text = [...utf8.encode('这是一段中文，还有很多字。'), 0xFF, 0x0a];
    expect(decodeText(text), startsWith('这是一段中文'));
    // The sample's end falls inside a character.
    final long = utf8.encode('a${'字' * 30000}');
    expect(decodeText(long), 'a${'字' * 30000}');
  });
}
