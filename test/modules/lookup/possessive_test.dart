import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';

import 'dictionary_fixtures.dart';

void main() {
  test(
    'a possessive with no entry of its own shows its word, as such',
    () async {
      final asked = <String>[];
      // The shared client is read first, inside the zone, so it is the fake.
      final client = http.runWithClient(
        () => lookupClient,
        () => MockClient((r) async {
          final q = r.url.queryParameters['q']!;
          asked.add(q);
          const known = {"it's", "o'clock", 'king'};
          return http.Response(
            jsonEncode(
              known.contains(q)
                  ? {
                      'ec': ec(['n. 国王']),
                    }
                  : {},
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      addTearDown(client.close);
      final o = BookReaderOptions()..dictionary = 'youdao';
      final king = await lookUpEntry('king’s', 'en', o);
      expect(asked, ["king's", 'king']);
      expect((king?.word, king?.base, king?.form), ('king’s', 'king', 'o'));
      // Entries of their own are shown as they are.
      asked.clear();
      for (final w in ["it's", "o'clock"]) {
        final e = await lookUpEntry(w, 'en', o);
        expect((e?.word, e?.base), (w, null));
      }
      expect(asked, ["it's", "o'clock"]);
    },
  );
}
