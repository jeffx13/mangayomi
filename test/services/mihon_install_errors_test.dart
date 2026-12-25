import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/eval/mihon/install_metadata.dart';

void main() {
  // An install that took the answer would keep the source without them.
  for (final (what, ask) in [
    ('filters', fetchFilterListDalvik),
    ('headers', fetchHeadersDalvik),
    ('preferences', fetchPreferencesDalvik),
  ]) {
    test("a server's error is not taken for a source's $what", () {
      final client = InterceptedClient.build(
        interceptors: [],
        client: MockClient(
          (_) async => http.Response(
            '{"error": "Internal Server Error", "status": 500}',
            500,
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
      final source = Source(
        id: 123,
        name: 'Server',
        itemType: ItemType.manga,
        sourceCode: 'dummy',
        lang: 'fr',
      );
      expect(
        ask(client, source, 'http://127.0.0.1:57467'),
        throwsA(
          predicate(
            (e) =>
                '$e' ==
                'Exception: Server: ${AppLocalizationsEn().extension_server_answered(500)}',
          ),
        ),
      );
    });
  }
}
