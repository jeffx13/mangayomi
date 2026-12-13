import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/http/m_client.dart';

MCookie cookie(String host) => MCookie()
  ..host = host
  ..cookie = 'a=1';

void main() {
  Set<String> sentTo(String url, List<String> hosts) => {
    for (final h in hosts)
      if (MClient.getCookiesPref(url, cookiesList: [cookie(h)]).isNotEmpty) h,
  };

  test('a cookie goes to its host and its subdomains, not look-alikes', () {
    final hosts = ['example.com', 'www.example.com', 'a.com', ''];
    expect(sentTo('https://example.com/x', hosts), {
      'example.com',
      'www.example.com',
    });
    expect(sentTo('https://notexample.com/', hosts), isEmpty);
    expect(sentTo('https://example.com.evil.net/', hosts), isEmpty);
    expect(sentTo('https://banana.com/', hosts), isEmpty);
    expect(sentTo('https://img.example.com/', hosts), {'example.com'});
  });

  test('clearing a host keeps look-alike hosts cookies', () {
    final kept = MClient.removeCookiesForHost([
      cookie('a.com'),
      cookie('banana.com'),
      cookie('www.a.com'),
    ], 'a.com');
    expect(kept.map((c) => c.host), ['banana.com']);
  });
}
