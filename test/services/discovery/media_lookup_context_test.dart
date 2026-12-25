import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/media_lookup_context.dart';

Manga _manga({
  required String name,
  required String source,
  required String link,
}) => Manga(
  name: name,
  source: source,
  link: link,
  author: null,
  artist: null,
  genre: const [],
  imageUrl: null,
  lang: 'en',
  status: Status.unknown,
  description: null,
  sourceId: 1,
  itemType: ItemType.anime,
);

void main() {
  test('a source that names its titles by TMDB id gives it, the kind and '
      'any year', () {
    const movie = MediaKind.movie;
    const show = MediaKind.show;
    for (final (name, source, link, expected) in [
      (
        'Friends (1994)',
        'SFlix',
        '/serie/friends-1668',
        ('Friends', show, 1668, 1994),
      ),
      (
        'Breaking Bad',
        'SFlix',
        'https://ssflix.pro/watch/serie/breaking-bad-1396/season-1/episode-1',
        ('Breaking Bad', show, 1396, null),
      ),
      (
        'Toy Story',
        'SFlix',
        '/watch/movie/toy-story-862',
        ('Toy Story', movie, 862, null),
      ),
      // MoviesFlix wraps its ids.
      (
        'Toy Story',
        'MoviesFlix',
        '/movies/toy-story-2862A3/',
        ('Toy Story', movie, 862, null),
      ),
      (
        'Breaking Bad',
        'MoviesFlix',
        '/serie/1396-1-1/breaking-bad/',
        ('Breaking Bad', show, 1396, null),
      ),
      (
        'Toy Story',
        'CineJoy',
        '/movie/862?title=Toy%20Story&year=1995',
        ('Toy Story', movie, 862, 1995),
      ),
      (
        'Breaking Bad',
        'CineJoy',
        '/tv/1396?title=Breaking%20Bad&year=2008',
        ('Breaking Bad', show, 1396, 2008),
      ),
    ]) {
      final context = MediaLookupContext.fromManga(
        _manga(name: name, source: source, link: link),
      );
      expect(
        (context.title, context.kind, context.tmdbId, context.year),
        expected,
        reason: '$source $link',
      );
      expect(context.catalog, DiscoveryCatalog.automatic);
    }
  });

  test('a Trakt track contributes its exact kind and media ID', () {
    final manga = _manga(
      name: 'Friends',
      source: 'Other video source',
      link: '/friends',
    );
    final track = Track(
      mediaId: 42,
      title: 'Friends',
      trackingUrl: 'https://trakt.tv/shows/friends',
      status: TrackStatus.watching,
      itemType: ItemType.anime,
    );

    final context = MediaLookupContext.fromManga(manga, track: track);
    manga.name = 'Changed after lookup';
    track.mediaId = 99;

    expect(context.title, 'Friends');
    expect(context.kind, MediaKind.show);
    expect(context.catalog, DiscoveryCatalog.automatic);
    expect(context.traktId, 42);
  });

  test(
    'an anime title with a numeric link is not guessed as western media',
    () {
      final context = MediaLookupContext.fromManga(
        _manga(
          name: 'Monster',
          source: 'HiAnime',
          link: '/watch/monster-19?ep=1',
        ),
        chapterName: 'Season 1 Episode 1',
      );

      expect(context.itemType, ItemType.anime);
      expect(context.kind, MediaKind.anime);
      expect(context.catalog, DiscoveryCatalog.anilist);
      expect(context.tmdbId, isNull);
      expect(context.traktId, isNull);
    },
  );

  test('an anime tracker wins over mixed-source and Trakt identities', () {
    final manga = _manga(
      name: 'Naruto',
      source: 'SFlix',
      link: '/serie/naruto-46260',
    );
    final anilist = Track(
      mediaId: 20,
      syncId: 2,
      title: 'Naruto',
      trackingUrl: 'https://anilist.co/anime/20/Naruto/',
      status: TrackStatus.watching,
      itemType: ItemType.anime,
    );
    final trakt = Track(
      mediaId: 123,
      syncId: 5,
      title: 'Naruto',
      trackingUrl: 'https://trakt.tv/shows/naruto',
      status: TrackStatus.watching,
      itemType: ItemType.anime,
    );

    final context = MediaLookupContext.fromManga(
      manga,
      tracks: [trakt, anilist],
    );

    expect(context.catalog, DiscoveryCatalog.anilist);
    expect(context.kind, MediaKind.anime);
    expect(context.anilistId, 20);
    expect(context.tmdbId, 46260);
    expect(context.traktId, 123);
  });
}
