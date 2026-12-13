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

  group('share token', () {
    test('a token the drive rejects is fetched again once', () async {
      final extractor = _FakeDrive(rejected: {'old'});
      final videos = [];
      await extractor.getFilesByShareUrl(
        1,
        {'shareId': 'share', 'folderId': '0'},
        videos,
        [],
      );
      expect(extractor.tokensFetched, 2);
      expect(videos.single.name, 'ep1.mkv');
      expect(videos.single.shareToken, 'new');
    });

    test('a token rejected again is not fetched a third time', () async {
      final extractor = _FakeDrive(rejected: {'old', 'new'});
      await expectLater(
        extractor.getFilesByShareUrl(
          1,
          {'shareId': 'share', 'folderId': '0'},
          [],
          [],
        ),
        throwsA(isA<QuarkUcException>()),
      );
      expect(extractor.tokensFetched, 2);
    });
  });
}

class _FakeDrive extends QuarkUcExtractor {
  _FakeDrive({required this.rejected}) {
    cloudDriveType = CloudDriveType.quark;
  }

  final Set<String> rejected;
  int tokensFetched = 0;

  @override
  Future<Map<String, dynamic>> api(
    String url,
    dynamic data,
    String method,
  ) async {
    if (url.startsWith('share/sharepage/token')) {
      return {
        'data': {'stoken': tokensFetched++ == 0 ? 'old' : 'new'},
      };
    }
    final token = Uri.parse(url).queryParameters['stoken'];
    if (rejected.contains(token)) throw QuarkUcException('stoken expired');
    return {
      'data': {
        'list': [
          {
            'fid': 'v1',
            'file': true,
            'obj_category': 'video',
            'size': 10 * 1024 * 1024,
            'file_name': 'ep1.mkv',
          },
        ],
      },
      'metadata': {'_total': 1},
    };
  }
}
