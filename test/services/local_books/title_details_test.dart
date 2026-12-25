import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/title_details.dart';

void main() {
  test('only a details.json is read as a title\'s details', () {
    expect(isDetailsFile('/books/A/details.json'), isTrue);
    expect(isDetailsFile('/books/A/Details.JSON'), isTrue);
    for (final name in ['info.json', 'series.json', 'ep1.danmaku.json']) {
      expect(isDetailsFile('/books/A/$name'), isFalse, reason: name);
    }
  });

  test('reads Mangayomi and Mihon fields', () {
    final d = TitleDetails.parse(
      '{"title":"T","author":"A","artist":"B","description":"D",'
      '"genre":["x","y"],"status":"2"}',
    );
    expect(d.name, 'T');
    expect(d.author, 'A');
    expect(d.artist, 'B');
    expect(d.description, 'D');
    expect(d.genre, ['x', 'y']);
    expect(d.status, Status.completed);
  });

  test('the status numbers are those of whoever wrote the file', () {
    Status? of(String key) =>
        TitleDetails.parse('{"$key":"T","status":1}').status;
    expect(of('title'), Status.ongoing);
    expect(of('name'), Status.completed);
  });

  test('a field of the wrong type is left out', () {
    final d = TitleDetails.parse(
      '{"name":5,"author":["a"],"genre":"x","status":"done","description":null}',
    );
    expect(d.name, isNull);
    expect(d.author, isNull);
    expect(d.genre, isNull);
    expect(d.status, isNull);
    expect(d.description, isNull);
  });

  test('a file that is not an object throws', () {
    expect(() => TitleDetails.parse('[1,2]'), throwsFormatException);
    expect(() => TitleDetails.parse('{'), throwsFormatException);
  });
}
