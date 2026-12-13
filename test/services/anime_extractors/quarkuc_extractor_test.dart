import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/anime_extractors/quarkuc_extractor.dart';

Item _item(String name, String id, {String token = 'tok'}) => Item()
  ..cloudDriveType = CloudDriveType.quark
  ..fileId = id
  ..name = name
  ..size = '0'
  ..shareId = 'share'
  ..shareToken = 'st+/='
  ..shareFileToken = token;

void main() {
  group('__puus refresh', () {
    test('takes __puus even when another cookie comes first', () {
      expect(
        extractPuus(
          'other=1; Path=/, __puus=new; Expires=Wed, 21 Oct 2026 07:28:00 GMT; Secure',
        ),
        '__puus=new',
      );
      expect(extractPuus('other=1; Path=/'), isNull);
    });

    test('replaces or appends only the __puus pair', () {
      expect(
        replacePuus('a=1; __puus=old; b=2', '__puus=new'),
        'a=1; __puus=new; b=2',
      );
      expect(replacePuus('a=1', '__puus=new'), 'a=1; __puus=new');
    });
  });

  group('episode list', () {
    final extractor = QuarkUcExtractor()..cloudDriveType = CloudDriveType.quark;

    test(
      'keeps names with delimiter characters and attaches matching subtitles',
      () async {
        final eps = await extractor.getVodFile(
          [_item(r'C++ $1.mkv', 'v1')],
          [_item(r'C++ $1.srt', 's1', token: 'subtok')],
          '电影',
        );
        expect(eps.single['name'], contains(r'C++ $1'));
        final parts = eps.single['url']!.split('++');
        expect(parts.sublist(0, 2), ['quark', 'v1']);
        expect(Uri.decodeComponent(parts[4]), 'st+/=');
        final sub = parts[5].split('@@@');
        expect(Uri.decodeComponent(sub[0]), r'C++ $1');
        expect(sub.sublist(2), ['s1', 'subtok']);
      },
    );

    test('attaches no subtitle that does not match the episode', () async {
      final eps = await extractor.getVodFile(
        [_item('ep1.mkv', 'v1')],
        [_item('other.srt', 's1')],
        '电影',
      );
      expect(eps.single['url']!.split('++'), hasLength(5));
    });
  });
}
