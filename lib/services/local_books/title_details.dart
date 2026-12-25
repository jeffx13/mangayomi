import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/manga.dart';

/// What a title folder's details.json says; a field that is missing or of
/// the wrong type is null.
class TitleDetails {
  final String? name;
  final String? description;
  final String? artist;
  final String? author;
  final List<String>? genre;
  final Status? status;

  const TitleDetails({
    this.name,
    this.description,
    this.artist,
    this.author,
    this.genre,
    this.status,
  });

  /// Throws a [FormatException] when [source] is not a JSON object.
  factory TitleDetails.parse(String source) {
    final data = jsonDecode(source);
    if (data is! Map) throw const FormatException('not a JSON object');
    String? text(String key) => switch (data[key]) {
      final String s when s.isNotEmpty => s,
      _ => null,
    };
    final code = int.tryParse('${data['status']}');
    final mihon = text('name') == null && text('title') != null;
    return TitleDetails(
      name: text('name') ?? text('title'),
      description: text('description'),
      artist: text('artist'),
      author: text('author'),
      genre: data['genre'] is List
          ? (data['genre'] as List).whereType<String>().toList()
          : null,
      status: switch (code) {
        null => null,
        _ when mihon => convertStatusFromTachiBk(code),
        _ when code >= 0 && code < Status.values.length => Status.values[code],
        _ => Status.unknown,
      },
    );
  }

  /// Gives [manga] the fields this has; true when one differs.
  bool applyTo(Manga manga) {
    final changed =
        (name != null && manga.name != name) ||
        (description != null && manga.description != description) ||
        (artist != null && manga.artist != artist) ||
        (author != null && manga.author != author) ||
        (genre != null && !const ListEquality().equals(manga.genre, genre)) ||
        (status != null && manga.status != status);
    if (!changed) return false;
    manga
      ..name = name ?? manga.name
      ..description = description ?? manga.description
      ..artist = artist ?? manga.artist
      ..author = author ?? manga.author
      ..genre = genre ?? manga.genre
      ..status = status ?? manga.status;
    return true;
  }
}
