import 'dart:convert';
import 'dart:math';

/// A highlight (with its note) or a place bookmark in a book or web novel,
/// kept in the JSON list of its chapter's `Chapter.annotations`.
///
/// [cfi] is the exact place: the whole book's CFI for a book file, or one
/// relative to its chapter (from `/` inside the section) for a web novel.
/// A deleted one stays as a tombstone, so a sync cannot bring it back.
class BookAnnotation {
  BookAnnotation({
    required this.id,
    required this.cfi,
    this.kind = 'highlight',
    this.text = '',
    this.color = 'yellow',
    this.underline = false,
    this.note = '',
    required this.created,
    required this.updated,
    this.deleted = false,
  });

  final String id;
  final String cfi;

  /// `highlight` or `bookmark`.
  final String kind;

  /// The highlighted words, or the first words of a bookmarked page.
  final String text;
  final String color;
  final bool underline;
  final String note;

  /// Milliseconds since the epoch.
  final int created;
  final int updated;
  final bool deleted;

  bool get isBookmark => kind == 'bookmark';

  static String newId() {
    final r = Random.secure();
    return List.generate(12, (_) => r.nextInt(36).toRadixString(36)).join();
  }

  factory BookAnnotation.fromJson(Map<String, dynamic> json) => BookAnnotation(
    id: json['id'] as String,
    cfi: json['cfi'] as String? ?? '',
    kind: json['kind'] as String? ?? 'highlight',
    text: json['text'] as String? ?? '',
    color: json['color'] as String? ?? 'yellow',
    underline: json['underline'] as bool? ?? false,
    note: json['note'] as String? ?? '',
    created: (json['created'] as num?)?.toInt() ?? 0,
    updated: (json['updated'] as num?)?.toInt() ?? 0,
    deleted: json['deleted'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'cfi': cfi,
    'kind': kind,
    if (text.isNotEmpty) 'text': text,
    if (kind == 'highlight') 'color': color,
    if (underline) 'underline': true,
    if (note.isNotEmpty) 'note': note,
    'created': created,
    'updated': updated,
    if (deleted) 'deleted': true,
  };

  BookAnnotation copyWith({
    String? color,
    bool? underline,
    String? note,
    bool? deleted,
    required int updated,
  }) => BookAnnotation(
    id: id,
    cfi: cfi,
    kind: kind,
    text: text,
    color: color ?? this.color,
    underline: underline ?? this.underline,
    note: note ?? this.note,
    created: created,
    updated: updated,
    deleted: deleted ?? this.deleted,
  );
}

/// The annotations in a chapter's stored JSON, tombstones included.
/// Anything unreadable (it arrives by sync too) is left out, never thrown.
List<BookAnnotation> decodeAnnotations(String? json) {
  if (json == null || json.isEmpty) return [];
  final Object? list;
  try {
    list = jsonDecode(json);
  } on FormatException {
    return [];
  }
  if (list is! List) return [];
  final out = <BookAnnotation>[];
  for (final e in list) {
    if (e is! Map<String, dynamic> || e['id'] is! String) continue;
    try {
      out.add(BookAnnotation.fromJson(e));
    } catch (_) {
      // a field of another type: that one is left out
    }
  }
  return out;
}

String? encodeAnnotations(List<BookAnnotation> list) =>
    list.isEmpty ? null : jsonEncode([for (final a in list) a.toJson()]);

/// Two devices' lists of one chapter as one: every annotation either has,
/// the later edit of one both have. [local] itself (same object) when the
/// other adds nothing, so the caller can tell nothing changed.
String? mergeAnnotations(String? local, String? remote) {
  final mine = decodeAnnotations(local);
  final theirs = decodeAnnotations(remote);
  final byId = {for (final a in mine) a.id: a};
  var changed = false;
  for (final a in theirs) {
    final own = byId[a.id];
    if (own == null || a.updated > own.updated) {
      byId[a.id] = a;
      changed = true;
    }
  }
  if (!changed) return local;
  final merged = byId.values.toList()
    ..sort((a, b) => a.created.compareTo(b.created));
  return encodeAnnotations(merged);
}
