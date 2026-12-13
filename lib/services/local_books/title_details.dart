import 'dart:convert';

/// What a title folder's details.json says; a field that is missing or of
/// the wrong type is null.
class TitleDetails {
  final String? name;
  final String? description;
  final String? artist;
  final String? author;
  final List<String>? genre;
  final int? status;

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
    return TitleDetails(
      name: text('name') ?? text('title'),
      description: text('description'),
      artist: text('artist'),
      author: text('author'),
      genre: data['genre'] is List
          ? (data['genre'] as List).whereType<String>().toList()
          : null,
      status: data.containsKey('status')
          ? int.tryParse('${data['status']}')
          : null,
    );
  }
}
