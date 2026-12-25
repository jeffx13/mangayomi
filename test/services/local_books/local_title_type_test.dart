import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';

ItemType? typeOf({
  bool imageFolders = false,
  bool archives = false,
  bool videos = false,
  bool books = false,
}) => localTitleType(
  hasImageFolders: imageFolders,
  hasArchives: archives,
  hasVideos: videos,
  hasBooks: books,
);

void main() {
  test('episodes beside a Fonts.zip are an anime', () {
    expect(typeOf(videos: true, archives: true), ItemType.anime);
  });

  test('archives or image folders alone are a manga', () {
    expect(typeOf(archives: true), ItemType.manga);
    expect(typeOf(imageFolders: true, videos: true), ItemType.manga);
  });

  test('a book or nothing', () {
    expect(typeOf(books: true), ItemType.novel);
    expect(typeOf(), isNull);
  });

  test('a row keeps its type: other files are not its chapters', () {
    final novel = titleContent(
      ItemType.novel,
      imageFolders: false,
      archives: true,
      videos: false,
      books: true,
    );
    expect(novel, (
      imageFolders: false,
      archives: false,
      videos: false,
      books: true,
      audio: false,
    ));
    final anime = titleContent(
      ItemType.anime,
      imageFolders: false,
      archives: true,
      videos: true,
      books: false,
    );
    expect(anime.videos, isTrue);
    expect(anime.archives, isFalse);
  });

  test('sound alone is watched; beside a book or videos it is not', () {
    expect(
      localTitleType(
        hasImageFolders: false,
        hasArchives: false,
        hasVideos: false,
        hasBooks: false,
        hasAudio: true,
      ),
      ItemType.anime,
    );
    expect(
      localTitleType(
        hasImageFolders: false,
        hasArchives: false,
        hasVideos: false,
        hasBooks: true,
        hasAudio: true,
      ),
      ItemType.novel,
    );
    final videos = titleContent(
      ItemType.anime,
      imageFolders: false,
      archives: false,
      videos: true,
      books: false,
      audio: true,
    );
    expect(videos.audio, isFalse);
    for (final name in ['a.m4b', 'a.M4A', 'a.mp3', 'a.opus', 'a.flac']) {
      expect(isAudioFile(name), isTrue, reason: name);
    }
    expect(isAudioFile('._a.mp3'), isFalse);
    expect(isAudioFile('a.mp4'), isFalse);
  });

  test('a lone unnamed image is a cover for manga but not for a novel', () {
    final map = [File('/Book/map.png')];
    expect(findCoverFile(map, allowUnnamed: true)?.path, '/Book/map.png');
    expect(findCoverFile(map, allowUnnamed: false), isNull);
    final named = [File('/Book/map.png'), File('/Book/Cover.jpg')];
    expect(findCoverFile(named, allowUnnamed: false)?.path, '/Book/Cover.jpg');
  });
}
