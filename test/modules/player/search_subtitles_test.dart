// With SHOTS=<dir> it also saves the sheet's lists as pictures.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/widgets/search_subtitles.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';
import '../../support/titles.dart';

const _subtitles = [
  ('fr', 'French'),
  ('en', 'English'),
  ('ar', 'Arabic'),
  ('zh', 'Chinese'),
  ('es', 'Spanish'),
  ('en', 'English'),
  ('pb', 'Portuguese (BR)'),
  ('de', 'German'),
  ('ar', 'Arabic'),
];

Object _answer(Uri url) => switch (url.path) {
  '/search/titles' => {
    'titles': [
      {'id': 'tt1', 'primaryTitle': 'The Show'},
    ],
  },
  '/titles/tt1/episodes' => {
    'episodes': [
      for (var season = 1; season <= 2; season++)
        for (var n = 1; n <= 20; n++)
          {
            'id': 'tt$season-$n',
            'title': 'Part $season.$n',
            'season': '$season',
            'episodeNumber': n,
          },
    ],
  },
  _ => [
    for (final (i, (code, name)) in _subtitles.indexed)
      {
        'id': '$i',
        'url': 'https://subs.test/$i',
        'language': code,
        'display': name,
        'media': '${url.queryParameters['id']} file $i',
      },
  ],
};

void main() {
  Future<void> open(
    WidgetTester tester,
    String episode, {
    Key? key,
    String show = 'The Show',
    double? number,
  }) async {
    useScreen(tester, const Size(393, 852));
    final chapter = Chapter(mangaId: 1, name: episode)
      ..number = number
      ..manga.value = testManga(id: 1, name: show);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          child: shotApp(
            Material(
              child: SubtitlesWidgetSearch(chapter: chapter, isLocal: false),
            ),
            locale: const Locale('fr'),
          ),
        ),
      ),
    );
    await settle(tester, times: 4);
    await tester.tap(find.text('The Show').last);
    await settle(tester, times: 4);
  }

  testWidgets('the search opens at the episode playing, the app\'s language '
      'first', (tester) async {
    final key = GlobalKey();
    if (shots != null) await tester.runAsync(loadShotFonts);
    HttpOverrides.global = _Service();
    await open(tester, 'Season 2 Episode 13', key: key);

    // Its subtitles, not the list of episodes.
    expect(find.text('tt2-13 file 0'), findsOneWidget);
    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    final order = ['French', 'English', 'Arabic', 'Chinese', 'German'];
    for (var i = 1; i < order.length; i++) {
      expect(top(order[i - 1]), lessThan(top(order[i])), reason: order[i]);
    }
    if (shots case final dir?) {
      await saveShot(tester, key, '$dir/subtitles.png');
    }

    // Back is the list of episodes, at the one playing.
    await tester.tap(find.byType(BackButtonIcon));
    await settle(tester, times: 4);
    expect(find.text('S2E13'), findsOneWidget);
    expect(find.text('S1E1'), findsNothing);
    if (shots case final dir?) {
      await saveShot(tester, key, '$dir/episodes.png');
    }

    // Where the number can't be told, the episodes from the top.
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'The finale');
    expect(find.text('S1E1'), findsOneWidget);

    // The source counts its episodes, the title's name says the season.
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'The harbor', show: 'The Show Season 2', number: 3);
    expect(find.text('tt2-3 file 0'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'S2E4', number: 4);
    expect(find.text('tt2-4 file 0'), findsOneWidget);
  });
}

/// The subtitle services, without a network.
class _Service extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client();
}

class _Client extends Fake implements HttpClient {
  @override
  set connectionTimeout(Duration? value) {}
  @override
  set badCertificateCallback(
    bool Function(X509Certificate, String, int)? callback,
  ) {}
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _Request(utf8.encode(jsonEncode(_answer(url))));
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.body);

  final List<int> body;

  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  int contentLength = -1;
  @override
  bool persistentConnection = true;
  @override
  final HttpHeaders headers = _Headers();
  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();
  @override
  Future<HttpClientResponse> close() async => _Response(body);
  @override
  Future<HttpClientResponse> get done => close();
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void forEach(void Function(String name, List<String> values) action) {}
}

class _Response extends Stream<List<int>>
    with Fake
    implements HttpClientResponse {
  _Response(this.body);

  final List<int> body;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(body).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  int get statusCode => 200;
  @override
  int get contentLength => body.length;
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  String get reasonPhrase => 'OK';
  @override
  HttpHeaders get headers => _Headers();

  @override
  List<RedirectInfo> get redirects => const [];
}
