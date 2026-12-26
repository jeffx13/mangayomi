import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

import '../support/test_db.dart';

void main() {
  late Isar database;
  late ProviderContainer container;

  setUp(() async {
    database = await openTestDb();
    await database.writeTxn(() => database.settings.put(Settings()));
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  VideoFile file(String name, {int size = 7}) =>
      (name: name, path: '/videos/$name', size: size);

  AnimeStreamController controller(Chapter episode) =>
      container.read(animeStreamControllerProvider(episode: episode).notifier);

  test('picked files play in turn, keep their places and leave no History, '
      'and a place survives picking again', () async {
    final first = await keepOpenedVideos([
      file('Show - 01.mkv'),
      file('Show - 02.mkv'),
    ]);
    final manga = first.manga.value!;
    expect(manga.name, 'Show');
    expect(manga.favorite, isNot(true));
    expect(
      [for (final c in manga.getChapterListForReading()) c.name],
      ['Show - 01', 'Show - 02'],
    );

    final player = controller(first);
    expect(player.getNextEpisode().name, 'Show - 02');
    player.setCurrentPosition(
      const Duration(minutes: 5),
      const Duration(minutes: 24),
      save: true,
    );
    await player.setHistoryUpdate();
    await Future<void>.delayed(Duration.zero);
    expect(await database.historys.count(), 0);

    // Playing a file leaves a device as good as new, to a restore.
    expect(mangaRepository.isLibraryEmpty(), isTrue);
    expect(await nothingToLose(), isTrue);

    final again = await keepOpenedVideos([file('Show - 01.mkv')]);
    expect(controller(again).getCurrentPosition(), const Duration(minutes: 5));
  });

  test('the list of remembered files keeps itself short', () async {
    for (var i = 0; i < 60; i++) {
      await keepOpenedVideos([file('$i.mp4')]);
    }
    expect(await database.chapters.count(), 50);
    expect(await database.mangas.count(), 50);
  });

  test('a release name says which show it is', () {
    expect(videoSeriesName('[Group] My Show - 12 [1080p].mkv'), 'My Show');
    expect(videoSeriesName('My.Show.S01E03.mp4'), 'My Show');
    expect(videoSeriesName('凡人修仙传 第202集.mp4'), '凡人修仙传');
    expect(videoSeriesName('Steins Gate 0.mkv'), 'Steins Gate 0');
  });

  test('the subtitle files of the same name come along', () {
    final folder = Directory.systemTemp.createTempSync('beside');
    addTearDown(() => folder.deleteSync(recursive: true));
    for (final name in ['a.mkv', 'a.srt', 'a.en.ass', 'ab.srt', 'a.txt']) {
      File('${folder.path}/$name').createSync();
    }
    expect(
      [for (final t in subtitlesBeside('${folder.path}/a.mkv')) t.label],
      ['a', 'en'],
    );
  });
}
