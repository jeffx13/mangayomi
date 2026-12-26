// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationCachePath() async => path;
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAI0lEQVR4nGP8//8/AymAiSTV'
  'DKMaiANMRKqDg1ENxACSQwkAVW0DHeN02ZEAAAAASUVORK5CYII=',
);

typedef _Answer = http.StreamedResponse Function();

/// Answered at once: nothing here waits for a pause the server did not ask for.
_Answer _status(int status) =>
    () => http.StreamedResponse(
      const Stream.empty(),
      status,
      headers: const {'retry-after': '0'},
    );

_Answer _body(List<int> bytes, {int? length}) =>
    () => http.StreamedResponse(
      Stream.value(bytes),
      200,
      contentLength: length ?? bytes.length,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late PathProviderPlatform previousPaths;
  final originalClient = MClient.createRhttpClient;
  final answers = <_Answer>[];
  var requests = 0;
  var sent = <String, String>{};
  var url = '';
  var pages = 0;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('page-loading-');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    requests = 0;
    answers.clear();
    url = 'https://images.test/${pages++}.png';
    MClient.createRhttpClient = (_) => MockClient.streaming((request, _) async {
      sent = request.headers;
      final answer = answers[requests.clamp(0, answers.length - 1)];
      requests++;
      return answer();
    });
    MClient.rhttpPool.clear();
  });

  tearDown(() {
    MClient.createRhttpClient = originalClient;
    MClient.rhttpPool.clear();
    PathProviderPlatform.instance = previousPaths;
    directory.deleteSync(recursive: true);
  });

  CustomExtendedNetworkImageProvider page() =>
      CustomExtendedNetworkImageProvider(
        url,
        isPage: true,
        imageCacheFolderName: 'pages',
        showCloudFlareError: false,
      );

  /// Loads the page as a view does, returning what it failed with.
  Future<Object?> show() {
    final done = Completer<Object?>();
    final stream = page().resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        info.dispose();
        done.complete(null);
        stream.removeListener(listener);
      },
      onError: (error, _) {
        done.complete(error);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return done.future;
  }

  Matcher failedAs(PageFailure reason, int? status) => isA<PageLoadError>()
      .having((e) => e.reason, 'reason', reason)
      .having((e) => e.status, 'status', status);

  test('a failed page is asked for again the next time it is shown', () async {
    answers.addAll([_status(404), _body(_png)]);

    expect(await show(), failedAs(PageFailure.notFound, 404));
    expect(requests, 1, reason: 'a missing page is not tried again by itself');

    expect(await show(), isNull);
    expect(requests, 2);
  });

  test('what may pass is tried again until the page comes', () async {
    answers.addAll([
      _status(429),
      _body(_png.sublist(0, 20), length: _png.length),
      _status(500),
      _body(utf8.encode('<html>Just a moment</html>')),
      _body(_png),
    ]);

    expect(await show(), isNull);
    expect(requests, 5);
    expect(
      await CustomExtendedNetworkImageProvider.findCachedFile(url, 'pages'),
      isNotNull,
    );
  });

  test('a picture without its end is asked for again, and shown where the '
      'server has no more', () async {
    final half = _png.sublist(0, 40);
    answers.addAll([_body(half), _body(_png)]);
    expect(await page().getNetworkImageData(), _png);
    expect(requests, 2);

    url = 'https://images.test/${pages++}.png';
    requests = 0;
    answers
      ..clear()
      ..add(_body(half));
    expect(await page().getNetworkImageData(), half);
    expect(requests, 2);
  });

  test('a server that stays busy is given up on, and said to be', () async {
    answers.add(_status(502));

    expect(await show(), failedAs(PageFailure.busy, 502));
    expect(requests, 6);
  });

  test("a source's own user agent is sent as it is", () async {
    answers.add(_body(_png));

    await CustomExtendedNetworkImageProvider(
      url,
      isPage: true,
      imageCacheFolderName: 'pages',
      showCloudFlareError: false,
      headers: const {'User-Agent': 'Aidoku'},
    ).getNetworkImageData();

    expect(sent['User-Agent'], 'Aidoku');
  });

  test('a prefetch hears why a page did not come', () async {
    answers.add(_status(410));

    await expectLater(
      page().getNetworkImageData(),
      throwsA(failedAs(PageFailure.notFound, 410)),
    );
    expect(requests, 1);
  });

  test('retrying keeps a whole file and drops a broken one', () async {
    answers.add(_body(_png));
    await page().getNetworkImageData();
    final file = (await CustomExtendedNetworkImageProvider.findCachedFile(
      url,
      'pages',
    ))!;

    await page().dropBrokenFile();
    expect(file.existsSync(), isTrue);

    file.writeAsBytesSync(_png.sublist(0, 12));
    await page().dropBrokenFile();
    expect(file.existsSync(), isFalse);
  });
}
