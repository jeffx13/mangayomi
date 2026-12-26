import 'dart:convert';

/// [cfi] is the whole book's CFI, or for a web novel one relative to its
/// chapter. Deleted ones stay as tombstones, so a sync can't bring them back.
class BookAnnotation {
  BookAnnotation({
    required this.id,
    required this.cfi,
    this.sectionId = '',
    this.kind = 'highlight',
    this.text = '',
    this.color = 'yellow',
    this.underline = false,
    this.note = '',
    this.page = '',
    required this.created,
    required this.updated,
    this.deleted = false,
  });

  final String id;
  final String cfi;

  /// The id of the section it is in, which finds it again in a new edition.
  final String sectionId;

  /// `highlight` or `bookmark`.
  final String kind;

  /// The highlighted words, or the first words of a bookmarked page.
  final String text;
  final String color;
  final bool underline;
  final String note;

  /// The page it was made on, as the book numbers them; empty where it has none.
  final String page;

  /// Milliseconds since the epoch.
  final int created;
  final int updated;
  final bool deleted;

  bool get isBookmark => kind == 'bookmark';

  factory BookAnnotation.fromJson(Map<String, dynamic> json) => BookAnnotation(
    id: json['id'] as String,
    cfi: json['cfi'] as String? ?? '',
    sectionId: json['sectionId'] as String? ?? '',
    kind: json['kind'] as String? ?? 'highlight',
    text: json['text'] as String? ?? '',
    color: json['color'] as String? ?? 'yellow',
    underline: json['underline'] as bool? ?? false,
    note: json['note'] as String? ?? '',
    page: json['page'] as String? ?? '',
    created: (json['created'] as num?)?.toInt() ?? 0,
    updated: (json['updated'] as num?)?.toInt() ?? 0,
    deleted: json['deleted'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'cfi': cfi,
    if (sectionId.isNotEmpty) 'sectionId': sectionId,
    'kind': kind,
    // A deleted one keeps only what a sync needs to not bring it back.
    if (text.isNotEmpty && !deleted) 'text': text,
    if (kind == 'highlight') 'color': color,
    if (underline) 'underline': true,
    if (note.isNotEmpty && !deleted) 'note': note,
    if (page.isNotEmpty && !deleted) 'page': page,
    'created': created,
    'updated': updated,
    if (deleted) 'deleted': true,
  };

  BookAnnotation asDeleted(int updated) => BookAnnotation(
    id: id,
    cfi: cfi,
    sectionId: sectionId,
    kind: kind,
    text: text,
    color: color,
    underline: underline,
    note: note,
    page: page,
    created: created,
    updated: updated,
    deleted: true,
  );
}

/// The annotations in a chapter's stored JSON, tombstones included.
/// Anything unreadable (it also arrives by sync) is skipped, never thrown.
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
      // A field of the wrong type: skip this annotation.
    }
  }
  return out;
}

String? encodeAnnotations(List<BookAnnotation> list) =>
    list.isEmpty ? null : jsonEncode([for (final a in list) a.toJson()]);

/// Both lists, the later edit winning. [local] itself (the same object) when
/// the other adds nothing, so callers can tell.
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

/// Orders two CFIs by where they are in the book: step by step, then the
/// character offset; a range by its start, an assertion ignored.
int compareCfi(String a, String b) {
  List<num> steps(String cfi) {
    var s = cfi.startsWith('epubcfi(') && cfi.endsWith(')')
        ? cfi.substring(8, cfi.length - 1)
        : cfi;
    final range = s.split(',');
    if (range.length == 3) s = range[0] + range[1];
    s = s.replaceAll(RegExp(r'\[[^\]]*\]'), '');
    return [
      for (final m in RegExp(r'\d+(?:\.\d+)?').allMatches(s)) num.parse(m[0]!),
    ];
  }

  final x = steps(a), y = steps(b);
  for (var i = 0; i < x.length && i < y.length; i++) {
    final c = x[i].compareTo(y[i]);
    if (c != 0) return c;
  }
  return x.length.compareTo(y.length);
}
