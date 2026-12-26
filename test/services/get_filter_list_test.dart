import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/get_filter_list.dart';

import '../support/test_db.dart';

void main() {
  test('a Mihon source gives the genres it has fetched since', () async {
    await openTestDb();
    HttpOverrides.global = null;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      request.response
        ..write(
          jsonEncode([
            {
              'name': 'Genres',
              'values': ['Action'],
              'state': 0,
            },
          ]),
        )
        ..close();
    });
    final source = Source(id: 1, name: 'Mihon', sourceCode: 'apk')
      ..sourceCodeLanguage = SourceCodeLanguage.mihon;
    await sourceRepository.save(source);
    final at = 'http://127.0.0.1:${server.port}';

    expect(getFilterList(source: source), isEmpty);
    expect(await refreshFilterList(source, at), isTrue);
    expect(getFilterList(source: source), hasLength(1));
    expect(getFilterList(source: sourceRepository.getById(1)!), hasLength(1));
    expect(await refreshFilterList(source, at), isFalse);
  });
}
