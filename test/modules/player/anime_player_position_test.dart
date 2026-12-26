import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';

import '../../support/test_db.dart';

void main() {
  late Isar database;
  late ProviderContainer container;

  setUp(() async {
    database = await openTestDb();
    await database.writeTxn(() => database.settings.put(Settings()));
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test('saving playback progress persists the total duration', () async {
    final episode = Chapter(mangaId: 1, name: 'Episode 1', isRead: false);
    await database.writeTxn(() => database.chapters.put(episode));

    container
        .read(animeStreamControllerProvider(episode: episode).notifier)
        .setCurrentPosition(
          const Duration(seconds: 49),
          const Duration(minutes: 24),
          save: true,
        );
    await Future<void>.delayed(Duration.zero);

    final saved = await database.chapters.get(episode.id!);
    expect(saved?.lastPageRead, '49000');
    expect(saved?.duration, '1440000');
  });

  Future<Chapter> seededEpisode() async {
    final manga = Manga(
      source: 'Source',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/anime',
      name: 'Anime',
      status: Status.ongoing,
      description: '',
      sourceId: 1,
    );
    await database.writeTxn(() => database.mangas.put(manga));
    final episode = Chapter(mangaId: manga.id, name: 'Episode 1', isRead: false)
      ..manga.value = manga;
    await database.writeTxn(() async {
      await database.chapters.put(episode);
      await episode.manga.save();
    });
    return episode;
  }

  test('a finished file played on from before its end keeps its place again, '
      'and stays read', () async {
    final episode = await seededEpisode();
    final controller = container.read(
      animeStreamControllerProvider(episode: episode).notifier,
    );
    const length = Duration(hours: 1);
    Future<Chapter> save(Duration at) async {
      controller.setCurrentPosition(at, length, save: true, soundOnly: true);
      await Future<void>.delayed(Duration.zero);
      return (await database.chapters.get(episode.id!))!;
    }

    // Dragged to the end by mistake.
    expect((await save(length - const Duration(seconds: 2))).lastPageRead, '0');
    expect((await save(length)).lastPageRead, '0');
    // A reload stands at 0 for a moment.
    expect((await save(Duration.zero)).lastPageRead, '0');

    final back = await save(const Duration(minutes: 20));
    expect((back.lastPageRead, back.isRead), ('1200000', true));
  });

  test('the next episode is the next one under the filters of now', () async {
    final first = await seededEpisode();
    final manga = first.manga.value!;
    final others = [
      Chapter(mangaId: manga.id, name: 'Episode 2', scanlator: 'Dub')
        ..manga.value = manga,
      Chapter(mangaId: manga.id, name: 'Episode 3')..manga.value = manga,
    ];
    await database.writeTxn(() async {
      for (final episode in others) {
        await database.chapters.put(episode);
        await episode.manga.save();
      }
    });
    // Kept alive, as the player keeps its controller.
    final provider = animeStreamControllerProvider(episode: first);
    container.listen(provider, (_, _) {});
    final controller = container.read(provider.notifier);
    expect(controller.hasPreviousEpisode, isFalse);
    expect(controller.getNextEpisode().name, 'Episode 2');

    await database.writeTxn(
      () => database.settings.put(
        Settings()
          ..filterScanlatorList = [
            FilterScanlator()
              ..mangaId = manga.id
              ..scanlators = ['Dub'],
          ],
      ),
    );
    for (var i = 0; i < 100; i++) {
      if (controller.getNextEpisode().name == 'Episode 3') break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(controller.getNextEpisode().name, 'Episode 3');
  });

  test('completion marks the episode seen and updates history', () async {
    final episode = await seededEpisode();
    final manga = episode.manga.value!;

    await container
        .read(animeStreamControllerProvider(episode: episode).notifier)
        .completeEpisode(const Duration(minutes: 24), elapsedSeconds: 42);

    final saved = await database.chapters.get(episode.id!);
    final history = await database.historys.where().findFirst();
    expect(saved?.isRead, isTrue);
    expect(saved?.lastPageRead, '0', reason: 'a finished episode starts over');
    expect(saved?.duration, '1440000');
    expect(history?.mangaId, manga.id);
    expect(history?.chapterId, episode.id);
    expect(history?.readingTimeSeconds, 42);
  });

  test(
    'a watched episode waits for the player to close to be deleted',
    () async {
      final episode = await seededEpisode();
      await database.writeTxn(
        () => database.settings.put(
          Settings()..deleteDownloadAfterReading = true,
        ),
      );
      addTearDown(() => PendingDownloadDeletions.flush((_) async {}));

      await container
          .read(animeStreamControllerProvider(episode: episode).notifier)
          .completeEpisode(const Duration(minutes: 24));

      expect(PendingDownloadDeletions.chapters.map((c) => c.id), [episode.id]);
    },
  );

  // A stream cut off at 5:00 of 24:00 reports completed, too.
  test('a stream that ends early keeps the place it reached', () async {
    final episode = await seededEpisode();

    final ended = await container
        .read(animeStreamControllerProvider(episode: episode).notifier)
        .completeEpisode(
          const Duration(minutes: 24),
          reached: const Duration(minutes: 5),
        );

    final saved = await database.chapters.get(episode.id!);
    expect(ended, isFalse);
    expect(saved?.isRead, isFalse);
    expect(saved?.lastPageRead, '300000');
  });

  // At the watched mark, 85 %, a book of 12 hours has almost two left.
  test('sound alone is finished at its end, not at the watched mark', () async {
    final episode = await seededEpisode();
    final player = container.read(
      animeStreamControllerProvider(episode: episode).notifier,
    );
    const total = Duration(hours: 12);

    player.setCurrentPosition(
      const Duration(hours: 11),
      total,
      save: true,
      soundOnly: true,
    );
    await Future<void>.delayed(Duration.zero);
    var saved = await database.chapters.get(episode.id!);
    expect(saved?.isRead, isFalse);
    expect(saved?.lastPageRead, '39600000');

    await player.completeEpisode(
      total,
      reached: total - const Duration(seconds: 3),
      soundOnly: true,
    );
    saved = await database.chapters.get(episode.id!);
    expect(saved?.isRead, isTrue);
    expect(saved?.lastPageRead, '0');
  });

  // Marked unwatched after it ended, it resumed at its end, ended at once and
  // played the next episode.
  test('an episode unmarked at its end starts again', () async {
    Duration resumeAt(String position) => container
        .read(
          animeStreamControllerProvider(
            episode: Chapter(
              mangaId: 1,
              name: 'Episode 1',
              isRead: false,
              lastPageRead: position,
            )..duration = '1440000',
          ).notifier,
        )
        .getCurrentPosition();

    expect(resumeAt('1440000'), Duration.zero);
    expect(resumeAt('600000'), const Duration(minutes: 10));
  });
}
