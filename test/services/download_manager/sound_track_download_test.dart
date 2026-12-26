// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/headers.dart';

import '../../support/test_db.dart';
import '../../support/test_paths.dart';

void main() {
  // The video comes from a server of the test's own. The binding, which
  // refuses every request, has to be there before that is undone.
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
  });

  /// A server answering [bodies] by path, else with the path itself, and an
  /// episode to download from it.
  Future<(String Function(String), List<String>, Chapter)> offer(
    Map<String, String> bodies,
    String watched,
  ) async {
    final directory = useTestFolders();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final (name, answer) in const [
      ('dev.fluttercommunity.plus/connectivity', ['wifi']),
      ('dev.fluttercommunity.plus/connectivity_status', null),
    ]) {
      final channel = MethodChannel(name);
      messenger.setMockMethodCallHandler(channel, (_) async => answer);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
    TrackPick? pick() =>
        watched.isEmpty ? null : TrackPick(title: watched, language: watched);
    watchedAudioOf = (_, tracks) => pickedSourceAudio(tracks, pick());
    startingAudioOf = (_, tracks) => startingSourceAudio(tracks, pick(), 'en');
    addTearDown(() => watchedAudioOf = startingAudioOf = null);

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final asked = <String>[];
    server.listen((request) async {
      asked.add(request.uri.path);
      request.response.add(
        utf8.encode(bodies[request.uri.path] ?? request.uri.path),
      );
      await request.response.close();
    });
    String url(String path) => 'http://127.0.0.1:${server.port}$path';

    final db = await openTestDb();
    db.writeTxnSync(() {
      db.settings.putSync(
        Settings()
          ..downloadLocation = directory.path
          ..enableAniSkip = false,
      );
      final manga = Manga(
        id: 1,
        name: 'Show',
        source: 'test',
        sourceId: 1,
        lang: 'en',
        favorite: true,
        genre: [],
        author: '',
        artist: '',
        description: '',
        link: '/show',
        status: Status.ongoing,
        imageUrl: '',
        itemType: ItemType.anime,
      );
      db.mangas.putSync(manga);
      final episode = Chapter(id: 1, mangaId: 1, name: 'Episode 1', url: '/1')
        ..manga.value = manga;
      db.chapters.putSync(episode);
      episode.manga.saveSync();
    });
    DownloadIsolatePool.configureForTesting();
    addTearDown(() => DownloadIsolatePool.instance.dispose());
    return (url, asked, db.chapters.getSync(1)!);
  }

  /// Downloads [episode], offered as [videos], then what playing it gets.
  Future<Video> download(Chapter episode, List<Video> videos) async {
    final offered = ProviderContainer(
      overrides: [
        headersProvider.overrideWith((ref, args) => {}),
        getVideoListProvider.overrideWith(
          (ref, chapter) async => (videos, false, <String>[], null),
        ),
      ],
    );
    addTearDown(offered.dispose);
    await offered
        .read(downloadChapterProvider(chapter: episode).future)
        .timeout(const Duration(seconds: 10));
    await dbWriteQueue.run(() {});

    // Played from the download, the track comes with it.
    final kept = ProviderContainer();
    addTearDown(kept.dispose);
    final list = kept.listen(
      getVideoListProvider(episode: episode).future,
      (_, _) {},
    );
    final (played, local, _, _) = await list.read();
    expect(local, isTrue);
    return played.single;
  }

  String read(Track track) =>
      File.fromUri(Uri.parse(track.file!)).readAsStringSync();

  test('the sound track watched is saved and played with its video', () async {
    final (url, asked, episode) = await offer({}, 'eng');
    final played = await download(episode, [
      Video(url('/plain.mp4'), '1080p', url('/plain.mp4')),
      Video(
        url('/video.mp4'),
        '720p',
        url('/video.mp4'),
        audios: [
          Track(file: url('/ja.m4a'), label: 'Japanese'),
          Track(file: url('/en.m4a'), label: 'English'),
        ],
      ),
    ]);
    expect(asked, containsAll(['/video.mp4', '/en.m4a']));
    expect(asked, isNot(contains('/ja.m4a')));
    expect(asked, isNot(contains('/plain.mp4')));
    expect(played.audios!.single.label, 'English');
    expect(read(played.audios!.single), '/en.m4a');
  });

  test('with none picked, the one a player starts with is saved', () async {
    final (url, asked, episode) = await offer({}, '');
    final played = await download(episode, [
      Video(
        url('/video.mp4'),
        '720p',
        url('/video.mp4'),
        audios: [
          Track(file: url('/ja.m4a'), label: 'Japanese'),
          Track(file: url('/en.m4a'), label: 'English'),
        ],
      ),
    ]);
    expect(asked, containsAll(['/video.mp4', '/en.m4a']));
    expect(asked, isNot(contains('/ja.m4a')));
    expect(played.audios!.single.label, 'English');
  });

  const master =
      '#EXTM3U\n'
      '#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="日本語",LANGUAGE="ja",'
      'DEFAULT=YES,URI="ja.m3u8"\n'
      '#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="Dub",LANGUAGE="en",'
      'URI="en.m3u8"\n'
      '#EXT-X-STREAM-INF:BANDWIDTH=100,AUDIO="a"\n'
      'picture.m3u8\n';
  String segments(String name) =>
      '#EXTM3U\n#EXTINF:4,\n$name.ts\n#EXT-X-ENDLIST\n';

  for (final (watched, label, sound) in [
    // By its language, where its name does not say it.
    ('eng', 'Dub', '/en.ts'),
    // Nothing of the kind: the one a player starts with.
    ('fre', '日本語', '/ja.ts'),
  ]) {
    test('a stream with its sound apart is saved with $sound', () async {
      final (url, asked, episode) = await offer({
        '/master.m3u8': master,
        '/picture.m3u8': segments('picture'),
        '/ja.m3u8': segments('ja'),
        '/en.m3u8': segments('en'),
      }, watched);
      final played = await download(episode, [
        Video(url('/master.m3u8'), '720p', url('/master.m3u8')),
      ]);
      expect(asked, containsAll(['/picture.ts', sound]));
      expect(asked.where((p) => p == '/ja.ts' || p == '/en.ts'), [sound]);
      expect(played.audios!.single.label, label);
      expect(read(played.audios!.single), sound);
    });
  }

  test('a playlist whose address does not say so is downloaded', () async {
    final (url, asked, episode) = await offer({
      '/stream/abc': segments('only'),
    }, '');
    final played = await download(episode, [
      Video(url('/stream/abc'), '720p', url('/stream/abc')),
    ]);
    expect(asked, contains('/stream/only.ts'));
    expect(
      read(Track(file: Uri.file(played.url).toString())),
      '/stream/only.ts',
    );
  });

  test('a playlist given as a data address is downloaded', () async {
    final (url, asked, episode) = await offer({}, '');
    final playlist = Uri.dataFromString(
      '#EXTM3U\n#EXTINF:4,\n${url('/only.ts')}\n#EXT-X-ENDLIST\n',
      mimeType: 'application/vnd.apple.mpegurl',
      base64: true,
    ).toString();
    await download(episode, [Video(playlist, '720p', playlist)]);
    expect(asked, ['/only.ts']);
  });

  test('of addresses that do not say what they are, the language watched is '
      'taken', () async {
    final (url, asked, episode) = await offer({
      '/sub': segments('sub'),
      '/dub': segments('dub'),
    }, '');
    pickedQualityOf = (_) => 'Dub 720p';
    addTearDown(() => pickedQualityOf = null);
    await download(episode, [
      Video(url('/sub'), 'Sub 720p', url('/sub')),
      Video(url('/dub'), 'Dub 720p', url('/dub')),
    ]);
    expect(asked, contains('/dub.ts'));
    expect(asked, isNot(contains('/sub.ts')));
  });

  test('subtitles of a video file are asked like the video, or kept as '
      'given', () async {
    final (url, asked, episode) = await offer({}, '');
    final referers = <String?>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      referers.add(request.headers.value('referer'));
      // As a server answers a range: with a part.
      if (request.headers.value('range') != null) {
        request.response.statusCode = HttpStatus.partialContent;
      }
      request.response.write('1');
      await request.response.close();
    });
    final played = await download(episode, [
      Video(
        url('/video.mp4'),
        '720p',
        url('/video.mp4'),
        headers: {'Referer': 'https://site/', 'Range': 'bytes=0-'},
        subtitles: [
          Track(file: 'http://127.0.0.1:${server.port}/en.srt', label: 'en'),
          Track(file: 'WEBVTT\n\n', label: 'own'),
        ],
      ),
    ]);
    expect(referers, ['https://site/']);
    expect(played.subtitles!.map((t) => t.label), ['en', 'own']);
  });
}
