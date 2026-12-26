import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/iqiyi_index.dart';
import 'package:mangayomi/services/http/service_net.dart';

void main() {
  test('one answer names the shows of three sites', () async {
    Map row(int id, String title, String page, String play) => {
      'template': 101,
      'albumInfo': {
        'qipuId': id,
        'title': title,
        'channel': '电视剧,2',
        'pageUrl': page,
        'playUrl': play,
        'year': {'value': '2025'},
        'videos': [
          {'qipuId': id + 1, 'number': '1', 'duration': 2700000},
        ],
      },
    };
    var asked = 0;
    final index = IqiyiIndex(
      ServiceNet(
        client: MockClient((_) async {
          asked++;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'code': 0,
                'data': {
                  'templates': [
                    row(
                      10,
                      '国色芳华',
                      'https://www.mgtv.com/h/615428.html',
                      'qips://third_play_url=https://www.mgtv.com/b/615428/1.html',
                    ),
                    row(
                      20,
                      '庆余年',
                      'https://www.iqiyi.com/common/redirect.html?url=https%3A'
                          '%2F%2Fv.qq.com%2Fx%2Fcover%2Frjae621myqca41h%2Fa.html',
                      '',
                    ),
                    // A title with a bare percent sign stands in the address.
                    row(
                      30,
                      '狂飙',
                      'https://www.iqiyi.com/v_1.html',
                      'qips://tvid=31;third_name=100%好看;',
                    ),
                  ],
                },
              }),
            ),
            200,
          );
        }),
      ),
    );
    Future<List<(String, String, int?)>> of(DanmakuSite site) async => [
      for (final show in await index.find('剧', site))
        (show.id, show.title, show.listed?.length),
    ];
    expect(await of(DanmakuSite.mango), [('615428', '国色芳华', null)]);
    expect(await of(DanmakuSite.tencent), [('rjae621myqca41h', '庆余年', null)]);
    expect(await of(DanmakuSite.iqiyi), [('30', '狂飙', 1)]);
    expect(asked, 1);
  });
}
