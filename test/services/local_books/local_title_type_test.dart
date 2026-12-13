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
}
